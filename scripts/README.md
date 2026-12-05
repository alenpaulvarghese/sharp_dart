# Mobile `libvips` Staging Guide (Android & iOS)

`sharp-rs` (`v0.4`) ships prebuilt `libvips` binaries for macOS, Linux, and Windows, and supports custom targets via the `LIBVIPS_DIR` environment variable.

To build `flutter_sharp` for **Android** or **iOS**, stage dynamically linked `libvips` shared libraries in the layout below (or point `LIBVIPS_ANDROID_DIR` / `LIBVIPS_IOS_DIR` at your staged directory):

## Android Layout

```text
third_party/libvips/android/
├── arm64-v8a/
│   └── libvips-cpp.so (or libvips.so + dependencies)
├── armeabi-v7a/
│   └── libvips-cpp.so
└── x86_64/
    └── libvips-cpp.so
```

- Set `SHARP_ANDROID_ABIS="arm64-v8a armeabi-v7a x86_64"` to build all ABIs (defaults to `arm64-v8a`).
- Requires Android NDK (auto-detected from `ANDROID_NDK_HOME` or `~/Library/Android/sdk/ndk/*`) and Rust targets:
  ```bash
  rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android
  ```

## iOS Layout (Dynamic Linking Required for LGPL-3.0)

```text
third_party/libvips/ios/
├── ios-arm64/
│   └── libvips-cpp.dylib (or libvips.dylib)
└── ios-arm64_x86_64-simulator/
    └── libvips-cpp.dylib
```

- **LGPL-3.0-or-later compliance:** On iOS, `libvips` **must** be dynamically linked (`.dylib` / dynamic `.xcframework` embedded in `Frameworks/`), never statically linked into the app binary.
- Install Rust iOS targets:
  ```bash
  rustup target add aarch64-apple-ios aarch64-apple-ios-sim x86_64-apple-ios
  ```

## Runtime Memory Defaults

On Android and iOS, `sharp_dart` automatically defaults `maxPipelines` to **`2`** on initialization to avoid mobile OOM kills. Override via `await Sharp.configure(maxPipelines: ...)`.
