# ECE & Math Workbench — project rules

Offline-first, **project-isolated** dashboard for the `Research_and_Publication_for_ECE` workspace.
It replaces the old 14-folder / 9-view dashboard (`13_DropX_Tracking_Dashboard` is left as-is).

## Tech stack
- Next.js 16 (App Router, Turbopack, `src/proxy.ts`), React 19, TypeScript (strict)
- Tailwind CSS v4 (`@tailwindcss/postcss`), lucide-react icons
- chokidar v4 (file watcher) → Server-Sent Events (`/api/events`)
- KaTeX (npm, bundled — no CDN)
- Electron 33 desktop shell in `src/electron/main.cjs`, packaged with electron-builder (`electron-builder.yml`)

## Isolation invariant (never break this)
1. The project list comes **only** from `00_Project_Management/EE_Projects_TOC.json` (never a scan of `Projects/`).
   Folders not in the TOC (e.g. `48V_16S_BMS_PowerStage`, `AI_for_EE_Design_Curriculum`) are never listed or served.
2. Every project-scoped route requires `?project=` (or a `project` body field / path segment) and calls
   `requireProject()` → 400 if missing/invalid, 404 if not in the TOC.
3. File paths are resolved by `resolveInProject()` (`src/lib/server/files.ts`): no `..`, `.`, empty segments,
   `\`, NUL or absolute paths; the first segment must be a view folder; `realpath` must stay inside
   `Projects/<project>/`.
4. The watcher (`src/lib/server/watcher.ts`) watches only the active project's view folders, one watcher per
   project, and SSE streams carry only that project's paths.
5. The UI fetches with the active project only and discards responses that belong to another URL (`useJson`).
6. Writes (`POST`) need header `x-workbench: 1` and a same-host `Origin`.
7. Sandboxes run on `http://sandbox.localhost:<port>` (separate origin); `src/proxy.ts` 404s everything there except
   `/api/sandbox/`. Sandbox CSP is offline-only (`'self'`, `data:`, `blob:`).

## Folder → view routing (source of truth: `src/lib/views.ts`)
| View | Route | Folders in `Projects/<p>/` |
|---|---|---|
| Workbench | `/workbench` | `01_Datasheets_and_References`, `02_Simulations_and_Calculations` |
| Project & TOC | `/toc` | `00_Project_Management` (TOC entry of the project) |
| Simulations & Hardware | `/simulations` | `03_Hardware_Design_ECAD`; if empty/missing → simulation/math scripts from `02_` |
| Study Guides | `/ideas` | `08_Study_and_Important_Notes/PDF` + `/HTML` (flat) — final study material only. Hidden, never shown: `08_/_Tool_Reference/` (build scripts, figures, sources) and `08_/_Archive/` (everything else, incl. new ideas → `_Archive/Quick_Ideas.md`) |
| Live Sandbox Runner | `/sandbox` | `09_Interactive_Sandboxes` (`.html/.js/.svg`, `vendor/` excluded) |
| Settings | `/settings` | `10_AI_Agents_and_Automation`, `13_DropX_Tracking_Dashboard`, `99_Archive` (toggle) |

Sidebar: only `SIDEBAR_VIEW_IDS` (`src/lib/views.ts`, now Live Sandbox Runner and Study Guides) is listed under "2. Views".
`DEFAULT_VIEW` (`sandbox`) opens on first load and after picking a project. The other views are hidden from the
sidebar but still open by URL (status toggle and TOC ticks live only on `/toc`). Do not remove them from `VIEWS`:
the watcher and the path guard build `VIEW_FOLDERS` from it.

Runner UI: one 40 px bar (`sandbox-runner.tsx`) replaces the page header on `/sandbox`. Keep telemetry out of React state
(`telemetry-store.ts` writes numbers in place) and keep the unload-before-load order in `SandboxFrame`. Details:
`docs/ARCHITECTURE.md` → "Sandbox runner".

Never shown: `04_*`, `05_*`, `06_*`, `07_*`, `11_React_Sandboxes`, `12_Tracking_Dashboard` (`HIDDEN_FOLDERS`). Leave them on disk.

## Commands
```powershell
npm install
npm run dev        # http://127.0.0.1:3020
npm run lint
npm run typecheck
npm run build      # standalone output in .next/standalone
npm run check      # lint + typecheck + colours + telemetry + navigator search + build
npm run build:exe  # Windows installer → release/ECE-Math-Workbench-Setup.exe
npm run package:share  # installer + portable exe + Workspace_Seed → Dist_Portable_Package/ECE_Math_Workbench_Transfer/
npm run desktop    # Electron shell on the local build
```
`WORKBENCH_WORKSPACE=<path>` points the app at another workspace copy (use a scratch copy for write tests —
never test `+ New` / toggles against the real TOC).

## Rules for changes
- New view → `.claude/commands/new-view.md`. Add it to `VIEWS` first; never read folders outside `VIEW_FOLDERS`.
- Every new server path helper must go through `requireProject()` + `resolveInProject()`.
- Dynamic `path.join`/`spawn` in server code needs `/*turbopackIgnore: true*/` or the build traces the whole workspace.
- Nothing may call external services: no CDNs, analytics or fonts from the network.
- Before finishing: `/verify` and `/check-isolation`.
