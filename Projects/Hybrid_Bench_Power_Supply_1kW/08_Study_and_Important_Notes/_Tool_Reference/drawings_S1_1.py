"""Drawings of the PFC power stage guide (Section 1, module 1.1): flowchart 1, circuit, current paths, losses."""
import re
from draw import Pic, INK
from symbols import path, wire, res, cap, coil, diode, nmos, ground, node, sense, hop, hop_v, RED, BLUE, GREEN, TEAL, GREY

LATER = "#8a96a3"


def bigger(g, k=1.12):
    return re.sub(r'font-size="([\d.]+)"', lambda q: f'font-size="{float(q[1]) * k:.1f}"', g.svg())


def earth(g, x, y):
    wire(g, (x, y), (x, y + 8)); path(g, f"M{x-11} {y+8} H{x+11} M{x-7} {y+13} H{x+7} M{x-3} {y+18} H{x+3}", GREEN, 2); g.text(x + 15, y + 17, "PE", 12, "start", GREEN, True)


def flow():
    g = Pic(900, 800, "Flowchart 1: PFC stage with tiers and the way back")
    N = TEAL
    g.box(300, 14, 250, 44, ["*Sense AC line, 50/60 Hz"], "ctl"); g.diamond(425, 126, 220, 88, ["*Is Vbus", "*precharged?"]); g.box(70, 102, 180, 48, ["*Charge via NTC"], "ctl")
    g.box(290, 206, 270, 50, ["*Close bypass relay", "at the zero crossing"], "ctl"); g.box(270, 296, 310, 58, ["*Run dual-loop PFC", "65 kHz current / 6.5 kHz notched voltage"], "hot")
    g.diamond(425, 436, 220, 88, ["*Is the load", "*below 10 %?"]); g.box(70, 412, 180, 48, ["*Enter burst mode"], "out"); g.box(310, 520, 230, 50, ["*Compute grid RMS,", "*PF and THD"], "out")
    g.diamond(425, 652, 250, 96, ["*AC sag or", "*bus over-voltage?"]); g.box(664, 548, 200, 62, ["*Trip PFC gate drive", "latched, 500 ns"], "bad")
    g.box(664, 414, 200, 62, ["*Choke above 26 A?", "comparator, every cycle"], "new"); g.box(664, 690, 200, 62, ["*Stop, do not latch", "battery takes the load"], "new")
    g.line([(425, 58), (425, 82)]); g.line([(315, 126), (250, 126)]); g.text(283, 116, "no", 14, halo=True); g.line([(160, 102), (160, 70), (420, 70)])
    g.line([(425, 170), (425, 206)]); g.text(435, 193, "yes: V400 ≥ 85 % of the mains peak", 14, "start", halo=True); g.line([(425, 256), (425, 296)]); g.line([(425, 354), (425, 392)])
    g.line([(315, 436), (250, 436)]); g.text(283, 426, "yes", 14, halo=True); g.line([(425, 480), (425, 520)]); g.text(435, 503, "no", 14, "start", halo=True); g.line([(425, 570), (425, 604)])
    g.line([(160, 460), (160, 652), (300, 652)]); g.line([(425, 700), (425, 745), (30, 745), (30, 325), (270, 325)]); g.text(435, 735, "no", 14, "start", halo=True)
    g.line([(550, 652), (610, 652), (610, 579), (664, 579)]); g.text(604, 634, "over-voltage", 14, "end", halo=True)
    g.line([(610, 652), (610, 721), (664, 721)], N); g.text(616, 684, "sag", 14, "start", N, halo=True)
    g.line([(580, 325), (764, 325), (764, 414)], N); g.line([(764, 476), (764, 548)], N); g.text(774, 518, "yes", 14, "start", N, halo=True)
    g.line([(864, 579), (884, 579), (884, 48), (550, 48)], N); g.text(876, 68, "reset button", 14, "end", N, halo=True)
    g.line([(864, 730), (896, 730), (896, 26), (550, 26)], N); g.text(876, 18, "mains good for 200 ms", 14, "end", N, halo=True)
    g.text(20, 786, "Black lines and boxes: your Flowchart 1. Green-blue: my additions.", 14, "start", N, True)
    return g.svg()


def circuit():
    g = Pic(1010, 476, "Circuit of the PFC power stage from the mains to the 400 V bus")
    T, B, L, N = 104, 316, 160, 262
    for x, w, c, s in [(4, 436, "#f3f6fa", "EMI FILTER"), (446, 132, "#fdf6e6", "BRIDGE"), (584, 422, "#fdf4f2", "BOOST STAGE")]:
        g.raw(f'<rect x="{x}" y="24" width="{w}" height="350" rx="8" fill="{c}"/>'); g.text(x + 10, 42, s, 12.5, "start", GREY, True)
    path(g, "M42 211 a16 16 0 1 0 -32 0 a16 16 0 1 0 32 0", fill="#fff"); path(g, "M17 211 q4.5 -9 9 0 t9 0", w=1.6)
    wire(g, (26, 195), (26, L), (40, L)); g.raw(f'<rect x="40" y="{L-7}" width="30" height="14" fill="#fff" stroke="{LATER}" stroke-width="1.8"/>'); wire(g, (40, L), (70, L), color=LATER); g.text(55, L - 14, "F1", 12.5, color=LATER)
    wire(g, (70, L), (150, L)); wire(g, (26, 227), (26, N), (150, N)); g.text(26, 288, "85 to", 12); g.text(26, 303, "265 V", 12)
    # discharge resistor, X2 capacitor on the mains side
    wire(g, (92, L), (92, 191)); res(g, 92, 191, 40, True); wire(g, (92, 231), (92, N)); g.text(84, 288, "R_DIS", 12.5); g.text(84, 303, "150 kΩ", 12)
    cap(g, 128, L, N); g.text(136, 288, "C_X2", 12.5); g.text(136, 303, "1 µF", 12)
    for x in (92, 128): node(g, x, L); node(g, x, N)
    # common-mode choke
    coil(g, 150, L, 56); path(g, "M150 262 " + "a7 7 0 0 0 14 0 " * 4, w=2); path(g, "M152 206 H204 M152 212 H204", GREY, 2.2); g.text(178, 138, "L3", 13, bold=True); g.text(172, 230, "2 × 2.2 mH", 12); g.dot(154, 150, r=2.6); g.dot(154, 276, r=2.6)
    # Y capacitors
    wire(g, (206, L), (268, L)); wire(g, (206, N), (460, N)); cap(g, 226, L, 211); cap(g, 226, 211, N); node(g, 226, L); node(g, 226, N); node(g, 226, 211); wire(g, (226, 211), (250, 211), (250, 216)); earth(g, 250, 216); g.text(232, 288, "C_Y", 12.5); g.text(232, 303, "2 × 10 nF", 12)
    # differential choke, X1 and damping
    coil(g, 268, L, 56); g.text(296, 138, "L2", 13, bold=True); g.text(296, 180, "103 µH", 12); wire(g, (324, L), (460, L)); cap(g, 344, L, N); g.text(340, 288, "C_X1", 12.5); g.text(340, 303, "1 µF", 12)
    wire(g, (404, L), (404, 168)); res(g, 404, 168, 40, True); cap(g, 404, 208, N); g.text(396, 194, "R_XD", 12.5, "end"); g.text(396, 209, "10 Ω", 12, "end"); g.text(410, 288, "C_XD", 12.5); g.text(410, 303, "2.2 µF", 12)
    for x in (344, 404): node(g, x, L); node(g, x, N)
    # bridge
    for x in (460, 500):
        diode(g, x, 154, True, 50); diode(g, x, B, True, 50); wire(g, (x, 154), (x, 266))
    wire(g, (460, N), (500, N)); hop(g, 460, N); node(g, 460, L); node(g, 500, N); node(g, 500, T); node(g, 500, B); g.text(480, 90, "D1 to D4", 12.5); sense(g, 432, L, 1, 0, -20)
    # NTC and relay
    wire(g, (460, T), (526, T)); res(g, 526, T, 40, color=LATER); node(g, 526, T); node(g, 566, T); g.text(546, 126, "NTC", 12.5, color=LATER); wire(g, (526, T), (526, 70), (536, 70), color=LATER); wire(g, (536, 70), (554, 60), color=LATER); wire(g, (556, 70), (566, 70), (566, T), color=LATER); g.text(546, 88, "K1", 12.5, color=LATER)
    wire(g, (566, T), (636, T)); cap(g, 606, T, B); node(g, 606, T); node(g, 606, B); g.text(614, 238, "C_IN", 12.5, "start"); g.text(614, 253, "0.47 µF", 12, "start")
    # boost
    coil(g, 636, T, 60); g.text(666, 84, "L1", 13, bold=True); g.text(664, 130, "435 → 336 µH", 12); wire(g, (696, T), (738, T)); node(g, 724, T)
    wire(g, (724, T), (724, 160)); nmos(g, 724, 160); wire(g, (724, 204), (724, 240)); res(g, 724, 240, 40, True); wire(g, (724, 280), (724, B)); node(g, 724, B); g.text(736, 180, "Q1", 13, "start", bold=True); g.text(736, 196, "IPW60R040C7", 12, "start"); sense(g, 724, 228, 2, 20, 0)
    diode(g, 738, T, L=56); g.text(766, 84, "D5", 13, bold=True); g.text(766, 66, "C6D10065A", 12); wire(g, (794, T), (930, T)); cap(g, 850, T, B); node(g, 850, T); node(g, 850, B); g.text(868, 232, "C400", 13, "start", bold=True); g.text(868, 248, "820 µF", 12, "start"); g.text(868, 263, "450 V", 12, "start")
    sense(g, 850, T, 3, 0, -22); g.text(864, 86, "400 V bus", 13, "start", RED, True); wire(g, (930, T), (930, 164)); g.box(894, 164, 104, 50, ["*LLC stage", "1042 W"], "bus", 13); wire(g, (930, 214), (930, B)); wire(g, (460, B), (930, B))
    ground(g, 634, B, "GND_P", RED); node(g, 634, B); g.text(736, 268, "R_S", 12.5, "start")
    # control
    g.box(12, 396, 300, 62, ["*Isolated amplifiers", "1, 2 and 3 to the MCU on GND_S"], "ctl", 13.5); g.box(354, 396, 300, 62, ["*Tier 1 comparators on GND_P", "2 above 26 A, 3 above 430 V, latch"], "bad", 13.5); g.box(696, 396, 302, 62, ["*Isolated gate driver, 12 V", "PWM from the MCU and no trip"], "ctl", 13.5)
    g.line([(654, 427), (696, 427)]); g.line([(760, 396), (760, 384), (686, 384), (686, 187), (697, 187)], width=1.6); hop_v(g, 686, B)
    return bigger(g, 1.06)


def _panel(g, ox, oy, title, note, live, load=True, on=False):
    T, B, L, N = 58, 168, 96, 132
    P = lambda *q: [(ox + x, oy + y) for x, y in q]
    g.raw(f'<rect x="{ox}" y="{oy}" width="438" height="226" rx="8" fill="#fff" stroke="#c9d3df" stroke-width="1.4"/>')
    g.text(ox + 12, oy + 24, title, 14.5, "start", bold=True); g.text(ox + 12, oy + 213, note, 13, "start", "#46525f")
    for pts, c in live:
        path(g, "M" + " L".join(f"{a} {b}" for a, b in P(*pts)), c, 6.5)
    W = lambda *q, **k: wire(g, *P(*q), **k)
    path(g, f"M{ox+50} {oy+114} a14 14 0 1 0 -28 0 a14 14 0 1 0 28 0", fill="#fff"); path(g, f"M{ox+28} {oy+114} q4 -8 8 0 t8 0", w=1.5)
    W((36, 100), (36, L), (96, L)); W((36, 128), (36, N), (136, N))
    for x in (96, 136):
        W((x, B), (x, B - 4)); diode(g, ox + x, oy + 92, True, 34); diode(g, ox + x, oy + B, True, 34); W((x, 92), (x, 134))
    hop(g, ox + 96, oy + N); W((96, T), (180, T)); coil(g, ox + 180, oy + T, 48); g.text(ox + 204, oy + 44, "L1", 13); W((228, T), (270, T)); W((96, B), (404, B))
    W((256, T), (256, 90)); nmos(g, ox + 256, oy + 90, L=44); W((256, 134), (256, B)); g.text(ox + 266, oy + 126, "Q1 on" if on else "Q1 off", 13, "start", GREEN if on else "#8f1d16", True)
    diode(g, ox + 270, oy + T); g.text(ox + 288, oy + 42, "D5", 13); W((306, T), (404, T)); cap(g, ox + 336, oy + T, oy + B); g.text(ox + 326, oy + 152, "C400", 12.5, "end")
    g.box(ox + 374, oy + 92, 56, 40, ["*LLC", "1042 W" if load else "off"], "bus" if load else "ctl", 12.5); W((404, T), (404, 92)); W((404, 132), (404, B))
    for x, y in [(96, L), (136, N), (136, T), (136, B), (256, T), (256, B), (336, T), (336, B)]: node(g, ox + x, oy + y)


def paths():
    g = Pic(900, 472, "Current paths of the PFC in four states")
    O, Y = "#f2b8a8", "#a9cdf0"
    cl = ([(336, 100), (336, 58), (404, 58), (404, 168), (336, 168), (336, 124)], Y)
    pos_in = [(36, 100), (36, 96), (96, 96), (96, 58), (256, 58)]
    _panel(g, 4, 4, "A  Q1 on, mains positive", "The choke takes energy. C400 alone feeds the LLC (blue).", [cl, (pos_in + [(256, 168), (136, 168), (136, 132), (36, 132), (36, 128)], O)], on=True)
    _panel(g, 456, 4, "B  Q1 off, mains positive", "Mains and choke in series feed the bus through D5.", [(pos_in + [(404, 58), (404, 168), (136, 168), (136, 132), (36, 132), (36, 128)], O), ([(336, 58), (336, 168)], O)])
    _panel(g, 4, 240, "C  Q1 on, mains negative", "The other two bridge diodes. The choke sees no difference.", [cl, ([(36, 128), (36, 132), (136, 132), (136, 58), (256, 58), (256, 168), (96, 168), (96, 96), (36, 96), (36, 100)], O)], on=True)
    _panel(g, 456, 240, "D  After a trip", "Q1 and LLC are off. The choke empties into C400.", [(pos_in + [(336, 58), (336, 168), (136, 168), (136, 132), (36, 132), (36, 128)], O)], load=False)
    return g.svg()


def losses(points):
    """points: list of (label, [(name, watts, colour)])"""
    g = Pic(900, 236, "Losses at 85 V and 230 V"); y = 20; k = 640 / 62
    for lab, parts in points:
        x = 92; tot = sum(w for _, w, _ in parts); g.text(82, y + 32, lab, 15, "end", bold=True)
        for n, w, c in parts:
            g.raw(f'<rect x="{x:.1f}" y="{y}" width="{w*k:.1f}" height="52" fill="{c}" stroke="#fff" stroke-width="1.5"/>')
            if w * k > 30: g.text(x + w * k / 2, y + 31, f"{w:.1f}", 13.5, color="#fff", bold=True)
            x += w * k
        g.text(x + 10, y + 32, f"{tot:.1f} W", 15, "start", bold=True); y += 72
    x = 92; y += 6
    for i, (n, _, c) in enumerate(points[0][1]):
        if i == 4: x = 92; y += 26
        g.raw(f'<rect x="{x}" y="{y}" width="15" height="15" fill="{c}"/>'); g.text(x + 22, y + 13, n, 14, "start"); x += 196
    return g.svg()
