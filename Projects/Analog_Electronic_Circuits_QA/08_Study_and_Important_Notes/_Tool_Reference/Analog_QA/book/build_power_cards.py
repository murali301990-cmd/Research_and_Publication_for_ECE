"""Build the '200 power-supply interview questions' flash-card PDF (separate from the handbook).

Questions: power_questions.py; answers (written in batches): power_answers.py. Only answered
questions are printed. Each card links to handbook questions found by its keyword regex.

    python book/build_power_cards.py          # A4 deck and A5 print deck
    python book/build_power_cards.py --a4     # A4 only
    python book/build_power_cards.py --a5     # A5 only
"""
from __future__ import annotations

import datetime as dt
import html
import re
import sys

import build_book as bb
import build_component_cards as cc
import build_flashcards as fc
import power_figures as pf
from power_answers import ANSWERS
from power_questions import QUESTIONS, SECTIONS

OUT_NAME = "Power_Supply_200_Flash_Cards"


def esc(s: str) -> str:
    return html.escape(s)


def figs(n: int) -> str:
    sch, wav, label = pf.files(n)
    if not (sch or wav):
        return ""
    src = f" (from handbook {label})" if label else ""
    out = []
    if sch:
        out.append(f'<figure class="sch"><img src="{sch.as_uri()}"><figcaption>Circuit{src}</figcaption></figure>')
    if wav:
        out.append(f'<figure class="wav"><img src="{wav.as_uri()}"><figcaption>{"MATLAB plot of the device equations" if n in pf.CHART else "Simscape waveform"}{src}</figcaption></figure>')
    return f'<div class="figs">{"".join(out)}</div>'


def card(n: int, sec: str, ans: dict, see: list) -> str:
    fx = "".join(f"<code>{esc(x)}</code>" for x in ans.get("f", []))
    return (f'<div class="card"><div class="front"><div class="tag"><span class="qn">Q{n}</span>'
            f'<span class="tp">{esc(sec)}</span></div><div class="q">{esc(QUESTIONS[n])}</div></div>'
            f'<div class="fold">fold / cover here</div><div class="back">'
            f'<div class="lbl">Answer</div><div class="ans">{esc(ans["a"])}</div>'
            + (f'<div class="lbl">Key formulas</div><div class="fx">{fx}</div>' if fx else "")
            + (f'<div class="trap"><b>Interview trap:</b> {esc(ans["t"])}</div>' if ans.get("t") else "")
            + figs(n)
            + (f'<div class="see">Read in the handbook: {", ".join("Q" + s for s in see)}</div>' if see else "")
            + "</div></div>")


CSS = cc.CSS + """
.grid { grid-template-columns: 1fr; }
.ans { margin-top: 0.6mm; }
.figs { display: flex; gap: 3mm; align-items: flex-start; margin-top: 2mm; }
.figs figure { margin: 0; border: 1px solid #e2e8f0; border-radius: 1.5mm; padding: 1mm; background: #fff; }
.figs .sch { flex: 0 0 38%; } .figs .wav { flex: 1 1 auto; }
.figs img { width: 100%; max-height: 72mm; object-fit: contain; display: block; }
.figs figcaption { font-size: 7pt; color: #64748b; text-align: center; margin-top: 0.6mm; }
.cover .prog { margin-top: 4mm; font-size: 10pt; color: #b45309; }
"""

# A5 print edition: one card per A5 sheet (148 x 210 mm), figures stacked so they stay legible
CSS_A5 = CSS + """
@page { size: A5; margin: 7mm 7mm 9mm; @bottom-center { content: counter(page); font: 7pt sans-serif; color: #888; } }
body { font-size: 8.6pt; }
.cover { height: 186mm; padding: 0 6mm; }
.cover h1 { font-size: 20pt; } .cover .sub { font-size: 10.5pt; }
.cover .meta, .cover .how { margin-top: 5mm; } .cover .how { font-size: 8.4pt; padding: 3mm 4mm; }
.cover table { font-size: 8pt; margin-top: 4mm; }
.cover td:last-child { white-space: nowrap; }
h2.ch { font-size: 18pt; margin: 70mm 6mm 0; padding: 0 0 3mm; text-align: center; break-before: page; break-after: page; }
.grid { display: block; }
.card { break-before: page; break-inside: auto; margin: 0; }
.q { font-size: 10pt; }
.figs { flex-direction: column; align-items: stretch; gap: 2mm; }
.figs .sch, .figs .wav { flex: none; }
.figs .sch img { max-height: 38mm; } .figs .wav img { max-height: 54mm; }
.figs figcaption { margin-top: 0.3mm; } .figs figure { padding: 0.6mm; }
"""


def main(a5: bool = False) -> None:
    qs = cc.handbook_questions()
    body_secs, rows, done = [], [], 0
    for lo, hi, title in SECTIONS:
        cards = []
        for n in range(lo, hi + 1):
            if n not in ANSWERS:
                continue
            a = ANSWERS[n]
            see = [num for num, t in qs if a.get("kw") and re.search(a["kw"], t, flags=re.I)][:5]
            cards.append(card(n, title, a, see))
        done += len(cards)
        rows.append(f"<tr><td>Q{lo}–Q{hi}</td><td>{esc(title)}</td><td>{len(cards)}/{hi - lo + 1} cards</td></tr>")
        if cards:
            body_secs.append(f'<h2 class="ch">{esc(title)} (Q{lo}–Q{hi})</h2><div class="grid">{"".join(cards)}</div>')
    prog = ("" if done == len(QUESTIONS) else
            f'<div class="prog">This edition answers {done} of the {len(QUESTIONS)} questions; the rest follow in later batches.</div>')
    cover = f"""<section class="cover"><div class="k">Interview Preparation</div>
<h1>Electronics &amp; Power Supply: 200 Interview Questions</h1>
<div class="sub">Flash cards for general hardware and automotive (ECU) interviews</div>
<div class="meta">{done} cards &nbsp;·&nbsp; {dt.date.today().strftime('%B %Y')}</div>{prog}
<div class="how"><b>How to use:</b> read the question on the blue front, cover everything below the dashed line and
answer out loud, then check the model answer, the key formulas and the interview trap. "Read in the handbook" points
to {esc(bb.BOOK_TITLE)} questions (e.g. Q1.36) with a full worked answer, schematic and Simscape waveform; those links are
found by keyword, so a few are only loosely related.</div><table>{"".join(rows)}</table></section>"""
    doc = (f'<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>Electronics and Power Supply: 200 Interview Questions</title>'
           f'<style>{CSS_A5 if a5 else CSS}</style></head><body>{cover}{"".join(body_secs)}</body></html>')
    name = OUT_NAME + ("_A5" if a5 else "")
    hp, pp = bb.HTML_DIR / f"{name}.html", bb.PDF_DIR / f"{name}.pdf"
    hp.write_text(doc, encoding="utf-8")
    print(f"wrote {hp} ({done} of {len(QUESTIONS)} cards)")
    br = bb.find_browser()
    if br:
        bb.print_pdf(br, hp, pp)
        print(f"wrote {pp}")


if __name__ == "__main__":
    if "--a5" not in sys.argv:
        main(a5=False)
    if "--a4" not in sys.argv:
        main(a5=True)
