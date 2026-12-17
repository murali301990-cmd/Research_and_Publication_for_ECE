"""KiCad schematics for the 200-question power-supply flash cards (cards with no matching handbook figure).

    python schematics/make_schematics_cards.py            # all built so far
    python schematics/make_schematics_cards.py 5 8 10     # only cards 5, 8, 10

Writes schematics/kicad/pc_N.kicad_sch and the cropped SVG diagrams/schematics/pc_N.svg used by
book/build_power_cards.py.  Card numbers are the question numbers 1..200 of book/power_questions.py.
"""
import sys
from pathlib import Path

import kisch

HERE = Path(__file__).resolve().parent
KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)
U = 2.54


def g(x, y):
    return (round(x * U, 3), round(y * U, 3))


def note(s, txt, at, **kw):
    s.text(txt, at, size=1.27, color=NOTE, italic=True, **kw)


def _ends(p):
    ids = [k for k in ("1", "2") if k in p._pins]
    a, b = (p.pin(k) for k in ids)
    return (a, b)


def V(s, lib, ref, val, x, yt, yb, rot=0, **kw):
    """Vertical two-terminal part centred between rails yt (top) and yb (bottom), wired to both (grid units).
    Pin 1 goes to the top unless rot flips it."""
    p = s.part(lib, ref, val, g(x, (yt + yb) / 2), rot=rot, **kw)
    a, b = sorted(_ends(p), key=lambda q: q[1])
    s.wire(g(x, yt), a)
    s.wire(b, g(x, yb))
    return p


def H(s, lib, ref, val, x1, x2, y, rot=90, **kw):
    """Horizontal two-terminal part centred between x1 and x2 on row y, wired to both ends (grid units).
    rot=90 for R/C/L (pin 1 left); diodes: rot=180 -> anode left, rot=0 -> cathode left."""
    p = s.part(lib, ref, val, g((x1 + x2) / 2, y), rot=rot, **kw)
    a, b = sorted(_ends(p), key=lambda q: q[0])
    s.wire(g(x1, y), a)
    s.wire(b, g(x2, y))
    return p


def W(s, *pts):
    s.wire(*[g(*p) for p in pts])


def dots(s, *pts):
    s.dot(*[g(*p) for p in pts])


def gnd(s, x, y):
    s.gnd(g(x, y))


def lab(s, txt, x, y):
    s.label(txt, g(x, y))


# ============================================================================= 1. passives
def c5():
    s = kisch.Schematic("pc_5", "Card 5: charge sharing between two capacitors")
    V(s, "Device:C", "C1", "10µF @10V", 10, 10, 20)
    H(s, "Switch:SW_SPST", "SW1", "t = 0", 10, 18, 10, rot=0)
    H(s, "Device:R", "R1", "1Ω or 10Ω", 18, 26, 10)
    V(s, "Device:C", "C2", "10µF @0V", 26, 10, 20)
    W(s, (10, 20), (26, 20)); gnd(s, 18, 20); dots(s, (18, 20))
    note(s, "Both end at 5 V: E = 2 × ½·10µ·5² = 250 µJ of the 500 µJ\n"
            "Half the energy is always lost in R, whatever its value", g(6, 25))
    return s


def c8():
    s = kisch.Schematic("pc_8", "Card 8: RC timing with C0G vs X7R vs Y5V")
    V(s, "Simulation_SPICE:VPULSE", "V1", "0→5V step", 6, 10, 22)
    H(s, "Device:R", "R1", "10k", 6, 14, 10)
    V(s, "Device:C", "C1", "10nF C0G", 14, 10, 22)
    W(s, (14, 10), (22, 10)); V(s, "Device:C", "C2", "10nF X7R", 22, 10, 22)
    W(s, (22, 10), (30, 10)); V(s, "Device:C", "C3", "10nF Y5V", 30, 10, 22)
    W(s, (6, 22), (30, 22)); gnd(s, 6, 22); dots(s, (14, 10), (22, 10), (14, 22), (22, 22))
    note(s, "(one capacitor at a time)\nAt 5 V bias and 85 °C: C0G 10 nF, X7R ≈ 6 nF, Y5V ≈ 1.5 nF\n"
            "so τ = RC (and any timer or filter corner) moves by up to 7×", g(4, 27))
    return s


def c10():
    s = kisch.Schematic("pc_10", "Card 10: MLCC microphonics on a high-impedance node")
    V(s, "Simulation_SPICE:VDC", "V1", "5V bias", 6, 10, 24)
    H(s, "Device:R", "R1", "100k (or 100Ω)", 6, 16, 10)
    V(s, "Simulation_SPICE:VSIN", "V2", "piezo 2mV 1kHz", 16, 10, 18)
    V(s, "Device:C", "C1", "1µF X7R", 16, 18, 24)
    W(s, (16, 10), (26, 10)); V(s, "Device:R", "R2", "1M ADC/amp", 26, 10, 24)
    W(s, (6, 24), (26, 24)); gnd(s, 6, 24); dots(s, (16, 10), (16, 24))
    lab(s, "VOUT", 20, 10)
    note(s, "Vibration bends the X7R dielectric: it acts like a small voltage source in series\n"
            "Fix: C0G/film, lower node impedance, soft-termination or smaller case MLCC", g(4, 29))
    return s


def c11():
    s = kisch.Schematic("pc_11", "Card 11: electrolytic bulk capacitor, new vs aged")
    V(s, "Simulation_SPICE:VSIN", "V1", "12Vrms 50Hz", 6, 10, 24)
    H(s, "Device:D", "D1", "bridge (FW)", 6, 14, 10, rot=180)
    V(s, "Device:C_Polarized", "C1", "1000µF", 14, 10, 18)
    V(s, "Device:R", "R1", "ESR 50mΩ→0.3Ω", 14, 18, 24)
    W(s, (14, 10), (24, 10)); V(s, "Simulation_SPICE:IDC", "I1", "1A load", 24, 10, 24)
    W(s, (6, 24), (24, 24)); gnd(s, 6, 24); dots(s, (14, 10), (14, 24))
    lab(s, "VBULK", 17, 10)
    note(s, "Life doubles per 10 °C cooler (Arrhenius): L = L0·2^((T0−T)/10)\n"
            "Aged: C −20 %, ESR ×4-6 → more ripple → more heat → faster drying", g(4, 29))
    return s


def c12():
    s = kisch.Schematic("pc_12", "Card 12: RC differentiator vs RC integrator")
    V(s, "Simulation_SPICE:VPULSE", "V1", "0/5V 1kHz", 6, 10, 22)
    W(s, (6, 10), (6, 6), (12, 6)); H(s, "Device:C", "C1", "1nF", 12, 20, 6)
    V(s, "Device:R", "R1", "10k", 20, 6, 22); W(s, (20, 6), (23, 6)); lab(s, "VDIFF", 23, 6)
    H(s, "Device:R", "R2", "100k", 6, 13, 10)
    V(s, "Device:C", "C2", "100nF", 13, 10, 22); W(s, (13, 10), (16, 10)); lab(s, "VINT", 16, 10)
    W(s, (6, 22), (20, 22)); dots(s, (13, 22)); gnd(s, 6, 22); dots(s, (6, 10), (20, 22))
    note(s, "Differentiator: output across R, τ = 10 µs ≪ T/2 = 500 µs → spikes\n"
            "Integrator: output across C, τ = 10 ms ≫ T/2 → small triangle", g(4, 27))
    return s


def c14():
    s = kisch.Schematic("pc_14", "Card 14: what cannot jump at t = 0+")
    V(s, "Simulation_SPICE:VPULSE", "V1", "10V step", 6, 10, 22)
    W(s, (6, 10), (6, 6), (12, 6)); H(s, "Device:R", "R1", "1k", 12, 20, 6)
    V(s, "Device:C", "C1", "1µF", 20, 6, 22); W(s, (20, 6), (23, 6)); lab(s, "VC", 23, 6)
    H(s, "Device:R", "R2", "1k", 6, 13, 10)
    V(s, "Device:L", "L1", "1H", 13, 10, 22); W(s, (13, 10), (16, 10)); lab(s, "VL", 16, 10)
    W(s, (6, 22), (20, 22)); dots(s, (13, 22)); gnd(s, 6, 22); dots(s, (6, 10), (20, 22))
    note(s, "Capacitor: V_C continuous, i_C jumps to V/R = 10 mA\n"
            "Inductor: i_L continuous (0), V_L jumps to the full 10 V", g(4, 27))
    return s


def c17():
    s = kisch.Schematic("pc_17", "Card 17: DC on a transformer primary")
    V(s, "Simulation_SPICE:VDC", "V1", "12V DC", 6, 10, 24)
    H(s, "Switch:SW_SPST", "SW1", "t = 1 ms", 6, 14, 10, rot=0)
    H(s, "Device:R", "R1", "Rw 2Ω", 14, 22, 10)
    t = s.part("Device:Transformer_1P_1S", "T1", "Lm 100mH 1:1", g(32, 14))
    s.wire(g(22, 10), t.pin("AA"))
    s.wire(t.pin("AB"), g(28, 24)); W(s, (6, 24), (28, 24))
    V(s, "Device:R", "R2", "1k", 42, 12, 16)
    s.wire(t.pin("SB"), g(42, 12)); s.wire(t.pin("SA"), g(42, 16))
    gnd(s, 6, 24)
    note(s, "Primary current ramps (di/dt = V/Lm) until only Rw limits it: 6 A → core saturates, winding burns\n"
            "Secondary sees only the switching edge: a transformer passes changes, not DC", g(4, 29))
    return s


def c20():
    s = kisch.Schematic("pc_20", "Card 20: anti-resonance of 100 nF ∥ 1 nF")
    V(s, "Simulation_SPICE:VSIN", "V1", "AC sweep", 6, 10, 26)
    H(s, "Device:R", "R0", "50Ω", 6, 14, 10)
    V(s, "Device:C", "C1", "100nF", 14, 10, 15)
    V(s, "Device:L", "L1", "ESL 1nH", 14, 15, 21)
    V(s, "Device:R", "R1", "ESR 10mΩ", 14, 21, 26)
    W(s, (14, 10), (24, 10))
    V(s, "Device:C", "C2", "1nF", 24, 10, 15)
    V(s, "Device:L", "L2", "ESL 1nH", 24, 15, 21)
    V(s, "Device:R", "R2", "ESR 50mΩ", 24, 21, 26)
    W(s, (6, 26), (24, 26)); gnd(s, 6, 26); dots(s, (14, 10), (14, 26))
    lab(s, "PDN", 17, 10)
    note(s, "Between the two SRFs (16 MHz and 160 MHz) 100 nF looks inductive and 1 nF capacitive:\n"
            "they form a parallel LC → impedance peak (anti-resonance) near 110 MHz", g(4, 31))
    return s


# ============================================================================= 2. diodes & protection
def c21():
    s = kisch.Schematic("pc_21", "Card 21: diode forward voltage vs temperature")
    V(s, "Simulation_SPICE:IDC", "I1", "1mA", 6, 10, 20, rot=180)
    W(s, (6, 10), (16, 10))
    V(s, "Device:D", "D1", "1N4148", 16, 10, 20, rot=90)
    W(s, (6, 20), (16, 20)); gnd(s, 6, 20); lab(s, "VF", 18, 10); W(s, (16, 10), (18, 10))
    note(s, "V_F ≈ 0.62 V at 25 °C, falls about 2 mV/°C\n"
            "Same diode at 125 °C: ≈ 0.42 V (used as a temperature sensor)", g(4, 25))
    return s


def c23():
    s = kisch.Schematic("pc_23", "Card 23: PN vs Schottky vs ultrafast in a buck freewheel position")
    V(s, "Simulation_SPICE:VDC", "V1", "24V", 6, 10, 22)
    H(s, "Switch:SW_SPST", "Q1", "200kHz", 6, 14, 10, rot=0)
    H(s, "Device:L", "L1", "47µH", 14, 22, 10)
    V(s, "Device:D_Schottky", "D1", "PN / SBR / UF", 14, 10, 22, rot=270)
    W(s, (22, 10), (28, 10)); V(s, "Device:C", "C1", "100µF", 28, 10, 22)
    W(s, (28, 10), (34, 10)); V(s, "Device:R", "R1", "5Ω", 34, 10, 22)
    W(s, (6, 22), (34, 22)); gnd(s, 6, 22); dots(s, (14, 10), (14, 22), (28, 10), (28, 22))
    note(s, "PN: V_F 0.9 V, t_rr ~ 2 µs     Schottky: V_F 0.45 V, t_rr ≈ 0, high leakage\n"
            "Ultrafast PN: V_F 1.0 V, t_rr 25-50 ns (for > 200 V)", g(4, 27))
    return s


def c24():
    s = kisch.Schematic("pc_24", "Card 24: diode reverse recovery at switch turn-on")
    V(s, "Simulation_SPICE:VDC", "V1", "48V", 6, 10, 22)
    H(s, "Device:R", "R1", "Q1 (on)", 6, 14, 10)
    V(s, "Device:D", "D1", "freewheel", 14, 10, 22, rot=270)
    W(s, (14, 10), (24, 10)); V(s, "Simulation_SPICE:IDC", "I1", "10A (L)", 24, 10, 22, rot=180)
    W(s, (6, 22), (24, 22)); gnd(s, 6, 22); dots(s, (14, 10), (14, 22))
    lab(s, "SW", 16, 10)
    note(s, "When Q1 turns on, D1's stored charge must be swept out first:\n"
            "Q1 carries I_L + I_rr while V_DS is still high → extra loss ≈ Q_rr·V·f_sw + EMI ringing", g(4, 27))
    return s


def c25():
    s = kisch.Schematic("pc_25", "Card 25: Schottky leakage thermal runaway")
    V(s, "Simulation_SPICE:VDC", "V1", "40V reverse", 6, 10, 20)
    W(s, (6, 10), (16, 10))
    V(s, "Device:D_Schottky", "D1", "SS54 (40V)", 16, 10, 20, rot=270)
    W(s, (6, 20), (16, 20)); gnd(s, 6, 20)
    note(s, "P = V_R·I_R(T), I_R doubles every ~10 °C, T_J = T_A + P·θ_JA\n"
            "If d(P·θ)/dT > 1 the loop has no stable point: runaway\n"
            "Fix: copper (lower θ), higher-V_R part, or a low-leakage (trench) Schottky", g(4, 25))
    return s


def c29():
    s = kisch.Schematic("pc_29", "Card 29: zener temperature coefficient")
    V(s, "Simulation_SPICE:VDC", "V1", "15V", 6, 10, 20)
    H(s, "Device:R", "R1", "1k", 6, 14, 10)
    V(s, "Device:D_Zener", "D1", "3.3V / 5.6V / 12V", 14, 10, 20, rot=270)
    W(s, (6, 20), (14, 20)); gnd(s, 6, 20); lab(s, "VZ", 16, 10); W(s, (14, 10), (16, 10))
    note(s, "< 5 V: Zener (tunnelling) effect, tempco negative (≈ −2 mV/K at 3.3 V)\n"
            "> 6 V: avalanche, tempco positive (≈ +8 mV/K at 12 V)\n"
            "5.6-6.2 V: the two cancel → near-zero drift", g(4, 25))
    return s


def c30():
    s = kisch.Schematic("pc_30", "Card 30: zener vs TVS under a surge")
    V(s, "Simulation_SPICE:IPULSE", "I1", "8/20µs 20A", 6, 10, 22, rot=180)
    W(s, (6, 10), (24, 10))
    V(s, "Device:D_Zener", "D1", "5.6V 0.5W zener", 14, 10, 22, rot=270)
    V(s, "Device:D_Zener", "D2", "SMBJ5.0A uni TVS", 24, 10, 22, rot=270)
    W(s, (6, 22), (24, 22)); gnd(s, 6, 22); lab(s, "VCLAMP", 16, 10); dots(s, (14, 10), (14, 22))
    note(s, "(one device at a time)  Zener: precise voltage, small die, R_dyn ~ 5 Ω → 100 V+ at 20 A\n"
            "TVS: large junction built for pulse energy, clamps ≈ 9 V at 20 A", g(4, 27))
    return s


def c31():
    s = kisch.Schematic("pc_31", "Card 31: unidirectional vs bidirectional TVS")
    V(s, "Simulation_SPICE:VSIN", "V1", "±12V bus", 6, 10, 22)
    H(s, "Device:R", "R1", "100Ω", 6, 14, 10)
    W(s, (14, 10), (24, 10))
    V(s, "Device:D_Zener", "D1", "uni TVS 15V", 14, 10, 22, rot=270)
    V(s, "Device:D_TVS", "D2", "bi 15V", 24, 10, 22, rot=90)
    W(s, (6, 22), (24, 22)); gnd(s, 6, 22); lab(s, "LINE", 16, 10); dots(s, (14, 10), (14, 22))
    note(s, "(one device at a time)  Uni: blocks positive, conducts like a diode at −0.7 V\n"
            "→ clips any line that swings negative (RS-485, CAN, AC)  Bi: ±15 V symmetrical", g(4, 27))
    return s


def c32():
    s = kisch.Schematic("pc_32", "Card 32: TVS V_RWM, V_BR, V_C")
    V(s, "Simulation_SPICE:VDC", "V1", "24V rail", 6, 10, 22)
    H(s, "Device:R", "R1", "2Ω source", 6, 16, 10)
    W(s, (16, 10), (26, 10))
    V(s, "Device:D_Zener", "D1", "SMBJ26A uni TVS", 16, 10, 22, rot=270)
    V(s, "Device:R", "R2", "ECU (36V max)", 26, 10, 22)
    W(s, (6, 22), (26, 22)); gnd(s, 6, 22); dots(s, (16, 10), (16, 22))
    note(s, "V_RWM 26 V ≥ max normal rail (leakage < 1 µA)\n"
            "V_BR 28.9-31.9 V at 1 mA (starts conducting)\n"
            "V_C 42.1 V at I_PP 14.3 A: what the load really sees", g(4, 27))
    return s


def c33():
    s = kisch.Schematic("pc_33", "Card 33: ESD diode placement at the connector")
    V(s, "Simulation_SPICE:IPULSE", "I1", "IEC 8kV (30A, 1ns)", 6, 10, 22, rot=180)
    W(s, (6, 10), (12, 10))
    V(s, "Device:D_TVS", "D1", "ESD at connector", 12, 10, 16, rot=90)
    V(s, "Device:L", "L1", "via 0.5nH", 12, 16, 22)
    H(s, "Device:L", "L2", "trace 10nH", 12, 22, 10)
    V(s, "Device:D_TVS", "D2", "IC internal clamp", 22, 10, 22, rot=90)
    W(s, (6, 22), (22, 22)); gnd(s, 6, 22); dots(s, (12, 10), (12, 22))
    W(s, (22, 10), (25, 10)); lab(s, "IC_PIN", 25, 10)
    note(s, "Close to the connector: the trace inductance now works for you (it blocks the IC)\n"
            "Far away: L·di/dt of the trace and ground via adds tens of volts at the IC pin", g(4, 27))
    return s


def c34():
    s = kisch.Schematic("pc_34", "Card 34: ideal-diode controller vs Schottky")
    V(s, "Simulation_SPICE:VPULSE", "V1", "12V, dips to 0", 6, 10, 24)
    q = s.part("Device:Q_NMOS", "Q1", "5mΩ", g(18, 9), rot=270, ref_at=g(21, 6), val_at=g(21, 7))
    W(s, (6, 10), (16, 10)); W(s, (20, 10), (32, 10))
    s.wire(q.pin("G"), g(18, 5)); lab(s, "GATE", 18, 5)
    W(s, (12, 10), (12, 8)); lab(s, "VIN", 12, 8); W(s, (24, 10), (24, 8)); lab(s, "VOUT", 24, 8)
    u = s.part("Comparator:LMV331", "U1", "ideal-diode controller", g(18, 18))
    s.wire(u.pin("+"), g(12, 17)); lab(s, "VIN", 12, 17)
    s.wire(u.pin("-"), g(12, 19)); lab(s, "VOUT", 12, 19)
    s.wire(u.pin("4"), g(24, 18)); lab(s, "GATE", 24, 18)
    s.wire(u.pin("V+"), g(17, 14)); lab(s, "VIN", 17, 14)
    s.wire(u.pin("V-"), g(17, 24))
    V(s, "Device:C", "C1", "470µF", 32, 10, 24)
    W(s, (32, 10), (38, 10)); V(s, "Simulation_SPICE:IDC", "I1", "5A", 38, 10, 24, rot=180)
    W(s, (6, 24), (38, 24)); gnd(s, 6, 24); dots(s, (12, 10), (24, 10), (32, 10), (32, 24), (17, 24))
    note(s, "Body diode points VIN → VOUT. The controller drives GATE high while VIN > VOUT\n"
            "(regulating V_DS ≈ 20-30 mV) and pulls it low within µs when current reverses\n"
            "5 A: Schottky 0.45 V → 2.3 W;  FET 5 mΩ → 0.125 W", g(4, 29))
    return s


def c35():
    s = kisch.Schematic("pc_35", "Card 35: zener + SCR overvoltage crowbar")
    V(s, "Simulation_SPICE:VPULSE", "V1", "5V → 8V fault", 6, 10, 26)
    H(s, "Device:Fuse", "F1", "2A", 6, 14, 10)
    W(s, (14, 10), (32, 10))
    V(s, "Device:D_Zener", "D1", "6.2V", 20, 10, 18, rot=270)
    V(s, "Device:R", "R1", "100Ω", 20, 18, 26)
    scr = s.part("Device:Q_SCR_AKG", "Q1", "SCR", g(26, 18))
    s.wire(scr.pin("A"), g(26, 10)); s.wire(scr.pin("K"), g(26, 26))
    s.wire(scr.pin("G"), g(20, 19));
    V(s, "Device:R", "R2", "load", 32, 10, 26)
    W(s, (6, 26), (32, 26)); gnd(s, 6, 26); dots(s, (20, 10), (26, 10), (20, 26), (26, 26), (20, 19))
    note(s, "Rail > 6.2 V + 0.7 V → zener current fires the SCR → rail shorted\n"
            "→ fuse blows; the SCR latches until power is removed", g(4, 31))
    return s


def c36():
    s = kisch.Schematic("pc_36", "Card 36: PTC resettable fuse vs eFuse")
    V(s, "Simulation_SPICE:VDC", "V1", "12V", 6, 10, 22)
    H(s, "Device:Polyfuse", "F1", "PTC 1.1A hold", 6, 16, 10)
    H(s, "Switch:SW_SPST", "SW1", "short at 1s", 16, 26, 10, rot=0)
    V(s, "Device:R", "R1", "0.1Ω (short)", 26, 10, 22)
    W(s, (6, 22), (26, 22)); gnd(s, 6, 22)
    note(s, "PTC trips by self-heating: 100s of ms to seconds, leaks ~100 mA hot,\n"
            "resistance after reset stays higher, I_trip drifts with ambient\n"
            "eFuse: µs current limit, programmable, reports the fault", g(4, 27))
    return s


def c38():
    s = kisch.Schematic("pc_38", "Card 38: MOV across the mains input")
    V(s, "Simulation_SPICE:VSIN", "V1", "230Vrms + 2kV surge", 6, 10, 22)
    H(s, "Device:Fuse", "F1", "T2A", 6, 14, 10)
    H(s, "Device:R", "R1", "2Ω line", 14, 20, 10)
    W(s, (20, 10), (30, 10))
    V(s, "Device:Varistor", "RV1", "S14K275", 20, 10, 22)
    V(s, "Device:R", "R2", "SMPS input", 30, 10, 22)
    W(s, (6, 22), (30, 22)); gnd(s, 6, 22); dots(s, (20, 10), (20, 22))
    note(s, "MOV: ZnO grains, clamps ~ 710 V at 50 A, absorbs joules\n"
            "Each big surge punctures grain boundaries: V_1mA drops, leakage rises\n"
            "→ eventually conducts at mains peak, overheats: always fuse it (thermal fuse)", g(4, 27))
    return s


# ============================================================================= 3-5. transistors, op-amps, LDOs (batch 2)
def c42():
    s = kisch.Schematic("pc_42", "Card 42: saturated NPN switch")
    V(s, "Simulation_SPICE:VPULSE", "V2", "0/5V drive", 6, 16, 22)
    H(s, "Device:R", "RB", "4.7k", 6, 18, 16)
    s.part("Device:Q_NPN", "Q1", "NPN", g(20, 16), ref_at=g(23, 15), val_at=g(23, 17))
    V(s, "Device:R", "RC", "1k", 21, 6, 14)
    W(s, (21, 18), (21, 22)); W(s, (21, 14), (25, 14)); lab(s, "VCE", 25, 14)
    V(s, "Simulation_SPICE:VDC", "V1", "12V", 30, 6, 22)
    W(s, (21, 6), (30, 6)); W(s, (6, 22), (30, 22)); gnd(s, 6, 22); dots(s, (21, 14), (21, 22))
    note(s, "Saturated: B-E and B-C both forward biased\n"
            "V_CE(sat) = V_BE − V_BC ≈ 0.70 − 0.55 = 0.15 V  (forced β = I_C/I_B ≈ 12/4.4·0.94 ≈ 13)", g(4, 27))
    return s


def c52():
    s = kisch.Schematic("pc_52", "Card 52: N-channel low-side vs P-channel high-side switch")
    V(s, "Simulation_SPICE:VDC", "V1", "12V", 6, 6, 24)
    V(s, "Device:R", "R1", "load", 14, 6, 16)
    s.part("Device:Q_NMOS", "Q1", "N-ch 10mΩ", g(13, 18), ref_at=g(16, 17), val_at=g(16, 19))
    W(s, (14, 20), (14, 24)); W(s, (11, 18), (9, 18)); lab(s, "G1", 9, 18)
    s.part("Device:Q_PMOS", "Q2", "P-ch 10mΩ", g(27, 11), rot=180, ref_at=g(30, 9), val_at=g(30, 13))
    W(s, (26, 6), (26, 9)); W(s, (29, 11), (31, 11)); lab(s, "G2", 31, 11)
    V(s, "Device:R", "R2", "load", 26, 13, 24)
    W(s, (6, 6), (26, 6)); W(s, (6, 24), (26, 24)); gnd(s, 6, 24); dots(s, (14, 6), (14, 24))
    note(s, "Same 10 mΩ: R_DS(on) ∝ 1/(µ·area) and µ_n ≈ 2.5·µ_p\n"
            "→ the P-channel die is ~2.5× larger: more Q_g, more C_iss, higher price", g(4, 29))
    return s


def c57():
    s = kisch.Schematic("pc_57", "Card 57: Darlington low-side switch")
    V(s, "Simulation_SPICE:VPULSE", "V2", "0/5V drive", 6, 14, 24)
    H(s, "Device:R", "RB", "10k", 6, 16, 14)
    s.part("Device:Q_NPN", "Q1", "driver", g(18, 14), ref_at=g(14, 11), val_at=g(14, 12))
    s.part("Device:Q_NPN", "Q2", "output", g(21, 18), ref_at=g(24, 17), val_at=g(24, 19))
    W(s, (19, 16), (19, 18)); W(s, (19, 12), (19, 10), (22, 10)); W(s, (22, 16), (22, 10))
    V(s, "Device:R", "RL", "10Ω", 22, 6, 10); W(s, (22, 20), (22, 24))
    W(s, (22, 10), (26, 10)); lab(s, "VCE", 26, 10)
    V(s, "Simulation_SPICE:VDC", "V1", "12V", 30, 6, 24)
    W(s, (22, 6), (30, 6)); W(s, (6, 24), (30, 24)); gnd(s, 6, 24); dots(s, (22, 10), (22, 24))
    note(s, "β ≈ β1·β2 but V_BE ≈ 1.3 V, and Q2 can't saturate:\n"
            "V_CE ≥ V_CE(sat)1 + V_BE2 ≈ 0.9 V → 1 A dissipates 0.9 W (single BJT: 0.2 W)\n"
            "Turn-off is slow: Q2's base charge has no path out except leakage", g(4, 29))
    return s


def _opamp_supply(s, x=32):
    V(s, "Simulation_SPICE:VDC", "V9", "+5V", x, 8, 24)
    W(s, (x, 8), (x + 2, 8)); lab(s, "VCC", x + 2, 8); gnd(s, x, 24)


def c66():
    s = kisch.Schematic("pc_66", "Card 66: follower driven beyond its input common-mode range")
    u = s.part("Simulation_SPICE:OPAMP", "U1", "old JFET op-amp", g(20, 14))
    V(s, "Simulation_SPICE:VSIN", "V1", "0→6V sine", 8, 13, 24); W(s, (8, 13), (17, 13)); gnd(s, 8, 24)
    s.wire(u.pin("5"), g(25, 14), g(25, 20), g(15, 20), g(15, 15), u.pin("-"))
    W(s, (25, 14), (28, 14)); lab(s, "VOUT", 28, 14); dots(s, (25, 14))
    s.wire(u.pin("V+"), g(19, 9)); lab(s, "VCC", 19, 9)
    s.wire(u.pin("V-"), g(19, 18)); gnd(s, 19, 18)
    _opamp_supply(s)
    note(s, "Input CM range here: 0 … V_CC − 1.5 V. Above it an input transistor saturates\n"
            "and the output jumps to the opposite rail (phase reversal); in a loop it can latch.\n"
            "Fix: clamp the input, or use a part specified 'no phase reversal' (rail-to-rail input)", g(4, 28))
    return s


def c76():
    s = kisch.Schematic("pc_76", "Card 76: general-purpose op-amp used open-loop as a comparator")
    u = s.part("Simulation_SPICE:OPAMP", "U1", "GP op-amp, 1MHz", g(20, 14))
    V(s, "Simulation_SPICE:VPULSE", "V1", "2.5V ± 10mV", 8, 13, 24); W(s, (8, 13), (17, 13))
    V(s, "Simulation_SPICE:VDC", "V2", "2.5V ref", 14, 15, 24); s.wire(g(14, 15), u.pin("-"))
    W(s, (8, 24), (14, 24)); gnd(s, 8, 24)
    s.wire(u.pin("5"), g(27, 14)); lab(s, "VOUT", 27, 14)
    s.wire(u.pin("V+"), g(19, 9)); lab(s, "VCC", 19, 9)
    s.wire(u.pin("V-"), g(19, 18)); gnd(s, 19, 18)
    _opamp_supply(s)
    note(s, "Op-amp: compensated (slow), saturates internally when overdriven → µs recovery,\n"
            "slew-rate limited edges, output not logic-compatible.\n"
            "A real comparator: ns delay, no compensation, open-drain / push-pull logic output", g(4, 28))
    return s


def _ldo(s, title_vin="VIN 5V", pulse=False, cout=("C1", "10µF"), esr=None, load=("Device:R", "RL", "load"),
         cff=False, vref="1.2V bandgap"):
    """Common LDO drawing: PMOS pass, error amp, divider, output cap (+ESR), load."""
    V(s, "Simulation_SPICE:VPULSE" if pulse else "Simulation_SPICE:VDC", "V1", title_vin, 6, 10, 26)
    s.part("Device:Q_PMOS", "Q1", "pass", g(16, 9), rot=270, ref_at=g(18, 6), val_at=g(18, 7))
    W(s, (6, 10), (14, 10)); W(s, (18, 10), (36, 10))
    W(s, (16, 7), (16, 5)); lab(s, "GATE", 16, 5)
    W(s, (10, 10), (10, 8)); lab(s, "VIN", 10, 8)
    V(s, "Device:R", "R1", "R1", 24, 10, 18); V(s, "Device:R", "R2", "R2", 24, 18, 26)
    if cff:
        V(s, "Device:C", "CFF", "C_FF", 21, 10, 18, ref_at=g(18, 13), val_at=g(18, 15)); W(s, (21, 18), (24, 18)); dots(s, (21, 10))
    W(s, (24, 18), (26, 18)); lab(s, "FB", 26, 18)
    if esr:
        V(s, "Device:C", cout[0], cout[1], 29, 10, 18); V(s, "Device:R", "RESR", esr, 29, 18, 26)
    else:
        V(s, "Device:C", cout[0], cout[1], 29, 10, 26)
    V(s, load[0], load[1], load[2], 36, 10, 26)
    W(s, (32, 10), (32, 8)); lab(s, "VOUT", 32, 8)
    u = s.part("Simulation_SPICE:OPAMP", "U1", "error amp", g(14, 19))
    s.wire(u.pin("+"), g(9, 18)); lab(s, "FB", 9, 18)
    V(s, "Simulation_SPICE:VDC", "V2", vref, 8, 21, 26); s.wire(g(8, 21), g(8, 20), u.pin("-"))
    s.wire(u.pin("5"), g(19, 19)); lab(s, "GATE", 19, 19)
    s.wire(u.pin("V+"), g(13, 14)); lab(s, "VIN", 13, 14)
    s.wire(u.pin("V-"), g(13, 26))
    W(s, (6, 26), (36, 26)); gnd(s, 6, 26)
    dots(s, (10, 10), (24, 10), (29, 10), (32, 10), (8, 26), (13, 26), (24, 26), (29, 26))
    return s


def c81():
    s = _ldo(kisch.Schematic("pc_81", "Card 81: inside an LDO"), title_vin="VIN ramp", pulse=True)
    note(s, "Error amp drives the pass FET until FB = V_REF:  V_OUT = V_REF·(1 + R1/R2) = 3.3 V\n"
            "The pass element drops V_IN − V_OUT as heat:  P = (V_IN − V_OUT)·I_OUT + V_IN·I_Q\n"
            "Below V_OUT + V_DO the FET is fully on and V_OUT just follows V_IN (dropout)", g(4, 31))
    return s


def c82():
    s = kisch.Schematic("pc_82", "Card 82: PMOS vs NMOS pass element")
    V(s, "Simulation_SPICE:VDC", "V1", "VIN", 6, 10, 20)
    s.part("Device:Q_PMOS", "Q1", "PMOS pass", g(12, 9), rot=270, ref_at=g(14, 6), val_at=g(14, 7))
    W(s, (6, 10), (10, 10)); W(s, (14, 10), (18, 10)); W(s, (12, 7), (12, 5)); lab(s, "EA_OUT", 12, 5)
    V(s, "Device:R", "RL1", "load", 18, 10, 20); W(s, (6, 20), (18, 20)); gnd(s, 6, 20)
    V(s, "Simulation_SPICE:VDC", "V2", "VIN", 24, 10, 20)
    s.part("Device:Q_NMOS", "Q2", "NMOS pass", g(30, 11), rot=90, ref_at=g(32, 7), val_at=g(32, 8))
    W(s, (24, 10), (28, 10)); W(s, (32, 10), (36, 10)); W(s, (30, 13), (30, 15)); lab(s, "VBIAS_DRIVE", 30, 15)
    V(s, "Device:R", "RL2", "load", 36, 10, 20); W(s, (24, 20), (36, 20)); gnd(s, 24, 20)
    note(s, "Dropout:  NPN Darlington ≈ 2 V (V_BE·2 + V_CE)   PNP ≈ 0.3-0.5 V (V_CE(sat), high I_GND)\n"
            "PMOS ≈ I·R_DS(on) (tiny I_Q, gate takes no DC)   NMOS: lowest V_DO, fastest, but its gate\n"
            "must sit above V_OUT + V_GS → needs a bias rail or charge pump (VBIAS)", g(4, 25))
    return s


def c84():
    s = kisch.Schematic("pc_84", "Card 84: PNP LDO base current flows out of the GND pin")
    V(s, "Simulation_SPICE:VDC", "V1", "VIN", 6, 12, 24)
    s.part("Device:Q_PNP", "Q1", "PNP pass", g(14, 11), rot=270, ref_at=g(16, 8), val_at=g(16, 9))
    W(s, (6, 12), (12, 12)); W(s, (16, 12), (30, 12)); W(s, (14, 9), (14, 7)); lab(s, "BASE", 14, 7)
    V(s, "Device:C", "C1", "10µF", 24, 12, 24); V(s, "Device:R", "RL", "load", 30, 12, 24)
    V(s, "Simulation_SPICE:IDC", "I1", "I_B = I_OUT/β → GND pin", 38, 8, 24); lab(s, "BASE", 38, 8)
    W(s, (6, 24), (38, 24)); gnd(s, 6, 24); dots(s, (24, 12), (24, 24), (30, 24))
    note(s, "I_GND = I_Q + I_OUT/β.  Near dropout the PNP saturates, β falls from ~100 to ~10,\n"
            "and the error amp pulls ever more base current: I_GND spikes to 10-50 mA", g(4, 29))
    return s


def c86():
    s = _ldo(kisch.Schematic("pc_86", "Card 86: LDO output capacitor ESR in the loop"),
             cout=("C1", "10µF"), esr="ESR 2mΩ / 0.5Ω / 5Ω")
    note(s, "ESR adds a zero f_z = 1/(2π·ESR·C_OUT) that gives back phase near crossover.\n"
            "Too low (ceramic, mΩ): no zero → oscillation.  Too high: zero too low, HF gain stays up\n"
            "→ crossover moves out to the next pole, and the load step is ESR·ΔI larger", g(4, 31))
    return s


def c87():
    s = _ldo(kisch.Schematic("pc_87", "Card 87: ceramic capacitor on an LDO that wants ESR"),
             cout=("C1", "10µF X7R"), esr="R_S 0Ω → 0.5Ω (fix)")
    note(s, "Ceramic ESR ≈ 2 mΩ is far below the LDO's stable window (e.g. 0.1-5 Ω):\n"
            "the compensating zero is gone and the output rings or oscillates.\n"
            "Fix: an any-cap LDO, a 0.2-1 Ω resistor in series with the ceramic, or the specified tantalum", g(4, 31))
    return s


def c89():
    s = kisch.Schematic("pc_89", "Card 89: sharing LDO heat with a series resistor")
    V(s, "Simulation_SPICE:VDC", "V1", "12V", 6, 10, 22)
    H(s, "Device:R", "RS", "15Ω 2W", 6, 14, 10)
    u = s.part("Regulator_Linear:AMS1117-3.3", "U1", "LDO 3.3V", g(20, 10), ref_at=g(20, 6), val_at=g(20, 7))
    s.wire(g(14, 10), u.pin("VI")); s.wire(u.pin("VO"), g(32, 10)); s.wire(u.pin("GND"), g(20, 22))
    V(s, "Device:C", "C1", "10µF", 26, 10, 22)
    V(s, "Simulation_SPICE:IDC", "I1", "0→0.4A", 32, 10, 22, rot=180)
    W(s, (14, 10), (14, 7)); lab(s, "VLDO_IN", 14, 7)
    W(s, (6, 22), (32, 22)); gnd(s, 6, 22); dots(s, (14, 10), (26, 10), (20, 22), (26, 22))
    note(s, "R ≤ (V_IN,min − V_OUT − V_DO)/I_max = (12 − 3.3 − 1.1)/0.4 ≈ 19 Ω → use 15 Ω\n"
            "At 0.4 A: resistor 2.4 W, LDO (12 − 6 − 3.3)·0.4 = 1.1 W, instead of 3.5 W all in the LDO", g(4, 27))
    return s


def c90():
    s = _ldo(kisch.Schematic("pc_90", "Card 90: line and load regulation"), title_vin="VIN step", pulse=True,
             load=("Simulation_SPICE:IPULSE", "I1", "1→500mA step"))
    note(s, "Line regulation = ΔV_OUT/ΔV_IN at fixed load (mV/V)\n"
            "Load regulation = ΔV_OUT/ΔI_OUT at fixed V_IN (mV/A): set by loop gain and by the\n"
            "copper between the regulator's sense point and the load (Kelvin-sense if it matters)", g(4, 31))
    return s


def c91():
    s = _ldo(kisch.Schematic("pc_91", "Card 91: LDO load transient"), cout=("C1", "10µF"), esr="ESR 0.25Ω",
             load=("Simulation_SPICE:IPULSE", "I1", "10→300mA, 1µs"))
    note(s, "Until the loop reacts (≈ 1/bandwidth) the capacitor carries the step:\n"
            "ΔV ≈ ESR·ΔI + ESL·di/dt + ΔI·t_response/C_OUT; a step down gives the mirror overshoot", g(4, 31))
    return s


def c92():
    s = _ldo(kisch.Schematic("pc_92", "Card 92: feed-forward capacitor across R1"), cff=True)
    note(s, "C_FF adds a zero f_z = 1/(2π·R1·C_FF) (and a pole at R1∥R2): more phase and gain near crossover\n"
            "→ faster transients.  Above f_z the reference noise is no longer multiplied by (1 + R1/R2)", g(4, 31))
    return s


def c93():
    s = kisch.Schematic("pc_93", "Card 93: output higher than input — reverse current through the body diode")
    V(s, "Simulation_SPICE:VDC", "V1", "VIN 5V", 6, 10, 24)
    V(s, "Switch:SW_SPST", "SW1", "input short", 12, 10, 24, rot=90)
    s.part("Device:Q_PMOS", "Q1", "PMOS pass (off)", g(16, 9), rot=270, ref_at=g(16, 12), val_at=g(16, 13))
    W(s, (6, 10), (14, 10)); W(s, (18, 10), (30, 10))
    lab(s, "GATE_OFF", 16, 7)
    H(s, "Device:D", "D1", "body diode", 14, 18, 4, rot=0)
    H(s, "Device:D_Schottky", "D2", "external Schottky", 14, 18, 1, rot=0)
    W(s, (14, 1), (14, 10)); W(s, (18, 1), (18, 10))
    V(s, "Device:C_Polarized", "C1", "100µF @3.3V", 23, 10, 24)
    V(s, "Device:R", "RL", "load", 30, 10, 24)
    W(s, (6, 24), (30, 24)); gnd(s, 6, 24)
    dots(s, (12, 10), (12, 24), (14, 4), (18, 4), (14, 10), (18, 10), (23, 10), (23, 24))
    note(s, "V_IN shorted while C_OUT is charged: C_OUT dumps back through the PMOS body diode\n"
            "(tens of amps, limited only by ESR and wiring). An external Schottky (lower V_F) takes it\n"
            "instead, or pick an LDO with reverse-current blocking", g(4, 29))
    return s


def c95():
    s = kisch.Schematic("pc_95", "Card 95: linear regulator into a short circuit")
    V(s, "Simulation_SPICE:VDC", "V1", "VIN 12V", 6, 10, 24)
    H(s, "Device:R", "RS", "0.1Ω sense", 6, 14, 10)
    s.part("Device:Q_PMOS", "Q1", "pass", g(16, 9), rot=270, ref_at=g(18, 6), val_at=g(18, 7))
    W(s, (18, 10), (30, 10)); W(s, (16, 7), (16, 5)); lab(s, "LIMIT", 16, 5)
    W(s, (12, 10), (12, 8)); lab(s, "ISENSE", 12, 8)
    V(s, "Device:R", "RL", "load", 24, 10, 24)
    V(s, "Switch:SW_SPST", "SW1", "short", 30, 10, 24, rot=90)
    W(s, (6, 24), (30, 24)); gnd(s, 6, 24); dots(s, (12, 10), (24, 10), (24, 24))
    note(s, "Constant limit: at V_OUT = 0 the pass device burns V_IN·I_lim = 12 V·1 A = 12 W.\n"
            "Foldback: the limit falls with V_OUT (I_sc ≈ 0.3 A → 3.6 W) so the regulator survives a short", g(4, 29))
    return s


def c96():
    s = kisch.Schematic("pc_96", "Card 96: bandgap principle — V_BE plus a PTAT voltage")
    V(s, "Simulation_SPICE:VDC", "V1", "VCC", 6, 6, 26)
    V(s, "Simulation_SPICE:IDC", "I1", "I_PTAT = (kT/q)·ln8 / R1", 16, 6, 12)
    W(s, (6, 6), (16, 6)); W(s, (16, 12), (20, 12)); lab(s, "VREF", 20, 12)
    V(s, "Device:R", "R2", "R2 (PTAT gain)", 16, 12, 18)
    s.part("Device:Q_NPN", "Q1", "diode-connected", g(15, 20), ref_at=g(18, 19), val_at=g(18, 21))
    W(s, (13, 20), (13, 18), (16, 18)); W(s, (16, 22), (16, 26))
    W(s, (6, 26), (16, 26)); gnd(s, 6, 26); dots(s, (16, 12), (16, 18))
    note(s, "V_REF = V_BE (−2 mV/°C) + I_PTAT·R2 (+2 mV/°C, ∝ T)\n"
            "Choosing R2/R1 to cancel the slopes leaves ≈ the silicon bandgap extrapolated to 0 K:\n"
            "V_REF ≈ 1.23 V, flat to ~10 ppm/°C", g(4, 31))
    return s


def c97():
    s = kisch.Schematic("pc_97", "Card 97: shunt reference (TL431) vs series reference")
    V(s, "Simulation_SPICE:VDC", "V1", "12V", 6, 10, 24)
    H(s, "Device:R", "RS", "390Ω", 6, 14, 10)
    s.part("Reference_Voltage:TL431DBZ", "U1", "TL431 (2.5V)", g(16, 17), rot=90, ref_at=g(11, 18), val_at=g(11, 19))
    W(s, (14, 10), (20, 10)); W(s, (16, 10), (16, 16)); W(s, (15, 17), (15, 15), (16, 15)); W(s, (16, 18), (16, 24))
    V(s, "Device:R", "RL1", "load 0→20mA", 20, 10, 24)
    W(s, (6, 24), (20, 24)); gnd(s, 6, 24); dots(s, (16, 10), (16, 15), (16, 24))
    V(s, "Simulation_SPICE:VDC", "V2", "12V", 30, 10, 24)
    u = s.part("Reference_Voltage:REF3025", "U2", "REF3025 series", g(35, 13), ref_at=g(35, 8), val_at=g(35, 9))
    s.wire(g(30, 10), g(34, 10), u.pin("IN")); s.wire(u.pin("OUT"), g(42, 13)); s.wire(u.pin("GND"), g(34, 24))
    V(s, "Device:R", "RL2", "load 0→20mA", 42, 13, 24)
    W(s, (30, 24), (42, 24)); gnd(s, 30, 24); dots(s, (34, 24))
    note(s, "Shunt: R_S must pass I_load,max + I_K,min at all times → 24 mA wasted at no load.\n"
            "Series: draws only I_Q (~50 µA) + I_load; more accurate, but fixed voltages", g(4, 29))
    return s


def c98():
    s = kisch.Schematic("pc_98", "Card 98: TL431 + optocoupler feedback in an isolated supply")
    V(s, "Simulation_SPICE:VDC", "V1", "VOUT (secondary)", 6, 6, 26)
    V(s, "Device:R", "R3", "1k LED", 10, 6, 13)
    u = s.part("Isolator:PC817", "U2", "PC817", g(18, 14), ref_at=g(18, 10), val_at=g(18, 11))
    s.wire(g(10, 13), u.pin("1"))
    t = s.part("Reference_Voltage:TL431DBZ", "U1", "TL431", g(14, 19), rot=90, ref_at=g(16, 18), val_at=g(16, 20))
    s.wire(u.pin("2"), g(14, 15), t.pin("K")); s.wire(t.pin("A"), g(14, 26))
    s.wire(t.pin("REF"), g(11, 19)); lab(s, "REF", 11, 19)
    V(s, "Device:R", "R1", "10k", 32, 6, 16); V(s, "Device:R", "R2", "10k", 32, 16, 26)
    W(s, (32, 16), (34, 16)); lab(s, "REF", 34, 16)
    s.wire(u.pin("4"), g(23, 13)); lab(s, "FB_PRIMARY", 23, 13)
    s.wire(u.pin("3"), g(23, 15)); lab(s, "GND_PRIMARY", 23, 15)
    W(s, (6, 6), (32, 6)); W(s, (6, 26), (32, 26)); gnd(s, 6, 26); dots(s, (10, 6), (14, 26))
    note(s, "TL431 holds REF at 2.495 V:  V_OUT = 2.495·(1 + R1/R2) = 5.0 V\n"
            "V_OUT high → more cathode current → more LED current → primary controller cuts the duty.\n"
            "Keep I_K ≥ 1 mA (bias resistor across the LED) for the TL431 to regulate", g(4, 31))
    return s


def c99():
    s = kisch.Schematic("pc_99", "Card 99: precision reference for an ADC")
    V(s, "Simulation_SPICE:VDC", "V1", "5V", 6, 8, 24)
    u = s.part("Reference_Voltage:REF3025", "U1", "REF3025 2.5V", g(16, 13), ref_at=g(16, 8), val_at=g(16, 9))
    s.wire(g(6, 8), g(15, 8), u.pin("IN")); s.wire(u.pin("OUT"), g(30, 13)); s.wire(u.pin("GND"), g(15, 24))
    V(s, "Device:C", "C1", "1µF", 10, 8, 24)
    V(s, "Device:C", "C2", "10µF", 24, 13, 24)
    W(s, (30, 13), (32, 13)); lab(s, "ADC_REF", 32, 13)
    V(s, "Device:R", "R1", "ADC ref input", 30, 13, 24)
    W(s, (6, 24), (30, 24)); gnd(s, 6, 24); dots(s, (10, 8), (10, 24), (15, 24), (24, 24), (24, 13), (30, 13))
    note(s, "Beyond tempco: long-term drift (ppm/√kHr, package stress relaxing; burn-in helps)\n"
            "and thermal hysteresis (output doesn't return after a −40→125 °C cycle).\n"
            "Mount away from board flex; ceramic / LCC packages and slots in the PCB reduce stress", g(4, 29))
    return s

# ============================================================================= 6. switching converters (batch 3)
def _hs(s, x, y, ref, gate, val=""):
    """High-side NMOS on row y: drain (x-2, y) left, source (x+2, y) right, gate label below."""
    q = s.part("Device:Q_NMOS", ref, val, g(x, y + 1), rot=90, ref_at=g(x - 1, y - 2), val_at=g(x - 1, y - 1))
    W(s, (x, y + 3), (x, y + 4)); lab(s, gate, x, y + 4)
    return q


def _ls(s, x, yt, ref, gate, val=""):
    """Low-side NMOS: drain (x, yt), source (x, yt+4), gate label to the left."""
    q = s.part("Device:Q_NMOS", ref, val, g(x - 1, yt + 2), ref_at=g(x + 1, yt + 1), val_at=g(x + 1, yt + 3))
    lw = 1 + max(0, -(-(len(gate) - 3) // 2))
    W(s, (x - 3, yt + 2), (x - 3 - lw, yt + 2)); lab(s, gate, x - 3 - lw, yt + 2)
    return q


def _buck(s, x=6, y=10, vin="VIN 12V", sync=False, L="10µH", C="47µF", load="RL", gates=("PWM", "PWM_N"),
          pulse=False):
    yb = y + 12
    V(s, "Simulation_SPICE:VPULSE" if pulse else "Simulation_SPICE:VDC", "V1", vin, x, y, yb)
    _hs(s, x + 5, y, "Q1", gates[0]); W(s, (x, y), (x + 3, y)); xs = x + 9; W(s, (x + 7, y), (xs, y))
    if sync:
        _ls(s, xs, y + 5, "Q2", gates[1]); W(s, (xs, y), (xs, y + 5)); W(s, (xs, y + 9), (xs, yb))
    else:
        V(s, "Device:D_Schottky", "D1", "", xs, y, yb, rot=270)
    H(s, "Device:L", "L1", L, xs, xs + 7, y)
    V(s, "Device:C", "C1", C, xs + 7, y, yb)
    W(s, (xs + 7, y), (xs + 13, y)); V(s, "Device:R", "RL", load, xs + 13, y, yb)
    W(s, (x, yb), (xs + 13, yb)); gnd(s, x, yb)
    W(s, (xs, y), (xs, y - 2)); lab(s, "SW", xs, y - 2)
    W(s, (xs + 10, y), (xs + 10, y - 2)); lab(s, "VOUT", xs + 10, y - 2)
    dots(s, (xs + 7, y), (xs + 10, y), (xs, yb), (xs + 7, yb))
    return xs


def _boost(s, x=6, y=10, vin="VIN 5V", L="10µH", C="22µF", load="RL", gate="PWM", out_load=True):
    yb = y + 12
    V(s, "Simulation_SPICE:VDC", "V1", vin, x, y, yb)
    xn = x + 8
    H(s, "Device:L", "L1", L, x, xn, y)
    _ls(s, xn, y + 4, "Q1", gate); W(s, (xn, y), (xn, y + 4)); W(s, (xn, y + 8), (xn, yb))
    H(s, "Device:D_Schottky", "D1", "", xn, xn + 6, y, rot=180, ref_at=g(xn + 3, y - 2))
    V(s, "Device:C", "C1", C, xn + 6, y, yb)
    if out_load:
        W(s, (xn + 6, y), (xn + 12, y)); V(s, "Device:R", "RL", load, xn + 12, y, yb)
        W(s, (x, yb), (xn + 12, yb)); dots(s, (xn + 6, y), (xn + 6, yb))
    else:
        W(s, (x, yb), (xn + 6, yb))
    gnd(s, x, yb); dots(s, (xn, y), (xn, yb))
    W(s, (xn, y), (xn, y - 2)); lab(s, "SW", xn, y - 2)
    return xn


def c100():
    s = kisch.Schematic("pc_100", "Card 100: two LDOs in parallel with ballast resistors")
    V(s, "Simulation_SPICE:VDC", "V1", "VIN 5V", 6, 10, 24)
    u1 = s.part("Regulator_Linear:AMS1117-3.3", "U1", "3.300 V", g(14, 10), ref_at=g(12, 7.6), val_at=g(17, 7.6))
    u2 = s.part("Regulator_Linear:AMS1117-3.3", "U2", "3.305 V", g(14, 18), ref_at=g(12, 15.6), val_at=g(17, 15.6))
    W(s, (6, 10), (11, 10)); W(s, (8, 10), (8, 18), (11, 18))
    gnd(s, 14, 13); W(s, (14, 21), (14, 24))
    H(s, "Device:R", "RB1", "50mΩ", 17, 24, 10); H(s, "Device:R", "RB2", "50mΩ", 17, 24, 18)
    W(s, (24, 18), (24, 10)); W(s, (24, 10), (30, 10))
    V(s, "Device:R", "RL", "load 0-2A", 30, 10, 24)
    W(s, (6, 24), (30, 24)); gnd(s, 6, 24)
    W(s, (27, 10), (27, 8)); lab(s, "VOUT", 27, 8)
    dots(s, (8, 10), (24, 10), (27, 10), (14, 24))
    note(s, "Without RB the 3.305 V part supplies everything until it current-limits.\n"
            "With RB: share error ≈ ΔV_OUT / R_B = 5 mV / 50 mΩ = 100 mA, paid for with ~50 mV of\n"
            "extra load regulation. Better: LDOs made for paralleling (shared reference / current-set)", g(4, 29))
    return s


def _invbb(s, x, y, vin="VIN 12V"):
    yb = y + 12
    V(s, "Simulation_SPICE:VDC", "V3", vin, x, y, yb)
    _hs(s, x + 5, y, "Q3", "PWM3"); W(s, (x, y), (x + 3, y)); xs = x + 9; W(s, (x + 7, y), (xs, y))
    V(s, "Device:L", "L3", "22µH", xs, y, yb)
    H(s, "Device:D_Schottky", "D3", "", xs, xs + 7, y, rot=0, ref_at=g(xs + 3.5, y - 2))
    V(s, "Device:C", "C3", "47µF", xs + 7, y, yb)
    W(s, (xs + 7, y), (xs + 13, y)); V(s, "Device:R", "RL3", "load", xs + 13, y, yb)
    W(s, (x, yb), (xs + 13, yb)); gnd(s, x, yb)
    W(s, (xs + 10, y), (xs + 10, y - 2)); lab(s, "VOUT_NEG", xs + 10, y - 2)
    dots(s, (xs, y), (xs, yb), (xs + 7, y), (xs + 10, y), (xs + 7, yb))


def c101():
    s = kisch.Schematic("pc_101", "Card 101: buck, boost and inverting buck-boost")
    note(s, "BUCK   V_OUT = D·V_IN", g(4, 5))
    _buck(s, x=4, y=9, vin="VIN 12V", load="load", gates=("PWM1", ""))
    note(s, "BOOST   V_OUT = V_IN / (1 − D)", g(32, 5))
    s2 = _boost_named(s, 34, 9)
    note(s, "INVERTING BUCK-BOOST   V_OUT = −V_IN·D / (1 − D)", g(4, 27))
    _invbb(s, 4, 31)
    note(s, "All three from volt-second balance on the inductor (CCM, ideal parts):\n"
            "the average voltage across L over one period must be zero", g(32, 36))
    return s


def _boost_named(s, x, y):
    yb = y + 12
    V(s, "Simulation_SPICE:VDC", "V2", "VIN 5V", x, y, yb)
    xn = x + 8
    H(s, "Device:L", "L2", "10µH", x, xn, y)
    _ls(s, xn, y + 4, "Q2", "PWM2"); W(s, (xn, y), (xn, y + 4)); W(s, (xn, y + 8), (xn, yb))
    H(s, "Device:D_Schottky", "D2", "", xn, xn + 6, y, rot=180, ref_at=g(xn + 3, y - 2))
    V(s, "Device:C", "C2", "22µF", xn + 6, y, yb)
    W(s, (xn + 6, y), (xn + 12, y)); V(s, "Device:R", "RL2", "load", xn + 12, y, yb)
    W(s, (x, yb), (xn + 12, yb)); gnd(s, x, yb)
    dots(s, (xn, y), (xn, yb), (xn + 6, y), (xn + 6, yb))


def c104():
    s = kisch.Schematic("pc_104", "Card 104: CCM, boundary and DCM in a buck")
    _buck(s, vin="VIN 12V", L="22µH", C="47µF", load="5Ω / 14Ω / 60Ω")
    note(s, "Same converter, same 200 kHz, 42 % duty; only the load changes:\n"
            "I_OUT > ΔI_L/2: CCM;  I_OUT = ΔI_L/2 : boundary;  I_OUT < ΔI_L/2: DCM\n"
            "In DCM the diode stops conducting and V_OUT starts to depend on the load", g(4, 27))
    return s


def c105():
    s = kisch.Schematic("pc_105", "Card 105: boost in DCM with no load")
    _boost(s, vin="VIN 5V", L="4.7µH", C="22µF", load="open (no load)")
    note(s, "Each cycle dumps ½·L·I_pk² into C_OUT whatever V_OUT is.\n"
            "With nothing to take it, V_OUT keeps climbing (fixed duty, no feedback)\n"
            "Real parts: pulse skipping, OVP pin or a small dummy load", g(4, 27))
    return s


def c106():
    s = kisch.Schematic("pc_106", "Card 106: synchronous buck at light load")
    _buck(s, vin="VIN 12V", sync=True, L="10µH", load="light 0.1A", gates=("HS", "LS"))
    note(s, "Forced CCM: LS stays on for (1 − D)·T, so I_L ramps below zero and energy goes\n"
            "back from C_OUT to the input every cycle (fixed frequency, more loss).\n"
            "Diode emulation: LS turns off when I_L reaches zero → DCM, no reverse current", g(4, 27))
    return s


def c107():
    s = kisch.Schematic("pc_107", "Card 107: PWM vs PFM / burst at light load")
    _buck(s, vin="VIN 12V", sync=True, L="4.7µH", load="10mA - 3A", gates=("HS", "LS"))
    note(s, "PWM: fixed f_sw at every load → switching and gate losses stay → poor light-load η\n"
            "PFM/burst: a few pulses, then sleep until V_OUT droops → η stays high,\n"
            "but ripple grows and the burst rate can fall into the audio band", g(4, 27))
    return s


def c108():
    s = kisch.Schematic("pc_108", "Card 108: 4-switch non-inverting buck-boost")
    V(s, "Simulation_SPICE:VDC", "V1", "VIN 3-16V", 4, 10, 22)
    _hs(s, 9, 10, "Q1", "A"); W(s, (4, 10), (7, 10)); W(s, (11, 10), (14, 10))
    _ls(s, 14, 14, "Q2", "A_N"); W(s, (14, 10), (14, 14)); W(s, (14, 18), (14, 22))
    H(s, "Device:L", "L1", "4.7µH", 14, 22, 10)
    _ls(s, 22, 14, "Q3", "B"); W(s, (22, 10), (22, 14)); W(s, (22, 18), (22, 22))
    q4 = s.part("Device:Q_NMOS", "Q4", "", g(27, 9), rot=270, ref_at=g(25, 12), val_at=g(25, 13))
    W(s, (27, 7), (27, 6)); lab(s, "B_N", 27, 6)
    W(s, (22, 10), (25, 10)); W(s, (29, 10), (32, 10))
    V(s, "Device:C", "C1", "47µF", 32, 10, 22); W(s, (32, 10), (37, 10)); V(s, "Device:R", "RL", "VOUT 12V", 37, 10, 22)
    W(s, (4, 22), (37, 22)); gnd(s, 4, 22)
    dots(s, (14, 10), (22, 10), (32, 10), (14, 22), (22, 22), (32, 22))
    note(s, "V_IN > V_OUT: Q3 off, Q4 on → leg A switches → buck\n"
            "V_IN < V_OUT: Q1 on, Q2 off → leg B switches → boost\n"
            "V_IN ≈ V_OUT: both legs switch (or alternate) so the duty never jumps → no glitch", g(2, 27))
    return s


def c109():
    s = kisch.Schematic("pc_109", "Card 109: SEPIC")
    V(s, "Simulation_SPICE:VDC", "V1", "VIN 9-15V", 6, 10, 22)
    H(s, "Device:L", "L1", "22µH", 6, 13, 10)
    _ls(s, 13, 14, "Q1", "PWM"); W(s, (13, 10), (13, 14)); W(s, (13, 18), (13, 22))
    H(s, "Device:C", "CS", "10µF (coupling)", 13, 19, 10)
    V(s, "Device:L", "L2", "22µH", 19, 10, 22)
    H(s, "Device:D_Schottky", "D1", "", 19, 25, 10, rot=180, ref_at=g(22, 8))
    V(s, "Device:C", "C1", "47µF", 25, 10, 22); W(s, (25, 10), (30, 10)); V(s, "Device:R", "RL", "12V 1A", 30, 10, 22)
    W(s, (6, 22), (30, 22)); gnd(s, 6, 22)
    dots(s, (13, 10), (19, 10), (25, 10), (13, 22), (19, 22), (25, 22))
    note(s, "V_OUT = V_IN·D/(1 − D): above or below V_IN, same polarity.\n"
            "C_S sits at V_IN (DC) and blocks DC: a shorted output can't pull current from V_IN.\n"
            "Cost: C_S carries the full ripple current (I_rms ≈ I_OUT·√(V_OUT/V_IN)) — size it for that", g(4, 27))
    return s


def c110():
    s = kisch.Schematic("pc_110", "Card 110: Ćuk converter")
    V(s, "Simulation_SPICE:VDC", "V1", "VIN 12V", 6, 10, 22)
    H(s, "Device:L", "L1", "47µH", 6, 13, 10)
    _ls(s, 13, 14, "Q1", "PWM"); W(s, (13, 10), (13, 14)); W(s, (13, 18), (13, 22))
    H(s, "Device:C", "C1", "4.7µF (transfer)", 13, 19, 10)
    V(s, "Device:D_Schottky", "D1", "", 19, 10, 22, rot=90)
    H(s, "Device:L", "L2", "47µH", 19, 25, 10)
    V(s, "Device:C", "C2", "47µF", 25, 10, 22); W(s, (25, 10), (30, 10)); V(s, "Device:R", "RL", "−12V load", 30, 10, 22)
    W(s, (6, 22), (30, 22)); gnd(s, 6, 22)
    W(s, (28, 10), (28, 8)); lab(s, "VOUT_NEG", 28, 8)
    dots(s, (13, 10), (19, 10), (25, 10), (28, 10), (13, 22), (19, 22), (25, 22))
    note(s, "V_OUT = −V_IN·D/(1 − D).  L1 is in series with the input and L2 with the output,\n"
            "so both currents are smooth triangles (no pulses) → small filters, low EMI.\n"
            "Energy moves through C1; the loop is fourth order", g(4, 27))
    return s


def c111():
    s = kisch.Schematic("pc_111", "Card 111: boost with the controller disabled")
    _boost(s, vin="VIN 5V", L="10µH", C="22µF", load="load / short", gate="OFF")
    note(s, "Q1 never turns on, but L1 and D1 still connect V_IN to V_OUT:\n"
            "V_OUT ≈ V_IN − V_F, and a short on V_OUT draws current limited only by\n"
            "the source, the DCR of L1 and the diode. Shutdown ≠ disconnect", g(4, 27))
    return s


def c112():
    s = kisch.Schematic("pc_112", "Card 112: boost with true load disconnect")
    xn = _boost(s, vin="VIN 5V", L="10µH", C="22µF", load="", out_load=False)
    xa = xn + 10
    W(s, (xn + 6, 10), (xa - 2, 10))
    s.part("Device:Q_PMOS", "Q2", "", g(xa, 11), rot=90, ref_at=g(xa - 1, 7), val_at=g(xa - 1, 8))
    s.part("Device:Q_PMOS", "Q3", "", g(xa + 5, 9), rot=270, ref_at=g(xa + 5, 12), val_at=g(xa + 5, 13))
    W(s, (xa + 2, 10), (xa + 3, 10))
    W(s, (xa, 13), (xa, 14)); lab(s, "EN_N", xa, 14); W(s, (xa + 5, 7), (xa + 5, 6)); lab(s, "EN_N", xa + 5, 6)
    W(s, (xa + 7, 10), (xa + 11, 10)); V(s, "Device:R", "RL", "load / short", xa + 11, 10, 22)
    W(s, (xn + 6, 22), (xa + 11, 22)); dots(s, (xn + 6, 22))
    note(s, "Back-to-back PMOS (sources joined): with EN_N high both are off and the two body\n"
            "diodes face each other, so no current flows either way, even into a short.\n"
            "One PMOS alone still leaks through its body diode", g(4, 27))
    return s


def _flyback_primary(s, vin="VIN 48V"):
    V(s, "Simulation_SPICE:VDC", "V1", vin, 2, 8, 24)
    t = s.part("Device:Transformer_1P_1S", "T1", "", g(16, 14), ref_at=g(16, 9), val_at=g(16, 10))
    W(s, (2, 8), (12, 8)); s.wire(g(12, 8), t.pin("1"))
    _ls(s, 12, 18, "Q1", "PWM"); s.wire(t.pin("2"), g(12, 18)); W(s, (12, 22), (12, 24))
    V(s, "Device:D", "DC", "", 8, 12, 17, rot=270); W(s, (8, 17), (12, 17))
    V(s, "Device:R", "RC", "", 8, 8, 12); V(s, "Device:C", "CC", "", 5, 8, 12); W(s, (5, 12), (8, 12))
    W(s, (2, 24), (12, 24)); gnd(s, 2, 24)
    dots(s, (5, 8), (8, 8), (8, 12), (12, 17))
    return t


def c114():
    s = kisch.Schematic("pc_114", "Card 114: flyback RCD clamp")
    t = _flyback_primary(s)
    s.wire(t.pin("4"), g(20, 12)) if False else None
    H(s, "Device:D_Schottky", "D2", "", 20, 26, 12, rot=180, ref_at=g(23, 10))
    V(s, "Device:C", "C1", "100µF", 26, 12, 18); W(s, (26, 12), (31, 12)); V(s, "Device:R", "RL", "12V 2A", 31, 12, 18)
    W(s, (20, 16), (20, 18), (31, 18)); gnd(s, 20, 18)
    W(s, (28, 12), (28, 10)); lab(s, "VOUT", 28, 10)
    dots(s, (26, 12), (28, 12), (26, 18))
    note(s, "Leakage inductance L_lk can't hand its energy to the secondary. At turn-off it rings\n"
            "with C_oss on top of V_IN + n·V_OUT. DC/RC/CC clamp the drain to V_IN + V_clamp;\n"
            "set V_clamp well above the reflected voltage n·V_OUT or the clamp burns power", g(2, 29))
    return s


def c115():
    s = kisch.Schematic("pc_115", "Card 115: forward converter (compare flyback, card 114)")
    _flyback_primary(s)
    H(s, "Device:D_Schottky", "D2", "", 20, 25, 12, rot=180, ref_at=g(22.5, 10))
    V(s, "Device:D_Schottky", "D3", "", 25, 12, 18, rot=270)
    H(s, "Device:L", "LO", "22µH", 25, 31, 12)
    V(s, "Device:C", "C1", "100µF", 31, 12, 18); W(s, (31, 12), (36, 12)); V(s, "Device:R", "RL", "12V 8A", 36, 12, 18)
    W(s, (20, 16), (20, 18), (36, 18)); gnd(s, 20, 18)
    dots(s, (25, 12), (31, 12), (25, 18), (31, 18))
    note(s, "Forward: same-polarity windings, energy goes straight through while Q1 is on;\n"
            "needs the output inductor LO and a core reset (here the RCD) every cycle → D ≤ ~50 %.\n"
            "Flyback: gapped core stores the energy, no LO, simplest, best below ~100-150 W", g(2, 29))
    return s


def _halfbridge(s, x_t=20):
    V(s, "Simulation_SPICE:VDC", "V1", "VIN 400V", 2, 6, 26)
    V(s, "Device:C", "C1", "", 5, 6, 16); V(s, "Device:C", "C2", "", 5, 16, 26)
    W(s, (5, 16), (8, 16)); lab(s, "VMID", 8, 16)
    W(s, (2, 6), (13, 6)); W(s, (2, 26), (13, 26)); gnd(s, 2, 26)
    _ls(s, 13, 7, "Q1", "HO"); W(s, (13, 6), (13, 7))
    _ls(s, 13, 17, "Q2", "LO"); W(s, (13, 11), (13, 17)); W(s, (13, 21), (13, 26))
    dots(s, (5, 6), (5, 26), (13, 14))
    return (13, 14)


def _ct_secondary(s, xt, lo=True):
    t = s.part("Device:Transformer_1P_2S", "T1", "", g(xt, 16), ref_at=g(xt, 10), val_at=g(xt, 11))
    xr = xt + 4
    W(s, (xr, 15), (xr + 1, 15), (xr + 1, 16)); W(s, (xr + 1, 16), (xr + 1, 17), (xr, 17)); gnd(s, xr + 1, 16)
    H(s, "Device:D_Schottky", "D1", "", xr, xr + 5, 12, rot=180, ref_at=g(xr + 2.5, 10))
    H(s, "Device:D_Schottky", "D2", "", xr, xr + 5, 20, rot=180, ref_at=g(xr + 2.5, 22))
    W(s, (xr + 5, 20), (xr + 5, 12))
    if lo:
        H(s, "Device:L", "LO", "", xr + 5, xr + 11, 12); xc = xr + 11
    else:
        W(s, (xr + 5, 12), (xr + 9, 12)); xc = xr + 9
    V(s, "Device:C", "CO", "", xc, 12, 24); W(s, (xc, 12), (xc + 5, 12)); V(s, "Device:R", "RL", "load", xc + 5, 12, 24)
    W(s, (xc, 24), (xc + 5, 24)); gnd(s, xc, 24)
    W(s, (xc + 3, 12), (xc + 3, 10)); lab(s, "VOUT", xc + 3, 10)
    dots(s, (xr + 5, 12), (xc, 12), (xc + 3, 12))
    return t


def c116():
    s = kisch.Schematic("pc_116", "Card 116: half-bridge isolated converter")
    sw = _halfbridge(s)
    t = _ct_secondary(s, 20)
    W(s, sw, (16, 14)); W(s, (16, 18), (16, 20)); lab(s, "VMID", 16, 20)
    note(s, "Half-bridge: primary between the switch node and V_IN/2, each FET sees only V_IN,\n"
            "flux swings both ways (better core use than single-ended). Push-pull: two low-side FETs\n"
            "and a centre-tapped primary, each sees 2·V_IN. Full-bridge: 4 FETs, full V_IN on the primary, kW", g(2, 31))
    return s


def c117():
    s = kisch.Schematic("pc_117", "Card 117: LLC resonant half-bridge")
    sw = _halfbridge(s)
    H(s, "Device:C", "CR", "Cr", 13, 17, 14); H(s, "Device:L", "LR", "Lr", 17, 22, 14)
    t = _ct_secondary(s, 28, lo=False)
    W(s, (22, 14), (24, 14)); V(s, "Device:L", "LM", "Lm", 23, 14, 18) if False else None
    s.part("Device:L", "LM", "Lm", g(23, 16), ref_at=g(21, 16), val_at=g(21, 17))
    W(s, (23, 14.5), (23, 14)); W(s, (23, 17.5), (23, 18))
    W(s, (23, 18), (24, 18)); W(s, (23, 18), (23, 20)); lab(s, "VMID", 23, 20)
    dots(s, (23, 14), (23, 18))
    note(s, "Tank Lr-Cr (+ Lm) driven by a square wave near f_r = 1/(2π√(Lr·Cr)); output set by frequency.\n"
            "Above resonance the tank current lags, so it discharges C_oss and the body diode conducts\n"
            "before the FET turns on → zero-voltage switching (ZVS), almost no turn-on loss", g(2, 31))
    return s


def _twophase(s):
    V(s, "Simulation_SPICE:VDC", "V1", "VIN 12V", 2, 8, 16); gnd(s, 2, 16)
    W(s, (2, 8), (7, 8)); W(s, (5, 8), (5, 21), (7, 21))
    V(s, "Device:C", "CIN", "22µF", 5, 21, 29); gnd(s, 5, 29)
    for k, y in enumerate((8, 21)):
        q = 2 * k
        _hs(s, 9, y, f"Q{q + 1}", f"PWM{k + 1}")
        W(s, (11, y), (13, y))
        _ls(s, 13, y + 5, f"Q{q + 2}", f"PWM{k + 1}_N"); W(s, (13, y), (13, y + 5)); gnd(s, 13, y + 9)
        H(s, "Device:L", f"L{k + 1}", "1µH", 13, 20, y)
    W(s, (20, 8), (20, 21)); W(s, (20, 8), (29, 8))
    V(s, "Device:C", "COUT", "", 24, 8, 16); V(s, "Device:R", "RL", "1.2V 40A", 29, 8, 16)
    gnd(s, 24, 16); gnd(s, 29, 16)
    dots(s, (5, 8), (5, 21), (20, 8), (24, 8))
    note(s, "PWM2 is PWM1 delayed by 360°/2 = 180°", g(14, 31))


def c119():
    s = kisch.Schematic("pc_119", "Card 119: 2-phase interleaved buck")
    _twophase(s)
    note(s, "I_L1 and I_L2 ramp in opposite directions, so their ripples cancel in C_OUT:\n"
            "ripple at 2·f_sw, smaller amplitude, each phase carries half the current", g(2, 34))
    return s


def c120():
    s = kisch.Schematic("pc_120", "Card 120: input ripple-current cancellation")
    _twophase(s)
    note(s, "C_IN supplies the pulses Q1 and Q3 draw. Interleaved, the pulses don't overlap\n"
            "(for D < 50 %), so I_CIN,rms falls and its frequency doubles → fewer input capacitors", g(2, 34))
    return s


def c121():
    s = kisch.Schematic("pc_121", "Card 121: choosing the switching frequency")
    _buck(s, vin="VIN 12V", sync=True, L="L ∝ 1/f_sw", C="C ∝ 1/f_sw", load="3.3V 3A", gates=("HS", "LS"))
    note(s, "Raise f_sw: L and C shrink (ΔI_L = (V_IN − V_OUT)·D/(L·f_sw)) and the loop can be faster,\n"
            "but switching loss ½·V·I·(t_r + t_f)·f_sw, gate charge and C_oss loss all grow ∝ f_sw,\n"
            "and sharper, more frequent edges push EMI up", g(4, 27))
    return s


def c122():
    s = kisch.Schematic("pc_122", "Card 122: minimum on-time")
    _buck(s, vin="VIN 48V", sync=True, L="4.7µH", load="1V", gates=("HS", "LS"))
    note(s, "t_on = V_OUT/(V_IN·f_sw): 48 V → 1 V at 2 MHz needs 10 ns, far below a typical\n"
            "t_on,min of 50-150 ns → pulse skipping or loss of regulation.\n"
            "Fix: lower f_sw (≤ 200 kHz here) or two stages (48 → 12 → 1 V)", g(4, 27))
    return s


def c123():
    s = kisch.Schematic("pc_123", "Card 123: buck in dropout")
    _buck(s, vin="4-5.5V", sync=True, L="2.2µH", load="5V 2A", gates=("HS", "LS"), pulse=True)
    note(s, "As V_IN falls toward 5 V the loop asks for D → 100 %, but the bootstrap needs a\n"
            "minimum off-time: V_OUT ≈ D_max·V_IN − I·(R_DS(on) + DCR) and then follows V_IN down.\n"
            "Parts with a charge-pump gate drive can sit at 100 % duty (lowest dropout)", g(4, 27))
    return s



BUILD = {int(k[1:]): f for k, f in dict(globals()).items() if k.startswith("c") and k[1:].isdigit()}


def main(nums):
    KDIR.mkdir(parents=True, exist_ok=True)
    SVGDIR.mkdir(parents=True, exist_ok=True)
    for n in nums:
        s = BUILD[n]()
        p = s.save(KDIR / f"pc_{n}.kicad_sch")
        rpt = kisch.erc(p)
        bad = [l for l in rpt.splitlines() if "pin_not_connected" in l or "unconnected" in l.lower()
               or "wire_dangling" in l or "label_dangling" in l]
        kisch.export_svg(s, p, SVGDIR / f"pc_{n}.svg")
        print(f"card {n}: wrote {p.name} + svg; ERC connectivity issues: {len(bad)}")
        for l in bad:
            print("    ", l)


if __name__ == "__main__":
    main([int(a) for a in sys.argv[1:]] or sorted(BUILD))
