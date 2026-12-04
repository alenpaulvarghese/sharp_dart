#!/usr/bin/env bash
set -euo pipefail

# Ensure Cargo/Rust toolchain is on PATH inside Xcode build phases.
export PATH="$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUST_DIR="$(cd "$SCRIPT_DIR/../../../rust" && pwd)"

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
FRAMEWORKS_DIR="${TARGET_BUILD_DIR}/${FRAMEWORKS_FOLDER_PATH}"
mkdir -p "$FRAMEWORKS_DIR"

cp -f "$TARGET_DIR/libflutter_sharp_bridge.dylib" "$FRAMEWORKS_DIR/"
for vips_lib in "$TARGET_DIR"/libvips-cpp.*.dylib; do
  if [[ -f "$vips_lib" ]]; then
    cp -f "$vips_lib" "$FRAMEWORKS_DIR/"
  fi
done

if [[ -n "${EXPANDED_CODE_SIGN_IDENTITY:-}" && "${CODE_SIGNING_REQUIRED:-NO}" != "NO" ]]; then
  codesign --force --sign "$EXPANDED_CODE_SIGN_IDENTITY" --timestamp=none \
    "$FRAMEWORKS_DIR/libflutter_sharp_bridge.dylib"
  for vips_lib in "$FRAMEWORKS_DIR"/libvips-cpp.*.dylib; do
    if [[ -f "$vips_lib" ]]; then
      codesign --force --sign "$EXPANDED_CODE_SIGN_IDENTITY" --timestamp=none "$vips_lib"
    fi
  done
fi
