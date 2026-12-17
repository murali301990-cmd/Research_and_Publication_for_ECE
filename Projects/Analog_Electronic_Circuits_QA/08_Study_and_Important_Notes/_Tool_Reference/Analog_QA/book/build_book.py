#!/usr/bin/env python3
"""Build the print-ready "Hardware & Electronics Interview Handbook".

Reads every topic file in ../topics, embeds the figures from ../diagrams, and
writes one self-contained HTML file (no external links or fonts to fetch) that
is ready for Print -> Save as PDF.  With Edge or Chrome installed it also
renders the PDF itself and fills the Table of Contents with real page numbers.

Two Q&A styles are understood:

  Short style        ### Q: question text
                     **A:** answer ... (optional "**Rule of thumb:** ..." line)

  6-part style       ## Question 7: question text
                     * **Source & Skill Tag:** AoE section | skill pillar
                     * **1. Direct Answer:** ...
                     * **2. Step-by-Step Calculation:** ...
                     * **3. Tricky Points Top Companies Ask:** ...
                     * **4. Easy-to-Remember Rule of Thumb (Memory Trick):** ...
                     * **5. Circuit Diagram:**   (fenced ``` block)
                     * **6. Circuit Waveform:**  (fenced ``` block)

A 6-part question always starts on a fresh page.  It is laid out as two
unbreakable groups -- [question, answer, calculation, diagram] and
[waveform, tricky points, rule-of-thumb box] -- so it either fits on one page
or splits cleanly onto two.  Diagrams and waveforms are never sliced.

Usage:
    python build_book.py              # HTML + PDF (if Edge/Chrome is found)
    python build_book.py --no-pdf     # HTML only
"""
from __future__ import annotations

import argparse
import base64
import datetime as dt
import html
import re
import shutil
import subprocess
import tempfile
import textwrap
from dataclasses import dataclass, field
from pathlib import Path

import markdown

ROOT = Path(__file__).resolve().parent.parent
# 08 layout: final books go flat into 08/HTML and 08/PDF (shown on the dashboard); tool files
# (scripts, diagrams) live in 08/_Tool_Reference/Analog_QA; topic .md notes in 08/_Archive/Analog_QA/topics.
N8 = ROOT.parents[1]
TOPICS_DIR = N8 / "_Archive" / ROOT.name / "topics"
HTML_DIR, PDF_DIR = N8 / "HTML", N8 / "PDF"
BOOK_TITLE = "Hardware & Electronics Interview Handbook"
BOOK_SUBTITLE = "Analog, Power, PCB and Lab Bring-Up — Practical Q&A"
REFERENCES = [
    "P. Horowitz and W. Hill, <i>The Art of Electronics</i>, 3rd ed. Cambridge, UK: Cambridge University Press, 2015.",
]
OUT_NAME = "Hardware_Electronics_Interview_Handbook"

# Book chapters, in study-plan order (T1.1, T1.2, ...).  Each file holds "## T<n>.<m> ..." topic
# sections followed by their 6-part questions.  Older short-style topic files are not part of the book.
CHAPTERS = []  # filled by discover_chapters(): [(number, file name, reading list), ...]
CHAPTER_RE = re.compile(r"^ch(\d{2}|A)_[\w-]+\.md$")


def discover_chapters(topics: Path, only=None) -> list:
    """Book chapters = topics/chNN_<name>.md (NN = 01..15) and topics/chA_<name>.md (appendix),
    in chapter order.  The chapter number comes from the file name, so a missing chapter never
    renumbers the others.  `only` limits the build to some chapter numbers (e.g. ['02'])."""
    found = []
    for p in topics.glob("ch*.md"):
        m = CHAPTER_RE.match(p.name)
        if not m:
            continue
        tok = m.group(1)
        if only and tok not in only and tok.lstrip("0") not in only:
            continue
        found.append((tok, p.name))
    found.sort(key=lambda x: (x[0] == "A", int(x[0]) if x[0] != "A" else 0))
    return [(tok if tok == "A" else str(int(tok)), name, []) for tok, name in found]

PART_KEYS = {  # marker text (lower-case prefix) -> part key
    "source & skill tag": "src",
    "source reference": "src",
    "source": "src",
    "1. direct answer": "p1",
    "2. step-by-step calculation": "p2",
    "3. tricky points": "p3",
    "4. easy-to-remember": "p4",
    "5. circuit diagram": "p5",
    "6. circuit waveform": "p6",
}
PART_TITLES = {
    "p1": "Direct Answer",
    "p2": "Step-by-Step Calculation",
    "p3": "Tricky Points Top Companies Ask",
    "p4": "Easy-to-Remember Rule of Thumb",
    "p5": "Circuit Diagram",
    "p6": "Circuit Waveform",
}


# --------------------------------------------------------------------------- model
@dataclass
class Entry:
    kind: str                     # "section" | "qa" | "q6" | "figure" | "ref"
    title: str = ""
    body: str = ""                # rendered HTML
    parts: dict = field(default_factory=dict)
    anchor: str = ""
    number: str = ""


@dataclass
class Chapter:
    number: int
    title: str
    reading: list
    anchor: str
    entries: list = field(default_factory=list)


# --------------------------------------------------------------------------- markdown helpers
_md = markdown.Markdown(extensions=["tables", "fenced_code", "sane_lists"])
LIST_RE = re.compile(r"^\s*([-*+]|\d+\.)\s")
FIG_LINK_RE = re.compile(r"\[([^\]]+)\]\((?:\.\./)?diagrams/([\w.-]+)\)")
LINK_RE = re.compile(r"(?<!!)\[([^\]]+)\]\([^)]+\)")


def separate_blocks(text: str) -> str:
    """Insert the blank lines Python-Markdown needs before lists, tables and
    rule-of-thumb lines that follow a paragraph directly (outside code fences)."""
    out, prev, in_fence = [], "", False
    for line in text.split("\n"):
        s = line.strip()
        if s.startswith("```"):
            in_fence = not in_fence
            out.append(line)
            prev = line
            continue
        if not in_fence and prev.strip():
            p = prev.strip()
            is_list, was_list = bool(LIST_RE.match(line)), bool(LIST_RE.match(prev))
            is_tab, was_tab = s.startswith("|"), p.startswith("|")
            if ((is_list and not was_list) or (is_tab and not was_tab)
                    or (was_tab and s and not is_tab)
                    or s.lower().startswith("**rule of thumb")):
                out.append("")
        out.append(line)
        prev = line
    return "\n".join(out)


# Simulation plots inside a question part, e.g. part 6:
#   ![Simscape waveform](../diagrams/waveforms/q1_1.png)
# They live in a sub-folder of diagrams/, so they are not numbered as chapter figures.
WAVE_IMG_RE = re.compile(r"!\[([^\]]*)\]\((?:\.\./)?(diagrams/[\w.-]+/[\w.-]+\.(?:png|svg))\)")


def wave_img_html(m: re.Match) -> str:
    raw = (ROOT / m.group(2)).read_bytes()
    data = base64.b64encode(raw).decode()
    alt = html.escape(m.group(1))
    if m.group(2).endswith(".svg"):  # KiCad schematic: keep true scale, enlarge a little, cap at text width
        wm = re.search(rb'width="([\d.]+)mm"', raw)
        width = min(165.0, float(wm.group(1)) * 1.45) if wm else 150.0
        return (f'<img class="schem" style="width:{width:.0f}mm" '
                f'src="data:image/svg+xml;base64,{data}" alt="{alt}">')
    return f'<img class="wave" src="data:image/png;base64,{data}" alt="{alt}">'


def md_to_html(text: str, fig_refs: dict) -> str:
    # A "**Rule of thumb:**" that follows a sentence becomes its own paragraph.
    text = re.sub(r"(?<=\S)[ \t]+(\*\*Rule of thumb:?\*\*)", r"\n\n\1", text, flags=re.I)
    text = WAVE_IMG_RE.sub(wave_img_html, text)
    text = FIG_LINK_RE.sub(lambda m: fig_refs.get(m.group(2), m.group(1)), text)
    text = LINK_RE.sub(r"\1", text)
    _md.reset()
    out = _md.convert(separate_blocks(text))
    # Turn fenced code into fixed-pitch, unbreakable ASCII art blocks.
    out = out.replace("<pre><code", '<pre class="ascii"><code')
    # "**Rule of thumb:** ..." paragraphs become shaded callout boxes.
    out = re.sub(r"<p><strong>Rule of thumb:?</strong>:?\s*(.*?)</p>",
                 lambda m: ('<div class="rule"><div class="rule-label">Rule of Thumb</div><p>'
                            + m.group(1)[:1].upper() + m.group(1)[1:] + "</p></div>"),
                 out, flags=re.S | re.I)
    return out


def figure_html(fname: str, caption: str, label: str, diagrams: Path) -> str:
    svg = diagrams / "src" / (Path(fname).stem + ".svg")
    if svg.exists():
        art = re.sub(r"<\?xml[^>]*\?>", "", svg.read_text(encoding="utf-8")).strip()
    else:
        data = base64.b64encode((diagrams / fname).read_bytes()).decode()
        art = f'<img src="data:image/png;base64,{data}" alt="{html.escape(caption)}">'
    return (f'<figure class="fig">{art}<figcaption><b>{label}.</b> '
            f"{html.escape(caption)}</figcaption></figure>")


# --------------------------------------------------------------------------- parsing
def strip_navigation(text: str) -> str:
    text = re.split(r"\n---\s*\n\s*\*\*(?:Previous|Next):", text)[0]
    keep = [l for l in text.split("\n") if not l.strip().startswith("[\u2190 Back")]
    return "\n".join(keep)


def split_parts(body: str) -> dict:
    """Split a 6-part question body into its parts by their bold markers."""
    # "* **1. Direct Answer:** text", "- **Source Reference:** text" or "### 1. Direct Answer"
    marker = re.compile(r"^\s*(?:[*-]\s+|#{2,4}\s+)\*{0,2}([^*:(]+)(?:\([^)]*\))?\s*:?\s*\*{0,2}\s*:?\s*(.*)$")
    parts, key, buf = {}, None, []

    def flush():
        if key:
            parts[key] = textwrap.dedent("\n".join(buf)).strip()

    for line in body.split("\n"):
        m = marker.match(line)
        hit = None
        if m:
            label = m.group(1).strip().lower()
            hit = next((v for k, v in PART_KEYS.items() if label.startswith(k)), None)
        if hit:
            flush()
            key, buf = hit, [m.group(2)]
        else:
            buf.append(line)
    flush()
    return parts


def parse_chapter(num: int, path: Path, reading: list, fig_refs: dict, diagrams: Path) -> Chapter:
    text = strip_navigation(path.read_text(encoding="utf-8"))
    lines = text.split("\n")
    title = next((l[2:] for l in lines if l.startswith("# ")), path.stem)
    title = re.sub(r"\s*[\u2014-]\s*Q&A\s*$", "", title).strip()
    ch = Chapter(num, title, reading, f"ch{num}")

    blocks, cur = [], None  # (kind, title, [lines])
    for line in lines:
        if line.startswith("# "):
            continue
        m6 = re.match(r"^##\s+Question\s*\d*\s*[:.]\s*(.+)$", line)
        mq = re.match(r"^###\s+Q\s*\d*\s*[:.]\s*(.+)$", line)
        ms = re.match(r"^##\s+(.+)$", line)
        mr = re.match(r"^##\s+(Topic reference\b.*)$", line, re.I)
        mf = re.match(r"^\s*!\[([^\]]*)\]\((?:\.\./)?diagrams/([\w.-]+)\)\s*$", line)
        if m6 or mq or (ms and not m6) or mf:
            if cur:
                blocks.append(cur)
            if mr:
                cur = ("ref", mr.group(1).strip(), [])
            elif m6:
                cur = ("q6", m6.group(1).strip(), [])
            elif mq:
                cur = ("qa", mq.group(1).strip(), [])
            elif mf:
                blocks.append(("figure", mf.group(1), [mf.group(2)]))
                cur = None
            else:
                cur = ("section", ms.group(1).strip(), [])
        elif cur:
            cur[2].append(line)
    if cur:
        blocks.append(cur)

    qn = sn = 0
    for kind, btitle, blines in blocks:
        body = "\n".join(blines).strip()
        if kind == "figure":
            fname = blines[0]
            ch.entries.append(Entry("figure", btitle, figure_html(
                fname, btitle, fig_refs[fname], diagrams)))
        elif kind == "ref":
            ch.entries.append(Entry("ref", btitle, md_to_html(body, fig_refs)))
        elif kind == "section":
            sn += 1
            ch.entries.append(Entry("section", btitle, md_to_html(body, fig_refs) if body else "",
                                    anchor=f"s{num}-{sn}"))
        elif kind == "qa":
            qn += 1
            body = re.sub(r"^\*\*A:?\*\*:?[ \t]*\n?", "", body)
            ch.entries.append(Entry("qa", btitle, md_to_html(body, fig_refs),
                                    anchor=f"q{num}-{qn}", number=f"{num}.{qn}"))
        else:
            qn += 1
            parts = {k: md_to_html(v, fig_refs) for k, v in split_parts(body).items()}
            ch.entries.append(Entry("q6", btitle, parts=parts,
                                    anchor=f"q{num}-{qn}", number=f"{num}.{qn}"))
    return ch


def collect_figures(topics: Path) -> dict:
    """Number figures in reading order: first figure of chapter 2 -> 'Figure 2.1'."""
    refs = {}
    for num, fname, _ in CHAPTERS:
        n = 0
        for m in re.finditer(r"!\[[^\]]*\]\((?:\.\./)?diagrams/([\w.-]+)\)",
                             (topics / fname).read_text(encoding="utf-8")):
            if m.group(1) not in refs:
                n += 1
                refs[m.group(1)] = f"Figure {num}.{n}"
    return refs


# --------------------------------------------------------------------------- rendering
CSS = r"""
@page {
  size: A4;
  margin: 22mm 20mm 24mm 20mm;
  @bottom-center { content: counter(page); font: 9pt "Segoe UI", Arial, sans-serif; color: #6b7280; }
}
@page :first { @bottom-center { content: none; } }

:root {
  --ink: #1f2937; --muted: #6b7280; --accent: #1d4ed8; --accent-soft: #eef3ff;
  --rule-bg: #fff7e0; --rule-edge: #d97706; --line: #e5e7eb;
  --serif: Cambria, Georgia, "Times New Roman", serif;
  --sans: "Segoe UI", "Helvetica Neue", Arial, sans-serif;
  --mono: Consolas, "Courier New", Courier, monospace;
}
* { box-sizing: border-box; }
html { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
body { margin: 0; color: var(--ink); font: 10.5pt/1.55 var(--serif); }
h1, h2, h3, .sans { font-family: var(--sans); }
code { font-family: var(--mono); font-size: 0.92em; background: #f3f4f6; padding: 0 3px; border-radius: 3px; }
a { color: inherit; text-decoration: none; }
p { margin: 0 0 2.5mm; }
ul, ol { margin: 0 0 2.5mm; padding-left: 6mm; }
li { margin-bottom: 1mm; }
table { border-collapse: collapse; width: 100%; margin: 2mm 0 3mm; font-size: 9.5pt; break-inside: avoid; }
th, td { border: 1px solid var(--line); padding: 1.6mm 2.2mm; text-align: left; vertical-align: top; }
th { background: #f3f4f6; font-family: var(--sans); font-weight: 600; }

/* ---------- title page ---------- */
.titlepage { height: 245mm; display: flex; flex-direction: column; justify-content: center;
             border-left: 6px solid var(--accent); padding-left: 12mm; }
.titlepage .kicker { font: 600 10pt var(--sans); letter-spacing: .18em; text-transform: uppercase; color: var(--accent); }
.titlepage h1 { font-size: 34pt; line-height: 1.12; margin: 6mm 0 4mm; font-weight: 700; }
.titlepage .sub { font: 16pt var(--serif); font-style: italic; color: #374151; }
.titlepage .meta { margin-top: 18mm; font: 10.5pt var(--sans); color: var(--muted); line-height: 1.8; }
.titlepage .disclaimer { margin-top: auto; font: 8.5pt var(--sans); color: var(--muted); max-width: 140mm; }

/* ---------- table of contents ---------- */
.toc { break-before: page; }
.toc h1 { font-size: 22pt; margin: 0 0 8mm; }
.toc-keep { break-inside: avoid; }
.toc-row { display: flex; align-items: baseline; gap: 2mm; break-inside: avoid; }
.toc-row .t { flex: 0 1 auto; }
.toc-row .lead { flex: 1 1 8mm; border-bottom: 1px dotted #9ca3af; transform: translateY(-1mm); min-width: 6mm; }
.toc-row .pg { flex: 0 0 9mm; text-align: right; font-family: var(--sans); font-variant-numeric: tabular-nums; }
.toc-row.pending .pg { color: transparent; }
.toc-ch { font: 600 11.5pt var(--sans); margin: 6mm 0 1.5mm; }
.toc h1 + .toc-keep .toc-ch { margin-top: 0; }
.toc-sec { font: 600 8.5pt var(--sans); text-transform: uppercase; letter-spacing: .06em; color: var(--accent); margin: 2.5mm 0 0.6mm 6mm; }
.toc-q { font-size: 9.5pt; margin: 0 0 0.6mm 6mm; color: #374151; }
.toc-q .n { font-family: var(--sans); color: var(--muted); display: inline-block; min-width: 9mm; }

/* ---------- chapters ---------- */
.chapter { break-before: page; }
.ch-head { border-bottom: 2px solid var(--ink); padding-bottom: 5mm; margin-bottom: 8mm; }
.ch-head .label { font: 600 10pt var(--sans); letter-spacing: .18em; text-transform: uppercase; color: var(--accent); }
.ch-head h1 { font-size: 26pt; margin: 2mm 0 4mm; line-height: 1.15; }
.reading { font: 9.5pt var(--sans); color: #374151; background: var(--accent-soft); border-radius: 2mm; padding: 3mm 4mm; }
.reading b { color: var(--accent); }
.reading ul { margin: 1mm 0 0; padding-left: 5mm; }
h2.section { font-size: 14pt; color: var(--accent); margin: 10mm 0 5mm; padding-bottom: 1.5mm;
             border-bottom: 1px solid var(--line); break-after: avoid; }
.fig { margin: 0 0 9mm; break-inside: avoid; text-align: center; }
.fig svg, .fig img { width: 100%; height: auto; max-height: 105mm; }
.fig figcaption { font: 9pt var(--sans); color: var(--muted); margin-top: 2mm; }

/* ---------- short Q&A ---------- */
.topicref { break-inside: avoid; margin: 4mm 0 9mm; padding: 3mm 4mm 1mm; background: var(--accent-soft);
            border: 1px solid #c7d7fe; border-left: 4px solid var(--accent); border-radius: 1.5mm; font: 9.5pt var(--sans); }
.topicref-label { font: 700 9pt var(--sans); letter-spacing: .06em; text-transform: uppercase; color: var(--accent); margin-bottom: 1.5mm; }
.topicref table { background: #fff; font-size: 9pt; }
.topicref p { margin: 1mm 0 2mm; }
.qa { break-inside: avoid; margin: 0 0 8mm; padding: 1mm 0 1mm 5mm; border-left: 3px solid var(--accent); }
.qa h3 { font-size: 11.5pt; line-height: 1.35; margin: 0 0 2.5mm; break-after: avoid; }
.qnum { display: inline-block; font: 600 9pt var(--sans); color: #fff; background: var(--accent);
        border-radius: 1.5mm; padding: 0.4mm 2mm; margin-right: 2mm; vertical-align: 1px; }
.ans-label { font: 600 8.5pt var(--sans); text-transform: uppercase; letter-spacing: .08em; color: var(--muted); margin-bottom: 1mm; }

/* ---------- callout ---------- */
.rule { break-inside: avoid; background: var(--rule-bg); border: 1px solid #f5d38a; border-left: 4px solid var(--rule-edge);
        border-radius: 2mm; padding: 3mm 4mm; margin: 3mm 0; }
.rule-label { font: 700 8.5pt var(--sans); text-transform: uppercase; letter-spacing: .1em; color: #92400e; margin-bottom: 1mm; }
.rule-label::before { content: "\2605  "; }
.rule p:last-child { margin-bottom: 0; }

/* ---------- 6-part question ---------- */
.q6 { break-before: page; }
.q6 .grp { break-inside: avoid; }
.q6 .grp2 { padding-top: 2mm; }
.q6 h3 { font-size: 15pt; line-height: 1.3; margin: 0 0 3mm; }
.q6 .src { font: 9pt var(--sans); color: var(--muted); margin-bottom: 5mm; padding-bottom: 3mm; border-bottom: 1px solid var(--line); }
.q6 .pillar { display: inline-block; margin-left: 3mm; padding: 0.3mm 2.5mm; border-radius: 3mm;
              background: var(--accent-soft); color: var(--accent); font-weight: 600; }
.part { break-inside: avoid; margin: 0 0 5.5mm; }
.part h4 { font: 700 10pt var(--sans); color: var(--accent); margin: 0 0 2mm; text-transform: uppercase; letter-spacing: .05em; }
.part h4 .pn { display: inline-block; width: 6mm; height: 6mm; line-height: 6mm; text-align: center; border-radius: 50%;
               background: var(--accent); color: #fff; margin-right: 2mm; font-size: 8.5pt; }
pre.ascii { break-inside: avoid; margin: 0; padding: 4mm 5mm; background: #f8fafc; border: 1px solid var(--line); border-radius: 2mm;
            font-family: var(--mono); font-size: 9.5pt; line-height: 12pt; white-space: pre; overflow: hidden;
            font-variant-ligatures: none; tab-size: 4; }
pre.ascii code { font: inherit; background: none; padding: 0; }
img.schem { display: block; max-width: 100%; height: auto; margin: 1mm auto 2mm; break-inside: avoid; }
.refs { break-before: page; }
.refs h1 { font-size: 22pt; margin: 0 0 6mm; }
.refs ol { padding-left: 8mm; font-size: 10.5pt; }
.refs li { margin-bottom: 2mm; }
img.wave { display: block; width: 100%; height: auto; margin: 0 0 3mm; break-inside: avoid;
           border: 1px solid var(--line); border-radius: 2mm; }

/* ---------- screen preview ---------- */
@media screen {
  body { background: #e5e7eb; }
  .book { max-width: 210mm; margin: 10mm auto; background: #fff; padding: 22mm 20mm; box-shadow: 0 2px 12px rgba(0,0,0,.12); }
  .chapter, .toc, .q6 { border-top: 1px dashed #cbd5e1; padding-top: 14mm; margin-top: 14mm; }
  .titlepage { height: auto; min-height: 220mm; }
}
"""


def part_block(key: str, html_body: str) -> str:
    if not html_body:
        return ""
    title = PART_TITLES[key]
    if key == "p4":
        return (f'<div class="rule"><div class="rule-label">{title} (Memory Trick)</div>'
                f"{html_body}</div>")
    return (f'<div class="part"><h4><span class="pn">{key[1]}</span>{title}</h4>'
            f"{html_body}</div>")


def src_line(src: str) -> str:
    """'Ch. 1, 1.2.3 | PCB Design, SI & EMI/EMC' -> source and skill-pillar tag."""
    if "|" in src:
        ref, pillar = (x.strip() for x in src.split("|", 1))
        return f'<b>Source:</b> {ref} <span class="pillar">{pillar}</span>'
    return f"<b>Source:</b> {src}"


def render_entry(e: Entry) -> str:
    if e.kind == "figure":
        return e.body
    if e.kind == "ref":
        return (f'<aside class="topicref"><div class="topicref-label">{md_inline(e.title)}</div>'
                f"{e.body}</aside>")
    if e.kind == "section":
        return f'<h2 class="section" id="{e.anchor}">{html.escape(e.title)}</h2>{e.body}'
    title = md_inline(e.title)
    if e.kind == "qa":
        return (f'<article class="qa" id="{e.anchor}"><h3><span class="qnum">Q {e.number}</span>{title}</h3>'
                f'<div class="ans-label">Answer</div>{e.body}</article>')
    p = e.parts
    src = re.sub(r"^<p>|</p>$", "", p.get("src", "").strip())
    grp1 = "".join(part_block(k, p.get(k, "")) for k in ("p1", "p2", "p5"))
    grp2 = "".join(part_block(k, p.get(k, "")) for k in ("p6", "p3", "p4"))
    return (f'<article class="q6" id="{e.anchor}"><div class="grp grp1">'
            f'<h3><span class="qnum">Question {e.number}</span>{title}</h3>'
            + (f'<div class="src">{src_line(src)}</div>' if src else "")
            + grp1 + "</div>"
            + (f'<div class="grp grp2">{grp2}</div>' if grp2 else "") + "</article>")


def md_inline(text: str) -> str:
    _md.reset()
    return re.sub(r"^<p>|</p>$", "", _md.convert(text).strip())


def toc_html(chapters: list, pages: dict | None) -> str:
    def row(cls, anchor, inner):
        pg = pages.get(anchor, "") if pages else "000"
        pending = "" if pages else " pending"
        return (f'<div class="toc-row {cls}{pending}"><a class="t" href="#{anchor}">{inner}</a>'
                f'<span class="lead"></span><a class="pg" href="#{anchor}">{pg}</a></div>')

    out = ['<nav class="toc"><h1>Contents</h1>']
    for ch in chapters:
        # The chapter line, its first section label and first question form one
        # unbreakable group so a heading is never stranded at a page bottom.
        out.append('<div class="toc-keep">')
        out.append(row("toc-ch", ch.anchor, f"{ch.number}&nbsp;&nbsp;{html.escape(ch.title)}"))
        open_keep = True
        for e in ch.entries:
            if e.kind == "section":
                if not open_keep:
                    out.append('<div class="toc-keep">')
                    open_keep = True
                out.append(f'<div class="toc-sec">{html.escape(e.title)}</div>')
            elif e.kind in ("qa", "q6"):
                out.append(row("toc-q", e.anchor, f'<span class="n">{e.number}</span>{md_inline(e.title)}'))
                if open_keep:
                    out.append("</div>")
                    open_keep = False
        if open_keep:
            out.append("</div>")
    out.append(row("toc-ch", "refs", "References"))
    out.append("</nav>")
    return "\n".join(out)


def anchors_in_toc_order(chapters: list) -> list:
    order = []
    for ch in chapters:
        order.append(ch.anchor)
        order += [e.anchor for e in ch.entries if e.kind in ("qa", "q6")]
    return order + ["refs"]


def render_book(chapters: list, pages: dict | None) -> str:
    n_q = sum(1 for ch in chapters for e in ch.entries if e.kind in ("qa", "q6"))
    today = dt.date.today().strftime("%B %Y")
    body = [f"""<section class="titlepage">
  <div class="kicker">Interview Preparation</div>
  <h1>{html.escape(BOOK_TITLE)}</h1>
  <div class="sub">\u2014 {html.escape(BOOK_SUBTITLE)}</div>
  <div class="meta">{n_q} questions &nbsp;\u00b7&nbsp; Simscape-simulated waveforms &nbsp;\u00b7&nbsp; KiCad schematics<br>{today}</div>
  <div class="disclaimer">Section references such as [1] \u00a71.2.3 point to the References at the end of the book.</div>
</section>""", toc_html(chapters, pages)]
    for ch in chapters:
        reading = "".join(f"<li>{html.escape(r)}</li>" for r in ch.reading)
        body.append(f'<section class="chapter" id="{ch.anchor}"><header class="ch-head">'
                    f'<div class="label">Chapter {ch.number}</div><h1>{html.escape(ch.title)}</h1>'
                    + (f'<div class="reading"><b>Related reading</b><ul>{reading}</ul></div>' if ch.reading else "")
                    + "</header>")
        body += [render_entry(e) for e in ch.entries]
        body.append("</section>")
    refs = "".join(f"<li>{r}</li>" for r in REFERENCES)
    body.append(f'<section class="refs" id="refs"><h1>References</h1><ol>{refs}</ol></section>')
    return (f'<!DOCTYPE html>\n<html lang="en"><head><meta charset="utf-8">'
            f"<title>{html.escape(BOOK_TITLE)}</title><style>{CSS}</style></head>"
            f'<body><main class="book">{"".join(body)}</main></body></html>\n')


# --------------------------------------------------------------------------- PDF + page numbers
def find_browser() -> str | None:
    for c in (r"C:\Program Files\Google\Chrome\Application\chrome.exe",
              r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
              r"C:\Program Files\Microsoft\Edge\Application\msedge.exe"):
        if Path(c).exists():
            return c
    return shutil.which("msedge") or shutil.which("chrome") or shutil.which("google-chrome")


def print_pdf(browser: str, html_path: Path, pdf_path: Path) -> None:
    """Print to a fresh temp file, then swap it in (Edge silently fails to overwrite a PDF
    that is open in a viewer, which would leave a stale PDF behind)."""
    with tempfile.TemporaryDirectory() as prof:
        tmp_pdf = Path(prof) / "book.pdf"
        subprocess.run([browser, "--headless=new", "--disable-gpu", "--no-pdf-header-footer",
                        f"--user-data-dir={prof}", f"--print-to-pdf={tmp_pdf}", html_path.as_uri()],
                       check=True, capture_output=True, timeout=300)
        if not tmp_pdf.exists() or tmp_pdf.stat().st_size == 0:
            raise RuntimeError("the browser did not produce a PDF")
        try:
            shutil.copyfile(tmp_pdf, pdf_path)
        except PermissionError:
            raise SystemExit(f"Cannot overwrite {pdf_path}: it is probably open in a PDF viewer. "
                             "Close it and run build_book.py again.")


def toc_pages(pdf_path: Path, order: list) -> dict:
    """Map each TOC anchor to the 1-based page its link points to in the PDF."""
    import fitz  # PyMuPDF
    found = {}
    for page in fitz.open(pdf_path):
        for ln in page.get_links():
            dest, target = ln.get("nameddest"), ln.get("page", -1)
            if dest and target >= 0:
                found[dest] = target + 1
    missing = [a for a in order if a not in found]
    if missing:
        raise RuntimeError(f"TOC links missing from the PDF: {missing[:5]}")
    return {a: found[a] for a in order}


# Chapters put in the main book while still being written (the user asked for Chapter 16 early).
INCLUDE_IN_PROGRESS = {"16"}


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--topics", type=Path, default=TOPICS_DIR)
    ap.add_argument("--diagrams", type=Path, default=ROOT / "diagrams")
    ap.add_argument("--out-dir", type=Path, default=HTML_DIR)
    ap.add_argument("--no-pdf", action="store_true", help="write the HTML only")
    ap.add_argument("--only", nargs="+", help="build only these chapters, e.g. --only 02 03 (preview builds)")
    ap.add_argument("--all", action="store_true", help="include unfinished chapters too")
    ap.add_argument("--out-name", default=OUT_NAME, help="output file name (use a different one for previews)")
    args = ap.parse_args()

    CHAPTERS[:] = discover_chapters(args.topics, args.only)
    if not args.only and not args.all:
        # The main book holds only finished chapters: every study-plan topic of the chapter has its
        # 5 plots, 5 schematics, 5 questions and its reference box (same test as the progress page).
        import progress_dashboard
        measured = progress_dashboard.measure()
        complete = {c["ch"] for c in measured
                    if c["topics"] and all(t["pct"] >= 100 for t in c["topics"])}
        # tick every finished topic in STUDY_PLAN.md
        plan = ROOT / "STUDY_PLAN.md"
        text = plan.read_text(encoding="utf-8")
        for c in measured:
            for t in c["topics"]:
                if t["pct"] >= 100:
                    text = re.sub(rf"^\| \[ \] \| {re.escape(t['id'])} \|", f"| [x] | {t['id']} |", text, flags=re.M)
        plan.write_text(text, encoding="utf-8")
        keep = complete | {num for num, _, _ in CHAPTERS if str(num).lstrip("0") in INCLUDE_IN_PROGRESS}
        skipped = [num for num, _, _ in CHAPTERS if num not in keep]
        CHAPTERS[:] = [c for c in CHAPTERS if c[0] in keep]
        if skipped:
            print("not finished yet, left out of the book: chapter(s) " + ", ".join(skipped))
    fig_refs = collect_figures(args.topics)
    chapters = [parse_chapter(num, args.topics / f, reading, fig_refs, args.diagrams)
                for num, f, reading in CHAPTERS]
    args.out_dir.mkdir(parents=True, exist_ok=True)
    html_path = args.out_dir / f"{args.out_name}.html"
    pdf_path = (PDF_DIR if args.out_dir == HTML_DIR else args.out_dir) / f"{args.out_name}.pdf"

    browser = None if args.no_pdf else find_browser()
    pages = None
    if browser:
        order = anchors_in_toc_order(chapters)
        for _ in range(3):  # fill page numbers, re-render until stable
            html_path.write_text(render_book(chapters, pages), encoding="utf-8")
            print_pdf(browser, html_path, pdf_path)
            found = toc_pages(pdf_path, order)
            if found == pages:
                break
            pages = found
        html_path.write_text(render_book(chapters, pages), encoding="utf-8")
        print_pdf(browser, html_path, pdf_path)
        print(f"wrote {pdf_path}")
    else:
        html_path.write_text(render_book(chapters, None), encoding="utf-8")
    n_q = sum(1 for ch in chapters for e in ch.entries if e.kind in ("qa", "q6"))
    print(f"wrote {html_path}  ({len(chapters)} chapters, {n_q} questions)")


if __name__ == "__main__":
    main()
