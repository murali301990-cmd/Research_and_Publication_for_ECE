"""The circuits of section 3 of topic 4, drawn with IEEE symbols. check() compares every electrical connection with the model.

The connections of the model come from T04/equations_net.json (inside the modules) and T04/links.json (between the modules), both written by export_equations.m.
"""
import json
from pathlib import Path
from ieee_symbols import Sch, NET, INK
from circuits_T01 import ends, merge
from circuits_T03 import go, sign, CTL, CAL, SEN, S, C, joined, real as real_3

HERE = Path(__file__).resolve().parent
V = json.loads((HERE / "T04/model_values.json").read_text(encoding="utf-8")); B_, D_ = V["Bus"], V["Down"]
NOTE, ISO = "#46525f", "#7a3e9d"


def rs(g, x, y, w, h, title, s, r=None):
    """Latch with the set input S and the reset input R (R is stronger); s, r: heights of the inputs."""
    g.block(x, y, w, h, [], CTL); g.text(x + w / 2 + 8, y + h / 2 + 5, title, 14, bold=True); g.text(x + 11, s + 5, "S", 14, bold=True)
    if r: g.text(x + 11, r + 5, "R", 14, bold=True)


def c40():
    g = Sch(900, 238, "Key to the symbols"); g.zone(4, 4, 892, 230, ""); X = [56 + 98 * k for k in range(9)]
    top = [("relay contact", lambda x: g.contact("a", x - 35, 62)), ("resistor", lambda x: g.R("r", x - 32, 62, 64)), ("choke", lambda x: g.L_("b", x - 32, 66, 64)), ("diode", lambda x: g.D("i", x - 30, 62, 60, False)), ("polarised", lambda x: g.C("d", x, 30, pol=True)), ("capacitor", lambda x: g.C("d2", x, 30)), ("N-MOSFET", lambda x: g.fet("m", x + 4, 98)),
           ("ammeter", lambda x: g.meter("k", x, 62, "A")), ("voltmeter", lambda x: g.meter("l", x, 62, "V", True))]
    low = [("current source", lambda x: g.dep("j", x, 134, 204, "down")), ("driver", lambda x: (g.poly((x - 40, 170), (x + 42, 170)), g.amp(x - 26, 170, 50, 48))), ("summing point", lambda x: (g.summing(x, 170), g.poly((x - 40, 170), (x - 16, 170)), g.poly((x + 16, 170), (x + 40, 170)))),
           ("AND gate", lambda x: (g.poly((x - 40, 160), (x - 24, 160)), g.poly((x - 40, 180), (x - 24, 180)), g.poly((x + 24, 170), (x + 40, 170)), g.and_(x - 24, 170, 48, 48))), ("OR gate", lambda x: (g.poly((x - 40, 160), (x - 20, 160)), g.poly((x - 40, 180), (x - 20, 180)), g.poly((x + 24, 170), (x + 40, 170)), g.or_(x - 24, 170, 48, 48))),
           ("inverted", lambda x: (g.poly((x - 40, 170), (x + 42, 170)), g.amp(x - 26, 170, 46, 44), g.bubble(x + 25, 170))), ("latch", lambda x: rs(g, x - 36, 144, 72, 52, "latch", 158, 183)), ("block", lambda x: g.block(x - 36, 148, 72, 44, ["*name"], CAL)), ("joint, crossing", lambda x: (g.poly((x - 40, 170), (x - 6, 170)), g.poly((x - 24, 148), (x - 24, 192)), g.dot(x - 24, 170), g.poly((x + 8, 170), (x + 17, 170)), g.poly((x + 24, 148), (x + 24, 192)), g.path(f"M{x+17} 170 a7 7 0 0 1 14 0 h9")))]
    for row, y in ((top, 122), (low, 226)):
        for x, (t, f) in zip(X, row): f(x); g.text(x, y, t, 14)
    return g


def rails(g, T, B, right="BUS"):
    g.term("BUS", 96, T, net="BUS"); g.term("PGND", 96, B, net="PGND")
    if right: g.term(right + "@r" if right == "BUS" else right, 806, T, "right", "BUS"); g.term("PGND@r", 806, B, "right", "PGND")


def c41():
    g = Sch(900, 388, "4.1 Bus capacitor [N1]"); g.zone(96, 8, 700, 372, "[N1]  Bus capacitor: ripple and hold-up"); ends(g, "topic 3", "[N3] to [N5]", 0, 892); T, B = 90, 310; x, v = 330, 580
    g.wire("BUS", (96, T), (806, T)); g.wire("PGND", (96, B), (806, B)); g.dot(x, T); g.dot(x, B); g.dot(v, T); g.dot(v, B)
    g.wire("BUS", (x, T), (x, 112)); g.meter("I_C", x, 142, "A", True); g.wire("", (x, 172), (x, 200)); g.C("C_BUS", x, 200, pol=True); g.wire("PGND", (x, 260), (x, B)); g.name(x - 30, 147, "I_C", anchor="end"); g.name(x + 28, 226, "C_BUS", [f"{B_['C']*1e6:.0f} µF, 450 V", f"{B_['ESR']*1e3:.0f} mΩ inside"]); g.arrow(x - 30, 172, "d", "i_C")
    g.wire("BUS", (v, T), (v, 180)); g.meter("V_BUS", v, 210, "V", True); g.wire("PGND", (v, 240), (v, B)); g.name(v + 26, 252, "V_BUS"); go(g, (v + 17, 210), (690, 210)); g.text(696, 215, "v_b, stored", 14, "start", C, True)
    go(g, (x + 17, 142), (806, 142)); g.hop(v, 142, S, "BUS"); g.term("i_C", 806, 142, "right", S); g.arrow(150, T - 14, "r", "from D5"); g.arrow(660, T - 14, "r", "to the converters"); g.arrow(200, B + 24, "l", "return"); rails(g, T, B); return g


def c42():
    g = Sch(900, 470, "4.2 Heat and life [N2]"); g.zone(96, 8, 700, 454, "[N2]  From the current of C_BUS to its hours of life"); ends(g, "[N1]", "Scope, results", 0, 892); a, b = 100, 230
    g.term("i_C", 96, a, net=S); go(g, (96, a), (240, a)); g.dot(114, a, C); go(g, (114, a), (114, b), (132, b)); g.block(132, b - 24, 84, 48, ["*average", "one cycle"], SEN); go(g, (216, b), (240, b))
    for y in (a, b): g.block(240, y - 22, 64, 44, ["*square"], CAL); go(g, (304, y), (326, y)); g.block(326, y - 24, 88, 48, ["*mean", "since 10 ms"], SEN); g.dot(440, y, C)
    go(g, (414, a), (500, a), (500, 149)); go(g, (414, b), (500, b), (500, 181)); g.summing(500, 165); sign(g, 486, 144, "+"); sign(g, 486, 196, "−"); go(g, (440, a), (440, 56), (464, 56)); g.block(464, 40, 50, 32, ["*√"], CAL); go(g, (514, 56), (540, 56)); g.text(546, 61, "I_C (RMS), all", 14.5, "start", C, True)
    go(g, (440, b), (440, 280), (464, 280)); g.block(464, 264, 50, 32, ["*√"], CAL); go(g, (514, 280), (540, 280)); g.text(546, 285, "I_lf (RMS), 100 Hz part", 14.5, "start", C, True); g.dot(500, b, C)
    go(g, (516, 165), (536, 165)); g.block(536, 145, 64, 40, ["*≥ 0"], CTL); go(g, (600, 165), (650, 165)); g.dot(622, 165, C); go(g, (622, 165), (622, 112), (640, 112)); g.block(640, 96, 44, 32, ["*√"], CAL); go(g, (684, 112), (704, 112)); g.text(708, 117, "I_hf (RMS)", 14.5, "start", C, True)
    g.block(650, 147, 84, 36, ["*· ESR_hf"], CAL); go(g, (734, 165), (766, 165), (766, 182)); go(g, (500, b), (650, b)); g.block(650, b - 18, 84, 36, ["*· ESR_lf"], CAL); go(g, (734, b), (766, b), (766, 214)); g.summing(766, 198); go(g, (782, 198), (806, 198)); g.term("P_C", 806, 198, "right", S)
    y = 380; g.term("P_C@2", 96, y, net=S); go(g, (96, y), (120, y)); g.block(120, y - 24, 96, 48, ["*· R_th", f"{B_['R_th']:.2f} K/W"], CAL); go(g, (216, y), (244, y)); g.summing(260, y); g.block(204, 420, 112, 30, [f"*T_air = {B_['T_air']:.0f} °C"], CTL); go(g, (260, 420), (260, y + 16)); go(g, (276, y), (374, y)); g.dot(320, y, C)
    go(g, (320, y), (320, 336), (806, 336)); g.term("T_cap", 806, 336, "right", S); g.summing(390, y); sign(g, 366, y - 8, "−"); sign(g, 404, y + 32, "+"); g.block(330, 420, 120, 30, [f"*T_0 = {B_['T_0']:.1f} °C"], CTL); go(g, (390, 420), (390, y + 16)); go(g, (406, y), (430, y)); g.block(430, y - 24, 84, 48, ["*· ln 2 / 10", "per K"], CAL); go(g, (514, y), (540, y)); g.block(540, y - 24, 70, 48, ["*e^x"], CAL); go(g, (610, y), (636, y)); g.block(636, y - 24, 96, 48, [f"*· {B_['L_0']:.0f} h"], CAL); go(g, (732, y), (806, y)); g.term("life", 806, y, "right", S); return g


def c43():
    g = Sch(900, 440, "4.3 Pre-charge of the second rail, power path [N3]"); g.zone(96, 8, 700, 424, "[N3]  Pre-charge and release, power path"); ends(g, "[N1]", "[N6]", 0, 892); T, U, L, B = 130, 72, 230, 350
    g.wire("BUS", (96, T), (330, T)); g.dot(150, T); g.dot(270, T); g.contact("K2", 330, T); g.wire("BUS", (400, T), (806, T)); g.dot(460, T); g.dot(520, T); g.dot(610, T); g.dot(700, T)
    g.wire("BUS", (270, T), (270, U), (335, U)); g.meter("V_K2", 365, U, "V"); g.wire("BUS", (395, U), (460, U), (460, T)); g.name(430, U - 14, "V_K2"); go(g, (365, U - 17), (365, 42), (490, 42)); g.text(496, 47, "dv, to the logic", 14, "start", C, True)
    g.wire("BUS", (150, T), (150, L), (180, L)); g.contact("K_PRE", 180, L); g.wire("", (250, L), (280, L)); g.R("R_PRE", 280, L, 60); g.wire("", (340, L), (390, L)); g.meter("I_PRE", 420, L, "A"); g.wire("BUS", (450, L), (520, L), (520, T))
    g.name(365, T + 26, "K2", anchor="middle"); g.name(215, L + 26, "K_PRE", anchor="middle"); g.name(310, L + 30, "R_PRE", [f"{B_['R_pre']:.0f} Ω"], "middle"); g.name(420, L + 38, "I_PRE", anchor="middle"); g.arrow(462, L - 12, "r", "i_pre")
    go(g, (365, 180), (365, 162), dash="5 4"); g.text(365, 196, "coil: K2", 14, color=C, bold=True); go(g, (215, 290), (215, 262), dash="5 4"); g.text(215, 308, "coil: KP", 14, color=C, bold=True)
    g.wire("BUS", (610, T), (610, 200)); g.D("D_K", 610, 260, 60); g.wire("PGND", (610, 260), (610, B)); g.dot(610, B); g.name(590, 234, "D_K", ["freewheel"], "end"); g.wire("BUS", (700, T), (700, 200)); g.R("R_TEST", 700, 200, 60, True); g.wire("PGND", (700, 260), (700, B)); g.dot(700, B); g.name(718, 226, "R_TEST", ["test only"])
    g.wire("PGND", (96, B), (806, B)); rails(g, T, B, "BUS2"); return g


def c43b():
    g = Sch(900, 760, "4.3 Pre-charge and release, logic [N3]"); g.zone(96, 8, 700, 744, "[N3]  The logic: three latches and one timer"); ends(g, "[N4], topic 3", "[N5], [N6]", 0, 892); b = lambda x, y, *t, w=84, f=CAL: g.block(x, y - 22, w, 44, list(t), f)
    a = 80; g.term("v_bus_m", 96, a, net=S); go(g, (96, a), (150, a)); g.dot(124, a, C); b(150, a, "*> 385 V"); go(g, (234, a), (270, a)); g.term("V_ref", 96, 132, net=S); go(g, (96, 132), (150, 132)); g.hop(124, 132, S, S); b(150, 132, "*> 399 V"); go(g, (234, 132), (252, 132), (252, 112), (270, 112)); g.and_(270, 96)
    go(g, (324, 96), (400, 96)); go(g, (124, a), (124, 186), (150, 186)); b(150, 186, "*< 350 V"); go(g, (234, 186), (280, 186)); g.term("TRIP_ALL", 96, 240, net=S); go(g, (96, 240), (252, 240), (252, 218), (280, 218)); g.or_(270, 202); go(g, (324, 202), (362, 202), (362, 166), (400, 166)); rs(g, 400, 76, 110, 110, "BUS_OK", 96, 166); go(g, (510, 131), (806, 131)); g.term("BUS_OK", 806, 131, "right", S)
    y = 310; g.term("BUS_OK@2", 96, y, net=S); go(g, (96, y), (150, y)); g.dot(124, y, C); g.block(150, y - 24, 110, 48, ["*timer", "since BUS_OK"], CTL); go(g, (260, y), (310, y)); g.dot(284, y, C); b(310, y, "*> 20 ms"); go(g, (394, y), (430, y)); g.term("dv", 96, 366, net=S); go(g, (96, 366), (310, 366)); g.hop(124, 366, S, S); g.hop(284, 366, S, S); b(310, 366, "*< 10 V"); go(g, (394, 366), (412, 366), (412, 342), (430, 342)); g.and_(430, 326)
    go(g, (484, 326), (570, 326)); rs(g, 570, 306, 110, 110, "ON", 326, 396); go(g, (124, y), (124, 408), (477, 408)); g.hop(284, 408, S, S); g.bubble(482, 408); g.or_(480, 396, 54, 48); go(g, (534, 396), (570, 396)); go(g, (680, 361), (720, 361)); g.text(726, 366, "ON", 15, "start", C, True)
    z = 500; go(g, (284, y), (284, z), (310, z)); b(310, z, "*> 50 ms"); go(g, (394, z), (430, z)); g.text(330, 551, "ON", 15, "end", C, True); go(g, (336, 546), (412, 546), (412, 532), (421, 532)); g.bubble(426, 532); g.and_(430, 516); go(g, (484, 516), (570, 516)); rs(g, 570, 490, 110, 52, "PRE_FAIL", 516); go(g, (680, 516), (720, 516)); g.dot(700, 516, C); g.text(726, 521, "PRE_FAIL", 15, "start", C, True)
    go(g, (700, 516), (700, 450), (456, 450), (456, 384), (489, 384)); g.hop(456, 408, S, S)
    q = 610; g.term("BUS_OK@3", 96, q, net=S); go(g, (96, q), (150, q)); g.text(90, 639, "PRE_FAIL", 15, "end", C, True); go(g, (96, 634), (141, 634)); g.bubble(146, 634); g.and_(150, 622, 54, 48); go(g, (204, 622), (230, 622)); g.amp(230, 622, 42, 40); go(g, (272, 622), (306, 622)); g.text(312, 627, "KP, coil of K_PRE", 14.5, "start", C, True)
    g.text(462, 647, "ON", 15, "end", C, True); go(g, (468, 642), (490, 642), head=False); g.dot(490, 642, C); g.line([(490, 610), (490, 710)], C, 1.9, head=False); go(g, (490, 610), (668, 610)); go(g, (490, 678), (660, 678)); g.dot(490, 678, C); go(g, (490, 710), (520, 710)); g.block(520, 692, 90, 36, ["*delay 10 ms"], CTL); go(g, (610, 710), (660, 710)); g.dot(632, 710, C); go(g, (632, 710), (632, 634), (668, 634)); g.hop(632, 678, S, S)
    g.or_(660, 622, 54, 48); go(g, (714, 622), (730, 622), head=False); g.amp(730, 622, 36, 36); g.text(772, 610, "K2", 14.5, color=C, bold=True); go(g, (766, 622), (786, 622)); g.and_(660, 694); go(g, (714, 694), (806, 694)); g.term("RUN_AB", 806, 694, "right", S); return g


def c44():
    g = Sch(900, 470, "4.4 Measuring the bus voltage [N4]"); g.zone(96, 8, 700, 454, "[N4]  Divider, isolated amplifier, converter"); ends(g, "[N1]", "[N3], [N5]", 0, 892); T, M, B, x = 66, 180, 288, 200
    g.wire("BUS", (96, T), (x, T), (x, 90)); g.R("R_H", x, 90, 60, True); g.wire("", (x, 150), (x, M)); g.dot(x, M); g.wire("", (x, M), (x, 200)); g.R("R_LO", x, 200, 60, True); g.wire("PGND", (x, 260), (x, B)); g.dot(x, B); g.wire("PGND", (96, B), (430, B)); g.name(x + 18, 116, "R_H", ["3 × 665 kΩ"]); g.name(x - 18, 226, "R_LO", ["8.06 kΩ"], "end")
    g.wire("", (x, M), (430, M)); g.dot(300, M); g.wire("", (300, M), (300, 200)); g.C("C_F", 300, 200); g.wire("PGND", (300, 260), (300, B)); g.dot(300, B); g.name(326, 236, "C_F", ["1 nF"]); g.wire("", (430, M), (430, 200)); g.meter("V_TAP", 430, 230, "V", True); g.wire("PGND", (430, 260), (430, B)); g.name(404, 226, "V_TAP", anchor="end"); g.text(320, M - 12, f"tap, {B_['V_tap']:.3f} V at 400 V", 14, "start", NOTE)
    go(g, (447, 230), (500, 230)); g.dot(474, 230, C); go(g, (474, 230), (474, 100), (806, 100)); g.term("v_tap", 806, 100, "right", S); g.text(640, 88, "to the 430 V comparator, mains side", 13.5, color=NOTE)
    g.path("M796 128 H560 V204 M560 256 V304 H104", ISO, 2.2, dash="9 6"); g.block(500, 204, 120, 52, ["*AMC1311B", "1 V/V, 1.6 µs"], SEN); g.text(690, 150, "isolated side, SGND", 14, color=ISO, bold=True); g.text(112, 326, "isolation barrier", 14, "start", ISO, True); go(g, (620, 230), (650, 230)); g.amp(650, 230, 58, 54, CAL); g.text(669, 235, "1.5", 14, bold=True)
    go(g, (708, 230), (756, 230), (756, 340), (112, 340), (112, 400), (130, 400)); X = [130, 250, 370, 490, 620]
    for k, (n, t, f, w) in enumerate((("*R-C filter", "33 µs", CAL, 96), ("*limit", "0 to 3.3 V", CTL, 96), ("*sample", "every 15.4 µs", SEN, 96), ("*12 bit", "0.806 mV", SEN, 96), (f"*· {B_['K_back']:.1f}", "in the program", CAL, 110))):
        g.block(X[k], 376, w, 48, [n, t], f); go(g, (X[k] + w, 400), (X[k + 1] if k < 4 else 806, 400))
    g.term("v_bus_m", 806, 400, "right", S); g.text(746, 276, f"{B_['V_tap']*B_['K_a']:.2f} V", 14, "end", NOTE); g.term("BUS", 96, T, net="BUS"); g.term("PGND", 96, B, net="PGND"); return g


def c45():
    g = Sch(900, 752, "4.5 Overvoltage trip and safe discharge [N5]"); g.zone(96, 8, 700, 736, "[N5]  Trip at 430 V, bleeder and active discharge"); ends(g, "[N1]", "[N3], topic 3", 0, 892); T, B, x, d = 66, 280, 200, 400
    g.wire("BUS", (96, T), (806, T)); g.wire("PGND", (96, B), (806, B)); [g.dot(*p) for p in ((x, T), (x, B), (d, T), (d, B))]; g.wire("BUS", (x, T), (x, 130)); g.R("R_BL", x, 130, 60, True); g.wire("PGND", (x, 190), (x, B)); g.name(x + 20, 156, "R_BL", ["66 kΩ, 2.4 W", "always on"])
    g.wire("BUS", (d, T), (d, 74)); g.R("R_DIS", d, 74, 54, True); g.meter("I_DIS", d, 158, "A", True); g.wire("", (d, 188), (d, 198)); g.fet("Q_DIS", d, 268); g.wire("PGND", (d, 268), (d, B)); g.name(d + 20, 100, "R_DIS", ["1 kΩ, 160 W pulse"]); g.name(d + 26, 163, "I_DIS"); g.name(d + 34, 238, "Q_DIS");
    g.wire(S, (d - 40, 246), (d - 60, 246)); g.term("g_dis@1", d - 60, 246, net=S); g.arrow(d - 24, 84, "d", "i_dis")
    y = 350; g.term("v_tap", 96, y, net=S); go(g, (96, y), (126, y)); g.block(126, y - 24, 100, 48, [f"*> {B_['V_cmp']:.3f} V", "= 430 V"], CAL); go(g, (226, y), (250, y)); g.block(250, y - 24, 84, 48, ["*delay", "500 ns"], CTL); go(g, (334, y), (360, y)); g.block(360, y - 24, 90, 48, ["*latch", "stays at 1"], CTL); go(g, (450, y), (528, y))
    g.term("TRIP", 96, 408, net=S); go(g, (96, 408), (490, 408), (490, 374), (528, 374)); g.or_(520, 362, 54, 48); go(g, (574, 362), (806, 362)); g.term("TRIP_ALL", 806, 362, "right", S); g.dot(604, 362, C); go(g, (604, 362), (604, 430), (641, 430)); g.bubble(646, 430); g.and_(650, 442, 54, 48); g.term("PFC_EN", 96, 454, net=S); go(g, (96, 454), (650, 454)); go(g, (704, 442), (806, 442)); g.term("PFC_RUN", 806, 442, "right", S)
    a = 530; g.term("AC_OK", 96, a, net=S); go(g, (96, a), (140, a)); g.dot(116, a, C); g.block(140, a - 24, 112, 48, ["*timer", "mains missing"], CTL); go(g, (252, a), (280, a)); g.block(280, a - 22, 84, 44, ["*> 0.3 s"], CAL); go(g, (364, a), (520, a)); g.block(390, 542, 96, 24, ["*1 = fitted"], CTL); go(g, (486, 554), (520, 554)); g.term("BUS_OK", 96, 578, net=S); go(g, (96, 578), (511, 578)); g.hop(116, 578, S, S); g.bubble(516, 578); g.block(390, 590, 96, 24, ["*< 3 s"], CAL); go(g, (486, 602), (520, 602)); g.and_(520, 566, 60, 104)
    go(g, (580, 566), (806, 566)); g.term("DIS_ON", 806, 566, "right", S); g.dot(610, 566, C); g.dot(640, 566, C); go(g, (610, 566), (610, 660), (370, 660)); g.block(258, 636, 112, 48, ["*timer", "on-time"], CTL); go(g, (258, 660), (236, 660), (236, 602), (390, 602)); go(g, (116, a), (116, 716), (314, 716), (314, 684)); g.text(324, 712, "reset", 13.5, "start", NOTE)
    go(g, (640, 566), (640, 620), (664, 620)); g.amp(664, 620, 46, 44); g.text(686, 658, "driver, 12 V", 13.5); g.wire(S, (710, 620), (806, 620)); g.pin("DRVD", 710, 620); g.term("g_dis@2", 806, 620, "right", S); rails(g, T, B); return g


def c46():
    g = Sch(900, 640, "4.6 Input filters of further converters [N6]"); g.zone(96, 8, 700, 624, "[N6]  Two converters on the second rail, each with a damped filter"); ends(g, "[N3]", "topics 6, 9", 0, 892); r = 420
    g.wire("BUS", (96, 90), (150, 90)); g.dot(130, 90); g.wire("BUS", (130, 90), (130, 360), (150, 360)); g.wire("PGND", (96, 570), (806, 570)); g.dot(r, 570); g.wire("PGND", (r, 570), (r, 250)); g.dot(r, 520); g.dot(r, 250)
    for q, y in (("A", 90), ("B", 360)):
        g.L_("L_F" + q, 150, y, 80); g.wire("BUS", (230, y), (256, y)); g.meter("I_" + q, 286, y, "A"); g.wire("BUS", (316, y), (806, y)); z = y + 160
        for x in (360, 500, 650): g.dot(x, y)
        g.wire("BUS", (360, y), (360, y + 50)); g.C("C_F" + q, 360, y + 50); g.wire("PGND", (360, y + 110), (360, z), (650, z)); g.dot(500, z); g.wire("BUS", (500, y), (500, y + 14)); g.R("R_D" + q, 500, y + 14, 54, True); g.wire("", (500, y + 68), (500, y + 80)); g.C("C_D" + q, 500, y + 80, 54); g.wire("PGND", (500, y + 134), (500, z)); g.wire("BUS", (650, y), (650, y + 48)); g.meter("V_" + q, 650, y + 78, "V", True); g.wire("PGND", (650, y + 108), (650, z))
        g.name(190, y - 20, "L_F" + q, anchor="middle"); g.text(190, y + 24, "1 mH, 0.3 Ω", 14, color=NOTE); g.name(286, y + 38, "I_" + q, anchor="middle"); g.name(334, y + 76, "C_F" + q, ["1 µF"], "end"); g.name(520, y + 46, "R_D" + q, ["18 Ω"]); g.name(526, y + 106, "C_D" + q, ["4.7 µF"]); g.name(676, y + 83, "V_" + q); g.arrow(700, y - 14, "r", "i_in" + q); g.term(q, 806, y, "right", "BUS")
    g.hop(r, 360, "BUS", "PGND"); g.text(560, 208 + 62, "damping branch", 14, color=NOTE); g.term("BUS2", 96, 90, net="BUS"); g.term("PGND", 96, 570, net="PGND"); g.term("PGND@r", 806, 570, "right", "PGND"); return g


def c47():
    g = Sch(1400, 830, "4.7 Topic 4 complete, between topic 3 and topics 5, 6 and 9"); T, B, R = 110, 430, NET["BUS"]
    for x, w, t in ((150, 120, "[N1]"), (286, 214, "[N5]  bleeder, discharge"), (516, 122, "[N4]"), (654, 246, "[N3]  pre-charge")): g.zone(x, 30, w, 424, t)
    g.block(8, 80, 116, 370, ["*TOPIC 3", "PFC stage", "65 kHz"], "#fdf6ee"); g.pin("T3.BUS", 124, T); g.pin("T3.PGND", 124, B); g.wire("BUS", (124, T), (1230, T)); g.wire("PGND", (124, B), (1190, B))
    g.wire("BUS", (196, T), (196, 220)); g.C("C_BUS", 196, 220, pol=True); g.wire("PGND", (196, 280), (196, B)); g.dot(196, T); g.dot(196, B); g.name(229, 306, "C_BUS", anchor="middle"); g.text(229, 324, "820 µF", 14, color=NOTE)
    g.wire("BUS", (316, T), (316, 220)); g.R("R_BL", 316, 220, 60, True); g.wire("PGND", (316, 280), (316, B)); g.dot(316, T); g.dot(316, B); g.name(332, 246, "R_BL", ["66 kΩ"]); g.wire("BUS", (432, T), (432, 150)); g.R("R_DIS", 432, 150, 60, True); g.wire("", (432, 210), (432, 300)); g.fet("Q_DIS", 432, 370); g.wire("PGND", (432, 370), (432, B)); g.dot(432, T); g.dot(432, B); g.name(448, 176, "R_DIS", ["1 kΩ"]); g.name(398, 300, "Q_DIS", anchor="end"); g.wire(S, (392, 348), (384, 348)); g.term("DIS_ON@1", 384, 348, "none", S); g.text(376, 372, "DIS_ON", 14, "middle", C, True)
    g.wire("BUS", (556, T), (556, 170)); g.R("R_H", 556, 170, 60, True); g.wire("", (556, 230), (556, 300)); g.dot(556, 266); g.R("R_LO", 556, 300, 60, True); g.wire("PGND", (556, 360), (556, B)); g.dot(556, T); g.dot(556, B); g.name(572, 196, "R_H", ["2 MΩ"]); g.name(572, 326, "R_LO", ["8 kΩ"]); go(g, (556, 266), (600, 266)); g.text(604, 271, "tap", 14, "start", C, True)
    U, L = 200, 290; g.dot(680, T); g.wire("BUS", (680, T), (680, L), (690, L)); g.dot(680, U); g.wire("BUS", (680, U), (730, U)); g.contact("K2", 730, U); g.wire("BUS", (800, U), (950, U)); g.contact("K_PRE", 690, L, 66); g.wire("", (756, L), (764, L)); g.R("R_PRE", 764, L, 56); g.wire("BUS", (820, L), (850, L), (850, U)); g.dot(850, U); g.dot(880, U); g.wire("BUS", (880, U), (880, 330)); g.D("D_K", 880, 390, 60); g.wire("PGND", (880, 390), (880, B)); g.dot(880, B)
    g.name(765, U + 26, "K2", anchor="middle"); g.name(723, L + 26, "K_PRE", anchor="middle"); g.name(794, L + 30, "R_PRE", ["220 Ω"], "middle"); g.name(862, 366, "D_K", anchor="end"); g.text(925, U - 12, "BUS2", 14.5, color=R, bold=True)
    g.wire("BUS", (926, U), (926, 320), (950, 320)); g.dot(926, U); g.wire("PGND", (936, B), (936, 228), (950, 228)); g.dot(936, B); g.wire("PGND", (936, 348), (950, 348)); g.dot(936, 348); g.hop(936, 320, "BUS", "PGND")
    for q, y, t in (("A", 182, "topic 6"), ("B", 302, "topic 9")):
        g.block(950, y, 200, 64, [f"*[N6]  filter {q}", f"L_F{q}, C_F{q}, R_D{q}, C_D{q}"], "#fff3e0"); g.pin(f"F{q}.I", 950, y + 18); g.pin(f"F{q}.P", 950, y + 46); g.pin(f"F{q}.O", 1150, y + 32); g.wire("BUS", (1150, y + 32), (1230, y + 32)); g.hop(1190, y + 32, "BUS", "PGND")
        g.block(1230, y, 162, 64, ["*TOPIC " + ("6" if q == "A" else "9"), "DC-DC, 300 W" if q == "A" else "inverter, 200 W"], "#fdf1ef"); g.pin(f"T{q}.I", 1230, y + 32); g.pin(f"T{q}.P", 1230, y + 52); g.wire("PGND", (1190, y + 52), (1230, y + 52)); g.dot(1190, y + 52)
    g.block(1230, 80, 162, 84, ["*TOPIC 5", "LLC converter", "542 W, 48 V"], "#fdf1ef"); g.pin("T5.I", 1230, T); g.pin("T5.P", 1230, 142); g.wire("PGND", (1190, B), (1190, 142), (1230, 142)); g.text(1010, T - 12, "BUS+  400 V", 15, color=R, bold=True); g.text(1010, B - 10, "PGND", 14, color=NET["PGND"], bold=True)
    g.zone(150, 480, 1242, 342, "Measuring, release and protection", "#f3faf5", "#b9dcc3", "#267a3e"); y = 530
    g.block(270, y, 190, 72, ["*[N4]", "isolated amplifier, 12 bit"], SEN); g.block(620, y, 190, 72, ["*[N3]", "release and pre-charge"], CTL); g.block(620, 700, 190, 84, ["*[N5]", "430 V, 500 ns, latch,", "discharge timer"], CTL); g.block(270, 706, 190, 72, ["*[N2]", "heat and life"], SEN)
    g.term("tap@o", 220, y + 36, net=S); go(g, (220, y + 36), (270, y + 36)); go(g, (460, y + 36), (620, y + 36)); g.dot(520, y + 36, C); g.text(565, y + 26, "v_bus_m", 14.5, color=C, bold=True); go(g, (520, y + 36), (520, 510), (1010, 510)); g.term("v_bus_m", 1010, 510, "right", S)
    g.term("V_ref@o", 574, y + 60, net=S); go(g, (574, y + 60), (620, y + 60)); go(g, (810, y + 18), (1010, y + 18)); g.term("BUS_OK", 1010, y + 18, "right", S); g.text(1090, y + 23, "starts topic 5", 14, "start", NOTE); go(g, (810, y + 54), (1010, y + 54)); g.term("RUN_AB", 1010, y + 54, "right", S); g.text(1090, y + 59, "starts topics 6 and 9", 14, "start", NOTE); go(g, (640, y + 72), (640, 630), (560, 630)); g.text(552, 635, "coils of K_PRE and K2", 14, "end", C, True)
    go(g, (680, 700), (680, y + 72)); g.text(672, 676, "TRIP_ALL", 14.5, "end", C, True); go(g, (750, y + 72), (750, 700)); g.text(758, 660, "BUS_OK", 14.5, "start", C, True)
    for n, yy in (("tap@o2", 712), ("TRIP@o", 732), ("PFC_EN@o", 752), ("AC_OK@o", 772)): g.term(n, 574, yy, net=S); go(g, (574, yy), (620, yy))
    for n, yy, t in (("TRIP_ALL", 712, "stops everything"), ("PFC_RUN", 742, "enables topic 3"), ("DIS_ON", 772, "gate of Q_DIS")): go(g, (810, yy), (1010, yy)); g.term(n, 1010, yy, "right", S); g.text(1100, yy + 5, t, 14, "start", NOTE)
    g.term("i_C@o", 220, 742, net=S); go(g, (220, 742), (270, 742)); go(g, (460, 742), (486, 742)); g.text(470, 730, "T_cap", 14.5, "start", C, True); return g


# ---------------------------------------------------------------- comparison with the model
FILES = {c41: "N1_Bus_Capacitor", c43: "N3_Precharge_Release", c44: "N4_Bus_Sensing", c45: "N5_OVP_Discharge", c46: "N6_Converter_Filters"}


def real(p):
    """Pin of the drawing -> terminal of the model."""
    q = p.split("@")[0]
    if q == "DRVD": return "S2PS_gD.R1"
    n, _, k = q.partition(".")
    return n + {"1": ".L2", "2": ".R1"}[k] if k and n in ("K2", "K_PRE") else real_3(p)


def model_nets(module):
    raw = next(r for r in json.loads((HERE / "T04/equations_net.json").read_text(encoding="utf-8")) if r["module"] == module)
    ports = {b["name"] for b in raw["blocks"] if b["type"] == "PMIOPort"}
    return merge([{(x.rsplit(".", 1)[0] + ".PORT") if x.rsplit(".", 1)[0] in ports else x for x in net} for net in raw["nets"]])


N = lambda a, b: f"{a}.{b}"
M1, M3, M4, M5, M6 = (FILES[f] for f in (c41, c43, c44, c45, c46)); E = "DOWN_T06_T09_Converters"
LINK = {"T3.BUS": "T03_PFC_Stage.BUS", "T3.PGND": "T02_AC_DC_Front_End.PGND", "C_BUS.1": N(M1, "BUS"), "C_BUS.2": N(M1, "PGND"), "R_BL.1": N(M5, "BUS"), "R_DIS.1": N(M5, "BUS"), "R_BL.2": N(M5, "PGND"), "Q_DIS.S": N(M5, "PGND"), "R_H.1": N(M4, "BUS"), "R_LO.2": N(M4, "PGND"), "K2.1": N(M3, "BUS"), "K_PRE.1": N(M3, "BUS"), "K2.2": N(M3, "BUS2"), "R_PRE.2": N(M3, "BUS2"), "D_K.2": N(M3, "BUS2"), "D_K.1": N(M3, "PGND"),
        "FA.I": N(M6, "BUS2"), "FB.I": N(M6, "BUS2"), "FA.P": N(M6, "PGND"), "FB.P": N(M6, "PGND"), "FA.O": N(M6, "A"), "FB.O": N(M6, "B"), "TA.I": N(E, "A"), "TB.I": N(E, "B"), "TA.P": N(E, "PGND"), "TB.P": N(E, "PGND"), "T5.I": "DOWN_T05_LLC.BUS", "T5.P": "DOWN_T05_LLC.PGND"}


def check():
    total = 0
    for f in FILES:
        g = f(); model = model_nets(FILES[f]); known = set().union(*model); have = {frozenset({real(p) for p in q} & known) for q in joined(g)} - {frozenset()}; pins = set().union(*have); have = {frozenset(q) for q in merge(have)}; need = {frozenset(q & pins) for q in model if q & pins}
        lost = {real(p) for q in joined(g) for p in q if "." in p or p == "DRVD"} - known; assert not lost, (g.title, "not in the model", lost)
        assert need == have, (g.title, "only in drawing", have - need, "only in model", need - have); total += len(pins); print(f"{g.title}: {len(pins)} pins, connections equal to the model")
    g = c47(); links = [set(q) for q in json.loads((HERE / "T04/links.json").read_text(encoding="utf-8"))]; known = set().union(*links); have = {frozenset({LINK[p] for p in q if p in LINK}) for q in joined(g)} - {frozenset()}; pins = set().union(*have); assert pins <= known, pins - known; have = {frozenset(q) for q in merge(have)}; need = {frozenset(q & pins) for q in merge(links) if q & pins}
    assert need == have, (g.title, "only in drawing", have - need, "only in model", need - have); total += len(pins); print(f"{g.title}: {len(pins)} connections between the modules equal to the model"); return total


ALL = (c40, c41, c42, c43, c43b, c44, c45, c46, c47)
if __name__ == "__main__":
    import sys
    o = Path(sys.argv[1])
    for f in ALL: (o / f"{f.__name__}.svg").write_text(f().svg(), encoding="utf-8")
    if "check" in sys.argv: print(check(), "pins compared")
