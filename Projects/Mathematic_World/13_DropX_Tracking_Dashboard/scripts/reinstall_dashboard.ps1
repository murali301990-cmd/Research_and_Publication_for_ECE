<#
 Clean rebuild + reinstall of the Dashboard desktop app.
   npm run reinstall:exe                 # build, then open Dashboard-Setup.exe
   npm run reinstall:exe -- -Silent      # build, then reinstall silently (/S)
   npm run reinstall:exe -- -NoLaunch    # build only
 Never touches workspace files or %APPDATA%\Dashboard (saved workspace path).
#>
param([switch]$Silent, [switch]$NoLaunch)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

function Step($m) { Write-Host "==> $m" -ForegroundColor Cyan }
function Run($exe, $argList) {
  & $exe @argList
  if ($LASTEXITCODE -ne 0) { throw "$exe $($argList -join ' ') failed with exit code $LASTEXITCODE" }
}

# 1. Stop a running installed Dashboard (it hides to the tray on close, so end it explicitly).
Step 'Stopping running Dashboard processes'
Get-Process -Name 'Dashboard' -ErrorAction SilentlyContinue | ForEach-Object {
  if ($_.MainWindowHandle -ne 0) { [void]$_.CloseMainWindow() }
}
Start-Sleep -Seconds 1
Get-Process -Name 'Dashboard' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

# 2. Clean build artifacts only.
Step 'Cleaning build artifacts'
foreach ($p in '.next', 'release') {
  $full = Join-Path $root $p
  if (Test-Path $full) {
    # Windows PowerShell 5.1 fails on paths past 260 chars (deep .next segments under OneDrive);
    # rd with the \\?\ prefix handles them.
    try { Remove-Item -Recurse -Force $full -ErrorAction Stop }
    catch { cmd /c rd /s /q "\\?\$full" }
    if (Test-Path $full) { throw "Could not remove $full" }
  }
}

# 3. Dependencies.
Step 'Installing dependencies'
if (Test-Path (Join-Path $root 'package-lock.json')) { Run 'npm' @('ci') } else { Run 'npm' @('install') }

# 4. Build Next standalone + Electron installer.
Step 'Building app and packaging the Windows installer'
Run 'npm' @('run', 'build:exe')

$setup = Join-Path $root 'release\Dashboard-Setup.exe'
$portable = Join-Path $root 'release\Dashboard-Portable.exe'
if (-not (Test-Path $setup) -or -not (Test-Path $portable)) { throw 'Expected release\Dashboard-Setup.exe and Dashboard-Portable.exe were not produced' }
Write-Host "Built: $setup" -ForegroundColor Green
Write-Host "Built: $portable" -ForegroundColor Green

# 5. Install.
if ($NoLaunch) { Step 'Skipping install (-NoLaunch)'; exit 0 }
if ($Silent) {
  Step 'Reinstalling silently'
  $p = Start-Process -FilePath $setup -ArgumentList '/S' -Wait -PassThru
  if ($p.ExitCode -ne 0) { throw "Silent install failed with exit code $($p.ExitCode)" }
  Write-Host 'Dashboard reinstalled.' -ForegroundColor Green
} else {
  Step 'Launching installer'
  Start-Process -FilePath $setup
}
