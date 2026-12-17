"""Generate the KiCad schematics for part 5 ("Circuit Diagram") of each question.

    python schematics/make_schematics.py          # all
    python schematics/make_schematics.py 2 9      # only Q1.2 and Q1.9

Writes schematics/kicad/q1_N.kicad_sch (open in KiCad 10) and the cropped
SVG render diagrams/schematics/q1_N.svg used by the book.  Each sheet is run
through KiCad ERC; unconnected pins are reported.
"""
import sys
from pathlib import Path

import kisch

HERE = Path(__file__).resolve().parent
KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)   # dark blue note colour (r, g, b)


def note(s, txt, at, **kw):
    s.text(txt, at, size=1.27, color=NOTE, italic=True, **kw)


# ---------------------------------------------------------------------------- Q1.1
def q1():
    s = kisch.Schematic("q1_1", "Q1.1 15 V across 1 kOhm")
    bt = s.part("Device:Battery", "BT1", "15V", (30.48, 50.8))
    r = s.part("Device:R", "R1", "1k 1/4W", (60.96, 50.8))
    s.wire(bt.pin("1"), (30.48, 38.1), (60.96, 38.1), r.pin("1"))
    s.wire(bt.pin("2"), (30.48, 63.5), (60.96, 63.5), r.pin("2"))
    s.gnd((30.48, 63.5)); s.dot((30.48, 63.5))
    s.label("+15V", (40.64, 38.1))
    note(s, "I = 15 V / 1 k = 15 mA", (66.04, 45.72))
    note(s, "P = V²/R = 225 mW", (66.04, 57.15))
    note(s, "(90 % of 1/4 W rating)", (66.04, 59.69))
    return s


# ---------------------------------------------------------------------------- Q1.2
def q2():
    s = kisch.Schematic("q1_2", "Q1.2 50 mOhm Kelvin shunt")
    v = s.part("Simulation_SPICE:VDC", "V1", "12V", (25.4, 55.88))
    ld = s.part("Simulation_SPICE:IDC", "I1", "LOAD 0-2A PWM", (55.88, 45.72))
    rs = s.part("Device:R_Shunt", "RS1", "50mΩ 1206 0.5W", (55.88, 60.96), ref_at=(43.18, 59.69),
                val_at=(43.18, 62.23), justify="right")
    s.wire(v.pin("1"), (25.4, 33.02), (55.88, 33.02), ld.pin("1"))
    s.wire(ld.pin("2"), rs.pin("1"))
    s.wire(rs.pin("4"), (55.88, 73.66), (25.4, 73.66), v.pin("2"))
    s.gnd((25.4, 73.66)); s.dot((25.4, 73.66))
    rf = s.part("Device:R", "R1", "100Ω", (76.2, 58.42), rot=90)
    cf = s.part("Device:C", "C1", "1nF C0G", (86.36, 60.96), ref_at=(88.9, 59.69), val_at=(88.9, 62.23))
    s.wire(rs.pin("2"), rf.pin("1"))
    s.wire(rf.pin("2"), (101.6, 58.42))
    s.wire((86.36, 58.42), cf.pin("1"))
    s.wire(rs.pin("3"), (101.6, 63.5))
    s.wire((86.36, 63.5), cf.pin("2"))
    s.dot((86.36, 58.42), (86.36, 63.5))
    s.label("AMP_IN+", (101.6, 58.42)); s.label("AMP_IN-", (101.6, 63.5))
    note(s, "Kelvin sense pair\nfrom pad inner edges", (60.96, 69.85))
    note(s, "ESL ≈ 2 nH", (40.64, 69.85))
    return s


# ---------------------------------------------------------------------------- Q1.3
def q3():
    s = kisch.Schematic("q1_3", "Q1.3 5k || 10k")
    v = s.part("Simulation_SPICE:VDC", "V1", "3.3V", (25.4, 50.8))
    r1 = s.part("Device:R", "R1", "5k", (50.8, 50.8))
    r2 = s.part("Device:R", "R2", "10k", (71.12, 50.8))
    s.wire(v.pin("1"), (25.4, 38.1), (71.12, 38.1), r2.pin("1"))
    s.wire((50.8, 38.1), r1.pin("1"))
    s.wire(v.pin("2"), (25.4, 63.5), (71.12, 63.5), r2.pin("2"))
    s.wire(r1.pin("2"), (50.8, 63.5))
    s.dot((50.8, 38.1), (50.8, 63.5), (25.4, 63.5)); s.gnd((25.4, 63.5))
    note(s, "I1 = 0.66 mA\nP1 = 2.18 mW", (53.34, 58.42))
    note(s, "I2 = 0.33 mA\nP2 = 1.09 mW", (73.66, 58.42))
    note(s, "R_eq = 5k || 10k = 10k/3 = 3.33 kΩ   I_total = 0.99 mA", (25.4, 72.39))
    return s


# ---------------------------------------------------------------------------- Q1.4
def q4():
    s = kisch.Schematic("q1_4", "Q1.4 trace IR drop")
    u = s.part("Simulation_SPICE:VDC", "U1", "REG 3.3V", (22.86, 50.8))
    rs = s.part("Device:R", "R1", "100mΩ", (40.64, 35.56), rot=90)
    ls = s.part("Device:L", "L1", "50nH", (55.88, 35.56), rot=90)
    c = s.part("Device:C", "C1", "10µF", (71.12, 50.8))
    i = s.part("Simulation_SPICE:IDC", "I1", "CHIP 0.1/1A", (86.36, 50.8))
    lr = s.part("Device:L", "L2", "50nH", (55.88, 66.04), rot=90)
    rr = s.part("Device:R", "R2", "100mΩ", (40.64, 66.04), rot=90)
    s.wire(u.pin("1"), (22.86, 35.56), rs.pin("1"))
    s.wire(rs.pin("2"), ls.pin("1"))
    s.wire(ls.pin("2"), (86.36, 35.56), i.pin("1"))
    s.wire((71.12, 35.56), c.pin("1"))
    s.wire(i.pin("2"), (86.36, 66.04), lr.pin("2"))
    s.wire((71.12, 66.04), c.pin("2"))
    s.wire(lr.pin("1"), rr.pin("2"))
    s.wire(rr.pin("1"), (22.86, 66.04), u.pin("2"))
    s.dot((71.12, 35.56), (71.12, 66.04), (22.86, 66.04)); s.gnd((22.86, 66.04))
    s.label("VDD_CHIP", (73.66, 35.56)); s.label("GND_CHIP", (73.66, 66.04))
    note(s, "supply trace: 0.5 mm x 100 mm, 1 oz Cu", (33.02, 29.21))
    note(s, "return trace: same geometry", (33.02, 74.93))
    return s


# ---------------------------------------------------------------------------- Q1.5
def q5():
    s = kisch.Schematic("q1_5", "Q1.5 DMM burden")
    v = s.part("Simulation_SPICE:VDC", "V1", "3.3V", (22.86, 50.8))
    m = s.part("Device:Ammeter_DC", "M1", "DMM mA range", (40.64, 38.1), rot=90, ref_at=(40.64, 31.75),
               val_at=(40.64, 45.72))
    c = s.part("Device:C", "C1", "47µF", (60.96, 50.8))
    i = s.part("Simulation_SPICE:IDC", "I1", "MCU", (76.2, 50.8))
    s.wire(v.pin("1"), (22.86, 38.1), m.pin("+"))
    s.wire(m.pin("-"), (76.2, 38.1), i.pin("1"))
    s.wire((60.96, 38.1), c.pin("1"))
    s.wire(v.pin("2"), (22.86, 63.5), (76.2, 63.5), i.pin("2"))
    s.wire(c.pin("2"), (60.96, 63.5))
    s.dot((60.96, 38.1), (60.96, 63.5), (22.86, 63.5)); s.gnd((22.86, 63.5))
    s.label("VBOARD", (63.5, 38.1))
    note(s, "R_burden ≈ 1.8 Ω (mA range), 0.01 Ω (10 A range)", (27.94, 27.94))
    note(s, "reset 5 mA / boot 400 mA / run 100 mA\nBOR threshold 2.7 V", (66.04, 72.39))
    return s


# ---------------------------------------------------------------------------- Q1.6 / Q1.7 / Q1.10 share a divider
def divider(s, vval, r1v, r2v, top=33.02, x=45.72):
    v = s.part("Simulation_SPICE:VDC", "V1", vval, (22.86, 55.88))
    r1 = s.part("Device:R", "R1", r1v, (x, 45.72))
    r2 = s.part("Device:R", "R2", r2v, (x, 66.04))
    s.wire(v.pin("1"), (22.86, top), (x, top), r1.pin("1"))
    s.wire(r1.pin("2"), r2.pin("1"))
    s.wire(v.pin("2"), (22.86, 78.74), (x, 78.74), r2.pin("2"))
    s.dot((22.86, 78.74)); s.gnd((22.86, 78.74))
    return v, r1, r2


def q6():
    s = kisch.Schematic("q1_6", "Q1.6 loaded divider")
    divider(s, "12V", "27k", "10k")
    sw = s.part("Switch:SW_SPST", "SW1", "LOAD ON", (60.96, 55.88), ref_at=(60.96, 50.8), val_at=(60.96, 60.96),
                justify="")
    rl = s.part("Device:R", "RL1", "10k", (76.2, 66.04))
    s.wire((45.72, 55.88), sw.pin("1")); s.wire(sw.pin("2"), (76.2, 55.88), rl.pin("1"))
    s.wire(rl.pin("2"), (76.2, 78.74), (45.72, 78.74))
    s.dot((45.72, 55.88), (45.72, 78.74))
    s.label("VOUT", (48.26, 55.88))
    note(s, "R_th = R1 || R2 = 7.3 kΩ\nunloaded VOUT = 3.24 V", (50.8, 38.1))
    return s


def q7():
    s = kisch.Schematic("q1_7", "Q1.7 divider as a supply")
    divider(s, "5V", "2.5Ω 2W", "4.85Ω 3W")
    i = s.part("Simulation_SPICE:IDC", "I1", "LOAD 0-100mA", (68.58, 66.04))
    s.wire((45.72, 55.88), (68.58, 55.88), i.pin("1"))
    s.wire(i.pin("2"), (68.58, 78.74), (45.72, 78.74))
    s.dot((45.72, 55.88), (45.72, 78.74))
    s.label("\"3.3V\"", (50.8, 55.88))
    note(s, "R_th = 1.65 Ω\nidle current 0.68 A = 3.4 W", (53.34, 38.1))
    return s


def q10():
    s = kisch.Schematic("q1_10", "Q1.10 meter loading")
    divider(s, "10V", "10M", "10M")
    m = s.part("Device:Voltmeter_DC", "M1", "DMM", (68.58, 66.04))
    rin = s.part("Device:R", "R3", "10M", (83.82, 66.04))
    cin = s.part("Device:C", "C1", "100pF", (96.52, 66.04))
    s.wire((45.72, 55.88), (96.52, 55.88), cin.pin("1"))
    s.wire((68.58, 55.88), m.pin("+")); s.wire((83.82, 55.88), rin.pin("1"))
    s.wire(cin.pin("2"), (96.52, 78.74), (45.72, 78.74))
    s.wire(m.pin("-"), (68.58, 78.74)); s.wire(rin.pin("2"), (83.82, 78.74))
    s.dot((45.72, 55.88), (68.58, 55.88), (83.82, 55.88), (45.72, 78.74), (68.58, 78.74), (83.82, 78.74))
    s.label("MID", (50.8, 55.88))
    s.box((62.23, 52.07), (109.22, 74.93), dashed=True)
    note(s, "DMM input model (R_in || C_in)", (63.5, 50.8))
    note(s, "true MID = 5.00 V\nwith DMM: 3.33 V", (50.8, 38.1))
    return s


# ---------------------------------------------------------------------------- Q1.8
def q8():
    s = kisch.Schematic("q1_8", "Q1.8 battery monitor")
    bt = s.part("Device:Battery", "BT1", "4S 16.8V", (22.86, 55.88))
    qp = s.part("Device:Q_PMOS", "Q1", "PMOS", (38.1, 30.48), rot=270, ref_at=(45.72, 24.13),
                val_at=(45.72, 26.67))
    r1 = s.part("Device:R", "R1", "1M", (53.34, 43.18))
    r2 = s.part("Device:R", "R2", "220k", (53.34, 63.5))
    c = s.part("Device:C", "C1", "100nF", (66.04, 63.5))
    s.wire(bt.pin("1"), (22.86, 33.02), qp.pin("S"))
    s.wire(qp.pin("D"), (53.34, 33.02), r1.pin("1"))
    s.wire(qp.pin("G"), (38.1, 22.86))
    s.label("EN", (38.1, 22.86), angle=90)
    s.wire(r1.pin("2"), r2.pin("1"))
    s.wire((53.34, 53.34), (76.2, 53.34)); s.wire((66.04, 53.34), c.pin("1"))
    s.wire(bt.pin("2"), (22.86, 76.2), (66.04, 76.2), c.pin("2"))
    s.wire(r2.pin("2"), (53.34, 76.2))
    s.dot((53.34, 53.34), (66.04, 53.34), (53.34, 76.2), (22.86, 76.2)); s.gnd((22.86, 76.2))
    s.label("ADC_IN", (76.2, 53.34))
    note(s, "16.8 V x 0.180 = 3.03 V\nR_th = 180 kΩ, τ = 18 ms\nI = 13.8 µA (only when EN)", (76.2, 64.77))
    return s


# ---------------------------------------------------------------------------- Q1.9
def q9():
    s = kisch.Schematic("q1_9", "Q1.9 buck feedback divider")
    v = s.part("Simulation_SPICE:VDC", "V1", "12V", (17.78, 50.8))
    hs = s.part("Device:Q_NMOS", "Q1", "HS", (38.1, 38.1), ref_at=(45.72, 36.83), val_at=(45.72, 39.37))
    ls = s.part("Device:Q_NMOS", "Q2", "LS", (38.1, 58.42), ref_at=(45.72, 57.15), val_at=(45.72, 59.69))
    l1 = s.part("Device:L", "L1", "4.7µH", (55.88, 48.26), rot=90)
    co = s.part("Device:C", "C1", "22µF", (68.58, 55.88))
    rl = s.part("Device:R", "RL1", "3.3Ω", (81.28, 55.88))
    rt = s.part("Device:R", "R1", "31.6k", (93.98, 55.88))
    rb = s.part("Device:R", "R2", "10.0k", (93.98, 71.12))
    s.wire(v.pin("1"), (17.78, 30.48), (40.64, 30.48), hs.pin("D"))
    s.wire(hs.pin("S"), ls.pin("D"))
    s.wire((40.64, 48.26), l1.pin("1"))
    s.wire(l1.pin("2"), (93.98, 48.26), rt.pin("1"))
    s.wire((68.58, 48.26), co.pin("1")); s.wire((81.28, 48.26), rl.pin("1"))
    s.wire(rt.pin("2"), rb.pin("1"))
    s.wire((93.98, 63.5), (101.6, 63.5))
    s.wire(v.pin("2"), (17.78, 81.28), (93.98, 81.28), rb.pin("2"))
    s.wire(ls.pin("S"), (40.64, 81.28)); s.wire(co.pin("2"), (68.58, 81.28)); s.wire(rl.pin("2"), (81.28, 81.28))
    s.dot((40.64, 48.26), (68.58, 48.26), (81.28, 48.26), (93.98, 63.5),
          (17.78, 81.28), (40.64, 81.28), (68.58, 81.28), (81.28, 81.28))
    s.gnd((17.78, 81.28))
    s.wire(hs.pin("G"), (27.94, 38.1)); s.wire(ls.pin("G"), (27.94, 58.42))
    s.label("HS_G", (27.94, 38.1), angle=180, justify="right bottom")
    s.label("LS_G", (27.94, 58.42), angle=180, justify="right bottom")
    s.label("SW", (43.18, 48.26)); s.label("VOUT", (83.82, 48.26)); s.label("FB", (101.6, 63.5))
    s.box((88.9, 50.8), (110.49, 77.47), dashed=True)
    note(s, "divider: place at FB pin,\nfar from SW node", (111.76, 69.85))
    s.box((104.14, 30.48), (124.46, 44.45))
    s.text("CONTROLLER\nV_REF = 0.8 V\n500 kHz PWM\n-> HS_G, LS_G\n<- FB", (105.41, 32.39), size=1.27, top=True)
    note(s, "VOUT = 0.8 V x (1 + 31.6k/10k) = 3.33 V", (50.8, 88.9))
    return s


BUILD = {1: q1, 2: q2, 3: q3, 4: q4, 5: q5, 6: q6, 7: q7, 8: q8, 9: q9, 10: q10}



# ---------------------------------------------------------------------------- Q1.11
def q11():
    s = kisch.Schematic("q1_11", "Q1.11 Thevenin equivalent of a divider")
    v = s.part("Simulation_SPICE:VDC", "V1", "30V", (22.86, 55.88))
    r1 = s.part("Device:R", "R1", "10k", (40.64, 45.72))
    r2 = s.part("Device:R", "R2", "10k", (40.64, 66.04))
    rl = s.part("Device:R", "RL1", "R_L", (55.88, 66.04))
    s.wire(v.pin("1"), (22.86, 33.02), (40.64, 33.02), r1.pin("1"))
    s.wire(r1.pin("2"), r2.pin("1"))
    s.wire((40.64, 55.88), (55.88, 55.88), rl.pin("1"))
    s.wire(v.pin("2"), (22.86, 78.74), (55.88, 78.74), rl.pin("2"))
    s.wire(r2.pin("2"), (40.64, 78.74))
    s.dot((40.64, 55.88), (40.64, 78.74), (22.86, 78.74)); s.gnd((22.86, 78.74))
    s.label("A", (45.72, 55.88))
    note(s, "actual circuit", (22.86, 27.94))
    s.text("=", (68.58, 58.42), size=5.0)
    v2 = s.part("Simulation_SPICE:VDC", "V2", "V_th = 15V", (83.82, 55.88))
    rt = s.part("Device:R", "R3", "R_th = 5k", (96.52, 45.72), rot=90)
    rl2 = s.part("Device:R", "RL2", "R_L", (111.76, 60.96))
    s.wire(v2.pin("1"), (83.82, 45.72), rt.pin("1"))
    s.wire(rt.pin("2"), (111.76, 45.72), rl2.pin("1"))
    s.wire(v2.pin("2"), (83.82, 78.74), (111.76, 78.74), rl2.pin("2"))
    s.dot((83.82, 78.74)); s.gnd((83.82, 78.74))
    s.label("A", (104.14, 45.72))
    note(s, "Thevenin equivalent", (83.82, 36.83))
    note(s, "V_th = 30 x 10k/(10k+10k) = 15 V     R_th = 10k || 10k = 5 kΩ", (22.86, 87.63))
    return s


# ---------------------------------------------------------------------------- Q1.12
def q12():
    s = kisch.Schematic("q1_12", "Q1.12 Li-ion cell DCIR model")
    v = s.part("Simulation_SPICE:VDC", "V1", "OCV 4.0V", (25.4, 55.88))
    r0 = s.part("Device:R", "R0", "60mΩ", (38.1, 40.64), rot=90)
    r1 = s.part("Device:R", "R1", "40mΩ", (55.88, 35.56), rot=90)
    c1 = s.part("Device:C", "C1", "25F", (55.88, 45.72), rot=90, ref_at=(55.88, 50.8), val_at=(55.88, 53.34))
    ld = s.part("Simulation_SPICE:IDC", "I1", "LOAD 2A / 10A pulse", (83.82, 55.88))
    s.wire(v.pin("1"), (25.4, 40.64), r0.pin("1"))
    s.wire(r0.pin("2"), (48.26, 40.64))
    s.wire((48.26, 35.56), (48.26, 45.72))
    s.wire((48.26, 35.56), r1.pin("1")); s.wire((48.26, 45.72), c1.pin("1"))
    s.wire(r1.pin("2"), (63.5, 35.56), (63.5, 45.72), c1.pin("2"))
    s.wire((63.5, 40.64), (83.82, 40.64), ld.pin("1"))
    s.wire(v.pin("2"), (25.4, 71.12), (83.82, 71.12), ld.pin("2"))
    s.dot((48.26, 40.64), (63.5, 40.64), (25.4, 71.12)); s.gnd((25.4, 71.12))
    s.label("CELL+", (71.12, 40.64))
    s.box((17.78, 27.94), (67.31, 64.77), dashed=True)
    note(s, "Li-ion cell model (OCV + R0 + R1||C1)", (17.78, 26.67))
    note(s, "DC: R_total = 100 mΩ\nτ = R1 x C1 = 1 s", (40.64, 60.96))
    return s


# ---------------------------------------------------------------------------- Q1.13
def q13():
    s = kisch.Schematic("q1_13", "Q1.13 Zener regulator")
    v = s.part("Simulation_SPICE:VDC", "V1", "15-20V", (22.86, 55.88))
    r = s.part("Device:R", "R1", "300Ω 2W", (40.64, 43.18), rot=90)
    dz = s.part("Device:D_Zener", "D1", "1N4733 5.1V", (55.88, 55.88), rot=270, ref_at=(62.23, 54.61),
                val_at=(68.58, 57.15))
    s.wire(v.pin("1"), (22.86, 43.18), r.pin("1"))
    s.wire(r.pin("2"), (55.88, 43.18), dz.pin("K"))
    s.wire((55.88, 43.18), (73.66, 43.18))
    s.wire(v.pin("2"), (22.86, 68.58), (55.88, 68.58), dz.pin("A"))
    s.dot((55.88, 43.18), (22.86, 68.58)); s.gnd((22.86, 68.58))
    s.label("VOUT", (73.66, 43.18))
    note(s, "R_dyn = 7 Ω at 50 mA", (58.42, 62.23))
    note(s, "I_Z = (V_in - 5.1 V)/300 Ω = 33 ... 50 mA", (22.86, 77.47))
    note(s, "small-signal: ΔV_out = ΔV_in x 7/(300+7)", (22.86, 80.01))
    return s


# ---------------------------------------------------------------------------- Q1.14
def q14():
    s = kisch.Schematic("q1_14", "Q1.14 Thevenin termination")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "0/3.3V 0.3ns edge", (22.86, 55.88))
    rs = s.part("Device:R", "R1", "10Ω (driver)", (38.1, 48.26), rot=90)
    tl = s.part("Simulation_SPICE:TLINE", "T1", "Z0=50Ω td=2ns", (55.88, 48.26), ref_at=(55.88, 41.91),
                val_at=(55.88, 44.45), justify="")
    rt = s.part("Device:R", "R2", "100Ω", (76.2, 38.1))
    rb = s.part("Device:R", "R3", "100Ω", (76.2, 58.42))
    s.part("power:+3V3", "#PWR02", "+3V3", (76.2, 30.48), ref_at=(76.2, 24.0), val_at=(76.2, 25.4),
           hide_ref=True, justify="")
    s.wire(v.pin("1"), (22.86, 48.26), rs.pin("1"))
    s.wire(rs.pin("2"), tl.pin("1"))
    s.wire(tl.pin("3"), (86.36, 48.26))
    s.wire((76.2, 30.48), rt.pin("1")); s.wire(rt.pin("2"), (76.2, 48.26), rb.pin("1"))
    s.wire(tl.pin("2"), (tl.pin("2")[0], 66.04)); s.wire(tl.pin("4"), (tl.pin("4")[0], 66.04))
    s.wire(v.pin("2"), (22.86, 66.04), (76.2, 66.04), rb.pin("2"))
    s.dot((76.2, 48.26), (tl.pin("2")[0], 66.04), (tl.pin("4")[0], 66.04), (22.86, 66.04)); s.gnd((22.86, 66.04))
    s.label("RX", (86.36, 48.26))
    note(s, "Thevenin: R2 || R3 = 50 Ω = Z0\nto V_th = 1.65 V", (88.9, 58.42))
    note(s, "idle: 16.5 mA through R2+R3 (54 mW per line)", (22.86, 74.93))
    return s


# ---------------------------------------------------------------------------- Q1.15
def q15():
    s = kisch.Schematic("q1_15", "Q1.15 measuring a Thevenin equivalent")
    v = s.part("Simulation_SPICE:VDC", "V1", "4V", (22.86, 55.88))
    ra = s.part("Device:R", "R1", "2k", (40.64, 45.72))
    rb = s.part("Device:R", "R2", "2k", (40.64, 66.04))
    m = s.part("Device:Voltmeter_DC", "M1", "DMM", (66.04, 66.04))
    s1 = s.part("Switch:SW_SPST", "SW1", "", (81.28, 53.34), rot=90, ref_at=(83.82, 53.34), hide_val=True)
    rl1 = s.part("Device:R", "RL1", "10k", (81.28, 66.04))
    s2 = s.part("Switch:SW_SPST", "SW2", "", (99.06, 53.34), rot=90, ref_at=(101.6, 53.34), hide_val=True)
    rl2 = s.part("Device:R", "RL2", "1k", (99.06, 66.04))
    s.wire(v.pin("1"), (22.86, 33.02), (40.64, 33.02), ra.pin("1"))
    s.wire(ra.pin("2"), rb.pin("1"))
    s.wire((40.64, 55.88), (60.96, 55.88), (60.96, 48.26), (99.06, 48.26))
    s.wire((60.96, 55.88), (66.04, 55.88), m.pin("+"))
    for sw, rl in ((s1, rl1), (s2, rl2)):
        top, bot = sorted([sw.pin("1"), sw.pin("2")], key=lambda p: p[1])
        s.wire((top[0], 48.26), top); s.wire(bot, rl.pin("1"))
    s.wire(v.pin("2"), (22.86, 78.74), (99.06, 78.74), rl2.pin("2"))
    s.wire(rb.pin("2"), (40.64, 78.74)); s.wire(m.pin("-"), (66.04, 78.74)); s.wire(rl1.pin("2"), (81.28, 78.74))
    s.dot((40.64, 55.88), (60.96, 55.88), (81.28, 48.26), (40.64, 78.74), (66.04, 78.74), (81.28, 78.74),
          (22.86, 78.74))
    s.gnd((22.86, 78.74))
    s.label("OUT", (45.72, 55.88))
    s.box((15.24, 27.94), (53.34, 72.39), dashed=True)
    note(s, "unknown source (black box)", (15.24, 26.67))
    note(s, "R_th = R_L x (V_oc / V_L - 1)", (60.96, 87.63))
    return s


BUILD.update({11: q11, 12: q12, 13: q13, 14: q14, 15: q15})


# ---------------------------------------------------------------------------- Q1.16
def q16():
    s = kisch.Schematic("q1_16", "Q1.16 mains peak vs rms")
    v = s.part("Simulation_SPICE:VSIN", "V1", "230Vrms 50Hz", (22.86, 55.88))
    fu = s.part("Device:Fuse", "F1", "1A", (33.02, 40.64), rot=90)
    d = s.part("Device:D", "D1", "1N4007", (45.72, 40.64), rot=180, ref_at=(45.72, 36.83), val_at=(45.72, 45.72))
    c = s.part("Device:C_Polarized", "C1", "47µF 400V", (60.96, 50.8))
    rl = s.part("Device:R", "R1", "10k", (73.66, 50.8))
    s.wire(v.pin("1"), (22.86, 40.64), fu.pin("1"))
    s.wire(fu.pin("2"), d.pin("A"))
    s.wire(d.pin("K"), (73.66, 40.64), rl.pin("1"))
    s.wire((60.96, 40.64), c.pin("1"))
    s.wire(v.pin("2"), (22.86, 63.5), (73.66, 63.5), rl.pin("2"))
    s.wire(c.pin("2"), (60.96, 63.5))
    s.dot((60.96, 40.64), (60.96, 63.5), (22.86, 63.5)); s.gnd((22.86, 63.5))
    s.label("DC_BUS", (63.5, 40.64))
    note(s, "peak = 230 V x √2 = 325 V\n+10 % mains: 358 V -> use a 400 V capacitor", (27.94, 72.39))
    return s


# ---------------------------------------------------------------------------- Q1.17
def q17():
    s = kisch.Schematic("q1_17", "Q1.17 LDO PSRR")
    v = s.part("Simulation_SPICE:VDC", "V1", "5V + ripple", (22.86, 55.88), ref_at=(19.05, 54.61), val_at=(19.05, 57.15), justify="right")
    u = s.part("Regulator_Linear:AMS1117-3.3", "U1", "AMS1117-3.3", (50.8, 45.72), ref_at=(50.8, 37.47),
               val_at=(50.8, 39.37), justify="")
    ci = s.part("Device:C", "C1", "10µF", (35.56, 55.88))
    co = s.part("Device:C", "C2", "22µF", (66.04, 55.88))
    rl = s.part("Device:R", "R1", "33Ω", (78.74, 55.88))
    s.wire(v.pin("1"), (22.86, 45.72), u.pin("VI"))
    s.wire((35.56, 45.72), ci.pin("1"))
    s.wire(u.pin("VO"), (78.74, 45.72), rl.pin("1"))
    s.wire((66.04, 45.72), co.pin("1"))
    s.wire(u.pin("GND"), (50.8, 66.04))
    s.wire(v.pin("2"), (22.86, 66.04), (78.74, 66.04), rl.pin("2"))
    s.wire(ci.pin("2"), (35.56, 66.04)); s.wire(co.pin("2"), (66.04, 66.04))
    s.dot((35.56, 45.72), (66.04, 45.72), (35.56, 66.04), (50.8, 66.04), (66.04, 66.04), (22.86, 66.04))
    s.gnd((22.86, 66.04))
    s.label("VIN", (27.94, 45.72)); s.label("3V3", (71.12, 45.72))
    note(s, "VIN: 200 mV p-p @ 100 Hz + 50 mV p-p @ 1 MHz\nPSRR 60 dB @ 100 Hz, 20 dB @ 1 MHz", (22.86, 74.93))
    return s


# ---------------------------------------------------------------------------- Q1.18
def q18():
    s = kisch.Schematic("q1_18", "Q1.18 generator 50 ohm output")
    v = s.part("Simulation_SPICE:VSIN", "V1", "1.26Vpp 1MHz", (22.86, 55.88), ref_at=(26.67, 59.69), val_at=(26.67, 62.23))
    rs = s.part("Device:R", "R1", "50Ω", (35.56, 48.26), rot=90)
    sw = s.part("Switch:SW_SPST", "SW1", "", (53.34, 53.34), rot=90, ref_at=(55.88, 53.34), hide_val=True)
    rt = s.part("Device:R", "R2", "50Ω", (53.34, 66.04))
    rsc = s.part("Device:R", "R3", "1M", (71.12, 58.42))
    csc = s.part("Device:C", "C1", "15pF", (81.28, 58.42))
    s.wire(v.pin("1"), (22.86, 48.26), rs.pin("1"))
    s.wire(rs.pin("2"), (81.28, 48.26), csc.pin("1"))
    top, bot = sorted([sw.pin("1"), sw.pin("2")], key=lambda p: p[1])
    s.wire((53.34, 48.26), top); s.wire(bot, rt.pin("1"))
    s.wire((71.12, 48.26), rsc.pin("1"))
    s.wire(v.pin("2"), (22.86, 76.2), (81.28, 76.2), csc.pin("2"))
    s.wire(rt.pin("2"), (53.34, 76.2)); s.wire(rsc.pin("2"), (71.12, 76.2))
    s.dot((53.34, 48.26), (71.12, 48.26), (53.34, 76.2), (71.12, 76.2), (22.86, 76.2)); s.gnd((22.86, 76.2))
    s.box((15.24, 41.91), (43.18, 71.12), dashed=True)
    note(s, "function generator (50 Ω out)", (15.24, 40.64))
    s.box((66.04, 43.18), (91.44, 71.12), dashed=True)
    note(s, "scope input 1 MΩ || 15 pF", (66.04, 41.91))
    note(s, "50 Ω\nterminator", (45.72, 82.55))
    return s


# ---------------------------------------------------------------------------- Q1.19
def q19():
    s = kisch.Schematic("q1_19", "Q1.19 rise time vs bandwidth")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "3.3V 10MHz tr=1ns", (22.86, 55.88), ref_at=(19.05, 54.61), val_at=(19.05, 57.15), justify="right")
    s.wire(v.pin("1"), (22.86, 38.1))
    rows = [(38.1, "R1", "C1", "3.2pF", "BW_1GHz"), (55.88, "R2", "C2", "9.1pF", "BW_350MHz"),
            (73.66, "R3", "C3", "31.8pF", "BW_100MHz")]
    for y, rn, cn, cv, lab in rows:
        r = s.part("Device:R", rn, "50Ω", (40.64, y), rot=90)
        c = s.part("Device:C", cn, cv, (55.88, y + 5.08))
        s.wire((30.48, y), r.pin("1")); s.wire(r.pin("2"), (66.04, y)); s.wire((55.88, y), c.pin("1"))
        s.wire(c.pin("2"), (55.88, y + 11.43)); s.gnd((55.88, y + 11.43))
        s.dot((55.88, y)); s.label(lab, (66.04, y))
    s.wire((22.86, 38.1), (30.48, 38.1)); s.wire((30.48, 38.1), (30.48, 73.66))
    s.dot((30.48, 38.1), (30.48, 55.88))
    s.wire(v.pin("2"), (22.86, 63.5)); s.gnd((22.86, 63.5))
    note(s, "BW = 1/(2π x 50 Ω x C)     t_r(10-90 %) = 0.35/BW", (22.86, 95.25))
    return s


# ---------------------------------------------------------------------------- Q1.20
def q20():
    s = kisch.Schematic("q1_20", "Q1.20 logic levels")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "0/3.3V LVCMOS", (22.86, 55.88))
    r = s.part("Device:R", "R1", "33Ω", (35.56, 45.72), rot=90)
    l = s.part("Device:L", "L1", "20nH trace", (50.8, 45.72), rot=90)
    c = s.part("Device:C", "C1", "15pF", (63.5, 55.88))
    s.wire(v.pin("1"), (22.86, 45.72), r.pin("1"))
    s.wire(r.pin("2"), l.pin("1"))
    s.wire(l.pin("2"), (73.66, 45.72)); s.wire((63.5, 45.72), c.pin("1"))
    s.wire(v.pin("2"), (22.86, 66.04), (63.5, 66.04), c.pin("2"))
    s.dot((63.5, 45.72), (22.86, 66.04)); s.gnd((22.86, 66.04))
    s.label("RX", (73.66, 45.72))
    s.box((15.24, 38.1), (41.91, 62.23), dashed=True)
    note(s, "driver (R_out + series R)", (15.24, 36.83))
    note(s, "LVCMOS 3.3 V: V_IL 0.8 V, V_IH 2.0 V\n74HC @ 5 V:   V_IH 3.5 V (!)", (45.72, 74.93))
    return s


BUILD.update({16: q16, 17: q17, 18: q18, 19: q19, 20: q20})


# ---------------------------------------------------------------------------- Q1.21
def q21():
    s = kisch.Schematic("q1_21", "Q1.21 RC with a divider (Exercise 1.17)")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "0/10V step", (22.86, 55.88))
    r1 = s.part("Device:R", "R1", "10k", (45.72, 45.72))
    r2 = s.part("Device:R", "R2", "10k", (45.72, 66.04))
    c = s.part("Device:C", "C1", "0.1µF", (60.96, 66.04))
    s.wire(v.pin("1"), (22.86, 33.02), (45.72, 33.02), r1.pin("1"))
    s.wire(r1.pin("2"), r2.pin("1"))
    s.wire((45.72, 55.88), (71.12, 55.88)); s.wire((60.96, 55.88), c.pin("1"))
    s.wire(v.pin("2"), (22.86, 78.74), (60.96, 78.74), c.pin("2"))
    s.wire(r2.pin("2"), (45.72, 78.74))
    s.dot((45.72, 55.88), (60.96, 55.88), (45.72, 78.74), (22.86, 78.74)); s.gnd((22.86, 78.74))
    s.label("VC", (71.12, 55.88))
    note(s, "Thevenin seen by C1: 5 V behind 10k || 10k = 5 kΩ\nτ = 5 kΩ x 0.1 µF = 0.5 ms", (50.8, 38.1))
    return s


# ---------------------------------------------------------------------------- Q1.22
def q22():
    s = kisch.Schematic("q1_22", "Q1.22 hot-plug inrush")
    v = s.part("Simulation_SPICE:VDC", "V1", "12V PSU", (22.86, 55.88))
    sw = s.part("Switch:SW_SPST", "SW1", "hot-plug", (35.56, 45.72), ref_at=(35.56, 41.91), val_at=(35.56, 49.53),
                justify="")
    r = s.part("Device:R", "R1", "0.2Ω cable+ESR", (53.34, 45.72), rot=90)
    c = s.part("Device:C_Polarized", "C1", "220µF 25V", (71.12, 55.88))
    s.wire(v.pin("1"), (22.86, 45.72), sw.pin("1"))
    s.wire(sw.pin("2"), r.pin("1"))
    s.wire(r.pin("2"), (81.28, 45.72)); s.wire((71.12, 45.72), c.pin("1"))
    s.wire(v.pin("2"), (22.86, 66.04), (71.12, 66.04), c.pin("2"))
    s.dot((71.12, 45.72), (22.86, 66.04)); s.gnd((22.86, 66.04))
    s.label("VBUS", (81.28, 45.72))
    note(s, "hard plug: I_peak = 12 V / 0.2 Ω = 60 A, τ = 44 µs\nsoft-start (5 ms ramp): I = C dV/dt = 0.53 A", (22.86, 74.93))
    return s


# ---------------------------------------------------------------------------- Q1.23
def q23():
    s = kisch.Schematic("q1_23", "Q1.23 RC delay into a Schmitt buffer")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "0/3.3V 50µs", (22.86, 55.88))
    r = s.part("Device:R", "R1", "15k", (35.56, 45.72), rot=90)
    c = s.part("Device:C", "C1", "1nF C0G", (45.72, 55.88))
    u = s.part("74xGxx:74LVC1G17", "U1", "74LVC1G17", (68.58, 45.72), ref_at=(76.2, 36.83), val_at=(76.2, 39.37))
    s.wire(v.pin("1"), (22.86, 45.72), r.pin("1"))
    s.wire(r.pin("2"), u.pin("2")); s.wire((45.72, 45.72), c.pin("1"))
    s.wire(u.pin("4"), (86.36, 45.72))
    s.part("power:+3V3", "#PWR02", "+3V3", (63.5, 30.48), ref_at=(63.5, 25.0), val_at=(63.5, 26.67),
           hide_ref=True, justify="")
    s.wire((63.5, 30.48), u.pin("VCC"))
    s.wire(u.pin("GND"), (63.5, 66.04))
    s.wire(v.pin("2"), (22.86, 66.04), (63.5, 66.04)); s.wire(c.pin("2"), (45.72, 66.04))
    s.dot((45.72, 45.72), (45.72, 66.04), (22.86, 66.04)); s.gnd((22.86, 66.04))
    s.label("RC", (48.26, 45.72)); s.label("OUT", (86.36, 45.72))
    note(s, "τ = 15 kΩ x 1 nF = 15 µs\nV_T+ ≈ 1.8 V, V_T- ≈ 1.1 V at 3.3 V", (22.86, 74.93))
    return s


# ---------------------------------------------------------------------------- Q1.24
def q24():
    s = kisch.Schematic("q1_24", "Q1.24 decoupling capacitor")
    v = s.part("Simulation_SPICE:VDC", "U1", "REG 3.3V", (22.86, 55.88))
    lp = s.part("Device:L", "L1", "10nH plane+vias", (40.64, 45.72), rot=90)
    lm = s.part("Device:L", "L2", "1nH", (60.96, 53.34))
    cd = s.part("Device:C", "C1", "100nF", (60.96, 63.5))
    i = s.part("Simulation_SPICE:IDC", "I1", "CHIP 0.2A burst", (78.74, 58.42))
    s.wire(v.pin("1"), (22.86, 45.72), lp.pin("1"))
    s.wire(lp.pin("2"), (78.74, 45.72), i.pin("1"))
    s.wire((60.96, 45.72), lm.pin("1")); s.wire(lm.pin("2"), cd.pin("1"))
    s.wire(v.pin("2"), (22.86, 73.66), (78.74, 73.66), i.pin("2"))
    s.wire(cd.pin("2"), (60.96, 73.66))
    s.dot((60.96, 45.72), (60.96, 73.66), (22.86, 73.66)); s.gnd((22.86, 73.66))
    s.label("VDD_CHIP", (66.04, 45.72))
    s.box((55.88, 48.26), (73.66, 69.85), dashed=True)
    note(s, "0402 decap = C + ESL (mount) + ESR", (50.8, 79.25))
    note(s, "C ≥ I x Δt / ΔV = 0.2 A x 20 ns / 50 mV = 80 nF", (22.86, 83.82))
    return s


# ---------------------------------------------------------------------------- Q1.25
def q25():
    s = kisch.Schematic("q1_25", "Q1.25 bleeder resistor")
    c = s.part("Device:C_Polarized", "C1", "47µF 400V", (35.56, 55.88))
    r1 = s.part("Device:R", "R1", "110k 1206", (55.88, 48.26))
    r2 = s.part("Device:R", "R2", "110k 1206", (55.88, 63.5))
    s.wire((25.4, 40.64), (55.88, 40.64), r1.pin("1")); s.wire((35.56, 40.64), c.pin("1"))
    s.wire(r1.pin("2"), r2.pin("1"))
    s.wire(r2.pin("2"), (55.88, 71.12), (25.4, 71.12)); s.wire(c.pin("2"), (35.56, 71.12))
    s.dot((35.56, 40.64), (35.56, 71.12)); s.gnd((35.56, 71.12))
    s.label("DC_BUS (325 V)", (25.4, 40.64), angle=180, justify="right bottom")
    s.label("from rectifier", (25.4, 71.12), angle=180, justify="right bottom")
    note(s, "2 x 110k in series = 220 kΩ\neach sees 163 V (1206 rating 200 V)\nτ = 220k x 47 µF = 10.3 s", (60.96, 59.69))
    note(s, "stored energy ½CV² = 2.5 J", (25.4, 81.28))
    return s


BUILD.update({21: q21, 22: q22, 23: q23, 24: q24, 25: q25})


# ---------------------------------------------------------------------------- Q1.26
def q26():
    s = kisch.Schematic("q1_26", "Q1.26 RC differentiator")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "5V step 5-20ns", (22.86, 55.88))
    c = s.part("Device:C", "C1", "1pF", (38.1, 45.72), rot=90)
    r = s.part("Device:R", "R1", "50Ω", (50.8, 55.88))
    s.wire(v.pin("1"), (22.86, 45.72), c.pin("1"))
    s.wire(c.pin("2"), (60.96, 45.72)); s.wire((50.8, 45.72), r.pin("1"))
    s.wire(v.pin("2"), (22.86, 66.04), (50.8, 66.04), r.pin("2"))
    s.dot((50.8, 45.72), (22.86, 66.04)); s.gnd((22.86, 66.04))
    s.label("VOUT", (60.96, 45.72))
    note(s, "RC = 50 ps  ->  V_out ≈ RC x dV_in/dt\n1 V/ns -> 50 mV  (valid while RC ≪ t_rise)", (22.86, 74.93))
    return s


# ---------------------------------------------------------------------------- Q1.27
def q27():
    s = kisch.Schematic("q1_27", "Q1.27 PWM DAC (RC integrator)")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "3.3V 10kHz D=50%", (22.86, 55.88))
    r = s.part("Device:R", "R1", "10k", (38.1, 45.72), rot=90)
    c = s.part("Device:C", "C1", "1µF", (50.8, 55.88))
    s.wire(v.pin("1"), (22.86, 45.72), r.pin("1"))
    s.wire(r.pin("2"), (63.5, 45.72)); s.wire((50.8, 45.72), c.pin("1"))
    s.wire(v.pin("2"), (22.86, 66.04), (50.8, 66.04), c.pin("2"))
    s.dot((50.8, 45.72), (22.86, 66.04)); s.gnd((22.86, 66.04))
    s.label("VDAC", (63.5, 45.72))
    note(s, "τ = 10 ms ≫ T = 0.1 ms\nV_DAC = D x 3.3 V\nripple ≈ V D(1-D) T/τ = 8 mV p-p", (22.86, 74.93))
    return s


# ---------------------------------------------------------------------------- Q1.28
def q28():
    s = kisch.Schematic("q1_28", "Q1.28 soft-start ramp")
    s.part("power:+3V3", "#PWR02", "+3V3", (25.4, 33.02), ref_at=(25.4, 27.5), val_at=(25.4, 29.21),
           hide_ref=True, justify="")
    i = s.part("Simulation_SPICE:IDC", "I1", "2µA (SS pin)", (25.4, 43.18))
    c1 = s.part("Device:C", "C1", "10nF", (25.4, 60.96))
    s.wire((25.4, 33.02), i.pin("1")); s.wire(i.pin("2"), c1.pin("1"))
    s.wire((25.4, 53.34), (35.56, 53.34)); s.label("SS", (35.56, 53.34))
    s.wire(c1.pin("2"), (25.4, 71.12)); s.gnd((25.4, 71.12)); s.dot((25.4, 53.34))
    v = s.part("Simulation_SPICE:VDC", "V1", "3V", (55.88, 55.88))
    r = s.part("Device:R", "R1", "1.5M", (68.58, 45.72), rot=90)
    c2 = s.part("Device:C", "C2", "10nF", (81.28, 55.88))
    s.wire(v.pin("1"), (55.88, 45.72), r.pin("1")); s.wire(r.pin("2"), (91.44, 45.72)); s.wire((81.28, 45.72), c2.pin("1"))
    s.wire(v.pin("2"), (55.88, 66.04), (81.28, 66.04), c2.pin("2"))
    s.dot((81.28, 45.72), (55.88, 66.04)); s.gnd((55.88, 66.04))
    s.label("RC", (91.44, 45.72))
    note(s, "current source: V = (I/C) t = 0.2 V/ms (linear)", (17.78, 81.28))
    note(s, "RC (same 2 µA at t = 0): curves, τ = 15 ms", (17.78, 83.82))
    return s


# ---------------------------------------------------------------------------- Q1.29
def q29():
    s = kisch.Schematic("q1_29", "Q1.29 crosstalk")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "3.3V 1ns edge", (22.86, 50.8))
    s.wire(v.pin("1"), (22.86, 38.1), (83.82, 38.1))
    s.label("AGGRESSOR", (83.82, 38.1))
    cc = s.part("Device:C", "C1", "0.5pF coupling", (50.8, 45.72), ref_at=(53.34, 44.45), val_at=(53.34, 46.99))
    s.wire((50.8, 38.1), cc.pin("1"))
    rv = s.part("Device:R", "R1", "10k (or 50Ω)", (50.8, 63.5))
    cv = s.part("Device:C", "C2", "5pF", (73.66, 63.5))
    s.wire(cc.pin("2"), rv.pin("1")); s.wire((50.8, 53.34), (83.82, 53.34)); s.wire((73.66, 53.34), cv.pin("1"))
    s.label("VICTIM", (83.82, 53.34))
    s.wire(v.pin("2"), (22.86, 73.66), (73.66, 73.66), cv.pin("2")); s.wire(rv.pin("2"), (50.8, 73.66))
    s.dot((50.8, 38.1), (50.8, 53.34), (73.66, 53.34), (50.8, 73.66), (22.86, 73.66)); s.gnd((22.86, 73.66))
    note(s, "high-Z victim: spike ≈ 3.3 V x 0.5/5.5 = 0.3 V\n50 Ω victim: R C_c dV/dt = 82 mV", (22.86, 83.82))
    return s


# ---------------------------------------------------------------------------- Q1.30
def q30():
    s = kisch.Schematic("q1_30", "Q1.30 broken probe connection")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "5V 1kHz", (22.86, 55.88))
    cb = s.part("Device:C", "C1", "~2pF broken tip", (40.64, 45.72), rot=90)
    rs = s.part("Device:R", "R1", "1M", (60.96, 55.88))
    cs = s.part("Device:C", "C2", "15pF", (71.12, 55.88))
    s.wire(v.pin("1"), (22.86, 45.72), cb.pin("1"))
    s.wire(cb.pin("2"), (71.12, 45.72), cs.pin("1")); s.wire((60.96, 45.72), rs.pin("1"))
    s.wire(v.pin("2"), (22.86, 66.04), (71.12, 66.04), cs.pin("2")); s.wire(rs.pin("2"), (60.96, 66.04))
    s.dot((60.96, 45.72), (60.96, 66.04), (22.86, 66.04)); s.gnd((22.86, 66.04))
    s.box((55.88, 40.64), (81.28, 69.85), dashed=True)
    note(s, "scope input 1 MΩ || 15 pF", (55.88, 39.37))
    note(s, "τ = 1 MΩ x 17 pF = 17 µs: spikes, not a square wave", (22.86, 76.2))
    return s


BUILD.update({26: q26, 27: q27, 28: q28, 29: q29, 30: q30})


# ---------------------------------------------------------------------------- Q1.31
def q31():
    s = kisch.Schematic("q1_31", "Q1.31 inductor pulse test")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "+5V 5µs / -5V", (22.86, 55.88))
    rs = s.part("Device:R", "R1", "0.05Ω shunt", (38.1, 45.72), rot=90)
    l = s.part("Device:L", "L1", "10µH DUT", (55.88, 55.88))
    s.wire(v.pin("1"), (22.86, 45.72), rs.pin("1"))
    s.wire(rs.pin("2"), (55.88, 45.72), l.pin("1"))
    s.wire(v.pin("2"), (22.86, 66.04), (55.88, 66.04), l.pin("2"))
    s.dot((22.86, 66.04)); s.gnd((22.86, 66.04))
    s.label("I_SENSE", (45.72, 45.72))
    note(s, "slope dI/dt = V/L -> L = V·Δt/ΔI\nslope jumps when the core saturates", (22.86, 74.93))
    return s


# ---------------------------------------------------------------------------- Q1.32
def q32():
    s = kisch.Schematic("q1_32", "Q1.32 synchronous buck")
    v = s.part("Simulation_SPICE:VDC", "V1", "12V", (17.78, 50.8))
    hs = s.part("Device:Q_NMOS", "Q1", "HS", (38.1, 38.1), ref_at=(45.72, 36.83), val_at=(45.72, 39.37))
    ls = s.part("Device:Q_NMOS", "Q2", "LS", (38.1, 58.42), ref_at=(45.72, 57.15), val_at=(45.72, 59.69))
    l1 = s.part("Device:L", "L1", "22µH", (55.88, 48.26), rot=90)
    co = s.part("Device:C", "C1", "47µF", (71.12, 55.88))
    rl = s.part("Device:R", "R1", "3Ω", (83.82, 55.88))
    s.wire(v.pin("1"), (17.78, 30.48), (40.64, 30.48), hs.pin("D"))
    s.wire(hs.pin("S"), ls.pin("D"))
    s.wire((40.64, 48.26), l1.pin("1"))
    s.wire(l1.pin("2"), (83.82, 48.26), rl.pin("1")); s.wire((71.12, 48.26), co.pin("1"))
    s.wire(v.pin("2"), (17.78, 71.12), (83.82, 71.12), rl.pin("2"))
    s.wire(ls.pin("S"), (40.64, 71.12)); s.wire(co.pin("2"), (71.12, 71.12))
    s.dot((40.64, 48.26), (71.12, 48.26), (17.78, 71.12), (40.64, 71.12), (71.12, 71.12)); s.gnd((17.78, 71.12))
    s.wire(hs.pin("G"), (27.94, 38.1)); s.wire(ls.pin("G"), (27.94, 58.42))
    s.label("HS_G", (27.94, 38.1), angle=180, justify="right bottom")
    s.label("LS_G", (27.94, 58.42), angle=180, justify="right bottom")
    s.label("SW", (43.18, 48.26)); s.label("VOUT", (73.66, 48.26))
    note(s, "HS/LS: 50 % at 200 kHz, complementary\nV_OUT = D x V_IN = 6 V", (50.8, 80.01))
    return s


# ---------------------------------------------------------------------------- Q1.33
def q33():
    s = kisch.Schematic("q1_33", "Q1.33 mains transformer")
    v = s.part("Simulation_SPICE:VSIN", "V1", "230Vrms 50Hz", (22.86, 55.88))
    fu = s.part("Device:Fuse", "F1", "200mA", (33.02, 45.72), rot=90, ref_at=(33.02, 41.91), val_at=(33.02, 49.53))
    t = s.part("Device:Transformer_1P_1S", "T1", "230V:12V", (55.88, 55.88), ref_at=(55.88, 44.45), val_at=(55.88, 46.99),
               justify="")
    rl = s.part("Device:R", "R1", "12Ω", (76.2, 55.88))
    s.wire(v.pin("1"), (22.86, 45.72), fu.pin("1"))
    s.wire(fu.pin("2"), (45.72, 45.72), t.pin("1"))
    s.wire(t.pin("2"), (45.72, 66.04), (22.86, 66.04), v.pin("2"))
    s.wire(t.pin("4"), (66.04, 45.72), (76.2, 45.72), rl.pin("1"))
    s.wire(t.pin("3"), (66.04, 66.04), (76.2, 66.04), rl.pin("2"))
    s.label("12VAC_A", (68.58, 45.72)); s.label("12VAC_B", (68.58, 66.04))
    s.gnd((22.86, 66.04)); s.dot((22.86, 66.04))
    note(s, "n = 230/12 = 19.2 : V / n, I x n, Z x n²\n12 Ω on the secondary looks like 4.4 kΩ\nfrom the primary; isolation between windings", (22.86, 76.2))
    return s


# ---------------------------------------------------------------------------- Q1.34
def q34():
    s = kisch.Schematic("q1_34", "Q1.34 ferrite bead + decoupling")
    v = s.part("Simulation_SPICE:VDC", "U1", "REG 3.3V", (22.86, 55.88))
    fb = s.part("Device:FerriteBead", "FB1", "600Ω@100MHz", (38.1, 45.72), rot=90)
    c1 = s.part("Device:C", "C1", "10µF X7R", (55.88, 55.88))
    rd = s.part("Device:R", "R1", "0.33Ω", (71.12, 50.8))
    cd = s.part("Device:C_Polarized", "C2", "47µF", (71.12, 60.96))
    i = s.part("Simulation_SPICE:IDC", "I1", "LOAD 0.1/0.5A", (88.9, 55.88))
    s.wire(v.pin("1"), (22.86, 45.72), fb.pin("1"))
    s.wire(fb.pin("2"), (88.9, 45.72), i.pin("1")); s.wire((55.88, 45.72), c1.pin("1")); s.wire((71.12, 45.72), rd.pin("1"))
    s.wire(rd.pin("2"), cd.pin("1"))
    s.wire(v.pin("2"), (22.86, 71.12), (88.9, 71.12), i.pin("2"))
    s.wire(c1.pin("2"), (55.88, 71.12)); s.wire(cd.pin("2"), (71.12, 71.12))
    s.dot((55.88, 45.72), (71.12, 45.72), (55.88, 71.12), (71.12, 71.12), (22.86, 71.12)); s.gnd((22.86, 71.12))
    s.label("VDD_FILT", (78.74, 45.72))
    s.box((66.04, 43.18), (80.01, 68.58), dashed=True)
    note(s, "damping leg: R_d ≈ √(L/C) = 0.32 Ω", (60.96, 78.74))
    note(s, "bead ≈ 1 µH below 1 MHz:\nf_0 = 1/(2π√(LC)) = 50 kHz", (22.86, 80.01))
    return s


# ---------------------------------------------------------------------------- Q1.35
def q35():
    s = kisch.Schematic("q1_35", "Q1.35 synchronous boost")
    v = s.part("Simulation_SPICE:VDC", "V1", "5V", (17.78, 55.88))
    l1 = s.part("Device:L", "L1", "22µH", (30.48, 45.72), rot=90)
    ls = s.part("Device:Q_NMOS", "Q1", "LS", (38.1, 58.42), ref_at=(45.72, 57.15), val_at=(45.72, 59.69))
    hs = s.part("Device:Q_NMOS", "Q2", "HS", (53.34, 43.18), rot=270, ref_at=(58.42, 35.56), val_at=(58.42, 38.1))
    co = s.part("Device:C", "C1", "47µF", (71.12, 55.88))
    rl = s.part("Device:R", "R1", "20Ω", (83.82, 55.88))
    s.wire(v.pin("1"), (17.78, 45.72), l1.pin("1"))
    s.wire(l1.pin("2"), (40.64, 45.72), ls.pin("D"))
    s.wire((40.64, 45.72), hs.pin("S"))
    s.wire(hs.pin("D"), (83.82, 45.72), rl.pin("1")); s.wire((71.12, 45.72), co.pin("1"))
    s.wire(v.pin("2"), (17.78, 71.12), (83.82, 71.12), rl.pin("2"))
    s.wire(ls.pin("S"), (40.64, 71.12)); s.wire(co.pin("2"), (71.12, 71.12))
    s.dot((40.64, 45.72), (71.12, 45.72), (17.78, 71.12), (40.64, 71.12), (71.12, 71.12)); s.gnd((17.78, 71.12))
    s.wire(ls.pin("G"), (27.94, 58.42)); s.label("LS_G", (27.94, 58.42), angle=180, justify="right bottom")
    s.wire(hs.pin("G"), (53.34, 30.48)); s.label("HS_G", (53.34, 30.48), angle=90)
    s.label("SW", (33.02, 45.72)); s.label("VOUT", (73.66, 45.72))
    note(s, "LS/HS: 50 % at 200 kHz, complementary\nV_OUT = V_IN / (1 - D) = 10 V", (45.72, 80.01))
    return s


BUILD.update({31: q31, 32: q32, 33: q33, 34: q34, 35: q35})


# ---------------------------------------------------------------------------- rectifier helper
def bridge_supply(s, src_value, cap_value=None, load=("Device:R", "R1", "100Ω"), with_xfmr=False, fuse=None):
    """AC source (optionally via a 230 V transformer) -> D_Bridge_+-AA -> [C] -> load.  Returns bridge part."""
    if with_xfmr:
        v = s.part("Simulation_SPICE:VSIN", "V1", "230Vrms 50Hz", (12.7, 55.88))
        t = s.part("Device:Transformer_1P_1S", "T1", src_value, (35.56, 55.88), ref_at=(35.56, 44.45),
                   val_at=(35.56, 46.99), justify="")
        s.wire(v.pin("1"), (12.7, 50.8), t.pin("1")); s.wire(v.pin("2"), (12.7, 60.96), t.pin("2"))
        top, bot = t.pin("4"), t.pin("3")
    else:
        v = s.part("Simulation_SPICE:VSIN", "V1", src_value, (38.1, 55.88), ref_at=(31.75, 54.61),
                   val_at=(31.75, 57.15), justify="right")
        top, bot = v.pin("1"), v.pin("2")
    x0 = top[0]
    if fuse:
        fu = s.part("Device:Fuse", "F1", fuse, (x0 + 5.08, 43.18), rot=90, ref_at=(x0 + 5.08, 39.37), val_at=(x0 + 5.08, 46.99),
                    justify="")
        s.wire(top, (x0, 43.18), fu.pin("1")); s.wire(fu.pin("2"), (66.04, 43.18), (66.04, 48.26))
        s.label("I_SEC", (x0 + 10.16, 43.18))
    else:
        s.wire(top, (x0, 43.18), (66.04, 43.18), (66.04, 48.26))
    s.wire(bot, (x0, 68.58), (66.04, 68.58), (66.04, 63.5))
    br = s.part("Device:D_Bridge_+-AA", "D1", "1A bridge", (66.04, 55.88), ref_at=(73.66, 48.26), val_at=(73.66, 50.8))
    s.wire(br.pin("+"), (86.36, 55.88))
    xl = 86.36
    if cap_value:
        c = s.part("Device:C_Polarized", "C1", cap_value, (86.36, 63.5))
        s.wire((86.36, 55.88), c.pin("1")); s.wire(c.pin("2"), (86.36, 76.2))
        xl = 99.06
        s.wire((86.36, 55.88), (xl, 55.88))
    lp = s.part(load[0], load[1], load[2], (xl, 63.5))
    s.wire((xl, 55.88), lp.pin("1")); s.wire(lp.pin("2"), (xl, 76.2))
    s.wire(br.pin("-"), (58.42, 76.2), (xl, 76.2))
    s.gnd((58.42, 76.2)); s.dot((58.42, 76.2))
    if cap_value:
        s.dot((86.36, 55.88), (86.36, 76.2))
    s.label("VOUT", (78.74 if not cap_value else 91.44, 55.88))
    return br


# ---------------------------------------------------------------------------- Q1.36
def q36():
    s = kisch.Schematic("q1_36", "Q1.36 bridge rectifier (unfiltered)")
    bridge_supply(s, "230V:12V", with_xfmr=True, load=("Device:R", "R1", "100Ω"))
    note(s, "half-wave alternative: one diode, 50 Hz pulses, 1 x V_f\nbridge: two diodes in series, 100 Hz pulses, 2 x V_f", (12.7, 86.36))
    return s


# ---------------------------------------------------------------------------- Q1.37
def q37():
    s = kisch.Schematic("q1_37", "Q1.37 filtered bridge supply")
    bridge_supply(s, "8.2Vrms 50Hz", cap_value="1000µF", load=("Simulation_SPICE:IDC", "I1", "10mA"))
    note(s, "ripple ΔV = I / (2 f C) = 10 mA / (2 x 50 Hz x 1000 µF) = 0.1 V p-p\nV_DC ≈ 8.2 x √2 - 2 x 0.7 = 10.2 V", (17.78, 86.36))
    return s


# ---------------------------------------------------------------------------- Q1.38
def q38():
    s = kisch.Schematic("q1_38", "Q1.38 charging current")
    bridge_supply(s, "12Vrms 50Hz", cap_value="2200µF", load=("Device:R", "R1", "15Ω"), fuse="T2A")
    note(s, "load 0.89 A DC, but the secondary carries 1.7 A rms (4.2 A peaks):\nrate fuse, transformer VA and C ripple current for the rms", (17.78, 86.36))
    return s


# ---------------------------------------------------------------------------- Q1.39
def q39():
    s = kisch.Schematic("q1_39", "Q1.39 voltage doubler")
    v = s.part("Simulation_SPICE:VSIN", "V1", "12Vrms 50Hz", (22.86, 55.88))
    da = s.part("Device:D", "D1", "1N4007", (40.64, 45.72), rot=180, ref_at=(40.64, 41.91), val_at=(40.64, 49.53))
    db = s.part("Device:D", "D2", "1N4007", (12.7, 60.96), rot=270, ref_at=(5.08, 59.69), val_at=(5.08, 62.23),
                justify="right")
    c1 = s.part("Device:C_Polarized", "C1", "470µF 25V", (55.88, 53.34))
    c2 = s.part("Device:C_Polarized", "C2", "470µF 25V", (55.88, 68.58))
    rl = s.part("Device:R", "R1", "1k", (71.12, 60.96))
    s.wire(v.pin("1"), (22.86, 45.72), da.pin("A")); s.wire((22.86, 45.72), (12.7, 45.72), db.pin("K"))
    s.wire(da.pin("K"), (71.12, 45.72), rl.pin("1")); s.wire((55.88, 45.72), c1.pin("1"))
    s.wire(v.pin("2"), (55.88, 60.96)); s.wire(c1.pin("2"), (55.88, 60.96)); s.wire((55.88, 60.96), c2.pin("1"))
    s.wire(db.pin("A"), (12.7, 78.74), (71.12, 78.74), rl.pin("2")); s.wire(c2.pin("2"), (55.88, 78.74))
    s.dot((22.86, 45.72), (55.88, 45.72), (55.88, 60.96), (55.88, 78.74), (12.7, 78.74)); s.gnd((12.7, 78.74))
    s.label("VOUT", (63.5, 45.72))
    note(s, "C2 charges to +V_peak on one half-cycle, C1 on the other:\nV_OUT ≈ 2 x (17.0 - 0.7) = 32.6 V (no load)", (17.78, 87.63))
    return s


# ---------------------------------------------------------------------------- Q1.40
def q40():
    s = kisch.Schematic("q1_40", "Q1.40 rectifier line harmonics")
    bridge_supply(s, "230V:12V", cap_value="2200µF", load=("Device:R", "R1", "15Ω"), with_xfmr=True)
    s.label("I_LINE", (20.32, 50.8))
    note(s, "line current flows only near the voltage peaks:\nrich in 150, 250, 350 Hz ... harmonics, power factor ≈ 0.7", (12.7, 86.36))
    return s


BUILD.update({36: q36, 37: q37, 38: q38, 39: q39, 40: q40})

# ---------------------------------------------------------------------------- Q1.41
def q41():
    s = kisch.Schematic("q1_41", "Q1.41 diode clamp to a divider")
    v = s.part("Simulation_SPICE:VSIN", "V1", "±10V tri 1kHz", (25.4, 55.88))
    r1 = s.part("Device:R", "R1", "1k", (40.64, 45.72), rot=90)
    d1 = s.part("Device:D", "D1", "1N4148", (55.88, 38.1), rot=270, ref_at=(48.26, 36.83), val_at=(48.26, 39.37),
                justify="right")
    s.part("power:+15V", "#PWR10", "+15V", (71.12, 22.86), ref_at=(71.12, 17.0), val_at=(71.12, 18.8), hide_ref=True,
           justify="")
    r2 = s.part("Device:R", "R2", "2k", (71.12, 27.94))
    r3 = s.part("Device:R", "R3", "1k", (71.12, 39.37))
    c1 = s.part("Device:C_Polarized", "C1", "15µF", (83.82, 39.37))
    s.wire(v.pin("1"), (25.4, 45.72), r1.pin("1"))
    s.wire(r1.pin("2"), (63.5, 45.72)); s.wire((55.88, 45.72), d1.pin("A"))
    s.wire(d1.pin("K"), (55.88, 34.29), (71.12, 34.29))
    s.wire((71.12, 22.86), r2.pin("1")); s.wire(r2.pin("2"), (71.12, 34.29)); s.wire((71.12, 34.29), r3.pin("1"))
    s.wire((71.12, 34.29), (83.82, 34.29), c1.pin("1"))
    s.wire(r3.pin("2"), (71.12, 48.26)); s.wire(c1.pin("2"), (83.82, 48.26), (71.12, 48.26))
    s.gnd((71.12, 48.26)); s.gnd(v.pin("2"))
    s.dot((55.88, 45.72), (71.12, 34.29), (71.12, 48.26))
    s.label("VOUT", (63.5, 45.72)); s.label("VREF", (73.66, 34.29))
    note(s, "R2/R3 = Thevenin 5 V behind 667 Ω: output rises to 7.4 V on a 10 V peak\n"
            "C1 bypass makes VREF stiff for AC: clamp holds about 5.8 V", (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q1.42
def q42():
    s = kisch.Schematic("q1_42", "Q1.42 input clamp current injection")
    v = s.part("Simulation_SPICE:VSIN", "V1", "±10V 1kHz", (22.86, 55.88))
    r1 = s.part("Device:R", "R1", "1k (fix: 10k)", (35.56, 45.72), rot=90)
    d1 = s.part("Device:D", "D1", "ESD", (50.8, 38.1), rot=270, ref_at=(54.61, 36.83), val_at=(55.88, 39.37))
    d2 = s.part("Device:D", "D2", "ESD", (50.8, 53.34), rot=270, ref_at=(54.61, 52.07), val_at=(55.88, 54.61))
    dz = s.part("Device:D_Zener", "D3", "3.6V TVS (fix)", (71.12, 38.1), rot=270, ref_at=(74.93, 36.83),
                val_at=(81.28, 39.37))
    c1 = s.part("Device:C", "C1", "1µF", (93.98, 38.1))
    r2 = s.part("Device:R", "R2", "33k (100µA)", (106.68, 38.1))
    u1 = s.part("Simulation_SPICE:VDC", "U1", "LDO 3.3V", (124.46, 40.64))
    s.wire(v.pin("1"), (22.86, 45.72), r1.pin("1"))
    s.wire(r1.pin("2"), (50.8, 45.72), d1.pin("A")); s.wire(d2.pin("K"), (50.8, 45.72))
    s.wire(d1.pin("K"), (50.8, 30.48), (124.46, 30.48), u1.pin("1"))
    for x, p in ((71.12, dz.pin("K")), (93.98, c1.pin("1")), (106.68, r2.pin("1"))):
        s.wire((x, 30.48), p)
    s.wire(d2.pin("A"), (50.8, 60.96)); s.gnd((50.8, 60.96)); s.gnd(v.pin("2"))
    for p in (dz.pin("A"), c1.pin("2"), r2.pin("2"), u1.pin("2")):
        s.wire(p, (p[0], 48.26)); s.gnd((p[0], 48.26))
    s.dot((50.8, 45.72), (71.12, 30.48), (93.98, 30.48), (106.68, 30.48))
    s.box((40.64, 26.67), (58.42, 67.31), dashed=True)
    s.text("MCU pin", (41.91, 69.85), size=1.27)
    s.label("PIN", (41.91, 45.72)); s.label("VDD", (58.42, 30.48))
    note(s, "LDO can source but not sink: injected clamp current has nowhere to go\n"
            "1k, no TVS: VDD pumped to 7.6 V.  10k + 3.6 V TVS: VDD ≤ 3.6 V", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q1.43
def q43():
    s = kisch.Schematic("q1_43", "Q1.43 diode-OR battery backup")
    v = s.part("Simulation_SPICE:VDC", "V1", "+5V main", (20.32, 50.8))
    d1 = s.part("Device:D_Schottky", "D1", "BAT54", (38.1, 40.64), rot=180, ref_at=(38.1, 36.83), val_at=(38.1, 44.45))
    bt = s.part("Device:Battery_Cell", "BT1", "CR2032 3V", (25.4, 71.12))
    d2 = s.part("Device:D_Schottky", "D2", "BAT54", (38.1, 60.96), rot=180, ref_at=(38.1, 57.15), val_at=(38.1, 64.77))
    c1 = s.part("Device:C", "C1", "1µF", (60.96, 58.42))
    rl = s.part("Device:R", "R1", "RTC 100µA", (76.2, 58.42))
    s.wire(v.pin("1"), (20.32, 40.64), d1.pin("A")); s.gnd(v.pin("2"))
    s.wire(bt.pin("+"), (25.4, 60.96), d2.pin("A")); s.gnd(bt.pin("-"))
    s.wire(d1.pin("K"), (50.8, 40.64), (50.8, 60.96), d2.pin("K"))
    s.wire((50.8, 50.8), (76.2, 50.8), rl.pin("1")); s.wire((60.96, 50.8), c1.pin("1"))
    s.wire(c1.pin("2"), (60.96, 66.04)); s.gnd((60.96, 66.04)); s.wire(rl.pin("2"), (76.2, 66.04)); s.gnd((76.2, 66.04))
    s.dot((50.8, 50.8), (60.96, 50.8))
    s.label("VRTC", (63.5, 50.8))
    note(s, "the higher source wins: 4.7 V from +5 V, 2.7 V from the cell when +5 V fails\n"
            "D2 also stops the 5 V rail charging the lithium cell", (17.78, 83.82))
    return s


# ---------------------------------------------------------------------------- Q1.44
def q44():
    s = kisch.Schematic("q1_44", "Q1.44 relay flyback diode")
    v = s.part("Simulation_SPICE:VDC", "V1", "12V", (20.32, 55.88))
    k1 = s.part("Device:L", "K1", "coil 0.1H 120Ω", (55.88, 43.18), ref_at=(43.18, 41.91), val_at=(43.18, 44.45),
                justify="right")
    d1 = s.part("Device:D", "D1", "1N4148", (68.58, 43.18), rot=270, ref_at=(72.39, 41.91), val_at=(74.93, 44.45))
    q1 = s.part("Device:Q_NMOS", "Q1", "60V", (53.34, 58.42), ref_at=(60.96, 57.15), val_at=(60.96, 59.69))
    vg = s.part("Simulation_SPICE:VPULSE", "V2", "GATE 0/5V", (35.56, 66.04))
    s.wire(v.pin("1"), (20.32, 33.02), (68.58, 33.02), d1.pin("K")); s.wire((55.88, 33.02), k1.pin("1"))
    s.wire(k1.pin("2"), (55.88, 50.8)); s.wire((55.88, 50.8), q1.pin("D"))
    s.wire((55.88, 50.8), (68.58, 50.8), d1.pin("A"))
    s.wire(vg.pin("1"), (35.56, 58.42), q1.pin("G"))
    s.gnd(v.pin("2")); s.gnd(q1.pin("S")); s.gnd(vg.pin("2"))
    s.dot((55.88, 33.02), (55.88, 50.8))
    s.label("+12V", (27.94, 33.02)); s.label("DRAIN", (58.42, 50.8))
    note(s, "diode only: drain 12.7 V, slow release (1.6 ms)\n"
            "diode + 24 V zener: drain 37 V, fast release (0.29 ms)\n"
            "no diode: drain flies up until the MOSFET avalanches (60 V)", (17.78, 86.36))
    return s


# ---------------------------------------------------------------------------- Q1.45
def q45():
    s = kisch.Schematic("q1_45", "Q1.45 resonant charging")
    v = s.part("Simulation_SPICE:VDC", "V1", "12V", (20.32, 55.88))
    l1 = s.part("Device:L", "L1", "100µH", (35.56, 45.72), rot=90)
    d1 = s.part("Device:D_Schottky", "D1", "SS34", (50.8, 45.72), rot=180, ref_at=(50.8, 41.91), val_at=(50.8, 49.53))
    c1 = s.part("Device:C", "C1", "10µF", (66.04, 55.88))
    s.wire(v.pin("1"), (20.32, 45.72), l1.pin("1")); s.wire(l1.pin("2"), d1.pin("A"))
    s.wire(d1.pin("K"), (66.04, 45.72), c1.pin("1"))
    s.gnd(v.pin("2")); s.gnd(c1.pin("2"))
    s.label("VC", (58.42, 45.72))
    note(s, "half-sine current for t_f = π√(LC) = 99 µs, then D1 stops it\n"
            "V_C ≈ 2 × 12 V = 23 V, about 96 % of the source energy kept\n"
            "(a 3.16 Ω resistor instead: only 12 V, 50 % lost)", (17.78, 73.66))
    return s


BUILD.update({41: q41, 42: q42, 43: q43, 44: q44, 45: q45})

# ---------------------------------------------------------------------------- Q1.46
def q46():
    s = kisch.Schematic("q1_46", "Q1.46 reactance of L and C")
    v = s.part("Simulation_SPICE:VSIN", "V1", "10Vpk 1kHz", (25.4, 55.88))
    l1 = s.part("Device:L", "L1", "10mH", (50.8, 55.88))
    c1 = s.part("Device:C", "C1", "10µF", (71.12, 55.88))
    s.wire(v.pin("1"), (25.4, 43.18), (71.12, 43.18), c1.pin("1")); s.wire((50.8, 43.18), l1.pin("1"))
    s.wire(v.pin("2"), (25.4, 68.58), (71.12, 68.58), c1.pin("2")); s.wire(l1.pin("2"), (50.8, 68.58))
    s.dot((50.8, 43.18), (50.8, 68.58), (25.4, 68.58)); s.gnd((25.4, 68.58))
    s.label("VIN", (30.48, 43.18))
    note(s, "X_L = 2πfL = 62.8 Ω → I_L = 0.159 A peak, lags V by 90°\n"
            "X_C = 1/(2πfC) = 15.9 Ω → I_C = 0.628 A peak, leads V by 90°", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q1.47
def q47():
    s = kisch.Schematic("q1_47", "Q1.47 real decoupling capacitor")
    s.part("power:+3V3", "#PWR10", "+3V3", (30.48, 33.02), ref_at=(30.48, 27.5), val_at=(30.48, 29.21), hide_ref=True,
           justify="")
    l1 = s.part("Device:L", "L1", "ESL 1nH", (63.5, 40.64))
    r1 = s.part("Device:R", "R1", "ESR 20mΩ", (63.5, 50.8))
    c1 = s.part("Device:C", "C1", "100nF", (63.5, 60.96))
    i1 = s.part("Simulation_SPICE:IDC", "I1", "IC switching current", (91.44, 50.8))
    s.wire((30.48, 33.02), (91.44, 33.02), i1.pin("1")); s.wire((63.5, 33.02), l1.pin("1"))
    s.wire(l1.pin("2"), r1.pin("1")); s.wire(r1.pin("2"), c1.pin("1"))
    s.wire(c1.pin("2"), (63.5, 71.12)); s.gnd((63.5, 71.12))
    s.wire(i1.pin("2"), (91.44, 71.12)); s.gnd((91.44, 71.12))
    s.dot((63.5, 33.02))
    s.box((55.88, 34.29), (78.74, 67.31), dashed=True)
    s.text("one 0402 100 nF capacitor + its vias", (55.88, 78.74), size=1.27)
    s.label("VDD", (38.1, 33.02))
    note(s, "below 15.9 MHz: |Z| ≈ 1/(2πfC), capacitive\n"
            "at 15.9 MHz = 1/(2π√(LC)): |Z| = ESR = 20 mΩ\n"
            "above: |Z| ≈ 2πf·ESL, the capacitor acts as an inductor", (17.78, 86.36))
    return s


# ---------------------------------------------------------------------------- Q1.48
def q48():
    s = kisch.Schematic("q1_48", "Q1.48 series RC phasors")
    v = s.part("Simulation_SPICE:VSIN", "V1", "10Vpk 1kHz", (25.4, 55.88))
    r1 = s.part("Device:R", "R1", "1k", (40.64, 45.72), rot=90)
    c1 = s.part("Device:C", "C1", "159nF", (55.88, 55.88))
    s.wire(v.pin("1"), (25.4, 45.72), r1.pin("1")); s.wire(r1.pin("2"), (55.88, 45.72), c1.pin("1"))
    s.wire(c1.pin("2"), (55.88, 66.04)); s.gnd((55.88, 66.04)); s.gnd(v.pin("2"))
    s.label("VC", (48.26, 45.72))
    note(s, "X_C = 1/(2π·1 kHz·159 nF) = 1 kΩ\nZ = 1k - j1k = 1.41 kΩ ∠-45°\n"
            "I = 10 V / 1.41 kΩ = 7.07 mA peak\n"
            "V_R = V_C = 7.07 V peak, 90° apart: they add to 10 V as phasors", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q1.49
def q49():
    s = kisch.Schematic("q1_49", "Q1.49 measuring an impedance")
    v = s.part("Simulation_SPICE:VSIN", "V1", "GEN 2Vpk 1kHz", (20.32, 55.88))
    rg = s.part("Device:R", "R1", "50Ω (gen. output)", (33.02, 45.72), rot=90)
    dut = s.part("Device:L", "L1", "DUT ? (10mH, 30Ω)", (55.88, 53.34))
    rs = s.part("Device:R", "R2", "100Ω 0.1%", (55.88, 64.77))
    s.wire(v.pin("1"), (20.32, 45.72), rg.pin("1")); s.wire(rg.pin("2"), (55.88, 45.72), dut.pin("1"))
    s.wire(dut.pin("2"), rs.pin("1")); s.wire((55.88, 59.69), (63.5, 59.69))
    s.gnd(rs.pin("2")); s.gnd(v.pin("2"))
    s.dot((55.88, 59.69))
    s.label("CH1", (45.72, 45.72)); s.label("CH2", (63.5, 59.69))
    note(s, "I = V_CH2 / 100 Ω;  Z_total = V_CH1 / I (amplitude ratio and phase from the scope)\n"
            "Z_DUT = Z_total - 100 Ω → R = Re(Z), L = Im(Z)/(2πf)", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q1.50
def q50():
    s = kisch.Schematic("q1_50", "Q1.50 capacitive dropper")
    v = s.part("Simulation_SPICE:VSIN", "V1", "230Vrms 50Hz", (17.78, 55.88))
    r1 = s.part("Device:R", "R1", "100Ω fusible", (30.48, 45.72), rot=90)
    cx = s.part("Device:C", "C1", "470nF X2", (43.18, 45.72), rot=90, ref_at=(43.18, 49.53), val_at=(43.18, 52.07))
    r2 = s.part("Device:R", "R2", "1M bleeder", (43.18, 38.1), rot=90, ref_at=(43.18, 34.29), val_at=(43.18, 31.75))
    br = s.part("Device:D_Bridge_+-AA", "D1", "1A bridge", (66.04, 55.88), ref_at=(73.66, 48.26), val_at=(73.66, 50.8))
    co = s.part("Device:C_Polarized", "C2", "470µF 25V", (86.36, 63.5))
    dz = s.part("Device:D_Zener", "D2", "12V 1W", (104.14, 63.5), rot=270, ref_at=(107.95, 62.23), val_at=(109.22, 64.77))
    rl = s.part("Device:R", "R3", "680Ω load", (121.92, 63.5))
    s.wire(v.pin("1"), (17.78, 45.72), r1.pin("1")); s.wire(r1.pin("2"), cx.pin("1"))
    s.wire(cx.pin("1"), r2.pin("1")); s.wire(cx.pin("2"), r2.pin("2"))
    s.wire(cx.pin("2"), (66.04, 45.72), br.pin("3"))
    s.wire(v.pin("2"), (17.78, 68.58), (66.04, 68.58), br.pin("4"))
    s.wire(br.pin("+"), (121.92, 55.88), rl.pin("1"))
    s.wire((86.36, 55.88), co.pin("1")); s.wire((104.14, 55.88), dz.pin("K"))
    s.wire(br.pin("-"), (58.42, 76.2), (121.92, 76.2), rl.pin("2"))
    s.wire(co.pin("2"), (86.36, 76.2)); s.wire(dz.pin("A"), (104.14, 76.2))
    s.dot((39.37, 45.72), (46.99, 45.72), (86.36, 55.88), (104.14, 55.88), (86.36, 76.2), (104.14, 76.2))
    s.gnd((58.42, 76.2)); s.dot((58.42, 76.2))
    s.label("VOUT", (109.22, 55.88))
    note(s, "X_C1 = 1/(2π·50·470n) = 6.8 kΩ sets ≈ 34 mA rms with almost no heat in C1\n"
            "NOT isolated: everything, including VOUT and GND, is at mains potential", (17.78, 86.36))
    return s


BUILD.update({46: q46, 47: q47, 48: q48, 49: q49, 50: q50})

# ---------------------------------------------------------------------------- Q1.51
def q51():
    s = kisch.Schematic("q1_51", "Q1.51 capacitor on the mains")
    v = s.part("Simulation_SPICE:VSIN", "V1", "230Vrms 50Hz", (25.4, 55.88))
    c1 = s.part("Device:C", "C1", "10µF 400V film", (55.88, 55.88))
    s.wire(v.pin("1"), (25.4, 43.18), (55.88, 43.18), c1.pin("1"))
    s.wire(v.pin("2"), (25.4, 68.58), (55.88, 68.58), c1.pin("2"))
    s.gnd((25.4, 68.58)); s.dot((25.4, 68.58))
    s.label("L", (30.48, 43.18))
    note(s, "X_C = 1/(2π·50·10µ) = 318 Ω → I = 0.72 A rms, leading by 90°\n"
            "P = V·I·cos 90° = 0 W;  reactive power Q = V·I = 166 var", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q1.52
def q52():
    s = kisch.Schematic("q1_52", "Q1.52 series RC power")
    v = s.part("Simulation_SPICE:VSIN", "V1", "230Vrms 50Hz", (25.4, 55.88))
    r1 = s.part("Device:R", "R1", "1k 10W", (40.64, 45.72), rot=90)
    c1 = s.part("Device:C", "C1", "1µF", (55.88, 55.88))
    s.wire(v.pin("1"), (25.4, 45.72), r1.pin("1")); s.wire(r1.pin("2"), (55.88, 45.72), c1.pin("1"))
    s.wire(c1.pin("2"), (55.88, 66.04)); s.gnd((55.88, 66.04)); s.gnd(v.pin("2"))
    note(s, "Z = 1000 - j3183 Ω, |Z| = 3336 Ω → I = 68.9 mA rms\n"
            "P = I²R = 4.75 W (all in R);  S = V·I = 15.9 VA;  PF = 0.30", (17.78, 76.2))
    return s


# ---------------------------------------------------------------------------- Q1.53
def q53():
    s = kisch.Schematic("q1_53", "Q1.53 power-factor correction")
    v = s.part("Simulation_SPICE:VSIN", "V1", "230Vrms 50Hz", (25.4, 58.42))
    r1 = s.part("Device:R", "R1", "20Ω", (55.88, 50.8))
    l1 = s.part("Device:L", "L1", "50mH", (55.88, 63.5))
    c1 = s.part("Device:C", "C1", "77µF 450VAC", (78.74, 57.15))
    s.wire(v.pin("1"), (25.4, 43.18), (78.74, 43.18), c1.pin("1")); s.wire((55.88, 43.18), r1.pin("1"))
    s.wire(r1.pin("2"), l1.pin("1"))
    s.wire(v.pin("2"), (25.4, 73.66), (78.74, 73.66), c1.pin("2")); s.wire(l1.pin("2"), (55.88, 73.66))
    s.dot((55.88, 43.18), (55.88, 73.66), (25.4, 73.66)); s.gnd((25.4, 73.66))
    s.box((48.26, 45.72), (68.58, 69.85), dashed=True)
    s.text("motor model", (49.53, 72.39), size=1.27)
    s.label("I_LINE", (30.48, 43.18))
    note(s, "load alone: 9.04 A, PF 0.79, 1636 W, 2080 VA\n"
            "with C1 = X_L/(ω·|Z|²) = 77 µF: 7.11 A, PF 1.00, same 1636 W", (17.78, 83.82))
    return s


# ---------------------------------------------------------------------------- Q1.54
def q54():
    s = kisch.Schematic("q1_54", "Q1.54 measuring real power")
    v = s.part("Simulation_SPICE:VSIN", "V1", "230Vrms 50Hz", (25.4, 58.42))
    r1 = s.part("Device:R", "R1", "300Ω", (55.88, 50.8))
    l1 = s.part("Device:L", "L1", "1.5H", (55.88, 63.5))
    s.wire(v.pin("1"), (25.4, 43.18), (55.88, 43.18), r1.pin("1")); s.wire(r1.pin("2"), l1.pin("1"))
    s.wire(v.pin("2"), (25.4, 73.66), (55.88, 73.66), l1.pin("2"))
    s.gnd((25.4, 73.66)); s.dot((25.4, 73.66))
    s.box((48.26, 45.72), (68.58, 69.85), dashed=True)
    s.text("fan motor", (49.53, 72.39), size=1.27)
    s.wire((40.64, 43.18), (40.64, 35.56)); s.label("CH1_V", (40.64, 35.56), angle=90)
    s.dot((40.64, 43.18))
    s.text("CH2: clamp-on current probe on the L wire", (43.18, 39.37), size=1.27)
    note(s, "DMM: 230 V × 0.412 A = 95 VA (apparent power)\n"
            "scope: mean of v(t)·i(t) = 51 W (real power), PF = 0.54\n"
            "use a differential probe for CH1: never clip the scope ground to mains", (17.78, 86.36))
    return s


# ---------------------------------------------------------------------------- Q1.55
def q55():
    s = kisch.Schematic("q1_55", "Q1.55 X capacitor and bleeder")
    v = s.part("Simulation_SPICE:VSIN", "V1", "230Vrms 50Hz", (25.4, 58.42))
    f1 = s.part("Device:Fuse", "F1", "T2A", (38.1, 43.18), rot=90, ref_at=(38.1, 39.37), val_at=(38.1, 46.99))
    c1 = s.part("Device:C", "C1", "470nF X2", (55.88, 58.42))
    r1 = s.part("Device:R", "R1", "1M bleeder", (71.12, 58.42))
    s.wire(v.pin("1"), (25.4, 43.18), f1.pin("1")); s.wire(f1.pin("2"), (78.74, 43.18))
    s.wire((55.88, 43.18), c1.pin("1")); s.wire((71.12, 43.18), r1.pin("1"))
    s.wire(v.pin("2"), (25.4, 73.66), (78.74, 73.66))
    s.wire(c1.pin("2"), (55.88, 73.66)); s.wire(r1.pin("2"), (71.12, 73.66))
    s.dot((55.88, 43.18), (71.12, 43.18), (55.88, 73.66), (71.12, 73.66), (25.4, 73.66)); s.gnd((25.4, 73.66))
    s.label("L_TO_PSU", (78.74, 43.18)); s.label("N_TO_PSU", (78.74, 73.66))
    note(s, "470 nF: 34 mA rms reactive, bleeder 1 MΩ burns 53 mW, < 60 V in 0.79 s\n"
            "2.2 µF needs ≤ 220 kΩ: 159 mA reactive, 242 mW of standby loss", (17.78, 83.82))
    return s


BUILD.update({51: q51, 52: q52, 53: q53, 54: q54, 55: q55})

# ---------------------------------------------------------------------------- Q1.56
def q56():
    s = kisch.Schematic("q1_56", "Q1.56 RC lowpass")
    v = s.part("Simulation_SPICE:VSIN", "V1", "1V sine sweep", (25.4, 55.88))
    r1 = s.part("Device:R", "R1", "1k", (40.64, 45.72), rot=90)
    c1 = s.part("Device:C", "C1", "159nF", (55.88, 55.88))
    s.wire(v.pin("1"), (25.4, 45.72), r1.pin("1")); s.wire(r1.pin("2"), (63.5, 45.72)); s.wire((55.88, 45.72), c1.pin("1"))
    s.wire(c1.pin("2"), (55.88, 66.04)); s.gnd((55.88, 66.04)); s.gnd(v.pin("2"))
    s.dot((55.88, 45.72)); s.label("VOUT", (63.5, 45.72))
    note(s, "f_3dB = 1/(2π·1k·159n) = 1 kHz:  -3 dB, -45°\n"
            "√3·f_3dB = 1.73 kHz: -6 dB, -60°\n"
            "above f_3dB: -20 dB/decade (-6 dB/octave)", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q1.57
def q57():
    s = kisch.Schematic("q1_57", "Q1.57 AC-coupled link")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "TX ±0.8V 1Gb/s", (20.32, 55.88))
    rs = s.part("Device:R", "R1", "50Ω TX", (33.02, 45.72), rot=90)
    c1 = s.part("Device:C", "C1", "100nF 0402", (48.26, 45.72), rot=90, ref_at=(48.26, 41.91), val_at=(48.26, 49.53))
    rt = s.part("Device:R", "R2", "50Ω RX term", (63.5, 55.88))
    s.wire(v.pin("1"), (20.32, 45.72), rs.pin("1")); s.wire(rs.pin("2"), c1.pin("1"))
    s.wire(c1.pin("2"), (71.12, 45.72)); s.wire((63.5, 45.72), rt.pin("1"))
    s.gnd(rt.pin("2")); s.gnd(v.pin("2")); s.dot((63.5, 45.72))
    s.label("RX", (71.12, 45.72))
    note(s, "highpass: τ = (50 + 50) Ω × 100 nF = 10 µs (f_3dB = 16 kHz)\n"
            "a run of N equal bits droops by 1 - e^(-N·UI/τ): 2000 bits → 18 %\n"
            "8b/10b or 128b/130b coding keeps runs short and the line DC-balanced", (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q1.58
def q58():
    s = kisch.Schematic("q1_58", "Q1.58 RC bandpass")
    v = s.part("Simulation_SPICE:VSIN", "V1", "source", (17.78, 55.88))
    rg = s.part("Device:R", "R1", "100Ω (source)", (27.94, 45.72), rot=90)
    c1 = s.part("Device:C", "C1", "1.59µF", (40.64, 45.72), rot=90, ref_at=(40.64, 41.91), val_at=(40.64, 49.53))
    r1 = s.part("Device:R", "R2", "1k", (50.8, 55.88))
    r2 = s.part("Device:R", "R3", "10k", (63.5, 45.72), rot=90)
    c2 = s.part("Device:C", "C2", "1.59nF", (76.2, 55.88))
    rl = s.part("Device:R", "R4", "load ≥ 100k", (91.44, 55.88))
    s.wire(v.pin("1"), (17.78, 45.72), rg.pin("1")); s.wire(rg.pin("2"), c1.pin("1"))
    s.wire(c1.pin("2"), r2.pin("1")); s.wire((50.8, 45.72), r1.pin("1"))
    s.wire(r2.pin("2"), (91.44, 45.72), rl.pin("1")); s.wire((76.2, 45.72), c2.pin("1"))
    for p in (r1.pin("2"), c2.pin("2"), rl.pin("2")):
        s.wire(p, (p[0], 66.04)); s.gnd((p[0], 66.04))
    s.gnd(v.pin("2")); s.dot((50.8, 45.72), (76.2, 45.72))
    s.label("VOUT", (81.28, 45.72))
    note(s, "stage 1 highpass: 1.59 µF + 1 kΩ → 100 Hz (1 kΩ ≫ 100 Ω source)\n"
            "stage 2 lowpass: 10 kΩ + 1.59 nF → 10 kHz (10 kΩ ≫ 1 kΩ: no loading)\n"
            "worst-case output impedance ≈ 10 kΩ, so load it with ≥ 100 kΩ", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q1.59
def q59():
    s = kisch.Schematic("q1_59", "Q1.59 scope probe compensation")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "1kHz 0-1V", (20.32, 58.42))
    rg = s.part("Device:R", "R1", "50Ω", (30.48, 45.72), rot=90)
    rp = s.part("Device:R", "R2", "9M", (50.8, 45.72), rot=90, ref_at=(50.8, 49.53), val_at=(50.8, 52.07))
    cp = s.part("Device:C_Trim", "C1", "Cp 10-17pF", (50.8, 35.56), rot=90, ref_at=(50.8, 31.75), val_at=(50.8, 39.37))
    ri = s.part("Device:R", "R3", "1M", (71.12, 55.88))
    ci = s.part("Device:C", "C2", "120pF", (81.28, 55.88))
    s.wire(v.pin("1"), (20.32, 45.72), rg.pin("1")); s.wire(rg.pin("2"), rp.pin("1"))
    s.wire((38.1, 45.72), (38.1, 35.56), cp.pin("1"))
    s.wire(cp.pin("2"), (58.42, 35.56), (58.42, 45.72))
    s.wire(rp.pin("2"), (81.28, 45.72), ci.pin("1")); s.wire((71.12, 45.72), ri.pin("1"))
    s.gnd(ri.pin("2")); s.gnd(ci.pin("2")); s.gnd(v.pin("2"))
    s.dot((38.1, 45.72), (58.42, 45.72), (71.12, 45.72))
    s.box((41.91, 27.94), (60.96, 54.61), dashed=True)
    s.text("10x probe tip", (43.18, 57.15), size=1.27)
    s.box((66.04, 40.64), (91.44, 68.58), dashed=True)
    s.text("scope input + cable", (66.04, 71.12), size=1.27)
    s.text("CH1", (61.6, 43.0), size=1.27)
    note(s, "compensated when 9 MΩ · Cp = 1 MΩ · 120 pF → Cp = 13.3 pF:\n"
            "both the resistive and the capacitive dividers are then 1/10", (17.78, 81.28))
    return s


# ---------------------------------------------------------------------------- Q1.60
def q60():
    s = kisch.Schematic("q1_60", "Q1.60 RC supply filter")
    v = s.part("Simulation_SPICE:VDC", "U1", "BUCK 5V (30mV ripple)", (20.32, 55.88))
    r1 = s.part("Device:R", "R1", "10Ω", (38.1, 45.72), rot=90)
    c1 = s.part("Device:C", "C1", "22µF X7R", (53.34, 55.88))
    i1 = s.part("Simulation_SPICE:IDC", "I1", "analog load 10mA", (71.12, 55.88))
    s.wire(v.pin("1"), (20.32, 45.72), r1.pin("1")); s.wire(r1.pin("2"), (71.12, 45.72), i1.pin("1"))
    s.wire((53.34, 45.72), c1.pin("1"))
    for p in (c1.pin("2"), i1.pin("2")):
        s.wire(p, (p[0], 66.04)); s.gnd((p[0], 66.04))
    s.gnd(v.pin("2")); s.dot((53.34, 45.72))
    s.label("VA_5V", (58.42, 45.72))
    note(s, "f_3dB = 1/(2π·10·22µ) = 723 Hz → at 500 kHz about -57 dB\n"
            "floor set by ESR/R: 5 mΩ/10 Ω = -66 dB (ceramic), 0.5 Ω/10 Ω = -26 dB (electrolytic)\n"
            "DC cost: 10 mA × 10 Ω = 0.1 V drop", (17.78, 78.74))
    return s


BUILD.update({56: q56, 57: q57, 58: q58, 59: q59, 60: q60})

# ---------------------------------------------------------------------------- Q1.61
def q61():
    s = kisch.Schematic("q1_61", "Q1.61 parallel LC tank")
    v = s.part("Simulation_SPICE:VSIN", "V1", "1V sweep", (22.86, 55.88))
    r1 = s.part("Device:R", "R1", "1.26k (Q = 20)", (38.1, 45.72), rot=90)
    l1 = s.part("Device:L", "L1", "10µH", (55.88, 55.88))
    c1 = s.part("Device:C", "C1", "2.53nF", (71.12, 55.88))
    s.wire(v.pin("1"), (22.86, 45.72), r1.pin("1")); s.wire(r1.pin("2"), (78.74, 45.72))
    s.wire((55.88, 45.72), l1.pin("1")); s.wire((71.12, 45.72), c1.pin("1"))
    s.wire(l1.pin("2"), (55.88, 66.04), (71.12, 66.04), c1.pin("2"))
    s.gnd((55.88, 66.04)); s.gnd(v.pin("2")); s.dot((55.88, 45.72), (71.12, 45.72), (55.88, 66.04))
    s.label("VOUT", (78.74, 45.72))
    note(s, "f0 = 1/(2π√(LC)) = 1 MHz, X0 = 2πf0L = 62.8 Ω\n"
            "Q = R/X0 = 20 → -3 dB bandwidth f0/Q = 50 kHz\n"
            "step: rings at f0, falls to 1/e in Q/π = 6.4 cycles", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q1.62
def q62():
    s = kisch.Schematic("q1_62", "Q1.62 series LC trap")
    v = s.part("Simulation_SPICE:VSIN", "V1", "signal + 1MHz spur", (22.86, 55.88))
    r1 = s.part("Device:R", "R1", "50Ω", (38.1, 45.72), rot=90)
    l1 = s.part("Device:L", "L1", "100µH (ESR 1Ω)", (55.88, 53.34))
    c1 = s.part("Device:C", "C1", "253pF C0G", (55.88, 63.5))
    s.wire(v.pin("1"), (22.86, 45.72), r1.pin("1")); s.wire(r1.pin("2"), (68.58, 45.72))
    s.wire((55.88, 45.72), l1.pin("1")); s.wire(l1.pin("2"), c1.pin("1"))
    s.wire(c1.pin("2"), (55.88, 71.12)); s.gnd((55.88, 71.12)); s.gnd(v.pin("2"))
    s.dot((55.88, 45.72)); s.label("VOUT", (68.58, 45.72))
    note(s, "series LC impedance → ESR at f0 = 1 MHz: a short to ground for the spur only\n"
            "notch depth = ESR/(Rs + ESR): 1 Ω → -34 dB, 0.1 Ω → -54 dB\n"
            "-3 dB width ≈ Rs/(2πL) = 80 kHz", (17.78, 81.28))
    return s


# ---------------------------------------------------------------------------- Q1.63
def q63():
    s = kisch.Schematic("q1_63", "Q1.63 LC lowpass")
    v = s.part("Simulation_SPICE:VSIN", "V1", "source", (20.32, 55.88))
    rs = s.part("Device:R", "R1", "50Ω", (33.02, 45.72), rot=90)
    c1 = s.part("Device:C", "C1", "3.18nF", (45.72, 55.88))
    l1 = s.part("Device:L", "L1", "15.9µH", (58.42, 45.72), rot=90, ref_at=(58.42, 41.91), val_at=(58.42, 49.53))
    c2 = s.part("Device:C", "C2", "3.18nF", (71.12, 55.88))
    rl = s.part("Device:R", "R2", "50Ω load", (86.36, 55.88))
    s.wire(v.pin("1"), (20.32, 45.72), rs.pin("1")); s.wire(rs.pin("2"), l1.pin("1"))
    s.wire((45.72, 45.72), c1.pin("1")); s.wire(l1.pin("2"), (86.36, 45.72), rl.pin("1")); s.wire((71.12, 45.72), c2.pin("1"))
    for p in (c1.pin("2"), c2.pin("2"), rl.pin("2")):
        s.wire(p, (p[0], 66.04)); s.gnd((p[0], 66.04))
    s.gnd(v.pin("2")); s.dot((45.72, 45.72), (71.12, 45.72))
    s.label("VOUT", (76.2, 45.72))
    note(s, "3rd-order Butterworth, f_c = 1 MHz, 50 Ω in and out: C = 1/(2πfR), L = 2R/(2πf)\n"
            "-60 dB/decade vs -20 dB/decade for an RC (1 kΩ + 160 pF) with the same cutoff", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q1.64
def q64():
    s = kisch.Schematic("q1_64", "Q1.64 hold-up capacitor")
    v = s.part("Simulation_SPICE:VDC", "V1", "24V PSU", (20.32, 55.88))
    d1 = s.part("Device:D_Schottky", "D1", "OR-ing", (35.56, 45.72), rot=180, ref_at=(35.56, 41.91), val_at=(35.56, 49.53))
    c1 = s.part("Device:C_Polarized", "C1", "1000µF 35V", (53.34, 55.88))
    i1 = s.part("Simulation_SPICE:IDC", "I1", "DC-DC 12W (UVLO 18V)", (71.12, 55.88))
    s.wire(v.pin("1"), (20.32, 45.72), d1.pin("A")); s.wire(d1.pin("K"), (71.12, 45.72), i1.pin("1"))
    s.wire((53.34, 45.72), c1.pin("1"))
    for p in (c1.pin("2"), i1.pin("2")):
        s.wire(p, (p[0], 66.04)); s.gnd((p[0], 66.04))
    s.gnd(v.pin("2")); s.dot((53.34, 45.72))
    s.label("BUS", (58.42, 45.72))
    note(s, "constant-power load: t_hold = C (V1² - V2²) / (2P)\n"
            "1000 µF: (23.3² - 18²)/24 → 9 ms;  10 ms needs ≈ 1100 µF", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q1.65
def q65():
    s = kisch.Schematic("q1_65", "Q1.65 probe detunes a tank")
    v = s.part("Simulation_SPICE:VSIN", "V1", "1V sweep", (20.32, 55.88))
    r1 = s.part("Device:R", "R1", "20k", (33.02, 45.72), rot=90)
    l1 = s.part("Device:L", "L1", "25.3µH", (48.26, 55.88))
    c1 = s.part("Device:C", "C1", "1nF", (60.96, 55.88))
    rp = s.part("Device:R", "R2", "1M", (81.28, 55.88))
    cp = s.part("Device:C", "C2", "110pF", (93.98, 55.88))
    s.wire(v.pin("1"), (20.32, 45.72), r1.pin("1")); s.wire(r1.pin("2"), (93.98, 45.72), cp.pin("1"))
    s.wire((48.26, 45.72), l1.pin("1")); s.wire((60.96, 45.72), c1.pin("1")); s.wire((81.28, 45.72), rp.pin("1"))
    for p in (l1.pin("2"), c1.pin("2"), rp.pin("2"), cp.pin("2")):
        s.wire(p, (p[0], 66.04)); s.gnd((p[0], 66.04))
    s.gnd(v.pin("2")); s.dot((48.26, 45.72), (60.96, 45.72), (81.28, 45.72))
    s.box((73.66, 40.64), (104.14, 71.12), dashed=True)
    s.text("1x probe + 1 m cable", (73.66, 73.66), size=1.27)
    s.label("TANK", (66.04, 45.72))
    note(s, "f0 = 1/(2π√(L(C1 + C_probe))): 1.000 MHz alone, 0.994 MHz with a 10x probe (12 pF),\n"
            "0.949 MHz with a 1x probe + cable (110 pF): the probe re-tunes the circuit", (17.78, 81.28))
    return s


BUILD.update({61: q61, 62: q62, 63: q63, 64: q64, 65: q65})

# ---------------------------------------------------------------------------- Q1.66
def q66():
    s = kisch.Schematic("q1_66", "Q1.66 switch debounce")
    s.part("power:+3V3", "#PWR10", "+3V3", (30.48, 33.02), ref_at=(30.48, 27.5), val_at=(30.48, 29.21), hide_ref=True, justify="")
    r1 = s.part("Device:R", "R1", "10k", (30.48, 40.64))
    sw = s.part("Switch:SW_Push", "SW1", "pushbutton", (30.48, 58.42), rot=90, ref_at=(22.86, 57.15), val_at=(22.86, 59.69), justify="right")
    r2 = s.part("Device:R", "R2", "10k", (45.72, 48.26), rot=90)
    c1 = s.part("Device:C", "C1", "100nF", (58.42, 58.42))
    s.wire((30.48, 33.02), r1.pin("1")); s.wire(r1.pin("2"), (30.48, 48.26), sw.pin("2"))
    s.wire((30.48, 48.26), r2.pin("1")); s.wire(r2.pin("2"), (71.12, 48.26)); s.wire((58.42, 48.26), c1.pin("1"))
    s.wire(sw.pin("1"), (30.48, 68.58)); s.gnd((30.48, 68.58)); s.wire(c1.pin("2"), (58.42, 68.58)); s.gnd((58.42, 68.58))
    s.dot((30.48, 48.26), (58.42, 48.26))
    s.label("RAW", (33.02, 48.26)); s.label("TO_SCHMITT", (71.12, 48.26))
    note(s, "press: C1 discharges through R2 (τ = 1 ms); release: charges through R1 + R2 (τ = 2 ms)\n"
            "a Schmitt-trigger input (e.g. 74LVC1G14, V_T+ ≈ 2.0 V, V_T- ≈ 1.0 V) gives one clean edge", (17.78, 81.28))
    return s


# ---------------------------------------------------------------------------- Q1.67
def q67():
    s = kisch.Schematic("q1_67", "Q1.67 LED resistor")
    v = s.part("Simulation_SPICE:VDC", "U1", "GPIO 3.3V (≈20Ω)", (20.32, 55.88))
    ra = s.part("Device:R", "R1", "82Ω", (40.64, 50.8))
    da = s.part("Device:LED", "D1", "red, Vf 1.8V", (40.64, 63.5), rot=90, ref_at=(45.72, 62.23), val_at=(50.8, 64.77))
    rb = s.part("Device:R", "R2", "82Ω (blue: use ≤ 10Ω)", (66.04, 50.8))
    db = s.part("Device:LED", "D2", "blue, Vf 2.9-3.2V", (66.04, 63.5), rot=90, ref_at=(71.12, 62.23), val_at=(78.74, 64.77))
    s.wire(v.pin("1"), (20.32, 40.64), (66.04, 40.64), rb.pin("1")); s.wire((40.64, 40.64), ra.pin("1"))
    s.wire(ra.pin("2"), da.pin("A")); s.wire(rb.pin("2"), db.pin("A"))
    s.wire(da.pin("K"), (40.64, 71.12)); s.gnd((40.64, 71.12)); s.wire(db.pin("K"), (66.04, 71.12)); s.gnd((66.04, 71.12))
    s.gnd(v.pin("2")); s.dot((40.64, 40.64))
    note(s, "I = (V_GPIO - V_f)/(R + R_out):  red (3.3 - 1.8)/102 Ω ≈ 13 mA\n"
            "blue (3.3 - 2.9)/117 Ω ≈ 3.4 mA, and 0-4 mA over the V_f spread", (17.78, 83.82))
    return s


# ---------------------------------------------------------------------------- Q1.68
def q68():
    s = kisch.Schematic("q1_68", "Q1.68 connector ground bounce")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "8 drivers 0-3.3V, 1ns", (22.86, 50.8))
    r1 = s.part("Device:R", "R1", "33Ω ×8", (38.1, 43.18), rot=90)
    c1 = s.part("Device:C", "C1", "10pF ×8", (76.2, 50.8))
    r2 = s.part("Device:R", "R2", "33Ω quiet", (38.1, 66.04), rot=90)
    c2 = s.part("Device:C", "C2", "10pF", (76.2, 73.66))
    lg = s.part("Device:L", "L1", "ground pin(s) 10nH", (45.72, 86.36), rot=90, ref_at=(45.72, 82.55), val_at=(45.72, 90.17))
    s.wire(v.pin("1"), (22.86, 43.18), r1.pin("1")); s.wire(r1.pin("2"), (76.2, 43.18), c1.pin("1"))
    s.wire(v.pin("2"), (22.86, 86.36), lg.pin("1")); s.wire((22.86, 66.04), r2.pin("1"))
    s.wire(r2.pin("2"), (76.2, 66.04), c2.pin("1"))
    s.wire(lg.pin("2"), (86.36, 86.36)); s.wire(c1.pin("2"), (86.36, 55.88), (86.36, 86.36)); s.wire(c2.pin("2"), (76.2, 78.74), (86.36, 78.74))
    s.gnd((86.36, 86.36)); s.dot((22.86, 66.04), (86.36, 78.74), (22.86, 86.36))
    s.box((60.96, 38.1), (66.04, 93.98), dashed=True)
    s.text("connector", (58.42, 36.83), size=1.27)
    s.label("DRV_GND", (25.4, 86.36)); s.label("QUIET_RX", (66.04, 66.04))
    note(s, "the 8 load currents return through the ground pin: V = L·di/dt shifts the driver's ground,\n"
            "and the quiet line (driven 'low' from that ground) shows it: 1.7 V with 1 pin, 0.8 V with 4", (17.78, 101.6))
    return s


# ---------------------------------------------------------------------------- Q1.69
def q69():
    s = kisch.Schematic("q1_69", "Q1.69 loaded potentiometer")
    v = s.part("Simulation_SPICE:VDC", "V1", "10V", (22.86, 55.88))
    rv = s.part("Device:R_Potentiometer", "RV1", "10k lin", (45.72, 55.88), ref_at=(38.1, 54.61), val_at=(38.1, 57.15), justify="right")
    rl = s.part("Device:R", "R1", "load 10k", (66.04, 63.5))
    s.wire(v.pin("1"), (22.86, 45.72), (45.72, 45.72), rv.pin("1"))
    s.wire(rv.pin("3"), (45.72, 71.12)); s.wire(v.pin("2"), (22.86, 71.12), (66.04, 71.12), rl.pin("2"))
    s.wire(rv.pin("2"), (66.04, 55.88), rl.pin("1"))
    s.gnd((22.86, 71.12)); s.dot((45.72, 71.12))
    s.label("WIPER", (55.88, 55.88))
    note(s, "unloaded: V = 10 V × x;  with load R_L the lower part is shunted:\n"
            "x = 50 %: 4.00 V instead of 5.00 V (10 k load)\n"
            "buffer the wiper or use R_L ≥ 10 × R_pot", (17.78, 85.09))
    return s


# ---------------------------------------------------------------------------- Q1.70
def q70():
    s = kisch.Schematic("q1_70", "Q1.70 relay vs zero-cross SSR")
    v = s.part("Simulation_SPICE:VSIN", "V1", "230Vrms 50Hz", (12.7, 55.88))
    sw = s.part("Switch:SW_SPST", "K1", "relay / SSR", (27.94, 43.18), ref_at=(27.94, 39.37), val_at=(27.94, 46.99))
    r1 = s.part("Device:R", "R1", "1Ω line", (48.26, 43.18), rot=90, ref_at=(48.26, 39.37), val_at=(48.26, 46.99))
    br = s.part("Device:D_Bridge_+-AA", "D1", "bridge", (66.04, 55.88), ref_at=(73.66, 48.26), val_at=(73.66, 50.8))
    c1 = s.part("Device:C_Polarized", "C1", "22µF 400V", (86.36, 63.5))
    rl = s.part("Device:R", "R2", "3.3k load", (99.06, 63.5))
    s.wire(v.pin("1"), (12.7, 43.18), sw.pin("1")); s.wire(sw.pin("2"), r1.pin("1"))
    s.wire(r1.pin("2"), (66.04, 43.18), br.pin("3"))
    s.wire(v.pin("2"), (12.7, 68.58), (66.04, 68.58), br.pin("4"))
    s.wire(br.pin("+"), (99.06, 55.88), rl.pin("1")); s.wire((86.36, 55.88), c1.pin("1"))
    s.wire(br.pin("-"), (58.42, 76.2), (99.06, 76.2), rl.pin("2")); s.wire(c1.pin("2"), (86.36, 76.2))
    s.dot((86.36, 55.88), (86.36, 76.2))
    s.gnd((58.42, 76.2)); s.dot((58.42, 76.2))
    note(s, "relay closing at the 325 V peak: the empty 22 µF is a short → ≈ 200 A spike (contact welding)\n"
            "zero-cross SSR closes at 0 V: the capacitor charges with the sine → about 2 A", (12.7, 86.36))
    return s


BUILD.update({66: q66, 67: q67, 68: q68, 69: q69, 70: q70})

# ---------------------------------------------------------------------------- Q1.71
def q71():
    s = kisch.Schematic("q1_71", "Q1.71 feedback divider tolerance")
    u = s.part("Simulation_SPICE:VDC", "U1", "REG out (Vref 0.8V ±1%)", (20.32, 58.42))
    r1 = s.part("Device:R", "R1", "75k 1%", (48.26, 50.8))
    r2 = s.part("Device:R", "R2", "24k 1%", (48.26, 66.04))
    rl = s.part("Device:R", "R3", "load", (68.58, 58.42))
    s.wire(u.pin("1"), (20.32, 43.18), (68.58, 43.18), rl.pin("1")); s.wire((48.26, 43.18), r1.pin("1"))
    s.wire(r1.pin("2"), r2.pin("1")); s.wire((48.26, 58.42), (58.42, 58.42))
    s.wire(r2.pin("2"), (48.26, 73.66)); s.wire(rl.pin("2"), (68.58, 73.66)); s.wire(u.pin("2"), (20.32, 73.66))
    s.gnd((20.32, 73.66)); s.gnd((48.26, 73.66)); s.gnd((68.58, 73.66))
    s.dot((48.26, 43.18), (48.26, 58.42))
    s.label("FB", (58.42, 58.42)); s.label("VOUT", (55.88, 43.18))
    note(s, "V_OUT = V_ref (1 + R1/R2) = 0.8 × (1 + 75/24) = 3.30 V (both E24 values)\n"
            "worst case: 1 % parts → 3.22-3.38 V;  5 % parts → 3.03-3.60 V", (17.78, 86.36))
    return s


# ---------------------------------------------------------------------------- Q1.72
def q72():
    s = kisch.Schematic("q1_72", "Q1.72 SMD resistor power")
    v = s.part("Simulation_SPICE:VDC", "V1", "12V", (25.4, 55.88))
    r1 = s.part("Device:R", "R1", "330Ω 2512 1W", (48.26, 55.88))
    s.wire(v.pin("1"), (25.4, 45.72), (48.26, 45.72), r1.pin("1"))
    s.wire(v.pin("2"), (25.4, 66.04), (48.26, 66.04), r1.pin("2"))
    s.gnd((25.4, 66.04)); s.dot((25.4, 66.04))
    note(s, "P = V²/R = 144/330 = 0.44 W\n"
            "0603 (0.1 W): ~400 °C;  1206 (0.25 W): ~173 °C;  2512 (1 W): ~62 °C\n"
            "derate: use ≤ 50-60 % of the rating at the real ambient", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q1.73
def q73():
    s = kisch.Schematic("q1_73", "Q1.73 divider TCR")
    v = s.part("Simulation_SPICE:VDC", "V1", "10V", (25.4, 58.42))
    rn = s.part("Device:R", "R1", "90k", (48.26, 50.8))
    rb = s.part("Device:R", "R2", "10k", (48.26, 66.04))
    s.wire(v.pin("1"), (25.4, 43.18), (48.26, 43.18), rn.pin("1")); s.wire(rn.pin("2"), rb.pin("1"))
    s.wire((48.26, 58.42), (60.96, 58.42))
    s.wire(rb.pin("2"), (48.26, 73.66)); s.wire(v.pin("2"), (25.4, 73.66), (48.26, 73.66))
    s.gnd((25.4, 73.66)); s.dot((25.4, 73.66), (48.26, 58.42))
    s.box((43.18, 45.72), (55.88, 69.85), dashed=True)
    s.text("ideally one thin-film network", (40.64, 43.18 - 2.54), size=1.27)
    s.label("VOUT", (60.96, 58.42))
    note(s, "ratio = R2/(R1 + R2) = 0.1000\n"
            "only the TCR difference between R1 and R2 moves it\n"
            "±100 ppm/°C opposite: -1.07 % at 85 °C\n"
            "network with 2 ppm/°C tracking: -0.011 %", (17.78, 91.44))
    return s


# ---------------------------------------------------------------------------- Q1.74
def q74():
    s = kisch.Schematic("q1_74", "Q1.74 MLCC DC bias")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "SW node 12V 500kHz", (20.32, 58.42))
    l1 = s.part("Device:L", "L1", "4.7µH (1A p-p ripple)", (40.64, 45.72), rot=90, ref_at=(40.64, 41.91), val_at=(40.64, 49.53))
    c1 = s.part("Device:C", "C1", "10µF 6.3V X5R 0603", (58.42, 58.42))
    rl = s.part("Device:R", "R1", "load", (93.98, 58.42))
    s.wire(v.pin("1"), (20.32, 45.72), l1.pin("1")); s.wire(l1.pin("2"), (93.98, 45.72), rl.pin("1")); s.wire((58.42, 45.72), c1.pin("1"))
    for p in (c1.pin("2"), rl.pin("2")):
        s.wire(p, (p[0], 68.58)); s.gnd((p[0], 68.58))
    s.gnd(v.pin("2")); s.dot((58.42, 45.72))
    s.label("VOUT_5V", (63.5, 45.72))
    note(s, "ripple ΔV = ΔI / (8 f C): 1 A / (8 × 500 kHz × 10 µF) = 25 mV p-p\n"
            "at 5 V DC bias this X5R part keeps only ≈ 3.3 µF → 76 mV p-p\n"
            "fix: higher voltage rating, larger case (1206), or more capacitors", (17.78, 81.28))
    return s


# ---------------------------------------------------------------------------- Q1.75
def q75():
    s = kisch.Schematic("q1_75", "Q1.75 I2C pull-up")
    s.part("power:+3V3", "#PWR10", "+3V3", (40.64, 33.02), ref_at=(40.64, 27.5), val_at=(40.64, 29.21), hide_ref=True, justify="")
    rp = s.part("Device:R", "R1", "4.7k (472)", (40.64, 40.64))
    cb = s.part("Device:C", "C1", "200pF bus", (60.96, 58.42))
    q1 = s.part("Device:Q_NMOS", "Q1", "open-drain", (38.1, 63.5), ref_at=(45.72, 62.23), val_at=(45.72, 64.77))
    s.wire((40.64, 33.02), rp.pin("1")); s.wire(rp.pin("2"), (40.64, 50.8)); s.wire((40.64, 50.8), q1.pin("D"))
    s.wire((40.64, 50.8), (73.66, 50.8)); s.wire((60.96, 50.8), cb.pin("1"))
    s.wire(q1.pin("S"), (40.64, 73.66)); s.gnd((40.64, 73.66)); s.wire(cb.pin("2"), (60.96, 73.66)); s.gnd((60.96, 73.66))
    s.wire(q1.pin("G"), (25.4, 63.5)); s.label("SDA_OUT", (25.4, 63.5), angle=180, justify="right bottom")
    s.dot((40.64, 50.8), (60.96, 50.8))
    s.label("SDA", (73.66, 50.8))
    note(s, "rise time (30-70 %) = 0.847 R C: 1 k → 170 ns, 4.7 k → 800 ns, 47 k → 8 µs\n"
            "\"472\" = 47 × 10² = 4.7 kΩ;  \"473\" = 47 kΩ;  \"4701\" = 4.70 kΩ (1 %)", (17.78, 86.36))
    return s


BUILD.update({71: q71, 72: q72, 73: q73, 74: q74, 75: q75})

def main(nums):
    KDIR.mkdir(parents=True, exist_ok=True)
    SVGDIR.mkdir(parents=True, exist_ok=True)
    for n in nums:
        s = BUILD[n]()
        p = s.save(KDIR / f"q1_{n}.kicad_sch")
        rpt = kisch.erc(p)
        bad = [l for l in rpt.splitlines() if "pin_not_connected" in l or "unconnected" in l.lower()
               or "wire_dangling" in l or "label_dangling" in l]
        kisch.export_svg(s, p, SVGDIR / f"q1_{n}.svg")
        print(f"Q1.{n}: wrote {p.name} + svg; ERC connectivity issues: {len(bad)}")
        for l in bad:
            print("    ", l)


if __name__ == "__main__":
    main([int(a) for a in sys.argv[1:]] or sorted(BUILD))
