"""How every number in the block fields is made. A line that starts with # is text; the others are formulas in brackets that block_kit.py calculates and compares with the model."""
ORIGIN = {
 # topic 1, upstream
 "[Grid.tau_1*Grid.tau_2 Grid.tau_1+Grid.tau_2 1]": "[0.405e-6|s] · [68.2e-6|s]; is the first number, the second is 0.405 µs + 68.2 µs. Together (τ₁s + 1)(τ₂s + 1)",
 "[Grid.tau_2 0]": "[68.2e-6]; s, the fall time constant of a 1.2/50 µs pulse. [τ₂ 0] means τ₂·s + 0",
 "Grid.R_plug": "# assumed, contact of the plug", "Grid.V_surge": "# 0 = no surge; test F writes 1000 V here", "Grid.V_vec": "# the RMS voltage at the two times; lowest mains = 85 V",
 "Grid.phase": "# 0 = the run starts at a zero crossing", "Grid.plug": "# 1 = plug in the socket, 0 = pulled", "Grid.t_plug": "# two times that cover every run", "Grid.t_vec": "# two times that cover every run", "Grid.t_surge": "# choice, start of the surge",
 "2*pi*Grid.f": "2π · [50|Hz]; in rad/s",
 # topic 1, power path
 "AcIn.R_L": "# line conductor of a normal supply, IEC 60725", "AcIn.R_N": "# neutral conductor, IEC 60725",
 "AcIn.L_L": "[0.15|Ω] / (2π · [50|Hz]); reactance from IEC 60725", "AcIn.L_N": "[0.10|Ω] / (2π · [50|Hz]); reactance from IEC 60725",
 "AcIn.I_fuse": "# choice: 1200 W / 75 V = 16 A at worst, next larger size that stays below 85 % load", "AcIn.I2t_fuse": "# choice, more than the start pulse, see 5.2", "AcIn.R_fuse": "# assumed, cold fuse", "AcIn.R_K1": "# assumed, closed contact",
 "AcIn.G_open": "# assumed, 1 / 1 GΩ", "AcIn.V_mov": "# assumed, varistor of a 300 V AC type", "AcIn.R_mov": "# assumed, slope above the clamping voltage", "AcIn.R_off": "# assumed, varistor at normal voltage", "AcIn.C_mov": "# assumed; this block counts in nF",
 "AcIn.R_inr": "# choice: 375 V / 22 Ω keeps the charging current below 17 A", "AcIn.C_x2": "# register, C_x2", "AcIn.C_x1": "# register, C_x1", "AcIn.C_xd": "# register, C_xd", "AcIn.ESR_x": "# assumed, film capacitor", "AcIn.ESR_y": "# assumed",
 "AcIn.V_x0": "# empty at t = 0", "AcIn.R_dis": "# register: 150 kΩ · 4.2 µF = 0.63 s, safe in less than 2 s", "AcIn.C_y": "# register: the largest value with an earth current below 3.5 mA",
 "AcIn.L_dm": "# choke L2 at the current crest, register", "AcIn.R_dm": "# winding, register", "AcIn.L_cm": "# choke L3, one winding, register", "AcIn.k_cm": "1 − [24e-6|H] / (2 · [2.2e-3|H]); 24 µH is the stray inductance",
 "[AcIn.R_cm AcIn.R_cm]": "[7.1e-3]; Ω for each winding, register", "[AcIn.G_cm AcIn.G_cm]": "[1e-6]; S, very small, only for a stable solver", "AcIn.R_xd": "# register, damping resistor",
 # topic 1, signal path
 "AcIn.K_div": "[1.65|V] / [450|V]; converter range by full scale of the mains voltage", "1/AcIn.K_div": "[450|V] / [1.65|V]; the opposite of K_div", "[AcIn.tau_f 1]": "[3.3e3|Ω] · [10e-9|F]; = 33 µs. [τ_f 1] means τ_f·s + 1. Do not write a 1 in front",
 "AcIn.V_adc": "[3.3|V] / 2; half of the converter range", "-AcIn.V_adc": "−[3.3|V] / 2; the same, negative", "AcIn.LSB": "[3.3|V] / [4096|steps]; 12 bits = 2¹² = 4096 steps",
 "SimCtrl.Ts_ctrl": "1 / [65e3|Hz]; one step per switching cycle", "AcIn.Ts_rms": "10 · [SimCtrl.Ts_ctrl|s]; every tenth step", "ones(1,AcIn.N_rms)/AcIn.N_rms": "1 / round([0.01|s] / [AcIn.Ts_rms|s]); 10 ms = one half cycle = 65 samples, each counts 1/65",
 "AcIn.V_zc": "# choice, above the noise and small against 120 V", "-AcIn.V_zc": "# the same, negative",
 "AcIn.V_on": "# choice, below the lowest mains of 85 V", "AcIn.V_off": "# register, Vac_low_trip; 7 V below V_on, so that it does not chatter", "AcIn.V_hi": "# register, Vac_high_trip", "AcIn.V_hi_ok": "# choice, 5 V below V_hi",
 "AcIn.V_live": "# choice: a mains of 85 V is below 50 V for only 2.7 ms", "AcIn.t_lost": "# register, t_ac_lost, half a cycle", "AcIn.t_nozc": "# choice, a whole cycle without a crossing", "AcIn.t_good": "# register, t_ac_good, ten cycles", "AcIn.t_pfc": "# choice, the relay contact stops bouncing",
 # downstream stand-in, topics 1 and 2
 "Boost.Vf_br": "# bridge diode at 125 °C, register V_f_br", "Boost.Rf_br": "# bridge diode at 125 °C, register R_f_br", "Down.C_in": "# register, C_in", "Down.ESR_in": "# assumed", "Down.C_par": "# assumed, primary ground to earth", "Down.R_par": "# assumed",
 "Down.C_bus": "# register, C400", "Down.ESR": "# register, ESR_hot", "Down.V_bus0": "# empty at t = 0", "Down.Vf_D6": "# assumed, charging diode", "Down.R_D6": "# assumed", "Down.I_cm": "# 0 = off; only the filter test uses it", "Down.I_dm": "# 0 = off; only the filter test uses it",
 "2*pi*AcIn.f_n": "2π · 3 · [65e3|Hz]; third harmonic, in rad/s", "[Down.tau_s 1]": "[10e-6]; s, choice, fast filter of the sensor. [τ_s 1] means τ_s·s + 1", "Down.V_rms_lo": "# choice, no division by zero", "Down.V_rms_hi": "# choice, never reached", "Down.V_bus_lo": "# choice, no division by zero", "Down.V_bus_hi": "# never reached",
 "Specs.Vout_bus": "# specification, V400_nom", "Ctrl.Kp": "# start value of PFC guide 8, designed again in topic 3", "Ctrl.Ki": "# start value of PFC guide 8, designed again in topic 3", "AcIn.P_lim": "# register, P_pfc_max",
 "Down.eta": "[Specs.P_bus|W] / ([1101.4|W] − [21|W] − [6|W]); without the loss of bridge and filter", "Down.P_load": "[1000|W] / 0.96; LLC power by its efficiency", "Down.V_ld_on": "# register, V400_on", "Down.V_ld_off": "# register, V400_off",
 "SimCtrl.Ts_sim": "[SimCtrl.Ts_ctrl|s] / 4; four solver steps per controller step",
 # topic 2
 "Fe.Vf": "# bridge diode at 125 °C, register V_f_br", "Fe.Rf": "# bridge diode at 125 °C, register R_f_br", "Fe.R_link": "# assumed, closed link", "Fe.G_link": "# assumed, 1 / 1 GΩ", "Fe.n_T": "# choice: each half gives the mains voltage",
 **{f"double(Fe.mode=={k})": f"# 1 when Fe.mode is {k}, else 0" for k in range(1, 6)}, "Fe.mode==4": "# 1 when Fe.mode is 4, else 0",
 "Fe.C_in": "# register, C_in", "Fe.ESR_in": "# assumed", "Fe.C_F": "# the bus capacitor used as a filter, C400", "Fe.ESR_F": "# register, ESR_hot", "Fe.V_F0": "# empty at t = 0", "Fe.C_hs": "# assumed, PGND to the heatsink", "Fe.R_hs": "# assumed", "Fe.use_CF": "# 1 connects C_F, only for test C",
 "Fe.Ts_m": "1 / [50|Hz] / 200; 200 samples per mains cycle", "2*pi*Specs.f_line": "2π · [50|Hz]; in rad/s", "ones(1,Fe.N_m)/Fe.N_m": "1 / [200|samples]; mean of one mains cycle", "Fe.S_min": "# choice, no division by zero", "Fe.I1_min": "# choice, no division by zero", "Fe.lim": "# never reached",
 "Fe.V_T": "# assumed, thyristor in conduction", "Fe.R_T": "# assumed", "Fe.I_H": "# assumed, holding current", "Fe.V_GT": "# assumed, trigger level of the block", "Fe.V_gate": "# assumed, above the trigger level of 3 V", "Fe.G_T": "# assumed, 1 / 10 MΩ",
 "Fe.a_t": "# two times that cover every run", "Fe.a_deg": "# the firing angle at the two times", "1/(360*Specs.f_line)": "1 / (360 · [50|Hz]); seconds for one degree",
 "[4*pi*Specs.f_line*Fe.z_bp 0]": "4 · π · [50|Hz] · 0.7; 0.7 is the damping (choice)", "[1 4*pi*Specs.f_line*Fe.z_bp (2*pi*Specs.f_line)^2]": "1; then 4π · 50 · 0.7 = 439.8, then (2π · 50)² = 98,696",
 "Fe.t_lag": "[33e-6|s] + 2 · [SimCtrl.Ts_ctrl|s]; RC filter and two samplings", "Fe.t_end": "# choice, 50 µs before the next half cycle",
 "Fe.R_sr": "[22e-3|Ω] · 1.45; value at 25 °C by the factor when hot (assumed)", "Fe.G_sr": "# assumed, 1 / 10 MΩ", "Fe.V_th": "# assumed, gate threshold", "Fe.V_bd": "# assumed, body diode", "Fe.R_bd": "# assumed, body diode", "Fe.V_g_on": "# choice, outside the zero crossing", "Fe.V_g_off": "# choice, 5 V below V_g_on",
 "Down.R_test": "# choice, load of the comparison", "Down.P_cp*(Down.load_kind==3)": "# 0, only for load 3: then P_cp = 1041.7 W", "Down.V_cp_lo": "# choice, no division by zero", "Down.V_cp_hi": "# never reached", "double(Down.load_kind==1)": "# 1 when the PFC is the load", "double(Down.load_kind==2)": "# 1 when R_TEST is the load",
}
