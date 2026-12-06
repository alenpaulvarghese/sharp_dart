import 'dart:async';
import 'dart:typed_data';

import 'package:meta/meta.dart';

import 'cancel_token.dart';
import 'exceptions.dart';
import 'loader.dart';
import 'rust/api.dart' as ffi;
import 'types.dart';

/// Immutable, chainable image processing pipeline powered by `sharp-rs` and
/// `libvips`.
///
/// Builder methods only record operations in pure Dart; nothing is read,
/// decoded, or sent across FFI until a terminal method ([toBytes], [toFile], or
/// [metadata]) is awaited.
///
/// Operations execute in the order called, except [autoOrient], which always
/// runs first. Output images are encoded as 8-bit sRGB with metadata stripped
/// by default.
///
/// Because [Sharp] instances are immutable, you can safely branch a base
/// pipeline to produce multiple output variants:
///
/// ```dart
/// final base = Sharp.fromFile('photo.jpg').autoOrient();
/// final thumb = await base.resize(width: 400).webp(quality: 75).toBytes();
/// final hero = await base.resize(width: 1600).webp(quality: 85).toBytes();
/// ```
@immutable
final class Sharp {
  const Sharp._({
    required ffi.SharpInputDto input,
    required List<ffi.SharpOpDto> ops,
    required Fit? fit,
    required SharpColor? background,
    required bool withoutEnlargement,
    required SharpFormat? format,
    required int? quality,
    required bool animated,
    required bool keepMetadata,
    required List<ffi.ExifEntryDto> exif,
    required int? limitInputPixels,
    required int? limitInputChannels,
    required int? limitOutputPixels,
    required FailOn? failOn,
    required bool allowSvg,
    required Duration? timeout,
  }) : _input = input,
       _ops = ops,
       _fit = fit,
       _background = background,
       _withoutEnlargement = withoutEnlargement,
       _format = format,
       _quality = quality,
       _animated = animated,
       _keepMetadata = keepMetadata,
       _exif = exif,
       _limitInputPixels = limitInputPixels,
       _limitInputChannels = limitInputChannels,
       _limitOutputPixels = limitOutputPixels,
       _failOn = failOn,
       _allowSvg = allowSvg,
       _timeout = timeout;

  /// Creates a pipeline reading encoded image bytes from memory.
  ///
  /// For large inputs or multi-variant pipelines, prefer [Sharp.fromFile] to
  /// avoid copying the compressed buffer across FFI per terminal call.
  factory Sharp.fromBytes(Uint8List bytes) => Sharp._(
    input: ffi.SharpInputDto.bytes(bytes),
    ops: const <ffi.SharpOpDto>[],
    fit: null,
    background: null,
    withoutEnlargement: false,
    format: null,
    quality: null,
    animated: false,
    keepMetadata: false,
    exif: const <ffi.ExifEntryDto>[],
    limitInputPixels: null,
    limitInputChannels: null,
    limitOutputPixels: null,
    failOn: null,
    allowSvg: false,
    timeout: null,
  );

  /// Creates a pipeline reading an image file from disk.
  factory Sharp.fromFile(String path) => Sharp._(
    input: ffi.SharpInputDto.file(path),
    ops: const <ffi.SharpOpDto>[],
    fit: null,
    background: null,
    withoutEnlargement: false,
    format: null,
    quality: null,
    animated: false,
    keepMetadata: false,
    exif: const <ffi.ExifEntryDto>[],
    limitInputPixels: null,
    limitInputChannels: null,
    limitOutputPixels: null,
    failOn: null,
    allowSvg: false,
    timeout: null,
  );

  /// Creates a pipeline by reading encoded image bytes from a [Stream].
  ///
  /// Pass [maxBytes] to reject oversized untrusted streams early before
  /// buffering the full payload in memory.
  static Future<Sharp> fromStream(
    Stream<List<int>> stream, {
    int? maxBytes,
  }) async {
    if (maxBytes != null && maxBytes <= 0) {
      throw const SharpInvalidArgumentException(
        'maxBytes must be a positive integer',
      );
    }
    final builder = BytesBuilder(copy: false);
    var total = 0;
    await for (final chunk in stream) {
      total += chunk.length;
      if (maxBytes != null && total > maxBytes) {
        throw SharpInvalidArgumentException(
          'Stream exceeded maxBytes limit ($total > $maxBytes)',
        );
      }
      builder.add(chunk);
    }
    return Sharp.fromBytes(builder.takeBytes());
  }

  final ffi.SharpInputDto _input;
  final List<ffi.SharpOpDto> _ops;
  final Fit? _fit;
  final SharpColor? _background;
  final bool _withoutEnlargement;
  final SharpFormat? _format;
  final int? _quality;
  final bool _animated;
  final bool _keepMetadata;
  final List<ffi.ExifEntryDto> _exif;
  final int? _limitInputPixels;
  final int? _limitInputChannels;
  final int? _limitOutputPixels;
  final FailOn? _failOn;
  final bool _allowSvg;
  final Duration? _timeout;

  /// Explicitly initializes the native `flutter_sharp_bridge` runtime.
  ///
  /// Calling this is optional—terminal methods initialize the library
  /// automatically on first use—but calling it at startup lets you pass a
  /// custom [libraryPath] or configure global limits upfront.
  static Future<void> initialize({String? libraryPath}) =>
      ensureInitialized(libraryPath: libraryPath);

  static const int _maxU32 = 0xFFFFFFFF;

  /// Configures process-wide `sharp-rs` / `libvips` concurrency settings.
  ///
  /// - [maxPipelines] limits how many images are processed concurrently
  ///   (default: 4, or CPU core count if lower). This is the primary lever for
  ///   bounding peak RSS memory.
  /// - [concurrency] sets how many `libvips` worker threads each pipeline uses.
  static Future<void> configure({int? maxPipelines, int? concurrency}) async {
    await ensureInitialized();
    if (maxPipelines != null) {
      if (maxPipelines < 1 || maxPipelines > _maxU32) {
        throw const SharpInvalidArgumentException(
          'maxPipelines must be between 1 and 4294967295',
        );
      }
      markUserConfiguredMaxPipelines();
      ffi.setMaxPipelines(maxPipelines: maxPipelines);
    }
    if (concurrency != null) {
      if (concurrency < 1 || concurrency > _maxU32) {
        throw const SharpInvalidArgumentException(
          'concurrency must be between 1 and 4294967295',
        );
      }
      markUserConfiguredConcurrency();
      ffi.setConcurrency(concurrency: concurrency);
    }
  }

  Sharp _copyWith({
    List<ffi.SharpOpDto>? ops,
    Fit? fit,
    SharpColor? background,
    bool? withoutEnlargement,
    SharpFormat? format,
    int? quality,
    bool? animated,
    bool? keepMetadata,
    List<ffi.ExifEntryDto>? exif,
    int? limitInputPixels,
    int? limitInputChannels,
    int? limitOutputPixels,
    FailOn? failOn,
    bool? allowSvg,
    Duration? timeout,
  }) => Sharp._(
    input: _input,
    ops: ops ?? _ops,
    fit: fit ?? _fit,
    background: background ?? _background,
    withoutEnlargement: withoutEnlargement ?? _withoutEnlargement,
    format: format ?? _format,
    quality: quality ?? _quality,
    animated: animated ?? _animated,
    keepMetadata: keepMetadata ?? _keepMetadata,
    exif: exif ?? _exif,
    limitInputPixels: limitInputPixels ?? _limitInputPixels,
    limitInputChannels: limitInputChannels ?? _limitInputChannels,
    limitOutputPixels: limitOutputPixels ?? _limitOutputPixels,
    failOn: failOn ?? _failOn,
    allowSvg: allowSvg ?? _allowSvg,
    timeout: timeout ?? _timeout,
  );

  Sharp _addOp(ffi.SharpOpDto op) => _copyWith(ops: [..._ops, op]);

  Fit? _mergeFit(Fit? next) {
    if (next == null) return _fit;
    if (_fit != null && _fit != next) {
      throw SharpInvalidArgumentException(
        'Conflicting fit values in one pipeline: $_fit vs $next. '
        'fit is a pipeline-wide setting in sharp-rs.',
      );
    }
    return next;
  }

  SharpColor? _mergeBackground(SharpColor? next) {
    if (next == null) return _background;
    if (_background != null && _background != next) {
      throw SharpInvalidArgumentException(
        'Conflicting background values in one pipeline: $_background vs $next. '
        'background is a pipeline-wide setting in sharp-rs.',
      );
    }
    return next;
  }

  /// Resizes the image to [width] and/or [height] pixels.
  ///
  /// At least one of [width] or [height] must be provided and greater than 0.
  /// Optional [fit], [background], and [withoutEnlargement] configure the
  /// corresponding pipeline-wide resize options.
  Sharp resize({
    int? width,
    int? height,
    Fit? fit,
    SharpColor? background,
    bool? withoutEnlargement,
  }) {
    if (width == null && height == null) {
      throw const SharpInvalidArgumentException(
        'resize requires at least one of width or height',
      );
    }
    if ((width != null && (width <= 0 || width > _maxU32)) ||
        (height != null && (height <= 0 || height > _maxU32))) {
      throw const SharpInvalidArgumentException(
        'resize width and height must be positive 32-bit unsigned integers',
      );
    }
    return _copyWith(
      ops: [
        ..._ops,
        ffi.SharpOpDto.resize(width: width, height: height),
      ],
      fit: _mergeFit(fit),
      background: _mergeBackground(background),
      withoutEnlargement: withoutEnlargement ?? _withoutEnlargement,
    );
  }

  /// Sets the pipeline-wide [Fit] strategy used by [resize].
  Sharp fit(Fit fit) => _copyWith(fit: fit);

  /// Sets the pipeline-wide background [color] used by `Fit.contain`,
  /// [extend], and arbitrary-angle [rotate].
  Sharp background(SharpColor color) => _copyWith(background: color);

  /// Prevents [resize] from enlarging the image beyond its input dimensions.
  Sharp withoutEnlargement() => _copyWith(withoutEnlargement: true);

  /// Extracts (crops) a rectangular region from the image.
  Sharp extract({
    required int left,
    required int top,
    required int width,
    required int height,
  }) {
    if (left < 0 ||
        top < 0 ||
        width <= 0 ||
        height <= 0 ||
        left > _maxU32 ||
        top > _maxU32 ||
        width > _maxU32 ||
        height > _maxU32) {
      throw const SharpInvalidArgumentException(
        'extract requires 32-bit unsigned left/top >= 0 and width/height > 0',
      );
    }
    return _addOp(
      ffi.SharpOpDto.extract(
        left: left,
        top: top,
        width: width,
        height: height,
      ),
    );
  }

  /// Alias for [extract].
  Sharp crop({
    required int left,
    required int top,
    required int width,
    required int height,
  }) => extract(left: left, top: top, width: width, height: height);

  /// Rotates the image clockwise by [degrees].
  ///
  /// Exact multiples of 90° (including negative angles such as `-90`) use
  /// `sharp-rs`'s fast lossless orthogonal rotation path. A rotation of `0°`
  /// (or any multiple of `360°`) is a no-op. Arbitrary angles use affine
  /// rotation filled with the pipeline [background].
  Sharp rotate(double degrees, {SharpColor? background}) {
    if (!degrees.isFinite) {
      throw const SharpInvalidArgumentException(
        'rotate degrees must be a finite number',
      );
    }
    final mergedBg = _mergeBackground(background);
    final normalized = ((degrees % 360) + 360) % 360;
    if (normalized == 0) {
      return mergedBg == _background ? this : _copyWith(background: mergedBg);
    }
    if (normalized == 90) {
      return _copyWith(
        ops: [
          ..._ops,
          const ffi.SharpOpDto.rotate(angle: ffi.AngleDto.d90),
        ],
        background: mergedBg,
      );
    }
    if (normalized == 180) {
      return _copyWith(
        ops: [
          ..._ops,
          const ffi.SharpOpDto.rotate(angle: ffi.AngleDto.d180),
        ],
        background: mergedBg,
      );
    }
    if (normalized == 270) {
      return _copyWith(
        ops: [
          ..._ops,
          const ffi.SharpOpDto.rotate(angle: ffi.AngleDto.d270),
        ],
        background: mergedBg,
      );
    }
    return _copyWith(
      ops: [
        ..._ops,
        ffi.SharpOpDto.rotateAngle(degrees: degrees),
      ],
      background: mergedBg,
    );
  }

  /// Flips the image vertically (about the X axis).
  Sharp flip() => _addOp(const ffi.SharpOpDto.flip());

  /// Flops the image horizontally (about the Y axis).
  Sharp flop() => _addOp(const ffi.SharpOpDto.flop());

  /// Rotates/flips the image according to its EXIF orientation tag.
  ///
  /// Always runs first in the pipeline, matching `sharp-rs`.
  Sharp autoOrient() => _addOp(const ffi.SharpOpDto.autoOrient());

  /// Converts the image to 8-bit grayscale.
  Sharp grayscale() => _addOp(const ffi.SharpOpDto.grayscale());

  /// Applies a Gaussian blur with standard deviation [sigma].
  Sharp blur(double sigma) {
    if (!sigma.isFinite || sigma <= 0) {
      throw const SharpInvalidArgumentException(
        'blur sigma must be a finite positive number',
      );
    }
    return _addOp(ffi.SharpOpDto.blur(sigma: sigma));
  }

  /// Sharpens the image using an unsharp mask with standard deviation [sigma].
  Sharp sharpen(double sigma) {
    if (!sigma.isFinite || sigma <= 0) {
      throw const SharpInvalidArgumentException(
        'sharpen sigma must be a finite positive number',
      );
    }
    return _addOp(ffi.SharpOpDto.sharpen(sigma: sigma));
  }

  /// Inverts the image colours (negative).
  Sharp negate() => _addOp(const ffi.SharpOpDto.negate());

  /// Trims "boring" border pixels similar to the top-left pixel within
  /// [threshold].
  Sharp trim({double threshold = 10.0}) {
    if (!threshold.isFinite || threshold < 0) {
      throw const SharpInvalidArgumentException(
        'trim threshold must be a finite non-negative number',
      );
    }
    return _addOp(ffi.SharpOpDto.trim(threshold: threshold));
  }

  /// Pads the image edges by [top], [right], [bottom], and [left] pixels using
  /// the pipeline [background] colour.
  Sharp extend({
    int top = 0,
    int right = 0,
    int bottom = 0,
    int left = 0,
    SharpColor? background,
  }) {
    if (top < 0 ||
        right < 0 ||
        bottom < 0 ||
        left < 0 ||
        top > _maxU32 ||
        right > _maxU32 ||
        bottom > _maxU32 ||
        left > _maxU32) {
      throw const SharpInvalidArgumentException(
        'extend padding values must be non-negative 32-bit unsigned integers',
      );
    }
    return _copyWith(
      ops: [
        ..._ops,
        ffi.SharpOpDto.extend(
          top: top,
          right: right,
          bottom: bottom,
          left: left,
        ),
      ],
      background: _mergeBackground(background),
    );
  }

  /// Merges any alpha transparency channel with [background].
  Sharp flatten(SharpColor background) =>
      _addOp(ffi.SharpOpDto.flatten(background: background.toDto()));

  /// Adjusts [brightness], [saturation], and [hue] (in degrees).
  Sharp modulate({
    double brightness = 1.0,
    double saturation = 1.0,
    double hue = 0.0,
  }) {
    if (!brightness.isFinite || !saturation.isFinite || !hue.isFinite) {
      throw const SharpInvalidArgumentException(
        'modulate arguments must be finite numbers',
      );
    }
    return _addOp(
      ffi.SharpOpDto.modulate(
        brightness: brightness,
        saturation: saturation,
        hue: hue,
      ),
    );
  }

  /// Composites an [overlay] image over the current image.
  Sharp composite(SharpOverlay overlay) =>
      _addOp(ffi.SharpOpDto.composite(overlay: overlay.toDto()));

  /// Sets the output encoding [format], optional [quality] (`1..=100`), and
  /// [animated] flag.
  Sharp format(SharpFormat format, {int? quality, bool? animated}) {
    _validateQuality(quality);
    return _copyWith(
      format: format,
      quality: quality ?? _quality,
      animated: animated ?? _animated,
    );
  }

  /// Encodes output as JPEG with optional [quality] (`1..=100`, default 80).
  Sharp jpeg({int? quality}) => format(SharpFormat.jpeg, quality: quality);

  /// Encodes output as lossless PNG.
  Sharp png() => format(SharpFormat.png);

  /// Encodes output as WebP with optional [quality] (`1..=100`, default 80).
  Sharp webp({int? quality}) => format(SharpFormat.webp, quality: quality);

  /// Encodes output as AVIF with optional [quality] (`1..=100`, default 50).
  Sharp avif({int? quality}) => format(SharpFormat.avif, quality: quality);

  /// Encodes output as GIF, optionally preserving multi-frame animation via
  /// [animated].
  Sharp gif({bool animated = false}) =>
      format(SharpFormat.gif, animated: animated);

  /// Sets output encoder quality (`1..=100`).
  Sharp quality(int quality) {
    _validateQuality(quality);
    return _copyWith(quality: quality);
  }

  /// Enables multi-frame animated input/output processing (e.g. GIF/WebP).
  Sharp animated() => _copyWith(animated: true);

  /// Preserves input EXIF/XMP/IPTC metadata in the encoded output.
  Sharp keepMetadata() => _copyWith(keepMetadata: true);

  /// Sets a custom EXIF [tag] to [value] on the encoded output.
  Sharp withExif(String tag, String value) => _copyWith(
    exif: [
      ..._exif,
      ffi.ExifEntryDto(tag: tag, value: value),
    ],
  );

  /// Rejects inputs whose width * height exceeds [pixels]. Pass `0` to disable.
  Sharp limitInputPixels(int pixels) {
    if (pixels < 0) {
      throw const SharpInvalidArgumentException(
        'limitInputPixels must be >= 0',
      );
    }
    return _copyWith(limitInputPixels: pixels);
  }

  /// Rejects inputs with more than [channels] bands/channels.
  Sharp limitInputChannels(int channels) {
    if (channels < 0 || channels > _maxU32) {
      throw const SharpInvalidArgumentException(
        'limitInputChannels must be between 0 and 4294967295',
      );
    }
    return _copyWith(limitInputChannels: channels);
  }

  /// Rejects resize outputs exceeding [pixels].
  Sharp limitOutputPixels(int pixels) {
    if (pixels < 0) {
      throw const SharpInvalidArgumentException(
        'limitOutputPixels must be >= 0',
      );
    }
    return _copyWith(limitOutputPixels: pixels);
  }

  /// Sets the severity threshold at which corrupt/truncated inputs fail.
  Sharp failOn(FailOn level) => _copyWith(failOn: level);

  /// Enables SVG decoding.
  ///
  /// **Security warning:** Only call this for trusted SVG inputs. Crafted SVGs
  /// with deeply nested references can exhaust stack space or CPU time in
  /// `libvips`.
  Sharp allowSvg() => _copyWith(allowSvg: true);

  /// Bounds how long the pipeline may execute before aborting cooperatively
  /// with [SharpTimeoutException].
  Sharp timeout(Duration duration) {
    if (duration.isNegative) {
      throw const SharpInvalidArgumentException(
        'timeout duration must not be negative',
      );
    }
    return _copyWith(timeout: duration);
  }

  static void _validateQuality(int? quality) {
    if (quality != null && (quality < 1 || quality > 100)) {
      throw const SharpInvalidArgumentException(
        'quality must be between 1 and 100',
      );
    }
  }

  ffi.PipelineSpecDto _toSpecDto() => ffi.PipelineSpecDto(
    input: _input,
    ops: _ops,
    fit: _fit?.toDto(),
    background: _background?.toDto(),
    withoutEnlargement: _withoutEnlargement,
    format: _format?.toDto(),
    quality: _quality,
    animated: _animated,
    keepMetadata: _keepMetadata,
    exif: _exif,
    limitInputPixels: _limitInputPixels != null
        ? BigInt.from(_limitInputPixels)
        : null,
    limitInputChannels: _limitInputChannels,
    limitOutputPixels: _limitOutputPixels != null
        ? BigInt.from(_limitOutputPixels)
        : null,
    failOn: _failOn?.toDto(),
    allowSvg: _allowSvg,
    timeoutMs: _timeout != null ? BigInt.from(_timeout.inMilliseconds) : null,
  );

  Future<T> _run<T>(
    SharpCancelToken? cancelToken,
    Future<T> Function(ffi.PipelineSpecDto spec, BigInt? taskId) invoke,
  ) async {
    if (cancelToken?.isCancelled ?? false) {
      throw const SharpCancelledException();
    }
    await ensureInitialized();
    // Re-check after the async gap in case cancel() was called synchronously
    // right after invoking toBytes()/toFile()/metadata().
    if (cancelToken?.isCancelled ?? false) {
      throw const SharpCancelledException();
    }
    final taskId = cancelToken?.attachTask();
    try {
      return await invoke(_toSpecDto(), taskId);
    } on ffi.SharpErrorDto catch (err) {
      throw exceptionFromDto(err);
    } finally {
      if (taskId != null) {
        cancelToken?.detachTask(taskId);
      }
    }
  }

  /// Executes the pipeline and returns the encoded image bytes.
  Future<Uint8List> toBytes({SharpCancelToken? cancelToken}) => _run(
    cancelToken,
    (spec, taskId) => ffi.executeToBytes(spec: spec, taskId: taskId),
  );

  /// Executes the pipeline and writes the encoded image to [path].
  Future<void> toFile(String path, {SharpCancelToken? cancelToken}) => _run(
    cancelToken,
    (spec, taskId) =>
        ffi.executeToFile(spec: spec, outputPath: path, taskId: taskId),
  );

  /// Reads input header metadata without decoding the full pixel buffer.
  Future<ImageMetadata> metadata({SharpCancelToken? cancelToken}) async {
    final dto = await _run(
      cancelToken,
      (spec, taskId) => ffi.executeMetadata(spec: spec, taskId: taskId),
    );
    return metadataFromDto(dto);
  }

  /// Streams encoded image chunks from `libvips` as they are produced.
  ///
  /// Cancelling the returned stream subscription (for example via `stream.first`
  /// or `sub.cancel()`) automatically aborts the underlying Rust / `libvips`
  /// pipeline cooperatively.
  ///
  /// Note: Because `flutter_rust_bridge` posts chunks asynchronously across the
  /// Dart isolate port, a paused or very slow consumer may still buffer chunks
  /// in the Dart receive port until consumed.
  Stream<Uint8List> toStream({SharpCancelToken? cancelToken}) async* {
    if (cancelToken?.isCancelled ?? false) {
      throw const SharpCancelledException();
    }
    await ensureInitialized();
    if (cancelToken?.isCancelled ?? false) {
      throw const SharpCancelledException();
    }

    // Always allocate an internal taskId so early stream cancellation aborts
    // the Rust blocking pipeline even when no SharpCancelToken is provided.
    final taskId = SharpCancelToken.allocateTaskId();
    cancelToken?.attachExistingTask(taskId);
    var completed = false;
    try {
      await for (final event in ffi.executeToStream(
        spec: _toSpecDto(),
        taskId: taskId,
      )) {
        switch (event) {
          case ffi.SharpStreamEventDto_Chunk(:final field0):
            yield field0;
          case ffi.SharpStreamEventDto_Error(:final field0):
            completed = true;
            throw exceptionFromDto(field0);
        }
      }
      completed = true;
    } finally {
      cancelToken?.detachTask(taskId);
      if (!completed) {
        ffi.cancelTask(taskId: taskId);
      }
    }
  }

  /// Produces multiple output variants from this pipeline's input in a single
  /// FFI call, avoiding repeated input-byte copies across FFI.
  ///
  /// Each builder callback in [variants] receives `this` pipeline (with any
  /// shared base operations already configured) and returns the variant
  /// pipeline to encode. Variants execute concurrently in Rust, bounded by
  /// `Sharp.configure(maxPipelines: ...)`, and results are returned in the
  /// same order as [variants].
  ///
  /// ```dart
  /// final [thumb, hero] = await Sharp.fromBytes(upload)
  ///     .autoOrient()
  ///     .batch([
  ///       (s) => s.resize(width: 400).webp(quality: 75),
  ///       (s) => s.resize(width: 1600).webp(quality: 85),
  ///     ]);
  /// ```
  Future<List<Uint8List>> batch(
    List<Sharp Function(Sharp base)> variants, {
    SharpCancelToken? cancelToken,
  }) async {
    if (variants.isEmpty) {
      return const <Uint8List>[];
    }
    // Use an empty placeholder input per variant so the real bytes cross FFI once.
    final placeholder = _copyWith();
    final emptyInput = ffi.SharpInputDto.bytes(Uint8List(0));
    final variantDtos = <ffi.PipelineSpecDto>[
      for (final buildVariant in variants)
        buildVariant(placeholder)._toSpecDtoWithInput(emptyInput),
    ];

    if (cancelToken?.isCancelled ?? false) {
      throw const SharpCancelledException();
    }
    await ensureInitialized();
    if (cancelToken?.isCancelled ?? false) {
      throw const SharpCancelledException();
    }
    final taskId = cancelToken?.attachTask();
    try {
      return await ffi.executeBatchToBytes(
        input: _input,
        variants: variantDtos,
        taskId: taskId,
      );
    } on ffi.SharpErrorDto catch (err) {
      throw exceptionFromDto(err);
    } finally {
      if (taskId != null) {
        cancelToken?.detachTask(taskId);
      }
    }
  }

  ffi.PipelineSpecDto _toSpecDtoWithInput(ffi.SharpInputDto overrideInput) =>
      ffi.PipelineSpecDto(
        input: overrideInput,
        ops: _ops,
        fit: _fit?.toDto(),
        background: _background?.toDto(),
        withoutEnlargement: _withoutEnlargement,
        format: _format?.toDto(),
        quality: _quality,
        animated: _animated,
        keepMetadata: _keepMetadata,
        exif: _exif,
        limitInputPixels: _limitInputPixels != null
            ? BigInt.from(_limitInputPixels)
            : null,
        limitInputChannels: _limitInputChannels,
        limitOutputPixels: _limitOutputPixels != null
            ? BigInt.from(_limitOutputPixels)
            : null,
        failOn: _failOn?.toDto(),
        allowSvg: _allowSvg,
        timeoutMs: _timeout != null
            ? BigInt.from(_timeout.inMilliseconds)
            : null,
      );
}
