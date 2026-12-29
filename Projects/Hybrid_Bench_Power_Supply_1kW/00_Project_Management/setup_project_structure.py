#!/usr/bin/env python
"""Create the folders and the nine section files, and refresh their app-note tables.

    python setup_project_structure.py

Headings come from the table of contents in Master_Prompt.md, so there is one source.
A section file that already exists is never rewritten: only the table between the
two app-notes markers is refreshed. Stops with an error if a library id is unknown.
"""
import csv
import re
import sys
from pathlib import Path

PM = Path(__file__).resolve().parent
ROOT = PM.parent
OUT = PM / "Design_Sections"
LIB = ROOT.parent / "Power_Electronics_App_Notes_Library/01_Datasheets_and_References/App_Notes_Library/data/app_notes.csv"
FOLDERS = ["00_Project_Management/Design_Sections", "01_Datasheets_and_References",
           "02_Simulations_and_Calculations/Python", "03_Hardware_Design_ECAD",
           "06_Digital_Oscilloscope_CRO", "08_Study_and_Important_Notes",
           "09_Interactive_Sandboxes", "99_Archive"]
FILES = ["00_System_Overview.md", "01_PFC_Front_End.md", "02_LLC_Converter.md", "03_BMS_and_48V_Bus.md",
         "04_Bench_Channel.md", "05_Aux_and_USB_PD.md", "06_ISR_Timing.md", "07_Protection_and_Safety.md",
         "08_Verification_Matrix.md"]
START, END = "<!-- app-notes:start -->", "<!-- app-notes:end -->"


def read_toc():
    """{number: (title, [(level, text)])} from the prompt."""
    toc, cur = {}, None
    for line in (PM / "Master_Prompt.md").read_text(encoding="utf-8").splitlines():
        if m := re.match(r"### Section (\d): (.+)", line):
            cur = int(m[1])
            toc[cur] = (m[2].strip(), [])
        elif line.startswith("## "):
            cur = None
        elif cur is not None and (m := re.match(r"\* \*\*(\d\.\d)\*\* (.+)", line)):
            text = m[2].replace("**", "").rstrip(":").strip()
            toc[cur][1].append((2, f"{m[1]} {text}"))
        elif cur is not None and (m := re.match(r"  \* \*(.+?):\* (.+)", line)):
            toc[cur][1].append((3, f"{m[1]}: {m[2].strip()}"))
    return toc


def note_tables():
    lib = {r["id"]: r for r in csv.DictReader(LIB.open(encoding="utf-8-sig"))}
    rows = list(csv.DictReader((PM / "section_to_app_notes.csv").open(encoding="utf-8")))
    unknown = [r["id"] for r in rows if r["id"] not in lib]
    if unknown:
        sys.exit(f"Not in app_notes.csv: {unknown}")

    def line(r, with_section):
        n = lib[r["id"]]
        notes = n["notes"].lower()
        opened = "No, needs a TI login" if "login" in notes else "No, listing only" if "not opened" in notes else "Yes"
        first = f"| {r['section']} " if with_section else ""
        return (f"{first}| {n['id']} | [{n['serial_number']}]({n['official_url']}) | {n['official_title'].replace('|', '/')} "
                f"| {n['key_ics']} | {r['use_for']} | {opened} |")

    head = "| id | Document | Official title | Key ICs | Use it for | Opened when verified? |\n|---|---|---|---|---|---|"
    tables = {s: "\n".join([head, *(line(r, False) for r in rows if int(r["section"]) == s)]) for s in range(8)}
    tables[8] = "\n".join(["| Section " + head.split("\n")[0], "|---" + head.split("\n")[1], *(line(r, True) for r in rows)])
    return tables, len(rows)


def main():
    for f in FOLDERS:
        (ROOT / f).mkdir(parents=True, exist_ok=True)
    toc, (tables, n) = read_toc(), note_tables()
    if sorted(toc) != list(range(9)):
        sys.exit(f"Expected sections 0 to 8 in Master_Prompt.md, found {sorted(toc)}")
    for s, name in enumerate(FILES):
        path, (title, items) = OUT / name, toc[s]
        block = f"{START}\n{tables[s]}\n{END}"
        if path.exists():
            text = path.read_text(encoding="utf-8")
            if text.count(START) != 1 or text.count(END) != 1:
                sys.exit(f"{name}: app-notes markers missing or repeated; file left alone")
            a, b = text.index(START), text.index(END) + len(END)
            new, what = text[:a] + block + text[b:], "table refreshed"
        else:
            parts = [f"# Section {s}: {title}", "**Status:** not started",
                     "Values, names and thresholds come from [Section 0](00_System_Overview.md). Change them there first."]
            for level, text in items:
                parts += [f"{'#' * level} {text}", "_To be written._"]
                if text.startswith("8.1"):
                    parts[-1] = block
            if s != 8:
                parts += ["## Library documents for this section", block]
            new, what = "\n\n".join(parts) + "\n", "created"
        path.write_text(new, encoding="utf-8", newline="\n")
        print(f"{name}: {what}, {sum(1 for l, _ in items if l == 2)} topics, {sum(1 for l, _ in items if l == 3)} sub-topics")
    print(f"{n} library links, all ids found")


if __name__ == "__main__":
    main()
