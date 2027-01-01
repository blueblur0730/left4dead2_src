# Left 4 Dead 2

**English** | [简体中文](README.zh-CN.md)

Windows build configuration and compatibility fixes for the Left 4 Dead 2 source tree.

This project is provided solely for learning, research, and technical exchange. **Commercial use is prohibited**, including resale, paid distribution, or any other profit-making use.

## Requirements

- 64-bit Windows with Visual Studio 2022 and the **Desktop development with C++** workload.
- **MSVC v142 (14.29) x86/x64 build tools** and a Windows 10 SDK.
- **C++ ATL for latest v143 build tools (x86 & x64)**. `shaderapidx9` uses ATL headers and `atls.lib`; the compiler remains v142.
- Git, Git LFS, and Perl. The script uses Perl from `PATH`, or falls back to the copy bundled with Git for Windows.
- Network access on the first build to initialize the `src/lib` submodule and download the required LFS archives.

## Build

```bat
git clone https://github.com/blueblur0730/left4dead2_src.git
cd left4dead2_src
build.cmd
```

The script:

1. Initializes `src/lib` and materializes the required static libraries with Git LFS.
2. Installs the v142-compatible `libprotobuf.lib`, `jpeglib.lib`, and `bzip2.lib` from `build-support\win32-v142`.
3. Rebuilds all 47 projects in `Left4Dead2.sln` as **Release | Win32** with the v142 toolset by default.
4. Verifies every build output and stages the compiled DLLs and rebuilt `left4dead2.exe` under `build`.

PowerShell can also be used directly:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
# Unoptimized debug build with PDB symbols, staged under build\x86\debug\
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1 -Configuration Debug
```

Limit the number of parallel build tasks with `-Jobs N`, for example `build.cmd -Jobs 8` or `build.cmd -Configuration Debug -Jobs 8`.

## Output

```text
build\
  x86\                    Win32 (32-bit) staging
    release\              Release layout (default)
      left4dead2.exe      rebuilt launcher
      bin\                engine and shared runtime DLLs
      left4dead2\bin\     client.dll, server.dll, and related DLLs
    debug\                Debug layout
      left4dead2.exe      rebuilt debug launcher
      bin\                debug engine and shared runtime DLLs
      left4dead2\bin\     debug client.dll, server.dll, and related DLLs
  x64\                    reserved native 64-bit staging (not built yet)
    release\
    debug\
```

The staging tree contains the compiled DLLs and launcher only. Copy them over the matching locations in a Left 4 Dead 2 installation to test them. The original build outputs remain in their project directories (`src\launcher_main\Release\left4dead2.exe` and `src\launcher_main\Debug\left4dead2.exe`).

## Dependencies

The build uses archives under `src/lib`, plus the DirectX 9 libraries already in `src\DX9SDK\lib`. An unrelated collection of multi-platform `.lib` files is not a drop-in replacement for this tree.

- **Built from this source tree:** `tier1`, `tier2`, `tier3`, `mathlib`, `bitmap`, `bonesetup`, `choreoobjects`, `dmxloader`, `particles`, `raytrace`, `responselib`, `matsys_controls`, `vgui_controls`, `appframework`, `socketlib`, `vtf`, `particles_server`, `shaderlib`, `vgui_surfacelib`, `videocfg`, and `vpklib`. The `tier0` and `vstdlib` DLL projects also generate their import libraries.
- **Third-party and SDK libraries:** Protobuf, libjpeg, bzip2, Crypto++, Steam API, Miles Sound System, NVIDIA and ATI texture compression, `fileextd`, DirectX 9 (`d3d9`, `d3dx9`, `dsound`, `dxguid`), Speex, and the DESKey archives in `src\tier0\DESKey`.

`build.ps1` pulls only the libraries needed by these projects. The three compatibility builds replace the corresponding files in the working copy of `src/lib`; see [build-support/README.md](build-support/README.md) for their sources, hashes, and limitations. The telemetry library is a local link stub, not a functional telemetry implementation. Windows SDK, MSVC, and ATL libraries are supplied by the installed toolsets.
