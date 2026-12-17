from __future__ import annotations

import html
import json
import re
from pathlib import Path
from typing import Any

try:
    from mcp.server.mcpserver import MCPServer
    mcp = MCPServer("llm-20-module-sandbox-builder")
except ModuleNotFoundError:
    from mcp.server.fastmcp import FastMCP
    mcp = FastMCP("llm-20-module-sandbox-builder")

SANDBOX_ROOT = Path("08_Interactive_Sandboxes")

MODULES: list[dict[str, Any]] = [
    {"id": 1, "stage": "Stage I: Core LLM Mechanics", "name": "Transformer Self-Attention",
     "tags": ["attention", "context", "sequence", "transformer", "waveform", "series", "long"],
     "param": ("Sequence Length (tokens)", 128, 8192, 128, 1024),
     "formula": "KV & attention score pairs scale as O(n^2) without sparse/flash tiling.",
     "ece_analogy": "All-to-all matched-filter correlation bank across every time sample."},
    {"id": 2, "stage": "Stage I: Core LLM Mechanics", "name": "Tokenization & BPE Entropy",
     "tags": ["token", "cost", "math", "number", "netlist", "spice", "code", "format"],
     "param": ("Chars per Token", 1.5, 6.0, 0.1, 3.6),
     "formula": "Total tokens ~= character_count / chars_per_token; numeric strings split finer.",
     "ece_analogy": "Variable-length Huffman/entropy source coding over symbol runs."},
    {"id": 3, "stage": "Stage I: Core LLM Mechanics", "name": "Context Engineering & Window Decay",
     "tags": ["datasheet", "pdf", "long", "prompt", "summary", "lost", "context", "extract"],
     "param": ("Relative Fact Position (%)", 0, 100, 5, 50),
     "formula": "U-shaped recall: highest near 0% and 100%, lowest near 50% window depth.",
     "ece_analogy": "Band-stop attenuation notch in the middle of a long delay line."},
    {"id": 4, "stage": "Stage I: Core LLM Mechanics", "name": "Prompt Caching & KV-Cache Reuse",
     "tags": ["cache", "latency", "cost", "limit", "quota", "repeated", "docs", "api"],
     "param": ("Static Prefix Ratio (%)", 0, 95, 5, 70),
     "formula": "Effective prefill cost ~= (1 - 0.85 * prefix_ratio) * uncached_cost.",
     "ece_analogy": "Pre-charged filter state reused across consecutive input frames."},
    {"id": 5, "stage": "Stage I: Core LLM Mechanics", "name": "Structured Outputs & Grammar Masking",
     "tags": ["json", "schema", "bom", "csv", "extract", "parse", "strict", "table", "api"],
     "param": ("Schema Constraint Strictness (%)", 10, 100, 5, 95),
     "formula": "Invalid token logits are masked to -inf before softmax at each decode step.",
     "ece_analogy": "Hard state-machine trellis pruning illegal transitions (Viterbi mask)."},
    {"id": 6, "stage": "Stage I: Core LLM Mechanics", "name": "Sampling: Temperature, Top-K & Top-P",
     "tags": ["math", "code", "deterministic", "creative", "brainstorm", "temperature", "calc"],
     "param": ("Temperature (x100)", 0, 150, 5, 20),
     "formula": "P_i = exp(z_i / T) / sum_j exp(z_j / T); T -> 0 selects argmax.",
     "ece_analogy": "Boltzmann thermal noise scaling relative to signal margin."},
    {"id": 7, "stage": "Stage II: Retrieval & Vector Math", "name": "Embeddings & Cosine Geometry",
     "tags": ["rag", "search", "semantic", "similarity", "cluster", "datasheet", "docs"],
     "param": ("Angle Between Vectors (deg)", 0, 180, 2, 28),
     "formula": "cos(theta) = (u . v) / (||u|| * ||v||).",
     "ece_analogy": "Normalized inner-product correlation coefficient between two phasors."},
    {"id": 8, "stage": "Stage II: Retrieval & Vector Math", "name": "Chunking & Overlap Dynamics",
     "tags": ["rag", "pdf", "datasheet", "chunk", "document", "ingest", "manual", "ieee"],
     "param": ("Overlap Ratio (%)", 0, 40, 2, 15),
     "formula": "Index blowup factor ~= 1 / (1 - overlap_ratio).",
     "ece_analogy": "STFT windowing with hop size H = N * (1 - overlap) to avoid edge loss."},
    {"id": 9, "stage": "Stage II: Retrieval & Vector Math", "name": "Hybrid Search: BM25 + Dense RRF",
     "tags": ["rag", "part", "sku", "datasheet", "ic", "search", "code", "error", "pinout"],
     "param": ("Dense Weight vs BM25 (%)", 0, 100, 5, 50),
     "formula": "RRF(d) = w / (k + rank_dense(d)) + (1 - w) / (k + rank_bm25(d)), k = 60.",
     "ece_analogy": "Diversity combining of a narrowband tone detector and a wideband correlator."},
    {"id": 10, "stage": "Stage II: Retrieval & Vector Math", "name": "Cross-Encoder Re-ranking",
     "tags": ["rag", "accuracy", "precision", "rerank", "datasheet", "qa", "research"],
     "param": ("Candidate Pool (Top-N)", 5, 50, 5, 25),
     "formula": "Latency scales linearly with Top-N candidate pairs scored jointly.",
     "ece_analogy": "Coarse acquisition stage followed by fine coherent lock loop."},
    {"id": 11, "stage": "Stage II: Retrieval & Vector Math", "name": "ANN Indexes: HNSW Graph Traversal",
     "tags": ["rag", "vector", "scale", "fast", "database", "latency", "million"],
     "param": ("efSearch", 16, 256, 16, 64),
     "formula": "Higher efSearch increases recall asymptotically while adding graph hops.",
     "ece_analogy": "Multi-resolution coarse-to-fine search tree over phase space."},
    {"id": 12, "stage": "Stage III: Adaptation & Compression", "name": "LoRA: Low-Rank Matrix Decomposition",
     "tags": ["finetune", "lora", "adapt", "domain", "spice", "matlab", "simulink", "local"],
     "param": ("Adapter Rank (r)", 2, 64, 2, 8),
     "formula": "W' = W + (alpha / r) * (B @ A), trainable params = r * (d_in + d_out).",
     "ece_analogy": "Low-rank SVD subspace perturbation leaving the main plant matrix frozen."},
    {"id": 13, "stage": "Stage III: Adaptation & Compression", "name": "Quantization: FP16 to INT4 Error Grid",
     "tags": ["local", "ollama", "vram", "gpu", "quant", "int4", "edge", "laptop", "rtx"],
     "param": ("Bit Width (bits)", 2, 16, 1, 4),
     "formula": "SQNR ~= 6.02 * b + 1.76 dB (ideal uniform quantizer baseline).",
     "ece_analogy": "ADC resolution vs. quantization floor (6.02 dB per effective bit)."},
    {"id": 14, "stage": "Stage IV: Agentic Systems", "name": "Agent Loops: ReAct State Transitions",
     "tags": ["agent", "workflow", "loop", "autonomous", "debug", "multi-step", "automate"],
     "param": ("Max Loop Iterations", 1, 15, 1, 6),
     "formula": "Worst-case token spend grows ~quadratically with loop steps if history appends.",
     "ece_analogy": "Closed-loop FSM controller with a watchdog timer preventing oscillation."},
    {"id": 15, "stage": "Stage IV: Agentic Systems", "name": "Tool Calling & MCP Schema Routing",
     "tags": ["mcp", "tool", "cli", "kicad", "matlab", "simulink", "api", "agent", "automate"],
     "param": ("Registered Tool Count", 1, 40, 1, 8),
     "formula": "Routing confusion rises as tool schemas grow large or overlap in descriptions.",
     "ece_analogy": "Address decoder / multiplexer routing opcodes to peripheral buses."},
    {"id": 16, "stage": "Stage IV: Agentic Systems", "name": "Agentic Memory: Decay & Consolidation",
     "tags": ["memory", "session", "agent", "chat", "long", "history", "notes", "summary"],
     "param": ("Retention Half-Life (turns)", 2, 30, 2, 10),
     "formula": "w(t) = exp(-ln(2) * t / t_half); consolidate when w(t) drops below threshold.",
     "ece_analogy": "Leaky integrator / first-order RC low-pass filter on past state."},
    {"id": 17, "stage": "Stage V: Production & Safety", "name": "Evals: Precision, Recall & NDCG@k",
     "tags": ["eval", "test", "benchmark", "rag", "accuracy", "verify", "quality", "metric"],
     "param": ("Cutoff k", 1, 20, 1, 5),
     "formula": "DCG@k = sum_{i=1..k} (2^{rel_i} - 1) / log2(i + 1).",
     "ece_analogy": "Acceptance test bench measuring SNR, BER, and pass/fail margins."},
    {"id": 18, "stage": "Stage V: Production & Safety", "name": "Observability: Latency & Token Waterfall",
     "tags": ["latency", "trace", "profile", "debug", "speed", "monitor", "production"],
     "param": ("Output Tokens Generated", 50, 1500, 50, 300),
     "formula": "Total latency = retrieve_ms + prefill_ms + output_tokens * decode_ms_per_tok.",
     "ece_analogy": "Logic-analyzer timing diagram across pipeline stages."},
    {"id": 19, "stage": "Stage V: Production & Safety", "name": "Guardrails: Semantic Boundary Thresholds",
     "tags": ["safety", "guardrail", "hallucination", "verify", "lock", "policy", "filter"],
     "param": ("Similarity Threshold (%)", 40, 98, 2, 82),
     "formula": "Higher threshold cuts false accepts (unsafe pass) but raises false rejects.",
     "ece_analogy": "Comparator hysteresis / ROC threshold between P_d and P_fa."},
    {"id": 20, "stage": "Stage V: Production & Safety", "name": "Inference: Prefill vs. Decode Roofline",
     "tags": ["gpu", "vram", "local", "ollama", "throughput", "roofline", "speed", "batch"],
     "param": ("Memory Bandwidth (GB/s)", 64, 1024, 32, 224),
     "formula": "Decode tok/s <= bandwidth_GBs / active_model_size_GB.",
     "ece_analogy": "Bus-bandwidth ceiling limiting sample rate regardless of ALU clock."},
]


def _slug(text: str) -> str:
    cleaned = re.sub(r"[^A-Za-z0-9]+", "_", text.strip()).strip("_")
    return cleaned or "Project"


def _select_modules(idea: str, task: str, max_modules: int, vram_gb: float) -> list[dict[str, Any]]:
    words = set(re.findall(r"[a-z0-9]+", f"{idea} {task}".lower()))
    scored: list[tuple[int, dict[str, Any]]] = []
    for mod in MODULES:
        score = sum(3 for tag in mod["tags"] if tag in words)
        if any(tok in mod["name"].lower() for tok in words if len(tok) > 3):
            score += 2
        if vram_gb <= 6.0 and mod["id"] in (4, 12, 13, 20):
            score += 2
        scored.append((score, mod))
    scored.sort(key=lambda item: (-item[0], item[1]["id"]))
    chosen = [m for s, m in scored if s > 0][:max_modules]
    if not chosen:
        chosen = [MODULES[i] for i in (4, 8, 12, 13, 14)][:max_modules]
    return chosen


def _render_module_html(mod: dict[str, Any], idea: str, task: str) -> str:
    label, pmin, pmax, pstep, pval = mod["param"]
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>M{mod['id']:02d} - {html.escape(mod['name'])}</title>
<style>
  :root {{ --bg:#0B101B; --card:#131B2E; --border:#1E293B; --text:#E2E8F0; --muted:#94A3B8; --cyan:#38BDF8; --green:#10B981; --amber:#F59E0B; }}
  * {{ box-sizing:border-box; margin:0; padding:0; }}
  body {{ font-family:'Segoe UI',system-ui,sans-serif; background:var(--bg); color:var(--text); padding:20px; }}
  .wrap {{ max-width:980px; margin:0 auto; display:grid; gap:16px; }}
  .card {{ background:var(--card); border:1px solid var(--border); border-radius:10px; padding:18px; }}
  .badge {{ font-size:11px; text-transform:uppercase; letter-spacing:.08em; color:var(--cyan); font-weight:700; }}
  h1 {{ font-size:20px; margin:6px 0; }}
  .meta {{ font-size:13px; color:var(--muted); }}
  .row {{ display:flex; justify-content:space-between; align-items:center; margin:12px 0 6px; font-size:13px; }}
  .val {{ font-family:Consolas,monospace; color:var(--cyan); font-weight:700; }}
  input[type=range] {{ width:100%; accent-color:var(--cyan); }}
  .eq {{ font-family:Consolas,monospace; font-size:12.5px; background:#090D16; border:1px solid var(--border); border-radius:8px; padding:12px; color:var(--green); line-height:1.6; }}
  .analogy {{ font-size:13px; color:var(--amber); margin-top:8px; }}
  canvas {{ width:100%; height:220px; background:#090D16; border:1px solid var(--border); border-radius:8px; display:block; }}
</style>
</head>
<body>
<div class="wrap">
  <div class="card">
    <div class="badge">{html.escape(mod['stage'])} &bull; Module {mod['id']:02d}</div>
    <h1>{html.escape(mod['name'])}</h1>
    <div class="meta">Project: {html.escape(idea)} {(' | Task: ' + html.escape(task)) if task else ''}</div>
  </div>
  <div class="card">
    <div class="row"><span>{html.escape(label)}</span><span class="val" id="v">{pval}</span></div>
    <input id="sl" type="range" min="{pmin}" max="{pmax}" step="{pstep}" value="{pval}">
    <div class="eq" style="margin-top:12px;">
      <strong>Formula:</strong> {html.escape(mod['formula'])}<br>
      <span id="out"></span>
    </div>
    <div class="analogy"><strong>ECE Analogy:</strong> {html.escape(mod['ece_analogy'])}</div>
  </div>
  <div class="card">
    <canvas id="cv" width="900" height="220"></canvas>
  </div>
</div>
<script>
  const sl = document.getElementById('sl'), v = document.getElementById('v'), out = document.getElementById('out');
  const cv = document.getElementById('cv'), ctx = cv.getContext('2d');
  const modId = {mod['id']}, pMin = {pmin}, pMax = {pmax};
  function metric(x) {{
    const u = (x - pMin) / Math.max(1e-6, pMax - pMin);
    if (modId === 1) return (x * x) / 1e6;
    if (modId === 7) return Math.cos(x * Math.PI / 180);
    if (modId === 13) return 6.02 * x + 1.76;
    if (modId === 16) return Math.exp(-Math.LN2 * 5 / Math.max(1, x));
    return 0.15 + 0.8 * (1 - Math.exp(-3 * u));
  }}
  function draw() {{
    const x = parseFloat(sl.value);
    v.textContent = x;
    out.textContent = 'Live Normalized Response = ' + metric(x).toFixed(4);
    ctx.clearRect(0, 0, cv.width, cv.height);
    ctx.strokeStyle = '#1E293B';
    for (let g = 1; g < 4; g++) {{
      const y = (g / 4) * cv.height;
      ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(cv.width, y); ctx.stroke();
    }}
    const vals = [];
    for (let i = 0; i <= 80; i++) vals.push(metric(pMin + (i / 80) * (pMax - pMin)));
    const mx = Math.max(1e-4, ...vals.map(Math.abs));
    ctx.strokeStyle = '#38BDF8'; ctx.lineWidth = 2.5; ctx.beginPath();
    vals.forEach((val, i) => {{
      const px = 20 + (i / 80) * (cv.width - 40);
      const py = cv.height - 20 - (Math.abs(val) / mx) * (cv.height - 40);
      if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
    }});
    ctx.stroke();
    const curU = (x - pMin) / Math.max(1e-6, pMax - pMin);
    const cx = 20 + curU * (cv.width - 40);
    const cy = cv.height - 20 - (Math.abs(metric(x)) / mx) * (cv.height - 40);
    ctx.fillStyle = '#F59E0B'; ctx.beginPath(); ctx.arc(cx, cy, 6, 0, Math.PI * 2); ctx.fill();
  }}
  sl.addEventListener('input', draw);
  draw();
</script>
</body>
</html>
"""


def _render_hub_html(idea: str, task: str, files: list[dict[str, Any]]) -> str:
    cards = "\n".join(
        f'<a class="card" href="{html.escape(f["filename"])}">'
        f'<div class="badge">M{f["id"]:02d} &bull; {html.escape(f["stage"])}</div>'
        f'<h2>{html.escape(f["name"])}</h2>'
        f'<p>{html.escape(f["formula"])}</p></a>'
        for f in files
    )
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{html.escape(idea)} — Sandbox Hub</title>
<style>
  body {{ font-family:'Segoe UI',system-ui,sans-serif; background:#0B101B; color:#E2E8F0; padding:24px; }}
  .wrap {{ max-width:1050px; margin:0 auto; }}
  h1 {{ font-size:24px; margin-bottom:6px; }}
  .sub {{ color:#94A3B8; font-size:14px; margin-bottom:20px; }}
  .grid {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(280px,1fr)); gap:14px; }}
  .card {{ background:#131B2E; border:1px solid #1E293B; border-radius:10px; padding:16px; text-decoration:none; color:inherit; display:block; }}
  .card:hover {{ border-color:#38BDF8; }}
  .badge {{ font-size:11px; color:#38BDF8; font-weight:700; text-transform:uppercase; margin-bottom:6px; }}
  h2 {{ font-size:16px; margin-bottom:6px; }}
  p {{ font-size:12.5px; color:#94A3B8; line-height:1.5; }}
</style>
</head>
<body>
<div class="wrap">
  <h1>{html.escape(idea)}</h1>
  <div class="sub">{html.escape(task) if task else 'Generated LLM & ECE Interactive Sandbox Suite'}</div>
  <div class="grid">{cards}</div>
</div>
</body>
</html>
"""


@mcp.tool()
def list_modules(stage: str = "") -> str:
    """List all 20 LLM/RAG/ECE mathematical modules, optionally filtered by stage."""
    items = [
        m for m in MODULES
        if not stage or stage.lower() in m["stage"].lower()
    ]
    return json.dumps(items, indent=2)


@mcp.tool()
def recommend_modules(idea: str, task: str = "", max_modules: int = 6, vram_gb: float = 4.0) -> str:
    """Recommend the best-matching LLM/RAG modules for an ECE idea and VRAM budget."""
    chosen = _select_modules(idea, task, max(1, min(20, max_modules)), vram_gb)
    return json.dumps([
        {"id": m["id"], "stage": m["stage"], "name": m["name"], "formula": m["formula"], "ece_analogy": m["ece_analogy"]}
        for m in chosen
    ], indent=2)


@mcp.tool()
def build_sandboxes(
    project_slug: str,
    idea: str,
    task: str = "",
    rev: str = "RevA",
    max_modules: int = 5,
    vram_gb: float = 4.0,
) -> str:
    """Generate interactive HTML sandboxes and an index page under 08_Interactive_Sandboxes/."""
    chosen = _select_modules(idea, task, max(1, min(20, max_modules)), vram_gb)
    folder_name = _slug(project_slug) if project_slug else _slug(idea)
    target_dir = SANDBOX_ROOT / folder_name
    target_dir.mkdir(parents=True, exist_ok=True)

    generated: list[dict[str, Any]] = []
    for mod in chosen:
        fname = f"M{mod['id']:02d}_{_slug(mod['name'])}_{_slug(rev)}.html"
        fpath = target_dir / fname
        fpath.write_text(_render_module_html(mod, idea, task), encoding="utf-8")
        generated.append({
            "id": mod["id"],
            "stage": mod["stage"],
            "name": mod["name"],
            "formula": mod["formula"],
            "filename": fname,
            "path": str(fpath).replace("\\", "/"),
        })

    hub_path = target_dir / f"Sandbox_Hub_{_slug(rev)}.html"
    hub_path.write_text(_render_hub_html(idea, task, generated), encoding="utf-8")

    return json.dumps({
        "project_slug": folder_name,
        "idea": idea,
        "task": task,
        "rev": rev,
        "output_dir": str(target_dir).replace("\\", "/"),
        "hub_path": str(hub_path).replace("\\", "/"),
        "modules": generated,
    }, indent=2)


if __name__ == "__main__":
    mcp.run()
