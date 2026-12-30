"""The seven circuits of section 3 of topic 2, drawn with IEEE symbols. check() compares them with the model."""
import re
from pathlib import Path
from ieee_symbols import Sch, NET, INK
from circuits_T01 import ends, merge

HERE = Path(__file__).resolve().parent
BUILD = HERE.parents[1] / "02_Simulations_and_Calculations/Build_Scripts/build_T02_AC_DC_Front_End.m"
S = "SIG"


def c30():
    g = Sch(900, 238, "Key to the symbols"); g.zone(4, 4, 892, 230, ""); X = [56 + 98 * k for k in range(9)]
    top = [("diode", lambda x: g.D("i", x - 30, 62, 60, False)), ("thyristor", lambda x: g.scr("q", x + 8, 94)), ("N-MOSFET", lambda x: g.fet("m", x + 4, 98)), ("transformer", lambda x: (g.tapped("t", x - 20, 30, 64, 40),)), ("link, closed", lambda x: g.link("a", x - 30, 62)), ("link, open", lambda x: g.link("b", x - 30, 62, closed=False)),
           ("resistor", lambda x: g.R("r", x - 32, 62, 64)), ("capacitor", lambda x: g.C("c", x, 30)), ("polarised", lambda x: g.C("d", x, 30, pol=True))]
    low = [("ammeter", lambda x: g.meter("k", x, 170, "A")), ("voltmeter", lambda x: g.meter("l", x, 170, "V", True)), ("earth, case", lambda x: g.earth(x, 158, "")), ("common 0 V", lambda x: g.common(x, 158, "")), ("driver", lambda x: (g.poly((x - 40, 170), (x + 42, 170)), g.amp(x - 26, 170, 50, 48))),
           ("comparator", lambda x: (g.poly((x - 42, 170), (x + 42, 170)), g.amp(x - 30, 170, 58, 52), g.hyst(x - 13, 170))), ("AND gate", lambda x: (g.poly((x - 40, 160), (x - 24, 160)), g.poly((x - 40, 180), (x - 24, 180)), g.poly((x + 24, 170), (x + 40, 170)), g.and_(x - 24, 170, 48, 48))),
           ("inverted", lambda x: (g.poly((x - 40, 170), (x + 42, 170)), g.amp(x - 26, 170, 46, 44), g.bubble(x + 25, 170))), ("joint, crossing", lambda x: (g.poly((x - 40, 170), (x - 6, 170)), g.poly((x - 24, 148), (x - 24, 192)), g.dot(x - 24, 170), g.poly((x + 8, 170), (x + 17, 170)), g.poly((x + 24, 148), (x + 24, 192)), g.path(f"M{x+17} 170 a7 7 0 0 1 14 0 h9")))]
    for row, y in ((top, 118), (low, 226)):
        for x, (t, f) in zip(X, row): f(x); g.text(x, y, t, 14)
    return g


def c31():
    g = Sch(900, 440, "3.1 Half-wave and full-wave rectifier [N1]"); g.zone(96, 8, 700, 424, "[N1]  Half wave with D11, or full wave with T11, D12, D13"); ends(g, "[N4]", "[N3]", 0, 892); L, N = 100, 390
    g.wire("L", (96, L), (190, L)); g.dot(140, L); g.link("J1", 190, L, closed=False); g.wire("L", (250, L), (430, L)); g.D("D11", 430, L, 60, False); g.wire("RECT", (490, L), (806, L)); g.name(220, L - 24, "J1", anchor="middle"); g.name(460, L - 20, "D11", anchor="middle"); g.text(330, L - 12, "mode 1: half wave", 14, color="#46525f")
    g.wire("L", (140, L), (140, 180), (190, 180)); g.link("J3", 190, 180, closed=False); g.wire("L", (250, 180), (310, 180)); g.name(220, 156, "J3", anchor="middle"); g.tapped("T11", 310, 180); g.wire("N", (310, 320), (310, N)); g.dot(310, N); g.name(334, 346, "T11", "1 : 1 + 1"); g.text(334, 166, "mode 2: full wave", 14, color="#46525f")
    g.wire("", (356, 180), (440, 180)); g.D("D12", 440, 180, 60, False); g.wire("RECT", (500, 180), (600, 180)); g.wire("", (356, 320), (440, 320)); g.D("D13", 440, 320, 60, False); g.wire("RECT", (500, 320), (600, 320), (600, L)); g.dot(600, 180); g.dot(600, L)
    g.name(470, 214, "D12", anchor="middle"); g.name(470, 354, "D13", anchor="middle"); g.dot(356, 250); g.wire("PGND", (356, 250), (690, 250), (690, N)); g.dot(690, N); g.hop(600, 250, "PGND", "RECT"); g.text(420, 241, "centre tap", 14, color="#46525f")
    g.wire("N", (96, N), (530, N)); g.link("J2", 530, N, closed=False); g.wire("PGND", (590, N), (806, N)); g.name(560, N - 24, "J2", anchor="middle")
    g.term("L_A", 96, L); g.term("N_A", 96, N, net="N"); g.term("RECT_A", 806, L, "right", "RECT"); g.term("PGND", 806, N, "right", "PGND"); g.arrow(640, L - 12, "r", "i"); return g


def bridge(g, up, x1, x2, T, L, N, B):
    """Wires of a bridge: legs x1 (line) and x2 (neutral). up = height of the upper parts."""
    g.wire("L", (220, L), (x1, L)); g.wire("L", (x1, L), (x1, B - up)); g.wire("N", (220, N), (x2, N)); g.wire("N", (x2, L), (x2, B - up)); g.dot(x1, L); g.dot(x2, N); g.hop(x1, N, "N", "L")
    g.wire("L", (96, L), (160, L)); g.wire("N", (96, N), (160, N)); g.wire("RECT", (x1, T), (806, T)); g.dot(x2, T); g.wire("PGND", (x1, B), (806, B)); g.dot(x2, B)
    g.term("L_A", 96, L); g.term("N_A", 96, N, net="N"); g.term("RECT_A", 806, T, "right", "RECT"); g.term("PGND", 806, B, "right", "PGND")


def c32():
    g = Sch(900, 440, "3.2 Diode bridge [N2]"); g.zone(96, 8, 700, 424, "[N2]  Diode bridge, the rectifier of this supply"); ends(g, "[N4]", "[N3]", 0, 892); T, L, N, B, a, b = 70, 190, 280, 390, 350, 540
    bridge(g, 60, a, b, T, L, N, B); g.link("J4", 160, L); g.link("J5", 160, N); g.name(190, L - 14, "J4", anchor="middle"); g.name(190, N - 14, "J5", anchor="middle")
    g.D("D1", a, L, 60); g.meter("I_D1", a, 100, "A", True); g.D("D2", b, L, 60); g.wire("RECT", (b, 130), (b, T)); g.D("D3", a, B, 60); g.D("D4", b, B, 60)
    g.name(a + 26, 158, "D1", ["0.66 V + 16.7 mΩ"]); g.name(a + 28, 105, "I_D1"); g.name(b + 22, 158, "D2"); g.name(a + 22, 354, "D3"); g.name(b + 22, 354, "D4"); g.arrow(a - 22, 180, "u", "i_D1"); g.arrow(640, T - 12, "r", "i_rect"); g.arrow(680, B - 12, "l", "i_rect"); g.arrow(b - 20, 376, "u", "i_D4")
    g.text(660, 210, "L positive:  D1 and D4", 14.5); g.text(660, 232, "N positive:  D2 and D3", 14.5); return g


def c33():
    g = Sch(900, 370, "3.3 Capacitor filter [N3]"); g.zone(96, 8, 700, 354, "[N3]  Film capacitor and filter capacitor"); ends(g, "rectifier", "topic 3", 0, 892); T, B, E = 80, 240, 336
    g.wire("RECT", (96, T), (160, T)); g.meter("I_RECT", 190, T, "A"); g.wire("RECT", (220, T), (806, T)); g.wire("PGND", (96, B), (806, B)); g.name(190, T + 36, "I_RECT", anchor="middle")
    g.wire("RECT", (310, T), (310, 130)); g.C("C_IN", 310, 130); g.wire("PGND", (310, 190), (310, B)); g.name(334, 154, "C_IN", ["0.47 µF, film", "always connected"])
    g.link("J10", 510, T, 50, True, closed=False); g.C("C_F", 510, 130, pol=True); g.wire("PGND", (510, 190), (510, B)); g.name(526, 111, "J10"); g.name(534, 154, "C_F", ["820 µF, only", "for test C"])
    g.wire("RECT", (690, T), (690, 130)); g.meter("V_RECT", 690, 160, "V", True); g.wire("PGND", (690, 190), (690, B)); g.name(716, 165, "V_RECT")
    g.wire("PGND", (190, B), (190, 256)); g.C("C_HS", 190, 256); g.wire("PE", (190, 316), (190, E), (96, E)); g.name(214, 280, "C_HS", ["stray capacitance to the heatsink"]);
    for x in (310, 510, 690): g.dot(x, T); g.dot(x, B)
    g.dot(190, B); g.term("RECT_A", 96, T, net="RECT"); g.term("PGND_A", 96, B, net="PGND"); g.term("PE", 96, E, net="PE"); g.term("RECT", 806, T, "right", "RECT"); g.term("PGND", 806, B, "right", "PGND"); g.text(817, T + 23, "= RECT+", 13, "start", "#46525f"); g.arrow(108, T - 14, "r", "i_rect"); return g


def c34():
    g = Sch(900, 520, "3.4 Power factor and harmonics meter [N4]"); g.zone(96, 8, 700, 504, "[N4]  Meter for power factor and harmonics"); ends(g, "topic 1", "rectifier", 0, 892); L, N = 90, 190
    g.wire("L", (96, L), (170, L)); g.meter("I_IN", 200, L, "A"); g.wire("L", (230, L), (806, L)); g.wire("N", (96, N), (806, N)); g.wire("L", (340, L), (340, 110)); g.meter("V_IN", 340, 140, "V", True); g.wire("N", (340, 170), (340, N)); g.dot(340, L); g.dot(340, N); g.name(200, L - 24, "I_IN", anchor="middle"); g.name(366, 145, "V_IN")
    g.term("L", 96, L); g.term("N", 96, N, net="N"); g.term("L_A", 806, L, "right"); g.term("N_A", 806, N, "right", "N"); g.arrow(110, L - 14, "r", "i_in")
    c = NET[S]; g.line([(200, 107), (200, 229)], c, 1.8, "6 5"); g.hop(200, N, "N", "SIG")
    g.block(130, 230, 140, 50, ["*sample i", "200 per cycle"], "#e3eefb"); g.line([(340, 190), (340, 229)], c, 1.8, "6 5"); g.block(290, 230, 140, 50, ["*sample v", "200 per cycle"], "#e3eefb")
    W = 128; X = [116, 256, 396, 536]
    for x, t in zip(X, (["*P", "mean of v · i"], ["*V", "RMS value"], ["*I", "RMS value"], ["*I1", "50 Hz part"])): g.block(x, 330, W, 50, t, "#e3eefb")
    g.line([(180, 280), (180, 329)], c); g.line([(200, 280), (200, 305), (440, 305), (440, 329)], c); g.line([(440, 305), (600, 305), (600, 329)], c); g.dot(440, 305, c); g.line([(320, 280), (320, 329)], c); g.line([(300, 280), (300, 293), (226, 293), (226, 329)], c)
    g.block(216, 430, 170, 54, ["*PF", "P / (V · I)"], "#e5f4e8"); g.block(446, 430, 200, 54, ["*THD", "100 · √(I² − I1²) / I1"], "#e5f4e8")
    g.line([(180, 380), (180, 405), (240, 405), (240, 429)], c); g.line([(301, 380), (301, 429)], c); g.line([(430, 380), (430, 405), (362, 405), (362, 429)], c); g.line([(490, 380), (490, 429)], c); g.line([(600, 380), (600, 429)], c)
    g.wire(S, (646, 457), (806, 457)); g.pin("thd", 646, 457); g.wire(S, (386, 470), (420, 470), (420, 498), (690, 498), (690, 410), (806, 410)); g.pin("pf", 386, 470); g.hop(690, 457, S, S); g.term("PF", 806, 410, "right", S); g.term("THD", 806, 457, "right", S); g.text(817, 480, "in %", 13, "start", "#46525f"); return g


def c35():
    g = Sch(900, 720, "3.5 Thyristor bridge with firing control [N5]"); g.zone(96, 8, 700, 704, "[N5]  Two thyristors, two diodes and the firing control"); ends(g, "[N4], topic 1", "[N3]", 0, 892); T, L, N, B, a, b = 70, 170, 250, 350, 350, 540
    bridge(g, 60, a, b, T, L, N, B); g.link("J6", 160, L, closed=False); g.link("J7", 160, N, closed=False); g.name(190, L - 24, "J6", anchor="middle"); g.name(190, N - 24, "J7", anchor="middle")
    for n, x, t in (("Q11", a, "G11"), ("Q12", b, "G12")): g.scr(n, x, L, 60); g.wire("RECT", (x, 110), (x, T)); g.wire(S, (x - 32, 120), (x - 58, 120)); g.term(t + "@1", x - 58, 120, net=S); g.name(x + 20, 144, n)
    g.D("D14", a, B, 60); g.D("D15", b, B, 60); g.name(a + 22, 314, "D14"); g.name(b + 22, 314, "D15"); g.arrow(640, T - 12, "r", "i_rect"); g.arrow(680, B - 12, "l", "i_rect"); g.text(664, 190, "1.0 V + 15 mΩ each", 14, color="#46525f")
    # control
    y = 430
    g.wire(S, (96, y), (116, y)); g.block(116, y - 26, 84, 52, ["*band-pass", "50 Hz"], "#e5f4e8"); g.wire(S, (200, y), (222, y)); g.amp(222, y, 54, 50); g.text(240, y + 5, "> 0", 13, bold=True); g.wire(S, (276, y), (310, y)); g.dot(292, y); g.block(310, y - 26, 96, 52, ["*half timer", "0 to 10 ms"], "#e9ecf2"); g.wire(S, (406, y), (450, y)); g.dot(428, y)
    g.block(450, y - 26, 92, 52, ["*≥", "firing time"], "#e9ecf2"); g.block(450, y + 44, 92, 44, ["< 9.95 ms"], "#e9ecf2"); g.wire(S, (428, y), (428, y + 66), (450, y + 66)); g.block(116, 524, 160, 52, ["*firing angle α", "table against time"], "#e5f4e8"); g.block(310, 524, 96, 52, ["α / 360°", "/ 50 Hz"], "#e5f4e8"); g.wire(S, (276, 550), (310, 550)); g.wire(S, (406, 550), (418, 550), (418, 384), (496, 384), (496, y - 26)); g.hop(418, y, S, S)
    g.and_(610, 470, 60, 88); g.and_(610, 610, 60, 88)
    g.wire(S, (542, y), (572, y), (572, 440), (610, 440)); g.dot(572, 440); g.wire(S, (572, 440), (572, 580), (610, 580))
    g.wire(S, (542, 496), (558, 496), (558, 460), (610, 460)); g.dot(558, 496); g.wire(S, (558, 496), (558, 600), (610, 600)); g.hop(572, 460, S, S)
    g.wire(S, (292, y), (292, 640), (330, 640)); g.hop(292, 550, S, S); g.amp(330, 640, 34, 32); g.bubble(369, 640); g.wire(S, (374, 640), (540, 640), (540, 620), (610, 620)); g.dot(292, 600); g.wire(S, (292, 600), (550, 600), (550, 480), (610, 480)); g.hop(550, 496, S, S); g.hop(558, 480, S, S); g.hop(572, 480, S, S)
    g.wire(S, (96, 682), (590, 682), (590, 640), (610, 640)); g.dot(590, 640); g.wire(S, (590, 640), (590, 500), (610, 500)); g.hop(590, 580, S, S); g.hop(590, 600, S, S); g.hop(590, 620, S, S)
    for q, yy in (("11", 470), ("12", 610)): g.wire(S, (670, yy), (700, yy)); g.amp(700, yy, 44, 44); g.text(720, yy + 40, f"driver {q}", 13.5); g.wire(S, (744, yy), (806, yy)); g.term(f"G{q}@2", 806, yy, "right", S); g.pin(f"a{q}.o", 670, yy); g.pin(f"d{q}.i", 700, yy); g.pin(f"DRV{q}", 744, yy)
    g.term("v_ac", 96, y, net=S); g.term("AC_OK", 96, 682, net=S); g.text(640, 412, "L positive", 13.5, color="#46525f"); g.text(640, 676, "N positive", 13.5, color="#46525f")
    for n, x, yy in (("bp.i", 116, y), ("bp.o", 200, y), ("cp.i", 222, y), ("cp.o", 276, y), ("ht.i", 310, y), ("ht.o", 406, y), ("ge.i", 450, y), ("ge.r", 496, y - 26), ("ge.o", 542, y), ("pe.i", 450, y + 66), ("pe.o", 542, y + 66), ("al.o", 276, 550), ("ts.i", 310, 550), ("ts.o", 406, 550), ("inv.i", 330, 640), ("inv.o", 374, 640)) + tuple((f"and{k}.{i}", 610, c + 20 * i) for k, c in ((1, 440), (2, 580)) for i in range(4)): g.pin(n, x, yy)
    return g


def c36():
    g = Sch(900, 670, "3.6 Active bridge with gate control [N6]"); g.zone(96, 8, 700, 654, "[N6]  Four MOSFETs in place of the four diodes"); ends(g, "[N4], topic 1", "[N3]", 0, 892); T, L, N, B, a, b = 70, 190, 280, 420, 370, 570
    bridge(g, 80, a, b, T, L, N, B); g.link("J8", 160, L, closed=False); g.link("J9", 160, N, closed=False); g.name(190, L - 24, "J8", anchor="middle"); g.name(190, N - 24, "J9", anchor="middle")
    for n, x, y, t in (("Q21", a, L, "G21@1"), ("Q22", b, L, "G22@1"), ("Q23", a, B, "G22@2"), ("Q24", b, B, "G21@2")): g.fet(n, x, y, 80); g.wire(S, (x - 40, y - 27), (x - 54, y - 27)); g.term(t, x - 54, y - 27, net=S); g.name(x + 34, y - 36, n)
    for x in (a, b): g.wire("RECT", (x, L - 80), (x, T))
    g.arrow(660, T - 12, "r", "i_rect"); g.arrow(700, B - 12, "l", "i_rect"); g.text(706, 210, "32 mΩ each, hot", 14, color="#46525f")
    y1, y2 = 500, 600
    g.wire(S, (96, y1), (190, y1)); g.dot(140, y1); g.amp(190, y1, 62, 54); g.hyst(208, y1); g.text(222, y1 - 38, "on +20 V, off +15 V", 13.5); g.wire(S, (252, y1), (330, y1), (330, y1 - 12), (410, y1 - 12))
    g.wire(S, (140, y1), (140, y2), (190, y2)); g.bubble(185, y2); g.amp(190, y2, 62, 54); g.hyst(208, y2); g.text(222, y2 - 38, "on −20 V, off −15 V", 13.5); g.wire(S, (252, y2), (330, y2), (330, y2 - 12), (410, y2 - 12))
    g.wire(S, (96, 640), (370, 640), (370, y2 + 12), (410, y2 + 12)); g.dot(370, y2 + 12); g.wire(S, (370, y2 + 12), (370, y1 + 12), (410, y1 + 12)); g.hop(370, y2 - 12, S, S)
    for k, (q, y) in enumerate((("21", y1), ("22", y2))): g.and_(410, y, 60, 56); g.wire(S, (470, y), (540, y)); g.amp(540, y, 50, 48); g.text(564, y + 44, f"driver {q}", 13.5); g.wire(S, (590, y), (806, y)); g.term(f"G{q}@3", 806, y, "right", S); g.text(700, y - 9, ("to Q21 and Q24", "to Q22 and Q23")[k], 13.5, color="#46525f"); g.pin(f"and{q}.1", 410, y - 12); g.pin(f"and{q}.2", 410, y + 12); g.pin(f"and{q}.o", 470, y); g.pin(f"d{q}.i", 540, y); g.pin(f"DRV{q}", 590, y); g.pin(f"cmp{q}.o", 252, y); g.pin(f"cmp{q}.i", 190, y)
    g.term("v_ac", 96, y1, net=S); g.term("AC_OK", 96, 640, net=S); return g


def c37():
    g = Sch(1400, 780, "3.7 Topic 2 complete, between topic 1 and topic 3"); L, N, T, B = 170, 290, 100, 420; c = NET[S]
    for x, w, t in ((168, 178, "[N4]"), (404, 246, "[N2]"), (720, 244, "[N3]")): g.zone(x, 52, w, 400, t)
    g.text(1240, 76, "topics 3 and 4", 15, color="#b3261e", bold=True); g.zone(976, 52, 416, 400, "", "#fdf1ef", "#e6bdb7", "#b3261e")
    g.block(8, 110, 116, 330, ["*TOPIC 1", "AC Mains", "Input"], "#fdf6ee"); g.pin("T1.L", 124, L); g.pin("T1.N", 124, N)
    g.wire("L", (124, L), (190, L)); g.meter("I_IN", 220, L, "A"); g.wire("L", (250, L), (430, L)); g.wire("N", (124, N), (430, N)); g.wire("L", (300, L), (300, 200)); g.meter("V_IN", 300, 230, "V", True); g.wire("N", (300, 260), (300, N)); g.name(220, L + 36, "I_IN", anchor="middle"); g.name(272, 235, "V_IN", anchor="end")
    g.text(146, L - 10, "L", 15, color=NET["L"], bold=True); g.text(146, N - 10, "N", 15, color=NET["N"], bold=True)
    g.wire("L", (360, L), (360, 658), (430, 658)); g.wire("N", (385, N), (385, 692), (430, 692)); g.dot(360, L); g.dot(385, N); g.hop(360, N, "N", "L")
    for k, y in enumerate((478, 568)): g.wire("L", (360, y), (430, y)); g.wire("N", (385, y + 34), (430, y + 34)); g.dot(360, y); g.dot(385, y + 34); g.hop(385, y, "L", "N")
    g.hop(385, 658, "L", "N")
    for y, n, a, b in ((478, "N1", "*[N1]  half wave or centre tap", "D11, or T11 with D12 and D13"), (568, "N5", "*[N5]  thyristor bridge", "Q11, Q12, D14, D15, firing control"), (658, "N6", "*[N6]  active bridge", "Q21 to Q24, gate control")):
        g.block(430, y - 18, 220, 70, [a, b], "#fff3e0"); g.pin(n + ".L", 430, y); g.pin(n + ".N", 430, y + 34); g.pin(n + ".R", 650, y); g.pin(n + ".P", 650, y + 34); g.wire("RECT", (650, y), (675, y)); g.wire("PGND", (650, y + 34), (700, y + 34))
        if y < 658: g.dot(675, y); g.dot(700, y + 34); g.hop(675, y + 34, "PGND", "RECT")
    g.text(540, 748, "open links J1, J2, J3, J6 to J9: only one rectifier is connected at a time", 14, color="#46525f")
    # bridge
    a, b = 530, 600; g.link("J4", 430, L); g.link("J5", 430, N); g.wire("L", (490, L), (a, L), (a, B - 60)); g.wire("N", (490, N), (b, N)); g.wire("N", (b, L), (b, B - 60)); g.dot(a, L); g.dot(b, N); g.hop(a, N, "N", "L"); g.name(460, L - 14, "J4", anchor="middle"); g.name(460, N - 14, "J5", anchor="middle")
    g.D("D1", a, L, 70); g.D("D2", b, L, 70); g.D("D3", a, B, 60); g.D("D4", b, B, 60); g.dot(b, T); g.dot(b, B)
    for n, x, y, an in (("D1", a - 18, 142, "end"), ("D3", a - 18, 396, "end"), ("D2", b + 18, 142, "start"), ("D4", b + 18, 396, "start")): g.name(x, y, n, anchor=an)
    g.wire("RECT", (a, T), (742, T)); g.wire("PGND", (a, B), (1340, B)); g.wire("RECT", (675, T), (675, 658)); g.wire("PGND", (700, B), (700, 692)); g.dot(675, T); g.dot(700, B); g.hop(675, B, "PGND", "RECT")
    # filter
    g.meter("I_RECT", 772, T, "A"); g.wire("RECT", (802, T), (1080, T)); g.name(772, T + 36, "I_RECT", anchor="middle"); g.wire("RECT", (840, T), (840, 230)); g.C("C_IN", 840, 230); g.wire("PGND", (840, 290), (840, B)); g.name(826, 320, "C_IN", "0.47 µF", "end"); g.link("J10", 910, T, 60, True, closed=False); g.wire("RECT", (910, 160), (910, 230)); g.C("C_F", 910, 230, pol=True); g.wire("PGND", (910, 290), (910, B)); g.name(924, 320, "C_F"); g.name(926, 136, "J10")
    # downstream
    g.block(1080, 70, 80, 60, ["*PFC", "boost"], "#ffe3dd"); g.pin("PFC.in", 1080, T); g.pin("PFC.out", 1160, T); g.wire("PGND", (1120, 130), (1120, B)); g.pin("PFC.gnd", 1120, 130); g.wire("RECT", (1040, T), (1040, 190), (1140, 190)); g.D("D6", 1140, 190, 50, False); g.wire("BUS", (1190, 190), (1210, 190), (1210, T)); g.hop(1120, 190, "RECT", "PGND"); g.name(1165, 222, "D6", anchor="middle")
    g.wire("BUS", (1160, T), (1340, T)); g.wire("BUS", (1280, T), (1280, 230)); g.C("C_BUS", 1280, 230, pol=True); g.wire("PGND", (1280, 290), (1280, B)); g.name(1262, 320, "C_BUS", "820 µF", "end"); g.common(1210, B, "PGND", label="right"); g.name(1000, T - 14, "RECT+", anchor="middle")
    g.term("BUS+", 1340, T, "none", "BUS"); g.text(1340, T - 14, "400 V", 15, color=NET["BUS"], bold=True); g.term("BUS−", 1340, B, "none", "PGND")
    # earth
    g.wire("PGND", (940, B), (940, 520)); g.C("C_HS", 940, 520); g.wire("PE", (940, 580), (940, 730), (66, 730), (66, 440)); g.pin("T1.PE", 66, 440); g.dot(940, B); g.name(962, 546, "C_HS", ["heatsink"]); g.earth(200, 730, ""); g.text(84, 720, "PE", 15, "start", NET["PE"], True)
    for x, y in ((300, L), (300, N), (840, T), (840, B), (910, T), (910, B), (1040, T), (1210, T), (1280, T), (1280, B), (1120, B), (1210, B)): g.dot(x, y)
    g.line([(66, 110), (66, 28), (1120, 28), (1120, 69)], c, 1.8, "6 5"); g.text(500, 20, "V_RMS and PFC_EN pass by topic 2", 14, color=c, bold=True)
    return g


# ---------------------------------------------------------------- comparison with the model
def model_nets():
    """Connections of topic 2 and of the block behind it, from the build script. Pins of the block behind get the prefix D:"""
    t = BUILD.read_text(encoding="utf-8"); out = []; sub = ""
    for m in re.finditer(r"(\w) = sub\([^,]+, '([^']+)'|net\((\w), ([^;]*?)\);", t):
        if m[2]: sub = m[2]; continue
        if m[3] in "PD": out.append({("D:" if m[3] == "D" else sub[:3] if q.startswith("PS2S") else "") + q for q in re.findall(r"'([^']+)'", m[4])})
    x = [{"L_A", "T:L_A"}, {"RECT", "D:RECT"}, {"PGND", "D:PGND"}]                 # lines between the subsystems, drawn with add_line; both blocks use the same port names
    return merge(out + x)


NAMES = {"I_D1.1": "I_D1.R2", "I_D1.2": "I_D1.L1", "T11p.1": "T11a.L1", "T11p.2": "T11a.L2", "T11a.1": "T11a.R1", "T11a.2": "T11a.R2", "T11b.1": "T11b.R1", "T11b.2": "T11b.R2", "T1.L": "L", "T1.N": "N", "T1.PE": "PE", "PFC.in": "D:PFC_in.R2", "PFC.gnd": "D:PFC_in.L1", "PFC.out": "D:PFC_out.L1", "D6.1": "D:D6.L1", "D6.2": "D:D6.R1", "C_BUS.1": "D:C_BUS.L1", "C_BUS.2": "D:C_BUS.R1", "BUS+": "D:D6.R1", "BUS−": "PGND",
         "DRV11": "S2PS_11.R1", "DRV12": "S2PS_12.R1", "DRV21": "S2PS_21.R1", "DRV22": "S2PS_22.R1", "earth": "PE", **{f"{n}.{a}": v for n in ("N1", "N5", "N6") for a, v in (("L", "L_A"), ("N", "N_A"), ("R", "RECT_A"), ("P", "PGND"))}}
METER = ("I_IN", "V_IN", "I_RECT", "V_RECT")


def real(p):
    if p in NAMES: return NAMES[p]
    n, _, k = p.partition(".")
    if not k: return p
    if k == "G": return n + ".L1"
    if n[:2] in ("Q2",): return n + {"D": ".R1", "S": ".R2"}[k]
    if n in ("Q11", "Q12"): return n + {"1": ".R1", "2": ".R2"}[k]
    if n[0] == "J": return n + {"1": ".L2", "2": ".R1"}[k]
    return n + "." + {"1": "L1", "2": "R2" if n in METER else "R1"}.get(k, k)


def check():
    model = model_nets(); known = set().union(*model); total = 0
    for f in (c31, c32, c33, c34, c35, c36, c37):
        g = f(); got = g.netlist(); lab = {}
        for q in got:                                                            # terminals with the same name are one net
            for p in q:
                if "@" in p: lab.setdefault(p.split("@")[0], set()).add(p)
        got = merge(got + list(lab.values())); pins = {real(p) for q in got for p in q} & known; have = {frozenset({real(p) for p in q} & known) for q in got} - {frozenset()}
        have = {frozenset(q) for q in merge(have)}; ref = model
        if f is c37: ref = merge(model + [{"I_D1.L1", "I_D1.R2"}])
        need = {frozenset(q & pins) for q in ref if q & pins}
        assert need == have, (g.title, "only in drawing", have - need, "only in model", need - have)
        total += len(pins); print(f"{g.title}: {len(pins)} pins, connections equal to the model")
    return total


if __name__ == "__main__":
    import sys
    o = Path(sys.argv[1])
    for i, f in enumerate((c30, c31, c32, c33, c34, c35, c36, c37)): (o / f"c3{i}.svg").write_text(f().svg(), encoding="utf-8")
    print(check(), "pins compared")
