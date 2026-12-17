"""Build the interview flash-card deck (a separate PDF) from the book's chapter files.

One card per question: the front is the interview question, the back holds what to remember:
the rule of thumb (part 4) and the key numbers from the simulation (part 6). Cards are laid out
two per row on A4, grouped by chapter and topic, so the deck can be read on screen or printed and
folded/cut along the dashed line.

    python book/build_flashcards.py          # chapters that are in the main book
    python book/build_flashcards.py --all    # every chapter file, finished or not
"""
from __future__ import annotations

import argparse
import datetime as dt
import html
import re
from pathlib import Path

import build_book as bb

OUT_NAME = "Interview_Flash_Cards"
PILLAR_SHORT = {
    "core": ("Core", "#1d4ed8"),
    "power": ("Power & BMS", "#b45309"),
    "pcb": ("PCB / SI / EMI", "#047857"),
    "lab": ("Lab bring-up", "#7c3aed"),
}


def pillar_of(src: str) -> tuple[str, str]:
    p = src.split("|", 1)[1].lower() if "|" in src else ""
    for key, val in PILLAR_SHORT.items():
        if key in p:
            return val
    return ("", "#6b7280")


def inline(text: str) -> str:
    text = re.sub(r"!\[[^\]]*\]\([^)]*\)", "", text)
    return bb.md_inline(text.strip())


def key_points(p6: str, n: int = 3) -> list[str]:
    """First n bullets of the 'Key points (from the simulation)' list."""
    m = re.search(r"Key points[^\n]*\n(.*)", p6, flags=re.S)
    if not m:
        return []
    out = []
    for line in m.group(1).splitlines():
        s = line.strip()
        if s.startswith(("- ", "* ")):
            out.append(s[2:])
        elif out and (s.startswith("**") or s.startswith("#")):
            break
        if len(out) >= n:
            break
    return out


def first_tricky(p3: str) -> str:
    for line in p3.splitlines():
        s = line.strip()
        if s.startswith(("- ", "* ")):
            return s[2:]
    return ""


def parse(path: Path, chnum: str) -> dict:
    text = bb.strip_navigation(path.read_text(encoding="utf-8"))
    title = next((l[2:] for l in text.splitlines() if l.startswith("# ")), path.stem)
    title = re.sub(r"\s*[—-]\s*Q&A\s*$", "", title).strip()
    topics, cur_topic, qn = [], None, 0
    blocks = re.split(r"(?m)^(?=## )", text)
    for b in blocks:
        head = b.split("\n", 1)[0]
        mt = re.match(r"^##\s+(T[\dA]+\.\d+)\s+(.+)$", head)
        mq = re.match(r"^##\s+Question\s*\d*\s*[:.]\s*(.+)$", head)
        if mt:
            cur_topic = {"id": mt.group(1), "title": mt.group(2).strip(), "cards": []}
            topics.append(cur_topic)
        elif mq:
            qn += 1
            parts = bb.split_parts(b.split("\n", 1)[1] if "\n" in b else "")
            if cur_topic is None:
                cur_topic = {"id": "", "title": "", "cards": []}
                topics.append(cur_topic)
            cur_topic["cards"].append({
                "num": f"{chnum}.{qn}", "q": mq.group(1).strip(),
                "src": parts.get("src", ""), "rule": parts.get("p4", ""),
                "keys": key_points(parts.get("p6", "")), "tricky": first_tricky(parts.get("p3", "")),
            })
    return {"num": chnum, "title": title, "topics": [t for t in topics if t["cards"]]}


def card_html(c: dict, topic_id: str) -> str:
    pill, col = pillar_of(c["src"])
    keys = c["keys"] or ([c["tricky"]] if c["tricky"] else [])
    keys_html = "".join(f"<li>{inline(k)}</li>" for k in keys)
    rule = inline(c["rule"]) if c["rule"] else ""
    return (f'<div class="card"><div class="front">'
            f'<div class="tag"><span class="qn">Q{c["num"]}</span><span class="tp">{html.escape(topic_id)}</span>'
            + (f'<span class="pl" style="color:{col};border-color:{col}">{pill}</span>' if pill else "")
            + f'</div><div class="q">{inline(c["q"])}</div></div>'
            f'<div class="fold">fold / cover here</div><div class="back">'
            + (f'<div class="lbl">Remember</div><div class="rule">{rule}</div>' if rule else "")
            + (f'<div class="lbl">Key numbers</div><ul>{keys_html}</ul>' if keys_html else "")
            + "</div></div>")


CSS = """
@page { size: A4; margin: 11mm 10mm 12mm; @bottom-center { content: counter(page); font: 8pt sans-serif; color: #888; } }
* { box-sizing: border-box; }
body { margin: 0; font-family: "Segoe UI", "Noto Sans", sans-serif; color: #1f2937; font-size: 8.4pt; line-height: 1.32; }
.cover { height: 260mm; display: flex; flex-direction: column; justify-content: center; padding: 0 18mm; break-after: page;
         border-left: 6px solid #1d4ed8; }
.cover .k { font: 600 10pt sans-serif; letter-spacing: .18em; text-transform: uppercase; color: #1d4ed8; }
.cover h1 { font-size: 30pt; margin: 4mm 0 2mm; line-height: 1.1; }
.cover .sub { font-size: 13pt; color: #374151; }
.cover .meta { margin-top: 10mm; font-size: 10pt; color: #4b5563; }
.cover .how { margin-top: 10mm; font-size: 9.5pt; background: #eef3ff; border-radius: 2mm; padding: 4mm 5mm; max-width: 150mm; }
.cover table { border-collapse: collapse; margin-top: 6mm; font-size: 9.5pt; }
.cover td { padding: 1mm 4mm 1mm 0; }
h2.ch { font-size: 15pt; color: #1d4ed8; margin: 0 0 3mm; padding-bottom: 1.5mm; border-bottom: 2px solid #1d4ed8; break-after: avoid; }
section.chap { break-before: page; }
h3.tp { font-size: 9.6pt; color: #374151; margin: 3mm 0 2mm; break-after: avoid; text-transform: uppercase; letter-spacing: .04em; }
.grid { display: grid; grid-template-columns: 1fr 1fr; gap: 3mm; }
.card { break-inside: avoid; border: 1px solid #cbd5e1; border-radius: 2.2mm; overflow: hidden; display: flex; flex-direction: column; }
.front { background: #f1f5ff; padding: 2.2mm 3mm 2.6mm; }
.tag { display: flex; gap: 2mm; align-items: center; margin-bottom: 1.2mm; }
.qn { font-weight: 700; color: #fff; background: #1d4ed8; border-radius: 1mm; padding: 0.2mm 1.6mm; font-size: 7.8pt; }
.tp { color: #64748b; font-size: 7.4pt; }
.pl { margin-left: auto; font-size: 6.8pt; border: 1px solid; border-radius: 3mm; padding: 0 1.6mm; }
.q { font-weight: 650; font-size: 8.9pt; }
.fold { text-align: right; font-size: 6pt; color: #94a3b8; border-top: 1px dashed #94a3b8; padding: 0.3mm 2mm 0; letter-spacing: .05em; }
.back { padding: 0.6mm 3mm 2.4mm; }
.lbl { font-size: 6.8pt; font-weight: 700; color: #b45309; text-transform: uppercase; letter-spacing: .06em; margin-top: 1.2mm; }
.rule { background: #fff7e0; border-left: 3px solid #d97706; padding: 1mm 2mm; margin-top: 0.6mm; }
ul { margin: 0.6mm 0 0 4mm; padding: 0; }
li { margin: 0.4mm 0; }
code { font-family: Consolas, monospace; font-size: 7.6pt; background: #eef2f7; padding: 0 0.6mm; border-radius: 0.6mm; }
p { margin: 0; }
"""


def render(chapters: list) -> str:
    n_cards = sum(len(t["cards"]) for c in chapters for t in c["topics"])
    rows = "".join(f'<tr><td>Chapter {c["num"]}</td><td>{html.escape(c["title"])}</td>'
                   f'<td>{sum(len(t["cards"]) for t in c["topics"])} cards</td></tr>' for c in chapters)
    out = [f"""<section class="cover"><div class="k">Interview Preparation</div>
<h1>Interview Flash Cards</h1><div class="sub">Key points to remember, from the {html.escape(bb.BOOK_TITLE)}</div>
<div class="meta">{n_cards} cards &nbsp;·&nbsp; {dt.date.today().strftime('%B %Y')}</div>
<div class="how"><b>How to use:</b> read the question on the blue front, cover everything below the dashed
line and answer out loud, then check the rule of thumb and the key numbers. Each card's number (e.g. Q1.8)
is the question number in the handbook, where the full answer, calculation, schematic and Simscape waveform are.</div>
<table>{rows}</table></section>"""]
    for c in chapters:
        out.append(f'<section class="chap"><h2 class="ch">Chapter {c["num"]} · {html.escape(c["title"])}</h2>')
        for t in c["topics"]:
            out.append(f'<h3 class="tp">{html.escape(t["id"])} {html.escape(t["title"])}</h3><div class="grid">')
            out += [card_html(card, t["id"]) for card in t["cards"]]
            out.append("</div>")
        out.append("</section>")
    return (f'<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>Interview Flash Cards</title>'
            f'<style>{CSS}</style></head><body>{"".join(out)}</body></html>')


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--all", action="store_true", help="include unfinished chapters")
    args = ap.parse_args()
    topics_dir = bb.TOPICS_DIR
    chs = bb.discover_chapters(topics_dir)
    if not args.all:
        import progress_dashboard
        done = {c["ch"] for c in progress_dashboard.measure()
                if c["topics"] and all(t["pct"] >= 100 for t in c["topics"])}
        chs = [c for c in chs if c[0] in done or str(c[0]) in bb.INCLUDE_IN_PROGRESS]
    chapters = [parse(topics_dir / f, num) for num, f, _ in chs]
    chapters = [c for c in chapters if c["topics"]]
    html_path, pdf_path = bb.HTML_DIR / f"{OUT_NAME}.html", bb.PDF_DIR / f"{OUT_NAME}.pdf"
    html_path.write_text(render(chapters), encoding="utf-8")
    print(f"wrote {html_path}  ({len(chapters)} chapters, "
          f"{sum(len(t['cards']) for c in chapters for t in c['topics'])} cards)")
    browser = bb.find_browser()
    if browser:
        bb.print_pdf(browser, html_path, pdf_path)
        print(f"wrote {pdf_path}")


if __name__ == "__main__":
    main()
