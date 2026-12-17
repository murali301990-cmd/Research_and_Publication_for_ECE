---
description: Open the ECE Desktop Workbench dashboard in Claude Code's browser pane and summarize the active project.
---
Start the `ee-dashboard` preview server from `.claude/launch.json` (it runs `python ee_dashboard_server.py --port 8765`) and open it in the browser pane.

Then read the dashboard state (projects, sub-chapter progress, token usage, plugins) and give a short status summary. Follow `@AGENTS.md` rules: never modify `Projects/*/04_Manufacturing_Outputs/Rev*/`.

User request: $ARGUMENTS
