"""Block-by-block tables of topic 3. Hand values against trace_A (boost, 85 V, full load), M (averaged), C (critical conduction), D (two phases), E (totem pole), T (stuck PWM) and S (start)."""
import json
import block_kit as bk
bk.setup("T03")
P, S_ = bk.M["val"]["Pfc"], bk.M["val"]["SimCtrl"]
h, Ts = S_["Ts_sim"], S_["Ts_ctrl"]
N1, N2, N3, N4, N5, N6, N7, N8, DN = "N1_Boost_CCM", "N2_Sizing_Meter", "N3_Critical_Conduction", "N4_Interleaved", "N5_Totem_Pole", "N6_Current_Loop", "N7_Voltage_Loop", "N8_Startup_Protection", "DOWN_T04_Bus_T05_LLC"
T = {r: json.loads((bk.HERE / f"T03/trace_{r}.json").read_text(encoding="utf-8"))["t"] for r in "AMCDETS"}
FULL = "85 V, full load, crest of the mains"; ON, OFF = "2.3 µs after the middle of the on-time", "7.7 µs after the middle of the on-time"
yn = "yes/no"
# ---------------------------------------------------------------- rules that return
link = lambda n: ("closed link: resistance · current", "[Pfc.R_link|Ω] · [s('%s.i')|A]" % n, n + ".v", "V")
open_ = lambda n: ("open link: voltage · G_link", "[s('%s.v')|V] · [Pfc.G_link|S]" % n, n + ".i", "A")
dio = lambda n, r="conducts: V_f + R_f · i": (r, "[Pfc.V_f|V] + [Pfc.R_f|Ω] · [s('%s.i')|A]" % n, n + ".v", "V")
block = lambda n, r="blocks: voltage · 10 nS (library value)": (r, "[s('%s.v')|V] · [1e-8|S]" % n, n + ".i", "A")
fet = lambda n, R="R_on", r="conducts: on-resistance · current": (r, "[Pfc.%s|Ω] · [s('%s.ids')|A]" % (R, n), n + ".vds", "V")
off = lambda n: ("blocks: channel and body diode leak 0.1 µS each", "2 · [Pfc.G_off|S] · [s('%s.vds')|V]" % n, n + ".ids", "A")
ind = lambda n, L, R: ("inductance · slope of the current + resistance · current", "[Pfc.%s|H] · [d('%s.i')|A/s] + [Pfc.%s|Ω] · [s('%s.i')|A]" % (L, n, R, n), n + ".v", "V")
Lof = lambda i: P["N_1"] * (P["phi_tab"][int(i / .5) + 1] - P["phi_tab"][int(i / .5)]) / .5               # slope of the flux table at the current i
low = lambda i: P["B_tab"][int(i / .5)]
up = lambda i: P["B_tab"][int(i / .5) + 1]
share = lambda i: i / .5 - int(i / .5)
grow = lambda n: (lambda s: (s(n, 1) - s(n)) * 1e6)                                                       # what a sum gains in one solver step, in millionths
and_ = lambda *n: " · ".join(f"[s('{x}')|{yn}]" for x in n)
or_ = lambda a, b: f"max([s('{a}')|{yn}], [s('{b}')|{yn}])"
drive = lambda g: "[s('%s')|%s] · [Pfc.V_gate|V]" % (g, yn)

C = {}                                                                  # module: [(moment, run, index of the moment, rows)]
C[N1] = [("mode 1, " + FULL + ", " + ON + ": Q1 conducts", "A", 0, [
 ("is_mode_1, Link_Driver_11", "Pfc.mode = 1 → 1, so J11 closes", "1", "is_mode_1", yn), ("J11", *link("J11")), ("D6", *block("D6", "blocks, because the bus is higher than the mains: voltage · 10 nS")),
 ("L1", "turns · slope of the flux. At this current one more ampere needs L(i) of flux linkage", "[Lof(s('L1.inductor.i'))|H] · [d('L1.inductor.i')|A/s]", "L1.inductor.v", "V"), ("R_L1", "resistance · current", "[Pfc.R_L1|Ω] · [s('R_L1.i')|A]", "R_L1.v", "V"), ("I_L1, PS2S_iL", "current sensor and converter", "[s('L1.inductor.i')|A]", "PS2S_iL", "A"),
 ("stuck", "Step: still 0, the fault comes only in test H", "0", "stuck", yn), ("pwm_or_stuck", "OR: the larger of the two", or_("pwm", "stuck"), "pwm_or_stuck", yn), ("gate_Q1", "AND: both must be 1", and_("pwm_or_stuck", "GATE_EN"), "gate_Q1", yn), ("Gate_Driver_1, S2PS_g1", "1 becomes 12 V at the gate", drive("gate_Q1"), "Gate_Driver_1", "V"),
 ("Q1", *fet("Q1")), ("I_Q1, PS2S_iQ", "the whole choke current flows through Q1", "[s('PS2S_iL')|A]", "PS2S_iQ", "A"), ("V_SW, PS2S_vSW", "voltage of the switching node", "[s('Q1.vds')|V]", "PS2S_vSW", "V"), ("D5", *block("D5"))]),
 ("the same cycle, " + OFF + ": D5 conducts", "A", 3, [
 ("Q1", *off("Q1")), ("D5", *dio("D5")), ("I_D5, PS2S_iD", "the whole choke current flows through D5", "[s('PS2S_iL')|A]", "PS2S_iD", "A"), ("V_BUS1, PS2S_vB", "sensor and converter: bus voltage", "[s('V_BUS1.V')|V]", "PS2S_vB", "V"), ("V_SW", "bus voltage + drop of D5", "[s('V_BUS1.V')|V] + [s('D5.v')|V]", "V_SW.V", "V"),
 ("L1", "now the voltage is negative and the current falls", "[Lof(s('L1.inductor.i'))|H] · [d('L1.inductor.i')|A/s]", "L1.inductor.v", "V"), ("J12", *open_("J12"))]),
 ("mode 5, the averaged stage, " + FULL, "M", 0, [
 ("is_mode_5, Link_Driver_12", "Pfc.mode = 5 → 1, so J12 closes", "1", "is_mode_5", yn), ("J12", *link("J12")), ("I_X, PS2S_iX", "current sensor and converter", "[s('J12.i')|A]", "PS2S_iX", "A"), ("D_AVG", "V_avg + R_avg · i: the drop of Q1 and D5 together", "[Pfc.V_avg|V] + [Pfc.R_avg|Ω] · [s('D_AVG.i')|A]", "D_AVG.v", "V"),
 ("d_on", "duty cycle, 0 when the gates are off", "[s('d')] · [s('GATE_EN')|yes/no]", "d_on", ""), ("one", "constant 1", "1", "one", ""), ("off_share", "Sum with + −: share of the cycle in which D5 conducts", "[s('one')] − [s('d_on')]", "off_share", ""),
 ("hold_v", "bus voltage of the last solver step, half a cycle ago", "[s('PS2S_vB',2)|V]", "hold_v", "V"), ("v_sw, S2PS_v, V_AVG", "average of the switching node = share · bus voltage", "[s('off_share')] · [s('hold_v')|V]", "V_AVG.v", "V"),
 ("hold_i", "choke current of the last solver step", "[s('PS2S_iX',2)|A]", "hold_i", "A"), ("i_out, S2PS_i, I_AVG", "average current into the bus = share · choke current", "[s('off_share')] · [s('hold_i')|A]", "I_AVG.i", "A")])]
C[N2] = [(FULL + ", " + ON + ". The meter has run for 5 ms, one quarter of a mains cycle", "A", 0, [
 ("meter_on", "Step: 1 from 10 ms on in this run", "1", "meter_on", yn), ("time_on", "Integral of 1: seconds since the meter started", "[tA|s] − [0.01|s]", "time_on", "s"), ("T_low", "never below 1 µs, so nothing is divided by zero", "max([s('time_on')|s], [Pfc.T_min|s])", "T_low", "s"),
 ("L_sq", "current · current · meter_on", "[s('i_L')|A] · [s('i_L')|A] · [s('meter_on')|yes/no]", "L_sq", "A²"), ("sum_L_sq", "adds product · time. In one solver step of 76.92 ns it grows by", "[s('L_sq')|A²] · 0.07692 µs ⇒ [s('L_sq')] · [h*1e6]", grow("sum_L_sq"), "A²·µs"), ("mean_L_sq", "sum / time", "[s('sum_L_sq')*1e3|A²·ms] / [s('T_low')*1e3] ms ⇒ [s('sum_L_sq')] / [s('T_low')]", "mean_L_sq", "A²"),
 ("I_L_rms", "Sqrt", "√([s('mean_L_sq')|A²])", "I_L_rms", "A"), ("copper_L1", "Gain: resistance · mean square", "[Pfc.R_L1|Ω] · [s('mean_L_sq')|A²]", "copper_L1", "W"),
 ("L_av", "current · meter_on", "[s('i_L')|A] · [s('meter_on')|yes/no]", "L_av", "A"), ("sum_L_av", "in one solver step it grows by", "[s('L_av')|A] · 0.07692 µs ⇒ [s('L_av')] · [h*1e6]", grow("sum_L_av"), "A·µs"), ("mean_L_av", "sum / time", "[s('sum_L_av')*1e3] A·ms / [s('T_low')*1e3] ms ⇒ [s('sum_L_av')] / [s('T_low')]", "mean_L_av", "A"),
 ("Q_sq", "square of the MOSFET current", "[s('i_Q')|A] · [s('i_Q')|A] · [s('meter_on')|yes/no]", "Q_sq", "A²"), ("sum_Q_sq", "in one solver step it grows by", "[s('Q_sq')|A²] · 0.07692 µs ⇒ [s('Q_sq')] · [h*1e6]", grow("sum_Q_sq"), "A²·µs"), ("mean_Q_sq", "sum / time", "[s('sum_Q_sq')*1e3] A²·ms / [s('T_low')*1e3] ms ⇒ [s('sum_Q_sq')] / [s('T_low')]", "mean_Q_sq", "A²"), ("I_Q_rms", "Sqrt", "√([s('mean_Q_sq')|A²])", "I_Q_rms", "A"),
 ("channel_Q1", "on-resistance · mean square", "[Pfc.R_on|Ω] · [s('mean_Q_sq')|A²]", "channel_Q1", "W"), ("switching_Q1", "watts per ampere · average current", "[Pfc.k_sw|W/A] · [s('mean_L_av')|A] ⇒ [Pfc.k_sw] · [s('mean_L_av')]", "switching_Q1", "W"), ("charge_Q1", "constant: capacitances of Q1 and D5", "[Pfc.P_cap|W]", "charge_Q1", "W"), ("P_Q1", "Sum of the three", "[s('switching_Q1')|W] + [s('channel_Q1')|W] + [s('charge_Q1')|W]", "P_Q1", "W"),
 ("rise_Q1", "thermal resistance · heat", "[Pfc.R_thQ] K/W · [s('P_Q1')|W] ⇒ [Pfc.R_thQ] · [s('P_Q1')]", "rise_Q1", "K"), ("T_heatsink", "constant", "[Pfc.T_hs|°C] ⇒ [Pfc.T_hs]", "T_heatsink", "°C"), ("T_Q1", "heatsink + rise", "[s('T_heatsink')] °C + [s('rise_Q1')|K] ⇒ [s('T_heatsink')] + [s('rise_Q1')]", "T_Q1", "°C"),
 ("flux_L1", "table: between the values for 19 A and 19.5 A", "[low(s('i_L'))|T] + [share(s('i_L'))] · ([up(s('i_L'))|T] − [low(s('i_L'))|T])", "flux_L1", "T")]),
 ("the same cycle, " + OFF, "A", 3, [
 ("D_sq", "square of the diode current", "[s('i_D')|A] · [s('i_D')|A] · [s('meter_on')|yes/no]", "D_sq", "A²"), ("sum_D_sq", "in one solver step it grows by", "[s('D_sq')|A²] · 0.07692 µs ⇒ [s('D_sq')] · [h*1e6]", grow("sum_D_sq"), "A²·µs"), ("mean_D_sq", "sum / time", "[s('sum_D_sq')*1e3] A²·ms / [s('T_low')*1e3] ms ⇒ [s('sum_D_sq')] / [s('T_low')]", "mean_D_sq", "A²"), ("I_D_rms", "Sqrt", "√([s('mean_D_sq')|A²])", "I_D_rms", "A"),
 ("D_av", "diode current · meter_on", "[s('i_D')|A] · [s('meter_on')|yes/no]", "D_av", "A"), ("sum_D_av", "in one solver step it grows by", "[s('D_av')|A] · 0.07692 µs ⇒ [s('D_av')] · [h*1e6]", grow("sum_D_av"), "A·µs"), ("mean_D_av", "sum / time", "[s('sum_D_av')*1e3] A·ms / [s('T_low')*1e3] ms ⇒ [s('sum_D_av')] / [s('T_low')]", "mean_D_av", "A"),
 ("slope_D5", "resistance · mean square", "[Pfc.R_f|Ω] · [s('mean_D_sq')|A²]", "slope_D5", "W"), ("threshold_D5", "forward voltage · average", "[Pfc.V_f|V] · [s('mean_D_av')|A]", "threshold_D5", "W"), ("P_D5", "Sum", "[s('slope_D5')|W] + [s('threshold_D5')|W]", "P_D5", "W"),
 ("rise_D5", "thermal resistance · heat", "[Pfc.R_thD] K/W · [s('P_D5')|W] ⇒ [Pfc.R_thD] · [s('P_D5')]", "rise_D5", "K"), ("T_D5", "heatsink + rise", "[s('T_heatsink')] °C + [s('rise_D5')|K] ⇒ [s('T_heatsink')] + [s('rise_D5')]", "T_D5", "°C")])]
C[N3] = [("mode 2, 85 V, 250 W, crest of the mains, in the on-time", "C", 0, [
 ("is_mode_2, Link_Driver_3", "Pfc.mode = 2 → 1, so J3 closes", "1", "is_mode_2", yn), ("J3", *link("J3")), ("L3", *ind("L3", "L_3", "R_L3")), ("I_L3, PS2S_i3", "current sensor and converter", "[s('L3.i')|A]", "PS2S_i3", "A"), ("D3", *block("D3")),
 ("last_g", "value of g one switching cycle ago. g changes slowly", "[s('g')|S]", "last_g", "S"), ("t_on", "Gain: 2 · L3 · g", "[Pfc.K_3|H] · [s('last_g')|S]", "t_on", "s"), ("run", "constant 1, input of the timer", "1", "run", yn), ("timer", "Integral of 1. In one solver step it grows by", "[s('run')] · [h|s]", lambda s: s("timer", 1) - s("timer"), "s"),
 ("on_phase", "on-time longer than the timer?", "[s('t_on')|s] &gt; [s('timer')|s] → 1 ⇒ [int(s('t_on') > s('timer'))]", "on_phase", yn), ("gate_Q3", "AND with GATE_EN", and_("on_phase", "GATE_EN"), "gate_Q3", yn), ("Gate_Driver_3, S2PS_g3", "1 becomes 12 V", drive("gate_Q3"), "Gate_Driver_3", "V"), ("Q3", *fet("Q3"))]),
 ("the same cycle, in the off-time", "C", 6, [("off_phase", "NOT on_phase", "1 − [s('on_phase')|yes/no]", "off_phase", yn), ("Q3", *off("Q3")), ("D3", *dio("D3")), ("L3", *ind("L3", "L_3", "R_L3"))])]
C[N4] = [("mode 3, " + FULL + ", " + ON, "D", 0, [
 ("is_mode_3, Link_Driver_4", "Pfc.mode = 3 → 1, so J4 closes", "1", "is_mode_3", yn), ("J4", *link("J4")), ("L4A", *ind("L4A", "L_4", "R_4A")), ("L4B", *ind("L4B", "L_4", "R_4B")), ("I_4A, PS2S_iA", "sensor and converter", "[s('L4A.i')|A]", "PS2S_iA", "A"), ("I_4B, PS2S_iB", "sensor and converter", "[s('L4B.i')|A]", "PS2S_iB", "A"),
 ("difference", "Sum with + −", "[s('PS2S_iA')|A] − [s('PS2S_iB')|A]", "difference", "A"), ("sample_AB", "Unit Delay: takes the difference in the middle of the on-time of phase A, where the ripple is zero, and uses it in the next cycle", "[s('difference',12)|A]", lambda s: s("sample_AB", 6), "A"), ("balance", "Gain: correction of the duty cycle", "[Pfc.K_bal] · [s('sample_AB')|A] ⇒ [Pfc.K_bal] · [s('sample_AB')]", "balance", ""),
 ("d_A", "Sum with − +: phase A carries more, so it gets less", "[s('d')] − [s('balance')]", "d_A", ""), ("d_B", "Sum: phase B gets more", "[s('d')] + [s('balance')]", "d_B", ""), ("triangle_A", "step 31 of 200: rises from 0 to 1 in 100 steps", "(30 + 0.25) / 100", "triangle_A", ""), ("triangle_B", "half a cycle later: falls from 1 to 0", "1 − (30 + 0.25) / 100", "triangle_B", ""),
 ("pwm_A", "duty cycle above the triangle?", "[s('d_A')] &gt; [s('triangle_A')] → 1 ⇒ [int(s('d_A') > s('triangle_A'))]", "pwm_A", yn), ("pwm_B", "duty cycle above the triangle?", "[s('d_B')] &gt; [s('triangle_B')] → 1 ⇒ [int(s('d_B') > s('triangle_B'))]", "pwm_B", yn), ("gate_Q4A", "AND with GATE_EN", and_("pwm_A", "GATE_EN"), "gate_Q4A", yn), ("gate_Q4B", "AND with GATE_EN", and_("pwm_B", "GATE_EN"), "gate_Q4B", yn),
 ("Gate_Driver_4A, S2PS_g4A", "1 becomes 12 V", drive("gate_Q4A"), "Gate_Driver_4A", "V"), ("Gate_Driver_4B, S2PS_g4B", "1 becomes 12 V", drive("gate_Q4B"), "Gate_Driver_4B", "V"), ("Q4A", *fet("Q4A")), ("Q4B", *fet("Q4B"))]),
 ("the same cycle, " + OFF + ": phase A is off, phase B still on", "D", 3, [("Q4A", *off("Q4A")), ("D4A", *dio("D4A")), ("L4A", *ind("L4A", "L_4", "R_4A")), ("D4B", *block("D4B")), ("Q4B", *fet("Q4B"))])]
C[N5] = [("mode 4, " + FULL + ", L positive, " + ON + ": Q52 charges the choke", "E", 0, [
 ("is_mode_4, Link_Driver_5", "Pfc.mode = 4 → 1, so J51 and J52 close", "1", "is_mode_4", yn), ("J51", *link("J51")), ("J52", *link("J52")), ("V_LN, PS2S_v5", "sensor and converter: mains voltage with its sign", "[s('V_LN.V')|V]", "PS2S_v5", "V"), ("L5", *ind("L5", "L_5", "R_L1")), ("I_L5, PS2S_i5", "sensor and converter", "[s('L5.i')|A]", "PS2S_i5", "A"),
 ("Q52", *fet("Q52", "R_hf", "fast switch, conducts: on-resistance · current")), ("Q54", *fet("Q54", "R_lf", "slow switch, conducts from source to drain, so both values are negative")), ("Q51", *off("Q51")), ("Q53", *off("Q53")), ("size_i", "Abs: size of the current", "abs([s('PS2S_i5')|A])", "size_i", "A"), ("size_v", "Abs: size of the voltage", "abs([s('PS2S_v5')|V])", "size_v", "V"),
 ("last_v", "voltage of the last solver step", "[s('PS2S_v5',2)|V]", "last_v", "V"), ("positive", "above +5 V?", "[s('last_v')|V] &gt; 5 V → 1 ⇒ [int(s('last_v') > Pfc.V_z5)]", "positive", yn), ("minus", "Gain −1", "−[s('last_v')|V]", "minus", "V"), ("negative", "turned voltage above +5 V?", "[s('minus')|V] &gt; 5 V → 0 ⇒ [int(s('minus') > Pfc.V_z5)]", "negative", yn),
 ("triangle_5", "step 31 of 200", "(30 + 0.25) / 100", "triangle_5", ""), ("pwm_5", "duty cycle above the triangle?", "[s('d')] &gt; [s('triangle_5')] → 1 ⇒ [int(s('d') > s('triangle_5'))]", "pwm_5", yn), ("neg_active", "AND: Q51 charges the choke when N is positive", and_("negative", "pwm_5"), "neg_active", yn), ("neg_sync", "AND: Q52 rectifies when N is positive", and_("negative", "not_pwm"), "neg_sync", yn),
 ("gate_Q53", "AND: on while N is positive", and_("negative", "GATE_EN"), "gate_Q53", yn), ("gate_Q54", "AND: on while L is positive", and_("positive", "GATE_EN"), "gate_Q54", yn), ("Gate_Driver_52, S2PS_52", "1 becomes 12 V", drive("gate_Q52"), "Gate_Driver_52", "V"), ("Gate_Driver_53, S2PS_53", "0 V", drive("gate_Q53"), "Gate_Driver_53", "V"), ("Gate_Driver_54, S2PS_54", "12 V", drive("gate_Q54"), "Gate_Driver_54", "V")]),
 ("the same cycle, " + OFF + ": Q51 passes the current to the bus", "E", 3, [
 ("Gate_Driver_51, S2PS_51", "1 becomes 12 V", drive("gate_Q51"), "Gate_Driver_51", "V"), ("Q51", "channel and body diode side by side. The channel alone would need 56 mΩ · 18 A = 1.0 V; above 0.8 V the body diode helps", "−([-s('Q51.ids')|A] + [Pfc.V_bd|V] / [Pfc.R_bd|Ω]) / (1 / [Pfc.R_hf|Ω] + 1 / [Pfc.R_bd|Ω])", "Q51.vds", "V"), ("I_BUS5, PS2S_iB5", "current into the bus", "[-s('Q51.ids')|A]", "PS2S_iB5", "A"), ("L5", *ind("L5", "L_5", "R_L1"))])]
C[N6] = [(FULL + ", " + ON, "A", 0, [
 ("sample_v", "Zero-Order Hold: mains voltage in the middle of the on-time", "[s('v_in',12)|V]", "sample_v", "V"), ("sample_i", "choke current at the same moment. This is the average of its ripple", "[s('i_L',12)|A]", "sample_i", "A"), ("sample_vb", "bus voltage at the same moment", "[s('v_bus',12)|V]", "sample_vb", "V"), ("i_ref", "Product: wanted current", "[s('sample_v')|V] · [s('g')|S]", "i_ref", "A"), ("error_i", "Sum with + −", "[s('i_ref')|A] − [s('sample_i')|A]", "error_i", "A"),
 ("Kp_i", "Gain", "[Pfc.Kp_i|1/A] · [s('error_i')|A] ⇒ [Pfc.Kp_i] · [s('error_i')]", "Kp_i", ""), ("Ki_i", "Gain, output per second", "[Pfc.Ki_i] · [s('error_i')|A] ⇒ [Pfc.Ki_i] · [s('error_i')]", "Ki_i", ""), ("off", "NOT GATE_EN; 1 would hold the Integral at 0", "1 − [s('GATE_EN')|yes/no]", "off", yn), ("Integral_i", "adds Ki_i · time. Until the next cycle it changes by", "[s('Ki_i')] · 15.38 µs ⇒ [s('Ki_i')] · [Ts]", lambda s: s("Integral_i", 6) - s("Integral_i"), ""),
 ("vb_low", "bus voltage, but never below 50 V", "max([s('sample_vb')|V], [Pfc.V_lo|V])", "vb_low", "V"), ("ratio", "Product with * /", "[s('sample_v')|V] / [s('vb_low')|V]", "ratio", ""), ("one", "constant 1", "1", "one", ""), ("feedforward", "Sum with + −: duty cycle of an ideal boost stage", "[s('one')] − [s('ratio')]", "feedforward", ""), ("d_sum", "Sum of the three", "[s('Kp_i')] + [s('Integral_i')] + [s('feedforward')]", "d_sum", ""),
 ("probe, probe_sum", "eight test sines and their sum: off, 0", "0", "probe_sum", ""), ("with_probe", "Sum", "[s('d_sum')] + [s('probe_sum')]", "with_probe", ""), ("d_limit", "Saturation from 0 to 0.97", "min([s('with_probe')], [Pfc.d_max])", "d_limit", ""), ("one_cycle", "Unit Delay: the result of the last cycle is used now", "[s('d_limit',7)]", "one_cycle", ""),
 ("triangle", "step 31 of 200: rises from 0 to 1 in 100 steps", "(30 + 0.25) / 100", "triangle", ""), ("pwm_1", "duty cycle above the triangle?", "[s('one_cycle')] &gt; [s('triangle')] → 1 ⇒ [int(s('one_cycle') > s('triangle'))]", "pwm_1", yn)])]
C[N7] = [("85 V, full load, 2.9 ms before the end of the half cycle. The block calculates every 154 µs", "A", 9, [
 ("sample_ref", "Zero-Order Hold: set point", "[s('V_ref')|V]", "sample_ref", "V"), ("sample_vb", "Zero-Order Hold: bus voltage", "[s('v_bus')|V]", "sample_vb", "V", .05), ("error_v", "Sum with + −", "[s('sample_ref')|V] − [s('sample_vb')|V]", "error_v", "V", 1e-6),
 ("notch_100", "b₀ · error now + b₁ · last + b₂ · before last − a₁ · last output − a₂ · output before last", "[b0] · [s('error_v')|V] + ([b1]) · [s('error_v',-1)|V] + [b2] · [s('error_v',1)|V] − ([a1]) · [s('notch_100',-1)|V] − [a2] · [s('notch_100',1)|V]", "notch_100", "V"),
 ("Kp_v", "Gain", "[Pfc.Kp_v|W/V] · [s('notch_100')|V]", "Kp_v", "W"), ("Ki_v", "Gain, watts per second", "[Pfc.Ki_v] · [s('notch_100')|V] ⇒ [Pfc.Ki_v] · [s('notch_100')]", "Ki_v", "W/s"), ("Integral_v", "adds Ki_v · time. In the step before it grew by", "[s('Ki_v',-1)|W/s] · [Pfc.Ts_v|s]", lambda s: s("Integral_v") - s("Integral_v", -1), "W"), ("off", "NOT RUN; 1 would hold the Integral at its start value", "1 − [s('RUN')|yes/no]", "off", yn),
 ("P_sum", "Sum", "[s('Kp_v')|W] + [s('Integral_v')|W]", "P_sum", "W"), ("P_limit", "Saturation from 0 to 1200 W", "min([s('P_sum')|W], [AcIn.P_lim|W])", "P_limit", "W"), ("use_ff", "0 in this run: fixed voltage", "0", "use_ff", yn), ("V_fixed", "constant, 85 V in this run", "[85|V]", "V_fixed", "V"), ("which_V", "Switch: 0 takes the lower input", "[s('V_fixed')|V]", "which_V", "V"), ("V_range", "Saturation from 40 V to 400 V", "min(max([s('which_V')|V], [Pfc.V_rlo|V]), [Pfc.V_rhi|V])", "V_range", "V"),
 ("P_by_V2", "Product with * / /: power / voltage²", "[s('P_limit')|W] / [s('V_range')|V] / [s('V_range')|V]", "P_by_V2", "S")]),
 ("soft start at 230 V, 10 ms after the release, with the measured mains voltage", "S", 1, [("use_ff", "1: use the measured value", "1", "use_ff", yn), ("which_V", "Switch: 1 takes the upper input", "[s('V_RMS')|V]", "which_V", "V"), ("P_by_V2", "power / voltage²", "[s('P_limit')|W] / ([s('V_range')|V])²", "P_by_V2", "S")])]
C[N8] = [(FULL + ", " + ON, "A", 0, [
 ("V_BUS, PS2S_vb", "sensor and converter: bus voltage", "[s('V_BUS.V')|V]", "PS2S_vb", "V"), ("is_mode_4", "Pfc.mode is not 4 → 0", "0", "is_mode_4", yn), ("which_v", "Switch: 0 takes the lower input, the rectified mains", "[s('v_rect')|V]", "which_v", "V"), ("i_total", "Sum of five currents. Four of them belong to open stages", "[s('i_1')|A] + [s('i_3')|A] + [s('i_A') + s('i_B')|A] + [s('i_5')|A]", "i_total", "A"),
 ("over_26A", "current above 26 A?", "[s('i_total')|A] &gt; [Pfc.I_trip|A] → 0 ⇒ [int(s('i_total') > Pfc.I_trip)]", "over_26A", yn), ("over_430V", "bus above 430 V?", "[s('PS2S_vb')|V] &gt; [Pfc.V_ovp|V] → 0 ⇒ [int(s('PS2S_vb') > Pfc.V_ovp)]", "over_430V", yn), ("sample_vb", "bus voltage of the last switching cycle", "[s('PS2S_vb',7)|V]", "sample_vb", "V", .05), ("over_415V", "Relay: 1 above 415 V, 0 below 405 V", "[s('sample_vb')|V] &lt; [Pfc.V_soft_ok|V] → 0 ⇒ [int(s('sample_vb') > Pfc.V_soft)]", "over_415V", yn), ("no_pause", "NOT", "1 − [s('over_415V')|yes/no]", "no_pause", yn),
 ("slope", "constant, volts per second", "[Pfc.S_ref|V/s]", "slope", "V/s")]),
 ("soft start at 230 V, 10 ms after the release", "S", 1, [
 ("run_ok", "AND: no trip and PFC_EN", and_("no_trip", "PFC_EN"), "run_ok", yn), ("RUN_01", "logic value becomes the number 1", "[s('run_ok')|yes/no]", "RUN_01", yn), ("gate_ok", "AND: no pause and run_ok", and_("no_pause", "run_ok"), "gate_ok", yn), ("GATE_01, last_step", "number, one solver step later", "[s('gate_ok')|yes/no]", "last_step", yn), ("stopped", "NOT run_ok: 1 holds the ramp at the bus voltage", "1 − [s('run_ok')|yes/no]", "stopped", yn),
 ("soft_start", "Integral: from the bus voltage at the start up to 400 V. In one cycle it grows by", "[s('slope')|V/s] · [Ts|s]", lambda s: s("soft_start", 1) - s("soft_start"), "V")])]
C[DN] = [(FULL + ", " + ON + ": the capacitor feeds the load alone", "A", 0, [
 ("C_BUS", "capacitance · slope of its inner voltage", "[Down.C_bus|F] · [d('C_BUS.vc')|V/s]", "C_BUS.i", "A"), ("C_BUS", "inner voltage + series resistance · current", "[s('C_BUS.vc')|V] + [Down.ESR|Ω] · ([s('C_BUS.i')|A])", "C_BUS.v", "V"), ("V_BUS, PS2S_vb", "sensor and converter", "[s('C_BUS.v')|V]", "PS2S_vb", "V"), ("last_vb", "the value of the last solver step", "[s('PS2S_vb',2)|V]", "last_vb", "V"), ("LLC_385_350", "Relay: 1 above 385 V, 0 below 350 V", "[s('last_vb')|V] &gt; [Down.V_ld_on|V] → 1 ⇒ [int(s('last_vb') > Down.V_ld_on)]", "LLC_385_350", yn),
 ("no_trip", "NOT TRIP", "1 − [s('TRIP')|yes/no]", "no_trip", yn), ("t", "Clock", "[tA|s]", "t", "s"), ("P_of_t", "table: power at this time", "[Specs.P_bus|W]", "P_of_t", "W"), ("P_LLC", "Product of the three", "[s('LLC_385_350')|yes/no] · [s('no_trip')|yes/no] · [s('P_of_t')|W]", "P_LLC", "W"), ("vb_low", "bus voltage, but never below 50 V", "max([s('last_vb')|V], [Down.V_bus_lo|V])", "vb_low", "V"), ("i_LLC, S2PS_i, LLC_input", "power / bus voltage", "[s('P_LLC')|W] / [s('vb_low')|V]", "LLC_input.i", "A")])]
STATES = {}
YN = lambda n, f: (lambda q, i: f(*(q(x) for x in n.split())))
seen = lambda r, n, i, k=0: bk.run(r)[n][i + k]


def dead_time():
    n = N5 + "__%s__1"; w = bk.run("E")[n % "pwm_5"]; e = next(i for i in range(7, 32) if w[i - 1] == 1 and w[i] == 0); M = [("last step with d above the triangle", "E", e - 1), ("pwm_5 falls", "E", e), ("77 ns later", "E", e + 1), ("154 ns later", "E", e + 2)]; at = [k for *_, k in M]
    early = lambda x: (lambda q, i: seen("E", n % x, at[i], -2))
    return bk.states(N5, M, [("pwm_5", "duty cycle above the triangle?", YN("d triangle_5", lambda a, b: int(a > b)), "yes/no"), ("not_pwm", "NOT", YN("pwm_5", lambda a: 1 - a), "yes/no"), ("pos_active", "positive AND pwm_5", YN("positive pwm_5", lambda a, b: a * b), "yes/no"), ("pos_sync", "positive AND not_pwm", YN("positive not_pwm", lambda a, b: a * b), "yes/no"),
        ("want_52", "pos_active OR neg_sync", YN("pos_active neg_sync", max), "yes/no"), ("want_51", "pos_sync OR neg_active", YN("pos_sync neg_active", max), "yes/no"), ("dead_time_52", "want_52 two solver steps ago", early("want_52"), "yes/no"), ("dead_time_51", "want_51 two solver steps ago", early("want_51"), "yes/no"),
        ("gate_Q52", "want AND delayed want AND GATE_EN: goes off at once", YN("want_52 dead_time_52 GATE_EN", lambda a, b, c: a * b * c), "yes/no"), ("gate_Q51", "the same: comes on 154 ns later", YN("want_51 dead_time_51 GATE_EN", lambda a, b, c: a * b * c), "yes/no")], f"Check <code>{N5}</code>, dead time: from Q52 to Q51 in four solver steps")


def restart():
    n = N3 + "__%s__1"; w = bk.run("C")[n % "zero_current"]; e = next(i for i in range(25, len(w)) if w[i - 1] == 0 and w[i] == 1); M = [("current still above 0.05 A", "C", e - 1), ("current below 0.05 A", "C", e), ("77 ns later", "C", e + 1)]; at = [k for *_, k in M]
    return bk.states(N3, M, [("PS2S_i3", "choke current", None, "A"), ("on_phase", "on-time longer than the timer?", YN("t_on timer", lambda a, b: int(a > b)), "yes/no"), ("off_phase", "NOT on_phase", YN("on_phase", lambda a: 1 - a), "yes/no"), ("zero_current", "current below 0.05 A?", YN("PS2S_i3", lambda a: int(a < P["I_z"])), "yes/no"), ("start", "off_phase AND zero_current", YN("off_phase zero_current", lambda a, b: a * b), "yes/no"),
        ("next_step", "start of the last solver step; 1 sets the timer to 0", lambda q, i: seen("C", n % "start", at[i], -1), "yes/no"), ("timer", "time since the last start", lambda q, i: 0 if q("next_step") else seen("C", n % "timer", at[i], -1) + h, "s", 1e-12), ("gate_Q3", "on_phase AND GATE_EN", YN("on_phase GATE_EN", lambda a, b: a * b), "yes/no")], f"Check <code>{N3}</code>, restart: the next cycle begins when the current is back at zero")


def trip():
    n = N8 + "__%s__1"; w = bk.run("T")[n % "over_26A"]; e = next(i for i in range(3, 18) if w[i - 1] == 0 and w[i] == 1); M = [("before", "T", e - 1), ("26 A passed", "T", e), ("385 ns later", "T", e + 5), ("462 ns later", "T", e + 6), ("538 ns later", "T", e + 7)]; at = [k for *_, k in M]
    return bk.states(N8, M, [("i_total", "choke current", None, "A"), ("over_26A", "above 26 A?", YN("i_total", lambda a: int(a > P["I_trip"])), "yes/no"), ("any_trip", "over_26A OR over_430V", YN("over_26A over_430V", max), "yes/no"), ("trip_delay", "any_trip five solver steps ago", lambda q, i: seen("T", n % "any_trip", at[i], -5), "yes/no"),
        ("keep", "latch of the last solver step", lambda q, i: seen("T", n % "latch", at[i], -1), "yes/no"), ("latch", "trip_delay OR keep: stays 1", YN("trip_delay keep", max), "yes/no"), ("TRIP_01", "the same as a number", YN("latch", lambda a: a), "yes/no"), ("no_trip", "NOT latch", YN("latch", lambda a: 1 - a), "yes/no"), ("run_ok", "no_trip AND PFC_EN", YN("no_trip PFC_EN", lambda a, b: a * b), "yes/no"),
        ("last_step", "gate signal of the last solver step: this goes to the gates", lambda q, i: seen("T", n % "GATE_01", at[i], -1), "yes/no")], f"Check <code>{N8}</code>, trip: the PWM of Q1 is stuck at 1, 230 V")


STATES.update({N3: restart, N5: dead_time, N8: trip})


def step(n):
    """How to fill the blocks of a module, and what each block does with a real number."""
    env = dict(tA=T["A"][0], b0=P["nb"][0], b1=P["nb"][1], b2=P["nb"][2], a1=P["na"][1], a2=P["na"][2], h=h, Ts=Ts, Lof=Lof, low=low, up=up, share=share, int=int)
    t = bk.build(n, [b for *_, R in C[n] for b in bk.order(R)]) + "".join(bk.check(n, r, m, R, k0=k, **env) for m, r, k, R in C[n])
    return t + (STATES[n]() if n in STATES else "")


if __name__ == "__main__":
    for n in C:
        try: print(n, len(step(n)))
        except Exception as e: print(n, "ERROR", type(e).__name__, str(e)[:300])
