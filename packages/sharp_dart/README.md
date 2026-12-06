# sharp_dart

[![pub.dev](https://img.shields.io/pub/v/sharp_dart.svg)](https://pub.dev/packages/sharp_dart)
[![CI](https://github.com/alenpaulvarghese/sharp_dart/actions/workflows/ci.yml/badge.svg)](https://github.com/alenpaulvarghese/sharp_dart/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)

High-performance image processing for Dart powered by [`sharp-rs`](https://github.com/alenpaulvarghese/sharp-rs) and [libvips](https://www.libvips.org/), with a fluent API inspired by and modelled on Node's original [`sharp`](https://github.com/lovell/sharp).

Zero dependency on `package:flutter` — works in Dart CLI tools, server frameworks (Dart Frog, Serverpod), and `dart test`. For Flutter apps, see [`flutter_sharp`](https://pub.dev/packages/flutter_sharp).

## Quickstart

```dart
import 'package:sharp_dart/sharp_dart.dart';

Future<void> main() async {
  final bytes = await Sharp.fromFile('input.jpg')
      .autoOrient()
      .resize(width: 800, height: 600, fit: Fit.cover)
      .blur(1.2)
      .webp(quality: 80)
      .toBytes();

  final meta = await Sharp.fromBytes(bytes).metadata();
  print('${meta.format} ${meta.width}x${meta.height}');
}
```

## Features

- **Immutable fluent builder** (`Sharp.fromFile`, `Sharp.fromBytes`) with zero FFI overhead until a terminal method (`toBytes`, `toFile`, `metadata`) is awaited.
- **Transforms:** `resize`, `fit`, `background`, `withoutEnlargement`, `extract`/`crop`, `rotate`, `flip`, `flop`, `autoOrient`, `grayscale`, `blur`, `sharpen`, `negate`, `trim`, `extend`, `flatten`, `modulate`, `composite`.
- **Formats:** JPEG, PNG, WebP, AVIF, GIF (including animated output), plus TIFF and opt-in SVG inputs.
- **Safety & limits:** `limitInputPixels`, `limitInputChannels`, `limitOutputPixels`, `failOn`, `allowSvg`, `timeout`, and cooperative `SharpCancelToken` cancellation.
- **Typed errors:** Exhaustive `sealed class SharpException` hierarchy.

## Benchmarks

Median of 5 runs resizing a 12 MP (`4000×3000`) JPEG to `800px` wide on Apple Silicon (`dart run benchmark/benchmark.dart`):

| Library / Output | Latency | Output Size |
| :--- | ---: | ---: |
| `sharp_dart` (JPEG q80) | **7 ms** (20.7× faster) | 17.4 KB |
| `sharp_dart` (WebP q80) | **21 ms** | 8.1 KB |
| `package:image` (JPEG q80) | 145 ms | 33.6 KB |

## License

Apache-2.0. The prebuilt `libvips` shared library is LGPL-3.0-or-later and dynamically linked; see [THIRD_PARTY_LICENSES](THIRD_PARTY_LICENSES).
