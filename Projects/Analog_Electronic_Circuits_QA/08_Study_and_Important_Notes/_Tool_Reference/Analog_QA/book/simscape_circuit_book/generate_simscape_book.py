#!/usr/bin/env python3
"""Generate a MATLAB Simulink / Simscape Step-by-Step Circuit Book for each chapter.

Reads all `.slx` models in `../../simulations/models/`, extracts:
  - Solver & simulation configuration (`simulink/configSet0.json`)
  - Every block, its library SourceBlock, SourceType/ClassName, Mask metadata, and ALL parameters
  - Internal subsystems (`simulink/systems/system_*.xml`)
  - Input & stimulus details (`FromWorkspace`, sources, `Simulink-PS Converter`, plus `drive(...)` & sweeps from `make_waveforms*.m`)
  - All physical Simscape and Simulink signal connections (resolved from SID to block names & ports)
  - Question & topic metadata from `../../topics/chNN_*.md` and `../../simulations/make_waveforms*.m`
  - Existing waveform plots from `../../diagrams/waveforms/qN_K.png`

Outputs into `book/simscape_circuit_book/` (completely separate from existing `book/` files):
  - `README.md` and `index.html` (master index across all chapters)
  - One separate folder per chapter: `chNN_<slug>/`
      - `chNN_simscape_book.md`   (chapter-wide step-by-step book)
      - `chNN_simscape_book.html` (styled standalone HTML, print-ready)
      - `chNN_simscape_book.pdf`  (rendered via Edge/Chrome if available)
      - `models/<model_name>.md`  (one separate step-by-step file per .slx model)
"""
from __future__ import annotations

import argparse
import base64
import html
import json
import os
import re
import shutil
import subprocess
import zipfile
import xml.etree.ElementTree as ET
from dataclasses import dataclass, field
from pathlib import Path

HERE = Path(__file__).resolve().parent
BOOK_DIR = HERE.parent
ROOT = BOOK_DIR.parent
# 08 layout: final books go flat into 08/HTML and 08/PDF (shown on the dashboard); tool files
# (scripts, diagrams) live in 08/_Tool_Reference/Analog_QA; topic .md notes in 08/_Archive/Analog_QA/topics.
N8 = ROOT.parents[1]
HTML_DIR, PDF_DIR = N8 / "HTML", N8 / "PDF"  # chapter HTML + index.html / chapter PDF (flat)
TO_HTML, TO_PDF = "../../../../HTML/", "../../../../PDF/"  # README (tool) -> final
TO_TOOL = "../_Tool_Reference/Analog_QA/book/simscape_circuit_book/"  # index.html (in HTML/) -> tool
MODELS_DIR = ROOT / "simulations" / "models"
SIM_DIR = ROOT / "simulations"
TOPICS_DIR = ROOT.parents[1] / "_Archive" / ROOT.name / "topics"
WAVEFORMS_DIR = ROOT / "diagrams" / "waveforms"

CHAPTER_META = {
    1: ("ch01_foundations", "Chapter 1 — Foundations", "make_waveforms.m"),
    2: ("ch02_bipolar_transistors", "Chapter 2 — Bipolar Transistors", "make_waveforms_ch02.m"),
    3: ("ch03_field_effect_transistors", "Chapter 3 — Field-Effect Transistors", "make_waveforms_ch03.m"),
    4: ("ch04_operational_amplifiers", "Chapter 4 — Operational Amplifiers", "make_waveforms_ch04.m"),
    5: ("ch05_precision_circuits", "Chapter 5 — Precision Circuits", "make_waveforms_ch05.m"),
    6: ("ch06_filters", "Chapter 6 — Filters", "make_waveforms_ch06.m"),
    8: ("ch08_low_noise_techniques", "Chapter 8 — Low-Noise Techniques", "make_waveforms_ch08.m"),
    10: ("ch10_digital_logic", "Chapter 10 — Digital Logic", "make_waveforms_ch10.m"),
    11: ("ch11_programmable_logic_devices", "Chapter 11 — Programmable Logic Devices", "make_waveforms_ch11.m"),
    13: ("ch13_digital_meets_analog", "Chapter 13 — Digital Meets Analog", "make_waveforms_ch13.m"),
    14: ("ch14_computers_controllers_data_links", "Chapter 14 — Computers, Controllers, and Data Links", "make_waveforms_ch14.m"),
}

# Only skip pure canvas layout / visual styling / RTW codegen boilerplate
SKIP_PARAMS = {
    "Position", "ZOrder", "BackgroundColor", "ForegroundColor", "FontName", "FontSize",
    "DropShadow", "NamePlacement", "NameLocation", "ContentPreviewEnabled",
    "ShowName", "AttributesFormatString",
    "MaskDisplay", "MaskIconFrame", "MaskIconOpaque", "MaskIconRotate",
    "MaskPortRotate", "MaskIconUnits", "MaskSelfModifiable",
    "RTWMemSecFuncInitTerm", "RTWMemSecFuncExecute", "RTWMemSecDataConstants",
    "RTWMemSecDataInternal", "RTWMemSecDataParameters", "FixptAsFi",
    "MemSecPackage", "MemSecDataConstants", "MemSecDataIO", "MemSecDataInternal",
    "MemSecDataParameters", "MemSecFuncInitTerm", "MemSecFuncExecute",
    "SimscapeInstrumentationLogging", "SimscapeInstrumentationVariables",
    "SscBlockScalableBuild", "LogSimulationData",
}

INPUT_BLOCK_TYPES = {
    "FromWorkspace", "Constant", "Step", "Sin", "PulseGenerator",
    "DiscretePulseGenerator", "Clock", "DigitalClock", "Inport", "UniformRandomNumber",
    "RandomNumber", "RepeatingSequence", "SignalGenerator",
}


@dataclass
class BlockInfo:
    sid: str
    name: str
    block_type: str
    source_block: str
    source_type: str
    class_name: str
    mask_type: str
    mask_desc: str
    params: dict[str, str] = field(default_factory=dict)
    port_map: dict[str, str] = field(default_factory=dict)


@dataclass
class ConnectionInfo:
    kind: str  # "physical" | "signal"
    src: str
    dsts: list[str]


@dataclass
class SubsystemInfo:
    name: str
    blocks: list[BlockInfo]
    connections: list[ConnectionInfo]


@dataclass
class MatlabQuestionDetails:
    drives: list[tuple[str, str, str, str]] = field(default_factory=list)
    sweeps: list[str] = field(default_factory=list)


@dataclass
class ModelSpec:
    path: Path
    stem: str
    chapter: int
    question: int
    variant: str
    title: str
    topic: str
    matlab_file: str
    waveform_png: Path | None
    solver: dict[str, str]
    blocks: list[BlockInfo]
    connections: list[ConnectionInfo]
    subsystems: list[SubsystemInfo]
    ml_details: MatlabQuestionDetails


def parse_model_filename(name: str) -> tuple[int, int, str]:
    m = re.match(r"^q(\d+)_(\d+)_(.+)\.slx$", name)
    if not m:
        return (0, 0, name)
    return (int(m.group(1)), int(m.group(2)), m.group(3))


def load_topic_metadata(ch_num: int) -> dict[int, tuple[str, str]]:
    out: dict[int, tuple[str, str]] = {}
    files = list(TOPICS_DIR.glob(f"ch{ch_num:02d}_*.md"))
    if not files:
        return out
    text = files[0].read_text(encoding="utf-8", errors="replace")
    cur_topic = ""
    for line in text.splitlines():
        mt = re.match(r"^##\s+(T\d+\.\d+\s+.+)$", line)
        if mt:
            cur_topic = mt.group(1).strip()
            continue
        mq = re.match(r"^##\s+Question\s+(\d+):\s+(.+)$", line)
        if mq:
            out[int(mq.group(1))] = (cur_topic, mq.group(2).strip())
    return out


def load_matlab_metadata(matlab_file: str) -> tuple[dict[int, str], dict[int, MatlabQuestionDetails]]:
    titles: dict[int, str] = {}
    details: dict[int, MatlabQuestionDetails] = {}
    p = SIM_DIR / matlab_file
    if not p.exists():
        return titles, details
    text = p.read_text(encoding="utf-8", errors="replace")

    for m in re.finditer(r"%\s*Q(\d+)\.(\d+)\s+([^\r\n]+)", text):
        qnum = int(m.group(2))
        if qnum not in titles:
            titles[qnum] = m.group(3).strip()

    fn_matches = list(re.finditer(r"^function\s+q(\d+)\s*\(cfg\)", text, re.M))
    for i, fm in enumerate(fn_matches):
        qnum = int(fm.group(1))
        start = fm.start()
        end = fn_matches[i + 1].start() if i + 1 < len(fn_matches) else len(text)
        body = text[start:end]

        qd = MatlabQuestionDetails()
        for dm in re.finditer(
            r"drive\s*\(\s*m\s*,\s*'([^']+)'\s*,\s*'([^']+)'\s*,\s*(.+?)\s*,\s*'([^']*)'\s*\)",
            body,
            re.S,
        ):
            var_name = dm.group(1).strip()
            target = dm.group(2).strip()
            expr = re.sub(r"\s+", " ", dm.group(3).strip())
            if len(expr) > 120:
                expr = expr[:117] + "..."
            unit = dm.group(4).strip()
            qd.drives.append((var_name, target, expr, unit))

        # Match set_param([m '/Block'], 'Param', val); handling nested parens in val
        for sm in re.finditer(
            r"set_param\s*\(\s*\[\s*m\s*'(/[^']+)'\s*\]\s*,\s*'([^']+)'\s*,\s*([^;\r\n]+)\)\s*;",
            body,
        ):
            blk = sm.group(1).lstrip("/")
            prm = sm.group(2)
            val = re.sub(r"\s+", " ", sm.group(3).strip())
            entry = f"`{blk}.{prm}` = `{val}`"
            if entry not in qd.sweeps:
                qd.sweeps.append(entry)

        details[qnum] = qd

    return titles, details


def extract_solver_settings(z: zipfile.ZipFile) -> dict[str, str]:
    wanted = {"SolverName", "Solver", "StopTime", "StartTime", "MaxStep", "RelTol", "AbsTol"}
    found: dict[str, str] = {}
    if "simulink/configSet0.json" not in z.namelist():
        return found
    try:
        cfg = json.loads(z.read("simulink/configSet0.json").decode("utf-8"))
    except Exception:
        return found

    def walk(obj):
        if isinstance(obj, dict):
            for k, v in obj.items():
                if k in wanted and isinstance(v, (str, int, float)):
                    found[k] = str(v)
                walk(v)
        elif isinstance(obj, list):
            for item in obj:
                walk(item)

    walk(cfg)
    return found


def clean_params(raw_params: dict[str, str]) -> dict[str, str]:
    cleaned: dict[str, str] = {}
    units = {k[:-5]: v for k, v in raw_params.items() if k.endswith("_unit")}
    for k, v in raw_params.items():
        if k in SKIP_PARAMS:
            continue
        if k.endswith("_unit"):
            continue
        if k.endswith(("_conf", "_nominal_specify", "_nominal_value", "_nominal_unit")):
            continue
        if k.endswith("_specify") and v == "off":
            continue
        if k.endswith("_priority") and v == "None":
            continue
        if not v or v in ("None", "[]", "Inherit from model", "Inherit: auto", "Auto"):
            continue
        if k in units and units[k]:
            cleaned[k] = f"{v} {units[k]}"
        else:
            cleaned[k] = v
    return cleaned


def parse_system_xml(xml_bytes: bytes) -> tuple[list[BlockInfo], list[ConnectionInfo]]:
    root = ET.fromstring(xml_bytes)
    blocks: list[BlockInfo] = []
    by_sid: dict[str, BlockInfo] = {}

    for b in root.findall("Block"):
        sid = b.attrib.get("SID", "")
        name = b.attrib.get("Name", f"Block_{sid}")
        btype = b.attrib.get("BlockType", "")
        src_block = ""
        src_type = ""
        class_name = ""
        mask_type = ""
        mask_desc = ""
        raw_params: dict[str, str] = {}
        port_map: dict[str, str] = {}

        for p in b.findall("P"):
            pname = p.attrib.get("Name", "")
            pval = (p.text or "").strip()
            if pname == "SourceBlock":
                src_block = pval
            elif pname == "SourceType":
                src_type = pval
            elif pname == "MaskType":
                mask_type = pval
            elif pname == "MaskDescription":
                mask_desc = pval
            else:
                raw_params[pname] = pval

        inst = b.find("InstanceData")
        if inst is not None:
            for p in inst.findall("P"):
                pname = p.attrib.get("Name", "")
                pval = (p.text or "").strip()
                if pname == "ClassName":
                    class_name = pval
                else:
                    raw_params[pname] = pval

        pprops = b.find("PortProperties")
        if pprops is not None:
            for port in pprops.findall("Port"):
                ptype = port.attrib.get("Type", "")
                pidx = port.attrib.get("Index", "")
                pid_el = port.find("P[@Name='PortId']")
                if pid_el is not None and pid_el.text:
                    port_map[f"{ptype}:{pidx}"] = pid_el.text.strip()

        info = BlockInfo(
            sid=sid,
            name=name,
            block_type=btype,
            source_block=src_block or btype,
            source_type=src_type or mask_type or btype,
            class_name=class_name,
            mask_type=mask_type,
            mask_desc=mask_desc,
            params=clean_params(raw_params),
            port_map=port_map,
        )
        blocks.append(info)
        if sid:
            by_sid[sid] = info

    def fmt_endpoint(ep: str) -> str:
        if "#" not in ep:
            return ep
        sid, port_tok = ep.split("#", 1)
        blk = by_sid.get(sid)
        if not blk:
            return ep
        friendly = blk.port_map.get(port_tok, port_tok)
        return f"{blk.name} [{friendly}]"

    def collect_dsts(el: ET.Element) -> list[str]:
        dsts: list[str] = []
        for p in el.findall("P[@Name='Dst']"):
            if p.text:
                dsts.append(fmt_endpoint(p.text.strip()))
        for br in el.findall("Branch"):
            dsts.extend(collect_dsts(br))
        return dsts

    connections: list[ConnectionInfo] = []
    for line in root.findall("Line"):
        kind = "physical" if line.attrib.get("LineType") == "Connection" else "signal"
        src_el = line.find("P[@Name='Src']")
        if src_el is None or not src_el.text:
            continue
        src = fmt_endpoint(src_el.text.strip())
        dsts = collect_dsts(line)
        if dsts:
            connections.append(ConnectionInfo(kind=kind, src=src, dsts=dsts))

    return blocks, connections


def is_input_block(b: BlockInfo) -> bool:
    if b.block_type in INPUT_BLOCK_TYPES:
        return True
    sb = b.source_block.lower()
    return any(
        k in sb
        for k in (
            "/sources/",
            "electrical sources/",
            "simulink-ps converter",
            "fromworkspace",
            "controlled voltage",
            "controlled current",
        )
    )


def parse_slx(
    slx_path: Path,
    topic_meta: dict[int, tuple[str, str]],
    ml_titles: dict[int, str],
    ml_details_map: dict[int, MatlabQuestionDetails],
    matlab_file: str,
) -> ModelSpec:
    ch, qnum, variant = parse_model_filename(slx_path.name)
    topic, qtitle = topic_meta.get(qnum, ("", ""))
    if not qtitle:
        qtitle = ml_titles.get(qnum, variant.replace("_", " ").title())

    wf = WAVEFORMS_DIR / f"q{ch}_{qnum}.png"
    waveform_png = wf if wf.exists() else None

    with zipfile.ZipFile(slx_path, "r") as z:
        solver = extract_solver_settings(z)
        names = z.namelist()
        blocks: list[BlockInfo] = []
        connections: list[ConnectionInfo] = []
        if "simulink/systems/system_root.xml" in names:
            blocks, connections = parse_system_xml(z.read("simulink/systems/system_root.xml"))

        sub_names = sorted(
            n for n in names
            if n.startswith("simulink/systems/system_") and n.endswith(".xml") and n != "simulink/systems/system_root.xml"
        )
        subsystems: list[SubsystemInfo] = []
        for sn in sub_names:
            sb, sc = parse_system_xml(z.read(sn))
            subsystems.append(SubsystemInfo(name=Path(sn).stem, blocks=sb, connections=sc))

    return ModelSpec(
        path=slx_path,
        stem=slx_path.stem,
        chapter=ch,
        question=qnum,
        variant=variant,
        title=qtitle,
        topic=topic,
        matlab_file=matlab_file,
        waveform_png=waveform_png,
        solver=solver,
        blocks=blocks,
        connections=connections,
        subsystems=subsystems,
        ml_details=ml_details_map.get(qnum, MatlabQuestionDetails()),
    )


def esc_md(s: str) -> str:
    return s.replace("\n", " ").replace("|", "\\|")


def render_model_markdown(m: ModelSpec, rel_prefix: str) -> str:
    lines: list[str] = []
    lines.append(f"# Q{m.chapter}.{m.question} — {m.stem}")
    lines.append("")
    if m.topic:
        lines.append(f"- **Topic:** {m.topic}")
    lines.append(f"- **Circuit / Question:** {m.title}")
    lines.append(f"- **Simulink Model File:** [`{m.path.name}`]({rel_prefix}simulations/models/{m.path.name})")
    lines.append(f"- **MATLAB Builder Script:** [`{m.matlab_file}`]({rel_prefix}simulations/{m.matlab_file}) (`q{m.question}`)")
    if m.waveform_png:
        lines.append(f"- **Reference Waveform:** [`{m.waveform_png.name}`]({rel_prefix}diagrams/waveforms/{m.waveform_png.name})")
    lines.append("")

    # Step 1: Solver
    lines.append("## Step 1: Create Model & Configure Solver")
    lines.append("")
    lines.append("Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:")
    lines.append("")
    if m.solver:
        lines.append("| Setting | Value |")
        lines.append("|---|---|")
        for k in ("SolverName", "Solver", "StartTime", "StopTime", "MaxStep", "RelTol", "AbsTol"):
            if k in m.solver:
                lines.append(f"| `{k}` | `{m.solver[k]}` |")
    else:
        lines.append("- Use default variable-step Simscape solver (`ode23t` / `daessc`).")
    lines.append("")

    # Step 2: Input & Stimulus Details
    lines.append("## Step 2: Input & Stimulus Details")
    lines.append("")
    in_blocks = [b for b in m.blocks if is_input_block(b)]
    if in_blocks:
        lines.append("### Model Input & Source Blocks")
        lines.append("")
        lines.append("| Input / Source Block | Mask / Type | Parameter | Value |")
        lines.append("|---|---|---|---|")
        for b in in_blocks:
            bname = esc_md(b.name)
            stype = esc_md(b.class_name or b.source_type)
            if b.params:
                for pk, pv in b.params.items():
                    lines.append(f"| `{bname}` | `{stype}` | `{esc_md(pk)}` | `{esc_md(pv)}` |")
            else:
                lines.append(f"| `{bname}` | `{stype}` | *(default)* | — |")
        lines.append("")
    if m.ml_details.drives:
        lines.append("### MATLAB Workspace Input Waveforms (`drive`)")
        lines.append("")
        lines.append("| Signal / Variable | Driven Port | Time-Value Waveform | Unit |")
        lines.append("|---|---|---|---|")
        for var, tgt, expr, unit in m.ml_details.drives:
            u = unit if unit else "1"
            lines.append(f"| `u_{var}` | `{tgt}` | `{esc_md(expr)}` | `{u}` |")
        lines.append("")
    if m.ml_details.sweeps:
        lines.append("### Parameter Sweeps / Variants in Script")
        lines.append("")
        for sw in m.ml_details.sweeps:
            lines.append(f"- {sw}")
        lines.append("")
    if not in_blocks and not m.ml_details.drives and not m.ml_details.sweeps:
        lines.append("*No external time-varying input drivers; circuit is driven by initial conditions or internal sources.*")
        lines.append("")

    # Step 3: Neatly Arranged Block Inventory + Full Mask & Parameter Tables
    lines.append("## Step 3: Block Inventory & Full Mask Parameter Tables")
    lines.append("")
    lines.append(f"### 3A. Block Inventory ({len(m.blocks)} blocks)")
    lines.append("")
    if m.blocks:
        lines.append("| # | Block Name | Mask / Type | Library Path | Ports |")
        lines.append("|---|---|---|---|---|")
        for idx, b in enumerate(m.blocks, 1):
            mtype = esc_md(b.class_name or b.source_type)
            ports = ", ".join(f"`{v}`" for v in b.port_map.values()) if b.port_map else "—"
            lines.append(f"| {idx} | `{esc_md(b.name)}` | `{mtype}` | `{esc_md(b.source_block)}` | {ports} |")
        lines.append("")

        lines.append("### 3B. Detailed Mask & Block Parameters (Per Block)")
        lines.append("")
        for idx, b in enumerate(m.blocks, 1):
            mtype = esc_md(b.class_name or b.source_type)
            lines.append(f"#### {idx}. `{esc_md(b.name)}` — `{mtype}`")
            lines.append(f"- **Library Path:** `{esc_md(b.source_block)}`")
            if b.mask_type:
                lines.append(f"- **Mask Type:** `{esc_md(b.mask_type)}`")
            if b.mask_desc:
                lines.append(f"- **Mask Description:** {esc_md(b.mask_desc)}")
            if b.params:
                lines.append("")
                lines.append("| Mask / Block Parameter | Value |")
                lines.append("|---|---|")
                for pk, pv in b.params.items():
                    lines.append(f"| `{esc_md(pk)}` | `{esc_md(pv)}` |")
            else:
                lines.append("- **Parameters:** Default (no custom parameters)")
            lines.append("")

    if m.subsystems:
        lines.append("### 3C. Internal Subsystem Details")
        lines.append("")
        for sub in m.subsystems:
            lines.append(f"#### Subsystem `{sub.name}` ({len(sub.blocks)} blocks)")
            lines.append("")
            for idx, b in enumerate(sub.blocks, 1):
                mtype = esc_md(b.class_name or b.source_type)
                lines.append(f"**{idx}. `{esc_md(b.name)}` (`{mtype}`)**")
                if b.params:
                    lines.append("")
                    lines.append("| Parameter | Value |")
                    lines.append("|---|---|")
                    for pk, pv in b.params.items():
                        lines.append(f"| `{esc_md(pk)}` | `{esc_md(pv)}` |")
                else:
                    lines.append(" — Default parameters")
                lines.append("")

    # Step 4: Connections
    lines.append("## Step 4: Wire Physical & Signal Connections")
    lines.append("")
    phys = [c for c in m.connections if c.kind == "physical"]
    sigs = [c for c in m.connections if c.kind == "signal"]
    if phys:
        lines.append("### Physical Network (Simscape) Connections")
        lines.append("")
        for i, c in enumerate(phys, 1):
            dst_str = ", ".join(f"`{d}`" for d in c.dsts)
            lines.append(f"{i}. Connect `{c.src}` ↔ {dst_str}")
        lines.append("")
    if sigs:
        lines.append("### Signal (Simulink) Connections")
        lines.append("")
        for i, c in enumerate(sigs, 1):
            dst_str = ", ".join(f"`{d}`" for d in c.dsts)
            lines.append(f"{i}. Route `{c.src}` → {dst_str}")
        lines.append("")
    if not phys and not sigs:
        lines.append("*No top-level connections extracted.*")
        lines.append("")

    # Step 5: Run
    lines.append("## Step 5: Run Simulation & Verify Output")
    lines.append("")
    lines.append("```matlab")
    lines.append(f"open_system('simulations/models/{m.path.name}');")
    lines.append(f"out = sim('{m.stem}');")
    lines.append("```")
    lines.append("")
    if m.waveform_png:
        lines.append(f"![Waveform for {m.stem}]({rel_prefix}diagrams/waveforms/{m.waveform_png.name})")
        lines.append("")

    return "\n".join(lines)


def img_to_data_uri(png_path: Path) -> str:
    return f"data:image/png;base64,{base64.b64encode(png_path.read_bytes()).decode('ascii')}"


def render_chapter_html(ch_num: int, ch_title: str, models: list[ModelSpec], embed_images: bool = True) -> str:
    parts: list[str] = []
    parts.append(f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{html.escape(ch_title)} — MATLAB Simulink/Simscape Step-by-Step Circuit Book</title>
<style>
  @page {{ size: A4; margin: 14mm 12mm 16mm 12mm; }}
  * {{ box-sizing: border-box; }}
  body {{
    font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
    color: #1e293b;
    line-height: 1.42;
    max-width: 1040px;
    margin: 0 auto;
    padding: 20px 18px;
    background: #ffffff;
    font-size: 9.8pt;
  }}
  .cover {{ border-bottom: 3px solid #0f4c81; padding-bottom: 14px; margin-bottom: 22px; }}
  .cover .eyebrow {{ text-transform: uppercase; letter-spacing: 0.08em; font-size: 8.5pt; color: #0f4c81; font-weight: 700; }}
  .cover h1 {{ margin: 6px 0 4px 0; font-size: 21pt; color: #0f172a; }}
  .cover p {{ margin: 3px 0; color: #475569; }}
  .toc {{ background: #f8fafc; border: 1px solid #cbd5e1; border-radius: 6px; padding: 14px 18px; margin-bottom: 26px; page-break-after: always; }}
  .toc h2 {{ margin-top: 0; font-size: 13pt; color: #0f4c81; }}
  .toc ol {{ margin: 0; padding-left: 20px; columns: 2; column-gap: 24px; font-size: 9pt; }}
  .toc li {{ margin-bottom: 4px; break-inside: avoid; }}
  .toc a {{ color: #0f4c81; text-decoration: none; }}
  .model-card {{ page-break-before: always; border-top: 2px solid #e2e8f0; padding-top: 12px; margin-bottom: 24px; }}
  .model-card:first-of-type {{ page-break-before: auto; }}
  .model-header {{ background: #f1f5f9; border-left: 4px solid #0f4c81; padding: 9px 13px; margin-bottom: 12px; }}
  .model-header .qbadge {{ font-size: 8.5pt; font-weight: 700; color: #0f4c81; text-transform: uppercase; }}
  .model-header h2 {{ margin: 2px 0 4px 0; font-size: 13.5pt; color: #0f172a; }}
  .meta-row {{ font-size: 8.8pt; color: #475569; }}
  h3 {{ font-size: 10.5pt; color: #0f4c81; margin: 13px 0 6px 0; border-bottom: 1px solid #e2e8f0; padding-bottom: 2px; }}
  h4 {{ font-size: 9.2pt; color: #334155; margin: 8px 0 4px 0; }}
  table {{ width: 100%; border-collapse: collapse; margin: 5px 0 10px 0; font-size: 8pt; }}
  th, td {{ border: 1px solid #cbd5e1; padding: 4px 6px; text-align: left; vertical-align: top; word-break: break-word; }}
  th {{ background: #f8fafc; font-weight: 600; color: #0f172a; }}
  .mask-grid {{
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 10px;
    margin: 6px 0 12px 0;
  }}
  .mask-card {{
    border: 1px solid #cbd5e1;
    border-radius: 5px;
    overflow: hidden;
    break-inside: avoid;
    page-break-inside: avoid;
    background: #ffffff;
  }}
  .mask-card.wide {{ grid-column: span 2; }}
  .mask-card-hdr {{
    background: #eef4fa;
    border-bottom: 1px solid #cbd5e1;
    padding: 5px 8px;
    font-size: 8.4pt;
    font-weight: 600;
    color: #0f172a;
  }}
  .mask-card-sub {{
    font-size: 7.4pt;
    color: #475569;
    font-weight: 400;
    margin-top: 1px;
  }}
  .mask-card table {{ margin: 0; border: none; font-size: 7.7pt; }}
  .mask-card th, .mask-card td {{ border-left: none; border-right: none; padding: 3px 7px; }}
  .mask-card tr:last-child td {{ border-bottom: none; }}
  code {{ font-family: Consolas, 'Cascadia Code', monospace; font-size: 7.9pt; background: #f1f5f9; padding: 1px 3px; border-radius: 3px; }}
  pre {{ background: #0f172a; color: #e2e8f0; padding: 9px 11px; border-radius: 5px; font-family: Consolas, monospace; font-size: 8.3pt; overflow-x: auto; }}
  .conn-list {{ margin: 5px 0 9px 0; padding-left: 20px; font-size: 8.5pt; }}
  .conn-list li {{ margin-bottom: 2px; }}
  .wf-box {{ text-align: center; margin-top: 8px; page-break-inside: avoid; }}
  .wf-box img {{ max-width: 100%; max-height: 350px; border: 1px solid #cbd5e1; border-radius: 4px; }}
</style>
</head>
<body>
<div class="cover">
  <div class="eyebrow">MATLAB Simulink / Simscape Step-by-Step Circuit Book</div>
  <h1>{html.escape(ch_title)}</h1>
  <p>Total Simulink/Simscape Models in Chapter: <strong>{len(models)}</strong> &bull; Neatly Arranged Block &amp; Mask Tables + Input Details</p>
  <p>Source Models: <code>simulations/models/q{ch_num}_*.slx</code></p>
</div>
<div class="toc">
  <h2>Chapter Contents</h2>
  <ol>
""")
    for m in models:
        parts.append(f'    <li><a href="#{html.escape(m.stem)}"><strong>Q{m.chapter}.{m.question}</strong> — {html.escape(m.stem)}</a></li>\n')
    parts.append("  </ol>\n</div>\n")

    seen_wf: set[int] = set()
    for m in models:
        parts.append(f'<section class="model-card" id="{html.escape(m.stem)}">\n')
        parts.append('  <div class="model-header">\n')
        topic_str = f" &bull; {html.escape(m.topic)}" if m.topic else ""
        parts.append(f'    <div class="qbadge">Question {m.chapter}.{m.question}{topic_str}</div>\n')
        parts.append(f'    <h2>{html.escape(m.title)}</h2>\n')
        parts.append(f'    <div class="meta-row">Model: <code>{html.escape(m.path.name)}</code> &bull; Script: <code>{html.escape(m.matlab_file)}</code> (<code>q{m.question}</code>)</div>\n')
        parts.append('  </div>\n')

        # Step 1: Solver
        parts.append('  <h3>Step 1: Create Model &amp; Configure Solver</h3>\n')
        if m.solver:
            parts.append('  <table><tr><th>Setting</th><th>Value</th></tr>\n')
            for k in ("SolverName", "Solver", "StartTime", "StopTime", "MaxStep", "RelTol", "AbsTol"):
                if k in m.solver:
                    parts.append(f'    <tr><td><code>{html.escape(k)}</code></td><td><code>{html.escape(m.solver[k])}</code></td></tr>\n')
            parts.append('  </table>\n')
        else:
            parts.append('  <p>Use default variable-step Simscape solver (<code>ode23t</code>).</p>\n')

        # Step 2: Input & Stimulus Details
        parts.append('  <h3>Step 2: Input &amp; Stimulus Details</h3>\n')
        in_blocks = [b for b in m.blocks if is_input_block(b)]
        if in_blocks:
            parts.append('  <h4>Model Input &amp; Source Blocks</h4>\n')
            parts.append('  <table><tr><th>Input / Source Block</th><th>Mask / Type</th><th>Parameter</th><th>Value</th></tr>\n')
            for b in in_blocks:
                stype = b.class_name or b.source_type
                if b.params:
                    items = list(b.params.items())
                    for j, (pk, pv) in enumerate(items):
                        if j == 0:
                            parts.append(
                                f'    <tr><td rowspan="{len(items)}"><code>{html.escape(b.name)}</code></td>'
                                f'<td rowspan="{len(items)}"><code>{html.escape(stype)}</code></td>'
                                f'<td><code>{html.escape(pk)}</code></td><td><code>{html.escape(pv)}</code></td></tr>\n'
                            )
                        else:
                            parts.append(f'    <tr><td><code>{html.escape(pk)}</code></td><td><code>{html.escape(pv)}</code></td></tr>\n')
                else:
                    parts.append(
                        f'    <tr><td><code>{html.escape(b.name)}</code></td>'
                        f'<td><code>{html.escape(stype)}</code></td><td><em>default</em></td><td>&mdash;</td></tr>\n'
                    )
            parts.append('  </table>\n')
        if m.ml_details.drives:
            parts.append('  <h4>MATLAB Workspace Input Waveforms (<code>drive</code>)</h4>\n')
            parts.append('  <table><tr><th>Signal / Variable</th><th>Driven Port</th><th>Time-Value Waveform</th><th>Unit</th></tr>\n')
            for var, tgt, expr, unit in m.ml_details.drives:
                u = unit if unit else "1"
                parts.append(
                    f'    <tr><td><code>u_{html.escape(var)}</code></td>'
                    f'<td><code>{html.escape(tgt)}</code></td>'
                    f'<td><code>{html.escape(expr)}</code></td>'
                    f'<td><code>{html.escape(u)}</code></td></tr>\n'
                )
            parts.append('  </table>\n')
        if m.ml_details.sweeps:
            parts.append('  <h4>Parameter Sweeps / Variants in Script</h4>\n  <ul class="conn-list">\n')
            for sw in m.ml_details.sweeps:
                parts.append(f'    <li><code>{html.escape(sw.replace("`", ""))}</code></li>\n')
            parts.append('  </ul>\n')
        if not in_blocks and not m.ml_details.drives and not m.ml_details.sweeps:
            parts.append('  <p><em>No external time-varying input drivers; circuit is driven by initial conditions or internal sources.</em></p>\n')

        # Step 3: Block Inventory + Neatly Arranged Mask Parameter Cards
        parts.append(f'  <h3>Step 3: Block Inventory &amp; Full Mask Parameter Tables ({len(m.blocks)} blocks)</h3>\n')
        if m.blocks:
            parts.append('  <h4>3A. Block Inventory</h4>\n')
            parts.append('  <table><tr><th>#</th><th>Block Name</th><th>Mask / Type</th><th>Library Path</th><th>Ports</th></tr>\n')
            for idx, b in enumerate(m.blocks, 1):
                mtype = b.class_name or b.source_type
                ports = ", ".join(f"<code>{html.escape(v)}</code>" for v in b.port_map.values()) if b.port_map else "&mdash;"
                parts.append(
                    f'    <tr><td>{idx}</td><td><code>{html.escape(b.name)}</code></td>'
                    f'<td><code>{html.escape(mtype)}</code></td>'
                    f'<td><code>{html.escape(b.source_block)}</code></td>'
                    f'<td>{ports}</td></tr>\n'
                )
            parts.append('  </table>\n')

            parts.append('  <h4>3B. Detailed Mask &amp; Block Parameters (Per Block)</h4>\n')
            parts.append('  <div class="mask-grid">\n')
            for idx, b in enumerate(m.blocks, 1):
                mtype = b.class_name or b.source_type
                wide_cls = " wide" if len(b.params) > 10 else ""
                parts.append(f'    <div class="mask-card{wide_cls}">\n')
                parts.append('      <div class="mask-card-hdr">\n')
                parts.append(f'        {idx}. <code>{html.escape(b.name)}</code> &mdash; <code>{html.escape(mtype)}</code>\n')
                parts.append(f'        <div class="mask-card-sub">{html.escape(b.source_block)}</div>\n')
                parts.append('      </div>\n')
                if b.params:
                    parts.append('      <table><tr><th>Parameter</th><th>Value</th></tr>\n')
                    for pk, pv in b.params.items():
                        parts.append(f'        <tr><td><code>{html.escape(pk)}</code></td><td><code>{html.escape(pv)}</code></td></tr>\n')
                    parts.append('      </table>\n')
                else:
                    parts.append('      <table><tr><td><em>Default parameters</em></td></tr></table>\n')
                parts.append('    </div>\n')
            parts.append('  </div>\n')

        for sub in m.subsystems:
            parts.append(f'  <h4>3C. Internal Subsystem: <code>{html.escape(sub.name)}</code> ({len(sub.blocks)} blocks)</h4>\n')
            parts.append('  <div class="mask-grid">\n')
            for idx, b in enumerate(sub.blocks, 1):
                mtype = b.class_name or b.source_type
                parts.append('    <div class="mask-card">\n')
                parts.append(f'      <div class="mask-card-hdr">{idx}. <code>{html.escape(b.name)}</code> &mdash; <code>{html.escape(mtype)}</code></div>\n')
                if b.params:
                    parts.append('      <table><tr><th>Parameter</th><th>Value</th></tr>\n')
                    for pk, pv in b.params.items():
                        parts.append(f'        <tr><td><code>{html.escape(pk)}</code></td><td><code>{html.escape(pv)}</code></td></tr>\n')
                    parts.append('      </table>\n')
                else:
                    parts.append('      <table><tr><td><em>Default parameters</em></td></tr></table>\n')
                parts.append('    </div>\n')
            parts.append('  </div>\n')

        # Step 4: Connections
        parts.append('  <h3>Step 4: Wire Physical &amp; Signal Connections</h3>\n')
        phys = [c for c in m.connections if c.kind == "physical"]
        sigs = [c for c in m.connections if c.kind == "signal"]
        if phys:
            parts.append('  <p><strong>Physical (Simscape) Connections:</strong></p>\n  <ol class="conn-list">\n')
            for c in phys:
                dsts = ", ".join(f"<code>{html.escape(d)}</code>" for d in c.dsts)
                parts.append(f'    <li><code>{html.escape(c.src)}</code> &harr; {dsts}</li>\n')
            parts.append('  </ol>\n')
        if sigs:
            parts.append('  <p><strong>Signal (Simulink) Connections:</strong></p>\n  <ol class="conn-list">\n')
            for c in sigs:
                dsts = ", ".join(f"<code>{html.escape(d)}</code>" for d in c.dsts)
                parts.append(f'    <li><code>{html.escape(c.src)}</code> &rarr; {dsts}</li>\n')
            parts.append('  </ol>\n')

        # Step 5: Run
        parts.append('  <h3>Step 5: Run Simulation &amp; Inspect Waveform</h3>\n')
        parts.append(f'  <pre>open_system(\'simulations/models/{html.escape(m.path.name)}\');\nout = sim(\'{html.escape(m.stem)}\');</pre>\n')
        if m.waveform_png and m.question not in seen_wf:
            seen_wf.add(m.question)
            src_uri = img_to_data_uri(m.waveform_png) if embed_images else f"../_Tool_Reference/Analog_QA/diagrams/waveforms/{m.waveform_png.name}"
            parts.append(f'  <div class="wf-box"><img src="{src_uri}" alt="{html.escape(m.stem)}"></div>\n')
        elif m.waveform_png:
            parts.append(f'  <p><em>Shared waveform plot:</em> <code>diagrams/waveforms/{html.escape(m.waveform_png.name)}</code> (shown in first variant of Q{m.chapter}.{m.question}).</p>\n')

        parts.append('</section>\n')

    parts.append("</body>\n</html>\n")
    return "".join(parts)


def find_browser() -> str | None:
    candidates = [
        r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
        r"C:\Program Files\Microsoft\Edge\Application\msedge.exe",
        r"C:\Program Files\Google\Chrome\Application\chrome.exe",
        shutil.which("msedge"),
        shutil.which("chrome"),
    ]
    for c in candidates:
        if c and os.path.exists(c):
            return c
    return None


def html_to_pdf(browser: str, html_path: Path, pdf_path: Path) -> bool:
    uri = html_path.resolve().as_uri()
    cmd = [
        browser,
        "--headless",
        "--disable-gpu",
        "--no-sandbox",
        f"--print-to-pdf={pdf_path.resolve()}",
        "--no-pdf-header-footer",
        uri,
    ]
    res = subprocess.run(cmd, capture_output=True, text=True, timeout=120)
    return res.returncode == 0 and pdf_path.exists()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--no-pdf", action="store_true", help="Skip PDF rendering")
    ap.add_argument("--only", nargs="*", type=int, help="Only build specific chapter numbers")
    args = ap.parse_args()

    slx_files = sorted(MODELS_DIR.glob("q*.slx"))
    by_ch: dict[int, list[Path]] = {}
    for f in slx_files:
        ch, _, _ = parse_model_filename(f.name)
        if ch == 0:
            continue
        if args.only and ch not in args.only:
            continue
        by_ch.setdefault(ch, []).append(f)

    browser = None if args.no_pdf else find_browser()
    summary_rows: list[tuple[int, str, str, int, bool]] = []

    for ch_num in sorted(by_ch):
        slug, ch_title, ml_file = CHAPTER_META.get(
            ch_num, (f"ch{ch_num:02d}", f"Chapter {ch_num}", f"make_waveforms_ch{ch_num:02d}.m")
        )
        ch_dir = HERE / slug
        models_out_dir = ch_dir / "models"
        models_out_dir.mkdir(parents=True, exist_ok=True)

        topic_meta = load_topic_metadata(ch_num)
        ml_titles, ml_details_map = load_matlab_metadata(ml_file)

        files_sorted = sorted(
            by_ch[ch_num],
            key=lambda p: (parse_model_filename(p.name)[1], p.name),
        )
        parsed_models = [parse_slx(p, topic_meta, ml_titles, ml_details_map, ml_file) for p in files_sorted]

        ch_md_parts: list[str] = [
            f"# {ch_title} — MATLAB Simulink / Simscape Step-by-Step Circuit Book",
            "",
            f"Total models in this chapter: **{len(parsed_models)}** (neatly arranged Block Inventory, per-block Mask & Parameter tables, Input & Stimulus details, and step-by-step wiring).",
            "",
            "## Table of Contents",
            "",
        ]
        for m in parsed_models:
            ch_md_parts.append(f"- [Q{m.chapter}.{m.question} — `{m.stem}`](models/{m.stem}.md): {m.title}")
        ch_md_parts.extend(["", "---", ""])

        for m in parsed_models:
            per_model_md = render_model_markdown(m, rel_prefix="../../../../")
            (models_out_dir / f"{m.stem}.md").write_text(per_model_md, encoding="utf-8")

            ch_md_parts.append(render_model_markdown(m, rel_prefix="../../../"))
            ch_md_parts.extend(["---", ""])

        (ch_dir / f"ch{ch_num:02d}_simscape_book.md").write_text("\n".join(ch_md_parts), encoding="utf-8")
        HTML_DIR.mkdir(exist_ok=True); PDF_DIR.mkdir(exist_ok=True)
        ch_html_path = HTML_DIR / f"ch{ch_num:02d}_simscape_book.html"
        ch_html_path.write_text(render_chapter_html(ch_num, ch_title, parsed_models, embed_images=True), encoding="utf-8")

        pdf_ok = False
        if browser:
            pdf_ok = html_to_pdf(browser, ch_html_path, PDF_DIR / f"ch{ch_num:02d}_simscape_book.pdf")

        summary_rows.append((ch_num, slug, ch_title, len(parsed_models), pdf_ok))
        print(f"Built {slug}: {len(parsed_models)} models (PDF={'yes' if pdf_ok else 'no'})")

    readme_lines = [
        "# MATLAB Simulink / Simscape Step-by-Step Circuit Book",
        "",
        "Each chapter has its own dedicated folder and separate files (chapter Markdown, standalone HTML, PDF, and individual per-model `.md` guides in `models/`), completely separate from the main Q&A handbook. Every model includes neatly arranged Block Inventory & per-block Mask Parameter tables (no omitted parameters), Input & Stimulus details, subsystem expansions, and step-by-step wiring.",
        "",
        "| Chapter | Folder | Models | Chapter Book (MD / HTML / PDF) |",
        "|---|---|---|---|",
    ]
    total_models = 0
    for ch_num, slug, ch_title, count, pdf_ok in summary_rows:
        total_models += count
        pdf_link = f"[PDF]({TO_PDF}ch{ch_num:02d}_simscape_book.pdf)" if pdf_ok else "—"
        readme_lines.append(
            f"| {ch_title} | [`{slug}/`]({slug}/) | {count} | "
            f"[MD]({slug}/ch{ch_num:02d}_simscape_book.md) / "
            f"[HTML]({TO_HTML}ch{ch_num:02d}_simscape_book.html) / {pdf_link} |"
        )
    readme_lines.extend(["", f"**Total Simulink/Simscape models documented:** {total_models}"])
    (HERE / "README.md").write_text("\n".join(readme_lines), encoding="utf-8")

    idx_html = [
        "<!DOCTYPE html><html lang='en'><head><meta charset='utf-8'>",
        "<title>MATLAB Simulink / Simscape Step-by-Step Circuit Book</title>",
        "<style>body{font-family:'Segoe UI',sans-serif;max-width:900px;margin:40px auto;padding:0 20px;color:#1e293b;}"
        "h1{color:#0f4c81;border-bottom:3px solid #0f4c81;padding-bottom:10px;}"
        "table{width:100%;border-collapse:collapse;margin-top:20px;}th,td{border:1px solid #cbd5e1;padding:10px;text-align:left;}"
        "th{background:#f1f5f9;}a{color:#0f4c81;text-decoration:none;font-weight:600;}a:hover{text-decoration:underline;}</style></head><body>",
        "<h1>MATLAB Simulink / Simscape Step-by-Step Circuit Book</h1>",
        f"<p>Generated from <code>simulations/models/*.slx</code> — <strong>{total_models}</strong> circuit models across <strong>{len(summary_rows)}</strong> chapters (neatly arranged Block &amp; Mask tables + Input details).</p>",
        "<table><tr><th>Chapter</th><th>Models</th><th>HTML</th><th>PDF</th><th>Markdown</th></tr>",
    ]
    for ch_num, slug, ch_title, count, pdf_ok in summary_rows:
        pdf_cell = f"<a href='../PDF/ch{ch_num:02d}_simscape_book.pdf'>PDF</a>" if pdf_ok else "—"
        idx_html.append(
            f"<tr><td>{html.escape(ch_title)}</td><td>{count}</td>"
            f"<td><a href='ch{ch_num:02d}_simscape_book.html'>Open HTML</a></td>"
            f"<td>{pdf_cell}</td>"
            f"<td><a href='{TO_TOOL}{slug}/ch{ch_num:02d}_simscape_book.md'>Markdown</a></td></tr>"
        )
    idx_html.append("</table></body></html>")
    (HTML_DIR / "index.html").write_text("\n".join(idx_html), encoding="utf-8")

    print(f"\nDone! Total models documented: {total_models} across {len(summary_rows)} chapters.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
