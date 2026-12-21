---
description: Open the updated ECE & Math Workbench dashboard in Claude Code's browser pane and summarize the active project.
---
Start the `ece-math-workbench` preview server from `.claude/launch.json` (it runs `npm --prefix Projects/Mathematic_World/14_ECE_Math_Workbench run dev` on port `3020`) and open `http://127.0.0.1:3020` in the browser pane.

Then check the active project state (strictly isolated to `00_Project_Management/EE_Projects_TOC.json` projects across the 6 views: `/workbench`, `/toc`, `/simulations`, `/ideas`, `/sandbox`, `/settings`) and give a short status summary. Follow `@AGENTS.md` and `@Projects/Mathematic_World/14_ECE_Math_Workbench/CLAUDE.md` rules: never modify `Projects/*/04_Manufacturing_Outputs/Rev*/` and never break project isolation.

User request: $ARGUMENTS
