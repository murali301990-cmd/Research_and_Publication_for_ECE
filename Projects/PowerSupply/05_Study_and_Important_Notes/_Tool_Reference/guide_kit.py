"""Page tools of the topic guides from topic 2 on: values, mapping lines, mask tables, graphs with points, output as HTML and PDF.

  import guide_kit as gk;  gk.setup("T02", "T02_AC_DC_Front_End", unit={"A": "ms"})       then use gk.V, gk.calc, gk.mp ...
A mapping that the model does not have, or text on a line, stops the build.
"""
import base64, csv, json, math, re, subprocess, sys, tempfile
import pymupdf
from html import escape
from pathlib import Path
from types import SimpleNamespace
from check_overlap import check_text
import block_kit, step_kit

HERE = Path(__file__).resolve().parent
PRJ = HERE.parents[1]
RES = PRJ / "02_Simulations_and_Calculations/Results_and_Reports"
EDGE = Path("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe")
K = SimpleNamespace()


def setup(tag, block, unit):
    j = lambda f: json.loads(f.read_text(encoding="utf-8"))
    K.tag, K.block, K.unit = tag, block, unit
    K.val, K.msk, K.par = (j(HERE / tag / f"model_{n}.json") for n in ("values", "masks", "settings"))
    K.r = j(RES / f"{tag}_results.json"); assert all(c["ok"] for c in K.r["checks"])
    K.PT = {}
    for q in j(RES / f"{tag}_figures/points.json"): K.PT.setdefault(q["fig"], []).append(q)
    return K


def V(x, n=1): return f"{x:.{n}f}"
def S(a, b=""): return f"<i>{a}</i>" + (f"<sub>{b}</sub>" if b else "")
def tab(head, rows, cls=""): return f'<table class="{cls}"><thead><tr>' + "".join(f"<th>{x}</th>" for x in head) + "</tr></thead><tbody>" + "".join("<tr>" + "".join(f"<td>{x}</td>" for x in q) + "</tr>" for q in rows) + "</tbody></table>"
def calc(*rows): return '<table class="calc">' + "".join(f"<tr><td>{a}</td><td>=</td><td>{f}</td><td>=</td><td>{b}</td><td>=</td><td><b>{c}</b></td></tr>" for a, f, b, c in rows) + "</table>"


FIG = [0]
def fig(svg, cap, wide=False):
    FIG[0] += 1
    return f"<figure{' class=wide' if wide else ''}>{svg}<figcaption><b>Figure {FIG[0]}.</b> {cap}</figcaption></figure>"


def pic(name): return (HERE / f"{K.tag}/{name}.svg").read_text(encoding="utf-8")


def listed(x, br=" "):
    """A long list as its length and its limits: written out it would be wider than the page."""
    return f"{len(x)} values,{br}{eng(min(x))} to {eng(max(x))}" if isinstance(x, list) and len(x) > 12 else eng(x)


def num(x): return listed(x) if isinstance(x, list) else f"{x:.5g}"


def get(var):
    a, b = var.split("."); return K.val[a][b]


USED = set()
def where(var):
    """All places of the model that use this variable, read from the model itself."""
    hit = {}
    for q in K.par:
        if re.search(rf"(?<![\w.]){re.escape(var)}(?!\w)", q["value"]):
            path = q["block"].replace("\n", " ").split("/")[1:]
            path = path[1:] if path[0] == K.block else path
            label = {"vc": "Initial target, capacitor voltage", "const": "Constant value"}.get(q["param"], q["prompt"].rstrip(":"))
            if len(path) == 1: path = ["top level", *path]
            hit.setdefault((path[0], q["mask"], label if q["value"] == var else f'{label} = {q["value"]}'), []).append("/".join(path[1:]))
    return hit


def mp(*names):
    """Simulink Mapping lines. A plain name must be used by a block; (name, text) = result that is compared, not entered."""
    out = []
    for n in names:
        if isinstance(n, tuple):
            v, t = n; assert not where(v), f"{v} is used by a block"
            out.append(f'<div><code>[{v}] = [{num(get(v))}]</code> → {t}</div>'); USED.add(v); continue
        w = where(n); assert w, f"{n} is not used in the model"
        v = get(n); USED.add(n)
        out.append(f'<div><code>[{n}] = [{num(v)}]</code> → ' + "; ".join(f'<code>[{sub}{', mask field ' + m if m else ''}]</code> → <code>[{", ".join(bl)}: {escape(lab)}]</code>' for (sub, m, lab), bl in w.items()) + "</div>")
    return f'<div class="map{" long" if len(out) > 10 else ""}"><b>Simulink Mapping:</b>' + "".join(out) + "</div>"


def wave(n):
    rows = list(csv.DictReader(open(RES / f"{K.tag}_waves/{n}.csv", encoding="utf-8")))
    return {k: [float(x[k]) for x in rows] for k in rows[0]}


def eng(x):
    """Number as it is entered, and readable: 0.000477 -> 0.477e-3"""
    if isinstance(x, list): return "[" + ", ".join(eng(q) for q in x) + "]"
    if x == 0 or 1e-2 <= abs(x) < 1e4: return f"{x:.4g}"
    e = 3 * math.floor(math.log10(abs(x)) / 3); return f"{x / 10**e:.4g}e{e}"


def masktab(sub):
    """The mask of one subsystem, laid out like the Mask Editor, with the values and the block field each parameter goes to."""
    rows, g = [], None
    for q in [q for q in K.msk if q["sub"] == sub]:
        if q["group"] != g: g = q["group"]; rows.append(f'<tr class="g"><td>Group</td><td colspan="6">{escape(g)}</td></tr>')
        p, u = re.fullmatch(r"(.*) \(([^()]*(?:\([^()]*\))?[^()]*)\)", q["prompt"]).groups(); to = {}
        for z in K.par:
            if q["name"] in z["mask"].split(",") and z["block"].split("/")[-2] == sub:
                to.setdefault({"vc": "Initial target", "const": "Constant value"}.get(z["param"], z["prompt"].rstrip(":")), []).append(z["block"].split("/")[-1].replace("\n", " "))
        assert to, (sub, q["name"])
        f = "; ".join(f"<b>{', '.join(b)}</b>: {escape(k)}" for k, b in to.items())
        u = {"ohm": "Ω", "-": "", "A^2*s": "A²s", "W/(V*s)": "W/(V·s)", "1/(A*s)": "1/(A·s)", "C": "°C"}.get(u, u)
        rows.append(f'<tr><td>Edit</td><td>{escape(p)}</td><td><code>{q["name"]}</code></td><td><code>{q["value"]}</code></td><td class="n{" w" if isinstance(q["number"], list) and 4 < len(q["number"]) < 13 else ""}">{listed(q["number"], "<br>")}</td><td>{u}</td><td>{f}</td></tr>')
    return f'<table class="mask"><caption>Mask of <code>{sub}</code></caption><thead><tr>' + "".join(f"<th>{x}</th>" for x in ("Type", "Prompt", "Name", "Value", "Number", "Unit", "Goes to block: field")) + "</tr></thead><tbody>" + "".join(rows) + "</tbody></table>"


# ---------------------------------------------------------------- MATLAB graphs
def graph(name, cap):
    FIG[0] += 1; d = base64.b64encode((RES / f"{K.tag}_figures/{name}.svg").read_bytes()).decode()
    return f'<figure><img alt="{escape(re.sub("<[^>]*>", "", cap))}" src="data:image/svg+xml;base64,{d}"><figcaption><b>Figure {FIG[0]}.</b> {cap}</figcaption></figure>'


def points(name, *why):
    """Table of the numbered points; place and value come from the MATLAB graph, one explanation per point."""
    P = K.PT[name]; assert len(P) == len(why), (name, len(P), len(why)); u = K.unit.get(name, K.unit.get(name[0])); o = []
    for q, w in zip(P, why):
        v = f'{q["y"]:.4g} {q["unit"]}' if q["unit"] else f'{q["y"]:.3g}' if q["y"] % 1 else f'→ {q["y"]:.0f}'
        o.append([f'<b class="no">{q["no"]}</b>', f'{q["t"]:,.0f} Hz' if u == "Hz" else f'{q["t"]:.4g}{"" if u == "°" else " "}{u}' if u != "n" else f'n = {q["t"]:.0f}', f'<code>{q["sig"]}</code> {v}', w])
    return tab(["Point", {"°": "Angle", "n": "Harmonic", "Hz": "Frequency", "kHz": "Frequency"}.get(u, "Time"), "Value", "What happens, and why"], o, "pts")


def look(*t): return '<div class="box"><p><b>How to read this graph.</b> ' + " ".join(t) + "</p></div>"


def checks():
    """Every test result against its hand value."""
    o = []
    for c in K.r["checks"]:
        d = f'{100 * (c["model"] / c["hand"] - 1):+.1f} %' if c["tol"] else "limit"
        o.append([c["test"], escape(c["what"]), f'{c["hand"]:.4g}', f'{c["model"]:.4g}', {"-": "", "deg": "°", "us": "µs", "C": "°C"}.get(c["unit"], c["unit"]), d])
    return tab(["Test", "Quantity", "By hand, or limit", "Model", "Unit", "Difference"], o, "chk long" if len(o) > 40 else "chk")


# ---------------------------------------------------------------- output
CSS = """
figure img { width: 100%; display: block; }
table.mask { font-size: 8.4pt; line-height: 1.32; break-inside: auto; } table.mask caption { text-align: left; font-weight: 600; font-size: 9.6pt; color: #143f78; padding: 1mm 0; break-after: avoid; } table.mask th, table.mask td { padding: .6mm 1.6mm; } table.mask code { font-size: 8.2pt; } table.mask td:nth-child(2) { width: 45mm; } table.mask .n { text-align: right; white-space: nowrap; } table.mask tr.g td { background: #f3f6fa; font-weight: 600; } table.mask tr.g { break-after: avoid; } table.mask td:nth-child(3), table.mask td:nth-child(4) { white-space: nowrap; }
table.pts td:nth-child(1) { width: 12mm; text-align: center; } table.pts td:nth-child(2) { width: 20mm; white-space: nowrap; } table.pts td:nth-child(3) { width: 34mm; } b.no { display: inline-block; min-width: 5mm; border-radius: 3mm; background: #1c2430; color: #fff; }
@page wide { size: A4 landscape; } @media print { .wide { page: wide; } figure.wide { margin: 0 0 3mm; } figure.wide svg { max-height: 156mm; } }
.map { break-inside: avoid; border-left: 4px solid #267a3e; background: #f0f8f1; padding: 2mm 3mm; margin: 0 0 4mm; font-size: 9pt; } .map > div { margin-top: .8mm; break-inside: avoid; padding-left: 5mm; text-indent: -5mm; } .map code { font-size: 8.4pt; background: #e2f0e4; }
table.io th { display: none; } table.io td:first-child { width: 27mm; font-weight: 600; color: #143f78; } table.iv td:first-child { width: 32mm; font-weight: 600; } table.col { width: auto; } table.col td:first-child { font-weight: 600; width: 26mm; } table.chk { font-size: 8.7pt; line-height: 1.3; } table.chk td, table.chk th { padding: .55mm 2mm; } table.chk td:nth-child(n+3):nth-child(-n+4) { text-align: right; }
figure.low img, figure.low svg { max-height: 145mm; } figure.key { margin: 1mm 0 2mm; } figure.key svg { width: 86%; margin: 0 auto; } table.calc td:first-child { white-space: nowrap; } figure svg { max-height: 205mm; }
table.long, .map.long { break-inside: auto; } table.calc td:last-child { white-space: nowrap; } table.mask td.w { white-space: normal; width: 24mm; } p:has(+ pre) { break-after: avoid; }
"""


def publish(body, title, footer, name):
    css = (HERE / "guide.css").read_text(encoding="utf-8"); old = "PowerSupply, topic 1: AC Mains Input, revision A"; assert old in css
    html = f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title><style>{css.replace(old, footer) + CSS + block_kit.CSS + step_kit.CSS}</style></head><body>{body}</body></html>"""
    model = {m[1] for f in re.findall(r"<figure.*?</figure>", html, re.S) if "Tahoma" in f and (m := re.search(r"<b>(Figure \d+\.)</b>", f))}      # pictures of the model
    bad = [x for x in check_text(html) if not (x[0] in model and (x[1] in ("+", "-", "V", "I") or x[2:] == ["text", "-1"] or x[1].startswith("1/")))]        # letters that MATLAB prints inside its own block icons
    assert not bad, "text on a line or on text:\n" + "\n".join(map(str, bad))
    OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE.parent                       # a folder as argument = test print
    (OUT / "HTML").mkdir(exist_ok=True); (OUT / "PDF").mkdir(exist_ok=True)
    out = OUT / f"HTML/{name}.html"; out.write_text(html, encoding="utf-8", newline="\n"); pdf = OUT / f"PDF/{name}.pdf"
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        new = Path(tmp) / "x.pdf"
        subprocess.run([str(EDGE), "--headless=new", "--disable-gpu", f"--user-data-dir={tmp}/u", "--no-pdf-header-footer", f"--print-to-pdf={new}", out.as_uri()], check=True, timeout=90, capture_output=True)
        with pymupdf.open(new) as d: size = max(s["size"] for b in d[0].get_text("dict")["blocks"] for l in b.get("lines", []) for s in l["spans"])
        assert abs(size - 25) < 0.3, f"the title has {size:.1f} pt instead of 25 pt: something is wider than the page, and Edge shrinks the whole print"
        pdf.write_bytes(new.read_bytes())
    print("built", out.name, len(html) // 1024, "KB;", pdf.name, pdf.stat().st_size // 1024, "KB; no overlap; mapped", len(USED), "variables")
