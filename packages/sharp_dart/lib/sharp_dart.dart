/// High-performance image processing for Dart powered by `sharp-rs` and
/// `libvips`, with a fluent `sharp`-style API.
///
/// ```dart
/// import 'package:sharp_dart/sharp_dart.dart';
///
/// final bytes = await Sharp.fromFile('photo.jpg')
///     .autoOrient()
///     .resize(width: 800, height: 600, fit: Fit.cover)
///     .webp(quality: 80)
///     .toBytes();
/// ```
library;

export 'src/cancel_token.dart' show SharpCancelToken;
export 'src/exceptions.dart'
    show
        SharpCancelledException,
        SharpEngineException,
        SharpException,
        SharpInputDimensionsTooLargeException,
        SharpInputTooLargeException,
        SharpInvalidArgumentException,
        SharpIoException,
        SharpOutputTooLargeException,
        SharpTimeoutException,
        SharpTooManyChannelsException,
        SharpUnknownException,
        SharpUnsupportedInputException;
export 'src/sharp.dart' show Sharp;
export 'src/types.dart'
    show
        BlendMode,
        FailOn,
        Fit,
        Gravity,
        ImageMetadata,
        SharpColor,
        SharpFormat,
        SharpOverlay;
