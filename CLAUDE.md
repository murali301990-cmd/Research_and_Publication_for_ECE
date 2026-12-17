# Claude Code Workspace Instructions

Read and strictly follow `@AGENTS.md`, `@.ai/context/ECE_PUBLICATION_GUIDELINES.md`, and load domain workflows from `.ai/skills/`.

For tutoring, derivations, exam/interview prep, and step-by-step EE/Math/Sandbox mentoring, use the `all-domain-study-tutor` skill (`.claude/skills/all-domain-study-tutor/SKILL.md` or `/study-tutor`).

## ECE Desktop Workbench dashboard
- One UI, two hosts: `EE_Project_Dashboard.html` + `ee_desktop_app.py` (`Api` class holds all data logic).
- Desktop window: `python ee_desktop_app.py` (PyWebView).
- Claude Code / browser: `python ee_dashboard_server.py` → http://127.0.0.1:8765/dashboard. In Claude Code use the `ee-dashboard` preview (`.claude/launch.json`) or `/dashboard`.
- Add new dashboard features as `Api` methods; the browser bridge exposes every public method automatically at `POST /api/<method>`.
