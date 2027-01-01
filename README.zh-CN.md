# Left 4 Dead 2

[English](README.md) | **简体中文**

面向 Windows 的 Left 4 Dead 2 源码构建配置与兼容性修复。

本项目仅供学习、研究与技术交流使用，**禁止商用**，包括但不限于转售、付费分发或以其他方式牟利。

## 编译需求

- 64 位 Windows 和 Visual Studio 2022，安装“使用 C++ 的桌面开发”工作负载。
- **MSVC v142（14.29）x86/x64 生成工具**和 Windows 10 SDK。
- **C++ ATL for latest v143 build tools (x86 & x64)**。`shaderapidx9` 需要 ATL 头文件和 `atls.lib`，但 C++ 编译器仍使用 v142。
- Git、Git LFS 和 Perl。脚本优先使用 `PATH` 中的 Perl，否则自动使用 Git for Windows 自带的 Perl。
- 首次编译需要网络，以初始化 `src/lib` 子模块并下载所需的 LFS 静态库。

## 编译步骤

```bat
git clone https://github.com/blueblur0730/left4dead2_src.git
cd left4dead2_src
build.cmd
```

脚本会：

1. 初始化 `src/lib`，并用 Git LFS 拉取所需的静态库实体。
2. 从 `build-support\win32-v142` 安装兼容 v142 的 `libprotobuf.lib`、`jpeglib.lib` 和 `bzip2.lib`。
3. 默认使用 v142 工具集，以 **Release | Win32** 全量重建 `Left4Dead2.sln` 中的 47 个工程。
4. 校验全部编译产物，并将编译好的 DLL 和重新编译的 `left4dead2.exe` 按游戏目录结构放入 `build`。

也可以直接调用 PowerShell：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
# 关闭优化的 Debug 构建，带 PDB 符号并输出到 build\x86\debug\
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1 -Configuration Debug
```

限制并行任务数可添加 `-Jobs N`，例如 `build.cmd -Jobs 8` 或 `build.cmd -Configuration Debug -Jobs 8`。

## 输出

```text
build\
  x86\                    Win32（32 位）暂存目录
    release\              Release 目录结构（默认）
      left4dead2.exe      重新编译的启动器
      bin\                engine 和共享运行时 DLL
      left4dead2\bin\     client.dll、server.dll 及相关 DLL
    debug\                Debug 目录结构
      left4dead2.exe      重新编译的 Debug 启动器
      bin\                Debug 版 engine 和共享运行时 DLL
      left4dead2\bin\     Debug 版 client.dll、server.dll 及相关 DLL
  x64\                    预留的原生 64 位暂存目录（尚未支持构建）
    release\
    debug\
```

暂存目录只包含编译好的 DLL 和启动器。测试时，将它们覆盖到 Left 4 Dead 2 安装目录的对应位置。原始编译输出仍位于各工程目录（`src\launcher_main\Release\left4dead2.exe` 与 `src\launcher_main\Debug\left4dead2.exe`）。

## 依赖库

构建使用 `src/lib` 中的静态库，以及 `src\DX9SDK\lib` 中已有的 DirectX 9 库。任意收集的多平台 `.lib` 文件不能直接替代本工程要求的库。

- **由本源码树编译：** `tier1`、`tier2`、`tier3`、`mathlib`、`bitmap`、`bonesetup`、`choreoobjects`、`dmxloader`、`particles`、`raytrace`、`responselib`、`matsys_controls`、`vgui_controls`、`appframework`、`socketlib`、`vtf`、`particles_server`、`shaderlib`、`vgui_surfacelib`、`videocfg` 和 `vpklib`。`tier0` 与 `vstdlib` 的 DLL 工程还会生成各自的导入库。
- **第三方及 SDK 库：** Protobuf、libjpeg、bzip2、Crypto++、Steam API、Miles Sound System、NVIDIA 与 ATI 纹理压缩库、`fileextd`、DirectX 9（`d3d9`、`d3dx9`、`dsound`、`dxguid`）、Speex，以及 `src\tier0\DESKey` 中的 DESKey 静态库。

`build.ps1` 只拉取这些工程需要的库。三个兼容库会替换 `src/lib` 工作区中的对应文件；其源码、哈希和限制见 [build-support/README.md](build-support/README.md)。遥测库是本地链接占位，不提供真正的遥测功能。Windows SDK、MSVC 和 ATL 库由已安装的工具集提供。
