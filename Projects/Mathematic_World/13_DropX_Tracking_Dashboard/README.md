# Workspace Dashboard (dropx-admin edition)

Auto-updating project, research, publication and change-tracking dashboard for the whole
`Research_and_Publication_for_ECE` workspace. Built on the **dropx-admin** template
(Next.js 16 · React 19 · TypeScript · Tailwind CSS v4 · Redux Toolkit · Recharts · Lucide · next-themes · sonner).
Runs fully offline: no web fonts, no telemetry, no external calls.

## Commands

| Command | What it does |
| --- | --- |
| `npm install` | Install dependencies |
| `npm run dev` | Dev server → http://localhost:3000/dashboard (watcher starts on first request) |
| `npm run lint` / `npm run typecheck` / `npm run build` | ESLint, `tsc --noEmit`, production build (`output: "standalone"`) |
| `npm run check` | All three in a row |
| `npm run build:exe` | Next standalone build + Electron + electron-builder → `release/Dashboard-Setup.exe` and `release/Dashboard-Portable.exe` |
| `npm run reinstall:exe` | `scripts/reinstall_dashboard.ps1`: stops a running `Dashboard.exe`, deletes `.next/` and `release/`, `npm ci`, `build:exe`, then opens the installer. Flags after `--`: `-Silent` (installs with `/S`), `-NoLaunch` (build only). Never touches workspace files or `%APPDATA%\Dashboard`. |

## Views

| Route | Contents |
| --- | --- |
| `/dashboard` | KPIs (active modules 00–09, papers/notes/sims, sandboxes & prompts, recent changes, LIVE watcher), activity timeline per domain, health & rule-compliance card, 99_Archive toggle |
| `/dashboard/project-toc` | `00_Project_Management/EE_Projects_TOC.json` chapters with progress, `*_TOC*.md` rendered preview |
| `/dashboard/engineering` | 01 datasheets (searchable, by sub-folder), 02 models/scripts + unpaired `.slx` list, 03 KiCad projects, 04 **LOCKED** `Rev*/` releases, 05 firmware, 06 scope CSV waveform preview + thermal captures |
| `/dashboard/sandboxes` | 07 study notes / LaTeX / manuscripts (Markdown preview) and 08 `Math_Animation_Examples` topic cards: image lightbox, `Claude_Code_Prompts_*.md` viewer with Copy Prompt, sandbox status |
| `/dashboard/ai-agents` | `AI_Agents_and_Automation` files grouped as FastAPI / RAG / LangGraph / MCP / Evals |
| `/dashboard/changes` | Live feed (added / edited / deleted + `git log -n 50`), filter pills, inline preview & diff, **Workspace Rule Linter** |
| `/dashboard/ideas` | Appends to `00_Project_Management/IDEAS_LOG.md` (created on first use) |

Domains are matched by folder **name**, so `06_Digital_Oscilloscope_CRO` / `07_Lab_Testing_and_Verification`,
`08_Study_and_Important_Notes`, `09_Interactive_Sandboxes`, `10_AI_Agents_and_Automation` inside `Projects/*`
map onto the canonical 06 / 07 / 08 / 09 domains.

## Backend (Route Handlers, `lib/server/`)

- **Watcher**: one chokidar instance (kept on `globalThis`) over the whole workspace root; ignores `node_modules`, `.next`, `.git`, `__pycache__`, `.venv`, `dist`, `release`, and `99_Archive` unless toggled. Events update the cached index incrementally.
- `GET /api/watch` – SSE: `hello`, `file_added`, `file_modified`, `file_removed`, `git_update` (git is polled every 5 s when the root is a repo).
- `GET /api/workspace` – index (domains, topics, prompts, ideas, activity, lint, git status/log). Sub-routes: `asset` (jpg/png/gif/webp only), `file` (text preview, 120 KB), `csv` (read-only waveform), `diff`, `toc`, `engineering`, `agents`, `settings` (archive toggle, in-memory).
- `POST /api/ideas` – the only write; fixed target file.
- Paths are resolved against the root with realpath checks: no `..`, absolute paths, symlink escapes or ignored folders. `04_Manufacturing_Outputs` and lab raw files are only ever read.
- The workspace root is not a git repository today, so git panels show “not a repository” and diffs are disabled.

Overrides: `DASHBOARD_WORKSPACE` (root), `DASHBOARD_IDEAS_LOG`, `DASHBOARD_INCLUDE_ARCHIVE=1`.

## Rule Linter

Flags file names containing spaces, `.slx` models with no `<name>.m`, `<name>_init.m` or `init_<name>.m`
in the same, parent or `scripts/` folder, and any file under `*Manufacturing_Outputs/Rev*/` modified in the last
24 h (scan) or live. Up to 150 findings per rule are listed.

## Desktop app

`electron/main.cjs` starts `.next/standalone/server.js` with Electron's Node on a free `127.0.0.1` port,
shows it in a window and keeps watching from the tray (Open / Select Workspace Folder… / Quit).
The chosen folder is saved in `%APPDATA%\Dashboard\config.json`. Installers are unsigned.

Template licence: see `LICENSE` (dropx-admin by DataDropX).
