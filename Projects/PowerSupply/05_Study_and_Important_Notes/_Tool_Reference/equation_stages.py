"""Functional stages of every module for the equation annex: (title, blocks). a+b = one row for equal parts or for a chain of blocks. Every block of a module must appear once."""
STAGES = {
"UP_Utility_Grid": [
 ("The mains voltage", "t V_rms_of_t Sine v_mains"), ("The surge pulse", "Surge Shape_1_2_50us v_total"), ("From number to voltage, and the plug", "S2PS_v V_grid Plug_of_t S2PS_plug Plug PE_ground Solver")],
"N1_Mains_Impedance": [("Line wire", "R_L L_L"), ("Neutral wire", "R_N L_N")],
"N2_Fuse_Surge_Inrush": [("Fuse and current sensor", "F1 I_AC PS2S_i i_ac"), ("Surge protection", "RV1 I_RV1 PS2S_imov log_imov"), ("Inrush resistor and relay", "K1_ON K1_Driver K1 R_INR")],
"N3_X_Capacitor_Discharge": [("Capacitor and its discharge resistor", "C_X2 R_DIS"), ("Voltage sensor", "V_X PS2S_vx log_vx")],
"N4_EMI_Filter": [("Common-mode choke", "L3"), ("Capacitors to earth", "C_Y1+C_Y2"), ("Differential-mode filter and damping", "L2 C_X1 C_XD R_XD")],
"N5_Sensing_Zero_Crossing": [("Divider and filter", "V_AC PS2S_vac K_div RC_filter"), ("A/D converter", "ADC_range ADC_sample ADC_12bit to_volts v_ac"), ("Zero crossing", "ZC_detector half_wave log_half_wave"), ("RMS value over one half cycle", "RMS_sample square half_cycle_mean root V_RMS")],
"N6_Lockout_Brownout_Dropout": [
 ("Is the mains there?", "v_ac size above_V_live one_a Dropout_timer not_lost half_wave one_b Unplug_timer has_crossings"), ("Is the RMS value inside the window?", "V_RMS Brownout_82_75 Too_high_275_270 AC_GOOD"),
 ("Good for 200 ms?", "not_good one_c Good_timer good_200ms ok"), ("Close K1 at a zero crossing, and keep it closed", "last_half_wave crossing last_K1 at_crossing K1"),
 ("20 ms later the PFC may run", "K1_off one_d Relay_timer closed_20ms run"), ("Outputs as numbers", "num_1 AC_OK num_2 K1_ON num_3 PFC_EN")],
"DOWN_T02_Bridge_T03_PFC_T04_Bus": [
 ("Noise sources for the filter test", "dm_noise S2PS_dm I_DM cm_noise S2PS_cm I_CM"), ("Bridge and input capacitor", "D1+D2+D3+D4 C_IN C_par"), ("Measured voltages", "V_RECT PS2S_vr filter_vr log_vr V_BUS PS2S_vb v_bus filter_vb sample_vb"),
 ("Voltage loop of the PFC", "V_ref error Kp PFC_EN off Ki Integral P_sum P_limit"), ("Input current of the PFC", "V_RMS V_rms_min g g_on i_in S2PS_in PFC_in"), ("Output current of the PFC", "p_in eta V_bus_min i_out S2PS_out PFC_out"),
 ("Bus, load and bypass diode", "Load_385_350 P_load i_load S2PS_load Load C_BUS D6")],
"N1_Half_and_Full_Wave": [
 ("Which rectifier is connected", "is_mode_1 Link_Driver_1 J1+J2 is_mode_2 Link_Driver_2 J3"), ("Transformer with centre tap", "T11a T11b"), ("Diodes", "D11+D12+D13"), ("Measured diode voltages", "V_D11 PS2S_1 log_v_D11 V_D12 PS2S_2 log_v_D12")],
"N2_Diode_Bridge": [("Connection", "is_mode_3 Link_Driver_3 J4+J5"), ("Bridge", "D1+D2+D3+D4"), ("Measured current and voltage of D1", "I_D1 PS2S_1 log_i_D1 V_D1 PS2S_2 log_v_D1")],
"N3_Capacitor_Filter": [("Current behind the bridge", "I_RECT PS2S_i log_i_rect"), ("Capacitors", "C_IN use_C_F Link_Driver_10 J10 C_F C_HS"), ("Rectified voltage", "V_RECT PS2S_v v_rect")],
"N4_Power_Factor_Harmonics": [
 ("Sensors and samples", "I_IN PS2S_i log_i_in i_sample V_IN PS2S_v log_v_in v_sample"), ("RMS values and power over one mains cycle", "i_i mean_i_i I_rms v_v mean_v_v V_rms i_v mean_i_v log_P_in"), ("Power factor", "S S_min P_by_S PF"),
 ("The 50 Hz part of the current", "sin_1 i_sin mean_i_sin sin_sq cos_1 i_cos mean_i_cos cos_sq sum_sq I1_sq"), ("Harmonic distortion", "rest_sq no_neg I1_min ratio root percent THD")],
"N5_Thyristor_Bridge": [
 ("Connection", "is_mode_4 Link_Driver_4 J6+J7"), ("Sign of the mains without phase error", "v_ac band_pass sample positive negative"), ("Firing time", "t alpha_of_t log_alpha to_seconds t_lag t_fire one Half_timer fire pulse_end"),
 ("Gate logic", "AC_OK ok on_4 run gate_Q11 gate_Q12"), ("Gate drivers", "Gate_Driver_11 S2PS_11 log_g11 Gate_Driver_12 S2PS_12 log_g12"), ("Bridge", "Q11+Q12 D14+D15")],
"N6_Active_Bridge": [
 ("Connection", "is_mode_5 Link_Driver_5 J8+J9"), ("Which pair may conduct", "v_ac positive minus negative AC_OK on_5 gate_Q21_Q24 gate_Q22_Q23"), ("Gate drivers", "Gate_Driver_21 S2PS_21 log_g21 Gate_Driver_22 S2PS_22 log_g22"),
 ("Bridge", "Q21+Q22+Q23+Q24"), ("Measured voltage of Q21", "V_Q21 PS2S_1 log_v_Q21")],
"DOWN_T03_PFC_T04_Bus": [
 ("Test resistor", "is_resistor Link_Driver_11 J11 R_TEST"), ("Measured voltages", "V_RECT PS2S_vr filter_vr V_BUS PS2S_vb v_bus filter_vb sample_vb"), ("Voltage loop of the PFC", "V_ref error Kp PFC_EN off Ki Integral P_sum P_limit"),
 ("Input current: PFC or constant power", "V_RMS V_rms_min g is_PFC g_on i_pfc P_cp V_cp_min i_cp i_sum S2PS_in PFC_in"), ("Output current of the PFC", "p_in eta V_bus_min i_out S2PS_out PFC_out"), ("Bus, load and bypass diode", "Load_385_350 P_load i_load S2PS_load Load C_BUS D6")]}
# what a signal is for, in general; the tables of section 5 describe one moment of one run instead
_PV = {"PS2S_vr": "rectified voltage as a number", "PS2S_vb": "bus voltage as a number", "filter_vr": "smooths the measured voltage", "filter_vb": "smooths the measured voltage", "sample_vb": "bus voltage at the controller step",
 "error": "wanted minus measured bus voltage", "Kp": "proportional part of the power", "Ki": "speed of the integral part", "Integral": "integral part of the power; held at 0 while the PFC is off", "P_limit": "power demand, never negative and never above the limit",
 "off": "1 while the PFC is off; it resets the integral part", "S2PS_out": "command of the current source PFC_out", "S2PS_load": "command of the current source Load", "S2PS_in": "command of the current source PFC_in", "g": "conductance that the PFC shows to the mains", "Load_385_350": "the load starts at 385 V and stops at 350 V"}
ROLE = {"v_ac": "measured mains voltage", "half_wave": "1 in the positive half cycle", "V_RMS": "RMS value of the mains", "AC_OK": "1 = the mains is good", "K1_ON": "1 = close the relay", "PFC_EN": "1 = the PFC may run", "i_ac": "mains current", "v_bus": "bus voltage", "v_rect": "rectified voltage",
 "PF": "power factor", "THD": "harmonic distortion in percent", "t": "time",
 "UP_Utility_Grid": {"V_rms_of_t": "RMS voltage along a table, so a test can change it", "Sine": "sine with an RMS value of 1", "Surge": "step that starts the surge pulse", "S2PS_v": "command of the voltage source", "Plug_of_t": "1 = the plug is in the socket, along a table", "S2PS_plug": "command of the switch Plug"},
 "N2_Fuse_Surge_Inrush": {"PS2S_i": "mains current as a number", "PS2S_imov": "varistor current as a number", "K1_Driver": "command of the relay contact"}, "N3_X_Capacitor_Discharge": {"PS2S_vx": "voltage of the X capacitor as a number"},
 "N5_Sensing_Zero_Crossing": {"PS2S_vac": "mains voltage as a number", "K_div": "small voltage at the pin of the controller", "RC_filter": "filter in front of the A/D converter", "ADC_range": "the converter cannot measure outside its range", "ADC_sample": "the converter reads once per controller step", "ADC_12bit": "whole converter steps only",
  "to_volts": "back to volts of the mains", "ZC_detector": "1 above the positive limit, 0 below the negative one", "RMS_sample": "every tenth controller step", "half_cycle_mean": "mean of the squares over one half cycle"},
 "DOWN_T02_Bridge_T03_PFC_T04_Bus": {**_PV, "dm_noise": "noise between the wires, 0 in normal runs", "cm_noise": "noise against earth, 0 in normal runs", "S2PS_dm": "command of the current source I_DM", "S2PS_cm": "command of the current source I_CM", "g_on": "0 while the PFC is off", "i_in": "the input current follows the voltage"},
 "N1_Half_and_Full_Wave": {"is_mode_1": "1 = half-wave rectifier", "is_mode_2": "1 = full-wave rectifier with centre tap", "Link_Driver_1": "command of the links", "Link_Driver_2": "command of the link", "PS2S_1": "voltage of D11 as a number", "PS2S_2": "voltage of D12 as a number"},
 "N2_Diode_Bridge": {"is_mode_3": "1 = diode bridge", "Link_Driver_3": "command of the links", "PS2S_1": "current of D1 as a number", "PS2S_2": "voltage of D1 as a number"},
 "N3_Capacitor_Filter": {"use_C_F": "1 = the big capacitor is connected", "Link_Driver_10": "command of the link", "PS2S_i": "current behind the bridge as a number", "PS2S_v": "rectified voltage as a number"},
 "N4_Power_Factor_Harmonics": {"PS2S_i": "input current as a number", "PS2S_v": "input voltage as a number", "i_sample": "200 samples in one mains cycle", "v_sample": "200 samples in one mains cycle", "mean_i_i": "mean over one mains cycle", "mean_v_v": "mean over one mains cycle", "mean_i_v": "mean over one mains cycle: the real power", "mean_i_sin": "mean over one mains cycle",
  "mean_i_cos": "mean over one mains cycle", "I_rms": "RMS current", "V_rms": "RMS voltage", "S": "apparent power", "S_min": "never below 1 VA, so nothing is divided by 0", "P_by_S": "real power / apparent power", "cos_1": "the same sine, 90° earlier", "sum_sq": "half of the squared 50 Hz current", "I1_sq": "squared RMS value of the 50 Hz current",
  "rest_sq": "squared RMS value of all harmonics", "no_neg": "never negative", "I1_min": "nothing is divided by 0", "ratio": "harmonics / 50 Hz part, squared", "root": "harmonics / 50 Hz part", "percent": "the same in percent"},
 "N5_Thyristor_Bridge": {"is_mode_4": "1 = thyristor bridge", "Link_Driver_4": "command of the links", "band_pass": "gain 1 and no phase shift at 50 Hz, less at every other frequency", "sample": "value at the controller step", "positive": "1 in the positive half cycle", "negative": "1 in the negative half cycle", "alpha_of_t": "firing angle along a table", "to_seconds": "angle as a time",
  "t_fire": "the timer starts late, so the pulse must come earlier", "Half_timer": "time since the last zero crossing", "fire": "1 = the firing time is reached", "pulse_end": "1 = the half cycle is not over yet", "ok": "the mains is good, as true or false", "on_4": "1 = thyristor bridge", "gate_Q11": "Q11 fires in the positive half cycle", "gate_Q12": "Q12 fires in the negative half cycle",
  "Gate_Driver_11": "true becomes the gate voltage", "Gate_Driver_12": "true becomes the gate voltage", "S2PS_11": "gate voltage of Q11", "S2PS_12": "gate voltage of Q12"},
 "N6_Active_Bridge": {"is_mode_5": "1 = active bridge", "Link_Driver_5": "command of the links", "on_5": "1 = active bridge", "minus": "mains voltage with the other sign", "positive": "1 above the upper limit, 0 below the lower one", "negative": "the same for the other half cycle", "Gate_Driver_21": "true becomes the gate voltage", "Gate_Driver_22": "true becomes the gate voltage",
  "S2PS_21": "gate voltage of Q21 and Q24", "S2PS_22": "gate voltage of Q22 and Q23", "PS2S_1": "voltage of Q21, source to drain, as a number"},
 "DOWN_T03_PFC_T04_Bus": {**_PV, "is_resistor": "1 = test resistor as the load", "Link_Driver_11": "command of the link", "is_PFC": "1 = PFC as the load", "g_on": "0 while the PFC is off or not used", "i_pfc": "the PFC current follows the voltage", "P_cp": "power of the load with constant power, 0 if it is not used", "V_cp_min": "limits of the division", "i_cp": "current of the load with constant power", "i_sum": "current of both loads"}}
