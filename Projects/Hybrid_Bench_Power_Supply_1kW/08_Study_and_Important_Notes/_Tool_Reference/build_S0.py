"""Builds the Section 0 guide (HTML and PDF).

Every number comes from 00_Project_Management/HBPS_Parameter_Register.csv, from the MATLAB run
(results.json, traces/) or is calculated here. Run:  python -X utf8 build_S0.py
"""
import csv, json, math, subprocess, tempfile
from pathlib import Path
from draw import Pic, plot, KIND, INK
import symbols

HERE = Path(__file__).resolve().parent
PRJ = HERE.parents[1]
SIM = PRJ / "02_Simulations_and_Calculations/MATLAB_Simulink/HBPS_S0_Sequencing"
LIB = PRJ.parent / "Power_Electronics_App_Notes_Library/01_Datasheets_and_References/App_Notes_Library/data/app_notes.csv"
EDGE = Path("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe")
NAME = "HBPS_S0_System_Overview_RevA"

REG = list(csv.DictReader(open(PRJ / "00_Project_Management/HBPS_Parameter_Register.csv", encoding="utf-8")))
p = {r["symbol"]: float(r["value"]) for r in REG}
r = json.loads((SIM / "results.json").read_text(encoding="utf-8"))
MDL = SIM.parent / "HBPS_S0_Simscape"
m = json.loads((MDL / "model_results.json").read_text(encoding="utf-8"))
iv = m["iv"]
assert m["all_ok"], "the Simscape model does not agree with the script"
lib = {x["serial_number"]: x for x in csv.DictReader(open(LIB, encoding="utf-8-sig"))}


def trace(n):
    rows = list(csv.DictReader(open(SIM / "traces" / f"{n}.csv", encoding="utf-8")))
    return {k: [float(x[k]) for x in rows] for k in rows[0]}


# ---------------------------------------------------------------- calculations
bench_in = p["P_bench"] / p["eta_bench"]
aux_out = 2 * p["V_ana"] * p["I_ana"] + p["V_log"] * p["I_log"]
aux_in = aux_out / p["eta_aux"]
pd_in = p["P_pd"] / p["eta_pd"]
P48 = bench_in + aux_in + pd_in
surplus = p["P_LLC"] - P48
P400 = p["P_LLC"] / p["eta_LLC"]
Pac = P400 / p["eta_PFC"]
Iac = Pac / (p["Vac_min"] * p["PF"])
P400_load = P48 / p["eta_LLC"]
E_hold = 0.5 * p["C400"] * (p["V400_nom"] ** 2 - p["V400_off"] ** 2)
t_hold = E_hold / P400_load
I_ups = P48 / p["V48_ups"]
C_ups = I_ups * p["t_ups_max"] / (p["V48_ups"] - p["V48_on"])
I_pack = P48 / p["Vpack_nom"]
I_pack_low = P48 / p["Vpack_min"]
I_surge = (p["Vpack_rest"] - p["V48_ups"]) / p["R_pack_path"]
I_surge_max = (p["Vpack_max"] - p["V48_ups"]) / p["R_pack_path"]
I_free = p["I_pack_lim"] - I_ups
V_wire = p["I_pack_lim"] * p["R_pack_path"]
V_fet = p["Vpack_max"] - p["V48_ups"] - V_wire
t_rise48 = p["C48"] * V_fet / I_free
E_fet = 0.5 * V_fet * p["I_pack_lim"] * t_rise48
# interval by interval, by hand
V48_grid = 48.0
for _ in range(20): V48_grid = 48 - p["R_llc_path"] * P48 / V48_grid
I48_grid = P48 / V48_grid
Csum = p["C_LLC"] + p["C48"]
V_c = (V48_grid + p["V48_ups"]) / 2
sl_c = P48 / V_c / Csum / 1e3
t_c = (V48_grid - p["V48_ups"]) / sl_c
V_d = p["V48_ups"] - I_ups * p["t_ups_act"] / Csum
V_e = p["Vpack_rest"] - V_wire
sl_e = (p["I_pack_lim"] - P48 / ((V_d + V_e) / 2)) / p["C48"] / 1e3
t_e = (V_e - V_d) / sl_e * 1e3
tau_f = (p["R_pack_path"] + 1e-3) * p["C48"] * 1e6
V_g = 52.0
for _ in range(20): V_g = p["Vpack_rest"] - p["R_pack_path"] * P48 / V_g
I_g = P48 / V_g
V_h = V48_grid - I48_grid / 20
V_diode = p["V400_on"] / math.sqrt(2)
T = 1 / p["f_sw"]
d_min = 1 - p["Vac_max"] * math.sqrt(2) / p["V400_nom"]
t_on = d_min * T
assert abs(P48 - r["P_load"]) < 0.1
assert abs(r["i_pack_peak"] - p["I_pack_lim"]) < 0.01
trip = [("Leading-edge blanking", p["t_leb"] * 1e9, "Project choice"), ("Current-sense filter", 50, "Allowance"),
        ("Comparator TLV3501", 10, "Datasheet maximum at 5 mV overdrive, 25 °C [1]"), ("Logic latch and gate", 15, "Allowance"),
        ("Digital isolator, for stages on the other side", 15, "Allowance"), ("<code>FAULT_N</code> line falls", 10, "Calculated in part 0.4"),
        ("Isolated gate driver", 40, "Allowance"), ("Transistor switches off", 60, "Allowance")]
t_trip = sum(x[1] for x in trip)
t_trip_2us = t_trip - p["t_leb"] * 1e9 + 2000
assert t_trip < p["t_trip_max"] * 1e9
Rpu, Rpd, nrx, Cl, Ron = 2200, 100e3, 6, 200e-12, 30
Rp = Rpd / nrx
V_hi = 3.3 * Rp / (Rp + Rpu)
Rth = Rp * Rpu / (Rp + Rpu)
t_fall = Ron * Cl * math.log(V_hi / 0.8) * 1e9
t_rise = Rth * Cl * math.log(V_hi / (V_hi - 2.0)) * 1e6
H48 = 3.3 / 75
H400 = 3.3 / 500
code = lambda v, H: round(v * H / 3.3 * 4095)
RIP = 5  # largest 100 Hz ripple of the 400 V bus either way, from guide 8 (395.4 to 405.8 V)

# ---------------------------------------------------------------- drawings
def fig_power():
    g = Pic(900, 474, "Power flow from the mains to the bench, auxiliary and USB outputs")
    g.raw('<path d="M349 16 V436" stroke="#b3261e" stroke-width="2.4" stroke-dasharray="10 6"/>')
    g.text(343, 462, "mains side", 14, "end", "#b3261e", True); g.text(355, 462, "safe side, 3 kV isolation", 14, "start", "#1f5fae", True)
    g.box(8, 62, 88, 66, ["*Mains", "85 to 265 V"], "hot"); g.box(134, 52, 112, 86, ["*Stage 1", "PFC boost", "65 kHz"], "hot")
    g.box(290, 52, 118, 86, ["*Stage 2", "LLC, 1 kW", "100 to 250 kHz"], "bus"); g.box(462, 62, 104, 66, ["*Ideal diode", "LLC side"], "new")
    g.line([(96, 95), (134, 95)]); g.line([(246, 95), (290, 95)]); g.text(268, 40, "400 V", 15, color="#b3261e", bold=True)
    g.line([(408, 95), (462, 95)]); g.text(435, 84, "V_LLC", 13.5, color="#1f5fae", bold=True); g.line([(566, 95), (632, 95)])
    g.raw('<rect x="632" y="30" width="9" height="330" rx="3" fill="#1f5fae"/>'); g.text(636, 21, "48 V bus (V48)", 15, color="#1f5fae", bold=True)
    for y, h, t in [(38, 78, ["*Stage 4, bench", "0 to 60 V, 0 to 20 A", "600 W"]), (134, 58, ["*Stage 5, analog", "±15 V, 1.5 A"]),
                    (208, 58, ["*Stage 5, logic", "5 V and 3.3 V, 5 A"]), (282, 58, ["*Stage 5, USB-C", "5 to 20 V, 100 W"])]:
        g.box(706, y, 186, h, t, "out"); g.line([(641, y + h / 2), (706, y + h / 2)])
    g.box(372, 188, 104, 142, ["*Stage 3", "16S pack", "40 to 58.4 V", "10 to 20 Ah"], "bat")
    g.box(506, 188, 104, 56, ["*Charger", "both ways"], "bat"); g.box(506, 274, 104, 56, ["*Discharge", "switch"], "new")
    g.line([(476, 216), (506, 216)], tail=True); g.line([(610, 216), (632, 216)], tail=True)
    g.line([(476, 302), (506, 302)]); g.line([(610, 302), (632, 302)])
    g.box(372, 372, 238, 54, ["*Controller (MCU)", "on the 48 V bus ground"], "ctl"); g.box(100, 372, 214, 54, ["*Isolated sensing and drive", "for stages 1 and 2"], "ctl")
    g.line([(314, 399), (372, 399)], tail=True); g.line([(190, 372), (190, 138)], dash="5 4"); g.line([(308, 372), (308, 138)], dash="5 4")
    g.line([(558, 372), (558, 330)], dash="5 4")
    return g.svg()


def fig_time():
    g = Pic(900, 392, "The four tiers on one time axis")
    X = lambda t: 150 + (math.log10(t) + 7) * 91.5
    for k in range(-7, 2):
        x = X(10 ** k); g.raw(f'<path d="M{x:.1f} 14 V340" stroke="#dde3ea" stroke-width="1"/>')
        g.text(x, 360, {-7: "100 ns", -6: "1 µs", -5: "10 µs", -4: "100 µs", -3: "1 ms", -2: "10 ms", -1: "100 ms", 0: "1 s", 1: "10 s"}[k], 13, color="#46525f")
    g.text(520, 384, "Time (each step to the right is ten times longer)", 14)
    rows = [("Tier 1", "hardware", "bad", 14), ("Tier 3", "fast control", "bus", 96), ("Tier 2", "supervisor", "ctl", 178), ("Tier 4", "lab functions", "out", 260)]
    for a, b, kind, y in rows:
        g.box(6, y + 6, 122, 62, ["*" + a, b], kind)
    def ev(t1, t2, y, s, kind, side="r"):
        f, l = KIND[kind]; a, b = X(t1), X(t2)
        if t1 == t2: a, b = a - 4, b + 4
        g.raw(f'<rect x="{a:.1f}" y="{y}" width="{b-a:.1f}" height="16" rx="3" fill="{l}"/>')
        g.text(b + 7 if side == "r" else a - 7, y + 13, s, 13.5, "start" if side == "r" else "end", halo=True)
    ev(p["t_leb"], p["t_trip_max"], 24, "trip: blanking 0.15 µs, all off within 0.5 µs", "bad"); ev(p["t_ups_act"], p["t_ups_max"], 52, "battery switch closes, 10 µs at most", "bad")
    ev(T, T, 106, "current loops, every 15.38 µs", "bus"); ev(10 * T, 10 * T, 134, "voltage loops, every 153.8 µs", "bus")
    ev(1e-3, 1e-3, 188, "supervisor runs every 1 ms", "ctl"); ev(p["t_ac_lost"], t_hold, 216, "mains lost (10 ms), bus runs down (18 ms)", "ctl")
    ev(1e-3, 9.5, 284, "eFuse, sequences, metering: 1 ms and slower", "out", "l"); ev(p["t_return"], p["t_return"], 188, "back to grid: 2 s", "ctl", "l")
    return g.svg()


def fig_flow():
    g = Pic(900, 850, "Flowchart 0: power sequencing, source choice and lockout")
    N = "#0b7a75"
    g.box(325, 12, 210, 46, ["*Enable aux bias"], "ctl"); g.diamond(430, 124, 196, 84, ["*Is AC valid?"])
    g.box(70, 100, 200, 48, ["*Stage 1: PFC soft-start"], "hot"); g.box(70, 216, 200, 48, ["*Stage 2: LLC start"], "bus")
    g.diamond(690, 124, 216, 84, ["*Battery healthy?"]); g.box(325, 312, 210, 58, ["*Stage 3: OR-ing", "grid or battery feeds V48"], "bat")
    g.box(200, 424, 190, 48, ["*Stage 4: bench"], "out"); g.box(470, 424, 190, 48, ["*Stage 5: aux rails"], "out")
    g.diamond(430, 556, 230, 90, ["*Any hardware", "*fault?"]); g.diamond(430, 700, 230, 90, ["*Has the source", "*changed?"], "new")
    g.box(690, 522, 190, 68, ["*System fault lockout", "everything off"], "bad")
    g.line([(430, 58), (430, 82)]); g.line([(332, 124), (270, 124)]); g.text(301, 114, "yes", 14, halo=True)
    g.line([(528, 124), (582, 124)]); g.text(555, 114, "no", 14, halo=True)
    g.line([(170, 148), (170, 216)]); g.text(180, 187, "V400 > 385 V", 14, "start", halo=True)
    g.line([(170, 264), (170, 341), (325, 341)]); g.text(180, 300, "V_LLC > 44 V", 14, "start", halo=True)
    g.line([(690, 166), (690, 341), (535, 341)]); g.text(700, 230, "yes: battery mode", 14, "start", halo=True)
    g.line([(798, 124), (845, 124), (845, 522)]); g.text(838, 114, "no", 14, halo=True)
    g.line([(385, 370), (385, 398), (295, 398), (295, 424)]); g.line([(475, 370), (475, 398), (565, 398), (565, 424)])
    g.line([(295, 472), (295, 492), (430, 492), (430, 511)]); g.line([(565, 472), (565, 492), (430, 492)], head=False)
    g.line([(545, 556), (690, 556)]); g.text(617, 546, "yes", 14, halo=True); g.line([(430, 601), (430, 655)]); g.text(440, 633, "no", 14, "start", halo=True)
    g.line([(315, 700), (245, 700), (245, 472)], N); g.text(280, 690, "no", 14, halo=True)
    g.line([(545, 700), (668, 700), (668, 360), (535, 360)], N); g.text(676, 690, "mains lost and V48 < 46 V:", 14, "start", N, halo=True); g.text(676, 709, "hardware closes the battery switch", 14, "start", N, halo=True)
    g.line([(430, 745), (430, 790), (30, 790), (30, 124), (70, 124)], N); g.text(440, 782, "mains back: start stages 1 and 2 again, battery holds the load for 2 s", 14, "start", N, halo=True)
    g.line([(878, 522), (878, 35), (535, 35)], N); g.text(868, 60, "hardware fault: reset button", 14, "end", N, halo=True); g.text(868, 27, "no source: when the mains returns", 14, "end", N, halo=True)
    g.text(20, 836, "Green-blue lines and the green-blue diamond are additions to your Flowchart 0.", 14, "start", N, True)
    return g.svg()


def gate(g, x, y, h, name, kind):
    f, l = KIND[kind]
    g.raw(f'<path d="M{x} {y} H{x+34} A{h/2} {h/2} 0 0 1 {x+34} {y+h} H{x} Z" fill="{f}" stroke="{l}" stroke-width="1.8"/>')
    g.text(x + 30, y + h / 2 + 5, "&", 17, bold=True)
    g.line([(x + 34 + h / 2, y + h / 2), (x + 160, y + h / 2)]); g.box(x + 160, y + h / 2 - 23, 134, 46, ["*" + name], kind)


def fig_chain():
    g = Pic(900, 560, "The FAULT_N line and the enable chain")
    red = "#b3261e"
    src = [("PFC over-current", "hot"), ("400 V too high", "hot"), ("LLC over-current", "bus"), ("V48 > 62 V", "bus"), ("BMS cell or short", "bat"), ("Bench V too high", "out")]
    for i, (s, k) in enumerate(src):
        x = 98 + i * 134; g.box(x, 14, 124, 42, [s], k, 13.5); c = x + 62; g.dot(c - 12, 118, red)
        g.raw(f'<path d="M{c} 56 V70 M{c-13} 70 H{c+13} M{c-15} 76 H{c-8} M{c-4} 76 H{c+4} M{c+8} 76 H{c+15} M{c-12} 76 V118 M{c+12} 76 V92 M{c+4} 92 H{c+20} M{c+7} 96 H{c+17} M{c+10} 100 H{c+14}" fill="none" stroke="{INK}" stroke-width="1.7"/>')
    g.line([(50, 118), (884, 118)], red, 3, head=False); g.text(884, 139, "FAULT_N: any one of the six pulls this line low", 14, "end", red, True)
    g.raw('<path d="M50 36 V54 l7 3 l-14 6 l14 6 l-14 6 l14 6 l-14 6 l7 3 V118" fill="none" stroke="#1c2430" stroke-width="1.7"/>')
    g.text(50, 28, "3.3 V", 13.5); g.text(36, 81, "2.2 k", 13, "end")
    g.line([(50, 118), (50, 146)], red); g.box(8, 146, 84, 50, ["*Latch", "74LVC"], "bad"); g.text(100, 164, "stays set until the reset", 13.5, "start"); g.text(100, 181, "button is pressed", 13.5, "start")
    g.line([(50, 196), (50, 534)], red, 2.4, head=False); g.text(58, 226, "OK (no fault latched)", 13.5, "start", red, halo=True)
    ys = [238, 352, 466]
    rows = [("PFC_EN", "hot", ["AC between 75 and 275 V", "aux bias good"]), ("LLC_EN", "bus", ["V400: on above 385 V, off below 350 V", "supervisor: start the LLC"]),
            ("OUT_EN", "out", ["V48: on above 44 V, off below 40 V", "supervisor: outputs on"])]
    for (n, k, ins), y in zip(rows, ys):
        gate(g, 520, y, 84, n, k); g.dot(50, y + 68, red); g.line([(50, y + 68), (520, y + 68)], red)
        for j, s in enumerate(ins):
            yy = y + 16 + 26 * j; g.text(438, yy + 5, s, 14, "end"); g.line([(446, yy), (520, yy)])
    for a, b, s in [(ys[0], ys[1], "400 V rises"), (ys[1], ys[2], "48 V rises")]:
        g.line([(747, a + 65), (747, b + 19)], "#4a5765", 1.6, "5 4"); g.text(757, (a + b) / 2 + 46, s, 13.5, "start", "#4a5765")
    return g.svg()


def mtrace(n):
    rows = list(csv.DictReader(open(MDL / "traces" / f"{n}.csv", encoding="utf-8")))
    return {k: [float(x[k]) for x in rows] for k in rows[0]}


def fig_iv1(w=900, ph=118, short=False):
    a, b = mtrace("model_mains_loss"), mtrace("model_switch_over"); lo, hi = b["t"][0], b["t"][-1]
    d = {k: [v for v, x in zip(a[k], a["t"]) if x < lo] + b[k] + [v for v, x in zip(a[k], a["t"]) if x > hi] for k in a}  # fine points round the switch-over
    t = [(x - 1.5) * 1e3 for x in d["t"]]; a, b = m["t_llc_stop"] * 1e3, m["t_loss"] * 1e3
    panels = [
        dict(label="Interval", h=30, lo=0, hi=1, bands=[(-6, 0, "bus", "A"), (0, a, "hot", "B"), (b, 26, "bat", "G")]),
        dict(label="400 V bus", unit="V", lo=335, hi=410, ticks=[350, 375, 400], limits=[(350, "LLC stops")], series=[(t, d["V400"], "#b3261e", "")]),
        dict(label="48 V bus", unit="V", lo=44, hi=54, ticks=[44, 48, 52], series=[(t, d["V48"], "#1f5fae", "")]),
        dict(label="Current", unit="A", lo=0, hi=66, ticks=[0, 20, 40, 60], name_x=0.03, series=[(t, d["i_llc"], "#1f5fae", "from the LLC"), (t, d["i_pack"], "#267a3e", "from the battery")])]
    if short: del panels[2]
    return plot("Mains failure, Simscape model, milliseconds", panels,
        -6, 26, "Time after the mains failure (ms)", [-5, 0, 5, 10, 15, 20, 25], marks=[(0, "mains lost"), (b, "battery takes over")], w=w, ph=ph)


def fig_iv2(w=900, ph=118):
    d = mtrace("model_switch_over"); t0 = 1.5 + m["t_loss"]; t = [(x - t0) * 1e6 for x in d["t"]]
    a = (m["t_llc_stop"] - m["t_loss"]) * 1e6; e = m["t_limit_us"]
    return plot("Switch-over, Simscape model, microseconds", [
        dict(label="Interval", h=30, lo=0, hi=1, bands=[(-450, a, "hot", "B"), (a, -5, "ask", "C"), (0, e, "bat", "E"), (e, e + 130, "new", "F"), (e + 130, 450, "bat", "G")]),
        dict(label="48 V bus", unit="V", lo=43.5, hi=53, ticks=[44, 46, 48, 50, 52], limits=[(46, "comparator 46 V", 15)], series=[(t, d["V48"], "#1f5fae", "")]),
        dict(label="Battery", unit="A", lo=0, hi=70, ticks=[0, 30, 60], series=[(t, d["i_pack"], "#267a3e", "")]),
        dict(label="Q7, Q8 drop", unit="V", lo=0, hi=6, ticks=[0, 2, 4], series=[([x for x, y in zip(t, d["dis"]) if y > .5], [v for v, y in zip(d["v_sw"], d["dis"]) if y > .5], "#6b3fa0", "")])],
        -450, 450, "Time after the battery switch closes (µs)", list(range(-400, 401, 100)), marks=[(a, "LLC stops"), (0, "D: 5 µs delay ends")], w=w, ph=ph)


MODES = {0: ("bias", "ctl"), 1: ("select", "ctl"), 2: ("start", "ask"), 3: ("grid mode", "bus"), 4: ("battery mode", "bat"), 5: ("lockout", "bad")}
def bands(t, m):
    out, a = [], 0
    for i in range(1, len(t) + 1):
        if i == len(t) or m[i] != m[a]:
            n, k = MODES[int(m[a])]; out.append((t[a], t[min(i, len(t) - 1)], k, n)); a = i
    return out


def fig_loss():
    d = trace("grid_loss_return"); t = d["t_s"]; back = 2.5 + r["t_return"]
    return plot("Mains failure and return at full load", [
        dict(label="Mode", h=32, bands=bands(t, d["mode"]), lo=0, hi=1),
        dict(label="400 V bus", unit="V", lo=300, hi=420, ticks=[320, 350, 385, 400], limits=[(350, "LLC stops")], series=[(t, d["V400_V"], "#b3261e", "")]),
        dict(label="48 V bus", unit="V", lo=41, hi=56, ticks=[44, 48, 52], limits=[(44, "outputs need 44 V to start", 14)], series=[(t, d["V48_V"], "#1f5fae", "")]),
        dict(label="Current", unit="A", lo=0, hi=32, ticks=[0, 10, 20, 30], name_x=0.2, series=[(t, d["I_LLC_A"], "#1f5fae", "LLC"), (t, d["I_pack_A"], "#267a3e", "battery")])],
        1.4, 5.6, "Time (s)", [1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5, 5.5], marks=[(1.5, "mains lost"), (2.5, "mains returns"), (back, "back to grid")])


def fig_fast():
    d = trace("transfer"); k = next(i for i, x in enumerate(d["I_pack_A"]) if x > 0); k0 = next(i for i, x in enumerate(d["V48_V"]) if x < p["V48_ups"])
    t = [(x - d["t_s"][k0]) * 1e6 for x in d["t_s"]]
    return plot("The switch-over in microseconds", [
        dict(label="48 V bus", unit="V", lo=45, hi=53, ticks=[46, 48, 50, 52], limits=[(46, "comparator level 46 V")], series=[(t, d["V48_V"], "#1f5fae", "V48"), (t, d["V_LLC_V"], "#0b7a75", "V_LLC")]),
        dict(label="Battery", unit="A", lo=0, hi=75, ticks=[0, 30, 60], limits=[(60, "limit 60 A")], series=[(t, d["I_pack_A"], "#267a3e", "")])],
        -150, 450, "Time after V48 falls below 46 V (µs)", [-150, -100, -50, 0, 50, 100, 150, 200, 250, 300, 350, 400, 450], marks=[(t[k], "battery switch closed")])


def fig_start():
    d = trace("cold_start"); t = d["t_s"]
    return plot("Cold start from the mains", [
        dict(label="Mode", h=32, bands=bands(t, d["mode"]), lo=0, hi=1),
        dict(label="400 V bus", unit="V", lo=0, hi=450, ticks=[0, 200, 385], limits=[(385, "LLC may start", 17)], series=[(t, d["V400_V"], "#b3261e", "")]),
        dict(label="Voltage", unit="V", lo=0, hi=60, ticks=[0, 20, 44], limits=[(44, "outputs may start", 17)], series=[(t, d["V48_V"], "#1f5fae", "")])],
        0, 0.6, "Time after the mains switch closes (s)", [0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6], marks=[(r["t_start"], "outputs on")])


def fig_fault():
    d = trace("fault_lockout"); t = d["t_s"]
    return plot("A hardware fault and the restart after a reset", [
        dict(label="Mode", h=32, bands=bands(t, d["mode"]), lo=0, hi=1),
        dict(label="48 V bus", unit="V", lo=0, hi=60, ticks=[0, 20, 44], series=[(t, d["V48_V"], "#1f5fae", "")]),
        dict(label="Outputs", h=44, unit="", lo=-0.15, hi=1.15, ticks=[0, 1], series=[(t, d["outputs_on"], "#6b3fa0", "")])],
        1.3, 4.0, "Time (s)", [1.5, 2, 2.5, 3, 3.5, 4], marks=[(1.5, "fault, lasts 0.1 s"), (3.0, "reset button")])


# ---------------------------------------------------------------- text
def tab(head, rows, cls=""):
    h = "<thead><tr>" + "".join(f"<th>{x}</th>" for x in head) + "</tr></thead>" if head else ""
    return f'<table class="{cls}">{h}' + "".join("<tr>" + "".join(f"<td>{x}</td>" for x in row) + "</tr>" for row in rows) + "</table>"


def calc(*rows):
    return '<table class="calc">' + "".join(f"<tr><td>{a}</td><td>=</td><td>{b}</td><td>=</td><td><b>{c}</b></td></tr>" for a, b, c in rows) + "</table>"


def fig(svg, cap, n):
    return f"<figure>{svg}<figcaption><b>Figure {n}.</b> {cap}</figcaption></figure>"


def note(serial, why):
    x = lib[serial]  # stops here if the library does not hold it
    extra = " Not opened in full; title confirmed from official pages only." if ("not opened" in x["notes"] or "login" in x["notes"].lower()) else ""
    return [f'<a href="{x["official_url"]}">{serial}</a>', x["official_title"], why + extra]


REFS = [("Texas Instruments, “TLV350x 4.5-ns, rail-to-rail, high-speed comparator in microsize packages,” datasheet, Rev. E.", "https://www.ti.com/lit/ds/symlink/tlv3501.pdf"),
        ("Texas Instruments, “TMS320F28003x real-time microcontrollers,” datasheet, Rev. C, Dec. 2023.", "https://www.ti.com/lit/ds/symlink/tms320f280039c.pdf"),
        ("STMicroelectronics, “STM32G474xB STM32G474xC STM32G474xE,” datasheet DS12288, Rev. 6, Nov. 2021.", "https://www.st.com/resource/en/datasheet/stm32g474rc.pdf"),
        ("Texas Instruments, “BQ76952 3-series to 16-series high accuracy battery monitor and protector,” datasheet, Rev. B.", "https://www.ti.com/lit/ds/symlink/bq76952.pdf")]

PARTS = [["1 Purpose and numbers", "Task, limits, your specification and my additions", "Pages 1 and 2"], ["2 Control and protection logic", "Tiers, flowchart, thresholds, FAULT_N, enable chain", "0.2, 0.3, 0.4"],
         ["3 Circuit diagrams", "Power flow, circuit with two grounds, current paths", "0.1"], ["4 Hand calculations", "Power budget, hold-up, switch-over, timing", "0.1 to 0.4"],
         ["5 Simscape model", "Circuit model, mask script, comparison", "Part 5"], ["6 Waveforms", "Mains failure, interval by interval", "Part 6"], ["7 Two-page book spread", "Finished facing pages", "Part 7, last sheet"], ["8 Checks and sources", "Tests, planted mistakes, documents, open points", "0.3, Part 8"]]
V = lambda x, n=1: f"{x:.{n}f}"
sub = lambda a, b: f"{a}<sub>{b}</sub>"
P = lambda b: sub("P", b)
npass = sum(1 for x in r["tests"] if x["Pass"])
assert npass == len(r["tests"])

def spread():
    big = lambda a, b: f'<div><b>{a}</b><span>{b}</span></div>'
    return f"""<section class="spread"><div class="pg left"><p class="run">Part 7: two-page spread</p>
<h2>When the mains goes dark</h2><p class="lead">A bench supply that must not blink has less than twenty milliseconds to find another source of energy. Three capacitors and one fast switch do the job. No software is quick enough.</p>
{fig(symbols.system(), "The power path. Follow it from left to right: mains, 400 V bus, transformer, 48 V bus, loads. The battery waits behind Q7 and Q8. Sensing points: 1 mains voltage, 2 choke current, 3 400 V bus, 4 tank current, 5 LLC output, 6 48 V bus, 7 battery current.", "A")}
<div class="cols"><div><h3>Why nothing happens at first</h3><p>The 400 V capacitor holds {V(0.5*p['C400']*400**2,0)} J. The LLC converter can use {V(E_hold)} J of it before the bus is too low. At full load that lasts {V(t_hold*1e3)} ms, almost one full mains cycle. A gap of half a cycle passes without anyone noticing.</p></div>
<div><h3>Why the switch must not be hard</h3><p>The battery rests at {p['Vpack_rest']} V, the bus has fallen to 46 V. Only 30 mΩ lies between them. A hard switch would let {V(I_surge,0)} A flow. Q7 and Q8 hold the current at 60 A, and the bus climbs in a straight line.</p></div></div>
<div class="nums">{big(f"{V(P48,0)} W", "load on the 48 V bus")}{big(f"{V(m['t_loss']*1e3)} ms", "until the battery takes over")}{big("5 µs", "delay of the switch")}{big(f"{V(m['v48_min'],2)} V", "lowest bus voltage")}</div><div class="box"><p><b>Remember.</b> Energy buys time, and time is what slow software needs. A capacitor bridges milliseconds, a comparator acts in microseconds, and the supervisor only tidies up afterwards.</p></div></div>
<div class="pg right"><p class="run r">Hybrid bench supply, Section 0</p>
{fig(fig_iv1(860, 82, True), "The slow part. The mains stops at 0. For {a} ms the bus capacitor feeds everything.".replace("{a}", V(m['t_llc_stop']*1e3)), "B")}
{fig(fig_iv2(860, 78), "The fast part, in microseconds. The bus never falls below 45.9 V.", "C")}
{fig(symbols.paths(), "The path of the load current in the four states.", "D")}
</div></section>"""


body = f"""
<h1>Section 0: system overview and control architecture</h1>
<p class="sub">1 kW hybrid bench power supply and UPS, revision A</p>
<p>This section fixes what the whole system does before any stage is designed: how power flows, who may switch what, in which order the stages start, and what happens in a fault. Sections 1 to 7 build on its numbers. The sequencing was tested twice: with average equations in a MATLAB script, and with a Simscape circuit that has two grounds and real switching levels. No hardware exists yet.</p>
<div class="box"><p><b>Main results.</b> At full load the 48 V bus needs <b>{V(P48,0)} W</b>, so {V(surplus,0)} W of the 1 kW is left for charging. When the mains fails, the bench output keeps running: the 48 V bus falls to {V(r['v48_min'],2)} V before the battery takes over. All {npass} tests of the script passed, and the Simscape model agrees with it in all {len(m['compare'])} compared values.</p></div>
{tab(['Part', 'Contents', 'Where'], PARTS)}

<h3>What I added to your specification</h3>
<p>All voltages, powers and frequencies in your prompt are kept. These eight points were open or could not work as drawn, so I filled them in.</p>
{tab(["Point", "Why", "What this section uses"], [
 ["Battery above the bus", f"A resting pack is about {p['Vpack_rest']} V, higher than the 48 V bus. With a plain ideal diode the test gave {V(r['plain_ipack'])} A from the pack and {V(abs(r['plain_illc']))} A from the LLC, with the mains present.", "The discharge switch stays open in grid mode. A separate charger, which can raise or lower the voltage, moves energy both ways."],
 ["LLC side of the bus", "While the battery holds the bus, nobody can see whether the LLC is ready.", "A second ideal diode after the LLC, and a separate measurement V_LLC."],
 ["Current pulse at take-over", f"The battery meets a 46 V bus through about 30 mΩ. Without a limit that is {V(I_surge,0)} A, and {V(I_surge_max,0)} A with a full pack.", "The discharge switch limits the current to 60 A."],
 ["Charger at take-over", "The supervisor needs up to 1 ms to switch the charger off. Until then the charger would take 5 A from the bus and push it back into the pack. The Simscape model showed this.", "The charger is blocked in hardware while the battery switch is closed."],
 ["Supervisor at 1 kHz", f"Flowchart 6 asks for the 65th cycle only on every 10th cycle. The two meet {r['sup_modulo']} times per second.", "The supervisor has its own counter, tested on every cycle: 1000 per second."],
 ["Blanking 0 to 2 µs", f"At 265 V the PFC transistor is on for only {V(t_on*1e6,2)} µs at the mains peak. With 2 µs of blanking its current limit sees nothing.", "150 ns, which is inside your range and lets Tier 1 stay below 500 ns."],
 ["Way back", "Flowchart 0 had no path from battery to grid, and none out of the lockout.", "Both paths added (Figure 5)."],
 ["Dual-core MCU", "Both parts you name have one processor core [2], [3]. The F280039C also has a second calculating unit, the CLA.", "One F280039C, as agreed on 29 December 2026: current loops on the CLA, supervisor on the main core."]], "flow")}

<h2 class="new">0.1 Power flow</h2>
{fig(fig_power(), "Power flow. The dashed red line is the isolation barrier: everything to its right can be touched by the user through the outputs. Green-blue blocks are the two additions.", 1)}
<h3>The circuit and its two grounds</h3>
{fig(symbols.system(), "The power path with symbols after IEEE Std 315. GND_P is connected to the mains and must never be touched. GND_S is the ground of the 48 V side. Only the transformer, the isolated amplifiers and the isolated drivers cross the red line. Q7 and Q8 stand back to back, because one transistor alone always conducts in one direction through its body diode. Sensing points: 1 mains voltage, 2 choke current, 3 400 V bus, 4 tank current, 5 LLC output, 6 48 V bus, 7 battery current.", 2)}
<h3>Where the current flows</h3>
{fig(symbols.paths(), "The four states of a mains failure. The thick line is the path that carries the load current.", 3)}
<h3>Power budget at full load</h3>
<p>Each load is divided by the efficiency of its converter to get the power it takes from the 48 V bus. The efficiencies marked “assumed” in the register must be checked when each stage is designed.</p>
{calc((P("bench"), f"600 W / {p['eta_bench']}", f"{V(bench_in)} W"),
      (P("aux,out"), "2 × 15 V × 1.5 A + 5 V × 5 A", f"{V(aux_out,0)} W"),
      (P("aux"), f"{V(aux_out,0)} W / {p['eta_aux']}", f"{V(aux_in)} W"),
      (P("USB"), f"100 W / {p['eta_pd']}", f"{V(pd_in)} W"),
      (P("48"), f"{V(bench_in)} + {V(aux_in)} + {V(pd_in)}", f"{V(P48)} W"),
      (P("charge"), f"1000 W − {V(P48)} W", f"{V(surplus)} W"))}
<p>The PFC stage must also supply the losses of the LLC:</p>
{calc((P("400"), f"1000 W / {p['eta_LLC']}", f"{V(P400,0)} W"), (P("mains"), f"{V(P400,0)} W / {p['eta_PFC']}", f"{V(Pac,0)} W"),
      (sub("I", "mains"), f"{V(Pac,0)} W / (85 V × {p['PF']})", f"{V(Iac)} A RMS"))}
<div class="box ask"><p><b>For Section 1.</b> {V(Iac)} A is more than the 10 A of a common C14 mains inlet, so plan a C20 inlet or less power at low mains. Your finished PFC guide 8 was designed for 1000 W at the 400 V bus. This system needs {V(P400,0)} W there, {V((P400/1000-1)*100,0)} % more. Its choke and transistor stresses must be recalculated.</p></div>
<h3>Battery current</h3>
{calc((sub("I", "pack"), f"{V(P48,0)} W / 51.2 V", f"{V(I_pack)} A"), (sub("I", "pack,low"), f"{V(P48,0)} W / 40 V", f"{V(I_pack_low)} A"))}
<p>For a 10 Ah pack, {V(I_pack_low)} A is {V(I_pack_low/10)} times its capacity per hour (2.1 C). For 20 Ah it is half of that. The cells must be rated for it, or the bench power must be limited in battery mode.</p>

<h2>0.2 Four tiers of logic</h2>
<p>A <b>tier</b> is a level of decision making. A lower tier number is not “more important software”: Tier 1 has no software at all. A faster tier can always switch something off, whatever the slower ones want.</p>
{fig(fig_time(), "When each tier acts. Tier 1 reacts within one switching period. The supervisor needs about a thousand times longer.", 4)}
{tab(["Tier", "Built from", "Decides", "May never do"], [
 ["1 Hardware", "Comparators, 74LVC gates, driver disable inputs, BMS chip", "Switch off now", "Switch a stage on. One exception: the battery switch at take-over"],
 ["3 Fast control", "MCU, 65 kHz and 6.5 kHz interrupts", "Duty cycle and frequency", "Clear a fault"],
 ["2 Supervisor", "MCU, 1 kHz", "Order of the stages, grid or battery", "Override Tier 1"],
 ["4 Lab functions", "MCU, 1 kHz and slower", "Set-points, sequences, eFuse curve", "Change a hardware limit"]])}
<h3>Tier 1 time budget</h3>
<p>The limit is 500 ns from the start of an over-current to a transistor that is off. Rows marked “allowance” are design limits for choosing the parts, not datasheet values.</p>
{tab(["Step", "Time (ns)", "Origin"], [[a, V(b, 0), c] for a, b, c in trip] + [["<b>Sum</b>", f"<b>{V(t_trip,0)}</b>", f"Limit 500, reserve {V(500-t_trip,0)}. With 2 µs of blanking: {V(t_trip_2us,0)}"]], "short")}
<div class="box warn"><p><b>Two actions can not meet 500 ns.</b> The battery monitor BQ76952 detects a short circuit in 0.6 to 8 µs (typical, fastest setting [4]), and a relay needs milliseconds. Both stay as a second barrier. The fast one must be a transistor driven by its own comparator.</p></div>
<h3>One controller, on the safe side</h3>
<p>Your prompt names one MCU for all loops, but the PFC is on the mains side and the bench output on the safe side. I put the MCU on the 48 V bus ground. Voltage and current of the PFC cross the barrier through isolated amplifiers, and its transistor is driven through an isolated driver. The PFC over-current comparator sits on the mains side and acts on that driver directly, so the fast trip does not wait for the barrier.</p>
{tab(["Resource", "F280039C has [2]", "This system needs (first estimate)"], [
 ["PWM outputs", "16 in 8 pairs", "14 outputs in all 8 pairs: PFC 1, LLC 2, rectifier 2, bench 4, charger 4, fans 1"],
 ["Comparators", "4", "LLC, bench and charger current, one spare. The PFC comparator is outside"],
 ["Time for the fast loop", "120 MHz", f"7.69 µs from the measurement to the update: {V(T/2*120e6,0)} clock cycles"]])}
<p>All eight PWM pairs are used, so there is no spare. If the charger gets its own control chip, two pairs become free.</p>

<h2 class="new">0.3 Sequencing and source choice</h2>
{fig(fig_flow(), "Flowchart 0. Black lines and all original boxes follow your prompt.", 5)}
<h3>Thresholds and how they are measured</h3>
<p>Every threshold has two levels, one to switch on and one to switch off, so a small ripple can not make a stage chatter. The MCU measures 0 to 3.3 V with 12 bits (codes 0 to 4095). The 400 V bus uses the guide 8 scale, 500 V → 3.3 V. The 48 V side uses 75 V → 3.3 V. A divider of 102 kΩ and 4.7 kΩ gives 0.04405, only 0.1 % away, and calibration removes the rest:</p>
{calc((sub("H", "48"), "3.3 V / 75 V", f"{V(H48,4)} V/V"), (sub("H", "400"), "3.3 V / 500 V", f"{V(H400,4)} V/V"))}
{tab(["Event", "Level", "At the ADC pin", "Code", "Origin"], [
 [e, f"{v:g} V", f"{V(v*H,3)} V", code(v, H), o] for e, v, H, o in [
 ("LLC may start", 385, H400, "Prompt"), ("LLC must stop", 350, H400, "Choice"), ("Outputs may start", 44, H48, "Prompt"), ("Outputs must stop", 40, H48, "Choice: lowest pack voltage"),
 ("Battery switch closes", 46, H48, "Choice"), ("Charger absorbs returned energy", 49.5, H48, "Prompt, in grid mode only"), ("V48 trip", 62, H48, "Choice: above the 58.4 V of a full pack")]])}
<h3>Why the LLC runs down to 350 V</h3>
<p>The PFC voltage loop is slow on purpose (12 Hz), so the bus moves when the load changes. When the load goes back from battery to grid, the model shows a dip to {V(r['v400_min_return'],0)} V, and the 100 Hz ripple takes up to {RIP} V more. A limit of 380 V would stop the LLC at that moment. The lower limit also gives time when the mains fails:</p>
{calc(("E", f"½ × 820 µF × (400² − 350²) V²", f"{V(E_hold)} J"), (sub("P", "400"), f"{V(P48,0)} W / {p['eta_LLC']}", f"{V(P400_load,0)} W"), (sub("t", "hold"), f"{V(E_hold)} J / {V(P400_load,0)} W", f"{V(t_hold*1e3)} ms"))}
<p>So a gap of one half cycle (10 ms) passes without using the battery. The Section 2 design must reach 48 V from any bus voltage between 350 V and 410 V.</p>
<p>One more condition is needed. Above {V(V_diode,0)} V of mains (385 V / √2) the PFC diodes alone lift the bus over 385 V with the PFC off. So the LLC may start only when the supervisor also reports that the PFC is running.</p>

<h3 class="new2">Start from the mains</h3>
{fig(fig_start(), f"Cold start. The NTC resistor charges the bus first, then the PFC and the LLC start in turn. The outputs switch on after {V(r['t_start'],2)} s.", 6)}
<h3>Mains failure and return at full load</h3>
{fig(fig_loss(), f"The mains disappears at 1.5 s and returns at 2.5 s. The battery takes the load {V(r['t_loss_to_ups']*1e3)} ms after the failure. After the return, the PFC and the LLC start again behind the battery, and the load goes back {V(r['t_return'],2)} s after the mains.", 7)}
<h3>The switch-over itself</h3>
<p>The battery switch may need 10 µs. During that time the bus capacitor alone feeds the load, and V48 must not fall from 46 V to 44 V:</p>
{calc((sub("I", "load"), f"{V(P48,0)} W / 46 V", f"{V(I_ups)} A"), (sub("C", "min"), f"{V(I_ups)} A × 10 µs / 2 V", f"{V(C_ups*1e6,0)} µF"))}
<p>The model uses 1000 µF on the bus, so the fall during the delay is far below the limit.</p>
{fig(fig_fast(), f"The switch-over. The comparator and driver were given 5 µs; the switch closed in {V(r['t_hw']*1e6,0)} µs. V48 never went below {V(r['v48_min'],2)} V.", 8)}
<h3>Why the battery current needs a limit</h3>
<p>A plain switch would connect the pack to the bus capacitor through about 30 mΩ (assumed). Such a pulse could also trip your battery short-circuit protection (Prot 3.2) at the worst moment. The discharge switch therefore acts as a 60 A current source until the bus has reached the pack voltage. Worst case, a full pack:</p>
{calc((sub("V", "switch"), f"58.4 V − 46 V − 60 A × 30 mΩ", f"{V(V_fet)} V"), (sub("I", "free"), f"60 A − {V(I_ups)} A", f"{V(I_free)} A"), (sub("t", "rise"), f"1000 µF × {V(V_fet)} V / {V(I_free)} A", f"{V(t_rise48*1e3,2)} ms"), (sub("E", "switch"), f"½ × {V(V_fet)} V × 60 A × {V(t_rise48*1e3,2)} ms", f"{V(E_fet,3)} J"))}
<p>Section 3 must choose transistors whose safe operating area allows {V(V_fet)} V and 60 A ({V(V_fet*60,0)} W) for {V(t_rise48*1e3,1)} ms. The Simscape model gives {V(m["E_switch_full"],3)} J and {V(m["t_rise_full_ms"],2)} ms. Section 3 must also set the Prot 3.2 trip well above 60 A.</p>

<h3 class="new2">Test results</h3>
{tab(["Test", "Result", "Value"], [[x["Test"].replace(" us", " µs"), "Pass" if x["Pass"] else "FAIL", x["Value"].replace(" us", " µs")] for x in r["tests"]], "read")}
<p><b>Can the tests fail?</b> I planted three mistakes, one at a time. MUTATION_TEXT</p>
<p><b>Is the model right?</b> The 400 V bus uses the controller of guide 8. For a load step from 1000 W to 500 W this model gives {V(r['g8_dn_max'])} V; the switching model of guide 8 gave 418.1 V, which includes about 2.6 V of 100 Hz ripple. For 500 W to 1000 W it gives {V(r['g8_up_min'])} V against 381.1 V, which includes about 5 V of ripple.</p>

<h2 class="new">0.4 FAULT_N and the enable chain</h2>
{fig(fig_chain(), "Each stage needs its own permission, the permission of the supervisor and a fault line that is high. Each source drives an open-drain transistor (symbols after IEEE Std 315): it can pull the line low, but never push it high.", 9)}
<h3>The line itself</h3>
<p>The pull-up is 2.2 kΩ to 3.3 V. Each of the six receivers has 100 kΩ to ground. If a wire breaks, that receiver reads low, which means “fault”. With all sources off, the line must still read as high (at least 2.0 V for 74LVC logic at 3.3 V):</p>
{calc((sub("R", "down"), "100 kΩ / 6", f"{V(Rp/1e3)} kΩ"), (sub("V", "high"), f"3.3 V × {V(Rp/1e3)} / ({V(Rp/1e3)} + 2.2)", f"{V(V_hi,2)} V"), (sub("I", "low"), "3.3 V / 2.2 kΩ", "1.5 mA"),
      (sub("t", "fall"), f"30 Ω × 200 pF × ln({V(V_hi,2)} / 0.8)", f"{V(t_fall)} ns"), (sub("t", "rise"), f"{V(Rth/1e3,2)} kΩ × 200 pF × ln({V(V_hi,2)} / {V(V_hi-2,2)})", f"{V(t_rise,2)} µs"))}
<p>Falling is fast because a transistor pulls. Rising is slow, and that does no harm: it only delays a restart. Sources on the mains side reach the line through a digital isolator. The 30 Ω and 200 pF are assumptions.</p>
<h3>Which event does what</h3>
{tab(["Event", "Action", "How it ends"], [
 ["Over-current in one switching cycle", "That pulse is cut short. The line stays high", "By itself, at the next cycle"],
 ["Repeated over-current, 400 V too high, V48 above 62 V, bench over-voltage, BMS trip", "<code>FAULT_N</code> low, all stages latched off, battery switch open", "Reset button, after the cause has gone"],
 ["Mains sag or failure", "No fault. The PFC waits, then the battery takes over", "By itself, when the mains returns"],
 ["Battery empty and no mains", "Lockout, reason “no source”", "By itself, when the mains returns"],
 ["Over-current on one auxiliary rail or USB", "Only that rail switches off", "User switches it on again"],
 ["Bench eFuse (I²t)", "Only the bench output switches off", "User switches it on again"]])}
{fig(fig_fault(), "A fault of only 0.1 s stops the system until the reset. The bus empties slowly because nothing loads it, so a discharge resistor is needed (Section 7).", 10)}
<div class="box ask"><p><b>A consequence to know about.</b> Your rule says that any Tier 1 trip stops every stage. So a fault inside the LLC also ends battery operation, although the battery could go on. You confirmed this rule on 29 December 2026, as the safer choice for a first build.</p></div>

<h2 class="new">Part 5: the Simscape model</h2>
<p>The file <code>HBPS_S0_PowerPath.slx</code> is built from nothing by <code>build_HBPS_S0_PowerPath.m</code>. It is a second, independent look at the same system: a circuit instead of equations, a variable-step solver instead of fixed 2 µs steps, and the control code at its real rate of 65 kHz.</p>
{tab(["Subsystem", "What is inside", "Kind"], [
 ["Power_Circuit", "Precharge resistor, bus capacitors, ideal diode, battery, battery switch with its 60 A limit, loads. Two circuits with two separate grounds", "Simscape circuit"],
 ["Average_Stages", "PFC, LLC and charger as current sources from the power balance", "Average equations"],
 ["Tier1_Hardware", "Comparators with two levels, fault latch, 5 µs delay, AND gates", "Logic blocks"],
 ["Tier2_Supervisor", "The same tested file <code>HBPS_S0_supervisor.m</code>, every 1 ms", "MATLAB code"],
 ["Tier3_Control", "LLC loop at 65 kHz and PFC voltage loop at 6.5 kHz", "MATLAB code"],
 ["Scenario", "Mains failure, 10 µs hardware fault, missing battery", "Pulses"]])}
<h3>Run it</h3>
<ol><li>Open MATLAB in the folder <code>02_Simulations_and_Calculations/MATLAB_Simulink/HBPS_S0_Simscape</code>.</li>
<li>Run <code>build_HBPS_S0_PowerPath</code>. It creates the model and opens nothing you must edit.</li>
<li>Open <code>HBPS_S0_PowerPath.slx</code>, double-click the block <b>HBPS_System</b> and choose a scenario.</li>
<li>Press <b>Run</b> and open the Scope. A run takes about half a minute.</li>
<li>Run <code>HBPS_S0_check_model</code> for the comparison below. It takes a little over a minute.</li></ol>
<h3>The mask</h3>
<p>The block has {m['n_mask']} settings. Apart from the scenario and the precharge resistor, all of them come from <code>HBPS_Parameter_Register.csv</code>, so there is only one place to change a number. The core of the script:</p>
<pre>m = Simulink.Mask.create(b);
m.addParameter('Type', 'popup', 'Name', 'scenario', 'Prompt', 'Scenario', ...
    'TypeOptions', {{'Mains lost at 1.5 s, back at 2.5 s', ...}}, 'Evaluate', 'on');
for k = 1:size(q, 1)      % q: name, meaning and unit, value, group
    m.addParameter('Type', 'edit', 'Name', q{{k,1}}, 'Prompt', q{{k,2}}, ...
        'Value', char(q{{k,3}}), 'Container', q{{k,4}});
end
m.Initialization = 'assert(V400_on > V400_off && V48_on > V48_off, ...);'</pre>
<p>The last line refuses settings that cannot work, for example a start level below its stop level.</p>
<h3>Does the model agree with the script?</h3>
{tab(["Quantity", "Simscape", "Script or hand", "Allowed difference", "Result"], [[x["Quantity"], f"{x['Simscape']:.4g} {x['Unit'].replace('us', 'µs')}", f"{x['Script']:.4g} {x['Unit'].replace('us', 'µs')}", f"{x['Allowed']:g} {x['Unit'].replace('us', 'µs')}", "Pass" if x["Pass"] else "FAIL"] for x in m["compare"]], "read")}
<p>The 10 µs hardware fault was latched and stopped every stage, and the reset started the system again. MODEL_MUTATION</p>

<h2>Part 6: the mains failure, interval by interval</h2>
{fig(fig_iv1(), "Mains failure at full load in the Simscape model. The letters are explained in the table.", 11)}
{fig(fig_iv2(), "The same event on a microsecond scale. Interval D is only 5 µs wide: the comparator and the driver need that time.", 12)}
{tab(["Interval", "What happens and why", "By hand", "Model"], [
 ["<b>A</b> Grid mode", "The LLC holds its own output at 48 V. The ideal diode and its wiring lose a little, so the bus sits just below.", f"48 V − {V(I48_grid)} A × 10 mΩ = {V(V48_grid,2)} V", f"{V(iv['v48_before'],2)} V"],
 ["<b>B</b> Hold-up", "No current comes from the mains. The LLC still takes constant power from C400, so the 400 V bus falls. It falls faster and faster, because a lower voltage needs more current for the same power.", f"15.4 J / {V(P400_load,0)} W = {V(t_hold*1e3)} ms", f"{V(m['t_llc_stop']*1e3)} ms"],
 ["<b>C</b> LLC stopped", "At 350 V Tier 1 stops the LLC. Now C_LLC and C48 together feed the load. The ideal diode still conducts.", f"{V(P48/V_c)} A / 3200 µF = {V(sl_c)} V/ms, so {V(t_c,2)} ms to 46 V", f"{V(iv['slope48'])} V/ms, {V((m['t_46']-m['t_llc_stop'])*1e3,2)} ms"],
 ["<b>D</b> Delay", "The 46 V comparator has switched, but the transistors need 5 µs. The bus falls a little further. This is the lowest point.", f"46 V − {V(I_ups)} A × 5 µs / 3200 µF = {V(V_d,3)} V", f"{V(m['v48_min'],3)} V"],
 ["<b>E</b> Current limit", "Q7 and Q8 pass 60 A. The load takes part of it, the rest charges C48. The ideal diode now blocks, so C_LLC is not charged. The voltage across Q7 and Q8 falls to zero in a straight line.", f"{V(sl_e)} V/ms for {V(t_e,0)} µs", f"{V(iv['slope_up'])} V/ms for {V(m['t_limit_us'],0)} µs"],
 ["<b>F</b> Settling", "Q7 and Q8 are fully on. The rest of the charge flows through 30 mΩ, plus 1 mΩ inside C48.", f"31 mΩ × 1000 µF = {V(tau_f,0)} µs time constant", f"{V(m['tau_us'],0)} µs"],
 ["<b>G</b> Battery mode", "The pack feeds everything. Its wiring loses about half a volt.", f"{V(V_g,2)} V and {V(I_g)} A", f"{V(iv['v48_batt'],2)} V and {V(iv['i_batt'])} A"],
 ["<b>H</b> Back to the grid (Figure 7)", "The switch opens. The bus falls until the ideal diode conducts again, and the LLC loop (20 A per volt) must build up the full current. The dip can not be deeper than the current divided by this gain.", f"at least {V(V48_grid,2)} V − {V(I48_grid)} A / 20 A/V = {V(V_h,2)} V", f"{V(next(x['Simscape'] for x in m['compare'] if 'Lowest 48 V bus when' in x['Quantity']),2)} V"]])}

<h2>Part 8: what the next sections must respect</h2>
{tab(["Section", "Requirement from this section"], [
 ["1 PFC", f"{V(P400,0)} W at the 400 V bus. Over-voltage trip above 430 V (guide 8 reached 430.1 V when the load fell from 1000 W to 50 W) and below the 450 V rating of the capacitor. A mains sag must not latch a fault."],
 ["2 LLC", "48 V from 350 V to 410 V at the input. Ideal diode at the output. It must take the full load in one step."],
 ["3 Battery", f"Discharge switch open in grid mode, closed by hardware below 46 V. Charger works from 40 V to 58.4 V. Take-over current limited to 60 A. Charger blocked in hardware while the battery switch is closed."],
 ["4 Bench", f"Input from 40 V to 58.4 V, with a jump from 46 V to 58.4 V in {V(t_rise48*1e3,1)} ms. Decide whether the output may absorb current: your specification gives 0 to 20 A in one direction only."],
 ["5 Auxiliary", "The USB port needs its own isolation. Otherwise an earthed computer connects the floating bench output to earth."],
 ["6 Timing", "Blanking 150 ns. Supervisor with its own counter. The measurement at 7.69 µs falls on the period limit of the 130 kHz buck-boost, so that PWM must be centred."],
 ["7 Protection", "Bias supply from the mains and from the battery. Discharge resistor for the 48 V bus."]], "k")}
<h3>Documents from your app-notes library</h3>
{tab(["Number", "Title", "Use here"], [
 note("TIDA-010062", "Closest complete example: 1 kW PFC and half-bridge LLC."), note("SLUP263", "LLC design method for Section 2."),
 note("SLUAA09", "Several switches on one BQ76952."), note("TIDA-010208", "Pack of 10 to 16 cells with high-side switches."),
 note("TIDA-01540", "Isolated sensing and gate driver with built-in dead time."), note("SLUA778", "Isolated two-channel driver."),
 note("SLUA618", "Basics of gate drive.")], "k")}
<p>A keyword search of the library found nothing on battery OR-ing and nothing on four-switch buck-boost converters. Sections 3 and 4 need new entries.</p>
<h3>Assumptions</h3>
<ul><li>PFC, LLC and charger are average sources in both models. Switching ripple, wiring inductance and temperature are not included. The switching circuits follow in Sections 1 and 2.</li>
<li>The Tier 1 trip time below 500 ns and the 65 kHz current loops are not tested here. They belong to Sections 1, 2, 4 and 6.</li>
<li>Mains 230 V, 50 Hz in all tests. Pack at {p['Vpack_rest']} V with 30 mΩ including switches and wiring.</li>
<li>Tier 1 times are a budget, not a measurement.</li>
<li>The eight values marked “assumed” in <code>HBPS_Parameter_Register.csv</code> have no datasheet behind them yet.</li></ul>
<h3>References</h3>
<ol class="refs">{"".join(f'<li>{a} <a href="{u}">{u}</a></li>' for a, u in REFS)}</ol>
<div class="box warn"><p><b>Safety.</b> The 400 V bus stores {V(0.5*p['C400']*400**2,0)} J and stays charged after the mains is unplugged. This is a paper and simulation design. Building it needs an isolated source, a discharge check before every touch, and a second person present.</p></div>
{spread()}
"""

mut = json.loads((HERE / "S0/planted_mistakes.json").read_text(encoding="utf-8"))
body = body.replace("MUTATION_TEXT", " ".join(f"{x['what']}: {x['failed']} test{'s' if x['failed'] != 1 else ''} failed." for x in mut))
assert all(x["failed"] > 0 for x in mut)
assert sum(x["origin"] == "assumed" for x in REG) == 8, sum(x["origin"] == "assumed" for x in REG)

body = body.replace("MODEL_MUTATION", (HERE / "S0/model_mistakes.txt").read_text(encoding="utf-8").strip())
import re
body = re.sub(r"(\d) (V|A|W|J|ms|µs|ns|µF|pF|mΩ|kΩ|Ω|kHz|Hz|kW|mA|V/ms|A/V)(?![\w])", "\\1\u00a0\\2", body)  # a number never leaves its unit
CSS = (HERE / "guide.css").read_text(encoding="utf-8")
html = f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>HBPS Section 0: system overview and control architecture</title><style>{CSS}</style></head><body>{body}</body></html>"""
out = PRJ / f"08_Study_and_Important_Notes/HTML/{NAME}.html"
out.write_text(html, encoding="utf-8")
pdf = PRJ / f"08_Study_and_Important_Notes/PDF/{NAME}.pdf"
with tempfile.TemporaryDirectory() as tmp:
    new = Path(tmp) / "x.pdf"
    subprocess.run([str(EDGE), "--headless=new", "--disable-gpu", f"--user-data-dir={tmp}/u", "--no-pdf-header-footer", f"--print-to-pdf={new}", out.as_uri()], check=True, timeout=90, capture_output=True)
    pdf.write_bytes(new.read_bytes())
print("built", out.name, len(html) // 1024, "KB;", pdf.name, pdf.stat().st_size // 1024, "KB")
print(f"P48 {P48:.1f} hold {t_hold*1e3:.1f} ms trip {t_trip} ns C {C_ups*1e6:.0f} uF surge {I_surge:.0f}/{I_surge_max:.0f} A")
