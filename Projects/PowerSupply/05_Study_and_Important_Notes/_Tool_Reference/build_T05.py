"""Builds the guide of topic 5, Isolated SMPS (HTML and PDF), in the nine-section blueprint. The page tools are in guide_kit.py.

Numbers:   T05/model_values.json (workspace after init_Isolated_SMPS.m) and T05_results.json (test_T05_Isolated_SMPS.m)
Mappings and masks: T05/model_settings.json and model_masks.json, read from the finished model.     Run:  python -X utf8 build_T05.py
"""
import math, re
from html import escape
import guide_kit as gk, equation_tex as et
from guide_kit import V, S, tab, calc, fig, pic, mp, masktab, points, look, PRJ
import circuits_T05 as cir, flow_T01, flow_T05 as flow, block_kit as bk, blocks_T05 as blk

K = gk.setup("T05", "T05_Isolated_SMPS", {"A1": "µs", "A2": "µs", "A3": "kHz", "B": "µs", "C": "µs", "D": "µs", "E": "µs", "F": "µs", "G": "µs", "J": "Hz", "H": "µs", "I": "ms"})
r, PT = K.r, K.PT
for q in (q for g in PT.values() for q in g): q["t"] = round(q["t"], 2)
def graph(name, cap, w=100): return gk.graph(name, cap).replace("<img ", f'<img style="width:{w}%;margin:0 auto" ', 1)
I, B, P, F, A, D, Sp, C_, U, Dc = (K.val[k] for k in ("Iso", "Bus", "Pfc", "Fe", "AcIn", "Down", "Specs", "SimCtrl", "Up", "DCDC"))
NCHK = len(r["checks"]); pi, sq, ln = math.pi, math.sqrt, math.log
_calc = calc
def calc(*rows): return _calc(*rows).replace("<td>=</td><td></td><td>=</td>", "<td></td><td></td><td>=</td>")      # no lonely sign where a row has no numbers of its own
io = lambda a, b, c: tab(["", ""], [["Input", a], ["Core function", b], ["Output", c]], "io")
mO = lambda x, n=1: f"{V(1e3*x, n)} mΩ"; us = lambda x, n=2: f"{V(1e6*x, n)} µs"; ns = lambda x, n=0: f"{V(1e9*x, n)} ns"; ms = lambda x, n=1: f"{V(1e3*x, n)} ms"; uF = lambda x, n=0: f"{V(1e6*x, n)} µF"; uH = lambda x, n=1: f"{V(1e6*x, n)} µH"; kHz = lambda x, n=1: f"{V(x/1e3, n)} kHz"; mT = lambda x, n=0: f"{V(1e3*x, n)} mT"; pc = lambda x, n=1: f"{V(100*x, n)} %"
y = lambda g, n: PT[g][n - 1]["y"]
t = lambda g, n: PT[g][n - 1]["t"]
Io, Vb, Vlo, Vhi = I["I_o"], Sp["Vout_bus"], D["V_ld_off"], Sp["V_ovp"]; h, Ts = I["Ts"][0], C_["Ts_ctrl"]; N = ("LLC converter", "two-switch forward", "half bridge", "full bridge", "phase-shifted bridge")
gain = lambda f: 1 / (1 + I["lam"] * (1 - (I["f_r"] / f) ** 2))                          # below the resonance, nearly the same for every load
def f_of(v): M = I["M_nom"] * Vb / v; return I["f_r"] / sq(1 - (1 / M - 1) / I["lam"])   # frequency that the converter needs at the bus voltage v (below the resonance)
V_100 = I["M_nom"] * Vb / gain(I["f_min"]); f_340 = f_of(340); assert abs(f_of(Vlo) - I["f_lo"]) < 1 and 99e3 < f_340 < 100e3 and 341 < V_100 < 343
fha = lambda f: 1 / sq((1 + I["lam"] * (1 - (I["f_r"] / f) ** 2)) ** 2 + (I["Q"] * (f / I["f_r"] - I["f_r"] / f)) ** 2); f_top = max(range(30000, 126000, 100), key=fha)      # top of the gain curve at full load, sine waves

# ---------------------------------------------------------------- page 1 and section 1
eff = lambda k: f"{V(100*I['eta'][k])} %"
body = f"""
<h1>Topic 5: Isolated SMPS</h1>
<p class="sub">Study guide in nine sections, for the complete power supply. Revision A.</p>
<div class="box"><p>Topic 4 delivers 400 V. These 400 V are connected to the mains, so nobody may touch them. This topic makes <b>48 V</b> and <b>12 V</b> that are safe: the energy crosses a <b>transformer</b>, and no wire goes from one side to the other. "SMPS" means switched-mode power supply. The guide calculates five different converters for the same 1000 W, builds all of them in one Simscape model, compares them, and chooses one: the LLC resonant converter.</p></div>
{tab(["Question", "Answer of this guide"], [
 ["Input", f"<code>BUS_LLC</code> against <code>PGND</code>, {Vlo:.0f} to {Vhi:.0f} V from topic 4"],
 ["Outputs", f"<code>VBUS48</code>, {I['V_o']} V, {V(Io)} A, {I['P_o']} W for topics 6 and 7; 12 V, {I['I_a']} A for gate drivers and controller"],
 ["Chosen converter", f"LLC resonant converter, {kHz(I['f_min'],0)} to {kHz(I['f_max'],0)}. It works at {kHz(r['A']['f'])} at 400 V"],
 ["Heat at full load", f"{V(I['P_sum'][0],0)} W calculated, efficiency {eff(0)}. The other four lose {V(I['P_sum'][4],0)} to {V(I['P_sum'][1],0)} W"],
 ["Transformer", f"ETD 49 core, {I['N_p'][0]} : {I['N_s'][0]} : {I['N_s'][0]} turns, hot spot {V(r['A']['T'],0)} °C at {I['T_air']} °C air"],
 ["Switching without voltage", f"LLC converter: at every load. Phase-shifted bridge: only above {V(I['I_ozvs'])} A"],
 ["Synchronous rectifier", f"{V(sum(r['A']['P_sr']))} W instead of {V(sum(r['F']['P_sr']))} W with diodes"],
 ["Load step 500 to 1000 W", f"The 48 V bus dips by {V(r['G']['dip'],2)} V"],
 ["Mains missing", f"48 V stays until the bus is down to {Vlo:.0f} V, {ms(r['i']['t_350'])} at full load"],
 ["Trips", f"{I['V_ovp']} V at the output, {I['I_ocp'][0]} A in the transformer, {ns(I['t_trip'])} later everything is off"],
 ["Plug to full power", f"{ms(r['I']['t_pg'],0)} at 230 V"],
 ["Proof", f"Simscape model <code>T05_Isolated_SMPS.slx</code>, 11 tests, {NCHK} of {NCHK} checks passed"],
 ["Every block as an equation", "Annex A, with one MATLAB function for each module, compared with the model at every step"]], "k")}
<div class="box warn"><p><b>Danger.</b> The left half of every circuit in this guide is connected to the mains through the bridge, even if it says "0 V". An oscilloscope probe with a grounded clip on PGND makes a short circuit of the mains. Use the simulation freely. Before any hardware test you need an isolation transformer, a differential probe, a current-limited source of 30 to 60 V for the first switching, and an experienced person beside you.</p></div>
<div class="box ask"><p><b>One result needs your decision.</b> The guide of topic 4 recommended a stop level of 340 V instead of {Vlo:.0f} V, so that an old bus capacitor still lasts 10 ms. The LLC converter can do this only if it may go a little lower in frequency: 340 V needs {kHz(f_340)}, and the lowest allowed value is {kHz(I['f_min'],0)}. With {kHz(I['f_min'],0)} it ends at {V(V_100,0)} V. The guide recommends 340 V together with a lowest frequency of 95 kHz. The model still uses {Vlo:.0f} V and {kHz(I['f_min'],0)}.</p>
<p><b>Assumed</b> are the leakage inductances, the thermal resistance of the transformer, the 250 V MOSFETs of the four other converters and the switching charge. They are marked in <code>init_Isolated_SMPS.m</code>.</p></div>

<h2 class="new">1. System-level flowchart</h2>
<h3>1.1 Where topic 5 sits in the complete power supply</h3>
""" + fig(flow_T01.f11(A, {**D, "C_in": F["C_in"]}, Sp, 5).svg(), "The complete supply, 13 topics with their main values. The thick frame is the topic of this guide.") + """
<p>Topic 5 is the border of the supply. Everything above it belongs to the mains side, everything below it may be touched by the user. So it has two jobs: make 48 V, and keep the two sides apart.</p>
<h3>1.2 Inside topic 5</h3>
<p>The nine numbers in square brackets are the names used in the circuits of section 3 and in the subsystems of section 4. [N0] is only the link to topic 4 with its sensors.</p>
""" + fig(flow.f52(I, B, r).svg(), "Inside topic 5. The upper row is the power path. The three grey cards can take the place of the LLC converter in the model.") + """
<h3>1.3 How to choose the main stage</h3>
""" + fig(flow.f53(I, r).svg(), "Four questions. All numbers belong to the same task: 400 V in, 48 V and 1000 W out.") + """
<h3>1.4 From the plug to 48 V</h3>
""" + fig(flow.f54(I, r).svg(), "The start. First the small converter [N1] makes 12 V for the drivers, then the large one may start.") + """
<h3>1.5 When something goes wrong</h3>
""" + fig(flow.f55(I, r).svg(), "Two different faults end in the same latch.")

# ---------------------------------------------------------------- section 2
body += f"""
<h2 class="new">2. Sub-topic details</h2>
<h3>2.0 Why this stage is needed</h3>
{tab(["Direction", "Without topic 5", "With topic 5"], [
 ["People", "The output terminals would carry mains voltage", "A transformer and an isolator are the only bridges; both carry no direct current"],
 ["Topic 4", "Every load step would go straight into the 400 V bus", "The converter takes an even current, and it stops with BUS_OK"],
 ["Topic 6", "A buck converter from 400 V to 5 V would need on-times of 1 %", "From 48 V it works with comfortable duty cycles"],
 ["Topic 7", "No way to charge a 48 V battery safely", "48 V, limited and watched"]])}
<p><b>How does energy cross a gap without a wire?</b> A current in the primary winding makes a magnetic field in the core. A changing field makes a voltage in the secondary winding. It must change all the time, so the 400 V are chopped into pulses. The faster the pulses, the smaller the core: at 50 Hz a transformer for 1000 W weighs about 10 kg, at 130 kHz the core weighs about 120 g.</p>
<h3>2.1 [N1] Flyback converter</h3>
{io("<code>LINK</code>, <code>LGND</code>: 100 to 430 V", "First it stores a portion of energy in the core, then it gives this portion to the output. Never both at the same time. One switch and one magnetic part are enough, but all the energy must fit into the core. Good for small power: here the <b>12 V</b> for all drivers.", "12 V, 2 A, and <code>AUX_OK</code>")}
<h3>2.2 [N2] Two-switch forward converter</h3>
{io("<code>LINK</code>, <code>theta</code>, <code>u</code>, <code>EN</code>", "The energy goes straight through while both switches are on. The core is only a helper, but it gets magnetised in every pulse. In the pause two diodes connect the winding in reverse to the bus and <b>empty the core</b>. So the on-time must stay below half of the cycle.", "<code>P1</code>, <code>P2</code>: +400 V, then −400 V, then 0 V")}
<h3>2.3 [N3] Half bridge and full bridge</h3>
{io("<code>LINK</code>, <code>theta</code>, <code>u</code>, <code>EN</code>", "The winding gets positive and negative pulses in turn, so the core works in both directions. The <b>half bridge</b> has two switches and two capacitors; the winding sees 200 V. The <b>full bridge</b> has four switches; the winding sees 400 V and carries half the current.", "<code>P1</code>, <code>P2</code>: ±200 V or ±400 V")}
<h3>2.4 [N4] Phase-shifted full bridge</h3>
{io("<code>LINK</code>, <code>theta</code>, <code>u</code>, <code>EN</code>", "The same four switches, but each one is on for exactly half the cycle. The two legs are shifted against each other, and only the overlap sends power. Between two pulses the current keeps flowing, and it <b>moves the legs</b> to the other side before the next switch closes. So the switches close without voltage.", "<code>P1</code>, <code>P2</code>: ±400 V with a pause in between")}
<h3>2.5 [N5] LLC resonant converter</h3>
{io("<code>LINK</code>, <code>theta</code>, <code>f_sw</code>, <code>EN</code>", "A half bridge feeds a <b>swing</b> made of a choke (L), the transformer (L) and a capacitor (C). The current becomes a sine wave. At its own frequency the swing passes everything. Push it faster and less arrives, push it slower and a little more arrives. So the <b>frequency</b> sets the output voltage.", "<code>P1</code>, <code>P2</code>: a nearly sinusoidal current")}
<h3>2.6 [N6] High-frequency transformer</h3>
{io("<code>P1</code>, <code>P2</code>", "Sets the voltage by its turns ratio, and isolates. Its copper gets warm from the current, its core from the changing flux. The module also calculates both and the temperature after some hours.", "<code>A</code>, <code>CT</code>, <code>B</code>: two secondary windings in series; <code>T_transf</code>")}
<h3>2.7 [N7] Synchronous rectifier</h3>
{io("<code>A</code>, <code>CT</code>, <code>B</code>", "A diode lets the current pass in one direction only, but it costs 0.75 V. A MOSFET costs only its small resistance. A little controller for each MOSFET watches the voltage across it and switches it on exactly as long as the diode would conduct.", "<code>VBUS48</code>, <code>SGND</code> and the measured voltage <code>v_o48</code>")}
<h3>2.8 [N8] Isolated feedback</h3>
{io("<code>v_o48</code>, <code>v_48</code>, <code>i_p</code>, <code>AUX_OK</code>, <code>BUS_OK</code>, <code>TRIP_ALL</code>", "Compares the output with 48 V and decides how much power is needed. This number must cross the isolation: as light in an <b>optocoupler</b>, or through a tiny capacitor in a <b>digital isolator</b>. The module also holds the clock, the soft start and the two trips.", "<code>theta</code>, <code>u</code>, <code>f_sw</code>, <code>EN</code>, <code>PG</code>, <code>TRIP_ISO</code>")}
"""

# ---------------------------------------------------------------- section 3
cir.check()                                             # connections of the drawings = connections of the model
G = {f.__name__: f().svg() for f in cir.ALL}
num_ = lambda s: float(re.match(r"[≤>|i ]*([\d.]+)", s)[1])
for n, v, m, s in (("c51", I["R_cl"], 1e-3, "27 kΩ"), ("c51", I["C_cl"], 1e9, "10 nF"), ("c51", I["L_la"], 1e6, "7.5 µH"), ("c51", I["L_a"], 1e6, "500 µH"), ("c51", I["C_a"], 1e3, "1 mF"), ("c51", I["R_a"], 1, "6 Ω"), ("c51b", I["f_a"], 1e-3, "65 kHz"), ("c51b", I["D_a"], 100, "45 % window"), ("c51b", I["I_alim"], 1, "1.7 A"), ("c51b", I["S_a"], 1, "170 A/s"), ("c51b", I["V_tl"], 1, "2.495 V"), ("c51b", I["K_opt"], 1, "1.88 A/V"), ("c51b", I["f_opto"], 1e-3, "10 kHz"),
                   ("c52", I["t_dead"][1], 1e9, "192 ns"), ("c53", I["t_dead"][2], 1e9, "192 ns"), ("c53", I["C_sp"], 1e6, "4.7 µF"), ("c54", I["t_dead"][4], 1e9, "288 ns"), ("c54", I["L_r5"], 1e6, "21 µH"), ("c54", I["C_leg"], 1e9, "1.5 nF"), ("c55", I["C_leg"], 1e9, "1.5 nF"), ("c55", I["t_dead"][0], 1e9, "192 ns"), ("c55", I["C_r"], 1e9, "117 nF"), ("c55", I["L_rx"], 1e6, "10.5 µH"), ("c55b", I["f_r"], 1e-3, "126.6 kHz"), ("c55b", I["R_x"], 1, "0.199 Ω"), ("c55b", I["L_e"], 1e6, "2.1 µH"), ("c55b", I["R_e"], 1e3, "27 mΩ"),
                   ("c56", I["L_lk"][0], 1e6, "3 µH"), ("c56", I["L_m"][0], 1e6, "66 µH"), ("c56", I["R_s"][0], 1e3, "2 mΩ"), ("c56", I["R_th"], 1, "11 K/W"), ("c57", I["R_path"], 1e3, "10 mΩ"), ("c57", I["C_o"], 1e6, "2200 µF"), ("c57b", I["V_son"], 1e3, "240 mV"), ("c57b", I["V_soff"], 1e3, "9 mV"), ("c57b", I["t_son"], 1e9, "80 ns"), ("c57b", I["t_smin"], 1e9, "375 ns"), ("c58", I["tau_o"], 1e6, "10 µs"), ("c58", Ts, 1e6, "15.4 µs"), ("c58", I["t_ss"], 1e3, "20 ms"), ("c58", I["V_ovp"], 1, "62 V"), ("c58", I["I_ocp"][0], 1, "16 A"), ("c58", I["t_trip"], 1e9, "500 ns"), ("c58", I["V_pg"], 1, "44 V"), ("c58", I["V_pgoff"], 1, "40 V"), ("c58", I["t_iso"], 1e9, "11 ns")):
    assert s in G[n], (n, s)
    assert abs(v * m / num_(s) - 1) < 2e-2, (n, v, s)

body += """
<h2 class="new">3. Sub-topic circuits, linked to the complete supply</h2>
<p>Symbols after IEEE Std 315 (parts) and IEEE Std 91 (logic). The left terminals of each circuit are the right terminals of the one before. Every power circuit has one drawing, and modules with more logic have a second one.</p>
""" + fig(cir.c50().svg(), "Key to the symbols.").replace("<figure>", "<figure class=key>") + """
<p><b>Wire colours:</b> <span style="color:#b3261e"><b>red</b></span> 400 V, <span style="color:#3f4a57"><b>grey</b></span> ground of the mains side, <span style="color:#c05a00"><b>orange</b></span> 48 V and 12 V, <span style="color:#1f5fae"><b>blue</b></span> ground of the output side, <span style="color:#0b7a75"><b>blue-green</b></span> signals, <span style="color:#7a3e9d"><b>violet</b></span> isolation barrier. Black wires have no fixed voltage.</p>
<p><b>The links J</b> are not parts of a real supply. They are switches of the model: they connect the chosen stage to the transformer, and disconnect the others.</p>
<h3>3.1 [N1] Flyback converter</h3>
""" + fig(G["c51"], "[N1] Power path. The dots show the start of each winding: while Q_A conducts, D_A blocks. R_CL, C_CL and D_CL catch the energy of the leakage inductance.") + \
    fig(G["c51b"], "[N1] Control. The clock starts a pulse, the comparator ends it. The slow loop below decides at which current.") + "<h3>3.2 [N2] Two-switch forward converter</h3>" + \
    fig(G["c52"], "[N2] Both switches work together. D_F1 and D_F2 send the energy of the core back to the bus.") + "<h3>3.3 [N3] Half bridge and full bridge</h3>" + \
    fig(G["c53"], "[N3] One drawing for two converters. In the half bridge C_S1 and C_S2 make a middle voltage of 200 V.") + "<h3>3.4 [N4] Phase-shifted full bridge</h3>" + \
    fig(G["c54"], "[N4] C_C and C_D are not extra parts: they are the output capacitances of the MOSFETs. L_R4 moves the charge in them.") + "<h3>3.5 [N5] LLC resonant converter</h3>" + \
    fig(G["c55"], "[N5] Switched converter, Iso.mode = 1. C_R also blocks the direct voltage, so the core can never drift into saturation.") + \
    fig(G["c55b"], "[N5] Averaged converter, Iso.mode = 6. It follows the same gain curve, but it has no pulses. So a start of 0.4 s needs one minute instead of hours.") + "<h3>3.6 [N6] High-frequency transformer</h3>" + \
    fig(G["c56"], "[N6] Top: the transformer as it is calculated. L_LK is the leakage, L_M the magnetising inductance, R_C the core loss. Bottom: the two losses and the temperature.") + "<h3>3.7 [N7] Synchronous rectifier</h3>" + \
    fig(G["c57"], "[N7] Power path. For the LLC converter the link J_LO bridges the choke, because the tank already has its own choke. J_S1 and J_S2 choose between two windings and one.") + \
    fig(G["c57b"], "[N7] The logic of one rectifier. It sees only the voltage across its own MOSFET, v_SD, from source to drain.") + "<h3>3.8 [N8] Isolated feedback, oscillator and protection</h3>" + \
    fig(G["c58"], "[N8] Top: measuring and controller. Middle: isolator and oscillator. Bottom: the two trips, the enable signal and power good.") + """
<h3 class=wide>3.9 All together, with both neighbours</h3>
""" + fig(G["c59"], "Topic 5 between topic 4 and topic 6. The violet line is the isolation: only [N1], [N6] and the isolator cross it.", True)

# ---------------------------------------------------------------- section 4
COL = [("#ff9f87", "Red", "Subsystems and sources of high power"), ("#ffcc8c", "Orange", "Parts of the power path: MOSFETs, diodes, chokes, capacitors, resistors, transformers, links"), ("#b0d5ff", "Blue", "Voltage and current sensors, sampling, mean values"),
       ("#bde8b7", "Green", "Calculation: gains, products, sums, filters, comparators"), ("#ffe97a", "Yellow", "Gate drivers, link drivers, Solver Configuration, tags that carry a signal"), ("#adf0f0", "Cyan", "PS-Simulink and Simulink-PS converters"), ("#d6dae3", "Grey", "Protection logic, latches, timers, limits, delays, constants, Scope, logging")]
snippet = """init_High_Voltage_Bus                                                % topics 1 to 4 first
Iso.mode   = 1;                                     % 1 LLC; 2 forward; 3 half bridge; 4 full bridge;
                                                    % 5 phase shift; 6 LLC averaged
%                 LLC    forward  half b.  full b.  phase s. averaged
Iso.N_p    = [    16      24       12       24       20       16 ];   % [N6] turns, primary
Iso.N_s    = [     4       8        4        4        4        4 ];   % turns, secondary
Iso.C_r    = 3*39e-9;   Iso.L_r = 13.5e-6;                            % [N5] F, H, resonant tank
Iso.f_r    = 1/(2*pi*sqrt(Iso.L_r*Iso.C_r));                          % Hz, resonance
Iso.L_r5   = 21e-6;                                                   % [N4] H, choke of the phase shift
Iso.N_pa   = 48;   Iso.N_sa = 6;   Iso.g_a = 0.45;                    % [N1] turns, turns, mm
Iso.V_son  = 0.240;  Iso.V_soff = 0.009;                              % [N7] V, rectifier on, off
Iso.C_o    = 2200e-6;   Iso.ESR_o = 6e-3;                             % F, ohm, output capacitor
Iso.V_ovp  = 62;                                                      % [N8] V, overvoltage trip
Iso.I_ocp  = [16 13 13 9 9 16];                                       % A, trip of the primary current
Iso.f_c    = [900 1500 1500 1500 1500 900];                           % Hz, crossover of the loop
Iso        = iso_loop(Iso, SimCtrl);                                  % gains K_p, K_i, K_d, margins"""
flat = re.sub(r"\s+", "", (PRJ / "02_Simulations_and_Calculations/Specs_and_Calcs/init_Isolated_SMPS.m").read_text(encoding="utf-8"))
for q in re.findall(r"Iso(?:\.\w+)?\s*=\s*[^;]+;", re.sub(r"%[^\n]*", "", snippet)): assert re.sub(r"\s+", "", q) in flat, q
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
def modp(n, m, title, *views): return parts(n, title, *views) + masktab(m) + blk.step(m)
NODES = (("Link to topic 4, sensors", "N0_Bus_Link"), ("Flyback converter", "N1_Flyback"), ("Two-switch forward converter", "N2_Two_Switch_Forward"), ("Half bridge and full bridge", "N3_Half_Full_Bridge"), ("Phase-shifted full bridge", "N4_Phase_Shift_Bridge"), ("LLC resonant converter", "N5_LLC_Resonant"), ("High-frequency transformer", "N6_HF_Transformer"), ("Synchronous rectifier", "N7_Synchronous_Rectifier"), ("Isolated feedback", "N8_Isolated_Feedback"))
body += f"""
<h2 class="new">4. Simulink and Simscape module, with the colour standard</h2>
<p>The model is <code>Models/T05_Isolated_SMPS.slx</code>. The script <code>build_T05_Isolated_SMPS.m</code> builds it from nothing.</p>
<div class="box"><p><b>What is upstream?</b> Topic 4 is a full copy of its finished model. Topics 1 to 3 are one small block, <code>UP_T01_T03_PFC</code>: it charges the bus like the mains does, and then holds 400 V with the voltage loop of topic 3. The reason is a limit, not a wish: the MATLAB Home licence allows 1000 working blocks in one model, and all five topics together need more.</p></div>
<h3>4.1 Run it</h3>
<pre>openProject("PowerSupply.prj")       % sets the paths
init_Isolated_SMPS                   % calculates every value, topics 1 to 4 included
open_system("T05_Isolated_SMPS")     % look at the model
Iso.mode = 6;                        % averaged LLC converter: a complete start in one run
[SimCtrl, Pfc, Bus, Iso] = iso_steps(SimCtrl, Pfc, Bus, Iso);   SimCtrl.T_stop = 0.42;
sim("T05_Isolated_SMPS");            % open the Scope
test_T05_Isolated_SMPS('A')          % LLC converter switched; without a letter: all tests
plot_T05_waveforms                   % the graphs of section 6, in MATLAB windows</pre>
<p>Call <code>iso_steps</code> after every change of <code>Iso.mode</code>. It sets the solver step: {ns(h,2)} for the switched converters, {us(I['Ts'][5])} for the averaged one.</p>
{tab(["File", "Folder in the project"], [["<code>init_Isolated_SMPS.m</code><br><code>iso_loop.m</code>, <code>iso_steps.m</code>", f"<code>{d2}Specs_and_Calcs</code>"], ["<code>build_T05_Isolated_SMPS.m</code><br><code>model_kit.m</code>", f"<code>{d2}Build_Scripts</code>"], ["<code>T05_Isolated_SMPS.slx</code>", f"<code>{d2}Models</code>"], ["<code>test_T05_Isolated_SMPS.m</code><br><code>plot_T05_waveforms.m</code>", f"<code>{d2}Verification</code>"], ["<code>T05_results.json</code><br><code>T05_waves</code>, <code>T05_figures</code>", f"<code>{d2}Results_and_Reports</code>"]], "k")}
<h3>4.2 Colours</h3>
<table class="col"><thead><tr><th>Colour</th><th>Use</th></tr></thead><tbody>{"".join(f'<tr><td style="background:{c}">{n}</td><td>{u}</td></tr>' for c, n, u in COL)}</tbody></table>
<h3 class=wide>4.3 Top level: topics 1 to 3, topic 4, topic 5, next topics</h3>
""" + fig(pic("top"), "Top level. Blue lines are electrical wires, black lines are signals. Signals with the same name in the small tags are connected.", True) + parts("t05", "4.4 Inside topic 5",
    ("All nine subsystems, with the same terminal names as in section 3. The next two figures show the same level larger.", 0, 0, 1788, 877, True, []),
    ("Left part: bus link, flyback converter and the four kinds of converter stages.", 0, 0, 872, 762, True, ["right"]),
    ("Right part: transformer, rectifier and feedback.", 815, 0, 973, 712, True, ["left"])) + tab(["Port of T05_Isolated_SMPS", "Kind", "Comes from or goes to"], [
    ["<code>BUS</code>, <code>PGND</code>", "electrical, left", "<code>T04_High_Voltage_Bus</code>: BUS_LLC, PGND"], ["<code>VBUS48</code>, <code>SGND</code>", "electrical, right", "<code>DOWN_T06_48V_Bus</code>"],
    ["<code>BUS_OK</code>, <code>TRIP_ALL</code>", "Inport 1, 2", "<code>T04_High_Voltage_Bus</code>"], ["<code>v_o48</code>, <code>i_o48</code>", "Outport 1, 2", "measured voltage and current of the output"], ["<code>PG</code>", "Outport 3", "<code>DOWN_T06_48V_Bus</code>: the load may run"],
    ["<code>AUX_OK</code>", "Outport 4", "the 12 V are there"], ["<code>TRIP_ISO</code>", "Outport 5", "together with the trip of topic 3 into topic 4, which makes TRIP_ALL and stops everything"], ["<code>f_sw</code>, <code>u</code>, <code>EN</code>, <code>T_transf</code>, <code>i_p</code>", "Outport 6 to 10", "Scope and logging"]], "k") + \
    tab(["Node", "Sub-topic", "Subsystem in the model"], [[f"[N{k}]", (f"2.{k} " if k else "") + a, f"<code>{b}</code>"] for k, (a, b) in enumerate(NODES)], "k") + \
    f"""<h3>4.5 The masks: one table of values for each module</h3>
<p>Each subsystem has a mask that holds all its values. The blocks inside use only the names of the mask. The chain is always the same:</p>
<pre>Iso.C_r = 117e-9   →   mask of N5, field C_r_ = Iso.C_r   →   block C_R, Capacitance = C_r_</pre>
<table class="k"><tbody><tr><td>See the values</td><td>Double-click the subsystem.</td></tr><tr><td>Look inside</td><td>Click the small arrow at the lower left corner of the block, or press Ctrl+U.</td></tr>
<tr><td>See or edit the mask</td><td>Right-click → <b>Mask</b> → <b>Edit Mask</b>, or press Ctrl+M. The columns Type, Prompt and Name are the same as in the tables below.</td></tr>
<tr><td>Change a value</td><td>Change it in <code>init_Isolated_SMPS.m</code> and run the script. Mask, block and calculation then stay equal. The separate workspace guide of topic 5 shows the way with the mouse only.</td></tr></tbody></table>
<p><b>Six numbers in one field.</b> Many values are different for each of the five converters. Such a field holds a list with six numbers, and the mask takes one of them: <code>Iso.N_p(Iso.mode)</code> is 16 for mode 1 and 24 for mode 2. So one number, <code>Iso.mode</code>, changes the whole model.</p>
<p><b>Two tables and the numbered steps for every module.</b> The first table is the mask, with the numbers for mode 1. The second, <b>Build</b>, has one line for each field you fill: where the block is in the Library Browser, what to write, the number, and how this number is made. Below them comes the <b>calculation, step by step</b>: one step for each block, in the order of the circuit.</p>
<ul><li><b>Why:</b> the reason for the block, and what would go wrong without it.</li><li><b>How:</b> where it is connected and what it does with its inputs.</li><li><b>Calculation:</b> first how the value of the part was found. Then the rule of the block at one moment: with names, with real numbers, and the result. The sign ✓ with "model" shows the number that the simulation gives at the same moment.</li></ul>
<p>Modules with more logic also have a table with several moments.</p>
<p>Large modules are shown in two or three parts. At a dashed edge the wires go on in the other part. Every converter is checked in its own mode, at 400 V and full load. "Slope" means: the value of this solver step minus the value of the last one, divided by the step. Inside a masked module write the short name, for example <code>L_rx</code>; in a new model without a mask write <code>Iso.L_rx</code>.</p>
<h3>4.6 Link to topic 4, [N0]</h3>
<p>Topic 4 runs with a step of {us(C_['Ts_sim'])}, topic 5 with {ns(h,2)}. Two circuits with different steps cannot share one solver. So [N0] cuts the wire: it measures the bus voltage and repeats it on the fast side, and it sends the average current of the last slow step back. Energy neither appears nor gets lost.</p>""" + \
    mod("n0", "N0_Bus_Link", "[N0] Left: the slow side with a current source. Right: the fast side with a voltage source. Bottom: the average of the current.") + \
    modp("n1", "N1_Flyback", "4.7 The flyback converter, [N1]",
         ("[N1], part 1: the power path. Left the clamp, in the middle core and switch, right the 12 V output. At a dashed edge the wires go on in the other part.", 0, 0, 1350, 500, True, ["bottom"]),
         ("[N1], part 2: left clock, comparator and latch, right the voltage loop with TL431 and optocoupler, bottom the averaged stage.", 0, 470, 1350, 571, True, ["top"])) + \
    "<h3>4.8 The three converters for comparison, [N2] to [N4]</h3>" + mod("n2", "N2_Two_Switch_Forward", "[N2] Two MOSFETs, two diodes, two links. One signal drives both MOSFETs.") + \
    modp("n3", "N3_Half_Full_Bridge", "4.8 continued: half bridge and full bridge, [N3]",
         ("[N3], part 1: the same four MOSFETs for both converters. The links J_B2 and J_B3 choose the second end of the winding.", 0, 0, 1010, 432, True, []),
         ("[N3], part 2: the logic for the four gates. Tags with the same name are connected.", 0, 434, 1174, 435, True, [])) + \
    modp("n4", "N4_Phase_Shift_Bridge", "4.8 continued: phase-shifted full bridge, [N4]",
         ("[N4], part 1: the two legs. C_C and C_D stand for the output capacitances.", 0, 0, 1115, 466, True, []),
         ("[N4], part 2: each switch gets its own signal with dead time.", 0, 428, 1010, 528, True, ["right"]),
         ("[N4], part 3: which rectifier may conduct.", 860, 420, 664, 536, True, ["left"])) + \
    modp("n5", "N5_LLC_Resonant", "4.9 The LLC converter, [N5]",
         ("[N5], part 1: the switched half bridge with its tank, and its gate signals. Right: the output of the averaged stage.", 0, 0, 1214, 738, True, ["bottom"]),
         ("[N5], part 2: the averaged stage for long runs. It calculates the gain curve of section 5.5.", 0, 738, 1214, 376, True, ["top"])) + \
    modp("n6", "N6_HF_Transformer", "4.10 The transformer, [N6]",
         ("[N6], part 1: two ideal transformers with leakage, magnetising inductance and resistances.", 0, 0, 1109, 441, True, ["bottom"]),
         ("[N6], part 2: copper loss, core loss and temperature.", 0, 428, 1109, 425, True, ["top"])) + \
    modp("n7", "N7_Synchronous_Rectifier", "4.11 The synchronous rectifier, [N7]",
         ("[N7], part 1: the power path and the output filter.", 0, 0, 1194, 515, True, ["bottom"]),
         ("[N7], part 2: the controller. It is drawn once and works on two signals at the same time. Bottom: the permission from the stage in use, and the heat.", 0, 535, 1194, 784, True, ["top"])) + \
    modp("n8", "N8_Isolated_Feedback", "4.12 Feedback, oscillator and protection, [N8]",
         ("[N8], part 1: top from the measured voltage to the controller, bottom trips, enable and power good.", 0, 0, 870, 824, False, ["right"]),
         ("[N8], part 2: top the two kinds of isolation, bottom the oscillator.", 800, 0, 763, 824, False, ["left"])) + \
    "<h3>4.13 The neighbours</h3>" + mod("down", "DOWN_T06_48V_Bus", "Stand-in for topic 6: the capacitor of the 48 V bus and a load that always takes the same power. It starts with PG.") + \
    modw("up", "UP_T01_T03_PFC", "4.13 continued: topics 1 to 3", "Stand-in for topics 1 to 3: charging from the mains, then a PFC stage without switching. Its power comes in humps of 100 Hz, like the real one.") + \
    "<p>The blocks <code>T04_High_Voltage_Bus</code> and <code>DOWN_T06_T09_Converters</code> are those of topic 4. Their masks and tables are in the guide of topic 4. Converters A and B take no power here, because topic 5 gets the full 1000 W.</p>" + \
    tab(["Setting", "Value", "Why"], [
        ["Model solver", f"<code>ode1</code>, fixed step <code>Iso.Ts(Iso.mode)</code> = {ns(h,2)}", "520 steps in one cycle of 100 kHz"], ["Solver Configuration", "local solver, Backward Euler, the same step", "one step for circuit and logic"],
        ["Topics 1 to 4", f"<code>SimCtrl.Ts_sim</code> = {us(C_['Ts_sim'])}", "nothing switches there, so a longer step is enough"], ["Controller sample time", f"<code>SimCtrl.Ts_ctrl</code> = {us(Ts)}", "65 kHz, the same controller as in topic 3"],
        ["Dead times", "10 or 15 whole steps", "192 ns and 288 ns. Another value is rounded to whole steps"], ["After every change of <code>Iso.mode</code>", "<code>[SimCtrl, Pfc, Bus, Iso] = iso_steps(SimCtrl, Pfc, Bus, Iso);</code>", "calculates everything that depends on the solver step"]]) + \
    "<h3>4.14 Initialisation script</h3><p>The most important lines of <code>Specs_and_Calcs/init_Isolated_SMPS.m</code>. The file holds all values, each with unit and origin.</p>" + f"<pre>{escape(snippet)}</pre>"

NBLK = bk.complete()                                                      # every block of the eleven modules has a step or a line in a table

# ---------------------------------------------------------------- section 5
SM = lambda s, n="": S(s, n)
VL = S("V", "L"); w = lambda f: 2 * pi * f; kk = 4                       # values of one stage in a list: 0 LLC, 1 forward, 2 half bridge, 3 full bridge, 4 phase shift
x0, xl = I["f_nom"] / I["f_r"], I["f_lo"] / I["f_r"]; Mx = lambda x: 1 / (1 + I["lam"] * (1 - 1 / x**2) + I["k_q"] * I["Q"] * max(x - 1 / x, 0)); assert abs(Mx(x0) - I["M_nom"]) < 1e-4 and abs(Mx(xl) - I["M_lo"]) < 1e-4
n1 = I["n"][0]; iz = (250 / 48 - I["dI_5"] / 2) / 5 + I["I_m5"]; assert abs(iz * I["Z_z"] - r["e"]["hand"][1]) < 2, (iz * I["Z_z"], r["e"]["hand"])
def plant(f, k):                                                          # the same as in iso_loop.m: control value to measured voltage
    s = 2j * pi * f; par = lambda a, b: 1 / (1 / a + 1 / b); Zo = par(1 / (s * I["C_o"]) + I["ESR_o"], I["R_path"] + 1 / (s * I["C_48"]) + I["ESR_48"]); Zf = s * I["L_f"][k] + I["R_f"][k]
    d = 2.718281828459045 ** (-s * 1.5 * Ts) / (1 + s * I["tau_o"]); return Zo, Zf, d, I["K_u"][k] * Zo / (Zo + Zf) * d
import cmath
ph = lambda z: math.degrees(cmath.phase(z)); Zo, Zf, dl, Gp = plant(900, 0); Cp = I["K_p"][0] + I["K_i"][0] / (2j * pi * 900); assert abs(abs(Gp * Cp) - 1) < 2e-3 and abs(180 + ph(Gp) + ph(Cp) - I["PM"][0]) < .5, (abs(Gp * Cp), ph(Gp), ph(Cp))
five = range(5); row5 = lambda name, key, f=lambda x: V(x, 2), b=False: [name] + [(f"<b>{f(key(k))}</b>" if b else f(key(k))) for k in five]
H5 = ["", "LLC", "Forward", "Half bridge", "Full bridge", "Phase shift"]
body += f"""
<h2 class="new">5. Step-by-step calculations, synced to the model</h2>
<h3>5.0 Design specifications</h3>
{tab(["Quantity", "Symbol", "Value", "Origin"], [
 ["Bus voltage: nominal, lowest, highest", S("V", "bus"), f"{Vb:.0f} V, {Vlo:.0f} V, {Vhi:.0f} V", "topic 4"], ["Output voltage, power, current", ", ".join((S("V", "o"), S("P", "o"), S("I", "o"))), f"{I['V_o']} V, {I['P_o']} W, {V(Io,2)} A", "register"],
 ["Efficiency", "η", "above 96 %", "register"], ["Frequency of the LLC converter", S("f", "sw"), f"{kHz(I['f_min'],0)} to {kHz(I['f_max'],0)}", "register"], ["Frequency of the other four", S("f", "s"), kHz(I["f_s"], 0), "choice"],
 ["Output capacitor, capacitor of the 48 V bus", ", ".join((S("C", "O"), S("C", "48"))), f"{uF(I['C_o'])}, {uF(I['C_48'])}", "register"], ["Load step", "", f"{I['P_step']:.0f} W to {I['P_o']} W, dip below 1 V", "choice"],
 ["Power good: on, off", "", f"{I['V_pg']} V, {I['V_pgoff']} V", "register"], ["Trips", "", f"{I['V_ovp']} V at the output, {I['I_ocp'][0]} A in the primary winding, within {ns(I['t_trip'])}", "register, choice"],
 ["Auxiliary supply", "", f"12 V, {I['I_a']} A, from {I['V_a_lo']} V bus voltage on", "choice"], ["Air inside the case", S("T", "air"), f"{I['T_air']} °C", "register"]], "k")}
<p>"Register" means the parameter register of the project <code>Hybrid_Bench_Power_Supply_1kW</code>. "CFD7" is the data sheet of the MOSFET IPP60R090CFD7, "SR" that of the MOSFET IPP051N15N5, "UCC" that of the rectifier controller UCC24612-1. "ETD49", "ETD29" and "N87" are data sheets of TDK. Section 9 has the links.</p>
<p><b>The MOSFETs on the mains side</b> are the same in all five stages. Their resistance at 25 °C is at most 90 mΩ. It rises by the factor 171/75 = 2.28 up to 150 °C. At 100 °C:</p>
{calc((S("R", "on"), "90 mΩ · (1 + 1.28 · (100 − 25) / 125)", "90 · 1.768", mO(I["R_on"], 0)), (S("C", "leg"), f"2 · {S('C','oss')}", "2 · 751 pF", f"{V(1e9*I['C_leg'],2)} nF"))}
<p>{S('C','leg')} is the capacitance at the middle of two MOSFETs. To move this point from 0 V to 400 V, a charge has to go in and out.</p>
<p><b>What the transformer has to deliver.</b> The current {V(Io,2)} A loses some voltage on its way: in the rectifier, the secondary winding, the output choke, and the wiring with the ideal diode ({mO(I['R_path'],0)}). For the forward converter:</p>
{calc((S("V", "x"), f"{S('V','o')} + {S('I','o')} · ({S('R','path')} + {S('R','SR')} + {S('R','s')} + {S('R','LO')})", "48 + 20.83 · (10 + 18 + 7.9 + 4) mΩ", f"{V(I['V_x'][1],2)} V"))}
<p>LLC converter: {V(I['V_x'][0],2)} V. The three bridges: {V(I['V_x'][2],2)} V.</p>
{mp("Iso.R_on", "Iso.C_leg", "Iso.V_gate", "Iso.V_th", "Iso.G_off", "Iso.V_bd", "Iso.R_bd", "Iso.R_path", ("Iso.V_x", "results for the six modes, used in the next steps"))}

<h3>5.1 [N1] Flyback converter: 12 V, {I['P_a']} W</h3>
<p><b>The idea.</b> The switch Q_A fills the core with energy, then the core empties itself into the 12 V output. We want the core to be <b>empty</b> before every new pulse. Then the peak current is the same at every bus voltage, and the loop is easy.</p>
<p><b>Inductance.</b> The converter must already work at {I['V_a_lo']} V. There the pulse is longest, at most {V(100*I['D_a'],0)} % of the cycle:</p>
{calc((S("L", "max"), f"({S('V','min')} · {S('D','max')})² · η / (2 · {S('P','12')} · {S('f','A')})", "(100 · 0.45)² · 0.85 / (2 · 24 · 65 000)", uH(I["L_amax"], 0)), (S("L", "A"), f"{S('A','L')} · {S('N','p')}², with {S('A','L')} = 124 nH · g<sup>−0.7</sup>", f"{V(124*.45**-.7,0)} nH · 48², gap 0.45 mm", uH(I["L_a"], 0)))}
<p><b>Peak current and duty cycle.</b> Each pulse stores ½ · <i>L</i> · <i>I</i>². With 65 000 pulses per second this must give 24 W:</p>
{calc((S("I", "pk"), f"√(2 · {S('P','12')} / (η · {S('L','A')} · {S('f','A')}))", "√(48 / (0.85 · 500 µH · 65 kHz))", f"{V(I['I_apk'],2)} A"), (S("D", "400 V"), f"{S('L','A')} · {S('I','pk')} · {S('f','A')} / 400 V", "500 µH · 1.32 · 65 kHz / 400", V(I["D_a400"], 3)), (S("D", "100 V"), "the same at 100 V", "", V(I["D_a100"], 3)))}
<p><b>Turns ratio and voltages.</b> While the core empties, the output voltage appears on the primary side, multiplied by the turns ratio 48 / 6 = {I['n_a']:.0f}:</p>
{calc((S("V", "or"), f"{S('n','A')} · (12 V + {S('V','F')})", "8 · 12.7 V", f"{V(I['V_or'])} V"), ("Emptying time", f"{S('L','A')} · {S('I','pk')} / {S('V','or')}", "500 µH · 1.32 A / 101.6 V", us(I["t_dm"])), ("Used at 100 V", f"{S('D','100 V')} / {S('f','A')} + emptying time", f"{V(1e6*I['D_a100']/I['f_a'],2)} + {V(1e6*I['t_dm'],2)} µs", f"{V(1e6*(I['D_a100']/I['f_a']+I['t_dm']),1)} of {V(1e6/I['f_a'],1)} µs"))}
<p>So the core is empty before the next pulse, even at {I['V_a_lo']} V.</p>
<p><b>The clamp.</b> Not all field lines go through both windings. This part, the leakage inductance, is assumed as 1.5 % of {S('L','A')}. Its energy cannot reach the output. It would drive the voltage of Q_A to destruction, so D_CL leads it into C_CL, and R_CL turns it into heat. With a wanted clamp voltage of {I['V_cl']} V:</p>
{calc((S("P", "CL"), f"½ · {S('L','LA')} · {S('I','pk')}² · {S('f','A')} · {S('V','CL')} / ({S('V','CL')} − {S('V','or')})", "0.5 · 7.5 µH · 1.32² · 65 kHz · 170 / 68.4", f"{V(I['P_cl'],2)} W"), (S("R", "CL"), f"{S('V','CL')}² / {S('P','CL')}", f"170² / {V(I['P_cl'],2)}", f"{V(I['R_cl0']/1e3)} kΩ → 27 kΩ"), ("Clamp voltage with 27 kΩ", "the same formula, solved again", "", f"{V(I['V_clr'],0)} V"), ("Highest voltage of Q_A", "430 V + clamp voltage", f"430 + {V(I['V_clr'],0)}", f"{V(I['V_qa'],0)} V"), ("Reverse voltage of D_A", f"12 V + 430 V / {S('n','A')}", "12 + 53.8", f"{V(I['V_da'])} V"))}
<p>{V(I['V_qa'],0)} V is {V(100*I['V_qa']/800,0)} % of an 800 V MOSFET. The usual limit is 80 %, so a 650 V type is not enough. D_A is a 150 V Schottky diode.</p>
<p><b>Core and ripple.</b> The core ETD 29 has 76 mm². It must not saturate even at the current limit of {I['I_alim']} A:</p>
{calc((S("B", "max"), f"{S('L','A')} · {S('I','lim')} / ({S('N','p')} · {S('A','e')})", "500 µH · 1.7 / (48 · 76 mm²)", f"{mT(I['B_a'])}, limit 390 mT"), ("Ripple of the 12 V", f"{S('n','A')} · {S('I','pk')} · {S('ESR')}", "8 · 1.32 A · 12 mΩ", f"{V(1e3*I['dV_a'],0)} mV"))}
<p>The ripple comes from the resistance of the capacitor, not from its size. A second small filter or a better capacitor makes it smaller.</p>
<p><b>The loop.</b> The output behaves like one capacitor that gets portions: a simple low-pass filter. The path is: 12 V → divider → TL431 → light → transistor → current command.</p>
{calc((S("G", "A"), f"12 V / {S('I','pk')}", "12 / 1.32", f"{V(I['G_a'],1)} V/A"), (S("f", "pole"), f"1 / (π · {S('R','A')} · {S('C','A')})", "1 / (π · 6 Ω · 1000 µF)", f"{V(I['f_pa'],0)} Hz"), ("Divider", f"{S('V','TL')} / 12 V", "2.495 / 12", V(I["k_a"], 3)), (S("K", "opt"), f"CTR · {S('R','pull-up')} / {S('R','LED')} · {S('K','cs')}", "1.0 · 4.7 kΩ / 1 kΩ · 0.4 A/V", f"{V(I['K_opt'],2)} A/V"), (S("K", "PA"), f"√(1 + ({S('f','c')} / {S('f','pole')})²) / ({S('G','A')} · {S('K','opt')} · divider)", f"√(1 + (800/53)²) / (9.1 · 1.88 · 0.208)", V(I["K_pa"], 2)), (S("K", "IA"), f"2π · 100 Hz · {S('K','PA')}", f"628 · {V(I['K_pa'],2)}", f"{V(I['K_ia'],0)} 1/s"))}
<p>The crossover is 800 Hz. That is slow, but the load of the 12 V hardly changes. The limit rises in {ms(I['t_ssa'],0)} from 0 to {I['I_alim']} A, this is the soft start.</p>
{mp("Iso.L_a", "Iso.n_a", "Iso.L_la", "Iso.R_cl", "Iso.C_cl", "Iso.R_qa", "Iso.V_fa", "Iso.R_fa", "Iso.C_a", "Iso.ESR_a", "Iso.R_a", "Iso.I_alim", "Iso.D_a", "Iso.n_cyc", "Iso.f_a", "Iso.S_a", "Iso.V_tl", "Iso.k_a", "Iso.K_pa", "Iso.K_ia", "Iso.K_opt", "Iso.a_opt", "Iso.V_a_lo", "Iso.V_a_off", "Iso.V_aon", "Iso.V_aoff", "Iso.eta_a", ("Iso.I_apk", "a result: compare with test B"), ("Iso.D_a400", "a result: compare with test B"), ("Iso.V_qa", "a result: compare with test B at 430 V"), ("Iso.dV_a", "a result: compare with test B"))}

<h3>5.2 [N2] Two-switch forward converter</h3>
<p><b>Duty cycle.</b> Both switches on: the winding sees 400 V, the secondary a third of it. The output choke averages the pulses:</p>
{calc((S("D", "400 V"), f"{S('V','x')} · {S('n')} / {S('V','bus')}", f"{V(I['V_x'][1],2)} · 3 / 400", V(I["D_2"], 3)), (S("D", "350 V"), "the same at 350 V", "", f"{V(I['D_2lo'],3)}, limit {I['D_max2']}"))}
<p><b>Why the limit 0.45?</b> After each pulse the magnetising current needs a way out. D_F1 and D_F2 connect the winding in reverse to the bus. So it takes just as long to empty the core as it took to fill it. On-time and reset must both fit into one cycle, so the on-time must stay below one half.</p>
{calc(("Reset time", f"{S('D')} / {S('f','s')}", f"{V(I['D_2'],3)} · 10 µs", us(I["t_r2"])), (S("I", "m"), f"{S('V','bus')} · {S('D')} / ({S('L','M')} · {S('f','s')})", "400 · 0.366 / (2.19 mH · 100 kHz)", f"{V(I['I_m2'],2)} A"), (S("B", "max"), f"{S('V','bus')} · {S('D')} / ({S('f','s')} · {S('N','p')} · {S('A','e')})", "400 · 0.366 / (100 kHz · 24 · 211 mm²)", f"{mT(I['B_2'])}, limit 390 mT"))}
<p>The flux only goes from 0 to one side. So this converter needs twice as many secondary turns as the bridges, and has the warmest transformer.</p>
<p><b>Output choke and currents.</b> {S('L','O')} = {V(1e6*I['L_o'][1],0)} µH:</p>
{calc((f"Δ{S('I','LO')}", f"{S('V','x')} · (1 − {S('D')}) / ({S('L','O')} · {S('f','s')})", "48.83 · 0.634 / (47 µH · 100 kHz)", f"{V(I['dI_2'],2)} A"), ("Highest switch current", f"({S('I','o')} + Δ{S('I')}/2) / {S('n')} + {S('I','m')}", f"(20.83 + {V(I['dI_2']/2,2)}) / 3 + {V(I['I_m2'],2)}", f"{V(I['I_pk2'],2)} A"), ("Primary current, RMS", f"√{S('D')} · average height of the pulse, with its slope", "", f"{V(I['I_rms2'],2)} A"), ("Voltage of a switch", "never more than the bus: D_F1 and D_F2 hold it", "", "400 V, at most 430 V"), ("Voltage of a rectifier", f"430 V / {S('n')}", "430 / 3", f"{V(I['V_ds'][1],0)} V → 250 V type"))}
{mp("Iso.L_o", "Iso.R_Lo", "Iso.sel", "Iso.R_link", "Iso.G_link", ("Iso.D_2", "a result: compare with test C"), ("Iso.t_r2", "a result: compare with test C"), ("Iso.I_pk2", "a result: compare with test C"), ("Iso.B_2", "a result: compare with test C"))}

<h3>5.3 [N3] Half bridge and full bridge</h3>
<p>Both make the same flux and the same output. In the half bridge the winding sees only 200 V, so it gets half the turns. Then it needs twice the current.</p>
{calc((S("D", "half bridge"), f"{S('V','x')} · 2{S('n')} / {S('V','bus')}", f"{V(I['V_x'][2],2)} · 2 · 3 / 400", V(I["D_3"], 3)), (S("D", "full bridge"), f"{S('V','x')} · {S('n')} / {S('V','bus')}", f"{V(I['V_x'][3],2)} · 6 / 400", V(I["D_4"], 3)), ("Both at 350 V", "· 400 / 350", "", f"{V(I['D_3lo'],3)}, limit 0.92"))}
<p>Here <i>D</i> is the share of each <b>half</b> cycle of 5 µs. The limit 0.92 leaves 0.4 µs between two switches of a leg; the gate drivers need {ns(I['t_dead'][2])}.</p>
{calc((S("B", "half bridge"), f"{S('D')} · 200 V / (4 · {S('f','s')} · {S('N','p')} · {S('A','e')})", "0.731 · 200 / (4 · 100 kHz · 12 · 211 mm²)", f"±{mT(I['B_3'])}"), (S("B", "full bridge"), "twice the voltage, twice the turns", "0.731 · 400 / (4 · 100 kHz · 24 · 211 mm²)", f"±{mT(I['B_4'])}"), (f"Δ{S('I','LO')}", f"{S('V','x')} · (1 − {S('D')}) / ({S('L','O')} · 2{S('f','s')})", "48.71 · 0.269 / (15 µH · 200 kHz)", f"{V(I['dI_3'],2)} A"), ("Primary current, half bridge", f"{S('I','o')} / {S('n')} · √{S('D')}", "20.83 / 3 · 0.855", f"{V(I['I_rms3'],2)} A RMS"), ("Primary current, full bridge", "the same with n = 6", "20.83 / 6 · 0.855", f"{V(I['I_rms4'],2)} A RMS"), ("Ripple at the middle of C_S1, C_S2", f"{S('I','o')}/{S('n')} · {S('D')} / (2{S('f','s')}) / (2 · {S('C','S')})", "6.94 · 0.731 · 5 µs / 9.4 µF", f"{V(I['dV_sp'],1)} V"))}
<p>The ripple of the choke has twice the switching frequency, so {V(1e6*I['L_o'][2],0)} µH are enough instead of 47 µH.</p>
{tab(["Switch stress", "Half bridge", "Full bridge"], [["Number of MOSFETs", "2", "4"], ["Highest voltage of each", "430 V", "430 V"], ["Current in the primary winding", f"{V(I['I_rms3'],2)} A", f"{V(I['I_rms4'],2)} A"], ["Conduction loss of all MOSFETs", f"{S('R','on')} · {S('I')}² = {V(I['P_q'][2])} W", f"2 · {S('R','on')} · {S('I')}² = {V(I['P_q'][3])} W"], ["Loss when they close", f"{V(I['P_on'][2])} W", f"{V(I['P_on'][3])} W"], ["Middle point", "two film capacitors", "none"]], "k")}
<p>So the full bridge halves the conduction loss with twice as many switches. Above about 1 kW this pays.</p>
{mp("Iso.C_sp", "Iso.ESR_f", "Iso.n_dead", ("Iso.D_3", "a result: compare with test D"), ("Iso.D_4", "a result: compare with test D"), ("Iso.dI_3", "a result: compare with test D"), ("Iso.B_4", "a result: compare with test D"))}

<h3>5.4 [N4] Phase-shifted full bridge</h3>
<p><b>Lost duty.</b> The choke L_R4 and the leakage inductance, together {V(1e6*I['L_z'],0)} µH, keep the current flowing between the pulses. This is good for the switches. But at the start of each pulse the current has the wrong direction and must turn around first. During this time nothing reaches the output:</p>
{calc((S("D", "lost"), f"4 · {S('L','z')} · {S('f','s')} · {S('I','o')} / ({S('n')} · {S('V','bus')})", "4 · 22 µH · 100 kHz · 20.83 / (5 · 400)", V(I["D_lost"], 4)), ("Divider of the two inductances", f"{S('L','M')} / ({S('L','M')} + {S('L','z')})", "306.5 / 328.5", V(I["k_m5"], 3)), (S("D", "useful"), f"{S('V','x')} · {S('n')} / ({S('V','bus')} · divider)", "48.71 · 5 / (400 · 0.933)", V(I["D_e5"], 3)), ("Phase shift", f"{S('D','useful')} + {S('D','lost')}", f"{V(I['D_e5'],3)} + {V(I['D_lost'],3)}", V(I["D_5"], 3)), ("Phase shift at 350 V", "· 400 / 350", "", f"{V(I['D_5lo'],3)}, limit 0.92"))}
<p>The lost duty is the reason for 20 : 4 turns instead of 24 : 4. The rectifiers pay for it: 2 · 430 V / 5 = {V(I['V_ds'][4],0)} V, without ringing.</p>
<p><b>Switching without voltage.</b> The choke and the capacitance of a leg form a swing. Its impedance says how much voltage the swing makes from a current:</p>
{calc((S("Z", "z"), f"√({S('L','z')} / {S('C','leg')})", "√(22 µH / 1.5 nF)", f"{V(I['Z_z'],0)} Ω"), ("Best dead time", f"a quarter of the swing: (π/2) · √({S('L','z')} · {S('C','leg')})", "1.571 · 181.8 ns", f"{ns(I['t_z'])} → {ns(I['t_dead'][4])}"), ("Current that is needed", f"{S('V','bus')} / {S('Z','z')}", "400 / 121", f"{V(I['I_zvs'],2)} A"), ("Magnetising current, peak", f"{S('V','x')} · {S('n')} / (4 · {S('L','M')} · {S('f','s')})", "48.71 · 5 / (4 · 306.5 µH · 100 kHz)", f"{V(I['I_m5'],2)} A"), ("Ripple of the output choke", f"{S('V','x')} · (1 − {S('D','useful')}) / ({S('L','O')} · 2{S('f','s')})", "48.71 · 0.347 / (15 µH · 200 kHz)", f"{V(I['dI_5'],2)} A"), ("Load from which it works", f"({V(I['I_zvs'],2)} A − {V(I['I_m5'],2)} A) · {S('n')} + Δ{S('I')}/2", f"{V(I['I_zvs']-I['I_m5'],2)} · 5 + {V(I['dI_5']/2,2)}", f"<b>{V(I['I_ozvs'],1)} A = {V(100*I['I_ozvs']/Io,0)} % of full load</b>"))}
<p>The transformer got a gap of {I['g'][4]} mm for this. Without the gap the magnetising current would be five times smaller, and the limit would be at {V(I['I_zvs']*5+I['dI_5']/2-I['I_m5']*I['A_L'][4]/I['A_L'][3]*5,0)} A.</p>
<p><b>Below the limit.</b> At 250 W ({V(250/48,1)} A) the leg only gets to {S('Z','z')} · {V(iz,2)} A = {V(iz*I['Z_z'],0)} V. The rest is closed hard. This concerns only the leg that ends a pause [Q_C1, Q_C2]. The other leg [Q_D1, Q_D2] ends a power pulse: there the output choke helps, and its energy is always enough.</p>
{mp("Iso.L_r5", "Iso.R_r", ("Iso.D_lost", "a result: compare with test E"), ("Iso.D_5", "a result: compare with test E"), ("Iso.I_ozvs", "a result: compare with test e"), ("Iso.I_rms5", "a result: compare with test E"))}

<h3>5.5 [N5] LLC resonant converter</h3>
<p><b>Step 1: turns ratio.</b> At its resonance the converter has the gain 1, whatever the load. So 400 V should lie near the resonance. The half bridge gives the winding ±200 V, the output needs {V(I['V_r1'],2)} V with all losses:</p>
{calc((S("n"), "200 V / 48 V", "4.17", f"16 : 4 = {V(n1,0)}"), ("Gain at 400 V", f"2 · {S('n')} · {S('V','x')} / {S('V','bus')}", f"2 · 4 · {V(I['V_r1'],2)} / 400", V(I["M_nom"], 4)), ("Gain at 350 V", "· 400 / 350", "", V(I["M_lo"], 4)), ("Gain at 430 V, no load", f"2 · {S('n')} · 48 V / 430 V", "2 · 4 · 48 / 430", V(I["M_hi"], 4)))}
<p><b>Step 2: the tank.</b> C_R is three film capacitors of 39 nF in parallel. The leakage of the transformer is a part of L_R, so only the rest is a real choke:</p>
{calc((S("L", "M"), f"{S('A','L')} · {S('N','p')}², with {S('A','L')} = 314 nH · g<sup>−0.741</sup>", f"{V(1e9*I['A_L'][0],0)} nH · 16², gap 1.3 mm", uH(I["L_m"][0])), (S("L", "R"), "choke + leakage", f"{V(1e6*I['L_rx'],1)} + {V(1e6*I['L_lk'][0],1)} µH", uH(I["L_r"])), (S("f", "r"), f"1 / (2π · √({S('L','R')} · {S('C','R')}))", "1 / (2π · √(13.5 µH · 117 nF))", kHz(I["f_r"])), (S("Z", "r"), f"√({S('L','R')} / {S('C','R')})", "√(13.5 µH / 117 nF)", f"{V(I['Z_r'],2)} Ω"), ("λ", f"{S('L','R')} / {S('L','M')}", "13.5 / 66.2", V(I["lam"], 3)), (S("R", "ac"), f"8/π² · {S('n')}² · {S('V','x')} / {S('I','o')}", f"0.811 · 16 · {V(I['V_x'][0],2)} / 20.83", f"{V(I['R_ac'],1)} Ω"), (S("Q"), f"{S('Z','r')} / {S('R','ac')}", "10.74 / 30.1", V(I["Q"], 3)))}
<p><b>Step 3: the gain curve.</b> With <i>x</i> = <i>f</i> / {S('f','r')}, and with sine waves in the whole circuit:</p>
<p style="margin-left: 8mm"><i>M</i> = 1 / √( [1 + λ · (1 − 1/<i>x</i>²)]² + [<i>Q</i> · (<i>x</i> − 1/<i>x</i>)]² )</p>
<p>This usual formula gives {kHz(I['f_fha'])} for 400 V. But the real currents are not sine waves. The exact calculation, period by period, gives a simpler rule:</p>
<p style="margin-left: 8mm"><i>M</i> = 1 / ( 1 + λ · (1 − 1/<i>x</i>²) + {I['k_q']} · <i>Q</i> · (<i>x</i> − 1/<i>x</i>) ) &emsp; (the last part only above the resonance)</p>
<p>The factor {I['k_q']} is fitted to the exact values; the formula is within 1.6 % of them. Solve it for <i>x</i> with a calculator or with <code>fzero</code> in MATLAB, and check by inserting:</p>
{calc(("400 V, full load", f"<i>x</i> = {V(x0,4)}", f"1 / (1 + 0.204 · {V(1-1/x0**2,4)} + 0.24 · 0.356 · {V(x0-1/x0,4)}) = {V(Mx(x0),4)}", kHz(I["f_nom"])), ("350 V, full load", f"<i>x</i> = {V(xl,4)}", f"1 / (1 − 0.204 · {V(1/xl**2-1,4)}) = {V(Mx(xl),4)}", kHz(I["f_lo"])), ("430 V, no load", f"{S('f','r')} / √(1 − (1/<i>M</i> − 1)/λ)", f"126.6 / √(1 − {V(1/I['M_hi']-1,4)} / 0.204)", kHz(I["f_hi"])))}
<p>All three lie between {kHz(I['f_min'],0)} and {kHz(I['f_max'],0)}. <b>Below the resonance the frequency hardly depends on the load.</b> The sine formula does not show this: with it, {V(fha(I['f_lo']),3)} instead of {V(I['M_lo'],3)} would be the gain at {kHz(I['f_lo'])}.</p>
<p><b>Why not lower than {kHz(I['f_min'],0)}?</b> Far below the resonance the curve has a top, here at about {V(f_top/1e3,0)} kHz with full load. Left of it, a lower frequency gives <i>less</i> voltage. The controller would go the wrong way, and the switches would close with voltage. The lowest frequency must stay far to the right of the top.</p>
<p><b>Step 4: currents.</b></p>
{calc((S("I", "m") + ", peak", f"{S('n')} · {S('V','x')} / (4 · {S('L','M')} · {S('f','r')})", f"4 · {V(I['V_x'][0],1)} / (4 · 66.2 µH · 126.6 kHz)", f"{V(I['I_m'],2)} A"), ("Primary current, RMS", f"√( (π · {S('I','o')} / (2√2 · {S('n')}))² + ({S('I','m')}/√3)² )", "√(5.79² + 3.33²)", f"{V(I['I_p'],2)} A"), ("Primary current, peak", f"√( (π · {S('I','o')} / (2{S('n')}))² + {S('I','m')}² )", "√(8.18² + 5.78²)", f"{V(I['I_ppk'],1)} A"), ("AC voltage of C_R, peak", f"{S('I','p,peak')} / (2π · {S('f','r')} · {S('C','R')})", "10.0 / (2π · 126.6 kHz · 117 nF)", f"{V(I['V_Cr'],0)} V, around 200 V"), ("Each rectifier, RMS", f"π/4 · {S('I','o')}", "0.785 · 20.83", f"{V(I['I_srr'],1)} A"))}
<p><b>Step 5: switching without voltage.</b> The magnetising current flows at every load. At the end of each half cycle it moves the middle of the leg to the other side:</p>
{calc(("Time of the change-over", f"2 · {S('Q','oss')} / {S('I','m')}", "2 · 300 nC / 5.78 A", f"{ns(I['t_zvs'])}, dead time {ns(I['t_dead'][0])}"))}
<p>This is the reason for the gap of {I['g'][0]} mm in the core: a small {S('L','M')} makes this current large enough. At the highest frequency the magnetising current is smaller, and {V(r['a']['zvs'][1] if 'zvs' in r['a'] else [c for c in r['checks'] if '430 V' in c['what'] and 'left' in c['what']][0]['model'],0)} V are left when the switch closes. That is harmless.</p>
<p><b>Step 6: the averaged stage, Iso.mode = 6.</b> For long runs the same converter is written without pulses. Seen from the output it is a voltage source with the gain curve, behind a choke and a resistor:</p>
{calc((S("L", "E"), f"π²/4 · {S('L','R')} / {S('n')}²", "2.467 · 13.5 µH / 16", f"{V(1e6*I['L_e'],2)} µH"), (S("R", "E"), "π²/8 · (resistances of the primary side / n² + rectifier + winding)", f"1.234 · ({V(1e3*(I['R_on']+I['R_p'][0]+I['ESR_r']+I['R_r'])/16,1)} + 7.6 + 2.0) mΩ", mO(I["R_e"])), (S("R", "X"), f"{I['k_q']} · π²/8 · {S('Z','r')} / {S('n')}²", "0.24 · 1.234 · 10.74 / 16", f"{V(I['R_x'],3)} Ω"))}
<p>{S('R','X')} · (<i>x</i> − 1/<i>x</i>) is the last part of the gain formula, written as a resistor. Below the resonance it would become negative, and the stage would oscillate without a real reason. So the model sets this part to zero there, just as the formula does. The largest value, at {kHz(I['f_max'],0)}, is {V(I['s_hi'],3)}.</p>
{mp("Iso.C_r", "Iso.L_rx", "Iso.ESR_r", "Iso.f_r", "Iso.lam", "Iso.L_e", "Iso.R_e", "Iso.R_x", "Iso.s_hi", "Iso.V_fav", ("Iso.f_nom", "a result: compare with test A"), ("Iso.f_lo", "a result: compare with test a"), ("Iso.f_hi", "a result: compare with test a"), ("Iso.I_p", "a result: compare with test A"), ("Iso.V_Cr", "a result: compare with test A"), ("Iso.t_zvs", "a result: compare with test A"))}

<h3>5.6 [N6] High-frequency transformer</h3>
<p><b>Step 1: flux.</b> The more turns, the less flux, but the longer the wire. For the LLC converter at {kHz(I['f_nom'])}:</p>
{calc((S("B", "peak"), f"{S('n')} · {S('V','x')} / (4 · {S('f')} · {S('N','p')} · {S('A','e')})", f"4 · {V(I['V_x'][0],2)} / (4 · 132.7 kHz · 16 · 211 mm²)", f"±{mT(I['B_pk'][0])}"))}
<p><b>Step 2: core loss.</b> The data sheet of the material N87 gives three points at 100 °C: 57 kW/m³ (25 kHz, 200 mT), 375 kW/m³ (100 kHz, 200 mT) and 390 kW/m³ (300 kHz, 100 mT). They fix the formula {S('P')} = <i>k</i> · <i>f</i><sup>α</sup> · <i>B</i><sup>β</sup>:</p>
{calc(("α", "ln(375/57) / ln(100/25)", f"{V(ln(375/57),3)} / {V(ln(4),3)}", V(I["al"], 3)), ("β", "(ln(375/390) + α · ln(300/100)) / ln(0.2/0.1)", f"({V(ln(375/390),3)} + {V(I['al']*ln(3),3)}) / 0.693", V(I["be"], 3)), (S("P", "core"), f"<i>k</i> · {S('f')}<sup>α</sup> · {S('B')}<sup>β</sup> · {S('V','e')}", f"1.759 · 132 670<sup>1.359</sup> · 0.1081<sup>2.097</sup> · 24.1 cm³", f"{V(I['P_core'][0],2)} W"))}
<p><b>Step 3: copper.</b> The window has 269 mm². Only {V(100*I['k_cu'],0)} % of it is copper, the rest is insulation and air. Each side gets one half. One turn is 86 mm long. At 100 kHz the current flows mainly at the surface of the wire, so the winding needs litz wire or foil, and the resistance is taken {I['k_ac']} times higher:</p>
{calc(("Copper of one primary turn", "0.5 · 0.35 · 269.4 mm² / 16", "", f"{V(1e6*I['A_p'][0],2)} mm²"), (S("R", "p"), f"1.5 · ρ · {S('N','p')} · {S('l','N')} / area", "1.5 · 0.0227 µΩm · 16 · 86 mm / 2.95 mm²", mO(I["R_p"][0])), (S("R", "s") + ", each half", "the same with 4 turns and 5.89 mm²", "", mO(I["R_s"][0], 2)), (S("P", "cu"), f"{S('R','p')} · {S('I','p')}² + 2 · {S('R','s')} · {S('I','SR')}²", f"15.9 mΩ · {V(I['I_p'],2)}² + 2 · 1.98 mΩ · {V(I['I_srr'],2)}²", f"{V(I['P_cu'][0],2)} W"))}
<p><b>Step 4: temperature.</b> The thermal resistance of {I['R_th']} K/W for this size is assumed, without a fan:</p>
{calc((S("T", "transf"), f"{S('T','air')} + {S('R','th')} · ({S('P','core')} + {S('P','cu')})", f"50 + 11 · ({V(I['P_core'][0],2)} + {V(I['P_cu'][0],2)})", f"{V(I['T_tr'][0],0)} °C"))}
<p><b>Step 5: leakage.</b> The LLC converter <i>needs</i> leakage: 11.7 nH per turn², with the windings side by side, give {uH(I['L_lk'][0])}. The other four want as little as possible: interleaved windings, 2.5 nH per turn². Both numbers are assumed; measure them on the first sample.</p>
{tab(H5, [row5("Turns N_p : N_s", lambda k: f"{I['N_p'][k]} : {I['N_s'][k]}", str), row5("Air gap, mm", lambda k: I["g"][k], lambda x: f"{x:g}"), row5("L_M, µH", lambda k: 1e6*I["L_m"][k], lambda x: V(x, 0)), row5("Leakage, µH", lambda k: 1e6*I["L_lk"][k]), row5("Half of the flux swing, mT", lambda k: 1e3*I["B_pk"][k], lambda x: V(x, 0)), row5("Primary current, A RMS", lambda k: I["I_pr"][k]),
  row5("Core loss, W", lambda k: I["P_core"][k]), row5("Copper loss, W", lambda k: I["P_cu"][k]), row5("Temperature by hand, °C", lambda k: I["T_tr"][k], lambda x: V(x, 0)), row5("Temperature in the model, °C", lambda k: r["ACDdE"[k]]["T"], lambda x: V(x, 0), True)], "k")}
<p>In the circuit the core loss is a resistor across L_M: {S('R','C')} = {S('V','RMS')}² / {S('P','core')} = {V(I['R_c'][0]/1e3,1)} kΩ.</p>
{mp("Iso.N_p", "Iso.n", "Iso.L_m", "Iso.L_lk", "Iso.R_p", "Iso.R_s", "Iso.R_c", "Iso.A_e", "Iso.V_e", "Iso.al", "Iso.be", "Iso.k_c", "Iso.R_th", "Iso.T_air", ("Iso.P_core", "a result: compare with tests A to E"), ("Iso.P_cu", "a result: compare with tests A to E"), ("Iso.T_tr", "a result: compare with tests A to E"))}

<h3>5.7 [N7] Synchronous rectifier</h3>
<p><b>Blocking voltage.</b> A rectifier at a centre tap sees both halves of the winding: 2 · 48 V = {V(I['V_ds'][0],0)} V in the LLC converter, where no choke lets the voltage jump. So a 150 V MOSFET is enough, with {mO(I['R_sr'][0])} at 100 °C. The four others need 250 V types with {mO(I['R_sr'][1],0)} (assumed).</p>
<p><b>Conduction loss.</b> The two rectifiers of the LLC converter carry {V(I['I_srr'],2)} A RMS each:</p>
{calc(("With MOSFETs", f"2 · {S('R','SR')} · {S('I','SR')}²", f"2 · 7.6 mΩ · {V(I['I_srr'],2)}²", f"{V(I['P_sr'][0],2)} W"), ("With diodes only", f"{S('V','BS')} · {S('I','o')} + 2 · {S('R','BS')} · {S('I','SR')}²", f"0.75 · 20.83 + 2 · 2 mΩ · {V(I['I_srr'],2)}²", f"{V(.75*Io+2*I['R_bs']*I['I_srr']**2,1)} W"), ("Saved", "", "", f"{V(.75*Io+2*I['R_bs']*I['I_srr']**2-I['P_sr'][0],1)} W = {V((.75*Io+2*I['R_bs']*I['I_srr']**2-I['P_sr'][0])/10,1)} % of the output power"))}
<p><b>Timing.</b> The controller looks only at the voltage between source and drain of its own MOSFET:</p>
{tab(["Level or time", "Value", "What it does"], [["On", f"{V(1e3*I['V_son'],0)} mV", "only a body diode can make so much voltage: the current has started"], ["Delay on", ns(I["t_son"]), "until then the current flows through the body diode"], ["Shortest on-time", ns(I["t_smin"]), "right after closing the voltage is small, and noise must not switch it off"],
  ["Off", f"{V(1e3*I['V_soff'],0)} mV", f"the current is down to 9 mV / 7.6 mΩ = {V(I['V_soff']/I['R_sr'][0],1)} A: switch off before it turns around"], ["Armed again", f"{I['V_arm']} V in reverse", "only after the rectifier has really blocked may the next pulse start"]], "k")}
<p><b>Output filter.</b> The LLC converter needs no choke: the capacitor of {uF(I['C_o'])} takes the whole AC part. The others have L_O, and the corner frequency is 1 / (2π · √(15 µH · 2200 µF)) = {V(1/(2*pi*sq(I['L_o'][2]*I['C_o'])),0)} Hz.</p>
{mp("Iso.R_sr", "Iso.V_bs", "Iso.R_bs", "Iso.V_son", "Iso.V_soff", "Iso.V_arm", "Iso.n_son", "Iso.n_smin", "Iso.use_sr", "Iso.C_o", "Iso.ESR_o", "Iso.no_L", "Iso.one_w", "Iso.none", ("Iso.I_srr", "a result: compare with test A"), ("Iso.P_sr", "a result: compare with tests A to E"))}

<h3>5.8 [N8] Isolated feedback</h3>
<p><b>Measuring.</b> Divider 1/32, filter {us(I['tau_o'],0)}, converter with 12 bits and 3.3 V, one sample every {us(Ts,1)}. One step of the converter is 3.3 V / 4096 · 32 = {V(1e3*I['LSB']*32,1)} mV at the output.</p>
<p><b>The task of the controller.</b> How much does the output move when the control value <i>u</i> moves? At {kHz(I['f_nom'],0)} the gain curve gives {V(1e3*I['K_f'],4)} mV for each hertz. The whole range from <i>u</i> = 0 to 1 is {kHz(I['f_max']-I['f_min'],0)}:</p>
{calc((S("K", "u"), f"0.1956 mV/Hz · ({S('f','max')} − {S('f','min')})", "0.1956 mV · 150 000", f"{V(I['K_u'][0],1)} V"), ("<i>u</i> at 400 V, full load", f"({S('f','max')} − {S('f')}) / 150 kHz", "(250 − 132.7) / 150", V((I["f_max"] - I["f_nom"]) / 150e3, 3)))}
<p><b>Loop gain at {I['f_c'][0]} Hz, step by step.</b> {S('Z','O')} is C_O in parallel with the 48 V bus. {S('Z','F')} is {S('L','E')} in series with the resistance {mO(I['R_f'][0])}:</p>
{calc((f"|{S('Z','O')}|", f"about 1 / (2π · 900 Hz · ({S('C','O')} + {S('C','48')}))", "1 / (5655 · 3200 µF)", f"{mO(abs(Zo))}, {V(ph(Zo),0)}°"), (f"|{S('Z','F')}|", f"{S('R','F')} + j · 5655 · {S('L','E')}", f"{V(1e3*Zf.real,1)} + j · {V(1e3*Zf.imag,1)} mΩ", f"{mO(abs(Zf))}, {V(ph(Zf),0)}°"), ("Delay", f"360° · 900 Hz · 1.5 · {us(Ts,1)} + filter", f"{V(360*900*1.5*Ts,1)}° + {V(math.degrees(math.atan(w(900)*I['tau_o'])),1)}°", f"{V(-ph(dl),1)}°"), ("Converter", f"{S('K','u')} · {S('Z','O')} / ({S('Z','O')} + {S('Z','F')}) · delay", "", f"{V(abs(Gp),1)} V, {V(ph(Gp),0)}°"),
  ("Controller", f"{S('K','p')} + {S('K','i')} / (j · 5655)", f"{V(1e3*I['K_p'][0],1)}·10⁻³ − j · {V(1e3*I['K_i'][0]/w(900),1)}·10⁻³", f"{V(1e3*abs(Cp),1)}·10⁻³ 1/V, {V(ph(Cp),0)}°"), ("Product", "gains multiplied, angles added", f"{V(abs(Gp),1)} · {V(1e3*abs(Cp),1)}·10⁻³", f"{V(abs(Gp*Cp),2)}, {V(ph(Gp)+ph(Cp),0)}°"), ("Phase margin", "180° − …", f"180 − {V(-(ph(Gp)+ph(Cp)),0)}", f"<b>{V(I['PM'][0],0)}°</b>"))}
<p>So {S('K','i')} = {V(I['K_i'][0],0)} 1/(V·s) makes the gain exactly 1 at {I['f_c'][0]} Hz, and {S('K','p')} = {S('K','i')} / (2π · {I['f_z2'][0]} Hz) = {V(I['K_p'][0],4)} 1/V. The four stages with a choke need a D part too, because a choke and a capacitor turn the phase by 180°. <code>iso_loop.m</code> calculates all of them in the same way:</p>
{tab(H5, [row5("K_u, V", lambda k: I["K_u"][k], lambda x: V(x, 1)), row5("Crossover, Hz", lambda k: I["f_c"][k], str), row5("K_p, 1/V", lambda k: I["K_p"][k], lambda x: V(x, 4)), row5("K_i, 1/(V·s)", lambda k: I["K_i"][k], lambda x: V(x, 1)), row5("K_d, µs/V", lambda k: 1e6*I["K_d"][k]), row5("Phase margin by hand", lambda k: I["PM"][k], lambda x: V(x, 0) + "°"), ["Phase margin in the model"] + [f"<b>{V(r[q]['pm'],0)}°</b>" if q else "as half bridge" for q in ("K1", "K2", "K3", None, "K5")],
  row5("Gain margin, dB", lambda k: I["GM"][k], lambda x: V(x, 1)), row5("Dip after the load step, V", lambda k: I["dv"][k])], "k")}
<p>The phase margins in the model are better, because real rectifiers, windings and the load add damping that the hand calculation leaves out.</p>
<p><b>The barrier.</b> Two ways to send <i>u</i> to the mains side:</p>
{tab(["", "Digital isolator", "Optocoupler"], [["Delay", f"{ns(I['t_iso'])}", f"low-pass of {kHz(I['f_opto'],0)} (assumed): {V(math.degrees(math.atan(.09)),1)}° at 900 Hz"], ["Gain", "exactly 1", "transfer ratio (CTR) 100 to 200 %, different for every part, and it falls with age"], ["Crossover", f"{I['f_c'][0]} Hz", f"half of the ratio: gain {V(r['J'][3]['g900'],2)} at 900 Hz, twice: {V(r['J'][2]['g900'],2)}"], ["Needs", "supply on both sides", "a current through the light diode all the time"]], "k")}
<p><b>An old optocoupler</b> passes only half of <i>u</i>. At full load the converter needs <i>u</i> = {V((I['f_max']-I['f_nom'])/150e3,2)}; the half of 1 is not enough, and the voltage would fall. So the controller must be able to give more than it needs: <code>Iso.k_res</code> = 2 lets its output go up to 2. With the digital isolator 1 is enough.</p>
<p><b>Protection.</b> Both trips work without the program:</p>
{calc(("Short circuit, highest current", f"16 A + 215 V / {S('L','R')} · {ns(I['t_trip'])}", "16 + 215 / 13.5 µH · 0.5 µs", f"{V(I['I_smax'],0)} A"), ("Overvoltage", f"{I['V_ovp']} V, then {ns(I['t_trip'])}", "", "below 63 V"), ("Soft start", f"48 V / {ms(I['t_ss'],0)}", "", f"{I['S_ref']:.0f} V/s"))}
<p>The MOSFETs of the data sheet CFD7 survive far more than {V(I['I_smax'],0)} A for a microsecond. The two smallest trip levels are 9 A, for the two stages with four switches.</p>
<p><b>The sampled D part</b> is a difference of two samples with a memory: weight {V(I['b_d'][1],3)} for the forward converter, memory {V(I['a_d'],3)}. Pole 20 kHz. <b>At light load</b> the voltage may rise a little; {V(1e3*I['V_skip'],0)} mV above the set point the pulses stop until it is down again.</p>
{mp("Iso.k_o", "Iso.a_o", "Iso.LSB", "Iso.V_o", "Iso.S_ref", "Iso.K_p", "Iso.K_i", "Iso.b_d", "Iso.a_d", "Iso.u_max", "Iso.k_res", "Iso.fb", "Iso.n_iso", "Iso.k_ctr", "Iso.f_min", "Iso.f_max", "Iso.f_osc", "Iso.th_0", "Iso.V_ovp", "Iso.I_ocp", "Iso.n_trip", "Iso.V_skip", "Iso.V_pg", "Iso.V_pgoff", ("Iso.PM", "a result: compare with test K"), ("Iso.GM", "a result of iso_loop.m"), ("Iso.dv", "a result: compare with test G"))}

<h3>5.9 The five converters side by side</h3>
<p>400 V, 1000 W. All numbers are calculated, in watts:</p>
{tab(H5, [row5("MOSFETs, resistance", lambda k: I["P_q"][k], lambda x: V(x, 1)), row5("MOSFETs, closing", lambda k: I["P_on"][k], lambda x: V(x, 1)), row5("Core", lambda k: I["P_core"][k], lambda x: V(x, 1)), row5("Copper of the transformer", lambda k: I["P_cu"][k], lambda x: V(x, 1)), row5("Rectifiers", lambda k: I["P_sr"][k], lambda x: V(x, 1)), row5("Output choke, ideal diode, wiring", lambda k: I["P_ch"][k], lambda x: V(x, 1)), row5("All", lambda k: I["P_sum"][k], lambda x: V(x, 1), True), row5("Efficiency, %", lambda k: 100*I["eta"][k], lambda x: V(x, 1), True), row5("Voltage of the rectifiers", lambda k: I["V_ds"][k], lambda x: V(x, 0) + " V")], "k")}
<p><b>The choice is the LLC converter.</b> It switches without voltage at every load, needs no output choke, and its rectifiers see the smallest voltage. Its price: the frequency changes, and the gain range is small.</p>
<p><b>"Closing"</b> is the energy that is lost when a MOSFET closes while there is still voltage across it. It is calculated here with a switching charge of 21 nC and a gate resistor of 10 Ω + 8 Ω, which gives {ns(I['t_sw'])} at half of the bus voltage. <b>The Simscape model does not contain this loss</b>, because its switches are ideal. Gate drivers, control and the 12 V supply are not in the table.</p>

<h3>5.10 Neighbours and solver steps</h3>
{calc(("Solver step, switched", "1 / (800 · 65 kHz)", "", f"{ns(h,2)}, 520 steps per cycle of 100 kHz"), ("Solver step, averaged", "1 / (2 · 65 kHz)", "", us(I["Ts"][5])), ("Dead time in steps", "192 ns / 19.23 ns", "", f"{I['n_dead'][0]}, phase shift {I['n_dead'][4]}"), ("Mains good", "measured in topic 4", "", ms(U["t_ac"])), ("PFC stage starts", "20 ms after the relay of topic 1", "220.2 + 20 ms", ms(U["t_pfc"])), ("Mains missing: time to 350 V", f"½ · {S('C','bus')} · ({S('V','1')}² − 350²) / {S('P','bus')}", "", f"{V(1e3*r['i']['hand'],1)} ms"))}
<div class="map"><b>Simulink Mapping:</b><div><code>[Iso.mode] = [1]</code> → picks the number of the stage in every mask field that ends with <code>(Iso.mode)</code></div><div><code>[Iso.Ts(Iso.mode)] = [19.23e-9]</code> → mask field <code>Ts</code> of [N0] to [N8] and <code>DOWN_T06_48V_Bus</code> → <code>[Solver_5: LocalSolverSampleTime]</code> and every <code>[Sample time]</code></div><div><code>[Iso.Ts_log(Iso.mode)] = [38.46e-9]</code> → mask field <code>Ts_log</code> → all blocks with the name <code>log_…</code></div></div>
{mp("Iso.C_48", "Iso.ESR_48", "Iso.v_0", "Down.P_48", "Down.t_48", "Down.V_48lo", "Down.R_48", "Down.R_sc", "Down.t_sc", "Down.P_wA", "Down.P_wB", "Up.V_pk", "Up.R_up", "Up.t_ac", "Up.t_pfc")}
<h3>5.11 The test results</h3>
<p><code>test_T05_Isolated_SMPS</code> runs the model in 20 parts and compares {NCHK} numbers. "Limit" means: the model must stay on the right side of this number.</p>
""" + gk.checks()

# ---------------------------------------------------------------- section 6
SRmV = 1e3 * y("A1", 5) * I["R_sr"][0]
body += f"""
<h2 class="new">6. Waveforms, step by step</h2>
<p>All graphs are drawn by MATLAB from the results of the tests. Run <code>plot_T05_waveforms</code> to open them as MATLAB windows, where you can zoom. A black circle with a number is a measured point; the table below the graph explains it.</p>
<h3>6.1 LLC converter: one cycle at 400 V and full load</h3>
""" + graph("A1", f"LLC converter, 400 V, 1000 W, {kHz(r['A']['f'])}.") + \
    look("Start with the gate signals at the top. Only one of them is on at a time, and there is a short gap between them. Then look at the two currents in the winding: the large sine wave <code>i_p</code> and the triangle <code>i_m</code>. Their difference is the part that reaches the output.") + \
    points("A1", "Q_L1 is on: the middle of the half bridge lies at the bus voltage, minus the small voltage across Q_L1.", f"Top of the current in the winding. By hand {V(I['I_ppk'],1)} A.",
           f"The magnetising current at the end of the half cycle. Now Q_L1 opens, and this current moves the middle of the leg down to 0 V in {ns(I['t_zvs'])}. By hand {V(I['I_m'],2)} A at the resonance, a little less at {kHz(I['f_nom'],0)}.",
           f"C_R at its highest voltage: 200 V in the middle, {V(y('A1',4)-200,0)} V more at the top. By hand {V(I['V_Cr'],0)} V.", f"Top of the current of Q_SA: about π/2 · {V(Io,1)} A = {V(pi/2*Io,1)} A. Q_SB takes the next half cycle.") + \
    tab(["Interval", "What is on", "In plain words"], [["first half", "Q_L1, Q_SA", "The bus pushes the swing. C_R charges, the sine wave goes through the transformer to the output."], ["first gap, 192 ns", "nothing", "The magnetising current alone moves the middle of the leg from 400 V to 0 V. Then Q_L2 closes without any voltage."], ["second half", "Q_L2, Q_SB", "C_R gives back what it stored, in the other direction."], ["second gap", "nothing", "The same change-over, back to 400 V."]], "iv") + f"""
<h3>6.2 LLC converter at both ends of its range</h3>
""" + graph("A2", "The two upper curves: 350 V and full load. The two lower curves: 430 V without load.") + \
    look("Compare the shapes. At 350 V the sine wave is finished before the half cycle ends, and both currents run together for a while. At 430 V the output needs nothing, and only the triangle of the magnetising current is left.") + \
    points("A2", f"Lowest bus voltage: the same power needs more current. {V(y('A2',1))} A, far below the trip at {I['I_ocp'][0]} A.", "No load: the top of the triangle. This current never stops, it costs a little heat also without load. But it also lets the switches close without voltage.") + \
    graph("A3", "The gain curves: lines from the formula of section 5.5, circles from the model. The dashed lines are the limits 100 kHz and 250 kHz.") + \
    look(f"Read it from right to left: a lower frequency gives more gain. The three curves meet at the resonance, {kHz(I['f_r'])}, where the load has no influence.") + \
    points("A3", f"350 V, full load. By hand {kHz(I['f_lo'])}.", f"400 V, full load. By hand {kHz(I['f_nom'])}.", f"430 V, no load. By hand {kHz(I['f_hi'])}; the output capacitances of the switches, which the formula leaves out, cause the difference.", "The resonance: gain 1 for every load.") + f"""
<h3>6.3 Flyback converter</h3>
""" + graph("B1", "Flyback at 400 V. The pulse is short, the pause at the end is long.") + \
    look("Two triangles follow each other: first <code>i_QA</code> fills the core, then <code>i_DA</code> empties it. When both are 0, the core is empty and the switch voltage falls back to the bus voltage.") + \
    points("B1", f"Top of the triangle. The comparator ends the pulse here. By hand {V(I['I_apk'],2)} A; the model needs a little less, because its losses are smaller than the assumed 15 %.", f"Q_A has just opened. The leakage inductance pushes its current into the clamp. By hand 400 + {V(I['V_clr'],0)} = {V(400+I['V_clr'],0)} V.",
           f"The core gives its energy to the output: bus voltage plus {S('V','or')} = 400 + {V(I['V_or'],0)} V.", f"The current starts on the other side: {S('n','A')} · {V(r['B_400']['i_pk'],2)} A = {V(8*r['B_400']['i_pk'],1)} A, minus the part that went into the clamp.", "The core is empty. No current flows anywhere until the next clock.") + \
    graph("B2", "The same converter at 101 V, just after it has started.") + \
    points("B2", "The same peak current as at 400 V, because every pulse must carry the same energy. Only the ramp is four times slower.", f"Now the switch sees only 101 V + {V(y('B2',2)-101,0)} V.", f"The core is empty {V(1e6/I['f_a']-t('B2',3)+t('B2',1)-1e6*r['B_101']['D']/I['f_a'],1)} µs before the next pulse. This is the tightest case, and it still fits.") + f"""
<h3>6.4 Two-switch forward converter</h3>
""" + graph("C1", "Forward converter at 400 V and full load.") + \
    look("The winding voltage <code>v_m</code> tells the whole story: + 400 V while both switches are on, − 400 V while the core is emptied, 0 V while it rests. The two blocks have the same area.") + \
    points("C1", f"End of the pulse, highest switch current. By hand {V(I['I_pk2'],2)} A.", f"Highest flux density. By hand {mT(I['B_2'])}; the material allows 390 mT.", "Both switches open. D_F1 and D_F2 conduct and connect the winding in reverse to the bus.",
           f"The core is empty. Reset time {us(r['C']['t_reset'])} in the model, {us(I['t_r2'])} by hand. It always rests before the next pulse.", f"Top of the choke current: {V(Io,1)} A plus half of the ripple.") + f"""
<h3>6.5 Full bridge</h3>
""" + graph("D1", "Full bridge at 400 V and full load. The half bridge looks the same, with 200 V and twice the current.") + \
    look("Positive and negative pulses take turns. The flux goes up in one and down in the other, so it uses both directions of the core.") + \
    points("D1", "Q_B1 and Q_B4 are on: the winding sees the bus voltage.", f"All switches are open. The choke current goes on and divides itself between both rectifiers: half of {V(2*y('D1',2),1)} A each.",
           f"Flux density. By hand ± {mT(I['B_4'])}. The curve lies {V(y('D1',3)-1e3*r['d']['B_half'],0)} mT too high: a small direct part from the start of the run is left, and it fades only slowly. In hardware a capacitor in series with the winding, or current-mode control, takes care of it.", f"Top of the choke current: {V(Io,1)} + {V(I['dI_4'] if 'dI_4' in I else I['dI_3']/2,1)} A.") + f"""
<h3>6.6 Phase-shifted full bridge</h3>
""" + graph("E1", "Phase-shifted bridge at 400 V and full load.") + \
    look("Each gate signal is on for half of the cycle, always. Only the shift between the two legs changes. Compare the voltage of the winding with the output of the rectifier: the rectifier starts later. This gap is the lost duty.") + \
    points("E1", f"The pulse has begun, but the current still has to turn around. Until then the output gets nothing. Lost duty {V(r['E']['D_lost'],3)} in the model, {V(I['D_lost'],3)} by hand; real rectifiers let the current start to fall a little earlier.",
           f"The winding sees {V(100*I['k_m5'],0)} % of the bus voltage, minus the loss of the switches. The rest is across the choke.", f"End of the pulse: load current / 5 + magnetising current + ripple. By hand {V(Io/5+I['I_m5']+I['dI_5']/10,1)} A.", "The pause: the winding is almost short-circuited by two switches, and the current goes on flowing. This costs heat, but this current moves the next leg.") + \
    graph("E2", "The leg that ends the pause, just before its upper switch closes. Top: full load. Middle: a quarter of the load.") + \
    points("E2", "Full load: the middle of the leg has reached the bus voltage by itself. The switch closes without voltage.", f"A quarter of the load: the swing only gets to {V(y('E2',2),0)} V. By hand {V(r['e']['hand'][1],0)} V. The gate then closes the last {V(r['e']['zC'][1],0)} V hard.") + f"""
<h3>6.7 Synchronous rectifier</h3>
""" + graph("F1", "One pulse of Q_SA. Two runs: with the controller, and with the body diodes only.") + \
    look("The area between the two voltage curves, multiplied by the current, is the heat that the MOSFET saves.") + \
    points("F1", f"The current starts in the body diode. Its {V(1e3*I['V_bs'],0)} mV are more than the {V(1e3*I['V_son'],0)} mV of the controller.", f"The MOSFET conducts: {V(y('A1',5),1)} A · 7.6 mΩ = {V(SRmV,0)} mV.", f"Without the controller: {V(1e3*I['V_bs'],0)} mV plus 2 mΩ · {V(y('A1',5),0)} A.", f"The gate opens {ns(1e-6*t('F1',4))} after the start: {ns(I['t_son'])} of the controller, rounded to the steps of the solver.") + f"""
<p>Heat of both rectifiers: {V(sum(r['A']['P_sr']),1)} W instead of {V(sum(r['F']['P_sr']),1)} W. At the end the gate closes at 9 mV, and the body diode takes the last {V(I['V_soff']/I['R_sr'][0],1)} A.</p>
<h3>6.8 The loop: load step and loop gain</h3>
""" + graph("G1", "The load jumps from 500 W to 1000 W at 0 µs. Switched model and averaged model.") + \
    look("Two different models, one result. The switched one shows the ripple, the averaged one only the mean value.") + \
    points("G1", f"Deepest point of the switched model: {V(r['G']['dip'],2)} V below the start.", f"Deepest point of the averaged model: {V(r['g']['dip'],2)} V. By hand {V(I['dv'][0],2)} V. In the switched model the resonant tank reacts a little faster, so its dip is smaller.", f"After 1.5 ms the voltage is back. It ends {V(r['G']['v0']-r['G']['v_end'],2)} V lower than before, because {mO(I['R_path'],0)} of wiring lie behind the point that the controller measures.") + \
    graph("J1", "Loop gain with the digital isolator and with three optocouplers, measured in the averaged model at 900 Hz and 1800 Hz. Lines: by hand.") + \
    look("The crossover is where the gain passes 0 dB. The phase margin is the distance of the phase from −180° at this frequency.") + \
    points("J1", f"Digital isolator: gain {V(r['J'][0]['g900'],2)} at 900 Hz. By hand 1.", f"Optocoupler with twice the transfer ratio: the gain doubles (+ 6 dB), and the crossover moves to a higher frequency.", "Optocoupler with half of the transfer ratio: − 6 dB, the loop gets slow. So the crossover of one and the same design varies by a factor of almost four.", f"Phase with the digital isolator. The margin is 180° − {V(-y('J1',4),0)}° = {V(180+y('J1',4),0)}°.") + f"""
<h3>6.9 Protection</h3>
""" + graph("H1", "A broken divider reports only 76 % of the voltage, so the controller drives the output too high.") + \
    points("H1", "The output passes 62 V. This comparator has its own divider, so it sees the real voltage.", f"{V(t('H1',2)-t('H1',1),2)} µs later TRIP_ISO is set. All gates are off.", "The current in the tank has faded away. No more energy comes to the output.") + \
    graph("H2", "Short circuit on the 48 V bus at 0 µs.") + \
    look("The first current comes from the capacitors, not from the converter. The converter follows, its current grows from cycle to cycle.") + \
    points("H2", "The voltage at the short circuit breaks down at once. The rest comes from the resistances of the capacitor and the short circuit.", f"Highest current in the winding: {V(r['h']['i_max'],1)} A. By hand it can never be more than {V(I['I_smax'],0)} A.", f"{ns(1e9*0+r['h']['t_trip']-r['h']['t_16'])} after the current has passed {I['I_ocp'][0]} A the trip is set.", "C_O empties itself into the short circuit. The converter no longer helps.") + f"""
<h3>6.10 From the plug to 48 V, and back</h3>
""" + graph("I1", "Cold start with 230 V. Averaged converter, so the complete start fits into one run.") + \
    look("Read it from top to bottom. Each line waits for the one above it.") + \
    points("I1", f"The bus reaches {I['V_a_lo']} V: the flyback starts.", f"The 12 V pass {I['V_aon']} V: AUX_OK. The gate drivers have their supply, long before they are needed.", "Topic 4 reports BUS_OK at 385 V. Now the LLC converter may start.", f"The 48 V pass {I['V_pg']} V: PG. Topic 6 may switch on its loads.") + \
    graph("I2", "The soft start in detail. Time 0 is the moment of BUS_OK.") + \
    points("I2", f"At first the converter works at its highest frequency. Here it gives the least power.", "Halfway: the output follows the ramp of 2400 V/s. By hand 24 V after 10 ms.", f"PG, {V(t('I2',3),1)} ms after BUS_OK. By hand {V(1e3*I['V_pg']/I['S_ref'],1)} ms; the filters and the controller add the rest.", "The load of 1000 W starts. At this lower voltage it needs more current than later.") + \
    graph("I3", "The mains fails at 0 ms, at full load.") + \
    points("I3", f"The bus is down to {Vlo:.0f} V, {V(t('I3',1),1)} ms after the mains has gone. By hand {V(1e3*r['i']['hand'],1)} ms.", "The 48 V have not noticed anything.", f"The price: the frequency is down to {kHz(1e3*y('I3',3),0)}. At {kHz(I['f_min'],0)} the reserve ends.") + \
    "<h3>6.11 Healthy or faulty?</h3>" + tab(["Trace in the Scope", "Healthy", "Faulty", "First thing to check"], [
        ["<code>f_sw</code>, 400 V, full load", f"about {V(r['A']['f']/1e3,0)} kHz", "stands at 100 kHz", "bus voltage too low, or wrong turns ratio"],
        ["<code>f_sw</code>, light load", "150 to 200 kHz", "pulses come and go", "normal below some watts; otherwise the resonant choke is too small"],
        ["<code>v_HB</code> before Q_L1 closes", "already at the bus voltage", "a jump when the gate opens", "dead time too short, or air gap missing"],
        ["<code>i_p</code>", "the same height up and down", "one side higher", "the two rectifiers or the two halves of the winding differ"],
        ["<code>v_SA</code>", "0.75 V for 80 ns, then below 0.3 V", "0.75 V all the time", "supply of the rectifier controller"],
        ["<code>v_48</code> after a load step", "dips below 0.5 V, no ringing", "rings for a long time", "phase margin: aged optocoupler, wrong C_O"],
        ["flux <code>B</code>", "symmetrical, below 200 mT", "climbs from cycle to cycle", "on-times of the bridge differ: use a series capacitor"],
        ["<code>AUX_OK</code>", "comes before <code>BUS_OK</code>", "goes on and off", "the 12 V are overloaded; short circuit in a gate driver"]])

# ---------------------------------------------------------------- section 7
body += f"""
<h2 class="new">7. Key points and rules of thumb</h2>
<h3>Design rules</h3>
<ol>
<li><b>Choose by power.</b> Up to about 100 W flyback, up to about 300 W forward, from there half bridge or LLC converter, above 1 to 2 kW full bridge with phase shift or LLC converter with a full bridge.</li>
<li><b>Put the normal operating point at the resonance.</b> There the LLC converter has its best efficiency. Use the range below for the time without mains, the range above for light load.</li>
<li><b>Dead time and magnetising current belong together.</b> The time of the change-over, 2 · {S('Q','oss')} / {S('I','m')}, must be well below the dead time. If you change the MOSFET, calculate it again.</li>
<li><b>For a forward converter, the on-time stays below one half.</b> Otherwise the core does not get empty, and the flux climbs until the switches break.</li>
<li><b>Lost duty is the price for soft switching.</b> A larger choke gives a wider range without voltage, and takes more of the duty. 5 to 10 % at full load is usual.</li>
<li><b>Half of the loss in copper, half in the core.</b> If the core is hotter, add turns; if the copper is hotter, take turns away.</li>
<li><b>Above 10 A always synchronous rectifiers.</b> Here they save {V(sum(r['F']['P_sr'])-sum(r['A']['P_sr']),0)} W.</li>
<li><b>Calculate the loop with the worst optocoupler.</b> Phase margin with twice the ratio, output range with half of it.</li>
<li><b>The trip does not wait for the program.</b> Comparator, latch and gate driver, on the same side of the barrier as the switches.</li>
</ol>
<h3>Simscape pitfalls</h3>
{tab(["Pitfall", "What you see", "Cure"], [
 ["Secondary side without its own ground", "The solver stops with an error", "Each isolated side needs its own Electrical Reference. The Solver Configuration is shared through the transformer"],
 ["Mode changed, step not", "Dead times and filters are wrong", "Call <code>iso_steps</code> after every change of <code>Iso.mode</code>"],
 ["Step too long for the dead time", "The switches close with voltage", "At least ten steps in the dead time"],
 ["Empty C_R at the start", "The first current is several times too high", "Start with the highest frequency and the ramp, or set <code>Iso.v_cr0</code> = 200"],
 ["Two circuits with different steps", "Energy appears from nowhere", "Measure the voltage on one side, send the <b>average</b> of the current back, as [N0] does"],
 ["Averaged stage below the resonance", "It oscillates without a reason", "The part with <i>x</i> − 1/<i>x</i> must not become negative"],
 ["Ideal switches", "The efficiency is too good", "Add the closing loss by hand, section 5.9"],
 ["More than 1000 blocks", "MATLAB Home refuses to run the model", "Replace finished topics by a small block that behaves the same. Each logged signal counts as a block too"]])}
"""

# ---------------------------------------------------------------- section 8
body += f"""
<h2 class="new">8. Connection guide to topic 6, DC-DC Conversion</h2>
<h3>8.1 Pin to pin</h3>
""" + fig(flow.f81().svg(), "Two power wires and three signals. The 12 V are a wire in hardware; in the model they end inside [N1].") + f"""
<h3>8.2 Power rail handoff</h3>
{tab(["Item", "Minimum", "Normal", "Maximum", "Check in topic 6"], [
 ["Voltage <code>VBUS48</code> to <code>SGND</code>", f"{I['V_pgoff']} V, then PG = 0", f"{V(r['A']['v_48'],1)} V at full load, {V(r['a']['v_430'],1)} V without load", f"{I['V_ovp']} V at the trip", "MOSFETs for 80 or 100 V"],
 ["Load step 500 W", f"dip of {V(r['G']['dip'],2)} V", "", "", "the converters of topic 6 must not stop because of it"],
 ["Ripple at C_O", "", f"{V(1e3*r['A']['pp_o'],0)} mV peak to peak, at twice the switching frequency", "", "input filter of every converter, so that the frequencies do not beat"],
 ["Capacitor of the bus", uF(.8*I["C_48"]), uF(I["C_48"]), "up to twice: calculate the loop again", "only one C_48, do not count it twice"],
 ["Current", "0 A", f"{V(Io,1)} A", f"{V(y('I2',4),0)} A at the moment of PG", "soft start of the loads after PG, one after the other"],
 ["Without mains", "", ms(r["i"]["t_350"]), "", "after PG = 0 switch off the loads, the battery first"],
 ["12 V, 2 A", f"{I['V_aoff']} V, then AUX_OK = 0", f"{V(r['B_400']['v_12'],2)} V", "", "sum of all gate drivers and the controller below 2 A"]])}
<h3>8.3 Grounds</h3>
{tab(["Ground", "What it is", "Rule"], [["PGND", "0 V of topics 2 to 4, of the LLC converter and the flyback switch", "connected to the mains through the bridge. Never touch, never connect to a cable of the user"], ["SGND", "0 V of the 48 V side", "ground of topics 6 to 8. One Electrical Reference in the model, and no second one in topic 6"], ["AGND", "0 V of the 12 V output", "has its own Electrical Reference in the model. In hardware connect it once to SGND, near the controller"], ["PE", "case and heatsink", "SGND may be connected to PE, PGND never"]], "k")}
<h3>8.4 Control and logic handoff</h3>
{tab(["Signal", "Type", "Sample time", "Meaning", "What topic 6 must do"], [
 ["<code>PG</code>", "double, 0 or 1", f"{us(Ts,1)}", f"48 V above {I['V_pg']} V, until below {I['V_pgoff']} V", "EN: start the soft start with 1, stop with 0"],
 ["<code>TRIP_ISO</code>", "double, 0 or 1", "every solver step", "fault in topic 5, latched", "goes to topic 4; TRIP_ALL comes back and stops everything"],
 ["<code>TRIP_ALL</code>", "double, 0 or 1", "every solver step", "fault anywhere", "all gates off at once"],
 ["<code>v_o48</code>", "double, V", "every solver step", "measured voltage at C_O", "feedforward of the duty cycle"],
 ["<code>AUX_OK</code>", "double, 0 or 1", "every solver step", "the 12 V are there", "no gate pulse without it"]])}
<h3>8.5 Seven steps without an error</h3>
<ol>
<li>Run <code>init_Isolated_SMPS</code> first. It calls the scripts of topics 1 to 4 and <code>startup_init</code>.</li>
<li>Set <code>Iso.mode = 6</code> for long runs, and call <code>iso_steps</code>.</li>
<li>In a copy of the model, replace the load inside <code>DOWN_T06_48V_Bus</code> by the first converter of topic 6. Keep C_48.</li>
<li>Connect <code>VBUS48</code> → <code>V+</code> and <code>SGND</code> → <code>SGND</code>. Do not add another Electrical Reference.</li>
<li>Connect <code>PG</code> to EN and <code>TRIP_ALL</code> to TRIP. Bring the trip of topic 6 to <code>TRIP_ANY</code>.</li>
<li>Check the sum of the power: never more than {I['P_o']} W at the 48 V bus.</li>
<li>Run <code>test_T05_Isolated_SMPS</code> again. All {NCHK} checks must still pass.</li>
</ol>

<h2>9. Future improvements</h2>
<h3>Hardware</h3>
{tab(["Upgrade", "Gain", "Price"], [
 [f"Stop level 340 V with {95} kHz", "10 ms without mains also with an old bus capacitor", "a little more current, C_R for a higher voltage"],
 ["GaN transistors on the mains side", "much smaller output charge: shorter dead time, less magnetising current, 300 to 500 kHz", "gate drive and layout are more difficult"],
 ["Planar transformer", "flat, the same leakage in every piece", "costs of the circuit board, more capacitance between the windings"],
 ["Resonant choke inside the transformer", "one part less", f"{uH(I['L_r'])} of leakage must be built exactly"],
 ["Two LLC converters, shifted by 90°", "ripple at C_O almost disappears, half of the current in each", "their tanks differ, so the current must be shared actively"],
 ["Active clamp or quasi-resonant flyback", f"the {V(I['P_cl'],1)} W of the clamp come back, less noise", "one more MOSFET or another controller"]])}
<h3>Control and simulation</h3>
{tab(["Upgrade", "Gain"], [
 ["Controller on the 48 V side", "it sees the output directly, and only the gate signals cross the barrier, through digital isolators"],
 ["Charge-mode control of the LLC converter", "a simple plant of first order, higher crossover, short circuit is limited in every cycle"],
 ["Adaptive dead time", "always just long enough, for every load and every bus voltage"],
 ["Burst mode at light load", "less loss without load"],
 ["Closing loss as a block", "efficiency directly from the model"],
 ["Spread of values", f"C_R ± 5 %, {S('L','R')} ± 10 %: move the resonance, and check the range from {kHz(I['f_min'],0)} on"]], "k")}
<h3>Sources</h3>
<ul><li>MOSFET on the mains side: Infineon, data sheet IPP60R090CFD7, Rev. 2.0, <a href="https://www.infineon.com/assets/row/public/documents/24/49/infineon-ipp60r090cfd7-ds-en.pdf">infineon-ipp60r090cfd7-ds-en.pdf</a>. It was chosen because its body diode recovers fast, which a resonant converter needs after a fault.</li>
<li>Rectifier: Infineon, data sheet IPP051N15N5, Rev. 2.1, <a href="https://www.infineon.com/assets/row/public/documents/24/49/infineon-ipp051n15n5-datasheet-en.pdf">infineon-ipp051n15n5-datasheet-en.pdf</a>. Its controller: Texas Instruments, UCC24612, SLUSCM5A, <a href="https://www.ti.com/lit/ds/symlink/ucc24612.pdf">ucc24612.pdf</a></li>
<li>Cores and material: TDK, <a href="https://www.tdk-electronics.tdk.com/inf/80/db/fer/etd_49_25_16.pdf">ETD 49/25/16</a>, <a href="https://www.tdk-electronics.tdk.com/inf/80/db/fer/etd_29_16_10.pdf">ETD 29/16/10</a>, <a href="https://www.tdk-electronics.tdk.com/download/528882/71e02c7b9384de1331b3f625ce4b2123/pdf-n87.pdf">N87</a></li>
<li>Feedback: Texas Instruments, <a href="https://www.ti.com/lit/ds/symlink/tl431.pdf">TL431</a>, SLVS543S, and <a href="https://www.ti.com/lit/ds/symlink/iso7721.pdf">ISO7721</a>, SLLSEP3G. Vishay, <a href="https://www.vishay.com/docs/83740/sfh617a.pdf">SFH617A</a>, document 83740, Rev. 2.5</li></ul>
<h3>What this guide does not prove</h3>
<ul><li>The leakage inductances, the thermal resistance, the resistance of the 250 V MOSFETs and the switching charge are assumed. Measure them on the first sample.</li>
<li>The rectifiers do not ring here. In hardware the voltage of the rectifiers in the four converters with a choke can rise to twice the value of section 5.7. They need a snubber or a clamp.</li>
<li>The loss of closing switches is calculated, not simulated. Gate drive, control and standby power are not included.</li>
<li>The output capacitance of the MOSFETs is constant here. In reality it is much larger at low voltage. The value is chosen so that the <b>time</b> of the change-over is right.</li>
<li>The averaged converter has no ripple, and below the resonance its gain does not depend on the load at all. The real difference there is below 1 %.</li>
<li>Topics 1 to 3 are a stand-in in this model. Their real behaviour was tested in topic 4 in one complete run.</li>
<li>No creepage distances, no insulation tests, no EMI and no safety approval were examined. The transformer is a safety part: it needs reinforced insulation between the two sides. Nothing was measured on hardware.</li></ul>
"""
gk.publish(body + et.annex("T05"), "Topic 5: Isolated SMPS", "PowerSupply, topic 5: Isolated SMPS, revision A", "T05_Isolated_SMPS_RevA")
