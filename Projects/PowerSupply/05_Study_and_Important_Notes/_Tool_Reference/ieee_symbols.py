"""Circuit symbols after IEEE Std 315 (parts, meters, grounds) and IEEE Std 91 (logic) as SVG.

Sch is a drawing sheet that also remembers its connections: every wire, part and terminal is stored, so netlist()
can be compared with the Simscape model. A T-joint must have a dot; two wires that only cross are not connected.
"""
from draw import Pic, INK

NET = {"L": "#8a4b14", "N": "#1f5fae", "PE": "#267a3e", "RECT": "#c05a00", "BUS": "#b3261e", "PGND": "#3f4a57", "SIG": "#0b7a75", "": INK}


class Sch(Pic):
    def __init__(s, w, h, title):
        super().__init__(w, h, title); s.segs, s.pins, s.dots = [], {}, set()

    # ------------------------------------------------------------ drawing base
    def path(s, d, color=INK, w=1.9, fill="none", dash=None):
        s.raw(f'<path d="{d}" fill="{fill}" stroke="{color}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"' + (f' stroke-dasharray="{dash}"' if dash else "") + "/>")

    def poly(s, *p, color=INK, w=1.9): s.path("M" + " L".join(f"{x} {y}" for x, y in p), color, w)

    def zone(s, x, y, w, h, title, fill="#f7f9fc", line="#c2ccd8", color="#143f78"):
        s.o.insert(0, f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="{fill}" stroke="{line}" stroke-width="1.3"/>')
        if title: s.text(x + w / 2, y + 20, title, 15, color=color, bold=True)

    def name(s, x, y, n, v="", anchor="start", dy=17):
        if n: s.text(x, y, n, 15, anchor, bold=True)
        for i, q in enumerate(v if isinstance(v, list) else [v] if v else []): s.text(x, y + dy * (i + (1 if n else 0)), q, 14, anchor, "#46525f")

    # ------------------------------------------------------------ connections
    def wire(s, net, *p, w=2.5):
        s.poly(*p, color=NET[net], w=w); s.segs += list(zip(p, p[1:]))

    def dot(s, x, y, net=""): s.top.append(f'<circle cx="{x}" cy="{y}" r="4" fill="{INK}"/>'); s.dots.add((x, y))

    def pin(s, name, x, y): assert name not in s.pins, name; s.pins[name] = (x, y)

    def term(s, name, x, y, side="left", net="L", pin=None):
        """Open circle = terminal to the neighbour circuit. It also counts as a joint."""
        s.top.append(f'<circle cx="{x}" cy="{y}" r="5" fill="#fff" stroke="{NET[net]}" stroke-width="2.4"/>')
        t = name.split("@")[0]
        if side == "top": s.text(x, y - 13, t, 15, "middle", NET[net], True)
        elif side != "none": s.text(x + (-11 if side == "left" else 11), y + 5, t, 15, "end" if side == "left" else "start", NET[net], True)
        s.pin(pin or name, x, y); s.dots.add((x, y))

    def arrow(s, x, y, d, t, color="#cf4a00", side=-1, L=34):
        """Current arrow beside a wire. d: r, l, u, d"""
        dx, dy = {"r": (1, 0), "l": (-1, 0), "u": (0, -1), "d": (0, 1)}[d]; s.line([(x, y), (x + dx * L, y + dy * L)], color, 2)
        if dx: s.text(x + dx * L / 2, y + (-8 if side < 0 else 18), t, 14.5, color=color, bold=True)
        else: s.text(x + (-7 if side < 0 else 7), y + dy * L / 2 + 5, t, 14.5, "end" if side < 0 else "start", color, True)

    def hop(s, x, y, over, under):
        """The horizontal wire (colour over) jumps over the vertical one (colour under)."""
        s.top.append(f'<path d="M{x-7} {y} H{x+7}" stroke="#f7f9fc" stroke-width="6"/><path d="M{x} {y-9} V{y+9}" stroke="{NET[under]}" stroke-width="2.5"/><path d="M{x-7} {y} a7 7 0 0 1 14 0" fill="none" stroke="{NET[over]}" stroke-width="2.5"/>')

    def _two(s, n, x, y, L, v):
        s.pin(n + ".1", x, y); s.pin(n + ".2", *((x, y + L) if v else (x + L, y)))

    # ------------------------------------------------------------ IEEE 315 parts; pin 1 = left or top
    def R(s, n, x, y, L=60, v=False):
        s._two(n, x, y, L, v); b = 42; a = (L - b) / 2; q = b / 6; p = [(0, 0), (a, 0)] + [(a + q * (i + .5), -8 if i % 2 == 0 else 8) for i in range(6)] + [(a + b, 0), (L, 0)]
        s.poly(*[(x + k, y + j) if v else (x + j, y + k) for j, k in p])

    def L_(s, n, x, y, L=60, v=False, side=1, k=4):
        s._two(n, x, y, L, v); r = L / k / 2; s.path(f"M{x} {y} " + " ".join(f"a{r} {r} 0 0 {1 if side > 0 else 0} {0 if v else 2*r} {2*r if v else 0}" for _ in range(k)), w=2.1)

    def C(s, n, x, y, L=60, pol=False):
        """Capacitor, vertical. The curved plate is the side with the lower potential."""
        s._two(n, x, y, L, True); m = y + L / 2; s.poly((x, y), (x, m - 5)); s.poly((x, m + 5), (x, y + L)); s.path(f"M{x-15} {m-5} H{x+15}", w=2.6); s.path(f"M{x-15} {m+11} Q{x} {m-1} {x+15} {m+11}", w=2.6)
        if pol: s.text(x - 14, m - 11, "+", 17, bold=True)

    def fuse(s, n, x, y, L=56):
        s._two(n, x, y, L, False); a = (L - 36) / 2; s.poly((x, y), (x + a, y)); s.poly((x + L - a, y), (x + L, y)); s.path(f"M{x+a} {y} a9 9 0 0 1 18 0 a9 9 0 0 0 18 0", w=2.2)

    def varistor(s, n, x, y, L=60):
        """Voltage-sensitive resistor, both directions the same."""
        s.R(n, x, y, L, True); m = y + L / 2; s.path(f"M{x-20} {m+25} V{m+17} L{x+20} {m-17} V{m-25}", w=1.9); s.text(x - 27, m + 21, "V", 14, "middle", bold=True)

    def contact(s, n, x, y, L=70):
        """Relay contact, open at rest (make contact)."""
        s._two(n, x, y, L, False); a, b = x + 16, x + L - 16; s.poly((x, y), (a - 3, y)); s.poly((b + 3, y), (x + L, y)); s.poly((a + 3, y - 2), (b - 1, y - 17), w=2.3)
        for q in (a, b): s.raw(f'<circle cx="{q}" cy="{y}" r="3.4" fill="#fff" stroke="{INK}" stroke-width="1.8"/>')

    def meter(s, n, x, y, t, v=False, r=17, half=30):
        """Ammeter or voltmeter; (x, y) is the centre."""
        p = [(x, y - half), (x, y + half)] if v else [(x - half, y), (x + half, y)]; s.pin(n + ".1", *p[0]); s.pin(n + ".2", *p[1])
        for a, k in zip(p, (-1, 1)): s.poly(a, (x, y + k * r) if v else (x + k * r, y))
        s.raw(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#e3eefb" stroke="{INK}" stroke-width="1.9"/>'); s.text(x, y + 6, t, 17, bold=True)

    def source(s, n, x, y1, y2):
        m = (y1 + y2) / 2; s.pin(n + ".1", x, y1); s.pin(n + ".2", x, y2); s.poly((x, y1), (x, y2)); s.raw(f'<circle cx="{x}" cy="{m}" r="22" fill="#fff" stroke="{INK}" stroke-width="1.9"/>'); s.path(f"M{x-13} {m} q6.5 -14 13 0 t13 0", w=2)

    def D(s, n, x, y, L=50, v=True):
        """Diode, pin 1 = anode. Vertical: anode at (x, y), cathode above. Horizontal: cathode to the right."""
        a = (L - 18) / 2; s.pin(n + ".1", x, y); s.pin(n + ".2", *((x, y - L) if v else (x + L, y)))
        if v: s.poly((x, y), (x, y - L)); s.path(f"M{x-11} {y-a} H{x+11} L{x} {y-a-18} Z", fill=INK); s.path(f"M{x-11} {y-a-18} H{x+11}", w=2.6)
        else: s.poly((x, y), (x + L, y)); s.path(f"M{x+a} {y-11} V{y+11} L{x+a+18} {y} Z", fill=INK); s.path(f"M{x+a+18} {y-11} V{y+11}", w=2.6)

    def scr(s, n, x, y, L=60, side=-1):
        """Thyristor, vertical: anode at (x, y), cathode above, gate on the left (side -1) or right. The gate leaves at the cathode."""
        s.D(n, x, y, L); b = y - (L - 18) / 2 - 18; s.poly((x + side * 5, b), (x + side * 20, b - 11), (x + side * 32, b - 11)); s.pin(n + ".G", x + side * 32, b - 11)

    def fet(s, n, x, y, L=70):
        """N-channel MOSFET, enhancement type, with its body diode. Source at (x, y), drain above, gate on the left."""
        m = y - L / 2; s.pin(n + ".S", x, y); s.pin(n + ".D", x, y - L); s.pin(n + ".G", x - 40, m + 13)
        s.poly((x, y), (x, m + 13), (x - 18, m + 13)); s.poly((x, y - L), (x, m - 13), (x - 18, m - 13)); s.poly((x - 18, m), (x, m), (x, m + 13))
        for a in (-19, -6, 7): s.path(f"M{x-18} {m+a} v12", w=2.6)
        s.path(f"M{x-25} {m-15} V{m+13} H{x-40}", w=2.1); s.path(f"M{x-17} {m} l9 -4.5 v9 Z", fill=INK, w=1)
        s.poly((x, m + 24), (x + 20, m + 24), (x + 20, m - 24), (x, m - 24), w=1.6); s.path(f"M{x+12} {m+7} h16 L{x+20} {m-6} Z", fill=INK, w=1.2); s.path(f"M{x+12} {m-6} h16", w=2.2)

    def link(s, n, x, y, L=60, v=False, closed=True):
        """Wire link that can be opened, drawn closed or open."""
        s._two(n, x, y, L, v); a, b = L / 2 - 14, L / 2 + 14; P = lambda j, k: (x + k, y + j) if v else (x + j, y + k)
        s.poly(P(0, 0), P(a - 3, 0)); s.poly(P(b + 3, 0), P(L, 0)); s.poly(P(a + 2, -3), P(b - 2, -3 if closed else -17), w=2.4)
        for q in (a, b): c = P(q, 0); s.raw(f'<circle cx="{c[0]}" cy="{c[1]}" r="3.4" fill="#fff" stroke="{INK}" stroke-width="1.8"/>')

    def tapped(s, n, x, y, h=140, gap=46):
        """Transformer with a centre tap: primary at x, both halves of the secondary at x + gap. Dots = winding starts."""
        s.L_(n + "p", x, y, h, True, k=8); s.L_(n + "a", x + gap, y, h // 2, True, side=-1); s.L_(n + "b", x + gap, y + h // 2, h // 2, True, side=-1)
        s.path(f"M{x+gap/2-3} {y+4} V{y+h-4} M{x+gap/2+3} {y+4} V{y+h-4}", w=2.2)
        for a, b in ((x - 9, y + 8), (x + gap + 9, y + 8), (x + gap + 9, y + h // 2 + 11)): s.raw(f'<circle cx="{a}" cy="{b}" r="3.4" fill="{INK}"/>')

    # ------------------------------------------------------------ grounds
    def earth(s, x, y, t="PE"):
        s.pin("earth", x, y); s.dots.add((x, y)); s.poly((x, y), (x, y + 10), color=NET["PE"], w=2.5); s.path(f"M{x-15} {y+10} H{x+15} M{x-10} {y+16} H{x+10} M{x-5} {y+22} H{x+5}", NET["PE"], 2.5)
        if t: s.text(x + 20, y + 20, t, 14, "start", NET["PE"], True)

    def common(s, x, y, t, color=NET["PGND"], label="below"):
        """Signal or power common: a triangle with its name. It is not earth."""
        s.dots.add((x, y)); s.poly((x, y), (x, y + 9), color=color, w=2.2); s.path(f"M{x-12} {y+9} H{x+12} L{x} {y+23} Z", color, 2.2, fill="#fff")
        s.text(*((x, y + 39, t, 13.5, "middle") if label == "below" else (x + 17, y + 20, t, 13.5, "start")), color=color, bold=True)

    # ------------------------------------------------------------ amplifiers and logic
    def amp(s, x, y, w=56, h=52, fill="#fff"): s.path(f"M{x} {y-h/2} V{y+h/2} L{x+w} {y} Z", fill=fill)

    def hyst(s, x, y, c=INK): s.path(f"M{x-10} {y+6} H{x+4} V{y-6} M{x-4} {y+6} V{y-6} H{x+10}", c, 1.8)

    def and_(s, x, y, w=54, h=64):
        r = h / 2; s.path(f"M{x} {y-r} H{x+w-r} a{r} {r} 0 0 1 0 {h} H{x} Z", fill="#fff", w=2.1)

    def or_(s, x, y, w=54, h=64):
        r = h / 2; s.path(f"M{x} {y-r} Q{x+w*.28:.1f} {y} {x} {y+r} Q{x+w*.7:.1f} {y+r} {x+w} {y} Q{x+w*.7:.1f} {y-r} {x} {y-r} Z", fill="#fff", w=2.1)

    def summing(s, x, y, r=16):
        """Summing point of a control loop; write the signs beside the arrows."""
        s.raw(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#fff" stroke="{INK}" stroke-width="1.9"/>'); k = r * .55; s.path(f"M{x-k:.1f} {y} H{x+k:.1f} M{x} {y-k:.1f} V{y+k:.1f}", w=1.6)

    def dep(s, n, x, y1, y2, kind="V"):
        """Controlled source, a diamond. V: plus at the top. I: the current flows up. down: the current flows down."""
        m = (y1 + y2) / 2; s.pin(n + ".1", x, y1); s.pin(n + ".2", x, y2); s.poly((x, y1), (x, m - 26)); s.poly((x, m + 26), (x, y2)); s.path(f"M{x} {m-26} L{x+24} {m} L{x} {m+26} L{x-24} {m} Z", fill="#fff")
        if kind == "V": s.path(f"M{x-5} {m-11} h10 M{x} {m-16} v10 M{x-5} {m+11} h10", w=1.7)
        elif kind == "down": s.path(f"M{x} {m-14} V{m+6}", w=1.9); s.path(f"M{x} {m+15} l5 -10 h-10 Z", fill=INK, w=1)
        else: s.path(f"M{x} {m+14} V{m-6}", w=1.9); s.path(f"M{x} {m-15} l5 10 h-10 Z", fill=INK, w=1)

    def block(s, x, y, w, h, lines, fill="#fff"):
        s.raw(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{fill}" stroke="{INK}" stroke-width="1.9"/>')
        for i, t in enumerate(lines): s.text(x + w / 2, y + h / 2 + 5 + (i - (len(lines) - 1) / 2) * 18, t.lstrip("*"), 14, bold=t.startswith("*"))

    def bubble(s, x, y): s.raw(f'<circle cx="{x}" cy="{y}" r="4.6" fill="#fff" stroke="{INK}" stroke-width="1.9"/>')

    # ------------------------------------------------------------ netlist
    def netlist(s):
        """Groups of pin names that are connected. Stops if a T-joint has no dot or a pin hangs in the air."""
        pts = {p for q in s.segs for p in q} | set(s.pins.values()) | s.dots; up = {p: p for p in pts}

        def f(p):
            while up[p] != p: p = up[p]
            return p

        def on(p, a, b): return min(a[0], b[0]) <= p[0] <= max(a[0], b[0]) and min(a[1], b[1]) <= p[1] <= max(a[1], b[1]) and (b[0] - a[0]) * (p[1] - a[1]) == (b[1] - a[1]) * (p[0] - a[0])
        for a, b in s.segs:
            up[f(a)] = f(b)
            for p in pts:
                if p not in (a, b) and on(p, a, b): assert p in s.dots, f"{s.title}: joint at {p} without a dot"; up[f(p)] = f(a)
        ends = [p for q in s.segs for p in q] + list(s.pins.values())
        for p in set(ends):
            if ends.count(p) > 2: assert p in s.dots, f"{s.title}: {ends.count(p)} ends meet at {p} without a dot"
        for n, p in s.pins.items(): assert ends.count(p) > 1 or p in s.dots, f"{s.title}: {n} at {p} is not connected"
        g = {}
        for n, p in s.pins.items(): g.setdefault(f(p), set()).add(n)
        return list(g.values())
