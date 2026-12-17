# ECE & Math Workbench

A clean, offline-first dashboard for the `Research_and_Publication_for_ECE` workspace. Pick a project, then work in
six views that only ever show **that project's** files.

```
1. SELECT PROJECT            2. VIEWS
  Analog_Electronic_…  ✓       Workbench               01 + 02
  Mathematic_World             Project & TOC           00 (TOC entry)
  [+ New]  [Active|Completed]  Simulations & Hardware  03 (or 02 scripts)
                               Quick Idea Capture      08
                               Live Sandbox Runner     09
                               Settings                10, 13, 99 (toggle)
```

## Run
```powershell
npm install
npm run dev
```
Open http://127.0.0.1:3020. The app finds the workspace by walking up to
`00_Project_Management/EE_Projects_TOC.json`, or use `WORKBENCH_WORKSPACE`.

Production: `npm run build` then `npm run start` (also port 3020).

## Live Sandbox Runner
- Lists `.html`, `.js` and `.svg` files in `Projects/<p>/09_Interactive_Sandboxes/` (not `vendor/`).
- Saving a sandbox (or a `.js`/`.css`/`.svg` next to it) reloads the stage automatically (chokidar → SSE).
- Stage (~72 %): selector, watcher badge, Pause/Resume (freezes `requestAnimationFrame`, `performance.now`,
  `setInterval`), Reset, Fullscreen.
- Math panel (~28 %): KaTeX equations, live parameters and step-by-step lines a sandbox sends with
  `wb.report(...)` — see [docs/SANDBOX_API.md](docs/SANDBOX_API.md). Without telemetry it shows the `$$…$$`
  equations found in the sandbox source.
- Offline only: sandboxes that load from a CDN show "Blocked (offline mode)" in the panel.

## Desktop app (Windows)
```powershell
npm run build:exe          # release/ECE-Math-Workbench-Setup.exe (per-user install, Start Menu + Desktop shortcut)
npm run desktop            # run the shell against the local build without installing
```
The installed app starts the bundled server on a random 127.0.0.1 port. It finds the workspace from
`WORKBENCH_WORKSPACE`, then `%APPDATA%\ece-math-workbench\settings.json`, then the path recorded at build time
(`src/electron/workspace.json`), and otherwise asks for the folder once. Electron 33.4.11 / electron-builder 25.1.8
are dev dependencies; packaging uses the local Electron and NSIS caches.

## Docs
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — modules, isolation, data flow
- [docs/FOLDER_VIEW_MAP.md](docs/FOLDER_VIEW_MAP.md) — folder-to-view table
- [docs/SANDBOX_API.md](docs/SANDBOX_API.md) — postMessage telemetry contract
