# Claude Code Workspace Instructions

Read and strictly follow `@AGENTS.md`, `@.ai/context/ECE_PUBLICATION_GUIDELINES.md`, and load domain workflows from `.ai/skills/`.

For tutoring, derivations, exam/interview prep, and step-by-step EE/Math/Sandbox mentoring, use the `all-domain-study-tutor` skill (`.claude/skills/all-domain-study-tutor/SKILL.md` or `/study-tutor`).

## ECE & Math Workbench dashboard (updated)
- **Primary dashboard**: `Projects/Mathematic_World/14_ECE_Math_Workbench/` (Next.js 16 + React 19 + TypeScript + Chokidar + KaTeX + Electron 33; see `@Projects/Mathematic_World/14_ECE_Math_Workbench/CLAUDE.md`).
- **Claude Code / browser**: `npm --prefix Projects/Mathematic_World/14_ECE_Math_Workbench run dev` → http://127.0.0.1:3020 (in Claude Code use the `ece-math-workbench` preview in `.claude/launch.json` or `/dashboard`).
- **Desktop window**: `npm --prefix Projects/Mathematic_World/14_ECE_Math_Workbench run desktop` (Electron shell).
- **Verify before committing**: `npm --prefix Projects/Mathematic_World/14_ECE_Math_Workbench run check` (lint + typecheck + color/telemetry checks + build).
- *(Legacy PyWebView/Python host `EE_Project_Dashboard.html` + `ee_desktop_app.py` / `ee_dashboard_server.py` on port `8765` is superseded and kept only as `ee-dashboard-legacy`.)*

## GitHub auto-sync (standing instruction from the user)
- Repo: https://github.com/murali301990-cmd/Research_and_Publication_for_ECE (public, branch `main`, remote `origin`).
- When the user asks for a new idea / lesson / sandbox / book / flash-card set, then after the work is finished and registered in the Workbench TOC, run `python 00_Project_Management/sync_to_github.py -m "<short summary>"` **without asking**, and mention the commit link in one line.
- The script stages per `.gitignore`, blocks files >= 95 MB that are not Git LFS tracked and anything that looks like a credential, commits, and pushes with the `gh` login (no force-push). If it blocks, fix the cause (`git lfs track "<path>"` for big books; remove the secret) and re-run.
- Because the repo is public: never push to a different repo, change visibility, or force-push without asking first.
