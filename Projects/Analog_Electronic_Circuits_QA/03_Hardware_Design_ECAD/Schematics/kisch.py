"""Tiny KiCad schematic writer.

Copies real symbols from the installed KiCad libraries into a .kicad_sch file,
places them, and wires them by their true pin coordinates, so the result opens
in KiCad and renders exactly like a KiCad/Altium-style schematic.
"""
from __future__ import annotations

import math
import re
import subprocess
import uuid as _uuid
from pathlib import Path

KICAD = Path(r"C:\Program Files\KiCad\10.0")
SYMLIB = KICAD / "share" / "kicad" / "symbols"
CLI = KICAD / "bin" / "kicad-cli.exe"
GRID = 1.27


# ----------------------------------------------------------------------------- s-expressions
def tokenize(text: str):
    for m in re.finditer(r'\(|\)|"(?:\\.|[^"\\])*"|[^\s()]+', text):
        yield m.group(0)


def parse(text: str):
    stack, cur = [], []
    for tok in tokenize(text):
        if tok == "(":
            stack.append(cur)
            cur = []
        elif tok == ")":
            done = cur
            cur = stack.pop()
            cur.append(done)
        else:
            cur.append(tok)
    return cur[0]


def dump(node, indent=0) -> str:
    if not isinstance(node, list):
        return node
    pad = "  " * indent
    if all(not isinstance(x, list) for x in node):
        return "(" + " ".join(node) + ")"
    parts = []
    for x in node:
        parts.append(dump(x, indent + 1) if isinstance(x, list) else x)
    head = [p for p in parts if not p.startswith("(")] if False else None
    out = "(" + parts[0]
    for x, p in zip(node[1:], parts[1:]):
        out += ("\n" + pad + "  " + p) if isinstance(x, list) else (" " + p)
    return out + ")"


def q(s: str) -> str:
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def uid() -> str:
    return str(_uuid.uuid4())


# ----------------------------------------------------------------------------- library
_LIBS: dict[str, list] = {}


def lib_symbol(lib_id: str) -> list:
    lib, name = lib_id.split(":")
    if lib not in _LIBS:
        _LIBS[lib] = parse((SYMLIB / f"{lib}.kicad_sym").read_text(encoding="utf-8"))
    syms = {s[1].strip('"'): s for s in _LIBS[lib] if isinstance(s, list) and s[0] == "symbol"}
    sym = syms[name]
    ext = [x for x in sym if isinstance(x, list) and x[0] == "extends"]
    if ext:  # flatten: take parent graphics/pins, keep child properties
        parent = [list(x) if isinstance(x, list) else x for x in syms[ext[0][1].strip('"')]]
        pname = parent[1].strip('"')
        props = [x for x in sym if isinstance(x, list) and x[0] == "property"]
        body = [x for x in parent[2:] if not (isinstance(x, list) and x[0] == "property")]
        for b in body:
            if isinstance(b, list) and b[0] == "symbol":
                b[1] = q(b[1].strip('"').replace(pname, name, 1))
        sym = ["symbol", q(name)] + [x for x in sym[2:] if not (isinstance(x, list) and x[0] == "extends")
                                     and not (isinstance(x, list) and x[0] == "property")] + props + body
    return sym


def pins_of(sym: list) -> dict[str, tuple[float, float]]:
    pins = {}

    def walk(n):
        for x in n:
            if isinstance(x, list):
                if x[0] == "pin":
                    at = next(y for y in x if isinstance(y, list) and y[0] == "at")
                    num = next(y for y in x if isinstance(y, list) and y[0] == "number")[1].strip('"')
                    name = next(y for y in x if isinstance(y, list) and y[0] == "name")[1].strip('"')
                    pins[num] = (float(at[1]), float(at[2]))
                    pins.setdefault(name, (float(at[1]), float(at[2])))
                else:
                    walk(x)
    walk(sym)
    return pins


# ----------------------------------------------------------------------------- schematic
class Part:
    def __init__(self, sch, lib_id, ref, value, at, rot, pins):
        self.sch, self.lib_id, self.ref, self.value = sch, lib_id, ref, value
        self.at, self.rot, self._pins = at, rot, pins

    def pin(self, key: str):
        px, py = self._pins[str(key)]
        a = math.radians(self.rot)
        rx = px * math.cos(a) - py * math.sin(a)
        ry = px * math.sin(a) + py * math.cos(a)
        return (round(self.at[0] + rx, 3), round(self.at[1] - ry, 3))


class Schematic:
    def __init__(self, name: str, title: str = ""):
        self.name, self.title = name, title
        self.root = uid()
        self.libs: dict[str, list] = {}
        self.items: list[str] = []
        self.pts: list[tuple[float, float]] = []
        self.nref: dict[str, int] = {}

    # -- placement ------------------------------------------------------------------
    def part(self, lib_id, ref, value, at, rot=0, ref_at=None, val_at=None, hide_ref=False, hide_val=False,
             justify="left"):
        if lib_id not in self.libs:
            s = [list(x) if isinstance(x, list) else x for x in lib_symbol(lib_id)]
            s[1] = q(lib_id)
            self.libs[lib_id] = s
        pins = pins_of(self.libs[lib_id])
        p = Part(self, lib_id, ref, value, at, rot, pins)
        x, y = at
        vertical = rot % 180 == 0
        if ref_at is None:
            ref_at = (x + 2.54, y - 1.27) if vertical else (x, y - 3.3)
        if val_at is None:
            val_at = (x + 2.54, y + 1.27) if vertical else (x, y + 3.3)
        jl = f"(justify {justify})" if vertical or justify != "left" else ""
        if not vertical and justify == "left":
            jl = ""

        fang = 0 if vertical else 90

        def prop(k, v, pos, hide=False, j=jl):
            h = " (hide yes)" if hide else ""
            if not hide and v:
                wtxt = len(v) * 1.27 * 0.8
                x0 = pos[0] - (wtxt if "right" in j else (wtxt / 2 if "left" not in j else 0))
                self.pts += [(x0, pos[1] - 1.4), (x0 + wtxt, pos[1] + 0.6)]
            return (f'(property {q(k)} {q(v)} (at {pos[0]} {pos[1]} {fang}) '
                    f'(effects (font (size 1.27 1.27)) {j}{h}))')
        pin_ids = sorted({k for k in pins if re.fullmatch(r"\d+", k)}, key=int) or list(pins)
        self.items.append(
            f'(symbol (lib_id {q(lib_id)}) (at {x} {y} {rot}) (unit 1) (exclude_from_sim no) (in_bom yes) '
            f'(on_board yes) (dnp no) (uuid {q(uid())})\n'
            f'  {prop("Reference", ref, ref_at, hide_ref)}\n  {prop("Value", value, val_at, hide_val)}\n'
            f'  {prop("Footprint", "", (x, y), True)}\n  {prop("Datasheet", "", (x, y), True)}\n'
            + "".join(f'  (pin {q(n)} (uuid {q(uid())}))\n' for n in pin_ids)
            + f'  (instances (project {q(self.name)} (path {q("/" + self.root)} (reference {q(ref)}) (unit 1)))))')
        self.pts += [at] + [p.pin(k) for k in pin_ids]
        return p

    def gnd(self, at):
        n = self.nref.get("#PWR", 0) + 1
        self.nref["#PWR"] = n
        self.part("power:GND", f"#PWR0{n}", "GND", at, 0, ref_at=(at[0], at[1] + 5), val_at=(at[0], at[1] + 3.8),
                  hide_ref=True, justify="")
        return at

    # -- wiring ---------------------------------------------------------------------
    def wire(self, *pts, mode="hv"):
        """Orthogonal polyline through the given points (pins or (x, y))."""
        path = [pts[0]]
        for b in pts[1:]:
            a = path[-1]
            if a[0] != b[0] and a[1] != b[1]:
                path.append((b[0], a[1]) if mode == "hv" else (a[0], b[1]))
            path.append(b)
        for a, b in zip(path, path[1:]):
            if a != b:
                self.items.append(f'(wire (pts (xy {a[0]} {a[1]}) (xy {b[0]} {b[1]})) '
                                  f'(stroke (width 0) (type default)) (uuid {q(uid())}))')
        self.pts += path

    def dot(self, *pts):
        for p in pts:
            self.items.append(f'(junction (at {p[0]} {p[1]}) (diameter 0) (color 0 0 0 0) (uuid {q(uid())}))')

    def label(self, text, at, angle=0, justify="left bottom"):
        wl = len(text) * 1.27 * 0.8
        if angle == 0:
            self.pts += [(at[0] + wl + 1, at[1] - 1.5)]
        elif angle == 180:
            self.pts += [(at[0] - wl - 1, at[1] - 1.5)]
        else:
            self.pts += [(at[0] - 1.5, at[1] - wl - 1)]
        self.items.append(f'(label {q(text)} (at {at[0]} {at[1]} {angle}) (fields_autoplaced yes) '
                          f'(effects (font (size 1.27 1.27)) (justify {justify})) (uuid {q(uid())}))')
        self.pts.append(at)

    def text(self, text, at, size=1.27, justify="left", italic=False, color=None, top=False):
        it = " italic" if italic else ""
        col = f" (color {color[0]} {color[1]} {color[2]} 1)" if color else ""
        self.items.append(f'(text {q(text)} (exclude_from_sim no) (at {at[0]} {at[1]} 0) '
                          f'(effects (font (size {size} {size}){it}{col}) (justify {justify} {"top" if top else "bottom"})) (uuid {q(uid())}))')
        w = len(max(text.split("\n"), key=len)) * size * 0.8
        x0 = at[0] - (w if "right" in justify else 0)
        h = size * 1.6 * text.count("\n") + size
        self.pts += [(x0, at[1] + (0 if not top else h) - (h if not top else 0)), (x0 + w, at[1] + (h if top else 0))]

    def box(self, a, b, dashed=False):
        t = "dash" if dashed else "default"
        self.items.append(f'(rectangle (start {a[0]} {a[1]}) (end {b[0]} {b[1]}) '
                          f'(stroke (width 0.254) (type {t})) (fill (type none)) (uuid {q(uid())}))')
        self.pts += [a, b]

    # -- output ---------------------------------------------------------------------
    def save(self, path: Path):
        libs = "\n".join("    " + dump(s, 2) for s in self.libs.values())
        body = "\n  ".join(self.items)
        tb = f'(title_block (title {q(self.title)}))' if self.title else ""
        path.write_text(
            f'(kicad_sch (version 20231120) (generator "eeschema") (generator_version "8.0") '
            f'(uuid {q(self.root)}) (paper "A4") {tb}\n'
            f'  (lib_symbols\n{libs})\n  {body}\n'
            f'  (sheet_instances (path "/" (page "1"))))\n', encoding="utf-8")
        return path

    def bbox(self, margin=4.0):
        xs = [p[0] for p in self.pts]
        ys = [p[1] for p in self.pts]
        return min(xs) - margin, min(ys) - margin, max(xs) + margin, max(ys) + margin


def export_svg(sch: Schematic, sch_path: Path, out_svg: Path, margin=5.0):
    """Render with kicad-cli and crop the A4 page to the drawing."""
    import tempfile
    tmp = Path(tempfile.mkdtemp(prefix="kisch_"))
    subprocess.run([str(CLI), "sch", "export", "svg", "--exclude-drawing-sheet", "--no-background-color",
                    "-o", str(tmp), str(sch_path)], check=True, capture_output=True)
    svg = (tmp / (sch_path.stem + ".svg")).read_text(encoding="utf-8")
    m = re.search(r'viewBox="([\d.\-]+) ([\d.\-]+) ([\d.\-]+) ([\d.\-]+)"', svg)
    wmm = float(re.search(r'width="([\d.]+)mm"', svg).group(1))
    k = float(m.group(3)) / wmm                     # svg units per mm
    x0, y0, x1, y1 = sch.bbox(margin)
    vb = f'{x0 * k:.1f} {y0 * k:.1f} {(x1 - x0) * k:.1f} {(y1 - y0) * k:.1f}'
    svg = re.sub(r'viewBox="[^"]+"', f'viewBox="{vb}"', svg, count=1)
    svg = re.sub(r'width="[\d.]+mm"', f'width="{x1 - x0:.2f}mm"', svg, count=1)
    svg = re.sub(r'height="[\d.]+mm"', f'height="{y1 - y0:.2f}mm"', svg, count=1)
    out_svg.write_text(svg, encoding="utf-8")
    return out_svg


def erc(sch_path: Path) -> str:
    rpt = sch_path.with_suffix(".erc.rpt")
    subprocess.run([str(CLI), "sch", "erc", "-o", str(rpt), str(sch_path)], capture_output=True)
    return rpt.read_text(encoding="utf-8", errors="replace") if rpt.exists() else "(no report)"
