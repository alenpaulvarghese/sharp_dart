import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sharp_dart/sharp_dart.dart';

/// Conversions between [SharpColor] and Flutter's [ui.Color].
extension SharpColorFlutterExt on SharpColor {
  /// Converts this [SharpColor] to a Flutter [ui.Color].
  ui.Color toFlutterColor() => ui.Color.fromARGB(a, r, g, b);
}

/// Conversions from Flutter's [ui.Color] to [SharpColor].
extension FlutterColorSharpExt on ui.Color {
  /// Converts this Flutter [ui.Color] to a [SharpColor].
  SharpColor toSharpColor() => SharpColor.fromArgb32(toARGB32());
}

/// Flutter-specific entry points for creating [Sharp] pipelines.
abstract final class SharpFlutter {
  /// Loads an image from a Flutter [AssetBundle] (defaulting to [rootBundle])
  /// and returns a [Sharp] pipeline ready to chain.
  static Future<Sharp> fromAsset(String assetKey, {AssetBundle? bundle}) async {
    final data = await (bundle ?? rootBundle).load(assetKey);
    return Sharp.fromBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  }
}

/// Flutter `ui.Image` terminal helper on [Sharp].
extension SharpUiImageExt on Sharp {
  /// Executes this pipeline off the UI isolate and decodes the resulting image
  /// directly into a Flutter [ui.Image].
  ///
  /// The caller is responsible for calling `image.dispose()` when done.
  Future<ui.Image> toUiImage({SharpCancelToken? cancelToken}) async {
    final bytes = await toBytes(cancelToken: cancelToken);
    if (cancelToken?.isCancelled ?? false) {
      throw const SharpCancelledException();
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      codec = await descriptor.instantiateCodec();
      final frame = await codec.getNextFrame();
      if (cancelToken?.isCancelled ?? false) {
        frame.image.dispose();
        throw const SharpCancelledException();
      }
      return frame.image;
    } finally {
      codec?.dispose();
      descriptor?.dispose();
      buffer.dispose();
    }
  }
}

/// Lightweight cache key stored in Flutter's [ImageCache] for
/// [SharpImageProvider].
///
/// Storing only [cacheKey] and [scale] prevents [ImageCache] from retaining
/// the [SharpImageProvider] or any raw input `Uint8List` buffers inside the
/// [Sharp] pipeline.
@immutable
final class SharpImageCacheKey {
  /// Creates a [SharpImageCacheKey].
  const SharpImageCacheKey({required this.cacheKey, required this.scale});

  /// User-provided cache key identifying the pipeline inputs and transforms.
  final Object cacheKey;

  /// Image scale factor.
  final double scale;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SharpImageCacheKey &&
          cacheKey == other.cacheKey &&
          scale == other.scale;

  @override
  int get hashCode => Object.hash(cacheKey, scale);

  @override
  String toString() => 'SharpImageCacheKey($cacheKey, scale: $scale)';
}

/// A Flutter [ImageProvider] that executes a [Sharp] pipeline off the UI
/// isolate and decodes the resulting bytes into a Flutter image.
///
/// Provide a stable [cacheKey] representing the pipeline inputs and transforms
/// so Flutter's [ImageCache] can deduplicate identical requests without
/// retaining raw source image bytes.
@immutable
final class SharpImageProvider extends ImageProvider<SharpImageCacheKey> {
  /// Creates a [SharpImageProvider] backed by [pipeline].
  const SharpImageProvider(
    this.pipeline, {
    required this.cacheKey,
    this.scale = 1.0,
  });

  /// The [Sharp] pipeline to execute.
  final Sharp pipeline;

  /// Cache key used for [ImageCache] equality and hashing.
  final Object cacheKey;

  /// The scale to place in the [ImageInfo] object of the image.
  final double scale;

  @override
  Future<SharpImageCacheKey> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<SharpImageCacheKey>(
        SharpImageCacheKey(cacheKey: cacheKey, scale: scale),
      );

  @override
  ImageStreamCompleter loadImage(
    SharpImageCacheKey key,
    ImageDecoderCallback decode,
  ) {
    final cancelToken = SharpCancelToken();
    var finished = false;
    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(decode, cancelToken, () => finished = true),
      scale: key.scale,
      debugLabel: 'SharpImageProvider(${key.cacheKey})',
      informationCollector: () => <DiagnosticsNode>[
        DiagnosticsProperty<Object>('cacheKey', key.cacheKey),
      ],
    )..addOnLastListenerRemovedCallback(() {
      if (!finished) {
        cancelToken.cancel();
        PaintingBinding.instance.imageCache.evict(key);
      }
    });
  }

  Future<ui.Codec> _loadAsync(
    ImageDecoderCallback decode,
    SharpCancelToken cancelToken,
    VoidCallback onFinished,
  ) async {
    try {
      final bytes = await pipeline.toBytes(cancelToken: cancelToken);
      if (cancelToken.isCancelled) {
        throw const SharpCancelledException();
      }
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      return await decode(buffer);
    } finally {
      onFinished();
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SharpImageProvider &&
          cacheKey == other.cacheKey &&
          scale == other.scale;

  @override
  int get hashCode => Object.hash(cacheKey, scale);

  @override
  String toString() =>
      '${objectRuntimeType(this, 'SharpImageProvider')}($cacheKey, scale: $scale)';
}

/// Convenience widget that displays the output of a [Sharp] pipeline using
/// [SharpImageProvider] with automatic cancellation on disposal.
class SharpImage extends StatelessWidget {
  /// Creates a [SharpImage] widget.
  const SharpImage({
    required this.pipeline,
    required this.cacheKey,
    this.scale = 1.0,
    this.width,
    this.height,
    this.fit,
    this.alignment = Alignment.center,
    this.loadingBuilder,
    this.errorBuilder,
    this.semanticLabel,
    super.key,
  });

  /// The [Sharp] image processing pipeline to render.
  final Sharp pipeline;

  /// Stable cache key used by Flutter's [ImageCache].
  final Object cacheKey;

  /// Image scale factor.
  final double scale;

  /// Optional display width.
  final double? width;

  /// Optional display height.
  final double? height;

  /// How the image should be inscribed into the space allocated during layout.
  final BoxFit? fit;

  /// How to align the image within its bounds.
  final AlignmentGeometry alignment;

  /// Optional builder shown while the pipeline is executing.
  final ImageLoadingBuilder? loadingBuilder;

  /// Optional builder shown if the pipeline throws a [SharpException].
  final ImageErrorWidgetBuilder? errorBuilder;

  /// Optional semantic description for accessibility.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Image(
    image: SharpImageProvider(pipeline, cacheKey: cacheKey, scale: scale),
    width: width,
    height: height,
    fit: fit,
    alignment: alignment,
    loadingBuilder: loadingBuilder,
    errorBuilder: errorBuilder,
    semanticLabel: semanticLabel,
  );
}
