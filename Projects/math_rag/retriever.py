"""Mathematics RAG: hybrid search (BM25 + dense) with metadata filtering.

* BM25 over chunks.jsonl with a LaTeX-aware tokenizer (\\int, \\frac, \\lambda... are tokens)
* Dense cosine search over the Chroma store (all-MiniLM-L6-v2)
* Reciprocal Rank Fusion (k=60) merges both rankings
* Filters: topic, kind (theorem/definition/proof/example/formula/prose),
  has_equation, source - applied to BOTH retrievers before fusion

Usage:
  python retriever.py "final value theorem" -k 5
  python retriever.py "eigenvalues of a 2x2 matrix" --topic linear_algebra --kind formula
  python retriever.py "Parseval" --answer           # also answer with local Ollama, cited
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
from functools import lru_cache

from ingest import CHUNKS_PATH, TOPICS, get_store

os.environ.setdefault("ANONYMIZED_TELEMETRY", "False")
RRF_K = 60
DEFAULT_LLM = os.environ.get("RAG_LLM_MODEL", "qwen3.5:4b")
TOKEN_RE = re.compile(r"\\[A-Za-z]+|[A-Za-z]+|\d+(?:\.\d+)?")
STOP = {"the", "a", "an", "of", "and", "or", "to", "in", "is", "for", "on", "what", "how", "with", "by", "as", "at", "be"}


def tokenize(text: str) -> list[str]:
    return [t.lower() for t in TOKEN_RE.findall(text) if t.lower() not in STOP]


@lru_cache(maxsize=1)
def _rows() -> tuple:
    if not CHUNKS_PATH.exists():
        raise SystemExit("No index yet: run  python ingest.py")
    return tuple(json.loads(l) for l in CHUNKS_PATH.read_text(encoding="utf-8").splitlines() if l.strip())


def _matches(meta: dict, filters: dict) -> bool:
    for key, val in filters.items():
        if key == "topic":
            if not meta.get(f"topic_{val}"):
                return False
        elif meta.get(key) != val:
            return False
    return True


def _chroma_where(filters: dict):
    conds = [{f"topic_{v}": True} if k == "topic" else {k: v} for k, v in filters.items()]
    if not conds:
        return None
    return conds[0] if len(conds) == 1 else {"$and": conds}


def bm25_search(query: str, filters: dict, n: int) -> list[str]:
    from rank_bm25 import BM25Okapi

    rows = [r for r in _rows() if _matches(r["metadata"], filters)]
    if not rows:
        return []
    bm25 = BM25Okapi([tokenize(r["text"]) for r in rows])
    scores = bm25.get_scores(tokenize(query))
    ranked = sorted(zip(scores, rows), key=lambda x: x[0], reverse=True)
    return [r["id"] for s, r in ranked[:n] if s > 0]


def dense_search(query: str, filters: dict, n: int) -> list[str]:
    store = get_store()
    res = store._collection.query(
        query_embeddings=[store.embeddings.embed_query(query)],
        n_results=n, where=_chroma_where(filters), include=[],
    )
    return res["ids"][0] if res["ids"] else []


def hybrid_search(query: str, k: int = 5, filters: dict | None = None, pool: int = 30) -> list[dict]:
    filters = {key: v for key, v in (filters or {}).items() if v is not None}
    if "topic" in filters and filters["topic"] not in TOPICS:
        raise ValueError(f"Unknown topic {filters['topic']!r}; choose from {sorted(TOPICS)}")
    lexical, semantic = bm25_search(query, filters, pool), dense_search(query, filters, pool)
    fused: dict[str, float] = {}
    for ranking in (lexical, semantic):
        for rank, cid in enumerate(ranking, start=1):
            fused[cid] = fused.get(cid, 0.0) + 1.0 / (RRF_K + rank)
    by_id = {r["id"]: r for r in _rows()}
    out = []
    for cid, score in sorted(fused.items(), key=lambda x: x[1], reverse=True)[:k]:
        r = by_id[cid]
        m = r["metadata"]
        out.append({
            "citation": f"[{m['source']}, p.{m['page']}]", "section": m.get("section", ""),
            "kind": m["kind"], "topics": m["topics"], "score": round(score, 5),
            "bm25_rank": lexical.index(cid) + 1 if cid in lexical else None,
            "dense_rank": semantic.index(cid) + 1 if cid in semantic else None,
            "text": r["text"], "path": m["path"],
        })
    return out


def answer(query: str, hits: list[dict], model: str = DEFAULT_LLM) -> str:
    from langchain_ollama import ChatOllama

    context = "\n\n".join(f"{h['citation']}\n{h['text']}" for h in hits)
    prompt = (
        "You are a careful mathematics tutor. Answer ONLY from the context. Keep LaTeX as-is, "
        "cite every statement with the exact citation tag printed above its excerpt, copied verbatim with the file name "
        f"(for example {hits[0]['citation'] if hits else '[file.md, p.1]'}), never a generic [source] tag, and say what is missing if the context "
        f"does not contain the answer.\n\nContext:\n{context}\n\nQuestion: {query}\n\nAnswer:"
    )
    return ChatOllama(model=model, temperature=0, reasoning=False).invoke(prompt).content


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")  # Windows console: Δ, µ, λ
    ap = argparse.ArgumentParser(description="Hybrid math retriever")
    ap.add_argument("query")
    ap.add_argument("-k", type=int, default=5)
    ap.add_argument("--topic", choices=sorted(TOPICS))
    ap.add_argument("--kind", choices=["theorem", "definition", "proof", "example", "formula", "prose"])
    ap.add_argument("--source", help="exact file name, e.g. laplace_transforms.md")
    ap.add_argument("--equations-only", action="store_true")
    ap.add_argument("--answer", action="store_true", help="generate a cited answer with Ollama")
    ap.add_argument("--model", default=DEFAULT_LLM)
    a = ap.parse_args()
    f = {"topic": a.topic, "kind": a.kind, "source": a.source, "has_equation": True if a.equations_only else None}
    hits = hybrid_search(a.query, a.k, f)
    for h in hits:
        print(f"{h['citation']} [{h['section']}] kind={h['kind']} rrf={h['score']} bm25#{h['bm25_rank']} dense#{h['dense_rank']}")
        print("   " + h["text"][:240].replace("\n", " ") + "\n")
    if a.answer:
        print("=" * 60 + "\n" + answer(a.query, hits, a.model).strip())
