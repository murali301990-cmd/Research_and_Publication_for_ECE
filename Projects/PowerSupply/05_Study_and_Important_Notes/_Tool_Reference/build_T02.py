"""Builds the guide of topic 2, AC-DC Front-End (HTML and PDF), in the nine-section blueprint. The page tools are in guide_kit.py.

Numbers:   T02/model_values.json (workspace after init_AC_DC_Front_End.m) and T02_results.json (test_T02_AC_DC_Front_End.m)
Mappings and masks: T02/model_settings.json and model_masks.json, read from the finished model.     Run:  python -X utf8 build_T02.py
"""
import math, re
from html import escape
import guide_kit as gk, equation_tex as et
from guide_kit import V, S, tab, calc, fig, pic, mp, masktab, graph, points, look, PRJ
import circuits_T02 as cir, flow_T01, flow_T02 as flow, block_kit as bk, blocks_T02 as blk

K = gk.setup("T02", "T02_AC_DC_Front_End", {"A": "ms", "B": "ms", "C": "ms", "D1": "n", "E": "ms", "E2": "°", "F": "ms", "G": "ms"})
r, PT = K.r, K.PT
F, A, D, Sp, C_, B_ = (K.val[k] for k in ("Fe", "AcIn", "Down", "Specs", "SimCtrl", "Boost"))
NCHK = len(r["checks"]); bv, cs, cr = r["B"], r["C"]["stiff"], r["C"]["real"]
io = lambda a, b, c: tab(["", ""], [["Input", a], ["Core function", b], ["Output", c]], "io")
w0 = 2 * math.pi * 50; bad = r["C"]["bad"]; Imax = max(F["IEC"][n - 2] for n in (3,))
I265, V1, Vc = 1057.4 / 265, F["V_min"], F["V_c"]
bad5 = 10 * round(cr['PF'] * 230 * cr['I_rms'] * min(F['IEC'][n - 2] / r['C']['h'][n - 1] for n in range(2, 41)) / 10); assert bad5 == 380

# ---------------------------------------------------------------- page 1 and section 1
body = f"""
<h1>Topic 2: AC-DC Front-End</h1>
<p class="sub">Study guide in nine sections, for the complete power supply. Revision A.</p>
<div class="box"><p>This topic turns the alternating voltage of topic 1 into a voltage with one sign, so that the PFC stage can work with it. The supply uses a <b>diode bridge</b>. The guide compares it with every other rectifier you can meet, in the same place of the same circuit, and shows why a big capacitor behind the bridge is not allowed at this power.</p></div>
{tab(["Question", "Answer of this guide"], [
 ["Input", "The filtered mains from topic 1, <code>L_OUT</code> and <code>N_OUT</code>, 75 to 275 V RMS"],
 ["Output", f"<code>RECT+</code> against <code>PGND</code>, humps from 0 to {V(A['V_pk_max'],0)} V, 100 per second"],
 ["Rectifier used", "Diode bridge D1 to D4 with the film capacitor C_IN of 0.47 µF"],
 ["Heat in the bridge", f"{V(bv['v85']['loss'])} W at 85 V, {V(bv['v265']['loss'])} W at 265 V, both at full load"],
 ["Reverse voltage of a diode", f"{V(bv['v265']['V_R'],0)} V at 265 V RMS"],
 ["820 µF instead of a PFC", f"power factor {V(cr['PF'],2)}, peak current {V(cr['I_pk'],0)} A, harmonics {', '.join(map(str, bad[:-1]))} and {bad[-1]} above the limit"],
 ["With the PFC", f"power factor {V(r['D']['PF'],3)}, all harmonics below {math.ceil(100*r['D']['share'])} % of their limit"],
 ["Upgrade: active bridge", f"{V(r['F']['v85']['loss'])} W instead of {V(bv['v85']['loss'])} W at 85 V"],
 ["Proof", f"Simscape model <code>T02_AC_DC_Front_End.slx</code>, 7 tests, {NCHK} of {NCHK} checks passed"],
 ["Every block as an equation", "Annex A, with one MATLAB function for each module, compared with the model at every step"]], "k")}
<div class="box warn"><p><b>Danger.</b> Behind the bridge nothing is isolated. <code>PGND</code> looks like a ground, but in every half cycle it is connected through a diode to the live wire. Never clip an oscilloscope ground to it, and never touch it. Use the simulation freely; before any hardware test you need an isolation transformer, a differential probe and an experienced person beside you.</p></div>
<div class="box ask"><p><b>Assumed values.</b> The diode curve is that of the bridge chosen in module 1.1. The thyristors, the MOSFETs, the thermal resistance and the stray capacitance to the heatsink are typical values, not data of a chosen part. They are marked "assumed" in <code>init_AC_DC_Front_End.m</code>.</p></div>

<h2 class="new">1. System-level flowchart</h2>
<h3>1.1 Where topic 2 sits in the complete power supply</h3>
""" + fig(flow_T01.f11(A, {**D, "C_in": F["C_in"]}, Sp, 2).svg(), "The complete supply, 13 topics with their main values. The thick frame is the topic of this guide.") + """
<p>Topic 2 is a short bridge between two worlds: on its left everything alternates, on its right everything has one sign. It has no controller of its own. The signals <code>V_RMS</code> and <code>PFC_EN</code> of topic 1 pass by and go directly to topic 3.</p>
<h3>1.2 Inside topic 2</h3>
<p>The six numbers in square brackets are the names used in the circuits of section 3 and in the subsystems of section 4.</p>
""" + fig(flow.f22(F, A, r).svg(), "Inside topic 2. Five rectifiers fit between the same four terminals. <code>Fe.mode</code> closes the links of one of them.") + """
<h3>1.3 Which rectifier for which job</h3>
""" + fig(flow.f23(F, A).svg(), "Decisions from top to bottom. This supply ends at the diode bridge, and then needs a PFC.") + """
<h3>1.4 One half cycle, step by step</h3>
""" + fig(flow.f24(F, A).svg(), "Who conducts in a half cycle. In every bridge two parts are always in series with the current.")

# ---------------------------------------------------------------- section 2
body += f"""
<h2 class="new">2. Sub-topic details</h2>
<h3>2.0 Why this stage is needed</h3>
<p>The PFC stage of topic 3 is a boost converter with one switch and one diode. It can only work with a voltage that never changes its sign. The mains changes its sign 100 times per second.</p>
{tab(["Direction", "Without topic 2", "With topic 2"], [
 ["Mains → PFC", "In every second half cycle the voltage has the wrong sign. The body diode of the switch would short the mains through the choke.", f"Always plus on RECT+, 0 to {V(A['V_pk_max'],0)} V"],
 ["PFC → mains", "The switching ripple of 65 kHz flows back into the filter of topic 1.", "C_IN of 0.47 µF closes the ripple loop right behind the bridge"],
 ["Bus → mains", "At the zero crossing the bus would discharge back into the grid.", "The diodes block in this direction"]])}
<h3>2.1 [N1] Half-wave and full-wave rectifiers</h3>
{io("<code>L_A</code>, <code>N_A</code>", "One diode (<b>D11</b>) lets only the positive half through: this is the half-wave rectifier. Two diodes (<b>D12</b>, <b>D13</b>) and a transformer with a centre tap (<b>T11</b>) use both halves. Each half of the winding works in its own half cycle.", "<code>RECT_A</code> against <code>PGND</code>, with 50 or 100 humps per second")}
<h3>2.2 [N2] Bridge rectifier</h3>
{io("<code>L_A</code>, <code>N_A</code>", "Four diodes work like a sorting machine. The upper two, <b>D1</b> and <b>D2</b>, connect RECT+ to the wire that is higher at this moment. The lower two, <b>D3</b> and <b>D4</b>, connect PGND to the wire that is lower. The current always passes two diodes, and both cost voltage.", "<code>RECT_A</code> against <code>PGND</code>, 100 humps per second")}
<h3>2.3 [N3] Capacitor filter</h3>
{io("<code>RECT_A</code>, <code>PGND</code>", "A capacitor behind a rectifier is a bucket: filled near the crest, emptied by the load in between. <b>C_IN</b> is a small cup, only for the fast ripple of the PFC, so the humps stay visible. <b>C_F</b> is the big bucket of a simple power supply. Link <b>J10</b> connects it for test C only.", "<code>RECT+</code>, <code>PGND</code>, and the measured voltage <code>v_rect</code>")}
<h3>2.4 [N4] Power factor and harmonics</h3>
{io("<code>L</code>, <code>N</code> from topic 1", "Measures how well the supply uses the mains. The <b>power factor</b> is the real power divided by volts times amperes; 1 is perfect. The <b>THD</b> tells how much of the current is not a clean 50 Hz sine. In the model [N4] is the first block, because the meter must see the current before the rectifier.", "<code>PF</code>, <code>THD</code> in percent, and the unchanged wires <code>L_A</code>, <code>N_A</code>")}
<h3>2.5 [N5] Controlled rectifier with thyristors</h3>
{io("<code>L_A</code>, <code>N_A</code>, <code>v_ac</code>, <code>AC_OK</code>", "A thyristor is a diode with a start button. It blocks until its gate gets a pulse, and then it conducts until the current is gone. The later the pulse, the smaller the average voltage. The delay after the zero crossing is the <b>firing angle α</b>, 0 to 180 degrees.", "<code>RECT_A</code> with an average value that you can set")}
<h3>2.6 [N6] Active bridge with MOSFETs</h3>
{io("<code>L_A</code>, <code>N_A</code>, <code>v_ac</code>, <code>AC_OK</code>", "Four MOSFETs sit where the diodes were. Their body diodes already form a bridge, so it works even without gate signals. When the channel is switched on, the current takes the easy way through the channel, and the drop falls from about 0.9 V to some tenths of a volt.", "The same voltage as the diode bridge, with about half of the heat")}
"""

# ---------------------------------------------------------------- section 3
cir.check()                                             # connections of the drawings = connections of the model
c31, c32, c33, c34, c35, c36, c37 = [f().svg() for f in (cir.c31, cir.c32, cir.c33, cir.c34, cir.c35, cir.c36, cir.c37)]
for svg, rows in ((c32, [("Vf", 1, "0.66 V"), ("Rf", 1e3, "16.7 mΩ")]), (c33, [("C_in", 1e6, "0.47 µF"), ("C_F", 1e6, "820 µF")]), (c34, [("N_m", 1, "200 per cycle")]), (c35, [("t_end", 1e3, "9.95 ms"), ("V_T", 1, "1.0 V"), ("R_T", 1e3, "15 mΩ")]), (c36, [("V_g_on", 1, "20 V"), ("V_g_off", 1, "15 V"), ("R_sr", 1e3, "32 mΩ")])):
    for n, k, t in rows: assert t in svg and abs(F[n] * k / float(t.split()[0]) - 1) < 4e-3, (n, F[n], t)
body += """
<h2 class="new">3. Sub-topic circuits, linked to the complete supply</h2>
<p>Symbols after IEEE Std 315 (parts) and IEEE Std 91 (logic). The left terminals of each circuit are the right terminals of the one before. Orange arrows show the current while L is positive. The voltmeters across single diodes, which the model uses for its graphs, are not drawn.</p>
""" + fig(cir.c30().svg(), "Key to the symbols.").replace("<figure>", "<figure class=key>") + """
<p><b>Wire colours:</b> <span style="color:#8a4b14"><b>brown</b></span> line L, <span style="color:#1f5fae"><b>blue</b></span> neutral N, <span style="color:#267a3e"><b>green</b></span> protective earth PE, <span style="color:#c05a00"><b>orange</b></span> rectified voltage, <span style="color:#3f4a57"><b>grey</b></span> PGND, <span style="color:#b3261e"><b>red</b></span> 400 V bus, <span style="color:#0b7a75"><b>blue-green</b></span> signals.</p>
<p><b>Links J1 to J9.</b> In hardware you build one rectifier only. In the model all of them exist, and links connect one at a time. The links of the diode bridge are drawn closed, because it is the rectifier of this supply.</p>
<h3>3.1 [N1] Half-wave and full-wave rectifier</h3>
""" + fig(c31, "[N1] Mode 1 closes J1 and J2, mode 2 closes J3. The dots mark the winding starts of T11.") + "<h3>3.2 [N2] Diode bridge</h3>" + \
    fig(c32, "[N2] L positive: the current enters through D1 and returns through D4. N positive: D2 and D3.") + "<h3>3.3 [N3] Capacitor filter</h3>" + \
    fig(c33, "[N3] C_HS is not a part you buy. It is the capacitance between the diode chips and the earthed heatsink.") + "<h3>3.4 [N4] Meter for power factor and harmonics</h3>" + \
    fig(c34, "[N4] Voltage and current are sampled 200 times per cycle. All mean values cover exactly one cycle.") + "<h3>3.5 [N5] Thyristor bridge with firing control</h3>" + \
    fig(c35, "[N5] Terminals with the same name are connected: G11 on the right goes to the gate of Q11. The small circle means \"inverted\".") + "<h3>3.6 [N6] Active bridge with gate control</h3>" + \
    fig(c36, "[N6] One driver switches Q21 and Q24, the other Q22 and Q23. Between −15 V and +15 V both are off, and the body diodes carry the small current.") + """
<h3 class=wide>3.7 All six together, with both neighbours</h3>
""" + fig(c37, "Topic 2 between topic 1 and topics 3 and 4. All five rectifiers share the same four terminals.", True)

# ---------------------------------------------------------------- section 4
COL = [("#ff9f87", "Red", "Subsystems and sources of high power"), ("#ffcc8c", "Orange", "Parts of the power path: diodes, thyristors, MOSFETs, transformer, capacitors, links"), ("#b0d5ff", "Blue", "Voltage and current sensors, sampling, mean values, square roots"),
       ("#bde8b7", "Green", "Calculation: products, sums, gains, filters, firing angle"), ("#ffe97a", "Yellow", "Gate and link drivers"), ("#adf0f0", "Cyan", "PS-Simulink and Simulink-PS converters"), ("#d6dae3", "Grey", "Logic, limits, mode constants, Scope, logging")]
snippet = """init_AC_Mains_Input                                    % topic 1 first: AcIn, Grid, Down

Fe.mode   = 3;                                         % 1 half, 2 centre tap, 3 bridge, 4 thyristor, 5 MOSFET
Fe.Vf = Boost.Vf_br;   Fe.Rf = Boost.Rf_br;            % [N2] V, ohm: 0.66 V + 16.7 mohm at 125 C
Fe.C_in   = Boost.C_in;                                % [N3] F, 0.47 uF film
Fe.use_CF = 0;                                         %      1 connects the filter capacitor C_F
Fe.N_m    = 200;                                       % [N4] samples in one mains cycle
Fe.V_T    = 1.0;   Fe.R_T = 0.015;                     % [N5] V, ohm    (assumed)
Fe.a_deg  = [90 90];                                   %      degrees, firing angle table
Fe.t_end  = 9.95e-3;                                   %      s
Fe.Rds_25 = 22e-3;   Fe.k_hot = 1.45;                  % [N6] ohm       (assumed)
Fe.V_g_on = 20;      Fe.V_g_off = 15;                  %      V"""
flat = re.sub(r"\s+", "", (PRJ / "02_Simulations_and_Calculations/Specs_and_Calcs/init_AC_DC_Front_End.m").read_text(encoding="utf-8"))
for q in re.findall(r"Fe\.\w+\s*=\s*[^;]+;", snippet): assert re.sub(r"\s+", "", q) in flat, q
d2 = "02_Simulations_and_Calculations/"
body += f"""
<h2 class="new">4. Simulink and Simscape module, with the colour standard</h2>
<p>The model is <code>Models/T02_AC_DC_Front_End.slx</code>. The script <code>build_T02_AC_DC_Front_End.m</code> builds it from nothing. It copies the finished topic 1 as the upstream stage, so topic 2 is tested behind the real fuse, relay and EMI filter.</p>
<h3>4.1 Run it</h3>
<pre>openProject("PowerSupply.prj")         % sets the paths
init_AC_DC_Front_End                   % calculates every value, topic 1 included
open_system("T02_AC_DC_Front_End")     % look at the model
sim("T02_AC_DC_Front_End");            % 0.7 s of mains; open the Scope
Fe.mode = 5;                           % now the active bridge: change the mode and run again
test_T02_AC_DC_Front_End               % all seven tests, takes some minutes
plot_T02_waveforms                     % the graphs of section 6, in MATLAB windows</pre>
{tab(["File", "Folder in the project"], [["<code>init_AC_DC_Front_End.m</code>", f"<code>{d2}Specs_and_Calcs</code>"], ["<code>build_T02_AC_DC_Front_End.m</code>,<br><code>model_kit.m</code>", f"<code>{d2}Build_Scripts</code>"], ["<code>T02_AC_DC_Front_End.slx</code>", f"<code>{d2}Models</code>"], ["<code>test_T02_AC_DC_Front_End.m</code>,<br><code>plot_T02_waveforms.m</code>", f"<code>{d2}Verification</code>"], ["<code>T02_results.json</code>,<br><code>T02_waves</code>, <code>T02_figures</code>", f"<code>{d2}Results_and_Reports</code>"]], "k")}
<h3>4.2 Colours</h3>
<table class="col"><thead><tr><th>Colour</th><th>Use</th></tr></thead><tbody>{"".join(f'<tr><td style="background:{c}">{n}</td><td>{u}</td></tr>' for c, n, u in COL)}</tbody></table>
<h3 class=wide>4.3 Top level: grid, topic 1, topic 2, next topics</h3>
""" + fig(pic("top"), "Top level. Blue lines are electrical wires, black lines are signals.", True) + "<h3 class=wide>4.4 Inside topic 2</h3>" + fig(pic("t02"), "The six subsystems with the same terminal names as in section 3. The four rectifier blocks share the wires L_A, N_A, RECT_A and PGND.", True) + tab(["Port of T02_AC_DC_Front_End", "Kind", "Comes from or goes to"], [
    ["<code>L</code>, <code>N</code>, <code>PE</code>", "electrical, left", "<code>T01_AC_Mains_Input</code>: L_OUT, N_OUT; <code>UP_Utility_Grid</code>: PE"],
    ["<code>RECT</code>, <code>PGND</code>", "electrical, right", "<code>DOWN_T03_PFC_T04_Bus</code>: RECT, PGND"],
    ["<code>v_ac</code>, <code>AC_OK</code>", "Inport 1, 2", "<code>T01_AC_Mains_Input</code>, used by [N5] and [N6] only"],
    ["<code>v_rect</code>, <code>PF</code>, <code>THD</code>", "Outport 1, 2, 3", "Scope"]], "k") + \
    tab(["Node", "Sub-topic", "Subsystem in the model"], [
        ["[N1]", "2.1 Half-wave and full-wave rectifiers", "<code>N1_Half_and_Full_Wave</code>"], ["[N2]", "2.2 Bridge rectifier", "<code>N2_Diode_Bridge</code>"], ["[N3]", "2.3 Rectifier with a capacitor filter", "<code>N3_Capacitor_Filter</code>"],
        ["[N4]", "2.4 Power factor and harmonics", "<code>N4_Power_Factor_Harmonics</code>"], ["[N5]", "2.5 Controlled rectifier with thyristors", "<code>N5_Thyristor_Bridge</code>"], ["[N6]", "2.6 Active bridge with MOSFETs", "<code>N6_Active_Bridge</code>"]], "k") + \
    """<h3>4.5 The masks: one table of values for each module</h3>
<p>Each subsystem has a mask that holds all its values. The blocks inside use only the names of the mask. The chain is always the same:</p>
<pre>Fe.Vf = 0.66   →   mask of N2, field Vf = Fe.Vf   →   blocks D1 to D4, Forward voltage = Vf</pre>
<table class="k"><tbody><tr><td>See the values</td><td>Double-click the subsystem.</td></tr><tr><td>Look inside</td><td>Click the small arrow at the lower left corner of the block, or press Ctrl+U.</td></tr>
<tr><td>See or edit the mask</td><td>Right-click → <b>Mask</b> → <b>Edit Mask</b>, or press Ctrl+M. The columns Type, Prompt and Name are the same as in the tables below.</td></tr>
<tr><td>Change a value</td><td>Change it in <code>init_AC_DC_Front_End.m</code> and run the script. Mask, block and calculation then stay equal.</td></tr></tbody></table>
<p><b>Two tables and the numbered steps for every module.</b> The first table is the mask. The second, <b>Build</b>, has one line for each field you fill: where the block is in the Library Browser, what to write, the number, and how this number is made. Below them comes the <b>calculation, step by step</b>: one step for each block, in the order of the circuit.</p>
<ul><li><b>Why:</b> the reason for the block, and what would go wrong without it.</li><li><b>How:</b> where it is connected and what it does with its inputs.</li><li><b>Calculation:</b> first how the value of the part was found. Then the rule of the block at one moment: with names, with real numbers, and the result. The sign ✓ with "model" shows the number that the simulation gives at the same moment.</li></ul>
<p>Most checks use the moment 45° after the zero crossing, because √2 · sin 45° = 1: the momentary value is then nearly the same number as the RMS value. The thyristor bridge is checked at 135°, because it conducts only after 90°. A slope is taken from the model: the value 0.1 ms later minus the value 0.1 ms earlier, divided by 0.2 ms. Inside a masked module write the short name, for example <code>Rf</code>; in a new model without a mask write <code>Fe.Rf</code>.</p>
<h3>4.6 The rectifiers without control, [N1] and [N2]</h3>""" + \
    fig(pic("n1"), "[N1] Two Ideal Transformer blocks with a common primary make T11. The dark blocks at the left close the links.") + masktab("N1_Half_and_Full_Wave") + blk.step("N1_Half_and_Full_Wave") + \
    fig(pic("n2"), "[N2] Four Diode blocks (<code>ee_lib</code>), with a current and a voltage sensor on D1.") + masktab("N2_Diode_Bridge") + blk.step("N2_Diode_Bridge") + \
    "<h3>4.7 The filter and the meter, [N3] and [N4]</h3>" + fig(pic("n3"), "[N3] C_IN is always connected, C_F only through J10.") + masktab("N3_Capacitor_Filter") + blk.step("N3_Capacitor_Filter") + \
    "<h3 class=wide>4.8 [N4] as a calculation</h3>" + fig(pic("n4"), "[N4] Upper half: power, RMS values and power factor. Lower half: the 50 Hz part of the current, found with a sine and a cosine, and the THD.", True) + masktab("N4_Power_Factor_Harmonics") + blk.step("N4_Power_Factor_Harmonics") + \
    "<h3>4.9 The controlled bridges, [N5] and [N6]</h3>" + fig(pic("n5"), "[N5] Top: Thyristor (Piecewise Linear) blocks and diodes. Bottom: the firing control.") + masktab("N5_Thyristor_Bridge") + blk.step("N5_Thyristor_Bridge") + \
    fig(pic("n6"), "[N6] MOSFET (Ideal, Switching) blocks with their body diodes. Bottom: the gate control.").replace("<figure>", "<figure class=low>") + masktab("N6_Active_Bridge") + blk.step("N6_Active_Bridge") + \
    "<h3 class=wide>4.10 The neighbours</h3>" + fig(pic("down"), "Downstream block, a stand-in for topics 3 and 4. It has three loads: the averaged PFC with the 400 V bus, a test resistor, and a converter with constant power for test C.", True) + masktab("DOWN_T03_PFC_T04_Bus") + blk.step("DOWN_T03_PFC_T04_Bus") + \
    "<p>The upstream blocks <code>UP_Utility_Grid</code> and <code>T01_AC_Mains_Input</code> are those of topic 1. Their masks are in the guide of topic 1.</p>" + \
    tab(["Setting", "Value", "Why"], [
        ["Solver Configuration", f"local solver, Backward Euler, <code>SimCtrl.Ts_sim</code> = {V(1e6*C_['Ts_sim'],2)} µs", "half of the controller period; 2600 steps in one mains cycle"],
        ["Model solver", "<code>ode23</code>, largest step 1 ms, relative tolerance 1e-4", "only for the signal blocks"],
        ["Controller sample time", "<code>SimCtrl.Ts_ctrl</code> = 15.38 µs", "65 kHz, the same as topics 1 and 3"],
        ["Meter sample time", f"<code>Fe.Ts_m</code> = {V(1e6*F['Ts_m'],0)} µs", "200 samples in one cycle, good for harmonics up to about 40"]]) + \
    "<h3>4.11 Initialisation script</h3><p>The most important lines of <code>Specs_and_Calcs/init_AC_DC_Front_End.m</code>. The file holds all values, each with unit and origin.</p>" + f"<pre>{escape(snippet)}</pre>"

NBLK = bk.complete()                                                      # every block of the seven modules has a step or a line in a table

# ---------------------------------------------------------------- section 5
s = A["V_pk_max"] * w0
th1 = math.radians(F["th1"]); t1 = (90 + F["th1"]) / 360 * 20
assert abs(.5 * F["C_F"] * (Vc**2 - V1**2) - Sp["P_bus"] * t1 / 1e3) < .02
body += f"""
<h2 class="new">5. Step-by-step calculations, synced to the model</h2>
<h3>5.0 Design specifications</h3>
{tab(["Quantity", "Symbol", "Value", "Origin"], [
 ["Mains voltage", S("V", "in"), "85 to 265 V RMS, 50/60 Hz", "spec"], ["Comparison voltage", S("V", "nom"), "230 V RMS", "choice"], ["Test load of the comparison", S("R", "TEST"), "100 Ω", "choice"],
 ["Mains current at 85 V", S("I", "rms"), f"{V(A['I_rms'],2)} A, crest {V(A['I_pk'],1)} A", "topic 1"], ["Mains current before the trip", S("I", "worst"), f"{V(A['I_worst'],0)} A", "topic 1"],
 ["Power into the 400 V bus", S("P", "bus"), f"{V(Sp['P_bus'],1)} W", "spec"], ["Diode in conduction", f"{S('V','F')}, {S('R','F')}", f"{F['Vf']} V + {V(1e3*F['Rf'])} mΩ at 125 °C", "module 1.1"],
 ["Highest heatsink temperature", S("T", "hs"), "80 °C", "choice"], ["Air inside the case", S("T", "air"), "50 °C", "assumed"], ["Harmonic limits", "", "IEC 61000-3-2, class A", "standard"]], "k")}
<p>There is no duty cycle in this topic. The order is: average and RMS values, bridge stress and heat, capacitor filter, power factor, thyristors, MOSFETs.</p>

<h3>5.1 [N1] Half wave and full wave: average, RMS and ripple</h3>
<p>The <b>average</b> is what a DC motor or a battery feels. The <b>RMS value</b> is what a heater feels. The <b>ripple factor</b> compares the alternating rest with the average: 0 is pure DC.</p>
{calc((S("V", "m"), f"√2 · {S('V','nom')}", "1.414 · 230", f"{V(F['V_m'])} V"),
      ("Half wave: " + S("V", "avg"), f"{S('V','m')} / π", f"{V(F['V_m'])} / 3.142", f"{V(F['V_hw'])} V"), (S("V", "rms"), f"{S('V','m')} / 2", f"{V(F['V_m'])} / 2", f"{V(F['V_hw_rms'])} V"),
      ("Ripple factor", f"√(({S('V','rms')} / {S('V','avg')})² − 1)", f"√(({V(F['V_hw_rms'])} / {V(F['V_hw'])})² − 1)", V(F['r_hw'], 2)),
      ("Full wave: " + S("V", "avg"), f"2 · {S('V','m')} / π", f"2 · {V(F['V_m'])} / 3.142", f"{V(F['V_fw'])} V"), (S("V", "rms"), f"{S('V','m')} / √2", f"{V(F['V_m'])} / 1.414", f"{V(F['V_fw_rms'])} V"),
      ("Ripple factor", f"√(({S('V','rms')} / {S('V','avg')})² − 1)", f"√((230 / {V(F['V_fw'])})² − 1)", V(F['r_fw'], 2)))}
<p>Two halves instead of one double the average and reduce the ripple factor from {V(F['r_hw'],2)} to {V(F['r_fw'],2)}. The centre tap has a price: a blocking diode sees both winding halves in series.</p>
{calc((S("V", "R,D12"), f"2 · {S('V','m')}", f"2 · {V(F['V_m'])}", f"{V(F['V_R_ct'],0)} V"))}
{mp("Fe.mode", "Fe.n_T", "Down.R_test", ("Fe.V_hw", "a result: compare with the average of <code>v_rect</code> in mode 1"), ("Fe.V_fw", "a result: compare with the average of <code>v_rect</code> in modes 2 and 3"))}

<h3>5.2 [N2] Bridge: current, voltage and heat of the diodes</h3>
<p>Each diode carries one half cycle and rests in the next. So its average is half of the average of the rectified current, and its RMS value is the mains value divided by √2.</p>
{calc((S("I", "D,avg"), f"{S('I','pk')} / π", f"{V(A['I_pk'],2)} / 3.142", f"{V(F['I_D_avg'],2)} A"), (S("I", "D,rms"), f"{S('I','pk')} / 2", f"{V(A['I_pk'],2)} / 2", f"{V(F['I_D_rms'],2)} A"),
      (S("P", "D"), f"{S('V','F')} · {S('I','D,avg')} + {S('R','F')} · {S('I','D,rms')}²", f"0.66 · {V(F['I_D_avg'],2)} + 0.0167 · {V(F['I_D_rms'],2)}²", f"{V(F['P_D'],2)} W"),
      (S("P", "bridge"), f"4 · {S('P','D')}", f"4 · {V(F['P_D'],2)}", f"{V(F['P_br'])} W"))}
<p>The same formula at 265 V, with only {V(I265,2)} A RMS, gives {V(F['P_br265'])} W. The heatsink must be designed for the worst steady case, {V(A['I_worst'],0)} A just before the brownout trip.</p>
{calc((S("P", "trip"), f"2 · ({S('V','F')} · 0.9 · {S('I','worst')} + {S('R','F')} · {S('I','worst')}²)", "2 · (0.66 · 14.4 + 0.0167 · 256)", f"{V(F['P_trip'])} W"),
      (S("T", "j"), f"{S('T','hs')} + {S('R','th,jh')} · {S('P','trip')}", f"80 + {F['Rth_jh']:.1f} · {V(F['P_trip'])}", f"{V(F['T_j'],0)} °C"),
      (S("R", "th,ha"), f"({S('T','hs')} − {S('T','air')}) / {S('P','trip')}", f"(80 − 50) / {V(F['P_trip'])}", f"{V(F['Rth_ha'],2)} K/W"),
      (S("V", "R"), f"{S('V','pk,max')} + {S('V','F')}", f"{V(A['V_pk_max'])} + 0.66", f"{V(F['V_R'],0)} V"))}
<p>{V(F['T_j'],0)} °C is well below the usual limit of 150 °C. The number {V(F['Rth_ha'],2)} K/W is for the bridge alone; the parts of topic 3 share the same heatsink and need their own share.</p>
<div class="box"><p><b>Which voltage rating?</b> In normal operation {V(F['V_R'],0)} V. In a surge the voltage behind the bridge rises to 425 V if the bypass diode D6 of topic 3 is fitted (test F of topic 1). So a 600 V bridge is used to 71 %, which is acceptable <b>only with D6</b>. Without D6 topic 1 measured 926 V, and even 800 V is not enough. So choose 1000 V, as topic 1 recommends. It costs little and forgives a broken D6.</p></div>
{mp("Fe.Vf", "Fe.Rf", ("Fe.P_br", "a result: compare with the bridge loss in test B"), ("Fe.V_R", "a result: compare with the lowest value of <code>v_D1</code>"))}

<h3>5.3 [N3] Capacitor filter: ripple, conduction angle, peak current</h3>
<p><b>C_IN first.</b> It must be large for 65 kHz and invisible for 50 Hz.</p>
{calc(("At 65 kHz", f"1 / (2π<i>f</i> · {S('C','IN')})", "1 / (408 000 · 0.47 µF)", f"{V(1/(2*math.pi*65e3*F['C_in']),1)} Ω"), ("At 50 Hz", f"1 / (2π<i>f</i> · {S('C','IN')})", "1 / (314 · 0.47 µF)", f"{V(1e-3/(w0*F['C_in']),1)} kΩ"))}
<p><b>Now the experiment:</b> no PFC, {V(1e6*F['C_F'],0)} µF behind the bridge, the same {V(Sp['P_bus'],0)} W, 230 V. The capacitor is charged to the crest minus two diode drops. Then it feeds the load alone, until the next hump is higher than its voltage. Call this angle θ₁. The energy it has lost is the energy the load has taken:</p>
{calc((S("V", "c"), f"{S('V','m')} − 2 · {S('V','F')}", f"{V(F['V_m'])} − 1.3", f"{V(Vc)} V"))}
<pre>½ · C · (Vc² − (Vc · sin θ₁)²)  =  P · (5 ms + θ₁ / 360° · 20 ms)</pre>
<p>This equation has no direct solution. Try values of θ₁, or let <code>fzero</code> do it. The answer is <b>θ₁ = {V(F['th1'])}°</b>. Check it: left side ½ · 820 µF · ({V(Vc)}² − {V(V1)}²) = {V(.5*F['C_F']*(Vc**2-V1**2),2)} J, right side {V(Sp['P_bus'])} W · {V(t1,2)} ms = {V(Sp['P_bus']*t1/1e3,2)} J. Both are equal.</p>
{calc((S("V", "min"), f"{S('V','c')} · sin θ₁", f"{V(Vc)} · {V(math.sin(th1),3)}", f"{V(V1)} V"), ("Ripple Δ<i>V</i>", f"{S('V','c')} − {S('V','min')}", f"{V(Vc)} − {V(V1)}", f"{V(F['dV_F'])} V"),
      ("Conduction angle", "θ₂ − θ₁", f"{V(F['th2'])}° − {V(F['th1'])}°", f"{V(F['th_c'])}°"),
      ("Peak, no resistance", f"ω · <i>C</i> · {S('V','c')} · cos θ₁ + <i>P</i> / {S('V','min')}", f"314 · 820 µF · {V(Vc)} · {V(math.cos(th1),3)} + {V(Sp['P_bus']/V1)}", f"{V(F['I_F_0'])} A"))}
<p>θ₂ is the point just after the crest where the hump falls faster than the load empties the capacitor. Two diodes and the capacitor have {V(1e3*F['R_F'],0)} mΩ together. This rounds the front edge of the pulse: with it the peak is <b>{V(F['I_F_pk'])} A</b>.</p>
<p>The diodes conduct for only {V(F['th_c'],0)}° of 180°. All the energy of a half cycle must come through this small window, so the current is very high. And at 85 V it becomes impossible:</p>
{calc((S("C", "empty"), f"2 · <i>P</i> · 10 ms / {S('V','pk,min')}²", f"2 · {V(Sp['P_bus'],0)} · 0.01 / {V(A['V_pk_min'])}²", f"{V(1e6*F['C_85'],0)} µF"))}
<p>So at 85 V even {V(1e6*F['C_85'],0)} µF would be completely empty after one half cycle without mains.</p>
{mp("Fe.C_in", "Fe.ESR_in", "Fe.C_F", "Fe.ESR_F", "Fe.use_CF", "Down.P_cp", ("Fe.dV_F", "a result: compare with the ripple of <code>v_rect</code> in test C"), ("Fe.I_F_pk", "a result: compare with <code>i_D1</code> in test C"))}

<h3>5.4 [N4] Power factor and harmonics</h3>
<p>A current that is not a sine can be split into a 50 Hz part and harmonics: 150 Hz (number 3), 250 Hz (number 5) and so on. Only the 50 Hz part brings power. The others only heat the wires.</p>
{calc(("THD", f"√(<i>I</i>² − {S('I','1')}²) / {S('I','1')}", f"√({V(cr['I_rms'],2)}² − {V(r['C']['h'][0],2)}²) / {V(r['C']['h'][0],2)}", f"{V(cr['THD'],0)} %"),
      ("PF", "<i>P</i> / (<i>V</i> · <i>I</i>)", f"{V(cr['PF']*230*cr['I_rms'],0)} / (230 · {V(cr['I_rms'],2)})", V(cr['PF'], 2)))}
<p>These are the measured currents of test C with the capacitor and a real mains. There is a second way to the power factor. It multiplies the shift between voltage and current (cos φ) with the distortion:</p>
{calc(("PF, with PFC", "cos φ / √(1 + THD²)", f"{V(r['D']['DPF'],4)} / √(1 + {V(r['D']['THD']/100,4)}²)", V(r['D']['DPF']/math.sqrt(1+(r['D']['THD']/100)**2), 3)), ("PF, half wave with <i>R</i>", "1 / √2", "1 / 1.414", V(F['PF_hw'], 3)))}
<p>Even with a perfect resistor the half wave reaches only 0.71, because the mains must also deliver the missing half as direct current and even harmonics.</p>
{tab(["Harmonic", "Frequency", "Limit, class A", "820 µF, no PFC", "with PFC"], [[str(n), f"{50*n} Hz", f"{F['IEC'][n-2]:.2f} A", ("<b>" if r['C']['h'][n-1] > F['IEC'][n-2] else "") + f"{r['C']['h'][n-1]:.2f} A" + ("</b>, too high" if r['C']['h'][n-1] > F['IEC'][n-2] else ""), f"{r['D']['h_pfc'][n-1]:.3f} A"] for n in (3, 5, 7, 9, 11, 13)])}
{mp("Fe.Ts_m", "Fe.N_m", "Fe.S_min", "Fe.I1_min", ("Fe.PF_hw", "a result: compare with Scope input 6, <code>PF</code>, in mode 1"))}

<h3>5.5 [N5] Thyristor bridge</h3>
<p>The gate pulse comes at the angle α after the zero crossing. The part of the hump before α is missing. With a resistor as load the average is the area of the rest:</p>
{calc((S("V", "avg") + "(α)", f"{S('V','m')} / π · (1 + cos α)", f"{V(F['V_m']/math.pi)} · (1 + cos α)", "see table"), ("Firing time", "α / 360° · 20 ms", "90 / 360 · 20", "5 ms"))}
{tab(["Firing angle α"] + [f"{a}°" for a in F["a_set"]], [["By hand"] + [f"{V(x)} V" for x in F["V_a"]], ["Model"] + [f"{V(x)} V" for x in r["E"]["avg"]]])}
<p>The price is the power factor. At 90° the RMS current falls by √2, but the power falls to one half:</p>
{calc(("PF(90°)", "√(share of the energy that is left)", "√0.5", V(F['PF_90'], 3)), ("THD(90°)", f"√(0.5 / ({S('a','1')}² + {S('b','1')}²) − 1)", "√(0.5 / (0.318² + 0.5²) − 1)", f"{V(F['THD_90'],0)} %"))}
<p>So a thyristor bridge is no good for steady power. It is good for the <b>soft start</b>: α starts at {F['a_1']}° and falls slowly to {F['a_2']}°. Each pulse then lifts the bus only by a small step.</p>
{calc(("Δα per half cycle", f"({F['a_1']}° − {F['a_2']}°) · 10 ms / {F['t_ramp']} s", f"{V((F['a_1']-F['a_2'])*.01/F['t_ramp'],2)}°, plus 0.28° for one controller step", f"{V(math.degrees(F['dV_soft']/A['V_pk_max']),2)}°"),
      ("Step Δ<i>V</i>", f"{S('V','pk,max')} · Δα", f"{V(A['V_pk_max'],0)} · {V(F['dV_soft']/A['V_pk_max'],4)}", f"{V(F['dV_soft'])} V"),
      ("Time " + S("T", "1"), f"(1.5 · {S('C','bus')} · Δ<i>V</i> · {S('L','s')} / <i>s</i>)<sup>1/3</sup>", f"(1.5 · 820 µF · {V(F['dV_soft'])} · {V(1e3*F['L_s'],2)} mH / {V(s/1e3,0)} V/ms)<sup>1/3</sup>", f"{V(1e3*F['t_fire'],2)} ms"),
      ("Peak current", f"<i>s</i> · {S('T','1')}² / (2 · {S('L','s')})", f"{V(s/1e3,0)} V/ms · {V(1e3*F['t_fire'],2)}² / (2 · {V(1e3*F['L_s'],2)} mH)", f"{V(F['I_soft'])} A"))}
<p><i>s</i> is the slope of the mains near its zero crossing, {S('L','s')} all inductances in the path. The thyristor fires a little before the mains has fallen to the level of the bus. In the short time {S('T','1')} the voltage difference drives the current, and the inductance limits it. {V(F['I_soft'],0)} A is less than the {V(A['I_inr'],0)} A through R_INR, and no resistor gets hot. The model shows {V(r['S']['i_pk'],1)} A. The hand value is a little high on purpose, because it takes the worst position of the controller step.</p>
{mp("Fe.a_t", "Fe.a_deg", "Fe.z_bp", "Fe.t_lag", "Fe.t_end", "Fe.V_T", "Fe.R_T", "Fe.I_H", "Fe.V_GT", "Fe.V_gate", "Fe.G_T", ("Fe.I_soft", "a result: compare with <code>i_ac</code> in the soft start of test E"))}

<h3>5.6 [N6] Active bridge: how much heat is saved</h3>
<p>A channel is a resistor. Its heat grows with the square of the current, so the hot resistance counts. Two channels are in series.</p>
{calc((S("R", "hot"), f"{S('R','DS(on)')} at 25 °C · 1.45", "22 mΩ · 1.45", f"{V(1e3*F['R_sr'])} mΩ"), (S("P", "channel"), f"2 · {S('R','hot')} · {S('I','rms')}²", f"2 · 0.0319 · {V(A['I_rms'],2)}²", f"{V(F['P_sr'])} W"),
      (S("P", "body"), "short time near zero, both body diodes", "see init script", f"{V(F['P_bd'])} W"), (S("P", "active"), f"{S('P','channel')} + {S('P','body')}", f"{V(F['P_sr'])} + {V(F['P_bd'])}", f"{V(F['P_ab'])} W"),
      ("Saved at 85 V", f"{S('P','bridge')} − {S('P','active')}", f"{V(F['P_br'])} − {V(F['P_ab'])}", f"{V(F['P_save'])} W"))}
<p>When does it stop to be useful? When two channels make as much heat as two diodes:</p>
{calc((S("R", "even"), f"{S('P','bridge')} / (2 · {S('I','rms')}²)", f"{V(F['P_br'])} / (2 · {V(A['I_rms'],2)}²)", f"{V(1e3*F['R_even'],0)} mΩ, hot"))}
<p>The gates follow the mains voltage: on above {F['V_g_on']} V, off below {F['V_g_off']} V. The gap around zero is the dead time. If all four channels were on together, RECT+ and PGND would be shorted.</p>
{mp("Fe.R_sr", "Fe.V_th", "Fe.V_bd", "Fe.R_bd", "Fe.G_sr", "Fe.V_g_on", "Fe.V_g_off", ("Fe.P_ab", "a result: compare with the loss in test F"))}

<h3>5.7 All results against the model</h3>
<p>The seven tests of <code>test_T02_AC_DC_Front_End.m</code>. Test E has two parts, the firing angles and the soft start. "Limit" means that the model value must stay on the right side of this number.</p>
{gk.checks()}
"""

# ---------------------------------------------------------------- section 6
dbl = r["B"]["v85"]["loss"]
body += f"""
<h2 class="new">6. Waveforms, step by step</h2>
<p>All graphs are drawn by MATLAB from the results of the seven tests. Run <code>plot_T02_waveforms</code> to open them as MATLAB windows, where you can zoom. A black circle with a number is a measured point; the table below the graph explains it.</p>
<h3>6.1 Three rectifiers, one mains</h3>
""" + graph("A1", "230 V and 100 Ω. The dashed line is the average.") + \
    points("A1", "Crest of the mains, 1.414 · 230 V = 325 V. The wiring takes 1 V.", "Half wave: one diode drop below point 1.", "Centre tap: also one diode drop, because only one diode is in the path.", "Bridge: two diode drops below point 1, because two diodes are in series.",
           f"Half wave: nothing for 10 ms. This hole is the reason for the low average of {V(r['A'][0]['avg'],0)} V.") + \
    tab(["Interval", "What conducts", "In plain words"], [["t0 → t1<br>L positive", "D11; D12; D1 and D4", "All three circuits let the positive hump through."], ["t1 → t2<br>N positive", "nothing; D13; D2 and D3", "The half wave closes the door. The other two turn the negative hump upside down."]], "iv") + \
    graph("A2", "The input current of the same three circuits, seen from the mains.") + \
    points("A2", "323 V / 100 Ω = 3.23 A.", f"The half wave takes no current in the second half. The mains current now has an average of {V(r['A'][0]['avg']/100,2)} A. This direct current drives transformers of the utility into saturation.", "Centre tap: a clean sine. The transformer has turned the halves back.", "Bridge: also a clean sine. With a resistor the bridge does not disturb the mains at all.") + f"""
<h3>6.2 The bridge of this supply at full load, 85 V</h3>
""" + graph("B1", f"One cycle, 20 ms. The load is the averaged PFC, power factor {V(bv['v85']['PF'],3)}.") + \
    look("Compare <code>i_in</code> and <code>i_D1</code>. D1 takes only the positive half of the mains current. <code>v_D1</code> shows the two lives of a diode: almost zero while it conducts, the complete mains voltage while it blocks.") + \
    points("B1", f"Crest of the mains current. By hand {V(A['I_pk'],1)} A. The rest is the slight distortion of the averaged PFC, whose hump leans to the left.", "The same current flows in D1.", f"Drop of D1: 0.66 V + 16.7 mΩ · {V((PT['B1'][2]['y']-F['Vf'])/F['Rf'],1)} A = {V(PT['B1'][2]['y'],2)} V.",
           "D1 blocks the crest of the mains. At 265 V the same point is at " + V(-bv['v265']['V_R'], 0) + " V.", "Hump of the second half cycle, made by D2 and D3.", "Near the zero crossing the PFC still draws current and empties C_IN completely. The voltage really goes to zero, so the PFC must be able to work from 0 V.") + \
    graph("B2", "Where the heat comes from.") + \
    points("B2", f"Two diodes in series: 2 · {V(PT['B1'][2]['y'],2)} V = {V(PT['B2'][0]['y'],2)} V.", f"Highest heat at the crest: {V(PT['B2'][1]['y']/PT['B1'][0]['y'],2)} V · {V(PT['B1'][0]['y'],1)} A = {V(PT['B2'][1]['y'],0)} W.", f"Average of the heat: {V(dbl)} W. This is the number for the heatsink.") + f"""
<h3>6.3 A big capacitor instead of the PFC</h3>
""" + graph("C1", "Test C, first with a mains without any resistance and inductance, to compare with the hand calculation.") + \
    look("Current flows only while the red curve lifts the blue one. In the rest of the time the blue line falls slowly: the load drinks from the bucket.") + \
    points("C1", f"θ₁: the hump reaches the capacitor voltage. By hand {V(V1,0)} V at {V(F['th1']/18,2)} ms.", f"The pulse jumps up. By hand {V(F['I_F_pk'])} A.", f"θ₂: the pulse ends shortly after the crest, by hand at {V(F['th2']/18,2)} ms. The diodes block again.", f"Highest capacitor voltage. The ripple is {V(PT['C1'][3]['y'],0)} − {V(PT['C1'][0]['y'],0)} = {V(PT['C1'][3]['y']-PT['C1'][0]['y'],0)} V.") + \
    graph("C2", "The same power with the real mains of topic 1. Middle: capacitor. Bottom: PFC.") + \
    points("C2", "The crest of the mains is flat, because the pulse flows just there and the wiring takes its part. This flat top is visible in many houses. After the pulse the filter of topic 1 rings for a moment.", f"The mains inductance makes the pulse lower and wider: {V(cr['I_pk'],0)} A instead of {V(cs['I_pk'],0)} A, {V(cr['angle'],0)}° instead of {V(cs['angle'],0)}°.",
           f"The PFC needs only {V(PT['C2'][2]['y'])} A for the same power, less than a third.") + \
    graph("D1", "Harmonics 1 to 19. Every grid line is a factor of 10.") + \
    points("D1", f"Third harmonic with the capacitor, {V(100*r['C']['h'][2]/r['C']['h'][0],0)} % of the 50 Hz part. The limit is 2.30 A.", "Fifth harmonic, limit 1.14 A.", f"The PFC reduces the third harmonic to {V(r['D']['h_pfc'][2],2)} A, {V(100*r['D']['share'],0)} % of the limit. The first pair of bars is equal: both supplies take the same power.") + f"""
<h3>6.4 Thyristor bridge</h3>
""" + graph("E1", "Three firing angles with the 100 Ω load. The gate signals belong to α = 90°.") + \
    points("E1", "Fired at 60°, 3.33 ms after the zero crossing. The voltage jumps up and rings for a moment with the filter of topic 1.", "Fired at 90°, at the crest: the largest jump.", "Fired at 120°. Only the falling part of the hump is left.", "The gate of Q11 comes 5 ms after the zero crossing, and stays on until 9.95 ms.", "10 ms later Q12 gets its pulse for the negative half.") + \
    graph("E2", "Average output voltage against the firing angle.") + \
    points("E2", f"Fully open, like a diode bridge. The thyristor and the diode take {V(F['V_a'][0]-r['E']['avg'][0])} V.", "At 90° exactly one half is left.", "At 150° almost nothing. The curve is flat at both ends and steep in the middle.") + f"""
<div class="box warn"><p><b>Do not put C_IN behind thyristors.</b> With the 0.47 µF in place, firing at 90° makes a spike of {V(r['E']['i_spike'],0)} A, because the X capacitors of topic 1 empty into C_IN at once. The tests with a resistor therefore run without C_IN. In hardware a thyristor bridge needs a choke behind it.</p></div>
""" + graph("E3", "Soft start of the 400 V bus with α, no resistor and no relay needed.") + \
    points("E3", f"The ramp starts at {F['a_1']}°. Here the mains is almost at zero.", f"Highest mains current of the whole start. By hand {V(F['I_soft'])} A. The start with R_INR in topic 1 needs {V(A['I_inr'],1)} A by hand.", "Half way. The bus climbs in 100 small steps per second.", "The bus rests just below the crest of 375 V, and the current pulses are gone.") + \
    graph("E4", "Zoom on two half cycles of the soft start.") + \
    points("E4", f"The thyristor fires while the mains falls. The mains is {V(A['V_pk_max']*math.sin(math.radians((PT['E4'][0]['t']-400)*18)),0)} V, the bus {V(PT['E4'][0]['y'],0)} V. The red curve drops at once, because the X capacitors empty into the bus.", "The inductance of the wiring and of L2 forms the pulse. It ends by itself.", f"This pulse has lifted the bus by {V(PT['E4'][2]['y']-PT['E4'][0]['y'],1)} V.") + f"""
<h3>6.5 Active bridge</h3>
""" + graph("F1", "The same mains cycle as in 6.2, now with four MOSFETs.") + \
    points("F1", f"The gates of Q21 and Q24 come when the mains passes +{F['V_g_on']} V.", f"They go off at +{F['V_g_off']} V, before the zero crossing. For the next 0.9 ms no gate is on.", "The current is the same as with the diodes.", f"Drop of Q21: 31.9 mΩ · {V(PT['F1'][3]['y']/F['R_sr'],1)} A = {V(PT['F1'][3]['y'],2)} V. The diode D1 had {V(PT['B1'][2]['y'],2)} V.", "Q21 blocks, exactly like D1.") + \
    graph("F2", "Zoom on the first 2.4 ms after the zero crossing.") + \
    points("F2", "The mains passes 20 V and the comparator switches.", "Until now the body diode has carried the current, with 0.8 V and more.", f"The channel takes over. The drop falls to {V(PT['F2'][2]['y'],2)} V and then grows with the current, because a channel is a resistor.") + \
    tab(["Heat at full load", "Diode bridge", "Active bridge", "Saved"], [[f"{v} V", f"{V(bv[k]['loss'])} W", f"{V(r['F'][k]['loss'])} W", f"<b>{V(bv[k]['loss']-r['F'][k]['loss'])} W</b>"] for v, k in ((85, "v85"), (265, "v265"))], "k") + f"""
<h3>6.6 The complete start, topics 1 and 2 with the PFC</h3>
""" + graph("G1", "Plugged in at the crest of 265 V. This proves that topic 2 fits behind topic 1.") + \
    points("G1", f"First pulse through D1, D4 and R_INR. Topic 1 alone measured {V(next(c for c in r['checks'] if c['what'].startswith('first peak'))['hand'])} A.", "While the bus charges, <code>v_rect</code> follows the bus. The bridge conducts only in short pulses near the crest.", "K1 closes, at the same time as in topic 1.", "The PFC starts. Now <code>v_rect</code> shows full humps down to zero, because current flows all the time.", "The bus is at 400 V.") + f"""
<h3>6.7 Healthy or faulty? Look at the Scope</h3>
{tab(["Trace", "Healthy", "Faulty, and the usual reason"], [
 ["<code>v_rect</code> with the PFC", "100 equal humps per second, down to zero", "only 50 humps: one diode is open"],
 ["<code>v_rect</code> with the PFC", "humps from 0 V", "never reaches zero: <code>Fe.use_CF</code> is still 1, C_F is connected"],
 ["<code>i_ac</code>", "both halves equal", "one half much higher, the fuse opens: one diode is shorted"],
 ["<code>PF</code>", "above 0.99 at full load", "about 0.6: the PFC does not run, check <code>PFC_EN</code>"],
 ["<code>THD</code>", "below 6 %", "above 100 %: only charging pulses, as in 6.3"],
 ["<code>v_rect</code> in mode 4", "both halves cut at the same angle", "halves differ: the zero crossing is disturbed, see section 7"],
 ["gates in mode 5", "never both on", "both on: <code>Fe.V_g_off</code> is zero or negative, the bridge is shorted"]])}
"""

# ---------------------------------------------------------------- section 7
body += f"""
<h2 class="new">7. Key points and rules of thumb</h2>
<h3>Design rules</h3>
<ol>
<li><b>Bridge heat ≈ 1.6 W for every ampere RMS</b> of the mains current ({V(bv['v85']['loss'],0)} W at {V(A['I_rms'],0)} A). The lowest mains voltage decides the heatsink.</li>
<li><b>Average = 0.9 · RMS value</b> for a full wave, 0.45 for a half wave.</li>
<li><b>Reverse voltage:</b> one crest in a bridge, two crests with a centre tap. That is why the bridge won at mains voltage and the centre tap at low voltage.</li>
<li><b>C_IN small.</b> About 0.3 to 0.5 µF per kilowatt. More capacitance spoils the power factor near the zero crossing.</li>
<li><b>No big capacitor directly behind the bridge at this power.</b> The class A limits are fixed amperes. Here the fifth harmonic is the first to break its limit, at about {V(bad5, 0)} W (test C, scaled down in proportion). For computers and TV sets, class D, the limits are given per watt and start already at 75 W.</li>
<li><b>A MOSFET bridge pays only with low resistance:</b> here below {V(1e3*F['R_even'],0)} mΩ when hot. Always leave a dead time around the zero crossing.</li>
<li><b>PGND is live.</b> It is not PE and not the ground of your oscilloscope.</li>
</ol>
<h3>Simscape pitfalls</h3><p>The first five were met while this model was built.</p>
{tab(["Pitfall", "What you see", "Cure"], [
 ["Ringing shifts the zero crossing", "In the soft start the bus climbed in uneven steps and the current reached 17.6 A instead of 13 A. Each thyristor pulse made the filter ring, and the comparator saw a wrong zero crossing.", f"A band-pass filter for 50 Hz in front of the comparator (<code>band_pass</code>). Now {V(r['S']['i_pk'],1)} A. Real firing circuits do the same."],
 ["Gate pulse ends too early", "No firing at angles above 171°, because the pulse window closed at 9.5 ms", "<code>Fe.t_end</code> = 9.95 ms"],
 ["A line that ends nowhere", "The logged bus voltage was exactly 0 V, without any error message", "The build script now stops if one line is not connected"],
 ["Formula without resistance", f"By hand {V(F['I_F_0'])} A, model {V(cs['I_pk'])} A", f"Only {V(1e3*F['R_F'],0)} mΩ make the difference. Put them into the hand calculation, do not widen the tolerance."],
 ["C_IN with thyristors", f"Spike of {V(r['E']['i_spike'],0)} A", "No capacitor directly behind thyristors"],
 ["Direction of the MOSFET", "In a rectifier the current flows from source to drain", "Source to the mains wire for Q21 and Q22, so that the body diode points to RECT+"],
 ["Two Solver Configurations", "Error when the topics are connected", "Only one per connected network. It is in the grid block."]])}
"""

# ---------------------------------------------------------------- section 8
body += f"""
<h2 class="new">8. Connection guide to topic 3, PFC Stage</h2>
<h3>8.1 Pin to pin</h3>
""" + fig(flow.f81().svg(), "Two power wires, the heatsink earth and three signals. Dashed lines are Simulink signals.") + f"""
<h3>8.2 Power rail handoff</h3>
{tab(["Item", "Minimum", "Normal", "Maximum", "Check in topic 3"], [
 ["Voltage <code>RECT+</code> to <code>PGND</code>", "0 V, 100 times per second", "crest 325 V", f"crest {V(math.sqrt(2)*275,0)} V", "duty cycle from almost 100 % down to 3 %"],
 ["Crest at the lowest mains", f"{V(math.sqrt(2)*75,0)} V", "", "", "highest current of the choke"],
 ["During a surge, with D6", "", "", "425 V", "voltage rating of switch and diode"],
 ["Current, crest", "", f"{V(PT['C2'][2]['y'])} A at 230 V", f"{V(bv['v85']['I_pk'])} A at 85 V", "choke current without the 65 kHz ripple"],
 ["Power out of the bridge", "", f"{V(r['D']['P'],0)} W at 230 V", f"{V(bv['v85']['P_in']-bv['v85']['loss'],0)} W at 85 V", "input power of the PFC"],
 ["Ripple capacitor", "", "0.47 µF, in topic 2", "", "do not add a second C_IN"],
 ["Before PFC_EN", "", "the bus is charged through D6 or the PFC diode", f"{V(PT['E3'][3]['y'],0)} V", "start voltage of the bus"]])}
<h3>8.3 Grounds</h3>
{tab(["Ground", "What it is", "Rule"], [["PGND", "anodes of D3 and D4", "power ground of topics 2, 3 and 4. It moves with the mains."], ["PE", "heatsink and case", f"touches PGND only through the stray capacitance C_HS, {V(1e12*F['C_hs'],0)} pF"], ["AGND", "0 V of the controller", "separated from the mains in [N5] of topic 1. Topic 3 decides where PGND and AGND meet."]], "k")}
<h3>8.4 Control and logic handoff</h3>
{tab(["Signal", "Type", "Sample time", "Meaning", "What topic 3 must do"], [
 ["<code>PFC_EN</code>", "double, 0 or 1", "15.38 µs", "EN: mains good, relay closed", "switch only while it is 1"],
 ["<code>V_RMS</code>", "double, V", "153.8 µs", "feedforward 1/V²", f"limit it to {V(D['V_rms_lo'],0)} V or more before you divide"],
 ["<code>v_rect</code>", "double, V", "continuous", "shape of the current", "sample it with <code>SimCtrl.Ts_ctrl</code>"],
 ["<code>AC_OK</code>", "double, 0 or 1", "15.38 µs", "PGOOD of topic 1", "0 stops the PFC and calls the battery"],
 ["Fault", "-", "-", "over 26 A or 430 V", "any trip stops everything"]])}
<h3>8.5 Seven steps without an error</h3>
<ol>
<li>Run <code>init_AC_DC_Front_End</code> first. It calls the scripts of topic 1 and <code>startup_init</code>.</li>
<li>Set <code>Fe.mode = 3</code>, <code>Fe.use_CF = 0</code> and <code>Down.load_kind = 1</code>. These are the default values.</li>
<li>In a copy of the model, put the new topic 3 block between <code>T02_AC_DC_Front_End</code> and the bus.</li>
<li>Connect <code>RECT</code> → <code>RECT+</code> and <code>PGND</code> → <code>PGND</code>. Bring D6 with topic 3.</li>
<li>Do not add C_IN, a second Solver Configuration or a second Electrical Reference.</li>
<li>The real PFC switches at 65 kHz. The solver step of {V(1e6*C_['Ts_sim'],1)} µs is then too long. Use at most 0.1 µs for short runs of a few mains cycles.</li>
<li>Run <code>test_T02_AC_DC_Front_End</code> again. All {NCHK} checks must still pass.</li>
</ol>

<h2>9. Future improvements</h2>
<h3>Hardware</h3>
{tab(["Upgrade", "Gain", "Price"], [
 ["Active bridge instead of D1 to D4", f"{V(bv['v85']['loss']-r['F']['v85']['loss'],0)} W less heat at 85 V, about 1 % efficiency", "four MOSFETs, a driver chip with charge pump, and a safe behaviour in a surge"],
 ["MOSFETs only for Q23 and Q24", "half of the gain with simple drivers, because both sources are on PGND", "the upper diodes stay hot"],
 ["Thyristors instead of the two upper diodes", f"start without relay and R_INR, {V(r['S']['i_pk'],0)} A", "firing control, gate transformers, 0.3 V more drop. C_IN must move behind the choke."],
 ["Bridge with 1000 V", "survives the surge of topic 1 even if D6 fails open", "slightly higher drop"],
 ["Totem-pole PFC", "no bridge at all: two fast and two slow switches do both jobs", "GaN or SiC parts, exact zero crossing. Then topics 2 and 3 become one stage."]])}
<h3>Control and simulation</h3>
{tab(["Upgrade", "Gain"], [
 ["Phase-locked loop for [N5] and [N6]", "exact angle also on a distorted mains and at 45 to 65 Hz"],
 ["Diode with reverse recovery and temperature", "shows the noise at the zero crossing and the real junction temperature"],
 ["Thermal network", "bridge, switch and diode share one heatsink; <code>ee_lib</code> diodes have a thermal port for this"],
 ["Automatic comparison of all modes", "a loop over <code>Fe.mode</code> and the mains voltage; the test script already changes both without touching the model"]], "k")}
<h3>What this guide does not prove</h3>
<ul><li>The PFC behind the bridge is an averaged one. Its harmonics are those of an ideal current loop, so the real supply will be worse. Topic 3 measures this again.</li><li>Thyristors and MOSFETs have no type number yet. Their values are assumed.</li><li>The thermal resistance of 1.0 K/W is assumed. The junction temperature is calculated, not simulated.</li><li>All runs use 50 Hz. The firing control needs <code>Specs.f_line = 60</code> for a 60 Hz mains.</li><li>The faults in 6.7 are explained, not simulated.</li><li>Nothing was measured on hardware.</li></ul>
"""
gk.publish(body + et.annex("T02"), "Topic 2: AC-DC Front-End", "PowerSupply, topic 2: AC-DC Front-End, revision A", "T02_AC_DC_Front_End_RevA")
