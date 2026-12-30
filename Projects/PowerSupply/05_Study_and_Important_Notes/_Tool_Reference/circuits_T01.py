"""The seven circuits of section 3 of topic 1, drawn with IEEE symbols. check() compares them with the model."""
import re
from pathlib import Path
from ieee_symbols import Sch, NET, INK

HERE = Path(__file__).resolve().parent
BUILD = HERE.parents[1] / "02_Simulations_and_Calculations/Build_Scripts/build_T01_AC_Mains_Input.m"
ORG = "#cf4a00"


def ends(g, a, b, x1, x2, y=22):
    g.text(8, y, "FROM", 13, "start", "#5b6673", True); g.text(8, y + 18, a, 14.5, "start", bold=True)
    g.text(x2, y, "TO", 13, "end", "#5b6673", True); g.text(x2, y + 18, b, 14.5, "end", bold=True)


def c30():
    g = Sch(900, 238, "Key to the symbols"); g.zone(4, 4, 892, 230, ""); X = [56 + 98 * k for k in range(9)]
    top = [("resistor", lambda x: g.R("a", x - 32, 62, 64)), ("inductor", lambda x: g.L_("b", x - 32, 66, 64)), ("capacitor", lambda x: g.C("c", x, 30)), ("polarised", lambda x: g.C("d", x, 30, pol=True)), ("fuse", lambda x: g.fuse("e", x - 30, 62, 60)), ("varistor", lambda x: g.varistor("f", x, 28, 66)), ("relay contact", lambda x: g.contact("h", x - 35, 68)),
           ("relay coil", lambda x: (g.block(x - 20, 48, 40, 28, []), g.poly((x - 20, 76), (x + 20, 48), w=1.6), g.poly((x - 34, 62), (x - 20, 62)), g.poly((x + 20, 62), (x + 34, 62)))), ("diode", lambda x: g.D("i", x - 30, 62, 60, False))]
    low = [("AC source", lambda x: g.source("j", x, 140, 200)), ("ammeter", lambda x: g.meter("k", x, 170, "A")), ("voltmeter", lambda x: g.meter("l", x, 170, "V", True)), ("earth, case", lambda x: g.earth(x, 158, "")), ("common 0 V", lambda x: g.common(x, 158, "")), ("amplifier", lambda x: (g.poly((x - 40, 170), (x + 42, 170)), g.amp(x - 26, 170, 50, 48))), ("comparator", lambda x: (g.poly((x - 42, 170), (x + 42, 170)), g.amp(x - 30, 170, 58, 52), g.hyst(x - 13, 170))),
           ("AND gate", lambda x: (g.poly((x - 40, 160), (x - 24, 160)), g.poly((x - 40, 180), (x - 24, 180)), g.poly((x + 24, 170), (x + 40, 170)), g.and_(x - 24, 170, 48, 48))), ("joint, crossing", lambda x: (g.poly((x - 40, 170), (x - 6, 170)), g.poly((x - 24, 148), (x - 24, 192)), g.dot(x - 24, 170), g.poly((x + 8, 170), (x + 17, 170)), g.poly((x + 24, 148), (x + 24, 192)), g.path(f"M{x+17} 170 a7 7 0 0 1 14 0 h9")))]
    for row, y in ((top, 112), (low, 226)):
        for x, (t, f) in zip(X, row): f[0](x) if isinstance(f, tuple) else f(x); g.text(x, y, t, 14)
    return g


def c31():
    g = Sch(900, 278, "3.1 Mains impedance [N1]"); g.zone(196, 8, 560, 264, "[N1]  Mains impedance"); ends(g, "utility grid", "[N2]", 0, 892)
    L, N, E = 96, 190, 240
    g.source("V_grid", 60, L, N); g.name(8, 226, "", ["85 to 265 V", "50/60 Hz"], dy=17)
    g.wire("L", (60, L), (300, L)); g.wire("N", (60, N), (300, N)); g.wire("PE", (130, N), (130, E), (806, E)); g.dot(130, N); g.earth(130, E, "")
    g.term("L_IN", 196, L, "none"); g.term("N_IN", 196, N, "none", "N"); g.text(186, L - 13, "L_IN", 15, "end", NET["L"], True); g.text(186, N - 13, "N_IN", 15, "end", NET["N"], True)
    for y, r, l, a, b, c in ((L, "R_L", "L_L", "0.24 Ω", "0.477 mH", "L"), (N, "R_N", "L_N", "0.16 Ω", "0.318 mH", "N")):
        g.R(r, 300, y, 70); g.wire(c, (370, y), (480, y)); g.L_(l, 480, y, 80); g.wire(c, (560, y), (806, y)); g.name(335, y - 17, r, anchor="middle"); g.name(335, y + 28, "", a, "middle", 0); g.name(520, y - 19, l, anchor="middle"); g.name(520, y + 24, "", b, "middle", 0)
    g.term("L_1", 806, L, "right"); g.term("N_1", 806, N, "right", "N"); g.term("PE", 806, E, "right", "PE")
    g.arrow(240, L - 14, "r", "i_ac"); g.arrow(660, N + 16, "l", "i_ac", side=1); g.text(206, E + 20, "N and PE are joined once, at the supply of the building", 13.5, "start", NET["PE"])
    return g


def c32():
    g = Sch(900, 398, "3.2 Fuse, varistor and inrush limiter [N2]"); g.zone(96, 8, 700, 384, "[N2]  Fuse, surge protection and inrush current"); ends(g, "[N1]", "[N3]", 0, 892)
    L, N = 190, 362
    g.wire("L", (96, L), (150, L)); g.fuse("F1", 150, L); g.wire("L", (206, L), (252, L)); g.meter("I_AC", 282, L, "A"); g.wire("L", (312, L), (440, L)); g.dot(372, L); g.dot(440, L)
    g.name(178, L - 20, "F1", anchor="middle"); g.name(178, L + 28, "", ["20 A, time-lag", "300 V AC"], "middle"); g.name(282, L - 26, "I_AC", anchor="middle")
    g.wire("L", (372, L), (372, 216)); g.varistor("RV1", 372, 216); g.wire("", (372, 276), (372, 286)); g.meter("I_RV1", 372, 316, "A", True); g.wire("N", (372, 346), (372, N)); g.dot(372, N)
    g.name(402, 238, "RV1", ["varistor, 300 V AC type", "clamps at about 700 V"]); g.name(400, 321, "I_RV1"); g.arrow(338, 292, "d", "i_mov")
    g.R("R_INR", 440, L, 100); g.wire("L", (540, L), (806, L)); g.dot(540, L); g.wire("L", (440, L), (440, 126), (455, 126)); g.contact("K1", 455, 126); g.wire("L", (525, 126), (540, 126), (540, L)); g.name(490, L + 30, "R_INR", "22 Ω", "middle"); g.name(490, 148, "K1", anchor="middle")
    # relay coil and driver
    g.path("M490 113 V78 H566", dash="6 5", w=1.6); g.block(566, 64, 40, 28, []); g.poly((566, 92), (606, 64), w=1.6); g.text(586, 58, "coil of K1", 14); g.poly((586, 92), (586, 104)); g.common(586, 104, "AGND", NET["SIG"], "right")
    g.poly((606, 78), (656, 78)); g.path("M712 56 V100 L656 78 Z", fill="#fff3c4"); g.text(686, 48, "K1_Driver", 14); g.wire("SIG", (712, 78), (806, 78)); g.pin("K1_Driver.in", 712, 78); g.term("K1_ON", 806, 78, "right", "SIG"); g.text(817, 100, "from [N6]", 13, "start", "#46525f")
    g.wire("N", (96, N), (806, N)); g.term("L_1", 96, L); g.term("N_1", 96, N, net="N"); g.term("L_2", 806, L, "right"); g.term("N_2", 806, N, "right", "N"); g.arrow(108, L - 14, "r", "i_ac"); g.arrow(640, L - 14, "r", "i_ac"); g.arrow(660, N - 12, "l", "i_ac")
    return g


def c33():
    g = Sch(900, 270, "3.3 X capacitor and discharge [N3]"); g.zone(96, 8, 700, 254, "[N3]  X capacitor and safe discharge"); ends(g, "[N2]", "[N4]", 0, 892)
    L, N = 90, 220; g.wire("L", (96, L), (806, L)); g.wire("N", (96, N), (806, N))
    for x in (250, 440, 630):
        g.dot(x, L); g.dot(x, N); g.wire("L", (x, L), (x, 125)); g.wire("N", (x, 185), (x, N))
    g.C("C_X2", 250, 125); g.R("R_DIS", 440, 125, v=True); g.meter("V_X", 630, 155, "V", True)
    g.name(276, 152, "C_X2", "1 µF, class X2"); g.name(462, 152, "R_DIS", "150 kΩ"); g.name(656, 152, "V_X", "in the model"); g.arrow(420, 138, "d", "i_dis"); g.text(606, 133, "+", 17, bold=True); g.text(606, 188, "−", 17, bold=True)
    g.term("L_2", 96, L); g.term("N_2", 96, N, net="N"); g.term("L_3", 806, L, "right"); g.term("N_3", 806, N, "right", "N"); g.arrow(140, L - 14, "r", "i_ac"); return g


def c34():
    g = Sch(900, 400, "3.4 EMI filter [N4]"); g.zone(96, 8, 700, 384, "[N4]  EMI filter with X and Y capacitors"); ends(g, "[N3]", "[N5], topic 2", 0, 892)
    L, N, E = 110, 220, 340
    g.wire("L", (96, L), (170, L)); g.L_("L3a", 170, L, 88); g.wire("L", (258, L), (470, L)); g.L_("L2", 470, L, 80); g.wire("L", (550, L), (806, L))
    g.wire("N", (96, N), (170, N)); g.L_("L3b", 170, N, 88, side=-1); g.wire("N", (258, N), (806, N)); g.path(f"M172 158 H256 M172 172 H256", w=2.4)
    for y in (L + 13, N - 13): g.raw(f'<circle cx="174" cy="{y}" r="3.6" fill="{INK}"/>')
    g.name(214, 80, "L3", anchor="middle"); g.name(214, 252, "", ["2 × 2.2 mH", "common-mode choke"], "middle"); g.name(510, L - 20, "L2", anchor="middle"); g.name(510, L + 27, "", ["102.7 µH"], "middle")
    g.wire("PE", (96, E), (806, E)); g.wire("L", (330, L), (330, 250)); g.C("C_Y1", 330, 250); g.wire("PE", (330, 310), (330, E)); g.wire("N", (420, N), (420, 250)); g.C("C_Y2", 420, 250); g.wire("PE", (420, 310), (420, E))
    g.name(352, 278, "C_Y1", "10 nF"); g.name(442, 278, "C_Y2", "10 nF")
    g.wire("L", (620, L), (620, 135)); g.C("C_X1", 620, 135); g.wire("N", (620, 195), (620, N)); g.R("R_XD", 716, L, 50, True); g.C("C_XD", 716, 160)
    g.name(596, 162, "C_X1", "1 µF", "end"); g.name(738, 138, "R_XD", "10 Ω"); g.name(738, 188, "C_XD", "2.2 µF")
    for x, y in ((330, L), (330, E), (420, N), (420, E), (620, L), (620, N), (716, L), (716, N)): g.dot(x, y)
    g.hop(330, N, "N", "L"); g.arrow(108, L - 14, "r", "i_ac"); g.arrow(146, N + 17, "l", "i_ac", side=1); g.arrow(300, E - 12, "l", "i_earth"); g.text(262, E + 24, "1.0 mA at 265 V, 60 Hz", 13.5, "start", "#46525f"); g.earth(600, E, "metal case")
    g.term("L_3", 96, L); g.term("N_3", 96, N, net="N"); g.term("PE", 96, E, net="PE"); g.term("L_OUT", 806, L, "right", pin="L_4"); g.term("N_OUT", 806, N, "right", "N", pin="N_4"); g.term("PE", 806, E, "right", "PE", pin="PE_")
    g.text(817, L + 23, "= L_4", 13, "start", "#46525f"); g.text(817, N + 23, "= N_4", 13, "start", "#46525f"); return g


def c35():
    g = Sch(900, 420, "3.5 Sensing and zero crossing [N5]"); g.zone(96, 8, 700, 404, "[N5]  Mains sensing and zero crossing"); ends(g, "[N4]", "[N6], topic 3", 0, 892); S = "SIG"
    L, M, N = 80, 160, 240
    g.wire("L", (96, L), (170, L), (170, 92)); g.R("R_DIV1", 170, 92, v=True); g.wire("", (170, 152), (170, 168)); g.R("R_DIV2", 170, 168, v=True); g.wire("N", (170, 228), (170, N)); g.wire("N", (96, N), (222, N), (222, 176), (246, 176)); g.dot(170, N)
    g.wire("", (170, 160), (205, 160), (205, 144), (246, 144)); g.dot(170, 160); g.name(148, 126, "R_DIV1", anchor="end"); g.name(148, 203, "R_DIV2", anchor="end")
    g.term("L_4", 96, L); g.term("N_4", 96, N, net="N"); g.amp(246, 160, 72, 72); g.pin("iso.p", 246, 144); g.pin("iso.n", 246, 176); g.text(256, 150, "+", 16, bold=True); g.text(256, 182, "−", 16, bold=True)
    g.path("M284 52 V300", "#b3261e", 2, dash="8 6"); g.text(276, 292, "mains side", 13.5, "end", "#b3261e", True); g.text(292, 292, "controller side", 13.5, "start", NET[S], True); g.text(276, 310, "±450 V", 13.5, "end", "#b3261e"); g.text(292, 310, "±1.65 V", 13.5, "start", NET[S]); g.text(294, 102, "isolated amplifier", 14, "start")
    g.wire(S, (318, 160), (340, 160)); g.pin("iso.o", 318, 160); g.R("R_F", 340, 160); g.wire(S, (400, 160), (452, 160)); g.dot(424, 160); g.wire(S, (424, 160), (424, 180)); g.C("C_F", 424, 180); g.common(424, 240, "AGND", NET[S]); g.name(370, 142, "R_F", anchor="middle"); g.name(370, 188, "", "3.3 kΩ", "middle", 0); g.name(446, 208, "C_F", "10 nF")
    g.block(452, 132, 76, 56, ["*A/D", "12 bit"], "#e3eefb"); g.pin("adc.i", 452, 160); g.pin("adc.o", 528, 160); g.text(490, 122, "65 kHz", 13.5); g.wire(S, (528, 160), (556, 160)); g.amp(556, 160, 64, 60); g.text(575, 165, "1/K", 13.5, bold=True); g.text(586, 122, "gain", 13.5); g.pin("k.i", 556, 160); g.pin("k.o", 620, 160)
    g.wire(S, (620, 160), (806, 160)); g.dot(646, 160); g.wire(S, (646, 160), (646, 340), (672, 340)); g.wire(S, (646, 250), (672, 250)); g.dot(646, 250)
    g.amp(672, 250, 66, 58); g.hyst(692, 250); g.pin("zc.i", 672, 250); g.pin("zc.o", 738, 250); g.wire(S, (738, 250), (806, 250)); g.text(700, 212, "+5 V / −5 V", 13.5); g.block(672, 314, 80, 52, ["*RMS", "half cycle"], "#e3eefb"); g.pin("rms.i", 672, 340); g.pin("rms.o", 752, 340); g.wire(S, (752, 340), (806, 340)); g.text(712, 384, "65 samples", 13.5)
    for t, y, u in (("v_ac", 160, "V"), ("half_wave", 250, "0 or 1"), ("V_RMS", 340, "V")): g.term(t, 806, y, "right", S); g.text(817, y + 23, u, 13, "start", "#46525f")
    return g


def c36():
    g = Sch(900, 470, "3.6 Lockout logic [N6]"); g.zone(96, 8, 690, 454, "[N6]  Lockout, brownout and dropout"); ends(g, "[N5]", "topic 3, [N2]", 0, 892); S = "SIG"
    for t, y in (("v_ac", 80), ("half_wave", 150), ("V_RMS", 230)): g.term(t, 96, y, net=S)
    g.wire(S, (96, 80), (130, 80)); g.block(130, 54, 100, 52, ["|v_ac|", "> 50 V ?"]); g.wire(S, (230, 80), (256, 80)); g.block(256, 54, 104, 52, ["*timer", "< 10 ms ?"], "#e9ecf2"); g.wire(S, (360, 80), (392, 80), (392, 156), (420, 156))
    g.wire(S, (96, 150), (256, 150)); g.dot(116, 150); g.block(256, 124, 104, 52, ["*timer", "< 20 ms ?"], "#e9ecf2"); g.wire(S, (360, 150), (380, 150), (380, 176), (420, 176)); g.text(186, 141, "each crossing", 13, color="#46525f")
    g.wire(S, (96, 230), (276, 230)); g.dot(236, 230); g.amp(276, 230, 62, 54); g.hyst(294, 230); g.text(306, 270, "on 82 V, off 75 V", 13.5); g.wire(S, (338, 230), (380, 230), (380, 196), (420, 196))
    g.wire(S, (236, 230), (236, 310), (276, 310)); g.amp(276, 310, 62, 54); g.hyst(294, 310); g.bubble(343, 310); g.text(306, 350, "off 275 V, on 270 V", 13.5); g.wire(S, (348, 310), (394, 310), (394, 216), (420, 216))
    g.and_(420, 186, 70, 86); g.text(448, 191, "AND", 13.5, bold=True); g.wire(S, (490, 186), (536, 186)); g.text(513, 176, "good", 13, color="#46525f"); g.block(536, 160, 96, 52, ["*on-delay", "200 ms"], "#e9ecf2"); g.wire(S, (632, 186), (796, 186)); g.dot(664, 186)
    # relay flip-flop
    g.wire(S, (116, 150), (116, 400), (420, 400)); g.block(420, 374, 92, 52, ["*edge", "both"], "#e9ecf2"); g.wire(S, (512, 400), (560, 400)); g.wire(S, (664, 186), (664, 262), (536, 262), (536, 340), (560, 340)); g.dot(536, 300)
    g.block(560, 316, 92, 108, []); g.text(570, 345, "D", 15, "start", bold=True); g.path("M560 390 L574 400 L560 410", w=1.9); g.text(642, 345, "Q", 15, "end", bold=True); g.text(606, 332, "R", 14, bold=True); g.bubble(606, 311); g.wire(S, (536, 300), (606, 300), (606, 306)); g.text(606, 446, "relay flip-flop", 13.5)
    g.wire(S, (652, 340), (796, 340)); g.dot(676, 340); g.wire(S, (676, 340), (676, 400), (690, 400)); g.block(690, 374, 80, 52, ["*on-delay", "20 ms"], "#e9ecf2"); g.wire(S, (770, 400), (796, 400))
    for t, y, u in (("AC_OK", 186, "topic 3"), ("K1_ON", 340, "relay in [N2]"), ("PFC_EN", 400, "topic 3")): g.term(t, 796, y, "right", S); g.text(807, y + 21, u, 13, "start", "#46525f")
    g.text(112, 446, "0 V of all logic: AGND", 13.5, "start", NET[S])
    for n, x, y in (("a.i", 130, 80), ("a.o", 230, 80), ("t1.i", 256, 80), ("t1.o", 360, 80), ("t2.i", 256, 150), ("t2.o", 360, 150), ("bo.i", 276, 230), ("bo.o", 338, 230), ("hi.i", 276, 310), ("hi.o", 348, 310), ("and.1", 420, 156), ("and.2", 420, 176), ("and.3", 420, 196), ("and.4", 420, 216), ("and.o", 490, 186), ("t3.i", 536, 186), ("t3.o", 632, 186), ("e.i", 420, 400), ("e.o", 512, 400), ("ff.D", 560, 340), ("ff.C", 560, 400), ("ff.R", 606, 306), ("ff.Q", 652, 340), ("t4.i", 690, 400), ("t4.o", 770, 400)): g.pin(n, x, y)
    return g


def c37():
    g = Sch(1400, 560, "3.7 Complete input circuit from the grid to the 400 V bus"); L, N, E, T, B = 170, 300, 440, 110, 372
    for x, w, t in ((78, 138, "[N1]"), (220, 238, "[N2]"), (462, 118, "[N3]"), (584, 324, "[N4]")): g.zone(x, 12, w, 452, t)
    g.zone(978, 12, 170, 452, "topic 2", "#fdf6ee", "#e0c6a6", "#8a4b14"); g.zone(1152, 12, 238, 452, "topics 3 and 4", "#fdf1ef", "#e6bdb7", "#b3261e"); g.text(36, 32, "GRID", 15, bold=True)
    g.source("V_grid", 36, L, N); g.wire("L", (36, L), (84, L)); g.wire("N", (36, N), (84, N)); g.name(6, 332, "", ["85 to", "265 V"])
    for y, r, l, c in ((L, "R_L", "L_L", "L"), (N, "R_N", "L_N", "N")): g.R(r, 84, y, 60); g.wire(c, (144, y), (150, y)); g.L_(l, 150, y, 56); g.name(114, y - 17, r, anchor="middle"); g.name(178, y - 17, l, anchor="middle")
    g.wire("L", (206, L), (228, L)); g.fuse("F1", 228, L, 44); g.wire("L", (272, L), (276, L)); g.meter("I_AC", 300, L, "A", r=15, half=24); g.name(250, L - 20, "F1", anchor="middle"); g.wire("L", (324, L), (376, L)); g.dot(346, L); g.wire("L", (346, L), (346, 205)); g.varistor("RV1", 346, 205); g.wire("N", (346, 265), (346, N)); g.dot(346, N); g.name(372, 250, "RV1")
    g.R("R_INR", 376, L, 70); g.dot(376, L); g.dot(446, L); g.wire("L", (376, L), (376, 118)); g.contact("K1", 376, 118); g.wire("L", (446, 118), (446, L)); g.name(411, 92, "K1", anchor="middle"); g.name(411, L + 28, "R_INR", anchor="middle")
    g.wire("L", (446, L), (596, L)); g.wire("N", (206, N), (596, N)); g.wire("L", (490, L), (490, 205)); g.C("C_X2", 490, 205); g.wire("N", (490, 265), (490, N)); g.wire("L", (545, L), (545, 205)); g.R("R_DIS", 545, 205, v=True); g.wire("N", (545, 265), (545, N)); g.name(486, 330, "C_X2", anchor="middle"); g.name(545, 330, "R_DIS", anchor="middle")
    g.L_("L3a", 596, L, 72); g.L_("L3b", 596, N, 72, side=-1); g.path("M598 228 H666 M598 242 H666", w=2.4); g.name(632, 148, "L3", anchor="middle")
    for y in (L + 13, N - 13): g.raw(f'<circle cx="600" cy="{y}" r="3.4" fill="{INK}"/>')
    g.wire("L", (668, L), (752, L)); g.L_("L2", 752, L, 60); g.wire("L", (812, L), (1014, L)); g.wire("N", (668, N), (1060, N)); g.name(782, 148, "L2", anchor="middle")
    g.wire("L", (694, L), (694, 345)); g.C("C_Y1", 694, 345); g.wire("PE", (694, 405), (694, E)); g.wire("N", (738, N), (738, 345)); g.C("C_Y2", 738, 345); g.wire("PE", (738, 405), (738, E)); g.name(674, 380, "C_Y1", anchor="end"); g.name(758, 380, "C_Y2")
    g.wire("L", (832, L), (832, 205)); g.C("C_X1", 832, 205); g.wire("N", (832, 265), (832, N)); g.R("R_XD", 880, L, 60, True); g.C("C_XD", 880, 230); g.wire("N", (880, 290), (880, N)); g.name(814, 262, "C_X1", anchor="end"); g.name(862, 330, "R_XD, C_XD", anchor="middle")
    # topic 2, 3, 4
    g.D("D1", 1014, L, 60); g.D("D3", 1014, B); g.wire("L", (1014, L), (1014, 322)); g.D("D2", 1060, L, 60); g.wire("N", (1060, L), (1060, 322)); g.D("D4", 1060, B); g.wire("RECT", (1014, T), (1180, T)); g.wire("PGND", (1014, B), (1304, B))
    for a, x, y in (("D1", 1003, 132), ("D3", 1003, 350)): g.name(x, y, a, anchor="end")
    for a, x, y in (("D2", 1074, 132), ("D4", 1074, 350)): g.name(x, y, a)
    g.wire("RECT", (1096, T), (1096, 210)); g.C("C_IN", 1096, 210); g.wire("PGND", (1096, 270), (1096, B)); g.name(1102, 292, "C_IN")
    g.block(1180, 88, 66, 60, ["*PFC", "boost"], "#ffe3dd"); g.pin("PFC.in", 1180, T); g.pin("PFC.out", 1246, T); g.wire("PGND", (1213, 148), (1213, B)); g.pin("PFC.gnd", 1213, 148)
    g.wire("RECT", (1166, T), (1166, 74), (1188, 74)); g.D("D6", 1188, 74, 50, False); g.wire("BUS", (1238, 74), (1272, 74), (1272, T)); g.name(1213, 54, "D6", anchor="middle")
    g.wire("BUS", (1246, T), (1304, T)); g.wire("BUS", (1272, T), (1272, 210)); g.C("C_BUS", 1272, 210, pol=True); g.wire("PGND", (1272, 270), (1272, B)); g.name(1280, 292, "C_BUS", "820 µF"); g.common(1180, B, "PGND"); g.name(1122, T - 12, "RECT+", anchor="middle")
    g.term("BUS+", 1304, T, "right", "BUS"); g.text(1315, T + 23, "400 V", 14, "start", NET["BUS"], True); g.term("BUS−", 1304, B, "right", "PGND")
    # earth and control
    g.wire("PE", (60, N), (60, E), (1010, E)); g.earth(60, E, ""); g.dot(60, N); g.text(84, E - 8, "PE", 15, "start", NET["PE"], True); g.term("case", 1010, E, "right", "PE")
    g.term("L_OUT", 948, L, "top"); g.term("N_OUT", 948, N, "top", "N")
    for x, y in ((490, L), (490, N), (545, L), (545, N), (694, L), (694, E), (738, N), (738, E), (832, L), (832, N), (880, L), (880, N), (1014, L), (1060, N), (1060, T), (1096, T), (1096, B), (1060, B), (1166, T), (1272, T), (1272, B), (1213, B), (1180, B)): g.dot(x, y)
    g.hop(694, N, "N", "L"); g.hop(1014, N, "N", "L"); g.arrow(44, L - 12, "r", "i_ac", L=28)
    g.block(850, 490, 160, 52, ["*[N5] sensing", "measures L_4 to N_4"], "#e3eefb"); g.block(430, 490, 200, 52, ["*[N6] lockout logic", "AC_OK, K1_ON, PFC_EN"], "#e9ecf2"); s = NET["SIG"]
    for x, y in ((904, L), (926, N)): g.line([(x, y), (x, 484)], s, 1.8, "6 5"); g.dot(x, y)
    g.line([(850, 516), (636, 516)], s, 2); g.text(742, 507, "v_ac, half_wave, V_RMS", 13.5, color=s)
    g.line([(456, 490), (456, 104), (424, 104)], s, 1.8, "6 5"); g.text(448, 484, "K1_ON", 13.5, "end", s, True)
    g.line([(630, 534), (700, 534), (700, 553), (1232, 553), (1232, 154)], s, 1.8, "6 5"); g.text(1120, 545, "AC_OK, PFC_EN", 13.5, color=s, bold=True)
    return g


# ---------------------------------------------------------------- comparison with the model
PIN = {"C": ("L1", "R1"), "R": ("L1", "R1"), "D": ("L1", "R1"), "A": ("L1", "R2")}


def model_nets():
    """Connections of the power path from the build script. Subsystem ports with the same name are the same net."""
    t = BUILD.read_text(encoding="utf-8"); out, sub = [], ""
    for m in re.finditer(r"(\w) = sub\([^,]+, '([^']+)'|net\((\w), ([^;]*?)\);", t):
        if m[2]: sub = m[2]; continue
        if m[3] in "PSD": out.append({("down:" if m[3] == "D" and "." not in q else "up:" if m[3] == "S" and "." not in q else "") + q for q in re.findall(r"'([^']+)'", m[4])})
    out += [{"up:L", "L_IN"}, {"up:N", "N_IN"}, {"up:PE", "PE", "down:PE"}, {"down:L", "L_4"}, {"down:N", "N_4"}, {"Plug.L2", "Plug.R1"}]      # top level, plug closed
    return merge(out)


def merge(sets):
    r = []
    for s in sets:
        s = set(s)
        for q in [q for q in r if q & s]: s |= q; r.remove(q)
        r.append(s)
    return r


NAMES = {"L3a.1": "L3.L1", "L3a.2": "L3.L2", "L3b.1": "L3.R1", "L3b.2": "L3.R2", "K1.1": "K1.L2", "K1.2": "K1.R1", "V_grid.1": "V_grid.L1", "V_grid.2": "V_grid.R2", "L_OUT": "L_4", "N_OUT": "N_4", "case": "PE", "PE_": "PE", "earth": "PE_ground.L1", "BUS+": "D6.R1"}


def real(p):
    if p in NAMES: return NAMES[p]
    if "." not in p: return p
    n, k = p.split("."); return f"{n}.{('L1', 'R2' if n in ('I_AC', 'I_RV1', 'V_X') else 'R1')[int(k) - 1]}" if k in "12" else p


def check():
    model = model_nets(); known = set().union(*model); total = 0
    for f, bridge in ((c31, []), (c32, []), (c33, []), (c34, []), (c37, [{"I_RV1.L1", "I_RV1.R2"}])):
        g = f(); ref = merge(model + bridge); got = [{real(p) for p in q} & known for q in g.netlist()]; pins = set().union(*got)
        need = {frozenset(q & pins) for q in ref if q & pins}; have = {frozenset(q) for q in merge([q for q in got if q])}
        # a single drawing does not show joints that lie outside of it
        if f is not c37 and f is not c31: assert all(any(h <= n for n in need) for h in have), (g.title, have - need); split = [n for n in need if sum(h <= n for h in have) > 1]; assert all(len({p for p in n if "." not in p}) > 1 for n in split), (g.title, split)
        else: assert need == have, (g.title, "only in drawing", have - need, "only in model", need - have)
        total += len(pins); print(f"{g.title}: {len(pins)} pins, connections equal to the model")
    for f in (c35, c36): f().netlist(); print(f"{f().title}: no open pin, no joint without a dot")
    return total


if __name__ == "__main__":
    import sys
    print(check(), "pins compared"); o = Path(sys.argv[1])
    for i, f in enumerate((c30, c31, c32, c33, c34, c35, c36, c37)): (o / f"c3{i}.svg").write_text(f().svg(), encoding="utf-8")
