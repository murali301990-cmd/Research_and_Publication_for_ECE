"""Mathematic World flash-card maker (RevA).

Usage:  python Mathematic_World_Flashcard_Maker_RevA.py [deck.json ...]
        (no arguments = build every deck in ./flashcard_decks)

Deck JSON: {"lesson","title","chapter","slug","cards":[{"q","a","steps":[..],"fig":{..}}]}
  steps : 3-4 step-by-step calculation lines; frame k of the figure shows step k
  fig   : {"type":"nl"|"flow"|"bars"|"sq"|"sets", ...}  (see the fig_* functions)

Output, in ../../08_Study_and_Important_Notes/Flashcards/ :
  Mathematic_World_<slug>_Flashcards_RevA.pdf            printable: questions sheet, then one answer page per card
                                                         with a numbered storyboard (animation frames) + calculation
  Mathematic_World_<slug>_Flashcards_Animated_RevA.html  flip cards with the figure ANIMATED frame by frame,
                                                         with Stop/Play, Slow, Prev/Next controls

A PDF cannot play animation, so the PDF shows the animation as numbered frames with an amber arrow on
what changes in each frame. Rendering uses headless Edge/Chrome (no extra Python packages).
"""
import html
import json
import math
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
DECKS = HERE / "flashcard_decks"
OUT_DIR = HERE.parents[1] / "08_Study_and_Important_Notes" / "Flashcards"
BROWSERS = [
    r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    r"C:\Program Files\Microsoft\Edge\Application\msedge.exe",
    r"C:\Program Files\Google\Chrome\Application\chrome.exe",
    r"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
]

W, H = 260, 150
BLUE, AMB, GRN, PNK, INK, MUT = "#2b6b8a", "#c98f0a", "#1a8f6a", "#c0398b", "#16203a", "#8a94b0"
COL = {"b": BLUE, "a": AMB, "g": GRN, "p": PNK}
R2 = math.sqrt(2)


# ---------------------------------------------------------------- SVG figure frames (viewBox 260 x 150)
def svg(body):
    return (f'<svg viewBox="0 0 {W} {H}" xmlns="http://www.w3.org/2000/svg" '
            f'font-family="Cambria,\'Cambria Math\',\'Segoe UI Symbol\',serif">{body}</svg>')


def T(x, y, s, size=13, fill=INK, anchor="middle", weight="400"):
    return (f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" '
            f'font-weight="{weight}">{html.escape(str(s))}</text>')


def line(x1, y1, x2, y2, c=INK, w=1.5, dash=""):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{c}" stroke-width="{w}"{d}/>'


def circ(x, y, r, c):
    return f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{c}"/>'


def arrow(x1, y1, x2, y2, c=AMB):
    a = math.atan2(y2 - y1, x2 - x1)
    s = 7.5
    pts = [(x2, y2), (x2 - s * math.cos(a - .45), y2 - s * math.sin(a - .45)),
           (x2 - s * math.cos(a + .45), y2 - s * math.sin(a + .45))]
    return (line(x1, y1, x2 - 4 * math.cos(a), y2 - 4 * math.sin(a), c, 2.4)
            + f'<polygon points="{" ".join(f"{x:.1f},{y:.1f}" for x, y in pts)}" fill="{c}"/>')


def fmt(v):
    return f"{v:g}".replace("-", "−")


def fig_nl(sp, k):
    rng, marks, ax = sp.get("range", [0, 1]), [], None
    for s in sp["stages"][:k + 1]:
        rng = s.get("range", rng)
        if s.get("replace"):
            marks = []
        marks = marks + s.get("marks", [])
        ax = s.get("arrow")
    a, b = rng
    x0, x1, y = 22, 238, 90
    X = lambda v: x0 + (v - a) / (b - a) * (x1 - x0)
    o = line(x0 - 8, y, x1 + 8, y, INK, 2)
    have = {round(m[0], 9) for m in marks if len(m) > 1 and m[1]}
    for v in (a, b):
        o += line(X(v), y - 5, X(v), y + 5)
        if round(v, 9) not in have:
            o += T(X(v), y + 20, fmt(v), 11, MUT)
    marks = sorted(marks, key=lambda m: m[0])
    for i, m in enumerate(marks):
        v, lab, col = m[0], (m[1] if len(m) > 1 else None), COL.get(m[2] if len(m) > 2 else "b", BLUE)
        o += circ(X(v), y, 5, col)
        if lab:
            lab = str(lab).replace("-", "−")
            o += T(X(v), (y + 36) if i % 2 == 0 else (y - 12), lab, 12, col, weight="700")
    if ax is not None:
        o += arrow(X(ax), 22, X(ax), 62)
    return svg(o)


def fig_flow(sp, k):
    boxes = sp["boxes"]
    n = len(boxes)
    rh, gap = (26, 8) if n <= 4 else (22, 6)
    y0 = (H - (n * rh + (n - 1) * gap)) / 2
    o = ""
    for i, t in enumerate(boxes):
        y = y0 + i * (rh + gap)
        if i > k:
            o += f'<rect x="34" y="{y:.1f}" width="220" height="{rh}" rx="6" fill="none" stroke="#cfd6e6" stroke-dasharray="3 3"/>'
            continue
        cur = i == k
        o += (f'<rect x="34" y="{y:.1f}" width="220" height="{rh}" rx="6" '
              f'fill="{"#fff6dd" if cur else "#eef7fc"}" stroke="{AMB if cur else BLUE}" stroke-width="{2.4 if cur else 1.2}"/>')
        o += T(144, y + rh / 2 + 4.5, t, 13, INK, weight="700" if cur else "400")
        if i > 0:
            o += line(144, y - gap + 1, 144, y - 1, BLUE, 1.2)
        if cur:
            o += arrow(2, y + rh / 2, 31, y + rh / 2)
    return svg(o)


def fig_bars(sp, k):
    items = sp["items"]
    n = len(items)
    mx = max(i[1] for i in items) or 1
    rh, gap = 22, 10
    y0 = (H - (n * rh + (n - 1) * gap)) / 2
    o = ""
    for i, it in enumerate(items[:k + 1]):
        lab, val = it[0], it[1]
        vl = it[2] if len(it) > 2 else f"{val:g}"
        y = y0 + i * (rh + gap)
        w = max(3, val / mx * 110)
        cur = i == k
        o += T(24, y + rh / 2 + 4, lab, 12, INK, "start")
        o += f'<rect x="92" y="{y:.1f}" width="{w:.1f}" height="{rh}" rx="4" fill="{AMB if cur else BLUE}" opacity="{1 if cur else .8}"/>'
        o += T(92 + w + 6, y + rh / 2 + 4.5, vl, 13, AMB if cur else INK, "start", "700")
        if cur:
            o += arrow(2, y + rh / 2, 21, y + rh / 2)
    return svg(o)


def fig_sq(sp, k):
    ppu, ox, oy = 78, 34, 124
    o = line(18, oy, 244, oy, INK, 2)
    for v in (0, 1, 2):
        o += line(ox + v * ppu, oy - 4, ox + v * ppu, oy + 4) + T(ox + v * ppu, oy + 18, v, 11, MUT)
    sq = f'<rect x="{ox}" y="{oy - ppu}" width="{ppu}" height="{ppu}" fill="#eef7fc" stroke="{BLUE}" stroke-width="2"/>'
    o += sq + T(ox + ppu / 2, oy - 4 - 2, "1", 12, BLUE, weight="700") + T(ox + ppu + 9, oy - ppu / 2, "1", 12, BLUE, weight="700")
    if k == 0:
        o += arrow(ox + ppu / 2, 20, ox + ppu / 2, oy - ppu - 6)
    if k == 1:
        o += line(ox, oy, ox + ppu, oy - ppu, AMB, 3.5) + T(ox + 24, oy - 52, "d", 15, AMB, weight="700")
        o += arrow(190, 36, ox + ppu * .55 + 8, oy - ppu * .55 - 8) + T(205, 30, "d² = 1² + 1² = 2", 11, INK)
    if k >= 2:
        th = math.pi / 4 * (1 - (0.5 if k == 2 else 1))
        tx, ty = ox + R2 * ppu * math.cos(th), oy - R2 * ppu * math.sin(th)
        r = R2 * ppu
        if k == 2:
            a0 = math.pi / 4
            o += (f'<path d="M{ox + r * math.cos(a0):.1f} {oy - r * math.sin(a0):.1f} A{r:.1f} {r:.1f} 0 0 1 {tx:.1f} {ty:.1f}" '
                  f'stroke="{PNK}" fill="none" stroke-width="1.6" stroke-dasharray="4 3"/>')
        o += line(ox, oy, tx, ty, AMB, 3.5) + circ(tx, ty, 5, AMB)
        if k == 2:
            o += arrow(tx + 46, ty - 26, tx + 8, ty - 6) + T(tx + 54, ty - 32, "rotate", 11, AMB, weight="700")
        else:
            o += T(tx, oy - 14, "√2 ≈ 1.41421", 12, AMB, weight="700") + arrow(tx, 40, tx, oy - 26)
    return svg(o)


def fig_sets(sp, k):
    names = sp["names"]
    cx, cy = 130, 76
    rx = [30, 56, 82, 108]
    ry = [18, 34, 50, 66]
    tints = ["#d9f2e8", "#dbeaf6", "#fdeccb", "#f6d9ea"]
    o = ""
    for j in range(len(names) - 1, -1, -1):
        on = j <= k
        o += (f'<ellipse cx="{cx}" cy="{cy}" rx="{rx[j]}" ry="{ry[j]}" fill="{tints[j] if on else "#ffffff"}" '
              f'stroke="{AMB if j == k else (BLUE if on else "#cfd6e6")}" stroke-width="{3 if j == k else 1.3}"/>')
    for j, nm in enumerate(names):
        ty = cy + 5 if j == 0 else cy - ry[j] + (ry[j] - ry[j - 1]) / 2 + 5
        if j <= k:
            o += T(cx, ty, nm, 15, INK, weight="700")
    o += arrow(256, cy, cx + rx[k] + 4, cy)
    return svg(o)


FIGS = {"nl": fig_nl, "flow": fig_flow, "bars": fig_bars, "sq": fig_sq, "sets": fig_sets}


def frames_of(card):
    fig, n = card.get("fig"), len(card.get("steps", []))
    if not fig or not n:
        return []
    return [FIGS[fig["type"]](fig, k) for k in range(n)]


# ---------------------------------------------------------------- printable PDF (HTML -> Edge/Chrome)
def esc(s):
    return html.escape(s).replace("\n", "<br>")


PDF_CSS = """
@page{size:A4;margin:10mm}
*{box-sizing:border-box}
body{margin:0;font-family:Cambria,'Cambria Math','Segoe UI Symbol',Georgia,serif;color:#16203a;
     -webkit-print-color-adjust:exact;print-color-adjust:exact}
.page{height:277mm;page-break-after:always;display:flex;flex-direction:column}
.page:last-child{page-break-after:auto}
.head{display:flex;justify-content:space-between;font:600 9pt 'Segoe UI',sans-serif;color:#5b6585;margin-bottom:4mm}
.grid{flex:1;display:grid;grid-template-columns:1fr 1fr;grid-template-rows:repeat(4,1fr);gap:4mm}
.card{border:1.2pt solid #2b6b8a;border-radius:4mm;background:#eef7fc;padding:6mm;display:flex;
      flex-direction:column;justify-content:center;position:relative}
.no{position:absolute;top:3mm;left:4mm;font:700 9pt 'Segoe UI',sans-serif;color:#2b6b8a}
.q{font-size:15pt;font-weight:700;text-align:center;line-height:1.3}
.qbox{border:1.4pt solid #2b6b8a;background:#eef7fc;border-radius:4mm;padding:5mm 6mm;font-size:17pt;font-weight:700}
.qbox small{font:700 10pt 'Segoe UI',sans-serif;color:#2b6b8a;margin-right:3mm}
.abox{border:1.4pt solid #c98f0a;background:#fff8e6;border-radius:4mm;padding:5mm 6mm;font-size:14pt;line-height:1.45;margin-top:4mm}
.abox small{font:700 10pt 'Segoe UI',sans-serif;color:#c98f0a;margin-right:3mm}
.film{display:grid;grid-template-columns:1fr 1fr;gap:5mm;margin-top:5mm}
figure{margin:0;border:1pt solid #cfd6e6;border-radius:3mm;padding:2mm 2mm 3mm;position:relative;background:#fff}
figure svg{width:100%;height:auto;display:block}
.badge{position:absolute;top:1.5mm;left:2mm;width:6.5mm;height:6.5mm;border-radius:50%;background:#c98f0a;color:#fff;
       font:700 10pt/6.5mm 'Segoe UI',sans-serif;text-align:center}
figcaption{font-size:11.5pt;line-height:1.35;margin-top:1.5mm;padding:0 1mm}
.note{margin-top:auto;font:9pt 'Segoe UI',sans-serif;color:#8a94b0;text-align:center}
"""


def build_pdf_html(deck):
    cards = deck["cards"]
    hl = f"Mathematic World · {deck['chapter']}"
    hr = f"Lesson {deck['lesson']} · {deck['title']}"
    pages = []
    for start in range(0, len(cards), 8):
        body = "".join(
            f'<div class="card"><span class="no">Q{start + i + 1}</span><div class="q">{esc(c["q"])}</div></div>'
            for i, c in enumerate(cards[start:start + 8]))
        pages.append(f'<section class="page"><div class="head"><span>{esc(hl)}</span><span>{esc(hr)} · Questions</span></div>'
                     f'<div class="grid">{body}</div></section>')
    for n, c in enumerate(cards, 1):
        fr = frames_of(c)
        film = "".join(
            f'<figure><span class="badge">{k + 1}</span>{svg_}<figcaption><b>Step {k + 1}.</b> {esc(c["steps"][k])}</figcaption></figure>'
            for k, svg_ in enumerate(fr))
        pages.append(
            f'<section class="page"><div class="head"><span>{esc(hl)}</span><span>{esc(hr)} · Answer {n}/{len(cards)}</span></div>'
            f'<div class="qbox"><small>Q{n}</small>{esc(c["q"])}</div>'
            f'<div class="abox"><small>ANSWER</small>{esc(c["a"])}</div>'
            f'<div class="film">{film}</div>'
            f'<div class="note">Animation shown as numbered frames: the amber arrow marks what changes in each frame. '
            f'Open the Animated .html deck to watch it play (Stop / Slow buttons).</div></section>')
    return f'<!doctype html><meta charset="utf-8"><style>{PDF_CSS}</style>{"".join(pages)}'


def to_pdf(html_text, pdf_path):
    exe = next((b for b in BROWSERS if Path(b).exists()), None)
    if not exe:
        raise SystemExit("No Edge/Chrome found for PDF rendering.")
    pdf_path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        src = Path(tmp) / "deck.html"
        src.write_text(html_text, encoding="utf-8")
        subprocess.run(
            [exe, "--headless=new", "--disable-gpu", "--no-pdf-header-footer",
             f"--user-data-dir={Path(tmp) / 'profile'}", f"--print-to-pdf={pdf_path}", src.as_uri()],
            check=True, timeout=120, capture_output=True)


# ---------------------------------------------------------------- animated flip-card HTML
ANIM_CSS = """
:root{--bg:#ffffff;--panel:#f6f8fc;--line:#cfd6e6;--text:#16203a;--muted:#5b6585;--amber:#d97706;--acc:#1e6fa8}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--text);font:15px/1.5 system-ui,Segoe UI,sans-serif}
header{position:sticky;top:0;z-index:5;background:#ffffffee;backdrop-filter:blur(6px);border-bottom:1px solid var(--line);
 padding:10px 18px;display:flex;gap:10px;align-items:center;flex-wrap:wrap}
header h1{margin:0;font-size:16px;flex:1;min-width:220px}
header button{background:#e8eff8;color:var(--text);border:1px solid var(--line);border-radius:6px;padding:6px 12px;font:inherit;font-size:13px;cursor:pointer}
header button:hover{border-color:var(--acc)}header button.on{background:var(--amber);color:#ffffff;border-color:var(--amber);font-weight:700}
.sub{color:var(--muted);font-size:12px;width:100%}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(330px,1fr));gap:14px;padding:16px 18px;max-width:1300px;margin:0 auto}
.card{background:var(--panel);border:1px solid var(--line);border-radius:12px;padding:14px;cursor:pointer;min-height:110px}
.card:hover{border-color:var(--acc)}
.qn{color:var(--acc);font-weight:700;font-size:12px}
.q{font-size:17px;font-weight:700;margin:4px 0}
.hint{color:var(--muted);font-size:12px}
.back{display:none}.card.flip .back{display:block}.card.flip .front .hint{display:none}
.a{background:#fff4d6;border-left:3px solid var(--amber);padding:8px 10px;border-radius:6px;margin:8px 0;font-size:14px}
.stage{background:#fff;border:1px solid #cfd6e6;border-radius:8px;padding:4px;position:relative}
.stage svg{width:100%;height:auto;display:none}.stage svg.on{display:block}
.ctl{display:flex;gap:6px;margin:8px 0 4px}.ctl button{flex:1;background:#e8eff8;color:var(--text);border:1px solid var(--line);border-radius:6px;padding:4px;cursor:pointer}
ol.steps{list-style:none;margin:6px 0 0;padding:0;display:grid;gap:3px}
ol.steps li{padding:5px 8px;border-radius:6px;border-left:3px solid transparent;opacity:.4;font-size:14px}
ol.steps li.act{opacity:1;background:#fff4d6;border-left-color:var(--amber)}
ol.steps li.act::before{content:"➜ ";color:var(--amber);font-weight:700}
"""

ANIM_JS = """
let slow=false,paused=false,tick=0,timer=null;
const cards=[...document.querySelectorAll('.card')];
function show(card,k){const svgs=card.querySelectorAll('.stage svg'),li=card.querySelectorAll('ol.steps li');
  card._k=k;svgs.forEach((s,i)=>s.classList.toggle('on',i===k));li.forEach((l,i)=>l.classList.toggle('act',i===k));}
function advance(){cards.forEach(c=>{if(!c.classList.contains('flip'))return;const n=c.querySelectorAll('.stage svg').length;if(n)show(c,((c._k||0)+1)%n)})}
function restart(){clearInterval(timer);if(!paused)timer=setInterval(advance,slow?3600:1500)}
function setPaused(p){paused=p;document.getElementById('bStop').classList.toggle('on',p);document.getElementById('bStop').textContent=p?'▶ Play':'■ Stop';restart()}
function flip(c){c.classList.toggle('flip');if(c.classList.contains('flip'))show(c,0)}
cards.forEach(c=>c.addEventListener('click',e=>{if(e.target.closest('.ctl'))return;flip(c)}));
document.querySelectorAll('.ctl [data-d]').forEach(b=>b.addEventListener('click',e=>{e.stopPropagation();setPaused(true);
  const c=b.closest('.card'),n=c.querySelectorAll('.stage svg').length;show(c,((c._k||0)+ +b.dataset.d+n)%n)}));
document.getElementById('bStop').onclick=()=>setPaused(!paused);
document.getElementById('bSlow').onclick=e=>{slow=!slow;e.target.classList.toggle('on',slow);e.target.textContent=slow?'🐢 Slow: on':'🐢 Slow';restart()};
document.getElementById('bAll').onclick=()=>{const open=cards.some(c=>!c.classList.contains('flip'));cards.forEach(c=>{c.classList.toggle('flip',open);if(open)show(c,0)})};
restart();
"""


def build_anim_html(deck):
    cards_html = ""
    for n, c in enumerate(deck["cards"], 1):
        fr = frames_of(c)
        stage = ""
        if fr:
            stage = (f'<div class="stage">{"".join(fr)}</div>'
                     f'<div class="ctl"><button data-d="-1" title="previous step">◀ Step</button>'
                     f'<button data-d="1" title="next step">Step ▶</button></div>'
                     f'<ol class="steps">{"".join(f"<li>{esc(s)}</li>" for s in c["steps"])}</ol>')
        cards_html += (f'<div class="card"><div class="front"><span class="qn">Q{n}</span><div class="q">{esc(c["q"])}</div>'
                       f'<div class="hint">click to flip · see the animation</div></div>'
                       f'<div class="back"><div class="a">{esc(c["a"])}</div>{stage}</div></div>')
    return (f'<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
            f'<title>Flashcards {html.escape(deck["lesson"])} {html.escape(deck["title"])} (animated)</title><style>{ANIM_CSS}</style></head><body>'
            f'<header><h1>Mathematic World · Lesson {html.escape(deck["lesson"])} · {html.escape(deck["title"])}</h1>'
            f'<button id="bStop">■ Stop</button><button id="bSlow">🐢 Slow</button><button id="bAll">Flip all</button>'
            f'<div class="sub">Click a card to flip it: the figure plays step by step. ■ Stop freezes every animation (use ◀ Step / Step ▶ on a card), 🐢 Slow plays at about 2.4× slower.</div></header>'
            f'<div class="grid">{cards_html}</div><script>{ANIM_JS}</script></body></html>')


def main(argv):
    files = [Path(a) for a in argv] or sorted(DECKS.glob("*.json"))
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for f in files:
        deck = json.loads(f.read_text(encoding="utf-8"))
        base = f"Mathematic_World_{deck['slug']}_Flashcards"
        to_pdf(build_pdf_html(deck), OUT_DIR / f"{base}_RevA.pdf")
        (OUT_DIR / f"{base}_Animated_RevA.html").write_text(build_anim_html(deck), encoding="utf-8")
        print(f"{len(deck['cards'])} cards -> {OUT_DIR / (base + '_RevA.pdf')} (+ Animated .html)")


if __name__ == "__main__":
    main(sys.argv[1:])
