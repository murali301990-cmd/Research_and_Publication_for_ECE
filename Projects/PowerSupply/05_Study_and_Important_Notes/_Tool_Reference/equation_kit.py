"""From the wiring of a model to equations: one MATLAB function for each module, and the terms for the printed specification.

  python equation_kit.py T01        reads T01/equations_net.json (export_equations.m), writes Verification/Equations/verify_<module>.m and T01/equations_map.json
Block names, wires, mask names and values all come from the model. A block without an equation, or a terminal without a wire, stops the run.
"""
import json, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = HERE.parents[1] / "02_Simulations_and_Calculations/Verification/Equations"

# part: letter for circuit_start, terminal + and - (or two pairs), terminal of the command, terminal of the result, names in the Simscape log, fields for circuit_start
PART = {
 "Resistor": ("R", ["L1", "R1"], None, None, ["p", "n"], ["R"]), "Inductor": ("L", ["L1", "R1"], None, None, ["p", "n"], ["l", "r", "g", "i_L"]), "Capacitor": ("C", ["L1", "R1"], None, None, ["p", "n"], ["c", "r", "vc"]),
 "Nonlinear Inductor": ("K", ["L1", "R1"], None, None, ["p", "n"], ["Nw", "G_parasitic", "i_L0", "current_data", "magnetic_flux_data"]),
 "Diode": ("D", ["L1", "R1"], None, None, ["p", "n"], ["Vf", "Ron", "Goff"]), "SPST Switch": ("S", ["L2", "R1"], "L1", None, ["p", "n"], ["R_closed", "G_open", "Threshold"]),
 "Fuse": ("F", ["L1", "R1"], None, None, ["p", "n"], ["R_closed", "G_open", "I2t", "I_rated"]), "Varistor": ("Z", ["L1", "R1"], None, None, ["p", "n"], ["vclamp", "ron", "roff", "c", "rseries"]),
 "MOSFET (Ideal, Switching)": ("Q", ["R1", "R2"], "L1", None, ["D", "S"], ["Rds", "Goff", "Vth", "diode_Vf", "diode_Ron", "diode_Goff"]), "Thyristor (Piecewise Linear)": ("T", ["R1", "R2"], "L1", None, ["A", "K"], ["Vf", "Ron", "Goff", "Vgt", "Ih"]),
 "Controlled Current Source": ("I", ["R2", "L1"], "R1", None, ["tail", "head"], []), "Controlled Voltage Source": ("V", ["L1", "R2"], "R1", None, ["p", "n"], []),
 "Current Sensor": ("A", ["L1", "R2"], None, "R1", ["p", "n"], []), "Voltage Sensor": ("U", ["L1", "R2"], None, "R1", ["p", "n"], []),
 "Ideal Transformer": ("X", ["L1", "L2", "R1", "R2"], None, None, ["p1", "n1", "p2", "n2"], ["n"]), "Mutual Inductor": ("M", ["L1", "L2", "R1", "R2"], None, None, ["p1", "n1", "p2", "n2"], ["L1", "L2", "k", "r", "g"])}
CURRENT = {"K": "inductor.i", "Q": "ids", "T": "iak", "A": "i1", "X": "i1"}; VOLT = {"K": "inductor.v", "Q": "vds", "T": "vak", "X": "v1"}
SILENT = {"Electrical Reference"}
STATE = {"TransferFcn", "UnitDelay", "Delay", "DiscreteIntegrator"}                         # the output of this step does not need the input of this step
CMP = {"~=": "~=", "==": "==", ">": ">", ">=": ">=", "<": "<", "<=": "<="}


UNIT = {"": "", "1": "", "Ohm": "", "V": "", "A": "", "F": "", "H": "", "Wb": "", "1/Ohm": "", "S": "", "A^2*s": "", "s": "", "W": "", "nF": "*1e-9", "uF": "*1e-6", "pF": "*1e-12", "mH": "*1e-3", "uH": "*1e-6", "mOhm": "*1e-3", "kOhm": "*1e3", "MOhm": "*1e6"}
def scaled(v, unit):
    """Value in SI units; an unknown unit stops the run."""
    assert unit in UNIT, f"unit {unit}"; return v + UNIT[unit]
def lst(x): return x if isinstance(x, list) else [x]


class Module:
    def __init__(s, raw, step=0):
        s.step = step                                                          # fixed-step model: blocks with this sample time run in every step
        s.name, s.path = raw["module"], raw["path"]; q = raw["mask"]; n = len(q) // 3
        s.mask = [dict(name=q[i], prompt=q[n + i], value=q[2 * n + i]) for i in range(n)]; s.names = {m["name"] for m in s.mask}
        s.B = {b["name"]: dict(b, par={p["param"]: p for p in lst(b["par"])}, kind=b["lib"].split("/")[-1]) for b in raw["blocks"]}
        s.src, s.out = {}, {}
        for to, i, fr, o in raw["wires"]: s.src.setdefault(to, {})[i] = fr; s.out[to, i] = o
        s.net(raw["nets"]); s.rates(); s.sort()

    # ---- wires of the circuit
    def net(s, nets):
        par = {}
        def f(x):
            while par.setdefault(x, x) != x: x = par[x]
            return x
        for t in nets:
            for x in t[1:]: par[f(x)] = f(t[0])
        g = {}
        for t in nets: g.setdefault(f(t[0]), []).append(t[0])
        s.port = {b for b, q in s.B.items() if q["type"] == "PMIOPort"}; s.node, s.at, s.gnd = {}, {}, []
        for q in g.values():
            assert len(q) > 1, f"{s.name}: loose terminal {q}"
            b = [x.rsplit(".", 1) for x in q]; p = sorted(n for n, _ in b if n in s.port)
            parts = [n for n, _ in b if s.B[n]["type"] == "SimscapeBlock" and s.B[n]["kind"] not in SILENT]
            ref = [n for n, _ in b if s.B[n]["kind"] == "Electrical Reference"]
            name = p[0] if p else ref[0] if ref else "__".join(dict.fromkeys(parts))             # a side with its own zero point: the node has the name of this ground
            if ref and not p: s.gnd.append(name)
            s.node[name] = q
            for x in q: s.at[x] = name
        s.parts, s.given = [], set()
        for n, b in s.B.items():
            if b["type"] != "SimscapeBlock" or b["kind"] in SILENT: continue
            assert b["kind"] in PART, f"{s.name}/{n}: no equation for {b['kind']}"; k, term, cmd, res, log, field = PART[b["kind"]]
            nd = [s.at[f"{n}.{t}"] for t in term]; ctl = None
            if cmd: ctl = next(x.rsplit(".", 1)[0] for x in s.node[s.at[f"{n}.{cmd}"]] if s.B[x.rsplit(".", 1)[0]]["type"] == "SubSystem")
            s.parts.append(dict(name=n, kind=k, nodes=nd, cmd=ctl, log=log, val=[scaled(s.expr(b["par"][x]["value"]), b["par"][x]["unit"]) for x in field], field=field))
            if k == "A" and all(x in s.port for x in nd): s.given.add(n)                             # the neighbour module sets this current
            if res:
                for x in s.node[s.at[f"{n}.{res}"]]:
                    if (m := x.rsplit(".", 1)[0]) != n: s.src.setdefault(m, {})[1] = n
        s.ports = sorted({n for n in s.node if n in s.port}); s.inner = sorted({x for p in s.parts for x in p["nodes"]} - set(s.ports) - set(s.gnd))
        for p in s.parts:                                                      # a current sensor between a voltage source and a port: its current also comes from outside
            if p["kind"] != "A": continue
            for a, b in (p["nodes"], p["nodes"][::-1]):
                other = [q for q in s.parts if q is not p and a in q["nodes"] and q["kind"] != "U"]
                if b in s.port and a in s.inner and len(other) == 1 and other[0]["kind"] == "V" and all(x in s.port for x in other[0]["nodes"] if x != a): s.given.add(p["name"])

    # ---- step time of every block
    def rates(s):
        for n, b in s.B.items():
            t = (b["ts"] or [0, 0]); t = t if isinstance(t, list) else [t, 0]; v = b["par"].get("SampleTime")
            if b["type"] in ("ZeroOrderHold", "UnitDelay", "DiscreteIntegrator") and v and v["number"]: b["T"] = lst(v["number"])[0]
            elif b["type"] == "Constant" or t[0] is None: b["T"] = None
            else: b["T"] = t[0]
            if b["T"] and b["T"] <= s.step * 1.001: b["T"] = 0

    def expr(s, v):
        """Field entry as MATLAB text, mask names from the struct p."""
        return re.sub(r"(?<![\w.])([A-Za-z_]\w*)", lambda m: ("p." + m[1]) if m[1] in s.names else m[1], v)

    def P(s, b, k): v = s.B[b]["par"][k]["value"]; return v if k in ("ExternalReset", "LimitOutput", "Operator", "Criteria", "Function", "PulseType") else s.expr(v)     # a choice from a list is no formula

    # ---- order of calculation: a block after all blocks whose value of this step it needs; the circuit is one block
    def sort(s):
        sig = [n for n, b in s.B.items() if b["type"] not in ("SimscapeBlock", "PMIOPort", "ToWorkspace", "Outport") and b["kind"] != "Solver Configuration"]
        inp = lambda n: [x for _, x in sorted(s.src.get(n, {}).items())]; pn = {p["name"] for p in s.parts}; need = {}
        for n in sig:
            q = inp(n)
            if s.B[n]["type"] in STATE: q = q[1:] if s.B[n]["type"] == "DiscreteIntegrator" else []
            need[n] = {"<circuit>" if x in pn else x for x in q}
        if s.parts: need["<circuit>"] = {p["cmd"] for p in s.parts if p["cmd"]}
        s.order, done, T = [], set(), None
        while need:
            free = sorted((n for n, q in need.items() if q <= done), key=lambda n: (n != "<circuit>" and s.B[n]["T"] != T, (s.B[n]["x"], s.B[n]["y"]) if n in s.B else (1e9, 0)))
            assert free, f"{s.name}: closed loop without delay {need}"
            n = free[0]; s.order.append(n); done.add(n); need.pop(n); T = s.B[n]["T"] if n in s.B else T
        s.inp = inp


# ---------------------------------------------------------------- MATLAB
def wide(m, n):
    """More than one column: a sine block with several frequencies, or a signal that a Mux has put together."""
    b = m.B.get(n); return bool(b) and ((b["type"] == "Sin" and len(lst(b["par"]["Frequency"]["number"])) > 1) or b.get("w", 1) > 1)
def first_order(b):
    """Low-pass a/(1 + (a - 1)/z): one number above, two below."""
    N, D = (lst(b["par"][k]["number"]) for k in ("Numerator", "Denominator")); return len(N) == 1 and len(D) == 2 and D[0] == 1 and abs(N[0] - 1 - D[1]) < 1e-12
def code(m, n):
    """(lines for this step, lines after all outputs of this step, lines before the loop)"""
    b, ty, k = m.B[n], m.B[n]["type"], m.B[n]["kind"]; P = lambda x: m.P(n, x); W = b.get("w", 1); y = f"o.{n}(n, :)" if W > 1 else f"o.{n}(n)";
    pn = {p["name"]: p["kind"] for p in m.parts}
    def sig(x): return f"o.{x}(n, :)" if wide(m, x) else f"o.{x}(n)" if x not in pn else f"o.{x}__{'V' if pn[x] == 'U' else 'I'}(n)"
    u = [f"o.{x}(n, {m.out[n, i]})" if x in m.B and m.B[x]["type"] == "Demux" else sig(x) for i, x in sorted(m.src.get(n, {}).items())]
    log = {"~=": "~=", ">=": ">="}
    if ty == "Inport": return [f"{y} = in.{n}(n{', :' if W > 1 else ''});"], [], ([f"o.{n} = zeros(steps, {W});"] if W > 1 else [])
    if W > 1 and ty != "Sin":                                                  # two columns: the same rule for each of them
        a, b_, c = columns(m, n, ty, k, P, u, y, W); return a, b_, [f"o.{n} = zeros(steps, {W});"] + c
    if ty == "MinMax": return [f"{y} = {P('Function')}({', '.join(u)});" if len(u) < 3 else f"{y} = {P('Function')}([{', '.join(u)}]);"], [], []
    if ty == "DiscretePulseGenerator": assert P("PulseType") == "Sample based" and P("PhaseDelay") == "0"; return [f"{y} = {P('Amplitude')}*(mod(round(t(n)/({P('SampleTime')})), {P('Period')}) < {P('PulseWidth')});"], [], []
    if ty == "Constant": return [f"{y} = double({P('Value')});"], [], []
    if ty == "Clock": return [f"{y} = t(n);"], [], []
    if ty == "Gain": return [f"{y} = ({P('Gain')})*{u[0]};"], [], []
    if ty == "Abs": return [f"{y} = abs({u[0]});"], [], []
    if ty == "Sqrt": return [f"{y} = sqrt({u[0]});"], [], []
    if ty == "Math" and P("Operator") == "mod": return [f"{y} = mod({u[0]}, {u[1]});"], [], []
    if ty == "Math" and P("Operator") == "pow": return [f"{y} = {u[0]}^{u[1]};"], [], []
    if ty == "Math": assert P("Operator") == "exp"; return [f"{y} = exp({u[0]});"], [], []
    if ty == "Sum" and len(u) == 1: assert P("Inputs") == "+"; return [f"{y} = sum({u[0]});"], [], []
    if ty == "Sum":
        q = P("Inputs").replace("|", ""); assert len(q) == len(u); return [f"{y} = " + "".join((c if i or c == "-" else "") + v for i, (c, v) in enumerate(zip(q, u))) + ";"], [], []
    if ty == "Product":
        q = P("Inputs"); q = "*" * int(q) if q.isdigit() else q; assert len(q) == len(u); return [f"{y} = " + "".join((c if i else ("" if c == "*" else "1/")) + v for i, (c, v) in enumerate(zip(q, u))) + ";"], [], []
    if ty == "Logic":
        op = P("Operator"); return [f"{y} = double(~{u[0]});" if op == "NOT" else f"{y} = double(" + {"AND": " && ", "OR": " || "}[op].join(u) + ");"], [], []
    if ty == "RelationalOperator": return [f"{y} = double({u[0]} {CMP[P('Operator')]} {u[1]});"], [], []
    if k == "Compare To Constant": return [f"{y} = double({u[0]} {CMP[b['par']['relop']['value']]} {P('const')});"], [], []
    if ty == "Switch": assert P("Criteria") == "u2 ~= 0"; return [f"if {u[1]} ~= 0, {y} = {u[0]}; else, {y} = {u[2]}; end"], [], []
    if ty == "Relay": return [f"if {u[0]} >= {P('OnSwitchValue')}, q.{n} = 1; elseif {u[0]} <= {P('OffSwitchValue')}, q.{n} = 0; end,  {y} = q.{n}*({P('OnOutputValue')}) + (1 - q.{n})*({P('OffOutputValue')});"], [], [f"q.{n} = 0;"]
    if ty == "Saturate": return [f"{y} = min(max({u[0]}, {P('LowerLimit')}), {P('UpperLimit')});"], [], []
    if ty == "Quantizer": return [f"{y} = {P('QuantizationInterval')}*round({u[0]}/{P('QuantizationInterval')});"], [], []
    if ty in ("ZeroOrderHold", "DataTypeConversion"): return [f"{y} = {u[0]};"], [], []
    if ty == "Sin" and wide(m, n): return [f"o.{n}(n, :) = {P('Amplitude')}*sin({P('Frequency')}*t(n) + {P('Phase')});"], [], [f"o.{n} = zeros(steps, numel({P('Frequency')}));"]
    if ty == "Sin": return [f"{y} = {P('Amplitude')}*sin({P('Frequency')}*t(n) + {P('Phase')})" + (f" + {P('Bias')}" if P("Bias") != "0" else "") + ";"], [], []
    if ty == "Step": return [f"if t(n) >= {P('Time')}, {y} = {P('After')}; else, {y} = {P('Before')}; end"], [], []
    if ty == "Lookup_n-D": T, V = P("BreakpointsForDimension1"), P("Table"); assert P("ExtrapMethod") == "Clip"; return [f"{y} = interp1({T}, {V}, min(max({u[0]}, {T}(1)), {T}(end)));"], [], []
    if ty == "UnitDelay": return [f"{y} = x.{n};"], [f"x.{n} = {u[0]};"], [f"x.{n} = {P('InitialCondition')};"]
    if ty == "Delay": return [f"{y} = x.{n}(end);"], [f"x.{n} = [{u[0]}, x.{n}(1:end-1)];"], [f"x.{n} = zeros(1, {P('DelayLength')}) + {P('InitialCondition')};"]
    if ty == "DiscreteFilter":
        N, D = P("Numerator"), P("Denominator")
        if first_order(b): return [f"{y} = ({N})*{u[0]} + (1 - ({N}))*x.{n};"], [f"x.{n} = {y};"], [f"x.{n} = ({N})*({P('InitialStates')});"]
        assert float(P("InitialStates")) == 0; pre = []
        if not N.startswith("p.") or "*" in N or "[" in D: pre = [f"c.{n} = {{{N}, {D}}};"]; N, D = f"c.{n}{{1}}", f"c.{n}{{2}}"
        return [f"{y} = ({N}(1)*{u[0]} + sum({N}(2:end).*x.{n}(1, :)) - sum({D}(2:end).*x.{n}(2, :)))/{D}(1);"], [f"x.{n} = [{u[0]}, x.{n}(1, 1:end-1); {y}, x.{n}(2, 1:end-1)];"], pre + [f"x.{n} = zeros(2, numel({N}) - 1);"]
    if k == "Repeating Sequence Stair": return [f"{y} = {P('OutValues')}(mod(round(t(n)/({P('tsamp')})), numel({P('OutValues')})) + 1);"], [], []
    if ty == "DiscreteFir":
        g = P("Coefficients"); return [f"x.{n} = [{u[0]}, x.{n}(1:end-1)];  {y} = sum(({g}).*x.{n});"], [], [f"x.{n} = zeros(1, numel({g}));"]
    if ty == "DiscreteIntegrator":
        r, i0, T = P("ExternalReset"), P("InitialCondition"), P("SampleTime"); ext = len(u) == 3; i0 = u[2] if ext else i0        # third input: start value from outside
        assert "Forward Euler" in b["par"]["IntegratorMethod"]["value"] ; K = "" if P("gainval") in ("1", "1.0") else f"({P('gainval')})*"
        c = {"level": f"{u[1]} ~= 0 || r.{n} ~= 0" if r == "level" else "", "either": f"n > 1 && {u[-1]} ~= r.{n}", "none": "false"}[r]
        lim = (lambda z: f"min(max({z}, {P('LowerSaturationLimit')}), {P('UpperSaturationLimit')})") if P("LimitOutput") == "on" else (lambda z: z)
        if ext: c = f"n == 1 || {c}"; i0 = lim(i0)                              # the limits also hold for a start value from outside
        out = [f"if {c}, {y} = {i0}; else, {y} = x.{n}; end"]
        return out, [f"x.{n} = {lim(f'{y} + ({T})*{K}{u[0]}')};" + (f"  r.{n} = {u[1]};" if r != "none" else "")], [f"x.{n} = {'0' if ext else i0};" + (f"  r.{n} = 0;" if r != "none" else "")]
    if ty == "TransferFcn":
        N, D = P("Numerator"), P("Denominator"); return [f"{y} = f.{n}.C*x.{n};"], [f"x.{n} = f.{n}.A*x.{n} + f.{n}.B*{u[0]};"], [f"f.{n} = exact_step({N}, {D}, h);  x.{n} = zeros(size(f.{n}.B));"]
    if ty == "SubSystem" and k in ("PS-Simulink Converter", "Simulink-PS Converter"): return [f"{y} = {u[0]};"], [], []
    raise SystemExit(f"{m.name}/{n}: no equation for {ty} {k}")


def columns(m, n, ty, k, P, u, y, W):
    """Blocks whose signal has several columns, one for each rectifier: (this step, after all outputs, before the loop)."""
    z = f"zeros(1, {W})"
    if ty == "Mux": return [f"{y} = [{', '.join(u)}];"], [], []
    if ty in ("Demux", "DataTypeConversion"): return [f"{y} = {u[0]};"], [], []
    if ty == "Gain": return [f"{y} = ({P('Gain')})*{u[0]};"], [], []
    if ty == "Constant": return [f"{y} = double({P('Value')});"], [], []
    if ty == "Sum": q = P("Inputs").replace("|", ""); return [f"{y} = " + "".join((c if i or c == "-" else "") + v for i, (c, v) in enumerate(zip(q, u))) + ";"], [], []
    if ty == "Math": assert P("Operator") == "mod"; return [f"{y} = mod({u[0]}, {u[1]});"], [], []
    if ty == "RelationalOperator": return [f"{y} = double({u[0]} {CMP[P('Operator')]} {u[1]});"], [], []
    if ty == "Product":
        q = P("Inputs"); q = "*" * int(q) if q.isdigit() else q; return [f"{y} = " + "".join((f".{c}" if i else "") + v for i, (c, v) in enumerate(zip(q, u))) + ";"], [], []
    if ty == "Logic": op = P("Operator"); return [f"{y} = double(~{u[0]});" if op == "NOT" else f"{y} = double(" + {"AND": " & ", "OR": " | "}[op].join(u) + ");"], [], []
    if k == "Compare To Constant": return [f"{y} = double({u[0]} {CMP[m.B[n]['par']['relop']['value']]} {P('const')});"], [], []
    if ty == "Relay": assert (P("OnOutputValue"), P("OffOutputValue")) == ("1", "0"); return [f"q.{n}({u[0]} >= {P('OnSwitchValue')}) = 1;  q.{n}({u[0]} <= {P('OffSwitchValue')}) = 0;  {y} = q.{n};"], [], [f"q.{n} = {z};"]
    if ty == "UnitDelay": return [f"{y} = x.{n};"], [f"x.{n} = {u[0]};"], [f"x.{n} = {z} + {P('InitialCondition')};"]
    if ty == "Delay": return [f"{y} = x.{n}(end, :);"], [f"x.{n} = [{u[0]}; x.{n}(1:end-1, :)];"], [f"x.{n} = zeros({P('DelayLength')}, {W}) + {P('InitialCondition')};"]
    if ty == "DiscreteIntegrator":
        assert P("ExternalReset") == "none" and P("LimitOutput") == "off" and P("gainval") in ("1", "1.0") and "Forward Euler" in m.B[n]["par"]["IntegratorMethod"]["value"]
        return [f"{y} = x.{n};"], [f"x.{n} = {y} + ({P('SampleTime')})*{u[0]};"], [f"x.{n} = {z} + {P('InitialCondition')};"]
    raise SystemExit(f"{m.name}/{n}: no equation with {W} columns for {ty} {k}")


def write(m, tag):
    I = [n for n in m.B if m.B[n]["type"] == "Inport"]; given = sorted(m.given); o = []; w = o.append
    w(f"function o = verify_{m.name}(in, p)")
    w(f"%VERIFY_{m.name.upper()}  All equations of the module {m.name}, step by step, without Simulink.")
    w(f"%   in.t  time of every step, s" + (f";  signals {', '.join(I)}" if I else "") + (f";  potentials of the ports {', '.join(m.ports)}, V" if m.ports else "") + (f";  currents {', '.join('i_' + g for g in given)} of the neighbour module, A" if given else ""))
    w(f"%   p     mask values: {', '.join(q['name'] for q in m.mask)}")
    w(f"%   o     one column for each block output, with the name of the block" + ("; v_, i_ voltage and current of every part; e_ potential of every inner node" if m.parts else ""))
    w(f"%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide {tag}. Comparison with the model: compare_equations.")
    w("t = in.t;  h = t(2) - t(1);  steps = numel(t);")
    main, late, init, rate = [], [], [], {}
    T = sorted({b["T"] for n, b in m.B.items() if n in m.order and b["T"]}); base = T[0] if T else None
    names = [x for x in m.order if x != "<circuit>"]
    if names: w("for b = {" + ", ".join(f"'{x}'" for x in names if m.B[x].get("w", 1) == 1) + "}, o.(b{1}) = zeros(steps, 1); end")
    slow = {}
    for n in names:
        a, b, c = code(m, n); init += c; t = m.B[n]["T"]
        if m.B[n]["type"] == "TransferFcn": t = 0
        main.append((n, t, a)); late += [(n, t, x) for x in b]
    hits = sorted({t for _, t, _ in main if t and t > 0})
    for i, t in enumerate(hits): w(f"hit_{i + 1} = is_step(t, {t!r});  % steps of the blocks with sample time {t * 1e6:.6g} us")
    for x in init: w(x)
    if m.parts:
        w("parts = {")
        for p in m.parts:
            g = "I" if p["name"] in m.given else p["kind"]; v = ", ".join(p["val"])
            if g in "XM": v = (v if g == "X" else f"{p['val'][0]}, {p['val'][1]}, {p['val'][2]}, {p['val'][3]}, {p['val'][4]}") + f", '{p['nodes'][2]}', '{p['nodes'][3]}'"
            w(f"    '{p['name']}', '{g}', '{p['nodes'][0]}', '{p['nodes'][1]}', {{{v}}}")
        w("    };"); w("N = circuit_start(parts, {" + ", ".join(f"'{x}'" for x in m.ports + m.gnd) + "}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));")
    w(""); w("for n = 1:steps")
    cur = "start"
    def block(items, hold):
        i = 0
        while i < len(items):
            t = items[i][1]; j = i
            while j < len(items) and items[j][1] == t: j += 1
            grp = items[i:j]; i = j
            if t and t > 0:
                w(f"    if hit_{hits.index(t) + 1}(n)")
                for g in grp:
                    for x in (g[2] if hold else [g[2]]): w("        " + x)
                if hold: w("    else"); [w(f"        o.{g[0]}(n, :) = o.{g[0]}(n-1, :);" if wide(m, g[0]) else f"        o.{g[0]}(n) = o.{g[0]}(n-1);") for g in grp]
                w("    end")
            else:
                for g in grp:
                    for x in (g[2] if hold else [g[2]]): w("    " + x)
    if m.parts:
        k = m.order.index("<circuit>"); before = {x for x in m.order[:k]}; block([x for x in main if x[0] in before], True)
        cmd = [("in.i_" + p["name"] + "(n)") if p["name"] in m.given else (f"o.{p['cmd']}(n)" if p["cmd"] else "0") for p in m.parts]
        w(f"    N = circuit_step(N, [{', '.join([f'in.{x}(n)' for x in m.ports] + ['0'] * len(m.gnd))}], [{', '.join(cmd)}]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;")
        for j, p in enumerate(m.parts):
            if p["kind"] == "U": w(f"    o.{p['name']}__V(n, 1) = N.v({j + 1});")
            if p["kind"] == "A": w(f"    o.{p['name']}__I(n, 1) = N.i({j + 1});")
        block([x for x in main if x[0] not in before], True)
    else: block(main, True)
    if late: w("    % states for the next step"); block(late, False)
    w("end")
    if m.parts:
        w("for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end")
        w("for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end")
    w("end")
    OUT.mkdir(exist_ok=True); (OUT / f"verify_{m.name}.m").write_text("\n".join(o) + "\n", encoding="utf-8", newline="\n")


def table(m):
    """Where compare_equations.m finds every input and every result in the logs of the model."""
    where = {}
    for p in m.parts:
        for nd, l in zip(p["nodes"], p["log"]): where.setdefault(nd, f"{p['name']}.{l}.v")
    c = []
    for p in m.parts:
        k = p["kind"]
        if k != "U": c.append([f"i_{p['name']}", f"{p['name']}.{CURRENT.get(k, 'i')}" if k != "M" else f"{p['name']}.M.i1"])
        if k in "RLKCDSQTX": c.append([f"v_{p['name']}", f"{p['name']}.{VOLT.get(k, 'v')}"])
        if k == "M": c += [[f"i2_{p['name']}", f"{p['name']}.M.i2"], [f"v_{p['name']}", f"{p['name']}.M.v1"], [f"v2_{p['name']}", f"{p['name']}.M.v2"]]
        if k == "X": c += [[f"i2_{p['name']}", f"{p['name']}.i2"], [f"v2_{p['name']}", f"{p['name']}.v2"]]
    return dict(module=m.name, path=m.path, inports=[n for n in m.B if m.B[n]["type"] == "Inport"], ports=[[x, where[x]] for x in m.ports], given=[[f"i_{g}", f"{g}.i1"] for g in sorted(m.given)],
                signals=[n for n in m.order if n != "<circuit>" and m.B[n]["type"] not in ("Inport", "Demux") and not (m.B[n]["type"] == "SubSystem" and m.B[n]["kind"].startswith("Simulink-PS"))], parts=c + [[f"e_{x}", where[x]] for x in m.inner],
                mask=[[q["name"], q["value"]] for q in m.mask], nodes=[[x, [f"{p['name']}.{l}.v" for p in m.parts for nd, l in zip(p["nodes"], p["log"]) if nd == x]] for x in m.ports + m.inner])


def step(tag):
    """Solver step of a fixed-step model, 0 for a variable step."""
    f = HERE / tag / "equations_solver.json"; q = json.loads(f.read_text(encoding="utf-8")) if f.exists() else {}
    v = json.loads((HERE / tag / "model_values.json").read_text(encoding="utf-8"))
    if "Dc" in v: return v["Dc"]["Ts"]
    if "Iso" in v: return v["Iso"]["Ts"][v["Iso"]["mode"] - 1]                                  # from topic 5 on the fastest step belongs to the stage that is used
    return v["SimCtrl"]["Ts_sim"] if q.get("SolverType") == "Fixed-step" else 0
def load(tag): h = step(tag); return [Module(r, h) for r in json.loads((HERE / tag / "equations_net.json").read_text(encoding="utf-8"))]


if __name__ == "__main__":
    for tag in sys.argv[1:]:
        M = load(tag)
        for m in M: write(m, tag)
        (HERE / tag / "equations_map.json").write_text(json.dumps([table(m) for m in M], ensure_ascii=False, indent=1), encoding="utf-8")
        for m in M: print(tag, m.name, len(m.order), "signal steps,", len(m.parts), "parts,", len(m.inner), "inner nodes", m.inner, "given", sorted(m.given))
