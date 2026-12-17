"""KiCad schematics for calculation addon chapter A1 (parallel resistors, fast method).

    python calculation_addon/schematics/make_schematics_cA1.py        # all five
    python calculation_addon/schematics/make_schematics_cA1.py 2 4    # only A1.2 and A1.4

Writes calculation_addon/schematics/kicad/cA1_N.kicad_sch (open in KiCad 10) and the
cropped SVG render calculation_addon/diagrams/schematics/cA1_N.svg used by the chapter.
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


def parallel(name, title, r_large, r_small, lines):
    """12 V source across two resistors in parallel; R_large on the left, R_small on the right."""
    s = kisch.Schematic(name, title)
    v = s.part("Simulation_SPICE:VDC", "V1", "12V", (30.48, 50.8))
    rl = s.part("Device:R", "RL", r_large, (60.96, 50.8))
    rs = s.part("Device:R", "RS", r_small, (88.9, 50.8))
    # top bus (+12 V)
    s.wire(v.pin("1"), (30.48, 33.02), (60.96, 33.02), rl.pin("1"))
    s.wire((60.96, 33.02), (88.9, 33.02), rs.pin("1"))
    s.dot((60.96, 33.02))
    s.label("+12V", (40.64, 33.02))
    # bottom bus (ground)
    s.wire(rl.pin("2"), (60.96, 68.58), (30.48, 68.58), v.pin("2"))
    s.wire((60.96, 68.58), (88.9, 68.58), rs.pin("2"))
    s.dot((60.96, 68.58))
    s.gnd((30.48, 68.58)); s.dot((30.48, 68.58))
    # PWR_FLAG marks the ground net as driven, so ERC does not report the GND pin as undriven
    s.part("power:PWR_FLAG", "#FLG01", "PWR_FLAG", (30.48, 68.58), 0, ref_at=(30.48, 66.0),
           val_at=(30.48, 66.0), hide_ref=True, hide_val=True, justify="")
    note(s, "\n".join(lines), (101.6, 45.72))
    return s


def q1():
    return parallel("cA1_1", "A1.1 47 kOhm || 10 kOhm", "47kΩ", "10kΩ", [
        "k = R_L / R_S = 47 k / 10 k = 4.7",
        "1 + 1/k = 1.2128",
        "R_eq = R_S / (1 + 1/k)\n= 10 k / 1.2128 = 8.246 kΩ"])


def q2():
    return parallel("cA1_2", "A1.2 1 MOhm || 47 kOhm", "1MΩ", "47kΩ", [
        "k = R_L / R_S = 1 M / 47 k = 21.28",
        "1 + 1/k = 1.0470",
        "R_eq = R_S / (1 + 1/k)\n= 47 k / 1.0470 = 44.89 kΩ"])


def q3():
    return parallel("cA1_3", "A1.3 100 kOhm || 1 kOhm", "100kΩ", "1kΩ", [
        "k = R_L / R_S = 100 k / 1 k = 100",
        "1 + 1/k = 1.0100",
        "R_eq = R_S / (1 + 1/k)\n= 1 k / 1.0100 = 0.990 kΩ"])


def q4():
    return parallel("cA1_4", "A1.4 10 kOhm || 2.2 kOhm", "10kΩ", "2.2kΩ", [
        "k = R_L / R_S = 10 k / 2.2 k = 4.55",
        "1 + 1/k = 1.2200",
        "R_eq = R_S / (1 + 1/k)\n= 2.2 k / 1.2200 = 1.803 kΩ"])


def q5():
    return parallel("cA1_5", "A1.5 1 MOhm || 10 kOhm", "1MΩ", "10kΩ", [
        "k = R_L / R_S = 1 M / 10 k = 100",
        "1 + 1/k = 1.0100",
        "R_eq = R_S / (1 + 1/k)\n= 10 k / 1.0100 = 9.901 kΩ"])


BUILD = {1: q1, 2: q2, 3: q3, 4: q4, 5: q5}


def main(nums):
    KDIR.mkdir(parents=True, exist_ok=True)
    SVGDIR.mkdir(parents=True, exist_ok=True)
    for n in nums:
        s = BUILD[n]()
        p = s.save(KDIR / f"cA1_{n}.kicad_sch")
        rpt = kisch.erc(p)
        bad = [l for l in rpt.splitlines() if "pin_not_connected" in l or "unconnected" in l.lower()
               or "wire_dangling" in l or "label_dangling" in l]
        kisch.export_svg(s, p, SVGDIR / f"cA1_{n}.svg")
        print(f"A1.{n}: wrote {p.name} + svg; ERC connectivity issues: {len(bad)}")
        for l in bad:
            print("    ", l)


if __name__ == "__main__":
    main([int(a) for a in sys.argv[1:]] or sorted(BUILD))
