"""Build data/app_notes.json and docs/*.md from data/app_notes.csv, the only file edited by hand.

    python scripts/build_docs.py
"""
import json
from collections import Counter

from library import (CATEGORIES, CSV_PATH, DOCS, FIELDS, JSON_PATH, MAX_DOCS, MIN_DOCS, SPARSE,
                     read_rows, sort_key)


def cell(text):
    return text.replace("|", "\\|")


def category_page(cat, rows):
    out = [f"# {CATEGORIES[cat][2]}", "", f"{len(rows)} documents. [Back to the index](README.md)", ""]
    if cat in SPARSE:
        out += [f"> **Few documents exist.** {SPARSE[cat]}", ""]
    for sub in dict.fromkeys(r["subcategory"] for r in rows):
        out += [f"## {sub}", "",
                "| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |",
                "|---|---|---|---|---|---|---|---|"]
        for r in (x for x in rows if x["subcategory"] == sub):
            out.append("| " + " | ".join([f"[`{r['serial_number']}`]({r['official_url']})"] + [
                cell(r[k]) for k in ("official_title", "circuit_name", "key_ics", "power_or_voltage_class",
                                     "doc_type", "origin", "notes")]) + " |")
        out.append("")
    return "\n".join(out)


def readme(rows):
    n = Counter((r["category"], r["vendor"]) for r in rows)
    out = ["# Power Electronics Application Notes Library", "",
           f"{len(rows)} official Texas Instruments and Analog Devices documents, sorted into "
           f"{len(CATEGORIES)} categories. It holds links and descriptions only, never the vendors' PDFs.", "",
           "| Category | TI | ADI | Total |", "|---|---|---|---|"]
    for cat, (_, page, head) in CATEGORIES.items():
        ti, adi = n[cat, "TI"], n[cat, "ADI"]
        out.append(f"| [{head}]({page}) | {ti} | {adi} | {ti + adi}{' (few exist)' if cat in SPARSE else ''} |")
    out += ["", "## Origin", "", "The company that first published each document, since both vendors "
            "acquired others.", "", "| Vendor | Origin | Documents |", "|---|---|---|"]
    for (v, o), c in sorted(Counter((r["vendor"], r["origin"]) for r in rows).items()):
        out.append(f"| {v} | {o} | {c} |")
    out += ["", "None of the documents checked came from Burr-Brown or PMI.", "",
            "## How to read a row", "",
            "- **Not confirmed** means the value was not seen in the pages checked. Open the document for it.",
            "- **None (general)** means the document is not about a particular IC.",
            "- **Serial numbers** leave off the revision letter. LTC notes are written `AN19`; "
            "ADI and Trinamic notes `AN-1535`.",
            "- **A document that fits two categories** has one row, and its notes name the other category.",
            "- **Analog Devices entries:** analog.com blocks scripted access, so most were confirmed from "
            "analog.com listings and not from the full document. Their notes say so.", "",
            "## Left out on purpose", "", "| Serial | Reason |", "|---|---|",
            "| `AN49`, `DN546` | Listed on ADI product pages, but no English PDF was found |",
            "| `SLUA533`, `SLUA995` | ti.com returns \"not found\" |",
            "| `TIDA-00951`, `TIDA-00961` | Design pages are no longer on ti.com |",
            "| `SLUA648` | Programming software for the bq77910, not cell balancing |",
            "| `SLVA670` | DC load-switch inrush, not a power converter |", "",
            "## Update it", "", "Edit `data/app_notes.csv`, then run these from the `App_Notes_Library` folder:", "", "```powershell",
            "python scripts/build_docs.py", "```", "", "```powershell",
            "python scripts/validate_data.py --links", "```", "",
            f"The target is {MIN_DOCS} to {MAX_DOCS} documents per category. Take every number, title and link "
            "from an official page, and keep existing `id` values.", ""]
    return "\n".join(out)


def outputs(rows):
    """{path: text} for every generated file; validate_data.py compares these with the disk."""
    data = [{k: r[k] for k in FIELDS} for r in rows]
    files = {JSON_PATH: json.dumps(data, indent=2, ensure_ascii=False) + "\n", DOCS / "README.md": readme(rows)}
    for cat, (_, page, _) in CATEGORIES.items():
        files[DOCS / page] = category_page(cat, [r for r in rows if r["category"] == cat])
    return files


if __name__ == "__main__":
    rows = sorted(read_rows(), key=sort_key)
    DOCS.mkdir(exist_ok=True)
    for path, text in outputs(rows).items():
        path.write_text(text, encoding="utf-8", newline="\n")
    print(f"Built {JSON_PATH.name} and {len(CATEGORIES) + 1} pages from {len(rows)} rows in {CSV_PATH.name}")
