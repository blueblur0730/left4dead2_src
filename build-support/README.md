# Win32 / v142 compatibility inputs

`build.ps1` overlays these three x86 static libraries into `src/lib` before rebuilding the solution. They are rebuilds of open-source libraries from this tree or their upstream sources, produced with MSVC v142 (14.29), `/O2 /MT`, so they use the same runtime as the v142-compiled game modules. They are not official Valve binaries. The original `src/lib` submodule remains unchanged; the overlay only replaces the working-tree copies on the build machine. The real `cryptlib.lib` is not rebuilt here: `build.ps1` now also materializes the existing LFS entry `common/vc8/cryptlib.lib` for `gameui`.

| File in `build-support/win32-v142` | Source | Destination in `src/lib` | Size (bytes) | SHA-256 |
|---|---|---|---:|---|
| `libprotobuf.lib` | protobuf 2.3.0 runtime C++ sources (32 translation units from `vsprojects/libprotobuf.vcproj`), compiled as `/MT /EHsc` with the C++ standard headers forced into the old translation units | `win32/release/VS2010/libprotobuf.lib` | 8,694,080 | `38f4418d202adb156b4c84c64567216f39a1e81b2e6e816f89a7881f67af7d6a` |
| `jpeglib.lib` | Independent JPEG Group JPEG-6b library sources, with the three modified headers already present in this tree (`jconfig.h`, `jmorecfg.h`, `jpeglib.h`) | `common/jpeglib.lib` | 292,716 | `bc256adc06f9d1df46e9f298413ace89c25e80d5b4364799528c754ce9641835` |
| `bzip2.lib` | The source already under `src/utils/bzip2` (library objects only; no command-line program) | `common/vc7/bzip2.lib` | 96,592 | `0c5be0b90c95e984b72476d2dfe528549c3f202e05d2c52ee71105214e210713` |

The original protobuf 2.3.0 notices are in `src/thirdparty/protobuf-2.3.0/COPYING.txt`; its runtime sources were available in the original checkout's ignored `src/thirdparty/protobuf-2.3.0` tree. The rebuild uses `/D_CRT_SECURE_NO_WARNINGS /D_CRT_NONSTDC_NO_DEPRECATE /D_SILENCE_STDEXT_HASH_DEPRECATION_WARNINGS` and compatibility warnings disabled for the old code, and links only the 32 runtime objects listed by the upstream project. bzip2 and JPEG-6b retain their upstream licenses; the JPEG headers are already in `src/public/jpeglib`.

The remaining static libraries are rebuilt from tracked sources by `Left4Dead2.sln` itself. After `build.cmd` succeeds, the rebuilt outputs exist only in the ignored `src/lib/public` working tree and are intentionally not committed.

## Telemetry link stub (`win32-v142/telemetry_stub.*`)

The bundled `tier0` sources reference RAD Telemetry, but `src/thirdparty/telemetry/lib/telemetry32.link.lib` is not shipped. `telemetry_stub.c` is a small project compatibility shim (not the RAD SDK) built with x86 MSVC v142 as `/O2 /MT /TC`. It supplies the six link symbols (`tmStartup`, `tmShutdown`, `tmGetVersion`, `tmInitializeContext`, `tmGetPlatformInformation`, `tmLoadTelemetryEx`); startup/initialization report `TMERR_DISABLED` and no context or telemetry API table is created. It does not load a telemetry DLL, open sockets, profile the game, or replace the official runtime library's behaviour. Keep this caveat when validating `tier0.dll`.

As in VPC's original `tier0.vpc`, the rebuilt `tier0.dll` publishes its import library to `src/lib/public/tier0.lib`; `vstdlib.dll` similarly publishes `src/lib/public/vstdlib.lib`. The solution therefore orders `tier0` first, `vstdlib` next, and the remaining projects after those import libraries exist. A parallel clean rebuild uses the newly produced import libraries, not stale copies. Both files live in the ignored/overlaid `src/lib` working tree and are not committed.

| File | Size (bytes) | SHA-256 |
|---|---:|---|
| `telemetry_stub.c` | 1,690 | `ba81121924ae4e07b0d8bb47b51913a4cf0fd128e079e0bbacf9b3b40026640c` |
| `telemetry_stub.lib` | 2,560 | `5e70faa1baaebb277fd3ddb848232ec3cf2ed34039b172a3e6e31d89ffacc51c` |

## Miles 9.3b headers (`miles-sdk-9.3b/include/`)

The VPC tree references `Miles/MSS.H`, but the matching historical Valve SDK headers were not included. To restore a compiling `vaudio_miles`, this tree now vendors two headers from the public `sigmaco/milesss-v9.3b` GitHub mirror (retrieved from its `main` snapshot through jsDelivr). These are third-party mirror files, not headers extracted from the shipped `mss32.dll` and not an official Valve/RAD release archive. Check the upstream project's notices before redistribution. Only headers are added; the actual `src/lib/common/mss32.lib` still comes from the original LFS submodule.

| Vendored file | Upstream mirror path | Size (bytes) | SHA-256 |
|---|---|---:|---|
| `miles-sdk-9.3b/include/Miles/MSS.H` | `win/sdk/include/mss.h` | 332,880 | `2dc7dd894410c3613c3bc213d4823366557230a7ca42d1630c40cc5cb1759f83` |
| `miles-sdk-9.3b/include/rrCore.h` | `win/sdk/include/rrCore.h` | 68,828 | `00df6e1f5e4e1aa5ebb8322be8ef7c7349501788beba466e96a2362cfa8b0fc2` |

`vaudio_miles.dll` is built successfully with these headers, but it has not been loaded or listened to. Header-version compatibility with the shipped `mss32.dll` remains a runtime test item.

## ATL discovery (`win32-v142/atl-compat.props`)

`shaderapidx9` uses ATL (`atlcomtime.h`, `atls.lib`) while the curated projects stay on the v142 compiler. Installed v142 toolsets here do not include ATL. The props file is imported after `Microsoft.Cpp.props` by that project, enumerates `$(VCInstallDir)Tools\MSVC`, and selects the newest installed toolset directory for the ATL include and x86 static-library paths. No local drive letter or toolset patch version is stored in the resolved project. Visual Studio Installer must include the C++ ATL component for the VS 2022 v143 build tools; `build.ps1` checks for it before rebuilding. The produced DLL is build-verified only, not rendering-verified.
