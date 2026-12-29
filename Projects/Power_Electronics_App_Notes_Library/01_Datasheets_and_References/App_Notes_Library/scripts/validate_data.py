"""Check the library. Exit code 0 = no errors.

    python scripts/validate_data.py            # offline checks
    python scripts/validate_data.py --links    # also open every ti.com link (about 30 s)

analog.com blocks scripted requests, so its links are only checked for form.
"""
import re
import sys
import urllib.error
import urllib.request
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from datetime import date
from urllib.parse import urlparse

from build_docs import outputs
from library import CATEGORIES, DOC_TYPES, FIELDS, MAX_DOCS, MIN_DOCS, ORIGINS, SPARSE, read_rows, sort_key

HOSTS = {"TI": "www.ti.com", "ADI": "www.analog.com"}
TI_SERIAL = re.compile(r"(SLUA|SLVA|SNVA|SLUP|SLYT|SPRAB|SLLA|SLAA|SLYY|SDAA|TIDU)[A-Z0-9]{2,4}|TID[AM]-[A-Z0-9-]+|PMP\d{4,5}")
ADI_SERIAL = {  # each origin keeps its own number format
    "Linear Technology (LTC)": re.compile(r"(AN|DN)\d+|DC\d{4}[A-Z]"),
    "ADI": re.compile(r"(AN|CN)-\d{4}|DC\d{4}[A-Z]"),
    "PMI": re.compile(r"AN-\d+"), "Trinamic": re.compile(r"AN-\d{3}"), "Maxim": re.compile(r"APP \d+"),
}


def check_rows(rows):
    err, warn = [], []
    if not rows or list(rows[0]) != FIELDS:
        return ["CSV columns differ from the agreed schema"], warn
    for field in ("id", "serial_number", "official_url"):
        err += [f"duplicate {field}: {v}" for v, n in Counter(r[field].lower() for r in rows).items() if n > 1]
    for r in rows:
        who = r["id"] or r["serial_number"]
        err += [f"{who}: {k} is empty" for k in FIELDS if k != "notes" and not (r[k] or "").strip()]
        err += [f"{who}: {k} has stray spaces" for k in FIELDS if r[k] != r[k].strip()]
        if r["category"] not in CATEGORIES or r["vendor"] not in ORIGINS:
            err.append(f"{who}: unknown category or vendor")
            continue
        if r["origin"] not in ORIGINS[r["vendor"]]:
            err.append(f"{who}: origin {r['origin']} does not belong to {r['vendor']}")
        if r["doc_type"] not in DOC_TYPES:
            err.append(f"{who}: unknown doc_type {r['doc_type']}")
        if not re.fullmatch(rf"{CATEGORIES[r['category']][0]}-{r['vendor']}-\d{{3}}", r["id"]):
            err.append(f"{who}: id does not match its category and vendor")
        pattern = TI_SERIAL if r["vendor"] == "TI" else ADI_SERIAL.get(r["origin"])
        if pattern and not pattern.fullmatch(r["serial_number"]):
            err.append(f"{who}: serial {r['serial_number']} is not in the {r['origin']} format")
        url = urlparse(r["official_url"])
        if url.scheme != "https" or url.hostname != HOSTS[r["vendor"]]:
            err.append(f"{who}: link is not on {HOSTS[r['vendor']]}")
        try:
            if date.fromisoformat(r["verified_date"]) > date.today():
                err.append(f"{who}: verified_date is in the future")
        except ValueError:
            err.append(f"{who}: verified_date is not YYYY-MM-DD")
    if not err:
        if rows != sorted(rows, key=sort_key):
            err.append("rows are not sorted by category, vendor, serial number")
        for cat in CATEGORIES:
            n = sum(r["category"] == cat for r in rows)
            if not MIN_DOCS <= n <= MAX_DOCS and cat not in SPARSE:
                warn.append(f"{cat} has {n} documents (target {MIN_DOCS} to {MAX_DOCS})")
        for path, text in outputs(rows).items():
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                err.append(f"{path.name} is out of date: run build_docs.py")
    return err, warn


def open_link(row):
    req = urllib.request.Request(row["official_url"], headers={"User-Agent": "Mozilla/5.0", "Range": "bytes=0-2047"})
    for _ in range(2):
        try:
            with urllib.request.urlopen(req, timeout=15) as res:
                return row, res.status
        except urllib.error.HTTPError as e:
            return row, e.code
        except OSError as e:
            code = type(e).__name__
    return row, code


def check_links(rows):
    err, warn = [], []
    with ThreadPoolExecutor(8) as pool:
        for r, code in pool.map(open_link, [r for r in rows if r["vendor"] == "TI"]):
            if code in (200, 206) or (code in (401, 403) and "login" in r["notes"]):
                continue
            (err if code in (404, 410) else warn).append(f"{r['id']} {r['serial_number']}: link returned {code}")
    return err, warn


if __name__ == "__main__":
    rows = read_rows()
    err, warn = check_rows(rows)
    if "--links" in sys.argv:
        e, w = check_links(rows)
        err, warn = err + e, warn + w
    for w in warn:
        print("warning:", w)
    for e in err:
        print("ERROR:", e)
    print(f"{len(rows)} rows, {len(err)} errors, {len(warn)} warnings")
    sys.exit(1 if err else 0)
