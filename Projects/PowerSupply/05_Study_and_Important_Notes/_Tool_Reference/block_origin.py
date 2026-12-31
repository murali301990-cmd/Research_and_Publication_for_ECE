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

TOPIC = {"T03": {
 "SimCtrl.Ts_sim": "[SimCtrl.Ts_ctrl|s] / 200; 200 solver steps in one switching cycle", "SimCtrl.Ts_log": "5 · [SimCtrl.Ts_sim|s]; 40 stored points in one cycle", "Down.V_bus0": "# 0 = empty; most tests start with 400 V",
 "Down.P_t": "# two times that cover every run; test G writes load steps here", "Down.P_w": "[1000|W] / 0.96; LLC power by its efficiency",
 **{f"double(Pfc.mode=={k})": f"# 1 when Pfc.mode is {k}, else 0" for k in range(1, 6)},
 # power path
 "Pfc.R_link": "# assumed, closed link", "Pfc.G_link": "# assumed, 1 / 1 GΩ", "Pfc.V_gate": "# register, V_drv", "Pfc.V_th": "# choice, half of the gate voltage", "Pfc.G_off": "# assumed, 1 / 10 MΩ", "Pfc.V_bd": "# assumed, body diode", "Pfc.R_bd": "# assumed, body diode",
 "Pfc.N_1": "# register, N_pfc", "Pfc.i_tab": "# 0 to 60 A in steps of 0.5 A", "Pfc.phi_tab": "# sum of L(i) · 0.5 A, divided by 48 turns, see 5.1", "Pfc.R_L1": "1.724e-8 · (1 + 0.00393 · 80) · 48 · 0.0894 / (π / 4 · 0.0018²); copper at 100 °C, 48 turns of 89.4 mm, wire 1.8 mm",
 "Pfc.V_f": "# SiC diode at 125 °C, register V_f_sic", "Pfc.R_f": "# SiC diode at 125 °C, register R_f_sic", "Pfc.Vf_D6": "# assumed, bypass diode", "Pfc.R_D6": "# assumed, bypass diode",
 "Pfc.R_on": "[0.040|Ω] · (1 + 1.265 · 75 / 125); 40 mΩ at 25 °C, 2.265 times more at 150 °C, used here at 100 °C",
 "Pfc.V_avg": "[Pfc.V_f|V] · [Pfc.I_Dav|A] / [Pfc.I_Lav|A]; D5 conducts only a part of the time", "Pfc.R_avg": "([Pfc.R_on|Ω] · ([Pfc.I_Q|A])² + [Pfc.R_f|Ω] · ([Pfc.I_D|A])²) / ([Pfc.I_L|A])²; same heat as Q1 and D5 together",
 "Pfc.t_stuck": "# 1000 s = never; test H writes the time of the fault here",
 # sizing meter
 "Pfc.t_m": "# choice: a whole number of half cycles before the end of the run", "Pfc.T_min": "# choice, no division by zero", "Pfc.B_tab": "# the flux table divided by the core area of 360 mm²", "Pfc.T_hs": "# register, T_hs",
 "Pfc.k_sw": "0.5 · [400|V] · ([34.57e-9|s] + [26.4e-9|s]) · [65e3|Hz]; the two crossing times are in 5.2", "Pfc.P_cap": "([12.6e-6|J] + [34e-9|C] · [400|V] − [5.2e-6|J]) · [65e3|Hz]; E_oss of Q1, charge and energy of D5",
 "Pfc.R_thQ": "0.55 + 0.5; junction to case + pad (assumed)", "Pfc.R_thD": "1.38 + 0.5; junction to case + pad (assumed)",
 # critical conduction, two phases, totem pole
 "Pfc.L_3": "# choice, see 5.3", "Pfc.R_L3": "# assumed", "Pfc.K_3": "2 · [Pfc.L_3|H]; on-time = 2 · L3 · g", "Pfc.I_z": "# choice, zero current detected",
 "Pfc.L_4": "2 · [Pfc.L_pk|H]; half the current, twice the inductance of L1 at the crest", "Pfc.R_4A": "# the same as L1", "Pfc.R_4B": "1.2 · [Pfc.R_4A|Ω]; 20 % more on purpose", "Pfc.K_bal": "2π · [300|Hz] · [Pfc.L_4|H] / [400|V] / 2; balance with 300 Hz (choice)",
 "Pfc.L_5": "# the inductance of L1 at the crest", "Pfc.R_hf": "[0.040|Ω] · 1.4; 25 °C value by hot factor (assumed)", "Pfc.R_lf": "[0.020|Ω] · 1.45; 25 °C value by hot factor (assumed)", "Pfc.V_z5": "# choice, no gate near the zero crossing", "Pfc.n_dead": "round([150e-9|s] / [SimCtrl.Ts_sim|s]); 150 ns in solver steps",
 # current loop
 "Pfc.tri": "# 200 values: 0 in the middle of the on-time, up to 1, back to 0", "Pfc.tri_B": "# the same triangle, 100 steps later", "Pfc.Kp_i": "2π · [Pfc.f_ci|Hz] · [Pfc.L_pk|H] / [400|V] / √(1 + 0.1²); see 5.6", "Pfc.Ki_i": "[Pfc.Kp_i|1/A] · 2π · [Pfc.f_ci|Hz] / 10; corner of the controller at 300 Hz",
 "Pfc.d_int": "# choice, the feedforward does the rest", "-Pfc.d_int": "# the same, negative", "Pfc.d_max": "# choice, the choke always gets time to discharge", "Pfc.V_lo": "# choice, no division by zero", "Pfc.V_hi": "# choice, never reached",
 "Pfc.A_p": "# 0 = off; test F writes 0.002 or 0.006", "2*pi*Pfc.f_p": "# 2π · 500, 1000, 2000, 3000, 4500, 7000, 10,500 and 15,000 Hz; in rad/s",
 # voltage loop
 "Pfc.Ts_v": "10 · [SimCtrl.Ts_ctrl|s]; every tenth step, register N_outer", "Pfc.Kp_v": "# register, Kp_v400; see 5.7", "Pfc.Ki_v": "# register, Ki_v400; see 5.7", "Pfc.P_0": "# 0; most tests start with the final power",
 "Pfc.nb": "1 / (1 + 0.04826); is the first number. Notch at 100 Hz, see 5.7", "Pfc.na": "# 1, then −1.899 and 0.9079, see 5.7", "Pfc.use_ff": "# 1 = divide by the measured mains voltage", "Pfc.V_fix": "# only used when use_ff is 0", "Pfc.V_rlo": "# choice, no division by zero", "Pfc.V_rhi": "# choice, never reached",
 # start and protection
 "Pfc.I_trip": "# register, I_pfc_trip", "Pfc.V_ovp": "# register, V400_ovp", "Pfc.V_soft": "# choice, between 400 V and 430 V", "Pfc.V_soft_ok": "# choice, 10 V below", "Pfc.S_ref": "([400|V] − [AcIn.V_pk_min|V]) / [Pfc.t_ramp|s]; from 120 V to 400 V in 100 ms",
 "Pfc.n_trip": "[floor(500e-9/SimCtrl.Ts_sim)|steps] − 1; 500 ns in solver steps, one more sits in <code>last_step</code>",
}}
_3 = TOPIC["T03"]
TOPIC["T04"] = {
 **{k: _3[k] for k in ("SimCtrl.Ts_sim", "SimCtrl.Ts_log", "Pfc.V_f", "Pfc.R_f", "Pfc.V_bd", "Pfc.R_bd")},
 "Down.V_bus0": "# 0 = empty; most tests start with 400 V", "Fe.lim": "# only an upper limit that is never reached",
 # bus capacitor
 "Bus.C": "# register, C400. TDK B43547A5827M0, 820 µF, 450 V", "Bus.ESR": "# TDK, 26 mΩ at 300 Hz and 60 °C",
 # heat and life
 "Bus.mean_c": "1 / [SimCtrl.N_sim]; 200 equal numbers: average over one switching cycle", "Bus.t_m": "# choice: the meter starts at 10 ms and runs for whole half cycles of the mains", "Bus.T_min": "# choice, no division by zero",
 "Bus.ESR_lf": "[Bus.ESR|Ω] / 0.54; the curve of TDK gives 0.54 of the 100 Hz value at 300 Hz", "Bus.ESR_hf": "0.32 · [Bus.ESR_lf|Ω]; the curve of TDK gives 0.32 above 10 kHz",
 "Bus.R_th": "1 / ([Bus.h] · [Bus.A]); K/W, 10 W/(m²·K) (assumed) and 0.00976 m² of can surface", "Bus.T_air": "# register, T_air: air inside the case",
 "Bus.T_0": "105 + [Bus.R_th] · [Bus.ESR_lf] · 4.23²; °C, hot spot at the rated point of TDK: 105 °C air, 4.23 A", "Bus.k_L": "ln(2) / 10; twice the life for every 10 K less, a rule of thumb", "Bus.L_0": "# TDK, useful life at 105 °C, rated voltage and rated ripple current",
 # pre-charge and release
 "Bus.V_on": "# register, V400_on", "Bus.V_off": "# register, V400_off", "Bus.V_set": "# choice, 1 V below the end of the soft start of topic 3", "Bus.on_0": "# 0 = off at the start; 1 = already running, used by many tests",
 "Bus.R_pre": "# choice: 400 V / 220 Ω = 1.8 A", "Bus.dV_pre": "# choice, 2.5 % of 400 V", "Bus.t_pre": "# choice, 8 time constants of 2.5 ms", "Bus.t_fail": "# choice, 20 time constants", "Bus.R_K": "# assumed, closed contact", "Bus.G_K": "# assumed, 1 / 1 GΩ",
 "Bus.R_short": "# 1 GΩ = nothing connected; test c writes 0.1 Ω here", "round(Bus.t_run/SimCtrl.Ts_ctrl)": "[Bus.t_run|s] / [SimCtrl.Ts_ctrl|s]; controller steps in 10 ms",
 # sensing
 "Bus.R_H": "3 · [665e3|Ω]; three resistors in series, because one of them must not carry 400 V alone", "Bus.R_Lo*Bus.k_err": "[8.06e3|Ω] · 1; E96 value. Test D writes a wrong ratio here", "Bus.C_F": "# choice; with 8.06 kΩ this is a filter of 8 µs",
 "Down.V_bus0*Bus.k_div": "0 · [Bus.k_div]; the tap at the start", "Down.V_bus0*Bus.k_div/Bus.a_iso": "0; the output starts at its final value", "Down.V_bus0*Bus.k_div*Bus.K_a/Bus.a_adc": "0; the output starts at its final value",
 "Bus.a_iso": "1 − exp(−[SimCtrl.Ts_sim|s] / [Bus.tau_iso|s]); solver step / delay of the amplifier (TI)", "[1 Bus.a_iso-1]": "# 1 and a_iso − 1: low-pass y = a · u + (1 − a) · last y",
 "Bus.a_adc": "1 − exp(−[SimCtrl.Ts_sim|s] / [Bus.tau_a|s]); solver step / time constant of the filter", "[1 Bus.a_adc-1]": "# 1 and a_adc − 1: low-pass y = a · u + (1 − a) · last y",
 "Bus.K_a": "# choice: 2 V of the amplifier become 3 V of 3.3 V", "Bus.V_ref": "# reference of the A/D converter", "Bus.LSB": "[3.3|V] / 4096; one step of 12 bits", "Bus.K_back": "1 / (1.5 · [Bus.k_div]); back to volts of the bus",
 # trip and discharge
 "Bus.V_cmp": "[Bus.V_ovp|V] · [Bus.k_div]; the trip level at the tap", "Bus.n_trip": "[floor(500e-9/SimCtrl.Ts_sim)|steps]; 500 ns in solver steps", "Bus.t_wait": "# choice, longer than every gap of the mains", "Bus.t_dis": "# choice, twice the time that is needed. Protects R_DIS", "Bus.use_dis": "# 1 = fitted; test f writes 0",
 "Bus.V_gate": "# register, V_drv", "Bus.V_th": "# choice, half of the gate voltage", "Bus.R_Q": "# choice, a small 600 V MOSFET", "Bus.G_Q": "# assumed, 1 / 10 MΩ", "Bus.R_bl": "2 · [33e3|Ω]; two in series", "Bus.R_dis": "# choice, 60 V after 1.5 s",
 # filters
 "Bus.L_f": "# choice, see 5.6", "Bus.R_f": "# assumed, copper of the choke", "Bus.C_f": "# choice, film capacitor", "Bus.ESR_f": "# assumed, film capacitor", "Bus.C_d": "# choice, 4.7 times C_FA", "Bus.V_out0": "# 0 = empty; most tests start with 400 V",
 "Bus.R_d*Bus.use_d + Bus.R_no*(1 - Bus.use_d)": "[Bus.R_d|Ω] · 1 + [Bus.R_no|Ω] · 0; test g writes use_d = 0, then 10 MΩ stand for the missing branch",
 # neighbours
 "Down.P_t": "# two times that cover every run; the tests write load steps here", "Down.P_w": "[Specs.P_bus|W] − [300|W] − [200|W]; LLC converter", "Down.P_tA": "# two times that cover every run", "Down.P_wA": "# choice, converter A of topic 6", "Down.P_tB": "# two times that cover every run", "Down.P_wB": "# choice, converter B of topic 9; negative = feeds back",
 "Down.I_z": "# 0 = off; test H writes 0.05 A", "2*pi*Bus.f_z": "# 2π · 5, 15, 25, 35, 45, 170 and 240 Hz; in rad/s",
 "Bus.pulse": "# half sine waves of 120 kHz with the average 1: 108 numbers, one LLC cycle",
}
