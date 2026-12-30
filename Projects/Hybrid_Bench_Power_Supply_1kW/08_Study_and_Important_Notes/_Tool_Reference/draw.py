"""Small vector drawing helpers for the HBPS guides: boxes, diamonds, arrows and line plots as SVG text."""
from html import escape

KIND = {  # fill, line
    "hot": ("#fde8e4", "#b3261e"), "bus": ("#e3eefb", "#1f5fae"), "bat": ("#e5f4e8", "#267a3e"),
    "out": ("#f0e8fa", "#6b3fa0"), "ctl": ("#eef1f5", "#4a5765"), "ask": ("#fdf3dc", "#b07600"),
    "bad": ("#fbd9d5", "#8f1d16"), "new": ("#dff5f3", "#0b7a75"),
}
INK = "#1c2430"


class Pic:
    def __init__(self, w, h, title):
        self.w, self.h, self.title, self.o, self.top = w, h, title, [], []

    def text(self, x, y, s, size=15, anchor="middle", color=INK, bold=False, halo=False, layer=None):
        a = f'x="{x:.1f}" y="{y:.1f}" font-size="{size}" text-anchor="{anchor}"' + (' font-weight="600"' if bold else "")
        out = self.top if halo or layer == "top" else self.o
        if halo:
            out.append(f'<text {a} fill="#fff" stroke="#fff" stroke-width="5" stroke-linejoin="round">{escape(s)}</text>')
        out.append(f'<text {a} fill="{color}">{escape(s)}</text>')

    def _lines(self, cx, cy, lines, size, color=INK):
        lines = lines if isinstance(lines, list) else [lines]
        step = size * 1.24
        y = cy - step * (len(lines) - 1) / 2 + size * 0.35
        for i, s in enumerate(lines):
            self.text(cx, y + i * step, s.lstrip("*"), size if s.startswith("*") or i == 0 else size - 1.5, bold=s.startswith("*"), color=color)

    def box(self, x, y, w, h, lines, kind="ctl", size=15, dash=False):
        f, l = KIND[kind]
        self.o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="7" fill="{f}" stroke="{l}" stroke-width="1.8"' + (' stroke-dasharray="6 4"' if dash else "") + "/>")
        self._lines(x + w / 2, y + h / 2, lines, size)

    def diamond(self, cx, cy, w, h, lines, kind="ask", size=15):
        f, l = KIND[kind]
        self.o.append(f'<path d="M{cx} {cy-h/2} L{cx+w/2} {cy} L{cx} {cy+h/2} L{cx-w/2} {cy} Z" fill="{f}" stroke="{l}" stroke-width="1.8"/>')
        self._lines(cx, cy, lines, size)

    def line(self, pts, color=INK, width=1.8, dash=None, head=True, tail=False):
        d = "M" + " L".join(f"{x:.1f} {y:.1f}" for x, y in pts)
        self.o.append(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}"' + (f' stroke-dasharray="{dash}"' if dash else "") + "/>")
        if head:
            self._head(pts[-2], pts[-1], color)
        if tail:
            self._head(pts[1], pts[0], color)

    def _head(self, a, b, color):
        dx, dy = b[0] - a[0], b[1] - a[1]
        n = (dx * dx + dy * dy) ** 0.5 or 1
        ux, uy = dx / n, dy / n
        x, y = b
        self.o.append(f'<path d="M{x:.1f} {y:.1f} L{x-10*ux-4.5*uy:.1f} {y-10*uy+4.5*ux:.1f} L{x-10*ux+4.5*uy:.1f} {y-10*uy-4.5*ux:.1f} Z" fill="{color}"/>')

    def dot(self, x, y, color=INK, r=3.6):
        self.o.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>')

    def raw(self, s):
        self.o.append(s)

    def svg(self):
        return (f'<svg viewBox="0 0 {self.w} {self.h}" role="img" aria-label="{escape(self.title)}" xmlns="http://www.w3.org/2000/svg" '
                f'font-family="Segoe UI, Arial, sans-serif">' + "".join(self.o) + "".join(self.top) + "</svg>")


def plot(title, panels, x0, x1, xlabel, xticks, w=900, ph=118, marks=(), xfmt=str, shades=()):
    """panels: dict(label, unit, lo, hi, ticks, series=[(xs, ys, color, name)], limits=[(y, text)], h, bands, notes=[(x, y, text, dx, dy, anchor, color)]); shades: (x0, x1, fill)"""
    left, right, gap, top = 86, 18, 24, 34 if marks else 14
    hs = [q.get("h", ph) for q in panels]
    H = top + sum(hs) + gap * (len(hs) - 1) + 48
    g = Pic(w, H, title)
    X = lambda t: left + (t - x0) / (x1 - x0) * (w - left - right)
    y = top
    for q, h in zip(panels, hs):
        Y = lambda v, y=y, h=h, q=q: y + h - (v - q["lo"]) / (q["hi"] - q["lo"]) * h
        for a, b, color, name in q.get("bands", []):
            a, b = max(a, x0), min(b, x1)
            if b <= a:
                continue
            f, l = KIND[color] if isinstance(color, str) else color
            g.raw(f'<rect x="{X(a):.1f}" y="{y}" width="{X(b)-X(a):.1f}" height="{h}" fill="{f}" stroke="{l}" stroke-width="1"/>')
            if X(b) - X(a) > 7.2 * len(name):
                g.text((X(a) + X(b)) / 2, y + h / 2 + 5, name, 13.5, color=INK if isinstance(color, str) else l, bold=not isinstance(color, str))
        if "bands" not in q:
            for a, b, f in shades:
                a, b = max(a, x0), min(b, x1)
                if b > a: g.raw(f'<rect x="{X(a):.1f}" y="{y}" width="{X(b)-X(a):.1f}" height="{h}" fill="{f}"/>')
            for v in q["ticks"]:
                g.raw(f'<path d="M{left} {Y(v):.1f} H{w-right}" stroke="#dde3ea" stroke-width="1"/>')
                g.text(left - 7, Y(v) + 4.5, f"{v:g}", 13, "end", "#46525f")
            for t in xticks:
                g.raw(f'<path d="M{X(t):.1f} {y} V{y+h}" stroke="#eef1f5" stroke-width="1"/>')
            for v, s, *dy in q.get("limits", []):
                g.raw(f'<path d="M{left} {Y(v):.1f} H{w-right}" stroke="#b3261e" stroke-width="1.3" stroke-dasharray="7 5"/>')
                g.text(w - right - 5, Y(v) + (dy[0] if dy else -5), s, 13, "end", "#b3261e", halo=True)
            for xs, ys, color, name in q["series"]:
                pts = " ".join(f"{X(a):.1f},{Y(min(max(b, q['lo']), q['hi'])):.1f}" for a, b in zip(xs, ys) if x0 <= a <= x1)
                g.raw(f'<polyline points="{pts}" fill="none" stroke="{color}" stroke-width="2" stroke-linejoin="round"/>')
            g.raw(f'<rect x="{left}" y="{y}" width="{w-left-right}" height="{h}" fill="none" stroke="#8a96a3" stroke-width="1"/>')
            for a, v, s, dx, dy, an, c in q.get("notes", []):
                g.top.append(f'<circle cx="{X(a):.1f}" cy="{Y(v):.1f}" r="4" fill="{c}" stroke="#fff" stroke-width="1.4"/>'); g.text(X(a) + dx, Y(v) + dy, s, 13, an, c, True, halo=True)
            names = [(n, c) for *_, c, n in q["series"] if n]
            for i, (n, c) in enumerate(names):
                g.text(left + 8 + q.get("name_x", 0) * (w - left - right), y + 17 + 17 * i, n, 13.5, "start", c, True, halo=True)
        lab = q["label"] + (f" ({q['unit']})" if q.get("unit") else "")
        g.raw(f'<text transform="translate(17 {y+h/2:.1f}) rotate(-90)" font-size="13.5" text-anchor="middle" fill="{INK}">{escape(lab)}</text>')
        y += h + gap
    yb = y - gap
    for t in xticks:
        g.text(X(t), yb + 19, xfmt(t), 13, color="#46525f")
    g.text((left + w - right) / 2, yb + 39, xlabel, 14)
    for i, (t, s) in enumerate(marks):
        g.raw(f'<path d="M{X(t):.1f} {top-6} V{yb}" stroke="#0b7a75" stroke-width="1.4" stroke-dasharray="4 4"/>')
        g.text(X(t), top - 12, s, 13.5, color="#0b7a75", bold=True)
    return g.svg()
