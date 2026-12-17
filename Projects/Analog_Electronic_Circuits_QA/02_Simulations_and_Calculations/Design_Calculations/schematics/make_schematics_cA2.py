"""KiCad schematics for calculation addon chapter A2 (parallel inductors, fast method).

    python calculation_addon/schematics/make_schematics_cA2.py        # all five
    python calculation_addon/schematics/make_schematics_cA2.py 2 4    # only A2.2 and A2.4

Writes calculation_addon/schematics/kicad/cA2_N.kicad_sch (open in KiCad 10) and the
cropped SVG render calculation_addon/diagrams/schematics/cA2_N.svg used by the chapter.
Each sheet is run through KiCad ERC; connectivity problems are reported.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent.parent / "schematics"))   # shared kisch.py writer
import kisch  # noqa: E402

KDIR = HERE / "kicad"
SVGDIR = HERE.parent / "diagrams" / "schematics"
NOTE = (0.0, 0.29, 0.55)   # dark blue note colour (r, g, b), same as the handbook


def note(s, txt, at, **kw):
    s.text(txt, at, size=1.27, color=NOTE, italic=True, **kw)


def parallel_l(name, title, l_large, l_small, lines):
    """12 V step through a 1 ohm test resistor into two inductors in parallel."""
    s = kisch.Schematic(name, title)
    v = s.part("Simulation_SPICE:VDC", "V1", "12V", (25.4, 50.8))
    rt = s.part("Device:R", "Rt", "1Ω test", (40.64, 33.02), rot=90)
    la = s.part("Device:L", "LL", l_large, (60.96, 50.8))
    lb = s.part("Device:L", "LS", l_small, (88.9, 50.8))
    # top bus: source + -> test resistor -> inductor pair
    s.wire(v.pin("1"), (25.4, 33.02), rt.pin("1"))
    s.wire(rt.pin("2"), (60.96, 33.02), la.pin("1"))
    s.wire((60.96, 33.02), (88.9, 33.02), lb.pin("1"))
    s.dot((60.96, 33.02))
    s.label("+12V", (30.48, 33.02))
    # bottom bus (ground)
    s.wire(la.pin("2"), (60.96, 68.58), (25.4, 68.58), v.pin("2"))
    s.wire((60.96, 68.58), (88.9, 68.58), lb.pin("2"))
    s.dot((60.96, 68.58))
    s.gnd((25.4, 68.58)); s.dot((25.4, 68.58))
    # PWR_FLAG marks the ground net as driven, so ERC does not report the GND pin as undriven
    s.part("power:PWR_FLAG", "#FLG01", "PWR_FLAG", (25.4, 68.58), 0, ref_at=(25.4, 66.0),
           val_at=(25.4, 66.0), hide_ref=True, hide_val=True, justify="")
    note(s, "\n".join(lines), (101.6, 45.72))
    note(s, "Test: 12 V step, R = 1 Ω, so τ = L_eq / R", (30.48, 80.0))
    return s


def q1():
    return parallel_l("cA2_1", "A2.1 10 uH || 10 uH", "10µH", "10µH", [
        "k = L_L / L_S", "= 10 µH / 10 µH = 1",
        "1 + 1/k = 2.0000",
        "L_eq = L_S / (1 + 1/k)",
        "= 10 µH / 2.0000 = 5.000 µH"])


def q2():
    return parallel_l("cA2_2", "A2.2 4.7 mH || 1 mH", "4.7mH", "1mH", [
        "k = L_L / L_S", "= 4.7 mH / 1 mH = 4.7",
        "1 + 1/k = 1.2128",
        "L_eq = L_S / (1 + 1/k)",
        "= 1 mH / 1.2128 = 0.825 mH"])


def q3():
    return parallel_l("cA2_3", "A2.3 100 uH || 25 uH", "100µH", "25µH", [
        "k = L_L / L_S", "= 100 µH / 25 µH = 4",
        "1 + 1/k = 1.2500",
        "L_eq = L_S / (1 + 1/k)",
        "= 25 µH / 1.2500 = 20.00 µH"])


def q4():
    return parallel_l("cA2_4", "A2.4 1 mH || 100 uH", "1mH", "100µH", [
        "k = L_L / L_S", "= 1 mH / 100 µH = 10",
        "1 + 1/k = 1.1000",
        "L_eq = L_S / (1 + 1/k)",
        "= 100 µH / 1.1000 = 90.91 µH"])


def q5():
    return parallel_l("cA2_5", "A2.5 10 mH || 0.1 mH", "10mH", "0.1mH", [
        "k = L_L / L_S", "= 10 mH / 0.1 mH = 100",
        "1 + 1/k = 1.0100",
        "L_eq = L_S / (1 + 1/k)",
        "= 0.1 mH / 1.0100 = 0.0990 mH"])


BUILD = {1: q1, 2: q2, 3: q3, 4: q4, 5: q5}


def main(nums):
    KDIR.mkdir(parents=True, exist_ok=True)
    SVGDIR.mkdir(parents=True, exist_ok=True)
    for n in nums:
        s = BUILD[n]()
        p = s.save(KDIR / f"cA2_{n}.kicad_sch")
        rpt = kisch.erc(p)
        kisch.export_svg(s, p, SVGDIR / f"cA2_{n}.svg")
        summary = [l for l in rpt.splitlines() if "ERC messages" in l]
        print(f"A2.{n}: wrote {p.name} + svg; {summary[-1].strip() if summary else 'no ERC report'}")
        for l in rpt.splitlines():
            if "; error" in l or "; warning" in l:
                print("    ", l)


if __name__ == "__main__":
    main([int(a) for a in sys.argv[1:]] or sorted(BUILD))
