# migrate_to_ece_research.ps1
# Safely copies all engineering files from an old project folder into Research_and_Publication_for_ECE
# Routes unwanted/temporary files into 99_Archive/Dummy_and_Unwanted without losing any details

$ErrorActionPreference = "Stop"

Write-Host "=== ECE Research Workspace Safe Migration Tool ===" -ForegroundColor Cyan
$SourceDir = (Read-Host "Paste the full path of your OLD project folder").Trim('"')
$TargetRoot = (Read-Host "Paste path of Research_and_Publication_for_ECE [Press Enter for current folder]").Trim('"')
if ([string]::IsNullOrWhiteSpace($TargetRoot)) { $TargetRoot = (Get-Location).Path }

if (-not (Test-Path $SourceDir)) {
    Write-Error "Source folder not found: $SourceDir"
    exit 1
}

# Create Dummy / Unwanted folder inside 99_Archive
$DummyDir = Join-Path $TargetRoot "99_Archive\Dummy_and_Unwanted"
New-Item -ItemType Directory -Force -Path $DummyDir | Out-Null

# Unwanted extensions & folder patterns to isolate into Dummy_and_Unwanted
$UnwantedExts = @(".tmp", ".bak", ".old", ".log", ".cache", ".ds_store", ".db", ".ini", ".lnk", ".crdownload", ".part")
$UnwantedFolders = @("__pycache__", "node_modules", ".git", ".vs", ".idea", "temp", "tmp", "backup", "old_backup")

function Get-DestinationSubfolder($file) {
    $ext = $file.Extension.ToLower()
    $name = $file.Name.ToLower()
    $full = $file.FullName.ToLower()

    # 1. Check if file is inside an unwanted folder or has an unwanted extension
    foreach ($badDir in $UnwantedFolders) {
        if ($full -match "\\$([regex]::Escape($badDir))\\") {
            return "99_Archive\Dummy_and_Unwanted"
        }
    }
    if ($UnwantedExts -contains $ext -or $name -match "^~\$" -or $name -match "copy|dummy|test_old|untitled") {
        return "99_Archive\Dummy_and_Unwanted"
    }

    # 2. 00_Project_Management (TOCs, schedules, project lists)
    if ($name -match "toc|project_list|roadmap|schedule|index") {
        return "00_Project_Management"
    }

    # 3. 01_Datasheets_and_References (PDFs, standards, datasheets)
    if ($ext -eq ".pdf") {
        if ($name -match "ieee|ipc|standard|app_note|an\d+|guide") {
            return "01_Datasheets_and_References\App_Notes_and_Standards"
        } elseif ($name -match "mosfet|igbt|sic|gan|inductor|transformer|cap|res|shunt") {
            return "01_Datasheets_and_References\Passives_and_Magnetics"
        } else {
            return "01_Datasheets_and_References\ICs_and_Controllers"
        }
    }

    # 4. 02_Simulations_and_Calculations (MATLAB, Simulink, SPICE, Math)
    if ($ext -in @(".slx", ".mdl")) { return "02_Simulations_and_Calculations\MATLAB_Simulink\Models" }
    if ($ext -in @(".m", ".mat"))   { return "02_Simulations_and_Calculations\MATLAB_Simulink\Scripts_and_Init" }
    if ($ext -in @(".opj", ".dsn", ".asc", ".cir", ".lib", ".sp")) { return "02_Simulations_and_Calculations\SPICE_Circuit_Sim" }
    if ($ext -in @(".xlsx", ".xls", ".xmcd", ".mcdx")) {
        if ($name -match "bom") { return "04_Manufacturing_Outputs\RevA\Assembly_and_BOM" }
        return "02_Simulations_and_Calculations\Design_Calculations"
    }

    # 5. 03_Hardware_Design_ECAD (KiCad, Altium, STEP)
    if ($ext -in @(".kicad_sch", ".schdoc")) { return "03_Hardware_Design_ECAD\Schematics" }
    if ($ext -in @(".kicad_pcb", ".pcbdoc", ".kicad_pro")) { return "03_Hardware_Design_ECAD\PCB_Layout" }
    if ($ext -in @(".kicad_sym", ".kicad_mod", ".step", ".stp")) { return "03_Hardware_Design_ECAD\Libraries" }

    # 6. 04_Manufacturing_Outputs (Gerbers, BOMs)
    if ($ext -in @(".gbr", ".drl", ".gbl", ".gtl", ".gbs", ".gts", ".gbo", ".gto")) {
        return "04_Manufacturing_Outputs\RevA\Gerbers_and_Drill"
    }

    # 7. 05_Firmware_and_Embedded (C, C++, Header, Hex/Bin)
    if ($ext -in @(".c", ".cpp", ".h", ".hpp", ".ino")) { return "05_Firmware_and_Embedded\Source_Code" }
    if ($ext -in @(".hex", ".bin", ".elf")) { return "05_Firmware_and_Embedded\Binaries" }

    # 8. 06_Lab_Testing_and_Verification (Scope CSVs, thermal images)
    if ($ext -eq ".csv") {
        if ($name -match "bom") { return "04_Manufacturing_Outputs\RevA\Assembly_and_BOM" }
        return "06_Lab_Testing_and_Verification\Scope_and_Logic_Captures"
    }
    if ($ext -in @(".png", ".jpg", ".jpeg", ".bmp")) {
        return "06_Lab_Testing_and_Verification\Thermal_and_EMI"
    }

    # 9. 07_Study_and_Important_Notes (Markdown, LaTeX, Word docs)
    if ($ext -in @(".md", ".tex", ".bib", ".docx", ".txt")) {
        return "07_Study_and_Important_Notes"
    }

    # 10. 08_Interactive_Sandboxes (HTML/SVG interactive labs)
    if ($ext -in @(".html", ".htm", ".svg")) {
        return "08_Interactive_Sandboxes\Interactive_EE_Sandboxes"
    }

    # 11. 09_AI_Agents_and_Automation (Python scripts, JSON configs)
    if ($ext -in @(".py", ".ipynb", ".json", ".yaml", ".yml")) {
        return "09_AI_Agents_and_Automation\01_Python_Backend_FastAPI"
    }

    # 12. Archives or unrecognized files -> Dummy_and_Unwanted so nothing is lost
    return "99_Archive\Dummy_and_Unwanted"
}

$allFiles = Get-ChildItem -Path $SourceDir -Recurse -File
Write-Host "`nFound $($allFiles.Count) total files in '$SourceDir'." -ForegroundColor Yellow

$confirm = Read-Host "Proceed with safe copy and audit log generation? (y/n)"
if ($confirm.ToLower() -ne "y") {
    Write-Host "Migration canceled. No files were modified." -ForegroundColor Red
    exit 0
}

$auditLog = @()
$copiedCount = 0
$dummyCount = 0

foreach ($file in $allFiles) {
    $relDestDir = Get-DestinationSubfolder $file
    $destDirFull = Join-Path $TargetRoot $relDestDir
    New-Item -ItemType Directory -Force -Path $destDirFull | Out-Null

    # Clean filename (replace spaces with underscores) while keeping original untouched
    $cleanName = $file.Name -replace "\s+", "_"
    $destFileFull = Join-Path $destDirFull $cleanName

    # Prevent overwriting if two source subfolders had identically named files
    if (Test-Path $destFileFull) {
        $base = [System.IO.Path]::GetFileNameWithoutExtension($cleanName)
        $ext = [System.IO.Path]::GetExtension($cleanName)
        $stamp = $file.LastWriteTime.ToString("yyyyMMdd_HHmmss")
        $destFileFull = Join-Path $destDirFull "${base}_${stamp}${ext}"
    }

    Copy-Item -Path $file.FullName -Destination $destFileFull -Force

    $category = if ($relDestDir -like "*Dummy_and_Unwanted*") { $dummyCount++; "Dummy / Unwanted" } else { $copiedCount++; "Migrated Active" }

    $auditLog += [PSCustomObject]@{
        Status          = $category
        Original_Name   = $file.Name
        Cleaned_Name    = [System.IO.Path]::GetFileName($destFileFull)
        Destination_Dir = $relDestDir
        Original_Path   = $file.FullName
        Size_KB         = [math]::Round($file.Length / 1KB, 2)
    }
}

# Export complete audit log to 00_Project_Management
$logDir = Join-Path $TargetRoot "00_Project_Management"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$logPath = Join-Path $logDir "Migration_Audit_Log.csv"
$auditLog | Export-Csv -Path $logPath -NoTypeInformation -Encoding UTF8

Write-Host "`n=== Migration Complete ===" -ForegroundColor Green
Write-Host "Active Engineering Files Copied : $copiedCount" -ForegroundColor Cyan
Write-Host "Unwanted / Dummy Files Isolated : $dummyCount -> 99_Archive\Dummy_and_Unwanted\" -ForegroundColor Yellow
Write-Host "Complete Audit Manifest Saved   : $logPath" -ForegroundColor White
