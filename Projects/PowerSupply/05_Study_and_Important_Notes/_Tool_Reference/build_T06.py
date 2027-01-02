"""Builds the guide of topic 6, DC-DC Conversion (HTML and PDF), in the nine-section blueprint. The page tools are in guide_kit.py.

Numbers:   T06/model_values.json (workspace after init_DC_DC_Conversion.m) and T06_results.json (test_T06_DC_DC_Conversion.m)
Mappings and masks: T06/model_settings.json and model_masks.json, read from the finished model.     Run:  python -X utf8 build_T06.py
"""
import cmath, math, re
from html import escape
import guide_kit as gk, equation_tex as et
from guide_kit import V, S, tab, calc, fig, pic, mp, masktab, points, look, PRJ
import circuits_T06 as cir, flow_T01, flow_T06 as flow, block_kit as bk, blocks_T06 as blk

K = gk.setup("T06", "T06_DC_DC_Conversion", {"A": "µs", "B": "µs", "C1": "ms", "C2": "µs", "D1": "ns", "D2": "µs", "D3": "ms", "E1": "µs", "E2": "ms", "F": "µs", "G": "µs", "J": "Hz", "H1": "ms", "H2": "µs", "I": "µs", "K1": "ms", "K2": "µs"})
r, PT = K.r, K.PT
for q in (q for g in PT.values() for q in g): q["t"] = round(q["t"], 2) + 0.0
def graph(name, cap, w=100): return gk.graph(name, cap).replace("<img ", f'<img style="width:{w}%;margin:0 auto" ', 1)
Dc, I, P, F, A, D, Sp, C_, U, DCDC = (K.val[k] for k in ("Dc", "Iso", "Pfc", "Fe", "AcIn", "Down", "Specs", "SimCtrl", "Up", "DCDC"))
NCHK = len(r["checks"]); pi, sq = math.pi, math.sqrt; w = lambda f: 2 * pi * f
_calc = calc
def calc(*rows): return _calc(*rows).replace("<td>=</td><td></td><td>=</td>", "<td></td><td></td><td>=</td>")      # no lonely sign where a row has no numbers of its own
io = lambda a, b, c: tab(["", ""], [["Input", a], ["Core function", b], ["Output", c]], "io")
mO = lambda x, n=1: f"{V(1e3*x, n)} mΩ"; us = lambda x, n=2: f"{V(1e6*x, n)} µs"; ns = lambda x, n=0: f"{V(1e9*x, n)} ns"; ms = lambda x, n=1: f"{V(1e3*x, n)} ms"; uF = lambda x, n=0: f"{V(1e6*x, n)} µF"; uH = lambda x, n=1: f"{V(1e6*x, n)} µH"; kHz = lambda x, n=1: f"{V(x/1e3, n)} kHz"; mV = lambda x, n=0: f"{V(1e3*x, n)} mV"; pc = lambda x, n=1: f"{V(100*x, n)} %"
neg = lambda s: str(s).replace("-", "−")
y = lambda g, n: PT[g][n - 1]["y"]
t = lambda g, n: PT[g][n - 1]["t"]
h, Ts = Dc["Ts"], C_["Ts_ctrl"]; T = 1 / Dc["f_bb"]; Lf = Dc["L"] * Dc["f_bb"]; four = range(4); W4 = ["", "24 V, 20 A", "30 V, 20 A", "48 V, 12.5 A", "60 V, 10 A"]
row4 = lambda name, key, f=lambda x: V(x, 2), b=False: [name] + [(f"<b>{f(key(k))}</b>" if b else f(key(k))) for k in four]
loss = lambda k: Dc["P_mod"][k] + Dc["P_sw"][k] + Dc["P_g"][k]
hours = 51.2 * D["Q_pk"] / Dc["P_back"]
NP = 0

# ---------------------------------------------------------------- page 1 and section 1
body = f"""
<h1>Topic 6: DC-DC Conversion</h1>
<p class="sub">Study guide in nine sections, for the complete power supply. Revision A.</p>
<div class="box"><p>Topic 5 delivers a fixed voltage of 48 V that is safe to touch. But a user wants 3.3 V today, 24 V tomorrow and 60 V next week, and the battery wants a current, not a voltage. This topic builds the two converters for that. The <b>bench stage</b> turns 48 V into any voltage from 0 to 60 V. The <b>battery converter</b> charges the pack, and it turns round within {us(r['e']['t_turn'],0)} when the mains fails: then the pack feeds the 48 V bus. Both use the same four switches around one choke.</p></div>
{tab(["Question", "Answer of this guide"], [
 ["Input", f"<code>VBUS48</code> against <code>SGND</code>, {Dc['V_ilo']:.0f} to {Dc['V_ihi']:.0f} V, normally {Dc['V_i']} V, from topic 5"],
 ["Bench output", f"<code>VBB</code>, 0 to {Dc['V_omax']} V, up to {Dc['I_omax']} A, up to {Dc['P_omax']} W"],
 ["Battery side", f"<code>PACK</code>, 16 LiFePO4 cells, charged with {Dc['I_bcc']} A up to {Dc['V_cv']} V"],
 ["Power stage", f"four-switch buck-boost, {kHz(Dc['f_bb'],0)}, chokes of {uH(Dc['L'],0)}. Two phases for the bench, one for the battery"],
 ["Three regions", f"below {V(r['C']['v1'],0)} V only leg A switches, above {V(r['C']['v2'],0)} V only leg B, in between both for a short time"],
 ["Control", f"peak current mode, crossover {kHz(Dc['f_x'][0])}, phase margin {V(Dc['PM'][0],0)}°"],
 ["Heat of the bench stage", f"{V(loss(0))} W at 24 V and 20 A, efficiency {pc(Dc['eta'][0])}. At 60 V and 10 A: {V(loss(3))} W, {pc(Dc['eta'][3])}"],
 ["Load step 10 to 20 A", f"the output dips by {V(r['F']['dip'],2)} V and is back within 2 % after {ms(r['F']['t_2pc'],2)}"],
 ["Mains missing", f"the 48 V bus never falls below {V(r['e']['v_min'])} V, the bench output moves by {V(r['e']['dv_out'],2)} V"],
 ["End of charging", f"the voltage never passes {V(r['H']['v_max'],2)} V; full when the current is below {Dc['I_end']} A"],
 ["Faults", f"short circuit: limited to {Dc['I_lim']} A in every cycle. Above {Dc['V_bbov']} V: everything off after {ns(r['i']['dt'])}"],
 ["Proof", f"Simscape model <code>T06_DC_DC_Conversion.slx</code>, 21 test runs, {NCHK} of {NCHK} checks passed"],
 ["Every block as an equation", "Annex A, with one MATLAB function for each module, compared with the model at every step"]], "k")}
<div class="box warn"><p><b>Danger.</b> 48 V and 60 V are below the usual limit for a dangerous touch, but the currents are not harmless. C_OUT holds {V(.5*Dc['C_out']*60**2)} J at 60 V, and the real pack can drive hundreds of amperes through a ring or a screwdriver. Before any hardware test: fuse in the pack line, current-limited source for the first switching, safety glasses, no metal jewellery.</p></div>
<div class="box ask"><p><b>One point needs your decision.</b> Two functions of the bench supply are in the parameter register, but in none of the 13 topics. First, a <b>linear stage</b> behind the bench output: this switching stage leaves up to {mV(r['B']['pp_o'])} of ripple, and a good laboratory supply has less than 1 mV. Second, a <b>direct switch</b> between pack and bus that closes within 10 µs; the converter here needs {us(r['e']['t_turn'],0)} to turn round, and the capacitors of the bus bridge this time. The guide recommends a new sub-topic 6.8 for the linear stage, and the direct switch together with 8.6, the switches of the pack. The model works without both.</p>
<p><b>Assumed</b> are the series resistances of the capacitors, the resistance of the body diodes, the thermal path from the MOSFET to the heatsink and the voltage curve of the pack. They are marked in <code>init_DC_DC_Conversion.m</code>.</p></div>

<h2 class="new">1. System-level flowchart</h2>
<h3>1.1 Where topic 6 sits in the complete power supply</h3>
""" + fig(flow_T01.f11(A, {**D, "C_in": F["C_in"]}, Sp, 6).svg(), "The complete supply, 13 topics with their main values. The thick frame is the topic of this guide.") + """
<p>Topic 6 is the last stage before the user. Everything before it works with fixed voltages; here the voltage becomes adjustable. It is also the only place where power can flow in <b>both</b> directions: into the pack, and out of it.</p>
<h3>1.2 Inside topic 6</h3>
<p>The seven numbers in square brackets are the names used in the circuits of section 3 and in the subsystems of section 4. Sub-topic 6.1 is [N1], 6.2 is [N2], and so on.</p>
""" + fig(flow.f62(Dc, D, r).svg(), "Inside topic 6. Top: the bench stage. Middle: the control. Bottom: the battery converter.") + """
<h3>1.3 Which switches work at which voltage?</h3>
""" + fig(flow.f63(Dc, r).svg(), "Buck, both, or boost. The question is asked 65 000 times in a second.") + """
<h3>1.4 What the battery converter does</h3>
""" + fig(flow.f64(Dc, D, r).svg(), "Four wishes. No program step says \"now charge\" or \"now help\": the smallest wish wins.") + """
<h3>1.5 When something goes wrong</h3>
""" + fig(flow.f65(Dc, r).svg(), "A short circuit is normal life for a bench supply, an overvoltage is not.")

# ---------------------------------------------------------------- section 2
body += f"""
<h2 class="new">2. Sub-topic details</h2>
<h3>2.0 Why this stage is needed</h3>
{tab(["Direction", "Without topic 6", "With topic 6"], [
 ["User", "Only 48 V, and a short circuit would stop the whole supply", f"0 to {Dc['V_omax']} V, and a short circuit only meets a current limit"],
 ["Topic 5", "Every user load would pull directly on the LLC converter", "The bench stage takes an even power; its input capacitors swallow the pulses"],
 ["Topic 7", "A pack at 48 V would take whatever current it likes", f"A chosen current, {Dc['I_bcc']} A, and a chosen end, {Dc['V_cv']} V"],
 ["Mains failure", "Bench output off after some milliseconds", f"The pack takes over, for about {V(60*hours,0)} minutes at full power"]])}
<p><b>How does a choke change a voltage?</b> A choke cannot hold a direct voltage: as long as there is one, its current rises or falls. So we connect it in turn to a higher and to a lower voltage, very fast. The current then settles at a middle value, and the <b>share of time</b> decides about the voltage. Nothing in this trick burns energy. A resistor or a transistor that "drops" 48 V to 24 V at 20 A would have to get rid of 480 W; this stage loses {V(loss(0),0)} W.</p>
<h3>2.1 [N1] Buck converter</h3>
{io("<code>VBUS48</code>, <code>SGND</code>, <code>g_1</code>, <code>g_2</code>", "Makes a <b>lower</b> voltage. Q1 connects the choke to 48 V, then Q2 connects it to 0 V. The choke turns these blocks of voltage into a smooth current. Twice the on-time gives twice the voltage.", "<code>LX</code>: the choke current; <code>VIN</code> for the second phase; measured <code>v_in</code> and <code>i_L1</code>")}
<h3>2.2 [N2] Boost converter</h3>
{io("<code>LX</code>, <code>OUT2</code>, <code>g_3</code>, <code>g_4</code>", "Makes a <b>higher</b> voltage. Q3 connects the choke to 0 V, and its current grows. Then Q4 sends this current to the output, and the choke adds its own voltage to the 48 V. While Q3 is closed, the output gets nothing and lives from C_OUT.", "<code>VBB</code>: the bench output; measured <code>v_out</code> and <code>i_out</code>")}
<h3>2.3 [N3] Buck-boost and four-switch buck-boost</h3>
{io("<code>m</code>, <code>i_L1</code>, <code>i_L2</code>, <code>i_cmd</code>", "[N1] and [N2] share one choke. [N3] decides which of the two legs switches: leg A below 48 V, leg B above, and close to 48 V both for a short time. It also has the clock and the comparator that ends each pulse. The output must not jump when the region changes.", "<code>theta_1</code> (clock), <code>w_A</code>, <code>w_B</code>: the wanted pulses")}
<h3>2.4 [N4] Synchronous and multiphase stages</h3>
{io("<code>w_A</code>, <code>w_B</code>, <code>EN</code>, <code>VIN</code>", "Two ideas in one module. <b>Synchronous</b>: a MOSFET replaces the diode, and a short dead time keeps two switches of a leg from being closed together. <b>Multiphase</b>: a second choke with its own four switches carries half of the current, half a cycle later. So the two ripples partly cancel.", "gate voltages <code>g_1</code> to <code>g_4</code>; <code>OUT2</code>; <code>i_L2</code>")}
<h3>2.5 [N5] Bidirectional converter for the battery</h3>
{io("<code>VBUS48</code>, <code>m_b</code>, <code>theta_1</code>, <code>EN_B</code>", "The same four switches again. MOSFETs conduct in both directions, so the current may be positive (charging) or negative (the pack feeds the bus). Nothing has to be switched over: a tiny change of the duty cycle is enough.", "<code>PACK</code>; measured <code>i_Lb</code>, <code>v_pk</code>, <code>i_pk</code>")}
<h3>2.6 [N6] Voltage-mode and current-mode control</h3>
{io("<code>v_out</code>, <code>v_in</code>, <code>i_L1</code>, <code>i_L2</code>, <code>PG</code>, <code>AUX_OK</code>, <code>TRIP_ALL</code>", "Compares the output with the set point. In <b>voltage mode</b> the result is a duty cycle, in <b>current mode</b> it is a peak current, and the choke obeys. Both are in the model, so you can compare them. The module also holds the soft start and the trips.", "<code>m</code>, <code>i_cmd</code>, <code>EN</code>, <code>RUN</code>, <code>OUT_OK</code>, <code>TRIP_DC</code>")}
<h3>2.7 [N7] Constant-current, constant-voltage charging control</h3>
{io("<code>v_pk</code>, <code>i_pk</code>, <code>v_in</code>, power of all loads, <code>BAT_OK</code>", "A lithium cell wants a constant current first, and at the end a constant voltage. Two controllers, but only one converter: whoever wants less current wins. The one that waits is led along, so the handover has no jump. Two more wishes join in: do not take more power than the supply has left, and hold the 48 V bus.", "<code>m_b</code>, <code>EN_B</code>, <code>FULL</code>, <code>FAULT_B</code>")}
"""

# ---------------------------------------------------------------- section 3
cir.check()                                             # connections of the drawings = connections of the model
G = {f.__name__: f().svg() for f in cir.ALL}
num_ = lambda s: float(re.match(r"[≤>|i ]*([\d.]+)", s)[1])
for n, v, m, s in (("c63", Dc["f_bb"], 1e-3, "130 kHz"), ("c63", Dc["d_t"], 1, "0.08, else 0"), ("c66", Dc["tau_o"], 1e6, "5 µs"), ("c66", Ts, 1e6, "15.4 µs"), ("c66", Dc["LSB"] * 2**16, 1, "75 V = full"), ("c67", Dc["P_chg"], 1, "250 W"), ("c67", DCDC["Pout"], 1, "1000 W"), ("c67", Dc["I_blim"], 1, "20 A"), ("c67", Dc["eta_be"], 1, "0.94"), ("c69", Dc["P_omax"], 1, "600 W")):
    assert s in G[n], (n, s)
    assert abs(v * m / num_(s) - 1) < 2e-2, (n, v, s)

body += """
<h2 class="new">3. Sub-topic circuits, linked to the complete supply</h2>
<p>Symbols after IEEE Std 315 (parts) and IEEE Std 91 (logic). The left terminals of each circuit are the right terminals of the one before. Every power circuit has one drawing, and modules with more logic have a second one.</p>
""" + fig(G["c60"], "Key to the symbols.").replace("<figure>", "<figure class=key>") + """
<p><b>Wire colours:</b> <span style="color:#c05a00"><b>orange</b></span> 48 V bus, <span style="color:#b3261e"><b>red</b></span> bench output, <span style="color:#267a3e"><b>green</b></span> battery side, <span style="color:#1f5fae"><b>blue</b></span> ground SGND, <span style="color:#0b7a75"><b>blue-green</b></span> signals. Black wires have no fixed voltage.</p>
<p><b>Names of the switches.</b> Odd numbers and even numbers always work against each other: Q1 with Q2 (leg A), Q3 with Q4 (leg B). The letter b marks the same switch in phase 2. Q5 to Q8 belong to the battery converter; there Q5 does the work of Q1, and Q8 the work of Q4.</p>
<h3>3.1 [N1] Buck stage</h3>
""" + fig(G["c61"], "[N1] Leg A of phase 1. Q1 and Q2 chop the 48 V, L1 makes a smooth current. The wire VIN goes on to phase 2.") + "<h3>3.2 [N2] Boost stage</h3>" + \
    fig(G["c62"], "[N2] Leg B of phase 1 with the output capacitor of both phases. Below 48 V, Q4 is closed all the time and this stage is just a wire.") + "<h3>3.3 [N3] Modes, clock and pulses</h3>" + \
    fig(G["c63"], "[N3] Top: one rule makes both duty cycles out of the ratio m. Bottom: the comparator of the current mode, with slope compensation and with the limit in every cycle.") + "<h3>3.4 [N4] Second phase, dead time and gate drivers</h3>" + \
    fig(G["c64"], "[N4] Top: phase 2, the same circuit as [N1] and [N2] together. Bottom: from two wanted pulses to eight gate voltages.") + "<h3>3.5 [N5] Battery converter</h3>" + \
    fig(G["c65"], "[N5] Power path and its own pulse maker. The triangle puts the pulse in the middle of the cycle, so a sample at its lowest point shows the average current.") + "<h3>3.6 [N6] Control and protection of the bench stage</h3>" + \
    fig(G["c66"], "[N6] Measuring and the two kinds of control. Top right: the error e. It goes to both controllers, and the switch on the right chooses one.") + \
    fig(G["c66b"], "[N6] The trips and the release. A fault must last for 500 ns, then the latch stays set until the supply is started again.") + "<h3>3.7 [N7] Charging control</h3>" + \
    fig(G["c67"], "[N7] Four wishes meet in the block MIN. Below it: the current loop that makes the chosen current.") + \
    fig(G["c67b"], "[N7] When is the pack full? Only if the voltage loop is at work and the current stays small.") + """
<h3 class=wide>3.8 All together, with both neighbours</h3>
""" + fig(G["c69"], "Topic 6 between topic 5, the bench output and topic 7. All modules share the ground SGND.", True)

# ---------------------------------------------------------------- section 4
COL = [("#ff9f87", "Red", "Subsystems and sources of high power"), ("#ffcc8c", "Orange", "Parts of the power path: MOSFETs, diodes, chokes, capacitors, resistors, switches"), ("#b0d5ff", "Blue", "Voltage and current sensors, sampling, sums over time"),
       ("#bde8b7", "Green", "Calculation: gains, products, sums, filters, comparators"), ("#ffe97a", "Yellow", "Gate drivers, Solver Configuration, tags that carry a signal"), ("#adf0f0", "Cyan", "PS-Simulink and Simulink-PS converters"), ("#d6dae3", "Grey", "Protection logic, latches, timers, limits, delays, constants, Scope, logging")]
snippet = """init_Isolated_SMPS                                                   % topics 1 to 5 first
Dc.f_bb    = 130e3;                                                  % Hz, both converters
Dc.V_pt    = [24 30 48 60];   Dc.I_pt = [20 20 12.5 10];             % V, A, four working points
Dc.R_on    = Dc.R_25*Dc.k_R;                                         % [N4] ohm, MOSFET at 100 C
Dc.t_dead  = 3/(800*SimCtrl.f_sw);                                   % s, dead time, 57.7 ns
Dc.L_0     = Dc.V_i/(4*Dc.f_bb*Dc.dI_w);                             % [N1] H, calculated choke
Dc.C_out   = 2*470e-6;   Dc.ESR_o = 5e-3;                            % [N2] F, ohm
Dc.d_t     = 0.08;                                                   % [N3] smallest share near 48 V
Dc.h_on    = 0.08;   Dc.h_off = 0.10;                                % both legs while V_o/V_i is near 1
Dc.bb      = 1;                                                      % 1 three regions, 2 classical
Dc.ctrl    = 2;                                                      % [N6] 1 voltage, 2 current mode
Dc.m_a     = 2.0e6;                                                  % A/s, slope compensation
Dc.I_bcc = 4;                                                        % [N5] A, charging current
Dc.f_ci    = 3200;   Dc.f_zi = 320;                                  % [N7] Hz, current loop
Dc.aw      = 1;                                                      % 1 = waiting loops follow
Dc         = dc_loop(Dc, Iso, SimCtrl);                              % all gains and margins
[SimCtrl, Pfc, Bus, Iso, Dc] = dc_steps(SimCtrl, Pfc, Bus, Iso, Dc); % all that depends on the step"""
flat = re.sub(r"\s+", "", (PRJ / "02_Simulations_and_Calculations/Specs_and_Calcs/init_DC_DC_Conversion.m").read_text(encoding="utf-8"))
for q in re.findall(r"(?:\[[^\]]*\]|Dc(?:\.\w+)?)\s*=\s*[^;]+;", re.sub(r"%[^\n]*", "", snippet)): assert re.sub(r"\s+", "", q) in flat, q
d2 = "02_Simulations_and_Calculations/"
mod = lambda n, m, cap, wide=False: fig(pic(n), cap, wide) + masktab(m) + blk.step(m)
def modw(n, m, title, cap, mm=150): return f"<h3 class=wide>{title}</h3>" + fig(pic(n).replace("<svg ", f'<svg style="max-height:{mm}mm" ', 1), cap, True) + masktab(m) + blk.step(m)
def parts(n, title, *views):
    """A large picture in parts: (caption, x, y, width, height, landscape, edges where wires go on). The drawing is in the page once; the other parts point to it."""
    svg = pic(n); i = svg.index(">", svg.index("<svg ")) + 1; j = svg.rindex("</svg>"); o = ""
    for k, (cap, x, y, wd, hg, wide, cut) in enumerate(views):
        edge = "".join(f"border-{e}:1.3px dashed #8a97a6;" for e in cut)
        body = f'<g id="pic_{n}">{svg[i:j]}</g>' if k == 0 else f'<use href="#pic_{n}"/>'
        s = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{x} {y} {wd} {hg}" style="max-height:{"150mm" if wide else "215mm"};{edge}">{body}</svg>'
        o += (f"<h3{' class=wide' if wide else ''}>{title}{'' if k == 0 else ', continued'}</h3>" if title else "") + fig(s, cap, wide)
    return o
def modp(n, m, title, *views, new=False): return parts(n, title, *views) + ("<div style='break-before:page'></div>" if new else "") + masktab(m) + blk.step(m)
NODES = (("6.1", "Buck converter", "N1_Buck_Stage"), ("6.2", "Boost converter", "N2_Boost_Stage"), ("6.3", "Buck-boost and four-switch buck-boost", "N3_Four_Switch_Modes"), ("6.4", "Synchronous and multiphase stages", "N4_Sync_Multiphase"), ("6.5", "Bidirectional converter for the battery", "N5_Bidirectional_Battery"), ("6.6", "Voltage-mode and current-mode control", "N6_Voltage_Current_Mode"), ("6.7", "Charging control", "N7_CC_CV_Charging"))
body += f"""
<h2 class="new">4. Simulink and Simscape module, with the colour standard</h2>
<p>The model is <code>Models/T06_DC_DC_Conversion.slx</code>. The script <code>build_T06_DC_DC_Conversion.m</code> builds it from nothing.</p>
<div class="box"><p><b>What is upstream?</b> Topics 1 to 5 are one small block, <code>UP_T01_T05_48V_Bus</code>. It is not just a battery with 48 V: a choke and a resistor give it the same dip after a load step as the real LLC converter of topic 5, and it has the same capacitors, the same power good level and the same trip. The reason is a limit, not a wish: the MATLAB Home licence allows 1000 working blocks in one model, and a switched LLC converter together with three switched phases would run for hours.</p></div>
<h3>4.1 Run it</h3>
<pre>openProject("PowerSupply.prj")       % sets the paths
init_DC_DC_Conversion                % calculates every value, topics 1 to 5 included
open_system("T06_DC_DC_Conversion")  % look at the model
Dc.V_set = [24 24];                  % the bench output you want, in volts
Down.I_bb = [10 10];                 % the load current at the bench output, in amperes
SimCtrl.T_stop = 6e-3;
sim("T06_DC_DC_Conversion");         % cold start, takes about one minute; open the Scope
test_T06_DC_DC_Conversion('A')       % 24 V and 20 A; without a letter: all tests
plot_T06_waveforms                   % the graphs of section 6, in MATLAB windows</pre>
{tab(["File", "Folder in the project"], [["<code>init_DC_DC_Conversion.m</code><br><code>dc_point.m</code>, <code>dc_loop.m</code>, <code>dc_steps.m</code>", f"<code>{d2}Specs_and_Calcs</code>"], ["<code>build_T06_DC_DC_Conversion.m</code><br><code>model_kit.m</code>", f"<code>{d2}Build_Scripts</code>"], ["<code>T06_DC_DC_Conversion.slx</code>", f"<code>{d2}Models</code>"], ["<code>test_T06_DC_DC_Conversion.m</code><br><code>plot_T06_waveforms.m</code>", f"<code>{d2}Verification</code>"], ["<code>T06_results.json</code><br><code>T06_waves</code>, <code>T06_figures</code>", f"<code>{d2}Results_and_Reports</code>"]], "k")}
<h3>4.2 Colours</h3>
<table class="col"><thead><tr><th>Colour</th><th>Use</th></tr></thead><tbody>{"".join(f'<tr><td style="background:{c}">{n}</td><td>{u}</td></tr>' for c, n, u in COL)}</tbody></table>
<h3 class=wide>4.3 Top level: topics 1 to 5, topic 6, bench output, topic 7</h3>
""" + fig(pic("top"), "Top level. Blue lines are electrical wires, black lines are signals. Signals with the same name in the small tags are connected.", True) + parts("t06", "4.4 Inside topic 6",
    ("Upper part: the power path. Orange subsystems carry the power, with the same terminal names as in section 3.", 0, 0, 1407, 858, True, []),
    ("Lower part: the three green subsystems calculate. Every signal travels through a small yellow tag.", 0, 866, 1407, 457, True, [])) + tab(["Port of T06_DC_DC_Conversion", "Kind", "Comes from or goes to"], [
    ["<code>VBUS48</code>, <code>SGND</code>", "electrical, left", "<code>UP_T01_T05_48V_Bus</code>, in the complete supply topic 5"], ["<code>VBB</code>", "electrical, right", "<code>DOWN_Bench_Output</code>: the terminals of the user"], ["<code>PACK</code>", "electrical, right", "<code>DOWN_T07_Battery</code>"],
    ["<code>PG</code>, <code>AUX_OK</code>, <code>TRIP_ALL</code>", "Inport 1 to 3", "release signals and trip of the topics before"], ["<code>P_oth</code>", "Inport 4", "power of all other loads on the 48 V bus"], ["<code>BAT_OK</code>", "Inport 5", "the BMS has released the pack"],
    ["<code>v_out</code>, <code>i_out</code>, <code>v_pk</code>, <code>i_pk</code>", "Outport 1 to 4", "measured voltages and currents"], ["<code>TRIP_DC</code>", "Outport 5", "trip of topic 6; it joins the other trips and stops everything"], ["<code>OUT_OK</code>, <code>FULL</code>", "Outport 6, 7", "display: the output is good, the pack is full"], ["<code>m</code>, <code>i_cmd</code>", "Outport 8, 9", "Scope"]], "k") + \
    tab(["Node", "Sub-topic", "Subsystem in the model"], [[f"[N{k + 1}]", f"{a} {b}", f"<code>{c}</code>"] for k, (a, b, c) in enumerate(NODES)], "k") + \
    f"""<h3>4.5 The masks: one table of values for each module</h3>
<p>Each subsystem has a mask that holds all its values. The blocks inside use only the names of the mask. The chain is always the same:</p>
<pre>Dc.L = 15e-6   →   mask of N1, field L = Dc.L   →   block L1, Inductance = L</pre>
<table class="k"><tbody><tr><td>See the values</td><td>Double-click the subsystem.</td></tr><tr><td>Look inside</td><td>Click the small arrow at the lower left corner of the block, or press Ctrl+U.</td></tr>
<tr><td>See or edit the mask</td><td>Right-click → <b>Mask</b> → <b>Edit Mask</b>, or press Ctrl+M. The columns Type, Prompt and Name are the same as in the tables below.</td></tr>
<tr><td>Change a value</td><td>Change it in <code>init_DC_DC_Conversion.m</code> and run the script. Mask, block and calculation then stay equal. The separate workspace guide of topic 6 shows the way with the mouse only.</td></tr></tbody></table>
<p><b>Two tables and the numbered steps for every module.</b> The first table is the mask, with its numbers. The second, <b>Build</b>, has one line for each field you fill: where the block is in the Library Browser, what to write, the number, and how this number is made. Below them comes the <b>calculation, step by step</b>: one step for each block, in the order of the circuit.</p>
<ul><li><b>Why:</b> the reason for the block, and what would go wrong without it.</li><li><b>How:</b> where it is connected and what it does with its inputs.</li><li><b>Calculation:</b> first how the value of the part was found. Then the rule of the block at one moment: with names, with real numbers, and the result. The sign ✓ with "model" shows the number that the simulation gives at the same moment.</li></ul>
<p>Modules that work on both phases at once have a table with one column for each phase, and the gate drivers one with a column for each MOSFET.</p>
<p>Large modules are shown in two or three parts. At a dashed edge the wires go on in the other part. "Slope" means: the value of this solver step minus the value of the last one, divided by the step. Inside a masked module write the short name, for example <code>L</code>; in a new model without a mask write <code>Dc.L</code>.</p>""" + \
    modp("n1", "N1_Buck_Stage", "4.6 The buck stage, [N1]",
         ("[N1], part 1: the power path with its sensors.", 0, 0, 979, 424, True, ["bottom"]),
         ("[N1], part 2: the heat meter of leg A. It compares the power that goes in with the power that comes out. Right: the measured values for the other modules, one step later.", 0, 424, 979, 419, True, ["top"])) + \
    modp("n2", "N2_Boost_Stage", "4.7 The boost stage, [N2]",
         ("[N2], part 1: the power path with the output capacitor.", 0, 0, 979, 427, True, ["bottom"]),
         ("[N2], part 2: the heat meter of leg B and the measured values.", 0, 424, 979, 380, True, ["top"])) + \
    modp("n3", "N3_Four_Switch_Modes", "4.8 Modes, clock and pulses, [N3]",
         ("[N3], part 1: from the ratio m to both duty cycles, and who ends the pulse.", 0, 0, 982, 544, True, ["right", "bottom"]),
         ("[N3], part 2: the clock theta, the slope compensation and the comparator.", 0, 545, 792, 449, True, ["right", "top"]),
         ("[N3], part 3: two latches for each phase. A pulse that has ended does not come back in the same cycle.", 798, 440, 616, 470, True, ["left"])) + \
    modp("n4", "N4_Sync_Multiphase", "4.9 Second phase and gate drivers, [N4]",
         ("[N4], part 1: the four switches of phase 2 with its choke.", 452, 0, 742, 506, True, []),
         ("[N4], part 2: dead time and gate drivers. One wire carries all eight signals.", 0, 457, 1194, 513, True, ["top"])) + \
    modp("n5", "N5_Bidirectional_Battery", "4.10 The battery converter, [N5]",
         ("[N5], part 1: the power path and the measured values.", 0, 0, 1199, 554, True, ["bottom"]),
         ("[N5], part 2: duty cycles, triangle, dead time and gate drivers.", 0, 551, 1199, 497, True, ["top"])) + \
    modp("n6", "N6_Voltage_Current_Mode", "4.11 Control and protection of the bench stage, [N6]",
         ("[N6], part 1: measuring, set point, and both controllers. Lowest row: the comparator for 63 V, its wire goes on in part 2.", 0, 0, 1203, 664, True, ["bottom"]),
         ("[N6], part 2: the four faults with their latch, and the release signals.", 0, 665, 1203, 492, True, ["top"])) + \
    modp("n7", "N7_CC_CV_Charging", "4.12 Charging control, [N7]",
         ("[N7], part 1: the four wishes, and the block that takes the smallest.", 0, 0, 824, 722, False, ["right", "bottom"]),
         ("[N7], part 2: top the current loop, bottom the end of charging.", 766, 155, 783, 628, False, ["left"]),
         ("[N7], part 3: trip and release. The wires to the right end at the ports FAULT_B and EN_B.", 0, 734, 921, 354, False, ["right", "top"]), new=True) + \
    modw("up", "UP_T01_T05_48V_Bus", "4.13 The neighbours: topics 1 to 5", "Stand-in for topics 1 to 5. Top: source, choke and capacitors, which behave like the voltage loop of topic 5. Middle: power good and the other loads. Bottom left: mains failure and trips.") + \
    "<h3>4.13 continued: bench output and battery pack</h3>" + mod("down", "DOWN_Bench_Output", "Stand-in for the user: a resistor, a current that may change over time, and a short circuit.") + \
    mod("down2", "DOWN_T07_Battery", "Stand-in for topic 7: a voltage that depends on the charge, a resistance, and the switch of the BMS.") + \
    tab(["Setting", "Value", "Why"], [
        ["Model solver", f"<code>ode1</code>, fixed step <code>Dc.Ts</code> = {ns(h,2)}", "400 steps in one cycle of 130 kHz"], ["Solver Configuration", "local solver, Backward Euler, the same step", "one step for circuit and logic"],
        ["Controller sample time", f"<code>SimCtrl.Ts_ctrl</code> = {us(Ts)}", "65 kHz, the same controller as in topics 3 and 5; two switching cycles"],
        ["Dead time", f"{Dc['n_dead']} whole steps", f"{ns(Dc['t_dead'],1)}. Another value is rounded to whole steps"], ["After a change of <code>Dc.t_dead</code> or of the loop", "run <code>init_DC_DC_Conversion</code> again", "calculates everything that depends on it"]]) + \
    "<h3>4.14 Initialisation script</h3><p>The most important lines of <code>Specs_and_Calcs/init_DC_DC_Conversion.m</code>. The file holds all values, each with unit and origin.</p>" + f"<pre>{escape(snippet)}</pre>"

NBLK = bk.complete()                                                      # every block of the ten modules has a step or a line in a table

# ---------------------------------------------------------------- section 5
def plant(f, k=0):                                                        # the same as plant_i in dc_loop.m, buck region: peak current of one phase to measured output voltage
    s = 2j * pi * f; m1 = (Dc["V_i"] - Dc["V_pt"][k]) / Dc["L"]; Dd = Dc["dA"][k]; d = cmath.exp(-s * 1.5 * Ts) / (1 + s * Dc["tau_o"]); g = Dc["S_a"] / Dc["V_i"] * (1 - d) + (1 - 2 * Dd) / (2 * Lf)
    mc = 1 + Dc["m_a"] / m1; Q = 1 / (pi * (mc * (1 - Dd) - .5)); wn = pi * Dc["f_bb"]; He = 1 / (1 + s / (wn * Q) + (s / wn) ** 2); Zc = 1 / (s * Dc["C_out"]) + Dc["ESR_o"]; Zo = 1 / (1 / Dc["R_pt"][k] + 1 / Zc + 2 * g); return Zo, He, d, 2 * Zo * He * d
ph = lambda z: math.degrees(cmath.phase(z)); fg = Dc["f_g"][1]; Zo, He, dl, Gp = plant(fg); Cp = Dc["K_p"] + Dc["K_i"] / (2j * pi * fg); assert abs(abs(Gp * Cp) - Dc["g_i"][1]) < 2e-3 and abs(180 + ph(Gp) + ph(Cp) - Dc["p_i"][1]) < .1, (abs(Gp * Cp), 180 + ph(Gp) + ph(Cp))
drop = Dc["I_L"][0] * Dc["R_s"]; dead = Dc["del"] * (48 + 2 * Dc["V_bd"]); assert abs((24 + drop + dead) / 48 - Dc["m_pt"][0]) < 1e-5
Fb = (2 * (1 - Dc["dB"][3])) % 1; assert abs(Dc["I_L"][3] * sq(Fb * (1 - Fb)) - Dc["I_cout"][3]) < 1e-3
cb = I["C_o"] + I["C_48"] + 2 * Dc["C_in"]; cv = 2 * pi * Dc["f_ccv"] / Dc["R_pk"]; assert abs(Dc["k_u"] * sq(cv * Dc["C_pk"]) - Dc["K_pu"]) < 1e-3 and abs(2 * pi * Dc["f_cb"] * cb - Dc["K_pb"]) < 1e-3
wz = [1 / w(f) for f in Dc["f_zv"]]; wp = 1 / w(Dc["f_pv"]); tv = sum(wz) - wp; assert abs(Dc["K_iv"] * tv - Dc["K_pv"]) < 1e-5 and abs(Dc["K_iv"] * (wz[0] * wz[1] - tv * wp) - Dc["K_dv"]) < 1e-9
cross = .5 * (Dc["I_L"][0] - Dc["dI"][0] / 2) * Dc["t_sw"] + .5 * Dc["I_pk"][0] * Dc["t_sw"]
body += f"""
<h2 class="new">5. Step-by-step calculations, synced to the model</h2>
<h3>5.0 Design specifications</h3>
{tab(["Quantity", "Symbol", "Value", "Origin"], [
 ["48 V bus: nominal, stop, trip", S("V", "i"), f"{Dc['V_i']} V, {Dc['V_ilo']} V, {Dc['V_ihi']} V", "topic 5"], ["Bench output: voltage, current, power", ", ".join((S("V", "o"), S("I", "o"), S("P", "o"))), f"0 to {Dc['V_omax']} V, {Dc['I_omax']} A, {Dc['P_omax']} W", "register"],
 ["Switching frequency", S("f", "s"), kHz(Dc["f_bb"], 0), "register"], ["Efficiency of the bench channel", "η", f"above {100*Dc['eta_be']:.0f} %", "register"], ["Ripple of one choke at half duty", "", f"about 60 % of {Dc['I_omax']//2} A, because two phases cancel it", "choice"],
 ["Load step", "", f"{Dc['I_step']} A to {2*Dc['I_step']} A, dip below 1 V", "choice"], ["Soft start", "", f"{Dc['V_omax']} V in {ms(Dc['t_ss'],0)}", "choice"], ["Overvoltage trip, longest trip time", "", f"{Dc['V_bbov']} V, {ns(Dc['t_trip'])}", "choice, register"],
 ["Charging", "", f"{Dc['I_bcc']} A (0.2 C), up to {Dc['V_cv']} V (3.45 V per cell), at most {Dc['P_chg']} W", "choice, register"], ["Bus voltage without mains", S("V", "ups"), f"{Dc['V_ups']} V", "register"], ["Pack: empty, nominal, limit", "", f"{Dc['V_bat'][0]} V, {Dc['V_bat'][1]} V, {Dc['V_bat'][3]} V", "register"],
 ["All loads of the 48 V bus together", "", f"at most {DCDC['Pout']} W", "register"]], "k")}
<p>"Register" means the parameter register of the project <code>Hybrid_Bench_Power_Supply_1kW</code>. "CSD" is the data sheet of the MOSFET CSD19532Q5B, "WE" that of the choke 7443641500. Section 9 has the links.</p>
<p><b>Four working points</b> go through the whole section. The first two lie in the buck region, the third needs both legs, the fourth is in the boost region. Each of them is a list entry: <code>Dc.V_pt(1)</code> is 24 V.</p>

<h3>5.1 [N1] Buck converter</h3>
<p><b>Step 1: duty cycle.</b> The choke must see the same area of voltage up and down. Without losses this gives {S('D')} = {S('V','o')} / {S('V','i')}. At 24 V that is exactly one half. The real circuit loses some voltage on the way: two closed MOSFETs and the choke are always in the path, and during both dead times the body diodes take the current.</p>
{calc((S("R", "s"), f"2 · {S('R','on')} + {S('R','L')}", "2 · 7.595 + 2.64 mΩ", mO(Dc["R_s"], 2)), ("Loss in the resistances", f"{S('I','L')} · {S('R','s')}", "10 A · 17.83 mΩ", f"{V(drop,3)} V"), ("Loss in the dead times", f"{S('t','dead')} · {S('f','s')} · ({S('V','i')} + 2 · {S('V','BD')})", "0.0075 · (48 + 1.6)", f"{V(dead,3)} V"), (S("D", "A"), f"({S('V','o')} + losses) / {S('V','i')}", f"(24 + {V(drop+dead,3)}) / 48", V(Dc["dA"][0], 4)))}
<p>The function <code>dc_point.m</code> does this for every working point, in a few rounds, because the losses depend on the current and the current on the losses.</p>
<p><b>Step 2: the choke.</b> The ripple is largest at a duty cycle of one half. Two phases cancel most of it at the output (section 5.4), so one choke may have a large ripple: about 62 % of its 10 A.</p>
{calc((S("L"), f"{S('V','i')} / (4 · {S('f','s')} · Δ{S('I')})", "48 / (4 · 130 kHz · 6.2 A)", f"{uH(Dc['L_0'],2)} → 15 µH"), (f"Δ{S('I','L')} at 24 V", f"{S('V','o')} · (1 − {S('D','A')} + {S('t','dead')}{S('f','s')}) / ({S('L')} · {S('f','s')})", "24 · (1 − 0.5115 + 0.0075) / 1.95", f"{V(Dc['dI'][0],2)} A"), (S("I", "pk"), f"{S('I','L')} + Δ{S('I')}/2", f"10 + {V(Dc['dI'][0]/2,2)}", f"{V(Dc['I_pk'][0],2)} A"), (S("I", "RMS"), f"√({S('I','L')}² + Δ{S('I')}²/12)", f"√(100 + {V(Dc['dI'][0]**2/12,2)})", f"{V(Dc['I_rms'][0],2)} A"))}
<p>The dead time makes the falling part a little longer: in both gaps the choke current flows through a body diode to ground. The chosen choke loses 10 % of its inductance at {Dc['I_sat']} A, so {V(Dc['I_pk'][0],1)} A are far away from saturation. This distance is needed for load steps and short circuits.</p>
<p><b>Step 3: the input capacitor.</b> Q1 takes the current in blocks, but the bus should deliver a smooth one. C_IN gives the difference. One phase for all 20 A would need a capacitor for</p>
{calc((S("I", "CIN") + ", one phase", f"{S('I','o')} · √({S('D')} · (1 − {S('D')}))", "20 · √(0.511 · 0.489)", f"{V(Dc['I_cin1'][0],1)} A RMS"), (S("I", "CIN") + ", two phases", f"{S('I','L')} · √({S('F')} · (1 − {S('F')})), with {S('F')} = the part of 2{S('D')} behind the comma", f"10 · √(0.0229 · 0.977)", f"{V(Dc['I_cin'][0],1)} A RMS"))}
<p>At 24 V the two phases take turns almost without a gap, so nearly nothing is left. The worst point is a duty cycle of 1/4 or 3/4. In the model C_48 of topic 5 shares this work, because it sits on the same wire.</p>
{mp("Dc.C_in", "Dc.ESR_in", "Dc.L", "Dc.R_L", "Dc.t_m", ("Dc.L_0", "the calculated choke; the next standard value is used"), ("Dc.dI", "a result: compare with tests A, B, C"), ("Dc.I_pk", "a result: compare with tests A and B"), ("Dc.I_rms", "a result: compare with test A"), ("Dc.I_cin", "a result: compare with test A at 30 V"))}

<h3>5.2 [N2] Boost converter</h3>
<p><b>Step 1: duty cycle and choke current.</b> Above 48 V Q1 stays closed, and leg B works. While Q3 is closed the output gets nothing. So the choke must carry <b>more</b> than the output current:</p>
{calc((S("D", "B"), f"1 − {S('V','i')} / ({S('V','o')} + losses)", f"1 − 1 / {V(Dc['m_pt'][3],4)}", V(Dc["dB"][3], 4)), (S("I", "L"), f"({S('I','o')}/2) / (1 − {S('D','B')} + {S('t','dead')}{S('f','s')})", "5 / (1 − 0.2096 + 0.0075)", f"{V(Dc['I_L'][3],2)} A"), (f"Δ{S('I','L')}", f"{S('V','i')} · ({S('D','B')} − {S('t','dead')}{S('f','s')}) / ({S('L')} · {S('f','s')})", "48 · 0.2021 / 1.95", f"{V(Dc['dI'][3],2)} A"), (S("I", "pk"), f"{S('I','L')} + Δ{S('I')}/2", f"{V(Dc['I_L'][3],2)} + {V(Dc['dI'][3]/2,2)}", f"{V(Dc['I_pk'][3],2)} A"))}
<p><b>Step 2: the output capacitor.</b> In the boost region blocks of current arrive at the output, and C_OUT must fill the gaps. Two phases again help:</p>
{calc((S("I", "COUT"), f"{S('I','L')} · √({S('F')} · (1 − {S('F')})), {S('F')} from 2(1 − {S('D','B')})", f"{V(Dc['I_L'][3],2)} · √({V(Fb,3)} · {V(1-Fb,3)})", f"{V(Dc['I_cout'][3],2)} A RMS"), ("Ripple from the series resistance", f"{S('ESR')} · {S('I','pk')}", f"5 mΩ · {V(Dc['I_pk'][3],2)} A", mV(Dc["ESR_o"] * Dc["I_pk"][3], 1)), ("Ripple from the capacitance", f"({S('I','o')} − {S('I','L')}) · {S('D','B')} / ({S('f','s')} · {S('C','OUT')})", f"{V(10-Dc['I_L'][3],2)} · 0.2096 / (130 kHz · 940 µF)", mV((10 - Dc["I_L"][3]) * Dc["dB"][3] / (Dc["f_bb"] * Dc["C_out"]), 1)), ("Ripple together", "sum", "", f"<b>{mV(Dc['dV_o'][3],1)}</b>"))}
<p>Most of it comes from the series resistance, not from the size of the capacitor. More capacitors in parallel, or ceramic ones beside them, help more than one large capacitor.</p>
<p><b>Step 3: the strange zero.</b> If the load needs more, the controller makes {S('D','B')} larger. Then Q4 is closed for a <b>shorter</b> time, so at first the output gets <b>less</b> current. Only when the choke current has grown does it get more. A controller that is too fast sees "less" and pushes even harder: it swings. In the calculation this is a zero in the right half-plane:</p>
{calc((S("L", "e"), f"{S('L')}/2 · (1/(1 − {S('D','B')}))²", f"7.5 µH · {V(Dc['m_pt'][3],3)}²", uH(Dc["L_e"][3], 2)), (S("f", "RHP"), f"{S('R','o')} / (2π · {S('L','e')})", "6 Ω / (2π · 12.0 µH)", kHz(Dc["f_rhp"][3])), ("Lowest value: bus at 40 V", f"6 · (40/60)² / (2π · 7.5 µH)", "", kHz(Dc["f_rhlo"])), ("Rule: crossover below 1/3", f"{S('f','RHP')} / 3", "56.6 / 3", kHz(Dc["f_rhlo"] / 3)))}
<p>Our crossover of 2.5 kHz is far below. With a small choke this zero is no problem, and it can hardly be seen. The test therefore uses a choke that is ten times larger, {uH(Dc['L_x'],0)}. With it the output current needs</p>
{calc((S("t", "x"), f"({S('L','x')}/2) · {S('m')}² / {S('R','o')}", "75 µH · 1.60 / 6 Ω", us(Dc["t_x"], 0)))}
<p>until it is back at its old value. The simulation shows {us(r['b']['t'],0)}, graph B2.</p>
{mp("Dc.C_out", "Dc.ESR_o", ("Dc.L_x", "the large choke; test b writes it into Dc.L"), ("Dc.dB", "a result: compare with test B"), ("Dc.I_cout", "a result: compare with test B"), ("Dc.dV_o", "a result: compare with test B"), ("Dc.f_rhlo", "a result: three times this crossover would still be safe"), ("Dc.t_x", "a result: compare with test b"))}

<h3>5.3 [N3] Four-switch buck-boost, a smooth change between the modes</h3>
<p><b>One number for everything.</b> The controller only says what it wants: {S('m')} = {S('V','o')} / {S('V','i')}, with the losses included. The module makes both duty cycles out of it:</p>
{tab(["Region", "Condition", "Leg A (Q1)", "Leg B (Q3)"], [["Buck", "<i>m</i> below 0.92", S("d", "A") + " = <i>m</i>", S("d", "B") + " = 0, Q4 stays closed"], ["Both", "<i>m</i> between 0.92 and 1.08", S("d", "A") + " = 0.92 · min(<i>m</i>, 1)", S("d", "B") + " = 1 − 0.92 / max(<i>m</i>, 1)"], ["Boost", "<i>m</i> above 1.08", S("d", "A") + " = 1, Q1 stays closed", S("d", "B") + " = 1 − 1/<i>m</i>"]], "k")}
<p><b>Why the middle region?</b> At 47 V the buck stage would need a pause of only 2 % of the cycle, 160 ns. Two dead times of {ns(Dc['t_dead'],0)} do not leave a clean pulse. So both legs get at least {100*Dc['d_t']:.0f} % = {ns(Dc['d_t']*T,0)}. In all three regions the ratio (share of Q1) / (share of Q4) is exactly <i>m</i>. That is why the output does not jump when the region changes:</p>
{calc(("Just below, <i>m</i> = 0.92", f"{S('d','A')} / (1 − {S('d','B')})", "0.92 / 1", "0.92"), ("Just above, both legs", f"0.92 · <i>m</i> / (1 − 0.08)", "0.92 · 0.92 / 0.92", "0.92"), ("48 V to 48 V: " + S("m"), "with the losses", "", V(Dc["m_pt"][2], 4)), (S("d", "B"), f"1 − 0.92 / {S('m')}", f"1 − 0.92 / {V(Dc['m_pt'][2],4)}", V(Dc["dB"][2], 4)), (S("I", "L"), f"6.25 / (1 − {S('d','B')} + {S('t','dead')}{S('f','s')})", "6.25 / 0.9095", f"{V(Dc['I_L'][2],2)} A"))}
<p>The change back happens at a distance of {V(Dc['h_off'],2)} instead of {V(Dc['h_on'],2)}, so the region does not chatter.</p>
<p><b>The classical buck-boost</b> does it in a simpler way: Q1 and Q3 close together, Q2 and Q4 close together. Then the whole energy must go into the choke and out again:</p>
{tab(["48 V to 48 V, 12.5 A, one phase", "Three regions", "Classical"], [["Duty cycle", f"A {V(Dc['dA'][2],2)}, B {V(Dc['dB'][2],3)}", V(Dc["D_cl"][2], 2)], ["Choke current", f"{V(Dc['I_L'][2],2)} A", f"6.25 / (1 − 0.5) = {V(Dc['I_cl'][2],1)} A"], ["Ripple", f"{V(Dc['dI'][2],2)} A", f"48 · 0.5 / 1.95 = {V(Dc['dI_cl'][2],1)} A"], ["Heat of both phases, conduction", f"<b>{V(Dc['P_mod'][2],2)} W</b>", f"<b>{V(Dc['P_cl'][2],2)} W</b>"], ["Heat in the model", f"{V(r['c1']['P_all'],2)} W", f"{V(r['c2']['P_all'],2)} W"]], "k")}
<p>So three regions need a little more logic, and give back two thirds of the conduction loss.</p>
<p><b>Who ends the pulse?</b> In voltage mode both duty cycles are simply compared with the clock. In current mode the comparator ends the pulse of the leg that has to control: leg A while {S('m')} is below {Dc['m_dn']}, leg B from {V(Dc['m_up'],2)} on. The other leg gets its time from the rule. The comparator may not hold a pulse longer than {V(Dc['D_amx'],2)} (leg A) or {V(Dc['D_bmx'],2)} (leg B) of the cycle.</p>
{mp("Dc.d_t", "Dc.h_on", "Dc.h_off", "Dc.m_up", "Dc.m_dn", "Dc.bb", "Dc.f_bb", "Dc.th_0", "Dc.D_amx", "Dc.D_bmx", "Dc.m_max", ("Dc.m_pt", "a result: start value of the tests"), ("Dc.I_cl", "a result: compare with test C, classical"), ("Dc.P_cl", "a result: compare with test C, classical"))}

<h3>5.4 [N4] Synchronous rectifier, dead time, two phases</h3>
<p><b>Step 1: the MOSFET.</b> The switch nodes see at most {Dc['V_ihi']} to {Dc['V_bbov']} V, so a 100 V type keeps a good distance. It gets warm, and then its resistance is higher:</p>
{calc((S("R", "on"), "4.9 mΩ · 1.55", "largest value at 25 °C, factor at 100 °C", mO(Dc["R_on"], 2)))}
<p><b>Step 2: diode or MOSFET?</b> At 24 V the lower switch Q2 carries 10 A for {V(100*(1-Dc['dA'][0]),0)} % of the cycle. Three ways to build it:</p>
{calc(("Only the body diode", f"{S('I','L')} · ({S('V','BD')} + {S('R','BD')}{S('I','L')}) · (1 − {S('D')})", "10 · 0.82 · 0.4885", f"{V(Dc['P_bd'],2)} W"), ("A Schottky diode", f"(0.475 · {S('I','L')} + 0.006 · {S('I','RMS')}²) · (1 − {S('D')})", "(4.75 + 0.619) · 0.4885", f"{V(Dc['P_scho'],2)} W"), ("Q2 as a switch", f"{S('R','on')} · {S('I','RMS')}² · (1 − {S('D')})", "7.595 mΩ · 103.1 · 0.4885", f"<b>{V(Dc['P_q2'],2)} W</b>"))}
<p>A factor of ten. This is called synchronous rectification: the MOSFET closes exactly when a diode would conduct.</p>
<p><b>Step 3: dead time.</b> If Q1 and Q2 were closed together, they would short-circuit the 48 V. So between them both are open for a moment. The time must be longer than the difference of their delays:</p>
{calc((S("t", "min"), "turn-off delay + fall time − turn-on delay", "22 + 6 − 7 ns", ns(Dc["t_dmin"])), (S("t", "dead"), f"{Dc['n_dead']} solver steps", f"3 · {V(1e9*h,2)} ns", f"{ns(Dc['t_dead'],1)}"), ("Body diodes, 24 V", f"2 phases · 2 gaps · {S('t','dead')}{S('f','s')} · {S('I','L')} · 0.82 V", "4 · 0.0075 · 10 · 0.82", f"{V(Dc['P_dt'][0],2)} W"))}
<p>Ready-made controllers use 40 to 45 ns. Much longer costs heat, much shorter costs the MOSFETs.</p>
<p><b>Step 4: two phases.</b> Phase 2 starts half a cycle later. While one current rises the other one falls. What is left of the ripple at the common point?</p>
{calc(("Remaining part", f"|1 − 2{S('D')}| / max({S('D')}, 1 − {S('D')})", "", "0 at one half"), ("24 V", f"0.0229 / 0.5115 · {V(Dc['dI'][0],2)} A", "", f"{V(Dc['dI_sum'][0],2)} A"), ("12 V (test): one choke", f"12 · (1 − 0.25) / ({S('L')} · {S('f','s')})", "9 / 1.95", f"{V(Dc['dI_rc'],2)} A"), ("12 V (test): both together", "0.5 / 0.75 · 4.62 A", "", f"{V(Dc['dI_rs'],2)} A"))}
<p>Besides, half the current in each choke means a quarter of the loss in each, so half of the loss in total. And the heat is spread over more parts.</p>
<p><b>Step 5: all losses.</b> The crossing of voltage and current takes {S('t','sw')} = {S('Q','sw')} · {S('R','g')} / (12 V − {S('V','plateau')}) = 12.2 nC · 6 Ω / 8 V = {V(1e9*Dc['t_sw'],2)} ns. For each switching leg at 24 V:</p>
{calc(("Crossing, on and off", f"½ · ({S('I','valley')} + {S('I','pk')}) · {S('t','sw')}", f"½ · ({V(Dc['I_L'][0]-Dc['dI'][0]/2,2)} + {V(Dc['I_pk'][0],2)}) · 9.15 ns", f"{V(1e9*cross,0)} nC"), ("Recovery and output charge", f"{S('Q','rr')} + {S('Q','oss')}", "249 + 128", "377 nC"), ("Both phases", f"2 · {S('f','s')} · {S('V','i')} · sum", f"2 · 130 kHz · 48 V · {V(1e9*(cross+377e-9),0)} nC", f"{V(Dc['P_sw'][0],2)} W"))}
{tab(W4, [row4("Resistance of the MOSFETs, W", lambda k: Dc["P_con"][k]), row4("Copper of both chokes, W", lambda k: Dc["P_cu"][k]), row4("Body diodes in the dead time, W", lambda k: Dc["P_dt"][k]), row4("<b>Sum that the model shows, W</b>", lambda k: Dc["P_mod"][k], b=True), ["The model, W"] + [V(r[q]["P_all"] if q != "a" else r["a"]["pt2"]["P_all"], 2) for q in ("A", "a", "c1", "B")],
  row4("Switching, by hand only, W", lambda k: Dc["P_sw"][k]), row4("Gate drive, by hand only, W", lambda k: Dc["P_g"][k]), row4("<b>Everything, W</b>", loss, b=True), row4("Efficiency", lambda k: 100 * Dc["eta"][k], lambda x: V(x, 1) + " %", True), row4("Hottest MOSFET Q1, W", lambda k: Dc["P_q1"][k]), row4("Its temperature, heatsink 80 °C", lambda k: Dc["T_q1"][k], lambda x: V(x, 0) + " °C")], "k")}
<p>Near 48 V both legs switch, so the switching loss is the largest there. The model has ideal switches: <b>its heat meters show only the first three lines</b>. The body diodes cause more than half of the switching loss with their recovery. MOSFETs with a faster diode or GaN transistors would save most of it.</p>
{mp("Dc.R_on", "Dc.V_bd", "Dc.R_bd", "Dc.G_off", "Dc.V_gate", "Dc.V_th", "Dc.n_dead", "Dc.sync", "Dc.ph2", ("Dc.dI_rs", "a result: compare with test A at 12 V"), ("Dc.P_bd", "a result: compare with test d, body diode only"), ("Dc.P_mod", "a result: compare with tests A to C"), ("Dc.T_q1", "a result; the model has no temperature"))}

<h3>5.5 [N5] Battery converter, both directions</h3>
<p><b>Step 1: how much power?</b> When the mains fails, the pack has to feed everything on the 48 V bus:</p>
{calc((S("P", "other"), "(45 + 25) W / 0.87 + 100 W / 0.95", "80.5 + 105.3", f"{V(Dc['P_bus'],0)} W"), (S("P", "back"), f"600 W / 0.94 + {S('P','other')}", f"638.3 + {V(Dc['P_bus'],1)}", f"{V(Dc['P_back'],0)} W"), ("Choke current", f"{S('P','back')} / {S('V','ups')}", f"{V(Dc['P_back'],0)} / 46", f"{V(Dc['I_bd'],1)} A"), ("Time with a full pack", f"51.2 V · 20 Ah / {S('P','back')}", f"1024 Wh / {V(Dc['P_back'],0)} W", f"{V(hours,2)} h"))}
<p>So the limit of the choke current is {Dc['I_blim']} A, and the trip {Dc['I_btr']} A. The same choke as before is enough.</p>
<p><b>Step 2: how much is left for charging?</b> With mains the LLC converter gives {DCDC['Pout']} W. If the bench takes its full power, the pack only gets the rest:</p>
{calc((S("P", "left"), f"1000 W − {S('P','back')}", f"1000 − {V(Dc['P_back'],0)}", f"{V(Dc['P_sur'],0)} W"), ("Charging current then", f"{S('P','left')} / {S('V','pack')}", f"{V(Dc['P_sur'],0)} / 52.9", f"{V(Dc['P_sur']/52.9,2)} A instead of 4 A"))}
<p><b>Step 3: charging.</b> The pack lies above 48 V, so leg B switches. At the charging voltage of {Dc['V_cv']} V:</p>
{calc((S("d", "B"), f"1 − {S('V','i')} / {S('V','cv')}", "1 − 48 / 55.2", V(Dc["dB_b"], 3)), ("Choke current", f"4 A · {S('V','cv')} / {S('V','i')}", "4 · 1.15", f"{V(Dc['I_Lb'],1)} A"), ("Its ripple", f"{S('V','i')} · {S('d','B')} / ({S('L','B')} · {S('f','s')})", "48 · 0.1304 / 1.95", f"{V(Dc['dI_b'],2)} A"), ("Conduction loss, charging", f"{S('R','s')} · {S('I','RMS')}²", f"17.83 mΩ · ({V(Dc['I_Lb'],1)}² + {V(Dc['dI_b']**2/12,2)})", f"{V(Dc['P_bch'],2)} W"), ("Conduction loss, backup", f"{S('R','s')} · {V(Dc['I_bd'],1)}²", "", f"{V(Dc['P_bdi'],1)} W"))}
<p><b>Why no mode switch?</b> The output side of the converter is a voltage source with the value {S('m')} · {S('V','i')}. If it is a little higher than the pack, current flows into the pack; a little lower, and it flows back. The whole path has {mO(Dc['R_s'],0)}. So the difference between + 4 A and − 17 A is only 21 A · 17.8 mΩ = {V(21*Dc['R_s'],2)} V, less than 1 % of the duty cycle. The current loop finds it by itself.</p>
<p><b>Sampling at the right moment.</b> The carrier is a triangle: 1 at the start of the cycle, 0 in the middle, 1 at the end. So every pulse of Q7 lies around the start of a cycle. In the middle of the pulse the rising current passes exactly its average value. There the controller takes its sample, and no filter is needed.</p>
{mp("Dc.L_b", "Dc.R_Lb", "Dc.C_pk", "Dc.ESR_pk", "Dc.R_pk", ("Dc.I_bd", "a result: compare with test e"), ("Dc.P_sur", "a result: compare with test e, before the failure"), ("Dc.dI_b", "a result for 55.2 V; test E uses 52.9 V"))}

<h3>5.6 [N6] Voltage mode and current mode</h3>
<p><b>Measuring.</b> Filter {us(Dc['tau_o'],0)}, 16 bits for 75 V, one sample every {us(Ts,1)}. One step is 75 V / 65 536 = {mV(Dc['LSB'],2)}.</p>
<p><b>Voltage mode: a swing to fight with.</b> The controller sets a voltage in front of the choke. Choke and capacitor are a swing with the corner frequency</p>
{calc((S("f", "0"), f"1 / (2π · √({S('L')}/2 · {S('C','OUT')}))", "1 / (2π · √(7.5 µH · 940 µF))", f"{V(Dc['f_0'][0],0)} Hz"))}
<p>Above it the phase falls by 180°. So the controller needs two zeros, at {Dc['f_zv'][0]} and {Dc['f_zv'][1]} Hz, and a pole at {kHz(Dc['f_pv'],0)}. With 1/(2π·{Dc['f_zv'][0]}) = {V(1e6*wz[0],0)} µs, 1/(2π·{Dc['f_zv'][1]}) = {V(1e6*wz[1],0)} µs and 1/(2π·40 kHz) = {V(1e6*wp,2)} µs:</p>
{calc((S("K", "i"), f"gain 1 at {Dc['f_cv']} Hz, from <code>dc_loop.m</code>", "", f"{V(Dc['K_iv'],1)} V/(V·s)"), (S("K", "p"), f"{S('K','i')} · (sum of the zeros − pole)", f"{V(Dc['K_iv'],1)} · {V(1e6*tv,1)} µs", f"{V(Dc['K_pv'],3)} V/V"), (S("K", "d"), f"{S('K','i')} · (product of the zeros − {V(1e6*tv,0)} µs · {V(1e6*wp,2)} µs)", f"{V(Dc['K_iv'],1)} · {V(1e9*(wz[0]*wz[1]-tv*wp),1)}·10⁻⁹ s²", f"{V(1e6*Dc['K_dv'],1)} µs"))}
<p><b>Current mode: the swing is gone.</b> Here the controller only says "peak current 13 A". The comparator does this in every single cycle, so the choke becomes a current source. Only the capacitor is left, and a simple PI controller is enough:</p>
{calc((S("K", "p"), f"2π · {S('f','c')} · {S('C','OUT')} / 2 phases", "2π · 2500 · 470 µF", f"{V(Dc['K_p'],2)} A/V"), (S("K", "i"), f"{S('K','p')} · 2π · {S('f','c')}/8", f"{V(Dc['K_p'],2)} · 2π · 312.5", f"{V(Dc['K_i'],0)} A/(V·s)"))}
<p><b>Loop gain at {fg} Hz, step by step,</b> for 24 V and 20 A:</p>
{calc((f"|{S('Z','o')}|", "capacitor, load and the small back effect of the ripple in parallel", f"about 1 / (2π · {fg} · 940 µF)", f"{mO(abs(Zo))}, {neg(V(ph(Zo),0))}°"), ("Two phases", f"2 · {S('Z','o')}", "", f"{V(2e3*abs(Zo),1)} mV/A"), ("Comparator, once per cycle", "from the slope, nearly 1 here", "", f"{V(abs(He),3)}, {neg(V(ph(He),0))}°"), ("Delay and filter", f"360° · {fg} · 1.5 · {us(Ts,1)} + filter", f"{V(360*fg*1.5*Ts,1)}° + {V(math.degrees(math.atan(w(fg)*Dc['tau_o'])),1)}°", f"{neg(V(ph(dl),1))}°"), ("Controller", f"{S('K','p')} + {S('K','i')} / (j · 2π · {fg})", f"{V(Dc['K_p'],2)} − j · {V(Dc['K_i']/w(fg),2)}", f"{V(abs(Cp),2)} A/V, {neg(V(ph(Cp),0))}°"),
  ("Product", "gains multiplied, angles added", f"{V(2*abs(Zo)*abs(He)*abs(dl),4)} · {V(abs(Cp),2)}", f"{V(abs(Gp*Cp),2)}, {neg(V(ph(Gp)+ph(Cp),0))}°"), ("Distance to − 180°", "180° − …", f"180 − {V(-(ph(Gp)+ph(Cp)),0)}", f"<b>{V(Dc['p_i'][1],0)}°</b>, the model shows {V(r['g'][1]['p'],0)}°"))}
{tab(W4, [row4("Current mode: crossover, Hz", lambda k: Dc["f_x"][k], lambda x: V(x, 0)), row4("Phase margin", lambda k: Dc["PM"][k], lambda x: V(x, 0) + "°"), row4("Gain margin, dB", lambda k: Dc["GM"][k], lambda x: V(x, 1)), row4("Voltage mode: crossover, Hz", lambda k: Dc["f_xv"][k], lambda x: V(x, 0)), row4("Phase margin", lambda k: Dc["PMv"][k], lambda x: V(x, 0) + "°"), row4("Gain margin, dB", lambda k: Dc["GMv"][k], lambda x: V(x, 1))], "k")}
<p>One set of gains is enough for the whole range. Both kinds give a similar crossover here. So why current mode?</p>
<p><b>Two reasons.</b> First, the limit in every cycle comes for free: {Dc['I_lim']} A, even in a short circuit. Second, the phases share the current by themselves. In voltage mode nobody watches it: if phase 2 is on for only 0.5 % less, the small resistances have to make up the difference:</p>
{calc(("Each phase is off by", f"0.005 · {S('D')} · {S('V','i')} / (2 · {S('R','s')})", "0.005 · 0.5115 · 48 / 35.7 mΩ", f"±{V(Dc['dI_mis'],1)} A, so {V(10+Dc['dI_mis'],1)} A and {V(10-Dc['dI_mis'],1)} A"))}
<p><b>The price: slope compensation.</b> Let one cycle start with 1 A too much. The comparator then ends the pulse earlier, and the current falls for a longer time. At the end of the cycle the error has a new size:</p>
{calc(("Factor without slope, 36 V", f"− {S('m','2')} / {S('m','1')} = − {S('V','o')} / ({S('V','i')} − {S('V','o')})", "− 36 / 12", f"<b>{neg(V(Dc['al_0'],0))}</b>: it grows"), ("Slope of the falling current", f"{S('V','i')} · 0.92 / {S('L')}", "48 · 0.92 / 15 µH", f"{V(1e-6*Dc['m_2'],2)} A/µs"), ("Smallest slope compensation", "one half of it", "", f"{V(1e-6*Dc['m_amin'],2)} A/µs"), ("Chosen", f"{V(Dc['m_a']/Dc['m_amin'],2)} times the smallest", "", f"{V(1e-6*Dc['m_a'],1)} A/µs = {V(Dc['S_a'],1)} A per cycle"), ("Factor with slope, 36 V", f"− ({S('m','2')} − {S('m','a')}) / ({S('m','1')} + {S('m','a')})", "− (2.4 − 2.0) / (0.8 + 2.0)", f"<b>{neg(V(Dc['al_1'],3))}</b>: gone after two cycles"))}
<p>Above a duty cycle of one half the factor without slope is larger than 1. Long and short pulses take turns, and you can hear the choke.</p>
<p><b>A small trick in the model.</b> The slope is zero at the expected end of the pulse, not at its start: {S('S','a')} · (θ − {S('D','now')}). So <code>i_cmd</code> is the real peak current, and nothing jumps when the region changes.</p>
<p><b>Protection.</b> Limit {Dc['I_lim']} A in every cycle, above the largest normal peak of {V(Dc['I_pk'][0],1)} A. Trip {Dc['I_trip']} A, where the choke has lost 10 %. Overvoltage trip {Dc['V_bbov']} V with its own wire. A fault must last {Dc['n_trip']} solver steps = {ns(Dc['t_tr'])}, then the latch is set.</p>
{mp("Dc.a_o", "Dc.LSB", "Dc.t_set", "Dc.V_set", "Dc.V_omax", "Dc.S_ref", "Dc.ctrl", "Dc.K_p", "Dc.K_i", "Dc.K_pv", "Dc.K_iv", "Dc.b_d", "Dc.a_d", "Dc.S_a", "Dc.I_lim", "Dc.I_trip", "Dc.V_bbov", "Dc.n_trip", "Dc.k_pg", "Dc.en_bb", "Dc.k_mis", "Dc.k_ohp", "Dc.a_tst", "Dc.f_tst", "Dc.a_m", "Dc.f_m", "Dc.m_s", "Dc.t_s", ("Dc.PM", "results of dc_loop.m, current mode; compare with test g"), ("Dc.dv", "a result: compare with test F"), ("Dc.dvv", "a result: compare with test f"), ("Dc.al_1", "a result: compare with test G"), ("Dc.dI_mis", "a result: compare with test D"))}

<h3>5.7 [N7] Constant current, constant voltage</h3>
<p><b>Inside: the current loop.</b> It compares the sampled choke current with the wanted one and changes the voltage at the choke. The voltage of the pack is added directly, so the loop only has to find the small rest:</p>
{calc((S("K", "pc"), f"2π · {S('f','ci')} · {S('L','B')}", "2π · 3200 · 15 µH", f"{V(Dc['K_pc'],3)} V/A"), (S("K", "ic"), f"{S('K','pc')} · 2π · 320", "", f"{V(Dc['K_ic'],0)} V/(A·s)"), ("Phase margin", "from <code>dc_loop.m</code>", "", f"{V(Dc['PMi'],0)}° at {V(Dc['f_xi'],0)} Hz"))}
<p><b>Wish 1, constant voltage.</b> With the pack connected, its {mO(Dc['R_pk'],0)} are the plant. But the BMS may open its switch at any time, and then only C_PK is left: a pure integrator. The loop must work in both cases:</p>
{calc((S("K", "0"), f"2π · 150 Hz / {S('R','pk')}", "942.5 / 30 mΩ", f"{V(cv,0)} A/(V·s)"), (S("K", "pu"), f"1.4 · √({S('K','0')} · {S('C','PK')})", f"1.4 · √({V(cv,0)} · 940 µF)", f"{V(Dc['K_pu'],2)} A/V"), (S("K", "iu"), f"{S('K','0')} · (1 + {S('K','pu')} · {S('R','pk')})", f"{V(cv,0)} · 1.228", f"{V(Dc['K_iu'],0)} A/(V·s)"), ("Phase margin with the pack", "from <code>dc_loop.m</code>", "", f"{V(Dc['PMu'],0)}° at {V(Dc['f_xu'],0)} Hz"), ("Phase margin without the pack", "from <code>dc_loop.m</code>", "", f"{V(Dc['PMu0'],0)}° at {V(Dc['f_xu0'],0)} Hz"))}
<p>{V(Dc['PMu0'],0)}° is not much, but this case only has to end without damage, test J.</p>
<p><b>Wish 2, hold the bus.</b> All capacitors on the bus together, and a crossover of {Dc['f_cb']} Hz:</p>
{calc((S("C", "bus"), f"{S('C','O')} + {S('C','48')} + 2 · {S('C','IN')}", "2200 + 1000 + 200", uF(cb)), (S("K", "pb"), f"2π · 500 · {S('C','bus')}", "", f"{V(Dc['K_pb'],2)} A/V"), (S("K", "ib"), f"{S('K','pb')} · 2π · 100", "", f"{V(Dc['K_ib'],0)} A/(V·s)"), ("Phase margin", "loads with constant power make it a little worse", "", f"{V(Dc['PMb'],0)}°, without C_O {V(Dc['PMb0'],0)}°"))}
<p>While the mains is there, the bus lies at 47.8 V. This controller sees "1.8 V too much" and would allow any charging current, so it does not disturb. When the bus falls to {Dc['V_ups']} V, its wish becomes smaller than all the others, then negative.</p>
<p><b>Wish 3, the power that is left:</b> (1000 W − other loads − bench power / 0.94) / {S('V','pack')}, at most {Dc['P_chg']} W. <b>Wish 4, constant current:</b> {Dc['I_bcc']} A, and 0 A after the pack is full.</p>
<p><b>The clean handover.</b> Three controllers wait while one works. An integrator that waits would run to its limit, because its error never becomes zero. This is called <b>windup</b>, and later it takes a long time to come back. So each waiting controller is led along: its integrator gets {S('K','t')} · (chosen current − own wish) added.</p>
{calc((S("K", "t"), "0.2 / controller step", "0.2 / 15.38 µs", f"{V(Dc['K_t'],0)} 1/s"), ("Distance while waiting", "error · " + S("K", "ib") + " / " + S("K", "t"), "1.8 V · 6711 / 13 000", f"{V(1.8*Dc['K_ib']/Dc['K_t'],2)} A"))}
<p>So the bus controller stays only 1 A above the chosen current, and it takes over at once. With <code>Dc.aw</code> = 0 it waits at its limit of {Dc['u_far']} A. Graph H2 shows the difference: without this small addition the whole supply goes down.</p>
<p><b>When is the pack full?</b> If the voltage loop is at work, and the current stays below {Dc['I_end']} A (0.05 C) for {ms(Dc['t_full'])}. In a real charger this would be some seconds. The controller samples the pack current at the moment when Q8 is open, and then a part of it comes from C_PK. So the first sample below 1 A appears at a slightly higher average current:</p>
{calc((S("I", "end") + ", average", f"1 A · (1 + {S('ESR','PK')} / {S('R','pk')})", "1 · (1 + 5/30)", f"{V(Dc['I_endm'],2)} A"), ("Charging voltage", "16 cells · 3.45 V", "", f"{Dc['V_cv']} V"), ("Start again below", "16 cells · 3.35 V", "", f"{Dc['V_re']} V"))}
<p><b>Trips.</b> {Dc['I_btr']} A in the choke or {Dc['V_pkov']} V at the pack side: FAULT_B goes to the latch of [N6]. Below {Dc['V_pklo']} V at the pack no more discharge.</p>
{mp("Dc.I_bcc", "Dc.P_chg", "Dc.eta_be", "Dc.V_cv", "Dc.K_pu", "Dc.K_iu", "Dc.I_end", "Dc.t_full", "Dc.V_re", "Dc.V_ups", "Dc.K_pb", "Dc.K_ib", "Dc.V_pklo", "Dc.K_t", "Dc.aw", "Dc.u_far", "Dc.K_pc", "Dc.K_ic", "Dc.I_blim", "Dc.u_Lm", "Dc.I_btr", "Dc.V_pkov", "Dc.en_bat", ("Dc.I_endm", "a result: compare with test H"), ("Dc.PMu0", "a result of dc_loop.m: see test J"), ("Dc.PMb", "a result of dc_loop.m: see test e"))}

<h3>5.8 Neighbours and solver steps</h3>
<p><b>Topics 1 to 5 as a small circuit.</b> In topic 5 a load step of {V(500/48,1)} A made a dip of {V(I['dv'][0],2)} V. A choke with a resistor across it, in front of the same capacitors, gives the same dip:</p>
{calc((S("Z", "up"), f"dip / (step · {V(I['dv'][0]/U['Z_up']/(500/48),3)})", f"{V(I['dv'][0],3)} V / (10.42 A · {V(I['dv'][0]/U['Z_up']/(500/48),3)})", mO(U["Z_up"], 0)), (S("L", "UP"), f"({S('C','O')} + {S('C','48')}) · {S('Z','up')}²", "3200 µF · 0.0841²", uH(U["L_up"])), (S("R", "UPX"), f"{S('Z','up')} / (2 · 0.7)", "84.1 / 1.4 mΩ", mO(U["R_upx"], 0)), ("Solver step", "1 / (800 · 65 kHz)", "", f"{ns(h,2)}, 400 steps per cycle"), ("Dead time in steps", "57.7 ns / 19.23 ns", "", f"{Dc['n_dead']}"))}
<p><b>The battery</b> is a voltage that follows the charge, with {mO(Dc['R_pk'],0)} in series. Topic 7 replaces it by a real cell model. Charging {D['Q_pk']} Ah takes five hours, so the test H runs the charge 4000 times faster.</p>
{mp("Up.V_src", "Up.L_up", "Up.R_upx", "Up.C_O", "Up.ESR_O", "Up.R_path", "Up.v_48", "Up.t_P", "Up.P_oth", "Up.aux", "Up.t_off", "Up.t_on", "Up.t_ext", "Down.R_bb", "Down.t_bb", "Down.I_bb", "Down.t_sb", "Down.R_sb", "Down.soc", "Down.V_oc", "Down.Q_pk", "Down.k_fast", "Down.soc_0", "Down.t_cut", "Down.bat", "Dc.Ts", "Dc.Ts_log")}
<p><b>Start values.</b> All zero means a cold start. The tests begin at the working point, to save time.</p>
{mp("Dc.v_o0", "Dc.i_L0", "Dc.r_0", "Dc.x_0", "Dc.x_0v", "Dc.m_0", "Dc.v_pk0", "Dc.i_B0", "Dc.x_cv0", "Dc.x_b0", "Dc.m_b0")}
<h3>5.9 The test results</h3>
<p><code>test_T06_DC_DC_Conversion</code> runs the model in 21 parts and compares {NCHK} numbers. "Limit" means: the model must stay on the right side of this number.</p>
""" + re.sub(r"<td>[\d.]+e-0[4-9]</td>", "<td>&lt; 0.001</td>", gk.checks().replace(">-0.0 %", ">0.0 %").replace(">+0.0 %", ">0.0 %"))

# ---------------------------------------------------------------- section 6
body += f"""
<h2 class="new">6. Waveforms, step by step</h2>
<p>All graphs are drawn by MATLAB from the results of the tests. Run <code>plot_T06_waveforms</code> to open them as MATLAB windows, where you can zoom. A black circle with a number is a measured point; the table below the graph explains it.</p>
<h3>6.1 Buck region: two cycles at 24 V and 20 A</h3>
""" + graph("A1", "24 V and 20 A. The dashed lines mark the start of a cycle of phase 1.") + \
    look("Start at the top: Q1 and Q2 are never on together. While Q1 is on, the switch node lies at 48 V and the current rises. In the third panel the violet line is the current plus the slope compensation. Where it meets the grey line, the pulse ends.") + \
    points("A1", "Q1 is on: the switch node lies at the bus voltage, minus the small voltage across Q1.", f"The current has reached the command. By hand {V(Dc['I_pk'][0],2)} A.", f"Lowest point, just before the next pulse. By hand {V(Dc['I_L'][0]-Dc['dI'][0]/2,2)} A.", "Phase 2 has its top when phase 1 has its bottom.", f"Both together: nearly a straight line of 20 A. The ripple of {V(r['A']['dI'])} A in each choke has shrunk to {V(r['A']['pp_sum'],2)} A.") + \
    tab(["Interval", "What is on", "In plain words"], [[f"0 to {V(t('A1',2))} µs", "Q1, Q4", "48 V on the left of the choke, 24 V on the right: the current rises with 1.6 A per µs."], ["58 ns gap", "body diode of Q2, Q4", "The current cannot stop. It finds its way through the diode."], [f"{V(t('A1',2))} to {V(t('A1',3))} µs", "Q2, Q4", "0 V on the left: the choke pushes the current on, and it falls."], ["58 ns gap", "body diode of Q2, Q4", "Q2 is already off, Q1 not yet on."]], "iv") + f"""
<h3>6.2 One phase or two</h3>
""" + graph("A2", "12 V at the output. Top: one phase alone. Middle: two phases. Bottom: what is left of the ripple.") + \
    look("At 24 V the cancellation is perfect, so this graph uses 12 V, a harder case. Compare the red and the green line in the lowest panel.") + \
    points("A2", "One phase has to carry the whole current.", "With two phases, each choke has the same ripple but only half of the average current.", f"Top of the remaining ripple. From top to bottom it is {V(r['a']['pp2'],2)} A instead of {V(r['a']['pp1'],2)} A, and it is twice as fast. By hand {V(Dc['dI_rs'],2)} A.") + \
    f"<p>The output voltage profits even more: {V(1e3*r['a']['ppo2'],0)} mV of ripple instead of {V(1e3*r['a']['ppo1'],0)} mV.</p>" + \
    graph("A3", "The input side at 30 V and 20 A: what Q1 and Q1b take, what C_IN gives, and what comes from the bus.") + \
    look("Duty cycle 0.64: for a part of the cycle both upper switches are on together, and the input must deliver twice the current.") + \
    points("A3", "Both upper switches are on.", "Only one is on.", "C_IN helps: a negative value means that it gives current.", f"The current from the bus is smoother, but not flat. C_IN and C_48 share the work, so C_IN carries only {V(r['a']['pt2']['i_Ci'])} A RMS here. By hand all pulses together have {V(Dc['I_cin'][1],2)} A, in the model {V(r['a']['i_pulse'],2)} A.") + f"""
<h3>6.3 Boost region: two cycles at 60 V and 10 A</h3>
""" + graph("B1", "60 V and 10 A. Q1 is closed all the time; leg B works.") + \
    look("Now the current rises while Q3 is on. Look at the fourth panel: Q4 delivers blocks of current, and C_OUT must fill the gaps.") + \
    points("B1", "Q4 is on: the switch node of leg B lies at the output voltage.", f"Top of the choke current at the end of the Q3 pulse. By hand {V(Dc['I_pk'][3],2)} A.", "Q4 takes over the whole choke current at once.", "While Q3 is on, C_OUT alone feeds a part of the load.", f"The jump of the ripple comes from the 5 mΩ of the capacitor. From top to bottom {V(1e3*r['B']['pp_o'],0)} mV, by hand {V(1e3*Dc['dV_o'][3],0)} mV.") + f"""
<h3>6.4 The right-half-plane zero</h3>
""" + graph("B2", f"The ratio m jumps up at 0 µs. Test choke of {uH(Dc['L_x'],0)}, average of each cycle.") + \
    look("We ask for more, and first we get less. This is the strange zero of section 5.2.") + \
    points("B2", f"Less current into the output, because Q4 is closed for a shorter time. By hand {neg(V(r['b']['hand_d'],2))} A for the jump alone; here the choke current has already grown a little.", f"Back at the old value after {V(t('B2',2),0)} µs. By hand {us(Dc['t_x'],0)}.", "Only now the output gets more.", "The choke current rises from the first moment on. It just takes time.") + f"""
<h3>6.5 Through all three regions</h3>
""" + graph("C1", "The set point runs from 40 V to 56 V, and the bus stays at 48 V.") + \
    look("Two things must be true in the upper panel: red and grey lie on each other, and there is no step where the region changes. The jumps in the duty cycles belong together: both legs change at the same moment, and their ratio stays.") + \
    points("C1", f"The ratio m has come closer than {V(Dc['h_on'],2)} to 1: now both legs switch. By hand {V([c for c in r['checks'] if 'both legs switch from' in c['what']][0]['hand'])} V.", "The share of leg A jumps down by 8 %, and leg B begins with 8 %. The output does not notice it.", "The output is as high as the input. From here on leg B is controlled by the comparator.", f"Far enough away from 48 V: Q1 stays closed, only leg B works.", "At 56 V: 1 − 48/56 = 0.143, plus the losses.") + \
    f"<p>Largest distance between output and set point on the whole way: {V(r['C']['e'],2)} V.</p>" + \
    graph("C2", "48 V from 48 V. Top: three regions. Below: the classical buck-boost.") + \
    look("Same job, same choke, same load. In the three-region mode the choke is connected to both sides most of the time, and nothing happens: the current is flat.") + \
    points("C2", f"Small top with three regions. Average {V(r['c1']['i_L'],2)} A, close to the 6.25 A of the load.", f"Classical: top at {V(y('C2',2),0)} A, average {V(r['c2']['i_L'],1)} A.", "Its lowest point. Ripple " + V(r["c2"]["dI"], 1) + " A.") + f"""
<h3>6.6 Dead time and synchronous rectifier</h3>
""" + graph("D1", "The moment when Q1 opens. Time in nanoseconds.") + \
    look("Between the two dashed lines both MOSFETs are open. The current goes on, through the body diode of Q2.") + \
    points("D1", f"The body diode conducts: − (0.8 V + 2 mΩ · {V(Dc['I_pk'][0],0)} A).", f"Q2 is closed: only {V(-1e3*y('D1',2),0)} mV across its {mO(Dc['R_on'])}.") + \
    graph("D2", "The switch node near 0 V. Top: Q2 works. Bottom: Q2 never closes, and its body diode has to do everything.") + \
    look("The area under these curves, multiplied by the current, is heat.") + \
    points("D2", f"Q2 conducts. {V(-y('D2',1)/(1e3*Dc['R_on']),1)} A · {mO(Dc['R_on'])}.", "The short needle is the dead time.", "The body diode: ten times more voltage for the whole time.") + \
    f"<p>Leg A loses {V(r['d']['s0']['P_A'])} W with the diode and {V(r['A']['P_A'],1)} W with the MOSFET. In leg B, Q4 conducts all the time, so there the difference is even larger: {V(r['d']['s0']['P_B'])} W instead of {V(r['A']['P_B'],1)} W.</p>" + \
    graph("D3", f"Phase 2 is on for {V(100*(1-Dc['k_mt']))} % less than phase 1. Who watches the balance?") + \
    look("The same small error in both cases, a typical difference between two gate drivers.") + \
    points("D3", f"Voltage mode: phase 1 takes more and more. By hand {V(10+Dc['dI_mis'],1)} A.", f"Phase 2 takes the rest. By hand {V(10-Dc['dI_mis'],1)} A.", "Current mode: both phases get the same command, so both carry 10 A.") + f"""
<h3>6.7 Battery converter: charging, and the mains failure</h3>
""" + graph("E1", "Charging with 4 A at 52.9 V. The triangle, both limits, and the currents.") + \
    look("Where the triangle is higher than the red line, Q7 is on. This happens around the top, so the pulse lies in the middle between two lowest points.") + \
    points("E1", "End of the Q7 pulse, highest choke current.", f"Halfway between two pulses the current has its average value, about {V(r['E']['i_L'],1)} A. The same is true in the middle of the pulse, at the top of the triangle. There the controller takes its sample.", f"The pack gets {V(r['E']['i_pk'],2)} A on average. C_PK fills the short gap in the middle.") + \
    graph("E2", "The mains fails at 2 ms and comes back at 4.5 ms, with 600 W at the bench output.") + \
    look("Follow the grey line in the second panel, the chosen wish. First it lies on the green line (the power that is left). When the bus falls, the violet wish becomes smaller, and from then on the grey line follows it.") + \
    points("E2", f"Lowest point of the bus: {V(r['e']['v_min'],2)} V. The bench output may go on, because it stops only at {Dc['V_ilo']} V.", f"The bus is held near {Dc['V_ups']} V.", "The wish of the bus controller is now negative: take current out of the pack.", f"Before: the pack is charged with the power that is left. By hand {V([c for c in r['checks'] if 'before: charging' in c['what']][0]['hand'],1)} A into the pack; the choke carries 1.1 times more.", f"Backup: {V(-r['e']['i_back'])} A flow through the choke in the other direction. By hand {V(-r['e']['hand'],1)} A.", "The mains is back: charging goes on by itself.") + \
    f"<p>The current has turned round {us(r['e']['t_turn'],0)} after the failure. During this time the capacitors feed the bus. The bench output moves by {V(1e3*r['e']['dv_out'],0)} mV.</p>" + f"""
<h3>6.8 Load step: current mode and voltage mode</h3>
""" + graph("F1", "The load jumps from 10 A to 20 A at 0 µs.") + \
    look("Blue is the current mode, red the voltage mode. The first 50 µs are the same: there the controller can do nothing yet, and C_OUT feeds the load alone.") + \
    points("F1", f"Deepest point in current mode, {V(r['F']['dip'],2)} V below the start. By hand {V(r['F']['hand'],2)} V.", f"Deepest point in voltage mode, {V(r['f']['dip'],2)} V. By hand {V(r['f']['hand'],2)} V.", "Current mode: the choke current hardly goes higher than it has to.", "Voltage mode: the current swings over its goal, and so does the output.") + \
    "<p>The voltage mode is back sooner, but only because it swings: 0.3 ms after the step it is 0.2 V too high. It also drives the choke to 16 A instead of 14 A. Both are usable; the current mode is the calmer choice.</p>" + f"""
<h3>6.9 Slope compensation and loop gain</h3>
""" + graph("G1", "36 V at the output. Top: 1 A too much at the start, with slope compensation. Bottom: only 0.3 A too much, without it.") + \
    look("At time 0 the choke current is a little too high. Compare its lowest points from cycle to cycle. In the upper panel they become equal. In the lower panel each error is larger than the one before, and it changes its sign.") + \
    points("G1", "1 A too much.", f"One cycle later the error is − 0.14 A. By hand 1 A · ({neg(V(Dc['al_1'],3))}).", "Two cycles later it is gone.", f"Without slope compensation. The start is only 0.3 A too high.", "One cycle later the current is too low, by more than the first error.", "Two cycles later it is far too high.", f"Three cycles later it even runs below zero. By hand each error is {neg(V(Dc['al_0'],0))} times the one before.") + \
    graph("G2", "The same two cases later. Voltage of the switch node.") + \
    look("Top: all pulses are equal. Bottom: long and short pulses in turn. In hardware this is the first thing to look for when a converter makes noise.") + \
    graph("J1", "Loop gain in current mode. Lines: by hand. Circles: measured in the model with a small sine wave.") + \
    look("The crossover is where the gain passes 0 dB. The phase margin is the distance of the phase from −180° at this frequency.") + \
    points("J1", f"1000 Hz: gain {V(r['g'][0]['g'],2)}. By hand {V(r['g'][0]['hg'],2)}.", f"2500 Hz: gain {V(r['g'][1]['g'],2)}. By hand {V(r['g'][1]['hg'],2)}. The crossover is a little below.", f"5000 Hz: gain {V(r['g'][2]['g'],2)}. By hand {V(r['g'][2]['hg'],2)}.", f"Phase at 2500 Hz. The margin is 180° − {V(-y('J1',4),0)}° = {V(180+y('J1',4),0)}°.") + f"""
<h3>6.10 The end of charging</h3>
""" + graph("H1", "From constant current to constant voltage, and to the end. The charge runs 4000 times faster than in reality.") + \
    look("Two controllers, one handover. Nobody switches from one to the other: at about 3.4 ms the voltage wish becomes smaller than 4 A, and the current begins to fall.") + \
    points("H1", f"The handover. The pack is at {Dc['V_cv']} V, and from now on the voltage wish is the smallest. Later the voltage never goes more than {V(1e3*r['H']['over'],0)} mV higher.", f"Constant current: {V(r['H']['i_cc'],2)} A on average.", f"The current is small enough: the timer of {ms(Dc['t_full'])} starts. By hand {V(Dc['I_endm'],2)} A.", "FULL. The charging current goes to zero, and the voltage falls slowly.") + \
    graph("H2", "The mains fails. Green: waiting controllers are led along. Red: they are not.") + \
    look("This is the same circuit and the same failure. Only one number is different, <code>Dc.aw</code>.") + \
    points("H2", f"With the addition: the bus stops at {V(y('H2',1),1)} V.", f"Without it: after {ms(1e-6*t('H2',2))} the bus has fallen to {Dc['V_ilo']} V, and the bench output is switched off.", f"The reason: the bus controller had waited at its limit of {Dc['u_far']} A. It must first come down from there.") + f"""
<h3>6.11 Short circuit and overvoltage</h3>
""" + graph("I1", "A wire with 20 mΩ is put across the output at 0 µs.") + \
    look("The output voltage breaks down, but the choke current stops at 18 A. The bus voltage even rises a little, because the converter takes less power now.") + \
    points("I1", f"The capacitor empties into the short circuit. The first current is {V(r['I']['i_first'],0)} A: 24 V / (20 + 5 mΩ). It flows outside the converter.", f"{V(y('I1',2)/D['R_sb'],0)} A flow on through the wire, so {V(y('I1',2),2)} V are left at the output. The load takes the rest of the {V(r['I']['i_out'],0)} A.", f"The limit works in every cycle. Highest current {V(r['I']['i_max'],2)} A, and the trip at {Dc['I_trip']} A is not reached.") + \
    graph("I2", f"The output divider reports only {100*.8:.0f} % of the voltage.") + \
    look("The grey line is what the controller sees. It looks perfectly healthy, so it goes on. Only the second wire of the comparator knows the truth.") + \
    points("I2", f"The real output has passed {Dc['V_bbov']} V, and the trip comes.", f"A moment before, the controller sees only {V(y('I2',2),0)} V.", "Before that the limit has ended the pulses of both legs once. So the choke current falls quickly, and then it grows again.", "The battery converter has stopped too: one trip stops everything.", f"TRIP_DC is set, {ns(r['i']['dt'])} after the fault.") + f"""
<h3>6.12 Cold start, and the pack switch opens</h3>
""" + graph("K1", "Start from 0 V to 24 V with a load of 2.4 Ω.") + \
    look("The output follows the ramp like a shadow. The choke current is the load current plus the current that charges C_OUT.") + \
    points("K1", f"90 % of 24 V after {V(t('K1',1),2)} ms. By hand 21.6 V / (6 V/ms) = 3.6 ms.", f"Small overshoot, {V(r['K']['over'],2)} V.", f"Highest choke current, {V(r['K']['i_max'],1)} A, far below the limit of {Dc['I_lim']} A.") + \
    graph("K2", "The BMS opens its switch while 4 A flow into the pack.") + \
    look("Suddenly the 4 A have nowhere to go but into C_PK. Its voltage rises with about 4 V per millisecond, until the voltage controller takes over.") + \
    points("K2", f"Highest voltage at the open terminals. The trip lies at {Dc['V_pkov']} V.", f"The voltage settles near {Dc['V_cv']} V.", "Here the voltage wish becomes smaller than 4 A. From now on it is the chosen one.") + \
    "<h3>6.13 Healthy or faulty?</h3>" + tab(["Trace in the Scope", "Healthy", "Faulty", "First thing to check"], [
        ["<code>i_L1</code>, <code>i_L2</code>", "the same average", "one is higher", "voltage mode, or a current sensor with a wrong gain"],
        ["<code>v_SWA</code>, pulses", "all equally long", "long, short, long, short", "slope compensation missing or too small"],
        ["<code>v_SWA</code> in the dead time", "about − 0.8 V, 58 ns long", "0.8 V below ground all the time", "gate driver of Q2"],
        ["<code>v_out</code> near 48 V", "no step", "jumps of some hundred mV", "the two duty cycles do not follow one rule"],
        ["<code>v_out</code> after a load step", f"dip of {V(r['F']['dip'],1)} V, no swinging", "swings for a long time", "C_OUT has lost capacitance; gain too high"],
        ["<code>i_cmd</code>", "below 15 A", "stands at 18 A", "overload or short circuit at the output"],
        ["<code>v_48</code> without mains", f"{V(r['e']['v_bus'],1)} V", "falls without stopping", "pack not released (BAT_OK), pack empty, or windup"],
        ["<code>v_pk</code> at the end of charging", f"stops at {Dc['V_cv']} V", "goes on rising", "divider of the pack voltage; switch off at once"],
        ["<code>FULL</code>", "comes once", "comes and goes", f"{Dc['V_re']} V too close to the resting voltage of the pack"]])

# ---------------------------------------------------------------- section 7
body += f"""
<h2 class="new">7. Key points and rules of thumb</h2>
<h3>Design rules</h3>
<ol>
<li><b>Output always below the input: buck. Always above: boost. Both: four switches.</b> Do not build the classical two-switch buck-boost for more than some watts; it moves all energy through the choke.</li>
<li><b>Ripple of the choke: 20 to 40 % of its current with one phase, up to 60 % with two.</b> The phases cancel it at the output, but each choke and each MOSFET still feels it.</li>
<li><b>Choose the choke by its saturation current at the fault, not at full load.</b> Here 13 A at full load, 18 A limit, 22 A saturation.</li>
<li><b>In a boost stage the ripple comes from the series resistance.</b> Look at ESR · peak current first.</li>
<li><b>Crossover below a third of the right-half-plane zero,</b> calculated for the lowest input voltage and the largest load.</li>
<li><b>Dead time: twice the difference of the delays.</b> {V(1e9*Dc['t_dmin'],0)} ns are needed, 40 to 60 ns are usual.</li>
<li><b>More than half a cycle on-time and current mode: always slope compensation,</b> at least half of the falling slope.</li>
<li><b>More than one phase: current mode.</b> In voltage mode 0.5 % of timing error moves a third of the current.</li>
<li><b>Two or more controllers, one converter: take the smallest wish, and lead the others along.</b> Never switch between controllers with an IF.</li>
<li><b>A limit is not a trip.</b> The limit works in every cycle and lets go again. The trip stays.</li>
</ol>
<h3>Simscape pitfalls</h3>
{tab(["Pitfall", "What you see", "Cure"], [
 ["Dead time shorter than two solver steps", "Both switches of a leg can be closed in the same step: a short circuit of the 48 V", "at least three steps, here 19.23 ns each"],
 ["Comparator in a discrete model", "The peak current is up to one step late", f"the error is slope · step = 1.6 A/µs · {ns(h,0)} = 0.03 A, small enough"],
 ["Clock exactly on a limit", "The pulse is one step longer in some cycles", "start the clock with half a step: <code>Dc.th_0</code>"],
 ["A second capacitor for the same bus", "Load steps look too good", "C_48 is only in the block UP; topic 6 adds only its own C_IN"],
 ["Ideal switches", "The efficiency is too good", f"add {V(Dc['P_sw'][0],1)} W to {V(Dc['P_sw'][2],1)} W of switching loss by hand, section 5.4"],
 ["Algebraic loop", "MATLAB reports it, or the run becomes very slow", "one Unit Delay after every sensor; all measured values are one step old"],
 ["Charging takes five hours", "The simulation never ends", "<code>Down.k_fast</code> makes the charge faster, the electric part stays as it is"],
 ["Start at 0 V for every test", "4 ms of soft start before anything happens", "start values for choke currents, capacitors and integrators, section 5.8"]])}
"""

# ---------------------------------------------------------------- section 8
body += f"""
<h2 class="new">8. Connection guide to topic 7, Battery Pack</h2>
<h3>8.1 Pin to pin</h3>
""" + fig(flow.f81().svg(), "One power wire, one ground and four signals.") + f"""
<h3>8.2 Power rail handoff</h3>
{tab(["Item", "Minimum", "Normal", "Maximum", "Check in topic 7"], [
 ["Voltage <code>PACK</code> to <code>SGND</code>", f"{Dc['V_bat'][0]} V: no more discharge", f"{(D['V_oc'][4]+D['V_oc'][5])/2+Dc['I_bcc']*Dc['R_pk']:.1f} V at half charge, {Dc['V_cv']} V at the end of charging", f"{Dc['V_pkov']} V at the trip", f"16 cells of 2.5 to 3.65 V; the converter stops at 3.45 V"],
 ["Charging current", "0 A when full", f"{Dc['I_bcc']} A = 0.2 C", f"{Dc['P_chg']} W / {S('V','pack')}", "limit of the cell at low temperature: below 0 °C do not charge"],
 ["Discharge current", "0 A", f"{V(Dc['P_back'],0)} W / 51.2 V = {V(Dc['P_back']/51.2,0)} A at full power", f"{Dc['I_blim']} A in the choke. A nearly empty pack at 40 V then gives only 800 W", "fuse and cells for 25 A, with a margin"],
 ["Ripple current into the pack", "", f"{V(r['E']['dI'],1)} A in the choke, C_PK takes most of it", "", "the loss in the cells is small"],
 ["Resistance of pack, switches, wiring", "", mO(Dc["R_pk"], 0), "twice: calculate K_pu and K_iu again", "the voltage loop uses this value"],
 ["Pack switch opens under load", "", "", f"{V(r['J']['v_max'],1)} V at C_PK", "the BMS may open at any time"]])}
<h3>8.3 Grounds</h3>
{tab(["Ground", "What it is", "Rule"], [["SGND", "0 V of the 48 V bus, of the bench output and of the pack minus", "one Electrical Reference, and it is in the block UP. Topic 7 must not add another one"], ["Pack minus", "the negative end of cell 1", "connected to SGND through the current sensor of the BMS later"], ["PE", "case of the supply", "the bench output may float against PE, or be connected once at the front panel"]], "k")}
<h3>8.4 Control and logic handoff</h3>
{tab(["Signal", "Type", "Sample time", "Meaning", "What topic 7 must do"], [
 ["<code>BAT_OK</code>", "double, 0 or 1", "every solver step", "the pack is connected and released", "give 1 only if all cells are inside their limits"],
 ["<code>FULL</code>", "double, 0 or 1", us(Ts, 1), f"charging has ended, until {Dc['V_re']} V", "set the state of charge to 100 %"],
 ["<code>i_pk</code>", "double, A", "every solver step", "current into the pack, plus = charging", "count the charge"],
 ["<code>v_pk</code>", "double, V", "every solver step", "voltage at the terminals of the converter", "compare with the sum of the cells"],
 ["<code>TRIP_ALL</code>", "double, 0 or 1", "every solver step", "fault anywhere", "open the pack switch"]])}
<h3>8.5 Seven steps without an error</h3>
<ol>
<li>Run <code>init_DC_DC_Conversion</code> first. It calls the scripts of topics 1 to 5.</li>
<li>In a copy of the model, open <code>DOWN_T07_Battery</code> and replace the source V_OC by the cell model of topic 7. Keep the switch S_PACK.</li>
<li>Connect <code>PACK</code> → pack plus and <code>SGND</code> → pack minus. Do not add another Electrical Reference.</li>
<li>Put the real resistance of pack, switches and wiring into <code>Dc.R_pk</code>, and run the script again: the gains of the voltage loop follow.</li>
<li>Set the start voltage <code>Dc.v_pk0</code> to the voltage of the pack. Otherwise a large current flows in the first step.</li>
<li>Connect <code>BAT_OK</code>, and check that the charging stops when it goes to 0.</li>
<li>Run <code>test_T06_DC_DC_Conversion</code> again. All {NCHK} checks must still pass.</li>
</ol>

<h2>9. Future improvements</h2>
<h3>Hardware</h3>
{tab(["Upgrade", "Gain", "Price"], [
 ["Linear stage behind the bench output (proposed as 6.8)", f"ripple below 1 mV instead of {V(1e3*r['B']['pp_o'],0)} mV, faster current limit", "1 V across it at 20 A is 20 W of heat; the buck-boost must follow the set point"],
 ["Direct switch between pack and bus (proposed for 8.6)", "takes over within 10 µs, also if the controller is stopped", "two MOSFETs back to back, and a comparator"],
 ["GaN transistors", f"no recovery charge: about {V(2*Dc['f_bb']*48*Dc['Q_rr'],1)} W less at 24 V; 300 to 500 kHz possible", "layout and gate drive are more difficult"],
 ["Coupled chokes", "smaller ripple in each phase, one core", "special part; the calculation of the ripple changes"],
 ["Ceramic capacitors beside C_OUT", "the jump from the series resistance disappears", "they lose capacitance at high voltage"],
 ["Gate supply for Q4 that works at 100 % on-time", "in the buck region Q4 never opens, so a simple bootstrap capacitor runs empty", "a charge pump, or a short pause every 100 µs"]])}
<h3>Control and simulation</h3>
{tab(["Upgrade", "Gain"], [
 ["Current limit set by the user", "a real bench supply has constant voltage and constant current; the same MIN rule as in [N7] does it"],
 ["Short circuit that lasts: limit falls back or pauses", f"now {V(r['I']['i_out'],0)} A flow until the user removes the wire, and the MOSFETs stay hot"],
 ["Load as feedforward", "half of the dip after a load step"],
 ["One phase off at light load", "less switching loss below 5 A"],
 ["Switching loss as a block", "efficiency directly from the model"],
 ["Spread of values", f"{S('L')} ± 15 %, current sensors ± 1 %: how equal are the phases then?"]], "k")}
<h3>Sources</h3>
<ul><li>MOSFET: Texas Instruments, CSD19532Q5B, SLPS414B, <a href="https://www.ti.com/lit/ds/symlink/csd19532q5b.pdf">csd19532q5b.pdf</a></li>
<li>Choke: Würth Elektronik, WE-HCF 7443641500, rev. 006.000, <a href="https://www.we-online.com/components/products/datasheet/7443641500.pdf">7443641500.pdf</a></li>
<li>Schottky diode for the comparison: STMicroelectronics, STPS30M100S, DS6171, <a href="https://www.st.com/resource/en/datasheet/stps30m100s.pdf">stps30m100s.pdf</a></li>
<li>Controllers that do the same job in one chip: Texas Instruments, LM5176 for the bench stage, SNVSAI1D, <a href="https://www.ti.com/lit/ds/symlink/lm5176.pdf">lm5176.pdf</a>; LM5170-Q1 for the battery side, SNVSAQ6D, <a href="https://www.ti.com/lit/ds/symlink/lm5170-q1.pdf">lm5170-q1.pdf</a></li>
<li>Calculations: Texas Instruments, <a href="https://www.ti.com/lit/an/slva477c/slva477c.pdf">SLVA477C</a>, buck power stage, and <a href="https://www.ti.com/lit/an/slva372d/slva372d.pdf">SLVA372D</a>, boost power stage. Slope compensation: <a href="https://www.ti.com/lit/an/sprabu2/sprabu2.pdf">SPRABU2</a></li></ul>
<h3>What this guide does not prove</h3>
<ul><li>The switching loss, the recovery of the body diodes and the gate drive are calculated by hand, not simulated. The temperature of Q1 depends on an assumed path to the heatsink.</li>
<li>The switch nodes do not ring here. In hardware the voltage across Q2 and Q3 overshoots by 10 to 30 V; that is the reason for 100 V types, and a small snubber may be needed.</li>
<li>The inductance is constant in the model. The real choke has lost 10 % at 22 A.</li>
<li>The peak of {V(r['I']['i_first'],0)} A in the short circuit comes from assumed values, 20 mΩ of wire and 5 mΩ of capacitor. The inductance of a real cable makes it smaller.</li>
<li>If the mains is missing, the bench output may also be set to 12 V or less, and the 12 V of the gate drivers must come from the pack. This supply is not in the model: AUX_OK stays 1.</li>
<li>The battery is a simple stand-in without temperature and ageing. Its voltage curve is assumed, and topic 7 replaces it.</li>
<li>Topics 1 to 5 are a stand-in in this model. Their real behaviour was tested in their own models. Nothing was measured on hardware.</li></ul>
"""
gk.publish(body + et.annex("T06"), "Topic 6: DC-DC Conversion", "PowerSupply, topic 6: DC-DC Conversion, revision A", "T06_DC_DC_Conversion_RevA")
