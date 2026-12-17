# Claude Code Project Prompt — `Research & Publication for ECE` Desktop Workbench (Built on `dropx-admin`)

```text
Adapt the `dropx-admin` template (Next.js 16 + React 19 + TypeScript + Tailwind CSS v4 + Redux Toolkit + Recharts + Lucide + next-themes + sonner) into the complete, auto-updating **Research & Publication for ECE — Desktop Workbench**, combining the `dropx-admin` UI shell with the two-section project/folder sidebar, top telemetry/tool pills, Project & Sub-Project TOC cards, and disk file launcher.

1. Remove Unnecessary Template Bloat:
   - Delete unused `dropx-admin` demo routes, mock data, and dependencies:
     - Remove `CRM`, `E-commerce`, `LMS`, `Management`, `SaaS`, `Support Desk`, `Calendar`, `Chat`, `Email`, `Events`, and `(auth)` routes under `app/`.
     - Remove `data/crm.ts`, `data/ecommerce.ts`, `data/lms.ts`, and `leaflet` / `@types/leaflet` from `package.json`.
   - Keep `dropx-admin` core (`app/(admin)/layout.tsx`, `components/ui/`, `lib/chart-theme.ts`, `store/`, `next-themes`, `sonner`).

2. Workbench Sidebar (`1. SELECT PROJECT` + `2. WORKSPACE FOLDERS`):
   - **Section 1 — SELECT PROJECT** (with `+ New` modal to scaffold a new project in `EE_Projects_TOC.json`):
     - Lists active projects (e.g. `Analog_Electronic_Circuits_QA`, `Mathematic_World`, etc.) with revision pill (`RevA`). Clicking a project filters/switches the active Project TOC and workspace context.
   - **Section 2 — WORKSPACE FOLDERS** (with total file count badge, e.g. `607 files`, and live per-folder file count badges):
     - Auto-discovers and displays the numbered workspace folders (`00_Project_Management`, `01_Datasheets_and_References`, `02_Simulations_and_Calculations`, `03_Hardware_Design_ECAD`, `04_Manufacturing_Outputs`, `05_Firmware_and_Embedded`, `06_Digital_Oscilloscope_CRO` / `07_Lab_Testing_and_Verification`, `08_Study_and_Important_Notes`, `09_Interactive_Sandboxes`, `10_AI_Agents_and_Automation`, `99_Archive`).
     - Selecting any folder updates the main content pane with that folder's TOC/summary and disk file cards.

3. Top Workbench Header & Telemetry/Tool Pills:
   - Breadcrumb (`Research & Publication for ECE > [Project] > [Folder]`) + live `TOC %` completion pill.
   - Compact status/drawer pills:
     - `Background Processes` (live count of running watchers/jobs)
     - `Token Usage & Limit` (live % / usage panel)
     - `Task Plugins & MCP` (count of configured MCP servers/skills)
     - `Evals & Serving` (evals & local model serving status)
     - `Security & Guardrails` (Workspace Rule Linter: flags spaces in filenames, unpaired `.slx` without `.m`, and `04_Manufacturing_Outputs/Rev*/` lock status)
   - Quick-switch action tabs:
     - `How It Flows` (architecture & folder workflow diagram)
     - `RAG Lab` (Datasheet RAG index & query drawer)
     - `Connectors` (active MCP / tool connectors count)
     - `Sync Disk` (manual rescan + live `chokidar` SSE auto-sync indicator)

4. Main Workspace Content Pane:
   - Top search bar: `Filter files in this folder...` (live instant filtering).
   - **Project & Sub-Project TOC Card** (when viewing `00_Project_Management` or a Project):
     - Project title + revision (`Analog_Electronic_Circuits_QA (RevA)`) and `X / Y Sub-Chapters Complete` pill.
     - 2-column Chapter cards (`CHAPTER 1`, `CHAPTER 2`, etc.) with interactive completion checkmarks, sub-chapter titles, and mapped folder/item count badges (`00`, `01`, `02`, `03`).
   - **Disk File Cards Grid**:
     - Each file in the selected folder renders as a clean card showing subfolder tag (`Root`, etc.), file size (`7 KB`), filename, and two action buttons: **`Open in Desktop App`** (launches via OS default handler / Electron `shell.openPath`) and **`Folder`** (opens containing directory in Explorer / `shell.showItemInFolder`).
   - **Specialized Views for Key Folders**:
     - `08_Interactive_Sandboxes` / `09_Interactive_Sandboxes`: Auto-indexes `Math_Animation_Examples/` with 10-style image gallery lightbox and `Claude_Code_Prompts_*.md` one-click Copy Prompt.
     - `02_Simulations_and_Calculations`: Pairs `.slx` models with `.m` init scripts and flags missing pairs.
     - `06_Lab_Testing_and_Verification` / `06_Digital_Oscilloscope_CRO`: Read-only raw `.csv` waveform preview using Recharts.
     - `Live Changes Feed` & `Quick Idea Capture`: Real-time SSE feed of all new ideas, file additions, updates, and `git log` commits, plus a quick form appending to `00_Project_Management/IDEAS_LOG.md`.

5. Real-Time Auto-Update Backend & Windows `.exe` Packaging:
   - Watch the entire `Research_and_Publication_for_ECE` workspace with `chokidar`, streaming `file_added`, `file_modified`, `file_removed`, and `git_update` over SSE (`/api/watch`) with `sonner` toast notifications (<500ms update).
   - Package with Electron + `electron-builder` (`npm run build:exe` and `scripts/reinstall_dashboard.ps1`) to produce `Dashboard-Setup.exe` and `Dashboard-Portable.exe`, with `Open in Desktop App` and `Folder` wired natively via Electron `shell`.

6. Verification:
   - Run `npm run lint`, `npm run typecheck`, and `npm run build` and verify zero errors.
```
