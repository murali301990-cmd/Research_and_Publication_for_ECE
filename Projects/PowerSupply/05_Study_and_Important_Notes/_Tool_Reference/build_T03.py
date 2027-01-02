"""Builds the guide of topic 3, PFC Stage (HTML and PDF), in the nine-section blueprint. The page tools are in guide_kit.py.

Numbers:   T03/model_values.json (workspace after init_PFC_Stage.m) and T03_results.json (test_T03_PFC_Stage.m)
Mappings and masks: T03/model_settings.json and model_masks.json, read from the finished model.     Run:  python -X utf8 build_T03.py
"""
import math, re
from html import escape
import guide_kit as gk, equation_tex as et
from guide_kit import V, S, tab, calc, fig, pic, mp, masktab, graph, points, look, PRJ
import circuits_T03 as cir, flow_T01, flow_T03 as flow, block_kit as bk, blocks_T03 as blk

K = gk.setup("T03", "T03_PFC_Stage", {"A1": "ms", "A2": "µs", "A3": "µs", "B1": "ms", "C1": "ms", "C2": "µs", "C3": "µs", "D": "µs", "E1": "ms", "E2": "µs", "F": "Hz", "G": "ms", "H1": "ms", "H2": "µs", "H3": "ms"})
r, PT = K.r, K.PT
P, F, A, D, Sp, C_, B_ = (K.val[k] for k in ("Pfc", "Fe", "AcIn", "Down", "Specs", "SimCtrl", "Boost"))
NCHK = len(r["checks"]); rA, rB, rC, rc, rD, rd, rE, rF, rf, rG, rg, rH, rh = (r[k] for k in ("A", "B", "C", "c", "D", "d", "E", "F", "f", "G", "g", "H", "h"))
io = lambda a, b, c: tab(["", ""], [["Input", a], ["Core function", b], ["Output", c]], "io")
uH = lambda k, n=0: f"{V(1e6*P[k], n)} µH"; mO = lambda x, n=1: f"{V(1e3*x, n)} mΩ"; us = lambda x, n=2: f"{V(1e6*x, n)} µs"
h = C_["Ts_sim"]; Ts = C_["Ts_ctrl"]; Vo = P["V_o"]; Vpk = A["V_pk_min"]; w0 = 2 * math.pi * 50
I_bus = Sp["P_bus"] / Vo; I_Cbus = math.sqrt(P["I_D"]**2 - I_bus**2); E_bus = .5 * D["C_bus"] * Vo**2
y = lambda g, n: PT[g][n - 1]["y"]
t = lambda g, n: PT[g][n - 1]["t"]

# ---------------------------------------------------------------- page 1 and section 1
body = f"""
<h1>Topic 3: PFC Stage</h1>
<p class="sub">Study guide in nine sections, for the complete power supply. Revision A.</p>
<div class="box"><p>This topic takes the rectified mains of topic 2 and makes a steady 400 V from it. While it does this, it draws a current that has the same shape as the mains voltage. That is <b>power factor correction</b>, PFC. The supply uses a <b>boost stage with continuous current</b>. The guide compares it with three other PFC stages in the same place of the same circuit, and then builds both control loops, the soft start and the trips.</p></div>
{tab(["Question", "Answer of this guide"], [
 ["Input", f"<code>RECT</code> against <code>PGND</code>, humps from 0 to {V(A['V_pk_max'],0)} V"],
 ["Output", f"<code>BUS</code> against <code>PGND</code>, 400 V with {V(rG['pp'])} V ripple peak to peak at full load"],
 ["Power stage", f"Boost, 65 kHz, choke with {P['N_1']} turns and {uH('L_pk')} at the crest current"],
 ["Highest choke current", f"{V(rA['i_top'])} A at 85 V and full load; the trip is at {P['I_trip']} A"],
 ["Power factor and THD", f"{V(rA['PF'],4)} and {V(rA['THD'])} % at 85 V, {V(rB['PF'],4)} and {V(rB['THD'])} % at 230 V"],
 ["Heat at 85 V", f"MOSFET {V(rA['P_Q'])} W, diode {V(rA['P_D'])} W, choke copper {V(rA['P_Cu'])} W"],
 ["Current loop", f"crossover {V(rf['fc']/1e3,2)} kHz, phase margin {V(rf['PM'],0)}°, gain margin {V(rf['GM'])} dB, measured in the switched model"],
 ["Voltage loop", f"crossover {V(P['f_cv'])} Hz; a step from 10 % to 100 % load makes a dip of {V(rG['dip'],0)} V"],
 ["Stuck gate at 26 A", f"the gate is off after {V(1e9*rh['t_d'],0)} ns, the current stops at {V(rh['i_max'])} A"],
 ["Upgrade: totem pole", f"{V(rE['loss'])} W conduction loss instead of {V(rA['P_cond'])} W"],
 ["Proof", f"Simscape model <code>T03_PFC_Stage.slx</code>, 8 tests, {NCHK} of {NCHK} checks passed"],
 ["Every block as an equation", "Annex A, with one MATLAB function for each module, compared with the model at every step"]], "k")}
<div class="box warn"><p><b>Danger.</b> The bus has 400 V direct voltage and stores {V(E_bus,0)} J in C_BUS. Direct current does not let go of your hand like alternating current does, and the capacitor stays charged after you pull the plug. <code>PGND</code> is live. Use the simulation freely; before any hardware test you need an isolation transformer, a differential probe, a discharge resistor and an experienced person beside you.</p></div>
<div class="box ask"><p><b>Two values differ from the parameter register.</b> The calculation of this topic showed that two older values do not work well.
<b>Current loop:</b> 3 kHz instead of 4 kHz, because at 4 kHz the gain margin is only {V(P['GM_4k'])} dB and the target is 10 dB (section 5.6).
<b>Soft start:</b> {V(1e3*P['t_ramp'],0)} ms instead of 60 ms, because 60 ms would need {V(P['P_ramp60'],0)} W for the capacitor alone and the limit is {A['P_lim']} W (section 5.8). The register itself is not changed.</p>
<p><b>Assumed values.</b> The body diodes, the MOSFETs of the totem pole and the resistance of L3 are typical values, not data of a chosen part. They are marked "assumed" in <code>init_PFC_Stage.m</code>.</p></div>

<h2 class="new">1. System-level flowchart</h2>
<h3>1.1 Where topic 3 sits in the complete power supply</h3>
""" + fig(flow_T01.f11(A, {**D, "C_in": F["C_in"]}, Sp, 3).svg(), "The complete supply, 13 topics with their main values. The thick frame is the topic of this guide.") + """
<p>Topic 3 is the first stage with a processor and the first stage that switches at high frequency. Everything behind it lives from its 400 V: the isolated converter, the inverter, and the charger.</p>
<h3>1.2 Inside topic 3</h3>
<p>The eight numbers in square brackets are the names used in the circuits of section 3 and in the subsystems of section 4.</p>
""" + fig(flow.f32(P, A, r).svg(), "Inside topic 3. Four power stages fit between the same terminals; one controller serves them all. <code>Pfc.mode</code> closes the link of one stage.") + """
<h3>1.3 Which PFC stage for which job</h3>
""" + fig(flow.f33(P, A, F).svg(), "Decisions from top to bottom. This supply ends at the boost stage with continuous current.") + """
<h3>1.4 One switching cycle, step by step</h3>
""" + fig(flow.f34(P, A).svg(), "What the controller does 65 000 times per second. The two comparators at the right work without the processor.") + """
<h3>1.5 Start, run, pause, trip</h3>
""" + fig(flow.f35(P, A, D, r).svg(), "The life of [N8]. A pause ends by itself. A trip stays until the supply is switched off.")

# ---------------------------------------------------------------- section 2
body += f"""
<h2 class="new">2. Sub-topic details</h2>
<h3>2.0 Why this stage is needed</h3>
{tab(["Direction", "Without topic 3", "With topic 3"], [
 ["Mains", "Short pulses of 35 A, power factor 0.6, harmonics above the limit", f"A sine of {V(A['I_pk'],0)} A at 85 V, power factor {V(rA['PF'],3)}"],
 ["Bus", "The voltage follows the mains, 120 V to 375 V", "400 V at every mains voltage"],
 ["Topic 5", "Would need an input range of 1 to 3", "One input voltage: smaller and better"]])}
<p>The boost stage can only lift a voltage. So the bus must be higher than the highest crest of the mains, {V(A['V_pk_max'],0)} V. This is why 400 V is chosen.</p>
<h3>2.1 [N1] Boost stage in continuous conduction</h3>
{io("<code>RECT</code>, <code>PGND</code>, <code>pwm</code>, <code>GATE_EN</code>", "Think of a water hammer. <b>Q1</b> closes, and the current in the choke <b>L1</b> grows. Q1 opens, but the current in a choke cannot stop at once. It pushes through the diode <b>D5</b> into the bus, even though the bus is higher than the input. <b>D6</b> goes around everything and fills the bus once, at the start.", "<code>BUS</code>, 400 V, and the measured currents <code>i_1</code>, <code>i_Q</code>, <code>i_D</code>")}
<h3>2.2 [N2] Sizing meter for choke, MOSFET and diode</h3>
{io("<code>i_L</code>, <code>i_Q</code>, <code>i_D</code>", "Collects the squares of the currents and calculates the RMS values, the heat and the junction temperatures. It is the datasheet calculation of section 5.2 as a running circuit.", "<code>T_junction</code>, and the logged losses")}
<h3>2.3 [N3] Critical and discontinuous conduction</h3>
{io("<code>RECT</code>, <code>PGND</code>, <code>g</code>, <code>GATE_EN</code>", "<b>Critical conduction:</b> the next cycle starts exactly when the choke is empty. The diode is then without current, so it has no recovery loss. The price is a peak current of twice the average, and a frequency that changes all the time. <b>Discontinuous conduction</b> means that the current even rests for a while. The boost stage [N1] does this by itself at light load.", "<code>BUS</code>, <code>i_3</code>")}
<h3>2.4 [N4] Two interleaved phases</h3>
{io("<code>RECT</code>, <code>PGND</code>, <code>d</code>, <code>GATE_EN</code>", "Two people carry a load, and they step alternately. Each phase takes half of the current. Phase B switches half a cycle later, so the ripple of one phase falls while the other one rises. The sum is much smoother. A small balance loop keeps both currents equal.", "<code>BUS</code>, <code>i_A</code>, <code>i_B</code>")}
<h3>2.5 [N5] Totem pole, a PFC without a bridge</h3>
{io("<code>L</code>, <code>N</code> from topic 1, <code>d</code>, <code>GATE_EN</code>", "Four MOSFETs do the work of six parts. <b>Q53</b> and <b>Q54</b> switch only with the mains, 100 times per second, and replace the bridge. <b>Q51</b> and <b>Q52</b> switch at 65 kHz. One of them charges the choke, the other one works as the diode. In the next half cycle they change their jobs.", "<code>BUS</code>, <code>i_5</code>, and <code>v_5</code>, the size of the mains voltage")}
<h3>2.6 [N6] Current loop</h3>
{io("<code>v_in</code>, <code>i_L</code>, <code>v_bus</code>, <code>g</code>, <code>GATE_EN</code>", "The wanted current is a small copy of the mains voltage: <code>i_ref = g · v_in</code>. The loop compares it with the real current once per switching cycle and corrects the duty cycle. It is fast, because it must follow the 100 Hz humps.", "<code>d</code>, <code>pwm</code>")}
<h3>2.7 [N7] Voltage loop and mains feedforward</h3>
{io("<code>V_ref</code>, <code>v_bus</code>, <code>V_RMS</code>, <code>RUN</code>", "It decides how much power is needed to hold 400 V, and turns the power into the size of the current: <code>g = P / V_RMS²</code>. It must be slow. If it tried to remove the 100 Hz ripple of the bus, it would destroy the sine of the mains current.", "<code>g</code>, <code>P_cmd</code>")}
<h3>2.8 [N8] Start-up and protection</h3>
{io("<code>PFC_EN</code> from topic 1, all currents, <code>BUS</code>", f"Lifts the set point slowly from the present bus voltage to 400 V. Two comparators stop all gates at {P['I_trip']} A or {P['V_ovp']} V and remember it. Below the trip there is a soft limit: above {P['V_soft']} V the gates only pause.", "<code>GATE_EN</code>, <code>RUN</code>, <code>V_ref</code>, <code>TRIP</code>")}
"""

# ---------------------------------------------------------------- section 3
cir.check()                                             # connections of the drawings = connections of the model
G = {n: getattr(cir, n)().svg() for n in ("c31", "c31b", "c32", "c33", "c34", "c35", "c36", "c37", "c38", "c39")}
for n, k, m, s in (("c31", "L_0", 1e6, "435 µH"), ("c31", "L_pk", 1e6, "384 µH"), ("c31", "R_on", 1e3, "70 mΩ"), ("c31", "V_gate", 1, "12 V"), ("c32", "T_hs", 1, "80 °C"), ("c33", "L_3", 1e6, "150 µH"), ("c33", "I_z", 1, "0.05 A"), ("c34", "L_4", 1e6, "768 µH"), ("c35", "L_5", 1e6, "384 µH"), ("c35", "V_z5", 1, "5 V"),
                   ("c36", "d_int", 1, "0.3"), ("c36", "d_max", 1, "0.97"), ("c37", "Ts_v", 1e6, "154 µs"), ("c37", "V_fix", 1, "230 V"), ("c37", "V_rlo", 1, "40 to"), ("c37", "V_rhi", 1, "400 V"), ("c38", "V_ovp", 1, "430 V"), ("c38", "I_trip", 1, "26 A"), ("c38", "t_trip", 1e9, "500 ns"), ("c38", "V_soft", 1, "415 /"), ("c38", "V_soft_ok", 1, "405 V"), ("c38", "S_ref", 1e-3, "2.8 V/ms")):
    assert s in G[n] and abs(P[k] * m / float(s.split()[0]) - 1) < 6e-3, (n, k, P[k], s)
assert "154 ns" in G["c35"] and abs(P["n_dead"] * h * 1e9 - 154) < .5 and "820 µF" in G["c39"] and abs(D["C_bus"] * 1e6 - 820) < .1 and "1042 W" in G["c39"] and abs(Sp["P_bus"] - 1042) < 1
body += """
<h2 class="new">3. Sub-topic circuits, linked to the complete supply</h2>
<p>Symbols after IEEE Std 315 (parts) and IEEE Std 91 (logic). The left terminals of each circuit are the right terminals of the one before. Orange arrows show the current.</p>
""" + fig(cir.c30().svg(), "Key to the symbols.").replace("<figure>", "<figure class=key>") + """
<p><b>Wire colours:</b> <span style="color:#8a4b14"><b>brown</b></span> line L, <span style="color:#1f5fae"><b>blue</b></span> neutral N, <span style="color:#c05a00"><b>orange</b></span> rectified voltage, <span style="color:#3f4a57"><b>grey</b></span> PGND, <span style="color:#b3261e"><b>red</b></span> 400 V bus, <span style="color:#0b7a75"><b>blue-green</b></span> signals.</p>
<p><b>Links J11 to J52.</b> In hardware you build one power stage only. In the model all of them exist, and links connect one at a time.</p>
<h3>3.1 [N1] Boost stage in continuous conduction</h3>
""" + fig(G["c31"], "[N1] Mode 1, the stage of this supply. The OR gate at the bottom is for a test: it can hold the PWM at 1, like a broken controller.") + \
    fig(G["c31b"], "[N1] Mode 5, the same stage averaged over one switching cycle. Q1 and D5 become a voltage source, a current source and one part with their common voltage drop. A run of 0.5 s then needs seconds instead of an hour.") + "<h3>3.2 [N2] Sizing meter</h3>" + \
    fig(G["c32"], "[N2] Squares, sums and mean values; then heat; then temperature.") + "<h3>3.3 [N3] Critical conduction</h3>" + \
    fig(G["c33"], "[N3] No clock at all. The timer ends the on-time, the empty choke starts the next one.") + "<h3>3.4 [N4] Two interleaved phases</h3>" + \
    fig(G["c34"], "[N4] Two equal stages with one input and one output. The triangle of phase B is half a cycle late.") + "<h3>3.5 [N5] Totem pole</h3>" + \
    fig(G["c35"], "[N5] Terminals with the same name are connected. The small circle means \"inverted\". The delays make the dead time: a gate turns on later, but it turns off at once.") + "<h3>3.6 [N6] Current loop</h3>" + \
    fig(G["c36"], "[N6] The lower path is the feedforward. It already gives nearly the right duty cycle, so the PI controller only corrects the rest.") + "<h3>3.7 [N7] Voltage loop and mains feedforward</h3>" + \
    fig(G["c37"], "[N7] Upper row: from the voltage error to the power. Lower row: from the power to the conductance <i>g</i>.") + "<h3>3.8 [N8] Start-up and protection</h3>" + \
    fig(G["c38"], "[N8] Top: measuring and trips. Middle: release of the gates. Bottom: ramp of the set point, and the choice of the input voltage for the totem pole.") + """
<h3 class=wide>3.9 All together, with both neighbours</h3>
""" + fig(G["c39"], "Topic 3 between topic 2 and topics 4 and 5. The three alternatives share the same terminals; the totem pole takes the mains directly from topic 1.", True)

# ---------------------------------------------------------------- section 4
COL = [("#ff9f87", "Red", "Subsystems and sources of high power"), ("#ffcc8c", "Orange", "Parts of the power path: chokes, MOSFETs, diodes, links"), ("#b0d5ff", "Blue", "Voltage and current sensors, sampling, mean values, square roots"),
       ("#bde8b7", "Green", "Control loops and calculation: PI controllers, notch, triangles, products, sums, gains"), ("#ffe97a", "Yellow", "Gate and link drivers"), ("#adf0f0", "Cyan", "PS-Simulink and Simulink-PS converters"), ("#d6dae3", "Grey", "Protection logic, limits, delays, mode constants, Scope, logging")]
snippet = """init_AC_DC_Front_End                                   % topics 1 and 2 first: AcIn, Grid, Fe, Down

Pfc.mode   = 1;                                        % 1 boost, 2 critical, 3 two phases, 4 totem pole, 5 boost averaged
Pfc.D_pk   = 1 - AcIn.V_pk_min/Vo;                     % [N1] duty cycle at the crest of 85 V
Pfc.dI_pk  = AcIn.V_pk_min*Pfc.D_pk/(Pfc.L_pk*fs);     %      A, ripple of the choke current
Pfc.k_sw = 0.5*Vo*(Pfc.t_r + Pfc.t_f)*fs;              % [N2] W per A, switching loss
Pfc.t_on3 = 2*Pfc.L_3*Pfc.P_3/Specs.Vac_min^2;         % [N3] s, on-time
Pfc.L_4  = 2*Pfc.L_pk;                                 % [N4] H, each phase
Pfc.V_z5 = 5;                                          % [N5] V, all gates off around the zero crossing
Pfc.f_ci = 3000;                                       % [N6] Hz, crossover of the current loop
Pfc.Kp_i = 2*pi*Pfc.f_ci*Pfc.L_pk/Vo/sqrt(1 + 0.1^2);  %      1/A
Pfc.Ki_i = Pfc.Kp_i*2*pi*Pfc.f_ci/10;                  %      1/(A s)
Pfc.Kp_v = Ctrl.Kp;   Pfc.Ki_v = Ctrl.Ki;              % [N7] W/V, W/(V s)
Pfc.t_ramp = 0.100;                                    % [N8] s, soft start from 120 V to 400 V
Pfc.V_ovp  = Specs.V_ovp;                              %      V, trip
SimCtrl.N_sim  = 200;                                  % solver steps in one switching cycle"""
flat = re.sub(r"\s+", "", (PRJ / "02_Simulations_and_Calculations/Specs_and_Calcs/init_PFC_Stage.m").read_text(encoding="utf-8"))
for q in re.findall(r"(?:Pfc|SimCtrl)\.\w+\s*=\s*[^;]+;", snippet): assert re.sub(r"\s+", "", q) in flat, q
d2 = "02_Simulations_and_Calculations/"
mod = lambda n, m, cap, wide=False: fig(pic(n), cap, wide) + masktab(m) + blk.step(m)
body += f"""
<h2 class="new">4. Simulink and Simscape module, with the colour standard</h2>
<p>The model is <code>Models/T03_PFC_Stage.slx</code>. The script <code>build_T03_PFC_Stage.m</code> builds it from nothing. It copies the finished topics 1 and 2 as the upstream stages, so the PFC is tested behind the real fuse, filter, relay and bridge.</p>
<h3>4.1 Run it</h3>
<pre>openProject("PowerSupply.prj")         % sets the paths
init_PFC_Stage                         % calculates every value, topics 1 and 2 included
open_system("T03_PFC_Stage")           % look at the model
Pfc.mode = 5;  SimCtrl.N_sim = 2;      % averaged stage: a complete start in less than a minute
[SimCtrl, Pfc] = pfc_steps(SimCtrl, Pfc);  SimCtrl.T_stop = 0.5;
sim("T03_PFC_Stage");                  % open the Scope
test_T03_PFC_Stage                     % all eight tests, about 25 minutes
plot_T03_waveforms                     % the graphs of section 6, in MATLAB windows</pre>
{tab(["File", "Folder in the project"], [["<code>init_PFC_Stage.m</code>, <code>pfc_steps.m</code>", f"<code>{d2}Specs_and_Calcs</code>"], ["<code>build_T03_PFC_Stage.m</code>, <code>model_kit.m</code>", f"<code>{d2}Build_Scripts</code>"], ["<code>T03_PFC_Stage.slx</code>", f"<code>{d2}Models</code>"], ["<code>test_T03_PFC_Stage.m</code>, <code>plot_T03_waveforms.m</code>", f"<code>{d2}Verification</code>"], ["<code>T03_results.json</code>, <code>T03_waves</code>, <code>T03_figures</code>", f"<code>{d2}Results_and_Reports</code>"]], "k")}
<h3>4.2 Colours</h3>
<table class="col"><thead><tr><th>Colour</th><th>Use</th></tr></thead><tbody>{"".join(f'<tr><td style="background:{c}">{n}</td><td>{u}</td></tr>' for c, n, u in COL)}</tbody></table>
<h3 class=wide>4.3 Top level: grid, topics 1 and 2, topic 3, next topics</h3>
""" + fig(pic("top"), "Top level. Blue lines are electrical wires, black lines are signals. Signals with the same name in the small tags are connected.", True) + "<h3 class=wide>4.4 Inside topic 3</h3>" + fig(pic("t03"), "The eight subsystems with the same terminal names as in section 3.", True) + tab(["Port of T03_PFC_Stage", "Kind", "Comes from or goes to"], [
    ["<code>RECT</code>, <code>PGND</code>", "electrical, left", "<code>T02_AC_DC_Front_End</code>: RECT, PGND"],
    ["<code>L</code>, <code>N</code>", "electrical, left", "<code>T01_AC_Mains_Input</code>: L_OUT, N_OUT. Only the totem pole uses them"],
    ["<code>BUS</code>", "electrical, right", "<code>DOWN_T04_Bus_T05_LLC</code>: BUS"],
    ["<code>v_rect</code>", "Inport 1", "<code>T02_AC_DC_Front_End</code>"], ["<code>PFC_EN</code>, <code>V_RMS</code>", "Inport 2, 3", "<code>T01_AC_Mains_Input</code>"],
    ["<code>v_bus</code>, <code>i_L</code>, <code>d</code>, <code>V_ref</code>, <code>P_cmd</code>", "Outport 1 to 5", "Scope and logging, <code>v_bus</code> also for topic 4"],
    ["<code>TRIP</code>", "Outport 6", "<code>DOWN_T04_Bus_T05_LLC</code>: stops the converter"], ["<code>GATE_EN</code>, <code>T_junction</code>", "Outport 7, 8", "logging"]], "k") + \
    tab(["Node", "Sub-topic", "Subsystem in the model"], [[f"[N{k}]", f"2.{k} {a}", f"<code>{b}</code>"] for k, (a, b) in enumerate((("Boost stage in continuous conduction", "N1_Boost_CCM"), ("Choke, MOSFET and diode sizing", "N2_Sizing_Meter"), ("Critical and discontinuous conduction", "N3_Critical_Conduction"), ("Interleaved PFC", "N4_Interleaved"), ("Totem-pole PFC", "N5_Totem_Pole"), ("Current loop", "N6_Current_Loop"), ("Voltage loop and feedforward", "N7_Voltage_Loop"), ("Start-up and protection", "N8_Startup_Protection")), 1)], "k") + \
    """<h3>4.5 The masks: one table of values for each module</h3>
<p>Each subsystem has a mask that holds all its values. The blocks inside use only the names of the mask. The chain is always the same:</p>
<pre>Pfc.R_on = 0.0704   →   mask of N1, field R_on = Pfc.R_on   →   block Q1, On-resistance = R_on</pre>
<table class="k"><tbody><tr><td>See the values</td><td>Double-click the subsystem.</td></tr><tr><td>Look inside</td><td>Click the small arrow at the lower left corner of the block, or press Ctrl+U.</td></tr>
<tr><td>See or edit the mask</td><td>Right-click → <b>Mask</b> → <b>Edit Mask</b>, or press Ctrl+M. The columns Type, Prompt and Name are the same as in the tables below.</td></tr>
<tr><td>Change a value</td><td>Change it in <code>init_PFC_Stage.m</code> and run the script. Mask, block and calculation then stay equal.</td></tr></tbody></table>
<p><b>Two tables and the numbered steps for every module.</b> The first table is the mask. The second, <b>Build</b>, has one line for each field you fill: where the block is in the Library Browser, what to write, the number, and how this number is made. Below them comes the <b>calculation, step by step</b>: one step for each block, in the order of the circuit.</p>
<ul><li><b>Why:</b> the reason for the block, and what would go wrong without it.</li><li><b>How:</b> where it is connected and what it does with its inputs.</li><li><b>Calculation:</b> first how the value of the part was found. Then the rule of the block at one moment: with names, with real numbers, and the result. The sign ✓ with "model" shows the number that the simulation gives at the same moment.</li></ul>
<p>Where the logic changes within a cycle, a table shows several moments.</p>
<p>Most checks use the crest of the mains at 85 V, 25 ms after the start, in the middle of the on-time of Q1. A slope is taken from the model: the value a little later minus the value a little earlier, divided by the time between. Inside a masked module write the short name, for example <code>R_on</code>; in a new model without a mask write <code>Pfc.R_on</code>.</p>
<h3>4.6 The power stages, [N1] to [N5]</h3>""" + \
    mod("n1", "N1_Boost_CCM", "[N1] Top: the switched stage with Nonlinear Inductor, MOSFET and Diode blocks. Middle: the averaged stage. Bottom: gate logic and measured signals.") + \
    mod("n2", "N2_Sizing_Meter", "[N2] Only calculation. The five integrators collect, the gains turn currents into heat, and the sums at the right give the temperatures.") + \
    mod("n3", "N3_Critical_Conduction", "[N3] Power stage at the top; timer, comparator and start logic at the bottom.") + \
    mod("n4", "N4_Interleaved", "[N4] Two equal stages. The balance loop is in the middle.") + \
    mod("n5", "N5_Totem_Pole", "[N5] Four MOSFET blocks and a link in each mains wire. Bottom: the sign of the mains chooses who switches.") + \
    "<h3 class=wide>4.7 The controller, [N6] to [N8]</h3>" + \
    fig(pic("n6"), "[N6] From left to right: samples, error, PI controller with feedforward, test signal, limit, one cycle of delay, PWM.", True) + masktab("N6_Current_Loop") + blk.step("N6_Current_Loop") + \
    mod("n7", "N7_Voltage_Loop", "[N7] Top: voltage error, notch, PI controller, power limit. Bottom: the RMS value of the mains.") + \
    "<h3 class=wide>4.8 Start-up and protection</h3>" + fig(pic("n8"), "[N8] Top: total current and bus voltage. Middle: trips and latch. Bottom: release and soft start.", True) + masktab("N8_Startup_Protection") + blk.step("N8_Startup_Protection") + \
    "<h3>4.9 The neighbours</h3>" + mod("down", "DOWN_T04_Bus_T05_LLC", "Downstream block, a stand-in for topics 4 and 5: the bus capacitor, and a converter that always takes the same power.") + \
    "<p>The upstream blocks <code>UP_Utility_Grid</code>, <code>T01_AC_Mains_Input</code> and <code>T02_AC_DC_Front_End</code> are those of topics 1 and 2. Their masks are in the guides of these topics.</p>" + \
    tab(["Setting", "Value", "Why"], [
        ["Model solver", f"<code>ode1</code>, fixed step <code>SimCtrl.Ts_sim</code> = {V(1e9*h,2)} ns", f"{C_['N_sim']} steps in one switching cycle, so the duty cycle has steps of 0.5 %"],
        ["Solver Configuration", "local solver, Backward Euler, the same step", "one step for circuit and logic: no gate edge is lost"],
        ["Controller sample time", f"<code>SimCtrl.Ts_ctrl</code> = {us(Ts)}", "one switching cycle, 65 kHz"],
        ["Voltage loop", f"<code>Pfc.Ts_v</code> = {us(P['Ts_v'],1)}", "every tenth switching cycle"],
        ["Averaged stage, mode 5", "<code>SimCtrl.N_sim = 2</code>", "no switching, so two steps are enough. The loop measurement needs 20"]]) + \
    "<h3>4.10 Initialisation script</h3><p>The most important lines of <code>Specs_and_Calcs/init_PFC_Stage.m</code>. The file holds all values, each with unit and origin.</p>" + f"<pre>{escape(snippet)}</pre>"

NBLK = bk.complete()                                                      # every block of the nine modules has a step or a line in a table

# ---------------------------------------------------------------- section 5
m_ = Vpk / Vo; D = P["D_pk"]; Ipk = A["I_pk"]; N1 = P["N_1"]; Ae = 360e-6; fs = C_["f_sw"]
Hx = lambda i: N1 * i / B_["le"] / 79.577; sh = lambda i: .01 / (.01 + B_["mu_b"] * Hx(i)**B_["mu_c"]); assert abs(P["L_0"] * sh(Ipk) / P["L_pk"] - 1) < 1e-6
Iq0, Id0 = Ipk * math.sqrt(.5 - m_ * 4 / (3 * math.pi)), Ipk * math.sqrt(m_ * 4 / (3 * math.pi)); assert abs(Iq0 / P["I_Q"] - 1) < 4e-3 and abs(Id0 / P["I_D"] - 1) < 4e-3 and abs(Ipk * m_ / 2 / P["I_Dav"] - 1) < 1e-3
Lm = lambda B, i: B * N1 * Ae / i; wc = 2 * math.pi * P["f_ci"]; wv = 2 * math.pi * P["f_cv"]; wn = math.sqrt(P["Ki_v"] / P["CV"]); zeta = P["Kp_v"] / (2 * math.sqrt(P["Ki_v"] * P["CV"])); assert .95 < zeta < 1
at_ = lambda x: math.degrees(math.atan(x)); g85, g265 = A["P_in"] / 85**2, A["P_in"] / 265**2
body += f"""
<h2 class="new">5. Step-by-step calculations, synced to the model</h2>
<h3>5.0 Design specifications</h3>
{tab(["Quantity", "Symbol", "Value", "Origin"], [
 ["Mains voltage", S("V", "in"), "85 to 265 V RMS, 50 Hz", "spec"], ["Lowest crest", S("V", "pk,min"), f"{V(Vpk)} V", "topic 1"], ["Bus voltage", S("V", "bus"), "400 V", "spec"], ["Bus power", S("P", "bus"), f"{V(Sp['P_bus'],1)} W", "spec"],
 ["Mains power at 85 V", S("P", "in"), f"{V(A['P_in'],0)} W", "topic 1"], ["Crest of the mains current at 85 V", S("I", "pk"), f"{V(Ipk,2)} A", "topic 1"], ["Switching frequency", S("f", "s"), "65 kHz", "spec"],
 ["Bus capacitor", S("C", "bus"), f"{V(1e6*B_['C'],0)} µF, {V(1e3*B_['ESR'],0)} mΩ", "register"], ["Power factor, THD", "", f"above {Sp['PF_min']}, below {Sp['THD_max']} %", "spec"],
 ["Phase margin, gain margin", "PM, GM", f"above {Sp['PM_min']}°, above {Sp['GM_min']} dB", "spec"], ["Trips", "", f"{P['I_trip']} A, {P['V_ovp']} V", "spec"], ["Highest heatsink temperature", S("T", "hs"), f"{P['T_hs']} °C", "choice"]], "k")}
<p>The lowest mains voltage is the hard case, because the current is highest there. All power parts are designed at 85 V. "Register" means the parameter register of the project <code>Hybrid_Bench_Power_Supply_1kW</code>.</p>

<h3>5.1 [N1] Boost stage: duty cycle, ripple, highest current</h3>
<p>Over one switching cycle the voltage across a choke must be zero on average. While Q1 is on, the choke sees <i>v</i>. While Q1 is off, it sees <i>v</i> − 400 V. This gives the duty cycle:</p>
{calc(("<i>D</i> at the crest", f"1 − {S('V','pk,min')} / {S('V','bus')}", f"1 − {V(Vpk)} / 400", V(D, 3)), ("On-time", f"<i>D</i> / {S('f','s')}", f"{V(D,3)} / 65 kHz", us(D/fs)), ("Off-time", f"(1 − <i>D</i>) / {S('f','s')}", f"{V(1-D,3)} / 65 kHz", us((1-D)/fs)))}
<p><b>The choke.</b> {N1} turns on the core 58617A2. The number {S('A','L')} of the core says how much inductance one turn makes. With current the powder core gets "tired": the inductance falls. Its datasheet curve gives the share that is left at the field strength <i>H</i> (in oersted).</p>
{calc((S("L", "0"), f"{S('A','L')} · {S('N','1')}²", f"{V(1e9*B_['AL'],0)} nH · {N1}²", uH("L_0")), (S("H", "pk"), f"{S('N','1')} · {S('I','pk')} / ({S('l','e')} · 79.58)", f"{N1} · {V(Ipk,2)} / (0.144 · 79.58)", f"{V(Hx(Ipk))} Oe"),
      ("Share left", "0.01 / (0.01 + 6.413·10<sup>−8</sup> · <i>H</i><sup>2.291</sup>)", f"0.01 / (0.01 + 6.413·10<sup>−8</sup> · {V(Hx(Ipk))}<sup>2.291</sup>)", V(sh(Ipk), 3)), (S("L", "pk"), f"{S('L','0')} · share", f"{uH('L_0')} · {V(sh(Ipk),3)}", uH("L_pk")))}
<p><b>The ripple.</b> While Q1 is on, the current climbs with the slope <i>v</i> / <i>L</i>.</p>
{calc((f"Δ{S('I','pk')}", f"{S('V','pk,min')} · <i>D</i> / ({S('L','pk')} · {S('f','s')})", f"{V(Vpk)} · {V(D,3)} / ({uH('L_pk')} · 65 kHz)", f"{V(P['dI_pk'],2)} A"), (S("i", "top"), f"{S('I','pk')} + Δ{S('I','pk')} / 2", f"{V(Ipk,2)} + {V(P['dI_pk']/2,2)}", f"{V(P['i_top'],2)} A"),
      ("Largest ripple of all, at <i>D</i> = 0.5", f"{S('V','bus')} / (4 · {S('L','0')} · {S('f','s')})", f"400 / (4 · {uH('L_0')} · 65 kHz)", f"{V(P['dI_max'],2)} A"))}
<p><b>When does the current touch zero?</b> At small power half of the ripple is as large as the current itself. Then pauses begin:</p>
{calc((S("P", "crit"), f"{S('V','pk,min')}² · <i>D</i> / (4 · {S('L','0')} · {S('f','s')})", f"{V(Vpk)}² · {V(D,3)} / (4 · {uH('L_0')} · 65 kHz)", f"{V(P['P_crit'],0)} W"))}
<p>Above {V(P['P_crit'],0)} W the crest is always in continuous conduction. Below this power the pauses of section 5.3 appear.</p>
{mp("Pfc.mode", "Pfc.N_1", "Pfc.i_tab", "Pfc.phi_tab", "Pfc.R_L1", "Pfc.R_on", "Pfc.V_f", "Pfc.R_f", "Pfc.Vf_D6", "Pfc.R_D6", "Pfc.V_gate", "Pfc.V_th", "Pfc.G_off", "Pfc.V_bd", "Pfc.R_bd", ("Pfc.D_pk", "a result: compare with <code>d</code> at the crest in test A"), ("Pfc.i_top", "a result: compare with the highest <code>i_L</code> in test A"))}

<h3>5.2 [N2] Choke, MOSFET and diode: currents, heat, flux</h3>
<p>The mains current is a sine. Q1 takes the share <i>D</i> of it and D5 the share 1 − <i>D</i>. The average over a half cycle of a sine gives the numbers 1/2 and 4/(3π) = 0.424. Short name: <i>m</i> = {S('V','pk,min')} / {S('V','bus')} = {V(m_,3)}.</p>
{calc((S("I", "Q"), f"{S('I','pk')} · √(0.5 − 0.424 · <i>m</i>)", f"{V(Ipk,2)} · √(0.5 − 0.424 · {V(m_,3)})", f"{V(Iq0,1)} A"), (S("I", "D"), f"{S('I','pk')} · √(0.424 · <i>m</i>)", f"{V(Ipk,2)} · √(0.424 · {V(m_,3)})", f"{V(Id0,1)} A"),
      (S("I", "D,avg"), f"{S('I','pk')} · <i>m</i> / 2", f"{V(Ipk,2)} · {V(m_,3)} / 2", f"{V(P['I_Dav'],2)} A"), (S("I", "L,avg"), f"{S('I','pk')} · 2 / π", f"{V(Ipk,2)} · 0.637", f"{V(P['I_Lav'],1)} A"))}
<p>The 65 kHz ripple adds less than 1 %. The script includes it and finds {S('I','L')} = {V(P['I_L'],2)} A, {S('I','Q')} = {V(P['I_Q'],2)} A and {S('I','D')} = {V(P['I_D'],2)} A. These values are used from here on.</p>
<p><b>MOSFET.</b> Three kinds of heat: conducting, switching, and emptying the output capacitances. While Q1 switches, it has current and voltage at the same time, first for {S('t','r')}, then for {S('t','f')}.</p>
{calc((S("R", "on") + ", 100 °C", "40 mΩ · (1 + 1.265 · 75 / 125)", "40 · 1.759", mO(P["R_on"])), (S("P", "cond"), f"{S('R','on')} · {S('I','Q')}²", f"0.0704 · {V(P['I_Q'],2)}²", f"{V(P['P_Qc'],2)} W"),
      (S("t", "r"), f"{S('Q','sw')} · {S('R','g')} / ({S('V','gate')} − {S('V','plateau')})", "44 nC · 5.5 Ω / (12 − 5)", f"{V(1e9*P['t_r'],1)} ns"), (S("t", "f"), f"{S('Q','sw')} · {S('R','off')} / {S('V','plateau')}", "44 nC · 3.0 Ω / 5", f"{V(1e9*P['t_f'],1)} ns"),
      (S("k", "sw"), f"½ · {S('V','bus')} · ({S('t','r')} + {S('t','f')}) · {S('f','s')}", f"200 · {V(1e9*(P['t_r']+P['t_f']),1)} ns · 65 kHz", f"{V(P['k_sw'],3)} W/A"), (S("P", "sw"), f"{S('k','sw')} · {S('I','L,avg')}", f"{V(P['k_sw'],3)} · {V(P['I_Lav'],2)}", f"{V(P['P_Qs'],2)} W"),
      (S("P", "cap"), f"(12.6 µJ + 34 nC · {S('V','bus')} − 5.2 µJ) · {S('f','s')}", "21.0 µJ · 65 kHz", f"{V(P['P_cap'],2)} W"), (S("P", "Q1"), f"{S('P','cond')} + {S('P','sw')} + {S('P','cap')}", f"{V(P['P_Qc'],2)} + {V(P['P_Qs'],2)} + {V(P['P_cap'],2)}", f"{V(P['P_Q'],2)} W"),
      (S("T", "Q1"), f"{S('T','hs')} + {S('R','th')} · {S('P','Q1')}", f"80 + {P['R_thQ']:.2f} · {V(P['P_Q'],2)}", f"{V(P['T_Q'],0)} °C"))}
<p>100 °C was assumed for {S('R','on')}, and {V(P['T_Q'],0)} °C is the result. So the assumption was right. If they differ, repeat with the new temperature.</p>
<p><b>Diode.</b> A SiC diode has no recovery charge. That is why it is worth its price in this stage.</p>
{calc((S("P", "D5"), f"{S('V','f')} · {S('I','D,avg')} + {S('R','f')} · {S('I','D')}²", f"0.98 · {V(P['I_Dav'],2)} + 0.045 · {V(P['I_D'],2)}²", f"{V(P['P_D'],2)} W"), (S("T", "D5"), f"{S('T','hs')} + {S('R','th')} · {S('P','D5')}", f"80 + {P['R_thD']:.2f} · {V(P['P_D'],2)}", f"{V(P['T_D'],0)} °C"))}
<p><b>Choke.</b> The wire is 1.8 mm thick and {V(N1*.0894,2)} m long.</p>
{calc((S("R", "L1") + ", 100 °C", f"ρ · 1.314 · <i>l</i> / <i>A</i>", f"1.724·10<sup>−8</sup> · 1.314 · {V(N1*.0894,2)} / 2.545 mm²", mO(P["R_L1"])), (S("P", "Cu"), f"{S('R','L1')} · {S('I','L')}²", f"0.0382 · {V(P['I_L'],2)}²", f"{V(P['P_Cu'],2)} W"), ("<i>J</i>", f"{S('I','rms')} / <i>A</i>", f"{V(A['I_rms'],2)} / 2.545", f"{V(P['J'],1)} A/mm²"),
      (S("B", "pk"), f"{S('L','mean')} · {S('i','top')} / ({S('N','1')} · {S('A','e')})", f"{V(1e6*Lm(P['B_pk'],P['i_top']),0)} µH · {V(P['i_top'],2)} / ({N1} · 360 mm²)", f"{V(P['B_pk'],2)} T"), (S("B", "trip"), f"the same at {P['I_trip']} A", f"{V(1e6*Lm(P['B_trip'],P['I_trip']),0)} µH · 26 / ({N1} · 360 mm²)", f"{V(P['B_trip'],2)} T"))}
<p>{S('L','mean')} is the average inductance between zero and this current. The powder material saturates at 1.5 T. At the trip only {V(100*P['B_trip']/1.5,0)} % of this is used, so the choke never becomes a short circuit.</p>
{mp("Pfc.k_sw", "Pfc.P_cap", "Pfc.R_thQ", "Pfc.R_thD", "Pfc.T_hs", "Pfc.B_tab", "Pfc.t_m", "Pfc.T_min", ("Pfc.P_Q", "a result: compare with <code>P_Q1</code> in test A"), ("Pfc.T_Q", "a result: compare with <code>T_junction</code> in test A"))}
<p>For long runs mode 5 needs Q1 and D5 as one part. Its drop and resistance make the same heat as both together:</p>
{calc((S("V", "avg"), f"{S('V','f')} · {S('I','D,avg')} / {S('I','L,avg')}", f"0.98 · {V(P['I_Dav'],2)} / {V(P['I_Lav'],2)}", f"{V(P['V_avg'],3)} V"), (S("R", "avg"), f"({S('R','on')} · {S('I','Q')}² + {S('R','f')} · {S('I','D')}²) / {S('I','L')}²", f"({V(P['P_Qc'],2)} + {V(P['R_f']*P['I_D']**2,2)}) / {V(P['I_L']**2,1)}", mO(P["R_avg"])))}
{mp("Pfc.V_avg", "Pfc.R_avg", "Pfc.R_link", "Pfc.G_link")}

<h3>5.3 [N3] Critical and discontinuous conduction</h3>
<p>Here the current starts at zero in every cycle. So its peak is twice its average. And if the on-time stays the same, the peak follows the mains voltage by itself. A sine without any current loop!</p>
{calc((S("t", "on"), f"2 · {S('L','3')} · <i>P</i> / {S('V','in')}²", f"2 · 150 µH · {P['P_3']} / 85²", us(P["t_on3"])), (S("i", "peak"), f"2 · √2 · <i>P</i> / {S('V','in')}", f"2.828 · {P['P_3']} / 85", f"{V(P['i_pk3'],2)} A"),
      ("<i>f</i> at the crest", f"<i>D</i> / {S('t','on')}", f"{V(D,3)} / {us(P['t_on3'])}", f"{V(P['f_3lo']/1e3)} kHz"), ("<i>f</i> near zero", f"1 / {S('t','on')}", f"1 / {us(P['t_on3'])}", f"{V(P['f_3hi']/1e3)} kHz"))}
<p>At 1100 W the same formula would give a peak of {V(2*math.sqrt(2)*A['P_in']/85,0)} A. That is why critical conduction is a choice for small power only. In the model the on-time is made from the conductance: {S('t','on')} = 2 · {S('L','3')} · <i>g</i>.</p>
{mp("Pfc.L_3", "Pfc.R_L3", "Pfc.K_3", "Pfc.I_z", ("Pfc.i_pk3", "a result: compare with the peaks of <code>i_L</code> in test C"))}
<p><b>Pauses in the boost stage [N1].</b> The second part of test C runs the normal boost stage with {V(P['P_dcm'],0)} W. The formula <i>D</i> = 1 − <i>v</i> / 400 is wrong now. With the average current {V(rc['I'],3)} A and <i>v</i> = {V(y('C3',3),0)} V at the crest:</p>
{calc(("<i>D</i>", f"√(2 · {S('L','0')} · {S('f','s')} · <i>I</i> · (400 − <i>v</i>) / (<i>v</i> · 400))", f"√(2 · {uH('L_0')} · 65 kHz · {V(rc['I'],3)} · {V(400-y('C3',3),0)} / ({V(y('C3',3),0)} · 400))", V(rc["D"], 3)), ("Pause", "1 − <i>D</i> · 400 / (400 − <i>v</i>)", f"1 − {V(rc['D'],3)} · 400 / {V(400-y('C3',3),0)}", f"{V(100*rc['idle_hand'],0)} % of the cycle"))}

<h3>5.4 [N4] Two phases: ripple cancellation and current sharing</h3>
<p>Each phase carries half of the current, so it may have twice the inductance. The stored energy is the same: 2 · ½ · 2<i>L</i> · (<i>I</i>/2)² = ½ · <i>L</i> · <i>I</i>². So the two small chokes together are about as large as the big one.</p>
{calc((f"Δ{S('I','A')}", f"{S('V','pk,min')} · <i>D</i> / ({S('L','4')} · {S('f','s')})", f"{V(Vpk)} · {V(D,3)} / ({uH('L_4')} · 65 kHz)", f"{V(P['dI_4'],2)} A"), ("Factor of the sum", "(2<i>D</i> − 1) / <i>D</i>", f"(2 · {V(D,3)} − 1) / {V(D,3)}", V(P["K_c"], 3)), (f"Δ{S('I','sum')}", f"factor · Δ{S('I','A')}", f"{V(P['K_c'],3)} · {V(P['dI_4'],2)}", f"{V(P['dI_4s'],2)} A"))}
<p>At <i>D</i> = 0.5 the factor is zero: both ripples cancel completely. Below 0.5 the factor is (1 − 2<i>D</i>) / (1 − <i>D</i>). The sum has {V(100*P['dI_4s']/P['dI_pk'],0)} % of the ripple of the single stage, at twice the frequency. The EMI filter of topic 1 can become smaller.</p>
<p><b>Sharing.</b> Phase B has 20 % more resistance on purpose. A small loop compares both currents and moves a little duty cycle from one phase to the other:</p>
{calc((S("K", "bal"), f"2π · {S('f','bal')} · {S('L','4')} / (2 · {S('V','bus')})", f"6.283 · {P['f_bal']} · {uH('L_4')} / 800", f"{V(1e3*P['K_bal'],2)}·10<sup>−3</sup> per A"))}
{mp("Pfc.L_4", "Pfc.R_4A", "Pfc.R_4B", "Pfc.K_bal", "Pfc.tri_B", ("Pfc.dI_4s", "a result: compare with the ripple of <code>i_L</code> in test D"))}

<h3>5.5 [N5] Totem pole: conduction loss against the bridge</h3>
<p>In every moment the current flows through one fast and one slow MOSFET. No diode is in the path. The hot resistances are assumed: 40 mΩ · 1.4 and 20 mΩ · 1.45.</p>
{calc(("Boost: bridge + Q1 + D5", f"{S('P','bridge')} + {S('P','cond')} + {S('P','D5')}", f"{V(F['P_br'],2)} + {V(P['P_Qc'],2)} + {V(P['P_D'],2)}", f"{V(P['P_cond1'],1)} W"), ("Totem pole", f"({S('R','fast')} + {S('R','slow')}) · {S('I','L')}²", f"({V(1e3*P['R_hf'],0)} + {V(1e3*P['R_lf'],0)}) mΩ · {V(P['I_L'],2)}²", f"{V(P['P_cond5'],1)} W"), ("Saved", "difference", f"{V(P['P_cond1'],1)} − {V(P['P_cond5'],1)}", f"{V(P['P_cond1']-P['P_cond5'],1)} W"))}
<p>This is {V(100*(P['P_cond1']-P['P_cond5'])/A['P_in'],1)} % of the input power. The fast pair needs SiC or GaN, because the body diode of a normal silicon MOSFET recovers far too slowly at 400 V.</p>
<p>The dead time is {V(1e9*P['t_dead'],0)} ns. The model rounds it to {P['n_dead']} solver steps, {V(1e9*P['n_dead']*h,0)} ns. Around the zero crossing, below {P['V_z5']} V, all gates are off, so the two slow switches never meet.</p>
{mp("Pfc.L_5", "Pfc.R_hf", "Pfc.R_lf", "Pfc.V_z5", "Pfc.n_dead", ("Pfc.P_cond5", "a result: compare with the loss in test E"))}

<h3>5.6 [N6] Current loop: crossover, phase margin, digital delay</h3>
<p>For the loop the power stage is very simple. A change of the duty cycle puts 400 V times this change across the choke, and the choke turns voltage into a ramp of current: <i>i</i> / <i>d</i> = {S('V','bus')} / (2π<i>f</i> · <i>L</i>), with 90° lag.</p>
<p><b>The controller.</b> At the crossover the loop gain must be 1. The corner of the integral part is one tenth of the crossover. This adds the factor √(1 + 0.1²) = 1.005.</p>
{calc((S("K", "p"), f"2π · {S('f','ci')} · {S('L','pk')} / ({S('V','bus')} · 1.005)", f"6.283 · 3000 · {uH('L_pk')} / 402", f"{V(P['Kp_i'],4)} per A"), (S("K", "i"), f"{S('K','p')} · 2π · {S('f','ci')} / 10", f"{V(P['Kp_i'],4)} · 1885", f"{V(P['Ki_i'],1)} per A and s"))}
<p><b>The delay.</b> The controller samples in the middle of the on-time, calculates, and the new value starts one cycle later. The PWM then holds it, half a cycle on average.</p>
{calc((S("T", "d"), f"1.5 / {S('f','s')}", "1.5 / 65 kHz", us(P["T_d"], 1)), ("Phase margin", f"90° − 360° · {S('f','ci')} · {S('T','d')} − arctan 0.1", f"90° − {V(360*P['f_ci']*P['T_d'])}° − 5.7°", f"{V(P['PM_i'],1)}°"))}
<p><b>Gain margin.</b> Search for the frequency where the total lag is 180°. There the delay takes {V(360*P['f_180']*P['T_d'])}° and the integral part {V(at_(P['f_ci']/10/P['f_180']))}°, together 90°:</p>
{calc((S("f", "180"), "lag of 180°", f"360° · <i>f</i> · {us(P['T_d'],1)} + arctan(300 / <i>f</i>) = 90°", f"{V(P['f_180']/1e3,2)} kHz"), ("Gain margin", f"20 · log({S('f','180')} / {S('f','ci')}), plus 0.04 dB", f"20 · log({V(P['f_180']/1e3,2)} / 3) + 0.04", f"{V(P['GM_i'],1)} dB"))}
{tab(["Crossover", "Phase margin, target 50°", "Gain margin, target 10 dB", ""], [["4 kHz, the old register value", f"{V(P['PM_4k'],1)}°", f"<b>{V(P['GM_4k'],1)} dB</b>", "too little"], ["<b>3 kHz, used here</b>", f"{V(P['PM_i'],1)}°", f"{V(P['GM_i'],1)} dB", "both targets are met"]])}
<p><b>The feedforward.</b> The loop would have to produce the large duty cycle 1 − <i>v</i> / 400 by itself and would always come late. So this value is simply calculated and added. The PI controller only corrects the rest, and its sum is limited to ± {P['d_int']}. The duty cycle stops at {P['d_max']}, so that Q1 is always off for a moment.</p>
{mp("Pfc.Kp_i", "Pfc.Ki_i", "Pfc.d_int", "Pfc.d_max", "Pfc.V_lo", "Pfc.V_hi", "Pfc.tri", "Pfc.A_p", "Pfc.f_p", "SimCtrl.Ts_ctrl", "SimCtrl.Ts_sim", ("Pfc.PM_i", "a result: compare with the measured phase margin in test F"), ("Pfc.GM_i", "a result: compare with the measured gain margin in test F"))}

<h3>5.7 [N7] Voltage loop and mains feedforward</h3>
<p><b>The ripple cannot be avoided.</b> The mains gives power in humps, 100 per second. The load takes it evenly. The capacitor must store the difference:</p>
{calc((f"Δ{S('V','bus')}", f"{S('P','bus')} / (2π · 50 Hz · {S('C','bus')} · {S('V','bus')})", f"{V(Sp['P_bus'],0)} / (314 · 820 µF · 400)", f"{V(P['dV_100'],1)} V, peak to peak"))}
<p><b>What if the loop reacts to it?</b> Then the power command swings with 100 Hz, and the mains current gets a third harmonic:</p>
{calc(("Swing of the power", f"{S('K','p')} · Δ{S('V','bus')} / 2", f"{P['Kp_v']} · {V(P['dV_100']/2,2)}", f"± {V(P['P_100'],0)} W"), ("Third harmonic", f"swing / (2 · {S('P','in')})", f"{V(P['P_100'],0)} / (2 · {V(A['P_in'],0)})", f"{V(P['THD_100'],1)} %"))}
<p>This alone would break the limit of {Sp['THD_max']} %. The <b>notch</b> filter removes exactly 100 Hz from the measured error and lets everything else pass.</p>
<p><b>The loop.</b> The capacitor turns power into voltage: {S('C','bus')} · {S('V','bus')} = {V(P['CV'],3)} W for 1 V per second. The gains come from the register. The crossover is where the loop gain is 1:</p>
{calc(("Gain of the PI", f"√({S('K','p')}² + ({S('K','i')} / 2π<i>f</i>)²)", f"√({P['Kp_v']}² + ({P['Ki_v']} / {V(wv,1)})²)", f"{V(math.hypot(P['Kp_v'],P['Ki_v']/wv),2)} W/V"), ("Loop gain at " + V(P["f_cv"]) + " Hz", f"gain / (2π<i>f</i> · {S('C','bus')}{S('V','bus')})", f"{V(math.hypot(P['Kp_v'],P['Ki_v']/wv),2)} / ({V(wv,1)} · {V(P['CV'],3)})", "1.00"),
      ("Phase of PI and capacitor", f"arctan(2π<i>f</i> · {S('K','p')} / {S('K','i')})", f"arctan({V(wv,1)} · {P['Kp_v']} / {P['Ki_v']})", f"{V(at_(wv*P['Kp_v']/P['Ki_v']),1)}°"), ("Phase margin", "minus notch, minus delay", f"{V(at_(wv*P['Kp_v']/P['Ki_v']),1)}° − {V(P['a_n'],1)}° − {V(360*P['f_cv']*1.5*P['Ts_v'],1)}°", f"{V(P['PM_v'],1)}°"))}
<p><b>Load step.</b> From 10 % to 100 % the load jumps by {V(P['dP'],0)} W. The loop is nearly critically damped (damping {V(zeta,2)}), and then the deepest point has a simple formula:</p>
{calc((S("ω", "n"), f"√({S('K','i')} / ({S('C','bus')} · {S('V','bus')}))", f"√({P['Ki_v']} / {V(P['CV'],3)})", f"{V(wn,1)} per s"), ("Dip", f"Δ<i>P</i> / ({S('C','bus')} · {S('V','bus')} · {S('ω','n')} · 2.718)", f"{V(P['dP'],0)} / ({V(P['CV'],3)} · {V(wn,1)} · 2.718)", f"{V(P['dP']/P['CV']/wn/math.e,1)} V"), ("With the exact damping", "init script", "", f"{V(P['dV_step'],1)} V"))}
<p><b>Mains feedforward.</b> The controller asks for a power. The current that belongs to it depends on the mains:</p>
{calc(("<i>g</i> at 85 V", f"<i>P</i> / {S('V','RMS')}²", f"{V(A['P_in'],0)} / 85²", f"{V(g85,3)} A/V"), ("<i>g</i> at 265 V", f"<i>P</i> / {S('V','RMS')}²", f"{V(A['P_in'],0)} / 265²", f"{V(g265,4)} A/V"))}
<p>A factor of {V(g85/g265,1)}. Without the division the voltage loop would have to move by this factor at every change of the mains, and it is slow on purpose. With the division it does not notice the mains at all.</p>
{mp("Pfc.Kp_v", "Pfc.Ki_v", "Pfc.Ts_v", "Pfc.nb", "Pfc.na", "Pfc.P_0", "Pfc.use_ff", "Pfc.V_fix", "Pfc.V_rlo", "Pfc.V_rhi", "AcIn.P_lim", ("Pfc.dV_100", "a result: compare with the ripple of <code>v_bus</code> in test G"), ("Pfc.dV_step", "a result: compare with the dip of <code>v_bus</code> in test G"))}

<h3>5.8 [N8] Soft start and trips</h3>
<p><b>Soft start.</b> The set point starts at the present bus voltage. At 85 V this is {V(Vpk,0)} V. It climbs to 400 V in {V(1e3*P['t_ramp'],0)} ms.</p>
{calc(("Slope", f"({S('V','bus')} − {S('V','pk,min')}) / {S('t','ramp')}", f"(400 − {V(Vpk,1)}) / 0.100", f"{V(P['S_ref'],0)} V/s"), ("Power into the capacitor", f"{S('C','bus')} · {S('V','bus')} · slope", f"{V(P['CV'],3)} · {V(P['S_ref'],0)}", f"{V(P['P_ramp'],0)} W"), ("The same with 60 ms", "", f"{V(P['CV'],3)} · {V((400-Vpk)/.06,0)}", f"<b>{V(P['P_ramp60'],0)} W</b>"),
      ("Shortest possible time", f"{S('C','bus')} · ({S('V','bus')}² − {S('V','pk,min')}²) / (2 · η · {S('P','lim')})", f"820 µF · (400² − {V(Vpk,1)}²) / (2 · {V(K.val['Down']['eta'],3)} · {A['P_lim']})", f"{V(1e3*P['t_up'],0)} ms"))}
<p>With 60 ms the stage would run into its power limit of {A['P_lim']} W. The bus could not follow the set point, and the voltage loop would overshoot at the end. So 100 ms.</p>
<p><b>Current trip.</b> It must be above every normal current and below the limit of the parts.</p>
{calc(("Distance to normal operation", f"{S('I','trip')} / {S('i','top')}", f"26 / {V(P['i_top'],2)}", V(26/P["i_top"], 2)), ("Rise during the delay, 265 V", f"{S('V','pk,max')} · {S('t','trip')} / {S('L','trip')}", f"{V(A['V_pk_max'],0)} · 500 ns / {uH('L_trip')}", f"{V(P['dI_over'],2)} A"))}
<p><b>Voltage trip.</b> If the full load disappears, the stage still pushes its power into the capacitor. With constant power, 430 V would be reached after:</p>
{calc((S("t", "430"), f"{S('C','bus')} · (430² − 400²) / (2 · {S('P','bus')})", f"820 µF · 24 900 / {V(2*Sp['P_bus'],0)}", f"{V(1e3*P['t_430'],1)} ms"))}
<p>A lost load is not a fault. So the gates pause already at {P['V_soft']} V, and run again at {P['V_soft_ok']} V. The latched trip at {P['V_ovp']} V stays for real faults.</p>
{mp("Pfc.S_ref", "Pfc.I_trip", "Pfc.V_ovp", "Pfc.n_trip", "Pfc.V_soft", "Pfc.V_soft_ok", "Pfc.t_stuck", ("Pfc.dI_over", "a result: compare with the highest <code>i_L</code> in test H"))}
<p><b>The neighbour</b>, bus capacitor and converter:</p>
{mp("Down.C_bus", "Down.ESR", "Down.V_bus0", "Down.P_t", "Down.P_w", "Down.V_ld_on", "Down.V_ld_off", "Down.V_bus_lo", "Down.V_bus_hi")}

<h3>5.9 All results against the model</h3>
<p>The eight tests of <code>test_T03_PFC_Stage.m</code>. "Limit" means that the model value must stay on the right side of this number.</p>
{gk.checks()}
"""

# ---------------------------------------------------------------- section 6
Dn = K.val["Down"]
body += f"""
<h2 class="new">6. Waveforms, step by step</h2>
<p>All graphs are drawn by MATLAB from the results of the eight tests. Run <code>plot_T03_waveforms</code> to open them as MATLAB windows, where you can zoom. A black circle with a number is a measured point; the table below the graph explains it.</p>
<h3>6.1 The boost stage at 85 V and full load</h3>
""" + graph("A1", "One mains cycle, 20 ms. This is the picture that a good PFC must show.") + \
    look("Look at the first two traces together. The current has the shape of the voltage, and it crosses zero at the same moment. The grey band of <code>i_L</code> is not noise: it is the 65 kHz ripple, 1300 small triangles in 20 ms.") + \
    points("A1", f"Crest of the rectifier input, by hand {V(Vpk)} V.", f"Crest of the mains current, by hand {V(Ipk)} A.", f"Highest choke current: crest plus half of the ripple. By hand {V(P['i_top'])} A.", f"The duty cycle is smallest at the crest. By hand {V(D,3)}. The rest pays for the drops of Q1, D5 and the wire.",
           f"Near the zero crossing the input voltage is almost nothing, so Q1 must be on nearly all the time. The limit is {P['d_max']}.", "The bus is highest 2.5 ms after the crest. Until then the mains gives more power than the load takes.", f"The bus is lowest 2.5 ms after the zero crossing. The load has lived from C_BUS. The difference of both points is {V(y('A1',6)-y('A1',7))} V.") + \
    tab(["Interval", "What the power does", "In plain words"], [["t0 → t1<br>first hump", "D1 and D4 of topic 2, then L1, Q1, D5", "The mains pushes one hump of current into the PFC."], ["t1 → t2<br>second hump", "D2 and D3 of topic 2, then L1, Q1, D5", "The mains has turned around. The PFC does not notice it."]], "iv") + \
    graph("A2", "Four switching cycles at the crest.") + \
    look("Two states only. Gate high: the current climbs, SW is at zero. Gate low: the current falls, SW is at the bus voltage.") + \
    points("A2", "Lowest current of the cycle. Q1 turns on here.", f"Highest current. Q1 turns off. The ripple is {V(y('A2',2)-y('A2',1),2)} A, by hand {V(P['dI_pk'],2)} A.", f"Q1 conducts {V(y('A2',3)/P['R_on'],1)} A through {V(1e3*P['R_on'],0)} mΩ: {V(y('A2',3),2)} V.",
           f"Q1 blocks. It sees the bus plus the drop of D5: {V(y('A2',5))} V + {V(y('A2',4)-y('A2',5),1)} V. At this voltage a 650 V part is used to {V(100*y('A2',4)/650,0)} %.", f"The bus jumps up by half a volt while D5 conducts. This is not charge, it is the resistance of the capacitor: 26 mΩ · {V(y('A2',2),1)} A = {V(.026*y('A2',2),2)} V.") + \
    tab(["Interval", "What conducts", "Slope of the current"], [[f"Q1 on, {us(D/fs,1)}", "L1, Q1", f"{V(Vpk,0)} V / {uH('L_pk')} = {V(Vpk/P['L_pk']*1e-6,2)} A per µs, upwards"], [f"Q1 off, {us((1-D)/fs,1)}", "L1, D5, C_BUS and load", f"(400 V − {V(Vpk,0)} V) / {uH('L_pk')} = {V((400-Vpk)/P['L_pk']*1e-6,2)} A per µs, downwards"]], "iv") + \
    graph("A3", "Half a millisecond after the zero crossing.") + \
    points("A3", f"Only {V(y('A3',1),0)} V are left to lift the current.", "End of a long on-time. Q1 stays on for 97 % of the cycle.", f"The short off-time takes {V(y('A3',2)-y('A3',3),1)} A away. The choke sees almost the full 400 V backwards. Now the current climbs again, and it needs the whole cycle to come back.") + f"""
<h3>6.2 The same load at 230 V</h3>
""" + graph("B1", "Less current, smaller duty cycle, the same bus.") + \
    points("B1", f"Crest of the mains current, about a third of the value at 85 V. The power factor is {V(rB['PF'],3)}.", f"Highest choke current. The crest is lower, so the ripple is now a larger share of it.", f"Smallest duty cycle. By hand 1 − 325 / 400 = {V(rB['D'],3)}.") + \
    tab(["Quantity", "85 V", "230 V"], [["RMS current of L1", f"{V(rA['I_L'])} A", f"{V(rB['I_L'])} A"], ["Heat of Q1", f"{V(rA['P_Q'])} W", f"{V(rB['P_Q'])} W"], ["Junction of Q1", f"{V(rA['T_Q'],0)} °C", f"{V(rB['T_Q'],0)} °C"], ["Power factor", V(rA["PF"], 4), V(rB["PF"], 4)], ["THD", f"{V(rA['THD'])} %", f"{V(rB['THD'])} %"], ["Largest harmonic, share of its class A limit", "not needed, fixed limits are far away", f"{V(100*rB['share'],0)} %"]], "k") + f"""
<h3>6.3 Critical conduction, and pauses</h3>
""" + graph("C1", f"Mode 2 with {P['P_3']} W at 85 V.") + \
    points("C1", f"Crest of the mains current. The filter of topics 1 and 2 has removed the triangles. By hand √2 · {P['P_3']} / 85 = {V(math.sqrt(2)*P['P_3']/85,2)} A.", f"Highest choke current: twice the crest of point 1. By hand {V(P['i_pk3'],2)} A.") + \
    graph("C2", "The same run, enlarged at two places.") + \
    look("The green on-times are equally long in both halves of the picture. Only the pause between them changes.") + \
    points("C2", f"Peak at the crest. The on-time was {us(rC['t_on'])}.", "The choke is empty. The detector sees less than 0.05 A and starts the next on-time. D3 turns off without current, so it cannot make a recovery loss.", f"Near the zero crossing the peak is small and the choke empties at once. The frequency goes up to {V(rC['f_hi']/1e3,0)} kHz.") + \
    graph("C3", f"The boost stage [N1] with only {V(P['P_dcm'],0)} W.") + \
    points("C3", f"Small peak. By hand {V(y('C3',3),0)} V · {V(rc['d'],3)} · 15.38 µs / {uH('L_0')} = {V(y('C3',3)*rc['d']*Ts/P['L_0'],2)} A.", f"The choke is empty before the cycle ends. The pause takes {V(100*rc['idle'],0)} % of the cycle.", f"In the pause nobody holds the point SW. It rests at the input voltage, {V(y('C3',3),0)} V. On a real board it rings around this value.") + f"""
<h3>6.4 Two phases</h3>
""" + graph("D1", "Mode 3 at the crest of 85 V, with the balance loop.") + \
    look("Follow the vertical line where <code>i_A</code> has its peak. At this moment <code>i_B</code> is climbing. One gives what the other takes.") + \
    points("D1", "Peak of phase A.", f"Peak of phase B, {V(t('D1',2)-t('D1',1),1)} µs later: half a cycle.", "Highest value of the sum.", f"Lowest value of the sum. The ripple is {V(rD['pp_s'],2)} A, by hand {V(P['dI_4s'],2)} A. It repeats twice in every switching cycle, so its frequency is 130 kHz.") + \
    graph("D2", "The balance loop is switched off. Dashed lines: average currents.") + \
    points("D2", "Phase A, the better one, carries more.", f"Phase B carries {V(rd['I_A']-rd['I_B'],2)} A less. Here it is only {V(100*(1-rd['I_B']/rd['I_A']),0)} %. In hardware a small difference of the duty cycles makes much more, so the balance loop is not optional.") + f"""
<h3>6.5 Totem pole</h3>
""" + graph("E1", "Mode 4 at 85 V and full load.") + \
    look("There is no rectified voltage any more. The choke is on the mains side and carries both halves of the sine.") + \
    points("E1", "Crest of the negative half cycle.", "Crest of the positive half cycle.", "Terminal L is positive. Q54 connects N to PGND for the whole half cycle.", "Terminal N is positive. Q53 connects N to the bus. The two slow switches change only 100 times per second, so they need no fast driver.") + \
    graph("E2", "One change from Q52 to Q51.") + \
    points("E2", "Q52 is on for the last moment. It has charged the choke.", f"Q51 is on. Between both edges lie {V(1e9*P['n_dead']*h,0)} ns. During this time the body diode of Q51 carries the current.", "The current does not care who carries it. It turns from climbing to falling when Q52 opens.") + f"""
<div class="box"><p><b>A detail that costs or saves watts.</b> While Q51 is on, its channel has 56 mΩ and would drop {V(y('E2',3)*.056,2)} V at {V(y('E2',3),1)} A. This is more than the 0.8 V of its body diode, so the diode helps and the real drop is about 0.85 V. A GaN part has no such diode; there the dead time must be shorter instead.</p></div>
<h3>6.6 Loop gain of the current loop</h3>
""" + graph("F1", "Lines: hand calculation. Circles: measured in the averaged model.") + \
    look("The gain is large at the left and falls to the right. Where it crosses 0 dB, look down: how far is the phase away from −180°? That distance is the phase margin.") + \
    points("F1", f"Crossover. By hand {P['f_ci']} Hz.", f"At this frequency the phase is −180°. The gain is {V(rF['GM'])} dB below zero: the gain margin. By hand {V(P['GM_i'])} dB.", f"Phase at the crossover. {V(y('F1',3),0)}° + 180° = {V(rF['PM'],0)}° phase margin.", f"The phase passes −180° at {V(rF['f_180']/1e3,1)} kHz. By hand {V(P['f_180']/1e3,1)} kHz.") + \
    tab(["Measured with", "Crossover", "Phase margin", "Gain margin"], [["by hand", f"{P['f_ci']} Hz", f"{V(P['PM_i'])}°", f"{V(P['GM_i'])} dB"], ["averaged stage", f"{V(rF['fc'],0)} Hz", f"{V(rF['PM'])}°", f"{V(rF['GM'])} dB"], ["switched stage, real PWM", f"{V(rf['fc'],0)} Hz", f"{V(rf['PM'])}°", f"{V(rf['GM'])} dB"]], "k") + f"""
<p><b>How it is measured.</b> Eight small sine waves are added to the duty cycle at the point <code>with_probe</code>. The model runs twice, with them and without them. The difference shows what comes back through the loop. This is what a network analyser does on the bench.</p>
<p><b>With the real mains</b> the picture is less tidy. The filter of topic 1 resonates with C_IN, and the gain crosses 0 dB more than once, near 1 kHz and near {V(r['F_real']['fc']/1e3)} kHz. The simple margins do not work then. Use the smallest distance between the loop gain and the point −1 instead: {V(r['F_real']['dist'],2)}. More than 0.5 is a safe loop.</p>
<h3>6.7 Voltage loop</h3>
""" + graph("G1", "Load 10 % → 100 % at t1, load lost at t2. 230 V.") + \
    points("G1", f"The power command reaches its limit of {A['P_lim']} W. It has been climbing since t1, because the bus is too low.", f"Deepest point, {V(t('G1',2)-60,0)} ms after the step. Without the 100 Hz ripple the dip is {V(rG['dip'],0)} V, by hand {V(P['dV_step'],0)} V. The converter behind it stops at 350 V, so there are {V(rG['v_min']-350,0)} V left.",
           f"The load is gone, but the power command comes down slowly. The bus climbs to {V(rG['v_max'],0)} V.", f"At {P['V_soft']} V the gates pause. The current is zero, and the bus cannot climb any more. No trip.") + \
    graph("G2", "The 100 Hz notch, 85 V and full load.") + \
    points("G2", f"Without the notch the power command swings with 100 Hz. Its top touches the limit of {A['P_lim']} W.", f"Lowest value of the swing. By hand ± {V(P['P_100'],0)} W around the average.", "With the notch the current is a clean sine.", f"Without the notch the current leans to one side. The third harmonic is {V(rg['h3'])} %, by hand {V(P['THD_100'])} %. The THD is {V(rg['THD_no'])} % instead of {V(rg['THD'])} %.") + \
    graph("G3", "The mains falls to one half within one step.") + \
    points("G3", "With feedforward the current doubles within one mains cycle. The bus hardly moves.", f"Without it the slow voltage loop must do everything. The bus falls to {V(rg['no_ff'],0)} V, and the converter stops.") + f"""
<h3>6.8 The complete start</h3>
""" + graph("H1", "From the plug to full load, 230 V.") + \
    look("Read it from the bottom: <code>K1_ON</code>, then <code>PFC_EN</code>, then the ramp of <code>V_ref</code>, then the load.") + \
    points("H1", "First charging pulse through R_INR of topic 1 and D6. The gates are off.", f"The PFC is released. The bus is at {V(rH['v0'],0)} V, the crest of the mains. <code>V_ref</code> starts exactly here, so there is no jump.", f"<code>V_ref</code> has reached 400 V. By hand (400 − {V(rH['v0'],0)}) / {V(P['S_ref']/1e3,1)} V per ms = {V(1e3*(400-rH['v0'])/P['S_ref'],0)} ms after the release.",
           "Highest choke current of the start, far below the trip.", "The converter of topic 5 starts at 385 V and takes its full power. The command follows.", "K1 bridges the resistor. This is topic 1.", "20 ms later topic 1 releases the PFC.") + f"""
<h3>6.9 Two faults</h3>
""" + graph("H2", "The PWM of Q1 hangs at 1. t0 is the start of the fault.") + \
    points("H2", "The fault begins. The gate should go low at the end of this cycle, but it does not.", f"The comparator has seen {P['I_trip']} A, and the gate is off {V(1e9*rh['t_d'],0)} ns later. The current reaches {V(rh['i_max'],1)} A, by hand at most {V(26+P['dI_over'],1)} A.", f"The choke is empty. The gate stays off, because the trip is latched.") + f"""
<p>The current climbs more slowly than 325 V would allow. C_IN and the X capacitors deliver it, and the input voltage has already fallen to {V(rh['v'],0)} V at the moment of the trip.</p>
""" + graph("H3", "Full load lost. Red: the pause is switched off for this test. Green: the real controller.") + \
    points("H3", f"Without the pause the bus reaches {P['V_ovp']} V after {V(1e3*rh['t_430'])} ms. The simple formula gives {V(1e3*P['t_430'])} ms, because it does not know that the power command is already falling.", f"With the pause the bus stops at {V(rh['v_with'],0)} V.", "The latched trip. The supply is dead until the next start, although nothing was broken.", "The green controller only makes a pause and runs on by itself.") + f"""
<h3>6.10 Healthy or faulty? Look at the Scope</h3>
{tab(["Trace", "Healthy", "Faulty, and the usual reason"], [
 ["<code>i_ac</code>", "a sine, in step with <code>v_ac</code>", "flat or missing near the zero crossing: <code>Pfc.d_max</code> is too small, or the feedforward is missing"],
 ["<code>i_ac</code>", "both sides of the hump are equal", "leans to one side: the 100 Hz ripple is in the loop, see 6.7"],
 ["<code>i_L</code>", "an even band", "every second triangle is larger, or the band breathes: the current loop has too little margin"],
 ["<code>d</code>", f"between {V(D,2)} and {P['d_max']} at 85 V", f"stays at {P['d_max']}: no current feedback"],
 ["<code>v_bus</code>", f"400 V ± {V(P['dV_100']/2,0)} V, 100 Hz", "ripple much larger: C_BUS has lost capacitance; 50 Hz instead of 100 Hz: one diode of the bridge is open"],
 ["<code>V_ref</code>", "a ramp from the present bus voltage", "starts at 0 V: the loop waits, and then the current jumps"],
 ["<code>GATE_EN</code>", "1", f"many short pauses: the load is too small, or the bus is above {P['V_soft']} V"],
 ["<code>TRIP</code>", "0", "1: current above 26 A or bus above 430 V. Find the reason before the next start"]])}
"""

# ---------------------------------------------------------------- section 7
body += f"""
<h2 class="new">7. Key points and rules of thumb</h2>
<h3>Design rules</h3>
<ol>
<li><b>The bus must be higher than the highest crest.</b> 400 V for 265 V mains. If the mains is higher than the bus, nobody controls the current: it flows through L1 and D5 by itself.</li>
<li><b>Design at the lowest mains voltage.</b> Current, copper and heat are largest there. The largest ripple comes where the mains is half of the bus.</li>
<li><b>Ripple 20 to 40 % of the crest current.</b> Here {V(100*P['dI_pk']/Ipk,0)} %. Less ripple means a bigger choke, more ripple means a bigger filter.</li>
<li><b>Continuous or critical?</b> Critical conduction up to about 300 W, one continuous stage up to about 2 kW, two phases above. The border is not sharp.</li>
<li><b>Current loop: crossover below one twentieth of the switching frequency</b> with a digital controller. 1.5 cycles of delay cost {V(360*P['f_ci']*P['T_d'],0)}° here.</li>
<li><b>Voltage loop: below 20 Hz, and keep 100 Hz out.</b> A fast bus and a clean current are not possible together. Give the bus enough capacitance instead: about 0.8 µF per watt keeps the ripple at 10 V.</li>
<li><b>The choke must not saturate at the trip current,</b> not only at the normal current. A saturated choke makes the 500 ns delay dangerous.</li>
<li><b>Trips are hardware.</b> The processor may hang. The comparators and the latch must work without it.</li>
</ol>
<h3>Simscape pitfalls</h3><p>All of them were met while this model was built and tested.</p>
{tab(["Pitfall", "What you see", "Cure"], [
 ["The solver makes heat", f"The loss of the totem pole was {V(rE['loss']+rE['loss_solver'])} W instead of {V(rE['loss'])} W", f"The Backward Euler solver takes ½ · <i>L</i> · Δ<i>i</i>² out of the choke in every step, together {V(rE['loss_solver'])} W. Subtract it, or use smaller steps."],
 ["Steps of the duty cycle", f"The loop measurement of the switched stage was noisy", f"{C_['N_sim']} solver steps per cycle give duty cycle steps of 0.5 %. The test signal must be clearly larger than one step."],
 ["Too few steps in the averaged stage", "The measured phase margin was too good", "With 2 steps per cycle the solver acts half a cycle too early. Use <code>N_sim = 20</code> for the loop measurement."],
 ["Fast signals, stored too slowly", "Short off-times near the zero crossing were missing in the graph", "Store every solver step for a zoom: <code>SimCtrl.Ts_log</code> = <code>SimCtrl.Ts_sim</code>."],
 ["Algebraic loop", "The trip needs the current, the current needs the gate, the gate needs the trip", "One step of delay (<code>last_step</code>). It belongs to the 500 ns."],
 ["Loop with the real mains", "Several crossovers, strange margins", "Measure the loop alone with a stiff mains first. Then judge the complete system by its distance to −1."],
 ["Averaged stage and trips", "The averaged current has no ripple, so it trips too late", f"Test the current trip only in the switched stage. The ripple adds {V(P['dI_pk']/2)} A."]])}
"""

# ---------------------------------------------------------------- section 8
body += f"""
<h2 class="new">8. Connection guide to topic 4, High-Voltage DC Bus</h2>
<h3>8.1 Pin to pin</h3>
""" + fig(flow.f81().svg(), "Two power wires, the heatsink earth and three signals. Dashed lines are Simulink signals.") + f"""
<h3>8.2 Power rail handoff</h3>
{tab(["Item", "Minimum", "Normal", "Maximum", "Check in topic 4"], [
 ["Voltage <code>BUS+</code> to <code>PGND</code>", f"{V(rG['v_min'],0)} V, load step", f"{V(rA['v_min'],0)} to {V(rA['v_max'],0)} V", f"{V(rh['v_with'],0)} V; {P['V_ovp']} V at the trip", "voltage rating of C_BUS, 450 V"],
 ["Ripple, 100 Hz", "", f"{V(rG['pp'])} V peak to peak", "", "capacitance"],
 ["Ripple current into C_BUS", "", "", f"about {V(I_Cbus,1)} A RMS at 85 V, without the part of topic 5", "heating of the capacitor"],
 ["Current of D5", "", f"{V(I_bus,2)} A average", f"{V(P['I_D'],1)} A RMS, {V(P['i_top'],0)} A peak", "short wires between D5 and C_BUS"],
 ["Power", "0 W, the gates pause", f"{V(Sp['P_bus'],0)} W", f"{A['P_lim']} W at the mains", "hold-up time"],
 ["Before the release", f"{V(Vpk,0)} V at 85 V", f"{V(rH['v0'],0)} V at 230 V", f"{V(A['V_pk_max'],0)} V at 265 V", "charged through D6 and R_INR; no load may be connected"],
 ["Stored energy", "", f"{V(E_bus,0)} J", "", "discharge after switching off"]])}
<p>The ripple current is √({S('I','D')}² − {S('I','bus')}²) = √({V(P['I_D'],2)}² − {V(I_bus,2)}²) = {V(I_Cbus,2)} A. Topic 4 adds the ripple current of the isolated converter.</p>
<h3>8.3 Grounds</h3>
{tab(["Ground", "What it is", "Rule"], [["PGND", "source of Q1, minus pole of C_BUS", "one short, wide connection. The 65 kHz current flows in the loop Q1, D5, C_BUS: keep this loop small"], ["PE", "heatsink and case", "never connect it to PGND"], ["AGND", "0 V of the controller and of the comparators", "meets PGND at one point, at the current sensor. Beside this point no other connection"]], "k")}
<h3>8.4 Control and logic handoff</h3>
{tab(["Signal", "Type", "Sample time", "Meaning", "What topic 4 must do"], [
 ["<code>v_bus</code>", "double, V", "every solver step", "bus voltage", "make the divider and its filter; here it is ideal"],
 ["<code>TRIP</code>", "double, 0 or 1", "every solver step", "fault, latched", "stop topics 4 and 5 at once"],
 ["<code>P_cmd</code>", "double, W", us(P["Ts_v"], 1), "power from the mains", "load share and display"],
 ["<code>V_ref</code>", "double, V", us(Ts), "set point with soft start", f"PGOOD: bus above {Dn['V_ld_on']} V and <code>V_ref</code> at 400 V"],
 ["<code>GATE_EN</code>", "double, 0 or 1", "every solver step", "EN of all gates", "do not use it as PGOOD: it is 0 during a pause"]])}
<h3>8.5 Seven steps without an error</h3>
<ol>
<li>Run <code>init_PFC_Stage</code> first. It calls the scripts of topics 1 and 2 and <code>startup_init</code>.</li>
<li>Set <code>Pfc.mode = 1</code> for a few mains cycles, or <code>Pfc.mode = 5</code> with <code>SimCtrl.N_sim = 2</code> for a complete start. After each change of <code>N_sim</code> call <code>pfc_steps</code>.</li>
<li>In a copy of the model, replace <code>C_BUS</code> in the block <code>DOWN_T04_Bus_T05_LLC</code> by the new topic 4 block. Keep the converter as the load.</li>
<li>Connect <code>BUS</code> → <code>BUS+</code> and <code>PGND</code> → <code>PGND</code>. C_BUS moves to topic 4: do not leave a second one behind.</li>
<li>Give the new capacitor a start voltage, or let it charge through D6. If it starts at 0 V with K1 closed, the current is far too high.</li>
<li>Do not add a second Solver Configuration or a second Electrical Reference. Both are in the block of the grid.</li>
<li>Run <code>test_T03_PFC_Stage</code> again. All {NCHK} checks must still pass.</li>
</ol>

<h2>9. Future improvements</h2>
<h3>Hardware</h3>
{tab(["Upgrade", "Gain", "Price"], [
 ["Totem pole instead of bridge and boost", f"{V(rA['P_cond']-rE['loss'],0)} W less conduction loss at 85 V, {V(100*(rA['P_cond']-rE['loss'])/rA['P_in'],1)} % efficiency", "SiC or GaN, four isolated drivers, exact zero crossing, current sensor for both directions"],
 ["GaN switch for Q1", f"most of the {V(P['P_Qs'],0)} W switching loss disappears; 130 kHz and a smaller choke become possible", "careful layout, more noise above 30 MHz"],
 ["Two phases", f"ripple {V(rD['pp_s'],1)} A instead of {V(rA['pp'],1)} A; heat in two places; a smaller filter", "two chokes, two sensors, balance loop"],
 ["Planar or edge-wound choke", "lower height, better cooling, equal parts", "tools for the production"],
 ["Active bridge of topic 2", "about half of the bridge loss", "four MOSFETs and a driver chip"]])}
<h3>Control and simulation</h3>
{tab(["Upgrade", "Gain"], [
 ["Gain that follows <i>L</i>", f"the choke has {uH('L_0')} without current and {uH('L_pk')} at the crest. A table for {S('K','p')} keeps the crossover constant"],
 ["Sampling twice per cycle", "delay 0.75 instead of 1.5 cycles, crossover up to 6 kHz with the same margins"],
 ["Notch that follows the mains", "the notch is fixed at 100 Hz. For 60 Hz mains it must move to 120 Hz"],
 ["Load feedforward from topic 5", "the dip after a load step becomes much smaller without a faster voltage loop"],
 ["Thermal model with feedback", "resistance follows the temperature in the running model"],
 ["Automatic fault runs", "open diode, shorted switch, wrong sensor: a loop over fault cases, then hardware in the loop"]], "k")}
<h3>What this guide does not prove</h3>
<ul><li>The switches of the model are ideal in time. Switching loss and capacitance loss are calculated from datasheet values, not simulated. The core loss of the choke is not included.</li>
<li>The values of the totem pole, of the body diodes and of L3 are assumed. No part is chosen.</li><li>The junction temperatures use one fixed heatsink temperature of {P['T_hs']} °C.</li><li>All runs use 50 Hz, and most of them 85 V or 230 V. 265 V was calculated, not run.</li><li>The loop measurement is done at the crest of the mains and at full load. At light load, with pauses in the current, the loop is slower.</li>
<li>The start sequence of topic 1 is shortened in all tests except the complete start.</li><li>EMI was not measured. The sensors are ideal.</li><li>The faults in 6.10 are explained, not simulated. Only the stuck gate and the lost load were run.</li><li>Nothing was measured on hardware.</li></ul>
"""
gk.publish(body + et.annex("T03"), "Topic 3: PFC Stage", "PowerSupply, topic 3: PFC Stage, revision A", "T03_PFC_Stage_RevA")
