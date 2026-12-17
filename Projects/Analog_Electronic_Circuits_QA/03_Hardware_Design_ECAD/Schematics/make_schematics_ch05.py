"""Generate the KiCad schematics for part 5 ("Circuit Diagram") of the Chapter 5 questions.

    python schematics/make_schematics_ch05.py          # all
    python schematics/make_schematics_ch05.py 2 9      # only Q5.2 and Q5.9

Writes schematics/kicad/q5_N.kicad_sch (open in KiCad 10) and the cropped
SVG render diagrams/schematics/q5_N.svg used by the book.  Each sheet is run
through KiCad ERC; unconnected pins are reported.
"""
import sys
from pathlib import Path

import kisch

HERE = Path(__file__).resolve().parent
KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)   # dark blue note colour (r, g, b)
CH = 5


def note(s, txt, at, **kw):
    s.text(txt, at, size=1.27, color=NOTE, italic=True, **kw)


# ---------------------------------------------------------------------------- placement helpers
# All helpers take the position of the FIRST pin (left pin of a horizontal part, top pin of a
# vertical part, "+" input of an op-amp), so wiring can be planned on the 2.54 mm grid.
_pw = [0]


def pwr(s, name, at):
    _pw[0] += 1
    if name.startswith("-"):
        s.part(f"power:{name}", f"#PWR{_pw[0]:03d}", name, at, rot=180, ref_at=(at[0], at[1] + 5),
               val_at=(at[0], at[1] + 5.6), hide_ref=True, justify="")
    else:
        s.part(f"power:{name}", f"#PWR{_pw[0]:03d}", name, at, ref_at=(at[0], at[1] - 5), val_at=(at[0], at[1] - 3.8),
               hide_ref=True, justify="")


def Rh(s, ref, val, x, y, lib="Device:R", **kw):
    return s.part(lib, ref, val, (x + 3.81, y), rot=90, **kw)


def Rv(s, ref, val, x, y, lib="Device:R", **kw):
    return s.part(lib, ref, val, (x, y + 3.81), **kw)


def Ch(s, ref, val, x, y, **kw):
    return Rh(s, ref, val, x, y, lib="Device:C", **kw)


def Cv(s, ref, val, x, y, **kw):
    return Rv(s, ref, val, x, y, lib="Device:C", **kw)


def Vsrc(s, ref, val, x, y, lib="Simulation_SPICE:VDC", gnd=True, **kw):
    """Source with + pin at (x, y), - pin at (x, y + 10.16) (grounded unless gnd=False)."""
    p = s.part(lib, ref, val, (x, y + 5.08), **kw)
    if gnd:
        s.gnd(p.pin("2"))
    return p


def op(s, ref, val, x, y, vp="+5V", vn="GND", flip=False, **kw):
    """Op-amp with '+' input at (x, y) and '-' at (x, y + 5.08) (flip=True: '-' on top).
    Output at (x + 15.24, y + 2.54).  Supply pins tied to power symbols."""
    kw.setdefault("ref_at", (x + 10.16, y - 3.81))
    kw.setdefault("val_at", (x + 8.89, y + 10.16))
    if flip:
        u = s.part("Simulation_SPICE:OPAMP", ref, val, (x + 7.62, y + 2.54), rot=0, **kw)
    else:
        u = s.part("Simulation_SPICE:OPAMP", ref, val, (x + 7.62, y + 2.54), **kw)
    if vp:
        pwr(s, vp, u.pin("V+"))
    if vn == "GND":
        s.gnd(u.pin("V-"))
    elif vn:
        s.wire(u.pin("V-"), (u.pin("V-")[0], u.pin("V-")[1] + 2.54))
        pwr(s, vn, (u.pin("V-")[0], u.pin("V-")[1] + 2.54))
    return u


def noninv(s, ref, val, x, y, rg_ref, rg_val, rf_ref, rf_val, vp="+5V", vn="GND", rg_to="GND", out_len=7.62):
    """Non-inverting stage: '+' input at (x, y); Rg from node N = (x - 5.08, y + 20.32) down to ground
    (or to the point rg_to); Rf from N right to the output column.  Returns (u, out_point, N, rg)."""
    u = op(s, ref, val, x, y, vp=vp, vn=vn)
    n = (x - 5.08, y + (25.4 if vn not in ("GND", None, "") else 20.32))
    s.wire((x, y + 5.08), (n[0], y + 5.08), n)
    rf = Rh(s, rf_ref, rf_val, n[0] + 5.08, n[1])
    s.wire(n, rf.pin("1"))
    xo = x + 20.32
    s.wire(rf.pin("2"), (xo, n[1]), (xo, y + 2.54))
    s.wire(u.pin("5"), (xo + out_len, y + 2.54))
    rg = Rv(s, rg_ref, rg_val, n[0], n[1], ref_at=(n[0] - 2.54, n[1] + 2.54), val_at=(n[0] - 2.54, n[1] + 5.08),
            justify="right")
    if rg_to == "GND":
        s.gnd(rg.pin("2"))
    elif rg_to:
        s.wire(rg.pin("2"), rg_to)
    s.dot(n, (xo, y + 2.54))
    return u, (xo + out_len, y + 2.54), n, rg


# ---------------------------------------------------------------------------- Q5.1
def q1():
    s = kisch.Schematic("q5_1", "Q5.1 0-10 mV millivoltmeter, 10 MOhm input")
    v = Vsrc(s, "V1", "0-10mV", 20.32, 50.8)
    r1 = Rv(s, "R1", "10M", 33.02, 50.8)
    s.wire(v.pin("1"), (20.32, 45.72), (39.37, 45.72)); s.wire((33.02, 45.72), r1.pin("1"))
    s.gnd(r1.pin("2"))
    r2 = Rh(s, "R2", "10k", 39.37, 45.72)
    u = op(s, "U1", "AD8603", 55.88, 45.72, vp="+1V8")
    s.wire(r2.pin("2"), (55.88, 45.72))
    r3 = Rh(s, "R3", "10k", 76.2, 48.26)
    s.wire(u.pin("5"), r3.pin("1"))
    m1 = s.part("Device:Ammeter_DC", "M1", "100µA", (93.98, 55.88), ref_at=(97.79, 54.61), val_at=(97.79, 57.15))
    s.wire(r3.pin("2"), (93.98, 48.26), m1.pin("+"))
    r4 = Rv(s, "R4", "100Ω 0.1%", 93.98, 71.12)
    s.wire(m1.pin("-"), r4.pin("1")); s.gnd(r4.pin("2"))
    r5 = Rh(s, "R5", "100k", 73.66, 68.58)
    s.wire((93.98, 68.58), r5.pin("2")); s.wire(r5.pin("1"), (53.34, 68.58), (53.34, 50.8), (55.88, 50.8))
    c1 = Ch(s, "C1", "1nF", 63.5, 63.5)
    s.wire((53.34, 63.5), c1.pin("1")); s.wire(c1.pin("2"), (73.66, 63.5), (73.66, 48.26))
    s.dot((33.02, 45.72), (93.98, 68.58), (53.34, 63.5), (73.66, 48.26))
    s.label("SENSE", (93.98, 66.04), angle=90)
    note(s, "zero error = VOS + IB x 10 MΩ (input open), referred to R4: 1 % FS = 100 µV\n"
            "AD8603: 50 µV + 10 µV = 0.6 % FS;  LF411-class: 2 mV + 2 mV = 40 % FS", (17.78, 93.98))
    return s


# ---------------------------------------------------------------------------- Q5.2
def q2():
    s = kisch.Schematic("q5_2", "Q5.2 battery shunt amplifier")
    bt = s.part("Device:Battery", "BT1", "48V pack", (20.32, 55.88))
    ld = s.part("Simulation_SPICE:IDC", "I1", "LOAD 10mA-50A", (40.64, 43.18), ref_at=(44.45, 41.91), val_at=(44.45, 44.45))
    rs = s.part("Device:R_Shunt", "RS1", "1mΩ", (40.64, 63.5), ref_at=(35.56, 62.23), val_at=(35.56, 64.77), justify="right")
    s.wire(bt.pin("1"), (20.32, 33.02), (40.64, 33.02), ld.pin("1"))
    s.wire(ld.pin("2"), rs.pin("1")); s.wire(rs.pin("4"), (40.64, 76.2), (20.32, 76.2), bt.pin("2"))
    s.gnd((40.64, 76.2)); s.dot((40.64, 76.2))
    u, o, n, rg = noninv(s, "U1", "gain 50", 63.5, 55.88, "R1", "1k", "R2", "49k", rg_to=None, out_len=10.16)
    s.wire(rs.pin("2"), (48.26, 60.96), (48.26, 55.88), (63.5, 55.88))
    s.wire(rs.pin("3"), (45.72, 66.04), (45.72, 86.36), (58.42, 86.36), rg.pin("2"))
    s.label("ADC_IN", o)
    note(s, "R1 returns to the shunt's own sense pin (Kelvin), not to the chassis ground\n"
            "VOS = 150 µV reads as 150 mA of false current (10 µV zero-drift: 10 mA)", (17.78, 96.52))
    return s


# ---------------------------------------------------------------------------- Q5.3
def q3():
    s = kisch.Schematic("q5_3", "Q5.3 shared ground return error")
    v = Vsrc(s, "V1", "5mV", 20.32, 45.72, gnd=False, ref_at=(15.24, 49.53), val_at=(15.24, 52.07), justify="right")
    u, o, n, rg = noninv(s, "U1", "x100", 40.64, 40.64, "R1", "1k", "R2", "99k", rg_to=(35.56, 76.2))
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    s.label("VOUT", o)
    s.wire(v.pin("2"), (20.32, 76.2), (45.72, 76.2))
    rt = Rh(s, "R3", "10mΩ trace", 45.72, 76.2)
    s.wire(rt.pin("2"), (73.66, 76.2))
    s.gnd((20.32, 76.2))
    k = s.part("Device:L", "K1", "RELAY 200mA", (73.66, 68.58), ref_at=(76.2, 67.31), val_at=(76.2, 69.85))
    s.wire(k.pin("2"), (73.66, 76.2)); pwr(s, "+5V", k.pin("1"))
    s.dot((35.56, 76.2), (20.32, 76.2))
    s.label("GND_A", (22.86, 76.2)); s.label("GND_B", (60.96, 76.2))
    note(s, "relay current returns through the 10 mΩ trace from GND_B to GND_A (supply ground)\n"
            "drawn as fixed: R1 returns at GND_A, the sensor's own reference (Kelvin/star)\n"
            "bad layout, R1 returned at GND_B: error = 200 mA x 10 mΩ = 2 mV at the input", (17.78, 88.9))
    return s


# ---------------------------------------------------------------------------- Q5.4
def q4():
    s = kisch.Schematic("q5_4", "Q5.4 input clamp leakage")
    i1 = Vsrc(s, "I1", "1nA", 20.32, 45.72, lib="Simulation_SPICE:IDC", ref_at=(15.24, 49.53), val_at=(15.24, 52.07),
              justify="right")
    r1 = Rv(s, "R1", "10M", 33.02, 45.72)
    s.wire(i1.pin("1"), (20.32, 40.64), (38.1, 40.64)); s.wire((33.02, 40.64), r1.pin("1")); s.gnd(r1.pin("2"))
    r2 = Rh(s, "R2", "10k", 38.1, 40.64)
    d1 = s.part("Device:D", "D1", "", (53.34, 50.8), rot=270, ref_at=(49.53, 50.8), hide_val=True, justify="right")
    d2 = s.part("Device:D", "D2", "", (60.96, 50.8), rot=90, ref_at=(64.77, 50.8), hide_val=True)
    s.wire(r2.pin("2"), (68.58, 40.64)); s.wire((53.34, 40.64), d1.pin("A")); s.wire((60.96, 40.64), d2.pin("K"))
    s.wire(d1.pin("K"), (53.34, 58.42), (60.96, 58.42), d2.pin("A")); s.gnd((57.15, 58.42))
    u = op(s, "U1", "AD8603", 68.58, 40.64, vp="+1V8")
    xo = 88.9
    s.wire(u.pin("5"), (96.52, 43.18)); s.wire((xo, 43.18), (xo, 55.88), (66.04, 55.88), (66.04, 45.72), (68.58, 45.72))
    s.label("READING", (96.52, 43.18))
    s.dot((33.02, 40.64), (53.34, 40.64), (60.96, 40.64), (xo, 43.18), (57.15, 58.42))
    note(s, "D1, D2: 1N4148 (≈10 MΩ each near 0 V) or diode-connected PN4117 JFETs (≈10 GΩ each)\n"
            "1N4148: Rin = 10M || 5M = 3.3 MΩ -> a 1 nA source reads 67 % low\n"
            "JFETs: Rin = 9.98 MΩ -> 0.2 % low; R2 limits a ±50 V fault to 5 mA", (17.78, 71.12))
    return s


# ---------------------------------------------------------------------------- Q5.5
def q5():
    s = kisch.Schematic("q5_5", "Q5.5 gain error from resistor tolerance")
    v = Vsrc(s, "V1", "100mV", 20.32, 45.72)
    u, o, n, rg = noninv(s, "U1", "OPA", 40.64, 40.64, "R1", "1k ±1%", "R2", "9k ±1%")
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    s.label("VOUT=1V", o)
    note(s, "G = 1 + R2/R1 = 10\n"
            "worst case with 1 % parts: ±1.8 %;  80 Monte-Carlo boards: σ = 0.74 %\n"
            "0.05 % ratio-matched network: σ = 0.03 %", (17.78, 81.28))
    return s


def follower(s, ref, val, x, y, vp="+5V", vn="GND", out_len=7.62):
    """Unity-gain buffer, '+' at (x, y); feedback loop drawn below the supply symbol. Returns (u, out_point)."""
    u = op(s, ref, val, x, y, vp=vp, vn=vn)
    xo = x + 20.32
    s.wire(u.pin("5"), (xo + out_len, y + 2.54))
    s.wire((xo, y + 2.54), (xo, y + 22.86), (x - 2.54, y + 22.86), (x - 2.54, y + 5.08), (x, y + 5.08))
    s.dot((xo, y + 2.54))
    return u, (xo + out_len, y + 2.54)


def sw(s, ref, val, x, y, **kw):
    """SPST switch, left pin at (x, y), right pin at (x + 10.16, y)."""
    kw.setdefault("ref_at", (x + 5.08, y - 3.81))
    kw.setdefault("val_at", (x + 5.08, y + 3.81))
    return s.part("Switch:SW_SPST", ref, val, (x + 5.08, y), justify="", **kw)


# ---------------------------------------------------------------------------- Q5.6
def q6():
    s = kisch.Schematic("q5_6", "Q5.6 hold capacitor droop")
    v = Vsrc(s, "V1", "5V", 20.32, 45.72)
    k1 = sw(s, "K1", "HOLD relay", 25.4, 40.64)
    s.wire(v.pin("1"), (20.32, 40.64), k1.pin("1"))
    c1 = Cv(s, "C1", "2.2µF PP", 40.64, 45.72, ref_at=(38.1, 48.26), val_at=(38.1, 50.8), justify="right")
    s.wire(k1.pin("2"), (66.04, 40.64)); s.wire((40.64, 40.64), c1.pin("1")); s.gnd(c1.pin("2"))
    rl = Rv(s, "R1", "R_ins", 50.8, 45.72)
    s.wire((50.8, 40.64), rl.pin("1")); s.gnd(rl.pin("2"))
    u, o = follower(s, "U1", "OPA129", 66.04, 40.64, vp="+15V", vn="-15V")
    s.label("HOLD_OUT", o)
    s.dot((40.64, 40.64), (50.8, 40.64))
    note(s, "droop dV/dt = I_leak / C:  5 V / R_ins + 15 pA (relay off-leakage, PCB, op-amp IB)\n"
            "polypropylene 2.2 µF: 3.4 mV/min;  polyester: 13 mV/min;  X7R ceramic: 0.6 V/min", (17.78, 71.12))
    return s


# ---------------------------------------------------------------------------- Q5.7
def q7():
    s = kisch.Schematic("q5_7", "Q5.7 dielectric absorption test")
    v = Vsrc(s, "V1", "10V", 20.32, 45.72)
    s1 = sw(s, "SW1", "CHARGE 60s", 25.4, 40.64)
    s.wire(v.pin("1"), (20.32, 40.64), s1.pin("1"))
    s.wire(s1.pin("2"), (68.58, 40.64))
    s2 = s.part("Switch:SW_SPST", "SW2", "0.1s", (40.64, 50.8), rot=90, ref_at=(34.29, 49.53), val_at=(34.29, 52.07),
                justify="right")
    s.wire((40.64, 40.64), s2.pin("2")); s.gnd(s2.pin("1"))
    c = Cv(s, "C1", "1µF DUT", 55.88, 45.72)
    s.wire((55.88, 40.64), c.pin("1")); s.gnd(c.pin("2"))
    s.wire((68.58, 40.64), (78.74, 40.64))
    ra = Rv(s, "Ra", "", 73.66, 43.18, hide_val=True)
    ca = Cv(s, "Ca", "", 73.66, 53.34, hide_val=True)
    rb = Rv(s, "Rb", "", 83.82, 43.18, hide_val=True)
    cb = Cv(s, "Cb", "", 83.82, 53.34, hide_val=True)
    s.wire((73.66, 40.64), ra.pin("1")); s.wire(ra.pin("2"), ca.pin("1")); s.gnd(ca.pin("2"))
    s.wire((78.74, 40.64), (83.82, 40.64), rb.pin("1")); s.wire(rb.pin("2"), cb.pin("1")); s.gnd(cb.pin("2"))
    s.box((71.12, 38.1), (91.44, 63.5), dashed=True)
    s.text("dielectric absorption\nmodel (inside C1)", (71.12, 35.56), size=1.0)
    s.dot((40.64, 40.64), (55.88, 40.64), (73.66, 40.64), (68.58, 40.64))
    s.label("VC", (48.26, 40.64))
    note(s, "Ca, Cb = soaked charge (0.6 and 0.5 x DA x C) with 2 s and 30 s time constants\n"
            "after the short is removed C1 recovers: PP ~2 mV, PET ~30 mV, X7R ~0.25 V", (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q5.8
def q8():
    s = kisch.Schematic("q5_8", "Q5.8 shunt self-heating")
    bt = s.part("Device:Battery", "BT1", "48V", (20.32, 55.88))
    ld = s.part("Simulation_SPICE:IDC", "I1", "LOAD 30A", (40.64, 43.18), ref_at=(44.45, 41.91), val_at=(44.45, 44.45))
    rs = s.part("Device:R_Shunt", "RS1", "2mΩ 3W", (40.64, 63.5), ref_at=(35.56, 62.23), val_at=(35.56, 64.77), justify="right")
    s.wire(bt.pin("1"), (20.32, 33.02), (40.64, 33.02), ld.pin("1"))
    s.wire(ld.pin("2"), rs.pin("1")); s.wire(rs.pin("4"), (40.64, 76.2), (20.32, 76.2), bt.pin("2"))
    s.gnd((40.64, 76.2)); s.dot((40.64, 76.2))
    u, o, n, rg = noninv(s, "U1", "gain 50", 63.5, 55.88, "R1", "1k", "R2", "49k", rg_to=None, out_len=10.16)
    s.wire(rs.pin("2"), (48.26, 60.96), (48.26, 55.88), (63.5, 55.88))
    s.wire(rs.pin("3"), (45.72, 66.04), (45.72, 86.36), (58.42, 86.36), rg.pin("2"))
    s.label("ADC_IN", o)
    note(s, "1.8 W in the shunt, R_th = 20 K/W -> +36 K;  reading error = TCR x 36 K\n"
            "50 ppm/K: 0.18 %;  400 ppm/K: 1.5 %;  copper trace (3900 ppm/K): 20 % (it heats itself further)", (17.78, 96.52))
    return s


# ---------------------------------------------------------------------------- Q5.9
def q9():
    s = kisch.Schematic("q5_9", "Q5.9 guard ring")
    pwr(s, "+15V", (33.02, 30.48))
    rl = Rv(s, "R1", "100G (board)", 33.02, 30.48, ref_at=(30.48, 33.02), val_at=(30.48, 35.56), justify="right")
    s.label("GUARD", (55.88, 30.48))
    s.wire(rl.pin("2"), (33.02, 38.1))
    rg = Rv(s, "R2", "100G (board)", 45.72, 38.1, ref_at=(43.18, 40.64), val_at=(43.18, 43.18), justify="right")
    s.wire((33.02, 38.1), rg.pin("1"))
    c = Cv(s, "C1", "10nF", 45.72, 50.8, ref_at=(43.18, 53.34), val_at=(43.18, 55.88), justify="right")
    s.wire(rg.pin("2"), (45.72, 48.26), (55.88, 48.26)); s.wire((45.72, 48.26), c.pin("1")); s.gnd(c.pin("2"))
    u, o = follower(s, "U1", "VOS 1mV", 55.88, 48.26, vp="+15V", vn="-15V", out_len=12.7)
    s.wire((83.82, 50.8), (83.82, 30.48), (38.1, 30.48), (38.1, 38.1), (33.02, 38.1))
    s.label("BUF_OUT", o)
    s.dot((45.72, 48.26), (83.82, 50.8), (33.02, 38.1))
    note(s, "guard ring (copper around the node) driven by the buffer: the +15 V leakage lands on the guard\n"
            "unguarded (R1 straight to the node): 130 pA -> +13 mV/s;  guarded: 1 mV / 100 GΩ = 10 fA", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q5.10
def q10():
    s = kisch.Schematic("q5_10", "Q5.10 switch charge injection")
    v = Vsrc(s, "V1", "1V", 20.32, 45.72)
    s1 = sw(s, "SW1", "Ron 100Ω", 25.4, 40.64)
    s.wire(v.pin("1"), (20.32, 40.64), s1.pin("1"))
    c = Cv(s, "C1", "C_H 100p/1n/10n", 55.88, 45.72)
    s.wire(s1.pin("2"), (60.96, 40.64)); s.wire((55.88, 40.64), c.pin("1")); s.gnd(c.pin("2"))
    cj = Cv(s, "C2", "0.33pF (gate-channel)", 45.72, 25.4, ref_at=(48.26, 27.94), val_at=(48.26, 30.48))
    s.wire(cj.pin("2"), (45.72, 40.64))
    vg = Vsrc(s, "V2", "GATE 15V->0", 33.02, 15.24, lib="Simulation_SPICE:VPULSE", ref_at=(27.94, 19.05),
              val_at=(27.94, 21.59), justify="right")
    s.wire(vg.pin("1"), (33.02, 12.7), (45.72, 12.7), (45.72, 25.4))
    s.label("VHOLD", (60.96, 40.64))
    s.dot((45.72, 40.64), (55.88, 40.64))
    note(s, "at turn-off the gate swing couples Q = 0.33 pF x 15 V = 5 pC onto the hold node\n"
            "pedestal = -Q / C_H: 100 pF: -49 mV;  1 nF: -5 mV;  10 nF: -0.5 mV", (17.78, 68.58))
    return s


def inv(s, ref, val, x, y, ri_ref, ri_val, rf_ref, rf_val, rc_ref=None, rc_val=None, vp="+5V", vn="GND",
        out_len=7.62, plus_free=False):
    """Inverting stage: '+' at (x, y) returned to ground (through Rc if given) via a stub above;
    Rin from (x - 17.78, y + 5.08) to the summing node N = (x - 5.08, y + 5.08); Rf from N (row y + 20.32)
    to the output column.  Returns (u, out_point, input_point)."""
    u = op(s, ref, val, x, y, vp=vp, vn=vn)
    s.wire((x, y), (x - 2.54, y), (x - 2.54, y - 5.08))
    if plus_free:
        pass
    elif rc_ref:
        rc = Rh(s, rc_ref, rc_val, x - 10.16, y - 5.08, ref_at=(x - 10.16, y - 8.89), val_at=(x - 3.81, y - 8.89))
        s.wire(rc.pin("1"), (x - 12.7, y - 5.08))
        s.gnd((x - 12.7, y - 5.08))
    else:
        s.wire((x - 2.54, y - 5.08), (x - 7.62, y - 5.08)); s.gnd((x - 7.62, y - 5.08))
    n = (x - 5.08, y + 5.08)
    s.wire((x, y + 5.08), n)
    ri = Rh(s, ri_ref, ri_val, x - 17.78, y + 5.08)
    s.wire(ri.pin("2"), n)
    yr = y + (25.4 if vn not in ("GND", None, "") else 20.32)
    s.wire(n, (n[0], yr))
    rf = Rh(s, rf_ref, rf_val, n[0] + 5.08, yr)
    s.wire((n[0], yr), rf.pin("1"))
    xo = x + 20.32
    s.wire(rf.pin("2"), (xo, yr), (xo, y + 2.54))
    s.wire(u.pin("5"), (xo + out_len, y + 2.54))
    s.dot(n, (xo, y + 2.54))
    return u, (xo + out_len, y + 2.54), (x - 17.78, y + 5.08)


# ---------------------------------------------------------------------------- Q5.11
def q11():
    s = kisch.Schematic("q5_11", "Q5.11 bias current compensation")
    v = Vsrc(s, "V1", "0/10mV", 20.32, 50.8)
    u, o, i = inv(s, "U1", "IB 50nA", 55.88, 45.72, "R1", "10k", "R2", "1M", "R3", "9.9k")
    s.wire(v.pin("1"), (20.32, 50.8), i)
    s.label("VOUT", o)
    note(s, "R3 = R1 || R2 makes both inputs see the same resistance: the bias-current errors cancel\n"
            "R3 shorted: Vout = IB- x R2 = +45 mV;  R3 = 9.9 k: IOS x R2 = -10 mV;  CMOS: 1 µV",
         (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q5.12
def q12():
    s = kisch.Schematic("q5_12", "Q5.12 offset times noise gain")
    v = Vsrc(s, "V1", "1mV 1kHz", 20.32, 45.72)
    u, o, n, rg = noninv(s, "U1", "VOS 1mV", 40.64, 40.64, "R1", "1k", "R2", "999k", rg_to=None)
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    c = Cv(s, "C1", "100µF (option c)", 35.56, 68.58, ref_at=(33.02, 71.12), val_at=(33.02, 73.66), justify="right")
    s.wire(rg.pin("2"), c.pin("1")); s.gnd(c.pin("2"))
    s.label("VOUT", o)
    note(s, "a) C1 shorted: DC output = VOS x (1 + R2/R1) = 1.000 V\n"
            "b) inverting -R2/R1 has the same noise gain 1001: 1.001 V\n"
            "c) C1 in series with R1: DC gain 1, output offset only ~1 mV; signal gain still 1000",
         (17.78, 93.98))
    return s


# ---------------------------------------------------------------------------- Q5.13
def q13():
    s = kisch.Schematic("q5_13", "Q5.13 supply ripple and PSRR")
    vr = Vsrc(s, "V2", "5V + 100mV ripple", 20.32, 22.86, ref_at=(15.24, 26.67), val_at=(15.24, 29.21), justify="right")
    r = Rh(s, "R3", "10Ω", 25.4, 17.78)
    s.wire(vr.pin("1"), (20.32, 17.78), r.pin("1"))
    c = Cv(s, "C1", "10µF", 38.1, 22.86)
    s.wire(r.pin("2"), (50.8, 17.78), (50.8, 30.48)); s.wire((38.1, 17.78), c.pin("1")); s.gnd(c.pin("2"))
    u, o, n, rg = noninv(s, "U1", "PSRR 97dB", 45.72, 38.1, "R1", "1k", "R2", "99k", vp=None)
    s.wire((50.8, 30.48), u.pin("V+"))
    s.wire((45.72, 38.1), (35.56, 38.1)); s.gnd((35.56, 38.1))
    s.label("RAIL", (40.64, 17.78)); s.label("VOUT", o)
    s.dot((38.1, 17.78))
    note(s, "input grounded: any output ripple is supply ripple / PSRR x noise gain (100)\n"
            "100 Hz ripple: 0.14 mV out;  100 kHz: 100 mV out;  with R3/C1 filter: 1.6 mV",
         (17.78, 81.28))
    return s


# ---------------------------------------------------------------------------- Q5.14
def q14():
    s = kisch.Schematic("q5_14", "Q5.14 input capacitance")
    v = Vsrc(s, "V1", "1V step", 20.32, 45.72)
    r = Rh(s, "R1", "1M (sensor)", 25.4, 40.64)
    s.wire(v.pin("1"), (20.32, 40.64), r.pin("1"))
    c = Cv(s, "C1", "3/13/33pF", 40.64, 45.72)
    s.wire(r.pin("2"), (55.88, 40.64)); s.wire((40.64, 40.64), c.pin("1")); s.gnd(c.pin("2"))
    u, o = follower(s, "U1", "GBW 10MHz", 55.88, 40.64)
    s.label("VOUT", o); s.dot((40.64, 40.64))
    note(s, "C1 = op-amp input (3 pF) + pad, ESD diode and trace capacitance\n"
            "f3dB = 1 / (2π x 1 MΩ x C1): 53 kHz, 12 kHz, 5 kHz", (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q5.15
def q15():
    s = kisch.Schematic("q5_15", "Q5.15 CMRR in a follower")
    v = Vsrc(s, "V1", "0-10V ramp", 20.32, 45.72)
    u, o = follower(s, "U1", "CMRR 80-120dB", 40.64, 40.64, vp="+15V", vn="-15V")
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    s.label("VOUT", o)
    note(s, "a follower's input swings with its common-mode voltage:\n"
            "error = VOS + VCM / CMRR;  80 dB at 10 V: 1 mV (100 ppm gain error)", (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q5.16
def q16():
    s = kisch.Schematic("q5_16", "Q5.16 slew rate")
    v = Vsrc(s, "V1", "10Vpk 5k/20kHz", 20.32, 45.72, lib="Simulation_SPICE:VSIN")
    u, o = follower(s, "U1", "SR 0.5V/µs", 40.64, 40.64, vp="+15V", vn="-15V", out_len=12.7)
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    rl = Rv(s, "R1", "10k", 66.04, 43.18)
    s.gnd(rl.pin("2")); s.dot((66.04, 43.18)); s.label("VOUT", o)
    note(s, "full-power bandwidth = SR / (2π Vp) = 0.5 V/µs / (2π x 10 V) = 8 kHz\n"
            "above it the output becomes a triangle with slopes of ±SR", (17.78, 76.2))
    return s


# ---------------------------------------------------------------------------- Q5.17
def q17():
    s = kisch.Schematic("q5_17", "Q5.17 settling time")
    v = Vsrc(s, "V1", "0->0.5V step", 20.32, 45.72, lib="Simulation_SPICE:VPULSE")
    u, o, n, rg = noninv(s, "U1", "GBW 1-10M", 40.64, 40.64, "R1", "1k", "R2", "9k", vp="+15V", vn="-15V",
                         out_len=10.16)
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    s.label("ADC_IN", o)
    note(s, "single-pole settling: t = τ ln(1/ε), τ = 1/(2π x GBW/10)\n"
            "GBW 1 MHz: 1 % in 7 µs, 0.01 % in 15 µs;  GBW 10 MHz: about 10x faster", (17.78, 91.44))
    return s


# ---------------------------------------------------------------------------- Q5.18
def q18():
    s = kisch.Schematic("q5_18", "Q5.18 crossover distortion")
    v = Vsrc(s, "V1", "1Vpk 1kHz", 20.32, 45.72, lib="Simulation_SPICE:VSIN")
    u = op(s, "U1", "SR 0.5V/µs", 40.64, 40.64, vp="+15V", vn="-15V")
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    s.wire(u.pin("5"), (58.42, 43.18), (58.42, 50.8))
    d1 = s.part("Device:D", "D1", "", (62.23, 43.18), rot=180, ref_at=(62.23, 39.37), hide_val=True, justify="")
    d2 = s.part("Device:D", "D2", "", (62.23, 50.8), rot=0, ref_at=(62.23, 54.61), hide_val=True, justify="")
    s.wire((58.42, 50.8), d2.pin("K")); s.wire(d1.pin("K"), (99.06, 43.18)); s.wire(d2.pin("A"), (66.04, 50.8), (66.04, 43.18))
    rl = Rv(s, "R1", "1k load", 76.2, 43.18)
    s.gnd(rl.pin("2"))
    rb = Rv(s, "R2", "4.7k bias", 88.9, 43.18)
    s.wire(rb.pin("2"), (88.9, 53.34)); pwr(s, "-15V", (88.9, 53.34))
    s.wire((66.04, 50.8), (66.04, 63.5), (35.56, 63.5), (35.56, 45.72), (40.64, 45.72))
    s.dot((58.42, 43.18), (66.04, 43.18), (66.04, 50.8), (76.2, 43.18), (88.9, 43.18))
    s.label("VLOAD", (99.06, 43.18))
    note(s, "D1/D2 model a class-B push-pull output with a ±0.6 V dead band\n"
            "feedback from the load puts the dead band inside the loop; R2 keeps D1 conducting (class A)",
         (17.78, 76.2))
    return s


# ---------------------------------------------------------------------------- Q5.19
def q19():
    s = kisch.Schematic("q5_19", "Q5.19 capacitive load")
    v = Vsrc(s, "V1", "1V step", 20.32, 45.72, lib="Simulation_SPICE:VPULSE")
    u, o = follower(s, "U1", "Ro 50Ω", 40.64, 40.64, out_len=5.08)
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    ri = Rh(s, "R1", "47Ω", o[0], o[1])
    cl = Cv(s, "C1", "10nF cable", o[0] + 12.7, o[1])
    s.wire(ri.pin("2"), (o[0] + 17.78, o[1])); s.gnd(cl.pin("2"))
    s.dot((o[0] + 12.7, o[1])); s.label("LOAD", (o[0] + 17.78, o[1]))
    note(s, "feedback is taken BEFORE R1, so the 10 nF pole is outside the loop\n"
            "without R1: 50 Ω open-loop output resistance x 10 nF = 318 kHz pole inside the loop -> ringing",
         (17.78, 76.2))
    return s


# ---------------------------------------------------------------------------- Q5.20
def q20():
    s = kisch.Schematic("q5_20", "Q5.20 gain error from loop gain")
    v = Vsrc(s, "V1", "10mV sine", 20.32, 45.72, lib="Simulation_SPICE:VSIN")
    u, o, n, rg = noninv(s, "U1", "AOL 100dB", 40.64, 40.64, "R1", "1k", "R2", "99k", vp="+15V", vn="-15V")
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    s.label("VOUT", o)
    note(s, "G = G0 / (1 + G0 / A(f)),  G0 = 100,  A(f) = 10^5 / (1 + j f / fp)\n"
            "GBW 1 MHz: loop gain 10 at 1 kHz -> -0.6 % gain but -5.7° phase error", (17.78, 91.44))
    return s


# ---------------------------------------------------------------------------- Q5.21
def q21():
    s = kisch.Schematic("q5_21", "Q5.21 RRIO input crossover")
    v = Vsrc(s, "V1", "0-5V", 20.32, 45.72)
    u, o = follower(s, "U1", "RRIO", 40.64, 40.64)
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    s.label("VOUT", o)
    note(s, "inside a two-pair RRIO input: PMOS pair works near 0 V, NMOS pair near V+\n"
            "they hand over at about V+ - 1.2 V = 3.8 V: VOS steps by 300 µV there\n"
            "fix: keep the common-mode below 3.8 V, use an inverting stage, or a zero-crossover part",
         (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q5.22
def q22():
    s = kisch.Schematic("q5_22", "Q5.22 rail-to-rail output floor")
    v = Vsrc(s, "V1", "0-0.6V", 20.32, 45.72)
    u, o = follower(s, "U1", "RRO Ro 50Ω", 40.64, 40.64, out_len=10.16)
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    rl = Rv(s, "R1", "1k / 10k", 66.04, 33.02)
    s.wire(rl.pin("2"), (66.04, 43.18)); pwr(s, "+5V", rl.pin("1"))
    s.dot((66.04, 43.18)); s.label("VOUT", o)
    note(s, "R1 pulls up to +5 V, so the op-amp must sink current when VOUT is near 0 V\n"
            "floor = I_sink x R_o,sat: no load 5 mV, 10 k: 30 mV, 1 k: 0.24 V", (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q5.23
def q23():
    s = kisch.Schematic("q5_23", "Q5.23 battery headroom")
    v = Vsrc(s, "V1", "0.45V ± 0.4V", 20.32, 45.72, lib="Simulation_SPICE:VSIN")
    u, o, n, rg = noninv(s, "U1", "RRIO", 40.64, 40.64, "R1", "10k", "R2", "10k", vp="+BATT", out_len=10.16)
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    rl = Rv(s, "R3", "1k", 68.58, 43.18)
    s.gnd(rl.pin("2")); s.dot((68.58, 43.18)); s.label("VOUT", o)
    note(s, "+BATT: Li-ion / 2xAA rail falling from 3.0 V to 1.8 V\n"
            "needed output peak 1.7 V; at 1.8 V the stage clips at about 1.6 V", (17.78, 81.28))
    return s


# ---------------------------------------------------------------------------- Q5.24
def q24():
    s = kisch.Schematic("q5_24", "Q5.24 SAR ADC driver")
    v = Vsrc(s, "V1", "2V", 20.32, 45.72)
    u, o = follower(s, "U1", "RRIO", 40.64, 40.64, out_len=5.08)
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    r = Rh(s, "R1", "22Ω", o[0], o[1])
    c = Cv(s, "C1", "2.2nF", o[0] + 12.7, o[1])
    s.gnd(c.pin("2"))
    sa = sw(s, "SW1", "SAMPLE", o[0] + 25.4, o[1])
    cs = Cv(s, "C2", "20pF", o[0] + 40.64, o[1])
    s.wire(r.pin("2"), sa.pin("1")); s.wire(sa.pin("2"), (o[0] + 40.64, o[1])); s.gnd(cs.pin("2"))
    s.box((o[0] + 22.86, o[1] - 10.16), (o[0] + 50.8, o[1] + 17.78), dashed=True)
    s.text("SAR ADC input", (o[0] + 22.86, o[1] - 11.43), size=1.0)
    s.dot((o[0] + 12.7, o[1]))
    note(s, "R1/C1 'flywheel' at the ADC pin supplies the sampling charge; C1 >> C2 (here 110x)\n"
            "it only helps if the op-amp can recharge it in time: 20 MHz amp 0.6 LSB, 2 MHz amp 30 LSB", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q5.25
def q25():
    s = kisch.Schematic("q5_25", "Q5.25 RRIO bias-current crossover")
    v = Vsrc(s, "V1", "0-5V", 20.32, 45.72)
    r = Rh(s, "R1", "1M source", 25.4, 40.64)
    s.wire(v.pin("1"), (20.32, 40.64), r.pin("1")); s.wire(r.pin("2"), (40.64, 40.64))
    u, o = follower(s, "U1", "RRIO", 40.64, 40.64)
    s.label("VOUT", o)
    note(s, "IB = +0.5 nA (PMOS pair) below 3.8 V, -0.5 nA (NMOS pair) above\n"
            "error = -IB x R1: steps by 1 mV at the handover with 1 MΩ, 10 µV with 10 kΩ", (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q5.26
def q26():
    s = kisch.Schematic("q5_26", "Q5.26 noise vs source resistance")
    r = Rh(s, "R1", "Rs 100Ω-10MΩ", 25.4, 40.64)
    s.wire((20.32, 40.64), r.pin("1")); s.wire((20.32, 40.64), (20.32, 45.72)); s.gnd((20.32, 45.72))
    s.wire(r.pin("2"), (40.64, 40.64))
    u, o = follower(s, "U1", "en, in", 40.64, 40.64)
    s.label("VOUT", o)
    note(s, "total input noise density = sqrt(en² + 4kT·Rs + (in·Rs)²)\n"
            "bipolar (1 nV, 2 pA): best below ~1 kΩ;  JFET (5 nV, 1 fA): best above ~10 kΩ", (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q5.27
def q27():
    s = kisch.Schematic("q5_27", "Q5.27 measuring bias current")
    c = Cv(s, "C1", "100pF C0G", 33.02, 40.64, ref_at=(30.48, 43.18), val_at=(30.48, 45.72), justify="right")
    r = Rv(s, "R1", "1G", 45.72, 40.64)
    s.wire((33.02, 40.64), (55.88, 40.64)); s.gnd(c.pin("2")); s.gnd(r.pin("2"))
    u, o = follower(s, "U1", "DUT", 55.88, 40.64)
    s.label("VOUT", o); s.dot((45.72, 40.64))
    note(s, "input open with only C1: VOUT ramps at IB / C1 (10 pA / 100 pF = 0.1 V/s)\n"
            "with R1 = 1 GΩ: VOUT = VOS + IB x 1 GΩ (10 mV); measure VOS first with R1 shorted", (17.78, 76.2))
    return s


# ---------------------------------------------------------------------------- Q5.28
def q28():
    s = kisch.Schematic("q5_28", "Q5.28 micropower front end")
    v = Vsrc(s, "V1", "sensor 0.1V", 20.32, 45.72)
    u, o, n, rg = noninv(s, "U1", "IQ 1µA/50µA/1mA", 40.64, 40.64, "R1", "10k", "R2", "90k", vp="+3V3", out_len=10.16)
    s.wire(v.pin("1"), (20.32, 40.64), (40.64, 40.64))
    s.label("ADC_IN", o)
    note(s, "op-amp powered only while a reading is taken: energy = IQ x 3 V x settling time\n"
            "1 µA, 50 µA and 1 mA parts use about the same energy per reading", (17.78, 81.28))
    return s


# ---------------------------------------------------------------------------- Q5.29
def q29():
    s = kisch.Schematic("q5_29", "Q5.29 dual op-amp thermal coupling")
    v = Vsrc(s, "V1", "10Vpk 5Hz", 20.32, 35.56, lib="Simulation_SPICE:VSIN")
    u, o = follower(s, "U1A", "dual, ch A", 40.64, 30.48, vp="+15V", vn="-15V", out_len=10.16)
    s.wire(v.pin("1"), (20.32, 30.48), (40.64, 30.48))
    rl = Rv(s, "R1", "1k load", 71.12, 33.02)
    s.gnd(rl.pin("2")); s.dot((71.12, 33.02))
    u2, o2, n, rg = noninv(s, "U1B", "ch B x100", 40.64, 81.28, "R2", "1k", "R3", "99k", vp="+15V", vn="-15V")
    s.wire((40.64, 81.28), (35.56, 81.28)); s.gnd((35.56, 81.28))
    s.label("VOUT_B", o2)
    note(s, "channel A dissipates (15 V - |v|)·|v| / RL, up to 56 mW with 1 kΩ: the die warms ~7 K\n"
            "U1A and U1B share one die; channel B's offset drifts 2 µV/K, x100 at its output", (17.78, 129.54))
    return s


# ---------------------------------------------------------------------------- Q5.30
def q30():
    s = kisch.Schematic("q5_30", "Q5.30 composite amplifier")
    v = Vsrc(s, "V1", "0.1V step", 20.32, 45.72, lib="Simulation_SPICE:VPULSE")
    u1 = op(s, "U1", "precise", 33.02, 40.64, vp="+15V", vn="-15V")
    s.wire(v.pin("1"), (20.32, 40.64), (33.02, 40.64))
    u2, o, n2, rg2 = noninv(s, "U2", "fast", 66.04, 40.64, "R3", "1k", "R4", "9k", vp="+15V", vn="-15V")
    s.wire(u1.pin("5"), (58.42, 43.18), (58.42, 40.64), (66.04, 40.64))
    r1 = Rh(s, "R2", "9k", 40.64, 83.82)
    s.wire(r1.pin("2"), (86.36, 83.82), (86.36, 43.18))
    s.wire((33.02, 45.72), (27.94, 45.72), (27.94, 83.82), r1.pin("1"))
    rg1 = Rv(s, "R1", "1k", 27.94, 83.82, ref_at=(25.4, 86.36), val_at=(25.4, 88.9), justify="right")
    s.gnd(rg1.pin("2")); s.dot((27.94, 83.82))
    s.label("VOUT", o)
    note(s, "U2 (fast, 2 mV offset) gives the speed; U1 (20 µV, 1 MHz) closes the overall DC loop\n"
            "overall gain 1 + R2/R1 = 10, U2's local gain 10 raises the loop gain by 10", (17.78, 104.14))
    return s


def chopper_sheet(name, title, notes):
    s = kisch.Schematic(name, title)
    v = Vsrc(s, "V1", "0.5mV", 20.32, 43.18, ref_at=(17.78, 46.99), val_at=(17.78, 49.53), justify="right")
    sw1 = s.part("Switch:SW_SPDT", "SW1", "MOD 10kHz", (35.56, 40.64), rot=180, ref_at=(38.1, 30.48),
                 val_at=(38.1, 32.77), justify="")
    s.wire(v.pin("1"), sw1.pin("A"))
    s.wire(sw1.pin("C"), (27.94, 38.1), (27.94, 33.02)); s.gnd((27.94, 33.02))
    cc = Ch(s, "C1", "1µF", 40.64, 40.64)
    s.wire(sw1.pin("B"), cc.pin("1"))
    rb = Rv(s, "R3", "1M", 50.8, 40.64, ref_at=(48.26, 43.18), val_at=(48.26, 45.72), justify="right")
    s.wire(cc.pin("2"), (60.96, 40.64)); s.gnd(rb.pin("2"))
    u, o, n, rg = noninv(s, "U1", "x100", 60.96, 40.64, "R1", "1k", "R2", "99k")
    sw2 = s.part("Switch:SW_SPDT", "SW2", "DEMOD", (99.06, 43.18), rot=180, ref_at=(101.6, 30.48),
                 val_at=(101.6, 32.77), justify="")
    s.wire(o, (91.44, 43.18), (91.44, 45.72), sw2.pin("A"))
    s.wire(sw2.pin("C"), (93.98, 33.02), (96.52, 33.02)); s.gnd((96.52, 33.02))
    rl = Rh(s, "R4", "10k", 104.14, 43.18)
    s.wire(sw2.pin("B"), rl.pin("1"))
    cl = Cv(s, "C2", "1µF", 114.3, 43.18)
    s.wire(rl.pin("2"), (119.38, 43.18)); s.gnd(cl.pin("2"))
    s.dot((50.8, 40.64), (114.3, 43.18)); s.label("VOUT", (119.38, 43.18))
    note(s, notes, (17.78, 86.36))
    return s


# ---------------------------------------------------------------------------- Q5.31
def q31():
    return chopper_sheet("q5_31", "Q5.31 chopper amplifier",
                         "SW1 chops the input at 10 kHz, C1 blocks U1's offset, SW2 demodulates in step, R4/C2 average\n"
                         "(the Simscape model uses the equivalent ±1 polarity-reversing modulator)\n"
                         "offset and 1/f wander of U1 end up at 10 kHz and are filtered out")


# ---------------------------------------------------------------------------- Q5.32
def q32():
    return chopper_sheet("q5_32", "Q5.32 chopper ripple",
                         "before R4/C2 the offset appears as a square wave at the 10 kHz chopping frequency\n"
                         "R4 x C2 = 10 µs, 100 µs, 10 ms: ripple falls with the RC, bandwidth falls too")


# ---------------------------------------------------------------------------- Q5.33
def q33():
    s = kisch.Schematic("q5_33", "Q5.33 zero-drift shunt amplifier")
    bt = s.part("Device:Battery", "BT1", "48V pack", (20.32, 55.88))
    ld = s.part("Simulation_SPICE:IDC", "I1", "LOAD 1A", (40.64, 43.18), ref_at=(44.45, 41.91), val_at=(44.45, 44.45))
    rs = s.part("Device:R_Shunt", "RS1", "1mΩ", (40.64, 63.5), ref_at=(35.56, 62.23), val_at=(35.56, 64.77), justify="right")
    s.wire(bt.pin("1"), (20.32, 33.02), (40.64, 33.02), ld.pin("1"))
    s.wire(ld.pin("2"), rs.pin("1")); s.wire(rs.pin("4"), (40.64, 76.2), (20.32, 76.2), bt.pin("2"))
    s.gnd((40.64, 76.2)); s.dot((40.64, 76.2))
    u, o, n, rg = noninv(s, "U1", "zero-drift", 63.5, 55.88, "R1", "1k", "R2", "49k", rg_to=None, out_len=10.16)
    s.wire(rs.pin("2"), (48.26, 60.96), (48.26, 55.88), (63.5, 55.88))
    s.wire(rs.pin("3"), (45.72, 66.04), (45.72, 86.36), (58.42, 86.36), rg.pin("2"))
    s.label("ADC_IN", o)
    note(s, "offset drift x 1 mΩ shunt: 5 µV/K over -65 K / +60 K = -325 / +300 mA of false current\n"
            "auto-zero op-amp (0.02 µV/K): about 1 mA over the whole -40 ... +85 °C range", (17.78, 96.52))
    return s


# ---------------------------------------------------------------------------- Q5.34
def q34():
    s = kisch.Schematic("q5_34", "Q5.34 thermal EMF at the input pins")
    v = Vsrc(s, "V1", "sensor 0V", 20.32, 45.72)
    j1 = Vsrc(s, "V2", "J1 35µV/K", 33.02, 30.48, gnd=False, ref_at=(35.56, 33.02), val_at=(35.56, 35.56))
    s.wire(v.pin("1"), (20.32, 40.64), (27.94, 40.64), (27.94, 25.4), (33.02, 25.4), (33.02, 30.48))
    s.wire(j1.pin("2"), (33.02, 45.72), (45.72, 45.72))
    u, o, n, rg = noninv(s, "U1", "x1000", 45.72, 45.72, "R1", "1k", "R2", "999k", rg_to=None)
    j2 = Vsrc(s, "V3", "J2 35µV/K", 25.4, 78.74, gnd=False, ref_at=(27.94, 81.28), val_at=(27.94, 83.82))
    s.wire(rg.pin("2"), (40.64, 78.74), (25.4, 78.74))
    s.wire(j2.pin("2"), (25.4, 91.44), (20.32, 91.44), (20.32, 55.88))
    s.dot((20.32, 55.88))
    h = s.part("Device:Heater", "HT1", "0.5W regulator", (83.82, 76.2))
    pwr(s, "+12V", h.pin("1")); s.gnd(h.pin("2"))
    s.label("VOUT", o)
    note(s, "V2, V3 model the copper-to-Kovar junctions at the two input pins (35 µV/K each, opposing)\n"
            "they cancel only if both pins are at the same temperature: keep heat sources symmetric/away",
         (17.78, 104.14))
    return s


# ---------------------------------------------------------------------------- Q5.35
def q35():
    s = kisch.Schematic("q5_35", "Q5.35 auto-zero input current")
    r = Rv(s, "R1", "1M / 1k", 25.4, 40.64)
    c = Cv(s, "C1", "100pF", 40.64, 40.64)
    s.wire((25.4, 40.64), (55.88, 40.64)); s.gnd(r.pin("2")); s.gnd(c.pin("2"))
    u, o = follower(s, "U1", "auto-zero", 55.88, 40.64)
    s.label("VOUT", o); s.dot((40.64, 40.64))
    note(s, "the AZ switches inject charge into the inputs at 25 kHz: spikes plus a net average current\n"
            "12.5 pA average x 1 MΩ = 12.5 µV of offset (plus spikes); negligible from 1 kΩ", (17.78, 76.2))
    return s


def diffamp(s, ref, val, x, y, rv=("10k", "10k", "10k", "10k"), vp="+15V", vn="-15V", refs=("R1", "R2", "R3", "R4"),
            out_len=7.62):
    """4-resistor difference amplifier: '+' input of the op-amp at (x, y).
    Returns (u, out, inP, inN, ref): inP/inN are the left ends of R3/R1, ref the top end of R4."""
    u = op(s, ref, val, x, y, vp=vp, vn=vn)
    r3 = Rh(s, refs[2], rv[2], x - 17.78, y - 5.08)
    s.wire(r3.pin("2"), (x - 2.54, y - 5.08), (x - 2.54, y), (x, y))
    r4 = Rv(s, refs[3], rv[3], x - 2.54, y - 15.24, ref_at=(x - 5.08, y - 12.7), val_at=(x - 5.08, y - 10.16),
            justify="right")
    s.wire(r4.pin("2"), (x - 2.54, y - 5.08))
    r1 = Rh(s, refs[0], rv[0], x - 17.78, y + 5.08, val_at=(x - 13.97, y + 8.89))
    n = (x - 5.08, y + 5.08)
    s.wire(r1.pin("2"), n); s.wire(n, (x, y + 5.08))
    yr = y + (25.4 if vn not in ("GND", None, "") else 20.32)
    s.wire(n, (n[0], yr))
    r2 = Rh(s, refs[1], rv[1], n[0] + 5.08, yr)
    s.wire((n[0], yr), r2.pin("1"))
    xo = x + 20.32
    s.wire(r2.pin("2"), (xo, yr), (xo, y + 2.54)); s.wire(u.pin("5"), (xo + out_len, y + 2.54))
    s.dot(n, (xo, y + 2.54), (x - 2.54, y - 5.08))
    return u, (xo + out_len, y + 2.54), (x - 17.78, y - 5.08), (x - 17.78, y + 5.08), (x - 2.54, y - 15.24)


def ref_gnd(s, ref):
    s.wire(ref, (ref[0], ref[1] - 2.54), (ref[0] + 5.08, ref[1] - 2.54)); s.gnd((ref[0] + 5.08, ref[1] - 2.54))


# ---------------------------------------------------------------------------- Q5.36
def q36():
    s = kisch.Schematic("q5_36", "Q5.36 difference amplifier matching")
    u, o, ip, im, rf = diffamp(s, "U1", "ideal", 55.88, 45.72, rv=("10k ±ε", "10k ±ε", "10k ±ε", "10k ±ε"))
    ref_gnd(s, rf)
    v = Vsrc(s, "V1", "VCM ±10V", 25.4, 50.8)
    s.wire(v.pin("1"), (25.4, 40.64), ip); s.wire((33.02, 40.64), (33.02, 50.8), im)
    s.dot((33.02, 40.64)); s.label("VOUT", o)
    note(s, "VOUT = (R2/R1)(VP - VN) for perfect ratios R2/R1 = R4/R3\n"
            "worst-case mismatch ε per resistor: CMRR ≈ (1 + G) / 4ε -> 0.1 %: 54 dB, 1 %: 34 dB", (17.78, 88.9))
    return s


# ---------------------------------------------------------------------------- Q5.37
def q37():
    s = kisch.Schematic("q5_37", "Q5.37 high-side current sense")
    bus = Vsrc(s, "V1", "BUS 0-48V", 7.62, 30.48)
    rs = s.part("Device:R_Shunt", "RS1", "50mΩ", (33.02, 40.64), ref_at=(27.94, 39.37), val_at=(27.94, 41.91), justify="right")
    s.wire(bus.pin("1"), (7.62, 25.4), (33.02, 25.4), rs.pin("1"))
    ld = s.part("Simulation_SPICE:IDC", "I1", "LOAD 10A", (33.02, 63.5), ref_at=(27.94, 62.23), val_at=(27.94, 64.77), justify="right")
    s.wire(rs.pin("4"), ld.pin("1")); s.gnd(ld.pin("2"))
    u, o, ip, im, rf = diffamp(s, "U1", "", 76.2, 45.72, rv=("1M", "100k", "1M", "100k"), out_len=10.16)
    s.wire(rs.pin("2"), (40.64, 38.1), (48.26, 38.1), (48.26, 40.64), ip)
    s.wire(rs.pin("3"), (43.18, 43.18), (43.18, 50.8), im)
    vr = Vsrc(s, "V2", "0.5V ref", 60.96, 17.78)
    s.wire(rf, (73.66, 17.78), (60.96, 17.78))
    s.label("ADC_IN", o)
    note(s, "1M/100k dividers keep the op-amp inputs at 48 V / 11 = 4.4 V while the shunt sits at 48 V\n"
            "matching sets CMRR: 0.1 % discrete -> 3.5 A false reading at 48 V; 0.01 % network -> 0.35 A",
         (12.7, 106.68))
    return s


# ---------------------------------------------------------------------------- Q5.38
def q38():
    s = kisch.Schematic("q5_38", "Q5.38 ground-loop rejection")
    vg = Vsrc(s, "V1", "1V 50Hz ground diff", 17.78, 63.5, lib="Simulation_SPICE:VSIN", ref_at=(15.24, 67.31),
              val_at=(15.24, 69.85), justify="right")
    vs = Vsrc(s, "V2", "0.5V 1kHz", 17.78, 45.72, lib="Simulation_SPICE:VSIN", gnd=False, ref_at=(15.24, 49.53),
              val_at=(15.24, 52.07), justify="right")
    s.wire(vs.pin("2"), vg.pin("1"))
    u, o, ip, im, rf = diffamp(s, "U1", "0.1% R", 71.12, 45.72)
    rw = Rh(s, "R5", "10Ω cable", 22.86, 40.64)
    s.wire(vs.pin("1"), (17.78, 40.64), rw.pin("1")); s.wire(rw.pin("2"), ip)
    s.wire((17.78, 58.42), (40.64, 58.42), (40.64, 50.8), im)
    ref_gnd(s, rf)
    s.dot((17.78, 58.42)); s.label("GND_REMOTE", (22.86, 58.42)); s.label("VOUT", o)
    note(s, "the far board's ground sits 1 V (50 Hz) away from the local ground (V1)\n"
            "single-ended receiver sees signal + V1; the difference amp measures signal relative to GND_REMOTE",
         (12.7, 96.52))
    return s


# ---------------------------------------------------------------------------- Q5.39
def q39():
    s = kisch.Schematic("q5_39", "Q5.39 source impedance imbalance")
    vc = Vsrc(s, "V1", "VCM 1V 50Hz", 17.78, 63.5, lib="Simulation_SPICE:VSIN", ref_at=(15.24, 67.31), val_at=(15.24, 69.85),
              justify="right")
    vd = Vsrc(s, "V2", "100mV", 17.78, 45.72, gnd=False, ref_at=(15.24, 49.53), val_at=(15.24, 52.07), justify="right")
    s.wire(vd.pin("2"), vc.pin("1"))
    u, o, ip, im, rf = diffamp(s, "U1", "", 71.12, 45.72)
    rp = Rh(s, "R5", "1k (sensor)", 22.86, 40.64)
    s.wire(vd.pin("1"), (17.78, 40.64), rp.pin("1")); s.wire(rp.pin("2"), (45.72, 40.64), ip)
    s.wire((17.78, 58.42), (40.64, 58.42), (40.64, 50.8), im)
    ref_gnd(s, rf); s.dot((17.78, 58.42)); s.label("VOUT", o)
    note(s, "R5 adds to R3: 11 k vs 10 k is a 10 % mismatch -> CMRR falls to about 26 dB\n"
            "fix: buffer both inputs (instrumentation amplifier) or keep source impedances balanced", (12.7, 96.52))
    return s


# ---------------------------------------------------------------------------- Q5.40
def q40():
    s = kisch.Schematic("q5_40", "Q5.40 REF pin from a divider")
    vc = Vsrc(s, "V1", "VCM 2V±0.5V", 17.78, 63.5, lib="Simulation_SPICE:VSIN", ref_at=(15.24, 67.31), val_at=(15.24, 69.85),
              justify="right")
    vd = Vsrc(s, "V2", "0/0.5V", 17.78, 45.72, gnd=False, ref_at=(15.24, 49.53), val_at=(15.24, 52.07), justify="right")
    s.wire(vd.pin("2"), vc.pin("1"))
    u, o, ip, im, rf = diffamp(s, "U1", "", 66.04, 45.72, vp="+5V", vn="GND")
    s.wire(vd.pin("1"), (17.78, 40.64), ip)
    s.wire((17.78, 58.42), (35.56, 58.42), (35.56, 50.8), im)
    rt = Rv(s, "R5", "10k", 45.72, 5.08); rb = Rv(s, "R6", "10k", 45.72, 15.24)
    pwr(s, "+5V", rt.pin("1")); s.wire(rt.pin("2"), rb.pin("1")); s.gnd(rb.pin("2"))
    s.wire(rf, (63.5, 12.7), (45.72, 12.7))
    s.dot((45.72, 12.7), (17.78, 58.42)); s.label("VOUT", o)
    note(s, "R5/R6 look like 2.5 V behind 5 kΩ, in series with R4: the bridge is unbalanced\n"
            "gain and CMRR suffer; drive REF from a buffer (or make R4 smaller by the Thevenin R)", (12.7, 88.9))
    return s


def ina(s, ref, val, x, y, rg="202Ω", vp="+15V", vn="-15V", ref_to="GND", out_len=10.16):
    """Instrumentation amplifier symbol (INA128 pinout) centred at (x, y) with R_G drawn at its gain pins.
    Returns (u, out, inP, inN, refpin): inP at (x - 7.62, y - 5.08), inN at (x - 7.62, y + 5.08)."""
    u = s.part("Amplifier_Instrumentation:INA128", ref, val, (x, y), ref_at=(x + 5.08, y - 8.89), val_at=(x - 7.62, y + 12.7), justify="right")
    g = s.part("Device:R_Small", "RG", rg, (x - 10.16, y), ref_at=(x - 12.7, y - 1.27), val_at=(x - 12.7, y + 1.27),
               justify="right")
    s.wire(u.pin("1"), g.pin("1")); s.wire(u.pin("8"), g.pin("2"))
    if vp:
        pwr(s, vp, u.pin("V+"))
    vm = u.pin("V-")
    s.wire(vm, (vm[0], vm[1] + 5.08)); pwr(s, vn, (vm[0], vm[1] + 5.08)) if vn != "GND" else s.gnd((vm[0], vm[1] + 5.08))
    rp = u.pin("Ref")
    if ref_to == "GND":
        s.wire(rp, (rp[0], rp[1] + 2.54), (rp[0] + 5.08, rp[1] + 2.54)); s.gnd((rp[0] + 5.08, rp[1] + 2.54))
    o = u.pin("6")
    s.wire(o, (o[0] + out_len, o[1]))
    return u, (o[0] + out_len, o[1]), u.pin("+"), u.pin("-"), rp


# ---------------------------------------------------------------------------- Q5.41
def q41():
    s = kisch.Schematic("q5_41", "Q5.41 instrumentation amplifier CMRR")
    u, o, ip, im, rp = ina(s, "U1", "3-op-amp in-amp", 55.88, 45.72)
    vc = Vsrc(s, "V1", "VCM ±10V", 17.78, 55.88, ref_at=(15.24, 59.69), val_at=(15.24, 62.23), justify="right")
    vd = Vsrc(s, "V2", "10mV", 17.78, 40.64, gnd=False, ref_at=(15.24, 44.45), val_at=(15.24, 46.99), justify="right")
    s.wire(vd.pin("2"), vc.pin("1"))
    s.wire(vd.pin("1"), (17.78, 35.56), (43.18, 35.56), (43.18, ip[1]), ip)
    s.wire((17.78, 53.34), (43.18, 53.34), (43.18, im[1]), im)
    s.dot((17.78, 53.34)); s.label("VOUT", o)
    note(s, "inside: two input op-amps with gain 1 + 2R/RG = 100 for the difference, 1 for common mode,\n"
            "then a unity-gain difference stage (0.1 % resistors): its CMRR is multiplied by the front-end gain",
         (12.7, 81.28))
    return s


# ---------------------------------------------------------------------------- Q5.42
def q42():
    s = kisch.Schematic("q5_42", "Q5.42 in-amp front-end overload")
    u, o, ip, im, rp = ina(s, "U1", "G=100", 55.88, 45.72)
    vc = Vsrc(s, "V1", "VCM 0-13V", 17.78, 55.88, ref_at=(15.24, 59.69), val_at=(15.24, 62.23), justify="right")
    vd = Vsrc(s, "V2", "50mV", 17.78, 40.64, gnd=False, ref_at=(15.24, 44.45), val_at=(15.24, 46.99), justify="right")
    s.wire(vd.pin("2"), vc.pin("1"))
    s.wire(vd.pin("1"), (17.78, 35.56), (43.18, 35.56), (43.18, ip[1]), ip)
    s.wire((17.78, 53.34), (43.18, 53.34), (43.18, im[1]), im)
    s.dot((17.78, 53.34)); s.label("VOUT", o)
    note(s, "the input op-amps' outputs are VCM ± G·VD/2 = VCM ± 2.5 V: they hit the 13.5 V swing limit\n"
            "at VCM = 11 V although VOUT is only 5 V: check the datasheet's VCM-vs-VOUT diagram", (12.7, 81.28))
    return s


# ---------------------------------------------------------------------------- Q5.43
def q43():
    s = kisch.Schematic("q5_43", "Q5.43 ratiometric bridge")
    vex = Vsrc(s, "V1", "5V excitation", 12.7, 40.64, ref_at=(10.16, 44.45), val_at=(10.16, 46.99), justify="right")
    ra = Rv(s, "R1", "350Ω", 25.4, 33.02); rb = Rv(s, "R2", "350Ω", 25.4, 48.26)
    rc = Rv(s, "R3", "350Ω", 35.56, 33.02); rd = Rv(s, "R4", "350Ω", 35.56, 48.26)
    s.wire(vex.pin("1"), (12.7, 27.94), (35.56, 27.94)); s.wire((25.4, 27.94), ra.pin("1")); s.wire((35.56, 27.94), rc.pin("1"))
    s.wire(ra.pin("2"), rb.pin("1")); s.wire(rc.pin("2"), rd.pin("1")); s.gnd(rb.pin("2")); s.gnd(rd.pin("2"))
    u, o, ip, im, rp = ina(s, "U1", "G=200", 66.04, 45.72, rg="100.5Ω", vp="+5V", vn="GND")
    s.wire((35.56, 43.18), (48.26, 43.18), (48.26, ip[1]), ip); s.wire((25.4, 43.18), (22.86, 43.18), (22.86, 60.96), (50.8, 60.96), (50.8, im[1]), im)
    s.dot((25.4, 27.94), (25.4, 43.18), (35.56, 43.18))
    s.label("ADC_IN", o); s.label("ADC_REF = VEX", (12.7, 27.94), angle=0)
    note(s, "ratiometric: the ADC reference is the same 5 V that excites the bridge,\n"
            "so code = VOUT / VREF = G x ΔR/R and the excitation's ripple and drift cancel", (7.62, 76.2))
    return s


# ---------------------------------------------------------------------------- Q5.44
def q44():
    s = kisch.Schematic("q5_44", "Q5.44 in-amp RFI filter")
    u, o, ip, im, rp = ina(s, "U1", "G=100", 76.2, 45.72)
    v = Vsrc(s, "V1", "1V 200kHz CM", 12.7, 50.8, lib="Simulation_SPICE:VSIN", ref_at=(10.16, 54.61), val_at=(10.16, 57.15),
             justify="right")
    r1 = Rh(s, "R1", "10k", 25.4, 40.64); r2 = Rh(s, "R2", "10k", 25.4, 50.8)
    s.wire(v.pin("1"), (12.7, 40.64), r1.pin("1")); s.wire((20.32, 40.64), (20.32, 50.8), r2.pin("1"))
    c1 = Cv(s, "C1", "1nF", 35.56, 30.48); c2 = Cv(s, "C2", "1.1nF", 35.56, 55.88)
    cd = Cv(s, "C3", "10nF", 45.72, 40.64)
    s.wire(r1.pin("2"), (63.5, 40.64), (63.5, ip[1]), ip); s.wire((35.56, 40.64), (35.56, 38.1))
    s.wire((35.56, 30.48), (35.56, 27.94)); s.gnd((30.48, 27.94)); s.wire((35.56, 27.94), (30.48, 27.94))
    s.wire(r2.pin("2"), (66.04, 50.8), (66.04, im[1]), im); s.wire((35.56, 50.8), c2.pin("1")); s.gnd(c2.pin("2"))
    s.wire((45.72, 48.26), (45.72, 50.8))
    s.dot((20.32, 40.64), (35.56, 40.64), (45.72, 40.64), (35.56, 50.8), (45.72, 50.8)); s.label("VOUT", o)
    note(s, "C1/C2 to ground must match: a 10 % mismatch turns common-mode RF into a differential signal\n"
            "C3 across the inputs (10x C1) swamps the mismatch: 1.0 V -> 0.04 V at the output", (7.62, 76.2))
    return s


# ---------------------------------------------------------------------------- Q5.45
def q45():
    s = kisch.Schematic("q5_45", "Q5.45 in-amp bias return")
    tc = s.part("Device:Thermocouple", "TC1", "type K, 4mV", (33.02, 45.72), ref_at=(27.94, 44.45), val_at=(27.94, 46.99),
                justify="right")
    u, o, ip, im, rp = ina(s, "U1", "G=100", 66.04, 45.72)
    s.wire(tc.pin("+"), (40.64, tc.pin("+")[1]), (40.64, ip[1]), ip)
    s.wire(tc.pin("-"), (45.72, tc.pin("-")[1]), (45.72, im[1]), im)
    rr = Rv(s, "R1", "1M (bias return)", 45.72, 55.88)
    s.wire((45.72, im[1]), rr.pin("1")); s.gnd(rr.pin("2"))
    s.dot((45.72, im[1])); s.label("VOUT", o)
    note(s, "a floating thermocouple gives the input bias currents nowhere to go: the inputs charge\n"
            "the stray capacitance and drift into the rail. R1 (1 MΩ to ground) provides the return path",
         (7.62, 81.28))
    return s


def fd_sheet(name, title, vin_val, vocm_val, notes, vp="+5V", lib_in="Simulation_SPICE:VSIN"):
    """Two-op-amp single-ended-to-differential driver: U2 gives OUT- = VOCM - vin, U1 gives OUT+ = 2 VOCM - OUT-."""
    s = kisch.Schematic(name, title)
    v = Vsrc(s, "V1", vin_val, 20.32, 55.88, lib=lib_in)
    u2, o2, i2 = inv(s, "U2", "", 50.8, 45.72, "R1", "10k", "R2", "10k", vp=vp, plus_free=True)
    s.wire(v.pin("1"), (20.32, 50.8), i2)
    rd1 = Rv(s, "R3", "10k", 48.26, 25.4); rd2 = Rv(s, "R4", "10k", 40.64, 35.56, ref_at=(38.1, 38.1), val_at=(38.1, 40.64),
                                                 justify="right")
    s.wire(rd1.pin("2"), (48.26, 40.64)); s.wire((48.26, 35.56), rd2.pin("1")); s.gnd(rd2.pin("2"))
    s.label("VOCM", rd1.pin("1"))
    u1, o1, i1 = inv(s, "U1", "", 106.68, 45.72, "R5", "10k", "R6", "10k", vp=vp, plus_free=True)
    s.wire(o2, (83.82, 48.26), (83.82, 50.8), i1)
    s.wire((83.82, 48.26), (83.82, 38.1)); s.label("OUT-", (83.82, 38.1), angle=90)
    s.wire((104.14, 40.64), (104.14, 33.02)); s.label("VOCM", (104.14, 33.02))
    s.label("OUT+", o1)
    vc = Vsrc(s, "V2", vocm_val, 129.54, 81.28)
    s.wire(vc.pin("1"), (129.54, 76.2)); s.label("VOCM", (129.54, 76.2))
    s.dot((48.26, 35.56), (83.82, 48.26))
    note(s, notes, (17.78, 99.06))
    return s


def q46():
    return fd_sheet("q5_46", "Q5.46 single-ended to differential", "1Vpk 1kHz", "2.5V",
                    "OUT- = VOCM - VIN (U2, + input at VOCM/2);  OUT+ = 2 VOCM - OUT- = VOCM + VIN (U1)\n"
                    "differential gain 2, output common mode = VOCM: 2 V p-p in -> 4 V p-p differential around 2.5 V")


def q47():
    return fd_sheet("q5_47", "Q5.47 differential headroom on 3.3 V", "1Vpk 1kHz", "1.65V",
                    "single 3.3 V supply: each output only swings 1.65 ± 1 V, yet the ADC sees 4 V p-p\n"
                    "a single-ended stage would need 1.65 ± 2 V and clips at both rails", vp="+3V3")


def q48():
    return fd_sheet("q5_48", "Q5.48 differential routing", "0.5Vpk 1kHz", "2.5V",
                    "route OUT+ and OUT- as a tight pair to the ADC: interference couples almost equally\n"
                    "into both traces (common mode) and the differential ADC rejects it; 10 % mismatch leaves 1/10")


def q49():
    return fd_sheet("q5_49", "Q5.49 VOCM vs ADC input range", "0.4Vpk 1kHz", "0.9V (ADC VCM)",
                    "the ADC (1.8 V supply) has clamp diodes to 0 V and 1.8 V on each input\n"
                    "drive the driver's VOCM from the ADC's VCM output (0.9 V); left at 2.5 V the inputs clamp")


def q50():
    return fd_sheet("q5_50", "Q5.50 even-order cancellation", "0.8Vpk 1kHz", "2.5V",
                    "an equal square-law error on OUT+ and OUT- is common mode: it cancels in OUT+ - OUT-\n"
                    "single leg: 2nd harmonic -42 dBc;  differential: cancelled (only odd orders remain)")


BUILD = {k: globals()[f"q{k}"] for k in range(1, 60) if f"q{k}" in globals()}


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
