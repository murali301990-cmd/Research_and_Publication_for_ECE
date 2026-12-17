# Claude Code Project Prompt — Complete `Research_and_Publication_for_ECE` Auto-Updating Dashboard (Built on `dropx-admin`)

```text
Adapt the `dropx-admin` template (Next.js 16 + React 19 + TypeScript + Tailwind CSS v4 + Redux Toolkit + Recharts + Lucide + next-themes + sonner) into a complete, auto-updating Project, Research, Publication & Change-Tracking Dashboard for the entire `Research_and_Publication_for_ECE` workspace (`00` through `09` + `99_Archive`).

1. Remove Unnecessary Template Bloat:
   - Delete unused demo routes, mock data, and packages:
     - Remove `CRM`, `E-commerce`, `LMS`, `Management`, `SaaS`, `Support Desk`, `Calendar`, `Chat`, `Email`, `Events`, and `(auth)` routes under `app/`.
     - Remove `data/crm.ts`, `data/ecommerce.ts`, `data/lms.ts`, and `leaflet` / `@types/leaflet` from `package.json`.
   - Keep the core `dropx-admin` shell (`app/(admin)/layout.tsx`, `components/ui/`, `lib/chart-theme.ts`, `store/`, `next-themes`, `sonner`).

2. Complete ECE Workspace Navigation (`config/navigation.ts`) & Views:
   - **Overview** (`/dashboard`):
     - KPI cards: Total Active Modules (`00`–`09`), Papers/Notes/Simulations count, Interactive Sandboxes & Prompts count, Recent Git/File Changes, and Live Watcher status (`LIVE`).
     - Recharts activity timeline (changes per domain `00`–`09` over time) + Workspace Health & Rule Compliance summary.
   - **Project & TOC** (`/dashboard/project-toc`):
     - Reads `00_Project_Management/EE_Projects_TOC.json` and `*_TOC.md` to track ECE research chapters, publication progress, and milestones.
   - **Simulations & Hardware** (`/dashboard/engineering`):
     - `01_Datasheets_and_References/` (searchable PDF/reference index by `ICs_and_Controllers`, `Passives_and_Magnetics`, `App_Notes_and_Standards`).
     - `02_Simulations_and_Calculations/` (lists `.slx`, `.m`, `.opj`, `.py` files and automatically flags any `.slx` missing its paired `.m` init script).
     - `03_Hardware_Design_ECAD/` & `04_Manufacturing_Outputs/` (shows KiCad projects + read-only **LOCKED** `RevA/` Gerber/BOM releases).
     - `05_Firmware_and_Embedded/` & `06_Lab_Testing_and_Verification/` (read-only raw scope `.csv` waveforms with an inline Recharts waveform previewer + thermal captures).
   - **Study, Manuscripts & Sandboxes** (`/dashboard/sandboxes`):
     - `07_Study_and_Important_Notes/` (`IMPORTANT_*.md` derivations, LaTeX drafts, manuscripts with rendered Markdown preview).
     - `08_Interactive_Sandboxes/` (auto-indexed `Math_Animation_Examples/` topic cards, 10-style image gallery lightbox, and `Claude_Code_Prompts_*.md` viewer with one-click Copy Prompt).
   - **AI Agents & Automation** (`/dashboard/ai-agents`):
     - Indexes `09_AI_Agents_and_Automation/` (FastAPI backends, Datasheet RAG, LangGraph agents, EE MCP servers, Evals).
   - **Live Changes & Rule Guard** (`/dashboard/changes`):
     - Real-time chronological stream of all file creations, edits, deletions, and `git log -n 50` commits across `00`–`09` with filter pills (`All`, `New Ideas`, `Simulations`, `ECAD/Lab`, `Notes/Papers`, `Sandboxes`, `AI Agents`).
     - Built-in **Workspace Rule Linter**: automatically flags filenames containing spaces, unpaired `.slx` files, or any modification inside `04_Manufacturing_Outputs/Rev*/`.
   - **Quick Idea & Note Capture** (`/dashboard/ideas`):
     - Minimal form to append new research ideas, sandbox topics, or simulation tasks into `00_Project_Management/IDEAS_LOG.md` (immediately picked up by the live watcher).

3. Real-Time Auto-Update Backend (Next.js Route Handlers + Watcher):
   - Use `chokidar` to watch the entire `Research_and_Publication_for_ECE` root (ignoring `node_modules`, `.next`, `.git`, `__pycache__`, `99_Archive` unless toggled).
   - Stream `file_added`, `file_modified`, `file_removed`, and `git_update` events via SSE (`/api/watch`) to update the UI within <500ms with subtle `sonner` toast notifications.
   - Add `/api/workspace` endpoints to safely read folder trees, parse JSON/Markdown/CSV headers, serve local `.jpg/.png` previews, and run `git status` / `git log`.
   - Strictly **read-only** on `04_Manufacturing_Outputs/` and `06_Lab_Testing_and_Verification/` raw files.

4. Windows Desktop `.exe` + Clean Reinstall:
   - Support both `npm run dev` (browser) and Electron + `electron-builder` packaging (`npm run build:exe` + `scripts/reinstall_dashboard.ps1` for `Dashboard-Setup.exe` and `Dashboard-Portable.exe`).

5. Verification:
   - Run `npm run lint`, `npm run typecheck`, and `npm run build` and verify zero errors.
```
