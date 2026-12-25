"""Build a hands-on MATLAB guide (PDF and self-contained HTML) from an HTML template.

Usage: python make_handson.py [template.html ...]     (default: every template in this folder)

Tokens in a template:
  {{code:N}}               section "%% Step N" of the circuit's HandsOn.m, copied as it is
  {{out:N}}                what that section printed (figures/<slug>/run_output.txt, from a real run)
  {{fig:file.png|caption}} a figure from figures/<slug>/; optional third part "x0,y0,x1,y1" crops it (0..1)
  {{tex:...}}              inline formula      {{TEX:...}}  formula on its own line
                           (inside a formula write nested closing braces as "} }", with a space)
The first line of a template is <!-- script: path/from/project/to/HandsOn.m -->
"""
import base64, html, io, json, re, subprocess, sys
from pathlib import Path
from PIL import Image

HERE = Path(__file__).resolve().parent
NOTES = HERE.parents[1]                       # 08_Study_and_Important_Notes
PROJECT = NOTES.parent
KATEX = PROJECT.parent / "Mathematic_World/09_Interactive_Sandboxes/vendor/katex/katex.min.js"
EDGE = Path("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe")


def sections(text, head):
    parts = re.split(head, text, flags=re.M)
    return {int(n): body.strip("\n") for n, body in zip(parts[1::2], parts[2::2])}


def colour(code):
    """Comments green, strings purple. A quote after a name, bracket or dot is a transpose."""
    out = []
    for line in code.split("\n"):
        i, buf = 0, ""
        while i < len(line):
            ch = line[i]
            if ch == "%":
                buf += f'<i>{html.escape(line[i:])}</i>'
                break
            if ch == "'" and not (i and re.match(r"[\w\)\]\}\.']", line[i - 1])):
                j = i + 1
                while j < len(line) and line[j] != "'":
                    j += 1
                buf += f'<b>{html.escape(line[i:j + 1])}</b>'
                i = j + 1
                continue
            buf += html.escape(ch)
            i += 1
        out.append(buf)
    return "\n".join(out)


def formulas(items):
    js = ("const k=require(process.argv[1]);const a=JSON.parse(require('fs').readFileSync(0,'utf8'));"
          "process.stdout.write(JSON.stringify(a.map(x=>k.renderToString(x.t,"
          "{displayMode:x.d,output:'mathml',throwOnError:true}))))")
    r = subprocess.run(["node", "-e", js, str(KATEX)], input=json.dumps(items), text=True,
                       capture_output=True, encoding="utf-8")
    assert r.returncode == 0, r.stderr[:600]
    return json.loads(r.stdout)


def build(template):
    slug = template.stem
    figs = HERE / "figures" / slug
    text = template.read_text(encoding="utf-8")
    script = PROJECT / re.match(r"<!-- script: (.+?) -->", text).group(1)
    code = sections(script.read_text(encoding="utf-8").replace("\r\n", "\n"), r"^%% Step (\d+)[^\n]*\n")
    outs = sections((figs / "run_output.txt").read_text(encoding="utf-8"), r"^######## %% Step (\d+)[^\n]*\n?")

    def fig(m):
        name, cap, *crop = m.group(1).split("|")
        im = Image.open(figs / name).convert("RGB")
        if crop:
            a, b, c, d = map(float, crop[0].split(","))
            im = im.crop((int(a * im.width), int(b * im.height), int(c * im.width), int(d * im.height)))
        buf = io.BytesIO()
        im.quantize(64).save(buf, "PNG", optimize=True)
        data = base64.b64encode(buf.getvalue()).decode()
        return (f'<figure><img alt="{html.escape(re.sub("<[^>]+>", "", cap))}" '
                f'src="data:image/png;base64,{data}"><figcaption>{cap}</figcaption></figure>')

    text = re.sub(r"\{\{code:(\d+)\}\}", lambda m: f'<pre class="code">{colour(code[int(m.group(1))])}</pre>', text)
    text = re.sub(r"\{\{out:(\d+)\}\}", lambda m: f'<pre class="out">{html.escape(outs[int(m.group(1))])}</pre>', text)
    text = re.sub(r"\{\{fig:(.+?)\}\}", fig, text)
    found = re.findall(r"\{\{(tex|TEX):(.+?)\}\}(?!\})", text)
    done = iter(formulas([{"t": t, "d": k == "TEX"} for k, t in found]))
    text = re.sub(r"\{\{(?:tex|TEX):(.+?)\}\}(?!\})", lambda m: (f'<div class="eq">{next(done)}</div>' if m.group(0)[2] == "T" else next(done)), text)
    left = re.search(r"\{\{(?:code|out|fig|tex|TEX):", text)
    assert not left, f"unreplaced token near: {text[left.start():left.start() + 60]}"
    text = text.replace("<!-- css -->", f"<style>{(HERE / 'handson.css').read_text(encoding='utf-8')}</style>")
    text = re.sub(r"^<!-- script:.*?-->\n", "", text)

    page = NOTES / "HTML" / f"{slug}_HandsOn_RevA.html"
    pdf = NOTES / "PDF" / f"{slug}_HandsOn_RevA.pdf"
    page.write_text(text, encoding="utf-8")
    pdf.unlink(missing_ok=True)
    subprocess.run([str(EDGE), "--headless", "--disable-gpu", "--no-pdf-header-footer",
                    "--virtual-time-budget=5000", f"--print-to-pdf={pdf}", page.as_uri()],
                   capture_output=True, timeout=120)
    assert pdf.exists(), "Edge did not write the PDF"
    print(f"{pdf.name}: {pdf.stat().st_size // 1024} KB")


if __name__ == "__main__":
    for t in [Path(a) for a in sys.argv[1:]] or sorted(HERE.glob("Circuit_*.html")):
        build(t.resolve())
