"""Generate the KiCad schematics for part 5 ("Circuit Diagram") of the Chapter 6 questions.

    python schematics/make_schematics_ch06.py          # all
    python schematics/make_schematics_ch06.py 2 9      # only Q6.2 and Q6.9

Writes schematics/kicad/q6_N.kicad_sch (open in KiCad 10) and the cropped
SVG render diagrams/schematics/q6_N.svg used by the book.  Each sheet is run
through KiCad ERC; unconnected pins are reported.
"""
import sys
from pathlib import Path

import kisch

HERE = Path(__file__).resolve().parent
KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)   # dark blue note colour (r, g, b)
CH = 6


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
    if "ref_at" not in kw:
        kw.update(ref_at=(x - 3.81, y + 3.81), val_at=(x - 3.81, y + 6.35), justify="right")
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


# ==== Chapter 6 sheets ====
def Lh(s, ref, val, x, y, **kw):
    return Rh(s, ref, val, x, y, lib="Device:L", **kw)


def Lv(s, ref, val, x, y, **kw):
    return Rv(s, ref, val, x, y, lib="Device:L", **kw)


def lc_pi(s, x, y, c1, l2, c3, refs=("C1", "L1", "C2")):
    """Pi section: shunt C at (x, y), series L from x to x + 12.7, shunt C at x + 12.7. Returns right node."""
    ca = Cv(s, refs[0], c1, x, y)
    s.gnd(ca.pin("2"))
    l = Lh(s, refs[1], l2, x + 2.54, y, ref_at=(x + 6.35, y - 5.84), val_at=(x + 6.35, y - 3.3))
    s.wire((x, y), l.pin("1"))
    cb = Cv(s, refs[2], c3, x + 15.24, y)
    s.wire(l.pin("2"), (x + 15.24, y)); s.gnd(cb.pin("2"))
    return (x + 15.24, y)


# ---------------------------------------------------------------------------- Q6.1
def q1():
    s = kisch.Schematic("q6_1", "Q6.1 cascaded RC lowpass")
    v = Vsrc(s, "V1", "1V sine", 20.32, 45.72, lib="Simulation_SPICE:VSIN")
    r1 = Rh(s, "R1", "1k", 25.4, 40.64)
    c1 = Cv(s, "C1", "159nF", 38.1, 40.64)
    r2 = Rh(s, "R2", "1k", 48.26, 40.64)
    c2 = Cv(s, "C2", "159nF", 60.96, 40.64)
    s.wire(v.pin("1"), (20.32, 40.64), r1.pin("1")); s.wire(r1.pin("2"), r2.pin("1"))
    s.wire(r2.pin("2"), (71.12, 40.64)); s.gnd(c1.pin("2")); s.gnd(c2.pin("2"))
    s.dot((38.1, 40.64), (60.96, 40.64)); s.label("VOUT", (71.12, 40.64))
    note(s, "each section alone: f3dB = 1/(2π·1k·159n) = 1 kHz\n"
            "unbuffered, the second section loads the first: -9.5 dB at 1 kHz instead of -6 dB\n"
            "a follower between C1 and R2 restores (1/(1+jf/f0))², 40 dB/decade above 1 kHz", (17.78, 71.12))
    return s


# ---------------------------------------------------------------------------- Q6.2
def q2():
    s = kisch.Schematic("q6_2", "Q6.2 PWM output LC filter")
    v = Vsrc(s, "V1", "12V PWM 200kHz", 20.32, 45.72, lib="Simulation_SPICE:VPULSE")
    l = Lh(s, "L1", "22µH 20mΩ", 25.4, 40.64)
    s.wire(v.pin("1"), (20.32, 40.64), l.pin("1"))
    c = Cv(s, "C1", "22µF", 40.64, 40.64)
    rl = Rv(s, "R1", "600Ω", 50.8, 40.64)
    k = sw(s, "SW1", "LOAD STEP", 63.5, 40.64)
    r2 = Rv(s, "R2", "6.67Ω", 78.74, 43.18)
    s.wire(l.pin("2"), k.pin("1")); s.wire(k.pin("2"), (78.74, 40.64), r2.pin("1"))
    s.gnd(c.pin("2")); s.gnd(rl.pin("2")); s.gnd(r2.pin("2"))
    s.dot((40.64, 40.64), (50.8, 40.64)); s.label("VOUT", (45.72, 40.64))
    note(s, "f0 = 1/(2π√(LC)) = 7.2 kHz, Z0 = √(L/C) = 1 Ω: the 200 kHz ripple is attenuated ~(200/7.2)²\n"
            "with only 600 Ω of load the LC has Q ≈ 600: a load step makes it ring", (17.78, 71.12))
    return s


# ---------------------------------------------------------------------------- Q6.3
def q3():
    s = kisch.Schematic("q6_3", "Q6.3 RC lowpass parasitics")
    v = Vsrc(s, "V1", "sweep", 20.32, 45.72, lib="Simulation_SPICE:VSIN")
    r1 = Rh(s, "R1", "1k", 30.48, 40.64)
    cp = Ch(s, "C2", "0.1pF (R1 parasitic)", 30.48, 30.48)
    s.wire(v.pin("1"), (20.32, 40.64), r1.pin("1")); s.wire((27.94, 40.64), (27.94, 30.48), cp.pin("1"))
    s.wire(cp.pin("2"), (40.64, 30.48), (40.64, 40.64))
    c1 = Cv(s, "C1", "100nF", 50.8, 40.64)
    re = Rv(s, "R2", "ESR 20mΩ", 50.8, 50.8)
    le = Lv(s, "L1", "ESL 1nH", 50.8, 60.96)
    s.wire(r1.pin("2"), (60.96, 40.64)); s.wire(c1.pin("2"), re.pin("1")); s.wire(re.pin("2"), le.pin("1")); s.gnd(le.pin("2"))
    s.box((45.72, 38.1), (66.04, 71.12), dashed=True); s.text("MLCC model", (45.72, 36.83), size=1.0)
    s.dot((27.94, 40.64), (40.64, 40.64), (50.8, 40.64)); s.label("VOUT", (60.96, 40.64))
    note(s, "above the self-resonance 1/(2π√(ESL·C)) = 16 MHz the capacitor is an inductor:\n"
            "attenuation bottoms out near -94 dB, then falls back; C2 bypasses R1 at hundreds of MHz", (17.78, 83.82))
    return s


# ---------------------------------------------------------------------------- Q6.4
def q4():
    s = kisch.Schematic("q6_4", "Q6.4 LC filter terminations")
    v = Vsrc(s, "V1", "sweep", 20.32, 45.72, lib="Simulation_SPICE:VSIN")
    rs = Rh(s, "R1", "50Ω (source)", 25.4, 40.64)
    s.wire(v.pin("1"), (20.32, 40.64), rs.pin("1")); s.wire(rs.pin("2"), (40.64, 40.64))
    o = lc_pi(s, 40.64, 40.64, "3.18nF", "15.9µH", "3.18nF")
    rl = Rv(s, "R2", "50Ω / 1MΩ", 66.04, 40.64)
    s.wire(o, (73.66, 40.64)); s.gnd(rl.pin("2"))
    s.dot(o, (66.04, 40.64)); s.label("VOUT", (73.66, 40.64))
    note(s, "3-pole Butterworth, fc = 1 MHz, designed for 50 Ω at both ends (C = 1/(2πfcR), L = 2R/(2πfc))\n"
            "with a 1 MΩ load (scope) or a 0 Ω source the response peaks: the terminations set the damping",
         (17.78, 71.12))
    return s


# ---------------------------------------------------------------------------- Q6.5
def q5():
    s = kisch.Schematic("q6_5", "Q6.5 RC cascade vs Butterworth")
    v = Vsrc(s, "V1", "sweep", 20.32, 45.72, lib="Simulation_SPICE:VSIN")
    rs = Rh(s, "R1", "1k", 25.4, 40.64)
    s.wire(v.pin("1"), (20.32, 40.64), rs.pin("1")); s.wire(rs.pin("2"), (40.64, 40.64))
    o = lc_pi(s, 40.64, 40.64, "159nF", "318mH", "159nF")
    rl = Rv(s, "R2", "1k", 66.04, 40.64)
    s.wire(o, (73.66, 40.64)); s.gnd(rl.pin("2"))
    s.dot(o, (66.04, 40.64)); s.label("VOUT", (73.66, 40.64))
    note(s, "3-pole LC Butterworth, f3dB = 1 kHz, 1 kΩ terminations: maximally flat, then -60 dB/decade\n"
            "compared with three buffered RC sections at 1.96 kHz each (same f3dB): soft knee, less attenuation",
         (17.78, 71.12))
    return s


def sk_lp(s, x, y, r1, r2, c1, c2, ref="U1", val="", refs=("R1", "R2", "C1", "C2"), vp="+5V", vn="GND"):
    """Unity-gain Sallen-Key lowpass, input at (x, y); op-amp '+' at (x + 25.4, y). Returns output point."""
    ra = Rh(s, refs[0], r1, x, y)
    rb = Rh(s, refs[1], r2, x + 10.16, y)
    s.wire(ra.pin("2"), rb.pin("1"))
    xp = x + 25.4
    cb = Cv(s, refs[3], c2, x + 20.32, y, ref_at=(x + 19.3, y + 6.6), val_at=(x + 19.3, y + 8.9), justify="right")
    s.wire(rb.pin("2"), (xp, y)); s.gnd(cb.pin("2"))
    u, o = follower(s, ref, val, xp, y, vp=vp, vn=vn)
    ca = Ch(s, refs[2], c1, x + 15.24, y - 12.7)
    s.wire((x + 8.89, y), (x + 8.89, y - 12.7), ca.pin("1"))
    s.wire(ca.pin("2"), (xp + 20.32, y - 12.7), (xp + 20.32, y + 2.54))
    s.dot((x + 8.89, y), (x + 20.32, y))
    return o


def sk_sheet(name, title, vals, notes, src="1V step", srclib="Simulation_SPICE:VPULSE", val=""):
    s = kisch.Schematic(name, title)
    v = Vsrc(s, "V1", src, 20.32, 45.72, lib=srclib)
    s.wire(v.pin("1"), (20.32, 40.64), (25.4, 40.64))
    o = sk_lp(s, 25.4, 40.64, *vals, val=val)
    s.label("VOUT", o)
    note(s, notes, (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q6.6
def q6():
    s = kisch.Schematic("q6_6", "Q6.6 gyrator inductor")
    v = Vsrc(s, "V1", "sweep", 20.32, 45.72, lib="Simulation_SPICE:VSIN")
    rs = Rh(s, "R1", "10k", 25.4, 40.64)
    s.wire(v.pin("1"), (20.32, 40.64), rs.pin("1"))
    cp = Cv(s, "C1", "100nF", 38.1, 40.64)
    s.wire(rs.pin("2"), (48.26, 40.64)); s.gnd(cp.pin("2"))
    cg = Ch(s, "C2", "10nF", 48.26, 40.64)
    rg = Rv(s, "R2", "100k", 60.96, 40.64, ref_at=(59.4, 43.9), val_at=(59.4, 46.2), justify="right")
    s.wire(cg.pin("2"), (66.04, 40.64)); s.gnd(rg.pin("2"))
    u, o = follower(s, "U1", "", 66.04, 40.64, vp="+12V", vn="-12V", out_len=5.08)
    rl = Rh(s, "R3", "100Ω (RL)", o[0], 33.02 - 2.54)
    s.wire(o, (o[0], 30.48)); s.wire(rl.pin("2"), (o[0] + 10.16, 22.86), (43.18, 22.86), (43.18, 40.64))
    s.dot((38.1, 40.64), (43.18, 40.64), (60.96, 40.64));
    note(s, "C2, R2, U1 and R3 form a grounded inductor: Zin ≈ R3 + jω·R3·R2·C2 = 100 Ω + jω·0.1 H\n"
            "with C1 (100 nF) it resonates at 1.59 kHz, like a real 0.1 H coil with 100 Ω winding resistance",
         (17.78, 81.28))
    return s


def q7():
    return sk_sheet("q6_7", "Q6.7 filter before an overcurrent trip", ("10k", "10k", "see note", "see note"),
                    "VIN = 0.1 V/A current reading, 9.5 A step; comparator trips at 1.0 V (10 A)\n"
                    "Bessel: f0 1274 Hz, Q 0.577;  Butterworth: 1000 Hz, Q 0.707;  Chebyshev 1 dB: 1050 Hz, Q 0.957\n"
                    "C1 = 2Q/(ω0·R), C2 = 1/(2Q·ω0·R)", src="0->0.95V step")


def q8():
    return sk_sheet("q6_8", "Q6.8 Sallen-Key stopband feedthrough", ("10k", "10k", "22.5nF", "11.3nF"),
                    "at high frequency C1 shorts the middle node to the op-amp output: the input current\n"
                    "flows into the op-amp's output impedance (rising with frequency) and appears at VOUT",
                    src="sweep", srclib="Simulation_SPICE:VSIN", val="GBW 1MHz")


def q9():
    return sk_sheet("q6_9", "Q6.9 Q from the step response", ("10k", "10k", "63.7nF", "3.98nF"),
                    "unity-gain Sallen-Key with f0 = 1 kHz, Q = 2 (C1/C2 = 4Q² = 16)\n"
                    "step it, read overshoot (-> ζ, Q) and ring period (-> fd, f0) off the scope")


def q10():
    s = kisch.Schematic("q6_10", "Q6.10 NIC across a tank")
    l = Lv(s, "L1", "10mH", 22.86, 40.64); c = Cv(s, "C1", "25.3nF", 33.02, 40.64); r = Rv(s, "R1", "10k", 48.26, 40.64, ref_at=(46.7, 46.0), val_at=(46.7, 48.3), justify="right")
    s.wire((22.86, 40.64), (60.96, 40.64)); s.gnd(l.pin("2")); s.gnd(c.pin("2")); s.gnd(r.pin("2"))
    u, o, n, rg = noninv(s, "U1", "", 60.96, 40.64, "R3", "10k", "R4", "10k", vp="+10V", vn="-10V", out_len=5.08)
    rn = Rh(s, "R2", "12k / 9k", 63.5, 25.4)
    s.wire((55.88, 40.64), (55.88, 25.4), rn.pin("1")); s.wire(rn.pin("2"), (o[0], 25.4), o)
    s.dot((33.02, 40.64), (48.26, 40.64), (55.88, 40.64))
    note(s, "R1 = tank loss. U1 has gain +2 (R3 = R4), so R2 carries current OUT of the tank node: Zin = -R2\n"
            "-12 kΩ ∥ 10 kΩ = +60 kΩ (Q 16 -> 95)\n"
            "-9 kΩ ∥ 10 kΩ = -90 kΩ: the tank oscillates",
         (17.78, 86.36))
    return s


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
