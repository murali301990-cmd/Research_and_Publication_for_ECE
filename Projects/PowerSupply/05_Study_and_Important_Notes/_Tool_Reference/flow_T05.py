"""Flowcharts of topic 5 as vector drawings: f52 inside topic 5, f53 choosing the main stage, f54 start, f55 trips, f81 pin to pin to topic 6.

The overview of all 13 topics is f11 of flow_T01. Every number comes from the workspace values of the model (T05/model_values.json) and from the tests (T05_results.json).
"""
from flow_T01 import Flow, KIND, INK, BROWN, BLUE, GREEN, TEAL, RED, VIO, GREY

ORG, DARK, ISO = "#c05a00", "#3f4a57", "#7a3e9d"
ms = lambda v, n=1: f"{v*1e3:.{n}f} ms"
kHz = lambda v, n=0: f"{v/1e3:.{n}f} kHz"
eff = lambda I, k: f"{100*I['eta'][k]:.1f} %, {I['P_sum'][k]:.0f} W lost"


def f52(I, B, r):
    g = Flow(900, 690, "Inside topic 5: one main converter, one small converter, one control block"); d = "6 4"
    g.text(206, 20, "MAIN POWER PATH", 13, "start", RED, True); g.text(8, 20, "400 V SIDE", 13, "start", GREY, True); g.text(712, 20, "48 V SIDE", 13, "start", ORG, True)
    g.card(8, 34, 150, 110, "HV BUS", ["400 V normal", "350 to 430 V", "BUS_OK"], "hot", 4)
    g.card(206, 34, 236, 143, "LLC CONVERTER", [f"Frequency|{kHz(I['f_min'])[:-4]} to {kHz(I['f_max'])}", f"At 400 V|{kHz(r['A']['f'])}", f"Resonance|{kHz(I['f_r'],1)}", f"Primary current|{r['A']['i_p']:.1f} A RMS", "Switches close at|0 V"], "new", "[N5]", big=True)
    g.card(490, 34, 180, 143, "TRANSFORMER", ["Core|ETD 49, N87", f"Turns|{I['N_p'][0]} : {I['N_s'][0]} : {I['N_s'][0]}", f"Copper|{I['P_cu'][0]:.1f} W", f"Core|{I['P_core'][0]:.1f} W", f"Hot spot|{I['T_tr'][0]:.0f} °C"], "new", "[N6]")
    g.card(712, 34, 180, 143, "SYNC RECTIFIER", [f"Q_SA, Q_SB|{1e3*I['R_sr'][0]:.1f} mΩ", f"Heat, both|{sum(r['A']['P_sr']):.1f} W", f"Body diodes|{sum(r['F']['P_sr']):.1f} W", f"C_O|{I['C_o']*1e6:.0f} µF", f"Output|48 V, {I['I_o']:.1f} A"], "new", "[N7]")
    g.line([(158, 80), (205, 80)], RED, 3.2); g.line([(442, 80), (489, 80)], INK, 2.6); g.line([(670, 80), (711, 80)], INK, 2.6)
    g.raw(f'<rect x="196" y="212" width="664" height="176" rx="10" fill="#f4f5f8" stroke="#aeb7c4" stroke-width="1.6" stroke-dasharray="6 4"/>'); g.text(208, 234, "OR ONE OF THESE IN THE SAME PLACE, FOR COMPARISON", 13, "start", GREY, True)
    for k, (n, t, rows) in enumerate((("[N2]", "FORWARD", [f"Turns|{I['N_p'][1]} : {I['N_s'][1]}", "Frequency|100 kHz", f"Duty cycle|{r['C']['u']:.2f}", eff(I, 1)]), ("[N3]", "HALF, FULL BR.", [f"Turns|{I['N_p'][2]} : 4, {I['N_p'][3]} : 4", "Frequency|100 kHz", f"Duty cycle|{r['D']['u']:.2f}", eff(I, 3)]), ("[N4]", "PHASE SHIFT", [f"Turns|{I['N_p'][4]} : {I['N_s'][4]}", "Frequency|100 kHz", f"Shift|{r['E']['u']:.2f}", eff(I, 4)]))):
        g.card(206 + 218 * k, 246, 206, 130, t, [x if "|" in x else "Result|" + x.split(",")[0] for x in rows], "ctl", n)
    g.card(8, 440, 150, 143, "FLYBACK", ["Output|12 V, 2 A", f"Starts at|{I['V_a_lo']} V", "Clock|65 kHz", f"Peak|{r['B_400']['i_pk']:.2f} A", "Ready|AUX_OK"], "bat", "[N1]")
    g.card(206, 440, 330, 200, "FEEDBACK AND PROTECTION", ["Measures|48 V, 12 bit", f"Set point|0 to 48 V in {ms(I['t_ss'],0)}", f"Loop|{I['f_c'][0]} Hz, {I['PM'][0]:.0f}° margin", f"Isolation|digital, {I['t_iso']*1e9:.0f} ns", "Runs with|AUX_OK and BUS_OK", f"Trips|{I['V_ovp']} V, {I['I_ocp'][0]} A, 500 ns", "After a trip|TRIP_ISO, latched", f"Load may start|PG at {I['V_pg']} V"], "bad", "[N8]")
    g.card(690, 440, 170, 110, "DC-DC, BATTERY", ["48 V bus", f"{I['P_o']:.0f} W", "starts with PG"], "out", "6, 7")
    g.line([(83, 144), (83, 439)], RED, 3.2); g.lab(91, 420, "LINK", RED, "start"); g.line([(876, 177), (876, 480), (861, 480)], ORG, 3.2); g.lab(868, 420, "48 V", ORG, "end")
    g.line([(206, 478), (186, 478), (186, 150), (205, 150)], TEAL, 1.8, d); g.lab(194, 200, "theta, f_sw, EN", TEAL, "start"); g.line([(158, 130), (172, 130), (172, 512), (205, 512)], TEAL, 1.8, d); g.lab(164, 300, "BUS_OK", TEAL, "end"); g.line([(158, 548), (205, 548)], TEAL, 1.8, d); g.lab(182, 568, "12 V", TEAL)
    g.line([(890, 177), (890, 600), (537, 600)], TEAL, 1.8, d); g.lab(700, 592, "v_o48, measured", TEAL); g.line([(536, 480), (689, 480)], TEAL, 1.8, d); g.lab(612, 472, "PG", TEAL)
    g.line([(20, 668), (66, 668)], RED, 3.2); g.text(76, 673, "400 V power", 13.5, "start"); g.line([(200, 668), (246, 668)], ORG, 3.2); g.text(256, 673, "48 V power", 13.5, "start"); g.line([(370, 668), (416, 668)], TEAL, 1.8, d); g.text(426, 673, "signal", 13.5, "start"); return g


def f53(I, r):
    g = Flow(900, 1010, "Which main stage? Four questions"); c, R = 225, 500
    g.raw(f'<rect x="{c-170}" y="6" width="340" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, "400 V in, isolated output", 15, color="#fff", bold=True)
    Q = [(["*Less than 100 W?"], "[N1]", "FLYBACK", ["One switch, one magnetic part", f"The switch must block|{r['B_430']['v_max']:.0f} V", "Here|12 V, 24 W, the auxiliary supply"], "bat"),
         (["*Less than 300 W, and as", "*few parts as possible?"], "[N2]", "TWO-SWITCH FORWARD", ["Two switches; the core resets itself", f"Flux in one direction only|{1e3*r['C']['B_max']:.0f} mT", f"At 1000 W|{eff(I, 1)}"], "ctl"),
         (["*May the switches close", "*while voltage is on them?"], "[N3]", "HALF OR FULL BRIDGE", ["The core works in both directions", f"Half bridge, 1000 W|{eff(I, 2)}", f"Full bridge, 1000 W|{eff(I, 3)}"], "ctl"),
         (["*Must the output or the input", "*voltage change a lot?"], "[N4]", "PHASE-SHIFTED FULL BRIDGE", ["Fixed frequency, wide range", f"Closes at 0 V only above|{I['I_ozvs']:.1f} A", f"At 1000 W|{eff(I, 4)}"], "ctl")]
    y = 66; g.line([(c, 40), (c, y - 1)], INK, 2)
    for t, n, name, rows, kind in Q:
        g.diamond(c, y + 62, 410, 124, t, size=15); g.line([(c + 205, y + 62), (R - 1, y + 62)], GREEN, 2); g.lab((c + 205 + R) / 2, y + 54, "yes", GREEN); g.card(R, y + 10, 392, 106, name, rows, kind, n); g.line([(c, y + 124), (c, y + 159)], INK, 2); g.lab(c + 10, y + 147, "no", RED, "start"); y += 160
    g.card(c - 205, y, 410, 166, "LLC CONVERTER", ["The input stays between|350 and 430 V", "The output stays at|48 V", f"Switches close at 0 V|at every load", f"At 1000 W|{eff(I, 0)}", f"Price: the frequency moves|{r['a']['f_350']/1e3:.0f} to {r['a']['f_430']/1e3:.0f} kHz", "Chosen for this supply|Iso.mode = 1"], "new", "[N5]", big=True)
    g.card(R, y, 392, 166, "WHAT ALL FIVE HAVE IN COMMON", ["Transformer [N6]|sets ratio and isolation", "Rectifier [N7]|two MOSFETs as diodes", "Control [N8]|regulates 48 V", "The model holds all five. The number", "Iso.mode (1 to 6) chooses one of them;", "6 is the LLC converter for long runs."], "bus"); g.h = int(y + 180); return g


def f54(I, r):
    g = Flow(900, 1000, "Start of topic 5: 12 V first, then 48 V"); c = 260; s, h = r["I"], r["i"]
    def card(y, t, rows, kind, w=400, no=None): H = 38 + 19 * len(rows) + 8; g.card(c - w / 2, y, w, H, t, rows, kind, no); return y + H
    def down(a, b, t=""):
        g.line([(c, a), (c, b - 1)], INK, 2)
        if t: g.lab(c + 10, (a + b) / 2 + 5, t, GREEN, "start")
    g.raw(f'<rect x="{c-130}" y="6" width="260" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, "Plug in, 230 V", 15, color="#fff", bold=True); down(40, 64); side = lambda y, t: g.lab(c + 212, y, t, GREY, "start")
    y = card(64, "FLYBACK STARTS", [f"Bus above|{I['V_a_lo']} V", f"Its current limit rises in|{ms(I['t_ssa'],0)}"], "bat", no="[N1]"); side(100, f"{ms(s['t_100'])} after the plug"); down(y, y + 24); y += 24
    g.diamond(c, y + 50, 400, 100, [f"*12 V above {I['V_aon']} V?"], size=15); side(y + 42, f"true after {ms(s['t_aux'])}"); down(y + 100, y + 128, "yes"); y = card(y + 128, "AUX_OK = 1", ["Gate drivers and controller have their 12 V", "Nothing switches yet: the bus is not ready"], "bat", no="[N1]"); down(y, y + 24); y += 24
    d = y + 58; g.diamond(c, d, 400, 116, ["*AUX_OK and BUS_OK", "*and no trip?", "BUS_OK comes from topic 4"], size=14.5); side(d - 8, f"true after {ms(s['t_ok'],0)}"); g.line([(c - 200, d), (24, d), (24, y - 40), (c - 201, y - 40)], RED, 2); g.lab(34, d - 10, "no: wait", RED, "start"); down(d + 58, d + 86, "yes")
    y = card(d + 86, "EN = 1, SOFT START", [f"Set point|0 to 48 V in {ms(I['t_ss'],0)}", f"First frequency|{kHz(I['f_max'])}", "The output follows the set point"], "new", no="[N8]"); down(y, y + 24); y += 24
    d = y + 50; g.diamond(c, d, 400, 100, [f"*v_48 above {I['V_pg']} V?"], size=15); side(d - 8, f"true {ms(s['t_pg']-s['t_ok'])} after BUS_OK"); down(d + 50, d + 78, "yes"); y = card(d + 78, "PG = 1", ["Topic 6 may take its current", f"Highest voltage of the start|{s['v_max']:.2f} V", f"Plug to full power|{ms(s['t_pg'],0)}"], "bat", no="[N8]")
    g.card(600, y - 141, 292, 141, "THE MAINS FAILS", ["C_BUS feeds the converter", f"Frequency falls to|{kHz(h['f'])}", f"48 V bus stays at|{h['v_48']:.2f} V", f"350 V after|{ms(h['t_350'])}", "Then BUS_OK = 0, EN = 0, PG = 0"], "hot", "[N5]"); g.line([(c + 200, y - 40), (599, y - 40)], ORG, 2); g.lab(530, y - 48, "later", ORG)
    g.h = int(y + 20); return g


def f55(I, r):
    g = Flow(900, 700, "Two faults, one latch"); L, R, W = 225, 675, 410; H_, h = r["H"], r["h"]
    def card(c, y, t, rows, kind, no=None, w=W): H = 38 + 19 * len(rows) + 8; g.card(c - w / 2, y, w, H, t, rows, kind, no); return y + H
    down = lambda c, a, b: g.line([(c, a), (c, b - 1)], INK, 2)
    for c, t in ((L, "The divider breaks"), (R, "Short circuit on the 48 V bus")): g.raw(f'<rect x="{c-170}" y="6" width="340" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, t, 15, color="#fff", bold=True); down(c, 40, 64)
    y = card(L, 64, "THE OUTPUT RISES", ["The divider reports only|76 %", "The controller pushes more and more", "The control loop cannot see its own fault"], "hot", "[N8]"); down(L, y, y + 26); a = card(L, y + 26, "VOLTAGE COMPARATOR", ["Own wire, directly at C_O", f"Level|{I['V_ovp']} V", f"Highest voltage in the model|{H_['v_max']:.2f} V"], "ask", "[N8]")
    y = card(R, 64, "THE CURRENT RISES", [f"Highest slope, 215 V at L_R|{430/2/I['L_r']*1e-6:.0f} A per µs", "C_O and C_48 feed the short circuit, too", f"16 A after|{h['t_16']*1e6:.1f} µs"], "hot", "[N5]"); down(R, y, y + 26); b = card(R, y + 26, "CURRENT COMPARATOR", ["Measures i_p, both directions", f"Level|{I['I_ocp'][0]} A", f"Highest current in the model|{h['i_max']:.1f} A"], "ask", "[N8]")
    y = max(a, b) + 30; g.line([(L, a), (L, y + 20), (279, y + 20)], INK, 2); g.line([(R, b), (R, y + 20), (621, y + 20)], INK, 2); y = card(450, y, "500 ns LATER: THE LATCH", ["TRIP_ISO = 1|stays at 1", "EN = 0|all gates of the main stage off", "TRIP_ALL = 1|topics 3 to 9 stop"], "bad", "[N8]", 340); g.line([(450, y), (450, y + 25)], INK, 2)
    g.card(20, y + 26, 860, 97, "AFTER THE TRIP", ["The flyback keeps running, so the controller can show the reason.", "There is no automatic restart: a short circuit would be fed again and again. Switch off, find the fault, switch on.", "This is the rule of the whole supply: one fault stops everything."], "ctl"); g.h = int(y + 136); return g


def f81():
    g = Flow(900, 440, "Pin to pin from topic 5 to topic 6")
    for x, w, k, t, s in ((10, 270, "new", "T05_Isolated_SMPS", "this topic"), (560, 330, "out", "T06_DC_DC_Converter", "next topic")):
        f, l = KIND[k]; g.raw(f'<rect x="{x}" y="10" width="{w}" height="420" rx="8" fill="{f}" stroke="{l}" stroke-width="2.2"/>'); g.text(x + w / 2, 36, t, 16, color=l, bold=True); g.text(x + w / 2, 55, s, 13, color=GREY)
    for y, a, b, n, c, dash in ((90, "VBUS48", "VBUS48", "input of the buck-boost stage", ORG, 0), (130, "SGND", "SGND", "0 V of the output side", BLUE, 0), (170, "12 V, 0 V", "VCC, 0 V", "gate drivers, controller", VIO, 0),
                                (240, "PG (Outport 3)", "EN", "soft start may begin", TEAL, 1), (280, "TRIP_ISO (Outport 5)", "TRIP", "gates off at once", TEAL, 1), (320, "v_o48 (Outport 1)", "v_in_m", "feedforward of the duty cycle", TEAL, 1)):
        g.line([(280, y), (559, y)], c, 1.8 if dash else 3.2, "7 5" if dash else None, head=bool(dash))
        for x in (280, 560): g.raw(f'<rect x="{x-7}" y="{y-7}" width="14" height="14" fill="#fff" stroke="{c}" stroke-width="2.4"/>')
        g.text(264, y + 5, a, 14.5, "end", c, True); g.text(576, y + 5, b, 14.5, "start", c, True); g.text(878, y + 5, n, 13.5, "end")
    g.text(420, 76, "power wires", 13, color=GREY); g.text(420, 226, "signals", 13, color=GREY)
    g.text(576, 388, "New output:  0 to 60 V, 0 to 20 A, 600 W", 13.5, "start"); g.text(576, 408, "for the bench, from topic 6", 13.5, "start"); return g


if __name__ == "__main__":
    import sys, json
    from pathlib import Path
    H = Path(__file__).resolve().parent; v = json.loads((H / "T05/model_values.json").read_text(encoding="utf-8")); r = json.loads((H.parents[1] / "02_Simulations_and_Calculations/Results_and_Reports/T05_results.json").read_text(encoding="utf-8"))
    for n, g in (("f52", f52(v["Iso"], v["Bus"], r)), ("f53", f53(v["Iso"], r)), ("f54", f54(v["Iso"], r)), ("f55", f55(v["Iso"], r)), ("f81", f81())): (Path(sys.argv[1]) / f"{n}.svg").write_text(g.svg(), encoding="utf-8")
