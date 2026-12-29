# ECE & Math Workbench

A clean, offline-first dashboard for the `Research_and_Publication_for_ECE` workspace. Pick a project and its sandboxes
open in the Live Sandbox Runner, which only ever shows **that project's** files.

```
1. SELECT PROJECT            2. VIEWS
  Analog_Electronic_…  ✓       Live Sandbox Runner     09
  Mathematic_World             Study Guides            08
  [+ New]  [Active|Completed]
```

**Study Guides** (`/ideas`) lists the finished PDF and HTML guides, books and flash cards in `08_`; *Open* starts a file in its
Windows app. New ideas can be written down there too.

Four more views are hidden from the sidebar and open by address only: `/workbench` (01 + 02), `/toc` (00, TOC entry:
status and progress ticks), `/simulations` (03, or 02 scripts) and `/settings` (10, 13, 99). To list one
again, add its id to `SIDEBAR_VIEW_IDS` in `src/lib/views.ts`.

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
- One 40 px bar holds everything: project, `◀ Prev` / `Next ▶`, the sandbox finder, ★ favorite and reviewed marks,
  watcher dot, colour palette, zoom, Pause/Resume (freezes `requestAnimationFrame`, `performance.now`, `setInterval`),
  Reset, Fullscreen. `«` / `»` collapses the sidebar to a 48 px rail.
- Finder: `Ctrl+K` or `/` from anywhere (also while the sandbox has the focus). Search by serial (`077`), source chapter
  (`#79`), circuit or topology (`snubber`, `type 3 comp`); small typos are fine. Filter by topic, category, favorites or
  reviewed; Prev/Next then stay inside that filter.
- Math panel (left, 260–520 px): drag the divider to resize, double-click it to reset. It shows KaTeX equations, live
  parameters and step-by-step lines a sandbox sends with `wb.report(...)` — see [docs/SANDBOX_API.md](docs/SANDBOX_API.md). Without telemetry it shows the `$$…$$`
  equations found in the sandbox source.
- Offline only: sandboxes that load from a CDN show "Blocked (offline mode)" in the panel.

## Desktop app (Windows)
```powershell
npm run build:exe          # release/ECE-Math-Workbench-Setup.exe (per-user install, Start Menu + Desktop shortcut)
npm run desktop            # run the shell against the local build without installing
```
The installed app starts the bundled server on `127.0.0.1:43020`, always the same port so that favorites, reviewed marks and
layout are kept between starts (if another program uses it: a free port, without the saved settings). It finds the workspace from
`WORKBENCH_WORKSPACE`, then `%APPDATA%\ece-math-workbench\settings.json`, then the path recorded at build time
(`src/electron/workspace.json`), and otherwise asks for the folder once. Electron 33.4.11 / electron-builder 25.1.8
are dev dependencies; packaging uses the local Electron and NSIS caches.

## Docs
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — modules, isolation, data flow
- [docs/FOLDER_VIEW_MAP.md](docs/FOLDER_VIEW_MAP.md) — folder-to-view table
- [docs/SANDBOX_API.md](docs/SANDBOX_API.md) — postMessage telemetry contract
