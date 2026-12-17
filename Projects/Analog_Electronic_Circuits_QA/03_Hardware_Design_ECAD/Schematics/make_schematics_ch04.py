"""Generate the KiCad schematics for part 5 ("Circuit Diagram") of the Chapter 4
(Operational Amplifiers) questions.

    python schematics/make_schematics_ch04.py          # all
    python schematics/make_schematics_ch04.py 2 9      # only Q4.2 and Q4.9

Writes schematics/kicad/q4_N.kicad_sch (open in KiCad 10) and the cropped
SVG render diagrams/schematics/q4_N.svg used by the book.  Each sheet is run
through KiCad ERC; unconnected pins are reported.
"""
import sys
from pathlib import Path

import kisch

HERE = Path(__file__).resolve().parent
KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)   # dark blue note colour (r, g, b)
CH = 4


def note(s, txt, at, **kw):
    import textwrap
    NL = chr(10)
    txt = NL.join(NL.join(textwrap.wrap(ln, 112)) or '' for ln in txt.split(NL))
    s.text(txt, at, size=1.27, color=NOTE, italic=True, **kw)


def q(s, lib, ref, val, at, dx=7.62, **kw):
    """Place a 3-terminal transistor with its reference/value text clear of the D/S wires."""
    return s.part(lib, ref, val, at, ref_at=(at[0] + dx, at[1] - 1.27), val_at=(at[0] + dx, at[1] + 1.27), **kw)


def hr(s, ref, val, at, lib="Device:R", up=3.3):
    """Horizontal (90 deg) two-terminal part, text above it."""
    return s.part(lib, ref, val, at, rot=90, ref_at=(at[0], at[1] - up), val_at=(at[0], at[1] + up))


def oa(s, ref, val, at, rails=True, **kw):
    """Op-amp (Simulation_SPICE:OPAMP, 15 V rails drawn as power symbols).  Pins: +, -, out '5', V+ '3', V- '4'."""
    u = s.part("Simulation_SPICE:OPAMP", ref, val, at, ref_at=(at[0] + 4, at[1] - 7.5), val_at=(at[0] + 4, at[1] - 5), **kw)
    if rails:
        pp = s.part("power:+15V", f"#PWR{ref}p", "+15V", (at[0] - 2.54, at[1] - 15.24), hide_ref=True, justify="",
                    ref_at=(at[0] - 2.54, at[1] - 11), val_at=(at[0] - 2.54, at[1] - 18.5))
        pn = s.part("power:-15V", f"#PWR{ref}n", "-15V", (at[0] - 2.54, at[1] + 15.24), hide_ref=True, justify="",
                    ref_at=(at[0] - 2.54, at[1] + 22), val_at=(at[0] - 2.54, at[1] + 18.5))
        s.wire(u.pin("V+"), pp.pin("1")); s.wire(u.pin("V-"), pn.pin("1"))
    return u


BUILD = {}




def inv_amp(s, name_in="V1", vin_val="0.1V pk", rin="1k", rf="10k", ox=60.96, oy=55.88, vtype="Simulation_SPICE:VSIN", gain_note=None):
    """Inverting amplifier; op-amp at (ox, oy).  Returns the op-amp part."""
    u = oa(s, "U1", "op-amp", (ox, oy))
    v1 = s.part(vtype, name_in, vin_val, (17.78, oy + 10.16), ref_at=(15.24, oy + 8.9), val_at=(15.24, oy + 11.4), justify="right")
    r1 = hr(s, "R1", rin, (35.56, oy + 2.54))
    rfp = hr(s, "R2", rf, (ox, oy - 30.48))
    s.wire(v1.pin("1"), (17.78, oy + 2.54), r1.pin("1")); s.wire(r1.pin("2"), u.pin("-"))
    s.wire(u.pin("5"), (ox + 15.24, oy), (ox + 15.24, rfp.pin("2")[1]), rfp.pin("2"))
    s.wire(rfp.pin("1"), (ox - 20.32, rfp.pin("1")[1]), (ox - 20.32, oy + 2.54)); s.dot((ox - 20.32, oy + 2.54))
    s.wire(u.pin("+"), (ox - 12.7, oy - 2.54)); s.gnd((ox - 12.7, oy - 2.54))
    s.gnd(v1.pin("2"))
    s.wire((ox + 15.24, oy), (ox + 22.86, oy)); s.dot((ox + 15.24, oy)); s.label("VOUT", (ox + 22.86, oy))
    return u


# ---------------------------------------------------------------------------- Q4.1
def q1():
    s = kisch.Schematic("q4_1", "Q4.1 inverting amplifier, finite open-loop gain")
    inv_amp(s)
    note(s, "gain = -(R2/R1) / (1 + (1 + R2/R1)/A)\n"
            "A = 10⁵: -9.9988;  A = 10³: -9.891;  A = 100: -9.01\n"
            "summing node V- = Vout/A: 10 µV, 0.99 mV, 9.0 mV pk for 1 V pk out\n"
            "the golden rules are the limit A → ∞: the output keeps V- = V+ (here GND)", (12.7, 95.0))
    return s


# ---------------------------------------------------------------------------- Q4.2
def q2():
    s = kisch.Schematic("q4_2", "Q4.2 inputs swapped: positive feedback")
    u = oa(s, "U1", "op-amp (inputs swapped)", (60.96, 55.88))
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "1V pk 100Hz", (17.78, 68.58), ref_at=(15.24, 67.31), val_at=(15.24, 69.85), justify="right")
    r1 = s.part("Device:R", "R1", "10k", (45.72, 71.12), ref_at=(48.26, 69.85), val_at=(48.26, 72.39))
    r2 = hr(s, "R2", "10k", (60.96, 27.94))
    r3 = s.part("Device:R", "R3", "10k", (45.72, 81.28), ref_at=(48.26, 80.01), val_at=(48.26, 82.55))
    s.wire(v1.pin("1"), (17.78, 58.42), u.pin("-")); s.gnd(v1.pin("2"))
    s.wire(u.pin("+"), (45.72, 53.34), (45.72, 66.04)); s.wire((45.72, 66.04), r1.pin("1")); s.dot((45.72, 53.34))
    s.wire(r1.pin("2"), r3.pin("1")); s.gnd(r3.pin("2"))
    s.wire(u.pin("5"), (76.2, 55.88), (76.2, 27.94), r2.pin("2")); s.wire(r2.pin("1"), (35.56, 27.94), (35.56, 53.34), (45.72, 53.34))
    s.dot((76.2, 55.88)); s.wire((76.2, 55.88), (83.82, 55.88)); s.label("VOUT", (83.82, 55.88))
    note(s, "R2 feeds the output back to the + input through the R1/R3 divider: V+ = Vout/2 (positive feedback)\n"
            "any tiny difference grows: the output slams to -13.5 V in 29 µs and stays there\n"
            "correct wiring: signal on +, R2/R3 divider to the - input → gain 2.00", (12.7, 96.52))
    return s


# ---------------------------------------------------------------------------- Q4.3
def q3():
    s = kisch.Schematic("q4_3", "Q4.3 regulator with feedback around the pass MOSFET")
    u = oa(s, "U1", "op-amp", (45.72, 55.88))
    vr = s.part("Simulation_SPICE:VDC", "V1", "2.5V ref", (17.78, 63.5), ref_at=(15.24, 62.23), val_at=(15.24, 64.77), justify="right")
    rg = hr(s, "R3", "1k", (68.58, 55.88))
    q1_ = q(s, "Device:Q_NMOS", "Q1", "pass FET", (81.28, 55.88))
    pp = s.part("power:+12V", "#PWR01", "+12V", (83.82, 40.64), hide_ref=True, justify="", ref_at=(83.82, 44), val_at=(83.82, 36.83))
    ra = s.part("Device:R", "R1", "10k", (83.82, 76.2)); rb = s.part("Device:R", "R2", "10k", (83.82, 88.9))
    cc = s.part("Device:C", "C1", "1nF", (45.72, 30.48), rot=90, ref_at=(45.72, 26.67), val_at=(45.72, 34.29))
    il = s.part("Simulation_SPICE:IDC", "I1", "load", (101.6, 76.2))
    co = s.part("Device:C", "C2", "10µF", (114.3, 76.2))
    s.wire(vr.pin("1"), (17.78, 53.34), u.pin("+")); s.gnd(vr.pin("2"))
    s.wire(u.pin("5"), rg.pin("1")); s.wire(rg.pin("2"), q1_.pin("G"))
    s.wire(pp.pin("1"), q1_.pin("D"))
    s.wire(q1_.pin("S"), (83.82, 66.04)); s.wire((83.82, 66.04), ra.pin("1")); s.dot((83.82, 66.04))
    s.wire(ra.pin("2"), rb.pin("1")); s.gnd(rb.pin("2"))
    s.wire((83.82, 66.04), (101.6, 66.04), il.pin("1")); s.wire((101.6, 66.04), (114.3, 66.04), co.pin("1"))
    s.gnd(il.pin("2")); s.gnd(co.pin("2")); s.dot((101.6, 66.04))
    s.wire(ra.pin("2"), (76.2, 82.55), (76.2, 83.82), (38.1, 83.82), (38.1, 58.42), u.pin("-"))
    s.dot((83.82, 82.55))
    s.wire(u.pin("-"), (38.1, 58.42)); s.wire((38.1, 58.42), (38.1, 30.48), cc.pin("1")); s.wire(cc.pin("2"), (58.42, 30.48), (58.42, 55.88)); s.dot((58.42, 55.88)); s.dot((38.1, 58.42))
    s.label("VOUT_5V", (91.44, 66.04))
    note(s, "no feedback (gate fixed at 7.26 V): VOUT 5.04 V at 0.1 A, 4.55 V at 1 A (VGS rises with load)\n"
            "feedback: the op-amp raises the gate as needed: 5.000 V at both loads;  Vout = 2.5 V × (1 + R1/R2) = 5 V\n"
            "R3 + C1 keep the loop stable (power MOSFET gate capacitance)", (12.7, 106.68))
    return s


# ---------------------------------------------------------------------------- Q4.4
def q4():
    s = kisch.Schematic("q4_4", "Q4.4 virtual ground versus frequency")
    inv_amp(s, vin_val="swept 10 Hz-3 MHz")
    note(s, "open-loop gain falls as GBW/f: 1 MHz op-amp, A(100 kHz) = 10, A(1 MHz) = 1\n"
            "|V-/Vin| = 0.001 at 100 Hz, 0.10 at 10 kHz, 0.67 at 100 kHz\n"
            "closed-loop -3 dB at 84 kHz ≈ GBW/(1 + R2/R1) = 1 MHz/11", (12.7, 95.0))
    return s


# ---------------------------------------------------------------------------- Q4.5
def q5():
    s = kisch.Schematic("q4_5", "Q4.5 non-inverting amplifier, gain of 10")
    u = oa(s, "U1", "op-amp", (60.96, 55.88))
    v1 = s.part("Simulation_SPICE:VDC", "V1", "0.5V", (17.78, 63.5), ref_at=(15.24, 62.23), val_at=(15.24, 64.77), justify="right")
    r2 = hr(s, "R2", "9k", (60.96, 27.94))
    r1 = s.part("Device:R", "R1", "1k", (45.72, 76.2), ref_at=(48.26, 74.93), val_at=(48.26, 77.47))
    s.wire(v1.pin("1"), (17.78, 53.34), u.pin("+")); s.gnd(v1.pin("2"))
    s.wire(u.pin("5"), (76.2, 55.88), (76.2, 27.94), r2.pin("2")); s.wire(r2.pin("1"), (45.72, 27.94), (45.72, 58.42), u.pin("-")); s.dot((45.72, 58.42))
    s.wire((45.72, 58.42), r1.pin("1")); s.gnd(r1.pin("2"))
    s.dot((76.2, 55.88)); s.wire((76.2, 55.88), (83.82, 55.88)); s.label("VOUT", (83.82, 55.88))
    note(s, "gain = 1 + R2/R1 = 10 set by two resistors; open-loop gain A only enters as 1/(1 + 10/A)\n"
            "A = 10³ → 9.901 (-0.99 %);  10⁴ → 9.990;  10⁵ → 9.999;  10⁶ → 9.9999", (12.7, 93.0))
    return s


BUILD.update({1: q1, 2: q2, 3: q3, 4: q4, 5: q5})


def h2(s, ref, val, at, above=True):
    """Horizontal resistor/capacitor-like part with both labels on the same side."""
    y = at[1] - 6.5 if above else at[1] + 3.3
    y2 = at[1] - 3.3 if above else at[1] + 6.5
    return s.part("Device:R", ref, val, at, rot=90, ref_at=(at[0], y), val_at=(at[0], y2))


# ---------------------------------------------------------------------------- Q4.6
def q6():
    s = kisch.Schematic("q4_6", "Q4.6 inverting amplifier input impedance")
    u = oa(s, "U1", "op-amp", (76.2, 55.88))
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "0.1V pk 1kHz", (12.7, 68.58), ref_at=(10.16, 67.31), val_at=(10.16, 69.85), justify="right")
    rs = hr(s, "R3", "Rs 10k", (27.94, 58.42)); r1 = hr(s, "R1", "10k", (45.72, 58.42))
    rf = hr(s, "R2", "100k", (76.2, 27.94))
    s.wire(v1.pin("1"), (12.7, 58.42), rs.pin("1")); s.wire(rs.pin("2"), r1.pin("1")); s.wire(r1.pin("2"), u.pin("-"))
    s.wire(u.pin("5"), (91.44, 55.88), (91.44, 27.94), rf.pin("2")); s.wire(rf.pin("1"), (55.88, 27.94), (55.88, 58.42)); s.dot((55.88, 58.42))
    s.wire(u.pin("+"), (63.5, 53.34)); s.gnd((63.5, 53.34)); s.gnd(v1.pin("2"))
    s.dot((91.44, 55.88)); s.wire((91.44, 55.88), (99.06, 55.88)); s.label("VOUT", (99.06, 55.88))
    note(s, "the input impedance of an inverting stage is just R1 (the summing node is a virtual ground)\n"
            "a 10 kΩ source sees Rs + R1: half the signal reaches R1, gain = -R2/(Rs + R1) = -5\n"
            "fix: low-impedance source, or buffer it with a follower, or use a non-inverting stage", (12.7, 86.36))
    return s


# ---------------------------------------------------------------------------- Q4.7
def q7():
    s = kisch.Schematic("q4_7", "Q4.7 unity-gain follower range")
    u = oa(s, "U1", "op-amp", (60.96, 55.88))
    v1 = s.part("Simulation_SPICE:VDC", "V1", "-14..+14V sweep", (17.78, 63.5), ref_at=(15.24, 62.23), val_at=(15.24, 64.77), justify="right")
    rl = s.part("Device:R", "R1", "1k load", (86.36, 66.04), ref_at=(88.9, 64.77), val_at=(88.9, 67.31))
    s.wire(v1.pin("1"), (17.78, 53.34), u.pin("+")); s.gnd(v1.pin("2"))
    s.wire(u.pin("5"), (76.2, 55.88), (76.2, 66.04), (45.72, 66.04), (45.72, 58.42), u.pin("-")); s.dot((76.2, 55.88))
    s.wire((76.2, 55.88), (86.36, 55.88), (86.36, 62.23)); s.gnd(rl.pin("2"))
    s.wire((86.36, 55.88), (94.0, 55.88)); s.dot((86.36, 55.88)); s.label("VOUT", (94.0, 55.88))
    note(s, "gain 1, but the output cannot reach the rails: ±13.4 V limit on ±15 V supplies (1.6 V headroom)\n"
            "with a 1 k load the output also drops across the op-amp's 25 Ω output resistance: clips at ±13.1 V\n"
            "on ±5 V supplies the same part swings only ±3.8 V: pick the supply for the signal, not the gain", (12.7, 86.36))
    return s


# ---------------------------------------------------------------------------- Q4.8
def q8():
    s = kisch.Schematic("q4_8", "Q4.8 difference amplifier")
    u = oa(s, "U1", "op-amp", (76.2, 55.88))
    v1 = s.part("Simulation_SPICE:VDC", "V1", "common-mode ±5V", (12.7, 68.58), ref_at=(10.16, 67.31), val_at=(10.16, 69.85), justify="right")
    r3 = h2(s, "R3", "10k", (30.48, 53.34), above=True); r1 = h2(s, "R1", "10k", (30.48, 58.42), above=False)
    r4 = s.part("Device:R", "R4", "100k", (60.96, 45.72), ref_at=(55.88, 44.45), val_at=(55.88, 46.99), justify="right")
    r2 = hr(s, "R2", "100k", (76.2, 84.0))
    s.wire(v1.pin("1"), (12.7, 58.42), r1.pin("1")); s.wire((12.7, 58.42), (12.7, 53.34), r3.pin("1")); s.dot((12.7, 58.42))
    s.wire(r3.pin("2"), u.pin("+")); s.wire((60.96, 53.34), r4.pin("2")); s.dot((60.96, 53.34)); s.wire(r4.pin("1"), (60.96, 36.0)); s.gnd((60.96, 36.0))
    s.wire(r1.pin("2"), u.pin("-")); s.dot((53.34, 58.42))
    s.wire(u.pin("5"), (91.44, 55.88), (91.44, 84.0), r2.pin("2")); s.wire(r2.pin("1"), (53.34, 84.0), (53.34, 58.42))
    s.dot((91.44, 55.88)); s.wire((91.44, 55.88), (99.06, 55.88)); s.label("VOUT", (99.06, 55.88)); s.gnd(v1.pin("2"))
    note(s, "VOUT = 10·(V+ - V-): the ratio R2/R1 = R4/R3 makes the common-mode gain zero\n"
            "R4 0.1 % low: Acm = -9.1e-4, CMRR 81 dB;  1 % low: Acm = -9.2e-3, CMRR 61 dB\n"
            "CMRR here is set by the resistor matching, not by the op-amp", (12.7, 98.0))
    return s


# ---------------------------------------------------------------------------- Q4.9
def q9():
    s = kisch.Schematic("q4_9", "Q4.9 inverting summing amplifier")
    u = oa(s, "U1", "op-amp", (76.2, 58.42))
    vs = []
    for k, (nm, val, rv, y) in enumerate([("A", "0.5V 1kHz", "10k", 44.45), ("B", "0.25V 3kHz", "10k", 63.5), ("C", "0.125V 7kHz", "20k", 82.55)]):
        v = s.part("Simulation_SPICE:VSIN", f"V{k+1}", val, (12.7, y + 8.0), ref_at=(10.16, y + 6.7), val_at=(10.16, y + 9.3), justify="right")
        r = hr(s, f"R{k+1}", rv, (35.56, y))
        s.wire(v.pin("1"), (12.7, y), r.pin("1")); s.gnd(v.pin("2"))
        s.wire(r.pin("2"), (53.34, y)); vs.append(y)
    s.wire((53.34, 44.45), (53.34, 82.55)); s.dot((53.34, 63.5))
    s.wire((53.34, 60.96), u.pin("-")); s.dot((53.34, 60.96)); s.dot((53.34, 63.5))
    rf = hr(s, "R4", "10k", (76.2, 32.0))
    s.wire(u.pin("5"), (91.44, 58.42), (91.44, 32.0), rf.pin("2")); s.wire(rf.pin("1"), (53.34, 32.0), (53.34, 44.45)); s.dot((91.44, 58.42))
    s.wire(u.pin("+"), (63.5, 55.88)); s.gnd((63.5, 55.88))
    s.wire((91.44, 58.42), (99.06, 58.42)); s.label("VOUT", (99.06, 58.42))
    note(s, "VOUT = -(VA·R4/R1 + VB·R4/R2 + VC·R4/R3) = -(VA + VB + VC/2)\n"
            "the summing node stays at 0 V (1.8 µV pk), so each source sees only its own resistor: no interaction\n"
            "simulated tones: 0.500 V at 1 kHz, 0.250 V at 3 kHz, 0.0625 V at 7 kHz", (12.7, 110.0))
    return s


# ---------------------------------------------------------------------------- Q4.10
def q10():
    s = kisch.Schematic("q4_10", "Q4.10 follower driving a capacitive load")
    u = oa(s, "U1", "op-amp", (60.96, 55.88))
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "0→1V step", (17.78, 63.5), ref_at=(15.24, 62.23), val_at=(15.24, 64.77), justify="right")
    rx = hr(s, "R1", "50Ω isolation", (86.36, 55.88)); cl = s.part("Device:C", "C1", "10nF load", (111.76, 66.04))
    rf = hr(s, "R2", "1k", (76.2, 75.0)); cf = s.part("Device:C", "C2", "4.7nF", (60.96, 27.94), rot=90, ref_at=(60.96, 24.13), val_at=(60.96, 31.75))
    s.wire(v1.pin("1"), (17.78, 53.34), u.pin("+")); s.gnd(v1.pin("2"))
    s.wire(u.pin("5"), (71.12, 55.88), rx.pin("1")); s.dot((71.12, 55.88)); s.wire(rx.pin("2"), (111.76, 55.88), cl.pin("1")); s.gnd(cl.pin("2"))
    s.wire((71.12, 55.88), (71.12, cf.pin("2")[1]), cf.pin("2")); s.wire(cf.pin("1"), (45.72, cf.pin("1")[1]), (45.72, 58.42), u.pin("-")); s.dot((45.72, 58.42))
    s.wire(rf.pin("1"), (45.72, 75.0), (45.72, 58.42)); s.wire(rf.pin("2"), (101.6, 75.0), (101.6, 55.88)); s.dot((101.6, 55.88))
    s.wire((111.76, 55.88), (119.0, 55.88)); s.label("VLOAD", (119.0, 55.88))
    note(s, "direct drive: Rout (100 Ω) + 10 nF = 160 kHz pole in the loop: 64 % overshoot\n"
            "R1 isolates the load at HF (C2 feeds back from the output pin); R2 senses DC\n"
            "with R1 = 50 Ω, R2 = 1 kΩ, C2 = 4.7 nF: overshoot 10 %", (12.7, 90.0))
    return s


BUILD.update({6: q6, 7: q7, 8: q8, 9: q9, 10: q10})


# ---------------------------------------------------------------------------- Q4.11
def q11():
    s = kisch.Schematic("q4_11", "Q4.11 op-amp current source, floating load")
    ox, oy = 76.2, 58.42
    u = oa(s, "U1", "op-amp", (ox, oy))
    v1 = s.part("Simulation_SPICE:VDC", "V1", "1V", (17.78, oy + 10.16), ref_at=(15.24, oy + 8.9), val_at=(15.24, oy + 11.4), justify="right")
    pm, pp = u.pin("-"), u.pin("+")
    xn = ox - 25.4
    s.wire(v1.pin("1"), (17.78, pp[1]), pp); s.gnd(v1.pin("2"))
    s.wire(pm, (xn, pm[1])); s.dot((xn, pm[1]))
    r1 = s.part("Device:R", "R1", "1k", (xn, pm[1] + 10.16), ref_at=(xn + 2.54, pm[1] + 8.9), val_at=(xn + 2.54, pm[1] + 11.4))
    s.wire((xn, pm[1]), r1.pin("1")); s.gnd(r1.pin("2"))
    rl = hr(s, "R2", "RL 10 to 20k", (ox, oy - 25.4))
    po = u.pin("5")
    s.wire(po, (po[0] + 7.62, po[1]), (po[0] + 7.62, rl.pin("2")[1]), rl.pin("2")); s.dot((po[0] + 7.62, po[1]))
    s.wire(rl.pin("1"), (xn, rl.pin("1")[1]), (xn, pm[1]))
    s.wire((po[0] + 7.62, po[1]), (po[0] + 15.24, po[1])); s.label("VOUT", (po[0] + 15.24, po[1]))
    note(s, "the load floats between the output and the inverting input: V- = Vin, so I = Vin/R = 1.000 mA for any RL\n"
            "10 Ω to 12 kΩ: 1.000 mA (error 0.01 %); at 15 kΩ the output hits 13.4 V and the current falls to 0.84 mA\n"
            "compliance = (rail - 1.6 V) - Vin; neither end of the load can be grounded", (12.7, 100.0))
    return s


# ---------------------------------------------------------------------------- Q4.12
def q12():
    s = kisch.Schematic("q4_12", "Q4.12 MOSFET current sink")
    ox, oy = 50.8, 58.42
    u = oa(s, "U1", "op-amp", (ox, oy))
    v1 = s.part("Simulation_SPICE:VDC", "V1", "1V", (12.7, oy + 10.16), ref_at=(10.16, oy + 8.9), val_at=(10.16, oy + 11.4), justify="right")
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    s.wire(v1.pin("1"), (12.7, pp[1]), pp); s.gnd(v1.pin("2"))
    q1_ = q(s, "Device:Q_NMOS", "Q1", "power NMOS", (ox + 38.1, oy))
    s.wire(po, q1_.pin("G"))
    d, sp = q1_.pin("D"), q1_.pin("S")
    rl = s.part("Device:R", "R2", "RL 0.5-10.5Ω", (d[0], d[1] - 10.16), ref_at=(d[0] + 2.54, d[1] - 11.4), val_at=(d[0] + 2.54, d[1] - 8.9))
    pw = s.part("power:+12V", "#PWR01", "+12V", (d[0], d[1] - 24.0), hide_ref=True, justify="", ref_at=(d[0], d[1] - 28), val_at=(d[0], d[1] - 30))
    s.wire(rl.pin("2"), d); s.wire(rl.pin("1"), pw.pin("1"))
    rs = s.part("Device:R", "R3", "1Ω sense", (sp[0], sp[1] + 10.16), ref_at=(sp[0] + 2.54, sp[1] + 8.9), val_at=(sp[0] + 2.54, sp[1] + 11.4))
    s.wire(sp, (sp[0], sp[1] + 3.0)); s.wire((sp[0], sp[1] + 3.0), rs.pin("1")); s.dot((sp[0], sp[1] + 3.0)); s.gnd(rs.pin("2"))
    xl = pm[0] - 12.7
    s.wire((sp[0], sp[1] + 3.0), (sp[0] - 10.16, sp[1] + 3.0), (sp[0] - 10.16, oy + 25.4), (xl, oy + 25.4), (xl, pm[1]), pm)
    note(s, "the op-amp sets the voltage across the 1 Ω sense resistor to Vin, so the sink current is 1.000 A for any load 0.5-10.5 Ω\n"
            "the MOSFET takes the rest of the 12 V: 10.5 W at 0.5 Ω, 7.0 W at 4 Ω, 0.5 W at 10.5 Ω (heat sink needed)\n"
            "used in electronic loads and battery testers; the gate is driven, so no base-current error", (12.7, 104.0))
    return s


# ---------------------------------------------------------------------------- Q4.13 / Q4.14
def integ(s, vtype, vname, vval, rin_val, c_val, extra):
    ox, oy = 60.96, 58.42
    u = oa(s, "U1", "op-amp", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    xl, xr = ox - 20.32, po[0] + 7.62
    c = s.part("Device:C", "C1", c_val, (ox, oy - 25.4), rot=90, ref_at=(ox, oy - 29.2), val_at=(ox, oy - 21.6))
    s.wire(po, (xr, po[1]), (xr, c.pin("2")[1]), c.pin("2")); s.dot((xr, po[1]))
    s.wire(c.pin("1"), (xl, c.pin("1")[1]), (xl, pm[1])); s.dot((xl, pm[1])); s.wire((xl, pm[1]), pm)
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    return u, c, xl, xr, pm, pp, po, ox, oy


def q13():
    s = kisch.Schematic("q4_13", "Q4.13 integrator with reset switch")
    u, c, xl, xr, pm, pp, po, ox, oy = integ(s, "", "", "", "10k", "10nF", None)
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "0.5V steps", (12.7, oy + 10.16), ref_at=(10.16, oy + 8.9), val_at=(10.16, oy + 11.4), justify="right")
    r1 = hr(s, "R1", "10k", (30.48, pm[1]))
    s.wire(v1.pin("1"), (12.7, pm[1]), r1.pin("1")); s.wire(r1.pin("2"), (xl, pm[1])); s.gnd(v1.pin("2"))
    s.wire(pp, (pp[0] - 7.62, pp[1])); s.gnd((pp[0] - 7.62, pp[1]))
    sw = s.part("Switch:SW_SPST", "SW1", "reset", (ox, oy - 38.1), rot=90, ref_at=(ox + 6.0, oy - 39.4), val_at=(ox + 6.0, oy - 36.8))
    s.wire(sw.pin("2"), (xr, sw.pin("2")[1]), (xr, oy - 25.4)); s.wire(sw.pin("1"), (xl, sw.pin("1")[1]), (xl, oy - 25.4)); s.dot((xl, oy - 25.4)); s.dot((xr, oy - 25.4))
    note(s, "Vout = -(1/RC)·∫Vin dt, RC = 0.1 ms: -4.99 V/ms for 0.5 V in (theory -5.00)\n"
            "Vin = 0: the output holds -4.99 V; closing SW1 (1.8-2.2 ms) discharges C: output back to 0.000 V\n"
            "without the switch it ramps on to the -13.4 V output limit", (12.7, 100.0))
    return s


def q14():
    s = kisch.Schematic("q4_14", "Q4.14 integrator drift from offset")
    u, c, xl, xr, pm, pp, po, ox, oy = integ(s, "", "", "", "10k", "10nF", None)
    r1 = s.part("Device:R", "R1", "10k", (xl, pm[1] + 10.16), ref_at=(xl + 2.54, pm[1] + 8.9), val_at=(xl + 2.54, pm[1] + 11.4))
    s.wire((xl, pm[1]), r1.pin("1")); s.gnd(r1.pin("2"))
    vo = s.part("Simulation_SPICE:VDC", "V1", "5mV offset", (12.7, pp[1] + 12.7), ref_at=(10.16, pp[1] + 11.4), val_at=(10.16, pp[1] + 13.9), justify="right")
    s.wire(vo.pin("1"), (12.7, pp[1]), pp); s.gnd(vo.pin("2"))
    rf = hr(s, "R2", "1M (optional)", (ox, oy - 38.1))
    s.wire(rf.pin("2"), (xr, rf.pin("2")[1]), (xr, oy - 25.4)); s.wire(rf.pin("1"), (xl, rf.pin("1")[1]), (xl, oy - 25.4)); s.dot((xl, oy - 25.4)); s.dot((xr, oy - 25.4))
    note(s, "input grounded; the 5 mV offset (V1 models Vos) is integrated: Vos/RC = 50 V/s, at the 13.4 V rail after 262 ms\n"
            "with R2 = 1 MΩ across C the DC gain is 1 + R2/R1 = 101: output settles at 0.505 V (time constant R2·C = 10 ms)\n"
            "price: below 1/(2π·R2·C) = 16 Hz the stage no longer integrates", (12.7, 100.0))
    return s


# ---------------------------------------------------------------------------- Q4.15
def q15():
    s = kisch.Schematic("q4_15", "Q4.15 AC-coupled stage needs a bias-current return")
    ox, oy = 76.2, 58.42
    u = oa(s, "U1", "op-amp", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "5mV 1kHz", (12.7, pp[1] + 12.7), ref_at=(10.16, pp[1] + 11.4), val_at=(10.16, pp[1] + 13.9), justify="right")
    c1 = hr(s, "C1", "10nF", (25.4, pp[1]), lib="Device:C")
    s.wire(v1.pin("1"), (12.7, pp[1]), c1.pin("1")); s.gnd(v1.pin("2"))
    xb = 38.1
    s.wire(c1.pin("2"), pp); s.dot((xb, pp[1]))
    rb = s.part("Device:R", "R3", "RB 100k", (xb, pp[1] + 10.16), ref_at=(xb + 2.54, pp[1] + 8.9), val_at=(xb + 2.54, pp[1] + 11.4))
    s.wire((xb, pp[1]), rb.pin("1")); s.gnd(rb.pin("2"))
    xl, xr = ox - 25.4, po[0] + 7.62
    rf = hr(s, "R2", "10k", (ox, oy + 25.4))
    s.wire(po, (xr, po[1]), (xr, rf.pin("2")[1]), rf.pin("2")); s.dot((xr, po[1]))
    s.wire(rf.pin("1"), (xl, rf.pin("1")[1]), (xl, pm[1]), pm); s.dot((xl, pm[1]))
    r1 = s.part("Device:R", "R1", "1k", (xl, pm[1] + 10.16), ref_at=(xl - 2.54, pm[1] + 8.9), val_at=(xl - 2.54, pm[1] + 11.4), justify="right")
    s.wire((xl, pm[1]), r1.pin("1")); s.gnd(r1.pin("2"))
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    note(s, "the 1 µA input bias current has no DC path when only C1 is connected: it charges C1 and the output ramps at\n"
            "(1 + R2/R1)·IB/C1 = 1100 V/s, hitting the rail after 12 ms\n"
            "RB = 100 kΩ gives the current a return: output settles at (1 + R2/R1)·IB·RB = 1.10 V (offset instead of saturation)", (12.7, 112.0))
    return s


BUILD.update({11: q11, 12: q12, 13: q13, 14: q14, 15: q15})


def dd(s, ref, val, at):
    """Horizontal diode, anode on the left, cathode on the right."""
    return s.part("Device:D", ref, val, at, rot=180, ref_at=(at[0], at[1] - 4.5), val_at=(at[0], at[1] + 4.5))


def vsrc(s, ref, val, at, lib="Simulation_SPICE:VSIN"):
    return s.part(lib, ref, val, at, ref_at=(at[0] - 2.54, at[1] - 1.27), val_at=(at[0] - 2.54, at[1] + 1.27), justify="right")


def simple_rect(s, oy, bus_x, pre, fb_dy=25.4):
    """Follower half-wave rectifier (diode inside the loop) with its op-amp at (76.2, oy)."""
    ox = 76.2
    u = oa(s, pre + "U", "op-amp", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    s.wire((bus_x, pp[1]), pp)
    d = dd(s, pre + "D", "D", (po[0] + 10.16, po[1]))
    s.wire(po, d.pin("2")); s.dot((po[0] + 3.81, po[1]) if False else po)
    xn = d.pin("1")[0] + 7.62
    s.wire(d.pin("1"), (xn, po[1])); s.dot((d.pin("1")[0] + 3.81, po[1]))
    rl = s.part("Device:R", pre + "R", "RL 10k", (xn, po[1] + 10.16), ref_at=(xn + 2.54, po[1] + 8.9), val_at=(xn + 2.54, po[1] + 11.4))
    s.wire((xn, po[1]), rl.pin("1")); s.gnd(rl.pin("2")); s.dot((xn, po[1]))
    xm = d.pin("1")[0] + 3.81
    s.wire((xm, po[1]), (xm, oy + fb_dy), (ox - 25.4, oy + fb_dy), (ox - 25.4, pm[1]), pm)
    s.wire((xn, po[1]), (xn + 7.62, po[1])); s.label("VOUT_" + pre, (xn + 7.62, po[1]))
    return u


# ---------------------------------------------------------------------------- Q4.16
def q16():
    s = kisch.Schematic("q4_16", "Q4.16 comparator without and with hysteresis")
    ox = 76.2
    ua = oa(s, "U1", "comparator", (ox, 43.18)); ub = oa(s, "U2", "Schmitt trigger", (ox, 104.14))
    v1 = vsrc(s, "V1", "ramp + noise", (12.7, 76.2))
    s.wire(v1.pin("1"), (25.4, v1.pin("1")[1])); s.gnd(v1.pin("2")); s.dot((25.4, v1.pin("1")[1]))
    pa, pb = ua.pin("+"), ub.pin("+")
    s.wire((25.4, pa[1]), (25.4, pb[1])); s.dot((25.4, pa[1])); s.wire((25.4, pa[1]), pa)
    r1 = hr(s, "R1", "1k", (40.64, pb[1])); s.wire((25.4, pb[1]), r1.pin("1")); s.dot((25.4, pb[1]))
    s.wire(r1.pin("2"), pb); s.dot((55.88, pb[1]))
    rf = hr(s, "R2", "10k", (ox, pb[1] - 22.86))
    po = ub.pin("5")
    s.wire(rf.pin("1"), (55.88, rf.pin("1")[1]), (55.88, pb[1]))
    s.wire(po, (po[0] + 7.62, po[1]), (po[0] + 7.62, rf.pin("2")[1]), rf.pin("2")); s.dot((po[0] + 7.62, po[1]))
    s.wire((po[0] + 7.62, po[1]), (po[0] + 15.24, po[1])); s.label("VOUT_B", (po[0] + 15.24, po[1]))
    for u in (ua, ub):
        s.wire(u.pin("-"), (u.pin("-")[0] - 7.62, u.pin("-")[1])); s.gnd((u.pin("-")[0] - 7.62, u.pin("-")[1]))
    po = ua.pin("5"); s.wire(po, (po[0] + 15.24, po[1])); s.label("VOUT_A", (po[0] + 15.24, po[1]))
    note(s, "top: no hysteresis: 15 output transitions while 0.4 V of noise rides on the ramp around the 0 V threshold\n"
            "bottom: R1/R2 = 1/10 feeds back 1/11 of the 13.4 V swing: thresholds ±1.34 V, so 0.4 V of noise cannot re-trigger it\n"
            "simulated: Schmitt trigger switches once, at Vin = 1.34 V", (12.7, 140.0))
    return s


# ---------------------------------------------------------------------------- Q4.17
def q17():
    s = kisch.Schematic("q4_17", "Q4.17 half-wave rectifiers and slew limiting")
    u = simple_rect(s, 45.72, 25.4, "A")
    ox, oy = 76.2, 115.57
    ub = oa(s, "U2", "op-amp", (ox, oy))
    pm, pp, po = ub.pin("-"), ub.pin("+"), ub.pin("5")
    v1 = vsrc(s, "V1", "1V 5kHz", (12.7, 80.0))
    s.wire(v1.pin("1"), (25.4, v1.pin("1")[1])); s.gnd(v1.pin("2")); s.dot((25.4, v1.pin("1")[1]))
    s.wire((25.4, u.pin("+")[1]), (25.4, pm[1])); s.dot((25.4, u.pin("+")[1]))
    xl = ox - 25.4
    r1 = hr(s, "R1", "10k", (38.1, pm[1])); s.wire((25.4, pm[1]), r1.pin("1")); s.dot((25.4, pm[1]))
    s.wire(r1.pin("2"), pm); s.dot((xl, pm[1]))
    s.wire(pp, (pp[0] - 7.62, pp[1])); s.gnd((pp[0] - 7.62, pp[1]))
    d1 = dd(s, "D1", "D1", (po[0] + 10.16, po[1]))
    s.wire(po, d1.pin("2")); s.dot((po[0] + 3.81, po[1]))
    xn = d1.pin("1")[0] + 7.62
    s.wire(d1.pin("1"), (xn, po[1])); s.dot((xn, po[1]))
    rl = s.part("Device:R", "R3", "RL 10k", (xn, po[1] + 10.16), ref_at=(xn + 2.54, po[1] + 8.9), val_at=(xn + 2.54, po[1] + 11.4))
    s.wire((xn, po[1]), rl.pin("1")); s.gnd(rl.pin("2"))
    s.wire((xn, po[1]), (xn + 7.62, po[1])); s.label("VOUT_B", (xn + 7.62, po[1]))
    rf = hr(s, "R2", "10k", (ox, po[1] - 30.48))
    s.wire(rf.pin("2"), (xn, rf.pin("2")[1]), (xn, po[1])); s.wire(rf.pin("1"), (xl, rf.pin("1")[1]), (xl, pm[1]))
    d2 = dd(s, "D2", "D2 clamp", (ox, po[1] + 25.4))
    s.wire((xl, pm[1]), (xl, d2.pin("2")[1]), d2.pin("2")); s.wire(d2.pin("1"), (po[0] + 3.81, d2.pin("1")[1]), (po[0] + 3.81, po[1]))
    note(s, "top: diode in the loop: while it is off the op-amp output slams to -13.4 V, then needs 28 µs to slew back (0.5 V/µs): notch, rms error 0.17 V\n"
            "bottom: inverting stage, D2 clamps the op-amp output to one diode drop below ground: no saturation, rms error 0.010 V\n"
            "the clamped circuit outputs the inverted negative half-cycle: positive pulses for negative input", (12.7, 165.0))
    return s


# ---------------------------------------------------------------------------- Q4.18
def q18():
    s = kisch.Schematic("q4_18", "Q4.18 precision rectifier versus plain diode")
    v1 = vsrc(s, "V1", "0.1V / 1V pk 1kHz", (12.7, 60.96))
    s.wire(v1.pin("1"), (25.4, v1.pin("1")[1])); s.gnd(v1.pin("2")); s.dot((25.4, v1.pin("1")[1]))
    dp = dd(s, "D1", "plain diode", (40.64, 35.56))
    s.wire((25.4, 35.56), (25.4, v1.pin("1")[1])); s.wire((25.4, 35.56), dp.pin("2")); s.dot((25.4, 35.56))
    xn = dp.pin("1")[0] + 12.7
    s.wire(dp.pin("1"), (xn, 35.56))
    rl = s.part("Device:R", "R1", "RL 10k", (xn, 45.72), ref_at=(xn + 2.54, 44.45), val_at=(xn + 2.54, 46.99))
    s.wire((xn, 35.56), rl.pin("1")); s.gnd(rl.pin("2")); s.dot((xn, 35.56))
    s.wire((xn, 35.56), (xn + 7.62, 35.56)); s.label("VOUT_PLAIN", (xn + 7.62, 35.56))
    u = simple_rect(s, 96.52, 25.4, "A")
    s.wire((25.4, v1.pin("1")[1]), (25.4, u.pin("+")[1]))
    note(s, "plain diode: loses its 0.6 V drop: 0.000 V out for 0.1 V in, 0.400 V for 1 V in\n"
            "diode inside the op-amp loop: the loop gain divides the drop by A: 0.100 V and 1.000 V (exact)\n"
            "limits: slew rate and the saturation recovery shown in Q4.17", (12.7, 138.0))
    return s


# ---------------------------------------------------------------------------- Q4.19
def q19():
    s = kisch.Schematic("q4_19", "Q4.19 triangle / square-wave oscillator")
    u1 = oa(s, "U1", "comparator", (45.72, 60.96)); u2 = oa(s, "U2", "integrator", (121.92, 60.96))
    p1, m1, o1 = u1.pin("+"), u1.pin("-"), u1.pin("5")
    p2, m2, o2 = u2.pin("+"), u2.pin("-"), u2.pin("5")
    for u in (u1, u2):
        pin = u.pin("-") if u is u1 else u.pin("+")
        s.wire(pin, (pin[0] - 7.62, pin[1])); s.gnd((pin[0] - 7.62, pin[1]))
    xo = o1[0] + 7.62
    s.wire(o1, (xo, o1[1])); s.dot((xo, o1[1])); s.wire((xo, o1[1]), (xo + 7.62, o1[1])); s.label("SQUARE", (xo + 7.62, o1[1]))
    r1 = hr(s, "R1", "10k", (88.9, m2[1]))
    s.wire((xo, o1[1]), (xo, m2[1]), r1.pin("1")); s.wire(r1.pin("2"), m2)
    xa = 104.14; s.dot((xa, m2[1]))
    c1 = s.part("Device:C", "C1", "10nF", (121.92, 33.02), rot=90, ref_at=(121.92, 29.21), val_at=(121.92, 36.83))
    xr = o2[0] + 7.62
    s.wire((xa, m2[1]), (xa, c1.pin("1")[1]), c1.pin("1")); s.wire(c1.pin("2"), (xr, c1.pin("2")[1]), (xr, o2[1]))
    s.wire(o2, (xr, o2[1])); s.dot((xr, o2[1])); s.wire((xr, o2[1]), (xr + 7.62, o2[1])); s.label("TRIANGLE", (xr + 7.62, o2[1]))
    r3 = hr(s, "R3", "10k", (83.82, 22.86)); xp = 22.86
    s.wire((xr, c1.pin("2")[1]), (xr, 22.86), r3.pin("2")); s.dot((xr, c1.pin("2")[1]))
    s.wire(r3.pin("1"), (xp, 22.86), (xp, p1[1]), p1); s.dot((xp, p1[1]))
    r4 = hr(s, "R4", "27k", (45.72, 85.0))
    s.wire((xo, o1[1]), (xo, 85.0), r4.pin("2")); s.wire(r4.pin("1"), (xp, 85.0), (xp, p1[1]))
    note(s, "comparator with positive feedback (R3, R4) switches when V+ = 0, i.e. when the triangle reaches ±Vsat·R3/R4 = ±5.0 V\n"
            "integrator (R1, C1): slope ±Vsat/(R1·C1) = 134 V/ms;  f = R4/(4·R3·R1·C1) = 6750 Hz (simulated 6681 Hz)\n"
            "square wave ±13.4 V (output limit), triangle ±5.01 V", (12.7, 100.0))
    return s


# ---------------------------------------------------------------------------- Q4.20
def q20():
    s = kisch.Schematic("q4_20", "Q4.20 Sallen-Key low-pass filter")
    u = oa(s, "U1", "op-amp", (111.76, 58.42))
    pp, pm, po = u.pin("+"), u.pin("-"), u.pin("5")
    v1 = vsrc(s, "V1", "ac sweep", (12.7, 66.04))
    r1 = hr(s, "R1", "10k", (27.94, pp[1])); r2 = hr(s, "R2", "10k", (63.5, pp[1]))
    s.wire(v1.pin("1"), (12.7, pp[1]), r1.pin("1")); s.gnd(v1.pin("2"))
    xa, xb = 45.72, 81.28
    s.wire(r1.pin("2"), r2.pin("1")); s.dot((xa, pp[1]))
    s.wire(r2.pin("2"), pp); s.dot((xb, pp[1]))
    c2 = s.part("Device:C", "C2", "10nF", (xb, pp[1] + 10.16), ref_at=(xb + 2.54, pp[1] + 8.9), val_at=(xb + 2.54, pp[1] + 11.4))
    s.wire((xb, pp[1]), c2.pin("1")); s.gnd(c2.pin("2"))
    c1 = s.part("Device:C", "C1", "20nF / 160nF", (83.82, 38.1), rot=90, ref_at=(83.82, 34.29), val_at=(83.82, 41.91))
    xr = po[0] + 7.62
    s.wire((xa, pp[1]), (xa, c1.pin("1")[1]), c1.pin("1")); s.wire(c1.pin("2"), (xr, c1.pin("2")[1]), (xr, po[1]))
    s.wire(po, (xr, po[1])); s.dot((xr, po[1]))
    s.wire((xr - 3.81, po[1]), (xr - 3.81, 71.12), (pm[0] - 7.62, 71.12), (pm[0] - 7.62, pm[1]), pm); s.dot((xr - 3.81, po[1]))
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    note(s, "unity-gain Sallen-Key: f0 = 1/(2π·R·√(C1·C2)), Q = ½·√(C1/C2)\n"
            "C1 = 20 nF: Q = 0.71 (Butterworth), f0 = 1125 Hz: flat to the corner, -3 dB at 1076 Hz (simulated)\n"
            "C1 = 160 nF: Q = 2.0, f0 = 398 Hz: gain peaks +5.8 dB at 355 Hz (20·log Q = 6.0 dB)", (12.7, 92.0))
    return s


BUILD.update({16: q16, 17: q17, 18: q18, 19: q19, 20: q20})


def idc(s, ref, val, at):
    return s.part("Simulation_SPICE:IDC", ref, val, at, ref_at=(at[0] + 3.0, at[1] - 1.27), val_at=(at[0] + 3.0, at[1] + 1.27), justify="left")


def nonin(s, vlabel, r2val, rs=None, ibp=None, ibm=None, vtype="Simulation_SPICE:VDC"):
    """Non-inverting amplifier; optional source resistor Rs and bias-current sources at the + / - inputs."""
    ox, oy = 76.2, 58.42
    u = oa(s, "U1", "op-amp", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    v1 = s.part(vtype, "V1", vlabel, (12.7, pp[1] + 12.7), ref_at=(10.16, pp[1] + 11.4), val_at=(10.16, pp[1] + 13.9), justify="right")
    s.wire(v1.pin("1"), (12.7, pp[1])); s.gnd(v1.pin("2"))
    if rs:
        r3 = hr(s, "R3", rs, (50.8, pp[1])); s.wire((12.7, pp[1]), r3.pin("1")); s.wire(r3.pin("2"), pp)
        if ibp:
            xq = 63.5; s.dot((xq, pp[1])); ip = idc(s, "I1", ibp, (xq, pp[1] + 10.16)); s.wire((xq, pp[1]), ip.pin("1")); s.gnd(ip.pin("2"))
    else:
        s.wire((12.7, pp[1]), pp)
    xl, xr = ox - 25.4, po[0] + 7.62
    r1 = hr(s, "R1", "1k", (xl - 20.32, pm[1])); s.wire((xl, pm[1]), r1.pin("2")); s.wire(r1.pin("2"), pm) if False else None
    s.wire((xl, pm[1]), pm); s.wire(r1.pin("1"), (r1.pin("1")[0] - 3.81, pm[1])); s.gnd((r1.pin("1")[0] - 3.81, pm[1])); s.dot((xl, pm[1]))
    if ibm:
        xi = xl - 8.0; s.dot((xi, pm[1])); im = idc(s, "I2", ibm, (xi, pm[1] + 10.16)); s.wire((xi, pm[1]), im.pin("1")); s.gnd(im.pin("2"))
    rf = hr(s, "R2", r2val, (ox, oy + 30.48))
    s.wire((xl, pm[1]), (xl, rf.pin("1")[1]), rf.pin("1")); s.wire(rf.pin("2"), (xr, rf.pin("2")[1]), (xr, po[1])); s.wire(po, (xr, po[1])); s.dot((xr, po[1]))
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    return u


# ---------------------------------------------------------------------------- Q4.21
def q21():
    s = kisch.Schematic("q4_21", "Q4.21 input offset voltage")
    nonin(s, "Vos 1mV", "(G-1)k")
    note(s, "V1 models the op-amp's input offset voltage Vos = 1 mV (a real part has no such pin)\n"
            "output offset = Vos × noise gain (1 + R2/R1): 1.0 mV, 10.0 mV, 100 mV, 995 mV for G = 1, 10, 100, 1000\n"
            "a gain of 1000 turns 1 mV into 1 V (the 0.5 % shortfall is the finite open-loop gain)", (12.7, 112.0))
    return s


# ---------------------------------------------------------------------------- Q4.22
def q22():
    s = kisch.Schematic("q4_22", "Q4.22 input bias current")
    ox, oy = 76.2, 58.42
    u = oa(s, "U1", "op-amp", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    rc = hr(s, "R3", "R/2", (50.8, pp[1])); s.wire(rc.pin("2"), pp); s.wire(rc.pin("1"), (rc.pin("1")[0] - 3.81, pp[1])); s.gnd((rc.pin("1")[0] - 3.81, pp[1]))
    xq = 63.5; s.dot((xq, pp[1])); ip = idc(s, "I1", "100nA", (xq, pp[1] + 10.16)); s.wire((xq, pp[1]), ip.pin("1")); s.gnd(ip.pin("2"))
    xl, xr = ox - 25.4, po[0] + 7.62
    s.wire(pm, (xl, pm[1])); s.dot((xl, pm[1]))
    r1 = hr(s, "R1", "R", (xl - 20.32, pm[1])); s.wire((xl, pm[1]), r1.pin("2")); s.wire(r1.pin("1"), (r1.pin("1")[0] - 3.81, pm[1])); s.gnd((r1.pin("1")[0] - 3.81, pm[1]))
    xi = xl - 8.0; s.dot((xi, pm[1])); im = idc(s, "I2", "100nA", (xi, pm[1] + 10.16)); s.wire((xi, pm[1]), im.pin("1")); s.gnd(im.pin("2"))
    rf = hr(s, "R2", "R", (ox, oy + 30.48))
    s.wire((xl, pm[1]), (xl, rf.pin("1")[1]), rf.pin("1")); s.wire(rf.pin("2"), (xr, rf.pin("2")[1]), (xr, po[1])); s.wire(po, (xr, po[1])); s.dot((xr, po[1]))
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    note(s, "unity inverting amplifier with the signal source set to 0 V: I1, I2 model the input bias currents (100 nA drawn from each input)\n"
            "without R3 the - input current flows through R2: error = IB·R2 = 1 mV, 10 mV, 100 mV, 1 V for R = 10 k, 100 k, 1 M, 10 M\n"
            "R3 = R1 ∥ R2 = R/2 makes the + input drop equal and cancels it (simulated 5e-12 V residual)", (12.7, 110.0))
    return s


# ---------------------------------------------------------------------------- Q4.23
def q23():
    s = kisch.Schematic("q4_23", "Q4.23 slew rate of a follower")
    ox, oy = 76.2, 58.42
    u = oa(s, "U1", "op-amp (SR 1V/µs)", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "1V / 8V pk 100kHz", (12.7, pp[1] + 12.7), ref_at=(10.16, pp[1] + 11.4), val_at=(10.16, pp[1] + 13.9), justify="right")
    s.wire(v1.pin("1"), (12.7, pp[1]), pp); s.gnd(v1.pin("2"))
    xr = po[0] + 7.62; xl = ox - 25.4
    s.wire(po, (xr, po[1])); s.dot((xr, po[1])); s.wire((xr, po[1]), (xr, oy + 25.4), (xl, oy + 25.4), (xl, pm[1]), pm)
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    note(s, "1 V pk at 100 kHz needs 2π·f·Vp = 0.63 V/µs: below the 1 V/µs limit, the output follows (0.010 V error)\n"
            "8 V pk needs 5.0 V/µs: the output is a triangle with 1.00 V/µs edges (4.1 V pk)\n"
            "full-power bandwidth = SR/(2π·Vp) = 19.9 kHz for 8 V pk", (12.7, 100.0))
    return s


# ---------------------------------------------------------------------------- Q4.24
def q24():
    s = kisch.Schematic("q4_24", "Q4.24 gain-bandwidth trade-off")
    nonin(s, "ac 1mV", "(G-1)k", vtype="Simulation_SPICE:VSIN")
    note(s, "op-amp GBW = 1 MHz, G = 1 + R2/R1 with R1 = 1 k: closed-loop bandwidth = GBW/G\n"
            "simulated -3 dB: 984 kHz (G = 1), 100 kHz (G = 10), 10.0 kHz (G = 100), 1.0 kHz (G = 1000)\n"
            "gain and bandwidth trade one for the other; the product stays 1 MHz", (12.7, 112.0))
    return s


# ---------------------------------------------------------------------------- Q4.25
def q25():
    s = kisch.Schematic("q4_25", "Q4.25 DC error budget")
    nonin(s, "Vos 0.5mV", "100k", rs="1k", ibp="50nA", ibm="50nA")
    note(s, "G = 1 + 100 k/100 Ω = 1001, Rs = 1 kΩ; V1 = Vos, I1/I2 = bias current of each input\n"
            "Vos alone: G·Vos = 498 mV;  IB alone: G·(-IB·Rs) + IB·R2 = -44.8 mV;  both: 453 mV (0.45 mV referred to the input)\n"
            "the Rs drop at the + input and the R2 drop at the - input partly cancel: match the resistances seen by both inputs", (12.7, 112.0))
    return s


BUILD.update({21: q21, 22: q22, 23: q23, 24: q24, 25: q25})


def vbranch(s, kind, ref, val, x, ybus, dy=10.16):
    """Parallel branch hanging from the bus at (x, ybus) down to ground."""
    if kind == "C":
        p = s.part("Device:C", ref, val, (x, ybus + dy), ref_at=(x + 2.54, ybus + dy - 1.27), val_at=(x + 2.54, ybus + dy + 1.27), justify="left")
    elif kind == "I":
        p = idc(s, ref, val, (x, ybus + dy))
    elif kind == "R":
        p = s.part("Device:R", ref, val, (x, ybus + dy), ref_at=(x + 2.54, ybus + dy - 1.27), val_at=(x + 2.54, ybus + dy + 1.27), justify="left")
    else:
        p = s.part("Switch:SW_SPST", ref, val, (x, ybus + dy), rot=90, ref_at=(x + 2.54, ybus + dy - 1.27), val_at=(x + 2.54, ybus + dy + 1.27), justify="left")
    p1, p2 = sorted((p.pin("1"), p.pin("2")), key=lambda q_: q_[1])
    s.wire((x, ybus), (x, p1[1]), p1) if abs(p1[0] - x) < 0.01 else s.wire((x, ybus), p1)
    s.gnd(p2)
    return p


def peak_detector(s, ox=60.96, oy=58.42, branches=(("C", "C1", "10nF"),), sdrv=None, uval="op-amp"):
    u = oa(s, "U1", uval, (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    v1 = s.part("Simulation_SPICE:VSIN", "V1", sdrv or "2kHz bursts", (12.7, pp[1] + 12.7), ref_at=(10.16, pp[1] + 11.4), val_at=(10.16, pp[1] + 13.9), justify="right")
    s.wire(v1.pin("1"), (12.7, pp[1]), pp); s.gnd(v1.pin("2"))
    d = dd(s, "D1", "D", (ox + 22.86, oy)); s.wire(po, d.pin("2"))
    xp = ox + 36.0; s.wire(d.pin("1"), (xp, oy))
    xs = [xp + 12.7*i for i in range(len(branches))]
    for x, (k, r, v) in zip(xs, branches):
        vbranch(s, k, r, v, x, oy); s.dot((x, oy))
    xe = xs[-1] + 8.0
    s.wire((xp, oy), (xe, oy)); s.dot((xe, oy)); s.label("VOUT", (xe + 6.0, oy)); s.wire((xe, oy), (xe + 6.0, oy))
    yfb = oy + 30.48
    s.wire((xe, oy), (xe, yfb), (ox - 20.0, yfb), (ox - 20.0, pm[1]), pm)
    return u


def q26():
    s = kisch.Schematic("q4_26", "Q4.26 peak detector")
    peak_detector(s, branches=(("C", "C1", "10nF"), ("I", "I1", "1µA leak"), ("S", "SW1", "reset")))
    note(s, "diode inside the loop: C1 charges to the highest input peak, the loop removes the diode drop (holds 0.98 V, then 1.93 V)\n"
            "I1 = leakage / bias current: the hold droops at I/C = 1 µA / 10 nF = 0.10 V/ms (simulated 0.102)\n"
            "SW1 (closed 8.0-8.4 ms) discharges C1: output returns to -0.010 V, then the detector follows the 0.5 V bursts", (12.7, 110.0))
    return s


def q30():
    s = kisch.Schematic("q4_30", "Q4.30 peak detector slew limit")
    peak_detector(s, branches=(("C", "C1", "1nF"),), sdrv="0.5 V then 1 V pk, 20kHz", uval="op-amp (SR 0.5 or 20 V/µs)")
    note(s, "same circuit with two op-amps: while the input is below the held value the diode is off and the output sits at -13.4 V\n"
            "slow part (0.5 V/µs): recovery takes 28 µs, longer than the positive half-cycle (25 µs): it holds only 0.496 V of the 1 V peaks\n"
            "fast part (20 V/µs): recovers in 0.7 µs and holds 0.997 V; a diode clamp or a faster op-amp fixes it", (12.7, 110.0))
    return s


def q27():
    s = kisch.Schematic("q4_27", "Q4.27 sample-and-hold")
    ox, oy = 96.52, 58.42
    u = oa(s, "U1", "op-amp (follower)", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "1V 100Hz", (12.7, pp[1] + 12.7), ref_at=(10.16, pp[1] + 11.4), val_at=(10.16, pp[1] + 13.9), justify="right")
    sw = s.part("Switch:SW_SPST", "SW1", "sample (0.3 ms)", (36.0, pp[1] - 5.0), rot=90, ref_at=(36.0, pp[1] - 11.0), val_at=(36.0, pp[1] - 8.4))
    s.wire(v1.pin("1"), (12.7, pp[1]), (12.7, sw.pin("1")[1]), sw.pin("1")) if abs(sw.pin("1")[1] - pp[1]) > 0.01 else s.wire(v1.pin("1"), (12.7, pp[1]), sw.pin("1"))
    s.gnd(v1.pin("2"))
    xh = 62.0; yh = sw.pin("2")[1]
    s.wire(sw.pin("2"), (xh + 12.7, yh)); s.dot((xh, yh)); s.dot((xh + 12.7, yh))
    vbranch(s, "C", "C1", "1nF", xh, yh); vbranch(s, "I", "I1", "50nA leak", xh + 12.7, yh)
    s.wire((xh + 12.7, yh), (xh + 28.0, yh), (xh + 28.0, pp[1]), pp)
    xr = po[0] + 7.62; xl = ox - 25.4
    s.wire(po, (xr, po[1])); s.dot((xr, po[1])); s.wire((xr, po[1]), (xr, oy + 25.4), (xl, oy + 25.4), (xl, pm[1]), pm)
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    note(s, "SW1 closes for 0.3 ms: C1 (1 nF) follows the input through SW1's 1 kΩ and the follower buffers it\n"
            "after SW1 opens the held value droops at I/C = 50 nA / 1 nF = 0.050 V/ms (simulated 0.050 V/ms)\n"
            "samples 0.186, 0.427, -0.877 V against inputs 0.187, 0.426, -0.876 V", (12.7, 100.0))
    return s


def q28():
    s = kisch.Schematic("q4_28", "Q4.28 clamp")
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "1V 1kHz", (12.7, 62.0), ref_at=(10.16, 60.7), val_at=(10.16, 63.3), justify="right")
    s.gnd(v1.pin("2")); yt, yb = 30.0, 100.0
    s.wire(v1.pin("1"), (12.7, yt)); s.wire(v1.pin("1"), (12.7, yb)); s.dot(v1.pin("1"))
    # passive clamp
    c1 = s.part("Device:C", "C1", "1µF", (30.0, yt), rot=90, ref_at=(30.0, yt - 5.0), val_at=(30.0, yt + 4.5))
    s.wire((12.7, yt), c1.pin("1")); xx = 48.0
    s.wire(c1.pin("2"), (xx + 25.4, yt)); s.dot((xx, yt))
    dp = s.part("Device:D", "D1", "D", (xx, yt + 10.16), rot=270, ref_at=(xx + 2.54, yt + 8.9), val_at=(xx + 2.54, yt + 11.4), justify="left")
    s.wire((xx, yt), dp.pin("1")); s.gnd(dp.pin("2"))
    s.label("VOUT_P", (xx + 31.4, yt)); s.wire((xx + 25.4, yt), (xx + 31.4, yt))
    rl = vbranch(s, "R", "R3", "100k", xx + 25.4, yt); s.dot((xx + 25.4, yt))
    # active clamp
    c2 = s.part("Device:C", "C2", "1µF", (30.0, yb), rot=90, ref_at=(30.0, yb - 5.0), val_at=(30.0, yb + 4.5))
    s.wire((12.7, yb), c2.pin("1"))
    ox, oy = 86.0, yb + 4.0
    u = oa(s, "U1", "op-amp", (ox, oy)); pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    xn = pm[0] - 12.0
    s.wire(c2.pin("2"), (xn, yb), (xn, pm[1]), pm) if False else None
    s.wire(c2.pin("2"), (xn, c2.pin("2")[1])); s.wire((xn, c2.pin("2")[1]), (xn, pm[1]), pm); s.dot((xn, c2.pin("2")[1]))
    s.wire(pp, (pp[0] - 6.0, pp[1])); s.gnd((pp[0] - 6.0, pp[1]))
    d2 = dd(s, "D2", "D", (po[0] + 12.0, oy)); s.wire(po, d2.pin("2"))
    xo = d2.pin("1")[0] + 6.0; s.wire(d2.pin("1"), (xo, oy)); s.dot((xo, oy)); s.wire((xo, oy), (xo, oy + 22.0), (xn, oy + 22.0), (xn, pm[1])); s.dot((xn, pm[1]))
    s.wire((xo, oy), (xo + 8.0, oy)); s.dot((xo + 8.0, oy)); s.label("VOUT_A", (xo + 14.0, oy)); s.wire((xo + 8.0, oy), (xo + 14.0, oy))
    vbranch(s, "R", "R4", "100k", xo + 8.0, oy)
    note(s, "top: diode clamp - negative peaks stop at one diode drop below ground: min -0.600 V, max 1.398 V\n"
            "bottom: the op-amp drives D2 so the diode drop is divided by the loop gain: min -0.009 V, max 2.006 V\n"
            "(brief ringing at the first clamp: the op-amp drives a 1 µF capacitor)", (12.7, 135.0))
    return s


def q29():
    s = kisch.Schematic("q4_29", "Q4.29 absolute-value circuit")
    ox, oy = 66.0, 50.0
    u1 = oa(s, "U1", "half-wave", (ox, oy)); pm, pp, po = u1.pin("-"), u1.pin("+"), u1.pin("5")
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "1V / 0.1V 1kHz", (12.7, 70.0), ref_at=(10.16, 68.7), val_at=(10.16, 71.3), justify="right")
    s.gnd(v1.pin("2")); s.wire(v1.pin("1"), (12.7, 12.0)); s.wire(v1.pin("1"), (12.7, 70.0 - 3.81)) if False else None
    r1 = hr(s, "R1", "10k", (32.0, pm[1])); xn = pm[0] - 8.0
    s.wire(v1.pin("1"), (12.7, pm[1]), r1.pin("1")); s.wire(r1.pin("2"), (xn, pm[1]), pm); s.dot((xn, pm[1]))
    s.wire(pp, (pp[0] - 6.0, pp[1])); s.gnd((pp[0] - 6.0, pp[1]))
    # Rf from N1 over the top to H
    xh = po[0] + 42.0
    rf = hr(s, "R2", "10k", (ox + 14.0, pm[1] - 32.0))
    s.wire((xn, pm[1]), (xn, rf.pin("1")[1]), rf.pin("1")); s.wire(rf.pin("2"), (xh, rf.pin("2")[1]), (xh, po[1])); s.dot((xh, po[1]))
    # D1: O1 -> N1 (anode at O1), D2: H -> O1 (anode at H)
    d1 = dd(s, "D1", "D", (ox + 24.0, pm[1] + 18.0)); xo = po[0] + 8.0
    s.wire(po, (xo, po[1]), (xo, d1.pin("2")[1]), d1.pin("2")); s.dot((xo, po[1]))
    s.wire(d1.pin("1"), (d1.pin("1")[0] + 6.0, d1.pin("1")[1]), (d1.pin("1")[0] + 6.0, pm[1] + 26.0), (xn, pm[1] + 26.0), (xn, pm[1]))
    d2 = s.part("Device:D", "D2", "D", (ox + 24.0, po[1] - 0.0), rot=0, ref_at=(ox + 24.0, po[1] - 4.5), val_at=(ox + 24.0, po[1] + 4.5))
    s.wire((xo, po[1]), d2.pin("1")); s.wire(d2.pin("2"), (xh, po[1]))
    # summing amplifier
    ox2, oy2 = 168.0, 50.0
    u2 = oa(s, "U2", "summer", (ox2, oy2)); pm2, pp2, po2 = u2.pin("-"), u2.pin("+"), u2.pin("5")
    s.wire(pp2, (pp2[0] - 6.0, pp2[1])); s.gnd((pp2[0] - 6.0, pp2[1]))
    xn2 = pm2[0] - 10.0
    ra = hr(s, "R3", "10k", (xn2 - 14.0, pm2[1] - 8.0)); rb = hr(s, "R4", "5k", (xn2 - 14.0, pm2[1] + 6.0))
    s.wire((xn2, pm2[1]), pm2); s.dot((xn2, pm2[1]))
    s.wire(ra.pin("2"), (xn2, ra.pin("2")[1]), (xn2, pm2[1])); s.wire(rb.pin("2"), (xn2, rb.pin("2")[1]), (xn2, pm2[1]))
    s.wire((12.7, 12.0), (ra.pin("1")[0] - 6.0, 12.0), (ra.pin("1")[0] - 6.0, ra.pin("1")[1]), ra.pin("1")); s.dot((12.7, pm[1]))
    s.wire((xh, po[1]), (xh, rb.pin("1")[1]), rb.pin("1"))
    rg = hr(s, "R5", "10k", (ox2, pm2[1] - 28.0)); xr = po2[0] + 6.0
    s.wire((xn2, pm2[1]), (xn2, rg.pin("1")[1]), rg.pin("1")); s.wire(rg.pin("2"), (xr, rg.pin("2")[1]), (xr, po2[1])); s.wire(po2, (xr, po2[1])); s.dot((xr, po2[1]))
    s.wire((xr, po2[1]), (xr + 8.0, po2[1])); s.label("VOUT = |VIN|", (xr + 8.0, po2[1]))
    note(s, "U1 stage: H = -V1 for V1 > 0 and 0 for V1 < 0 (the diodes switch the loop, no diode drop appears in H)\n"
            "U2 sums: VOUT = -(V1 + 2·H) = |V1|, for 1 V pk: peak 1.000 V, 15.6 mV rms error; for 0.1 V pk: 0.100 V peak, 5.6 mV rms error\n"
            "the error is concentrated at the zero crossings, where the loop must slew across the diode drop", (12.7, 112.0))
    return s


BUILD.update({26: q26, 27: q27, 28: q28, 29: q29, 30: q30})


def q31():
    s = kisch.Schematic("q4_31", "Q4.31 current-input integrator bias ramp")
    u, c, xl, xr, pm, pp, po, ox, oy = integ(s, "", "", "", "", "0.1µF", None)
    s.wire(pp, (pp[0] - 7.62, pp[1])); s.gnd((pp[0] - 7.62, pp[1]))
    xi = xl - 2.0; i1 = idc(s, "I1", "IB", (xi, pm[1] + 12.0)); s.wire((xl, pm[1]), (xi, pm[1])); s.wire((xi, pm[1]), i1.pin("1")); s.gnd(i1.pin("2")); s.dot((xi, pm[1])) if False else None
    note(s, "current-input integrator (photodiode-style): with no signal the input bias current IB (I1) is integrated by C1\n"
            "ramp = IB/C = 0.400, 0.040, 0.004 V/s for IB = 40 nA, 4 nA, 0.4 nA (simulated 0.4000, 0.0400, 0.0040 V/s)\n"
            "the best op-amp for a current-input integrator is the one with the smallest bias current", (12.7, 100.0))
    return s


def q32():
    s = kisch.Schematic("q4_32", "Q4.32 voltage-input integrator drift")
    u, c, xl, xr, pm, pp, po, ox, oy = integ(s, "", "", "", "1M", "0.1µF", None)
    r1 = s.part("Device:R", "R1", "1M", (xl - 14.0, pm[1] + 10.16), ref_at=(xl - 11.5, pm[1] + 8.9), val_at=(xl - 11.5, pm[1] + 11.4))
    s.wire((xl, pm[1]), (xl - 14.0, pm[1]), r1.pin("1")); s.gnd(r1.pin("2"))
    xi = xl - 4.0; i1 = idc(s, "I1", "IB", (xi, pm[1] + 22.0)); s.wire((xi, pm[1]), (xi, i1.pin("1")[1]), i1.pin("1")); s.gnd(i1.pin("2")); s.dot((xi, pm[1]))
    vo = s.part("Simulation_SPICE:VDC", "V1", "Vos", (12.7, pp[1] + 12.7), ref_at=(10.16, pp[1] + 11.4), val_at=(10.16, pp[1] + 13.9), justify="right")
    s.wire(vo.pin("1"), (12.7, pp[1]), pp); s.gnd(vo.pin("2"))
    note(s, "input grounded: V1 models Vos, I1 the bias current; the ramp rate is IE/C with IE = IB + Vos/R\n"
            "bipolar (IB 40 nA, Vos 25 µV): IE = 40.0 nA -> 0.400 V/s\n"
            "CMOS (IB 4 pA, Vos 3 mV): IE = 3.0 nA -> 0.030 V/s;  bias-cancelled (IB 0.1 nA, Vos 25 µV): IE = 0.125 nA -> 0.0012 V/s\n"
            "the lowest-IB part is not automatically best: Vos/R can dominate", (12.7, 112.0))
    return s


def q33():
    s = kisch.Schematic("q4_33", "Q4.33 T-network feedback")
    ox, oy = 76.2, 58.42
    u = oa(s, "U1", "op-amp", (ox, oy)); pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    vo = s.part("Simulation_SPICE:VDC", "V1", "Vos 1mV", (12.7, pp[1] + 12.7), ref_at=(10.16, pp[1] + 11.4), val_at=(10.16, pp[1] + 13.9), justify="right")
    s.wire(vo.pin("1"), (12.7, pp[1]), pp); s.gnd(vo.pin("2"))
    xl, xr = ox - 25.4, po[0] + 7.62
    s.wire(pm, (xl, pm[1])); s.dot((xl, pm[1]))
    i1 = idc(s, "I1", "1µA in", (xl - 14.0, pm[1] + 10.16)); s.wire((xl, pm[1]), (xl - 14.0, pm[1]), i1.pin("1")); s.gnd(i1.pin("2"))
    ra = hr(s, "R1", "100k", (ox - 8.0, oy + 30.0)); rb = hr(s, "R2", "100k", (xr - 3.81, oy + 30.0))
    s.wire((xl, pm[1]), (xl, ra.pin("1")[1]), ra.pin("1")); s.wire(ra.pin("2"), rb.pin("1")); s.wire(rb.pin("2"), (xr, rb.pin("2")[1]), (xr, po[1])); s.wire(po, (xr, po[1])); s.dot((xr, po[1]))
    xm = (ra.pin("2")[0] + rb.pin("1")[0])/2.0; ym = ra.pin("2")[1]
    rc = s.part("Device:R", "R3", "1.02k", (xm, ym + 10.16), ref_at=(xm + 2.54, ym + 8.9), val_at=(xm + 2.54, ym + 11.4)); s.wire((xm, ym), rc.pin("1")); s.dot((xm, ym)); s.gnd(rc.pin("2"))
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    note(s, "T-network equivalent resistance = R1 + R2 + R1·R2/R3 = 10.0 MΩ: 1 µA in gives -10.0 V (simulated -9.90 V including the offset)\n"
            "with Vos = 1 mV and no input: the 10 MΩ resistor gives 1.0 mV at the output, the T-network 99 mV (about 100 × Vos)\n"
            "the divider R3 makes the op-amp's offset look 100 times larger in a transresistance stage", (12.7, 118.0))
    return s


def q34():
    s = kisch.Schematic("q4_34", "Q4.34 two-switch cure for FET leakage")
    ox, oy = 76.2, 58.42
    u = oa(s, "U1", "op-amp", (ox, oy)); pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    s.wire(pp, (pp[0] - 7.62, pp[1])); s.gnd((pp[0] - 7.62, pp[1]))
    xl, xr = ox - 25.4, po[0] + 7.62
    s.wire(pm, (xl, pm[1])); s.dot((xl, pm[1]))
    i1 = idc(s, "I1", "1µA, 0.5 s", (xl - 14.0, pm[1] + 10.16)); s.wire((xl, pm[1]), (xl - 14.0, pm[1]), i1.pin("1")); s.gnd(i1.pin("2"))
    yc = oy - 28.0
    c = s.part("Device:C", "C1", "0.1µF", (ox, yc), rot=90, ref_at=(ox, yc - 3.8), val_at=(ox, yc + 4.5))
    s.wire((xl, pm[1]), (xl, yc), c.pin("1")); s.wire(c.pin("2"), (xr, yc), (xr, po[1])); s.wire(po, (xr, po[1])); s.dot((xr, po[1]))
    ys = oy + 28.0
    s1 = s.part("Switch:SW_SPST", "Q1", "FET switch", (xl + 5.08, ys), rot=0, ref_at=(xl + 5.08, ys - 5.0), val_at=(xl + 5.08, ys - 2.5))
    s2 = s.part("Switch:SW_SPST", "Q2", "FET switch", (xr - 5.08, ys), rot=0, ref_at=(xr - 5.08, ys - 5.0), val_at=(xr - 5.08, ys - 2.5))
    s.wire((xl, pm[1]), (xl, ys))
    s.wire(s1.pin("2"), s2.pin("1")); xx = (s1.pin("2")[0] + s2.pin("1")[0])/2.0; s.dot((xx, ys))
    r2 = s.part("Device:R", "R2", "10k", (xx, ys + 10.16), ref_at=(xx + 2.54, ys + 8.9), val_at=(xx + 2.54, ys + 11.4)); s.wire((xx, ys), r2.pin("1")); s.gnd(r2.pin("2"))
    s.wire((xr, po[1]), (xr, ys)); s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    note(s, "integrator held at -5 V after a 1 µA input for 0.5 s; Q1 and Q2 (switched together, off here) replace the single reset FET\n"
            "a leaky single FET (1 GΩ off-state) across C1 droops the held value by 0.118 V in 2.4 s; this circuit droops by 0.0000 V\n"
            "Q1 has no voltage across it (both ends at ground), Q2's leakage goes to ground through R2", (12.7, 118.0))
    return s


def q35():
    s = kisch.Schematic("q4_35", "Q4.35 stabilised differentiator")
    ox, oy = 96.52, 58.42
    u = oa(s, "U1", "op-amp", (ox, oy)); pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    s.wire(pp, (pp[0] - 7.62, pp[1])); s.gnd((pp[0] - 7.62, pp[1]))
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "1kHz triangle", (12.7, pm[1] + 12.7), ref_at=(10.16, pm[1] + 11.4), val_at=(10.16, pm[1] + 13.9), justify="right")
    r1 = hr(s, "R1", "1k (stabiliser)", (32.0, pm[1])); c1 = hr(s, "C1", "10nF", (56.0, pm[1]), lib="Device:C")
    s.wire(v1.pin("1"), (12.7, pm[1]), r1.pin("1")); s.gnd(v1.pin("2")); s.wire(r1.pin("2"), c1.pin("1"))
    xl = ox - 25.4; xr = po[0] + 7.62
    s.wire(c1.pin("2"), (xl, pm[1])); s.wire((xl, pm[1]), pm); s.dot((xl, pm[1]))
    rf = hr(s, "R2", "10k", (ox, oy - 34.0)); cf = hr(s, "C2", "1nF", (ox, oy - 46.0), lib="Device:C")
    for part in (rf, cf):
        s.wire((xl, pm[1]), (xl, part.pin("1")[1]), part.pin("1")); s.wire(part.pin("2"), (xr, part.pin("2")[1]), (xr, po[1]))
    s.wire(po, (xr, po[1])); s.dot((xr, po[1]))
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    note(s, "ideal output = -R2·C1·dVin/dt = ∓0.40 V for the 4 V/ms triangle\n"
            "basic circuit (no R1, no C2): rings at the op-amp's second pole, peak 1.10 V, 1.57 V pk-pk ripple on the flat sections\n"
            "with R1 = 1 kΩ and C2 = 1 nF: clean ±0.40 V square wave, rounded edges; above 1/(2π·R1·C1) = 16 kHz it acts as an integrator", (12.7, 100.0))
    return s


BUILD.update({31: q31, 32: q32, 34: q34, 33: q33, 35: q35})


def sup(s, u, pre, name, at):
    """Single-supply rails for an op-amp: +V symbol on V+, ground on V-."""
    ox, oy = at
    pp = s.part("power:" + name, f"#PWR{pre}p", name, (ox - 2.54, oy - 15.24), hide_ref=True, justify="",
                ref_at=(ox - 2.54, oy - 11), val_at=(ox - 2.54, oy - 18.5))
    s.wire(u.pin("V+"), pp.pin("1")); s.gnd(u.pin("V-"))


def vpart(s, lib, ref, val, x, y, side=1.0):
    """Vertical two-terminal part with its text to the right (side=1) or left (side=-1) of the body."""
    just = "left" if side > 0 else "right"
    return s.part(lib, ref, val, (x, y), ref_at=(x + 2.54 * side, y - 1.27), val_at=(x + 2.54 * side, y + 1.27), justify=just)


def ss_stage(s, pre, oy, ids, vtext, cin, bias, ground_leg):
    """ids = (U, V, Cin, Rbias1, Rbias2, Rf, Rg, Cg) reference designators."""
    uid, vid, cid, rb1, rb2, rfid, rgid, cgid = ids
    ox = 76.2
    u = oa(s, uid, "op-amp", (ox, oy), rails=False)
    sup(s, u, pre, "+12V", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    v1 = s.part("Simulation_SPICE:VSIN", vid, vtext, (12.7, pp[1] + 12.7), ref_at=(10.16, pp[1] + 11.4), val_at=(10.16, pp[1] + 13.9), justify="right")
    c1 = hr(s, cid, cin, (25.4, pp[1]), lib="Device:C")
    s.wire(v1.pin("1"), (12.7, pp[1]), c1.pin("1")); s.gnd(v1.pin("2"))
    xb = 38.1
    s.wire(c1.pin("2"), (xb, pp[1]), pp); s.dot((xb, pp[1]))
    if bias == "single":
        rb = vpart(s, "Device:R", rb1, "1M", xb, pp[1] + 10.16, side=-1)
        s.wire((xb, pp[1]), rb.pin("1")); s.gnd(rb.pin("2"))
    else:
        ra = vpart(s, "Device:R", rb1, "220k", xb, pp[1] - 10.16, side=-1)
        rb = vpart(s, "Device:R", rb2, "220k", xb, pp[1] + 10.16, side=-1)
        s.wire((xb, pp[1]), ra.pin("2")); s.wire((xb, pp[1]), rb.pin("1")); s.gnd(rb.pin("2"))
        pw = s.part("power:+12V", f"#PWR{pre}b", "+12V", (xb, pp[1] - 20.32), hide_ref=True, justify="", ref_at=(xb, pp[1] - 17), val_at=(xb + 6.5, pp[1] - 20.32))
        s.wire(pw.pin("1"), ra.pin("1"))
    xl, xr = ox - 25.4, po[0] + 7.62
    rf = hr(s, rfid, "100k", (ox, oy + 25.4))
    s.wire(po, (xr, po[1]), (xr, rf.pin("2")[1]), rf.pin("2")); s.dot((xr, po[1]))
    s.wire(rf.pin("1"), (xl, rf.pin("1")[1]), (xl, pm[1]), pm); s.dot((xl, pm[1]))
    r1 = vpart(s, "Device:R", rgid, "1k", xl, pm[1] + 10.16, side=1)
    s.wire((xl, pm[1]), r1.pin("1"))
    if ground_leg == "cap":
        cg = vpart(s, "Device:C", cgid, "15µF", xl, pm[1] + 20.32, side=1)
        s.wire(r1.pin("2"), cg.pin("1")); s.gnd(cg.pin("2"))
    else:
        s.gnd(r1.pin("2"))
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT" + ("" if pre == "a" else "_B"), (xr + 7.62, po[1]))
    return u


def q36():
    s = kisch.Schematic("q4_36", "Q4.36 single-supply ac amplifier")
    ss_stage(s, "a", 38.1, ("U1", "V1", "C1", "R3", None, "R2", "R1", None), "10mV 1kHz", "0.1µF", "single", "gnd")
    ss_stage(s, "b", 118.1, ("U2", "V2", "C2", "R4", "R5", "R6", "R7", "C3"), "10mV 1kHz", "0.22µF", "divider", "cap")
    note(s, "top (defective): the input is centred on ground, but a 411-type output cannot go below about +1.5 V: gain 101 on 10 mV peak = 1.0 V, so the output sits at 1.50 V (no signal);\n"
            "a rail-to-rail-output op-amp would give only the positive half-cycles (0.02 to 1.01 V)\n"
            "bottom: R4/R5 bias the input at V+/2 = 6 V and C3 keeps the dc gain at 1: the output is a complete 1 kHz sine, 4.98 to 7.00 V around 5.99 V (gain 101 = 40 dB)", (12.7, 188.0))
    return s


def q37():
    s = kisch.Schematic("q4_37", "Q4.37 output swing on a 5 V supply")
    ox, oy = 76.2, 58.42
    u = oa(s, "U1", "op-amp (ground-sensing, rail-to-rail output)", (ox, oy), rails=False)
    sup(s, u, "", "+5V", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "0-1.5V triangle", (12.7, pp[1] + 12.7), ref_at=(10.16, pp[1] + 11.4), val_at=(10.16, pp[1] + 13.9), justify="right")
    s.wire(v1.pin("1"), (12.7, pp[1]), pp); s.gnd(v1.pin("2"))
    xl, xr = ox - 25.4, po[0] + 7.62
    rf = hr(s, "R2", "30k", (ox, oy + 25.4))
    s.wire(po, (xr, po[1]), (xr, rf.pin("2")[1]), rf.pin("2")); s.dot((xr, po[1]))
    s.wire(rf.pin("1"), (xl, rf.pin("1")[1]), (xl, pm[1]), pm); s.dot((xl, pm[1]))
    r1 = vpart(s, "Device:R", "R1", "10k", xl, pm[1] + 10.16, side=-1)
    s.wire((xl, pm[1]), r1.pin("1")); s.gnd(r1.pin("2"))
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    note(s, "gain 1 + R2/R1 = 4, +5 V single supply: the ground-sensing op-amp follows 4 x Vin from 0.02 V up to 4.98 V (input up to 1.245 V)\n"
            "a general-purpose op-amp (about 1.5 V from each rail) is linear only for outputs between 1.5 and 3.5 V, i.e. 0.375 V < Vin < 0.875 V:\n"
            "it stays at 1.50 V near ground and clips at 3.50 V (simulated), so its 2.0 V output span replaces the 4.96 V of the rail-to-rail part", (12.7, 112.0))
    return s


def q38():
    s = kisch.Schematic("q4_38", "Q4.38 single-supply photometer")
    ox, oy = 76.2, 58.42
    u = oa(s, "U1", "op-amp (ground-sensing)", (ox, oy), rails=False)
    sup(s, u, "", "+5V", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    vo = s.part("Simulation_SPICE:VDC", "V1", "Vos (0, ±10mV)", (12.7, pp[1] + 12.7), ref_at=(10.16, pp[1] + 11.4), val_at=(10.16, pp[1] + 13.9), justify="right")
    s.wire(vo.pin("1"), (12.7, pp[1]), pp); s.gnd(vo.pin("2"))
    xl, xr = ox - 25.4, po[0] + 7.62
    s.wire(pm, (xl, pm[1])); s.dot((xl, pm[1]))
    i1 = idc(s, "I1", "photocurrent 0-500nA", (xl - 14.0, pm[1] + 10.16)); s.wire((xl, pm[1]), (xl - 14.0, pm[1]), i1.pin("1")); s.gnd(i1.pin("2"))
    rf = hr(s, "R1", "10M", (ox, oy - 34.0)); cf = hr(s, "C1", "10pF", (ox, oy - 46.0), lib="Device:C")
    for part in (rf, cf):
        s.wire((xl, pm[1]), (xl, part.pin("1")[1]), part.pin("1")); s.wire(part.pin("2"), (xr, part.pin("2")[1]), (xr, po[1]))
    s.wire(po, (xr, po[1])); s.dot((xr, po[1]))
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    note(s, "output = 10 MΩ x I: 0.5 µA gives 5.0 V full scale (simulated 4.9995 V); C1 and R1 form a 1.6 kHz low-pass\n"
            "a ±10 mV offset adds ±10 mV (0.2 % of full scale) at every current (simulated +9.5 and -10.5 mV including 0.5 mV of dynamic lag), so no trim is needed\n"
            "the output cannot go below ground, so a negative offset hides the first 1 nA (10 mV / 10 MΩ) of photocurrent", (12.7, 112.0))
    return s


def q39():
    s = kisch.Schematic("q4_39", "Q4.39 rail splitter")
    ox, oy = 76.2, 58.42
    u = oa(s, "U1", "follower", (ox, oy), rails=False)
    sup(s, u, "", "+9V", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    xd = 31.75
    ra = vpart(s, "Device:R", "R1", "100k", xd, pp[1] - 10.16)
    rb = vpart(s, "Device:R", "R2", "100k", xd, pp[1] + 10.16)
    pw = s.part("power:+9V", "#PWRbat", "+9V", (xd, pp[1] - 20.32), hide_ref=True, justify="", ref_at=(xd, pp[1] - 17), val_at=(xd + 6.5, pp[1] - 20.32))
    s.wire(pw.pin("1"), ra.pin("1")); s.wire(ra.pin("2"), (xd, pp[1]), rb.pin("1")); s.dot((xd, pp[1])); s.gnd(rb.pin("2"))
    xc = 44.45
    cr = vpart(s, "Device:C", "C1", "0.1µF", xc, pp[1] + 10.16)
    s.wire((xd, pp[1]), (xc, pp[1]), pp); s.dot((xc, pp[1])); s.wire((xc, pp[1]), cr.pin("1")); s.gnd(cr.pin("2"))
    xl, xr = ox - 25.4, po[0] + 7.62
    s.wire(pm, (xl, pm[1]), (xl, oy + 22.0), (xr, oy + 22.0), (xr, po[1])); s.dot((xl, pm[1]))
    s.wire(po, (xr, po[1])); s.dot((xr, po[1]))
    rs = hr(s, "R3", "Rs (0 / 5 / 15 Ω)", (xr + 14.0, po[1]), up=3.3)
    s.wire((xr, po[1]), rs.pin("1")); xo = rs.pin("2")[0] + 7.62
    s.wire(rs.pin("2"), (xo, po[1])); s.dot((xo, po[1]))
    cp = vpart(s, "Device:C", "C2", "1µF", xo, po[1] - 10.16)
    cn = vpart(s, "Device:C", "C3", "1µF", xo, po[1] + 10.16)
    pw2 = s.part("power:+9V", "#PWRcp", "+9V", (xo, po[1] - 20.32), hide_ref=True, justify="", ref_at=(xo, po[1] - 17), val_at=(xo + 6.5, po[1] - 20.32))
    s.wire(pw2.pin("1"), cp.pin("1")); s.wire(cp.pin("2"), (xo, po[1]), cn.pin("1")); s.gnd(cn.pin("2"))
    xi = xo + 14.0
    il = idc(s, "I1", "4.5mA step at 50µs", (xi, po[1] + 10.16)); s.wire((xo, po[1]), (xi, po[1]), il.pin("1")); s.gnd(il.pin("2"))
    s.wire((xi, po[1]), (xi + 7.62, po[1])); s.label("VMID", (xi + 7.62, po[1]))
    note(s, "mid-supply follower (the circuit's 'ground' at 4.5 V) with 1 µF decoupling to each rail: a 4.5 mA load step makes the output ring when Rs = 0\n"
            "(dip 4.4 mV, oscillation at the loop-gain crossover); Rs = 5 Ω removes the ringing but leaves a dc error of 22.5 mV (= 4.5 mA x 5 Ω), Rs = 15 Ω leaves 67.5 mV\n"
            "feedback is taken from the op-amp pin, upstream of Rs; the damping resistor trades output impedance for stability", (12.7, 112.0))
    return s


def q40():
    s = kisch.Schematic("q4_40", "Q4.40 zero-crossing detector with input protection")
    ox, oy = 152.4, 58.42
    u = oa(s, "U1", "comparator (single supply)", (ox, oy), rails=False)
    sup(s, u, "", "+5V", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    s.gnd((pm[0] - 7.62, pm[1])); s.wire(pm, (pm[0] - 7.62, pm[1]))
    yb = pp[1]; xP = pp[0] - 7.62
    xRa = xP - 11.0; xB = xRa - 11.0; xR2 = xB - 11.0; xA = xR2 - 11.0; xR1 = xA - 11.0
    v1 = s.part("Simulation_SPICE:VSIN", "V1", "100V pk 50Hz", (xR1 - 17.0, yb + 12.7), ref_at=(xR1 - 19.5, yb + 11.4), val_at=(xR1 - 19.5, yb + 13.9), justify="right")
    r1 = hr(s, "R1", "47k", (xR1, yb)); s.wire(v1.pin("1"), (xR1 - 17.0, yb), r1.pin("1")); s.gnd(v1.pin("2"))
    s.wire(r1.pin("2"), (xA, yb)); s.dot((xA, yb))
    d1 = s.part("Device:D", "D1", "1N914", (xA, yb - 12.0), rot=270, ref_at=(xA + 4.5, yb - 13.3), val_at=(xA + 4.5, yb - 10.8), justify="left")
    d2 = s.part("Device:D", "D2", "1N914", (xA, yb + 12.0), rot=270, ref_at=(xA + 4.5, yb + 10.7), val_at=(xA + 4.5, yb + 13.2), justify="left")
    pw = s.part("power:+5V", "#PWRd", "+5V", (xA, yb - 24.0), hide_ref=True, justify="", ref_at=(xA, yb - 20.7), val_at=(xA + 6.0, yb - 24.0))
    s.wire(pw.pin("1"), d1.pin("1")); s.wire(d1.pin("2"), (xA, yb)); s.wire((xA, yb), d2.pin("1")); s.gnd(d2.pin("2"))
    r2 = hr(s, "R2", "7.5k", (xR2, yb)); s.wire((xA, yb), r2.pin("1")); s.wire(r2.pin("2"), (xB, yb)); s.dot((xB, yb))
    r3 = vpart(s, "Device:R", "R3", "6.2k", xB, yb + 10.16); s.wire((xB, yb), r3.pin("1")); s.gnd(r3.pin("2"))
    ra = hr(s, "R4", "10k", (xRa, yb)); s.wire((xB, yb), ra.pin("1")); s.wire(ra.pin("2"), (xP, yb), pp); s.dot((xP, yb))
    xr = po[0] + 7.62; yf = oy - 32.0
    rf = hr(s, "R5", "1M", (ox, yf))
    s.wire(po, (xr, po[1]), (xr, yf), rf.pin("2")); s.dot((xr, po[1]))
    s.wire(rf.pin("1"), (xP, yf), (xP, yb)); 
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("OUT", (xr + 7.62, po[1]))
    note(s, "R1 and the diodes limit node A to -0.60 / +5.60 V for a 100 V peak input (simulated -0.602 to +5.602 V); R2/R3 keep the comparator input above -0.3 V (min -0.27 V)\n"
            "R1 dissipates about 0.48 W at 150 V rms (hence a 3 W part); R5 gives about 50 mV of hysteresis so the output has 4 clean edges in 40 ms (2 cycles)\n"
            "the comparator needs an open-collector/ground-sensing input; the model here is a ground-sensing op-amp with positive feedback", (12.7, 112.0))
    return s


BUILD.update({36: q36, 37: q37, 38: q38, 39: q39, 40: q40})


def diffamp(s, cm, r2v, r4v, vlab, rails, name="op-amp"):
    ox, oy = 110.0, 58.42
    u = oa(s, "U1", name, (ox, oy), rails=False)
    sup(s, u, "", rails, (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    r3 = hr(s, "R3", "100", (56.0, pp[1]))
    xb = 82.0
    s.wire(r3.pin("2"), (xb, pp[1]), pp); s.dot((xb, pp[1]))
    r4 = vpart(s, "Device:R", "R4", r4v, xb, pp[1] + 10.16)
    s.wire((xb, pp[1]), r4.pin("1")); s.gnd(r4.pin("2"))
    xl, xr = ox - 25.4, po[0] + 7.62
    y1 = pm[1] + 16.0; y2 = pm[1] + 32.0
    r1 = hr(s, "R1", "100", (56.0, y1))
    s.wire(r1.pin("2"), (xl, y1)); s.dot((xl, y1)); s.wire(pm, (xl, pm[1]), (xl, y2)); s.dot((xl, pm[1]))
    r2 = hr(s, "R2", r2v, (ox, y2))
    s.wire((xl, y2), r2.pin("1")); s.wire(r2.pin("2"), (xr, y2), (xr, po[1])); s.wire(po, (xr, po[1])); s.dot((xr, po[1]))
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    xv = 36.0; ym = (pp[1] + y1) / 2.0
    v2 = s.part("Simulation_SPICE:VDC", "V2", vlab, (xv, ym), ref_at=(xv - 2.54, ym - 1.27), val_at=(xv - 2.54, ym + 1.27), justify="right")
    s.wire(v2.pin("1"), (xv, pp[1]), r3.pin("1")); s.wire(v2.pin("2"), (xv, y1), r1.pin("1")); s.dot((xv, y1))
    if cm:
        v1 = s.part("Simulation_SPICE:VDC", "V1", "Vcm 1V", (xv, y1 + 12.0), ref_at=(xv - 2.54, y1 + 10.7), val_at=(xv - 2.54, y1 + 13.2), justify="right")
        s.wire(v1.pin("1"), (xv, y1)); s.gnd(v1.pin("2"))
    else:
        s.gnd((xv, y1 + 4.0)); s.wire((xv, y1), (xv, y1 + 4.0))
    return u


def q41():
    s = kisch.Schematic("q4_41", "Q4.41 load-current sensing")
    diffamp(s, True, "19.8k (-1%)", "20.2k (+1%)", "Vshunt 0-50mV", "+12V", "LM358A")
    note(s, "shunt 0.5 mΩ: 0-100 A gives 0-50 mV, differential gain R2/R1 = 200 gives 0-10 V; V1 = 1 V of common-mode from the ground-lead drop\n"
            "ideal resistors: -21.7 mV at 100 A (0.2 % from finite open-loop gain); R2 = 19.8k and R4 = 20.2k: +17 mV at 0 A (common-mode error about +20 mV) and gain 198 (-1 %)\n"
            "the op-amp's negative supply is tied to the low end of the shunt so the common-mode voltage never goes below its negative rail", (12.7, 120.0))
    return s


def q42():
    s = kisch.Schematic("q4_42", "Q4.42 sensor offset budget")
    diffamp(s, False, "20k", "20k", "5mV + Vos", "+12V", "op-amp (Vos in V2)")
    note(s, "10 A through the shunt = 5 mV; V2 carries the signal plus the op-amp's offset Vos; ideal output 1.000 V\n"
            "error = 200 x Vos / 1 V: LM358A 3 mV = 60.0 %, LT1006 80 µV = 1.6 %, LT1077A 40 µV = 0.8 %, zero-drift 5 µV = 0.1 %\n"
            "a 1 % accuracy at 10 % of full-scale current needs Vos below 50 µV", (12.7, 120.0))
    return s


def q43():
    s = kisch.Schematic("q4_43", "Q4.43 stuck-node tracer")
    ox, oy = 110.0, 58.42
    u = oa(s, "U1", "OP193 (±1.5 V)", (ox, oy), rails=False)
    pp1 = s.part("power:+1V5", "#PWR1p", "+1.5V", (ox - 2.54, oy - 15.24), hide_ref=True, justify="", ref_at=(ox - 2.54, oy - 11), val_at=(ox - 2.54, oy - 18.5))
    s.wire(u.pin("V+"), pp1.pin("1"))
    pn = s.part("power:-5V", "#PWR1n", "-1.5V", (ox - 2.54, oy + 15.24), hide_ref=True, justify="", ref_at=(ox - 2.54, oy + 22), val_at=(ox - 2.54, oy + 18.5))
    s.wire(u.pin("V-"), pn.pin("1"))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    s.wire(pp, (pp[0] - 7.62, pp[1])); s.gnd((pp[0] - 7.62, pp[1]))
    xl, xr = ox - 25.4, po[0] + 7.62
    v1 = s.part("Simulation_SPICE:VDC", "V1", "Vin (0.1 mV-1 V)", (20.0, pm[1] + 12.7), ref_at=(17.5, pm[1] + 11.4), val_at=(17.5, pm[1] + 13.9), justify="right")
    r1 = hr(s, "R1", "1k", (50.0, pm[1])); s.wire(v1.pin("1"), (20.0, pm[1]), r1.pin("1")); s.gnd(v1.pin("2"))
    s.wire(r1.pin("2"), (xl, pm[1])); s.wire((xl, pm[1]), pm); s.dot((xl, pm[1]))
    yf = oy - 32.0; rf = hr(s, "R2", "100k", (ox, yf))
    da = s.part("Device:D", "D1", "1N5711", (ox, oy - 44.0), rot=180, ref_at=(ox, oy - 48.5), val_at=(ox, oy - 39.5))
    db = s.part("Device:D", "D2", "1N5711", (ox, oy - 54.0), rot=0, ref_at=(ox, oy - 58.5), val_at=(ox, oy - 49.5))
    for part in (rf, da, db):
        s.wire((xl, pm[1]), (xl, part.pin("1")[1]), part.pin("1")); s.wire(part.pin("2"), (xr, part.pin("2")[1]), (xr, po[1]))
    s.wire(po, (xr, po[1])); s.dot((xr, po[1])); s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("TO METER", (xr + 7.62, po[1]))
    note(s, "inverting gain 100 (R2/R1); the zero-centre meter (about ±0.4 V full scale) sits at the output; the Schottky pair limits the swing\n"
            "meter deflection (% of 0.4 V): 100 µV 2.5 %, 1 mV 25 %, 10 mV 62.5 %, 100 mV 63 %, 1 V 67 %; without the diodes 10 mV already pegs the meter at 250 %\n"
            "(simulated with ±1.4 V of output swing and diodes modelled as 0.25 V with 20 Ω)", (12.7, 130.0))
    return s


def q44():
    s = kisch.Schematic("q4_44", "Q4.44 integrating suntan monitor")
    ox, oy = 76.2, 58.42
    u = oa(s, "U1", "integrator", (ox, oy), rails=False); sup(s, u, "a", "+9V", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    s.wire(pp, (pp[0] - 7.62, pp[1])); s.gnd((pp[0] - 7.62, pp[1]))
    xl, xr = ox - 25.4, po[0] + 7.62
    s.wire(pm, (xl, pm[1])); s.dot((xl, pm[1]))
    i1 = idc(s, "I1", "photocurrent 1nA (0.1nA)", (xl - 14.0, pm[1] + 10.16)); s.wire((xl, pm[1]), (xl - 14.0, pm[1]), i1.pin("1")); s.gnd(i1.pin("2"))
    yc = oy - 28.0; c = hr(s, "C1", "2µF", (ox, yc), lib="Device:C")
    s.wire((xl, pm[1]), (xl, yc), c.pin("1")); s.wire(c.pin("2"), (xr, yc), (xr, po[1])); s.wire(po, (xr, po[1])); s.dot((xr, po[1]))
    ox2, oy2 = 176.0, 58.42
    u2 = oa(s, "U2", "Schmitt trigger", (ox2, oy2), rails=False); sup(s, u2, "b", "+9V", (ox2, oy2))
    pm2, pp2, po2 = u2.pin("-"), u2.pin("+"), u2.pin("5")
    ra = hr(s, "R1", "100k", (ox2 - 28.0, pp2[1])); s.wire((xr, po[1]), (xr + 4.0, po[1]), (xr + 4.0, pp2[1]), ra.pin("1"))
    xp = pp2[0] - 7.62; s.wire(ra.pin("2"), (xp, pp2[1]), pp2); s.dot((xp, pp2[1]))
    xr2 = po2[0] + 7.62; yf = oy2 - 28.0; rf = hr(s, "R2", "10M", (ox2, yf))
    s.wire(po2, (xr2, po2[1]), (xr2, yf), rf.pin("2")); s.dot((xr2, po2[1])); s.wire(rf.pin("1"), (xp, yf), (xp, pp2[1]))
    vr = s.part("Simulation_SPICE:VDC", "V2", "Vref 2.5V", (ox2 - 20.0, pm2[1] + 12.7), ref_at=(ox2 - 22.5, pm2[1] + 11.4), val_at=(ox2 - 22.5, pm2[1] + 13.9), justify="right")
    s.wire(vr.pin("1"), (ox2 - 20.0, pm2[1]), pm2); s.gnd(vr.pin("2"))
    s.wire((xr2, po2[1]), (xr2 + 7.62, po2[1])); s.label("ALARM", (xr2 + 7.62, po2[1]))
    note(s, "1 nA into 2 µF gives 0.5 mV/s (simulated 0.500 mV/s); in haze (0.1 nA) 0.05 mV/s; dose = integral, so the alarm moment depends on the history\n"
            "photocurrent profile: 1 nA for 2000 s, 0.1 nA for 2000 s, then 1 nA: the Schmitt trigger (rising threshold 2.525 V) fires at 6850 s\n"
            "the integrator is the sunlight dose meter: 5000 nA·s (2.5 V on 2 µF) = 5000 s of full sun", (12.7, 130.0))
    return s


def q45():
    s = kisch.Schematic("q4_45", "Q4.45 general-purpose lab amplifier")
    nonin(s, "1V sine", "(G-1)k", vtype="Simulation_SPICE:VSIN")
    note(s, "gain steps 1, 10, 100 (0, 20, 40 dB) with an op-amp of fT = 16 MHz and 55 V/µs slew rate\n"
            "gain at 100 kHz: 0.00, 19.98 and 38.57 dB: at 40 dB the loop gain at 100 kHz is only 1.6 (fT/(G·f)), so the response is 1.4 dB down\n"
            "slew-rate need for a ±15 V swing at 100 kHz: 2π·100 kHz·15 V = 9.4 V/µs, well below 55 V/µs", (12.7, 112.0))
    return s


BUILD.update({41: q41, 42: q42, 43: q43, 44: q44, 45: q45})


def amp(s, srcval, rf, optxt, ro, cl, cin=None, cfb=None, stype="Simulation_SPICE:VPULSE"):
    """Non-inverting amplifier with Ro and CL at the output; optional input capacitance and feedback capacitor."""
    ox, oy = 76.2, 58.42
    u = oa(s, "U1", optxt, (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    v1 = s.part(stype, "V1", srcval, (12.7, pp[1] + 12.7), ref_at=(10.16, pp[1] + 11.4), val_at=(10.16, pp[1] + 13.9), justify="right")
    s.wire(v1.pin("1"), (12.7, pp[1]), pp); s.gnd(v1.pin("2"))
    xl = ox - 25.4
    xn = po[0] + 16.0
    r3 = hr(s, "Ro", ro, (po[0] + 8.0, po[1])); s.wire(po, r3.pin("1")); s.wire(r3.pin("2"), (xn, po[1])); s.dot((xn, po[1]))
    xc = xn + 8.0
    s.wire((xn, po[1]), (xc + 8.0, po[1])); s.dot((xc, po[1]))
    c2 = vpart(s, "Device:C", "CL", cl, xc, po[1] + 8.0); s.wire((xc, po[1]), c2.pin("1")); s.gnd(c2.pin("2"))
    s.label("VOUT", (xc + 8.0, po[1]))
    yfb = oy + 30.48
    if rf is None:
        s.wire((xn, po[1]), (xn, yfb), (xl, yfb), (xl, pm[1]), pm); s.dot((xl, pm[1]))
    else:
        r1 = hr(s, "R1", "1k", (xl - 20.32, pm[1])); s.wire(r1.pin("1"), (r1.pin("1")[0] - 3.81, pm[1])); s.gnd((r1.pin("1")[0] - 3.81, pm[1]))
        s.wire(r1.pin("2"), (xl, pm[1]), pm); s.dot((xl, pm[1]))
        rr = hr(s, "R2", rf, (ox, yfb))
        s.wire((xl, pm[1]), (xl, yfb), rr.pin("1")); s.wire(rr.pin("2"), (xn, yfb), (xn, po[1]))
        if cfb:
            y2 = yfb + 10.16; cf = hr(s, "C1", cfb, (ox, y2), lib="Device:C")
            s.wire((xl, yfb), (xl, y2), cf.pin("1")); s.wire(cf.pin("2"), (xn, y2), (xn, yfb)); s.dot((xl, yfb)); s.dot((xn, yfb))
        if cin:
            xi = xl - 8.0; s.dot((xi, pm[1])); ci = vpart(s, "Device:C", "Cin", cin, xi, pm[1] + 8.0); s.wire((xi, pm[1]), ci.pin("1")); s.gnd(ci.pin("2"))
    return u


def q46():
    s = kisch.Schematic("q4_46", "Q4.46 stability criterion")
    amp(s, "step 0.1V", None, "op-amp fT 1MHz", "1k", "53/159/398pF")
    note(s, "follower of an op-amp with fT = 1 MHz (A = 10^5, dominant pole 10 Hz); Ro with CL forms the second pole f2 = 1/(2π Ro CL)\n"
            "CL = 53 pF (f2 = 3 MHz), 159 pF (1 MHz), 398 pF (400 kHz): phase margin 72°, 52°, 35°; simulated step overshoot 0.4 %, 16 %, 35 %\n"
            "closed-loop gain peaks +1.1 dB and +4.3 dB for the last two: loop gain reaches unity near the second pole", (12.7, 120.0))
    return s


def q47():
    s = kisch.Schematic("q4_47", "Q4.47 decompensated op-amp")
    amp(s, "step 0.1V", "9k (G=10)", "fT 1MHz / 5MHz", "1k", "53pF")
    note(s, "same second pole (3 MHz from Ro = 1 k and CL = 53 pF) with a compensated op-amp (fT = 1 MHz) and a decompensated one (fT = 5 MHz)\n"
            "follower (R2 removed, G = 1): phase margin 72° and 42°, step overshoot 0.4 % and 27 %\n"
            "gain of 10 (R2 = 9 k): phase margin 88° and 81°, -3 dB bandwidth 92 kHz and 516 kHz: five times more bandwidth at the same stability", (12.7, 120.0))
    return s


def q48():
    s = kisch.Schematic("q4_48", "Q4.48 gain and stability")
    amp(s, "step 0.5V/G", "(G-1)k", "op-amp fT 1MHz", "1k", "398pF")
    note(s, "one op-amp (fT = 1 MHz, second pole 400 kHz from Ro = 1 k and CL = 398 pF) used at G = 1 (no R2), 2, 5 and 10\n"
            "loop-gain crossover 573, 368, 182, 97 kHz: phase margin 35°, 47°, 66°, 76°; step overshoot 35 %, 5.8 %, 0.6 %, 0 %\n"
            "feedback divider 1/G lowers the loop gain, so the crossover moves down, away from the second pole", (12.7, 120.0))
    return s


def q49():
    s = kisch.Schematic("q4_49", "Q4.49 feedback capacitor")
    amp(s, "step 0.05V", "91k", "op-amp fT 10MHz", "10", "none", cin="20pF", cfb="0 / 1.5 / 3pF")
    note(s, "gain 10.1 (R2 = 91 k, R1 = 10 k); the 20 pF at the inverting input with R1||R2 = 9 k adds a pole at 883 kHz to the feedback path; op-amp fT = 10 MHz\n"
            "C1 = 0, 1.5, 3 pF: phase margin 50°, 80°, 97°; simulated step overshoot 35 %, 4.2 %, 0 %; final output 0.505 V in all cases\n"
            "C1 = Cin·R1/R2 = 2.2 pF makes the feedback ratio flat; 3 pF over-compensates a little and the response becomes slower", (12.7, 130.0))
    return s


def q50():
    s = kisch.Schematic("q4_50", "Q4.50 differentiator stabilising resistor")
    ox, oy = 110.0, 58.42
    u = oa(s, "U1", "op-amp fT 1MHz", (ox, oy))
    pm, pp, po = u.pin("-"), u.pin("+"), u.pin("5")
    s.wire(pp, (pp[0] - 7.62, pp[1])); s.gnd((pp[0] - 7.62, pp[1]))
    xl, xr = ox - 25.4, po[0] + 7.62
    v1 = s.part("Simulation_SPICE:VPULSE", "V1", "ramp 0.5V/1ms", (17.78, pm[1] + 12.7), ref_at=(15.24, pm[1] + 11.4), val_at=(15.24, pm[1] + 13.9), justify="right")
    c1 = hr(s, "C1", "10nF", (40.0, pm[1]), lib="Device:C"); s.wire(v1.pin("1"), (17.78, pm[1]), c1.pin("1")); s.gnd(v1.pin("2"))
    r1 = hr(s, "R1", "1R / 1k", (66.0, pm[1])); s.wire(c1.pin("2"), r1.pin("1")); s.wire(r1.pin("2"), (xl, pm[1]), pm); s.dot((xl, pm[1]))
    rf = hr(s, "R2", "10k", (ox, oy - 30.48))
    s.wire((xl, pm[1]), (xl, rf.pin("1")[1]), rf.pin("1")); s.wire(rf.pin("2"), (xr, rf.pin("2")[1]), (xr, po[1])); s.wire(po, (xr, po[1])); s.dot((xr, po[1]))
    s.wire((xr, po[1]), (xr + 7.62, po[1])); s.label("VOUT", (xr + 7.62, po[1]))
    note(s, "differentiator with R2·C1 = 100 µs on a 500 V/s ramp: plateau -R2·C1·slope = -50 mV (simulated -50.0 mV with R1 = 1 k); op-amp fT = 1 MHz\n"
            "R1 = 1 Ω (about 0): phase margin 2°, rings at 39.8 kHz, first extreme -96.8 mV and still 13 mV after 0.25 ms; R1 = 1 kΩ: phase margin 81°, deviation below 0.13 mV\n"
            "R1 flattens the closed-loop gain at R2/R1 = 10 above 1/(2π R1 C1) = 15.9 kHz, before it meets the open-loop gain", (12.7, 100.0))
    return s


BUILD.update({46: q46, 47: q47, 48: q48, 49: q49, 50: q50})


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
