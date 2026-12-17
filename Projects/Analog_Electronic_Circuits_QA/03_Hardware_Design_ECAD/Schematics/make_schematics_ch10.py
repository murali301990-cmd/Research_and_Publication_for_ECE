"""Generate the KiCad schematics for part 5 ("Circuit Diagram") of the Chapter 10 questions.

    python schematics/make_schematics_ch10.py          # all
    python schematics/make_schematics_ch10.py 2 9      # only Q10.2 and Q10.9

Writes schematics/kicad/q10_N.kicad_sch (open in KiCad 10) and the cropped
SVG render diagrams/schematics/q10_N.svg used by the book.  Each sheet is run
through KiCad ERC; unconnected pins are reported.
"""
import sys
from pathlib import Path

import kisch

HERE = Path(__file__).resolve().parent
KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)   # dark blue note colour (r, g, b)
CH = 10
BUILD = {}


def note(s, txt, at, **kw):
    s.text(txt, at, size=1.27, color=NOTE, italic=True, **kw)


# ---------------------------------------------------------------------------- small helpers
def pwr(s, name, at, rot=0):
    """Power symbol (power:+3V3, +5V ...) whose pin is at `at`."""
    n = s.nref.get("#PWR", 0) + 1
    s.nref["#PWR"] = n
    vy = at[1] - 3.81 if rot == 0 else at[1] + 3.81
    s.part(f"power:{name}", f"#PWR0{n}", name, at, rot, ref_at=(at[0], at[1] + 5), val_at=(at[0], vy),
           hide_ref=True, justify="")
    return at


def hres(s, ref, val, x, y, **kw):
    """Horizontal resistor centred at (x, y); pins at x -/+ 3.81."""
    return s.part("Device:R", ref, val, (x, y), rot=90, **kw)


def hcap(s, ref, val, x, y, **kw):
    return s.part("Device:C", ref, val, (x, y), rot=90, **kw)


def nc(s, at):
    s.items.append(f'(no_connect (at {at[0]} {at[1]}) (uuid "{kisch.uid()}"))')


def ic(s, sym, ref, val, at, rail="+3V3", **kw):
    """74xGxx single gate with its VCC tied to `rail` and GND to ground; NC pin flagged."""
    kw.setdefault("ref_at", (at[0] + 2.54, at[1] - 6.35))
    kw.setdefault("val_at", (at[0] + 2.54, at[1] + 6.35))
    p = s.part(f"74xGxx:{sym}", ref, val, at, **kw)
    pins = kisch.pins_of(s.libs[f"74xGxx:{sym}"])
    pwr(s, rail, p.pin("VCC")); s.gnd(p.pin("GND"))
    if "NC" in pins:
        nc(s, p.pin("NC"))
    return p


def cap_gnd(s, ref, val, at, **kw):
    """Vertical capacitor whose top pin is at `at`, bottom to ground."""
    c = s.part("Device:C", ref, val, (at[0], at[1] + 3.81), **kw)
    s.gnd(c.pin("2"))
    return c


def res_gnd(s, ref, val, at, **kw):
    r = s.part("Device:R", ref, val, (at[0], at[1] + 3.81), **kw)
    s.gnd(r.pin("2"))
    return r


def src(s, sym, ref, val, at, **kw):
    """Source (VPULSE, VSIN, VDC ...) with its - pin grounded; returns the part (pin 1 = +)."""
    kw.setdefault("ref_at", (at[0] - 2.54, at[1] - 1.27))
    kw.setdefault("val_at", (at[0] - 2.54, at[1] + 1.27))
    kw.setdefault("justify", "right")
    v = s.part(f"Simulation_SPICE:{sym}", ref, val, at, **kw)
    s.gnd(v.pin("2"))
    return v


def mirror_x(s, part):
    """Flip the last placed part top-to-bottom (KiCad 'mirror x'); its pin coordinates follow."""
    s.items[-1] = s.items[-1].replace(f"(at {part.at[0]} {part.at[1]} {part.rot}) (unit 1)",
                                      f"(at {part.at[0]} {part.at[1]} {part.rot}) (mirror x) (unit 1)", 1)
    part._pins = {k: (v[0], -v[1]) for k, v in part._pins.items()}
    return part


def pmos(s, ref, val, at, **kw):
    """P-MOSFET drawn with its source on top (mirrored Device:Q_PMOS)."""
    return mirror_x(s, s.part("Device:Q_PMOS", ref, val, at, **kw))


def cmos_inv(s, n, x, y, rail="+3V3", ron=""):
    """Transistor-level CMOS inverter, gates joined at (x - 7.62, y), output at (x + 2.54, y)."""
    p = pmos(s, f"Q{n}", f"PMOS {ron}".strip(), (x, y - 7.62), ref_at=(x + 5.08, y - 8.89), val_at=(x + 5.08, y - 6.35))
    q = s.part("Device:Q_NMOS", f"Q{n + 1}", f"NMOS {ron}".strip(), (x, y + 7.62), ref_at=(x + 5.08, y + 6.35), val_at=(x + 5.08, y + 8.89))
    s.wire(p.pin("D"), q.pin("D")); s.wire(p.pin("S"), (x + 2.54, y - 15.24)); pwr(s, rail, (x + 2.54, y - 15.24)); s.gnd(q.pin("S"))
    s.wire(p.pin("G"), (x - 7.62, y - 7.62), (x - 7.62, y + 7.62), q.pin("G"))
    s.dot((x - 7.62, y), (x + 2.54, y))
    return (x - 7.62, y), (x + 2.54, y)


# ---------------------------------------------------------------------------- Q10.1
def q1():
    s = kisch.Schematic("q10_1", "Q10.1 CMOS inverter transfer curve")
    v = src(s, "VDC", "V1", "0→3.3V ramp", (25.4, 55.88))
    i, o = cmos_inv(s, 1, 50.8, 50.8, ron="25Ω")
    s.wire(v.pin("1"), (25.4, 50.8), i)
    s.wire(o, (68.58, 50.8)); r = res_gnd(s, "R1", "1M", (68.58, 50.8))
    s.label("VOUT", (60.96, 50.8))
    note(s, "same circuit at V_DD = 3.3 V and 5 V; V_in swept slowly, I_DD measured in the PMOS source\n"
            "switching point V_M = V_DD/2 for matched devices; V_IL, V_IH where the slope is -1", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q10.2
def q2():
    s = kisch.Schematic("q10_2", "Q10.2 diode-AND cascade")
    v = src(s, "VPULSE", "V1", "A: 5V/0V", (20.32, 58.42))
    ra = hres(s, "R1", "50Ω", 30.48, 50.8); s.wire(v.pin("1"), (20.32, 50.8), ra.pin("1"))
    prev = ra.pin("2"); x = 45.72
    for k in range(3):
        d = s.part("Device:D", f"D{2 * k + 1}", "1N4148", (x, 50.8), ref_at=(x, 46.99), val_at=(x, 54.61))
        db = s.part("Device:D", f"D{2 * k + 2}", "", (x, 40.64), ref_at=(x, 36.83), hide_val=True)
        rp = s.part("Device:R", f"R{k + 2}", "10k", (x + 7.62, 33.02))
        s.wire(prev, d.pin("K")); s.wire(d.pin("A"), (x + 7.62, 50.8)); s.wire(db.pin("A"), (x + 7.62, 40.64))
        s.wire(rp.pin("2"), (x + 7.62, 50.8)); s.dot((x + 7.62, 40.64), (x + 7.62, 50.8))
        s.wire(db.pin("K"), (x - 5.08, 40.64)); pwr(s, "+5V", (x - 5.08, 40.64))
        pwr(s, "+5V", rp.pin("1"))
        s.label(f"X{k + 1}", (x + 7.62, 50.8))
        prev = (x + 7.62, 50.8); x += 27.94
    s.wire(prev, (prev[0] + 7.62, 50.8)); c = cap_gnd(s, "C1", "10pF", (prev[0] + 7.62, 50.8))
    note(s, "each stage: output LOW = (input LOW) + one diode drop;  the second input of every gate is held HIGH\n"
            "LOW levels: 0.68 V, 1.29 V, 1.90 V;  an active gate (transistor) would restore the level", (15.24, 76.2))
    return s


# ---------------------------------------------------------------------------- Q10.3
def q3():
    s = kisch.Schematic("q10_3", "Q10.3 skewed 4-bit bus")
    for k, (cv, y) in enumerate([("10pF", 38.1), ("25pF", 53.34), ("45pF", 68.58), ("70pF", 83.82)]):
        v = src(s, "VPULSE", f"V{k + 1}", f"bit {k}", (25.4, y + 5.08))
        r = hres(s, f"R{k + 1}", "50Ω", 38.1, y)
        s.wire(v.pin("1"), r.pin("1")); s.wire(r.pin("2"), (55.88, y))
        cap_gnd(s, f"C{k + 1}", cv, (55.88, y)); s.wire((55.88, y), (66.04, y)); s.dot((55.88, y))
        s.label(f"RX_B{k}", (66.04, y))
    note(s, "the counter steps 0111 → 1000 (binary) or 0100 → 1100 (Gray) at t = 0;\n"
            "unequal line loads skew the bits by up to 2 ns at the 1.65 V receiver threshold", (17.78, 106.68))
    return s


# ---------------------------------------------------------------------------- Q10.4
def q4():
    s = kisch.Schematic("q10_4", "Q10.4 NMOS pull-up vs CMOS")
    v = src(s, "VPULSE", "V1", "1 MHz 0-3.3V", (20.32, 60.96))
    s.wire(v.pin("1"), (20.32, 50.8), (33.02, 50.8))
    rp = s.part("Device:R", "R1", "1k / 10k", (45.72, 38.1)); pwr(s, "+3V3", rp.pin("1"))
    q = s.part("Device:Q_NMOS", "Q1", "NMOS", (43.18, 50.8), ref_at=(48.26, 49.53), val_at=(48.26, 52.07))
    s.wire(q.pin("G"), (33.02, 50.8)); s.wire(rp.pin("2"), q.pin("D")); s.gnd(q.pin("S"))
    s.wire((45.72, 43.18), (55.88, 43.18)); cap_gnd(s, "C1", "20pF", (55.88, 43.18)); s.dot((45.72, 43.18))
    s.label("OUT_NMOS", (58.42, 43.18)); s.wire((55.88, 43.18), (58.42, 43.18)); s.dot((55.88, 43.18))
    u = ic(s, "74LVC1G04", "U1", "74LVC1G04", (88.9, 50.8))
    s.wire((33.02, 50.8), (33.02, 25.4), (73.66, 25.4), (73.66, 50.8), u.pin("2")); s.dot((33.02, 50.8))
    s.wire(u.pin("4"), (109.22, 50.8)); cap_gnd(s, "C2", "20pF", (109.22, 50.8)); s.wire((109.22, 50.8), (114.3, 50.8)); s.dot((109.22, 50.8))
    s.label("OUT_CMOS", (114.3, 50.8))
    note(s, "pull-up logic: static current 3.3 V/R whenever OUT is LOW, and a rise time of 2.2 R C;\n"
            "CMOS: no static current, P = C V² f only", (17.78, 81.28))
    return s


# ---------------------------------------------------------------------------- Q10.5
def q5():
    s = kisch.Schematic("q10_5", "Q10.5 bipolar ADC codes")
    v = src(s, "VSIN", "V1", "±0.9V 1kHz", (22.86, 58.42))
    r = hres(s, "R1", "100Ω", 35.56, 50.8); s.wire(v.pin("1"), (22.86, 50.8), r.pin("1"))
    sw = s.part("Switch:SW_SPST", "SW1", "S/H switch 20kS/s", (50.8, 50.8), ref_at=(50.8, 44.45), val_at=(50.8, 46.99))
    s.wire(r.pin("2"), sw.pin("1")); s.wire(sw.pin("2"), (63.5, 50.8)); cap_gnd(s, "C1", "1nF", (63.5, 50.8))
    s.wire((63.5, 50.8), (73.66, 50.8)); s.dot((63.5, 50.8)); s.label("ADC_IN (±1.024 V, 12 bit)", (73.66, 50.8))
    note(s, "two's complement: −2048 ... +2047, MSB = sign;  offset binary = code + 2048 (MSB inverted)\n"
            "read as unsigned, a tiny negative input (−22) appears as 4074: near full scale", (17.78, 76.2))
    return s


BUILD.update({1: q1, 2: q2, 3: q3, 4: q4, 5: q5})


def side(s, name, at):
    """Power or ground symbol pointing left, pin at `at` (for pins tied off at the side of an IC)."""
    n = s.nref.get("#PWR", 0) + 1
    s.nref["#PWR"] = n
    rot = 270 if name == "GND" else 90
    s.part(f"power:{name}", f"#PWR0{n}", name, at, rot, ref_at=(at[0] - 6, at[1]), val_at=(at[0] - 5.5, at[1]),
           hide_ref=True, hide_val=True, justify="")
    return at

# ---------------------------------------------------------------------------- Q10.6
def q6():
    s = kisch.Schematic("q10_6", "Q10.6 output drive")
    u1 = ic(s, "74LVC1G04", "U1", "74HC1G04 (5V) / 74LVC1G04", (50.8, 50.8), ref_at=(53.34, 44.45), val_at=(53.34, 58.42))
    s.wire(u1.pin("2"), (30.48, 50.8)); s.gnd((30.48, 50.8))
    s.wire(u1.pin("4"), (76.2, 50.8), i1.pin("1")) if False else None; s.label("OUT_H", (68.58, 50.8))
    i1 = s.part("Simulation_SPICE:IDC", "I1", "0-40mA load", (86.36, 58.42), ref_at=(88.9, 57.15), val_at=(88.9, 59.69))
    s.wire(i1.pin("2"), (86.36, 66.04)); s.gnd((86.36, 66.04)); s.wire(u1.pin("4"), (86.36, 50.8), i1.pin("1"))
    u2 = ic(s, "74LVC1G04", "U2", "same part, input HIGH", (50.8, 91.44), ref_at=(53.34, 85.09), val_at=(53.34, 99.06))
    s.wire(u2.pin("2"), (30.48, 91.44), (30.48, 86.36)); pwr(s, "+3V3", (30.48, 86.36))
    s.label("OUT_L", (68.58, 91.44))
    i2 = s.part("Simulation_SPICE:IDC", "I2", "0-40mA sunk", (76.2, 83.82), ref_at=(78.74, 82.55), val_at=(78.74, 85.09))
    s.wire(i2.pin("1"), (76.2, 76.2)); pwr(s, "+3V3", (76.2, 76.2)); s.wire(u2.pin("4"), (76.2, 91.44), i2.pin("2"))
    note(s, "output = a switch with R_on: V_OH = V_DD - I·R_on(P),  V_OL = I·R_on(N)\n"
            "HC-like R_on ≈ 50 Ω at 5 V: 20 mA costs 1.1 V;  LVC R_on ≈ 12 Ω at 3.3 V: 24 mA costs 0.3 V", (17.78, 116.84))
    return s


# ---------------------------------------------------------------------------- Q10.7
def q7():
    s = kisch.Schematic("q10_7", "Q10.7 TTL input pull-down")
    pwr(s, "+5V", (40.64, 30.48))
    r1 = s.part("Device:R", "R1", "4k (inside the TTL gate)", (40.64, 38.1))
    s.wire((40.64, 30.48), r1.pin("1"))
    din = s.part("Device:D", "D1", "input B-E", (30.48, 45.72), ref_at=(30.48, 41.91), val_at=(30.48, 49.53))
    s.wire(r1.pin("2"), (40.64, 45.72), din.pin("A"))
    y = 50.8
    for k, v in enumerate(["B-C", "B-E Q2", "B-E Q3"]):
        d = s.part("Device:D", f"D{k + 2}", v, (40.64, y + 3.81), rot=90, ref_at=(45.72, y + 2.54), val_at=(45.72, y + 5.08))
        s.wire((40.64, y - 1.27 if k == 0 else y), d.pin("A")) if False else None
        if k == 0:
            s.wire((40.64, 45.72), d.pin("A"))
        else:
            s.wire(prev, d.pin("A"))
        prev = d.pin("K"); y += 10.16
    s.gnd(prev); s.dot((40.64, 45.72))
    s.wire(din.pin("K"), (17.78, 45.72)); s.label("TTL_IN", (17.78, 45.72), angle=180, justify="right bottom")
    rpd = s.part("Device:R_Variable", "R2", "pull-down 10Ω-100k", (17.78, 55.88), ref_at=(10.16, 54.61), val_at=(10.16, 57.15), justify="right")
    s.wire((17.78, 45.72), rpd.pin("1")); s.gnd(rpd.pin("2")); s.dot((17.78, 45.72))
    box = s.box((25.4, 27.94), (63.5, 88.9), dashed=True); s.text("TTL gate input (equivalent)", (27.94, 92.71), size=1.27)
    note(s, "LOW input: 1.08 mA flows OUT of the pin, so the pull-down must be ≤ 912 Ω for V_in ≤ 0.8 V\n"
            "open or 10 kΩ: the input floats to 1.31 V (B-E chain clamps) and the gate reads HIGH", (7.62, 101.6))
    return s


# ---------------------------------------------------------------------------- Q10.8
def q8():
    s = kisch.Schematic("q10_8", "Q10.8 bus contention")
    ua = ic(s, "74LVC1G125", "U1", "74LVC1G125 driver A", (40.64, 45.72))
    ub = ic(s, "74LVC1G125", "U2", "74LVC1G125 driver B", (40.64, 81.28))
    for u, d, oe in ((ua, "DATA_A", "OE_A"), (ub, "DATA_B", "OE_B")):
        a = u.pin("2"); s.wire(a, (a[0] - 5.08, a[1])); s.label(d, (a[0] - 5.08, a[1]), angle=180, justify="right bottom")
        o = u.pin("1"); s.wire(o, (o[0] + 5.08, o[1])); s.label(oe, (o[0] + 5.08, o[1]))
    s.wire(ua.pin("4"), (68.58, 45.72), (68.58, 81.28), ub.pin("4")); s.wire((68.58, 63.5), (78.74, 63.5)); s.dot((68.58, 63.5))
    cap_gnd(s, "C1", "30pF bus", (78.74, 63.5)); s.label("BUS", (71.12, 63.5))
    note(s, "OE_B asserted at 100 ns, OE_A released only at 130 ns: for 30 ns A pulls HIGH and B pulls LOW\n"
            "75 mA flows V_DD → A → bus → B → GND (248 mW), the bus sits at 1.65 V; fix = break-before-make", (17.78, 106.68))
    return s


# ---------------------------------------------------------------------------- Q10.9
def q9():
    s = kisch.Schematic("q10_9", "Q10.9 open-drain noise")
    u = ic(s, "74LVC1G07", "U1", "74LVC1G07 open drain", (40.64, 55.88))
    a = u.pin("2"); s.wire(a, (a[0] - 5.08, a[1])); s.label("DRV", (a[0] - 5.08, a[1]), angle=180, justify="right bottom")
    rp = s.part("Device:R", "R1", "4.7k (or 1k)", (66.04, 43.18)); pwr(s, "+3V3", rp.pin("1"))
    s.wire(u.pin("4"), (88.9, 55.88)); s.wire(rp.pin("2"), (66.04, 55.88)); s.dot((66.04, 55.88))
    cap_gnd(s, "C1", "100pF bus", (76.2, 55.88)); s.dot((76.2, 55.88))
    cc = s.part("Device:C", "C2", "10pF coupling", (88.9, 48.26), ref_at=(86.36, 46.99), val_at=(86.36, 49.53), justify="right")
    s.wire(cc.pin("2"), (88.9, 55.88)); s.wire(cc.pin("1"), (88.9, 38.1), (101.6, 38.1))
    v = src(s, "VPULSE", "V1", "25 MHz aggressor", (101.6, 43.18), ref_at=(104.14, 41.91), val_at=(104.14, 44.45), justify="left")
    s.label("SDA", (78.74, 55.88))
    note(s, "rising edge = R·C: 4.7 k × 100 pF = 470 ns, a slow ramp the coupled noise can push back and forth\n"
            "5 threshold crossings with 4.7 kΩ, 1 with 1 kΩ; the active falling edge is always clean", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q10.10
def q10():
    s = kisch.Schematic("q10_10", "Q10.10 bus-hold")
    u = ic(s, "74LVC1G125", "U1", "driver (Hi-Z at 2 µs)", (30.48, 50.8))
    a = u.pin("2"); s.wire(a, (a[0] - 5.08, a[1])); s.label("D", (a[0] - 5.08, a[1]), angle=180, justify="right bottom")
    o = u.pin("1"); s.wire(o, (o[0] + 5.08, o[1])); s.label("~{OE}", (o[0] + 5.08, o[1]))
    s.wire(u.pin("4"), (99.06, 50.8)); s.label("BUS", (48.26, 50.8))
    cap_gnd(s, "C1", "50pF", (55.88, 50.8)); s.dot((55.88, 50.8))
    il = s.part("Simulation_SPICE:IDC", "I1", "10µA leakage", (66.04, 58.42), ref_at=(68.58, 57.15), val_at=(68.58, 59.69))
    s.wire((66.04, 50.8), il.pin("1")); s.gnd(il.pin("2")); s.dot((66.04, 50.8))
    k1 = ic(s, "74LVC1G04", "U2", "keeper", (88.9, 76.2), ref_at=(91.44, 69.85), val_at=(91.44, 82.55))
    k2 = ic(s, "74LVC1G04", "U3", "", (114.3, 76.2), ref_at=(116.84, 69.85), hide_val=True)
    s.wire((73.66, 50.8), (73.66, 76.2), k1.pin("2")); s.dot((73.66, 50.8))
    s.wire(k1.pin("4"), k2.pin("2"))
    rk = hres(s, "R1", "10k weak", 104.14, 99.06)
    s.wire(k2.pin("4"), (134.62, 76.2), (134.62, 99.06), rk.pin("2")); s.wire(rk.pin("1"), (73.66, 99.06), (73.66, 76.2)); s.dot((73.66, 76.2))
    rpd = s.part("Device:R", "R2", "47k pull-down (fails)", (99.06, 58.42)); s.wire((99.06, 50.8), rpd.pin("1")); s.gnd(rpd.pin("2"))
    s.box((71.12, 67.31), (139.7, 104.14), dashed=True); s.text("bus-hold (inside 74LVCH parts)", (73.66, 107.95), size=1.27)
    note(s, "no keeper: the floating bus drifts down and crosses mid-rail at 11.8 µs (receiver crowbar 5.9 mA)\n"
            "keeper: holds 3.20 V;  keeper + 47 kΩ pull-down: still 2.56 V (HIGH) and 54 µA wasted", (17.78, 119.38))
    return s


# ---------------------------------------------------------------------------- Q10.11
def q11():
    s = kisch.Schematic("q10_11", "Q10.11 static hazard")
    n1 = ic(s, "74LVC1G04", "U1", "15 ns", (45.72, 66.04))
    g1 = ic(s, "74LVC1G00", "U2", "", (45.72, 40.64), hide_val=True)
    g2 = ic(s, "74LVC1G00", "U3", "", (78.74, 66.04), hide_val=True)
    f = ic(s, "74LVC1G00", "U4", "F", (111.76, 53.34))
    s.wire((20.32, 38.1), g1.pin("1")); s.label("A", (20.32, 38.1), angle=180, justify="right bottom")
    s.wire((25.4, 38.1), (25.4, 66.04), n1.pin("2")); s.dot((25.4, 38.1))
    s.wire(g1.pin("2"), (25.4 + 2.54, 43.18)); s.label("B", (27.94, 43.18), angle=180, justify="right bottom")
    s.wire(n1.pin("4"), g2.pin("1")); s.wire(g2.pin("2"), (60.96, 68.58)); s.label("C", (60.96, 68.58), angle=180, justify="right bottom")
    s.wire(g1.pin("4"), (91.44, 40.64), (91.44, 50.8), f.pin("1")); s.wire(g2.pin("4"), (96.52, 66.04), (96.52, 55.88), f.pin("2"))
    s.wire(f.pin("4"), (132.08, 53.34)); s.label("F", (132.08, 53.34))
    note(s, "F = A·B + A'·C.  With B = C = 1, F should stay 1, but when A falls the (A'·C)' path is late\n"
            "(inverter 15 ns): both NAND outputs are briefly 1 and F glitches LOW for 10.7 ns.\n"
            "Fix (K-map consensus term): add B·C, i.e. F = A·B + A'·C + B·C, which holds F = 1", (17.78, 88.9))
    return s


# ---------------------------------------------------------------------------- Q10.12
def q12():
    s = kisch.Schematic("q10_12", "Q10.12 decoder glitch")
    u = s.part("74xx:74LS138", "U1", "74HC138", (76.2, 55.88), ref_at=(81.28, 35.56), val_at=(81.28, 76.2))
    pwr(s, "+3V3", u.pin("VCC")); s.gnd(u.pin("GND"))
    r0 = hres(s, "R1", "50Ω", 40.64, 48.26); s.wire(r0.pin("2"), (55.88, 48.26), (55.88, u.pin("A0")[1]), u.pin("A0"))
    cap_gnd(s, "C1", "200pF", (50.8, 48.26), ref_at=(48.26, 50.8), val_at=(48.26, 53.34), justify="right"); s.dot((50.8, 48.26))
    r1 = hres(s, "R2", "50Ω", 40.64, 30.48); s.wire(r1.pin("2"), (60.96, 30.48), (60.96, u.pin("A1")[1]), u.pin("A1"))
    cap_gnd(s, "C2", "10pF", (50.8, 30.48), ref_at=(48.26, 33.02), val_at=(48.26, 35.56), justify="right"); s.dot((50.8, 30.48))
    s.wire(r0.pin("1"), (30.48, 48.26)); s.label("ADDR0", (30.48, 48.26), angle=180, justify="right bottom")
    s.wire(r1.pin("1"), (30.48, 30.48)); s.label("ADDR1", (30.48, 30.48), angle=180, justify="right bottom")
    for pn in ("A2", "E2"):
        q = u.pin(pn); s.wire(q, (q[0] - 5.08, q[1])); side(s, "GND", (q[0] - 5.08, q[1]))
    q = u.pin("E3"); s.wire(q, (q[0] - 5.08, q[1])); side(s, "+3V3", (q[0] - 5.08, q[1]))
    q = u.pin("E1"); s.label("STROBE_N", q, angle=180, justify="right bottom")
    for k in range(8):
        o = u.pin(f"O{k}")
        if k in (2, 3):
            s.wire(o, (99.06, o[1])); s.label(f"CS{k}_N", (99.06, o[1]))
        else:
            nc(s, o)
    note(s, "address 01 → 10 with A0 slow: the decoder briefly sees 11 and pulses CS3' for 6.1 ns;\n"
            "drive the active-low enable (strobe) only after the address has settled: no false select", (17.78, 93.98))
    return s


# ---------------------------------------------------------------------------- Q10.13
def q13():
    s = kisch.Schematic("q10_13", "Q10.13 K-map result")
    nb = ic(s, "74LVC1G04", "U1", "B'", (40.64, 40.64))
    ncc = ic(s, "74LVC1G04", "U2", "C'", (40.64, 76.2))
    a1 = ic(s, "74LVC1G08", "U3", "A·C'", (76.2, 71.12))
    o1 = ic(s, "74LVC1G32", "U4", "F", (111.76, 55.88))
    s.wire((17.78, 40.64), nb.pin("2")); s.label("B", (17.78, 40.64), angle=180, justify="right bottom")
    s.wire((17.78, 76.2), ncc.pin("2")); s.label("C", (17.78, 76.2), angle=180, justify="right bottom")
    s.wire(a1.pin("1"), (55.88, 68.58)); s.label("A", (55.88, 68.58), angle=180, justify="right bottom")
    s.wire(ncc.pin("4"), (58.42, 76.2), (58.42, 73.66), a1.pin("2"))
    s.wire(nb.pin("4"), (93.98, 40.64), (93.98, 53.34), o1.pin("1")); s.wire(a1.pin("4"), (93.98, 71.12), (93.98, 58.42), o1.pin("2"))
    s.wire(o1.pin("4"), (132.08, 55.88)); s.label("F", (132.08, 55.88))
    note(s, "F = Σm(0,1,4,5,6): K-map groups m0,m1,m4,m5 → B'  and  m4,m6 → A·C'  ⇒  F = B' + A·C'\n"
            "4 gates / 3 levels instead of 17 gates / 6 levels for the canonical sum of products", (17.78, 96.52))
    return s


# ---------------------------------------------------------------------------- Q10.14
def q14():
    s = kisch.Schematic("q10_14", "Q10.14 parity tree")
    pos1 = [(45.72, 30.48), (45.72, 60.96), (45.72, 91.44), (45.72, 121.92)]
    for k, p in enumerate(pos1):
        u = ic(s, "74LVC1G86", f"U{k + 1}", "", p, hide_val=True)
        for j, pn in enumerate(("1", "2")):
            q = u.pin(pn); s.wire(q, (q[0] - 5.08, q[1])); s.label(f"b{2 * k + j}", (q[0] - 5.08, q[1]), angle=180, justify="right bottom")
    u5 = ic(s, "74LVC1G86", "U5", "", (86.36, 45.72), hide_val=True)
    u6 = ic(s, "74LVC1G86", "U6", "", (86.36, 106.68), hide_val=True)
    u7 = ic(s, "74LVC1G86", "U7", "PARITY", (127, 76.2))
    for src_, dst in (((58.42, 30.48), u5.pin("1")), ((58.42, 60.96), u5.pin("2")), ((58.42, 91.44), u6.pin("1")),
                      ((58.42, 121.92), u6.pin("2")), ((99.06, 45.72), u7.pin("1")), ((99.06, 106.68), u7.pin("2"))):
        s.wire(src_, (dst[0] - 5.08, src_[1]), (dst[0] - 5.08, dst[1]), dst)
    s.wire(u7.pin("4"), (147.32, 76.2)); s.label("P", (147.32, 76.2))
    note(s, "balanced tree: 3 XOR levels, every input path has the same depth → few spurious transitions\n"
            "a 7-XOR chain (b0^b1, ^b2, ... ^b7) gives 91 node transitions vs 48 for the tree (0-7 ns input skew)", (17.78, 142.24))
    return s


# ---------------------------------------------------------------------------- Q10.15
def q15():
    s = kisch.Schematic("q10_15", "Q10.15 glitch visibility")
    s.text("hazard circuit of Q10.11 (3 ns gates)", (17.78, 45.72), size=1.27)
    s.box((15.24, 40.64), (55.88, 60.96), dashed=True)
    s.wire((55.88, 50.8), (71.12, 50.8)); s.label("F", (55.88, 50.8))
    r = hres(s, "R1", "800Ω", 76.2, 35.56); s.wire((71.12, 50.8), (71.12, 35.56), r.pin("1")); s.dot((71.12, 50.8))
    s.wire(r.pin("2"), (88.9, 35.56)); cap_gnd(s, "C1", "10pF", (88.9, 35.56)); s.wire((88.9, 35.56), (96.52, 35.56)); s.dot((88.9, 35.56))
    s.label("SCOPE_20MHz", (96.52, 35.56))
    ff = ic(s, "74LVC1G79", "U1", "74LVC1G79 (toggle)", (99.06, 63.5), ref_at=(101.6, 53.34), val_at=(101.6, 78.74))
    s.wire((71.12, 50.8), (71.12, 68.58), ff.pin("C"))
    inv = ic(s, "74LVC1G04", "U2", "", (101.6, 96.52), hide_val=True, ref_at=(104.14, 90.17))
    q = ff.pin("Q"); s.wire(q, (119.38, q[1])); s.label("COUNT", (119.38, q[1]))
    s.wire(inv.pin("2"), (81.28, 96.52)); s.label("COUNT", (81.28, 96.52), angle=180, justify="right bottom")
    s.wire(inv.pin("4"), (119.38, 96.52)); s.label("QN", (119.38, 96.52))
    d = ff.pin("D"); s.wire(d, (d[0] - 5.08, d[1])); s.label("QN", (d[0] - 5.08, d[1]), angle=180, justify="right bottom")
    note(s, "the 2.5 ns glitch: a 20 MHz-limited scope shows only a 0.8 V dip, a 100 MS/s analyzer misses it,\n"
            "but the flip-flop clocked by F toggles on every glitch", (17.78, 116.84))
    return s


BUILD.update({6: q6, 7: q7, 8: q8, 9: q9, 10: q10, 11: q11, 12: q12, 13: q13, 14: q14, 15: q15})


def lbl_in(s, p, name):
    """Short wire to the left of pin p ending in a label."""
    s.wire(p, (p[0] - 5.08, p[1])); s.label(name, (p[0] - 5.08, p[1]), angle=180, justify="right bottom")


def lbl_out(s, p, name, L=5.08):
    s.wire(p, (p[0] + L, p[1])); s.label(name, (p[0] + L, p[1]))


def dff(s, ref, val, at, **kw):
    return ic(s, "74LVC1G79", ref, val, at, **kw)


# ---------------------------------------------------------------------------- Q10.16
def q16():
    s = kisch.Schematic("q10_16", "Q10.16 SR-latch debounce")
    sw = s.part("Switch:SW_SPDT", "SW1", "SPDT", (27.94, 53.34), ref_at=(27.94, 46.99), val_at=(27.94, 60.96))
    s.wire(sw.pin("2"), (17.78, 53.34)); s.gnd((17.78, 53.34))
    r1 = s.part("Device:R", "R1", "10k", (45.72, 33.02)); r2 = s.part("Device:R", "R2", "10k", (53.34, 66.04))
    pwr(s, "+3V3", r1.pin("1")); s.wire(r2.pin("2"), (53.34, 73.66)); pwr(s, "+3V3", (53.34, 73.66), rot=180)
    s.wire(sw.pin("1"), (45.72, 50.8), r1.pin("2")); s.wire(sw.pin("3"), (53.34, 55.88), r2.pin("1"))
    g1 = ic(s, "74LVC1G00", "U1", "", (86.36, 45.72), hide_val=True)
    g2 = ic(s, "74LVC1G00", "U2", "", (86.36, 76.2), hide_val=True)
    s.wire((45.72, 50.8), (60.96, 50.8), (60.96, 43.18), g1.pin("1")); s.dot((45.72, 50.8))
    s.wire((53.34, 55.88), (63.5, 55.88), (63.5, 78.74), g2.pin("2")); s.dot((53.34, 55.88))
    s.label("S_N", (60.96, 43.18)) if False else None
    q, qb = g1.pin("4"), g2.pin("4")
    s.wire(q, (106.68, 45.72)); s.wire(qb, (106.68, 76.2))
    s.wire((101.6, 45.72), (101.6, 58.42), (68.58, 58.42), (68.58, 73.66), g2.pin("1")); s.dot((101.6, 45.72))
    s.wire((104.14, 76.2), (104.14, 63.5), (66.04, 63.5), (66.04, 48.26), g1.pin("2")); s.dot((104.14, 76.2))
    s.label("Q", (106.68, 45.72)); s.label("Q_N", (106.68, 76.2))
    note(s, "the moving contact leaves NC (R' goes HIGH) long before it reaches NO; bounce only repeats\n"
            "the same S' (or R') pulse, which the latch ignores: one clean edge per throw (2.00 and 7.00 ms)", (12.7, 101.6))
    return s


# ---------------------------------------------------------------------------- Q10.17
def q17():
    s = kisch.Schematic("q10_17", "Q10.17 metastability")
    u1 = ic(s, "74LVC1G04", "U1", "", (55.88, 45.72), hide_val=True)
    u2 = ic(s, "74LVC1G04", "U2", "", (55.88, 76.2), hide_val=True)
    s.wire(u1.pin("4"), (78.74, 45.72), (78.74, 66.04), (35.56, 66.04), (35.56, 76.2), u2.pin("2"))
    s.wire(u2.pin("4"), (83.82, 76.2), (83.82, 58.42), (33.02, 58.42), (33.02, 45.72), u1.pin("2"))
    s.label("X", (33.02, 45.72)); s.label("Y", (78.74, 45.72))
    cx = cap_gnd(s, "C1", "100fF", (25.4, 50.8)); s.wire((25.4, 50.8), (25.4, 45.72), (33.02, 45.72)); s.dot((33.02, 45.72))
    cy = cap_gnd(s, "C2", "100fF", (93.98, 50.8)); s.wire((93.98, 50.8), (93.98, 45.72), (78.74, 45.72)); s.dot((78.74, 45.72))
    note(s, "released at V_x - V_y = ΔV around V_DD/2, the pair amplifies its own imbalance: ΔV(t) = ΔV·e^{t/τ}\n"
            "simulated τ = 0.86 ns: resolution time 2.5 ns for 100 mV, 10.5 ns for 10 µV (+2 ns per decade)", (17.78, 99.06))
    return s


# ---------------------------------------------------------------------------- Q10.18
def q18():
    s = kisch.Schematic("q10_18", "Q10.18 CDC fan-out vs synchronizer")
    fa = dff(s, "U1", "FF A", (88.9, 40.64)); fb = dff(s, "U2", "FF B", (88.9, 76.2))
    lbl_in(s, fa.pin("C"), "CLK"); lbl_in(s, fb.pin("C"), "CLK")
    lbl_out(s, fa.pin("Q"), "STATE_A"); lbl_out(s, fb.pin("Q"), "STATE_B")
    r1 = hres(s, "R1", "100Ω", 33.02, 35.56); r2 = hres(s, "R2", "100Ω", 33.02, 71.12)
    s.wire((20.32, 35.56), r1.pin("1")); s.wire((20.32, 35.56), (20.32, 71.12), r2.pin("1")); s.dot((20.32, 35.56))
    s.wire((15.24, 35.56), (20.32, 35.56)); s.label("ASYNC", (15.24, 35.56), angle=180, justify="right bottom")
    s.wire(r1.pin("2"), fa.pin("D")); cap_gnd(s, "C1", "10pF", (50.8, 35.56)); s.dot((50.8, 35.56))
    s.wire(r2.pin("2"), fb.pin("D")); cap_gnd(s, "C2", "40pF", (50.8, 71.12)); s.dot((50.8, 71.12))
    s1 = dff(s, "U3", "sync 1", (50.8, 116.84)); s2 = dff(s, "U4", "sync 2", (96.52, 116.84))
    lbl_in(s, s1.pin("D"), "ASYNC"); lbl_in(s, s1.pin("C"), "CLK"); lbl_in(s, s2.pin("C"), "CLK")
    s.wire(s1.pin("Q"), s2.pin("D")); lbl_out(s, s2.pin("Q"), "SYNC")
    note(s, "top: one asynchronous input into two flip-flops by different routes: if the edge falls between\n"
            "their sampling instants, A and B disagree for a clock (20 ns here) and the state machine breaks.\n"
            "bottom: synchronize once (two flip-flops in series), then fan out the single synchronized copy", (12.7, 144.78))
    return s


# ---------------------------------------------------------------------------- Q10.19
def q19():
    s = kisch.Schematic("q10_19", "Q10.19 clock skew hold")
    f1 = dff(s, "U1", "", (55.88, 45.72), hide_val=True); f2 = dff(s, "U2", "", (101.6, 45.72), hide_val=True)
    lbl_in(s, f1.pin("D"), "DIN"); s.wire(f1.pin("Q"), f2.pin("D"))
    lbl_out(s, f2.pin("Q"), "Q2")
    s.wire((25.4, 50.8), f1.pin("C")); s.label("CLK", (25.4, 50.8), angle=180, justify="right bottom")
    r = hres(s, "R1", "skew: long trace /", 76.2, 66.04, val_at=(76.2, 69.85))
    s.wire((35.56, 50.8), (35.56, 66.04), r.pin("1")); s.dot((35.56, 50.8))
    s.wire(r.pin("2"), (86.36, 66.04), (86.36, 50.8), f2.pin("C"))
    s.text("buffer, +8 ns", (70.0, 72.39), size=1.27)
    note(s, "the second flip-flop must not see Q1 change before its own clock edge: need t_skew < t_CQ - t_hold\n"
            "skew 8 ns > t_CQ 5 ns: Q2 copies Q1 in the same cycle (a bit is lost); a 1 ns-early clock is safe", (12.7, 86.36))
    return s


# ---------------------------------------------------------------------------- Q10.20
def q20():
    s = kisch.Schematic("q10_20", "Q10.20 RC power-on reset")
    pwr(s, "+3V3", (40.64, 30.48)); r = s.part("Device:R", "R1", "10k", (40.64, 38.1))
    s.wire((40.64, 30.48), r.pin("1"))
    c = s.part("Device:C", "C1", "1µF", (40.64, 58.42)); s.wire(r.pin("2"), c.pin("1")); s.gnd(c.pin("2"))
    d = s.part("Device:D", "D1", "discharge", (30.48, 40.64), rot=90, ref_at=(25.4, 39.37), val_at=(25.4, 41.91), justify="right")
    s.wire(d.pin("K"), (30.48, 33.02), (40.64, 33.02)); s.wire(d.pin("A"), (30.48, 50.8), (40.64, 50.8)); s.dot((40.64, 33.02), (40.64, 50.8))
    u = ic(s, "74LVC1G14", "U1", "74LVC1G14 Schmitt", (76.2, 50.8))
    s.wire((40.64, 50.8), u.pin("2")); lbl_out(s, u.pin("4"), "RESET")
    note(s, "fast (1 ms) supply ramp: RESET' released at 10.7 ms with V_DD = 3.30 V (good)\n"
            "slow (50 ms) ramp: the RC node tracks V_DD and crosses 0.6 V_DD at 23.3 ms, V_DD only 1.47 V\n"
            "→ use a voltage supervisor (reset IC) that watches V_DD itself", (12.7, 76.2))
    return s


# ---------------------------------------------------------------------------- Q10.21
def q21():
    s = kisch.Schematic("q10_21", "Q10.21 ripple counter")
    xs = [43.18, 99.06, 154.94]
    for k, x in enumerate(xs):
        f = dff(s, f"U{k + 1}", f"FF{k}", (x, 45.72), ref_at=(x + 2.54, 30.48), val_at=(x + 2.54, 60.96))
        n = ic(s, "74LVC1G04", f"U{k + 4}", "", (x - 2.54, 78.74), hide_val=True, ref_at=(x, 72.39))
        lbl_in(s, f.pin("D"), f"Q{k}_N"); lbl_out(s, n.pin("4"), f"Q{k}_N", 5.08)
        lbl_out(s, f.pin("Q"), f"Q{k}", 5.08); lbl_in(s, n.pin("2"), f"Q{k}")
        lbl_in(s, f.pin("C"), "CLK" if k == 0 else f"Q{k - 1}_N")
    note(s, "each stage toggles on the falling edge of the previous Q (rising edge of its Q'): an up-counter whose\n"
            "outputs settle one after another: 7 → 6 → 4 → 0 during 16 ns at the wrap (8 ns per stage).\n"
            "never decode a ripple counter's outputs combinationally or clock other logic from them", (12.7, 101.6))
    return s


# ---------------------------------------------------------------------------- Q10.22
def q22():
    s = kisch.Schematic("q10_22", "Q10.22 clock ringing")
    v = src(s, "VPULSE", "V1", "10 MHz clock driver", (20.32, 53.34))
    r = hres(s, "R1", "5Ω (+50Ω fix)", 33.02, 45.72); s.wire(v.pin("1"), (20.32, 45.72), r.pin("1"))
    t = s.part("Simulation_SPICE:TLINE", "T1", "20cm Z0=60Ω td=1.2ns", (55.88, 45.72), ref_at=(55.88, 39.37), val_at=(55.88, 59.69))
    s.wire(r.pin("2"), t.pin("1")); s.gnd(t.pin("2")); s.gnd(t.pin("4"))
    f = dff(s, "U1", "74LVC1G79", (96.52, 45.72))
    s.wire(t.pin("3"), (73.66, 45.72), (73.66, 50.8), f.pin("C")); cap_gnd(s, "C1", "3pF", (78.74, 50.8)) if False else None
    n = ic(s, "74LVC1G04", "U2", "", (93.98, 78.74), hide_val=True, ref_at=(96.52, 72.39))
    lbl_in(s, f.pin("D"), "QN"); lbl_out(s, n.pin("4"), "QN"); lbl_out(s, f.pin("Q"), "Q"); lbl_in(s, n.pin("2"), "Q")
    note(s, "5 Ω driver into 60 Ω: the edge doubles at the open far end (6.8 V) and rings back to 0.21 V,\n"
            "below V_IL, so the flip-flop sees two clock edges (8 toggles for 2 clocks); 50 Ω series termination\n"
            "(source impedance ≈ Z0) gives one clean edge", (12.7, 104.14))
    return s


# ---------------------------------------------------------------------------- Q10.23
def q23():
    s = kisch.Schematic("q10_23", "Q10.23 LED multiplexing")
    xs = [35.56, 60.96, 86.36, 111.76]
    for k, x in enumerate(xs):
        q = pmos(s, f"Q{k + 1}", f"digit {k + 1}", (x, 40.64), ref_at=(x + 5.08, 39.37), val_at=(x + 5.08, 41.91))
        s.wire(q.pin("S"), (x + 2.54, 30.48)); pwr(s, "+5V", (x + 2.54, 30.48))
        lbl_in(s, q.pin("G"), f"DIG{k + 1}_N")
        d = s.part("Device:LED", f"D{k + 1}", "red", (x + 2.54, 58.42), rot=270, ref_at=(x + 6.35, 57.15), hide_val=True)
        s.wire(q.pin("D"), d.pin("A")); s.wire(d.pin("K"), (x + 2.54, 71.12))
    s.wire((38.1, 71.12), (114.3, 71.12)); s.dot((63.5, 71.12), (88.9, 71.12))
    r = s.part("Device:R", "R1", "68Ω", (114.3, 78.74), ref_at=(116.84, 77.47), val_at=(116.84, 80.01))
    s.wire((114.3, 71.12), r.pin("1")); s.dot((114.3, 71.12))
    q5 = s.part("Device:Q_NMOS", "Q5", "segment a", (111.76, 91.44), ref_at=(116.84, 90.17), val_at=(116.84, 92.71))
    s.wire(r.pin("2"), q5.pin("D")); s.gnd(q5.pin("S")); lbl_in(s, q5.pin("G"), "SEG_A")
    note(s, "each digit is on 1/4 of the time: 39.2 mA peak gives 9.4 mA average, the same light as 9.2 mA static\n"
            "with 8 segments lit, one digit switch carries 8 × 39 = 314 mA: size the digit transistor for it", (12.7, 109.22))
    return s


# ---------------------------------------------------------------------------- Q10.24
def q24():
    s = kisch.Schematic("q10_24", "Q10.24 synchronous counter")
    f0 = dff(s, "U1", "FF0", (50.8, 45.72)); f1 = dff(s, "U2", "FF1", (106.68, 45.72))
    n = ic(s, "74LVC1G04", "U3", "", (48.26, 81.28), hide_val=True, ref_at=(50.8, 74.93))
    x = ic(s, "74LVC1G86", "U4", "XOR 15 ns", (104.14, 81.28))
    lbl_in(s, f0.pin("D"), "Q0_N"); lbl_out(s, n.pin("4"), "Q0_N"); lbl_in(s, n.pin("2"), "Q0")
    lbl_out(s, f0.pin("Q"), "Q0"); lbl_out(s, f1.pin("Q"), "Q1")
    lbl_in(s, f0.pin("C"), "CLK"); lbl_in(s, f1.pin("C"), "CLK")
    lbl_in(s, x.pin("1"), "Q0"); lbl_in(s, x.pin("2"), "Q1"); lbl_out(s, x.pin("4"), "D1"); lbl_in(s, f1.pin("D"), "D1")
    note(s, "minimum clock period = t_CQ + t_logic + t_setup = 10 + 15 + 5 = 30 ns (33 MHz):\n"
            "at 25 MHz the count is 0, 1, 2, 3, 0 ...;  at 40 MHz D1 is not valid in time and the count is wrong", (12.7, 104.14))
    return s


# ---------------------------------------------------------------------------- Q10.25
def q25():
    s = kisch.Schematic("q10_25", "Q10.25 SPI round trip")
    s.box((15.24, 35.56), (45.72, 71.12), dashed=True); s.text("SPI slave + digital isolator", (15.24, 33.02), size=1.27)
    s.text("MISO changes 40 ns after\nthe SCK falling edge", (17.78, 50.8), size=1.27)
    r = hres(s, "R1", "100Ω cable", 60.96, 53.34)
    s.wire((45.72, 53.34), r.pin("1")); s.label("MISO_S", (45.72, 53.34)); s.wire(r.pin("2"), (76.2, 53.34)); cap_gnd(s, "C1", "60pF", (76.2, 53.34))
    s.wire((76.2, 53.34), (88.9, 53.34)); s.dot((76.2, 53.34)); s.label("MISO_M", (88.9, 53.34))
    s.text("master samples MISO on SCK rising edges", (60.96, 38.1), size=1.27)
    note(s, "mode 0: the slave shifts on the falling edge and the master samples half a period later.\n"
            "the round trip (40 ns + RC) must be < T_SCK/2: fine at 1 MHz (0xA5), fails at 20 MHz (25 ns): reads 0xD2", (12.7, 81.28))
    return s


# ---------------------------------------------------------------------------- Q10.26
def q26():
    s = kisch.Schematic("q10_26", "Q10.26 dynamic power")
    v = src(s, "VPULSE", "V1", "f = 1-20 MHz", (22.86, 55.88))
    u = ic(s, "74LVC1G04", "U1", "74LVC1G04", (58.42, 48.26))
    s.wire(v.pin("1"), (22.86, 48.26), u.pin("2")); s.wire(u.pin("4"), (86.36, 48.26)); cap_gnd(s, "C1", "15pF", (86.36, 48.26))
    note(s, "each full output cycle takes C·V² from the supply (½ C V² ends up in the PMOS, ½ in the NMOS):\n"
            "P = C V² f = 15 pF × 3.3² × 10 MHz = 1.63 mW (simulated 2.02 mW incl. crowbar and internal C)", (12.7, 71.12))
    return s


# ---------------------------------------------------------------------------- Q10.27
def q27():
    s = kisch.Schematic("q10_27", "Q10.27 shoot-through")
    v = src(s, "VPULSE", "V1", "edge 1 ns-1 µs", (22.86, 55.88))
    i, o = cmos_inv(s, 1, 55.88, 50.8)
    s.wire(v.pin("1"), (22.86, 50.8), i); s.wire(o, (73.66, 50.8)); cap_gnd(s, "C1", "1pF", (73.66, 50.8))
    note(s, "while V_in is between V_th(N) and V_DD - |V_th(P)| both transistors conduct (crowbar current)\n"
            "energy per cycle: 38.6 pJ (1 ns edges) ... 6704 pJ (1 µs edges);  C V² alone = 10.9 pJ", (12.7, 76.2))
    return s


# ---------------------------------------------------------------------------- Q10.28
def q28():
    s = kisch.Schematic("q10_28", "Q10.28 static current")
    v = src(s, "VDC", "V1", "3.3V logic HIGH", (22.86, 55.88))
    u = ic(s, "74LVC1G04", "U1", "74HC1G04 at 5V", (58.42, 48.26), rail="+5V")
    s.wire(v.pin("1"), (22.86, 48.26), u.pin("2")); lbl_out(s, u.pin("4"), "OUT")
    note(s, "a 3.3 V HIGH on a 5 V CMOS input leaves the PMOS partly on: 1.95 mA static (one gate);\n"
            "a floating input near mid-rail: up to 7.0 mA;  tie unused inputs to a rail or use a level shifter", (12.7, 71.12))
    return s


# ---------------------------------------------------------------------------- Q10.29
def q29():
    s = kisch.Schematic("q10_29", "Q10.29 back-powering")
    u = ic(s, "74LVC1G04", "U1", "MCU TX (powered)", (35.56, 50.8))
    lbl_in(s, u.pin("2"), "TX_DATA")
    r = hres(s, "R1", "0Ω (1k fix)", 63.5, 50.8); s.wire(u.pin("4"), r.pin("1")); s.wire(r.pin("2"), (78.74, 50.8))
    d = s.part("Device:D", "D1", "input clamp", (78.74, 43.18), rot=90, ref_at=(81.28, 41.91), val_at=(81.28, 44.45))
    s.wire((78.74, 50.8), d.pin("A")); s.wire(d.pin("K"), (78.74, 35.56), (99.06, 35.56))
    c = s.part("Device:C_Polarized", "C1", "10µF", (99.06, 43.18)); s.wire((99.06, 35.56), c.pin("1")); s.gnd(c.pin("2"))
    rl = s.part("Device:R", "R2", "3.3k (rest of chip)", (111.76, 43.18)); s.wire((99.06, 35.56), (111.76, 35.56), rl.pin("1")); s.gnd(rl.pin("2"))
    s.dot((99.06, 35.56)); s.label("VDD_B (unpowered)", (81.28, 35.56))
    s.box((73.66, 27.94), (127, 60.96), dashed=True); s.text("chip B, power off", (106.68, 58.42), size=1.27)
    s.wire((78.74, 50.8), (86.36, 50.8)); s.label("RX_B", (86.36, 50.8)); s.dot((78.74, 50.8))
    note(s, "the TX line idles HIGH: current flows through B's input clamp diode into its V_DD rail,\n"
            "90 mA inrush, then the rail sits at 2.68 V (1.87 V with 1 kΩ): B half-powers and may latch up", (12.7, 73.66))
    return s


# ---------------------------------------------------------------------------- Q10.30
def q30():
    s = kisch.Schematic("q10_30", "Q10.30 slew rate")
    u = ic(s, "74LVC1G04", "U1", "GPIO 10 MHz", (40.64, 50.8))
    lbl_in(s, u.pin("2"), "CLK_IN")
    r = hres(s, "R1", "R_out 15Ω / 150Ω", 66.04, 50.8); s.wire(u.pin("4"), r.pin("1")); s.wire(r.pin("2"), (83.82, 50.8))
    cap_gnd(s, "C1", "20pF", (83.82, 50.8)); s.wire((83.82, 50.8), (93.98, 50.8)); s.dot((83.82, 50.8)); s.label("PIN", (93.98, 50.8))
    note(s, "harmonics fall 20 dB/decade up to f = 1/(π t_r), then 40 dB/decade:\n"
            "t_r 1.0 ns vs 9.8 ns: the 310 MHz harmonic is 17 dB lower with the slow (low-drive) setting", (12.7, 71.12))
    return s


# ---------------------------------------------------------------------------- Q10.31
def q31():
    s = kisch.Schematic("q10_31", "Q10.31 package ground bounce")
    u1 = s.part("74xGxx:74LVC1G04", "U1", "×8 switching", (45.72, 40.64), ref_at=(48.26, 34.29), val_at=(48.26, 46.99))
    u2 = s.part("74xGxx:74LVC1G04", "U2", "quiet, output LOW", (45.72, 76.2), ref_at=(48.26, 69.85), val_at=(48.26, 82.55))
    for u in (u1, u2):
        pwr(s, "+3V3", u.pin("VCC")); nc(s, u.pin("NC"))
    s.wire(u1.pin("GND"), (40.64, 55.88), (27.94, 55.88), (27.94, 93.98), (40.64, 93.98))
    s.wire(u2.pin("GND"), (40.64, 93.98)); s.dot((40.64, 93.98))
    l = s.part("Device:L", "L1", "5nH ground bond", (40.64, 97.79), ref_at=(43.18, 96.52), val_at=(43.18, 99.06))
    s.gnd(l.pin("2")); s.label("GND_INT", (27.94, 75.0)) if False else None
    s.wire(u1.pin("2"), (20.32, 40.64)); s.label("IN", (20.32, 40.64), angle=180, justify="right bottom")
    s.wire(u2.pin("2"), (25.4, 76.2), (25.4, 71.12)); pwr(s, "+3V3", (25.4, 71.12))
    s.wire(u1.pin("4"), (71.12, 40.64)); cap_gnd(s, "C1", "30pF ×8", (71.12, 40.64))
    s.wire(u2.pin("4"), (71.12, 76.2)); cap_gnd(s, "C2", "10pF", (71.12, 76.2)); s.wire((71.12, 76.2), (81.28, 76.2)); s.dot((71.12, 76.2))
    s.label("QUIET_OUT", (81.28, 76.2))
    s.box((22.86, 27.94), (63.5, 104.14), dashed=True); s.text("one package", (22.86, 26.67), size=1.27)
    note(s, "the 8 output loads discharge through the shared ground bond: V = L·di/dt lifts the chip ground,\n"
            "and the quiet LOW output (referenced to it) shows 1.23 V (0.83 V with 3 ground bonds)", (12.7, 116.84))
    return s


# ---------------------------------------------------------------------------- Q10.32
def q32():
    s = kisch.Schematic("q10_32", "Q10.32 overshoot and clamps")
    v = src(s, "VPULSE", "V1", "10Ω driver", (20.32, 53.34))
    r = hres(s, "R1", "0Ω (39Ω fix)", 33.02, 45.72); s.wire(v.pin("1"), (20.32, 45.72), r.pin("1"))
    t = s.part("Simulation_SPICE:TLINE", "T1", "15cm Z0=50Ω td=1ns", (55.88, 45.72), ref_at=(55.88, 39.37), val_at=(55.88, 59.69))
    s.wire(r.pin("2"), t.pin("1")); s.gnd(t.pin("2")); s.gnd(t.pin("4"))
    s.wire(t.pin("3"), (86.36, 45.72))
    dh = s.part("Device:D", "D1", "", (86.36, 35.56), rot=90, hide_val=True, ref_at=(88.9, 35.56))
    dl = s.part("Device:D", "D2", "", (86.36, 55.88), rot=90, hide_val=True, ref_at=(90.17, 53.34))
    s.wire((86.36, 45.72), dh.pin("A")); s.wire(dh.pin("K"), (86.36, 27.94)); pwr(s, "+3V3", (86.36, 27.94))
    s.wire((86.36, 45.72), dl.pin("K")); s.gnd(dl.pin("A"))
    s.wire((86.36, 45.72), (99.06, 45.72)); cap_gnd(s, "C1", "3pF", (99.06, 45.72)); s.dot((86.36, 45.72), (99.06, 45.72))
    s.wire((99.06, 45.72), (106.68, 45.72)); s.label("RX_IN", (106.68, 45.72))
    note(s, "unterminated: the input is clamped at 4.00 V (one diode above V_DD) and -0.70 V, injecting 33 mA\n"
            "into the rails; series termination (10 + 39 Ω ≈ Z0): 3.46 V max, no clamp current", (12.7, 76.2))
    return s


# ---------------------------------------------------------------------------- Q10.33
def q33():
    s = kisch.Schematic("q10_33", "Q10.33 floating input")
    v = src(s, "VSIN", "V1", "230V 50Hz wiring", (20.32, 55.88))
    c = hcap(s, "C1", "0.06pF stray", 38.1, 48.26); s.wire(v.pin("1"), (20.32, 48.26), c.pin("1"))
    s.wire(c.pin("2"), (55.88, 48.26)); cap_gnd(s, "C2", "5pF input", (55.88, 48.26))
    r1 = s.part("Device:R", "R1", "10G leak", (66.04, 38.1)); r2 = s.part("Device:R", "R2", "10G leak", (66.04, 58.42))
    pwr(s, "+3V3", r1.pin("1")); s.gnd(r2.pin("2")); s.wire(r1.pin("2"), r2.pin("1"))
    s.wire((55.88, 48.26), (66.04, 48.26)); s.dot((55.88, 48.26), (66.04, 48.26))
    u = ic(s, "74LVC1G04", "U1", "unused gate", (96.52, 48.26)); s.wire((66.04, 48.26), u.pin("2")); lbl_out(s, u.pin("4"), "OUT")
    note(s, "nothing drives the input: leakage parks it near mid-rail and 0.06 pF of stray coupling to mains wiring\n"
            "swings it across the threshold: the output toggles at 50 Hz with 5.9 mA crowbar spikes", (12.7, 76.2))
    return s


# ---------------------------------------------------------------------------- Q10.34
def q34():
    s = kisch.Schematic("q10_34", "Q10.34 latch-up")
    pwr(s, "+3V3", (50.8, 25.4)); rs = s.part("Device:R", "R1", "1Ω supply", (50.8, 33.02)); s.wire((50.8, 25.4), rs.pin("1"))
    qp = s.part("Device:Q_PNP", "Q1", "parasitic PNP", (48.26, 50.8), ref_at=(53.34, 49.53), val_at=(53.34, 52.07))
    mirror_x(s, qp)
    s.wire(rs.pin("2"), qp.pin("E")); s.wire((50.8, 40.64), (76.2, 40.64)); s.dot((50.8, 40.64))
    rnw = s.part("Device:R", "R2", "1k n-well", (76.2, 48.26)); s.wire((76.2, 40.64), rnw.pin("1"))
    s.wire(rnw.pin("2"), (76.2, 60.96)); s.wire(qp.pin("B"), (38.1, 50.8)); s.label("NWELL", (38.1, 50.8), angle=180, justify="right bottom")
    s.wire((76.2, 60.96), (86.36, 60.96)); s.label("NWELL", (86.36, 60.96))
    qn = s.part("Device:Q_NPN", "Q2", "parasitic NPN", (73.66, 71.12), ref_at=(78.74, 69.85), val_at=(78.74, 72.39))
    s.wire((76.2, 60.96), qn.pin("C")); s.gnd(qn.pin("E")); s.dot((76.2, 60.96))
    s.wire(qp.pin("C"), (50.8, 71.12), qn.pin("B")); rps = s.part("Device:R", "R3", "500 p-sub", (50.8, 78.74))
    s.wire((50.8, 71.12), rps.pin("1")); s.gnd(rps.pin("2")); s.dot((50.8, 71.12))
    i = s.part("Simulation_SPICE:IPULSE", "I1", "30mA 10µs injection", (30.48, 78.74), ref_at=(27.94, 77.47), val_at=(27.94, 80.01), justify="right")
    s.wire(i.pin("1"), (30.48, 71.12), (50.8, 71.12)); s.gnd(i.pin("2"))
    note(s, "the PNP (p+ source / n-well / p-substrate) and NPN (n-well / p-sub / n+ source) form a thyristor;\n"
            "a 30 mA, 10 µs injection turns it on and it holds: 1.72 A, V_DD collapses to 1.58 V,\n"
            "until the supply is cycled (then 10 mA again)", (12.7, 99.06))
    return s


# ---------------------------------------------------------------------------- Q10.35
def q35():
    s = kisch.Schematic("q10_35", "Q10.35 slow noisy edge")
    v = src(s, "VPULSE", "V1", "2 µs ramp + noise", (20.32, 58.42))
    s.wire(v.pin("1"), (20.32, 45.72), (35.56, 45.72), (35.56, 76.2)); s.dot((35.56, 45.72))
    u1 = ic(s, "74LVC1G04", "U1", "plain input", (60.96, 45.72)); s.wire((35.56, 45.72), u1.pin("2"))
    u2 = ic(s, "74LVC1G14", "U2", "Schmitt input", (60.96, 76.2)); s.wire((35.56, 76.2), u2.pin("2"))
    lbl_out(s, u1.pin("4"), "OUT_PLAIN"); lbl_out(s, u2.pin("4"), "OUT_SCHMITT")
    note(s, "200 mV p-p noise on a 2 µs edge: the plain input gives 5 output edges, the Schmitt input\n"
            "(0.7 V hysteresis > noise) gives exactly 1", (12.7, 99.06))
    return s


BUILD.update({16: q16, 17: q17, 18: q18, 19: q19, 20: q20, 21: q21, 22: q22, 23: q23, 24: q24, 25: q25,
              26: q26, 27: q27, 28: q28, 29: q29, 30: q30, 31: q31, 32: q32, 33: q33, 34: q34, 35: q35})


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
