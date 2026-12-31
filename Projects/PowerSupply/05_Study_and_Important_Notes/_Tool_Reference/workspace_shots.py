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
SHOTS = {"T04"}


def pictures(s, W, mine):
    """Chapter 3, parts A to C, E and F with real pictures. Every place in a red frame was read from the picture itself."""
    t = s.tag; f = f"{s.file}_fill_in.mat"; p = lambda n, *q, **k: shot(t, n, *q, **k)
    a = pair(card(1, "Open the project", [f"<b>Home</b> tab, <b>Open</b>. Choose {W('PowerSupply.prj')} in the folder {W('PowerSupply')}.", "Look at the title of the panel. It must be <b>PowerSupply</b>. Another name means: the wrong project is open."], p("project", (46, 1, 214, 26))),
             card(2, "Open the fill-in file", [f"Click the icon <b>Files</b> at the top of the left bar.", f"Double-click {W('02_Simulations_and_Calculations')}, then {W('Specs_and_Calcs')}.", f"Double-click {W(f)}."], p("files", (5, 10, 36, 38), (66, 213, 286, 239), k=.9)))
    b = pair(card(3, "Look at the workspace", [f"You see {len(s.count)} names.", "No <b>Workspace</b> panel? Click the three dots <b>…</b> in the left bar, then <b>Workspace</b>."], p("workspace", (44, 117, 145, 143), k=.88)),
             card(4, "Save, any time", [f"<b>Home</b> tab, <b>Save Workspace</b>.", f"Go to the folder {W('Specs_and_Calcs')}, type {W(mine)}, press <b>Save</b>.", f"Test: <b>Clear Workspace</b>, then double-click your file. All {len(s.count)} names must come back."], p("home", (68, 5, 146, 91), (203, 66, 354, 92))))
    c = (card(5, "Fill one value", [f"Double-click {W('Bus')} in the <b>Workspace</b> panel. The <b>Variables</b> window opens, with one line for each field.", f"Right-click the line {W('C')} and choose <b>Edit Value</b>.", f"Press <b>Ctrl+A</b>, type {W('0.00082')}, press <b>Enter</b>. A double-click on the value opens a new tab; that is for fields with several numbers."], p("nan", (2, 113, 545, 140)), f"<p>MATLAB shows the same number in its own way: {W('8.2000e-04')} = 0.00082.</p>", p("typed", (274, 31, 545, 58)))
         + card(6, "Fill a field with several numbers", [f"Double-click the value of {W('err')}. A small table opens in a new tab.", f"Click the first cell. Type the first number and press <b>Tab</b>, the second and <b>Tab</b>, and so on. After the last one press <b>Enter</b>.", "Back to the list: <b>Go Up</b> in the <b>Variable</b> tab."], p("table", (51, 111, 155, 140)), p("up", (201, 70, 283, 97))))
    l = pair(card(7, "Go into the model", [f"Open {W(s.model)}. You find it in the folder {W('Models')}.", f"Click the <b>small arrow</b> in the corner of the block {W(s.model)}. You see the six modules.", "A double-click on this block opens only a text box without fields."], p("model", (66, 208, 84, 224))),
             card(8, "Open a mask", [f"Double-click the module {W('N1_Bus_Capacitor')}. Its mask opens."], p("inside", (105, 33, 219, 124)))) \
        + card(9, "Check the link", [f"The field <b>Capacitance</b> contains the text {W('Bus.C')}, not a number. If it is empty, type {W('Bus.C')} and press <b>OK</b>.", f"On the right, MATLAB shows the number that it found: {W('0.00082')}. This is your value from step 5.", "No number, or <b>NaN</b>? Then the workspace is not loaded, or the value is still empty."], p("mask", (30, 215, 482, 242)))
    return a, b, c, l
