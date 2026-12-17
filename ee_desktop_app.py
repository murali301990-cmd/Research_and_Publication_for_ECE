"""Native PyWebView Desktop Workbench for Research_and_Publication_for_ECE."""

import datetime
import json
import os
import subprocess
import sys
import time
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent
PROJECTS_DIR = REPO_ROOT / "Projects"
TOKEN_LOG_PATH = REPO_ROOT / "00_Project_Management" / "AI_Token_Usage_Log.json"
PROJECTS_TOC_PATH = REPO_ROOT / "00_Project_Management" / "EE_Projects_TOC.json"

PROJECT_SUBFOLDERS = [
    "01_Datasheets_and_References",
    "02_Simulations_and_Calculations",
    "03_Hardware_Design_ECAD",
    "04_Manufacturing_Outputs",
    "05_Firmware_and_Embedded",
    "06_Digital_Oscilloscope_CRO",
    "07_Lab_Testing_and_Verification",
    "08_Study_and_Important_Notes",
    "09_Interactive_Sandboxes",
    "10_AI_Agents_and_Automation",
    "99_Archive",
]

SKIP_DIRS = {".git", "node_modules", "__pycache__"}
SANDBOX_EXTS = {".html", ".htm"}
BLOCKED_LAUNCH_EXTS = {".exe", ".bat", ".cmd", ".ps1", ".vbs", ".js", ".jse", ".hta", ".msi", ".scr", ".reg", ".com"}
SOFTWARE_CATALOG = {
    "matlab.exe": ("MATLAB / Simulink", "Simulation & Control"),
    "ltspice.exe": ("LTspice", "SPICE Circuit Sim"),
    "xvii.exe": ("LTspice XVII", "SPICE Circuit Sim"),
    "scad3.exe": ("LTspice IV", "SPICE Circuit Sim"),
    "capture.exe": ("PSpice / OrCAD Capture", "SPICE Circuit Sim"),
    "pspice.exe": ("PSpice Simulator", "SPICE Circuit Sim"),
    "kicad.exe": ("KiCad EDA", "ECAD Schematic & PCB"),
    "eeschema.exe": ("KiCad Schematic", "ECAD Schematic & PCB"),
    "pcbnew.exe": ("KiCad PCB Editor", "ECAD Schematic & PCB"),
    "acrobat.exe": ("Adobe Acrobat", "Datasheets & IEEE PDFs"),
    "acrord32.exe": ("Adobe Acrobat Reader", "Datasheets & IEEE PDFs"),
    "excel.exe": ("Microsoft Excel", "BOM & Calculations"),
    "winword.exe": ("Microsoft Word", "Reports & Docs"),
    "powerpnt.exe": ("Microsoft PowerPoint", "Presentations"),
    "msedge.exe": ("Microsoft Edge", "Web & Sandboxes"),
    "python.exe": ("Python / AI Backend", "RAG, MCP & Evals"),
    "pythonw.exe": ("EE Desktop Workbench", "PyWebView App"),
    "node.exe": ("Node.js / MCP", "MCP & Dev Tools"),
    "code.exe": ("VS Code", "Code & Firmware"),
    "ollama.exe": ("Ollama Local LLM", "Local GPU/NPU Serving"),
}

DEFAULT_PROJECTS = [
    {
        "id": "proj_analog_qa",
        "name": "Analog_Electronic_Circuits_QA",
        "rev": "RevA",
        "chapters": [
            {
                "num": "Chapter 1",
                "title": "Study Plan, References & Textbook",
                "subchapters": [
                    {"id": "1.1", "title": "1.1 Study Plan, Chapter Workflow & Copilot Refs", "folderRef": "00_Project_Management", "done": True},
                    {"id": "1.2", "title": "1.2 The Art of Electronics (3rd Ed., 2015)", "folderRef": "01_Datasheets_and_References", "done": True},
                ],
            },
            {
                "num": "Chapter 2",
                "title": "Simulink Models, Schematics & Flashcards",
                "subchapters": [
                    {"id": "2.1", "title": "2.1 Simulink .slx Models & Design Calculations", "folderRef": "02_Simulations_and_Calculations", "done": True},
                    {"id": "2.2", "title": "2.2 Circuit Schematics & Technical Diagrams", "folderRef": "03_Hardware_Design_ECAD", "done": True},
                    {"id": "2.3", "title": "2.3 Component & Interview Flash Cards HTML", "folderRef": "09_Interactive_Sandboxes", "done": True},
                ],
            },
        ],
    },
    {
        "id": "proj_math_world",
        "name": "Mathematic_World",
        "rev": "RevA",
        "chapters": [
            {
                "num": "Modules 01-05",
                "title": "Interactive Math & Engineering Sandboxes",
                "subchapters": [
                    {"id": "1.1", "title": "1.1 Core Formulas & Derivations (Linear Alg, ODEs, Transforms, Stochastic, Opt)", "folderRef": "08_Study_and_Important_Notes", "done": True},
                    {"id": "1.2", "title": "1.2 Interactive HTML/Canvas Labs (Hub + 5 Modules)", "folderRef": "09_Interactive_Sandboxes", "done": True},
                    {"id": "1.3", "title": "1.3 Python Verification Suite & MATLAB Core Script", "folderRef": "02_Simulations_and_Calculations", "done": True},
                ],
            },
        ],
    },
]


def _scan_dir(base: Path, max_items: int) -> list:
    items = []
    if not base.exists():
        return items
    for root, dirs, files in os.walk(base):
        dirs[:] = sorted(d for d in dirs if d.lower() not in SKIP_DIRS)
        for fname in sorted(files):
            if fname.lower() in {"desktop.ini", "thumbs.db"}:
                continue
            fpath = Path(root) / fname
            rel_sub = str(fpath.parent.relative_to(base))
            items.append({
                "name": fname,
                "sub": "Root" if rel_sub == "." else rel_sub.replace("\\", "/"),
                "path": str(fpath.relative_to(REPO_ROOT)).replace("\\", "/"),
                "ext": fpath.suffix.lower(),
                "size_kb": max(1, round(fpath.stat().st_size / 1024)),
            })
            if len(items) >= max_items:
                return items
    return items


def _ps_run(cmd: str, timeout: float) -> str:
    """Run one PowerShell query; never raises (returns '' on any failure)."""
    try:
        return subprocess.check_output(
            ["powershell", "-NoProfile", "-Command", cmd],
            text=True,
            timeout=timeout,
            creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
        )
    except Exception:
        return ""


class Api:
    def __init__(self):
        self._prev_cpu = {}
        self._prev_ts = time.time()
        self._scan_cache = {}   # (project, max_items) -> (timestamp, result)
        self._bg_cache = None   # (timestamp, result)
    def get_projects(self) -> list:
        if PROJECTS_TOC_PATH.exists():
            try:
                projects = json.loads(PROJECTS_TOC_PATH.read_text(encoding="utf-8"))
                return projects
            except Exception:
                pass
        PROJECTS_TOC_PATH.parent.mkdir(parents=True, exist_ok=True)
        PROJECTS_TOC_PATH.write_text(json.dumps(DEFAULT_PROJECTS, indent=2), encoding="utf-8")
        return DEFAULT_PROJECTS

    def save_projects(self, projects: list) -> list:
        PROJECTS_TOC_PATH.parent.mkdir(parents=True, exist_ok=True)
        PROJECTS_TOC_PATH.write_text(json.dumps(projects, indent=2), encoding="utf-8")
        return projects

    def add_project(self, name: str) -> list:
        projects = self.get_projects()
        clean = "_".join(name.strip().split())
        if not clean:
            return projects
        for sub in PROJECT_SUBFOLDERS:
            (PROJECTS_DIR / clean / sub).mkdir(parents=True, exist_ok=True)
        pid = f"proj_{int(datetime.datetime.now().timestamp())}"
        projects.append({
            "id": pid,
            "name": clean,
            "rev": "RevA",
            "chapters": [
                {
                    "num": "Chapter 1",
                    "title": "Specs, Datasheets & Simulation",
                    "subchapters": [
                        {"id": "1.1", "title": "1.1 System Requirements & Reference PDFs", "folderRef": "01_Datasheets_and_References", "done": False},
                        {"id": "1.2", "title": "1.2 Steady-State SPICE / Simulink Model", "folderRef": "02_Simulations_and_Calculations", "done": False},
                    ],
                }
            ],
        })
        return self.save_projects(projects)

    def toggle_subchapter(self, proj_id: str, ch_idx: int, sub_id: str) -> list:
        projects = self.get_projects()
        for p in projects:
            if p["id"] == proj_id and 0 <= ch_idx < len(p["chapters"]):
                for s in p["chapters"][ch_idx]["subchapters"]:
                    if s["id"] == sub_id:
                        s["done"] = not bool(s.get("done", False))
        return self.save_projects(projects)

    def scan_workspace(self, project_name: str = "Analog_Electronic_Circuits_QA", max_per_folder: int = 200, force: bool = False) -> dict:
        """Scan 00_Project_Management (shared) and strictly Projects/<project_name>/01–99.

        Results are cached for 4 s (folder switches / repeated calls are instant);
        pass force=True (the Sync Disk button does) to rescan immediately.
        """
        key = (project_name, max_per_folder)
        hit = self._scan_cache.get(key)
        if hit and not force and time.time() - hit[0] < 4.0:
            return hit[1]
        folders = ["00_Project_Management"] + list(PROJECT_SUBFOLDERS)
        proj_root = PROJECTS_DIR / project_name
        bases = [REPO_ROOT / "00_Project_Management"] + [proj_root / f for f in PROJECT_SUBFOLDERS]
        from concurrent.futures import ThreadPoolExecutor
        with ThreadPoolExecutor(max_workers=6) as ex:
            lists = list(ex.map(lambda b: _scan_dir(b, max_per_folder), bases))
        result = dict(zip(folders, lists))
        self._scan_cache[key] = (time.time(), result)
        return result

    def get_background_processes(self) -> dict:
        """Return per-software CPU %, RAM (MB), GPU %, and NPU % telemetry."""
        now = time.time()
        if self._bg_cache and now - self._bg_cache[0] < 2.5:
            return self._bg_cache[1]
        dt = max(0.2, now - self._prev_ts)
        cpu_count = os.cpu_count() or 1
        grouped = {}
        raw_procs = []

        # Run the three PowerShell queries concurrently (was sequential: up to ~6 s, now ~2.5 s worst case).
        from concurrent.futures import ThreadPoolExecutor
        ps_cmd = "Get-Process | Select-Object ProcessName,Id,WorkingSet64,CPU | ConvertTo-Json -Compress"
        gpu_cmd = (
            "$g = Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine -ErrorAction SilentlyContinue | "
            "Where-Object { $_.UtilizationPercentage -gt 0 }; "
            "$g | Select-Object Name,UtilizationPercentage | ConvertTo-Json -Compress"
        )
        npu_cmd = (
            "(Get-Counter '\\NPU Engine(*)\\Utilization Percentage' -ErrorAction SilentlyContinue).CounterSamples | "
            "Measure-Object -Property CookedValue -Sum | Select-Object -ExpandProperty Sum"
        )
        with ThreadPoolExecutor(max_workers=3) as ex:
            f_ps = ex.submit(_ps_run, ps_cmd, 2.5)
            f_gpu = ex.submit(_ps_run, gpu_cmd, 2.0)
            f_npu = ex.submit(_ps_run, npu_cmd, 1.5)

        try:
            out = f_ps.result()
            procs = json.loads(out) if out.strip() else []
            if isinstance(procs, dict):
                procs = [procs]
        except Exception:
            procs = []

        # Query per-PID GPU % and total NPU % quickly (best-effort, non-fatal)
        gpu_by_pid = {}
        total_gpu = 0.0
        total_npu = 0.0
        try:
            gout = f_gpu.result()
            glist = json.loads(gout) if gout.strip() else []
            if isinstance(glist, dict):
                glist = [glist]
            for item in glist:
                name = str(item.get("Name", ""))
                util = float(item.get("UtilizationPercentage", 0) or 0)
                total_gpu += util
                if "pid_" in name:
                    try:
                        pid_str = name.split("pid_")[1].split("_")[0]
                        gpu_by_pid[int(pid_str)] = gpu_by_pid.get(int(pid_str), 0.0) + util
                    except Exception:
                        pass
        except Exception:
            pass

        try:
            nout = f_npu.result().strip()
            if nout:
                total_npu = round(min(100.0, float(nout)), 1)
        except Exception:
            total_npu = 0.0

        new_cpu_map = {}
        total_cpu = 0.0
        total_ram_mb = 0.0

        for p in procs:
            exe = f"{str(p.get('ProcessName', '')).lower()}.exe"
            if exe not in SOFTWARE_CATALOG:
                continue
            pid = int(p.get("Id", 0))
            mem_mb = round((float(p.get("WorkingSet64", 0) or 0)) / (1024 * 1024), 1)
            cpu_sec = float(p.get("CPU", 0) or 0)
            new_cpu_map[pid] = cpu_sec

            prev_sec = self._prev_cpu.get(pid)
            cpu_pct = 0.0
            if prev_sec is not None and cpu_sec >= prev_sec:
                cpu_pct = round(min(100.0, ((cpu_sec - prev_sec) / (dt * cpu_count)) * 100.0), 1)

            gpu_pct = round(min(100.0, gpu_by_pid.get(pid, 0.0)), 1)
            sw_name, category = SOFTWARE_CATALOG[exe]

            total_cpu += cpu_pct
            total_ram_mb += mem_mb

            raw_procs.append({"name": exe, "pid": pid, "mem": f"{mem_mb} MB", "running": True})
            grp = grouped.setdefault(sw_name, {
                "software": sw_name,
                "category": category,
                "instances": 0,
                "cpu_pct": 0.0,
                "ram_mb": 0.0,
                "gpu_pct": 0.0,
                "npu_pct": total_npu if "AI" in category or "Ollama" in sw_name else 0.0,
                "running": True,
            })
            grp["instances"] += 1
            grp["cpu_pct"] = round(grp["cpu_pct"] + cpu_pct, 1)
            grp["ram_mb"] = round(grp["ram_mb"] + mem_mb, 1)
            grp["gpu_pct"] = round(min(100.0, grp["gpu_pct"] + gpu_pct), 1)

        self._prev_cpu = new_cpu_map
        self._prev_ts = now

        # Include key EE tools as Idle if not currently running
        for exe, (sw_name, category) in SOFTWARE_CATALOG.items():
            if exe in {"matlab.exe", "ltspice.exe", "capture.exe", "kicad.exe", "acrobat.exe", "excel.exe"} and sw_name not in grouped:
                grouped[sw_name] = {
                    "software": sw_name,
                    "category": category,
                    "instances": 0,
                    "cpu_pct": 0.0,
                    "ram_mb": 0.0,
                    "gpu_pct": 0.0,
                    "npu_pct": 0.0,
                    "running": False,
                }

        software_list = sorted(grouped.values(), key=lambda x: (not x["running"], -x["ram_mb"]))
        result = {
            "summary": {
                "active_count": len(raw_procs),
                "cpu_pct": round(min(100.0, total_cpu), 1),
                "ram_mb": round(total_ram_mb, 1),
                "gpu_pct": round(min(100.0, total_gpu), 1),
                "npu_pct": total_npu,
            },
            "software": software_list,
            "processes": raw_procs,
        }
        self._bg_cache = (time.time(), result)
        return result

    def get_tokens(self) -> dict:
        if TOKEN_LOG_PATH.exists():
            try:
                return json.loads(TOKEN_LOG_PATH.read_text(encoding="utf-8"))
            except Exception:
                pass
        return {
            "limitTokens": 1000000,
            "usedTokens": 142500,
            "sessions": [
                {"task": "Workspace Scaffold & Analog_QA Migration", "model": "Gemini 4", "tokens": 68200, "date": "2026-12-13"},
                {"task": "Datasheet RAG + EE MCP Server + Evals", "model": "Gemini 4", "tokens": 74300, "date": "2026-12-13"},
            ],
        }

    def log_tokens(self, task: str, amount: int) -> dict:
        state = self.get_tokens()
        amt = max(0, int(amount))
        if task.strip() and amt > 0:
            state["usedTokens"] = int(state.get("usedTokens", 0)) + amt
            state.setdefault("sessions", []).insert(0, {
                "task": task.strip(),
                "model": "Manual Log",
                "tokens": amt,
                "date": datetime.date.today().isoformat(),
            })
            TOKEN_LOG_PATH.parent.mkdir(parents=True, exist_ok=True)
            TOKEN_LOG_PATH.write_text(json.dumps(state, indent=2), encoding="utf-8")
        return state

    def get_plugins_and_skills(self) -> list:
        items = []
        skills_dir = REPO_ROOT / ".ai" / "skills"
        if skills_dir.exists():
            for p in sorted(skills_dir.iterdir()):
                md = p / "SKILL.md"
                if p.is_dir() and md.exists():
                    items.append({"kind": "SKILL", "name": p.name, "path": str(md.relative_to(REPO_ROOT)).replace("\\", "/")})
        for kind, rel in [
            ("PLUGIN", ".claude-plugin/plugin.json"),
            ("MCP", ".mcp.json"),
            ("MCP SERVER", "10_AI_Agents_and_Automation/05_EE_MCP_Servers/ee_mcp_server.py"),
            ("RAG", "10_AI_Agents_and_Automation/03_Datasheet_and_IEEE_RAG/datasheet_rag_pipeline.py"),
            ("EVAL", "10_AI_Agents_and_Automation/06_Evals_and_Guardrails/eval_buck_golden.py"),
        ]:
            if (REPO_ROOT / rel).exists():
                items.append({"kind": kind, "name": Path(rel).name, "path": rel})
        return items

    def open_file(self, rel_path: str) -> dict:
        target = (REPO_ROOT / rel_path).resolve()
        if not str(target).startswith(str(REPO_ROOT.resolve())) or not target.exists():
            return {"ok": False, "error": f"Blocked or missing path: {rel_path}"}
        if target.suffix.lower() in BLOCKED_LAUNCH_EXTS:
            return {"ok": False, "error": f"Blocked by Security Guardrail: {target.suffix} execution is disabled from UI."}
        if target.suffix.lower() in SANDBOX_EXTS:
            return self._open_sandbox_window(target)
        os.startfile(str(target))
        return {"ok": True, "path": str(target)}

    def _open_sandbox_window(self, target: Path) -> dict:
        """Open an interactive sandbox in its own native PyWebView window (separate process)."""
        exe = Path(sys.executable)
        pythonw = exe.with_name("pythonw.exe")  # no console window on Windows
        runner = pythonw if pythonw.exists() else exe
        subprocess.Popen(
            [str(runner), str(REPO_ROOT / "ee_sandbox_window.py"), str(target)],
            cwd=str(REPO_ROOT),
            creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
        )
        return {"ok": True, "path": str(target), "window": "sandbox"}

    def open_folder(self, folder_name: str, project_name: str = "") -> dict:
        if folder_name == "00_Project_Management" or not project_name:
            target = (REPO_ROOT / folder_name).resolve()
        else:
            target = (PROJECTS_DIR / project_name / folder_name).resolve()
        if not str(target).startswith(str(REPO_ROOT.resolve())) or not target.exists():
            return {"ok": False, "error": f"Folder not found: {target}"}
        subprocess.Popen(["explorer.exe", str(target)])
        return {"ok": True, "path": str(target)}

    def get_evals_and_serving(self, project_name: str) -> dict:
        state_path = PROJECTS_DIR / project_name / "10_AI_Agents_and_Automation" / "evals_and_serving_state.json"
        if state_path.exists():
            try:
                return json.loads(state_path.read_text(encoding="utf-8"))
            except Exception:
                pass
        default_state = {
            "evals_08": [
                {"id": "8.01", "topic": "Golden Datasets", "ee_map": "Verified Buck, BMS & Flyback calculations", "done": True, "active": True},
                {"id": "8.02", "topic": "Deterministic Scoring", "ee_map": "Unit & equation checks (eval_buck_golden.py)", "done": True, "active": True},
                {"id": "8.03", "topic": "LLM-as-Judge", "ee_map": "Rubric scoring on datasheet citations", "done": False, "active": False},
                {"id": "8.04", "topic": "Judge Bias & Calibration", "ee_map": "Position/verbosity bias checks", "done": False, "active": False},
                {"id": "8.05", "topic": "Human Annotation", "ee_map": "Principal EE sign-off on edge cases", "done": False, "active": False},
                {"id": "8.06", "topic": "Significance Tests", "ee_map": "Paired bootstrap CI on prompt changes", "done": False, "active": False},
                {"id": "8.07", "topic": "Faithfulness & Recall", "ee_map": "Groundedness against 01_Datasheets PDFs", "done": False, "active": False},
                {"id": "8.08", "topic": "Evals in CI", "ee_map": "Automated pytest/promptfoo gate on PRs", "done": False, "active": False},
                {"id": "8.09", "topic": "OpenTelemetry Traces", "ee_map": "Step/tool latency & token spans", "done": False, "active": False},
                {"id": "8.10", "topic": "Arize Phoenix", "ee_map": "Local trace & embedding drift viewer", "done": False, "active": False},
                {"id": "8.11", "topic": "Ragas", "ee_map": "RAG context precision & recall metrics", "done": False, "active": False},
                {"id": "8.12", "topic": "DeepEval", "ee_map": "Pytest-style LLM unit assertions", "done": False, "active": False},
                {"id": "8.13", "topic": "Promptfoo", "ee_map": "CLI matrix evals across models/prompts", "done": False, "active": False},
                {"id": "8.14", "topic": "Experiment Tracking", "ee_map": "Versioned prompt + model + dataset runs", "done": False, "active": False},
                {"id": "8.15", "topic": "Regression Gates", "ee_map": "Block release if pass^k drops", "done": False, "active": False},
            ],
            "serving_10": [
                {"id": "10.01", "topic": "Fine-Tune vs RAG/Prompt", "ee_map": "Use RAG for datasheets, FT for netlist/style", "done": True},
                {"id": "10.02", "topic": "LoRA & QLoRA", "ee_map": "Low-rank adapters for 4GB-16GB GPUs", "done": False},
                {"id": "10.03", "topic": "PEFT", "ee_map": "Parameter-efficient adapter checkpoints", "done": False},
                {"id": "10.04", "topic": "TRL", "ee_map": "SFTTrainer & reward modeling pipelines", "done": False},
                {"id": "10.05", "topic": "DPO & GRPO Alignment", "ee_map": "Preference tuning on verified EE derivations", "done": False},
                {"id": "10.06", "topic": "Prefill vs Decode", "ee_map": "TTFT vs ITL latency for large datasheets", "done": False},
                {"id": "10.07", "topic": "4-Bit Quantization", "ee_map": "AWQ / GGUF / NF4 for local lab GPUs", "done": False},
                {"id": "10.08", "topic": "KV Cache Paging", "ee_map": "PagedAttention memory efficiency", "done": False},
                {"id": "10.09", "topic": "vLLM Serving", "ee_map": "High-throughput OpenAI-compatible endpoint", "done": False},
                {"id": "10.10", "topic": "p95 Load Testing", "ee_map": "Concurrency & tail-latency benchmarking", "done": False},
                {"id": "10.11", "topic": "Self-Host vs API", "ee_map": "Cost & IP privacy trade-off for schematics", "done": False},
                {"id": "10.12", "topic": "Semantic Cache Trap", "ee_map": "Avoid stale cache on different Vin/Vout specs", "done": False},
                {"id": "10.13", "topic": "Azure AI Foundry", "ee_map": "Managed enterprise model endpoints", "done": False},
                {"id": "10.14", "topic": "Azure AI Search", "ee_map": "Hybrid BM25 + vector index in cloud", "done": False},
                {"id": "10.15", "topic": "Local Ollama Serving", "ee_map": "Offline air-gapped lab inference", "done": False},
            ],
        }
        state_path.parent.mkdir(parents=True, exist_ok=True)
        state_path.write_text(json.dumps(default_state, indent=2), encoding="utf-8")
        return default_state

    def save_evals_and_serving(self, project_name: str, state: dict) -> dict:
        state_path = PROJECTS_DIR / project_name / "10_AI_Agents_and_Automation" / "evals_and_serving_state.json"
        state_path.parent.mkdir(parents=True, exist_ok=True)
        state_path.write_text(json.dumps(state, indent=2), encoding="utf-8")
        return state

    def get_project_plugins(self, project_name: str) -> list:
        """Return selectable EE MCP servers, agent skills, and plugins for the active project."""
        proj_ai_dir = PROJECTS_DIR / project_name / "10_AI_Agents_and_Automation"
        state_file = proj_ai_dir / "active_plugins.json"

        default_catalog = [
            {
                "id": "filesystem",
                "type": "Core MCP",
                "name": "Filesystem MCP Server",
                "command": "npx -y @modelcontextprotocol/server-filesystem .",
                "role": "Read/write project folders (01_ through 99_)",
                "enabled": True,
            },
            {
                "id": "matlab-mcp",
                "type": "EE MCP Server",
                "name": "MathWorks MATLAB / Simulink MCP",
                "command": "matlab-mcp-server.exe",
                "role": "Execute .m scripts, Simulink .slx sweeps & Bode plots",
                "enabled": True,
            },
            {
                "id": "kicad-mcp",
                "type": "EE MCP Server",
                "name": "KiCad EDA MCP Server",
                "command": "node ./10_AI_Agents_and_Automation/05_EE_MCP_Servers/KiCAD-MCP-Server/dist/index.js",
                "role": "Inspect schematics, run ERC/DRC & export BOMs",
                "enabled": True,
            },
            {
                "id": "ltspice-mcp",
                "type": "EE MCP Server",
                "name": "LTspice / PSpice Batch MCP",
                "command": "uvx ltspice-mcp",
                "role": "Run SPICE netlists & extract transient waveforms",
                "enabled": False,
            },
            {
                "id": "pymupdf-rag",
                "type": "RAG Plugin",
                "name": "PyMuPDF Datasheet & IEEE Parser",
                "command": "python 10_AI_Agents_and_Automation/03_Datasheet_and_IEEE_RAG/datasheet_rag_pipeline.py",
                "role": "Extract pinout tables & electrical specs from PDFs",
                "enabled": True,
            },
            {
                "id": "promptfoo-eval",
                "type": "Evals Plugin",
                "name": "Promptfoo & Ragas EE Evaluator",
                "command": "npx promptfoo eval",
                "role": "Run Golden Dataset deterministic scoring checks",
                "enabled": False,
            },
            {
                "id": "sandbox-skill",
                "type": "Shared Skill",
                "name": "Interactive CRO & IEEE Sandbox Skill",
                "command": ".ai/skills/interactive-sandbox-gen/SKILL.md",
                "role": "Generate standalone HTML/SVG oscilloscope & IEEE tools",
                "enabled": True,
            },
        ]

        if state_file.exists():
            try:
                return json.loads(state_file.read_text(encoding="utf-8"))
            except Exception:
                pass
        return default_catalog

    def save_project_plugins(self, project_name: str, plugins_list: list) -> dict:
        """Save selected plugins for the project and sync enabled MCP servers to .mcp.json."""
        proj_ai_dir = PROJECTS_DIR / project_name / "10_AI_Agents_and_Automation"
        proj_ai_dir.mkdir(parents=True, exist_ok=True)
        state_file = proj_ai_dir / "active_plugins.json"
        state_file.write_text(json.dumps(plugins_list, indent=2), encoding="utf-8")

        mcp_servers = {}
        for pl in plugins_list:
            if pl.get("enabled") and "MCP" in pl.get("type", ""):
                parts = pl["command"].split()
                if parts:
                    mcp_servers[pl["id"]] = {"command": parts[0], "args": parts[1:]}

        proj_mcp_path = PROJECTS_DIR / project_name / ".mcp.json"
        proj_mcp_path.write_text(json.dumps({"mcpServers": mcp_servers}, indent=2), encoding="utf-8")

        return {"ok": True, "enabledCount": sum(1 for p in plugins_list if p.get("enabled"))}

    def get_project_tokens(self, project_name: str) -> dict:
        """Return per-agent token breakdown and individual search/query token logs for the active project."""
        state_file = PROJECTS_DIR / project_name / "10_AI_Agents_and_Automation" / "agent_token_usage.json"

        default_state = {
            "limitTokens": 1000000,
            "agents": [
                "Claude Code",
                "Claude",
                "Google Antigravity",
                "Gemini CLI",
                "Cursor",
                "GitHub Copilot",
                "OpenAI Codex",
            ],
            "searches": [
                {
                    "timestamp": "2026-12-14 10:12",
                    "agent": "Claude Code",
                    "searchQuery": "Parse BQ76952 16S AFE register map & I2C CRC8",
                    "inputTokens": 42100,
                    "outputTokens": 6300,
                    "totalTokens": 48400,
                },
                {
                    "timestamp": "2026-12-14 10:25",
                    "agent": "Google Antigravity",
                    "searchQuery": "Build Dual-Channel CRO & 14-Parameter DSO Spec Table",
                    "inputTokens": 28400,
                    "outputTokens": 9800,
                    "totalTokens": 38200,
                },
                {
                    "timestamp": "2026-12-14 10:34",
                    "agent": "Cursor",
                    "searchQuery": "Refactor 2-RC ECM Simulink initialization script",
                    "inputTokens": 19500,
                    "outputTokens": 4900,
                    "totalTokens": 24400,
                },
                {
                    "timestamp": "2026-12-14 10:41",
                    "agent": "Gemini CLI",
                    "searchQuery": "Search IEEE 519 THD harmonic limits in 01_Datasheets",
                    "inputTokens": 24000,
                    "outputTokens": 7500,
                    "totalTokens": 31500,
                },
            ],
        }

        if state_file.exists():
            try:
                data = json.loads(state_file.read_text(encoding="utf-8"))
            except Exception:
                data = default_state
        else:
            data = default_state

        used_total = sum(s.get("totalTokens", 0) for s in data.get("searches", []))
        agent_summary = {ag: {"total": 0, "searches": 0, "input": 0, "output": 0} for ag in data.get("agents", [])}
        for s in data.get("searches", []):
            ag = s.get("agent", "Other")
            if ag not in agent_summary:
                agent_summary[ag] = {"total": 0, "searches": 0, "input": 0, "output": 0}
            agent_summary[ag]["total"] += s.get("totalTokens", 0)
            agent_summary[ag]["input"] += s.get("inputTokens", 0)
            agent_summary[ag]["output"] += s.get("outputTokens", 0)
            agent_summary[ag]["searches"] += 1

        data["usedTokens"] = used_total
        data["agentSummary"] = agent_summary
        return data

    def log_agent_search_tokens(
        self,
        project_name: str,
        agent_name: str,
        search_query: str,
        input_tokens: int,
        output_tokens: int,
        new_limit=None,
    ) -> dict:
        """Log a single search/prompt's input & output tokens under a specific Agentic AI tool."""
        data = self.get_project_tokens(project_name)
        if new_limit and int(new_limit) > 0:
            data["limitTokens"] = int(new_limit)

        in_tok = max(0, int(input_tokens or 0))
        out_tok = max(0, int(output_tokens or 0))
        tot_tok = in_tok + out_tok

        if tot_tok > 0:
            data["searches"].insert(0, {
                "timestamp": datetime.datetime.now().strftime("%Y-%m-%d %H:%M"),
                "agent": agent_name,
                "searchQuery": (search_query or "").strip() or "ECE Design Query",
                "inputTokens": in_tok,
                "outputTokens": out_tok,
                "totalTokens": tot_tok,
            })

        state_file = PROJECTS_DIR / project_name / "10_AI_Agents_and_Automation" / "agent_token_usage.json"
        state_file.parent.mkdir(parents=True, exist_ok=True)
        save_payload = {
            "limitTokens": data["limitTokens"],
            "agents": data["agents"],
            "searches": data["searches"],
        }
        state_file.write_text(json.dumps(save_payload, indent=2), encoding="utf-8")
        return self.get_project_tokens(project_name)

    def get_security_guardrails(self, project_name: str) -> dict:
        """Return 09/10 Security & Guardrails checklist and active system safety policies."""
        state_file = PROJECTS_DIR / project_name / "10_AI_Agents_and_Automation" / "security_guardrails_state.json"
        if state_file.exists():
            try:
                return json.loads(state_file.read_text(encoding="utf-8"))
            except Exception:
                pass
        default_state = {
            "policies": [
                {"name": "Workspace Boundary Lock", "status": "ENFORCED", "detail": "All file/folder APIs resolve strictly inside Research_and_Publication_for_ECE."},
                {"name": "Executable Launch Blocklist", "status": "ENFORCED", "detail": "Blocks .exe, .bat, .cmd, .ps1, .vbs, .hta, .msi, .reg from one-click launch."},
                {"name": "Manufacturing Rev* Protection", "status": "ENFORCED", "detail": "04_Manufacturing_Outputs/Rev*/ protected against automated agent edits."},
            ],
            "items": [
                {"id": "01", "topic": "OWASP LLM Top 10", "cat": "Audit", "detail": "Baseline threat model for EE RAG & MCP tools", "done": True},
                {"id": "02", "topic": "Prompt Injection", "cat": "Input", "detail": "Separate system instructions from user/datasheet text", "done": True},
                {"id": "03", "topic": "Indirect Injection", "cat": "Input", "detail": "Sanitize external PDFs & web-scraped app notes", "done": True},
                {"id": "04", "topic": "Lethal Trifecta", "cat": "Risk", "detail": "Prevent Private Data + Untrusted Input + External Egress", "done": True},
                {"id": "05", "topic": "Tool Composition Risk", "cat": "Risk", "detail": "Restrict chaining read-secrets -> network/shell tools", "done": False},
                {"id": "06", "topic": "Excessive Agency", "cat": "Risk", "detail": "Cap max_steps and disallow unrestricted shell tools", "done": True},
                {"id": "07", "topic": "Least Privilege", "cat": "Access", "detail": "Read-only 01_ datasheets; protect 04_Manufacturing_Outputs", "done": True},
                {"id": "08", "topic": "Sandboxing & Egress", "cat": "Access", "detail": "Isolate Python/SPICE runs and block unexpected outbound calls", "done": False},
                {"id": "09", "topic": "Human Approval Gates", "cat": "Control", "detail": "Require sign-off before schematic/PCB/BOM mutations", "done": True},
                {"id": "10", "topic": "Dual-LLM Pattern", "cat": "Defense", "detail": "Quarantine untrusted PDF parser from privileged planner", "done": False},
                {"id": "11", "topic": "PII in Traces", "cat": "Privacy", "detail": "Scrub emails, keys & serial numbers from OTel logs", "done": False},
                {"id": "12", "topic": "Presidio", "cat": "Privacy", "detail": "Automated PII/secret redaction before trace export", "done": False},
                {"id": "13", "topic": "Red Teaming", "cat": "Testing", "detail": "Adversarial injection & path-traversal test suite", "done": False},
                {"id": "14", "topic": "Attack Success Rate", "cat": "Metric", "detail": "Track ASR < 1% across promptfoo security suites", "done": False},
                {"id": "15", "topic": "EU AI Act", "cat": "Compliance", "detail": "Audit logs, human oversight & risk classification", "done": False},
            ],
        }
        state_file.parent.mkdir(parents=True, exist_ok=True)
        state_file.write_text(json.dumps(default_state, indent=2), encoding="utf-8")
        return default_state

    def save_security_guardrails(self, project_name: str, state: dict) -> dict:
        state_file = PROJECTS_DIR / project_name / "10_AI_Agents_and_Automation" / "security_guardrails_state.json"
        state_file.parent.mkdir(parents=True, exist_ok=True)
        state_file.write_text(json.dumps(state, indent=2), encoding="utf-8")
        return state

    # ---------------------------------------------------------------- RAG Lab
    def rag_status(self) -> dict:
        """Index size, sources and last eval result of the math and EE/PE RAGs."""
        import ee_rag_bridge
        return ee_rag_bridge.status()

    def rag_search(self, rag: str, query: str, k: int = 5, filter_value: str = "", kind: str = "",
                   with_answer: bool = False) -> dict:
        """Hybrid search (BM25 + dense, RRF); EE/PE hits carry formula/unit verification."""
        import ee_rag_bridge
        try:
            return ee_rag_bridge.search(rag, query, k, filter_value, kind, bool(with_answer))
        except Exception as exc:
            return {"ok": False, "error": f"{type(exc).__name__}: {exc}"}

    def rag_eval(self, rag: str) -> dict:
        """Run the RAG's eval_test.py benchmark and keep the result."""
        import ee_rag_bridge
        try:
            return ee_rag_bridge.run_eval(rag)
        except Exception as exc:
            return {"ok": False, "error": f"{type(exc).__name__}: {exc}"}

    def rag_open_source(self, rag: str, rel_path: str) -> dict:
        """Open the PDF / note a hit was cited from (data/ or an indexed external folder)."""
        import ee_rag_bridge
        try:
            target = ee_rag_bridge.resolve_source(rag, rel_path)
        except Exception as exc:
            return {"ok": False, "error": str(exc)}
        if target is None or not str(target).startswith(str(REPO_ROOT.resolve())):
            return {"ok": False, "error": f"Source not found: {rel_path}"}
        if target.suffix.lower() in BLOCKED_LAUNCH_EXTS:
            return {"ok": False, "error": "Blocked by Security Guardrail."}
        os.startfile(str(target))
        return {"ok": True, "path": str(target)}


if __name__ == "__main__":
    import webview  # imported here so ee_dashboard_server.py can reuse Api without PyWebView

    html_path = (REPO_ROOT / "EE_Project_Dashboard.html").as_uri()
    webview.create_window(
        "Research & Publication for ECE — Desktop Workbench",
        html_path,
        js_api=Api(),
        width=1360,
        height=860,
    )
    webview.start()
