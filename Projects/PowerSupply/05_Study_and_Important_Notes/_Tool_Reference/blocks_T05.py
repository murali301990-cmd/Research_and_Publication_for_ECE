"""Block-by-block tables of topic 5. The rows come from block_auto.py (wiring of the model + record of a run); here are the moments, the units and the rows that need their own words.

Runs: A LLC, C two-switch forward, D full bridge, B half bridge, E phase-shifted bridge (all 400 V, full load, 0.31 ms after the start), G averaged stage with the optocoupler, H short circuit.
"""
import json, math
import block_kit as bk, block_auto as ba
bk.setup("T05")
I, S_ = bk.M["val"]["Iso"], bk.M["val"]["SimCtrl"]; h = I["Ts"][0]; Tv = 1.5384615384615384e-4
N = {m: n for m, n in zip("0123456789D", ("N0_Bus_Link", "N1_Flyback", "N2_Two_Switch_Forward", "N3_Half_Full_Bridge", "N4_Phase_Shift_Bridge", "N5_LLC_Resonant", "N6_HF_Transformer", "N7_Synchronous_Rectifier", "N8_Isolated_Feedback", "UP_T01_T03_PFC", "DOWN_T06_48V_Bus"))}
yn = "yes/no"; AB = ("A", "B")
UNITS = {**{n: "V" for n in "v_link v_link_low last_v12 v12_low divider V_TL431 error last_vb v_low by_2n R_x_ drop rest E_0 not_neg E_out last_vm size_v metered_v mean_v last_v v_sd last_vo v_o48 filter_10us sample adc_12bit to_volts V_ref48 test_sine with_test last_v48 V_pk soft_start sample_ref sample_vb error_v notch_100 half_cycle".split()},
         **{n: "A" for n in "last_iQ to_current smaller i_cmd i_in i_out last_iL by_step last_iav i_bus last_ip last_iA last_iB i_A i_B i_sd in_winding i_p size_i i_load i_pfc".split()}, **{n: "W" for n in "half_L_f eta power R_p_ R_s_ p_cu P_cu P_core P_tr heat_now P_each P_load P_of_t Kp_v Ki_v P_sum P_limit P_bus".split()},
         **{n: "" for n in "theta u K_pa K_ia TL431 opto half_cycle half_u later shifted wrap one_cycle one one_lam lam_ by_f_r inverse slope above_f_r inv_sq gain_line gain_M alpha beta f_alpha B_beta both_ K_p K_i K_d PID u_range CTR_ optocoupler digital_isolator path u_limits times_Ts last_phase add phase pulsating".split()},
         **{n: "Hz" for n in "f_sw f_top f_range f_llc f_fixed f_used".split()}, **{n: yn for n in "switched clock_65k above_100V aux_good used used_2 half full used_01 EN AUX_OK BUS_OK TRIP_ALL PG meter_on use_sr link_1 link_2 link_3 averaged isolator pulses_ok above_44V PFC_RUN run_ctl short_now mains_good pfc_on no_trip run gate_01 W2 W3 W4 W5 split_g gate_B3 gate_B4".split()},
         **{n: "V" for n in "Gate_Driver_A Gate_Driver_F Gate_Driver_B1 Gate_Driver_B2 Gate_Driver_B3 Gate_Driver_B4 Gate_Driver_C1 Gate_Driver_C2 Gate_Driver_D1 Gate_Driver_D2 Gate_Driver_L1 Gate_Driver_L2 Gate_Driver_S".split()},
         "time_on": "s", "T_low": "s", "square": "A²", "square_p": "A²", "square_A": "A²", "square_B": "A²", "both_s": "A²", "sum_v": "Vs", "sum_cu": "Ws", "heat_sum": "Ws", "volt_sec": "Vs", "B_peak": "T", "to_flux": "T", "rise_tr": "K", "T_air": "K", "T_hot5": "K", "charge": "As", "sample": "V", "charge_before": "As", "new_charge": "As", "t": "s",
         "N0_Bus_Link": {"sample": "As"}, "N1_Flyback": {"slope": "A/s", "soft_start": "A"}, "N8_Isolated_Feedback": {"slope": "V/s", "error": "V"}, "UP_T01_T03_PFC": {"slope": "V/s"}, "N7_Synchronous_Rectifier": {"split_g": "V"}, "N2_Two_Switch_Forward": {"both": yn}, "N3_Half_Full_Bridge": {"both": yn}, "N4_Phase_Shift_Bridge": {"both": yn}, "N5_LLC_Resonant": {"both": yn}}
START = {"t_m": 1e-4, "on_0": 1, "v_0": 48}; PFC = {"t_ac": 5e-5, "t_pfc": 7e-5}
MODES = {r: {"Iso": {**START, "mode": k}, "Up": PFC} for r, k in (("A", 1), ("C", 2), ("B", 3), ("D", 4), ("E", 5), ("H", 1))}; MODES["G"] = {"Iso": {**START, "mode": 6, "fb": 2, "k_res": 2}, "Up": PFC}
A = ba.Auto("T05", UNITS, MODES, {"BUS_OK": 1, "TRIP_ALL": 0, "PFC_RUN": 1, "steps": {"bus": S_["Ts_sim"], "ctrl": S_["Ts_ctrl"], "slow": Tv}})
zero = lambda n, *more, w="zero point of this side": (", ".join((n, *more)), w, "0", n + ".V.v", "V")
SOL = ("sets the time step of the network; it has no voltage and no current", "0", 0, "")
FULL = "400 V, full load, 0.31 ms after the start"
C = {                                                                    # module: [(moment, run, index of the moment, blocks, own rows)]
 N["0"]: [(f"LLC converter, {FULL}", "A", 0, "V_BUS5,PS2S_vb last_vb V_LINK5,S2PS_vb LGND_ref Solver_5 I_LINK5,PS2S_iL last_iL charge sample charge_before new_charge by_step,S2PS_iB I_BUS5", {"LGND_ref": zero("LGND_ref")[1:], "Solver_5": SOL})],
 N["1"]: [(f"bus 400 V, 1.15 µs after the clock: Q_A conducts", "A", 1, "above_100V off switched clock_65k window slope soft_start last_v12 divider V_TL431 error K_pa K_ia TL431 opto to_current smaller i_cmd last_iQ peak last_trip trip_or_stay tripped not_yet gate_QA Gate_Driver_A,S2PS_gA "
             "L_LA L_A T_A Q_A I_QA,PS2S_iQ V_QA,PS2S_vQ D_CL C_CL R_CL AGND D_A I_DA,PS2S_iD C_A R_A V_12,PS2S_v12 aux_good I_AVL I_AVA", {"AGND": zero("AGND")[1:]}),
           ("77 ns after Q_A has turned off: the leakage inductance pushes its current into the clamp", "A", 9, "Q_A D_CL C_CL R_CL T_A D_A", {}),
           ("2.9 µs after the clock: the energy flows to the 12 V side", "A", 2, "Q_A L_A T_A D_A I_DA C_A", {}),
           ("the same stage without switching, run with Iso.mode = 6", "G", 0, "square half_L_f v_link_low i_in,S2PS_iAL I_AVL eta v12_low i_out,S2PS_iAA I_AVA", {})],
 N["2"]: [(f"two-switch forward, {FULL}: power pulse, 20 % of the cycle", "C", 0, "used_2,Link_Driver_2 J_F1 J_F2 used on_time pulse_F dead_time Gate_Driver_F,S2PS_gF SR_on power_time free_time FW_on both W2_01 Q_F1 Q_F2 D_F1 D_F2", {}),
           ("50 % of the cycle: the core gives its energy back through D_F1 and D_F2", "C", 1, "on_time pulse_F SR_on power_time free_time FW_on Q_F1 Q_F2 D_F1 D_F2", {})],
 N["3"]: [(f"full bridge, {FULL}: 20 % of the cycle, Q_B1 and Q_B4 conduct", "D", 0, "half,to_half full,to_full used_3 used_01,to_any,from_31,Link_Driver_31 from_32,Link_Driver_32 from_33,Link_Driver_33 J_B1 J_B2 J_B3 half_u time_A pulse_A half_cycle later second_half time_B pulse_B dead_A dead_B gA_01 gB_01 gate_B3 gate_B4 Gate_Driver_B1,to_g1,from_g1,S2PS_gB1 Gate_Driver_B2,to_g2,from_g2,S2PS_gB2 Gate_Driver_B3,to_g3,from_g3,S2PS_gB3 Gate_Driver_B4,to_g4,from_g4,S2PS_gB4 "
             "power_A power_B free_A free_B SR_A SR_B both W3_01 Q_B1 Q_B2 Q_B3 Q_B4 C_S1 C_S2", {"from_32,Link_Driver_32": ("command of link J_B2: the second leg, only for the full bridge", "[1|yes/no]", "J_B2.vT", yn), "from_33,Link_Driver_33": ("command of link J_B3: the two capacitors, only for the half bridge", "[0|yes/no]", "J_B3.vT", yn)}),
           ("45 % of the cycle: no switch conducts, the choke current flows through both rectifiers", "D", 1, "pulse_A pulse_B free_A free_B SR_A SR_B Q_B1 Q_B2", {}),
           ("half bridge, 20 % of the cycle: the capacitors replace the second leg", "B", 0, "half full J_B2 J_B3 Q_B1 Q_B2 Q_B3 C_S1 C_S2", {})],
 N["4"]: [(f"phase-shifted bridge, {FULL}: 20 % of the cycle, Q_C1 and Q_D2 conduct", "E", 0, "used,to_on,from_on,from_on2,Link_Driver_4 J_P1 J_P2 run half_u shifted one_cycle wrap phase_C phase_D low_C0 low_D0 high_C low_C high_D low_D dead_C1 dead_C2 dead_D1 dead_D2 on_C1 on_C2 on_D1 on_D2 Gate_Driver_C1,to_gC1,from_gC1,S2PS_gC1 Gate_Driver_C2,to_gC2,from_gC2,S2PS_gC2 Gate_Driver_D1,to_gD1,from_gD1,S2PS_gD1 Gate_Driver_D2,to_gD2,from_gD2,S2PS_gD2 "
             "plus_now plus_then plus minus_now minus_then minus no_plus no_minus SR_A SR_B both W4_01 Q_C1 Q_C2 Q_D1 Q_D2 C_C C_D L_R4 V_C,PS2S_vC V_D,PS2S_vD", {}),
           ("45 % of the cycle: Q_C1 and Q_D1 are on together, the primary current runs in a circle", "E", 1, "high_C high_D plus_now minus_now Q_C1 Q_C2 Q_D1 Q_D2 L_R4", {})],
 N["5"]: [(f"LLC converter, {FULL}, 1.9 µs after Q_L1 was released", "A", 2, "used,to_on,from_on,Link_Driver_5 J_L1 J_L2 both W5_01 run first_half other_half high low dead_1 dead_2 on_1 on_2 Gate_Driver_L1,to_gL1,from_gL1,S2PS_gL1 Gate_Driver_L2,to_gL2,from_gL2,S2PS_gL2 Q_L1 Q_L2 C_HB L_R5 C_R V_HB,PS2S_vHB V_CR,PS2S_vCr averaged", {}),
           ("dead time: both gates are 0, the current in the tank recharges the leg", "A", 8, "on_1 on_2 Q_L1 Q_L2 C_HB", {}),
           ("averaged stage, run with Iso.mode = 6, 400 V, full load", "G", 0, "averaged by_f_r one inverse inv_sq lam_ one_lam gain_line v_low by_2n last_iav R_x_ slope above_f_r drop rest E_0 gain_M not_neg E_out E_AV,S2PS_E L_E I_AVO,PS2S_iav D_AV power i_bus I_AV5,S2PS_iAV5", {})],
 N["6"]: [(f"LLC converter, {FULL}", "A", 2, "I_P,PS2S_ip L_LK L_M I_M,PS2S_im R_C V_M,PS2S_vm T_A T_B R_SA R_SB to_flux meter_on time_on T_low last_ip square_p R_p_ square_A square_B both_s R_s_ p_cu sum_cu P_cu last_vm size_v metered_v sum_v mean_v volt_sec B_peak beta B_beta alpha f_alpha both_ P_core P_tr rise_tr T_air T_hot5", {})],
 N["7"]: [(f"LLC converter, {FULL}: winding A feeds the output", "A", 2, "link_1,Link_Driver_S1 J_S1 link_2,Link_Driver_S2 J_S2 link_3,Link_Driver_S3 J_LO Q_SA I_SA,PS2S_iA V_SA,PS2S_vA Q_SB I_SB,PS2S_iB V_SB,PS2S_vB v_sd may_conduct use_sr allowed last_v conducts delay_80ns wants_on last_g g_375ns was_off hold on_or_held blocks last_arm gate_SR is_off just_off stays keeps armed gate_01 Gate_Driver_S split_g,S2PS_gA,S2PS_gB "
             "SGND_ref L_O I_LO,PS2S_iLo C_O V_O5,PS2S_vo last_vo R_PATH I_O5,PS2S_io last_iA last_iB in_winding i_sd meter_on heat_now heat_sum time_on T_low P_each", {"SGND_ref": zero("SGND_ref")[1:]}),
           ("the first 40 ns of a pulse: the current flows through the body diode, the driver still waits", "A", 5, "Q_SA conducts delay_80ns gate_SR", {})],
 N["8"]: [("averaged stage with the optocoupler, 400 V, full load", "G", 0, "over_62V size_i over_current fault trip_delay keep latch no_latch no_trip run last_run run_ctl stopped TRIP_01 filter_10us divider sample adc_12bit to_volts above_44V good PG_01 slope V_ref48 test_sine with_test error K_p K_i PID u_range CTR_ optocoupler digital_isolator isolator path u_limits f_top f_range f_llc f_fixed f_used times_Ts last_phase add one_cycle phase pulses_ok enable EN_01",
             {"test_sine": ("amplitude 0: no test signal", "0", "test_sine", "V")}),
           (f"two-switch forward, {FULL}: here the controller also has a D part", "C", 0, "K_p K_i K_d PID f_fixed f_used", {"K_d": ("weight · (error − error of the last sample) + memory · last value", "[at(Iso.b_d, 2)] · ([s('error')|V] − ([s('error', 7)|V])) + [Iso.a_d] · ([s('K_d', 7)])", "K_d", "")})],
 N["9"]: [("averaged run, full load, 24.6 ms after the start", "G", 0, "mains_good pfc_on no_trip run V_pk V_PEAK,S2PS_pk R_UP D_UP PGND_ref Solver V_UP,PS2S_v last_v stopped slope soft_start sample_ref sample_vb error_v notch_100 Kp_v Ki_v P_sum P_limit eta pulsating P_bus v_low i_pfc I_PFC,S2PS_ip",
             {"PGND_ref": zero("PGND_ref")[1:], "Solver": SOL, "pulsating": ("the power of a mains with 50 Hz comes in humps of 100 Hz", "1 + sin(4π · 50 Hz · t − 90°) ⇒ [1 + math.sin(4*math.pi*50*tG - math.pi/2)]", "pulsating", ""),
              "notch_100": ("filter of second order: this value and the two before, 154 µs apart", "[Pfc.nb[0]] e0".replace("[Pfc.nb[0]] e0", "[at(Pfc.nb)] · ([s('error_v')]) + ([at(Pfc.nb,2)]) · ([s('error_v',8)]) + [at(Pfc.nb,3)] · ([s('error_v',9)]) − ([at(Pfc.na,2)]) · ([s('notch_100',8)]) − [at(Pfc.na,3)] · ([s('notch_100',9)])"), "notch_100", "V")})],
 N["D"]: [(f"LLC converter, {FULL}", "A", 0, "C_48 R_48 V_48,PS2S_v48 last_v48 v_low t P_of_t P_load i_load Load_48,S2PS_i48 short_now,S2PS_sc S_SC", {"t": ("time of the run", "[tA|s]", "t", "s"), "P_of_t": ("table of the load: 1000 W at all times", "[1000|W]", "P_of_t", "W")})],
}
ST = {N["7"]: ([("gate opens", "A", 5), ("+ 0.2 µs", "A", 1), ("before it closes", "A", 6), ("+ 1 step", "A", 7), ("+ 2 steps", "A", 8)], "may_conduct allowed last_v conducts delay_80ns wants_on last_g g_375ns was_off hold on_or_held blocks last_arm gate_SR is_off just_off stays keeps armed", "Check <code>N7_Synchronous_Rectifier</code>: one pulse of Q_SA, from the body diode to the end"),
      N["8"]: ([("before", "H", 0), ("8.8 µs", "H", 1), ("9.2 µs", "H", 2), ("17 µs", "H", 3)], "size_i over_current over_62V fault trip_delay keep latch no_latch run TRIP_01 stopped enable EN_01", "Check <code>N8_Isolated_Feedback</code>: short circuit on the 48 V bus at 0 µs, the primary current reaches 16 A, the trip follows 500 ns later")}


R = {}                                                                   # module: rows of its check tables; Annex A takes the role of every block from here


def step(n):
    """How to fill the blocks of a module, and what each block does with a real number."""
    O = []; E = []
    for m, r, k, text, own in C[n]:
        q = A.rows(n, r, k, text, own); E.append((m, r, k, q)); O += bk.order(q)
    R[n] = [x for e in E for x in e[3]]; env = dict(tA=A.t("A", 0), tG=A.t("G", 0))
    t = bk.build(n, O) + "".join(bk.check(n, r, m, q, k0=k * ba.N, **env) for m, r, k, q in E)
    return t + (A.states(n, *ST[n]) if n in ST else "")


if __name__ == "__main__":
    for n in C:
        try: print(n, len(step(n)))
        except (Exception, SystemExit) as e: print(n, "ERROR", type(e).__name__, str(e)[:300])
    try: print(bk.complete(), "blocks, all in the tables")
    except AssertionError as e: print(e)
