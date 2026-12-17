"""Mathematics RAG: LaTeX-preserving chunker & embedder.

Reads data/ (*.pdf, *.md, *.tex), splits it into chunks that NEVER cut through a
math expression ($...$, $$...$$, \\[...\\], \\begin{equation|align|...}), tags each
chunk with metadata (section, kind, topics, has_equation), then writes:
  * chunks.jsonl  - every chunk + metadata (used by the BM25 half of the retriever)
  * db/           - Chroma vector store with all-MiniLM-L6-v2 embeddings

Incremental: unchanged files are skipped; changed/deleted files are re-indexed/removed.

Usage:  python ingest.py [--rebuild] [--chunk-size 1000] [--chunk-overlap 100]
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
from pathlib import Path

os.environ.setdefault("ANONYMIZED_TELEMETRY", "False")

HERE = Path(__file__).resolve().parent
DATA_DIR = HERE / "data"
DB_DIR = HERE / "db"
CHUNKS_PATH = HERE / "chunks.jsonl"
MANIFEST_PATH = HERE / "db" / "manifest.json"
COLLECTION = "math_rag"
EMBED_MODEL = "sentence-transformers/all-MiniLM-L6-v2"
EXTS = {".pdf", ".md", ".tex"}

# ------------------------------------------------------------------ LaTeX math
MATH_ENVS = r"equation|align|gather|multline|eqnarray|cases|matrix|pmatrix|bmatrix|vmatrix|array|split"
MATH_RE = re.compile(
    rf"\\begin\{{({MATH_ENVS})\*?\}}.*?\\end\{{\1\*?\}}"  # display environments
    r"|\$\$.*?\$\$"                                       # $$ ... $$
    r"|\\\[.*?\\\]"                                       # \[ ... \]
    r"|\\\(.*?\\\)"                                       # \( ... \)
    r"|(?<!\\)\$(?!\$)(?:\\.|[^$\\\n])+?\$",              # inline $ ... $
    re.DOTALL,
)
HEADING_RE = re.compile(
    r"^(#{1,6}\s+.+|\\(?:chapter|section|subsection|subsubsection)\*?\{.+\})\s*$", re.MULTILINE
)
KIND_RE = {
    "theorem": re.compile(r"\\begin\{(theorem|lemma|corollary|proposition)\}|\b(Theorem|Lemma|Corollary|Proposition)\b"),
    "definition": re.compile(r"\\begin\{definition\}|\bDefinition\b"),
    "proof": re.compile(r"\\begin\{proof\}|\bProof\b"),
    "example": re.compile(r"\\begin\{example\}|\bExample\b"),
}
TOPICS = {
    "laplace": r"laplace|\\mathcal\{L\}|s-domain|final value",
    "fourier": r"fourier|parseval|harmonic|\\omega_0|spectrum",
    "z_transform": r"z-transform|z transform|\\mathcal\{Z\}|z\^\{-1\}|unit circle",
    "linear_algebra": r"matrix|eigen|determinant|\\det|cayley|rank|vector space",
    "calculus": r"integral|derivative|\\int|\\frac\{d|taylor|limit",
    "ode": r"differential equation|ode\b|damping ratio|natural frequency|characteristic equation",
    "complex": r"complex|euler|phasor|imaginary|\\angle|e\^\{j",
    "probability": r"probability|variance|gaussian|normal distribution|expected value|\\mathbb\{E\}",
}
TOPIC_RE = {k: re.compile(v, re.IGNORECASE) for k, v in TOPICS.items()}


def protect_math(text: str) -> tuple[str, list[str]]:
    """Replace every math span with an atomic placeholder so splitting can't cut it."""
    spans: list[str] = []

    def keep(m: re.Match) -> str:
        spans.append(m.group(0))
        return f"\x00M{len(spans) - 1}\x00"

    return MATH_RE.sub(keep, text), spans


def restore_math(text: str, spans: list[str]) -> str:
    return re.sub(r"\x00M(\d+)\x00", lambda m: spans[int(m.group(1))], text)


def _atoms(paragraph: str, limit: int) -> list[str]:
    """Split an over-long paragraph at sentence ends (placeholders stay whole)."""
    if len(paragraph) <= limit:
        return [paragraph]
    parts = re.split(r"(?<=[.;:!?])\s+", paragraph)
    return [p for p in parts if p.strip()]


def chunk_text(text: str, chunk_size: int = 1000, chunk_overlap: int = 100) -> list[dict]:
    """LaTeX-preserving, section-aware chunking. Returns [{'text', 'section'}]."""
    protected, spans = protect_math(text)
    size = lambda s: len(restore_math(s, spans))  # noqa: E731 - measure real length

    # 1) sections by Markdown / LaTeX headings
    sections: list[tuple[str, str]] = []
    last, title = 0, ""
    for m in HEADING_RE.finditer(protected):
        if protected[last:m.start()].strip():
            sections.append((title, protected[last:m.start()]))
        title, last = m.group(1).strip(), m.end()
    sections.append((title, protected[last:]))

    chunks: list[dict] = []
    for title, body in sections:
        clean_title = re.sub(r"^#+\s*|\\(?:sub)*section\*?\{|\\chapter\*?\{|\}$", "", title).strip()
        atoms: list[str] = []
        for para in re.split(r"\n\s*\n", body):
            if para.strip():
                atoms.extend(_atoms(para.strip(), chunk_size))
        buf: list[str] = []
        for atom in atoms:
            if buf and size("\n\n".join(buf + [atom])) > chunk_size:
                chunks.append({"text": "\n\n".join(buf), "section": clean_title})
                tail = buf[-1]
                buf = [tail] if size(tail) <= chunk_overlap else []  # small overlap atom
            buf.append(atom)
        if buf:
            chunks.append({"text": "\n\n".join(buf), "section": clean_title})

    out = []
    for c in chunks:
        real = restore_math(c["text"], spans).strip()
        if real:
            header = f"[{c['section']}]\n" if c["section"] else ""
            out.append({"text": header + real, "section": c["section"]})
    return out


def describe(text: str) -> dict:
    """Metadata flags used for filtering (Chroma needs scalar values)."""
    meta = {"has_equation": bool(MATH_RE.search(text)) or bool(re.search(r"[A-Za-z]\s*=\s*\S", text))}
    kind = next((k for k, rx in KIND_RE.items() if rx.search(text)), "formula" if meta["has_equation"] else "prose")
    meta["kind"] = kind
    topics = [k for k, rx in TOPIC_RE.items() if rx.search(text)]
    meta["topics"] = ",".join(topics)
    for k in TOPICS:
        meta[f"topic_{k}"] = k in topics
    return meta


# ---------------------------------------------------------------------- loading
def load_units(path: Path):
    """Yield (page, text). Markdown/LaTeX are one unit; PDFs are per page."""
    if path.suffix.lower() == ".pdf":
        import fitz

        with fitz.open(path) as doc:
            for i, page in enumerate(doc, start=1):
                t = page.get_text("text").strip()
                if t:
                    yield i, t
    else:
        yield 1, path.read_text(encoding="utf-8", errors="replace")


def file_chunks(path: Path, chunk_size: int, chunk_overlap: int) -> list[dict]:
    rel = path.relative_to(DATA_DIR).as_posix()
    rows = []
    for page, text in load_units(path):
        for i, c in enumerate(chunk_text(text, chunk_size, chunk_overlap)):
            cid = hashlib.sha1(f"{rel}|{page}|{i}".encode()).hexdigest()
            rows.append({
                "id": cid, "text": c["text"],
                "metadata": {"source": path.name, "path": rel, "page": page, "chunk": i,
                             "section": c["section"], **describe(c["text"])},
            })
    return rows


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

    files = {p.relative_to(DATA_DIR).as_posix(): p for p in sorted(DATA_DIR.rglob("*")) if p.suffix.lower() in EXTS}
    stats = {"files": len(files), "indexed": 0, "skipped": 0, "removed": 0, "chunks_added": 0}

    for rel in [r for r in manifest if r not in files]:  # deleted from data/
        store.delete(where={"path": rel})
        rows = [r for r in rows if r["metadata"]["path"] != rel]
        manifest.pop(rel)
        stats["removed"] += 1

    for rel, path in files.items():
        fp = f"{path.stat().st_size}:{int(path.stat().st_mtime)}"
        if manifest.get(rel) == fp:
            stats["skipped"] += 1
            continue
        store.delete(where={"path": rel})
        rows = [r for r in rows if r["metadata"]["path"] != rel]
        new = file_chunks(path, chunk_size, chunk_overlap)
        for i in range(0, len(new), 256):
            batch = new[i:i + 256]
            store.add_documents([Document(page_content=r["text"], metadata=r["metadata"]) for r in batch],
                                ids=[r["id"] for r in batch])
        rows.extend(new)
        manifest[rel] = fp
        stats["indexed"] += 1
        stats["chunks_added"] += len(new)
        print(f"[INGEST] {rel}: {len(new)} chunks", flush=True)

    CHUNKS_PATH.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf-8")
    MANIFEST_PATH.write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    stats["total_chunks"] = len(rows)
    return stats


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--rebuild", action="store_true", help="drop the index and re-ingest everything")
    ap.add_argument("--chunk-size", type=int, default=1000)
    ap.add_argument("--chunk-overlap", type=int, default=100)
    a = ap.parse_args()
    print(json.dumps(ingest(a.rebuild, a.chunk_size, a.chunk_overlap), indent=2))
