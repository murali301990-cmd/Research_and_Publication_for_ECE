"""Shared definitions for the app-notes library (used by build_docs.py and validate_data.py)."""
import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CSV_PATH = ROOT / "data" / "app_notes.csv"
JSON_PATH = ROOT / "data" / "app_notes.json"
DOCS = ROOT / "docs"

FIELDS = ("id vendor origin category subcategory doc_type serial_number circuit_name official_title "
          "key_ics power_or_voltage_class official_url verified_date notes").split()

# category -> (id prefix, docs file, heading)
CATEGORIES = {
    "SMPS": ("SMPS", "01_smps.md", "Switch-Mode Power Supplies (SMPS)"),
    "PFC": ("PFC", "02_pfc.md", "Power Factor Correction (PFC)"),
    "DC-DC": ("DCDC", "03_dc_dc.md", "DC-DC Converters"),
    "AC-DC": ("ACDC", "04_ac_dc.md", "AC-DC Converters"),
    "DC-AC": ("DCAC", "05_dc_ac.md", "DC-AC Inverters"),
    "AC-AC": ("ACAC", "06_ac_ac.md", "AC-AC Converters"),
    "Gate Drive": ("GATE", "07_gate_drive.md", "Gate Drive"),
    "BMS": ("BMS", "08_bms.md", "Battery Management Systems (BMS)"),
}
ORIGINS = {
    "TI": {"TI", "National", "Burr-Brown", "Unitrode"},
    "ADI": {"ADI", "Linear Technology (LTC)", "PMI", "Maxim", "Trinamic"},
}
DOC_TYPES = {"Application Note", "Design Note", "Seminar Paper", "Reference Design",
             "Circuits from the Lab", "Demo Manual", "White Paper"}
MIN_DOCS, MAX_DOCS = 10, 25
# Categories known to have few official documents. They stay short instead of being padded.
SPARSE = {
    "AC-AC": "Neither vendor publishes much here. TI covers TRIAC control, AC solid-state relays and a GaN "
             "cycloconverter. No Analog Devices document on AC-AC conversion was found, and no numbered "
             "application note on a matrix converter from either vendor.",
}


def read_rows():
    with open(CSV_PATH, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def sort_key(row):
    return list(CATEGORIES).index(row["category"]), row["vendor"], row["serial_number"]
