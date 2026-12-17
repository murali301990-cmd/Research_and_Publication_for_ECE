<#
 Clean rebuild + reinstall of the Dashboard desktop app.
   npm run reinstall:exe                 # build, then open Dashboard-Setup.exe
   npm run reinstall:exe -- -Silent      # build, then reinstall silently (/S)
   npm run reinstall:exe -- -NoLaunch    # build only
 Never touches workspace files or %APPDATA%\Dashboard (userData / config.json).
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

# 1. Stop a running Dashboard (installed/portable) or this project's dev Electron, gracefully first.
Step 'Stopping running Dashboard processes'
$mine = [regex]::Escape($root)
$procs = Get-Process -ErrorAction SilentlyContinue | Where-Object {
  $_.ProcessName -eq 'Dashboard' -or
  ($_.ProcessName -eq 'electron' -and $_.Path -and $_.Path -match $mine)
}
if ($procs) {
  $procs | ForEach-Object { if ($_.MainWindowHandle -ne 0) { [void]$_.CloseMainWindow() } }
  Start-Sleep -Seconds 2
  # the window hides to the tray on close, so finish the job explicitly
  Get-Process -Id ($procs.Id) -ErrorAction SilentlyContinue | Stop-Process -Force
  Start-Sleep -Milliseconds 500
}

# 2. Clean build artifacts only.
Step 'Cleaning build artifacts'
foreach ($p in 'dist', 'dist-electron', 'release', 'node_modules\.vite') {
  $full = Join-Path $root $p
  if (Test-Path $full) { Remove-Item -Recurse -Force $full }
}

# 3. Dependencies.
Step 'Installing dependencies'
if (Test-Path (Join-Path $root 'package-lock.json')) { Run 'npm' @('ci') } else { Run 'npm' @('install') }

# 4. Build app + installers.
Step 'Building app'
Run 'npm' @('run', 'build')
Step 'Packaging Windows installers (NSIS + portable)'
Run 'npx' @('electron-builder', '--win', '--x64')

$setup = Join-Path $root 'release\Dashboard-Setup.exe'
$portable = Join-Path $root 'release\Dashboard-Portable.exe'
if (-not (Test-Path $setup) -or -not (Test-Path $portable)) { throw 'Expected installers were not produced in release/' }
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
