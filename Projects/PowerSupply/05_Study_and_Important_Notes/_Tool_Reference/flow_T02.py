"""Flowcharts of topic 2 as vector drawings: f22 inside topic 2, f23 which rectifier for which job, f24 one half cycle, f81 pin to pin.

The overview of all 13 topics is f11 of flow_T01. Every number comes from the workspace values of the model (T02/model_values.json).
"""
from flow_T01 import Flow, KIND, INK, BROWN, BLUE, GREEN, TEAL, RED, VIO, GREY

ORG, DARK = "#c05a00", "#3f4a57"


def f22(F, A, r):
    g = Flow(900, 776, "Inside topic 2: meter, five rectifiers, filter")
    g.card(8, 60, 190, 190, "METER", ["Reads v_in and i_in", f"Samples|{F['N_m']:g} per cycle", "Power|P", "Power factor|PF", "Distortion|THD", f"Now, 230 V|PF {r['D']['PF']:.3f}", f"|THD {r['D']['THD']:.1f} %"], "bus", "[N4]")
    X, W = 300, 330; y = [34, 172, 310, 448, 586]; H = 124
    g.text(X + W / 2, 20, "ONE OF FIVE RECTIFIERS, CHOSEN BY Fe.mode", 13, color=GREY, bold=True)
    V = lambda v: f"{v:.0f} V"
    g.card(X, y[0], W, H, "HALF WAVE, mode 1", ["Part|D11", f"Average at 230 V|{V(F['V_hw'])}", f"Reverse voltage|{V(F['V_m'])}", "Mains carries|direct current, not allowed"], "ctl", "[N1]")
    g.card(X, y[1], W, H, "FULL WAVE, CENTRE TAP, mode 2", ["Parts|T11, D12, D13", f"Average at 230 V|{V(F['V_fw'])}", f"Reverse voltage|{V(F['V_R_ct'])}, twice the crest", "Needs|a 50 Hz transformer"], "ctl", "[N1]")
    g.card(X, y[2], W, H, "DIODE BRIDGE, mode 3: USED HERE", ["Parts|D1 to D4", f"Loss at 85 V|{F['P_br']:.1f} W", f"Reverse voltage|{V(F['V_R'])} at 265 V", f"Hottest junction|{F['T_j']:.0f} °C"], "new", "[N2]", big=True)
    g.card(X, y[3], W, H, "THYRISTOR BRIDGE, mode 4", ["Parts|Q11, Q12, D14, D15", "Average|set by the firing angle α", "Can start the bus softly|without a relay", f"Soft start current|{r['S']['i_pk']:.1f} A"], "ask", "[N5]")
    g.card(X, y[4], W, H, "ACTIVE BRIDGE, mode 5: UPGRADE", ["Parts|Q21 to Q24", f"Loss at 85 V|{F['P_ab']:.1f} W", f"Saves|{F['P_save']:.1f} W", "Needs|four drivers that never overlap"], "bat", "[N6]")
    g.card(712, 280, 180, 190, "FILTER", ["C_IN, film", f"|{F['C_in']*1e6:.2f} µF", "takes the 65 kHz", "ripple of the PFC", "C_F, only for test C", f"|{F['C_F']*1e6:.0f} µF", "link J10 is open"], "hot", "[N3]")
    g.line([(100, 12), (100, 59)], BROWN, 2.8); g.lab(110, 30, "L, N from topic 1", BROWN, "start")
    for q in y:
        m = q + H / 2; on = q == y[2]
        g.line([(248, m), (X - 1, m)], BROWN, 3.2 if on else 1.8, None if on else "6 4"); g.line([(X + W, m), (670, m)], ORG, 3.2 if on else 1.8, None if on else "6 4", head=False)
    g.line([(198, 150), (248, 150)], BROWN, 2.8, head=False); g.line([(248, y[0] + H / 2), (248, y[4] + H / 2)], BROWN, 2.8, head=False); g.line([(670, y[0] + H / 2), (670, y[4] + H / 2)], ORG, 2.8, head=False)
    g.line([(670, 372), (711, 372)], ORG, 3.2); g.line([(802, 470), (802, 560)], ORG, 3.2); g.lab(792, 500, "RECT+", ORG, "end"); g.lab(792, 518, "PGND", DARK, "end")
    g.card(712, 560, 180, 112, "TOPIC 3, PFC", ["Voltage at full load", f"|0 to {A['V_pk_max']:.0f} V", "humps per second|100"], "hot", 3)
    g.card(8, 448, 190, 108, "SIGNALS OF TOPIC 1", ["v_ac: when to fire", "AC_OK: allowed to run", "used by [N5] and [N6]"], "ask")
    g.line([(198, 480), (222, 480), (222, 548), (X - 1, 548)], TEAL, 1.8, "6 4"); g.line([(222, 548), (222, 686), (X - 1, 686)], TEAL, 1.8, "6 4"); g.dot(222, 548, TEAL)
    g.line([(20, 740), (66, 740)], BROWN, 3.2); g.text(76, 745, "path of this supply", 13.5, "start"); g.line([(230, 740), (276, 740)], BROWN, 1.8, "6 4"); g.text(286, 745, "alternative, link open", 13.5, "start"); g.line([(460, 740), (506, 740)], TEAL, 1.8, "6 4"); g.text(516, 745, "signal", 13.5, "start")
    return g


def f23(F, A):
    g = Flow(900, 900, "Which rectifier for which job")
    c = 230; R = 520; W = 370
    def ask(y, lines): g.diamond(c, y + 58, 400, 116, lines, size=14.5)
    def yes(y, a, b="no"): g.line([(c + 200, y + 58), (R - 1, y + 58)], GREEN, 2); g.lab(c + 212, y + 50, "yes", GREEN, "start")
    def no(y1, y2): g.line([(c, y1), (c, y2 - 1)], INK, 2); g.lab(c + 10, (y1 + y2) / 2 + 5, "no", RED, "start")
    g.raw(f'<rect x="{c-120}" y="6" width="240" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, "AC in, DC out", 15, color="#fff", bold=True); g.line([(c, 40), (c, 59)], INK, 2)
    Y = [60, 214, 368, 522, 676]
    Q = [["*Only some milliwatts?", "for example a sensing input"], ["*Is a 50 Hz transformer", "*there anyway, below 50 V?"], ["*Must the DC voltage", "*be set or started softly?"], ["*Is every watt of heat", "*expensive?", f"bridge loss here {F['P_br']:.0f} W"]]
    C = [("HALF WAVE, mode 1", [f"One diode, average {F['V_hw']/F['V_nom']:.2f} · V_RMS", "Direct current in the mains: never for power"], "ctl", "[N1]"),
         ("CENTRE TAP, mode 2", ["One diode drop instead of two", f"Reverse voltage {F['V_R_ct']/F['V_nom']:.2f} · V_RMS"], "ctl", "[N1]"),
         ("THYRISTOR BRIDGE, mode 4", ["Average from 0 to 0.90 · V_RMS", f"Power factor {F['PF_90']:.2f} at 90°, so not for steady power"], "ask", "[N5]"),
         ("ACTIVE BRIDGE, mode 5", [f"{F['P_ab']:.0f} W instead of {F['P_br']:.0f} W at 85 V", f"Pays only below {1e3*F['R_even']:.0f} mΩ per MOSFET, hot"], "bat", "[N6]")]
    for k in range(4):
        ask(Y[k], Q[k]); yes(Y[k], None); g.card(R, Y[k] + 14, W, 92, C[k][0], C[k][1], C[k][2], C[k][3]); no(Y[k] + 116, Y[k + 1])
    g.card(c - 200, Y[4], 400, 92, "DIODE BRIDGE, mode 3", ["Four diodes, no control, survives surges", f"The choice of this supply, {F['P_br']:.0f} W at 85 V"], "new", "[N2]", big=True)
    g.line([(c, Y[4] + 92), (c, 799)], INK, 2)
    g.card(c - 200, 800, 400, 92, "NOW THE SECOND QUESTION", ["Do the harmonics break a limit? Here from 380 W", "Then a PFC must follow, not a big capacitor"], "bad")
    g.card(R, 676, W, 216, "WHY NOT JUST A BIG CAPACITOR?", [f"Test C: {F['C_F']*1e6:.0f} µF, {1041.7:.0f} W, 230 V", f"Conduction|only {F['th_c']:.0f}° of 180°", f"Peak current, ideal mains|{F['I_F_pk']:.0f} A", "Third harmonic|above the limit of 2.30 A", f"At 85 V|{F['C_85']*1e6:.0f} µF would run empty", "in every half cycle", "Topic 3 solves this."], "hot")
    return g


def f24(F, A):
    g = Flow(900, 770, "One half cycle: who conducts?")
    c = 300
    def box(y, h, t, rows, kind, x=c, w=360): g.card(x - w / 2, y, w, h, t, rows, kind)
    g.raw(f'<rect x="{c-130}" y="6" width="260" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, "The mains crosses zero", 15, color="#fff", bold=True); g.line([(c, 40), (c, 63)], INK, 2)
    g.diamond(c, 122, 400, 116, ["*Is |v_in| above v_rect", "*plus two diode drops?", f"2 · {F['Vf']:.2f} V = {2*F['Vf']:.2f} V"], size=14.5)
    g.line([(c + 200, 122), (609, 122)], RED, 2); g.lab(c + 212, 114, "no", RED, "start"); g.card(610, 76, 282, 92, "ALL PARTS BLOCK", ["No current from the mains", "C_IN or C_F feeds the load"], "ctl")
    g.line([(c, 180), (c, 213)], INK, 2); g.lab(c + 10, 200, "yes", GREEN, "start")
    g.diamond(c, 262, 300, 98, ["*Is L positive?"], size=14.5)
    a, b = 150, 450
    g.line([(c - 150, 262), (a, 262), (a, 341)], GREEN, 2); g.lab(a + 10, 320, "yes", GREEN, "start"); g.line([(c + 150, 262), (b + 20, 262), (b + 20, 341)], RED, 2); g.lab(b + 30, 320, "no", RED, "start")
    g.card(8, 342, 284, 130, "L IS POSITIVE", ["Diodes|D1 and D4", "Thyristors|Q11 and D15, after α", f"MOSFETs|Q21, Q24 above +{F['V_g_on']:g} V", "Others block|reverse voltage = crest"], "hot"); g.card(328, 342, 284, 130, "N IS POSITIVE", ["Diodes|D2 and D3", "Thyristors|Q12 and D14, after α", f"MOSFETs|Q22, Q23 below −{F['V_g_on']:g} V", "Others block|reverse voltage = crest"], "bus")
    g.card(640, 342, 252, 130, "THYRISTOR ONLY", ["Waits for its gate pulse", f"α = {F['a_set'][3]:g}°|{F['a_set'][3]/18:.0f} ms after zero", "Then it stays on until", f"the current is below {1e3*F['I_H']:g} mA"], "ask")
    g.line([(150, 472), (150, 512), (300, 512), (300, 545)], INK, 2); g.line([(470, 472), (470, 512), (300, 512)], INK, 2, head=False); g.dot(300, 512); 
    box(546, 92, "THE OUTPUT SEES ALWAYS THE SAME SIGN", ["v_rect = size of v_in, minus the drops of two parts", "RECT+ is plus, PGND is minus"], "new", w=480)
    g.line([(300, 638), (300, 671)], INK, 2); box(672, 92, "THE CURRENT ENDS", ["The mains falls below v_rect: the parts block again", "MOSFETs must be off before the zero crossing"], "bat", w=480)
    g.line([(540, 718), (590, 718)], GREY, 2, head=False); g.text(600, 712, "After 10 ms the next half cycle", 13.5, "start"); g.text(600, 731, "starts at the top again", 13.5, "start")
    return g


def f81():
    g = Flow(900, 420, "Pin to pin from topic 2 to topic 3")
    for x, w, k, t, s in ((10, 270, "new", "T02_AC_DC_Front_End", "this topic"), (560, 330, "hot", "T03_PFC_Stage", "next topic")):
        f, l = KIND[k]; g.raw(f'<rect x="{x}" y="10" width="{w}" height="400" rx="8" fill="{f}" stroke="{l}" stroke-width="2.2"/>'); g.text(x + w / 2, 36, t, 16, color=l, bold=True); g.text(x + w / 2, 55, s, 13, color=GREY)
    for y, a, b, n, c, dash in ((90, "RECT", "RECT+", "boost choke and D6", ORG, 0), (130, "PGND", "PGND", "source of the switch", DARK, 0), (170, "PE", "PE", "heatsink, never to PGND", GREEN, 0),
                                (240, "V_RMS, from topic 1", "V_RMS", "feedforward 1/V²", TEAL, 1), (280, "PFC_EN, from topic 1", "EN", "starts the PFC", TEAL, 1), (320, "v_rect (Outport 1)", "v_rect", "shape of the current", TEAL, 1)):
        g.line([(280, y), (559, y)], c, 1.8 if dash else 3.2, "7 5" if dash else None, head=bool(dash))
        for x in (280, 560): g.raw(f'<rect x="{x-7}" y="{y-7}" width="14" height="14" fill="#fff" stroke="{c}" stroke-width="2.4"/>')
        g.text(264, y + 5, a, 14.5, "end", c, True); g.text(576, y + 5, b, 14.5, "start", c, True); g.text(878, y + 5, n, 13.5, "end")
    g.text(420, 76, "power wires", 13, color=GREY); g.text(420, 226, "signals", 13, color=GREY)
    g.text(576, 366, "New outputs:  BUS+ to topic 4,", 13.5, "start"); g.text(576, 386, "the fault signal to every stage", 13.5, "start")
    return g
