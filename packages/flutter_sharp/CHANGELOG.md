## 0.2.1

* Fixed `SharpUiImageExt.toUiImage()` double-dispose of `ui.ImmutableBuffer` by using `ui.ImageDescriptor.encoded(...)` with cancellation checks.
* Fixed `SharpImageProvider` pinning raw input `Uint8List`s in Flutter's `ImageCache` by introducing lightweight `SharpImageCacheKey`.
* Evicted cancelled pending `SharpImageProvider` entries and old `MemoryImage` frames in the example app.
* Updated `sharp_dart` dependency to `^0.2.1`.

## 0.2.0

* Added `SharpFlutter.fromAsset(...)`, `Sharp.toUiImage(...)`, and the `SharpImage` widget.
* Added SHA-256 verified prebuilt binary auto-download support to Linux/Windows CMakeLists and macOS/Android build scripts.
* Updated `sharp_dart` dependency to `^0.2.0` (streaming I/O & single-transfer `batch()`).

## 0.1.1

* Updated `sharp_dart` dependency to `^0.1.1` with Dart Build Hooks (`hook/build.dart`) and SHA-256 verified prebuilt binaries.

## 0.1.0

* Initial release of `flutter_sharp` re-exporting `sharp_dart`.
* Added Flutter adapters: `SharpImageProvider` (with automatic `SharpCancelToken` cancellation) and `SharpColor` ↔ `ui.Color` extensions.
* Added macOS, Linux, and Windows desktop FFI plugin build configurations bundling both `flutter_sharp_bridge` and `libvips`.
* Added interactive macOS desktop example app.
