# Folder → view mapping

All paths are relative to `Projects/<Active_Project>/`. Defined in `src/lib/views.ts`.
Live Sandbox Runner and Study Guides are listed in the sidebar (`SIDEBAR_VIEW_IDS`); the other views open by URL.

| Folder | View | Notes |
|---|---|---|
| `00_Project_Management` | Project & TOC | Project status + TOC come from the master `00_Project_Management/EE_Projects_TOC.json` entry |
| `01_Datasheets_and_References` | Workbench | file browser |
| `02_Simulations_and_Calculations` | Workbench; Simulations & Hardware (fallback) | sim/math scripts (`.m .slx .py .ipynb .asc …`) feed Simulations when `03_` is empty/missing |
| `03_Hardware_Design_ECAD` | Simulations & Hardware | |
| `04_Manufacturing_Outputs` | — hidden | untouched on disk |
| `05_Firmware_and_Embedded` | — hidden | untouched on disk |
| `06_Digital_Oscilloscope_CRO` | — hidden | untouched on disk |
| `07_Lab_Testing_and_Verification` | — hidden | untouched on disk |
| `08_Study_and_Important_Notes` | Study Guides (`/ideas`) | final study material only, flat in `PDF/` and `HTML/`; hidden: `_Tool_Reference/` (tool files) and `_Archive/` (everything else; new ideas appended to `_Archive/Quick_Ideas.md`) |
| `09_Interactive_Sandboxes` | Live Sandbox Runner | `.html .htm .js .svg`; `vendor/`, `assets/`, `lib/` excluded from the list |
| `10_AI_Agents_and_Automation` | Settings | |
| `11_React_Sandboxes` | — hidden | untouched on disk |
| `12_Tracking_Dashboard` | — hidden | untouched on disk |
| `13_DropX_Tracking_Dashboard` | Settings | not watched (build churn) |
| `99_Archive` | Settings | behind the "Show 99_Archive" toggle; excluded from sidebar counts |

Walkers and the watcher always skip `node_modules`, `.next`, `.git`, `__pycache__`, `.venv`, `dist`, `release` and dot-folders.
