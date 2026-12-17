"""Electrical & Power Electronics RAG: 5 benchmark queries + verifier & chunker checks.

Retrieval-only and deterministic (no LLM).
Per query: hit@k, reciprocal rank, keyword coverage, and - for formula queries -
the named reference formula must be VERIFIED in the retrieved text.
Also checks that the verifier CATCHES planted errors (wrong formula, wrong unit,
inconsistent worked example) and that the chunker keeps tables / equations whole.

Run:  python eval_test.py            (or:  pytest eval_test.py)
"""

from __future__ import annotations

import sys

from ingest import CHUNKS_PATH, chunk_text
from retriever import _rows, hybrid_search, verify

K = 5
BENCHMARK = [
    {"q": "buck converter inductor ripple current equation",
     "source": "buck_converter_design.md", "keywords": ["ΔI_L", "f_s"], "must_verify": "buck inductor ripple"},
    {"q": "boost converter duty cycle for 5 V to 12 V",
     "source": "boost_converter_design.md", "keywords": ["D = 1 - V_in / V_out"], "must_verify": "boost duty cycle"},
    {"q": "flyback output voltage turns ratio CCM",
     "source": "flyback_converter_design.md", "keywords": ["N_s/N_p"], "must_verify": "flyback CCM (turns)"},
    {"q": "IEEE 519 current distortion TDD limit for short-circuit ratio below 20",
     "source": "pfc_harmonics_ieee519.md", "keywords": ["TDD", "< 20 | 4.0"], "must_verify": None},
    {"q": "check inductor core saturation peak flux density",
     "source": "inductor_magnetics_design.md", "keywords": ["B_pk", "saturation"], "must_verify": "peak flux density"},
]
THRESHOLDS = {"hit_rate": 0.8, "mrr": 0.6, "keyword_coverage": 0.8, "verified_rate": 1.0}

# Planted errors the verifier must catch, and correct statements it must pass.
VERIFIER_CASES = [
    ("Buck converter: D = V_in / V_out", "FAIL"),                   # inverted buck duty
    ("Unity follower: V_out = V_in", "N/A"),                       # not converter text: left unjudged
    ("ΔI_L = V_in·D / (L·f_s) for the buck stage", "PASS"),         # = boost form, a valid standard form
    ("L = 22 µF", "FAIL"),                                         # inductance given in farads
    ("V_in = 12 V, V_out = 3.3 V, D = 0.5", "FAIL"),                # inconsistent worked example
    ("V_in = 48 V, n = 0.25, D = 0.4, V_out = 8 V", "PASS"),        # consistent flyback example
    (r"PF = \frac{\cos\phi}{\sqrt{1+THD^2}}", "PASS"),              # LaTeX form
]


def run_benchmark(k: int = K) -> dict:
    rows = []
    for case in BENCHMARK:
        hits = hybrid_search(case["q"], k=k)
        files = [h["path"].split("/")[-1] for h in hits]
        rank = files.index(case["source"]) + 1 if case["source"] in files else None
        text = "\n".join(h["text"] for h in hits)
        kw = sum(kw.lower() in text.lower() for kw in case["keywords"]) / len(case["keywords"])
        verified = None
        if case["must_verify"]:
            names = {f["reason"] for h in hits for f in h["verification"]["formulas"] if f["status"] == "VERIFIED"}
            verified = case["must_verify"] in names
        failing = [h["citation"] for h in hits if h["verification"]["summary"] == "FAIL"]
        rows.append({"q": case["q"], "rank": rank, "rr": 1 / rank if rank else 0.0, "kw": kw,
                     "verified": verified, "failing": failing, "top": hits[0]["citation"] if hits else "-"})
    n, checked = len(rows), [r for r in rows if r["verified"] is not None]
    return {"rows": rows,
            "hit_rate": sum(r["rank"] is not None for r in rows) / n,
            "mrr": sum(r["rr"] for r in rows) / n,
            "keyword_coverage": sum(r["kw"] for r in rows) / n,
            "verified_rate": sum(r["verified"] for r in checked) / len(checked) if checked else 1.0,
            "corpus_failures": sorted({c for r in rows for c in r["failing"]})}


def verifier_results() -> list[tuple[str, str, str]]:
    return [(text, want, verify(text)["summary"]) for text, want in VERIFIER_CASES]


def chunker_problems() -> list[str]:
    problems = []
    for r in _rows():
        t = r["text"]
        if "| < 20 |" in t and "| > 1000 |" not in t:
            problems.append(f"IEEE 519 current table split in {r['metadata']['path']}")
    eq_doc = "## Ripple\n\nThe ripple is:\n\nΔI_L = (V_in - V_out)·D / (L·f_s)\n\nwhere\n- L is the inductor\n\n" + ("Filler text. " * 120)
    first = chunk_text(eq_doc, chunk_size=300, chunk_overlap=50)[0]["text"]
    if not ("The ripple is:" in first and "ΔI_L" in first and "where" in first):
        problems.append("equation separated from its lead-in or 'where' definitions")
    return problems


# ------------------------------------------------------------------ pytest API
def test_retrieval_benchmark():
    res = run_benchmark()
    for metric, floor in THRESHOLDS.items():
        assert res[metric] >= floor, f"{metric}={res[metric]:.2f} < {floor}"
    assert not res["corpus_failures"], res["corpus_failures"]


def test_verifier_catches_errors():
    for text, want, got in verifier_results():
        assert got == want, f"{text!r}: expected {want}, got {got}"


def test_chunker_keeps_units_whole():
    assert not chunker_problems()


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")  # Windows console: Δ, µ, λ
    if not CHUNKS_PATH.exists():
        sys.exit("No index yet: run  python ingest.py")
    res = run_benchmark()
    print(f"{'#':<3}{'rank':<6}{'kw':<6}{'formula':<9}{'top hit':<36}query")
    for i, r in enumerate(res["rows"], 1):
        v = "-" if r["verified"] is None else ("OK" if r["verified"] else "MISSING")
        print(f"{i:<3}{str(r['rank'] or 'miss'):<6}{r['kw']:<6.2f}{v:<9}{r['top']:<36}{r['q']}")
    print(f"\nhit@{K}={res['hit_rate']:.2f}  MRR={res['mrr']:.2f}  keyword_coverage={res['keyword_coverage']:.2f}"
          f"  formula_verified={res['verified_rate']:.2f}")
    print("Retrieved chunks failing verification:", ", ".join(res["corpus_failures"]) or "none")
    print("\nVerifier sanity checks:")
    vres = verifier_results()
    for text, want, got in vres:
        print(f"  {'ok ' if got == want else 'BAD'} expected {want:<4} got {got:<4} {text}")
    probs = chunker_problems()
    print("Chunker:", "OK, tables and equation blocks kept whole" if not probs else "; ".join(probs))
    ok = (all(res[m] >= f for m, f in THRESHOLDS.items()) and not res["corpus_failures"]
          and all(g == w for _, w, g in vres) and not probs)
    print("RESULT:", "PASS" if ok else "FAIL")
    sys.exit(0 if ok else 1)
