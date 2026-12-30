"""Builds the guide of topic 1, AC Mains Input (HTML and PDF), in the nine-section blueprint.

Numbers:   T01/model_values.json (workspace after init_AC_Mains_Input.m) and T01_results.json (test_T01_AC_Mains_Input.m)
Mappings:  T01/model_settings.json, read from the finished model. A mapping that the model does not have stops this script.
Pictures:  T01/*.svg, exported from the model by export_model.m and clean_svg.py.     Run:  python -X utf8 build_T01.py
"""
import csv, json, math, re, subprocess, sys, tempfile
from html import escape
from pathlib import Path
from draw import plot, INK

HERE = Path(__file__).resolve().parent
PRJ = HERE.parents[1]
RES = PRJ / "02_Simulations_and_Calculations/Results_and_Reports"
EDGE = Path("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe")
NAME = "T01_AC_Mains_Input_RevA"
val = json.loads((HERE / "T01/model_values.json").read_text(encoding="utf-8"))
par = json.loads((HERE / "T01/model_settings.json").read_text(encoding="utf-8"))
r = json.loads((RES / "T01_results.json").read_text(encoding="utf-8"))
assert all(c["ok"] for c in r["checks"])
A, D, S_, C_, B_ = (val[k] for k in ("AcIn", "Down", "Specs", "SimCtrl", "Boost"))
NCHK = len(r["checks"])
RED, BLUE, GREEN, OCH, VIO, TEAL, GREY = "#b3261e", "#1f5fae", "#267a3e", "#b07600", "#6b3fa0", "#0b7a75", "#4a5765"


# ---------------------------------------------------------------- helpers
def V(x, n=1): return f"{x:.{n}f}"
def S(a, b=""): return f"<i>{a}</i>" + (f"<sub>{b}</sub>" if b else "")
def pre(s, cls=""):
    """Character drawing; the font size follows from the longest line, so nothing is cut off on paper."""
    s = "\n".join(x.rstrip() for x in s.strip("\n").split("\n")); n = max(map(len, s.split("\n")))
    return f'<pre class="art" style="font-size:{min(8.8, 486 / (.55 * n)):.2f}pt">{escape(s)}</pre>'
def tab(head, rows, cls=""): return f'<table class="{cls}"><thead><tr>' + "".join(f"<th>{x}</th>" for x in head) + "</tr></thead><tbody>" + "".join("<tr>" + "".join(f"<td>{x}</td>" for x in q) + "</tr>" for q in rows) + "</tbody></table>"
def calc(*rows): return '<table class="calc">' + "".join(f"<tr><td>{a}</td><td>=</td><td>{f}</td><td>=</td><td>{b}</td><td>=</td><td><b>{c}</b></td></tr>" for a, f, b, c in rows) + "</table>"


FIG = [0]
def fig(svg, cap, wide=False):
    FIG[0] += 1
    return f"<figure{' class=wide' if wide else ''}>{svg}<figcaption><b>Figure {FIG[0]}.</b> {cap}</figcaption></figure>"


def pic(name):
    s = (HERE / f"T01/{name}.svg").read_text(encoding="utf-8")
    return re.sub(r'(<text[^>]*?) x="1" y="10.0469">Load<', r'\1 x="24" y="42">Load<', s) if name == "down" else s


def num(x): return f"{x:.5g}"


def get(var):
    a, b = var.split("."); return val[a][b]


USED = set()
def where(var):
    """All places of the model that use this variable, read from the model itself."""
    hit = {}
    for q in par:
        if re.search(rf"(?<![\w.]){re.escape(var)}(?!\w)", q["value"]):
            path = q["block"].replace("\n", " ").split("/")[1:]
            path = path[1:] if path[0] == "T01_AC_Mains_Input" else path
            label = {"vc": "Initial target, capacitor voltage", "const": "Constant value"}.get(q["param"], q["prompt"].rstrip(":"))
            hit.setdefault((path[0], label if q["value"] == var else f'{label} = {q["value"]}'), []).append("/".join(path[1:]))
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
        out.append(f'<div><code>[{n}] = [{num(v)}]</code> → ' + "; ".join(f'<code>[{sub}/{", ".join(bl)}: {escape(lab)}]</code>' for (sub, lab), bl in w.items()) + "</div>")
    return '<div class="map"><b>Simulink Mapping:</b>' + "".join(out) + "</div>"


def wave(n):
    rows = list(csv.DictReader(open(RES / f"T01_waves/{n}.csv", encoding="utf-8")))
    return {k: [float(x[k]) for x in rows] for k in rows[0]}


def art(d, panels, x0, x1, marks, cols=84, unit=1e3, axis="ms", env=()):
    """Time-aligned character waveforms from the simulated data. panels: (label lines, key, lo, hi, rows)"""
    X = lambda t: min(cols - 1, max(0, int((t - x0) / (x1 - x0) * cols)))
    L = 13; mk = [" "] * (cols + 6)
    for t, s in marks:
        for i, ch in enumerate(s): mk[min(X(t) + i, cols + 5)] = ch
    out = [" " * L + "".join(mk).rstrip()]
    vert = {X(t) for t, _ in marks}
    for lab, key, lo, hi, n in panels:
        g = [[":" if c in vert else " " for c in range(cols)] for _ in range(n)]
        col = [[] for _ in range(cols)]
        for t, y in zip(d["t"], d[key]):
            if x0 <= t < x1: col[X(t)].append(y)
        R = lambda y: min(n - 1, max(0, int(round((hi - y) / (hi - lo) * (n - 1)))))
        last = None
        if key in env:                                            # 50 Hz is faster than one character: draw the envelope of one mains cycle
            for c in range(cols):
                t_ = x0 + (c + .5) / cols * (x1 - x0); edge = [x0] + [m for m, _ in marks if key != "v_x"] + [x1]
                a_, b_ = max([t_ - .01] + [m for m in edge if m <= t_]), min([t_ + .01] + [m for m in edge if m > t_])
                ys = [y for t, y in zip(d["t"], d[key]) if a_ <= t < b_] or [0]
                hi_, lo_ = R(max(ys)), R(min(ys))
                for k in range(hi_, lo_ + 1): g[k][c] = "=" if k in (hi_, lo_) and hi_ != lo_ else "-" if hi_ == lo_ else ("|" if c % 2 else " ") if g[k][c] != ":" else ":"
            col = []
        for c, ys in enumerate(col):
            if not ys: continue
            a, b = R(max(ys)), R(min(ys))
            if last is not None and b - a < 2:
                m = R(ys[len(ys) // 2])
                if abs(m - last) > 1: a, b = min(m, last), max(m, last)
                else: a = b = m
            for k in range(a, b + 1): g[k][c] = "-" if a == b else "|"
            last = R(ys[-1])
        for k in range(n):
            t = lab[k] if k < len(lab) else ""
            out.append(f"{t:<{L-1}}|" + "".join(g[k]).rstrip())
        out.append(" " * (L - 1) + "+" + "-" * cols)
    lab = [" "] * (cols + 12)
    for t, s in marks:
        q = f"{t*unit:.0f}"
        for i, ch in enumerate(q): lab[X(t) + i] = ch
    out.append(f"time ({axis})".ljust(L) + "".join(lab).rstrip())
    return "\n".join(out)


# ---------------------------------------------------------------- page 1 and section 1
gv, kc = r["B"], {c["what"]: c for c in r["checks"]}
body = f"""
<h1>Topic 1: AC Mains Input</h1>
<p class="sub">Study guide in nine sections, for the complete power supply. Revision A.</p>
<div class="box"><p>This topic takes the raw mains from the wall socket and makes it safe, clean and measured for the rest of the supply. It limits the first current rush, survives surges, keeps switching noise away from the grid, and tells the controller when the mains is good.</p></div>
{tab(["Question", "Answer of this guide"], [
 ["Input", "85 to 265 V RMS, 50 or 60 Hz, from a wall socket"],
 ["Output", "The same AC voltage, filtered, on <code>L_OUT</code> and <code>N_OUT</code>, and the signals <code>v_ac</code>, <code>V_RMS</code>, <code>AC_OK</code>, <code>K1_ON</code>, <code>PFC_EN</code>, <code>i_ac</code>"],
 ["Largest current", f"{V(A['I_rms'],2)} A RMS at 85 V and full load; {V(A['I_worst'],0)} A RMS just before the brownout trip"],
 ["First current rush", f"{V(r['A']['i_inr'])} A with the resistor R_INR, {V(r['A']['i_without'],0)} A without it"],
 ["Noise at 195 kHz", f"{V(r['G']['dBuV'])} dBµV, the limit is {V(A['dBuV_lim'])} dBµV"],
 ["After the plug is pulled", f"below 60 V in {V(r['E']['t60'],2)} s, the limit is 2 s"],
 ["Proof", f"Simscape model <code>T01_AC_Mains_Input.slx</code>, 7 tests, {NCHK} of {NCHK} checks passed"]], "k")}
<div class="box warn"><p><b>Danger.</b> Everything in this topic is connected directly to the mains, and touching it can kill. The bus capacitor behind it stays charged to 400 V after unplugging. Study and simulate freely; before any hardware test you need an isolation transformer, a differential probe and an experienced person beside you.</p></div>
<div class="box ask"><p><b>Assumed values.</b> The varistor curve, the contact resistance of the relay and fuse, the stray capacitance to earth and the resistances of the capacitors are typical values, not data of a chosen part. They are marked "assumed" in <code>init_AC_Mains_Input.m</code>. Replace them when the part is chosen.</p></div>

<h2 class="new">1. System-level flowchart</h2>
<h3>1.1 Where topic 1 sits in the complete power supply</h3>
""" + pre("""
  UPSTREAM                     CURRENT TOPIC                      DOWNSTREAM
 +----------------+  L_IN   +========================+  L_OUT   +--------------------+
 |  UTILITY GRID  |-------->|  1  AC MAINS INPUT     |--------->| 2 AC-DC FRONT-END  |
 |  85..265 V RMS |  N_IN   |                        |  N_OUT   |   bridge D1..D4    |
 |  50/60 Hz      |<--------|  fuse, surge, inrush,  |<---------|   C_IN             |
 |                |   PE    |  X and Y capacitors,   |    PE    |                    |
 |                |---------|  EMI filter, sensing,  |----------|                    |
 +----------------+         |  lockout               |          +--------------------+
                            +========================+             | RECT+     ^ PGND
                               |    |  v_ac, V_RMS                 v           |
                               |    |  AC_OK, PFC_EN            +--------------------+
              L_OUT, N_OUT     |    +-------------------------->| 3 PFC STAGE        |
              +----------------+                                |   boost, 65 kHz    |
              v                                                 +--------------------+
 +------------------------+                                        | BUS+ 400 V  ^ PGND
 | 11 AC-AC LINE CONTROL  |                                        v             |
 +------------------------+                                     +--------------------+
              |                                                 | 4 HIGH-VOLTAGE BUS |
              v                                                 +--------------------+
 +------------------------+                                        |         |       |
 | 12 AC LOAD / DIMMER    |                                        v         v       v
 +------------------------+                                     +-------+ +------+ +-------+
                                                                | 5 SMPS| | 6 DC | | 9 DC- |
 +------------------------+   PWM + protection                  | isol. |>| -DC  | |   AC  |
 | 13 GATE DRIVE STAGE    |- - - -> 3, 5, 6, 9                  +-------+ +------+ +-------+
 +------------------------+                                                  v         v
                                                                 7 BATTERY, 8 BMS   10 GRID / MOTOR
""") + """
<p>Solid arrows carry power, the dashed arrow carries gate signals. <b>PE</b> is the protective earth (green-yellow wire and metal case). <b>PGND</b> is the minus side of the 400 V bus. PGND is <b>not</b> earth: behind the bridge it moves with the mains.</p>
<h3>1.2 Inside topic 1</h3>
<p>The six numbers in square brackets are the names used in the circuits of section 3 and in the subsystems of the model in section 4.</p>
""" + pre("""
 POWER   L_IN, N_IN                                                                   L_OUT, N_OUT
 grid ----->[N1]------------>[N2]--------------->[N3]--------------->[N4]---------------+----> topic 2
            Mains voltage,   Fuse F1,            X capacitor C_X2,   EMI filter          |      topic 11
            frequency,       varistor RV1,       safe discharge      L3, L2, C_Y1, C_Y2, |
            source           inrush R_INR        R_DIS               C_X1, C_XD, R_XD    |
            impedance        with relay K1                             |                 |
                               ^                                       PE                | L_4, N_4
                               |                                                         v
 SIGNALS                       | K1_ON                                                 [N5]
                               |                                                       Mains sensing,
                               +---------------[N6]<---- v_ac, half_wave, V_RMS -------zero crossing
                                               Lockout,                                  |
                                               brownout,                                 +--> v_ac, V_RMS to topic 3
                                               dropout
                                                 |
                                                 +--> AC_OK, PFC_EN to topic 3
""")

# ---------------------------------------------------------------- section 2
body += f"""
<h2 class="new">2. Sub-topic details</h2>
<h3>2.0 Why this stage is needed</h3>
<p>The PFC stage and the grid cannot be connected directly. Each side can harm the other:</p>
{tab(["Direction", "Without topic 1", "With topic 1"], [
 ["Grid → supply", f"An empty 820 µF capacitor pulls {V(r['A']['i_without'],0)} A when you plug in. A surge drives the voltage behind the bridge to {V(r['F']['v_rect_1'],0)} V.", f"{V(r['A']['i_inr'])} A and {V(r['F']['v_rect'],0)} V (with the diode D6 of the next topics)"],
 ["Supply → grid", f"Switching noise of {V(A['dBuV_0'],0)} dBµV at 195 kHz goes into the house wiring.", f"{V(r['G']['dBuV'],0)} dBµV"],
 ["Mains fault", "The PFC tries to draw full power from a weak mains and its current rises without limit.", "The stage stops below 75 V, above 275 V and when the mains disappears, and starts again by itself."]])}
<h3>2.1 [N1] Mains voltage, frequency and source impedance</h3>
{tab(["", ""], [["Input", "Voltage of the grid, 85 to 265 V RMS"], ["Core function", "The wires between the power station and your socket have resistance and inductance. They are not a part you buy, but they are always there and they are in series with everything. They limit a short circuit, and they let the voltage sag when the load current rises."], ["Output", "Voltage at the socket, <code>L_1</code> and <code>N_1</code>"]], "io")}
<h3>2.2 [N2] Fuse, surge protection and inrush current</h3>
{tab(["", ""], [["Input", "<code>L_1</code>, <code>N_1</code> and the relay signal <code>K1_ON</code>"], ["Core function", "Three guards. <b>F1</b> opens the circuit after a short circuit. <b>RV1</b> (varistor) does nothing at normal voltage and conducts hard above about 700 V, so it swallows a surge. <b>R_INR</b> limits the current while the big bus capacitor is empty; the relay <b>K1</b> bridges it afterwards, because at full load the resistor would burn 3.7 kW."], ["Output", "Protected mains <code>L_2</code>, <code>N_2</code> and the measured current <code>i_ac</code>"]], "io")}
<h3>2.3 [N3] X and Y capacitors and safe discharge</h3>
{tab(["", ""], [["Input", "<code>L_2</code>, <code>N_2</code>"], ["Core function", "X capacitors sit between line and neutral. Y capacitors sit between a line and earth. Both short out noise. X capacitors stay charged when you pull the plug, so <b>R_DIS</b> empties them before a finger reaches the pins. Y capacitors must stay small, because their current flows through the earth wire."], ["Output", "<code>L_3</code>, <code>N_3</code>"]], "io")}
<h3>2.4 [N4] EMI filter, differential and common mode</h3>
{tab(["", ""], [["Input", "<code>L_3</code>, <code>N_3</code>, <code>PE</code>"], ["Core function", "Noise takes two paths. <b>Differential mode</b> goes out on L and returns on N; L2 with C_X1 and C_X2 stops it. <b>Common mode</b> goes out on L and N together and returns through earth; L3 with C_Y1 and C_Y2 stops it. In L3 the 50 Hz currents of both windings cancel in the core, so 13 A do not saturate it. R_XD and C_XD damp the resonance."], ["Output", "Filtered mains <code>L_4</code> = <code>L_OUT</code>, <code>N_4</code> = <code>N_OUT</code>"]], "io")}
<h3>2.5 [N5] Mains sensing and zero crossing</h3>
{tab(["", ""], [["Input", "<code>L_4</code>, <code>N_4</code>"], ["Core function", "Divides ±450 V down to ±1.65 V across an isolation barrier, filters it, samples it at 65 kHz with 12 bits, finds the zero crossing and calculates the RMS value of every half cycle."], ["Output", "<code>v_ac</code> (V), <code>half_wave</code> (1 = positive half), <code>V_RMS</code> (V)"]], "io")}
<h3>2.6 [N6] Lockout, brownout and dropout</h3>
{tab(["", ""], [["Input", "<code>v_ac</code>, <code>half_wave</code>, <code>V_RMS</code>"], ["Core function", "Decides if the mains is good. <b>Lockout</b>: no start before 200 ms of good mains. <b>Brownout</b>: the voltage is too low for too long. <b>Dropout</b>: the voltage is gone. Then it closes K1 at a zero crossing and, 20 ms later, allows the PFC to run."], ["Output", "<code>AC_OK</code>, <code>K1_ON</code> (to [N2]), <code>PFC_EN</code> (to topic 3)"]], "io")}
"""

# ---------------------------------------------------------------- section 3
body += f"""
<h2 class="new">3. Sub-topic circuits, linked to the complete supply</h2>
<p>Read each circuit from left to right. The left terminals are the right terminals of the circuit before it. A <code>+</code> in a wire is a joint; <code>i --&gt;</code> shows the current while L is positive.</p>
<h3>3.1 [N1] Mains impedance</h3>
""" + pre("""
 FROM: utility grid                 [N1]                               TO: [N2]
 85..265 V RMS
             i_ac -->
 L_IN o---------/\\/\\/\\----------UUUUU-------------------------------o L_1   (+)
                 R_L             L_L
                 0.24 ohm        0.477 mH

                 R_N             L_N
                 0.16 ohm        0.318 mH          <-- i_ac
 N_IN o---------/\\/\\/\\----------UUUUU-------------------------------o N_1   (-)

 PE   o---+--------------------------------------------------o PE    to [N4]
          |
          +-- N and PE are joined once, at the supply of the building
""") + "<h3>3.2 [N2] Fuse, varistor and inrush limiter</h3>" + pre("""
 FROM: [N1]                         [N2]                                          TO: [N3]
                                                       K1  relay, 5 mohm closed
             F1             I_AC                    +------o/ o------+
 L_1 o------[====]----------(A)----------+----------+                +------------o L_2   (+)
      i_ac -->  20 A                     |          |   R_INR 22 ohm |
                time-lag            i_mov|          +----/\\/\\/\\------+
                300 V AC                 v
                                       [RV1]  varistor, 300 V AC type        K1_ON from [N6]
                                       [ / ]  clamps at about 700 V            |
                                         |                                     v
                                        (A) I_RV1                          K1_Driver --> K1
                                         |
 N_1 o-----------------------------------+----------------------------------------o N_2   (-)
""") + "<h3>3.3 [N3] X capacitor with discharge resistor</h3>" + pre("""
 FROM: [N2]                         [N3]                               TO: [N4]

 L_2 o-----------+-----------------+----------------+-----------------o L_3   (+)
                 | +               | | i_dis        | +
                === C_X2          [ ] R_DIS        (V) V_X
                 | 1 uF           [ ] 150 kohm      |  voltmeter of the model
                 | -               | v              | -
 N_2 o-----------+-----------------+----------------+-----------------o N_3   (-)

 The Y capacitors belong to 1.3 but are soldered behind L3, see 3.4.
""") + "<h3>3.4 [N4] EMI filter with X and Y capacitors</h3>" + pre("""
 FROM: [N3]        L3 common-mode choke        L2 differential choke        TO: [N5], topic 2, topic 11
                   2 x 2.2 mH, k = 0.9945      102.7 uH
                   * (1+)    (1-)
 L_3 o--------------UUUUUUUUU------+-------------UUUUUU------+-----------+-----------o L_4 = L_OUT  (+)
       i_ac -->     =========      |                         | +         |
                    one core       |                        === C_X1    [ ] R_XD
                    =========      |                         | 1 uF     [ ] 10 ohm
                   * (2+)    (2-)  |                         | -         |
                    <-- i_ac       |                         |          === C_XD
                                   |                         |           |  2.2 uF
 N_3 o--------------UUUUUUUUU------|--------+----------------+-----------+-----------o N_4 = N_OUT  (-)
                                   |        |
                             C_Y1 ===      === C_Y2
                            10 nF  |        |  10 nF
 PE  o-----------------------------+--------+----------------------------------------o PE  metal case
                                    i_earth: 1.0 mA at 265 V, 60 Hz
""") + "<h3>3.5 [N5] Sensing and zero crossing</h3>" + pre("""
 FROM: [N4]             isolation barrier                                      TO: [N6] and topic 3
                             ||
 L_4 o---[ R_DIV1 ]---+      ||
                      | +    ||   isolated     R_F 3.3 k         ADC
                     [ ]----[||]> amplifier ---/\\/\\/\\---+---> 65 kHz ---> x 1/K_div ---+---o v_ac      (V)
              R_DIV2 [ ]     ||                         |     12 bit                    |
                      | -    ||                    C_F ===                              +--> ZC_detector ---o half_wave
 N_4 o----------------+      ||                  10 nF  |                               |    +5 V / -5 V    (0 or 1)
                             ||                         |                               |
     mains side              ||  controller side       AGND  (0 V of the controller)    +--> RMS of the
     +-450 V                 ||  +-1.65 V                                                    half cycle ----o V_RMS (V)
""") + "<h3>3.6 [N6] Lockout logic</h3>" + pre("""
 FROM: [N5]                                 [N6]                                      TO

 v_ac o------> |v_ac| above 50 V   --> silent for less than 10 ms ? ---+
 half_wave o-> any crossing        --> silent for less than 20 ms ? ---+
 V_RMS o--+--> on above 82 V, off below 75 V  -------------------------+--AND--> AC_GOOD
          +--> off above 275 V, on below 270 V ------------------------+            |
                                                                                    v
                                                                        good for 200 ms ? ------------o AC_OK    topic 3
                                                                                    |
                                                                                    v
                                                      half_wave changes --> next zero crossing -------o K1_ON    [N2]
                                                                                    |
                                                                                    v
                                                                        closed for 20 ms ? -----------o PFC_EN   topic 3

 Any "no" at the AND gate switches AC_OK, K1_ON and PFC_EN off at once.       Logic ground: AGND
""") + f"""
<h3>3.7 All six together, with both neighbours</h3>
""" + pre("""
 GRID     [N1]        [N2]                 [N3]          [N4]                         TOPIC 2          TOPIC 3 / 4
                          +-K1--+                                              L_OUT  +--------+ RECT+         BUS+ 400 V
 L o--R_L--L_L--F1--A--+--+     +--+--------+-----L3a--+---L2--+-----+--------+----o--| ~    + |---+--[PFC]-----+--o
                       |  +R_INR+  |        |     ||   |       |     |        |       | D1..D4 |   |            |
                      RV1        C_X2     R_DIS   ||  C_Y1    C_X1  R_XD     [N5]     |        |  C_IN        C_BUS
                       |           |        |     ||   |       |    C_XD      |       |        |   |          820 uF
 N o--R_N--L_N---------+-----------+--------+-----L3b--|--+----+-----+--------+----o--| ~    - |---+------------+--o
                                                       | C_Y2                 | N_OUT +--------+  PGND             PGND
 PE o--------------------------------------------------+--+--------------------------------------o PE (case)
                          ^                                                   |
                          | K1_ON                                             v
                          +-------------------[N6]<------ v_ac, half_wave, V_RMS
                                                |
                                                +--> AC_OK, PFC_EN ------------------------------> controller of topic 3
""")

# ---------------------------------------------------------------- section 4
COL = [("#ff9f87", "Red", "Subsystems and sources of high power"), ("#ffcc8c", "Orange", "Parts of the power path: R, L, C, fuse, varistor, relay contact, diodes"), ("#b0d5ff", "Blue", "Voltage and current sensors, sampling, RMS"),
       ("#bde8b7", "Green", "Control and calculation: gains, sums, filters, PI controller"), ("#ffe97a", "Yellow", "Relay driver, Solver Configuration"), ("#adf0f0", "Cyan", "PS-Simulink and Simulink-PS converters"), ("#d6dae3", "Grey", "Protection logic, limiters, Scope, logging")]
snippet = """startup_init                                           % Specs, SimCtrl, Boost, Ctrl

AcIn.R_L    = 0.24;   AcIn.L_L = 0.15/(2*pi*50);       % [N1] ohm, H    (IEC 60725)
AcIn.R_N    = 0.16;   AcIn.L_N = 0.10/(2*pi*50);
AcIn.I_fuse = 20;                                      % [N2] A, time-lag
AcIn.R_inr  = 22;                                      %      ohm
AcIn.V_mov  = 700;    AcIn.R_mov = 0.2;                %      V, ohm    (assumed)
AcIn.C_x2   = 1.0e-6; AcIn.R_dis = 150e3;              % [N3] F, ohm
AcIn.L_cm   = 2.2e-3; AcIn.L_lk  = 24e-6;              % [N4] H
AcIn.k_cm   = 1 - AcIn.L_lk/(2*AcIn.L_cm);
AcIn.L_dm   = 102.7e-6;
AcIn.C_y    = 10e-9;                                   %      F
AcIn.C_x1   = 1.0e-6; AcIn.C_xd = 2.2e-6; AcIn.R_xd = 10;
AcIn.V_adc  = 1.65;   AcIn.K_div = AcIn.V_adc/450;     % [N5] V, V/V
AcIn.V_zc   = 5;                                       %      V
AcIn.V_on   = 82;     AcIn.V_off = 75;                 % [N6] V RMS
AcIn.V_hi   = 275;    AcIn.V_hi_ok = 270;
AcIn.t_lost = 10e-3;  AcIn.t_good  = 0.200;            %      s"""
flat = re.sub(r"\s+", "", (PRJ / "02_Simulations_and_Calculations/Specs_and_Calcs/init_AC_Mains_Input.m").read_text(encoding="utf-8"))
for q in re.findall(r"AcIn\.\w+\s*=\s*[^;]+;", snippet):
    assert re.sub(r"\s+", "", q).replace("/450;", "/AcIn.V_fs;") in flat, q
body += f"""
<h2 class="new">4. Simulink and Simscape module, with the colour standard</h2>
<p>The model is <code>Models/T01_AC_Mains_Input.slx</code>. The script <code>build_T01_AC_Mains_Input.m</code> builds it from nothing, so you can delete it and make it again.</p>
<h3>4.1 Run it</h3>
<pre>openProject("PowerSupply.prj")         % sets the paths
init_AC_Mains_Input                    % calculates every value
open_system("T01_AC_Mains_Input")      % look at the model
sim("T01_AC_Mains_Input");             % 0.7 s of mains; open the Scope
test_T01_AC_Mains_Input                % all seven tests, about three minutes</pre>
{tab(["File", "Folder in the project"], [["<code>init_AC_Mains_Input.m</code>", "<code>02_Simulations_and_Calculations/Specs_and_Calcs</code>"], ["<code>build_T01_AC_Mains_Input.m</code>", "<code>02_Simulations_and_Calculations/Build_Scripts</code>"], ["<code>T01_AC_Mains_Input.slx</code>", "<code>02_Simulations_and_Calculations/Models</code>"], ["<code>test_T01_AC_Mains_Input.m</code>", "<code>02_Simulations_and_Calculations/Verification</code>"], ["<code>T01_results.json</code>, <code>T01_waves</code>", "<code>02_Simulations_and_Calculations/Results_and_Reports</code>"]], "k")}
<h3>4.2 Colours</h3>
<table class="col"><thead><tr><th>Colour</th><th>Use</th></tr></thead><tbody>{"".join(f'<tr><td style="background:{c}">{n}</td><td>{u}</td></tr>' for c, n, u in COL)}</tbody></table>
<h3 class=wide>4.3 Top level: grid, topic 1, next topics</h3>
""" + fig(pic("top"), "Top level. Topic 1 sits between the grid (left) and the next topics (right). Blue lines are electrical wires, black lines are signals.", True) + "<h3 class=wide>4.4 Inside topic 1</h3>" + fig(pic("t01"), "The six subsystems [N1] to [N6] with the same terminal names as in section 3.", True) + tab(["Port of T01_AC_Mains_Input", "Kind", "Comes from or goes to"], [
    ["<code>L_IN</code>, <code>N_IN</code>, <code>PE</code>", "electrical, left", "<code>UP_Utility_Grid</code>: L, N, PE"],
    ["<code>L_OUT</code>, <code>N_OUT</code>", "electrical, right", "<code>DOWN_T02_Bridge_T03_PFC_T04_Bus</code>: L, N"],
    ["<code>v_ac</code>, <code>V_RMS</code>", "Outport 1, 2", "Scope; <code>V_RMS</code> also to the PFC of the downstream block"],
    ["<code>AC_OK</code>, <code>K1_ON</code>", "Outport 3, 4", "Scope; <code>K1_ON</code> goes back to [N2] inside"],
    ["<code>PFC_EN</code>", "Outport 5", "downstream block, input <code>PFC_EN</code>"],
    ["<code>i_ac</code>", "Outport 6", "Scope"]], "k") + \
    tab(["Node", "Sub-topic", "Subsystem in the model"], [
        ["[N1]", "1.1 Mains voltage, frequency and source impedance", "<code>N1_Mains_Impedance</code>"],
        ["[N2]", "1.2 Fuse, surge protection and inrush current", "<code>N2_Fuse_Surge_Inrush</code>"],
        ["[N3]", "1.3 X and Y capacitors and safe discharge", "<code>N3_X_Capacitor_Discharge</code>"],
        ["[N4]", "1.4 EMI filter, differential and common mode", "<code>N4_EMI_Filter</code>"],
        ["[N5]", "1.5 Mains sensing and zero crossing", "<code>N5_Sensing_Zero_Crossing</code>"],
        ["[N6]", "1.6 Lockout, brownout and dropout", "<code>N6_Lockout_Brownout_Dropout</code>"]], "k") + \
    "<h3>4.5 The power path, [N1] to [N4]</h3>" + fig(pic("n1"), "[N1] Mains impedance. Blocks: Resistor and Inductor (<code>ee_lib</code>).") + fig(pic("n2"), "[N2] Fuse, Varistor, Resistor, SPST Switch as relay K1, two Current Sensors.") + \
    fig(pic("n3"), "[N3] Capacitor C_X2, Resistor R_DIS and a Voltage Sensor.") + fig(pic("n4"), "[N4] Mutual Inductor L3, Inductor L2, X and Y capacitors, damping branch.") + \
    "<h3 class=wide>4.6 The signal path, [N5] and [N6]</h3>" + fig(pic("n5"), "[N5] Voltage Sensor, divider, filter, converter, zero-crossing detector (Relay block) and half-cycle RMS.", True) + fig(pic("n6"), "[N6] Four conditions, one AND gate and the start sequence. The outputs are 0 or 1.", True) + \
    "<h3>4.7 The neighbours</h3>" + fig(pic("up"), "Upstream block. The mains voltage follows a table, so brownout, dropout and unplugging need no change of the model. The one Solver Configuration of the whole network is here.") + \
    fig(pic("down"), "Downstream block, a simple stand-in for topics 2 to 4: bridge, averaged PFC and 400 V bus. It is replaced block by block in the next topics.", True) + \
    tab(["Setting", "Value", "Why"], [
        ["Solver Configuration", "local solver, Backward Euler, <code>SimCtrl.Ts_sim</code> = 3.85 µs", "a quarter of the controller period"],
        ["Model solver", "<code>ode23</code>, largest step 1 ms, relative tolerance 1e-4", "only for the signal blocks"],
        ["Controller sample time", "<code>SimCtrl.Ts_ctrl</code> = 15.38 µs", "65 kHz, the same as topic 3"],
        ["RMS sample time", "<code>AcIn.Ts_rms</code> = 153.8 µs", "10 controller periods"]]) + \
    "<h3>4.8 Initialisation script</h3><p>The most important lines of <code>Specs_and_Calcs/init_AC_Mains_Input.m</code>. The file holds all values, each with unit and origin.</p>" + f"<pre>{escape(snippet)}</pre>"

# ---------------------------------------------------------------- section 5
w = 2 * math.pi * A["f_n"]; Zx2 = 1 / (w * A["C_x2"]); ZL = w * (A["L_dm"] + A["L_lk"]); Zx1 = 1 / (w * A["C_x1"]); IL = A["I_n"] * Zx1 / ZL; Vn = IL * Zx2 / 2
Zy = 1 / (w * 2 * A["C_y"]); Lc = A["L_cm"] * (1 + A["k_cm"]) / 2 + A["L_dm"] / 4; XL = w * Lc
assert abs(20 * math.log10(Vn / 1e-6) - A["dBuV"]) < .3 and abs(20 * math.log10((XL - Zy) / Zy) - A["A_cm"]) < .1
f0 = wave("F"); i2ts = sum((a * a + b * b) / 2 * (t2 - t1) for a, b, t1, t2 in zip(f0["i_ac"], f0["i_ac"][1:], f0["t"], f0["t"][1:]))
Rs = A["R_L"] + A["R_N"]
body += f"""
<h2 class="new">5. Step-by-step calculations, synced to the model</h2>
<h3>5.0 Design specifications</h3>
{tab(["Quantity", "Symbol", "Value", "Origin"], [
 ["Mains voltage", S("V", "in"), "85 to 265 V RMS, 50/60 Hz", "spec"],
 ["Output of topic 1", S("V", "out"), "the same AC voltage minus the drop in the wires and filter", "-"],
 ["400 V bus behind the PFC", S("V", "bus"), "400 V, 820 µF", "spec, module 1.1"],
 ["Power into the bus", S("P", "bus"), f"{V(S_['P_bus'],1)} W (1000 W / 0.96)", "spec"],
 ["Power from the mains at 85 V", S("P", "in"), f"{V(A['P_in'],1)} W, all losses included", "module 1.1"],
 ["Efficiency at 85 V, socket to bus", "η", f"{V(100*S_['P_bus']/A['P_in'],1)} %", "module 1.1"],
 ["PFC switching frequency", S("f", "sw"), "65 kHz", "spec"],
 ["First noise harmonic inside the limits", S("f", "n"), "3 × 65 = 195 kHz (the limits start at 150 kHz)", "CISPR 32"],
 ["Mains lockout", "", "below 75 V or above 275 V", "spec"],
 ["Bus ripple while the PFC runs", "", "±5 V average", "spec"]], "k")}
<p>Topic 1 has no PWM switch, so there is no duty cycle here. It comes in topic 3. The order is: currents, protection, capacitors, filter, sensing, logic.</p>

<h3>5.1 [N1] Mains voltage and source impedance</h3>
<p>The crest of a sine is √2 times its RMS value. The smallest voltage gives the largest current, the largest voltage gives the largest stress.</p>
{calc((S("V", "pk,min"), f"√2 · {S('V','min')}", "1.414 · 85", f"{V(A['V_pk_min'])} V"),
      (S("V", "pk,max"), f"√2 · {S('V','max')}", "1.414 · 265", f"{V(A['V_pk_max'])} V"),
      (S("I", "rms"), f"{S('P','in')} / {S('V','min')}", f"{V(A['P_in'])} / 85", f"{V(A['I_rms'],2)} A"),
      (S("I", "pk"), f"√2 · {S('I','rms')}", f"1.414 · {V(A['I_rms'],2)}", f"{V(A['I_pk'],2)} A"),
      ("T", "1 / <i>f</i>", "1 / 50", "20 ms"))}
<p>IEC 60725 gives a reference value for a normal house connection: 0.24 + j0.15 Ω for the line and 0.16 + j0.10 Ω for the neutral, at 50 Hz.</p>
{calc((S("L", "L"), f"{S('X','L')} / (2π<i>f</i>)", "0.15 / 314.2", "0.477 mH"), (S("L", "N"), f"{S('X','N')} / (2π<i>f</i>)", "0.10 / 314.2", "0.318 mH"),
      (S("Z", "s"), "√(<i>R</i>² + <i>X</i>²)", "√(0.40² + 0.25²)", f"{V(A['Z_s'],3)} Ω"),
      (S("I", "sc"), f"{S('V','max')} / {S('Z','s')}", f"265 / {V(A['Z_s'],3)}", f"{V(A['I_sc'],0)} A"),
      ("Δ" + S("V", "s"), f"{S('I','rms')} · ({S('R','L')} + {S('R','N')})", f"{V(A['I_rms'],2)} · 0.40", f"{V(A['dV_s'],1)} V"))}
<p>Keep the {V(A['dV_s'],1)} V in mind: the voltage at the socket drops by this much when the supply takes full power. Step 5.6 needs it.</p>
{mp("AcIn.R_L", "AcIn.L_L", "AcIn.R_N", "AcIn.L_N", ("AcIn.I_rms", "a result: compare with Scope input 6, <code>i_ac</code>"), ("AcIn.V_pk_max", "used in the next steps: compare with <code>v_x</code>"))}

<h3>5.2 [N2] Fuse, surge and inrush</h3>
<p><b>Fuse.</b> The worst steady current flows just before the brownout trip, with the controller at its power limit of 1200 W.</p>
{calc((S("I", "worst"), f"{S('P','lim')} / {S('V','off')}", "1200 / 75", f"{V(A['I_worst'],0)} A"), ("Use of a 20 A fuse", f"{S('I','worst')} / {S('I','F1')}", "16 / 20", "80 %"))}
<p>Choose 20 A, time-lag, and a voltage rating of at least 300 V AC, because the mains may reach 275 V. A 250 V fuse is not enough. The socket on the case must carry 16 A too: a normal C14 inlet is made for 10 A, so this supply needs a C20 inlet.</p>
<p><b>Inrush.</b> The bus capacitor is empty. The worst moment to plug in is the crest at 265 V.</p>
{calc((S("I", "inr"), f"{S('V','pk,max')} / ({S('R','INR')} + {S('R','L')} + {S('R','N')})", f"{V(A['V_pk_max'])} / 22.4", f"{V(A['I_inr'])} A"),
      (S("E", "inr"), f"½ · {S('C','bus')} · {S('V','pk,max')}²", f"0.5 · 820 µF · {V(A['V_pk_max'])}²", f"{V(A['E_inr'])} J"),
      ("τ", f"{S('R','INR')} · {S('C','bus')}", "22 · 820 µF", f"{V(1e3*A['tau_inr'],0)} ms"),
      ("<i>I</i>²<i>t</i>", f"{S('E','inr')} / {S('R','INR')}", f"{V(A['E_inr'])} / 22", f"{V(A['I2t_inr'],1)} A²s"))}
<p>The resistor must take {V(A['E_inr'],0)} J in one pulse, so use a wire-wound or ceramic pulse type. The fuse must not melt from the inrush: choose a melting value of at least 100 A²s, almost forty times the {V(A['I2t_inr'],1)} A²s.</p>
<p><b>Surge.</b> The test of IEC 61000-4-5 puts 1 kV through 2 Ω between line and neutral, on top of the crest.</p>
{calc((S("I", "RV1"), f"({S('V','surge')} + {S('V','pk,max')} − {S('V','clamp')}) / ({S('R','test')} + {S('R','RV1')})", f"(1000 + {V(A['V_pk_max'],0)} − 700) / 2.2", f"{V(A['I_mov'],0)} A"),
      (S("V", "let"), f"{S('V','clamp')} + {S('R','RV1')} · {S('I','RV1')}", f"700 + 0.2 · {V(A['I_mov'],0)}", f"{V(A['V_let'],0)} V"))}
<p>So {V(A['V_let'],0)} V still pass. The X capacitors must survive this for some microseconds, and the parts behind the bridge need the diode D6 of the next topics (see 6.5).</p>
{mp("AcIn.I_fuse", "AcIn.I2t_fuse", "AcIn.R_fuse", "AcIn.R_inr", "AcIn.R_K1", "AcIn.V_mov", "AcIn.R_mov", "AcIn.C_mov", "Down.C_bus", ("AcIn.I_inr", "a result: compare with Scope input 6, <code>i_ac</code>, in test A"), ("AcIn.I_mov", "a result: compare with <code>i_mov</code> in test F"))}

<h3>5.3 [N3] X and Y capacitors, safe discharge</h3>
<p>All X capacitors are in parallel for the slow discharge.</p>
{calc((S("C", "X"), f"{S('C','X1')} + {S('C','X2')} + {S('C','XD')}", "1.0 + 1.0 + 2.2", f"{V(1e6*A['C_xsum'])} µF"),
      (S("τ", "X"), f"{S('R','DIS')} · {S('C','X')}", "150 kΩ · 4.2 µF", f"{V(A['tau_x'],2)} s"),
      ("<i>v</i>(2 s)", f"{S('V','pk,max')} · e<sup>−2/τ</sup>", f"{V(A['V_pk_max'])} · e<sup>−3.17</sup>", f"{V(A['V_2s'])} V"),
      (S("t", "60 V"), f"τ · ln({S('V','pk,max')} / 60)", f"0.63 · ln(6.25)", f"{V(A['t_60V'],2)} s"),
      (S("P", "DIS"), f"{S('V','max')}² / {S('R','DIS')}", "265² / 150 kΩ", f"{V(A['P_dis'],2)} W"))}
<p>The safety standard for this kind of equipment (IEC 62368-1) wants less than 60 V within 2 s. The resistor burns {V(A['P_dis'],2)} W all the time, so use two or three resistors in series, 1 W together, which also shares the voltage.</p>
<p><b>Y capacitor.</b> Its current flows through the earth wire. If that wire breaks, it flows through the person who touches the case.</p>
{calc((S("I", "earth"), f"2π<i>f</i> · {S('C','Y')} · {S('V','max')}", "377 · 10 nF · 265", f"{V(1e3*A['I_leak'],2)} mA"))}
<p>The usual limit for equipment with an earthed case is 3.5 mA, so there is room for other parts of the supply.</p>
{mp("AcIn.C_x2", "AcIn.C_x1", "AcIn.C_xd", "AcIn.C_y", "AcIn.R_dis", "AcIn.V_x0", ("AcIn.t_60V", "a result: compare with <code>v_x</code> in test E"))}

<h3>5.4 [N4] EMI filter</h3>
<p>The PFC current has a ripple at 65 kHz. Its third harmonic, 195 kHz, is the first one inside the measured band. From module 1.1 it is {V(1e3*A['I_n'],0)} mA RMS. The test network shows 50 Ω on each line.</p>
{calc(("Without filter", f"50 Ω · {S('I','n')}", f"50 · {V(A['I_n'],4)} = {V(50*A['I_n'],2)} V", f"{V(A['dBuV_0'],0)} dBµV"),
      ("Limit at 195 kHz", "66 − 10 · lg(195/150) / lg(500/150)", "66 − 2.2", f"{V(A['dBuV_lim'])} dBµV"))}
<p>The filter must therefore remove more than {V(A['dBuV_0']-A['dBuV_lim'],0)} dB. Two current dividers do this.</p>
{calc((S("X", "CX1"), f"1 / (2π{S('f','n')} · {S('C','X1')})", "1 / (1.225·10⁶ · 1 µF)", f"{V(Zx1,2)} Ω"),
      (S("X", "L"), f"2π{S('f','n')} · ({S('L','2')} + {S('L','stray')})", "1.225·10⁶ · (102.7 + 24) µH", f"{V(ZL,0)} Ω"),
      ("Current through L2", f"{S('I','n')} · {S('X','CX1')} / {S('X','L')}", f"{V(1e3*A['I_n'],0)} mA · {V(Zx1,2)} / {V(ZL,0)}", f"{V(1e3*IL,2)} mA"),
      ("Voltage at one 50 Ω", f"{S('I','L2')} · {S('X','CX2')} / 2", f"{V(1e3*IL,2)} mA · {V(Zx2,2)} / 2", f"{V(1e3*Vn,2)} mV"),
      ("With filter", "20 · lg(<i>V</i> / 1 µV)", f"20 · lg({V(1e6*Vn,0)})", f"{V(A['dBuV'])} dBµV"))}
<p>That is {V(A['dBuV_lim']-A['dBuV'],0)} dB below the limit. <b>Common mode:</b> both windings of L3 work side by side, and the two Y capacitors are in parallel.</p>
{calc((S("X", "Y"), f"1 / (2π{S('f','n')} · 2 · {S('C','Y')})", "1 / (1.225·10⁶ · 20 nF)", f"{V(Zy,1)} Ω"),
      (S("X", "cm"), f"2π{S('f','n')} · ({S('L','cm')} + {S('L','2')}/4)", f"1.225·10⁶ · {V(1e3*Lc,2)} mH", f"{V(XL,0)} Ω"),
      (S("A", "cm"), f"20 · lg(({S('X','cm')} − {S('X','Y')}) / {S('X','Y')})", f"20 · lg({V((XL-Zy)/Zy,1)})", f"{V(A['A_cm'])} dB"),
      (S("f", "res"), f"1 / (2π√(({S('L','2')} + {S('L','stray')}) · ({S('C','X1')} + {S('C','IN')})))", "1 / (2π√(126.7 µH · 1.47 µF))", f"{V(A['f_res']/1e3)} kHz"),
      ("Coupling of L3", f"1 − {S('L','stray')} / (2 · {S('L','cm')})", "1 − 24 µ / 4.4 m", f"{V(A['k_cm'],4)}"))}
<p>The resonance at {V(A['f_res']/1e3)} kHz lies between the mains and the switching frequency. C_XD is more than twice C_X1 and brings R_XD into the circuit there, so the filter does not ring.</p>
{mp("AcIn.L_cm", "AcIn.k_cm", "AcIn.R_cm", "AcIn.L_dm", "AcIn.R_dm", "AcIn.R_xd", "AcIn.f_n", ("AcIn.dBuV", "a result: test G"), ("AcIn.A_cm", "a result: test G"))}

<h3>5.5 [N5] Sensing and zero crossing</h3>
<p>The converter reads ±1.65 V. Full scale is set to ±450 V, above the {V(math.sqrt(2)*A['V_hi'],0)} V crest of the 275 V trip.</p>
{calc((S("K", "div"), "1.65 / 450", "", f"{V(1e3*A['K_div'],3)} mV/V"), ("One step", f"(3.3 / 4096) / {S('K','div')}", f"0.806 mV / {V(1e3*A['K_div'],3)} mV/V", f"{V(A['LSB']/A['K_div'],2)} V"),
      (S("τ", "F"), f"{S('R','F')} · {S('C','F')}", "3.3 kΩ · 10 nF", "33 µs")).replace("<td>=</td><td></td>", "", 1)}
<p>Around zero the signal is noisy, so the detector switches at +5 V and at −5 V. This and the filter make it late:</p>
{calc(("Delay at 85 V", f"asin(5 / {S('V','pk')}) / (2π<i>f</i>) + {S('τ','F')}", f"132 + 33 µs", f"{V(1e6*A['t_zc_85'],0)} µs"), ("Delay at 265 V", "the same with 374.8 V", "42 + 33 µs", f"{V(1e6*A['t_zc_265'],0)} µs"),
      ("Samples per half cycle", "10 ms / 153.8 µs", "", f"{A['N_rms']}")).replace("<td>=</td><td></td>", "", 1)}
<p>{V(1e6*A['t_zc_85'],0)} µs are 3° of the 50 Hz wave. For a relay this does not matter. The RMS value is the root of the mean of 65 squared samples, so it is ready every half cycle.</p>
{mp("AcIn.K_div", "AcIn.V_adc", "AcIn.LSB", "AcIn.tau_f", "AcIn.V_zc", "AcIn.Ts_rms", "AcIn.N_rms", "SimCtrl.Ts_ctrl")}

<h3>5.6 [N6] Lockout, brownout and dropout</h3>
<p><b>Hysteresis.</b> When the supply stops, the current disappears and the voltage at the socket jumps up. If the start level were too near, the supply would start and stop for ever.</p>
{calc(("Jump at the trip", f"{S('I','worst')} · ({S('R','L')} + {S('R','N')})", f"16 · 0.40", f"{V(16*Rs)} V"), ("Gap chosen", f"{S('V','on')} − {S('V','off')}", "82 − 75", "7 V"))}
<p><b>Dropout.</b> Even a healthy sine is below 50 V for a short time around each zero crossing. The timer must be longer than this and shorter than the time the bus can wait.</p>
{calc(("Normal gap at 85 V", f"2 · asin(50 / {S('V','pk,min')}) / (2π<i>f</i>)", f"2 · 24.6° / 360° · 20 ms", f"{V(1e3*A['t_gap'],1)} ms"), ("Timer chosen", "", "", "10 ms"),
      ("Bus reaches 350 V after", f"{S('C','bus')} · (400² − 350²) / (2 · {S('P','bus')})", f"820 µF · 37 500 / {V(2*S_['P_bus'],0)}", f"{V(1e3*A['t_hold'],1)} ms")).replace("<td>=</td><td></td><td>=</td><td></td>", "", 1)}
<p>{V(1e3*A['t_gap'],1)} ms &lt; 10 ms &lt; {V(1e3*A['t_hold'],1)} ms, so the choice is good. The battery path has {V(1e3*A['t_hold']-10,1)} ms left to take over the load.</p>
<p><b>Unplugged.</b> When the PFC is off, the X capacitors keep a slowly falling DC voltage after unplugging. It can stay above 50 V for more than a second, so the 10 ms timer does not see the missing mains. A second timer does: no zero crossing for 20 ms means unplugged.</p>
{mp("AcIn.V_on", "AcIn.V_off", "AcIn.V_hi", "AcIn.V_hi_ok", "AcIn.V_live", "AcIn.t_lost", "AcIn.t_nozc", "AcIn.t_good", "AcIn.t_pfc", ("AcIn.t_hold", "a result: compare with <code>v_bus</code> in test D"))}
<h3>5.7 Hand calculation against the model</h3>
<p>All {NCHK} checks passed. The biggest differences have a reason: the resistor gets less heat than ½<i>CV</i>², because the bus is at {V(r['A']['v_bus_K1'],0)} V and not at 375 V when K1 closes; the varistor takes less current, because the X capacitors take a part.</p>
{tab(["Test", "Quantity", "By hand or limit", "Model", "Unit"], [[c["test"], c["what"][0].upper() + c["what"][1:], ("limit " if not isinstance(c["tol"], (int, float)) else "") + f'{c["hand"]:.4g}', f'{c["model"]:.4g}', c["unit"].replace("uV", "µV").replace("us", "µs")] for c in r["checks"]], "chk")}
"""

# ---------------------------------------------------------------- section 6
a = wave("A"); tk, tr = r["A"]["t_K1"], r["A"]["t_run"]
a["v_K1"] = [i * (A["R_K1"] if k > .5 else A["R_inr"]) for i, k in zip(a["i_ac"], a["K1_ON"])]
t4 = next(t for t, v in zip(a["t"], a["v_bus"]) if v > 399 and t > tr)
b8 = wave("B85"); t0 = b8["t"][0]; b8["t"] = [t - t0 for t in b8["t"]]
xc = [t for t, u, v in zip(b8["t"], b8["v_x"], b8["v_x"][1:]) if u * v < 0]
art1 = art(a, [(["GATE of K1", "K1_ON", "0 / 1"], "K1_ON", 0, 1, 3), (["ENERGY", "v_bus", "0..400 V"], "v_bus", 0, 410, 8), (["STRESS", "voltage on", "K1, V", "+-375"], "v_K1", -375, 375, 7), (["CURRENT", "i_ac, A", "+-20"], "i_ac", -20, 20, 7), (["OUTPUT", "v_ac, V", "+-375"], "v_x", -375, 375, 7), (["EN to PFC", "PFC_EN", "0 / 1"], "PFC_EN", 0, 1, 3)],
           0, .42, [(0, "t0"), (tk, "t1"), (tr, "t2"), (t4, "t3")], env=("v_K1", "i_ac", "v_x"))
vb = b8["v_bus"]
art2 = art(b8, [(["v_ac, V", "+-120"], "v_x", -125, 125, 9), (["half_wave", "0 / 1"], "half_wave", 0, 1, 3), (["i_ac, A", "+-18"], "i_ac", -19.5, 19.5, 9), (["v_bus, V", "ripple", f"{min(vb):.0f}..{max(vb):.0f}"], "v_bus", min(vb), max(vb), 7)],
           0, .02, [(xc[0], "t0"), (xc[1], "t1"), (min(.0199, xc[1] + .01), "t2")] if xc[0] < .005 else [(0, "t0"), (.01, "t1"), (.0197, "t2")])


def P(name, title, panels, x0, x1, xl, ticks, k=1e3, marks=(), ph=92):
    d = wave(name); t = [x * k for x in d["t"]]
    pn = [dict(label=l, unit=u, lo=lo, hi=hi, ticks=tk_, h=h, name_x={"D": .3, "B85": .3}.get(name, 0), series=[(t, d[key], c, n) for key, c, n in ser], limits=lim) for l, u, lo, hi, tk_, h, ser, lim in panels]
    return plot(title, pn, x0, x1, xl, ticks, ph=ph, marks=marks)


pA = P("A", "Start at the crest of 265 V", [("v_x", "V", -420, 420, [-375, 0, 375], 86, [("v_x", RED, "")], []), ("i_ac", "A", -20, 20, [-15, 0, 15], 86, [("i_ac", OCH, "")], []), ("v_bus", "V", 0, 440, [0, 200, 400], 86, [("v_bus", BLUE, "")], []),
       ("logic", "", -.1, 1.25, [0, 1], 60, [("AC_OK", GREEN, "AC_OK"), ("PFC_EN", VIO, "PFC_EN")], [])], 0, 450, "Time (ms)", [0, 100, 200, 300, 400], marks=[(0, "t0"), (tk * 1e3, "t1"), (tr * 1e3, "t2"), (t4 * 1e3, "t3")])
pB = P("B85", "Two mains cycles, 85 V, full load", [("v_ac", "V", -140, 140, [-120, 0, 120], 96, [("v_x", RED, "real voltage"), ("v_ac", TEAL, "measured by [N5]")], []), ("half_wave", "", -.1, 1.25, [0, 1], 44, [("half_wave", GREEN, "")], []), ("i_ac", "A", -21, 21, [-18, 0, 18], 96, [("i_ac", OCH, "")], []), ("v_bus", "V", 390, 410, [395, 400, 405], 80, [("v_bus", BLUE, "")], [])], 940, 980, "Time (ms)", [940, 950, 960, 970, 980])
pC = P("C", "Brownout and too high voltage", [("V_RMS", "V", 0, 320, [0, 100, 200, 300], 120, [("V_RMS", TEAL, "")], [(75, "stop below 75 V", 15), (275, "stop above 275 V")]), ("AC_OK", "", -.1, 1.25, [0, 1], 44, [("AC_OK", GREEN, "")], []), ("PFC_EN", "", -.1, 1.25, [0, 1], 44, [("PFC_EN", VIO, "")], []), ("v_bus", "V", 0, 440, [0, 200, 400], 86, [("v_bus", BLUE, "")], [(350, "the load stops at 350 V", 15)])], 0, 3, "Time (s)", [0, .5, 1, 1.5, 2, 2.5, 3], k=1)
pD = P("D", "Mains missing for 40 ms", [("v_x", "V", -370, 370, [-325, 0, 325], 86, [("v_x", RED, "")], []), ("v_bus", "V", 330, 430, [350, 400], 80, [("v_bus", BLUE, "")], [(350, "the load stops at 350 V", 15)]), ("i_ac", "A", -10, 10, [-6, 0, 6], 80, [("i_ac", OCH, "")], []), ("logic", "", -.1, 1.25, [0, 1], 60, [("AC_OK", GREEN, "AC_OK"), ("PFC_EN", VIO, "PFC_EN")], [])], 680, 1100, "Time (ms)", [700, 800, 900, 1000, 1100])
pE = P("E", "Plug pulled at the crest", [("v_x", "V", -420, 420, [-375, 0, 375], 150, [("v_x", RED, "")], [(60, "60 V, safe to touch", 17)])], 0, 2.3, "Time (s)", [0, .5, 1, 1.5, 2], k=1, marks=[(.02, "plug pulled"), (2.02, "2 s")])
dF = wave("F"); d0 = wave("F0"); tt = [t * 1e6 for t in dF["t"]]
pF = plot("Surge", [dict(label="v_x", unit="V", lo=300, hi=1300, ticks=[400, 700, 1000, 1300], h=130, series=[([t * 1e6 for t in d0["t"]], d0["v_x"], GREY, "without RV1"), (tt, dF["v_x"], RED, "with RV1")]), dict(label="i_RV1", unit="A", lo=-20, hi=330, ticks=[0, 150, 300], h=90, series=[(tt, dF["i_mov"], OCH, "")]), dict(label="v_rect", unit="V", lo=150, hi=500, ticks=[200, 400], h=80, series=[(tt, dF["v_rect"], BLUE, "with D6")])], 80, 300, "Time (µs), the surge starts at 100 µs", [100, 150, 200, 250, 300])
body += f"""
<h2 class="new">6. Waveforms, step by step ("Dummy Standard")</h2>
<p>The character drawings are made from the simulated data, not by hand. Where 50 Hz is too fast for the characters, the two <code>=</code> lines show the highest and lowest value of each mains cycle. All traces of one drawing share the same time axis. In topic 1 the "switch" is the relay K1, so its command takes the place of the gate signal.</p>
<h3>6.1 Switch-on at the crest of 265 V</h3>
{pre(art1)}
{tab(["Interval", "What switches", "What you see, in plain words"], [
 ["t0 → t1<br>0 to " + V(1e3*tk,0) + " ms", "K1 is open, PFC off", f"The bus capacitor is an empty bucket and R_INR is a thin hose. The first gulp is {V(r['A']['i_inr'])} A. Each crest of the mains adds less water, so the current peaks shrink and <code>v_bus</code> climbs in steps. The voltage on K1 shrinks with the current. Meanwhile [N6] counts 200 ms of good mains."],
 ["t1 → t2<br>20 ms", "K1 closes at a zero crossing", f"The thin hose is replaced by a wide pipe. One last pulse of {V(r['A']['i_K1'])} A lifts the bus from {V(r['A']['v_bus_K1'],0)} V to nearly the crest. It is smaller than the first gulp, as it must be. The voltage on K1 is now almost zero."],
 ["t2 → t3<br>" + V(1e3*(t4-tr),0) + " ms", "PFC_EN goes to 1", "The PFC pumps the bus from 375 V up to 400 V. The current becomes a real sine that follows the voltage."],
 ["after t3", "nothing", "Steady state. The load starts when the bus passes 385 V."]], "iv")}
""" + fig(pA, "The same start as a normal plot, 0 to 450 ms.") + f"""
<h3>6.2 One mains cycle at 85 V and full load</h3>
{pre(art2)}
{tab(["Interval", "What happens"], [
 ["t0 → t1<br>positive half", f"The voltage rises and falls like a hill, and the current has the same shape, because the PFC behaves like a resistor. The current crest is {V(gv['v85']['Ipk'])} A. <code>half_wave</code> turns to 1 a little after the real crossing ({V(gv['v85']['t_zc_us'],0)} µs, too short to see here)."],
 ["t1 → t2<br>negative half", "The same with opposite sign. <code>half_wave</code> is 0."],
 ["<code>v_bus</code>", "Two waves in each mains cycle. Around the crest more power comes in than goes out, so the bus rises. Around the zero crossing no power comes in, so it falls."]], "iv")}
""" + fig(pB, f"Two cycles from the model. Mains current {V(gv['v85']['Irms'],2)} A RMS, distortion {V(gv['v85']['THD'])} %. The PFC here is a simple averaged one; its distortion is a subject of topic 3.") + \
    "<h3>6.3 Brownout and too high voltage</h3>" + fig(pC, f"The mains sags slowly to 70 V, comes back, rises to 290 V and comes back. The supply stops at {V(r['C']['v'][1],1)} V and at {V(r['C']['v'][3],1)} V, and starts again 200 ms after the mains is good. Three clean starts, no chattering.") + \
    "<h3>6.4 Mains missing for 40 ms, and unplugging</h3>" + fig(pD, f"230 V, full load. [N6] sees the loss after {V(r['D']['t_seen_ms'])} ms, because the RMS value falls below 75 V before the 10 ms timer ends. The bus reaches 350 V after {V(r['D']['t350_ms'])} ms. The mains comes back while K1 is open, so there is no new current rush.") + \
    fig(pE, f"The plug is pulled at the worst moment with the PFC off. After {V(r['E']['t60'],2)} s less than 60 V are left, after 2 s {V(r['E']['v2'])} V.") + \
    "<h3>6.5 Surge of 1 kV</h3>" + fig(pF, f"Surge on the crest of 265 V. The varistor takes {V(r['F']['i_mov'],0)} A and holds the X capacitors at {V(r['F']['v_x'],0)} V instead of {V(r['F']['v_x_0'],0)} V.") + tab(["Protection fitted", "Voltage behind the bridge"], [
        ["none", f"{V(r['F']['v_rect_1'],0)} V"], ["only RV1", f"{V(r['F']['v_rect_2'],0)} V, still too much for 600 V parts"], ["only D6 (diode from the bridge to the bus)", f"{V(r['F']['v_rect_0'],0)} V, but the X capacitors see {V(r['F']['v_x_0'],0)} V"], ["<b>RV1 and D6</b>", f"<b>{V(r['F']['v_rect'],0)} V</b>"]], "k") + f"""
<p>You need both. The fuse survives the pulse: {V(i2ts,1)} A²s against at least 100 A²s.</p>
<h3>6.6 Healthy or faulty? Look at the Scope</h3>
{tab(["Trace", "Healthy", "Faulty, and the usual reason"], [
 ["<code>i_ac</code> at switch-on", "one peak below 17 A, then smaller peaks", "hundreds of amperes: K1 is closed from the start, or <code>AcIn.R_inr</code> is too small"],
 ["<code>i_ac</code> when K1 closes", "smaller than the first peak", "larger: K1 closes too early, <code>AcIn.t_good</code> is too short for the charging time"],
 ["<code>i_ac</code> at full load", "a smooth sine in step with <code>v_ac</code>", "ringing near 12 kHz: the damping branch R_XD, C_XD is missing"],
 ["<code>AC_OK</code>", "one change per event", "on, off, on, off: the gap between 82 V and 75 V is too small for the wire drop"],
 ["<code>V_RMS</code>", "flat while the mains is steady", "wobbles at 100 Hz: <code>AcIn.N_rms</code> does not cover one half cycle"],
 ["<code>v_x</code> after unplugging", "falls below 60 V in about 1.2 s", "stays high: R_DIS is open, or the capacitance is larger than you think"],
 ["<code>v_bus</code>", "400 V with a small 100 Hz ripple", "stays near 375 V: <code>PFC_EN</code> never came, check <code>AC_OK</code> and <code>K1_ON</code> first"]])}
"""

# ---------------------------------------------------------------- section 7
body += f"""
<h2 class="new">7. Key points and rules of thumb</h2>
<h3>Design rules</h3>
<ol>
<li><b>Lowest voltage sizes the current parts, highest voltage sizes the insulation.</b> Fuse, inlet, relay and chokes are chosen at 75 to 85 V; capacitors, varistor and fuse voltage at 275 V.</li>
<li><b>The relay pulse must be smaller than the first pulse.</b> Wait at least five time constants, here 5 · 18 = 90 ms, before K1 closes. We wait 200 ms, and the PFC stays off until K1 has been closed for 20 ms.</li>
<li><b>Hysteresis larger than the wire drop.</b> 7 V against {V(16*Rs)} V. The margin is small. On a longer cable, open the gap to 10 V.</li>
<li><b>X capacitance costs discharge power.</b> {S("R","DIS")} · {S("C","X")} below 1 s. More capacitance means a smaller resistor and more heat all day long.</li>
<li><b>Y capacitance is limited by safety, not by noise.</b> If you need more common-mode attenuation, make L3 larger, not C_Y.</li>
<li><b>Filter resonance away from everything:</b> above the 40th harmonic of the mains (2 kHz), at least 3 times below 65 kHz, and always damped. Here {V(A['f_res']/1e3)} kHz.</li>
</ol>
<h3>Simscape pitfalls</h3><p>The first four were met while this model was built.</p>
{tab(["Pitfall", "What you see", "Cure"], [
 ["Algebraic loop", "“… block with local solver is not supported in an algebraic loop”: a sensor feeds a product, the product drives a source, the source changes the sensor", "A filter of 10 µs behind the sensor (<code>filter_vr</code>, <code>filter_vb</code>). A real sensor has one anyway."],
 ["Hidden units", "The Varistor block counts its capacitance in nF. With 400 instead of 0.4 the discharge took 1.26 s instead of 1.15 s, a small error that is easy to miss", "Compare every result with a hand value"],
 ["Fuse block", "By default the I²t field is not used", "Set the parameterisation to the I²t form first, then fill the field"],
 ["Capacitor start voltages", "A surge or unplug test starts with a huge false pulse", "Set <code>AcIn.V_x0</code> and <code>Down.V_bus0</code> to the steady values. Ignore the first 50 µs."],
 ["Solver step", "The same model needs different steps", "3.85 µs for 50 Hz runs, 26 ns for the 195 kHz test (200 points per period), 50 ns for the surge"],
 ["Two Solver Configurations", "Error when the next topic is connected", "Only one per connected network. It is in the upstream block."]])}
"""

# ---------------------------------------------------------------- section 8
body += f"""
<h2 class="new">8. Connection guide to topic 2, AC-DC Front-End</h2>
<h3>8.1 Pin to pin</h3>
""" + pre("""
 T01_AC_Mains_Input                          T02_AC_DC_Front_End
 -------------------                          --------------------
 L_OUT   (electrical) o=====================o L        to D1 anode, D3 cathode
 N_OUT   (electrical) o=====================o N        to D2 anode, D4 cathode
 PE      (from grid)  o=====================o PE       to the heatsink, NOT to PGND
                                              RECT+    new, to topic 3
                                              PGND     new, to topic 3 and 4
 V_RMS   (Outport 2)  ---------------------->          passes to topic 3
 AC_OK   (Outport 3)  ---------------------->          passes to topic 3 and the battery path
 PFC_EN  (Outport 5)  ---------------------->          passes to topic 3, EN
""") + f"""
<h3>8.2 Power rail handoff</h3>
{tab(["Item", "Minimum", "Normal", "Maximum", "Check in topic 2"], [
 ["Voltage <code>L_OUT</code> to <code>N_OUT</code>, RMS", "75 V", "230 V", "275 V", "bridge works over the full range"],
 ["Crest of this voltage", f"{V(math.sqrt(2)*75,0)} V", "325 V", f"{V(math.sqrt(2)*275,0)} V", "reverse voltage of D1 to D4"],
 ["Voltage during a surge", "", "", f"{V(r['F']['v_x'],0)} V", "diodes of 1000 V"],
 ["Current, RMS", "", f"{V(1059.9/230,1)} A", f"{V(A['I_rms'],1)} A at 85 V, 16 A at the trip", "bridge current rating and heatsink"],
 ["Ripple current of the PFC, 195 kHz part", "", "", f"{V(1e3*A['I_n'],0)} mA RMS", "C_IN takes most of the 65 kHz ripple"],
 ["Inrush, first pulse", "", "", f"{V(A['I_inr'])} A", "single-pulse rating of the bridge"],
 ["Bus when PFC_EN comes", f"{V(.98*A['V_pk_min'],0)} V", "", "375 V", "close to the crest, already charged through D6"]])}
<h3>8.3 Grounds</h3>
{tab(["Ground", "What it is", "Rule"], [["PE", "earth, metal case, heatsink", "connects only to C_Y1, C_Y2 and the case"], ["PGND", "minus of the bridge and of the bus", "moves with the mains. Never clip an oscilloscope ground to it."], ["AGND", "0 V of the controller", "separated from the mains by the isolated amplifier in [N5]"]], "k")}
<h3>8.4 Control and logic handoff</h3>
{tab(["Signal", "Type", "Sample time", "Meaning", "What the next stage must do"], [
 ["<code>PFC_EN</code>", "double, 0 or 1", "15.38 µs", "EN: mains good, relay closed", "switch only while it is 1; hold the integrator at 0 while it is 0"],
 ["<code>AC_OK</code>", "double, 0 or 1", "15.38 µs", "PGOOD of topic 1", f"0 means: change to the battery within {V(r['D']['t350_ms']-r['D']['t_seen_ms'],0)} ms"],
 ["<code>V_RMS</code>", "double, V", "153.8 µs", "for the feedforward 1/V²", f"limit it to {V(D['V_rms_lo'],0)} V or more before you divide"],
 ["<code>v_ac</code>", "double, V", "15.38 µs", "shape of the current", "use the absolute value behind the bridge"],
 ["Fault", "-", "-", "topic 3 opens its own gate; topic 1 opens K1 by <code>AC_OK</code>", "any trip stops everything"]])}
<h3>8.5 Seven steps without an error</h3>
<ol>
<li>Run <code>init_AC_Mains_Input</code> first. It calls <code>startup_init</code>, so all structs exist.</li>
<li>In a copy of the model, put the new topic 2 block between <code>T01_AC_Mains_Input</code> and the downstream block.</li>
<li>Connect <code>L_OUT</code> → <code>L</code>, <code>N_OUT</code> → <code>N</code>, <code>PE</code> → <code>PE</code>.</li>
<li>Do not add a second Solver Configuration or a second Electrical Reference. The grid block has both.</li>
<li>Remove D1 to D4 and C_IN from the downstream block, because topic 2 brings them.</li>
<li>Keep the solver step <code>SimCtrl.Ts_sim</code> and the sample time <code>SimCtrl.Ts_ctrl</code>. Never type a number.</li>
<li>Run <code>test_T01_AC_Mains_Input</code> again. All {NCHK} checks must still pass.</li>
</ol>

<h2>9. Future improvements</h2>
<h3>Hardware</h3>
{tab(["Upgrade", "Gain", "Price"], [
 ["Discharge chip instead of R_DIS", f"saves the {V(A['P_dis'],2)} W; it connects the resistor only when the AC disappears", "one more part between line and neutral, must be a certified type"],
 ["Bypass diode D6 in the real PFC module", "keeps inrush and surge out of the PFC choke and diode. The approved module 1.1 does not have it yet. <b>Recommended.</b>", "one 600 V diode with a high pulse rating"],
 ["Triac or MOSFET switch instead of the relay", "no contact wear, closes exactly at zero", "about 1 V · 13 A = 13 W with a triac"],
 ["Gas arrester from the Y point to earth", "protection against surges from line to earth, which this guide does not cover", "must be combined with varistors"],
 ["Active EMI filter", "smaller L3 and L2", "needs its own supply and a stability check"],
 ["Totem-pole PFC with GaN or SiC", "removes most of the 21 W that the bridge loses at 85 V", "topic 2 becomes a synchronous leg; the sign of <code>v_ac</code> must then be exact"]])}
<h3>Control and simulation</h3>
{tab(["Upgrade", "Gain"], [
 ["Phase-locked loop instead of the comparator", "zero crossing without the delay of 75 to 165 µs, also on a distorted mains"],
 ["Saturating model of L2 and L3", "the chokes here are linear; during a surge real cores saturate and let more through"],
 ["Temperature of R_INR and RV1", "shows how often you may switch on in one minute"],
 ["Automatic fault runs", "the tables <code>Grid.V_vec</code> and <code>Grid.plug</code> already allow it; add a list of 100 sags with random angle"],
 ["Real-time test", "[N5] and [N6] already use fixed sample times, so they can be turned into controller code"]], "k")}
<h3>What this guide does not prove</h3>
<ul><li>No part has a type number yet. The varistor and relay data are assumed.</li><li>Surge is tested between line and neutral only, not to earth.</li><li>The EMI result covers 195 kHz. Real layouts add noise up to 30 MHz, which only a measurement shows.</li><li>Nothing was measured on hardware.</li></ul>
"""

# ---------------------------------------------------------------- output
CSS = (HERE / "guide.css").read_text(encoding="utf-8") + """
pre.art { white-space: pre; line-height: 1.2; background: #fbfcfe; } @media screen { pre.art { overflow-x: auto; } }
@page wide { size: A4 landscape; } @media print { .wide { page: wide; } figure.wide { margin: 0 0 3mm; } figure.wide svg { max-height: 152mm; } }
.map { break-inside: avoid; border-left: 4px solid #267a3e; background: #f0f8f1; padding: 2mm 3mm; margin: 0 0 4mm; font-size: 9pt; } .map > div { margin-top: .8mm; break-inside: avoid; padding-left: 5mm; text-indent: -5mm; } .map code { font-size: 8.4pt; background: #e2f0e4; }
table.io th { display: none; } table.io td:first-child { width: 27mm; font-weight: 600; color: #143f78; } table.iv td:first-child { width: 32mm; font-weight: 600; } table.col { width: auto; } table.col td:first-child { font-weight: 600; width: 26mm; } table.chk { font-size: 8.7pt; line-height: 1.3; } table.chk td, table.chk th { padding: .55mm 2mm; } table.chk td:nth-child(n+3):nth-child(-n+4) { text-align: right; }
table.calc td:first-child { white-space: nowrap; } figure svg { max-height: 205mm; }
"""
html = f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Topic 1: AC Mains Input</title><style>{CSS}</style></head><body>{body}</body></html>"""
long = [len(x) for m in re.findall(r'<pre class="art"[^>]*>(.*?)</pre>', html, re.S) for x in m.replace("&gt;", ">").replace("&lt;", "<").splitlines()]
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE.parent      # a folder as argument = test print
(OUT / "HTML").mkdir(exist_ok=True); (OUT / "PDF").mkdir(exist_ok=True)
out = OUT / f"HTML/{NAME}.html"; out.write_text(html, encoding="utf-8", newline="\n")
pdf = OUT / f"PDF/{NAME}.pdf"
with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
    new = Path(tmp) / "x.pdf"
    subprocess.run([str(EDGE), "--headless=new", "--disable-gpu", f"--user-data-dir={tmp}/u", "--no-pdf-header-footer", f"--print-to-pdf={new}", out.as_uri()], check=True, timeout=90, capture_output=True)
    pdf.write_bytes(new.read_bytes())
print("built", out.name, len(html) // 1024, "KB;", pdf.name, pdf.stat().st_size // 1024, "KB; longest drawing line", max(long), "; mapped", len(USED), "variables; surge I2t", round(i2ts, 2))
