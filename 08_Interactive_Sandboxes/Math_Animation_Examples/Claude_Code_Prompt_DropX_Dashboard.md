# Claude Code Project Prompt — ECE & Math Sandbox Auto-Updating Dashboard (Built on `dropx-admin`)

```text
Adapt the `dropx-admin` template (Next.js 16 + React 19 + TypeScript + Tailwind CSS v4 + Redux Toolkit + Recharts + Lucide + next-themes + sonner) into an Auto-Updating Project, Idea & Change-Tracking Dashboard for this ECE & Math Animation Sandbox workspace.

1. Remove Unnecessary Template Bloat:
   - Delete unused demo routes, mock data, and dependencies that are not required:
     - Remove `CRM`, `E-commerce`, `LMS`, `Management`, `SaaS`, `Support Desk`, `Calendar`, `Chat`, `Email`, `Events`, and `(auth)` login/signup routes under `app/`.
     - Remove `data/crm.ts`, `data/ecommerce.ts`, `data/lms.ts`, and `leaflet` / `@types/leaflet` from `package.json`.
   - Keep the core `dropx-admin` shell: `app/(admin)/layout.tsx`, `components/ui/`, `lib/chart-theme.ts`, `store/` (Redux sidebar/theme state), `next-themes` dark/light mode, and `sonner` toasts.

2. Update Navigation (`config/navigation.ts`) & Branding (`config/site.ts`):
   - Replace navigation with 4 focused routes:
     - `Overview` (`/dashboard`) — KPI cards (Total Topics, Style Images, Claude Code Prompts, Recent Changes) + Recharts activity timeline + Live Watcher status badge.
     - `Math Sandboxes` (`/dashboard/sandboxes`) — Auto-indexed grid of topic folders in `08_Interactive_Sandboxes/Math_Animation_Examples/` showing all 10 style image thumbnails in a modal/lightbox, linked `Claude_Code_Prompts_*.md` viewer with one-click Copy Prompt, and sandbox status.
     - `Live Changes` (`/dashboard/changes`) — Real-time feed of file additions, edits, deletions, and `git log` commits with filter pills (`All`, `New Ideas`, `Updates`, `Prompts`, `Images`) and inline diff/file preview.
     - `Idea Capture` (`/dashboard/ideas`) — Quick form to log a new math/ECE sandbox idea directly into `IDEAS_LOG.md` (which immediately triggers the live watcher and updates the dashboard).

3. Real-Time Auto-Update Backend (Next.js Route Handlers + File Watcher):
   - Add `chokidar` to watch `08_Interactive_Sandboxes/`, `00_Project_Management/`, and `07_Study_and_Important_Notes/` (ignoring `node_modules`, `.next`, `.git`, `__pycache__`).
   - Expose a Server-Sent Events (SSE) endpoint `/api/watch` (or WebSocket) that streams `file_added`, `file_modified`, `file_removed`, and `git_update` events to the client, triggering automatic state refresh + subtle `sonner` toast notifications without page reload.
   - Add `/api/workspace` to scan topic folders, serve local `.jpg/.png` thumbnails safely, parse `Claude_Code_Prompts_*.md`, and read `git status` / `git log -n 30`.

4. Windows Desktop `.exe` Packaging (Optional / Ready-to-Run):
   - Keep `npm run dev` working cleanly for local browser use, and add an Electron + `electron-builder` wrapper (`npm run build:exe` and `scripts/reinstall_dashboard.ps1`) so the Next.js standalone server + watcher can be packaged and cleanly reinstalled as `Dashboard-Setup.exe`.

5. Verification:
   - Run `npm run lint`, `npm run typecheck`, and `npm run build` and verify zero TypeScript or ESLint errors after removing the unused template pages.
```
