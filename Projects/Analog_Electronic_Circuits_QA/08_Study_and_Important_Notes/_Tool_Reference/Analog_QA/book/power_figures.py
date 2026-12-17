"""Circuit + waveform for each of the 200 power-supply flash cards.

REUSE maps a card to a handbook figure pair that shows the same point:
    diagrams/schematics/<tag>.svg and diagrams/waveforms/<tag>.png
Cards not in REUSE get their own figures, built by
    schematics/make_schematics_cards.py  ->  diagrams/schematics/pc_<n>.svg
    simulations/make_waveforms_cards.m   ->  diagrams/waveforms/pc_<n>.png
"""
from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

REUSE = {
    # 1. passives
    1: "q1_1", 2: "q1_6", 3: "q1_11", 4: "q1_11",6: "q1_45", 7: "q1_74", 9: "q1_47", 13: "q1_30", 15: "q1_31",
    16: "q1_44", 18: "q1_33", 19: "q1_61",
    # 2. diodes & protection
    22: "q2_26", 26: "q1_37", 27: "q4_28", 28: "q1_13", 37: "q1_22", 39: "q1_42", 40: "q10_29",
    # 3. BJT / MOSFET
    41: "q2_1", 43: "q2_18", 44: "q8_19", 45: "q3_52", 46: "q2_38", 47: "q2_11", 48: "q3_17", 49: "q3_3",
    50: "q3_46", 51: "q3_1", 53: "q3_53", 54: "q3_7", 55: "q3_8", 56: "q2_9", 58: "q3_28", 59: "q3_4",
    60: "q3_11",
    # 4. op-amps
    61: "q4_1", 62: "q5_11", 63: "q5_16", 64: "q4_23", 65: "q5_21", 67: "q5_19", 68: "q4_36", 69: "q5_13",
    70: "q5_41", 71: "q5_36", 72: "q4_14", 73: "q4_35", 74: "q4_18", 75: "q4_16", 77: "q3_40", 78: "q8_26",
    79: "q5_24", 80: "q5_31",
    # 5. LDOs & references
    83: "q3_19", 85: "q1_17", 88: "q16_29", 94: "q4_3",
    # 6. switching converters
    102: "q1_32", 103: "q6_2", 113: "q16_31", 118: "q3_35",
    # 7. gate drivers & switching
    126: "q3_41", 127: "q3_42", 128: "q16_6", 129: "q16_4", 131: "q3_44", 133: "q16_7", 136: "q16_2",
    137: "q3_5", 138: "q3_50", 140: "q16_10", 141: "q16_33", 142: "q16_9", 143: "q3_43", 144: "q3_51",
    # 8. control & magnetics
    151: "q4_46", 164: "q1_28",
    # 9. automotive
    167: "q16_27", 168: "q16_28", 170: "q16_26", 175: "q13_43", 179: "q1_64", 180: "q16_55", 183: "q16_54",
    184: "q16_17",
    # 10. layout, EMC, test
    189: "q1_9", 190: "q16_16", 191: "q16_57", 193: "q3_49", 195: "q8_34", 196: "q16_41", 197: "q3_55",
    199: "q16_58",
}


def tag(n: int) -> str:
    return REUSE.get(n, f"pc_{n}")


def files(n: int):
    """(schematic svg, waveform png, reused handbook label or None); paths None if not built yet."""
    t = tag(n)
    sch = ROOT / "diagrams" / "schematics" / f"{t}.svg"
    wav = ROOT / "diagrams" / "waveforms" / f"{t}.png"
    label = None
    if n in REUSE:
        ch, k = t[1:].split("_")
        label = f"Q{ch}.{k}"
    return (sch if sch.exists() else None), (wav if wav.exists() else None), label


NEW = [n for n in range(1, 201) if n not in REUSE]

# new cards whose plot is a MATLAB chart of the device equations, not a Simscape run
CHART = {20, 21, 23, 24, 25, 29, 32, 36, 38, 42, 52, 57, 66, 76, 82, 84, 86, 90, 92, 95, 96, 99, 100, 101, 107, 108, 115, 116, 117, 120, 121, 122, 123}
