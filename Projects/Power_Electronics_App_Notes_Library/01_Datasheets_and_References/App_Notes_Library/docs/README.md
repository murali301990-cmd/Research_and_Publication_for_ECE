# Power Electronics Application Notes Library

146 official Texas Instruments and Analog Devices documents, sorted into 8 categories. It holds links and descriptions only, never the vendors' PDFs.

| Category | TI | ADI | Total |
|---|---|---|---|
| [Switch-Mode Power Supplies (SMPS)](01_smps.md) | 14 | 11 | 25 |
| [Power Factor Correction (PFC)](02_pfc.md) | 14 | 2 | 16 |
| [DC-DC Converters](03_dc_dc.md) | 16 | 9 | 25 |
| [AC-DC Converters](04_ac_dc.md) | 12 | 3 | 15 |
| [DC-AC Inverters](05_dc_ac.md) | 12 | 5 | 17 |
| [AC-AC Converters](06_ac_ac.md) | 9 | 0 | 9 (few exist) |
| [Gate Drive](07_gate_drive.md) | 13 | 3 | 16 |
| [Battery Management Systems (BMS)](08_bms.md) | 14 | 9 | 23 |

## Origin

The company that first published each document, since both vendors acquired others.

| Vendor | Origin | Documents |
|---|---|---|
| ADI | ADI | 15 |
| ADI | Linear Technology (LTC) | 25 |
| ADI | Maxim | 1 |
| ADI | Trinamic | 1 |
| TI | National | 3 |
| TI | TI | 97 |
| TI | Unitrode | 4 |

None of the documents checked came from Burr-Brown or PMI.

## How to read a row

- **Not confirmed** means the value was not seen in the pages checked. Open the document for it.
- **None (general)** means the document is not about a particular IC.
- **Serial numbers** leave off the revision letter. LTC notes are written `AN19`; ADI and Trinamic notes `AN-1535`.
- **A document that fits two categories** has one row, and its notes name the other category.
- **Analog Devices entries:** analog.com blocks scripted access, so most were confirmed from analog.com listings and not from the full document. Their notes say so.

## Left out on purpose

| Serial | Reason |
|---|---|
| `AN49`, `DN546` | Listed on ADI product pages, but no English PDF was found |
| `SLUA533`, `SLUA995` | ti.com returns "not found" |
| `TIDA-00951`, `TIDA-00961` | Design pages are no longer on ti.com |
| `SLUA648` | Programming software for the bq77910, not cell balancing |
| `SLVA670` | DC load-switch inrush, not a power converter |

## Update it

Edit `data/app_notes.csv`, then run these from the `App_Notes_Library` folder:

```powershell
python scripts/build_docs.py
```

```powershell
python scripts/validate_data.py --links
```

The target is 10 to 25 documents per category. Take every number, title and link from an official page, and keep existing `id` values.
