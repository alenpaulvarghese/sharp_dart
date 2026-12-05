# `flutter_sharp` Implementation TODOs

Tracks the end-to-end buildout of `flutter_sharp` based on [PRD.md](PRD.md).

---

## Prerequisites & Environment Setup
- [x] Verify Rust toolchain (`rustc >= 1.88`, edition 2024) — `rustc 1.91.1`
- [x] Verify Flutter & Dart SDK versions — `Flutter 3.35.6` / `Dart 3.9.2`
- [x] Install `flutter_rust_bridge_codegen` (v2.13.0)
- [x] Initialize git repository and workspace scaffolding in `/Users/alenpaulvarghese/dev/flutter_sharp`

---

## Milestone 0: Packaging & FFI Spike
*Goal: Prove FRB v2 + `sharp-rs` + sibling `libvips` shared library bundling works on desktop.*

- [x] Scaffold minimal Rust bridge crate (`rust/`) depending on `sharp-rs = { version = "0.4", features = ["bundled", "tokio"] }` and `flutter_rust_bridge = "2.13.0"`
- [x] Configure `rust/build.rs` with platform rpath flags (`-Wl,-rpath,@loader_path` + `@rpath` install name on macOS, `-Wl,-rpath,$ORIGIN` on Linux)
- [x] Generate Dart bindings with `flutter_rust_bridge_codegen`
- [x] **Decision Gate:** Confirmed `enable-native-assets` is unavailable on Flutter 3.35.6 stable → implemented monorepo split (`sharp_dart` pure-Dart core + `flutter_sharp` Flutter FFI plugin bundling both `libflutter_sharp_bridge` and `libvips` via CocoaPods script phase on macOS & CMakeLists on Linux/Windows)
- [x] Verified `dart test`, `flutter test`, and `flutter build macos --debug` bundle both `libflutter_sharp_bridge.dylib` and `libvips-cpp.8.18.8.dylib` inside `flutter_sharp.framework/Versions/A/Frameworks/`
- [ ] Set up GitHub Actions CI matrix (clean macOS, Ubuntu, Windows runners *without* system `libvips`)

---

## Milestone 1: Core Rust Bridge & Pure-Dart API (`sharp_dart`)

### 1.1 Rust Bridge Crate (`rust/`)
- [x] Define FRB-friendly DTOs (`PipelineSpecDto`, `SharpInputDto`, `SharpOpDto`, `OverlayDto`, `GravityDto`, `BlendModeDto`, `FitDto`, `FailOnDto`, `FormatDto`, `ColorDto`, `MetadataDto`, `SharpErrorDto`)
- [x] Implement DTO → `sharp_rs::Sharp` mapper (zero duplicated image logic, zero `unsafe`)
- [x] Implement `SharpError` → `SharpErrorDto` mapping covering all `sharp-rs` variants + `Unknown` fallback for `#[non_exhaustive]`
- [x] Implement async terminal endpoints (`execute_to_bytes`, `execute_to_file`, `execute_metadata`)
- [x] Implement cooperative cancellation registry (`task_id` → `TaskState` with `AbortHandle` + early-cancel TTL tracking) and sync `cancel_task`
- [x] Expose sync global config endpoints: `set_max_pipelines(u32)` and `set_concurrency(u32)`
- [x] Run `flutter_rust_bridge_codegen` and commit generated bindings

### 1.2 Dart Fluent API (`packages/sharp_dart`)
- [x] Implement `Sharp.initialize()` (idempotent + lazy auto-init) and `Sharp.configure({int? maxPipelines, int? concurrency})`
- [x] Implement immutable fluent `Sharp` builder (`fromBytes`, `fromFile`, `resize`, `fit`, `background`, `withoutEnlargement`, `extract`/`crop`, `autoOrient`, `rotate`, `flip`, `flop`, `grayscale`, `blur`, `sharpen`, `negate`, `trim`, `extend`, `flatten`, `modulate`, `composite`, `jpeg`/`png`/`webp`/`avif`/`gif`/`format`/`quality`/`animated`, `keepMetadata`, `withExif`, `limitInputPixels`/`limitInputChannels`/`limitOutputPixels`, `failOn`, `allowSvg`, `timeout`, `toBytes`, `toFile`, `metadata`)
- [x] Implement `SharpCancelToken` (`cancel()`, `isCancelled`, immediate & early-cancel handling)
- [x] Implement `sealed class SharpException` hierarchy and DTO-to-exception mapper
- [x] Implement value types (`SharpColor`, `ImageMetadata`, `SharpOverlay`, enums) with `u32`/`i32` bounds validation and full dartdoc

### 1.3 Testing, Fuzzing & Memory Leak Verification
- [x] Write unit & transform tests (`packages/sharp_dart/test/sharp_dart_test.dart`)
- [x] Write deterministic fuzz & memory leak regression suite (`packages/sharp_dart/test/fuzz_and_memory_test.dart`) — 233 malformed/corrupted payloads (466 FFI calls), extreme params, concurrent cancel stress, and bounded RSS plateau check (+2.22 MB across 200 full 1024×1024 pipelines)
- [ ] Add multi-fixture parity tests ported directly from `sharp-rs` test fixtures (EXIF orientation 1–8, animated GIF, CMYK, ICC profiles)

---

## Milestone 2: Flutter Wrapper, Docs & v0.1 Release (`flutter_sharp`)

- [x] Create `packages/flutter_sharp` re-exporting `sharp_dart`
- [x] Add Flutter adapters (`SharpColor` ↔ `ui.Color` extensions, `SharpImageProvider` with automatic `SharpCancelToken` cancellation)
- [x] Build runnable Flutter macOS desktop example app (`packages/flutter_sharp/example/`)
- [x] Add `README.md`, `CHANGELOG.md`, `LICENSE` (Apache-2.0), and `THIRD_PARTY_LICENSES` (LGPL-3.0-or-later for `libvips`)
- [x] Verify `dart analyze` (0 issues across all packages) and `dart pub publish --dry-run` (0 warnings on both `sharp_dart` and `flutter_sharp`)
- [ ] Set up GitHub Actions release workflow building checksum-pinned prebuilt bridge + `libvips` archives for macOS, Linux, and Windows
- [ ] Run and publish reproducible benchmarks comparing `flutter_sharp` vs `package:image`
- [ ] Push to remote & publish `0.1.0` to `pub.dev`

---

## Milestone 3: Mobile Support (Android & iOS)

- [x] Add Android FFI plugin build configuration (`packages/flutter_sharp/android/build.gradle`, `build_rust_android.sh`, `AndroidManifest.xml`) and Rust `android` SONAME/rpath flags
- [x] Add iOS FFI plugin build configuration (`packages/flutter_sharp/ios/flutter_sharp.podspec`, `build_rust_ios.sh`, `Classes/flutter_sharp.c`) bundling dynamically linked `libvips` for LGPL-3.0 compliance
- [x] Configure conservative mobile defaults for `maxPipelines` (`2` on Android/iOS unless overridden) and mobile bundle library lookup paths in `loader.dart`
- [x] Verify Rust bridge cross-compilation (`cargo check`) for `aarch64-linux-android` (NDK r27c), `aarch64-apple-ios`, and `aarch64-apple-ios-sim`
- [x] Add GitHub Actions CI (`.github/workflows/ci.yml`) and mobile artifact workflow (`.github/workflows/mobile-libvips.yml`)
- [x] Expand Flutter example app (`packages/flutter_sharp/example`) for macOS, Android, and iOS with full interactive transform showcase UI
- [x] Document Android/iOS `libvips` staging layout in `scripts/README.md`
- [ ] Stage/cross-compile real `libvips` shared libraries for Android (`arm64-v8a`, `armeabi-v7a`, `x86_64`) and dynamic `libvips.xcframework` for iOS
- [ ] Run end-to-end Android emulator and iOS simulator integration tests + TestFlight/App Store codesign check
