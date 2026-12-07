#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OPENVIC="$ROOT/third_party/OpenVic"
NDK="${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}"
BUILD_DIR="${OPENVIC_ANDROID_BUILD_DIR:-$ROOT/out/openvic/android-arm64}"

if [[ -z "$NDK" || ! -f "$NDK/build/cmake/android.toolchain.cmake" ]]; then
  echo "Set ANDROID_NDK_HOME to an installed Android NDK (r27.2 or compatible)." >&2
  exit 2
fi
if [[ ! -f "$OPENVIC/CMakeLists.txt" || ! -f "$OPENVIC/game/bin/openvic.gdextension" ]]; then
  echo "OpenVic submodule is missing; run git submodule update --init --recursive." >&2
  exit 3
fi

python3 - "$OPENVIC" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])
cmake = root / "CMakeLists.txt"
manifest = root / "game/bin/openvic.gdextension"
s = cmake.read_text()
old = 'elseif(CMAKE_SYSTEM_NAME STREQUAL "Linux")\n    set(OV_OUTPUT_NAME "openvic.linux.${GODOTCPP_TARGET}.${OV_ARCH}")\nelse()'
new = 'elseif(CMAKE_SYSTEM_NAME STREQUAL "Linux")\n    set(OV_OUTPUT_NAME "openvic.linux.${GODOTCPP_TARGET}.${OV_ARCH}")\nelseif(CMAKE_SYSTEM_NAME STREQUAL "Android")\n    set(OV_OUTPUT_NAME "openvic.android.${GODOTCPP_TARGET}.${OV_ARCH}")\nelse()'
if new not in s:
    if old not in s:
        raise SystemExit("Could not locate expected OpenVic CMake platform switch; inspect upstream before patching.")
    cmake.write_text(s.replace(old, new, 1))
m = manifest.read_text()
entries = 'android.arm64.debug = "res://bin/openvic/libopenvic.android.template_debug.arm64.so"\nandroid.arm64.release = "res://bin/openvic/libopenvic.android.template_release.arm64.so"\n'
if "android.arm64.debug" not in m:
    manifest.write_text(m.rstrip() + "\n" + entries)
PY

cmake -S "$OPENVIC" -B "$BUILD_DIR" -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI=arm64-v8a \
  -DANDROID_PLATFORM=android-24 \
  -DCMAKE_BUILD_TYPE=Debug \
  -DGODOTCPP_TARGET=template_debug \
  -DGODOTCPP_PRECISION=single \
  -DGODOTCPP_DEFAULT_API_VERSION=4.7 \
  -DOPENVIC_USE_PCH=OFF

cmake --build "$BUILD_DIR" --target openvic --parallel
LIB="$OPENVIC/game/bin/openvic/libopenvic.android.template_debug.arm64.so"
test -s "$LIB"
readelf -h "$LIB" | grep -q 'Machine:.*AArch64'
sha256sum "$LIB"
echo "Android ARM64 extension cross-compile passed. Device loading is NOT yet verified."
