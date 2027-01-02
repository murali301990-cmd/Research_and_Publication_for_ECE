"""Builds the guide of topic 4, High-Voltage DC Bus (HTML and PDF), in the nine-section blueprint. The page tools are in guide_kit.py.

Numbers:   T04/model_values.json (workspace after init_High_Voltage_Bus.m) and T04_results.json (test_T04_High_Voltage_Bus.m)
Mappings and masks: T04/model_settings.json and model_masks.json, read from the finished model.     Run:  python -X utf8 build_T04.py
"""
import math, re
from html import escape
import guide_kit as gk, equation_tex as et
from guide_kit import V, S, tab, calc, fig, pic, mp, masktab, points, look, PRJ
import circuits_T04 as cir, flow_T01, flow_T04 as flow, block_kit as bk, blocks_T04 as blk

K = gk.setup("T04", "T04_High_Voltage_Bus", {"A1": "ms", "A2": "µs", "B": "ms", "C": "ms", "D1": "ms", "D2": "µs", "E1": "ms", "E2": "µs", "F": "s", "G": "ms", "H": "Hz"})
r, PT = K.r, K.PT
for q in (q for g in PT.values() for q in g): q["t"] = round(q["t"], 3)                      # a point at 0.004001 ms is a point at 0.004 ms
def graph(name, cap, w=100): return gk.graph(name, cap).replace("<img ", f'<img style="width:{w}%;margin:0 auto" ', 1)
B, P, F, A, D, Sp, C_, B_ = (K.val[k] for k in ("Bus", "Pfc", "Fe", "AcIn", "Down", "Specs", "SimCtrl", "Boost"))
NCHK = len(r["checks"]); rA, ra, rB, rb, rC, rc, rD, rE, rF, rf, rG, rg, rH = (r[k] for k in ("A", "a", "B", "b", "C", "c", "D", "E", "F", "f", "G", "g", "H"))
_calc = calc
def calc(*rows): return _calc(*rows).replace("<td>=</td><td></td><td>=</td>", "<td></td><td></td><td>=</td>")      # no lonely sign where a row has no numbers of its own
io = lambda a, b, c: tab(["", ""], [["Input", a], ["Core function", b], ["Output", c]], "io")
mO = lambda x, n=1: f"{V(1e3*x, n)} mΩ"; us = lambda x, n=2: f"{V(1e6*x, n)} µs"; ms = lambda x, n=1: f"{V(1e3*x, n)} ms"; uF = lambda x, n=0: f"{V(1e6*x, n)} µF"
h, Ts = C_["Ts_sim"], C_["Ts_ctrl"]; Vo = Sp["Vout_bus"]; Pb = Sp["P_bus"]; Ib = Pb / Vo
y = lambda g, n: PT[g][n - 1]["y"]
t = lambda g, n: PT[g][n - 1]["t"]
C_old = B["C_10"] / (1 - B["tol"]) / (1 - B["old"]); years = lambda x: x / 8760

# ---------------------------------------------------------------- page 1 and section 1
body = f"""
<h1>Topic 4: High-Voltage DC Bus</h1>
<p class="sub">Study guide in nine sections, for the complete power supply. Revision A.</p>
<div class="box"><p>Topic 3 makes 400 V. This topic turns these 400 V into a <b>bus</b>: one pair of rails that feeds several converters at the same time. The bus needs a reservoir that carries it through a short mains failure, a voltage measurement, a trip against too much voltage, a way to connect the converters one after the other, and a circuit that empties it after switching off. The guide calculates all of this, builds it in Simscape, and tests every fault.</p></div>
{tab(["Question", "Answer of this guide"], [
 ["Input", "<code>BUS</code> against <code>PGND</code>, 400 V from topic 3"],
 ["Outputs", f"<code>BUS_LLC</code> for topic 5, always connected; <code>A</code> and <code>B</code> for topics 6 and 9, connected through the pre-charge and a filter"],
 ["Bus capacitor", f"One part, {uF(B['C'])}, {B['V_R']} V, 35 × 80 mm (data of TDK B43547A5827M0)"],
 ["Ripple at full load", f"{V(rA['pp'])} V peak to peak at 100 Hz"],
 ["Hold-up time", f"{ms(rB['t_hold'])} from the last mains current to {B['V_off']} V; {ms(rb['t_hold'])} with the worst capacitor at the end of its life"],
 ["Heat and life of the capacitor", f"{V(rA['I_C'],2)} A RMS, {V(rA['P_C'],2)} W, hot spot {V(rA['T'],0)} °C at 85 V; calculated life over 15 years"],
 ["Pre-charge", f"R_PRE = {B['R_pre']} Ω, first current {V(rC['I_pre'],2)} A, K2 closes after 20 ms"],
 ["Short circuit on the second rail", f"found after 50 ms; {V(rc['E'],0)} J in R_PRE, topic 5 keeps running"],
 ["Overvoltage trip", f"{B['V_ovp']} V, trip signal after {us(rE['t_trip'],1)}, highest voltage {V(rE['v_max'],2)} V"],
 ["Discharge below 60 V", f"{V(rF['total'],2)} s after the plug is pulled; {V(rf['t_60'],0)} s if the discharge circuit is broken"],
 ["Input filter of a converter", f"without damping it oscillates up to {V(rg['v_max'],0)} V in the model; with R_D = {B['R_d']} Ω it is stable"],
 ["Proof", f"Simscape model <code>T04_High_Voltage_Bus.slx</code>, 8 tests, {NCHK} of {NCHK} checks passed"],
 ["Every block as an equation", "Annex A, with one MATLAB function for each module, compared with the model at every step"]], "k")}
<div class="box warn"><p><b>Danger.</b> C_BUS stores {V(B['E'],0)} J at 400 V direct voltage. This can kill, and it stays there after you pull the plug. Never trust the discharge circuit: wait two minutes, then measure the bus with a voltmeter before you touch it. Use the simulation freely. Before any hardware test you need an isolation transformer, a differential probe, a discharge resistor and an experienced person beside you.</p></div>
<div class="box ask"><p><b>One result needs your decision.</b> A new capacitor holds the bus for {ms(rB['t_hold'])}; 10 ms are needed. With the lowest tolerance and at the end of its life only {uF(B['C_end'])} are left, and the time is {ms(rb['t_hold'])}. Two cures: the converters run down to {V(B['V_340'],0)} V instead of {B['V_off']} V, or C_BUS gets at least {uF(C_old)}. The guide recommends a stop level of about 340 V. It costs nothing here, but topic 5 must be designed for it (section 5.1). The model still uses {B['V_off']} V.</p>
<p><b>Assumed</b> are the film capacitors, chokes and relays, and the thermal resistance and life formula of C_BUS (rules of thumb). They are marked in <code>init_High_Voltage_Bus.m</code>.</p></div>

<h2 class="new">1. System-level flowchart</h2>
<h3>1.1 Where topic 4 sits in the complete power supply</h3>
""" + fig(flow_T01.f11(A, {**D, "C_in": F["C_in"]}, Sp, 4).svg(), "The complete supply, 13 topics with their main values. The thick frame is the topic of this guide.") + """
<p>Topic 4 is the crossing point of the supply. One stage fills it, three stages live from it: the isolated converter (topic 5), the DC-DC converter (topic 6) and the inverter (topic 9).</p>
<h3>1.2 Inside topic 4</h3>
<p>The six numbers in square brackets are the names used in the circuits of section 3 and in the subsystems of section 4.</p>
""" + fig(flow.f42(B, D, A, r).svg(), "Inside topic 4. The main converter hangs directly on C_BUS. The other two get their own rail, BUS2, which is connected later.") + """
<h3>1.3 How to choose the bus capacitor</h3>
""" + fig(flow.f43(B, D, Sp).svg(), "Five questions, from top to bottom. Yellow: this answer is close to its limit.") + """
<h3>1.4 From an empty bus to full power</h3>
""" + fig(flow.f44(B, D, r).svg(), "The release logic of [N3]. Nothing starts because of time alone; every step also looks at a voltage.") + """
<h3>1.5 Too much voltage, and switching off</h3>
""" + fig(flow.f45(B, r).svg(), "Two chains of [N5]. Left: energy comes back into the bus. Right: the plug is pulled.")

# ---------------------------------------------------------------- section 2
body += f"""
<h2 class="new">2. Sub-topic details</h2>
<h3>2.0 Why this stage is needed</h3>
{tab(["Direction", "Without topic 4", "With topic 4"], [
 ["Topic 3", "The PFC would push its power in 100 humps per second straight into the converters", f"The capacitor takes the humps; the bus moves only ± {V(rA['pp']/2,0)} V"],
 ["Topic 5", "Every short gap of the mains would switch off the output", f"{V(1e3*rB['t_hold'],0)} ms without mains, and nobody notices"],
 ["Topics 6 and 9", "Their empty capacitors would be a short circuit for the running bus", "They are charged slowly and connected when they are full"],
 ["People", f"{V(B['E'],0)} J at 400 V wait behind the cover", "Below 60 V after two seconds"]])}
<h3>2.1 [N1] Bus capacitor</h3>
{io("<code>BUS</code>, <code>PGND</code> from topic 3", "Think of a water tank. The PFC fills it in humps, the converters drink from it evenly. <b>C_BUS</b> is large enough that the level moves only a little, and that it lasts for a while when nobody fills it. Its small inner resistance (ESR) makes heat.", "<code>BUS</code>, 400 V, and the capacitor current <code>i_C</code>")}
<h3>2.2 [N2] Heat and lifetime meter</h3>
{io("<code>i_C</code>", "Splits the current into a slow part (100 Hz) and a fast part (65 kHz and 120 kHz), because the capacitor has a different resistance for each. From both it gets the heat, from the heat the temperature, and from the temperature the hours of life.", "<code>T_cap</code>, and the logged currents, losses and life")}
<h3>2.3 [N3] Pre-charge and release</h3>
{io("<code>BUS</code>, <code>v_bus_m</code>, <code>V_ref</code>, <code>TRIP_ALL</code>", "Says when the converters may start. First <code>BUS_OK</code> for topic 5. Then the small relay <b>K_PRE</b> fills the second rail through <b>R_PRE</b>. When the rail is full, the big relay <b>K2</b> closes without a spark. If the rail does not fill, it is a short circuit, and K2 never closes.", "<code>BUS2</code>, <code>BUS_OK</code>, <code>RUN_AB</code>")}
<h3>2.4 [N4] Measuring the bus voltage</h3>
{io("<code>BUS</code>, <code>PGND</code>", "A divider makes 1.61 V from 400 V. The comparator of [N5] uses this value directly. The controller of the output side sits behind the isolation barrier, so an <b>isolated amplifier</b> carries the value over. Then a filter, a 12-bit converter, and a multiplication turn it back into volts.", "<code>v_tap</code> on the mains side, <code>v_bus_m</code> on the isolated side")}
<h3>2.5 [N5] Overvoltage trip and safe discharge</h3>
{io("<code>v_tap</code>, <code>TRIP</code>, <code>PFC_EN</code>, <code>AC_OK</code>, <code>BUS_OK</code>", f"A comparator stops everything at {B['V_ovp']} V and remembers it. It works without any program. The <b>bleeder</b> R_BL is always connected and empties the bus in {V(rf['t_60'],0)} s. The <b>active discharge</b> (R_DIS and Q_DIS) does it in less than two seconds, but only when the mains is really gone and all converters are off.", "<code>PFC_RUN</code> for topic 3, <code>TRIP_ALL</code>, <code>DIS_ON</code>")}
<h3>2.6 [N6] Several converters on one bus</h3>
{io("<code>BUS2</code>, <code>PGND</code>", "A converter that holds its output constant always takes the same power. If its input voltage falls, it takes <b>more</b> current. For a filter in front of it this looks like a <b>negative resistance</b>, and that can make the filter oscillate. A resistor with a second capacitor (<b>R_D</b>, <b>C_D</b>) damps it.", "<code>A</code> and <code>B</code>, the inputs of the converters in topics 6 and 9")}
"""

# ---------------------------------------------------------------- section 3
cir.check()                                             # connections of the drawings = connections of the model
G = {n: getattr(cir, n)().svg() for n in ("c41", "c42", "c43", "c43b", "c44", "c45", "c46", "c47")}
for n, k, m, s in (("c41", "C", 1e6, "820 µF"), ("c41", "V_R", 1, "450 V"), ("c41", "ESR", 1e3, "26 mΩ"), ("c42", "R_th", 1, "10.25 K/W"), ("c42", "T_air", 1, "50 °C"), ("c42", "T_0", 1, "113.8 °C"), ("c42", "L_0", 1, "8000 h"), ("c43", "R_pre", 1, "220 Ω"), ("c43b", "V_on", 1, "385 V"), ("c43b", "V_set", 1, "399 V"), ("c43b", "V_off", 1, "350 V"), ("c43b", "t_pre", 1e3, "20 ms"),
                   ("c43b", "dV_pre", 1, "10 V"), ("c43b", "t_fail", 1e3, "50 ms"), ("c43b", "t_run", 1e3, "10 ms"), ("c44", "R_Lo", 1e-3, "8.06 kΩ"), ("c44", "C_F", 1e9, "1 nF"), ("c44", "V_tap", 1, "1.610 V"), ("c44", "tau_iso", 1e6, "1.6 µs"), ("c44", "tau_a", 1e6, "33 µs"), ("c44", "V_ref", 1, "3.3 V"), ("c44", "LSB", 1e3, "0.806 mV"), ("c45", "R_bl", 1e-3, "66 kΩ"), ("c45", "P_bl", 1, "2.4 W"),
                   ("c45", "R_dis", 1e-3, "1 kΩ"), ("c45", "P_dis", 1, "160 W"), ("c45", "V_cmp", 1, "1.730 V"), ("c45", "V_ovp", 1, "430 V"), ("c45", "t_trip", 1e9, "500 ns"), ("c45", "t_wait", 1, "0.3 s"), ("c45", "t_dis", 1, "3 s"), ("c46", "L_f", 1e3, "1 mH"), ("c46", "R_f", 1, "0.3 Ω"), ("c46", "C_f", 1e6, "1 µF"), ("c46", "R_d", 1, "18 Ω"), ("c46", "C_d", 1e6, "4.7 µF"), ("c47", "C", 1e6, "820 µF")):
    assert s in G[n] and abs(B[k] * m / float(s.split()[0]) - 1) < 1.2e-2, (n, k, B[k], s)
assert "3 × 665 kΩ" in G["c44"] and B["R_H"] == 3 * 665e3 and "165.7" in G["c44"] and abs(B["K_back"] - 165.7) < .05 and "15.4 µs" in G["c44"] and abs(Ts * 1e6 - 15.4) < .05 and "DC-DC, 300 W" in G["c47"] and D["P_A"] == 300 and "inverter, 200 W" in G["c47"] and D["P_B"] == 200 and "542 W, 48 V" in G["c47"] and abs(D["P_w"][0] - 542) < .5
body += """
<h2 class="new">3. Sub-topic circuits, linked to the complete supply</h2>
<p>Symbols after IEEE Std 315 (parts) and IEEE Std 91 (logic). The left terminals of each circuit are the right terminals of the one before. Orange arrows show the current.</p>
""" + fig(cir.c40().svg(), "Key to the symbols.").replace("<figure>", "<figure class=key>") + """
<p><b>Wire colours:</b> <span style="color:#b3261e"><b>red</b></span> 400 V bus, <span style="color:#3f4a57"><b>grey</b></span> PGND, <span style="color:#0b7a75"><b>blue-green</b></span> signals, <span style="color:#6b3fa0"><b>violet</b></span> isolation barrier.</p>
<h3>3.1 [N1] Bus capacitor</h3>
""" + fig(G["c41"], "[N1] C_BUS with its inner resistance, a current sensor in series and a voltage sensor. The short thick wires are part of the design: the current pulses of D5 end here.") + "<h3>3.2 [N2] Heat and lifetime meter</h3>" + \
    fig(G["c42"], "[N2] Upper row: the complete current. Row below: its slow part. The difference of the two mean squares is the fast part. Bottom: from heat to temperature and life.") + "<h3>3.3 [N3] Pre-charge and release</h3>" + \
    fig(G["c43"], "[N3] Power path. K_PRE and R_PRE fill the second rail, K2 bridges them. D_K takes over the current of the filter chokes when K2 opens.") + \
    fig(G["c43b"], "[N3] The logic. S sets a latch, R resets it. A small circle means \"inverted\". K2 closes at once with ON and opens 10 ms after it, so it never switches a load current.") + "<h3>3.4 [N4] Bus voltage sensing</h3>" + \
    fig(G["c44"], "[N4] From 400 V to a number in the program. The upper resistor is three parts in series, because one small resistor must not carry 400 V alone.") + "<h3>3.5 [N5] Overvoltage trip and discharge</h3>" + \
    fig(G["c45"], "[N5] Top: bleeder and active discharge. Middle: the trip with its latch. Bottom: the four conditions for the discharge.") + "<h3>3.6 [N6] Two converters with damped input filters</h3>" + \
    fig(G["c46"], "[N6] Each converter has its own choke, its own film capacitor and its own damping branch. So a converter does not send its ripple to the other one.") + """
<h3 class=wide>3.7 All together, with both neighbours</h3>
""" + fig(G["c47"], "Topic 4 between topic 3 and topics 5, 6 and 9. Red: power. Blue-green: signals. BUS+ goes directly to topic 5, BUS2 only after the pre-charge.", True)

# ---------------------------------------------------------------- section 4
COL = [("#ff9f87", "Red", "Subsystems and sources of high power"), ("#ffcc8c", "Orange", "Parts of the power path: capacitors, resistors, chokes, relays, MOSFET, diode"), ("#b0d5ff", "Blue", "Voltage and current sensors, isolated amplifier, sampling, mean values, square roots"),
       ("#bde8b7", "Green", "Calculation: gains, products, sums, filters, comparators"), ("#ffe97a", "Yellow", "Relay and gate drivers"), ("#adf0f0", "Cyan", "PS-Simulink and Simulink-PS converters"), ("#d6dae3", "Grey", "Protection logic, latches, timers, limits, delays, constants, Scope, logging")]
snippet = """init_PFC_Stage                                                       % topics 1 to 3 first
Bus.V_R    = 450;   Bus.V_S = 1.10*Bus.V_R;                          % [N1] V, rated, surge
Bus.t_hold = Bus.C*(Vo^2 - Down.V_ld_off^2)/(2*P);                   % s, from 400 V to 350 V
Bus.ESR_lf = Bus.ESR/Bus.k_300;   Bus.ESR_hf = Bus.k_hf*Bus.ESR_lf;  % [N2] ohm, slow, fast part
Bus.T_C    = Bus.T_air + Bus.R_th*Bus.P_C;                           % C, hot spot
Bus.R_pre  = 220;                                                    % [N3] ohm, pre-charge
Bus.t_pre  = 0.020;                                                  % s, K2 not before this
Bus.t_fail = 0.050;                                                  % s, now it is a short circuit
Bus.R_H    = 3*665e3;   Bus.R_Lo = 8.06e3;   Bus.C_F = 1e-9;         % [N4] ohm, ohm, F, divider
Bus.K_back = 1/(Bus.K_a*Bus.k_div);                                  % V/V, scale in the program
Bus.V_ovp  = Specs.V_ovp;   Bus.V_cmp = Bus.V_ovp*Bus.k_div;         % [N5] V, at the bus, at the tap
Bus.R_bl   = 2*33e3;                                                 % ohm, bleeder
Bus.R_dis  = 1e3;                                                    % ohm, active discharge
Bus.L_f    = 1.0e-3;   Bus.R_f = 0.30;                               % [N6] H, ohm, filter choke
Bus.R_d    = 18;                                                     % ohm, damping resistor"""
flat = re.sub(r"\s+", "", (PRJ / "02_Simulations_and_Calculations/Specs_and_Calcs/init_High_Voltage_Bus.m").read_text(encoding="utf-8"))
for q in re.findall(r"Bus\.\w+\s*=\s*[^;]+;", snippet): assert re.sub(r"\s+", "", q) in flat, q
d2 = "02_Simulations_and_Calculations/"
mod = lambda n, m, cap, wide=False: fig(pic(n), cap, wide) + masktab(m) + blk.step(m)
NODES = (("Bus capacitor: ripple and hold-up", "N1_Bus_Capacitor"), ("Capacitor heating and lifetime", "N2_Heating_Lifetime"), ("Pre-charge and soft start", "N3_Precharge_Release"), ("Bus voltage sensing", "N4_Bus_Sensing"), ("Overvoltage trip and safe discharge", "N5_OVP_Discharge"), ("Several converters on one bus", "N6_Converter_Filters"))
body += f"""
<h2 class="new">4. Simulink and Simscape module, with the colour standard</h2>
<p>The model is <code>Models/T04_High_Voltage_Bus.slx</code>. The script <code>build_T04_High_Voltage_Bus.m</code> builds it from nothing. It copies the finished topics 1, 2 and 3 as the upstream stages, so the bus is filled by the real PFC stage with its own control loops.</p>
<h3>4.1 Run it</h3>
<pre>openProject("PowerSupply.prj")         % sets the paths
init_High_Voltage_Bus                  % calculates every value, topics 1 to 3 included
open_system("T04_High_Voltage_Bus")    % look at the model
Pfc.mode = 5;  SimCtrl.N_sim = 2;      % averaged PFC stage: a complete start in one run
[SimCtrl, Pfc, Bus] = bus_steps(SimCtrl, Pfc, Bus);  SimCtrl.T_stop = 0.42;
sim("T04_High_Voltage_Bus");           % open the Scope
test_T04_High_Voltage_Bus              % all tests, or one: test_T04_High_Voltage_Bus('B')
plot_T04_waveforms                     % the graphs of section 6, in MATLAB windows</pre>
{tab(["File", "Folder in the project"], [["<code>init_High_Voltage_Bus.m</code><br><code>bus_steps.m</code>", f"<code>{d2}Specs_and_Calcs</code>"], ["<code>build_T04_High_Voltage_Bus.m</code><br><code>model_kit.m</code>", f"<code>{d2}Build_Scripts</code>"], ["<code>T04_High_Voltage_Bus.slx</code>", f"<code>{d2}Models</code>"], ["<code>test_T04_High_Voltage_Bus.m</code><br><code>plot_T04_waveforms.m</code>", f"<code>{d2}Verification</code>"], ["<code>T04_results.json</code><br><code>T04_waves</code>, <code>T04_figures</code>", f"<code>{d2}Results_and_Reports</code>"]], "k")}
<h3>4.2 Colours</h3>
<table class="col"><thead><tr><th>Colour</th><th>Use</th></tr></thead><tbody>{"".join(f'<tr><td style="background:{c}">{n}</td><td>{u}</td></tr>' for c, n, u in COL)}</tbody></table>
<h3 class=wide>4.3 Top level: grid, topics 1 to 3, topic 4, next topics</h3>
""" + fig(pic("top"), "Top level. Blue lines are electrical wires, black lines are signals. Signals with the same name in the small tags are connected.", True) + "<h3 class=wide>4.4 Inside topic 4</h3>" + fig(pic("t04"), "The six subsystems with the same terminal names as in section 3.", True) + tab(["Port of T04_High_Voltage_Bus", "Kind", "Comes from or goes to"], [
    ["<code>BUS</code>, <code>PGND</code>", "electrical, left", "<code>T03_PFC_Stage</code>: BUS, PGND"],
    ["<code>BUS_LLC</code>", "electrical, right", "<code>DOWN_T05_LLC</code>: BUS"], ["<code>A</code>, <code>B</code>", "electrical, right", "<code>DOWN_T06_T09_Converters</code>: A, B"],
    ["<code>V_ref</code>, <code>TRIP</code>", "Inport 1, 2", "<code>T03_PFC_Stage</code>"], ["<code>PFC_EN</code>, <code>AC_OK</code>", "Inport 3, 4", "<code>T01_AC_Mains_Input</code>"],
    ["<code>v_bus_m</code>", "Outport 1", "logging; later the controller of topic 5"], ["<code>BUS_OK</code>", "Outport 2", "<code>DOWN_T05_LLC</code>: the converter may run"], ["<code>RUN_AB</code>", "Outport 3", "<code>DOWN_T06_T09_Converters</code>"],
    ["<code>PFC_RUN</code>", "Outport 4", "<code>T03_PFC_Stage</code>, instead of <code>PFC_EN</code>. So a trip here also stops topic 3"], ["<code>TRIP_ALL</code>, <code>DIS_ON</code>, <code>T_cap</code>, <code>i_C</code>", "Outport 5 to 8", "Scope and logging"]], "k") + \
    tab(["Node", "Sub-topic", "Subsystem in the model"], [[f"[N{k}]", f"2.{k} {a}", f"<code>{b}</code>"] for k, (a, b) in enumerate(NODES, 1)], "k") + \
    """<h3>4.5 The masks: one table of values for each module</h3>
<p>Each subsystem has a mask that holds all its values. The blocks inside use only the names of the mask. The chain is always the same:</p>
<pre>Bus.R_pre = 220   →   mask of N3, field R_pre = Bus.R_pre   →   block R_PRE, Resistance = R_pre</pre>
<table class="k"><tbody><tr><td>See the values</td><td>Double-click the subsystem.</td></tr><tr><td>Look inside</td><td>Click the small arrow at the lower left corner of the block, or press Ctrl+U.</td></tr>
<tr><td>See or edit the mask</td><td>Right-click → <b>Mask</b> → <b>Edit Mask</b>, or press Ctrl+M. The columns Type, Prompt and Name are the same as in the tables below.</td></tr>
<tr><td>Change a value</td><td>Change it in <code>init_High_Voltage_Bus.m</code> and run the script. Mask, block and calculation then stay equal. The separate workspace guide of topic 4 shows the way with the mouse only.</td></tr></tbody></table>
<p><b>Two tables and the numbered steps for every module.</b> The first table is the mask. The second, <b>Build</b>, has one line for each field you fill: where the block is in the Library Browser, what to write, the number, and how this number is made. Below them comes the <b>calculation, step by step</b>: one step for each block, in the order of the circuit.</p>
<ul><li><b>Why:</b> the reason for the block, and what would go wrong without it.</li><li><b>How:</b> where it is connected and what it does with its inputs.</li><li><b>Calculation:</b> first how the value of the part was found. Then the rule of the block at one moment: with names, with real numbers, and the result. The sign ✓ with "model" shows the number that the simulation gives at the same moment.</li></ul>
<p>The two logic modules also have a table with several moments.</p>
<p>Most checks use the crest of the mains at 85 V with all three converters at work. The release logic is checked in a start at 230 V, the discharge after a pulled plug. "Slope" means: the value of this solver step minus the value of the last one, divided by the step. Inside a masked module write the short name, for example <code>R_pre</code>; in a new model without a mask write <code>Bus.R_pre</code>.</p>
<h3>4.6 The capacitor, [N1] and [N2]</h3>""" + \
    mod("n1", "N1_Bus_Capacitor", "[N1] The sensor I_C sits in series with C_BUS. Everything else hangs in parallel on the same two wires.") + \
    mod("n2", "N2_Heating_Lifetime", "[N2] Only calculation. The FIR filter averages over one switching cycle, the integrators collect the squares, the chain at the right ends in hours of life.") + \
    "<h3 class=wide>4.7 Pre-charge and release, [N3]</h3>" + fig(pic("n3").replace("<svg ", '<svg style="max-height:142mm" ', 1), "[N3] Top: power path. Middle: the latch BUS_OK and the timer. Bottom: the latch ON and the short-circuit check. The tags dv, KP and K2 connect the halves.", True) + masktab("N3_Precharge_Release") + blk.step("N3_Precharge_Release") + \
    "<h3>4.8 Sensing, trip and discharge, [N4] and [N5]</h3>" + mod("n4", "N4_Bus_Sensing", "[N4] Left: divider with filter. Then the isolated amplifier, the filter, the converter and the scale of the program.") + \
    mod("n5", "N5_OVP_Discharge", "[N5] Top: bleeder, discharge resistor and MOSFET. Middle: the trip. Bottom: the four conditions of the discharge.") + \
    "<h3>4.9 The filters, [N6]</h3>" + mod("n6", "N6_Converter_Filters", "[N6] Two equal filters on the second rail, one for each converter.") + \
    "<h3>4.10 The neighbours</h3>" + mod("down", "DOWN_T05_LLC", "Stand-in for topic 5: a converter that always takes the same power. Its current comes in half sine waves of 120 kHz, like that of a real LLC converter.") + \
    mod("down2", "DOWN_T06_T09_Converters", "Stand-in for topics 6 and 9: two converters with constant power. A negative power means that the converter feeds energy back, like the inverter of a braking motor.") + \
    "<p>The upstream blocks <code>UP_Utility_Grid</code>, <code>T01_AC_Mains_Input</code>, <code>T02_AC_DC_Front_End</code> and <code>T03_PFC_Stage</code> are those of topics 1 to 3. Their masks are in the guides of these topics.</p>" + \
    tab(["Setting", "Value", "Why"], [
        ["Model solver", f"<code>ode1</code>, fixed step <code>SimCtrl.Ts_sim</code> = {V(1e9*h,2)} ns", f"{C_['N_sim']} steps in one switching cycle"],
        ["Solver Configuration", "local solver, Backward Euler, the same step", "one step for circuit and logic"],
        ["Controller sample time", f"<code>SimCtrl.Ts_ctrl</code> = {us(Ts)}", "one switching cycle, 65 kHz"],
        ["Long runs", "<code>Pfc.mode = 5</code>, <code>SimCtrl.N_sim = 2</code>", "averaged PFC stage, step 7.69 µs. The LLC current then has no 120 kHz shape, only its average"],
        ["After every change of <code>N_sim</code>", "<code>[SimCtrl, Pfc, Bus] = bus_steps(SimCtrl, Pfc, Bus);</code>", "calculates everything that depends on the solver step"]]) + \
    "<h3>4.11 Initialisation script</h3><p>The most important lines of <code>Specs_and_Calcs/init_High_Voltage_Bus.m</code>. The file holds all values, each with unit and origin.</p>" + f"<pre>{escape(snippet)}</pre>"

NBLK = bk.complete()                                                      # every block of the eight modules has a step or a line in a table

# ---------------------------------------------------------------- section 5
w1 = 2 * math.pi * 50; ln = math.log; wf = 1 / math.sqrt(B["L_f"] * B["C_f"]); hav = Ts / 2                    # hav: solver step of the averaged runs
assert abs(Pb / (w1 * B["C"] * Vo) / B["dV_100"] - 1) < 1e-9 and abs(C_old - 868e-6) < 1e-6 and abs(P["i_top"] * B["ESR"] / B["dV_esr"] - 1) < 1e-9
ERR = [("Divider, two values of 0.1 %", "0.2"), ("Isolated amplifier, gain (TI, largest)", "0.2"), ("Isolated amplifier, offset 1.5 mV of 1.61 V (TI, largest)", "0.093"), ("Gain drift, 40 ppm/K over 40 K (TI, largest)", "0.16"), ("Offset drift, 10 µV/K over 40 K (TI, largest)", "0.025"), ("Nonlinearity (TI, largest)", "0.04"), ("Second amplifier (assumed)", "0.2"), ("Reference of the converter (assumed)", "0.2")]
assert [float(b) for _, b in ERR] == B["err"]
body += f"""
<h2 class="new">5. Step-by-step calculations, synced to the model</h2>
<h3>5.0 Design specifications</h3>
{tab(["Quantity", "Symbol", "Value", "Origin"], [
 ["Bus voltage", S("V", "bus"), f"400 V ± {Sp['Vout_tol']} V", "spec"], ["Bus power, all converters", S("P", "bus"), f"{V(Pb,1)} W", "spec"], ["Bus current", S("I", "bus"), f"{V(Ib,2)} A", f"{V(Pb,1)} / 400"],
 ["Share of the converters", "", f"topic 5: {V(D['P_w'][0],1)} W, A: {D['P_A']} W, B: {D['P_B']} W", "choice, the sum stays the same"], ["Hold-up time", S("t", "hold"), f"at least {ms(A['t_lost'],0)}", "spec"],
 ["Converters start above, stop below", S("V", "on") + ", " + S("V", "off"), f"{B['V_on']} V, {B['V_off']} V", "register"], ["Trip", S("V", "ovp"), f"{B['V_ovp']} V", "spec"], ["RMS current of D5 at 85 V", S("I", "D"), f"{V(P['I_D'],2)} A", "topic 3"],
 ["Air inside the case", S("T", "air"), f"{B['T_air']} °C", "register"], ["Discharge", "", "below 60 V within 2 s", "choice"]], "k")}
<p>"Register" means the parameter register of the project <code>Hybrid_Bench_Power_Supply_1kW</code>. "TDK" is the data sheet of the capacitor B43547A5827M0, "TI" the data sheet SBAS786C of the isolated amplifier AMC1311B. Section 9 has the links.</p>

<h3>5.1 [N1] Bus capacitor: ripple and hold-up</h3>
<p><b>Ripple.</b> The mains gives power in humps, the converters take it evenly. The capacitor stores the difference. The formula is that of topic 3:</p>
{calc((f"Δ{S('V','bus')}, peak to peak", f"{S('P','bus')} / (2π · 50 Hz · {S('C','bus')} · {S('V','bus')})", f"{V(Pb,0)} / (314 · 820 µF · 400)", f"{V(B['dV_100'],1)} V"), ("Step at the inner resistance", f"{S('i','top')} · ESR", f"{V(P['i_top'],2)} A · 26 mΩ", f"{V(B['dV_esr'],2)} V"))}
<p><b>Hold-up.</b> A capacitor that goes from one voltage to a lower one gives the energy ½ · <i>C</i> · ({S('V','1')}² − {S('V','2')}²). The converters may use it down to {B['V_off']} V.</p>
{calc((S("E", "bus"), f"½ · {S('C','bus')} · {S('V','bus')}²", "0.5 · 820 µF · 400²", f"{V(B['E'],1)} J"), (S("t", "hold"), f"{S('C','bus')} · ({S('V','bus')}² − {S('V','off')}²) / (2 · {S('P','bus')})", f"820 µF · 37 500 / {V(2*Pb,0)}", ms(B["t_hold"])), (S("C", "10 ms"), f"2 · {S('P','bus')} · 10 ms / ({S('V','bus')}² − {S('V','off')}²)", f"{V(2*Pb,0)} · 0.010 / 37 500", uF(B["C_10"])))}
<p>Only {V(100*(1-350**2/400**2),0)} % of the energy can be used, because the converters stop at {B['V_off']} V.</p>
<p><b>The old capacitor.</b> A new part may have 20 % less than printed. At the end of its life it may lose another 20 %:</p>
{calc((S("C", "end"), f"{S('C','bus')} · 0.8 · 0.8", "820 · 0.64", uF(B["C_end"])), (S("t", "end"), f"{S('t','hold')} · 0.64", f"{ms(B['t_hold'],2)} · 0.64", f"<b>{ms(B['t_end'])}</b>"), ("Cure 1: lower stop level", f"√({S('V','bus')}² − 2 · {S('P','bus')} · 10 ms / {S('C','end')})", f"√(160 000 − {V(2*Pb*.01,2)} / {uF(B['C_end'])})", f"{V(B['V_340'],0)} V"), ("Cure 2: larger capacitor", f"{S('C','10 ms')} / 0.64", f"{uF(B['C_10'])} / 0.64", uF(C_old)))}
<p>{ms(B['t_end'])} is too short for the 10 ms of the specification. A stop level of about 340 V solves it without a new part. The price is paid in topic 5: its converter must still work at 340 V instead of 350 V.</p>
{mp("Bus.C", "Bus.ESR", "Down.V_bus0", ("Bus.dV_100", "a result: compare with the ripple in test A"), ("Bus.t_hold", "a result: compare with test B"), ("Bus.t_end", "a result: compare with test b"))}

<h3>5.2 [N2] Heat and life of the capacitor</h3>
<p><b>Two resistances.</b> The data sheet gives 26 mΩ at 300 Hz and 60 °C. A curve in the same data sheet says how it changes with the frequency: at 300 Hz it is 0.54 of the value at 100 Hz, above 10 kHz only 0.32.</p>
{calc(("ESR at 100 Hz", "26 mΩ / 0.54", "", mO(B["ESR_lf"])), ("ESR above 10 kHz", "0.32 · ESR at 100 Hz", f"0.32 · {mO(B['ESR_lf'])}", mO(B["ESR_hf"])))}
<p><b>Three currents.</b> The slow part comes from the mains. The first fast part is what is left of the current of D5 when its average and its slow part are taken away. The second one is the current of the converter of topic 5: half sine waves with the average {V(Ib,2)} A. Parts with different frequencies add as squares.</p>
{calc((S("I", "100 Hz"), f"{S('I','bus')} / √2", f"{V(Ib,3)} / 1.414", f"{V(B['I_lf'],2)} A"), (S("I", "65 kHz"), f"√({S('I','D')}² − {S('I','bus')}² − {S('I','100 Hz')}²)", f"√({V(P['I_D'],2)}² − {V(Ib,2)}² − {V(B['I_lf'],2)}²)", f"{V(B['I_pfc'],2)} A"), (S("I", "120 kHz"), f"{S('I','bus')} · √(π² / 4 − 1)", f"{V(Ib,3)} · 1.211", f"{V(B['I_llc'],2)} A"),
      (S("I", "fast"), f"√({S('I','65 kHz')}² + {S('I','120 kHz')}²)", f"√({V(B['I_pfc'],2)}² + {V(B['I_llc'],2)}²)", f"{V(B['I_hf'],2)} A"), (S("I", "C"), f"√({S('I','100 Hz')}² + {S('I','fast')}²)", f"√({V(B['I_lf'],2)}² + {V(B['I_hf'],2)}²)", f"{V(B['I_C'],2)} A"))}
<p><b>Heat.</b> Each part meets its own resistance:</p>
{calc((S("P", "C"), f"48.1 mΩ · {S('I','100 Hz')}² + 15.4 mΩ · {S('I','fast')}²", f"{V(B['ESR_lf']*B['I_lf']**2,3)} + {V(B['ESR_hf']*B['I_hf']**2,3)}", f"{V(B['P_C'],2)} W"), ("The same heat with 100 Hz only", f"√({S('P','C')} / 48.1 mΩ)", f"√({V(B['P_C'],3)} / 0.0481)", f"{V(B['I_eq'],2)} A"))}
<p>The rating of the part is {B['I_R']} A at 100 Hz and 105 °C. So this capacitor is used to {V(100*B['I_eq']/B['I_R'],0)} % of its rated current, but at 50 °C air instead of 105 °C.</p>
<p><b>Temperature.</b> The data sheet gives no thermal resistance. A can in still air loses about 10 W per m² and kelvin (rule of thumb, assumed). Its side and top have {V(1e4*B['A'],1)} cm²:</p>
{calc((S("R", "th"), f"1 / (10 · <i>A</i>)", f"1 / (10 · {V(1e3*B['A'],2)}·10<sup>−3</sup> m²)", f"{V(B['R_th'],1)} K/W"), ("Hot spot here", f"{S('T','air')} + {S('R','th')} · {S('P','C')}", f"50 + {V(B['R_th'],2)} · {V(B['P_C'],2)}", f"{V(B['T_C'],1)} °C"), ("Hot spot at the rated point", f"105 + {S('R','th')} · 48.1 mΩ · 4.23²", f"105 + {V(B['R_th'],2)} · {V(B['ESR_lf']*B['I_R']**2,3)}", f"{V(B['T_0'],1)} °C"))}
<p><b>Life.</b> The rated life is {B['L_0']} h at the rated point. Every 10 K less doubles it (rule of thumb):</p>
{calc((S("L", ""), f"8000 h · 2<sup>(113.8 − {V(B['T_C'],1)}) / 10</sup>", f"8000 · {V(B['L_C']/B['L_0'],1)}", f"{V(B['L_C'],0)} h, {V(years(B['L_C']),0)} years"), ("The same with 70 °C air", "20 K hotter: divide by 4", f"{V(B['L_C'],0)} / 4", f"{V(B['L_70'],0)} h, {V(years(B['L_70']),0)} years"))}
<p>Do not write {V(years(B['L_C']),0)} years into a data sheet. The rubber seal of the can ages too. Nobody should promise more than about 15 years. The result only says: heat is not the problem of this capacitor. Its hold-up time at the end of life is.</p>
{mp("Bus.ESR_lf", "Bus.ESR_hf", "Bus.R_th", "Bus.T_air", "Bus.T_0", "Bus.k_L", "Bus.L_0", "Bus.mean_c", "Bus.t_m", "Bus.T_min", ("Bus.I_C", "a result: compare with <code>I_C_rms</code> in test A"), ("Bus.P_C", "a result: compare with <code>P_C</code> in test A"), ("Bus.T_C", "a result: compare with <code>T_cap</code> in test A"), ("Bus.L_C", "a result: compare with <code>life</code> in test A"))}

<h3>5.3 [N3] Pre-charge and soft start</h3>
<p><b>What must be charged?</b> Behind the second rail sit two filters, each with {uF(B['C_f'],1)} and {uF(B['C_d'],1)}:</p>
{calc((S("C", "out"), f"2 · ({S('C','F')} + {S('C','D')})", "2 · (1.0 + 4.7)", uF(B["C_out"], 1)), ("First current", f"{S('V','bus')} / {S('R','PRE')}", "400 / 220", f"{V(B['I_pre'],2)} A"), ("τ", f"{S('R','PRE')} · {S('C','out')}", f"220 · {uF(B['C_out'],1)}", ms(B["tau_pre"], 2)), ("Heat for one start", f"½ · {S('C','out')} · {S('V','bus')}²", f"0.5 · {uF(B['C_out'],1)} · 400²", f"{V(B['E_pre'],2)} J"))}
<p>The heat does not depend on the resistor: a capacitor that is charged through any resistor turns the same energy into heat.</p>
<p><b>When may K2 close?</b> The relay waits until less than {B['dV_pre']} V are left <b>and</b> {ms(B['t_pre'],0)} have passed:</p>
{calc(("Time to 10 V", f"τ · ln(400 / 10)", f"{ms(B['tau_pre'],2)} · {V(ln(40),2)}", ms(B["t_10"], 2)), ("Left after 20 ms", f"400 V · e<sup>−20 / {V(1e3*B['tau_pre'],2)}</sup>", f"400 · {V(1e3*B['V_left']/400,3)}·10<sup>−3</sup>", f"{V(B['V_left'],2)} V"))}
<p><b>What happens without R_PRE?</b> A choke and an empty capacitor are a swing. When K2 closes, the voltage shoots over its target, in the ideal case to twice 400 V. The damping branch brings it down to:</p>
{calc((S("V", "peak"), f"400 V · largest value of the step response", f"400 · {V(B['V_hard']/400,3)}", f"<b>{V(B['V_hard'],0)} V</b>"))}
<p>The capacitors have a rating of {B['V_R']} V. So the pre-charge does more than save the contact: it saves the capacitors.</p>
<p><b>Short circuit.</b> If the rail is not full after {ms(B['t_fail'],0)}, it never will be. Until then R_PRE takes:</p>
{calc(("Heat in the short circuit", f"{S('V','bus')}² / {S('R','PRE')} · 50 ms", f"{V(400**2/B['R_pre'],0)} W · 0.050 s", f"{V(B['E_fail'],0)} J"))}
<p>A wire-wound resistor of 5 W can take such a pulse once; check it in the pulse curve of the chosen part.</p>
<p><b>When is the bus ready?</b> <code>BUS_OK</code> needs more than {B['V_on']} V and a set point above {B['V_set']} V. The second condition is important: at 265 V mains the bus is already at {V(A['V_pk_max'],0)} V before the PFC starts, close to {B['V_on']} V. A converter that starts then would meet a PFC that is not ready. {B['V_on']} V and {B['V_off']} V are far apart on purpose, so BUS_OK does not flutter with the ripple.</p>
{mp("Bus.V_on", "Bus.V_off", "Bus.V_set", "Bus.R_pre", "Bus.dV_pre", "Bus.t_pre", "Bus.t_fail", "Bus.t_run", "Bus.R_K", "Bus.G_K", "Bus.R_short", "Bus.on_0", ("Bus.I_pre", "a result: compare with the peak of <code>i_pre</code> in test C"), ("Bus.E_fail", "a result: compare with the heat in test c"), ("Bus.V_hard", "a result: compare with <code>v_A</code> in test c"))}

<h3>5.4 [N4] Bus voltage sensing: divider, isolated amplifier, errors</h3>
<p><b>Divider.</b> The amplifier accepts 0 to 2 V. At the highest bus voltage there must be some room left:</p>
{calc((S("k", "div"), f"{S('R','LO')} / ({S('R','H')} + {S('R','LO')})", "8.06 / (1995 + 8.06)", f"{V(1e3*B['k_div'],3)} mV per V"), ("Tap at 400 V", f"400 · {S('k','div')}", "", f"{V(B['V_tap'],3)} V"), ("End of the range", f"2 V / {S('k','div')}", "", f"{V(B['V_fs'],0)} V"), ("Heat in the divider", f"400² / 2.003 MΩ", "", f"{V(1e3*B['P_div'],0)} mW"))}
<p><b>From the tap to a number.</b> A gain of 1.5 uses the 3.3 V range better. The converter has 4096 steps:</p>
{calc(("One step", f"3.3 V / 4096 / 1.5 / {S('k','div')}", f"0.806 mV / 1.5 / 0.004024", f"{V(B['LSB_V'],3)} V of the bus"), ("Code at 400 V", f"{V(B['V_tap'],3)} · 1.5 / 0.806 mV", "", f"{B['code']}"), ("Scale in the program", f"1 / (1.5 · {S('k','div')})", "", V(B["K_back"], 1)))}
<p><b>How late is the value?</b> Three lags add up, and the sampling adds half a period on average:</p>
{calc(("Filter at the tap", f"{S('C','F')} · ({S('R','H')} ∥ {S('R','LO')})", "1 nF · 8.03 kΩ", us(B["tau_F"], 1)), ("Isolated amplifier", "data sheet, typical", "", us(B["tau_iso"], 1)), ("Filter before the converter", "chosen", "", us(B["tau_a"], 0)), ("Sum, plus half a sample", f"{us(B['t_sum'],1)} + 7.7 µs", "", us(rD["lag_hand"], 1)))}
<p>For the slow voltage loop this is nothing. For a trip it is far too slow. That is why the comparator of [N5] sits directly at the tap.</p>
<p><b>How wrong is the value?</b></p>
{tab(["Source of the error", "Percent of 400 V"], [[a, b] for a, b in ERR] + [["<b>All in one direction</b>", f"<b>{V(sum(B['err']),2)} % = {V(B['e_max'],2)} V</b>"], ["Usual sum, √ of the squares", f"{V(B['e_rss']/4,2)} % = {V(B['e_rss'],2)} V"]], "k")}
<p>Even the worst case stays below the tolerance of ± {Sp['Vout_tol']} V. But look at the size: {V(B['e_max'],1)} V. A trip level only 5 V above the normal voltage would be useless.</p>
{mp("Bus.R_H", "Bus.R_Lo", "Bus.C_F", "Bus.k_err", "Bus.k_div", "Bus.a_iso", "Bus.K_a", "Bus.a_adc", "Bus.V_ref", "Bus.LSB", "Bus.K_back", ("Bus.e_max", "a result: compare with the error in test D"), ("Bus.t_sum", "a result: compare with the lag in test D"))}

<h3>5.5 [N5] Overvoltage trip and safe discharge</h3>
<p><b>Who lifts the bus?</b> Topic 3 pauses by itself at {P['V_soft']} V. But it cannot take energy back. A braking motor behind topic 9 can lift the bus even while the PFC stands still. With {B['P_reg']} W:</p>
{calc((S("t", "430"), f"({S('C','bus')} + {S('C','out')}) · (430² − 400²) / (2 · 500 W)", f"{V(1e6*(B['C']+B['C_out']),1)} µF · 24 900 / 1000", ms(B["t_430"])), ("Slope at 430 V", f"500 W / ({S('C','bus')} · 430 V)", "500 / 0.3526", f"{V(B['S_reg'],0)} V/s"))}
<p><b>The trip.</b> The comparator compares the tap with 430 V · {S('k','div')} = {V(B['V_cmp'],4)} V. The delay is the filter at the tap plus {V(1e9*B['t_trip'],0)} ns for comparator, logic and driver:</p>
{calc((S("t", "trip"), f"{us(B['tau_F'],2)} + 0.50 µs", "", us(B["t_ovp"], 2)), ("Rise in this time, 500 W", f"slope · {S('t','trip')}", f"{V(B['S_reg'],0)} · {us(B['t_ovp'],2)}", f"{V(1e3*B['dV_ovp'],0)} mV"), ("Rise with 26 A of the choke", f"26 A / {S('C','bus')} · {S('t','trip')}", f"26 / 820 µF · {us(B['t_ovp'],2)}", f"{V(B['dV_26'],2)} V"))}
<p>Both are far below the {B['V_R']} V of the capacitor. The large C_BUS makes the trip easy: it gives the logic plenty of time.</p>
<p><b>Bleeder.</b> Two resistors of 33 kΩ in series, always connected, together with the divider {V(B['R_all']/1e3,1)} kΩ:</p>
{calc(("Heat, all the time", f"400² / 66 kΩ", "", f"{V(B['P_bl'],2)} W"), ("400 V to 60 V", f"{S('R','')} · {S('C','bus')} · ln(400 / 60)", f"{V(B['R_all']/1e3,1)} kΩ · 820 µF · {V(ln(400/60),3)}", f"{V(B['t_bl'],0)} s"))}
<p>99 seconds are too long for a person with a screwdriver. A ten times smaller resistor would burn 24 W for ever. So a second path is switched on only when it is needed:</p>
{calc(("First current", f"{B['V_off']} V / {S('R','DIS')}", "350 / 1000", f"{V(B['V_off']/B['R_dis'],2)} A"), ("Highest power", f"400² / {S('R','DIS')}", "", f"{V(B['P_dis'],0)} W, for a moment"), ("350 V to 60 V", f"{S('R','')} · {S('C','bus')} · ln(350 / 60)", f"{V(1/(1/B['R_dis']+1/B['R_all']),0)} Ω · 820 µF · {V(ln(350/60),3)}", f"{V(B['t_60s'],2)} s"), ("Plug to 60 V", f"{B['t_wait']} s pause + {V(B['t_60s'],2)} s", "", f"{V(B['t_wait']+B['t_60s'],2)} s"))}
<p>Four conditions must be true: the mains is missing for {B['t_wait']} s, the converters are off, the circuit is fitted, and it has worked for less than {B['t_dis']} s. The last one protects R_DIS: if the PFC should ever run against it, 160 W would destroy the resistor.</p>
<p><b>A start with 85 V.</b> Here topic 1 needs 0.336 s until AC_OK, a little more than the pause of {B['t_wait']} s. So the discharge also works for 36 ms during such a start. In the model R_DIS then carries 0.11 A and takes up 0.46 J. This is harmless, and the bus starts all the same. A pause of 0.4 s would avoid it; the way from the plug to 60 V would then take {V(0.4+B['t_60s'],2)} s, still below 2 s.</p>
{mp("Bus.V_cmp", "Bus.n_trip", "Bus.R_bl", "Bus.R_dis", "Bus.t_wait", "Bus.t_dis", "Bus.use_dis", "Bus.R_Q", "Bus.G_Q", "Bus.V_gate", "Bus.V_th", "Pfc.V_bd", "Pfc.R_bd", ("Bus.t_430", "a result: compare with test E"), ("Bus.t_ovp", "a result: compare with the delay in test E"), ("Bus.t_60s", "a result: compare with the discharge in test F"), ("Bus.t_bl", "a result: compare with test f"))}

<h3>5.6 [N6] Several converters: negative resistance, damping, impedance of the bus</h3>
<p><b>The filter.</b> Each converter has a choke and a film capacitor, so its switching current does not reach the bus:</p>
{calc((S("f", "F"), f"1 / (2π · √({S('L','F')} · {S('C','F')}))", "1 / (6.283 · √(1 mH · 1 µF))", f"{V(B['f_f']/1e3,2)} kHz"), (S("Z", "F"), f"√({S('L','F')} / {S('C','F')})", "√(1 mH / 1 µF)", f"{V(B['Z_f'],1)} Ω"), ("Damping of 100 kHz", f"40 · log(100 / {V(B['f_f']/1e3,2)})", "", f"{V(B['A_100k'],0)} dB"))}
<p><b>The negative resistance.</b> Converter A always takes {D['P_A']} W. At 400 V this is 0.75 A, at 390 V it is 0.77 A. The voltage falls, the current grows. A normal resistor does the opposite. The size of this resistance is:</p>
{calc((S("R", "n,A"), f"{S('V','bus')}² / {S('P','A')}", f"160 000 / {D['P_A']}", f"− {V(B['R_nA'],0)} Ω"), (S("R", "n,B"), f"{S('V','bus')}² / {S('P','B')}", f"160 000 / {D['P_B']}", f"− {V(B['R_nB'],0)} Ω"))}
<p><b>Why it oscillates.</b> Every real filter rings a little, and its losses stop the ringing. A negative resistance gives energy back to the ringing. If it gives more than the losses take, the ringing grows. Without damping only the copper of the choke takes energy:</p>
{calc(("Limit without damping", f"{S('R','F')} · {S('C','F')} · {S('V','bus')}² / {S('L','F')}", "0.3 · 1 µF · 160 000 / 1 mH", f"<b>{V(B['P_un'],0)} W</b>"), ("Growth with 300 W", f"½ · ({S('P','A')} / ({S('C','F')} · {S('V','bus')}²) − 0.31 Ω / {S('L','F')})", "½ · (1875 − 310)", f"{V(B['s_un'],0)} per s"))}
<p>So the filter alone would only be stable up to {V(B['P_un'],0)} W. Converter A needs {D['P_A']} W.</p>
<p><b>The cure.</b> A resistor in parallel with the film capacitor would damp, but it would carry 400 V. A second capacitor in series, {V(B['n'],1)} times larger, blocks the direct voltage. For this ratio <i>n</i> there is a best resistor:</p>
{calc((S("R", "D,best"), f"{S('Z','F')} · √((2 + <i>n</i>)(4 + 3<i>n</i>) / (2<i>n</i>²(4 + <i>n</i>)))", f"{V(B['Z_f'],1)} · √(6.7 · 18.1 / (2 · 22.09 · 8.7))", f"{V(B['R_opt'],1)} Ω, chosen {B['R_d']} Ω"), ("Highest impedance now", f"{S('Z','F')} · √(2(2 + <i>n</i>)) / <i>n</i>", f"{V(B['Z_f'],1)} · √13.4 / 4.7", f"{V(B['Z_pk'],1)} Ω"), ("Without damping", f"{S('L','F')} / ({S('C','F')} · {S('R','')})", "1 mH / (1 µF · 0.31 Ω)", f"{V(B['Z_pk0'],0)} Ω"), ("Distance to converter A", f"20 · log({V(B['R_nA'],0)} / {V(B['Z_pk'],1)})", "", f"{V(B['dB_A'],0)} dB"))}
<p>The rule behind it: <b>the output impedance of the source must stay well below the input impedance of the load</b>, at every frequency. 6 dB is the least, 10 to 20 dB is comfortable.</p>
<p><b>The same rule for the whole bus.</b> At high frequency C_BUS alone holds the bus. At low frequency the voltage loop of topic 3 helps. Between them, near {V(B['f_max'],0)} Hz, the bus is softest:</p>
{tab(["Frequency", *[f"{x} Hz" for x in rH["f"]]], [["By hand", *[f"{x:.3g} Ω" for x in rH["hand"]]], ["Model", *[f"{x:.3g} Ω" for x in rH["Z"]]]])}
{calc(("All converters together", f"{S('V','bus')}² / {S('P','bus')}", f"160 000 / {V(Pb,0)}", f"− {V(B['R_n'],0)} Ω"), ("Highest impedance of the bus", f"at {V(B['f_max'],1)} Hz", "", f"{V(B['Z_max'],1)} Ω"), ("Distance", f"20 · log({V(B['R_n'],0)} / {V(B['Z_max'],1)})", "", f"{V(B['dB_b'],0)} dB"))}
{mp("Bus.L_f", "Bus.R_f", "Bus.C_f", "Bus.ESR_f", "Bus.C_d", "Bus.R_d", "Bus.R_no", "Bus.use_d", "Bus.V_out0", ("Bus.s_un", "a result: compare with the growth in test g"), ("Bus.f_f", "a result: compare with the frequency in test g"), ("Bus.Z_b", "a result: compare with test H"))}
<p><b>The neighbours</b>, three converters with constant power:</p>
{mp("Down.P_t", "Down.P_w", "Bus.pulse", "Down.P_tA", "Down.P_wA", "Down.P_tB", "Down.P_wB", "Down.I_z", "Bus.f_z", "Down.V_bus_lo", "Down.V_bus_hi")}

<h3>5.7 All results against the model</h3>
<p>The eight tests of <code>test_T04_High_Voltage_Bus.m</code>. "Limit" means that the model value must stay on the right side of this number.</p>
{gk.checks()}
"""

# ---------------------------------------------------------------- section 6
body += f"""
<h2 class="new">6. Waveforms, step by step</h2>
<p>All graphs are drawn by MATLAB from the results of the eight tests. Run <code>plot_T04_waveforms</code> to open them as MATLAB windows, where you can zoom. A black circle with a number is a measured point; the table below the graph explains it.</p>
<h3>6.1 Current and ripple of the bus capacitor</h3>
""" + graph("A1", "One mains cycle at 85 V and full load. The switched PFC stage of topic 3 works with 200 solver steps in every switching cycle.") + \
    look("Compare the second and the last trace. While the choke current is high, the bus climbs. While it is low, the bus falls. So the bus is lowest a little after the zero crossing of the mains, and highest a little after the crest.") + \
    points("A1", f"Highest choke current. By hand {V(P['i_top'])} A.", "Highest current into C_BUS: the choke current through D5, minus the load at this moment.", "Highest current out of C_BUS: a current pulse of the LLC converter while D5 blocks.",
           f"Lowest bus voltage of the cycle, averaged over one switching cycle.", f"Highest bus voltage. The difference of both points is {V(y('A1',5)-y('A1',4))} V, by hand {V(B['dV_100'])} V.") + \
    tab(["Interval", "What happens to C_BUS", "In plain words"], [["around the crest, 5 ms and 15 ms", "D5 brings more than the converters take", "The tank is being filled."], ["around the zero crossing, 0, 10 and 20 ms", "D5 brings almost nothing", "The tank feeds everything alone."]], "iv") + \
    graph("A2", "Four switching cycles of the PFC stage at the crest of the mains.") + \
    look("Two different clocks meet in C_BUS: 65 kHz from topic 3 and 120 kHz from topic 5. Their pulses drift past each other, so every pulse of <code>i_C</code> looks a little different.") + \
    points("A2", f"Top of a current pulse of the LLC converter. A half sine with the average {V(Ib,2)} A has the height π · {V(Ib,2)} = {V(math.pi*Ib,2)} A.", "D5 starts to conduct while the LLC converter rests: the full choke current goes into the capacitor.", "D5 blocks and the LLC converter takes its pulse: all of it comes from the capacitor.",
           f"The bus jumps by about half a volt. This is the inner resistance: 26 mΩ · {V(y('A2',2)-y('A2',3),0)} A between the highest and the lowest current = {V(.026*(y('A2',2)-y('A2',3)),2)} V.") + \
    tab(["Quantity", "By hand, 85 V", "Model, 85 V", "Model, 230 V"], [["100 Hz part", f"{V(B['I_lf'],2)} A", f"{V(rA['I_lf'],2)} A", f"{V(ra['I_lf'],2)} A"], ["fast part", f"{V(B['I_hf'],2)} A", f"{V(rA['I_hf'],2)} A", f"{V(ra['I_hf'],2)} A"], ["all together", f"{V(B['I_C'],2)} A", f"{V(rA['I_C'],2)} A", f"{V(ra['I_C'],2)} A"], ["heat", f"{V(B['P_C'],2)} W", f"{V(rA['P_C'],2)} W", f"{V(ra['P_C'],2)} W"], ["hot spot", f"{V(B['T_C'],1)} °C", f"{V(rA['T'],1)} °C", f"{V(ra['T'],1)} °C"]], "k") + f"""
<p>At 230 V the current pulses of D5 are smaller, so the capacitor is cooler. The 100 Hz part does not change: it depends only on the power.</p>
<h3>6.2 The mains fails: hold-up</h3>
""" + graph("B1", "The mains disappears at t1, at full load.") + \
    points("B1", "Last moment with mains. The capacitor is alone now.", f"10 ms later, the time of the specification. {V(y('B1',2),0)} V: every converter still works.", f"{B['V_off']} V. By hand {ms(rB['hand'])} from the voltage at t1, in the model {ms(rB['t_hold'])}.", "BUS_OK goes to 0 and all converters stop. The bus stays at 350 V, because nobody uses it any more.") + \
    look("The voltage does not fall in a straight line. It gets steeper, because at a lower voltage the converters take more current for the same power.") + \
    graph("B2", "The same failure with the worst capacitor at the end of its life.") + \
    points("B2", f"The old capacitor reaches {B['V_off']} V after {ms(rb['t_hold'])}. This is <b>less than 10 ms</b>. See the two cures in section 5.1.", f"The new one after {ms(rB['t_hold'])}. Before t1 you also see the ripple: the old capacitor has more of it.") + f"""
<h3>6.3 The complete start</h3>
""" + graph("C1", "From the plug to full power at 230 V. Five signals, one after the other.", 84) + \
    look("Read the lowest picture from the top to the bottom, like stairs: K1_ON, PFC_EN, BUS_OK, K2, RUN_AB. Each step waits for the one above it.") + \
    points("C1", "First charging pulse through R_INR of topic 1. The bus is empty.", f"The PFC starts. The bus is at {V(rC['v0'],0)} V, and the set point climbs from here to 400 V.", f"The bus has passed {B['V_on']} V, and the set point has arrived: BUS_OK. Topic 5 starts.", "Topic 5 takes its power. The second rail is still being charged.", "Converters A and B start. Full power, 0.3 s after the plug.") + \
    graph("C2", "Pre-charge of the second rail, enlarged. t0 is the moment of BUS_OK.", 84) + \
    points("C2", f"After one time constant ({ms(B['tau_pre'],1)}) the rail has 63 % of the bus voltage.", f"Less than {B['dV_pre']} V are left, by hand after {ms(B['t_10'],1)}. But K2 waits: 20 ms are not over yet.", f"First current. By hand 385 V / 220 Ω = {V(B['V_on']/B['R_pre'],2)} A. The chokes round off the first microseconds.",
           "K2 closes. No current step is visible: only a fraction of a volt was left.", "10 ms later the converters may start. The current of the choke of converter A jumps to its working value.") + f"""
<p>The heat in R_PRE was {V(rC['E_pre'],2)} J, by hand {V(B['E_pre'],2)} J at 400 V. In R_INR of topic 1 it was {V(rC['E_inr'],0)} J: the large C_BUS is charged there, long before this topic starts to work.</p>
<h3>6.4 A short circuit, and a start without pre-charge</h3>
""" + graph("C3", "A short circuit of 0.1 Ω on the second rail.") + \
    points("C3", f"R_PRE limits the current to {V(y('C3',1),2)} A. The bus does not break down.", "50 ms are over and the rail is still empty: PRE_FAIL. K_PRE opens. K2 was never closed.", "BUS_OK is still 1: topic 5 keeps running. One broken converter does not stop the supply.") + \
    look("The bus falls during the first 10 ms, because in this test the relay K1 of topic 1 closes only at 10 ms. R_PRE alone takes 700 W from the bus. Later the PFC holds it, and you see the normal ripple.") + \
    graph("C4", "What R_PRE protects from: the second rail connected to the full bus at once.") + \
    points("C4", f"The film capacitors reach {V(rc['v_hard'],0)} V, by hand {V(B['V_hard'],0)} V. Their rating is {B['V_R']} V.", f"The choke current reaches {V(rc['i_hard'],1)} A. Without the choke it would be much more, and it would weld the contact of K2.") + f"""
<h3>6.5 How good is the measured value?</h3>
""" + graph("D1", "Real bus voltage and the number in the program, at full load.") + \
    points("D1", "Crest of the ripple. Both curves lie on each other: 50 µs of lag are nothing in 10 ms.", "The same moment at the tap, in millivolts. This small voltage carries all the information.") + \
    graph("D2", "The same on a slope that is 200 times faster.") + \
    points("D2", "The real bus passes this voltage.", f"The program sees it {V(t('D2',2)-t('D2',1),0)} µs later, directly after a new sample. On average over one sampling period it is {us(rD['lag'],1)}, by hand {us(rD['lag_hand'],1)}.") + f"""
<p>With all tolerances in one direction the error was {V(rD['err_max'],2)} V in the model, by hand {V(B['e_max'],2)} V. With exact parts it is {V(1e3*rD['err'],0)} mV.</p>
<h3>6.6 Overvoltage trip</h3>
""" + graph("E1", "Converter B feeds 500 W back into the bus, for example a braking motor. The other loads are off.") + \
    points("E1", "Half way. The PFC cannot help: it can only push energy into the bus, never pull it out.", f"{B['V_ovp']} V after {ms(rE['t_430'])}, by hand {ms(rE['hand'])}.", "The latch is set. TRIP_ALL stops every converter.", "RUN_AB is 0, so converter B stops feeding back. The bus stops climbing at once.") + \
    look(f"<code>PFC_RUN</code> becomes 1 only at 10 ms after the start of the run, because the relay K1 closes then. It falls to 0 with the trip.") + \
    graph("E2", "The last microseconds, enlarged. t0 is the moment when the bus passes 430 V.") + \
    points("E2", "The bus passes 430 V.", f"The tap passes the level of the comparator {V(t('E2',2),1)} µs later. This is the filter of the divider, by hand {us(B['tau_F'],1)}.", f"The trip signal, {us(rE['t_trip'],1)} after 430 V. By hand {us(B['t_ovp'],1)}. The bus has climbed {V(1e3*(rE['v_max']-430),0)} mV more.") + f"""
<h3>6.7 Switching off: the discharge</h3>
""" + graph("F1", "The plug is pulled at t1, at full load.") + \
    points("F1", f"The converters have stopped at {B['V_off']} V. The bus waits. A short mains failure would end here without a discharge.", f"60 V, {V(rF['total'],2)} s after the plug. From this moment on it counts as safe to touch.", f"The discharge starts: {V(y('F1',3),3)} A through 1 kΩ.", f"DIS_ON. The mains was missing for {B['t_wait']} s. The first {ms(rF['t_dis']-B['t_wait'],0)} are the time that topic 1 needs to see that the mains is gone.") + \
    graph("F2", "The same with a broken discharge circuit. Only the bleeder works. The model ran for the first 1.5 s; the grey line is the calculation.") + \
    points("F2", f"End of the model run. It agrees with the calculation: time constant {V(rf['tau'],1)} s, by hand {V(rf['tau_hand'],1)} s.", "After one time constant 37 % of the voltage is left. 147 V are still deadly.", "60 V, more than one and a half minutes later. This is the reason for the rule \"wait two minutes, then measure\".") + f"""
<p>R_DIS takes {V(rF['E'],0)} J in this time, by hand {V(rF['E_hand'],0)} J, and {V(rF['P'],0)} W in the first moment.</p>
<h3>6.8 A filter that oscillates</h3>
""" + graph("G1", "With the damping branch. Converter A starts with 300 W.") + \
    points("G1", f"The converter takes its current at once, the choke is slower. The film capacitor pays the difference: a dip of {V(rG['dip'],1)} V, by hand {V(rG['hand'],1)} V.", "The choke current swings over its target once.", f"After one millisecond everything is quiet. {D['P_A']} W / 400 V = {V(D['P_A']/400,2)} A.") + \
    graph("G2", "The same converter without R_D and C_D. Only the first 11.6 ms are drawn.") + \
    look(f"Nothing seems to happen for 5 ms. This is typical: the oscillation starts with a fraction of a volt and grows by the factor 2.7 every {V(1e3/rg['growth'],1)} ms.") + \
    points("G2", f"The capacitor passes its rating of {B['V_R']} V.", f"One millisecond later it is far above. The model ends at {V(rg['v_max'],0)} V. A real board would be broken before.") + \
    tab(["Quantity", "By hand", "Model"], [["frequency", f"{V(B['f_f']/1e3,2)} kHz", f"{V(rg['f']/1e3,2)} kHz"], ["growth", f"{V(B['s_un'],0)} per s, minus {V(rg['solver'],0)} per s that the solver damps", f"{V(rg['growth'],0)} per s"]], "k") + f"""
<h3>6.9 Impedance of the bus</h3>
""" + graph("H1", "How many volts does the bus move for one ampere? 0 dBΩ = 1 Ω, 20 dBΩ = 10 Ω.") + \
    points("H1", f"The softest point: {V(B['Z_max'],0)} Ω. Here the capacitor is already weak, and the voltage loop of topic 3 is still slow.", "Above 50 Hz only the capacitor counts. The line falls by a factor of 10 for a factor of 10 in frequency.") + \
    look(f"The dashed line is the size of the negative resistance of all converters together, {V(B['R_n'],0)} Ω. The blue line must stay below it everywhere. The distance is {V(B['dB_b'],0)} dB.") + f"""
<p><b>How it is measured.</b> Seven small sine waves of 0.05 A are added to the current of the LLC converter at the point <code>with_probe</code>. The model runs twice, with them and without them. The difference of the two bus voltages, divided by the current, is the impedance. On the bench a network analyser with an injection transformer does the same.</p>
<h3>6.10 Healthy or faulty? Look at the Scope</h3>
{tab(["Trace", "Healthy", "Faulty, and the usual reason"], [
 ["<code>v_bus</code>", f"400 V ± {V(B['dV_100']/2,0)} V, 100 Hz", "ripple much larger: C_BUS is old. Measure the ripple once a year and you know the capacitance"],
 ["<code>v_bus</code>", "a clean step of half a volt at 65 kHz", "a larger step: the inner resistance has grown. This often comes before the capacitance is lost"],
 ["<code>BUS_OK</code>", "one step up, stays", "goes up and down: the bus breaks down when topic 5 starts. The PFC is not ready, or its power limit is too low"],
 ["<code>i_pre</code>", f"{V(B['I_pre'],1)} A, gone after 10 ms", "stays: short circuit on the second rail, PRE_FAIL follows after 50 ms"],
 ["<code>i_pre</code>", "one pulse for each start", "no pulse at all: K_PRE or R_PRE is open. K2 must not close then, and the 10 V condition prevents it"],
 ["<code>v_A</code>", "a small dip when the converter starts", "ringing at 5 kHz that does not end: R_D or C_D is missing"],
 ["<code>v_bus_m</code>", "equal to <code>v_bus</code>, within 5 V", "a fixed error of many volts: one of the three resistors of R_H has changed its value"],
 ["<code>TRIP_BUS</code>", "0", "1: more than 430 V. Look for a motor that brakes, or for a load that was lost"],
 ["<code>i_dis</code>", "0 while the supply works", "not 0: Q_DIS is broken and closed. R_DIS gets 160 W and burns"]])}
<p>These faults are explained from the circuit. Only the short circuit, the trip, the broken discharge and the missing damping were also run in the model.</p>
"""

# ---------------------------------------------------------------- section 7
body += f"""
<h2 class="new">7. Key points and rules of thumb</h2>
<h3>Design rules</h3>
<ol>
<li><b>Hold-up time chooses the capacitor, not the ripple.</b> About 0.8 µF per watt at 400 V gives 10 V of ripple and 15 ms.</li>
<li><b>Calculate with the capacitor at the end of its life.</b> Multiply the printed value by 0.64: 20 % tolerance and 20 % loss.</li>
<li><b>Two resistances, two currents.</b> Never multiply the complete current with the resistance at 100 Hz. The result here would be {V(B['ESR_lf']*B['I_C']**2/B['P_C'],1)} times too high.</li>
<li><b>10 K less doubles the life.</b> Keep the capacitor away from the heatsink; 20 K hotter air costs three quarters of its life.</li>
<li><b>Connect a rail only when it is full.</b> Check the voltage across the contact, not only the time.</li>
<li><b>Two levels for every decision.</b> On at {B['V_on']} V, off at {B['V_off']} V. The distance must be larger than the ripple and the dip after a load step.</li>
<li><b>The trip needs its own path.</b> Tap, comparator, latch. No isolated amplifier, no filter for the converter, no program.</li>
<li><b>Every converter gets its own damped filter.</b> C_D at least four times C_F, and R_D near the characteristic impedance (here {V(B['R_d']/B['Z_f'],2)} times {S('Z','F')}).</li>
<li><b>Never trust a discharge circuit.</b> The bleeder is the reserve, the voltmeter is the proof.</li>
</ol>
<h3>Simscape pitfalls</h3>
{tab(["Pitfall", "What you see", "Cure"], [
 ["The solver damps", f"The undamped filter looks stable with the long step of the averaged runs", f"Backward Euler takes energy out of every swing. By calculation, ½ · ω² · step = {V(.5*wf**2*hav,0)} per s at 7.69 µs, more than the growth of {V(B['s_un'],0)} per s. Use <code>N_sim = 200</code> for filters: then it is only {V(.5*wf**2*h,0)} per s."],
 ["Loads that start before the relay", "The bus breaks down in the first milliseconds", "In a test that starts in the middle of the operation, let the loads start together with K1, at 10 ms."],
 ["120 kHz current with a long step", "The pulses of the LLC converter disappear or beat", "<code>bus_steps</code> uses the average current when a pulse has fewer than four steps."],
 ["RMS values", "They change with the length of the run", "Measure over whole half cycles of the mains, and start the meter after the first transient."],
 ["Algebraic loop", "Voltage gives current, current gives voltage", "One step of delay: <code>last_vb</code>, <code>last_tap</code>, <code>last_dv</code>."],
 ["Empty capacitor at the start", "A very high first current", "Give C_BUS and the filters a start voltage: <code>Down.V_bus0</code>, <code>Bus.V_out0</code>, and set <code>Bus.on_0 = 1</code>."],
 ["Opening a relay with a choke behind it", "A voltage spike of kilovolts", "K2 opens 10 ms after the converters, and D_K takes the rest of the current."]])}
"""

# ---------------------------------------------------------------- section 8
body += f"""
<h2 class="new">8. Connection guide to topic 5, Isolated Main Converter</h2>
<h3>8.1 Pin to pin</h3>
""" + fig(flow.f81().svg(), "Two power wires, the heatsink earth and three signals. Dashed lines are Simulink signals.") + f"""
<h3>8.2 Power rail handoff</h3>
{tab(["Item", "Minimum", "Normal", "Maximum", "Check in topic 5"], [
 ["Voltage <code>BUS+</code> to <code>PGND</code>", f"{B['V_off']} V, then BUS_OK = 0 (about 340 V if you follow section 5.1)", f"{V(rA['v_mean']-rA['pp']/2,0)} to {V(rA['v_mean']+rA['pp']/2,0)} V", f"{V(rE['v_max'],0)} V at the trip", "gain range of the resonant tank, 650 V switches"],
 ["Ripple, 100 Hz", "", f"{V(rA['pp'])} V peak to peak", "", "the control loop must hide it from the 48 V output"],
 ["Impedance of the bus", "", f"below {V(B['Z_max'],0)} Ω", f"at {V(B['f_max'],0)} Hz", "input resistance of the converter, minus sign!"],
 ["Current pulses", "", f"{V(Ib,2)} A average with full power", f"{V(math.pi*Ib,1)} A peak", "a film capacitor directly at the two switches"],
 ["Power", "0 W", f"{V(D['P_w'][0],0)} W while A and B run", f"{V(Pb,0)} W alone", "transformer, switches"],
 ["Time after BUS_OK", "0 ms", "soft start of the converter", f"30 ms, then A and B start too", "do not take the full power in the first milliseconds"],
 ["Without mains", f"{ms(rb['t_hold'])}, old capacitor", ms(rB["t_hold"]), "", "hold the 48 V until BUS_OK falls"]])}
<h3>8.3 Grounds</h3>
{tab(["Ground", "What it is", "Rule"], [["PGND", "minus pole of C_BUS, 0 V of the bus and of the mains side", "all high-frequency currents meet at the minus pole of C_BUS. Keep the loop C_BUS, upper switch, lower switch as small as possible"], ["SGND", "0 V of the 48 V side and of its controller", "starts behind the isolation barrier. The only bridges to PGND are the transformer, the isolated amplifier, the gate isolators and one Y capacitor"], ["PE", "heatsink and case", "never connect it to PGND"]], "k")}
<h3>8.4 Control and logic handoff</h3>
{tab(["Signal", "Type", "Sample time", "Meaning", "What topic 5 must do"], [
 ["<code>BUS_OK</code>", "double, 0 or 1", "every solver step", "the bus may be used", "EN: start the soft start with 1, stop with 0"],
 ["<code>TRIP_ALL</code>", "double, 0 or 1", "every solver step", "fault, latched", "all gates off at once, by hardware"],
 ["<code>v_bus_m</code>", "double, V", us(Ts), f"measured bus voltage, {V(rD['lag']*1e6,0)} µs late, error below {V(B['e_max'],1)} V", "feedforward of the switching frequency"],
 ["<code>RUN_AB</code>", "double, 0 or 1", "every solver step", "converters A and B run", "for topics 6 and 9, not used here"],
 ["<code>DIS_ON</code>", "double, 0 or 1", us(Ts), "active discharge works", "no gate pulse may come in this time"]])}
<h3>8.5 Seven steps without an error</h3>
<ol>
<li>Run <code>init_High_Voltage_Bus</code> first. It calls the scripts of topics 1 to 3 and <code>startup_init</code>.</li>
<li>In a copy of the model, replace <code>DOWN_T05_LLC</code> by the new topic 5 block. Keep <code>DOWN_T06_T09_Converters</code> as a second load.</li>
<li>Connect <code>BUS_LLC</code> → <code>BUS+</code> and <code>PGND</code> → <code>PGND</code>. Do not add another bus capacitor.</li>
<li>The new secondary side needs its own Electrical Reference, because it is isolated. The primary side must not get a second one.</li>
<li>Connect <code>BUS_OK</code> to EN and <code>TRIP_ALL</code> to TRIP.</li>
<li>Set the share of the power: <code>Down.P_wA</code> and <code>Down.P_wB</code> to 0 if topic 5 gets the full {V(Pb,0)} W.</li>
<li>Run <code>test_T04_High_Voltage_Bus</code> again. All {NCHK} checks must still pass.</li>
</ol>

<h2>9. Future improvements</h2>
<h3>Hardware</h3>
{tab(["Upgrade", "Gain", "Price"], [
 ["Lower stop level, 340 V", f"{V(1e3*B['C_end']*(Vo**2-340**2)/(2*Pb),1)} ms instead of {V(1e3*B['t_end'],1)} ms at the end of life", "topic 5 needs a wider gain range"],
 ["Two capacitors of 470 µF", f"{V(1e3*.64*940e-6*(Vo**2-350**2)/(2*Pb),1)} ms at the end of life; half of the current in each", "more area; lower height"],
 ["Film capacitor of some µF beside C_BUS", "takes the fast currents, C_BUS stays cooler", "one more part, and its own resonance with the wiring"],
 ["Solid-state switch instead of K2", "no contact, reacts in microseconds, can also cut a short circuit while running", "conduction loss, gate supply"],
 ["Brake chopper", "a resistor takes the energy of a braking motor before the trip at 430 V", "MOSFET, resistor, and its own temperature check"]])}
<h3>Control and simulation</h3>
{tab(["Upgrade", "Gain"], [
 ["Capacitance from the ripple", "the program knows power and ripple, so it can calculate C_BUS and warn before the hold-up time is lost"],
 ["Life counter", "add up the hours with the present temperature, not with the worst one"],
 ["Comparator with a second threshold", "a warning at 420 V lets topic 9 brake less before the trip comes"],
 ["Real converters", "replace the constant-power loads by the switched models of topics 5, 6 and 9 and measure the impedance again"],
 ["Automatic tolerance runs", "all values at their limits, many runs, one table of the worst results"]], "k")}
<h3>Sources</h3>
<ul><li>C_BUS: TDK, data sheet of the series B43547, <a href="https://www.tdk-electronics.tdk.com/inf/20/30/db/aec/B43547.pdf">B43547.pdf</a></li>
<li>Isolated amplifier: Texas Instruments, data sheet AMC1311B, SBAS786C, <a href="https://www.ti.com/lit/ds/symlink/amc1311.pdf">amc1311.pdf</a></li>
<li>Damping: Texas Instruments, "Input Filter Design for Switching Power Supplies", SNVA538, <a href="https://www.ti.com/lit/an/snva538/snva538.pdf">snva538.pdf</a></li></ul>
<h3>What this guide does not prove</h3>
<ul><li>The temperature and the life of C_BUS use two rules of thumb. Use the tool of the manufacturer before you order.</li>
<li>The ESR is constant here. In reality it is much higher in the cold, and it grows with age.</li><li>The converters take ideal constant power. A real one does so only below the crossover of its own control loop.</li><li>The relays do not bounce, and their coils have no delay. The 10 ms after K2 are there for this.</li>
<li>The wiring of the bus has no inductance here. It decides about voltage spikes at the switches of topics 3 and 5.</li><li>The bleeder ran for 1.5 s; the time to 60 V is calculated from its measured time constant.</li><li>No creepage distances, no EMI, no safety approval were examined. Nothing was measured on hardware.</li></ul>
"""
gk.publish(body + et.annex("T04"), "Topic 4: High-Voltage DC Bus", "PowerSupply, topic 4: High-Voltage DC Bus, revision A", "T04_High_Voltage_Bus_RevA")
