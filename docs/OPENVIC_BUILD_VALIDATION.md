# OpenVic build and validation plan

This branch validates the pinned OpenVic source without importing its campaign content.

## Locked inputs

- Parent submodule: `third_party/OpenVic`
- Parent pin: `d035891063a6925021fc36f9eaa0e00456b32774`
- Nested simulation: `third_party/OpenVic/extension/deps/openvic-simulation`
- Engine: Godot 4.7.2
- Desktop toolchain: CMake 3.28+, Ninja Multi-Config, Python 3, C++ compiler and Linux TBB development package.

The upstream root `.gitmodules` declares OpenVic-Simulation at `extension/deps/openvic-simulation`. Recursive initialization is required because the simulation and its own first-party dependencies are nested.

## Independent validation gates

1. **Simulation-only:** configure OpenVic-Simulation as its own CMake project, build its headless executable and unit tests, then run CTest. This isolates simulation correctness from Godot, rendering and the GDExtension.
2. **Map/runtime-only:** build the OpenVic GDExtension using `linux-x64-template_debug`, import the Godot project in headless editor mode, then run the game project headlessly. This proves native extension loading and project startup; it does not by itself prove visual map quality or interaction correctness.
3. **Desktop deliverable:** export the Linux desktop preset after the extension and Godot export template are present. Preserve the native extension beside the exported game resources.
4. **Android ARM64:** separate cross-compilation experiment. Upstream's pinned CMake presets and `.gdextension` manifest do not currently declare Android binaries. The POC patch adds only an Android library name/manifest entry; a successful compile and device load are separate acceptance gates.

## Commands

Run `bash scripts/openvic-validate.sh` after recursive checkout. The workflow `.github/workflows/openvic-validation.yml` runs the same gates on a clean Ubuntu runner and stores logs/artifacts.

## What counts as a pass

- Simulation pass: CMake build succeeds and CTest reports zero failures.
- Map pass: extension exists at the path referenced by the manifest; Godot import and headless startup exit zero without missing GDExtension/library errors.
- Desktop pass: Godot export exits zero and the exported executable and PCK are present.
- Android compile pass: an ARM64 shared library is produced and its ELF machine is AArch64. This is not a device-runtime pass.
- Android runtime pass: the APK loads the GDExtension on an ARM64 device and the map scene renders, picks provinces and loads data without errors.

Do not combine these gates into one generic "build passed" statement. Record each result separately.


## Map-data limitation

The pinned OpenVic `GameStart` scene looks for a Victoria 2-compatible base-data directory and does not enter a game session when none is configured. This project must not ship Victoria 2 proprietary data. Therefore the current headless map gate is deliberately limited to GDExtension registration, project/resource import and startup smoke testing. It is **not** a map-data, province-picking or visual-render pass.

A separate map acceptance fixture is still required: synthetic, redistributable province definitions, province-ID image, terrain textures and map metadata that exercise `MapView` without loading proprietary game data. Until that fixture exists, report the map subsystem as build/import-smoke-tested only, not gameplay-tested.
