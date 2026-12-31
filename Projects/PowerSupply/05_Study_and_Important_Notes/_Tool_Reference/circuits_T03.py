"""The circuits of section 3 of topic 3, drawn with IEEE symbols. check() compares every electrical connection with the model.

The connections of the model come from T03/equations_net.json (inside the modules) and T03/links.json (between the modules), both written by export_equations.m.
"""
import json
from pathlib import Path
from ieee_symbols import Sch, NET, INK
from circuits_T01 import ends, merge

HERE = Path(__file__).resolve().parent
P = json.loads((HERE / "T03/model_values.json").read_text(encoding="utf-8"))["Pfc"]; uH = lambda k: f"{P[k]*1e6:.0f} µH"
S = "SIG"; C = NET[S]; CTL, CAL, SEN = "#e9ecf2", "#e5f4e8", "#e3eefb"


def go(g, *p, dash=None, head=True): g.line(list(p), C, 1.9, dash, head)
def sign(g, x, y, t): g.text(x, y, t, 16, color=INK, bold=True)


def c30():
    g = Sch(900, 238, "Key to the symbols"); g.zone(4, 4, 892, 230, ""); X = [56 + 98 * k for k in range(9)]
    top = [("N-MOSFET", lambda x: g.fet("m", x + 4, 98)), ("diode", lambda x: g.D("i", x - 30, 62, 60, False)), ("choke", lambda x: g.L_("b", x - 32, 66, 64)), ("resistor", lambda x: g.R("r", x - 32, 62, 64)), ("polarised", lambda x: g.C("d", x, 30, pol=True)), ("link, closed", lambda x: g.link("a", x - 30, 62)), ("link, open", lambda x: g.link("b2", x - 30, 62, closed=False)),
           ("voltage source", lambda x: g.dep("v", x, 28, 98)), ("current source", lambda x: g.dep("j", x, 28, 98, "I"))]
    low = [("ammeter", lambda x: g.meter("k", x, 170, "A")), ("voltmeter", lambda x: g.meter("l", x, 170, "V", True)), ("driver", lambda x: (g.poly((x - 40, 170), (x + 42, 170)), g.amp(x - 26, 170, 50, 48))), ("summing point", lambda x: (g.summing(x, 170), g.poly((x - 40, 170), (x - 16, 170)), g.poly((x + 16, 170), (x + 40, 170)))),
           ("AND gate", lambda x: (g.poly((x - 40, 160), (x - 24, 160)), g.poly((x - 40, 180), (x - 24, 180)), g.poly((x + 24, 170), (x + 40, 170)), g.and_(x - 24, 170, 48, 48))), ("OR gate", lambda x: (g.poly((x - 40, 160), (x - 20, 160)), g.poly((x - 40, 180), (x - 20, 180)), g.poly((x + 24, 170), (x + 40, 170)), g.or_(x - 24, 170, 48, 48))),
           ("inverted", lambda x: (g.poly((x - 40, 170), (x + 42, 170)), g.amp(x - 26, 170, 46, 44), g.bubble(x + 25, 170))), ("block", lambda x: g.block(x - 36, 148, 72, 44, ["*name"], CAL)), ("joint, crossing", lambda x: (g.poly((x - 40, 170), (x - 6, 170)), g.poly((x - 24, 148), (x - 24, 192)), g.dot(x - 24, 170), g.poly((x + 8, 170), (x + 17, 170)), g.poly((x + 24, 148), (x + 24, 192)), g.path(f"M{x+17} 170 a7 7 0 0 1 14 0 h9")))]
    for row, y in ((top, 122), (low, 226)):
        for x, (t, f) in zip(X, row): f(x); g.text(x, y, t, 14)
    return g


def c31():
    g = Sch(900, 512, "3.1 Boost stage, switched [N1], mode 1"); g.zone(96, 8, 700, 496, "[N1]  Boost stage in continuous conduction, switched"); ends(g, "topic 2", "topic 4", 0, 892); T, B, U = 170, 370, 92
    g.wire("RECT", (96, T), (150, T)); g.dot(150, T); g.wire("RECT", (150, T), (150, U), (400, U)); g.D("D6", 400, U, 60, False); g.wire("BUS", (460, U), (766, U), (766, T)); g.dot(766, T); g.name(430, U - 20, "D6", anchor="middle"); g.text(480, U + 21, "fills the bus before the start", 13.5, "start", "#46525f")
    g.wire("RECT", (150, T), (166, T)); g.L_("L1", 166, T, 80); g.wire("", (246, T), (258, T)); g.R("R_L1", 258, T, 56); g.wire("", (314, T), (324, T)); g.meter("I_L1", 354, T, "A"); g.wire("", (384, T), (398, T)); g.link("J11", 398, T, 56); g.wire("", (454, T), (500, T)); g.dot(500, T)
    g.name(206, T + 24, "L1", [uH("L_0") + " empty", uH("L_pk") + " at 18 A"], "middle"); g.name(286, T - 20, "R_L1", anchor="middle"); g.name(354, T + 36, "I_L1", anchor="middle"); g.name(426, T - 14, "J11", anchor="middle"); g.arrow(176, T - 24, "r", "i_L")
    g.wire("", (500, T), (500, 190)); g.meter("I_Q1", 500, 220, "A", True); g.wire("", (500, 250), (500, 266)); g.fet("Q1", 500, 336); g.wire("PGND", (500, 336), (500, B)); g.dot(500, B); g.name(472, 225, "I_Q1", anchor="end"); g.name(534, 296, "Q1", ["70 mΩ", "hot"])
    g.wire(S, (460, 314), (440, 314)); g.term("G1@1", 440, 314, net=S)
    g.wire("", (500, T), (598, T)); g.dot(598, T); g.wire("", (598, T), (598, 236)); g.meter("V_SW", 598, 266, "V", True); g.wire("PGND", (598, 296), (598, B)); g.dot(598, B); g.name(624, 271, "V_SW"); g.text(550, T - 12, "SW", 15, bold=True)
    g.wire("", (598, T), (620, T)); g.D("D5", 620, T, 56, False); g.wire("", (676, T), (684, T)); g.meter("I_D5", 714, T, "A"); g.wire("BUS", (744, T), (806, T)); g.wire("PGND", (96, B), (806, B)); g.name(648, T + 32, "D5", "SiC", "middle"); g.name(714, T + 36, "I_D5", anchor="middle"); g.arrow(360, B - 12, "l", "i_L")
    go(g, (96, 414), (255, 414)); g.block(124, 422, 104, 24, ["stuck at 1, test"], CTL); go(g, (228, 434), (255, 434)); g.or_(250, 424, 54, 48); go(g, (304, 424), (344, 424), (344, 432), (380, 432)); go(g, (96, 478), (344, 478), (344, 456), (380, 456)); g.and_(380, 444, 54, 48); go(g, (434, 444), (480, 444)); g.amp(480, 444, 50, 48); g.text(504, 486, "driver, 12 V", 13.5); g.wire(S, (530, 444), (590, 444)); g.pin("DRV1", 530, 444)
    g.term("G1@2", 590, 444, "right", S); g.term("pwm", 96, 414, net=S); g.dots.add((96, 414)); g.term("GATE_EN", 96, 478, net=S)
    g.term("RECT", 96, T, net="RECT"); g.term("PGND@l", 96, B, net="PGND"); g.term("BUS", 806, T, "right", "BUS"); g.term("PGND", 806, B, "right", "PGND"); return g


def c31b():
    g = Sch(900, 470, "3.1 The same stage, averaged [N1], mode 5"); g.zone(96, 8, 700, 454, "[N1]  The same stage, averaged over one switching cycle"); ends(g, "topic 2", "topic 4", 0, 892); T, B = 110, 280
    g.wire("RECT", (96, T), (124, T)); g.L_("L1", 124, T, 80); g.wire("", (204, T), (214, T)); g.R("R_L1", 214, T, 56); g.wire("", (270, T), (280, T)); g.meter("I_L1", 310, T, "A"); g.wire("", (340, T), (352, T)); g.link("J12", 352, T, 56); g.wire("", (408, T), (418, T)); g.meter("I_X", 448, T, "A"); g.wire("", (478, T), (492, T)); g.D("D_AVG", 492, T, 56, False); g.wire("", (548, T), (600, T)); g.dep("V_AVG", 600, T, B); g.dot(600, B)
    for x, n in ((164, "L1"), (242, "R_L1"), (380, "J12"), (520, "D_AVG")): g.name(x, T - 20, n, anchor="middle")
    g.name(310, T + 36, "I_L1", anchor="middle"); g.name(448, T + 36, "I_X", anchor="middle"); g.name(570, 200, "V_AVG", anchor="end"); g.text(520, T + 34, "drop of Q1 and D5", 13.5, color="#46525f")
    g.dep("I_AVG", 690, T, B, "I"); g.dot(690, B); g.wire("BUS", (690, T), (806, T)); g.dot(766, T); g.wire("BUS", (766, T), (766, 165)); g.meter("V_BUS1", 766, 195, "V", True); g.wire("PGND", (766, 225), (766, B)); g.dot(766, B); g.wire("PGND", (96, B), (806, B)); g.name(662, 200, "", ""); g.name(690, B + 20, "I_AVG", anchor="middle"); g.name(766, B + 20, "V_BUS1", anchor="middle"); g.arrow(420, B - 12, "l", "i_L")
    go(g, (96, 366), (140, 366)); go(g, (96, 396), (140, 396)); g.block(140, 354, 120, 54, ["*d · GATE_EN", "= d_on"], CAL); go(g, (260, 381), (300, 381)); g.block(300, 354, 112, 54, ["*1 − d_on", "share of D5"], CAL); go(g, (412, 381), (446, 381), head=False); g.dot(446, 381, C); go(g, (446, 381), (446, 342), (480, 342)); go(g, (446, 381), (446, 420), (480, 420)); g.block(480, 318, 190, 48, ["*· bus voltage", "of the last solver step"], CAL); g.block(480, 396, 190, 48, ["*· choke current", "of the last solver step"], CAL)
    go(g, (670, 342), (706, 342)); go(g, (670, 420), (706, 420)); g.text(712, 347, "V_AVG", 15, "start", C, True); g.text(712, 425, "I_AVG", 15, "start", C, True)
    g.term("d", 96, 366, net=S); g.term("GATE_EN", 96, 396, net=S); g.term("RECT", 96, T, net="RECT"); g.term("PGND@l", 96, B, net="PGND"); g.term("BUS", 806, T, "right", "BUS"); g.term("PGND", 806, B, "right", "PGND"); return g


def c32():
    g = Sch(900, 640, "3.2 Sizing meter [N2]"); g.zone(96, 8, 700, 624, "[N2]  Currents, heat and temperatures of L1, Q1 and D5"); ends(g, "[N1]", "Scope, results", 0, 892)
    Y = [84, 176, 268, 360, 452]; W = 88
    for y, n, sq in zip(Y, ("i_L", "i_L@2", "i_Q", "i_D", "i_D@2"), (1, 0, 1, 1, 0)):
        g.term(n, 96, y, net=S)
        if sq: go(g, (96, y), (124, y)); g.block(124, y - 22, 64, 44, ["*square"], CAL); go(g, (188, y), (216, y))
        else: go(g, (96, y), (216, y))
        g.block(216, y - 22, W, 44, ["*mean", "since t_m"], SEN)
    for y, n in ((Y[0], "I_L"), (Y[2], "I_Q"), (Y[3], "I_D")):
        go(g, (304, y), (320, y), head=False); g.dot(320, y, C); go(g, (320, y), (320, y - 22), (344, y - 22)); go(g, (320, y), (320, y + 22), (344, y + 22)); g.block(344, y - 38, 60, 32, ["*√"], CAL); go(g, (404, y - 22), (436, y - 22)); g.text(442, y - 17, n + " (RMS)", 14.5, "start", C, True)
    g.block(344, Y[0] + 6, 84, 32, ["*· R_L1"], CAL); go(g, (428, Y[0] + 22), (806, Y[0] + 22)); g.term("P_Cu", 806, Y[0] + 22, "right", S)
    go(g, (304, Y[1]), (344, Y[1])); g.block(344, Y[1] - 18, 84, 36, ["*· k_sw"], CAL); g.block(344, Y[2] + 6, 84, 32, ["*· R_on"], CAL); g.block(344, Y[3] + 6, 84, 32, ["*· R_f"], CAL); go(g, (304, Y[4]), (344, Y[4])); g.block(344, Y[4] - 18, 84, 36, ["*· V_f"], CAL)
    yq, yd = 230, 420; g.summing(520, yq); go(g, (428, Y[1]), (520, Y[1]), (520, yq - 16)); go(g, (428, Y[2] + 22), (520, Y[2] + 22), (520, yq + 16)); go(g, (456, yq), (504, yq)); g.text(450, yq + 5, "P_cap", 14.5, "end", C, True); g.text(530, Y[1] - 8, "switching", 13.5, "start", "#46525f"); g.text(530, Y[2] + 36, "conduction", 13.5, "start", "#46525f")
    g.summing(520, yd); go(g, (428, Y[3] + 22), (520, Y[3] + 22), (520, yd - 16)); go(g, (428, Y[4]), (520, Y[4]), (520, yd + 16))
    for y, n, k in ((yq, "Q", "R_thQ"), (yd, "D", "R_thD")):
        go(g, (536, y), (560, y), head=False); g.dot(560, y, C); go(g, (560, y), (590, y)); g.block(590, y - 20, 84, 40, ["*· " + k], CAL); go(g, (674, y), (706, y)); g.summing(722, y); go(g, (738, y), (806, y)); go(g, (722, 325), (722, y + 16 if y < 325 else y - 16)); go(g, (560, y), (560, y - 34), (806, y - 34)); g.term("P_" + n, 806, y - 34, "right", S); g.term("T_" + n, 806, y, "right", S)
    g.block(590, 307, 100, 36, ["*T_hs = 80 °C"], CTL); go(g, (690, 325), (722, 325), head=False); g.dot(722, 325, C)
    g.term("i_L@3", 96, 570, net=S); go(g, (96, 570), (216, 570)); g.block(216, 542, 212, 56, ["*table: flux density", "of the core at this current"], CAL); go(g, (428, 570), (806, 570)); g.term("B_L1", 806, 570, "right", S); return g


def c33():
    g = Sch(900, 560, "3.3 Critical conduction [N3]"); g.zone(96, 8, 700, 544, "[N3]  Critical conduction: the current returns to zero in every cycle"); ends(g, "topic 2", "topic 4", 0, 892); T, B = 96, 270
    g.wire("RECT", (96, T), (124, T)); g.link("J3", 124, T, 60, closed=False); g.wire("RECT", (184, T), (210, T)); g.L_("L3", 210, T, 80); g.wire("", (290, T), (306, T)); g.meter("I_L3", 336, T, "A"); g.wire("", (366, T), (440, T)); g.dot(440, T); g.wire("", (440, T), (440, 150)); g.fet("Q3", 440, 220); g.wire("PGND", (440, 220), (440, B)); g.dot(440, B); g.wire("", (440, T), (540, T)); g.D("D3", 540, T, 60, False); g.wire("BUS", (600, T), (806, T)); g.wire("PGND", (96, B), (806, B))
    g.wire(S, (400, 198), (380, 198)); g.term("G3@1", 380, 198, net=S); g.name(154, T - 24, "J3", anchor="middle"); g.name(250, T + 24, "L3", ["150 µH"], "middle"); g.name(336, T + 36, "I_L3", anchor="middle"); g.name(474, 186, "Q3"); g.name(570, T - 20, "D3", anchor="middle"); g.arrow(216, T - 24, "r", "i_3")
    go(g, (96, 312), (600, 312), (600, 356), (630, 356)); go(g, (96, 370), (130, 370)); g.block(130, 344, 112, 52, ["*· 2 · L3", "= on-time"], CAL); go(g, (242, 370), (430, 370)); g.block(430, 354, 116, 56, ["*time left?", "timer < on-time"], CAL); go(g, (546, 380), (576, 380), head=False); g.dot(576, 380, C); go(g, (576, 380), (630, 380)); g.and_(630, 368, 54, 48); go(g, (684, 368), (706, 368)); g.amp(706, 368, 42, 42); g.wire(S, (748, 368), (806, 368)); g.pin("DRV3", 748, 368); g.term("G3@2", 806, 368, "right", S); g.text(726, 408, "driver", 13.5)
    g.block(296, 402, 104, 44, ["*timer"], CTL); go(g, (400, 418), (415, 418), (415, 396), (430, 396)); go(g, (96, 486), (430, 486)); g.block(430, 468, 130, 36, ["*i_3 < 0.05 A"], CAL); go(g, (560, 486), (630, 486)); go(g, (576, 380), (576, 462), (621, 462)); g.bubble(626, 462); g.and_(630, 474, 54, 48)
    go(g, (684, 474), (712, 474), (712, 530), (560, 530)); g.block(460, 516, 100, 28, ["one step later"], CTL); go(g, (460, 530), (348, 530), (348, 447)); g.hop(348, 486, S, S); g.text(364, 464, "restart", 13.5, "start", "#46525f")
    g.term("GATE_EN", 96, 312, net=S); g.term("g", 96, 370, net=S); g.term("i_3", 96, 486, net=S); g.term("RECT", 96, T, net="RECT"); g.term("PGND@l", 96, B, net="PGND"); g.term("BUS", 806, T, "right", "BUS"); g.term("PGND", 806, B, "right", "PGND"); return g


def c34():
    g = Sch(900, 640, "3.4 Two interleaved phases [N4]"); g.zone(96, 8, 700, 624, "[N4]  Two phases, half a switching cycle apart"); ends(g, "topic 2", "topic 4", 0, 892); T, U, B = 90, 210, 350
    g.wire("RECT", (96, T), (116, T)); g.link("J4", 116, T, 56, closed=False); g.wire("RECT", (172, T), (200, T)); g.dot(200, T); g.wire("RECT", (200, T), (200, U), (220, U)); g.wire("RECT", (200, T), (220, T)); g.name(144, T - 24, "J4", anchor="middle")
    for q, y, x, xd in (("A", T, 450, 510), ("B", U, 570, 620)):
        g.L_("L4" + q, 220, y, 80); g.wire("", (300, y), (312, y)); g.meter("I_4" + q, 342, y, "A"); g.wire("", (372, y), (x, y)); g.dot(x, y); g.wire("", (x, y), (xd, y)); g.D("D4" + q, xd, y, 60, False); g.wire("BUS", (xd + 60, y), (740, y)); g.name(260, y - 20, "L4" + q, anchor="middle"); g.name(342, y - 24, "I_4" + q, anchor="middle"); g.name(xd + 30, y - 20, "D4" + q, anchor="middle"); g.arrow(390, y - 12, "r", "i_" + q)
    g.fet("Q4A", 450, 170); g.wire("", (450, 90), (450, 100)); g.wire("PGND", (450, 170), (450, B)); g.hop(450, U, "", "PGND"); g.dot(450, B); g.wire("", (570, U), (570, 230)); g.fet("Q4B", 570, 300); g.wire("PGND", (570, 300), (570, B)); g.dot(570, B); g.name(484, 140, "Q4A"); g.name(604, 270, "Q4B")
    for x, y, q in ((410, 148, "A"), (530, 278, "B")): g.wire(S, (x, y), (x - 18, y)); g.term(f"G4{q}@1", x - 18, y, net=S)
    g.wire("BUS", (740, U), (740, T)); g.dot(740, T); g.wire("BUS", (740, T), (806, T)); g.wire("PGND", (96, B), (806, B)); g.text(260, T + 30, uH("L_4") + " each", 14, color="#46525f")
    go(g, (96, 410), (128, 410)); go(g, (96, 436), (128, 436)); g.block(128, 398, 120, 50, ["*i_A − i_B", "once per cycle"], SEN); go(g, (248, 423), (276, 423)); g.block(276, 398, 100, 50, ["*· K_bal", "balance"], CAL); go(g, (376, 423), (440, 423)); g.dot(400, 423, C); go(g, (400, 423), (400, 507), (440, 507)); go(g, (96, 533), (440, 533)); g.dot(420, 533, C); go(g, (420, 533), (420, 440), (440, 440)); g.hop(420, 507, S, S)
    for y, a, b in ((423, "− balance", "*> triangle A"), (520, "+ balance", "*> triangle B")):
        g.block(440, y - 26, 92, 54, ["*d", a], CAL); go(g, (532, y), (548, y)); g.block(548, y - 26, 104, 54, [b, "PWM"], CAL); go(g, (652, y - 8), (680, y - 8)); g.and_(680, y, 40, 40); go(g, (720, y), (730, y), head=False); g.amp(730, y, 34, 36); g.wire(S, (764, y), (806, y)); q = b[-1]; g.pin("DRV4" + q, 764, y); g.term(f"G4{q}@2", 806, y, "right", S)
    go(g, (96, 596), (666, 596), (666, 431), (680, 431)); g.dot(666, 528, C); go(g, (666, 528), (680, 528)); g.hop(666, 512, S, S); g.text(600, 570, "B: half a cycle later", 13.5, color="#46525f")
    for n, y in (("i_A", 410), ("i_B", 436), ("d", 533), ("GATE_EN", 596)): g.term(n, 96, y, net=S)
    g.term("RECT", 96, T, net="RECT"); g.term("PGND@l", 96, B, net="PGND"); g.term("BUS", 806, T, "right", "BUS"); g.term("PGND", 806, B, "right", "PGND"); return g


def c35():
    g = Sch(900, 800, "3.5 Totem pole [N5]"); g.zone(96, 8, 700, 784, "[N5]  Totem pole: rectifier and boost stage in one"); ends(g, "topic 1", "topic 4", 0, 892); U, L, N, B, a, b = 70, 190, 300, 440, 480, 650
    g.wire("L", (96, L), (150, L)); g.dot(126, L); g.wire("L", (126, L), (126, 215)); g.meter("V_LN", 126, 245, "V", True); g.wire("N", (126, 275), (126, N)); g.dot(126, N); g.link("J51", 150, L, 60, closed=False); g.link("J52", 150, N, 60, closed=False); g.wire("L", (210, L), (226, L)); g.L_("L5", 226, L, 80); g.wire("", (306, L), (318, L)); g.meter("I_L5", 348, L, "A"); g.wire("", (378, L), (a, L)); g.dot(a, L)
    g.wire("N", (96, N), (150, N)); g.wire("N", (210, N), (b, N)); g.dot(b, N); g.name(152, 250, "V_LN"); g.name(180, L - 24, "J51", anchor="middle"); g.name(180, N - 24, "J52", anchor="middle"); g.name(266, L + 24, "L5", [uH("L_5")], "middle"); g.name(348, L + 36, "I_L5", anchor="middle"); g.arrow(400, L - 12, "r", "i_5")
    g.wire("", (a, L), (a, 170)); g.fet("Q51", a, 170); g.wire("BUS", (a, 100), (a, U), (700, U)); g.wire("", (a, L), (a, 330)); g.hop(a, N, "N", ""); g.fet("Q52", a, 400); g.wire("PGND", (a, 400), (a, B), (806, B))
    g.wire("N", (b, N), (b, 250)); g.fet("Q53", b, 250); g.wire("BUS", (b, 180), (b, U)); g.dot(b, U); g.wire("N", (b, N), (b, 330)); g.fet("Q54", b, 400); g.wire("PGND", (b, 400), (b, B)); g.dot(b, B); g.meter("I_BUS5", 730, U, "A"); g.wire("BUS", (760, U), (806, U)); g.name(730, U + 36, "I_BUS5", anchor="middle")
    for x, y, n, t in ((a, 170, "Q51", "fast"), (a, 400, "Q52", "fast"), (b, 250, "Q53", "slow"), (b, 400, "Q54", "slow")): g.name(x + 34, y - 40, n, t); g.wire(S, (x - 40, y - 22), (x - 56, y - 22)); g.term(f"G{n[1:]}@1", x - 56, y - 22, net=S)
    y0 = 500; go(g, (96, y0), (122, y0)); g.block(122, y0 - 26, 116, 52, ["*d > triangle", "PWM"], CAL); bus = {"pwm": 300, "npwm": 322, "pos": 344, "neg": 366}
    go(g, (238, y0 - 10), (300, y0 - 10), head=False); go(g, (238, y0 + 10), (252, y0 + 10), head=False); g.amp(252, y0 + 10, 26, 26); g.bubble(282, y0 + 10); go(g, (287, y0 + 10), (322, y0 + 10), head=False); g.hop(300, y0 + 10, S, S)
    g.block(122, 580, 116, 44, ["*v > 5 V", "L positive"], CAL); g.block(122, 640, 116, 44, ["*v < −5 V", "N positive"], CAL); go(g, (96, 632), (108, 632), head=False); g.dot(108, 632, C); go(g, (108, 632), (108, 602), (122, 602)); go(g, (108, 632), (108, 662), (122, 662)); go(g, (238, 602), (344, 602), head=False); go(g, (238, 662), (366, 662), head=False)
    g.hop(300, 602, S, S); g.hop(322, 602, S, S); g.hop(322, 662, S, S)
    g.hop(344, 662, S, S)
    rows = [(500, "pos", "npwm"), (552, "neg", "pwm"), (620, "pos", "pwm"), (672, "neg", "npwm")]; span = {k: [] for k in bus}
    for y, p, q in rows: span[p].append(y - 9); span[q].append(y + 9)
    span["pwm"].append(y0 - 10); span["npwm"].append(y0 + 10); span["pos"] += [602, 752]; span["neg"] += [662, 716]
    for k, x in bus.items(): g.line([(x, min(span[k])), (x, max(span[k]))], C, 1.9, head=False)
    def tap(k, y, x2):
        x = bus[k]
        if y not in (min(span[k]), max(span[k])): g.dot(x, y, C)
        go(g, (x, y), (x2, y))
        for j, u in bus.items():
            if u > x and min(span[j]) < y < max(span[j]): g.hop(u, y, S, S)
    for y, p, q in rows: tap(p, y - 9, 392); tap(q, y + 9, 392); g.and_(392, y, 40, 38)
    for y1, y2, y, n in ((500, 552, 526, "51"), (620, 672, 646, "52")):
        go(g, (432, y1), (446, y1), (446, y - 9), (460, y - 9), head=False); go(g, (432, y2), (446, y2), (446, y + 9), (460, y + 9), head=False); g.or_(456, y, 40, 38); go(g, (496, y), (512, y)); g.block(512, y - 24, 96, 48, ["*dead time", "154 ns"], CTL); go(g, (608, y), (624, y)); 
    tap("neg", 716, 624); tap("pos", 752, 624)
    for y, n in ((526, "51"), (646, "52"), (716, "53"), (752, "54")): h = 48 if n < "53" else 30; g.block(624, y - h / 2, 128, h, ["*GATE_EN, 12 V"] + (["AND, driver"] if n < "53" else []), "#fff6cf"); g.wire(S, (752, y), (806, y)); g.pin("DRV" + n, 752, y); g.term(f"G{n}@2", 806, y, "right", S)
    g.term("d", 96, y0, net=S); g.term("v_LN", 96, 632, net=S); g.term("L", 96, L); g.term("N", 96, N, net="N"); g.term("BUS", 806, U, "right", "BUS"); g.term("PGND", 806, B, "right", "PGND"); return g


def c36():
    g = Sch(900, 500, "3.6 Current loop [N6]"); g.zone(96, 8, 700, 484, "[N6]  Current loop: one step in every switching cycle"); ends(g, "[N7], [N8]", "[N1] to [N5]", 0, 892); y = 110
    go(g, (96, y), (120, y)); g.block(120, y - 24, 84, 48, ["*sample", "in mid-pulse"], SEN); go(g, (204, y), (244, y)); g.dot(222, y, C); g.block(244, y - 24, 84, 48, ["*v · g", "= i_ref"], CAL); go(g, (96, 196), (286, 196), (286, 135)); go(g, (328, y), (358, y)); g.summing(374, y); sign(g, 348, y - 8, "+"); go(g, (96, 262), (120, 262)); g.block(120, 238, 84, 48, ["*sample", "in mid-pulse"], SEN); go(g, (204, 262), (374, 262), (374, 127)); sign(g, 388, 142, "−")
    go(g, (390, y), (412, y), head=False); g.dot(412, y, C); go(g, (412, y), (412, 82), (440, 82)); go(g, (412, y), (412, 160), (440, 160)); g.block(440, 60, 112, 44, ["*· K_p"], CAL); g.block(440, 132, 112, 56, ["*K_i · Σ", "limit ± 0.3"], CAL); go(g, (552, 82), (596, 82), (596, 94)); go(g, (552, 160), (580, 160), (580, 114), (581, 114), head=False); go(g, (571, 110), (580, 110)); g.o.pop(); g.o.pop()
    g.summing(596, y); go(g, (222, y), (222, 336), (256, 336)); g.hop(222, 196, S, S); g.hop(222, 262, S, S); g.block(256, 312, 150, 48, ["*1 − v / v_bus", "feedforward"], CAL); go(g, (96, 404), (120, 404)); g.block(120, 380, 84, 48, ["*sample"], SEN); go(g, (204, 404), (330, 404), (330, 361)); go(g, (406, 336), (596, 336), (596, 127))
    go(g, (612, y), (634, y)); g.block(634, y - 24, 92, 48, ["*limit", "0 to 0.97"], CAL); go(g, (726, y), (752, y), (752, 200)); g.block(700, 200, 86, 46, ["*one cycle", "delay"], CTL); go(g, (742, 246), (742, 300), head=False); g.dot(742, 282, C); go(g, (742, 282), (806, 282)); go(g, (742, 282), (742, 336)); g.block(684, 336, 104, 50, ["*d > triangle", "PWM"], CAL); go(g, (736, 386), (736, 424), (806, 424))
    go(g, (96, 462), (496, 462), (496, 198)); g.hop(496, 336, S, S); g.bubble(496, 193); g.text(508, 226, "0 = reset", 13.5, "start", "#46525f")
    for n, yy in (("v_in", y), ("g", 196), ("i_L", 262), ("v_bus", 404), ("GATE_EN", 462)): g.term(n, 96, yy, net=S)
    g.term("d", 806, 282, "right", S); g.term("pwm", 806, 424, "right", S); return g


def c37():
    g = Sch(900, 410, "3.7 Voltage loop and mains feedforward [N7]"); g.zone(96, 8, 700, 394, "[N7]  Voltage loop: one step in every tenth switching cycle"); ends(g, "[N8], topic 1", "[N6]", 0, 892); y = 110
    go(g, (96, y), (126, y)); g.summing(142, y); sign(g, 116, y - 8, "+"); go(g, (96, 190), (142, 190), (142, 127)); sign(g, 156, 142, "−"); go(g, (158, y), (180, y)); g.block(180, y - 24, 84, 48, ["*sample", "154 µs"], SEN); go(g, (264, y), (288, y)); g.block(288, y - 24, 92, 48, ["*notch", "100 Hz"], CAL); go(g, (380, y), (404, y), head=False); g.dot(404, y, C)
    go(g, (404, y), (404, 82), (430, 82)); go(g, (404, y), (404, 160), (430, 160)); g.block(430, 60, 120, 44, ["*· K_p"], CAL); g.block(430, 132, 120, 56, ["*K_i · Σ", "0 to 1200 W"], CAL); go(g, (550, 82), (592, 82), (592, 94)); go(g, (550, 160), (592, 160), (592, 126)); g.summing(592, y); go(g, (608, y), (632, y)); g.block(632, y - 24, 104, 48, ["*limit", "0 to 1200 W"], CAL); go(g, (736, y), (806, y)); g.dot(766, y, C)
    go(g, (766, y), (766, 206), (706, 206), (706, 250)); go(g, (96, 274), (122, 274)); g.block(122, 250, 128, 48, ["*choose", "V_RMS or 230 V"], CTL); go(g, (250, 274), (274, 274)); g.block(274, 250, 116, 48, ["*limit", "40 to 400 V"], CTL); go(g, (390, 274), (530, 274)); g.block(530, 250, 90, 48, ["*square"], CAL); go(g, (620, 274), (650, 274)); g.block(650, 250, 112, 48, ["*P / V²", "= g"], CAL); go(g, (762, 274), (806, 274))
    go(g, (96, 362), (490, 362), (490, 198)); g.hop(490, 274, S, S); g.bubble(490, 193); g.text(502, 224, "0 = reset", 13.5, "start", "#46525f")
    for n, yy in (("V_ref", y), ("v_bus", 190), ("V_RMS", 274), ("RUN", 362)): g.term(n, 96, yy, net=S)
    g.term("P_cmd", 806, y, "right", S); g.term("g", 806, 274, "right", S); return g


def c38():
    g = Sch(900, 760, "3.8 Start-up and protection [N8]"); g.zone(96, 8, 700, 744, "[N8]  Measures, starts softly, and stops"); ends(g, "[N1] to [N5]", "[N1] to [N7]", 0, 892)
    g.wire("BUS", (96, 70), (150, 70)); g.wire("BUS", (150, 70), (150, 100)); g.meter("V_BUS", 150, 130, "V", True); g.wire("PGND", (150, 160), (150, 190), (96, 190)); g.name(172, 158, "V_BUS")
    go(g, (167, 130), (290, 130)); g.dot(210, 130, C); g.dot(250, 130, C); go(g, (210, 130), (210, 60), (806, 60)); g.block(290, 106, 110, 48, ["*> 430 V"], CAL)
    for k, n in enumerate(("i_1", "i_3", "i_A", "i_B", "i_5")): yy = 246 + 22 * k; g.term(n, 96, yy, net=S); go(g, (96, yy), (130, yy))
    g.block(130, 232, 76, 116, ["*sum", "only one", "stage runs"], CAL); go(g, (206, 290), (290, 290)); g.dot(228, 290, C); g.hop(250, 290, S, S); g.block(290, 266, 110, 48, ["*> 26 A"], CAL); go(g, (228, 290), (228, 372), (806, 372)); g.hop(250, 372, S, S)
    go(g, (400, 130), (424, 130), (424, 200), (459, 200)); go(g, (400, 290), (424, 290), (424, 224), (459, 224)); g.or_(454, 212, 50, 48); go(g, (504, 212), (528, 212)); g.block(528, 188, 90, 48, ["*delay", "500 ns"], CTL); go(g, (618, 212), (642, 212)); g.block(642, 188, 90, 48, ["*latch", "stays at 1"], CTL); go(g, (732, 212), (806, 212)); g.dot(752, 212, C)
    go(g, (752, 212), (752, 404), (440, 404), (440, 530), (471, 530)); g.hop(752, 372, S, S); g.bubble(476, 530); go(g, (250, 130), (250, 462), (290, 462)); g.block(290, 434, 126, 56, ["*pause", "on 415 V, off 405 V"], CTL); g.o.pop(); g.o.pop(); g.o.pop()
    g.block(290, 434, 126, 56, ["*pause", "415 / 405 V"], CTL); go(g, (416, 462), (601, 462)); g.hop(440, 462, S, S); g.bubble(606, 462); go(g, (96, 554), (480, 554)); g.hop(250, 554, S, S); g.and_(480, 542, 54, 48); go(g, (534, 542), (806, 542)); g.dot(560, 542, C); g.dot(580, 542, C); go(g, (580, 542), (580, 486), (610, 486)); g.and_(610, 474, 54, 48); go(g, (664, 474), (688, 474)); g.block(688, 450, 70, 48, ["*1 step"], CTL); go(g, (758, 474), (806, 474))
    g.dot(250, 462, C); go(g, (250, 462), (250, 630), (440, 630)); g.block(440, 602, 210, 56, ["*ramp of the set point", "2.8 V/ms, from v_bus to 400 V"], CAL); go(g, (560, 542), (560, 602)); g.text(570, 586, "0 = hold at v_bus", 13.5, "start", "#46525f"); go(g, (650, 630), (806, 630))
    go(g, (96, 690), (130, 690)); go(g, (96, 722), (130, 722)); g.block(130, 676, 170, 60, ["*choose", "mode 4: mains"], CTL); go(g, (300, 706), (806, 706))
    g.term("BUS", 96, 70, net="BUS"); g.term("PGND", 96, 190, net="PGND")
    for n, yy in (("PFC_EN", 554), ("v_rect", 690), ("v_5", 722)): g.term(n, 96, yy, net=S)
    for n, yy in (("v_bus", 60), ("TRIP", 212), ("i_L", 372), ("GATE_EN", 474), ("RUN", 542), ("V_ref", 630), ("v_in", 706)): g.term(n, 806, yy, "right", S)
    return g


def c39():
    g = Sch(1400, 800, "3.9 Topic 3 complete, between topic 2 and topic 4"); T, B, U = 130, 390, 70; W = 260
    g.zone(236, 8, 520, 422, "[N1]  boost stage, used here"); g.zone(960, 30, 432, 400, "", "#fdf1ef", "#e6bdb7", "#b3261e"); g.text(1190, 52, "topics 4 and 5", 15, color="#b3261e", bold=True)
    g.block(8, 90, 116, 330, ["*TOPIC 2", "diode bridge", "and C_IN"], "#fdf6ee"); g.pin("T2.RECT", 124, T); g.pin("T2.PGND", 124, B); g.block(8, 640, 116, 100, ["*TOPIC 1", "AC Mains Input"], "#fdf6ee"); g.pin("T1.L", 124, 664); g.pin("T1.N", 124, 716)
    g.wire("RECT", (124, T), (280, T)); g.dot(160, T); g.dot(280, T); g.wire("RECT", (280, T), (280, U), (480, U)); g.D("D6", 480, U, 60, False); g.wire("BUS", (540, U), (720, U), (720, T)); g.dot(720, T); g.name(510, U - 18, "D6", anchor="middle"); g.wire("RECT", (280, T), (310, T)); g.L_("L1", 310, T, 90); g.name(355, T + 26, "L1", anchor="middle"); g.arrow(320, T - 26, "r", "i_L")
    g.wire("", (400, T), (540, T)); g.dot(540, T); g.wire("", (540, T), (540, 250)); g.fet("Q1", 540, 320); g.wire("PGND", (540, 320), (540, B)); g.dot(540, B); g.name(574, 290, "Q1"); g.wire(S, (500, 298), (470, 298)); g.term("pwm@1", 470, 298, net=S); g.wire("", (540, T), (610, T)); g.D("D5", 610, T, 60, False); g.name(640, T + 32, "D5", anchor="middle"); g.text(540, T - 14, "SW", 15, bold=True)
    g.wire("BUS", (670, T), (1300, T)); g.wire("PGND", (124, B), (1300, B)); g.dot(190, B); g.text(150, T - 12, "RECT+", 15, "start", NET["RECT"], True); g.text(194, B - 10, "PGND", 14, "start", NET["PGND"], True); g.text(850, T - 12, "BUS+  400 V", 15, color=NET["BUS"], bold=True)
    for y, n, a, b in ((462, "N3", "*[N3]  critical conduction", "L3, Q3, D3"), (546, "N4", "*[N4]  two phases", "L4A, L4B, Q4A, Q4B")):
        g.block(260, y, 250, 64, [a, b], "#fff3e0"); g.pin(n + ".R", 260, y + 18); g.pin(n + ".P", 260, y + 46); g.pin(n + ".B", 510, y + 32); g.wire("RECT", (160, y + 18), (260, y + 18)); g.dot(160, y + 18) if n == "N3" else None; g.wire("PGND", (190, y + 46), (260, y + 46)); g.dot(190, y + 46); g.wire("BUS", (510, y + 32), (800, y + 32)); g.dot(800, y + 32); g.hop(190, y + 18, "RECT", "PGND")
    g.wire("RECT", (160, T), (160, 564)); g.wire("PGND", (190, B), (190, 756)); g.hop(160, B, "PGND", "RECT"); g.wire("BUS", (800, T), (800, 706)); g.dot(800, T); g.hop(800, B, "PGND", "BUS")
    g.block(260, 640, 250, 134, ["*[N5]  totem pole", "Q51 to Q54, L5", "works without topic 2"], "#fff3e0"); g.pin("N5.L", 260, 664); g.pin("N5.N", 260, 716); g.pin("N5.P", 260, 756); g.pin("N5.B", 510, 706); g.wire("L", (124, 664), (260, 664)); g.wire("N", (124, 716), (260, 716)); g.wire("PGND", (190, 756), (260, 756)); g.wire("BUS", (510, 706), (800, 706)); g.hop(190, 664, "L", "PGND"); g.hop(190, 716, "N", "PGND"); g.text(150, 654, "L", 15, color=NET["L"], bold=True); g.text(150, 706, "N", 15, color=NET["N"], bold=True)
    g.text(655, 484, "alternatives: links open", 14, color="#46525f")
    g.wire("BUS", (1080, T), (1080, 220)); g.C("C_BUS", 1080, 220, pol=True); g.wire("PGND", (1080, 280), (1080, B)); g.dot(1080, T); g.dot(1080, B); g.name(1104, 246, "C_BUS", ["820 µF"]); g.wire("BUS", (1300, T), (1300, 190)); g.dep("LLC_input", 1300, 190, 310, "down"); g.wire("PGND", (1300, 310), (1300, B)); g.name(1270, 246, "LLC converter", ["1042 W"], "end")
    g.zone(836, 450, 556, 340, "Controller, 65 kHz", "#f3faf5", "#b9dcc3", "#267a3e")
    g.block(980, 500, 150, 72, ["*[N8]", "soft start, trips"], CTL); g.block(980, 616, 150, 72, ["*[N7]", "voltage loop"], CAL); g.block(1200, 616, 150, 72, ["*[N6]", "current loop"], CAL); g.block(1200, 500, 150, 72, ["*[N2]", "sizing meter"], SEN)
    for n, y in (("v_bus", 512), ("i_L", 536), ("PFC_EN", 560)): g.term(n + "@o", 930, y, net=S); go(g, (930, y), (980, y))
    go(g, (1030, 572), (1030, 616)); g.text(1022, 599, "V_ref", 14.5, "end", C, True); go(g, (1080, 572), (1080, 616)); g.text(1088, 599, "RUN", 14.5, "start", C, True); g.term("V_RMS@o", 930, 652, net=S); go(g, (930, 652), (980, 652)); go(g, (1130, 652), (1200, 652)); g.text(1165, 642, "g", 15, color=C, bold=True); g.term("i_L@p", 1165, 536, "top", S); go(g, (1165, 536), (1200, 536))
    go(g, (1275, 688), (1275, 736), head=False); g.wire(S, (1275, 736), (1300, 736)); g.pin("N6.pwm", 1275, 736); g.dots.add((1275, 736)); g.term("pwm@2", 1300, 736, "right", S); g.term("v_rect@o", 1240, 736, "left", S); g.wire(S, (1240, 736), (1240, 720)); g.dots.add((1240, 720)); go(g, (1240, 722), (1240, 688))
    return g


# ---------------------------------------------------------------- comparison with the model
FILES = {c31: "N1_Boost_CCM", c31b: "N1_Boost_CCM", c33: "N3_Critical_Conduction", c34: "N4_Interleaved", c35: "N5_Totem_Pole", c38: "N8_Startup_Protection"}
DRV = {"DRV1": "S2PS_g1", "DRV3": "S2PS_g3", "DRV4A": "S2PS_g4A", "DRV4B": "S2PS_g4B", **{f"DRV5{k}": f"S2PS_5{k}" for k in range(1, 5)}}


def real(p):
    """Pin of the drawing -> terminal of the model."""
    p = p.split("@")[0]
    if p in DRV: return DRV[p] + ".R1"
    n, _, k = p.partition(".")
    if not k: return n + ".PORT"
    if k in "GDS" and n[0] == "Q": return n + {"G": ".L1", "D": ".R1", "S": ".R2"}[k]
    if n[0] == "J": return n + {"1": ".L2", "2": ".R1"}[k]
    if n in ("I_AVG", "LLC_input"): return n + {"1": ".R2", "2": ".L1"}[k] if n == "LLC_input" else n + {"1": ".L1", "2": ".R2"}[k]
    if n[:2] in ("I_", "V_"): return n + {"1": ".L1", "2": ".R2"}[k]
    return n + {"1": ".L1", "2": ".R1"}[k]


def model_nets(module):
    raw = next(r for r in json.loads((HERE / "T03/equations_net.json").read_text(encoding="utf-8")) if r["module"] == module)
    ports = {b["name"] for b in raw["blocks"] if b["type"] == "PMIOPort"}
    return merge([{(x.rsplit(".", 1)[0] + ".PORT") if x.rsplit(".", 1)[0] in ports else x for x in net} for net in raw["nets"]])


def joined(g):
    got = g.netlist(); lab = {}
    for q in got:
        for p in q:
            if "@" in p: lab.setdefault(p.split("@")[0], set()).add(p)
    return merge(got + list(lab.values()))


LINK = {"T2.RECT": "T02_AC_DC_Front_End.RECT", "T2.PGND": "T02_AC_DC_Front_End.PGND", "T1.L": "T01_AC_Mains_Input.L_OUT", "T1.N": "T01_AC_Mains_Input.N_OUT", "D6.1": "N1_Boost_CCM.RECT", "L1.1": "N1_Boost_CCM.RECT", "D6.2": "N1_Boost_CCM.BUS", "D5.2": "N1_Boost_CCM.BUS", "Q1.S": "N1_Boost_CCM.PGND",
        "C_BUS.1": "DOWN_T04_Bus_T05_LLC.BUS", "LLC_input.1": "DOWN_T04_Bus_T05_LLC.BUS", "C_BUS.2": "DOWN_T04_Bus_T05_LLC.PGND", "LLC_input.2": "DOWN_T04_Bus_T05_LLC.PGND", **{f"{a}.{k}": f"{b}.{c}" for a, b in (("N3", "N3_Critical_Conduction"), ("N4", "N4_Interleaved"), ("N5", "N5_Totem_Pole")) for k, c in (("R", "RECT"), ("P", "PGND"), ("B", "BUS"), ("L", "L"), ("N", "N"))}}


def check():
    total = 0
    for f in (c31, c31b, c33, c34, c35, c38):
        g = f(); model = model_nets(FILES[f]); known = set().union(*model); have = {frozenset({real(p) for p in q} & known) for q in joined(g)} - {frozenset()}; pins = set().union(*have); have = {frozenset(q) for q in merge(have)}; need = {frozenset(q & pins) for q in model if q & pins}
        lost = {real(p) for q in joined(g) for p in q if p[0] in "QDLRCJ" or p[:2] in ("I_", "V_") or p in DRV} - known - {real(t) for t in g.pins if "@" in t or t in ("V_ref", "V_RMS", "L", "N", "RUN")}; assert not lost, (g.title, "not in the model", lost)
        assert need == have, (g.title, "only in drawing", have - need, "only in model", need - have); total += len(pins); print(f"{g.title}: {len(pins)} pins, connections equal to the model")
    g = c39(); links = [set(q) for q in json.loads((HERE / "T03/links.json").read_text(encoding="utf-8"))]; known = set().union(*links); have = {frozenset({LINK[p] for p in q if p in LINK}) for q in joined(g)} - {frozenset()}; pins = set().union(*have); assert pins <= known, pins - known; have = {frozenset(q) for q in merge(have)}; need = {frozenset(q & pins) for q in merge(links) if q & pins}
    assert need == have, (g.title, "only in drawing", have - need, "only in model", need - have); total += len(pins); print(f"{g.title}: {len(pins)} connections between the modules equal to the model"); return total


ALL = (c30, c31, c31b, c32, c33, c34, c35, c36, c37, c38, c39)
if __name__ == "__main__":
    import sys
    o = Path(sys.argv[1])
    for f in ALL: (o / f"{f.__name__}.svg").write_text(f().svg(), encoding="utf-8")
    if "check" in sys.argv: print(check(), "pins compared")
