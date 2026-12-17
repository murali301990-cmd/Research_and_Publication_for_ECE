# Claude Code Project Prompt — Self-Contained Portable Distribution Folder for Another PC (`.exe` + All Dependencies)

```text
Create a single, self-contained, copy-ready distribution folder (`Dist_Portable_Package/`) for the **ECE & Math Workbench (`13_DropX_Tracking_Dashboard`)** so the entire folder can be copied to any fresh Windows 10/11 PC and installed/run with **zero missing files, zero external prerequisites (no Node.js/Git required), and zero path errors**.

1. Eliminate All Machine-Specific Path Assumptions:
   - Audit the entire codebase (`electron/`, `app/api/`, `lib/`, `next.config.*`) and remove any hardcoded `C:\Users\mural\...` or dev-machine paths.
   - On first launch on a new PC, resolve the workspace path in this order:
     1. Saved `workspacePath` in Electron `app.getPath('userData')/config.json`.
     2. Bundled `Workspace_Data/` folder next to the `.exe` / inside `resources/` (if present).
     3. Interactive Electron **"Select Research_and_Publication_for_ECE Workspace Folder"** dialog (plus a "Use Bundled Demo Workspace" button).
   - Guard `git` commands (`git status`, `git log`) with a `try/catch` + `where git` check so if `git` is not installed on the target PC, the dashboard still launches cleanly and shows `"Git not installed on this PC"`.

2. Bundle Everything Properly for Offline / Fresh-PC Execution:
   - Ensure `next.config.ts` uses `output: "standalone"` and that Electron's `electron-builder` config (`extraResources` / `asarUnpack`) includes:
     - `.next/standalone` (including its `node_modules`), `.next/static`, `public/`, and `chokidar` native watchers.
     - All `08_Interactive_Sandboxes/` and `09_Interactive_Sandboxes/` `.html` explorers + `00_Project_Management/EE_Projects_TOC.json` + `docs/SANDBOX_API.md` as a `Workspace_Seed/` bundle.
   - Verify `asar` / `extraResources` path resolution in production so `Live Sandbox Runner`, `wb.report` telemetry, thumbnails, and `Open in Desktop App` / `Folder` buttons work 100% offline.

3. Build & Assemble the Single Copy-Ready Folder (`scripts/build_portable_package.ps1` + `npm run package:share`):
   - Clean previous `release/` and `Dist_Portable_Package/` outputs.
   - Run `npm run lint`, `npm run typecheck`, `npm run build`, and `npx electron-builder --win --x64`.
   - Assemble **one clean folder** at `Dist_Portable_Package/ECE_Math_Workbench_Transfer/` containing:
     - `ECE_Math_Workbench_Setup.exe` (NSIS installer)
     - `ECE_Math_Workbench_Portable.exe` (zero-install standalone `.exe`)
     - `Workspace_Seed/` (complete TOC + all interactive sandboxes & assets)
     - `Install_On_New_PC.bat` (one-click launcher/installer that checks Windows x64, runs `ECE_Math_Workbench_Setup.exe`, and sets up `Workspace_Seed` if no workspace exists)
     - `README_INSTALL.txt` (simple 3-step instructions)
     - `SHA256SUMS.txt` (file checksums to verify intact copy)
   - At the end of the build, print the **exact full folder path** (`Dist_Portable_Package/ECE_Math_Workbench_Transfer/`) and total size so it can be copied directly via USB/OneDrive/ZIP to another PC.

4. Verification:
   - Test launching `ECE_Math_Workbench_Portable.exe` from a separate temp directory (outside the repo) to confirm zero missing DLLs, modules, or workspace files.
```
