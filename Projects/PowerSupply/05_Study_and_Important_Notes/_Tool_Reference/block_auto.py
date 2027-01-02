"""Rows of the check tables, made from the wiring of the model (from topic 5 on).

  A = Auto("T05", units, modes)            units: unit of every signal;  modes: changed values of a run, {"G": {"Iso": {"mode": 6}}}
  A.rows(sub, run, k0, "a b,c d", fixed)   one row per word; b,c = a chain: c only passes the value of b on (sensor and converter, driver ...)
The rule in words comes from equation_stages.ROLE, the numbers from the trace of the run. block_kit compares every hand value with the model.
Every moment of a run has ten times, see trace_runs_T05.m: the moment itself, 1 step, dead time, 4, 20, 26 steps, one bus step, one controller step, one and two steps of the voltage loop earlier.
Signals with several columns (two phases, four or eight gates) are recorded as name:A, name:B ...; a row shows column A, A.columns() shows all of them side by side.
"""
import copy, math, re
import block_kit as bk, equation_kit as ek, equation_tex as et, step_kit as sk
from equation_stages import ROLE

N = 10
CUR = {"R": "i", "L": "i", "C": "i", "D": "i", "S": "i", "Q": "ids", "I": "i", "V": "i", "A": "I"}
PASS = {"DataTypeConversion", "SubSystem", "Outport"}
TXT = {"Sum": "Sum", "Gain": "Gain", "UnitDelay": "Unit Delay", "Delay": "Delay", "DiscreteFilter": "low-pass", "DiscreteIntegrator": "integral", "Saturate": "Saturation", "ZeroOrderHold": "sample"}


class Auto:
    def __init__(s, tag, units, modes, fixed):
        s.m = {m.name: m for m in ek.load(tag)}; s.unit, s.modes, s.fixed, s.done = units, modes, fixed, set()
    def val(s, run):
        v = copy.deepcopy(bk.M["val"])
        for g, d in s.modes.get(run, {}).items(): v[g].update(d)
        return v
    def load(s, run):
        """Inputs of a module have no record of their own: they get the record of the block that feeds them."""
        r = bk.run(run)
        if run in s.done: return r
        s.done.add(run)
        for m in s.m.values():
            for n, b in m.B.items():
                if b["type"] != "Inport": continue
                src = next(((q.name, q.src[n][1], q.out.get((n, 1), 1)) for q in s.m.values() if n in q.B and q.B[n]["type"] == "Outport"), None)
                for c in ("", ":A", ":B"):
                    if src and f"{src[0]}__{src[1]}{c}__{src[2]}" in r: r[f"{m.name}__{n}{c}__1"] = r[f"{src[0]}__{src[1]}{c}__{src[2]}"]
                if not src: r[f"{m.name}__{n}__1"] = [s.fixed[n]] * 100
        return r

    # ------------------------------------------------ text of numbers
    def rows(s, sub, run, k0, text, own={}, tol={}, cc="A"):
        m = s.m[sub]; r = s.load(run); V = s.val(run); parts = {p["name"]: p for p in m.parts}; out = []
        K = {name["name"]: et.eval_(name["value"], V) for name in m.mask}; U = {}
        for q in m.mask:
            z = re.search(r"\(([^()]*(?:\([^()]*\))?[^()]*)\)$", q["prompt"]); z = z[1] if z else ""; U[q["name"]] = {"ohm": "Ω", "Ohm": "Ω", "1/Ohm": "S", "-": "", "steps": "", "samples": "", "1/s": ""}.get(z, bk.UNIT.get(z, z))
        fast = s.fixed.get("fast") or V["Iso"]["Ts"][V["Iso"]["mode"] - 1]; z = s.fixed["steps"]
        prev = lambda n: {0: 1, round(z["bus"] * 1e9): 6, round(z["ctrl"] * 1e9): 7, round(z["slow"] * 1e9): 8}[round((m.B[n].get("T") or 0) * 1e9)]
        T = lambda n: m.B[n].get("T") or fast
        def raw(n, k=0): return r[next(x for x in (f"{sub}.{n}", f"{sub}__{n}__1", f"{sub}__{n}:A__1") if x in r)][k0 * N + k]
        def q(x, k=0, first=False):                                            # a signal or a measured value, in brackets when negative
            n, u = (x if isinstance(x, tuple) else (x, s.u(sub, x))); v = raw(n, k); t = f"[{v!r}~={sk.qty(n, k > 0)}|{u}]"; return t if v >= 0 or first else f"({t})"
        def num(e):                                                            # field entry: every mask name becomes its number with unit
            e = e.replace("double(", "(").strip()
            if re.fullmatch(r"[\d.e+-]+", e): return f"[{float(e)!r}]"
            t = re.sub(r"p\.(\w+)", lambda g: f"[{float(K[g[1]])!r}~={sk.sym(g[1])}|{U[g[1]]}]", re.sub(r"([*/])(?=\S)", lambda g: {"*": " · ", "/": " / "}[g[1]], e)); t = re.sub(r"(?<=[\])\d])\s*-\s*(?=[\[(\d])", " − ", t); t = re.sub(r"(?<=[\])\d])\s*\+\s*(?=[\[(\d])", " + ", t); t = re.sub(r"(?<![\w\].])(\d+(?:\.\d+)?)(?![\w|\]])", r"\1", t)
            return t
        def I(n): return [x for _, x in sorted(m.src.get(n, {}).items())]
        def col(a): return next((f":{c}" for c in (cc, "A") if f"{sub}__{a}:{c}__1" in r), "")
        def pick(e): e = e.strip(); q = e.strip("[]").split(); return q["ABCDEFGH".index(cc)] if e[0] == "[" and len(q) > 1 else e           # one value for each column
        def sign(n):
            """(formula, model value, unit) of one signal block."""
            b = m.B[n]; ty, kd = b["type"], b["kind"]; P = lambda x: m.P(n, x); u = I(n); un = s.u(sub, n); w = f"{sub}__{n}:A__1" in r; me = n + (f":{cc}" if w else "")
            f = lambda a, k=0, first=False: q((a + col(a) if col(a) else s.src(m, a, n), s.u(sub, a)), k, first)
            if ty == "Inport": return q((me, un), 0, True), me, un
            if ty == "Clock": return f"[{s.t(run, k0)!r}~t|s]", me, "s"
            if ty == "Lookup_n-D":
                X, Y = (list(K[P(z)[2:]]) for z in ("BreakpointsForDimension1", "Table")); x = raw(s.src(m, u[0], n)); i = max(1, min(len(X) - 1, sum(a <= x for a in X))); a, b_, c, d = X[i - 1], X[i], Y[i - 1], Y[i]
                return (f"[{c!r}|{un}] from the table, the same at every moment" + f" ⇒ [{c!r}]" if c == d else f"between ([{a!r}], [{c!r}|{un}]) and ([{b_!r}], [{d!r}|{un}]): [{c!r}|{un}] + ([{d!r}|{un}] − [{c!r}|{un}]) · ({f(u[0])} − [{a!r}]) / ([{b_!r}] − [{a!r}]) ⇒ [{c!r}] + ([{d!r}] − [{c!r}]) · ({f(u[0])} − [{a!r}]) / ([{b_!r}] − [{a!r}])"), me, un
            if ty == "Sin" and not bk.formula(num(P("Amplitude")), {})[1]: return "amplitude 0, no test signal ⇒ 0", me, un
            if ty in ("Mux", "Demux") and s.fixed.get("fast"):                       # several signals become columns, or the columns become single signals
                c = "ABCDEFGH".index(cc); L = [(x, ":" + y) for x in u for y in "ABCDEFGH"[:m.B[x].get("w", 1) if col(x) else 1]]; L = [(x, y if col(x) else "") for x, y in L]; z = L[c]
                y = q((z[0] + z[1] if z[1] else s.src(m, z[0], n), s.u(sub, z[0])), 0, True); return f"column {c + 1}: {y} ⇒ {y}", (me if ty == "Mux" else lambda v: v.r[f"{sub}__{n}__{c + 1}"][v.k0]), un
            if ty == "Constant": return num(pick(P("Value"))), me, un
            if ty == "Gain": g = num(pick(P("Gain"))); return (f"({g})" if " " in g and " · " not in g else g) + " · " + f(u[0]), me, un
            if ty == "Sum":
                c = P("Inputs").replace("|", ""); return "".join((("−" if c[i] == "-" else "") if i == 0 else " − " if c[i] == "-" else " + ") + f(x, 0, i == 0 and c[i] != "-") for i, x in enumerate(u)), me, un
            if ty == "Product":
                c = P("Inputs"); c = "*" * int(c) if c.isdigit() else c; a = " · ".join(f(x, 0, i == 0) for i, x in enumerate(u) if c[i] == "*"); d = [f(x) for i, x in enumerate(u) if c[i] == "/"]; return a + "".join(" / " + x for x in d), me, un
            if ty == "Logic":
                o = P("Operator"); return ("1 − " + f(u[0]) if o == "NOT" else " · ".join(map(f, u)) if o == "AND" else "max(" + ", ".join(map(f, u)) + ")"), me, "yes/no"
            if ty == "RelationalOperator": return f"{f(u[0])} {P('Operator')} {f(u[1])}", me, "yes/no"
            if kd == "Compare To Constant": c = num(P("const")); return f"{f(u[0])} {b['par']['relop']['value']} {c}", me, "yes/no"
            if ty == "Relay":
                x = raw(s.src(m, u[0], n) + col(u[0])); on, off = (bk.formula(num(P(z)), {})[1] for z in ("OnSwitchValue", "OffSwitchValue")); a, c = num(P("OnSwitchValue")), num(P("OffSwitchValue"))
                if (va := b["par"].get("OffOutputValue")) and va["value"] not in ("0", "1"): hi, lo = (num(P(z)) for z in ("OnOutputValue", "OffOutputValue")); return (f"{f(u[0])} ≥ {a}, so {hi} ⇒ {hi}" if x >= on else f"{f(u[0])} ≤ {c}, so {lo} ⇒ {lo}" if x <= off else f"{f(u[0])} is between {c} and {a}: no change ⇒ {raw(me, prev(n))!r}"), me, un
                return (f"{f(u[0])} ≥ {a} ⇒ 1" if x >= on else f"{f(u[0])} ≤ {c} ⇒ 0" if x <= off else f"{f(u[0])} is between {c} and {a}: no change ⇒ {raw(me, prev(n))!r}"), me, "yes/no"
            if ty == "Saturate": return f"min(max({f(u[0])}, {num(P('LowerLimit'))}), {num(P('UpperLimit'))})", me, un
            if ty == "Quantizer": g = num(P("QuantizationInterval")); return f"round({f(u[0])} / {g}) · {g}", me, un
            if ty in ("ZeroOrderHold", "DataTypeConversion", "Outport"): return f(u[0], 0, True), me, un
            if ty == "Mux": return "A: " + f(u[0], 0, True) + ", B: " + f(u[1], 0, True) + " ⇒ " + f"({raw(s.src(m, u[0], n))!r})", me, un
            if ty == "Demux": return "A: " + f(u[0], 0, True) + " ⇒ " + f"({raw(u[0] + ':A')!r})", n + "__1" if False else (lambda z: z.r[f"{sub}__{n}__1"][z.k0]), un
            if ty == "Abs": return f"|{f(u[0], 0, True)}| ⇒ {abs(raw(s.src(m, u[0], n)))!r}", me, un
            if ty == "MinMax": return f"{P('Function')}({', '.join(map(f, u))})", me, un
            if ty == "Switch": x = u[0] if raw(s.src(m, u[1], n)) else u[2]; return f"switch = {f(u[1])}, so the {'first' if x == u[0] else 'third'} input: {f(x)} ⇒ {f(x)}", me, un
            if ty == "Math" and P("Operator") == "mod": return f"{f(u[0], 0, True)} modulo {f(u[1])} ⇒ {f(u[0])} % {f(u[1])}", me, un
            if ty == "Math": e = raw(u[1]); return f"{f(u[0])}<sup>{e:.4g}</sup> ⇒ {f(u[0])} ** ({e!r})", me, un
            if ty == "Step" and P("After") == "0": return f"[{s.t(run, k0)!r}~t|s] &lt; {num(P('Time'))} ⇒ ([{s.t(run, k0)!r}] < {num(P('Time'))}) · 1", me, un
            if ty == "Step": a = num(P("After")); return f"[{s.t(run, k0)!r}~t|s] ≥ {num(P('Time'))} ⇒ ([{s.t(run, k0)!r}] >= {num(P('Time'))}) · {a}", me, un
            if ty == "DiscretePulseGenerator": Pd, W = (bk.formula(num(P(z).replace("round(", "(")), {})[1] for z in ("Period", "PulseWidth")); i = round(s.t(run, k0) / fast) % round(Pd); return f"step [{i}] of [{round(Pd)}], on for the first [{round(W)}] ⇒ ({i} < {round(W)}) · 1", me, un
            if ty == "UnitDelay": return f(u[0], prev(n), True), me, un
            if ty == "Delay": L = P("DelayLength"); k = {"p.n_dead": 2, "p.n_son": 3, "p.n_smin": 4, "p.n_trip": 5}.get(L, 1); return f"{int(K[L[2:]])} steps ago: {f(u[0], k, True)} ⇒ {f(u[0], k)}", me, un
            if ty == "DiscreteFilter":
                k = prev(n); d = lambda z: z(me) - z(me, k)
                if ek.first_order(b): a = num(P("Numerator")); return f"{a} · {s.diff(raw, s.src(m, u[0], n), 0, me, k, s.u(sub, u[0]))}", d, un
            if ty == "DiscreteIntegrator":
                k = prev(n); g = P("gainval"); y, y0 = raw(me), raw(me, k)
                if len(u) > 1 and raw(u[1]): return f"{u[1].replace('_', ' ')} = {f(u[1])}, so it stays at its start value {num(P('InitialCondition'))} ⇒ {num(P('InitialCondition'))}", me, un
                x = s.src(m, u[0], n); gt = "" if g in ("1", "1.0") else num(g) + " · "; inc = T(n) * bk.formula(num(g), {})[1] * raw(x if not w else u[0] + col(u[0]), k)
                hi = [bk.formula(num(P(z)), {})[1] for z in ("LowerSaturationLimit", "UpperSaturationLimit")] if P("LimitOutput") == "on" else [None, None]
                if y in hi or any(h is not None and abs(y - h) < 1e-12 for h in hi): i = 0 if hi[0] is not None and abs(y - hi[0]) < 1e-12 else 1; return f"at its {('lower', 'upper')[i]} limit: {num(P(('LowerSaturationLimit', 'UpperSaturationLimit')[i]))} ⇒ {hi[i]!r}", me, un
                return f"in one step it grows by [{T(n)!r}~T_s|s] · {gt}{q((x if not w else u[0] + col(u[0]), s.u(sub, u[0])), k)} ⇒ {inc!r}", (lambda z: z(me) - z(me, k)), un
            raise SystemExit(f"{sub}/{n}: no row for {ty}")
        def part(n):
            p = parts[n]; k = p["kind"]; c = [num(x) for x in p["val"][:3]] if k != "X" else [num(p["val"][0])]; g = lambda x, j=0, first=False: q((f"{n}.{x}", {"i": "A", "v": "V"}[x[0]] if x not in ("ids", "vds", "vc", "vT", "i_L") else {"ids": "A", "i_L": "A"}.get(x, "V")), j, first)
            x = lambda z, j=0: raw(f"{n}.{z}", j); v_ = lambda y: f"{n}.{y}"
            if k == "R": return f"{g('v', 0, True)} / {c[0]}", v_("i"), "A", "voltage / resistance"
            if k == "L": d = (x("i_L") - x("i_L", 1)) / fast; return f"{c[0]} · [{d!r}~=Δ{sk.qty(n + '.i')}/Δ<i>t</i>|A/s] + {c[1]} · {g('i_L')}", v_("v"), "V", "inductance · slope of the current + resistance · current"
            if k == "C": d = (x("vc") - x("vc", 1)) / fast; return f"{c[0]} · [{d!r}~=Δ{sk.qty(n + '.v')}/Δ<i>t</i>|V/s]", v_("i"), "A", "capacitance · slope of its inner voltage"
            if k == "S": return (f"{g('i', 0, True)} · {c[0]}", v_("v"), "V", "closed: current · resistance") if x("vT") > .5 else (f"{g('v', 0, True)} · {c[1]}", v_("i"), "A", "open: voltage · leakage")
            if k == "D": return (f"{c[0]} + {c[1]} · {g('i')}", v_("v"), "V", "conducts: forward voltage + resistance · current") if x("v") > K[p["val"][0][2:]] else (f"{g('v', 0, True)} · {c[2]}", v_("i"), "A", "blocks: voltage · leakage")
            if k == "Q":
                z = p["cmd"]; no = 1
                while not any(f"{sub}__{z}{x}__1" in r for x in ("", ":A")): no = m.out.get((z, 1), 1); z = next(iter(m.src[z].values()))
                on = r[f"{sub}__{z}:{n[-1]}__1" if f"{sub}__{z}:A__1" in r else f"{sub}__{z}__{no}"][k0 * N] > K["V_th"]; a = [num(z) for z in p["val"]]
                if on and -x("vds") > K[p["val"][3][2:]]: return f"−({g('ids')[1:-1].replace('[-', '[')} + {a[3]} / {a[4]}) / (1 / {a[0]} + 1 / {a[4]})", v_("vds"), "V", "gate 12 V, reverse current: channel and body diode share it"
                if on: return f"{a[0]} · {g('ids')}", v_("vds"), "V", "gate 12 V, the channel conducts: on-resistance · current"
                if -x("vds") > K[p["val"][3][2:]]: return f"−({a[3]} + {a[4]} · [{-x('ids')!r}~=(−{sk.qty(n + '.ids')})|A])", v_("vds"), "V", "gate 0 V, the body diode conducts: forward voltage + resistance · current"
                return f"2 · {a[1]} · {g('vds')}", v_("ids"), "A", "blocks: channel and body diode leak"
            if k == "X": return f"{c[0]} · {g('v2')}", v_("v1"), "V", "turns ratio · output voltage"
            if k in "IV": z = p["cmd"]; u = s.cmd(m, r, z); return q((u, {"I": "A", "V": "V"}[k]), 0, True), v_({"I": "i", "V": "v"}[k]), {"I": "A", "V": "V"}[k], "follows its command"
            if k == "U": return f"{q((n + '.p.v', 'V'), 0, True)} − {q((n + '.n.v', 'V'))}", v_("V"), "V", "voltage sensor: difference of two potentials"
            if k == "A":
                for side, nd in zip((1, -1), p["nodes"]):                          # current rule at the node that is inside the module
                    if nd not in m.inner: continue
                    t = []
                    for o in m.parts:
                        if o["name"] == n or o["kind"] == "U": continue
                        for j, z in enumerate(o["nodes"]):
                            if z == nd: t.append((-side * (1 if j % 2 == 0 else -1), (f"{o['name']}.{CUR[o['kind']]}" if o["kind"] != "X" else f"{o['name']}.i{1 + j // 2}")))
                    t.sort(key=lambda z: -z[0]); return "".join(("−" if a < 0 else "") * (i == 0) + (" − " if a < 0 else " + ") * (i > 0) + q((z, "A"), 0, i == 0 and a > 0) for i, (a, z) in enumerate(t)), v_("I"), "A", "current sensor: the current of the part in front of it"
                raise SystemExit(f"{sub}/{n}: give the row by hand")
        for g in text.split():
            L = g.split(","); key = ", ".join(L)
            if g in own: out.append((key, *own[g])); continue
            n = L[0]
            if n in parts: fo, mo, un, rule = part(n)
            else:
                fo, mo, un = sign(n); rule = ROLE[sub].get(n) or ROLE.get(n, ""); rule = rule or next((f"from [{x.name.split('_')[0]}]" if x.name[0] == "N" else "from the neighbour topic" for x in s.m.values() if m.B[n]["type"] == "Inport" and n in x.B and x.B[n]["type"] == "Outport"), ""); assert rule or len(L) > 1, (sub, n); ty = m.B[n]["type"]
                if ty == "DiscreteFilter": rule += ": in one step it moves by this share of the difference"
            for x in L[1:]:                                                     # the rest of the chain
                if x not in m.B:
                    assert re.match("to_|from_", x), (sub, x); rule += "; the value travels through a tag" * x.startswith("to_"); continue
                b = m.B[x]
                if b["type"] == "SimscapeBlock": p = parts[x]; mo = f"{x}.{'i' if p['kind'] == 'I' else 'v'}"; continue
                if b["type"] == "Gain": fo = (f"({fo})" if "max(" not in fo and (" + " in fo or " − " in fo) else fo) + " · " + num(m.P(x, "Gain")); un = s.u(sub, x); rule += "; then " + ROLE[sub].get(x, "")
                if b["type"] not in ("Outport",) and not (b["type"] == "SubSystem" and b["kind"].startswith("Simulink-PS")): mo = x + col(x)
            sp = tol.get(g); out.append((key, rule, fo, mo, un) + ((sp,) if sp else ()))
        return out

    def states(s, sub, moments, text, cap):
        """Several moments side by side. Every cell is calculated with the rule of the block and compared with the model. moments: (title, run, k0)"""
        rows = []; cells = {}; first = {}
        for n in text.split():
            c = []; w = ("",)
            for _, run, k0 in moments:
                if f"{sub}__{n}:A__1" in s.load(run): w = (":A", ":B")
            for x in w[:1]:
                for _, run, k0 in moments:
                    (_, _, fo, mo, un, *_), = s.rows(sub, run, k0, n); v = bk.formula(fo, {})[1]; z = bk.See(sub, run, k0 * N); q = z(mo) if isinstance(mo, str) else mo(z)
                    assert abs(v - q) <= 5e-3 * abs(q) + 1e-9, f"{sub} {n}: by hand {v}, model {q}"; c.append(f"<td>{bk.Q(z(n), un)}</td>"); cells.setdefault(n, []).append(bk.Q(z(n), un)); first.setdefault(n, (fo, {}, v, q, un, mo))
            bk.SEEN.setdefault(sub, set()).add(n); rows.append(f"<tr><td><b>{bk.names([n])}</b></td><td>{ROLE[sub].get(n, '')}</td>{''.join(c)}</tr>")
        return sk.logic(sub, [(n, ROLE[sub].get(n, "")) for n in cells], cells, first.get) + bk.NEED + f'<table class="ck st"><caption>{cap}</caption><thead><tr><th>Block</th><th>What the block does</th>' + "".join(f"<th>{m[0]}</th>" for m in moments) + "</tr></thead><tbody>" + "".join(rows) + "</tbody></table>"

    def columns(s, sub, run, k0, text, heads, cap):
        """All columns of wide signals side by side at one moment: two phases, or one column for every gate. A word a:C starts at column C."""
        rows = []; cells = {}; one = {}
        for w in text.split():
            n, _, first = w.partition(":"); c = []; z = bk.See(sub, run, k0 * N)
            for i in range(len(heads)):
                (_, _, fo, mo, un, *_), = s.rows(sub, run, k0, n, cc="ABCDEFGH"["ABCDEFGH".index(first or "A") + i]); v = bk.formula(fo, {})[1]; q = z(mo) if isinstance(mo, str) else mo(z)
                assert abs(v - q) <= 5e-3 * abs(q) + 1e-9, f"{sub} {n}, column {i + 1}: by hand {v}, model {q}"; c.append(f"<td>{bk.Q(q, un)}</td>"); cells.setdefault(n, []).append(bk.Q(q, un)); one.setdefault(n, (fo, {}, v, q, un, mo))
            bk.SEEN.setdefault(sub, set()).add(n); rows.append(f"<tr><td><b>{bk.names([n])}</b></td><td>{ROLE[sub].get(n, '')}</td>{''.join(c)}</tr>")
        return sk.logic(sub, [(n, ROLE[sub].get(n, "")) for n in cells], cells, one.get, "columns") + bk.NEED + f'<table class="ck st n{len(heads)}"><caption>{cap}</caption><thead><tr><th>Block</th><th>What the block does</th>' + "".join(f"<th>{h}</th>" for h in heads) + "</tr></thead><tbody>" + "".join(rows) + "</tbody></table>"

    def u(s, sub, n):
        m = s.m[sub]; b = m.B.get(n)
        if n in s.unit.get(sub, {}): return s.unit[sub][n]
        if b and (b["type"] in ("Logic", "RelationalOperator") or b["kind"] == "Compare To Constant"): return "yes/no"
        if b and b["type"] in ("DataTypeConversion", "Relay"): return "yes/no"
        if n in s.unit: return s.unit[n]
        if b and b["type"] in ("UnitDelay", "Delay", "ZeroOrderHold", "Saturate", "Mux", "Demux", "Outport", "MinMax", "Abs", "DiscreteFilter", "Quantizer", "Switch"): return s.u(sub, next(x for _, x in sorted(m.src[n].items())))
        if b and b["type"] == "SimscapeBlock": return {"A": "A", "U": "V"}[next(p for p in m.parts if p["name"] == n)["kind"]]
        if b and b["type"] == "SubSystem": return s.u(sub, next(iter(m.src[n].values())))
        raise SystemExit(f"{sub}/{n}: give the unit")
    def src(s, m, a, to):
        """Name of the record: a sensor is recorded as a part, a converter as a signal."""
        b = m.B.get(a)
        if b and b["type"] == "SimscapeBlock": return a + (".V" if next(p for p in m.parts if p["name"] == a)["kind"] == "U" else ".I")
        if b and b["type"] == "SubSystem" and b["kind"].startswith("Simulink-PS"): return s.src(m, next(iter(m.src[a].values())), to)
        return a
    def cmd(s, m, r, a):
        while f"{m.name}__{a}__1" not in r: a = next(iter(m.src[a].values()))
        return a
    def diff(s, raw, a, k, b, j, u): d = raw(a, k) - raw(b, j); w = f"({sk.qty(a, k > 0)} − {sk.qty(b, True)})"; return f"[{d!r}~={w}|{u}]" if d >= 0 else f"([{d!r}~={w}|{u}])"
    def t(s, run, k0):
        import json
        if (run, "t") not in bk.M: bk.M[run, "t"] = json.loads((bk.HERE / bk.M["tag"] / f"trace_{run}.json").read_text(encoding="utf-8"))["t"]
        return bk.M[run, "t"][k0 * N]
