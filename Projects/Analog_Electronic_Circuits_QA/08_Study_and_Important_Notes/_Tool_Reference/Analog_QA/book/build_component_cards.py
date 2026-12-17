"""Build the component & basic-circuit flash-card PDF (separate from the handbook).

One card per component or basic circuit (content in component_cards.py): the front is the interview
prompt, the back holds the key formulas, what to remember, the classic trap, and the handbook
questions to read for detail (found by matching keywords against the question titles).

    python book/build_component_cards.py
"""
from __future__ import annotations

import datetime as dt
import html
import re

import build_book as bb
import build_flashcards as fc
from component_cards import CARDS

OUT_NAME = "Component_Circuit_Flash_Cards"


def handbook_questions():
    chs = bb.discover_chapters(bb.TOPICS_DIR)
    import progress_dashboard
    done = {c["ch"] for c in progress_dashboard.measure()
            if c["topics"] and all(t["pct"] >= 100 for t in c["topics"])}
    chs = [c for c in chs if c[0] in done or str(c[0]) in bb.INCLUDE_IN_PROGRESS]
    qs = []
    for num, f, _ in chs:
        ch = fc.parse(bb.TOPICS_DIR / f, num)
        qs += [(card["num"], card["q"]) for t in ch["topics"] for card in t["cards"]]
    return qs


def esc(s: str) -> str:
    return html.escape(s)


def card_html(c: dict, see: list) -> str:
    f = "".join(f"<code>{esc(x)}</code>" for x in c["formulas"])
    pts = "".join(f"<li>{esc(p)}</li>" for p in c["points"])
    see_html = ", ".join(f"Q{n}" for n in see) if see else ""
    return (f'<div class="card"><div class="front"><div class="tag"><span class="cat">{esc(c["cat"])}</span></div>'
            f'<div class="nm">{esc(c["name"])}</div><div class="q">{esc(c["front"])}</div></div>'
            f'<div class="fold">fold / cover here</div><div class="back">'
            f'<div class="lbl">Key formulas</div><div class="fx">{f}</div>'
            f'<div class="lbl">Remember</div><ul>{pts}</ul>'
            f'<div class="trap"><b>Interview trap:</b> {esc(c["trap"])}</div>'
            + (f'<div class="see">Read in the handbook: {see_html}</div>' if see_html else "")
            + "</div></div>")


CSS = fc.CSS + """
.cat { font-size: 7pt; font-weight: 700; color: #1d4ed8; text-transform: uppercase; letter-spacing: .06em; }
.nm { font-size: 12pt; font-weight: 750; color: #0f172a; margin: 0.6mm 0 0.8mm; }
.fx { display: flex; flex-wrap: wrap; gap: 1mm; margin-top: 0.8mm; }
.fx code { font-size: 7.8pt; background: #eef2ff; border: 1px solid #c7d2fe; padding: 0.4mm 1.4mm; }
.trap { margin-top: 1.6mm; background: #fef2f2; border-left: 3px solid #dc2626; padding: 1mm 2mm; }
.see { margin-top: 1.2mm; font-size: 7.2pt; color: #475569; }
h2.ch { break-before: page; }
"""


def main() -> None:
    qs = handbook_questions()
    cats, by = [], {}
    for c in CARDS:
        if c["cat"] not in by:
            cats.append(c["cat"])
            by[c["cat"]] = []
        see = [n for n, t in qs if re.search(c["kw"], t, flags=re.I)][:6]
        by[c["cat"]].append(card_html(c, see))
    rows = "".join(f"<tr><td>{esc(k)}</td><td>{len(by[k])} cards</td></tr>" for k in cats)
    body = [f"""<section class="cover"><div class="k">Interview Preparation</div>
<h1>Components &amp; Basic Circuits</h1><div class="sub">Flash cards: key points to remember for hardware interviews</div>
<div class="meta">{len(CARDS)} cards &nbsp;·&nbsp; {dt.date.today().strftime('%B %Y')}</div>
<div class="how"><b>How to use:</b> read the component or circuit and the question on the front, cover everything
below the dashed line and answer out loud: the formulas, what to check, and the classic trap. Then compare.
"Read in the handbook" lists the {esc(bb.BOOK_TITLE)} questions (e.g. Q1.8) with the full worked answer,
schematic and Simscape waveform.</div><table>{rows}</table></section>"""]
    for k in cats:
        body.append(f'<h2 class="ch">{esc(k)}</h2><div class="grid">{"".join(by[k])}</div>')
    doc = (f'<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>Components and Basic Circuits Flash Cards</title>'
           f'<style>{CSS}</style></head><body>{"".join(body)}</body></html>')
    hp, pp = bb.HTML_DIR / f"{OUT_NAME}.html", bb.PDF_DIR / f"{OUT_NAME}.pdf"
    hp.write_text(doc, encoding="utf-8")
    print(f"wrote {hp} ({len(CARDS)} cards)")
    br = bb.find_browser()
    if br:
        bb.print_pdf(br, hp, pp)
        print(f"wrote {pp}")


if __name__ == "__main__":
    main()
