# flutter_sharp

[![pub.dev](https://img.shields.io/pub/v/flutter_sharp.svg)](https://pub.dev/packages/flutter_sharp)
[![CI](https://github.com/alenpaulvarghese/sharp_dart/actions/workflows/ci.yml/badge.svg)](https://github.com/alenpaulvarghese/sharp_dart/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)

High-performance cross-platform Flutter image processing powered by [`sharp-rs`](https://github.com/alenpaulvarghese/sharp-rs) and [libvips](https://www.libvips.org/), exposing a fluent API inspired by and modelled on Node's original [`sharp`](https://github.com/lovell/sharp) via `flutter_rust_bridge`.

## Quickstart

```dart
import 'package:flutter/material.dart';
import 'package:flutter_sharp/flutter_sharp.dart';

final bytes = await Sharp.fromFile('photo.jpg')
    .autoOrient()
    .resize(width: 800, height: 600, fit: Fit.cover)
    .webp(quality: 80)
    .toBytes();
```

### Flutter Widgets & Color Adapters

```dart
Image(
  image: SharpImageProvider(
    Sharp.fromFile('photo.jpg')
        .resize(width: 400, height: 400, fit: Fit.contain)
        .background(Colors.white.toSharpColor())
        .webp(quality: 80),
    cacheKey: 'photo.jpg:400x400',
  ),
)
```

`SharpImageProvider` executes the pipeline off the UI isolate and cancels in-flight work automatically when all listeners are removed.

## Platform Support

- **Desktop:** macOS, Linux, Windows (bundled `libvips` via `sharp-rs`).
- **Mobile:** Android (`arm64-v8a`, `armeabi-v7a`, `x86_64`) and iOS (`arm64` device & simulator) using dynamically linked `libvips` via `LIBVIPS_ANDROID_DIR` / `LIBVIPS_IOS_DIR` (automatic `maxPipelines = 2` mobile default).
- **Web:** Not supported (`sharp-rs` wraps native `libvips`).

## License

Apache-2.0. The bundled `libvips` shared library is LGPL-3.0-or-later and dynamically linked; see [THIRD_PARTY_LICENSES](THIRD_PARTY_LICENSES).
