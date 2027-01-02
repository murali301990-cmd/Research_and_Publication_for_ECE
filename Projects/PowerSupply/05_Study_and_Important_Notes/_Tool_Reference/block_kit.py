"""Block-by-block tables of a module: how to fill each block, and what each block does with a real number.

  import block_kit as bk;  bk.setup("T01")
  bk.build(sub)                      library location, every field, its number and how the number is made       (from <tag>/model_blocks.json)
  bk.check(sub, run, moment, rows)   one row per block: rule, numbers, result by hand, result of the model     (from <tag>/trace_<run>.json, written by trace_model.m)
  bk.states(sub, moments, rows)      logic blocks at several moments
The hand value is calculated from the text that is printed, so text and number cannot differ. The build stops when a hand value and the model differ,
when a field has no explanation in ORIGIN, or when a block of the module is in no table.
"""
import json, math, re
from html import escape
from pathlib import Path
import step_kit as sk

HERE = Path(__file__).resolve().parent
PORTS = {"PMIOPort", "Inport", "Outport"}
M = {}
SEEN = {}


def setup(tag):
    j = lambda n: json.loads((HERE / tag / f"model_{n}.json").read_text(encoding="utf-8"))
    M.clear(); SEEN.clear(); M.update(tag=tag, blocks=j("blocks"), val=j("values"), mask=j("masks"), runs={}); fill_origin(); sk.setup(M)


def run(name):
    if name not in M["runs"]:
        d = json.loads((HERE / M["tag"] / f"trace_{name}.json").read_text(encoding="utf-8")); L = lambda y: y if isinstance(y, list) else [y]
        M["runs"][name] = {q["name"]: L(q["y"]) for q in L(d["part"]) + L(d["sig"])}; M.setdefault("dt", {})[name] = d.get("dt", 1e-4)
    return M["runs"][name]


class Group:                                                             # AcIn.tau_f inside a formula
    def __init__(s, d): s.__dict__.update(d)


# ---------------------------------------------------------------- numbers and formulas
KEEP = {"V", "A", "W", "VA", "Hz"}
def Q(x, u=""):
    """4 significant digits and a readable prefix."""
    if u == "yes/no": return str(int(x))
    f = lambda z: (f"{z:.5g}" if 1000 <= abs(z) < 1e5 else f"{float(f'{z:.4g}'):,.0f}".replace(",", " ") if 1e5 <= abs(z) < 1e8 else f"{z:.4g}").replace("-", "−")
    if x == 0: return f"0 {u}".strip()
    if not u or u in ("°", "A²s", "A²", "V²", "nF", "W/V", "W/(V·s)", "V/V", "samples", "steps", "K"):
        if abs(x) < 1e-3 and not u: m, e = f"{x:.3e}".split("e"); return f"{float(m):.4g}".replace("-", "−") + f" · 10<sup>{'−' if int(e) < 0 else ''}{abs(int(e))}</sup>"
        return re.sub(r"(.+)e\+0?(\d+)", r"\1 · 10<sup>\2</sup>", f(x)) + (f" {u}" if u else "")
    if u in KEEP and 1 <= abs(x) < 1e4: return f"{f(x)} {u}"
    e = max(-15, min(9, 3 * math.floor(math.log10(abs(x) * 1.0000001) / 3)))
    return f"{f(x / 10**e)} { {-15: 'f', -12: 'p', -9: 'n', -6: 'µ', -3: 'm', 0: '', 3: 'k', 6: 'M', 9: 'G'}[e]}{u}"


def typed(x):
    """The number as it is typed into the field: 0.24, 477.5e-6"""
    if x == 0 or 1e-2 <= abs(x) < 1e5: return f"{x:.4g}" if abs(x) < 1e4 else f"{x:.0f}"
    e = 3 * math.floor(math.log10(abs(x) * 1.0000001) / 3); return f"{x / 10**e:.4g}e{e}"


def names(L): return ", ".join(L).replace("_", "_<wbr>")


def formula(t, env, only=False):
    """'[AcIn.R_L|Ω] · [i|A]' -> (text with numbers, value). 'text ⇒ formula' prints only the text."""
    if "⇒" in t: a, b = t.split("⇒"); return formula(a, env, True), formula(b, env)[1]
    e = {**{k: Group(v) for k, v in M["val"].items()}, **env}
    ev = lambda s: eval(s, {"math": math, "round": round, "abs": abs, "floor": math.floor, "at": lambda x, k=1: x[k - 1]}, e)
    part = lambda m: (lambda q: [q[0].split("~")[0], q[1]])(m[1].rsplit("|", 1) if "|" in m[1] else [m[1], ""])      # ~name: see step_kit.py
    text = re.sub(r"\[([^\[\]]+)\]", lambda m: Q(ev(part(m)[0]), part(m)[1]), t)
    text = re.sub(r"−(−[\d.]+(?: ?[^\s·)]+)?)", r"−(\1)", text)
    if only: return text
    c = re.sub(r"\[([^\[\]]+)\]", lambda m: f"({ev(part(m)[0])!r})", t)
    for a, b in (("·", "*"), ("−", "-"), ("√", "sqrt"), ("²", "**2"), ("π", "pi")): c = c.replace(a, b)
    c = re.sub(r"(\d)\s*pi", r"\1*pi", c)
    return text, eval(c, {"sqrt": math.sqrt, "pi": math.pi, "asin": math.asin, "sin": math.sin, "cos": math.cos, "tan": math.tan, "ln": math.log, "exp": math.exp, "round": round, "max": max, "min": min, "floor": math.floor})


# ---------------------------------------------------------------- how to fill the blocks
ORIGIN = {}
def fill_origin():
    import block_origin as O
    ORIGIN.clear(); ORIGIN.update(O.ORIGIN); ORIGIN.update(O.TOPIC.get(M["tag"], {}))             # a topic may explain the same field in its own way


NEED = '<div class="need"></div>'                                       # keeps the head of a table together with its first rows
UNIT = {"ohm": "Ω", "Ohm": "Ω", "1/Ohm": "S", "-": "", "1": "", "A^2*s": "A²s", "W/(V*s)": "W/(V·s)", "deg": "°", "A^2": "A²", "1/s": "", "1/(A*s)": "1/(A·s)", "C": "°C"}
LIB = {"simulink": "Simulink", "ee_lib": "Simscape → Electrical", "fl_lib": "Simscape → Foundation Library", "nesl_utility": "Simscape → Utilities"}
def lib(p): a, *b = p.split("/"); return " → ".join([LIB[a], *map(escape, b)])
def same(a, b): return abs(a - b) <= 1e-3 * max(abs(a), abs(b)) + 1e-15


def field(f, sub):
    """One field: label, text to write, number, origin; None = a plain setting without a calculation."""
    full = str(f["full"]); n = f["number"]
    if not re.search(r"\b(AcIn|Grid|Down|Boost|SimCtrl|Fe|Specs|Ctrl|Pfc|Bus|Iso|Up|Dc|DCDC)\.", full): return None
    assert full in ORIGIN, f"{sub}: no origin for {full}"
    o = ORIGIN[full]; note = ""
    m = [q for q in M["mask"] if q["sub"] == sub and q["value"] == full.lstrip("-")]
    u = re.fullmatch(r".* \(([^()]*(?:\([^()]*\))?[^()]*)\)", m[0]["prompt"])[1] if m else f["unit"]
    u = UNIT.get(u, u)
    if not o.startswith("#"):
        o, _, note = o.partition(";"); t, v = formula(o, {})
        w = n[0] if isinstance(n, list) else n
        assert same(v, w), f"{full}: by hand {v}, in the model {w}"
        o = t + (";" + note if note else "")
    if isinstance(n, list): num = (f"{len(n)} × {typed(n[0])}" if max(n) == min(n) else f"{len(n)} values, {typed(min(n))} to {typed(max(n))} {u}") if len(n) > 4 else "[" + " &nbsp;".join(typed(z) for z in n) + "]"
    else: num = f"{typed(n)} {u}"
    lab = {"vc": "Initial target, capacitor voltage", "const": "Constant value"}.get(f["param"], f["prompt"].rstrip(":"))
    return escape(lab), f["value"], num, o.lstrip("# ")


SETTING = {"vc_specify": "tick the initial target of the capacitor voltage", "i_L_specify": "tick the initial target of the current", "VariableName": "Variable name: {v}", "UseLocalSolver": "tick <b>Use local solver</b>, type Backward Euler", "prm": "Parameterization: rated current and I²t",
           "LimitOutput": "tick <b>Limit output</b>", "ExternalReset": "External reset: {v}", "relop": "Operator: {v}"}
def build(sub, order=()):
    B = [b for b in M["blocks"] if b["sub"] == sub]; assert B, sub
    at = {n: i for i, n in enumerate(order)}; G = {}
    for b in sorted(B, key=lambda b: (at.get(b["name"], 999), b["x"], b["y"])):
        if b["type"] in PORTS: continue
        F = b["fields"]; F = F if isinstance(F, list) else [F]
        G.setdefault((b["lib"], json.dumps([[f["param"], f["value"]] for f in F])), ([], F))[0].append(b["name"])
    rows = []
    for (p, _), (blk, F) in G.items():
        R = []; plain = []
        for f in F:
            r = field(f, sub)
            if r: R.append(r)
            elif f["param"] != "OutDataTypeStr" or f["value"] != "double": plain.append(SETTING.get(f["param"], escape(f["prompt"].rstrip(":")) + ": {v}").replace("{v}", f"<code>{escape(str(f['value']))}</code>"))
            else: plain.append("Output data type: <code>double</code>")
        L = [f"<td>{a}</td><td><code>{escape(v)}</code></td><td>{n}</td><td>{o}</td>" for a, v, n, o in R]
        if plain: L.append(f'<td colspan="4">{"; ".join(plain)}</td>')
        if not L: L = ['<td colspan="4">nothing to fill in, the library values stay</td>']
        k = len(L); rows.append("<tbody>" + f'<tr><td rowspan="{k}"><b>{names(sorted(blk))}</b></td><td rowspan="{k}">{lib(p)}</td>' + "</tr><tr>".join(L) + "</tr></tbody>")
    return NEED + f'<table class="bk"><caption>Build <code>{sub}</code>: where each block is, and what to write into it</caption><thead><tr>' + "".join(f"<th>{x}</th>" for x in ("Block", "Library", "Field", "Write", "Number", "How this number is made")) + "</tr></thead>" + "".join(rows) + "</table>"


# ---------------------------------------------------------------- what the blocks do
class See:
    """Values of one run: s.p('R_L.i') of a part, s('K_div') of a signal block, s.d(...) = its slope per second."""
    def __init__(s, sub, name, k0=0): s.sub, s.r = sub, run(name); s.dt = M["dt"][name]; s.k0 = k0        # k0: moment of the table, k counts from there
    def key(s, n): return next(k for k in ((f"{s.sub}.{n}"), f"{s.sub}__{n}__1", f"{s.sub}__{n}:A__1") if k in s.r)
    def __call__(s, n, k=0): return s.r[s.key(n)][s.k0 + k]
    def d(s, n, k=0): a = s.r[s.key(n)]; k += s.k0; return (a[k + 1] - a[k + 2]) / (2 * s.dt)


def check(sub, name, moment, rows, tol=5e-3, k0=0, **env):
    """rows: (blocks, rule, formula, model value or its name, unit[, allowed difference])"""
    s = See(sub, name, k0); E = {"s": s, "d": s.d, **env}; o = []
    Z = []
    for blocks, rule, f, m, u, *t in rows:
        SEEN.setdefault(sub, set()).update(blocks.replace(",", "").split()); w = m
        text, v = formula(f, E); m = s(m) if isinstance(m, str) else m(s) if callable(m) else m; t = t[0] if t else tol * abs(m) + 1e-12
        assert abs(v - m) <= t, f"{sub} {blocks}: by hand {v}, model {m}"
        Z.append((blocks, rule, f, E, v, m, u, w, text))
    new, Z = sk.table(sub, moment, Z)                                     # a step for every new block; blocks that have one already go into the short table
    if not Z: return new
    for blocks, rule, _, _, v, m, u, _, text in Z: o.append(f"<tr><td><b>{names([blocks])}</b></td><td>{rule}</td><td>{text}</td><td>{Q(v, u)}</td><td>{Q(m, u)}</td></tr>")
    return new + NEED + f'<table class="ck"><caption>The same blocks at another moment, <code>{sub}</code>: {moment}</caption><thead><tr>' + "".join(f"<th>{x}</th>" for x in ("Block", "What the block does", "With numbers", "By hand", "Model")) + "</tr></thead><tbody>" + "".join(o) + "</tbody></table>"


def states(sub, moments, rows, cap):
    """moments: (title, run, index); rows: (block, rule, function of the values at one moment and the column, unit[, allowed difference])"""
    S_ = [(See(sub, r), k) for _, r, k in moments]; o = []; cells = {}
    for b, rule, fn, u, *t in rows:
        SEEN.setdefault(sub, set()).add(b); c = []
        for i, (s, k) in enumerate(S_):
            m = s(b, k); v = fn(lambda n: s(n, k), i) if fn else m
            assert abs(v - m) <= (t[0] if t else 1e-9), f"{sub} {b}, column {i}: by hand {v}, model {m}"
            c.append(f"<td>{Q(m, u)}</td>"); cells.setdefault(b, []).append(Q(m, u))
        o.append(f"<tr><td><b>{names([b])}</b></td><td>{rule}</td>{''.join(c)}</tr>")
    return sk.logic(sub, rows, cells) + NEED + f'<table class="ck st"><caption>{cap}</caption><thead><tr><th>Block</th><th>What the block does</th>' + "".join(f"<th>{m[0]}</th>" for m in moments) + "</tr></thead><tbody>" + "".join(o) + "</tbody></table>"


def order(rows): return [b for r in rows for b in r[0].replace(",", "").split()]


def complete():
    """Every block of every module must be in a check table. Loggers only store a value, ports only connect."""
    miss = [f'{b["sub"]}/{b["name"]}' for b in M["blocks"] if b["type"] not in PORTS | {"ToWorkspace"} and b["name"] not in SEEN.get(b["sub"], ())]
    assert not miss, "blocks in no check table: " + ", ".join(miss)
    sk.missing()
    return sum(b["type"] not in PORTS | {"ToWorkspace"} for b in M["blocks"])


CSS = """
.need { height: 42mm; margin-bottom: -42mm; break-inside: avoid; } @media screen { .need { display: none; } }
table.bk, table.ck { font-size: 8.4pt; line-height: 1.32; break-inside: auto; } table.bk caption, table.ck caption { text-align: left; font-weight: 600; font-size: 9.6pt; color: #143f78; padding: 1mm 0; break-after: avoid; } table.bk th, table.bk td, table.ck th, table.ck td { padding: .6mm 1.5mm; } table.bk code, table.ck code { font-size: 8pt; overflow-wrap: anywhere; }
table.bk tbody { break-inside: avoid; } table.bk th { background: #f3ead9; } table.ck th { background: #e8f3eb; } table.bk th:nth-child(1) { width: 23mm; } table.bk th:nth-child(2) { width: 34mm; } table.bk th:nth-child(3) { width: 27mm; } table.bk th:nth-child(4) { width: 25mm; } table.bk th:nth-child(5) { width: 21mm; }
table.ck th:nth-child(1) { width: 24mm; } table.ck th:nth-child(2) { width: 50mm; } table.ck th:nth-child(4), table.ck th:nth-child(5) { width: 19mm; } table.ck.st th:nth-child(1) { width: 29mm; } table.ck.st th:nth-child(2) { width: auto; } table.ck.st th:nth-child(n+3) { width: 18mm; } table.ck.st.n8 th:nth-child(1) { width: 21mm; } table.ck.st.n8 th:nth-child(n+3) { width: 10.5mm; } table.ck.st.n4 th:nth-child(n+3) { width: 14mm; } table.ck.n8 td:nth-child(n+3) { white-space: nowrap; padding-right: 0; } table.ck tr { break-inside: avoid; } table.ck.tm th:nth-child(1) { width: 23mm; } table.ck.tm th:nth-child(2) { width: 14mm; } table.ck.tm th:nth-child(3) { width: 47mm; } table.ck.tm th:nth-child(4) { width: auto; } table.ck.tm th:nth-child(n+5) { width: 17mm; }
"""
