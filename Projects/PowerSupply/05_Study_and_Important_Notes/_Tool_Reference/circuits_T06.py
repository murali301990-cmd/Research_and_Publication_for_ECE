"""The circuits of section 3 of topic 6, drawn with IEEE symbols. check() compares every electrical connection with the model.

The connections of the model come from T06/equations_net.json (inside the modules) and T06/links.json (between the modules), both written by export_equations.m.
"""
import json
from pathlib import Path
from ieee_symbols import Sch, NET, INK
from circuits_T01 import ends, merge
from circuits_T03 import go, sign, CTL, CAL, SEN, S, C, joined, real as real_3
from circuits_T05 import gate, box, NOTE

HERE = Path(__file__).resolve().parent
D_ = json.loads((HERE / "T06/model_values.json").read_text(encoding="utf-8"))["Dc"]
NET.update(OUT="#c05a00", SG="#1f5fae", BB="#b3261e", PK="#267a3e")      # 48 V bus, ground, bench output, battery
NS = f"{D_['t_dead'] * 1e9:.1f} ns"


def drv(g, x, y, t, n, x2=806): g.amp(x, y, 34, 30); g.wire(S, (x + 34, y), (x2, y)); g.pin("DRV_" + n, x + 34, y); g.term(t, x2, y, "right", S)
def phase2(g, t, x, y): g.text(x, y - 8, t, 13.5, "start", NOTE)


def c60():
    g = Sch(900, 340, "Key to the symbols"); g.zone(4, 4, 892, 332, ""); X = [56 + 98 * k for k in range(9)]
    def latch(x): g.block(x - 36, 138, 72, 52, [], CTL); g.text(x + 8, 169, "latch", 14, bold=True); g.text(x - 25, 157, "S", 14, bold=True); g.text(x - 25, 183, "R", 14, bold=True)
    r1 = [("N-MOSFET", lambda x: g.fet("m", x + 4, 98)), ("choke", lambda x: g.L_("b", x - 32, 66, 64)), ("resistor", lambda x: g.R("r", x - 32, 62, 64)), ("capacitor", lambda x: g.C("d2", x, 30)), ("ammeter", lambda x: g.meter("k", x, 62, "A")), ("voltmeter", lambda x: g.meter("l", x, 62, "V", True)), ("voltage source", lambda x: g.dep("v", x, 28, 98)), ("current source", lambda x: g.dep("j", x, 28, 98, "down")), ("common 0 V", lambda x: g.common(x, 46, ""))]
    r2 = [("link, closed", lambda x: g.link("a", x - 30, 166)), ("link, open", lambda x: g.link("a2", x - 30, 166, closed=False)), ("driver", lambda x: (g.poly((x - 40, 166), (x + 42, 166)), g.amp(x - 26, 166, 50, 48))), ("AND gate", lambda x: (g.poly((x - 40, 156), (x - 24, 156)), g.poly((x - 40, 176), (x - 24, 176)), g.poly((x + 24, 166), (x + 40, 166)), g.and_(x - 24, 166, 48, 48))),
          ("OR gate", lambda x: (g.poly((x - 40, 156), (x - 20, 156)), g.poly((x - 40, 176), (x - 20, 176)), g.poly((x + 24, 166), (x + 40, 166)), g.or_(x - 24, 166, 48, 48))), ("inverted", lambda x: (g.poly((x - 40, 166), (x + 42, 166)), g.amp(x - 26, 166, 46, 44), g.bubble(x + 25, 166))), ("latch", latch), ("summing point", lambda x: (g.summing(x, 166), g.poly((x - 40, 166), (x - 16, 166)), g.poly((x + 16, 166), (x + 40, 166)))),
          ("joint, crossing", lambda x: (g.poly((x - 40, 166), (x - 6, 166)), g.poly((x - 24, 144), (x - 24, 188)), g.dot(x - 24, 166), g.poly((x + 8, 166), (x + 17, 166)), g.poly((x + 24, 144), (x + 24, 188)), g.path(f"M{x+17} 166 a7 7 0 0 1 14 0 h9")))]
    r3 = [("calculation", lambda x: g.block(x - 36, 248, 72, 44, ["*name"], CAL)), ("measuring", lambda x: g.block(x - 36, 248, 72, 44, ["*name"], SEN)), ("limit, timer", lambda x: g.block(x - 36, 248, 72, 44, ["*name"], CTL))]
    for row, y in ((r1, 122), (r2, 224), (r3, 326)):
        for x, (t, f) in zip(X, row): f(x); g.text(x, y, t, 14)
    return g


def c61():
    g = Sch(900, 480, "6.1 Buck stage, leg A of phase 1 [N1]"); g.zone(96, 8, 700, 464, "[N1]  Buck stage: chops the 48 V, L1 makes a smooth current"); ends(g, "topic 5, [N4]", "[N2], [N4]", 0, 892); T, B, M = 84, 430, 256
    g.wire("OUT", (96, T), (110, T)); g.meter("I_IN", 140, T, "A"); g.wire("OUT", (170, T), (806, T)); g.wire("SG", (96, B), (520, B)); [g.dot(*p) for p in ((206, T), (290, T), (430, T), (206, B), (290, B), (430, B), (430, M), (520, M))]
    g.wire("OUT", (206, T), (206, 226)); g.meter("V_IN", 206, 256, "V", True); g.wire("SG", (206, 286), (206, B)); g.wire("OUT", (290, T), (290, 150)); g.C("C_IN", 290, 150); g.wire("", (290, 210), (290, 262)); g.meter("I_CIN", 290, 292, "A", True); g.wire("SG", (290, 322), (290, B))
    g.wire("OUT", (430, T), (430, 96)); g.meter("I_Q1", 430, 126, "A", True); g.wire("", (430, 156), (430, 166)); g.fet("Q1", 430, 236); gate(g, "Q1", 430, 236, "g_1@1"); g.wire("", (430, 236), (430, 326)); g.fet("Q2", 430, 396); gate(g, "Q2", 430, 396, "g_2@1"); g.wire("SG", (430, 396), (430, B))
    g.wire("", (430, M), (570, M)); g.wire("", (520, M), (520, 306)); g.meter("V_SWA", 520, 336, "V", True); g.wire("SG", (520, 366), (520, B)); g.L_("L1", 570, M, 80); g.wire("", (650, M), (690, M)); g.meter("I_L1", 720, M, "A"); g.wire("", (750, M), (806, M))
    g.name(140, T + 38, "I_IN", anchor="middle"); g.name(182, 261, "V_IN", anchor="end"); g.name(312, 176, "C_IN", [f"{D_['C_in']*1e6:.0f} µF"]); g.name(314, 297, "I_CIN"); g.name(456, 131, "I_Q1"); g.name(462, 206, "Q1"); g.name(462, 366, "Q2"); g.name(544, 341, "V_SWA"); g.name(610, M - 20, "L1", anchor="middle"); g.text(610, M + 24, f"{D_['L']*1e6:.0f} µH", 14, color=NOTE); g.name(720, M + 38, "I_L1", anchor="middle"); g.arrow(666, M - 34, "r", "i_L1")
    g.term("VBUS48", 96, T, net="OUT"); g.term("SGND", 96, B, net="SG"); g.term("VIN", 806, T, "right", "OUT"); g.term("LX", 806, M, "right", ""); g.text(600, T + 24, "to phase 2", 14, color=NOTE); return g


def c62():
    g = Sch(900, 480, "6.2 Boost stage, leg B of phase 1 [N2]"); g.zone(96, 8, 700, 464, "[N2]  Boost stage: lifts the voltage above 48 V, and holds the output"); ends(g, "[N1], [N4]", "bench output", 0, 892); T, B, M = 84, 430, 256
    g.wire("", (96, M), (120, M)); g.meter("I_LX", 150, M, "A"); g.wire("", (180, M), (340, M)); g.wire("BB", (96, T), (680, T)); g.wire("SG", (96, B), (806, B)); [g.dot(*p) for p in ((226, M), (340, M), (340, T), (226, B), (340, B), (460, T), (460, B), (580, T), (580, B))]
    g.wire("", (226, M), (226, 306)); g.meter("V_SWB", 226, 336, "V", True); g.wire("SG", (226, 366), (226, B)); g.wire("BB", (340, T), (340, 96)); g.meter("I_Q4", 340, 126, "A", True); g.wire("", (340, 156), (340, 166)); g.fet("Q4", 340, 236); gate(g, "Q4", 340, 236, "g_4@1"); g.wire("", (340, 236), (340, 326)); g.fet("Q3", 340, 396); gate(g, "Q3", 340, 396, "g_3@1"); g.wire("SG", (340, 396), (340, B))
    g.wire("BB", (460, T), (460, 150)); g.C("C_OUT", 460, 150); g.wire("", (460, 210), (460, 262)); g.meter("I_COUT", 460, 292, "A", True); g.wire("SG", (460, 322), (460, B)); g.wire("BB", (580, T), (580, 226)); g.meter("V_OUT", 580, 256, "V", True); g.wire("SG", (580, 286), (580, B)); g.meter("I_OUT", 710, T, "A"); g.wire("BB", (740, T), (806, T))
    g.name(150, M + 38, "I_LX", anchor="middle"); g.name(202, 341, "V_SWB", anchor="end"); g.name(366, 131, "I_Q4"); g.name(372, 206, "Q4"); g.name(372, 366, "Q3"); g.name(482, 176, "C_OUT", [f"{D_['C_out']*1e6:.0f} µF"]); g.name(484, 297, "I_COUT"); g.name(604, 261, "V_OUT"); g.name(710, T + 38, "I_OUT", anchor="middle")
    g.term("LX", 96, M, net=""); g.term("OUT2", 96, T, net="BB"); g.term("SGND", 96, B, net="SG"); g.term("VBB", 806, T, "right", "BB"); g.term("SGND@2", 806, B, "right", "SG"); g.text(190, T + 24, "from phase 2", 14, color=NOTE); g.text(700, 400, "0 to 60 V, 20 A, 600 W", 14, color=NOTE); return g


def c63():
    g = Sch(900, 610, "6.3 Modes, clock and pulses [N3]"); g.zone(96, 8, 700, 594, "[N3]  One rule for both legs, one comparator that ends the pulse"); ends(g, "[N6]", "[N4], [N5]", 0, 892)
    g.term("m", 96, 110, net=S); go(g, (96, 110), (136, 110)); g.dot(114, 110, C); box(g, 136, 110, "*near 48 V?", "x = 0.08, else 0", w=128, h=48); go(g, (264, 110), (320, 110)); g.dot(290, 110, C); go(g, (114, 110), (114, 62), (302, 62), (302, 90), (320, 90)); go(g, (290, 110), (290, 190), (320, 190)); go(g, (114, 110), (114, 210), (320, 210)); box(g, 320, 100, "*d_A = (1 − x) · min(m, 1)", w=206, h=44); box(g, 320, 200, "*d_B = 1 − (1 − x) / max(m, 1)", w=206, h=44)
    for y, a, lim, w in ((100, "A", D_["D_amx"], "w_A"), (200, "B", D_["D_bmx"], "w_B")): go(g, (526, y), (556, y)); box(g, 556, y + 8, f"*theta < d_{a}", f"peak mode: {lim:.2f}", w=130, h=52); go(g, (686, y), (740, y)); g.and_(740, y + 11, 48, 50); g.bubble(735.4, y + 22); g.wire(S, (788, y + 11), (806, y + 11)); g.term(w, 806, y + 11, "right", S)
    box(g, 140, 306, "*clock 130 kHz", "theta 0 to 1; phase 2 half a cycle later", w=270, h=48, f=CTL); go(g, (410, 306), (541, 306), (541, 222), (556, 222)); g.dot(541, 306, C); g.dot(541, 222, C); go(g, (541, 222), (541, 122), (556, 122)); g.hop(541, 200, S, S); g.wire(S, (541, 306), (806, 306)); g.term("theta_1", 806, 306, "right", S)
    g.hop(704, 200, S, S); g.hop(704, 306, S, S); g.hop(721, 306, S, S); go(g, (704, 346), (704, 122), (731, 122)); go(g, (721, 346), (721, 222), (731, 222)); g.block(640, 346, 150, 56, ["*latch, one for", "*each leg and phase"], CTL); go(g, (606, 374), (640, 374)); g.text(600, 379, "new cycle", 14.5, "end", C, True)
    go(g, (230, 330), (230, 358)); box(g, 140, 382, "*slope: S_a · (theta − d)", f"S_a = {D_['S_a']:.1f} A per cycle", w=200, h=48); go(g, (340, 382), (372, 382), (372, 454)); sign(g, 388, 448, "+"); g.term("i_L1, i_L2", 96, 470, net=S); go(g, (96, 470), (356, 470)); sign(g, 346, 460, "+"); g.summing(372, 470); g.dot(250, 470, C); go(g, (388, 470), (416, 470)); box(g, 416, 470, "*> i_cmd", w=84, h=40)
    g.term("i_cmd", 96, 524, net=S); go(g, (96, 524), (458, 524), (458, 490)); g.hop(250, 524, S, S); go(g, (500, 470), (526, 470)); box(g, 526, 470, "*which leg?", "m < 1: A, else B", w=126, h=48); go(g, (652, 470), (690, 470)); go(g, (250, 470), (250, 572), (300, 572)); box(g, 300, 572, f"*> {D_['I_lim']:.0f} A", "limit in every cycle", w=150, h=44); go(g, (450, 572), (668, 572), (668, 494), (690, 494)); g.or_(680, 482, 54, 48); go(g, (734, 482), (760, 482), (760, 402)); return g


def legs(g, x1, x2, T, B, M, top, bot):
    """Two half bridges with a choke between them: top and bottom MOSFET of each leg."""
    for x, (a, b) in ((x1, top), (x2, bot)):
        for n, y in ((a, M - 20), (b, B - 34)): g.fet(n, x, y); gate(g, n, x, y, f"g_{n[1:]}@1"); g.name(x + 32, y - 30, n)
        g.wire("", (x, M - 20), (x, B - 104)); g.wire("SG", (x, B - 34), (x, B)); g.dot(x, M)


def c64():
    g = Sch(900, 690, "6.4 Second phase, drivers and dead time [N4]"); g.zone(96, 8, 700, 674, "[N4]  Phase 2 works half a cycle later; the drivers of all eight MOSFETs"); ends(g, "[N1], [N3]", "[N2], [N1]", 0, 892); T, B, M = 84, 394, 230
    legs(g, 240, 600, T, B, M, ("Q1b", "Q2b"), ("Q4b", "Q3b")); g.wire("OUT", (96, T), (240, T), (240, M - 90)); g.wire("BB", (600, M - 90), (600, T), (806, T)); g.wire("SG", (96, B), (600, B)); g.dot(240, B); g.wire("", (240, M), (330, M)); g.L_("L2", 330, M, 80); g.wire("", (410, M), (446, M)); g.meter("I_L2", 476, M, "A"); g.wire("", (506, M), (600, M)); g.name(370, M - 20, "L2", anchor="middle"); g.text(370, M + 24, f"{D_['L']*1e6:.0f} µH", 14, color=NOTE); g.name(476, M + 38, "I_L2", anchor="middle")
    g.term("VIN", 96, T, net="OUT"); g.term("SGND", 96, B, net="SG"); g.term("OUT2", 806, T, "right", "BB")
    g.term("w_A", 96, 450, net=S); go(g, (96, 450), (230, 450)); g.dot(150, 450, C); go(g, (150, 450), (150, 500), (220, 500)); g.bubble(225, 500); g.term("w_B", 96, 560, net=S); go(g, (96, 560), (230, 560)); g.dot(150, 560, C); go(g, (150, 560), (150, 610), (220, 610)); g.bubble(225, 610)
    g.block(230, 430, 110, 200, ["*AND", "with EN", "", "phase 2 only", f"if ph2 = {D_['ph2']}"], CTL); g.block(390, 430, 130, 200, ["*dead time", NS, "", "a gate goes on", "later, but off", "at once"], CTL); g.term("EN", 96, 658, net=S); go(g, (96, 658), (285, 658), (285, 630))
    for y, a in ((450, "1"), (500, "2"), (560, "3"), (610, "4")): go(g, (340, y), (390, y)); go(g, (520, y), (560, y)); drv(g, 560, y, f"g_{a}b@2", f"g{a}b"); phase2(g, f"phase 1: g_{a} to [N{1 if a in '12' else 2}]", 618, y)
    return g


def c65():
    g = Sch(900, 690, "6.5 Bidirectional battery converter [N5]"); g.zone(96, 8, 700, 674, "[N5]  The same four switches once more; the current may flow both ways"); ends(g, "topic 5, [N7]", "topic 7, [N7]", 0, 892); T, B, M = 84, 394, 230
    legs(g, 242, 560, T, B, M, ("Q5", "Q6"), ("Q8", "Q7")); g.wire("OUT", (96, T), (242, T), (242, M - 90)); g.wire("PK", (560, M - 90), (560, T), (720, T)); g.wire("SG", (96, B), (694, B)); [g.dot(*p) for p in ((126, T), (126, B), (242, B), (560, B), (322, M), (322, B), (626, T), (626, B), (694, T))]
    g.wire("OUT", (126, T), (126, 222)); g.C("C_BB", 126, 222); g.wire("SG", (126, 282), (126, B)); g.wire("", (242, M), (344, M)); g.wire("", (322, M), (322, 300)); g.meter("V_SWC", 322, 330, "V", True); g.wire("SG", (322, 360), (322, B)); g.L_("L_B", 344, M, 72); g.wire("", (416, M), (430, M)); g.meter("I_LB", 460, M, "A"); g.wire("", (490, M), (560, M))
    g.wire("PK", (626, T), (626, 222)); g.C("C_PK", 626, 222); g.wire("SG", (626, 282), (626, B)); g.wire("PK", (694, T), (694, 222)); g.meter("V_PK", 694, 252, "V", True); g.wire("SG", (694, 282), (694, B)); g.meter("I_PK", 750, T, "A"); g.wire("PK", (780, T), (806, T))
    g.name(148, 270, "C_BB"); g.text(148, 287, f"{D_['C_in']*1e6:.0f} µF", 13.5, "start", NOTE); g.name(345, 350, "V_SWC"); g.name(380, M - 20, "L_B", anchor="middle"); g.text(380, M + 24, f"{D_['L_b']*1e6:.0f} µH", 14, color=NOTE); g.name(460, M + 38, "I_LB", anchor="middle"); g.name(646, 306, "C_PK", [f"{D_['C_pk']*1e6:.0f} µF"]); g.name(717, 257, "V_PK"); g.name(750, T + 38, "I_PK", anchor="middle")
    g.term("VBUS48", 96, T, net="OUT"); g.term("SGND", 96, B, net="SG"); g.term("PACK", 806, T, "right", "PK")
    g.term("m_b", 96, 470, net=S); go(g, (96, 470), (130, 470)); box(g, 130, 470, "*the rule of [N3]", "d_A and q_B = 1 − d_B", w=168, h=52); go(g, (298, 460), (350, 460)); go(g, (298, 482), (318, 482), (318, 590), (350, 590)); g.dot(318, 590, C); box(g, 350, 470, "*triangle < d_A", w=124, h=44); box(g, 350, 580, "*triangle < q_B", w=124, h=44); g.term("theta_1", 96, 540, net=S); go(g, (96, 540), (130, 540)); box(g, 130, 540, "*triangle |2 · theta − 1|", w=168, h=40); go(g, (298, 540), (334, 540), (334, 482), (350, 482)); g.hop(318, 540, S, S); g.dot(334, 540, C); go(g, (334, 540), (334, 570), (350, 570))
    for y, a, b in ((470, "5", "6"), (580, "8", "7")): go(g, (474, y), (494, y), (494, y - 20), (540, y - 20)); g.dot(494, y, C); go(g, (494, y), (494, y + 20), (530, y + 20)); g.bubble(535, y + 20); [(go(g, (650, q), (680, q)), drv(g, 680, q, f"g_{n}@2", f"g{n}")) for q, n in ((y - 20, a), (y + 20, b))]
    g.block(540, 432, 110, 186, ["*AND", "with EN_B", "", "*dead time", NS], CTL); g.term("EN_B", 96, 640, net=S); go(g, (96, 640), (595, 640), (595, 618)); g.hop(318, 640, S, S); g.wire(S, (318, 590), (318, 666), (806, 666)); g.term("q_B", 806, 666, "right", S); return g


def c66():
    g = Sch(900, 720, "6.6 Voltage mode and current mode [N6]"); g.zone(96, 8, 700, 704, "[N6]  One measurement, two kinds of control, chosen with Dc.ctrl"); ends(g, "[N2], [N1]", "[N3]", 0, 892); y = 90
    g.term("v_out", 96, y, net=S); go(g, (96, y), (136, y)); box(g, 136, y, "*filter", "5 µs", w=76, h=48); go(g, (212, y), (240, y)); box(g, 240, y, "*divider", "75 V = full", w=90, h=48); go(g, (330, y), (358, y)); box(g, 358, y, "*16 bit", "every 15.4 µs", w=110, h=48, f=SEN); go(g, (468, y), (604, y)); g.dot(500, y, C); g.summing(620, y); sign(g, 594, y - 10, "−"); go(g, (636, y), (690, y)); g.text(700, y + 5, "error e", 14.5, "start", C, True)
    box(g, 136, 170, "*set point", "0 to 60 V", w=110, h=48, f=CTL); go(g, (246, 170), (290, 170)); box(g, 290, 170, "*soft start", f"ramp {D_['S_ref']/1e3:.0f} V/ms", w=120, h=48, f=CTL); go(g, (410, 170), (620, 170), (620, 106)); sign(g, 636, 130, "+"); g.text(440, 160, "V_ref", 14.5, "start", C, True)
    g.text(126, 248, "current mode, Dc.ctrl = 2 (chosen)", 14.5, "start", "#267a3e", True); g.text(136, 303, "e", 15, "end", C, True); go(g, (142, 298), (190, 298)); box(g, 190, 298, "*PI controller", f"K_p = {D_['K_p']:.1f} A/V", w=150, h=48); go(g, (340, 298), (390, 298)); box(g, 390, 298, "*limit", f"0 to {D_['I_lim']:.0f} A", w=100, h=48, f=CTL); go(g, (490, 298), (530, 298)); box(g, 530, 298, "*next sample", w=110, h=40, f=CTL); g.wire(S, (640, 298), (806, 298)); g.term("i_cmd", 806, 298, "right", S); g.text(722, 288, "peak current", 13.5, color=NOTE)
    go(g, (500, y), (500, 408), (560, 408)); g.hop(500, 170, S, S); g.hop(500, 298, S, S)
    g.text(126, 458, "voltage mode, Dc.ctrl = 1", 14.5, "start", "#8a4b14", True); g.text(136, 507, "e", 15, "end", C, True); go(g, (142, 502), (176, 502)); box(g, 176, 502, "*PID controller", f"K_p = {D_['K_pv']:.2f} V/V", w=150, h=48); go(g, (326, 502), (404, 502)); g.summing(420, 502); sign(g, 394, 492, "+"); go(g, (436, 502), (560, 502)); g.text(354, 548, "V_ref", 14.5, "end", C, True); go(g, (360, 543), (420, 543), (420, 518)); sign(g, 436, 536, "+")
    box(g, 560, 408, "*÷ v_in", w=80, h=52); box(g, 560, 502, "*÷ v_in", w=80, h=52); g.term("v_in", 96, 630, net=S); go(g, (96, 630), (136, 630)); box(g, 136, 630, "*filter", "5 µs", w=76, h=48); go(g, (212, 630), (240, 630)); box(g, 240, 630, "*sample", "every 15.4 µs", w=110, h=48, f=SEN); go(g, (350, 630), (546, 630), (546, 424), (560, 424)); g.hop(546, 502, S, S); g.dot(546, 520, C); go(g, (546, 520), (560, 520))
    box(g, 560, 590, "*fixed m", "for tests, 3", w=90, h=48); g.block(690, 386, 56, 230, ["*choose", "1, 2, 3"], CTL); go(g, (640, 408), (690, 408)); go(g, (640, 502), (690, 502)); go(g, (650, 590), (690, 590)); g.wire(S, (746, 502), (806, 502)); g.term("m", 806, 502, "right", S); g.text(665, 398, "2", 14.5, color=C, bold=True); g.text(665, 492, "1", 14.5, color=C, bold=True); g.text(670, 580, "3", 14.5, color=C, bold=True)
    g.text(448, 682, "m = wanted output voltage / input voltage. In current mode m only chooses the leg that ends the pulse.", 13.5, color=NOTE); return g


def c66b():
    g = Sch(900, 520, "6.6 Trips and release [N6]"); g.zone(96, 8, 700, 504, "[N6]  Four faults, one latch; who may switch"); ends(g, "[N1, N2, N7]", "all topics", 0, 892)
    for k, (n, t) in enumerate((("v_out", f"*> {D_['V_bbov']:.0f} V"), ("i_L1", f"*> {D_['I_trip']:.0f} A"), ("i_L2", f"*> {D_['I_trip']:.0f} A"), ("FAULT_B", ""))): y = 74 + 46 * k; g.term(n, 96, y, net=S); go(g, (96, y), (140, y)) if t else None; box(g, 140, y, t, w=90, h=34) if t else None; z = 116 + 18 * k; go(g, (230 if t else 96, y), (250 + (0 if k in (0, 3) else 16), y), (250 + (0 if k in (0, 3) else 16), z), (292, z))
    g.or_(282, 143, 62, 78); go(g, (344, 143), (380, 143)); box(g, 380, 143, f"*delay {D_['n_trip']*D_['Ts']*1e9:.0f} ns", w=120, h=40, f=CTL); go(g, (500, 143), (540, 143)); g.block(540, 119, 110, 48, ["*latch", "stays at 1"], CTL); g.wire(S, (650, 143), (806, 143)); g.term("TRIP_DC", 806, 143, "right", S); g.dot(690, 143, C); g.text(740, 133, "stops all", 13.5, color=NOTE)
    go(g, (690, 143), (690, 222), (280, 222), (280, 254), (311, 254)); g.bubble(316, 254); g.and_(320, 282, 58, 88)
    for n, y, inv in (("AUX_OK", 282, 0), ("TRIP_ALL", 310, 1)): g.term(n, 96, y, net=S); go(g, (96, y), (311 if inv else 320, y)); g.bubble(316, y) if inv else None
    g.wire(S, (378, 282), (806, 282)); g.term("RUN", 806, 282, "right", S); g.dot(430, 282, C); g.text(620, 272, "the battery stage may work", 13.5, color=NOTE); go(g, (430, 282), (430, 346), (480, 346)); g.and_(480, 364, 58, 64); g.term("PG", 96, 364, net=S); go(g, (96, 364), (480, 364)); g.text(330, 387, "switched on by the user", 14, "end", NOTE); go(g, (340, 382), (480, 382)); g.wire(S, (538, 364), (806, 364)); g.term("EN", 806, 364, "right", S); g.dot(580, 364, C); g.text(690, 354, "the bench stage works", 13.5, color=NOTE)
    g.text(110, 455, "v_out measured", 14.5, "start", C, True); go(g, (226, 450), (262, 450)); box(g, 262, 450, f"*≥ {100*D_['k_pg']:.0f} % of the set point", w=190, h=40); go(g, (452, 450), (640, 450)); go(g, (580, 364), (580, 430), (640, 430)); g.and_(640, 440, 54, 48); g.wire(S, (694, 440), (806, 440)); g.term("OUT_OK", 806, 440, "right", S); return g


def c67():
    g = Sch(900, 760, "6.7 Charging and backup control [N7]"); g.zone(96, 8, 700, 744, "[N7]  Four wishes, the smallest one wins"); ends(g, "[N1, N2, N5]", "[N5]", 0, 892)
    rows = ((86, "v_pk", "+", f"V_cv = {D_['V_cv']:.1f} V", "*voltage loop (CV)", "u_cv"), (186, "v_in", "−", f"V_ups = {D_['V_ups']:.0f} V", "*bus loop (backup)", "u_bus"))
    for y, n, _, t, a, u in rows:
        cv = n == "v_pk"; g.term(n, 96, y, net=S); go(g, (96, y), (224, y)); g.summing(240, y); sign(g, 212, y - 10, "−" if cv else "+"); g.text(160, y + 48, t, 14.5, color=C, bold=True); go(g, (218, y + 43), (240, y + 43), (240, y + 16)); sign(g, 256, y + 34, "+" if cv else "−"); go(g, (256, y), (290, y)); box(g, 290, y, a, "PI, follows when it waits", w=184, h=48); go(g, (474, y), (560, y)); g.text(520, y - 9, u, 14.5, color=C, bold=True)
    g.term("v_out, i_out", 96, 282, net=S); g.term("P_oth", 96, 330, net=S); go(g, (96, 282), (136, 282)); box(g, 136, 282, "*bench power", f"/ {D_['eta_be']:.2f}", w=110, h=46); go(g, (246, 282), (290, 282)); go(g, (96, 330), (268, 330), (268, 302), (290, 302)); box(g, 290, 292, "*(1000 W − used) / v_pk", f"0 to {D_['P_chg']:.0f} W", w=184, h=50); go(g, (474, 292), (560, 292)); g.text(520, 283, "i_power", 14.5, color=C, bold=True)
    box(g, 290, 382, f"*charging current {D_['I_bcc']:.0f} A", "0 when the pack is full", w=184, h=48, f=CTL); go(g, (474, 382), (560, 382)); g.text(520, 373, "i_cc", 14.5, color=C, bold=True); g.text(236, 387, "FULL", 14.5, "end", C, True); go(g, (244, 382), (290, 382)); g.block(560, 62, 70, 344, ["*MIN", "the", "smallest", "wish", "counts"], CAL); go(g, (630, 234), (660, 234)); box(g, 660, 234, "*≥ −20 A", f"if v_pk > {D_['V_pklo']:.0f} V", w=124, h=48, f=CTL)
    go(g, (722, 258), (722, 452), (172, 452), (172, 500)); g.dot(722, 440, C); g.text(706, 344, "i_ref", 14.5, "end", C, True); g.wire(S, (722, 440), (806, 440)); g.term("i_ref", 806, 440, "right", S); g.text(440, 443, "plus: charge the pack.  minus: the pack feeds the bus", 13.5, color=NOTE)
    box(g, 136, 524, "*÷ q_B", "choke current", w=116, h=48); go(g, (252, 524), (300, 524)); g.summing(316, 524); sign(g, 290, 514, "+"); g.term("i_Lb", 96, 600, net=S); go(g, (96, 600), (316, 600), (316, 540)); sign(g, 332, 558, "−"); go(g, (332, 524), (370, 524)); box(g, 370, 524, "*PI, current loop", f"{D_['f_xi']/1e3:.1f} kHz crossover", w=160, h=48); go(g, (530, 524), (580, 524)); g.summing(596, 524); sign(g, 570, 514, "+"); g.text(540, 585, "v_pk", 14.5, "end", C, True); go(g, (546, 580), (596, 580), (596, 540)); sign(g, 612, 558, "+"); go(g, (612, 524), (660, 524)); box(g, 660, 524, "*÷ v_in, limit", "next sample", w=120, h=48, f=CTL); g.wire(S, (780, 524), (806, 524)); g.term("m_b", 806, 524, "right", S); g.term("q_B", 96, 524, net=S); go(g, (96, 524), (136, 524))
    for y, n, t in ((664, "i_Lb@2", f"*|i| > {D_['I_btr']:.0f} A"), (716, "v_pk@2", f"*> {D_['V_pkov']:.0f} V")): g.term(n, 96, y, net=S); go(g, (96, y), (140, y)); box(g, 140, y, t, w=110, h=36)
    go(g, (250, 664), (280, 664), (280, 678), (322, 678)); go(g, (250, 716), (280, 716), (280, 702), (322, 702)); g.or_(312, 690, 54, 48); g.wire(S, (366, 690), (420, 690)); g.term("FAULT_B", 420, 690, "right", S)
    g.text(570, 660, "BAT_OK", 14.5, "end", C, True); g.text(570, 687, "RUN", 14.5, "end", C, True); g.text(590, 729, "switched on", 14, "end", NOTE); go(g, (576, 655), (640, 655), (640, 670), (660, 670)); go(g, (576, 682), (640, 682), (640, 686), (660, 686)); go(g, (596, 724), (640, 724), (640, 704), (660, 704)); g.and_(660, 688, 54, 56); g.wire(S, (714, 688), (806, 688)); g.term("EN_B", 806, 688, "right", S); return g


def c67b():
    g = Sch(900, 360, "6.7 When is the pack full? [N7]"); g.zone(96, 8, 700, 344, "[N7]  The end of charging"); ends(g, "[N7]", "[N7], outside", 0, 892)
    g.term("u_cv, i_ref", 96, 84, net=S); go(g, (96, 84), (136, 84)); box(g, 136, 84, "*voltage loop works", "u_cv ≤ i_ref", w=160, h=48); g.term("i_pk", 96, 160, net=S); go(g, (96, 160), (136, 160)); box(g, 136, 160, f"*< {D_['I_end']:.0f} A", w=160, h=40); go(g, (296, 84), (320, 84), (320, 110), (346, 110)); go(g, (296, 160), (320, 160), (320, 134), (346, 134)); g.and_(346, 122, 54, 48)
    go(g, (400, 122), (440, 122)); box(g, 440, 122, f"*for {D_['t_full']*1e3:.1f} ms", "timer", w=110, h=48, f=CTL); go(g, (550, 122), (590, 122)); g.block(590, 98, 110, 130, [], CTL); g.text(653, 168, "latch", 14, bold=True); g.text(601, 127, "S", 14, bold=True); g.text(601, 211, "R", 14, bold=True); g.wire(S, (700, 122), (806, 122)); g.term("FULL", 806, 122, "right", S); g.dot(740, 122, C)
    g.term("v_pk", 96, 250, net=S); go(g, (96, 250), (136, 250)); box(g, 136, 250, f"*< {D_['V_re']:.1f} V", "start again", w=160, h=48); go(g, (296, 250), (560, 250), (560, 206), (590, 206)); go(g, (740, 122), (740, 300), (700, 300)); box(g, 440, 300, "*charging current = 0", "the voltage falls slowly", w=260, h=48); return g


def c69():
    g = Sch(1400, 760, "6.9 Topic 6 complete, between topic 5, the bench output and the battery"); T, G = 120, 330
    g.block(8, 96, 126, 260, ["*TOPIC 5", "48 V bus", "1000 W"], "#fdf6ee"); g.pin("T5.V", 134, T); g.pin("T5.S", 134, G); g.wire("OUT", (134, T), (400, T)); g.wire("SG", (134, G), (1240, G))
    g.block(320, 150, 170, 140, ["*[N1]  buck stage", "leg A, phase 1", f"L1 = {D_['L']*1e6:.0f} µH"], "#fdebd3"); g.pin("N1.V", 400, 150); g.wire("OUT", (400, T), (400, 150)); g.pin("N1.S", 400, 290); g.wire("SG", (400, 290), (400, G)); g.dot(400, G); g.pin("N1.L", 490, 200); g.pin("N1.I", 490, 250); g.wire("OUT", (490, 250), (540, 250), (540, 382), (560, 382)); g.hop(540, G, "SG", "OUT")
    g.block(760, 150, 180, 140, ["*[N2]  boost stage", "leg B, phase 1", f"C_OUT = {D_['C_out']*1e6:.0f} µF"], "#fdebd3"); g.pin("N2.L", 760, 200); g.wire("", (490, 200), (760, 200)); g.text(620, 190, "LX", 14.5, bold=True); g.pin("N2.S", 850, 290); g.wire("SG", (850, 290), (850, G)); g.dot(850, G); g.pin("N2.O", 940, 250); g.pin("N2.B", 940, 180); g.wire("BB", (940, 250), (980, 250), (980, 382), (800, 382)); g.hop(980, G, "SG", "BB")
    g.block(560, 356, 240, 76, ["*[N4]  phase 2, half a cycle later", "and the drivers of all gates"], "#fdebd3"); g.pin("N4.I", 560, 382); g.pin("N4.O", 800, 382); g.pin("N4.S", 680, 356); g.wire("SG", (680, 356), (680, G)); g.dot(680, G)
    g.block(1240, 150, 152, 190, ["*BENCH OUTPUT", "0 to 60 V", "20 A, 600 W"], "#fdf1ef"); g.pin("LB.V", 1240, 180); g.pin("LB.S", 1240, G); g.wire("BB", (940, 180), (1240, 180)); g.text(1090, 170, "VBB", 15, color=NET["BB"], bold=True)
    g.wire("OUT", (230, T), (230, 520), (320, 520)); g.dot(230, T); g.hop(230, G, "SG", "OUT"); g.wire("SG", (270, G), (270, 560), (320, 560)); g.dot(270, G); g.block(320, 490, 220, 100, ["*[N5]  battery stage", "four switches", f"L_B = {D_['L_b']*1e6:.0f} µH"], "#fdebd3"); g.pin("N5.V", 320, 520); g.pin("N5.S", 320, 560); g.pin("N5.P", 540, 520)
    g.block(1240, 480, 152, 130, ["*TOPIC 7", "battery pack", "16 LiFePO4 cells"], "#eef7f0"); g.pin("T7.P", 1240, 520); g.pin("T7.S", 1240, 580); g.wire("PK", (540, 520), (1240, 520)); g.text(1090, 510, "PACK", 15, color=NET["PK"], bold=True); g.wire("SG", (1160, G), (1160, 580), (1240, 580)); g.dot(1160, G); g.hop(1160, 520, "PK", "SG")
    g.text(320, 110, "VBUS48", 15, color=NET["OUT"], bold=True); g.text(190, 350, "SGND", 14, color=NET["SG"], bold=True)
    g.zone(150, 620, 940, 130, "", "#f3faf5", "#b9dcc3"); g.text(166, 642, "signals", 14.5, "start", "#267a3e", True)
    g.block(560, 656, 200, 74, ["*[N3]  modes", "clock, duty cycles, pulses"], CTL); g.block(840, 656, 220, 74, ["*[N6]  bench control", "voltage, current, trips"], CTL); g.block(250, 656, 200, 74, ["*[N7]  battery control", "charge, hold the bus"], CTL); go(g, (840, 680), (760, 680)); g.text(800, 670, "m, i_cmd", 13.5, color=C, bold=True); go(g, (640, 656), (640, 432)); g.hop(640, 520, "PK", S); g.text(630, 476, "w_A, w_B", 14, "end", C, True)
    go(g, (350, 656), (350, 590)); g.text(360, 609, "m_b", 14, "start", C, True); go(g, (560, 712), (500, 712), (500, 590)); g.text(510, 609, "theta_1", 14, "start", C, True)
    go(g, (1010, 180), (1010, 656)); g.dot(1010, 180); g.hop(1010, G, "SG", S); g.hop(1010, 520, "PK", S); g.text(1020, 476, "v_out, i_out", 14, "start", C, True); go(g, (1060, 693), (1130, 693)); g.term("TRIP_DC", 1130, 693, "right", S); g.text(1122, 724, "to topic 4, which stops everything", 14, "start", NOTE)
    go(g, (400, 590), (400, 656)); g.text(410, 609, "v_pk, i_Lb", 14, "start", C, True); s = g.svg; g.svg = lambda *a, **k: s(*a, **k).replace('viewBox="0 0 1400 760"', 'viewBox="0 84 1400 676"'); return g


# ---------------------------------------------------------------- comparison with the model
FILES = {c61: "N1_Buck_Stage", c62: "N2_Boost_Stage", c64: "N4_Sync_Multiphase", c65: "N5_Bidirectional_Battery"}
TR = {"I_Q4.1": "I_Q4.R2", "I_Q4.2": "I_Q4.L1"}


def real(p):
    """Pin of the drawing -> terminal of the model."""
    q = p.split("@")[0]
    if q in TR: return TR[q]
    return "S2PS_" + q[4:] + ".R1" if q.startswith("DRV_") else real_3(p)


def model_nets(module):
    raw = next(r for r in json.loads((HERE / "T06/equations_net.json").read_text(encoding="utf-8")) if r["module"] == module)
    ports = {b["name"] for b in raw["blocks"] if b["type"] == "PMIOPort"}
    return merge([{(x.rsplit(".", 1)[0] + ".PORT") if x.rsplit(".", 1)[0] in ports else x for x in net} for net in raw["nets"]])


LINK = {"T5.V": "UP_T01_T05_48V_Bus.VBUS48", "T5.S": "UP_T01_T05_48V_Bus.SGND", "LB.V": "DOWN_Bench_Output.VBB", "LB.S": "DOWN_Bench_Output.SGND", "T7.P": "DOWN_T07_Battery.PACK", "T7.S": "DOWN_T07_Battery.SGND", "N1.V": "N1_Buck_Stage.VBUS48", "N1.S": "N1_Buck_Stage.SGND", "N1.L": "N1_Buck_Stage.LX", "N1.I": "N1_Buck_Stage.VIN",
        "N2.L": "N2_Boost_Stage.LX", "N2.S": "N2_Boost_Stage.SGND", "N2.O": "N2_Boost_Stage.OUT2", "N2.B": "N2_Boost_Stage.VBB", "N4.I": "N4_Sync_Multiphase.VIN", "N4.O": "N4_Sync_Multiphase.OUT2", "N4.S": "N4_Sync_Multiphase.SGND", "N5.V": "N5_Bidirectional_Battery.VBUS48", "N5.S": "N5_Bidirectional_Battery.SGND", "N5.P": "N5_Bidirectional_Battery.PACK"}


def check():
    total = 0
    for f in FILES:
        g = f(); model = model_nets(FILES[f]); known = set().union(*model); have = {frozenset({real(p) for p in q} & known) for q in joined(g)} - {frozenset()}; pins = set().union(*have); have = {frozenset(q) for q in merge(have)}; need = {frozenset(q & pins) for q in model if q & pins}
        lost = {real(p) for q in joined(g) for p in q if "." in p or p.startswith("DRV_")} - known; assert not lost, (g.title, "not in the model", lost)
        assert need == have, (g.title, "only in drawing", have - need, "only in model", need - have); total += len(pins); print(f"{g.title}: {len(pins)} pins, connections equal to the model")
    for f in (c63, c66, c66b, c67, c67b): f().netlist()
    g = c69(); links = [set(q) for q in json.loads((HERE / "T06/links.json").read_text(encoding="utf-8"))]; known = set().union(*links); have = {frozenset({LINK[p] for p in q if p in LINK}) for q in joined(g)} - {frozenset()}; pins = set().union(*have); assert pins <= known, pins - known; have = {frozenset(q) for q in merge(have)}; need = {frozenset(q & pins) for q in merge(links) if q & pins}
    assert need == have, (g.title, "only in drawing", have - need, "only in model", need - have); total += len(pins); print(f"{g.title}: {len(pins)} connections between the modules equal to the model"); return total


ALL = (c60, c61, c62, c63, c64, c65, c66, c66b, c67, c67b, c69)
if __name__ == "__main__":
    import sys
    o = Path(sys.argv[1])
    for f in ALL: (o / f"{f.__name__}.svg").write_text(f().svg(), encoding="utf-8")
    if "check" in sys.argv: print(check(), "pins compared")
