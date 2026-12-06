# sharp_dart

[![pub.dev sharp_dart](https://img.shields.io/pub/v/sharp_dart.svg?label=sharp_dart)](https://pub.dev/packages/sharp_dart)
[![pub.dev flutter_sharp](https://img.shields.io/pub/v/flutter_sharp.svg?label=flutter_sharp)](https://pub.dev/packages/flutter_sharp)
[![CI](https://github.com/alenpaulvarghese/sharp_dart/actions/workflows/ci.yml/badge.svg)](https://github.com/alenpaulvarghese/sharp_dart/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)

High-performance cross-platform image processing for Dart and Flutter, powered by [`sharp-rs`](https://github.com/alenpaulvarghese/sharp-rs) and [libvips](https://www.libvips.org/), with a fluent API inspired by and modelled on Node's original [`sharp`](https://github.com/lovell/sharp) via [`flutter_rust_bridge`](https://cjycode.com/flutter_rust_bridge/).

```dart
import 'package:flutter_sharp/flutter_sharp.dart';

final bytes = await Sharp.fromFile('input.jpg')
    .autoOrient()
    .resize(width: 800, height: 600, fit: Fit.cover)
    .webp(quality: 80)
    .toBytes();
```

## Packages

| Package | Description |
| :--- | :--- |
| [`packages/sharp_dart`](packages/sharp_dart) | Pure-Dart image processing core (zero `package:flutter` dependency). Works in Dart CLI, servers, and `dart test`. |
| [`packages/flutter_sharp`](packages/flutter_sharp) | Flutter FFI plugin re-exporting `sharp_dart`, plus Flutter adapters (`SharpImageProvider`, `SharpColor` ↔ `Color`) and desktop bundling. |
| [`rust/`](rust) | Thin `flutter_rust_bridge` crate wrapping `sharp-rs` (`v0.4`) with zero duplicated image processing logic. |

## Features

| Category | API |
| :--- | :--- |
| **Input** | `Sharp.fromFile`, `Sharp.fromBytes` — JPEG, PNG, WebP, AVIF/HEIF, GIF, TIFF, and opt-in SVG (`allowSvg`) |
| **Output** | `jpeg`, `png`, `webp`, `avif`, `gif`, `format`, `quality`, `animated` |
| **Resize** | `resize`, `fit` (`cover`, `contain`, `fill`, `inside`, `outside`), `background`, `withoutEnlargement` |
| **Transform** | `extract` / `crop`, `rotate` (90° fast path + arbitrary angle), `flip`, `flop`, `autoOrient`, `grayscale`, `blur`, `sharpen`, `negate`, `trim`, `extend`, `flatten`, `modulate` |
| **Composite** | `composite` with `SharpOverlay`, `Gravity`, `BlendMode`, and `opacity` |
| **Metadata** | `metadata`, `keepMetadata`, `withExif` |
| **Safety** | `limitInputPixels`, `limitInputChannels`, `limitOutputPixels`, `failOn`, `allowSvg`, `timeout` |
| **Execution** | Non-blocking async `toBytes`, `toFile`, `metadata` with cooperative `SharpCancelToken` cancellation |
| **Errors** | Exhaustive `sealed class SharpException` hierarchy |

## Immutable & Branchable Pipelines

`Sharp` builders are immutable and execute lazily—no FFI call occurs until a terminal method (`toBytes`, `toFile`, `metadata`) is awaited:

```dart
final base = Sharp.fromFile('hero.jpg').autoOrient();

final (thumb, hero) = await (
  base.resize(width: 400).webp(quality: 75).toBytes(),
  base.resize(width: 1600).webp(quality: 85).toBytes(),
).wait;
```

## Cooperative Cancellation

Pass a `SharpCancelToken` to cancel in-flight pipelines when a widget unmounts or a request is aborted. Cancellation aborts the underlying Tokio task in Rust and signals `libvips` via `vips_image_set_kill`:

```dart
final token = SharpCancelToken();
final future = Sharp.fromFile('large.jpg')
    .resize(width: 1200)
    .webp()
    .toBytes(cancelToken: token);

// Later (e.g. on State.dispose):
token.cancel();
```

## Benchmarks

Median of 5 runs resizing a 12 MP (`4000×3000`) JPEG to `800px` wide on Apple Silicon (reproducible via `dart run benchmark/benchmark.dart` in `packages/sharp_dart`):

| Library / Output | Latency | Output Size |
| :--- | ---: | ---: |
| `sharp_dart` (JPEG q80) | **7 ms** (20.7× faster) | 17.4 KB |
| `sharp_dart` (WebP q80) | **21 ms** | 8.1 KB |
| `package:image` (JPEG q80) | 145 ms | 33.6 KB |

## Memory & Concurrency

```dart
await Sharp.configure(
  maxPipelines: 4, // primary lever for bounding peak RSS
  concurrency: 2,  // libvips threads per pipeline
);
```

## Untrusted Input

`flutter_sharp` preserves `sharp-rs`'s hardened defaults:
- **SVG is disabled by default.** Only call `.allowSvg()` for trusted SVG input.
- **Lower `limitInputPixels`** for user uploads (e.g. `.limitInputPixels(40_000_000)`).
- **Use `.timeout(Duration(...))`** for untrusted images.
- **Treat `SharpEngineException.message` as diagnostic log output**, not end-user text, because `libvips` shares one process-wide error buffer.

## Platform Support

| Platform | Status |
| :--- | :--- |
| macOS (`arm64`, `x64`) | Supported (bundled `libvips`) |
| Linux (`x64`, `arm64`) | Supported (bundled `libvips`) |
| Windows (`x64`, `arm64`) | Supported (bundled `libvips`) |
| Android (`arm64-v8a`, `armeabi-v7a`, `x86_64`) | Supported via `LIBVIPS_ANDROID_DIR` (see [scripts/README.md](scripts/README.md)) |
| iOS (`arm64` device & simulator) | Supported via dynamic `LIBVIPS_IOS_DIR` (see [scripts/README.md](scripts/README.md)) |
| Web (WASM) | Not supported (`sharp-rs` wraps native `libvips`) |

## License

`flutter_sharp`, `sharp_dart`, and `sharp-rs` are licensed under **Apache-2.0** (see [LICENSE](LICENSE)).

The bundled prebuilt `libvips` shared library is licensed under **LGPL-3.0-or-later** and is dynamically linked as a separate shared library. See [THIRD_PARTY_LICENSES](THIRD_PARTY_LICENSES) for redistribution requirements.
