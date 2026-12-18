#!/usr/bin/env bash
# Build a standalone Android 4.4.2 (KitKat / API 19) ARMv7 APK of PictureFrame.
#
# Requirements:
#   - Rust toolchain with `armv7-linux-androideabi` target and `cargo-apk`
#   - Android SDK + NDK r25c (`sdkmanager "ndk;25.2.9519653"`)
#   - PictureFrame checkout (https://github.com/maxfridbe/PictureFrame)
#
# Usage: ./build-pictureframe-kitkat.sh /path/to/PictureFrame
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 /path/to/PictureFrame" >&2
  exit 1
fi

PF_DIR="$(cd "$1" && pwd)"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/android-sdk}"
export ANDROID_NDK_HOME="${ANDROID_NDK_HOME:-$ANDROID_HOME/ndk/25.2.9519653}"

if [ ! -x "$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin/armv7a-linux-androideabi19-clang" ]; then
  echo "Error: NDK r25c API-19 toolchain not found at $ANDROID_NDK_HOME" >&2
  echo "Install it via: sdkmanager \"ndk;25.2.9519653\"" >&2
  exit 1
fi

if [ ! -f /tmp/release.keystore ]; then
  keytool -genkey -v -keystore /tmp/release.keystore \
    -storepass android -alias androiddebugkey -keypass android \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=PictureFrame,O=Android,C=US"
fi

cd "$PF_DIR"

# Temporarily set min_sdk_version = 19 in Cargo.toml, restoring it on exit.
cleanup() {
  sed -i 's/^min_sdk_version = 19$/min_sdk_version = 21/' Cargo.toml
}
trap cleanup EXIT
sed -i 's/^min_sdk_version = 21$/min_sdk_version = 19/' Cargo.toml

# SysV DT_HASH (--hash-style=both) is mandatory for Android 4.4's dynamic linker.
RUSTFLAGS="-C link-arg=-Wl,--hash-style=both" \
  cargo apk build --release --lib \
    --target armv7-linux-androideabi \
    --no-default-features --features kitkat

OUT_APK="$PF_DIR/target/release/apk/frame_viewer.apk"
echo "Built KitKat APK: $OUT_APK"
ls -lh "$OUT_APK"
