"""Circuit symbols after IEEE Std 315 as SVG, drawn on a Pic, and the circuit drawings of Section 0."""
import re
from draw import Pic, INK, KIND

RED, BLUE, GREEN, TEAL, GREY = "#b3261e", "#1f5fae", "#267a3e", "#0b7a75", "#5b6673"


def path(g, d, color=INK, w=1.8, fill="none", dash=None):
    g.raw(f'<path d="{d}" fill="{fill}" stroke="{color}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"' + (f' stroke-dasharray="{dash}"' if dash else "") + "/>")


def wire(g, *pts, color=INK, w=1.8):
    path(g, "M" + " L".join(f"{x} {y}" for x, y in pts), color, w)


def res(g, x, y, L=40, vert=False, color=INK):
    s = L / 8; pts = [(0, 0), (s, 0)] + [(s * (1.5 + i), (-6 if i % 2 == 0 else 6)) for i in range(6)] + [(s * 7, 0), (L, 0)]
    wire(g, *[(x + b, y + a) if vert else (x + a, y + b) for a, b in pts], color=color)


def cap(g, x, y1, y2, color=INK):
    m = (y1 + y2) / 2; wire(g, (x, y1), (x, m - 4), color=color); wire(g, (x, m + 4), (x, y2), color=color)
    path(g, f"M{x-13} {m-4} H{x+13}", color, 2.4); path(g, f"M{x-13} {m+8} Q{x} {m} {x+13} {m+8}", color, 2.4)


def hcap(g, x1, x2, y):
    m = (x1 + x2) / 2; wire(g, (x1, y), (m - 4, y)); wire(g, (m + 4, y), (x2, y)); path(g, f"M{m-4} {y-12} V{y+12} M{m+4} {y-12} V{y+12}", w=2.4)


def coil(g, x, y, L, n=4, vert=False, side=1):
    r = L / n / 2
    path(g, f"M{x} {y} " + " ".join(f"a{r} {r} 0 0 {1 if side > 0 else 0} {0 if vert else 2*r} {2*r if vert else 0}" for _ in range(n)), w=2)


def diode(g, x, y, vert=False, L=36, color=INK):
    """Anode at (x, y). Horizontal: cathode to the right. Vertical: cathode at the top."""
    a = (L - 14) / 2
    if vert:
        wire(g, (x, y), (x, y - a)); wire(g, (x, y - a - 14), (x, y - L)); path(g, f"M{x-9} {y-a} H{x+9} L{x} {y-a-14} Z", color, fill="#fff"); path(g, f"M{x-9} {y-a-14} H{x+9}", color, 2.2)
    else:
        wire(g, (x, y), (x + a, y)); wire(g, (x + a + 14, y), (x + L, y)); path(g, f"M{x+a} {y-9} V{y+9} L{x+a+14} {y} Z", color, fill="#fff"); path(g, f"M{x+a+14} {y-9} V{y+9}", color, 2.2)


def nmos(g, x, y, vert=True, L=44, up=True, color=INK, flip=False):
    """Enhancement N-MOSFET with body diode left out. Vertical: drain at (x, y), source at (x, y+L), gate to the left.
    Horizontal: drain at (x+L, y), source at (x, y), gate below."""
    m = L / 2; f = (lambda a, b: (x + b, y + (L - a if flip else a))) if vert else (lambda a, b: (x + L - a, y - b))
    P = lambda a, b: "%g %g" % f(a, b)
    s = f"M{P(0,0)} L{P(m-11,0)} L{P(m-11,-12)} M{P(m+11,-12)} L{P(m+11,0)} L{P(L,0)} M{P(m,-12)} L{P(m,0)} L{P(m+11,0)} "
    s += f"M{P(m-15,-12)} L{P(m-7,-12)} M{P(m-4,-12)} L{P(m+4,-12)} M{P(m+7,-12)} L{P(m+15,-12)} M{P(m-13,-18)} L{P(m+13,-18)} M{P(m+13,-18)} L{P(m+13,-27)}"
    path(g, s, color, 1.8)
    path(g, f"M{P(m,-12)} L{P(m-3.5,-5)} L{P(m+3.5,-5)} Z", color, 1, fill=color)


def battery(g, x, y1, y2):
    m = (y1 + y2) / 2; wire(g, (x, y1), (x, m - 12)); wire(g, (x, m + 12), (x, y2))
    path(g, f"M{x-15} {m-12} H{x+15} M{x-15} {m+4} H{x+15}", w=2); path(g, f"M{x-8} {m-4} H{x+8} M{x-8} {m+12} H{x+8}", w=3.4); g.text(x + 21, m - 10, "+", 15)


def ground(g, x, y, name, color):
    wire(g, (x, y), (x, y + 12)); path(g, f"M{x-11} {y+12} H{x+11} L{x} {y+25} Z", color, 2, fill="#fff"); g.text(x, y + 41, name, 13.5, color=color, bold=True)


def node(g, x, y): g.dot(x, y, INK, 3.4)


def sense(g, x, y, n, dx=0, dy=0):
    g.top.append(f'<circle cx="{x+dx}" cy="{y+dy}" r="9.5" fill="#fff3c4" stroke="#8a6100" stroke-width="1.6"/><text x="{x+dx}" y="{y+dy+4.6}" font-size="13" text-anchor="middle" font-weight="600" fill="{INK}">{n}</text>')
    if dx or dy: path(g, f"M{x} {y} L{x+dx} {y+dy}", "#8a6100", 1.4)


def hop(g, x, y, r=5):
    """A horizontal wire that jumps over a vertical one: call it at the crossing."""
    g.top.append(f'<path d="M{x-r} {y} H{x+r}" stroke="#fff" stroke-width="4"/><path d="M{x} {y-7} V{y+7}" stroke="{INK}" stroke-width="1.8"/><path d="M{x-r} {y} a{r} {r} 0 0 1 {2*r} 0" fill="none" stroke="{INK}" stroke-width="1.8"/>')


def system(small=False):
    g = Pic(1110, 456, "Circuit of the power path with two grounds and the sensing points")
    T, B = 100, 310
    g.raw(f'<rect x="4" y="22" width="540" height="350" rx="8" fill="#fdf4f2"/><rect x="556" y="22" width="550" height="350" rx="8" fill="#f1f6fc"/>')
    g.text(14, 40, "MAINS SIDE: dangerous voltage", 13.5, "start", RED, True); g.text(1096, 40, "48 V SIDE: isolated", 13.5, "end", BLUE, True)
    # mains and bridge
    path(g, "M46 205 a16 16 0 1 0 -32 0 a16 16 0 1 0 32 0", fill="#fff"); path(g, "M21 205 q4.5 -9 9 0 t9 0", w=1.6)
    wire(g, (30, 189), (30, 170), (84, 170)); wire(g, (30, 221), (30, 240), (120, 240)); g.text(30, 262, "85 to", 12.5); g.text(30, 277, "265 V", 12.5)
    for x in (84, 120):
        diode(g, x, 150, True, 50); diode(g, x, B, True, 50); wire(g, (x, 150), (x, 260))
    node(g, 84, 170); node(g, 120, 240); hop(g, 84, 240); node(g, 120, T); node(g, 120, B); sense(g, 30, 176, 1, -14, -14)
    g.text(102, 88, "D1 to D4", 12.5)
    # precharge, choke, switch, diode, bus capacitor
    wire(g, (84, T), (142, T)); res(g, 142, T, 44); g.text(164, 124, "NTC", 12.5); node(g, 142, T); node(g, 186, T)
    wire(g, (142, T), (142, 68), (154, 68)); wire(g, (154, 68), (174, 58)); wire(g, (176, 68), (186, 68), (186, T)); g.text(192, 66, "K1", 12.5, "start")
    wire(g, (186, T), (196, T)); coil(g, 196, T, 52); g.text(226, 82, "L1", 13); wire(g, (248, T), (272, T)); node(g, 272, T)
    wire(g, (272, T), (272, 160)); nmos(g, 272, 160); wire(g, (272, 204), (272, 250)); res(g, 272, 250, 36, True); wire(g, (272, 286), (272, B)); node(g, 272, B); g.text(282, 187, "Q1", 13, "start"); sense(g, 272, 244, 2, 20, 0)
    diode(g, 272, T, L=52); g.text(298, 82, "D5", 13); wire(g, (324, T), (430, T)); node(g, 350, T); cap(g, 350, T, B); node(g, 350, B); g.text(369, 212, "C400", 13, "start"); g.text(369, 228, "820 µF", 12.5, "start")
    sense(g, 350, T, 3, 0, -22); g.text(364, 83, "400 V", 13.5, "start", RED, True)
    # half bridge, tank, transformer
    wire(g, (430, T), (430, 128)); nmos(g, 430, 128); wire(g, (430, 172), (430, 236)); nmos(g, 430, 236); wire(g, (430, 280), (430, B)); node(g, 430, B); node(g, 430, 200)
    g.text(438, 154, "Q2", 13, "start"); g.text(438, 262, "Q3", 13, "start")
    wire(g, (430, 200), (440, 200)); coil(g, 440, 200, 34, 3); g.text(457, 190, "Lr", 13); hcap(g, 474, 502, 200); g.text(489, 182, "Cr", 13)
    wire(g, (502, 200), (526, 200)); coil(g, 526, 200, 64, 4, True); wire(g, (526, 264), (526, B)); wire(g, (84, B), (526, B)); sense(g, 526, 290, 4, -18, 0)
    path(g, "M546 160 V292 M554 160 V292", GREY, 2)
    g.raw(f'<path d="M550 22 V154 M550 298 V446" stroke="{RED}" stroke-width="2.4" stroke-dasharray="9 6"/>')
    ground(g, 316, B, "GND_P", RED); node(g, 316, B); g.text(534, 184, "T1", 13)
    # secondary, synchronous rectifier
    coil(g, 574, 166, 120, 6, True, -1); wire(g, (574, 166), (592, 166)); nmos(g, 592, 166, False); wire(g, (636, 166), (656, 166)); wire(g, (574, 286), (592, 286)); nmos(g, 592, 286, False); wire(g, (636, 286), (656, 286), (656, T))
    node(g, 656, 166); g.text(626, 154, "Q4", 13); g.text(626, 274, "Q5", 13)
    wire(g, (574, 226), (583, 226), (583, B)); hop_v(g, 583, 286); node(g, 574, 226)
    # LLC output, ideal diode, bus
    wire(g, (656, T), (716, T)); node(g, 690, T); cap(g, 690, T, B); node(g, 690, B); g.text(708, 212, "C_LLC", 13, "start"); g.text(708, 228, "2200 µF", 12.5, "start"); sense(g, 690, T, 5, 0, -22); g.text(703, 83, "V_LLC", 13.5, "start", BLUE, True)
    nmos(g, 716, T, False); wire(g, (760, T), (790, T)); g.text(741, 146, "Q6, ideal diode", 12.5)
    path(g, f"M790 {T} H1086", BLUE, 5); g.text(1086, 85, "48 V bus", 13.5, "end", BLUE, True)
    cap(g, 806, T, B); node(g, 806, B); node(g, 806, T); g.text(824, 212, "C48", 13, "start"); g.text(824, 228, "1000 µF", 12.5, "start"); sense(g, 806, T, 6, 0, -22)
    # battery branch and charger
    nmos(g, 906, T); nmos(g, 906, 144, flip=True); node(g, 906, T); node(g, 906, 196); wire(g, (906, 188), (906, 196))
    g.text(872, 126, "Q7", 13, "end"); g.text(872, 162, "Q8", 13, "end"); g.text(872, 180, "60 A limit", 12.5, "end")
    res(g, 906, 196, 34, True); sense(g, 906, 232, 7, 20, 0); battery(g, 906, 230, B); node(g, 906, B); g.text(884, 262, "16S pack", 13, "end")
    g.box(934, 124, 72, 46, ["*Charger", "both ways"], "bat", 13); wire(g, (970, T), (970, 124)); node(g, 970, T); wire(g, (970, 170), (970, 196), (906, 196))
    # loads
    wire(g, (1056, T), (1056, 122), (1048, 142)); wire(g, (1056, 146), (1056, 176)); node(g, 1056, T); g.text(1062, 138, "OUT_", 12, "start"); g.text(1062, 152, "EN", 12, "start")
    g.box(1012, 176, 88, 80, ["*Loads", "stage 4", "stage 5", "824 W"], "out", 13); wire(g, (1056, 256), (1056, B)); wire(g, (583, B), (1056, B)); ground(g, 752, B, "GND_S", BLUE); node(g, 752, B)
    # control
    g.box(388, 392, 334, 50, ["*Isolated amplifiers and isolated drivers", "1, 2, 3, 4 come in; Q1, Q2, Q3 go out"], "ctl", 13.5); g.box(776, 392, 318, 50, ["*Controller F280039C on GND_S", "5, 6, 7 are read directly"], "ctl", 13.5); g.line([(722, 417), (776, 417)], tail=True)
    g.box(20, 392, 314, 50, ["*Tier 1 comparators on GND_P", "over-current (2), 400 V too high (3)"], "bad", 13.5); g.line([(334, 417), (388, 417)])
    out = re.sub(r'font-size="([\d.]+)"', lambda q: f'font-size="{float(q[1]) * 1.15:.1f}"', g.svg())  # larger labels in print
    return out


def hop_v(g, x, y, r=5):
    """A vertical wire that jumps over a horizontal one."""
    g.top.append(f'<path d="M{x} {y-r} V{y+r}" stroke="#fff" stroke-width="4"/><path d="M{x-7} {y} H{x+7}" stroke="{INK}" stroke-width="1.8"/><path d="M{x} {y-r} a{r} {r} 0 0 1 0 {2*r}" fill="none" stroke="{INK}" stroke-width="1.8"/>')


def state(g, ox, oy, title, note, live, caps):
    """One small power path. live: list of coloured polylines (points in panel units, colour)."""
    P = lambda *pts: [(ox + x, oy + y) for x, y in pts]
    g.raw(f'<rect x="{ox}" y="{oy}" width="438" height="206" rx="8" fill="#fff" stroke="#c9d3df" stroke-width="1.4"/>')
    g.text(ox + 12, oy + 22, title, 14.5, "start", bold=True); g.text(ox + 12, oy + 194, note, 13, "start", "#46525f")
    grey = "#b8c2cd"
    for pts in [((16, 62), (300, 62)), ((292, 62), (424, 62)), ((14, 158), (404, 158)), ((104, 62), (104, 158)), ((216, 62), (216, 158)), ((292, 62), (292, 158)), ((346, 62), (346, 158)), ((404, 62), (404, 158))]:
        path(g, "M" + " L".join(f"{ox+a} {oy+b}" for a, b in pts), grey, 1.8)
    for pts, c in live: g.line(P(*pts), c, 4.2)
    for x, w, s, k in [(20, 60, "PFC", "hot"), (128, 60, "LLC", "bus")]:
        g.box(ox + x, oy + 46, w, 32, ["*" + s], k, 13)
    g.box(ox + 236, oy + 50, 38, 24, ["diode"], "new", 11.5); g.box(ox + 322, oy + 74, 48, 24, ["switch"], "new", 11.5); g.box(ox + 322, oy + 110, 48, 36, ["*pack", "52.8 V"], "bat", 12); g.box(ox + 382, oy + 88, 46, 44, ["*load", "824 W"], "out", 12)
    for x, n in [(104, "C400"), (216, "C_LLC"), (292, "C48")]:
        hot = caps.get(n); col = hot or INK; m = oy + 112
        g.raw(f'<path d="M{ox+x-9} {m-6} h18 v12 h-18 z" fill="#fff"/>'); path(g, f"M{ox+x-13} {m-5} H{ox+x+13} M{ox+x-13} {m+5} H{ox+x+13}", col, 3 if hot else 2.2); g.text(ox + x - 17, m + 24, n, 12, "end", col, bool(hot), halo=True)


def paths():
    g = Pic(900, 432, "Current paths in four states")
    state(g, 4, 4, "1  Grid mode", "The mains feeds everything. The battery switch is open.", [(((80, 62), (128, 62)), BLUE), (((188, 62), (236, 62)), BLUE), (((274, 62), (404, 62), (404, 88)), BLUE)], {})
    state(g, 456, 4, "2  Mains gone, bus capacitor feeds the LLC", "C400 falls from 400 V to 350 V in about 18 ms.", [(((104, 106), (104, 62), (128, 62)), RED), (((188, 62), (236, 62)), RED), (((274, 62), (404, 62), (404, 88)), RED)], {"C400": RED})
    state(g, 4, 220, "3  LLC stopped, the 48 V capacitors feed the load", "Falls from 47.8 V. Below 46 V the comparator acts.", [(((216, 106), (216, 62), (236, 62)), "#b07600"), (((274, 62), (404, 62), (404, 88)), "#b07600"), (((292, 106), (292, 66)), "#b07600")], {"C_LLC": "#b07600", "C48": "#b07600"})
    state(g, 456, 220, "4  Battery mode", "The switch passes 60 A until C48 is full, then the load current.", [(((346, 110), (346, 98)), GREEN), (((346, 74), (346, 62), (404, 62), (404, 88)), GREEN), (((346, 62), (292, 62), (292, 105)), GREEN)], {"C48": GREEN})
    return g.svg()
