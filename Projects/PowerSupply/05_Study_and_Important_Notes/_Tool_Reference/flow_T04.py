"""Flowcharts of topic 4 as vector drawings: f42 inside topic 4, f43 choosing the bus capacitor, f44 release of the converters, f45 faults and discharge, f81 pin to pin.

The overview of all 13 topics is f11 of flow_T01. Every number comes from the workspace values of the model (T04/model_values.json) and from the tests (T04_results.json).
"""
from flow_T01 import Flow, KIND, INK, BROWN, BLUE, GREEN, TEAL, RED, VIO, GREY

ORG, DARK = "#c05a00", "#3f4a57"
ms = lambda v, n=1: f"{v*1e3:.{n}f} ms"


def f42(B, D, A, r):
    g = Flow(900, 646, "Inside topic 4: six blocks around the 400 V rail")
    g.text(8, 20, "400 V RAIL, ALWAYS ON", 13, "start", RED, True); g.text(690, 20, "MAIN CONVERTER", 13, "start", GREY, True)
    g.card(8, 34, 150, 110, "PFC STAGE", ["regulates 400 V", "D5 sends current", "pulses, 65 kHz"], "hot", 3)
    g.card(206, 34, 240, 143, "BUS CAPACITOR", [f"C_BUS|{B['C']*1e6:.0f} µF, {B['V_R']:.0f} V", f"Ripple at 100 Hz|{B['dV_100']:.1f} V", f"Hold-up|{ms(B['t_hold'])}", f"Energy|{B['E']:.0f} J", f"Current|{B['I_C']:.1f} A RMS"], "new", "[N1]", big=True)
    g.card(690, 34, 202, 110, "ISOLATED SMPS", [f"Power|{D['P_w'][0]:.0f} W", "starts with BUS_OK", "stops below 350 V"], "out", 5)
    g.card(8, 226, 150, 143, "HEAT, LIFE", [f"Heat|{B['P_C']:.2f} W", f"Hot spot|{B['T_C']:.0f} °C", f"Rating|{B['T_R']:.0f} °C", "Life|over 15 years"], "bus", "[N2]")
    g.card(206, 226, 240, 162, "TRIP AND DISCHARGE", [f"Trip|{B['V_ovp']:.0f} V", f"Reaction|{B['t_ovp']*1e6:.1f} µs", f"Bleeder|66 kΩ, {B['P_bl']:.1f} W", f"Discharge|1 kΩ, 160 W pulse", f"60 V after|{r['F']['total']:.1f} s"], "bad", "[N5]")
    g.card(500, 226, 164, 162, "PRE-CHARGE", [f"R_PRE|{B['R_pre']:.0f} Ω", f"First current|{B['I_pre']:.1f} A", f"K2 closes after|{B['t_pre']*1e3:.0f} ms", f"Short circuit|{B['t_fail']*1e3:.0f} ms", "Ready|BUS_OK"], "hot", "[N3]")
    g.card(708, 226, 184, 162, "FILTERS A, B", ["L_F|1 mH", "C_F|1 µF", "R_D|18 Ω", "C_D|4.7 µF", f"Peak|{B['Z_pk']:.0f} Ω"], "hot", "[N6]")
    g.card(206, 452, 240, 143, "BUS SENSING", [f"Divider|2 MΩ : 8.06 kΩ", f"At 400 V|{B['V_tap']:.2f} V", "Isolation|AMC1311B", f"One step|{B['LSB_V']:.2f} V", f"Worst error|{B['e_max']:.1f} V"], "bat", "[N4]")
    g.card(690, 452, 202, 110, "CONVERTERS", [f"6, DC-DC|{D['P_A']:.0f} W", f"9, inverter|{D['P_B']:.0f} W", "start with RUN_AB"], "out", "6, 9")
    g.line([(158, 90), (205, 90)], RED, 3.2); g.line([(446, 90), (689, 90)], RED, 3.2); g.line([(474, 90), (474, 300), (499, 300)], RED, 3.2); g.line([(664, 300), (707, 300)], RED, 3.2); g.line([(800, 388), (800, 451)], RED, 3.2); g.line([(326, 177), (326, 225)], RED, 3.2); g.line([(182, 90), (182, 520), (205, 520)], RED, 1.8)
    g.lab(568, 81, "400 V", RED); g.lab(686, 291, "BUS2", RED)
    d = "6 4"; g.line([(206, 160), (83, 160), (83, 225)], TEAL, 1.8, d); g.lab(118, 176, "i_C", TEAL); g.line([(326, 452), (326, 389)], TEAL, 1.8, d); g.lab(336, 425, "v_tap", TEAL, "start"); g.line([(446, 520), (580, 520), (580, 389)], TEAL, 1.8, d); g.lab(512, 512, "v_bus_m", TEAL)
    g.line([(206, 300), (170, 300), (170, 194), (30, 194), (30, 145)], TEAL, 1.8, d); g.lab(94, 211, "PFC_RUN", TEAL, "start"); g.line([(446, 360), (499, 360)], TEAL, 1.8, d); g.lab(473, 404, "TRIP_ALL", TEAL); g.line([(590, 226), (590, 126), (689, 126)], TEAL, 1.8, d); g.lab(598, 180, "BUS_OK", TEAL, "start"); g.line([(636, 388), (636, 510), (689, 510)], TEAL, 1.8, d); g.lab(644, 426, "RUN_AB", TEAL, "start")
    g.line([(20, 624), (66, 624)], RED, 3.2); g.text(76, 629, "400 V power", 13.5, "start"); g.line([(200, 624), (246, 624)], RED, 1.8); g.text(256, 629, "measuring wire", 13.5, "start"); g.line([(400, 624), (446, 624)], TEAL, 1.8, d); g.text(456, 629, "signal", 13.5, "start")
    return g


def f43(B, D, Sp):
    g = Flow(900, 852, "Choosing the bus capacitor in five steps")
    c, W, R = 250, 440, 560
    g.raw(f'<rect x="{c-170}" y="6" width="340" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, f"{Sp['P_bus']:.0f} W at 400 V, one capacitor", 15, color="#fff", bold=True)
    S = [("1  HOLD-UP TIME", [f"10 ms from 400 V to 350 V needs|{B['C_10']*1e6:.0f} µF", f"Chosen {B['C']*1e6:.0f} µF gives|{ms(B['t_hold'])}"], "new", ["New, 20 % low|" + ms(B['t_new']), "End of life|" + ms(B['t_end']), "The last one is below 10 ms, see 5.1"], "ask"),
         ("2  RIPPLE AT 100 Hz", [f"ΔV = P / (ω · C · V)|{B['dV_100']:.1f} V", "Aim|±5 V, 10 V in all"], "new", ["Above the mean|+5 V", "Pause of topic 3|415 V", "Enough distance"], "bat"),
         ("3  VOLTAGE", [f"Rated voltage|{B['V_R']:.0f} V", f"Highest bus voltage, trip|{B['V_ovp']:.0f} V"], "new", [f"Surge rating|{B['V_S']:.0f} V", "400 V is 89 % of the rating", "One capacitor is enough"], "bat"),
         ("4  CURRENT AND HEAT", [f"100 Hz part|{B['I_lf']:.2f} A", f"65 kHz and 120 kHz part|{B['I_hf']:.2f} A", f"Heat|{B['P_C']:.2f} W"], "new", [f"The same heat as|{B['I_eq']:.2f} A, 100 Hz", f"Rating at 105 °C|{B['I_R']:.2f} A", "Tight at 105 °C, but the air is cooler"], "ask"),
         ("5  LIFE", [f"Hot spot at {B['T_air']:.0f} °C air|{B['T_C']:.0f} °C", f"Rated point|{B['T_0']:.0f} °C, {B['L_0']:.0f} h"], "new", ["Twice the life for every 10 K less", f"Calculated|{B['L_C']/8760:.0f} years", "Do not promise more than|15 years"], "bat")]
    y = 64; g.line([(c, 40), (c, y + (44 + 19 * 3 + 6 - 44 - 19 * 2 - 12) / 2 - 1)], INK, 2)
    for k, (t, rows, kind, side, sk) in enumerate(S):
        H = 44 + 19 * len(rows) + (12 if len(rows) == 2 else 6); Hs = 44 + 19 * 3 + 6; h = H
        g.card(c - W / 2, y + (Hs - h) / 2, W, h, t, rows, kind); g.card(R, y, 332, Hs, "CHECK", side, sk); g.line([(c + W / 2, y + Hs / 2), (R - 1, y + Hs / 2)], GREEN, 2)
        b = y + (Hs + h) / 2
        if k < 4: H2 = 44 + 19 * len(S[k + 1][1]) + (12 if len(S[k + 1][1]) == 2 else 6); g.line([(c, b), (c, y + Hs + 24 + (Hs - H2) / 2 - 1)], INK, 2)
        y += Hs + 24
    g.card(c - W / 2, y, W, 100, "RESULT: ONE CAPACITOR", [f"820 µF, 450 V, 35 × 80 mm|snap-in, 105 °C", "Type in the calculation|TDK B43547A5827M0", f"Stop level for 10 ms at the end of life|{B['V_340']:.0f} V"], "bat", big=True); g.line([(c, b), (c, y - 1)], INK, 2)
    g.h = int(y + 112); return g


def f44(B, D, r):
    g = Flow(900, 900, "Release of the bus: BUS_OK, pre-charge, K2, RUN_AB"); c = 260; h = r["C"]; s = r["c"]; T = lambda a, b, n=0: f"{(a-b)*1e3:.{n}f} ms"
    def card(y, t, rows, kind, w=400, no=None): H = 38 + 19 * len(rows) + 8; g.card(c - w / 2, y, w, H, t, rows, kind, no); return y + H
    def down(a, b, t="", col=GREEN):
        g.line([(c, a), (c, b - 1)], INK, 2)
        if t: g.lab(c + 10, (a + b) / 2 + 5, t, col, "start")
    g.raw(f'<rect x="{c-130}" y="6" width="260" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, "Topic 3 lifts the bus", 15, color="#fff", bold=True); down(40, 62)
    g.diamond(c, 120, 400, 116, ["*v_bus_m above 385 V", "*and V_ref above 399 V?", "both must be true"], size=14.5); g.line([(c - 200, 120), (24, 120), (24, 23), (c - 131, 23)], RED, 2); g.lab(34, 52, "no: wait", RED, "start"); g.lab(c + 212, 112, f"true after {h['t_ok']*1e3:.0f} ms at 230 V", GREY, "start")
    down(178, 206, "yes"); y = card(206, "BUS_OK = 1", ["LLC converter of topic 5 may start", f"K_PRE closes: R_PRE = {B['R_pre']:.0f} Ω", f"First current|{h['I_pre']:.2f} A", "Timer starts|0 ms"], "new", no="[N3]"); down(y, y + 24); y += 24
    d1 = y + 58; g.diamond(c, d1, 400, 116, ["*20 ms gone", "*and less than 10 V left?", "V_K2 measures across K2"], size=14.5); down(d1 + 58, d1 + 86, "yes"); y = card(d1 + 86, "K2 CLOSES", [f"Only {B['V_left']:.2f} V are left across the contact", "R_PRE is bridged, no current step"], "new"); g.lab(c + 212, y - 40, f"{T(h['t_K2'], h['t_ok'])} after BUS_OK", GREY, "start")
    g.line([(c + 200, d1), (R := 599, d1)], RED, 2); g.lab(c + 212, d1 - 8, "no", RED, "start"); g.card(600, d1 - 58, 292, 116, "STILL WAITING", ["K_PRE stays closed", f"Not charged after {B['t_fail']*1e3:.0f} ms:", "short circuit on the second rail"], "ask"); g.line([(746, d1 + 58), (746, d1 + 96)], RED, 2); g.lab(756, d1 + 82, "50 ms", RED, "start")
    g.card(600, d1 + 97, 292, 130, "PRE_FAIL, LATCHED", ["K_PRE opens, K2 stays open", f"Heat in R_PRE|{s['E']:.0f} J, one time", "Topic 5 keeps running", "Reset|only by a new start"], "bad")
    down(y, y + 26); y = card(y + 26, "WAIT 10 ms", ["The contact has stopped bouncing"], "ctl"); down(y, y + 26); y = card(y + 26, "RUN_AB = 1", ["Converters A and B may start", f"Power now|{D['P_A']+D['P_B']:.0f} W more"], "bat"); g.lab(c + 212, y - 40, f"{T(h['t_run'], h['t_ok'])} after BUS_OK", GREY, "start")
    y0 = y; g.card(600, y0 - 120, 292, 130, "GOING DOWN", ["Bus below 350 V, or any trip:", "RUN_AB and BUS_OK fall at once", "K2 opens 10 ms later, without load", "D_K takes the current of the chokes"], "hot"); g.line([(c + 200, y0 - 20), (599, y0 - 20)], ORG, 2)
    g.h = int(y0 + 24); return g


def f45(B, r):
    g = Flow(900, 780, "Too much voltage, and pulling the plug"); L, R, W = 225, 675, 410; e, f = r["E"], r["F"]
    def card(c, y, t, rows, kind, no=None): H = 38 + 19 * len(rows) + 8; g.card(c - W / 2, y, W, H, t, rows, kind, no); return y + H
    def down(c, a, b, t=""):
        g.line([(c, a), (c, b - 1)], INK, 2)
        if t: g.lab(c + 10, (a + b) / 2 + 5, t, GREEN, "start")
    for c, t in ((L, "A motor brakes: energy comes back"), (R, "The plug is pulled at full load")): g.raw(f'<rect x="{c-170}" y="6" width="340" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, t, 15, color="#fff", bold=True); down(c, 40, 64)
    y = card(L, 64, "THE BUS RISES", [f"Power back into the bus|{B['P_reg']:.0f} W", f"From 400 V to 430 V in|{e['t_430']*1e3:.1f} ms", "The PFC stage cannot take power back"], "hot", "[N1]"); down(L, y, y + 26); y = card(L, y + 26, "COMPARATOR AT THE TAP", [f"Divider filter|{B['tau_F']*1e6:.1f} µs", f"Comparator, logic, driver|{B['t_trip']*1e9:.0f} ns", f"In the model, together|{e['t_trip']*1e6:.1f} µs"], "ask", "[N5]"); down(L, y, y + 26)
    y = card(L, y + 26, "TRIP, LATCHED", [f"Highest bus voltage|{e['v_max']:.2f} V", "PFC_RUN = 0|topic 3 stops", "BUS_OK = 0, RUN_AB = 0|all converters stop"], "bad", "[N5]"); down(L, y, y + 26); y = card(L, y + 26, "THE BUS STAYS CHARGED", ["Only R_BL discharges it now", f"60 V after|{r['f']['t_60']:.0f} s", "While the mains is there, R_DIS stays off"], "ctl", "[N5]")
    y1 = y; y = card(R, 64, "HOLD-UP", ["The converters keep running", f"350 V after|{r['B']['t_hold']*1e3:.1f} ms", "Then BUS_OK = 0, all loads stop"], "hot", "[N1]"); down(R, y, y + 26); y += 26; g.diamond(R, y + 58, W, 116, ["*AC_OK = 0 for 0.3 s", "*and the loads are off?", "a short gap must not discharge"], size=14.5); y += 116; down(R, y, y + 26, "yes")
    y = card(R, y + 26, "ACTIVE DISCHARGE", [f"Q_DIS connects|R_DIS = 1 kΩ", f"First current|{f['v_s']/1e3:.2f} A", f"Heat in R_DIS|{f['E']:.0f} J", f"Ends after|{B['t_dis']:.0f} s at the latest"], "new", "[N5]"); down(R, y, y + 26); y = card(R, y + 26, "SAFE", [f"Below 60 V|{f['total']:.2f} s after the plug", "If Q_DIS is broken: bleeder only", f"60 V after|{r['f']['t_60']:.0f} s"], "bat"); y = max(y, y1)
    g.card(L - W / 2, y + 26, R + W - L, 78, "RULE FOR THE WORKSHOP", ["Never trust the discharge circuit. Wait two minutes, then measure the bus with a voltmeter before you touch it.", "The 820 µF at 400 V hold 66 J."], "bad"); g.h = int(y + 116); return g


def f81():
    g = Flow(900, 440, "Pin to pin from topic 4 to topic 5")
    for x, w, k, t, s in ((10, 270, "new", "T04_High_Voltage_Bus", "this topic"), (560, 330, "out", "T05_Isolated_SMPS", "next topic")):
        f, l = KIND[k]; g.raw(f'<rect x="{x}" y="10" width="{w}" height="420" rx="8" fill="{f}" stroke="{l}" stroke-width="2.2"/>'); g.text(x + w / 2, 36, t, 16, color=l, bold=True); g.text(x + w / 2, 55, s, 13, color=GREY)
    for y, a, b, n, c, dash in ((90, "BUS_LLC", "BUS+", "drain of the upper MOSFET", RED, 0), (130, "PGND", "PGND", "source of the lower MOSFET", DARK, 0), (170, "PE", "PE", "heatsink, Y capacitor", GREEN, 0),
                                (240, "BUS_OK (Outport 2)", "EN", "soft start may begin", TEAL, 1), (280, "TRIP_ALL (Outport 5)", "TRIP", "gates off at once", TEAL, 1), (320, "v_bus_m (Outport 1)", "v_bus_m", "feedforward, frequency", TEAL, 1)):
        g.line([(280, y), (559, y)], c, 1.8 if dash else 3.2, "7 5" if dash else None, head=bool(dash))
        for x in (280, 560): g.raw(f'<rect x="{x-7}" y="{y-7}" width="14" height="14" fill="#fff" stroke="{c}" stroke-width="2.4"/>')
        g.text(264, y + 5, a, 14.5, "end", c, True); g.text(576, y + 5, b, 14.5, "start", c, True); g.text(878, y + 5, n, 13.5, "end")
    g.text(420, 76, "power wires", 13, color=GREY); g.text(420, 226, "signals", 13, color=GREY)
    g.text(576, 388, "New outputs:  48 V, 1000 W, isolated from the", 13.5, "start"); g.text(576, 408, "mains, to topics 6 and 7", 13.5, "start")
    return g
