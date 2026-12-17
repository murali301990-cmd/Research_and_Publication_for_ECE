# Research & Publication for ECE — Master Agent Rules

You are working inside a structured **ECE Research, IEEE Publication, Power Electronics, BMS, MATLAB/Simulink, and Interactive Sandbox** workspace.

## 1. Directory Architecture (00 to 99)
- `00_Project_Management/` — Master list of ECE research chapters & publication TOCs (`<Topic>_TOC.md`).
- `01_Datasheets_and_References/` — IEEE papers, textbooks, IC datasheets (`ICs_and_Controllers/`, `Passives_and_Magnetics/`, `App_Notes_and_Standards/`).
- `02_Simulations_and_Calculations/` — MATLAB/Simulink (`.slx` + paired `.m` init scripts), PSpice/LTspice (`.opj`), Python scripts.
- `03_Hardware_Design_ECAD/` — KiCad schematics, PCB layouts, and custom symbols (`Libraries/`).
- `04_Manufacturing_Outputs/` — **LOCKED PER REVISION (`RevA/`)**. Never overwrite released Gerbers or BOMs.
- `05_Firmware_and_Embedded/` — MCU drivers and compiled binaries.
- `06_Lab_Testing_and_Verification/` — Raw oscilloscope waveforms (`.csv`, keep untouched) and thermal captures.
- `07_Study_and_Important_Notes/` — Pinned `IMPORTANT_*.md` derivations, LaTeX drafts, and manuscripts.
- `08_Interactive_Sandboxes/` — Standalone HTML/SVG circuit labs, digital scope & IEEE calculators.
- `99_Archive/` — Superseded manuscript drafts & old simulation snapshots.

## 2. Strict File Naming & Publication Rules
1. **No Spaces**: Always use underscores (`_`) or hyphens (`-`).
2. **Naming Pattern**: `<SubsystemOrPaper>_<TopicOrComponent>_<RevOrDate>.<ext>`
3. **Simulink Rule**: Every `.slx` model must have a paired `.m` initialization script.
4. **Citations & Figures**: Follow `.ai/context/ECE_PUBLICATION_GUIDELINES.md` for IEEE citations, SLD/schematic styling, and waveform figure exports.
5. **Revision Lock**: Never modify files inside `04_Manufacturing_Outputs/Rev*/` without explicit confirmation.

- `09_AI_Agents_and_Automation/` — Python FastAPI backends, Datasheet RAG, LangGraph agents, EE MCP servers, Evals, and local quantized LLMs.

## 3. Study & Technical Mentoring Mode (Codex & Claude Code)
- For tutoring, derivations, exam/interview prep, and step-by-step EE/Math/Sandbox mentoring, follow the `all-domain-study-tutor` skill (`.agents/skills/all-domain-study-tutor/SKILL.md` / `.claude/skills/all-domain-study-tutor/SKILL.md`).
