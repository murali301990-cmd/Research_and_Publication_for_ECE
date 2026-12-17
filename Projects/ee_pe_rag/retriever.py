"""Electrical & Power Electronics RAG: hybrid search + unit/formula verification.

Retrieval: BM25 (chunks.jsonl) + dense (Chroma) fused with Reciprocal Rank Fusion,
filterable by topology (buck, boost, flyback, pfc, magnetics, harmonics, ...),
has_equation, has_table, source.

Verification of every retrieved chunk (deterministic, SymPy):
  * formula  - each "X = expr" is compared symbolically against reference converter
               formulas (buck/boost/flyback duty & ripple, magnetics, PF, efficiency)
               -> VERIFIED / MISMATCH / UNCHECKED (unknown quantity)
  * units    - "L = 4.7 uH", "fs = 500 kHz": the unit must match the quantity
               (L->H, C->F, fs->Hz, V->V, I->A, P->W, B->T) -> UNIT_OK / UNIT_MISMATCH
  * examples - when a chunk gives numbers for every symbol of a reference formula,
               the formula is evaluated; values must agree within 2 %
               -> EXAMPLE_OK / EXAMPLE_MISMATCH

Usage:
  python retriever.py "buck inductor ripple current" -k 5
  python retriever.py "IEEE 519 current distortion limits" --topology harmonics --tables-only
  python retriever.py "flyback output voltage" --answer        # cited answer via local Ollama
"""

from __future__ import annotations

import argparse
import json
import os
import random
import re
import sys
from functools import lru_cache

import sympy as sp

from ingest import CHUNKS_PATH, MATH_RE, TOPOLOGIES, get_store

os.environ.setdefault("ANONYMIZED_TELEMETRY", "False")
RRF_K = 60
DEFAULT_LLM = os.environ.get("RAG_LLM_MODEL", "qwen3.5:4b")
TOKEN_RE = re.compile(r"[A-Za-z]+\d*|\d+(?:\.\d+)?")
STOP = {"the", "a", "an", "of", "and", "or", "to", "in", "is", "for", "on", "what", "how", "with", "by", "as", "at", "be", "do", "i"}

# ============================================================ reference formulas
S = {n: sp.Symbol(n, positive=True) for n in
     "Vin Vout D L fs C dIL dVout Iout Pout Pin n Ns Np AL N Ipk Ae Bpk E I eta PF THD phi".split()}
g = S.__getitem__
REFERENCE = {
    "D": [("buck duty cycle", g("Vout") / g("Vin")),
          ("boost duty cycle", 1 - g("Vin") / g("Vout")),
          ("buck-boost duty cycle (magnitude)", g("Vout") / (g("Vout") + g("Vin"))),
          ("flyback duty cycle", g("Vout") / (g("Vout") + g("n") * g("Vin"))),
          ("flyback duty cycle (turns)", g("Vout") / (g("Vout") + g("Vin") * g("Ns") / g("Np")))],
    "dIL": [("buck inductor ripple", (g("Vin") - g("Vout")) * g("D") / (g("L") * g("fs"))),
            ("buck inductor ripple (off-time form)", g("Vout") * (1 - g("D")) / (g("L") * g("fs"))),
            ("boost inductor ripple", g("Vin") * g("D") / (g("L") * g("fs")))],
    "dVout": [("buck output ripple (cap only)", g("dIL") / (8 * g("fs") * g("C"))),
              ("boost output ripple (cap only)", g("Iout") * g("D") / (g("fs") * g("C")))],
    "Vout": [("buck CCM", g("D") * g("Vin")),
             ("boost CCM", g("Vin") / (1 - g("D"))),
             ("flyback CCM", g("Vin") * g("n") * g("D") / (1 - g("D"))),
             ("flyback CCM (turns)", g("Vin") * (g("Ns") / g("Np")) * g("D") / (1 - g("D"))),
             ("inverting buck-boost CCM", -g("D") * g("Vin") / (1 - g("D"))),
             ("buck-boost CCM (magnitude)", g("D") * g("Vin") / (1 - g("D")))],
    "L": [("inductance from A_L", g("AL") * g("N") ** 2)],
    "Bpk": [("peak flux density", g("L") * g("Ipk") / (g("N") * g("Ae")))],
    "E": [("inductor stored energy", g("L") * g("I") ** 2 / 2)],
    "eta": [("efficiency", g("Pout") / g("Pin"))],
    "PF": [("true power factor", sp.cos(g("phi")) / sp.sqrt(1 + g("THD") ** 2)),
           ("displacement power factor", sp.cos(g("phi")))],
}
# These quantities are judged against converter formulas only inside converter text:
# "V_out = V_in" is right for a follower, "V_out = V_in·R2/(R1+R2)" for a divider.
CONVERTER_ONLY = {"D", "dIL", "dVout", "Vout"}
CONVERTER_TOPOLOGIES = {"buck", "boost", "buck_boost", "flyback", "forward"}
EXPECTED_UNIT = {"L": "H", "C": "F", "fs": "Hz", "Vin": "V", "Vout": "V", "dVout": "V", "dIL": "A",
                 "Iout": "A", "Ipk": "A", "I": "A", "Pout": "W", "Pin": "W", "Bpk": "T", "AL": "H", "E": "J"}
PREFIX = {"G": 1e9, "M": 1e6, "k": 1e3, "": 1.0, "m": 1e-3, "µ": 1e-6, "μ": 1e-6, "u": 1e-6, "n": 1e-9, "p": 1e-12}

# Symbol spelling variants -> canonical name (applied after LaTeX clean-up).
ALIASES = [
    (r"\b(?:d|Δ)\s*I_?\{?L\}?\b|\bdI\b", "dIL"), (r"\b(?:d|Δ)\s*V_?\{?(?:out|o|OUT)\}?\b|\bdV\b", "dVout"),
    (r"\bV_?\{?(?:out|o|OUT|O)\}?(?![A-Za-z])", "Vout"), (r"\bV_?\{?(?:in|IN|i)\}?(?![A-Za-z])", "Vin"),
    (r"\bf_?\{?(?:sw|s|SW)\}?(?![A-Za-z])", "fs"), (r"\bI_?\{?(?:out|o|OUT)\}?(?![A-Za-z])", "Iout"),
    (r"\bP_?\{?(?:out|o)\}?(?![A-Za-z])", "Pout"), (r"\bP_?\{?in\}?(?![A-Za-z])", "Pin"),
    (r"\bN_?\{?s\}?(?![A-Za-z])", "Ns"), (r"\bN_?\{?p\}?(?![A-Za-z])", "Np"),
    (r"\bA_?\{?L\}?(?![A-Za-z])", "AL"), (r"\bA_?\{?e\}?(?![A-Za-z])", "Ae"),
    (r"\bI_?\{?(?:pk|peak)\}?(?![A-Za-z])", "Ipk"), (r"\bB_?\{?(?:pk|peak|max)\}?(?![A-Za-z])", "Bpk"),
    (r"η|\\eta\b", "eta"), (r"φ|\\phi\b|\\varphi\b", "phi"),
]


def canonical(expr: str) -> str:
    s = expr.strip().strip("`$ ").replace("\\left", "").replace("\\right", "").replace("|", "")
    s = re.sub(r"\\[,;! ]", " ", s)
    for _ in range(4):  # \frac{a}{b} -> ((a)/(b)), nested-safe for shallow nesting
        s = re.sub(r"\\[dt]?frac\{([^{}]*(?:\{[^{}]*\}[^{}]*)*)\}\{([^{}]*(?:\{[^{}]*\}[^{}]*)*)\}", r"((\1)/(\2))", s)
    s = re.sub(r"\\sqrt\{([^{}]*)\}", r"sqrt(\1)", s)
    s = s.replace("\\cdot", "*").replace("\\times", "*").replace("·", "*").replace("×", "*").replace("−", "-")
    s = s.replace("\\Delta", "Δ").replace("\\cos", "cos ").replace("\\mathrm", "").replace("^", "**")
    for pat, rep in ALIASES:
        s = re.sub(pat, rep, s)
    s = re.sub(r"_\{(\w+)\}", r"_\1", s)
    return s.replace("{", "(").replace("}", ")")


def _parse(text: str):
    from sympy.parsing.sympy_parser import (function_exponentiation, implicit_application,
                                            implicit_multiplication, parse_expr,
                                            standard_transformations)
    local = dict(S, cos=sp.cos, sqrt=sp.sqrt)
    return parse_expr(text, local_dict=local, transformations=standard_transformations + (implicit_multiplication, implicit_application, function_exponentiation))


def _same(a, b) -> bool:
    try:
        if sp.simplify(a - b) == 0:
            return True
    except Exception:
        pass
    syms = sorted(a.free_symbols | b.free_symbols, key=str)
    rnd = random.Random(7)
    for _ in range(4):  # numeric fallback with D, THD in (0,1)
        vals = {s: rnd.uniform(0.1, 0.9) if str(s) in {"D", "THD", "phi"} else rnd.uniform(1, 50) for s in syms}
        try:
            x, y = complex(a.subs(vals)), complex(b.subs(vals))
        except Exception:
            return False
        if abs(x - y) > 1e-9 * max(1.0, abs(y)):
            return False
    return True


LHS_RE = re.compile(r"(?:^|(?<=[\s(`$:,]))([A-Za-zΔη][\w{}\\Δ]*?)\s*=(?!=)", re.M)
RHS_STOP_RE = re.compile(r"[\n;`$]|,\s|\.\s|\.$")


OPERATORS = set("×*·/+-−^∙⋅")


def _is_term(text: str, start: int) -> bool:
    """True when the symbol at `start` ends a product/quotient ("C·ΔV/I = ..."), not a definition."""
    before = text[:start].rstrip(" \t")
    return bool(before) and before[-1] in OPERATORS


def equations(plain: str) -> list[tuple[str, str]]:
    """Every "X = rhs" in the text; each rhs ends at the next equation, a stop char, or prose."""
    marks = list(LHS_RE.finditer(plain))
    out = []
    for i, m in enumerate(marks):
        if _is_term(plain, m.start(1)):
            continue
        rhs = plain[m.end(): marks[i + 1].start(1) if i + 1 < len(marks) else len(plain)]
        stop = RHS_STOP_RE.search(rhs)
        out.append((m.group(1), rhs[:stop.start()] if stop else rhs))
    return out


MATH_WORDS = {"cos", "sin", "tan", "sqrt", "exp", "log", "ln", "frac", "dfrac", "tfrac", "cdot", "times",
              "left", "right", "phi", "varphi", "eta", "delta", "pi", "out", "in", "sw", "pk", "peak", "max"}
NUMERIC_VALUE_RE = re.compile(r"^\s*-?\d+(?:\.\d+)?\s*[A-Za-zµμΩ%]{0,4}\s*$")


def _trim_prose(rhs: str) -> str:
    """Cut the right-hand side where English prose starts ("... and the ripple is")."""
    for m in re.finditer(r"(?<![\\\w])([a-z]{3,})\b", rhs):
        if m.group(1) not in MATH_WORDS:
            return rhs[:m.start()].rstrip(" ,;:")
    return rhs


def verify_formulas(text: str) -> list[dict]:
    from ingest import topologies

    converter = bool(CONVERTER_TOPOLOGIES & set(topologies(text)))
    plain = MATH_RE.sub(lambda m: m.group(0).strip("$").replace("\\[", "").replace("\\]", ""), text)
    plain = re.sub(r"\\Delta\s*|Δ\s+", "Δ", plain)  # "\Delta I_L" / "Δ I_L" -> "ΔI_L"
    results, seen = [], set()
    for lhs_raw, rhs_raw in equations(plain):
        rhs_raw = _trim_prose(rhs_raw)
        if not rhs_raw.strip() or NUMERIC_VALUE_RE.match(rhs_raw):
            continue  # a numeric value such as "3.3 V": handled by the unit/example checks
        lhs, rhs = canonical(lhs_raw), canonical(rhs_raw)
        if lhs not in REFERENCE or not re.search(r"[A-Za-z]", rhs) or (lhs, rhs) in seen:
            continue  # unknown quantity, or a numeric value (checked by verify_examples)
        seen.add((lhs, rhs))
        try:
            expr = _parse(rhs)
        except Exception:
            results.append({"equation": f"{lhs_raw} = {rhs_raw.strip()}", "status": "UNCHECKED", "reason": "unparsable"})
            continue
        known = set().union(*(ref.free_symbols for _, ref in REFERENCE[lhs]))
        if lhs in CONVERTER_ONLY and not converter:
            results.append({"equation": f"{lhs_raw} = {rhs_raw.strip()}", "status": "UNCHECKED",
                            "reason": "not converter context"})
            continue
        if not expr.free_symbols or not expr.free_symbols <= known:  # another quantity's definition (e.g. inverter leg duty)
            results.append({"equation": f"{lhs_raw} = {rhs_raw.strip()}", "status": "UNCHECKED",
                            "reason": "uses symbols outside the reference forms"})
            continue
        match = next((name for name, ref in REFERENCE[lhs] if _same(expr, ref)), None)
        results.append({"equation": f"{lhs_raw} = {rhs_raw.strip()}",
                        "status": "VERIFIED" if match else "MISMATCH",
                        "reason": match or f"no standard form of {lhs} matches"})
    return results


VALUE_RE = re.compile(r"([A-Za-zΔη][\w{}\\Δ]*)\s*(?:=|≈)\s*(-?\d+(?:\.\d+)?)[ \t]*(G|M|k|m|µ|μ|u|n|p)?[ \t]*(V|A|Hz|H|F|W|T|J|Ω|ohm)?(?![\w/])")


def numeric_values(text: str) -> tuple[dict, list[dict]]:
    values, unit_checks = {}, []
    for m in VALUE_RE.finditer(text):
        sym_raw, num, pre, unit = m.groups()
        after = text[m.end():].lstrip(" \t")
        if _is_term(text, m.start(1)) or (after and after[0] in OPERATORS):
            continue  # part of a calculation chain ("400 µV·s × f_sw = ...", "E = 33 V × ∫I dt")
        sym = canonical(sym_raw)
        if sym not in S:
            continue
        exp = EXPECTED_UNIT.get(sym)
        if unit and exp:
            unit_checks.append({"value": f"{sym_raw} = {num} {pre}{unit}", "expected": exp,
                                "status": "UNIT_OK" if unit == exp else "UNIT_MISMATCH"})
        if pre and not unit:  # "0.00005 m²": a bare letter after a number is not an SI prefix
            pre = ""
        values[sym] = float(num) * PREFIX.get(pre or "", 1.0)
    return values, unit_checks


def verify_examples(values: dict) -> list[dict]:
    out = []
    for lhs, refs in REFERENCE.items():
        if lhs not in values:
            continue
        candidates = [(n, r) for n, r in refs if all(str(s) in values for s in r.free_symbols)]
        if not candidates:
            continue
        got = values[lhs]
        evaluated = [(n, float(r.subs({S[k]: v for k, v in values.items() if k in S}))) for n, r in candidates]
        ok = [(n, v) for n, v in evaluated if abs(v - got) <= 0.02 * max(abs(v), 1e-12)]
        name, val = ok[0] if ok else evaluated[0]
        out.append({"check": f"{lhs} = {got:g}", "formula": name, "computed": float(f"{val:.4g}"),
                    "status": "EXAMPLE_OK" if ok else "EXAMPLE_MISMATCH"})
    return out


def verify(text: str) -> dict:
    values, units = numeric_values(text)
    report = {"formulas": verify_formulas(text), "units": units, "examples": verify_examples(values)}
    flat = [r["status"] for part in report.values() for r in part]
    report["summary"] = ("FAIL" if any("MISMATCH" in s for s in flat)
                         else "PASS" if any(s in {"VERIFIED", "UNIT_OK", "EXAMPLE_OK"} for s in flat) else "N/A")
    return report


# ================================================================== retrieval
def tokenize(text: str) -> list[str]:
    return [t.lower() for t in TOKEN_RE.findall(text) if t.lower() not in STOP]


@lru_cache(maxsize=1)
def _rows() -> tuple:
    if not CHUNKS_PATH.exists():
        raise SystemExit("No index yet: run  python ingest.py")
    return tuple(json.loads(l) for l in CHUNKS_PATH.read_text(encoding="utf-8").splitlines() if l.strip())


def _matches(meta: dict, f: dict) -> bool:
    return all(meta.get(f"topo_{v}") if k == "topology" else meta.get(k) == v for k, v in f.items())


def _where(f: dict):
    conds = [{f"topo_{v}": True} if k == "topology" else {k: v} for k, v in f.items()]
    return None if not conds else conds[0] if len(conds) == 1 else {"$and": conds}


@lru_cache(maxsize=1)
def _bm25():
    """Built once per process over the whole corpus; filters are applied as a mask on the scores."""
    from rank_bm25 import BM25Okapi

    return BM25Okapi([tokenize(r["text"]) for r in _rows()])


def bm25_search(query: str, f: dict, n: int) -> list[str]:
    rows = _rows()
    if not rows:
        return []
    scores = _bm25().get_scores(tokenize(query))
    ranked = sorted(((s, r) for s, r in zip(scores, rows) if s > 0 and _matches(r["metadata"], f)),
                    key=lambda x: x[0], reverse=True)
    return [r["id"] for _, r in ranked[:n]]


def dense_search(query: str, f: dict, n: int) -> list[str]:
    store = get_store()
    res = store._collection.query(query_embeddings=[store.embeddings.embed_query(query)],
                                  n_results=n, where=_where(f), include=[])
    return res["ids"][0] if res["ids"] else []


def hybrid_search(query: str, k: int = 5, filters: dict | None = None, pool: int = 30, check: bool = True) -> list[dict]:
    f = {key: v for key, v in (filters or {}).items() if v is not None}
    if "topology" in f and f["topology"] not in TOPOLOGIES:
        raise ValueError(f"Unknown topology {f['topology']!r}; choose from {sorted(TOPOLOGIES)}")
    lexical, semantic = bm25_search(query, f, pool), dense_search(query, f, pool)
    fused: dict[str, float] = {}
    for ranking in (lexical, semantic):
        for rank, cid in enumerate(ranking, start=1):
            fused[cid] = fused.get(cid, 0.0) + 1.0 / (RRF_K + rank)
    by_id = {r["id"]: r for r in _rows()}
    hits = []
    for cid, score in sorted(fused.items(), key=lambda x: x[1], reverse=True)[:k]:
        r, m = by_id[cid], by_id[cid]["metadata"]
        hit = {"citation": f"[{m['source']}, p.{m['page']}]", "section": m.get("section", ""),
               "topologies": m["topologies"], "units": m["units"], "score": round(score, 5),
               "bm25_rank": lexical.index(cid) + 1 if cid in lexical else None,
               "dense_rank": semantic.index(cid) + 1 if cid in semantic else None,
               "text": r["text"], "path": m["path"]}
        if check:
            hit["verification"] = verify(r["text"])
        hits.append(hit)
    return hits


def answer(query: str, hits: list[dict], model: str = DEFAULT_LLM) -> str:
    from langchain_ollama import ChatOllama

    hits = [h for h in hits if h.get("verification", {}).get("summary") != "FAIL"]  # withheld: wrong formula/unit
    if not hits:
        return "No retrieved excerpt passed formula/unit verification, so no answer is given."
    blocks = []
    for h in hits:
        v = h.get("verification", {})
        note = f"(verification: {v.get('summary', 'N/A')})"
        body = re.sub(r"^\[[^\]\n]*\]\n", "", h["text"])  # drop the retrieval header so the citation is the only tag
        blocks.append(f"{h['citation']} {note}\n{body}")
    prompt = (
        "You are a power electronics design engineer. Answer ONLY from the context. Cite every fact with "
        "the exact citation tag printed above that excerpt, copied verbatim with the file name (for "
        f"example {hits[0]['citation'] if hits else '[file.pdf, p.3]'}), never a generic [source] tag. Give equations with units, never invent limits or part values. Say what is missing if the context is insufficient.\n\n"
        "Context:\n" + "\n\n".join(blocks) + f"\n\nQuestion: {query}\n\nAnswer:"
    )
    return ChatOllama(model=model, temperature=0, reasoning=False).invoke(prompt).content


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")  # Windows console: Δ, µ, λ
    ap = argparse.ArgumentParser(description="Hybrid EE/PE retriever with formula & unit verification")
    ap.add_argument("query")
    ap.add_argument("-k", type=int, default=5)
    ap.add_argument("--topology", choices=sorted(TOPOLOGIES))
    ap.add_argument("--source")
    ap.add_argument("--equations-only", action="store_true")
    ap.add_argument("--tables-only", action="store_true")
    ap.add_argument("--answer", action="store_true", help="generate a cited answer with Ollama")
    ap.add_argument("--model", default=DEFAULT_LLM)
    a = ap.parse_args()
    f = {"topology": a.topology, "source": a.source,
         "has_equation": True if a.equations_only else None, "has_table": True if a.tables_only else None}
    hits = hybrid_search(a.query, a.k, f)
    for h in hits:
        v = h["verification"]
        print(f"{h['citation']} [{h['section']}] topo={h['topologies'] or '-'} rrf={h['score']} verify={v['summary']}")
        for item in v["formulas"] + v["units"] + v["examples"]:
            print(f"     {item['status']:<17}{item.get('equation') or item.get('value') or item.get('check')}"
                  f"   {item.get('reason') or item.get('formula') or ''}")
        print("   " + h["text"][:220].replace("\n", " ") + "\n")
    if a.answer:
        print("=" * 60 + "\n" + answer(a.query, hits, a.model).strip())
