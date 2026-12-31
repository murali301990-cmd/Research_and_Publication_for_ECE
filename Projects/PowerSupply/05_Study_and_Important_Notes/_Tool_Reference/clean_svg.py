"""Clean the vector drawings of picture_of.m and put them into <slug>/.

  python clean_svg.py <folder with mN.svg, mN_0.svg, mN.json> <slug>

Removes clip paths, the small antenna pictures and default attributes, so a drawing is small and safe to put many
times into one HTML page. The JSON next to it tells make_handson.py where every block is (in drawing units) and which
frame the crop values of the guide belong to.
"""
import collections, json, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
G = re.compile(r'<g clip-path="[^"]*"([^>]*?)transform="matrix\(([^)]*)\)">(.*?)</g>', re.S)
DROP = re.compile(r' (?:vector-effect="none"|fill-opacity="1"|opacity="1"|stroke-opacity="[01]"|font-style="normal"|font-weight="400"'
                  r'|stroke-linecap="[a-z]+"|stroke-linejoin="[a-z]+"|xml:space="preserve"|fill-rule="evenodd"|clip-path="none")')


def frame(svg):
    return [float(x) for x in re.search(r'viewBox="0 0 (\S+) (\S+)"', svg).groups()]


def offset(svg, blocks):
    """Drawing position minus model position: the most frequent value over all block frames."""
    size = collections.defaultdict(list)
    for b in blocks:
        x0, y0, x1, y1 = b["pos"]
        size[(round(x1 - x0, 1), round(y1 - y0, 1))].append((x0, y0))
    votes = collections.Counter()
    for _, m, body in G.findall(svg):
        a, b, c, d, e, f = map(float, m.split(","))
        q = re.match(r'<path d="M0,0 L([\d.]+),0 L\1,([\d.]+) L0,\2 L0,0 z"', body)
        if q and (a, b, c, d) == (1, 0, 0, 1):
            for x, y in size.get((round(float(q[1]), 1), round(float(q[2]), 1)), []):
                votes[(round(e - x), round(f - y))] += 1
    return votes.most_common(1)[0]


def clean(folder, slug):
    out = HERE / slug
    for js in sorted(Path(folder).glob("*.json")):
        if js.name == "design.json":
            continue
        blocks = json.loads(js.read_text(encoding="utf-8"))
        blocks = [blocks] if isinstance(blocks, dict) else blocks
        if not blocks:
            continue
        svg, old = (js.with_name(js.stem + e).read_text(encoding="utf-8") for e in (".svg", "_0.svg"))
        (ox, oy), n = offset(svg, blocks)
        (px, py), _ = offset(old, blocks)
        w, h = frame(old)
        parts = []
        for attr, m, body in G.findall(svg):
            if "<image" in body:
                continue
            if 'fill="none"' in attr and 'stroke="none"' in attr and "<text" not in body:
                continue                                                # invisible
            parts.append(f'<g{DROP.sub("", " " + attr.strip())} transform="matrix({m})">{DROP.sub("", body)}</g>')
        # spaces at the end of a text are lost in a page, and the rest would be stretched to the old length: shorten the length too
        parts = [re.sub(r'font-size="([\d.]+)"([^>]*?)textLength="([\d.]+)"([^>]*)>([^<]*?\S)( +)</text>', lambda t: f'font-size="{t[1]}"{t[2]}textLength="{float(t[3]) - .278*float(t[1])*len(t[6]):g}"{t[4]}>{t[5]}</text>', q) for q in parts]
        W, H = frame(svg)
        (out / js.with_suffix(".svg").name).write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W:g} {H:g}">' + "\n".join(parts) + "</svg>", encoding="utf-8", newline="\n")
        for b in blocks:
            b["pos"] = [b["pos"][0] + ox, b["pos"][1] + oy, b["pos"][2] + ox, b["pos"][3] + oy]
        (out / js.name).write_text(json.dumps({"frame": [ox - px, oy - py, w, h], "blocks": blocks}, ensure_ascii=False), encoding="utf-8", newline="\n")
        print(f"{slug} {js.stem}: {len(blocks)} blocks, {n} votes, shift {ox - px:g} {oy - py:g}, {len(svg) // 1024} -> {sum(map(len, parts)) // 1024} KB")


if __name__ == "__main__":
    clean(sys.argv[1], sys.argv[2])
