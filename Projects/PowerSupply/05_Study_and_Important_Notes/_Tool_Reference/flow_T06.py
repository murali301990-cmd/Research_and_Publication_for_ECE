"""Flowcharts of topic 6 as vector drawings: f62 inside topic 6, f63 which leg switches, f64 what the battery converter does, f65 two faults, f81 pin to pin to topic 7.

The overview of all 13 topics is f11 of flow_T01. Every number comes from the workspace values of the model (T06/model_values.json) and from the tests (T06_results.json).
"""
from flow_T01 import Flow, KIND, INK, BROWN, BLUE, GREEN, TEAL, RED, VIO, GREY

ORG = "#c05a00"
ms = lambda v, n=1: f"{v*1e3:.{n}f} ms"
us = lambda v, n=0: f"{v*1e6:.{n}f} µs"


def f62(D, W, r):
    g = Flow(900, 716, "Inside topic 6: two converters on the 48 V bus, and their control"); d = "6 4"; A, B, E, e = r["A"], r["B"], r["E"], r["e"]
    g.text(8, 20, "FROM TOPIC 5", 13, "start", ORG, True); g.text(196, 20, "BENCH STAGE, TWO PHASES", 13, "start", RED, True); g.text(732, 20, "TO THE USER", 13, "start", GREY, True)
    g.card(8, 34, 134, 143, "48 V BUS", ["48 V, 1000 W", f"Stop|{D['V_ilo']:.0f} V", f"Trip|{D['V_ihi']:.0f} V", "Without mains:", f"pack holds|{D['V_ups']:.0f} V"], "hot", 5)
    g.card(196, 34, 196, 143, "BUCK STAGE", ["Q1, Q2|4.9 mΩ", f"L1|{D['L']*1e6:.0f} µH, {D['I_sat']:.0f} A", f"Current at 24 V|{A['i_L']:.1f} A", f"Ripple|{A['dI']:.1f} A", f"C_IN|{D['C_in']*1e6:.0f} µF"], "new", "[N1]", big=True)
    g.card(446, 34, 196, 143, "BOOST STAGE", ["Q3, Q4|4.9 mΩ", f"C_OUT|{D['C_out']*1e6:.0f} µF", f"Current at 60 V|{B['i_L']:.1f} A", f"Output ripple|{1e3*B['pp_o']:.0f} mV", f"Zero, right half|{D['f_rhp'][3]/1e3:.0f} kHz"], "new", "[N2]", big=True)
    g.card(732, 34, 160, 105, "BENCH OUTPUT", [f"Voltage|0 to {D['V_omax']:.0f} V", f"Current|0 to {D['I_omax']:.0f} A", f"Power|{D['P_omax']:.0f} W"], "out")
    g.card(196, 214, 446, 105, "SECOND PHASE, GATE DRIVERS", ["Works half a cycle later than phase 1|130 kHz", f"Ripple at 12 V output|{r['a']['pp1']:.1f} A alone, {r['a']['pp2']:.1f} A together", f"Dead time of every leg|{D['t_dead']*1e9:.1f} ns"], "new", "[N4]")
    g.line([(142, 74), (195, 74)], ORG, 3.2); g.line([(168, 74), (168, 260), (195, 260)], ORG, 3.2); g.line([(392, 100), (445, 100)], INK, 2.6); g.lab(419, 92, "LX", INK); g.line([(642, 74), (731, 74)], RED, 3.2); g.lab(686, 66, "VBB", RED); g.line([(642, 260), (690, 260), (690, 76)], RED, 3.2)
    g.card(100, 376, 226, 143, "MODES, CLOCK, PULSES", [f"Below {(1-D['h_on'])*48:.0f} V|leg A switches", f"Near 48 V|both legs", f"Above {(1+D['h_off'])*48:.0f} V|leg B switches", "The comparator ends the pulse", f"Slope|{D['m_a']*1e-6:.0f} A/µs"], "ctl", "[N3]")
    g.card(394, 376, 212, 143, "BENCH CONTROL", ["Current mode|chosen", f"Loop|{D['f_x'][0]/1e3:.1f} kHz, {D['PM'][0]:.0f}°", f"Limit, each cycle|{D['I_lim']:.0f} A", f"Trips|{D['V_bbov']:.0f} V, {D['I_trip']:.0f} A", f"Ramp|{ms(D['t_ss'],0)} for 60 V"], "ctl", "[N6]")
    g.card(674, 376, 218, 143, "BATTERY CONTROL", [f"Charge|{D['I_bcc']:.0f} A up to {D['V_cv']:.1f} V", f"Full|below {D['I_end']:.0f} A", f"Without mains|hold {D['V_ups']:.0f} V", f"Discharge|{D['I_blim']:.0f} A at most", f"Trips|{D['V_pkov']:.0f} V, {D['I_btr']:.0f} A"], "ctl", "[N7]")
    g.card(196, 566, 410, 105, "BATTERY CONVERTER, BOTH DIRECTIONS", ["Q5 to Q8, L_B|the same parts once more", f"Charging, into the pack|{E['i_pk']:.1f} A", f"Without mains, in the choke|{e['i_back']:.1f} A".replace("-", "−")], "new", "[N5]", big=True)
    g.card(732, 566, 160, 105, "BATTERY PACK", ["16 LiFePO4 cells", f"{D['V_bat'][1]} V, {W['Q_pk']:.0f} Ah", "topic 7"], "bat", 7)
    g.line([(60, 177), (60, 620), (195, 620)], ORG, 3.2); g.lab(70, 610, "48 V", ORG, "start"); g.line([(606, 620), (731, 620)], GREEN, 3.2); g.lab(668, 612, "PACK", GREEN)
    g.line([(250, 376), (250, 320)], TEAL, 1.8, d); g.lab(258, 352, "w_A, w_B", TEAL, "start"); g.line([(394, 440), (327, 440)], TEAL, 1.8, d); g.lab(360, 432, "m, i_cmd", TEAL); g.line([(606, 440), (673, 440)], TEAL, 1.8, d); g.lab(640, 432, "RUN", TEAL); g.line([(220, 519), (220, 565)], TEAL, 1.8, d); g.lab(228, 546, "theta", TEAL, "start")
    g.line([(700, 519), (700, 544), (560, 544), (560, 565)], TEAL, 1.8, d); g.lab(630, 536, "m_b", TEAL); g.line([(840, 139), (840, 375)], TEAL, 1.8, d); g.line([(840, 346), (500, 346), (500, 375)], TEAL, 1.8, d); g.lab(740, 338, "v_out, i_out", TEAL); g.line([(840, 566), (840, 520)], TEAL, 1.8, d); g.lab(832, 548, "v_pk, i_pk", TEAL, "end")
    for x, c, t, q in ((20, ORG, "48 V power", None), (180, RED, "bench output", None), (350, GREEN, "battery", None), (480, TEAL, "signal", d)): g.line([(x, 698), (x + 46, 698)], c, 1.8 if q else 3.2, q); g.text(x + 56, 703, t, 13.5, "start")
    return g


def f63(D, r):
    g = Flow(900, 650, "Which leg switches? Two questions in every control step"); c, R = 225, 500
    g.raw(f'<rect x="{c-170}" y="6" width="340" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, "Every 15.4 µs:  m = V_out / V_in", 15, color="#fff", bold=True); g.line([(c, 40), (c, 65)], INK, 2)
    Q = [(["*Is m closer to 1", f"*than {D['h_on']:.2f}?"], "BOTH LEGS SWITCH", ["Every leg gets at least|8 % of a cycle", f"48 V to 48 V, leg A is on|{r['c1']['d_A']:.2f}", f"48 V to 48 V, leg B is on|{r['c1']['d_B']:.2f}", f"Choke current|{r['c1']['i_L']:.1f} A, classical {r['c2']['i_L']:.1f} A"], "new"),
         (["*Is m below 1?"], "BUCK REGION", ["Leg A switches, Q4 stays on|d_A = m", f"24 V from 48 V, leg A is on|{r['A']['d_A']:.2f}", f"Choke current|{r['A']['i_L']:.1f} A", f"Heat of the stage, conduction|{r['A']['P_all']:.1f} W"], "bat")]
    y = 66
    for t, n, rows, k in Q:
        g.diamond(c, y + 64, 410, 128, t, size=15); g.line([(c + 205, y + 64), (R - 1, y + 64)], GREEN, 2); g.lab((c + 205 + R) / 2, y + 56, "yes", GREEN); g.card(R, y + 2, 392, 124, n, rows, k); g.line([(c, y + 128), (c, y + 163)], INK, 2); g.lab(c + 10, y + 151, "no", RED, "start"); y += 164
    g.card(c - 205, y, 410, 124, "BOOST REGION", ["Q1 stays on, leg B switches|d_B = 1 − 1/m", f"60 V from 48 V, leg B is on|{r['B']['d_B']:.2f}", f"Choke current|{r['B']['i_L']:.1f} A", f"Heat of the stage, conduction|{r['B']['P_all']:.1f} W"], "hot")
    g.card(R, y, 392, 124, "NO JUMP BETWEEN THE REGIONS", ["Limits|0.08 on, 0.10 off", "Both duty cycles come from one rule,", "so the ratio V_out / V_in stays the same", f"Largest distance to the set point|{r['C']['e']:.2f} V"], "ctl")
    y += 150; g.card(20, y, 872, 86, "AND WHO ENDS THE PULSE?", ["Current mode: the comparator ends the pulse of leg A while m is below 1, and the pulse of leg B from 1 on. The other leg gets its time", "from the rule above. Voltage mode: both legs get their time from the rule."], "ask", "[N3]"); g.h = y + 98; return g


def f64(D, W, r):
    g = Flow(900, 980, "What does the battery converter do now? The smallest wish decides"); c, R = 225, 500; e, H = r["e"], r["H"]
    g.raw(f'<rect x="{c-170}" y="6" width="340" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, "Every 15.4 µs, EN_B = 1", 15, color="#fff", bold=True); g.line([(c, 40), (c, 65)], INK, 2)
    Q = [(["*Does the bus fall", f"*to {D['V_ups']:.0f} V?"], "THE PACK FEEDS THE BUS", ["Wish|u_bus becomes negative", f"Choke current at 600 W|{e['i_back']:.1f} A".replace("-", "−"), f"Lowest bus voltage|{e['v_min']:.1f} V", f"The current turns round after|{us(e['t_turn'])}"], "hot"),
         (["*Is the pack full?"], "PAUSE", ["Wish|i_cc = 0", "FULL = 1|stays", f"Charging starts again below|{D['V_re']:.1f} V"], "ctl"),
         (["*Is less power left", f"*than {D['I_bcc']:.0f} A need?"], "CHARGE WITH THE REST", ["Wish|i_power", f"1000 − 600/0.94 − {D['P_bus']:.0f}|{D['P_sur']:.0f} W", f"Current in the model|{e['i_before']:.1f} A"], "bat"),
         (["*Is the pack", f"*at {D['V_cv']:.1f} V?"], "CONSTANT VOLTAGE", ["Wish|u_cv falls step by step", f"Highest voltage in the model|{H['v_max']:.2f} V", f"Full when the current stays|below {D['I_end']:.0f} A"], "new")]
    y = 66
    for t, n, rows, k in Q:
        g.diamond(c, y + 62, 410, 124, t, size=15); g.line([(c + 205, y + 62), (R - 1, y + 62)], GREEN, 2); g.lab((c + 205 + R) / 2, y + 54, "yes", GREEN); h = 48 + 19 * len(rows); g.card(R, y + 62 - h / 2, 392, h, n, rows, k); g.line([(c, y + 124), (c, y + 159)], INK, 2); g.lab(c + 10, y + 147, "no", RED, "start"); y += 160
    g.card(c - 205, y, 410, 105, "CONSTANT CURRENT", [f"Wish|i_cc = {D['I_bcc']:.0f} A", f"{D['I_bcc']:.0f} A into {W['Q_pk']:.0f} Ah|0.2 C, about 5 hours", f"Current in the model|{H['i_cc']:.2f} A"], "new", big=True)
    g.card(R, y, 392, 105, "NOBODY GIVES AN ORDER", ["All four wishes are calculated all the time.", "The smallest one is used, so the change", "from one to the next has no jump."], "ask", "[N7]"); g.h = y + 118; return g


def f65(D, r):
    g = Flow(900, 640, "Two faults at the bench output, two answers"); L, R, W = 225, 675, 410; i, s = r["i"], r["I"]
    def card(c, y, t, rows, kind, no=None, w=W): H = 38 + 19 * len(rows) + 8; g.card(c - w / 2, y, w, H, t, rows, kind, no); return y + H
    down = lambda c, a, b: g.line([(c, a), (c, b - 1)], INK, 2)
    for c, t in ((L, "The output divider breaks"), (R, "Short circuit at the output")): g.raw(f'<rect x="{c-170}" y="6" width="340" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, t, 15, color="#fff", bold=True); down(c, 40, 64)
    a = card(L, 64, "THE OUTPUT RISES", ["The divider reports only|80 %", "The controller pushes more and more", "It cannot see its own fault"], "hot", "[N6]"); down(L, a, a + 26); a = card(L, a + 26, "VOLTAGE COMPARATOR", ["Own wire, directly at the output", f"Level|{D['V_bbov']:.0f} V", f"Highest voltage in the model|{i['v_max']:.2f} V"], "ask", "[N6]"); down(L, a, a + 26); a = card(L, a + 26, "TRIP", ["TRIP_DC = 1|stays at 1", f"All gates off after|{i['dt']*1e6:.2f} µs", "Battery converter|off, too", "TRIP_ALL = 1|topics 3 to 9 stop"], "bad", "[N6]")
    b = card(R, 64, "THE VOLTAGE BREAKS DOWN", [f"C_OUT gives for a moment|{s['i_first']:.0f} A", "The controller asks for|more current", f"Its output is limited to|{D['I_lim']:.0f} A"], "hot", "[N2]"); down(R, b, b + 26); b = card(R, b + 26, "LIMIT IN EVERY CYCLE", ["Comparator ends the pulse at|18 A", f"Highest choke current|{s['i_max']:.2f} A", f"Current into the short circuit|{s['i_out']:.0f} A"], "new", "[N3]"); down(R, b, b + 26); b = card(R, b + 26, "NO TRIP", ["OUT_OK = 0|the user sees it", f"48 V bus stays at|{s['v_bus']:.1f} V", "Short circuit gone|the output comes back", f"Only above {D['I_trip']:.0f} A|trip, as on the left"], "bat", "[N6]")
    y = max(a, b) + 26; g.card(20, y, 860, 97, "WHY TWO ANSWERS?", ["A short circuit at a bench supply is normal work: a user touches two wires. The supply must live with it and come back.", "An overvoltage is a fault inside the supply: something is broken. Nobody may switch on again before it is found.", "The rule stays: one trip stops everything."], "ctl"); g.h = int(y + 110); return g


def f81():
    g = Flow(900, 440, "Pin to pin from topic 6 to topic 7")
    for x, w, k, t, s in ((10, 270, "new", "T06_DC_DC_Conversion", "this topic"), (560, 330, "bat", "T07_Battery_Pack", "next topic")):
        f, l = KIND[k]; g.raw(f'<rect x="{x}" y="10" width="{w}" height="420" rx="8" fill="{f}" stroke="{l}" stroke-width="2.2"/>'); g.text(x + w / 2, 36, t, 16, color=l, bold=True); g.text(x + w / 2, 55, s, 13, color=GREY)
    for y, a, b, n, c, back in ((90, "PACK", "PACK+", "plus of the cell stack", GREEN, None), (130, "SGND", "PACK−", "minus, 0 V of the 48 V side", BLUE, None),
                                (200, "v_pk, i_pk (Outport)", "v_pk, i_pk", "for the charge counter", TEAL, 0), (240, "FULL (Outport)", "FULL", "the counter goes to 100 %", TEAL, 0), (280, "BAT_OK (Inport)", "BAT_OK", "pack may be used", TEAL, 1)):
        p = [(280, y), (559, y)]; g.line(p[::-1] if back else p, c, 3.2 if back is None else 1.8, None if back is None else "7 5", head=back is not None)
        for x in (280, 560): g.raw(f'<rect x="{x-7}" y="{y-7}" width="14" height="14" fill="#fff" stroke="{c}" stroke-width="2.4"/>')
        g.text(264, y + 5, a, 14.5, "end", c, True); g.text(576, y + 5, b, 14.5, "start", c, True); g.text(878, y + 5, n, 13.5, "end")
    g.text(420, 76, "power wires", 13, color=GREY); g.text(420, 186, "signals", 13, color=GREY)
    g.text(576, 340, "Topic 7 replaces the simple pack of this model:", 13.5, "start"); g.text(576, 360, "a voltage that depends on the charge, and 30 mΩ.", 13.5, "start"); g.text(26, 340, "Limits of the converter:", 13.5, "start"); g.text(26, 360, "4 A in, 20 A out (choke),", 13.5, "start"); g.text(26, 380, "55.2 V charging, 40 V empty", 13.5, "start"); return g


if __name__ == "__main__":
    import sys, json
    from pathlib import Path
    H = Path(__file__).resolve().parent; v = json.loads((H / "T06/model_values.json").read_text(encoding="utf-8")); r = json.loads((H.parents[1] / "02_Simulations_and_Calculations/Results_and_Reports/T06_results.json").read_text(encoding="utf-8")); D, W = v["Dc"], v["Down"]
    for n, g in (("f62", f62(D, W, r)), ("f63", f63(D, r)), ("f64", f64(D, W, r)), ("f65", f65(D, r)), ("f81", f81())): (Path(sys.argv[1]) / f"{n}.svg").write_text(g.svg(), encoding="utf-8")
