"""Workspace guides: one PDF per topic that shows step by step how the MATLAB workspace of the topic is made.

  1. MATLAB:  steps_ = 'steps.json';  run_workspace_steps        (after: python -X utf8 workspace_steps.py steps.json)
  2. python -X utf8 build_workspace.py [T01 T02 T03] [--out folder]
Every number, field count and check comes from the run in MATLAB (Workspace/<topic>.json), the mask fields from the model (<topic>/model_masks.json).
"""
import json, math, re, subprocess, sys, tempfile
import pymupdf
from html import escape
from pathlib import Path
from check_overlap import check_text
from flow_T01 import Flow, TEAL, GREEN, GREY, RED, BLUE
from workspace_steps import steps, FILES, HERE
from workspace_notes import STEP, FIX
from workspace_mouse import screen, link, fill_table, nice, EXAMPLE
import workspace_shots as shots

EDGE = Path("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe")
NAME = {"T01": "AC Mains Input", "T02": "AC-DC Front-End", "T03": "PFC Stage", "T04": "High-Voltage DC Bus", "T05": "Isolated SMPS", "T06": "DC-DC Conversion"}
MODEL = {"T01": "T01_AC_Mains_Input", "T02": "T02_AC_DC_Front_End", "T03": "T03_PFC_Stage", "T04": "T04_High_Voltage_Bus", "T05": "T05_Isolated_SMPS", "T06": "T06_DC_DC_Conversion"}
PREV = {"T01": None, "T02": "T01", "T03": "T02", "T04": "T03", "T05": "T04", "T06": "T05"}
STEPS = {"T03": "pfc_steps", "T04": "bus_steps", "T05": "iso_steps", "T06": "dc_steps"}                # function that makes the values that depend on the solver step
ABOUT = {"Specs": "targets of the supply", "SimCtrl": "time steps and stop time", "Boost": "parts of the PFC", "DCDC": "targets of the LLC converter", "Ctrl": "gains of the control loops", "Grid": "mains voltage, plug, surge", "AcIn": "topic 1, modules [N1] to [N6]", "Down": "the load side", "Fe": "topic 2, modules [N1] to [N6]", "Pfc": "topic 3, modules [N1] to [N8]", "Bus": "topic 4, modules [N1] to [N6]", "Iso": "topic 5, modules [N0] to [N8]", "Up": "stand-in for topics 1 to 3", "Dc": "topic 6, modules [N1] to [N7]"}
U = {"ohm": "Ω", "-": "", "C": "°C", "percent": "%", "degrees": "°", "A^2 s": "A²s", "A^2": "A²", "ohm per winding": "Ω", "W per A": "W/A", "A/mm2": "A/mm²", "W/(V s)": "W/(V·s)", "1/(A s)": "1/(A·s)", "W s/V": "W·s/V", "m2": "m²", "W/(m2 K)": "W/(m²·K)", "m3": "m³", "m^2": "m²", "m^3": "m³", "s/V": "s/V", "1/(V s)": "1/(V·s)", "As": "A·s"}
AST = r"(?<![\w.])(?:Specs|SimCtrl|Boost|DCDC|Ctrl|Grid|AcIn|Down|Fe|Pfc|Bus|Iso|Up|Dc)\.\w+"
# what changes in the workspace when one value of the script is changed: field, new value, why, results (field, function of the workspace values)
def lower(g): return math.sqrt(117 / 141)                       # resonance with 141 nF instead of 117 nF
CHANGE = {
 "T01": ("AcIn.R_inr", 33, "a larger inrush resistor", [("AcIn.I_inr", lambda g: g("AcIn.V_pk_max") / (33 + g("AcIn.R_L") + g("AcIn.R_N")), "less charging current"), ("AcIn.tau_inr", lambda g: 33 * g("Boost.C"), "the bus charges slower"), ("AcIn.I2t_inr", lambda g: g("AcIn.E_inr") / 33, "easier for the fuse")]),
 "T02": ("Fe.Rds_25", 10e-3, "better MOSFETs in the active bridge", [("Fe.R_sr", lambda g: 10e-3 * g("Fe.k_hot"), "hot resistance"), ("Fe.P_sr", lambda g: 2 * 10e-3 * g("Fe.k_hot") * g("AcIn.I_rms")**2, "less heat in the channels"), ("Fe.P_ab", lambda g: 2 * 10e-3 * g("Fe.k_hot") * g("AcIn.I_rms")**2 + g("Fe.P_bd"), "less heat in total"), ("Fe.P_save", lambda g: g("Fe.P_br") - 2 * 10e-3 * g("Fe.k_hot") * g("AcIn.I_rms")**2 - g("Fe.P_bd"), "more is saved")]),
 "T03": ("Pfc.f_ci", 4000, "a faster current loop", [("Pfc.Kp_i", lambda g: g("Pfc.Kp_i") * 4 / 3, "higher gain"), ("Pfc.PM_i", lambda g: g("Pfc.PM_4k"), "still above 50°"), ("Pfc.GM_i", lambda g: g("Pfc.GM_4k"), "below the target of 10 dB: do not use it")]),
 "T04": ("Bus.R_pre", 100, "a smaller pre-charge resistor", [("Bus.tau_pre", lambda g: 100 * g("Bus.C_out"), "the rail charges faster"), ("Bus.t_10", lambda g: g("Bus.t_10") * 100 / 220, "charged earlier"), ("Bus.I_pre", lambda g: g("Specs.Vout_bus") / 100, "more current for the contact K_PRE"), ("Bus.E_fail", lambda g: g("Specs.Vout_bus")**2 / 100 * g("Bus.t_fail"), "R_PRE must survive this heat in a short circuit")]),
 "T06": ("Dc.L", 10e-6, "a smaller choke", [("Dc.dI_rc", lambda g: g("Dc.dI_rc") * 1.5, "more ripple current"), ("Dc.f_rhlo", lambda g: g("Dc.f_rhlo") * 1.5, "better: the right-half-plane zero moves up"), ("Dc.m_2", lambda g: g("Dc.m_2") * 1.5, "the current falls faster"), ("Dc.m_amin", lambda g: g("Dc.m_amin") * 1.5, "above the chosen slope of 2.0e6 A/s: near 44 V the pulses become uneven, do not use it")]),
 "T05": ("Iso.C_r", 3 * 47e-9, "a larger resonant capacitor", [("Iso.f_r", lambda g: lower(g) * g("Iso.f_r"), "the resonance moves down"), ("Iso.I_m", lambda g: g("Iso.I_m") / lower(g), "more magnetising current"), ("Iso.V_Cr", lambda g: g("Iso.V_Cr") * 117 / 141 / lower(g) * math.hypot(math.pi * g("Iso.I_o") / 8, g("Iso.I_m") / lower(g)) / g("Iso.I_ppk"), "less voltage at the capacitor"), ("Iso.f_lo", lambda g: lower(g) * g("Iso.f_lo"), "below the limit of 100 kHz: the converter cannot hold 48 V at a bus of 350 V, do not use it")]),
}
WROTE = {"Iso.C_r": ("3*39e-9", "3*47e-9"), "Dc.L": ("15e-6", "10e-6")}                     # how the value is written in the script
PARTS = {"CFD7": "IPP60R090CFD7", "SR": "IPP051N15N5", "UCC": "UCC24612-1", "ETD49": "ETD49", "ETD29": "ETD29", "N87": "N87", "TL": "TL431", "SFH": "SFH617A-3", "ISO": "ISO7721", "CSD": "CSD19532Q5B", "WE": "7443641500", "STPS": "STPS30M100S"}; SHEET = re.compile(r"\b(?:" + "|".join(PARTS) + r")\b(?=,|$)")
STEP_ONLY = {"Pfc.tri", "Pfc.tri_B", "Pfc.n_dead", "Pfc.n_trip"}
USED = {"Dc.K_dv": "used by <code>dc_steps</code> for <code>Dc.b_d</code>", "Dc.I_sat": "sets the trip <code>Dc.I_trip</code> in step 8", "Dc.I_rat": "to compare with the choke current", "Dc.t_dmin": "to compare with <code>Dc.t_dead</code>", "Dc.L_0": "to compare with the chosen choke", "Dc.m_amin": "to compare with <code>Dc.m_a</code>", "Dc.I_rc": "load current of the test", "Dc.V_ihi": "to compare with the trip of topic 5", "Iso.g": "calculates <code>Iso.A_L</code>", "Iso.B_sat": "to compare with the flux density of every stage", "Iso.CTR_min": "to see what is left of the transfer ratio at 1 mA", "Down.P_w": "load table of topics 1 to 3; their blocks are not in this model", "Iso.t_soff": "the voltage sensor in [N7] needs one solver step, about the same time", "Bus.eta": "used by the function <code>Z_b</code> of this step", "Bus.L_max": "to compare with <code>Bus.L_C</code>"}
LOOP = {"Iso." + x for x in ("K_i", "K_p", "K_d", "f_x", "PM", "GM", "dv", "t_dv")} | {"Dc." + x for x in "K_p K_i K_iv K_pv K_dv PM GM f_x PMv GMv f_xv g_i p_i g_v p_v dv t_dv dvv t_dvv K_pc K_ic PMi GMi f_xi K_pu K_iu PMu GMu f_xu PMu0 GMu0 f_xu0 K_pb K_ib PMb GMb f_xb PMb0 GMb0 f_xb0".split()}
LOOPS = {"T05": "iso_loop", "T06": "dc_loop"}; ONE = {"T05": ("Iso", 11, 13), "T06": ("Dc", 13, 13)}       # function of the control loops; struct of the topic and the steps with both functions
FROM = {                                                        # how a number is made, where the script says it in another way
 "Dc.k_R": "data sheet CSD19532Q5B, read from the curve", "Dc.R_th": "0.8 + 3<br><small>data sheet CSD19532Q5B, assumed</small>", "Dc.V_bbov": "register, V_out_ovp", "Dc.I_lim": "choice", "Dc.t_full": "choice, short for the test", "Down.k_fast": "given", "Down.V_oc": "assumed, until topic 7 replaces it",
 **{"Dc." + x: "from <code>dc_point</code>, the line above" for x in ("m_pt", "dA", "dB", "I_L", "dI", "u_pt")}, "Dc.V_cv": "third number of <code>Dc.V_bat</code>", "Dc.V_pklo": "first number of <code>Dc.V_bat</code>", "Dc.f_rhp": "R_pt / (2 · π · L_e), no zero in buck", "Dc.v_pk0": "table <code>Down.V_oc</code> at <code>Down.soc_0</code>",
}
CALLS = {f: set(re.findall(r"(?<![\w.])I\.(\w+)", (HERE.parents[1] / f"02_Simulations_and_Calculations/Specs_and_Calcs/{f}.m").read_text(encoding="utf-8"))) for f in ("iso_loop", "iso_steps")} | {f: set(re.findall(r"(?<![\w.])D\.(\w+)", (HERE.parents[1] / f"02_Simulations_and_Calculations/Specs_and_Calcs/{f}.m").read_text(encoding="utf-8"))) for f in ("dc_loop", "dc_steps")}      # the fields that the two functions of topic 5 use
RUN = json.loads((HERE / "Workspace/runs.json").read_text(encoding="utf-8"))


def lst(x): return x if isinstance(x, list) else [x]
def unit(u): return U.get(u, u)


def pretty(s):
    """A MATLAB formula with numbers, easy to read."""
    s = escape(s).replace("&#x27;", "'")
    s = re.sub(r"\bsqrt\((\d+)\)", r"√\1", s); s = re.sub(r"\bsqrt\(", "√(", s); s = re.sub(r"\blog\(", "ln(", s); s = re.sub(r"\bpi\b", "π", s); s = re.sub(r"(?<=\d)\*(?=\d)|\s*\.?\*\s*", " · ", s); s = re.sub(r"\.?\^2(?!\d)", "²", s); s = re.sub(r"\.?\^3(?!\d)", "³", s)
    s = re.sub(r"\s*\./\s*|(?<=\S)/(?=\S)", " / ", s); s = re.sub(r"(\d(?:\.\d+)?)e([+-]?)(\d+)", lambda m: f'{m[1]}·10<sup>{"−" if m[2] == "-" else ""}{m[3]}</sup>', s)
    return re.sub(r"(?<=[\s(])-(?=[\s\d])", "−", s)


def show(x): return x.replace("x", "×") if re.fullmatch(r"\d+x\d+ double", x) else x


class Guide:
    def __init__(s, tag):
        s.tag, s.file, s.model = tag, FILES[tag], MODEL[tag]
        j = json.loads((HERE / f"Workspace/{tag}.json").read_text(encoding="utf-8")); s.count = j["structs"]
        s.masks = json.loads((HERE / f"{tag}/model_masks.json").read_text(encoding="utf-8"))
        s.steps = steps(tag); L = iter(j["lines"]); s.made, s.now, s.old = {}, {}, {}
        if PREV[tag]:
            p = s.prev = Guide(PREV[tag]); s.old = dict(p.now); s.now = dict(p.now)
        for k, q in enumerate(s.steps, 1):
            q["no"] = k; q["rows"] = []
            q["head"], q["say"] = next(v for n, v in sorted(STEP.items(), key=lambda x: -len(x[0])) if (n in q["title"] if not re.match(r"T0\d \[", n) else n[:3] == tag and n[4:] in q["title"]))
            for l in q["lines"]:
                r = next(L); assert r["no"] == l["no"]; info = {x["name"]: x for x in l["set"]}
                for c in lst(r["changed"]):
                    q["rows"].append((c, info.get(c["name"]), len(l["set"]))); s.made[c["name"]] = k; s.now[c["name"]] = c["show"]
            q["fields"] = {n: len({f for f in s.now if f.startswith(n + ".")}) for n in dict.fromkeys(c["name"].split(".")[0] for c, *_ in q["rows"])}
        assert next(L, None) is None
        for n, v in s.count.items(): assert len({f for f in s.now if f.startswith(n + ".")}) == v, n
        s.fill = json.loads((HERE / f"Workspace/{tag}_fill.json").read_text(encoding="utf-8")); s.mean = {}
        for q in s.steps:
            for c, info, n in q["rows"]: s.mean[c["name"]] = s.text(c["name"], info, n)
        s.rhs = [(x["name"], x["rhs"]) for q in s.steps for l in q["lines"] for x in l["set"]]

    def text(s, name, info, n):
        """Unit and meaning: own text, or the comment of the script, or the prompt of the mask."""
        if name in FIX: return FIX[name]
        t, u = (info["text"], info["unit"]) if info else ("", "")
        if n > 1 or not t:
            for q in s.masks:
                if q["value"] == name:
                    p, mu = re.fullmatch(r"(.*) \(([^()]*(?:\([^()]*\))?[^()]*)\)", q["prompt"]).groups(); return mu.replace("*", " "), p
        assert t, f"{name} has no meaning"
        return u, re.sub(r"(?<=\d) us\b", " µs", t)

    def origin(s, c, info):
        rhs = info["rhs"] if info else ""
        if c["name"] in FROM: return FROM[c["name"]]
        if not info: return "see the line above" if c["name"] == "Bus.Z_max" else f"made by <code>{LOOPS[s.tag] if c['name'] in LOOP else STEPS[s.tag]}</code>"
        if not re.search(AST, rhs) and re.fullmatch(r"[-\d.eE+*/() \[\]pi]+", rhs):
            o = info["origin"].replace("register", "register,") if info["origin"].startswith("register") else re.sub(r"^(TDK|TI)\b", r"\1 data sheet", SHEET.sub(lambda m: "data sheet " + PARTS[m[0]], info["origin"]))
            o = escape(o) or "given"
            return o if re.fullmatch(r"[-\d.eE+ \[\]]+", rhs) else f"{pretty(rhs)}" + (f"<br><small>{o}</small>" if o != "given" else "")
        loose = set(re.findall(r"(?<![\w.])[A-Za-z_]\w*(?:\.\w+)?", re.sub(r"\d(?:\.\d+)?e[+-]?\d+", "0", c["sub"]))) - {"sqrt", "pi", "log", "log10", "exp", "asin", "round", "hypot", "abs", "asind", "sind", "cosd", "atand", "cos", "sin", "max", "mean", "linspace"}
        if loose or len(c["sub"]) > 74 or c["err"] is None: return "see the line above"
        assert c["err"] < 0.002, (c["name"], c["sub"], c["err"])
        same = re.fullmatch(AST, rhs)
        return f"from <code>{rhs}</code>" if same else pretty(c["sub"])

    def used(s, name, k, calc):
        o = []
        for q in s.masks:
            if re.search(rf"(?<![\w.]){re.escape(name)}(?!\w)", q["value"]):
                a = q["sub"].split("_")[0]; a = {"UP": {"T05": "Topic 1 to 3 block", "T06": "48 V bus block"}.get(s.tag, "Grid block"), "DOWN": "Load block" if s.tag not in ("T04", "T05", "T06") else "Topic 7 block" if "T07" in q["sub"] else "Bench load block" if "Bench" in q["sub"] else "Topic 5 block" if "T05" in q["sub"] else "48 V bus block" if "48V" in q["sub"] else "Topic 6 and 9 block"}.get(a, f"[{a}]"); p = re.sub(r" \([^()]*(?:\([^()]*\))?[^()]*\)$", "", q["prompt"])
                o.append(f"<b>{a}</b> {escape(p)}")
        if s.tag in ONE:                                         # one line for a field that several modules have
            if name == "Iso.mode": return "<b>All modules</b> picks the number of the chosen stage; used by <code>iso_steps</code> in step 13"
            if not o and s.tag == "T05": o = [f"<b>Topic 4 block</b> {escape(re.sub(r' [(][^()]*[)]$', '', x['prompt']))}" for x in s.prev.masks if x["sub"].startswith("N") and re.search(rf"(?<![\w.]){re.escape(name)}(?!\w)", x["value"])]
            d = {}
            for x in dict.fromkeys(o): a, p = re.fullmatch(r"<b>(.*?)</b> (.*)", x).groups(); d.setdefault(p, []).append(a)
            o = [f"<b>{' '.join(a)}</b> {p}" for p, a in d.items()]
        if name == "SimCtrl.T_stop": o.append("<b>Model settings</b> Stop time")
        if s.tag == "T03" and name in ("SimCtrl.N_sim", "Pfc.t_dead", "Pfc.t_trip"): return "used by <code>pfc_steps</code> in step 10"
        if s.tag == "T04" and name in ("Bus.t_trip", "Bus.tau_iso", "Bus.tau_a", "Bus.f_llc"): return "used by <code>bus_steps</code> in step 7"
        if s.tag in ONE and name.startswith(ONE[s.tag][0] + ".") and k < 13 and name not in LOOP:
            o += [f"used by <code>{f}</code> in step {n}" for f, n in ((LOOPS[s.tag], ONE[s.tag][1]), (STEPS[s.tag], ONE[s.tag][2])) if name.split(".")[1] in CALLS[f]]
        if s.made[name] > k: return f"set again in step {s.made[name]}"
        if o: return "<br>".join(dict.fromkeys(o))
        if name in USED: return USED[name]
        if s.tag == "T05" and name.startswith("Pfc.") and name in STEP_ONLY: return "only for the switched stages of topic 3"
        t = list(dict.fromkeys(a for a, r in s.rhs if a != name and re.search(rf"(?<![\w.]){re.escape(name)}(?!\w)", r)))
        return "calculates " + ", ".join(f"<code>{x}</code>" for x in t[:3]) + (" and more" if len(t) > 3 else "") if t else "result, to read" if calc else "not used in this topic"

    # ------------------------------------------------------------ pictures
    def way(s):
        g = Flow(900, 402, "How the values reach the blocks")
        n = sum(s.count.values()); f = next(x for x in s.masks if x["sub"].startswith("N2") and "." in x["value"] and not isinstance(x["number"], list) and x["number"] > 0 and x["value"] in s.made) if s.tag not in shots.SHOTS else next(x for x in s.masks if x["value"] == EXAMPLE[s.tag]["value"] and x["sub"] == EXAMPLE[s.tag]["sub"]); a = f["sub"].split("_")[0]
        g.card(8, 40, 262, 132, "SCRIPT, the master", [f"init_{s.file}.m", "Formulas and comments", "Change values only here"], "ask", 1)
        g.card(8, 228, 262, 132, "WORKSPACE FILE", [f"{s.file}_workspace.mat", "Only the finished values", "Double-click to load"], "bat", 2)
        g.card(338, 100, 232, 200, "WORKSPACE", [f"Structs|{len(s.count)}", f"Fields|{n}"] + [f"{x}|{s.count[x]} fields" for x in {"T01": ("AcIn", "Grid", "Specs"), "T02": ("Fe", "AcIn", "Grid"), "T03": ("Pfc", "Fe", "AcIn"), "T04": ("Bus", "Pfc", "AcIn"), "T05": ("Iso", "Bus", "Pfc"), "T06": ("Dc", "Iso", "Down")}[s.tag]] + ["and the others|"], "bus", 3, big=True)
        g.card(638, 40, 254, 132, "MASK OF A MODULE", [f"Module|[{a}]", f"Name|{f['name']}", f"Value|{f['value']}", f"MATLAB finds|{f['number']:.5g}"], "new", 4)
        g.card(638, 228, 254, 132, "BLOCK INSIDE", [f"Its field contains|{f['name']}", "It takes the number", "from the mask"], "hot", 5)
        g.line([(270, 106), (304, 106), (304, 165), (337, 165)], TEAL, 2.6); g.lab(300, 92, "Run", TEAL, "start"); g.line([(270, 294), (304, 294), (304, 240), (337, 240)], GREEN, 2.6); g.lab(280, 318, "Load", GREEN, "start")
        g.line([(140, 172), (140, 227)], GREY, 1.8, "6 4"); g.lab(150, 204, "save_workspaces", GREY, "start"); g.line([(570, 200), (604, 200), (604, 106), (637, 106)], BLUE, 2.6); g.lab(580, 224, "name", BLUE, "start"); g.line([(765, 172), (765, 227)], RED, 2.6); g.lab(775, 204, "number", RED, "start")
        return g.svg()

    # ------------------------------------------------------------ parts of the text
    def panel(s):
        r = "".join(f'<tr><td>▸ <code>{n}</code></td><td>1×1 struct</td><td class="n">{v}</td><td>{"stand-in for topics 1 to 5" if (s.tag, n) == ("T06", "Up") else ABOUT[n]}</td><td>{s.where(n)}</td></tr>' for n, v in sorted(s.count.items(), key=lambda q: q[0].lower()))
        return f'<table class="ws"><caption>Workspace</caption><thead><tr><th>Name</th><th>Value</th><th>Fields</th><th>Contains</th><th>Made in</th></tr></thead><tbody>{r}</tbody></table>'

    def where(s, n):
        k = sorted({q["no"] for q in s.steps if n in q["fields"]}); o = [f"step {', '.join(map(str, k)) if len(k) < 4 else f'{k[0]} to {k[-1]}'}"] if k else []
        if PREV[s.tag] and any(f.startswith(n + ".") for f in s.old): o.insert(0, f"file of topic {int(PREV[s.tag][1:])}")
        return ", ".join(o)

    def code(s, q):
        o = []
        for l in q["lines"]:
            for t in ([l["code"]] if len(l["code"]) <= 98 else [x + ";" for x in l["st"]]): o.append(f"<span>{escape(t)}</span>")
        return '<pre class="ln">' + "\n".join(o) + "</pre>"

    def step(s, q):
        rows = []; last = None; multi = len(q["fields"]) > 1
        for c, info, n in q["rows"]:
            a, b = c["name"].split("."); u, t = s.text(c["name"], info, n)
            if multi and a != last: rows.append(f'<tr class="g"><td colspan="6"><code>{a}</code></td></tr>'); last = a
            rows.append(f'<tr><td><code>{b}</code></td><td class="n{" w" if len(c["show"]) > 16 else ""}">{show(c["show"])}</td><td>{unit(u)}</td><td>{escape(t[0].upper() + t[1:])}</td><td>{s.origin(c, info)}</td><td>{s.used(c["name"], q["no"], not info or bool(re.search(AST, info["rhs"])) or not re.fullmatch(r"[-\d.eE+*/() \[\]pi]+", info["rhs"]))}</td></tr>')
        src = "startup_init.m" if q["file"] == "startup_init" else f"init_{s.file}.m"
        chk = " and ".join(f"<code>{n}</code> has <b>{v}</b> fields" for n, v in q["fields"].items())
        return (f'<div class="keep"><h3 class="st"><b class="no">{q["no"]}</b> {q["head"]}</h3><p>{q["say"]}</p><p class="do"><b>Type these lines</b> <small>({src}, from line {q["lines"][0]["no"]})</small></p>{s.code(q)}</div>'
                f'<p class="do"><b>The workspace shows</b> <small>(double-click {" or ".join(f"<code>{n}</code>" for n in q["fields"])})</small></p>'
                '<table class="v s"><thead><tr><th>Field</th><th>Value</th><th>Unit</th><th>Meaning</th><th>How the number is made</th><th>Where it goes</th></tr></thead><tbody>' + "".join(rows) + f'</tbody></table><div class="ck">☐ Check: {chk} now.</div>')

    def mask(s, sub):
        r = []; g = None
        for q in [q for q in s.masks if q["sub"] == sub]:
            p, u = re.fullmatch(r"(.*) \(([^()]*(?:\([^()]*\))?[^()]*)\)", q["prompt"]).groups(); u = unit(u.replace("*", " ")); x = q["number"]
            v = ("[" + " ".join(f"{z:.5g}" for z in x) + "]" if len(x) <= 6 else f"1×{len(x)} double") if isinstance(x, list) else f"{x:.5g}"
            f = re.findall(AST, q["value"]); k = [f"step {s.made[y]}" if y in s.made else f"topic {s.origin_topic(y)} file" for y in f]
            r.append(f'<tr><td>{escape(p)}</td><td><code>{q["name"]}</code></td><td><code>{escape(q["value"])}</code></td><td class="n">{v}</td><td>{u}</td><td>{", ".join(dict.fromkeys(k))}</td></tr>')
        return f'<table class="v m{" keep" if len(r) < 16 else ""}"><caption>Mask of <code>{sub}</code></caption><thead><tr><th>Field in the mask</th><th>Name</th><th>Type this</th><th>Number</th><th>Unit</th><th>Comes from</th></tr></thead><tbody>{"".join(r)}</tbody></table>'

    def origin_topic(s, y):
        """The last earlier topic that made this value."""
        g = s.prev
        while y not in g.made: g = g.prev
        return int(g.tag[1:])

    def get(s, f):
        x = s.now[f]; return float(x)

    def mouse(s):
        W = lambda x: f"<code>{x}</code>"; t = int(s.tag[1:]); e = EXAMPLE[s.tag]; st, fd = e["value"].split("."); f = f"{s.file}_fill_in.mat"; mine = f"my_workspace_{s.tag}.mat"
        todo = [q for q in s.fill if not q["full"]]; full = [f'<code>{q["struct"]}.{q["field"]}</code>' for q in s.fill if q["full"]]; order = list(dict.fromkeys(q["struct"] for q in s.fill))
        vec = next(q for q in todo if len(q["type"]) == 2)
        A, B, C, L = shots.pictures(s, W, mine) if s.tag in shots.SHOTS else [None] * 4
        o = [f'<h2 class="new">3. Fill the .mat file with the mouse</h2><p>In this chapter you type no commands. You open a file with empty values, fill the <b>Variables</b> window, save it as your own .mat file, and connect it to the Simulink model.{" The pictures are real pictures of MATLAB R2026b; a red frame shows where to click." if A else ""}</p>',
             f'<div class="box"><p><b>The fill-in file.</b> {W(f)} already contains all {len(s.count)} structs and all field names. The {len(todo)} values of this topic are empty: MATLAB shows {W("NaN")}. ' + ("The other values of this topic are results that no block reads, or results of the function <code>" + STEPS[s.tag] + "</code>; they are already filled. " if t > 4 else "") + (f"The values of the earlier topics are already filled. " if t > 1 else "") + (f"Already filled too, because they are too long to type: {', '.join(full)}." if full and t < 5 else "") + '</p></div>',
             *([f'<h3>Steps 1 to 4: open, load, save</h3>{A}{B}', f'<h3>Steps 5 and 6: fill the values</h3>{C}'] if A else [
             '<h3>A. Open the right project</h3><ol>'
             f'<li><b>Home</b> tab, <b>Open</b>. Go to the folder {W("PowerSupply")} and choose {W("PowerSupply.prj")}.</li><li>Look at the title of the <b>Project</b> panel. It must be <b>PowerSupply</b>. If it shows another name, for example {W("ECE_Power_SMPS")}, the wrong project is open.</li></ol>',
             f'<h3>B. Open the fill-in file</h3><ol><li>In the <b>Project</b> panel open {W("02_Simulations_and_Calculations")}, then {W("Specs_and_Calcs")}.</li><li>Double-click {W(f)}.</li><li>Show the <b>Workspace</b> panel: click its icon in the sidebar. If there is no icon, click the three dots <b>…</b> in the sidebar and choose <b>Workspace</b>. You see {len(s.count)} names.</li></ol>',
             f'<figure>{screen(s)}<figcaption><b>Figure 2.</b> Where to click. The layout of your window can be different, the names are the same.</figcaption></figure>',
             f'<h3>C. Fill one value</h3><ol><li>In the <b>Workspace</b> panel double-click {W(st)}. The <b>Variables</b> window opens with one line for each field.</li><li>Find the line {W(fd)}. Click {W("NaN")} in the column <b>Value</b>.</li><li>Type {W(e["type"])} and press <b>Enter</b>. The value is stored at once.</li></ol>'
             f'<p><b>A field with several numbers</b>, for example {W(vec["struct"] + "." + vec["field"])}: double-click its value. A small table opens in a new tab. Click the first cell, type {W(nice(vec["type"][0]))}, press <b>Tab</b>, type {W(nice(vec["type"][1]))}, press <b>Enter</b>. Go back with <b>Go Up</b> in the <b>Variable</b> tab.</p>']),
             '<div class="box ask"><p><b>Do not use New Variable here.</b> It makes a single number called <code>unnamed</code>, a table with a 0. The model looks for structs, and they are ready in the fill-in file. ' + "<code>3.3e-5</code> is the short form of 0.000033. Type it exactly as printed.</p></div>",
             f'<h3>{"D. Fill all values" if not A else "Fill all values"}</h3><p>The tables have the same order as the <b>Variables</b> window. ' + ('Fields that are not in a table are already filled; leave them as they are. ' if t > 1 else '') + f'The grey lines name the step in chapter 4 that explains the numbers. ' + (f"You do not need to do all in one day: save ({"step 4" if A else "part E"}) and go on later." if len(todo) > 100 else "Save (part E) when you stop, and go on later.") + '</p>',
             *(fill_table(s, n, [q for q in s.fill if q["struct"] == n]) for n in order if t < 5 or any(q["struct"] == n for q in todo)),
             *([f'<h3>Save it as a .mat file</h3><p>Do step 4 again: <b>Save Workspace</b>, the name {W(mine)}, <b>Save</b>. Then right-click the new file in the <b>Project</b> panel and choose <b>Add to Project</b>.</p>', f'<h3 style="break-before: page">Steps 7 to 9: link it to Simulink</h3><p>The link is the <b>name</b>. A field of the mask contains {W(e["value"])}, and Simulink looks for this name in the workspace.</p>{L}<ol><li>All other fields are linked in the same way. Chapter 6 lists every field of every module.</li><li>Let the model load your file by itself: <b>Modeling</b> tab, menu under <b>Model Settings</b>, <b>Model Properties</b>, <b>Callbacks</b>, <b>PreLoadFcn</b>. Type {W(f"load({chr(34)}{mine}{chr(34)})")} and press <b>OK</b>.</li><li>Save the model under your own name, close it and open it again.</li><li>Press <b>Run</b> and compare with chapter 10.</li></ol><div class="ck">☐ Check: no field shows <code>NaN</code>, no mask shows a red triangle, and the model runs.</div>'] if A else [
             f'<h3>E. Save it as a .mat file</h3><ol><li>Right-click an empty place in the <b>Workspace</b> panel and choose <b>Save Workspace</b>.</li><li>Go to the folder {W("Specs_and_Calcs")}, type {W(mine)} and press <b>Save</b>.</li><li>In the <b>Project</b> panel right-click the new file and choose <b>Add to Project</b>.</li></ol><p>Test: right-click in the <b>Workspace</b> panel, choose <b>Clear Workspace</b>, then double-click {W(mine)}. All {len(s.count)} names must come back.</p>',
             f'<h3>F. Link it to Simulink</h3><p>The link is the <b>name</b>. A field of the mask contains {W(e["value"])}, and Simulink looks for this name in the workspace.</p><figure>{link(s, e)}<figcaption><b>Figure 3.</b> One value on its way from your file to the block.</figcaption></figure><ol><li>Open {W(s.model)}.</li><li>Double-click the module {W(e["sub"])}. Its mask opens.</li><li>Find the field <b>{e["prompt"]}</b>. It must contain the text {W(e["value"])}, not a number.</li><li>If it is empty, type {W(e["value"])} and press <b>OK</b>. Chapter 6 lists every field of every module.</li><li>Let the model load your file by itself: <b>Modeling</b> tab, menu under <b>Model Settings</b>, <b>Model Properties</b>, <b>Callbacks</b>, <b>PreLoadFcn</b>. Type {W(f"load({chr(34)}{mine}{chr(34)})")} and press <b>OK</b>.</li><li>Save the model under your own name, close it and open it again.</li><li>Press <b>Run</b> and compare with chapter 10.</li></ol><div class="ck">☐ Check: no field shows <code>NaN</code>, no mask shows a red triangle, and the model runs.</div>'])]
        return "".join(o)

    def body(s):
        t = int(s.tag[1:]); f = f"{s.file}_workspace.mat"; prev = PREV[s.tag]; n = sum(s.count.values()); new = sum(len(q["rows"]) for q in s.steps); W = lambda x: f"<code>{x}</code>"
        subs = list(dict.fromkeys(q["sub"] for q in s.masks)); subs = [x for x in subs if x.startswith("UP")] + [x for x in subs if x.startswith("N")] + [x for x in subs if x.startswith("DOWN")]
        var, val, why, res = CHANGE[s.tag]; line = next(l["no"] for q in s.steps for l in q["lines"] if any(x["name"] == var for x in l["set"])); r = RUN[s.tag]
        up = {"T01": "", "T02": f"<p>The block {W('T01_AC_Mains_Input')} in this model is the finished topic 1. Its fields are in the workspace guide of topic 1.</p>", "T03": f"<p>The blocks {W('T01_AC_Mains_Input')} and {W('T02_AC_DC_Front_End')} in this model are the finished topics 1 and 2. Their fields are in the workspace guides of these topics.</p>", "T04": f"<p>The six modules are inside the block {W('T04_High_Voltage_Bus')}: click the small arrow in its corner (step 7 in chapter 3). The blocks {W('T01_AC_Mains_Input')}, {W('T02_AC_DC_Front_End')} and {W('T03_PFC_Stage')} are the finished topics 1 to 3. Their fields are in the workspace guides of these topics.</p>", "T05": f"<p>The nine modules are inside the block {W('T05_Isolated_SMPS')}: click the small arrow in its corner (step 7 in chapter 3). The block {W('T04_High_Voltage_Bus')} is the finished topic 4. Its fields are in the workspace guide of topic 4. A text such as {W('Iso.n(Iso.mode)')} means: from the six numbers of this field, take the one of the chosen stage.</p>", "T06": f"<p>The seven modules are inside the block {W('T06_DC_DC_Conversion')}: click the small arrow in its corner (step 7 in chapter 3). The blocks whose names start with {W('UP')} and {W('DOWN')} are the stand-ins around it. A text such as {W('Dc.i_L0(1)')} means: the first number of this field.</p>"}[s.tag]
        o = [f'<h1>Workspace, topic {t}: {NAME[s.tag]}</h1><p class="sub">Step by step: make all values in MATLAB and connect them to the model</p>',
             f'<div class="box"><p><b>What you get.</b> A workspace with {len(s.count)} structs and {n} values. The model {W(s.model)} reads all its numbers from there. You can load it, or fill it yourself with the mouse. In {len(s.steps)} steps you see how {"every value" if not prev else "every new value of this topic"} is made.</p><p>Every line in this guide was run in MATLAB R2026b. The result is the same as the script, value by value.</p></div>',
             '<h2>1. How it works</h2><p>A <b>struct</b> is a box with a name. It holds many values, the <b>fields</b>. ' + f'{W(var)} means: field {W(var.split(".")[1])} in the struct {W(var.split(".")[0])}.</p>' + f'<figure>{s.way()}<figcaption><b>Figure 1.</b> The way of a number from the script to a block. Type names into the masks, not numbers: then one change in the script reaches every block.</figcaption></figure>',
             f'<h3>The workspace at the end</h3>{s.panel()}',
             '<h2>2. The fast way: load everything</h2><p>Choose one of the two ways. Both give the same values.</p>'
             f'<table class="two"><thead><tr><th>A. Load the workspace file</th><th>B. Run the script</th></tr></thead><tbody><tr><td><ol><li>Open {W("PowerSupply.prj")}.</li><li>In the <b>Project</b> panel open {W("02_Simulations_and_Calculations")}, then {W("Specs_and_Calcs")}.</li><li>Double-click {W(f)}.</li><li>Look at the <b>Workspace</b> panel: {len(s.count)} names.</li></ol></td><td><ol><li>Open {W("PowerSupply.prj")}.</li><li>Open the file {W(f"init_{s.file}.m")} in the same folder.</li><li>Press the green <b>Run</b> button in the <b>Editor</b> tab.</li><li>Look at the <b>Workspace</b> panel: {len(s.count)} names.</li></ol></td></tr></tbody></table>'
             f'<div class="box ask"><p><b>Which one is the master?</b> The script. The workspace file is a copy of its values. After you change the script, type {W("save_workspaces")} to write the files again.</p></div>',
             s.mouse(),
             f'<h2>4. How every number is made</h2><p>This chapter shows the formula behind every number, step by step. You can type the lines, or only read them while you fill the file of chapter 3.</p><h3>If you want to type the lines</h3><ol><li><b>Home</b> tab, <b>New Script</b>.</li><li>Save it as {W(f"my_workspace_{s.tag}.m")}.</li>'
             + (f'<li>This topic needs the values of topic {t-1}. Write this as the first line:<pre class="ln"><span>load("{FILES[prev]}_workspace.mat");</span></pre></li>' if prev else "<li>Start with an empty workspace: right-click in the <b>Workspace</b> panel, <b>Clear Workspace</b>.</li>")
             + '<li>For each step: type the lines at the end of the file, press <b>Run</b>, compare with the table, and tick the check box.</li></ol>'
             f'<div class="box"><p><b>Copy instead of type.</b> Every line ends with a semicolon and has no comment. So the lines also work if the PDF viewer joins them into one long line. An indented line belongs to the line above it. The cleanest copy is the HTML version of this guide.</p></div>'
             f'<div class="box ask"><p><b>How to read the tables.</b> <b>Value</b> is what MATLAB shows; {W("4.7746e-04")} means 0.00047746. <b>How the number is made</b> shows the formula with its numbers, or where a given number comes from: <i>choice</i>, <i>assumed</i>, <i>standard</i>, or a symbol of the parameter register. <b>Where it goes</b> names the module and the field of its mask.</p></div>']
        o += [f'<section class="{"brk" if q["no"] == 1 else ""}">{s.step(q)}</section>' for q in s.steps]
        o += [f'<h2>5. Save your workspace</h2><ol><li>In the <b>Workspace</b> panel press <b>Ctrl+A</b> to select all names.</li><li>Right-click, <b>Save Selection</b>.</li><li>Type {W(f"my_workspace_{s.tag}.mat")} and save.</li></ol><p>Next time, double-click this file to load it. Use your own name, so that {W(f)} stays as it is.</p>',
              f'<h2>6. Connect the workspace to the model</h2><p>Open {W(s.model)}. Double-click a module and compare its fields. The column <b>Type this</b> is the text that must be in the field. The column <b>Number</b> is what MATLAB finds in the workspace.</p>{up}',
              *(s.mask(x) for x in subs),
              f'<h2>7. Load the values with the model</h2><ol><li>In the <b>Modeling</b> tab, open the menu under <b>Model Settings</b> and choose <b>Model Properties</b>.</li><li>Open the tab <b>Callbacks</b> and select <b>PreLoadFcn</b>.</li><li>Type one of these lines, press <b>OK</b> and save the model under your own name.</li></ol><table class="k"><tbody><tr><td><code>init_{s.file}</code></td><td>runs the script, always the newest values</td></tr><tr><td><code>load("{f}")</code></td><td>loads the workspace file</td></tr></tbody></table><p>Open the project first, so that MATLAB finds both files.</p>',
              f'<h2>8. Change a value</h2><p>Always change the script, not the workspace: a calculated field does not follow by itself. Example: {why}.</p><ol><li>Open {W(f"init_{s.file}.m")} and go to line {line}.</li><li>Change {W(var)} from {WROTE.get(var, (s.now[var], f"{val:g}"))[0]} to {WROTE.get(var, (0, f"{val:g}"))[1]}.</li><li>Press <b>Run</b>. These fields must change too:</li></ol><table class="v"><thead><tr><th>Field</th><th>Before</th><th>After</th><th>Meaning</th></tr></thead><tbody>' + "".join(f'<tr><td><code>{a}</code></td><td class="n">{s.get(a):.4g}</td><td class="n">{fn(s.get):.4g}</td><td>{w}</td></tr>' for a, fn, w in res) + '</tbody></table><p>Then put the old number back and run the script again.</p>',
              '<h2>9. Messages and what to do</h2>' + '<table class="v e"><thead><tr><th>What you see</th><th>Reason</th><th>What to do</th></tr></thead><tbody>' + "".join(f"<tr><td>{a}</td><td>{b}</td><td>{c}</td></tr>" for a, b, c in [
                  (W("Unable to resolve the name 'Specs.Vac_min'."), f"The struct {W('Specs')} is not in the workspace.", "Load the workspace file, or run the whole script. Do not run single lines."),
                  (W('Unrecognized field name "Vac_min".'), "The struct is there, but this field is missing.", "You skipped a line. Run the step of this field again."),
                  (W(f"Unrecognized function or variable 'init_{s.file}'."), "The project is not open, so MATLAB does not find the script.", f"Open {W('PowerSupply.prj')}."),
                  ("A red triangle beside a field of a mask", "The name in the field is not in the workspace.", "Load the values, close the mask, open it again."),
                  (W("Error evaluating parameter 'Ts_ctrl' in …"), f"{W('SimCtrl')} is missing. It often happens after {W('clear')}.", "Load the values again."),
                  ("The Project panel shows another project, for example <code>ECE_Power_SMPS</code>", "The wrong project is open.", f"Open {W('PowerSupply.prj')}. MATLAB closes the other one."), (W("NaN") + " in a field, or a run that stops with " + W("NaN"), "This value is still empty.", "Fill it with the table in chapter 3."), ("After pasting, only the first struct is there", "The lines were joined, and a % turned the rest into a comment.", "Use the lines of this guide. They have no comments.")]) + "</tbody></table>",
              f'<h2>10. Final check</h2><p{" class=keep" if s.tag in shots.SHOTS else ""}>Load only the workspace file, then run the model{r["how"]}. These values came from exactly this run:</p><table class="v"><thead><tr><th>Signal</th><th>You should see</th></tr></thead><tbody>' + "".join(f"<tr><td><code>{a}</code></td><td>{b}</td></tr>" for a, b in r["see"]) + "</tbody></table>",
              '<ul class="tick keep">' + "".join(f"<li>☐ {x}</li>" for x in [f"The Workspace panel shows {len(s.count)} structs with {n} fields.", "No mask shows a red triangle.", "The model runs without an error.", "The signals agree with the table above."]) + "</ul>",
              '<div class="box"><p><b>Next.</b> ' + {"T01": "Topic 2 starts with this workspace and adds the struct <code>Fe</code>.", "T02": "Topic 3 starts with this workspace and adds the struct <code>Pfc</code>.", "T03": "Topic 4 will start with this workspace.", "T04": "Topic 5 will start with this workspace.", "T05": "Topic 6 will start with this workspace.", "T06": "Topic 7 will start with this workspace."}[s.tag] + f' The theory behind the numbers is in the topic guide {W(s.model + "_RevA.pdf")}.</p></div>']
        return "".join(o)


CSS = """
pre.ln { white-space: normal; break-inside: avoid; font-size: 8.3pt; line-height: 1.42; } pre.ln span { display: block; white-space: pre-wrap; padding-left: 6mm; text-indent: -6mm; overflow-wrap: break-word; }
table.v { font-size: 8.4pt; line-height: 1.3; break-inside: auto; } table.v th, table.v td { padding: .6mm 1.5mm; } table.v code { font-size: 8.2pt; } table.s td:nth-child(3) { white-space: nowrap; } .n { text-align: right; white-space: nowrap; font-family: Consolas, monospace; font-size: 8.4pt; } table.v tr.g td { background: #f3f6fa; font-weight: 600; } table.v small { color: #5b6673; } sup { font-size: 70%; line-height: 0; }
table.v caption, table.ws caption { text-align: left; font-weight: 600; font-size: 9.8pt; color: #143f78; padding: 1mm 0; break-after: avoid; } table.m td:nth-child(2), table.m td:nth-child(3), table.m td:nth-child(6) { white-space: nowrap; }
table.f td:first-child { width: 8mm; text-align: center; } table.f tr.g td { text-align: left; break-after: avoid; } table.f tr.g { break-after: avoid; } table.f td:nth-child(4) { white-space: nowrap; } table.f td:nth-child(3) { font-family: Consolas, monospace; font-weight: 600; } table.ws { font-size: 9.2pt; } table.ws caption { background: #e6edf6; border: 1px solid #c9d3df; border-bottom: 0; padding: 1.2mm 2mm; } table.two { table-layout: fixed; } table.two ol { padding-left: 5mm; margin: 0; } table.e td:first-child { width: 58mm; } table.e td:nth-child(2) { width: 56mm; }
.keep, table.v.keep { break-inside: avoid; } .w { white-space: normal; } h3.st { margin-top: 7mm; border-top: 1px solid #c9d3df; padding-top: 3mm; } section.brk h3.st { margin-top: 4mm; } b.no { display: inline-block; min-width: 7mm; text-align: center; border-radius: 4mm; background: #1f5fae; color: #fff; padding: 0 1.5mm; margin-right: 1mm; } p.do { margin: 0 0 1mm; break-after: avoid; } p.do small { color: #5b6673; } .ck { background: #e5f4e8; border-left: 4px solid #267a3e; padding: 1.2mm 3mm; margin: 0 0 3mm; font-size: 9.6pt; break-inside: avoid; break-before: avoid; } ul.tick { list-style: none; padding: 0; }
"""


def publish(g, out):
    css = (HERE / "guide.css").read_text(encoding="utf-8"); old = "PowerSupply, topic 1: AC Mains Input, revision A"; assert old in css
    foot = f"PowerSupply, workspace of topic {int(g.tag[1:])}: {NAME[g.tag]}, revision A"; name = f"{g.model}_Workspace_RevA"
    html = f'<!DOCTYPE html>\n<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">\n<title>Workspace, topic {int(g.tag[1:])}: {NAME[g.tag]}</title><style>{css.replace(old, foot)}{CSS}{shots.CSS if g.tag in shots.SHOTS else ""}</style></head><body>{g.body()}</body></html>'
    bad = check_text(html); assert not bad, "text on a line or on text:\n" + "\n".join(map(str, bad))
    for d in ("HTML", "PDF"): (out / d).mkdir(parents=True, exist_ok=True)
    h = out / f"HTML/{name}.html"; h.write_text(html, encoding="utf-8", newline="\n"); pdf = out / f"PDF/{name}.pdf"
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        new = Path(tmp) / "x.pdf"
        subprocess.run([str(EDGE), "--headless=new", "--disable-gpu", f"--user-data-dir={tmp}/u", "--no-pdf-header-footer", f"--print-to-pdf={new}", h.as_uri()], check=True, timeout=90, capture_output=True)
        with pymupdf.open(new) as d: size = max(s["size"] for b in d[0].get_text("dict")["blocks"] for l in b.get("lines", []) for s in l["spans"]); pages = len(d)
        assert abs(size - 25) < 0.3, f"title {size:.1f} pt instead of 25 pt: something is wider than the page"
        pdf.write_bytes(new.read_bytes())
    print(pdf.name, pages, "pages,", len(g.steps), "steps,", sum(g.count.values()), "values, no overlap")


if __name__ == "__main__":
    a = sys.argv[1:]; out = HERE.parent
    if "--out" in a: k = a.index("--out"); out = Path(a[k + 1]); a = a[:k] + a[k + 2:]
    for t in a or list(NAME): publish(Guide(t), out)
