# Research and Publication for ECE

An electronics and mathematics learning workspace: **180 interactive power-supply circuit labs**, animated math lessons,
study books backed by Simscape models and KiCad schematics, two verified search (RAG) projects, and a desktop
dashboard that ties them together.

[**Download the Windows app**](https://github.com/murali301990-cmd/Research_and_Publication_for_ECE/releases/latest) ·
[Browse the 180 labs](Projects/Power_Supply_Supporting_Auxiliary_and_Sub_Circuits/00_Project_Management/TOC.md) ·
[Getting started](#getting-started)

## Project Overview

Circuit theory, simulation files, schematics and notes usually live in separate tools. This repository keeps them in one
folder structure and makes them interactive: change a component value or inject a fault, and the waveforms and
calculations update in the browser.

It is written for electronics students, hardware engineers preparing for interviews or design reviews, and anyone building
interactive teaching material.

| Area | What you get |
|---|---|
| **Power-supply labs** | 180 standalone HTML labs in 12 categories, from snubbers to backup energy |
| **Mathematics** | 13 animated HTML lessons and explorers (real numbers, √2, π, e, φ, γ, i …), flash cards, Python and MATLAB checks |
| **Analog electronics Q&A** | Handbook, chapter books and flash cards (PDF + HTML), 605 Simulink/Simscape models, 556 KiCad schematics, 4 HTML labs |
| **Search with verification** | Two local RAG projects that check formulas, units and worked examples in what they retrieve |
| **ECE & Math Workbench** | Next.js + Electron dashboard for finding and running the labs |

<details>
<summary><b>The 12 lab categories</b></summary>

| Labs | Category |
|---|---|
| 001–017 | Passive and active snubbers, clamps |
| 018–027 | Overvoltage, crowbar, reverse-polarity and surge protection |
| 028–050 | Gate drive, slew rate, EMI filtering and magnetics |
| 051–074 | Inrush limiting, startup, auxiliary bias, bleeders and supervisory circuits |
| 075–100 | Feedback loops, compensation, current sensing, sharing and timing modes |
| 101–103 | Thermal, fault and specialized topology sub-circuits |
| 104–107 | Synchronous rectification, resonant tanks and fast transients |
| 108–121 | PFC, AC line, three-phase and DC-link circuits |
| 122–136 | Soft switching, multilevel and coupled-magnetics stages |
| 137–149 | Advanced gate drive and paralleled devices |
| 150–166 | Isolated sensing, digital control and telemetry |
| 167–180 | Thermal, safety monitoring and backup energy |

</details>

## Key Advantages & Why Use This

- **No install for the labs.** Each circuit lab is one self-contained HTML file (about 30–95 KB) that loads nothing from the
  network. Double-click it and it runs.
- **Real circuit simulation in the browser.** Labs 104–180 embed a small circuit solver: modified nodal analysis, adaptive
  TR-BDF2 time steps and Newton iteration with diode, MOSFET and BJT models. A test script checks the solver against known
  analytical results.
- **Reproducible labs.** The same 77 labs are generated from short source files. `check.mjs` rebuilds a lab, then checks its
  physics, wiring, drawing, wording, equations and the live page.
- **Answers you can check.** The electronics RAG compares retrieved formulas with reference converter equations in SymPy and
  marks them `VERIFIED` or `MISMATCH`. It also checks units and recomputes worked examples.
- **Fast dashboard.** Live values are written straight into the page at most every 66 ms, without re-rendering React. Only one
  lab is loaded at a time, and the lab list is cached.
- **Isolated by design.** The dashboard serves only registered projects, blocks path traversal, and runs labs on a separate
  origin under an offline-only content security policy.
- **Ready for AI coding agents.** Shared rules in [AGENTS.md](AGENTS.md) and eight task skills are set up for Claude Code,
  Codex and Gemini, with rule files for Cursor and GitHub Copilot.

## What's Inside (Project Structure)

```text
Research_and_Publication_for_ECE/
├── Projects/
│   ├── Power_Supply_Supporting_Auxiliary_and_Sub_Circuits/
│   │   ├── 00_Project_Management/      Lab table of contents, search index
│   │   │   └── lab_kit/                Solver, engine, sources and checker for labs 104–180
│   │   ├── 02_Simulations_and_Calculations/   RC snubber design (.m) and SPICE testbench (.cir)
│   │   ├── 08_Study_and_Important_Notes/      Chapter and derivation notes
│   │   └── 09_Interactive_Sandboxes/   The 180 circuit labs (.html)
│   │
│   ├── Analog_Electronic_Circuits_QA/
│   │   ├── 02_Simulations_and_Calculations/   Simulink/Simscape models and the MATLAB scripts that build them
│   │   ├── 03_Hardware_Design_ECAD/    KiCad schematics, ERC reports and Python generators
│   │   ├── 08_Study_and_Important_Notes/      Finished books and flash cards in PDF/ and HTML/
│   │   └── 09_Interactive_Sandboxes/   4 circuit labs
│   │
│   ├── Mathematic_World/
│   │   ├── 02_Simulations_and_Calculations/   Python and MATLAB checks, flash-card maker
│   │   ├── 08_Study_and_Important_Notes/      Flash cards in PDF/ and HTML/
│   │   ├── 09_Interactive_Sandboxes/   13 animated lessons and explorers
│   │   ├── 11_React_Sandboxes/         Number-line lesson in React
│   │   ├── 12_Tracking_Dashboard/      Earlier file-tracking dashboard (Vite + Electron)
│   │   ├── 13_DropX_Tracking_Dashboard/   Earlier workspace dashboard (Next.js template)
│   │   └── 14_ECE_Math_Workbench/      ★ Main dashboard: web app and Windows desktop app
│   │
│   ├── ee_pe_rag/                      Power-electronics search with formula and unit checks
│   ├── math_rag/                       Mathematics search that keeps LaTeX equations whole
│   ├── AI_for_EE_Design_Curriculum/    FastAPI dashboard, MCP server, datasheet search, buck-converter test
│   ├── 48V_16S_BMS_PowerStage/         Early stage: oscilloscope lab and pipeline page
│   └── 3kW_TotemPole_PFC/              Placeholder: configuration only
│
├── 08_Interactive_Sandboxes/
│   ├── *.html                          Copy of the 180 labs for quick access
│   ├── Math_Animation_Examples/        Reference images and prompts for the math lessons
│   └── mcp_sandbox_builder/            MCP server that builds HTML labs for 20 LLM topics
│
├── 00_Project_Management/              Project registry (EE_Projects_TOC.json), lesson registration, Git sync
├── 09_AI_Agents_and_Automation/        Minimal Google Antigravity agent example
├── .ai/                                Agent skills, prompts and publication guidelines
├── .mcp.json                           Optional link to Analog Devices Power Studio (remote MCP server)
├── AGENTS.md · CLAUDE.md · GEMINI.md   Instructions for AI coding agents
└── ee_*.py · EE_Project_Dashboard.html   Legacy Python dashboard, replaced by the Workbench
```

Projects share the same numbered folders (`00_` management, `02_` simulation, `03_` hardware, `08_` study notes, `09_` labs).
Folders appear only where a project has content for them.

## Tech Stack & Dependencies

| Part | Built with |
|---|---|
| Circuit labs | Plain HTML, SVG and JavaScript, with no framework |
| Math lessons | HTML, Canvas and SVG, with bundled KaTeX |
| Workbench | Next.js 16, React 19, TypeScript, Tailwind CSS 4, KaTeX, chokidar, Electron 33, electron-builder |
| Earlier web apps | Vite, Express, Vitest (`11_`, `12_`), Next.js, Redux Toolkit, Recharts (`13_`) |
| RAG projects | Python, LangChain, ChromaDB, sentence-transformers (`all-MiniLM-L6-v2`), BM25, PyMuPDF, SymPy, optional Ollama |
| AI for EE tools | FastAPI, Uvicorn, Pydantic, Model Context Protocol (MCP) SDK |
| Simulation | MATLAB/Simulink with Simscape Electrical (sampled models were saved in R2026b), SPICE |
| Schematics | KiCad. The generator scripts expect KiCad 10 in its default Windows folder |

## Getting Started

### Requirements

| To do this | You need |
|---|---|
| Open the labs | A modern browser |
| Clone the repository | Git and [Git LFS](https://git-lfs.com) |
| Run the Workbench | Node.js 20 or newer (22.18 or newer for its check scripts) |
| Run the Python tools | Python 3.10 or newer |
| Open the models or schematics | MATLAB with Simulink and Simscape Electrical, or KiCad |

The commands below are for Windows PowerShell. The desktop app and several helper scripts are Windows-only.

### 1. Clone

```powershell
git lfs install
git clone -c core.longpaths=true https://github.com/murali301990-cmd/Research_and_Publication_for_ECE.git
cd Research_and_Publication_for_ECE
```

The download is about 350 MB, plus about 500 MB of large books stored in Git LFS. To skip the books, run this before cloning:

```powershell
$env:GIT_LFS_SKIP_SMUDGE = "1"
```

### 2. Open a lab

No setup needed. For example:

```powershell
Invoke-Item Projects/Power_Supply_Supporting_Auxiliary_and_Sub_Circuits/09_Interactive_Sandboxes/zener_voltage_clamp_lab.html
```

### 3. Run the Workbench

**In the browser**

```powershell
cd Projects/Mathematic_World/14_ECE_Math_Workbench
npm install
npm run dev
```

Open <http://127.0.0.1:3020>. Press `Ctrl+K` to search the labs by number, circuit or topology.

**As a Windows app**

1. Download `ECE-Math-Workbench-Setup.exe` from the [latest release](https://github.com/murali301990-cmd/Research_and_Publication_for_ECE/releases/latest).
2. Install it. The app is not code-signed, so Windows SmartScreen may show a warning.
3. On first start, select your cloned `Research_and_Publication_for_ECE` folder. The labs are not inside the installer.

To build the installer yourself, run `npm run build:exe`. More detail is in the
[Workbench README](Projects/Mathematic_World/14_ECE_Math_Workbench/README.md).

### 4. Search the notes (RAG)

From the repository root:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
cd Projects/ee_pe_rag
pip install -r requirements.txt
python ingest.py
python retriever.py "buck inductor ripple current" -k 5
```

- The first run downloads the embedding model from Hugging Face.
- `ingest.py` builds the local vector database, which is not stored in Git for this project.
- Add `--answer` for a written, cited answer. This needs [Ollama](https://ollama.com) running locally.
- `Projects/math_rag` works the same way.

### 5. Build LLM labs over MCP (optional)

`mcp_sandbox_builder` recommends and generates HTML labs on LLM topics. Try it without an MCP client:

```powershell
python 08_Interactive_Sandboxes/mcp_sandbox_builder/server.py --recommend "4GB VRAM local RAG" "hybrid search" 3 4.0
```

Setup for Claude Desktop and Claude Code is in its [README](08_Interactive_Sandboxes/mcp_sandbox_builder/README.md).

### Environment variables

No `.env` file is required. These are optional overrides:

| Variable | Used by | Purpose |
|---|---|---|
| `WORKBENCH_WORKSPACE` | Workbench | Path to the workspace, if it is not found automatically |
| `RAG_LLM_MODEL` | Both RAG projects | Ollama model for `--answer` (default `qwen3.5:4b`) |
| `LLM_SANDBOX_OUTPUT_DIR` | `mcp_sandbox_builder` | Where generated labs are written |
| `DASHBOARD_WORKSPACE` | Earlier dashboards (`12_`, `13_`) | Path to the workspace |
| `GEMINI_API_KEY` | `09_AI_Agents_and_Automation` example | Your own Gemini API key |

Never commit keys. `.env` files are already in `.gitignore`.

### Tests and checks

Run these from the repository root:

| What it checks | Command |
|---|---|
| Circuit solver | `node Projects/Power_Supply_Supporting_Auxiliary_and_Sub_Circuits/00_Project_Management/lab_kit/solver_test.mjs` |
| One generated lab (chapter 107) | `node Projects/Power_Supply_Supporting_Auxiliary_and_Sub_Circuits/00_Project_Management/lab_kit/check.mjs 107` |
| Math algorithms | `python Projects/Mathematic_World/02_Simulations_and_Calculations/Python/Mathematic_World_Verification_Suite_RevA.py` |
| π algorithms | `python Projects/Mathematic_World/02_Simulations_and_Calculations/Python/Mathematic_World_Pi_Verification_RevA.py` |
| Buck converter calculator | `python Projects/AI_for_EE_Design_Curriculum/10_AI_Agents_and_Automation/06_Evals_and_Guardrails/eval_buck_golden.py` |
| Electronics search | `python Projects/ee_pe_rag/eval_test.py` (after `ingest.py`) |
| Math search | `python Projects/math_rag/eval_test.py` |

- `check.mjs` takes source chapter numbers (107–184), rebuilds the lab file in place, and needs Microsoft Edge and the
  Workbench's `npm install`.
- For the Workbench, run `npm run lint`, `npm run typecheck` and `npm run check:navigator` in its folder.
- `npm run check` runs every Workbench check but currently stops at `check:colors`. Older labs do not follow the newer colour
  and telemetry rules yet, although they run normally.

## Good to Know

- **Schematic status:** the KiCad schematics are teaching drawings. Most of their ERC reports still list open messages, so
  review them before using one as a design starting point.
- **Contributing:** read [AGENTS.md](AGENTS.md) for naming rules and the
  [publication guidelines](.ai/context/ECE_PUBLICATION_GUIDELINES.md) for citations and figures. File names use no spaces.
- **License:** the repository has no overall license file, so ask the owner before reusing its content.
  `13_DropX_Tracking_Dashboard` has [its own license](Projects/Mathematic_World/13_DropX_Tracking_Dashboard/LICENSE),
  which requires visible attribution.
