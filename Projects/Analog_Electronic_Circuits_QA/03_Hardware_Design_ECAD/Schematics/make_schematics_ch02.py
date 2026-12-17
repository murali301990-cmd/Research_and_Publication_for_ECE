"""Generate the KiCad schematics for part 5 ("Circuit Diagram") of each Chapter 2 question.

    python schematics/make_schematics_ch02.py          # all
    python schematics/make_schematics_ch02.py 2 9      # only Q2.2 and Q2.9

Writes schematics/kicad/q2_N.kicad_sch (open in KiCad 10) and the cropped
SVG render diagrams/schematics/q2_N.svg used by the book.  Each sheet is run
through KiCad ERC; unconnected pins are reported.

Symbol pin geometry used below (part placed at (x, y), rot 0):
  Device:Q_NPN / Q_PNP : B (x-5.08, y), C (x+2.54, y-5.08), E (x+2.54, y+5.08)
  Device:R, C, L       : 1 (x, y-3.81), 2 (x, y+3.81);  rot 90 -> 1 (x-3.81, y), 2 (x+3.81, y)
  VDC / VSIN / VPULSE  : 1 (x, y-5.08), 2 (x, y+5.08)
  D / LED (rot 90)     : A (x, y-3.81) on top, K (x, y+3.81) below
"""
import sys
from pathlib import Path

import kisch

HERE = Path(__file__).resolve().parent
KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)   # dark blue note colour (r, g, b)
G = 2.54


def note(s, txt, at, **kw):
    s.text(txt, at, size=1.27, color=NOTE, italic=True, **kw)


def g(n):
    """n grid units of 2.54 mm."""
    return round(n * G, 3)


def R(s, ref, val, x, y, rot=0, **kw):
    return s.part("Device:R", ref, val, (g(x), g(y)), rot, **kw)


def Rh(s, ref, val, x, y, **kw):
    """Horizontal resistor, value above/below centred."""
    kw.setdefault("ref_at", (g(x), g(y) - 2.6))
    kw.setdefault("val_at", (g(x), g(y) + 3.0))
    return s.part("Device:R", ref, val, (g(x), g(y)), 90, **kw)


def Q(s, ref, val, x, y, kind="NPN", rot=0, **kw):
    kw.setdefault("ref_at", (g(x) + 5.08, g(y) - 1.27) if rot == 0 else (g(x) - 12.7, g(y) - 1.27))
    kw.setdefault("val_at", (g(x) + 5.08, g(y) + 1.27) if rot == 0 else (g(x) - 12.7, g(y) + 1.27))
    return s.part(f"Device:Q_{kind}", ref, val, (g(x), g(y)), rot, **kw)


def V(s, ref, val, x, y, sym="VDC", **kw):
    return s.part(f"Simulation_SPICE:{sym}", ref, val, (g(x), g(y)), 0, **kw)


def D(s, ref, val, x, y, sym="D", **kw):
    kw.setdefault("ref_at", (g(x) + 3.0, g(y) - 1.27))
    kw.setdefault("val_at", (g(x) + 3.0, g(y) + 1.27))
    return s.part(f"Device:{sym}", ref, val, (g(x), g(y)), 90, **kw)


def nc(s, at):
    """KiCad no-connect flag on an intentionally open pin."""
    s.items.append(f'(no_connect (at {at[0]} {at[1]}) (uuid "{kisch.uid()}"))')


def P(x, y):
    return (g(x), g(y))


# ---------------------------------------------------------------------------- Q2.1
def q1():
    s = kisch.Schematic("q2_1", "Q2.1 NPN output characteristics")
    i1 = V(s, "I1", "IB 10-50µA", 12, 22, sym="IDC")
    q = Q(s, "Q1", "NPN β=100", 22, 20)
    v1 = V(s, "V1", "VCE 0-10V", 34, 22)
    s.wire(i1.pin("1"), P(12, 20), q.pin("B"))
    s.wire(q.pin("C"), P(23, 12), P(34, 12), v1.pin("1"))
    s.wire(q.pin("E"), P(23, 28)); s.gnd(P(23, 28))
    s.gnd(i1.pin("2")); s.gnd(v1.pin("2"))
    note(s, "IB forced by a current source, VCE swept:\nIC ≈ β·IB, almost flat with VCE (active region)\n"
            "VCE < 0.2 V: saturated, IC < β·IB", (8.89, 83.82))
    return s


# ---------------------------------------------------------------------------- Q2.2
def q2():
    s = kisch.Schematic("q2_2", "Q2.2 DMM diode test of an NPN")
    v = V(s, "V1", "DMM 3V open", 10, 22)
    r = Rh(s, "R1", "2.4k (≈1 mA)", 17, 16)
    q = Q(s, "Q1", "NPN under test", 28, 16)
    s.wire(v.pin("1"), P(10, 16), r.pin("1"))
    s.wire(r.pin("2"), q.pin("B"))
    s.wire(q.pin("E"), P(29, 26), P(10, 26), v.pin("2")); s.gnd(P(10, 26)); s.dot(P(10, 26))
    s.label("RED(+)", P(20, 16)); s.label("COM(-)", P(18, 26))
    nc(s, q.pin("C")); s.text("C (open)", (g(30), g(13.5)), size=1.27)
    note(s, "shown: red lead on B, black on E -> 0.686 V\nB->C 0.679 V; E->B, C->B, C->E, E->C: OL\n"
            "base = the pin that conducts to both others", (g(32), g(22)))
    return s


# ---------------------------------------------------------------------------- Q2.3
def q3():
    s = kisch.Schematic("q2_3", "Q2.3 power NPN beta vs IC")
    v1 = V(s, "V1", "VBE 0.45-1.35V", 12, 22)
    q = Q(s, "Q1", "power NPN (TIP31 class)", 22, 20)
    v2 = V(s, "V2", "VCE 4V", 40, 22)
    s.wire(v1.pin("1"), P(12, 20), q.pin("B"))
    s.wire(q.pin("C"), P(23, 12), P(40, 12), v2.pin("1"))
    s.wire(q.pin("E"), P(23, 28)); s.gnd(P(23, 28)); s.gnd(v1.pin("2")); s.gnd(v2.pin("2"))
    note(s, "measure IB and IC while VBE ramps:  β = IC/IB\nβ peaks near 0.15 A and falls to ≈33 at 3 A (high injection)",
         (g(8), g(33)))
    return s


# ---------------------------------------------------------------------------- Q2.4
def q4():
    s = kisch.Schematic("q2_4", "Q2.4 pinout swap: C and E exchanged")
    vin = V(s, "V1", "LOGIC 0-3.3V", 8, 24)
    vcc = V(s, "V2", "+5V", 52, 24)
    ra = Rh(s, "R1", "1.2k", 15, 22)
    qa = Q(s, "Q1", "normal", 22, 22)
    la = R(s, "R2", "220 load", 23, 12)
    s.wire(vin.pin("1"), P(8, 22), ra.pin("1")); s.wire(ra.pin("2"), qa.pin("B"))
    s.wire(qa.pin("C"), la.pin("2")); s.wire(la.pin("1"), P(23, 6))
    s.wire(qa.pin("E"), P(23, 30))
    rb = Rh(s, "R3", "1.2k", 45, 22)
    qb = Q(s, "Q2", "C/E swapped", 38, 22, rot=180, ref_at=(g(39), g(17)), val_at=(g(39), g(18.3)))          # base on the right, emitter on top
    lb = R(s, "R4", "220 load", 37, 12)
    s.wire(P(11, 22), P(11, 34), P(49, 34), P(49, 22), rb.pin("2")); s.wire(rb.pin("1"), qb.pin("B"))
    s.wire(qb.pin("E"), lb.pin("2")); s.wire(lb.pin("1"), P(37, 6))
    s.wire(P(23, 6), P(52, 6), vcc.pin("1"))
    s.wire(qb.pin("C"), P(37, 30), P(23, 30))
    s.gnd(P(23, 30)); s.gnd(vin.pin("2")); s.gnd(vcc.pin("2"))
    s.dot(P(11, 22), P(37, 6), P(23, 30))
    note(s, "same base drive (2.2 mA): normal mode saturates, 22.5 mA in the load;\n"
            "swapped pins = reverse mode (βR ≈ 2): only 4.3 mA and 4 V across the part", (g(6), g(41)))
    return s


# ---------------------------------------------------------------------------- Q2.5
def q5():
    s = kisch.Schematic("q2_5", "Q2.5 fixed-IB bias vs divider + RE bias")
    v = V(s, "V1", "+15V", 6, 22)
    rba = R(s, "R1", "1.43M", 14, 14)
    rca = R(s, "R2", "7.5k", 21, 12)
    qa = Q(s, "Q1", "A: fixed IB", 20, 20)
    s.wire(v.pin("1"), P(6, 6), P(43, 6))
    s.wire(P(14, 6), rba.pin("1")); s.wire(rba.pin("2"), P(14, 20), qa.pin("B"))
    s.wire(P(21, 6), rca.pin("1")); s.wire(rca.pin("2"), qa.pin("C"))
    s.wire(qa.pin("E"), P(21, 30)); s.gnd(P(21, 30)); s.gnd(v.pin("2"))
    r1 = R(s, "R3", "82k", 36, 14)
    r2 = R(s, "R4", "10k", 36, 26)
    rcb = R(s, "R5", "7.5k", 43, 12)
    qb = Q(s, "Q2", "B: VB + RE", 42, 20)
    re = R(s, "R6", "1k", 43, 28)
    s.wire(P(36, 6), r1.pin("1")); s.wire(r1.pin("2"), P(36, 20), qb.pin("B")); s.wire(P(36, 20), r2.pin("1"))
    s.wire(r2.pin("2"), P(36, 32)); s.gnd(P(36, 32))
    s.wire(P(43, 6), rcb.pin("1")); s.wire(rcb.pin("2"), qb.pin("C"))
    s.wire(qb.pin("E"), re.pin("1")); s.wire(re.pin("2"), P(43, 32)); s.gnd(P(43, 32))
    s.dot(P(14, 6), P(21, 6), P(36, 6), P(36, 20))
    note(s, "A: VC = 15 - 7.5k·β·10µA  -> 11.2 V (β 50) ... saturated (β ≥ 200)\n"
            "B: IC ≈ (VB - 0.6)/RE ≈ 1 mA for any β -> VC 7.9-8.8 V", (g(4), g(37)))
    return s


# ---------------------------------------------------------------------------- Q2.6
def q6():
    s = kisch.Schematic("q2_6", "Q2.6 LED switch from 3.3 V logic")
    vin = V(s, "V1", "LOGIC 0/3.3V", 8, 24)
    vcc = V(s, "V2", "+3.3V", 36, 18)
    rb = Rh(s, "R1", "10k", 15, 22)
    q = Q(s, "Q1", "2N3904", 22, 22)
    led = D(s, "D1", "LED", 23, 15, sym="LED")
    rc = R(s, "R2", "330", 23, 8)
    s.wire(vin.pin("1"), P(8, 22), rb.pin("1")); s.wire(rb.pin("2"), q.pin("B"))
    s.wire(q.pin("C"), led.pin("K")); s.wire(led.pin("A"), rc.pin("2"))
    s.wire(rc.pin("1"), P(23, 3), P(36, 3), vcc.pin("1"))
    s.wire(q.pin("E"), P(23, 30)); s.gnd(P(23, 30)); s.gnd(vin.pin("2")); s.gnd(vcc.pin("2"))
    note(s, "IB = (3.3 - 0.65)/10k = 0.26 mA;  ILED = (3.3 - Vf - VCE(sat))/330 ≈ 4 mA\n"
            "minimum β for saturation ≈ 16: design with β ≥ 25", (g(5), g(35)))
    return s


# ---------------------------------------------------------------------------- Q2.7
def q7():
    s = kisch.Schematic("q2_7", "Q2.7 lamp switch and cold-filament inrush")
    vin = V(s, "V1", "DRIVE 0/5V", 8, 24, sym="VPULSE")
    vcc = V(s, "V2", "+12V", 38, 18)
    rb = Rh(s, "R1", "86 (or 18)", 15, 22)
    q = Q(s, "Q1", "power NPN β≥40", 22, 22)
    lamp = s.part("Device:Lamp", "LA1", "12V 12W", (g(23), g(11)), 0, ref_at=(g(25), g(10)), val_at=(g(25), g(12)))
    s.wire(vin.pin("1"), P(8, 22), rb.pin("1")); s.wire(rb.pin("2"), q.pin("B"))
    s.wire(q.pin("C"), lamp.pin("1")); s.wire(lamp.pin("2"), P(23, 4), P(38, 4), vcc.pin("1"))
    s.wire(q.pin("E"), P(23, 30)); s.gnd(P(23, 30)); s.gnd(vin.pin("2")); s.gnd(vcc.pin("2"))
    note(s, "filament: 1.2 Ω cold, 12 Ω hot -> 10 A inrush;  with IB = 49 mA the transistor\n"
            "limits IC to β·IB ≈ 2 A and sits at VCE ≈ 9 V for 0.5 s (6.4 J)", (g(5), g(35)))
    return s


# ---------------------------------------------------------------------------- Q2.8
def q8():
    s = kisch.Schematic("q2_8", "Q2.8 storage time, speed-up cap, Baker clamp")
    vin = V(s, "V1", "0/5V 100kHz", 6, 24, sym="VPULSE")
    vcc = V(s, "V2", "+5V", 40, 18)
    rb = Rh(s, "R1", "4.7k", 16, 22)
    cb = s.part("Device:C", "C1", "100p speed-up", (g(16), g(17)), 90, ref_at=(g(16), g(17) - 3.3), val_at=(g(16), g(14.6)))
    q = Q(s, "Q1", "NPN, TR=250ns", 24, 22)
    rc = R(s, "R2", "1k", 25, 10)
    ds = s.part("Device:D_Schottky", "D1", "BAT54 clamp (option)", (g(22.5), g(16)), 180,
                ref_at=(g(22.5), g(14.4)), val_at=(g(26), g(15)), justify="right")
    s.wire(vin.pin("1"), P(6, 22), rb.pin("1")); s.wire(rb.pin("2"), P(20, 22), q.pin("B"))
    s.wire(P(12, 22), P(12, 17), cb.pin("1")); s.wire(cb.pin("2"), P(20, 17), P(20, 22))
    s.wire(ds.pin("A"), P(21, 22)); s.wire(ds.pin("K"), P(25, 16))
    s.wire(q.pin("C"), rc.pin("2")); s.wire(rc.pin("1"), P(25, 4), P(40, 4), vcc.pin("1"))
    s.wire(q.pin("E"), P(25, 30)); s.gnd(P(25, 30)); s.gnd(vin.pin("2")); s.gnd(vcc.pin("2"))
    s.dot(P(12, 22), P(20, 22), P(21, 22), P(25, 16))
    note(s, "turn-off delay after the input falls:  RB only 503 ns,  + 100 pF 20 ns,\n"
            "+ Schottky B-C clamp 58 ns (never saturates, VCE(on) 0.39 V)", (g(4), g(35)))
    return s


# ---------------------------------------------------------------------------- Q2.9
def q9():
    s = kisch.Schematic("q2_9", "Q2.9 PNP high-side load switch")
    vs = V(s, "V1", "5V", 4, 12)
    rs = Rh(s, "R5", "0.5 source", 9, 6)
    rm = R(s, "R6", "100 (MCU)", 15, 10)
    q3 = Q(s, "Q3", "PNP", 30, 12, kind="PNP", rot=180, ref_at=(g(24.5), g(11.5)), val_at=(g(24.5), g(13)))
    r3 = R(s, "R3", "10k", 34, 9)
    r2 = R(s, "R2", "220 / 3.3k", 34, 18)
    q2 = Q(s, "Q2", "NPN", 33, 26)
    r1 = Rh(s, "R1", "10k", 27, 26)
    ven = V(s, "V2", "EN 0/3.3V", 20, 30)
    cl = s.part("Device:C", "C1", "47µF", (g(25), g(20)), 0, ref_at=(g(26), g(19.5)), val_at=(g(26), g(21)))
    rl = R(s, "R4", "50 load", 20, 20, ref_at=(g(16), g(19.5)), val_at=(g(14.5), g(21)))
    s.wire(vs.pin("1"), P(4, 6), rs.pin("1"))
    s.wire(rs.pin("2"), P(29, 6), q3.pin("E"))
    s.wire(P(15, 6), rm.pin("1")); s.wire(rm.pin("2"), P(15, 14)); s.gnd(P(15, 14))
    s.wire(P(29, 6), P(34, 6), r3.pin("1"))
    s.wire(r3.pin("2"), P(34, 12)); s.wire(q3.pin("B"), P(34, 12)); s.wire(P(34, 12), r2.pin("1"))
    s.wire(r2.pin("2"), q2.pin("C"))
    s.wire(q3.pin("C"), P(29, 16), P(25, 16), cl.pin("1")); s.wire(P(25, 16), P(20, 16), rl.pin("1"))
    s.wire(cl.pin("2"), P(25, 23)); s.wire(rl.pin("2"), P(20, 23)); s.gnd(P(25, 23)); s.gnd(P(20, 23))
    s.wire(ven.pin("1"), P(20, 26), r1.pin("1")); s.wire(r1.pin("2"), q2.pin("B"))
    s.wire(q2.pin("E"), P(34, 31)); s.gnd(P(34, 31)); s.gnd(ven.pin("2")); s.gnd(vs.pin("2"))
    s.dot(P(15, 6), P(29, 6), P(34, 12), P(25, 16))
    s.label("RAIL_5V", P(17, 6))
    note(s, "turn-on inrush ≈ β·IB(Q3):  R2 = 220 Ω -> 1.77 A, rail dips to 4.09 V (MCU resets)\n"
            "R2 = 3.3 kΩ -> 0.15 A, rail 4.90 V, C1 charged in 2.15 ms", (g(2), g(38)))
    return s


# ---------------------------------------------------------------------------- Q2.10
def q10():
    s = kisch.Schematic("q2_10", "Q2.10 emitter-coupled Schmitt trigger")
    vin = V(s, "V1", "SLOW TRIANGLE", 6, 24, sym="VSIN")
    vcc = V(s, "V2", "+5V", 46, 16)
    rin = Rh(s, "R1", "100", 12, 22)
    q4 = Q(s, "Q4", "", 20, 22, hide_val=True)
    r7 = R(s, "R7", "1k", 21, 10)
    q5 = Q(s, "Q5", "", 32, 22, hide_val=True)
    r6 = R(s, "R6", "25k", 26, 26)
    r8 = R(s, "R8", "1k", 33, 10)
    r9 = R(s, "R9", "20", 27, 35)
    s.wire(vin.pin("1"), P(6, 22), rin.pin("1")); s.wire(rin.pin("2"), q4.pin("B"))
    s.wire(r7.pin("1"), P(21, 4)); s.wire(r8.pin("1"), P(33, 4)); s.wire(P(21, 4), P(46, 4), vcc.pin("1"))
    s.wire(r7.pin("2"), q4.pin("C")); s.wire(P(21, 16), P(26, 16), P(26, 22), q5.pin("B"))
    s.wire(P(26, 22), r6.pin("1")); s.gnd(r6.pin("2"))
    s.wire(r8.pin("2"), q5.pin("C")); s.wire(P(33, 16), P(38, 16)); s.label("OUT", P(38, 16))
    s.wire(q4.pin("E"), P(21, 31), P(33, 31), q5.pin("E")); s.wire(P(27, 31), r9.pin("1"))
    s.gnd(r9.pin("2")); s.gnd(vin.pin("2")); s.gnd(vcc.pin("2"))
    s.dot(P(21, 16), P(26, 22), P(27, 31), P(33, 4), P(33, 16))
    note(s, "the shared 20 Ω carries ≈5 mA (Q4 on) or ≈10 mA (Q5 on): the emitter\n"
            "voltage moves, so the input thresholds are 0.78 V falling and 0.87 V rising", (g(4), g(43)))
    return s


# ---------------------------------------------------------------------------- T2.3 helper
def follower(s, x, y, ref="Q1", val="NPN", vcc="+10V", vee="-10V", re_val="4.7k", re_ref="R2"):
    """NPN follower at (x, y): collector to a supply label, RE to a supply label (or GND if vee is None).
    Returns (q, emitter node point)."""
    q = Q(s, ref, val, x, y)
    s.wire(q.pin("C"), P(x + 1, y - 6)); s.label(vcc, P(x + 1, y - 6))
    re = R(s, re_ref, re_val, x + 1, y + 6)
    s.wire(q.pin("E"), re.pin("1"))
    if vee:
        s.wire(re.pin("2"), P(x + 1, y + 10)); s.label(vee, P(x + 1, y + 10))
    else:
        s.gnd(re.pin("2"))
    return q, P(x + 1, y + 3)


# ---------------------------------------------------------------------------- Q2.11
def q11():
    s = kisch.Schematic("q2_11", "Q2.11 emitter follower as a buffer")
    v = V(s, "V1", "1V 1kHz", 6, 24, sym="VSIN")
    rs = Rh(s, "R1", "10k (source)", 12, 22)
    q, en = follower(s, 20, 22)
    rl = R(s, "R3", "1k load", 25, 28)
    s.wire(v.pin("1"), P(6, 22), rs.pin("1")); s.wire(rs.pin("2"), q.pin("B"))
    s.wire(en, P(25, 25), rl.pin("1")); s.gnd(rl.pin("2")); s.gnd(v.pin("2")); s.dot(en)
    note(s, "direct: 1k/(10k + 1k) = 0.091 of the signal reaches the load\n"
            "follower: Zin = β(RE∥RL) ≈ 82 kΩ, Zout ≈ re + 10k/β ≈ 120 Ω -> gain 0.87", (g(4), g(38)))
    return s


# ---------------------------------------------------------------------------- Q2.12
def q12():
    s = kisch.Schematic("q2_12", "Q2.12 follower clipping on negative swings")
    v = V(s, "V1", "10V peak 1kHz", 6, 24, sym="VSIN")
    rs = Rh(s, "R1", "100", 12, 22)
    q, en = follower(s, 20, 22, re_val="1k")
    rl = R(s, "R3", "1k load", 25, 28)
    s.wire(v.pin("1"), P(6, 22), rs.pin("1")); s.wire(rs.pin("2"), q.pin("B"))
    s.wire(en, P(25, 25), rl.pin("1")); s.gnd(rl.pin("2")); s.gnd(v.pin("2")); s.dot(en)
    s.wire(P(25, 25), P(30, 25)); s.label("OUT", P(30, 25)); s.dot(P(25, 25))
    note(s, "transistor off on negative swings: OUT = -10 V × RL/(RE + RL) = -5 V at most\n"
            "positive swings: Q1 sources the load current, OUT follows to +9.23 V", (g(4), g(38)))
    return s


# ---------------------------------------------------------------------------- Q2.13
def q13():
    s = kisch.Schematic("q2_13", "Q2.13 zener + emitter follower regulator")
    vin = V(s, "V1", "20-25V", 6, 22)
    r = R(s, "R1", "1.3k", 16, 16)
    dz = s.part("Device:D_Zener", "D1", "10.6V", (g(16), g(26)), 270, ref_at=(g(17.3), g(25.5)), val_at=(g(17.3), g(27)))
    rc = R(s, "R2", "22 (limit)", 25, 12)
    q = Q(s, "Q1", "NPN β≥50", 24, 20)
    il = V(s, "I1", "LOAD 0-100mA", 34, 28, sym="IDC")
    s.wire(vin.pin("1"), P(6, 6), P(25, 6), rc.pin("1")); s.wire(P(16, 6), r.pin("1"))
    s.wire(r.pin("2"), P(16, 20), q.pin("B")); s.wire(P(16, 20), dz.pin("K"))
    s.gnd(dz.pin("A")); s.wire(rc.pin("2"), q.pin("C"))
    s.wire(q.pin("E"), P(25, 23), P(34, 23), il.pin("1")); s.gnd(il.pin("2")); s.gnd(vin.pin("2"))
    s.label("VOUT_10V", P(28, 23))
    s.dot(P(16, 6), P(16, 20))
    note(s, "zener alone (91 Ω): Iz 104 -> 10 mA as the load goes 0 -> 100 mA, Vout drops 0.47 V\n"
            "with the follower: Iz 7.2 -> 5.7 mA, Vout drops 0.12 V, zener dissipation ≈ 77 mW", (g(4), g(36)))
    return s


# ---------------------------------------------------------------------------- Q2.14
def q14():
    s = kisch.Schematic("q2_14", "Q2.14 follower driving a capacitive load")
    v = V(s, "V1", "0.6-4.6V pulse", 6, 24, sym="VPULSE")
    rs = Rh(s, "R1", "100", 12, 22)
    q, en = follower(s, 20, 22, vcc="+5V", vee=None, re_val="1k / 220")
    c = s.part("Device:C", "C1", "100pF (1 m coax)", (g(27), g(28)), 0, ref_at=(g(28), g(27.5)), val_at=(g(28), g(29)))
    s.wire(v.pin("1"), P(6, 22), rs.pin("1")); s.wire(rs.pin("2"), q.pin("B"))
    s.wire(en, P(27, 25), c.pin("1")); s.gnd(c.pin("2")); s.gnd(v.pin("2")); s.dot(en)
    note(s, "rising edge: Q1 supplies the charging current (a few ns)\n"
            "falling edge: Q1 turns off, C1 discharges through RE: fall time ≈ 2.2·RE·C", (g(4), g(36)))
    return s


# ---------------------------------------------------------------------------- Q2.15
def q15():
    s = kisch.Schematic("q2_15", "Q2.15 AC-coupled emitter follower bias")
    v = V(s, "V1", "audio in", 6, 26, sym="VSIN")
    vcc = V(s, "V2", "+15V", 40, 16)
    c1 = s.part("Device:C", "C1", "0.47µF", (g(12), g(22)), 90, ref_at=(g(12), g(19.5)), val_at=(g(12), g(25)))
    r1 = R(s, "R1", "130k", 16, 13)
    r2 = R(s, "R2", "150k", 16, 29)
    q = Q(s, "Q1", "NPN", 22, 22)
    re = R(s, "R3", "7.5k", 23, 30)
    c2 = s.part("Device:C", "C2", "3.3µF", (g(29), g(26)), 90, ref_at=(g(29), g(23.5)), val_at=(g(29), g(28.5)))
    s.wire(v.pin("1"), P(6, 22), c1.pin("1")); s.wire(c1.pin("2"), P(16, 22), q.pin("B"))
    s.wire(r1.pin("2"), P(16, 22)); s.wire(P(16, 22), r2.pin("1")); s.gnd(r2.pin("2"))
    s.wire(r1.pin("1"), P(16, 6)); s.wire(q.pin("C"), P(23, 6)); s.wire(P(16, 6), P(40, 6), vcc.pin("1"))
    s.wire(q.pin("E"), re.pin("1")); s.gnd(re.pin("2")); s.gnd(v.pin("2")); s.gnd(vcc.pin("2"))
    s.wire(P(23, 26), c2.pin("1")); s.wire(c2.pin("2"), P(35, 26)); s.label("OUT", P(35, 26))
    s.dot(P(16, 22), P(23, 26), P(23, 6))
    note(s, "VB ≈ 7.5 V, VE ≈ 6.8 V, IE ≈ 0.9 mA;  R1∥R2 = 70 k ≪ β·RE = 750 k  (stiff bias)\n"
            "don't replace R1/R2 by a single 750 k: VE then runs from 5.1 V (β 50) to 10.9 V (β 300)", (g(4), g(37)))
    return s


# ---------------------------------------------------------------------------- T2.4/T2.5 helpers
def rail(s, x0, x1, y, vsrc_x, val, ref="V9"):
    """Top supply rail from x0 to x1 at height y, fed by a VDC source at vsrc_x (below the rail)."""
    v = V(s, ref, val, vsrc_x, y + 8)
    s.wire(P(x0, y), P(x1, y)); s.wire(P(vsrc_x, y), v.pin("1")); s.gnd(v.pin("2"))
    return v


def ce_stage(s, x, y, r1, r2, rc, re, rail_y=4, refs=("R1", "R2", "R3", "R4"), qref="Q1", qval="NPN"):
    """Divider-biased CE stage: transistor at (x, y); divider at x-6; returns (q, base node)."""
    q = Q(s, qref, qval, x, y)
    ra = R(s, refs[0], r1, x - 6, y - 7)
    rb = R(s, refs[1], r2, x - 6, y + 7)
    rcp = R(s, refs[2], rc, x + 1, y - 9)
    rep = R(s, refs[3], re, x + 1, y + 8)
    s.wire(ra.pin("1"), P(x - 6, rail_y)); s.wire(ra.pin("2"), P(x - 6, y), q.pin("B")); s.wire(P(x - 6, y), rb.pin("1"))
    s.gnd(rb.pin("2")); s.wire(rcp.pin("1"), P(x + 1, rail_y)); s.wire(rcp.pin("2"), q.pin("C"))
    s.wire(q.pin("E"), rep.pin("1")); s.gnd(rep.pin("2"))
    s.dot(P(x - 6, y), P(x + 1, rail_y))
    return q, P(x - 6, y)


# ---------------------------------------------------------------------------- Q2.16
def q16():
    s = kisch.Schematic("q2_16", "Q2.16 transistor current sink")
    rail(s, 14, 34, 4, 34, "+10V")
    q = Q(s, "Q1", "NPN", 20, 22)
    r1 = R(s, "R1", "8.2k", 14, 14)
    r2 = R(s, "R2", "1.6k", 14, 28)
    re = R(s, "R3", "1k", 21, 30)
    rl = R(s, "RL", "load 0-15k", 21, 10)
    s.wire(r1.pin("1"), P(14, 4)); s.wire(r1.pin("2"), P(14, 22), q.pin("B")); s.wire(P(14, 22), r2.pin("1")); s.gnd(r2.pin("2"))
    s.wire(rl.pin("1"), P(21, 4)); s.wire(rl.pin("2"), q.pin("C")); s.wire(q.pin("E"), re.pin("1")); s.gnd(re.pin("2"))
    s.dot(P(14, 22), P(21, 4))
    note(s, "VB = 1.6 V, VE ≈ 0.97 V -> I ≈ 0.96 mA, independent of RL\n"
            "until the collector falls to ≈1.1 V (RL ≈ 9.4 kΩ): the compliance limit", (g(6), g(38)))
    return s


# ---------------------------------------------------------------------------- Q2.17
def q17():
    s = kisch.Schematic("q2_17", "Q2.17 LED current sink with red-LED reference")
    rail(s, 12, 34, 4, 34, "9-16V")
    rp = R(s, "R1", "2.2k", 12, 14)
    dr = D(s, "D3", "red LED (1.6V ref)", 12, 28, sym="LED", ref_at=(g(6), g(27.5)), val_at=(g(6), g(29)))
    d1 = D(s, "D1", "white LED", 23, 8, sym="LED", ref_at=(g(25), g(7.5)), val_at=(g(27.5), g(9)))
    d2 = D(s, "D2", "white LED", 23, 14, sym="LED", ref_at=(g(25), g(13.5)), val_at=(g(27.5), g(15)))
    q = Q(s, "Q1", "NPN", 22, 22)
    re = R(s, "R2", "47", 23, 30)
    s.wire(rp.pin("1"), P(12, 4)); s.wire(rp.pin("2"), P(12, 22), q.pin("B")); s.wire(P(12, 22), dr.pin("A")); s.gnd(dr.pin("K"))
    s.wire(d1.pin("A"), P(23, 4)); s.wire(d1.pin("K"), d2.pin("A")); s.wire(d2.pin("K"), q.pin("C"))
    s.wire(q.pin("E"), re.pin("1")); s.gnd(re.pin("2"))
    s.dot(P(12, 22), P(23, 4))
    note(s, "I ≈ (1.6 V - 0.65 V)/47 Ω ≈ 19-20 mA from 9 V to 16 V\n"
            "a 260 Ω resistor instead gives 11 mA at 9 V and 36 mA at 16 V", (g(4), g(38)))
    return s


# ---------------------------------------------------------------------------- Q2.18
def q18():
    s = kisch.Schematic("q2_18", "Q2.18 current-sink output resistance")
    vc = V(s, "V1", "VC 0-30V", 30, 14)
    q = Q(s, "Q1", "NPN, VA=50V", 20, 22)
    vb = V(s, "V2", "VB 1.65 / 5.65V", 10, 26)
    re = R(s, "R1", "1k / 5k", 21, 30)
    s.wire(vc.pin("1"), P(30, 8), P(21, 8), q.pin("C")); s.gnd(vc.pin("2"))
    s.wire(vb.pin("1"), P(10, 22), q.pin("B")); s.gnd(vb.pin("2"))
    s.wire(q.pin("E"), re.pin("1")); s.gnd(re.pin("2"))
    note(s, "1 V across RE: Rout ≈ 1.9 MΩ;  5 V across RE: Rout ≈ 4.4 MΩ\n"
            "(a bare transistor: ro = VA/IC = 50 kΩ) - emitter degeneration multiplies ro", (g(4), g(38)))
    return s


# ---------------------------------------------------------------------------- Q2.19
def q19():
    s = kisch.Schematic("q2_19", "Q2.19 12 mA current loop over a long cable")
    vl = V(s, "V1", "24V loop supply", 6, 16)
    rrx = R(s, "R1", "250 receiver", 6, 4)
    rw1 = Rh(s, "R2", "cable 1-250Ω", 18, 0)
    q = Q(s, "Q1", "NPN", 32, 12)
    vb = V(s, "V2", "VB 3.05V", 26, 18)
    re = R(s, "R3", "200", 33, 20)
    vn = V(s, "V3", "1V 50Hz ground noise", 33, 28, sym="VSIN")
    rw2 = Rh(s, "R4", "cable 1-250Ω", 18, 34)
    s.wire(vl.pin("1"), rrx.pin("2")); s.wire(rrx.pin("1"), P(6, 0), rw1.pin("1"))
    s.wire(rw1.pin("2"), P(33, 0), q.pin("C"))
    s.wire(vb.pin("1"), P(26, 12), q.pin("B")); s.wire(q.pin("E"), re.pin("1")); s.wire(re.pin("2"), P(33, 23), vn.pin("1"))
    s.wire(vb.pin("2"), P(26, 23), P(33, 23))
    s.wire(vn.pin("2"), P(33, 34), rw2.pin("2")); s.wire(rw2.pin("1"), P(6, 34), vl.pin("2")); s.gnd(P(6, 34))
    s.dot(P(33, 23), P(6, 34))
    s.box((g(24), g(6)), (g(40), g(26)), dashed=True); s.text("transmitter (far end)", (g(24), g(5.5)))
    note(s, "the receiver reads I × 250 Ω = 2.90 V (11.6 mA) whether the cable has 2 Ω or 500 Ω;\n"
            "1 V of ground noise moves it by < 1 mV.  A 3 V voltage signal would carry the full 2 V p-p", (g(2), g(40)))
    return s


# ---------------------------------------------------------------------------- Q2.20
def q20():
    s = kisch.Schematic("q2_20", "Q2.20 current sink with VBE compensation")
    rail(s, 11, 36, 4, 36, "+15V")
    q1 = Q(s, "Q1", "PNP", 12, 22, kind="PNP", rot=180, ref_at=(g(3), g(21.5)), val_at=(g(3), g(23)))
    r1 = R(s, "R1", "10k", 11, 11)
    vin = V(s, "V1", "Vin 1.0V", 18, 28)
    q2 = Q(s, "Q2", "NPN", 24, 16)
    rl = R(s, "RL", "4.7k load", 25, 9)
    r2 = R(s, "R2", "1k", 25, 23)
    s.wire(r1.pin("1"), P(11, 4)); s.wire(r1.pin("2"), q1.pin("E"))
    s.wire(P(11, 16), q2.pin("B")); s.gnd(q1.pin("C"))
    s.wire(vin.pin("1"), P(18, 22), q1.pin("B")); s.gnd(vin.pin("2"))
    s.wire(rl.pin("1"), P(25, 4)); s.wire(rl.pin("2"), q2.pin("C")); s.wire(q2.pin("E"), r2.pin("1")); s.gnd(r2.pin("2"))
    s.dot(P(11, 16), P(25, 4))
    note(s, "Q1 adds one VBE, Q2 subtracts one: V(R2) ≈ Vin -> I = Vin/R2 = 1.00 mA\n"
            "0-80 °C: +0.18 %  (a fixed 1.65 V base drive gives +9.7 %)", (g(3), g(36)))
    return s


# ---------------------------------------------------------------------------- Q2.21
def q21():
    s = kisch.Schematic("q2_21", "Q2.21 CE amplifier with emitter degeneration")
    rail(s, 16, 36, 4, 36, "+20V")
    q, bn = ce_stage(s, 22, 20, "110k", "10k", "10k", "1k")
    v = V(s, "V1", "0.5V 1kHz", 6, 24, sym="VSIN")
    c = s.part("Device:C", "C1", "0.1µF", (g(11), g(20)), 90, ref_at=(g(11), g(17.5)), val_at=(g(11), g(23)))
    s.wire(v.pin("1"), P(6, 20), c.pin("1")); s.wire(c.pin("2"), bn); s.gnd(v.pin("2"))
    s.wire(P(23, 15), P(30, 15)); s.label("OUT", P(30, 15)); s.dot(P(23, 15))
    note(s, "VB 1.59 V, VE 0.95 V, IC 0.94 mA, VC 10.6 V;  gain -RC/(RE + re) ≈ -9.6\n"
            "Zin = 110k ∥ 10k ∥ β·RE ≈ 8.6 kΩ  ->  0.1 µF gives a 190 Hz high-pass corner", (g(3), g(34)))
    return s


# ---------------------------------------------------------------------------- Q2.22
def q22():
    s = kisch.Schematic("q2_22", "Q2.22 unity-gain phase splitter")
    rail(s, 16, 38, 4, 38, "+20V")
    q, bn = ce_stage(s, 22, 20, "150k", "62k", "4.99k", "4.99k")
    v = V(s, "V1", "2V 1kHz", 6, 24, sym="VSIN")
    c = s.part("Device:C", "C1", "1µF", (g(11), g(20)), 90, ref_at=(g(11), g(17.5)), val_at=(g(11), g(23)))
    s.wire(v.pin("1"), P(6, 20), c.pin("1")); s.wire(c.pin("2"), bn); s.gnd(v.pin("2"))
    s.wire(P(23, 15), P(30, 15)); s.label("PHI1 (inverted)", P(30, 15))
    s.wire(P(23, 25), P(30, 25)); s.label("PHI2 (in phase)", P(30, 25)); s.dot(P(23, 15), P(23, 25))
    note(s, "equal outputs (2.15 / 2.17 V peak) while unloaded; a 10 kΩ load on each\n"
            "drops the collector to 2.00 V (Zout = RC) but the emitter only to 2.16 V (Zout ≈ re)", (g(3), g(34)))
    return s


# ---------------------------------------------------------------------------- Q2.23
def q23():
    s = kisch.Schematic("q2_23", "Q2.23 CE amplifier supply filter")
    vs = V(s, "V9", "+20V + 100mV ripple", 4, 12)
    rf = Rh(s, "R5", "100", 9, 4)
    cf = s.part("Device:C_Polarized", "C2", "470µF", (g(17), g(9)), 0, ref_at=(g(18), g(8.5)), val_at=(g(18), g(10)))
    s.wire(vs.pin("1"), P(4, 4), rf.pin("1")); s.wire(rf.pin("2"), P(31, 4)); s.gnd(vs.pin("2"))
    s.wire(P(17, 4), cf.pin("1")); s.gnd(cf.pin("2"))
    q, bn = ce_stage(s, 30, 20, "110k", "10k", "10k", "1k")
    v = V(s, "V1", "10mV 1kHz", 14, 26, sym="VSIN")
    c = s.part("Device:C", "C1", "1µF", (g(19), g(20)), 90, ref_at=(g(19), g(17.5)), val_at=(g(19), g(23)))
    s.wire(v.pin("1"), P(14, 20), c.pin("1")); s.wire(c.pin("2"), bn); s.gnd(v.pin("2"))
    s.wire(P(31, 15), P(37, 15)); s.label("OUT", P(37, 15)); s.dot(P(31, 15), P(17, 4), P(24, 4))
    note(s, "without R5/C2 the 100 mV ripple reaches the output almost 1:1 (98 mV);\n"
            "with 100 Ω + 470 µF (fc = 3.4 Hz) only 3.3 mV remains, signal unchanged (96 mV)", (g(3), g(34)))
    return s


# ---------------------------------------------------------------------------- Q2.24
def q24():
    s = kisch.Schematic("q2_24", "Q2.24 transconductance coil driver")
    rail(s, 23, 36, 4, 36, "+12V")
    vin = V(s, "V1", "control 0-3V", 8, 26)
    rb = Rh(s, "R1", "10", 15, 22)
    q = Q(s, "Q1", "power NPN", 22, 22)
    lc = s.part("Device:L", "L1", "coil 6Ω", (g(23), g(11)), 0, ref_at=(g(24.5), g(10.5)), val_at=(g(24.5), g(12)))
    df = s.part("Device:D", "D1", "flyback", (g(28), g(11)), 270, ref_at=(g(30), g(10.5)), val_at=(g(31), g(12)))
    re = R(s, "R2", "1 (sense)", 23, 30)
    s.wire(vin.pin("1"), P(8, 22), rb.pin("1")); s.wire(rb.pin("2"), q.pin("B")); s.gnd(vin.pin("2"))
    s.wire(lc.pin("1"), P(23, 4)); s.wire(lc.pin("2"), q.pin("C"))
    s.wire(df.pin("K"), P(28, 4)); s.wire(df.pin("A"), P(28, 16), P(23, 16))
    s.wire(q.pin("E"), re.pin("1")); s.gnd(re.pin("2")); s.dot(P(23, 4), P(28, 4), P(23, 16))
    note(s, "I ≈ (Vin - 0.75 V)/RE: gm ≈ 0.8 A/V;  saturates at 1.67 A (12 V / 7 Ω)\n"
            "transistor dissipation peaks at 5.1 W near half current", (g(3), g(35)))
    return s


# ---------------------------------------------------------------------------- Q2.25
def q25():
    s = kisch.Schematic("q2_25", "Q2.25 CE stage DC troubleshooting")
    rail(s, 16, 36, 4, 36, "+20V")
    q, bn = ce_stage(s, 22, 20, "110k", "10k", "10k", "1k")
    s.label("TP_B", P(16, 20)); s.label("TP_C", P(23, 15)); s.label("TP_E", P(23, 25))
    note(s, "good: B 1.6 / E 0.9 / C 10.7 V    R2 open: 2.6 / 2.0 / 2.0 (saturated)\n"
            "R1 open: 0 / 0 / 20 (cut off)      RE open: 1.7 / 1.7 / 20\n"
            "C-E short: 1.7 / 1.8 / 1.8          RC open: 0.7 / 0.1 / 0.1", (g(3), g(34)))
    return s


# ---------------------------------------------------------------------------- Q2.26
def q26():
    s = kisch.Schematic("q2_26", "Q2.26 IC versus VBE")
    vb = V(s, "V1", "VBE 0.40-0.80V", 12, 22)
    q = Q(s, "Q1", "NPN β=100", 22, 20)
    vc = V(s, "V2", "5V", 34, 22)
    s.wire(vb.pin("1"), P(12, 20), q.pin("B")); s.gnd(vb.pin("2"))
    s.wire(q.pin("C"), P(23, 12), P(34, 12), vc.pin("1")); s.gnd(vc.pin("2"))
    s.wire(q.pin("E"), P(23, 30)); s.gnd(P(23, 30))
    note(s, "IC = IS·exp(VBE/VT): 59 mV per decade of IC, x2 per 17.8 mV\n"
            "0.592 V -> 100 µA,  0.651 V -> 1 mA,  0.710 V -> 10 mA", (g(3), g(34)))
    return s


# ---------------------------------------------------------------------------- Q2.27
def q27():
    s = kisch.Schematic("q2_27", "Q2.27 thermal runaway")
    rail(s, 19, 36, 4, 36, "+10V")
    qa = Q(s, "Q1", "NPN", 18, 20, ref_at=(g(11), g(16)), val_at=(g(11), g(17.3)))
    qb = Q(s, "Q2", "power NPN", 30, 20)
    va = V(s, "V1", "0.631V", 10, 24)
    vbb = V(s, "V2", "0.733V", 22, 24)
    re = R(s, "R1", "2", 31, 28)
    s.wire(va.pin("1"), P(10, 20), qa.pin("B")); s.gnd(va.pin("2"))
    s.wire(vbb.pin("1"), P(22, 20), P(25, 20), qb.pin("B")); s.gnd(vbb.pin("2"))
    s.wire(qa.pin("C"), P(19, 4)); s.wire(qb.pin("C"), P(31, 4)); s.dot(P(31, 4))
    s.wire(qa.pin("E"), P(19, 30)); s.gnd(P(19, 30))
    s.wire(qb.pin("E"), re.pin("1")); s.gnd(re.pin("2"))
    note(s, "both start at 50 mA / 25 °C. Left: fixed VBE, IC x2 per 10 °C -> 894 mA at 75 °C\n"
            "Right: 2 Ω RE settles at Tj = 52.9 °C, IC = 70.9 mA", (g(3), g(36)))
    return s


# ---------------------------------------------------------------------------- Q2.28
def q28():
    s = kisch.Schematic("q2_28", "Q2.28 gm nonlinearity")
    vs = V(s, "V2", "1 or 10 mV 1kHz", 10, 28, sym="VSIN")
    vb = V(s, "V1", "0.651V", 10, 36)
    q = Q(s, "Q1", "NPN β=100", 22, 22)
    vc = V(s, "V3", "5V", 34, 24)
    s.wire(vs.pin("1"), P(10, 22), q.pin("B")); s.wire(vs.pin("2"), vb.pin("1")); s.gnd(vb.pin("2"))
    s.wire(q.pin("C"), P(23, 14), P(34, 14), vc.pin("1")); s.gnd(vc.pin("2"))
    s.wire(q.pin("E"), P(23, 32)); s.gnd(P(23, 32))
    note(s, "gm = IC/VT = 38.9 mS at 1 mA\n"
            "1 mV: IC +4.0 % / -3.8 %    10 mV: +47.6 % / -32.2 %, mean up to 1.04 mA", (g(3), g(44)))
    return s


# ---------------------------------------------------------------------------- Q2.29
def q29():
    s = kisch.Schematic("q2_29", "Q2.29 RF rectification")
    rail(s, 23, 36, 4, 36, "+10V")
    q = Q(s, "Q1", "NPN", 22, 20)
    vb = V(s, "V1", "1.65V", 6, 28)
    rb = Rh(s, "R1", "4.7k", 12, 20)
    vrf = V(s, "V2", "RF AM", 6, 36, sym="VSIN")
    cc = s.part("Device:C", "C1", "10n", (g(14), g(34)), 90, ref_at=(g(14), g(32.4)), val_at=(g(14), g(36)))
    rc = R(s, "R2", "4.7k", 23, 11)
    re = R(s, "R3", "1k", 23, 30)
    ce = s.part("Device:C", "C2", "10µ", (g(28), g(30)), 0, ref_at=(g(29.5), g(29.5)), val_at=(g(29.5), g(31)))
    rl = R(s, "R4", "1k", 31, 18)
    cl = s.part("Device:C", "C3", "16n", (g(31), g(25)), 0, ref_at=(g(32.5), g(24.5)), val_at=(g(32.5), g(26)))
    s.wire(vb.pin("1"), P(6, 20), rb.pin("1")); s.wire(rb.pin("2"), P(16, 20), q.pin("B")); s.gnd(vb.pin("2"))
    s.wire(vrf.pin("1"), cc.pin("1")); s.wire(cc.pin("2"), P(16, 34), P(16, 20)); s.gnd(vrf.pin("2"))
    s.wire(rc.pin("1"), P(23, 4)); s.wire(rc.pin("2"), q.pin("C"))
    s.wire(q.pin("C"), P(23, 14), P(31, 14), rl.pin("1"))
    s.wire(rl.pin("2"), cl.pin("1")); s.gnd(cl.pin("2"))
    s.wire(q.pin("E"), re.pin("1")); s.wire(P(23, 26), P(28, 26), ce.pin("1")); s.gnd(re.pin("2")); s.gnd(ce.pin("2"))
    s.dot(P(16, 20), P(23, 14), P(23, 26))
    note(s, "1 kΩ + 16 nF recovers the 1 kHz tone at the output (RF is filtered there)\n"
            "unfiltered: 285 mV of demodulated 1 kHz; 1 kΩ + 2.2 nF at the base: 6.8 mV", (g(3), g(47)))
    return s


# ---------------------------------------------------------------------------- Q2.30
def q30():
    s = kisch.Schematic("q2_30", "Q2.30 delta VBE thermometer")
    q1 = Q(s, "Q1", "NPN", 16, 22)
    q2 = Q(s, "Q2", "NPN (same device)", 34, 22)
    i1 = V(s, "I1", "100 µA", 10, 24, sym="IDC")
    i2 = V(s, "I2", "10 µA", 28, 24, sym="IDC")
    for qq, ii, xx in ((q1, i1, 16), (q2, i2, 34)):
        s.wire(ii.pin("1"), qq.pin("B"))
        s.wire(qq.pin("C"), P(xx + 1, 16), P(xx - 4, 16), P(xx - 4, 22))
        s.dot(P(xx - 4, 22))
        s.gnd(ii.pin("2"))
        s.wire(qq.pin("E"), P(xx + 1, 30)); s.gnd(P(xx + 1, 30))
    s.label("VBE1", P(12, 22)); s.label("VBE2", P(30, 22))
    note(s, "ΔVBE = VBE1 - VBE2 = (kT/q)·ln(10) = 59.16 mV at 25 °C, +0.198 mV/°C\n"
            "VBE alone falls 2.03 mV/°C (0.641 V at 0 °C, 0.388 V at 125 °C)", (g(3), g(36)))
    return s


def split_stage(s, x, y, refs, vals, rail_y=4, ce_val=None, ce_ref="C2", split=True, ce_gnd=True):
    """Divider-biased CE stage with a split emitter resistor (RE1 + RE2) and optional bypass across RE2.
    refs = (R1, R2, RC, RE1, RE2[, Q]); vals likewise. Returns (q, base point, collector point, ce)."""
    q = Q(s, refs[5] if len(refs) > 5 else "Q1", "NPN", x, y)
    ra = R(s, refs[0], vals[0], x - 6, y - 7)
    rb = R(s, refs[1], vals[1], x - 6, y + 7)
    rc = R(s, refs[2], vals[2], x + 1, y - 9)
    re1 = R(s, refs[3], vals[3], x + 1, y + 8)
    s.wire(ra.pin("1"), P(x - 6, rail_y)); s.wire(ra.pin("2"), P(x - 6, y), q.pin("B")); s.wire(P(x - 6, y), rb.pin("1"))
    s.gnd(rb.pin("2")); s.wire(rc.pin("1"), P(x + 1, rail_y)); s.wire(rc.pin("2"), q.pin("C"))
    s.wire(q.pin("E"), re1.pin("1")); s.dot(P(x - 6, y), P(x + 1, rail_y), P(x - 6, rail_y))
    ce = None
    if split:
        re2 = R(s, refs[4], vals[4], x + 1, y + 15)
        s.wire(re1.pin("2"), re2.pin("1")); s.gnd(re2.pin("2"))
        if ce_val:
            ce = s.part("Device:C", ce_ref, ce_val, (g(x + 7), g(y + 15)), 0, ref_at=(g(x + 8.5), g(y + 14.5)), val_at=(g(x + 8.5), g(y + 16)))
            s.wire(P(x + 1, y + 11.5), P(x + 7, y + 11.5), ce.pin("1")); s.dot(P(x + 1, y + 11.5))
            if ce_gnd:
                s.gnd(ce.pin("2"))
    else:
        s.gnd(re1.pin("2"))
    return q, P(x - 6, y), P(x + 1, y - 4), ce


# ---------------------------------------------------------------------------- Q2.31
def q31():
    s = kisch.Schematic("q2_31", "Q2.31 CE linearity")
    rail(s, 23, 36, 4, 36, "+10V")
    vb = V(s, "V1", "bias + 15mV tri", 8, 26, sym="VPULSE")
    q = Q(s, "Q1", "NPN β=100", 22, 20)
    rc = R(s, "R1", "5k", 23, 11)
    re = R(s, "R2", "0 or 225", 23, 30)
    s.wire(vb.pin("1"), P(8, 20), q.pin("B")); s.gnd(vb.pin("2"))
    s.wire(rc.pin("1"), P(23, 4)); s.wire(rc.pin("2"), q.pin("C")); s.label("OUT", P(26, 15)); s.wire(P(23, 15), P(26, 15)); s.dot(P(23, 15))
    s.wire(q.pin("E"), re.pin("1")); s.gnd(re.pin("2"))
    note(s, "RE = 0: output 1.04-7.21 V, local gain 139 (top) to 320 (bottom), average 206\n"
            "RE = 225 Ω: gain 18.5 to 20.4, average 19.5 (set by RC/RE)", (g(3), g(37)))
    return s


# ---------------------------------------------------------------------------- Q2.32
def q32():
    s = kisch.Schematic("q2_32", "Q2.32 bias drift with temperature")
    rail(s, 8, 39, 4, 8, "+20V")
    q1 = Q(s, "Q1", "NPN", 22, 20)
    ra = R(s, "R1", "261.5k", 16, 13); rb = R(s, "R2", "10k", 16, 27); rc = R(s, "R3", "10k", 23, 11)
    s.wire(ra.pin("1"), P(16, 4)); s.wire(ra.pin("2"), P(16, 20), q1.pin("B")); s.wire(P(16, 20), rb.pin("1")); s.gnd(rb.pin("2"))
    s.wire(rc.pin("1"), P(23, 4)); s.wire(rc.pin("2"), q1.pin("C")); s.wire(q1.pin("E"), P(23, 30)); s.gnd(P(23, 30))
    s.dot(P(16, 20), P(23, 4), P(16, 4))
    q2, bn, cn, ce = split_stage(s, 38, 20, ("R4", "R5", "R6", "R7", "R7", "Q2"), ("110k", "10k", "10k", "1k", ""), split=False)
    s.label("VC_A", P(26, 15)); s.wire(P(23, 15), P(26, 15)); s.dot(P(23, 15))
    s.label("VC_B", P(42, 15)); s.wire(P(39, 15), P(42, 15)); s.dot(P(39, 15))
    note(s, "left: grounded emitter, VC = 13.6 V at 0 °C, 10.0 at 25 °C, 5.0 at 60 °C\n"
            "right: 1 kΩ RE, VC = 11.1 V at 0 °C, 10.7 at 25 °C, 10.1 at 60 °C", (g(3), g(38)))
    return s


# ---------------------------------------------------------------------------- Q2.33
def q33():
    s = kisch.Schematic("q2_33", "Q2.33 split-emitter amplifier")
    rail(s, 16, 36, 4, 36, "+20V")
    vs = V(s, "V1", "sweep 10 mV", 4, 24, sym="VSIN")
    c1 = s.part("Device:C", "C1", "10µ", (g(10), g(20)), 90, ref_at=(g(10), g(18.4)), val_at=(g(10), g(22)))
    q, bn, cn, ce = split_stage(s, 22, 20, ("R1", "R2", "R3", "R4", "R5"), ("110k", "10k", "10k", "180", "820"), ce_val="100µ", ce_ref="C2")
    s.wire(vs.pin("1"), P(4, 20), c1.pin("1")); s.wire(c1.pin("2"), P(16, 20)); s.gnd(vs.pin("2"))
    s.label("OUT", P(26, 15)); s.wire(P(23, 15), P(26, 15)); s.dot(P(23, 15))
    note(s, "mid-band gain 47.3 (33.5 dB) = RC/(re + 180 Ω);  falls to 4.5 at 1 Hz (CE open)\n"
            "-3 dB at 10.8 Hz (CE with 820 Ω) and 3.3 MHz (Miller)", (g(3), g(40)))
    return s


# ---------------------------------------------------------------------------- Q2.34
def q34():
    s = kisch.Schematic("q2_34", "Q2.34 bias from a Li-ion battery")
    rail(s, 6, 39, 4, 6, "VBAT 3.0-4.2V")
    q, bn, cn, ce = split_stage(s, 20, 20, ("R1", "R2", "R3", "R4", ""), ("39k", "10k", "3k", "220", ""), split=False)
    s.label("VC_A", P(24, 15)); s.wire(P(21, 15), P(24, 15)); s.dot(P(21, 15))
    q2 = Q(s, "Q2", "NPN", 38, 20)
    rc = R(s, "R5", "3k", 39, 11)
    rf = Rh(s, "R6", "220k", 34, 14)
    s.wire(rc.pin("1"), P(39, 4)); s.wire(rc.pin("2"), q2.pin("C")); s.wire(rf.pin("2"), P(39, 14)); s.wire(rf.pin("1"), P(30, 14), P(30, 20), q2.pin("B"))
    s.dot(P(39, 14), P(39, 15)); s.wire(q2.pin("E"), P(39, 30)); s.gnd(P(39, 30))
    s.label("VC_B", P(43, 15)); s.wire(P(39, 15), P(43, 15))
    note(s, "VC at 3.0 / 3.7 / 4.2 V:  divider-bias 2.73 / 2.33 / 1.87 V,\n"
            "collector feedback (220 kΩ) 1.40 / 1.63 / 1.80 V", (g(3), g(40)))
    return s


# ---------------------------------------------------------------------------- Q2.35
def q35():
    s = kisch.Schematic("q2_35", "Q2.35 bypass return and ground noise")
    rail(s, 12, 48, 4, 48, "+20V")
    q1, b1, c1, ce1 = split_stage(s, 18, 18, ("R1", "R2", "R3", "R4", "R5", "Q1"), ("110k", "10k", "10k", "180", "820"), ce_val="100µ", ce_ref="C1", ce_gnd=False)
    q2, b2, c2, ce2 = split_stage(s, 38, 18, ("R6", "R7", "R8", "R9", "R10", "Q2"), ("110k", "10k", "10k", "180", "820"), ce_val="100µ", ce_ref="C2", ce_gnd=False)
    vg = V(s, "V1", "ground noise 4mV 10kHz", 25, 40, sym="VPULSE")
    s.gnd(ce2.pin("2"))
    s.wire(ce1.pin("2"), vg.pin("1")); s.gnd(vg.pin("2"))
    s.label("OUT_A", P(22, 13)); s.wire(P(19, 13), P(22, 13)); s.dot(P(19, 13))
    s.label("OUT_B", P(42, 13)); s.wire(P(39, 13), P(42, 13)); s.dot(P(39, 13))
    note(s, "left: CE returned through the shared (noisy) trace -> 134 mV p-p at the output\n"
            "right: CE returned to the stage's own ground (star) -> 2.06 mV p-p", (g(3), g(47)))
    return s


# ---------------------------------------------------------------------------- Q2.36-Q2.40 current mirrors
def mirror(s, rail_val, rp, vo_val, re1=None, re2=None, rp_ref="R1"):
    """NPN mirror: Q1 (diode-connected, programmed through rp from the rail), Q2 sinks into a source vo."""
    rail(s, 17, 40, 4, 40, rail_val)
    q1 = Q(s, "Q1", "NPN", 16, 22)
    q2 = Q(s, "Q2", "NPN", 28, 22)
    rpp = R(s, rp_ref, rp, 17, 10)
    vo = V(s, "V1", vo_val, 34, 16)
    s.wire(rpp.pin("1"), P(17, 4)); s.wire(rpp.pin("2"), q1.pin("C"))
    s.wire(P(17, 16), P(12, 16), P(12, 22), q1.pin("B"))
    s.wire(P(12, 16), P(24, 16), P(24, 22), q2.pin("B"))
    s.dot(P(17, 16), P(12, 16))
    s.wire(q2.pin("C"), P(29, 14), vo.pin("1")); s.gnd(vo.pin("2"))
    for q, x, rv, ref in ((q1, 16, re1, "R2"), (q2, 28, re2, "R3")):
        if rv:
            r = R(s, ref, rv, x + 1, 28)
            s.wire(q.pin("E"), r.pin("1")); s.gnd(r.pin("2"))
        else:
            s.wire(q.pin("E"), P(x + 1, 30)); s.gnd(P(x + 1, 30))
    return q1, q2


def q36():
    s = kisch.Schematic("q2_36", "Q2.36 simple current mirror")
    mirror(s, "+15V", "14.4k", "5V (load)")
    note(s, "IP = (15 - 0.65)/14.4k = 1.0 mA. Iout = 1.034 mA at 5 V, 1.166 mA at 15 V\n"
            "(VA = 74 V: rout = 76 kΩ); saturation edge at 0.15 V", (g(3), g(37)))
    return s


def q37():
    s = kisch.Schematic("q2_37", "Q2.37 ratio mirror")
    mirror(s, "+12V", "VR (sets IP)", "3V (LED node)", re1="1k", re2="250")
    note(s, "RE1 = 1 k, RE2 = 250 Ω: Iout/IP ≈ 4 near IP = 1 mA\n"
            "3.68 at 1 mA, 2.77 at 100 µA, 1.80 at 30 µA (VBE difference, not the resistors)", (g(3), g(37)))
    return s


def q38():
    s = kisch.Schematic("q2_38", "Q2.38 Wilson current mirror")
    rail(s, 17, 40, 4, 40, "+15V")
    rp = R(s, "R1", "13.7k", 17, 8)
    q3 = Q(s, "Q3", "NPN", 26, 12)
    q1 = Q(s, "Q1", "NPN", 16, 26)
    q2 = Q(s, "Q2", "NPN", 28, 26)
    vo = V(s, "V1", "5V (load)", 34, 14)
    s.wire(rp.pin("1"), P(17, 4)); s.wire(rp.pin("2"), P(17, 11)); s.label("A", P(17, 11))
    s.wire(q3.pin("B"), P(22, 12)); s.label("A", P(22, 12))
    s.wire(q1.pin("C"), P(17, 21)); s.label("A", P(17, 21))
    s.wire(q3.pin("C"), P(27, 8), P(34, 8), vo.pin("1")); s.gnd(vo.pin("2"))
    s.wire(q3.pin("E"), P(27, 17)); s.label("BN", P(27, 17))
    s.wire(q1.pin("B"), P(12, 26)); s.label("BN", P(12, 26))
    s.wire(q2.pin("C"), P(29, 21)); s.wire(q2.pin("B"), P(24, 26), P(24, 21), P(29, 21)); s.dot(P(29, 21)); s.label("BN", P(29, 21))
    s.wire(q1.pin("E"), P(17, 32)); s.gnd(P(17, 32)); s.wire(q2.pin("E"), P(29, 32)); s.gnd(P(29, 32))
    note(s, "Q3 holds Q1's collector at 2 VBE: no Early effect in Q1; base-current errors cancel\n"
            "beta = 10: simple mirror -11.8 %, Wilson -1.6 %;  +19 % vs +0.3 % over the output range", (g(3), g(39)))
    return s


def q39():
    s = kisch.Schematic("q2_39", "Q2.39 mirror thermal coupling")
    mirror(s, "+20V", "18k", "10V (load)", re1="1k", re2="1k")
    note(s, "Q2 warmer than Q1 by 10 K: plain mirror Iout x1.95 (+7.2 %/K near 0 K);\n"
            "with 1 kΩ emitter resistors only +1.7 % -> use a dual transistor or place them together", (g(3), g(37)))
    return s


def q40():
    s = kisch.Schematic("q2_40", "Q2.40 current mirror fault finding")
    mirror(s, "+15V", "14.4k", "5V (load)")
    s.label("TP_B", P(12, 16)); s.label("TP_OUT", P(31, 14))
    s.wire(P(29, 14), P(31, 14)); s.dot(P(29, 14))
    note(s, "good: VB 0.65 V, IP 1.0 mA, Iout 1.03 mA.  RP x10: 0.1 / 0.1.  Q2 base open or Q2 emitter open: Iout 0\n"
            "Q1 C-E short: VB 0 V, Iout 0.  Q2 with 2x IS: 2.05 mA.  Load node at 0.1 V: 0.91 mA", (g(3), g(37)))
    return s


# ---------------------------------------------------------------------------- Q2.41-Q2.45 differential pairs
def pair(s, rc1="25k", rc2="25k", re="1k", tail="R", in1="+5mV sine", in2="-5mV sine"):
    """Long-tailed pair between +5 V and -5 V. rc1/re = None omit that resistor. in1/in2 = None omit that source."""
    v = V(s, "V9", "+5V", 42, 10)
    s.wire(P(17, 4), P(42, 4), v.pin("1")); s.gnd(v.pin("2"))
    q1 = Q(s, "Q1", "NPN", 16, 18)
    q2 = Q(s, "Q2", "NPN", 30, 18)
    if rc1:
        r = R(s, "R1", rc1, 17, 10); s.wire(P(17, 4), r.pin("1")); s.wire(r.pin("2"), q1.pin("C"))
    else:
        s.wire(P(17, 4), q1.pin("C"))
    r = R(s, "R2", rc2, 31, 10); s.wire(r.pin("1"), P(31, 4)); s.wire(r.pin("2"), q2.pin("C"))
    s.dot(P(31, 4))
    if re:
        e1 = R(s, "R3", re, 17, 24); e2 = R(s, "R4", re, 31, 24)
        s.wire(q1.pin("E"), e1.pin("1")); s.wire(q2.pin("E"), e2.pin("1"))
        s.wire(e1.pin("2"), P(17, 28), P(31, 28), e2.pin("2"))
    else:
        s.wire(q1.pin("E"), P(17, 28), P(31, 28), q2.pin("E"))
    s.dot(P(24, 28))
    if tail == "R":
        rt = R(s, "R5", "22k", 24, 33)
        s.wire(P(24, 28), rt.pin("1")); s.wire(rt.pin("2"), P(24, 37)); s.label("-5V", P(24, 37))
    else:
        q3 = Q(s, "Q3", "NPN", 23, 33)
        r3 = R(s, "R5", "2.95k", 24, 39)
        s.wire(P(24, 28), q3.pin("C")); s.wire(q3.pin("E"), r3.pin("1")); s.wire(r3.pin("2"), P(24, 43)); s.label("-5V", P(24, 43))
        s.wire(q3.pin("B"), P(19, 33)); s.label("VB3", P(19, 33))
        vb = V(s, "V4", "-3.76V ref", 36, 38)
        s.wire(vb.pin("1"), P(39, 36)); s.gnd(P(39, 36)); s.wire(vb.pin("2"), P(36, 43)); s.label("VB3", P(36, 43))
    vn = V(s, "V8", "-5V", 46, 30)
    s.wire(vn.pin("1"), P(49, 28)); s.gnd(P(49, 28))
    s.wire(vn.pin("2"), P(46, 35)); s.label("-5V", P(46, 35))
    s.wire(q1.pin("B"), P(11, 18)); s.label("IN1", P(11, 18))
    s.wire(q2.pin("B"), P(26, 18)); s.label("IN2", P(26, 18))
    if in1:
        v1 = V(s, "V1", in1, 6, 25)
        s.wire(v1.pin("1"), P(6, 21), P(9, 21)); s.label("IN1", P(9, 21)); s.gnd(v1.pin("2"))
    if in2:
        v2 = V(s, "V2", in2, 6, 36)
        s.wire(v2.pin("1"), P(6, 32), P(9, 32)); s.label("IN2", P(9, 32)); s.gnd(v2.pin("2"))
    s.wire(P(31, 14), P(35, 14)); s.dot(P(31, 14)); s.label("OUT", P(35, 14))
    return q1, q2


def q41():
    s = kisch.Schematic("q2_41", "Q2.41 long-tailed pair")
    pair(s, rc1=None)
    note(s, "Gdiff = RC/(2(RE+re)) = 9.85 (theory 9.94);  GCM = -RC/(2R5+RE+re) = 0.550\n"
            "CMRR = 18 (25 dB); output rests at 2.55 V", (g(3), g(47)))
    return s


def q42():
    s = kisch.Schematic("q2_42", "Q2.42 current-source tail")
    pair(s, rc1=None, tail="I", in1="CM / DM", in2="CM / DM")
    note(s, "Q3 current-source tail (200 µA): CM gain 0.0012, CMRR 8416 (78.5 dB)\n"
            "common-mode range -3.54 to +2.84 V (resistor tail: 25 dB)", (g(3), g(47)))
    return s


def q43():
    s = kisch.Schematic("q2_43", "Q2.43 differential output and mismatch")
    pair(s, rc2="25k+0.1..5%", tail="I", in1="1 V CM", in2="1 V CM")
    s.wire(P(17, 14), P(13, 14)); s.dot(P(17, 14)); s.label("OUT1", P(13, 14))
    note(s, "differential output OUT - OUT1. 1 % resistor mismatch: CMRR 71 dB with a 22 k tail,\n"
            "125 dB with the current-source tail shown (both at 1 kHz)", (g(3), g(47)))
    return s


def q44():
    s = kisch.Schematic("q2_44", "Q2.44 comparator with a thermistor")
    pair(s, re=None, tail="I", in1=None, in2="0.996 V ref")
    ra = R(s, "R6", "10k", 6, 18)
    rt = R(s, "TH1", "NTC 10k B3950", 6, 26)
    s.wire(ra.pin("1"), P(6, 14)); s.label("+5V", P(6, 14)); s.wire(ra.pin("2"), rt.pin("1")); s.gnd(rt.pin("2"))
    s.wire(P(6, 22), P(9, 22)); s.dot(P(6, 22)); s.label("IN1", P(9, 22))
    s.label("+5V", P(22, 4))
    s.wire(P(17, 14), P(13, 14)); s.dot(P(17, 14)); s.label("OUT1", P(13, 14))
    note(s, "Trip at 60 °C: output OUT falls from 5.00 V to 0.44 V; 90 %-10 % within 3.3 K\n"
            "(28.4 mV/K at the divider; the pair steers 10-90 % over about 113 mV)", (g(3), g(47)))
    return s


def q45():
    s = kisch.Schematic("q2_45", "Q2.45 input offset")
    pair(s, re=None, tail="I", in1="-10..+10 mV", in2="0 V")
    s.wire(P(17, 14), P(13, 14)); s.dot(P(17, 14)); s.label("OUT1", P(13, 14))
    note(s, "Q2 with IS +2 / +5 / +10 %: balance point at 0.51 / 1.25 / 2.45 mV\n"
            "= VT·ln(1 + mismatch)", (g(3), g(47)))
    return s


BUILD = {1: q1, 2: q2, 3: q3, 4: q4, 5: q5, 6: q6, 7: q7, 8: q8, 9: q9, 10: q10, 11: q11, 12: q12, 13: q13, 14: q14, 15: q15, 16: q16, 17: q17, 18: q18, 19: q19, 20: q20, 21: q21, 22: q22, 23: q23, 24: q24, 25: q25, 26: q26, 27: q27, 28: q28, 29: q29, 30: q30, 31: q31, 32: q32, 33: q33, 34: q34, 35: q35, 36: q36, 37: q37, 38: q38, 39: q39, 40: q40, 41: q41, 42: q42, 43: q43, 44: q44, 45: q45}


def main(nums):
    KDIR.mkdir(parents=True, exist_ok=True)
    SVGDIR.mkdir(parents=True, exist_ok=True)
    for n in nums:
        s = BUILD[n]()
        p = s.save(KDIR / f"q2_{n}.kicad_sch")
        rpt = kisch.erc(p)
        bad = [l for l in rpt.splitlines() if "pin_not_connected" in l or "unconnected" in l.lower()
               or "wire_dangling" in l or "label_dangling" in l]
        kisch.export_svg(s, p, SVGDIR / f"q2_{n}.svg")
        print(f"Q2.{n}: wrote {p.name} + svg; ERC connectivity issues: {len(bad)}")
        for l in bad:
            print("    ", l)


if __name__ == "__main__":
    main([int(a) for a in sys.argv[1:]] or sorted(BUILD))
