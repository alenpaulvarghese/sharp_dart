## 0.2.1

* Fixed `Sharp.toStream()` error delivery and early consumer cancellation (streams now emit typed `SharpException`s directly without unhandled Zone errors and abort in-flight `libvips` tasks on early cancel).
* Eliminated `N×` input buffer cloning in `Sharp.batch()` via shared `Arc<[u8]>` + `Cursor`.
* Hardened `ACTIVE_TASKS` cancellation registry with poison recovery, `TaskGuard` drop abort, 5s TTL + 256-entry cap, and `shrink_to_fit()`.
* Added optional `maxBytes` guard to `Sharp.fromStream()` and capped default mobile `concurrency = 2` alongside `maxPipelines = 2`.

## 0.2.0

* Added true scanline streaming output via `Sharp.toStream()` backed by `sharp-rs`'s `to_async_writer` and `Sharp.fromStream()`.
* Added single-transfer concurrent multi-variant `Sharp.batch(...)` to generate multiple outputs without repeating FFI input byte copies.
* Added runnable `example/example.dart` and README badges.

## 0.1.1

* Added Dart Build Hook (`hook/build.dart`) for automatic SHA-256 verified prebuilt binary downloads (macOS, Linux, Windows, Android).
* Added `.dart_tool/hooks_runner` discovery fallback in `loader.dart`.
* Added `-Wl,-headerpad_max_install_names` for macOS Dart Build Hooks `install_name_tool` compatibility.

## 0.1.0

* Initial release of `sharp_dart` powered by `sharp-rs` (`v0.4`) and `flutter_rust_bridge` (`v2.13`).
* Immutable fluent `Sharp` builder with resize, extract/crop, rotate, flip/flop, auto-orient, blur, sharpen, grayscale, negate, trim, extend, flatten, modulate, composite, and JPEG/PNG/WebP/AVIF/GIF encoding.
* Async non-blocking execution (`toBytes`, `toFile`, `metadata`) with `SharpCancelToken` cooperative cancellation and global `Sharp.configure`.
* Exhaustive `sealed class SharpException` error hierarchy.
