"""Pictures of chapter 1: chapter map, circuit with numbered points, current paths, waveforms of the tested model."""
import csv, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from draw import Pic, INK, plot                                                     # noqa: E402
from symbols import path, wire, res, cap, diode, node, sense, hop, ground            # noqa: E402
from drawings_S1_1 import arrow, pill, bigger                                        # noqa: E402

OUT = HERE / "figures/HBPS_S1_Ch01_Mains_and_Bridge"
WAVES = HERE.parents[2] / "02_Simulations_and_Calculations/MATLAB_Simulink/HBPS_S1_PFC_Chapters/Ch01_Mains_and_Bridge/waves"
VAC, IAC, VRE, VD1, POS, NEG, OFF = "#8a5a2b", "#0067b1", "#d97706", "#7c3aed", "#cf4a00", "#00805d", "#b4bdc8"
XS, X1, X2, XC, XR, T, B, L, N = 56, 180, 262, 326, 390, 50, 226, 104, 172


def circuit(live=None, points=False, title="Mains, bridge and resistor"):
    g = Pic(470, 278, title)
    on = {"pos": {"D1", "D4"}, "neg": {"D2", "D3"}}.get(live, set() if live else {"D1", "D2", "D3", "D4"})
    c = {"pos": POS, "neg": NEG}.get(live)
    if c:
        p = [(XS, 120), (XS, L), (X1, L), (X1, T), (XR, T), (XR, B), (X2, B), (X2, N), (XS, N), (XS, 156)] if live == "pos" else \
            [(XS, 156), (XS, N), (X2, N), (X2, T), (XR, T), (XR, B), (X1, B), (X1, L), (XS, L), (XS, 120)]
        path(g, "M" + " L".join(f"{x} {y}" for x, y in p), c, 7)
        for x, y, d in ([(116, L, "r"), (300, T, "r"), (XR, 74, "d"), (300, B, "l"), (116, N, "l")] if live == "pos" else [(116, N, "r"), (300, T, "r"), (XR, 74, "d"), (220, B, "l"), (116, L, "l")]):
            arrow(g, x, y, d, c, 9)
    g.raw(f'<circle cx="{XS}" cy="138" r="18" fill="#fff" stroke="{INK}" stroke-width="1.8"/>'); path(g, f"M{XS-9} 138 q4.5 -9 9 0 t9 0", INK, 1.6)
    wire(g, (XS, 120), (XS, L), (X1, L)); wire(g, (XS, 156), (XS, N), (X2, N))
    for x, y0, y1 in ((X1, 92, 184), (X2, 92, 184)): wire(g, (x, y0), (x, y1))
    for n, x, y in (("D1", X1, 92), ("D2", X2, 92), ("D3", X1, 220), ("D4", X2, 220)):
        k = INK if n in on else OFF
        diode(g, x, y, True, 36, k); g.text(x + 15, y - 12, n, 13.5, "start", k, True)
    for x in (X1, X2): wire(g, (x, 56), (x, T)); wire(g, (x, 220), (x, B))
    wire(g, (X1, T), (XR, T)); wire(g, (X1, B), (XR, B)); hop(g, X1, N)
    cap(g, XC, T, B); g.text(XC - 17, 142, "C_in", 12.5, "end"); res(g, XR, T + 38, 100, True); wire(g, (XR, T), (XR, T + 38)); wire(g, (XR, B - 38), (XR, B)); g.text(XR + 13, 143, "R_PFC", 13, "start")
    for p in ((X1, L), (X2, N), (X2, T), (XC, T), (X2, B), (XC, B)): node(g, *p)
    ground(g, X2 + 32, B, "GND_P", "#3f4a57")
    pill(g, 84, L - 9, "AC_L", VAC, 11.5); pill(g, 84, N + 20, "AC_N", "#2f6fc4", 11.5); pill(g, XR - 8, T - 12, "RECT", VRE, 11.5)
    if points:
        for n, x, y in ((1, 20, 138), (2, 146, L), (3, XR + 52, 112), (4, X1 - 24, 74)): sense(g, x, y, n)
    return bigger(g, 1.05)


def chapter_map():
    g = Pic(900, 250, "The areas of the main model and the chapters that build them")
    box = [(10, 40, 200, "1  Mains and", "EMI filter", "Chapters 1 and 2", 1), (230, 40, 200, "2  Bridge", "rectifier", "Chapter 1", 1), (450, 40, 200, "3  Boost", "converter", "Chapters 3 and 4", 0), (670, 40, 220, "4  400 V bus", "and load", "Chapter 5", 0),
           (450, 160, 200, "5  Digital", "control", "Chapter 7", 0), (670, 160, 220, "6  Hardware", "trips", "Chapter 8", 0), (10, 160, 420, "7  Signals and mask: the finished main model", "", "Chapters 6 and 9", 0)]
    fill = ["#e4effc", "#fdf0d6", "#fde6e0", "#e3f5e7", "#ece6fb", "#fbe0e0", "#eceff3"]; line = ["#1f5fae", "#b07600", "#b3261e", "#267a3e", "#6b3fa0", "#8f1d16", "#5b6673"]
    for (x, y, w, a, b, c, hot), f, l in zip(box, fill, line):
        g.raw(f'<rect x="{x}" y="{y}" width="{w}" height="78" rx="8" fill="{f}" stroke="{l}" stroke-width="{4 if hot else 1.6}"/>')
        g.text(x + w / 2, y + 24, a + (" " + b if b else ""), 15, bold=True); g.text(x + w / 2, y + 54, c, 14.5, color=l, bold=True)
    for x in (210, 430, 650): g.line([(x, 79), (x + 19, 79)], INK, 2)
    for x in (550, 780): g.line([(x, 159), (x, 120)], INK, 2)
    g.text(220, 22, "you build these two areas now", 15, color="#b3261e", bold=True)
    return g.svg()


def data(n):
    rows = list(csv.DictReader(open(WAVES / f"{n}.csv", encoding="utf-8")))
    return {k: [float(r[k]) for r in rows] for k in rows[0]}


def waves(n, v, vt, i, it, title, notes=(), shades=((0, 10, "#fdf1ea"), (10, 20, "#e9f7f2")), marks=((5, "D1 and D4"), (15, "D2 and D3")), d1=True):
    d = data(n); t = d["t_ms"]; q = []
    def panel(key, label, unit, lo, hi, ticks, color, name):
        q.append(dict(label=label, unit=unit, lo=lo, hi=hi, ticks=ticks, series=[(t, d[key], color, name)], notes=[x[1:] + (color,) for x in notes if x[0] == key]))
    panel("v_ac", "v_ac", "V", -v, v, (-vt, 0, vt), VAC, "1  mains voltage"); panel("i_ac", "i_ac", "A", -i, i, (-it, 0, it), IAC, "2  mains current")
    panel("v_rect", "v_rect", "V", -0.12 * v, v, (0, vt), VRE, "3  voltage behind the bridge")
    if d1: panel("v_D1", "v_D1", "V", -v, 0.35 * v, (-vt, 0), VD1, "4  voltage across D1")
    return plot(title, q, 0, 20, "Time in ms (one mains cycle)", (0, 5, 10, 15, 20), ph=84, shades=shades, marks=marks)


pics = {
    "map": chapter_map(), "circuit": circuit(points=True), "path_pos": circuit("pos", title="Positive half wave"), "path_neg": circuit("neg", title="Negative half wave"), "path_off": circuit("off", title="No diode conducts"),
    "w5": waves("w5", 160, 100, 24, 18, "One mains cycle at 85 V", [("v_ac", 5, 120.2, "120.2 V", 12, 2, "start"), ("i_ac", 5, 18.2, "18.20 A", 12, 2, "start"), ("v_rect", 5, 118.28, "118.3 V", 12, 0, "start"), ("v_D1", 5, 0.96, "0.96 V", 12, -8, "start"), ("v_D1", 15, -119.24, "−119.2 V", 14, 4, "start")]),
    "w6": waves("w6", 430, 300, 8.6, 6, "One mains cycle at 230 V", [("v_ac", 5, 325.27, "325.3 V", 12, 2, "start"), ("i_ac", 5, 6.45, "6.45 A", 12, 2, "start"), ("v_rect", 5, 323.73, "323.7 V", 12, 0, "start"), ("v_D1", 15, -324.5, "−324.5 V", 14, 4, "start")]),
    "w7": waves("w7", 160, 100, 24, 18, "One mains cycle without D4", [("i_ac", 5, 0, "no current", 0, -9, "middle"), ("i_ac", 15, -18.2, "−18.2 A", 12, 3, "start"), ("v_rect", 5, 0, "one half wave is missing", 0, -9, "middle")], ((0, 10, "#fbd9d5"), (10, 20, "#e9f7f2")), ((5, "D4 missing"), (15, "D2 and D3")), False),
}
for k, s in pics.items(): (OUT / f"p_{k}.svg").write_text(s, encoding="utf-8", newline="\n")
print("pictures:", ", ".join(pics))
