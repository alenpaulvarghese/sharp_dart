# Product Requirements Document (PRD): `flutter_sharp`

**Status:** Draft (Architecture Reviewed)  
**Target Repository:** `/Users/alenpaulvarghese/dev/flutter_sharp`  
**Core Engine Dependency:** `sharp-rs` (`v0.4.x`, crates.io & `/Users/alenpaulvarghese/dev/sharp-rs`)  
**Bridge Technology:** `flutter_rust_bridge` (v2)  
**License:** Apache-2.0 (Dart/Flutter & Rust bridge code); bundled `libvips` shared library is LGPL-3.0-or-later

---

## 1. Executive Summary & Objective

### Goal
Build a high-performance, cross-platform Flutter and Dart image processing package (`flutter_sharp`) powered by **`sharp-rs`** (which wraps `libvips`), exposing an idiomatic, chainable, `sharp`-style fluent API to Dart/Flutter via **`flutter_rust_bridge` (v2)**.

### Problem Statement
Flutter and Dart developers currently face an unsatisfactory trade-off for image processing:
- **Pure-Dart libraries (`package:image`)** decode entire images eagerly into memory, causing high latency and large memory spikes (100–500+ MB on 12–24 MP images) and lacking native AVIF/WebP/TIFF/animated-GIF parity.
- **Platform-channel plugins (`flutter_image_compress`)** delegate to OS-specific encoders (Android `Bitmap`, iOS `ImageIO`), resulting in inconsistent behavior across platforms, limited transform pipelines (no compositing, blur, sharpen, trim, modulate, EXIF control), and no support for desktop or pure-Dart server/CLI environments.

### Solution
Wrap **`sharp-rs`** directly as a Cargo dependency in a **thin Rust bridge crate**—duplicating **zero** image processing logic—and expose a safe, ergonomic, non-blocking Dart fluent API modelled on `sharp` and `sharp-rs`:

```dart
final output = await Sharp.fromFile('photo.jpg')
    .autoOrient()
    .resize(width: 800, height: 600, fit: Fit.cover)
    .blur(1.5)
    .webp(quality: 80)
    .toBytes();
```

---

## 2. Core Principles & Non-Negotiables

1. **Zero Duplicated Image Processing Logic:** `sharp-rs` is the sole image processing dependency. The Rust bridge crate only translates DTOs, manages FRB async execution/cancellation, and maps errors.
2. **Non-Blocking by Default:** All image decoding, transformation, encoding, and metadata reads execute off the Dart UI isolate using `flutter_rust_bridge` async FFI backed by `sharp-rs`'s Tokio blocking pool and concurrency semaphore.
3. **Safe Defaults for Untrusted Input:** Preserve `sharp-rs`'s hardened defaults (`allowSvg = false`, default pixel/dimension/channel limits, strict known-format sniffing, stripped metadata by default).
4. **Zero-Config Developer Experience:** End users on supported targets must not need to manually install `libvips` or compile Rust toolchains (via prebuilt binaries / bundled `libvips`).
5. **Idiomatic Dart Ergonomics:** Fluent, immutable, chainable API with named parameters, `Uint8List`, `Duration`, `Future`, `SharpCancelToken`, and an exhaustive `sealed class SharpException` hierarchy.

---

## 3. Target Platforms & Phased Rollout

`sharp-rs` (`v0.4.0`, `bundled` feature) ships checksum-pinned prebuilt `libvips` 8.18.7 shared libraries for **desktop/server targets** (macOS, Linux, Windows), and supports custom libraries via `LIBVIPS_DIR` or `pkg-config`. Mobile (`Android`, `iOS`) prebuilts are not yet bundled in `sharp-rs-sys`, and Web/WASM cannot link native `libvips` via `sharp-rs`.

| Tier | Platforms | Target Milestone | Distribution Strategy |
| :--- | :--- | :--- | :--- |
| **Tier 1 (MVP)** | macOS (`arm64`, `x64`), Linux (`x64`, `arm64`), Windows (`x64`, `arm64`) — Flutter Desktop + Pure Dart CLI/Server | **M1–M2** | `sharp-rs` `bundled` prebuilt `libvips` + prebuilt Rust bridge binaries (GitHub Releases) via Dart Build Hooks (`hook/build.dart`) |
| **Tier 2 (Mobile)** | Android (`arm64-v8a`, `armeabi-v7a`, `x86_64`), iOS (`arm64` device + `arm64`/`x64` simulator) | **M3** | Cross-compiled `libvips` `.so` (Android) and dynamic `libvips.xcframework` (iOS) fed via `LIBVIPS_DIR` (or upstreamed into `sharp-rs-sys`) |
| **Non-Goal (v1)** | Flutter Web (WASM/JS) | **Out of Scope** | `sharp-rs` wraps native C `libvips`. Documented explicitly as unsupported in v1 (future federated web package could use `wasm-vips` if ever needed). |

---

## 4. Architecture & Key Technical Decisions

### 4.1 Declarative `PipelineSpec` over FFI (vs. Opaque Rust Handles)
**Decision:** Use a **Declarative Pipeline Spec** built in pure Dart and transmitted across FFI in a single call when a terminal method runs.

- **How it works:**
  1. `Sharp` in Dart is an **immutable fluent builder** storing `SharpInput` (`file(path)` or `bytes(Uint8List)`), an ordered `List<SharpOp>`, pipeline options (`fit`, `background`, `withoutEnlargement`, output `format`/`quality`/`animated`, metadata flags), and safety limits (`limitInputPixels`, `limitInputChannels`, `limitOutputPixels`, `failOn`, `allowSvg`, `timeout`).
  2. Calling `.resize()`, `.blur()`, `.rotate()`, etc. returns a new `Sharp` instance in pure Dart—**zero FFI calls** during chaining.
  3. Calling a terminal method (`toBytes()`, `toFile(path)`, `metadata()`) serializes `PipelineSpec` once across `flutter_rust_bridge` into Rust.
  4. The Rust bridge constructs `sharp_rs::Sharp`, replays the recorded ops in exact order, and awaits `to_vec_async()` / `to_file_async()` / `metadata_async()`.

- **Why this wins over opaque Rust handles (`#[frb(opaque)]`):**
  - **Zero native memory leaks:** Abandoned Dart builders require no `.dispose()` and have no GC finalizer races.
  - **1:1 match with `sharp-rs`:** `sharp_rs::Sharp` itself is already a lazy `Vec<Op>` recorder until a terminal method executes.
  - **Reusable / branchable pipelines:** Callers can define a base pipeline and fan out multiple variants cleanly:
    ```dart
    final base = Sharp.fromFile('hero.jpg').autoOrient();
    final (thumb, hero) = await (
      base.resize(width: 400).webp(quality: 75).toBytes(),
      base.resize(width: 1600).webp(quality: 85).toBytes(),
    ).wait;
    ```
  - **Trade-off & Mitigation:** Branching a large `fromBytes(Uint8List)` copies the input buffer across FFI once per terminal call. Document `fromFile` as preferred for large multi-variant jobs; evaluate a `SharpSource` / `batch()` API in v1.1 if benchmarks justify it.

### 4.2 High-Level Data Flow

```mermaid
flowchart LR
    A["Dart UI Isolate / App"] -->|"Build immutable PipelineSpec (pure Dart)"| B["Sharp Builder"]
    B -->|"Single async FFI call (FRB v2)"| C["Thin Rust Bridge Crate"]
    C -->|"Replay ops onto sharp_rs::Sharp"| D["sharp-rs (Tokio spawn_blocking + semaphore)"]
    D -->|"Demand-driven scanlines"| E["libvips C Engine"]
    E -->|"Encoded bytes / Metadata / SharpError"| C
    C -->|"Uint8List / ImageMetadata / SharpException"| A
```

### 4.3 Async Execution, Concurrency, and Cancellation
- **Thread Pools:** FRB v2 runs `pub async fn` on its Tokio runtime. The Rust bridge awaits `sharp-rs`'s `to_vec_async()`, `to_file_async()`, and `metadata_async()` directly (which internally acquire `sharp-rs`'s `set_max_pipelines` semaphore before entering `tokio::task::spawn_blocking`). Do **not** wrap sync `sharp-rs` calls in a separate FRB blocking pool so both concurrency and cancellation stay unified under Tokio.
- **Cooperative Cancellation (`SharpCancelToken`):**
  - Dropping/ignoring a Dart `Future` does **not** drop the underlying Rust `Future` in FRB v2, so `sharp-rs`'s drop-based `vips_image_set_kill` would never fire automatically.
  - Solution: Provide a Dart `SharpCancelToken` passed to terminal methods (`toBytes({SharpCancelToken? cancelToken})`). On the Rust side, each active task registers a `tokio::task::AbortHandle` (or `CancellationToken`) keyed by a monotonic `u64` ID; calling `cancelToken.cancel()` invokes a fast sync FFI call that aborts the task, dropping the `sharp-rs` future and triggering `vips_image_set_kill` cooperatively.
- **Global Configuration:** Expose `Sharp.configure({int? maxPipelines, int? concurrency})` forwarding to `sharp_rs::set_max_pipelines` and `sharp_rs::set_concurrency`.
- **Initialization:** Provide optional idempotent `await Sharp.initialize()` (auto-initialized lazily on first call) so apps can warm up FRB/`libvips` and set limits at startup.

### 4.4 Addressing `sharp-rs` Pipeline-Wide State Semantics
In `sharp-rs` v0.4.0, `fit`, `background`, and `without_enlargement` are **pipeline-wide fields** on `Sharp`, not per-operation fields.
- **Risk:** Allowing independent per-op `background` values (e.g., `.resize(..., background: white).extend(..., background: black)`) would silently overwrite the earlier `background` when replayed onto `sharp_rs::Sharp`.
- **Design Decision:**
  - Expose `.fit(Fit)`, `.background(SharpColor)`, and `.withoutEnlargement()` as pipeline-level methods matching `sharp-rs`.
  - Allow optional `fit`, `background`, and `withoutEnlargement` named parameters on `resize()` (and `background` on `extend()`) for Node `sharp`-like ergonomics, **with Dart-side conflict validation**: if a pipeline sets conflicting `background`/`fit` values across multiple calls, throw `SharpInvalidArgumentException` immediately with a clear message instead of silently clobbering state.

### 4.5 Package Structure & Native Binary Bundling
**Recommended Package Layout (Monorepo Workspace):**
- `packages/sharp_dart`: Pure Dart package (zero `package:flutter` dependency). Contains `Sharp`, `PipelineSpec`, `SharpOverlay`, `SharpColor`, `ImageMetadata`, `SharpException`, `SharpCancelToken`, FRB generated bindings, and the Rust bridge crate (`rust/`). Usable in Dart CLI, Serverpod, Dart Frog, and fast `dart test`.
- `packages/flutter_sharp`: Thin Flutter package re-exporting `sharp_dart` and adding Flutter-specific conveniences (`SharpColor.fromFlutterColor(Color)`, `SharpImageProvider` / `ui.Image` helpers, widget-disposal cancellation integration, and Flutter example app).

**Build System Strategy (De-Risked in Milestone 0):**
- **Primary Target: Dart Build Hooks (`hook/build.dart` / `code_assets`)**
  - Natively emits **multiple `CodeAsset`s**: both the Rust bridge library (`libflutter_sharp.{dylib,so,dll}`) **and** its sibling `libvips` shared library (`libvips-cpp.{dylib,so.*}` / `libvips-42.dll`).
  - Works identically for both pure-Dart (`sharp_dart`) and Flutter (`flutter_sharp`).
  - Supports downloading checksum-verified prebuilt binaries from GitHub Releases so end users do not need Rust 1.88+ installed (with local Cargo build fallback for contributors).
- **Explicit Fallback: `cargokit` (Single Flutter FFI Plugin)**
  - If Milestone 0 uncovers blockers with `hook/build.dart` + FRB v2 on any Tier 1 OS, fall back to `cargokit` in a single `flutter_sharp` FFI plugin with custom CMakeLists (Linux/Windows), Podspec (macOS/iOS), and Gradle (Android) rules to copy and sign the sibling `libvips` shared library.

**Dynamic Linking & Rpath Requirements (Critical):**
- The Rust bridge crate's `build.rs` must configure platform rpath so the bridge `cdylib` resolves its sibling `libvips` library from the same directory:
  - **macOS / iOS:** `-Wl,-rpath,@loader_path` (and valid `@rpath`/`@loader_path` `LC_ID_DYLIB` install names in `Frameworks/` so Xcode codesigning & macOS notarization succeed).
  - **Linux:** `-Wl,-rpath,$ORIGIN`.
  - **Windows:** Co-locate `libvips-42.dll` next to the bridge `.dll` / test runner executable.

---

## 5. Dart Public API Specification

### 5.1 Entry Points & Global Config
```dart
// Initialization & global tuning
await Sharp.initialize(); // optional; auto-initialized on first call
Sharp.configure(maxPipelines: 4, concurrency: 2);

// Constructors
Sharp.fromBytes(Uint8List bytes)
Sharp.fromFile(String path)
```

### 5.2 Pipeline Operations (Chainable, Immutable)
All operations execute in the order called, except `autoOrient()` which always runs first (matching `sharp-rs`).

| Category | Dart API | Maps to `sharp-rs` |
| :--- | :--- | :--- |
| **Resize** | `.resize({int? width, int? height, Fit? fit, SharpColor? background, bool? withoutEnlargement})` | `resize` / `resize_width` / `resize_height` + `fit` / `background` / `without_enlargement` |
| **Pipeline Options** | `.fit(Fit)`, `.background(SharpColor)`, `.withoutEnlargement()` | `fit`, `background`, `without_enlargement` |
| **Crop / Extract** | `.extract({required int left, required int top, required int width, required int height})` (plus `.crop(...)` alias) | `extract` |
| **Orientation & Geometry** | `.autoOrient()`, `.rotate(double degrees)` (fast-paths exact 90/180/270° & normalized negatives to `Angle`, 0° to no-op, arbitrary finite angles to `rotate_angle`), `.flip()`, `.flop()` | `auto_orient`, `rotate` / `rotate_angle`, `flip`, `flop` |
| **Color & Filters** | `.grayscale()`, `.blur(double sigma)`, `.sharpen(double sigma)`, `.negate()`, `.flatten(SharpColor background)`, `.modulate({double brightness = 1.0, double saturation = 1.0, double hue = 0.0})` | `grayscale`, `blur`, `sharpen`, `negate`, `flatten`, `modulate` |
| **Canvas** | `.trim({double threshold = 10.0})`, `.extend({int top = 0, int right = 0, int bottom = 0, int left = 0, SharpColor? background})` | `trim`, `extend` |
| **Compositing** | `.composite(SharpOverlay overlay)` (with `SharpOverlay.fromBytes` / `.fromFile`, `gravity`, `left`/`top`, `blend`, `opacity`) | `composite`, `Overlay`, `Gravity`, `BlendMode` |
| **Output Format** | `.jpeg({int? quality})`, `.png()`, `.webp({int? quality})`, `.avif({int? quality})`, `.gif({bool animated = false})`, `.format(SharpFormat format, {int? quality, bool animated = false})`, `.quality(int quality)`, `.animated()` | `jpeg`, `png`, `webp`, `avif`, `gif`, `format`, `quality`, `animated` |
| **Metadata** | `.keepMetadata()`, `.withExif(String tag, String value)` | `keep_metadata`, `with_exif` |
| **Safety & Limits** | `.limitInputPixels(int pixels)`, `.limitInputChannels(int channels)`, `.limitOutputPixels(int pixels)`, `.failOn(FailOn level)`, `.allowSvg()`, `.timeout(Duration duration)` | `limit_input_pixels`, `limit_input_channels`, `limit_output_pixels`, `fail_on`, `allow_svg`, `timeout` |

### 5.3 Terminal Methods
```dart
Future<Uint8List> toBytes({SharpCancelToken? cancelToken});
Future<void> toFile(String path, {SharpCancelToken? cancelToken});
Future<ImageMetadata> metadata({SharpCancelToken? cancelToken});
```

### 5.4 Value Types & Enums
- `SharpColor` (`r`, `g`, `b`, `a` in `0..255`, constants `black`, `white`, `transparent`, constructors `.rgb()`, `.rgba()`, `.fromHex()`).
- `ImageMetadata` (`format`, `width`, `height`, `channels`, `hasAlpha`, `orientation`, `pages`).
- `Fit` (`cover`, `contain`, `fill`, `inside`, `outside`).
- `FailOn` (`none`, `truncated`, `error`, `warning`).
- `SharpFormat` (`jpeg`, `png`, `webp`, `avif`, `gif`).
- `Gravity` (`center`, `north`, `northeast`, `east`, `southeast`, `south`, `southwest`, `west`, `northwest`).
- `BlendMode` (full mapping of `sharp_rs::BlendMode`).

### 5.5 Typed Error Hierarchy (`sealed class SharpException`)
Maps `sharp_rs::SharpError` 1:1 into an exhaustive Dart sealed hierarchy:
- `SharpInvalidArgumentException(String message)`
- `SharpUnsupportedInputException(String format)`
- `SharpInputTooLargeException({required int pixels, required int limit})`
- `SharpInputDimensionsTooLargeException({required int width, required int height, required int limit})`
- `SharpTooManyChannelsException({required int channels, required int limit})`
- `SharpOutputTooLargeException({required int pixels, required int limit})`
- `SharpIoException({required String path, required String message})`
- `SharpTimeoutException()`
- `SharpCancelledException()`
- `SharpEngineException({required String operation, required String message})` — *doc note: `message` is diagnostic/log-only because `libvips` uses a process-global error buffer.*
- `SharpUnknownException(String message)` — *fallback for `#[non_exhaustive]` future `sharp-rs` error variants.*

---

## 6. Rust Bridge Crate Specification (`rust/`)

- **Crate Name:** `flutter_sharp_bridge` (internal `cdylib` + `staticlib` / `rlib`)
- **Rust MSRV:** `1.88` (edition `2024`, matching `sharp-rs`)
- **Dependencies:**
  - `sharp-rs = { version = "0.4", features = ["bundled", "tokio"] }` (or path override during local dev)
  - `flutter_rust_bridge = "2"`
  - `tokio` (aligned with FRB v2's runtime)
- **Responsibilities (and strict boundaries):**
  - Define FRB-compatible DTOs (`PipelineSpecDto`, `SharpOpDto`, `OverlayDto`, `MetadataDto`, `SharpErrorDto`).
  - Maintain a lightweight active-task registry (`DashMap<u64, AbortHandle>` or `Mutex<HashMap<u64, AbortHandle>>`) for `cancel_pipeline(u64)`.
  - Convert `PipelineSpecDto` → `sharp_rs::Sharp` and await `to_vec_async` / `to_file_async` / `metadata_async`.
  - **Must NOT** contain any `unsafe` code, direct `libvips` calls, or custom image algorithms.

---

## 7. Security, Licensing & Compliance

- **Untrusted Input Safety:**
  - SVG remains disabled by default (`allowSvg()` opt-in with strong doc warning).
  - Preserve `sharp-rs`'s 64-op pipeline limit, 65,535 px side limit, 5-channel default limit, and input pixel limit.
  - Document that `SharpEngineException.message` must not be exposed directly to untrusted end users in multi-tenant servers.
- **Licensing (Apache-2.0 + LGPL-3.0-or-later):**
  - `flutter_sharp`, `sharp_dart`, and `sharp-rs` are **Apache-2.0**.
  - Prebuilt `libvips` is **LGPL-3.0-or-later** and is dynamically linked as a separate shared library.
  - **iOS Requirement:** `libvips` must be shipped as a **dynamic `.xcframework`** (never statically linked into the app binary) to preserve LGPL compliance.
  - Include `LICENSE`, `THIRD_PARTY_LICENSES` (with LGPL-3.0 text), and clear redistribution/relinking guidance in `README.md`.

---

## 8. Testing, Verification & Benchmarking Strategy

1. **Clean-Machine Packaging Smoke Tests (CI — Critical):**
   - Run compiled release binaries on fresh macOS, Ubuntu, and Windows GitHub Actions runners **without** Homebrew/apt `libvips` installed to verify rpath, DLL co-location, and zero missing-symbol crashes.
2. **Transform Parity Tests:**
   - Reuse test fixtures from `sharp-rs` to verify JPEG/PNG/WebP/AVIF/GIF decoding & encoding, resize fit modes, extract/crop, rotate (90° & arbitrary), blur/sharpen, modulate, trim, extend, flatten, composite, auto-orient, and metadata preservation/EXIF injection.
3. **Security & Limits Tests:**
   - Verify `InputTooLarge`, `InputDimensionsTooLarge`, `TooManyChannels`, `OutputTooLarge`, SVG rejection by default, `timeout` expiry, and `SharpCancelToken` mid-flight cancellation.
4. **Concurrency & UI Jank Tests:**
   - Execute 50 concurrent 24 MP thumbnail pipelines via `Future.wait` and assert bounded RSS (`setMaxPipelines`) and non-blocking UI isolate frame timing in a Flutter integration test.
5. **Benchmarks:**
   - Publish reproducible benchmarks comparing `flutter_sharp` vs `package:image` on 12 MP & 24 MP JPEG → 800px JPEG/WebP (median latency and peak RSS).

---

## 9. Milestones & Success Criteria

| Milestone | Scope | Exit Criteria |
| :--- | :--- | :--- |
| **M0: Packaging & FFI Spike** | Validate `hook/build.dart` (or `cargokit` fallback) + FRB v2 + sibling `libvips` bundling on macOS, Linux, Windows with a minimal `metadata()` + `resize()` call. | Green clean-runner CI on macOS, Ubuntu, Windows with zero system `libvips` installed. |
| **M1: Core Engine & Dart API (`sharp_dart`)** | Full `PipelineSpec`, all `sharp-rs` ops/formats/limits, `SharpCancelToken`, `SharpException` hierarchy, `Sharp.configure`, parity + security + concurrency tests. | 100% of `sharp-rs` v0.4.0 public ops exposed; all unit, parity, security, and cancellation tests pass on Tier 1 OSes. |
| **M2: Flutter Wrapper, Benchmarks & v0.1 Release** | `flutter_sharp` wrapper (`Color` adapter, `SharpImageProvider`, example app), prebuilt GitHub Release binaries, benchmarks vs `package:image`, LGPL/Apache docs. | Published `0.1.0` on `pub.dev` (or release-ready tag); clean `flutter run` example app on desktop. |
| **M3: Mobile Support (Android & iOS)** | Cross-compiled `libvips` for Android ABIs (`arm64-v8a`, `armeabi-v7a`, `x86_64`) and dynamic `libvips.xcframework` for iOS, mobile memory defaults, codesigning verification. | Verified on physical/emulator Android & iOS devices and TestFlight/App Store codesign check. |

---

## 10. Confirmed Decisions & Open Questions

### Confirmed
1. **Workspace Split:** Monorepo containing `packages/sharp_dart` (pure Dart core) and `packages/flutter_sharp` (thin Flutter wrapper), contingent on M0 `hook/build.dart` validation.
2. **Prebuilt Binary Hosting:** Host checksum-verified prebuilt native binaries on GitHub Releases (downloaded by `hook/build.dart`, with local Cargo build fallback), mirroring `sharp-rs`'s `bundled` model.

### Open (To Revisit Later)
1. **Mobile Priority:** Confirm whether Desktop + Pure Dart (M1–M2) ships first before investing in Android/iOS `libvips` cross-compilation (M3).
