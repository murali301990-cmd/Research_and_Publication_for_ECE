"""Dashboard bridge to the two RAG projects (Projects/math_rag, Projects/ee_pe_rag).

Not exposed to the browser directly: ee_desktop_app.Api wraps these functions.
Both projects ship modules named `ingest` / `retriever`, so each is imported in
isolation and kept in its own cache. A project is re-imported when its
chunks.jsonl changes (after a new ingest), so the dashboard never serves a stale index.
"""

from __future__ import annotations

import importlib
import json
import os
import re
import subprocess
import sys
import threading
import time
from functools import lru_cache
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent
RAGS = {
    "math": {"dir": REPO_ROOT / "Projects" / "math_rag", "title": "Mathematics RAG", "filter": "topic",
             "extra_filter": "kind"},
    "ee": {"dir": REPO_ROOT / "Projects" / "ee_pe_rag", "title": "Electrical & Power Electronics RAG",
           "filter": "topology", "extra_filter": None},
}
KINDS = ["theorem", "definition", "proof", "example", "formula", "prose"]
NOISE = re.compile(r"Loading weights|symlinks|developer mode|HF_TOKEN|FutureWarning|warnings\.warn|^\s*$")

_import_lock = threading.Lock()
_rag_locks = {name: threading.Lock() for name in RAGS}
_loaded: dict[str, tuple] = {}  # name -> (chunks_mtime, ingest_module, retriever_module)


def _cfg(name: str) -> dict:
    if name not in RAGS:
        raise ValueError(f"Unknown RAG {name!r}; choose from {sorted(RAGS)}")
    return RAGS[name]


def _mtime(path: Path) -> float:
    return path.stat().st_mtime if path.exists() else 0.0


def _load(name: str):
    """Import <rag>/ingest.py + retriever.py under private names; reload when the index changes."""
    d = _cfg(name)["dir"]
    stamp = _mtime(d / "chunks.jsonl")
    hit = _loaded.get(name)
    if hit and hit[0] == stamp:
        return hit[1], hit[2]
    with _import_lock:
        saved = {k: sys.modules.pop(k) for k in ("ingest", "retriever") if k in sys.modules}
        sys.path.insert(0, str(d))
        try:
            ing = importlib.import_module("ingest")
            ret = importlib.import_module("retriever")
        finally:
            sys.path.remove(str(d))
            sys.modules.pop("ingest", None)
            sys.modules.pop("retriever", None)
            sys.modules.update(saved)
    ret.get_store = lru_cache(maxsize=1)(ing.get_store)  # load the embedding model once, not per query
    _loaded[name] = (stamp, ing, ret)
    return ing, ret


def _count_lines(path: Path) -> int:
    if not path.exists():
        return 0
    with path.open("rb") as f:
        return sum(buf.count(b"\n") for buf in iter(lambda: f.read(1 << 20), b""))


def _index_busy(d: Path) -> bool:
    """True while a python process is running ingest.py inside this RAG's folder."""
    try:
        import psutil
    except ImportError:
        return False
    target = str(d.resolve()).lower()
    for proc in psutil.process_iter(["name", "cmdline"]):
        try:
            if "python" in (proc.info["name"] or "").lower() and any(
                    a.endswith("ingest.py") for a in proc.info["cmdline"] or []):
                if str(Path(proc.cwd()).resolve()).lower() == target:
                    return True
        except (psutil.Error, OSError):
            continue
    return False


def status() -> dict:
    out = {}
    for name, cfg in RAGS.items():
        d = cfg["dir"]
        manifest = d / "db" / "manifest.json"
        files = len(json.loads(manifest.read_text(encoding="utf-8"))) if manifest.exists() else 0
        roots = []
        src = d / "sources.json"
        if src.exists():
            roots = [r.get("label", "") for r in json.loads(src.read_text(encoding="utf-8")).get("roots", [])]
        last_eval = d / "eval_last.json"
        chunks_m = _mtime(d / "chunks.jsonl")
        out[name] = {
            "title": cfg["title"],
            "folder": d.relative_to(REPO_ROOT).as_posix(),
            "files_indexed": files,
            "chunks": _count_lines(d / "chunks.jsonl"),
            "data_files": sum(1 for p in (d / "data").rglob("*") if p.is_file()) if (d / "data").exists() else 0,
            "extra_roots": roots,
            "last_indexed": time.strftime("%Y-%m-%d %H:%M", time.localtime(chunks_m)) if chunks_m else None,
            "index_busy": _index_busy(d),
            "filter": cfg["filter"],
            "filter_values": [],
            "kinds": KINDS if cfg["extra_filter"] else [],
            "last_eval": json.loads(last_eval.read_text(encoding="utf-8")) if last_eval.exists() else None,
        }
        # filter vocab comes from the ingest module's tables without loading the embedding model
        text = (d / "ingest.py").read_text(encoding="utf-8") if (d / "ingest.py").exists() else ""
        block = re.search(r"^(TOPICS|TOPOLOGIES)\s*=\s*\{(.*?)^\}", text, re.S | re.M)
        if block:
            out[name]["filter_values"] = re.findall(r'^\s*"(\w+)"\s*:', block.group(2), re.M)
    return out


def search(name: str, query: str, k: int = 5, filter_value: str = "", kind: str = "",
           with_answer: bool = False) -> dict:
    cfg = _cfg(name)
    query = (query or "").strip()
    if not query:
        return {"ok": False, "error": "Type a question first."}
    if not (cfg["dir"] / "chunks.jsonl").exists():
        return {"ok": False, "error": f"No index yet. Run  python ingest.py  in {cfg['dir'].name}/"}
    k = max(1, min(int(k or 5), 20))
    filters = {}
    if filter_value:
        filters[cfg["filter"]] = filter_value
    if kind and cfg["extra_filter"]:
        filters[cfg["extra_filter"]] = kind
    t0 = time.time()
    with _rag_locks[name]:
        ing, ret = _load(name)
        try:
            hits = ret.hybrid_search(query, k=k, filters=filters)
        except KeyError:
            return {"ok": False, "error": "The index is being rebuilt right now (an ingest is running): the vector store "
                                          "already holds chunks that chunks.jsonl does not list yet. Search again when "
                                          "indexing finishes."}
        result = {"ok": True, "rag": name, "query": query, "filters": filters, "hits": [], "answer": None}
        for h in hits:
            v = h.get("verification")
            result["hits"].append({
                "citation": h["citation"], "section": h.get("section", ""), "path": h["path"],
                "tags": h.get("topologies") or h.get("topics") or "", "kind": h.get("kind", ""),
                "score": h["score"], "bm25_rank": h["bm25_rank"], "dense_rank": h["dense_rank"],
                "text": h["text"][:1500],
                "verify": None if v is None else {
                    "summary": v["summary"],
                    "items": [{"status": i["status"],
                               "what": i.get("equation") or i.get("value") or i.get("check"),
                               "why": i.get("reason") or i.get("formula") or i.get("expected") or ""}
                              for i in v["formulas"] + v["units"] + v["examples"]],
                },
            })
        result["retrieval_ms"] = int((time.time() - t0) * 1000)
        if with_answer and hits:
            try:
                result["answer"] = ret.answer(query, hits).strip()
            except Exception as exc:  # Ollama not running, model missing, ...
                result["answer_error"] = f"Ollama answer failed: {exc}"
    result["total_ms"] = int((time.time() - t0) * 1000)
    return result


def resolve_source(name: str, rel: str) -> Path | None:
    """Map a chunk's metadata path back to the file on disk (data/ or a sources.json root)."""
    cfg = _cfg(name)
    candidate = (cfg["dir"] / "data" / rel).resolve()
    if candidate.is_file():
        return candidate
    ing, _ = _load(name)
    if hasattr(ing, "iter_files"):
        p = ing.iter_files().get(rel)
        if p and Path(p).is_file():
            return Path(p).resolve()
    return None


def run_eval(name: str) -> dict:
    cfg = _cfg(name)
    env = dict(os.environ, PYTHONIOENCODING="utf-8", ANONYMIZED_TELEMETRY="False")
    t0 = time.time()
    try:
        proc = subprocess.run([sys.executable, "eval_test.py"], cwd=cfg["dir"], capture_output=True,
                              text=True, encoding="utf-8", errors="replace", timeout=900, env=env,
                              creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
        lines = [l for l in (proc.stdout + "\n" + proc.stderr).splitlines() if not NOISE.search(l)]
        passed = proc.returncode == 0
    except subprocess.TimeoutExpired:
        lines, passed = ["Eval timed out after 15 minutes."], False
    metrics = {}
    for m in re.finditer(r"([A-Za-z_@0-9]+)=(\d+\.\d+)", "\n".join(lines)):
        metrics[m.group(1)] = float(m.group(2))
    report = {"ok": True, "rag": name, "passed": passed, "metrics": metrics, "output": "\n".join(lines[-60:]),
              "seconds": round(time.time() - t0, 1), "ran_at": time.strftime("%Y-%m-%d %H:%M")}
    (cfg["dir"] / "eval_last.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    return report
