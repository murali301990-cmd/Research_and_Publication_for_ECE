"""Generate the KiCad schematics for part 5 ("Circuit Diagram") of the Chapter 14 questions.

    python schematics/make_schematics_ch14.py          # all
    python schematics/make_schematics_ch14.py 2 9      # only Q14.2 and Q14.9

Writes schematics/kicad/q14_N.kicad_sch (open in KiCad 10) and the cropped
SVG render diagrams/schematics/q14_N.svg used by the book.  Each sheet is run
through KiCad ERC; unconnected pins are reported.
"""
import sys
from pathlib import Path

import kisch

HERE = Path(__file__).resolve().parent
KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)   # dark blue note colour (r, g, b)
CH = 14
BUILD = {}


def note(s, txt, at, **kw):
    s.text(txt, at, size=1.27, color=NOTE, italic=True, **kw)


# ---------------------------------------------------------------------------- small helpers
def pwr(s, name, at, rot=0):
    """Power symbol (power:+3V3, +5V, -5V, GND ...) whose pin is at `at`."""
    n = s.nref.get("#PWR", 0) + 1
    s.nref["#PWR"] = n
    vy = at[1] - 3.81 if rot == 0 else at[1] + 3.81
    s.part(f"power:{name}", f"#PWR0{n}", name, at, rot, ref_at=(at[0], at[1] + 5), val_at=(at[0], vy),
           hide_ref=True, justify="")
    return at


def gnd_up(s, at):
    """Ground symbol pointing up (pin at `at`, body above it)."""
    n = s.nref.get("#PWR", 0) + 1
    s.nref["#PWR"] = n
    s.part("power:GND", f"#PWR0{n}", "GND", at, 180, ref_at=(at[0], at[1] - 7), val_at=(at[0], at[1] - 4.6),
           hide_ref=True, justify="")
    return at


def nc(s, p):
    """KiCad no-connect flag on an unused pin."""
    s.items.append(f'(no_connect (at {p[0]} {p[1]}) (uuid "{kisch.uid()}"))')


def hres(s, ref, val, x, y, **kw):
    """Horizontal resistor centred at (x, y); pins at x -/+ 3.81."""
    return s.part("Device:R", ref, val, (x, y), rot=90, **kw)


def src(s, ref, val, x, y, kind="VPULSE"):
    """Vertical source with its + pin at (x, y - 5.08), - pin grounded; label on the left."""
    v = s.part(f"Simulation_SPICE:{kind}", ref, val, (x, y), ref_at=(x - 2.54, y - 1.27), val_at=(x - 2.54, y + 1.27), justify="right")
    s.wire(v.pin("2"), (x, y + 7.62)); s.gnd((x, y + 7.62))
    return v.pin("1")


def buf125(s, ref, at, val="74LVC1G125"):
    """Tri-state buffer: returns part; ~OE pin '1' (top), input '2', output '4'."""
    u = s.part("74xGxx:74LVC1G125", ref, val, at, ref_at=(at[0] + 2.54, at[1] - 12.7), val_at=(at[0] + 2.54, at[1] + 12.7))
    pwr(s, "+3V3", u.pin("VCC")); s.gnd(u.pin("GND"))
    return u


# ---------------------------------------------------------------------------- Q14.1
def q1():
    s = kisch.Schematic("q14_1", "Q14.1 bus read timing")
    p = src(s, "V1", "SRAM D0, t_acc 70 ns", 17.78, 55.88)
    r = hres(s, "R1", "30Ω driver", 30.48, 48.26); c = s.part("Device:C", "C1", "60pF bus + inputs", (45.72, 55.88))
    s.wire(p, (17.78, 48.26), r.pin("1")); s.wire(r.pin("2"), (60.96, 48.26)); s.wire((45.72, 48.26), c.pin("1")); s.dot((45.72, 48.26))
    s.wire(c.pin("2"), (45.72, 63.5)); s.gnd((45.72, 63.5))
    u = s.part("74xGxx:74LVC1G79", "U1", "CPU input latch", (76.2, 53.34), ref_at=(81.28, 38.1), val_at=(81.28, 68.58))
    s.wire((60.96, 48.26), u.pin("D")); pwr(s, "+3V3", u.pin("VCC")); s.gnd(u.pin("GND"))
    cp = u.pin("C"); s.wire(cp, (cp[0] - 5.08, cp[1])); s.label("CLK_20MHz", (cp[0] - 5.08, cp[1]), angle=180, justify="right bottom")
    q = u.pin("Q"); s.wire(q, (q[0] + 7.62, q[1])); s.label("D0_LATCHED", (q[0] + 7.62, q[1]))
    note(s, "the memory drives D0 70 ns after the address; the 30 Ω driver charges 60 pF (τ = 1.8 ns) so the line is valid\n"
            "at ≈ 71 ns.  The CPU latches at its clock edge (20 MHz: 50 ns) and needs ~5 ns setup: at 50 ns the\n"
            "data isn't there.  One wait state moves the latch to 100 ns: 24 ns of margin", (5.08, 81.28))
    return s


# ---------------------------------------------------------------------------- Q14.2
def q2():
    s = kisch.Schematic("q14_2", "Q14.2 bus contention")
    a = buf125(s, "U1", (40.64, 45.72), "74LVC1G125 (A, high)")
    b = buf125(s, "U2", (40.64, 81.28), "74LVC1G125 (B, low)")
    for u, lab_in, lab_oe in ((a, "A_DATA=1", "~{OE_A}"), (b, "B_DATA=0", "~{OE_B}")):
        pi = u.pin("2"); s.wire(pi, (pi[0] - 5.08, pi[1])); s.label(lab_in, (pi[0] - 5.08, pi[1]), angle=180, justify="right bottom")
        po = u.pin("1"); s.wire(po, (po[0], po[1] - 2.54), (po[0] + 5.08, po[1] - 2.54)); s.label(lab_oe, (po[0] + 5.08, po[1] - 2.54))
    s.wire(a.pin("4"), (63.5, 45.72), (63.5, 81.28), b.pin("4"))
    s.wire((63.5, 63.5), (78.74, 63.5)); s.dot((63.5, 63.5))
    c = s.part("Device:C", "C1", "30pF", (71.12, 71.12)); s.wire((71.12, 63.5), c.pin("1")); s.wire(c.pin("2"), (71.12, 78.74)); s.gnd((71.12, 78.74)); s.dot((71.12, 63.5))
    s.label("DATA_BUS", (78.74, 63.5))
    note(s, "both buffers enabled: A's output transistor sources and B's sinks through each other.  With ≈25 Ω each the\n"
            "bus sits at 1.65 V (an invalid level) and 66 mA flows from 3.3 V (≈ 0.2 W): brief overlaps during\n"
            "turn-around cause supply noise and heating; a permanent conflict (two OE bits set) can destroy drivers", (5.08, 104.14))
    return s


# ---------------------------------------------------------------------------- Q14.3
def q3():
    s = kisch.Schematic("q14_3", "Q14.3 bus crosstalk")
    p = src(s, "V1", "aggressor D1, 1 ns edge", 17.78, 45.72)
    r = hres(s, "R1", "30Ω", 30.48, 38.1); ca = s.part("Device:C", "C1", "30pF", (50.8, 45.72))
    s.wire(p, (17.78, 38.1), r.pin("1")); s.wire(r.pin("2"), (66.04, 38.1)); s.wire((50.8, 38.1), ca.pin("1")); s.dot((50.8, 38.1))
    s.wire(ca.pin("2"), (50.8, 53.34)); s.gnd((50.8, 53.34)); s.label("D1", (66.04, 38.1))
    cm = s.part("Device:C", "C2", "3pF mutual", (40.64, 50.8), ref_at=(43.18, 49.53), val_at=(43.18, 52.07))
    s.wire((40.64, 38.1), cm.pin("1")); s.dot((40.64, 38.1))
    cv = s.part("Device:C", "C3", "30pF", (50.8, 71.12)); rv = s.part("Device:R", "R2", "30Ω drv / 10k pull-down", (30.48, 71.12), ref_at=(27.94, 69.85), val_at=(27.94, 72.39), justify="right")
    s.wire(cm.pin("2"), (40.64, 63.5)); s.wire((30.48, 63.5), (66.04, 63.5)); s.wire((30.48, 63.5), rv.pin("1")); s.wire((50.8, 63.5), cv.pin("1"))
    s.dot((40.64, 63.5), (50.8, 63.5))
    s.wire(rv.pin("2"), (30.48, 78.74)); s.gnd((30.48, 78.74)); s.wire(cv.pin("2"), (50.8, 78.74)); s.gnd((50.8, 78.74))
    s.label("D2_QUIET", (66.04, 63.5))
    note(s, "the aggressor's edge pushes charge through the 3 pF into the victim: ΔV ≈ C_m/(C_m + C_v) × 3.3 V ≈ 0.3 V if\n"
            "nothing holds the victim; a 30 Ω driver holding it low shrinks the glitch to tens of mV.  A line held only by\n"
            "a pull-down (open-drain, tri-stated bus) is the vulnerable one: spacing, ground between lines, slower edges", (5.08, 91.44))
    return s


# ---------------------------------------------------------------------------- Q14.4
def q4():
    s = kisch.Schematic("q14_4", "Q14.4 floating bus line")
    a = buf125(s, "U1", (33.02, 53.34), "74LVC1G125 (OE high: off)")
    pi = a.pin("2"); s.wire(pi, (pi[0] - 5.08, pi[1])); s.label("DATA", (pi[0] - 5.08, pi[1]), angle=180, justify="right bottom")
    po = a.pin("1"); s.wire(po, (po[0], po[1] - 2.54), (po[0] + 5.08, po[1] - 2.54)); s.label("~{OE}", (po[0] + 5.08, po[1] - 2.54))
    rp = s.part("Device:R", "R1", "100k keeper", (58.42, 43.18))
    s.wire(a.pin("4"), (76.2, 53.34)); s.wire((58.42, 53.34), rp.pin("2")); s.wire(rp.pin("1"), (58.42, 33.02)); pwr(s, "+3V3", (58.42, 33.02)); s.dot((58.42, 53.34))
    cb = s.part("Device:C", "C1", "50pF", (66.04, 60.96)); s.wire((66.04, 53.34), cb.pin("1")); s.wire(cb.pin("2"), (66.04, 68.58)); s.gnd((66.04, 68.58)); s.dot((66.04, 53.34))
    inv = s.part("74xGxx:74LVC1G04", "U2", "CMOS input", (91.44, 53.34), ref_at=(96.52, 40.64), val_at=(96.52, 66.04))
    s.wire((76.2, 53.34), inv.pin("2")); pwr(s, "+3V3", inv.pin("VCC")); s.gnd(inv.pin("GND")); nc(s, inv.pin("NC"))
    o = inv.pin("4"); s.wire(o, (o[0] + 5.08, o[1])); s.label("TO_LOGIC", (o[0] + 5.08, o[1]))
    note(s, "with every driver off, the line is a 50 pF capacitor charged by leakage (tens of nA): it drifts through\n"
            "0.8-2.0 V in about a millisecond, the input reads noise and its two transistors conduct together\n"
            "(shoot-through current).  A weak pull-up or a bus-hold cell keeps the last valid level", (5.08, 81.28))
    return s


# ---------------------------------------------------------------------------- Q14.5
def q5():
    s = kisch.Schematic("q14_5", "Q14.5 power-on reset")
    pwr(s, "+3V3", (30.48, 33.02))
    r = s.part("Device:R", "R1", "47k", (30.48, 43.18)); c = s.part("Device:C", "C1", "1µF", (30.48, 63.5))
    d = s.part("Device:D_Schottky", "D1", "discharge", (40.64, 45.72), rot=90, ref_at=(44.45, 44.45), val_at=(44.45, 46.99))
    s.wire((30.48, 33.02), r.pin("1")); s.wire(r.pin("2"), (30.48, 53.34), c.pin("1")); s.wire(c.pin("2"), (30.48, 71.12)); s.gnd((30.48, 71.12))
    s.wire((30.48, 35.56), (40.64, 35.56), d.pin("K")); s.wire(d.pin("A"), (40.64, 53.34), (30.48, 53.34)); s.dot((30.48, 35.56), (30.48, 53.34))
    u = s.part("74xGxx:74LVC1G14", "U1", "Schmitt", (66.04, 53.34), ref_at=(71.12, 40.64), val_at=(71.12, 66.04))
    s.wire((40.64, 53.34), u.pin("2")); s.dot((40.64, 53.34)); pwr(s, "+3V3", u.pin("VCC")); s.gnd(u.pin("GND")); nc(s, u.pin("NC"))
    o = u.pin("4"); s.wire(o, (o[0] + 7.62, o[1])); s.label("RESET (to CPU ~RESET via inverter)", (o[0] + 7.62, o[1]))
    note(s, "RC (τ = 47 ms) holds reset after power-up while V_DD and the oscillator settle.  After a short dropout\n"
            "the 1 µF can only discharge through 47 k: it stays charged and the CPU restarts without a reset.\n"
            "D1 dumps C1 into the collapsing rail; better still, a supervisor IC with a defined threshold", (5.08, 86.36))
    return s


BUILD.update({1: q1, 2: q2, 3: q3, 4: q4, 5: q5})


def main(nums):
    KDIR.mkdir(parents=True, exist_ok=True)
    SVGDIR.mkdir(parents=True, exist_ok=True)
    for n in nums:
        s = BUILD[n]()
        p = s.save(KDIR / f"q{CH}_{n}.kicad_sch")
        rpt = kisch.erc(p)
        bad = [l for l in rpt.splitlines() if "pin_not_connected" in l or "unconnected" in l.lower()
               or "wire_dangling" in l or "label_dangling" in l]
        kisch.export_svg(s, p, SVGDIR / f"q{CH}_{n}.svg")
        print(f"Q{CH}.{n}: wrote {p.name} + svg; ERC connectivity issues: {len(bad)}")
        for l in bad:
            print("    ", l)


if __name__ == "__main__":
    main([int(a) for a in sys.argv[1:]] or sorted(BUILD))
