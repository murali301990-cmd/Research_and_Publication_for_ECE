"""Annex with the equations of every block of a topic, for the guide:   import equation_tex as et;  body += et.annex("T01")
Uses equation_kit.py (wiring), equation_stages.py (stages), blocks_Txx.py (one-line roles) and Results_and_Reports/Txx_equations_*.json (comparison with the model)."""
import ast, json, re, subprocess
from html import escape
from pathlib import Path
import equation_kit as ek
from equation_stages import STAGES, TAGS, ROLE

HERE = Path(__file__).resolve().parent; PRJ = HERE.parents[1]; RES = PRJ / "02_Simulations_and_Calculations/Results_and_Reports"
KATEX = PRJ.parent / "Mathematic_World/14_ECE_Math_Workbench/node_modules/katex"
GREEK = {"tau", "eta", "alpha", "beta", "lam"}


# ---------------------------------------------------------------- text of a formula
def num(x):
    x = float(x)
    if x == 0: return "0"
    if 1e-3 <= abs(x) < 1e5: return f"{x:.6g}"
    m, e = f"{x:.4e}".split("e"); m = m.rstrip("0").rstrip("."); return (f"{m}\\cdot " if m not in ("1", "-1") else m[:-1]) + f"10^{{{int(e)}}}"
def sym(n):
    """Mask name as a symbol: tau_f -> tau with index f."""
    if n.startswith("I2t"): return "(I^2t)_{\\mathrm{fuse}}"
    if re.fullmatch(r"[A-Z][a-z]", n): n = n[0] + "_" + n[1]
    if n.startswith("Ts_"): n = "T_s_" + n[3:]
    a, *b = n.strip("_").split("_"); a = "\\" + a.replace("lam", "lambda") if a in GREEK else a if len(a) == 1 else f"\\mathrm{{{a}}}"
    return a + (f"_{{\\mathrm{{{','.join(b)}}}}}" if b else "")
def tt(n): return "\\texttt{" + n.replace("_", "\\_") + "}"
def ex(v):
    """MATLAB field entry as a formula."""
    v = v.strip().replace("p.", "").replace("^", "**")
    if (row := re.fullmatch(r"\[([^\[\]]+)\]", v)) and len(row[1].split()) > 1: return "[" + "\\ \\ ".join(ex(q) for q in row[1].split()) + "]"          # one value for every column
    def go(t, lv=0):
        if isinstance(t, ast.Constant): return num(t.value)
        if isinstance(t, ast.Name): return "\\pi" if t.id == "pi" else "\\infty" if t.id == "inf" else sym(t.id)
        if isinstance(t, ast.UnaryOp): return "-" + go(t.operand, 2)
        if isinstance(t, ast.Compare): return "\\mathbb{I}(" + go(t.left) + "=" + go(t.comparators[0]) + ")"
        if isinstance(t, ast.Call): return go(t.args[0]) if t.func.id == "double" else "\\operatorname{round}\\left(" + go(t.args[0]) + "\\right)" if t.func.id == "round" else "\\sqrt{" + go(t.args[0]) + "}"
        o = t.op
        if isinstance(o, ast.Div): return "\\frac{" + go(t.left) + "}{" + go(t.right) + "}"
        if isinstance(o, ast.Pow): return "{" + go(t.left, 3) + "}^{" + go(t.right) + "}"
        if isinstance(o, ast.Mult): r = go(t.left, 1) + ("\\cdot " if isinstance(t.right, ast.Constant) or (isinstance(t.right, ast.BinOp) and "10^" in go(t.right)) or "10^" in go(t.right) else "\\,") + go(t.right, 1); return r if lv < 2 else f"({r})"
        r = go(t.left) + ("+" if isinstance(o, ast.Add) else "-") + go(t.right); return r if lv < 1 else f"({r})"
    return go(ast.parse(v, mode="eval").body)
def vec(v): return re.sub(r"\s+", " ", v.strip()).strip("[]").split(" ")
def vec_(v):
    """Coefficients of a filter: (formula, the one computed coefficient)."""
    m = re.fullmatch(r"(p\.\w+)\*\[1 -1\]", v) or re.fullmatch(r"\[1 -(p\.\w+)\]", v); return (v, ex(m[1])) if m else (ex(v), "")
def poly(c):
    n = len(c) - 1; o = []
    for i, x in enumerate(c):
        if x == "0": continue
        p = n - i; e = ex(x); s = "" if p == 0 else "s" if p == 1 else f"s^{p}"; e = f"({e})" if "+" in e and s else e; o.append(e if not s else s if e == "1" else e + "\\," + s)
    return "+".join(o)
def cases(*r): return "\\begin{cases}" + "\\\\[8pt]".join(f"{a}&\\text{{{b}}}" if not b.startswith("$") else f"{a}&{b[1:]}" for a, b in r) + "\\end{cases}"
def stack(*r): return "\\begin{aligned}" + "\\\\[3pt]".join(r) + "\\end{aligned}"


class Tex:
    def __init__(s, m, letters):
        s.m, s.let, s.parts = m, letters, {p["name"]: p for p in m.parts}; s.node = {x: f"e_{{{i + 1}}}" for i, x in enumerate(m.inner)}; s.state = []; s.no = 0
    def idx(s, n):
        if n in s.parts: return "[m]"
        T = s.m.B[n]["T"]; ty = s.m.B[n]["type"]
        if T is None: return ""
        if T == 0: return "[m]" if s.m.step else "(t)"                                   # a fixed-step model has only steps
        return f"[{s.let[round(T * 1e9)]}]"
    def o(s, n, i=None):
        if n in s.parts: return ("v" if s.parts[n]["kind"] == "U" else "i") + f"_{{{tt(n)}}}[m]"
        return tt(n) + (s.idx(n) if i is None else i)
    def e(s, x): return s.node[x] + "[m]" if x in s.node else f"e_{{{tt(x)}}}[m]"

    def signal(s, n):
        m = s.m; b, ty, k = m.B[n], m.B[n]["type"], m.B[n]["kind"]; P = lambda x: m.P(n, x); E = lambda x: ex(P(x)); y = s.o(n); src = [x for _, x in sorted(m.src.get(n, {}).items())]; u = [s.o(x) if x in s.parts or m.B[x]["type"] != "Demux" else f"{s.o(x)}_{{{m.out[n, i]}}}" for i, x in sorted(m.src.get(n, {}).items())]; I = s.idx(n); j = I.strip("[]()")
        T = "h" if b["T"] == 0 else ex(P("SampleTime")) if "SampleTime" in b["par"] and b["par"]["SampleTime"]["value"] not in ("-1", "inf") else "T"
        if ty == "Inport": return f"{y}=\\text{{input of the module}}"
        if ty in ("Outport", "ToWorkspace"): return f"{tt(n if ty == 'Outport' else P('VariableName'))}{s.idx(src[0]) if src[0] not in s.parts else '[m]'}={u[0]}"
        if ty == "Constant": return f"{y}={ex(P('Value'))}"
        if ty == "Clock": return f"{y}=t"
        if ty == "Gain": g = E("Gain"); return f"{y}=" + ("-" if g == "-1" else g + ("\\cdot " if re.search(r"\d$", g) else "\\,")) + u[0]
        if ty == "Abs": return f"{y}=\\left|{u[0]}\\right|"
        if ty == "Sqrt": return f"{y}=\\sqrt{{{u[0]}}}"
        if ty == "Math" and P("Operator") == "mod": return f"{y}=\\operatorname{{mod}}\\left({u[0]},\\,{u[1]}\\right)"
        if ty == "Math" and P("Operator") == "pow": return f"{y}=\\left({u[0]}\\right)^{{{u[1]}}}"
        if ty == "Math": return f"{y}=e^{{\\,{u[0]}}}"
        if ty == "MinMax": return f"{y}=\\{P('Function')}\\left({',\\,'.join(u)}\\right)"
        if ty == "Mux": return f"{y}=\\begin{{bmatrix}}{'&'.join(u)}\\end{{bmatrix}}"
        if ty == "Demux": return f"{y}={u[0]},\\qquad " + ("_1:\\text{ column A},\\ \\ _2:\\text{ column B}" if m.name == "N7_Synchronous_Rectifier" else "_j:\\text{ column }j")
        if ty == "DiscretePulseGenerator": return f"{y}=" + ("" if E('Amplitude') == "1" else E('Amplitude') + "\\cdot ") + f"\\mathbb{{I}}\\left(({j}\\bmod {E('Period')})<{E('PulseWidth')}\\right)"
        if ty == "Sum" and len(src) == 1 and m.B[src[0]]["type"] == "Sin" and ek.wide(m, src[0]): N = len(ek.lst(m.B[src[0]]["par"]["Frequency"]["number"])); return f"{y}=\\sum_{{i=1}}^{{{N}}}{tt(src[0])}_i{s.idx(src[0])}"
        if ty == "Sum": q = P("Inputs").replace("|", ""); return f"{y}=" + "".join((c if i or c == "-" else "") + v for i, (c, v) in enumerate(zip(q, u)))
        if ty == "Product":
            q = P("Inputs"); q = "*" * int(q) if q.isdigit() else q; a = "\\cdot ".join(v for c, v in zip(q, u) if c == "*") or "1"; d = "\\cdot ".join(v for c, v in zip(q, u) if c == "/")
            if len(set(u)) == 1 and not d: a = f"\\left({u[0]}\\right)^2"
            if len(u) == 3 and u[1] == u[2] and d: d = f"\\left({u[1]}\\right)^2"
            return f"{y}=" + (f"\\frac{{{a}}}{{{d}}}" if d else a)
        if ty == "Logic": op = P("Operator"); return f"{y}=" + ("\\lnot " + u[0] if op == "NOT" else {"AND": "\\land ", "OR": "\\lor "}[op].join(u))
        rel = {"~=": "\\ne ", "==": "=", ">": ">", "<": "<", ">=": "\\ge ", "<=": "\\le "}
        if ty == "RelationalOperator": return f"{y}=\\mathbb{{I}}\\left({u[0]}{rel[P('Operator')]}{u[1]}\\right)"
        if k == "Compare To Constant": return f"{y}=\\mathbb{{I}}\\left({u[0]}{rel[b['par']['relop']['value']]}{E('const')}\\right)"
        if ty == "Switch": return f"{y}=" + cases((u[0], f"$\\text{{if }}{u[1]}\\ne 0"), (u[2], "else"))
        if ty == "Relay":
            q = f"q_{{{tt(n)}}}"; s.state.append((f"{q}[-1]", n, "0", "relay is off")); on, off = P("OnOutputValue"), P("OffOutputValue")
            a = f"{q}{I}=" + cases(("1", f"$\\text{{if }}{u[0]}\\ge {E('OnSwitchValue')}"), ("0", f"$\\text{{if }}{u[0]}\\le {E('OffSwitchValue')}"), (f"{q}[{j}-1]", "else"))
            return stack("&" + a, "&" + f"{y}=" + (f"{q}{I}" if (on, off) == ("1", "0") else f"1-{q}{I}" if (on, off) == ("0", "1") else f"{ex(on)}\\,{q}{I}+{ex(off)}\\,(1-{q}{I})"))
        if ty == "Saturate": return f"{y}=\\min\\left(\\max\\left({u[0]},\\,{E('LowerLimit')}\\right),\\,{E('UpperLimit')}\\right)"
        if ty == "Quantizer": q = E("QuantizationInterval"); return f"{y}={q}\\cdot\\operatorname{{round}}\\left(\\frac{{{u[0]}}}{{{q}}}\\right)"
        if ty == "ZeroOrderHold": a = src[0]; return f"{y}=" + (f"{tt(a)}(t)\\big|_{{t={j}\\,{T}}}" if s.idx(a) == "(t)" else f"{s.o(a)}\\big|_{{t={j}\\,{T}}}")
        if ty == "DataTypeConversion": return f"{y}={u[0]}"
        if ty == "Sin":
            a, f, ph = P("Amplitude"), E("Frequency"), P("Phase"); wide = ek.wide(m, n); bias = P("Bias"); f = f + "{}_{,i}" if wide else f; y = f"{tt(n)}_i{I}" if wide else y; t = "t" if b["T"] == 0 else j + "\\," + sym(s.names[j][0])
            return f"{y}=" + ("" if a == "1" else ex(a) + "\\,") + f"\\sin\\left({f}\\,{t}" + ("" if ph == "0" else ("" if ph[0] == "-" else "+") + ex(ph)) + "\\right)" + ("" if bias == "0" else "+" + ex(bias))
        if ty == "Delay":
            N = E("DelayLength"); s.state.append((f"{tt(src[0])}[{j}<0]", n, E("InitialCondition"), "nothing remembered yet")); return f"{y}={tt(src[0])}[{j}-{N}]"
        if ty == "DiscreteFilter" and ek.first_order(b):
            a = E("Numerator"); i0 = P("InitialStates").rsplit("/", 1)[0]; s.state.append((f"{tt(n)}[-1]", n, ex(i0), "starts at the final value for this bus voltage")); return f"{y}={tt(n)}[{j}-1]+{a}\\left({u[0]}-{tt(n)}[{j}-1]\\right)"
        if ty == "DiscreteFilter":
            (B, pb), (A, pa) = vec_(P("Numerator")), vec_(P("Denominator")); N2 = len(ek.lst(b["par"]["Numerator"]["number"])) < 3; x, yy = tt(src[0]), tt(n); s.state.append((f"{x}[{j}<0],\\ {yy}[{j}<0]", n, "0", "filter empty")); c = lambda v, i: f"{v}{{}}_{{,{i}}}"
            if N2: return stack("&" + f"\\frac{{{yy}(z)}}{{{x}(z)}}=\\frac{{{pb}\\,(1-z^{{-1}})}}{{1-{pa}\\,z^{{-1}}}}", f"&{yy}[{j}]={pa}\\,{yy}[{j}-1]+{pb}\\left({x}[{j}]-{x}[{j}-1]\\right)")
            return stack("&" + f"\\frac{{{yy}(z)}}{{{x}(z)}}=\\frac{{b_0+b_1z^{{-1}}+b_2z^{{-2}}}}{{1+a_1z^{{-1}}+a_2z^{{-2}}}},\\qquad [b_0\\ b_1\\ b_2]={B},\\quad [1\\ a_1\\ a_2]={A}", f"&{yy}[{j}]=b_0\\,{x}[{j}]+b_1\\,{x}[{j}-1]+b_2\\,{x}[{j}-2]", f"&\\qquad\\qquad -a_1\\,{yy}[{j}-1]-a_2\\,{yy}[{j}-2]")
        if k == "Repeating Sequence Stair": V_ = E("OutValues"); return f"{y}={V_}\\left[(m\\bmod N)+1\\right],\\qquad N=\\text{{number of values in }}{V_}"
        if ty == "Step": return f"{y}={E('After')}\\cdot\\mathbb{{I}}\\left(t\\ge {E('Time')}\\right)"
        if ty == "Lookup_n-D": return f"{y}=\\operatorname{{table}}\\left({u[0]};\\ {E('BreakpointsForDimension1')},\\ {E('Table')}\\right)"
        if ty == "UnitDelay": s.state.append((f"{y[:-len(I)]}[0]", n, E("InitialCondition"), "nothing remembered yet")); return f"{y}={tt(src[0])}[{j}-1]" if src[0] not in s.parts else ""
        if ty == "DiscreteFir":
            if not re.search(r"/p\.\w+$", P("Coefficients")):                    # a vector of weights from the mask
                c = E("Coefficients"); s.state.append((f"{tt(src[0])}[{j}<0]", n, "0", "the mean is too low during the first switching cycle")); return f"{y}=\\sum_{{i=1}}^{{N}}{c}{{}}_{{,\\,i}}\\,{tt(src[0])}[{j}-i+1],\\qquad N=\\text{{number of values in }}{c}"
            N = ex(re.search(r"/(p\.\w+)$", P("Coefficients"))[1]); s.state.append((f"{tt(src[0])}[{j}<0]", n, "0", f"the mean is too low until {{N}} samples have arrived".replace("{N}", "all"))); return f"{y}=\\frac{{1}}{{{N}}}\\sum_{{i=0}}^{{{N}-1}}{tt(src[0])}[{j}-i]"
        if ty == "DiscreteIntegrator":
            r, i0 = P("ExternalReset"), E("InitialCondition"); ext = len(src) == 3; i0 = u[2] if ext else i0; x = f"x_{{{tt(n)}}}"; s.state.append((f"{x}[0]", n, i0.replace(f"[{j}]", "[0]") if ext else i0, "follows the third input until the first release" if ext else "integrator empty" if i0 == "0" else "start value")); R = src[1] if r != "none" else None; old = f"{tt(R)}[{j}-1]" if R else ""; c = ()
            if r == "level": s.state.append((old, n, "0", "no reset before the start")); c = (i0, f"$\\text{{if }}{u[1]}\\ne 0"), (i0, f"$\\text{{if }}{old}\\ne 0")
            if r == "either": s.state.append((old.replace(f"[{j}-1]", "[-1]"), n, f"{tt(R)}[0]", "no edge in the first step")); c = ((i0, f"$\\text{{if }}{u[1]}\\ne {old}"),)
            if ext and P("LimitOutput") == "on": i0 = f"\\min\\left(\\max\\left({i0},\\,{E('LowerSaturationLimit')}\\right),\\,{E('UpperSaturationLimit')}\\right)"; c = (i0, c[0][1]), (i0, c[1][1])
            nx = f"{y}+{T}" + ("" if m.B[src[0]]["type"] == "Constant" and m.P(src[0], "Value") == "1" else (f"\\,{E('gainval')}" if P("gainval") not in ("1", "1.0") else "") + f"\\,{u[0]}")
            if P("LimitOutput") == "on": nx = f"\\min\\left(\\max\\left({nx},\\,{E('LowerSaturationLimit')}\\right),\\,{E('UpperSaturationLimit')}\\right)"
            return stack("&" + f"{y}=" + (cases(*c, (f"{x}[{j}]", "else")) if c else f"{x}[{j}]"), "&" + f"{x}[{j}+1]={nx}")
        if ty == "TransferFcn":
            N, D = vec(P("Numerator")), vec(P("Denominator")); H = f"\\frac{{{tt(n)}(s)}}{{{tt(src[0])}(s)}}=\\frac{{{poly(N)}}}{{{poly(D)}}}"; ui = tt(src[0]) + "[m]"; x = f"x_{{{tt(n)}}}"
            s.state.append((f"{x}[0]" if len(D) > 2 else f"{tt(n)}[0]", n, "0", "filter empty"))
            if len(D) == 2: a = f"e^{{-h/{ex(D[0])}}}"; return stack("&" + H, f"&{tt(n)}[m+1]={a}\\,{tt(n)}[m]+\\left(1-{a}\\right){ui}")
            d = [ex(q) for q in D]; f = lambda q: q if d[0] == "1" else f"\\frac{{{q}}}{{{d[0]}}}"
            return stack("&" + H, f"&A=\\begin{{bmatrix}}-{f(d[1]) if '+' not in d[1] or d[0] != '1' else '(' + d[1] + ')'}&-{f(d[2])}\\\\1&0\\end{{bmatrix}},\\quad B=\\begin{{bmatrix}}1\\\\0\\end{{bmatrix}},\\quad C=\\begin{{bmatrix}}{f(ex(N[0]))}&0\\end{{bmatrix}}",
                         f"&{x}[m+1]=e^{{Ah}}\\,{x}[m]+\\left(\\int_0^h e^{{A\\sigma}}\\,d\\sigma\\right)B\\,{ui}", f"&{tt(n)}[m]=C\\,{x}[m]")
        if ty == "SubSystem" and "PS" in k and "Converter" in k: return f"{y}={u[0]}"
        raise SystemExit(f"{m.name}/{n}: no formula")

    def part(s, names):
        """Law of one part, or of several equal parts with the index j."""
        p = s.parts[names[0]]; k = p["kind"]; many = len(names) > 1; J = "j" if many else tt(names[0]); v, i = f"v_{{{J}}}[m]", f"i_{{{J}}}[m]"; q = [ex(x.replace("[", "").replace("]", "").split(" ")[0] if x.startswith("[") else x) for x in p["val"]]
        pre = f"j\\in\\{{{',\\,'.join(tt(n) for n in names)}\\}}:" if many else ""; old = lambda x: x.replace("[m]", "[m-1]"); st = lambda x, z, w: [s.state.append((x.replace("j", tt(n)) + "[0]", n, z, w)) for n in names]
        cmd = [s.o(s.parts[n]["cmd"]) for n in names if s.parts[n]["cmd"]]; c = cmd[0] if len(set(cmd)) == 1 else "s_j[m]"
        volt = [f"v_{{{tt(n)}}}[m]={s.e(s.parts[n]['nodes'][0])}-{s.e(s.parts[n]['nodes'][1])}" for n in names]; r = []
        if k == "R": r = [f"{i}=\\frac{{{v}}}{{{q[0]}}}"]
        if k == "L":
            il = f"i_{{L,{J}}}"; rr = q[1]; st(f"i_{{L,{J}}}", q[3], "no current"); r = [f"v_{{{J}}}(t)=" + ("" if rr == "0" else f"{rr}\\,{il}(t)+") + f"{q[0]}\\frac{{d{il}}}{{dt}}", f"{il}[m]=" + (f"{il}[m-1]+\\frac{{h}}{{{q[0]}}}\\,{v}" if rr == "0" else f"\\frac{{\\frac{{{q[0]}}}{{h}}\\,{il}[m-1]+{v}}}{{{rr}+\\frac{{{q[0]}}}{{h}}}}"), f"{i}={il}[m]+{q[2]}\\,{v}"]
        if k == "K": F = f"\\varphi_{{{J}}}"; il = f"i_{{L,{J}}}"; s.state.append((f"{F}[0]", names[0], q[2] if q[2] == "0" else f"\\varphi({q[2]})", "no flux")); r = [f"v_{{{J}}}(t)={q[0]}\\frac{{d{F}}}{{dt}},\\qquad L(i)={q[0]}\\frac{{d{F}}}{{di}}", f"{F}[m]={F}[m-1]+\\frac{{h}}{{{q[0]}}}\\,{v}", f"{il}[m]=\\operatorname{{sign}}({F}[m])\\cdot\\operatorname{{table}}\\left(\\left|{F}[m]\\right|;\\ {q[4]},\\ {q[3]}\\right)", f"{i}={il}[m]+{q[1]}\\,{v}"]
        if k == "C": vc = f"v_{{C,{J}}}"; [s.state.append((f"v_{{C,{tt(n)}}}[0]", n, ex(s.parts[n]["val"][2]), "initial target of the block")) for n in names]; r = [f"i_{{{J}}}(t)={q[0]}\\frac{{d{vc}}}{{dt}}", f"v_{{{J}}}(t)={vc}(t)+{q[1]}\\,i_{{{J}}}(t)", f"{i}=\\frac{{{v}-{vc}[m-1]}}{{{q[1]}+\\frac{{h}}{{{q[0]}}}}}", f"{vc}[m]={vc}[m-1]+\\frac{{h}}{{{q[0]}}}\\,{i}"]
        if k == "D": r = [f"{i}=" + cases((f"\\dfrac{{{v}-{q[0]}\\,(1-{q[1]}\\cdot {q[2]})}}{{{q[1]}}}", f"$\\text{{if }}{v}>{q[0]}"), (f"{q[2]}\\,{v}", "else (blocks)"))]
        if k == "S": r = [f"{i}=" + cases((f"\\dfrac{{{v}}}{{{q[0]}}}", f"$\\text{{if }}{c}>{q[2]}"), (f"{q[1]}\\,{v}", "else (open)"))]
        if k == "F": s.state += [("E[0]", names[0], "0", "fuse is cold")]; r = [f"E[m]=E[m-1]+h\\left({i}\\right)^2\\,\\mathbb{{I}}\\left(\\left|{i}\\right|>{q[3]}\\right)", f"{i}=" + cases((f"\\dfrac{{{v}}}{{{q[0]}}}", f"$\\text{{while }}E[m]<{q[2]}"), (f"{q[1]}\\,{v}", "afterwards, for ever (blown)"))]
        if k == "Z": s.state += [("w[0]", names[0], "0", "no charge")]; r = [f"w[m]={v}-{q[4]}\\,{i}", f"i_w[m]=" + cases((f"\\dfrac{{w[m]}}{{{q[2]}}}", f"$\\text{{if }}|w[m]|\\le {q[0]}"), (f"\\dfrac{{w[m]-{q[0]}}}{{{q[1]}}}+\\dfrac{{{q[0]}}}{{{q[2]}}}", f"$\\text{{if }}w[m]>{q[0]}"), (f"\\dfrac{{w[m]+{q[0]}}}{{{q[1]}}}-\\dfrac{{{q[0]}}}{{{q[2]}}}", f"$\\text{{if }}w[m]<-{q[0]}")), f"{i}=i_w[m]+{q[3]}\\,\\frac{{w[m]-w[m-1]}}{{h}}"]
        if k == "Q": r = [f"i_{{\\mathrm{{ch}}}}=" + cases((f"\\dfrac{{{v}}}{{{q[0]}}}", f"$\\text{{if }}{c}>{q[2]}"), (f"{q[1]}\\,{v}", "else")), f"i_{{\\mathrm{{bd}}}}=" + cases((f"\\dfrac{{-{v}-{q[3]}\\,(1-{q[4]}\\,{q[5]})}}{{{q[4]}}}", f"$\\text{{if }}-{v}>{q[3]}"), (f"-{q[5]}\\,{v}", "else")), f"{i}=i_{{\\mathrm{{ch}}}}-i_{{\\mathrm{{bd}}}}"]
        if k == "T": [s.state.append((f"z_{{{tt(n)}}}[-1]", n, "0", "not conducting")) for n in names]; r = [f"z_j[m]=\\mathbb{{I}}\\left({v}>{q[0]}\\right)\\land\\left(z_j[m-1]\\lor \\mathbb{{I}}\\left({c}>{q[3]}\\right)\\right)", f"{i}=" + cases((f"\\dfrac{{{v}-{q[0]}\\,(1-{q[1]}\\,{q[2]})}}{{{q[1]}}}", "$\\text{if }z_j[m]=1"), (f"{q[2]}\\,{v}", "else (blocks)"))]
        if k == "I": r = [f"{i}={c}"]
        if k == "V": r = [f"{v}={c}"]
        if k == "A": r = [f"{v}=0"] + ([f"{i}=\\text{{current of the neighbour module}}"] if names[0] in s.m.given else [f"{i}=\\text{{current that the node equations give}}"])
        if k == "U": r = [f"{i}=0"]
        two = lambda a, n: f"{a}_{{2,{tt(n)}}}[m]"; n0 = names[0]
        if k in "XM": volt = [f"v_{{{tt(n0)}}}[m]={s.e(p['nodes'][0])}-{s.e(p['nodes'][1])},\\qquad {two('v', n0)}={s.e(p['nodes'][2])}-{s.e(p['nodes'][3])}"]
        if k == "X": r = [f"{v}={q[0]}\\,{two('v', n0)},\\qquad {two('i', n0)}=-{q[0]}\\,{i}"]
        if k == "M":
            il = "\\mathbf i_L"; M = f"\\begin{{bmatrix}}{q[0]}&M\\\\M&{q[1]}\\end{{bmatrix}}"; s.state.append((il + "[0]", n0, "0", "no current in either winding"))
            r = [f"M={q[2]}\\sqrt{{{q[0]}\\cdot {q[1]}}},\\qquad \\mathbf L={M}", f"\\mathbf v(t)={q[3]}\\,{il}(t)+\\mathbf L\\frac{{d{il}}}{{dt}},\\qquad \\mathbf v=\\begin{{bmatrix}}v_{{{tt(n0)}}}\\\\v_{{2,{tt(n0)}}}\\end{{bmatrix}}", f"{il}[m]=\\left({q[3]}\\,\\mathbf 1+\\tfrac1h\\mathbf L\\right)^{{-1}}\\left(\\tfrac1h\\mathbf L\\,{il}[m-1]+\\mathbf v[m]\\right)", f"\\mathbf i[m]={il}[m]+{q[4]}\\,\\mathbf v[m]"]
        gate = [f"s_{{{tt(n)}}}[m]={x}" for n, x in zip(names, cmd)] if len(set(cmd)) > 1 else []
        if len(volt) > 2: volt = [",\\quad ".join(volt[a:a + 2]) for a in range(0, len(volt), 2)]
        if len(gate) > 1: gate = [",\\quad ".join(gate[a:a + 2]) for a in range(0, len(gate), 2)]
        return stack(*("&" + x for x in volt + ([pre] + r if many else r) + gate))


def render(tex):
    js = "const k=require(process.argv[1]);let s='';process.stdin.on('data',d=>s+=d).on('end',()=>process.stdout.write(JSON.stringify(JSON.parse(s).map(x=>k.renderToString(x[0],{displayMode:x[1],output:'html',strict:'ignore',throwOnError:true})))))"
    r = subprocess.run(["node", "-e", js, str(KATEX / "dist/katex.js")], input=json.dumps(tex), capture_output=True, text=True, encoding="utf-8")
    assert r.returncode == 0, r.stderr[:1500]; return json.loads(r.stdout)


def results(tag):
    """Largest difference of every result over all runs, as a share of its peak value."""
    D, runs = {}, []
    for f in sorted(RES.glob(f"{tag}_equations_*.json")):
        d = json.loads(f.read_text(encoding="utf-8"))
        if "modules" not in d: continue
        runs.append(d)
        for m in d["modules"]:
            for r in m["rows"]:
                q = D.setdefault((m["module"], r["name"]), dict(rel=0, dif=0, chg=0, run="")); e = r["diff"] / max(r["size"], 1e-6 if tag >= "T05" else 1e-12); q["chg"] += r["changes"]
                if e >= q["rel"]: q.update(rel=e, dif=r["diff"], size=r["size"], run=d["run"], at=r["at_ms"], off=r["steps_off"])
    return D, runs


def sci(x):
    if x == 0: return "0"
    if x < 1e-15: return "&lt; 10<sup>−15</sup>"
    m, e = f"{x:.0e}".split("e")
    if e == "+00": return m
    return ("" if m == "1" else m + "·") + f"10<sup>{int(e)}</sup>".replace("-", "−")
def tab(head, rows, cls=""): return f'<table class="{cls}"><thead><tr>' + "".join(f"<th>{x}</th>" for x in head) + "</tr></thead><tbody>" + "".join("<tr>" + "".join(f"<td>{x}</td>" for x in q) + "</tr>" for q in rows) + "</tbody></table>"
SHOW = {"Relay": "Relay with hysteresis", "ZeroOrderHold": "Zero-Order Hold", "DiscreteIntegrator": "Discrete-Time Integrator", "DiscreteFir": "Discrete FIR Filter", "TransferFcn": "Transfer Fcn", "Lookup_n-D": "1-D Lookup Table", "Sin": "Sine Wave", "Saturate": "Saturation", "Logic": "Logical Operator", "RelationalOperator": "Relational Operator", "ToWorkspace": "To Workspace", "DataTypeConversion": "Data Type Conversion", "UnitDelay": "Unit Delay", "DiscreteFilter": "Discrete Filter", "Step": "Step", "Inport": "In1", "Outport": "Out1", "Sum": "Add", "DiscretePulseGenerator": "Pulse Generator"}
RULES = [("Gain", r"y=K\,u", {"Gain"}), ("Add", r"y=\pm u_1\pm u_2", {"Sum"}), ("Product", r"y=u_1\cdot u_2\quad\text{or}\quad y=u_1/u_2", {"Product"}), ("Abs, Sqrt", r"y=|u|,\qquad y=\sqrt u", {"Abs", "Sqrt"}), ("Saturation", r"y=\min(\max(u,\,L),\,U)", {"Saturate"}), ("Switch", r"y=u_1\text{ if }u_2\ne 0\text{, else }u_3", {"Switch"}),
 ("Relational Operator, Compare To Constant", r"y=\mathbb I(\text{condition})\in\{0,1\}", {"RelationalOperator", "Compare To Constant"}), ("Logical Operator", r"\text{AND }y=u_1\land u_2,\quad \text{OR }y=u_1\lor u_2,\quad \text{NOT }y=\lnot u", {"Logic"}), ("Relay", r"q[n]=1\text{ if }u\ge U_{\rm on},\ 0\text{ if }u\le U_{\rm off},\text{ else }q[n-1]", {"Relay"}),
 ("Unit Delay", r"y[n]=u[n-1]", {"UnitDelay"}), ("Delay", r"y[m]=u[m-N]", {"Delay"}), ("Repeating Sequence Stair", r"\text{one value of the list in every step, then again from the start}", {"Repeating Sequence Stair"}), ("Zero-Order Hold", r"y[n]=u(t)\big|_{t=nT_s}", {"ZeroOrderHold"}), ("Quantizer", r"y=\Delta\cdot\operatorname{round}(u/\Delta)", {"Quantizer"}), ("Discrete-Time Integrator, Forward Euler, with reset", r"y[n]=0\text{ in a reset, else }x[n];\qquad x[n+1]=y[n]+T_s\,u[n]", {"DiscreteIntegrator"}),
 ("Discrete FIR Filter (moving mean)", r"y[n]=\frac1N\sum_{i=0}^{N-1}u[n-i]", {"DiscreteFir"}), ("Transfer Fcn, first order", r"H(s)=\frac{1}{\tau s+1}\ \Rightarrow\ y[m+1]=e^{-h/\tau}y[m]+(1-e^{-h/\tau})\,u[m]", {"TransferFcn"}), ("1-D Lookup Table", r"\text{straight line between the points, constant outside}", {"Lookup_n-D"}),
 ("Math Function, exp", r"y=e^{u}", {"Math exp"}), ("Math Function, mod and pow", r"y=u_1-u_2\cdot\lfloor u_1/u_2\rfloor,\qquad y=u_1^{\,u_2}", {"Math mod", "Math pow"}), ("MinMax", r"y=\min(u_1,u_2)", {"MinMax"}), ("Mux, Demux", r"y=[\,u_1\ \ u_2\,],\qquad y_1=\text{column A},\ y_2=\text{column B}", {"Mux"}), ("Ideal Transformer", r"v_1=n\,v_2,\qquad i_2=-n\,i_1", {"Ideal Transformer"}), ("Pulse Generator", r"\text{1 for the first steps of every cycle, then 0}", {"DiscretePulseGenerator"}), ("Discrete Filter, first order", r"y[m]=y[m-1]+a\,(u[m]-y[m-1])", {"first order"}), ("Discrete Filter, second order", r"y[k]=b_0u[k]+b_1u[k-1]+b_2u[k-2]-a_1y[k-1]-a_2y[k-2]", {"DiscreteFilter"}), ("Nonlinear Inductor", r"v=N\frac{d\varphi}{dt}\ \Rightarrow\ \varphi[m]=\varphi[m-1]+\frac hN v[m],\qquad i=\operatorname{table}(\varphi)", {"Nonlinear Inductor"}),
 ("Resistor", r"i=v/R", {"Resistor"}), ("Inductor", r"v=L\frac{di}{dt}\ \Rightarrow\ i[m]=i[m-1]+\frac hL v[m]", {"Inductor"}), ("Capacitor", r"i=C\frac{dv}{dt}\ \Rightarrow\ v[m]=v[m-1]+\frac hC i[m]", {"Capacitor"}), ("Node", r"\sum i=0\text{ at every inner node}", {"Resistor"})]

NEW = ("Ideal Transformer", "MinMax", "Mux, Demux", "Pulse Generator")                 # rules that only the guides from topic 5 on show


def annex(tag):
    M = ek.load(tag); D, runs = results(tag); rolemod = __import__("blocks_" + tag); order = {"UP_Utility_Grid": 0}; M.sort(key=lambda m: (order.get(m.name, 9 if m.name.startswith("DOWN") else 1), m.name))
    role = {}
    if getattr(rolemod, "R", None) == {}: [rolemod.step(n) for n in rolemod.C]                     # tables of block_auto.py are made on demand
    for mod, rows in (getattr(rolemod, "R", {}).items() if hasattr(rolemod, "R") else ((k, [r for *_, R in v for r in R]) for k, v in rolemod.C.items())):
        for r in rows:
            for n in r[0].split(","): role.setdefault((mod, n.strip()), r[1])
    for r in getattr(rolemod, "LOGIC", []): [role.setdefault(("N6_Lockout_Brownout_Dropout", n.strip()), r[1]) for n in r[0].split(",")]
    base = json.loads((RES / f"{tag}_equations_{runs[0]['run']}.json").read_text(encoding="utf-8")); val = json.loads((HERE / tag / "model_values.json").read_text(encoding="utf-8"))
    rate = {}
    for m in M:
        for b in m.B.values():
            if b.get("T"): rate[round(b["T"] * 1e9)] = b["T"]
    if M[0].step: rate[round(M[0].step * 1e9)] = M[0].step
    let = dict(zip(sorted(rate), "m r q n k".split() if tag == "T05" else ("m q n k" if tag == "T03" else "m n q k").split() if len(rate) == 4 else "m q n".split() if tag == "T04" else "m r n".split() if tag == "T06" else "m n k".split())); assert len(rate) <= (5 if tag == "T05" else 4), rate
    names = {"m": ("Ts_sim", "solver step of the circuit, also called h"), "n": ("Ts_ctrl", "controller step"), "k": ("Ts_rms", "samples for the RMS value"), "q": ("Ts_m", "samples of the power meter")}
    if tag in ("T03", "T04"): names.update(k=("Ts_v", "step of the voltage loop"), q=("Ts_log", "step of the recorders"), n=("Ts_ctrl", "controller step, one switching cycle"))
    if tag == "T05": names = {"m": ("Ts", "fast step of the circuit, also called h. It belongs to the stage in use"), "r": ("Ts_log", "step of the recorders"), "q": ("Ts_sim", "step of the 400 V bus"), "n": ("Ts_ctrl", "controller step"), "k": ("Ts_v", "step of the voltage loop of the PFC stand-in")}
    if tag == "T06": names = {"m": ("Ts", "step of the circuit, also called h: 400 steps in one switching cycle"), "r": ("Ts_log", "step of the recorders"), "n": ("Ts_ctrl", "controller step, two switching cycles")}
    Tex.names = names; d0 = 1 if M[0].name.startswith("N0") else 0                       # a module [N0] gets the equation numbers (0.x), so [N1] stays (1.x)
    T, H = [], []                                                                   # formulas, page
    def f(x, d=True): T.append((x, d)); return f"\x00{len(T) - 1}\x00"
    w = H.append; steps = sum(r["steps"] for r in runs); nres = sum(len(m["rows"]) for m in runs[0]["modules"]); bad = [(k, q) for k, q in D.items() if q["rel"] > 1e-5]
    w(f'<h2 class="new">Annex A. Every block as an equation, checked against the model</h2><p>This annex turns the model into mathematics. Every block has one numbered equation. The names are exactly the names in the model. The same equations are written as MATLAB functions, one for each module. They calculate the module again, step by step, without Simulink.</p>')
    w(f'<div class="box"><p><b>Result.</b> {nres} signals, voltages and currents in {len(M)} modules were compared with the model at every solver step, in {len(runs)} runs with {steps:,} steps together. The largest difference is {sci(max(q["rel"] for k, q in D.items() if q["rel"] <= 1e-5))} of the peak value' + ((f', except for {len(bad)} results that are explained in A.3' if len(bad) > 1 else ', except for one result that is explained in A.3') if bad else "") + '.</p></div>')
    w("<h3>A.1 How to read the equations</h3>")
    w(tab(["Sign", "Meaning"], [*([[f(r"x=[x_1\ \ x_2]", False), "a signal with two columns: the first for " + ("rectifier A, the second for rectifier B" if tag == "T05" else "phase 1, the second for phase 2. In [N4] and [N5] a signal can also have one column for every switch") + ". Every rule works on " + ("both" if tag == "T05" else "all") + " columns in the same way"]] if tag >= "T05" else []), [f("x(t)", False), "a signal that may change at any time"], [f("x[n]", False), "a signal that exists only in steps. Between two steps it keeps its value"], *[[f(f"{a}", False) + f": {f('t=' + a + chr(92) + ',' + sym(names[a][0]), False)}", f"{names[a][1]}, {rate[r] * 1e6:.6g} µs"] for r, a in let.items()],
        [f(r"\mathbb I(\ldots)", False), "1 if the condition is true, otherwise 0"], [f(r"\land,\ \lor,\ \lnot", False), "AND, OR, NOT"], [f("e_{1},\\ e_{\\mathrm{L}}", False), "potential of a node or of a port against " + ({"T05": "the zero point of its own side of the transformer", "T06": "the ground SGND"}.get(tag, "PE_ground"))], [f(r"v_{\texttt{D1}},\ i_{\texttt{D1}}", False), "voltage of a part from its + to its − terminal, and the current in this direction"]], "eqs"))
    w("<p>All blocks of one line use the values of the same moment. If a slow signal feeds a fast block, the last value of the slow signal counts. The green number at the right of an equation is the largest difference from the model in all runs, divided by the peak value of the signal. Blocks without a green number only pass a value on.</p><h3>A.2 Translation rules</h3>")
    used = {"first order" if b["type"] == "DiscreteFilter" and ek.first_order(b) else b["type"] for m in M for b in m.B.values()} | {"Math " + b["par"]["Operator"]["value"] for m in M for b in m.B.values() if b["type"] == "Math"} | {b["kind"] for m in M for b in m.B.values()}
    w(tab(["Block", "Equation"], [[a, f(b.replace("y_1=\\text{column A},\\ y_2=\\text{column B}", "y_j=\\text{column }j").replace("(u_1,u_2)", "(u_1,u_2,\\ldots)") if tag > "T05" else b, False)] for a, b, c in RULES if c & used and (tag >= "T05" or a not in NEW)], "eqs"))
    w('<p>The circuit is solved like the model does it: with Backward Euler and the fixed step ' + f("h=" + sym("Ts" if tag >= "T05" else "Ts_sim"), False) + '. Every part is a straight line in one step. All node equations are solved together. If a diode changes from blocking to conducting, the step is solved again. The file <code>Equations/circuit_step.m</code> does this for all modules.</p>')
    w("<h3>A.3 Comparison with the model</h3>" + tab(["Run", "What happens", "Steps"], [[r["run"], (r["about"].replace(" us", " µs") if tag > "T05" else r["about"]).replace("ohm", "Ω").replace("I2t", "I²t"), f'{r["steps"]:,}'] for r in runs]))
    rows = []
    for m in M:
        q = {k: v for k, v in D.items() if k[0] == m.name}; b = max(q, key=lambda k: q[k]["rel"]); rows.append([f"<code>{m.name}</code>", len(q), sci(q[b]["rel"]), f"<code>{b[1]}</code>" if q[b]["rel"] else "every result is exact"])
    w(tab(["Module", "Results", "Largest difference / peak", "Where"], rows))
    w(NOTE[tag])
    w(f'<p>To repeat it, open the project and run:</p><pre>cd 02_Simulations_and_Calculations/Verification\ncompare_equations(\'{tag}\')          % all runs\ncompare_equations(\'{tag}\', 1)       % only the first run</pre><p>The function of a module is <code>Equations/verify_&lt;module&gt;.m</code>. It gets only the inputs of its own module: the signals at its inports and the potentials at its ports. Everything inside is calculated from ' + f("t=0", False) + " on.</p>")
    prompt = {(*z["block"].split("/")[-2:], z["param"]): {"vc": "Initial target", "const": "Constant value", "LocalSolverSampleTime": "Sample time"}.get(z["param"], z["prompt"].rstrip(":")) for z in json.loads((HERE / tag / "model_settings.json").read_text(encoding="utf-8"))}
    for c, m in enumerate(M, 4):
        x = Tex(m, let); no = [0]; pref = f"A{c}"; tn = m.name; stages = STAGES[tn]; listed = [n for _, s in stages for it in s.split() for n in it.split("+")]
        tags = {}
        for tag_, (a, g, f_, b) in TAGS.get(tn, {}).items():
            assert a in m.src[b].values(), (tn, tag_); tags[g] = ("Goto", f"\\text{{tag }}{tt(tag_)}={x.o(a)}", f"goes to <code>{f_}</code>"); tags[f_] = ("From", f"{tt(f_)}{x.idx(a)}=\\text{{tag }}{tt(tag_)}={x.o(a)}", f"goes to <code>{b}</code>")
        want = {n for n, b in m.B.items() if b["type"] != "PMIOPort"} | set(tags); assert set(listed) == want and len(listed) == len(want), (tn, want ^ set(listed))
        w(f'<h3 class="mod" id="{pref}">A.{c} <code>{tn}</code></h3>')
        if m.inner: w("<p>Inner nodes and the terminals that meet there. The ports have the name of the port.</p>" + tab(["Node", "Terminals", "Name in the MATLAB function"], [[f(x.node[n], False), ", ".join(dict.fromkeys(f"<code>{t.rsplit('.', 1)[0]}</code>" for t in m.node[n] if m.B[t.rsplit('.', 1)[0]]["type"] == "SimscapeBlock")), f'<code class="long">e_{n}</code>'] for n in m.inner], "nodes"))
        for si, (title, s) in enumerate(stages):
            w(f'<h4>Stage {"ABCDEFGH"[si]}: {title}</h4>')
            for it in s.split():
                g = it.split("+"); no[0] += 1
                if g[0] in tags:
                    kind, fx, foot = tags[g[0]]; w(f'<div class="eq"><div class="who"><b>{g[0]}</b><span>{kind}</span></div><div class="fx">{f(fx)}<p>{ROLE[tn][g[0]]} · {foot}</p></div><div class="nr">({c - 3 - d0}.{no[0]})</div></div>'); continue
                b = m.B[g[0]]
                if b["type"] == "SimscapeBlock" and b["kind"] != "Electrical Reference":
                    assert len({(m.B[n]["kind"], tuple(next(p for p in m.parts if p["name"] == n)["val"][:2])) for n in g}) == 1, (tn, g); fx = x.part(g); keys = [a + n for n in g for a in ("v_", "i_", "v2_", "i2_")]; kind = b["kind"]; say = ""
                elif b["kind"] == "Electrical Reference": fx = f"e_{{{tt(g[0])}}}=0" if g[0] in m.gnd else "e=0"; keys = []; kind = b["kind"]; say = ROLE.get(tn, {}).get(g[0], "zero point of all potentials") if tag >= "T05" else "zero point of all potentials"
                elif b["kind"] == "Solver Configuration": fx = f"t=m\\,h,\\qquad h={ex(b['par']['LocalSolverSampleTime']['value'])}"; keys = []; kind = b["kind"]; say = "Backward Euler with a fixed step"
                else:
                    fx = x.signal(g[0]); keys = g; kind = SHOW.get(b["type"], b["type"]) if b["type"] != "SubSystem" else b["kind"]; say = ROLE.get(tn, {}).get(g[0], "") or (ROLE.get(g[0], "") if b["type"] in ("Inport", "Outport", "Clock") else "") or role.get((tn, g[0]), "") or ("recorded for the graphs" if b["type"] == "ToWorkspace" else "")
                if tag >= "T05" and kind == "Math": kind = "Math Function, " + b["par"]["Operator"]["value"]
                hit = [D[(tn, y)]["rel"] for y in keys if (tn, y) in D]; to = [n for n, q in m.src.items() if g[0] in q.values() and m.B[n]["type"] != "SimscapeBlock"] + [p["name"] for p in m.parts if p["cmd"] == g[0]]
                say = re.sub(r"\.$", "", say); foot = " · ".join(q for q in (say, "goes to " + ", ".join(f"<code>{n}</code>" for n in dict.fromkeys(to)) if to else "") if q)
                w(f'<div class="eq"><div class="who"><b>{"<br>".join(g)}</b><span>{escape(kind)}</span></div><div class="fx">{f(fx)}' + (f'<p>{foot}</p>' if foot else "") + f'</div><div class="nr">({c - 3 - d0}.{no[0]})' + (f'<span>{"exact" if max(hit) == 0 else "Δ " + sci(max(hit))}</span>' if hit else "") + "</div></div>")
        if m.inner:
            w("<h4>Node equations</h4>"); no[0] += 1; r = []
            for n in m.inner:
                q = []
                for p in m.parts:
                    if p["kind"] == "U": continue
                    for j, nd in enumerate(p["nodes"]):
                        if nd == n: q.append(("+" if j % 2 == 0 else "-") + (f"i_{{{tt(p['name'])}}}" if j < 2 else f"i_{{2,{tt(p['name'])}}}"))
                lines = ["".join(q[a:a + 5]) for a in range(0, len(q), 5)]; lines[0] = lines[0].lstrip("+"); r.append(f"&{x.node[n]}:\\quad " + "\\\\&\\qquad\\ ".join(lines) + "=0")
            w(f'<div class="eq"><div class="who"><b>{len(m.inner)} node{"s" if len(m.inner) > 1 else ""}</b><span>Kirchhoff, all at step m</span></div><div class="fx">{f(stack(*r))}<p>solved together with the equations of the parts; the potentials of the ports are given</p></div><div class="nr">({c - 3 - d0}.{no[0]})</div></div>')
        if x.state: w("<h4>States at the start</h4>" + tab(["State", "Block", "Value", "Meaning"], [[f(a, False), f"<code>{n}</code>", f(v, False), z] for a, n, v, z in x.state], "eqs"))
        pr = []; fields = {(z["block"].split("/")[-1], z["param"]): z["mask"] for z in json.loads((HERE / tag / "model_settings.json").read_text(encoding="utf-8")) if z["block"].split("/")[-2] == tn}
        for q in m.mask:
            use = {}
            for n, b in m.B.items():
                for z in b["par"].values():
                    if tag >= "T05" and z["param"] in ("ExternalReset", "LimitOutput", "Operator", "Criteria", "Function", "PulseType"): continue
                    if re.search(rf"(?<![\w.]){re.escape(q['name'])}(?!\w)", z["value"]) and (z["param"] not in ("R", "Ron") if b["kind"] != "Resistor" else z["param"] == "R"): use.setdefault(prompt.get((tn, n, z["param"]), {"ron": "On resistance"}.get(z["param"], z["param"])), []).append(n)
            if not use:                                                             # a value that only the recorders or a step source use
                for (_, n, z), t in prompt.items():
                    if _ == tn and n in m.B and m.B[n]["type"] in ("ToWorkspace", "Step") and q["name"] in fields.get((n, z), "").split(","): use.setdefault(t, []).append(n)
            assert use, (tn, q["name"]); v = eval_(q["value"], val); u = re.search(r"\(([^()]*(?:\([^()]*\))?[^()]*)\)$", q["prompt"]); un = u[1] if u else ""
            pr.append([f(sym(q["name"]), False), f"<code>{q['name']}</code>", f"<code>{escape(q['value'])}</code>", f"{show(v)} {UNITS.get(un, un)}", "; ".join(f"<b>{', '.join(dict.fromkeys(b))}</b>: {p}" for p, b in use.items())])
        if pr: w("<h4>Symbols, mask names and block fields</h4>" + tab(["Symbol", "Mask name", "Value", "Number", "Block: field"], pr, "par"))
        code = (ek.OUT / f"verify_{tn}.m").read_text(encoding="utf-8"); w(f"<h4>The same equations in MATLAB: <code>verify_{tn}.m</code></h4><pre class=\"code\">{escape(code)}</pre>")
    R = render(T); page = "".join(H); page = re.sub("\x00(\\d+)\x00", lambda z: R[int(z[1])], page)
    import base64
    css = (KATEX / "dist/katex.min.css").read_text(encoding="utf-8")
    css = re.sub(r"src:url\(fonts/([\w-]+)\.woff2\) format\(\"woff2\"\)[^;}]*", lambda z: f'src:url(data:font/woff2;base64,{base64.b64encode((KATEX / "dist/fonts" / (z[1] + ".woff2")).read_bytes()).decode()}) format("woff2")', css)
    return "<style>" + css + CSS + "</style><div class=\"annex\">" + page + "</div>"


UNITS = {"Ohm": "Ω", "ohm": "Ω", "-": "", "A^2*s": "A²s", "W/(V*s)": "W/(V·s)", "deg": "°", "A^2": "A²", "1/(A*s)": "1/(A·s)", "C": "°C"}
def eval_(e, val):
    if "Iso" in val: e = re.sub(r"Iso\.sel\((\d), Iso\.mode\)", lambda z: str(int(int(z[1]) == val["Iso"]["mode"])), e); e = re.sub(r"\b(Iso|Up|Down|Dc)\.(\w+)\((Iso\.mode|\d+)\)", lambda z: repr(val[z[1]][z[2]][(val["Iso"]["mode"] if z[3] == "Iso.mode" else int(z[3])) - 1]), e).replace("~=", "!=").replace("&&", " and ").replace("||", " or ").replace("any([", "max([")
    e2 = re.sub(r"\b(Fe|Pfc|AcIn|Down|Specs|SimCtrl|Boost|Bus|Iso|Up|Ctrl|Grid|Dc|DCDC)\.(\w+)", lambda z: f"val['{z[1]}']['{z[2]}']", e).replace("^", "**")
    try: return eval(e2, {"val": val, "pi": 3.141592653589793, "double": float, "round": round, "max": max, "min": min})
    except Exception: return e
def show(v):
    if isinstance(v, list): return f"{len(v)} values, {show(min(v))} to {show(max(v))}" if len(v) > 12 else "[" + ", ".join(show(q) for q in v) + "]"      # written out, a long list is wider than the page
    if isinstance(v, str): return escape(v)
    if v == 0 or 1e-2 <= abs(v) < 1e5: return f"{v:.5g}"
    m, e = f"{v:.3e}".split("e"); m = m.rstrip("0").rstrip("."); return (f"{m}·" if m != "1" else "") + f"10<sup>{int(e)}</sup>".replace("-", "−")
NOTE = {"T01": """<div class="box"><p><b>Why two modules show a larger number.</b> In [N5] the value before the A/D converter differs by about one millionth. At one moment of run A, 9.846 ms, this value lies almost exactly between two steps of the converter, so the model and the equation round to different sides. The result is one converter step, 0.22 V, for two samples.
In the grid module the plug contact has only 1 mΩ. During the 2 kV surge a difference of 0.37 mV between model and equation is therefore already 0.37 A.</p></div>""",
 "T02": """<div class="box"><p><b>Found while comparing.</b> The Thyristor block has a field for the holding current, 0.05 A. In these runs it had no effect: the thyristor conducted until its current reached 0 A, not 0.05 A. Equation (5.31) follows the model. A real thyristor turns off a little earlier, when its current falls below the holding current.</p></div>"""}
NOTE["T03"] = """<div class="box"><p><b>Two kinds of larger numbers.</b> In run 5 some voltages of [N1] differ by 0.010 V in the very first solver step. In all other 11 699 steps they are equal. It is the step from the start values into the running circuit; why the model starts 0.010 V away was not examined further. The other case is a wire without current: in runs 3, 4 and 6 the link J11 of [N1] is open, so the resistor R_L1 carries less than a millionth of an ampere. The difference there is smaller than 10<sup>−11</sup> A. This is the rounding of the computer, divided by a very small peak value.</p></div>
<p><b>Is every block really tested?</b> A comparison is worth nothing if a signal never moves. So the runs were chosen until every signal changes at least once: both trips, the latch, the pause at 415 V, the soft start, both halves of the mains, and the test signal. Only the constants stay constant.</p>
<p><b>The start is shortened.</b> In runs 1 to 4 and 6 topic 1 releases the PFC as soon as it has measured 1 V, and each run begins 0.4 ms before a zero crossing. This saves 240 ms of simulation. The equations of topic 3 do not change by it.</p>"""
NOTE["T05"] = """<div class="box"><p><b>Where larger numbers come from.</b> The two signals with the difference 1 are <code>peak</code> and <code>trip_or_stay</code> in [N1], in one single step at the very start of run 6. There the current of Q_A and its limit are both 0, and the question is: is 0 larger than 0? The model sees a rest of 10<sup>−18</sup> A, the equation does not. Nothing else changes by it.
All other larger numbers belong to parts that have no work in this run: a link that is open, a winding without load, a leg that is switched off. Their currents are below a millionth of an ampere, and the difference is smaller than 10<sup>−9</sup> A. That is the rounding of the computer, divided by a very small peak value. For values below 10<sup>−6</sup> the difference is divided by 10<sup>−6</sup>.</p></div>
<p><b>Is every block really tested?</b> A comparison is worth nothing if a signal never moves. The six runs use every converter once, and they contain a load step, a short circuit, a lost load, both trips, a complete start from the mains and a weak optocoupler. Only the constants stay constant, and three drain nodes whose sensor has no resistance.</p>
<p><b>One limit is lowered.</b> In run 4 the limit of the overvoltage trip is 48.1 V instead of 62 V, so that it trips within 150 µs. The equations stay the same, only one number in the mask changes.</p>"""
NOTE["T06"] = """<div class="box"><p><b>Where the largest number comes from.</b> In runs 4 and 8 the battery stage is off. Only some millionths of an ampere flow into the pack, through resistors that stand for leakage. The difference there is smaller than 10<sup>−10</sup> A. That is the rounding of the computer, divided by a very small peak value. In [N3] and [N7] every result is exact.</p></div>
<p><b>Is every block really tested?</b> A comparison is worth nothing if a signal never moves. The eight runs use the buck region, the region where both legs switch, the boost region, current mode, voltage mode, fixed duty cycle and the classical buck-boost. They contain a load step, a short circuit, a cold start, a full battery, a mains failure, a battery that is cut off, and all five trips: 63 V, phase 1, phase 2, battery current, battery voltage. Only the constants stay constant, and three inner nodes that are held by a sensor or a source.</p>
<p><b>Some limits are lowered.</b> A real trip level is far away from normal work. To reach it within half a millisecond, some runs use a lower number in the mask, for example 15 A instead of 22 A. The table names each of them. The equations stay the same.</p>"""
NOTE["T04"] = """<div class="box"><p><b>Where the largest number comes from.</b> It is the current of the filter capacitor C_F in [N4], in the very first solver step of each run. This current is only some billionths of an ampere, and the difference is smaller than 10<sup>−13</sup> A. That is the rounding of the computer, divided by a very small peak value.</p></div>
<p><b>Is every block really tested?</b> A comparison is worth nothing if a signal never moves. The four runs were chosen until every signal changes at least once: BUS_OK, pre-charge, short circuit, trip and latch, discharge, and the test signal. Only the constants (two temperatures, the two inputs of the timers, <code>fitted</code>) and the power tables of the LLC converter and of converter B keep one value.</p>
<p><b>Two times are shortened.</b> In run 2 the pause before the discharge is 5 ms instead of 0.3 s, and its longest time is 10 ms instead of 3 s. So the run needs 85 ms and not 4 s. The equations stay the same, only two numbers in the mask change.</p>"""
CSS = """
.katex { font-size: 1.04em; } .katex-display { margin: 0; text-align: left; } .katex-display > .katex { text-align: left; white-space: normal; } .annex h4 { font-size: 11pt; margin: 4.5mm 0 1.5mm; color: #1c2430; break-after: avoid; }
.eq { display: grid; grid-template-columns: 34mm 1fr 19mm; gap: 3mm; border-top: 1px solid #dbe2ea; padding: 1.7mm 0; break-inside: avoid; align-items: center; }
.eq .who b { display: block; font: 600 8.8pt/1.3 Consolas, monospace; overflow-wrap: anywhere; color: #143f78; } .eq .who span { display: block; font-size: 8pt; line-height: 1.25; color: #5b6673; }
.eq .fx p { font-size: 8.6pt; line-height: 1.35; color: #46525f; margin: 1mm 0 0; } .eq .fx code { font-size: 8pt; } .eq .fx { min-width: 0; }
.eq .nr { text-align: right; font-size: 9.5pt; white-space: nowrap; } .eq .nr span { display: block; font-size: 7.8pt; color: #267a3e; }
table.eqs td:first-child { white-space: nowrap; } table.par { font-size: 8.6pt; line-height: 1.3; break-inside: auto; } table.par td:nth-child(4) { white-space: nowrap; } table.par td, table.par th { padding: .7mm 1.6mm; } table.nodes { font-size: 8.8pt; } code.long { overflow-wrap: anywhere; font-size: 8pt; }
pre.code { font-size: 7.6pt; line-height: 1.32; break-inside: auto; overflow-wrap: anywhere; padding-left: 8mm; text-indent: -5mm; } .annex h4 code { font-size: 9.6pt; } h3.mod { margin-top: 11mm; padding-top: 3mm; border-top: 2px solid #1f57a4; font-size: 13.5pt; break-after: avoid; }
"""
if __name__ == "__main__":
    import sys
    s = annex(sys.argv[1]); print(len(s) // 1024, "KB")
    Path(sys.argv[2]).write_text(f'<!DOCTYPE html><html><head><meta charset="utf-8"><style>{(HERE / "guide.css").read_text(encoding="utf-8")}</style></head><body>{s}</body></html>', encoding="utf-8")
