"""Generate the KiCad schematics for part 5 ("Circuit Diagram") of the Chapter 8 questions.

    python schematics/make_schematics_ch08.py          # all
    python schematics/make_schematics_ch08.py 2 9      # only Q8.2 and Q8.9

Writes schematics/kicad/q8_N.kicad_sch (open in KiCad 10) and the cropped
SVG render diagrams/schematics/q8_N.svg used by the book.  Each sheet is run
through KiCad ERC; unconnected pins are reported.
"""
import sys
from pathlib import Path

import kisch

HERE = Path(__file__).resolve().parent
KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)   # dark blue note colour (r, g, b)
CH = 8


def note(s, txt, at, **kw):
    s.text(txt, at, size=1.27, color=NOTE, italic=True, **kw)


def pwr(s, sym, at):
    """Power-flag symbol (power:+15V, power:-15V, ...) at a pin or wire end."""
    n = s.nref.get("#PWR", 0) + 1
    s.nref["#PWR"] = n
    name = sym.split(":")[1]
    up = not name.startswith("-")
    s.part(sym, f"#PWR0{n}", name, at, 0, ref_at=(at[0], at[1] + 5),
           val_at=(at[0], at[1] - 3.8) if up else (at[0], at[1] + 3.8), hide_ref=True, justify="")
    return at


def opamp(s, ref, val, at, supplies=True, val_at=None):
    """SPICE op-amp symbol: '+' input top-left, '-' bottom-left, output right; rails to +/-15 V flags."""
    u = s.part("Simulation_SPICE:OPAMP", ref, val, at, ref_at=(at[0] + 2.54, at[1] - 6.35),
               val_at=val_at or (at[0] + 2.54, at[1] + 6.35))
    if supplies:
        pwr(s, "power:+15V", u.pin("V+"))
        pwr(s, "power:-15V", u.pin("V-"))
    return u


def noninv(s, ref, val, at, rg, rf, rgref="R10", rfref="R11", gnd=True, supplies=True):
    """Non-inverting stage: op-amp at `at`, Rg from the - input to GND, Rf to the output.
    Returns (plus_input_pin, output_end) where output_end is 7.62 mm right of the output pin."""
    x, y = at
    u = opamp(s, ref, val, at, supplies=supplies)
    g = s.part("Device:R", rgref, rg, (x - 12.7, y + 17.78), ref_at=(x - 15.24, y + 16.51),
               val_at=(x - 15.24, y + 19.05), justify="right")
    f = s.part("Device:R", rfref, rf, (x, y + 13.97), rot=90, ref_at=(x - 1.27, y + 17.78), val_at=(x + 5.08, y + 17.78))
    s.wire(u.pin("-"), (x - 12.7, y + 2.54), g.pin("1"))
    s.wire((x - 12.7, y + 13.97), f.pin("1")); s.wire(f.pin("2"), (x + 10.16, y + 13.97), (x + 10.16, y))
    s.wire(u.pin(""), (x + 15.24, y)); s.dot((x - 12.7, y + 13.97), (x + 10.16, y))
    s.wire(g.pin("2"), (x - 12.7, y + 24.13))
    if gnd:
        s.gnd((x - 12.7, y + 24.13))
    return u.pin("+"), (x + 15.24, y)


BUILD = {}


# ---------------------------------------------------------------------------- Q8.1
def q1():
    s = kisch.Schematic("q8_1", "Q8.1 Johnson noise of a resistor")
    r = s.part("Device:R", "R1", "10k (noiseless)", (50.8, 40.64))
    vn = s.part("Simulation_SPICE:VTRNOISE", "V1", "e_n = 12.8 nV/√Hz", (50.8, 58.42),
                ref_at=(55.88, 57.15), val_at=(55.88, 59.69))
    s.wire(r.pin("2"), vn.pin("1"))
    s.wire(r.pin("1"), (50.8, 30.48), (68.58, 30.48))
    s.wire(vn.pin("2"), (50.8, 71.12)); s.gnd((50.8, 71.12))
    s.label("VN", (68.58, 30.48))
    s.box((40.64, 25.4), (76.2, 66.04), dashed=True)
    note(s, "one real 10 kΩ resistor =\nnoiseless R + noise source", (40.64, 22.86))
    note(s, "4kT = 1.65e-20 J at 25 °C\ne_n = √(4kTR) = 12.8 nV/√Hz\n"
            "B = 10 kHz: 1.28 µV rms\np-p ≈ 6 × rms (Gaussian)", (81.28, 45.72))
    return s


# ---------------------------------------------------------------------------- Q8.2
def q2():
    s = kisch.Schematic("q8_2", "Q8.2 shot noise vs Johnson noise")
    i1 = s.part("Simulation_SPICE:IDC", "I1", "1µA (photocurrent)", (30.48, 53.34),
                ref_at=(15.24, 52.07), val_at=(15.24, 54.61), justify="right")
    i2 = s.part("Simulation_SPICE:ITRNOISE", "I2", "√(2qI) = 0.57pA/√Hz", (50.8, 53.34),
                ref_at=(53.34, 64.77), val_at=(53.34, 67.31))
    r = s.part("Device:R", "R1", "100k", (76.2, 53.34))
    s.wire(i1.pin("1"), (30.48, 40.64), (76.2, 40.64), r.pin("1"))
    s.wire(i2.pin("1"), (50.8, 40.64))
    s.wire(i1.pin("2"), (30.48, 71.12), (76.2, 71.12), r.pin("2"))
    s.wire(i2.pin("2"), (50.8, 71.12))
    s.dot((50.8, 40.64), (50.8, 71.12), (30.48, 71.12)); s.gnd((30.48, 71.12))
    s.wire((76.2, 40.64), (88.9, 40.64)); s.dot((76.2, 40.64)); s.label("VOUT", (88.9, 40.64))
    note(s, "R1 Johnson: √(4kTR) = 40.6 nV/√Hz\nshot × R1: 57 nV/√Hz at 1 µA\n"
            "equal when I·R = 2kT/q = 51 mV", (40.64, 81.28))
    return s


# ---------------------------------------------------------------------------- Q8.3
def q3():
    s = kisch.Schematic("q8_3", "Q8.3 1/f noise of a current-sense amplifier")
    rs = s.part("Device:R_Shunt", "RS1", "100µΩ", (25.4, 55.88), ref_at=(15.24, 54.61),
                val_at=(15.24, 57.15), justify="right")
    vn = s.part("Simulation_SPICE:VTRNOISE", "V1", "e_n(f)", (45.72, 45.72), rot=90,
                ref_at=(45.72, 39.37), val_at=(45.72, 52.07))
    u = opamp(s, "U1", "amp", (71.12, 48.26))
    r1 = s.part("Device:R", "R1", "1k", (55.88, 68.58))
    r2 = s.part("Device:R", "R2", "100k", (71.12, 63.5), rot=90, ref_at=(66.04, 67.31), val_at=(73.66, 67.31))
    s.wire(rs.pin("1"), (25.4, 33.02), (17.78, 33.02))
    s.label("PACK-", (17.78, 33.02), angle=180, justify="right bottom")
    s.wire(rs.pin("4"), (25.4, 76.2), (17.78, 76.2))
    s.label("LOAD-", (17.78, 76.2), angle=180, justify="right bottom")
    s.wire(rs.pin("2"), (35.56, 53.34), (35.56, 45.72), vn.pin("1"))
    s.wire(vn.pin("2"), (58.42, 45.72), u.pin("+"))
    s.wire(u.pin("-"), (55.88, 50.8), r1.pin("1"))
    s.wire(r1.pin("2"), (55.88, 76.2))
    s.wire(rs.pin("3"), (35.56, 58.42), (35.56, 76.2), (55.88, 76.2))
    s.wire((55.88, 63.5), r2.pin("1")); s.wire(r2.pin("2"), (86.36, 63.5), (86.36, 48.26))
    s.wire(u.pin(""), (93.98, 48.26)); s.dot((86.36, 48.26), (55.88, 63.5))
    s.label("ADC", (93.98, 48.26)); s.gnd((55.88, 76.2)); s.dot((55.88, 76.2))
    note(s, "e_n = 10 nV/√Hz × √(1 + 100 Hz / f)\n0.1-10 Hz: 0.22 µV rms\n1-10 kHz: 0.96 µV rms",
         (66.04, 81.28))
    return s


# ---------------------------------------------------------------------------- Q8.4
def q4():
    s = kisch.Schematic("q8_4", "Q8.4 burst noise")
    vb = s.part("Simulation_SPICE:VTRRANDOM", "V1", "5µV telegraph", (30.48, 66.04),
                ref_at=(15.24, 64.77), val_at=(15.24, 67.31), justify="right")
    vw = s.part("Simulation_SPICE:VTRNOISE", "V2", "10nV/√Hz", (30.48, 48.26),
                ref_at=(15.24, 46.99), val_at=(15.24, 49.53), justify="right")
    u = opamp(s, "U1", "×101", (60.96, 45.72))
    r1 = s.part("Device:R", "R1", "1k", (45.72, 66.04))
    r2 = s.part("Device:R", "R2", "100k", (60.96, 60.96), rot=90, ref_at=(55.88, 64.77), val_at=(63.5, 64.77))
    s.wire(vb.pin("1"), vw.pin("2"))
    s.wire(vw.pin("1"), (30.48, 33.02), (48.26, 33.02), (48.26, 43.18), u.pin("+"))
    s.wire(vb.pin("2"), (30.48, 76.2), (45.72, 76.2), r1.pin("2"))
    s.wire(u.pin("-"), (45.72, 48.26), r1.pin("1")); s.wire((45.72, 60.96), r2.pin("1"))
    s.wire(r2.pin("2"), (76.2, 60.96), (76.2, 45.72)); s.wire(u.pin(""), (83.82, 45.72))
    s.dot((45.72, 60.96), (76.2, 45.72), (30.48, 76.2)); s.gnd((30.48, 76.2))
    s.label("VOUT", (83.82, 45.72))
    note(s, "input-referred model of a noisy op-amp:\nrandom 5 µV steps, mean dwell 5 ms\n"
            "+ 10 nV/√Hz white, B = 10 kHz", (50.8, 83.82))
    return s


# ---------------------------------------------------------------------------- Q8.5
def q5():
    s = kisch.Schematic("q8_5", "Q8.5 mains pickup via stray capacitance")
    v = s.part("Simulation_SPICE:VSIN", "V1", "230V 50Hz", (25.4, 55.88), ref_at=(12.7, 54.61),
               val_at=(12.7, 57.15), justify="right")
    xs = [50.8, 81.28, 111.76]
    cv = ["1pF stray", "1pF stray", "0.01pF"]
    rv = ["1M", "10k", "1M"]
    lb = ["HI_Z", "LOW_Z", "SHIELDED"]
    s.wire(v.pin("1"), (25.4, 33.02), (xs[2], 33.02))
    s.wire(v.pin("2"), (25.4, 81.28), (xs[2], 81.28))
    for k, x in enumerate(xs):
        c = s.part("Device:C", f"C{k+1}", cv[k], (x, 43.18))
        r = s.part("Device:R", f"R{k+1}", rv[k], (x, 66.04))
        s.wire((x, 33.02), c.pin("1")); s.wire(c.pin("2"), r.pin("1")); s.wire(r.pin("2"), (x, 81.28))
        s.wire((x, 53.34), (x + 7.62, 53.34)); s.label(lb[k], (x + 7.62, 53.34)); s.dot((x, 53.34))
    s.dot((xs[0], 33.02), (xs[1], 33.02), (xs[0], 81.28), (xs[1], 81.28), (25.4, 81.28)); s.gnd((25.4, 81.28))
    s.box((104.14, 36.83), (127.0, 49.53), dashed=True)
    note(s, "grounded shield / guard:\n~1 % of the coupling left", (104.14, 92.71))
    note(s, "I = 2π·50 Hz·1 pF·230 V = 72 nA rms\n1 MΩ node: 72 mV  |  10 kΩ node: 0.72 mV", (40.64, 92.71))
    return s


BUILD.update({1: q1, 2: q2, 3: q3, 4: q4, 5: q5})


# ---------------------------------------------------------------------------- Q8.6
def q6():
    s = kisch.Schematic("q8_6", "Q8.6 SNR with source and amplifier noise")
    v = s.part("Simulation_SPICE:VSIN", "V1", "2µV rms 100Hz", (20.32, 55.88), ref_at=(7.62, 54.61),
               val_at=(7.62, 57.15), justify="right")
    r = s.part("Device:R", "RS", "5k", (35.56, 43.18), rot=90, ref_at=(35.56, 38.1), val_at=(35.56, 48.26))
    e = s.part("Simulation_SPICE:VTRNOISE", "V2", "e_n 4nV/√Hz", (53.34, 43.18), rot=90,
               ref_at=(53.34, 36.83), val_at=(53.34, 49.53))
    s.wire(v.pin("1"), (20.32, 43.18), r.pin("1")); s.wire(r.pin("2"), e.pin("2"))
    pin, out = noninv(s, "U1", "noiseless ×100", (83.82, 45.72), "1k", "99k")
    s.wire(e.pin("1"), (68.58, 43.18), pin)
    s.wire(v.pin("2"), (20.32, 68.58)); s.gnd((20.32, 68.58))
    s.label("VOUT", out)
    note(s, "B = 1 kHz\nsource: √(4kT·5k) = 9.07 nV/√Hz\ntotal √(9.07² + 4²) = 9.92 nV/√Hz\n"
            "noise 314 nV rms → SNR = 16.1 dB", (33.02, 86.36))
    return s


# ---------------------------------------------------------------------------- Q8.7
def q7():
    s = kisch.Schematic("q8_7", "Q8.7 noise figure versus source resistance")
    r = s.part("Device:R", "RS", "100Ω…100k", (30.48, 55.88), ref_at=(17.78, 54.61), val_at=(17.78, 57.15), justify="right")
    i = s.part("Simulation_SPICE:ITRNOISE", "I1", "i_n 1pA/√Hz", (45.72, 55.88), ref_at=(48.26, 64.77), val_at=(48.26, 67.31))
    e = s.part("Simulation_SPICE:VTRNOISE", "V1", "e_n 4nV/√Hz", (58.42, 43.18), rot=90,
               ref_at=(58.42, 36.83), val_at=(58.42, 49.53))
    s.wire(r.pin("1"), (30.48, 43.18), e.pin("2")); s.wire(i.pin("1"), (45.72, 43.18)); s.dot((45.72, 43.18))
    s.wire(r.pin("2"), (30.48, 71.12), (45.72, 71.12), i.pin("2")); s.gnd((30.48, 71.12)); s.dot((30.48, 71.12))
    pin, out = noninv(s, "U1", "noiseless", (86.36, 45.72), "1k", "9k")
    s.wire(e.pin("1"), (71.12, 43.18), pin); s.label("VOUT", out)
    note(s, "NF = 10 log[1 + (e_n² + i_n²R_s²) / 4kTR_s]\nminimum at R_s = e_n/i_n = 4 kΩ: 1.76 dB", (20.32, 86.36))
    return s


# ---------------------------------------------------------------------------- Q8.8
def q8():
    s = kisch.Schematic("q8_8", "Q8.8 loss before or after the LNA")
    v = s.part("Simulation_SPICE:VSIN", "V1", "antenna", (15.24, 55.88), ref_at=(2.54, 54.61),
               val_at=(2.54, 57.15), justify="right")
    rs = s.part("Device:R", "RS", "50Ω", (27.94, 43.18), rot=90, ref_at=(27.94, 38.1), val_at=(27.94, 48.26))
    pa = s.part("Device:R", "R1", "150Ω", (38.1, 55.88), ref_at=(35.56, 54.61), val_at=(35.56, 57.15), justify="right")
    ps = s.part("Device:R", "R2", "37.4Ω", (48.26, 43.18), rot=90, ref_at=(48.26, 38.1), val_at=(48.26, 48.26))
    pb = s.part("Device:R", "R3", "150Ω", (58.42, 55.88), ref_at=(60.96, 54.61), val_at=(60.96, 57.15))
    rt = s.part("Device:R", "RT", "50Ω", (68.58, 55.88), ref_at=(71.12, 54.61), val_at=(71.12, 57.15))
    s.wire(v.pin("1"), (15.24, 43.18), rs.pin("1")); s.wire(rs.pin("2"), ps.pin("1")); s.wire((38.1, 43.18), pa.pin("1"))
    s.wire(ps.pin("2"), (68.58, 43.18), rt.pin("1")); s.wire((58.42, 43.18), pb.pin("1"))
    s.dot((38.1, 43.18), (58.42, 43.18), (68.58, 43.18))
    for x, pp in ((38.1, pa), (58.42, pb), (68.58, rt)):
        s.wire(pp.pin("2"), (x, 68.58))
    s.wire(v.pin("2"), (15.24, 68.58), (68.58, 68.58)); s.dot((15.24, 68.58), (38.1, 68.58), (58.42, 68.58)); s.gnd((15.24, 68.58))
    s.box((33.02, 35.56), (63.5, 63.5), dashed=True)
    note(s, "6 dB pad = cable loss", (33.02, 33.02))
    e = s.part("Simulation_SPICE:VTRNOISE", "V2", "e_n", (78.74, 43.18), rot=90, ref_at=(78.74, 36.83), val_at=(78.74, 49.53))
    s.wire((68.58, 43.18), e.pin("2"))
    pin, out = noninv(s, "U1", "LNA 20 dB", (106.68, 45.72), "100", "1.9k")
    s.wire(e.pin("1"), (91.44, 43.18), pin)
    ro = s.part("Device:R", "RO", "50Ω", (128.27, 45.72), rot=90, ref_at=(128.27, 40.64), val_at=(128.27, 50.8))
    rl = s.part("Device:R", "RL", "50Ω", (137.16, 55.88), ref_at=(139.7, 54.61), val_at=(139.7, 57.15))
    s.wire(out, ro.pin("1")); s.wire(ro.pin("2"), (137.16, 45.72), rl.pin("1")); s.wire(rl.pin("2"), (137.16, 68.58))
    s.gnd((137.16, 68.58)); s.wire((137.16, 45.72), (144.78, 45.72)); s.dot((137.16, 45.72)); s.label("RX", (144.78, 45.72))
    note(s, "as drawn (pad first): NF = 7.04 dB\nLNA first, pad after: 1.15 dB   (LNA alone 1.05 dB)\n"
            "Friis: F = F1 + (F2 - 1)/G1", (20.32, 88.9))
    return s


# ---------------------------------------------------------------------------- Q8.9
def q9():
    s = kisch.Schematic("q8_9", "Q8.9 Y-factor noise measurement")
    r = s.part("Device:R", "RS", "1k", (30.48, 55.88), ref_at=(15.24, 54.61), val_at=(15.24, 57.15), justify="right")
    e = s.part("Simulation_SPICE:VTRNOISE", "V1", "amp e_n 1nV/√Hz", (50.8, 43.18), rot=90,
               ref_at=(50.8, 36.83), val_at=(50.8, 49.53))
    s.wire(r.pin("1"), (30.48, 43.18), e.pin("2")); s.wire(r.pin("2"), (30.48, 68.58)); s.gnd((30.48, 68.58))
    s.box((22.86, 48.26), (38.1, 63.5), dashed=True)
    note(s, "R_S at 296 K (hot)\nthen dipped in LN2 (77 K)", (10.16, 83.82))
    pin, out = noninv(s, "U1", "noiseless ×100", (81.28, 45.72), "1k", "99k")
    s.wire(e.pin("1"), (66.04, 43.18), pin); s.label("TO_RMS_METER", out)
    note(s, "Y = P_hot / P_cold = 3.32\nT_e = (T_h - Y·T_c)/(Y - 1) = 17 K\nNF = 10 log(1 + T_e/290) = 0.25 dB",
         (58.42, 83.82))
    return s


# ---------------------------------------------------------------------------- Q8.10
def q10():
    s = kisch.Schematic("q8_10", "Q8.10 shunt current-sense noise")
    i = s.part("Simulation_SPICE:IDC", "I1", "1A load", (20.32, 55.88), ref_at=(7.62, 54.61), val_at=(7.62, 57.15), justify="right")
    rs = s.part("Device:R_Shunt", "RS1", "10mΩ", (38.1, 55.88), ref_at=(27.94, 59.69), val_at=(27.94, 62.23), justify="right")
    s.wire(i.pin("1"), (20.32, 43.18), (38.1, 43.18), rs.pin("1")); s.wire(rs.pin("4"), (38.1, 68.58), (20.32, 68.58), i.pin("2"))
    s.gnd((20.32, 68.58)); s.dot((20.32, 68.58))
    e = s.part("Simulation_SPICE:VTRNOISE", "V1", "e_n 50nV/√Hz", (58.42, 43.18), rot=90,
               ref_at=(58.42, 36.83), val_at=(58.42, 49.53))
    s.wire(rs.pin("2"), (45.72, 53.34), (45.72, 43.18), e.pin("2"))
    s.wire(rs.pin("3"), (45.72, 58.42), (45.72, 68.58), (38.1, 68.58)); s.dot((38.1, 68.58))
    pin, out = noninv(s, "U1", "×50", (88.9, 45.72), "1k", "49k")
    s.wire(e.pin("1"), (73.66, 43.18), pin); s.label("ADC", out)
    note(s, "shunt Johnson: 12.8 pV/√Hz  |  amp: 50 nV/√Hz → NF = 71.8 dB\n"
            "10 kHz: 250 µV rms out = 0.50 mA rms apparent current; SNR at 1 A = 66 dB", (12.7, 88.9))
    return s


BUILD.update({6: q6, 7: q7, 8: q8, 9: q9, 10: q10})


# ---------------------------------------------------------------------------- T8.3 helper
def bjt_stage(name, title, rs, rbb, rc, iee, notes, rf=None, qval="β=100"):
    """CE stage with the BJT noise model: r_bb', base and collector shot-noise current sources."""
    s = kisch.Schematic(name, title)
    v = s.part("Simulation_SPICE:VSIN", "V1", "test", (17.78, 63.5), ref_at=(5.08, 62.23), val_at=(5.08, 64.77), justify="right")
    r1 = s.part("Device:R", "RS", rs, (25.4, 50.8), rot=90, ref_at=(25.4, 45.72), val_at=(25.4, 55.88))
    s.wire(v.pin("1"), (17.78, 50.8), r1.pin("1"))
    if rf:
        r2 = s.part("Device:R", "RF", rf, (35.56, 50.8), rot=90, ref_at=(35.56, 45.72), val_at=(35.56, 55.88))
        s.wire(r1.pin("2"), r2.pin("1")); last = r2.pin("2")
    else:
        last = r1.pin("2")
    rb = s.part("Device:R", "RBB", rbb, (45.72, 50.8), rot=90, ref_at=(45.72, 45.72), val_at=(45.72, 55.88))
    s.wire(last, rb.pin("1"))
    q = s.part("Simulation_SPICE:NPN", "Q1", qval, (66.04, 50.8), ref_at=(71.12, 49.53), val_at=(71.12, 52.07))
    s.wire(rb.pin("2"), q.pin("B")); s.dot((53.34, 50.8))
    rcp = s.part("Device:R", "RC", rc, (68.58, 33.02), ref_at=(71.12, 31.75), val_at=(71.12, 34.29))
    pwr(s, "power:+10V", (68.58, 25.4)); s.wire((68.58, 25.4), rcp.pin("1"))
    s.wire(rcp.pin("2"), q.pin("C"))
    inc = s.part("Simulation_SPICE:ITRNOISE", "I1", "√(2qI_C)", (86.36, 50.8), ref_at=(88.9, 49.53), val_at=(88.9, 52.07))
    s.wire((68.58, 40.64), (86.36, 40.64), inc.pin("1")); s.wire((86.36, 40.64), (93.98, 40.64))
    s.dot((68.58, 40.64), (86.36, 40.64)); s.label("VOUT", (93.98, 40.64))
    inb = s.part("Simulation_SPICE:ITRNOISE", "I2", "√(2qI_B)", (53.34, 58.42), ref_at=(40.64, 59.69), val_at=(40.64, 62.23), justify="right")
    s.wire((53.34, 50.8), inb.pin("1"))
    s.wire(inb.pin("2"), (53.34, 66.04), (86.36, 66.04)); s.wire(inc.pin("2"), (86.36, 66.04))
    s.wire(q.pin("E"), (68.58, 66.04))
    ce = s.part("Device:C_Polarized", "CE", "10F bypass", (60.96, 73.66), ref_at=(50.8, 72.39), val_at=(50.8, 74.93), justify="right")
    s.wire((60.96, 66.04), ce.pin("1")); s.wire(ce.pin("2"), (60.96, 81.28)); s.gnd((60.96, 81.28))
    ie = s.part("Simulation_SPICE:IDC", "I3", iee, (76.2, 76.2), ref_at=(78.74, 74.93), val_at=(78.74, 77.47))
    s.wire((76.2, 66.04), ie.pin("1")); s.dot((60.96, 66.04), (68.58, 66.04), (76.2, 66.04))
    pwr(s, "power:-10V", ie.pin("2"))
    s.wire(v.pin("2"), (17.78, 76.2)); s.gnd((17.78, 76.2))
    note(s, notes, (12.7, 96.52))
    return s


def q11():
    return bjt_stage("q8_11", "Q8.11 BJT noise model", "0 / 100k", "100Ω", "5V/I_C", "1.01·I_C",
                     "noise model: r_bb' Johnson (1.28 nV/√Hz), collector shot √(2qI_C), base shot √(2qI_B)\n"
                     "e_n: 4.59 / 1.90 / 1.38 nV/√Hz at 10 µA / 100 µA / 1 mA\n"
                     "i_n: 0.22 / 0.58 / 1.80 pA/√Hz")


def q12():
    return bjt_stage("q8_12", "Q8.12 optimum collector current for a 10k source", "10k", "100Ω", "5V/I_C", "1.01·I_C",
                     "R_s = 10 kΩ: I_C,opt = V_T·√β / R_s = 26 µA\n"
                     "NF: 1.30 dB (5 µA), 0.79 dB (25 µA), 1.20 dB (100 µA), 4.92 dB (1 mA)")


def q13():
    return bjt_stage("q8_13", "Q8.13 loudspeaker as microphone", "8Ω", "40Ω", "125Ω", "40.4mA",
                     "Q1 = 4 BJTs in parallel at 10 mA each (one shown); RF = series EMI resistor\n"
                     "input noise: 0.96 nV/√Hz (1 BJT) | 1.79 (1 BJT + 100 Ω) | 0.89 (4 BJTs + 10 Ω + bead)",
                     rf="10Ω")


def q14():
    s = kisch.Schematic("q8_14", "Q8.14 BJT current sink noise")
    vb = s.part("Simulation_SPICE:VDC", "V1", "V_BE + 1mA·R_E", (30.48, 63.5), ref_at=(17.78, 62.23), val_at=(17.78, 64.77), justify="right")
    q = s.part("Simulation_SPICE:NPN", "Q1", "β=100", (50.8, 50.8), ref_at=(55.88, 49.53), val_at=(55.88, 52.07))
    s.wire(vb.pin("1"), (30.48, 50.8), q.pin("B")); s.wire(vb.pin("2"), (30.48, 81.28)); s.gnd((30.48, 81.28))
    re = s.part("Device:R", "RE", "0…10k", (53.34, 68.58), ref_at=(55.88, 67.31), val_at=(55.88, 69.85))
    s.wire(q.pin("E"), re.pin("1")); s.wire(re.pin("2"), (53.34, 81.28)); s.gnd((53.34, 81.28))
    am = s.part("Device:Ammeter_DC", "M1", "I_OUT", (53.34, 33.02), ref_at=(43.18, 31.75), val_at=(43.18, 34.29), justify="right")
    pwr(s, "power:+15V", (53.34, 22.86)); s.wire((53.34, 22.86), am.pin("2")); s.wire(am.pin("1"), q.pin("C"))
    inc = s.part("Simulation_SPICE:ITRNOISE", "I1", "√(2qI_C)", (71.12, 53.34), ref_at=(73.66, 52.07), val_at=(73.66, 54.61))
    s.wire((53.34, 43.18), (71.12, 43.18), inc.pin("1")); s.wire(inc.pin("2"), (71.12, 60.96), (53.34, 60.96))
    s.dot((53.34, 43.18), (53.34, 60.96))
    note(s, "output noise at 1 mA: 18.4 pA/√Hz (R_E = 0), 10.9 (100 Ω), 4.02 (1 kΩ), 1.31 (10 kΩ)\n"
            "degeneration helps once I·R_E ≫ 2kT/q = 51 mV", (17.78, 93.98))
    return s


def q15():
    return bjt_stage("q8_15", "Q8.15 NF versus source resistance at 100 uA", "100Ω…1M", "100Ω", "50k", "101µA",
                     "I_C = 100 µA; measure NF at several R_s (the datasheet contour), then:\n"
                     "low R_s → e_n = 1.99 nV/√Hz; high R_s → i_n = 0.57 pA/√Hz; R_s,opt = 3.5 kΩ")


BUILD.update({11: q11, 12: q12, 13: q13, 14: q14, 15: q15})


# ---------------------------------------------------------------------------- T8.4 helper
def src_amp(name, title, rs, en, inn, notes, idc=None, amp="noiseless ×100", rf="99k"):
    """Noisy source R_S into an amplifier input modelled by e_n (series) and i_n (shunt) sources."""
    s = kisch.Schematic(name, title)
    r = s.part("Device:R", "RS", rs, (30.48, 55.88), ref_at=(17.78, 54.61), val_at=(17.78, 57.15), justify="right")
    i = s.part("Simulation_SPICE:ITRNOISE", "I1", inn, (45.72, 55.88), ref_at=(48.26, 64.77), val_at=(48.26, 67.31))
    e = s.part("Simulation_SPICE:VTRNOISE", "V1", en, (66.04, 43.18), rot=90, ref_at=(66.04, 36.83), val_at=(66.04, 49.53))
    s.wire(r.pin("1"), (30.48, 43.18), e.pin("2")); s.wire(i.pin("1"), (45.72, 43.18)); s.dot((45.72, 43.18))
    s.wire(r.pin("2"), (30.48, 71.12), (45.72, 71.12), i.pin("2")); s.gnd((30.48, 71.12)); s.dot((30.48, 71.12))
    if idc:
        g = s.part("Simulation_SPICE:IDC", "I2", idc, (55.88, 55.88), ref_at=(58.42, 59.69), val_at=(58.42, 62.23))
        s.wire(g.pin("1"), (55.88, 43.18)); s.wire(g.pin("2"), (55.88, 71.12), (45.72, 71.12)); s.dot((55.88, 43.18), (45.72, 71.12))
    pin, out = noninv(s, "U1", amp, (93.98, 45.72), "1k", rf)
    s.wire(e.pin("1"), (78.74, 43.18), pin); s.label("VOUT", out)
    note(s, notes, (17.78, 88.9))
    return s


def q16():
    return src_amp("q8_16", "Q8.16 BJT vs JFET input stage", "100Ω…10M", "e_n", "i_n",
                   "BJT: e_n = 1 nV/√Hz, i_n = 1.8 pA/√Hz   |   JFET: e_n = 4 nV/√Hz, i_n = 5 fA/√Hz\n"
                   "crossover R_s = 2.1 kΩ; at 1 MΩ: BJT 1808 nV/√Hz, JFET 129 nV/√Hz")


def q17():
    return src_amp("q8_17", "Q8.17 JFET gate leakage on a 10 G source", "10G", "5nV/√Hz", "√(2qI_G)",
                   "I_G = 1 pA at 25 °C, doubles every 10 °C → 64 pA at 85 °C\n"
                   "offset I_G·R_S: 0.01 V → 0.64 V;  noise 14.1 → 47.1 µV/√Hz", idc="I_G gate leak",
                   amp="JFET-input ×1", rf="0Ω")


def q18():
    return bjt_stage("q8_18", "Q8.18 battery-powered BJT front end", "1k", "100Ω", "5V/I_C", "1.01·I_C",
                     "1 kΩ source: I_C,opt = 257 µA; at 3 V supply and a 230 mAh cell:\n"
                     "10 µA: 6.29 nV/√Hz, 23 000 h | 100 µA: 4.73 nV/√Hz, 2300 h | 1 mA: 4.91 nV/√Hz, 230 h")


def q19():
    s = kisch.Schematic("q8_19", "Q8.19 paralleled BJTs with emitter ballast")
    vb = s.part("Simulation_SPICE:VDC", "V1", "0.7V", (15.24, 60.96), ref_at=(2.54, 59.69), val_at=(2.54, 62.23), justify="right")
    s.wire(vb.pin("2"), (15.24, 73.66)); s.gnd((15.24, 73.66))
    xs = [35.56, 55.88, 76.2, 96.52]; dvb = ["-6mV", "-2mV", "+2mV", "+6mV"]
    s.wire(vb.pin("1"), (15.24, 40.64), (xs[-1] - 5.08, 40.64))
    pwr(s, "power:+5V", (38.1, 27.94)); s.wire((38.1, 27.94), (38.1, 33.02), (xs[-1] + 2.54, 33.02))
    for k, x in enumerate(xs):
        q = s.part("Simulation_SPICE:NPN", f"Q{k+1}", dvb[k], (x, 50.8), ref_at=(x + 5.08, 45.72), val_at=(x + 5.08, 48.26))
        s.wire((x - 5.08, 40.64), q.pin("B")); s.wire((x + 2.54, 33.02), q.pin("C"))
        re = s.part("Device:R", f"R{k+1}", "0/1/4.7Ω", (x + 2.54, 63.5), ref_at=(x + 5.08, 62.23), val_at=(x + 5.08, 64.77))
        s.wire(q.pin("E"), re.pin("1")); s.wire(re.pin("2"), (x + 2.54, 73.66))
        if k:
            s.dot((x + 2.54, 33.02))
        if k < 3:
            s.dot((x - 5.08, 40.64))
    s.dot((38.1, 33.02))
    s.wire((xs[0] + 2.54, 73.66), (xs[-1] + 2.54, 73.66))
    ie = s.part("Simulation_SPICE:IDC", "I1", "40.4mA", (68.58, 83.82), ref_at=(71.12, 82.55), val_at=(71.12, 85.09))
    s.wire((68.58, 73.66), ie.pin("1")); s.dot((68.58, 73.66), (58.42, 73.66), (78.74, 73.66))
    pwr(s, "power:-5V", ie.pin("2"))
    note(s, "current split max/min: 1.60 (no ballast), 1.40 (1 Ω), 1.18 (4.7 Ω)\n"
            "noise cost of 4 × 4.7 Ω in parallel: 0.14 nV/√Hz", (17.78, 101.6))
    return s


def q20():
    s = kisch.Schematic("q8_20", "Q8.20 step-up transformer for a 10 ohm source")
    v = s.part("Simulation_SPICE:VSIN", "V1", "1µV 1kHz", (15.24, 55.88), ref_at=(2.54, 54.61), val_at=(2.54, 57.15), justify="right")
    r = s.part("Device:R", "RS", "10Ω", (25.4, 45.72), rot=90, ref_at=(25.4, 40.64), val_at=(25.4, 50.8))
    t = s.part("Device:Transformer_1P_1S", "T1", "1:10", (45.72, 55.88), ref_at=(45.72, 45.72), val_at=(45.72, 66.04))
    s.wire(v.pin("1"), (15.24, 45.72), r.pin("1")); s.wire(r.pin("2"), (35.56, 45.72), t.pin("AA"))
    s.wire(v.pin("2"), (15.24, 71.12), (35.56, 71.12), t.pin("AB")); s.gnd((15.24, 71.12)); s.dot((15.24, 71.12))
    i = s.part("Simulation_SPICE:ITRNOISE", "I1", "0.5pA/√Hz", (63.5, 58.42), ref_at=(66.04, 67.31), val_at=(66.04, 69.85))
    e = s.part("Simulation_SPICE:VTRNOISE", "V2", "2nV/√Hz", (76.2, 43.18), rot=90, ref_at=(76.2, 36.83), val_at=(76.2, 49.53))
    s.wire(t.pin("SB"), (55.88, 45.72), (55.88, 43.18), e.pin("2")); s.wire(i.pin("1"), (63.5, 43.18)); s.dot((63.5, 43.18))
    s.wire(t.pin("SA"), (55.88, 66.04), (55.88, 76.2), (63.5, 76.2), i.pin("2")); s.gnd((55.88, 76.2)); s.dot((55.88, 76.2))
    pin, out = noninv(s, "U1", "noiseless", (101.6, 45.72), "1k", "9k")
    s.wire(e.pin("1"), (86.36, 43.18), pin); s.label("VOUT", out)
    note(s, "direct: 2.04 nV/√Hz → SNR 13.8 dB, NF 14.0 dB\n"
            "1:10 transformer (R_S seen as 1 kΩ): 0.46 nV/√Hz at the source → SNR 26.8 dB, NF 1.0 dB", (12.7, 91.44))
    return s


BUILD.update({16: q16, 17: q17, 18: q18, 19: q19, 20: q20})


# ---------------------------------------------------------------------------- T8.5
def q21():
    s = kisch.Schematic("q8_21", "Q8.21 noise budget of a non-inverting x101 stage")
    r = s.part("Device:R", "RS", "1k", (30.48, 55.88), ref_at=(17.78, 54.61), val_at=(17.78, 57.15), justify="right")
    e = s.part("Simulation_SPICE:VTRNOISE", "V1", "e_n 3nV/√Hz", (50.8, 43.18), rot=90, ref_at=(50.8, 36.83), val_at=(50.8, 49.53))
    s.wire(r.pin("1"), (30.48, 43.18), e.pin("2")); s.wire(r.pin("2"), (30.48, 71.12)); s.gnd((30.48, 71.12))
    pin, out = noninv(s, "U1", "i_n 1pA/√Hz", (83.82, 45.72), "100", "10k")
    s.wire(e.pin("1"), (68.58, 43.18), pin); s.label("VOUT", out)
    note(s, "input-referred: e_n 3.00, R_s 4.06, R1||R2 1.28, i_n·R_s 1.00, i_n·(R1||R2) 0.10 nV/√Hz\n"
            "rss = 5.30 nV/√Hz (Simscape 5.21); output 527 nV/√Hz", (17.78, 86.36))
    return s


def q22():
    s = kisch.Schematic("q8_22", "Q8.22 scaling the feedback network")
    e = s.part("Simulation_SPICE:VTRNOISE", "V1", "e_n 3nV/√Hz", (30.48, 43.18), rot=90, ref_at=(30.48, 36.83), val_at=(30.48, 49.53))
    s.wire(e.pin("2"), (20.32, 43.18), (20.32, 55.88)); s.gnd((20.32, 55.88))
    pin, out = noninv(s, "U1", "gain 10", (63.5, 45.72), "R1", "9×R1")
    s.wire(e.pin("1"), (45.72, 43.18), pin); s.label("VOUT", out)
    note(s, "R1/R2 = 100/900, 1k/9k, 10k/90k, 100k/900k:  input noise 3.24, 5.10, 15.4, 96.8 nV/√Hz\n"
            "load at 1 V out: 1, 0.1, 0.01, 0.001 mA;  pole with 5 pF at -input: 354, 35, 3.5, 0.35 MHz", (12.7, 83.82))
    return s


def q23():
    s = kisch.Schematic("q8_23", "Q8.23 PSRR and rail ripple")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "5V ±10mV 100kHz", (17.78, 55.88), ref_at=(5.08, 54.61), val_at=(5.08, 57.15), justify="right")
    rf = s.part("Device:R", "RF", "10Ω", (33.02, 43.18), rot=90, ref_at=(33.02, 38.1), val_at=(33.02, 48.26))
    cf = s.part("Device:C", "CF", "10µF", (45.72, 55.88), ref_at=(48.26, 54.61), val_at=(48.26, 57.15))
    s.wire(v.pin("1"), (17.78, 43.18), rf.pin("1")); s.wire(rf.pin("2"), (45.72, 43.18), cf.pin("1"))
    s.wire(cf.pin("2"), (45.72, 71.12)); s.wire(v.pin("2"), (17.78, 71.12), (45.72, 71.12)); s.gnd((17.78, 71.12)); s.dot((17.78, 71.12))
    s.wire((45.72, 43.18), (53.34, 43.18)); s.dot((45.72, 43.18)); s.label("V_RAIL", (53.34, 43.18))
    x, y = 101.6, 55.88
    pin, out = noninv(s, "U1", "PSRR 40 dB", (x, y), "1k", "9k", supplies=False)
    s.wire(pin, (x - 20.32, y - 2.54)); s.gnd((x - 20.32, y - 2.54))
    s.wire((x - 2.54, y - 7.62), (x - 2.54, y - 12.7)); s.label("V_RAIL", (x - 2.54, y - 12.7), angle=180, justify="right bottom")
    pwr(s, "power:-5V", (x - 2.54, y + 7.62))
    s.label("VOUT", out)
    note(s, "20 mV p-p ripple, 40 dB PSRR, ×10: 2.00 mV p-p at the output\n"
            "after 10 Ω + 10 µF: rail ripple 0.52 mV p-p → output 0.15 mV p-p", (17.78, 99.06))
    return s


def q24():
    s = kisch.Schematic("q8_24", "Q8.24 two op-amps with different noise spectra")
    for k, (en, fc, y) in enumerate((("2 nV/√Hz", "200 Hz", 40.64), ("6 nV/√Hz", "2 Hz", 76.2))):
        u = s.part("Simulation_SPICE:OPAMP", f"U{k+1}", f"op-amp {'AB'[k]}", (66.04, y + 7.62), ref_at=(68.58, y + 1.27), val_at=(68.58, y + 13.97))
        e = s.part("Simulation_SPICE:VTRNOISE", f"V{k+1}", f"e_n, 1/f corner {fc}", (40.64, y), rot=90, ref_at=(40.64, y - 6.35), val_at=(40.64, y + 6.35))
        s.wire(e.pin("1"), (53.34, y), (53.34, y + 5.08), u.pin("+")); s.wire(e.pin("2"), (27.94, y), (27.94, y + 17.78)); s.gnd((27.94, y + 17.78))
        s.wire(u.pin("-"), (58.42, y + 10.16), (58.42, y + 25.4), (78.74, y + 25.4), (78.74, y + 7.62)); s.wire(u.pin(""), (78.74, y + 7.62), (86.36, y + 7.62))
        s.dot((78.74, y + 7.62)); s.label(f"OUT_{'AB'[k]}", (86.36, y + 7.62))
        pwr(s, "power:+15V", u.pin("V+")); pwr(s, "power:-15V", u.pin("V-"))
    note(s, "0.1-10 Hz: A 58 nV rms, B 25 nV rms → B wins\n1-10 kHz: A 192 nV rms, B 568 nV rms → A wins", (17.78, 118.11))
    return s


def q25():
    s = kisch.Schematic("q8_25", "Q8.25 inverting summer noise gain")
    rows = (46.99, 59.69, 72.39)
    for k, y in enumerate(rows):
        r = s.part("Device:R", f"RI{k+1}", "10k", (30.48, y), rot=90, ref_at=(30.48, y - 4.57), val_at=(30.48, y + 3.81))
        s.wire((20.32, y), r.pin("1")); s.label(f"IN{k+1}", (20.32, y), angle=180, justify="right bottom")
        s.wire(r.pin("2"), (45.72, y))
    s.wire((45.72, rows[0]), (45.72, rows[-1])); s.dot((45.72, rows[1]), (45.72, rows[0]))
    note(s, "× 8 inputs", (22.86, 80.01))
    u = s.part("Simulation_SPICE:OPAMP", "U1", "e_n 5nV/√Hz", (71.12, 61.6), ref_at=(73.66, 55.25), val_at=(73.66, 67.95))
    s.wire((45.72, rows[1]), (45.72, 64.14), u.pin("-"))
    s.wire(u.pin("+"), (63.5, 59.06), (63.5, 76.2)); s.gnd((63.5, 76.2))
    rf = s.part("Device:R", "RF", "10k", (71.12, 38.1), rot=90, ref_at=(71.12, 33.02), val_at=(71.12, 43.18))
    s.wire((45.72, rows[0]), (45.72, 38.1), rf.pin("1")); s.wire(rf.pin("2"), (86.36, 38.1), (86.36, 61.6))
    s.wire(u.pin(""), (93.98, 61.6)); s.dot((86.36, 61.6)); s.label("VOUT", (93.98, 61.6))
    pwr(s, "power:+15V", u.pin("V+")); pwr(s, "power:-15V", u.pin("V-"))
    note(s, "N inputs: noise gain = 1 + N·R_f/R_i;  1 input: 23.0 nV/√Hz out, 8 inputs: 59.2 nV/√Hz out", (17.78, 88.9))
    return s


BUILD.update({21: q21, 22: q22, 23: q23, 24: q24, 25: q25})


# ---------------------------------------------------------------------------- T8.6 helper
def tia_sch(name, title, cin, rf, cf, notes, ro=None, en=None, pd="photodiode"):
    s = kisch.Schematic(name, title)
    i = s.part("Simulation_SPICE:IPULSE", "I1", pd, (20.32, 60.96), ref_at=(7.62, 59.69), val_at=(7.62, 62.23), justify="right")
    c = s.part("Device:C", "CIN", cin, (35.56, 60.96), ref_at=(38.1, 59.69), val_at=(38.1, 62.23))
    u = opamp(s, "U1", "GBW 10 MHz", (73.66, 53.34))
    mx, my = u.pin("-")
    s.wire(i.pin("1"), (20.32, my), u.pin("-")); s.wire((35.56, my), c.pin("1"))
    s.wire(i.pin("2"), (20.32, 73.66), (35.56, 73.66), c.pin("2")); s.gnd((20.32, 73.66)); s.dot((20.32, 73.66), (35.56, my))
    r = s.part("Device:R", "RF", rf, (73.66, 27.94), rot=90, ref_at=(67.31, 22.86), val_at=(80.01, 22.86))
    s.wire((50.8, my), (50.8, 27.94), r.pin("1")); s.dot((50.8, my))
    s.wire(r.pin("2"), (91.44, 27.94), (91.44, 53.34))
    if cf:
        k = s.part("Device:C", "CF", cf, (73.66, 38.1), rot=90, ref_at=(68.58, 34.29), val_at=(78.74, 34.29))
        s.wire((50.8, 38.1), k.pin("1")); s.wire(k.pin("2"), (91.44, 38.1)); s.dot((50.8, 38.1), (91.44, 38.1))
    if en:
        e = s.part("Simulation_SPICE:VTRNOISE", "V1", en, (55.88, 71.12), ref_at=(58.42, 69.85), val_at=(58.42, 72.39))
        s.wire(u.pin("+"), (55.88, 50.8), e.pin("1")); s.wire(e.pin("2"), (55.88, 81.28)); s.gnd((55.88, 81.28))
    else:
        s.wire(u.pin("+"), (60.96, 50.8), (60.96, 73.66)); s.gnd((60.96, 73.66))
    s.wire(u.pin(""), (91.44, 53.34))
    if ro:
        o = s.part("Device:R", "RO", ro[0], (104.14, 53.34), rot=90, ref_at=(104.14, 48.26), val_at=(104.14, 58.42))
        co = s.part("Device:C", "CO", ro[1], (116.84, 63.5), ref_at=(119.38, 62.23), val_at=(119.38, 64.77))
        s.wire((91.44, 53.34), o.pin("1")); s.wire(o.pin("2"), (116.84, 53.34), co.pin("1")); s.wire(co.pin("2"), (116.84, 73.66)); s.gnd((116.84, 73.66))
        s.wire((116.84, 53.34), (124.46, 53.34)); s.dot((116.84, 53.34)); s.label("OUT_F", (124.46, 53.34))
    else:
        s.wire((91.44, 53.34), (101.6, 53.34)); s.label("VOUT", (101.6, 53.34))
    s.dot((91.44, 53.34))
    note(s, notes, (12.7, 93.98))
    return s


def q26():
    return tia_sch("q8_26", "Q8.26 TIA stability with C_f", "20pF", "1M", "0 / 0.56p / 3p",
                   "C_f = 0: 96 % overshoot; 0.56 pF: 16 %; 3 pF: no overshoot but slow\n"
                   "f_c = √(GBW·f_RC) = 282 kHz;  C_f,opt = √(C_in / (2π R_f GBW)) = 0.56 pF")


def q27():
    return tia_sch("q8_27", "Q8.27 e_n C noise in a TIA", "10p / 100p", "1M", "0.7p / 2.8p",
                   "e_n C_in noise gain rises to 1 + C_in/C_f; R_f Johnson noise 129 nV/√Hz at low f\n"
                   "output 138 / 182 nV/√Hz at 100 kHz (10 pF / 100 pF)", en="e_n 5nV/√Hz")


def q28():
    return tia_sch("q8_28", "Q8.28 choosing R_f", "20pF", "100k/1M/10M", "1.8/0.56/0.18p",
                   "input noise current 410 / 135 / 56 fA/√Hz;  SNR for 1 nA in 100 kHz: 17.7 / 27.4 / 35.0 dB\n"
                   "bandwidth set by R_f C_f: 892 / 282 / 89 kHz", en="e_n 5nV/√Hz")


def q29():
    return tia_sch("q8_29", "Q8.29 photodiode bias and capacitance", "60p / 15p", "1M", "0.98p / 0.49p",
                   "zero bias 60 pF: 215 kHz, 156 µV rms;  reverse bias 15 pF: 426 kHz, 130 µV rms\n"
                   "reverse bias adds dark current (offset and shot noise)", en="e_n 5nV/√Hz")


def q30():
    return tia_sch("q8_30", "Q8.30 band-limiting the TIA output", "20pF", "1M", "0.4pF",
                   "1.59 kΩ + 1 nF (100 kHz): output noise 0.166 → 0.066 mV rms (2.5× less)",
                   ro=("1.59k", "1nF"), en="e_n 5nV/√Hz")


BUILD.update({26: q26, 27: q27, 28: q28, 29: q29, 30: q30})


# ---------------------------------------------------------------------------- T8.7
def q31():
    return src_amp("q8_31", "Q8.31 measuring e_n and i_n of an amplifier", "0 or 100k", "e_n (unknown)", "i_n (unknown)",
                   "step 1: input shorted → output density / gain = e_n = 4.05 nV/√Hz\n"
                   "step 2: R_S = 100 k → 64.1 nV/√Hz → i_n = √(64.1² − 4.05² − 40.6²)/100k = 0.49 pA/√Hz")


def q32():
    s = kisch.Schematic("q8_32", "Q8.32 noise bandwidth of 1-pole and 2-pole low-pass")
    for k, y in enumerate((33.02, 68.58)):
        v = s.part("Simulation_SPICE:VTRNOISE", f"V{k+1}", "100nV/√Hz", (22.86, y + 10.16), ref_at=(10.16, y + 8.89), val_at=(10.16, y + 11.43), justify="right")
        s.wire(v.pin("2"), (22.86, y + 22.86)); s.gnd((22.86, y + 22.86))
        if k == 0:
            r = s.part("Device:R", "R2", "1.59k", (40.64, y), rot=90, ref_at=(40.64, y - 5.08), val_at=(40.64, y + 5.08))
            s.wire(v.pin("1"), (22.86, y), r.pin("1"))
            c = s.part("Device:C", "C2", "100nF", (55.88, y + 10.16), ref_at=(58.42, y + 8.89), val_at=(58.42, y + 11.43))
            s.wire(r.pin("2"), (55.88, y), c.pin("1")); s.wire(c.pin("2"), (55.88, y + 22.86)); s.gnd((55.88, y + 22.86))
            s.wire((55.88, y), (68.58, y)); s.dot((55.88, y)); s.label("OUT_1POLE", (68.58, y))
        else:
            r = s.part("Device:R", "R3", "2.25k", (40.64, y), rot=90, ref_at=(40.64, y - 5.08), val_at=(40.64, y + 5.08))
            l = s.part("Device:L", "L3", "253mH", (55.88, y), rot=90, ref_at=(55.88, y - 5.08), val_at=(55.88, y + 5.08))
            s.wire(v.pin("1"), (22.86, y), r.pin("1")); s.wire(r.pin("2"), l.pin("1"))
            c = s.part("Device:C", "C3", "100nF", (71.12, y + 10.16), ref_at=(73.66, y + 8.89), val_at=(73.66, y + 11.43))
            s.wire(l.pin("2"), (71.12, y), c.pin("1")); s.wire(c.pin("2"), (71.12, y + 22.86)); s.gnd((71.12, y + 22.86))
            s.wire((71.12, y), (83.82, y)); s.dot((71.12, y)); s.label("OUT_2POLE", (83.82, y))
    note(s, "noise-equivalent bandwidth: 1-pole 1.57·f_3dB = 1525 Hz;  2-pole Butterworth 1.11·f_3dB = 1118 Hz\n"
            "rms = 3.90 µV (1-pole), 3.34 µV (2-pole) from 100 nV/√Hz", (12.7, 106.68))
    return s


def q33():
    s = kisch.Schematic("q8_33", "Q8.33 measuring Gaussian noise")
    v = s.part("Simulation_SPICE:VTRNOISE", "V1", "200nV/√Hz white", (30.48, 50.8), ref_at=(15.24, 49.53), val_at=(15.24, 52.07), justify="right")
    s.wire(v.pin("1"), (30.48, 35.56), (71.12, 35.56)); s.wire(v.pin("2"), (30.48, 66.04)); s.gnd((30.48, 66.04))
    m1 = s.part("Device:Voltmeter_DC", "M1", "true-rms", (55.88, 50.8), ref_at=(59.69, 49.53), val_at=(59.69, 52.07))
    s.wire((55.88, 35.56), m1.pin("2")); s.wire(m1.pin("1"), (55.88, 66.04)); s.gnd((55.88, 66.04))
    m2 = s.part("Device:Voltmeter_DC", "M2", "avg-responding", (71.12, 50.8), ref_at=(74.93, 49.53), val_at=(74.93, 52.07))
    s.wire((71.12, 35.56), m2.pin("2")); s.wire(m2.pin("1"), (71.12, 66.04)); s.gnd((71.12, 66.04))
    s.dot((55.88, 35.56)); s.label("TO_SCOPE", (71.12, 35.56))
    note(s, "true rms 44.7 µV;  average-responding meter 39.6 µV (×0.886)\nscope p-p in 20 ms ≈ 307 µV = 6.9 × rms", (17.78, 81.28))
    return s


def q34():
    s = kisch.Schematic("q8_34", "Q8.34 scope bandwidth limit on a supply rail")
    v = s.part("Simulation_SPICE:VPWL", "V1", "ripple + spikes", (22.86, 58.42), ref_at=(10.16, 57.15), val_at=(10.16, 59.69), justify="right")
    n = s.part("Simulation_SPICE:VTRNOISE", "V2", "100nV/√Hz", (35.56, 43.18), rot=90, ref_at=(35.56, 36.83), val_at=(35.56, 49.53))
    r = s.part("Device:R", "RF", "1k", (58.42, 43.18), rot=90, ref_at=(58.42, 38.1), val_at=(58.42, 48.26))
    c = s.part("Device:C", "CF", "7.96pF", (71.12, 55.88), ref_at=(73.66, 54.61), val_at=(73.66, 57.15))
    s.wire(v.pin("1"), (22.86, 43.18), n.pin("2")); s.wire(n.pin("1"), r.pin("1")); s.wire(r.pin("2"), (71.12, 43.18), c.pin("1"))
    s.wire(v.pin("2"), (22.86, 71.12), (71.12, 71.12), c.pin("2")); s.gnd((22.86, 71.12)); s.dot((22.86, 71.12))
    s.wire((48.26, 43.18), (48.26, 30.48), (55.88, 30.48)); s.dot((48.26, 43.18)); s.label("FULL_BW", (55.88, 30.48))
    s.wire((71.12, 43.18), (81.28, 43.18)); s.dot((71.12, 43.18)); s.label("20MHZ_LIMIT", (81.28, 43.18))
    note(s, "rail: 20 mV p-p 500 kHz ripple + 90 MHz edge spikes\nfull bandwidth 86 mV p-p;  20 MHz limit 22 mV p-p", (22.86, 86.36))
    return s


def q35():
    s = kisch.Schematic("q8_35", "Q8.35 BMS cell sense RC filter")
    v = s.part("Device:Battery_Cell", "BT1", "cell tap", (20.32, 55.88), ref_at=(7.62, 54.61), val_at=(7.62, 57.15), justify="right")
    n = s.part("Simulation_SPICE:VTRNOISE", "V1", "1µV/√Hz", (35.56, 43.18), rot=90, ref_at=(35.56, 36.83), val_at=(35.56, 49.53))
    r = s.part("Device:R", "R1", "1k", (55.88, 43.18), rot=90, ref_at=(55.88, 38.1), val_at=(55.88, 48.26))
    c = s.part("Device:C", "C1", "10n/100n/1µ", (68.58, 55.88), ref_at=(71.12, 54.61), val_at=(71.12, 57.15))
    s.wire(v.pin("1"), (20.32, 43.18), n.pin("2")); s.wire(n.pin("1"), r.pin("1")); s.wire(r.pin("2"), (68.58, 43.18), c.pin("1"))
    s.wire(v.pin("2"), (20.32, 71.12), (68.58, 71.12), c.pin("2")); s.gnd((20.32, 71.12)); s.dot((20.32, 71.12))
    s.wire((68.58, 43.18), (83.82, 43.18)); s.dot((68.58, 43.18)); s.label("TO_MUX_ADC", (83.82, 43.18))
    note(s, "noise: 140 / 48 / 13.5 µV rms for 10 nF / 100 nF / 1 µF\n"
            "settling to 0.1 mV after a 50 mV channel step: 0.06 / 0.62 / 6.2 ms", (20.32, 86.36))
    return s


BUILD.update({31: q31, 32: q32, 33: q33, 34: q34, 35: q35})


# ---------------------------------------------------------------------------- T8.8 helper
def lockin_sch(name, title, sig_val, noise_val, notes, quad=False):
    s = kisch.Schematic(name, title)
    v = s.part("Simulation_SPICE:VSIN", "V1", sig_val, (17.78, 55.88), ref_at=(5.08, 54.61), val_at=(5.08, 57.15), justify="right")
    n = s.part("Simulation_SPICE:VTRNOISE", "V2", noise_val, (33.02, 43.18), rot=90, ref_at=(33.02, 36.83), val_at=(33.02, 49.53))
    s.wire(v.pin("1"), (17.78, 43.18), n.pin("2")); s.wire(v.pin("2"), (17.78, 71.12)); s.gnd((17.78, 71.12))
    ys = (43.18, 68.58) if quad else (43.18,)
    s.wire(n.pin("1"), (50.8, 43.18))
    if quad:
        s.wire((50.8, 43.18), (50.8, 68.58), (58.42, 68.58)); s.dot((50.8, 43.18))
    for k, y in enumerate(ys):
        s.box((58.42, y - 7.62), (81.28, y + 7.62))
        s.text(("× sin ωt" if k == 0 else "× cos ωt"), (62.23, y + 1.27), size=1.27)
        if k == 0:
            s.wire((50.8, y), (58.42, y))
        s.box((91.44, y - 7.62), (114.3, y + 7.62))
        s.text("low-pass τ", (95.25, y + 1.27), size=1.27)
        s.wire((81.28, y), (91.44, y)); s.wire((114.3, y), (121.92, y)); s.label("X" if k == 0 else "Y", (121.92, y))
    note(s, notes, (17.78, 91.44))
    return s


def q36():
    return lockin_sch("q8_36", "Q8.36 lock-in detection", "1µV rms 1kHz", "300nV/√Hz",
                      "noise out 1.12 / 0.33 / 0.12 µV for τ = 10 / 100 / 300 ms;\nnoise ∝ √(1/(8τ))")


def q37():
    return lockin_sch("q8_37", "Q8.37 dual-phase lock-in", "10µV rms 60°", "100nV/√Hz",
                      "X = 4.98 µV, Y = 8.67 µV → R = 10.0 µV, φ = 60.1°\none phase alone would read 4.98 µV (×cos 60°)", quad=True)


def q38():
    s = kisch.Schematic("q8_38", "Q8.38 cell impedance by synchronous detection")
    v = s.part("Simulation_SPICE:VSIN", "V1", "1A rms 1kHz", (17.78, 60.96), ref_at=(5.08, 59.69), val_at=(5.08, 62.23), justify="right")
    ri = s.part("Device:R", "RINJ", "1Ω", (33.02, 45.72), rot=90, ref_at=(33.02, 40.64), val_at=(33.02, 50.8))
    am = s.part("Device:Ammeter_DC", "M1", "I(t)", (48.26, 45.72), rot=90, ref_at=(48.26, 39.37), val_at=(48.26, 53.34))
    rc = s.part("Device:R", "CELL", "1mΩ", (60.96, 60.96), ref_at=(63.5, 59.69), val_at=(63.5, 62.23))
    s.wire(v.pin("1"), (17.78, 45.72), ri.pin("1")); s.wire(ri.pin("2"), am.pin("1")); s.wire(am.pin("2"), (60.96, 45.72), rc.pin("1"))
    s.wire(rc.pin("2"), (60.96, 76.2)); s.wire(v.pin("2"), (17.78, 76.2), (60.96, 76.2)); s.gnd((17.78, 76.2)); s.dot((17.78, 76.2))
    vi = s.part("Simulation_SPICE:VSIN", "V2", "20mV 10kHz", (81.28, 33.02), rot=90, ref_at=(81.28, 26.67), val_at=(81.28, 39.37))
    nz = s.part("Simulation_SPICE:VTRNOISE", "V3", "200nV/√Hz", (101.6, 33.02), rot=90, ref_at=(101.6, 26.67), val_at=(101.6, 39.37))
    s.wire((60.96, 45.72), (68.58, 45.72), (68.58, 33.02), vi.pin("2")); s.dot((60.96, 45.72))
    s.wire(vi.pin("1"), nz.pin("2")); s.wire(nz.pin("1"), (116.84, 33.02)); s.label("SENSE_TO_LOCKIN", (116.84, 33.02))
    note(s, "|Z| = 1.000 mΩ at 0° from 1 mV of signal under 22 mV peak of interference\n"
            "demodulate voltage and current with the same reference and divide", (17.78, 93.98))
    return s


def q39():
    s = kisch.Schematic("q8_39", "Q8.39 capacitance multiplier")
    v = s.part("Simulation_SPICE:VSIN", "V1", "15V ±0.1V 100Hz", (17.78, 66.04), ref_at=(5.08, 64.77), val_at=(5.08, 67.31), justify="right")
    q = s.part("Simulation_SPICE:NPN", "Q1", "β=100", (71.12, 43.18), rot=90, ref_at=(71.12, 33.02), val_at=(71.12, 53.34))
    rb = s.part("Device:R", "RB", "1k", (40.64, 53.34), ref_at=(43.18, 52.07), val_at=(43.18, 54.61))
    cb = s.part("Device:C", "CB", "100µF", (40.64, 71.12), ref_at=(43.18, 69.85), val_at=(43.18, 72.39))
    s.wire(v.pin("1"), (17.78, 40.64), q.pin("C")); s.wire((40.64, 40.64), rb.pin("1")); s.dot((40.64, 40.64))
    s.wire(rb.pin("2"), cb.pin("1")); s.wire((40.64, 62.23), (71.12, 62.23), q.pin("B")); s.dot((40.64, 62.23))
    cl = s.part("Device:C", "CL", "10µF", (91.44, 53.34), ref_at=(93.98, 52.07), val_at=(93.98, 54.61))
    rl = s.part("Device:R", "RL", "130Ω", (106.68, 53.34), ref_at=(109.22, 52.07), val_at=(109.22, 54.61))
    s.wire(q.pin("E"), (106.68, 40.64), rl.pin("1")); s.wire((91.44, 40.64), cl.pin("1")); s.dot((91.44, 40.64))
    s.wire((106.68, 40.64), (116.84, 40.64)); s.dot((106.68, 40.64)); s.label("CLEAN_OUT", (116.84, 40.64))
    s.wire(v.pin("2"), (17.78, 83.82), (106.68, 83.82), rl.pin("2")); s.wire(cb.pin("2"), (40.64, 83.82)); s.wire(cl.pin("2"), (91.44, 83.82))
    s.gnd((17.78, 83.82)); s.dot((17.78, 83.82), (40.64, 83.82), (91.44, 83.82))
    note(s, "ripple 200 mV p-p in → 3.2 mV p-p out (−36 dB), dc 13.23 V\n10 Ω + 100 µF RC alone: 160 mV p-p", (17.78, 99.06))
    return s


def q40():
    s = kisch.Schematic("q8_40", "Q8.40 damped LC filter")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "5V + 500kHz ripple", (17.78, 63.5), ref_at=(5.08, 62.23), val_at=(5.08, 64.77), justify="right")
    l = s.part("Device:L", "L1", "4.7µH", (40.64, 48.26), rot=90, ref_at=(40.64, 43.18), val_at=(40.64, 53.34))
    c = s.part("Device:C", "C1", "47µF", (58.42, 63.5), ref_at=(60.96, 62.23), val_at=(60.96, 64.77))
    rd = s.part("Device:R", "RD", "0.33Ω", (76.2, 55.88), ref_at=(78.74, 54.61), val_at=(78.74, 57.15))
    cd = s.part("Device:C", "CD", "470µF", (76.2, 71.12), ref_at=(78.74, 69.85), val_at=(78.74, 72.39))
    rl = s.part("Device:R", "RL", "100Ω", (96.52, 63.5), ref_at=(99.06, 62.23), val_at=(99.06, 64.77))
    s.wire(v.pin("1"), (17.78, 48.26), l.pin("1")); s.wire(l.pin("2"), (96.52, 48.26), rl.pin("1"))
    s.wire((58.42, 48.26), c.pin("1")); s.wire((76.2, 48.26), rd.pin("1")); s.wire(rd.pin("2"), cd.pin("1"))
    s.wire(v.pin("2"), (17.78, 81.28), (96.52, 81.28), rl.pin("2")); s.wire(c.pin("2"), (58.42, 81.28)); s.wire(cd.pin("2"), (76.2, 81.28))
    s.gnd((17.78, 81.28)); s.dot((58.42, 48.26), (76.2, 48.26), (17.78, 81.28), (58.42, 81.28), (76.2, 81.28))
    s.wire((96.52, 48.26), (106.68, 48.26)); s.dot((96.52, 48.26)); s.label("ANALOG_5V", (106.68, 48.26))
    note(s, "bare LC: 86 mV overshoot;  with RD + CD damping: 17 mV;  ripple 0.87 / 0.49 mV p-p\n2.2 Ω RC: 0.53 mV p-p", (17.78, 96.52))
    return s


BUILD.update({36: q36, 37: q37, 38: q38, 39: q39, 40: q40})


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
