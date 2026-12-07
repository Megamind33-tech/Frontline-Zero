#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OPENVIC="$ROOT/third_party/OpenVic"
NDK="${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}"
BUILD_DIR="${OPENVIC_ANDROID_BUILD_DIR:-$ROOT/out/openvic/android-arm64}"
ICONV_VERSION=1.19
ICONV_SHA256=88dd96a8c0464eca144fc791ae60cd31cd8ee78321e67397e25fc095c4a19aa6
ICONV_SOURCE="$BUILD_DIR/src/libiconv-$ICONV_VERSION"
ICONV_PREFIX="$BUILD_DIR/libiconv-install"

if [[ -z "$NDK" || ! -f "$NDK/build/cmake/android.toolchain.cmake" ]]; then
  echo "Set ANDROID_NDK_HOME to an installed Android NDK (r27.2 or compatible)." >&2
  exit 2
fi
if [[ ! -f "$OPENVIC/CMakeLists.txt" || ! -f "$OPENVIC/game/bin/openvic.gdextension" ]]; then
  echo "OpenVic submodule is missing; run git submodule update --init --recursive." >&2
  exit 3
fi

mkdir -p "$BUILD_DIR/src"
ARCHIVE="$BUILD_DIR/src/libiconv-$ICONV_VERSION.tar.gz"
if [[ ! -s "$ARCHIVE" ]]; then
  curl -fL "https://ftp.gnu.org/pub/gnu/libiconv/libiconv-$ICONV_VERSION.tar.gz" -o "$ARCHIVE"
fi
echo "$ICONV_SHA256  $ARCHIVE" | sha256sum --check
if [[ ! -f "$ICONV_PREFIX/include/iconv.h" || ! -f "$ICONV_PREFIX/lib/libiconv.a" ]]; then
  rm -rf "$ICONV_SOURCE"
  tar -xzf "$ARCHIVE" -C "$BUILD_DIR/src"
  TOOLCHAIN="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin"
  (
    cd "$ICONV_SOURCE"
    export CC="$TOOLCHAIN/clang --target=aarch64-linux-android24"
    export AR="$TOOLCHAIN/llvm-ar"
    export RANLIB="$TOOLCHAIN/llvm-ranlib"
    export STRIP="$TOOLCHAIN/llvm-strip"
    export CFLAGS="-fPIC"
    ./configure --host=aarch64-linux-android --prefix="$ICONV_PREFIX" --enable-static --disable-shared --disable-nls
    make -j2
    make install
  )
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

dataloader_cmake = root / "extension/deps/openvic-simulation/deps/openvic-dataloader/CMakeLists.txt"
d = dataloader_cmake.read_text()
needle = """target_link_libraries(
    openvic-dataloader
    PUBLIC foonathan::dryad fmt::fmt range-v3::range-v3 vmcontainer::vmcontainer
    PRIVATE foonathan::lexy
)
"""
addition = needle + """
if(ANDROID)
    target_include_directories(openvic-dataloader BEFORE PRIVATE "$ENV{OPENVIC_ANDROID_LIBICONV_INCLUDE_DIR}")
    target_link_libraries(openvic-dataloader PRIVATE "$ENV{OPENVIC_ANDROID_LIBICONV_LIBRARY}")
endif()
"""
if "OPENVIC_ANDROID_LIBICONV_LIBRARY" not in d:
    if needle not in d:
        raise SystemExit("Could not locate expected OpenVic-Dataloader link block; inspect upstream before patching.")
    dataloader_cmake.write_text(d.replace(needle, addition, 1))
PY

export OPENVIC_ANDROID_LIBICONV_INCLUDE_DIR="$ICONV_PREFIX/include"
export OPENVIC_ANDROID_LIBICONV_LIBRARY="$ICONV_PREFIX/lib/libiconv.a"

cmake -S "$OPENVIC" -B "$BUILD_DIR" -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI=arm64-v8a \
  -DANDROID_PLATFORM=android-24 \
  -DCMAKE_BUILD_TYPE=Debug \
  -DGODOTCPP_TARGET=template_debug \
  -DGODOTCPP_PRECISION=single \
  -DGODOTCPP_DEFAULT_API_VERSION=4.7 \
  -DOPENVIC_USE_PCH=OFF

# OpenVic generated foonathan/memory headers assume libc++ uses std::__1.
# Android NDK libc++ uses std::__ndk1. Patch only this generated build-tree
# header; do not modify or commit upstream source.
MEMORY_HEADER="$BUILD_DIR/_deps/memory-src/include/foonathan/memory/detail/container_node_sizes_impl.hpp"
if [[ ! -s "$MEMORY_HEADER" ]] || ! grep -q 'std::__1::' "$MEMORY_HEADER"; then
  echo "Expected generated foonathan/memory libc++ node-size header not found." >&2
  exit 4
fi
sed -i 's/std::__1::/std::__ndk1::/g' "$MEMORY_HEADER"

cmake --build "$BUILD_DIR" --target openvic --parallel
LIB="$OPENVIC/game/bin/openvic/libopenvic.android.template_debug.arm64.so"
test -s "$LIB"
readelf -h "$LIB" | grep -q 'Machine:.*AArch64'
sha256sum "$LIB"
echo "Android ARM64 extension cross-compile passed. Device loading is NOT yet verified."
