# OpenVic integration

**Decision:** OpenVic is adopted as the upstream grand-strategy foundation for evaluation and adaptation.  
**Upstream:** https://github.com/OpenVicProject/OpenVic  
**Pinned upstream commit:** `d035891063a6925021fc36f9eaa0e00456b32774`  
**Integration:** Git submodule at `third_party/OpenVic`  
**Submodule URL:** `https://github.com/OpenVicProject/OpenVic.git`  
**Upstream license:** MIT (retain the upstream license and copyright notices)

## What has changed

This repository now pins the OpenVic source tree as a Git submodule. The upstream code is not copied into or modified by the parent repository. Pinning an exact commit makes the dependency reproducible and avoids silently following upstream changes.

Clone with submodules:

```sh
git clone --branch empire-strategy-foundation --recurse-submodules https://github.com/Megamind33-tech/Frontline-Zero.git
cd Frontline-Zero
git submodule status
```

If the repository is already cloned:

```sh
git submodule update --init --recursive
```

OpenVic itself has a nested first-party submodule, `OpenVic-Simulation`; recursive submodule initialization is required.

## Why OpenVic is the chosen base

OpenVic is a native Godot grand-strategy project. Relevant systems include:
- province-based map rendering and selection;
- province hover and selection highlighting;
- map modes and map labels;
- strategic session and country/province UI architecture;
- a C++ GDExtension-backed simulation layer.

Its upstream README specifies Godot 4.7.2, CMake 3.28+, Ninja and Python 3. It documents desktop build presets for Windows x64, Linux x64 and macOS universal. The current inspected `CMakePresets.json` does not contain an Android preset.

## Important scope boundary

We are adapting OpenVic's technology, not adopting its historical campaign or copying its game content wholesale.

- Do not import Victoria 2 proprietary data, maps, art, audio, localisation or other assets.
- Do not present OpenVic's existing map or political setup as our approved campaign.
- Our historical world, scenario start date, political entities, provincial boundaries, demographics, trade and events must be independently researched and documented.
- Keep original project-specific systems in clearly separated modules so upstream updates remain manageable.
- Preserve OpenVic's MIT license and copyright notices in all distributions that include its code.

## Android feasibility gate

OpenVic is pinned, but Android support is **not yet verified**. Godot supports GDExtension on Android when the extension developer supplies native Android binaries, but OpenVic's currently documented build presets are desktop-only.

Before making OpenVic the shipped Android runtime, prove all of the following:
1. Build the C++ extension for Android ARM64 against the correct Godot 4.7.2 ABI.
2. Resolve every nested dependency for Android and confirm each dependency's license and platform support.
3. Load the OpenVic map scene and province data in a minimal Android app.
4. Verify province picking, map shader behavior, input and data loading.
5. Measure startup time, memory and frame time on a physical Android device.
6. Confirm a viable CI build and release packaging path for desktop and Android.

If the existing extension architecture cannot be made practical on Android, preserve OpenVic as the strategic design/code reference and port or replace the required modules with a mobile-compatible implementation. Do not abandon the whole project or silently drop Android support.

## Next implementation gates

1. Recover the approved game bible and lock the exact scenario date, theatre and scope.
2. Build OpenVic desktop from the pinned submodule and record the result; do not claim success until logs/build artifacts confirm it.
3. Audit all submodules, CMake-fetched dependencies, assets and data licensing.
4. Produce the Android GDExtension proof-of-concept.
5. Create our own scenario data pipeline using sourced physical geography and independently researched historical political geography.
6. Integrate Frontline Zero tactical combat only through an explicit battle-state interface after its code and asset reuse audit.

## Current validation status

- [x] OpenVic upstream repository verified as public and MIT-licensed.
- [x] Exact upstream commit pinned as a Git submodule.
- [x] OpenVic's nested simulation submodule requirement identified.
- [x] Current upstream documented desktop presets inspected.
- [ ] Recursive submodule clone executed in a local working tree.
- [ ] Desktop OpenVic build executed.
- [ ] Android extension build executed.
- [ ] Android runtime tested on a physical device.
- [ ] Historical scenario data approved and imported.

This document records the integration decision and source pin. It does not claim that OpenVic has been built or run inside this repository.
