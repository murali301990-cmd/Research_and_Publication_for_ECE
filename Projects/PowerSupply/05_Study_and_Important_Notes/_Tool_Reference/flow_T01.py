"""Flowcharts of topic 1 as vector drawings: f11 complete supply, f12 inside topic 1, f13 start and lockout logic, f81 pin to pin.

Every number comes from the workspace values of the model (T01/model_values.json), so a drawing cannot disagree with it.
"""
from draw import Pic, KIND, INK

BROWN, BLUE, GREEN, TEAL, RED, VIO, GREY = "#8a4b14", "#1f5fae", "#267a3e", "#0b7a75", "#b3261e", "#6b3fa0", "#4a5765"


class Flow(Pic):
    def card(self, x, y, w, h, title, rows, kind, no=None, tag=None, big=False):
        """Box with a coloured title bar; rows are left aligned, 'name|value' puts the value on the right."""
        f, l = KIND[kind]
        self.raw(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="{f}" stroke="{l}" stroke-width="{3 if big else 1.8}"/>')
        self.raw(f'<path d="M{x} {y+30} V{y+8} Q{x} {y} {x+8} {y} H{x+w-8} Q{x+w} {y} {x+w} {y+8} V{y+30} Z" fill="{l}"/>')
        self.text(x + 10, y + 21, (f"{no}  " if no else "") + title, 15, "start", "#fff", True)
        if tag:
            self.raw(f'<circle cx="{x+w-17}" cy="{y+15}" r="11" fill="#fff"/>'); self.text(x + w - 17, y + 19.5, tag, 12.5, color=VIO, bold=True)
        for i, s in enumerate(rows):
            a, _, b = s.partition("|"); yy = y + 50 + 19 * i
            self.text(x + 10, yy, a, 13.5, "start")
            if b: self.text(x + w - 10, yy, b, 13.5, "end", bold=True)

    def lab(self, x, y, s, color=INK, anchor="middle"):
        self.text(x, y, s, 13, anchor, color, True)


def f11(A, D, Sp, this=1):
    g = Flow(900, 850, "The complete power supply with all 13 topics")
    X, W = (8, 318, 628), 264
    for x, s in zip(X, {1: ("UPSTREAM", "THIS TOPIC", "DOWNSTREAM"), 2: ("GRID", "UPSTREAM", "THIS TOPIC")}.get(this, ("GRID", "UPSTREAM", "UPSTREAM"))): g.text(x + W / 2, 16, s, 13, color=GREY, bold=True)
    g.card(X[0], 26, W, 132, "UTILITY GRID", ["Voltage|85 to 265 V RMS", "Frequency|50 or 60 Hz", f"Wiring, L and N|{A['Z_s']:.3f} Ω", f"Short circuit|{A['I_sc']:.0f} A"], "hot")
    g.card(X[1], 26, W, 132, "AC MAINS INPUT", ["Fuse, surge, inrush, X and Y", "capacitors, EMI filter, sensing", f"Current|{A['I_rms']:.1f} A at 85 V", f"Runs from|{A['V_off']:.0f} to {A['V_hi']:.0f} V RMS"], "new" if this == 1 else "hot", 1, big=this == 1)
    g.card(X[2], 26, W, 132, "AC-DC FRONT-END", ["Bridge D1 to D4", f"C_IN|{D['C_in']*1e6:.2f} µF", f"Output|0 to {A['V_pk_max']:.0f} V, 100 Hz", "RECT+ against PGND"], "new" if this == 2 else "hot", 2, big=this == 2)
    g.card(X[2], 232, W, 132, "PFC STAGE", ["Boost converter|65 kHz", "Power factor|above 0.99", "Input current|THD below 5 %", "Trips|26 A and 430 V"], "new" if this == 3 else "hot", 3, "13", big=this == 3)
    g.card(X[1], 232, W, 132, "HIGH-VOLTAGE BUS", ["Voltage|400 V ± 5 V", f"C_BUS|{D['C_bus']*1e6:.0f} µF", f"Power|{Sp['P_bus']:.0f} W", "BUS+ against PGND"], "new" if this == 4 else "bus", 4, big=this == 4)
    g.card(X[0], 232, W, 112, "AC-AC LINE CONTROL", ["Controls the AC voltage by", "phase angle (triac)", "Targets come in topic 11"], "ctl", 11)
    g.card(X[0], 438, W, 92, "AC LOAD / DIMMER", ["Lamp, heater or AC motor", "Targets come in topic 12"], "ctl", 12)
    g.card(X[1], 438, W, 112, "ISOLATED SMPS", ["LLC converter|100 to 250 kHz", "Output|48 V, 1000 W", "Efficiency|above 96 %"], "new" if this == 5 else "out", 5, "13", big=this == 5)
    g.card(X[2], 438, W, 92, "DC-AC INVERTER", ["Bridge from 400 V DC to AC", "Targets come in topic 9"], "ctl", 9, "13")
    g.card(X[1], 608, W, 92, "DC-DC CONVERSION", ["Bench output|0 to 60 V, 0 to 20 A", "Power|600 W"], "new" if this == 6 else "out", 6, "13", big=this == 6)
    g.card(X[2], 608, W, 92, "GRID / AC LOAD / MOTOR", ["Receives the inverter output", "Targets come in topic 10"], "ctl", 10)
    g.card(X[0], 608, W, 112, "GATE DRIVE STAGE", ["Sends PWM and protection to", "every box with the mark 13:", "3, 5, 6 and 9"], "ask", 13)
    g.card(X[1], 756, W, 72, "BATTERY PACK", ["16 LiFePO4 cells in series"], "bat", 7)
    g.card(X[2], 756, W, 72, "BMS", ["Monitors and balances cells"], "bat", 8)
    if this == 3: g.text(842, 381, "THIS TOPIC", 13, color=GREY, bold=True)
    if this == 4: g.text(420, 226, "THIS TOPIC", 13, color=GREY, bold=True)
    if this == 5: g.text(375, 569, "THIS TOPIC", 13, color=GREY, bold=True)
    if this == 6: g.text(375, 719, "THIS TOPIC", 13, color=GREY, bold=True)
    l, m, n = X[0] + W, X[1], X[2]
    for a, b in ((l, m), (m + W, n)):                                   # three wires
        for y, c in ((62, BROWN), (96, BLUE), (134, GREEN)): g.line([(a, y), (b - 1, y)], c, 2.6, head=c != GREEN)
    for y, a, b, c in ((55, "L_IN", "L_OUT", BROWN), (89, "N_IN", "N_OUT", BLUE), (127, "PE", "PE", GREEN)): g.lab((l + m) / 2, y, a, c); g.lab((m + W + n) / 2, y, b, c)
    g.line([(820, 158), (820, 231)], "#c05a00", 3); g.lab(812, 199, "RECT+, PGND", "#c05a00", "end")
    g.line([(n, 300), (m + W + 1, 300)], RED, 3); g.lab((m + W + n) / 2, 291, "BUS+", RED)
    g.line([(345, 158), (345, 195), (140, 195), (140, 231)], BROWN, 2.6); g.lab(240, 188, "L_OUT, N_OUT", BROWN)
    g.line([(500, 158), (500, 212), (655, 212), (655, 231)], TEAL, 1.8, "6 4"); g.lab(492, 178, "v_ac, V_RMS", TEAL, "end"); g.lab(492, 195, "AC_OK, PFC_EN", TEAL, "end")
    g.line([(140, 344), (140, 437)], BROWN, 2.6); g.lab(150, 395, "controlled AC", BROWN, "start")
    g.line([(450, 364), (450, 437)], RED, 3); g.lab(442, 405, "400 V", RED, "end")
    g.line([(540, 364), (540, 400), (760, 400), (760, 437)], RED, 3); g.lab(660, 393, "400 V to the inverter", RED)
    g.line([(350, 364), (350, 400), (300, 400), (300, 654), (317, 654)], RED, 3); g.lab(292, 566, "400 V, direct path", RED, "end")
    g.line([(450, 550), (450, 607)], VIO, 3); g.lab(460, 584, "48 V", VIO, "start")
    g.line([(760, 530), (760, 607)], BROWN, 2.6); g.lab(770, 574, "AC", BROWN, "start")
    g.line([(450, 700), (450, 755)], GREEN, 3); g.lab(460, 734, "charge", GREEN, "start")
    g.line([(m + W, 792), (n - 1, 792)], GREEN, 3); g.lab((m + W + n) / 2, 783, "cells", GREEN)
    for i, (c, dash, s) in enumerate(((RED, None, "power"), (TEAL, "6 4", "signal"))):
        g.line([(20, 762 + 24 * i), (66, 762 + 24 * i)], c, 3 if not dash else 1.8, dash); g.text(76, 767 + 24 * i, s, 13.5, "start")
    g.raw(f'<circle cx="43" cy="810" r="11" fill="#fff" stroke="{VIO}" stroke-width="1.6"/>'); g.text(43, 814.5, "13", 12.5, color=VIO, bold=True); g.text(76, 815, "driven by topic 13", 13.5, "start")
    return g


def f12(A):
    g = Flow(900, 602, "Inside topic 1: six blocks with parts and values")
    W, x = 172, [58, 264, 470, 676]; y0, h = 40, 208
    g.text(6, 24, "POWER PATH", 13, "start", RED, True)
    ms, uF = lambda v: f"{v*1e3:g} ms", lambda v: f"{v*1e6:g} µF"
    g.card(x[0], y0, W, h, "MAINS", ["Resistance and", "inductance of the", "house wiring", f"R_L|{A['R_L']} Ω", f"L_L|{A['L_L']*1e3:.3f} mH", f"R_N|{A['R_N']} Ω", f"L_N|{A['L_N']*1e3:.3f} mH", f"Drop at 85 V|{A['dV_s']:.1f} V"], "hot", "[N1]")
    g.card(x[1], y0, W, h, "PROTECTION", ["Fuse, varistor,", "inrush resistor with", "relay contact K1", f"F1|{A['I_fuse']:g} A", f"RV1|{A['V_mov']:g} V", f"R_INR|{A['R_inr']:g} Ω", f"K1|{A['R_K1']*1e3:g} mΩ", f"First peak|{A['I_inr']:.1f} A"], "hot", "[N2]")
    g.card(x[2], y0, W, h, "X CAPACITOR", ["Shorts noise, R_DIS", "empties it after", "unplugging", f"C_X2|{uF(A['C_x2'])}", f"R_DIS|{A['R_dis']/1e3:g} kΩ", f"All X parts|{A['tau_x']/A['R_dis']*1e6:.1f} µF", f"R · C|{A['tau_x']:.2f} s", "Below 60 V|1.2 s"], "hot", "[N3]")
    g.card(x[3], y0, W, h, "EMI FILTER", ["Keeps switching", "noise off the grid", f"L3 (common)|{A['L_cm']*1e3:g} mH", f"L2 (diff.)|{A['L_dm']*1e6:g} µH", f"C_Y1, C_Y2|{A['C_y']*1e9:g} nF", f"C_X1|{uF(A['C_x1'])}", f"C_XD|{uF(A['C_xd'])}", f"R_XD|{A['R_xd']:g} Ω"], "hot", "[N4]")
    ends = [6] + [q + W for q in x]; to = x + [894]
    for i, (a, b) in enumerate(zip(ends, to)):
        s = ("IN", "1", "2", "3", "OUT")[i]
        for y, c, q in ((120, BROWN, "L"), (190, BLUE, "N")):
            g.line([(a, y), (b - 1, y)], c, 2.6)
            if i in (0, 4): g.lab(a if i == 0 else 894, y - 9 if i == 0 else y - 9, f"{q}_{s}", c, "start" if i == 0 else "end") if i == 0 else None
            else: g.lab((a + b) / 2, y - 9, f"{q}_{s}", c)
    g.lab(894, 24, "L_4 = L_OUT and N_4 = N_OUT go to topics 2 and 11", BROWN, "end")
    g.text(6, 292, "SIGNAL PATH", 13, "start", TEAL, True)
    y1 = 314
    g.card(560, y1, 270, 170, "MEASURE", [f"Divider and isolation|450 V → {A['V_adc']:g} V", f"Low-pass R_F, C_F|{A['tau_f']*1e6:g} µs", "Converter|12 bits, 65 kHz", f"Zero crossing|± {A['V_zc']:g} V", "RMS value|each half cycle", "Delay of the crossing|80 to 160 µs"], "bus", "[N5]")
    g.card(160, y1, 290, 170, "DECIDE", [f"Start above|{A['V_on']:g} V", f"Stop below, or above|{A['V_off']:g} V, {A['V_hi']:g} V", f"Mains missing after|{ms(A['t_lost'])}", f"Good before start|{ms(A['t_good'])}", "K1 closes|at a zero crossing", f"PFC_EN after K1|{ms(A['t_pfc'])}"], "ctl", "[N6]")
    for dx, c in ((0, BROWN), (14, BLUE)): g.dot(858 + dx, 120 if c == BROWN else 190, c)
    g.line([(858, 120), (858, 362), (831, 362)], BROWN, 2); g.line([(872, 190), (872, 392), (831, 392)], BLUE, 2)
    for i, s in enumerate(("v_ac", "half_wave", "V_RMS")): g.line([(559, y1 + 52 + 38 * i), (451, y1 + 52 + 38 * i)], TEAL, 1.8); g.lab(505, y1 + 45 + 38 * i, s, TEAL)
    g.line([(300, y1), (300, 249)], TEAL, 1.8); g.lab(290, 284, "K1_ON closes the relay", TEAL, "end")
    g.line([(400, 248), (400, 280), (536, 280)], TEAL, 1.8); g.lab(542, 285, "i_ac to the Scope", TEAL, "start")
    g.line([(762, 248), (762, 274)], GREEN, 2.6, head=False); g.raw(f'<path d="M748 274 H776 M753 279.500 H771 M758 285 H766" stroke="{GREEN}" stroke-width="2.2"/>'); g.lab(738, 279, "PE", GREEN, "end")
    g.card(160, 534, 670, 62, "TOPIC 3, PFC CONTROL, AND THE BATTERY PATH", ["v_ac shapes the current. V_RMS sets the gain. PFC_EN starts the PFC. AC_OK = 0 calls the battery."], "ask")
    for xx, s in ((230, "AC_OK"), (350, "PFC_EN"), (620, "v_ac"), (740, "V_RMS")): g.line([(xx, y1 + 170), (xx, 533)], TEAL, 1.8); g.lab(xx + 9, 513, s, TEAL, "start")
    return g


def f13(A, r):
    g = Flow(900, 1010, "Start and lockout sequence of [N6]")
    ms = lambda v: f"{v*1e3:g} ms"; c = 330

    def step(y, title, rows, kind, h=None):
        h = h or 38 + 19 * len(rows) + 6; g.card(c - 170, y, 340, h, title, rows, kind); return y + h
    def ask(y, lines): g.diamond(c, y + 56, 340, 112, lines, size=14.5); return y + 112
    def down(a, b, s=""):
        g.line([(c, a), (c, b - 1)], INK, 2)
        if s: g.lab(c + 10, (a + b) / 2 + 3, s, GREEN, "start")
    g.raw(f'<rect x="{c-90}" y="6" width="180" height="34" rx="17" fill="{INK}"/>'); g.text(c, 28, "Plug in", 15, color="#fff", bold=True)
    y = step(66, "OFF", ["AC_OK = 0, K1_ON = 0, PFC_EN = 0", "The bus charges through R_INR"], "bad"); down(40, 66)
    g.lab(c + 180, 116, f"t0: first peak {r['A']['i_inr']:.1f} A", GREY, "start")
    a = y + 26; down(y, a); y = ask(a, ["*Is the mains there?", f"above {A['V_live']:g} V within {ms(A['t_lost'])}", f"and a crossing within {ms(A['t_nozc'])}"])
    b = y + 30; down(y, b, "yes"); y2 = ask(b, ["*Is the voltage right?", f"V_RMS above {A['V_on']:g} V", f"and below {A['V_hi_ok']:g} V"])
    d = y2 + 30; down(y2, d, "yes"); y3 = step(d, "COUNT", [f"The mains must stay good for {ms(A['t_good'])}.", "Any \"no\" sets the counter back to 0."], "ask")
    e = y3 + 26; down(y3, e); y4 = step(e, "AC_OK = 1", ["Now wait for the next zero crossing."], "bat")
    f = y4 + 26; down(y4, f); y5 = step(f, "K1_ON = 1", ["The relay bridges R_INR.", f"Wait {ms(A['t_pfc'])} until the contact is quiet."], "bat")
    g.lab(c + 180, f + 40, f"t1: {r['A']['t_K1']*1e3:.0f} ms, bus at {r['A']['v_bus_K1']:.0f} V", GREY, "start")
    h = y5 + 26; down(y5, h); y6 = step(h, "PFC_EN = 1", ["The PFC lifts the bus to 400 V."], "bat")
    g.lab(c + 180, h + 40, f"t2: {r['A']['t_run']*1e3:.0f} ms", GREY, "start")
    k = y6 + 26; down(y6, k); y7 = ask(k, ["*Still good?", f"V_RMS from {A['V_off']:g} to {A['V_hi']:g} V", f"and not missing for {ms(A['t_lost'])}"])
    g.line([(c - 170, k + 56), (70, k + 56), (70, h - 13), (c - 12, h - 13)], GREEN, 2); g.lab(78, k + 48, "yes, run", GREEN, "start")
    R_ = 800
    for q in (a + 56, b + 56): g.line([(c + 170, q), (R_, q)] , RED, 2, head=False); g.lab(c + 182, q - 8, "no", RED, "start")
    g.line([(c + 170, k + 56), (619, k + 56)], RED, 2); g.lab(c + 182, k + 48, "no", RED, "start")
    g.line([(R_, k - 6), (R_, 80), (c + 171, 80)], RED, 2); g.lab(R_ - 10, 72, "start again", RED, "end")
    for q in (a + 56, b + 56): g.dot(R_, q, RED)
    g.card(620, k - 6, 270, 124, "STOP AT ONCE", ["All three outputs go to 0", f"Loss seen|{r['D']['t_seen_ms']:.1f} ms", f"Bus holds|{r['D']['t350_ms']:.1f} ms", "The battery takes over"], "bad")
    g.h = int(y7 + 14)
    return g


def f81():
    g = Flow(900, 420, "Pin to pin from topic 1 to topic 2")
    f, l = KIND["new"]
    for x, w, k, t, s in ((10, 270, "new", "T01_AC_Mains_Input", "this topic"), (560, 330, "hot", "T02_AC_DC_Front_End", "next topic")):
        f, l = KIND[k]; g.raw(f'<rect x="{x}" y="10" width="{w}" height="400" rx="8" fill="{f}" stroke="{l}" stroke-width="2.2"/>'); g.text(x + w / 2, 36, t, 16, color=l, bold=True); g.text(x + w / 2, 55, s, 13, color=GREY)
    for y, a, b, n, c, dash in ((90, "L_OUT", "L", "D1 anode, D3 cathode", BROWN, 0), (130, "N_OUT", "N", "D2 anode, D4 cathode", BLUE, 0), (170, "PE", "PE", "heatsink, never to PGND", GREEN, 0),
                                (240, "V_RMS (Outport 2)", "V_RMS", "passes to topic 3", TEAL, 1), (280, "AC_OK (Outport 3)", "AC_OK", "topic 3 and battery path", TEAL, 1), (320, "PFC_EN (Outport 5)", "EN", "passes to topic 3", TEAL, 1)):
        g.line([(280, y), (559, y)], c, 1.8 if dash else 3.2, "7 5" if dash else None, head=bool(dash))
        for x in (280, 560): g.raw(f'<rect x="{x-7}" y="{y-7}" width="14" height="14" fill="#fff" stroke="{c}" stroke-width="2.4"/>')
        g.text(264, y + 5, a, 14.5, "end", c, True); g.text(576, y + 5, b, 14.5, "start", c, True); g.text(878, y + 5, n, 13.5, "end")
    g.text(420, 76, "power wires", 13, color=GREY); g.text(420, 226, "signals", 13, color=GREY)
    g.text(576, 366, "New outputs:  RECT+ to topic 3,", 13.5, "start"); g.text(576, 386, "PGND to topics 3 and 4", 13.5, "start")
    return g
