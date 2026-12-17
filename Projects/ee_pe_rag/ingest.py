"""Electrical & Power Electronics RAG: equation + topology-aware chunker & embedder.

Reads data/ (*.pdf, *.md, *.tex, *.txt) - IEEE papers, app notes, converter design guides.
Chunking rules:
  * sections split at Markdown / LaTeX headings; the section title and detected
    converter topology are prefixed to every chunk for context
  * an equation is atomic and kept WITH its lead-in line ("...is:") and its
    "where ..." variable definitions
  * Markdown tables (e.g. IEEE 519 limit tables) are never split
  * LaTeX math spans are never cut
Metadata per chunk: topology tags (buck, boost, flyback, pfc, ...), has_equation,
units found (V, A, Hz, H, F, W, ohm, %), section, page.

Outputs chunks.jsonl (BM25 corpus) and db/ (Chroma, all-MiniLM-L6-v2).
Usage:  python ingest.py [--rebuild] [--chunk-size 1000] [--chunk-overlap 100]
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import time
from pathlib import Path

os.environ.setdefault("ANONYMIZED_TELEMETRY", "False")

HERE = Path(__file__).resolve().parent
DATA_DIR = HERE / "data"
DB_DIR = HERE / "db"
CHUNKS_PATH = HERE / "chunks.jsonl"
MANIFEST_PATH = DB_DIR / "manifest.json"
SOURCES_PATH = HERE / "sources.json"  # extra folders indexed in place (no copy into data/)
COLLECTION = "ee_pe_rag"
EMBED_MODEL = "sentence-transformers/all-MiniLM-L6-v2"
EXTS = {".pdf", ".md", ".tex", ".txt"}

MATH_RE = re.compile(
    r"\\begin\{(equation|align|gather|multline|eqnarray|cases)\*?\}.*?\\end\{\1\*?\}"
    r"|\$\$.*?\$\$|\\\[.*?\\\]|(?<!\\)\$(?!\$)(?:\\.|[^$\\\n])+?\$",
    re.DOTALL,
)
HEADING_RE = re.compile(r"^(#{1,6}\s+.+|\\(?:sub)*section\*?\{.+\})\s*$", re.MULTILINE)
# A line that IS an equation: short, has '=', a symbol on the left, not a sentence.
EQ_LINE_RE = re.compile(r"^\s*[`$]?\s*[A-Za-zΔηφθω_\\][\w{}\\^,()/ΔηωφθΩ'.\-]*\s*(=|≈|≤|≥)\s*\S.{0,140}$")
WHERE_RE = re.compile(r"^\s*(where|with|here)\b|^\s*[-*]\s+\S+.*(:|=|is\b)", re.IGNORECASE)

TOPOLOGIES = {
    "buck_boost": r"buck[- ]boost|inverting converter",
    "buck": r"\bbuck\b(?![- ]boost)|step-down converter",
    "boost": r"(?<![- ])\bboost\b(?! pfc)|step-up converter",
    "flyback": r"flyback",
    "forward": r"\bforward converter",
    "llc": r"\bLLC\b|resonant converter",
    "dab": r"dual[- ]active[- ]bridge|\bDAB\b",
    "pfc": r"\bPFC\b|power factor correction|power factor",
    "totem_pole": r"totem[- ]pole",
    "inverter": r"\binverter\b|\bVSI\b|space vector",
    "bms": r"\bBMS\b|cell balancing|state of charge|\bSoC\b",
    "magnetics": r"inductor design|transformer design|magnetics|core loss|\bA_?L\b|flux density|saturation",
    "harmonics": r"harmonic|\bTHD\b|\bTDD\b|IEEE 519|IEC 61000",
}
TOPO_RE = {k: re.compile(v, re.IGNORECASE) for k, v in TOPOLOGIES.items()}
UNIT_RE = re.compile(r"(?<![\w.])(\d+(?:\.\d+)?)\s*(G|M|k|m|µ|μ|u|n|p)?(V|A|Hz|H|F|W|Ω|ohm|%)(?![A-Za-z])")


# --------------------------------------------------------------------- chunking
def _protect(text: str):
    spans: list[str] = []

    def keep(m):
        spans.append(m.group(0))
        return f"\x00M{len(spans) - 1}\x00"

    return MATH_RE.sub(keep, text), spans


def _restore(text: str, spans: list[str]) -> str:
    return re.sub(r"\x00M(\d+)\x00", lambda m: spans[int(m.group(1))], text)


def is_equation(par: str) -> bool:
    lines = [l for l in par.splitlines() if l.strip()]
    return bool(lines) and (all("\x00M" in l or EQ_LINE_RE.match(l) for l in lines))


def is_table(par: str) -> bool:
    lines = [l for l in par.splitlines() if l.strip()]
    return len(lines) >= 2 and all(l.lstrip().startswith("|") for l in lines)


def _units(par: list[str]):
    """Group paragraphs into atomic units: lead-in + equation + 'where' defs; whole tables."""
    units, i = [], 0
    while i < len(par):
        cur = par[i]
        if (cur.rstrip().endswith(":") and i + 1 < len(par)
                and (is_equation(par[i + 1]) or is_table(par[i + 1]))):
            cur, i = cur + "\n\n" + par[i + 1], i + 1  # lead-in sentence + equation/table
        if is_equation(cur.split("\n\n")[-1]) or is_equation(cur):
            while i + 1 < len(par) and (WHERE_RE.match(par[i + 1]) or is_equation(par[i + 1])):
                cur, i = cur + "\n\n" + par[i + 1], i + 1  # keep definitions / follow-on equations
        units.append(cur)
        i += 1
    return units


def topologies(text: str) -> list[str]:
    return [k for k, rx in TOPO_RE.items() if rx.search(text)]


def chunk_text(text: str, chunk_size: int = 1000, chunk_overlap: int = 100, default_section: str = "") -> list[dict]:
    protected, spans = _protect(text)
    size = lambda s: len(_restore(s, spans))  # noqa: E731

    sections, last, title = [], 0, default_section
    for m in HEADING_RE.finditer(protected):
        if protected[last:m.start()].strip():
            sections.append((title, protected[last:m.start()]))
        title, last = m.group(1).strip(), m.end()
    sections.append((title, protected[last:]))

    out = []
    for title, body in sections:
        name = re.sub(r"^#+\s*|\\(?:sub)*section\*?\{|\}$", "", title).strip()
        paras = [p.strip() for p in re.split(r"\n\s*\n", body) if p.strip()]
        atoms = []
        for unit in _units(paras):
            atomic = is_table(unit) or is_equation(unit) or "\x00M" in unit or bool(re.search(r"^\s*\S+\s*=", unit, re.M))
            if atomic or size(unit) <= chunk_size:
                atoms.append(unit)
            else:
                atoms.extend(s for s in re.split(r"(?<=[.;!?])\s+", unit) if s.strip())
        buf: list[str] = []
        for atom in atoms:
            if buf and size("\n\n".join(buf + [atom])) > chunk_size:
                out.append((name, "\n\n".join(buf)))
                buf = [buf[-1]] if size(buf[-1]) <= chunk_overlap else []
            buf.append(atom)
        if buf:
            out.append((name, "\n\n".join(buf)))

    chunks = []
    for name, body in out:
        real = _restore(body, spans).strip()
        if not real:
            continue
        topo = topologies(name + "\n" + real)
        header = f"[{name}" + (f" | topology: {', '.join(topo)}" if topo else "") + "]\n" if name or topo else ""
        chunks.append({"text": header + real, "section": name, "topologies": topo})
    return chunks


def describe(text: str, topo: list[str]) -> dict:
    units = sorted({(p or "") + u for _, p, u in UNIT_RE.findall(text)})
    meta = {
        "has_equation": bool(MATH_RE.search(text)) or any(EQ_LINE_RE.match(l) for l in text.splitlines()),
        "has_table": "|---" in text or "| ---" in text,
        "topologies": ",".join(topo),
        "units": ",".join(units)[:500],
    }
    for k in TOPOLOGIES:
        meta[f"topo_{k}"] = k in topo
    return meta


# ------------------------------------------------------------- page cleanup
# Generated circuit books print every Simulink/Simscape block's parameter table;
# that is name/value noise for retrieval. Enabled per source root ("clean_tables").
TOOL_MARK_RE = re.compile(
    r"ee\.enum\.|LibraryVersion|BlockRotation|BlockMirror|ComponentPath|ComponentVar|SchemaVersion|iantNames"
    r"|fl_lib/|ee_lib/|nesl_utility|SourceFile|physmod:|\[\"|\u2194|\b\w+\.\w+\.\w+\.\w+"
)
ALPHA_WORD_RE = re.compile(r"[A-Za-z]{2,}")


def clean_page(text: str, run: int = 6, min_chars: int = 150, min_sentences: int = 3) -> str:
    """Drop parameter/value tables (runs of lines with <=3 words) and tool-dump lines; keep prose."""
    words = lambda l: len(ALPHA_WORD_RE.findall(l))  # noqa: E731
    lines = [l.rstrip() for l in text.splitlines()]
    keep, i = [], 0
    while i < len(lines):
        j = i
        while j < len(lines) and words(lines[j]) <= 3:
            j += 1
        if j - i >= run:  # a long run of short name/value lines is a table dump
            i = j
            continue
        keep.extend(l for l in lines[i:j + 1] if l.strip() and not TOOL_MARK_RE.search(l))
        i = j + 1
    out = "\n".join(keep).strip()
    return out if len(out) >= min_chars and sum(words(l) >= 6 for l in keep) >= min_sentences else ""


# ------------------------------------------------------------------- ingestion
def load_units(path: Path, clean: bool = False):
    if path.suffix.lower() == ".pdf":
        import fitz

        with fitz.open(path) as doc:
            for i, page in enumerate(doc, start=1):
                t = page.get_text("text").strip()
                if clean:
                    t = clean_page(t)
                if t:
                    yield i, t
    else:
        yield 1, path.read_text(encoding="utf-8", errors="replace")


CLEAN_RELS: set[str] = set()  # files whose source root asked for clean_tables


def iter_files() -> dict[str, Path]:
    """data/ plus every root listed in sources.json, keyed by a stable relative id."""
    import fnmatch

    files = {p.relative_to(DATA_DIR).as_posix(): p for p in sorted(DATA_DIR.rglob("*")) if p.suffix.lower() in EXTS}
    if SOURCES_PATH.exists():
        for root in json.loads(SOURCES_PATH.read_text(encoding="utf-8"))["roots"]:
            base = (HERE / root["path"]).resolve()
            if not base.is_dir():
                print(f"[WARN] source root missing: {base}", flush=True)
                continue
            for p in sorted(base.rglob("*")):
                rel_in_root = p.relative_to(base).as_posix()
                if p.suffix.lower() in EXTS and not any(fnmatch.fnmatch(rel_in_root, x) for x in root.get("exclude", [])):
                    files[f"{root['label']}/{rel_in_root}"] = p
                    if root.get("clean_tables"):
                        CLEAN_RELS.add(f"{root['label']}/{rel_in_root}")
    return files


def _pretty(stem: str) -> str:
    return re.sub(r"[_\-]+", " ", stem).strip()


def _fingerprint(text: str) -> str:
    body = text.split("]\n", 1)[-1] if text.startswith("[") else text
    return hashlib.sha1(re.sub(r"\s+", " ", body).strip().lower().encode()).hexdigest()


def file_chunks(path: Path, rel: str, chunk_size: int = 1000, chunk_overlap: int = 100,
                seen: set[str] | None = None) -> list[dict]:
    rows = []
    for page, text in load_units(path, clean=rel in CLEAN_RELS):
        for i, c in enumerate(chunk_text(text, chunk_size, chunk_overlap, default_section=_pretty(path.stem))):
            if seen is not None:
                fp = _fingerprint(c["text"])
                if fp in seen or len(c["text"]) < 80:  # repeated page (reprint, cover, footer) or near-empty
                    continue
                seen.add(fp)
            rows.append({
                "id": hashlib.sha1(f"{rel}|{page}|{i}".encode()).hexdigest(),
                "text": c["text"],
                "metadata": {"source": path.name, "path": rel, "page": page, "chunk": i,
                             "section": c["section"], **describe(c["text"], c["topologies"])},
            })
    return rows


def _save(rows: list[dict], manifest: dict) -> None:
    tmp = CHUNKS_PATH.with_suffix(".tmp")
    tmp.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf-8")
    tmp.replace(CHUNKS_PATH)
    MANIFEST_PATH.write_text(json.dumps(manifest, indent=2), encoding="utf-8")


def get_store():
    from langchain_chroma import Chroma
    from langchain_huggingface import HuggingFaceEmbeddings

    DB_DIR.mkdir(parents=True, exist_ok=True)
    return Chroma(
        collection_name=COLLECTION,
        embedding_function=HuggingFaceEmbeddings(model_name=EMBED_MODEL, encode_kwargs={"normalize_embeddings": True}),
        persist_directory=str(DB_DIR),
        collection_metadata={"hnsw:space": "cosine"},
    )


def ingest(rebuild: bool = False, chunk_size: int = 1000, chunk_overlap: int = 100) -> dict:
    from langchain_core.documents import Document

    DATA_DIR.mkdir(exist_ok=True)
    store = get_store()
    manifest = {} if rebuild or not MANIFEST_PATH.exists() else json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    rows = [] if rebuild or not CHUNKS_PATH.exists() else [json.loads(l) for l in CHUNKS_PATH.read_text(encoding="utf-8").splitlines() if l.strip()]
    if rebuild:
        store.delete_collection()
        store = get_store()

    files = iter_files()
    stats = {"files": len(files), "indexed": 0, "skipped": 0, "removed": 0, "chunks_added": 0}
    for rel in [r for r in manifest if r not in files]:
        store.delete(where={"path": rel})
        rows = [r for r in rows if r["metadata"]["path"] != rel]
        manifest.pop(rel)
        stats["removed"] += 1

    fingerprint = lambda p: f"{p.stat().st_size}:{int(p.stat().st_mtime)}"  # noqa: E731
    todo = [(rel, p) for rel, p in files.items() if manifest.get(rel) != fingerprint(p)]
    stats["skipped"] = len(files) - len(todo)
    changed = {rel for rel, _ in todo}
    rows = [r for r in rows if r["metadata"]["path"] not in changed]
    seen = {_fingerprint(r["text"]) for r in rows}
    t0 = time.time()
    for n, (rel, path) in enumerate(todo, start=1):
        store.delete(where={"path": rel})
        try:
            new = file_chunks(path, rel, chunk_size, chunk_overlap, seen)
        except Exception as e:  # one damaged PDF must not stop a 450-file run
            print(f"[SKIP] {rel}: {e}", flush=True)
            continue
        for i in range(0, len(new), 256):
            batch = new[i:i + 256]
            store.add_documents([Document(page_content=r["text"], metadata=r["metadata"]) for r in batch],
                                ids=[r["id"] for r in batch])
        rows.extend(new)
        manifest[rel] = fingerprint(path)
        stats["indexed"] += 1
        stats["chunks_added"] += len(new)
        print(f"[INGEST {n}/{len(todo)} {time.time() - t0:6.0f}s] {rel}: {len(new)} chunks", flush=True)
        if n % 25 == 0:
            _save(rows, manifest)  # checkpoint: an interrupted run resumes from here

    _save(rows, manifest)
    stats["total_chunks"] = len(rows)
    return stats


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--rebuild", action="store_true")
    ap.add_argument("--chunk-size", type=int, default=1000)
    ap.add_argument("--chunk-overlap", type=int, default=100)
    a = ap.parse_args()
    print(json.dumps(ingest(a.rebuild, a.chunk_size, a.chunk_overlap), indent=2))
