"""Real pictures of MATLAB R2026b for the workspace guides, with a red frame where to click. The pictures are in Workspace/shots/<topic>_<name>.png."""
import base64, struct
from pathlib import Path

DIR = Path(__file__).resolve().parent / "Workspace/shots"
MM = 0.2                                                      # mm on paper for one pixel: 127 dots per inch


def shot(tag, name, *frames, k=1):
    """One picture. frames = (left, top, right, bottom) in pixels of the picture."""
    raw = (DIR / f"{tag}_{name}.png").read_bytes(); w, h = struct.unpack(">II", raw[16:24])
    r = "".join(f'<rect x="{a}" y="{b}" width="{c - a}" height="{d - b}" rx="4" fill="none" stroke="#d81e1e" stroke-width="3"/>' for a, b, c, d in frames)
    return f'<svg class="shot" style="width:{w * MM * k:.1f}mm" viewBox="0 0 {w} {h}" role="img" aria-label="MATLAB picture: {name}"><image width="{w}" height="{h}" href="data:image/png;base64,{base64.b64encode(raw).decode()}"/>{r}</svg>'


def card(no, head, steps, *pics): return f'<div class="sc"><h4><b class="no">{no}</b> {head}</h4><ol>{"".join(f"<li>{x}</li>" for x in steps)}</ol>{"".join(pics)}</div>'
def pair(*cards): return f'<div class="sp">{"".join(cards)}</div>'


CSS = """
svg.shot { display: block; max-width: 100%; height: auto; border: 1px solid #9aa5b1; margin: 0 0 2mm; } .sp { display: grid; grid-template-columns: 1fr 1fr; gap: 0 7mm; break-inside: avoid; margin: 2mm 0 4mm; } .sc { border-top: 2px solid #1f5fae; padding-top: 1.5mm; break-inside: avoid; margin: 0 0 3mm; }
.sc h4 { margin: 0 0 1mm; color: #143f78; font-size: 11pt; } .sc ol { margin: 0 0 1.5mm; padding-left: 6mm; } .sc li { margin: 0; } table.f td:nth-child(5) { width: 74mm; }
"""
PIC = {                                                       # what the pictures of a topic show: struct, one value, how MATLAB shows it, a field with several numbers, module and its mask, red frames
    "T04": dict(st="Bus", fd="C", type="0.00082", show="8.2000e-04", many="err", many_say="", n="six", sub="N1_Bus_Capacitor", prompt="Capacitance", files=[("files", (5, 10, 36, 38), (66, 213, 286, 239))], ws=(44, 117, 145, 143), nan=(2, 113, 545, 140), typed=(274, 31, 545, 58), table=(51, 111, 155, 140), model=(66, 208, 84, 224), inside=(105, 33, 219, 124), mask=[("mask", (30, 215, 482, 242))], k=dict(ws=.88, nan=1, model=1, inside=1)),
    "T05": dict(st="Iso", fd="R_on", type="0.15912", show="0.1591", many="t_dead", many_say=" It has six cells, one for each stage.", n="nine", sub="N5_LLC_Resonant", prompt="On-resistance at 100 C", files=[("files", (5, 9, 36, 38)), ("files2", (64, 99, 266, 126))], ws=(44, 283, 145, 309), nan=(2, 391, 545, 418), typed=(274, 55, 545, 82), table=(51, 115, 155, 143), model=(158, 418, 182, 440), inside=(150, 6, 328, 262), mask=[("masktop", (10, 6, 276, 32)), ("mask", (28, 68, 534, 96))], k=dict(ws=.8, nan=.85, model=.74, inside=.85)),
    "T06": dict(st="Dc", fd="R_on", type="0.007595", show="0.0076", many="V_set", many_say=" It has two cells.", n="seven", sub="N1_Buck_Stage", prompt="On-resistance at 100 C", files=[("files", (5, 9, 36, 38), (66, 188, 296, 214))], ws=(44, 174, 145, 200), nan=(2, 365, 545, 392), typed=(274, 28, 545, 55), table=(51, 115, 155, 143), model=(158, 465, 182, 489), inside=(133, 13, 313, 284), mask=[("masktop", (8, 6, 262, 32)), ("mask", (26, 63, 494, 92))], k=dict(ws=.8, nan=.85, model=.74, inside=.85)),
}
SHOTS = set(PIC)


def pictures(s, W, mine):
    """Chapter 3, parts A to C, E and F with real pictures. Every place in a red frame was read from the picture itself."""
    t = s.tag; f = f"{s.file}_fill_in.mat"; p = lambda n, *q, **k: shot(t, n, *q, **k); e = PIC[t]; k = e["k"]
    a = pair(card(1, "Open the project", [f"<b>Home</b> tab, <b>Open</b>. Choose {W('PowerSupply.prj')} in the folder {W('PowerSupply')}.", "Look at the title of the panel. It must be <b>PowerSupply</b>. Another name means: the wrong project is open."], p("project", (46, 1, 214, 26))),
             card(2, "Open the fill-in file", [f"Click the icon <b>Files</b> at the top of the left bar.", f"Double-click {W('02_Simulations_and_Calculations')}, then {W('Specs_and_Calcs')}.", f"Double-click {W(f)}."], *(p(n, *q, k=.9) for n, *q in e["files"])))
    b = pair(card(3, "Look at the workspace", [f"You see {len(s.count)} names.", "No <b>Workspace</b> panel? Click the three dots <b>…</b> in the left bar, then <b>Workspace</b>."], p("workspace", e["ws"], k=k["ws"])),
             card(4, "Save, any time", [f"<b>Home</b> tab, <b>Save Workspace</b>.", f"Go to the folder {W('Specs_and_Calcs')}, type {W(mine)}, press <b>Save</b>.", f"Test: <b>Clear Workspace</b>, then double-click your file. All {len(s.count)} names must come back."], p("home", (68, 5, 146, 91), (203, 66, 354, 92))))
    c = (card(5, "Fill one value", [f"Double-click {W(e['st'])} in the <b>Workspace</b> panel. The <b>Variables</b> window opens, with one line for each field.", f"Right-click the line {W(e['fd'])} and choose <b>Edit Value</b>.", f"Press <b>Ctrl+A</b>, type {W(e['type'])}, press <b>Enter</b>. A double-click on the value opens a new tab; that is for fields with several numbers."], p("nan", e["nan"], k=k["nan"]), f"<p>MATLAB shows the same number in its own way: {W(e['show'])} = {e['type']}.</p>", p("typed", e["typed"], k=k["nan"]))
         + card(6, "Fill a field with several numbers", [f"Double-click the value of {W(e['many'])}. A small table opens in a new tab.{e['many_say']}", f"Click the first cell. Type the first number and press <b>Tab</b>, the second and <b>Tab</b>, and so on. After the last one press <b>Enter</b>.", "Back to the list: <b>Go Up</b> in the <b>Variable</b> tab."], p("table", e["table"]), p("up", (201, 70, 283, 97))))
    l = pair(card(7, "Go into the model", [f"Open {W(s.model)}. You find it in the folder {W('Models')}.", f"Click the <b>small arrow</b> in the corner of the block {W(s.model)}. You see the {e['n']} modules.", "A double-click on this block opens only a text box without fields."], p("model", e["model"], k=k["model"])),
             card(8, "Open a mask", [f"Double-click the module {W(e['sub'])}. Its mask opens."], p("inside", e["inside"], k=k["inside"]))) \
        + card(9, "Check the link", [f"The field <b>{e['prompt']}</b> contains the text {W(e['st'] + '.' + e['fd'])}, not a number. If it is empty, type {W(e['st'] + '.' + e['fd'])} and press <b>OK</b>.", f"On the right, MATLAB shows the number that it found: {W(e['type'])}. This is your value from step 5.", "No number, or <b>NaN</b>? Then the workspace is not loaded, or the value is still empty."], *(p(n, *q) for n, *q in e["mask"]))
    return a, b, c, l
