#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OPENVIC="$ROOT/third_party/OpenVic"
SIM="$OPENVIC/extension/deps/openvic-simulation"
BUILD_ROOT="${OPENVIC_BUILD_ROOT:-$ROOT/out/openvic}"
GODOT="${GODOT_BIN:-godot}"
DIAGNOSTICS="$BUILD_ROOT/diagnostics"
mkdir -p "$DIAGNOSTICS"

if [[ ! -f "$OPENVIC/CMakeLists.txt" || ! -f "$SIM/CMakeLists.txt" ]]; then
  echo "OpenVic or its nested OpenVic-Simulation submodule is missing." >&2
  echo "Run: git submodule update --init --recursive" >&2
  exit 2
fi

cmake --version
ninja --version
python3 --version

run_godot_checked() {
  local label="$1"
  shift
  local safe_label
  safe_label="$(printf '%s' "$label" | tr '[:upper:] ' '[:lower:]_')"
  local log="$DIAGNOSTICS/godot-${safe_label}.log"
  echo "== Godot: $label =="
  set +e
  "$@" 2>&1 | tee "$log"
  local status=${PIPESTATUS[0]}
  set -e
  if [[ "$status" -ne 0 ]]; then
    echo "Godot $label exited with status $status; see $log" >&2
    return "$status"
  fi
  # Godot frequently reports script parse/load failures while still exiting 0.
  # Treat these diagnostics as hard failures so CI cannot produce a false green.
  if grep -Eiq \
    'SCRIPT ERROR:|Parse Error:|Failed to load script|Error loading script|Could not resolve class|Could not find type|Class .* hides a global script class' \
    "$log"; then
    echo "Godot $label emitted script/parse/load errors; see $log" >&2
    return 1
  fi
}

echo "== 1/3: independent simulation build and tests =="
cmake -S "$SIM" -B "$BUILD_ROOT/simulation" -G Ninja \
  -DCMAKE_BUILD_TYPE=Debug \
  -DOPENVIC_SIM_BUILD_HEADLESS=ON \
  -DOPENVIC_SIM_BUILD_TESTS=ON
cmake --build "$BUILD_ROOT/simulation" --parallel
ctest --test-dir "$BUILD_ROOT/simulation" --output-on-failure -C Debug

echo "== 2/3: desktop GDExtension build and Godot project validation =="
# Godot loads the editor-specific GDExtension variant while importing the
# project. Building only template_debug leaves the manifest's editor library
# missing, so all native global classes/singletons appear undefined to GDScript.
(cd "$OPENVIC" && cmake --preset linux-x64-editor && cmake --build --preset linux-x64-editor --parallel)
EDITOR_EXTENSION="$OPENVIC/game/bin/openvic/libopenvic.linux.editor.x86_64.so"
test -s "$EDITOR_EXTENSION"
(cd "$OPENVIC" && cmake --preset linux-x64-template_debug && cmake --build --preset linux-x64-template_debug --parallel)
EXTENSION="$OPENVIC/game/bin/openvic/libopenvic.linux.template_debug.x86_64.so"
test -s "$EXTENSION"

if ! command -v "$GODOT" >/dev/null 2>&1; then
  echo "Godot 4.7.2 was not found. Set GODOT_BIN to the official Godot 4.7.2 binary." >&2
  exit 3
fi
run_godot_checked "editor import" "$GODOT" --headless --editor --path "$OPENVIC/game" --import --quit
run_godot_checked "game startup" "$GODOT" --headless --path "$OPENVIC/game" --quit-after 180

echo "== 3/3: desktop export (requires installed 4.7.2 Linux export template) =="
TEMPLATE_DIR="${GODOT_EXPORT_TEMPLATES:-$HOME/.local/share/godot/export_templates/4.7.2.stable}"
if [[ ! -s "$TEMPLATE_DIR/linux_debug.x86_64" ]]; then
  echo "Missing $TEMPLATE_DIR/linux_debug.x86_64; install the official Godot 4.7.2 export templates." >&2
  exit 4
fi
mkdir -p "$BUILD_ROOT/desktop"
run_godot_checked "linux export" "$GODOT" --headless --path "$OPENVIC/game" --export-debug "Linux/X11 x86_64" "$BUILD_ROOT/desktop/OpenVic.x86_64"
test -s "$BUILD_ROOT/desktop/OpenVic.x86_64"
test -s "$BUILD_ROOT/desktop/OpenVic.pck"
echo "OpenVic simulation tests, Godot script validation, and Linux desktop export passed."
