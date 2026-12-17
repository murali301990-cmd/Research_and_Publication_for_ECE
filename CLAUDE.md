# Claude Code Workspace Instructions

Read and strictly follow `@AGENTS.md`, `@.ai/context/ECE_PUBLICATION_GUIDELINES.md`, and load domain workflows from `.ai/skills/`.

For tutoring, derivations, exam/interview prep, and step-by-step EE/Math/Sandbox mentoring, use the `all-domain-study-tutor` skill (`.claude/skills/all-domain-study-tutor/SKILL.md` or `/study-tutor`).

## ECE Desktop Workbench dashboard
- One UI, two hosts: `EE_Project_Dashboard.html` + `ee_desktop_app.py` (`Api` class holds all data logic).
- Desktop window: `python ee_desktop_app.py` (PyWebView).
- Claude Code / browser: `python ee_dashboard_server.py` → http://127.0.0.1:8765/dashboard. In Claude Code use the `ee-dashboard` preview (`.claude/launch.json`) or `/dashboard`.
- Add new dashboard features as `Api` methods; the browser bridge exposes every public method automatically at `POST /api/<method>`.

## GitHub auto-sync (standing instruction from the user)
- Repo: https://github.com/murali301990-cmd/Research_and_Publication_for_ECE (public, branch `main`, remote `origin`).
- When the user asks for a new idea / lesson / sandbox / book / flash-card set, then after the work is finished and registered in the Workbench TOC, run `python 00_Project_Management/sync_to_github.py -m "<short summary>"` **without asking**, and mention the commit link in one line.
- The script stages per `.gitignore`, blocks files >= 95 MB that are not Git LFS tracked and anything that looks like a credential, commits, and pushes with the `gh` login (no force-push). If it blocks, fix the cause (`git lfs track "<path>"` for big books; remove the secret) and re-run.
- Because the repo is public: never push to a different repo, change visibility, or force-push without asking first.
