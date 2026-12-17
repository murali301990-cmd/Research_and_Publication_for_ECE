"""Generate the KiCad schematics for part 5 ("Circuit Diagram") of the Chapter 16 questions
(Inverter and Motor-Control Hardware).

    python schematics/make_schematics_ch16.py          # all
    python schematics/make_schematics_ch16.py 2 4      # only Q16.2 and Q16.4

Writes schematics/kicad/q16_N.kicad_sch (open in KiCad 10) and the cropped
SVG render diagrams/schematics/q16_N.svg used by the book.  Each sheet is run
through KiCad ERC; unconnected pins are reported.
"""
import sys
from pathlib import Path

import kisch

HERE = Path(__file__).resolve().parent
KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)   # dark blue note colour (r, g, b)
CH = 16


def note(s, txt, at, **kw):
    s.text(txt, at, size=1.27, color=NOTE, italic=True, **kw)


# ---------------------------------------------------------------------------- placement helpers
def Rh(s, ref, val, x, y, lib="Device:R", **kw):
    return s.part(lib, ref, val, (x + 3.81, y), rot=90, **kw)


def Lh(s, ref, val, x, y, **kw):
    """Horizontal inductor, pin 1 at (x, y), pin 2 at (x + 7.62, y)."""
    kw.setdefault("ref_at", (x + 3.81, y - 3.81))
    kw.setdefault("val_at", (x + 3.81, y + 3.3))
    return s.part("Device:L", ref, val, (x + 3.81, y), rot=90, **kw)


def Cv(s, ref, val, x, y, **kw):
    return s.part("Device:C", ref, val, (x, y + 3.81), **kw)


def Vsrc(s, ref, val, x, y, lib="Simulation_SPICE:VDC", gnd=True, **kw):
    """Source with + pin at (x, y), - pin at (x, y + 10.16) (grounded unless gnd=False)."""
    kw.setdefault("ref_at", (x - 3.81, y + 3.81))
    kw.setdefault("val_at", (x - 3.81, y + 6.35))
    kw.setdefault("justify", "right")
    p = s.part(lib, ref, val, (x, y + 5.08), **kw)
    if gnd:
        s.gnd(p.pin("2"))
    return p


def fet(s, ref, val, x, y, gate_label=None, glen=7.62, **kw):
    """N-MOSFET with drain at (x, y), source at (x, y + 10.16), gate at (x - 7.62, y + 5.08).
    A gate label is placed at the end of a short wire to the left."""
    kw.setdefault("ref_at", (x + 2.54, y + 3.81))
    kw.setdefault("val_at", (x + 2.54, y + 6.35))
    q = s.part("Device:Q_NMOS", ref, val, (x - 2.54, y + 5.08), **kw)
    if gate_label:
        g = q.pin("G")
        s.wire(g, (g[0] - glen, g[1]))
        s.label(gate_label, (g[0] - glen, g[1]))
    return q


def diode_up(s, ref, val, x, y, **kw):
    """Diode with cathode wired to (x, y) and anode to (x, y + 10.16) (vertical, cathode on top)."""
    kw.setdefault("ref_at", (x + 2.54, y + 4.45))
    kw.setdefault("val_at", (x + 2.54, y + 6.99))
    kw.setdefault("justify", "left bottom")
    d = s.part("Device:D", ref, val, (x, y + 5.08), rot=270, **kw)
    s.wire((x, y), d.pin("K")); s.wire(d.pin("A"), (x, y + 10.16))
    return d


def leg(s, x, y0, hi="Q1", lo="Q2", val="SiC", glab=("HIN", "LIN")):
    """Half-bridge: P rail at (x, y0), switch node at (x, y0 + 10.16), N rail at (x, y0 + 20.32).
    Body/anti-parallel diodes in a column at x + 15.24.  Returns (P, SW, N, xd)."""
    fet(s, hi, val, x, y0, glab[0])
    fet(s, lo, val, x, y0 + 10.16, glab[1])
    xd = x + 15.24
    diode_up(s, "D" + hi[1:], "", xd, y0)
    diode_up(s, "D" + lo[1:], "", xd, y0 + 10.16)
    s.wire((x, y0), (xd, y0)); s.wire((x, y0 + 10.16), (xd, y0 + 10.16)); s.wire((x, y0 + 20.32), (xd, y0 + 20.32))
    s.dot((x, y0 + 10.16), (xd, y0 + 10.16))
    return (x, y0), (x, y0 + 10.16), (x, y0 + 20.32), xd


def split_bus(s, xs, P, N, val="200V"):
    """Two series sources (midpoint = GND) feeding the rails P (top) and N (bottom)."""
    v1 = Vsrc(s, "V1", val, xs, P[1] + 5.08, gnd=False)
    v2 = Vsrc(s, "V2", val, xs, P[1] + 15.24, gnd=False)
    s.wire(v1.pin("1"), (xs, P[1]), P)
    s.wire(v2.pin("2"), (xs, N[1]), N)
    s.wire((xs, P[1] + 15.24), (xs - 12.7, P[1] + 15.24)); s.gnd((xs - 12.7, P[1] + 15.24)); s.dot((xs, P[1] + 15.24))
    return v1, v2


def cell(s, name_vb="800V", lval="L_loop 20nH", i0="200A", probes=False):
    """Hard-switched commutation cell: bus source, loop inductance, freewheel diode, inductive load
    (current source), low-side switch with Coss.  Returns the switch-node point."""
    vb = Vsrc(s, "V1", name_vb, 25.4, 45.72)
    s.wire(vb.pin("1"), (25.4, 35.56), (31.75, 35.56))
    Lh(s, "L1", lval, 31.75, 35.56)
    s.wire((39.37, 35.56), (66.04, 35.56))
    diode_up(s, "D1", "SiC SBD", 50.8, 38.1)
    s.wire((50.8, 35.56), (50.8, 38.1))
    i = s.part("Simulation_SPICE:IDC", "I1", f"{i0} (motor L)", (66.04, 43.18), ref_at=(69.85, 41.91), val_at=(69.85, 44.45))
    s.wire((66.04, 35.56), i.pin("1"))
    s.wire(i.pin("2"), (66.04, 50.8))
    s.wire((50.8, 48.26), (50.8, 50.8))
    fet(s, "Q1", "SiC 1200V", 50.8, 50.8, "GATE", glen=5.08)
    s.wire((50.8, 50.8), (81.28, 50.8))
    c = Cv(s, "C1", "Coss 400pF", 81.28, 50.8, ref_at=(83.82, 53.34), val_at=(83.82, 55.88))
    s.gnd(c.pin("2"))
    s.dot((50.8, 35.56), (50.8, 50.8), (66.04, 50.8))
    s.label("P", (45.72, 35.56)); s.label("SW", (55.88, 50.8))
    if probes:
        m = s.part("Device:Ammeter_DC", "M1", "I_D probe", (50.8, 66.04), ref_at=(53.34, 69.85), val_at=(53.34, 67.31))
        s.gnd(m.pin("-"))
        vm = s.part("Device:Voltmeter_DC", "M2", "V_DS probe", (104.14, 55.88), ref_at=(106.68, 54.61), val_at=(106.68, 57.15))
        s.wire((81.28, 50.8), (104.14, 50.8)); s.dot((81.28, 50.8))
        s.gnd(vm.pin("-"))
    else:
        s.gnd((50.8, 60.96))
    return (50.8, 50.8)


# ---------------------------------------------------------------------------- Q16.1
def q1():
    s = kisch.Schematic("q16_1", "Q16.1 inverter leg with sine-triangle PWM")
    P, SW, N, xd = leg(s, 53.34, 40.64)
    split_bus(s, 25.4, P, N)
    s.wire((xd, SW[1]), (83.82, SW[1]))
    Rh(s, "R1", "2Ω", 83.82, SW[1])
    Lh(s, "L1", "5mH", 91.44, SW[1])
    s.wire((99.06, SW[1]), (106.68, SW[1]))
    s.gnd((106.68, SW[1]))
    s.label("PHASE_A", (70.6, SW[1]))
    note(s, "HIN = sine(m = 0.8, 50 Hz) > triangle(10 kHz);  LIN = NOT HIN\n"
            "load returns to the bus midpoint (GND); fundamental = m x VDC/2 = 160 V pk", (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q16.2
def q2():
    s = kisch.Schematic("q16_2", "Q16.2 dead time with a current-source load")
    P, SW, N, xd = leg(s, 53.34, 40.64)
    split_bus(s, 25.4, P, N)
    s.wire((xd, SW[1]), (96.52, SW[1]))
    i = s.part("Simulation_SPICE:IDC", "I1", "±20A", (81.28, SW[1] + 5.08), ref_at=(83.82, SW[1] + 3.81),
               val_at=(83.82, SW[1] + 6.35))
    s.gnd(i.pin("2"))
    c = Cv(s, "C1", "1nF", 96.52, SW[1], ref_at=(99.06, SW[1] + 2.54), val_at=(99.06, SW[1] + 5.08))
    s.gnd(c.pin("2"))
    s.dot((81.28, SW[1]))
    s.label("SW", (70.6, SW[1]))
    note(s, "20 kHz, D = 0.5: HIN on 1-25 µs, LIN on 26-50 µs (1 µs dead time at each edge)\n"
            "error = -sign(i) x td x fsw x VDC = 8 V;  current source = motor winding over one PWM period",
         (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q16.3
def q3():
    s = kisch.Schematic("q16_3", "Q16.3 commutation loop")
    cell(s, lval="L_loop 5/20/50nH")
    note(s, "L_loop = DC-link capacitor ESL + busbar + module leads (the loop D1 - Q1 - V1)\n"
            "turn-off overshoot ≈ L_loop x di/dt; it rings with Coss at 1/(2π√(L_loop Coss))", (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q16.4
def q4():
    s = kisch.Schematic("q16_4", "Q16.4 switching-loss measurement probes")
    cell(s, probes=True)
    note(s, "E = ∫ V_DS x I_D dt over the edge; deskew both probes on a fixture before measuring\n"
            "M1 = coaxial shunt or Rogowski in the source; M2 = HV differential/passive probe at the die", (17.78, 81.28))
    return s


# ---------------------------------------------------------------------------- Q16.5
def q5():
    s = kisch.Schematic("q16_5", "Q16.5 loss per switch")
    cell(s)
    note(s, "Eon + Eoff measured in this cell at 800 V / 200 A; conduction with RDS(on) = 6.5 mΩ at 150 °C\n"
            "P = Isw,rms² x RDS(on) + fsw x (Eon + Eoff) x Ipk / (π x 200 A)", (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- T16.2 helpers
def diode_r(s, ref, val, x, y, **kw):
    """Horizontal diode, anode at (x - 3.81, y), cathode at (x + 3.81, y) (conducts to the right)."""
    kw.setdefault("ref_at", (x, y - 3.81))
    kw.setdefault("val_at", (x, y + 3.81))
    return s.part("Device:D", ref, val, (x, y), rot=180, **kw)


# ---------------------------------------------------------------------------- Q16.6
def q6():
    s = kisch.Schematic("q16_6", "Q16.6 gate drive of a 1 µC SiC module")
    v = Vsrc(s, "V1", "-4/+18V", 25.4, 45.72, lib="Simulation_SPICE:VPULSE")
    s.wire(v.pin("1"), (25.4, 35.56), (33.02, 35.56))
    Rh(s, "R1", "Rg,ext 2.5/10Ω", 33.02, 35.56, ref_at=(36.83, 31.75), val_at=(36.83, 39.37))
    s.wire((40.64, 35.56), (48.26, 35.56))
    Rh(s, "R2", "Rg,int 2Ω", 48.26, 35.56, ref_at=(52.07, 31.75), val_at=(52.07, 39.37))
    s.wire((55.88, 35.56), (68.58, 35.56))
    c = Cv(s, "C1", "Ciss,eq 45nF", 68.58, 35.56, ref_at=(71.12, 38.1), val_at=(71.12, 40.64))
    s.gnd(c.pin("2"))
    s.label("GATE_DIE", (60.96, 35.56))
    note(s, "C1 = Q_G / ΔV_GS = 1 µC / 22 V: the die gate seen by the driver (Miller charge included)\n"
            "I_pk = 22 V / (R_ext + R_int);  P_gate = Q_G x ΔV x f_sw, shared by R_ext, R_int and the driver",
         (17.78, 68.58))
    return s


# ---------------------------------------------------------------------------- Q16.7
def q7():
    s = kisch.Schematic("q16_7", "Q16.7 bootstrap supply for the high-side driver")
    v = Vsrc(s, "V1", "15V", 25.4, 45.72)
    s.wire(v.pin("1"), (25.4, 35.56), (33.02, 35.56))
    Rh(s, "R1", "2Ω", 33.02, 35.56, ref_at=(36.83, 31.75), val_at=(36.83, 39.37))
    s.wire((40.64, 35.56), (46.99, 35.56))
    d = diode_r(s, "D1", "600V fast", 50.8, 35.56)
    s.wire(d.pin("K"), (63.5, 35.56))
    c = Cv(s, "C1", "Cboot 1/10µF", 63.5, 35.56, ref_at=(66.04, 38.1), val_at=(66.04, 40.64))
    s.wire(c.pin("2"), (63.5, 48.26))
    s.label("VB", (58.42, 35.56)); s.label("VS", (63.5, 48.26))
    P, SW, N, xd = leg(s, 96.52, 40.64, glab=("HO", "LO"))
    s.wire((xd, SW[1]), (119.38, SW[1])); s.label("VS", (119.38, SW[1]))
    s.wire((xd, P[1]), (132.08, P[1]))
    v2 = Vsrc(s, "V2", "400V", 132.08, P[1])
    s.gnd(N)
    note(s, "HO is driven between VB and VS (floating);  C1 recharges through D1 only while Q2 is ON\n"
            "each turn-on takes Q_G = 1 µC from C1;  the driver also draws 3 mA from it continuously",
         (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q16.8
def q8():
    s = kisch.Schematic("q16_8", "Q16.8 Miller turn-on of the OFF switch")
    v = Vsrc(s, "V1", "0V or -4V", 30.48, 45.72, ref_at=(27.94, 49.53), val_at=(27.94, 52.07))
    s.wire(v.pin("1"), (38.1, 45.72))
    Rh(s, "R1", "Rg,off 10Ω", 38.1, 45.72, ref_at=(41.91, 41.91), val_at=(41.91, 49.53))
    s.wire((45.72, 45.72), (76.2, 45.72))
    fet(s, "Q1", "SiC (OFF)", 83.82, 40.64)
    s.wire((83.82, 40.64), (83.82, 30.48), (101.6, 30.48))
    v2 = Vsrc(s, "V2", "0→800V 16ns", 101.6, 30.48, lib="Simulation_SPICE:VPULSE", justify="left",
              ref_at=(104.14, 34.29), val_at=(104.14, 36.83))
    s.gnd((83.82, 50.8))
    c = s.part("Device:C", "C1", "Cgd 60pF", (71.12, 36.83), ref_at=(66.04, 35.56), val_at=(66.04, 38.1),
               justify="right")
    s.wire(c.pin("1"), (71.12, 30.48), (83.82, 30.48))
    s.wire(c.pin("2"), (71.12, 45.72))
    fet(s, "Q2", "clamp", 60.96, 45.72, "CLAMP", glen=5.08, ref_at=(63.5, 52.07), val_at=(63.5, 54.61))
    s.gnd((60.96, 55.88))
    s.dot((60.96, 45.72), (71.12, 45.72), (83.82, 30.48))
    note(s, "the drain edge pushes Cgd x dv/dt = 60 pF x 50 V/ns = 3 A into the gate node\n"
            "Q2 (Miller clamp, inside the driver) shorts gate to source once V_GS < 2 V:  0.3 Ω instead of 10 Ω",
         (17.78, 68.58))
    return s


# ---------------------------------------------------------------------------- Q16.9
def q9():
    s = kisch.Schematic("q16_9", "Q16.9 desaturation detection")
    v = Vsrc(s, "V1", "15V", 25.4, 35.56)
    i = s.part("Simulation_SPICE:IDC", "I1", "500µA", (40.64, 43.18), ref_at=(43.18, 41.91), val_at=(43.18, 44.45))
    s.wire(v.pin("1"), (25.4, 35.56), (40.64, 35.56), i.pin("1"))
    s.wire(i.pin("2"), (40.64, 50.8))
    c = Cv(s, "C1", "Cblank 100pF", 40.64, 50.8, ref_at=(35.56, 53.34), val_at=(35.56, 55.88), justify="right")
    s.gnd(c.pin("2"))
    s.wire((40.64, 50.8), (50.8, 50.8))
    Rh(s, "R1", "1kΩ", 50.8, 50.8, ref_at=(54.61, 46.99), val_at=(54.61, 54.61))
    s.wire((58.42, 50.8), (66.04, 50.8))
    d = diode_r(s, "D1", "HV 1200V", 69.85, 50.8)
    s.wire(d.pin("K"), (88.9, 50.8))
    fet(s, "Q1", "SiC 1200V", 88.9, 50.8, "GATE", glen=5.08)
    s.wire((88.9, 50.8), (88.9, 40.64)); s.label("DRAIN", (88.9, 40.64))
    s.gnd((88.9, 60.96))
    s.dot((40.64, 50.8), (88.9, 50.8))
    s.label("DESAT", (45.72, 50.8))
    note(s, "Q1 ON: V_DESAT = V_DS + V_F + I x R1 (a few V).  Short circuit: V_DS stays high, D1 blocks,\n"
            "I1 charges C1 to the 9 V threshold in t = C1 x 9 V / 500 µA = 1.8 µs  -> soft turn-off",
         (17.78, 71.12))
    return s


# ---------------------------------------------------------------------------- Q16.10
def q10():
    s = kisch.Schematic("q16_10", "Q16.10 common-mode current through the isolation barrier")
    v = Vsrc(s, "V1", "0→800V edge", 25.4, 45.72, lib="Simulation_SPICE:VPULSE")
    s.wire(v.pin("1"), (25.4, 35.56), (50.8, 35.56))
    s.label("SW", (35.56, 35.56))
    c = Cv(s, "C1", "Cbarrier 2/12pF", 50.8, 35.56, ref_at=(48.26, 38.1), val_at=(48.26, 40.64), justify="right")
    s.wire(c.pin("2"), (50.8, 45.72), (63.5, 45.72))
    Lh(s, "L1", "10nH", 63.5, 45.72)
    s.wire((71.12, 45.72), (73.66, 45.72))
    Rh(s, "R1", "0.5Ω", 73.66, 45.72, ref_at=(77.47, 41.91), val_at=(77.47, 49.53))
    s.wire((81.28, 45.72), (86.36, 45.72), (86.36, 50.8))
    s.gnd((86.36, 50.8))
    s.label("GND_LV", (50.8, 45.72))
    note(s, "C1 = primary-to-secondary capacitance of the isolated driver or its DC-DC supply\n"
            "i = C x dv/dt returns through the logic ground (L1, R1) and the chassis: bounce = L di/dt + i R",
         (17.78, 68.58))
    return s


# ---------------------------------------------------------------------------- T16.3 helpers
def Rv(s, ref, val, x, y, **kw):
    """Vertical resistor, pin 1 at (x, y), pin 2 at (x, y + 7.62)."""
    kw.setdefault("ref_at", (x + 2.54, y + 2.54))
    kw.setdefault("val_at", (x + 2.54, y + 5.08))
    kw.setdefault("justify", "left")
    return s.part("Device:R", ref, val, (x, y + 3.81), **kw)


def inverter3(s, cval="500µF"):
    """Battery + cable -> DC link -> three legs; star R-L load drawn below with net labels."""
    v = Vsrc(s, "V1", "400V", 25.4, 45.72)
    s.wire(v.pin("1"), (25.4, 40.64), (30.48, 40.64))
    Rh(s, "R1", "10mΩ", 30.48, 40.64, ref_at=(34.29, 36.83), val_at=(34.29, 44.45))
    s.wire((38.1, 40.64), (40.64, 40.64))
    Lh(s, "L1", "5µH cable", 40.64, 40.64)
    xs = (76.2, 121.92, 167.64)
    s.wire((48.26, 40.64), (xs[0], 40.64))
    c = Cv(s, "C1", cval, 55.88, 40.64, ref_at=(53.34, 50.8), val_at=(53.34, 53.34), justify="right")
    s.wire(c.pin("2"), (55.88, 60.96), (xs[0], 60.96))
    s.gnd((55.88, 60.96)); s.dot((55.88, 40.64), (55.88, 60.96))
    for k, x in enumerate(xs):
        ph = "ABC"[k]
        P, SW, N, xd = leg(s, x, 40.64, hi=f"Q{2 * k + 1}", lo=f"Q{2 * k + 2}", glab=(f"H{ph}", f"L{ph}"))
        s.wire((xd, SW[1]), (xd + 7.62, SW[1])); s.label(f"PH_{ph}", (xd + 7.62, SW[1]))
        if k:
            s.wire((xs[k - 1] + 15.24, 40.64), (x, 40.64)); s.wire((xs[k - 1] + 15.24, 60.96), (x, 60.96))
    for k, y in enumerate((76.2, 83.82, 91.44)):
        ph = "ABC"[k]
        s.label(f"PH_{ph}", (60.96, y)); s.wire((60.96, y), (66.04, y))
        Rh(s, f"R{k + 2}", "0.57Ω", 66.04, y, ref_at=(69.85, y - 2.54), val_at=(69.85, y + 2.54))
        s.wire((73.66, y), (76.2, y))
        Lh(s, f"L{k + 2}", "0.88mH", 76.2, y, ref_at=(80.01, y - 2.54), val_at=(80.01, y + 2.54))
        s.wire((83.82, y), (91.44, y))
    s.wire((91.44, 76.2), (91.44, 91.44)); s.dot((91.44, 83.82))
    s.label("N (floating)", (91.44, 83.82))


# ---------------------------------------------------------------------------- Q16.11
def q11():
    s = kisch.Schematic("q16_11", "Q16.11 DC-link capacitor ripple current")
    inverter3(s, "500µF film")
    note(s, "each leg: sine (m = 0.45 / 0.9, 50 Hz, 120° apart) vs one 10 kHz triangle;  C1 ESR = 1 mΩ\n"
            "the battery and cable supply the DC current; C1 supplies the PWM-frequency part of the leg currents",
         (17.78, 101.6))
    return s


# ---------------------------------------------------------------------------- Q16.12
def q12():
    s = kisch.Schematic("q16_12", "Q16.12 DC-link voltage ripple vs capacitance")
    inverter3(s, "100/300/1000µF")
    note(s, "m = 0.9, 201 A rms per phase;  L1-C1 resonance 1/(2π√(L1 C1)) = 7.1 / 4.1 / 2.3 kHz\n"
            "ripple ΔV ≈ I_pk/(4 C f_sw) (upper bound) unless the cable resonance sits near f_sw",
         (17.78, 101.6))
    return s


# ---------------------------------------------------------------------------- Q16.13
def q13():
    s = kisch.Schematic("q16_13", "Q16.13 capacitor hot-spot thermal network")
    i = s.part("Simulation_SPICE:IDC", "I1", "P = I²·ESR", (33.02, 43.18), ref_at=(29.21, 41.91), val_at=(29.21, 44.45),
               justify="right")
    s.wire(i.pin("1"), (33.02, 35.56), (45.72, 35.56))
    s.gnd(i.pin("2"))
    c1 = Cv(s, "C1", "Cth 100J/K", 45.72, 35.56, ref_at=(48.26, 39.37), val_at=(48.26, 41.91))
    s.gnd(c1.pin("2"))
    s.wire((45.72, 35.56), (55.88, 35.56))
    Rh(s, "R1", "0.8K/W", 55.88, 35.56, ref_at=(59.69, 31.75), val_at=(59.69, 39.37))
    s.wire((63.5, 35.56), (73.66, 35.56))
    c2 = Cv(s, "C2", "Cth 800J/K", 73.66, 35.56, ref_at=(76.2, 39.37), val_at=(76.2, 41.91))
    s.gnd(c2.pin("2"))
    s.wire((73.66, 35.56), (83.82, 35.56))
    Rh(s, "R2", "1.2K/W", 83.82, 35.56, ref_at=(87.63, 31.75), val_at=(87.63, 39.37))
    s.wire((91.44, 35.56), (104.14, 35.56))
    Vsrc(s, "V1", "65°C coolant", 104.14, 35.56, justify="left", ref_at=(106.68, 39.37), val_at=(106.68, 41.91))
    s.label("T_HOTSPOT", (36.83, 35.56)); s.label("T_CASE", (66.04, 35.56))
    s.dot((45.72, 35.56), (73.66, 35.56))
    note(s, "thermal-electrical analogy: heat flow = current (W), temperature = voltage (°C),\n"
            "R = thermal resistance (K/W), C = heat capacity (J/K);  ESR 1 or 2 mΩ, I_C = 113 A rms, 250 A for 60 s",
         (17.78, 60.96))
    return s


# ---------------------------------------------------------------------------- Q16.14
def q14():
    s = kisch.Schematic("q16_14", "Q16.14 busbar inductance and snubber capacitor")
    vb = Vsrc(s, "V1", "800V", 25.4, 45.72)
    s.wire(vb.pin("1"), (25.4, 35.56), (31.75, 35.56))
    Lh(s, "L1", "L_bus 30nH", 31.75, 35.56, ref_at=(35.56, 29.21), val_at=(35.56, 31.75))
    s.wire((39.37, 35.56), (52.07, 35.56))
    c = Cv(s, "C2", "Csn 0.47µF", 46.99, 35.56, ref_at=(49.53, 38.1), val_at=(49.53, 40.64), justify="left")
    Rv(s, "R1", "0.25Ω", 46.99, 43.18)
    s.gnd((46.99, 50.8))
    Lh(s, "L2", "L_mod 5nH", 52.07, 35.56, ref_at=(55.88, 29.21), val_at=(55.88, 31.75))
    s.wire((59.69, 35.56), (86.36, 35.56))
    dx = 20.32
    diode_up(s, "D1", "SiC SBD", 50.8 + dx, 38.1)
    s.wire((50.8 + dx, 35.56), (50.8 + dx, 38.1))
    i = s.part("Simulation_SPICE:IDC", "I1", "200A (motor L)", (66.04 + dx, 43.18), ref_at=(69.85 + dx, 41.91), val_at=(69.85 + dx, 44.45))
    s.wire((66.04 + dx, 35.56), i.pin("1")); s.wire(i.pin("2"), (66.04 + dx, 50.8))
    s.wire((50.8 + dx, 48.26), (50.8 + dx, 50.8))
    fet(s, "Q1", "SiC 1200V", 50.8 + dx, 50.8, "GATE", glen=5.08)
    s.wire((50.8 + dx, 50.8), (81.28 + dx, 50.8))
    co = Cv(s, "C1", "Coss 400pF", 81.28 + dx, 50.8, ref_at=(83.82 + dx, 53.34), val_at=(83.82 + dx, 55.88))
    s.gnd(co.pin("2")); s.gnd((50.8 + dx, 60.96))
    s.dot((46.99, 35.56), (50.8 + dx, 35.56), (50.8 + dx, 50.8), (66.04 + dx, 50.8))
    note(s, "C2 + R1 sit on the module terminals: the turn-off loop shrinks to L_mod (5 nH) + C2's ESL;\n"
            "L_bus and C2 form a 1.34 MHz tank, damped when R1 ≈ √(L_bus/C2) = 0.25 Ω (cases: none / C2 / C2 + R1)",
         (17.78, 73.66))
    return s


# ---------------------------------------------------------------------------- Q16.15
def q15():
    s = kisch.Schematic("q16_15", "Q16.15 precharge and discharge of the DC link")
    v = Vsrc(s, "V1", "800V", 25.4, 45.72)
    s.wire(v.pin("1"), (25.4, 35.56), (30.48, 35.56))
    Rh(s, "R1", "20mΩ", 30.48, 35.56, ref_at=(34.29, 31.75), val_at=(34.29, 39.37))
    s.wire((38.1, 35.56), (40.64, 35.56))
    Lh(s, "L1", "1µH", 40.64, 35.56)
    s.wire((48.26, 35.56), (53.34, 35.56))
    s.part("Switch:SW_SPST", "K1", "main", (58.42, 35.56), ref_at=(58.42, 31.75), val_at=(58.42, 39.37), justify="")
    s.wire((53.34, 35.56), (53.34, 48.26))
    s.part("Switch:SW_SPST", "K2", "pre", (58.42, 48.26), ref_at=(58.42, 44.45), val_at=(58.42, 52.07), justify="")
    Rh(s, "R2", "50Ω", 63.5, 48.26, ref_at=(67.31, 44.45), val_at=(67.31, 52.07))
    s.wire((71.12, 48.26), (78.74, 48.26), (78.74, 35.56))
    s.wire((63.5, 35.56), (137.16, 35.56))
    c = Cv(s, "C1", "500µF", 86.36, 35.56, ref_at=(88.9, 39.37), val_at=(88.9, 41.91))
    s.gnd(c.pin("2"))
    Rv(s, "R3", "82kΩ", 99.06, 35.56)
    s.gnd((99.06, 43.18))
    s.part("Switch:SW_SPST", "K3", "discharge", (114.3, 40.64), rot=90, ref_at=(116.84, 39.37), val_at=(116.84, 41.91),
           justify="left")
    Rv(s, "R4", "30Ω", 114.3, 45.72)
    s.gnd((114.3, 53.34))
    i = s.part("Simulation_SPICE:IDC", "I1", "inverter 20A", (137.16, 40.64), ref_at=(139.7, 39.37), val_at=(139.7, 41.91))
    s.gnd(i.pin("2"))
    s.dot((53.34, 35.56), (78.74, 35.56), (86.36, 35.56), (99.06, 35.56), (114.3, 35.56))
    s.label("DC_LINK", (78.74, 35.56))
    note(s, "key-on: K2 closes, C1 charges with τ = R2 C1 = 25 ms;  K1 closes after ~5τ, then K2 opens\n"
            "key-off: K1 opens, K3 discharges C1 below 60 V;  R3 is the passive backup if K3 fails",
         (17.78, 68.58))
    return s


# ---------------------------------------------------------------------------- T16.4 helpers
def pwr(s, sym, at):
    """Power-flag symbol (power:+5V, power:GND, ...) at a pin or wire end."""
    n = s.nref.get("#PWR", 0) + 1
    s.nref["#PWR"] = n
    name = sym.split(":")[1]
    s.part(sym, f"#PWR0{n}", name, at, 0, ref_at=(at[0], at[1] + 5), val_at=(at[0], at[1] - 3.8), hide_ref=True, justify="")
    return at


def follower(s, ref, val, at):
    """Unity-gain op-amp buffer ('+' input top-left, output right).  Returns (plus_pin, out_pin)."""
    u = s.part("Simulation_SPICE:OPAMP", ref, val, at, ref_at=(at[0] + 2.54, at[1] - 6.35), val_at=(at[0] + 8.89, at[1] - 6.35))
    pwr(s, "power:+5V", u.pin("V+")); s.gnd(u.pin("V-"))
    o, n = u.pin("5"), u.pin("-")
    s.wire(n, (n[0] - 2.54, n[1]), (n[0] - 2.54, n[1] + 5.08), (o[0] + 2.54, n[1] + 5.08), (o[0] + 2.54, o[1]))
    s.dot((o[0] + 2.54, o[1]))
    return u.pin("+"), o


def Lv(s, ref, val, x, y, **kw):
    """Vertical inductor, pin 1 at (x, y), pin 2 at (x, y + 7.62)."""
    return s.part("Device:L", ref, val, (x, y + 3.81), **kw)


# ---------------------------------------------------------------------------- Q16.16
def q16():
    s = kisch.Schematic("q16_16", "Q16.16 Kelvin shunt and the matched RC filter")
    i = s.part("Simulation_SPICE:IDC", "I1", "150A, 2A/ns", (25.4, 50.8), ref_at=(21.59, 49.53), val_at=(21.59, 52.07), justify="right")
    s.wire(i.pin("1"), (25.4, 35.56), (30.48, 35.56)); s.gnd(i.pin("2"))
    Rh(s, "R1", "Cu 0.25mΩ", 30.48, 35.56, ref_at=(34.29, 31.75), val_at=(34.29, 39.37))
    s.wire((38.1, 35.56), (40.64, 35.56))
    Lh(s, "L1", "Cu 3nH", 40.64, 35.56)
    s.wire((48.26, 35.56), (55.88, 35.56))
    rs = s.part("Device:R_Shunt", "RS1", "0.5mΩ, ESL 0.5nH", (55.88, 45.72), ref_at=(53.34, 44.45), val_at=(53.34, 46.99), justify="right")
    s.wire((55.88, 35.56), rs.pin("1"))
    p4 = rs.pin("4"); s.wire(p4, (p4[0], p4[1] + 2.54)); s.gnd((p4[0], p4[1] + 2.54))
    p2, p3 = rs.pin("2"), rs.pin("3")
    yr = p2[1] + 7.62
    s.wire(p2, (68.58, p2[1])); Rh(s, "R2", "100Ω", 68.58, p2[1], ref_at=(72.39, p2[1] - 3.81), val_at=(72.39, p2[1] + 3.81))
    s.wire((76.2, p2[1]), (96.52, p2[1]))
    Cv(s, "C1", "10nF", 86.36, p2[1], ref_at=(88.9, p2[1] + 2.54), val_at=(88.9, p2[1] + 5.08))
    s.wire(p3, (63.5, p3[1]), (63.5, yr), (96.52, yr))
    s.dot((86.36, p2[1]), (86.36, yr))
    s.label("AMP_INP", (96.52, p2[1])); s.label("AMP_INN", (96.52, yr))
    s.wire((27.94, 35.56), (27.94, 26.67)); s.label("NON_KELVIN_TAP", (27.94, 26.67)); s.dot((27.94, 35.56))
    note(s, "R1, L1: copper between the current path and a non-Kelvin tap;  RS1 pins 2-3 are the Kelvin sense pads\n"
            "R2·C1 = 1 µs = ESL/R of the shunt: the L·di/dt step cancels;  route pins 2-3 as a tight pair to the amplifier",
         (17.78, 68.58))
    return s


# ---------------------------------------------------------------------------- Q16.17
def q17():
    s = kisch.Schematic("q16_17", "Q16.17 800 V bus-voltage divider")
    v = Vsrc(s, "V1", "bus 400→800V", 25.4, 45.72)
    s.wire(v.pin("1"), (25.4, 35.56), (55.88, 35.56))
    Rv(s, "R1", "4MΩ (4×1MΩ)", 45.72, 35.56, ref_at=(43.18, 38.1), val_at=(43.18, 40.64), justify="right")
    Cv(s, "C1", "Ct 0.25pF (2.5pF comp.)", 55.88, 35.56, ref_at=(58.42, 37.47), val_at=(58.42, 40.01), justify="left")
    s.wire((45.72, 43.18), (91.44, 43.18))
    Rv(s, "R2", "10kΩ", 45.72, 43.18, ref_at=(43.18, 45.72), val_at=(43.18, 48.26), justify="right")
    Cv(s, "C2", "Cb 10pF / 1nF", 55.88, 43.18, ref_at=(58.42, 46.36), val_at=(58.42, 48.9), justify="left")
    s.wire((45.72, 50.8), (55.88, 50.8)); s.gnd((45.72, 50.8))
    s.dot((45.72, 35.56), (45.72, 43.18), (55.88, 43.18), (45.72, 50.8))
    s.label("AMP_IN (0-2V)", (91.44, 43.18))
    note(s, "R1 sees 800 V: split it into ≥ 4 resistors for voltage rating, creepage and single-fault safety\n"
            "ratio 1/401 → 1.995 V at 800 V;  C2 sets the bandwidth (1 nF: τ = 10 µs);  R1·C1 = R2·C2 makes the divider flat",
         (17.78, 68.58))
    return s


# ---------------------------------------------------------------------------- Q16.18
def q18():
    s = kisch.Schematic("q16_18", "Q16.18 PWM-synchronous phase-current sampling")
    inverter3(s, "500µF")
    note(s, "one 10 kHz triangle for all legs (m = 0.9);  ADC trigger at every triangle peak and valley (20 kHz)\n"
            "= centre of each switching period, where the ripple current crosses its average", (17.78, 101.6))
    return s


# ---------------------------------------------------------------------------- Q16.19
def q19():
    s = kisch.Schematic("q16_19", "Q16.19 leg-shunt amplifier settling")
    v = Vsrc(s, "V1", "shunt 150mV, width W", 25.4, 40.64, lib="Simulation_SPICE:VPULSE")
    s.wire(v.pin("1"), (25.4, 35.56), (30.48, 35.56))
    Rh(s, "R1", "100Ω", 30.48, 35.56, ref_at=(34.29, 31.75), val_at=(34.29, 39.37))
    s.wire((38.1, 35.56), (48.26, 35.56))
    c = Cv(s, "C1", "330pF", 43.18, 35.56, ref_at=(45.72, 38.1), val_at=(45.72, 40.64), justify="left"); s.gnd(c.pin("2"))
    s.dot((43.18, 35.56))
    pin_p, o = follower(s, "U1", "buffer", (66.04, 38.1))
    if abs(pin_p[1] - 35.56) < 0.01:
        s.wire((48.26, 35.56), pin_p)
    else:
        s.wire((48.26, 35.56), (50.8, 35.56), (50.8, pin_p[1]), pin_p)
    x0, y0 = o[0] + 5.08, o[1]
    s.wire(o, (x0, y0))
    Lh(s, "L1", "253µH", x0, y0)
    s.wire((x0 + 7.62, y0), (x0 + 25.4, y0))
    c2 = Cv(s, "C2", "100pF", x0 + 12.7, y0, ref_at=(x0 + 15.24, y0 + 3.81), val_at=(x0 + 15.24, y0 + 6.35)); s.gnd(c2.pin("2"))
    Rv(s, "R2", "1.125kΩ", x0 + 22.86, y0); s.gnd((x0 + 22.86, y0 + 7.62))
    s.dot((x0 + 12.7, y0), (x0 + 22.86, y0))
    s.label("ADC", (x0 + 25.4, y0))
    note(s, "R1-C1: anti-alias filter (τ = 33 ns);  U1 + L1-C2-R2: amplifier modelled as a 1 MHz, Q = 0.707 low-pass\n"
            "the ADC samples at the centre of the low-side on-time W = T_sw·(1 − m)/2: settling needs W ≥ 2.2 µs for 1 %",
         (17.78, 66.04))
    return s


# ---------------------------------------------------------------------------- Q16.20
def q20():
    s = kisch.Schematic("q16_20", "Q16.20 overcurrent trip paths")
    v = Vsrc(s, "V1", "800V", 25.4, 45.72)
    s.wire(v.pin("1"), (25.4, 35.56), (35.56, 35.56))
    s.part("Switch:SW_SPST", "S1", "high-side switch", (40.64, 35.56), ref_at=(40.64, 31.75), val_at=(40.64, 39.37), justify="")
    s.wire((45.72, 35.56), (68.58, 35.56))
    diode_up(s, "D1", "freewheel", 53.34, 35.56)
    s.gnd((53.34, 45.72)); s.dot((53.34, 35.56))
    Lh(s, "L1", "fault 50µH", 68.58, 35.56)
    s.wire((76.2, 35.56), (78.74, 35.56))
    Rh(s, "R1", "50mΩ", 78.74, 35.56, ref_at=(82.55, 31.75), val_at=(82.55, 39.37))
    s.wire((86.36, 35.56), (91.44, 35.56), (91.44, 43.18)); s.gnd((91.44, 43.18))
    s.label("PHASE", (58.42, 35.56))
    note(s, "fault: phase to ground through 50 µH → di/dt = 800 V / 50 µH = 16 A/µs;  trip threshold 600 A\n"
            "S1 opens 1 µs after crossing (hardware comparator) or 7-57 µs later (isolated amp + 20 kHz ADC + software)",
         (17.78, 66.04))
    return s


# ---------------------------------------------------------------------------- Q16.21
def q21():
    s = kisch.Schematic("q16_21", "Q16.21 d-axis current loop plant")
    v = Vsrc(s, "V1", "v_d command", 25.4, 35.56)
    s.wire(v.pin("1"), (25.4, 35.56), (30.48, 35.56))
    Rh(s, "R1", "20mΩ", 30.48, 35.56, ref_at=(34.29, 31.75), val_at=(34.29, 39.37))
    s.wire((38.1, 35.56), (40.64, 35.56))
    Lh(s, "L1", "0.2mH", 40.64, 35.56)
    s.wire((48.26, 35.56), (60.96, 35.56), (60.96, 45.72)); s.gnd((60.96, 45.72))
    s.label("I_D_FEEDBACK", (55.88, 35.56))
    note(s, "V1 = inverter average voltage: v_d = Kp·(i_ref − i_d) + Ki·∫(i_ref − i_d), applied 1.5·T_s = 150 µs later (10 kHz PWM)\n"
            "pole-zero cancellation: Kp = ω_c·L_d, Ki = ω_c·R_s → open loop = (ω_c/s)·e^(−s·T_d);  phase margin = 90° − ω_c·T_d",
         (17.78, 58.42))
    return s


# ---------------------------------------------------------------------------- Q16.22
def q22():
    s = kisch.Schematic("q16_22", "Q16.22 resolver interface")
    rows = [(35.56, "V1", "excitation 10kHz 4Vpk", "R1", "rotor 50Ω", None, None, "EXC"),
            (60.96, "V2", "SIN = 0.5·V_exc·sin θ", "R2", "1kΩ", "C1", "10nF", "ADC_SIN"),
            (86.36, "V3", "COS = 0.5·V_exc·cos θ", "R3", "1kΩ", "C2", "10nF (11nF: mismatch)", "ADC_COS")]
    for y, vr, vv, rr, rv, cr, cv, lab in rows:
        v = Vsrc(s, vr, vv, 25.4, y, lib="Simulation_SPICE:VSIN")
        s.wire(v.pin("1"), (25.4, y), (30.48, y))
        Rh(s, rr, rv, 30.48, y, ref_at=(34.29, y - 3.81), val_at=(34.29, y + 3.81))
        if cr is None:
            s.wire((38.1, y), (48.26, y), (48.26, y + 7.62)); s.gnd((48.26, y + 7.62)); s.label(lab, (43.18, y))
        else:
            s.wire((38.1, y), (60.96, y))
            c = Cv(s, cr, cv, 48.26, y, ref_at=(50.8, y + 2.54), val_at=(50.8, y + 5.08)); s.gnd(c.pin("2"))
            s.dot((48.26, y)); s.label(lab, (60.96, y))
    note(s, "V2, V3 = resolver output windings (transformer ratio 0.5, amplitude-modulated by the rotor angle θ)\n"
            "ADC samples both channels at each excitation peak;  θ = atan2(SIN, COS);  R·C must match between channels",
         (17.78, 106.68))
    return s


# ---------------------------------------------------------------------------- Q16.23
def q23():
    s = kisch.Schematic("q16_23", "Q16.23 encoder line: single-ended vs RS-422")
    vs = Vsrc(s, "V1", "switch node 0→800V, 16ns", 25.4, 22.86, lib="Simulation_SPICE:VPULSE")
    s.wire(vs.pin("1"), (25.4, 22.86), (33.02, 22.86)); s.label("SW_NODE", (33.02, 22.86))
    rows = [(45.72, "V2", "encoder A 0/5V", "SE", 76.2, "2pF"), (66.04, "V3", "A+ 0/5V", "P", 91.44, "2pF"),
            (86.36, "V4", "A− 5/0V", "N", 96.52, "2.1pF")]
    k = 1
    for y, vr, vv, nm, xk, ck in rows:
        v = Vsrc(s, vr, vv, 40.64, y, lib="Simulation_SPICE:VPULSE")
        s.wire(v.pin("1"), (40.64, y), (45.72, y))
        Rh(s, f"R{k}", "50Ω", 45.72, y, ref_at=(49.53, y - 3.81), val_at=(49.53, y + 3.81))
        s.wire((53.34, y), (55.88, y))
        Lh(s, f"L{k}", "1µH", 55.88, y)
        xe = 86.36 if nm == "SE" else 111.76
        s.wire((63.5, y), (xe, y))
        c = Cv(s, f"C{k}", "500pF", 71.12, y, ref_at=(73.66, y + 2.54), val_at=(73.66, y + 5.08)); s.gnd(c.pin("2"))
        ckp = Cv(s, f"C{k + 3}", ck, xk, y - 7.62, ref_at=(xk - 2.54, y - 5.08), val_at=(xk - 2.54, y - 2.54), justify="right")
        s.label("SW_NODE", (xk, y - 7.62))
        s.dot((71.12, y), (xk, y))
        k += 1
    Rv(s, "R4", "10kΩ", 81.28, 45.72); s.gnd((81.28, 53.34)); s.dot((81.28, 45.72))
    s.label("RX_SE (MCU pin)", (86.36, 45.72))
    Rv(s, "R5", "120Ω term.", 104.14, 66.04); s.wire((104.14, 73.66), (104.14, 86.36)); s.dot((104.14, 66.04), (104.14, 86.36))
    s.label("RX_P", (111.76, 66.04)); s.label("RX_N", (111.76, 86.36))
    note(s, "C4-C6: stray capacitance from the motor cable / switch node to each encoder wire (2.1 pF = 5 % mismatch)\n"
            "single-ended: the full coupled charge lands on RX_SE;  RS-422: only the difference reaches RX_P − RX_N (±200 mV threshold)",
         (17.78, 106.68))
    return s


# ---------------------------------------------------------------------------- Q16.24
def q24():
    s = kisch.Schematic("q16_24", "Q16.24 Hall sensor input filter")
    v = Vsrc(s, "V1", "5V", 25.4, 30.48)
    s.wire(v.pin("1"), (25.4, 30.48), (50.8, 30.48))
    Rv(s, "R1", "10kΩ pull-up", 50.8, 30.48, ref_at=(48.26, 33.02), val_at=(48.26, 35.56), justify="right")
    fet(s, "Q1", "Hall open-drain", 50.8, 38.1, "MAGNET", glen=5.08)
    s.gnd((50.8, 48.26))
    s.wire((50.8, 38.1), (60.96, 38.1))
    Rh(s, "R2", "10kΩ", 60.96, 38.1, ref_at=(64.77, 34.29), val_at=(64.77, 41.91))
    s.wire((68.58, 38.1), (88.9, 38.1))
    c = Cv(s, "C1", "4.7nF (1nF)", 78.74, 38.1, ref_at=(81.28, 40.64), val_at=(81.28, 43.18)); s.gnd(c.pin("2"))
    s.dot((50.8, 38.1), (78.74, 38.1)); s.label("MCU_SCHMITT_IN", (88.9, 38.1))
    note(s, "rising edge: C1 charges through R1 + R2 (τ = 94 µs) to V_T+ = 3.0 V;  falling: discharges through R2 (τ = 47 µs) to V_T− = 2.0 V\n"
            "delay × electrical frequency × 360° = commutation angle error (400 Hz = 6000 rpm, 4 pole pairs)",
         (17.78, 63.5))
    return s


# ---------------------------------------------------------------------------- Q16.25
def q25():
    s = kisch.Schematic("q16_25", "Q16.25 back-EMF zero-crossing detector")
    v = Vsrc(s, "V1", "phase: 200V + back-EMF + PWM", 25.4, 35.56, lib="Simulation_SPICE:VSIN")
    s.wire(v.pin("1"), (25.4, 35.56), (30.48, 35.56))
    Rh(s, "R1", "390kΩ", 30.48, 35.56, ref_at=(34.29, 31.75), val_at=(34.29, 39.37))
    s.wire((38.1, 35.56), (66.04, 35.56))
    Rv(s, "R2", "10kΩ", 45.72, 35.56); s.gnd((45.72, 43.18))
    c = Cv(s, "C1", "10nF", 55.88, 35.56, ref_at=(58.42, 38.1), val_at=(58.42, 40.64)); s.gnd(c.pin("2"))
    s.dot((45.72, 35.56), (55.88, 35.56))
    u = s.part("Comparator:LMV331", "U1", "comparator", (81.28, 38.1), ref_at=(86.36, 30.48), val_at=(86.36, 45.72))
    pp, pm = u.pin("+"), u.pin("-")
    s.wire((66.04, 35.56), (pp[0], 35.56)) if abs(pp[1] - 35.56) < 0.01 else s.wire((66.04, 35.56), (66.04, pp[1]), pp)
    s.wire(pm, (68.58, pm[1]), (68.58, 53.34))
    r = Vsrc(s, "V2", "5V = V_DC/2 ÷ 40", 68.58, 53.34)
    pwr(s, "power:+5V", u.pin("V+")); s.gnd(u.pin("V-"))
    o = u.pin(""); s.wire(o, (o[0] + 10.16, o[1])); s.label("ZC_CAPTURE", (o[0] + 10.16, o[1]))
    note(s, "divider 1/40 with R1∥R2·C1 = 97.5 µs: removes the PWM ripple but delays the crossing by atan(ωτ)\n"
            "firmware adds the known lag (2.5° at 100 Hz, 27° at 800 Hz) before commutating;  ref = virtual neutral in a real drive",
         (17.78, 76.2))
    return s


# ---------------------------------------------------------------------------- Q16.26
def zener_up(s, ref, val, x, y, lib="Device:D_Zener", **kw):
    """Vertical Zener/TVS, cathode at (x, y), anode at (x, y + 7.62)."""
    # fields of a rotated part are centred on their anchor: shift by half the text width
    kw.setdefault("ref_at", (x + 2.54 + len(ref) * 0.51, y + 2.54))
    kw.setdefault("val_at", (x + 2.54 + len(val) * 0.51, y + 5.08))
    return s.part(lib, ref, val, (x, y + 3.81), rot=270, **kw)


def q26():
    s = kisch.Schematic("q16_26", "Q16.26 reverse-battery protection with a P-MOSFET")
    Vsrc(s, "V1", "12V battery", 25.4, 30.48)
    s.wire((25.4, 30.48), (45.72, 30.48))
    s.part("Device:Q_PMOS", "Q1", "P-MOSFET 8mΩ", (50.8, 33.02), rot=90, ref_at=(50.8, 24.13), val_at=(50.8, 26.67))
    Rv(s, "R1", "100kΩ", 50.8, 38.1, ref_at=(48.26, 40.64), val_at=(48.26, 43.18), justify="right"); s.gnd((50.8, 45.72))
    zener_up(s, "D1", "15V Zener", 60.96, 30.48)
    s.wire((60.96, 38.1), (50.8, 38.1)); s.dot((50.8, 38.1))
    s.wire((55.88, 30.48), (101.6, 30.48))
    c = Cv(s, "C1", "100µF", 78.74, 30.48, ref_at=(81.28, 33.02), val_at=(81.28, 35.56)); s.gnd(c.pin("2"))
    Rv(s, "R2", "ECU 2.7Ω (5A)", 91.44, 30.48); s.gnd((91.44, 38.1))
    s.dot((60.96, 30.48), (78.74, 30.48), (91.44, 30.48)); s.label("ECU_12V", (101.6, 30.48))
    note(s, "forward: R1 pulls the gate to 0 V, V_GS ≈ −12 V, Q1 is on: 13.46 V out, 0.20 W at 5 A (a series diode: 12.70 V, 3.75 W)\n"
            "reversed: V_GS = 0 V, Q1 off and its body diode is reverse-biased: 0 V at the ECU;  D1 limits V_GS during transients",
         (17.78, 58.42))
    return s


# ---------------------------------------------------------------------------- Q16.27
def q27():
    s = kisch.Schematic("q16_27", "Q16.27 load dump into a 12 V ECU")
    Vsrc(s, "V1", "load dump 14V + 87V", 25.4, 30.48, lib="Simulation_SPICE:VPWL")
    s.wire((25.4, 30.48), (30.48, 30.48))
    Rh(s, "R1", "R_i 1Ω", 30.48, 30.48, ref_at=(34.29, 26.67), val_at=(34.29, 34.29))
    s.wire((38.1, 30.48), (93.98, 30.48))
    zener_up(s, "D1", "TVS 33V", 50.8, 30.48); s.gnd((50.8, 38.1))
    c = Cv(s, "C1", "100µF", 68.58, 30.48, ref_at=(71.12, 33.02), val_at=(71.12, 35.56)); s.gnd(c.pin("2"))
    Rv(s, "R2", "ECU 14Ω", 81.28, 30.48); s.gnd((81.28, 38.1))
    s.dot((50.8, 30.48), (68.58, 30.48), (81.28, 30.48)); s.label("ECU_IN", (93.98, 30.48))
    note(s, "Test A (no central clamp, R_i 1 Ω): 94 V unclamped;  with D1, 64 A peak and 111 J into the local TVS (an SMC part handles a few J)\n"
            "Test B (alternator clamps at 35 V): the ECU sees ≤ 32.7 V and D1 stays off;  design the input for ≥ 40 V instead of absorbing the dump",
         (17.78, 55.88))
    return s


# ---------------------------------------------------------------------------- Q16.28
def q28():
    s = kisch.Schematic("q16_28", "Q16.28 cold crank and the converter input")
    Vsrc(s, "V1", "crank profile 12.5→3→5V", 25.4, 30.48, lib="Simulation_SPICE:VPWL")
    s.wire((25.4, 30.48), (30.48, 30.48))
    Rh(s, "R1", "R_i 20mΩ", 30.48, 30.48, ref_at=(34.29, 24.13), val_at=(34.29, 26.67))
    s.part("Device:D_Schottky", "D1", "Schottky 0.4V", (45.72, 30.48), rot=180, ref_at=(45.72, 26.67), val_at=(45.72, 34.93))
    s.wire((38.1, 30.48), (41.91, 30.48)); s.wire((49.53, 30.48), (106.68, 30.48))
    c = Cv(s, "C1", "100µF or 2.2mF", 58.42, 30.48, ref_at=(60.96, 33.02), val_at=(60.96, 35.56)); s.gnd(c.pin("2"))
    Rv(s, "R2", "10kΩ", 81.28, 30.48); s.gnd((81.28, 38.1))
    s.part("Simulation_SPICE:IDC", "I1", "5W converter", (93.98, 35.56), ref_at=(96.52, 34.29), val_at=(96.52, 36.83)); s.gnd((93.98, 40.64))
    s.dot((58.42, 30.48), (81.28, 30.48), (93.98, 30.48)); s.label("CONV_IN", (106.68, 30.48))
    note(s, "I1 is the converter as a constant-power load (I = 5 W / V_IN);  a buck stops below its 6 V UVLO, a buck-boost runs down to 2.2 V\n"
            "100 µF: reset 3.2 ms into the crank;  2.2 mF: rides through the 3 V dip, still resets on the 5 V plateau;  buck-boost: no reset",
         (17.78, 55.88))
    return s


# ---------------------------------------------------------------------------- Q16.29
def q29():
    s = kisch.Schematic("q16_29", "Q16.29 LDO from the battery")
    Vsrc(s, "V1", "battery 13.5–24V", 25.4, 30.48)
    s.wire((25.4, 30.48), (43.18, 30.48))
    c = Cv(s, "C1", "1µF", 35.56, 30.48, ref_at=(38.1, 33.02), val_at=(38.1, 35.56)); s.gnd(c.pin("2"))
    s.part("Regulator_Linear:AMS1117-3.3", "U1", "3.3V LDO, θJA 40K/W", (50.8, 30.48), ref_at=(50.8, 22.86), val_at=(50.8, 25.4))
    s.gnd((50.8, 38.1))
    s.wire((58.42, 30.48), (88.9, 30.48))
    c2 = Cv(s, "C2", "10µF", 66.04, 30.48, ref_at=(68.58, 33.02), val_at=(68.58, 35.56)); s.gnd(c2.pin("2"))
    Rv(s, "R1", "11Ω (300mA)", 76.2, 30.48); s.gnd((76.2, 38.1))
    s.dot((35.56, 30.48), (66.04, 30.48), (76.2, 30.48)); s.label("+3V3", (88.9, 30.48))
    note(s, "P_LDO = (V_IN − 3.3 V)·0.3 A:  3.1 W at 13.5 V → T_J ≈ 105 + 40·3.1 = 230 °C (far past the 150 °C limit)\n"
            "fix: buck to 5 V first, then the LDO: 0.51 W → 125 °C;  or a 3.3 V buck directly",
         (17.78, 53.34))
    return s


# ---------------------------------------------------------------------------- Q16.30
def q30():
    s = kisch.Schematic("q16_30", "Q16.30 input filter and constant-power load")
    Vsrc(s, "V1", "13.5V", 25.4, 30.48)
    s.wire((25.4, 30.48), (30.48, 30.48))
    Rh(s, "R1", "R_L 30mΩ", 30.48, 30.48, ref_at=(34.29, 24.13), val_at=(34.29, 26.67))
    Lh(s, "L1", "22µH", 38.1, 30.48)
    s.wire((45.72, 30.48), (106.68, 30.48))
    c = Cv(s, "C1", "22µF ceramic", 55.88, 30.48, ref_at=(58.42, 33.02), val_at=(58.42, 35.56)); s.gnd(c.pin("2"))
    Rv(s, "R2", "1Ω", 76.2, 30.48)
    c2 = Cv(s, "C2", "100µF", 76.2, 38.1, ref_at=(78.74, 40.64), val_at=(78.74, 43.18)); s.gnd(c2.pin("2"))
    s.part("Simulation_SPICE:IDC", "I1", "20W buck", (93.98, 35.56), ref_at=(96.52, 34.29), val_at=(96.52, 36.83)); s.gnd((93.98, 40.64))
    s.dot((55.88, 30.48), (76.2, 30.48), (93.98, 30.48)); s.label("BUCK_VIN", (106.68, 30.48))
    note(s, "a regulated converter draws constant power: dV/dI = −V²/P = −9.1 Ω at 20 W;  L1–C1 alone (Z0 = 1 Ω, R_L 30 mΩ) oscillates\n"
            "damper R2 ≈ Z0 with C2 ≈ 4·C1 (Middlebrook): a 0.68 V dip, settled in 0.17 ms;  check |Z_out filter| ≪ |V²/P| at all frequencies",
         (17.78, 58.42))
    return s



# ---------------------------------------------------------------------------- Q16.31
def Ch(s, ref, val, x, y, **kw):
    """Horizontal capacitor, pin 1 at (x, y), pin 2 at (x + 7.62, y)."""
    kw.setdefault("ref_at", (x + 3.81, y - 3.81))
    kw.setdefault("val_at", (x + 3.81, y + 3.81))
    return s.part("Device:C", ref, val, (x + 3.81, y), rot=90, **kw)


def earth(s, at):
    n = s.nref.get("#PWR", 0) + 1
    s.nref["#PWR"] = n
    s.part("power:Earth", f"#PWR0{n}", "Earth", at, 0, ref_at=(at[0], at[1] + 5), val_at=(at[0], at[1] + 5),
           hide_ref=True, hide_val=True, justify="")
    return at


def flyback_sch(s, vin, fet_val, out_val, note_txt):
    Vsrc(s, "V1", vin, 12.7, 30.48)
    s.wire((12.7, 30.48), (40.64, 30.48))
    Rv(s, "R1", "61kΩ", 22.86, 30.48, ref_at=(20.32, 33.02), val_at=(20.32, 35.56), justify="right")
    Cv(s, "C1", "10nF", 30.48, 30.48, ref_at=(31.75, 27.94), val_at=(31.75, 25.4))
    s.wire((22.86, 38.1), (35.56, 38.1))
    diode_up(s, "D1", "", 35.56, 38.1)
    s.dot((22.86, 30.48), (30.48, 30.48), (30.48, 38.1))
    s.part("Device:Transformer_1P_1S", "T1", "Lm 2mH, n 8:1, Llk 60µH", (50.8, 35.56), ref_at=(50.8, 26.67), val_at=(50.8, 46.99))
    s.wire((40.64, 40.64), (40.64, 48.26)); s.wire((35.56, 48.26), (40.64, 48.26)); s.dot((40.64, 48.26))
    fet(s, "Q1", fet_val, 40.64, 48.26, "PWM", glen=5.08); s.gnd((40.64, 58.42))
    s.part("Device:D", "D2", "", (66.04, 30.48), rot=180, ref_at=(66.04, 26.67), val_at=(66.04, 34.29))
    s.wire((60.96, 30.48), (62.23, 30.48)); s.wire((69.85, 30.48), (99.06, 30.48))
    Cv(s, "C2", "47µF", 78.74, 30.48, ref_at=(81.28, 33.02), val_at=(81.28, 35.56))
    Rv(s, "R2", out_val, 88.9, 30.48)
    s.wire((60.96, 40.64), (60.96, 45.72), (99.06, 45.72)); s.wire((78.74, 38.1), (78.74, 45.72)); s.wire((88.9, 38.1), (88.9, 45.72))
    s.dot((78.74, 30.48), (88.9, 30.48), (78.74, 45.72), (88.9, 45.72))
    s.label("+24V_ISO", (99.06, 30.48)); s.label("GND_ISO", (99.06, 45.72))
    note(s, note_txt, (12.7, 68.58))
    return s


def q31():
    s = kisch.Schematic("q16_31", "Q16.31 800 V auxiliary flyback with RCD clamp")
    return flyback_sch(s, "800V DC link", "SiC 1700V", "38.4Ω (24V 15W)",
                       "Q1 on: Lm stores ½·Lm·Ip² (D2 blocks);  Q1 off: V_DS = V_in + V_OR + leakage spike;  V_OR = n·(V_out + V_F) ≈ 210 V\n"
                       "D1–C1–R1 clamp the spike to ≈ 1100 V (1260 V unclamped) and dissipate ½·Llk·Ip²·f·V_C/(V_C − V_OR) ≈ 1.5 W;  winding dots: flyback (anti-phase)")


# ---------------------------------------------------------------------------- Q16.32
def q32():
    s = kisch.Schematic("q16_32", "Q16.32 wide-input aux flyback")
    return flyback_sch(s, "150–800V DC link", "SiC 1700V", "38.4Ω (24V 15W)",
                       "DCM: P = ½·Lm·Ip²·f is fixed by the load, so Ip stays ≈ 0.40–0.44 A at every input;  on-time = Lm·Ip / V_in grows as V_in falls\n"
                       "the cycle must fit in 10 µs: t_on + t_reset (= Lm·Ip / V_OR ≈ 4 µs) — at 150 V the converter is close to continuous mode")


# ---------------------------------------------------------------------------- Q16.33
def q33():
    s = kisch.Schematic("q16_33", "Q16.33 common-mode current through the barrier capacitance")
    Vsrc(s, "V1", "phase node 0↔800V, 50V/ns", 25.4, 30.48, lib="Simulation_SPICE:VPULSE")
    s.wire((25.4, 30.48), (30.48, 30.48))
    Rh(s, "R1", "10Ω HF loss", 30.48, 30.48, ref_at=(34.29, 24.13), val_at=(34.29, 26.67))
    Ch(s, "C1", "C_io 15pF", 38.1, 30.48, ref_at=(41.91, 34.29), val_at=(41.91, 36.83))
    s.wire((45.72, 30.48), (63.5, 30.48))
    c = Cv(s, "C2", "2.2nF local Y", 50.8, 30.48, ref_at=(53.34, 33.02), val_at=(53.34, 35.56)); s.gnd(c.pin("2"))
    Lh(s, "L1", "50nH LV GND", 63.5, 30.48, val_at=(67.31, 25.4), ref_at=(67.31, 22.86))
    s.wire((71.12, 30.48), (78.74, 30.48)); s.wire((74.93, 30.48), (74.93, 40.64)); s.label("MCU_GND", (74.93, 40.64))
    Lh(s, "L2", "100nH bond", 78.74, 30.48, val_at=(82.55, 25.4), ref_at=(82.55, 22.86))
    s.wire((86.36, 30.48), (99.06, 30.48))
    c2 = Cv(s, "C3", "4.7nF Y-cap", 99.06, 30.48, ref_at=(101.6, 33.02), val_at=(101.6, 35.56)); s.gnd(c2.pin("2"))
    s.wire((92.71, 30.48), (92.71, 25.4)); earth(s, (92.71, 25.4))
    s.dot((50.8, 30.48), (74.93, 30.48), (92.71, 30.48))
    note(s, "V1 is the phase node referred to DC− (GND here); C1 is the isolated supply's primary-to-secondary capacitance\n"
            "i = C_io·dv/dt = 15 pF × 50 V/ns = 0.75 A per edge;  C2 returns it to DC− locally instead of through L1 (the MCU ground) and the chassis",
         (17.78, 55.88))
    return s


# ---------------------------------------------------------------------------- Q16.34
def q34():
    s = kisch.Schematic("q16_34", "Q16.34 barrier voltage in an IT (floating) HV system")
    Vsrc(s, "V2", "400V", 25.4, 25.4, gnd=False)
    Vsrc(s, "V1", "400V", 25.4, 35.56, gnd=False)
    s.wire((25.4, 25.4), (50.8, 25.4)); s.wire((25.4, 45.72), (50.8, 45.72))
    P, SW, N, xd = leg(s, 50.8, 25.4)
    s.wire((xd, 25.4), (109.22, 25.4)); s.wire((xd, 45.72), (129.54, 45.72))
    s.wire((xd, 35.56), (78.74, 35.56)); s.label("PHASE", (78.74, 35.56))
    Cv(s, "C1", "Y 100nF", 91.44, 25.4, ref_at=(93.98, 27.94), val_at=(93.98, 30.48))
    Cv(s, "C2", "Y 100nF", 91.44, 38.1, ref_at=(93.98, 40.64), val_at=(93.98, 43.18))
    Rv(s, "R1", "R_iso 2MΩ", 109.22, 25.4)
    Rv(s, "R2", "R_iso 2MΩ", 109.22, 38.1)
    s.wire((91.44, 33.02), (91.44, 38.1)); s.wire((109.22, 33.02), (109.22, 38.1))
    s.wire((91.44, 35.56), (109.22, 35.56)); s.wire((100.33, 35.56), (100.33, 50.8)); earth(s, (100.33, 50.8))
    s.dot((91.44, 25.4), (109.22, 25.4), (91.44, 45.72), (109.22, 45.72), (91.44, 35.56), (109.22, 35.56), (100.33, 35.56))
    Rv(s, "R3", "fault 1kΩ", 129.54, 45.72); earth(s, (129.54, 53.34))
    s.dot((xd, 25.4), (xd, 45.72))
    note(s, "the 800 V link floats: Y-caps and R_iso hold HV+ at +400 V and HV− at −400 V against chassis, so PHASE swings ±400 V (≈ 400 V rms)\n"
            "after an insulation fault HV− → chassis, PHASE swings 0 … 800 V (≈ 565 V rms): size creepage/clearance of every barrier for this case",
         (17.78, 66.04))
    return s


# ---------------------------------------------------------------------------- Q16.35
def q35():
    s = kisch.Schematic("q16_35", "Q16.35 insulation monitoring")
    v = Vsrc(s, "V1", "IMD ±50V, 0.5Hz", 25.4, 30.48, lib="Simulation_SPICE:VPULSE", gnd=False)
    earth(s, (25.4, 40.64))
    s.wire((25.4, 30.48), (30.48, 30.48))
    Rh(s, "R1", "R_m 100kΩ", 30.48, 30.48, ref_at=(34.29, 24.13), val_at=(34.29, 26.67))
    s.wire((38.1, 30.48), (91.44, 30.48))
    Rv(s, "R2", "R_iso 1MΩ / 50kΩ", 50.8, 30.48); earth(s, (50.8, 38.1))
    c = Cv(s, "C1", "C_Y 1µF / 4µF", 76.2, 30.48, ref_at=(78.74, 33.02), val_at=(78.74, 35.56)); earth(s, c.pin("2"))
    s.dot((50.8, 30.48), (76.2, 30.48)); s.label("HV_SYSTEM", (91.44, 30.48))
    note(s, "the battery is an AC short, so both rails act as one node against chassis;  V_m = U·R_m / (R_m + R_iso) once C_Y has charged\n"
            "R_iso = R_m·(U / V_m − 1);  τ = (R_m ∥ R_iso)·C_Y must be ≪ the half period, or the reading is too low (false alarm)",
         (17.78, 53.34))
    return s



# ---------------------------------------------------------------------------- T16.8 helpers
def ac_bridge(s, vin="230V 50Hz", top=None):
    """VSIN V1 at x 20.32 feeding bridge D1 centred at (40.64, 35.56); returns the DC+ point (48.26, 35.56).
    DC- goes to a local GND symbol.  'top' optionally inserts parts in the upper AC wire (caller wires them)."""
    Vsrc(s, "V1", vin, 20.32, 30.48, lib="Simulation_SPICE:VSIN", gnd=False)
    s.part("Device:D_Bridge_+-AA", "D1", "bridge", (40.64, 35.56), ref_at=(46.99, 29.21), val_at=(27.94, 31.75) if top is None else (50.8, 45.72))
    if top is None:
        s.wire((20.32, 30.48), (20.32, 25.4), (40.64, 25.4), (40.64, 27.94))
    s.wire((20.32, 40.64), (20.32, 45.72), (40.64, 45.72), (40.64, 43.18))
    s.wire((33.02, 35.56), (33.02, 38.1)); s.gnd((33.02, 38.1))
    return (48.26, 35.56)


def shunt_to_gnd(s, kind, ref, val, x, y, **kw):
    p = (Cv if kind == "C" else Rv)(s, ref, val, x, y, **kw)
    s.gnd(p.pin("2"))
    return p


# ---------------------------------------------------------------------------- Q16.36
def q36():
    s = kisch.Schematic("q16_36", "Q16.36 capacitor-input rectifier")
    P = ac_bridge(s)
    s.wire(P, (76.2, 35.56))
    shunt_to_gnd(s, "C", "C1", "470µF", 58.42, 35.56)
    shunt_to_gnd(s, "R", "R1", "88Ω (1 kW)", 68.58, 35.56)
    s.dot((58.42, 35.56), (68.58, 35.56)); s.label("VDC", (76.2, 35.56))
    note(s, "C1 charges only near the voltage crest, so the line current is a narrow 31 A pulse: PF 0.51, THD 159 %\n"
            "an ideal PFC makes the whole charger look like a resistor R_e = V²/P (51 Ω at 1 kW): sinusoidal current, PF 1.00",
         (15.24, 58.42))
    return s


# ---------------------------------------------------------------------------- Q16.37
def q37():
    s = kisch.Schematic("q16_37", "Q16.37 CCM boost PFC")
    P = ac_bridge(s)
    s.wire(P, (55.88, 35.56))
    shunt_to_gnd(s, "C", "C1", "1µF", 50.8, 35.56, ref_at=(46.99, 45.72), val_at=(46.99, 48.26), justify="right")
    Lh(s, "L1", "500µH", 55.88, 35.56, ref_at=(59.69, 29.21), val_at=(59.69, 31.75))
    s.wire((63.5, 35.56), (80.01, 35.56))
    fet(s, "Q1", "650V SiC", 76.2, 35.56, "PWM", glen=5.08); s.gnd((76.2, 45.72))
    diode_r(s, "D2", "SiC SBD", 83.82, 35.56, ref_at=(83.82, 29.21), val_at=(83.82, 31.75))
    s.wire((87.63, 35.56), (109.22, 35.56))
    shunt_to_gnd(s, "C", "C2", "1mF", 93.98, 35.56)
    shunt_to_gnd(s, "R", "R1", "48Ω (3.3 kW)", 104.14, 35.56)
    s.dot((50.8, 35.56), (76.2, 35.56), (93.98, 35.56), (104.14, 35.56)); s.label("+400V", (109.22, 35.56))
    note(s, "current loop: Q1 on while i_L < i_ref − 1.5 A, off while i_L > i_ref + 1.5 A;  i_ref = k·|v_in| (the voltage loop sets k)\n"
            "ripple-free tracking gives PF 0.998, THD 1 %;  f_sw = |v_in|·(V_o − |v_in|)/(L·Δi·V_o), highest (66 kHz) where |v_in| = V_o/2",
         (15.24, 60.96))
    return s


# ---------------------------------------------------------------------------- Q16.38
def q38():
    s = kisch.Schematic("q16_38", "Q16.38 DC-link capacitor of a single-phase PFC")
    i1 = s.part("Simulation_SPICE:IDC", "I1", "PFC out 2P/V·sin²ωt", (25.4, 35.56), ref_at=(22.86, 33.02), val_at=(22.86, 36.83), justify="right")
    s.gnd(i1.pin("2"))
    s.wire(i1.pin("1"), (25.4, 30.48)); s.wire((25.4, 30.48), (66.04, 30.48))
    shunt_to_gnd(s, "C", "C1", "470µF / 1.5mF", 43.18, 30.48)
    i2 = s.part("Simulation_SPICE:IDC", "I2", "DC/DC 3.3kW (P/V)", (66.04, 35.56), ref_at=(68.58, 33.02), val_at=(68.58, 36.83))
    s.gnd(i2.pin("2"))
    s.dot((43.18, 30.48)); s.label("VDC", (55.88, 30.48))
    note(s, "the input power 2P·sin²ωt pulses at 2·f_line while the load takes constant P: C1 carries the difference\n"
            "ΔV_pp = P/(ω·C·V) = 56 V (470 µF) / 18 V (1.5 mF);  hold-up t = C·(V₁² − V₂²)/(2P) = 10.6 ms (1.5 mF, 400 → 300 V)",
         (15.24, 55.88))
    return s


# ---------------------------------------------------------------------------- Q16.39
def q39():
    s = kisch.Schematic("q16_39", "Q16.39 inrush limiting")
    P = ac_bridge(s, top=True)
    s.wire((20.32, 30.48), (20.32, 25.4), (25.4, 25.4))
    Rh(s, "R1", "10Ω precharge", 25.4, 25.4, ref_at=(29.21, 29.21), val_at=(29.21, 31.75))
    s.part("Switch:SW_SPST", "K1", "bypass relay", (30.48, 17.78), ref_at=(30.48, 13.97), val_at=(30.48, 21.59))
    s.wire((25.4, 17.78), (25.4, 25.4)); s.wire((35.56, 17.78), (35.56, 25.4))
    s.wire((33.02, 25.4), (35.56, 25.4), (40.64, 25.4), (40.64, 27.94))
    s.dot((25.4, 25.4), (35.56, 25.4))
    s.wire(P, (76.2, 35.56))
    shunt_to_gnd(s, "C", "C1", "1mF", 58.42, 35.56)
    shunt_to_gnd(s, "R", "R2", "100kΩ bleed", 68.58, 35.56)
    s.dot((58.42, 35.56), (68.58, 35.56)); s.label("VDC", (76.2, 35.56))
    note(s, "without R1: I_pk = V_pk/(R_line + R_ESR) ≈ 850 A at the crest;  with R1: V_pk/10 Ω ≈ 32 A, R1 absorbs ½·C·V² = 53 J per plug-in\n"
            "close K1 only when VDC ≥ 95 % of the line peak (≈ 130 ms here), otherwise the bypass itself causes the inrush (176 A at 40 ms)",
         (15.24, 58.42))
    return s


# ---------------------------------------------------------------------------- Q16.40
def q40():
    s = kisch.Schematic("q16_40", "Q16.40 X-capacitors and light-load power factor")
    Vsrc(s, "V1", "230V 50Hz", 20.32, 30.48, lib="Simulation_SPICE:VSIN")
    s.wire((20.32, 30.48), (60.96, 30.48))
    shunt_to_gnd(s, "C", "C1", "X-caps 2.2µF", 35.56, 30.48)
    shunt_to_gnd(s, "R", "R1", "PFC + DC/DC: R_e = V²/P", 60.96, 30.48)
    s.dot((35.56, 30.48))
    note(s, "I_X = V·ωC = 230 × 314 × 2.2 µF = 0.16 A, leading by 90° whatever the load;  PF = cos(atan(I_X/I_R))\n"
            "50 W: I_R = 0.22 A → PF 0.81;  400 W → 0.996;  fix: a PFC controller that phase-shifts its reference, or fewer X-caps / switched X-caps",
         (15.24, 53.34))
    return s


# ---------------------------------------------------------------------------- T16.9 helpers (thermal networks, electrical analogue)
def heat_src(s, val, x=25.4, y=40.64):
    """Loss as a current source I1 at x: top pin to the junction node (x, y-?); returns the junction point (x, 30.48)."""
    i1 = s.part("Simulation_SPICE:IDC", "I1", val, (x, y), ref_at=(x - 2.54, y - 1.27), val_at=(x - 2.54, y + 1.27), justify="right")
    s.gnd(i1.pin("2"))
    s.wire(i1.pin("1"), (x, 30.48))
    return (x, 30.48)


def foster(s, x, y, stages, n0=1):
    """Foster chain from (x, y) to the right: stage k = R (on the wire) || C (above).  Returns (end point, list of node points)."""
    nodes = [(x, y)]
    for k, (rv, cv) in enumerate(stages):
        Rh(s, f"R{n0 + k}", rv, x, y, ref_at=(x + 3.81, y + 2.54), val_at=(x + 3.81, y + 5.08))
        Ch(s, f"C{n0 + k}", cv, x, y - 7.62, ref_at=(x + 3.81, y - 15.24), val_at=(x + 3.81, y - 12.7))
        s.wire((x, y), (x, y - 7.62)); s.wire((x + 7.62, y), (x + 7.62, y - 7.62))
        s.dot((x, y), (x + 7.62, y))
        s.wire((x + 7.62, y), (x + 15.24, y))
        x += 15.24
        nodes.append((x, y))
    return (x, y), nodes


def coolant(s, at, val):
    x, y = at
    s.wire(at, (x + 5.08, y))
    Vsrc(s, "V1", val, x + 5.08, y, ref_at=(x + 8.89, y + 3.81), val_at=(x + 8.89, y + 6.35), justify="left")


# ---------------------------------------------------------------------------- Q16.41
def q41():
    s = kisch.Schematic("q16_41", "Q16.41 Rth chain junction to coolant")
    j = heat_src(s, "P = 150 W")
    s.wire(j, (33.02, 30.48))
    s.label("Tj", (27.94, 30.48))
    end, nd = foster(s, 33.02, 30.48, [("jc 0.15K/W", "0.67J/K"), ("TIM 0.10", "6J/K"), ("plate 0.12", "67J/K")])
    coolant(s, end, "coolant 65°C")
    for lab, p in zip(["Tcase", "Tplate"], nd[1:3]):
        s.label(lab, (p[0] - 3.81, p[1]))
    note(s, "electrical analogue: 1 W = 1 A, 1 K = 1 V, 1 K/W = 1 Ω, 1 J/K = 1 F;  each node voltage is a temperature\n"
            "steady: T_j = T_cool + P·ΣR_th = 65 + 150 × 0.37 = 120.5 °C;  dried-out TIM (0.20 K/W): 135.5 °C",
         (15.24, 55.88))
    return s


# ---------------------------------------------------------------------------- Q16.42
def q42():
    s = kisch.Schematic("q16_42", "Q16.42 Foster model of Zth,jc")
    j = heat_src(s, "P pulse")
    s.wire(j, (33.02, 30.48)); s.label("Tj", (27.94, 30.48))
    end, nd = foster(s, 33.02, 30.48, [("0.012K/W", "25mJ/K"), ("0.040", "75mJ/K"), ("0.058", "0.52J/K"), ("0.040", "3.75J/K")])
    coolant(s, end, "case 25°C")
    note(s, "datasheet Foster terms r_i, τ_i (C_i = τ_i / r_i):  Z_th(t) = Σ r_i·(1 − e^(−t/τ_i)),  R_th,jc = Σ r_i = 0.15 K/W\n"
            "single pulse: ΔT_j = P·Z_th(t_p) = 1500 W × 0.070 K/W = 104 K for 10 ms;  the Foster nodes are not physical layers",
         (15.24, 55.88))
    return s


def inv_net(s, val):
    j = heat_src(s, val)
    s.wire(j, (33.02, 30.48)); s.label("Tj", (27.94, 30.48))
    return foster(s, 33.02, 30.48, [("0.012", "25m"), ("0.040", "75m"), ("0.058", "0.52"), ("0.040", "3.75"), ("TIM 0.10", "5"), ("plate 0.12", "50")])


# ---------------------------------------------------------------------------- Q16.43
def q43():
    s = kisch.Schematic("q16_43", "Q16.43 junction ripple at low output frequency")
    end, nd = inv_net(s, "P(t)=600·sin²ωt")
    coolant(s, end, "65°C")
    note(s, "one switch conducts one half cycle: p(t) = P_pk·sin²(ωt) for sin > 0, mean P_pk/4 = 150 W;  R in K/W, C in J/K\n"
            "50 Hz: the 10 ms half cycle sees Z_th(10 ms) ≈ 0.07 K/W → ±13 K ripple;  1 Hz: the die follows each half cycle → 183 °C peak",
         (15.24, 55.88))
    return s


# ---------------------------------------------------------------------------- Q16.44
def q44():
    s = kisch.Schematic("q16_44", "Q16.44 power cycling")
    end, nd = inv_net(s, "drive cycle P(t)")
    coolant(s, end, "65°C")
    note(s, "60 s cycle: 10 s acceleration at 250 W (or 150 W), 50 s at 60 W → ΔT_j 66 K (31 K), T_m 120 °C (103 °C)\n"
            "LESIT: N_f = 640·ΔT_j^−5·exp(7.8e4/(8.314·T_m)) → 1.2e4 vs 1.5e6 cycles;  the bond wires and die solder fail first",
         (15.24, 55.88))
    return s


# ---------------------------------------------------------------------------- Q16.45
def q45():
    s = kisch.Schematic("q16_45", "Q16.45 NTC thermal path and Tj observer")
    end, nd = inv_net(s, "P(t)")
    coolant(s, end, "65→75°C")
    a, b = nd[4], nd[5]
    s.label("Tcase", (a[0] - 3.81, a[1]))
    s.wire(a, (a[0], 38.1)); s.wire(b, (b[0], 38.1))
    Rv(s, "R11", "1.5K/W", a[0], 38.1, ref_at=(a[0] - 2.54, 40.64), val_at=(a[0] - 2.54, 43.18), justify="right")
    Rv(s, "R12", "1.5K/W", b[0], 38.1)
    xm = a[0] + 7.62
    s.wire((a[0], 45.72), (a[0], 50.8), (b[0], 50.8), (b[0], 45.72))
    Cv(s, "C11", "NTC 2J/K", xm, 50.8, ref_at=(xm + 2.54, 53.34), val_at=(xm + 2.54, 55.88), justify="left")
    xr = end[0] + 22.86
    s.wire((xm, 58.42), (xm, 60.96), (xr, 60.96), (xr, 25.4), (end[0] + 5.08, 25.4), (end[0] + 5.08, 30.48))
    s.dot((xm, 50.8)); s.label("TNTC", (xm + 2.54, 50.8))
    note(s, "the NTC sits on the substrate: it sees a mix of case and heat-sink temperature through ~3 K/W and lags by τ ≈ 1.5 s\n"
            "observer: T_j,est = T_NTC + P ⊗ Z_th,j-NTC(t) (step response of this network);  T_NTC + P·R_th,j-NTC alone is wrong by up to 46 K",
         (15.24, 71.12))
    return s

# ---------------------------------------------------------------------------- T16.10 helpers
def hv_divider(s, top="1MΩ ±1%", bot="12kΩ ±1%", vin="800V", out="ADC", xo=66.04):
    """800 V source, four series top resistors and one bottom resistor; returns the tap point."""
    v = Vsrc(s, "V1", vin, 25.4, 45.72)
    s.wire(v.pin("1"), (25.4, 20.32), (45.72, 20.32))
    y = 20.32
    for k in range(4):
        Rv(s, f"R{k + 1}", top, 45.72, y)
        y += 7.62
    Rv(s, "R5", bot, 45.72, y)
    s.gnd((45.72, y + 7.62))
    s.wire((45.72, y), (xo, y)); s.dot((45.72, y)); s.label(out, (xo, y))
    return (45.72, y)


# ---------------------------------------------------------------------------- Q16.46
def q46():
    s = kisch.Schematic("q16_46", "Q16.46 DC-link divider tolerance stack-up")
    hv_divider(s)
    note(s, "G = R5/(R1+…+R5) = 1/334.3;  sensitivity of G: ≈ 1 to R5, ≈ 0.25 to each top resistor (they share the 4 MΩ)\n"
            "extreme value ±2.0 %,  RSS ±1.1 %,  Monte Carlo (1500 runs): σ = 0.64 % uniform parts, 0.37 % Gaussian parts",
         (15.24, 71.12))
    return s


# ---------------------------------------------------------------------------- Q16.47
def q47():
    s = kisch.Schematic("q16_47", "Q16.47 phase-current shunt amplifier error budget")
    i = s.part("Simulation_SPICE:IDC", "I1", "phase 0…600A", (25.4, 45.72), ref_at=(21.59, 44.45), val_at=(21.59, 46.99), justify="right")
    s.wire(i.pin("1"), (25.4, 35.56), (38.1, 35.56)); s.gnd(i.pin("2"))
    Rv(s, "R1", "100µΩ ±0.5%, 50ppm/K", 38.1, 35.56); s.gnd((38.1, 43.18))
    s.dot((38.1, 35.56))
    u = s.part("Simulation_SPICE:OPAMP", "U1", "Vos 150µV", (86.36, 38.1), ref_at=(88.9, 31.75), val_at=(95.25, 31.75))
    pwr(s, "power:+5V", u.pin("V+")); s.gnd(u.pin("V-"))
    pp, pm, o = u.pin("+"), u.pin("-"), u.pin("5")
    s.wire((38.1, 35.56), (pp[0], 35.56)) if abs(pp[1] - 35.56) < 0.01 else s.wire((38.1, 35.56), (73.66, 35.56), (73.66, pp[1]), pp)
    ax = pm[0] - 2.54; yb = pm[1] + 12.7
    s.wire(pm, (ax, pm[1]), (ax, yb))
    Rv(s, "R3", "1kΩ ±0.1%", ax, yb, ref_at=(ax - 2.54, yb + 2.54), val_at=(ax - 2.54, yb + 5.08), justify="right"); s.gnd((ax, yb + 7.62))
    Rh(s, "R2", "19kΩ ±0.1%", ax, yb, ref_at=(ax + 10.16, yb + 3.81), val_at=(ax + 10.16, yb + 6.35))
    xo = o[0] + 2.54
    s.wire((ax + 7.62, yb), (xo, yb), (xo, o[1])); s.wire(o, (xo + 7.62, o[1]))
    s.dot((ax, yb), (xo, o[1])); s.label("ADC (Vref 0.2%)", (xo + 7.62, o[1]))
    note(s, "gain errors (shunt 0.5 %, TCR 0.5 %, amplifier 0.3 %, ADC reference 0.2 %) are a constant percentage of reading\n"
            "the offset is a fixed current: 150 µV / 100 µΩ = 1.5 A, i.e. 3 % at 50 A but 0.3 % at 500 A;  budget per current point",
         (15.24, 71.12))
    return s


# ---------------------------------------------------------------------------- Q16.48
def q48():
    s = kisch.Schematic("q16_48", "Q16.48 over-current comparator trip level")
    v = Vsrc(s, "V1", "4mV/A × i, 40A/µs", 25.4, 40.64, lib="Simulation_SPICE:VPULSE")
    s.wire(v.pin("1"), (25.4, 35.56), (30.48, 35.56))
    Rh(s, "R1", "1kΩ ±1%", 30.48, 35.56, ref_at=(34.29, 29.21), val_at=(34.29, 31.75))
    s.wire((38.1, 35.56), (48.26, 35.56))
    c = Cv(s, "C1", "1nF ±10%", 43.18, 35.56, ref_at=(45.72, 38.1), val_at=(45.72, 40.64), justify="left"); s.gnd(c.pin("2"))
    s.dot((43.18, 35.56))
    u = s.part("Comparator:LMV331", "U1", "Vos 5mV, tpd 100-200ns", (93.98, 38.1), ref_at=(99.06, 30.48), val_at=(99.06, 45.72))
    pp, pm = u.pin("+"), u.pin("-")
    s.wire((48.26, 35.56), (pp[0], 35.56)) if abs(pp[1] - 35.56) < 0.01 else s.wire((48.26, 35.56), (78.74, 35.56), (78.74, pp[1]), pp)
    Vsrc(s, "V2", "3.3V ±1%", 55.88, 48.26)
    s.wire((55.88, 48.26), (71.12, 48.26))
    Rv(s, "R2", "1kΩ ±1%", 71.12, 48.26)
    Rv(s, "R3", "32kΩ ±1%", 71.12, 55.88); s.gnd((71.12, 63.5))
    s.wire((71.12, 55.88), (76.2, 55.88), (76.2, pm[1]), pm); s.dot((71.12, 55.88))
    pwr(s, "power:+5V", u.pin("V+")); s.gnd(u.pin("V-"))
    o = u.pin(""); s.wire(o, (o[0] + 10.16, o[1])); s.label("OC_FAULT", (o[0] + 10.16, o[1]))
    note(s, "threshold 3.3 V × 32/33 = 3.2 V → 800 A static;  the R1-C1 filter (1 µs) and comparator delay add di/dt × (τ·ln + t_pd)\n"
            "requirement: never trip below 700 A (normal peak), always stop before 950 A (short-circuit limit) — both ends in one budget",
         (15.24, 78.74))
    return s


# ---------------------------------------------------------------------------- Q16.49
def q49():
    s = kisch.Schematic("q16_49", "Q16.49 DC-link measurement drift budget")
    hv_divider(s, top="1MΩ thick film 100ppm/K", bot="12kΩ thin film 25ppm/K", out="ADC (Vref 2.5V, 20ppm/K)", xo=91.44)
    note(s, "end-of-line calibration at 25 °C removes the initial tolerance (±2.5 % extreme value);  it cannot remove temperature drift\n"
            "(−40…125 °C) or 15-year ageing of the HV resistors (+0.2…0.5 %): these two terms must fit the ±1 % budget",
         (15.24, 71.12))
    return s


# ---------------------------------------------------------------------------- Q16.50
def q50():
    s = kisch.Schematic("q16_50", "Q16.50 dead time and gate-drive delay spread")
    for k, (y, lab, tag, wave) in enumerate([(35.56, "HS_GATE", "HIN off at t = 0", "+18→-4V, tpd 60±20ns"),
                                              (66.04, "LS_GATE", "LIN on at t = 50ns", "-4→+18V, tpd 60±20ns")]):
        n = 2 * k
        v = Vsrc(s, f"V{k + 1}", wave, 25.4, y + 5.08, lib="Simulation_SPICE:VPULSE")
        s.wire(v.pin("1"), (25.4, y), (33.02, y))
        Rh(s, f"R{n + 1}", "Rdrv 1Ω ±30% + Rext 2Ω", 33.02, y, ref_at=(36.83, y - 3.81), val_at=(36.83, y - 6.35))
        s.wire((40.64, y), (48.26, y))
        Rh(s, f"R{n + 2}", "Rg,int 1.5Ω ±20%", 48.26, y, ref_at=(52.07, y + 3.81), val_at=(52.07, y + 6.35))
        s.wire((55.88, y), (68.58, y))
        c = Cv(s, f"C{k + 1}", "Ciss 4nF ±10%", 68.58, y, ref_at=(71.12, y + 2.54), val_at=(71.12, y + 5.08))
        s.gnd(c.pin("2"))
        s.label(lab, (60.96, y)); note(s, tag, (80.01, y + 1.27))
    note(s, "margin = dead time + t_pd,LS + t(v_GS,LS reaches V_th) − t_pd,HS − t(v_GS,HS falls to the plateau)\n"
            "every term has a spread; stacking all extremes gives a negative margin, Monte Carlo gives the real overlap rate (C_pk)",
         (15.24, 96.52))
    return s

# ---------------------------------------------------------------------------- T16.11 helpers
def inv_pmsm(s, emf="650V 800Hz"):
    """800 V battery behind an OPEN contactor K1 -> DC link -> three legs; PMSM phases (R, L, back-EMF) below."""
    v = Vsrc(s, "V1", "800V battery", 25.4, 45.72)
    s.wire(v.pin("1"), (25.4, 40.64), (30.48, 40.64))
    Rh(s, "R1", "10mΩ", 30.48, 40.64, ref_at=(34.29, 36.83), val_at=(34.29, 44.45))
    s.wire((38.1, 40.64), (40.64, 40.64))
    s.part("Switch:SW_SPST", "K1", "contactor (open)", (45.72, 40.64), ref_at=(45.72, 34.29), val_at=(45.72, 36.83), justify="")
    xs = (76.2, 121.92, 167.64)
    s.wire((50.8, 40.64), (xs[0], 40.64))
    c = Cv(s, "C1", "500µF (800V at t=0)", 58.42, 40.64, ref_at=(55.88, 50.8), val_at=(55.88, 53.34), justify="right")
    s.wire(c.pin("2"), (58.42, 60.96), (xs[0], 60.96))
    s.gnd((58.42, 60.96)); s.dot((58.42, 40.64), (58.42, 60.96))
    s.label("VDC", (66.04, 40.64))
    for k, x in enumerate(xs):
        ph = "ABC"[k]
        P, SW, N, xd = leg(s, x, 40.64, hi=f"Q{2 * k + 1}", lo=f"Q{2 * k + 2}", glab=(f"H{ph}", f"L{ph}"))
        s.wire((xd, SW[1]), (xd + 7.62, SW[1])); s.label(f"PH_{ph}", (xd + 7.62, SW[1]))
        if k:
            s.wire((xs[k - 1] + 15.24, 40.64), (x, 40.64)); s.wire((xs[k - 1] + 15.24, 60.96), (x, 60.96))
    for k, y in enumerate((78.74, 91.44, 104.14)):
        ph = "ABC"[k]
        s.label(f"PH_{ph}", (40.64, y)); s.wire((40.64, y), (45.72, y))
        Rh(s, f"R{k + 2}", "10mΩ", 45.72, y, ref_at=(49.53, y - 2.54), val_at=(49.53, y + 2.54))
        s.wire((53.34, y), (55.88, y))
        Lh(s, f"L{k + 1}", "300µH", 55.88, y, ref_at=(59.69, y - 2.54), val_at=(59.69, y + 2.54))
        s.wire((63.5, y), (68.58, y))
        s.part("Simulation_SPICE:VSIN", f"V{k + 2}", f"e_{ph.lower()} {emf}", (73.66, y), rot=90,
               ref_at=(73.66, y - 5.08), val_at=(73.66, y + 5.08), justify="")
        s.wire((78.74, y), (86.36, y))
    s.wire((86.36, 78.74), (86.36, 104.14)); s.dot((86.36, 91.44))
    s.label("N (motor star)", (86.36, 91.44))


# ---------------------------------------------------------------------------- Q16.51
def q51():
    s = kisch.Schematic("q16_51", "Q16.51 safe state at high speed: freewheel vs ASC")
    inv_pmsm(s)
    note(s, "freewheel = all six gates off: the body diodes rectify the back-EMF (1126 V line-to-line) into C1 → over-voltage\n"
            "active short circuit (ASC) = Q2, Q4, Q6 on: the motor drives its own short-circuit current I_sc = ψ/L, the link stays at 800 V",
         (17.78, 121.92))
    return s


# ---------------------------------------------------------------------------- Q16.52
def q52():
    s = kisch.Schematic("q16_52", "Q16.52 FTTI of the DC-link over-voltage path")
    inv_pmsm(s, "750V 800Hz")
    s.label("VDC_SENSE", (106.68, 81.28)); s.wire((106.68, 81.28), (116.84, 81.28))
    u = s.part("Comparator:LMV331", "U1", "OV comparator", (132.08, 83.82), ref_at=(137.16, 76.2), val_at=(137.16, 91.44))
    pp, pm = u.pin("+"), u.pin("-")
    s.wire((116.84, 81.28), (pp[0], 81.28)) if abs(pp[1] - 81.28) < 0.01 else s.wire((116.84, 81.28), (116.84, pp[1]), pp)
    s.wire(pm, (119.38, pm[1]), (119.38, 93.98))
    Vsrc(s, "V5", "ref = 950V × k", 119.38, 93.98)
    pwr(s, "power:+5V", u.pin("V+")); s.gnd(u.pin("V-"))
    o = u.pin(""); s.wire(o, (o[0] + 10.16, o[1])); s.label("ASC_REQ → LA, LB, LC", (o[0] + 10.16, o[1]))
    note(s, "fault: contactor opens at 13 000 rpm;  hazard: VDC > 1200 V;  FTTI = time from 950 V to 1200 V\n"
            "hardware path (divider → comparator → gate drivers force ASC) reacts in ≈ 5 µs; the software path (ADC task) in ≈ 1.5 ms",
         (17.78, 121.92))
    return s


# ---------------------------------------------------------------------------- Q16.53
def q53():
    s = kisch.Schematic("q16_53", "Q16.53 phase-current plausibility (Kirchhoff sum)")
    for k, y in enumerate((35.56, 50.8, 66.04)):
        ph = "ABC"[k]
        v = s.part("Simulation_SPICE:VSIN", f"V{k + 1}", f"100V 50Hz, {120 * k}°", (30.48, y), rot=270,
                   ref_at=(30.48, y - 5.08), val_at=(30.48, y + 5.08), justify="")
        g = v.pin("2"); s.wire(g, (g[0] - 7.62, g[1]), (g[0] - 7.62, g[1] + 2.54)); s.gnd((g[0] - 7.62, g[1] + 2.54))
        s.wire(v.pin("1"), (45.72, y))
        m = s.part("Device:Ammeter_DC", f"M{k + 1}", f"I{ph}_SENSE ±1%, ±1.5A", (50.8, y), rot=90,
                   ref_at=(50.8, y - 5.08), val_at=(50.8, y + 5.08), justify="")
        p1, p2 = m.pin("+"), m.pin("-")
        a, b = (p1, p2) if p1[0] < p2[0] else (p2, p1)
        s.wire((45.72, y), a); s.wire(b, (63.5, y))
        Rh(s, f"R{k + 1}", "0.1Ω", 63.5, y, ref_at=(67.31, y - 2.54), val_at=(67.31, y + 2.54))
        s.wire((71.12, y), (73.66, y))
        Lh(s, f"L{k + 1}", "1mH", 73.66, y, ref_at=(77.47, y - 2.54), val_at=(77.47, y + 2.54))
        s.wire((81.28, y), (88.9, y))
    s.wire((88.9, 35.56), (88.9, 66.04)); s.dot((88.9, 50.8)); s.label("N (floating)", (88.9, 50.8))
    note(s, "with a floating star point i_a + i_b + i_c = 0 exactly;  the measured sum is only sensor offsets, gain errors and noise\n"
            "diagnostic: |Σ i_meas| (rectified, 1 ms filter) > threshold from the tolerance budget → sensor fault → safe state",
         (17.78, 86.36))
    return s


# ---------------------------------------------------------------------------- Q16.54
def q54():
    s = kisch.Schematic("q16_54", "Q16.54 active and passive DC-link discharge")
    v = Vsrc(s, "V1", "800V battery", 25.4, 45.72)
    s.wire(v.pin("1"), (25.4, 35.56), (35.56, 35.56))
    s.part("Switch:SW_SPST", "K1", "contactor (opens at HV-off)", (40.64, 35.56), ref_at=(40.64, 29.21), val_at=(40.64, 31.75), justify="")
    s.wire((45.72, 35.56), (127.0, 35.56))
    shunt_to_gnd(s, "C", "C1", "500µF, 800V", 55.88, 35.56)
    shunt_to_gnd(s, "R", "R1", "bleeder 220k (82k)", 73.66, 35.56)
    Rv(s, "R2", "47Ω pulse-rated", 114.3, 35.56)
    fet(s, "Q1", "discharge switch", 114.3, 43.18, "DISCHARGE_EN", glen=15.24); s.gnd((114.3, 53.34))
    s.dot((55.88, 35.56), (73.66, 35.56), (114.3, 35.56)); s.label("VDC", (127.0, 35.56))
    note(s, "active path (R2, Q1): < 60 V within 5 s, but a single failure (Q1 open, driver dead, no 12 V) disables it\n"
            "passive bleeder R1 must reach 60 V within 120 s on its own: 220 kΩ needs 285 s → 82 kΩ (106 s, but 7.8 W while driving)",
         (17.78, 71.12))
    return s


# ---------------------------------------------------------------------------- Q16.55
def q55():
    s = kisch.Schematic("q16_55", "Q16.55 analog window watchdog")
    pwr(s, "power:+5V", (30.48, 25.4))
    i = s.part("Simulation_SPICE:IDC", "I1", "100µA", (30.48, 30.48), ref_at=(27.94, 29.21), val_at=(27.94, 31.75), justify="right")
    s.wire((30.48, 25.4), i.pin("1")) if abs(i.pin("1")[1] - 25.4) > 0.01 else None
    s.wire(i.pin("2"), (30.48, 40.64), (101.6, 40.64))
    shunt_to_gnd(s, "C", "C1", "1µF", 43.18, 40.64)
    fet(s, "Q1", "kick discharge", 76.2, 40.64, "KICK (MCU GPIO)", glen=15.24); s.gnd((76.2, 50.8))
    s.dot((43.18, 40.64), (76.2, 40.64)); s.label("VC", (88.9, 40.64))
    u1 = s.part("Comparator:LMV331", "U1", "too late", (116.84, 43.18), ref_at=(121.92, 35.56), val_at=(121.92, 50.8))
    pp, pm = u1.pin("+"), u1.pin("-")
    s.wire((101.6, 40.64), (pp[0], 40.64)) if abs(pp[1] - 40.64) < 0.01 else s.wire((101.6, 40.64), (101.6, pp[1]), pp)
    s.wire(pm, (104.14, pm[1]), (104.14, 53.34)); Vsrc(s, "V1", "2.0V", 104.14, 53.34)
    pwr(s, "power:+5V", u1.pin("V+")); s.gnd(u1.pin("V-"))
    o = u1.pin(""); s.wire(o, (o[0] + 10.16, o[1])); s.label("TOO_LATE", (o[0] + 10.16, o[1]))
    s.label("VC", (93.98, 81.28)); s.wire((93.98, 81.28), (99.06, 81.28))
    u2 = s.part("Comparator:LMV331", "U2", "too early", (116.84, 81.28), ref_at=(121.92, 73.66), val_at=(121.92, 88.9))
    pp2, pm2 = u2.pin("+"), u2.pin("-")
    s.wire(pm2, (99.06, pm2[1]), (99.06, 81.28)) if abs(pm2[1] - 81.28) > 0.01 else s.wire((99.06, 81.28), pm2)
    s.wire(pp2, (86.36, pp2[1]), (86.36, 91.44)); Vsrc(s, "V2", "0.5V", 86.36, 91.44)
    pwr(s, "power:+5V", u2.pin("V+")); s.gnd(u2.pin("V-"))
    o2 = u2.pin(""); s.wire(o2, (o2[0] + 10.16, o2[1])); s.label("TOO_EARLY (latched at KICK)", (o2[0] + 10.16, o2[1]))
    note(s, "C1 ramps at 0.1 V/ms and every kick resets it: kicks must arrive between 5 ms (0.5 V) and 20 ms (2.0 V)\n"
            "TOO_LATE (MCU stopped) or TOO_EARLY (runaway loop) → latch → gate-driver ENABLE low: safe state without the MCU",
         (17.78, 114.3))
    return s

# ---------------------------------------------------------------------------- T16.12 helpers
def emc_bench(s, choke=None, ycap=None, loop=None, snub=None, cable=None, tr="t_r 16ns", cpar="100pF"):
    """800 V battery -> two 5 µH / 0.1 µF / 50 Ω artificial networks -> [CM choke] -> DC link -> [Y caps to housing]
    -> switch node (trapezoid source from HV-) -> [loop L, C_oss, snubber] -> C_par to housing [or shielded cable].
    The housing is a net label, tied to chassis earth through a 100 nH strap."""
    yt, yb = 35.56, 60.96
    v = Vsrc(s, "V1", "800V battery", 17.78, 40.64, gnd=False)
    s.wire(v.pin("1"), (17.78, yt), (22.86, yt)); s.wire(v.pin("2"), (17.78, yb), (22.86, yb))
    Lh(s, "L1", "5µH", 22.86, yt); Lh(s, "L2", "5µH", 22.86, yb)
    # network ports: 0.1 µF + 50 Ω to chassis
    s.wire((30.48, yt), (38.1, yt)); Cv(s, "C1", "0.1µF", 38.1, yt, ref_at=(40.64, 38.1), val_at=(40.64, 40.64), justify="left")
    Rv(s, "R1", "50Ω (LISN+)", 38.1, 43.18); earth(s, (38.1, 50.8)); s.dot((38.1, yt))
    s.wire((30.48, yb), (38.1, yb)); Cv(s, "C2", "0.1µF", 38.1, yb, ref_at=(40.64, 63.5), val_at=(40.64, 66.04), justify="left")
    Rv(s, "R2", "50Ω (LISN−)", 38.1, 68.58); earth(s, (38.1, 76.2)); s.dot((38.1, yb))
    x = 55.88
    if choke:
        s.wire((38.1, yt), (x, yt)); s.wire((38.1, yb), (x, yb))
        Lh(s, "L3", choke, x, yt); Lh(s, "L4", choke, x, yb)
        x += 7.62
    s.wire((38.1 if not choke else x, yt), (86.36 if ycap else 73.66, yt)); s.wire((38.1 if not choke else x, yb), (116.84, yb))
    Cv(s, "C3", "500µF DC link", 73.66, yt, ref_at=(71.12, 38.1), val_at=(71.12, 40.64), justify="right")
    s.wire((73.66, 43.18), (73.66, yb)); s.dot((73.66, yb))
    if ycap: s.dot((73.66, yt))
    if ycap:
        Cv(s, "C4", ycap, 86.36, yt, ref_at=(88.9, 38.1), val_at=(88.9, 40.64), justify="left")
        Cv(s, "C5", ycap, 86.36, 53.34, ref_at=(88.9, 55.88), val_at=(88.9, 58.42), justify="left")
        s.wire((86.36, 43.18), (86.36, 53.34)); s.dot((86.36, yb), (86.36, 48.26))
        s.wire((86.36, 48.26), (81.28, 48.26)); s.label("HOUSING", (81.28, 48.26))
    # switch node source from HV-
    sw = Vsrc(s, "V2", f"trapezoid 800V {tr}", 116.84, 45.72, lib="Simulation_SPICE:VPULSE", gnd=False,
              ref_at=(114.3, 49.53), val_at=(114.3, 52.07))
    s.wire(sw.pin("2"), (116.84, yb))
    node = (116.84, 45.72)
    s.wire(node, (116.84, 43.18), (121.92, 43.18)); xs = 121.92
    if loop:
        Rh(s, "R3", "0.5Ω", xs, 43.18, ref_at=(xs + 3.81, 39.37), val_at=(xs + 3.81, 46.99)); s.wire((xs + 7.62, 43.18), (xs + 10.16, 43.18))
        Lh(s, "L5", loop, xs + 10.16, 43.18); xs += 17.78 + 2.54
        s.wire((xs - 2.54, 43.18), (xs, 43.18))
        Cv(s, "C6", "C_oss 400pF", xs, 43.18, ref_at=(xs + 2.54, 45.72), val_at=(xs + 2.54, 48.26), justify="left")
        s.wire((xs, 50.8), (xs, yb)); s.wire((116.84, yb), (xs, yb)); s.dot((xs, 43.18))
        if snub:
            s.wire((xs, 43.18), (xs + 17.78, 43.18))
            Rv(s, "R4", snub[0], xs + 17.78, 43.18); Cv(s, "C7", snub[1], xs + 17.78, 50.8, ref_at=(xs + 20.32, 53.34), val_at=(xs + 20.32, 55.88), justify="left")
            s.wire((xs + 17.78, 58.42), (xs + 17.78, yb), (xs, yb)); s.dot((xs, yb))
            s.wire((xs + 17.78, 43.18), (xs + 17.78, 33.02)); xs_c = xs + 17.78
        else:
            s.wire((xs, 43.18), (xs, 33.02)); xs_c = xs
        s.wire((xs_c, 33.02), (xs_c + 7.62, 33.02)); s.label("SW", (xs_c + 7.62, 33.02)); cx = xs_c + 7.62; cy0 = 33.02
    else:
        cx, cy0 = xs, 43.18
        s.label("SW", (cx, cy0))
    # C_par from the switch node to the housing
    Cv(s, "C8", f"C_par {cpar}", cx + 5.08, cy0 + 2.54, ref_at=(cx + 7.62, cy0 + 5.08), val_at=(cx + 7.62, cy0 + 7.62), justify="left")
    s.wire((cx, cy0), (cx + 5.08, cy0), (cx + 5.08, cy0 + 2.54))
    s.wire((cx + 5.08, cy0 + 10.16), (cx + 5.08, cy0 + 12.7)); s.label("HOUSING", (cx + 5.08, cy0 + 12.7))
    if cable:
        s.wire((cx + 5.08, cy0), (cx + 20.32, cy0)); s.dot((cx + 5.08, cy0))
        Rh(s, "R5", "2Ω", cx + 20.32, cy0, ref_at=(cx + 24.13, cy0 - 3.81), val_at=(cx + 24.13, cy0 + 3.81))
        Ch(s, "C9", "1nF cable", cx + 30.48, cy0, ref_at=(cx + 34.29, cy0 - 3.81), val_at=(cx + 34.29, cy0 + 3.81))
        s.wire((cx + 27.94, cy0), (cx + 30.48, cy0)); sh = (cx + 43.18, cy0)
        s.wire((cx + 38.1, cy0), sh); s.label("SHIELD", (cx + 40.64, cy0)); s.dot(sh)
        Lv(s, "L6", cable[0], sh[0], sh[1], ref_at=(sh[0] + 2.54, sh[1] + 2.54), val_at=(sh[0] + 2.54, sh[1] + 5.08), justify="left")
        s.wire((sh[0], sh[1] + 7.62), (sh[0], sh[1] + 10.16)); s.label("HOUSING", (sh[0], sh[1] + 10.16))
        s.wire(sh, (sh[0] + 33.02, sh[1]))
        Lv(s, "L7", cable[1], sh[0] + 33.02, sh[1], ref_at=(sh[0] + 35.56, sh[1] + 2.54), val_at=(sh[0] + 35.56, sh[1] + 5.08), justify="left")
        earth(s, (sh[0] + 33.02, sh[1] + 7.62))
    # housing strap to chassis
    s.label("HOUSING", (17.78, 86.36)); s.wire((17.78, 86.36), (22.86, 86.36))
    Lh(s, "L8", "100nH strap", 22.86, 86.36); s.wire((30.48, 86.36), (33.02, 86.36), (33.02, 88.9)); earth(s, (33.02, 88.9))


def emc_q(num, title, note_txt, **kw):
    s = kisch.Schematic(f"q16_{num}", title)
    emc_bench(s, **kw)
    note(s, note_txt, (45.72, 86.36))
    return s


def q56():
    return emc_q(56, "Q16.56 dv/dt common-mode current into the CISPR 25 networks",
                 "edge 16 ns (50 V/ns) or 160 ns (5 V/ns); no Y-capacitors\n"
                 "i_CM = C_par·dv/dt returns through the housing strap, chassis and the two 50 Ω network ports")


def q57():
    return emc_q(57, "Q16.57 Y-capacitors as a local CM return path",
                 "Y-capacitors C4, C5 from HV+ and HV− to the housing: 0, 2 × 4.7 nF, 2 × 47 nF (5 nH ESL each)\n"
                 "touch energy at 800 V: ½·(2·47 nF)·800² = 30 mJ, far below the 0.2 J limit", ycap="47nF Y")


def q58():
    return emc_q(58, "Q16.58 common-mode choke with Y-capacitors",
                 "L3/L4 = one 100 µH CM choke (one winding per line), 20 pF winding capacitance, core loss ≈ 2 kΩ\n"
                 "self-resonance 1/(2π√(100 µH·20 pF)) = 3.6 MHz: above it the choke is a capacitor",
                 ycap="47nF Y", choke="100µH CM")


def q59():
    return emc_q(59, "Q16.59 commutation-loop ringing and RC snubber",
                 "loop inductance L5 = 5 or 20 nH rings with C_oss: f = 1/(2π√(L·C_oss)) = 113 / 56 MHz\n"
                 "RC snubber R4/C7 (R ≈ √(L/C_oss), C ≈ 3·C_oss) damps the ring; Y-caps 2 × 47 nF",
                 ycap="47nF Y", loop="20nH loop", snub=("7Ω", "1.2nF"))


def q60():
    return emc_q(60, "Q16.60 shielded motor cable: 360° bond vs pigtail",
                 "C9 = phase-to-shield capacitance of 5 m shielded cable; L6 = shield bond to the housing:\n"
                 "1 nH (360° gland) or 60 nH (6 cm pigtail); L7 = motor frame to vehicle chassis 150 nH",
                 ycap="47nF Y", cable=("bond 1nH / 60nH", "motor strap 150nH"))

# ---------------------------------------------------------------------------- T16.13 helpers
def dpt_bench(s, lval="L_loop 20nH", probe="I_D probe"):
    """Double-pulse test: pre-charged bank, loop inductance, high-side switch held off (its body diode
    freewheels), load inductor across it, low-side DUT with current and voltage probes."""
    c = Cv(s, "C1", "500µF bank, 800V", 25.4, 35.56, ref_at=(22.86, 38.1), val_at=(22.86, 40.64), justify="right")
    s.gnd(c.pin("2"))
    s.wire((25.4, 35.56), (31.75, 35.56))
    Lh(s, "L1", lval, 31.75, 35.56, ref_at=(35.56, 29.21), val_at=(35.56, 31.75))
    s.wire((39.37, 35.56), (66.04, 35.56))
    fet(s, "Q1", "held OFF", 50.8, 35.56, "HS_OFF", glen=10.16)
    Lv(s, "L2", "50µH load", 66.04, 38.1, ref_at=(68.58, 40.64), val_at=(68.58, 43.18), justify="left")
    s.wire((66.04, 35.56), (66.04, 38.1))
    s.wire((66.04, 45.72), (66.04, 48.26), (50.8, 48.26))
    s.wire((50.8, 45.72), (50.8, 50.8))
    fet(s, "Q2", "DUT", 50.8, 50.8, "DPT_PULSES", glen=12.7)
    s.wire((50.8, 50.8), (81.28, 50.8))
    m = s.part("Device:Ammeter_DC", "M1", probe, (50.8, 66.04), ref_at=(53.34, 69.85), val_at=(53.34, 67.31))
    s.gnd(m.pin("-"))
    vm = s.part("Device:Voltmeter_DC", "M2", "V_DS probe", (81.28, 55.88), ref_at=(83.82, 54.61), val_at=(83.82, 57.15))
    s.gnd(vm.pin("-"))
    s.dot((50.8, 35.56), (50.8, 48.26), (50.8, 50.8))
    s.label("P", (45.72, 35.56)); s.label("SW", (58.42, 50.8))


def q61():
    s = kisch.Schematic("q16_61", "Q16.61 double-pulse test set-up")
    dpt_bench(s)
    note(s, "pulse 1 (t1 = L·I/V = 25 µs) ramps the load current to 400 A; turn-off is measured at its end;\n"
            "5 µs later pulse 2 turns on into the freewheeling current; the bank is disconnected from the supply", (17.78, 81.28))
    return s


def q62():
    s = kisch.Schematic("q16_62", "Q16.62 loop inductance and switching energy from the DPT edges")
    dpt_bench(s, lval="L_loop 10/30nH")
    note(s, "L_loop = ΔV_DS (sag during the turn-on current rise) ÷ di/dt;  overshoot at turn-off = L_loop·di/dt\n"
            "E_on, E_off = ∫ v_DS·i_D dt over each edge (probes deskewed, Q16.4)", (17.78, 81.28))
    return s


def q63():
    s = kisch.Schematic("q16_63", "Q16.63 HV probe ground lead on a fast switch node")
    v = Vsrc(s, "V1", "0→800V in 5ns", 25.4, 35.56, lib="Simulation_SPICE:VPULSE")
    s.wire((25.4, 35.56), (33.02, 35.56))
    Rh(s, "R1", "tip + cable 15Ω", 33.02, 35.56, ref_at=(36.83, 29.21), val_at=(36.83, 31.75))
    s.wire((40.64, 35.56), (63.5, 35.56))
    Cv(s, "C1", "C_in 8pF", 50.8, 35.56, ref_at=(48.26, 38.1), val_at=(48.26, 40.64), justify="right")
    Rv(s, "R2", "50MΩ", 63.5, 35.56)
    s.wire((50.8, 43.18), (71.12, 43.18))
    Lv(s, "L1", "ground lead 150/30/3nH", 50.8, 43.18, ref_at=(53.34, 45.72), val_at=(53.34, 48.26), justify="left")
    s.gnd((50.8, 50.8))
    s.wire((63.5, 35.56), (78.74, 35.56))
    vm = s.part("Device:Voltmeter_DC", "M1", "scope reading", (78.74, 40.64), ref_at=(81.28, 39.37), val_at=(81.28, 41.91))
    s.wire((71.12, 43.18), (71.12, 45.72), (78.74, 45.72))
    s.dot((50.8, 35.56), (63.5, 35.56), (50.8, 43.18), (63.5, 43.18))
    s.label("TIP", (45.72, 35.56)); s.label("PROBE_GND", (71.12, 45.72))
    note(s, "the probe sees V1 through the series resonance of L_ground and C_in:\n"
            "f = 1/(2π√(L·C)) = 145 MHz (150 nH), 325 MHz (30 nH), 1 GHz (3 nH spring)", (17.78, 63.5))
    return s


def q64():
    s = kisch.Schematic("q16_64", "Q16.64 high-side gate measurement with a differential probe")
    Vsrc(s, "V1", "v_S 0→800V 50V/ns", 25.4, 60.96, lib="Simulation_SPICE:VPULSE")
    Vsrc(s, "V2", "v_GS −4/+18V", 25.4, 40.64, lib="Simulation_SPICE:VPULSE", gnd=False)
    s.wire((25.4, 50.8), (25.4, 60.96))
    for y, ra, ca, rb, cb, cav, nm in ((40.64, "R1", "C1", "R2", "C2", "1pF", "A"), (60.96, "R3", "C3", "R4", "C4", "1.02pF", "B")):
        s.wire((25.4, y), (38.1, y))
        Rh(s, ra, "4.9MΩ", 38.1, y, ref_at=(41.91, y - 5.08), val_at=(41.91, y - 2.54))
        Ch(s, ca, cav, 38.1, y + 5.08, ref_at=(41.91, y + 2.54), val_at=(41.91, y + 8.89))
        s.wire((38.1, y), (38.1, y + 5.08)); s.wire((45.72, y), (45.72, y + 5.08))
        s.wire((45.72, y), (66.04, y))
        Rv(s, rb, "100kΩ", 58.42, y, ref_at=(55.88, y + 2.54), val_at=(55.88, y + 5.08), justify="right")
        Cv(s, cb, "49pF", 66.04, y, ref_at=(68.58, y + 2.54), val_at=(68.58, y + 5.08), justify="left")
        s.gnd((58.42, y + 7.62)); s.gnd((66.04, y + 7.62))
        s.dot((38.1, y), (45.72, y), (58.42, y))
        s.label(nm, (50.8, y))
    s.dot((66.04, 40.64), (66.04, 60.96))
    s.wire((66.04, 40.64), (81.28, 40.64), (81.28, 45.72))
    s.wire((66.04, 60.96), (81.28, 60.96), (81.28, 55.88))
    s.part("Device:Voltmeter_DC", "M1", "×50 = v_GS reading", (81.28, 50.8), ref_at=(83.82, 49.53), val_at=(83.82, 52.07))
    s.label("G", (30.48, 40.64)); s.label("S", (30.48, 60.96))
    note(s, "each arm divides by 50 and is compensated (4.9 MΩ·1 pF = 100 kΩ·49 pF);\n"
            "a 2 % mismatch of C3 turns 800 V of common-mode edge into a false v_GS step; an optically isolated probe avoids it", (17.78, 83.82))
    return s


def q65():
    s = kisch.Schematic("q16_65", "Q16.65 current probes on a double-pulse test")
    dpt_bench(s, probe="Rogowski / clamp probe")
    note(s, "Rogowski coil: v = M·di/dt, integrated with corner f_L -> no DC, droop 2π·f_L·t over a long pulse;\n"
            "20 MHz bandwidth -> slow edge and delay.  DC clamp-on probe (Hall + CT, 50 MHz) keeps the plateau", (17.78, 81.28))
    return s


BUILD = {1: q1, 2: q2, 3: q3, 4: q4, 5: q5, 6: q6, 7: q7, 8: q8, 9: q9, 10: q10, 11: q11, 12: q12, 13: q13, 14: q14, 15: q15, 16: q16, 17: q17, 18: q18, 19: q19, 20: q20, 21: q21, 22: q22, 23: q23, 24: q24, 25: q25, 26: q26, 27: q27, 28: q28, 29: q29, 30: q30, 31: q31, 32: q32, 33: q33, 34: q34, 35: q35, 36: q36, 37: q37, 38: q38, 39: q39, 40: q40, 41: q41, 42: q42, 43: q43, 44: q44, 45: q45, 46: q46, 47: q47, 48: q48, 49: q49, 50: q50, 51: q51, 52: q52, 53: q53, 54: q54, 55: q55, 56: q56, 57: q57, 58: q58, 59: q59, 60: q60, 61: q61, 62: q62, 63: q63, 64: q64, 65: q65}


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
