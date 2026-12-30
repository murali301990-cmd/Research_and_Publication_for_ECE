"""Builds the guide of module 1.1, PFC power stage (HTML and PDF).

Numbers come from HBPS_Parameter_Register.csv, S1_1_hand.json (section1_power_stage.py) and the Simscape run
(model_results.json, traces/). Run:  python -X utf8 build_S1_1.py
"""
import base64, csv, json, math, re, subprocess, tempfile
from pathlib import Path
from draw import plot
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
RED, BLUE, GREEN, OCH, VIO, TEAL = "#b3261e", "#1f5fae", "#267a3e", "#b07600", "#6b3fa0", "#0b7a75"


def fig_line(wd=900, ph=112):
    d = trace("line_85V"); t = [(x - 0.02) * 1e3 for x in d["t"]]
    return plot("One mains cycle at 85 V, Simscape model", [
        dict(label="Mains", unit="V, A", lo=-135, hi=135, ticks=[-120, 0, 120], name_x=0.55, series=[(t, d["v_ac"], BLUE, "voltage"), (t, [5 * x for x in d["i_ac"]], RED, "current × 5")]),
        dict(label="Choke", unit="A", lo=0, hi=22, ticks=[0, 10, 20], name_x=0.43, series=[(t, d["i_L_hi"], "#e0a096", ""), (t, d["i_L_lo"], "#e0a096", ""), (t, d["i_L"], RED, "mean")]),
        dict(label="Duty cycle", lo=0.6, hi=1.02, ticks=[0.7, 0.8, 0.9, 1], h=ph * 0.8, series=[(t, d["d"], VIO, "")]),
        dict(label="400 V bus", unit="V", lo=392, hi=408, ticks=[395, 400, 405], series=[(t, d["V400"], GREEN, "")])], 0, 20, "Time (ms)", list(range(0, 21, 2)), w=wd, ph=ph)


def edges(d, t):
    r = []
    for k in range(1, len(t)):
        if (d["gate"][k] > 7) != (d["gate"][k - 1] > 7): r.append((t[k], d["gate"][k] > 7, k))
    return r


def sw(n):
    d = trace(n); t = [(x - 1625 / 65000) * 1e6 for x in d["t"]]; return d, t, edges(d, t)


def fig_sw(n, wd=900, ph=74, ihi=22, ilo=0, short=False):
    d, t, e = sw(n); T = 1e6 / 65000; a, b = -T, T
    on = [x for x in e if x[1]]; off = [x for x in e if not x[1]]; B = []
    for x, o, _ in e:
        nxt = min([y for y, q, _ in e if y > x + .01] + [b]); B.append((x, nxt, "bat" if o else "hot", "A" if o else "B"))
    if e[0][0] > a: B.insert(0, (a, e[0][0], "hot" if e[0][1] else "bat", "B" if e[0][1] else "A"))
    pn = [dict(label="Interval", h=28, lo=0, hi=1, bands=B),
          dict(label="Q1", unit="V", lo=-20, hi=450, ticks=[0, 200, 400], series=[(t, d["v_DS"], BLUE, "")]),
          dict(label="Choke", unit="A", lo=ilo, hi=ihi, ticks=[ilo, (ilo + ihi) // 2, ihi], series=[(t, d["i_L"], RED, "")]),
          dict(label="C400", unit="A", lo=-6, hi=ihi, ticks=[0, ihi], series=[(t, d["i_C"], GREEN, "")])]
    if short: del pn[3]
    return plot("Two switching periods, Simscape model", pn, a, b, "Time from the mains peak (µs)", [-15, -10, -5, 0, 5, 10, 15], w=wd, ph=ph)


def fig_stuck(wd=900, ph=84):
    d = trace("gate_stuck"); t = [(x - 0.025) * 1e6 for x in d["t"]]; t26 = m["stuck"]["t_26"]
    return plot("PWM output stuck on at the mains peak of 230 V, Simscape model", [
        dict(label="Interval", h=28, lo=0, hi=1, bands=[(-20, 0, "bus", "A"), (0, t26, "hot", "B"), (t26, 190, "bat", "D"), (190, 250, "ctl", "E")]),
        dict(label="Choke", unit="A", lo=0, hi=30, ticks=[0, 10, 20, 30], limits=[(26, "trip at 26 A")], series=[(t, d["i_L"], RED, "")]),
        dict(label="Bridge", unit="V", lo=200, hi=420, ticks=[200, 300, 400], h=ph * 1.05, series=[(t, d["v_rect"], BLUE, "")]),
        dict(label="400 V bus", unit="V", lo=399, hi=403.5, ticks=[400, 402], h=ph * 0.7, series=[(t, d["V400"], GREEN, "")])],
        -20, 250, "Time after the PWM output sticks (µs)", list(range(0, 251, 25)), marks=[(0, "sticks"), (t26, "C: trip")], w=wd, ph=ph)


def fig_drop(wd=900, ph=84):
    d = trace("load_drop"); t = [(x - 0.022) * 1e3 for x in d["t"]]; tr = m["drop"]["t_430"]
    return plot("Load drops to zero at 230 V, Simscape model", [
        dict(label="400 V bus", unit="V", lo=390, hi=440, ticks=[400, 420, 440], h=ph * 1.15, limits=[(430, "trip at 430 V")], series=[(t, d["V400"], GREEN, "")]),
        dict(label="Power command", unit="W", lo=0, hi=1150, ticks=[0, 500, 1000], series=[(t, d["P_cmd"], VIO, "")]),
        dict(label="Choke", unit="A", lo=0, hi=8, ticks=[0, 4, 8], series=[(t, d["i_L"], RED, "")])],
        -4, 19, "Time after the load drops (ms)", list(range(-4, 20, 2)), marks=[(0, "load drops"), (tr, "trip")], w=wd, ph=ph)


def fig_choke():
    q = h["curve"]
    return plot("Inductance of L1 against current", [dict(label="L1", unit="µH", lo=200, hi=460, ticks=[200, 300, 400], h=170, series=[(q["i"], q["L"], BLUE, "")], limits=[])],
                0, 40, "Choke current (A)", list(range(0, 41, 5)), marks=[(w["Ipk"], "mains peak"), (26, "trip")])


NAMES = [("bridge", "bridge", RED), ("q_cond", "Q1 conducting", BLUE), ("SW", "Q1 switching", "#5a93d6"), ("diode", "diode D5", GREEN), ("L1", "choke L1", OCH), ("filter", "filter chokes", VIO), ("cap", "bus capacitor", TEAL)]
split = lambda x: {**{k: x["P_" + k] for k in ("bridge", "q_cond", "diode", "filter", "cap")}, "SW": x["P_q_on"] + x["P_q_off"] + x["P_q_cap"], "L1": x["P_core"] + x["P_copper"]}
loss_fig = lambda: dr.losses([(f"{v} V", [(n, split(h["points"][str(v)])[k], c) for k, n, c in NAMES]) for v in (85, 230)])

# ---------------------------------------------------------------- numbers for the interval text
d, t, e = sw("switching_85V"); k_on = next(k for x, o, k in e if o and x < 0); k_off = next(k for x, o, k in e if not o and k > k_on); k_on2 = next(k for x, o, k in e if o and k > k_off)
ta, tb = t[k_off] - t[k_on], t[k_on2] - t[k_off]; i1, i2 = d["i_L"][k_on], d["i_L"][k_off]
vr = sum(d["v_rect"][k_on:k_off]) / (k_off - k_on); im = (i1 + i2) / 2; L_im = p["AL_pfc"] * p["N_pfc"] ** 2 * 0.01 / (0.01 + p["hf60_b"] * (p["N_pfc"] * im / p["le_pfc"] / 79.577) ** p["hf60_c"])
Rq = p["Rds_25"] * (1 + (p["Rds_ratio"] - 1) * 0.6); sa_h = (vr - im * (h["R1"] + Rq)) / L_im * 1e-6; sa = (i2 - i1) / ta
vd = p["V_f_sic"] + p["R_f_sic"] * im; sb_h = (400 + vd + im * h["R1"] - vr) / L_im * 1e-6; sb = (i2 - i1) / tb
d3, t3, e3 = sw("switching_230V"); on3 = [x for x, o, _ in e3 if o]; off3 = [x for x, o, _ in e3 if not o]; ton3 = min(x for x in off3 if x > on3[0]) - on3[0]
dd = trace("gate_stuck"); rise = max(dd["V400"]) - min(dd["V400"])
R_load = 0.1; P_l = h["P400"] * R_load / 0.97; I_l = P_l / 230; pf_l = I_l / math.hypot(I_l, h["I_x"])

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


def spread():
    big = lambda a, b: f'<div><b>{a}</b><span>{b}</span></div>'
    return f"""<section class="spread"><div class="pg left"><p class="run">Part 7: two-page spread</p>
<h2>How a boost stage draws a clean sine</h2><p class="lead">A rectifier with a capacitor takes its current from the mains in short, ugly pulses. The boost stage does better: 65 000 times a second it decides how much current may flow, so that the current follows the mains voltage.</p>
{fig(dr.circuit(), "From the mains socket to the 400 V bus. Follow it from left to right: filter, bridge, choke L1, switch Q1, diode D5, capacitor C400. Grey parts belong to a later module. Sensing points: 1 mains voltage, 2 choke current, 3 bus voltage.", "A")}
<div class="cols"><div><h3>Fill and empty</h3><p>While Q1 is on, the mains drives current into the choke and the capacitor alone feeds the load. When Q1 opens, the choke will not let its current stop. It pushes it through D5 into a bus that is higher than the mains. That is why a boost stage can turn 85 V into 400 V.</p></div>
<div><h3>Why the ripple is not a fault</h3><p>Single-phase power comes in waves: nothing at the zero crossing, twice the average at the peak. The load wants a steady {V(h['P400'],0)} W. C400 must absorb the difference, and its voltage moves by {V(h['ripple100'],0)} V, 100 times a second.</p></div></div>
<div class="nums">{big(f"{V(w['Ipk'],1)} A", "mains peak at 85 V")}{big(f"{V(m85['PF'],4)}", "power factor at 85 V")}{big(f"{V(w['eta']*100,1)} %", "calculated efficiency at 85 V")}{big("0.5 µs", "from over-current to off")}</div><div class="box"><p><b>Remember.</b> The choke current rises while Q1 is on and falls while it is off. Everything else in this stage follows from that.</p></div><p class="no">Module 1.1</p></div>
<div class="pg right"><p class="run r">Hybrid bench supply, Section 1</p>
{fig(fig_line(860, 76), "One mains cycle at 85 V and full load. The current follows the voltage. The pale lines show how far the choke current swings in each switching period.", "B")}
{fig(fig_sw("switching_85V", 860, 76, short=True), "Two switching periods at the mains peak. A: Q1 on, the current rises. B: Q1 off, it falls.", "C")}
{fig(dr.paths(), "The path of the current in the four states.", "D")}
</div></section>"""


pts = h["points"]
circ_img = base64.b64encode((HERE / "S1_1/simscape_circuit.svg").read_bytes()).decode()
body = f"""
<h1>Module 1.1: PFC power stage</h1>
<p class="sub">Section 1 of the 1 kW hybrid bench power supply, revision A</p>
<p>This module turns any mains voltage from 85 V to 265 V into a steady 400 V bus. It takes a sine-shaped current from the mains. You find here the calculation of every power part, a switching Simscape model that checks it, and the waveforms with an explanation of each interval. The control loops and the protection circuits are the next modules.</p>
<div class="box"><p><b>Main results.</b> The LLC stage needs <b>{V(h['P400'],0)} W</b> from the bus. At 85 V that means {V(w['Irms'])} A from the mains and up to {V(w['iLmax'])} A in the choke. The calculated efficiency is {V(w['eta']*100)} % at 85 V and {V(w2['eta']*100)} % at 230 V. In the model the power factor is above {math.floor(min(m85['PF'], m230['PF'])*1000)/1000} and the current distortion (THD) at most {V(max(m85['THD'], m230['THD']))} %. All {len(m['compare'])} comparisons passed. No hardware has been built or measured.</p></div>
{tab(["Part", "Contents"], [["1 Purpose and numbers", "Task, limits, points to decide"], ["2 Control and protection logic", "Flowchart 1, faults and the way back"], ["3 Circuit diagrams", "Full circuit, current paths"], ["4 Hand calculations", "Choke, switches, capacitor, filter, losses, stress"], ["5 Simscape model", "Circuit, mask script, how to run it"], ["6 Waveforms", "Mains cycle, switching period, two faults"], ["7 Two-page book spread", "Last sheet"], ["8 Checks and sources", "Model against hand values, planted mistakes, what is untested"]], "k")}

<h2>Part 1: purpose and numbers</h2>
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
 ["Mains sag", "Your flowchart latches a fault on a sag. Then every short dip would need the reset button, and the battery could not do its job.", "A sag stops the PFC without a latch. Over-voltage and over-current are latched."],
 ["Shorted transistor", "If Q1 itself fails as a short circuit, no trip can switch it off.", "Only the fuse F1 helps. It is chosen in module 1.4."],
 ["450 V bus capacitor", f"The bus reaches {V(m230['V_hi'],0)} V in normal operation, 90 % of the rating. A common rule asks for 80 %.", "Accepted here because the trip acts at 430 V. For long life use a 500 V type."],
 ["Heatsink connection", f"With one common-mode choke, only {V(h['C_par']*1e12,0)} pF may lie between the drain of Q1 and earth.", "Connect the metal under Q1 to GND_P and insulate it from the case."]], "flow")}
<div class="box ask"><p><b>Please confirm the sag rule.</b> It is the only place where I depart from a box of your Flowchart 1.</p></div>

<h2 class="new">Part 2: control and protection logic</h2>
{fig(dr.flow().replace("<svg ", '<svg style="width:84%;margin:auto" ', 1), "Flowchart 1 with all boxes of your prompt. The two green-blue boxes and the ways back are additions.", 1)}
<h3>Every fault and its way back</h3>
{tab(["Fault", "Who acts", "What happens", "Way back"], [
 ["Choke current above 26 A", "Tier 1, comparator on GND_P", "Q1 off within 500 ns, all stages stop, latched", "Reset button"],
 ["Bus above 430 V", "Tier 1, comparator on GND_P", "The same", "Reset button"],
 ["Mains below 75 V or above 275 V", "Tier 2, supervisor", "PFC stops, the battery takes the load", "By itself after 200 ms of good mains"],
 ["Bus below 350 V", "Tier 2, supervisor", "LLC stops", "By itself above 385 V"],
 ["Q1 shorted", "Fuse F1 (module 1.4)", "Mains disconnected, bus empties into the LLC", "Repair"],
 ["Heatsink too hot", "Not designed yet", "Planned for module 1.4", "Open"]], "flow")}
<p>The boxes for burst mode and for the grid measurement are add-ons 1B and 1C. They keep their place in the flowchart and are designed in module 1.5. The model of this module contains the two loops and both hardware trips.</p>

<h2 class="new">Part 3: the circuit</h2>
{fig(dr.circuit(), "The power stage with symbols after IEEE Std 315. GND_P is connected to the mains and must never be touched. PE is the protective earth. Grey parts are designed in module 1.4. Sensing points: 1 mains voltage, 2 choke current, 3 bus voltage.", 2)}
{tab(["Part", "Chosen", "Task"], [
 ["L3", "TDK B82726S2163N030, 2 × 2.2 mH, 16 A [8]", "Stops noise that runs in both lines in the same direction"], ["L2", f"{p['N_dm']:.0f} turns on Magnetics 58192A2 [6], {V(h['L2_pk']*1e6,0)} µH at the peak", "Stops the 65 kHz ripple of the choke"],
 ["C_X1, C_X2, C_XD", "1 µF, 1 µF, 2.2 µF, class X2 (type not chosen yet)", "Short path for the ripple; R_XD damps the filter"], ["C_Y", "2 × 10 nF, class Y2 (type not chosen yet)", "Return path for common-mode noise"],
 ["D1 to D4", "Vishay GSIB2560, 25 A, 600 V [3]", "Bridge rectifier"], ["L1", f"{p['N_pfc']:.0f} turns of 1.8 mm wire on Magnetics 58617A2 [5]", "Stores energy in every switching period"],
 ["Q1", "Infineon IPW60R040C7, 600 V, 40 mΩ [1]", "Switch"], ["D5", "Wolfspeed C6D10065A, 650 V, 10 A, silicon carbide [2]", "Diode without reverse recovery"], ["C400", "TDK B43547A5827M0, 820 µF, 450 V [4]", "Holds the bus between the power waves of the mains"]], "k")}
<p>The current is sensed in the source of Q1. In the middle of the on-time, where the MCU samples, this is the choke current. The model measures the choke current directly.</p>
<h3>Where the current flows</h3>
{fig(dr.paths(), "Thick red: the path of the choke current. Thick blue: C400 feeds the LLC alone.", 3)}

<h2>Part 4: hand calculations</h2>
<p>The hardest point is the lowest mains voltage, 85 V, at full load and at the peak of the sine. All steps use it unless stated.</p>
<h3>Step 1: power and mains current</h3>
{calc((S("P", "400"), f"{S('P', 'LLC')} / {S('η', 'LLC')}", "1000 W / 0.96", f"{V(h['P400'],0)} W"),
      (S("P", "in"), f"{S('P', '400')} + losses (step 7)", f"{V(h['P400'],1)} W + {V(w['loss'])} W", f"{V(w['Pin'],0)} W"),
      (S("I", "RMS"), f"{S('P', 'in')} / {S('V', 'RMS')}", f"{V(w['Pin'],0)} W / 85 V", f"{V(w['Irms'],2)} A"),
      (S("I", "pk"), f"√2 × {S('I', 'RMS')}", f"1.414 × {V(w['Irms'],2)} A", f"{V(w['Ipk'],2)} A"))}
<h3>Step 2: duty cycle at the mains peak</h3>
<p>While Q1 is on, the choke sees the mains. While it is off, it sees the mains minus the bus. In balance both areas are equal, which gives the duty cycle {S('D')}, the share of the period in which Q1 is on.</p>
{calc((S("V", "pk"), f"√2 × {S('V', 'RMS')}", "1.414 × 85 V", f"{V(R2*85,1)} V"), (S("D"), f"1 − {S('V', 'pk')} / {S('V', '400')}", f"1 − {V(R2*85,1)} V / 400 V", V(w['Dpk'], 3)))}
<h3>Step 3: choke L1</h3>
<p>The target is a ripple below 20 % of the peak current. The core is one High Flux 60 toroid with 62 mm outer diameter. The field {S('H')} in the core decides how much inductance is left. The datasheet fit [7] uses oersted; 1 Oe is 79.6 A/m.</p>
{calc((S("L", "0"), f"{S('A', 'L')} × {S('N')}²", "189 nH × 48²", f"{V(h['L0']*1e6,0)} µH"),
      (S("H"), f"{S('N')} × {S('I', 'pk')} / {S('l', 'e')}", f"48 × {V(w['Ipk'],1)} A / 0.144 m", f"{V(48*w['Ipk']/.144,0)} A/m = {V(48*w['Ipk']/.144/79.577,1)} Oe"),
      ("share left", f"0.01 / (0.01 + {S('b')} × {S('H')}<sup>c</sup>)", f"0.01 / (0.01 + 6.413 × 10<sup>−8</sup> × {V(48*w['Ipk']/.144/79.577,1)}<sup>2.291</sup>)", V(w['Lpk']/h['L0'], 3)),
      (S("L"), f"{S('L', '0')} × share", f"{V(h['L0']*1e6,0)} µH × {V(w['Lpk']/h['L0'],3)}", f"{V(w['Lpk']*1e6,0)} µH"),
      ("ripple", f"{S('V', 'pk')} × {S('D')} / ({S('L')} × {S('f')})", f"{V(R2*85,1)} V × {V(w['Dpk'],3)} / ({V(w['Lpk']*1e6,0)} µH × 65 kHz)", f"{V(w['dIpk'],2)} A"),
      (S("i", "max"), f"{S('I', 'pk')} + ripple / 2", f"{V(w['Ipk'],2)} A + {V(w['dIpk']/2,2)} A", f"{V(w['iLmax'],1)} A"))}
<p>The ripple is {V(w['dIpk']/w['Ipk']*100,0)} % of the peak. A core at the lower end of its 8 % tolerance still gives {V(h['L_low']*1e6,0)} µH.</p>
{fig(fig_choke(), "Inductance of L1. It falls smoothly, so the current cannot run away before the trip acts.", 4)}
<h4>Winding and heat of L1</h4>
{calc(("wire area", f"π / 4 × {S('d')}²", "0.785 × (1.8 mm)²", f"{V(h['Acu']*1e6,2)} mm²"), ("wire length", f"{S('N')} × length per turn", "48 × 89.4 mm", f"{V(h['l_wire'],2)} m"),
      (S("R", "100 °C"), f"{S('ρ')} × length / area", f"0.0227 Ω mm²/m × {V(h['l_wire'],2)} m / {V(h['Acu']*1e6,2)} mm²", f"{V(h['R1']*1e3,1)} mΩ"),
      ("copper loss", f"{S('R')} × {S('I', 'RMS')}² (with ripple)", f"{V(h['R1']*1e3,1)} mΩ × ({V(math.sqrt(w['P_copper']/h['R1']),2)} A)²", f"{V(w['P_copper'],1)} W"),
      ("warming", "(mW per cm²)<sup>0.833</sup> [7]", f"({V((w['P_copper']+w['P_core'])*1e3,0)} mW / {V(h['S_choke'],0)} cm²)<sup>0.833</sup>", f"{V(h['dT_choke'],0)} °C"))}
<p>The core loss is {V(w['P_core'],1)} W at 85 V and {V(w2['P_core'],1)} W at 230 V. Up to {h['one_layer']:.0f} turns fit in one layer, so 48 turns fit tightly. One layer keeps the start and the end of the winding apart. The current density is {V(h['J'],1)} A/mm², so the choke needs moving air. Extra copper loss of the 65 kHz ripple is not included.</p>
<h3>Step 4: trip level of the choke current</h3>
<p>The control may ask for 1200 W to refill the bus. This must not trip the hardware.</p>
{calc((S("i", "max,1200"), "steps 1 to 3 with 1200 W", "85 V, 1200 W", f"{V(h['p1200']['iLmax'],1)} A"), ("reserve", f"26 A / {S('i', 'max,1200')} − 1", f"26 A / {V(h['p1200']['iLmax'],1)} A − 1", f"{V((26/h['p1200']['iLmax']-1)*100,0)} %"),
      ("overshoot at 265 V", f"{S('V', 'pk')} × {S('t')} / {S('L', 'trip')}", f"374.8 V × 0.5 µs / {V(h['L_trip']*1e6,0)} µH", f"{V(h['over_265'],2)} A"))}
<h3>Step 5: currents in Q1, D5 and C400</h3>
<p>Q1 carries the choke current during {S('D')}, D5 during the rest. Averaged over a half cycle of the mains, with the small ripple left out of the formulas and included in the results:</p>
{calc((S("I", "Q1"), f"{S('I', 'pk')} × √(1/2 − 4 {S('V', 'pk')} / (3π {S('V', '400')}))", f"{V(w['Ipk'],2)} A × √(0.5 − 4 × 120.2 / (3π × 400))", f"{V(w['IQ'],2)} A RMS"),
      (S("I", "D5"), f"{S('I', 'pk')} × √(4 {S('V', 'pk')} / (3π {S('V', '400')}))", f"{V(w['Ipk'],2)} A × √(4 × 120.2 / (3π × 400))", f"{V(w['ID'],2)} A RMS"),
      (S("I", "bus"), f"{S('P', '400')} / {S('V', '400')}", f"{V(h['P400'],0)} W / 400 V", f"{V(h['P400']/400,2)} A"),
      (S("I", "C,100 Hz"), f"{S('I', 'bus')} / √2", f"{V(h['P400']/400,2)} A / 1.414", f"{V(w['Icap_lf'],2)} A RMS"),
      (S("I", "C,65 kHz"), f"√({S('I', 'D5')}² − {S('I', 'bus')}² − {S('I', 'C,100 Hz')}²)", f"√({V(w['ID'],2)}² − {V(h['P400']/400,2)}² − {V(w['Icap_lf'],2)}²)", f"{V(w['Icap_hf'],2)} A RMS"),
      (S("I", "C400"), "both together", f"√({V(w['Icap_lf'],2)}² + {V(w['Icap_hf'],2)}²)", f"{V(h['Icap'],2)} A RMS"))}
<h3>Step 6: ripple of the bus</h3>
{calc(("ripple", f"{S('P', '400')} / (2π {S('f', 'mains')} × {S('C')} × {S('V', '400')})", f"{V(h['P400'],0)} W / (2π × 50 Hz × 820 µF × 400 V)", f"{V(h['ripple100'],1)} V peak to peak"),)}
<p>The bus moves by about ±{V(h['ripple100']/2,1)} V around 400 V. This is the allowed ±5 V, with nothing in reserve. A capacitor at −20 % gives ±{V(h['ripple100_low']/2,1)} V. The LLC stage must therefore accept 393 to 407 V. Its limits of 350 V and 385 V leave room for that.</p>
<h3>Step 7: losses</h3>
<p>Each loss is calculated at 2000 points of the half cycle and averaged (<code>section1_power_stage.py</code>). The resistance of Q1 is the highest datasheet value at 25 °C, raised to the calculated temperature: {V(w['Rds']*1e3,0)} mΩ at {V(w['TjQ'],0)} °C.</p>
{calc(("bridge", f"2 × ({S('V', 'f')} × {S('I', 'av')} + {S('R', 'f')} × {S('I', 'RMS')}²)", f"2 × (0.66 V × {V(w['Iav'],2)} A + 16.7 mΩ × ({V(w['Irms'],2)} A)²)", f"{V(w['P_bridge'],1)} W"),
      ("Q1 conducting", f"{S('R', 'on')} × {S('I', 'Q1')}²", f"{V(w['Rds']*1e3,1)} mΩ × ({V(w['IQ'],2)} A)²", f"{V(w['P_q_cond'],1)} W"),
      ("Q1 on-time edge", f"{S('Q', 'sw')} × {S('R', 'g')} / ({S('V', 'drv')} − {S('V', 'pl')})", "44 nC × 5.5 Ω / (12 V − 5 V)", f"{V(h['t_on']*1e9,0)} ns"),
      ("Q1 off-time edge", f"{S('Q', 'sw')} × {S('R', 'g')} / {S('V', 'pl')}", "44 nC × 3 Ω / 5 V", f"{V(h['t_off']*1e9,0)} ns"),
      ("Q1 both edges", f"½ × {S('V', '400')} × {S('I')} × {S('t')} × {S('f')}, averaged", f"½ × 400 V × ({V(w['P_q_on']/(200*h['t_on']*65e3),1)} A × 35 ns + {V(w['P_q_off']/(200*h['t_off']*65e3),1)} A × 26 ns) × 65 kHz", f"{V(w['P_q_on']+w['P_q_off'],1)} W"),
      ("Q1 capacitances", f"({S('E', 'oss')} + {S('Q', 'c')} {S('V', '400')} − {S('E', 'c')}) × {S('f')}", "(12.6 + 13.6 − 5.2) µJ × 65 kHz", f"{V(w['P_q_cap'],1)} W"),
      ("D5", f"{S('V', 'f')} × {S('I', 'av')} + {S('R', 'f')} × {S('I', 'D5')}²", f"0.98 V × {V(w['IDav'],2)} A + 45 mΩ × ({V(w['ID'],2)} A)²", f"{V(w['P_diode'],1)} W"),
      ("filter chokes", f"{S('R')} × {S('I', 'RMS')}²", f"{V(h['Rf']*1e3,1)} mΩ × ({V(w['Irms'],2)} A)²", f"{V(w['P_filter'],1)} W"))}
{fig(loss_fig(), f"Losses at full load in watts. At 85 V the bridge alone takes {V(w['P_bridge']/w['loss']*100,0)} % of them.", 5)}
{tab(["Mains", "From the mains", "Losses", "Efficiency", "Mains current", "Highest choke current"], [[f"{v} V", f"{V(x['Pin'],0)} W", f"{V(x['loss'])} W", f"{V(x['eta']*100)} %", f"{V(x['Irms'],2)} A", f"{V(x['iLmax'],1)} A"] for v, x in pts.items()])}
<h3>Step 8: EMI filter</h3>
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
<h3>Step 9: heatsink</h3>
{calc(("heat", "Q1 + bridge + D5", f"{V(w['PQ'],1)} + {V(w['P_bridge'],1)} + {V(w['P_diode'],1)} W", f"{V(h['P_hs'],0)} W"), (S("R", "th"), "(80 °C − 50 °C) / heat", f"30 °C / {V(h['P_hs'],0)} W", f"{V(h['R_hs'],2)} °C/W"),
      ("Q1 inside", f"80 °C + {S('P')} × (0.55 + 0.5) °C/W", f"80 + {V(w['PQ'],1)} × 1.05", f"{V(w['TjQ'],0)} °C"), ("bridge inside", f"80 °C + {S('P')} × (1.0 + 0.2) °C/W", f"80 + {V(w['P_bridge'],1)} × 1.2", f"{V(h['Tj_bridge'],0)} °C"), ("D5 inside", f"80 °C + {S('P')} × (1.38 + 0.5) °C/W", f"80 + {V(w['P_diode'],1)} × 1.88", f"{V(h['Tj_diode'],0)} °C"))}
<p>{V(h['R_hs'],2)} °C/W needs a fan. The 50 °C air inside the case and the resistance of the insulating pads are assumptions.</p>
<h3>Step 10: every part against its rating</h3>
{tab(["Part", "Stress", "Rating", "Used", "Result"], [
 ["Q1 voltage", "430 V at the trip", "600 V", "72 %", "Good. Ringing must stay below 170 V"], ["Q1 temperature", f"{V(w['TjQ'],0)} °C", "150 °C", f"{V(w['TjQ']/1.5,0)} %", "Good"], ["Q1 current", f"{V(w['IQ'],1)} A RMS", "32 A at 100 °C", f"{V(w['IQ']/.32,0)} %", "Good"],
 ["D5 voltage", "430 V", "650 V", "66 %", "Good"], ["D5 current", f"{V(w['IDav'],1)} A average", "10 A", f"{V(w['IDav']*10,0)} %", "Good"],
 ["Bridge voltage", "389 V at 275 V mains", "600 V", "65 %", "Good. Surges: module 1.4"], ["Bridge current", f"{V(w['Iav'],1)} A average", "25 A at 98 °C case", f"{V(w['Iav']*4,0)} %", "Good"],
 ["C400 voltage", f"{V(m230['V_hi'],0)} V, 430 V at the trip", "450 V", "90 %, 96 %", "<b>Little reserve.</b> 500 V type for long life"], ["C400 ripple current", f"{V(h['Icap'],1)} A", "7.4 A at 85 °C, 100 Hz", f"{V(h['Icap']/7.37*100,0)} %", "Good, but the LLC adds its own ripple"],
 ["L1", f"{V(h['L_trip']/h['L0']*100,0)} % inductance left at 26 A", "no hard saturation", "", "Good"], ["L3 current", f"{V(w['Irms'],1)} A RMS", "16 A at 60 °C", f"{V(w['Irms']/.16,0)} %", "Good up to 60 °C air"]], "k")}

<h2 class="new">Part 5: the Simscape model</h2>
<p><code>HBPS_S1_PFC.slx</code> is built from nothing by <code>build_HBPS_S1_PFC.m</code>. It switches at 65 kHz like the real circuit. The choke has the falling inductance of step 3, and a trip takes 500 ns.</p>
<figure class="wide"><svg viewBox="0 0 862 320" role="img" aria-label="Simscape circuit, mains side"><defs><image id="simg" width="1916" height="583" href="data:image/svg+xml;base64,{circ_img}"/></defs><use href="#simg"/></svg>
<svg viewBox="729 0 1020 412" role="img" aria-label="Simscape circuit, boost side" style="margin-top:3mm"><use href="#simg"/></svg><figcaption><b>Figure 6.</b> The circuit inside the block PFC_Power_Stage, exported from Simulink. Above: mains side. Below: boost side; the capacitor C_in and the meter V_rect appear in both.</figcaption></figure>
{tab(["Area", "What is inside"], [["Circuit", "Mains, filter, bridge, choke, Q1, D5, C400, LLC as constant power load"], ["Digital_control", "Sampling in the middle of the on-time, <code>HBPS_S1_PFC_control.m</code> once per period, one period of delay, PWM"], ["Hardware_trip", "Two comparators, 500 ns delay, latch. A trip opens Q1 and stops the LLC"], ["Not included", "Switching loss, core loss, wiring inductance, common-mode noise, NTC, relay, fuse"]], "k")}
<h3>Run it</h3>
<ol><li>Open MATLAB in the folder <code>02_Simulations_and_Calculations/MATLAB_Simulink/HBPS_S1_PFC_Simscape</code>.</li><li>Run <code>build_HBPS_S1_PFC</code>.</li><li>Open <code>HBPS_S1_PFC.slx</code>, double-click <b>PFC_Power_Stage</b> and choose the case and the mains voltage.</li><li>Press <b>Run</b> and open the Scope. A run takes about ten seconds.</li><li>Run <code>HBPS_S1_check_model</code> for all four cases and the comparison in Part 8.</li></ol>
<h3>The mask</h3>
<p>The block has 34 settings. The part values come from <code>HBPS_Parameter_Register.csv</code>, so there is one place to change a number. The core of the script:</p>
<pre>m = Simulink.Mask.create(b);
m.addParameter('Type', 'popup', 'Name', 'scenario', 'Prompt', 'Case', 'TypeOptions', ...
    {{'Normal operation', 'Load drops to zero', 'Gate stuck on'}}, 'Evaluate', 'on');
m.Initialization = ...   % the choke curve is calculated from turns and core data
    'i_tab   = linspace(0, 60, 121);
     L_tab   = AL_pfc*N_pfc^2*0.01./(0.01 + hf60_b*(N_pfc*i_tab/le_pfc/79.577).^hf60_c);
     phi_tab = cumtrapz(i_tab, L_tab)/N_pfc;
     assert(V400_nom > sqrt(2)*Vac, ...)';</pre>
<p>The last line refuses a mains voltage whose peak lies above the bus, because a boost stage cannot work there.</p>

<h2>Part 6: waveforms, interval by interval</h2>
<h3>One mains cycle at 85 V</h3>
{fig(fig_line(), "One mains cycle at 85 V and full load. The current is drawn five times larger. Pale lines: lowest and highest choke current in each switching period.", 7)}
<ul><li><b>Zero crossing.</b> The mains gives no power. C400 feeds the LLC alone and the bus falls. The duty cycle is close to 1, because a small voltage needs a long time to drive current into the choke.</li>
<li><b>Mains peak.</b> The mains gives twice the average power. The surplus charges C400 and the bus rises. The duty cycle is at its lowest, {V(w['Dpk'],2)}.</li>
<li><b>In between.</b> The bus passes its mean value at the zero crossing and at the peak. So its ripple has 100 Hz, twice the mains frequency.</li></ul>
<h3>One switching period at the peak of 85 V</h3>
{fig(fig_sw("switching_85V"), "Two switching periods at the mains peak of 85 V.", 8)}
<p><b>A: Q1 on, {V(ta,1)} µs.</b> The drain of Q1 is almost at 0 V. The rectified mains lies across the choke and its current rises from {V(i1,1)} A to {V(i2,1)} A. D5 blocks. C400 gives {V(-min(d['i_C']),1)} A to the LLC.</p>
{calc(("slope", f"({S('V', 'rect')} − {S('I')} × {S('R')}) / {S('L')}", f"({V(vr,0)} V − {V(im,0)} A × {V((h['R1']+Rq)*1e3,0)} mΩ) / {V(L_im*1e6,0)} µH", f"{V(sa_h,3)} A/µs"),)}
<p>The model gives {V(sa,3)} A/µs.</p>
<p><b>B: Q1 off, {V(tb,1)} µs.</b> The choke drives its current through D5 into the bus. The drain of Q1 jumps to {V(max(d['v_DS']),0)} V, the bus voltage plus the drop of D5. The choke now sees the mains minus the bus, so its current falls. C400 receives up to {V(max(d['i_C']),1)} A.</p>
{calc(("slope", f"({S('V', '400')} + {S('V', 'D5')} + {S('I')} × {S('R')} − {S('V', 'rect')}) / {S('L')}", f"(400 + {V(vd,1)} + {V(im*h['R1'],1)} − {V(vr,0)}) V / {V(L_im*1e6,0)} µH", f"{V(sb_h,3)} A/µs"),)}
<p>The model gives {V(sb,3)} A/µs.</p>
<h3>The same at the peak of 230 V</h3>
{fig(fig_sw("switching_230V", ihi=8), "Two switching periods at the mains peak of 230 V. Note the smaller current scale.", 9)}
<p>The choke now sees 325 V while Q1 is on, so the current rises faster. Q1 is on for only {V(ton3,1)} µs, against {V(ta,1)} µs at 85 V.</p>
<h3>Fault 1: the PWM output sticks on</h3>
{fig(fig_stuck(), "At the mains peak of 230 V the PWM signal stays on. Bridge: voltage behind the bridge rectifier.", 10)}
<ul><li><b>A.</b> Normal operation at {V(6.4,1)} A.</li><li><b>B.</b> Q1 stays on and the choke current rises for {V(m['stuck']['t_26'],0)} µs to 26 A. The mains cannot follow through the filter choke that fast, so the filter capacitors give most of the current. The voltage behind the bridge sinks from 325 V to {V(m['stuck']['v_at'],0)} V. This slows the rise.</li>
<li><b>C.</b> The comparator, the latch and the driver need 0.5 µs. The current reaches {V(m['stuck']['imax'],1)} A.</li><li><b>D.</b> Q1 is off. The choke empties through D5 into C400, and the bus rises by only {V(rise,1)} V. The filter chokes also hold energy. They push the voltage behind the bridge up to {V(m['stuck']['vrect_max'],0)} V.</li><li><b>E.</b> No current flows. The trip stays latched until the reset.</li></ul>
<h3>Fault 2: the load disappears</h3>
{fig(fig_drop(), "At 230 V the LLC stops taking power, for example after a trip of its own.", 11)}
<p>The voltage loop is slow on purpose, so that it does not distort the mains current. The bus rises and the power command falls, but not fast enough. After {V(m['drop']['t_430'],1)} ms the bus reaches 430 V and the hardware trips. The highest value was {V(m['drop']['Vmax'],2)} V.</p>
<div class="box ask"><p><b>For the control module.</b> A sudden loss of the full load should not end in a latched fault. The loop needs a fast reaction above about 410 V, for example stopping the pulses until the bus is back at 405 V. This belongs to module 1.2/1.3.</p></div>

<h2 class="new">Part 8: checks and sources</h2>
<p>Currents of the mains, Q1, D5 and C400 are RMS. Switching and core loss are left out, as in the model.</p>
{tab(["Quantity", "Simscape", "Hand or limit", "Allowed", "Result"], cmp_rows(), "read flow")}
<h3>Where the small differences come from</h3>
<ul><li>The model bus was not perfectly settled. It fell by {V(-m230['drift'],2)} V during the measured cycle at 230 V. That is {V(-m230['P_store'],1)} W given back by C400, and the loss check includes it.</li>
<li>The voltage behind the bridge ripples at 65 kHz. The hand calculation assumes a smooth sine, so the ripple of the choke differs by up to {V(abs(m230['dI']/h['cond']['230']['dIpk']-1)*100,0)} %.</li></ul>
<h3>Would the checks notice a mistake?</h3>
<p>I planted eight mistakes in the model, one at a time. Each was found.</p>
{tab(["Planted mistake", "Failed checks"], [[x["what"], str(x["failed"])] for x in mut])}
<h3>What is not tested or only assumed</h3>
<ul><li>No hardware was built. Efficiency, temperatures and noise are calculated, not measured.</li><li>The switching loss is an estimate from gate charge. It can be wrong by a third or more. A measurement with the real layout decides.</li>
<li>The noise calculation uses ideal parts and covers only 195 kHz. Conducted noise needs a measurement on the finished device.</li><li>The air temperature, the insulating pads and the straight-line model of D5 are assumptions (marked “assumed S1” in the register).</li>
<li>The current loop at 4 kHz and the voltage loop come from PFC guide 8. Their stability margins with the falling choke inductance belong to module 1.2/1.3.</li><li>Inrush, surge, fuse and over-temperature are open until module 1.4.</li><li>Burst mode below 10 % load is not modelled.</li></ul>
<h3>From your app-notes library</h3>
{tab(["Number", "Title", "Use here"], [note("SLUA144", "Design steps of a boost PFC with average current control."), note("SLUA896", "Sizing for 85 to 270 V mains."), note("TIDA-010203", "PFC with a C2000 controller, for the next module."), note("SLUA618", "Gate resistors and switching times."), note("AN139", "Layout of the fast current loop.")])}
<h3>References</h3>
<ol class="refs">{"".join(f'<li>{a} <a href="{u}">{u}</a></li>' for a, u in REFS)}</ol>
<div class="box warn"><p><b>Safety.</b> The 400 V bus stores {V(0.5*p['C400']*400**2,0)} J and stays charged after the mains is unplugged. GND_P is connected to the mains. This is a paper and simulation design. Building it needs an isolated source, a discharge resistor, a voltage check before touching and a qualified person.</p></div>
{spread()}
"""
body = re.sub(r"(\d) (V|A|W|J|ms|µs|ns|µF|nF|pF|mΩ|kΩ|Ω|kHz|Hz|kW|mA|µH|mH|mm|°C|dB|%)(?![\w])", "\\1\u00a0\\2", body)
CSS = (HERE / "guide.css").read_text(encoding="utf-8") + "\nh4 { font-size: 10.8pt; margin: 3mm 0 1mm; color: #143f78; break-after: avoid; } table.calc td { font-size: 9.8pt; padding: .6mm 1.1mm; } figure.wide { margin: 4mm 0; }\n"
html = f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>HBPS module 1.1: PFC power stage</title><style>{CSS}</style></head><body>{body}</body></html>"""
out = PRJ / f"08_Study_and_Important_Notes/HTML/{NAME}.html"; out.write_text(html, encoding="utf-8")
pdf = PRJ / f"08_Study_and_Important_Notes/PDF/{NAME}.pdf"
with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
    new = Path(tmp) / "x.pdf"
    subprocess.run([str(EDGE), "--headless=new", "--disable-gpu", f"--user-data-dir={tmp}/u", "--no-pdf-header-footer", f"--print-to-pdf={new}", out.as_uri()], check=True, timeout=90, capture_output=True)
    pdf.write_bytes(new.read_bytes())
print("built", out.name, len(html) // 1024, "KB;", pdf.name, pdf.stat().st_size // 1024, "KB")
