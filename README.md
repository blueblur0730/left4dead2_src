# Left 4 Dead 2

## 构建要求

- 64 位 Windows。
- 安装 Visual Studio 2022，选择“使用 C++ 的桌面开发”工作负载。
- 安装 MSVC v142（14.29）x86/x64 生成工具和 Windows 10 SDK。
- 安装 Git、Git LFS 和 Perl。使用 Git for Windows 时，脚本会自动使用其自带的 Perl；否则请确保 `perl.exe` 在 `PATH` 中。
- 首次构建需要网络，用于获取 `src/lib` 的 LFS 库文件。

## 构建步骤

```bat
git clone https://github.com/dreadcraftteam/left4dead2_src.git
cd left4dead2_src
build.cmd
```

脚本会自动初始化子模块、拉取依赖库，并执行 `Release | Win32` 全量构建（13 个静态库、22 个运行模块）。

使用 PowerShell 时运行 `powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1`；需要限制并行任务数时添加 `-Jobs N`。

## 构建产物

- 核心模块：`src\engine\Release\engine.dll`、`src\game\server\Release_left4dead2\server.dll`、`src\game\client\Release_left4dead2\client.dll`。
- 启动模块：`src\launcher\Release\launcher.dll` 和 `src\launcher_main\Release\left4dead2.exe`。后者是启动壳，会加载 `bin\launcher.dll` 的 `LauncherMain`，并非完整游戏客户端。
