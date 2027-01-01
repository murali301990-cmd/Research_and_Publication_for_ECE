"""Block-by-block tables of topic 6. The rows come from block_auto.py (wiring of the model + record of a run); here are the moments, the units and the rows that need their own words.

Runs (trace_runs_T06.m): A 24 V 20 A in current mode while the pack is charged, B 60 V 10 A without mains, C 48 V 12.5 A in voltage mode, F overvoltage trip, H the pack becomes full.
"""
import json
import block_kit as bk, block_auto as ba
bk.setup("T06")
D_, S_, W_ = bk.M["val"]["Dc"], bk.M["val"]["SimCtrl"], bk.M["val"]["Down"]
N = {m: n for m, n in zip("1234567ULB", ("N1_Buck_Stage", "N2_Boost_Stage", "N3_Four_Switch_Modes", "N4_Sync_Multiphase", "N5_Bidirectional_Battery", "N6_Voltage_Current_Mode", "N7_CC_CV_Charging", "UP_T01_T05_48V_Bus", "DOWN_Bench_Output", "DOWN_T07_Battery"))}
yn = "yes/no"
UNITS = {**{n: "V" for n in "v_in v_out v_pk v_480 sample sample_in divider adc_16bit test_sine with_test V_ref set_point limit_95 ramp error K_pv K_iv K_dv PID v_low bus_low s_v_in s_v_pk V_full V_hold room_cv room_bus K_pc K_ic v_ahead last_vin last_vo last_v48 last_vbb last_vpk V_of_charge V_48nom g_1 g_2 g_3 g_4 Gate_Driver split_g".split()},
         **{n: "A" for n in "i_L1 i_L2 i_Lb i_pk i_out i_cmd i_L i_ramp K_p K_i PI I_range next_i I_cc i_cc i_power i_ref to_choke i_limit e_i s_i_Lb s_i_pk P_cv x_cv u_cv P_bus x_bus u_bus behind_cv behind_bus smallest may_give size_i i_load I_of_t i_other last_iL1 last_iL2 last_io last_iLb last_ipk".split()},
         **{n: "W" for n in "from_bus to_choke_ heat_now counts P_mean from_choke to_output P_bench s_bench with_loss P_oth s_oth P_total P_free P_allowed P_of_t".split()},
         **{n: "" for n in "m m_b q_B one one_cycle one_half one_m f_times_Ts last_theta add theta theta_1 to_end split D_A D_B D_now D_Amax D_Bmax D_both use_A use_B window_A window_B both_A rest m_low m_high share_Q4 share_Q8 near_48V distance from_one twice minus_one triangle m_volt m_ratio m_start m_step m_sine m_fixed current_or_fixed which m_range next_m ratio last_q charge has_voltage".split()},
         **{n: yn for n in "classic peak_mode current_mode voltage_mode use_sync phases w_A w_B EN EN_B PG AUX_OK BAT_OK RUN TRIP_ALL TRIP_DC FAULT_B switched_on supply_12V released pack_switch mains_there mains_back other_trip short_now meter_on wanted allowed".split()},
         "time_on": "s", "T_low": "s", "timer": "s", "t": "s", "t_ctl": "s", "heat_sum": "Ws", "per_Ah": "1/s", "I_cv": "A/s", "I_bus": "A/s", "follow_cv": "A/s", "follow_bus": "A/s", "push_cv": "A/s", "push_bus": "A/s",
         "N3_Four_Switch_Modes": {"slope": "A", "near_48V": ""}, "N5_Bidirectional_Battery": {"near_48V": ""}, "N6_Voltage_Current_Mode": {"slope": "V/s"}, "N1_Buck_Stage": {"to_choke": "W"}, "N7_CC_CV_Charging": {"charge": yn}, "DOWN_T07_Battery": {"sample": "A"}}
def soc(x): X, Y = W_["soc"], W_["V_oc"]; i = max(1, sum(a <= x for a in X)); i = min(i, len(X) - 1); return Y[i - 1] + (Y[i] - Y[i - 1]) * (x - X[i - 1]) / (X[i] - X[i - 1])
def pack(x, i): v = soc(x) + D_["R_pk"] * i; return {"soc_0": x}, {"v_pk0": v, "m_b0": v / D_["V_i"], "i_B0": i}
_a, _b, _c = pack(.5, 4), pack(.5, -17), pack(.983, 2.5)
k = lambda i: dict(t_m=1e-4, m_0=D_["m_pt"][i], V_set=[D_["V_pt"][i]] * 2, v_o0=D_["V_pt"][i], r_0=D_["V_omax"])
MODES = {"A": {"Dc": {**k(0), **_a[1]}, "Down": {"I_bb": [20, 20], **_a[0]}}, "B": {"Dc": {**k(3), **_b[1], "x_b0": -15.6}, "Down": {"I_bb": [10, 10], **_b[0]}, "Up": {"t_off": 0, "v_48": 45.9}}, "C": {"Dc": {**k(2), **_c[1], "ctrl": 1, "x_cv0": 2.5}, "Down": {"I_bb": [12.5, 12.5], **_c[0]}},
         "F": {"Dc": {"V_set": [66, 66], "V_omax": 66, "r_0": 66, "en_bat": 0, "v_o0": 62.5}, "Down": {"I_bb": [5, 5]}}, "H": {"Dc": {"en_bb": 0, "I_end": 2, "t_full": 3.1e-5, "x_cv0": 2, "i_B0": 2, "v_pk0": 55.44}, "Down": {"I_bb": [0, 0], "soc_0": .985}}}
A = ba.Auto("T06", UNITS, MODES, {"steps": {"bus": S_["Ts_sim"], "ctrl": S_["Ts_ctrl"], "slow": 1.0}, "fast": D_["Ts"]})
zero = lambda n: ("zero point of the whole topic", "0", n + ".V.v", "V")
SOL = ("sets the time step of the network; it has no voltage and no current", "0", 0, "")
def gate(q, no): return {f"to_{q},from_{q},S2PS_{q}": (f"gate voltage of Q{q[1:]}: output {no} of split_g travels through a tag", f"[g({no})|V]", f"from_{q}", "V")}
P4 = {k_: v for i, q in enumerate(("g1b", "g2b", "g3b", "g4b")) for k_, v in gate(q, 2 * i + 2).items()}
P5 = {k_: v for i, q in enumerate(("g5", "g6", "g7", "g8")) for k_, v in gate(q, i + 1).items()}
FULL = "24 V and 20 A at the bench, the pack is charged"; B_ = "60 V and 10 A at the bench, no mains, the pack feeds the bus"; C_ = "48 V and 12.5 A at the bench, voltage mode"
C = {                                                                    # module: [(moment, run, index of the moment, blocks, own rows)]
 N["1"]: [(f"{FULL}, 20 % of the cycle: Q1 conducts", "A", 0, "V_IN,PS2S_vin last_vin I_IN,PS2S_iin C_IN I_CIN,PS2S_iCin g_1,S2PS_g1 Q1 I_Q1,PS2S_iQ1 g_2,S2PS_g2 Q2 V_SWA,PS2S_vA L1 I_L1,PS2S_iL1 last_iL1 from_bus to_choke heat_now meter_on counts heat_sum time_on T_low P_mean",
              {"I_IN,PS2S_iin": ("current rule at the input: input capacitor, Q1 and Q1b of the other phase", "[p('N1_Buck_Stage.C_IN.i')|A] + [p('N1_Buck_Stage.Q1.ids')|A] + [p('N4_Sync_Multiphase.Q1b.ids')|A]", "PS2S_iin", "A")}),
           ("75 % of the cycle: Q2 conducts, the choke gives its energy to the output", "A", 2, "Q1 Q2 L1 C_IN", {}),
           ("52 % of the cycle, dead time: both gates are 0, the body diode of Q2 takes the current", "A", 4, "Q1 Q2 L1", {})],
 N["2"]: [(f"{B_}, 10 % of the cycle: Q3 conducts", "B", 0, "I_LX,PS2S_iLX V_SWB,PS2S_vB g_3,S2PS_g3 Q3 g_4,S2PS_g4 Q4 I_Q4,PS2S_iQ4 C_OUT I_COUT,PS2S_iCo V_OUT,PS2S_vo last_vo I_OUT,PS2S_io last_io from_choke to_output heat_now meter_on counts heat_sum time_on T_low P_mean",
              {"I_OUT,PS2S_io": ("current rule at the output: both upper switches minus the output capacitor", "−([p('N2_Boost_Stage.Q4.ids')|A]) − ([p('N4_Sync_Multiphase.Q4b.ids')|A]) − ([p('N2_Boost_Stage.C_OUT.i')|A])", "PS2S_io", "A")}),
           ("40 % of the cycle: Q4 conducts, choke and input together feed the output", "B", 1, "Q3 Q4 C_OUT", {}),
           (f"buck region ({FULL}): Q4 stays on for the whole cycle", "A", 0, "Q3 Q4 C_OUT", {})],
 N["3"]: [(f"{FULL}: start of a cycle", "A", 3, "one one_cycle f_times_Ts classic peak_mode D_Amax D_Bmax from_one distance near_48V rest m_low D_A m_high share_Q4 D_B one_m D_both use_A use_B boost_region buck_region ends_A ends_B window_A both_A window_B D_now", {}),
           (f"{C_}: both legs switch", "C", 3, "from_one distance near_48V rest m_low D_A m_high share_Q4 D_B use_A use_B boost_region ends_A ends_B window_A window_B D_now", {})],
 N["4"]: [(f"{FULL}, 20 % of the cycle: phase 1 loads its choke, phase 2 is half a cycle behind", "A", 0, "use_sync phases " + " ".join(P4) + " Q1b Q2b Q3b Q4b L2 I_L2,PS2S_iL2 last_iL2", P4),
           ("75 % of the cycle: now phase 2 loads its choke", "A", 2, "Q1b Q2b Q3b Q4b L2", {})],
 N["5"]: [(f"{FULL}: start of a cycle, step of the controller", "A", 3, "one from_one distance near_48V rest m_low D_A m_high share_Q8", {}),
           ("20 % of the cycle: Q5 and Q8 conduct, the choke current charges the pack", "A", 0, "twice one_half minus_one triangle Q5_on Q6_on Q8_on Q7_on " + " ".join(P5) + " C_BB Q5 Q6 V_SWC,PS2S_vC L_B I_LB,PS2S_iLb last_iLb Q7 Q8 C_PK I_PK,PS2S_ipk last_ipk V_PK,PS2S_vpk last_vpk", P5),
           ("middle of the cycle: Q7 conducts and loads the choke", "A", 1, "triangle Q8_on Q7_on Q5 Q6 Q7 Q8 L_B C_PK", {}),
           (f"{B_}, 10 % of the cycle: the same switches, the current flows the other way", "B", 0, "Q5 Q6 Q7 Q8 L_B I_LB,PS2S_iLb C_PK I_PK,PS2S_ipk", {})],
 N["6"]: [(f"{FULL}: one step of the controller in current mode", "A", 3, "filter_5us divider sample adc_16bit test_sine with_test t t_ctl set_point slope run_ctl stopped ramp V_ref error K_p K_i PI I_range next_i current_mode voltage_mode filter_in sample_in v_low m_ratio m_start m_step m_sine m_fixed current_or_fixed which m_range next_m limit_95 near_set "
              "switched_on over_1 over_2 over_63V fault trip_delay keep latch no_latch no_trip both_may RUN_01 bench_may EN_01 good OK_01 TRIP_01", {}),
           (f"{C_}: one step of the controller", "C", 3, "error K_pv K_iv K_dv PID m_volt which m_range next_m",
              {"K_dv": ("weight · (error − error of the last sample) + memory · last value", "[Dc.b_d] · ([s('error')|V] − ([s('error', 7)|V])) + [Dc.a_d] · ([s('K_dv', 7)|V])", "K_dv", "V")})],
 N["7"]: [(f"{FULL}: one step of the controller, constant current wins", "A", 3, "s_v_pk V_full room_cv I_cv behind_cv follow_cv push_cv x_cv P_cv u_cv s_v_in V_hold room_bus I_bus behind_bus follow_bus push_bus x_bus P_bus u_bus P_bench s_bench with_loss P_total s_oth P_free P_allowed v_low i_power I_cc charge charge_01 i_cc smallest has_charge may_give i_ref "
              "last_q to_choke i_limit s_i_Lb e_i K_pc K_ic v_ahead bus_low ratio m_range next_m one cv_now bus_now s_i_pk small_i nearly not_yet timer long_enough last_full set_full below_re stay full was_full FULL_01 switched_on release EN_01 run_ctl stopped size_i over_24A over_60V fault FAULT_01", {}),
           (f"{B_}: one step of the controller, the bus voltage wins", "B", 3, "room_bus P_bus x_bus u_bus P_bench s_bench with_loss P_free P_allowed i_power smallest may_give i_ref last_q to_choke i_limit e_i K_pc K_ic v_ahead ratio bus_now cv_now", {})],
 N["U"]: [(f"{FULL}, 20 % of the cycle", "A", 0, "V_48nom,S2PS_src V_SRC t mains_there mains_back mains other_trip any_trip trip_01 no_trip topic_5_runs on_01,S2PS_on S_MAINS L_UP R_UPX D_UP C_O R_PATH C_48 V_48,PS2S_v48 last_v48 above_44V P_of_t v_low i_other,S2PS_i48 LOAD_48 supply_12V SGND_ref Solver", {"SGND_ref": zero("SGND_ref"), "Solver": SOL}),
           ("no mains: the source is cut off, and the ideal diode lets no current back", "B", 0, "mains_there mains topic_5_runs on_01 S_MAINS D_UP C_O R_PATH C_48", {})],
 N["L"]: [(f"{FULL}, 20 % of the cycle", "A", 0, "V_BB,PS2S_vbb last_vbb has_voltage t I_of_t i_load,S2PS_ibb LOAD_BB R_BB short_now,S2PS_sb S_SB", {})],
 N["B"]: [(f"{FULL}: start of a cycle, step of the controller", "A", 3, "I_BAT,PS2S_ib sample per_Ah charge V_of_charge,S2PS_oc V_OC R_PK pack_switch,S2PS_pk S_PACK released", {})],
}
PH = ("phase 1", "phase 2"); G8 = ("Q1", "Q1b", "Q2", "Q2b", "Q3", "Q3b", "Q4", "Q4b"); G4 = ("Q5", "Q6", "Q7", "Q8")
COL = {                                                                  # module: [(run, moment, blocks, heads, title)]
 N["3"]: [("A", 0, "last_theta add theta split new_cycle in_time_A in_time_B to_end slope i_L i_ramp reached over_limit trip_A end_A running_A last_A stays_A held_A free_A pulse_A w_A_01 trip_B end_B running_B last_B stays_B held_B free_B pulse_B w_B_01", PH, f"Check <code>{N['3']}</code>: both phases side by side, {FULL}, 20 % of the cycle"),
           ("A", 2, "theta in_time_A to_end slope i_L i_ramp reached trip_A end_A held_A free_A pulse_A", PH, f"Check <code>{N['3']}</code>: 75 % of the cycle, the comparator has ended the pulse of phase 1")],
 N["4"]: [("A", 0, "on_12 on_12_01 w_A_01 not_A low_A low_A_01 w_B_01 not_B high_B high_B_01", PH, f"Check <code>{N['4']}</code>: the wishes for both phases, {FULL}, 20 % of the cycle"),
           ("A", 0, "wanted allowed run dead_time gates Gate_Driver split_g", G8, f"Check <code>{N['4']}</code>: the eight gates at the same moment"),
           ("A", 4, "wanted run dead_time gates Gate_Driver", G8, f"Check <code>{N['4']}</code>: 19 ns after Q1 should turn off. Q1 is off at once, Q2 still waits")],
 N["5"]: [("A", 0, "wanted run dead_time gates Gate_Driver split_g", G4, f"Check <code>{N['5']}</code>: the four gates, 20 % of the cycle"), ("A", 1, "wanted run dead_time gates Gate_Driver", G4, f"Check <code>{N['5']}</code>: the four gates in the middle of the cycle")],
}
ST = {N["6"]: ([("before", "F", 0), ("63 V", "F", 1), ("+ 0.3 µs", "F", 2), ("+ 0.5 µs", "F", 3), ("+ 18 µs", "F", 4)], "over_63V fault trip_delay keep latch no_latch TRIP_01 both_may RUN_01 bench_may EN_01 near_set good OK_01", f"Check <code>{N['6']}</code>: the output goes above 63 V (run F), 500 ns later everything is off"),
      N["7"]: ([("15 µs", "H", 0), ("31 µs", "H", 1), ("46 µs", "H", 2), ("62 µs", "H", 3)], "cv_now small_i nearly not_yet timer long_enough last_full set_full below_re stay full was_full charge i_cc FULL_01", f"Check <code>{N['7']}</code>: the pack becomes full (run H, limit 2 A, timer 31 µs)")}


R = {}                                                                   # module: rows of its check tables; Annex A takes the role of every block from here


def step(n):
    """How to fill the blocks of a module, and what each block does with a real number."""
    O = []; E = []
    for m, r, j, text, own in C[n]:
        q = A.rows(n, r, j, text, own); E.append((m, r, j, q)); O += bk.order(q)
    for r, j, text, *_ in COL.get(n, []): O += text.split()
    R[n] = [x for e in E for x in e[3]]
    t = bk.build(n, list(dict.fromkeys(O)))
    for m, r, j, q in E: t += bk.check(n, r, m, q, k0=j * ba.N, g=lambda i, r=r, j=j: bk.run(r)[f"{n}__split_g__{i}"][j * ba.N], p=lambda x, r=r, j=j: bk.run(r)[x][j * ba.N])
    for r, j, text, heads, cap in COL.get(n, []): t += A.columns(n, r, j, text, heads, cap)
    return t + (A.states(n, *ST[n]) if n in ST else "")


if __name__ == "__main__":
    for n in C:
        try: print(n, len(step(n)))
        except (Exception, SystemExit) as e: print(n, "ERROR", type(e).__name__, str(e)[:300])
    try: print(bk.complete(), "blocks, all in the tables")
    except AssertionError as e: print(e)
