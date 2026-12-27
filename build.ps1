[CmdletBinding()]
param(
    [ValidateSet('Release', 'Debug')]
    [string]$Configuration = 'Release',
    [int]$Jobs = [Environment]::ProcessorCount
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $root

function Write-Step([string]$Message) {
    Write-Host "==> $Message" -ForegroundColor Cyan
}

Write-Step 'Checking Git, Git LFS, Perl and the src/lib submodule'
$git = Get-Command git.exe -ErrorAction SilentlyContinue
if (-not $git) { throw 'Git was not found on PATH.' }
& $git.Source lfs version *> $null
if ($LASTEXITCODE -ne 0) { throw 'Git LFS was not found. Install it from https://git-lfs.com/ and run this script again.' }

# The server's VPC rules use perl to convert embedded Squirrel scripts into C++
# headers. The standard Git for Windows installation bundles Perl, but does not
# put it on PATH by default. Prefer an existing Perl; otherwise expose Git's.
$perlCommand = Get-Command perl.exe -ErrorAction SilentlyContinue
if ($perlCommand) {
    $perl = $perlCommand.Source
} else {
    $gitRoot = Split-Path -Parent (Split-Path -Parent $git.Source)
    $bundledPerl = Join-Path $gitRoot 'usr\bin\perl.exe'
    if (Test-Path -LiteralPath $bundledPerl -PathType Leaf) {
        $env:Path = (Split-Path -Parent $bundledPerl) + ';' + $env:Path
        $perl = $bundledPerl
    }
}
if (-not $perl) {
    throw 'Perl was not found. Install Perl or use Git for Windows with its bundled usr\bin\perl.exe, then run this script again.'
}
Write-Host "    Perl: $perl"

if (-not (Test-Path -LiteralPath 'src\lib\.git')) {
    & $git.Source submodule update --init --recursive
    if ($LASTEXITCODE -ne 0) { throw 'Failed to initialize the src/lib submodule.' }
}

# The imported library tree stores .gitattributes itself as an LFS pointer.
# Supply the real attribute rule locally so Git LFS can materialize the .lib files.
$libRoot = Join-Path $root 'src\lib'
$attrPath = Join-Path $libRoot '.gitattributes'
$attrRule = '* filter=lfs diff=lfs merge=lfs -text'
if (-not (Test-Path -LiteralPath $attrPath) -or ((Get-Content -LiteralPath $attrPath -Raw).Trim() -ne $attrRule)) {
    Set-Content -LiteralPath $attrPath -Value $attrRule -Encoding Ascii
}
# Only materialize archives needed by these projects. The library repository
# contains many unrelated archives, and rebuilt archives replace some tracked
# paths in src/lib, so an unrestricted `git lfs pull` is unnecessary.
$lfsLibraries = @(
    'win32/release/VS2010/libprotobuf.lib',
    'common/vc8/cryptlib.lib',
    'public/bitmap.lib', 'public/bonesetup.lib', 'public/choreoobjects.lib',
    'public/dmxloader.lib', 'common/fileextd.lib', 'public/mathlib.lib',
    'public/matsys_controls.lib', 'public/npsclient.lib', 'public/particles.lib',
    'public/raytrace.lib', 'public/steam_api.lib', 'public/tier0.lib',
    'public/tier1.lib', 'public/tier2.lib', 'public/tier3.lib',
    'public/vgui_controls.lib', 'public/videocfg.lib', 'public/vstdlib.lib',
    'common/mss32.lib', 'public/vpklib.lib', 'public/shaderlib.lib',
    'public/vgui_surfacelib.lib'
)
$missingLibraries = @(
    foreach ($relative in $lfsLibraries) {
        $file = Join-Path $libRoot ($relative -replace '/', '\')
        $isPointer = (Test-Path -LiteralPath $file -PathType Leaf) -and
            ((Get-Item -LiteralPath $file).Length -lt 1024) -and
            ((Get-Content -LiteralPath $file -TotalCount 1) -eq 'version https://git-lfs.github.com/spec/v1')
        if (-not (Test-Path -LiteralPath $file -PathType Leaf) -or $isPointer) { $relative }
    }
)
if ($missingLibraries.Count -gt 0) {
    Write-Host "    Materializing $($missingLibraries.Count) required LFS libraries"
    foreach ($relative in $missingLibraries) {
        & $git.Source -C $libRoot lfs pull "--include=$relative"
        if ($LASTEXITCODE -ne 0) { throw "git lfs pull failed for $relative. Check network access to the LFS endpoint and retry." }
    }
} else {
    Write-Host '    Required LFS libraries are already materialized.'
}

Write-Step 'Installing the three prebuilt v142 compatibility libraries'
$deps = Join-Path $root 'build-support\win32-v142'
$libraries = @(
    @{ Name = 'libprotobuf.lib'; Destination = 'win32\release\VS2010\libprotobuf.lib' },
    @{ Name = 'jpeglib.lib';     Destination = 'common\jpeglib.lib' },
    @{ Name = 'bzip2.lib';       Destination = 'common\vc7\bzip2.lib' }
)
foreach ($library in $libraries) {
    $source = Join-Path $deps $library.Name
    $target = Join-Path $libRoot $library.Destination
    if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw "Missing build dependency: $source" }
    Copy-Item -LiteralPath $source -Destination $target -Force
    Write-Host "    $($library.Name) -> $target"
}

Write-Step 'Locating Visual Studio 2022 and the v142 x86 build tools'
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
if (-not (Test-Path -LiteralPath $vswhere)) { throw 'vswhere.exe was not found. Install Visual Studio 2022 with the Desktop development with C++ workload.' }
$installation = @(& $vswhere -latest -products * -version '[17.0,18.0)' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath)
if ($LASTEXITCODE -ne 0 -or $installation.Count -eq 0 -or -not $installation[0]) {
    throw 'Visual Studio 2022 with x86/x64 C++ build tools was not found.'
}
$installation = $installation[0].Trim()
$msbuild = Join-Path $installation 'MSBuild\Current\Bin\MSBuild.exe'
if (-not (Test-Path -LiteralPath $msbuild -PathType Leaf)) { throw "MSBuild was not found at $msbuild" }
$tools = Join-Path $installation 'VC\Tools\MSVC'
$v142 = Get-ChildItem -LiteralPath $tools -Directory -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like '14.29.*' } |
    Sort-Object Name -Descending |
    Select-Object -First 1
if (-not $v142) { throw 'The v142 toolset was not found. In Visual Studio Installer, add "MSVC v142 - VS 2019 C++ x64/x86 build tools (latest)".' }
# shaderapidx9 uses ATL headers and atls.lib. They are not shipped with v142;
# atl-compat.props selects the newest installed toolset that provides them.
# The VS 2022 v143 C++ tools normally include ATL, while the compiler remains v142.
$atl = Get-ChildItem -LiteralPath $tools -Directory -ErrorAction SilentlyContinue |
    Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'atlmfc\include\atlcomtime.h') -PathType Leaf } |
    Sort-Object Name -Descending |
    Select-Object -First 1
if (-not $atl) { throw 'ATL headers/libs were not found. In Visual Studio Installer, add "C++ ATL for latest v143 build tools (x86 & x64)". The projects still compile with v142.' }
if ($Jobs -lt 1) { $Jobs = 1 }
Write-Host "    MSBuild: $msbuild"
Write-Host "    v142:    $($v142.FullName)"
Write-Host "    ATL:     $($atl.FullName)"
Write-Host "    Jobs:    $Jobs"

$isDebug = $Configuration -eq 'Debug'
Write-Step "Rebuilding Left4Dead2.sln ($Configuration | Win32)"
# Rebuild all 47 projects: 21 static libraries and 26 runtime targets. The
# static libraries must be produced with the same v142 runtime as the runtime
# targets. The legacy VPC events are off in the curated project files, so
# editing/building is confined to this tree.
& $msbuild (Join-Path $root 'Left4Dead2.sln') /nologo "/m:$Jobs" /t:Rebuild /v:minimal "/p:Configuration=$Configuration" /p:Platform=Win32 /p:PlatformToolset=v142 /p:WindowsTargetPlatformVersion=10.0
if ($LASTEXITCODE -ne 0) { throw "MSBuild failed with exit code $LASTEXITCODE." }

Write-Step 'Collecting build artifacts'
$artifacts = @(
    @{ Source = 'src\engine\Release\engine.dll';                                   Stage = 'bin\engine.dll' }
    @{ Source = 'src\game\server\Release_left4dead2\server.dll';                   Stage = 'left4dead2\bin\server.dll' }
    @{ Source = 'src\game\client\Release_left4dead2\client.dll';                   Stage = 'left4dead2\bin\client.dll' }
    @{ Source = 'src\launcher\Release\launcher.dll';                               Stage = 'bin\launcher.dll' }
    @{ Source = 'src\launcher_main\Release\left4dead2.exe';              Stage = 'left4dead2.exe' }
    @{ Source = 'src\datacache\Release\datacache.dll';                             Stage = 'bin\datacache.dll' }
    @{ Source = 'src\filesystem\Release_Stdio\filesystem_stdio.dll';               Stage = 'bin\filesystem_stdio.dll' }
    @{ Source = 'src\gameui\Release\gameui.dll';                                   Stage = 'bin\gameui.dll' }
    @{ Source = 'src\inputsystem\Release\inputsystem.dll';                         Stage = 'bin\inputsystem.dll' }
    @{ Source = 'src\materialsystem\Release\materialsystem.dll';                   Stage = 'bin\materialsystem.dll' }
    @{ Source = 'src\materialsystem\shaderapiempty\Release\shaderapiempty.dll';    Stage = 'bin\shaderapiempty.dll' }
    @{ Source = 'src\materialsystem\shaderapidx9\Release\shaderapidx9.dll';        Stage = 'bin\shaderapidx9.dll' }
    @{ Source = 'src\materialsystem\stdshaders\Release_dbg\stdshader_dbg.dll';    Stage = 'bin\stdshader_dbg.dll' }
    @{ Source = 'src\materialsystem\stdshaders\Release_dx9\stdshader_dx9.dll';    Stage = 'bin\stdshader_dx9.dll' }
    @{ Source = 'src\scenefilecache\Release\scenefilecache.dll';                   Stage = 'bin\scenefilecache.dll' }
    @{ Source = 'src\serverbrowser\Release\serverbrowser.dll';                     Stage = 'bin\serverbrowser.dll' }
    @{ Source = 'src\soundemittersystem\Release\soundemittersystem.dll';           Stage = 'bin\soundemittersystem.dll' }
    @{ Source = 'src\soundsystem\Release\soundsystem.dll';                         Stage = 'bin\soundsystem.dll' }
    @{ Source = 'src\studiorender\Release\studiorender.dll';                       Stage = 'bin\studiorender.dll' }
    @{ Source = 'src\tier0\Release\tier0.dll';                                     Stage = 'bin\tier0.dll' }
    @{ Source = 'src\engine\voice_codecs\miles\Release\vaudio_miles.dll';          Stage = 'bin\vaudio_miles.dll' }
    @{ Source = 'src\engine\voice_codecs\speex\Release\vaudio_speex.dll';          Stage = 'bin\vaudio_speex.dll' }
    @{ Source = 'src\vgui2\src\Release\vgui2.dll';                                 Stage = 'bin\vgui2.dll' }
    @{ Source = 'src\vguimatsurface\Release\vguimatsurface.dll';                   Stage = 'bin\vguimatsurface.dll' }
    @{ Source = 'src\vscript\Release\vscript.dll';                                 Stage = 'bin\vscript.dll' }
    @{ Source = 'src\vstdlib\Release\vstdlib.dll';                                 Stage = 'bin\vstdlib.dll' }
)
if ($isDebug) {
    foreach ($artifact in $artifacts) {
        $artifact.Source = $artifact.Source.
            Replace('\Release_left4dead2\', '\Debug_left4dead2\').
            Replace('\Release_Stdio\', '\Debug_Stdio\').
            Replace('\Release_dbg\', '\Debug_dbg\').
            Replace('\Release_dx9\', '\Debug_dx9\').
            Replace('\Release\', '\Debug\')
    }
}
foreach ($artifact in $artifacts) {
    $relative = $artifact.Source
    $file = Join-Path $root $relative
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { throw "Expected output is missing: $relative" }
    $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLower()
    Write-Host ("    {0}  {1,10:N0} bytes  SHA-256 {2}" -f $relative, (Get-Item -LiteralPath $file).Length, $hash)
}

# Collect the compiled DLLs and launcher in a standalone tree that mirrors
# their locations in the game directory. No game assets or PDBs are copied.
$stagedArtifacts = @($artifacts | Where-Object { $_.Stage })
$stagingRoot = Join-Path $root 'build'
if ($isDebug) { $stagingRoot = Join-Path $stagingRoot 'debug' }
Write-Step "Staging $($stagedArtifacts.Count) runtime files in $stagingRoot\"
foreach ($artifact in $stagedArtifacts) {
    $source = Join-Path $root $artifact.Source
    $destination = Join-Path $stagingRoot $artifact.Stage
    $destinationDirectory = Split-Path -Parent $destination
    if (-not (Test-Path -LiteralPath $destinationDirectory -PathType Container)) {
        New-Item -ItemType Directory -Path $destinationDirectory -Force | Out-Null
    }
    Copy-Item -LiteralPath $source -Destination $destination -Force
    $sourceHash = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
    $destinationHash = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash
    if ($sourceHash -ne $destinationHash) { throw "Staged file does not match its build output: $($artifact.Stage)" }
    Write-Host "    $($artifact.Stage)"
}
Write-Host 'Build completed successfully.' -ForegroundColor Green
