# npm run package:share
# Builds the Workbench and assembles ONE copy-ready folder for another Windows 10/11 x64 PC:
#   Dist_Portable_Package\ECE_Math_Workbench_Transfer\
#     ECE_Math_Workbench_Setup.exe     NSIS installer (per-user, no admin)
#     ECE_Math_Workbench_Portable.exe  zero-install single exe
#     Workspace_Seed\                  TOC + every TOC project's sandboxes (+ docs\SANDBOX_API.md)
#     Install_On_New_PC.bat            one-click install + workspace setup
#     README_INSTALL.txt               3-step instructions
#     SHA256SUMS.txt                   checksums of every file above
# No machine-specific paths: everything is relative to this script, or WORKBENCH_WORKSPACE.
# Nothing is downloaded beyond what npm/electron-builder already cache; nothing is uploaded.

$ErrorActionPreference = 'Stop'
trap { Write-Host "`nFAILED: $_" -ForegroundColor Red; exit 1 }
Set-StrictMode -Version 2

$AppRoot  = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$DistRoot = Join-Path $AppRoot 'Dist_Portable_Package'
$Out      = Join-Path $DistRoot 'ECE_Math_Workbench_Transfer'
$Release  = Join-Path $AppRoot 'release'
$TocRel   = '00_Project_Management\EE_Projects_TOC.json'

function Step([string]$m) { Write-Host "`n=== $m ===" -ForegroundColor Cyan }
function Run([string]$cmd) {
  Write-Host "> $cmd"
  & cmd.exe /d /c $cmd
  if ($LASTEXITCODE -ne 0) { throw "Failed ($LASTEXITCODE): $cmd" }
}
function Copy-Tree([string]$src, [string]$dst) {
  # robocopy: built into Windows and copes with paths past the 260-character limit
  & robocopy.exe $src $dst /E /R:1 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
  if ($LASTEXITCODE -ge 8) { throw "robocopy failed ($LASTEXITCODE): $src" }
  $global:LASTEXITCODE = 0
}
function Write-Text([string]$path, [string]$text) {
  # CRLF, UTF-8 without BOM (cmd.exe and Notepad both read it)
  [IO.File]::WriteAllText($path, ($text -replace "`r?`n", "`r`n"), (New-Object Text.UTF8Encoding($false)))
}

# Workspace the seed is taken from: WORKBENCH_WORKSPACE, else three levels above this app (Projects\<p>\14_...).
$Workspace = $env:WORKBENCH_WORKSPACE
if (-not $Workspace) { $Workspace = (Resolve-Path (Join-Path $AppRoot '..\..\..')).Path }
if (-not (Test-Path (Join-Path $Workspace $TocRel))) { throw "No $TocRel under $Workspace (set WORKBENCH_WORKSPACE)." }

Push-Location $AppRoot
try {
  Step 'Clean previous outputs'
  foreach ($d in @($Release, $DistRoot, (Join-Path $AppRoot '.next'))) {
    if (Test-Path $d) { & cmd.exe /d /c "rmdir /s /q `"$d`"" }
  }

  Step 'Lint, typecheck, build'
  Run 'npm run lint'
  Run 'npm run typecheck'
  Run 'npm run build'
  if (-not (Test-Path '.next\standalone\server.js')) { throw "Standalone server missing (output: 'standalone' in next.config.ts?)" }
  if (-not (Test-Path '.next\standalone\.next\static')) { throw 'Static assets were not copied next to server.js' }
  if (-not (Test-Path '.next\standalone\node_modules\chokidar')) { throw 'chokidar is missing from the standalone node_modules' }

  Step 'Package installer + portable exe (electron-builder --win --x64)'
  Run 'npx electron-builder --win --x64'
  $setup    = Join-Path $Release 'ECE-Math-Workbench-Setup.exe'
  $portable = Join-Path $Release 'ECE-Math-Workbench-Portable.exe'
  foreach ($f in @($setup, $portable)) { if (-not (Test-Path $f)) { throw "Missing build output: $f" } }

  Step 'Assemble transfer folder'
  New-Item -ItemType Directory -Force $Out | Out-Null
  Copy-Item $setup    (Join-Path $Out 'ECE_Math_Workbench_Setup.exe')
  Copy-Item $portable (Join-Path $Out 'ECE_Math_Workbench_Portable.exe')

  # Workspace_Seed: the TOC plus, for every project the TOC lists (never a scan of Projects\), its
  # 00_Project_Management and 09_Interactive_Sandboxes folders (explorers, vendor\ KaTeX + colours).
  $Seed = Join-Path $Out 'Workspace_Seed'
  New-Item -ItemType Directory -Force (Join-Path $Seed '00_Project_Management') | Out-Null
  Copy-Item (Join-Path $Workspace $TocRel) (Join-Path $Seed $TocRel)
  New-Item -ItemType Directory -Force (Join-Path $Seed 'docs') | Out-Null
  Copy-Item (Join-Path $AppRoot 'docs\SANDBOX_API.md') (Join-Path $Seed 'docs\SANDBOX_API.md')
  $toc = Get-Content -Raw -Encoding UTF8 (Join-Path $Workspace $TocRel) | ConvertFrom-Json
  $names = @($toc | ForEach-Object { $_.name } | Where-Object { $_ -match '^[A-Za-z0-9][A-Za-z0-9_-]{1,63}$' })
  foreach ($n in $names) {
    foreach ($sub in @('00_Project_Management', '09_Interactive_Sandboxes')) {
      $src = Join-Path $Workspace "Projects\$n\$sub"
      $dst = Join-Path $Seed "Projects\$n\$sub"
      if (Test-Path $src) { Copy-Tree $src $dst } else { New-Item -ItemType Directory -Force $dst | Out-Null }
    }
    Write-Host "  seeded $n"
  }

  Write-Text (Join-Path $Out 'Install_On_New_PC.bat') @'
@echo off
setlocal EnableExtensions
title ECE Math Workbench - install on this PC
cd /d "%~dp0"

rem --- 1. Windows 10/11, 64-bit ---
set "ARCH=%PROCESSOR_ARCHITECTURE%"
if defined PROCESSOR_ARCHITEW6432 set "ARCH=%PROCESSOR_ARCHITEW6432%"
if /i not "%ARCH%"=="AMD64" goto :not64
powershell -NoProfile -Command "if ([Environment]::OSVersion.Version.Major -lt 10) { exit 1 }"
if errorlevel 1 goto :oldwin
if not exist "ECE_Math_Workbench_Setup.exe" goto :missing
if not exist "Workspace_Seed\00_Project_Management\EE_Projects_TOC.json" goto :missing

rem --- 2. Workspace: keep a saved one, else Documents\Research_and_Publication_for_ECE (copied from Workspace_Seed if empty) ---
echo Setting up the workspace...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $toc='00_Project_Management\EE_Projects_TOC.json'; $cfgDir=Join-Path $env:APPDATA 'ECE & Math Workbench'; $cfg=Join-Path $cfgDir 'config.json'; $cur=$null; if (Test-Path $cfg) { try { $cur=(Get-Content -Raw $cfg | ConvertFrom-Json).workspacePath } catch {} }; if ($cur -and (Test-Path (Join-Path $cur $toc))) { Write-Host ('Workspace already set: ' + $cur); exit 0 }; $dst=Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Research_and_Publication_for_ECE'; if (-not (Test-Path (Join-Path $dst $toc))) { Write-Host ('Copying Workspace_Seed to ' + $dst); New-Item -ItemType Directory -Force $dst | Out-Null; & robocopy.exe '.\Workspace_Seed' $dst /E /R:1 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null; if ($LASTEXITCODE -ge 8) { throw 'Copying Workspace_Seed failed' } }; New-Item -ItemType Directory -Force $cfgDir | Out-Null; [IO.File]::WriteAllText($cfg, (@{ workspacePath = $dst } | ConvertTo-Json)); Write-Host ('Workspace: ' + $dst)"
if errorlevel 1 goto :wsfail

rem --- 3. Install (per user, no admin rights needed) and start ---
echo Installing ECE Math Workbench...
start "" /wait "ECE_Math_Workbench_Setup.exe" /S /currentuser
if errorlevel 1 goto :installfail
set "APPEXE=%LOCALAPPDATA%\Programs\ECE Math Workbench\ECE Math Workbench.exe"
if not exist "%APPEXE%" goto :installfail
echo Done. Starting ECE Math Workbench...
start "" "%APPEXE%"
exit /b 0

:not64
echo This package needs 64-bit Windows 10 or 11. This PC reports: %ARCH%
goto :fail
:oldwin
echo This package needs Windows 10 or 11.
goto :fail
:missing
echo Files are missing next to this .bat. Copy the whole ECE_Math_Workbench_Transfer folder, then check SHA256SUMS.txt.
goto :fail
:wsfail
echo Could not set up the workspace folder. You can still run ECE_Math_Workbench_Portable.exe.
goto :fail
:installfail
echo The installer did not finish. You can still run ECE_Math_Workbench_Portable.exe from this folder.
goto :fail
:fail
pause
exit /b 1
'@

  Write-Text (Join-Path $Out 'README_INSTALL.txt') @'
ECE & Math Workbench - install on another PC
============================================

Needs: Windows 10 or 11, 64-bit. Nothing else (no Node.js, no Git, no internet).

1. Copy this whole folder (ECE_Math_Workbench_Transfer) to the other PC - USB, OneDrive or ZIP.
   Keep every file together.
2. Double-click Install_On_New_PC.bat.
   It installs the app for your user account (no admin rights), puts the workspace in
   Documents\Research_and_Publication_for_ECE (copied from Workspace_Seed if that folder is empty)
   and starts the app.
3. Next time, start "ECE Math Workbench" from the Start menu or the desktop shortcut.

No install wanted? Double-click ECE_Math_Workbench_Portable.exe instead. It starts straight from this
folder (it unpacks itself to a temporary folder first, so give it a few seconds) and offers
"Use Bundled Workspace" (Workspace_Seed) or lets you pick your own Research_and_Publication_for_ECE folder.

Changing the workspace later: delete %APPDATA%\ECE & Math Workbench\config.json and start the app again.

Check the copy is intact (PowerShell, inside this folder):
  Get-Content SHA256SUMS.txt | ForEach-Object { $h,$p = $_ -split '  ',2; if ((Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash -ne $h) { "BAD  $p" } }
No output means every file matches.
'@

  Step 'Checksums'
  $summary = & node (Join-Path $AppRoot 'scripts\package-sums.mjs') $Out
  if ($LASTEXITCODE -ne 0) { throw 'Checksum step failed' }
  Step 'Ready to copy'
  Write-Host $Out -ForegroundColor Green
  Write-Host $summary -ForegroundColor Green
  try { Set-Clipboard -Value $Out; Write-Host '(folder path copied to the clipboard)' } catch { }
}
finally {
  Pop-Location
}
