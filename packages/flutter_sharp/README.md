# flutter_sharp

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

- **Desktop (v0.1):** macOS, Linux, Windows (bundles `libflutter_sharp_bridge` and `libvips`).
- **Mobile (planned):** Android and iOS (dynamic `libvips`).

## License

Apache-2.0. The bundled `libvips` shared library is LGPL-3.0-or-later and dynamically linked; see [THIRD_PARTY_LICENSES](THIRD_PARTY_LICENSES).
