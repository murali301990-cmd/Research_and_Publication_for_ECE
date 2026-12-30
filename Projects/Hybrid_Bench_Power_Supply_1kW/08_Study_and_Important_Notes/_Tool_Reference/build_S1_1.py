"""Builds the guide of module 1.1, PFC power stage (HTML and PDF).

Numbers come from HBPS_Parameter_Register.csv, S1_1_hand.json (section1_power_stage.py) and the Simscape run
(model_results.json, traces/). Run:  python -X utf8 build_S1_1.py
"""
import base64, csv, json, math, re, subprocess, sys, tempfile
from pathlib import Path
from draw import plot, INK
import drawings_S1_1 as dr

HERE = Path(__file__).resolve().parent
PRJ = HERE.parents[1]
MDL = PRJ / "02_Simulations_and_Calculations/MATLAB_Simulink/HBPS_S1_PFC_Simscape"
LIB = PRJ.parent / "Power_Electronics_App_Notes_Library/01_Datasheets_and_References/App_Notes_Library/data/app_notes.csv"
EDGE = Path("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe")
NAME = "HBPS_S1_1_PFC_Power_Stage_RevA"
p = {r["symbol"]: float(r["value"]) for r in csv.DictReader(open(PRJ / "00_Project_Management/HBPS_Parameter_Register.csv", encoding="utf-8"))}
h = json.loads((PRJ / "02_Simulations_and_Calculations/Python/S1_1_hand.json").read_text(encoding="utf-8"))
m = json.loads((MDL / "model_results.json").read_text(encoding="utf-8"))
mut = json.loads((HERE / "S1_1/planted_mistakes.json").read_text(encoding="utf-8"))
lib = {x["serial_number"]: x for x in csv.DictReader(open(LIB, encoding="utf-8-sig"))}
assert m["all_ok"] and all(x["failed"] > 0 for x in mut)
w, w2, c85, m85, m230 = h["points"]["85"], h["points"]["230"], h["cond"]["85"], m["v85"], m["v230"]
V = lambda x, n=1: f"{x:.{n}f}"
S = lambda a, b="": f"<i>{a}</i>" + (f"<sub>{b}</sub>" if b else "")
R2 = math.sqrt(2)


def trace(n):
    rows = list(csv.DictReader(open(MDL / "traces" / f"{n}.csv", encoding="utf-8")))
    return {k: [float(x[k]) for x in rows] for k in rows[0]}


def tab(head, rows, cls=""):
    return f'<table class="{cls}"><thead><tr>' + "".join(f"<th>{x}</th>" for x in head) + "</tr></thead><tbody>" + "".join("<tr>" + "".join(f"<td>{x}</td>" for x in r) + "</tr>" for r in rows) + "</tbody></table>"


def calc(*rows):
    """(name, formula, numbers, result)"""
    return '<table class="calc">' + "".join(f"<tr><td>{a}</td><td>=</td><td>{f}</td><td>=</td><td>{b}</td><td>=</td><td><b>{c}</b></td></tr>" for a, f, b, c in rows) + "</table>"


def fig(svg, cap, n):
    return f"<figure>{svg}<figcaption><b>Figure {n}.</b> {cap}</figcaption></figure>"


def note(serial, why):
    x = lib[serial]
    extra = " Not opened in full; title confirmed from official pages only." if ("not opened" in x["notes"] or "login" in x["notes"].lower()) else ""
    return [f'<a href="{x["official_url"]}">{serial}</a>', x["official_title"], why + extra]


# ---------------------------------------------------------------- plots from the model
# Voltages have the colour of their net, currents the colour of their path (drawings_S1_1.py).
RED, BLUE, GREEN, OCH, VIO, TEAL = "#b3261e", "#1f5fae", "#267a3e", "#b07600", "#6b3fa0", "#0b7a75"
CH, TR, LD, CC, FI, TINT, NET = dr.CH, dr.TR, dr.LD, dr.CC, dr.FI, dr.TINT, dr.NET
A_, B__ = (TINT[CH], CH), (TINT[TR], TR)


def runs(t, y, c, c1, c0, n1="", n0=""):
    """One curve in two colours: c1 where the condition c holds, c0 elsewhere."""
    out, k, seen = [], 0, set()
    while k < len(t) - 1:
        j = k
        while j < len(t) - 1 and bool(c[j]) == bool(c[k]): j += 1
        on = bool(c[k]); out.append((t[k:j + 1], y[k:j + 1], c1 if on else c0, "" if on in seen else (n1 if on else n0))); seen.add(on); k = j
    return out


def trap(t, y, a, b): return sum((y[k] + y[k + 1]) / 2 * (t[k + 1] - t[k]) for k in range(a, b))


class Per:
    """One switching period from the raw trace; time zero = Q1 switches on."""
    def __init__(s, n):
        d = trace(n); g = d["gate"]; e = [k for k in range(1, len(g)) if (g[k] > 7) != (g[k - 1] > 7)]
        s.a = [k for k in e if g[k] > 7][0]; s.b = [k for k in e if k > s.a and g[k] < 7][0]; s.c = [k for k in e if k > s.b and g[k] > 7][0]
        s.d = d; s.t = [(x - d["t"][s.a]) * 1e6 for x in d["t"]]; s.on = [x > 7 for x in g]; s.vL = [x - y for x, y in zip(d["v_rect"], d["v_DS"])]; s.iQ = [x - y for x, y in zip(d["i_L"], d["i_D"])]
        s.ton, s.T = s.t[s.b], s.t[s.c]; s.toff = s.T - s.ton; s.i1, s.i2 = d["i_L"][s.a], d["i_L"][s.b]
        s.vsA, s.vsB = trap(s.t, s.vL, s.a, s.b - 1), trap(s.t, s.vL, s.b, s.c - 1); s.vA, s.vB = s.vsA / s.ton, s.vsB / s.toff
        s.qA, s.qB = trap(s.t, d["i_C"], s.a, s.b - 1), trap(s.t, d["i_C"], s.b, s.c - 1); s.im = trap(s.t, d["i_L"], s.a, s.c) / s.T
        s.ic1, s.ic2 = d["i_C"][s.b], d["i_C"][s.c - 1]; s.von, s.voff = d["v_DS"][s.b - 1], d["v_DS"][s.b]; s.vr = trap(s.t, d["v_rect"], s.a, s.c) / s.T


P85, P230 = Per("switching_85V"), Per("switching_230V")


def fig_period(q, imax, full=True, ph=62):
    d, t = q.d, q.t; x0, x1 = -1.5, q.T + 1.5; lo = [x for x in range(-1, 18)]
    ticks = [0, 5, 10, 15]; sh = [(x0, 0, B__[0]), (0, q.ton, A_[0]), (q.ton, q.T, B__[0]), (q.T, x1, A_[0])]
    dn = [False] + [False] * (len(t) - 1); on = q.on; pos = [x > 0 for x in d["i_C"]]
    pn = [dict(label="Interval", h=26, lo=0, hi=1, bands=[(0, q.ton, A_, "A: Q1 on"), (q.ton, q.T, B__, "B: Q1 off")]),
          dict(label="Gate", unit="V", h=36, lo=-3, hi=15, ticks=[0, 12], series=[(t, [12.0 * x for x in on], INK, "")])]
    pn += [dict(label="SW", unit="V", lo=-40, hi=470, ticks=[0, 200, 400], series=[(t, d["v_DS"], NET["SW"], "")], notes=[(q.ton * .5, q.von, f"{q.von:.1f} V", 0, -9, "middle", NET["SW"]), (q.ton + q.toff * .5, q.voff, f"{q.voff:.0f} V", 0, 17, "middle", NET["SW"])]),
           dict(label="Choke", unit="V", lo=-330 if full else -140, hi=170 if full else 390, ticks=[-300, 0, 100] if full else [-100, 0, 300], series=runs(t, q.vL, on, CH, TR), notes=[(q.ton * .5, q.vA, f"+{q.vA:.0f} V", 0, 19 if full else 17, "middle", CH), (q.ton + q.toff * .5, q.vB, f"−{-q.vB:.0f} V", 0, -9, "middle", TR)])]
    k = imax / 22
    pn += [dict(label="i_L", unit="A", h=ph * 1.25, lo=0, hi=imax * 1.12, ticks=[0, imax // 2, imax], series=runs(t, d["i_L"], on, CH, TR), notes=[(0, q.i1, f"{q.i1:.1f} A", 8, 17, "start", CH), (q.ton, q.i2, f"{q.i2:.1f} A", -8, -5, "end", CH), (q.T, q.i1, f"{q.i1:.1f} A", -8, 17, "end", TR)]),
           dict(label="i_Q1", unit="A", lo=-1.5 * k, hi=imax * 1.12, ticks=[0, imax], series=[(t, q.iQ, CH, "")]),
           dict(label="i_D5", unit="A", lo=-1.5 * k, hi=imax * 1.12, ticks=[0, imax], series=[(t, d["i_D"], TR, "")]),
           dict(label="i_C400", unit="A", lo=-5 * k - 2, hi=imax * 1.05, ticks=[0, imax], series=runs(t, d["i_C"], pos, CC, LD), notes=[(q.ton * .5, -2.6, "−2.6 A: gives", 0, -8, "middle", LD), (q.ton, q.ic1, f"+{q.ic1:.1f} A: takes", 9, 20 if full else 24, "start", CC)])]
    if not full: pn = [pn[0], pn[2], pn[3], pn[4], pn[7]]
    return plot("One switching period, Simscape model", pn, x0, x1, "Time after Q1 switches on (µs)", ticks, w=900, ph=ph, shades=sh, marks=[(0, "1"), (q.ton * .28, "2"), (q.ton, "3"), (q.ton + q.toff * .22, "4"), (q.T, "1 again")])


# one mains cycle
LN = trace("line_85V"); LT = [(x - 0.02) * 1e3 for x in LN["t"]]; LP = [a * b for a, b in zip(LN["v_ac"], LN["i_ac"])]; LB = [a * b for a, b in zip(LN["i_D"], LN["V400"])]; LC = [(a - h["P400"]) / b for a, b in zip(LB, LN["V400"])]
cross = [LT[k] for k in range(1, len(LT)) if (LC[k] > 0) != (LC[k - 1] > 0)]; lim = [LT[k] for k in range(1, len(LT)) if (LN["d"][k] < .9695) != (LN["d"][k - 1] < .9695)]
at = lambda x: min(range(len(LT)), key=lambda k: abs(LT[k] - x))
Vmin, Vmax = min(LN["V400"][:at(5)]), max(LN["V400"][at(5):at(10)]); tVmin, tVmax = LT[LN["V400"].index(Vmin)], LT[LN["V400"].index(Vmax)]
LS = [(0, lim[0], "#d7dce3", "#46525f", "1"), (lim[0], cross[0], TINT[LD], LD, "2"), (cross[0], cross[1], TINT[CC], CC, "3: C400 is charged"), (cross[1], lim[1], TINT[LD], LD, "4"), (lim[1], lim[2], "#d7dce3", "#46525f", ""), (lim[2], 20, TINT[TR], TR, "5: the same with negative mains")]


def fig_line(ph=66):
    d, t = LN, LT; sh = [(a, b, f) for a, b, f, *_ in LS[:5]] + [(lim[2], cross[2], TINT[LD]), (cross[2], cross[3], TINT[CC]), (cross[3], 20, TINT[LD])]
    k5 = at(5); pos = [x > 0 for x in LC]
    return plot("One mains cycle at 85 V, Simscape model", [
        dict(label="Interval", h=26, lo=0, hi=1, bands=[(a, b, (f, c), s) for a, b, f, c, s in LS]),
        dict(label="Mains", unit="V", lo=-150, hi=150, ticks=[-120, 0, 120], series=[(t, d["v_ac"], NET["AC_L"], "")], notes=[(LT[k5], d["v_ac"][k5], "120 V", 0, 18, "middle", NET["AC_L"])]),
        dict(label="Mains", unit="A", lo=-24, hi=24, ticks=[-18, 0, 18], series=[(t, d["i_ac"], CH, "")], notes=[(LT[k5], d["i_ac"][k5], f"{d['i_ac'][k5]:.1f} A", 0, 18, "middle", CH)]),
        dict(label="Power", unit="W", h=ph * 1.2, lo=-100, hi=2500, ticks=[0, 1000, 2000], limits=[(h["P400"], "")], series=[(t, LP, TR, "from the mains")], name_x=0.4, notes=[(LT[k5], LP[k5], f"{LP[k5]:.0f} W", 0, 18, "middle", TR), (10.18, h["P400"], f"LLC takes {h['P400']:.0f} W", 0, -8, "middle", LD)]),
        dict(label="Duty cycle", lo=0.64, hi=1.03, ticks=[0.7, 0.85, 1], series=[(t, d["d"], INK, "")], notes=[(LT[k5], d["d"][k5], f"{d['d'][k5]:.2f}", 0, -9, "middle", INK), (10.18, .97, "limit 0.97", 0, 24, "middle", INK)]),
        dict(label="Choke", unit="A", lo=0, hi=23, ticks=[0, 10, 20], series=[(t, d["i_L_hi"], "#f0a988", ""), (t, d["i_L_lo"], "#f0a988", ""), (t, d["i_L"], CH, "")]),
        dict(label="C400", unit="A", lo=-3.6, hi=3.9, ticks=[-2, 0, 2], series=runs(t, LC, pos, CC, LD), notes=[(LT[k5], LC[k5], f"+{LC[k5]:.1f} A", 0, 18, "middle", CC), (LT[at(9.9)], LC[at(9.9)], "−2.6 A", 0, -9, "middle", LD)]),
        dict(label="Bus", unit="V", lo=392, hi=409.5, ticks=[395, 400, 405], series=[(t, d["V400"], NET["BUS400"], "")], notes=[(tVmin, Vmin, f"{Vmin:.1f} V", 0, -9, "middle", NET["BUS400"]), (tVmax, Vmax, f"{Vmax:.1f} V", 0, -8, "middle", NET["BUS400"])])],
        0, 20, "Time (ms)", list(range(0, 21, 2)), w=900, ph=ph, shades=sh)


def pw(title, x, neg, c):
    k = at(x); return dr.power(title, LP[k], LB[k] - h["P400"], h["P400"], LP[k] - LB[k], "D2, D3" if neg else "D1, D4", c)


# fault 1
GS = trace("gate_stuck"); GT = [(x - 0.025) * 1e6 for x in GS["t"]]; t26 = m["stuck"]["t_26"]; ttr = t26 + m["stuck"]["delay"]
gk = lambda x: min(range(len(GT)), key=lambda k: abs(GT[k] - x)); t0L = next(GT[k] for k in range(len(GT)) if GT[k] > ttr + 20 and GS["i_L"][k] < 0.02)
i_mains26 = GS["i_ac"][gk(t26)]; kv = max(range(len(GT)), key=lambda k: GS["v_rect"][k]); km = max(range(gk(0), len(GT)), key=lambda k: GS["i_ac"][k])


def fig_stuck(ph=78):
    d, t = GS, GT; g = [x > 7 for x in d["gate"]]; e = [k for k in range(1, len(t)) if g[k] != g[k - 1]]; sh = [(-20, 0, "#eef4fb"), (0, ttr, TINT[CH]), (ttr, t0L, TINT[TR]), (t0L, 250, "#e9edf2")]
    kk = gk(t26); imax = m["stuck"]["imax"]
    return plot("PWM output stuck on at the mains peak of 230 V, Simscape model", [
        dict(label="Step", h=26, lo=0, hi=1, bands=[(-20, 0, ("#eef4fb", LD), "1"), (0, ttr, A_, "2"), (ttr, t0L, B__, "4: choke empties into C400"), (t0L, 250, ("#e9edf2", "#46525f"), "5: no current")]),
        dict(label="Q1 gate", h=32, lo=-.2, hi=1.2, ticks=[0, 1], series=[(t, [float(x) for x in g], INK, "")]),
        dict(label="Currents", unit="A", h=ph * 1.7, lo=-3, hi=36, ticks=[0, 10, 20, 30], limits=[(26, "trip at 26 A")], series=runs(t, d["i_L"], g, CH, TR) + [(t, d["i_ac"], NET["AC_L"], "")],
             notes=[(t[kk], imax, f"choke {imax:.1f} A", -9, -6, "end", CH), (t[km], d["i_ac"][km], f"mains {d['i_ac'][km]:.0f} A", 14, -7, "start", NET["AC_L"])]),
        dict(label="RECT", unit="V", lo=165, hi=450, ticks=[200, 300, 400], series=[(t, d["v_rect"], NET["RECT"], "")], notes=[(t[gk(t26 + 6)], min(d["v_rect"][gk(0):gk(60)]), f"{min(d['v_rect'][gk(0):gk(60)]):.0f} V", 0, 17, "middle", NET["RECT"]), (t[kv], d["v_rect"][kv], f"{d['v_rect'][kv]:.0f} V", 0, -8, "middle", NET["RECT"])]),
        dict(label="Bus", unit="V", lo=399.4, hi=403.2, ticks=[400, 402], h=ph * .8, series=[(t, d["V400"], NET["BUS400"], "")])],
        -20, 250, "Time after the PWM output sticks (µs)", list(range(0, 251, 25)), marks=[(0, "sticks"), (t26, "3: trip")], w=900, ph=ph, shades=sh)


# fault 2
LDt = trace("load_drop"); DT = [(x - 0.022) * 1e3 for x in LDt["t"]]; t430 = m["drop"]["t_430"]; dk = lambda x: min(range(len(DT)), key=lambda k: abs(DT[k] - x))
z1, z2 = 6.4, 9.0


def fig_drop(ph=70):
    d, t = LDt, DT; sh = [(-4, 0, "#eef4fb"), (0, z1, TINT[CC]), (z1, z2, "#e9edf2"), (z2, t430, TINT[CC]), (t430, 19, TINT[CH])]; nb = lambda x, dx, dy, an: (x, d["V400"][dk(x)], f"{d['V400'][dk(x)]:.0f} V", dx, dy, an, NET["BUS400"])
    return plot("Load drops to zero at 230 V, Simscape model", [
        dict(label="Step", h=26, lo=0, hi=1, bands=[(-4, 0, ("#eef4fb", LD), "1: normal"), (0, z1, (TINT[CC], CC), "2: bus charged"), (z1, z2, ("#e9edf2", "#46525f"), "3"), (z2, t430, (TINT[CC], CC), "4: charged again"), (t430, 19, A_, "5: latched off")]),
        dict(label="Mains", unit="V", lo=-370, hi=370, ticks=[-300, 0, 300], series=[(t, d["v_ac"], NET["AC_L"], "")]),
        dict(label="LLC", unit="A", h=36, lo=-.4, hi=3.2, ticks=[0, 2.6], series=[(t, [2.6 if x < 0 else 0 for x in t], LD, "")]),
        dict(label="i_D5 mean", unit="A", lo=-.4, hi=6, ticks=[0, 3, 6], series=[(t, d["i_D"], TR, "")]),
        dict(label="Command", unit="W", lo=0, hi=1200, ticks=[0, 500, 1000], series=[(t, d["P_cmd"], VIO, "")], notes=[(0, d["P_cmd"][dk(0)], f"{d['P_cmd'][dk(0)]:.0f} W", 8, 14, "start", VIO), (t430, d["P_cmd"][dk(t430)], f"{d['P_cmd'][dk(t430)]:.0f} W", 8, -6, "start", VIO)]),
        dict(label="Bus", unit="V", h=ph * 1.5, lo=384, hi=440, ticks=[400, 420, 440], limits=[(430, "trip at 430 V", -6)], series=[(t, d["V400"], NET["BUS400"], "")], notes=[nb(0, 8, 14, "start"), nb(z1, 0, 19, "middle"), nb(z2, 0, 19, "middle")])],
        -4, 19, "Time after the load drops (ms)", list(range(-4, 20, 2)), marks=[(0, "load drops"), (t430, "trip")], w=900, ph=ph, shades=sh)


def fig_choke():
    q = h["curve"]; L = lambda i: next(b for a, b in zip(q["i"], q["L"]) if a >= i)
    return plot("Inductance of L1 against current", [dict(label="L1", unit="µH", lo=200, hi=460, ticks=[200, 300, 400], h=170, series=[(q["i"], q["L"], CH, "")], notes=[(0, h["L0"] * 1e6, f"{h['L0']*1e6:.0f} µH", 10, 14, "start", CH), (w["Ipk"], w["Lpk"] * 1e6, f"{w['Lpk']*1e6:.0f} µH", 9, -4, "start", CH), (26, h["L_trip"] * 1e6, f"{h['L_trip']*1e6:.0f} µH", 9, -4, "start", CH)])],
                0, 40, "Choke current (A)", list(range(0, 41, 5)), marks=[(w["Ipk"], "mains peak"), (26, "trip")])


NAMES = [("bridge", "bridge", RED), ("q_cond", "Q1 conducting", BLUE), ("SW", "Q1 switching", "#5a93d6"), ("diode", "diode D5", GREEN), ("L1", "choke L1", OCH), ("filter", "filter chokes", VIO), ("cap", "bus capacitor", TEAL)]
split = lambda x: {**{k: x["P_" + k] for k in ("bridge", "q_cond", "diode", "filter", "cap")}, "SW": x["P_q_on"] + x["P_q_off"] + x["P_q_cap"], "L1": x["P_core"] + x["P_copper"]}
loss_fig = lambda: dr.losses([(f"{v} V", [(n, split(h["points"][str(v)])[k], c) for k, n, c in NAMES]) for v in (85, 230)])

# ---------------------------------------------------------------- numbers for the step text
q = P85; ta, tb, i1, i2 = q.ton, q.toff, q.i1, q.i2; im = (i1 + i2) / 2; vr = q.vr
L_im = p["AL_pfc"] * p["N_pfc"] ** 2 * 0.01 / (0.01 + p["hf60_b"] * (p["N_pfc"] * im / p["le_pfc"] / 79.577) ** p["hf60_c"])
Rq = p["Rds_25"] * (1 + (p["Rds_ratio"] - 1) * 0.6); sa_h = (vr - im * (h["R1"] + Rq)) / L_im * 1e-6; sa = (i2 - i1) / ta
vd = p["V_f_sic"] + p["R_f_sic"] * im; sb_h = (400 + vd + im * h["R1"] - vr) / L_im * 1e-6; sb = (i2 - i1) / tb
Rdrop = h["R1"] * q.im * q.T; assert abs(q.vsA + q.vsB - Rdrop) < 1.0, "volt-second balance"
iC_line = sum(LC) / len(LC); assert abs(iC_line) < 0.03, "charge balance"
rise = max(GS["V400"]) - min(GS["V400"]); caps26 = 26 - i_mains26
R_load = 0.1; P_l = h["P400"] * R_load / 0.97; I_l = P_l / 230; pf_l = I_l / math.hypot(I_l, h["I_x"]); E_sw = h["P400"] / (2 * math.pi * 50)
R_S = 5e-3


# ---------------------------------------------------------------- coloured building blocks
def pth(c, *a): return f'<span class="pth" style="color:{c}">' + " → ".join(a) + "</span>"
def chip(c, s): return f'<span class="chip" style="background:{c}">{s}</span>'
def net(n): return chip(NET[n], n)


def step(no, title, when, c, svg, *rows):
    """One step of a waveform: picture with the current path on the left, explanation on the right."""
    t = "".join(f"<tr><th>{a}</th><td>{b}</td></tr>" for a, b in rows)
    return f'<section class="step" style="--c:{c};--t:{TINT.get(c, "#fbe3e0" if c == "#b3261e" else "#eef1f5")}"><div class="sh"><span class="no">{no}</span><b>{title}</b><span class="when">{when}</span></div><div class="sb"><div class="pic">{svg}</div><table>{t}</table></div></section>'


def pair(*svgs): return '<div class="pair">' + "".join(f"<div>{s}</div>" for s in svgs) + "</div>"


count = iter(range(1, 99))
def F(svg, cap, cls=""): return f'<figure class="{cls}">{svg}<figcaption><b>Figure {next(count)}.</b> {cap}</figcaption></figure>'
def part(n, title, new=True): return f'<h2 class="p{n}{" new" if new else ""}">Part {n}: {title}</h2>'


def svg_uri(name): return "data:image/svg+xml;base64," + base64.b64encode((HERE / f"S1_1/{name}.svg").read_bytes()).decode()
def size(name): return tuple(float(x) for x in re.search(r'<svg width="([\d.]+)" height="([\d.]+)"', (HERE / f"S1_1/{name}.svg").read_text(encoding="utf-8")[:600]).groups())
def simg(name, alt, wide=100): W_, H_ = size(name); return f'<img src="{svg_uri(name)}" alt="{alt}" style="width:{wide}%;display:block;margin:auto">'
SW_, SH_ = size("simscape_circuit")
def crop(x, y, wd, hg, alt): return f'<svg viewBox="{x} {y} {wd} {hg}" role="img" aria-label="{alt}"><use href="#simg"/></svg>'


# ---------------------------------------------------------------- all settings of the mask
reg = {r["symbol"]: r for r in csv.DictReader(open(PRJ / "00_Project_Management/HBPS_Parameter_Register.csv", encoding="utf-8"))}
def eng(x, u):
    u = {"ohm": "Ω", "-": "", "m2": "m²", "m3": "m³", "W/V": "W/V", "W/(V s)": "W/(V s)"}.get(u, u)
    if u in ("V", "A", "W", "W/V", "W/(V s)") or not u: return (f"{x:.4g}" if x > 1e-3 or x == 0 else f"{x:.3e}".replace("e-0", " × 10<sup>−") + "</sup>") + (f" {u}" if u else "")
    for k, s in ((1e3, "k"), (1, ""), (1e-3, "m"), (1e-6, "µ"), (1e-9, "n")):
        if x >= k * .9999: return f"{x/k:.4g} {s}{u}"
def rg(n): r = reg[n]; return [f"<code>{n}</code>", re.sub(r"(\d) C\b", r"\1 °C", r["meaning"]), eng(float(r["value"]), r["unit"]), r["origin"]]
R_on = p["Rds_25"] * (1 + (p["Rds_ratio"] - 1) * 75 / 125)
MASK = [("What happens", LD, [["<code>scenario</code>", "Case: normal operation, load drops to zero, gate stuck on", "Normal operation", "choice"], ["<code>Vac</code>", "Mains voltage (RMS)", "85 V", "choice, 85 to 265 V"], ["<code>f_ac</code>", "Mains frequency", "50 Hz", "spec"], ["<code>P_load</code>", "Power taken by the LLC", f"{h['P400']:.1f} W", "step 1"], ["<code>t_event</code>", "Time of the load drop or of the stuck gate", "45 ms", "choice"]]),
        ("Choke L1", CH, [rg(n) for n in ("N_pfc", "AL_pfc", "le_pfc", "hf60_b", "hf60_c")] + [["<code>R_L1</code>", "Copper resistance at 100 °C", f"{h['R1']*1e3:.1f} mΩ", "step 3"]]),
        ("EMI filter", FI, [rg(n) for n in ("C_x1", "C_x2", "C_xd", "R_xd")] + [["<code>L_dm</code>", "Filter choke L2 at the peak current with the stray inductance of L3", f"{h['Ldm']*1e6:.0f} µH", "step 8"], ["<code>R_dm</code>", "Resistance of both filter chokes at 100 °C", f"{h['Rf']*1e3:.1f} mΩ", "step 8"]]),
        ("Switches and capacitors", TR, [rg(n) for n in ("C_in", "C400", "V_f_sic", "R_f_sic", "V_f_br", "R_f_br")] + [["<code>R_on</code>", "MOSFET Q1: on-resistance at 100 °C", f"{R_on*1e3:.1f} mΩ", "datasheet"], ["<code>ESR</code>", "Bus capacitor: series resistance at high frequency, hot", "26 mΩ", "datasheet"]]),
        ("Control and trips", CC, [rg(n) for n in ("f_sw", "V400_nom", "Kp_v400", "Ki_v400", "P_pfc_max", "f_ci_pfc", "V400_ovp", "I_pfc_trip", "t_trip_max")])]
assert sum(len(x) for *_, x in MASK) == 34
mask_tab = "".join(f'<table class="mask" style="--c:{c};--t:{TINT[c]}"><thead><tr><th colspan="4">{g}</th></tr></thead><tbody>' + "".join("<tr>" + "".join(f"<td>{x}</td>" for x in r) + "</tr>" for r in rows) + "</tbody></table>" for g, c, rows in MASK)

REFS = [("Infineon, “IPW60R040C7, 600 V CoolMOS C7 power transistor,” datasheet, Rev. 2.0.", "https://www.infineon.com/assets/row/public/documents/24/49/infineon-ipw60r040c7-datasheet-en.pdf"),
        ("Wolfspeed, “C6D10065A, 650 V silicon carbide Schottky diode,” datasheet, 2023.", "https://assets.wolfspeed.com/uploads/2023/05/Wolfspeed_C6D10065A_data_sheet.pdf"),
        ("Vishay, “GSIB2520 to GSIB2580, glass passivated single-phase bridge rectifier,” datasheet 88646.", "https://www.vishay.com/docs/88646/gsib25xx.pdf"),
        ("TDK, “Aluminum electrolytic capacitors, series B43547,” datasheet.", "https://www.tdk-electronics.tdk.com/inf/20/30/db/aec/B43547.pdf"),
        ("Magnetics, “0058617A2, High Flux 60 toroid,” datasheet.", "https://www.mag-inc.com/Media/Magnetics/Datasheets/0058617A2.pdf"),
        ("Magnetics, “0058192A2, High Flux 60 toroid,” datasheet.", "https://www.mag-inc.com/Media/Magnetics/Datasheets/0058192A2.pdf"),
        ("Magnetics, “Powder core catalog,” fit formulas for permeability and core loss.", "https://www.mag-inc.com/Media/Magnetics/File-Library/Product%20Literature/Powder%20Core%20Literature/Magnetics-Powder-Core-Catalog.pdf"),
        ("TDK, “B82726S2163N0, power line choke 250 V AC, 16 A,” datasheet, April 2025.", "https://www.tdk-electronics.tdk.com/inf/30/db/ind_2008/b82726s2163.pdf"),
        ("EMC Calculator, “EN 55032 / CISPR 32 class B conducted emission limits” (a public summary, not the standard itself).", "https://emccalc.com/limits/en55032-class-b-ce/")]

unit = lambda s: {"-": "", "us": "µs", "uH": "µH"}.get(s, s)


def cmp_rows():
    out = []
    for x in m["compare"]:
        u, a = unit(x["Unit"]).replace(" RMS", "").replace(" p-p", ""), x["Allowed"]
        if "trip acts" in x["Quantity"]:
            out.append([x["Quantity"], "yes" if x["Simscape"] else "no", "yes", "limit", "Pass" if x["Pass"] else "FAIL"]); continue
        out.append([x["Quantity"], f"{x['Simscape']:.4g} {u}", f"{x['Hand']:.4g} {u}", "limit" if a is None else f"{a:.2g} {u}", "Pass" if x["Pass"] else "FAIL"])
    return out


unit_txt = lambda a: (a[0] if isinstance(a, list) else a)

pts = h["points"]
P85.von_a, P230.von_a = P85.d["v_DS"][P85.a], P230.d["v_DS"][P230.a]
v85 = dict(iL=f"{V(i1,1)} to {V(i2,1)} A", vL=f"{V(q.vA,0)} V", iC="2.6 A", iO="2.6 A", iM="18.1 A")
sA = lambda neg=False: dr.state("on", f"A  Q1 on, mains {'negative' if neg else 'positive'}", neg, v85)
sB = lambda neg=False: dr.state("off", f"B  Q1 off, mains {'negative' if neg else 'positive'}", neg, dict(v85, iL=f"{V(i2,1)} to {V(i1,1)} A", vL=f"{V(-q.vB,0)} V", iC=f"{V(q.ic1,0)} to {V(q.ic2,0)} A"))
edge_on, edge_off = dr.edge(True, i1, q.voff), dr.edge(False, i2, q.voff)
trip_svg = dr.trip_chain()
_k = dk(-.21); pwd = dr.power("Just before the load drops", LDt["v_ac"][_k] * LDt["i_ac"][_k], LDt["i_D"][_k] * LDt["V400"][_k] - h["P400"], h["P400"], LDt["v_ac"][_k] * LDt["i_ac"][_k] - LDt["i_D"][_k] * LDt["V400"][_k], "D1, D4", LD)
body = f"""
<h1>Module 1.1: PFC power stage</h1>
<p class="sub">Section 1 of the 1 kW hybrid bench power supply, revision A</p>
<p>This module turns any mains voltage from 85 V to 265 V into a steady 400 V bus. It takes a sine-shaped current from the mains. You find here the calculation of every power part, a switching Simscape model that checks it, and the waveforms with an explanation of each interval. The control loops and the protection circuits are the next modules.</p>
<div class="box"><p><b>Main results.</b> The LLC stage needs <b>{V(h['P400'],0)} W</b> from the bus. At 85 V that means {V(w['Irms'])} A from the mains and up to {V(w['iLmax'])} A in the choke. The calculated efficiency is {V(w['eta']*100)} % at 85 V and {V(w2['eta']*100)} % at 230 V. In the model the power factor is above {math.floor(min(m85['PF'], m230['PF'])*1000)/1000} and the current distortion (THD) at most {V(max(m85['THD'], m230['THD']))} %. All {len(m['compare'])} comparisons passed. No hardware has been built or measured.</p></div>
{tab(["Part", "Contents"], [["1 Purpose and numbers", "Task, limits, points to decide"], ["2 Control and protection logic", "Flowchart 1, faults and the way back"], ["3 Circuit diagrams", "Full circuit, nets, parts, one colour for each current path"], ["4 Hand calculations", "Choke, switches, capacitor, filter, losses, stress"], ["5 Simscape model", "Every area in large size, net connectors, all settings, how to run it"], ["6 Waveforms", "Switching period, mains cycle, two faults: every step with its current path"], ["7 Checks and sources", "Model against hand values, planted mistakes, what is untested"]], "k")}

{part(1, "purpose and numbers", False)}
{tab(["Quantity", "Value", "Origin"], [
 ["Mains voltage", "85 to 265 V RMS, 50 or 60 Hz", "Your specification"], ["Bus voltage", "400 V ± 5 V", "Your specification"], ["Switching frequency", "65 kHz", "Your specification"],
 ["Power factor and THD", "above 0.99 and below 5 %", "Your specification"], ["Power into the LLC", f"{V(h['P400'],0)} W", "1000 W / 0.96, Section 0"], ["Power limit of the control", "1200 W from the mains", "Section 0"],
 ["Bus over-voltage trip", "430 V", "PFC guide 8"], ["Choke current trip", "26 A", "Chosen here, Part 4"], ["Trip time", "below 500 ns", "Section 0"]], "k")}
<h3>What this module exchanges with the others</h3>
{tab(["Signal or connection", "Direction", "Partner"], [["400 V bus with GND_P", "out", "LLC stage"], ["Mains voltage, choke current, bus voltage", "out, isolated", "MCU on GND_S"], ["PWM", "in, isolated", "MCU"], ["Trip, both ways", "FAULT_N line", "All stages: one trip stops everything"]])}
<h3>Points I decided or found</h3>
{tab(["Point", "Why", "What this module uses"], [
 ["Choke that loses inductance", "A powder core has no sudden saturation, but its inductance falls with current. A fixed value would hide this.", f"{V(h['L0']*1e6,0)} µH without current, {V(w['Lpk']*1e6,0)} µH at the peak, {V(h['L_trip']*1e6,0)} µH at the trip. The model uses the falling curve."],
 ["Efficiency", f"Section 0 assumed 95 % at 85 V. The calculation gives {V(w['eta']*100)} %.", f"The mains supplies {V(w['Pin'],0)} W instead of {V(h['P400']/.95,0)} W. That changes no trip level."],
 ["Mains sag", "Your flowchart latches a fault on a sag. Then every short dip would need the reset button, and the battery could not do its job.", "A sag stops the PFC without a latch, as approved with Section 0. Over-voltage and over-current are latched."],
 ["Shorted transistor", "If Q1 itself fails as a short circuit, no trip can switch it off.", "Only the fuse F1 helps. It is chosen in module 1.4."],
 ["450 V bus capacitor", f"The bus reaches {V(m230['V_hi'],0)} V in normal operation, 90 % of the rating. A common rule asks for 80 %.", "Accepted here because the trip acts at 430 V. For long life use a 500 V type."],
 ["Heatsink connection", f"With one common-mode choke, only {V(h['C_par']*1e12,0)} pF may lie between the drain of Q1 and earth.", "Connect the metal under Q1 to GND_P and insulate it from the case."]], "flow")}
<h3>Words used in this guide</h3>
{tab(["Word", "Meaning", "Word", "Meaning"], [["PFC", "Power factor correction: takes a sine-shaped current from the mains", "RMS", "Effective value of an alternating voltage or current"], ["LLC", "The next stage, from 400 V to 48 V (Section 2)", "Ripple", "Change from the lowest to the highest value"], ["MCU", "Controller F280039C on the 48 V side", "Duty cycle D", "Share of the period in which Q1 is on"], ["GND_P, GND_S", "Mains-side ground, isolated 48 V side ground", "THD", "Distortion of the mains current"], ["PWM", "Signal that switches Q1, 65 kHz", "ESR", "Series resistance of a capacitor"], ["EMI", "Electrical noise on the mains", "SiC", "Silicon carbide, material of D5"], ["Tier 1, 2, 3", "Hardware trip, supervisor, control loops", "NTC", "Resistor that limits the inrush current"]], "words")}

{part(2, "control and protection logic")}
{F(dr.flow().replace("<svg ", '<svg style="width:84%;margin:auto" ', 1), "Flowchart 1 with all boxes of your prompt. The two green-blue boxes and the ways back are additions.")}
<h3>Every fault and its way back</h3>
{tab(["Fault", "Who acts", "What happens", "Way back"], [
 ["Choke current above 26 A", "Tier 1, comparator on GND_P", "Q1 off within 500 ns, all stages stop, latched", "Reset button"],
 ["Bus above 430 V", "Tier 1, comparator on GND_P", "The same", "Reset button"],
 ["Mains below 75 V or above 275 V", "Tier 2, supervisor", "PFC stops, the battery takes the load", "By itself after 200 ms of good mains"],
 ["Bus below 350 V", "Tier 2, supervisor", "LLC stops", "By itself above 385 V"],
 ["Q1 shorted", "Fuse F1 (module 1.4)", "Mains disconnected, bus empties into the LLC", "Repair"],
 ["Heatsink too hot", "Not designed yet", "Planned for module 1.4", "Open"]], "flow")}
<p>The boxes for burst mode and for the grid measurement are add-ons 1B and 1C. They keep their place in the flowchart and are designed in module 1.5. The model of this module contains the two loops and both hardware trips.</p>

{part(3, "the circuit and its current paths")}
<div class="land">{F(dr.circuit(), "The power stage with symbols after IEEE Std 315. Every net has its own colour. GND_P is connected to the mains and must never be touched. PE is the protective earth. Grey parts are designed in module 1.4. Sensing points: 1 mains voltage, 2 choke current, 3 bus voltage.")}</div>
<h3>The six nets</h3>
<p>The same names and colours are used by the net connectors in the Simscape model (Part 5). Voltages in the waveforms have the colour of their net.</p>
{tab(["Net", "Voltage", "What is connected"], [
 [net("AC_L"), "± 375 V peak against AC_N at 265 V", "Mains live, fuse F1, L3, L2, filter capacitors, D1 and D3"], [net("AC_N"), "reference of the mains side", "Mains neutral, L3, filter capacitors, D2 and D4"],
 [net("RECT"), "0 to 375 V, half waves", "D1, D2, NTC with relay K1, C_IN, L1"], [net("SW"), "about 1 V while Q1 is on, 402 V while it is off", "L1, drain of Q1, D5"],
 [net("BUS400"), f"{V(Vmin,0)} to {V(Vmax,0)} V at full load", "D5, C400, LLC stage"], [net("GND_P"), "0 V, but connected to the mains", "D3, D4, C_IN, R_S, C400, LLC stage"]], "k")}
<h3>Colours of the currents</h3>
{F(dr.key_paths(), "One colour for each current path. Pictures, waveforms and text use the same colours. A voltage at the choke is written with its polarity.")}
<h3>The parts</h3>
{tab(["Part", "Chosen", "Task"], [
 ["L3", "TDK B82726S2163N030, 2 × 2.2 mH, 16 A [8]", "Stops noise that runs in both lines in the same direction"], ["L2", f"{p['N_dm']:.0f} turns on Magnetics 58192A2 [6], {V(h['L2_pk']*1e6,0)} µH at the peak", "Stops the 65 kHz ripple of the choke"],
 ["C_X1, C_X2, C_XD", "1 µF, 1 µF, 2.2 µF, class X2 (type not chosen yet)", "Short path for the ripple; R_XD (10 Ω) damps the filter"], ["C_Y", "2 × 10 nF, class Y2 (type not chosen yet)", "Return path for common-mode noise"], ["R_DIS", "150 kΩ", "Empties the X capacitors after unplugging"],
 ["D1 to D4", "Vishay GSIB2560, 25 A, 600 V [3]", "Bridge rectifier"], ["C_IN", "0.47 µF film (type not chosen yet)", "Takes the fast ripple behind the bridge"], ["L1", f"{p['N_pfc']:.0f} turns of 1.8 mm wire on Magnetics 58617A2 [5]", "Stores energy in every switching period"],
 ["Q1", "Infineon IPW60R040C7, 600 V, 40 mΩ [1]", "Switch"], ["R_S", f"Not chosen yet, module 1.4. A {R_S*1e3:.0f} mΩ shunt would lose {V(w['IQ']**2*R_S,1)} W at 85 V. This is not in the losses of Part 4.", "Senses the current of Q1"], ["D5", "Wolfspeed C6D10065A, 650 V, 10 A, silicon carbide [2]", "Diode without reverse recovery"], ["C400", "TDK B43547A5827M0, 820 µF, 450 V [4]", "Holds the bus between the power waves of the mains"]], "k")}
<p>The current is sensed in the source of Q1. In the middle of the on-time, where the MCU samples, this is the choke current. The model measures the choke current directly.</p>
<h3>Where the current flows</h3>
<p>Only two things change the path: Q1 (on or off, 65 000 times a second) and the direction of the mains (every 10 ms). That gives four states. The values belong to the mains peak at 85 V.</p>
<figure>{pair(sA(), sB())}{pair(sA(True), sB(True))}<figcaption><b>Figure {next(count)}.</b> The four states of normal operation. Top: positive half wave with D1 and D4. Bottom: negative half wave with D2 and D3. Grey diodes and switches carry no current.</figcaption></figure>
{tab(["State", "Path of the choke current", "Path of the bus current", "Choke current"], [
 [chip(CH, "A") + " Q1 on, mains +", pth(CH, "mains", "D1", "L1", "Q1", "D4", "mains"), pth(LD, "C400", "LLC", "C400"), f"rises {V(i1,1)} → {V(i2,1)} A"],
 [chip(TR, "B") + " Q1 off, mains +", pth(TR, "mains", "D1", "L1", "D5", "bus", "D4", "mains"), pth(LD, "D5", "LLC") + "<br>" + pth(CC, "D5", "C400"), f"falls {V(i2,1)} → {V(i1,1)} A"],
 [chip(CH, "A") + " Q1 on, mains −", pth(CH, "mains", "D2", "L1", "Q1", "D3", "mains"), pth(LD, "C400", "LLC", "C400"), "the same"],
 [chip(TR, "B") + " Q1 off, mains −", pth(TR, "mains", "D2", "L1", "D5", "bus", "D3", "mains"), pth(LD, "D5", "LLC") + "<br>" + pth(CC, "D5", "C400"), "the same"]], "paths")}
<ul><li><b>The choke always sees the same direction.</b> The bridge swaps the diode pair, so L1, Q1 and D5 do not notice the sign of the mains.</li><li><b>Q1 and D5 never carry the choke current together.</b> What leaves one goes into the other, so {pth(CH, "i_Q1")} + {pth(TR, "i_D5")} = choke current at every moment.</li><li><b>The LLC always gets {V(h['P400']/400,1)} A.</b> In state A it comes from C400, in state B from D5.</li><li><b>The mains sees only the average.</b> The {V(i2-i1,1)} A ripple of the choke closes its loop through {pth(FI, "C_IN and C_X1")}. L2 keeps it away from the mains.</li></ul>

{part(4, "hand calculations")}
<p>The hardest point is the lowest mains voltage, 85 V, at full load and at the peak of the sine. All steps use it unless stated.</p>
<h3 class="st"><span>Step 1</span> power and mains current</h3>
{calc((S("P", "400"), f"{S('P', 'LLC')} / {S('η', 'LLC')}", "1000 W / 0.96", f"{V(h['P400'],0)} W"),
      (S("P", "in"), f"{S('P', '400')} + losses (step 7)", f"{V(h['P400'],1)} W + {V(w['loss'])} W", f"{V(w['Pin'],0)} W"),
      (S("I", "RMS"), f"{S('P', 'in')} / {S('V', 'RMS')}", f"{V(w['Pin'],0)} W / 85 V", f"{V(w['Irms'],2)} A"),
      (S("I", "pk"), f"√2 × {S('I', 'RMS')}", f"1.414 × {V(w['Irms'],2)} A", f"{V(w['Ipk'],2)} A"))}
<h3 class="st"><span>Step 2</span> duty cycle at the mains peak</h3>
<p>While Q1 is on, the choke sees the mains. While it is off, it sees the mains minus the bus. In balance both areas are equal, which gives the duty cycle {S('D')}, the share of the period in which Q1 is on.</p>
{calc((S("V", "pk"), f"√2 × {S('V', 'RMS')}", "1.414 × 85 V", f"{V(R2*85,1)} V"), (S("D"), f"1 − {S('V', 'pk')} / {S('V', '400')}", f"1 − {V(R2*85,1)} V / 400 V", V(w['Dpk'], 3)))}
<h3 class="st"><span>Step 3</span> choke L1</h3>
<p>The target is a ripple below 20 % of the peak current. The core is one High Flux 60 toroid with 62 mm outer diameter. The field {S('H')} in the core decides how much inductance is left. The datasheet fit [7] uses oersted; 1 Oe is 79.6 A/m.</p>
{calc((S("L", "0"), f"{S('A', 'L')} × {S('N')}²", "189 nH × 48²", f"{V(h['L0']*1e6,0)} µH"),
      (S("H"), f"{S('N')} × {S('I', 'pk')} / {S('l', 'e')}", f"48 × {V(w['Ipk'],1)} A / 0.144 m", f"{V(48*w['Ipk']/.144,0)} A/m = {V(48*w['Ipk']/.144/79.577,1)} Oe"),
      ("share left", f"0.01 / (0.01 + {S('b')} × {S('H')}<sup>c</sup>)", f"0.01 / (0.01 + 6.413 × 10<sup>−8</sup> × {V(48*w['Ipk']/.144/79.577,1)}<sup>2.291</sup>)", V(w['Lpk']/h['L0'], 3)),
      (S("L"), f"{S('L', '0')} × share", f"{V(h['L0']*1e6,0)} µH × {V(w['Lpk']/h['L0'],3)}", f"{V(w['Lpk']*1e6,0)} µH"),
      ("ripple", f"{S('V', 'pk')} × {S('D')} / ({S('L')} × {S('f')})", f"{V(R2*85,1)} V × {V(w['Dpk'],3)} / ({V(w['Lpk']*1e6,0)} µH × 65 kHz)", f"{V(w['dIpk'],2)} A"),
      (S("i", "max"), f"{S('I', 'pk')} + ripple / 2", f"{V(w['Ipk'],2)} A + {V(w['dIpk']/2,2)} A", f"{V(w['iLmax'],1)} A"))}
<p>The ripple is {V(w['dIpk']/w['Ipk']*100,0)} % of the peak. A core at the lower end of its 8 % tolerance still gives {V(h['L_low']*1e6,0)} µH.</p>
{F(fig_choke(), "Inductance of L1. It falls smoothly, so the current cannot run away before the trip acts.")}
<h4>Winding and heat of L1</h4>
{calc(("wire area", f"π / 4 × {S('d')}²", "0.785 × (1.8 mm)²", f"{V(h['Acu']*1e6,2)} mm²"), ("wire length", f"{S('N')} × length per turn", "48 × 89.4 mm", f"{V(h['l_wire'],2)} m"),
      (S("R", "100 °C"), f"{S('ρ')} × length / area", f"0.0227 Ω mm²/m × {V(h['l_wire'],2)} m / {V(h['Acu']*1e6,2)} mm²", f"{V(h['R1']*1e3,1)} mΩ"),
      ("copper loss", f"{S('R')} × {S('I', 'RMS')}² (with ripple)", f"{V(h['R1']*1e3,1)} mΩ × ({V(math.sqrt(w['P_copper']/h['R1']),2)} A)²", f"{V(w['P_copper'],1)} W"),
      ("warming", "(mW per cm²)<sup>0.833</sup> [7]", f"({V((w['P_copper']+w['P_core'])*1e3,0)} mW / {V(h['S_choke'],0)} cm²)<sup>0.833</sup>", f"{V(h['dT_choke'],0)} °C"))}
<p>The core loss is {V(w['P_core'],1)} W at 85 V and {V(w2['P_core'],1)} W at 230 V. Up to {h['one_layer']:.0f} turns fit in one layer, so 48 turns fit tightly. One layer keeps the start and the end of the winding apart. The current density is {V(h['J'],1)} A/mm², so the choke needs moving air. Extra copper loss of the 65 kHz ripple is not included.</p>
<h3 class="st"><span>Step 4</span> trip level of the choke current</h3>
<p>The control may ask for 1200 W to refill the bus. This must not trip the hardware.</p>
{calc((S("i", "max,1200"), "steps 1 to 3 with 1200 W", "85 V, 1200 W", f"{V(h['p1200']['iLmax'],1)} A"), ("reserve", f"26 A / {S('i', 'max,1200')} − 1", f"26 A / {V(h['p1200']['iLmax'],1)} A − 1", f"{V((26/h['p1200']['iLmax']-1)*100,0)} %"),
      ("overshoot at 265 V", f"{S('V', 'pk')} × {S('t')} / {S('L', 'trip')}", f"374.8 V × 0.5 µs / {V(h['L_trip']*1e6,0)} µH", f"{V(h['over_265'],2)} A"))}
<h3 class="st"><span>Step 5</span> currents in Q1, D5 and C400</h3>
<p>Q1 carries the choke current during {S('D')}, D5 during the rest. Averaged over a half cycle of the mains, with the small ripple left out of the formulas and included in the results:</p>
{calc((S("I", "Q1"), f"{S('I', 'pk')} × √(1/2 − 4 {S('V', 'pk')} / (3π {S('V', '400')}))", f"{V(w['Ipk'],2)} A × √(0.5 − 4 × 120.2 / (3π × 400))", f"{V(w['IQ'],2)} A RMS"),
      (S("I", "D5"), f"{S('I', 'pk')} × √(4 {S('V', 'pk')} / (3π {S('V', '400')}))", f"{V(w['Ipk'],2)} A × √(4 × 120.2 / (3π × 400))", f"{V(w['ID'],2)} A RMS"),
      (S("I", "bus"), f"{S('P', '400')} / {S('V', '400')}", f"{V(h['P400'],0)} W / 400 V", f"{V(h['P400']/400,2)} A"),
      (S("I", "C,100 Hz"), f"{S('I', 'bus')} / √2", f"{V(h['P400']/400,2)} A / 1.414", f"{V(w['Icap_lf'],2)} A RMS"),
      (S("I", "C,65 kHz"), f"√({S('I', 'D5')}² − {S('I', 'bus')}² − {S('I', 'C,100 Hz')}²)", f"√({V(w['ID'],2)}² − {V(h['P400']/400,2)}² − {V(w['Icap_lf'],2)}²)", f"{V(w['Icap_hf'],2)} A RMS"),
      (S("I", "C400"), "both together", f"√({V(w['Icap_lf'],2)}² + {V(w['Icap_hf'],2)}²)", f"{V(h['Icap'],2)} A RMS"))}
<h3 class="st"><span>Step 6</span> ripple of the bus</h3>
{calc(("ripple", f"{S('P', '400')} / (2π {S('f', 'mains')} × {S('C')} × {S('V', '400')})", f"{V(h['P400'],0)} W / (2π × 50 Hz × 820 µF × 400 V)", f"{V(h['ripple100'],1)} V peak to peak"),)}
<p>The bus moves by about ±{V(h['ripple100']/2,1)} V around 400 V. This is the allowed ±5 V, with nothing in reserve. A capacitor at −20 % gives ±{V(h['ripple100_low']/2,1)} V. The LLC stage must therefore accept 393 to 407 V. Its limits of 350 V and 385 V leave room for that.</p>
<h3 class="st"><span>Step 7</span> losses</h3>
<p>Each loss is calculated at 2000 points of the half cycle and averaged (<code>section1_power_stage.py</code>). The resistance of Q1 is the highest datasheet value at 25 °C, raised to the calculated temperature: {V(w['Rds']*1e3,0)} mΩ at {V(w['TjQ'],0)} °C.</p>
{calc(("bridge", f"2 × ({S('V', 'f')} × {S('I', 'av')} + {S('R', 'f')} × {S('I', 'RMS')}²)", f"2 × (0.66 V × {V(w['Iav'],2)} A + 16.7 mΩ × ({V(w['Irms'],2)} A)²)", f"{V(w['P_bridge'],1)} W"),
      ("Q1 conducting", f"{S('R', 'on')} × {S('I', 'Q1')}²", f"{V(w['Rds']*1e3,1)} mΩ × ({V(w['IQ'],2)} A)²", f"{V(w['P_q_cond'],1)} W"),
      ("Q1 on-time edge", f"{S('Q', 'sw')} × {S('R', 'g')} / ({S('V', 'drv')} − {S('V', 'pl')})", "44 nC × 5.5 Ω / (12 V − 5 V)", f"{V(h['t_on']*1e9,0)} ns"),
      ("Q1 off-time edge", f"{S('Q', 'sw')} × {S('R', 'g')} / {S('V', 'pl')}", "44 nC × 3 Ω / 5 V", f"{V(h['t_off']*1e9,0)} ns"),
      ("Q1 both edges", f"½ × {S('V', '400')} × {S('I')} × {S('t')} × {S('f')}, averaged", f"½ × 400 V × ({V(w['P_q_on']/(200*h['t_on']*65e3),1)} A × 35 ns + {V(w['P_q_off']/(200*h['t_off']*65e3),1)} A × 26 ns) × 65 kHz", f"{V(w['P_q_on']+w['P_q_off'],1)} W"),
      ("Q1 capacitances", f"({S('E', 'oss')} + {S('Q', 'c')} {S('V', '400')} − {S('E', 'c')}) × {S('f')}", "(12.6 + 13.6 − 5.2) µJ × 65 kHz", f"{V(w['P_q_cap'],1)} W"),
      ("D5", f"{S('V', 'f')} × {S('I', 'av')} + {S('R', 'f')} × {S('I', 'D5')}²", f"0.98 V × {V(w['IDav'],2)} A + 45 mΩ × ({V(w['ID'],2)} A)²", f"{V(w['P_diode'],1)} W"),
      ("filter chokes", f"{S('R')} × {S('I', 'RMS')}²", f"{V(h['Rf']*1e3,1)} mΩ × ({V(w['Irms'],2)} A)²", f"{V(w['P_filter'],1)} W"))}
{F(loss_fig(), f"Losses at full load in watts. At 85 V the bridge alone takes {V(w['P_bridge']/w['loss']*100,0)} % of them.")}
<h4>All four mains voltages side by side</h4>
{tab(["At full load"] + [f"{v} V" for v in pts], [[n] + [f(x) for x in pts.values()] for n, f in [
 ("Power from the mains", lambda x: f"{x['Pin']:.0f} W"), ("Mains current, RMS", lambda x: f"{x['Irms']:.2f} A"), ("Mains current, peak", lambda x: f"{x['Ipk']:.2f} A"), ("Duty cycle at the peak", lambda x: f"{x['Dpk']:.3f}"),
 ("Inductance of L1 at the peak", lambda x: f"{x['Lpk']*1e6:.0f} µH"), ("Choke ripple at the peak", lambda x: f"{x['dIpk']:.2f} A"), ("Highest choke current", lambda x: f"{x['iLmax']:.1f} A"), ("Q1 current, RMS", lambda x: f"{x['IQ']:.2f} A"), ("D5 current, RMS", lambda x: f"{x['ID']:.2f} A"),
 ("C400 current, RMS", lambda x: f"{math.hypot(x['Icap_lf'], x['Icap_hf']):.2f} A"), ("Loss: bridge", lambda x: f"{x['P_bridge']:.1f} W"), ("Loss: Q1", lambda x: f"{x['PQ']:.1f} W"), ("Loss: D5", lambda x: f"{x['P_diode']:.1f} W"), ("Loss: L1", lambda x: f"{x['P_core']+x['P_copper']:.1f} W"),
 ("Loss: filter chokes and C400", lambda x: f"{x['P_filter']+x['P_cap']:.1f} W"), ("<b>All losses</b>", lambda x: f"<b>{x['loss']:.1f} W</b>"), ("<b>Efficiency</b>", lambda x: f"<b>{x['eta']*100:.1f} %</b>")]], "four")}
<h3 class="st"><span>Step 8</span> EMI filter</h3>
<p>Conducted noise is limited from 150 kHz upward. The first harmonic of 65 kHz in that range is the third, at 195 kHz. Its size in a triangular ripple depends on the duty cycle; the worst point of all mains voltages is used. The limit is CISPR 32 class B [9]. Half of the noise voltage appears at each 50 Ω input of the test network.</p>
{calc(("noise current", "third harmonic of the ripple", f"worst case at {h['emi_V']:.0f} V", f"{V(h['I3']*1e3,0)} mA RMS"),
      ("without filter", f"50 Ω × {S('I')}", f"50 Ω × {V(h['I3']*1e3,0)} mA = {V(50*h['I3'],2)} V", f"{V(h['U_raw'],0)} dBµV"),
      ("limit at 195 kHz", "66 dBµV falling to 56 dBµV", "quasi-peak", f"{V(h['lim_qp'],0)} dBµV"),
      ("needed", "noise − limit + 6 dB reserve", f"{V(h['U_raw'],0)} − {V(h['lim_qp'],0)} + 6", f"{V(h['U_raw']-h['lim_qp']+6,0)} dB"),
      ("filter gives", "C_X1, L2 with L3 leakage, C_X2", f"1.47 µF, {V(h['Ldm']*1e6,0)} µH, 1 µF", f"{V(h['A_dm'],0)} dB"))}
<p>Against the average limit the reserve is {V(h['m_av'],0)} dB. Real chokes and capacitors lose some of this at high frequency, so the reserve is needed. Three more checks:</p>
<ul><li><b>Damping.</b> The filter has a resonance at {V(h['f_res']/1e3,1)} kHz. R_XD and C_XD damp it. In the model no oscillation remained at 85 V, where the PFC looks like {V(h['R_neg'],1)} Ω to the mains.</li>
<li><b>Discharge.</b> R_DIS empties the X capacitors to below 60 V in {V(h['t_x60'],1)} s after the plug is pulled and costs {V(h['P_xdis'],2)} W at 265 V.</li>
<li><b>Capacitor current.</b> The capacitors take {V(h['I_x'],2)} A at 230 V. At full load this hardly matters. At 10 % load the power factor falls to about {V(pf_l,1)}.</li></ul>
<h4>Common mode</h4>
<p>The drain of Q1 jumps by 400 V and pushes current through every small capacitance to earth. L3 with the two Y capacitors gives {V(h['A_cm'],0)} dB at 195 kHz. This is enough only while the capacitance from drain to earth stays below {V(h['C_par']*1e12,0)} pF. An insulating pad under Q1 on an earthed heatsink can have ten times as much. So the metal under Q1 must be connected to GND_P. The current through one Y capacitor to earth is {V(h['I_leak']*1e3,1)} mA at 265 V and 60 Hz.</p>
<h3 class="st"><span>Step 9</span> heatsink</h3>
{calc(("heat", "Q1 + bridge + D5", f"{V(w['PQ'],1)} + {V(w['P_bridge'],1)} + {V(w['P_diode'],1)} W", f"{V(h['P_hs'],0)} W"), (S("R", "th"), "(80 °C − 50 °C) / heat", f"30 °C / {V(h['P_hs'],0)} W", f"{V(h['R_hs'],2)} °C/W"),
      ("Q1 inside", f"80 °C + {S('P')} × (0.55 + 0.5) °C/W", f"80 + {V(w['PQ'],1)} × 1.05", f"{V(w['TjQ'],0)} °C"), ("bridge inside", f"80 °C + {S('P')} × (1.0 + 0.2) °C/W", f"80 + {V(w['P_bridge'],1)} × 1.2", f"{V(h['Tj_bridge'],0)} °C"), ("D5 inside", f"80 °C + {S('P')} × (1.38 + 0.5) °C/W", f"80 + {V(w['P_diode'],1)} × 1.88", f"{V(h['Tj_diode'],0)} °C"))}
<p>{V(h['R_hs'],2)} °C/W needs a fan. The 50 °C air inside the case and the resistance of the insulating pads are assumptions.</p>
<h3 class="st"><span>Step 10</span> every part against its rating</h3>
{tab(["Part", "Stress", "Rating", "Used", "Result"], [
 ["Q1 voltage", "430 V at the trip", "600 V", "72 %", "Good. Ringing must stay below 170 V"], ["Q1 temperature", f"{V(w['TjQ'],0)} °C", "150 °C", f"{V(w['TjQ']/1.5,0)} %", "Good"], ["Q1 current", f"{V(w['IQ'],1)} A RMS", "32 A at 100 °C", f"{V(w['IQ']/.32,0)} %", "Good"],
 ["D5 voltage", "430 V", "650 V", "66 %", "Good"], ["D5 current", f"{V(w['IDav'],1)} A average", "10 A", f"{V(w['IDav']*10,0)} %", "Good"],
 ["Bridge voltage", "389 V at 275 V mains", "600 V", "65 %", "Good. Surges: module 1.4"], ["Bridge current", f"{V(w['Iav'],1)} A average", "25 A at 98 °C case", f"{V(w['Iav']*4,0)} %", "Good"],
 ["C400 voltage", f"{V(m230['V_hi'],0)} V, 430 V at the trip", "450 V", "90 %, 96 %", "<b>Little reserve.</b> 500 V type for long life"], ["C400 ripple current", f"{V(h['Icap'],1)} A", "7.4 A at 85 °C, 100 Hz", f"{V(h['Icap']/7.37*100,0)} %", "Good, but the LLC adds its own ripple"],
 ["L1", f"{V(h['L_trip']/h['L0']*100,0)} % inductance left at 26 A", "no hard saturation", "", "Good"], ["L3 current", f"{V(w['Irms'],1)} A RMS", "16 A at 60 °C", f"{V(w['Irms']/.16,0)} %", "Good up to 60 °C air"]], "k")}

{part(5, "the Simscape model")}
<p><code>HBPS_S1_PFC.slx</code> is built from nothing by <code>build_HBPS_S1_PFC.m</code>. It switches at 65 kHz like the real circuit. The choke has the falling inductance of step 3, and a trip takes 500 ns.</p>
<h3>Net connectors instead of long wires</h3>
<p>The model has seven coloured areas. No wire runs from one area to the next. They are joined by <b>net connectors</b>, the Simscape block <i>Connection Label</i> (Simscape → Utilities). Two connectors with the same name are one electrical point, as with net names on a schematic. So every area is complete and can be read alone.</p>
{tab(["Net connector", "Joins the areas"], [[net("AC_L") + " " + net("AC_N"), "1 Mains and EMI filter ↔ 2 Bridge rectifier"], [net("RECT"), "2 Bridge rectifier ↔ 3 Boost converter, meter V_rect"], [net("SW"), "Inside 3: choke, Q1 and D5 ↔ meter V_DS"], [net("BUS400"), "3 Boost converter ↔ 4 Bus and load, meter V400"], [net("GND_P"), "2, 3 and 4, with the one electrical reference of the model in area 4"]], "k")}
<p>Yellow tags such as <code>[i_L]</code> are the same idea for measured signals (Simulink blocks Goto and From). Blue lines are electrical, brown lines are physical signals, black lines are Simulink signals.</p>
<svg width="0" height="0" style="position:absolute"><defs><image id="simg" width="{SW_}" height="{SH_}" href="{svg_uri('simscape_circuit')}"/></defs></svg>
{F(crop(0, 0, SW_, SH_, "Map of the Simscape model").replace("<svg ", '<svg style="width:92%;margin:auto" ', 1), "Map of the block PFC_Power_Stage, exported from Simulink. The four power areas follow in large size.")}
{tab(["Not in the model", "Consequence"], [["Switching loss and core loss", "The model shows less loss than Part 4; the comparison in Part 7 leaves them out on both sides"], ["Wiring inductance, common mode", "No ringing at Q1. Of L3 only the stray inductance is included, as part of L_dm"], ["NTC, relay, fuse, R_S; loop design", "Modules 1.4 and 1.2/1.3. The two loops here only keep the working point"]], "k")}
{F(crop(0, 0, 764, 304, "Area 1"), "Area 1. The sine source drives V_mains. I_ac measures the mains current. L2_filter with C_x1 and C_x2 keeps the 65 kHz ripple away from the mains, C_xd with R_xd damps.")}
{F(crop(790, 0, 764, 304, "Area 2"), "Area 2. AC_L and AC_N come in, RECT and GND_P go out. At a positive mains voltage D1 and D4 conduct, at a negative one D2 and D3.")}
{F(crop(0, 330, 764, 304, "Area 3"), "Area 3. The choke with its falling inductance and its copper resistance, Q1 with the gate signal, and D5. Meters: choke current, D5 current and voltage at SW.")}
{F(crop(790, 330, 764, 304, "Area 4"), "Area 4. C400 with its series resistance, a 330 kΩ resistor for the start of the simulation, and the LLC stage as a load of constant power. Load_switch opens when the load drops or a trip acts.")}
{F(simg("simscape_Digital_control", "Inside Digital_control"), "Inside area 5, Digital_control. Blue: measured values, sampled once per period in the middle of the on-time. Violet: the calculation. Orange: the PWM. The result acts one period later, as in the MCU.")}
{F(simg("simscape_Hardware_trip", "Inside Hardware_trip"), "Inside area 6, Hardware_trip. Red: two comparators, 500 ns delay and latch. Yellow: logic. Green: gate driver. Grey: the test events. Nothing here waits for software.")}
<h3>Run it</h3>
<ol><li>Open MATLAB in the folder <code>02_Simulations_and_Calculations/MATLAB_Simulink/HBPS_S1_PFC_Simscape</code>.</li><li>Run <code>build_HBPS_S1_PFC</code>. It writes the model new.</li><li>Open <code>HBPS_S1_PFC.slx</code>, double-click <b>PFC_Power_Stage</b> and choose the case and the mains voltage. For a fault, set the time of the event below the stop time of 60 ms.</li><li>Press <b>Run</b> and open the Scope. A run takes about ten seconds.</li><li>To look inside the block, use the small arrow in its corner (Look inside mask).</li><li>Run <code>HBPS_S1_check_model</code> for all four cases and the comparison in Part 7.</li></ol>
<h3>The script behind the mask</h3>
<pre>m = Simulink.Mask.create(b);
m.addParameter('Type', 'popup', 'Name', 'scenario', 'Prompt', 'Case', 'TypeOptions', ...
    {{'Normal operation', 'Load drops to zero', 'Gate stuck on'}}, 'Evaluate', 'on');
m.Initialization = ...   % the choke curve is calculated from turns and core data
    'i_tab   = linspace(0, 60, 121);
     L_tab   = AL_pfc*N_pfc^2*0.01./(0.01 + hf60_b*(N_pfc*i_tab/le_pfc/79.577).^hf60_c);
     phi_tab = cumtrapz(i_tab, L_tab)/N_pfc;
     assert(V400_nom > sqrt(2)*Vac, ...)';</pre>
<p>The last line refuses a mains voltage whose peak lies above the bus, because a boost stage cannot work there.</p>

<h3>All 34 settings of the mask</h3>
<p>Every value comes from <code>HBPS_Parameter_Register.csv</code> or from a step in Part 4, so there is one place to change a number.</p>
{mask_tab}

{part(6, "waveforms, step by step")}
<p>Four stories: one switching period (15 µs), one mains cycle (20 ms), and two faults. Each starts with the full waveform. Then every step has a card with the current path at that moment. All curves come from the Simscape model.</p>
<div class="box"><p><b>How to read the curves.</b> A current has the colour of its path: {pth(CH, "charging the choke")}, {pth(TR, "choke to the bus")}, {pth(LD, "into the LLC")}, {pth(CC, "into C400")}. A voltage has the colour of its net: {net("SW")} {net("RECT")} {net("BUS400")}. The background shows which state is active.</p></div>
<h3>6.1 One switching period at the mains peak of 85 V</h3>
{F(fig_period(P85, 20), f"One switching period of {V(q.T,2)} µs. The numbers above are the steps below. SW is the drain of Q1; Choke is the voltage across L1 with its polarity.")}
{step(1, "Q1 switches on", f"0 µs, takes {V(h['t_on']*1e9,0)} ns", CH, edge_on, ("What changes", "The gate driver charges the gate to 12 V."), ("Current", f"The {V(i1,1)} A of the choke move from {pth(TR, 'D5')} to {pth(CH, 'Q1')}. The choke current itself cannot jump."), ("Voltage", f"SW falls from {V(q.voff,0)} V to {V(q.von_a,1)} V, but only after Q1 carries the whole current."), ("Why it costs energy", "For a moment Q1 has full voltage and full current. D5 is silicon carbide and has no reverse recovery; only its small capacitance is charged through Q1."), ("In the model", "The switch is ideal, so this edge has no width. The time comes from step 7 in Part 4."))}
{step(2, "Q1 is on: the choke charges", f"0 to {V(ta,1)} µs", CH, sA(), ("Choke current", pth(CH, "mains", "D1", "L1", "Q1", "D4", "mains")), ("Bus current", pth(LD, "C400", "LLC", "C400") + f": C400 gives {V(h['P400']/400,1)} A. D5 blocks 400 V."), ("Voltage", f"SW is at {V(q.von_a,1)} to {V(q.von,1)} V. L1 sees +{V(q.vA,0)} V."), ("Slope", f"(V<sub>RECT</sub> − I × R) / L = ({V(vr,0)} V − {V(im,0)} A × {V((h['R1']+Rq)*1e3,0)} mΩ) / {V(L_im*1e6,0)} µH = <b>{V(sa_h,3)} A/µs</b>. Model: {V(sa,3)} A/µs"), ("Result", f"The current rises from {V(i1,1)} A to {V(i2,1)} A. The energy goes into the core of L1, nothing reaches the bus."))}
{step(3, "Q1 switches off", f"{V(ta,1)} µs, takes {V(h['t_off']*1e9,0)} ns", TR, edge_off, ("What changes", "The gate driver pulls the gate to 0 V."), ("Voltage", f"The choke keeps its current going and pushes SW up from {V(q.von,1)} V to {V(q.voff,0)} V, until D5 conducts."), ("Current", f"{V(i2,1)} A move from {pth(CH, 'Q1')} to {pth(TR, 'D5')}."), ("Highest stress", f"This is the highest current of the period and the bus voltage at the same time. Wiring inductance adds ringing, which the model does not show. It must stay below 170 V (Part 4, step 10)."))}
{step(4, "Q1 is off: the choke feeds the bus", f"{V(ta,1)} to {V(q.T,1)} µs", TR, sB(), ("Choke current", pth(TR, "mains", "D1", "L1", "D5", "bus", "D4", "mains")), ("Bus current", f"{pth(LD, 'D5', 'LLC')}: {V(h['P400']/400,1)} A. {pth(CC, 'D5', 'C400')}: {V(q.ic1,1)} A at the start, {V(q.ic2,1)} A at the end."), ("Voltage", f"The polarity of L1 turns round. Mains and choke are in series: {V(q.voff+q.vB,0)} V + {V(-q.vB,0)} V = {V(q.voff,0)} V."), ("Slope", f"(V<sub>BUS</sub> + V<sub>D5</sub> + I × R − V<sub>RECT</sub>) / L = (400 + {V(vd,1)} + {V(im*h['R1'],1)} − {V(vr,0)}) V / {V(L_im*1e6,0)} µH = <b>{V(sb_h,3)} A/µs</b>. Model: {V(sb,3)} A/µs"), ("Result", f"The current falls back to {V(i1,1)} A. Then step 1 starts again."))}
<h4>Two balances that must close</h4>
{tab(["Balance", "State A", "State B", "Result"], [
 ["Volt-seconds of L1", f"+{V(q.vA,1)} V × {V(ta,2)} µs = +{V(q.vsA,0)} V µs", f"−{V(-q.vB,1)} V × {V(tb,2)} µs = −{V(-q.vsB,0)} V µs", f"The rest of {V(q.vsA+q.vsB,0)} V µs is the voltage of the copper: {V(h['R1']*1e3,1)} mΩ × {V(q.im,1)} A × {V(q.T,1)} µs = {V(Rdrop,0)} V µs. Closed."],
 ["Charge of C400", f"−{V(-q.qA,0)} µC", f"+{V(q.qB,0)} µC", f"+{V(q.qA+q.qB,0)} µC stay in C400. At the mains peak it is being charged. Over a whole mains cycle the mean current is {V(abs(iC_line),3)} A, practically zero."]], "")}
<h4>The switching edges in detail</h4>
{F(dr.edges_sketch(i1, i2, h['t_on']*1e9, h['t_off']*1e9, q.voff), "Both edges of Q1, drawn from the calculated times of step 7, not simulated. Current and voltage are drawn with equal shares of the time.")}
<h4>The same period at 230 V</h4>
{F(fig_period(P230, 8, False), "One switching period at the mains peak of 230 V. The current scale is smaller.")}
{tab(["At the mains peak", "85 V", "230 V", "Why"], [
 ["Q1 on, state A", f"{V(P85.ton,1)} µs", f"{V(P230.ton,1)} µs", "D = 1 − V<sub>pk</sub> / 400 V. A higher mains needs less boost"], ["Voltage of L1 in A", f"+{V(P85.vA,0)} V", f"+{V(P230.vA,0)} V", "The rectified mains"], ["Voltage of L1 in B", f"−{V(-P85.vB,0)} V", f"−{V(-P230.vB,0)} V", "Bus minus mains"],
 ["Choke current", f"{V(P85.i1,1)} to {V(P85.i2,1)} A", f"{V(P230.i1,1)} to {V(P230.i2,1)} A", "The same power at a higher voltage needs less current"], ["C400 receives in B", f"up to {V(P85.ic1,1)} A for {V(P85.toff,1)} µs", f"up to {V(P230.ic1,1)} A for {V(P230.toff,1)} µs", "Lower but longer pulses are easier for C400"]], "k")}
<h3 class="new">6.2 One mains cycle at 85 V</h3>
<p>Now 1300 switching periods in a row. Each point of these curves is the mean of one period, so states A and B are no longer visible. What matters is the power: the mains gives it in waves, the LLC takes a constant {V(h['P400'],0)} W, and C400 makes up the difference.</p>
{F(fig_line(), "One mains cycle at 85 V and full load. Pale lines at the choke: lowest and highest current in each switching period. C400: positive means charging.")}
{step(1, "Zero crossing", f"0 to {V(lim[0],1)} ms", dr.GREY, dr.state("idle", "C400 alone feeds the LLC", val=dict(iC="2.6 A", iO="2.6 A", q1="97 % on"), color=dr.GREY), ("Current path", pth(LD, "C400", "LLC", "C400")), ("Mains", f"Below {V(LN['v_ac'][at(lim[0])],0)} V the mains cannot drive a useful current through L1."), ("Control", "The duty cycle stands at its limit of 0.97. That is why the mains current has a small flat spot here. It is part of the 2.6 % distortion."), ("Bus", f"Falls fastest: {V(h['P400']/400,1)} A / 820 µF = {V(h['P400']/400/820e-6*1e-3,1)} V per ms."))}
{step(2, "Mains power below the load", f"{V(lim[0],1)} to {V(cross[0],1)} ms", LD, pw("At 1.5 ms", 1.5, False, LD), ("Inside each period", f"A: {pth(CH, 'L1 charges')}, B: {pth(TR, 'L1 feeds the bus')}, both with D1 and D4."), ("Power", f"At 1.5 ms the mains gives {V(LP[at(1.5)],0)} W. C400 adds {V(h['P400']-LB[at(1.5)],0)} W, so that the LLC gets its {V(h['P400'],0)} W. The small extra goes into losses, into L1 and into the filter capacitors, which are filling."), ("Control", f"The duty cycle falls from 0.97 to {V(LN['d'][at(cross[0])],2)}, because the mains voltage rises."), ("Bus", f"Still falls and reaches its lowest value, {V(Vmin,1)} V, at {V(tVmin,1)} ms. This is the moment when mains power and load are equal."))}
{step(3, "Mains power above the load", f"{V(cross[0],1)} to {V(cross[1],1)} ms", CC, pw("At 5 ms, the mains peak", 5, False, CC), ("Inside each period", f"The two states of story 6.1. In B, D5 feeds {pth(LD, 'the LLC')} and {pth(CC, 'C400')}."), ("Power", f"At the peak the mains gives {V(LP[at(5)],0)} W, twice the average. The LLC takes {V(h['P400'],0)} W, C400 stores {V(LB[at(5)]-h['P400'],0)} W, the rest is loss."), ("Control", f"The duty cycle is lowest at the peak, {V(LN['d'][at(5)],2)}. The choke current is highest, {V(m85['iLmax'],1)} A."), ("Bus", f"Rises from {V(Vmin,1)} V to {V(Vmax,1)} V. It passes 400 V about at the peak."))}
{step(4, "Mains power below the load again", f"{V(cross[1],1)} to {V(lim[1],1)} ms", LD, pw("At 8.5 ms", 8.5, False, LD), ("Inside each period", "As in step 2, with falling mains voltage."), ("Power", f"At 8.5 ms the mains gives {V(LP[at(8.5)],0)} W and C400 adds {V(h['P400']-LB[at(8.5)],0)} W. L1 and the filter capacitors give back what they stored before, which covers the losses."), ("Control", "The duty cycle rises back to 0.97."), ("Bus", f"Falls from its highest value of {V(Vmax,1)} V."))}
{step(5, "Negative half wave", "10 to 20 ms", TR, dr.state("off", "Q1 off, mains negative", True, dict(iL=f"{V(i2,1)} to {V(i1,1)} A", vL=f"{V(-q.vB,0)} V", iC=f"{V(q.ic1,0)} to {V(q.ic2,0)} A", iO="2.6 A", iM="18.1 A")), ("What changes", f"Mains voltage and mains current turn round. The bridge changes from D1 and D4 to {pth(TR, 'D2 and D3')}."), ("What stays", "L1, Q1, D5 and C400 see exactly the same as in steps 1 to 4."), ("Result", "Steps 1 to 4 run twice in each mains cycle. So the bus ripple has 100 Hz, twice the mains frequency."))}
<div class="box"><p><b>Why the bus ripple is {V(h['ripple100'],0)} V.</b> Between {V(cross[0],1)} and {V(cross[1],1)} ms the surplus of the mains is P / (2π × 50 Hz) = {V(h['P400'],0)} W / 314 per second = {V(E_sw,2)} J. C400 takes it: ΔV = {V(E_sw,2)} J / (820 µF × 400 V) = <b>{V(E_sw/(820e-6*400),1)} V</b>. The model shows {V(m85['ripple'],1)} V.</p></div>
<h3>6.3 Fault 1: the PWM output sticks on</h3>
<p>At the mains peak of 230 V the PWM signal stays on, for example because the software hangs. Only the hardware trip can help now.</p>
{F(fig_stuck(), "PWM stuck on at the mains peak of 230 V. RECT is the voltage behind the bridge.")}
{step(1, "Normal operation", "before 0 µs", LD, dr.state("off", "Q1 off, mains positive", False, dict(iL=f"{V(P230.i2,1)} to {V(P230.i1,1)} A", vL=f"{V(-P230.vB,0)} V", iC=f"up to {V(P230.ic1,1)} A", iO="2.6 A", iM="6.4 A"), LD), ("Current path", f"States A and B in turn. The choke current moves between {V(P230.i1,1)} and {V(P230.i2,1)} A."), ("Mains", "325 V peak, 6.4 A"))}
{step(2, "Q1 stays on", f"0 to {V(t26,0)} µs", CH, dr.state("stuck", "Gate stuck, choke current runs up", False, dict(iL="up to 26 A", vL="325 to 231 V", iC="2.6 A", iO="2.6 A", iF=f"{V(caps26,0)} A", iM=f"{V(i_mains26,0)} A")), ("Choke current", pth(CH, "mains", "D1", "L1", "Q1", "D4", "mains") + "<br>" + pth(FI, "filter capacitors", "L1", "Q1", "back")), ("Why two paths", f"The choke current rises fast. The mains cannot follow through L2, so C_IN, C_X1 and C_XD help. At 26 A the mains gives {V(i_mains26,0)} A and the capacitors {V(caps26,0)} A. They are drawn as one capacitor."), ("Voltage", f"The capacitors lose charge. RECT sinks from 325 V to {V(m['stuck']['v_at'],0)} V at the trip and {V(min(GS['v_rect'][gk(0):gk(60)]),0)} V shortly after. This slows the rise."), ("Bus", "D5 blocks. C400 alone feeds the LLC."))}
{step(3, "The trip acts", f"{V(t26,1)} to {V(ttr,1)} µs", "#b3261e", trip_svg, ("26 A reached", "The comparator on GND_P sees the current of Q1."), ("500 ns", "Comparator, latch and gate driver need this time. The software has no part in it."), ("Overshoot", f"{V(m['stuck']['v_at'],0)} V × 0.5 µs / {V(h['L_trip']*1e6,0)} µH = {V(m['stuck']['v_at']*.5/(h['L_trip']*1e6),2)} A. The highest current is {V(m['stuck']['imax'],1)} A."), ("At the same time", "The LLC stage stops too, because any trip stops every stage."))}
{step(4, "The choke empties into C400", f"{V(ttr,0)} to {V(t0L,0)} µs", TR, dr.state("trip", "Q1 off, LLC off", False, dict(iL=f"{V(m['stuck']['imax'],0)} to 0 A", iC="all of it", iM="up to 29 A")), ("Current path", pth(TR, "mains", "D1", "L1", "D5") + pth(CC, " → C400 → ") + pth(TR, "D4", "mains")), ("Bus", f"Rises by only {V(rise,1)} V, because C400 is large. The LLC takes nothing any more."), ("Mains side", f"L2 also holds energy. Its current goes on to {V(GS['i_ac'][km],0)} A and pushes RECT up to {V(m['stuck']['vrect_max'],0)} V. The bridge is rated for 600 V."), ("Why it takes so long", f"RECT is close to the bus voltage, so little voltage is left to bring the choke current down. At {V(t0L,0)} µs it is zero."))}
{step(5, "Everything is off", f"after {V(t0L,0)} µs", dr.GREY, dr.state("dead", "No current, latched"), ("Current path", "None. Only a small ringing between L2 and the filter capacitors dies out."), ("Voltage", f"C400 holds {V(GS['V400'][-1],0)} V. This voltage is dangerous for minutes."), ("Way back", "Only the reset button, after the cause has gone."))}
<h3>6.4 Fault 2: the load disappears</h3>
<p>At 230 V the LLC suddenly takes no power, for example because the 48 V side suddenly needs nothing.</p>
{F(fig_drop(), "The load drops to zero at 230 V. Command: power that the voltage loop asks from the mains. i_D5 is the mean of each switching period.")}
{step(1, "Normal operation", "before 0 ms", LD, pwd, ("Power", f"The loop asks for {V(LDt['P_cmd'][dk(-.3)],0)} W. That covers the LLC and the losses."), ("At this moment", f"C400 adds {V(h['P400']-LDt['i_D'][_k]*LDt['V400'][_k],0)} W. Most of the small extra from the mains charges the filter capacitors, because the mains voltage is rising."), ("Bus", f"{V(LDt['V400'][dk(0)],0)} V, near the bottom of its normal ripple."))}
{step(2, "The bus is charged", f"0 to {V(z1,1)} ms", CC, dr.state("rise", "Q1 off, no load, mains positive", False, dict(iC="all of i_D5", iL="up to 6.8 A"), CC), ("Current path", f"The choke still works. But the whole D5 current now goes {pth(CC, 'into C400')}."), ("Control", f"The voltage loop is slow on purpose, so that it does not distort the mains current. In {V(z1,1)} ms the command falls only from {V(LDt['P_cmd'][dk(0)],0)} W to {V(LDt['P_cmd'][dk(z1)],0)} W."), ("Bus", f"Rises from {V(LDt['V400'][dk(0)],0)} V to {V(LDt['V400'][dk(z1)],0)} V."))}
{step(3, "Zero crossing of the mains", f"{V(z1,1)} to {V(z2,1)} ms", dr.GREY, dr.state("dead", "Almost no power, no load", val=dict(q1="pulses")), ("Current path", "Almost none. The mains gives little power and nobody takes any."), ("Control", f"The command falls to {V(LDt['P_cmd'][dk(z2)],0)} W."), ("Bus", f"Stands still at {V(LDt['V400'][dk(8)],0)} V. Without a load nothing discharges C400."))}
{step(4, "The next half wave", f"{V(z2,1)} to {V(t430,1)} ms", CC, dr.state("rise", "Q1 off, no load, mains negative", True, dict(iC="all of i_D5", iL="up to 3 A"), CC), ("Current path", f"The same as step 2, now with D2 and D3."), ("Control", f"Less power than before, but still more than zero: {V(LDt['P_cmd'][dk(t430)],0)} W at the end."), ("Bus", f"Rises further and reaches 430 V after {V(t430,1)} ms."))}
{step(5, "Over-voltage trip", f"after {V(t430,1)} ms", "#b3261e", dr.state("dead", "Latched off", color="#b3261e"), ("What happens", "The second comparator switches Q1 off after 500 ns and latches."), ("Bus", f"The highest value was {V(m['drop']['Vmax'],2)} V. C400 is rated for 450 V."), ("Way back", "Reset button."), ("To improve", "A lost load should not end in a latched fault. Module 1.2/1.3 needs a fast reaction above about 410 V, for example no pulses until the bus is back at 405 V."))}

{part(7, "checks and sources")}
<p>Currents of the mains, Q1, D5 and C400 are RMS. Switching and core loss are left out, as in the model.</p>
{tab(["Quantity", "Simscape", "Hand or limit", "Allowed", "Result"], cmp_rows(), "read flow")}
<h3>Where the small differences come from</h3>
<ul><li>The model bus was not perfectly settled. It fell by {V(-m230['drift'],2)} V during the measured cycle at 230 V. That is {V(-m230['P_store'],1)} W given back by C400, and the loss check includes it.</li>
<li>The voltage behind the bridge ripples at 65 kHz. The hand calculation assumes a smooth sine, so the ripple of the choke differs by up to {V(abs(m230['dI']/h['cond']['230']['dIpk']-1)*100,0)} %.</li></ul>
<h3>Would the checks notice a mistake?</h3>
<p>I planted eight mistakes in the model, one at a time. Each was found.</p>
{tab(["Planted mistake", "Failed checks", "First check that noticed it"], [[x["what"], str(x["failed"]), unit_txt(x["which"])] for x in mut])}
<h3>What is not tested or only assumed</h3>
<ul><li>No hardware was built. Efficiency, temperatures and noise are calculated, not measured.</li><li>The switching loss is an estimate from gate charge. It can be wrong by a third or more. A measurement with the real layout decides.</li>
<li>The noise calculation uses ideal parts and covers only 195 kHz. Conducted noise needs a measurement on the finished device.</li><li>The air temperature, the insulating pads and the straight-line model of D5 are assumptions (marked “assumed S1” in the register).</li>
<li>The current loop at 4 kHz and the voltage loop come from PFC guide 8. Their stability margins with the falling choke inductance belong to module 1.2/1.3.</li><li>Inrush, surge, fuse, the shunt R_S and over-temperature are open until module 1.4.</li><li>Burst mode below 10 % load is not modelled.</li></ul>
<h3>From your app-notes library</h3>
{tab(["Number", "Title", "Use here"], [note("SLUA144", "Design steps of a boost PFC with average current control."), note("SLUA896", "Sizing for 85 to 270 V mains."), note("TIDA-010203", "PFC with a C2000 controller, for the next module."), note("SLUA618", "Gate resistors and switching times."), note("AN139", "Layout of the fast current loop.")])}
<h3>References</h3>
<ol class="refs">{"".join(f'<li>{a} <a href="{u}">{u}</a></li>' for a, u in REFS)}</ol>
<div class="box warn"><p><b>Safety.</b> The 400 V bus stores {V(0.5*p['C400']*400**2,0)} J and stays charged after the mains is unplugged. GND_P is connected to the mains. This is a paper and simulation design. Building it needs an isolated source, a discharge resistor, a voltage check before touching and a qualified person.</p></div>
"""
body = re.sub(r"(\d) (V|A|W|J|ms|µs|ns|µF|nF|pF|mΩ|kΩ|Ω|kHz|Hz|kW|mA|µH|mH|mm|°C|dB|%)(?![\w])", "\\1\u00a0\\2", body)
CSS = (HERE / "guide.css").read_text(encoding="utf-8") + """
h4 { font-size: 10.8pt; margin: 3mm 0 1mm; color: #143f78; break-after: avoid; } h3.new { break-before: page; margin-top: 0; }
h2 { color: #fff; border: 0; border-radius: 2mm; padding: 2mm 4mm; margin: 0 0 4mm; } h2:not(.new) { margin-top: 8mm; }
.p1 { background: #1f5fae; } .p2 { background: #6b3fa0; } .p3 { background: #00805d; } .p4 { background: #a86f00; } .p5 { background: #0b7a75; } .p6 { background: #cf4a00; } .p7 { background: #46525f; }
h3 { border-left: 1.6mm solid #1f5fae; padding-left: 2.4mm; } h3.st { border: 0; padding: 0; display: flex; align-items: center; break-inside: avoid; } h3.st span { background: #a86f00; color: #fff; border-radius: 1.2mm; padding: .5mm 2.2mm; margin-right: 2mm; }
th { background: #1f5fae; color: #fff; border-color: #1f5fae; } tbody tr:nth-child(even) td { background: #f4f8fd; } table.read th { background: #00805d; border-color: #00805d; } table.read tbody tr:nth-child(even) td { background: #f0f9f5; }
table.calc td { font-size: 9.8pt; padding: .6mm 1.1mm; } table.calc tbody tr:nth-child(even) td, table.calc tr td { background: none; } table.calc { background: #fffaf0; border-left: 1.2mm solid #e2b04a; } table.calc td:last-child b { color: #8a5200; background: #fdeecb; border-radius: 1mm; padding: .2mm 1.4mm; }
table.four { font-size: 9pt; line-height: 1.32; } table.four td, table.four th { padding: .52mm 2mm; } table.four td:not(:first-child), table.four th:not(:first-child) { text-align: right; } table.words td:nth-child(odd) { font-weight: 600; color: #143f78; white-space: nowrap; }
.chip { color: #fff; font-weight: 600; font-size: 8.8pt; border-radius: 1mm; padding: .2mm 1.6mm; white-space: nowrap; } .pth { font-weight: 600; } table.paths td:first-child { white-space: nowrap; }
.pair { display: grid; grid-template-columns: 1fr 1fr; gap: 3mm; margin-bottom: 3mm; }
.step { border: .4mm solid var(--c); border-radius: 2.4mm; margin: 0 0 3.4mm; break-inside: avoid; overflow: hidden; } .step .sh { background: var(--t); color: var(--c); padding: 1.4mm 3mm; display: flex; align-items: center; gap: 2.4mm; font-size: 11.4pt; border-bottom: .4mm solid var(--c); }
.step .no { background: var(--c); color: #fff; font-weight: 700; border-radius: 50%; min-width: 6.4mm; height: 6.4mm; display: inline-flex; align-items: center; justify-content: center; } .step .when { margin-left: auto; font-size: 9.6pt; color: #1c2430; }
.step .sb { display: grid; grid-template-columns: 47% 1fr; gap: 2mm; padding: 2mm; align-items: center; } .step svg { width: 100%; display: block; } .step table { margin: 0; font-size: 9.1pt; line-height: 1.36; } .step th, .step td { border: 0; border-bottom: .2mm solid #dde3ea; padding: 1mm 1.2mm; } .step tr:last-child > * { border-bottom: 0; }
.step th { background: none; color: var(--c); width: 21mm; } .step tbody tr:nth-child(even) td { background: none; }
table.mask { --x: 0; font-size: 9pt; } table.mask th { background: var(--c); border-color: var(--c); font-size: 10pt; } table.mask tbody tr:nth-child(even) td { background: var(--t); } table.mask td:nth-child(1) { width: 25mm; } table.mask td:nth-child(3) { width: 33mm; white-space: nowrap; } table.mask td:nth-child(4) { width: 32mm; }
@media screen { .step table, .step .sb table { display: table; } } @media screen and (max-width: 700px) { .step .sb, .pair { grid-template-columns: 1fr; } }
"""
html = f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>HBPS module 1.1: PFC power stage</title><style>{CSS}</style></head><body>{body}</body></html>"""
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else PRJ / "08_Study_and_Important_Notes"   # a folder as argument = test print
(OUT / "HTML").mkdir(exist_ok=True); (OUT / "PDF").mkdir(exist_ok=True)
out = OUT / f"HTML/{NAME}.html"; out.write_text(html, encoding="utf-8")
pdf = OUT / f"PDF/{NAME}.pdf"
with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
    new = Path(tmp) / "x.pdf"
    subprocess.run([str(EDGE), "--headless=new", "--disable-gpu", f"--user-data-dir={tmp}/u", "--no-pdf-header-footer", f"--print-to-pdf={new}", out.as_uri()], check=True, timeout=90, capture_output=True)
    pdf.write_bytes(new.read_bytes())
print("built", out.name, len(html) // 1024, "KB;", pdf.name, pdf.stat().st_size // 1024, "KB")
