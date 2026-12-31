"""Block-by-block tables of topic 4. Hand values against trace_A (85 V, full load), S (pre-charge), P (short circuit), T (trip at 430 V) and F (plug pulled, discharge)."""
import json
import block_kit as bk
bk.setup("T04")
B, S_, Dn = bk.M["val"]["Bus"], bk.M["val"]["SimCtrl"], bk.M["val"]["Down"]
h, Ts = S_["Ts_sim"], S_["Ts_ctrl"]
N1, N2, N3, N4, N5, N6, DL, DC = "N1_Bus_Capacitor", "N2_Heating_Lifetime", "N3_Precharge_Release", "N4_Bus_Sensing", "N5_OVP_Discharge", "N6_Converter_Filters", "DOWN_T05_LLC", "DOWN_T06_T09_Converters"
T = {r: json.loads((bk.HERE / f"T04/trace_{r}.json").read_text(encoding="utf-8"))["t"] for r in "ASPTF"}
FULL = "85 V, full load, crest of the mains"; ON, OFF = "2.3 µs after the middle of the on-time of Q1", "7.7 µs after it, D5 conducts"
yn = "yes/no"
# ---------------------------------------------------------------- rules that return
slope = lambda n, u="V/s": f"[(s('{n}')-s('{n}',2))/h|{u}]"                                              # what one solver step changes, divided by the step
cap = lambda n, C: ("capacitance · slope of its inner voltage", f"[Bus.{C}|F] · ({slope(n + '.vc')})", n + ".i", "A")
res = lambda n, R, r="resistance · current": (r, f"[{R}|Ω] · [s('{n}.i')|A]", n + ".v", "V")
cur = lambda n, R, r="voltage / resistance": (r, f"[s('{n}.v')|V] / [{R}|Ω]", n + ".i", "A")
grow = lambda n, f=1e6: (lambda s: (s(n, 1) - s(n)) * f)                                                 # what a sum gains in one solver step
and_ = lambda *n: " · ".join(f"[s('{x}')|{yn}]" for x in n)
or_ = lambda a, b: f"max([s('{a}')|{yn}], [s('{b}')|{yn}])"

C = {}                                                                  # module: [(moment, run, index of the moment, rows)]
C[N1] = [(FULL + ", " + ON + ": the capacitor feeds the converters alone", "A", 0, [
 ("C_BUS", *cap("C_BUS", "C")), ("C_BUS", "inner voltage + series resistance · current", "[s('C_BUS.vc')|V] + [Bus.ESR|Ω] · ([s('C_BUS.i')|A])", "C_BUS.v", "V"),
 ("I_C, PS2S_iC", "current sensor and converter; + means into the capacitor", "[s('C_BUS.i')|A]", "PS2S_iC", "A"), ("V_BUS, PS2S_v", "voltage sensor and converter", "[s('C_BUS.v')|V]", "PS2S_v", "V")]),
 ("the same cycle, " + OFF, "A", 3, [
 ("C_BUS", "now it gets the current of D5 minus the current of the converters", f"[Bus.C|F] · ({slope('C_BUS.vc')})", "C_BUS.i", "A"), ("C_BUS", "the series resistance adds almost half a volt", "[s('C_BUS.vc')|V] + [Bus.ESR|Ω] · [s('C_BUS.i')|A]", "C_BUS.v", "V")])]
C[N2] = [(FULL + ", " + ON + ". The meter has run for 5 ms, one quarter of a mains cycle", "A", 0, [
 ("mean_cycle", "average of 200 steps. In one step it changes by (newest value − the value 200 steps ago) / 200", "([s('i_C',1)*1e3] mA − ([s('i_C',7)*1e3] mA)) / 200 ⇒ ([s('i_C',1)] − [s('i_C',7)]) / 200", lambda s: s("mean_cycle", 1) - s("mean_cycle"), "A"),
 ("meter_on", "Step: 1 from 10 ms on", "1", "meter_on", yn), ("time_on", "Integral of 1: seconds since the meter started", "[tA|s] − [0.01|s]", "time_on", "s"), ("T_low", "never below 1 µs, so nothing is divided by zero", "max([s('time_on')|s], [Bus.T_min|s])", "T_low", "s"),
 ("square_lf", "average · average · meter_on: the slow part of the current", "[s('mean_cycle')|A] · [s('mean_cycle')|A] · [s('meter_on')|yes/no]", "square_lf", "A²"), ("sum_lf", "adds product · time. In one solver step of 76.92 ns it grows by", "[s('square_lf')|A²] · 0.07692 µs ⇒ [s('square_lf')] · [h*1e6]", grow("sum_lf"), "A²·µs"), ("mean_lf", "sum / time", "[s('sum_lf')*1e3] A²·ms / [s('T_low')*1e3] ms ⇒ [s('sum_lf')] / [s('T_low')]", "mean_lf", "A²"), ("I_lf_rms", "Sqrt", "√([s('mean_lf')|A²])", "I_lf_rms", "A"),
 ("square_all", "current · current · meter_on: everything", "([s('i_C')|A]) · ([s('i_C')|A]) · [s('meter_on')|yes/no]", "square_all", "A²"), ("sum_all", "in one solver step it grows by", "[s('square_all')|A²] · 0.07692 µs ⇒ [s('square_all')] · [h*1e6]", grow("sum_all"), "A²·µs"), ("mean_all", "sum / time", "[s('sum_all')*1e3] A²·ms / [s('T_low')*1e3] ms ⇒ [s('sum_all')] / [s('T_low')]", "mean_all", "A²"), ("I_C_rms", "Sqrt", "√([s('mean_all')|A²])", "I_C_rms", "A"),
 ("hf_part", "Sum with + −: everything minus the slow part", "[s('mean_all')|A²] − [s('mean_lf')|A²]", "hf_part", "A²"), ("not_negative", "Saturation at 0: no root of a negative number in the first steps", "max([s('hf_part')|A²], 0)", "not_negative", "A²"), ("I_hf_rms", "Sqrt", "√([s('not_negative')|A²])", "I_hf_rms", "A"),
 ("heat_lf", "Gain: resistance at 100 Hz · mean square", "[Bus.ESR_lf|Ω] · [s('mean_lf')|A²]", "heat_lf", "W"), ("heat_hf", "Gain: resistance above 10 kHz · mean square", "[Bus.ESR_hf|Ω] · [s('not_negative')|A²]", "heat_hf", "W"), ("P_C", "Sum of both", "[s('heat_lf')|W] + [s('heat_hf')|W]", "P_C", "W"),
 ("rise_C", "Gain: thermal resistance · heat", "[Bus.R_th] K/W · [s('P_C')|W] ⇒ [Bus.R_th] · [s('P_C')]", "rise_C", "K"), ("T_air", "constant", "[Bus.T_air|°C] ⇒ [Bus.T_air]", "T_air", "°C"), ("T_hot", "air + rise", "[s('T_air')] °C + [s('rise_C')|K] ⇒ [s('T_air')] + [s('rise_C')]", "T_hot", "°C"),
 ("T_rated", "constant: hot spot at the rated point of the data sheet", "[Bus.T_0|°C] ⇒ [Bus.T_0]", "T_rated", "°C"), ("cooler_by", "Sum with − +", "[s('T_rated')] − [s('T_hot')]", "cooler_by", "K"), ("k_L", "Gain: ln 2 for every 10 K", "[Bus.k_L] · [s('cooler_by')]", "k_L", ""), ("power_of_2", "Math Function, exp: the same as 2 to the power of (cooler_by / 10)", "exp([s('k_L')])", "power_of_2", ""),
 ("life", "Gain: rated life · factor, here in years of 8760 hours", "[Bus.L_0] h · [s('power_of_2')] / 8760 h ⇒ [Bus.L_0] · [s('power_of_2')] / 8760", lambda s: s("life") / 8760, "years")])]
C[N3] = [("5 ms after BUS_OK: the second rail is being charged", "S", 0, [
 ("KP_01, to_KP, from_KP, Relay_Driver_P", "logic value becomes the number 1, goes through the tag KP to the coil", "[s('KP_on')|yes/no]", "K_PRE.vT", yn), ("K_PRE", *res("K_PRE", "Bus.R_K", "closed contact: resistance · current")), ("R_PRE", *res("R_PRE", "Bus.R_pre")), ("I_PRE, PS2S_iP", "current sensor and converter", "[s('R_PRE.i')|A]", "PS2S_iP", "A"),
 ("K2_01, to_K2, from_K2, Relay_Driver_2", "still 0", "[s('K2_on')|yes/no]", "K2.vT", yn), ("K2", "open contact: voltage · 1 nS", "[s('K2.v')|V] · [Bus.G_K|S]", "K2.i", "A"), ("V_K2, PS2S_dv, to_dv, from_dv", "voltage across K2 = drop of K_PRE and R_PRE", "[s('K_PRE.v')|V] + [s('R_PRE.v')|V]", "from_dv", "V"),
 ("last_dv", "Unit Delay: value one controller step (15.4 µs) ago. In this time dv falls by", "[2*(s('PS2S_dv',2)-s('PS2S_dv'))|V]", lambda s: s("last_dv") - s("PS2S_dv"), "V"), ("D_K", "blocks: voltage · 10 nS (library value)", "([s('D_K.v')|V]) · [1e-8|S]", "D_K.i", "A"), ("R_TEST", *cur("R_TEST", "Bus.R_short", "nothing connected: voltage / 1 GΩ")),
 ("one", "constant 1, input of the timer", "1", "one", yn), ("t_on", "Integral of 1, reset by bus_bad. In one controller step it grows by", "[s('one')] · [Ts|s]", lambda s: s("t_on") - s("t_on", 2), "s")]),
 ("35 ms after BUS_OK: K2 has closed, converters A and B run", "S", 6, [("K2", *res("K2", "Bus.R_K", "closed contact: resistance · current")), ("R_PRE", "bridged: only microamperes are left", "[s('K2.v')|V] / [Bus.R_pre|Ω]", "R_PRE.i", "A")])]
C[N4] = [(FULL + ", " + ON, "A", 0, [
 ("R_H", *cur("R_H", "Bus.R_H")), ("R_LO", *cur("R_LO", "Bus.R_Lo")), ("C_F", *cap("C_F", "C_F")), ("V_TAP, PS2S_tap", "voltage sensor and converter", "[s('R_LO.v')|V]", "PS2S_tap", "V"), ("last_tap", "Unit Delay: the value of the last solver step", "[s('PS2S_tap',2)|V]", "last_tap", "V"),
 ("isolated_amp", "low-pass: in one step it moves by this share of the difference to its input", "[Bus.a_iso] · ([s('last_tap')-s('isolated_amp',2)|V])", lambda s: s("isolated_amp") - s("isolated_amp", 2), "V"), ("diff_amp", "Gain", "[Bus.K_a] · [s('isolated_amp')|V]", "diff_amp", "V"),
 ("filter_33us", "low-pass: in one step it moves by", "[Bus.a_adc] · [s('diff_amp')-s('filter_33us',2)|V]", lambda s: s("filter_33us") - s("filter_33us", 2), "V"), ("adc_range", "Saturation from 0 to 3.3 V", "min(max([s('filter_33us')|V], 0), [Bus.V_ref|V])", "adc_range", "V"),
 ("sample", "Zero-Order Hold: the value in the middle of the on-time", "[s('adc_range',8)|V]", "sample", "V"), ("adc_12bit", "Quantizer: whole number of steps", "round([s('sample')|V] / [Bus.LSB|V]) · [Bus.LSB|V]", "adc_12bit", "V", 1e-9), ("to_volts", "Gain in the program: volts of the bus", "[Bus.K_back] · [s('adc_12bit')|V]", "to_volts", "V")])]
C[N5] = [("normal operation at 230 V, 35 ms after BUS_OK", "S", 6, [("no_stop", "NOT any_stop", "1 − [s('any_stop')|yes/no]", "no_stop", yn), ("run_ok, RUN_01", "AND: no stop and PFC_EN of topic 1; then a number", and_("no_stop", "PFC_EN"), "RUN_01", yn), ("R_BL", *cur("R_BL", "Bus.R_bl", "always connected: voltage / resistance"))]),
 ("0.34 s after the plug was pulled: the discharge works", "F", 3, [
 ("Gate_Driver_D, S2PS_gD", "1 becomes 12 V at the gate", "[s('DIS_01')|yes/no] · [Bus.V_gate|V]", "Gate_Driver_D", "V"), ("Q_DIS", "conducts: on-resistance · current", "[Bus.R_Q|Ω] · [s('Q_DIS.ids')|A]", "Q_DIS.vds", "V"), ("R_DIS", *res("R_DIS", "Bus.R_dis")), ("I_DIS, PS2S_iD", "current sensor and converter", "[s('R_DIS.i')|A]", "PS2S_iD", "A"), ("R_BL", *cur("R_BL", "Bus.R_bl"))]),
 ("0.29 s after the plug was pulled: still waiting", "F", 0, [("Q_DIS", "blocks: channel and body diode leak 0.1 µS each", "2 · [Bus.G_Q|S] · [s('Q_DIS.vds')|V]", "Q_DIS.ids", "A")])]
_f = lambda x: [(f"L_F{x}", "inductance · slope of the current + resistance · current", f"[Bus.L_f|H] · ({slope(f'L_F{x}.i_L', 'A/s')}) + [Bus.R_f|Ω] · [s('L_F{x}.i')|A]", f"L_F{x}.v", "V"), (f"I_{x}, PS2S_i{x}", "current sensor and converter", f"[s('L_F{x}.i')|A]", f"PS2S_i{x}", "A"), (f"C_F{x}", *cap(f"C_F{x}", "C_f")), (f"C_D{x}", *cap(f"C_D{x}", "C_d")),
 (f"R_D{x}", "resistance · current of the damping branch", f"[Bus.R_d|Ω] · [s('R_D{x}.i')|A]", f"R_D{x}.v", "V"), (f"V_{x}, PS2S_v{x}", "voltage sensor and converter", f"[s('C_F{x}.v')|V]", f"PS2S_v{x}", "V")]
C[N6] = [(FULL + ", " + ON, "A", 0, _f("A") + _f("B"))]
C[DL] = [(FULL + ", near the top of a current pulse of the LLC converter", "A", 9, [
 ("V_IN, PS2S_vb", "sensor and converter", "[s('V_IN.V')|V]", "PS2S_vb", "V"), ("last_vb", "Unit Delay: value of the last solver step", "[s('PS2S_vb',2)|V]", "last_vb", "V"), ("vb_low", "bus voltage, but never below 50 V", "max([s('last_vb')|V], [Down.V_bus_lo|V])", "vb_low", "V"), ("t", "Clock", "[tA9|s]", "t", "s"), ("P_of_t", "table: power at this time", "[Specs.P_bus|W] − [Down.P_A|W] − [Down.P_B|W]", "P_of_t", "W"),
 ("P_LLC", "Product: only with BUS_OK", "[s('BUS_OK')|yes/no] · [s('P_of_t')|W]", "P_LLC", "W"), ("i_average", "Product with * /: power / voltage", "[s('P_LLC')|W] / [s('vb_low')|V]", "i_average", "A"), ("half_waves", "value 13 of 108: half sine waves with the average 1", "π · sin(2π · 12.5 / 108) ⇒ π · [math.sin(2*math.pi*12.5/108)]", "half_waves", ""), ("i_LLC", "Product: current at this moment", "[s('i_average')|A] · [s('half_waves')]", "i_LLC", "A"),
 ("probe, probe_sum", "seven test sines and their sum: off, 0", "0", "probe_sum", "A"), ("with_probe", "Sum", "[s('i_LLC')|A] + [s('probe_sum')|A]", "with_probe", "A"), ("S2PS_i, LLC_input", "the source draws this current from the bus", "[s('with_probe')|A]", "LLC_input.i", "A")])]
_c = lambda x: [(f"V_IN_{x}, PS2S_v{x}", "sensor and converter", f"[s('V_IN_{x}.V')|V]", f"PS2S_v{x}", "V"), (f"last_v{x}", "Unit Delay: value of the last solver step", f"[s('PS2S_v{x}',2)|V]", f"last_v{x}", "V"), (f"v_low_{x}", "input voltage, but never below 50 V", f"max([s('last_v{x}')|V], [Down.V_bus_lo|V])", f"v_low_{x}", "V"), (f"P_of_t_{x}", "table: power at this time", f"[Down.P_{x}|W]", f"P_of_t_{x}", "W"),
 (f"P_{x}", "Product: only with RUN_AB", f"[s('RUN_AB')|yes/no] · [s('P_of_t_{x}')|W]", f"P_{x}", "W"), (f"i_in_{x}, S2PS_i{x}, Load_{x}", "power / voltage: less voltage, more current", f"[s('P_{x}')|W] / [s('v_low_{x}')|V]", f"Load_{x}.i", "A")]
C[DC] = [(FULL + ", " + ON, "A", 0, [("t", "Clock", "[tA|s]", "t", "s")] + _c("A") + _c("B"))]
STATES = {}
YN = lambda n, f: (lambda q, i: f(*(q(x) for x in n.split())))
seen = lambda r, n, i, k=0: bk.run(r)[n][i + k]


def release():
    M = [("5 ms", "S", 0), ("21 ms", "S", 3), ("35 ms", "S", 6), ("short circuit, 45 ms", "P", 0), ("short circuit, 55 ms", "P", 1)]; t = [T[r][k] for _, r, k in M]
    back = lambda n: (lambda q, i: seen("S", f"{N3}__{n}__1", M[i][2], 2) if M[i][1] == "S" else q(n))              # one solver step earlier; in the short-circuit run nothing changes at these moments
    return bk.states(N3, M, [("v_bus_m", "measured bus voltage", None, "V"), ("V_ref", "set point of topic 3", None, "V"), ("above_385V", "v_bus_m &gt; 385 V", YN("v_bus_m", lambda a: int(a > B["V_on"])), yn), ("set_point_ok", "V_ref &gt; 399 V", YN("V_ref", lambda a: int(a > B["V_set"])), yn), ("may_start", "AND of the two", YN("above_385V set_point_ok", lambda a, b: a * b), yn),
        ("last_good", "bus_good of the last solver step", back("bus_good"), yn), ("start_or_stay", "OR: last_good, may_start", YN("last_good may_start", max), yn), ("above_350V", "v_bus_m &gt; 350 V", YN("v_bus_m", lambda a: int(a > B["V_off"])), yn), ("no_trip", "NOT TRIP_ALL", YN("TRIP_ALL", lambda a: 1 - a), yn), ("bus_good", "AND: start_or_stay, above_350V, no_trip", YN("start_or_stay above_350V no_trip", lambda a, b, c: a * b * c), yn), ("BUS_01", "the same as a number: BUS_OK", YN("bus_good", lambda a: a), yn), ("bus_bad", "NOT bus_good: resets the timer", YN("bus_good", lambda a: 1 - a), yn),
        ("t_on", "time since BUS_OK", lambda q, i: t[i], "s", 2e-5), ("after_20ms", "t_on &gt; 20 ms", YN("t_on", lambda a: int(a > B["t_pre"])), yn), ("last_dv", "voltage across K2, one controller step ago", None, "V"), ("charged", "last_dv &lt; 10 V", YN("last_dv", lambda a: int(a < B["dV_pre"])), yn), ("ready", "AND of the two", YN("charged after_20ms", lambda a, b: a * b), yn),
        ("last_on", "on_state of the last controller step", back("on_state"), yn), ("ready_or_on", "OR: ready, last_on", YN("ready last_on", max), yn), ("keep_fail", "PRE_FAIL of the last controller step", back("PRE_FAIL"), yn), ("no_fail", "NOT keep_fail", YN("keep_fail", lambda a: 1 - a), yn), ("on_state", "AND: no_fail, ready_or_on, bus_good", YN("no_fail ready_or_on bus_good", lambda a, b, c: a * b * c), yn),
        ("after_50ms", "t_on &gt; 50 ms", YN("t_on", lambda a: int(a > B["t_fail"])), yn), ("not_on", "NOT last_on", YN("last_on", lambda a: 1 - a), yn), ("too_late", "AND: after_50ms, not_on", YN("after_50ms not_on", lambda a, b: a * b), yn), ("PRE_FAIL", "OR: too_late, keep_fail. Stays 1", YN("too_late keep_fail", max), yn), ("FAIL_01", "the same as a number", YN("PRE_FAIL", lambda a: a), yn),
        ("KP_on", "AND: bus_good, no_fail. Coil of K_PRE", YN("bus_good no_fail", lambda a, b: a * b), yn), ("wait_10ms", "on_state 650 controller steps ago", lambda q, i: int(q("on_state") and t[i] - B["t_run"] > B["t_pre"]), yn), ("K2_on", "OR: on_state, wait_10ms. Coil of K2", YN("on_state wait_10ms", max), yn), ("run_ab", "AND: on_state, wait_10ms", YN("on_state wait_10ms", lambda a, b: a * b), yn), ("RUN_01", "the same as a number: RUN_AB", YN("run_ab", lambda a: a), yn)],
        f"Check <code>{N3}</code>, the logic at five moments. The times count from BUS_OK")


def trip():
    n = N5 + "__%s__1"; w = bk.run("T")[n % "over_430V"]; e = w.index(1); M = [("one step before", "T", e - 1), ("430 V at the tap", "T", e), ("385 ns later", "T", e + 5), ("462 ns later", "T", e + 6), ("538 ns later", "T", e + 7)]; at = [k for *_, k in M]
    a = bk.states(N5, M, [("over_430V", "v_tap &gt; 1.73025 V", YN("v_tap", lambda a: int(a > B["V_cmp"])), yn), ("trip_delay", "over_430V six solver steps ago", lambda q, i: seen("T", n % "over_430V", at[i], -6) if at[i] > 5 else 0, yn), ("keep", "latch of the last solver step", lambda q, i: seen("T", n % "latch", at[i], -1), yn), ("latch", "trip_delay OR keep: stays 1", YN("trip_delay keep", max), yn), ("TRIP_01", "the same as a number: TRIP_BUS", YN("latch", lambda a: a), yn),
        ("any_stop", "latch OR TRIP of topic 3", YN("latch TRIP", max), yn), ("STOP_01", "the same as a number: TRIP_ALL", YN("any_stop", lambda a: a), yn), ("no_stop", "NOT any_stop", YN("any_stop", lambda a: 1 - a), yn), ("loads_off", "NOT BUS_OK: [N3] stops the converters in the same step", YN("BUS_OK", lambda a: 1 - a), yn)], f"Check <code>{N5}</code>, overvoltage trip: converter B feeds 500 W back")
    M = [("0.29 s", "F", 0), ("0.34 s", "F", 3)]; t = [T["F"][k] for *_, k in M]
    return a + bk.states(N5, M, [("one", "constant 1, input of the timer", lambda q, i: 1, yn), ("t_off", "time since AC_OK went to 0. That was 9.6 ms after the plug (read from the model, topic 1 needs this time)", lambda q, i: t[i] - .02 - .009585, "s", 2e-5), ("after_300ms", "t_off &gt; 0.3 s", YN("t_off", lambda a: int(a > B["t_wait"])), yn), ("fitted", "constant: 1 = active discharge fitted", lambda q, i: B["use_dis"], yn), ("loads_off", "NOT BUS_OK", YN("BUS_OK", lambda a: 1 - a), yn),
        ("t_dis", "time since the discharge started", lambda q, i: max(0, q("t_off") - B["t_wait"]), "s", 2e-5), ("below_3s", "t_dis &lt; 3 s", YN("t_dis", lambda a: int(a < B["t_dis"])), yn), ("dis_on", "AND of the four", YN("after_300ms fitted loads_off below_3s", lambda a, b, c, d: a * b * c * d), yn), ("DIS_01", "the same as a number: DIS_ON", YN("dis_on", lambda a: a), yn)], f"Check <code>{N5}</code>, active discharge. The times count from the moment when the plug is pulled")


STATES.update({N3: release, N5: trip})


def step(n):
    """How to fill the blocks of a module, and what each block does with a real number."""
    env = dict(tA=T["A"][0], tA9=T["A"][9], h=h, Ts=Ts, int=int)
    t = bk.build(n, [b for *_, R in C[n] for b in bk.order(R)]) + "".join(bk.check(n, r, m, R, k0=k, **env) for m, r, k, R in C[n])
    return t + (STATES[n]() if n in STATES else "")


if __name__ == "__main__":
    for n in C:
        try: print(n, len(step(n)))
        except Exception as e: print(n, "ERROR", type(e).__name__, str(e)[:300])
    try: print(bk.complete(), "blocks, all in the tables")
    except AssertionError as e: print(e)
