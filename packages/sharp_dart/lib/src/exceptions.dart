import 'package:meta/meta.dart';

import 'rust/api.dart' as ffi;

/// Base class for all exceptions thrown by `sharp_dart` / `flutter_sharp`.
///
/// Exhaustive pattern matching is supported via `switch (e)`.
sealed class SharpException implements Exception {
  /// Creates a [SharpException] with a human-readable [message].
  const SharpException(this.message);

  /// Diagnostic description of the error.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// A pipeline argument or output configuration was rejected before image work
/// ran.
final class SharpInvalidArgumentException extends SharpException {
  /// Creates a [SharpInvalidArgumentException].
  const SharpInvalidArgumentException(super.message);
}

/// The input image format is not supported (or SVG was provided without
/// calling `allowSvg()`).
final class SharpUnsupportedInputException extends SharpException {
  /// Creates a [SharpUnsupportedInputException].
  const SharpUnsupportedInputException(this.format)
    : super(
        format == 'svg'
            ? 'SVG input is disabled; only call allowSvg() for trusted SVG'
            : 'Unsupported input format: $format',
      );

  /// The detected format name (for example `svg` or `pdf`).
  final String format;
}

/// The underlying `libvips` engine reported a failure.
///
/// **Security note:** `libvips` shares one error buffer per process, so under
/// heavy concurrent failures [message] may omit details or include text from
/// another pipeline. Log [message] for diagnostics rather than returning it
/// directly to untrusted end users.
final class SharpEngineException extends SharpException {
  /// Creates a [SharpEngineException].
  const SharpEngineException({
    required this.operation,
    required String message,
  }) : super('$operation failed: $message');

  /// The stage that failed (such as `init`, `open`, `load`, or `process`).
  final String operation;
}

/// An input dimension exceeded the maximum allowed side length.
final class SharpInputDimensionsTooLargeException extends SharpException {
  /// Creates a [SharpInputDimensionsTooLargeException].
  const SharpInputDimensionsTooLargeException({
    required this.width,
    required this.height,
    required this.limit,
  }) : super(
         'Input is ${width}x$height, exceeding the maximum side limit of $limit',
       );

  /// Input width in pixels.
  final int width;

  /// Input height in pixels.
  final int height;

  /// Configured maximum side length in pixels.
  final int limit;
}

/// The input contains more channels than allowed by `limitInputChannels`.
final class SharpTooManyChannelsException extends SharpException {
  /// Creates a [SharpTooManyChannelsException].
  const SharpTooManyChannelsException({
    required this.channels,
    required this.limit,
  }) : super('Input has $channels channels, exceeding the limit of $limit');

  /// Number of channels reported in the input header.
  final int channels;

  /// Configured channel limit.
  final int limit;
}

/// A resize operation would produce more pixels than allowed by
/// `limitOutputPixels`.
final class SharpOutputTooLargeException extends SharpException {
  /// Creates a [SharpOutputTooLargeException].
  const SharpOutputTooLargeException({
    required this.pixels,
    required this.limit,
  }) : super('Output would have $pixels pixels, exceeding the limit of $limit');

  /// Resulting pixel count.
  final int pixels;

  /// Configured output pixel limit.
  final int limit;
}

/// The input pixel count exceeds `limitInputPixels`.
final class SharpInputTooLargeException extends SharpException {
  /// Creates a [SharpInputTooLargeException].
  const SharpInputTooLargeException({required this.pixels, required this.limit})
    : super('Input has $pixels pixels, exceeding the limit of $limit');

  /// Input width multiplied by height.
  final int pixels;

  /// Configured input pixel limit.
  final int limit;
}

/// Reading an input file or writing an output file failed.
final class SharpIoException extends SharpException {
  /// Creates a [SharpIoException].
  const SharpIoException({required this.path, required String message})
    : super('$path: $message');

  /// The file path involved in the failed I/O operation.
  final String path;
}

/// The pipeline was cancelled via [SharpCancelToken] before it completed.
final class SharpCancelledException extends SharpException {
  /// Creates a [SharpCancelledException].
  const SharpCancelledException() : super('Pipeline was cancelled');
}

/// The pipeline exceeded the duration configured with `timeout(...)`.
final class SharpTimeoutException extends SharpException {
  /// Creates a [SharpTimeoutException].
  const SharpTimeoutException() : super('Pipeline timed out');
}

/// Fallback exception for unrecognized or future `sharp-rs` error variants.
final class SharpUnknownException extends SharpException {
  /// Creates a [SharpUnknownException].
  const SharpUnknownException(super.message);
}

/// Maps an FRB-generated [ffi.SharpErrorDto] to a typed [SharpException].
@internal
SharpException exceptionFromDto(ffi.SharpErrorDto dto) => switch (dto) {
  ffi.SharpErrorDto_InvalidArgument(:final message) =>
    SharpInvalidArgumentException(message),
  ffi.SharpErrorDto_UnsupportedInput(:final format) =>
    SharpUnsupportedInputException(format),
  ffi.SharpErrorDto_Vips(:final operation, :final message) =>
    SharpEngineException(operation: operation, message: message),
  ffi.SharpErrorDto_InputDimensionsTooLarge(
    :final width,
    :final height,
    :final limit,
  ) =>
    SharpInputDimensionsTooLargeException(
      width: width,
      height: height,
      limit: limit,
    ),
  ffi.SharpErrorDto_TooManyChannels(:final channels, :final limit) =>
    SharpTooManyChannelsException(channels: channels, limit: limit),
  ffi.SharpErrorDto_OutputTooLarge(:final pixels, :final limit) =>
    SharpOutputTooLargeException(
      pixels: pixels.toInt(),
      limit: limit.toInt(),
    ),
  ffi.SharpErrorDto_InputTooLarge(:final pixels, :final limit) =>
    SharpInputTooLargeException(
      pixels: pixels.toInt(),
      limit: limit.toInt(),
    ),
  ffi.SharpErrorDto_Io(:final path, :final message) => SharpIoException(
    path: path,
    message: message,
  ),
  ffi.SharpErrorDto_Cancelled() => const SharpCancelledException(),
  ffi.SharpErrorDto_TimedOut() => const SharpTimeoutException(),
  ffi.SharpErrorDto_Unknown(:final message) => SharpUnknownException(message),
};
