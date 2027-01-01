"""The circuits of section 3 of topic 5, drawn with IEEE symbols. check() compares every electrical connection with the model.

The connections of the model come from T05/equations_net.json (inside the modules) and T05/links.json (between the modules), both written by export_equations.m.
"""
import json
from pathlib import Path
from ieee_symbols import Sch, NET, INK
from circuits_T01 import ends, merge
from circuits_T03 import go, sign, CTL, CAL, SEN, S, C, joined, real as real_3
from circuits_T04 import rs

HERE = Path(__file__).resolve().parent
I_ = json.loads((HERE / "T05/model_values.json").read_text(encoding="utf-8"))["Iso"]
NET.update(OUT="#c05a00", SG="#1f5fae")
NOTE, ISO = "#46525f", "#7a3e9d"


def winding(g, n, x, y, h, side, dot, k=6):
    """One winding of a transformer; dot: 1 = start of the winding at the top, 2 = at the bottom."""
    g.L_(n, x, y, h, True, side, k); g.raw(f'<circle cx="{x - 11*side}" cy="{y + 9 if dot == 1 else y + h - 9}" r="3.6" fill="{INK}"/>')


def core(g, x, y, h): g.path(f"M{x-3} {y} v{h} M{x+3} {y} v{h}", w=2.2)
def barrier(g, *p): g.path("M" + " M".join(f"{x} {a} V{b}" for x, a, b in p), ISO, 2.2, dash="9 6")
def gate(g, n, x, y, t): g.wire(S, (x - 40, y - 22), (x - 58, y - 22)); g.term(t, x - 58, y - 22, net=S)
def box(g, x, y, *t, w=100, h=44, f=CAL): g.block(x, y - h / 2, w, h, list(t), f)
def driver(g, x, y, t, n, w=34, h=32): g.amp(x, y, w, h); g.wire(S, (x + w, y), (806, y)); g.pin("DRV_" + n, x + w, y); g.term(t, 806, y, "right", S)


def c50():
    g = Sch(900, 340, "Key to the symbols"); g.zone(4, 4, 892, 332, ""); X = [56 + 98 * k for k in range(9)]
    def trafo(x): winding(g, "wp", x - 20, 30, 64, 1, 1, 4); winding(g, "ws", x + 20, 30, 64, -1, 2, 4); core(g, x, 32, 60)
    def latch(x): g.block(x - 36, 138, 72, 52, [], CTL); g.text(x + 8, 169, "latch", 14, bold=True); g.text(x - 25, 157, "S", 14, bold=True); g.text(x - 25, 183, "R", 14, bold=True)
    r1 = [("N-MOSFET", lambda x: g.fet("m", x + 4, 98)), ("diode", lambda x: g.D("i", x - 30, 62, 60, False)), ("transformer", trafo), ("choke", lambda x: g.L_("b", x - 32, 66, 64)), ("resistor", lambda x: g.R("r", x - 32, 62, 64)), ("capacitor", lambda x: g.C("d2", x, 30)), ("polarised", lambda x: g.C("d", x, 30, pol=True)), ("ammeter", lambda x: g.meter("k", x, 62, "A")), ("voltmeter", lambda x: g.meter("l", x, 62, "V", True))]
    r2 = [("link, closed", lambda x: g.link("a", x - 30, 166)), ("link, open", lambda x: g.link("a2", x - 30, 166, closed=False)), ("voltage source", lambda x: g.dep("v", x, 130, 200)), ("current source", lambda x: g.dep("j", x, 130, 200, "down")), ("driver", lambda x: (g.poly((x - 40, 166), (x + 42, 166)), g.amp(x - 26, 166, 50, 48))), ("AND gate", lambda x: (g.poly((x - 40, 156), (x - 24, 156)), g.poly((x - 40, 176), (x - 24, 176)), g.poly((x + 24, 166), (x + 40, 166)), g.and_(x - 24, 166, 48, 48))),
          ("OR gate", lambda x: (g.poly((x - 40, 156), (x - 20, 156)), g.poly((x - 40, 176), (x - 20, 176)), g.poly((x + 24, 166), (x + 40, 166)), g.or_(x - 24, 166, 48, 48))), ("inverted", lambda x: (g.poly((x - 40, 166), (x + 42, 166)), g.amp(x - 26, 166, 46, 44), g.bubble(x + 25, 166))), ("latch", latch)]
    r3 = [("summing point", lambda x: (g.summing(x, 270), g.poly((x - 40, 270), (x - 16, 270)), g.poly((x + 16, 270), (x + 40, 270)))), ("calculation", lambda x: g.block(x - 36, 248, 72, 44, ["*name"], CAL)), ("measuring", lambda x: g.block(x - 36, 248, 72, 44, ["*name"], SEN)), ("limit, timer", lambda x: g.block(x - 36, 248, 72, 44, ["*name"], CTL)), ("isolation", lambda x: barrier(g, (x, 236, 304))), ("common 0 V", lambda x: g.common(x, 254, "")),
          ("joint, crossing", lambda x: (g.poly((x - 40, 270), (x - 6, 270)), g.poly((x - 24, 248), (x - 24, 292)), g.dot(x - 24, 270), g.poly((x + 8, 270), (x + 17, 270)), g.poly((x + 24, 248), (x + 24, 292)), g.path(f"M{x+17} 270 a7 7 0 0 1 14 0 h9")))]
    for row, y in ((r1, 122), (r2, 224), (r3, 326)):
        for x, (t, f) in zip(X, row): f(x); g.text(x, y, t, 14)
    return g


def c51():
    g = Sch(900, 480, "5.1 Flyback converter for 12 V, power path [N1]"); g.zone(96, 8, 700, 464, "[N1]  Flyback converter: 400 V to 12 V, 2 A"); ends(g, "[N0]", "drivers, [N8]", 0, 892); T, B, D = 80, 440, 290
    g.wire("BUS", (96, T), (350, T)); g.wire("PGND", (96, B), (420, B)); [g.dot(*p) for p in ((200, T), (262, T), (262, 200), (350, 170), (350, D), (420, D), (284, D), (284, B))]
    g.wire("BUS", (200, T), (200, 110)); g.R("R_CL", 200, 110, 60, True); g.wire("", (200, 170), (200, 200), (262, 200)); g.wire("BUS", (262, T), (262, 110)); g.C("C_CL", 262, 110); g.wire("", (262, 170), (262, 210)); g.D("D_CL", 262, 270, 60); g.wire("", (262, 270), (262, D), (420, D))
    g.wire("BUS", (350, T), (350, 100)); g.L_("L_LA", 350, 100, 60, True); g.wire("", (350, 160), (350, 180)); g.wire("", (350, 170), (420, 170), (420, 180)); g.L_("L_A", 350, 180, 100, True, 1, 6); g.wire("", (350, 280), (350, D)); winding(g, "T_Ap", 420, 180, 100, 1, 1); g.wire("", (420, 280), (420, 295))
    g.fet("Q_A", 420, 365); gate(g, "Q_A", 420, 365, "g_QA@1"); g.wire("", (420, 365), (420, 370)); g.meter("I_QA", 420, 400, "A", True); g.wire("PGND", (420, 430), (420, B)); g.wire("", (284, D), (284, 342)); g.meter("V_QA", 284, 372, "V", True); g.wire("PGND", (284, 402), (284, B))
    g.name(186, 136, "R_CL", ["27 kΩ"], "end"); g.name(284, 136, "C_CL", ["10 nF"]); g.name(246, 246, "D_CL", anchor="end"); g.name(368, 126, "L_LA", ["7.5 µH"]); g.name(332, 226, "L_A", ["500 µH"], "end"); g.name(262, 377, "V_QA", anchor="end"); g.name(394, 420, "I_QA", anchor="end"); g.name(386, 316, "Q_A", anchor="end")
    core(g, 460, 182, 96); barrier(g, (460, 44, 174), (460, 288, 462)); winding(g, "T_As", 500, 180, 100, -1, 2); g.wire("", (500, 180), (500, 130), (520, 130)); g.D("D_A", 520, 130, 50, False); g.meter("I_DA", 600, 130, "A"); g.wire("OUT", (630, 130), (806, 130)); g.wire("SG", (500, 280), (500, 330), (806, 330)); g.name(520, 226, "T_A", ["48 : 6"])
    for x in (645, 700, 760): g.dot(x, 130); g.dot(x, 330)
    g.wire("OUT", (645, 130), (645, 200)); g.meter("V_12", 645, 230, "V", True); g.wire("SG", (645, 260), (645, 330)); g.wire("OUT", (700, 130), (700, 165)); g.C("C_A", 700, 165, pol=True); g.wire("SG", (700, 225), (700, 330)); g.wire("OUT", (760, 130), (760, 240)); g.R("R_A", 760, 240, 60, True); g.wire("SG", (760, 300), (760, 330))
    g.name(545, 106, "D_A", anchor="middle"); g.name(600, 168, "I_DA", anchor="middle"); g.name(622, 262, "V_12", anchor="end"); g.name(720, 198, "C_A"); g.text(720, 215, "1 mF", 13.5, "start", NOTE); g.name(746, 266, "R_A", ["6 Ω"], "end"); g.common(700, 330, "AGND", NET["SG"]); g.pin("AGND", 700, 330)
    g.term("LINK", 96, T, net="BUS"); g.term("LGND", 96, B, net="PGND"); g.term("12 V", 806, 130, "right", "OUT"); g.term("0 V", 806, 330, "right", "SG"); g.text(474, 458, "isolation: 400 V side left, output side right", 14, "start", ISO, True); return g


def c51b():
    g = Sch(900, 540, "5.1 Flyback converter, control [N1]"); g.zone(96, 8, 700, 524, "[N1]  Peak current control: one clock, one comparator, one slow loop"); ends(g, "[N0], 12 V", "Q_A, [N8]", 0, 892)
    g.term("v_link", 96, 70, net=S); go(g, (96, 70), (130, 70)); box(g, 130, 70, "*on > 100 V", "off < 90 V", w=120); go(g, (250, 70), (275, 70), (275, 84), (300, 84)); box(g, 130, 130, "*clock 65 kHz", "45 % window", w=120, f=CTL); go(g, (250, 130), (275, 130), (275, 116), (300, 116)); g.and_(300, 100)
    go(g, (354, 100), (560, 100)); g.dot(380, 100, C); go(g, (380, 100), (380, 270), (421, 270)); g.bubble(425, 270); rs(g, 430, 200, 90, 90, "over", 220, 270); go(g, (520, 245), (540, 245), (540, 124), (551, 124)); g.bubble(555, 124); g.and_(560, 112, 54, 48); go(g, (614, 112), (650, 112)); driver(g, 650, 112, "g_QA@2", "A", 42, 40)
    g.text(671, 148, "driver, 12 V", 13.5, color=NOTE); g.term("i_QA", 96, 220, net=S); go(g, (96, 220), (150, 220)); box(g, 150, 220, "*i_QA > i_cmd", w=110); go(g, (260, 220), (430, 220)); g.hop(380, 220, S, S)
    y = 380; g.term("v_12", 96, y, net=S); go(g, (96, y), (140, y)); g.dot(118, y, C); box(g, 140, y, f"*· {I_['k_a']:.3f}", "divider", w=80); go(g, (220, y), (239, y)); g.summing(255, y); sign(g, 232, y - 10, "−"); box(g, 195, 446, "*2.495 V, TL431", w=120, h=32, f=CTL); go(g, (255, 430), (255, 396)); sign(g, 272, 415, "+")
    go(g, (271, y), (292, y)); box(g, 292, y, "*P and I part", f"{I_['K_pa']:.2f} + {I_['K_ia']:.0f} / s", w=120, h=48); go(g, (412, y), (436, y)); box(g, 436, y, "*optocoupler", "10 kHz", w=106, h=48); go(g, (542, y), (566, y)); box(g, 566, y, "*· 1.88 A/V", w=96); go(g, (662, y), (692, y)); box(g, 692, y, "*smaller one", "≤ 1.7 A", w=96, h=48, f=CTL)
    box(g, 692, 452, "*soft start", "170 A/s", w=96, h=44, f=CTL); go(g, (740, 430), (740, 404)); go(g, (740, 356), (740, 312), (205, 312), (205, 242)); g.text(470, 302, "i_cmd, the peak current for the next cycles", 14.5, color=C, bold=True)
    go(g, (118, y), (118, 504), (150, 504)); box(g, 150, 504, "*on > 11 V", "off < 10 V", w=110); go(g, (260, 504), (806, 504)); g.term("AUX_OK", 806, 504, "right", S); return g


def c52():
    g = Sch(900, 590, "5.2 Two-switch forward converter [N2]"); g.zone(96, 8, 700, 574, "[N2]  Two-switch forward converter, primary side"); ends(g, "[N0], [N8]", "[N6], [N7]", 0, 892); T, B = 84, 390
    g.wire("BUS", (96, T), (460, T)); g.wire("PGND", (96, B), (460, B)); [g.dot(*p) for p in ((250, T), (250, 210), (250, B), (460, 250))]
    g.wire("BUS", (250, T), (250, 100)); g.fet("Q_F1", 250, 170); gate(g, "Q_F1", 250, 170, "g_F@1"); g.wire("", (250, 170), (250, 270)); g.D("D_F1", 250, 330, 60); g.wire("PGND", (250, 330), (250, B)); g.wire("BUS", (460, T), (460, 110)); g.D("D_F2", 460, 170, 60); g.wire("", (460, 170), (460, 280)); g.fet("Q_F2", 460, 350); gate(g, "Q_F2", 460, 350, "g_F@2"); g.wire("PGND", (460, 350), (460, B))
    g.wire("", (250, 210), (560, 210)); g.hop(460, 210, "", ""); g.link("J_F1", 560, 210); g.wire("", (620, 210), (806, 210)); g.wire("", (460, 250), (560, 250)); g.link("J_F2", 560, 250); g.wire("", (620, 250), (806, 250)); g.term("P1", 806, 210, "right", ""); g.term("P2", 806, 250, "right", ""); g.term("LINK", 96, T, net="BUS"); g.term("LGND", 96, B, net="PGND")
    g.name(290, 140, "Q_F1"); g.name(496, 300, "Q_F2"); g.name(234, 306, "D_F1", anchor="end"); g.name(478, 146, "D_F2"); g.name(590, 192, "J_F1", anchor="middle"); g.name(590, 280, "J_F2", anchor="middle"); g.arrow(680, 196, "r", "i_p")
    g.text(528, 330, "on: LINK, Q_F1, winding, Q_F2, LGND", 14, "start", NOTE); g.text(528, 350, "off: LGND, D_F1, winding, D_F2, LINK", 14, "start", NOTE); g.text(528, 370, "The core gives its energy back to the bus.", 14, "start", NOTE)
    g.term("theta", 96, 450, net=S); g.term("u", 96, 480, net=S); go(g, (96, 450), (150, 450)); go(g, (96, 480), (150, 480)); g.block(150, 434, 110, 62, ["*theta < u", "on-time"], CAL); go(g, (260, 465), (310, 465)); g.term("EN", 96, 540, net=S); go(g, (96, 540), (290, 540), (290, 497), (310, 497)); g.and_(310, 481); go(g, (364, 481), (410, 481)); box(g, 410, 481, "*dead time", "192 ns", w=100, h=48, f=CTL); go(g, (510, 481), (560, 481)); driver(g, 560, 481, "g_F@3", "F", 42, 40)
    g.text(581, 518, "driver, 12 V, for both", 13.5, color=NOTE); return g


def c53():
    g = Sch(900, 650, "5.3 Half bridge and full bridge [N3]"); g.zone(96, 8, 700, 634, "[N3]  One circuit for both: the links choose half or full bridge"); ends(g, "[N0], [N8]", "[N6], [N7]", 0, 892); T, B = 84, 400
    g.wire("BUS", (96, T), (590, T)); g.wire("PGND", (96, B), (590, B))
    for x, a, b in ((230, "Q_B1", "Q_B2"), (430, "Q_B3", "Q_B4")):
        g.dot(x, T); g.dot(x, B); g.wire("BUS", (x, T), (x, 110)); g.fet(a, x, 180); gate(g, a, x, 180, "g_" + a[2:] + "@1"); g.wire("", (x, 180), (x, 300)); g.fet(b, x, 370); gate(g, b, x, 370, "g_" + b[2:] + "@1"); g.wire("PGND", (x, 370), (x, B)); g.name(x + 38, 150, a); g.name(x + 38, 340, b)
    g.wire("BUS", (590, T), (590, 130)); g.C("C_S1", 590, 130); g.wire("", (590, 190), (590, 310)); g.C("C_S2", 590, 310); g.wire("PGND", (590, 370), (590, B)); g.name(612, 158, "C_S1", ["4.7 µF"]); g.name(612, 340, "C_S2", ["4.7 µF"])
    g.dot(230, 210); g.wire("", (230, 210), (660, 210)); g.hop(430, 210, "", ""); g.hop(590, 210, "", ""); g.link("J_B1", 660, 210); g.wire("", (720, 210), (806, 210)); g.dot(430, 288); g.wire("", (430, 288), (660, 288)); g.hop(590, 288, "", ""); g.link("J_B2", 660, 288); g.wire("", (720, 288), (806, 288)); g.dot(590, 249); g.wire("", (590, 249), (660, 249)); g.link("J_B3", 660, 249, closed=False); g.wire("", (720, 249), (752, 249), (752, 288)); g.dot(752, 288)
    g.name(724, 201, "J_B1"); g.name(724, 240, "J_B3"); g.name(690, 314, "J_B2", anchor="middle"); g.term("P1", 806, 210, "right", ""); g.term("P2", 806, 288, "right", ""); g.term("LINK", 96, T, net="BUS"); g.term("LGND", 96, B, net="PGND"); g.text(446, 430, "drawn: full bridge.  Half bridge: J_B3 closed, J_B2 open, Q_B3 and Q_B4 off", 14, color=NOTE)
    g.term("theta", 96, 466, net=S); g.term("u", 96, 490, net=S); go(g, (96, 466), (160, 466)); go(g, (96, 490), (160, 490)); g.dot(116, 466, C); g.dot(136, 490, C); go(g, (116, 466), (116, 546), (160, 546)); g.hop(136, 546, S, S); go(g, (136, 490), (136, 570), (160, 570)); g.hop(116, 490, S, S); g.block(160, 452, 134, 52, ["*theta < u / 2"], CAL); g.block(160, 532, 134, 52, ["*theta − ½ < u / 2"], CAL)
    g.term("EN", 96, 612, net=S); go(g, (96, 612), (324, 612), (324, 490), (350, 490)); g.dot(324, 570, C); go(g, (324, 570), (350, 570)); go(g, (294, 478), (310, 478), (310, 466), (350, 466)); go(g, (294, 558), (310, 558), (310, 546), (350, 546)); g.hop(324, 546, S, S)
    for y, n in ((478, "B1"), (558, "B2")): g.and_(350, y, 54, 48); go(g, (404, y), (440, y)); box(g, 440, y, "*dead time", "192 ns", w=100, h=48, f=CTL); go(g, (540, y), (580, y)); driver(g, 580, y, f"g_{n}@2", n, 42, 40)
    g.text(720, 502, "and Q_B4, if used", 13.5, color=NOTE); g.text(720, 582, "and Q_B3, if used", 13.5, color=NOTE); return g


def twogates(g, y, a, b, t, dead, yo=17):
    """From one phase signal to two gate signals that never overlap."""
    g.block(440, y - 34, 150, 68, [t, "never both on,", f"{dead} dead time"], CTL)
    for k, n in ((-yo, a), (yo, b)): go(g, (590, y + k), (630, y + k)); driver(g, 630, y + k, f"g_{n}@2", n, 30, 28)


def c54():
    g = Sch(900, 650, "5.4 Phase-shifted full bridge [N4]"); g.zone(96, 8, 700, 634, "[N4]  Every switch is on for half the cycle; the shift sets the power"); ends(g, "[N0], [N8]", "[N6], [N7]", 0, 892); T, B = 84, 400
    g.wire("BUS", (96, T), (520, T)); g.wire("PGND", (96, B), (688, B)); g.dot(220, T)
    for x, a, b in ((220, "Q_C1", "Q_C2"), (520, "Q_D1", "Q_D2")): g.dot(x, B); g.wire("BUS", (x, T), (x, 110)); g.fet(a, x, 180); gate(g, a, x, 180, "g_" + a[2:] + "@1"); g.wire("", (x, 180), (x, 300)); g.fet(b, x, 370); gate(g, b, x, 370, "g_" + b[2:] + "@1"); g.wire("PGND", (x, 370), (x, B)); g.name(x + 36, 138, a)
    g.name(184, 322, "Q_C2", anchor="end"); g.name(484, 322, "Q_D2", anchor="end"); [g.dot(*p) for p in ((220, 216), (292, 216), (376, 216), (292, B), (376, B), (520, 262), (604, 262), (688, 262), (604, B))]
    g.wire("", (220, 216), (404, 216)); g.L_("L_R4", 404, 216, 72); g.wire("", (476, 216), (716, 216)); g.hop(520, 216, "", ""); g.link("J_P1", 716, 216, 50); g.wire("", (766, 216), (806, 216)); g.wire("", (520, 262), (716, 262)); g.link("J_P2", 716, 262, 50); g.wire("", (766, 262), (806, 262))
    for x, c, v in ((292, "C_C", "V_C"), (604, "C_D", "V_D")): a = 216 if x == 292 else 262; g.wire("", (x, a), (x, 290)); g.C(c, x, 290); g.wire("PGND", (x, 350), (x, B)); g.wire("", (x + 84, a), (x + 84, 300)); g.meter(v, x + 84, 330, "V", True); g.wire("PGND", (x + 84, 360), (x + 84, B)); g.name(x + 20, 302, c); g.text(x + 20, 346, "1.5 nF", 14, "start", NOTE); g.name(x + 104, 312, v)
    g.name(440, 196, "L_R4", anchor="middle"); g.text(440, 238, "21 µH", 14, color=NOTE); g.name(741, 198, "J_P1", anchor="middle"); g.name(741, 290, "J_P2", anchor="middle"); g.arrow(610, 202, "r", "i_p"); g.term("P1", 806, 216, "right", ""); g.term("P2", 806, 262, "right", ""); g.term("LINK", 96, T, net="BUS"); g.term("LGND", 96, B, net="PGND")
    g.term("theta", 96, 470, net=S); go(g, (96, 470), (190, 470)); g.dot(150, 470, C); g.block(190, 448, 140, 44, ["*theta < ½", ], CAL); go(g, (330, 470), (440, 470)); go(g, (150, 470), (150, 550), (190, 550)); g.term("u", 96, 574, net=S); go(g, (96, 574), (190, 574)); g.block(190, 536, 140, 52, ["*(theta − u / 2) < ½"], CAL); go(g, (330, 562), (440, 562))
    g.term("EN", 96, 620, net=S); go(g, (96, 620), (400, 620), (400, 490), (440, 490)); g.dot(400, 582, C); go(g, (400, 582), (440, 582)); g.hop(400, 562, S, S); twogates(g, 470, "C1", "C2", "*leg C:", "288 ns"); twogates(g, 562, "D1", "D2", "*leg D:", "288 ns"); return g


def c55():
    g = Sch(900, 570, "5.5 LLC resonant converter, switched [N5]"); g.zone(96, 8, 700, 554, "[N5]  LLC converter: half bridge, L_R, C_R and the transformer"); ends(g, "[N0], [N8]", "[N6]", 0, 892); T, B, M, W = 84, 400, 216, 290
    g.wire("BUS", (96, T), (220, T)); g.wire("PGND", (96, B), (520, B)); [g.dot(*p) for p in ((220, M), (292, M), (376, M), (220, B), (292, B), (376, B), (452, B), (520, W))]
    g.wire("BUS", (220, T), (220, 110)); g.fet("Q_L1", 220, 180); gate(g, "Q_L1", 220, 180, "g_L1@1"); g.wire("", (220, 180), (220, 300)); g.fet("Q_L2", 220, 370); gate(g, "Q_L2", 220, 370, "g_L2@1"); g.wire("PGND", (220, 370), (220, B)); g.name(256, 138, "Q_L1"); g.name(184, 322, "Q_L2", anchor="end")
    g.wire("", (220, M), (440, M)); g.L_("L_R5", 440, M, 80); g.wire("", (520, M), (640, M)); g.link("J_L1", 640, M); g.wire("", (700, M), (806, M)); g.wire("", (292, M), (292, 290)); g.C("C_HB", 292, 290); g.wire("PGND", (292, 350), (292, B)); g.wire("", (376, M), (376, 300)); g.meter("V_HB", 376, 330, "V", True); g.wire("PGND", (376, 360), (376, B))
    g.wire("", (452, W), (640, W)); g.wire("", (452, W), (452, 305)); g.meter("V_CR", 452, 335, "V", True); g.wire("PGND", (452, 365), (452, B)); g.wire("", (520, W), (520, 306)); g.C("C_R", 520, 306); g.wire("PGND", (520, 366), (520, B)); g.link("J_L2", 640, W); g.wire("", (700, W), (806, W))
    g.name(312, 302, "C_HB"); g.text(312, 346, "1.5 nF", 14, "start", NOTE); g.name(396, 312, "V_HB"); g.name(472, 320, "V_CR"); g.name(542, 334, "C_R", [f"{I_['C_r']*1e9:.0f} nF"]); g.name(480, M - 20, "L_R5", anchor="middle"); g.text(480, M + 22, f"{I_['L_rx']*1e6:.1f} µH", 14, color=NOTE); g.name(670, M - 18, "J_L1", anchor="middle"); g.name(670, W + 26, "J_L2", anchor="middle")
    g.arrow(560, M - 14, "r", "i_p"); g.term("P1", 806, M, "right", ""); g.term("P2", 806, W, "right", ""); g.term("LINK", 96, T, net="BUS"); g.term("LGND", 96, B, net="PGND"); g.text(560, 256, "L_M and the leakage are in [N6]", 14, "start", NOTE)
    g.term("theta", 96, 470, net=S); go(g, (96, 470), (190, 470)); g.block(190, 448, 140, 44, ["*theta < ½"], CAL); go(g, (330, 470), (440, 470)); g.term("EN", 96, 530, net=S); go(g, (96, 530), (400, 530), (400, 492), (440, 492)); twogates(g, 478, "L1", "L2", "*half bridge:", "192 ns"); g.text(190, 514, "theta runs at the frequency f_sw", 14, "start", NOTE); return g


def c55b():
    g = Sch(900, 600, "5.5 LLC converter, averaged stage for long runs [N5]"); g.zone(96, 8, 700, 584, "[N5]  The same converter without switching: a source with the gain of the tank"); ends(g, "[N0], [N8]", "[N7]", 0, 892)
    g.term("f_sw", 96, 76, net=S); go(g, (96, 76), (140, 76)); box(g, 140, 76, "*x = f / f_r", "126.6 kHz", w=100, h=48); go(g, (240, 76), (290, 76)); g.dot(262, 76, C); box(g, 290, 76, "*1 + λ · (1 − 1 / x²)", "λ = 0.204", w=160, h=48); go(g, (450, 76), (620, 76), (620, 206)); go(g, (262, 76), (262, 150), (290, 150)); box(g, 290, 150, "*x − 1 / x", "never below 0", w=110, h=48); go(g, (400, 150), (430, 150)); box(g, 430, 150, "*· R_x · i_av", "R_x = 0.199 Ω", w=116, h=48)
    g.term("v_link", 96, 230, net=S); go(g, (96, 230), (140, 230)); g.dot(118, 230, C); box(g, 140, 230, "*/ (2 · n)", "n = 4", w=100, h=48); go(g, (240, 230), (472, 230)); g.summing(488, 230); go(g, (488, 174), (488, 214)); sign(g, 504, 202, "−"); sign(g, 462, 222, "+"); go(g, (504, 230), (596, 230)); g.block(596, 206, 48, 48, ["*÷"], CAL); go(g, (644, 230), (700, 230)); g.text(706, 235, "E, to E_AV", 14.5, "start", C, True); g.dot(672, 230, C)
    a, b = 330, 440; g.dep("E_AV", 160, a, b); g.wire("", (160, a), (210, a)); g.L_("L_E", 210, a, 80); g.wire("", (290, a), (330, a)); g.meter("I_AVO", 360, a, "A"); g.wire("", (390, a), (440, a)); g.D("D_AV", 440, a, 60, False); g.wire("OUT", (500, a), (806, a)); g.wire("SG", (160, b), (806, b)); g.term("OUT", 806, a, "right", "OUT"); g.term("SGND", 806, b, "right", "SG")
    g.name(192, 390, "E_AV"); g.name(250, a - 20, "L_E", anchor="middle"); g.text(250, a + 24, "2.1 µH, 27 mΩ", 14, color=NOTE); g.name(360, a + 38, "I_AVO", anchor="middle"); g.name(470, a - 20, "D_AV", anchor="middle"); [g.text(576, a + 40 + 18 * k, q, 14, "start", NOTE) for k, q in enumerate(("All resistances of the tank,", "the transformer and the", "rectifier are in L_E."))]
    c, d = 480, 570; g.wire("BUS", (96, c), (200, c)); g.dep("I_AV5", 200, c, d, "down"); g.wire("PGND", (96, d), (200, d)); g.term("LINK", 96, c, net="BUS"); g.term("LGND", 96, d, net="PGND"); g.name(236, 522, "I_AV5"); g.text(236, 540, "the same power as E_AV", 14, "start", NOTE); go(g, (672, 230), (672, 288), (556, 288), (556, 512)); g.hop(556, a, "OUT", S); g.hop(556, b, "SG", S); g.block(496, 512, 160, 46, ["*E · i_av / v_link"], CAL); go(g, (496, 535), (478, 535)); g.text(470, 540, "to I_AV5", 14, "end", C, True); return g


def c56():
    g = Sch(900, 600, "5.6 High-frequency transformer [N6]"); g.zone(96, 8, 700, 584, "[N6]  Transformer on an ETD 49 core, and its heat"); ends(g, "[N2] to [N5]", "[N7]", 0, 892); T, B = 90, 322
    g.wire("", (96, T), (114, T)); g.meter("I_P", 144, T, "A"); g.wire("", (174, T), (190, T)); g.L_("L_LK", 190, T, 70); g.wire("", (260, T), (500, T), (500, 124)); g.wire("", (96, B), (500, B)); [g.dot(x, y) for x in (300, 370, 436) for y in (T, B)]
    g.wire("", (300, T), (300, 126)); g.L_("L_M", 300, 126, 80, True); g.wire("", (300, 206), (300, 232)); g.meter("I_M", 300, 262, "A", True); g.wire("", (300, 292), (300, B)); g.wire("", (370, T), (370, 170)); g.R("R_C", 370, 170, 60, True); g.wire("", (370, 230), (370, B)); g.wire("", (436, T), (436, 170)); g.meter("V_M", 436, 200, "V", True); g.wire("", (436, 230), (436, B))
    winding(g, "T_Ap", 500, 124, 164, 1, 1, 8); g.wire("", (500, 288), (500, B)); core(g, 540, 126, 160); barrier(g, (540, 44, 118), (540, 294, 350)); winding(g, "T_As", 580, 116, 80, -1, 2, 4); winding(g, "T_Bs", 580, 216, 80, -1, 2, 4); g.wire("OUT", (580, 196), (580, 216)); g.dot(580, 206); g.wire("OUT", (580, 206), (806, 206)); g.wire("", (580, 116), (580, T), (640, T)); g.R("R_SA", 640, T, 60); g.wire("", (700, T), (806, T)); g.wire("", (580, 296), (580, B), (640, B)); g.R("R_SB", 640, B, 60); g.wire("", (700, B), (806, B))
    g.name(144, T + 38, "I_P", anchor="middle"); g.name(225, T - 20, "L_LK", anchor="middle"); g.text(225, T + 24, "3 µH", 14, color=NOTE); g.name(284, 162, "L_M", ["66 µH"], "end"); g.name(276, 267, "I_M", anchor="end"); g.name(384, 250, "R_C"); g.name(458, 250, "V_M"); g.name(600, 150, "T_A", ["16 : 4"]); g.name(600, 250, "T_B", ["16 : 4"]); g.name(670, T - 18, "R_SA", anchor="middle"); g.name(670, B + 28, "R_SB", anchor="middle"); g.text(742, T + 24, "2 mΩ", 14, color=NOTE)
    for n, y, s, c in (("P1", T, "left", ""), ("P2", B, "left", ""), ("A", T, "right", ""), ("CT", 206, "right", "OUT"), ("B", B, "right", "")): g.term(n, 96 if s == "left" else 806, y, s, c)
    y = 400; g.term("i_p", 96, y, net=S); go(g, (96, y), (140, y)); box(g, 140, y, "*i² · R_p", w=90, h=40); go(g, (230, y), (270, y), (270, 417)); g.term("i_A, i_B", 96, 460, net=S); go(g, (96, 460), (140, 460)); box(g, 140, 460, "*i² · R_s", w=90, h=40); go(g, (230, 460), (270, 460), (270, 449)); g.summing(270, 433); go(g, (286, 433), (330, 433)); box(g, 330, 433, "*average", w=90, h=40, f=SEN); go(g, (420, 433), (650, 433), (650, 462)); g.text(530, 424, "P_cu, copper loss", 14.5, color=C, bold=True)
    z = 540; g.term("v_m", 96, z, net=S); go(g, (96, z), (140, z)); box(g, 140, z, "*average |v|", w=100, h=40, f=SEN); go(g, (240, z), (268, z)); box(g, 268, z, "*/ (4 · N_p · A_e · f)", "= B, flux density", w=164, h=48); go(g, (432, z), (456, z)); box(g, 456, z, "*core loss", f"f^{I_['al']:.2f} · B^{I_['be']:.2f}", w=120, h=48); go(g, (576, z), (650, z), (650, 494)); g.summing(650, 478); go(g, (666, 478), (688, 478)); box(g, 688, 478, "*· 11 K/W", "+ 50 °C", w=86, h=48); go(g, (774, 478), (806, 478)); g.term("T_transf", 806, 478, "right", S); return g


def c57():
    g = Sch(900, 480, "5.7 Synchronous rectifier and output, power path [N7]"); g.zone(96, 8, 700, 464, "[N7]  Two MOSFETs as rectifiers, output filter, path to the 48 V bus"); ends(g, "[N6]", "topic 6", 0, 892); T, B = 110, 420
    g.wire("OUT", (96, T), (480, T)); g.wire("SG", (210, B), (806, B)); g.wire("", (96, 250), (268, 250)); g.dot(210, 250); g.wire("", (210, 250), (210, 262)); g.fet("Q_SA", 210, 332); gate(g, "Q_SA", 210, 332, "g_SA"); g.wire("", (210, 332), (210, 336)); g.meter("I_SA", 210, 366, "A", True); g.wire("SG", (210, 396), (210, B))
    g.wire("", (268, 250), (268, 300)); g.meter("V_SA", 268, 330, "V", True); g.wire("SG", (268, 360), (268, B)); g.dot(268, B); g.wire("", (96, 200), (290, 200)); g.link("J_S1", 290, 200); g.wire("", (350, 200), (410, 200)); g.dot(410, T); g.wire("OUT", (410, T), (410, 122)); g.link("J_S2", 410, 122, 60, True, False); g.wire("", (410, 182), (410, 262)); g.dot(410, 200); g.dot(410, 240)
    g.fet("Q_SB", 410, 332); gate(g, "Q_SB", 410, 332, "g_SB"); g.wire("", (410, 332), (410, 336)); g.meter("I_SB", 410, 366, "A", True); g.wire("SG", (410, 396), (410, B)); g.dot(410, B); g.wire("", (410, 240), (470, 240), (470, 300)); g.meter("V_SB", 470, 330, "V", True); g.wire("SG", (470, 360), (470, B)); g.dot(470, B)
    g.wire("OUT", (480, T), (490, T)); g.dot(480, T); g.L_("L_O", 490, T, 70); g.wire("OUT", (560, T), (576, T)); g.dot(568, T); g.wire("OUT", (480, T), (480, 66), (490, 66)); g.link("J_LO", 490, 66, 70, closed=False); g.wire("OUT", (560, 66), (568, 66), (568, T)); g.meter("I_LO", 606, T, "A"); g.wire("OUT", (636, T), (684, T)); g.dot(650, T); g.R("R_PATH", 684, T, 56); g.meter("I_O5", 770, T, "A"); g.wire("OUT", (800, T), (806, T))
    g.wire("OUT", (650, T), (650, 200)); g.dot(650, 156); g.wire("OUT", (650, 156), (570, 156), (570, 220)); g.meter("V_O5", 570, 250, "V", True); g.wire("SG", (570, 280), (570, B)); g.dot(570, B); g.C("C_O", 650, 200, pol=True); g.wire("SG", (650, 260), (650, B)); g.dot(650, B); g.wire("OUT", (650, 156), (720, 156)); g.term("AV", 720, 156, "right", "OUT"); g.text(720, 184, "averaged stage", 13.5, color=NOTE)
    g.common(650, B, "SGND", NET["SG"], "right"); g.pin("SGND_ref", 650, B); g.name(176, 290, "Q_SA", anchor="end"); g.name(184, 392, "I_SA", anchor="end"); g.name(291, 335, "V_SA"); g.name(320, 182, "J_S1", anchor="middle"); g.name(428, 148, "J_S2"); g.name(376, 290, "Q_SB", anchor="end"); g.name(384, 392, "I_SB", anchor="end"); g.name(493, 335, "V_SB"); g.name(472, 62, "J_LO", anchor="end"); g.name(525, T + 24, "L_O", anchor="middle"); g.name(606, T - 26, "I_LO", anchor="middle"); g.name(712, T - 20, "R_PATH", anchor="middle"); g.text(712, T + 24, "10 mΩ", 14, color=NOTE); g.name(770, T - 26, "I_O5", anchor="middle"); g.name(593, 255, "V_O5"); g.name(672, 234, "C_O", ["2200 µF"])
    for n, y, s, c in (("CT", T, "left", "OUT"), ("B", 200, "left", ""), ("A", 250, "left", ""), ("VBUS48", T, "right", "OUT"), ("SGND", B, "right", "SG")): g.term(n, 96 if s == "left" else 806, y, s, c)
    return g


def c57b():
    g = Sch(900, 500, "5.7 Synchronous rectifier, gate logic [N7]"); g.zone(96, 8, 700, 484, "[N7]  When may the MOSFET conduct? The same logic for Q_SA and Q_SB"); ends(g, "V_SA, V_SB", "Q_SA, Q_SB", 0, 892); y = 120
    g.term("v_SD", 96, y, net=S); go(g, (96, y), (136, y)); g.dot(114, y, C); box(g, 136, y, "*on > 240 mV", "off < 9 mV", w=116, h=48); go(g, (252, y), (430, y)); g.dot(276, y, C); go(g, (276, y), (276, 176), (300, 176)); box(g, 300, 176, "*delay 80 ns", w=100, h=36, f=CTL); go(g, (400, 176), (415, 176), (415, 144), (430, 144)); g.and_(430, 132, 54, 48); go(g, (484, 132), (500, 132), (500, 144), (530, 144)); g.or_(520, 132, 54, 48)
    go(g, (574, 132), (594, 132), (594, 124), (640, 124)); g.and_(640, 144); go(g, (694, 144), (730, 144)); g.dot(712, 144, C); g.amp(730, 144, 40, 38); go(g, (770, 144), (806, 144)); g.term("g_SA, g_SB", 806, 144, "right", S); go(g, (712, 144), (712, 72), (680, 72)); box(g, 556, 72, "*375 ns on at least", w=124, h=36, f=CTL); go(g, (556, 72), (510, 72), (510, 120), (530, 120))
    go(g, (114, y), (114, 282), (136, 282)); box(g, 136, 282, "*< −0.5 V", "it blocks now", w=116, h=48); go(g, (252, 282), (430, 282)); rs(g, 430, 262, 110, 90, "armed", 282, 332); go(g, (540, 307), (606, 307), (606, 144), (640, 144)); go(g, (712, 144), (712, 392), (600, 392)); box(g, 460, 392, "*the gate goes off", w=140, h=36); go(g, (460, 392), (400, 392), (400, 332), (430, 332)); g.text(286, 330, "one pulse per cycle only", 14, color=NOTE)
    g.term("W2 … W5", 96, 452, net=S); go(g, (96, 452), (136, 452)); box(g, 136, 452, "*stage in use", "may conduct now", w=130, h=48); go(g, (266, 452), (656, 452), (656, 240), (624, 240), (624, 164), (640, 164)); g.hop(656, 392, S, S); return g


def c58():
    g = Sch(900, 800, "5.8 Isolated feedback, oscillator and protection [N8]"); g.zone(96, 8, 700, 784, "[N8]  Measuring, control, isolation, oscillator and trips"); ends(g, "[N7], [N6]", "[N2] to [N5]", 0, 892); y = 84
    g.term("v_o48", 96, y, net=S); go(g, (96, y), (132, y)); g.dot(112, y, C); X = [(132, 84, "*R-C", "10 µs", CAL), (240, 84, "*divider", "1 / 32", CAL), (348, 110, "*12 bit", "every 15.4 µs", SEN), (482, 74, "*· 32", "", CAL)]
    for (x, w, a, b, f), nx in zip(X, (240, 348, 482, 594)): box(g, x, y, *([a, b] if b else [a]), w=w, h=48, f=f); go(g, (x + w, y), (nx, y))
    g.summing(610, y); sign(g, 586, y - 10, "−"); box(g, 540, 150, "*soft start: 0 to 48 V in 20 ms", w=226, h=34, f=CTL); go(g, (610, 133), (610, 100)); sign(g, 626, 122, "+"); go(g, (626, y), (770, y), (770, 196), (124, 196), (124, 340), (140, 340)); g.text(700, y - 9, "error e", 14.5, color=C, bold=True)
    for k, (t, s) in enumerate((("*P part", "K_p"), ("*I part", "K_i / s, with limits"), ("*D part", "only in modes 2 to 5"))): q = 240 + 50 * k; go(g, (124, q), (140, q)); box(g, 140, q, t, s, w=150, h=42); go(g, (290, q), (340, q) if k == 1 else (324, q), *([] if k == 1 else [(324, 290 - 12 if k == 0 else 302), (344, 282 if k == 0 else 298)]), head=k == 1)
    g.dot(124, 240, C); g.dot(124, 290, C); g.summing(356, 290); go(g, (372, 290), (400, 290)); box(g, 400, 290, "*limit", "0 to u_max", w=90, h=48, f=CTL); go(g, (490, 290), (516, 290)); g.dot(516, 290, C); go(g, (516, 290), (516, 250), (548, 250)); go(g, (516, 290), (516, 330), (548, 330)); g.block(548, 226, 128, 48, ["*digital isolator", "11 ns"], "#f3ebf8"); g.block(548, 306, 128, 48, ["*optocoupler", "10 kHz, CTR"], "#f3ebf8"); go(g, (676, 250), (696, 250)); go(g, (676, 330), (696, 330)); g.block(696, 226, 48, 128, ["*one", "of the", "two"], CTL)
    g.text(612, 218, "isolation", 14, color=ISO, bold=True)
    go(g, (744, 290), (806, 290)); g.term("u", 806, 290, "right", S); g.dot(770, 290, C); go(g, (770, 290), (770, 408), (124, 408), (124, 458), (140, 458)); box(g, 140, 458, "*250 kHz − u · 150 kHz", "LLC converter", w=180, h=48); go(g, (320, 458), (360, 458)); box(g, 360, 458, "*choose", "or fixed 100 kHz", w=130, h=48, f=CTL); go(g, (490, 458), (560, 458)); g.dot(526, 458, C); box(g, 560, 458, "*add f · T_s, wrap at 1", "phase of the cycle", w=176, h=48); go(g, (736, 458), (806, 458)); g.term("theta", 806, 458, "right", S); go(g, (526, 458), (526, 504), (806, 504)); g.term("f_sw", 806, 504, "right", S)
    go(g, (112, y), (112, 560), (140, 560)); box(g, 140, 560, "*> 62 V", w=90, h=36); g.term("i_p", 96, 604, net=S); go(g, (96, 604), (140, 604)); box(g, 140, 604, f"*|i| > {I_['I_ocp'][0]:.0f} A", w=90, h=36); go(g, (230, 560), (262, 560), (262, 570), (286, 570)); go(g, (230, 604), (262, 604), (262, 594), (286, 594)); g.or_(276, 582, 54, 48); go(g, (330, 582), (356, 582)); box(g, 356, 582, "*delay 500 ns", w=110, h=36, f=CTL); go(g, (466, 582), (496, 582)); g.block(496, 560, 104, 44, ["*latch", "stays at 1"], CTL); go(g, (600, 582), (806, 582)); g.term("TRIP_ISO", 806, 582, "right", S); g.dot(624, 582, C)
    go(g, (624, 582), (624, 634), (651, 634)); g.bubble(656, 634); g.and_(660, 664, 54, 84); go(g, (714, 664), (806, 664)); g.term("EN", 806, 664, "right", S)
    for n, q, inv in (("AUX_OK", 654, 0), ("BUS_OK", 676, 0), ("TRIP_ALL", 698, 1)): g.term(n, 96, q, net=S); go(g, (96, q), (651 if inv else 660, q)); g.bubble(656, q) if inv else None
    g.term("v_48", 96, 752, net=S); go(g, (96, 752), (140, 752)); box(g, 140, 752, "*on > 44 V, off < 40 V", w=180, h=40); go(g, (320, 752), (396, 752)); g.and_(396, 740, 54, 48); g.text(380, 731, "EN", 14.5, "end", C, True); go(g, (384, 728), (396, 728)); go(g, (450, 740), (806, 740)); g.term("PG", 806, 740, "right", S); g.text(620, 730, "power good: topic 6 may take its current", 14, color=NOTE); return g


def c59():
    g = Sch(1400, 800, "5.9 Topic 5 complete, between topic 4 and topic 6"); K, G, P, Q = 306, 332, 676, 704
    g.block(8, 84, 110, 330, ["*TOPIC 4", "400 V bus", "350 to 430 V"], "#fdf6ee"); g.pin("T4.B", 118, 120); g.pin("T4.P", 118, 380); g.block(160, 84, 96, 330, ["*[N0]", "link,", "sensors"], SEN); g.pin("N0.B", 160, 120); g.pin("N0.P", 160, 380); g.pin("N0.L", 256, 120); g.pin("N0.G", 256, 380); g.wire("BUS", (118, 120), (160, 120)); g.wire("PGND", (118, 380), (160, 380)); g.wire("BUS", (256, 120), (K, 120)); g.wire("PGND", (256, 380), (G, 380))
    R = (("N5", 84, ["*[N5]  LLC converter", "100 to 250 kHz, chosen"], "#fdebd3"), ("N2", 164, ["*[N2]  two-switch forward", "100 kHz"], "#eef1f6"), ("N3", 244, ["*[N3]  half or full bridge", "100 kHz"], "#eef1f6"), ("N4", 324, ["*[N4]  phase-shifted bridge", "100 kHz, switches at 0 V"], "#eef1f6"), ("N1", 420, ["*[N1]  flyback, 24 W", "starts at 100 V"], "#fdebd3"))
    g.wire("BUS", (K, 104), (K, 438)); g.wire("PGND", (G, 130), (G, 464)); g.dot(K, 120); g.dot(G, 380); g.wire("", (P, 104), (P, 344)); g.wire("", (Q, 130), (Q, 370))
    for n, y, t, f in R:
        g.block(390, y, 232, 64, t, f); a, b = y + (20 if n != "N1" else 18), y + (46 if n != "N1" else 44); g.pin(n + ".L", 390, a); g.pin(n + ".G", 390, b); g.wire("BUS", (K, a), (390, a)); g.hop(G, a, "BUS", "PGND") if a > 130 else None; g.wire("PGND", (G, b), (390, b)); g.dot(K, a) if n not in ("N5", "N1") else None; g.dot(G, b) if n not in ("N5", "N1") else None
        if n == "N1": continue
        g.pin(n + ".1", 622, a); g.pin(n + ".2", 622, b); g.wire("", (622, a), (P, a)); g.wire("", (622, b), (Q, b)); g.hop(P, b, "", "") if n != "N4" else None
        if n != "N5": g.dot(P, a); g.dot(Q, b)
    g.text(506, 72, "one of these four works, chosen with Iso.mode", 14.5, color=NOTE, bold=True); g.block(760, 164, 150, 160, ["*[N6]", "transformer", "ETD 49 core", "16 : 4 : 4"], "#fdebd3"); g.pin("N6.1", 760, 236); g.pin("N6.2", 760, 306); g.wire("", (P, 236), (760, 236)); g.dot(P, 236); g.hop(Q, 236, "", ""); g.wire("", (Q, 306), (760, 306)); g.dot(Q, 306)
    g.block(980, 164, 180, 150, ["*[N7]", "synchronous rectifier", "choke, C_O", "2200 µF"], "#fdebd3")
    for n, y, c in (("A", 190, ""), ("C", 238, "OUT"), ("B", 288, "")): g.pin("N6." + n, 910, y); g.pin("N7." + n, 980, y); g.wire(c, (910, y), (980, y)); g.text(945, y - 8, {"A": "A", "C": "CT", "B": "B"}[n], 14.5, bold=True)
    g.block(1250, 164, 142, 150, ["*TOPIC 6", "48 V bus,", "buck and boost"], "#fdf1ef"); g.pin("N7.V", 1160, 200); g.pin("N7.S", 1160, 280); g.pin("T6.V", 1250, 200); g.pin("T6.S", 1250, 280); g.wire("OUT", (1160, 200), (1250, 200)); g.wire("SG", (1160, 280), (1250, 280)); g.text(1194, 188, "48 V", 15, color=NET["OUT"], bold=True); g.text(1194, 304, "SGND", 14, color=NET["SG"], bold=True)
    g.line([(622, 452), (1030, 452)], NET["OUT"], 2.5, head=False); g.term("12 V", 1030, 452, "right", "OUT")
    barrier(g, (835, 40, 156), (835, 330, 560), (835, 690, 780)); g.text(850, 60, "isolation", 15, "start", ISO, True); g.text(848, 440, "12 V, 2 A for the gate drivers, the controller and the fans", 14.5, "start", NET["OUT"], True)
    g.zone(150, 500, 1242, 290, "", "#f3faf5", "#b9dcc3", "#267a3e"); g.text(168, 524, "[N8]  Isolated feedback and protection", 15, "start", "#267a3e", True); y = 560
    g.block(1150, y, 190, 72, ["*measuring", "divider, 12 bit"], SEN); g.block(930, y, 180, 72, ["*controller", "48 V, 900 Hz crossover"], CTL); g.block(745, y, 145, 72, ["*isolator", "11 ns"], "#f3ebf8"); g.block(470, y, 220, 72, ["*oscillator", "u sets frequency or on-time"], CTL); go(g, (1230, 200), (1230, y)); g.dot(1230, 200); g.hop(1230, 280, "SG", S); go(g, (1150, y + 36), (1110, y + 36)); go(g, (930, y + 36), (890, y + 36)); go(g, (745, y + 36), (690, y + 36)); g.text(717, y + 26, "u", 15, color=C, bold=True)
    go(g, (470, y + 36), (400, y + 36)); g.term("theta, u, f_sw", 400, y + 36, net=S); g.text(284, y + 41, "to the stage in use", 14, "end", NOTE)
    g.block(470, 690, 220, 72, ["*protection", "62 V, 16 A, 500 ns, latch"], CTL); g.block(930, 690, 180, 72, ["*power good", "44 V on, 40 V off"], CTL); go(g, (580, 690), (580, y + 72)); g.text(590, 668, "EN", 14.5, "start", C, True); go(g, (1240, y + 72), (1240, 726), (1110, 726)); go(g, (1020, 762), (1020, 776), (1366, 776), (1366, 314)); g.text(1356, 480, "PG", 14.5, "end", C, True)
    for n, yy, t in (("AUX_OK", 704, "from [N1]"), ("BUS_OK", 728, "from topic 4"), ("TRIP_ALL", 752, "from topic 4")): g.term(n, 400, yy, net=S); go(g, (400, yy), (470, yy)); g.text(310, yy + 5, t, 14, "end", NOTE)
    go(g, (690, 726), (730, 726)); g.term("TRIP_ISO", 730, 726, "right", S); return g


# ---------------------------------------------------------------- comparison with the model
FILES = {c51: "N1_Flyback", c51b: "N1_Flyback", c52: "N2_Two_Switch_Forward", c53: "N3_Half_Full_Bridge", c54: "N4_Phase_Shift_Bridge", c55: "N5_LLC_Resonant", c55b: "N5_LLC_Resonant", c56: "N6_HF_Transformer", c57: "N7_Synchronous_Rectifier"}
TR = {"T_Ap.1": "T_A.L1", "T_Ap.2": "T_A.L2", "T_As.1": "T_A.R2", "T_As.2": "T_A.R1", "T_Bs.1": "T_B.R2", "T_Bs.2": "T_B.R1", "AGND": "AGND.L1", "SGND_ref": "SGND_ref.L1", "V_SA.1": "V_SA.R2", "V_SA.2": "V_SA.L1", "V_SB.1": "V_SB.R2", "V_SB.2": "V_SB.L1", "I_SA.1": "I_SA.R2", "I_SA.2": "I_SA.L1", "I_SB.1": "I_SB.R2", "I_SB.2": "I_SB.L1",
      "I_AV5.1": "I_AV5.R2", "I_AV5.2": "I_AV5.L1", "E_AV.1": "E_AV.L1", "E_AV.2": "E_AV.R2", "C_CL.1": "C_CL.R1", "C_CL.2": "C_CL.L1", "DRV_A": "S2PS_gA.R1", "DRV_F": "S2PS_gF.R1"}


def real(p):
    """Pin of the drawing -> terminal of the model."""
    q = p.split("@")[0]
    if q in TR: return TR[q]
    return "S2PS_g" + q[4:] + ".R1" if q.startswith("DRV_") else real_3(p)


def model_nets(module):
    raw = next(r for r in json.loads((HERE / "T05/equations_net.json").read_text(encoding="utf-8")) if r["module"] == module)
    ports = {b["name"] for b in raw["blocks"] if b["type"] == "PMIOPort"}
    return merge([{(x.rsplit(".", 1)[0] + ".PORT") if x.rsplit(".", 1)[0] in ports else x for x in net} for net in raw["nets"]])


_N = {"N0": "N0_Bus_Link", "N1": "N1_Flyback", "N2": "N2_Two_Switch_Forward", "N3": "N3_Half_Full_Bridge", "N4": "N4_Phase_Shift_Bridge", "N5": "N5_LLC_Resonant", "N6": "N6_HF_Transformer", "N7": "N7_Synchronous_Rectifier"}
LINK = {"T4.B": "T04_High_Voltage_Bus.BUS_LLC", "T4.P": "T04_High_Voltage_Bus.PGND", "T6.V": "DOWN_T06_48V_Bus.VBUS48", "T6.S": "DOWN_T06_48V_Bus.SGND", "N0.B": "N0_Bus_Link.BUS", "N0.P": "N0_Bus_Link.PGND", **{f"{n}.{a}": f"{_N[n]}.{b}" for n in _N for a, b in (("L", "LINK"), ("G", "LGND"), ("1", "P1"), ("2", "P2"), ("A", "A"), ("C", "CT"), ("B", "B"), ("V", "VBUS48"), ("S", "SGND")) if (n, a) != ("N0", "B")}}


def check():
    total = 0
    for f in FILES:
        g = f(); model = model_nets(FILES[f]); known = set().union(*model); have = {frozenset({real(p) for p in q} & known) for q in joined(g)} - {frozenset()}; pins = set().union(*have); have = {frozenset(q) for q in merge(have)}; need = {frozenset(q & pins) for q in model if q & pins}
        lost = {real(p) for q in joined(g) for p in q if "." in p or p.startswith("DRV_")} - known; assert not lost, (g.title, "not in the model", lost)
        assert need == have, (g.title, "only in drawing", have - need, "only in model", need - have); total += len(pins); print(f"{g.title}: {len(pins)} pins, connections equal to the model")
    for f in (c57b, c58): f().netlist()
    g = c59(); links = [set(q) for q in json.loads((HERE / "T05/links.json").read_text(encoding="utf-8"))]; known = set().union(*links); have = {frozenset({LINK[p] for p in q if p in LINK}) for q in joined(g)} - {frozenset()}; pins = set().union(*have); assert pins <= known, pins - known; have = {frozenset(q) for q in merge(have)}; need = {frozenset(q & pins) for q in merge(links) if q & pins}
    assert need == have, (g.title, "only in drawing", have - need, "only in model", need - have); total += len(pins); print(f"{g.title}: {len(pins)} connections between the modules equal to the model"); return total


ALL = (c50, c51, c51b, c52, c53, c54, c55, c55b, c56, c57, c57b, c58, c59)
if __name__ == "__main__":
    import sys
    o = Path(sys.argv[1])
    for f in ALL: (o / f"{f.__name__}.svg").write_text(f().svg(), encoding="utf-8")
    if "check" in sys.argv: print(check(), "pins compared")
