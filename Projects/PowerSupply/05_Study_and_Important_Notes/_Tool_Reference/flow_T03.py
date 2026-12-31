"""Flowcharts of topic 3 as vector drawings: f32 inside topic 3, f33 which PFC stage for which job, f34 one switching cycle, f35 start and stop, f81 pin to pin.

The overview of all 13 topics is f11 of flow_T01. Every number comes from the workspace values of the model (T03/model_values.json) and from the tests (T03_results.json).
"""
from flow_T01 import Flow, KIND, INK, BROWN, BLUE, GREEN, TEAL, RED, VIO, GREY

ORG, DARK = "#c05a00", "#3f4a57"
u = lambda v: f"{v*1e6:.0f} µH"


def f32(P, A, r):
    g = Flow(900, 822, "Inside topic 3: four power stages, one controller")
    X, W, H = 210, 372, 124; y = [34, 172, 310, 448]
    g.text(X + W / 2, 20, "ONE OF FOUR POWER STAGES, CHOSEN BY Pfc.mode", 13, color=GREY, bold=True)
    g.card(X, y[0], W, H, "BOOST, CONTINUOUS, mode 1: USED HERE", [f"Parts|L1, Q1, D5; D6 for the start", f"Choke at the crest|{u(P['L_pk'])}, {P['N_1']:.0f} turns", f"Highest current|{P['i_top']:.1f} A at 85 V", "Mode 5|the same, averaged, for long runs"], "new", "[N1]", big=True)
    g.card(X, y[1], W, H, "CRITICAL CONDUCTION, mode 2", ["Parts|L3, Q3, D3", f"Power here|{P['P_3']:.0f} W", f"Peak current|{P['i_pk3']:.1f} A, twice the mains crest", f"Frequency|{P['f_3lo']/1e3:.0f} to {P['f_3hi']/1e3:.0f} kHz"], "ctl", "[N3]")
    g.card(X, y[2], W, H, "TWO PHASES, mode 3", ["Parts|L4A, L4B, Q4A, Q4B, D4A, D4B", f"Ripple of one phase|{P['dI_4']:.2f} A", f"Ripple of the sum|{P['dI_4s']:.2f} A", "Pays above|1.5 to 2 kW"], "ask", "[N4]")
    g.card(X, y[3], W, H, "TOTEM POLE, mode 4: UPGRADE", ["Parts|Q51 to Q54, L5, no bridge", f"Conduction loss|{P['P_cond5']:.0f} W instead of {P['P_cond1']:.0f} W", "Needs|SiC or GaN for Q51 and Q52", "Works from|topic 1, without topic 2"], "bat", "[N5]")
    g.card(8, 34, 150, 124, "FRONT-END", ["diode bridge, C_IN", "RECT+", f"|0 to {A['V_pk_max']:.0f} V"], "hot", 2); g.card(8, 448, 150, 124, "MAINS INPUT", ["mains after the filter", "L, N", "|85 to 265 V"], "hot", 1)
    g.card(690, 172, 202, 124, "HIGH-VOLTAGE BUS", ["BUS+, PGND", "|400 V", "C_BUS", "|820 µF"], "bus", 4)
    for q in (0, 1, 2): m = y[q] + H / 2; on = q == 0; g.line([(184, m), (X - 1, m)] if q else [(158, m), (X - 1, m)], ORG, 3.2 if on else 1.8, None if on else "6 4")
    g.line([(184, y[0] + H / 2), (184, y[2] + H / 2)], ORG, 1.8, "6 4", head=False); g.line([(158, y[3] + H / 2), (X - 1, y[3] + H / 2)], BROWN, 1.8, "6 4")
    for q in range(4): m = y[q] + H / 2; on = q == 0; g.line([(X + W, m), (640, m)], RED, 3.2 if on else 1.8, None if on else "6 4", head=False)
    g.line([(640, y[0] + H / 2), (640, 234)], RED, 3.2, head=False); g.line([(640, 234), (640, y[3] + H / 2)], RED, 1.8, "6 4", head=False); g.line([(640, 234), (689, 234)], RED, 3.2)
    b = 622
    g.card(8, b, 206, 144, "START AND STOP", ["Soft start|" + f"{P['t_ramp']*1e3:.0f} ms", f"Current trip|{P['I_trip']:.0f} A", f"Voltage trip|{P['V_ovp']:.0f} V", f"Pause|{P['V_soft']:.0f} V", "Checks|all the time"], "bad", "[N8]")
    g.card(262, b, 196, 144, "VOLTAGE LOOP", [f"Crossover|{P['f_cv']:.1f} Hz", "Notch|100 Hz", "Divides by|V_RMS²", f"Step|{P['Ts_v']*1e6:.0f} µs", f"Limit|{A['P_lim']:.0f} W"], "bat", "[N7]")
    g.card(506, b, 196, 144, "CURRENT LOOP", [f"Crossover|{P['f_ci']/1e3:.0f} kHz", f"Phase margin|{P['PM_i']:.0f}°", f"Delay|{P['T_d']*1e6:.1f} µs", "Step|15.4 µs", f"Highest d|{P['d_max']:.2f}"], "bat", "[N6]")
    g.card(742, b, 150, 144, "SIZING METER", ["RMS currents", "Heat", "Temperatures", "of L1, Q1, D5", f"Q1 now|{r['A']['T_Q']:.0f} °C"], "bus", "[N2]")
    g.line([(214, 680), (261, 680)], TEAL, 1.8); g.lab(237, 672, "V_ref", TEAL); g.line([(214, 730), (261, 730)], TEAL, 1.8); g.lab(237, 722, "RUN", TEAL)
    g.line([(458, 700), (505, 700)], TEAL, 1.8); g.lab(482, 692, "g", TEAL); g.line([(604, b), (604, 598), (396, 598), (396, 573)], TEAL, 1.8); g.lab(612, 612, "d, pwm to all power stages", TEAL, "start")
    g.line([(110, b), (110, 598), (300, 598), (300, 573)], TEAL, 1.8); g.lab(118, 612, "GATE_EN to all stages", TEAL, "start"); g.line([(741, 700), (703, 700)], TEAL, 0.01, head=False)
    g.line([(20, 796), (66, 796)], RED, 3.2); g.text(76, 801, "path of this supply", 13.5, "start"); g.line([(230, 796), (276, 796)], RED, 1.8, "6 4"); g.text(286, 801, "alternative, link open", 13.5, "start"); g.line([(460, 796), (506, 796)], TEAL, 1.8); g.text(516, 801, "signal", 13.5, "start")
    return g


def f33(P, A, F):
    g = Flow(900, 900, "Which PFC stage for which job")
    c = 230; R = 520; W = 370
    def ask(y, lines): g.diamond(c, y + 58, 400, 116, lines, size=14.5)
    def yes(y): g.line([(c + 200, y + 58), (R - 1, y + 58)], GREEN, 2); g.lab(c + 212, y + 50, "yes", GREEN, "start")
    def no(y1, y2): g.line([(c, y1), (c, y2 - 1)], INK, 2); g.lab(c + 10, (y1 + y2) / 2 + 5, "no", RED, "start")
    g.raw(f'<rect x="{c-130}" y="6" width="260" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, "Mains in, 400 V out", 15, color="#fff", bold=True); g.line([(c, 40), (c, 59)], INK, 2)
    Y = [60, 214, 368, 522, 676]
    Q = [["*Less than 75 W?", "class D of the harmonics", "standard starts there"], ["*Less than about 300 W?"], ["*Is every watt of heat", "*expensive?", f"bridge, Q1 and D5: {P['P_cond1']:.0f} W"], ["*More than about 2 kW,", "*or very flat?"]]
    C = [("NO PFC NEEDED", ["Bridge and capacitor of topic 2", "But count the current of all units together"], "ctl", None),
         ("CRITICAL CONDUCTION, mode 2", [f"No recovery loss; peak current = 2 · crest, {P['i_pk3']:.1f} A", "Small choke; the frequency changes"], "ctl", "[N3]"),
         ("TOTEM POLE, mode 4", [f"{P['P_cond5']:.0f} W instead of {P['P_cond1']:.0f} W at 85 V", "Needs SiC or GaN, four drivers, dead time"], "bat", "[N5]"),
         ("TWO PHASES, mode 3", [f"Ripple of the sum {P['dI_4s']:.1f} A instead of {P['dI_4']:.1f} A", "Two chokes, each for half the current"], "ask", "[N4]")]
    for k in range(4):
        ask(Y[k], Q[k]); yes(Y[k]); g.card(R, Y[k] + 14, W, 92, C[k][0], C[k][1], C[k][2], C[k][3]); no(Y[k] + 116, Y[k + 1])
    g.card(c - 200, Y[4], 400, 92, "BOOST, CONTINUOUS CURRENT, mode 1", ["One switch, one SiC diode, 65 kHz", f"The choice of this supply, {A['P_in']:.0f} W at 85 V"], "new", "[N1]", big=True)
    g.line([(c, Y[4] + 92), (c, 799)], INK, 2)
    g.card(c - 200, 800, 400, 92, "THEN CHECK THE LIGHT LOAD", [f"Below {P['P_crit']:.0f} W at 85 V the current has pauses", "The duty cycle falls, the current loop must allow it"], "bad")
    g.card(R, 676, W, 182, "WHAT ALL FOUR STAGES SHARE", ["Bus|400 V, above the crest of 265 V", f"Duty cycle|D = 1 − v / 400 V, {P['D_pk']:.2f} at the crest", "Current|follows the mains voltage", "Outer loop|slow, below 20 Hz", "Inner loop|fast, some kHz", f"Trips|{P['I_trip']:.0f} A and {P['V_ovp']:.0f} V", "Start|only after K1 has closed"], "hot")
    return g


def f34(P, A):
    g = Flow(900, 760, "What the controller does in one switching cycle of 15.4 µs")
    c, W = 300, 480
    g.raw(f'<rect x="{c-150}" y="6" width="300" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, "Middle of the on-time", 15, color="#fff", bold=True)
    B = [("SAMPLE", ["v_in, i_L and v_bus, all at the same moment", "Here i_L is exactly the average of its ripple"], "bus", "[N6]"),
         ("REFERENCE", ["i_ref = g · v_in", "g comes from the voltage loop, P / V_RMS²"], "ask", "[N6]"),
         ("PI CONTROLLER", [f"K_p · error + sum: K_p = {P['Kp_i']:.4f} per A", f"The sum stays inside ± {P['d_int']:.1f}"], "bat", "[N6]"),
         ("FEEDFORWARD", ["Adds 1 − v_in / v_bus", "The loop only has to correct the rest"], "bat", "[N6]"),
         ("LIMIT", [f"d from 0 to {P['d_max']:.2f}", "The choke always gets time to discharge"], "ask", "[N6]"),
         ("WAIT ONE CYCLE", ["The new d is valid from the next middle of the on-time", f"With the hold of the PWM: {P['T_d']*1e6:.1f} µs delay"], "ctl", "[N6]"),
         ("COMPARE WITH THE TRIANGLE", ["Q1 is on while d is above the triangle", "Two edges, always centred on the sample"], "new", "[N6]")]
    y = 62; H = 82
    g.line([(c, 40), (c, y - 1)], INK, 2)
    for k, (t, rows, kind, no) in enumerate(B):
        g.card(c - W / 2, y, W, H, t, rows, kind, no)
        if k < len(B) - 1: g.line([(c, y + H), (c, y + H + 17)], INK, 2)
        y += H + 18
    e = y - 18 - H / 2
    g.line([(c - W / 2, e), (24, e), (24, 23), (c - 151, 23)], GREEN, 2); g.lab(34, 52, "next cycle", GREEN, "start")
    g.card(590, 162, 302, 152, "EVERY TENTH CYCLE", ["error = V_ref − v_bus, through the notch", f"P = K_p · error + sum, {P['Kp_v']:.1f} W per V", f"P from 0 to {A['P_lim']:.0f} W", "g = P / V_RMS²", f"Crossover|{P['f_cv']:.1f} Hz"], "bat", "[N7]"); g.line([(590, 212), (541, 212)], TEAL, 1.8); g.lab(566, 204, "g", TEAL)
    g.card(590, 562, 302, 164, "ALWAYS, WITHOUT PROCESSOR", ["Two comparators watch i_L and v_bus", f"i_L above {P['I_trip']:.0f} A|gates off", f"v_bus above {P['V_ovp']:.0f} V|gates off", f"From event to gate|{P['t_trip']*1e9:.0f} ns", "The trip stays until the supply is", "switched off"], "bad", "[N8]")
    g.line([(590, 700), (541, 700)], RED, 2); g.lab(566, 692, "off", RED)
    return g


def f35(P, A, D, r):
    g = Flow(900, 850, "Start-up and protection of [N8]")
    c = 260; h = r["H"]
    def card(y, t, rows, kind, w=400): H = 38 + 19 * len(rows) + 6; g.card(c - w / 2, y, w, H, t, rows, kind); return y + H
    def down(a, b, s="", col=GREEN):
        g.line([(c, a), (c, b - 1)], INK, 2)
        if s: g.lab(c + 10, (a + b) / 2 + 4, s, col, "start")
    g.raw(f'<rect x="{c-100}" y="6" width="200" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, "Plug in", 15, color="#fff", bold=True)
    y = card(64, "BUS FILLS THROUGH D6", ["PFC_EN = 0, all gates off", "R_INR of topic 1 limits the current"], "hot"); down(40, 64); g.lab(c + 212, 104, f"bus reaches {h['v0']:.0f} V", GREY, "start")
    down(y, y + 28); y += 28; g.diamond(c, y + 50, 340, 100, ["*PFC_EN = 1?", "topic 1: mains good, K1 closed"], size=14.5); g.lab(c + 182, y + 42, f"after {h['t_run']*1e3:.0f} ms", GREY, "start"); y += 100
    down(y, y + 28, "yes"); y = card(y + 28, "SOFT START", [f"V_ref starts at the present bus voltage", f"Slope|{P['S_ref']/1e3:.1f} V per ms", f"From 120 V to 400 V|{P['t_ramp']*1e3:.0f} ms"], "new"); g.lab(c + 212, y - 46, f"at 230 V ready after {(h['t_ref']-h['t_run'])*1e3:.0f} ms", GREY, "start")
    down(y, y + 26); y = card(y + 26, "RUN", ["Both loops work, V_ref = 400 V", f"LLC converter starts at|{D['V_ld_on']:.0f} V", f"LLC converter stops below|{D['V_ld_off']:.0f} V"], "bat"); y0 = y - 55
    down(y, y + 26); y += 26; ya = y + 50; g.diamond(c, ya, 360, 100, [f"*v_bus above {P['V_soft']:.0f} V?", "for example the load was lost"], size=14.5)
    g.line([(c + 180, ya), (599, ya)], ORG, 2); g.lab(c + 192, ya - 8, "yes", ORG, "start"); g.card(600, ya - 46, 292, 92, "PAUSE, NO LATCH", ["Gates off, the loops keep running", f"Goes on below|{P['V_soft_ok']:.0f} V"], "ask")
    y = ya + 50; down(y, y + 26, "no"); yb = y + 26 + 58; g.diamond(c, yb, 400, 116, [f"*i_L above {P['I_trip']:.0f} A", f"*or v_bus above {P['V_ovp']:.0f} V?", "comparators, always active"], size=14.5)
    g.line([(c + 200, yb), (599, yb)], RED, 2); g.lab(c + 212, yb - 8, "yes", RED, "start"); g.card(600, yb - 46, 292, 111, "TRIP, LATCHED", [f"Gates off after|{P['t_trip']*1e9:.0f} ns", "TRIP = 1 stops the LLC converter too", "Reset|only by a new start"], "bad")
    g.line([(c - 200, yb), (24, yb), (24, y0), (c - 201, y0)], GREEN, 2); g.lab(34, yb - 8, "no", GREEN, "start")
    g.line([(746, ya - 46), (746, y0), (c + 201, y0)], ORG, 2); g.lab(738, y0 - 8, "run again", ORG, "end")
    g.h = int(yb + 74)
    return g


def f81():
    g = Flow(900, 420, "Pin to pin from topic 3 to topic 4")
    for x, w, k, t, s in ((10, 270, "new", "T03_PFC_Stage", "this topic"), (560, 330, "bus", "T04_High_Voltage_Bus", "next topic")):
        f, l = KIND[k]; g.raw(f'<rect x="{x}" y="10" width="{w}" height="400" rx="8" fill="{f}" stroke="{l}" stroke-width="2.2"/>'); g.text(x + w / 2, 36, t, 16, color=l, bold=True); g.text(x + w / 2, 55, s, 13, color=GREY)
    for y, a, b, n, c, dash in ((90, "BUS", "BUS+", "plus pole of C_BUS", RED, 0), (130, "PGND", "PGND", "minus pole of C_BUS", DARK, 0), (170, "PE", "PE", "heatsink, never to PGND", GREEN, 0),
                                (240, "v_bus (Outport 1)", "v_bus", "power good, LLC start", TEAL, 1), (280, "TRIP (Outport 6)", "TRIP", "stops topics 4 and 5", TEAL, 1), (320, "P_cmd (Outport 5)", "P_cmd", "load share, display", TEAL, 1)):
        g.line([(280, y), (559, y)], c, 1.8 if dash else 3.2, "7 5" if dash else None, head=bool(dash))
        for x in (280, 560): g.raw(f'<rect x="{x-7}" y="{y-7}" width="14" height="14" fill="#fff" stroke="{c}" stroke-width="2.4"/>')
        g.text(264, y + 5, a, 14.5, "end", c, True); g.text(576, y + 5, b, 14.5, "start", c, True); g.text(878, y + 5, n, 13.5, "end")
    g.text(420, 76, "power wires", 13, color=GREY); g.text(420, 226, "signals", 13, color=GREY)
    g.text(576, 366, "New outputs:  400 V to topics 5 and 9,", 13.5, "start"); g.text(576, 386, "energy for a mains gap", 13.5, "start")
    return g
