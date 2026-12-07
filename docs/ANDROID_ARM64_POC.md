# Android ARM64 GDExtension proof of concept

**Status: scaffolded; cross-compile and device load pending.** This is deliberately not described as Android support.

The pinned OpenVic revision has desktop-only CMake presets and its committed `game/bin/openvic.gdextension` manifest declares Linux, Windows and macOS libraries only. Its root CMake platform switch rejects Android. The script `scripts/openvic-android-arm64-poc.sh` applies a narrow, temporary patch inside the checked-out OpenVic submodule worktree: it adds an Android output-name branch and ARM64 debug/release manifest entries, and temporarily wires GNU libiconv into OpenVic-Dataloader for Android without changing any pinned upstream commit.

## Build

1. Recursively initialize the parent OpenVic submodule and its nested simulation/dependency submodules.
2. Install Android NDK r27.2 (or a compatible revision) and set `ANDROID_NDK_HOME`.
3. Run `bash scripts/openvic-android-arm64-poc.sh`.
4. Confirm the generated shared object is ELF AArch64 and archive its SHA-256 and build log.

The script does not commit a modified OpenVic submodule pointer or vendor upstream code into the parent repository. It also leaves the Android-specific libc++ namespace adjustment inside the disposable build directory. It fetches GNU libiconv 1.19 from the GNU archive, verifies SHA-256 before building, then applies a temporary OpenVic-Dataloader CMake patch to add the correct include path and static library link only for this Android experiment. GNU libiconv's library is LGPL-licensed; any distributable build must include the applicable notices and satisfy the licence's relinking/source obligations.

## Acceptance gates after cross-compilation

- Verify the library name and manifest path match exactly.
- Package the OpenVic Godot project with a Godot 4.7.2 Android ARM64 export template.
- Install on a physical ARM64 Android device.
- Confirm GDExtension registration, map data load, province selection/picking, shader rendering, touch input and sustained frame-time/memory behavior.
- Repeat with a release build before any release claim.

## Known risks

- Godot-cpp may need Android-specific configuration beyond the generic NDK toolchain; the first CI result will identify this.
- OpenVic-Dataloader uses GBK/Windows-936 conversion through iconv. Android's Bionic iconv API is limited and does not provide the required Windows-936 conversion; the POC now builds GNU libiconv 1.19 for ARM64 and supplies its headers/static library to the extension build.
- OpenVic's generated foonathan/memory node-size header assumes libc++ uses `std::__1`; Android NDK libc++ uses `std::__ndk1`. The POC rewrites only that generated header in the temporary build tree before compilation. Upstream source and submodule pins remain unchanged.
- Transitive native dependencies and static runtime linkage may need Android-specific treatment.
- The simulation's desktop-only dependencies or platform assumptions may surface at configure/link time.
- A successful shared-library cross-compile does not prove the Godot loader accepts the library or that the map works on a phone.

Do not promote Android as supported until the complete runtime acceptance gate passes.
