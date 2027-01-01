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
_4 = TOPIC["T04"]
TOPIC["T05"] = {                                                        # at(x) = the value of stage 1 in a list of six
 **{k: _3[k].replace("see 5.7", "guide of topic 3, 5.7") for k in ("Pfc.V_f", "Pfc.R_f", "Pfc.Kp_v", "Pfc.Ki_v", "Pfc.P_0", "Pfc.Ts_v", "Pfc.nb", "Pfc.na", "Pfc.S_ref")},
 "Iso.Ts(Iso.mode)": "1 / (800 · [65e3|Hz]); solver step of topic 5", "Iso.Ts_log(Iso.mode)": "2 · [at(Iso.Ts)|s]; every second step is stored", "SimCtrl.Ts_sim": "[SimCtrl.Ts_ctrl|s] / 2; step of topics 1 to 4, 400 steps of this topic", "1/SimCtrl.Ts_sim": "1 / [SimCtrl.Ts_sim|s]",
 "Down.V_bus0": "# 0 = empty; most tests start with 400 V", "Fe.lim": "# only an upper limit that is never reached", "Down.V_bus_hi": "# never reached", "Down.V_bus_lo": "# choice, no division by zero",
 # shared by all stages
 "Iso.R_link": "# assumed, 0.1 mΩ: small enough not to disturb", "Iso.G_link": "# assumed, 1 / 1 GΩ", "Iso.G_off": "# assumed, 1 / 10 MΩ", "Iso.V_gate": "# register, V_drv", "Iso.V_th": "# choice, half of the gate voltage", "Iso.V_bd": "# data sheet IPP60R090CFD7, body diode", "Iso.R_bd": "# assumed, body diode",
 "Iso.R_on": "[0.090|Ω] · (1 + 1.28 · 75 / 125); IPP60R090CFD7: 90 mΩ at 25 °C, 2.28 times more at 150 °C, used here at 100 °C", "Iso.n_dead(Iso.mode)": "round([at(Iso.t_dead)|s] / [at(Iso.Ts)|s]); dead time in solver steps, 15 in stage 5",
 "Iso.sw(Iso.mode)": "# 1 for the switched stages 1 to 5, 0 for the averaged stage 6", **{f"Iso.sel({k}, Iso.mode)": f"# 1 when Iso.mode is {k}, else 0" for k in range(1, 7)}, "Iso.v_cr0": "# 0 = empty; tests start with 200 V",
 # flyback
 "Iso.C_a": "# choice, see 5.1", "Iso.ESR_a": "# assumed, electrolytic capacitor", "Iso.v_a0": "# 0 = empty; most tests start with 12 V", "Iso.C_cl": "# choice: 27 kΩ · 10 nF is 17 times longer than one cycle", "Iso.v_cl0": "# 0 = empty; most tests start with 169 V", "Iso.R_cl": "# choice, next value to the calculated 27.5 kΩ",
 "Iso.V_fa": "# assumed, Schottky diode 150 V", "Iso.R_fa": "# assumed, Schottky diode 150 V", "Iso.R_qa": "# assumed, 800 V MOSFET at 100 °C", "Iso.R_a": "[12|V] / [2|A]", "Iso.n_a": "48 / 6; turns",
 "Iso.L_a": "124 nH · 0.45<sup>−0.7</sup> · 48² ⇒ 124e-9 * 0.45 ** -0.7 * 48 ** 2; core ETD 29 with 0.45 mm air gap (TDK), 48 turns", "Iso.L_la": "0.015 · [Iso.L_a|H]; 1.5 % leakage (assumed)",
 "Iso.V_tl": "# data sheet TL431", "Iso.k_a": "[2.495|V] / [12|V]", "Iso.K_pa": "√(1 + (800 / [Iso.f_pa])²) / ([Iso.G_a] · [Iso.K_opt] · [Iso.k_a]); crossover at 800 Hz, see 5.1", "Iso.K_ia": "2π · [Iso.f_za|Hz] · [Iso.K_pa]; zero at 100 Hz", "Iso.u_a0": "# 0; most tests start at the working point",
 "Iso.I_alim": "# choice, 30 % above the peak of 1.32 A", "Iso.I_alim/Iso.K_opt": "[1.7|A] / [Iso.K_opt|A/V]; the controller never asks for more than the current limit", "Iso.K_opt": "1 · [4.7e3|Ω] / [1e3|Ω] · 0.4; transfer ratio · R_PU / R_LED · 0.4 A per volt",
 "Iso.a_opt(Iso.mode)": "1 − exp(−2π · [10e3|Hz] · [at(Iso.Ts)|s]); pole of the optocoupler at 10 kHz (assumed)", "[1 Iso.a_opt(Iso.mode)-1]": "# 1 and a_opt − 1: low-pass y = a · u + (1 − a) · last y", "Iso.u_a0/Iso.a_opt(Iso.mode)": "0; the output starts at its final value",
 "Iso.S_a": "[1.7|A] / [0.010|s]; soft start in 10 ms", "Iso.on_0*Iso.I_alim": "0; the limit starts at zero", "Iso.eta_a": "# assumed", "0.5*Iso.L_a*Iso.f_a*(1 - Iso.sw(Iso.mode))": "0.5 · [Iso.L_a|H] · [65e3|Hz] · (1 − 1); 0 in stages 1 to 5, 16.24 W for 1 A² in stage 6",
 "Iso.n_cyc(Iso.mode)": "1 / ([65e3|Hz] · [at(Iso.Ts)|s]); solver steps in one cycle", "round(Iso.D_a*Iso.n_cyc(Iso.mode))": "0.45 · 800; longest on-time, 45 % of the cycle",
 "Iso.V_a_lo": "# choice: works long before the PFC", "Iso.V_a_off": "# choice, 10 V below", "Iso.V_aon": "# choice, enough for the gate drivers", "Iso.V_aoff": "# choice, 1 V below",
 # half bridge, phase shift, LLC
 "Iso.C_sp": "# choice, film capacitor, ripple 2.7 V, see 5.3", "Iso.ESR_f": "# assumed, film capacitor", "Iso.C_leg": "2 · [751e-12|F]; two IPP60R090CFD7, time-related output capacitance", "Iso.L_r5": "# choice, see 5.4", "Iso.R_r": "# assumed, winding of the choke",
 "Iso.C_r": "3 · [39e-9|F]; three film capacitors in parallel", "Iso.ESR_r": "# assumed, film capacitor", "Iso.L_rx": "[13.5e-6|H] − [at(Iso.L_lk)|H]; L_R of the tank without the leakage of the transformer", "Iso.V_fav": "# choice, almost an ideal diode",
 "Iso.L_e": "π² / 4 · [Iso.L_r|H] / 4²; L_R of the tank seen from the output", "Iso.R_e": "π² / 8 · (([Iso.R_on|Ω] + [at(Iso.R_p)|Ω] + [Iso.ESR_r|Ω] + [Iso.R_r|Ω]) / 4² + [at(Iso.R_sr)|Ω] + [at(Iso.R_s)|Ω]); all resistances seen from the output", "Iso.R_x": "0.24 · π² / 8 · [Iso.Z_r|Ω] / 4²; see 5.5", "Iso.s_hi": "[Iso.f_max|Hz] / [Iso.f_r|Hz] − [Iso.f_r|Hz] / [Iso.f_max|Hz]; the largest value that can occur",
 "1/(2*Iso.n(1))": "1 / (2 · 4); half bridge and turns ratio", "1/Iso.f_r": "1 / [Iso.f_r|Hz]", "Iso.lam": "[Iso.L_r|H] / [at(Iso.L_m)|H]", "1 + Iso.lam": "1 + [Iso.lam]",
 # transformer
 "1/(4*Iso.N_p(Iso.mode)*Iso.A_e)": "1 / (4 · 16 · [211e-6] m²) ⇒ 1 / (4 · 16 · 211e-6); turns, core area of ETD 49 (TDK)", "Iso.L_lk(Iso.mode)": "[11.7e-9|H] · 16²; 11.7 nH per turn squared (assumed), interleaved windings of the other stages: 2.5 nH", "Iso.R_p(Iso.mode)": "1.5 · [2.2658e-8] · 16 · 0.086 / 2.9466e-6; copper at 100 °C, 16 turns of 86 mm, 2.95 mm²; factor 1.5 for high frequency (assumed)",
 "Iso.L_m(Iso.mode)": "314 nH · 1.3<sup>−0.741</sup> · 16² ⇒ 314e-9 * 1.3 ** -0.741 * 16 ** 2; core ETD 49 with 1.3 mm air gap (TDK)", "Iso.k_c*Iso.V_e": "[Iso.k_c] · [24.1e-6] m³ ⇒ [Iso.k_c] · 24.1e-6; loss constant of N87, core volume", "Iso.R_c(Iso.mode)": "[at(Iso.V_eff2)|V²] / [at(Iso.P_core)|W]; makes the calculated core loss",
 "Iso.R_s(Iso.mode)": "1.5 · [2.2658e-8] · 4 · 0.086 / 5.8931e-6; 4 turns of 5.9 mm² copper", "Iso.n(Iso.mode)": "16 / 4; turns", "Iso.T_air": "# register, T_air: air inside the case", "Iso.al": "ln(375 / 57) / ln(100 / 25); N87: 57 kW/m³ at 25 kHz, 375 kW/m³ at 100 kHz, 200 mT",
 "Iso.be": "(ln(375 / 390) − [Iso.al] · ln(100 / 300)) / ln(200 / 100); N87: 390 kW/m³ at 300 kHz and 100 mT", "Iso.t_m": "# 0; the tests start the meter after the first cycles", "Iso.R_th": "# assumed, ETD 49 in still air", "Iso.L_m(Iso.mode)/(Iso.N_p(Iso.mode)*Iso.A_e)": "[at(Iso.L_m)|H] / (16 · [211e-6] m²) ⇒ [at(Iso.L_m)] / (16 · 211e-6); tesla for one ampere",
 # rectifier
 "Iso.C_o": "# register, C_LLC", "Iso.ESR_o": "# assumed", "Iso.v_0": "# 0 = empty; most tests start with 48 V", "Iso.L_o(Iso.mode)": "# choice; bridged by J_LO in stage 1, so its value does not matter here", "Iso.R_Lo": "# assumed, winding of the choke", "Iso.R_sr(Iso.mode)": "# data sheet IPP051N15N5, largest value at 100 °C, read from a curve",
 "Iso.V_bs": "# data sheet IPP051N15N5, body diode at 10 to 20 A, read from a curve", "Iso.R_bs": "# assumed, body diode", "Iso.R_path": "# register, R_llc_path: ideal diode and wiring", "-Iso.V_arm": "# data sheet UCC24612: armed again above 0.5 V", "Iso.V_son": "# data sheet UCC24612: on at 240 mV", "Iso.V_soff": "# data sheet UCC24612: off at 9 mV",
 "Iso.n_son(Iso.mode)": "round([80e-9|s] / [at(Iso.Ts)|s]); UCC24612-1: 80 ns until the gate goes up", "Iso.n_smin(Iso.mode)": "[375e-9|s] / [at(Iso.Ts)|s] = 19.5, rounded up ⇒ 20; UCC24612-1: shortest on-time of 375 ns", "Iso.none(Iso.mode)": "# 1 for two windings, 0 for the forward converter with one", "Iso.one_w(Iso.mode)": "# 1 only for the forward converter", "Iso.no_L(Iso.mode)": "# 1 when the stage needs no output choke: LLC", "Iso.use_sr": "# 1 = MOSFETs work; test F writes 0",
 # control
 "Iso.k_ctr": "# 1; test J writes 0.5 and 2 here", "Iso.b_d(Iso.mode)*[1 -1]": "# 0 in stage 1 (no D part); 0.372 and −0.372 in stage 2", "[1 -Iso.a_d]": "1; the second number is −1 / (1 + 2π · 20 kHz · 15.38 µs) = −0.341", "Iso.K_i(Iso.mode)": "# from iso_loop: gain that gives the crossover at 900 Hz, see 5.8", "Iso.K_p(Iso.mode)": "[at(Iso.K_i)] / (2π · [2500|Hz]); zero at 2.5 kHz, see 5.8",
 "Iso.u_0/Iso.k_ctr": "0; most tests start at the working point", "Iso.u_0": "# 0; most tests start at the working point", "Iso.u_0/Iso.a_opt(Iso.mode)": "0; the output starts at its final value", "Iso.u_max(Iso.mode)*Iso.k_res": "1 · 1; largest control value · reserve for the optocoupler", "Iso.u_max(Iso.mode)": "# choice: 1 = 100 kHz. 0.45 in stage 2, 0.92 in stages 3 to 5",
 "Iso.on_0*Iso.V_o": "0; the set point starts at zero", "Iso.V_o": "# register, V48_nom", "Iso.V_pg": "# register, V48_on", "Iso.V_pgoff": "# register, V48_off", "Iso.LSB": "[3.3|V] / 4096; one step of 12 bits", "Iso.n_iso(Iso.mode)": "# 11 ns (ISO7721) is less than one solver step of 19 ns, so one step", "Iso.k_o*Iso.k_div": "1 / 32 · 1; divider: 48 V become 1.5 V",
 "Iso.f_osc(Iso.mode)": "# 0 in stage 1: the control value sets the frequency. 100 kHz in stages 2 to 5", "Iso.f_max - Iso.f_min": "[250e3|Hz] − [100e3|Hz]", "Iso.f_max": "# register, f_llc_max", "Iso.a_o(Iso.mode)": "1 − exp(−[at(Iso.Ts)|s] / [10e-6|s]); solver step / time constant of the filter", "[1 Iso.a_o(Iso.mode)-1]": "# 1 and a_o − 1: low-pass y = a · u + (1 − a) · last y", "Iso.v_0/Iso.a_o(Iso.mode)": "0; the output starts at its final value",
 "double(Iso.fb == 1)": "# 1 = digital isolator, 0 = optocoupler", "Iso.th_0(Iso.mode)": "0.5 · 100 / 52000; half a step, so the phase never meets a limit exactly", "Iso.on_0": "# 0 = off at the start; 1 = already running, used by many tests", "Iso.V_ovp": "# register, V48_ovp", "Iso.I_ocp(Iso.mode)": "# choice, above the peak of 10 A and below 24 A, see 5.5", "-0.5*Iso.V_skip": "−0.5 · [0.5|V]; pulses again", "-Iso.V_skip": "−[0.5|V]; 0.5 V above the set point: no pulses",
 "Iso.S_ref": "[48|V] / [0.020|s]; soft start in 20 ms", "Iso.a_tst": "# 0 = off; tests J and K write 0.1 V", "2*pi*Iso.f_tst": "# 0; tests J and K write 900 or 1500 Hz", "1/Iso.k_o": "# the opposite of the divider", "Iso.n_trip(Iso.mode)": "floor([500e-9|s] / [at(Iso.Ts)|s]) ⇒ 26; 500 ns in solver steps",
 # neighbours
 "Iso.C_48": "# register, C48", "Iso.ESR_48": "# assumed", "Down.t_48": "# two times that cover every run; test G writes a load step here", "Down.P_48": "# register, P_LLC: full load", "Down.R_48": "# 1 MΩ = nothing connected", "Down.R_sc": "# choice, a hard short circuit", "Down.t_sc": "# 1000 s = never; test H writes 0.2 ms here", "Down.V_48lo": "# choice, no division by zero",
 "Up.R_up": "# R_INR of topic 1", "Up.V_pk": "325 − 2 · 1; 230 V at the crest minus two bridge diodes", "Bus.eta": "# PFC stage, a round value near the 97 % of topic 3", "Up.t_ac": "# measured in topic 4: AC_OK at a start with 230 V", "Up.t_pfc": "[0.2202|s] + [0.020|s]; the relay contact stops bouncing", "4*pi*Specs.f_line": "4 · π · [50|Hz]; 100 Hz, in rad/s",
}
_5 = TOPIC["T05"]
TOPIC["T06"] = {
 **{k: _5[k] for k in ("Down.V_bus_hi", "Iso.R_link", "Iso.G_link", "Iso.C_48", "Iso.ESR_48", "Iso.V_fav", "Iso.V_pg", "Iso.V_pgoff")},
 "Dc.Ts": "1 / (800 · [65e3|Hz]); solver step, 400 steps in a cycle of 130 kHz", "Dc.Ts_log": "2 · [Dc.Ts|s]; every second step is stored", "SimCtrl.Ts_ctrl": "1 / [65e3|Hz]; one controller step, two switching cycles",
 "Down.V_48lo": "# choice, no division by zero", "Up.v_48": "# register, V48_nom: the bus is up at t = 0",
 # MOSFET, choke, capacitors
 "Dc.R_on": "[4.9e-3|Ω] · 1.55; data sheet CSD19532Q5B: 4.9 mΩ at 25 °C, 1.55 times more at 100 °C", "Dc.G_off": "# assumed, 1 / 10 MΩ", "Dc.V_th": "# choice, half of the gate voltage", "Dc.V_bd": "# data sheet CSD19532Q5B, body diode", "Dc.R_bd": "# assumed, body diode",
 "Dc.V_gate": "# register, V_drv", "Dc.n_dead": "round([Dc.t_dead|s] / [Dc.Ts|s]); dead time in solver steps, see 5.4", "Dc.sync": "# 1 = MOSFETs work; test d writes 0", "[1 Dc.ph2]": "# 1 and 1 = both phases work; test a writes 0 for phase 2",
 "Dc.L": "# choice, next value to the calculated 14.9 µH, see 5.1", "Dc.R_L": "# data sheet Würth 7443641500, largest value", "Dc.L_b": "# the same choke as in the bench stage", "Dc.R_Lb": "# data sheet Würth 7443641500, largest value",
 "Dc.C_in": "# choice, see 5.1", "Dc.ESR_in": "# assumed", "Dc.C_out": "2 · [470e-6|F]; two capacitors in parallel, see 5.2", "Dc.ESR_o": "# assumed", "Dc.C_pk": "2 · [470e-6|F]; two capacitors in parallel", "Dc.ESR_pk": "# assumed",
 "Dc.i_L0(1)": "# 0 = cold start; most tests start at the working point", "Dc.i_L0(2)": "# 0 = cold start; most tests start at the working point", "Dc.i_B0": "# 0 = cold start", "Dc.v_o0": "# 0 = empty; most tests start with the set point", "Dc.v_pk0": "16 · [3.30|V]; pack without load at half charge", "Dc.t_m": "# 0; the tests start the meter after the first cycles",
 # modes
 "Dc.Ts*Dc.f_bb": "[Dc.Ts|s] · [Dc.f_bb|Hz]; 1 / 400", "Dc.th_0": "# half a step, and half a cycle later: so the clock never meets a limit exactly", "Dc.d_t": "# choice, 615 ns: enough time for two dead times and a clean pulse", "Dc.h_on": "# choice, the same as d_t", "Dc.h_off": "# choice, 0.02 more than h_on, so the regions do not chatter",
 "Dc.m_up": "# choice, output as high as the input", "Dc.m_dn": "# choice, 1.5 % lower, so the regions do not chatter", "double(Dc.bb == 2)": "# 0; test L writes bb = 2, then both legs switch together", "double(Dc.ctrl == 2)": "# 1 = peak current mode is chosen", "double(Dc.ctrl == 1)": "# 1 when voltage mode is chosen (ctrl = 1)",
 "Dc.S_a": "[2e6|A/s] / [Dc.f_bb|Hz]; slope compensation over one whole cycle, see 5.6", "Dc.I_lim": "# choice, above the largest peak of 13.1 A and below the saturation at 22 A", "Dc.D_amx": "# choice, the comparator ends the pulse earlier", "Dc.D_bmx": "# choice, the choke always gets time to discharge", "[1 Dc.k_mis]": "# 1 and 1; test D writes 0.995 for phase 2",
 # control of the bench stage
 "Dc.a_o": "1 − exp(−[Dc.Ts|s] / [Dc.tau_o|s]); solver step / time constant of the filter", "[1 Dc.a_o-1]": "# 1 and a_o − 1: low-pass y = a · u + (1 − a) · last y", "Dc.v_o0/Dc.a_o": "0; the output starts at its final value", "Up.v_48/Dc.a_o": "[48|V] / [Dc.a_o]; the output starts at its final value", "Dc.k_ohp": "# 1 = divider in order; test I writes 0.8", "Dc.LSB": "[75|V] / 65536; one step of 16 bits",
 "Dc.t_set": "# two times that cover every run; the tests write set-point steps here", "Dc.V_set": "# choice: 24 V; the tests write every working point here", "Dc.S_ref": "[60|V] / [0.010|s]; soft start to 60 V in 10 ms", "Dc.r_0": "# 0 = the ramp starts at 0", "Dc.V_omax": "# register, V_bench", "-Dc.V_omax": "# the same, negative", "Dc.k_pg": "# choice", "Dc.en_bb": "# 1 = output switched on",
 "Dc.K_p": "2π · [Dc.f_c|Hz] · [Dc.C_out|F] / 2; crossover at 2.5 kHz, two phases, see 5.6", "Dc.K_i": "[Dc.K_p|A/V] · 2π · 312.5; zero at 1/8 of the crossover, see 5.6", "Dc.x_0": "# 0; most tests start at the working point", "Dc.x_0v": "# 0; most tests start at the working point",
 "Dc.K_iv": "# from dc_loop: gain that gives the crossover at 2.6 kHz, see 5.6", "Dc.K_pv": "[Dc.K_iv] · (1 / (2π · 400) + 1 / (2π · 700) − 1 / (2π · 40000)); zeros at 400 Hz and 700 Hz, pole at 40 kHz", "Dc.b_d*[1 -1]": "[Dc.K_dv] · 2π · 40000 / (1 + 2π · 40000 · [SimCtrl.Ts_ctrl|s]); weight of the D part, and the same negative", "[1 -Dc.a_d]": "1; the second number is −1 / (1 + 2π · 40 kHz · 15.38 µs) = −0.205",
 "Dc.m_max": "# choice; 60 V from 40 V needs 1.5", "Dc.m_0": "# 0; most tests start at the working point", "Dc.a_m": "# 0 = off; comparison runs 4 and 8 write 0.05", "2*pi*Dc.f_m": "# 0; comparison runs 4 and 8 write 10 kHz", "Dc.t_s": "# 1000 s = never; test b writes 0.3 ms", "Dc.m_s": "# 0 = off; test b writes 0.08 here", "Dc.a_tst": "# 0 = off; tests g write 0.05 V", "2*pi*Dc.f_tst": "# 0; tests g write 1, 2.5 and 5 kHz",
 "Dc.V_bbov": "# register, V_out_ovp", "Dc.I_trip": "# data sheet Würth 7443641500: 10 % less inductance at 22 A", "Dc.n_trip": "floor([500e-9|s] / [Dc.Ts|s]) ⇒ 26; 500 ns in solver steps",
 # charging control
 "Dc.I_bcc": "# choice, 0.2 C of 20 Ah", "Dc.P_chg": "# register, P_chg_max", "DCDC.Pout": "# register, P_LLC: all that topic 5 can deliver", "1/Dc.eta_be": "1 / [Dc.eta_be]; efficiency of the bench channel (register, eta_bench)", "Dc.V_cv": "16 · [3.45|V]; 16 cells in series", "Dc.V_ups": "# register, V48_ups", "Dc.V_re": "16 · [3.35|V]; 16 cells in series", "Dc.I_end": "# choice, 0.05 C of 20 Ah", "Dc.t_full": "# choice, short for the test; a real charger waits for minutes",
 "Dc.K_iu": "2π · 150 / [Dc.R_pk|Ω] · (1 + [Dc.K_pu|A/V] · [Dc.R_pk|Ω]); crossover near 150 Hz with the pack, see 5.7", "Dc.K_pu": "1.4 · √(2π · 150 / [Dc.R_pk|Ω] · [Dc.C_pk|F]); damping without the pack, see 5.7", "Dc.K_pb": "2π · 500 · ([Iso.C_o|F] + [Iso.C_48|F] + 2 · [Dc.C_in|F]); crossover at 500 Hz, all capacitors of the bus, see 5.5", "Dc.K_ib": "[Dc.K_pb|A/V] · 2π · 100; zero at 100 Hz",
 "Dc.K_pc": "2π · 3200 · [Dc.L_b|H]; crossover at 3.2 kHz, see 5.5", "Dc.K_ic": "[Dc.K_pc|V/A] · 2π · 320; zero at 320 Hz", "Dc.u_Lm": "# choice, enough for every loss in the loop", "-Dc.u_Lm": "# the same, negative", "Dc.K_t*Dc.aw": "0.2 / [SimCtrl.Ts_ctrl|s] · 1; a waiting loop follows with a fifth of the distance in every step", "Dc.u_far": "# choice, only an upper limit for a waiting loop", "-Dc.u_far": "# the same, negative",
 "Dc.x_cv0": "# 0; test H starts at the working point", "Dc.x_b0": "# 0", "Dc.V_pklo": "# register, Vpack_min", "Dc.I_blim": "# choice, 10 % above the 17.9 A of a mains failure", "-Dc.I_blim": "# the same, negative: out of the pack", "Dc.m_b0": "[Dc.v_pk0|V] / [48|V]; the duty cycle fits the pack at t = 0", "Dc.I_btr": "# choice; the choke has 30 % less inductance at 26 A (data sheet)", "Dc.V_pkov": "# choice, above 58.4 V (Vpack_max) and below the 80 % of the MOSFETs", "Dc.en_bat": "# 1 = switched on; some tests write 0",
 # neighbours
 "Down.t_bb": "# two times that cover every run; the tests write load steps here", "Down.I_bb": "# register, I_bench; the tests write every working point here", "Down.R_bb": "# 1 MΩ = nothing connected", "Down.R_sb": "# choice, a hard short circuit", "Down.t_sb": "# 1000 s = never; test I writes the moment here",
 "Dc.R_pk": "# register, R_pack_path", "Down.soc": "# assumed: 0, 5, 10, 20, 40, 60, 80, 90, 95, 98 and 100 %", "Down.V_oc": "# assumed: 16 · 2.5, 3.0, 3.2, 3.25, 3.29, 3.31, 3.33, 3.34, 3.36, 3.42 and 3.60 V, a flat curve like LiFePO4; topic 7 brings the real one", "Down.soc_0": "# choice; the tests write other states here", "Down.t_cut": "# 1000 s = never; test J writes the moment here",
 "Down.k_fast/(3600*Down.Q_pk)": "1 / (3600 · 20); 20 Ah in ampere-seconds; test H runs 4000 times faster", "Down.bat": "# 1 = the BMS has released the pack",
 "Up.C_O": "# register, C_LLC: output capacitor of topic 5", "Up.ESR_O": "# as in topic 5", "Up.L_up": "([Iso.C_o|F] + [Iso.C_48|F]) · [Up.Z_up|Ω]²; choke and resistor dip like the voltage loop of topic 5", "Up.R_upx": "[Up.Z_up|Ω] / (2 · 0.7); damping of 0.7", "Up.R_path": "# register, R_llc_path: ideal diode and wiring", "Up.V_src": "# register, V48_nom",
 "Up.t_P": "# two times that cover every run", "Up.P_oth": "([45|W] + [25|W]) / 0.87 + [100|W] / 0.95; register: ±15 V, 5 V and the USB port with their efficiencies", "Up.t_off": "# 1000 s = never; tests e and h write the moment of the mains failure", "Up.t_on": "# 2000 s = never; test e writes the moment here", "Up.t_ext": "# 1000 s = never; another topic trips", "Up.aux": "# 1 = 12 V and 5 V are there",
}
