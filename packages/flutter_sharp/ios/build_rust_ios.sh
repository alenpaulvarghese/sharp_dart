#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
RUST_DIR="$REPO_ROOT/rust"

if [[ "${CONFIGURATION:-Release}" == "Debug" ]]; then
  PROFILE="debug"
  CARGO_FLAGS=()
else
  PROFILE="release"
  CARGO_FLAGS=(--release)
fi

PLATFORM="${PLATFORM_NAME:-iphonesimulator}"
ARCH="${ARCHS%% *}"
ARCH="${ARCH:-arm64}"

if [[ "$PLATFORM" == "iphoneos" ]]; then
  TARGET="aarch64-apple-ios"
  SLICE="ios-arm64"
else
  if [[ "$ARCH" == "x86_64" ]]; then
    TARGET="x86_64-apple-ios"
    SLICE="ios-arm64_x86_64-simulator"
  else
    TARGET="aarch64-apple-ios-sim"
    SLICE="ios-arm64_x86_64-simulator"
  fi
fi

LIBVIPS_ROOT="${LIBVIPS_IOS_DIR:-$REPO_ROOT/third_party/libvips/ios}"
SLICE_LIBVIPS="${LIBVIPS_DIR:-$LIBVIPS_ROOT/$SLICE}"

if [[ ! -d "$SLICE_LIBVIPS" ]]; then
  echo "error: dynamic iOS libvips for $SLICE not found at $SLICE_LIBVIPS." >&2
  echo "       Set LIBVIPS_IOS_DIR (containing $SLICE/libvips*.dylib) or run scripts/build_libvips_ios.sh." >&2
  echo "       Note: libvips MUST be dynamically linked on iOS for LGPL-3.0-or-later compliance." >&2
  exit 1
fi

# Run Cargo with a sanitized environment so Xcode build-phase variables do not
# break host proc-macro compilation.
env -i \
  HOME="$HOME" \
  USER="${USER:-}" \
  PATH="$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin" \
  LIBVIPS_DIR="$SLICE_LIBVIPS" \
  IPHONEOS_DEPLOYMENT_TARGET="${IPHONEOS_DEPLOYMENT_TARGET:-13.0}" \
  cargo build --manifest-path "$RUST_DIR/Cargo.toml" --target "$TARGET" ${CARGO_FLAGS[@]+"${CARGO_FLAGS[@]}"}

TARGET_DIR="$RUST_DIR/target/$TARGET/$PROFILE"
FRAMEWORKS_DIR="${TARGET_BUILD_DIR}/${FRAMEWORKS_FOLDER_PATH}"
mkdir -p "$FRAMEWORKS_DIR"

cp -f "$TARGET_DIR/libflutter_sharp_bridge.dylib" "$FRAMEWORKS_DIR/"
for vips_lib in "$SLICE_LIBVIPS"/lib/*.dylib "$SLICE_LIBVIPS"/*.dylib; do
  if [[ -f "$vips_lib" ]]; then
    cp -f "$vips_lib" "$FRAMEWORKS_DIR/"
  fi
done

if [[ -n "${EXPANDED_CODE_SIGN_IDENTITY:-}" && "${CODE_SIGNING_REQUIRED:-NO}" != "NO" ]]; then
  for dylib in "$FRAMEWORKS_DIR"/libflutter_sharp_bridge.dylib "$FRAMEWORKS_DIR"/libvips*.dylib; do
    if [[ -f "$dylib" ]]; then
      codesign --force --sign "$EXPANDED_CODE_SIGN_IDENTITY" --timestamp=none "$dylib"
    fi
  done
fi
