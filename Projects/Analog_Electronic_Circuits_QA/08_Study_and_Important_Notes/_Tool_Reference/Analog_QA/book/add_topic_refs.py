"""Append a "Topic reference" box (sections of [1], printed page numbers, questions that use them)
to the end of every topic in topics/ch01_foundations.md.  Safe to re-run: existing boxes are replaced.

Each entry: (section, title, pages, questions).  Pages are the printed page numbers of [1]
(PDF page = printed page + 33).  Questions = numbers of the questions whose Source tag cites the section.
"""
import re
from pathlib import Path

REFS = {
    "T1.1": [("§1.2.1", "Voltage and current", "1–3", "Q4, Q5"),
             ("§1.2.2", "Relationship between voltage and current: resistors", "3–7", "Q1, Q2, Q3")],
    "T1.2": [("§1.2.3", "Voltage dividers", "7–8", "Q6–Q10")],
    "T1.3": [("§1.2.4", "Voltage sources and current sources", "8–9", "Q12"),
             ("§1.2.5", "Thévenin equivalent circuit", "9–12", "Q11, Q14, Q15"),
             ("§1.2.6", "Small-signal resistance", "12–13", "Q13"),
             ("§1.2.7", "An example: \"It's too hot!\"", "13", "background"),
             ("App. D", "Thévenin's theorem (proof)", "1107", "background")],
    "T1.4": [("§1.3.1", "Sinusoidal signals", "14", "Q16"),
             ("§1.3.2", "Signal amplitudes and decibels", "14–15", "Q16, Q17, Q18"),
             ("§1.3.3", "Other signals (ramp, square wave, pulses)", "15–17", "Q19"),
             ("§1.3.4", "Logic levels", "17", "Q20"),
             ("§1.3.5", "Signal sources", "17–18", "Q18")],
    "T1.5": [("§1.4.1", "Capacitors", "18–21", "Q22, Q24, Q25"),
             ("§1.4.2", "RC circuits: V and I versus time", "21–25", "Q21, Q22, Q23, Q25")],
    "T1.6": [("§1.4.3", "Differentiators", "25–26", "Q26, Q29, Q30"),
             ("§1.4.4", "Integrators", "26–28", "Q27, Q28"),
             ("§1.4.5", "Not quite perfect…", "28", "background"),
             ("§1.7.10", "RC differentiators and integrators in the frequency domain", "51", "Q26, Q27")],
    "T1.7": [("§1.5.1", "Inductors", "28–30", "Q31, Q32, Q34, Q35"),
             ("§1.5.2", "Transformers", "30–31", "Q33")],
    "T1.8": [("§1.6.1", "Diodes", "31", "background"),
             ("§1.6.2", "Rectification", "31–32", "Q36"),
             ("§1.6.3", "Power-supply filtering", "32–33", "Q37, Q38, Q40"),
             ("§1.6.4", "Rectifier configurations for power supplies", "33–34", "Q38, Q39, Q40"),
             ("§1.6.5", "Regulators", "34–35", "background")],
    "T1.9": [("§1.6.6", "Circuit applications of diodes", "35–38", "Q41, Q42, Q43"),
             ("§1.6.7", "Inductive loads and diode protection", "38–39", "Q44"),
             ("§1.6.8", "Interlude: inductors as friends", "39–40", "Q45")],
    "T1.10": [("§1.7.1", "Frequency analysis of reactive circuits", "41–44", "Q46, Q50"),
              ("§1.7.2", "Reactance of inductors", "44", "Q46"),
              ("§1.7.3", "Voltages and currents as complex numbers", "44–45", "Q48"),
              ("§1.7.4", "Reactance of capacitors and inductors", "45–46", "Q46, Q47, Q48, Q50"),
              ("§1.7.5", "Ohm's law generalized", "46–47", "Q47, Q48, Q49")],
    "T1.11": [("§1.7.4", "Reactance of capacitors and inductors (Z of L and C)", "45–46", "background"),
              ("§1.7.6", "Power in reactive circuits (power factor)", "47–48", "Q51–Q55")],
    "T1.12": [("§1.7.1C–D", "Blocking capacitor; driving and loading RC filters", "43–44", "Q57, Q58"),
              ("§1.7.7", "Voltage dividers generalized", "48", "Q59"),
              ("§1.7.8", "RC highpass filters", "48–50", "Q57, Q58"),
              ("§1.7.9", "RC lowpass filters", "50–51", "Q56, Q58, Q60"),
              ("§1.7.10", "RC differentiators and integrators in the frequency domain", "51", "background"),
              ("§1.7.11", "Inductors versus capacitors", "51", "background"),
              ("§1.7.12", "Phasor diagrams", "51–52", "Q56"),
              ("§1.7.13", "\"Poles\" and decibels per octave", "52", "Q56, Q58, Q60")],
    "T1.13": [("§1.7.14", "Resonant circuits (parallel tank, series trap, Q)", "52–54", "Q61, Q62, Q65"),
              ("§1.7.15", "LC filters", "54", "Q63"),
              ("§1.7.16", "Other capacitor applications (bypassing, storage, timing)", "54–55", "Q64"),
              ("§1.7.17", "Thévenin's theorem generalized", "55", "Q65"),
              ("§1.8", "Putting it all together: an AM radio (cable detuning)", "55–56", "Q65")],
    "T1.14": [("§1.9.1", "Electromechanical devices: switches", "56–59", "Q66"),
              ("§1.9.2", "Electromechanical devices: relays (incl. solid-state relays)", "59", "Q70"),
              ("§1.9.3", "Connectors", "59–61", "Q68"),
              ("§1.9.4", "Indicators (meters, lamps, LEDs, displays)", "61–63", "Q67"),
              ("§1.9.5", "Variable components (pots, trimmers, varactors)", "63–64", "Q69")],
    "T1.15": [("§1.10", "A parting shot: confusing markings and itty-bitty components", "64–65", "Q72, Q74, Q75"),
              ("App. C", "Resistor types: E-series values, markings, SMT sizes, film types", "1104–1106", "Q71, Q72, Q73, Q75")],
}


def box(tid: str) -> str:
    rows = "\n".join(f"| {s} | {t} | {p} | {re.sub(r'Q(\d+)', r'Q1.\1', q)} |" for s, t, p, q in REFS[tid])
    return (f"## Topic reference — {tid}: where to read more in [1]\n\n"
            "| Section | Title | Page(s) | Used in |\n|---|---|---|---|\n"
            f"{rows}\n\n"
            "Page numbers are the printed page numbers of [1]; \"background\" sections are useful "
            "reading that no question in this topic is built on.\n")


def main():
    path = Path(__file__).resolve().parents[3] / "_Archive" / "Analog_QA" / "topics" / "ch01_foundations.md"
    text = path.read_text(encoding="utf-8")
    # drop old boxes so the script can be re-run
    text = re.sub(r"\n## Topic reference — .*?(?=\n## |\Z)", "\n", text, flags=re.S)
    parts = re.split(r"(?m)^(?=## T\d+\.\d+ )", text)
    out = [parts[0]]
    for chunk in parts[1:]:
        tid = re.match(r"## (T\d+\.\d+) ", chunk).group(1)
        chunk = chunk.rstrip("\n") + "\n"
        if tid in REFS:
            chunk += "\n" + box(tid)
        out.append(chunk + "\n")
    path.write_text("".join(out).rstrip("\n") + "\n", encoding="utf-8")
    print("topics with a reference box:", [t for t in REFS if f"Topic reference — {t}:" in "".join(out)])


if __name__ == "__main__":
    main()
