"""Block-by-block tables of topic 2. Hand values against trace_B (diode bridge, full load), H and W (half wave, centre tap), Y (thyristors) and M (active bridge)."""
import math
import block_kit as bk
bk.setup("T02")
F, A, S_ = bk.M["val"]["Fe"], bk.M["val"]["AcIn"], bk.M["val"]["SimCtrl"]
N1, N2, N3, N4, N5, N6, DN = "N1_Half_and_Full_Wave", "N2_Diode_Bridge", "N3_Capacitor_Filter", "N4_Power_Factor_Harmonics", "N5_Thyristor_Bridge", "N6_Active_Bridge", "DOWN_T03_PFC_T04_Bus"
FULL = "full load at 85 V, 45° after the zero crossing"; BENCH = "230 V, load 100 Ω, "
dio = lambda n: ("[Fe.Vf|V] + [Fe.Rf|Ω] · [s('%s.i')|A]" % n, n + ".v", "V")
block = lambda n: ("[s('%s.v')|V] · [1e-8|S]" % n, n + ".i", "A")
sw = lambda n: ("[Fe.R_link|Ω] · [s('%s.i')|A]" % n, n + ".v", "V")
C = {}
C[N1] = [("mode 1, half wave: " + BENCH + "45° after the zero crossing", "H", [
 ("is_mode_1, Link_Driver_1", "Fe.mode = 1 → 1, so J1 and J2 close", "1", "is_mode_1", "yes/no"), ("is_mode_2, Link_Driver_2", "0, so J3 stays open", "0", "is_mode_2", "yes/no"),
 ("J1", "closed link: resistance · current", *sw("J1")), ("J2", "the same current returns", *sw("J2")), ("D11", "conducts: Vf + Rf · i", *dio("D11")), ("V_D11, PS2S_1", "sensor and converter", "[s('D11.v')|V]", "PS2S_1", "V"),
 ("J3", "open link: voltage · G_link", "[s('J3.v')|V] · [Fe.G_link|S]", "J3.i", "A"), ("D13", "blocks: voltage · 10 nS (library value)", *block("D13"))]),
 ("mode 2, full wave with centre tap: " + BENCH + "45°", "W", [
 ("J3", "closed link: resistance · current", *sw("J3")), ("T11a", "Ideal Transformer: output voltage = input voltage / n", "[s('T11a.v1')|V] / [Fe.n_T]", "T11a.v2", "V"), ("T11a", "output current = input current · n", "−[s('T11a.i1')|A] · [Fe.n_T]", "T11a.i2", "A"),
 ("T11b", "second half of the winding, the same voltage", "[s('T11b.v1')|V] / [Fe.n_T]", "T11b.v2", "V"), ("D12", "conducts: Vf + Rf · i", *dio("D12")), ("V_D12, PS2S_2", "sensor and converter", "[s('D12.v')|V]", "PS2S_2", "V"),
 ("D13", "blocks both halves together, minus the drop of D12. This is the high reverse voltage of the centre tap", "−([s('T11a.v2')|V] + [s('T11b.v2')|V] − [s('D12.v')|V])", "D13.v", "V")])]
C[N2] = [("mode 3, " + FULL, "B", [
 ("is_mode_3, Link_Driver_3", "Fe.mode = 3 → 1, so J4 and J5 close", "1", "is_mode_3", "yes/no"), ("J4", "closed link: resistance · current", *sw("J4")), ("D1", "conducts: Vf + Rf · i", *dio("D1")), ("I_D1, PS2S_1", "current sensor and converter", "[s('D1.i')|A]", "PS2S_1", "A"), ("V_D1, PS2S_2", "voltage sensor and converter", "[s('D1.v')|V]", "PS2S_2", "V"),
 ("D4", "the same current returns", *dio("D4")), ("J5", "closed link", *sw("J5")), ("D2", "blocks: voltage · 10 nS (library value)", *block("D2")), ("D3", "blocks", *block("D3"))])]
C[N3] = [(FULL, "B", [
 ("I_RECT, PS2S_i", "sensor and converter: C_IN and the PFC together", "[s('C_IN.i')|A] + [%r|A]" % bk.run("B")[DN + ".PFC_in.i"][0], "PS2S_i", "A"), ("C_IN", "capacitance · slope of the voltage", "[Fe.C_in|F] · [d('C_IN.vc')|V/s]", "C_IN.i", "A", 5e-4),
 ("use_C_F, Link_Driver_10", "Fe.use_CF = 0, so J10 is open", "[Fe.use_CF]", "use_C_F", "yes/no"), ("J10", "open link: voltage · G_link", "[s('J10.v')|V] · [Fe.G_link|S]", "J10.i", "A"), ("C_F", "gets only the leakage of J10", "[s('J10.i')|A]", "C_F.i", "A"),
 ("V_RECT, PS2S_v", "sensor and converter", "[s('C_IN.v')|V]", "PS2S_v", "V"), ("C_HS", "capacitance · slope of PGND against earth", "[Fe.C_hs|F] · [d('C_HS.vc')|V/s]", "C_HS.i", "A", 6e-9)])]
mean = "mean of the last 200 products"
C[N4] = [(FULL, "B", [
 ("I_IN, PS2S_i, i_sample", "current sensor, converter, one sample every 0.1 ms", "[s('I_IN.I')|A]", "i_sample", "A"), ("V_IN, PS2S_v, v_sample", "the same for the voltage", "[s('V_IN.V')|V]", "v_sample", "V"),
 ("v_v", "voltage · voltage", "([s('v_sample')|V])²", "v_v", "V²"), ("mean_v_v", mean + ". By hand: (85 V minus the drop of the input parts) squared", "([85|V] − [AcIn.I_rms|A] · [AcIn.R_fuse + AcIn.R_K1 + 2*AcIn.R_cm + AcIn.R_dm|Ω])²", "mean_v_v", "V²", 40), ("V_rms", "Sqrt", "√([s('mean_v_v')|V²])", "V_rms", "V"),
 ("i_i", "current · current", "([s('i_sample')|A])²", "i_i", "A²"), ("mean_i_i", mean + ". By hand: RMS current of topic 1, squared", "([AcIn.I_rms|A])²", "mean_i_i", "A²", 1.5), ("I_rms", "Sqrt", "√([s('mean_i_i')|A²])", "I_rms", "A"),
 ("i_v", "current · voltage", "[s('i_sample')|A] · [s('v_sample')|V]", "i_v", "W"), ("mean_i_v", mean + ". By hand: input power minus the heat in the input parts", "[AcIn.P_in|W] − ([AcIn.I_rms|A])² · [AcIn.R_fuse + AcIn.R_K1 + 2*AcIn.R_cm + AcIn.R_dm|Ω]", "mean_i_v", "W", 6),
 ("S, S_min", "apparent power, never below 1 VA", "[s('V_rms')|V] · [s('I_rms')|A]", "S_min", "VA"), ("P_by_S", "Product with * /: this is the power factor", "[s('mean_i_v')|W] / [s('S_min')|VA]", "P_by_S", ""),
 ("sin_1", "sine of the mains frequency, height 1", "√(0.5)", "sin_1", ""), ("cos_1", "the same, 90° earlier", "√(0.5)", "cos_1", ""), ("i_sin", "current · sine", "[s('i_sample')|A] · [s('sin_1')]", "i_sin", "A"), ("i_cos", "current · cosine", "[s('i_sample')|A] · [s('cos_1')]", "i_cos", "A"),
 ("mean_i_sin", mean + ". A pure sine gives its RMS value / √2", "[s('I_rms')|A] / √(2)", "mean_i_sin", "A", .02), ("mean_i_cos", mean + ". Nearly 0, because current and voltage are in phase", "0", "mean_i_cos", "A", .05),
 ("sin_sq", "square", "([s('mean_i_sin')|A])²", "sin_sq", "A²"), ("cos_sq", "square", "([s('mean_i_cos')|A])²", "cos_sq", "A²"), ("sum_sq", "Sum", "[s('sin_sq')|A²] + [s('cos_sq')|A²]", "sum_sq", "A²"), ("I1_sq, I1_min", "· 2: square of the 50 Hz current", "2 · [s('sum_sq')|A²]", "I1_min", "A²"),
 ("rest_sq, no_neg", "all harmonics: total minus 50 Hz part, never negative", "[s('mean_i_i')|A²] − [s('I1_sq')|A²]", "no_neg", "A²"), ("ratio", "harmonics / 50 Hz part", "[s('no_neg')|A²] / [s('I1_min')|A²]", "ratio", ""), ("root", "Sqrt", "√([s('ratio')])", "root", ""), ("percent", "· 100: this is the THD in percent", "[s('root')] · 100", "percent", "")])]
late = S_["Ts_ctrl"]
C[N5] = [("mode 4, " + BENCH + "firing angle 90°, 135° after the zero crossing", "Y", [
 ("is_mode_4, Link_Driver_4", "Fe.mode = 4 → 1, so J6 and J7 close", "1", "is_mode_4", "yes/no"), ("J6", "closed link: resistance · current", *sw("J6")), ("Q11", "conducts: V_T + R_T · i", "[Fe.V_T|V] + [Fe.R_T|Ω] · [s('Q11.iak')|A]", "Q11.vak", "V"), ("D15", "the same current returns: Vf + Rf · i", *dio("D15")), ("J7", "closed link", *sw("J7")),
 ("Q12", "blocks: voltage · G_T", "[s('Q12.vak')|V] · [Fe.G_T|S]", "Q12.iak", "A"), ("D14", "blocks: voltage · 10 nS (library value)", *block("D14")),
 ("band_pass", "gain 1 at 50 Hz, everything else gets smaller. So output ≈ input", "[s('v_ac')|V]", "band_pass", "V", 1.2), ("sample", "Zero-Order Hold: value of the last step, at most 15 µs old", "[s('band_pass')|V] − [Ts/2|s] · [d('band_pass')|V/s]", "sample", "V", .7),
 ("positive", "Compare: v &gt; 0?", "[s('sample')|V] &gt; 0 → 1 ⇒ [int(s('sample') > 0)]", "positive", "yes/no"), ("negative", "NOT", "1 − [s('positive')|yes/no]", "negative", "yes/no"), ("one", "input 1 of the timer", "1", "one", "yes/no"),
 ("Half_timer", "time since the last zero crossing. It starts late by t_lag", "[7.5e-3|s] − [Fe.t_lag|s]", "Half_timer", "s", 1.6e-5), ("t", "gives the time", "[67.5e-3|s]", "t", "s"), ("alpha_of_t", "table: time in, firing angle out", "[90|°]", "alpha_of_t", "°"),
 ("to_seconds", "Gain 1 / (360 · 50 Hz)", "[s('alpha_of_t')|°] / (360 · [50|Hz])", "to_seconds", "s"), ("t_lag", "delay of the measured voltage", "[Fe.t_lag|s]", "t_lag", "s"), ("t_fire", "Sum with + −: the timer is late, so fire earlier", "[s('to_seconds')|s] − [s('t_lag')|s]", "t_fire", "s"),
 ("fire", "timer ≥ t_fire?", "[s('Half_timer')|s] ≥ [s('t_fire')|s] → 1 ⇒ [int(s('Half_timer') >= s('t_fire'))]", "fire", "yes/no"), ("pulse_end", "timer &lt; t_end?", "[s('Half_timer')|s] &lt; [Fe.t_end|s] → 1 ⇒ [int(s('Half_timer') < Fe.t_end)]", "pulse_end", "yes/no"),
 ("ok, on_4, run", "AND: mains good and mode 4", "[s('ok')|yes/no] · [s('on_4')|yes/no]", "run", "yes/no"), ("gate_Q11", "AND of pulse_end, fire, positive, run", "[s('pulse_end')|yes/no] · [s('fire')|yes/no] · [s('positive')|yes/no] · [s('run')|yes/no]", "gate_Q11", "yes/no"), ("gate_Q12", "the same with negative", "[s('pulse_end')|yes/no] · [s('fire')|yes/no] · [s('negative')|yes/no] · [s('run')|yes/no]", "gate_Q12", "yes/no"),
 ("Gate_Driver_11, S2PS_11", "Gain: 1 becomes 10 V at the gate", "[s('gate_Q11')|yes/no] · [Fe.V_gate|V]", "Gate_Driver_11", "V"), ("Gate_Driver_12, S2PS_12", "no pulse for Q12", "[s('gate_Q12')|yes/no] · [Fe.V_gate|V]", "Gate_Driver_12", "V")])]
C[N6] = [("mode 5, " + FULL, "M", [
 ("is_mode_5, Link_Driver_5", "Fe.mode = 5 → 1, so J8 and J9 close", "1", "is_mode_5", "yes/no"), ("J8", "closed link: resistance · current", *sw("J8")), ("Q21", "channel conducts: R_sr · i. The current runs from source to drain, so both are negative", "[Fe.R_sr|Ω] · [s('Q21.ids')|A]", "Q21.vds", "V"), ("V_Q21, PS2S_1", "sensor from source to drain. It is less than the 0.8 V of the body diode, so the body diode is off", "−[s('Q21.vds')|V]", "PS2S_1", "V"),
 ("Q24", "the same current returns", "[Fe.R_sr|Ω] · [s('Q24.ids')|A]", "Q24.vds", "V"), ("J9", "closed link", *sw("J9")), ("Q22, Q23", "block: channel and body diode leak 0.1 µS each", "2 · [Fe.G_sr|S] · [s('Q22.vds')|V]", "Q22.ids", "A"),
 ("positive", "Relay: 1 above +20 V, 0 below +15 V", "[s('v_ac')|V] &gt; 20 V → 1 ⇒ [int(s('v_ac') > 20)]", "positive", "yes/no"), ("minus", "Gain −1", "−[s('v_ac')|V]", "minus", "V"), ("negative", "Relay with the turned voltage", "[s('minus')|V] &lt; 15 V → 0 ⇒ [int(s('minus') > 20)]", "negative", "yes/no"), ("on_5", "Fe.mode = 5 → 1", "1", "on_5", "yes/no"),
 ("gate_Q21_Q24", "AND of positive, AC_OK, on_5", "[s('positive')|yes/no] · [s('AC_OK')|yes/no] · [s('on_5')|yes/no]", "gate_Q21_Q24", "yes/no"), ("gate_Q22_Q23", "AND of negative, AC_OK, on_5", "[s('negative')|yes/no] · [s('AC_OK')|yes/no] · [s('on_5')|yes/no]", "gate_Q22_Q23", "yes/no"),
 ("Gate_Driver_21, S2PS_21", "1 becomes 10 V at the gates of Q21 and Q24", "[s('gate_Q21_Q24')|yes/no] · [Fe.V_gate|V]", "Gate_Driver_21", "V"), ("Gate_Driver_22, S2PS_22", "0 V at the gates of Q22 and Q23", "[s('gate_Q22_Q23')|yes/no] · [Fe.V_gate|V]", "Gate_Driver_22", "V")])]
gI = bk.run("B")[f"{DN}__Integral__1"]
C[DN] = [("the averaged PFC as the load, " + FULL, "B", [
 ("V_RECT, PS2S_vr", "sensor and converter: voltage behind the bridge", "[s('V_RECT.V')|V]", "PS2S_vr", "V"), ("filter_vr", "output = input − τ_s · slope (here about 0.3 V)", "[s('PS2S_vr')|V] − [Down.tau_s|s] · [d('PS2S_vr')|V/s]", "filter_vr", "V", .3), ("V_BUS, PS2S_vb", "sensor and converter: bus voltage", "[s('C_BUS.v')|V]", "PS2S_vb", "V"), ("filter_vb, sample_vb", "smooth and hold the bus voltage", "[s('PS2S_vb')|V]", "sample_vb", "V"),
 ("V_ref", "the wanted bus voltage", "[Specs.Vout_bus|V]", "V_ref", "V"), ("error", "Sum with + −", "[s('V_ref')|V] − [s('sample_vb')|V]", "error", "V"), ("Kp", "Gain", "[Ctrl.Kp|W/V] · [s('error')|V]", "Kp", "W"), ("Ki", "Gain", "[Ctrl.Ki|W/(V·s)] · [s('error')|V]", "Ki", "W/s"),
 ("Integral", "adds Ki · time. In the last 0.2 ms it grew by", "[s('Ki')|W/s] · [2e-4|s]", gI[1] - gI[2], "W", .04), ("P_sum", "Sum: power that the loop asks for", "[s('Kp')|W] + [s('Integral')|W]", "P_sum", "W"), ("P_limit", "Saturation at 1200 W: the loop stands at its limit at this moment", "min([s('P_sum')|W], [AcIn.P_lim|W])", "P_limit", "W"),
 ("V_rms_min", "V_RMS, but never below 40 V", "max([s('V_RMS')|V], [Down.V_rms_lo|V])", "V_rms_min", "V"), ("g", "Product with * / /: power / V_RMS²", "[s('P_limit')|W] / ([s('V_rms_min')|V])²", "g", "S"), ("is_PFC", "Down.load_kind = 1 → 1", "1", "is_PFC", "yes/no"), ("g_on", "g · PFC_EN · is_PFC", "[s('g')|S] · [s('PFC_EN')|yes/no] · [s('is_PFC')|yes/no]", "g_on", "S"), ("off", "NOT PFC_EN; 1 would hold the Integral at 0", "1 − [s('PFC_EN')|yes/no]", "off", "yes/no"),
 ("i_pfc", "the current follows the voltage, so the PFC looks like a resistor", "[s('g_on')|S] · [s('filter_vr')|V]", "i_pfc", "A"), ("P_cp, V_cp_min, i_cp", "load with constant power, off here", "0", "i_cp", "A"), ("i_sum, S2PS_in, PFC_in", "Sum of both currents", "[s('i_pfc')|A] + [s('i_cp')|A]", "PFC_in.i", "A"), ("p_in", "Product: input power now", "[s('i_pfc')|A] · [s('filter_vr')|V]", "p_in", "W"),
 ("eta", "Gain: what is left after the losses", "[s('p_in')|W] · [Down.eta]", "eta", "W"), ("V_bus_min", "bus voltage, but never below 50 V", "max([s('filter_vb')|V], [Down.V_bus_lo|V])", "V_bus_min", "V"), ("i_out, S2PS_out, PFC_out", "power / bus voltage", "[s('eta')|W] / [s('V_bus_min')|V]", "PFC_out.i", "A"),
 ("Load_385_350", "Relay: 1 above 385 V, 0 below 350 V", "[s('V_bus_min')|V] &gt; 385 V → 1 ⇒ [int(s('V_bus_min') > 385)]", "Load_385_350", "yes/no"), ("P_load", "Gain: load power when on", "[s('Load_385_350')|yes/no] · [Down.P_load|W]", "P_load", "W"), ("i_load, S2PS_load, Load", "power / bus voltage", "[s('P_load')|W] / [s('V_bus_min')|V]", "Load.i", "A"),
 ("C_BUS", "what comes in minus what goes out", "[s('PFC_out.i')|A] − [s('Load.i')|A]", "C_BUS.i", "A"), ("D6", "blocks, the bus is higher than the rectified voltage", "[s('V_RECT.V')|V] − [s('V_BUS.V')|V]", "D6.v", "V")]),
 ("the resistor as the load, half wave, " + BENCH + "45°", "H", [
 ("is_resistor, Link_Driver_11", "Down.load_kind = 2 → 1, so J11 closes", "1", "is_resistor", "yes/no"), ("J11", "closed link: resistance · current", *sw("J11")), ("R_TEST", "voltage / resistance", "[s('R_TEST.v')|V] / [Down.R_test|Ω]", "R_TEST.i", "A")])]


def step(n):
    """How to fill the blocks of a module, and what each block does with a real number."""
    return bk.build(n, [b for _, _, R in C[n] for b in bk.order(R)]) + "".join(bk.check(n, r, m, R, int=int, Ts=S_["Ts_ctrl"]) for m, r, R in C[n])
