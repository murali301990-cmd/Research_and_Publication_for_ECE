"""Generate the KiCad schematics for part 5 ("Circuit Diagram") of the Chapter 3
(Field-Effect Transistors) questions.

    python schematics/make_schematics_ch03.py          # all
    python schematics/make_schematics_ch03.py 2 9      # only Q3.2 and Q3.9

Writes schematics/kicad/q3_N.kicad_sch (open in KiCad 10) and the cropped
SVG render diagrams/schematics/q3_N.svg used by the book.  Each sheet is run
through KiCad ERC; unconnected pins are reported.
"""
import sys
from pathlib import Path

import kisch

HERE = Path(__file__).resolve().parent
KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)   # dark blue note colour (r, g, b)
CH = 3


def note(s, txt, at, **kw):
    s.text(txt, at, size=1.27, color=NOTE, italic=True, **kw)


def q(s, lib, ref, val, at, dx=7.62, **kw):
    """Place a 3-terminal transistor with its reference/value text clear of the D/S wires."""
    return s.part(lib, ref, val, at, ref_at=(at[0] + dx, at[1] - 1.27), val_at=(at[0] + dx, at[1] + 1.27), **kw)


def hr(s, ref, val, at, lib="Device:R", up=3.3):
    """Horizontal (90 deg) two-terminal part, text above it."""
    return s.part(lib, ref, val, at, rot=90, ref_at=(at[0], at[1] - up), val_at=(at[0], at[1] + up))


BUILD = {}


# ---------------------------------------------------------------------------- Q3.1
def q1():
    s = kisch.Schematic("q3_1", "Q3.1 MOSFET drain curves")
    vg = s.part("Simulation_SPICE:VDC", "V2", "VGS 2.0/2.25/2.5V", (20.32, 66.04), ref_at=(17.78, 64.77), val_at=(17.78, 67.31), justify="right")
    m1 = q(s, "Device:Q_NMOS", "Q1", "2N7000-class", (33.02, 60.96))
    vd = s.part("Simulation_SPICE:VDC", "V1", "VDS sweep -0.5..10V", (66.04, 60.96))
    s.wire(vg.pin("1"), m1.pin("G"))
    s.wire(m1.pin("D"), (35.56, 45.72), (66.04, 45.72), vd.pin("1"))
    s.wire(vg.pin("2"), (20.32, 76.2), (66.04, 76.2), vd.pin("2"))
    s.wire(m1.pin("S"), (35.56, 76.2))
    s.gnd((35.56, 76.2)); s.dot((35.56, 76.2))
    s.label("DRAIN", (40.64, 45.72))
    note(s, "Vth = 1.6 V, k = 26 mA/V²\n"
            "linear (VDS < VGS - Vth):  ID = 2k[(VGS - Vth)VDS - VDS²/2]  → resistor 1/(2k(VGS - Vth))\n"
            "saturation (VDS > VGS - Vth):  ID = k(VGS - Vth)²  → current source", (10.16, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.2
def q2():
    s = kisch.Schematic("q3_2", "Q3.2 MOSFET lamp switch")
    v2 = s.part("Simulation_SPICE:VPULSE", "V2", "0/10V", (12.7, 63.5))
    r1 = hr(s, "R1", "10M", (22.86, 58.42))
    sw = s.part("Switch:SW_SPST", "SW1", "gate wire", (33.02, 58.42), ref_at=(33.02, 54.61), val_at=(33.02, 62.23))
    m1 = q(s, "Device:Q_NMOS", "Q1", "2N7000", (43.18, 58.42))
    la = s.part("Device:Lamp", "LA1", "10V 0.1A", (45.72, 43.18), ref_at=(49.53, 41.91), val_at=(49.53, 44.45))
    p10 = s.part("power:+10V", "#PWR01", "+10V", (45.72, 33.02), ref_at=(45.72, 38), val_at=(45.72, 29.21), hide_ref=True, justify="")
    s.wire(v2.pin("1"), r1.pin("1")); s.wire(r1.pin("2"), sw.pin("A"))
    s.wire(p10.pin("1"), la.pin("+")); s.wire(la.pin("-"), m1.pin("D"))
    s.wire(v2.pin("2"), (12.7, 73.66), (45.72, 73.66), m1.pin("S"))
    s.gnd((12.7, 73.66)); s.dot((12.7, 73.66))
    note(s, "10 MΩ × Ciss (≈ 50 pF) = 0.5 ms: gate reaches Vth in 0.09 ms\n"
            "open SW1 and Ciss holds the charge: the lamp stays on\n"
            "VGS = 10 V: RDS ≈ 2.3 Ω, 0.23 V, 22 mW;  VGS = 2.5 V: 21 mA, 7.9 V, 166 mW", (10.16, 86.36))
    return s


# ---------------------------------------------------------------------------- Q3.3
def q3():
    s = kisch.Schematic("q3_3", "Q3.3 FET transfer curves")
    vg = s.part("Simulation_SPICE:VDC", "V1", "VGS sweep -4..+4V", (15.24, 66.04))
    m1 = q(s, "Device:Q_NMOS", "Q1", "enh. Vth +1.6V", (38.1, 60.96), dx=5.08)
    m2 = q(s, "Device:Q_NMOS_Depletion", "Q2", "depl. Vth -2.5V", (71.12, 60.96), dx=5.08)
    rg = hr(s, "R1", "1k", (96.52, 60.96))
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 5mA Vp -2V", (109.22, 60.96), dx=5.08)
    vd = s.part("Simulation_SPICE:VDC", "V2", "10V", (137.16, 60.96))
    s.wire(vg.pin("1"), (15.24, 60.96), m1.pin("G")); s.wire(m1.pin("G"), m2.pin("G")); s.wire(m2.pin("G"), rg.pin("1"))
    s.wire(rg.pin("2"), j1.pin("G"))
    s.dot(m1.pin("G"), m2.pin("G"))
    s.wire(m1.pin("D"), (40.64, 45.72), (137.16, 45.72), vd.pin("1"))
    s.wire(m2.pin("D"), (73.66, 45.72)); s.wire(j1.pin("D"), (111.76, 45.72))
    s.dot((73.66, 45.72), (111.76, 45.72))
    s.wire(vg.pin("2"), (15.24, 76.2), (137.16, 76.2), vd.pin("2"))
    for x in (40.64, 73.66, 111.76):
        s.wire((x, 66.04), (x, 76.2))
        s.dot((x, 76.2))
    s.gnd((25.4, 76.2)); s.dot((25.4, 76.2))
    s.label("VDD_10V", (119.38, 45.72))
    note(s, "same square law ID = k(VGS - VP)², shifted along VGS:\n"
            "enhancement: off at 0 V;  depletion: 7.8 mA at 0 V;  JFET: IDSS = 5 mA at 0 V\n"
            "JFET gate is a diode: above ≈ +0.6 V it conducts (3.3 mA at 0.68 V through R1)", (12.7, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.4
def q4():
    s = kisch.Schematic("q3_4", "Q3.4 floating gate at power-up")
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "12V, 100µs ramp", (12.7, 50.8))
    rl = s.part("Device:R", "R1", "12Ω load", (45.72, 45.72), ref_at=(48.26, 44.45), val_at=(48.26, 46.99))
    m1 = q(s, "Device:Q_NMOS", "Q1", "Vth 1.7V", (43.18, 58.42))
    rpd = s.part("Device:R", "R2", "100k", (33.02, 66.04), ref_at=(26.67, 64.77), val_at=(26.67, 67.31), justify="right")
    s.wire(v1.pin("1"), (12.7, 35.56), (45.72, 35.56), rl.pin("1"))
    s.wire(rl.pin("2"), m1.pin("D"))
    s.wire(m1.pin("G"), (33.02, 58.42), rpd.pin("1"))
    s.wire((33.02, 58.42), (22.86, 58.42))
    s.label("GPIO_HI_Z", (22.86, 58.42), justify="right bottom")
    s.wire(v1.pin("2"), (12.7, 73.66), (45.72, 73.66), m1.pin("S"))
    s.wire(rpd.pin("2"), (33.02, 73.66))
    s.dot((33.02, 58.42), (33.02, 73.66))
    s.gnd((12.7, 73.66)); s.dot((12.7, 73.66))
    s.label("+12V_SW", (20.32, 35.56))
    note(s, "Ciss = 350 pF, Crss = Cgd = 80 pF: the drain step couples Cgd/Ciss × 12 V into the gate\n"
            "R2 missing (MCU pin Hi-Z in reset): gate parks at 1.96 V, load half on, Q1 burns 2.4 W\n"
            "R2 = 100k: gate peak 0.90 V;  10k: 0.10 V  → load stays off", (10.16, 86.36))
    return s


# ---------------------------------------------------------------------------- Q3.5
def q5():
    s = kisch.Schematic("q3_5", "Q3.5 common-source inductance")
    v1 = s.part("Simulation_SPICE:VDC", "V1", "24V", (17.78, 53.34))
    rl = s.part("Device:R", "R1", "2.4Ω load", (50.8, 43.18), ref_at=(53.34, 41.91), val_at=(53.34, 44.45))
    m1 = q(s, "Device:Q_NMOS", "Q1", "10mΩ Ciss 2nF", (48.26, 53.34))
    ls = s.part("Device:L", "L1", "5nH source lead", (50.8, 64.77), ref_at=(53.34, 63.5), val_at=(53.34, 66.04))
    v2 = s.part("Simulation_SPICE:VPULSE", "V2", "DRV 0/12V", (27.94, 63.5), ref_at=(31.75, 62.23), val_at=(31.75, 64.77))
    rg = hr(s, "R2", "4.7Ω", (35.56, 53.34))
    s.wire(v1.pin("1"), (17.78, 38.1), (50.8, 38.1), rl.pin("1"))
    s.wire(rl.pin("2"), m1.pin("D")); s.wire(m1.pin("S"), ls.pin("1"))
    s.wire(v2.pin("1"), (27.94, 53.34), rg.pin("1")); s.wire(rg.pin("2"), m1.pin("G"))
    s.wire(v1.pin("2"), (17.78, 73.66), (50.8, 73.66), ls.pin("2"))
    s.wire(v2.pin("2"), (27.94, 73.66))
    s.dot((27.94, 73.66))
    s.gnd((17.78, 73.66)); s.dot((17.78, 73.66))
    s.label("SRC_DIE", (50.8, 59.69), justify="right bottom")
    s.label("PGND", (38.1, 73.66))
    note(s, "driver returns to PGND: L1 is in the gate loop, L·di/dt subtracts from VGS\n"
            "Kelvin source (TO-247-4 / D2PAK-7): return V2 to SRC_DIE instead\n"
            "shared: Eon 0.56 µJ, Eoff 1.02 µJ;  Kelvin: Eon 0.41 µJ, Eoff 0.54 µJ", (12.7, 86.36))
    return s


BUILD.update({1: q1, 2: q2, 3: q3, 4: q4, 5: q5})


# ---------------------------------------------------------------------------- Q3.6
def q6():
    s = kisch.Schematic("q3_6", "Q3.6 JFET bias spread")
    v1 = s.part("Simulation_SPICE:VDC", "V1", "10V", (17.78, 55.88))
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 2-10mA", (40.64, 55.88))
    rs = s.part("Device:R", "R1", "470Ω", (43.18, 66.04))
    s.wire(j1.pin("D"), (43.18, 40.64), (17.78, 40.64), v1.pin("1"))
    s.wire(j1.pin("S"), rs.pin("1"))
    s.wire(rs.pin("2"), (43.18, 76.2), (17.78, 76.2), v1.pin("2"))
    s.wire(j1.pin("G"), (30.48, 55.88), (30.48, 76.2))
    s.dot((30.48, 76.2))
    s.gnd((17.78, 76.2)); s.dot((17.78, 76.2))
    note(s, "self-bias: ID·R1 = -VGS → 0.70 / 1.74 / 3.48 mA for the three parts (5:1)\n"
            "fixed bias VGS = -0.6 V instead (gate to -0.6 V, source to GND):\n"
            "0.13 / 2.45 / 7.22 mA (58:1)", (12.7, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.7
def q7():
    s = kisch.Schematic("q3_7", "Q3.7 Vth spread from a 3.3 V GPIO")
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "GPIO 0/3.3V", (20.32, 63.5))
    rg = hr(s, "R2", "100Ω", (30.48, 58.42))
    m1 = q(s, "Device:Q_NMOS", "Q1", "Vth 1.0-2.5V", (43.18, 58.42))
    rl = s.part("Device:R", "R1", "12Ω load", (45.72, 45.72), ref_at=(48.26, 44.45), val_at=(48.26, 46.99))
    v2 = s.part("Simulation_SPICE:VDC", "V2", "12V", (71.12, 55.88))
    s.wire(v1.pin("1"), (20.32, 58.42), rg.pin("1")); s.wire(rg.pin("2"), m1.pin("G"))
    s.wire(rl.pin("2"), m1.pin("D"))
    s.wire(rl.pin("1"), (45.72, 35.56), (71.12, 35.56), v2.pin("1"))
    s.wire(v1.pin("2"), (20.32, 73.66), (71.12, 73.66), v2.pin("2"))
    s.wire(m1.pin("S"), (45.72, 73.66)); s.dot((45.72, 73.66))
    s.gnd((20.32, 73.66)); s.dot((20.32, 73.66))
    note(s, "at VGS = 3.3 V:  Vth 1.0 V → 0.98 A, 0.23 W;  1.8 V → 0.97 A, 0.37 W\n"
            "Vth 2.5 V (datasheet max) → only 0.64 A, VDS 4.3 V, 2.77 W: overheats\n"
            "fix: logic-level part with RDS(on) specified at VGS = 2.5 V, or a gate driver", (12.7, 86.36))
    return s


# ---------------------------------------------------------------------------- Q3.8
def q8():
    s = kisch.Schematic("q3_8", "Q3.8 measuring Vth")
    i1 = s.part("Simulation_SPICE:IDC", "I1", "0-10mA sweep", (25.4, 55.88), ref_at=(22.86, 54.61), val_at=(22.86, 57.15),
                justify="right")
    m1 = q(s, "Device:Q_NMOS", "Q1", "DUT", (43.18, 55.88))
    s.wire(i1.pin("1"), (25.4, 43.18), (45.72, 43.18), m1.pin("D"))
    s.wire(m1.pin("G"), (38.1, 43.18)); s.dot((38.1, 43.18))
    s.wire(i1.pin("2"), (25.4, 68.58), (45.72, 68.58), m1.pin("S"))
    s.gnd((25.4, 68.58)); s.dot((25.4, 68.58))
    s.label("VGS_MEAS", (27.94, 43.18))
    note(s, "gate tied to drain: VDS = VGS, so the FET is always in saturation, ID = k(VGS - Vth)²\n"
            "VGS at 250 µA = 2.171 V (datasheet definition); √ID versus VGS is a straight line\n"
            "whose intercept is Vth = 2.100 V and whose slope² is k = 50 mA/V²", (12.7, 81.28))
    return s


# ---------------------------------------------------------------------------- Q3.9
def q9():
    s = kisch.Schematic("q3_9", "Q3.9 differential pair, thermal gradient")
    vi = s.part("Simulation_SPICE:VDC", "V1", "±50mV sweep", (22.86, 66.04), ref_at=(20.32, 64.77), val_at=(20.32, 67.31),
                justify="right")
    qa = q(s, "Device:Q_NMOS", "Q1", "", (38.1, 60.96), dx=5.08)
    qb = q(s, "Device:Q_NMOS", "Q2", "", (66.04, 60.96), dx=5.08)
    ra = s.part("Device:R", "R1", "5k", (40.64, 48.26))
    rb = s.part("Device:R", "R2", "5k", (68.58, 48.26))
    it = s.part("Simulation_SPICE:IDC", "I1", "2mA tail", (54.61, 78.74), ref_at=(58.42, 77.47), val_at=(58.42, 80.01))
    p10 = s.part("power:+10V", "#PWR01", "+10V", (54.61, 40.64), hide_ref=True, justify="", ref_at=(54.61, 45), val_at=(54.61, 36.83))
    m5 = s.part("power:-5V", "#PWR02", "-5V", (54.61, 88.9), hide_ref=True, justify="", ref_at=(54.61, 95), val_at=(54.61, 92.71))
    s.wire(ra.pin("1"), (40.64, 40.64), (68.58, 40.64), rb.pin("1")); s.dot((54.61, 40.64))
    s.wire(ra.pin("2"), qa.pin("D")); s.wire(rb.pin("2"), qb.pin("D"))
    s.wire(qa.pin("S"), (40.64, 71.12), (68.58, 71.12), qb.pin("S"))
    s.wire((54.61, 71.12), it.pin("1")); s.dot((54.61, 71.12))
    s.wire(it.pin("2"), m5.pin("1"))
    s.wire(vi.pin("1"), qa.pin("G"))
    s.gnd(vi.pin("2"))
    s.wire(qb.pin("G"), (58.42, 60.96), (58.42, 63.5)); s.gnd((58.42, 63.5))
    s.label("OUT_A", (40.64, 53.34), justify="right bottom"); s.label("OUT_B", (68.58, 53.34), justify="right bottom")
    note(s, "Vout = OUT_B - OUT_A, differential gain ≈ 32\n"
            "Q1/Q2 side by side across a 2 K gradient: ΔVth ≈ 8 mV → 8 mV input offset, 0.25 V at the output\n"
            "common-centroid layout (ABBA) cancels the linear gradient: 0.5 mV residual", (12.7, 101.6))
    return s


# ---------------------------------------------------------------------------- Q3.10
def q10():
    s = kisch.Schematic("q3_10", "Q3.10 common-source gain")
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "bias + 10mV 1kHz", (20.32, 63.5))
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 5mA Vp -2V", (43.18, 58.42))
    rd = s.part("Device:R", "R1", "10k", (45.72, 45.72), ref_at=(48.26, 44.45), val_at=(48.26, 46.99))
    v2 = s.part("Simulation_SPICE:VDC", "V2", "20V", (78.74, 55.88))
    s.wire(v1.pin("1"), (20.32, 58.42), j1.pin("G"))
    s.wire(rd.pin("2"), j1.pin("D"))
    s.wire(rd.pin("1"), (45.72, 35.56), (78.74, 35.56), v2.pin("1"))
    s.wire(v1.pin("2"), (20.32, 73.66), (78.74, 73.66), v2.pin("2"))
    s.wire(j1.pin("S"), (45.72, 73.66)); s.dot((45.72, 73.66))
    s.gnd((20.32, 73.66)); s.dot((20.32, 73.66))
    s.wire((45.72, 51.31), (55.88, 51.31)); s.dot((45.72, 51.31))
    s.label("VOUT", (55.88, 51.31))
    note(s, "ID = 1 mA in both cases: JFET VGS = -1.106 V\n"
            "(2N7000-class MOSFET in place of J1: VGS = 1.796 V)\n"
            "gain = gm·RD: JFET 2.24 mS → 22.4;  MOSFET 10.2 mS → 102\n"
            "(an npn BJT at 1 mA: gm = 40 mS → 400)", (12.7, 86.36))
    return s


BUILD.update({6: q6, 7: q7, 8: q8, 9: q9, 10: q10})


# ---------------------------------------------------------------------------- Q3.11
def q11():
    s = kisch.Schematic("q3_11", "Q3.11 JFET current sink")
    v1 = s.part("Simulation_SPICE:VDC", "V1", "0-20V sweep", (17.78, 55.88), ref_at=(15.24, 54.61), val_at=(15.24, 57.15), justify="right")
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 5mA Vp -2V", (40.64, 55.88))
    rs = s.part("Device:R", "R1", "1k (or 0Ω)", (43.18, 66.04))
    s.wire(j1.pin("D"), (43.18, 40.64), (17.78, 40.64), v1.pin("1"))
    s.wire(j1.pin("S"), rs.pin("1"))
    s.wire(rs.pin("2"), (43.18, 76.2), (17.78, 76.2), v1.pin("2"))
    s.wire(j1.pin("G"), (30.48, 55.88), (30.48, 76.2)); s.dot((30.48, 76.2))
    s.gnd((17.78, 76.2)); s.dot((17.78, 76.2))
    note(s, "R1 = 0 (gate to source): I = IDSS = 5.25 mA at 10 V, rout = 1/(λI) = 40 kΩ\n"
            "R1 = 1 k: VGS = -I·R1 settles at -1.09 V, I = 1.09 mA,\n"
            "rout = 651 kΩ (≈ ro·(1 + gm·R1)); regulates from 0.87 V instead of 2 V", (12.7, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.12
def q12():
    s = kisch.Schematic("q3_12", "Q3.12 JFET current regulator for an LED")
    p24 = s.part("power:+24V", "#PWR01", "+9..24V", (45.72, 35.56), hide_ref=True, justify="", ref_at=(45.72, 40), val_at=(45.72, 31.75))
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 5mA", (43.18, 50.8))
    r1 = s.part("Device:R", "R1", "560Ω", (45.72, 60.96))
    d1 = s.part("Device:LED", "D1", "LED", (45.72, 74.93), rot=90, ref_at=(52.07, 73.66), val_at=(52.07, 76.2))
    s.wire(p24.pin("1"), j1.pin("D")); s.wire(j1.pin("S"), r1.pin("1"))
    s.wire(r1.pin("2"), (45.72, 68.58), d1.pin("A"))
    s.wire(j1.pin("G"), (38.1, 68.58), (45.72, 68.58)); s.dot((45.72, 68.58))
    s.gnd(d1.pin("K"))
    note(s, "J1 + R1 = two-terminal current regulator ('CRD'): 1.61 mA at 9 V, 1.69 mA at 24 V\n"
            "a plain 4.7 kΩ resistor: 1.50 mA at 9 V but 4.68 mA at 24 V\n"
            "J1 dissipates 37 mW at 24 V", (20.32, 91.44))
    return s


# ---------------------------------------------------------------------------- Q3.13
def q13():
    s = kisch.Schematic("q3_13", "Q3.13 JFET zero-tempco bias")
    vg = s.part("Simulation_SPICE:VDC", "V1", "VGS sweep", (17.78, 66.04), ref_at=(15.24, 64.77), val_at=(15.24, 67.31), justify="right")
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "DUT at 25/75°C", (38.1, 60.96))
    vd = s.part("Simulation_SPICE:VDC", "V2", "10V", (66.04, 60.96))
    s.wire(vg.pin("1"), (17.78, 60.96), j1.pin("G"))
    s.wire(j1.pin("D"), (40.64, 45.72), (66.04, 45.72), vd.pin("1"))
    s.wire(vg.pin("2"), (17.78, 76.2), (66.04, 76.2), vd.pin("2"))
    s.wire(j1.pin("S"), (40.64, 76.2)); s.dot((40.64, 76.2))
    s.gnd((17.78, 76.2)); s.dot((17.78, 76.2))
    note(s, "|VP| grows ≈ 2.2 mV/K (more current), mobility falls (less current)\n"
            "they cancel at VGS - VP ≈ 0.89 V: ID ≈ 1.0 mA has zero tempco\n"
            "at IDSS: -0.23 %/K;  near pinch-off: +1.8 %/K", (12.7, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.14
def q14():
    s = kisch.Schematic("q3_14", "Q3.14 follower with JFET pull-down")
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "0/5V", (20.32, 55.88))
    q1 = q(s, "Device:Q_NPN", "Q1", "2N3904", (38.1, 50.8))
    p10 = s.part("power:+10V", "#PWR01", "+10V", (40.64, 40.64), hide_ref=True, justify="", ref_at=(40.64, 45), val_at=(40.64, 36.83))
    c1 = s.part("Device:C", "C1", "100pF trace+load", (58.42, 66.04))
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "2mA sink", (38.1, 66.04))
    r1 = s.part("Device:R", "R1", "330Ω", (40.64, 76.2))
    m10 = s.part("power:-10V", "#PWR02", "-10V", (40.64, 86.36), hide_ref=True, justify="", ref_at=(40.64, 92), val_at=(40.64, 90.17))
    s.wire(v1.pin("1"), (20.32, 50.8), q1.pin("B")); s.gnd(v1.pin("2"))
    s.wire(p10.pin("1"), q1.pin("C"))
    s.wire(q1.pin("E"), j1.pin("D"))
    s.wire((40.64, 58.42), (58.42, 58.42), c1.pin("1")); s.dot((40.64, 58.42)); s.gnd(c1.pin("2"))
    s.wire(j1.pin("S"), r1.pin("1"))
    s.wire(r1.pin("2"), m10.pin("1"))
    s.wire(j1.pin("G"), (30.48, 66.04), (30.48, 83.82), (40.64, 83.82)); s.dot((40.64, 83.82))
    s.label("OUT", (48.26, 58.42))
    note(s, "rising edge: Q1 sources the current, 8 ns\n"
            "falling edge: only the pull-down discharges C1: JFET sink 2 mA → 20 V/µs, 191 ns\n"
            "a 7.5 kΩ resistor to -10 V (same 2 mA at the top) weakens as OUT falls: 263 ns", (12.7, 99.06))
    return s


# ---------------------------------------------------------------------------- Q3.15
def q15():
    s = kisch.Schematic("q3_15", "Q3.15 cascode JFET current sink")
    v1 = s.part("Simulation_SPICE:VDC", "V1", "0-30V sweep", (20.32, 58.42), ref_at=(17.78, 57.15), val_at=(17.78, 59.69), justify="right")
    j2 = q(s, "Device:Q_NJFET_DSG", "J2", "Vp -4V (cascode)", (43.18, 45.72))
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 5mA Vp -2V", (43.18, 58.42))
    r1 = s.part("Device:R", "R1", "1k", (45.72, 68.58))
    s.wire(v1.pin("1"), (20.32, 33.02), (45.72, 33.02), j2.pin("D"))
    s.wire(j2.pin("S"), j1.pin("D")); s.wire(j1.pin("S"), r1.pin("1"))
    s.wire(r1.pin("2"), (45.72, 78.74), (20.32, 78.74), v1.pin("2"))
    s.wire(j1.pin("G"), (33.02, 58.42), (33.02, 78.74)); s.wire(j2.pin("G"), (33.02, 45.72), (33.02, 58.42))
    s.dot((33.02, 58.42), (33.02, 78.74))
    s.gnd((20.32, 78.74)); s.dot((20.32, 78.74))
    note(s, "J2 holds J1's drain at |VGS2| ≈ 2.7 V whatever the load voltage\n"
            "single J1 + R1: rout = 0.67 MΩ (+2.8 % from 5 to 25 V)\n"
            "cascode: rout = 209 MΩ (+0.01 %); needs |VP(J2)| > |VP(J1)|", (12.7, 91.44))
    return s


BUILD.update({11: q11, 12: q12, 13: q13, 14: q14, 15: q15})


def cs_stage(s, rsig=None):
    """JFET common-source stage with bypassed source resistor; returns nothing (shared by Q3.16/Q3.17)."""
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 5mA Vp -2V", (43.18, 58.42))
    rd = s.part("Device:R", "R1", "8.2k", (45.72, 45.72), ref_at=(48.26, 44.45), val_at=(48.26, 46.99))
    rs = s.part("Device:R", "R2", "1k", (45.72, 68.58), ref_at=(40.64, 67.31), val_at=(40.64, 69.85), justify="right")
    cs = s.part("Device:C_Polarized", "C1", "100µF", (55.88, 68.58))
    v2 = s.part("Simulation_SPICE:VDC", "V2", "20V", (83.82, 55.88))
    s.wire(rd.pin("2"), j1.pin("D")); s.wire(j1.pin("S"), rs.pin("1"))
    s.wire(j1.pin("S"), (55.88, 63.5), cs.pin("1")); s.dot(j1.pin("S"))
    s.wire(rd.pin("1"), (45.72, 35.56), (83.82, 35.56), v2.pin("1"))
    s.wire(rs.pin("2"), (45.72, 76.2)); s.wire(cs.pin("2"), (55.88, 76.2))
    s.wire(v2.pin("2"), (83.82, 76.2), (12.7, 76.2))
    s.dot((45.72, 76.2), (55.88, 76.2))
    s.wire((45.72, 51.31), (66.04, 51.31)); s.dot((45.72, 51.31))
    if rsig:
        v1 = s.part("Simulation_SPICE:VSIN", "V1", "10mV ac", (12.7, 63.5))
        rg = hr(s, "R3", rsig, (27.94, 58.42))
        s.wire(v1.pin("1"), (12.7, 58.42), rg.pin("1")); s.wire(rg.pin("2"), j1.pin("G"))
    else:
        v1 = s.part("Simulation_SPICE:VSIN", "V1", "20mV 1kHz", (12.7, 63.5))
        s.wire(v1.pin("1"), (12.7, 58.42), j1.pin("G"))
    s.wire(v1.pin("2"), (12.7, 76.2))
    s.gnd((12.7, 76.2)); s.dot((12.7, 76.2))


# ---------------------------------------------------------------------------- Q3.16
def q16():
    s = kisch.Schematic("q3_16", "Q3.16 JFET common-source amplifier")
    cs_stage(s)
    s.label("VOUT", (66.04, 51.31))
    note(s, "ID ≈ 1.1 mA (self-bias), VD = 11.1 V, gm = 2.3 mS\n"
            "C1 fitted: gain = gm·RD = 18.8;  C1 removed: gain = RD/(RS + 1/gm) = 5.7", (10.16, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.17
def q17():
    s = kisch.Schematic("q3_17", "Q3.17 Miller effect")
    cs_stage(s, rsig="1k / 1M")
    cl = s.part("Device:C", "C2", "2pF", (73.66, 55.88), ref_at=(76.2, 54.61), val_at=(76.2, 57.15))
    s.wire((66.04, 51.31), (73.66, 51.31), cl.pin("1")); s.wire(cl.pin("2"), (73.66, 76.2)); s.dot((73.66, 76.2))
    s.label("VOUT", (60.96, 51.31))
    note(s, "J1: Ciss 4.5 pF, Crss = Cgd 1.5 pF; stage gain A ≈ 19\n"
            "Cin = Cgs + (1 + A)·Cgd ≈ 33 pF: with R3 = 1 MΩ the input RC sets f3dB\n"
            "with R3 = 1 kΩ the drain node (8.2 kΩ, few pF) sets it", (10.16, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.18
def q18():
    s = kisch.Schematic("q3_18", "Q3.18 JFET follower with matched current source")
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "1V pk 1kHz", (20.32, 53.34))
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 5mA", (43.18, 48.26))
    r1 = s.part("Device:R", "R1", "1k", (45.72, 58.42))
    j2 = q(s, "Device:Q_NJFET_DSG", "J2", "matched to J1", (43.18, 71.12))
    r2 = s.part("Device:R", "R2", "1k", (45.72, 81.28))
    pp = s.part("power:+12V", "#PWR01", "+12V", (45.72, 38.1), hide_ref=True, justify="", ref_at=(45.72, 42), val_at=(45.72, 34.29))
    pn = s.part("power:-12V", "#PWR02", "-12V", (45.72, 93.98), hide_ref=True, justify="", ref_at=(45.72, 100), val_at=(45.72, 97.79))
    s.wire(pp.pin("1"), j1.pin("D")); s.wire(v1.pin("1"), (20.32, 48.26), j1.pin("G")); s.gnd(v1.pin("2"))
    s.wire(j1.pin("S"), r1.pin("1")); s.wire(r1.pin("2"), j2.pin("D")); s.wire(j2.pin("S"), r2.pin("1"))
    s.wire(r2.pin("2"), pn.pin("1"))
    s.wire(j2.pin("G"), (33.02, 71.12), (33.02, 88.9), (45.72, 88.9)); s.dot((45.72, 88.9))
    s.wire((45.72, 64.77), (58.42, 64.77)); s.dot((45.72, 64.77)); s.label("OUT", (58.42, 64.77))
    note(s, "same current in J1 and J2, equal R1 = R2: VGS1 = VGS2, so OUT = IN exactly\n"
            "simulated: gain 0.996, offset 0 mV\n"
            "plain 10 kΩ to -12 V instead of J2/R2/R1: gain 0.961, offset +1.01 V", (12.7, 109.22))
    return s


# ---------------------------------------------------------------------------- Q3.19
def q19():
    s = kisch.Schematic("q3_19", "Q3.19 MOSFET follower pass element")
    q1 = q(s, "Device:Q_NMOS", "Q1", "k 2A/V² Vth 2V", (43.18, 50.8))
    pp = s.part("power:+12V", "#PWR01", "+12V", (45.72, 40.64), hide_ref=True, justify="", ref_at=(45.72, 45), val_at=(45.72, 36.83))
    v1 = s.part("Simulation_SPICE:VDC", "V1", "7.5V ref", (25.4, 58.42), ref_at=(22.86, 57.15), val_at=(22.86, 59.69), justify="right")
    i1 = s.part("Simulation_SPICE:IDC", "I1", "load 0-2A", (45.72, 68.58), ref_at=(40.64, 67.31), val_at=(40.64, 69.85), justify="right")
    r1 = s.part("Device:R", "R1", "1k min load", (58.42, 68.58))
    s.wire(pp.pin("1"), q1.pin("D")); s.wire(v1.pin("1"), (25.4, 50.8), q1.pin("G"))
    s.wire(q1.pin("S"), i1.pin("1")); s.wire((45.72, 60.96), (58.42, 60.96), r1.pin("1")); s.dot((45.72, 60.96))
    s.wire(v1.pin("2"), (25.4, 76.2), (58.42, 76.2), r1.pin("2")); s.wire(i1.pin("2"), (45.72, 76.2)); s.dot((45.72, 76.2))
    s.gnd((25.4, 76.2)); s.dot((25.4, 76.2))
    s.label("VOUT", (50.8, 60.96))
    note(s, "VOUT = 7.5 V - VGS(I) = 7.5 - (Vth + √(I/k)): 5.27 V at 0.1 A, 4.79 V at 1 A, 4.50 V at 2 A\n"
            "no feedback: Zout ≈ 1/gm = 0.35 Ω at 1 A;  Q1 dissipates 15 W at 2 A", (12.7, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.20
def q20():
    s = kisch.Schematic("q3_20", "Q3.20 JFET differential pair with current-source tail")
    vc = s.part("Simulation_SPICE:VDC", "V1", "VCM sweep", (22.86, 66.04), ref_at=(20.32, 64.77), val_at=(20.32, 67.31), justify="right")
    qa = q(s, "Device:Q_NJFET_DSG", "J1", "", (38.1, 60.96), dx=5.08)
    qb = q(s, "Device:Q_NJFET_DSG", "J2", "", (66.04, 60.96), dx=5.08)
    ra = s.part("Device:R", "R1", "5k", (40.64, 48.26))
    rb = s.part("Device:R", "R2", "5.05k", (68.58, 48.26))
    jt = q(s, "Device:Q_NJFET_DSG", "J3", "tail 2mA", (52.07, 78.74), dx=5.08)
    rt = s.part("Device:R", "R3", "1.17k", (54.61, 88.9))
    pp = s.part("power:+12V", "#PWR01", "+12V", (54.61, 40.64), hide_ref=True, justify="", ref_at=(54.61, 45), val_at=(54.61, 36.83))
    pn = s.part("power:-12V", "#PWR02", "-12V", (54.61, 99.06), hide_ref=True, justify="", ref_at=(54.61, 105), val_at=(54.61, 102.87))
    s.wire(ra.pin("1"), (40.64, 40.64), (68.58, 40.64), rb.pin("1")); s.dot((54.61, 40.64))
    s.wire(ra.pin("2"), qa.pin("D")); s.wire(rb.pin("2"), qb.pin("D"))
    s.wire(qa.pin("S"), (40.64, 71.12), (68.58, 71.12), qb.pin("S"))
    s.wire((54.61, 71.12), jt.pin("D")); s.dot((54.61, 71.12))
    s.wire(jt.pin("S"), rt.pin("1")); s.wire(rt.pin("2"), pn.pin("1"))
    s.wire(jt.pin("G"), (44.45, 78.74), (44.45, 95.25), (54.61, 95.25)); s.dot((54.61, 95.25))
    s.wire(vc.pin("1"), qa.pin("G")); s.gnd(vc.pin("2"))
    s.label("VCM", (27.94, 60.96))
    s.wire(qb.pin("G"), (58.42, 60.96)); s.label("VCM", (58.42, 60.96), justify="right bottom")
    s.label("OUT_A", (40.64, 53.34), justify="right bottom"); s.label("OUT_B", (68.58, 53.34), justify="right bottom")
    note(s, "differential gain gm·RD ≈ 11.2;  R2 is 1 % high on purpose\n"
            "6.55 kΩ tail resistor: tail current moves 0.88 mA over ±3 V of VCM, CMRR 70 dB\n"
            "J3 + R3 current-source tail: 0.015 mA, CMRR 106 dB", (12.7, 110.49))
    return s


BUILD.update({16: q16, 17: q17, 18: q18, 19: q19, 20: q20})


def vcr_gate(s, j1, ctrl_val):
    """Linearizing gate network for a JFET variable resistor (drain bus at y = 45.72)."""
    r1 = s.part("Device:R", "R1", "100k", (30.48, 52.07), ref_at=(33.02, 50.8), val_at=(33.02, 53.34))
    r2 = hr(s, "R2", "100k", (22.86, 58.42))
    v2 = s.part("Simulation_SPICE:VDC", "V2", ctrl_val, (12.7, 63.5), ref_at=(10.16, 62.23), val_at=(10.16, 64.77), justify="right")
    s.wire(r1.pin("1"), (30.48, 45.72)); s.wire(r1.pin("2"), (30.48, 58.42))
    s.wire(v2.pin("1"), (12.7, 58.42), r2.pin("1")); s.wire(r2.pin("2"), j1.pin("G"))
    s.dot((30.48, 58.42), (30.48, 45.72))
    s.wire(v2.pin("2"), (12.7, 73.66))
    return v2


# ---------------------------------------------------------------------------- Q3.21
def q21():
    s = kisch.Schematic("q3_21", "Q3.21 JFET voltage-controlled resistor")
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 5mA Vp -2V", (43.18, 58.42))
    v1 = s.part("Simulation_SPICE:VDC", "V1", "VDS ±0.5V sweep", (81.28, 60.96))
    vcr_gate(s, j1, "Vctrl = 2·VGS")
    s.wire(v1.pin("1"), (81.28, 45.72), (30.48, 45.72)); s.wire((45.72, 45.72), j1.pin("D")); s.dot((45.72, 45.72))
    s.wire(v1.pin("2"), (81.28, 73.66), (12.7, 73.66)); s.wire(j1.pin("S"), (45.72, 73.66)); s.dot((45.72, 73.66))
    s.gnd((12.7, 73.66)); s.dot((12.7, 73.66))
    note(s, "R1/R2 put VGS = Vctrl/2 + VDS/2: the VDS²/2 term of the linear-region law cancels\n"
            "plain gate (R1 removed, gate at VGS): 12.5-25 % off a straight line at ±0.5 V\n"
            "linearized: ≤ 0.8 % for the same rDS (200 / 267 / 400 Ω)", (10.16, 86.36))
    return s


# ---------------------------------------------------------------------------- Q3.22
def q22():
    s = kisch.Schematic("q3_22", "Q3.22 JFET attenuator")
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 5mA Vp -2V", (43.18, 58.42))
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "1V pk 1kHz", (81.28, 60.96))
    r3 = hr(s, "R3", "1k", (63.5, 45.72))
    vcr_gate(s, j1, "Vctrl -2V")
    s.wire(v1.pin("1"), (81.28, 45.72), r3.pin("2")); s.wire(r3.pin("1"), (30.48, 45.72))
    s.wire((45.72, 45.72), j1.pin("D")); s.dot((45.72, 45.72))
    s.wire(v1.pin("2"), (81.28, 73.66), (12.7, 73.66)); s.wire(j1.pin("S"), (45.72, 73.66)); s.dot((45.72, 73.66))
    s.gnd((12.7, 73.66)); s.dot((12.7, 73.66))
    s.label("OUT", (38.1, 45.72))
    note(s, "R3 and the JFET's rDS form a voltage-controlled divider (AGC, electronic attenuator)\n"
            "plain gate: 2nd-harmonic distortion grows in proportion to the signal\n"
            "plain gate at 1 V in: H2 = 5.3 %;  linearized gate (R1 = R2): < 0.01 %", (10.16, 86.36))
    return s


# ---------------------------------------------------------------------------- Q3.23
def q23():
    s = kisch.Schematic("q3_23", "Q3.23 high-impedance input and guard")
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "follower", (55.88, 58.42))
    r1 = s.part("Device:R", "R1", "1G bias", (40.64, 66.04), ref_at=(35.56, 64.77), val_at=(35.56, 67.31), justify="right")
    r2 = s.part("Device:R", "R2", "100G board leakage", (40.64, 50.8), ref_at=(35.56, 49.53), val_at=(35.56, 52.07), justify="right")
    r3 = s.part("Device:R", "R3", "10k", (58.42, 73.66))
    p1 = s.part("power:+15V", "#PWR01", "+15V", (40.64, 43.18), hide_ref=True, justify="", ref_at=(40.64, 47), val_at=(40.64, 39.37))
    p2 = s.part("power:+15V", "#PWR02", "+15V", (58.42, 45.72), hide_ref=True, justify="", ref_at=(58.42, 50), val_at=(58.42, 41.91))
    pn = s.part("power:-15V", "#PWR03", "-15V", (58.42, 83.82), hide_ref=True, justify="", ref_at=(58.42, 90), val_at=(58.42, 87.63))
    s.wire(p1.pin("1"), r2.pin("1")); s.wire(r2.pin("2"), r1.pin("1"))
    s.wire((40.64, 58.42), j1.pin("G")); s.dot((40.64, 58.42)); s.gnd(r1.pin("2"))
    s.wire(p2.pin("1"), j1.pin("D")); s.wire(j1.pin("S"), r3.pin("1")); s.wire(r3.pin("2"), pn.pin("1"))
    s.wire((58.42, 67.31), (71.12, 67.31)); s.dot((58.42, 67.31))
    s.label("IN", (45.72, 58.42)); s.label("OUT_GUARD", (71.12, 67.31))
    note(s, "offset = (gate + board leakage) × 1 GΩ\n"
            "gate: 10 pA → 10 mV at 25 °C, 640 pA → 640 mV at 85 °C\n"
            "R2 to a +15 V trace adds 150 pA (150 mV); a guard ring around IN,\n"
            "driven from OUT_GUARD (same voltage as IN), removes the R2 error", (12.7, 96.52))
    return s


# ---------------------------------------------------------------------------- Q3.24
def q24():
    s = kisch.Schematic("q3_24", "Q3.24 dynamic gate current")
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "0/10V step", (20.32, 63.5), ref_at=(17.78, 62.23), val_at=(17.78, 64.77), justify="right")
    rg = hr(s, "R2", "10Ω / 1k", (30.48, 58.42))
    m1 = q(s, "Device:Q_NMOS", "Q1", "Ciss 2nF Crss 200pF", (43.18, 58.42))
    rl = s.part("Device:R", "R1", "4.8Ω", (45.72, 45.72), ref_at=(48.26, 44.45), val_at=(48.26, 46.99))
    v2 = s.part("Simulation_SPICE:VDC", "V2", "24V", (78.74, 55.88))
    s.wire(v1.pin("1"), (20.32, 58.42), rg.pin("1")); s.wire(rg.pin("2"), m1.pin("G"))
    s.wire(rl.pin("2"), m1.pin("D"))
    s.wire(rl.pin("1"), (45.72, 35.56), (78.74, 35.56), v2.pin("1"))
    s.wire(v1.pin("2"), (20.32, 73.66), (78.74, 73.66), v2.pin("2"))
    s.wire(m1.pin("S"), (45.72, 73.66)); s.dot((45.72, 73.66))
    s.gnd((20.32, 73.66)); s.dot((20.32, 73.66))
    note(s, "gate current = C·dV/dt: 10 V / 10 Ω → about 1 A peak for tens of ns\n"
            "R2 = 1 kΩ: 10 mA peak, the drain takes microseconds to switch\n"
            "Qg ≈ Ciss·Vth + Crss·ΔVD + ...: the Miller plateau holds VGS while the drain falls", (12.7, 86.36))
    return s


# ---------------------------------------------------------------------------- Q3.25
def q25():
    s = kisch.Schematic("q3_25", "Q3.25 RDS(on) current sensing")
    v1 = s.part("Simulation_SPICE:VDC", "V1", "10V gate", (20.32, 63.5))
    m1 = q(s, "Device:Q_NMOS", "Q1", "10mΩ @25°C", (43.18, 58.42))
    i1 = s.part("Simulation_SPICE:IDC", "I1", "load 0-10A", (45.72, 43.18), ref_at=(48.26, 41.91), val_at=(48.26, 44.45))
    pp = s.part("power:+12V", "#PWR01", "+12V", (45.72, 33.02), hide_ref=True, justify="", ref_at=(45.72, 37), val_at=(45.72, 29.21))
    s.wire(v1.pin("1"), (20.32, 58.42), m1.pin("G"))
    s.wire(pp.pin("1"), i1.pin("1")); s.wire(i1.pin("2"), m1.pin("D"))
    s.wire(v1.pin("2"), (20.32, 73.66), (45.72, 73.66), m1.pin("S"))
    s.gnd((20.32, 73.66)); s.dot((20.32, 73.66))
    s.wire((45.72, 50.8), (58.42, 50.8)); s.dot((45.72, 50.8)); s.label("SENSE_P", (58.42, 50.8))
    s.wire((45.72, 66.04), (58.42, 66.04)); s.dot((45.72, 66.04)); s.label("SENSE_N", (58.42, 66.04))
    note(s, "VDS = I·RDS(on): 50 mV at 5 A when cold, 72.5 mV at Tj = 125 °C (RDS × 1.45)\n"
            "uncompensated, the reading is 45 % high when hot; a 50 ppm/K shunt drifts 0.5 %\n"
            "Kelvin-sense at the die (SENSE_N at the source pin, not at PGND)", (12.7, 86.36))
    return s


BUILD.update({21: q21, 22: q22, 23: q23, 24: q24, 25: q25})


# ---------------------------------------------------------------------------- Q3.26
def q26():
    s = kisch.Schematic("q3_26", "Q3.26 gm versus drain current")
    vg = s.part("Simulation_SPICE:VDC", "V1", "VGS sweep -2..0V", (17.78, 66.04), ref_at=(15.24, 64.77), val_at=(15.24, 67.31), justify="right")
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 5mA Vp -2V", (38.1, 60.96))
    vd = s.part("Simulation_SPICE:VDC", "V2", "10V", (71.12, 60.96))
    s.wire(vg.pin("1"), (17.78, 60.96), j1.pin("G"))
    s.wire(j1.pin("D"), (40.64, 45.72), (71.12, 45.72), vd.pin("1"))
    s.wire(vg.pin("2"), (17.78, 76.2), (71.12, 76.2), vd.pin("2"))
    s.wire(j1.pin("S"), (40.64, 76.2)); s.dot((40.64, 76.2))
    s.gnd((17.78, 76.2)); s.dot((17.78, 76.2))
    note(s, "gm = dID/dVGS = 2√(IDSS·ID)/|VP|  (grows as √ID)\n"
            "0.1 mA: 0.71 mS (BJT 4 mS);  1 mA: 2.24 mS (BJT 40 mS)\n"
            "a JFET needs ≈ 20-300× the current of a BJT for the same gm", (12.7, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.27
def q27():
    s = kisch.Schematic("q3_27", "Q3.27 JFET output conductance")
    vg = s.part("Simulation_SPICE:VDC", "V2", "VGS 0/-0.5/-1V", (20.32, 66.04), ref_at=(17.78, 64.77), val_at=(17.78, 67.31), justify="right")
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "λ 0.02/V", (33.02, 60.96))
    vd = s.part("Simulation_SPICE:VDC", "V1", "VDS 0-20V sweep", (66.04, 60.96))
    s.wire(vg.pin("1"), (20.32, 60.96), j1.pin("G"))
    s.wire(j1.pin("D"), (35.56, 45.72), (66.04, 45.72), vd.pin("1"))
    s.wire(vg.pin("2"), (20.32, 76.2), (66.04, 76.2), vd.pin("2"))
    s.wire(j1.pin("S"), (35.56, 76.2)); s.dot((35.56, 76.2))
    s.gnd((20.32, 76.2)); s.dot((20.32, 76.2))
    note(s, "slope of ID above the knee = gos = λ·ID;  ro = 1/gos\n"
            "intrinsic gain μ = gm·ro = gm/gos: the most one JFET can give,\n"
            "even with an ideal current-source load (≈ 50-100 here)", (12.7, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.28
def q28():
    s = kisch.Schematic("q3_28", "Q3.28 cascode JFET amplifier")
    j2 = q(s, "Device:Q_NJFET_DSG", "J2", "cascode Vp -4V", (43.18, 50.8))
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 5mA Vp -2V", (43.18, 63.5))
    rd = s.part("Device:R", "R1", "8.2k", (45.72, 38.1), ref_at=(48.26, 36.83), val_at=(48.26, 39.37))
    rs = s.part("Device:R", "R2", "1k", (45.72, 73.66), ref_at=(40.64, 72.39), val_at=(40.64, 74.93), justify="right")
    cs = s.part("Device:C_Polarized", "C1", "100µF", (55.88, 73.66))
    rg = hr(s, "R3", "100k", (25.4, 63.5))
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "10mV ac", (15.24, 68.58), ref_at=(12.7, 67.31), val_at=(12.7, 69.85), justify="right")
    v2 = s.part("Simulation_SPICE:VDC", "V2", "20V", (76.2, 55.88))
    vb = s.part("Simulation_SPICE:VDC", "V3", "4V bias", (88.9, 66.04))
    s.wire(rd.pin("2"), j2.pin("D")); s.wire(j2.pin("S"), j1.pin("D")); s.wire(j1.pin("S"), rs.pin("1"))
    s.wire(j1.pin("S"), (55.88, 68.58), cs.pin("1")); s.dot(j1.pin("S"))
    s.wire(v1.pin("1"), (15.24, 63.5), rg.pin("1")); s.wire(rg.pin("2"), j1.pin("G"))
    s.wire(v2.pin("1"), (76.2, 30.48), (45.72, 30.48), rd.pin("1"))
    s.wire(v1.pin("2"), (15.24, 81.28), (88.9, 81.28), vb.pin("2"))
    s.wire(rs.pin("2"), (45.72, 81.28)); s.wire(cs.pin("2"), (55.88, 81.28)); s.wire(v2.pin("2"), (76.2, 81.28))
    s.dot((45.72, 81.28), (55.88, 81.28), (76.2, 81.28))
    s.gnd((15.24, 81.28)); s.dot((15.24, 81.28))
    s.wire(j2.pin("G"), (33.02, 50.8)); s.label("VB", (33.02, 50.8), justify="right bottom")
    s.wire(vb.pin("1"), (88.9, 55.88)); s.label("VB", (88.9, 55.88), justify="right bottom")
    s.wire((45.72, 43.18), (60.96, 43.18)); s.dot((45.72, 43.18)); s.label("VOUT", (60.96, 43.18))
    note(s, "J2 holds J1's drain at VB + |VGS2| ≈ 6.7 V, so J1's Cgd sees almost no swing\n"
            "the input no longer sees (1 + A)·Cgd (Cin 36 pF → 7 pF): from 100 kΩ\n"
            "the bandwidth rises from 45 kHz (plain) to 218 kHz, same gain of 19", (12.7, 93.98))
    return s


# ---------------------------------------------------------------------------- Q3.29
def q29():
    s = kisch.Schematic("q3_29", "Q3.29 battery-powered JFET preamp")
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "IDSS 5mA Vp -2V", (43.18, 58.42))
    rd = s.part("Device:R", "R1", "5V / I", (45.72, 45.72), ref_at=(48.26, 44.45), val_at=(48.26, 46.99))
    rs = s.part("Device:R", "R2", "-VGS / I", (45.72, 68.58), ref_at=(40.64, 67.31), val_at=(40.64, 69.85), justify="right")
    cs = s.part("Device:C_Polarized", "C1", "1000µF", (55.88, 68.58))
    bt = s.part("Device:Battery", "BT1", "9V", (78.74, 55.88))
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "10mV 1kHz", (17.78, 63.5), ref_at=(15.24, 62.23), val_at=(15.24, 64.77), justify="right")
    s.wire(rd.pin("2"), j1.pin("D")); s.wire(j1.pin("S"), rs.pin("1"))
    s.wire(j1.pin("S"), (55.88, 63.5), cs.pin("1")); s.dot(j1.pin("S"))
    s.wire(rd.pin("1"), (45.72, 35.56), (78.74, 35.56), bt.pin("+"))
    s.wire(v1.pin("1"), (17.78, 58.42), j1.pin("G"))
    s.wire(v1.pin("2"), (17.78, 76.2), (78.74, 76.2), bt.pin("-"))
    s.wire(rs.pin("2"), (45.72, 76.2)); s.wire(cs.pin("2"), (55.88, 76.2)); s.dot((45.72, 76.2), (55.88, 76.2))
    s.gnd((17.78, 76.2)); s.dot((17.78, 76.2))
    s.wire((45.72, 51.31), (63.5, 51.31)); s.dot((45.72, 51.31)); s.label("VOUT", (63.5, 51.31))
    note(s, "I = 0.25 / 0.5 / 1 / 2 mA:  R1 = 20k / 10k / 5k / 2.5k (5 V drop),\n"
            "R2 = 6.21k / 2.74k / 1.11k / 368Ω;  gain ∝ 1/√I, bandwidth ∝ I", (12.7, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.30
def q30():
    s = kisch.Schematic("q3_30", "Q3.30 measuring IDSS and VP")
    vd = s.part("Simulation_SPICE:VDC", "V1", "15V", (17.78, 58.42))
    am = s.part("Device:Ammeter_DC", "M1", "ID", (45.72, 45.72), ref_at=(49.53, 44.45), val_at=(49.53, 46.99))
    j1 = q(s, "Device:Q_NJFET_DSG", "J1", "DUT", (43.18, 55.88))
    rs = s.part("Device:R", "R1", "0-10M box", (45.72, 66.04))
    vm = s.part("Device:Voltmeter_DC", "M2", "VS = -VGS", (68.58, 66.04), ref_at=(72.39, 64.77), val_at=(72.39, 67.31))
    s.wire(vd.pin("1"), (17.78, 35.56), (45.72, 35.56), am.pin("+"))
    s.wire(am.pin("-"), j1.pin("D")); s.wire(j1.pin("S"), rs.pin("1"))
    s.wire(j1.pin("S"), (68.58, 60.96), vm.pin("+")); s.dot(j1.pin("S"))
    s.wire(vd.pin("2"), (17.78, 76.2), (68.58, 76.2), vm.pin("-"))
    s.wire(rs.pin("2"), (45.72, 76.2)); s.dot((45.72, 76.2))
    s.wire(j1.pin("G"), (33.02, 55.88), (33.02, 76.2)); s.dot((33.02, 76.2))
    s.gnd((17.78, 76.2)); s.dot((17.78, 76.2))
    note(s, "R1 = 0: M1 reads IDSS directly\n"
            "R1 = 10 MΩ: ID ≈ 0.2 µA, so VS = -VGS ≈ |VP|\n"
            "(M2 must have ≥ 1 GΩ input resistance)\n"
            "in between, each R1 gives one point (VGS, ID) of the transfer curve", (12.7, 88.9))
    return s


BUILD.update({26: q26, 27: q27, 28: q28, 29: q29, 30: q30})


# ---------------------------------------------------------------------------- Q3.31
def q31():
    s = kisch.Schematic("q3_31", "Q3.31 CMOS analog switch RON")
    n1 = s.part("Device:Q_NMOS", "Q1", "n-ch", (50.8, 45.72), rot=90, ref_at=(50.8, 38.1), val_at=(50.8, 40.64))
    p1 = s.part("Device:Q_PMOS", "Q2", "p-ch", (50.8, 63.5), rot=270, ref_at=(50.8, 69.85), val_at=(50.8, 72.39))
    v1 = s.part("Simulation_SPICE:VDC", "V1", "VIN 0..VDD", (25.4, 60.96), ref_at=(22.86, 59.69), val_at=(22.86, 62.23), justify="right")
    v2 = s.part("Simulation_SPICE:VDC", "V2", "VIN - 10mV", (76.2, 60.96))
    s.wire(n1.pin("D"), p1.pin("S")); s.wire(n1.pin("S"), p1.pin("D"))
    s.wire(v1.pin("1"), (25.4, 55.88), (45.72, 55.88)); s.wire((55.88, 55.88), (76.2, 55.88), v2.pin("1"))
    s.dot((45.72, 55.88), (55.88, 55.88))
    s.wire(n1.pin("G"), (50.8, 52.07)); s.label("EN", (50.8, 52.07))
    s.wire(p1.pin("G"), (50.8, 57.15)); s.label("NEN", (50.8, 57.15))
    s.wire(v1.pin("2"), (25.4, 78.74), (76.2, 78.74), v2.pin("2"))
    s.gnd((25.4, 78.74)); s.dot((25.4, 78.74))
    note(s, "EN = VDD on the n-gate, NEN = 0 V on the p-gate: each FET is good near one rail\n"
            "VDD = 5 V: RON 60 Ω at the rails, 74 Ω mid-supply (flat within 14 Ω)\n"
            "VDD = 2.5 V: RON rises to 278 Ω mid-supply (both FETs have only 0.45 V overdrive)", (12.7, 91.44))
    return s


# ---------------------------------------------------------------------------- Q3.32
def q32():
    s = kisch.Schematic("q3_32", "Q3.32 OFF isolation")
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "RF in", (17.78, 60.96))
    r1 = hr(s, "R1", "50Ω", (27.94, 50.8))
    sw = s.part("Switch:SW_SPST", "SW1", "OFF", (43.18, 50.8), ref_at=(43.18, 55.88), val_at=(43.18, 58.42))
    c1 = s.part("Device:C", "C1", "CDS(off) 1pF", (43.18, 43.18), rot=90, ref_at=(43.18, 36.83), val_at=(43.18, 39.37))
    rl = s.part("Device:R", "R2", "1k / 50Ω", (58.42, 58.42))
    s.wire(v1.pin("1"), (17.78, 50.8), r1.pin("1")); s.wire(r1.pin("2"), sw.pin("A"))
    s.wire(sw.pin("A"), (38.1, 43.18), c1.pin("1")); s.wire(c1.pin("2"), (48.26, 43.18), sw.pin("B"))
    s.wire(sw.pin("B"), (58.42, 50.8), rl.pin("1"))
    s.dot(sw.pin("A"), sw.pin("B"))
    s.wire(v1.pin("2"), (17.78, 71.12), (58.42, 71.12), rl.pin("2"))
    s.gnd((17.78, 71.12)); s.dot((17.78, 71.12))
    s.label("OUT", (52.07, 50.8))
    note(s, "an open switch is a capacitor: feedthrough rises 20 dB/decade\n"
            "10 MHz: -24 dB into 1 kΩ, -50 dB into 50 Ω\n"
            "T-switch (two OFF switches, middle node shorted to GND by an ON switch): -68 dB", (12.7, 83.82))
    return s


# ---------------------------------------------------------------------------- Q3.33
def q33():
    s = kisch.Schematic("q3_33", "Q3.33 charge injection")
    n1 = s.part("Device:Q_NMOS", "Q1", "Cgd 2pF", (40.64, 50.8), rot=90, ref_at=(40.64, 43.18), val_at=(40.64, 45.72))
    v1 = s.part("Simulation_SPICE:VDC", "V1", "1V", (20.32, 58.42))
    ch = s.part("Device:C", "C1", "CH 100p/1n", (55.88, 58.42))
    v2 = s.part("Simulation_SPICE:VPULSE", "V2", "gate 5V→0", (40.64, 66.04), ref_at=(44.45, 64.77), val_at=(44.45, 67.31))
    s.wire(v1.pin("1"), (20.32, 48.26), n1.pin("D")); s.wire(n1.pin("S"), (55.88, 48.26), ch.pin("1"))
    s.wire(v2.pin("1"), n1.pin("G"))
    s.wire(v1.pin("2"), (20.32, 76.2), (55.88, 76.2), ch.pin("2")); s.wire(v2.pin("2"), (40.64, 76.2)); s.dot((40.64, 76.2))
    s.gnd((20.32, 76.2)); s.dot((20.32, 76.2))
    s.label("HOLD", (48.26, 48.26))
    note(s, "the falling gate edge pushes Q ≈ Cgd·5 V = 10 pC into the hold capacitor\n"
            "C1 = 100 pF: -84 mV step;  1 nF: -9.8 mV (10× less, but 10× slower to charge)\n"
            "CMOS switch (p-FET with the opposite gate edge): the two charges cancel", (12.7, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.34
def q34():
    s = kisch.Schematic("q3_34", "Q3.34 switch in a gain path")
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "4V pk 1kHz", (17.78, 66.04))
    sw = s.part("Switch:SW_SPST", "SW1", "CMOS switch", (33.02, 60.96), ref_at=(33.02, 64.77), val_at=(33.02, 67.31))
    ri = hr(s, "R1", "1k / 100k", (45.72, 60.96))
    u1 = s.part("Simulation_SPICE:OPAMP", "U1", "op-amp", (66.04, 58.42), ref_at=(70.0, 52.0), val_at=(70.0, 54.5))
    rf = hr(s, "R2", "1k / 100k", (66.04, 76.2))
    pp = s.part("power:+12V", "#PWR01", "+12V", (63.5, 48.26), hide_ref=True, justify="", ref_at=(63.5, 52), val_at=(63.5, 44.45))
    pn = s.part("power:-12V", "#PWR02", "-12V", (63.5, 68.58), hide_ref=True, justify="", ref_at=(63.5, 74), val_at=(59.69, 71.12))
    s.wire(v1.pin("1"), (17.78, 60.96), sw.pin("A")); s.wire(sw.pin("B"), ri.pin("1"))
    s.wire(ri.pin("2"), u1.pin("-"))
    s.wire(u1.pin("V+"), pp.pin("1")); s.wire(u1.pin("V-"), pn.pin("1"))
    s.wire(u1.pin("5"), (78.74, 58.42), (78.74, 76.2), rf.pin("2")); s.wire(rf.pin("1"), (55.88, 76.2), (55.88, 60.96))
    s.dot((55.88, 60.96), (78.74, 58.42))
    s.wire(u1.pin("+"), (53.34, 55.88)); s.label("AGND", (53.34, 55.88), justify="right bottom")
    s.wire(v1.pin("2"), (17.78, 83.82)); s.gnd((17.78, 83.82))
    s.wire((17.78, 81.28), (27.94, 81.28)); s.dot((17.78, 81.28)); s.label("AGND", (27.94, 81.28))
    s.wire((78.74, 58.42), (86.36, 58.42)); s.label("OUT", (86.36, 58.42))
    note(s, "the switch RON adds to R1: gain = R2/(R1 + RON)\n"
            "R1 = R2 = 1 kΩ: gain error -2.9 %;  R1 = R2 = 100 kΩ: -0.03 %\n"
            "keep RON (and its variation with signal) small compared with the resistor it sits beside", (12.7, 96.52))
    return s


# ---------------------------------------------------------------------------- Q3.35
def q35():
    s = kisch.Schematic("q3_35", "Q3.35 flying-capacitor inverter")
    p5 = s.part("power:+5V", "#PWR01", "+5V", (22.86, 48.26), hide_ref=True, justify="", ref_at=(22.86, 52), val_at=(22.86, 44.45))
    s1 = s.part("Switch:SW_SPST", "S1", "φ1", (33.02, 50.8), ref_at=(33.02, 45.72), val_at=(33.02, 48.26))
    s3 = s.part("Switch:SW_SPST", "S3", "φ2", (58.42, 50.8), ref_at=(58.42, 45.72), val_at=(58.42, 48.26))
    s2 = s.part("Switch:SW_SPST", "S2", "φ1", (33.02, 66.04), ref_at=(33.02, 60.96), val_at=(33.02, 63.5))
    s4 = s.part("Switch:SW_SPST", "S4", "φ2", (58.42, 66.04), ref_at=(58.42, 60.96), val_at=(58.42, 63.5))
    cf = s.part("Device:C", "C1", "10µF fly", (45.72, 58.42), ref_at=(48.26, 57.15), val_at=(48.26, 59.69))
    co = s.part("Device:C", "C2", "10µF", (71.12, 71.12))
    rl = s.part("Device:R", "R1", "1k (+100Ω)", (83.82, 71.12))
    s.wire(p5.pin("1"), (22.86, 50.8), s1.pin("A")); s.wire(s1.pin("B"), (45.72, 50.8), s3.pin("A"))
    s.wire((45.72, 50.8), cf.pin("1")); s.dot((45.72, 50.8))
    s.wire(cf.pin("2"), (45.72, 66.04)); s.wire(s2.pin("B"), s4.pin("A")); s.dot((45.72, 66.04))
    s.wire(s3.pin("B"), (63.5, 53.34)); s.gnd((63.5, 53.34))
    s.wire(s2.pin("A"), (27.94, 68.58)); s.gnd((27.94, 68.58))
    s.wire(s4.pin("B"), (83.82, 66.04), rl.pin("1")); s.wire((71.12, 66.04), co.pin("1")); s.dot((71.12, 66.04))
    s.gnd(co.pin("2")); s.gnd(rl.pin("2"))
    s.label("VOUT", (73.66, 66.04))
    note(s, "φ1: S1, S2 charge C1 to +5 V\n"
            "φ2: S3, S4 put C1 upside-down across C2 → VOUT ≈ -5 V\n"
            "10 kHz, 5 Ω switches: -4.78 V at 4.8 mA, -3.44 V at 38 mA → Rout ≈ 41 Ω\n"
            "Rout ≈ 1/(f·C1) + 4·RON (plus dead-time losses); ripple ≈ I/(2f·C2)", (12.7, 86.36))
    return s


BUILD.update({31: q31, 32: q32, 33: q33, 34: q34, 35: q35})


def inv_sch(s, ox, oy, rp="Q1", rn="Q2", vdd="power:+5V", vlab="+5V", pval="p-ch", nval="n-ch", gnd=True):
    """CMOS inverter: p-FET (rotated, source up) over n-FET. Returns (in_n, in_p, out, nsource) points.
    P gate is on the right, N gate on the left; both are labelled IN by the caller."""
    p = s.part("Device:Q_PMOS", rp, pval, (ox + 2.54, oy), rot=180, ref_at=(ox - 10.16, oy - 1.27), val_at=(ox - 10.16, oy + 1.27))
    n = s.part("Device:Q_NMOS", rn, nval, (ox - 2.54, oy + 15.24), ref_at=(ox + 2.54, oy + 13.97), val_at=(ox + 2.54, oy + 16.51))
    pw = s.part(vdd, f"#PWR{rp}", vlab, (ox, oy - 10.16), hide_ref=True, justify="", ref_at=(ox, oy - 6), val_at=(ox, oy - 13.97))
    s.wire(pw.pin("1"), p.pin("S")); s.wire(p.pin("D"), n.pin("D"))
    if gnd:
        s.gnd(n.pin("S"))
    return n.pin("G"), p.pin("G"), (ox, oy + 7.62), n.pin("S")


# ---------------------------------------------------------------------------- Q3.36
def q36():
    s = kisch.Schematic("q3_36", "Q3.36 CMOS inverter transfer curve")
    gn, gp, out, _ = inv_sch(s, 45.72, 48.26)
    v1 = s.part("Simulation_SPICE:VDC", "V1", "VIN 0-5V sweep", (17.78, 71.12), ref_at=(15.24, 69.85), val_at=(15.24, 72.39), justify="right")
    s.wire(v1.pin("1"), (17.78, gn[1]), gn); s.gnd(v1.pin("2"))
    s.label("IN", (27.94, gn[1]))
    s.wire(gp, (58.42, gp[1])); s.label("IN", (58.42, gp[1]))
    s.wire(out, (60.96, out[1])); s.dot(out); s.label("OUT", (60.96, out[1]))
    note(s, "k = 1 mA/V², Vth = ±1 V (matched): switches at VDD/2 = 2.50 V\n"
            "IDD is zero at both logic levels; 2.25 mA shoot-through peak at VIN = 2.5 V\n"
            "(both FETs in saturation: k·(2.5 - 1)²)", (12.7, 91.44))
    return s


# ---------------------------------------------------------------------------- Q3.37
def q37():
    s = kisch.Schematic("q3_37", "Q3.37 CMOS dynamic power")
    gn, gp, out, _ = inv_sch(s, 45.72, 48.26)
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "0/5V 1 or 10MHz", (17.78, 71.12), ref_at=(15.24, 69.85), val_at=(15.24, 72.39), justify="right")
    cl = s.part("Device:C", "C1", "15pF", (66.04, 60.96))
    s.wire(v1.pin("1"), (17.78, gn[1]), gn); s.gnd(v1.pin("2"))
    s.label("IN", (27.94, gn[1]))
    s.wire(gp, (58.42, gp[1])); s.label("IN", (58.42, gp[1]))
    s.wire(out, (66.04, out[1]), cl.pin("1")); s.dot(out); s.gnd(cl.pin("2"))
    s.label("OUT", (55.88, out[1]))
    note(s, "every output rise draws C·VDD from the supply; half is stored, half burned in the p-FET\n"
            "P = C·V²·f: 15 pF, 5 V → 0.38 mW per MHz for the load alone\n"
            "simulated 0.57 mW at 1 MHz, 5.67 mW at 10 MHz (own capacitance + shoot-through)", (12.7, 91.44))
    return s


# ---------------------------------------------------------------------------- Q3.38
def q38():
    s = kisch.Schematic("q3_38", "Q3.38 floating CMOS input")
    gn, gp, out, _ = inv_sch(s, 50.8, 48.26)
    ru = s.part("Device:R", "R1", "1G leakage", (25.4, 55.88), ref_at=(20.32, 54.61), val_at=(20.32, 57.15), justify="right")
    rd = s.part("Device:R", "R2", "1G leakage", (25.4, 71.12), ref_at=(20.32, 69.85), val_at=(20.32, 72.39), justify="right")
    cs = s.part("Device:C", "C1", "100pF stray", (35.56, 71.12), ref_at=(33.02, 76.2), val_at=(33.02, 78.74), justify="right")
    pu = s.part("power:+5V", "#PWR09", "+5V", (25.4, 48.26), hide_ref=True, justify="", ref_at=(25.4, 52), val_at=(25.4, 44.45))
    s.wire(pu.pin("1"), ru.pin("1")); s.wire(ru.pin("2"), rd.pin("1"))
    s.wire((25.4, 63.5), gn); s.wire((35.56, 63.5), cs.pin("1")); s.dot((25.4, 63.5), (35.56, 63.5))
    s.gnd(rd.pin("2")); s.gnd(cs.pin("2"))
    s.label("IN_OPEN", (27.94, 63.5))
    s.wire(gp, (63.5, gp[1])); s.label("IN_OPEN", (63.5, gp[1]))
    s.wire(out, (66.04, out[1])); s.dot(out); s.label("OUT", (66.04, out[1]))
    note(s, "no driver: leakage and stray capacitance decide the input voltage\n"
            "it drifts to ≈ VDD/2 in a few hundred ms → both FETs on: 2.23 mA, output at 3.7 V\n"
            "fix: tie unused inputs to GND or VDD (directly or via 10-100 kΩ)", (12.7, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.39
def q39():
    s = kisch.Schematic("q3_39", "Q3.39 ground bounce")
    gn, gp, out, ns_ = inv_sch(s, 40.64, 45.72, pval="8 outputs", nval="lumped", vdd="power:+3V3", vlab="+3V3", gnd=False)
    lg = s.part("Device:L", "L1", "5nH GND pin", (40.64, 73.66), ref_at=(43.18, 72.39), val_at=(43.18, 74.93))
    s.wire(ns_, lg.pin("1")); s.gnd(lg.pin("2"))
    cl = s.part("Device:C", "C1", "8×30pF", (55.88, 58.42))
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "IN", (15.24, 68.58))
    s.wire(v1.pin("1"), (15.24, gn[1]), gn); s.gnd(v1.pin("2"))
    s.wire(gp, (50.8, gp[1])); s.label("IN", (50.8, gp[1])); s.label("IN", (25.4, gn[1]))
    s.wire(out, (55.88, out[1]), cl.pin("1")); s.dot(out); s.gnd(cl.pin("2"))
    q3 = s.part("Device:Q_NMOS", "Q3", "quiet low", (73.66, 63.5), ref_at=(78.74, 62.23), val_at=(78.74, 64.77))
    cq = s.part("Device:C", "C2", "30pF", (88.9, 63.5))
    s.wire(q3.pin("S"), (76.2, 69.85), (40.64, 69.85)); s.dot((40.64, 69.85))
    s.label("CHIP_GND", (55.88, 69.85))
    s.wire(q3.pin("D"), (76.2, 55.88), (88.9, 55.88), cq.pin("1")); s.gnd(cq.pin("2"))
    s.wire(q3.pin("G"), (66.04, 63.5)); s.label("HI", (66.04, 63.5), justify="right bottom")
    s.label("QUIET", (81.28, 55.88))
    note(s, "8 outputs discharge 240 pF through the shared 5 nH ground pin: V = L·di/dt\n"
            "CHIP_GND jumps +1.71 V and rings at ≈ 145 MHz; QUIET (driven low) reads 1.53 V at the receiver\n"
            "fixes: more ground pins, slower edges / series resistors, split banks, low-inductance packages", (12.7, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.40
def q40():
    s = kisch.Schematic("q3_40", "Q3.40 pull-up versus CMOS output")
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "IN 0/3.3V", (15.24, 71.12))
    q1 = q(s, "Device:Q_NMOS", "Q1", "open drain", (33.02, 63.5))
    rp = s.part("Device:R", "R1", "10k pull-up", (35.56, 50.8), ref_at=(38.1, 49.53), val_at=(38.1, 52.07))
    p1 = s.part("power:+3V3", "#PWR01", "+3V3", (35.56, 43.18), hide_ref=True, justify="", ref_at=(35.56, 47), val_at=(35.56, 39.37))
    c1 = s.part("Device:C", "C1", "20pF", (55.88, 63.5))
    s.wire(v1.pin("1"), (15.24, 63.5), q1.pin("G")); s.gnd(v1.pin("2"))
    s.wire(p1.pin("1"), rp.pin("1")); s.wire(rp.pin("2"), q1.pin("D")); s.gnd(q1.pin("S"))
    s.wire((35.56, 55.88), (55.88, 55.88), c1.pin("1")); s.dot((35.56, 55.88)); s.gnd(c1.pin("2"))
    s.label("OUT_OD", (40.64, 55.88))
    s.label("IN", (20.32, 63.5))
    gn, gp, out, _ = inv_sch(s, 78.74, 48.26, rp="Q2", rn="Q3", vdd="power:+3V3", vlab="+3V3")
    c2 = s.part("Device:C", "C2", "20pF", (96.52, 63.5))
    s.wire(gn, (63.5, gn[1])); s.label("IN", (63.5, gn[1]), justify="right bottom")
    s.wire(gp, (91.44, gp[1])); s.label("IN", (91.44, gp[1]))
    s.wire(out, (96.52, out[1]), c2.pin("1")); s.dot(out); s.gnd(c2.pin("2"))
    s.label("OUT_CMOS", (83.82, out[1]))
    note(s, "open drain: fast fall (2.1 ns) but rise = RC charge through 10 kΩ: 483 ns,\n"
            "and 329 µA flows whenever the output is low\n"
            "CMOS push-pull: 2.2 ns both ways, no static current", (12.7, 88.9))
    return s


BUILD.update({36: q36, 37: q37, 38: q38, 39: q39, 40: q40})


def lowside(s, drive, rg_val, q_val="Ciss 2nF Crss 200pF", load=None, vsup="power:+24V", vlab="+24V"):
    """Low-side MOSFET with a gate source + series gate resistor; returns (q, load_top)."""
    m1 = q(s, "Device:Q_NMOS", "Q1", q_val, (43.18, 58.42))
    rg = hr(s, "R2", rg_val, (30.48, 58.42))
    s.wire(rg.pin("2"), m1.pin("G"))
    if drive is not None:
        s.wire(drive.pin("1"), (20.32, 58.42), rg.pin("1")); s.gnd(drive.pin("2"))
    s.gnd(m1.pin("S"))
    return m1, rg


# ---------------------------------------------------------------------------- Q3.41
def q41():
    s = kisch.Schematic("q3_41", "Q3.41 gate charge test")
    i1 = s.part("Simulation_SPICE:IDC", "I1", "1mA gate", (20.32, 63.5), ref_at=(17.78, 62.23), val_at=(17.78, 64.77), justify="right")
    m1, rg = lowside(s, i1, "0Ω")
    rl = s.part("Device:R", "R1", "4.8Ω (5A)", (45.72, 45.72), ref_at=(48.26, 44.45), val_at=(48.26, 46.99))
    pp = s.part("power:+24V", "#PWR01", "+24V", (45.72, 38.1), hide_ref=True, justify="", ref_at=(45.72, 42), val_at=(45.72, 34.29))
    s.wire(pp.pin("1"), rl.pin("1")); s.wire(rl.pin("2"), m1.pin("D"))
    note(s, "a constant gate current turns time into charge: Q = 1 mA × t\n"
            "QGS 6.4 nC to the plateau (3.2 V), QGD 7.3 nC while the drain falls,\n"
            "QG(10 V) = 24.8 nC: the number that sizes the driver (t ≈ QG / Igate)", (12.7, 83.82))
    return s


# ---------------------------------------------------------------------------- Q3.42
def q42():
    s = kisch.Schematic("q3_42", "Q3.42 switching loss vs gate drive")
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "0/10V", (20.32, 63.5), ref_at=(17.78, 62.23), val_at=(17.78, 64.77), justify="right")
    m1, rg = lowside(s, v1, "150Ω / 2.2Ω")
    l1 = s.part("Device:L", "L1", "load 5A", (45.72, 45.72), ref_at=(40.64, 44.45), val_at=(40.64, 46.99), justify="right")
    d1 = s.part("Device:D_Schottky", "D1", "clamp", (55.88, 45.72), rot=270, ref_at=(60.96, 44.45), val_at=(60.96, 46.99))
    pp = s.part("power:+24V", "#PWR01", "+24V", (45.72, 35.56), hide_ref=True, justify="", ref_at=(45.72, 40), val_at=(45.72, 31.75))
    s.wire(pp.pin("1"), l1.pin("1")); s.wire((45.72, 38.1), (55.88, 38.1), d1.pin("K")); s.dot((45.72, 38.1))
    s.wire(l1.pin("2"), m1.pin("D")); s.wire(d1.pin("A"), (55.88, 50.8), (45.72, 50.8)); s.dot((45.72, 50.8))
    s.label("DRAIN", (48.26, 50.8))
    note(s, "inductive (current-source) load: V and I overlap fully during each edge\n"
            "150 Ω gate drive: Eon 11.5 µJ + Eoff 14.8 µJ → 2.6 W at 100 kHz\n"
            "2.2 Ω (driver IC): 1.4 µJ + ≈0 → 0.14 W; conduction loss 0.49 W either way", (12.7, 83.82))
    return s


# ---------------------------------------------------------------------------- Q3.43
def q43():
    s = kisch.Schematic("q3_43", "Q3.43 gate ringing")
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "0/12V driver", (15.24, 63.5), ref_at=(12.7, 62.23), val_at=(12.7, 64.77), justify="right")
    m1 = q(s, "Device:Q_NMOS", "Q1", "Ciss 2nF", (48.26, 58.42))
    rg = hr(s, "R2", "0.5/10Ω", (25.4, 58.42))
    lg = s.part("Device:L", "L1", "20nH", (35.56, 58.42), rot=90, ref_at=(35.56, 54.61), val_at=(35.56, 62.23))
    rl = s.part("Device:R", "R1", "4.8Ω", (50.8, 45.72), ref_at=(53.34, 44.45), val_at=(53.34, 46.99))
    pp = s.part("power:+24V", "#PWR01", "+24V", (50.8, 38.1), hide_ref=True, justify="", ref_at=(50.8, 42), val_at=(50.8, 34.29))
    s.wire(v1.pin("1"), (15.24, 58.42), rg.pin("1")); s.wire(rg.pin("2"), lg.pin("1")); s.wire(lg.pin("2"), m1.pin("G"))
    s.gnd(v1.pin("2")); s.gnd(m1.pin("S"))
    s.wire(pp.pin("1"), rl.pin("1")); s.wire(rl.pin("2"), m1.pin("D"))
    note(s, "L1 + Ciss = series LC at 25 MHz; damping ζ = (RG/2)·√(C/L)\n"
            "RG = 0.5 Ω: VGS rings to 22.4 V (over the ±20 V rating) and -9.4 V\n"
            "RG = 10 Ω: critically damped, clean 12 V; keep the gate loop small", (12.7, 83.82))
    return s


# ---------------------------------------------------------------------------- Q3.44
def q44():
    s = kisch.Schematic("q3_44", "Q3.44 dV/dt-induced turn-on")
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "SW node 0→48V/50ns", (66.04, 55.88))
    rs = hr(s, "R1", "0.2Ω", (55.88, 45.72))
    m1 = q(s, "Device:Q_NMOS", "Q1", "OFF", (43.18, 58.42))
    rg = hr(s, "R2", "2Ω / 1k", (30.48, 58.42))
    v2 = s.part("Simulation_SPICE:VDC", "V2", "driver 0V / -5V", (20.32, 66.04), ref_at=(17.78, 64.77), val_at=(17.78, 67.31), justify="right")
    s.wire(v1.pin("1"), (66.04, 45.72), rs.pin("2")); s.wire(rs.pin("1"), (45.72, 45.72), m1.pin("D"))
    s.wire(rg.pin("2"), m1.pin("G")); s.wire(v2.pin("1"), (20.32, 58.42), rg.pin("1"))
    s.wire(v2.pin("2"), (20.32, 73.66), (66.04, 73.66), v1.pin("2")); s.wire(m1.pin("S"), (45.72, 73.66)); s.dot((45.72, 73.66))
    s.gnd((20.32, 73.66)); s.dot((20.32, 73.66))
    s.label("SW", (48.26, 45.72))
    note(s, "the rising drain pushes Cgd·dV/dt ≈ 200 pF × 1 V/ns = 0.2 A into the gate\n"
            "2 Ω driver: VGS 0.38 V, safe;  1 kΩ pull-down only: VGS 4.6 V > Vth → 9.5 A shoot-through\n"
            "-5 V off-bias keeps the gate at -4.6 V with margin", (12.7, 86.36))
    return s


# ---------------------------------------------------------------------------- Q3.45
def q45():
    s = kisch.Schematic("q3_45", "Q3.45 reverse-battery p-MOSFET")
    bt = s.part("Device:Battery", "BT1", "12V", (20.32, 58.42))
    p1 = s.part("Device:Q_PMOS", "Q1", "10mΩ", (40.64, 48.26), rot=90, ref_at=(40.64, 40.64), val_at=(40.64, 43.18))
    rg = s.part("Device:R", "R1", "10k", (40.64, 62.23), ref_at=(43.18, 60.96), val_at=(43.18, 63.5))
    rl = s.part("Device:R", "R2", "2.4Ω load", (60.96, 58.42))
    s.wire(bt.pin("+"), (20.32, 45.72), p1.pin("D")); s.wire(p1.pin("S"), (60.96, 45.72), rl.pin("1"))
    s.wire(p1.pin("G"), rg.pin("1"))
    s.wire(bt.pin("-"), (20.32, 71.12), (60.96, 71.12), rl.pin("2")); s.wire(rg.pin("2"), (40.64, 71.12)); s.dot((40.64, 71.12))
    s.gnd((20.32, 71.12)); s.dot((20.32, 71.12))
    s.label("LOAD+", (50.8, 45.72))
    note(s, "drain toward the battery: the body diode conducts first, then VGS = -12 V turns the channel on\n"
            "5 A: 41 mV, 0.20 W (Schottky instead: 0.46 V, 2.2 W);  battery reversed: VGS > 0, off, 0 A\n"
            "add a 12-15 V zener gate-source if the input can exceed the ±20 V gate rating", (12.7, 83.82))
    return s


BUILD.update({41: q41, 42: q42, 43: q43, 44: q44, 45: q45})


# ---------------------------------------------------------------------------- Q3.46
def q46():
    s = kisch.Schematic("q3_46", "Q3.46 half-bridge dead time")
    qh = q(s, "Device:Q_NMOS", "Q1", "high side", (43.18, 45.72))
    ql = q(s, "Device:Q_NMOS", "Q2", "low side", (43.18, 63.5))
    pp = s.part("power:+24V", "#PWR01", "+24V", (45.72, 35.56), hide_ref=True, justify="", ref_at=(45.72, 40), val_at=(45.72, 31.75))
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "HS gate (floating)", (27.94, 50.8), ref_at=(25.4, 49.53), val_at=(25.4, 52.07), justify="right")
    v2 = s.part("Simulation_SPICE:VPULSE", "V2", "LS gate", (27.94, 68.58), ref_at=(25.4, 67.31), val_at=(25.4, 69.85), justify="right")
    il = s.part("Simulation_SPICE:IDC", "I1", "5A inductor current", (60.96, 62.23))
    s.wire(pp.pin("1"), qh.pin("D")); s.wire(qh.pin("S"), ql.pin("D"))
    s.wire(v1.pin("1"), (27.94, 45.72), qh.pin("G")); s.wire(v1.pin("2"), (27.94, 55.88), (45.72, 55.88))
    s.wire((45.72, 55.88), (60.96, 55.88), il.pin("1")); s.dot((45.72, 55.88))
    s.wire(v2.pin("1"), (27.94, 63.5), ql.pin("G")); s.gnd(v2.pin("2")); s.gnd(ql.pin("S")); s.gnd(il.pin("2"))
    s.label("SW", (50.8, 55.88))
    note(s, "100 ns dead time: the low-side body diode carries the 5 A, SW = -0.77 V\n"
            "(diode loss ≈ 0.45 W at 500 kHz; its reverse recovery spikes the next turn-on)\n"
            "20 ns overlap: both FETs on, 315 A shoot-through from the 24 V bus", (12.7, 86.36))
    return s


# ---------------------------------------------------------------------------- Q3.47
def q47():
    s = kisch.Schematic("q3_47", "Q3.47 load switch inrush")
    pp = s.part("power:+12V", "#PWR01", "+12V", (43.18, 27.94), hide_ref=True, justify="", ref_at=(43.18, 32), val_at=(43.18, 24.13))
    rs = s.part("Device:R", "R1", "0.2Ω source", (43.18, 35.56), ref_at=(40.64, 34.29), val_at=(40.64, 36.83), justify="right")
    p1 = s.part("Device:Q_PMOS", "Q1", "p-ch", (45.72, 48.26), rot=180, ref_at=(33.02, 47.0), val_at=(33.02, 49.53), justify="right")
    rg = s.part("Device:R", "R2", "100Ω / 100k", (60.96, 48.26), rot=90, ref_at=(60.96, 41.91), val_at=(60.96, 44.45))
    cg = s.part("Device:C", "C1", "47nF slew", (52.07, 53.34), ref_at=(54.61, 52.07), val_at=(54.61, 54.61))
    co = s.part("Device:C_Polarized", "C2", "470µF", (43.18, 63.5), ref_at=(38.1, 62.23), val_at=(38.1, 64.77), justify="right")
    rl = s.part("Device:R", "R3", "24Ω", (66.04, 63.5))
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "EN 12V→0", (76.2, 55.88))
    s.wire(pp.pin("1"), rs.pin("1")); s.wire(rs.pin("2"), p1.pin("S"))
    s.wire(p1.pin("G"), rg.pin("1")); s.wire(rg.pin("2"), (76.2, 48.26), v1.pin("1")); s.gnd(v1.pin("2"))
    s.wire((52.07, 48.26), cg.pin("1")); s.dot((52.07, 48.26))
    s.wire(p1.pin("D"), (43.18, 58.42), (66.04, 58.42), rl.pin("1")); s.wire(cg.pin("2"), (52.07, 58.42)); s.dot((52.07, 58.42), (43.18, 58.42))
    s.wire((43.18, 58.42), co.pin("1")); s.gnd(co.pin("2")); s.gnd(rl.pin("2"))
    s.label("VOUT", (57.15, 58.42))
    note(s, "fast (100 Ω, no C1): 34 A inrush, the 12 V rail dips to 5.2 V → MCU brown-out\n"
            "slew control (100 kΩ + C1 47 nF): the Miller plateau ramps VOUT at ≈ 2 V/ms,\n"
            "inrush = C2·dV/dt = 1.3 A, ready in 7 ms", (12.7, 81.28))
    return s


# ---------------------------------------------------------------------------- Q3.48
def q48():
    s = kisch.Schematic("q3_48", "Q3.48 BJT vs MOSFET switch")
    b1 = q(s, "Device:Q_NPN", "Q1", "npn", (40.64, 58.42))
    rb = hr(s, "R1", "43Ω", (27.94, 58.42))
    ra = s.part("Device:R", "R2", "6Ω load", (43.18, 45.72), ref_at=(45.72, 44.45), val_at=(45.72, 46.99))
    p5a = s.part("power:+5V", "#PWR01", "+5V", (20.32, 55.88), hide_ref=True, justify="", ref_at=(20.32, 60), val_at=(20.32, 52.07))
    p12a = s.part("power:+12V", "#PWR02", "+12V", (43.18, 38.1), hide_ref=True, justify="", ref_at=(43.18, 42), val_at=(43.18, 34.29))
    s.wire(p5a.pin("1"), (20.32, 58.42), rb.pin("1")); s.wire(rb.pin("2"), b1.pin("B"))
    s.wire(p12a.pin("1"), ra.pin("1")); s.wire(ra.pin("2"), b1.pin("C")); s.gnd(b1.pin("E"))
    m1 = q(s, "Device:Q_NMOS", "Q2", "logic-level 50mΩ", (78.74, 58.42))
    rb2 = s.part("Device:R", "R3", "6Ω load", (81.28, 45.72), ref_at=(83.82, 44.45), val_at=(83.82, 46.99))
    p5b = s.part("power:+5V", "#PWR03", "+5V", (66.04, 55.88), hide_ref=True, justify="", ref_at=(66.04, 60), val_at=(66.04, 52.07))
    p12b = s.part("power:+12V", "#PWR04", "+12V", (81.28, 38.1), hide_ref=True, justify="", ref_at=(81.28, 42), val_at=(81.28, 34.29))
    s.wire(p5b.pin("1"), (66.04, 58.42), m1.pin("G")); s.wire(p12b.pin("1"), rb2.pin("1")); s.wire(rb2.pin("2"), m1.pin("D")); s.gnd(m1.pin("S"))
    note(s, "2 A load. BJT: IB = 99 mA (forced β 20), VCE(sat) 0.11 V: 0.22 W in the switch\n"
            "+ 0.49 W from the 5 V base supply (0.71 W total)\n"
            "MOSFET: VDS 83 mV, 0.16 W, no steady gate current", (12.7, 78.74))
    return s


# ---------------------------------------------------------------------------- Q3.49
def q49():
    s = kisch.Schematic("q3_49", "Q3.49 drain ringing and RC snubber")
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "12V→0", (20.32, 71.12))
    m1 = q(s, "Device:Q_NMOS", "Q1", "", (43.18, 66.04), dx=5.08)
    rg = hr(s, "R4", "1Ω", (30.48, 66.04))
    rl = s.part("Device:R", "R1", "4.8Ω", (45.72, 38.1), ref_at=(48.26, 36.83), val_at=(48.26, 39.37))
    l1 = s.part("Device:L", "L1", "20nH loop", (45.72, 50.8), ref_at=(48.26, 49.53), val_at=(48.26, 52.07))
    co = s.part("Device:C", "C1", "Coss 500pF", (60.96, 66.04))
    rs = s.part("Device:R", "R2", "6.8Ω", (73.66, 63.5))
    cs = s.part("Device:C", "C2", "2.2nF", (73.66, 73.66))
    pp = s.part("power:+24V", "#PWR01", "+24V", (45.72, 30.48), hide_ref=True, justify="", ref_at=(45.72, 34), val_at=(45.72, 26.67))
    s.wire(pp.pin("1"), rl.pin("1")); s.wire(rl.pin("2"), l1.pin("1")); s.wire(l1.pin("2"), m1.pin("D"))
    s.wire(v1.pin("1"), (20.32, 66.04), rg.pin("1")); s.wire(rg.pin("2"), m1.pin("G")); s.gnd(v1.pin("2")); s.gnd(m1.pin("S"))
    s.wire((45.72, 58.42), (60.96, 58.42), co.pin("1")); s.wire((60.96, 58.42), (73.66, 58.42), rs.pin("1")); s.dot((45.72, 58.42), (60.96, 58.42))
    s.wire(rs.pin("2"), cs.pin("1")); s.gnd(co.pin("2")); s.gnd(cs.pin("2"))
    s.label("DRAIN", (50.8, 58.42))
    note(s, "L1 and C1 ring at 50 MHz when the FET turns off: peak 36.5 V on a 24 V rail\n"
            "R2 ≈ √(L1/C1) = 6.3 Ω damps it; C2 ≈ 4 × C1 lets R2 act at 50 MHz\n"
            "snubbed: first peak 22.6 V, settles at 24 V; cost ≈ C2·V²·f in R2", (12.7, 91.44))
    return s


# ---------------------------------------------------------------------------- Q3.50
def q50():
    s = kisch.Schematic("q3_50", "Q3.50 IGBT vs MOSFET conduction")
    t1 = q(s, "Device:Q_NIGBT_GCE", "Q1", "600V IGBT", (40.64, 58.42))
    m1 = q(s, "Device:Q_NMOS", "Q2", "600V 0.1Ω", (78.74, 58.42))
    ia = s.part("Simulation_SPICE:IDC", "I1", "0-50A", (43.18, 43.18), ref_at=(45.72, 41.91), val_at=(45.72, 44.45))
    ib = s.part("Simulation_SPICE:IDC", "I2", "0-50A", (81.28, 43.18), ref_at=(83.82, 41.91), val_at=(83.82, 44.45))
    vg = s.part("Simulation_SPICE:VDC", "V1", "15V gate", (20.32, 63.5), ref_at=(17.78, 62.23), val_at=(17.78, 64.77), justify="right")
    s.wire(ia.pin("2"), t1.pin("C")); s.wire(ib.pin("2"), m1.pin("D"))
    p1 = s.part("power:+24V", "#PWR01", "+24V", (43.18, 33.02), hide_ref=True, justify="", ref_at=(43.18, 37), val_at=(43.18, 29.21))
    p2 = s.part("power:+24V", "#PWR02", "+24V", (81.28, 33.02), hide_ref=True, justify="", ref_at=(81.28, 37), val_at=(81.28, 29.21))
    s.wire(p1.pin("1"), ia.pin("1")); s.wire(p2.pin("1"), ib.pin("1"))
    s.wire(vg.pin("1"), (20.32, 58.42), t1.pin("G")); s.wire((30.48, 58.42), (30.48, 71.12), (66.04, 71.12), (66.04, 58.42), m1.pin("G"))
    s.dot((30.48, 58.42))
    s.gnd(vg.pin("2")); s.gnd(t1.pin("E")); s.gnd(m1.pin("S"))
    note(s, "IGBT: a diode-like knee (≈ 0.5 V) plus a shallow slope: 0.65 V at 5 A, 1.8 V at 50 A\n"
            "MOSFET: a resistor: 0.23 V at 5 A, 2.6 V at 50 A;  the curves cross at ≈ 23 A\n"
            "→ MOSFETs win at low current / low voltage, IGBTs at high current and high voltage", (12.7, 86.36))
    return s


BUILD.update({46: q46, 47: q47, 48: q48, 49: q49, 50: q50})


# ---------------------------------------------------------------------------- Q3.51
def q51():
    s = kisch.Schematic("q3_51", "Q3.51 paralleled MOSFETs in linear mode")
    vg = s.part("Simulation_SPICE:VDC", "V1", "common gate", (17.78, 66.04), ref_at=(15.24, 64.77), val_at=(15.24, 67.31), justify="right")
    q1 = q(s, "Device:Q_NMOS", "Q1", "Vth 3.0V", (40.64, 60.96))
    q2 = q(s, "Device:Q_NMOS", "Q2", "Vth 3.3V", (68.58, 60.96))
    r1 = s.part("Device:R", "R1", "0.5Ω", (43.18, 71.12)); r2 = s.part("Device:R", "R2", "0.5Ω", (71.12, 71.12))
    v2 = s.part("Simulation_SPICE:VDC", "V2", "10V", (88.9, 60.96))
    s.wire(vg.pin("1"), (17.78, 60.96), q1.pin("G")); s.label("VG", (25.4, 60.96))
    s.wire(q2.pin("G"), (58.42, 60.96)); s.label("VG", (58.42, 60.96), justify="right bottom")
    s.wire(q1.pin("D"), (43.18, 45.72), (88.9, 45.72), v2.pin("1")); s.wire(q2.pin("D"), (71.12, 45.72)); s.dot((71.12, 45.72))
    s.wire(q1.pin("S"), r1.pin("1")); s.wire(q2.pin("S"), r2.pin("1"))
    s.wire(vg.pin("2"), (17.78, 81.28), (88.9, 81.28), v2.pin("2")); s.wire(r1.pin("2"), (43.18, 81.28)); s.wire(r2.pin("2"), (71.12, 81.28))
    s.dot((43.18, 81.28), (71.12, 81.28))
    s.gnd((17.78, 81.28)); s.dot((17.78, 81.28))
    note(s, "same VGS, different Vth: in linear mode the lower-Vth FET takes more current\n"
            "2 A total: 1.30 / 0.70 A without R1, R2;  with 0.5 Ω source resistors: 1.15 / 0.85 A\n"
            "(the hotter FET's Vth falls further: below the ZTC point the imbalance grows)", (12.7, 93.98))
    return s


# ---------------------------------------------------------------------------- Q3.52
def q52():
    s = kisch.Schematic("q3_52", "Q3.52 MOSFET zero-tempco point")
    vg = s.part("Simulation_SPICE:VDC", "V1", "VGS sweep 2-7V", (17.78, 66.04), ref_at=(15.24, 64.77), val_at=(15.24, 67.31), justify="right")
    m1 = q(s, "Device:Q_NMOS", "Q1", "DUT at 25/125°C", (38.1, 60.96))
    vd = s.part("Simulation_SPICE:VDC", "V2", "10V", (71.12, 60.96))
    s.wire(vg.pin("1"), (17.78, 60.96), m1.pin("G"))
    s.wire(m1.pin("D"), (40.64, 45.72), (71.12, 45.72), vd.pin("1"))
    s.wire(vg.pin("2"), (17.78, 76.2), (71.12, 76.2), vd.pin("2"))
    s.wire(m1.pin("S"), (40.64, 76.2)); s.dot((40.64, 76.2))
    s.gnd((17.78, 76.2)); s.dot((17.78, 76.2))
    note(s, "hot: Vth lower (more current), mobility lower (less current)\n"
            "they cancel at VGS = 5.06 V, ID = 4.3 A (zero temperature coefficient)\n"
            "below it the hot device conducts more → current hogging, hot spots, runaway", (12.7, 88.9))
    return s


# ---------------------------------------------------------------------------- Q3.53
def q53():
    s = kisch.Schematic("q3_53", "Q3.53 electronic load")
    u1 = s.part("Simulation_SPICE:OPAMP", "U1", "op-amp", (40.64, 58.42), ref_at=(43.18, 50.8), val_at=(43.18, 53.34))
    m1 = q(s, "Device:Q_NMOS", "Q1", "power MOSFET", (55.88, 58.42))
    rs = s.part("Device:R", "R1", "0.1Ω sense", (58.42, 68.58))
    v1 = s.part("Simulation_SPICE:VDC", "V1", "Vset 0.2V", (20.32, 63.5), ref_at=(17.78, 62.23), val_at=(17.78, 64.77), justify="right")
    v2 = s.part("Simulation_SPICE:VDC", "V2", "30V DUT supply", (78.74, 55.88))
    pp = s.part("power:+12V", "#PWR01", "+12V", (38.1, 48.26), hide_ref=True, justify="", ref_at=(38.1, 52), val_at=(38.1, 44.45))
    pn = s.part("power:-12V", "#PWR02", "-12V", (38.1, 68.58), hide_ref=True, justify="", ref_at=(38.1, 74), val_at=(33.02, 71.12))
    s.wire(u1.pin("V+"), pp.pin("1")); s.wire(u1.pin("V-"), pn.pin("1"))
    s.wire(v1.pin("1"), (20.32, 55.88), u1.pin("+")); s.gnd(v1.pin("2"))
    s.wire(u1.pin("5"), m1.pin("G")); s.wire(m1.pin("S"), rs.pin("1"))
    s.wire((58.42, 64.77), (27.94, 64.77), (27.94, 60.96), u1.pin("-")); s.dot((58.42, 64.77))
    s.wire(m1.pin("D"), (58.42, 45.72), (78.74, 45.72), v2.pin("1")); s.gnd(v2.pin("2")); s.gnd(rs.pin("2"))
    note(s, "the loop forces 0.2 V across R1: I = 2 A whatever the MOSFET does\n"
            "P = (30 V - 0.2 V) × 2 A = 60 W in Q1\n"
            "Rth(j-a) 2 K/W → Tj 144 °C;  3.5 K/W → 234 °C\n"
            "check the DC SOA at 30 V too: it is often far below Ptot in linear service", (12.7, 86.36))
    return s


# ---------------------------------------------------------------------------- Q3.54
def q54():
    s = kisch.Schematic("q3_54", "Q3.54 depletion-mode start-up source")
    v1 = s.part("Simulation_SPICE:VDC", "V1", "HV bus 0-400V", (17.78, 60.96), ref_at=(15.24, 59.69), val_at=(15.24, 62.23), justify="right")
    m1 = q(s, "Device:Q_NMOS_Depletion", "Q1", "depletion, Vth -2V", (43.18, 50.8))
    rs = s.part("Device:R", "R1", "1k", (45.72, 60.96))
    dz = s.part("Device:D_Zener", "D1", "12V", (58.42, 73.66), rot=270, ref_at=(60.96, 72.39), val_at=(60.96, 74.93))
    c1 = s.part("Device:C_Polarized", "C1", "10µF", (71.12, 73.66))
    s.wire(v1.pin("1"), (17.78, 40.64), (45.72, 40.64), m1.pin("D"))
    s.wire(m1.pin("S"), rs.pin("1")); s.wire(rs.pin("2"), (45.72, 66.04), (71.12, 66.04), c1.pin("1"))
    s.wire((58.42, 66.04), dz.pin("K")); s.dot((58.42, 66.04))
    s.wire(m1.pin("G"), (35.56, 50.8), (35.56, 66.04), (45.72, 66.04)); s.dot((45.72, 66.04))
    s.wire(v1.pin("2"), (17.78, 83.82), (71.12, 83.82), c1.pin("2")); s.wire(dz.pin("A"), (58.42, 83.82)); s.dot((58.42, 83.82))
    s.gnd((17.78, 83.82)); s.dot((17.78, 83.82))
    s.label("VCC_12V", (63.5, 66.04))
    note(s, "gate tied to the bottom of R1: VGS = -I·R1 settles at ≈ -1 V → I ≈ 1 mA\n"
            "1.01 mA at 50 V, 1.06 mA at 400 V; Q1 dissipates 0.41 W at 400 V\n"
            "use a part rated for the bus voltage and pulsed SOA; disable it once the converter runs", (12.7, 96.52))
    return s


# ---------------------------------------------------------------------------- Q3.55
def q55():
    s = kisch.Schematic("q3_55", "Q3.55 PCB copper as heat sink")
    m1 = q(s, "Device:Q_NMOS", "Q1", "D-PAK, 2 W", (43.18, 50.8))
    pp = s.part("power:+12V", "#PWR01", "+12V", (45.72, 40.64), hide_ref=True, justify="", ref_at=(45.72, 45), val_at=(45.72, 36.83))
    v1 = s.part("Simulation_SPICE:VDC", "V1", "gate ref", (25.4, 58.42), ref_at=(22.86, 57.15), val_at=(22.86, 59.69), justify="right")
    rl = s.part("Device:R", "R1", "load 0.29A", (45.72, 66.04), ref_at=(48.26, 64.77), val_at=(48.26, 67.31))
    s.wire(pp.pin("1"), m1.pin("D")); s.wire(v1.pin("1"), (25.4, 50.8), m1.pin("G")); s.gnd(v1.pin("2"))
    s.wire(m1.pin("S"), rl.pin("1")); s.gnd(rl.pin("2"))
    s.label("VOUT_5V", (45.72, 58.42), justify="right bottom")
    s.box((35.56, 33.02), (63.5, 76.2), dashed=True)
    note(s, "thermal path: junction → case (3 K/W) → pad/copper → air\n"
            "minimum pad: 58 K/W → Tj = 25 + 2 × 61 = 147 °C (over a 125 °C limit)\n"
            "6 cm² of 2 oz copper + thermal vias to inner planes: 23 K/W → Tj = 77 °C", (12.7, 86.36))
    return s


BUILD.update({51: q51, 52: q52, 53: q53, 54: q54, 55: q55})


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
