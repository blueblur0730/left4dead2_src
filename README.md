# Left 4 Dead 2

## 编译需求

- 64 位 Windows，Visual Studio 2022，安装“使用 C++ 的桌面开发”工作负载。
- MSVC v142（14.29）x86/x64 生成工具和 Windows 10 SDK。
- 安装 VS2022 的 **C++ ATL for latest v143 build tools (x86 & x64)**；`shaderapidx9` 需要 ATL，C++ 编译器仍使用 v142。
- Git、Git LFS 和 Perl。Git for Windows 自带的 Perl 会被自动使用，否则需将 `perl.exe` 加入 `PATH`。
- 首次编译需要网络，以下载 `src/lib` 子模块及 LFS 静态库。

## 编译步骤

```bat
git clone https://github.com/dreadcraftteam/left4dead2_src.git
cd left4dead2_src
build.cmd
```

脚本会自动初始化子模块、拉取依赖库，并对 `Left4Dead2.sln` 执行 `Release | Win32` 全量重建，成功后按游戏的 `bin`、`left4dead2\bin` 目录结构将全部 DLL 放入根目录 `build\`。

也可直接使用 PowerShell：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

限制并行任务数可添加 `-Jobs N`，例如 `build.cmd -Jobs 8`。
