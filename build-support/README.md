# Win32 / v142 compatibility libraries

`build.ps1` overlays these three x86 static libraries into `src/lib` before rebuilding the solution. They are rebuilds of open-source libraries from this tree or their upstream sources, produced with MSVC v142 (14.29), `/O2 /MT`, so they use the same runtime as the v142-compiled game modules. They are not official Valve binaries. The original `src/lib` submodule remains unchanged; the overlay only replaces the working-tree copies on the build machine.

| File in `build-support/win32-v142` | Source | Destination in `src/lib` | Size (bytes) | SHA-256 |
|---|---|---|---:|---|
| `libprotobuf.lib` | protobuf 2.3.0 runtime C++ sources (32 translation units from `vsprojects/libprotobuf.vcproj`), compiled as `/MT /EHsc` with the C++ standard headers forced into the old translation units | `win32/release/VS2010/libprotobuf.lib` | 8,694,080 | `38f4418d202adb156b4c84c64567216f39a1e81b2e6e816f89a7881f67af7d6a` |
| `jpeglib.lib` | Independent JPEG Group JPEG-6b library sources, with the three modified headers already present in this tree (`jconfig.h`, `jmorecfg.h`, `jpeglib.h`) | `common/jpeglib.lib` | 292,716 | `bc256adc06f9d1df46e9f298413ace89c25e80d5b4364799528c754ce9641835` |
| `bzip2.lib` | The source already under `src/utils/bzip2` (library objects only; no command-line program) | `common/vc7/bzip2.lib` | 96,592 | `0c5be0b90c95e984b72476d2dfe528549c3f202e05d2c52ee71105214e210713` |

The original protobuf 2.3.0 notices are in `src/thirdparty/protobuf-2.3.0/COPYING.txt`; its runtime sources were available in the original checkout's ignored `src/thirdparty/protobuf-2.3.0` tree. The rebuild uses `/D_CRT_SECURE_NO_WARNINGS /D_CRT_NONSTDC_NO_DEPRECATE /D_SILENCE_STDEXT_HASH_DEPRECATION_WARNINGS` and compatibility warnings disabled for the old code, and links only the 32 runtime objects listed by the upstream project. bzip2 and JPEG-6b retain their upstream licenses; the JPEG headers are already in `src/public/jpeglib`.

The remaining 13 static libraries are rebuilt from tracked sources by `Left4Dead2.sln` itself. After `build.cmd` succeeds, the rebuilt outputs exist only in the ignored `src/lib/public` working tree and are intentionally not committed.
