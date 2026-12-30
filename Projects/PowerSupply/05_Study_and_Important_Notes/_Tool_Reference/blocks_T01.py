"""Block-by-block tables of topic 1. Hand values against trace_P.json (full load), trace_A.json (switch-on) and trace_D.json (mains lost)."""
import math
import block_kit as bk
bk.setup("T01")
A, S_ = bk.M["val"]["AcIn"], bk.M["val"]["SimCtrl"]; w = 2 * math.pi * 50; T = 0.7825
N1, N2, N3, N4, N5, N6, UP, DN = "N1_Mains_Impedance", "N2_Fuse_Surge_Inrush", "N3_X_Capacitor_Discharge", "N4_EMI_Filter", "N5_Sensing_Zero_Crossing", "N6_Lockout_Brownout_Dropout", "UP_Utility_Grid", "DOWN_T02_Bridge_T03_PFC_T04_Bus"
u = lambda s, n: bk.See(s, "P")(n)
P45 = "full load at 85 V, 45° after the zero crossing"
grid = 85 + A["P_in"] / 85 * (A["R_L"] + A["R_N"])
cab = lambda c: lambda s: (c, s)

R = {}
R[UP] = [
 ("t", "gives the time", "[T|s]", "t", "s"), ("Sine", "√2 · sin(2π · 50 Hz · t); at 45° the sine is 1/√2", "√(2) · √(0.5)", "Sine", ""),
 ("V_rms_of_t", "table: time in, RMS voltage out. The test sets 85 V plus the drop of the wires", "[85|V] + [AcIn.I_rms|A] · [AcIn.R_L + AcIn.R_N|Ω]", "V_rms_of_t", "V"),
 ("v_mains", "multiplies both", "[s('Sine')] · [s('V_rms_of_t')|V]", "v_mains", "V"), ("Surge", "step of 0 V, no surge in this run", "0", "Surge", "V"), ("Shape_1_2_50us", "turns a step into the 1.2/50 µs pulse", "0", "Shape_1_2_50us", "V"),
 ("v_total", "adds mains and surge", "[s('v_mains')|V] + 0", "v_total", "V"), ("S2PS_v, V_grid", "the number becomes a real voltage of L against N", "[s('v_total')|V]", "V_grid.v", "V"),
 ("Plug_of_t, S2PS_plug", "1 = the plug is in", "1", "Plug_of_t", "yes/no"), ("Plug", "closed contact: resistance · current", "[Grid.R_plug|Ω] · [s('Plug.i')|A]", "Plug.v", "V"),
 ("PE_ground", "the zero point of the whole network", "0", "PE_ground.V.v", "V"), ("Solver", "sets the time step of the network; it has no voltage and no current", "0", 0, "")]
R[N1] = [
 ("R_L", "resistance · current", "[AcIn.R_L|Ω] · [s('R_L.i')|A]", "R_L.v", "V"), ("L_L", "inductance · slope of the current", "[AcIn.L_L|H] · [d('L_L.i')|A/s]", "L_L.v", "V", .02),
 ("R_N", "the same current returns", "[AcIn.R_N|Ω] · [s('R_N.i')|A]", "R_N.v", "V"), ("L_N", "inductance · slope of the current", "[AcIn.L_N|H] · [d('L_N.i')|A/s]", "L_N.v", "V", .02)]
R[N2] = [
 ("F1", "fuse: resistance · current", "[AcIn.R_fuse|Ω] · [s('F1.i')|A]", u(N2, "F1.p.v") - u(N2, "F1.n.v"), "V"), ("I_AC, PS2S_i", "current sensor and converter: ampere in, number out", "[s('F1.i')|A]", "PS2S_i", "A"),
 ("RV1", "below 700 V only leakage and its capacitance: v / R_off + C · slope of v", "[s('RV1.v')|V] / [AcIn.R_off|Ω] + [0.4e-9|F] · [d('RV1.v')|V/s]", "RV1.i", "A", 2e-7), ("I_RV1, PS2S_imov", "sensor and converter", "[s('RV1.i')|A]", "PS2S_imov", "A"),
 ("K1", "closed relay: resistance · current", "[AcIn.R_K1|Ω] · [s('K1.i')|A]", "K1.v", "V"), ("K1_Driver", "makes the switch command 1 from K1_ON", "1", "K1.vT", "yes/no"), ("R_INR", "it lies beside the closed relay, so almost no current: v / R", "[s('K1.v')|V] / [AcIn.R_inr|Ω]", "R_INR.i", "A")]
R[N3] = [
 ("V_X, PS2S_vx", "voltage sensor and converter: L_2 minus N_2", "[s('V_X.p.v')|V] − [s('V_X.n.v')|V]", "PS2S_vx", "V"), ("R_DIS", "voltage / resistance", "[s('R_DIS.v')|V] / [AcIn.R_dis|Ω]", "R_DIS.i", "A"),
 ("C_X2", "capacitance · slope of the voltage", "[AcIn.C_x2|F] · [d('C_X2.vc')|V/s]", "C_X2.i", "A", 6e-4)]
R[N4] = [
 ("L3", "both windings carry the same current, line and return. Only the stray part (1 − k) · L counts, plus the wire", "(1 − [AcIn.k_cm]) · [AcIn.L_cm|H] · [d('L3.M.i1')|A/s] + [AcIn.R_cm|Ω] · [s('L3.M.i1')|A]", "L3.M.v1", "V", 2e-3),
 ("L2", "inductance · slope of the current, plus the wire", "[AcIn.L_dm|H] · [d('L2.i')|A/s] + [AcIn.R_dm|Ω] · [s('L2.i')|A]", "L2.v", "V", 5e-3), ("C_X1", "capacitance · slope of the voltage", "[AcIn.C_x1|F] · [d('C_X1.vc')|V/s]", "C_X1.i", "A", 6e-4),
 ("C_XD", "capacitance · slope of the voltage", "[AcIn.C_xd|F] · [d('C_XD.vc')|V/s]", "C_XD.i", "A", 1.4e-3), ("R_XD", "the current of C_XD · resistance", "[s('C_XD.i')|A] · [AcIn.R_xd|Ω]", "R_XD.v", "V"),
 ("C_Y1", "L to earth: capacitance · slope", "[AcIn.C_y|F] · [d('C_Y1.vc')|V/s]", "C_Y1.i", "A", 6e-6), ("C_Y2", "N to earth: almost no voltage, almost no current", "[AcIn.C_y|F] · [d('C_Y2.vc')|V/s]", "C_Y2.i", "A", 6e-6)]
k1, k2 = math.floor(T / S_["Ts_ctrl"]), math.floor(T / A["Ts_rms"])
R[N5] = [
 ("V_AC", "voltage sensor: potential of L_4 minus potential of N_4", "[s('V_AC.p.v')|V] − [s('V_AC.n.v')|V]", "V_AC.V", "V"), ("PS2S_vac", "the voltage becomes a number, unit V", "[s('V_AC.V')|V]", "PS2S_vac", "V"),
 ("K_div", "Gain: input · K_div. This is the small voltage at the controller pin", "[s('PS2S_vac')|V] · [AcIn.K_div]", "K_div", "V"),
 ("RC_filter", "1 / (τ_f·s + 1): the output follows the input with a delay. Output = input − τ_f · slope of the output", "[s('K_div')|V] − [AcIn.tau_f|s] · [d('RC_filter')|V/s]", "RC_filter", "V"),
 ("ADC_range", "Saturation: cuts everything above +1.65 V and below −1.65 V. Here nothing is cut", "max(−1.65, min(1.65, [s('RC_filter')|V]))", "ADC_range", "V"),
 ("ADC_sample", f"Zero-Order Hold: keeps the value of its last step. Step number {k1} was {(T - k1 * S_['Ts_ctrl']) * 1e6:.1f} µs ago", "[s('ADC_range')|V] − [T - k1*SimCtrl.Ts_ctrl|s] · [d('RC_filter')|V/s]", "ADC_sample", "V"),
 ("ADC_12bit", "Quantizer: rounds to whole steps of LSB", "[s('ADC_sample')|V] / [AcIn.LSB|V] = [s('ADC_sample')/AcIn.LSB] → [round(s('ADC_sample')/AcIn.LSB)] steps · [AcIn.LSB|V] ⇒ round([s('ADC_sample')|V] / [AcIn.LSB|V]) · [AcIn.LSB|V]", "ADC_12bit", "V"),
 ("to_volts", "Gain: divides by K_div again, so v_ac is in volts of the mains", "[s('ADC_12bit')|V] / [AcIn.K_div]", "to_volts", "V"),
 ("ZC_detector", "Relay: 1 above +5 V, 0 below −5 V, between them it does not change", "[s('to_volts')|V] &gt; [AcIn.V_zc|V] → 1 ⇒ [int(s('to_volts') > AcIn.V_zc)]", "ZC_detector", "yes/no"),
 ("RMS_sample", f"Zero-Order Hold with ten times the step: its last sample was {(T - k2 * A['Ts_rms']) * 1e6:.1f} µs ago. The converter had this many steps then; one step is LSB / K_div", "([s('RC_filter')|V] − [T - k2*AcIn.Ts_rms|s] · [d('RC_filter')|V/s]) / [AcIn.LSB|V] = [(s('RC_filter') - (T - k2*AcIn.Ts_rms)*d('RC_filter'))/AcIn.LSB] → [round((s('RC_filter') - (T - k2*AcIn.Ts_rms)*d('RC_filter'))/AcIn.LSB)] steps · [AcIn.LSB/AcIn.K_div|V] ⇒ round(([s('RC_filter')|V] − [T - k2*AcIn.Ts_rms|s] · [d('RC_filter')|V/s]) / [AcIn.LSB|V]) · [AcIn.LSB/AcIn.K_div|V]", "RMS_sample", "V", 1e-6),
 ("square", "Product: the value · itself", "([s('RMS_sample')|V])²", "square", "V²"),
 ("half_cycle_mean", "FIR filter: mean of the last 65 squares. By hand: 85 V minus the drop from the socket to the sensor, squared", "([85|V] − [AcIn.I_rms|A] · [AcIn.R_fuse + AcIn.R_K1 + 2*AcIn.R_cm + AcIn.R_dm|Ω])²", "half_cycle_mean", "V²", 40),
 ("root", "Sqrt: this is V_RMS", "√([s('half_cycle_mean')|V²])", "root", "V")]
R[DN] = [
 ("D1", "conducts: Vf + Rf · i", "[Boost.Vf_br|V] + [Boost.Rf_br|Ω] · [s('D1.i')|A]", "D1.v", "V"), ("D4", "the same current returns through D4", "[Boost.Vf_br|V] + [Boost.Rf_br|Ω] · [s('D4.i')|A]", "D4.v", "V"),
 ("D2, D3", "block: voltage · 10 nS (library value)", "[s('D2.v')|V] · [1e-8|S]", "D2.i", "A"), ("C_IN", "capacitance · slope of the voltage", "[Down.C_in|F] · [d('C_IN.vc')|V/s]", "C_IN.i", "A", 5e-4), ("C_par", "capacitance · slope of the voltage", "[Down.C_par|F] · [d('C_par.vc')|V/s]", "C_par.i", "A", 6e-9),
 ("V_RECT, PS2S_vr", "sensor and converter: voltage behind the bridge", "[s('C_IN.v')|V]", "PS2S_vr", "V"), ("filter_vr", "input − τ_s · slope", "[s('PS2S_vr')|V] − [Down.tau_s|s] · [d('PS2S_vr')|V/s]", "filter_vr", "V"),
 ("V_BUS, PS2S_vb", "sensor and converter: bus voltage", "[s('C_BUS.v')|V]", "PS2S_vb", "V"), ("filter_vb, sample_vb", "smooth and hold the bus voltage", "[s('PS2S_vb')|V]", "sample_vb", "V"),
 ("V_ref", "the wanted bus voltage", "[Specs.Vout_bus|V]", "V_ref", "V"), ("error", "Sum with + −", "[s('V_ref')|V] − [s('sample_vb')|V]", "error", "V"), ("Kp", "Gain", "[Ctrl.Kp|W/V] · [s('error')|V]", "Kp", "W"), ("Ki", "Gain", "[Ctrl.Ki|W/(V·s)] · [s('error')|V]", "Ki", "W/s"),
 ("Integral", "adds Ki · time. In the last 0.2 ms it grew by", "[d('Ki')*0 + s('Ki')|W/s] · [2e-4|s]", (bk.run("P")[f"{DN}__Integral__1"][1] - bk.run("P")[f"{DN}__Integral__1"][2]), "W", .04), ("P_sum", "Sum: power that the loop asks for", "[s('Kp')|W] + [s('Integral')|W]", "P_sum", "W"),
 ("P_limit", "Saturation at 1200 W: the loop stands at its limit at this moment", "min([s('P_sum')|W], [AcIn.P_lim|W])", "P_limit", "W"), ("V_rms_min", "V_RMS, but never below 40 V", "max([s('V_RMS')|V], [Down.V_rms_lo|V])", "V_rms_min", "V"),
 ("g", "Product with * / /: power / V_RMS²", "[s('P_limit')|W] / ([s('V_rms_min')|V])²", "g", "S"), ("g_on", "· PFC_EN", "[s('g')|S] · [s('PFC_EN')|yes/no]", "g_on", "S"), ("off", "NOT PFC_EN; 1 would hold the Integral at 0", "1 − [s('PFC_EN')|yes/no]", "off", "yes/no"),
 ("i_in, S2PS_in, PFC_in", "the input current follows the voltage, so the PFC looks like a resistor", "[s('g_on')|S] · [s('filter_vr')|V]", "PFC_in.i", "A"), ("p_in", "Product: input power now", "[s('i_in')|A] · [s('filter_vr')|V]", "p_in", "W"),
 ("eta", "Gain: what is left after the losses", "[s('p_in')|W] · [Down.eta]", "eta", "W"), ("V_bus_min", "bus voltage, but never below 50 V", "max([s('filter_vb')|V], [Down.V_bus_lo|V])", "V_bus_min", "V"), ("i_out, S2PS_out, PFC_out", "power / bus voltage", "[s('eta')|W] / [s('V_bus_min')|V]", "PFC_out.i", "A"),
 ("Load_385_350", "Relay: 1 above 385 V, 0 below 350 V", "[s('V_bus_min')|V] &gt; 385 V → 1 ⇒ [int(s('V_bus_min') > 385)]", "Load_385_350", "yes/no"), ("P_load", "Gain: load power when on", "[s('Load_385_350')|yes/no] · [Down.P_load|W]", "P_load", "W"), ("i_load, S2PS_load, Load", "power / bus voltage", "[s('P_load')|W] / [s('V_bus_min')|V]", "Load.i", "A"),
 ("C_BUS", "what comes in minus what goes out", "[s('PFC_out.i')|A] − [s('Load.i')|A]", "C_BUS.i", "A"), ("D6", "blocks, the bus is higher than the rectified voltage", "[s('V_RECT.V')|V] − [s('V_BUS.V')|V]", "D6.v", "V"),
 ("cm_noise, S2PS_cm, I_CM", "off, amplitude 0", "0", "I_CM.i", "A"), ("dm_noise, S2PS_dm, I_DM", "off, amplitude 0", "0", "I_DM.i", "A")]


def build(n): return bk.build(n, bk.order(R[n]) if n in R else [r[0] for r in LOGIC])
def check(n, moment=P45): return bk.check(n, "P", moment, R[n], T=T, k1=k1, k2=k2, int=int)


# ---------------------------------------------------------------- [N6]: logic at five moments
WHEN = [("100 ms<br>waiting", "A", 0), ("225 ms<br>K1 closed", "A", 1), ("300 ms<br>running", "A", 2), ("709 ms<br>mains gone 9 ms", "D", 0), ("725 ms<br>gone 25 ms", "D", 1)]
half = S_["Ts_ctrl"] / 2; pk, pd = A["V_pk_max"], math.sqrt(2) * 232
TIME = [                                                                  # (block, column, text, formula)
 ("Good_timer", 0, "AC_GOOD became 1 at 12.46 ms (V_RMS passed 82 V, read from the model)", "[0.1|s] − [12.462e-3|s]"), ("Good_timer", 1, "the same start", "[0.225|s] − [12.462e-3|s]"), ("Good_timer", 2, "the same start", "[0.3|s] − [12.462e-3|s]"),
 ("Dropout_timer", 1, "|v| fell below 50 V shortly before the zero crossing at 225 ms: arcsin(50 V / 374.8 V) / 2πf, minus the delay of filter and sampling", "asin([50|V] / [pk|V]) / [w] − [33e-6|s] − [half|s]"),
 ("Dropout_timer", 3, "the last half wave fell below 50 V before 700 ms; then 9 ms without mains", "[9e-3|s] + asin([50|V] / [pd|V]) / [w] − [33e-6|s] − [half|s]"), ("Dropout_timer", 4, "the same start, 25 ms", "[25e-3|s] + asin([50|V] / [pd|V]) / [w] − [33e-6|s] − [half|s]"),
 ("Unplug_timer", 0, "last crossing at 95 ms. It is seen later: 5 V hysteresis, 33 µs filter, and R_INR with the X capacitors", "[5e-3|s] − asin([5|V] / [pk|V]) / [w] − [33e-6|s] − [22|Ω] · [4.2e-6|F] − [half|s]"),
 ("Unplug_timer", 1, "last crossing at 215 ms, K1 was still open", "[10e-3|s] − asin([5|V] / [pk|V]) / [w] − [33e-6|s] − [22|Ω] · [4.2e-6|F] − [half|s]"), ("Unplug_timer", 2, "last crossing at 295 ms, K1 closed, so no R_INR", "[5e-3|s] − asin([5|V] / [pk|V]) / [w] − [33e-6|s] − [half|s]"),
 ("Unplug_timer", 3, "last crossing at 690 ms", "[19e-3|s] − asin([5|V] / [pd|V]) / [w] − [33e-6|s] − [half|s]"), ("Unplug_timer", 4, "last crossing at 690 ms", "[35e-3|s] − asin([5|V] / [pd|V]) / [w] − [33e-6|s] − [half|s]"),
 ("Relay_timer", 1, "ok became 1 at 212.5 ms. K1 waits for the next crossing at 215 ms, seen 0.17 ms later", "[10e-3|s] − asin([5|V] / [pk|V]) / [w] − [33e-6|s] − [22|Ω] · [4.2e-6|F] − [half|s]"), ("Relay_timer", 2, "the same start, 75 ms later", "[85e-3|s] − asin([5|V] / [pk|V]) / [w] − [33e-6|s] − [22|Ω] · [4.2e-6|F] − [half|s]")]
HAND = {(b, c): bk.formula(f, dict(pk=pk, pd=pd, half=half, w=w)) for b, c, _, f in TIME}
timer = lambda b: lambda s, i: HAND.get((b, i), ("", 0))[1]
yes = lambda c: float(bool(c))
LOGIC = [
 ("size", "Abs: |v_ac|", lambda s, i: abs(s("v_ac")), "V"), ("above_V_live", "size &gt; 50 V?", lambda s, i: yes(s("size") > 50), "yes/no"), ("one_a", "input 1 of the timer: it counts seconds", lambda s, i: 1, "yes/no"),
 ("Dropout_timer", "time since |v| was above 50 V; reset while above_V_live is 1", timer("Dropout_timer"), "s", 3e-5), ("not_lost", "timer &lt; 10 ms?", lambda s, i: yes(s("Dropout_timer") < .01), "yes/no"),
 ("one_b", "input 1 of the timer", lambda s, i: 1, "yes/no"), ("Unplug_timer", "time since the last zero crossing; reset at every change of half_wave", timer("Unplug_timer"), "s", 3e-5), ("has_crossings", "timer &lt; 20 ms?", lambda s, i: yes(s("Unplug_timer") < .02), "yes/no"),
 ("Brownout_82_75", "Relay: 1 when V_RMS passes 82 V, 0 when it falls below 75 V", lambda s, i: yes(s("V_RMS") > 82), "yes/no"), ("Too_high_275_270", "Relay: 0 above 275 V, 1 again below 270 V", lambda s, i: yes(s("V_RMS") < 270), "yes/no"),
 ("AC_GOOD", "AND of the four conditions", lambda s, i: yes(s("not_lost") and s("has_crossings") and s("Brownout_82_75") and s("Too_high_275_270")), "yes/no"), ("not_good", "NOT AC_GOOD", lambda s, i: 1 - s("AC_GOOD"), "yes/no"), ("one_c", "input 1 of the timer", lambda s, i: 1, "yes/no"),
 ("Good_timer", "time since AC_GOOD became 1; reset while not_good is 1", timer("Good_timer"), "s", 3e-5), ("good_200ms", "timer ≥ 200 ms?", lambda s, i: yes(s("Good_timer") >= .2), "yes/no"), ("ok", "good_200ms AND AC_GOOD; this is AC_OK", lambda s, i: yes(s("good_200ms") and s("AC_GOOD")), "yes/no"),
 ("last_half_wave", "Unit Delay: half_wave one step ago", lambda s, i: s("half_wave"), "yes/no"), ("crossing", "half_wave ≠ last_half_wave; 1 for one step", lambda s, i: yes(s("half_wave") != s("last_half_wave")), "yes/no"), ("last_K1", "Unit Delay: K1 one step ago", lambda s, i: s("K1"), "yes/no"),
 ("at_crossing", "Switch: at a crossing it takes ok, else it keeps last_K1", lambda s, i: s("ok") if s("crossing") else s("last_K1"), "yes/no"), ("K1", "ok AND at_crossing: closes at a crossing, opens at once", lambda s, i: yes(s("ok") and s("at_crossing")), "yes/no"), ("K1_off", "NOT K1", lambda s, i: 1 - s("K1"), "yes/no"),
 ("one_d", "input 1 of the timer", lambda s, i: 1, "yes/no"), ("Relay_timer", "time since K1 closed; reset while K1_off is 1", timer("Relay_timer"), "s", 3e-5), ("closed_20ms", "timer ≥ 20 ms?", lambda s, i: yes(s("Relay_timer") >= .02), "yes/no"), ("run", "closed_20ms AND K1; this is PFC_EN", lambda s, i: yes(s("closed_20ms") and s("K1")), "yes/no"),
 ("num_1", "true/false → 1/0, goes to AC_OK", lambda s, i: s("ok"), "yes/no"), ("num_2", "goes to K1_ON", lambda s, i: s("K1"), "yes/no"), ("num_3", "goes to PFC_EN", lambda s, i: s("run"), "yes/no")]


def logic():
    inp = [(n, t, None, un) for n, t, un in (("v_ac", "input from [N5]", "V"), ("half_wave", "input from [N5]", "yes/no"), ("V_RMS", "input from [N5]", "V"))]
    t = bk.states(N6, WHEN, inp + LOGIC, f"Check <code>{N6}</code>: switch-on at 265 V (first three moments) and mains lost at 700 ms, 230 V (last two). Every value is from the model; the rule in column 2 gives the same value")
    q = "".join(f"<tr><td><b>{bk.names([b])}</b></td><td>{WHEN[c][0].split('<')[0]}</td><td>{x}</td><td>{HAND[b, c][0].replace('asin', 'arcsin')}</td><td>{bk.Q(HAND[b, c][1], 's')}</td><td>{bk.Q(bk.See(N6, WHEN[c][1])(b, WHEN[c][2]), 's')}</td></tr>" for b, c, x, f in TIME)
    return t + '<table class="ck tm"><caption>The four timers of [N6] by hand</caption><thead><tr>' + "".join(f"<th>{x}</th>" for x in ("Timer", "Moment", "Why", "With numbers", "By hand", "Model")) + f"</tr></thead><tbody>{q}</tbody></table>"
