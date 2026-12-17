"""Generate the KiCad schematics for part 5 ("Circuit Diagram") of the Chapter 13 questions.

    python schematics/make_schematics_ch13.py          # all
    python schematics/make_schematics_ch13.py 2 9      # only Q13.2 and Q13.9

Writes schematics/kicad/q13_N.kicad_sch (open in KiCad 10) and the cropped
SVG render diagrams/schematics/q13_N.svg used by the book.  Each sheet is run
through KiCad ERC; unconnected pins are reported.
"""
import sys
from pathlib import Path

import kisch

HERE = Path(__file__).resolve().parent
KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)   # dark blue note colour (r, g, b)
CH = 13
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


# ---------------------------------------------------------------------------- Q13.1
def q1():
    s = kisch.Schematic("q13_1", "Q13.1 12-bit ADC quantization")
    v = s.part("Simulation_SPICE:VSIN", "V1", "0-3.3V sine", (25.4, 55.88))
    r1 = hres(s, "R1", "50Ω", 45.72, 48.26)
    u = s.part("Analog_ADC:MCP3201", "U1", "MCP3201 12-bit", (71.12, 50.8), ref_at=(76.2, 59.69), val_at=(76.2, 62.23))
    s.wire(v.pin("1"), (25.4, 48.26), r1.pin("1")); s.wire(r1.pin("2"), u.pin("IN+"))
    s.wire(u.pin("IN-"), (55.88, 53.34), (55.88, 66.04)); s.gnd((55.88, 66.04))
    s.wire(v.pin("2"), (25.4, 66.04)); s.gnd((25.4, 66.04))
    s.wire(u.pin("Vss"), (68.58, 66.04)); s.gnd((68.58, 66.04))
    s.wire(u.pin("Vref"), (68.58, 38.1), (73.66, 38.1), u.pin("Vdd")); s.wire((71.12, 38.1), (71.12, 35.56))
    pwr(s, "+3V3", (71.12, 35.56)); s.dot((71.12, 38.1))
    for pin, lab in (("~{CS}/SHDN", "~{CS}"), ("Dout", "DOUT"), ("CLK", "SCLK")):
        p = u.pin(pin); s.wire(p, (p[0] + 7.62, p[1])); s.label(lab, (p[0] + 7.62, p[1]))
    note(s, "1 LSB = V_ref / 2^N = 3.3 V / 4096 = 806 µV;  code = round(V_in / LSB)\n"
            "quantization error is uniform within ±½ LSB: rms = LSB/√12 = 233 µV\n"
            "ideal SQNR = 6.02 N + 1.76 dB = 74.0 dB for a full-scale sine", (17.78, 78.74))
    return s


# ---------------------------------------------------------------------------- Q13.2
def q2():
    s = kisch.Schematic("q13_2", "Q13.2 binary-weighted DAC")
    v = s.part("Simulation_SPICE:VDC", "V1", "-2.56V ref", (10.16, 60.96), ref_at=(1.27, 59.69), val_at=(1.27, 62.23), justify="right")
    s.wire(v.pin("1"), (10.16, 27.94), (17.78, 27.94), (17.78, 83.82))
    s.wire(v.pin("2"), (10.16, 91.44)); s.gnd((10.16, 91.44))
    vals = ["1.01k (MSB, +1 %)", "2k", "4k", "8k", "16k", "32k", "64k", "128k (LSB)"]
    for i in range(8):
        y = 30.48 + 7.62 * i
        b = 7 - i
        r = hres(s, f"R{b + 1}", vals[i], 35.56, y, ref_at=(35.56, y - 2.2), val_at=(35.56, y + 2.6))
        sw = s.part("Switch:SW_SPST", f"S{b + 1}", "", (50.8, y), ref_at=(50.8, y - 2.6), hide_val=True, justify="")
        s.wire((17.78, y), r.pin("1")); s.wire(r.pin("2"), sw.pin("1")); s.wire(sw.pin("2"), (63.5, y))
        s.text(f"D{b}", (56.5, y - 1.0), size=1.0)
        if i < 7:
            s.dot((17.78, y))
    s.wire((63.5, 30.48), (63.5, 81.28))
    for i in range(1, 8):
        s.dot((63.5, 30.48 + 7.62 * i))
    u = s.part("Simulation_SPICE:OPAMP", "U1", "OPAMP", (78.74, 58.42), ref_at=(83.82, 52.07), val_at=(83.82, 64.77))
    # '-' input is at y = 60.96, '+' at 55.88
    s.wire((63.5, 60.96), u.pin("-"))
    s.wire(u.pin("+"), (68.58, 55.88), (68.58, 50.8)); gnd_up(s, (68.58, 50.8))
    s.wire(u.pin("V+"), (76.2, 48.26)); pwr(s, "+5V", (76.2, 48.26))
    s.wire(u.pin("V-"), (76.2, 68.58)); pwr(s, "-5V", (76.2, 68.58), rot=180)
    rf = hres(s, "R9", "500Ω", 77.47, 88.9)
    s.wire((63.5, 81.28), (63.5, 88.9), rf.pin("1")); s.wire(rf.pin("2"), (93.98, 88.9), (93.98, 58.42))
    s.wire(u.pin(""), (101.6, 58.42)); s.label("VOUT", (101.6, 58.42))
    s.dot((63.5, 81.28), (93.98, 58.42))
    note(s, "each closed switch adds V_ref/R_k into the virtual ground: V_OUT = 2.56 V × R9 × Σ D_k / R_k\n"
            "ideal LSB = 10 mV; the MSB resistor is 1 % high, so code 128 gives 1.267 V < code 127 (1.270 V)",
         (5.08, 101.6))
    return s


# ---------------------------------------------------------------------------- Q13.3
def q3():
    s = kisch.Schematic("q13_3", "Q13.3 battery monitor reference")
    bt = s.part("Device:Battery_Cell", "BT1", "Li-ion 3.0-4.2V", (17.78, 58.42), ref_at=(15.24, 55.88), val_at=(15.24, 58.42), justify="right")
    ldo = s.part("Regulator_Linear:AP2112K-3.3", "U1", "AP2112K-3.3 LDO", (40.64, 43.18), ref_at=(40.64, 34.29), val_at=(40.64, 36.83), justify="")
    s.wire(bt.pin("+"), (17.78, 40.64), ldo.pin("VIN"))
    s.wire(ldo.pin("EN"), (27.94, 43.18), (27.94, 40.64)); s.dot((27.94, 40.64))
    s.wire(ldo.pin("GND"), (40.64, 53.34)); s.gnd((40.64, 53.34))
    s.wire(ldo.pin("VOUT"), (93.98, 40.64)); s.label("VDD_3V3", (53.34, 40.64))
    s.wire(bt.pin("-"), (17.78, 83.82)); s.gnd((17.78, 83.82))
    r1 = s.part("Device:R", "R1", "100k", (27.94, 58.42)); r2 = s.part("Device:R", "R2", "100k", (27.94, 73.66))
    c1 = s.part("Device:C", "C1", "100nF", (40.64, 73.66))
    s.wire((17.78, 50.8), (27.94, 50.8), r1.pin("1")); s.dot((17.78, 50.8))
    s.wire(r1.pin("2"), r2.pin("1")); s.wire(r2.pin("2"), (27.94, 83.82)); s.gnd((27.94, 83.82))
    s.wire((27.94, 66.04), (40.64, 66.04), c1.pin("1")); s.wire(c1.pin("2"), (40.64, 83.82)); s.gnd((40.64, 83.82))
    s.wire((40.64, 66.04), (58.42, 66.04)); s.dot((27.94, 66.04), (40.64, 66.04))
    u = s.part("Analog_ADC:MCP3201", "U2", "12-bit ADC", (71.12, 68.58), ref_at=(76.2, 77.47), val_at=(76.2, 80.01))
    s.wire(u.pin("IN-"), (55.88, 71.12), (55.88, 83.82)); s.gnd((55.88, 83.82))
    s.wire(u.pin("Vss"), (68.58, 83.82)); s.gnd((68.58, 83.82))
    s.wire(u.pin("Vdd"), (73.66, 55.88), (81.28, 55.88)); s.label("VDD_3V3", (81.28, 55.88))
    for pin, lab in (("~{CS}/SHDN", "~{CS}"), ("Dout", "DOUT"), ("CLK", "SCLK")):
        p = u.pin(pin); s.wire(p, (p[0] + 5.08, p[1])); s.label(lab, (p[0] + 5.08, p[1]))
    jp = s.part("Jumper:SolderJumper_2_Bridged", "JP1", "Vref = VDD", (68.58, 45.72), rot=90, ref_at=(60.96, 43.18), val_at=(58.42, 46.99))
    s.wire(u.pin("Vref"), jp.pin("1")); s.wire(jp.pin("2"), (68.58, 40.64)); s.dot((68.58, 40.64))
    ref = s.part("Reference_Voltage:REF3025", "U3", "REF3025 2.5V", (96.52, 55.88), ref_at=(101.6, 49.53), val_at=(101.6, 52.07))
    s.wire((93.98, 40.64), ref.pin("IN"))
    s.wire(ref.pin("GND"), (93.98, 68.58)); s.gnd((93.98, 68.58))
    s.wire(ref.pin("OUT"), (111.76, 55.88)); s.label("VREF_2V5", (111.76, 55.88))
    note(s, "as drawn (bad): JP1 ties Vref to VDD.  The LDO drops out below V_bat ≈ 3.5 V, the reference\n"
            "falls with the battery and the reading sticks at ≈ 3.5 V (3.54 V read at 3.0 V)\n"
            "fix: open JP1 and feed Vref from VREF_2V5, or measure an internal bandgap channel", (10.16, 96.52))
    return s


# ---------------------------------------------------------------------------- Q13.4
def q4():
    s = kisch.Schematic("q13_4", "Q13.4 shared ground return")
    vs = s.part("Simulation_SPICE:VDC", "V1", "sensor 1.000V", (25.4, 50.8), ref_at=(16.51, 49.53), val_at=(16.51, 52.07), justify="right")
    rf = hres(s, "R1", "100Ω", 45.72, 40.64)
    cf = s.part("Device:C", "C1", "1nF", (55.88, 48.26))
    s.wire(vs.pin("1"), (25.4, 40.64), rf.pin("1")); s.wire(rf.pin("2"), (68.58, 40.64)); s.wire((55.88, 40.64), cf.pin("1"))
    s.wire(cf.pin("2"), (55.88, 58.42)); s.gnd((55.88, 58.42)); s.dot((55.88, 40.64))
    s.label("ADC_IN", (68.58, 40.64))
    rg = s.part("Device:R", "R2", "20mΩ trace", (25.4, 68.58), ref_at=(27.94, 67.31), val_at=(27.94, 69.85))
    lg = s.part("Device:L", "L1", "5nH trace", (25.4, 80.01), ref_at=(27.94, 78.74), val_at=(27.94, 81.28))
    s.wire(vs.pin("2"), (25.4, 58.42), rg.pin("1")); s.wire(rg.pin("2"), lg.pin("1"))
    s.wire(lg.pin("2"), (25.4, 91.44)); s.gnd((25.4, 91.44))
    s.label("SENSOR_GND", (12.7, 58.42))
    ip = s.part("Simulation_SPICE:IPULSE", "I1", "digital return 0-150mA, 7.3MHz", (10.16, 68.58), ref_at=(1.27, 67.31), val_at=(1.27, 69.85), justify="right")
    s.wire(ip.pin("1"), (10.16, 58.42), (25.4, 58.42)); s.dot((25.4, 58.42))
    s.wire(ip.pin("2"), (10.16, 91.44)); s.gnd((10.16, 91.44))
    note(s, "the ADC measures ADC_IN against its own GND; SENSOR_GND is lifted by\n"
            "I × 20 mΩ (≈ 2 LSB offset) plus L·di/dt spikes (±0.4 V) that the 1 nF only partly filters\n"
            "fix: return the sensor ground on its own trace to the ADC ground (star / Kelvin)", (5.08, 104.14))
    return s


# ---------------------------------------------------------------------------- Q13.5
def q5():
    s = kisch.Schematic("q13_5", "Q13.5 bipolar ADC codes")
    v = s.part("Simulation_SPICE:VSIN", "V1", "±2V 50Hz", (20.32, 55.88), ref_at=(11.43, 54.61), val_at=(11.43, 57.15), justify="right")
    r1 = hres(s, "R1", "1k", 35.56, 48.26)
    c1 = s.part("Device:C", "C1", "10nF", (45.72, 55.88))
    u = s.part("Analog_ADC:AD7321", "U1", "AD7321 ±2.5V, 2s-compl.", (71.12, 55.88), ref_at=(81.28, 34.29), val_at=(81.28, 36.83))
    s.wire(v.pin("1"), (20.32, 48.26), r1.pin("1")); s.wire(r1.pin("2"), (55.88, 48.26), (55.88, 55.88), u.pin("V_{IN}0"))
    s.wire((45.72, 48.26), c1.pin("1")); s.dot((45.72, 48.26))
    s.wire(c1.pin("2"), (45.72, 66.04)); s.gnd((45.72, 66.04))
    s.wire(v.pin("2"), (20.32, 66.04)); s.gnd((20.32, 66.04))
    s.wire(u.pin("V_{IN}1"), (55.88, 58.42), (55.88, 66.04)); s.gnd((55.88, 66.04))
    cr = s.part("Device:C", "C2", "680nF", (50.8, 38.1))
    s.wire(u.pin("REF_{IN/OUT}"), (50.8, 48.26 - 0.0))
    s.wire((50.8, 48.26), cr.pin("2"))
    s.wire(cr.pin("1"), (50.8, 30.48)); gnd_up(s, (50.8, 30.48))
    for pin in ("AGND", "DGND", "13"):
        p = u.pin(pin); s.wire(p, (p[0], 81.28))
    s.wire((68.58, 81.28), (76.2, 81.28)); s.gnd((76.2, 81.28))
    p = u.pin("V_{SS}"); s.wire(p, (p[0], 76.2), (60.96, 76.2), (60.96, 78.74)); pwr(s, "-12V", (60.96, 78.74), rot=180)
    p = u.pin("V_{DD}"); s.wire(p, (p[0], 33.02)); pwr(s, "+12V", (p[0], 33.02))
    p = u.pin("V_{CC}"); s.wire(p, (p[0], 33.02)); pwr(s, "+5V", (p[0], 33.02))
    p = u.pin("V_{DRIVE}"); s.wire(p, (88.9, p[1]), (88.9, 43.18)); pwr(s, "+3V3", (88.9, 43.18))
    for pin, lab in (("~{CS}", "~{CS}"), ("DIN", "DIN"), ("DOUT", "DOUT"), ("SCLK", "SCLK")):
        p = u.pin(pin); s.wire(p, (p[0] + 10.16, p[1])); s.label(lab, (p[0] + 10.16, p[1]))
    note(s, "result is 2s complement: 0 V → 0x000, -1 LSB → 0xFFF (12-bit field)\n"
            "read into an unsigned variable, -0.15 V becomes +4.85 V;  sign-extend bit 11:\n"
            "value = raw - 4096 × (raw ≥ 2048)    (offset binary would instead put 0 V at 0x800)", (5.08, 96.52))
    return s


BUILD.update({1: q1, 2: q2, 3: q3, 4: q4, 5: q5})


# ---------------------------------------------------------------------------- Q13.6
def ladder(s, nb, x0, dx, y, r, r2, src_val, top_ref=1):
    """Voltage-mode R-2R ladder: nodes at (x0 + k*dx, y); each node has a 2R leg down to a bit source."""
    xs = [x0 + k * dx for k in range(nb)]
    rt = s.part("Device:R", f"R{top_ref}", r2, (x0 - 10.16, y + 7.62))
    s.wire((xs[0], y), (x0 - 10.16, y), rt.pin("1")); s.wire(rt.pin("2"), (x0 - 10.16, y + 15.24)); s.gnd((x0 - 10.16, y + 15.24))
    n = top_ref + 1
    for k, x in enumerate(xs):
        rl = s.part("Device:R", f"R{n}", r2, (x, y + 12.7)); n += 1
        v = s.part("Simulation_SPICE:VPULSE", f"V{k + 1}", src_val(k), (x, y + 27.94), ref_at=(x + 2.54, y + 26.67),
                   val_at=(x + 2.54, y + 29.21))
        s.wire((x, y), rl.pin("1")); s.wire(rl.pin("2"), v.pin("1")); s.wire(v.pin("2"), (x, y + 35.56)); s.gnd((x, y + 35.56))
        if k < nb - 1:
            rs = hres(s, f"R{n}", r, x + dx / 2, y, ref_at=(x + dx / 2, y - 2.6), val_at=(x + dx / 2, y + 2.8)); n += 1
            s.wire((x, y), rs.pin("1")); s.wire(rs.pin("2"), (x + dx, y))
        s.dot((x, y))
    return xs


def q6():
    s = kisch.Schematic("q13_6", "Q13.6 4-bit R-2R ladder")
    xs = ladder(s, 4, 38.1, 17.78, 45.72, "10k", "20k", lambda k: f"D{k} 0/3.2V" + (" (MSB)" if k == 3 else ""))
    xo = xs[-1]
    s.wire((xo, 45.72), (106.68, 45.72)); s.label("VOUT", (106.68, 45.72))
    rl = s.part("Device:R", "R9", "10k test load", (99.06, 53.34))
    s.wire((99.06, 45.72), rl.pin("1")); s.wire(rl.pin("2"), (99.06, 60.96)); s.gnd((99.06, 60.96)); s.dot((99.06, 45.72))
    note(s, "every node sees 2R to the left and 2R below, so each bit's share halves at each node:\n"
            "V_OUT = V_ref × code / 16 = 0.2 V per code (R_out = R = 10 k for every code)\n"
            "with the 10 k test load the output is exactly half: 1.500 V instead of 3.000 V at code 15", (17.78, 93.98))
    return s


# ---------------------------------------------------------------------------- Q13.7
def q7():
    s = kisch.Schematic("q13_7", "Q13.7 PWM DAC filter")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "MCU PWM 3.3V 31.25kHz", (17.78, 55.88), ref_at=(15.24, 54.61), val_at=(15.24, 57.15), justify="right")
    ro = hres(s, "R1", "25Ω pin", 30.48, 45.72)
    r2 = hres(s, "R2", "10k", 45.72, 45.72); c1 = s.part("Device:C", "C1", "33nF", (55.88, 53.34))
    r3 = hres(s, "R3", "10k", 66.04, 45.72); c2 = s.part("Device:C", "C2", "33nF", (76.2, 53.34))
    s.wire(v.pin("1"), (17.78, 45.72), ro.pin("1")); s.wire(ro.pin("2"), r2.pin("1")); s.wire(r2.pin("2"), r3.pin("1"))
    s.wire((55.88, 45.72), c1.pin("1")); s.wire(r3.pin("2"), (91.44, 45.72)); s.wire((76.2, 45.72), c2.pin("1"))
    s.dot((55.88, 45.72), (76.2, 45.72))
    for c in (c1, c2):
        s.wire(c.pin("2"), (c.pin("2")[0], 63.5)); s.gnd((c.pin("2")[0], 63.5))
    s.wire(v.pin("2"), (17.78, 63.5)); s.gnd((17.78, 63.5))
    s.label("DAC_OUT", (91.44, 45.72))
    note(s, "10-bit PWM from a 32 MHz timer: 31.25 kHz, 1 LSB = 3.2 mV; output = duty × 3.3 V\n"
            "two poles (as drawn): 0.73 mV p-p ripple, settles in 6.5 ms\n"
            "one pole 10 k + 100 nF: 19.7 mV p-p, 7.7 ms;  10 k + 1 µF: 2.1 mV p-p but needs ~70 ms", (8.89, 76.2))
    return s


# ---------------------------------------------------------------------------- Q13.8
def q8():
    s = kisch.Schematic("q13_8", "Q13.8 parallel DAC glitch")
    u = s.part("Analog_DAC:DAC0808_DIP", "U1", "DAC0808 8-bit", (60.96, 60.96), ref_at=(50.8, 80.01), val_at=(50.8, 82.55), justify="right")
    for i, a in enumerate(["A1", "A2", "A3", "A4", "A5", "A6", "A7", "A8"]):
        p = u.pin(a); s.wire(p, (p[0] - 12.7, p[1])); s.label(f"D{7 - i}", (p[0] - 12.7, p[1]), angle=180, justify="right bottom")
    p = u.pin("VCC"); s.wire(p, (60.96, 43.18)); pwr(s, "+5V", (60.96, 43.18))
    s.wire(u.pin("GND"), (60.96, 81.28)); s.gnd((60.96, 81.28))
    s.wire(u.pin("VEE"), (63.5, 76.2), (78.74, 76.2), (78.74, 81.28)); pwr(s, "-5V", (78.74, 81.28), rot=180)
    cc = s.part("Device:C", "C1", "100pF", (78.74, 69.85))
    s.wire(u.pin("COMPEN"), (78.74, 63.5), cc.pin("1")); s.wire(cc.pin("2"), (78.74, 76.2)); s.dot((78.74, 76.2))
    r1 = hres(s, "R1", "5k", 81.28, 45.72); r2 = hres(s, "R2", "5k", 81.28, 53.34, ref_at=(81.28, 50.8), val_at=(87.63, 50.8))
    s.wire(u.pin("VREF+"), (74.93, 50.8), (74.93, 45.72), r1.pin("1")); s.wire(r1.pin("2"), (88.9, 45.72)); pwr(s, "+5V", (88.9, 45.72))
    s.wire(u.pin("VREF-"), r2.pin("1")); s.wire(r2.pin("2"), (93.98, 53.34)); s.gnd((93.98, 53.34))
    s.wire(u.pin("I0"), (99.06, 58.42)); s.label("IOUT", (99.06, 58.42))
    note(s, "D7 (MSB) arrives 8 ns after D6..D0 (longer trace / different buffer):\n"
            "on 127 → 128 the DAC briefly sees code 0 and the output dives to 0.3 V (≈ 10 V·ns glitch)\n"
            "fix: a DAC with an input latch (all bits update on one edge), matched trace lengths,\n"
            "or a deglitching track-and-hold / RC on the output", (25.4, 96.52))
    return s


# ---------------------------------------------------------------------------- Q13.9
def q9():
    s = kisch.Schematic("q13_9", "Q13.9 DAC buffer capacitive load")
    d = s.part("Analog_DAC:MCP4921", "U1", "MCP4921", (38.1, 55.88), ref_at=(43.18, 68.58), val_at=(43.18, 71.12))
    for pin, lab in (("~{CS}", "~{CS}"), ("SCK", "SCK"), ("SDI", "SDI"), ("~{LDAC}", "~{LDAC}")):
        p = d.pin(pin); s.wire(p, (p[0] - 7.62, p[1])); s.label(lab, (p[0] - 7.62, p[1]), angle=180, justify="right bottom")
    s.wire(d.pin("Vdd"), (38.1, 40.64), (43.18, 40.64)); s.wire(d.pin("Vref"), (43.18, 40.64)); s.wire((40.64, 40.64), (40.64, 38.1))
    pwr(s, "+5V", (40.64, 38.1)); s.dot((40.64, 40.64))
    s.wire(d.pin("Vss"), (38.1, 71.12)); s.gnd((38.1, 71.12))
    u = s.part("Amplifier_Operational:MCP6001-OT", "U2", "MCP6001 (1 MHz)", (76.2, 58.42), ref_at=(81.28, 50.8), val_at=(81.28, 66.04))
    s.wire(d.pin("Vout"), (66.04, 55.88), u.pin("+"))
    s.wire(u.pin("-"), (66.04, 60.96), (66.04, 68.58), (86.36, 68.58), (86.36, 58.42)); s.dot((86.36, 58.42))
    s.wire(u.pin("V+"), (73.66, 48.26)); pwr(s, "+5V", (73.66, 48.26))
    s.wire(u.pin("V-"), (73.66, 71.12)); s.gnd((73.66, 71.12))
    ri = hres(s, "R1", "47Ω Riso", 93.98, 58.42)
    cl = s.part("Device:C", "C1", "10nF cable/load", (104.14, 66.04))
    s.wire(u.pin(""), ri.pin("1")); s.wire(ri.pin("2"), (114.3, 58.42)); s.wire((104.14, 58.42), cl.pin("1"))
    s.wire(cl.pin("2"), (104.14, 73.66)); s.gnd((104.14, 73.66)); s.dot((104.14, 58.42))
    s.label("AOUT", (114.3, 58.42))
    note(s, "without R1 the 10 nF sits on the op-amp output: R_out × C_L adds a pole inside the loop\n"
            "→ 40 % overshoot and 6.6 µs of ringing; with 47 Ω outside the loop: 1.5 % and 3.2 µs", (25.4, 86.36))
    return s


# ---------------------------------------------------------------------------- Q13.10
def q10():
    s = kisch.Schematic("q13_10", "Q13.10 multiplying DAC")
    y = 40.64; x0 = 40.64; dx = 15.24; xs = [x0 + k * dx for k in range(4)]
    rt = s.part("Device:R", "R1", "20k", (x0 - 10.16, y + 7.62))
    s.wire((xs[0], y), (x0 - 10.16, y), rt.pin("1")); s.wire(rt.pin("2"), (x0 - 10.16, 55.88)); s.gnd((x0 - 10.16, 55.88))
    n = 2
    for k, x in enumerate(xs):
        rl = s.part("Device:R", f"R{n}", "20k", (x, 46.99)); n += 1
        sw = s.part("Switch:SW_SPDT", f"S{k + 1}", f"D{k}", (x, 58.42), rot=270, ref_at=(x + 5.5, 55.88), val_at=(x + 5.5, 58.42))
        s.wire((x, y), rl.pin("1")); s.wire(rl.pin("2"), sw.pin("B"))
        s.wire(sw.pin("A"), (x + 2.54, 68.58)); s.wire(sw.pin("C"), (x - 2.54, 73.66))
        s.dot((x, y))
        if k < 3:
            rs = hres(s, f"R{n}", "10k", x + dx / 2, y, ref_at=(x + dx / 2, y - 2.6), val_at=(x + dx / 2, y + 2.8)); n += 1
            s.wire((x, y), rs.pin("1")); s.wire(rs.pin("2"), (x + dx, y))
    s.wire((xs[0] - 2.54, 73.66), (xs[3] - 2.54, 73.66)); s.wire((xs[0] - 2.54, 73.66), (xs[0] - 2.54, 78.74)); s.gnd((xs[0] - 2.54, 78.74))
    for x in xs[1:3]:
        s.dot((x - 2.54, 73.66))
    s.dot((xs[0] - 2.54, 73.66))
    v = s.part("Simulation_SPICE:VSIN", "V1", "signal 1V", (111.76, 50.8), ref_at=(114.3, 44.45), val_at=(114.3, 46.99))
    s.wire((xs[3], y), (111.76, y), v.pin("1")); s.wire(v.pin("2"), (111.76, 58.42)); s.gnd((111.76, 58.42))
    cs = s.part("Device:C", "C1", "3pF stray", (99.06, 55.88), ref_at=(101.6, 54.61), val_at=(101.6, 57.15))
    s.wire((99.06, y), cs.pin("1")); s.wire(cs.pin("2"), (99.06, 68.58)); s.dot((99.06, y), (99.06, 68.58))
    u = s.part("Amplifier_Operational:MCP6001-OT", "U1", "op-amp", (132.08, 66.04), ref_at=(137.16, 58.42), val_at=(137.16, 73.66))
    s.wire((xs[0] + 2.54, 68.58), u.pin("-"))
    for x in xs[1:]:
        s.dot((x + 2.54, 68.58))
    s.wire(u.pin("+"), (121.92, 63.5), (121.92, 60.96)); gnd_up(s, (121.92, 60.96))
    s.wire(u.pin("V+"), (129.54, 55.88)); pwr(s, "+5V", (129.54, 55.88))
    s.wire(u.pin("V-"), (129.54, 76.2)); pwr(s, "-5V", (129.54, 76.2), rot=180)
    rf = hres(s, "R9", "10k Rf", 132.08, 86.36)
    s.wire((119.38, 68.58), (119.38, 86.36), rf.pin("1")); s.wire(rf.pin("2"), (142.24, 86.36), (142.24, 66.04)); s.dot((119.38, 68.58))
    s.wire(u.pin(""), (149.86, 66.04)); s.label("VOUT", (149.86, 66.04)); s.dot((142.24, 66.04))
    note(s, "the 'reference' is the signal: V_OUT = -V_in × code/16 (gain 0.938, 0.500, 0.125 for codes 15, 8, 2)\n"
            "each SPDT switch steers its leg to IOUT (virtual ground) or GND, so the ladder load never changes\n"
            "code 0 is not silent: 3 pF stray into the 10 k feedback leaks a 100 kHz signal", (17.78, 99.06))
    return s


BUILD.update({6: q6, 7: q7, 8: q8, 9: q9, 10: q10})


# ---------------------------------------------------------------------------- Q13.11
def q11():
    s = kisch.Schematic("q13_11", "Q13.11 bipolar output from a unipolar DAC")
    d = s.part("Analog_DAC:MCP4921", "U1", "MCP4921 0-5V", (33.02, 55.88), ref_at=(38.1, 68.58), val_at=(38.1, 71.12))
    for pin, lab in (("~{CS}", "~{CS}"), ("SCK", "SCK"), ("SDI", "SDI"), ("~{LDAC}", "~{LDAC}")):
        p = d.pin(pin); s.wire(p, (p[0] - 7.62, p[1])); s.label(lab, (p[0] - 7.62, p[1]), angle=180, justify="right bottom")
    s.wire(d.pin("Vdd"), (33.02, 40.64), (38.1, 40.64)); s.wire(d.pin("Vref"), (38.1, 40.64)); s.wire((38.1, 40.64), (48.26, 40.64))
    s.label("VREF_5V", (48.26, 40.64)); s.dot((38.1, 40.64))
    s.wire(d.pin("Vss"), (33.02, 71.12)); s.gnd((33.02, 71.12))
    u = s.part("Amplifier_Operational:MCP6001-OT", "U2", "op-amp ±12V", (76.2, 58.42), ref_at=(81.28, 50.8), val_at=(81.28, 66.04))
    s.wire(d.pin("Vout"), (60.96, 55.88), u.pin("+"))
    r1 = hres(s, "R1", "10k 0.1%", 60.96, 76.2); r2 = hres(s, "R2", "10k 0.1%", 78.74, 76.2)
    s.wire(u.pin("-"), (66.04, 60.96), (66.04, 76.2)); s.wire(r1.pin("2"), r2.pin("1")); s.dot((66.04, 76.2))
    s.wire(r1.pin("1"), (50.8, 76.2)); s.label("VREF_5V", (50.8, 76.2), angle=180, justify="right bottom")
    s.wire(r2.pin("2"), (88.9, 76.2), (88.9, 58.42)); s.wire(u.pin(""), (96.52, 58.42)); s.label("VOUT_±5V", (96.52, 58.42)); s.dot((88.9, 58.42))
    s.wire(u.pin("V+"), (73.66, 48.26)); pwr(s, "+12V", (73.66, 48.26))
    pwr(s, "-12V", u.pin("V-"), rot=180)
    note(s, "V_OUT = V_DAC(1 + R2/R1) - V_ref·R2/R1 = 2 V_DAC - 5 V\n"
            "code 0 → -5 V, 2048 → 0 V, 4095 → +4.998 V\n"
            "use the same reference for the DAC and the offset so reference drift cancels at mid-scale\n"
            "R2 0.1 % high moves the 0 V point by 2.5 mV = 1 output LSB: buy a matched resistor pair", (17.78, 91.44))
    return s


# ---------------------------------------------------------------------------- Q13.12
def q12():
    s = kisch.Schematic("q13_12", "Q13.12 coil current driver")
    vd = s.part("Simulation_SPICE:VDC", "V1", "DAC 0-0.1V", (20.32, 53.34), ref_at=(11.43, 52.07), val_at=(11.43, 54.61), justify="right")
    u = s.part("Simulation_SPICE:OPAMP", "U1", "power op-amp ±15V", (50.8, 50.8), ref_at=(55.88, 41.91), val_at=(55.88, 59.69))
    s.wire(vd.pin("1"), (20.32, 48.26), u.pin("+")); s.wire(vd.pin("2"), (20.32, 60.96)); s.gnd((20.32, 60.96))
    s.wire(u.pin("V+"), (48.26, 40.64)); pwr(s, "+15V", (48.26, 40.64))
    s.wire(u.pin("V-"), (48.26, 60.96)); pwr(s, "-15V", (48.26, 60.96), rot=180)
    lc = s.part("Device:L", "L1", "coil 0.4H", (81.28, 58.42)); rc = s.part("Device:R", "R1", "coil 10Ω", (81.28, 71.12))
    rs = s.part("Device:R", "R2", "1Ω sense", (81.28, 86.36))
    s.wire(u.pin(""), (81.28, 50.8), lc.pin("1")); s.wire(lc.pin("2"), rc.pin("1")); s.wire(rc.pin("2"), rs.pin("1"))
    s.wire(rs.pin("2"), (81.28, 96.52)); s.gnd((81.28, 96.52))
    ri = hres(s, "R3", "1.5k", 60.96, 78.74)
    s.wire((81.28, 78.74), ri.pin("2")); s.wire(ri.pin("1"), (40.64, 78.74), (40.64, 53.34), u.pin("-")); s.dot((81.28, 78.74))
    rz = hres(s, "R4", "360k", 50.8, 30.48); cz = s.part("Device:C", "C1", "100nF", (63.5, 30.48), rot=90, ref_at=(63.5, 26.67), val_at=(63.5, 34.29))
    s.wire((40.64, 53.34), (40.64, 30.48), rz.pin("1")); s.wire(rz.pin("2"), cz.pin("1")); s.wire(cz.pin("2"), (71.12, 30.48), (71.12, 50.8))
    s.dot((40.64, 53.34), (71.12, 50.8))
    rl = s.part("Device:R", "R5", "1k", (93.98, 58.42)); cl = s.part("Device:C", "C2", "1nF", (93.98, 71.12))
    s.wire((81.28, 50.8), (93.98, 50.8), rl.pin("1")); s.wire(rl.pin("2"), cl.pin("1")); s.wire(cl.pin("2"), (93.98, 78.74)); s.gnd((93.98, 78.74))
    s.dot((81.28, 50.8))
    note(s, "I_coil = V_DAC / 1 Ω; the PI zero (R4·C1 = 36 ms) cancels the coil pole L/(R1 + R2) = 36 ms\n"
            "feedback straight from R2 (no R4, C1): 22 V p-p oscillation; with PI: 90 % in 4.0 ms, no ringing\n"
            "the step can't be faster than L·di/dt allows: (15 V - 1.1 V) / 0.4 H = 35 A/s", (12.7, 109.22))
    return s


# ---------------------------------------------------------------------------- Q13.13
def q13():
    s = kisch.Schematic("q13_13", "Q13.13 shared DAC reference")
    ref = s.part("Reference_Voltage:REF3025", "U1", "REF3025 2.5V", (25.4, 55.88), ref_at=(20.32, 49.53), val_at=(20.32, 52.07), justify="right")
    s.wire(ref.pin("IN"), (22.86, 43.18)); pwr(s, "+5V", (22.86, 43.18))
    s.wire(ref.pin("GND"), (22.86, 68.58)); s.gnd((22.86, 68.58))
    rt = hres(s, "R1", "1Ω trace", 43.18, 55.88); lt = s.part("Device:L", "L1", "15nH", (55.88, 55.88), rot=90, ref_at=(55.88, 52.07), val_at=(55.88, 59.69))
    s.wire(ref.pin("OUT"), rt.pin("1")); s.wire(rt.pin("2"), lt.pin("1")); s.wire(lt.pin("2"), (106.68, 55.88))
    s.label("REF_PIN", (66.04, 55.88))
    c1 = s.part("Device:C", "C1", "100nF", (71.12, 66.04)); c2 = s.part("Device:C_Polarized", "C2", "10µF", (81.28, 66.04))
    for c in (c1, c2):
        x = c.pin("1")[0]; s.wire((x, 55.88), c.pin("1")); s.wire(c.pin("2"), (x, 76.2)); s.gnd((x, 76.2)); s.dot((x, 55.88))
    s.box((66.04, 59.69), (86.36, 73.66), dashed=True)
    ra = s.part("Device:R_Variable", "R2", "ch A ladder (code)", (93.98, 66.04), ref_at=(96.52, 64.77), val_at=(96.52, 67.31))
    s.wire((93.98, 55.88), ra.pin("1")); s.wire(ra.pin("2"), (93.98, 76.2)); s.gnd((93.98, 76.2)); s.dot((93.98, 55.88))
    rb1 = s.part("Device:R", "R3", "10k", (106.68, 63.5)); rb2 = s.part("Device:R", "R4", "10k", (106.68, 78.74))
    s.wire((106.68, 55.88), rb1.pin("1")); s.wire(rb1.pin("2"), rb2.pin("1")); s.wire(rb2.pin("2"), (106.68, 86.36)); s.gnd((106.68, 86.36))
    s.wire((106.68, 71.12), (116.84, 71.12)); s.label("CH_B_OUT", (116.84, 71.12)); s.dot((106.68, 71.12))
    note(s, "channel A's reference current jumps 2 mA: the shared trace moves REF_PIN, so channel B (mid-scale)\n"
            "dips 3.5 LSB (L·di/dt) and stays 1.7 LSB low (2 mA × 1 Ω / 2);  with the dashed 100 nF + 10 µF\n"
            "the pin holds for µs, but the DC shift returns after ~1 Ω × 10 µF: route REF as a Kelvin pair / buffer it", (12.7, 99.06))
    return s


# ---------------------------------------------------------------------------- Q13.14
def q14():
    s = kisch.Schematic("q13_14", "Q13.14 nanoamp source with guard")
    vd = s.part("Simulation_SPICE:VDC", "V1", "DAC 0-1V", (20.32, 55.88), ref_at=(11.43, 54.61), val_at=(11.43, 57.15), justify="right")
    rh = hres(s, "R1", "1G", 33.02, 48.26)
    s.wire(vd.pin("1"), (20.32, 48.26), rh.pin("1")); s.wire(vd.pin("2"), (20.32, 63.5)); s.gnd((20.32, 63.5))
    j1 = s.part("Connector:Conn_Coaxial", "J1", "triax/coax 1nF", (63.5, 48.26), ref_at=(63.5, 41.91), val_at=(63.5, 44.45), justify="")
    s.wire(rh.pin("2"), j1.pin("In"))
    s.dot((45.72, 48.26))
    u = s.part("Amplifier_Operational:MCP6001-OT", "U1", "guard follower (fA bias)", (55.88, 66.04), ref_at=(60.96, 58.42), val_at=(60.96, 73.66))
    s.wire((45.72, 48.26), (45.72, 63.5), u.pin("+"))
    s.wire(u.pin("-"), (45.72, 68.58), (45.72, 76.2), (66.04, 76.2), (66.04, 66.04)); s.dot((66.04, 66.04))
    s.wire(u.pin(""), (66.04, 66.04)); s.wire((66.04, 66.04), (71.12, 66.04), (71.12, 58.42), (63.5, 58.42), j1.pin("Ext"))
    s.wire(u.pin("V+"), (53.34, 55.88)); pwr(s, "+5V", (53.34, 55.88))
    s.wire(u.pin("V-"), (53.34, 78.74)); pwr(s, "-5V", (53.34, 78.74), rot=180)
    s.label("GUARD", (66.04, 58.42))
    rd = s.part("Device:R", "R2", "DUT 100M (far end)", (86.36, 58.42))
    s.wire((50.8, 48.26), (50.8, 40.64), (86.36, 40.64), rd.pin("1")); s.dot((50.8, 48.26)); s.wire(rd.pin("2"), (86.36, 68.58)); s.gnd((86.36, 68.58))
    note(s, "the guard follower holds the cable shield at the signal voltage: the 1 nF cable and its 10 GΩ\n"
            "insulation see 0 V, so no current is diverted.  Shield at ground: τ = (1 G ∥ 100 M) × 1 nF ≈ 90 ms,\n"
            "1 % settling takes 397 ms and leakage leaves the current 1.1 % low;  guarded: 0.909 nA at once", (12.7, 93.98))
    return s


# ---------------------------------------------------------------------------- Q13.15
def q15():
    s = kisch.Schematic("q13_15", "Q13.15 DAC trims a regulator")
    vin = s.part("Simulation_SPICE:VDC", "V1", "5V", (17.78, 55.88), ref_at=(8.89, 54.61), val_at=(8.89, 57.15), justify="right")
    u = s.part("Regulator_Linear:TLV75801PDBV", "U1", "adj. LDO (V_FB = 0.8 V)", (40.64, 50.8), ref_at=(40.64, 41.91), val_at=(40.64, 44.45), justify="")
    s.wire(vin.pin("1"), (17.78, 48.26), u.pin("IN")); s.wire(u.pin("EN"), (30.48, 50.8), (30.48, 48.26)); s.dot((30.48, 48.26))
    s.wire(vin.pin("2"), (17.78, 63.5)); s.gnd((17.78, 63.5)); s.wire(u.pin("GND"), (40.64, 63.5)); s.gnd((40.64, 63.5))
    r1 = s.part("Device:R", "R1", "100k", (63.5, 58.42)); r2 = s.part("Device:R", "R2", "47k", (63.5, 73.66))
    s.wire(u.pin("OUT"), (63.5, 48.26), r1.pin("1")); s.wire(r1.pin("2"), r2.pin("1")); s.wire(r2.pin("2"), (63.5, 83.82)); s.gnd((63.5, 83.82))
    s.wire(u.pin("FB"), (50.8, 53.34), (50.8, 66.04), (63.5, 66.04)); s.dot((63.5, 66.04))
    r3 = hres(s, "R3", "200k", 76.2, 66.04)
    s.wire((63.5, 66.04), r3.pin("1")); s.wire(r3.pin("2"), (88.9, 66.04)); s.label("DAC_OUT", (88.9, 66.04))
    co = s.part("Device:C", "C1", "22µF", (78.74, 55.88))
    s.wire((63.5, 48.26), (99.06, 48.26)); s.wire((78.74, 48.26), co.pin("1")); s.wire(co.pin("2"), (78.74, 60.96), (83.82, 60.96)); s.gnd((83.82, 60.96))
    s.label("VOUT", (99.06, 48.26)); s.dot((63.5, 48.26), (78.74, 48.26))
    note(s, "V_OUT = 0.8 V (1 + R1/R2) + (0.8 V - V_DAC) R1/R3 = 2.50 V + (0.8 V - V_DAC)/2\n"
            "DAC 0 → 2.5 V gives 2.90 → 1.65 V (higher DAC = lower output);  2.20 V sets 1.80 V\n"
            "while the MCU boots the DAC sits at 0 V → the '1.8 V' rail comes up at 2.90 V: use a DAC that\n"
            "powers up at mid-scale/high-Z, or switch R3 in only after the code is written", (12.7, 96.52))
    return s


BUILD.update({11: q11, 12: q12, 13: q13, 14: q14, 15: q15})


# ---------------------------------------------------------------------------- T13.4 helper
def sample_hold(s, x, y, ref_n=1, clk_label="SAMPLE", cval="1nF"):
    """Input at (x, y): switch + hold capacitor, output label ADC_IN at the right."""
    sw = s.part("Switch:SW_SPST", f"S{ref_n}", "", (x + 5.08, y), ref_at=(x + 5.08, y - 3.3), hide_val=True, justify="")
    c = s.part("Device:C", f"C{ref_n}", cval + " hold", (x + 15.24, y + 7.62))
    s.wire(sw.pin("2"), (x + 25.4, y)); s.wire((x + 15.24, y), c.pin("1")); s.dot((x + 15.24, y))
    s.wire(c.pin("2"), (x + 15.24, y + 15.24)); s.gnd((x + 15.24, y + 15.24))
    s.label("TO_QUANTIZER", (x + 25.4, y))
    s.text(clk_label, (x + 1.27, y + 3.81), size=1.0)
    return sw.pin("1")


# ---------------------------------------------------------------------------- Q13.16
def q16():
    s = kisch.Schematic("q13_16", "Q13.16 aliasing")
    v = s.part("Simulation_SPICE:VSIN", "V1", "9 kHz, 1 V", (22.86, 55.88), ref_at=(13.97, 54.61), val_at=(13.97, 57.15), justify="right")
    r = hres(s, "R1", "50Ω", 35.56, 48.26)
    s.wire(v.pin("1"), (22.86, 48.26), r.pin("1")); s.wire(v.pin("2"), (22.86, 63.5)); s.gnd((22.86, 63.5))
    p = sample_hold(s, 45.72, 48.26, clk_label="track 30 µs / hold 70 µs, f_s = 10 kS/s")
    s.wire(r.pin("2"), p)
    note(s, "the samples of a 9 kHz sine taken every 100 µs are identical to those of a 1 kHz sine:\n"
            "any input at f is indistinguishable from |f - k f_s|; after sampling nothing can tell them apart\n"
            "so the anti-alias filter must remove everything above f_s/2 = 5 kHz before the switch", (12.7, 78.74))
    return s


# ---------------------------------------------------------------------------- Q13.17
def q17():
    s = kisch.Schematic("q13_17", "Q13.17 scope aliasing")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "clock 1.001 MHz 3.3V", (22.86, 55.88), ref_at=(13.97, 54.61), val_at=(13.97, 57.15), justify="right")
    r = hres(s, "R1", "33Ω", 35.56, 48.26)
    c = s.part("Device:C", "C1", "15pF load", (50.8, 55.88))
    j = s.part("Connector:Conn_Coaxial", "J1", "scope CH1, 10 kpts at 1 ms/div", (71.12, 48.26), ref_at=(71.12, 41.91), val_at=(71.12, 44.45), justify="")
    s.wire(v.pin("1"), (22.86, 48.26), r.pin("1")); s.wire(r.pin("2"), j.pin("In")); s.wire((50.8, 48.26), c.pin("1")); s.dot((50.8, 48.26))
    s.wire(c.pin("2"), (50.8, 63.5)); s.gnd((50.8, 63.5)); s.wire(v.pin("2"), (22.86, 63.5)); s.gnd((22.86, 63.5))
    s.wire(j.pin("Ext"), (71.12, 63.5)); s.gnd((71.12, 63.5))
    note(s, "10 000 points across 10 ms → 1 MS/s; a 1.001 MHz clock advances 1/1000 of a cycle per sample,\n"
            "so the screen shows a clean 1 kHz square wave.  Check: change the timebase — a real signal keeps\n"
            "its frequency, an alias jumps.  Use peak-detect mode, a faster timebase, or more memory", (12.7, 78.74))
    return s


# ---------------------------------------------------------------------------- Q13.18
def q18():
    s = kisch.Schematic("q13_18", "Q13.18 ripple aliasing")
    vs = s.part("Simulation_SPICE:VDC", "V1", "sensor 1.000V", (20.32, 66.04), ref_at=(11.43, 64.77), val_at=(11.43, 67.31), justify="right")
    vr = s.part("Simulation_SPICE:VSIN", "V2", "buck ripple 10mV 400.3kHz", (20.32, 50.8), ref_at=(11.43, 49.53), val_at=(11.43, 52.07), justify="right")
    s.wire(vs.pin("1"), vr.pin("2")); s.wire(vs.pin("2"), (20.32, 76.2)); s.gnd((20.32, 76.2))
    r = hres(s, "R1", "10k", 35.56, 40.64); c = s.part("Device:C", "C1", "100nF", (45.72, 50.8))
    s.wire(vr.pin("1"), (20.32, 40.64), r.pin("1")); s.wire(r.pin("2"), (58.42, 40.64)); s.wire((45.72, 40.64), c.pin("1")); s.dot((45.72, 40.64))
    s.wire(c.pin("2"), (45.72, 60.96)); s.gnd((45.72, 60.96))
    u = s.part("Analog_ADC:MCP3201", "U1", "12-bit ADC, 4 kS/s", (71.12, 43.18), ref_at=(76.2, 52.07), val_at=(76.2, 54.61))
    s.wire((58.42, 40.64), u.pin("IN+"))
    s.wire(u.pin("IN-"), (55.88, 45.72), (55.88, 58.42)); s.gnd((55.88, 58.42))
    s.wire(u.pin("Vss"), (68.58, 58.42)); s.gnd((68.58, 58.42))
    s.wire(u.pin("Vref"), (68.58, 33.02), (73.66, 33.02), u.pin("Vdd")); s.wire((71.12, 33.02), (71.12, 30.48)); pwr(s, "+3V3", (71.12, 30.48)); s.dot((71.12, 33.02))
    for pin, lab in (("~{CS}/SHDN", "~{CS}"), ("Dout", "DOUT"), ("CLK", "SCLK")):
        p = u.pin(pin); s.wire(p, (p[0] + 7.62, p[1])); s.label(lab, (p[0] + 7.62, p[1]))
    note(s, "400.3 kHz sampled at 4 kS/s lands at |400.3 - 100 × 4| kHz = 300 Hz: a slow 'signal' of 20 mV p-p\n"
            "that averaging can't remove.  R1 C1 (f_c = 159 Hz) cuts 400 kHz by ≈ 68 dB before the sampler:\n"
            "the alias drops to 0.04 mV p-p (< 1 LSB).  Without the filter: 20 mV p-p (25 codes)", (8.89, 88.9))
    return s


# ---------------------------------------------------------------------------- Q13.19
def q19():
    s = kisch.Schematic("q13_19", "Q13.19 PWM current sampling")
    q = s.part("Device:Q_NMOS", "Q1", "high-side FET", (40.64, 45.72), ref_at=(48.26, 44.45), val_at=(48.26, 46.99))
    s.wire(q.pin("D"), (43.18, 35.56)); pwr(s, "+24V", (43.18, 35.56))
    s.wire(q.pin("G"), (27.94, 45.72)); s.label("HS_GATE_20kHz", (27.94, 45.72), angle=180, justify="right bottom")
    d = s.part("Device:D_Schottky", "D1", "freewheel", (30.48, 63.5), rot=270, ref_at=(22.86, 62.23), val_at=(22.86, 64.77))
    s.wire(q.pin("S"), (43.18, 55.88), (30.48, 55.88), d.pin("K")); s.wire(d.pin("A"), (30.48, 71.12)); s.gnd((30.48, 71.12))
    mo = s.part("Motor:Motor_DC", "M1", "300µH, 0.5Ω, EMF 6.9V", (43.18, 66.04), ref_at=(48.26, 64.77), val_at=(48.26, 67.31))
    s.wire((43.18, 55.88), mo.pin("+")); s.dot((43.18, 55.88))
    sh = s.part("Device:R_Shunt", "R1", "10mΩ", (43.18, 83.82), ref_at=(36.83, 82.55), val_at=(36.83, 85.09), justify="right")
    s.wire(mo.pin("-"), sh.pin("1")); s.wire(sh.pin("4"), (43.18, 93.98)); s.gnd((43.18, 93.98))
    a = s.part("Amplifier_Current:INA180A1", "U1", "INA180 (×20)", (66.04, 83.82), ref_at=(71.12, 76.2), val_at=(71.12, 91.44))
    s.wire(sh.pin("2"), (58.42, 81.28)); s.wire(sh.pin("3"), (58.42, 86.36))
    s.wire(a.pin("V+"), (63.5, 73.66)); pwr(s, "+3V3", (63.5, 73.66))
    s.wire(a.pin("GND"), (63.5, 93.98)); s.gnd((63.5, 93.98))
    s.wire(a.pin(""), (81.28, 83.82)); s.label("ISENSE_ADC", (81.28, 83.82))
    note(s, "the motor current ripples ±0.5 A at 20 kHz around its average;  a free-running ADC catches it at\n"
            "random points of the ripple (error up to 0.5 A);  trigger the ADC from the PWM timer in the middle\n"
            "of the on-time, where the triangle crosses its average, and every sample equals the mean current", (12.7, 106.68))
    return s


# ---------------------------------------------------------------------------- Q13.20
def q20():
    s = kisch.Schematic("q13_20", "Q13.20 anti-alias filter order")
    v = s.part("Simulation_SPICE:VSIN", "V1", "input", (17.78, 55.88), ref_at=(8.89, 54.61), val_at=(8.89, 57.15), justify="right")
    r1 = hres(s, "R1", "10k", 30.48, 48.26); r2 = hres(s, "R2", "10k", 45.72, 48.26)
    c2 = s.part("Device:C", "C2", "11.25nF", (53.34, 58.42))
    u = s.part("Amplifier_Operational:MCP6001-OT", "U1", "MCP6001", (68.58, 50.8), ref_at=(73.66, 43.18), val_at=(73.66, 58.42))
    c1 = s.part("Device:C", "C1", "22.5nF", (50.8, 35.56), rot=90, ref_at=(50.8, 31.75), val_at=(50.8, 39.37))
    s.wire(v.pin("1"), (17.78, 48.26), r1.pin("1")); s.wire(r1.pin("2"), r2.pin("1")); s.wire(r2.pin("2"), u.pin("+"))
    s.wire((53.34, 48.26), c2.pin("1")); s.wire(c2.pin("2"), (53.34, 68.58)); s.gnd((53.34, 68.58)); s.dot((53.34, 48.26))
    s.wire((38.1, 48.26), (38.1, 35.56), c1.pin("1")); s.wire(c1.pin("2"), (81.28, 35.56), (81.28, 50.8)); s.dot((38.1, 48.26))
    s.wire(u.pin("-"), (58.42, 53.34), (58.42, 60.96), (81.28, 60.96), (81.28, 50.8)); s.dot((81.28, 50.8))
    s.wire(u.pin(""), (91.44, 50.8)); s.label("TO_ADC", (91.44, 50.8))
    s.wire(u.pin("V+"), (66.04, 43.18)); pwr(s, "+5V", (66.04, 43.18))
    s.wire(u.pin("V-"), (66.04, 66.04)); s.gnd((66.04, 66.04))
    s.wire(v.pin("2"), (17.78, 68.58)); s.gnd((17.78, 68.58))
    note(s, "unity-gain Sallen-Key Butterworth, f_c = 1/(2π R √(C1 C2)) = 1 kHz, Q = 0.707\n"
            "at 9 kHz (f_s = 10 kS/s): -38 dB vs -19 dB for one RC pole — both far from the -74 dB of 12 bits\n"
            "oversample at 100 kS/s and the 2-pole filter gives -82 dB at 99 kHz; decimate digitally", (12.7, 81.28))
    return s


BUILD.update({16: q16, 17: q17, 18: q18, 19: q19, 20: q20})


# ---------------------------------------------------------------------------- T13.5 helper: 3-bit flash sheet
def flash_sheet(name, title, vals, note_txt):
    s = kisch.Schematic(name, title)
    xc, dy = 71.12, 25.4
    ys = {k: 30.48 + (7 - k) * dy for k in range(1, 8)}
    v = s.part("Simulation_SPICE:VDC", "V1", "Vref 3.2V", (12.7, 20.32), ref_at=(10.16, 19.05), val_at=(10.16, 21.59), justify="right")
    s.wire(v.pin("1"), (12.7, 10.16), (27.94, 10.16)); s.wire(v.pin("2"), (12.7, 27.94)); s.gnd((12.7, 27.94))
    top = (27.94, 10.16)
    for k in range(7, 0, -1):
        tap = ys[k] + 2.54
        r = s.part("Device:R", f"R{k + 1}", "1k", (27.94, (top[1] + tap) / 2), ref_at=(24.13, (top[1] + tap) / 2 - 1.27),
                   val_at=(24.13, (top[1] + tap) / 2 + 1.27), justify="right")
        s.wire(top, r.pin("1")); s.wire(r.pin("2"), (27.94, tap))
        u = s.part("Comparator:LMV331", f"U{k}", vals[k - 1], (xc, ys[k]), ref_at=(xc + 5.08, ys[k] - 5.08), val_at=(xc + 5.08, ys[k] + 5.08))
        s.wire((27.94, tap), u.pin("-")); s.dot((27.94, tap))
        s.wire((45.72, ys[k] - 2.54), u.pin("+"))
        pwr(s, "+3V3", u.pin("V+")); s.gnd(u.pin("V-"))
        s.wire(u.pin(""), (88.9, ys[k])); s.label(f"T{k}", (88.9, ys[k]))
        s.text(f"{0.4 * k:.1f} V", (33.02, tap - 0.6), size=1.0)
        top = (27.94, tap)
    r1 = s.part("Device:R", "R1", "1k", (27.94, top[1] + 11.43), ref_at=(24.13, top[1] + 10.16), val_at=(24.13, top[1] + 12.7), justify="right")
    s.wire(top, r1.pin("1")); s.wire(r1.pin("2"), (27.94, top[1] + 20.32)); s.gnd((27.94, top[1] + 20.32))
    s.wire((45.72, ys[1] - 2.54), (45.72, 22.86), (53.34, 22.86)); s.label("VIN", (53.34, 22.86))
    for k in range(2, 8):
        s.dot((45.72, ys[k] - 2.54))
    note(s, note_txt, (5.08, ys[1] + 40.64))
    return s


# ---------------------------------------------------------------------------- Q13.21
def q21():
    return flash_sheet("q13_21", "Q13.21 3-bit flash ADC", ["LMV331"] * 7,
                       "7 comparators compare VIN with taps at k × 0.4 V all at once: the outputs T1-T7 form a\n"
                       "thermometer code (2.2 V → 0011111), and a ones-counter/encoder turns it into binary 101\n"
                       "N bits need 2^N - 1 comparators: fast (one comparator delay), but power and input C grow as 2^N")


# ---------------------------------------------------------------------------- Q13.25
def q25():
    vals = ["LMV331", "LMV331", "V_OS +300 mV", "V_OS -300 mV", "LMV331", "V_OS +150 mV", "V_OS -150 mV"]
    return flash_sheet("q13_25", "Q13.25 flash ADC comparator offsets", vals,
                       "U4 (1.6 V tap, -300 mV) trips at 1.30 V, before U3 (1.2 V tap, +300 mV) at 1.50 V: bubble 0001011\n"
                       "a priority encoder jumps straight to code 4 and code 3 is missing; a ones-counter gives 2-3-4\n"
                       "U6/U7 offsets squeeze code 6 to 0.1 V wide: comparator offset must be ≪ 1 LSB (here 0.4 V)")


# ---------------------------------------------------------------------------- Q13.22
def q22():
    s = kisch.Schematic("q13_22", "Q13.22 flash ADC input drive")
    v = s.part("Simulation_SPICE:VDC", "V1", "signal 1.0V", (20.32, 55.88), ref_at=(11.43, 54.61), val_at=(11.43, 57.15), justify="right")
    r = hres(s, "R1", "50Ω (vs 500Ω)", 35.56, 48.26)
    c = s.part("Device:C", "C1", "15pF ADC input", (53.34, 55.88))
    ik = s.part("Simulation_SPICE:IPULSE", "I1", "kickback 0.6pC per clock", (78.74, 55.88), ref_at=(81.28, 54.61), val_at=(81.28, 57.15))
    s.wire(v.pin("1"), (20.32, 48.26), r.pin("1")); s.wire(r.pin("2"), (83.82, 48.26)); s.wire((53.34, 48.26), c.pin("1")); s.wire((78.74, 48.26), ik.pin("1"))
    s.dot((53.34, 48.26), (78.74, 48.26))
    for p in (v.pin("2"), c.pin("2"), ik.pin("2")):
        s.wire(p, (p[0], 66.04)); s.gnd((p[0], 66.04))
    s.label("FLASH_ADC_VIN", (83.82, 48.26))
    note(s, "every clock the comparators' input stages dump charge on VIN; the source must restore it\n"
            "before the next latch (10 ns at 100 MS/s): τ = R × C = 0.75 ns (50 Ω) vs 7.5 ns (500 Ω)\n"
            "drive flash ADCs from a low-impedance, fast amplifier (or a 50 Ω line) with a small series R", (12.7, 78.74))
    return s


# ---------------------------------------------------------------------------- Q13.23
def q23():
    s = kisch.Schematic("q13_23", "Q13.23 comparator current limit")
    ip = s.part("Simulation_SPICE:IPULSE", "I1", "switch current (6 A spike, 1→3 A ramp)", (20.32, 55.88), ref_at=(11.43, 54.61), val_at=(11.43, 57.15), justify="right")
    rs = s.part("Device:R", "R1", "0.1Ω shunt", (33.02, 63.5))
    s.wire(ip.pin("1"), (20.32, 48.26), (33.02, 48.26), rs.pin("1")); s.wire(rs.pin("2"), (33.02, 73.66)); s.gnd((33.02, 73.66))
    s.wire(ip.pin("2"), (20.32, 73.66)); s.gnd((20.32, 73.66))
    rf = hres(s, "R2", "220Ω", 45.72, 48.26); cf = s.part("Device:C", "C1", "1nF", (55.88, 58.42))
    s.wire((33.02, 48.26), rf.pin("1")); s.wire(rf.pin("2"), (66.04, 48.26)); s.wire((55.88, 48.26), cf.pin("1")); s.dot((33.02, 48.26), (55.88, 48.26))
    s.wire(cf.pin("2"), (55.88, 66.04)); s.gnd((55.88, 66.04))
    u = s.part("Comparator:LMV331", "U1", "fast comparator", (78.74, 50.8), ref_at=(83.82, 43.18), val_at=(83.82, 58.42))
    s.wire((66.04, 48.26), u.pin("+"))
    vt = s.part("Simulation_SPICE:VDC", "V1", "0.25V limit", (66.04, 66.04), ref_at=(68.58, 64.77), val_at=(68.58, 67.31))
    s.wire(u.pin("-"), (66.04, 53.34), vt.pin("1")); s.wire(vt.pin("2"), (66.04, 76.2)); s.gnd((66.04, 76.2))
    pwr(s, "+3V3", u.pin("V+")); s.gnd(u.pin("V-"))
    s.wire(u.pin(""), (96.52, 50.8)); s.label("OC_TRIP", (96.52, 50.8))
    note(s, "the turn-on spike (diode recovery, C_oss) is 0.6 V on the shunt: unfiltered, the comparator trips\n"
            "at 0.52 µs on every cycle;  R2 C1 (τ = 220 ns) keeps the spike at 0.20 V so it trips at 2.26 µs,\n"
            "0.23 µs after the real current reaches 2.5 A;  alternative: leading-edge blanking from the PWM timer", (12.7, 91.44))
    return s


# ---------------------------------------------------------------------------- Q13.24
def q24():
    s = kisch.Schematic("q13_24", "Q13.24 undersampling an IF")
    v = s.part("Simulation_SPICE:VSIN", "V1", "IF 10.7 MHz", (22.86, 55.88), ref_at=(13.97, 54.61), val_at=(13.97, 57.15), justify="right")
    r = hres(s, "R1", "25Ω", 35.56, 48.26)
    s.wire(v.pin("1"), (22.86, 48.26), r.pin("1")); s.wire(v.pin("2"), (22.86, 63.5)); s.gnd((22.86, 63.5))
    p = sample_hold(s, 45.72, 48.26, clk_label="4 MS/s, track 62 ns", cval="10pF")
    s.wire(r.pin("2"), p)
    note(s, "10.7 MHz sampled at 4 MS/s folds to |10.7 - 3 × 4| = 1.3 MHz (third Nyquist zone):\n"
            "the ADC acts as a mixer, but its track-and-hold must pass 10.7 MHz.  With R_on = 25 Ω\n"
            "(318 MHz bandwidth) the alias keeps full amplitude; with 2 kΩ (7.9 MHz) it is attenuated\n"
            "and phase-shifted.  Aperture jitter must also be ≪ 1/(2π × 10.7 MHz × 2^N)", (12.7, 78.74))
    return s


BUILD.update({21: q21, 22: q22, 23: q23, 24: q24, 25: q25})


# ---------------------------------------------------------------------------- Q13.26
def q26():
    s = kisch.Schematic("q13_26", "Q13.26 SAR ADC")
    v = s.part("Simulation_SPICE:VDC", "V1", "1.234V", (17.78, 55.88), ref_at=(8.89, 54.61), val_at=(8.89, 57.15), justify="right")
    r = hres(s, "R1", "50Ω", 30.48, 48.26)
    s.wire(v.pin("1"), (17.78, 48.26), r.pin("1")); s.wire(v.pin("2"), (17.78, 63.5)); s.gnd((17.78, 63.5))
    sw = s.part("Switch:SW_SPST", "S1", "", (43.18, 48.26), ref_at=(43.18, 44.96), hide_val=True, justify="")
    ch = s.part("Device:C", "C1", "10pF hold", (53.34, 55.88))
    s.wire(r.pin("2"), sw.pin("1")); s.wire(sw.pin("2"), (63.5, 48.26)); s.wire((53.34, 48.26), ch.pin("1")); s.dot((53.34, 48.26))
    s.wire(ch.pin("2"), (53.34, 63.5)); s.gnd((53.34, 63.5))
    u = s.part("Comparator:LMV331", "U1", "comparator", (73.66, 50.8), ref_at=(78.74, 43.18), val_at=(78.74, 58.42))
    s.wire((63.5, 48.26), u.pin("+")); pwr(s, "+3V3", u.pin("V+")); s.gnd(u.pin("V-"))
    s.wire(u.pin(""), (91.44, 50.8)); s.label("CMP_TO_SAR_LOGIC", (91.44, 50.8))
    d = s.part("Analog_DAC:MCP4921", "U2", "8/12-bit DAC (SAR code)", (48.26, 83.82), ref_at=(53.34, 96.52), val_at=(53.34, 99.06))
    for pin, lab in (("~{CS}", "SAR_CS"), ("SCK", "SAR_SCK"), ("SDI", "SAR_CODE"), ("~{LDAC}", "SAR_LDAC")):
        p = d.pin(pin); s.wire(p, (p[0] - 7.62, p[1])); s.label(lab, (p[0] - 7.62, p[1]), angle=180, justify="right bottom")
    s.wire(d.pin("Vdd"), (48.26, 71.12), (53.34, 71.12)); s.wire(d.pin("Vref"), (53.34, 71.12)); s.wire((53.34, 71.12), (60.96, 71.12))
    s.label("VREF_2V56", (60.96, 71.12)); s.dot((53.34, 71.12))
    s.wire(d.pin("Vss"), (48.26, 99.06)); s.gnd((48.26, 99.06))
    s.wire(d.pin("Vout"), (66.04, 83.82), (66.04, 53.34), u.pin("-"))
    note(s, "binary search: the SAR logic sets the MSB, the comparator says 'input above the DAC?', keep or clear,\n"
            "next bit ... one comparison per bit: N clocks per conversion.  1.234 V with 10 mV/LSB → 123 = 01111011\n"
            "the input must be held constant during the search, hence the sample-and-hold (S1, C1)", (8.89, 111.76))
    return s


# ---------------------------------------------------------------------------- Q13.27
def q27():
    s = kisch.Schematic("q13_27", "Q13.27 SAR input drive")
    v = s.part("Simulation_SPICE:VDC", "V1", "2.0V signal", (15.24, 55.88), ref_at=(6.35, 54.61), val_at=(6.35, 57.15), justify="right")
    u = s.part("Amplifier_Operational:MCP6001-OT", "U1", "ADC driver", (33.02, 50.8), ref_at=(38.1, 43.18), val_at=(38.1, 58.42))
    s.wire(v.pin("1"), (15.24, 48.26), u.pin("+")); s.wire(v.pin("2"), (15.24, 63.5)); s.gnd((15.24, 63.5))
    s.wire(u.pin("-"), (22.86, 53.34), (22.86, 60.96), (43.18, 60.96), (43.18, 50.8)); s.dot((43.18, 50.8))
    pwr(s, "+5V", u.pin("V+")); s.gnd(u.pin("V-"))
    r = hres(s, "R1", "50Ω", 50.8, 50.8); c = s.part("Device:C", "C1", "2.2nF C0G", (60.96, 58.42))
    s.wire(u.pin(""), r.pin("1")); s.wire(r.pin("2"), (71.12, 50.8)); s.wire((60.96, 50.8), c.pin("1")); s.dot((60.96, 50.8))
    s.wire(c.pin("2"), (60.96, 66.04)); s.gnd((60.96, 66.04))
    sw = s.part("Switch:SW_SPST", "S1", "", (76.2, 50.8), ref_at=(76.2, 47.5), hide_val=True, justify="")
    ch = s.part("Device:C", "C2", "30pF sample", (88.9, 58.42))
    s.wire((71.12, 50.8), sw.pin("1")); s.wire(sw.pin("2"), (101.6, 50.8)); s.wire((88.9, 50.8), ch.pin("1")); s.dot((88.9, 50.8))
    s.wire(ch.pin("2"), (88.9, 66.04)); s.gnd((88.9, 66.04))
    s.label("SAR_DAC_ARRAY", (101.6, 50.8))
    s.box((68.58, 43.18), (106.68, 71.12), dashed=True); s.text("inside the SAR ADC", (69.85, 41.91), size=1.27)
    note(s, "C1 is the charge reservoir: at the start of each acquisition the empty 30 pF takes its charge from C1\n"
            "(dip 2 V × 30 pF / 2.23 nF = 27 mV); the driver must refill C1 within the 1 µs acquisition time\n"
            "op-amp + 50 Ω: error < 1 LSB;  10 kΩ source alone: 125 LSB low;\n"
            "10 kΩ + 2.2 nF: 80 LSB low, the pin sags ~65 mV (10 kΩ can't supply 30 pF × 2 V every 10 µs)", (8.89, 83.82))
    return s


# ---------------------------------------------------------------------------- Q13.28
def q28():
    s = kisch.Schematic("q13_28", "Q13.28 SAR reference decoupling")
    ref = s.part("Reference_Voltage:REF3025", "U1", "REF3025 2.5V", (25.4, 55.88), ref_at=(20.32, 49.53), val_at=(20.32, 52.07), justify="right")
    s.wire(ref.pin("IN"), (22.86, 43.18)); pwr(s, "+5V", (22.86, 43.18)); s.wire(ref.pin("GND"), (22.86, 68.58)); s.gnd((22.86, 68.58))
    ro = hres(s, "R1", "5Ω out + trace", 43.18, 55.88)
    s.wire(ref.pin("OUT"), ro.pin("1")); s.wire(ro.pin("2"), (78.74, 55.88))
    c1 = s.part("Device:C_Polarized", "C1", "10µF", (53.34, 63.5)); c2 = s.part("Device:C", "C2", "100nF", (63.5, 63.5))
    for c in (c1, c2):
        x = c.pin("1")[0]; s.wire((x, 55.88), c.pin("1")); s.wire(c.pin("2"), (x, 71.12)); s.gnd((x, 71.12)); s.dot((x, 55.88))
    u = s.part("Analog_ADC:ADS7886xxDBV", "U2", "12-bit SAR 1 MS/s", (91.44, 63.5), ref_at=(96.52, 72.39), val_at=(96.52, 74.93))
    s.wire((78.74, 55.88), (91.44, 55.88))
    s.wire(u.pin("GND"), (91.44, 76.2)); s.gnd((91.44, 76.2))
    s.wire(u.pin("VIN"), (76.2, 63.5)); s.label("AIN", (76.2, 63.5), angle=180, justify="right bottom")
    for pin, lab in (("SCLK", "SCLK"), ("SDO", "SDO"), ("~{CS}", "~{CS}")):
        p = u.pin(pin); s.wire(p, (p[0] + 7.62, p[1])); s.label(lab, (p[0] + 7.62, p[1]))
    note(s, "this SAR uses its supply pin as the reference: every bit trial pulls a charge packet (here ≈ 11 pC, 12 per\n"
            "conversion); with only 100 nF the REF node sags during a burst of conversions, so the gain drifts\n"
            "with sample rate (-1.1 LSB);  10 µF right at the pin: -0.02 LSB, drifting to -0.36 LSB (5 Ω × 130 µA)", (8.89, 88.9))
    return s


# ---------------------------------------------------------------------------- Q13.29
def q29():
    s = kisch.Schematic("q13_29", "Q13.29 multiplexed MCU ADC")
    for k, (val, y) in enumerate((("3.0V", 40.64), ("0.5V", 66.04)), start=1):
        v = s.part("Simulation_SPICE:VDC", f"V{k}", f"sensor {val}", (15.24, y + 7.62), ref_at=(6.35, y + 6.35), val_at=(6.35, y + 8.89), justify="right")
        r = hres(s, f"R{k}", "50k", 30.48, y)
        c = s.part("Device:C", f"C{k}", "100nF (fix)", (40.64, y + 7.62))
        s.wire(v.pin("1"), (15.24, y), r.pin("1")); s.wire(r.pin("2"), (55.88, y)); s.wire((40.64, y), c.pin("1")); s.dot((40.64, y))
        s.wire(c.pin("2"), (40.64, y + 15.24)); s.gnd((40.64, y + 15.24)); s.wire(v.pin("2"), (15.24, y + 15.24)); s.gnd((15.24, y + 15.24))
        sw = s.part("Switch:SW_SPST", f"S{k}", "", (60.96, y), ref_at=(60.96, y - 3.3), hide_val=True, justify="")
        s.wire((55.88, y), sw.pin("1")); s.wire(sw.pin("2"), (71.12, y), (71.12, 53.34))
        s.text(f"mux ch{k} (2 kΩ)", (56.5, y + 3.3), size=1.0)
    s.wire((71.12, 53.34), (86.36, 53.34)); s.dot((71.12, 53.34))
    ch = s.part("Device:C", "C3", "15pF sample", (78.74, 60.96))
    s.wire((78.74, 53.34), ch.pin("1")); s.wire(ch.pin("2"), (78.74, 68.58)); s.gnd((78.74, 68.58)); s.dot((78.74, 53.34))
    s.label("TO_SAR", (86.36, 53.34))
    s.box((50.8, 33.02), (91.44, 88.9), dashed=True); s.text("MCU ADC", (52.07, 31.75), size=1.27)
    note(s, "the 15 pF sample capacitor still holds the previous channel's voltage: with 50 kΩ sources and a 1 µs\n"
            "sample time it can't recharge (τ = 52 kΩ × 15 pF = 0.8 µs), so channel 2 reads high after channel 1\n"
            "fix: longer sample time (≥ 10 τ), 100 nF at each pin (charge reservoir), or buffer the sources", (8.89, 101.6))
    return s


# ---------------------------------------------------------------------------- Q13.30
def q30():
    s = kisch.Schematic("q13_30", "Q13.30 SAR without sample-and-hold")
    v = s.part("Simulation_SPICE:VSIN", "V1", "1 kHz, 0.08-2.48V", (17.78, 55.88), ref_at=(8.89, 54.61), val_at=(8.89, 57.15), justify="right")
    r = hres(s, "R1", "50Ω", 30.48, 48.26)
    s.wire(v.pin("1"), (17.78, 48.26), r.pin("1")); s.wire(v.pin("2"), (17.78, 63.5)); s.gnd((17.78, 63.5))
    jp = s.part("Jumper:SolderJumper_2_Open", "JP1", "bypass S/H", (48.26, 38.1), ref_at=(48.26, 34.29), val_at=(48.26, 41.91), justify="")
    sw = s.part("Switch:SW_SPST", "S1", "", (43.18, 48.26), ref_at=(43.18, 44.96), hide_val=True, justify="")
    ch = s.part("Device:C", "C1", "10pF hold", (53.34, 55.88))
    s.wire(r.pin("2"), sw.pin("1")); s.wire(sw.pin("2"), (63.5, 48.26)); s.wire((53.34, 48.26), ch.pin("1"))
    s.wire(ch.pin("2"), (53.34, 63.5)); s.gnd((53.34, 63.5))
    s.wire((36.83, 48.26), (36.83, 38.1), jp.pin("1")); s.wire(jp.pin("2"), (59.69, 38.1), (59.69, 48.26))
    s.dot((36.83, 48.26), (53.34, 48.26), (59.69, 48.26))
    u = s.part("Comparator:LMV331", "U1", "comparator", (73.66, 50.8), ref_at=(78.74, 43.18), val_at=(86.36, 55.88))
    s.wire((63.5, 48.26), u.pin("+")); pwr(s, "+3V3", u.pin("V+")); s.gnd(u.pin("V-"))
    s.wire(u.pin("-"), (63.5, 53.34), (63.5, 60.96), (71.12, 60.96)); s.label("SAR_DAC", (71.12, 60.96))
    s.wire(u.pin(""), (91.44, 50.8)); s.label("CMP_TO_SAR_LOGIC", (91.44, 50.8))
    note(s, "the SAR needs 8 µs to decide 8 bits; a 1 kHz, 1.2 V-amplitude sine moves up to 2π·1k·1.2 V·8 µs = 60 mV\n"
            "(6 LSB) meanwhile.  With JP1 bridged (no hold) the MSB decisions are made on an old input value and\n"
            "the error can't be undone: up to 6 LSB here.  With S1/C1 holding the input: within 1 LSB", (8.89, 76.2))
    return s


BUILD.update({26: q26, 27: q27, 28: q28, 29: q29, 30: q30})


# ---------------------------------------------------------------------------- T13.7 helper: op-amp integrator
def integrator(s, x, y, rval="100k", cval="100nF", ref_n=1):
    """Input at (x, y) through R into an inverting integrator (C below the op-amp); returns input, output, C."""
    r = hres(s, f"R{ref_n}", rval, x + 5.08, y)
    u = s.part("Amplifier_Operational:MCP6001-OT", f"U{ref_n}", "op-amp", (x + 25.4, y - 2.54), ref_at=(x + 38.1, y + 2.54), val_at=(x + 38.1, y + 5.08))
    c = s.part("Device:C", f"C{ref_n}", cval, (x + 25.4, y + 15.24), rot=90, ref_at=(x + 25.4, y + 11.43), val_at=(x + 25.4, y + 19.05))
    s.wire(r.pin("2"), u.pin("-"))
    s.wire((x + 15.24, y), (x + 15.24, y + 15.24), c.pin("1")); s.dot((x + 15.24, y))
    out = u.pin("")
    s.wire(c.pin("2"), (out[0] + 2.54, y + 15.24), (out[0] + 2.54, out[1])); s.wire(out, (out[0] + 2.54, out[1]))
    s.wire(u.pin("+"), (x + 15.24, y - 5.08), (x + 15.24, y - 7.62)); gnd_up(s, (x + 15.24, y - 7.62))
    pwr(s, "+5V", u.pin("V+")); pwr(s, "-5V", u.pin("V-"), rot=180)
    return r.pin("1"), (out[0] + 2.54, out[1]), c


# ---------------------------------------------------------------------------- Q13.31
def q31():
    s = kisch.Schematic("q13_31", "Q13.31 dual-slope ADC")
    vi = s.part("Simulation_SPICE:VDC", "V1", "Vin 1.234V", (12.7, 43.18), ref_at=(10.16, 41.91), val_at=(10.16, 44.45), justify="right")
    vr = s.part("Simulation_SPICE:VDC", "V2", "-Vref -2.000V", (12.7, 68.58), ref_at=(10.16, 67.31), val_at=(10.16, 69.85), justify="right")
    s.wire(vi.pin("2"), (12.7, 50.8)); s.gnd((12.7, 50.8)); s.wire(vr.pin("2"), (12.7, 76.2)); s.gnd((12.7, 76.2))
    sw = s.part("Switch:SW_SPDT", "S1", "run-up / run-down", (30.48, 55.88), rot=180, ref_at=(30.48, 50.8), val_at=(30.48, 62.23))
    s.wire(vi.pin("1"), (12.7, 35.56), (22.86, 35.56), (22.86, sw.pin("A")[1]), sw.pin("A"))
    s.wire(vr.pin("1"), (12.7, 60.96), (20.32, 60.96), (20.32, sw.pin("C")[1]), sw.pin("C"))
    inp, out, c = integrator(s, 40.64, sw.pin("B")[1])
    s.wire(sw.pin("B"), inp)
    k = s.part("Comparator:LMV331", "U2", "zero detector", (101.6, out[1] - 2.54), ref_at=(106.68, out[1] - 10.16), val_at=(106.68, out[1] + 5.08))
    s.wire(out, k.pin("-"))
    s.wire(k.pin("+"), (88.9, k.pin("+")[1]), (88.9, k.pin("+")[1] - 2.54)); gnd_up(s, (88.9, k.pin("+")[1] - 2.54))
    pwr(s, "+3V3", k.pin("V+")); s.gnd(k.pin("V-"))
    s.wire(k.pin(""), (119.38, k.pin("")[1])); s.label("TO_COUNTER", (119.38, k.pin("")[1]))
    note(s, "run-up: integrate V_in for a fixed 20 ms (fixed count); run-down: switch to -V_ref and count until the\n"
            "output returns to zero.  V_in = V_ref × t_down / t_up = 2 V × 12.341 ms / 20 ms = 1.2341 V\n"
            "R, C and the clock frequency cancel: only V_ref (and the capacitor's dielectric quality) matter", (5.08, 91.44))
    return s


# ---------------------------------------------------------------------------- Q13.32
def q32():
    s = kisch.Schematic("q13_32", "Q13.32 integrating ADC hum rejection")
    vs = s.part("Simulation_SPICE:VDC", "V1", "signal 1.000V", (15.24, 66.04), ref_at=(12.7, 64.77), val_at=(12.7, 67.31), justify="right")
    vh = s.part("Simulation_SPICE:VSIN", "V2", "hum 0.2V 50Hz", (15.24, 50.8), ref_at=(12.7, 49.53), val_at=(12.7, 52.07), justify="right")
    s.wire(vs.pin("1"), vh.pin("2")); s.wire(vs.pin("2"), (15.24, 76.2)); s.gnd((15.24, 76.2))
    inp, out, c = integrator(s, 30.48, 43.18)
    s.wire(vh.pin("1"), (15.24, 43.18), inp)
    s.wire(out, (88.9, out[1])); s.label("TO_ADC_LOGIC", (88.9, out[1]))
    note(s, "an integrating ADC measures the average of V_in over its integration time;  a whole number of\n"
            "line cycles (20 ms at 50 Hz, 16.67 ms at 60 Hz, 100 ms for both) averages the hum to zero:\n"
            "20 ms reads 1.0000 V, 15 ms reads 1.0051 V (and anything up to ±58 mV, depending on hum phase)", (5.08, 88.9))
    return s


# ---------------------------------------------------------------------------- Q13.33
def q33():
    s = kisch.Schematic("q13_33", "Q13.33 voltage-to-frequency converter")
    v = s.part("Simulation_SPICE:VDC", "V1", "Vin 0.5-2V", (15.24, 55.88), ref_at=(12.7, 54.61), val_at=(12.7, 57.15), justify="right")
    s.wire(v.pin("2"), (15.24, 63.5)); s.gnd((15.24, 63.5))
    inp, out, c = integrator(s, 25.4, 48.26, rval="10k", cval="10nF")
    s.wire(v.pin("1"), (15.24, 48.26), inp)
    q = s.part("Device:Q_NMOS", "Q1", "reset", (55.88, 76.2), rot=90, ref_at=(64.77, 78.74), val_at=(64.77, 81.28))
    s.wire(q.pin("D"), (40.64, 73.66), (40.64, 63.5)); s.dot((40.64, 63.5))
    s.wire(q.pin("S"), (60.96, 73.66), (60.96, 63.5)); s.dot((60.96, 63.5))
    k = s.part("Comparator:LMV331", "U2", "Schmitt (-2.5 / -0.05 V)", (93.98, out[1] - 2.54), ref_at=(99.06, out[1] - 10.16), val_at=(99.06, out[1] + 5.08))
    s.wire(out, k.pin("-"))
    p = k.pin("+"); s.wire(p, (p[0] - 5.08, p[1])); s.label("VTH_-2.5V", (p[0] - 5.08, p[1]), angle=180, justify="right bottom")
    pwr(s, "+3V3", k.pin("V+")); s.gnd(k.pin("V-"))
    s.wire(k.pin(""), (106.68, k.pin("")[1])); s.label("F_OUT", (106.68, k.pin("")[1]))
    s.wire(q.pin("G"), (55.88, 86.36), (114.3, 86.36), (114.3, k.pin("")[1]), (106.68, k.pin("")[1])); s.dot((106.68, k.pin("")[1]))
    note(s, "the integrator ramps down at V_in/(R C); at -2.5 V the comparator fires and Q1 resets C:\n"
            "f = V_in / (R C × 2.5 V) = 4000 Hz/V;  simulated 2003 / 3996 / 7950 Hz at 0.5 / 1 / 2 V\n"
            "the fixed reset time (~1 µs) makes it -0.6 % low at 8 kHz: charge-balance VFCs avoid this", (5.08, 101.6))
    return s


# ---------------------------------------------------------------------------- Q13.34
def q34():
    s = kisch.Schematic("q13_34", "Q13.34 dielectric absorption")
    v = s.part("Simulation_SPICE:VDC", "V1", "Vin / -Vref", (15.24, 63.5), ref_at=(12.7, 62.23), val_at=(12.7, 64.77), justify="right")
    s.wire(v.pin("2"), (15.24, 71.12)); s.gnd((15.24, 71.12))
    inp, out, c = integrator(s, 25.4, 55.88)
    s.wire(v.pin("1"), (15.24, 55.88), inp)
    x1, x2 = 40.64, out[0]
    ra = hres(s, "R3", "2M", 46.99, 81.28); ca = s.part("Device:C", "C2", "1nF", (55.88, 81.28), rot=90, ref_at=(55.88, 78.11), val_at=(55.88, 85.09))
    rb = hres(s, "R4", "20M", 46.99, 91.44); cb = s.part("Device:C", "C3", "0.5nF", (55.88, 91.44), rot=90, ref_at=(55.88, 88.27), val_at=(55.88, 95.25))
    for rr, cc, yy in ((ra, ca, 81.28), (rb, cb, 91.44)):
        s.wire((x1, yy), rr.pin("1")); s.wire(rr.pin("2"), cc.pin("1")); s.wire(cc.pin("2"), (x2, yy))
    s.wire((x1, 71.12), (x1, 91.44)); s.wire((x2, 71.12), (x2, 91.44))
    s.dot((x1, 71.12), (x2, 71.12), (x1, 81.28), (x2, 81.28))
    s.box((36.83, 66.04), (66.04, 97.79), dashed=True); s.text("C1 + its dielectric absorption", (36.83, 101.6), size=1.27)
    s.wire(out, (88.9, out[1])); s.label("TO_COMPARATOR", (88.9, out[1]))
    note(s, "a real dielectric stores part of its charge in slow internal 'branches' (R3-C2, R4-C3): after the reset\n"
            "they leak back.  ≈1.5 % absorption (polyester / X7R class): 1.000 V reads 0.9940 V after a -1.6 V reading;\n"
            "polypropylene / PTFE / C0G (≈0.03 %): 0.9999 V.  Use low-DA capacitors for integrators and S/H", (5.08, 116.84))
    return s


# ---------------------------------------------------------------------------- Q13.35
def q35():
    s = kisch.Schematic("q13_35", "Q13.35 NTC by RC timing")
    rr = hres(s, "R1", "10k 0.1% ref", 40.64, 40.64)
    nt = s.part("Device:Thermistor_NTC", "TH1", "NTC 10k (battery)", (40.64, 53.34), rot=90, ref_at=(40.64, 49.53), val_at=(40.64, 57.15))
    s.wire((25.4, 40.64), rr.pin("1")); s.label("GPIO_REF", (25.4, 40.64), angle=180, justify="right bottom")
    s.wire((25.4, 53.34), nt.pin("1")); s.label("GPIO_NTC", (25.4, 53.34), angle=180, justify="right bottom")
    s.wire(rr.pin("2"), (55.88, 40.64), (55.88, 66.04)); s.wire(nt.pin("2"), (55.88, 53.34)); s.dot((55.88, 53.34))
    c = s.part("Device:C", "C1", "100nF C0G", (55.88, 73.66))
    s.wire((55.88, 66.04), c.pin("1")); s.wire(c.pin("2"), (55.88, 83.82)); s.gnd((55.88, 83.82))
    s.wire((55.88, 66.04), (76.2, 66.04)); s.label("COMP_IN (+ discharge GPIO)", (76.2, 66.04)); s.dot((55.88, 66.04))
    note(s, "discharge C1, drive GPIO_REF high (the other pin high-Z) and time the comparator trip; repeat with\n"
            "GPIO_NTC.  The trip at a fixed fraction of VDD makes both times proportional to R:\n"
            "R_NTC = 10 k × t_NTC / t_REF (693.2 µs vs 305.0 µs → 4400 Ω at 45 °C), independent of VDD and C", (5.08, 96.52))
    return s


BUILD.update({31: q31, 32: q32, 33: q33, 34: q34, 35: q35})


# ---------------------------------------------------------------------------- T13.8 helper: first-order delta-sigma modulator
def ds_sheet(name, title, src, src_val, note_txt, dither=False):
    s = kisch.Schematic(name, title)
    x, y = 25.4, 48.26
    v = s.part(src, "V1", src_val, (12.7, y + 7.62), ref_at=(10.16, y + 6.35), val_at=(10.16, y + 8.89), justify="right")
    s.wire(v.pin("2"), (12.7, y + 15.24)); s.gnd((12.7, y + 15.24))
    inp, out, c = integrator(s, x, y, rval="10k", cval="1nF")
    s.wire(v.pin("1"), (12.7, y), inp)
    r2 = hres(s, "R2", "10k", x + 5.08, y + 25.4)
    s.wire(r2.pin("2"), (x + 15.24, y + 25.4), (x + 15.24, y + 15.24)); s.dot((x + 15.24, y + 15.24))
    s.wire(r2.pin("1"), (x - 2.54, y + 25.4)); s.label("DAC_1BIT", (x - 2.54, y + 25.4), angle=180, justify="right bottom")
    kx, ky = out[0] + 17.78, out[1] - 2.54
    k = s.part("Comparator:LMV331", "U2", "comparator", (kx, ky), ref_at=(kx + 5.08, ky - 7.62), val_at=(kx + 5.08, ky + 7.62), hide_val=True)
    s.wire(out, k.pin("-"))
    p = k.pin("+")
    if dither:
        s.wire(p, (p[0] - 5.08, p[1])); s.label("DITHER", (p[0] - 5.08, p[1]), angle=180, justify="right bottom")
    else:
        s.wire(p, (p[0] - 2.54, p[1]), (p[0] - 2.54, p[1] - 2.54)); gnd_up(s, (p[0] - 2.54, p[1] - 2.54))
    pwr(s, "+3V3", k.pin("V+")); s.gnd(k.pin("V-"))
    fx, fy = kx + 22.86, ky + 5.08
    ff = s.part("74xGxx:74LVC1G79", "U3", "74LVC1G79 D-FF", (fx, fy), ref_at=(fx + 5.08, fy - 15.24), val_at=(fx + 5.08, fy + 15.24))
    s.wire(k.pin(""), ff.pin("D"))
    cp = ff.pin("C"); s.wire(cp, (cp[0] - 5.08, cp[1])); s.label("CLK", (cp[0] - 5.08, cp[1]), angle=180, justify="right bottom")
    pwr(s, "+3V3", ff.pin("VCC")); s.gnd(ff.pin("GND"))
    q = ff.pin("Q"); s.wire(q, (q[0] + 10.16, q[1])); s.label("BITSTREAM", (q[0] + 10.16, q[1]))
    sw = s.part("Switch:SW_SPDT", "S1", "1-bit DAC (BITSTREAM 1 → -VREF)", (fx + 7.62, fy + 25.4), rot=180, ref_at=(fx + 7.62, fy + 20.32), val_at=(fx + 7.62, fy + 31.75))
    for pin, lab, ang, j in (("A", "-VREF", 0, "left bottom"), ("C", "+VREF", 0, "left bottom")):
        pp = sw.pin(pin); s.wire(pp, (pp[0] - 5.08, pp[1])); s.label(lab, (pp[0] - 5.08, pp[1]), angle=180, justify="right bottom")
    pb = sw.pin("B"); s.wire(pb, (pb[0] + 5.08, pb[1])); s.label("DAC_1BIT", (pb[0] + 5.08, pb[1])); s.pts.append((pb[0] + 22, pb[1]))
    note(s, note_txt, (5.08, y + 45.72))
    return s


def q36():
    return ds_sheet("q13_36", "Q13.36 first-order delta-sigma modulator", "Simulation_SPICE:VDC", "Vin 0.3V",
                    "the integrator accumulates V_in minus the 1-bit DAC output; the clocked comparator flips the DAC so that\n"
                    "the average of the DAC equals -V_in: the density of ones in BITSTREAM is (1 + V_in/V_ref)/2 = 0.65\n"
                    "a digital filter (counter/average) of N bits gives the value: 20 bits → 13 ones → 0.30 V")


def q37():
    return ds_sheet("q13_37", "Q13.37 delta-sigma noise shaping", "Simulation_SPICE:VSIN", "0.5V 1kHz",
                    "the loop is a low-pass for the signal and a high-pass for the quantization error (first order: +20 dB/decade):\n"
                    "sampled at 256 kHz for a 4 kHz band (OSR 32), the 1-bit stream has far more in-band SNR than a\n"
                    "plain 1-bit quantizer; the digital decimation filter then removes the out-of-band noise")


def q38():
    return ds_sheet("q13_38", "Q13.38 idle tones and dither", "Simulation_SPICE:VDC", "Vin 10mV",
                    "a small DC input makes a first-order loop repeat a long periodic pattern: an 'idle tone' at f_s × V_in/V_ref\n"
                    "(2.56 kHz for 10 mV, 256 kHz) — audible in audio converters.  A small random dither added at the\n"
                    "comparator (DITHER) breaks the pattern into noise; higher-order loops suppress tones further", dither=True)


def q39():
    s = kisch.Schematic("q13_39", "Q13.39 delta-sigma coulomb counter")
    bt = s.part("Device:Battery", "BT1", "pack", (15.24, 55.88), ref_at=(12.7, 54.61), val_at=(12.7, 57.15), justify="right")
    ld = s.part("Device:R", "R1", "load 0.5→2.5A", (35.56, 45.72))
    sh = s.part("Device:R_Shunt", "R2", "10mΩ", (35.56, 66.04), ref_at=(29.21, 64.77), val_at=(29.21, 67.31), justify="right")
    s.wire(bt.pin("1"), (15.24, 35.56), (35.56, 35.56), ld.pin("1")); s.wire(ld.pin("2"), sh.pin("1"))
    s.wire(sh.pin("4"), (35.56, 76.2), (15.24, 76.2), bt.pin("2")); s.gnd((35.56, 76.2)); s.dot((35.56, 76.2))
    ra = hres(s, "R3", "100Ω", 48.26, 63.5, ref_at=(45.72, 60.2), val_at=(51.31, 60.2)); rb = hres(s, "R4", "100Ω", 48.26, 68.58, ref_at=(45.72, 71.88), val_at=(51.31, 71.88))
    cf = s.part("Device:C", "C1", "100nF", (58.42, 66.04))
    s.wire(sh.pin("2"), ra.pin("1")); s.wire(sh.pin("3"), rb.pin("1"))
    u = s.part("Analog_ADC:ADS1220xPW", "U1", "24-bit ΔΣ ADC (sinc3)", (88.9, 66.04), ref_at=(93.98, 50.8), val_at=(93.98, 83.82))
    s.wire(ra.pin("2"), (58.42, 63.5), (63.5, 63.5), u.pin("AIN1")); s.wire(rb.pin("2"), (58.42, 68.58), u.pin("AIN2"))
    s.wire((58.42, 63.5), cf.pin("1")); s.wire(cf.pin("2"), (58.42, 68.58)); s.dot((58.42, 63.5), (58.42, 68.58))
    for pin in ("AIN0/REFP1", "AIN3/REFN1"):
        nc(s, u.pin(pin))
    s.wire(u.pin("REFP0"), (68.58, u.pin("REFP0")[1])); s.label("VREF_2V5", (68.58, u.pin("REFP0")[1]), angle=180, justify="right bottom")
    s.wire(u.pin("REFN0"), (68.58, u.pin("REFN0")[1]), (68.58, 81.28)); s.gnd((68.58, 81.28))
    for pin in ("DGND", "AVSS"):
        pp = u.pin(pin); s.wire(pp, (pp[0], 81.28))
    s.wire((88.9, 81.28), (91.44, 81.28)); s.gnd((88.9, 81.28))
    for pin in ("AVDD", "DVDD"):
        pp = u.pin(pin); s.wire(pp, (pp[0], 50.8))
    s.wire((88.9, 50.8), (91.44, 50.8)); pwr(s, "+3V3", (88.9, 50.8))
    for pin, lab in (("SCLK", "SCLK"), ("~{CS}", "~{CS}"), ("CLK", "MCLK"), ("~{DRDY}", "~{DRDY}"), ("DOUT/~{DRDY}", "DOUT"), ("DIN", "DIN")):
        pp = u.pin(pin); s.wire(pp, (pp[0] + 7.62, pp[1])); s.label(lab, (pp[0] + 7.62, pp[1]))
    note(s, "the ΔΣ modulator's bits are averaged by a sinc3 decimation filter: three cascaded N-sample averages.\n"
            "After a load step the first two outputs are partial (0.121, 0.353 V) and only the third is settled\n"
            "(0.493 V): discard 3 outputs after a step or a mux change, or use sinc1 (settles in one) at higher noise", (5.08, 99.06))
    return s


def q40():
    s = kisch.Schematic("q13_40", "Q13.40 delta-sigma input filter")
    v = s.part("Simulation_SPICE:VDC", "V1", "sensor 2.000V", (15.24, 60.96), ref_at=(12.7, 59.69), val_at=(12.7, 62.23), justify="right")
    r = hres(s, "R1", "10k → 100Ω", 33.02, 53.34); c = s.part("Device:C", "C1", "10nF C0G", (45.72, 60.96))
    s.wire(v.pin("1"), (15.24, 53.34), r.pin("1")); s.wire(r.pin("2"), (63.5, 53.34), (63.5, 63.5)); s.wire((45.72, 53.34), c.pin("1"))
    s.dot((45.72, 53.34)); s.wire(c.pin("2"), (45.72, 71.12)); s.gnd((45.72, 71.12)); s.wire(v.pin("2"), (15.24, 71.12)); s.gnd((15.24, 71.12))
    u = s.part("Analog_ADC:ADS1220xPW", "U1", "ΔΣ ADC, PGA bypassed", (88.9, 66.04), ref_at=(93.98, 50.8), val_at=(93.98, 83.82))
    s.wire((63.5, 63.5), (66.04, 63.5), (66.04, u.pin("AIN0/REFP1")[1]), u.pin("AIN0/REFP1"))
    for pin in ("AIN1", "AIN2"):
        nc(s, u.pin(pin))
    s.wire(u.pin("AIN3/REFN1"), (68.58, u.pin("AIN3/REFN1")[1]), (68.58, 81.28)); s.gnd((68.58, 81.28))
    s.wire(u.pin("REFP0"), (71.12, 55.88)); s.label("VREF_2V5", (71.12, 55.88), angle=90)
    s.wire(u.pin("REFN0"), (73.66, u.pin("REFN0")[1]), (73.66, 81.28)); s.gnd((73.66, 81.28))
    for pin in ("DGND", "AVSS"):
        pp = u.pin(pin); s.wire(pp, (pp[0], 81.28))
    s.wire((88.9, 81.28), (91.44, 81.28)); s.gnd((88.9, 81.28))
    for pin in ("AVDD", "DVDD"):
        pp = u.pin(pin); s.wire(pp, (pp[0], 50.8))
    s.wire((88.9, 50.8), (91.44, 50.8)); pwr(s, "+3V3", (88.9, 50.8))
    for pin, lab in (("SCLK", "SCLK"), ("~{CS}", "~{CS}"), ("CLK", "MCLK"), ("~{DRDY}", "~{DRDY}"), ("DOUT/~{DRDY}", "DOUT"), ("DIN", "DIN")):
        pp = u.pin(pin); s.wire(pp, (pp[0] + 7.62, pp[1])); s.label(lab, (pp[0] + 7.62, pp[1]))
    note(s, "an unbuffered switched-capacitor input (5 pF at 1 MHz) looks like R_in = 1/(C f) = 200 kΩ to ground:\n"
            "with 10 kΩ in the filter it reads 4.8 % low (a gain error that drifts with clock and temperature);\n"
            "100 Ω + 10 nF: 0.05 %.  Keep the filter R small, or enable the ADC's input buffer/PGA", (5.08, 99.06))
    return s


BUILD.update({36: q36, 37: q37, 38: q38, 39: q39, 40: q40})


# ---------------------------------------------------------------------------- Q13.41
def q41():
    s = kisch.Schematic("q13_41", "Q13.41 sampling vs averaging ADC")
    v = s.part("Simulation_SPICE:VDC", "V1", "1.000V + noise", (12.7, 40.64), ref_at=(10.16, 39.37), val_at=(10.16, 41.91), justify="right")
    s.wire(v.pin("2"), (12.7, 48.26)); s.gnd((12.7, 48.26))
    rf = hres(s, "R9", "100Ω", 25.4, 33.02); cf = s.part("Device:C", "C9", "15.9nF", (33.02, 40.64))
    s.wire(v.pin("1"), (12.7, 33.02), rf.pin("1")); s.wire(rf.pin("2"), (40.64, 33.02)); s.wire((33.02, 33.02), cf.pin("1")); s.dot((33.02, 33.02))
    s.wire(cf.pin("2"), (33.02, 48.26)); s.gnd((33.02, 48.26))
    p = sample_hold(s, 45.72, 33.02, ref_n=2, clk_label="2 µs aperture, 1 kS/s", cval="100pF")
    s.wire((40.64, 33.02), p)
    inp, out, c = integrator(s, 45.72, 73.66, rval="10k", cval="100nF", ref_n=3)
    s.wire((40.64, 33.02), (40.64, 73.66), inp); s.dot((40.64, 33.02))
    q = s.part("Device:Q_NMOS", "Q1", "reset 5 µs/ms", (71.12, 99.06), rot=90, ref_at=(80.01, 101.6), val_at=(80.01, 104.14))
    s.wire(q.pin("D"), (66.04, 96.52), (60.96, 96.52), (60.96, 88.9)); s.dot((60.96, 88.9))
    s.wire(q.pin("S"), (76.2, 96.52), (81.28, 96.52), (81.28, 88.9)); s.dot((81.28, 88.9))
    s.wire(q.pin("G"), (71.12, 106.68)); s.label("RESET", (71.12, 106.68), angle=270, justify="right bottom")
    s.wire(out, (96.52, out[1])); s.label("AVERAGE_OUT", (96.52, out[1]))
    note(s, "top: a sampling ADC takes the input in a 2 µs window and sees all the noise (10 mV rms in 100 kHz);\n"
            "bottom: an integrating ADC averages over 1 ms, so the noise falls by √(2 B T) ≈ 20×: 0.5 mV rms", (5.08, 124.46))
    return s


# ---------------------------------------------------------------------------- Q13.42
def q42():
    s = kisch.Schematic("q13_42", "Q13.42 duty-cycled bridge excitation")
    pwr(s, "+3V3", (30.48, 22.86))
    q = s.part("Device:Q_PMOS", "Q1", "excitation switch", (27.94, 30.48), ref_at=(35.56, 29.21), val_at=(35.56, 31.75))
    s.wire((30.48, 22.86), q.pin("S")); s.wire(q.pin("G"), (17.78, 30.48)); s.label("EXC_EN", (17.78, 30.48), angle=180, justify="right bottom")
    ra = s.part("Device:R", "R1", "350", (25.4, 50.8)); rb = s.part("Device:R", "R2", "350", (25.4, 63.5))
    rc = s.part("Device:R", "R3", "350", (40.64, 50.8)); rd = s.part("Device:R", "R4", "348 (strain)", (40.64, 63.5))
    s.wire(q.pin("D"), (30.48, 40.64)); s.wire((25.4, 40.64), (40.64, 40.64)); s.wire((25.4, 40.64), ra.pin("1")); s.wire((40.64, 40.64), rc.pin("1"))
    s.dot((30.48, 40.64))
    s.wire(ra.pin("2"), rb.pin("1")); s.wire(rc.pin("2"), rd.pin("1"))
    s.wire(rb.pin("2"), (25.4, 71.12), (40.64, 71.12), rd.pin("2")); s.gnd((33.02, 71.12)); s.dot((33.02, 71.12))
    rp = hres(s, "R5", "1k", 55.88, 48.26); rn = hres(s, "R6", "1k", 55.88, 66.04)
    s.wire((25.4, 57.15), (20.32, 57.15), (20.32, 76.2), (48.26, 76.2), (48.26, 66.04), rn.pin("1")); s.dot((25.4, 57.15))
    s.wire((40.64, 57.15), (45.72, 57.15), (45.72, 48.26), rp.pin("1")); s.dot((40.64, 57.15))
    cd = s.part("Device:C", "C1", "22nF (not 1µF)", (66.04, 57.15))
    s.wire(rp.pin("2"), (76.2, 48.26)); s.wire(rn.pin("2"), (76.2, 66.04)); s.wire((66.04, 48.26), cd.pin("1")); s.wire(cd.pin("2"), (66.04, 66.04))
    s.dot((66.04, 48.26), (66.04, 66.04))
    s.label("AIN_P", (76.2, 48.26)); s.label("AIN_N", (76.2, 66.04))
    note(s, "the bridge draws 9.4 mA, so it is powered only while converting.  The differential filter must settle\n"
            "after each switch-on: 1 k + 1 µF takes 10.2 ms (≈ 350 µJ per reading), 1 k + 22 nF only 0.27 ms (≈ 40 µJ)\n"
            "(each plus a 1 ms conversion).  Ratiometric reference from the same switched excitation keeps it exact", (5.08, 91.44))
    return s


# ---------------------------------------------------------------------------- Q13.43
def q43():
    s = kisch.Schematic("q13_43", "Q13.43 remote sensor ground offset")
    vs = s.part("Simulation_SPICE:VDC", "V1", "sensor 1.000V", (17.78, 48.26), ref_at=(15.24, 46.99), val_at=(15.24, 49.53), justify="right")
    vg = s.part("Simulation_SPICE:VSIN", "V2", "ground difference 0.2V + 0.5V 50Hz", (17.78, 71.12), ref_at=(15.24, 69.85), val_at=(15.24, 72.39), justify="right")
    s.wire(vs.pin("2"), (17.78, 58.42)); s.wire((17.78, 58.42), vg.pin("1")); s.wire(vg.pin("2"), (17.78, 81.28)); s.gnd((17.78, 81.28))
    r1 = hres(s, "R1", "5Ω cable", 33.02, 40.64); r2 = hres(s, "R2", "5Ω cable", 33.02, 58.42)
    s.wire(vs.pin("1"), (17.78, 40.64), r1.pin("1")); s.wire((17.78, 58.42), r2.pin("1")); s.dot((17.78, 58.42))
    s.label("REMOTE_GND", (20.32, 58.42))
    u = s.part("Amplifier_Instrumentation:INA128", "U1", "INA128 (CMRR 80 dB+)", (63.5, 50.8), ref_at=(68.58, 41.91), val_at=(68.58, 59.69))
    s.wire(r1.pin("2"), (50.8, 40.64), (50.8, 45.72), u.pin("+")); s.wire(r2.pin("2"), (50.8, 58.42), (50.8, 55.88), u.pin("-"))
    nc(s, u.pin("Rg")); nc(s, u.pin("8"))
    pwr(s, "+5V", u.pin("V+")); pwr(s, "-5V", u.pin("V-"), rot=180)
    s.wire(u.pin("Ref"), (66.04, 63.5)); s.gnd((66.04, 63.5))
    s.wire(u.pin(""), (83.82, 50.8)); s.label("AI0_DIFF", (83.82, 50.8))
    s.wire((50.8, 40.64), (83.82, 40.64)); s.label("AI1_SINGLE_ENDED", (83.82, 40.64)); s.dot((50.8, 40.64))
    note(s, "single-ended, the DAQ measures sensor + ground difference: 0.70-1.70 V for a 1.000 V sensor;\n"
            "differentially (INA128, G = 1) only the voltage between the two sensor wires counts: 1.0000 V ± 0.05 mV\n"
            "(the residue is the common-mode error at 80 dB CMRR).  Fix for remote sensors: differential inputs", (5.08, 93.98))
    return s


# ---------------------------------------------------------------------------- Q13.44
def q44():
    s = kisch.Schematic("q13_44", "Q13.44 open DAQ channel")
    v = s.part("Simulation_SPICE:VSIN", "V1", "ch1 100 Hz", (17.78, 48.26), ref_at=(15.24, 46.99), val_at=(15.24, 49.53), justify="right")
    r = hres(s, "R1", "1k", 30.48, 40.64)
    s.wire(v.pin("1"), (17.78, 40.64), r.pin("1")); s.wire(v.pin("2"), (17.78, 55.88)); s.gnd((17.78, 55.88))
    s1 = s.part("Switch:SW_SPST", "S1", "", (50.8, 40.64), ref_at=(50.8, 37.34), hide_val=True, justify="")
    s2 = s.part("Switch:SW_SPST", "S2", "", (50.8, 63.5), ref_at=(50.8, 60.2), hide_val=True, justify="")
    s.wire(r.pin("2"), s1.pin("1"))
    cp = s.part("Device:C", "C1", "10pF pin", (40.64, 71.12)); rk = s.part("Device:R", "R2", "100k (fix)", (33.02, 71.12), ref_at=(30.48, 69.85), val_at=(30.48, 72.39), justify="right")
    s.wire((40.64, 63.5), s2.pin("1")); s.wire((40.64, 63.5), cp.pin("1")); s.wire((33.02, 63.5), rk.pin("1")); s.wire((33.02, 63.5), (40.64, 63.5)); s.dot((40.64, 63.5))
    s.wire((25.4, 63.5), (33.02, 63.5)); s.label("CH2_OPEN", (25.4, 63.5), angle=180, justify="right bottom"); s.dot((33.02, 63.5))
    s.wire(cp.pin("2"), (40.64, 78.74)); s.gnd((40.64, 78.74)); s.wire(rk.pin("2"), (33.02, 78.74)); s.gnd((33.02, 78.74))
    s.wire(s1.pin("2"), (60.96, 40.64), (60.96, 63.5)); s.wire(s2.pin("2"), (60.96, 63.5)); s.dot((60.96, 63.5))
    ch = s.part("Device:C", "C2", "15pF sample", (71.12, 58.42))
    s.wire((60.96, 50.8), (71.12, 50.8), ch.pin("1")); s.wire(ch.pin("2"), (71.12, 66.04)); s.gnd((71.12, 66.04)); s.dot((60.96, 50.8))
    s.wire((71.12, 50.8), (83.82, 50.8)); s.label("TO_ADC", (83.82, 50.8)); s.dot((71.12, 50.8))
    s.box((45.72, 30.48), (78.74, 71.12), dashed=True); s.text("mux + S/H inside the DAQ", (46.99, 29.21), size=1.27)
    note(s, "with nothing connected (R2 absent), channel 2 is just 10 pF: each conversion shares charge with the\n"
            "15 pF sample capacitor that still holds channel 1, so 'channel 2' reports a delayed copy of channel 1.\n"
            "Fix: ground unused channels, or put a 100 kΩ to ground so a broken sensor reads a defined value", (5.08, 91.44))
    return s


# ---------------------------------------------------------------------------- Q13.45
def q45():
    s = kisch.Schematic("q13_45", "Q13.45 simultaneous vs multiplexed power metering")
    v = s.part("Simulation_SPICE:VSIN", "V1", "230V 50Hz", (12.7, 55.88), ref_at=(10.16, 54.61), val_at=(10.16, 57.15), justify="right")
    rl = s.part("Device:R", "R1", "20Ω", (45.72, 45.72)); ll = s.part("Device:L", "L1", "110mH", (45.72, 58.42))
    sh = s.part("Device:R_Shunt", "R2", "10mΩ", (45.72, 73.66), ref_at=(39.37, 72.39), val_at=(39.37, 74.93), justify="right")
    s.wire(v.pin("1"), (12.7, 35.56), (45.72, 35.56), rl.pin("1")); s.wire(rl.pin("2"), ll.pin("1")); s.wire(ll.pin("2"), sh.pin("1"))
    s.wire(sh.pin("4"), (45.72, 86.36), (12.7, 86.36), v.pin("2")); s.gnd((12.7, 86.36)); s.dot((12.7, 86.36))
    ra = s.part("Device:R", "R3", "1M", (25.4, 50.8)); rb = s.part("Device:R", "R4", "1k", (25.4, 71.12))
    s.wire((25.4, 35.56), ra.pin("1")); s.wire(ra.pin("2"), rb.pin("1")); s.wire(rb.pin("2"), (25.4, 86.36)); s.dot((25.4, 35.56), (25.4, 86.36))
    s.wire((25.4, 60.96), (33.02, 60.96)); s.label("V_SENSE", (33.02, 60.96)); s.dot((25.4, 60.96))
    s.wire(sh.pin("2"), (55.88, 71.12)); s.label("I_SENSE+", (55.88, 71.12)); s.wire(sh.pin("3"), (55.88, 76.2)); s.label("I_SENSE-", (55.88, 76.2))
    sw = s.part("Switch:SW_SPDT", "S1", "mux (50 µs between V and I)", (88.9, 55.88), rot=180, ref_at=(88.9, 50.8), val_at=(88.9, 62.23))
    for pin, lab in (("A", "V_SENSE"), ("C", "I_SENSE+")):
        pp = sw.pin(pin); s.wire(pp, (pp[0] - 7.62, pp[1])); s.label(lab, (pp[0] - 7.62, pp[1]), angle=180, justify="right bottom")
    pb = sw.pin("B"); s.wire(pb, (pb[0] + 5.08, pb[1])); s.label("ADC_IN", (pb[0] + 5.08, pb[1]))
    note(s, "P = mean(v × i): the two samples must belong to the same instant.  A mux that converts i 50 µs after v adds\n"
            "a 0.9° phase error; with PF 0.5 (60° between v and i) that is a 2.7 % power error.  Simultaneous-sampling\n"
            "ADCs (one S/H per channel) or a delay correction in firmware remove it", (5.08, 99.06))
    return s


BUILD.update({41: q41, 42: q42, 43: q43, 44: q44, 45: q45})


# ---------------------------------------------------------------------------- T13.10 helper: CD4046 PLL + divider
def mk_pll(name, title, ref_lab, rz, c1v, c2v, div, note_txt, leak=False):
    s = kisch.Schematic(name, title)
    u = s.part("4xxx:4046", "U1", "CD4046 PLL", (50.8, 63.5), ref_at=(55.88, 42.55), val_at=(55.88, 86.36))
    pwr(s, "+5V", u.pin("VDD")); s.gnd(u.pin("VSS"))
    s.wire(u.pin("RefIn"), (25.4, 53.34)); s.label(ref_lab, (25.4, 53.34), angle=180, justify="right bottom")
    s.wire(u.pin("SigIn"), (33.02, 55.88)); s.label("FB_DIV", (33.02, 55.88), angle=180, justify="right bottom")
    s.part("Device:C", "C3", "VCO C", (27.94, 62.23), ref_at=(25.4, 60.96), val_at=(25.4, 63.5), justify="right")
    s.wire(u.pin("C1"), (33.02, 60.96), (33.02, 58.42), (27.94, 58.42)); s.wire(u.pin("C2"), (35.56, 63.5), (35.56, 66.04), (27.94, 66.04))
    r1 = hres(s, "R1", "fmax", 30.48, 68.58, ref_at=(27.94, 66.68), val_at=(33.02, 66.68))
    r2 = hres(s, "R2", "fmin", 30.48, 71.12, ref_at=(27.94, 73.66), val_at=(33.02, 73.66))
    s.wire(u.pin("R1"), r1.pin("2")); s.wire(u.pin("R2"), r2.pin("2"))
    s.wire(r1.pin("1"), (22.86, 68.58)); s.wire(r2.pin("1"), (22.86, 71.12)); s.wire((22.86, 68.58), (22.86, 88.9)); s.gnd((22.86, 88.9))
    s.wire(u.pin("Inh"), (22.86, 76.2)); s.dot((22.86, 71.12), (22.86, 76.2))
    lf = (76.2, 63.5)
    s.wire(u.pin("PC2"), (76.2, 58.42), lf); s.wire(u.pin("VCOin"), lf)
    rzp = s.part("Device:R", "R3", rz, (76.2, 71.12)); c1 = s.part("Device:C", "C1", c1v, (76.2, 81.28))
    s.wire(lf, rzp.pin("1")); s.wire(rzp.pin("2"), c1.pin("1")); s.wire(c1.pin("2"), (76.2, 88.9)); s.gnd((76.2, 88.9))
    c2 = s.part("Device:C", "C2", c2v, (91.44, 71.12))
    s.wire(lf, (91.44, 63.5), c2.pin("1")); s.wire(c2.pin("2"), (91.44, 78.74)); s.gnd((91.44, 78.74)); s.dot(lf)
    if leak:
        rl = s.part("Device:R", "R4", "20M leak", (104.14, 71.12))
        s.wire((91.44, 63.5), (104.14, 63.5), rl.pin("1")); s.wire(rl.pin("2"), (104.14, 78.74)); s.gnd((104.14, 78.74)); s.dot((91.44, 63.5))
    for pin in ("PC1", "PCP", "SFout", "ZOUT"):
        nc(s, u.pin(pin))
    s.wire(u.pin("FOUT"), (109.22, 53.34), (109.22, 63.5)); s.label("VCO_OUT", (88.9, 53.34))
    if div == "4017":
        d = s.part("4xxx:4017", "U2", "CD4017 ÷10", (127.0, 76.2), ref_at=(132.08, 53.34), val_at=(132.08, 101.6))
        s.wire((109.22, 63.5), d.pin("CLK"))
        s.wire(d.pin("CKEN"), (111.76, 66.04), (111.76, 99.06)); s.wire(d.pin("Reset"), (111.76, 71.12)); s.gnd((111.76, 99.06)); s.dot((111.76, 71.12))
        o = d.pin("Cout")
        for k in range(10):
            nc(s, d.pin(f"Q{k}"))
    else:
        d = s.part("4xxx:4040", "U2", "CD4040 ÷64 (Q5)", (127.0, 76.2), ref_at=(132.08, 53.34), val_at=(132.08, 101.6))
        s.wire((109.22, 63.5), d.pin("CLK"))
        s.wire(d.pin("Reset"), (111.76, 71.12), (111.76, 99.06)); s.gnd((111.76, 99.06))
        o = d.pin("Q5")
        for k in [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 11]:
            nc(s, d.pin(f"Q{k}"))
    pwr(s, "+5V", d.pin("VDD")); s.gnd(d.pin("VSS"))
    s.wire(o, (o[0] + 7.62, o[1])); s.label("FB_DIV", (o[0] + 7.62, o[1]))
    note(s, note_txt, (12.7, 114.3))
    return s


def q46():
    return mk_pll("q13_46", "Q13.46 PLL frequency multiplier", "REF_10kHz", "10k", "100nF", "10nF", "4017",
                  "the phase-frequency detector (PC2) pumps charge into R3-C1-C2 until the divided VCO edges line up with the\n"
                  "reference: f_VCO = N × f_ref = 10 × 10 kHz = 100 kHz.  V_c settles at (100 - 60) kHz / 20 kHz/V = 2.0 V\n"
                  "simulated: within 100 Hz after 8.4 ms, final 100.03 kHz, phase error 0.002 cycle")


def q47():
    return mk_pll("q13_47", "Q13.47 PLL loop-filter zero", "REF_10kHz", "0 / 3.3k / 10k", "100nF", "1nF", "4017",
                  "C1 alone (R3 = 0) leaves two integrators in the loop (charge pump + VCO phase): it never settles;\n"
                  "R3 adds a zero: ζ = (R3 C1/2)·ω_n with ω_n = √(I_cp K_v / (N C1)) = 1414 rad/s → 3.3 k: ζ ≈ 0.23, 10 k: ζ ≈ 0.7\n"
                  "C2 (≪ C1) only smooths the charge-pump pulses")


def q48():
    return mk_pll("q13_48", "Q13.48 PLL reference spurs", "REF_10kHz", "10k", "100nF", "0.1/10nF", "4017",
                  "100 nA leaking off the loop-filter node (dirty board, leaky capacitor, charge-pump mismatch) must be\n"
                  "replaced by a short charge-pump pulse every reference cycle: V_c ripples at 10 kHz and the VCO is FM-\n"
                  "modulated (reference spurs).  C2 integrates the pulse: a larger C2 means much less ripple", leak=True)


def q49():
    return mk_pll("q13_49", "Q13.49 PLL lock range", "REF_10kHz", "10k", "100nF", "10nF", "4017",
                  "lock is only possible if N × f_ref lies inside the VCO range (here 60-140 kHz, set by C3, R1, R2):\n"
                  "×10 = 100 kHz locks;  ×15 = 150 kHz can't: the VCO sits at 140 kHz, V_c runs into the rail and the\n"
                  "phase detector cycle-slips forever (drawn with the 4017 for N = 10; N = 15 needs a programmable divider)")


def q50():
    return mk_pll("q13_50", "Q13.50 mains-locked sampling clock", "MAINS_ZC_50Hz", "112k", "1µF", "100nF", "4040",
                  "reference = mains zero-cross pulses (50 Hz); VCO = 64 × f_line = 3.2 kHz sample clock for a power meter;\n"
                  "a narrow loop (≈ 2 Hz) follows slow line-frequency changes (50 → 50.5 Hz) but ignores cycle-to-cycle\n"
                  "zero-cross jitter, so each mains cycle always holds exactly 64 samples (no leakage in the power sums)")


BUILD.update({46: q46, 47: q47, 48: q48, 49: q49, 50: q50})


# ---------------------------------------------------------------------------- Q13.51
def q51():
    s = kisch.Schematic("q13_51", "Q13.51 7-bit LFSR")
    u = s.part("74xx:74HC164", "U1", "74HC164 shift register", (60.96, 63.5), ref_at=(66.04, 48.26), val_at=(66.04, 82.55))
    pwr(s, "+3V3", u.pin("VCC")); s.gnd(u.pin("GND"))
    x = s.part("74xGxx:74LVC1G86", "U2", "XOR (x^7 + x^6)", (101.6, 88.9), rot=180, ref_at=(86.36, 96.52), val_at=(86.36, 99.06))
    gnd_up(s, x.pin("GND")); pwr(s, "+3V3", x.pin("VCC"), rot=180)
    s.wire(u.pin("Q5"), (121.92, 68.58), (121.92, 86.36), x.pin("1"))
    s.wire(u.pin("Q6"), (124.46, 71.12), (124.46, 91.44), x.pin("2"))
    s.wire(x.pin("4"), (45.72, 88.9), (45.72, 63.5), u.pin("DSA"))
    s.wire(u.pin("DSB"), (48.26, 66.04), (48.26, 53.34)); s.wire(u.pin("~{MR}"), (48.26, 58.42)); pwr(s, "+3V3", (48.26, 53.34)); s.dot((48.26, 58.42))
    p = u.pin("CP"); s.wire(p, (38.1, p[1])); s.label("CLK_1MHz", (38.1, p[1]), angle=180, justify="right bottom")
    s.wire((124.46, 71.12), (134.62, 71.12)); s.label("PRBS_OUT", (134.62, 71.12)); s.dot((124.46, 71.12))
    for q in ("Q0", "Q1", "Q2", "Q3", "Q4", "Q7"):
        nc(s, u.pin(q))
    note(s, "a shift register with XOR feedback from stages 6 and 7 cycles through all 2^7 - 1 = 127 non-zero states:\n"
            "a maximal-length sequence with 64 ones and 63 zeros per period, autocorrelation 1 at 0 and 127, -1/127 elsewhere\n"
            "the all-zeros state is a lock-up: ~MR or a seed must never load 0000000", (12.7, 114.3))
    return s


# ---------------------------------------------------------------------------- Q13.52
def q52():
    s = kisch.Schematic("q13_52", "Q13.52 PRBS noise generator")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "PRBS 100 kchip/s (15-bit LFSR)", (17.78, 55.88), ref_at=(15.24, 54.61), val_at=(15.24, 57.15), justify="right")
    r1 = hres(s, "R1", "10k", 30.48, 48.26); c1 = s.part("Device:C", "C1", "3.18nF", (38.1, 55.88))
    r2 = hres(s, "R2", "100k", 48.26, 48.26); c2 = s.part("Device:C", "C2", "318pF", (55.88, 55.88))
    s.wire(v.pin("1"), (17.78, 48.26), r1.pin("1")); s.wire(r1.pin("2"), r2.pin("1")); s.wire((38.1, 48.26), c1.pin("1"))
    s.wire(r2.pin("2"), (63.5, 48.26)); s.wire((55.88, 48.26), c2.pin("1")); s.dot((38.1, 48.26), (55.88, 48.26))
    for c in (c1, c2):
        s.wire(c.pin("2"), (c.pin("2")[0], 63.5)); s.gnd((c.pin("2")[0], 63.5))
    s.wire(v.pin("2"), (17.78, 63.5)); s.gnd((17.78, 63.5))
    u = s.part("Amplifier_Operational:MCP6001-OT", "U1", "buffer", (73.66, 50.8), ref_at=(78.74, 43.18), val_at=(78.74, 58.42))
    s.wire((63.5, 48.26), u.pin("+"))
    s.wire(u.pin("-"), (63.5, 53.34), (63.5, 60.96), (83.82, 60.96), (83.82, 50.8)); s.dot((83.82, 50.8))
    pwr(s, "+5V", u.pin("V+")); s.gnd(u.pin("V-"))
    s.wire(u.pin(""), (93.98, 50.8)); s.label("NOISE_OUT", (93.98, 50.8))
    note(s, "a PRBS clocked at f_c has a flat spectrum up to about f_c/5, falling as sinc² to a null at f_c;\n"
            "a low-pass well below f_c/5 (here two poles at 5 kHz) turns the two-level sequence into nearly Gaussian\n"
            "white noise over 0-5 kHz, repeatable bit for bit (period 32767 chips = 0.33 s)", (12.7, 76.2))
    return s


# ---------------------------------------------------------------------------- Q13.53
def q53():
    s = kisch.Schematic("q13_53", "Q13.53 PRBS eye over a lossy trace")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "PRBS7 1 Gb/s, 1 V", (12.7, 55.88), ref_at=(10.16, 54.61), val_at=(10.16, 57.15), justify="right")
    rs = hres(s, "R1", "50Ω", 22.86, 48.26)
    s.wire(v.pin("1"), (12.7, 48.26), rs.pin("1")); s.wire(v.pin("2"), (12.7, 63.5)); s.gnd((12.7, 63.5))
    x = 26.67; n = 2
    for k in range(3):
        r = hres(s, f"R{n}", "8Ω", x + 7.62, 48.26); n += 1
        l = s.part("Device:L", f"L{k + 1}", "1.5nH", (x + 17.78, 48.26), rot=90, ref_at=(x + 17.78, 44.45), val_at=(x + 17.78, 52.07))
        c = s.part("Device:C", f"C{k + 1}", "0.6pF", (x + 25.4, 55.88))
        s.wire((x, 48.26), r.pin("1")); s.wire(r.pin("2"), l.pin("1")); s.wire(l.pin("2"), (x + 25.4, 48.26), c.pin("1"))
        s.wire(c.pin("2"), (x + 25.4, 63.5)); s.gnd((x + 25.4, 63.5)); s.dot((x + 25.4, 48.26))
        x += 25.4
    rl = s.part("Device:R", "R9", "50Ω term", (x + 7.62, 55.88))
    s.wire((x, 48.26), (x + 15.24, 48.26)); s.wire((x + 7.62, 48.26), rl.pin("1")); s.wire(rl.pin("2"), (x + 7.62, 63.5)); s.gnd((x + 7.62, 63.5))
    s.label("RX", (x + 15.24, 48.26)); s.dot((x + 7.62, 48.26))
    s.text("× 6 sections in the model (each 8 Ω, 1.5 nH, 0.6 pF: lossy 50 Ω trace)", (30.48, 40.64), size=1.27)
    note(s, "a 1010 pattern is a single tone: the channel just attenuates it and the eye looks open.  A PRBS contains long\n"
            "runs and isolated bits, so the lossy channel's slow tail adds inter-symbol interference: the PRBS7 eye is\n"
            "much more closed.  Always qualify links with PRBS (7, 15, 31) — the clock pattern hides ISI", (5.08, 76.2))
    return s


# ---------------------------------------------------------------------------- Q13.54
def q54():
    s = kisch.Schematic("q13_54", "Q13.54 PRBS system identification")
    v = s.part("Simulation_SPICE:VPULSE", "V1", "PRBS ±0.5V, 200 kchip/s", (12.7, 55.88), ref_at=(10.16, 54.61), val_at=(10.16, 57.15), justify="right")
    rs = hres(s, "R1", "20Ω", 25.4, 48.26)
    l = s.part("Device:L", "L1", "1mH", (38.1, 48.26), rot=90, ref_at=(38.1, 44.45), val_at=(38.1, 52.07))
    c = s.part("Device:C", "C1", "253nF", (50.8, 55.88)); rl = s.part("Device:R", "R2", "120Ω", (60.96, 55.88))
    s.wire(v.pin("1"), (12.7, 48.26), rs.pin("1")); s.wire(rs.pin("2"), l.pin("1")); s.wire(l.pin("2"), (71.12, 48.26))
    s.wire((50.8, 48.26), c.pin("1")); s.wire((60.96, 48.26), rl.pin("1")); s.dot((50.8, 48.26), (60.96, 48.26))
    for p in (v.pin("2"), c.pin("2"), rl.pin("2")):
        s.wire(p, (p[0], 63.5)); s.gnd((p[0], 63.5))
    s.label("Y_TO_ADC", (71.12, 48.26))
    s.wire((17.78, 48.26), (17.78, 38.1), (30.48, 38.1)); s.label("X_TO_ADC", (30.48, 38.1)); s.dot((17.78, 48.26))
    note(s, "record the PRBS x and the response y; the cross-correlation of y with x is the impulse response\n"
            "(a PRBS's autocorrelation is almost a delta), and its FFT is the frequency response: one 15 ms run\n"
            "measures 0.5-50 kHz.  Low amplitude, white-ish excitation: safe for systems a swept sine would upset", (5.08, 76.2))
    return s


# ---------------------------------------------------------------------------- Q13.55
def q55():
    s = kisch.Schematic("q13_55", "Q13.55 spread-spectrum buck")
    v = s.part("Simulation_SPICE:VDC", "V1", "12V", (12.7, 55.88), ref_at=(10.16, 54.61), val_at=(10.16, 57.15), justify="right")
    l1 = s.part("Device:L", "L1", "1µH", (25.4, 45.72), rot=90, ref_at=(25.4, 41.91), val_at=(25.4, 49.53))
    c1 = s.part("Device:C", "C1", "10µF", (35.56, 53.34))
    s.wire(v.pin("1"), (12.7, 45.72), l1.pin("1")); s.wire(l1.pin("2"), (43.18, 45.72)); s.wire((35.56, 45.72), c1.pin("1")); s.dot((35.56, 45.72))
    s.wire(c1.pin("2"), (35.56, 63.5)); s.gnd((35.56, 63.5)); s.wire(v.pin("2"), (12.7, 63.5)); s.gnd((12.7, 63.5))
    q = s.part("Device:Q_NMOS", "Q1", "high side", (48.26, 48.26), rot=90, ref_at=(48.26, 39.37), val_at=(48.26, 36.83))
    s.wire(q.pin("G"), (48.26, 58.42)); s.label("PWM_SPREAD", (48.26, 58.42), angle=270, justify="right bottom")
    d = s.part("Device:D_Schottky", "D1", "", (58.42, 55.88), rot=270, ref_at=(62.23, 55.88), hide_val=True)
    l2 = s.part("Device:L", "L2", "10µH", (68.58, 45.72), rot=90, ref_at=(68.58, 41.91), val_at=(68.58, 49.53))
    c2 = s.part("Device:C", "C2", "47µF", (78.74, 53.34)); rl = s.part("Device:R", "R1", "5Ω", (88.9, 53.34))
    s.wire(q.pin("S"), (58.42, 45.72), l2.pin("1")); s.wire((58.42, 45.72), d.pin("K")); s.dot((58.42, 45.72))
    s.wire(d.pin("A"), (58.42, 63.5)); s.gnd((58.42, 63.5))
    s.wire(l2.pin("2"), (96.52, 45.72)); s.wire((78.74, 45.72), c2.pin("1")); s.wire((88.9, 45.72), rl.pin("1")); s.dot((78.74, 45.72), (88.9, 45.72))
    for p in (c2.pin("2"), rl.pin("2")):
        s.wire(p, (p[0], 63.5)); s.gnd((p[0], 63.5))
    s.label("VOUT_5V", (96.52, 45.72))
    note(s, "the switch current pulses at 500 kHz load the input; conducted EMI is measured on the 12 V side.  Dithering the\n"
            "switching period ±5 % with a PRBS spreads each harmonic over a band: the same energy, lower peaks in a\n"
            "9 kHz/120 kHz receiver bandwidth.  Keep the dither rate low enough for the control loop to follow", (5.08, 81.28))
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
