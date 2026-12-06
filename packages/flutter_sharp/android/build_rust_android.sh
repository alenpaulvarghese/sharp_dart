#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
RUST_DIR="$REPO_ROOT/rust"

JNI_LIBS_DIR="${RUST_JNI_LIBS_DIR:-$SCRIPT_DIR/build/rustJniLibs}"
PREBUILT_TAG="${SHARP_PREBUILT_TAG:-v0.2.0}"
PREBUILT_URL="https://github.com/alenpaulvarghese/sharp_dart/releases/download/${PREBUILT_TAG}/flutter_sharp-android.tar.gz"
CACHE_DIR="${SHARP_CACHE_DIR:-$HOME/.cache/flutter_sharp/$PREBUILT_TAG}"

# Prefer prebuilt Android binaries when requested or when building outside the monorepo
if [[ "${SHARP_FORCE_LOCAL_BUILD:-0}" != "1" ]] && [[ ! -f "$RUST_DIR/Cargo.toml" || "${SHARP_USE_PREBUILT:-0}" == "1" ]]; then
  mkdir -p "$CACHE_DIR" "$JNI_LIBS_DIR"
  ARCHIVE="$CACHE_DIR/flutter_sharp-android.tar.gz"
  if [[ ! -f "$ARCHIVE" ]]; then
    echo "Downloading prebuilt flutter_sharp Android binaries ($PREBUILT_TAG)..."
    curl -fL "$PREBUILT_URL" -o "$ARCHIVE"
  fi
  if [[ "$PREBUILT_TAG" == "v0.2.0" ]]; then
    EXPECTED_SHA="175732ffd8ae086118439207c7fcb441340934bb27ce07a46bb264854623c94f"
    if command -v sha256sum >/dev/null 2>&1; then
      ACTUAL_SHA="$(sha256sum "$ARCHIVE" | awk '{print $1}')"
    else
      ACTUAL_SHA="$(shasum -a 256 "$ARCHIVE" | awk '{print $1}')"
    fi
    if [[ "$ACTUAL_SHA" != "$EXPECTED_SHA" ]]; then
      rm -f "$ARCHIVE"
      echo "error: SHA-256 mismatch for $ARCHIVE (expected $EXPECTED_SHA, got $ACTUAL_SHA)" >&2
      exit 1
    fi
  fi
  tar -xzf "$ARCHIVE" -C "$JNI_LIBS_DIR"
  exit 0
fi

PROFILE="${CARGO_PROFILE:-release}"
if [[ "$PROFILE" == "debug" ]]; then
  CARGO_FLAGS=()
else
  CARGO_FLAGS=(--release)
fi

ABIS="${SHARP_ANDROID_ABIS:-arm64-v8a}"
API_LEVEL="${SHARP_ANDROID_API:-24}"

# Locate Android NDK toolchain
NDK_DIR="${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}"
if [[ -z "$NDK_DIR" ]]; then
  NDK_DIR="$(ls -d "$HOME/Library/Android/sdk/ndk/"* 2>/dev/null | sort -V | tail -n 1 || true)"
fi
if [[ -z "$NDK_DIR" || ! -d "$NDK_DIR" ]]; then
  echo "error: ANDROID_NDK_HOME not found. Install the Android NDK, set ANDROID_NDK_HOME, or set SHARP_USE_PREBUILT=1." >&2
  exit 1
fi

HOST_OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
case "$HOST_OS" in
  darwin) HOST_TAG="darwin-x86_64" ;;
  linux)  HOST_TAG="linux-x86_64" ;;
  *)      echo "error: unsupported host OS for Android NDK build: $HOST_OS" >&2; exit 1 ;;
esac

TOOLCHAIN_BIN="$NDK_DIR/toolchains/llvm/prebuilt/$HOST_TAG/bin"
LIBVIPS_ROOT="${LIBVIPS_ANDROID_DIR:-$REPO_ROOT/third_party/libvips/android}"

for ABI in $ABIS; do
  case "$ABI" in
    arm64-v8a)
      TARGET="aarch64-linux-android"
      CARGO_ENV_TRIPLE="AARCH64_LINUX_ANDROID"
      CLANG_PREFIX="aarch64-linux-android${API_LEVEL}"
      SYSROOT_TRIPLE="aarch64-linux-android"
      ;;
    armeabi-v7a)
      TARGET="armv7-linux-androideabi"
      CARGO_ENV_TRIPLE="ARMV7_LINUX_ANDROIDEABI"
      CLANG_PREFIX="armv7a-linux-androideabi${API_LEVEL}"
      SYSROOT_TRIPLE="arm-linux-androideabi"
      ;;
    x86_64)
      TARGET="x86_64-linux-android"
      CARGO_ENV_TRIPLE="X86_64_LINUX_ANDROID"
      CLANG_PREFIX="x86_64-linux-android${API_LEVEL}"
      SYSROOT_TRIPLE="x86_64-linux-android"
      ;;
    *)
      echo "error: unsupported Android ABI: $ABI" >&2
      exit 1
      ;;
  esac

  ABI_LIBVIPS="${LIBVIPS_DIR:-$LIBVIPS_ROOT/$ABI}"
  if [[ ! -d "$ABI_LIBVIPS" ]]; then
    echo "error: prebuilt Android libvips for $ABI not found at $ABI_LIBVIPS." >&2
    echo "       Set LIBVIPS_ANDROID_DIR (containing $ABI/libvips*.so) or set SHARP_USE_PREBUILT=1." >&2
    exit 1
  fi

  LINKER="$TOOLCHAIN_BIN/${CLANG_PREFIX}-clang"
  AR="$TOOLCHAIN_BIN/llvm-ar"

  env \
    "LIBVIPS_DIR=$ABI_LIBVIPS" \
    "CARGO_TARGET_${CARGO_ENV_TRIPLE}_LINKER=$LINKER" \
    "CC_${TARGET//-/_}=$LINKER" \
    "AR_${TARGET//-/_}=$AR" \
    cargo build --manifest-path "$RUST_DIR/Cargo.toml" --target "$TARGET" ${CARGO_FLAGS[@]+"${CARGO_FLAGS[@]}"}

  OUT_DIR="$JNI_LIBS_DIR/$ABI"
  mkdir -p "$OUT_DIR"
  cp -f "$RUST_DIR/target/$TARGET/$PROFILE/libflutter_sharp_bridge.so" "$OUT_DIR/"

  for lib in "$ABI_LIBVIPS"/lib/*.so* "$ABI_LIBVIPS"/*.so*; do
    if [[ -f "$lib" ]]; then
      cp -f "$lib" "$OUT_DIR/"
    fi
  done

  CPP_SHARED="$NDK_DIR/toolchains/llvm/prebuilt/$HOST_TAG/sysroot/usr/lib/$SYSROOT_TRIPLE/libc++_shared.so"
  if [[ -f "$CPP_SHARED" ]]; then
    cp -f "$CPP_SHARED" "$OUT_DIR/"
  fi
done
