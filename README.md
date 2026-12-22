# Left 4 Dead 2

## 构建要求

- 64 位 Windows。
- 安装 Visual Studio 2022，选择“使用 C++ 的桌面开发”工作负载。
- 安装 MSVC v142（14.29）x86/x64 生成工具和 Windows 10 SDK。
- 为 `shaderapidx9` 安装 VS2022 的 **C++ ATL for latest v143 build tools (x86 & x64)**；编译器和库仍统一使用 v142，只借用新版工具集提供的 ATL 头文件与 `atls.lib`（由 `build-support\win32-v142\atl-compat.props` 自动定位）。
- 安装 Git、Git LFS 和 Perl。使用 Git for Windows 时，脚本会自动使用其自带的 Perl；否则请确保 `perl.exe` 在 `PATH` 中。
- 首次构建需要网络，用于获取 `src/lib` 的 LFS 库文件。

## 构建步骤

```bat
git clone https://github.com/dreadcraftteam/left4dead2_src.git
cd left4dead2_src
build.cmd
```

脚本会自动初始化子模块、拉取依赖库，并执行 `Release | Win32` 全量构建（39 个项目：13 个静态库、26 个运行模块）。

使用 PowerShell 时运行 `powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1`；需要限制并行任务数时添加 `-Jobs N`。

## 构建产物

- 核心模块：`src\engine\Release\engine.dll`、`src\game\server\Release_left4dead2\server.dll`、`src\game\client\Release_left4dead2\client.dll`。
- 启动模块：`src\launcher\Release\launcher.dll` 和 `src\launcher_main\Release\left4dead2.exe`。后者是启动壳，会加载 `bin\launcher.dll` 的 `LauncherMain`，并非完整游戏客户端。
- 扩展运行模块（与上述五个目标一起位于 [Left4Dead2.sln](Left4Dead2.sln) 的 `Runtime Modules` 文件夹）：
  - 资源与文件：`filesystem_stdio.dll`（`src\filesystem\Release_Stdio\`）、`datacache.dll`、`studiorender.dll`、`scenefilecache.dll`、`inputsystem.dll`。
  - 声音：`soundsystem.dll`、`soundemittersystem.dll`、`vaudio_speex.dll`（`src\engine\voice_codecs\speex\Release\`）、`vaudio_miles.dll`（`src\engine\voice_codecs\miles\Release\`）。
  - 渲染与界面：`materialsystem.dll`、`shaderapidx9.dll`（`src\materialsystem\shaderapidx9\Release\`）、`shaderapiempty.dll`、`stdshader_dx9.dll`、`stdshader_dbg.dll`、`vgui2.dll`（`src\vgui2\src\Release\`）、`vguimatsurface.dll`、`gameui.dll`（`src\gameui\Release\`）、`serverbrowser.dll`。
  - 基础库与脚本：`vstdlib.dll`、`vscript.dll`、`tier0.dll`（`src\tier0\Release\`）。

新增模块均为 Release / Win32（x86）v142 产物；只做了构建与静态检查，未做游戏内加载测试。源码/配置里保留了必要的最小兼容调整：

- `src\filesystem\filesystem_stdio.cpp`：旧版 MSVC CRT 的 `FILE::_bufsiz` 写法仅对 v142 之前的工具链启用。
- `src\vscript\languages\squirrel3\squirrel\sqlexer.cpp`：修正现代 UCRT 预编译头与 `memdbg.h` 的包含条件，使 `MEM_ALLOC_CREDIT_` 正常展开。
- `src\tier0\assert_dialog.rc`：资源脚本改用 Windows SDK 的 `winres.h`，不依赖 MFC 的 `afxres.h`。官方遥测库未随仓库提供，`build-support\win32-v142\telemetry_stub.c` 用 MSVC v142 编译成静态桩，只提供链接所需的空实现；它不是真实遥测 SDK，也不会上报遥测，因此该 `tier0.dll` 不能视为官方运行库的等价替代（见下）。
- 生成工程中关闭旧 VPC 构建事件；为 `vaudio_speex`、`materialsystem`、`vguimatsurface`、`gameui` 等需要兼容旧汇编/运行时的模块关闭 SAFESEH，并按需链接 `legacy_stdio_definitions.lib`。`shaderapidx9` 通过可移植的 `atl-compat.props` 使用 ATL；`vaudio_miles` 使用 `build-support\miles-sdk-9.3b\include` 中的 Miles 头文件；`tier0` 链接上述遥测桩。

`shaderapidx9`、`gameui`、`vaudio_miles`、`tier0` 已补齐可获取的依赖并纳入解决方案，但它们的**运行时兼容性均未验证**：`vaudio_miles` 依赖公开的第三方 Miles 9.3b 头文件镜像（见 `build-support\README.md`），不保证与发行版的 `mss32.dll` 完全 ABI 匹配，也未验证音频播放；`gameui` 的 VPC 清单所列缺失 UI 资源仍被排除，DLL 可链接但界面资源可能不完整；`shaderapidx9` 是 v142 编译器搭配新版 ATL 构建的渲染后端，未验证实际渲染；`tier0` 使用遥测空桩，行为不等同官方 DLL。进行游戏运行验证时建议继续使用官方 DLL 作为基线，不要在未测试的情况下整包替换运行库。

仍未纳入的候选：`matchmaking` 源码已能编译，但链接依赖本仓库未提供且无法用开源头文件替代的 Xbox 专有库（如 `xgraphics.lib`、XMA 编码相关库），在 PC 构建中未找到经过验证的替代实现，因此不生成伪造桩 DLL；`dedicated` 等缺少 `unitlib.vpc` 或旧版未注册配置的条目也不在 PC 运行模块清单内。`appframework`、`particles_server` 是静态库，不属于新增 DLL。
