"""Drawings of the PFC power stage guide (Section 1, module 1.1).

Two colour keys are used in the whole guide:
  currents  CH orange-red charges the choke, TR green choke to bus, LD blue into the LLC, CC purple into C400, FI ochre from the filter capacitors
  nets      the colours of the net connectors in the Simscape model
"""
import re
from draw import Pic, INK
from symbols import path, wire, res, cap, coil, diode, nmos, ground, node, sense, hop, hop_v, RED, BLUE, GREEN, TEAL, GREY

LATER = "#8a96a3"
CH, TR, LD, CC, FI, OFF = "#cf4a00", "#00805d", "#0067b1", "#a03a86", "#a86f00", "#b4bdc8"
TINT = {CH: "#fdeade", TR: "#e0f4ee", LD: "#e2effa", CC: "#f7e6f2", FI: "#fbf0d8", OFF: "#eef1f5"}
NET = {"AC_L": "#8a5a2b", "AC_N": "#2f6fc4", "RECT": "#d97706", "SW": "#7c3aed", "BUS400": "#c81e1e", "GND_P": "#3f4a57"}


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


def pill(g, x, y, s, c, size=12):
    w = 7.1 * len(s) * size / 12 + 12
    g.top.append(f'<rect x="{x}" y="{y-size}" width="{w:.0f}" height="{size+6}" rx="4" fill="{c}"/><text x="{x+w/2:.1f}" y="{y+size*.1+.5:.1f}" font-size="{size}" text-anchor="middle" font-weight="600" fill="#fff">{s}</text>')


def circuit():
    g = Pic(1010, 500, "Circuit of the PFC power stage from the mains to the 400 V bus")
    T, B, L, N = 118, 330, 174, 276
    nw = lambda net, *q: wire(g, *q, color=NET[net], w=3)
    for x, w, c, k, s in [(4, 436, "#eaf3ff", "#1f5fae", "1  MAINS AND EMI FILTER"), (446, 180, "#fff5dc", "#a86f00", "2  BRIDGE RECTIFIER"), (632, 188, "#ffede8", "#b3261e", "3  BOOST CONVERTER"), (826, 180, "#e9f8ec", "#267a3e", "4  BUS AND LOAD")]:
        g.raw(f'<rect x="{x}" y="6" width="{w}" height="386" rx="8" fill="{c}" stroke="{k}" stroke-width="1.4"/><rect x="{x}" y="6" width="{w}" height="24" rx="8" fill="{k}"/>'); g.text(x + w / 2, 23, s, 13, "middle", "#fff", True)
    # nets first, parts on top
    nw("AC_L", (26, 209), (26, L), (150, L)); nw("AC_L", (206, L), (268, L)); nw("AC_L", (324, L), (460, L)); nw("AC_L", (460, 168), (460, 280))
    nw("AC_N", (26, 241), (26, N), (150, N)); nw("AC_N", (206, N), (500, N)); nw("AC_N", (500, 168), (500, 280))
    nw("RECT", (460, T), (648, T)); nw("SW", (708, T), (762, T)); nw("SW", (738, T), (738, 174)); nw("BUS400", (818, T), (952, T), (952, 178)); nw("GND_P", (460, B), (952, B), (952, 228)); nw("GND_P", (738, 294), (738, B))
    path(g, "M42 225 a16 16 0 1 0 -32 0 a16 16 0 1 0 32 0", fill="#fff"); path(g, "M17 225 q4.5 -9 9 0 t9 0", w=1.6)
    g.raw(f'<rect x="40" y="{L-7}" width="30" height="14" fill="#fff" stroke="{LATER}" stroke-width="1.8"/>'); wire(g, (40, L), (70, L), color=LATER); g.text(55, L - 14, "F1", 12.5, color="#5b6673", bold=True)
    g.text(30, 308, "85 to", 12); g.text(30, 323, "265 V", 12)
    wire(g, (92, L), (92, 205)); res(g, 92, 205, 40, True); wire(g, (92, 245), (92, N)); g.text(82, 308, "R_DIS", 12.5, bold=True); g.text(82, 323, "150 kΩ", 12)
    cap(g, 128, L, N); g.text(136, 308, "C_X2", 12.5, bold=True); g.text(136, 323, "1 µF", 12)
    for x in (92, 128): node(g, x, L); node(g, x, N)
    coil(g, 150, L, 56); path(g, f"M150 {N} " + "a7 7 0 0 0 14 0 " * 4, w=2); path(g, "M152 220 H204 M152 226 H204", GREY, 2.2); g.text(178, 152, "L3", 13.5, bold=True); g.text(172, 244, "2 × 2.2 mH", 12); g.dot(154, 163, r=2.6); g.dot(154, 291, r=2.6)
    cap(g, 226, L, 225); cap(g, 226, 225, N); node(g, 226, L); node(g, 226, N); node(g, 226, 225); wire(g, (226, 225), (252, 225), (252, 228), color=GREEN); earth(g, 252, 228); g.text(232, 308, "C_Y", 12.5, bold=True); g.text(232, 323, "2 × 10 nF", 12)
    coil(g, 268, L, 56); g.text(296, 152, "L2", 13.5, bold=True); g.text(296, 194, "103 µH", 12); cap(g, 344, L, N); g.text(336, 308, "C_X1", 12.5, bold=True); g.text(336, 323, "1 µF", 12)
    wire(g, (404, L), (404, 182)); res(g, 404, 182, 40, True); cap(g, 404, 222, N); g.text(394, 206, "R_XD", 12.5, "end", bold=True); g.text(394, 221, "10 Ω", 12, "end"); g.text(404, 308, "C_XD", 12.5, bold=True); g.text(404, 323, "2.2 µF", 12)
    for x in (344, 404): node(g, x, L); node(g, x, N)
    for x in (460, 500): diode(g, x, 168, True, 50); diode(g, x, B, True, 50)
    for x, y, s in [(480, 147, "D1"), (520, 147, "D2"), (480, 309, "D3"), (520, 309, "D4")]: g.text(x, y, s, 12, bold=True)
    g.top.append(f'<path d="M455 {N} H465" stroke="#fff5dc" stroke-width="5"/><path d="M460 {N-8} V{N+8}" stroke="{NET["AC_L"]}" stroke-width="3"/><path d="M455 {N} a5 5 0 0 1 10 0" fill="none" stroke="{NET["AC_N"]}" stroke-width="3"/>')
    node(g, 460, L); node(g, 500, N); node(g, 500, T); node(g, 500, B); sense(g, 424, L, 1, 0, -21)
    res(g, 532, T, 40, color=LATER); node(g, 532, T); node(g, 572, T); g.text(552, 140, "NTC", 12.5, color="#5b6673", bold=True); wire(g, (532, T), (532, 84), (542, 84), color=LATER); wire(g, (542, 84), (560, 74), color=LATER); wire(g, (562, 84), (572, 84), (572, T), color=LATER); g.text(552, 102, "K1", 12.5, color="#5b6673", bold=True)
    cap(g, 600, T, B); node(g, 600, T); node(g, 600, B); g.text(588, 250, "C_IN", 12.5, "end", bold=True); g.text(588, 265, "0.47 µF", 12, "end")
    coil(g, 648, T, 60); g.text(678, 98, "L1", 13.5, bold=True); g.text(684, 144, "435 to 336 µH", 12); node(g, 738, T)
    nmos(g, 738, 174); wire(g, (738, 218), (738, 254)); res(g, 738, 254, 40, True); node(g, 738, B); g.text(750, 194, "Q1", 13.5, "start", bold=True); g.text(750, 210, "IPW60R", 12, "start"); g.text(750, 224, "040C7", 12, "start"); sense(g, 738, 242, 2, 22, 0); g.text(750, 282, "R_S", 12.5, "start", bold=True)
    diode(g, 762, T, L=56); g.text(790, 98, "D5", 13.5, bold=True); g.text(790, 144, "SiC, 10 A", 12)
    cap(g, 862, T, B); node(g, 862, T); node(g, 862, B); g.text(880, 262, "C400", 13.5, "start", bold=True); g.text(880, 278, "820 µF", 12, "start"); g.text(880, 293, "450 V", 12, "start"); sense(g, 862, T, 3, 0, -22)
    g.box(912, 178, 84, 50, ["*LLC stage", "1042 W"], "bus", 13); ground(g, 646, B, "", NET["GND_P"]); node(g, 646, B)
    for x, y, s, c in [(226, 142, "AC_L", "AC_L"), (270, 262, "AC_N", "AC_N"), (470, 56, "RECT  0 to 375 V", "RECT"), (700, 74, "SW  0 or 400 V", "SW"), (880, 74, "BUS400  400 V", "BUS400"), (662, 360, "GND_P  0 V", "GND_P")]: pill(g, x, y, s, NET[c])
    wire(g, (520, 62), (520, T), color=NET["RECT"], w=1.2); wire(g, (752, 80), (752, T), color=NET["SW"], w=1.2); wire(g, (934, 80), (934, T), color=NET["BUS400"], w=1.2)
    g.box(12, 416, 300, 62, ["*Isolated amplifiers", "1, 2 and 3 to the MCU on GND_S"], "ctl", 13.5); g.box(354, 416, 300, 62, ["*Tier 1 comparators on GND_P", "2 above 26 A, 3 above 430 V, latch"], "bad", 13.5); g.box(696, 416, 302, 62, ["*Isolated gate driver, 12 V", "PWM from the MCU and no trip"], "new", 13.5)
    g.line([(654, 447), (696, 447)], RED, 2); g.line([(806, 416), (806, 404), (700, 404), (700, 201), (711, 201)], TEAL, 2); hop_v(g, 700, B)
    return bigger(g, 1.06)


def arrow(g, x, y, d, c, s=8):
    """Arrow head on a current path, pointing r, l, u or d; white rim so that it is seen on its own path."""
    p = {"r": (s, 0, -s * .7, -s * .85, -s * .7, s * .85), "l": (-s, 0, s * .7, -s * .85, s * .7, s * .85), "u": (0, -s, -s * .85, s * .7, s * .85, s * .7), "d": (0, s, -s * .85, -s * .7, s * .85, -s * .7)}[d]
    g.top.append(f'<path d="M{x+p[0]:.1f} {y+p[1]:.1f} L{x+p[2]:.1f} {y+p[3]:.1f} L{x+p[4]:.1f} {y+p[5]:.1f} Z" fill="{c}" stroke="#fff" stroke-width="1.6"/>')


# ---- one switching state. T, B: upper and lower wire; L, N: mains lines
T_, B_, L_, N_ = 92, 214, 128, 174
XS, X1, X2, XC, XL, XQ, XD, XB, XO = 34, 104, 148, 186, 206, 284, 298, 360, 414
POS_IN = [(XS, 136), (XS, L_), (X1, L_), (X1, T_)]
POS_OUT = [(X2, B_), (X2, N_), (XS, N_), (XS, 166)]
NEG_IN = [(XS, 166), (XS, N_), (X2, N_), (X2, T_)]
NEG_OUT = [(X1, B_), (X1, L_), (XS, L_), (XS, 136)]


def under(g):
    """Puts the thin leads (1.4 wide) below the coloured current paths (5.5 wide)."""
    k = next((i for i, s in enumerate(g.o) if 'stroke-width="5.5"' in s), None); thin = lambda s: 'stroke-width="1.4"' in s
    if k is not None: g.o = g.o[:k] + [s for s in g.o[k:] if thin(s)] + [s for s in g.o[k:] if not thin(s)]


def plates(g, x, y1, y2, c):
    m = (y1 + y2) / 2; wire(g, (x, y1), (x, m - 4), color=c, w=1.4); wire(g, (x, m + 4), (x, y2), color=c, w=1.4)
    path(g, f"M{x-13} {m-4} H{x+13}", c, 2.6); path(g, f"M{x-13} {m+8} Q{x} {m} {x+13} {m+8}", c, 2.6)


def state(kind, title, neg=False, val=None, color=None):
    """kind: on, off, idle (C400 alone), stuck, trip (choke empties, LLC off), dead (no current), rise (Q1 off, LLC off)
    val: dict of labels iL, iD, iC, iO, vL, iF, iM"""
    v = val or {}; g = Pic(444, 248, title); P, A = [], []          # paths, arrows
    main = {"on": CH, "off": TR, "idle": LD, "stuck": CH, "trip": TR, "dead": GREY, "rise": TR}[kind]; q_on = kind in ("on", "stuck")
    inn, out = (NEG_IN, NEG_OUT) if neg else (POS_IN, POS_OUT); xo = out[0][0]
    if kind in ("on", "stuck"):
        P.append((inn + [(XQ, T_), (XQ, B_)] + out, CH)); A += [(XQ, 116, "d", CH), (234, B_, "l", CH), (270, T_, "r", CH)]
    if kind in ("off", "trip", "rise"):
        P.append((inn + [(XB, T_)], TR)); P.append(([(XB, B_)] + out, TR)); A += [(272, T_, "r", TR), (347, T_, "r", TR), (260, B_, "l", TR)]
        P.append(([(XB, T_), (XB, B_)], CC)); A += [(XB, 118, "d", CC), (XB, 192, "d", CC)]
        if kind == "off": P.append(([(XB, T_), (XO, T_), (XO, B_), (XB, B_)], LD)); A += [(390, T_, "r", LD), (388, B_, "l", LD)]
    if kind in ("on", "stuck", "idle"):
        P.append(([(XB, 146), (XB, T_), (XO, T_), (XO, B_), (XB, B_), (XB, 160)], LD)); A += [(XB, 114, "u", LD), (390, T_, "r", LD), (388, B_, "l", LD), (XB, 196, "u", LD)]
    if kind == "stuck":
        P.append(([(XC, 146), (XC, T_ + 8), (XQ - 8, T_ + 8), (XQ - 8, B_ - 8), (XC, B_ - 8), (XC, 160)], FI)); A += [(XC, 122, "u", FI), (230, B_ - 8, "l", FI)]
    if kind not in ("idle", "dead"):
        A += [(72, N_, "r", main), (X2, 146, "u", main), (72, L_, "l", main), (X1, 152, "u", main)] if neg else [(72, L_, "r", main), (72, N_, "l", main)]
        A += [(172, T_, "r", main)]
    c = color or main
    g.raw(f'<rect x="1" y="1" width="442" height="246" rx="9" fill="#fff" stroke="{c}" stroke-width="1.8"/><path d="M1 32 V10 a9 9 0 0 1 9 -9 H434 a9 9 0 0 1 9 9 V32 Z" fill="{c}"/>'); g.text(14, 22, title, 14.5, "start", "#fff", True)
    for q, k in P: path(g, "M" + " L".join(f"{x} {y}" for x, y in q), k, 5.5)
    col = lambda on: INK if on else OFF
    path(g, f"M{XS+16} 151 a16 16 0 1 0 -32 0 a16 16 0 1 0 32 0", fill="#fff"); path(g, f"M{XS-9} 151 q4.5 -9 9 0 t9 0", w=1.6)
    act = kind not in ("idle", "dead"); g.text(XS + 15, 132, ("−" if neg else "+") if act else "", 15, "start", main, True); g.text(XS + 15, 170, ("+" if neg else "−") if act else "", 15, "start", main, True)
    wire(g, (XS, 135), (XS, L_), (X1, L_), color=col(1), w=1.4); wire(g, (XS, 167), (XS, N_), (X2, N_), color=col(1), w=1.4)
    for x in (X1, X2): wire(g, (x, T_ + 34), (x, B_ - 34), w=1.4)
    g.top.append(f'<path d="M{X1-6} {N_} H{X1+6}" stroke="#fff" stroke-width="8"/>')
    if neg and act: g.top.append(f'<path d="M{X1} {N_-9} V{N_+9}" stroke="{main}" stroke-width="5.5"/><path d="M{X1-7} {N_} a7 7 0 0 1 14 0" fill="none" stroke="{main}" stroke-width="5.5"/>')
    elif act: g.top.append(f'<path d="M{X1-7} {N_} a7 7 0 0 1 14 0" fill="none" stroke="{main}" stroke-width="5.5"/>')
    g.top.append(f'<path d="M{X1} {N_-9} V{N_+9}" stroke="{INK}" stroke-width="1.4"/><path d="M{X1-7} {N_} a7 7 0 0 1 14 0" fill="none" stroke="{INK}" stroke-width="1.4"/>')
    on = set() if kind in ("idle", "dead") else ({"D2", "D3"} if neg else {"D1", "D4"})
    for n, x, y, lx, an in [("D1", X1, T_ + 34, X1 - 12, "end"), ("D2", X2, T_ + 34, X2 + 12, "start"), ("D3", X1, B_, X1 - 12, "end"), ("D4", X2, B_, X2 + 12, "start")]:
        o = n in on; k = main if o else OFF; path(g, f"M{x-9} {y-10} H{x+9} L{x} {y-24} Z", k, 1.8, fill=k if o else "#fff"); path(g, f"M{x-9} {y-24} H{x+9}", k, 2.6)
        if not o: wire(g, (x, y), (x, y - 10), color=OFF); wire(g, (x, y - 24), (x, y - 34), color=OFF)
        g.text(lx, y - 12, n, 12.5, an, k if o else "#8a96a3", o, layer="top")
    wire(g, (X1, T_), (XL, T_), w=1.4); wire(g, (X1, B_), (XO, B_), w=1.4); plates(g, XC, T_, B_, INK if kind == "stuck" else OFF)
    coil(g, XL, T_, 52); wire(g, (XL + 52, T_), (XD, T_), w=1.4); g.text(XL + 26, 60 if v.get("vL") else 72, "L1", 13, bold=True)
    wire(g, (XQ, T_), (XQ, 124), w=1.4); nmos(g, XQ, 124, L=44, color=INK if q_on else OFF); wire(g, (XQ, 168), (XQ, B_), color=INK if q_on else OFF, w=1.4)
    g.text(XQ + 10, 151, v.get("q1") or ("Q1 on" if q_on else "Q1 off"), 13, "start", CH if q_on else "#7b8794", True)
    d5 = kind in ("off", "trip", "rise"); k = TR if d5 else OFF; path(g, f"M{XD+11} {T_-9} V{T_+9} L{XD+25} {T_} Z", k, 1.8, fill=k if d5 else "#fff"); path(g, f"M{XD+25} {T_-9} V{T_+9}", k, 2.6); wire(g, (XD, T_), (XD + 11, T_), color=k); wire(g, (XD + 25, T_), (XD + 36, T_), color=k); g.text(XD + 18, 74, "D5", 12.5, color=k if d5 else "#7b8794", bold=True)
    wire(g, (XD + 36, T_), (XO, T_), (XO, 132), w=1.4); plates(g, XB, T_, B_, INK); g.text(XB - 17, 168, "C400", 12.5, "end", bold=True)
    llc = kind in ("on", "off", "idle", "stuck"); g.box(390, 132, 48, 42, ["*LLC", "1042 W" if llc else "off"], "bus" if llc else "ctl", 11.5); wire(g, (XO, 174), (XO, B_), w=1.4)
    for x, y in [(X1, L_), (X2, N_), (X2, T_), (X2, B_), (XQ, T_), (XQ, B_), (XB, T_), (XB, B_)]: node(g, x, y)
    for a in A: arrow(g, *a)
    if v.get("vL"):
        l, r = ("+", "−") if q_on else ("−", "+"); g.text(XL + 26, 77, f"{l} {v['vL']} {r}", 13, "middle", main, True, halo=True)
    lab = [("iL", XL + 26, 124 if kind == "stuck" else 112, "middle", main), ("iM", 40, 194, "middle", main), ("iC", XB - 12, 190, "end", CC if d5 else LD), ("iO", 404, 84, "middle", LD), ("iF", XC + 8, 196, "start", FI)]
    for n, x, y, an, k in lab:
        if v.get(n): g.text(x, y, v[n], 12.5, an, k, True, halo=True)
    under(g)
    return g.svg()


def power(title, pm, pc, pl, loss, diodes, c):
    """Mean power over some switching periods: mains, C400 (positive = being charged) and LLC. Arrow width follows the watts."""
    g = Pic(444, 176, title); W = lambda x: max(2.5, abs(x) / 2200 * 26)
    g.raw(f'<rect x="1" y="1" width="442" height="174" rx="9" fill="#fff" stroke="{c}" stroke-width="1.8"/><path d="M1 30 V10 a9 9 0 0 1 9 -9 H434 a9 9 0 0 1 9 9 V30 Z" fill="{c}"/>'); g.text(14, 21, title, 14.5, "start", "#fff", True)
    def big(x1, y1, x2, y2, w, k):
        if w <= 0: return
        hw, hl = max(w / 2 + 6, 7), 13
        if y1 == y2: g.raw(f'<path d="M{x1} {y1-w/2:.1f} H{x2-hl} V{y1-hw:.1f} L{x2} {y1} L{x2-hl} {y1+hw:.1f} V{y1+w/2:.1f} H{x1} Z" fill="{k}"/>')
        else:
            s = 1 if y2 > y1 else -1; g.raw(f'<path d="M{x1-w/2:.1f} {y1} V{y2-s*hl} H{x1-hw:.1f} L{x1} {y2} L{x1+hw:.1f} {y2-s*hl} H{x1+w/2:.1f} V{y1} Z" fill="{k}"/>')
    g.box(8, 48, 62, 44, ["*Mains"], "ask", 13); g.box(160, 48, 92, 44, ["*PFC", diodes], "hot", 13); g.box(374, 48, 62, 44, ["*LLC"], "bus", 13); g.box(276, 128, 74, 38, ["*C400"], "bat", 13)
    if pm > 25: big(74, 70, 156, 70, W(pm), TR)
    g.text(114, 112, f"{pm:.0f} W" if pm > 25 else "almost 0 W", 14, color=TR, bold=True)
    into = pm - loss
    if into > 25: g.raw(f'<rect x="252" y="{70-W(into)/2:.1f}" width="61" height="{W(into):.1f}" fill="{TR}"/>')
    big(313, 70, 371, 70, W(pl), LD); g.text(342, 50 if W(pl) < 16 else 46, f"{pl:.0f} W", 14, color=LD, bold=True)
    if pc > 0: big(313, 76, 313, 126, W(pc), CC)
    else: big(313, 128, 313, 66, W(pc), LD)
    g.dot(313, 70, INK, 4); g.text(360, 146, f"{'takes' if pc > 0 else 'gives'}", 13, "start", CC if pc > 0 else LD); g.text(360, 163, f"{abs(pc):.0f} W", 14, "start", CC if pc > 0 else LD, True)
    return g.svg()


def edge(on, i, v):
    """The choke current changes over from D5 to Q1 (on) or from Q1 to D5 (off)."""
    c = CH if on else TR; g = Pic(444, 200, "The choke current changes its path"); new, old = (CH, TR) if on else (TR, CH)
    g.raw(f'<rect x="1" y="1" width="442" height="198" rx="9" fill="#fff" stroke="{c}" stroke-width="1.8"/><path d="M1 30 V10 a9 9 0 0 1 9 -9 H434 a9 9 0 0 1 9 9 V30 Z" fill="{c}"/>'); g.text(14, 21, "From D5 to Q1" if on else "From Q1 to D5", 14.5, "start", "#fff", True)
    path(g, "M30 82 H200", new, 5.5); arrow(g, 50, 82, "r", new); arrow(g, 172, 82, "r", new)
    path(g, "M200 82 V178", new if on else old, 5.5, dash=None if on else "9 7"); path(g, "M200 82 H400", old if on else new, 5.5, dash="9 7" if on else None)
    arrow(g, 200, 106, "d", CH); arrow(g, 300, 82, "r", TR); coil(g, 80, 82, 60); g.text(110, 62, "L1", 13.5, bold=True); wire(g, (30, 82), (80, 82), w=1.4); wire(g, (140, 82), (200, 82), w=1.4); g.text(110, 104, f"{i:.1f} A", 13.5, color=new, bold=True)
    wire(g, (200, 82), (200, 120), w=1.4); nmos(g, 200, 120, L=44); wire(g, (200, 164), (200, 178), w=1.4); g.text(212, 142, "Q1", 13.5, "start", bold=True); g.text(212, 160, "0 → " + f"{i:.1f} A" if on else f"{i:.1f} → 0 A", 13, "start", CH, True)
    wire(g, (200, 82), (230, 82), w=1.4); diode(g, 230, 82, L=40); wire(g, (270, 82), (400, 82), w=1.4); g.text(250, 62, "D5", 13.5, bold=True); g.text(306, 62, f"{i:.1f} → 0 A" if on else "0 → " + f"{i:.1f} A", 13, "start", TR, True); g.text(404, 104, "BUS400", 12.5, "end", NET["BUS400"], True)
    node(g, 200, 82); g.dot(200, 82, NET["SW"], 5); g.text(300, 128, "SW: " + (f"{v:.0f} → 1 V" if on else f"1 → {v:.0f} V"), 14.5, "start", NET["SW"], True); path(g, "M189 178 H211", INK, 2); under(g)
    return g.svg()


def trip_chain():
    g = Pic(444, 150, "The trip path from the current to the gate"); c = "#b3261e"
    g.raw(f'<rect x="1" y="1" width="442" height="148" rx="9" fill="#fff" stroke="{c}" stroke-width="1.8"/><path d="M1 30 V10 a9 9 0 0 1 9 -9 H434 a9 9 0 0 1 9 9 V30 Z" fill="{c}"/>'); g.text(14, 21, "26 A to gate off in 500 ns, no software", 14.5, "start", "#fff", True)
    for x, w, s, k in [(10, 78, ["*Choke", "26 A"], "hot"), (106, 100, ["*Comparator", "on GND_P"], "bad"), (224, 78, ["*Latch", "stays set"], "bad"), (320, 114, ["*Gate driver", "Q1 off"], "bat")]: g.box(x, 48, w, 44, s, k, 13)
    for a, b in ((88, 106), (206, 224), (302, 320)): g.line([(a, 70), (b, 70)], c, 2.4)
    g.box(224, 110, 210, 30, ["*FAULT_N: all other stages stop"], "bad", 12.5); g.line([(263, 92), (263, 110)], c, 2.4); return g.svg()


def key_paths():
    g = Pic(900, 118, "Colours of the current paths")
    for i, (c, a, b) in enumerate([(CH, "Charging the choke", "mains, L1, Q1: only while Q1 is on"), (TR, "Choke to the bus", "mains, L1, D5: only while Q1 is off"), (LD, "Into the LLC stage", "always 2.6 A, from C400 or from D5"), (CC, "Charging C400", "the part of the D5 current the LLC does not take"), (FI, "From the filter capacitors", "fast current the mains cannot give"), (OFF, "No current", "blocking diode or switch that is off")]):
        x, y = 8 + 450 * (i % 2), 18 + 38 * (i // 2); path(g, f"M{x} {y} H{x+62}", c, 6)
        if c != OFF: arrow(g, x + 34, y, "r", c, 9)
        g.text(x + 76, y - 1, a, 14.5, "start", c if c != OFF else GREY, True); g.text(x + 76, y + 15, b, 12.5, "start", "#46525f")
    return g.svg()


def edges_sketch(ion, ioff, t_on, t_off, v):
    """Switching edges as straight lines: calculated duration, equal shares for current and voltage"""
    g = Pic(900, 236, "Voltage and current of Q1 while it switches")
    for x0, ttl, tm, i, up in [(20, "Q1 switches on", t_on, ion, True), (470, "Q1 switches off", t_off, ioff, False)]:
        g.raw(f'<rect x="{x0}" y="4" width="410" height="226" rx="9" fill="#fff" stroke="{CH if up else TR}" stroke-width="1.6"/><path d="M{x0} 32 V12 a9 9 0 0 1 9 -9 H{x0+401} a9 9 0 0 1 9 9 V32 Z" fill="{CH if up else TR}"/>'); g.text(x0 + 14, 23, f"{ttl}: {tm:.0f} ns", 14.5, "start", "#fff", True)
        a, m, b = x0 + 75, x0 + 200, x0 + 325; y0, yv, yi = 190, 66, 92
        g.raw(f'<rect x="{a}" y="46" width="{b-a}" height="{y0-46}" fill="{TINT[FI]}"/>'); path(g, f"M{x0+30} {y0} H{x0+390}", GREY, 1.4)
        V, I = ([(x0 + 30, yv), (m, yv), (b, y0), (x0 + 390, y0)], [(x0 + 30, y0), (a, y0), (m, yi), (x0 + 390, yi - 8)]) if up else ([(x0 + 30, y0), (a, y0), (m, yv), (x0 + 390, yv)], [(x0 + 30, yi + 6), (m, yi), (b, y0), (x0 + 390, y0)])
        wire(g, *V, color=NET["SW"], w=3); wire(g, *I, color=CH, w=3)
        if up: g.text(x0 + 34, yv - 7, f"v_DS {v:.0f} V", 13, "start", NET["SW"], True); g.text(x0 + 386, yi - 17, f"i_Q1 {i:.1f} A", 13, "end", CH, True, halo=True); s1, s2 = ("current", "D5 → Q1", ""), ("voltage", "to 0 V", "")
        else: g.text(x0 + 386, yv - 7, f"v_DS {v:.0f} V", 13, "end", NET["SW"], True); g.text(x0 + 34, yi - 4, f"i_Q1 {i:.1f} A", 13, "start", CH, True); s1, s2 = ("voltage", f"to {v:.0f} V", ""), ("current", "Q1 → D5", "")
        for k, s in ((0, s1), (1, s2)):
            for j, q in enumerate(s): g.text(m - 33 + 66 * k, y0 - 34 + 15 * j, q, 12, color="#5c3d00")
        path(g, f"M{a} {y0} V{y0+7} M{m} {y0} V{y0+7} M{b} {y0} V{y0+7}", GREY, 1.4); g.text((a + b) / 2, y0 + 25, f"{tm:.0f} ns with voltage and current together: this is the loss", 12.5)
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
