# Mathematic World · Tracking Dashboard

A lean, real-time dashboard that shows every new or changed idea, math-animation example, prompt, image, file and git commit in the workspace — no manual refresh. Runs as a web app (dev) or a Windows desktop `.exe` (Electron).

**Stack:** React 19 · TypeScript · Vite · Tailwind CSS · Lucide · Express + chokidar + `ws` · Electron + electron-builder · Vitest. Fully offline, no auth, no telemetry.

## Commands

| Command | What it does |
| --- | --- |
| `npm install` | Install dependencies |
| `npm run dev` | Backend watcher (`:4177`) + Vite UI (`http://127.0.0.1:5174`) in one command |
| `npm test` | Vitest: file indexer, markdown prompt parser, ideas log, git parsers |
| `npm run build` | Typecheck + Vite build (`dist/`) + Electron/server bundle (`dist-electron/`) |
| `npm start` | Production server only: serves `dist/` + API on `:4177` |
| `npm run start:exe` | Build, then run the app in Electron (no installer) |
| `npm run build:exe` | Build + `electron-builder --win --x64` → `release/Dashboard-Setup.exe` and `release/Dashboard-Portable.exe` |
| `npm run reinstall:exe` | One-command clean reinstall (see below) |

### `npm run reinstall:exe`
`scripts/reinstall_dashboard.ps1` stops a running `Dashboard.exe`, deletes `dist/`, `dist-electron/`, `release/`, `node_modules/.vite`, runs `npm ci`, builds, packages both installers, then opens `Dashboard-Setup.exe`.
Flags (after `--`): `-Silent` reinstalls with `/S`, `-NoLaunch` builds only.
It never touches your workspace files or `%APPDATA%\Dashboard` (saved workspace path).

## Desktop app
- Tray icon: **Open Dashboard**, **Select Workspace Folder…**, **Quit**. Closing the window hides it to the tray so watching continues.
- First launch asks for the workspace folder; it is stored in `%APPDATA%\Dashboard\config.json`. `DASHBOARD_WORKSPACE` overrides it.
- The window loads from an in-process server on an ephemeral `127.0.0.1` port (HTTP + WebSocket), so images, prompt previews and `git` calls behave identically to dev. `git` must be on `PATH`; without it (or without a repo) git panels degrade gracefully.
- Installers are unsigned, so Windows SmartScreen may warn.

## What is watched
`08_Interactive_Sandboxes`, `07_Study_and_Important_Notes`, `00_Project_Management`, and under `Projects/Mathematic_World/`: `00_Project_Management`, `08_Study_and_Important_Notes`, `09_Interactive_Sandboxes`, `11_React_Sandboxes` (those that exist; if none do, the whole selected folder). Ignored: `node_modules`, `.git`, `__pycache__`, `dist`, `.vite`.
Override in dev with `WORKSPACE_ROOT`, `WATCH_DIRS` (comma list), `IDEAS_LOG`, `PORT`.

## Tabs
1. **Math Examples & Ideas** — topic folders (e.g. `01_02_Equalities_Inequalities_AbsValue/`) with thumbnails, `Claude_Code_Prompts_*.md` count, last-modified, sandbox status (matched by lesson number), **Copy Prompt** and **Open Preview**.
2. **Live Activity & Changes** — created / updated / deleted files and git commits (`git status`, `git log -n 30`), filter pills, diff / preview drawer.
3. **Quick Idea Capture** — appends to `08_Interactive_Sandboxes/IDEAS_LOG.md` (created on first use); the watcher picks it up immediately.

## Layout
`server/` indexer, prompt parser, git, watcher, Express+WS app · `electron/main.ts` · `src/` UI · `shared/types.ts` · `tests/` · `scripts/` · `build/icon.png`.

Security notes: servers bind to `127.0.0.1` only; file serving is limited to watched folders and a file-type allow-list; sandbox HTML previews open in the default browser, not inside the app window.
