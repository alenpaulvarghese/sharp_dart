/// High-performance cross-platform Flutter image processing powered by
/// `sharp-rs` and `libvips`, with a fluent `sharp`-style API.
///
/// Re-exports the pure-Dart `sharp_dart` API and adds Flutter-specific helpers
/// such as [SharpFlutter.fromAsset], [SharpUiImageExt.toUiImage], [SharpImage],
/// [SharpImageProvider], and [SharpColor] ↔ `ui.Color` conversions.
///
/// ```dart
/// import 'package:flutter_sharp/flutter_sharp.dart';
///
/// final bytes = await Sharp.fromFile('photo.jpg')
///     .autoOrient()
///     .resize(width: 800, height: 600, fit: Fit.cover)
///     .webp(quality: 80)
///     .toBytes();
/// ```
library;

export 'package:sharp_dart/sharp_dart.dart';
export 'src/flutter_adapters.dart'
    show
        FlutterColorSharpExt,
        SharpColorFlutterExt,
        SharpFlutter,
        SharpImage,
        SharpImageCacheKey,
        SharpImageProvider,
        SharpUiImageExt;
