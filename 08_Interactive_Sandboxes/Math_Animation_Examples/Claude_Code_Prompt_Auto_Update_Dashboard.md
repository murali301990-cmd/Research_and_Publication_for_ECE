# Claude Code Project Prompt — Auto-Updating Project & Idea Dashboard

```text
Build a lightweight, auto-updating Project, Idea & Change-Tracking Web Dashboard in React + TypeScript + Vite + Node.js (Express/Fastify + chokidar + WebSocket) for this workspace.

Core Purpose:
Automatically detect and display—in real time without manual refresh—every new idea, math animation example, prompt, image, and file/git change created or updated in the workspace.

Functional Requirements:
1. Real-Time Auto-Update Engine (Backend):
   - Watch workspace directories (especially `08_Interactive_Sandboxes/`, `00_Project_Management/`, `07_Study_and_Important_Notes/`) using `chokidar` (ignoring `node_modules`, `.git`, `__pycache__`, `dist`).
   - Push live events (`file_added`, `file_modified`, `file_removed`, `git_commit`) over WebSocket to the frontend so the dashboard updates within <500ms of any change.
   - Parse `git status` and `git log -n 30` to show recent commits, modified files, and diffs.
   - Auto-index topic folders (e.g. `01_02_Equalities_Inequalities_AbsValue/`), automatically grouping their reference `.jpg/.png` thumbnails, `Claude_Code_Prompts_*.md` files, and live sandbox status.

2. Clean, Minimal Dashboard UI (Frontend — no bloat):
   - Top Summary Strip: Total Topics, Total Ideas/Sandboxes, Total Prompts, Last Updated timestamp, and Live WebSocket connection dot (`LIVE`).
   - Tab 1 — "Math Examples & Ideas": Card grid grouped by topic folder. Each card shows thumbnail previews of the generated style images, prompt count, last modified time, and a one-click "Copy Prompt" or "Open Preview" modal.
   - Tab 2 — "Live Activity & Changes Feed": Chronological stream of all newly created, updated, or deleted files and git commits with diff/preview drawer and filter pills (`All`, `New Ideas`, `Updates`, `Prompts`, `Images`).
   - Tab 3 — "Quick Idea Capture": Minimal inline form to log a new math/sandbox idea directly into a tracked `IDEAS_LOG.md` file (which immediately triggers the watcher and updates the dashboard).

3. Technical Constraints:
   - Keep it lean: React + Vite + Tailwind CSS + Lucide icons + Node watcher server (`npm run dev` starts both backend watcher and frontend in one command).
   - Zero unnecessary widgets, no auth/login walls, no external cloud dependencies.
   - Include a clean `README.md` and unit tests for the file-indexer and markdown-prompt parser.
```
