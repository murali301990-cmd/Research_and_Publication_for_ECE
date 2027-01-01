"""The mouse chapter of the workspace guides: picture of the MATLAB window, picture of the link to Simulink, tables to fill."""
from html import escape
from flow_T01 import Flow, BLUE, RED, GREY, GREEN, TEAL

EXAMPLE = {
    "T01": {"sub": "N2_Fuse_Surge_Inrush", "value": "AcIn.R_inr", "name": "R_inr", "type": "22", "prompt": "R_INR, inrush resistor", "unit": "Ω", "block": "R_INR", "kind": "Resistor", "par": "Resistance"},
    "T02": {"sub": "N2_Diode_Bridge", "value": "Fe.Rf", "name": "Rf", "type": "0.0167", "prompt": "Resistance", "unit": "Ω", "block": "D1 to D4", "kind": "Diode", "par": "On resistance"},
    "T03": {"sub": "N6_Current_Loop", "value": "Pfc.Kp_i", "name": "K_p", "type": "0.01801167", "prompt": "Proportional gain", "unit": "1/A", "block": "Kp_i", "kind": "Gain", "par": "Gain"},
    "T04": {"sub": "N1_Bus_Capacitor", "value": "Bus.C", "name": "C", "type": "0.00082", "prompt": "Capacitance", "unit": "F", "block": "C_BUS", "kind": "Capacitor", "par": "Capacitance"},
    "T05": {"sub": "N5_LLC_Resonant", "value": "Iso.R_on", "name": "R_on", "type": "0.15912", "prompt": "On-resistance at 100 C", "unit": "Ω", "block": "Q_H, Q_L", "kind": "MOSFET", "par": "Resistance"},
    "T06": {"sub": "N1_Buck_Stage", "value": "Dc.R_on", "name": "R_on", "type": "0.007595", "prompt": "On-resistance at 100 C", "unit": "Ω", "block": "Q1, Q2", "kind": "MOSFET", "par": "Resistance"},
}
HEAD, LINE, PALE = "#0b3a6b", "#b9c3cf", "#f4f6f9"


def nice(v):
    """5e+1 is easier to read as 50; the number stays the same."""
    if "e+" not in v: return v
    n = f"{float(v):.0f}" if abs(float(v)) < 1e6 else v.replace("e+", "e"); assert float(n) == float(v); return n


def cell(g, x, y, w, h, fill="#fff", line=LINE, sw=1): g.raw(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{fill}" stroke="{line}" stroke-width="{sw}"/>')
def num(g, x, y, n): g.raw(f'<circle cx="{x}" cy="{y}" r="13" fill="{RED}"/>'); g.text(x, y + 5, str(n), 14.5, color="#fff", bold=True)


def screen(s):
    """A simplified MATLAB window with four numbered places to click."""
    e = EXAMPLE[s.tag]; st, fd = e["value"].split("."); g = Flow(900, 470, "The MATLAB window: project, variables and workspace")
    g.raw(f'<rect x="4" y="4" width="892" height="462" rx="6" fill="#fff" stroke="{GREY}" stroke-width="1.8"/><path d="M4 34 V10 Q4 4 10 4 H890 Q896 4 896 10 V34 Z" fill="{HEAD}"/>')
    for x, t in ((40, "HOME"), (120, "PLOTS"), (200, "APPS"), (286, "PROJECT"), (384, "VARIABLE"), (478, "VIEW")): g.text(x, 24, t, 12.5, color="#fff", bold=t == "VARIABLE")
    # project panel
    cell(g, 14, 44, 262, 412); cell(g, 14, 44, 262, 30, "#e6edf6"); g.text(24, 64, "Project - PowerSupply", 14, "start", bold=True); num(g, 256, 59, 1)
    y = 100
    for d, t, b in ((0, "▸ 01_Datasheets_and_References", 0), (0, "▾ 02_Simulations_and_Calculations", 0), (1, "▸ Models", 0), (1, "▾ Specs_and_Calcs", 0), (2, f"{s.file}_fill_in.mat", 1), (2, f"{s.file}_workspace.mat", 0), (2, f"init_{s.file}.m", 0), (0, "▸ 05_Study_and_Important_Notes", 0), (0, "PowerSupply.prj", 0)):
        if b: cell(g, 18, y - 17, 254, 24, "#fdf3dc", "#b07600", 1.6)
        g.text(24 + 14 * d, y, t, 12.5, "start", bold=bool(b)); y += 28
    num(g, 145, y + 14, 2); g.text(145, y + 48, "Double-click the marked file", 12.5, color=RED, bold=True)
    # variables window
    cell(g, 286, 44, 374, 412); cell(g, 286, 44, 374, 30, HEAD); g.text(296, 64, "Variables", 14, "start", "#fff", True)
    cell(g, 286, 74, 90, 28, "#fff"); g.text(331, 93, st, 13, bold=True); g.text(388, 93, f"1×1 struct with {s.count[st]} fields", 12.5, "start", GREY)
    X = (286, 404, 510, 574); cell(g, 286, 102, 374, 26, "#e6edf6")
    for x, t in zip(X, ("Field", "Value", "Size", "Class")): g.text(x + 10, 120, t, 13, "start", bold=True)
    f = [q for q in s.fill if q["struct"] == st]; k = next(i for i, q in enumerate(f) if q["field"] == fd); a = max(0, min(k - 4, len(f) - 9))
    for i, q in enumerate(f[a:a + 9]):
        y = 128 + 28 * i; me = a + i == k; cell(g, 286, y, 374, 28, "#fff" if i % 2 else PALE, "#e3e8ee")
        v = "NaN" if q["size"] == "1x1" and not q["full"] else f'{q["size"].replace("x", "×")} double'
        if me: cell(g, X[1] + 2, y + 2, 102, 24, "#e5f4e8", GREEN, 2.4); v = e["type"]
        elif a + i < k and v == "NaN": v = nice(q["type"][0])
        for x, t, b in zip(X, (q["field"], v, q["size"].replace("x", "×"), "double"), (me, me, 0, 0)): g.text(x + 10, y + 19, t, 12.5, "start", bold=bool(b))
        if me: yy = y + 14
    g.text(473, 412, "Click the value, type the number, press Enter", 12.5, color=RED, bold=True); num(g, 644, yy, 4)
    # workspace panel
    cell(g, 670, 44, 216, 412); cell(g, 670, 44, 216, 30, "#e6edf6"); g.text(680, 64, "Workspace", 14, "start", bold=True)
    cell(g, 670, 74, 216, 26, "#fff"); g.text(680, 92, "Name", 13, "start", bold=True); g.text(770, 92, "Value", 13, "start", bold=True)
    for i, n in enumerate(sorted(s.count, key=str.lower)):
        y = 100 + 26 * i
        if n == st: cell(g, 672, y + 1, 212, 24, "#fdf3dc", "#b07600", 1.6)
        g.text(680, y + 18, n, 12.5, "start", bold=n == st); g.text(770, y + 18, "1×1 struct", 12.5, "start")
    num(g, 778, 392, 3); g.text(778, 426, f"Double-click {st}", 12.5, color=RED, bold=True)
    return g.svg()


def link(s, e):
    g = Flow(900, 206, "From the file to the block"); w = 200; x = [6, 238, 470, 696]; mine = f"my_workspace_{s.tag}.mat"; st, fd = e["value"].split(".")
    g.card(x[0], 30, w, 128, "YOUR FILE", [mine, "Loaded by a double-click", "or by PreLoadFcn"], "bat", 1); g.card(x[1], 30, w, 128, "WORKSPACE", [f"Struct|{st}", f"Field|{fd}", f"Value|{e['type']}"], "bus", 2)
    g.card(x[2], 30, 196, 128, "MASK", ["Field: " + e["prompt"], f"Text|{e['value']}", f"Name inside|{e['name']}"], "new", 3); g.card(x[3], 30, 198, 128, f"BLOCK {e['block']}", [e["kind"], f"{e['par']}|{e['name']}", f"Uses|{e['type']} {e['unit']}"], "hot", 4)
    for a, b, c, t in ((x[0] + w, x[1], GREEN, "load"), (x[1] + w, x[2], BLUE, "name"), (x[2] + 196, x[3], RED, "number")): g.line([(a, 94), (b - 1, 94)], c, 2.6); g.lab((a + b) / 2, 184, t, c)
    return g.svg()


def fill_table(s, st, rows):
    from build_workspace import unit
    if s.tag not in ("T01", "T02", "T03", "T04"): rows = [q for q in rows if not q["full"]]      # from topic 5 on only the lines to fill
    r = []; last = None; n = sum(not q["full"] for q in rows)
    for q in rows:
        name = f"{st}.{q['field']}"; u, t = s.mean[name]; k = s.made[name]
        if k != last: h = s.steps[k - 1]["head"]; r.append(f'<tr class="g"><td colspan="5">Step {k}: {h}</td></tr>'); last = k
        v = "already filled" if q["full"] else escape(nice(q["type"][0])) if len(q["type"]) == 1 else "".join(f"<span>{escape(nice(z))}</span>" + (" | " if i < len(q["type"]) - 1 else "") for i, z in enumerate(q["type"]))
        r.append(f'<tr><td>{"" if q["full"] else "☐"}</td><td><code>{q["field"]}</code></td><td>{v}</td><td>{unit(u)}</td><td>{escape(t[0].upper() + t[1:])}</td></tr>')
    many = any(len(q["type"]) > 1 for q in rows)
    return f'<table class="v f"><caption>Double-click <code>{st}</code> and fill {n} value{"s" if n != 1 else ""}{", | separates the cells" if many else ""}</caption><thead><tr><th>☐</th><th>Field</th><th>Type this</th><th>Unit</th><th>Meaning</th></tr></thead><tbody>{"".join(r)}</tbody></table>'
