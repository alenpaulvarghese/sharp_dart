#!/usr/bin/env bash
set -euo pipefail

# Ensure Cargo/Rust toolchain is on PATH inside Xcode build phases.
export PATH="$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUST_DIR="$SCRIPT_DIR/../../../rust"
FRAMEWORKS_DIR="${TARGET_BUILD_DIR}/${FRAMEWORKS_FOLDER_PATH}"
mkdir -p "$FRAMEWORKS_DIR"

ARCH="${ARCHS%% *}"
ARCH="${ARCH:-$(uname -m)}"
case "$ARCH" in
  arm64|aarch64) ARCH_LABEL="arm64" ;;
  x86_64)        ARCH_LABEL="x64" ;;
  *)             ARCH_LABEL="arm64" ;;
esac

PREBUILT_TAG="${SHARP_PREBUILT_TAG:-v0.2.0}"
PREBUILT_URL="https://github.com/alenpaulvarghese/sharp_dart/releases/download/${PREBUILT_TAG}/flutter_sharp-macos-${ARCH_LABEL}.tar.gz"
CACHE_DIR="${SHARP_CACHE_DIR:-$HOME/.cache/flutter_sharp/$PREBUILT_TAG}"

# Download prebuilt binaries when installed from pub.dev (no local rust/ crate)
# or when SHARP_USE_PREBUILT=1 is set.
if [[ "${SHARP_FORCE_LOCAL_BUILD:-0}" != "1" ]] && [[ ! -f "$RUST_DIR/Cargo.toml" || "${SHARP_USE_PREBUILT:-0}" == "1" ]]; then
  mkdir -p "$CACHE_DIR"
  ARCHIVE="$CACHE_DIR/flutter_sharp-macos-${ARCH_LABEL}.tar.gz"
  if [[ ! -f "$ARCHIVE" ]]; then
    echo "Downloading prebuilt flutter_sharp macOS ($ARCH_LABEL) binaries ($PREBUILT_TAG)..."
    curl -fL "$PREBUILT_URL" -o "$ARCHIVE"
  fi
  if [[ "$PREBUILT_TAG" == "v0.2.0" ]]; then
    if [[ "$ARCH_LABEL" == "arm64" ]]; then
      EXPECTED_SHA="0f43ca2fae3b7ba9d45a570926a46188dd5f8c07507621b65e23ec416d712f46"
    else
      EXPECTED_SHA="1bc99c9eb27affecdcc6f3d06021b1ce0df6e89855c54cbb447b80f210a8133e"
    fi
    ACTUAL_SHA="$(shasum -a 256 "$ARCHIVE" | awk '{print $1}')"
    if [[ "$ACTUAL_SHA" != "$EXPECTED_SHA" ]]; then
      rm -f "$ARCHIVE"
      echo "error: SHA-256 mismatch for $ARCHIVE (expected $EXPECTED_SHA, got $ACTUAL_SHA)" >&2
      exit 1
    fi
  fi
  tar -xzf "$ARCHIVE" -C "$FRAMEWORKS_DIR"
else
  RUST_DIR="$(cd "$RUST_DIR" && pwd)"
  if [[ "${CONFIGURATION:-Release}" == "Debug" ]]; then
    PROFILE="debug"
    CARGO_FLAGS=()
  else
    PROFILE="release"
    CARGO_FLAGS=(--release)
  fi

  # Run Cargo with a sanitized environment so Xcode build-phase variables
  # (SDKROOT, ARCHS, DYLD_*, etc.) do not interfere with proc-macro compilation.
  env -i \
    HOME="$HOME" \
    USER="${USER:-}" \
    PATH="$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin" \
    cargo build --manifest-path "$RUST_DIR/Cargo.toml" ${CARGO_FLAGS[@]+"${CARGO_FLAGS[@]}"}

  TARGET_DIR="$RUST_DIR/target/$PROFILE"
  cp -f "$TARGET_DIR/libflutter_sharp_bridge.dylib" "$FRAMEWORKS_DIR/"
  for vips_lib in "$TARGET_DIR"/libvips-cpp.*.dylib; do
    if [[ -f "$vips_lib" ]]; then
      cp -f "$vips_lib" "$FRAMEWORKS_DIR/"
    fi
  done
fi

if [[ -n "${EXPANDED_CODE_SIGN_IDENTITY:-}" && "${CODE_SIGNING_REQUIRED:-NO}" != "NO" ]]; then
  codesign --force --sign "$EXPANDED_CODE_SIGN_IDENTITY" --timestamp=none \
    "$FRAMEWORKS_DIR/libflutter_sharp_bridge.dylib"
  for vips_lib in "$FRAMEWORKS_DIR"/libvips-cpp.*.dylib; do
    if [[ -f "$vips_lib" ]]; then
      codesign --force --sign "$EXPANDED_CODE_SIGN_IDENTITY" --timestamp=none "$vips_lib"
    fi
  done
fi
