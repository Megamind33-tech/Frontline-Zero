#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OPENVIC="$ROOT/third_party/OpenVic"
SIM="$OPENVIC/extension/deps/openvic-simulation"
BUILD_ROOT="${OPENVIC_BUILD_ROOT:-$ROOT/out/openvic}"
GODOT="${GODOT_BIN:-godot}"

if [[ ! -f "$OPENVIC/CMakeLists.txt" || ! -f "$SIM/CMakeLists.txt" ]]; then
  echo "OpenVic or its nested OpenVic-Simulation submodule is missing." >&2
  echo "Run: git submodule update --init --recursive" >&2
  exit 2
fi

cmake --version
ninja --version
python3 --version

echo "== 1/3: independent simulation build and tests =="
cmake -S "$SIM" -B "$BUILD_ROOT/simulation" -G Ninja \
  -DCMAKE_BUILD_TYPE=Debug \
  -DOPENVIC_SIM_BUILD_HEADLESS=ON \
  -DOPENVIC_SIM_BUILD_TESTS=ON
cmake --build "$BUILD_ROOT/simulation" --parallel
ctest --test-dir "$BUILD_ROOT/simulation" --output-on-failure -C Debug

echo "== 2/3: desktop GDExtension build and Godot map/runtime smoke test =="
cmake --preset linux-x64-template_debug -S "$OPENVIC"
cmake --build "$OPENVIC/out/build/linux-x64-template_debug" --config Debug --parallel
EXTENSION="$OPENVIC/game/bin/openvic/libopenvic.linux.template_debug.x86_64.so"
test -s "$EXTENSION"

if ! command -v "$GODOT" >/dev/null 2>&1; then
  echo "Godot 4.7.2 was not found. Set GODOT_BIN to the official Godot 4.7.2 binary." >&2
  exit 3
fi
"$GODOT" --headless --editor --path "$OPENVIC/game" --import --quit
"$GODOT" --headless --path "$OPENVIC/game" --quit-after 180

echo "== 3/3: desktop export (requires installed 4.7.2 Linux export template) =="
TEMPLATE_DIR="${GODOT_EXPORT_TEMPLATES:-$HOME/.local/share/godot/export_templates/4.7.2.stable}"
if [[ ! -s "$TEMPLATE_DIR/linux_debug.x86_64" ]]; then
  echo "Missing $TEMPLATE_DIR/linux_debug.x86_64; install the official Godot 4.7.2 export templates." >&2
  exit 4
fi
mkdir -p "$BUILD_ROOT/desktop"
"$GODOT" --headless --path "$OPENVIC/game" --export-debug "Linux/X11 x86_64" "$BUILD_ROOT/desktop/OpenVic.x86_64"
test -s "$BUILD_ROOT/desktop/OpenVic.x86_64"
test -s "$BUILD_ROOT/desktop/OpenVic.pck"
echo "OpenVic simulation, map/runtime smoke test, and Linux desktop export passed."
