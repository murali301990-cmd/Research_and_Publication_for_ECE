"""Mathematics RAG: 5 benchmark queries + LaTeX-chunker integrity check.

Retrieval-only and deterministic (no LLM), so it can gate changes in CI.
Per query: hit@k (expected file in top-k), reciprocal rank, and keyword coverage
(the expected terms appear in the retrieved text).

Run:  python eval_test.py            (or:  pytest eval_test.py)
"""

from __future__ import annotations

import sys

from ingest import CHUNKS_PATH, MATH_RE, chunk_text
from retriever import _rows, hybrid_search

K = 5
BENCHMARK = [
    {"q": "final value theorem steady state of a step response",
     "source": "laplace_transforms.md", "keywords": ["final value", r"\lim_{s\to 0} sF(s)"]},
    {"q": "Parseval's theorem average power of periodic signal harmonics",
     "source": "fourier_series.tex", "keywords": ["Parseval", "|c_n|^2"]},
    {"q": "how do I find the eigenvalues of a 2x2 matrix from trace and determinant",
     "source": "linear_algebra.md", "keywords": ["characteristic polynomial", r"\operatorname{tr}(A)"]},
    {"q": "percent overshoot damping ratio underdamped second order step response",
     "source": "ode_and_z_transform.tex", "keywords": ["M_p", r"\zeta"]},
    {"q": "variance of a random variable expected value formula",
     "source": "complex_and_probability.md", "keywords": ["Var", r"\mathbb{E}[X^2]"]},
]
THRESHOLDS = {"hit_rate": 0.8, "mrr": 0.6, "keyword_coverage": 0.8}


def run_benchmark(k: int = K) -> dict:
    rows = []
    for case in BENCHMARK:
        hits = hybrid_search(case["q"], k=k)
        files = [h["path"].split("/")[-1] for h in hits]
        rank = files.index(case["source"]) + 1 if case["source"] in files else None
        text = "\n".join(h["text"] for h in hits)
        found = [kw for kw in case["keywords"] if kw.lower() in text.lower()]
        rows.append({"q": case["q"], "rank": rank, "rr": 1 / rank if rank else 0.0,
                     "kw": len(found) / len(case["keywords"]), "top": hits[0]["citation"] if hits else "-"})
    n = len(rows)
    return {"rows": rows, "hit_rate": sum(r["rank"] is not None for r in rows) / n,
            "mrr": sum(r["rr"] for r in rows) / n, "keyword_coverage": sum(r["kw"] for r in rows) / n}


def broken_math_chunks() -> list[str]:
    """Chunks whose $ / \\begin / \\[ delimiters are unbalanced -> an equation was cut."""
    bad = []
    for r in _rows():
        body = MATH_RE.sub("", r["text"])
        if body.replace(r"\$", "").count("$") or "\\begin{equation" in body or "\\[" in body:
            bad.append(r["metadata"]["path"] + f" chunk {r['metadata']['chunk']}")
    return bad


# ------------------------------------------------------------------ pytest API
def test_retrieval_benchmark():
    res = run_benchmark()
    for metric, floor in THRESHOLDS.items():
        assert res[metric] >= floor, f"{metric}={res[metric]:.2f} < {floor}"


def test_chunker_never_splits_math():
    long_eq = "Intro text. " * 60 + "$$" + " + ".join(f"x_{i}" for i in range(200)) + "$$" + " Outro." * 60
    for c in chunk_text(long_eq, chunk_size=300, chunk_overlap=50):
        assert c["text"].count("$$") in (0, 2), "display equation was split"
    assert not broken_math_chunks()


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")  # Windows console: Δ, µ, λ
    if not CHUNKS_PATH.exists():
        sys.exit("No index yet: run  python ingest.py")
    res = run_benchmark()
    print(f"{'#':<3}{'rank':<6}{'kw':<6}{'top hit':<38}query")
    for i, r in enumerate(res["rows"], 1):
        print(f"{i:<3}{str(r['rank'] or 'miss'):<6}{r['kw']:<6.2f}{r['top']:<38}{r['q']}")
    print(f"\nhit@{K}={res['hit_rate']:.2f}  MRR={res['mrr']:.2f}  keyword_coverage={res['keyword_coverage']:.2f}")
    bad = broken_math_chunks()
    print(f"LaTeX integrity: {'OK, no equation split across chunks' if not bad else 'BROKEN: ' + ', '.join(bad)}")
    ok = all(res[m] >= f for m, f in THRESHOLDS.items()) and not bad
    print("RESULT:", "PASS" if ok else "FAIL")
    sys.exit(0 if ok else 1)
