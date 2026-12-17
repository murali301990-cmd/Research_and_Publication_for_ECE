---
description: Prove that no API leaks files from another project
---
Start the app (`npm run dev`, port 3020) unless it is running, then check with curl and report PASS/FAIL per line:

1. `GET /api/projects` → only TOC projects (expect `Analog_Electronic_Circuits_QA`, `Mathematic_World`); no `48V_16S_BMS_PowerStage`, `AI_for_EE_Design_Curriculum`.
2. For each project and each view: `GET /api/files?project=<p>&view=<v>` → every `path` starts with a folder from `src/lib/views.ts`, and no response body contains another project's name or a hidden folder (`04_`…`07_`, `11_React_Sandboxes`, `12_Tracking_Dashboard`).
3. `GET /api/files?view=workbench` (no project) → 400; `?project=48V_16S_BMS_PowerStage` → 404; `?project=../x` → 400.
4. Traversal → 403/404: `/api/file?project=Mathematic_World&path=../Analog_Electronic_Circuits_QA/README.md`, `path=01_Datasheets_and_References/..%2F..%2F..%2F00_Project_Management/EE_Projects_TOC.json`, `path=04_Manufacturing_Outputs/x`, and `/api/sandbox/Mathematic_World/..%2F..%2FAnalog_Electronic_Circuits_QA%2F09_Interactive_Sandboxes%2Fx.html`.
5. `curl -H "Host: sandbox.localhost:3020" http://127.0.0.1:3020/api/projects` → 404.
6. `POST /api/notes` without `x-workbench: 1` → 403.

Stop any server you started by its process id.
