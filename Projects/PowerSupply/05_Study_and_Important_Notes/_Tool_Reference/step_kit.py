"""Step-by-step calculation under every module: one numbered step for each block, in the order of the signal.

  Why    why the block is added, from step_why.py
  How    how it is connected: read from the wiring of the model (equations_net.json)
  Right  the calculation, line by line: formula with names, the same with numbers, result by hand, result of the model
block_kit.check() and block_kit.states() call table() and logic(). The numbers come from the same formulas that are compared with the model, so text and number cannot differ.
A name for a number in a formula: [0.15~X_L|ohm] prints X_L in the line with names and 0.15 in the line with numbers.
"""
import ast, json, re, zipfile
from html import escape
import equation_kit as ek
import step_why as W
import step_calc as C

K = {}
GREEK = {"tau": "τ", "eta": "η", "phi": "φ", "alpha": "α", "lam": "λ", "theta": "θ", "omega": "ω", "beta": "β", "delta": "Δ", "psi": "ψ", "rho": "ρ", "mu": "µ", "pi": "π", "dV": "ΔV", "dI": "ΔI", "di": "Δi", "dv": "Δv", "dt": "Δt", "dB": "ΔB", "dPhi": "ΔΦ", "dP": "ΔP", "dT": "ΔT", "I2t": "I²t"}
QTY = {"i": "i", "v": "v", "vc": "v", "i_L": "i", "ids": "i", "vds": "v", "iak": "i", "vak": "v", "I": "i", "V": "v", "vT": "command", "p.v": "v+", "n.v": "v−", "q": "q", "inductor.i": "i", "inductor.v": "v", "M.i1": "i", "M.v1": "v", "v1": "v1", "i1": "i1", "v2": "v2", "i2": "i2"}


def setup(M):
    K.clear(); K.update(M=M, m={m.name: m for m in ek.load(M["tag"])}, done={}, no={}, val={}, col=colours(M["tag"]))


def colours(tag):
    """Background colour of every block, from the saved model."""
    f = next((ek.HERE.parents[1] / "02_Simulations_and_Calculations/Models").glob(f"{tag}_*.slx")); o = {}
    with zipfile.ZipFile(f) as z:
        for n in z.namelist():
            if not re.fullmatch(r"simulink/systems/system_(\d+|root)\.xml", n): continue
            x = z.read(n).decode("utf-8"); i = re.search(r"system_(\w+)\.xml", n)[1]
            for b in re.split(r"(?=<Block )", x)[1:]:
                a = re.match(r'<Block BlockType="([\w-]+)" Name="([^"]*)"', b)
                if not a: continue
                c = re.search(r'<P Name="BackgroundColor">([^<]*)</P>', b[:1500]); r = re.search(r'<System Ref="system_(\d+)"', b)
                o.setdefault(i, {})[a[2].replace("&#xA;", " ")] = (c[1] if c else "", r[1] if r else None)
    out = {}
    def walk(i, name):
        for n, (c, r) in o.get(i, {}).items():
            out[name, n] = hexa(c)
            if r: walk(r, n)
    walk("root", ""); return out


def hexa(c):
    v = {"": None, "white": None, "orange": "#ffb060", "lightBlue": "#8ecbff", "cyan": "#9eeef0", "green": "#9be09b", "yellow": "#ffe777", "gray": "#c9ced6", "red": "#f28c8c", "magenta": "#f0a0f0", "blue": "#7da7f0", "black": "#3a4250"}.get(c, 0)
    if v != 0: return v
    return "#" + "".join(f"{round(255 * float(x)):02x}" for x in re.findall(r"[\d.]+", c)[:3])


# ---------------------------------------------------------------- names as symbols
def sym(n):
    """R_L -> R with index L; tau_f -> tau with index f"""
    n = n.strip(); a, *b = n.split("_"); b = [x for x in b if x]; a = GREEK.get(a, a)
    if len(a) > 3 or a.islower() and len(a) > 2: return block(n)
    return f"<i>{a}</i>" + (f"<sub>{','.join(b)}</sub>" if b else "")


def block(n): return f'<span class="bn">{escape(n).replace("_", "_<wbr>")}</span>'


def qty(name, before=False):
    """R_L.i -> i with index R_L; K_div -> the output of block K_div"""
    p, _, q = name.partition("."); b = '<span class="bf"> before</span>' if before else ""
    return (f'<i>{QTY.get(q, q.split(".")[-1])}</i><sub>{p}</sub>' if q else block(p.split(":")[0]) + "".join(f"<sub>{c}</sub>" for c in p.split(":")[1:])) + b


def words(e, num, local=()):
    """Python text inside a bracket -> symbols; num = what to print when there is no name."""
    try: t = ast.parse(e.strip(), mode="eval").body
    except SyntaxError: return num
    def call(x): return isinstance(x, ast.Call) and isinstance(x.func, ast.Name) and x.func.id in ("s", "d") and isinstance(x.args[0], ast.Constant)
    def late(x): return len(x.args) > 1 and not (isinstance(x.args[1], ast.Constant) and x.args[1].value == 0)
    def f(x):
        if isinstance(x, ast.Attribute): return sym(x.attr)
        if isinstance(x, ast.Constant): raise KeyError
        if call(x): return qty(x.args[0].value, late(x)) if x.func.id == "s" else f"Δ{qty(x.args[0].value)}/Δ<i>t</i>"
        if isinstance(x, ast.Name):
            n = {"h": "dt", "T": "t", "Ts": "T_s", "tA": "t", "tG": "t", "tA9": "t"}.get(x.id); return calc_name(x.id) if x.id in local else sym(n) if n else _no()
        if isinstance(x, ast.UnaryOp) and isinstance(x.op, ast.USub): return "−" + f(x.operand)
        if isinstance(x, ast.BinOp):
            if isinstance(x.op, ast.Sub) and call(x.left) and call(x.right) and x.left.args[0].value == x.right.args[0].value: return "Δ" + qty(x.left.args[0].value)
            if isinstance(x.op, (ast.Mult, ast.Div)) and isinstance(x.right, ast.Constant) and x.right.value in (1e3, 1e6, 1e9, 1e-3, 1e-6, 1e-9): return f(x.left)               # only the prefix of the unit
            o = {ast.Add: " + ", ast.Sub: " − ", ast.Mult: " · ", ast.Div: " / "}[type(x.op)]
            def g(y, r): z = str(y.value) if isinstance(y, ast.Constant) else f(y); return f"({z})" if isinstance(y, ast.BinOp) and isinstance(y.op, (ast.Add, ast.Sub)) and not (call(y.left) and call(y.right)) and (o not in " +  − " or r and o == " − ") else z
            return g(x.left, False) + o + g(x.right, True)
        if isinstance(x, ast.Call) and isinstance(x.func, ast.Name) and x.func.id == "at": return f(x.args[0]) + (f'<sub>{x.args[1].value}</sub>' if len(x.args) > 1 else "")
        return _no()
    def _no(): raise KeyError
    try: return f(t)
    except KeyError: return num


def names(t, env, local=()):
    """The formula with names instead of numbers."""
    import block_kit as bk
    a = t.split("⇒")[0]; num = lambda m: bk.formula(m[0], env, True)
    def one(m):
        e, _, u = m[1].rpartition("|") if "|" in m[1] else (m[1], "", ""); e, _, n = e.partition("~"); n = n.strip()
        if n: return (qty(n[1:]) if n[0] == "@" else n[1:] if n[0] == "=" else sym(n))
        w = words(e, num(m), local); q = a[:m.start()].rstrip()[-1:]; z = a[m.end():].lstrip()[:1]                          # a sum beside · / ² needs brackets
        return f"({w})" if re.search(r" [+−] ", plain(w)) and w != num(m) and not (q == "(" and z == ")") and (q in ("·", "/", "−") or z in ("·", "/", "²")) else w
    a = re.sub(r"\[([^\[\]]+)\]", one, a); a = re.sub(r"((?:</sub>|</span>|</i>)) (?:K/W|°C|h|V/V)(?= |\)|$)", r"\1", a)                          # a unit stands beside a number, not beside a name
    a = re.sub(r"\(\(((?:<[^>]+>|[^()<>])*)\)\)", r"(\1)", a)
    return re.sub(r"(^|[ (−|])\(((?:<[^>]+>|[^()<>+−·/])+)\)", r"\1\2", a)                                                                                                 # no brackets around one single name


def plain(h): return re.sub(r"\s+", " ", re.sub(r"<[^>]+>", "", h)).strip()


def eq(left, t, env, u, result=None, model=None, note="", local=()):
    """One calculation as lines: name = formula = numbers = result."""
    import block_kit as bk
    ten = lambda x: re.sub(r"(\d(?:\.\d+)?)e([−-]?\d+)", lambda g: f"{g[1]} · 10<sup>{g[2].replace('-', '−')}</sup>", x)
    text, v = bk.formula(t, env); n = re.sub(r"^(.+?) = \1 → ", r"\1 → ", ten(names(t, env, local))); text = ten(text); res = bk.Q(v if result is None else result, u); L = []
    if model and abs(v) < 1e-12 and abs(model) > 1e-9: res = "almost 0"                                             # by hand exactly 0, the model shows a small rest
    if plain(n) != plain(text): L.append(n)
    if plain(text) != plain(res) and plain(text).replace(" ", "") != plain(res).replace(" ", "") and plain(text) != plain(res).split(" ")[0] and res != "almost 0": L.append(text)
    end = f"<b>{res}</b>" + (f' <span class="ok">✓ model {bk.Q(model, u)}</span>' if model is not None else "") + (f' <span class="nt">{note}</span>' if note else "")
    return f'<div class="sq"><span>{left}</span><div>' + "".join(f"<p>= {x}</p>" for x in (*L, end)) + "</div></div>"


# ---------------------------------------------------------------- how the block is connected
SIDE = {"D": ("anode", "cathode"), "Q": ("drain", "source"), "T": ("anode", "cathode"), "S": ("contact 1", "contact 2"), "X": ("primary +", "primary −", "secondary +", "secondary −"), "M": ("winding 1, start", "winding 1, end", "winding 2, start", "winding 2, end"), "I": ("current out of", "current into")}
def near(m, n, node):
    """Everything that touches the same point of the circuit."""
    o, p, g = [], [], []
    for x in m.node[node]:
        b = x.rsplit(".", 1)[0]
        if b == n: continue
        k = m.B[b]; (p if k["type"] == "PMIOPort" else g if k["kind"] in ("Solver Configuration", "Electrical Reference") else o).append(b)
    o = list(dict.fromkeys(o)); u = [f"port {block(x)}" for x in dict.fromkeys(p)] + [block(x) for x in o[:5]] + (["…"] if len(o) > 5 else []) + [block(x) for x in dict.fromkeys(g)]
    return ", ".join(u) or "nothing"


def wired(sub, blocks):
    """Sentence for the wires of a chain of blocks."""
    m = K["m"][sub]; P = {p["name"]: p for p in m.parts}; o = []; inside = set(blocks)
    for n in blocks:
        if n not in m.B: o.append(f"{block(n)}: {'puts the signal on the tag' if n.startswith('to_') else 'takes it from the tag'} {block(n.split('_', 1)[1])}"); continue     # Goto and From: no wire
        b = m.B[n]; k = b["kind"]
        if k in ("Electrical Reference", "Solver Configuration"):
            nd = next(q for q in m.node if any(x.rsplit(".", 1)[0] == n for x in m.node[q])); o.append(f"{block(n)}: joined to {near(m, n, nd)}"); continue
        if n in P:
            p = P[n]; side = SIDE.get(p["kind"], ("+", "−")); t = []
            for s, nd in zip(side, p["nodes"]):
                t.append(f"{s} {'' if p['kind'] == 'I' else 'to '}{near(m, n, nd)}")
            s = f"{block(n)}: " + "; ".join(t)
            if p["cmd"] and p["cmd"] not in inside: s += f"; command from {block(p['cmd'])}"
            o.append(s if len(blocks) > 1 else "connect " + s.split(": ", 1)[1]); continue
        src = [x for _, x in sorted(m.src.get(n, {}).items())]; out = [q for q in m.B if n in m.src.get(q, {}).values() and m.B[q]["type"] != "ToWorkspace"]; ctl = [p["name"] for p in m.parts if p["cmd"] == n]
        src_ = [x for x in src if x not in inside]; out_ = [x for x in dict.fromkeys(out + ctl) if x not in inside]
        if k == "Sum" or b["type"] == "Sum":
            sg = m.P(n, "Inputs").replace("|", ""); src_ = [x for x in src]; s_ = [f"{'−' if c == '-' else '+'} {block(x)}" for c, x in zip(sg, src_)] if set(sg) <= set("+-") else [block(x) for x in src_]
        else: s_ = [block(x) for x in src_]
        a = ("input from " + ", ".join(s_)) if s_ else "" ; c = ("output to " + ", ".join(block(x) for x in out_[:6]) + (", …" if len(out_) > 6 else "")) if out_ else ""
        if a or c: o.append((f"{block(n)}: " if len(blocks) > 1 else "") + "; ".join(x for x in (a, c) if x))
    return ". ".join(o)


# ---------------------------------------------------------------- what the block calculates, for blocks that only appear in a table of several moments
SIGN = {"~=": "≠", "==": "=", ">=": "≥", "<=": "≤"}
def law(sub, n):
    m = K["m"][sub]; b = m.B[n]; ty, kd = b["type"], b["kind"]; I = [block(x) for _, x in sorted(m.src.get(n, {}).items())]
    def P(x): return re.sub(r"p\.(\w+)", lambda g: sym(g[1]), escape(str(m.P(n, x)))).replace("*", " · ")
    if ty == "Logic": o = m.P(n, "Operator"); return f"NOT {I[0]}" if o == "NOT" else f" {o} ".join(I)
    if kd == "Compare To Constant": return f"{I[0]} {SIGN.get(b['par']['relop']['value'], escape(b['par']['relop']['value']))} {P('const')}"
    if ty == "RelationalOperator": return f"{I[0]} {SIGN.get(m.P(n, 'Operator'), escape(m.P(n, 'Operator')))} {I[1]}"
    if ty == "Relay": return f"1 when {I[0]} ≥ {P('OnSwitchValue')}, 0 when {I[0]} ≤ {P('OffSwitchValue')}"
    if ty == "DiscreteIntegrator": return f"{block(n)} before + {sym('T_s')} · {I[0]}" + (f", back to the start while {I[1]} = 1" if len(I) > 1 else "")
    if ty == "UnitDelay": return f"{I[0]}, one step before"
    if ty == "Delay": return f"{I[0]}, {P('DelayLength')} steps before"
    if ty == "Switch": return f"{I[0]} while {I[1]} = 1, else {I[2]}"
    if ty == "Constant": return P("Value")
    if ty == "Abs": return f"|{I[0]}|"
    if ty in ("DataTypeConversion", "ZeroOrderHold"): return I[0]
    return None


# ---------------------------------------------------------------- the steps
KIND = {"SimscapeBlock": None, "SubSystem": None, "DataTypeConversion": "Data Type Conversion", "DiscreteIntegrator": "Discrete-Time Integrator"}
def title(sub, b):
    k = {x: next(q for q in K["M"]["blocks"] if q["sub"] == sub and q["name"] == x)["lib"].split("/")[-1].replace("\n", " ") for x in b}
    return " + ".join(f"<b>{block(x)}</b>" for x in b), ", ".join(dict.fromkeys(k.values()))


def why(sub, b):
    T = W.TOPIC.get(K["M"]["tag"], {})
    for d in (T.get(sub, {}), W.WHY.get(sub, {})):
        if ", ".join(b) in d: return d[", ".join(b)]
        if b[0] in d: return d[b[0]]
    if ", ".join(b) in W.ALL: return W.ALL[", ".join(b)]
    if b[0] in W.ALL: return W.ALL[b[0]]
    K.setdefault("miss", []).append((sub, ", ".join(b))); return "?"


def nice(num):
    """The typed number of a field (100e-6 F) as a number to read (100 µF). Lists stay as they are."""
    import block_kit as bk
    m = re.fullmatch(r"([−-]?\d[\d.]*(?:e-?\d+)?) ?([^\s\d]*)", num.strip()); simple = ("Ω", "V", "A", "F", "H", "s", "W", "S", "Hz", "J", "Wb", "T", "")
    return bk.Q(float(m[1].replace("−", "-")), m[2]) if m and m[2] in simple and ("e" in m[1] or float(m[1].replace("−", "-")) >= 1e4) else re.sub(r"^-(?=\d)", "−", num)


def values(sub, b, no):
    """Every field of the blocks: where the number comes from, and the design calculation behind it."""
    import block_kit as bk
    o = []; S = K["val"].setdefault(sub, {})
    for n in b:
        q = next(x for x in K["M"]["blocks"] if x["sub"] == sub and x["name"] == n); F = q["fields"]; F = F if isinstance(F, list) else [F]
        for f in F:
            r = bk.field(f, sub)
            if not r: continue
            lab, wr, num, _ = r; full = str(f["full"])
            if full in S: o.append(f'<p class="lb">{lab}: <code>{escape(wr)}</code> = {nice(num)}, calculated in step {S[full]}</p>' if S[full] != no else ""); continue
            S[full] = no; g = bk.ORIGIN[full]
            if wr.startswith("double(mode=="): o.append(f'<p class="lb">{lab}: write <code>{escape(wr)}</code>, {g[1:].strip()}</p>'); continue                     # the run sets the mode, so no number here
            L = [f'<p class="lb">{lab}: write <code>{escape(wr)}</code></p>']
            env = {}; D = C.CALC.get((K["M"]["tag"], full), C.CALC.get(full, ())); said = any(x[0] == "→" for x in D)               # the conclusion already gives the reason
            def run(line):
                if line.startswith("→"): L.append(f'<p class="ch">{line}</p>'); return
                x, _, u = line.partition(" | "); u, _, nt = u.partition(" | "); a, _, e = x.partition(" = "); L.append(eq(calc_name(a), e, env, u.strip(), note=nt, local=env)); env[a] = bk.formula(e, env)[1]; K.setdefault("calc", []).append((K["M"]["tag"], full, a, env[a], u.strip()))
            for line in D:
                if line[0] != "+": run(line)
            if g.startswith("#"): L.append(f'<div class="sq"><span>{sym_field(wr)}</span><div><p>= <b>{nice(num)}</b>{"" if said else " "}{'' if said else f'<span class="nt">{g[1:].strip()}</span>'}</p></div></div>')
            else:
                e, _, nt = g.partition(";"); v = bk.formula(e, {})[1]; u = num.split(" ")[-1] if not isinstance(f["number"], list) and " " in num.strip() else ""
                L.append(eq(sym_field(wr), e, {}, u if u in bk.UNIT.values() or u in "ΩVAFHsWK" else "", note=nt.strip()))
            for line in D:
                if line[0] == "+": run(line[1:])                                                      # what follows from the value
            o.append("".join(L))
    return "".join(o)


def calc_name(a): return sym(a) if "_" in a or len(a) < 4 or a in GREEK else f"<i>{a}</i>"


def sym_field(w):
    w = str(w); return sym(w) if re.fullmatch(r"[A-Za-z]\w*", w) else re.sub(r"(?<![\w.])([A-Za-z]\w*)", lambda g: sym(g[1]) if "_" in g[1] else g[1], escape(w)).replace("*", " · ")


def card(sub, b, math, no):
    c = next((K["col"].get((sub, x)) for x in b if K["col"].get((sub, x))), None) or "#d5dbe5"; t, k = title(sub, b); h = wired(sub, b)
    big = math.count("<p") > 24
    return (f'<tbody{' class="big"' if big else ""}><tr class="sh"><td colspan="2" style="background:linear-gradient(90deg,{c} 2mm,#f4f6fa 2mm)"><span class="no" style="background:{c}">Step {no}</span> {t} <span class="kd">{k}</span></td></tr>'
            f'<tr><td class="w"><p><b>Why:</b> {why(sub, b)}</p>' + (f'<p><b>How:</b> {h}.</p>' if h else "") + f'</td><td class="m">{math}</td></tr></tbody>')


def frame(sub, cap, cards):
    import block_kit as bk
    return '<div class="need more"></div>' + f'<table class="stp"><caption>{cap}</caption><thead><tr><th>Why it is added, how it is connected</th><th>Calculation, line by line</th></tr></thead>' + "".join(cards) + "</table>"


def left(sub, m, blocks, rule, u):
    """Name on the left side of the first line."""
    if isinstance(m, str): return qty(m)
    if any(p["name"] == blocks[0] for p in K["m"][sub].parts) and u in ("V", "A"): return qty(f"{blocks[0]}.{'v' if u == 'V' else 'i'}")
    return ("Δ" if re.search(r"grow|grew|step it|gain|changes|falls|adds", rule) else "") + block(blocks[-1] if len(blocks) < 3 else blocks[0])


def table(sub, moment, rows):
    """rows: (blocks, rule, formula, env, by hand, model, unit, model name) -> steps for the new blocks, and the rows of blocks that already have a step."""
    D = K["done"].setdefault(sub, {}); new, old = {}, []
    for r in rows:
        b = tuple(x for x in r[0].replace(",", "").split())
        if b[0] in D and b not in new: old.append(r)
        else: new.setdefault(b, []).append(r); D.setdefault(b[0], 0)
    o = []
    for b, R in new.items():
        no = K["no"][sub] = K["no"].get(sub, 0) + 1
        for x in b: D[x] = no
        v = values(sub, b, no); w = "".join(f'<p class="lb">{"At work: " if v else ""}{r[1]}</p>' + eq(left(sub, r[7], b, r[1], r[6]), r[2], r[3], r[6], r[4], r[5]) for r in R); o.append(card(sub, b, v + w, no))
    first = K["no"].get(sub, 0) == len(o)
    return (frame(sub, f"Calculate <code>{sub}</code> step by step" + ("" if first else ", continued") + f": {moment}", o) if o else ""), old


def logic(sub, rows, cells, auto=None, what="moments"):
    """Steps for blocks that only appear in a table of several moments or columns. cells: values of each block as text; auto(block) -> (formula, env, by hand, model, unit, name) of the first column."""
    D = K["done"].setdefault(sub, {}); o = []
    for b, rule, *_ in rows:
        if b in D or K["m"][sub].B[b]["type"] == "Inport": continue
        no = K["no"][sub] = K["no"].get(sub, 0) + 1; D[b] = no; v = values(sub, [b], no); l = None if auto else law(sub, b); c = cells[b]
        x = f'<p class="lb">{"At work: " if v else ""}{rule}</p>'; end = f'<span class="nt">in the {len(c)} {what} of the next table</span>'
        if auto:
            f, E, a, m, u, w = auto(b); x += eq(left(sub, w, (b,), rule, u), f, E, u, a, m, note=f"first of the {len(c)} {what}")
            if len(set(c)) > 1: x += f'<div class="sq"><span>all {len(c)}:</span><div><p><b>{" → ".join(c)}</b></p></div></div>'
        else: x += f'<div class="sq"><span>{block(b)}</span><div>' + (f"<p>= {l}</p>" if l else "") + f'<p>= <b>{" → ".join(c)}</b> {end}</p></div></div>'
        o.append(card(sub, [b], v + x, no))
    return frame(sub, f"Calculate <code>{sub}</code> step by step" + (", continued" if K["no"].get(sub, 0) > len(o) else "") + (": the logic" if what == "moments" and not auto else ""), o) if o else ""


def missing():
    assert not K.get("miss"), "no reason in step_why.py for: " + "; ".join(f"{a}/{b}" for a, b in K["miss"])


CSS = """
.need.more { height: 64mm; margin-bottom: -64mm; }
table.stp { font-size: 8.6pt; line-height: 1.34; break-inside: auto; } table.stp caption { text-align: left; font-weight: 600; font-size: 9.6pt; color: #143f78; padding: 1mm 0; break-after: avoid; } table.stp th { background: #efe9f7; } table.stp th:first-child { width: 66mm; } table.stp th, table.stp td { padding: .8mm 1.8mm; vertical-align: top; }
table.stp tbody { break-inside: avoid; } table.stp tbody.big, table.stp tbody.big tr:not(.sh) { break-inside: auto; } table.stp tr.sh { break-after: avoid; break-inside: avoid; } table.stp p { margin: 0 0 .8mm; } table.stp tr.sh td { padding: .7mm 1.6mm .7mm 3.6mm; font-size: 9pt; } table.stp .no { display: inline-block; border-radius: 1mm; padding: 0 1.6mm; margin-right: 1.5mm; font-weight: 700; color: #1c2430; } table.stp .kd { color: #5a6675; margin-left: 1mm; }
.bn { font-family: Consolas, "Cascadia Mono", monospace; font-size: .93em; } .bf { font-size: .88em; color: #5a6675; } .sq { display: flex; margin: .1mm 0 1.1mm 3mm; break-inside: avoid; } .sq > span { flex: none; padding-right: 1.2mm; max-width: 34mm; } .sq > div { flex: 1; min-width: 0; } table.stp .sq p { margin: 0; padding-left: 3.2mm; text-indent: -3.2mm; } .ok { color: #1d7a3b; margin-left: 1.5mm; white-space: nowrap; } .nt { color: #5a6675; margin-left: 1mm; }
table.stp p.lb { color: #143f78; margin: 0 0 .2mm; break-after: avoid; } table.stp p.ch { margin: 0 0 1mm 3mm; font-weight: 600; color: #7a3e00; } table.stp code { font-size: 8pt; overflow-wrap: anywhere; } table.stp td.m { overflow-wrap: anywhere; } table.mask tr.g { break-after: avoid; }
"""
