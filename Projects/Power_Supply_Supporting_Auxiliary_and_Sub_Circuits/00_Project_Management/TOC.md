# Power_Supply_Supporting_Auxiliary_and_Sub_Circuits — Interactive Sandbox Table of Contents (001–108)

> **Scope:** Strictly isolated to `Projects/Power_Supply_Supporting_Auxiliary_and_Sub_Circuits/`.  
> **Master App Index:** Synced with `00_Project_Management/EE_Projects_TOC.json` and `sandboxes_index.json`.  
> **Numbering Note:** All **108** existing sandboxes are serially numbered `001`–`108` in strict curriculum order (preserving original chapter reference `#1–#3, #5–#39, #41–#102, #104–#110, #112`; chapters `#4`, `#40`, `#103` and `#111` are not yet built).

## Category Summary

| Range | Subsystem Category | Count |
|---|---|---:|
| `001`–`017` | Category 1: Passive & Active Snubbers / Clamps | 17 |
| `018`–`027` | Category 2: Overvoltage, Crowbar, Reverse-Polarity & Surge Protection | 10 |
| `028`–`050` | Category 3: Gate Drive, Slew-Rate, EMI Filtering & Magnetics | 23 |
| `051`–`074` | Category 4: Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | 24 |
| `075`–`100` | Category 5: Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | 26 |
| `101`–`103` | Category 6: Thermal, Fault & Specialized Topology Sub-Circuits | 3 |
| `104`–`107` | Category 7: Synchronous Rectification, Resonant Tanks & Fast Transients | 4 |
| `108` | Category 8: PFC, AC Line, Three-Phase & DC-Link Circuits | 1 |
| **Total** | **All Interactive Sandboxes** | **108** |

## Category 1: Passive & Active Snubbers / Clamps (`001`–`017`)

| Serial | Ch # | Circuit / Sandbox Title | Subsystem Category | Key Equations / Focus | Status |
|:---:|:---:|---|---|---|:---:|
| `001` | #1 | [001. RC Snubber (Resistor-Capacitor)](../09_Interactive_Sandboxes/rc_snubber_lab.html) | Passive & Active Snubbers / Clamps | Z_0 = √(L_loop/C_oss); f_ring = (1)/(2π √(L_loop C_oss)) | ✅ Ready / Telemetry Active |
| `002` | #2 | [002. RCD Snubber / RCD Clamp (Resistor-Capacitor-Diode)](../09_Interactive_Sandboxes/rcd_clamp_lab.html) | Passive & Active Snubbers / Clamps | E_lk = 1/2 L_lk I_pk^2; V_DS,max = V_in + V_clamp | ✅ Ready / Telemetry Active |
| `003` | #3 | [003. C-Snubber (High-Frequency Film / Ceramic Decoupling)](../09_Interactive_Sandboxes/c_snubber_lab.html) | Passive & Active Snubbers / Clamps | f_ring = (1)/(2π √(L_loop (C_oss + C_snub))); Z_0 = √((L_loop)/(C_oss + C_snub)) | ✅ Ready / Telemetry Active |
| `004` | #5 | [004. Energy-Recovery LCD Snubber](../09_Interactive_Sandboxes/lcd_snubber_lab.html) | Passive & Active Snubbers / Clamps | dV_CE/dt = I_load/C_s; dI_C/dt = V_bus/L_s | ✅ Ready / Telemetry Active |
| `005` | #6 | [005. Active Clamp Circuit (Auxiliary MOSFET + Clamp Capacitor)](../09_Interactive_Sandboxes/active_clamp_lab.html) | Passive & Active Snubbers / Clamps | V_clamp = V_in · (D)/(1 - D); V_DS,max = V_in + V_clamp | ✅ Ready / Telemetry Active |
| `006` | #7 | [006. Two-Switch Forward Primary Clamp (Dual Reset Diodes)](../09_Interactive_Sandboxes/two_switch_forward_clamp_lab.html) | Passive & Active Snubbers / Clamps | V_DS(max) = V_in + V_f (D_max ≤ 0.5); I_mag,pk = (V_in · D)/(L_mag f_sw) | ✅ Ready / Telemetry Active |
| `007` | #8 | [007. Tertiary Reset Winding Clamp](../09_Interactive_Sandboxes/tertiary_reset_winding_clamp_lab.html) | Passive & Active Snubbers / Clamps | V_DS(max) = V_in (1 + N_p/N_r); D_max = (N_p)/(N_p + N_r) | ✅ Ready / Telemetry Active |
| `008` | #9 | [008. TVS Diode Clamp (Unidirectional / Bidirectional)](../09_Interactive_Sandboxes/tvs_diode_clamp_lab.html) | Passive & Active Snubbers / Clamps | V_C,max = V_BR + I_PP · R_dyn; t_p = (L_lk I_PP)/(V_clamp - V_in) | ✅ Ready / Telemetry Active |
| `009` | #10 | [009. Zener Voltage Clamp](../09_Interactive_Sandboxes/zener_voltage_clamp_lab.html) | Passive & Active Snubbers / Clamps | V_DS,max = V_in + V_Z + I_Z(Z_ZT + R_Z); t_clamp = (L_lk I_Z)/(V_Z,eff) | ✅ Ready / Telemetry Active |
| `010` | #11 | [010. RC Zobel Network](../09_Interactive_Sandboxes/rc_zobel_network_lab.html) | Passive & Active Snubbers / Clamps | R_Z = R_L; C_Z = (L_load)/(R_L^2) | ✅ Ready / Telemetry Active |
| `011` | #12 | [011. Turn-Off Snubber (Polarized RCD)](../09_Interactive_Sandboxes/turn_off_rcd_snubber_lab.html) | Passive & Active Snubbers / Clamps | dV_CE/dt = I_load/C_s; t_on(min) ≥ 3 R_s C_s | ✅ Ready / Telemetry Active |
| `012` | #13 | [012. Turn-On Snubber (Series Saturable Inductor + Parallel Diode/Resistor)](../09_Interactive_Sandboxes/turn_on_rld_snubber_lab.html) | Passive & Active Snubbers / Clamps | di/dt_on = V_bus/L_s; V_CE,max = V_bus + I_load · R_s | ✅ Ready / Telemetry Active |
| `013` | #14 | [013. Undeland Snubber (Half-Bridge Unified Snubber)](../09_Interactive_Sandboxes/undeland_snubber_lab.html) | Passive & Active Snubbers / Clamps | di/dt_on = V_bus/L_s; dV_CE/dt_off = I_load/C_s | ✅ Ready / Telemetry Active |
| `014` | #15 | [014. McMurray Snubber (Thyristor / Inverter Commutation Snubber)](../09_Interactive_Sandboxes/mcmurray_snubber_lab.html) | Passive & Active Snubbers / Clamps | f_0 = (1)/(2π√(L_c C_c)); I_pk = V_bus√(C_c/L_c) | ✅ Ready / Telemetry Active |
| `015` | #16 | [015. Marquardt Snubber](../09_Interactive_Sandboxes/marquardt_snubber_lab.html) | Passive & Active Snubbers / Clamps | di/dt_on = V_bus/L_s; dV/dt_off = I_load/C_s | ✅ Ready / Telemetry Active |
| `016` | #17 | [016. High-Frequency DC-Link Busbar Snubber](../09_Interactive_Sandboxes/hf_dc_link_busbar_snubber_lab.html) | Passive & Active Snubbers / Clamps | Δ V_os = L_loop · di/dt; V_DS,pk = V_bus + Δ V_os | ✅ Ready / Telemetry Active |
| `017` | #18 | [017. Rectifier Bridge Commutation Snubber](../09_Interactive_Sandboxes/rectifier_bridge_commutation_snubber_lab.html) | Passive & Active Snubbers / Clamps | R_snub,opt = √(L_line/C_snub); ζ = R_snub/2√(C_snub/L_line) | ✅ Ready / Telemetry Active |

## Category 2: Overvoltage, Crowbar, Reverse-Polarity & Surge Protection (`018`–`027`)

| Serial | Ch # | Circuit / Sandbox Title | Subsystem Category | Key Equations / Focus | Status |
|:---:|:---:|---|---|---|:---:|
| `018` | #19 | [018. MOV (Metal Oxide Varistor) Surge Absorber](../09_Interactive_Sandboxes/mov_surge_absorber_lab.html) | Overvoltage, Crowbar, Reverse-Polarity & Surge Protection | I = k · V^α; E_MOV = ∫ v(t) i(t) dt | ✅ Ready / Telemetry Active |
| `019` | #20 | [019. GDT (Gas Discharge Tube) Primary Surge Arrestor](../09_Interactive_Sandboxes/gdt_primary_surge_arrestor_lab.html) | Overvoltage, Crowbar, Reverse-Polarity & Surge Protection | V_sparkover > 1.3 · V_pk,line; R_arc : >10 GΩ → <0.05 Ω | ✅ Ready / Telemetry Active |
| `020` | #21 | [020. MOV + GDT Hybrid Surge Network](../09_Interactive_Sandboxes/mov_gdt_hybrid_surge_network_lab.html) | Overvoltage, Crowbar, Reverse-Polarity & Surge Protection | V_MOV + V_arc > V_mains,pk; I_leak,standby < 1 µA | ✅ Ready / Telemetry Active |
| `021` | #22 | [021. Thyristor / SIDACtor Crowbar Surge Protector](../09_Interactive_Sandboxes/thyristor_sidactor_crowbar_lab.html) | Overvoltage, Crowbar, Reverse-Polarity & Surge Protection | V_BO > V_DRM ≥ V_pk,op; I_crowbar,pk ≈ (V_surge - V_T)/(R_lim) | ✅ Ready / Telemetry Active |
| `022` | #23 | [022. SCR Output Crowbar Overvoltage Circuit](../09_Interactive_Sandboxes/scr_output_crowbar_lab.html) | Overvoltage, Crowbar, Reverse-Polarity & Surge Protection | V_trip = V_Z + V_GT + I_GT R_G; I^2 t_SCR ≫ I^2 t_fuse | ✅ Ready / Telemetry Active |
| `023` | #24 | [023. Active Electronic Crowbar (MOSFET-Based)](../09_Interactive_Sandboxes/active_mosfet_crowbar_lab.html) | Overvoltage, Crowbar, Reverse-Polarity & Surge Protection | V_OVP = V_ref(1 + R_1/R_2); I_D,pk = (V_OVP)/(R_dump + R_DS(on)) | ✅ Ready / Telemetry Active |
| `024` | #25 | [024. Series Linear Overvoltage Limiter / Surge Stopper](../09_Interactive_Sandboxes/series_linear_surge_stopper_lab.html) | Overvoltage, Crowbar, Reverse-Polarity & Surge Protection | V_DS = V_in - V_clamp; P_pass = V_DS · I_load | ✅ Ready / Telemetry Active |
| `025` | #26 | [025. Reverse Polarity Schottky Diode Protection](../09_Interactive_Sandboxes/reverse_polarity_schottky_lab.html) | Overvoltage, Crowbar, Reverse-Polarity & Surge Protection | P_loss = V_F · I_load; V_out,series = V_batt - V_F | ✅ Ready / Telemetry Active |
| `026` | #27 | [026. P-Channel / N-Channel Reverse Polarity MOSFET Circuit](../09_Interactive_Sandboxes/reverse_polarity_mosfet_lab.html) | Overvoltage, Crowbar, Reverse-Polarity & Surge Protection | P_loss = I_load^2 · R_DS(on); Δ V = I_load · R_DS(on) | ✅ Ready / Telemetry Active |
| `027` | #28 | [027. Active Bridge Rectifier (Ideal Diode Bridge)](../09_Interactive_Sandboxes/active_bridge_rectifier_lab.html) | Overvoltage, Crowbar, Reverse-Polarity & Surge Protection | P_loss = 2 · I_rms^2 · R_DS(on); Δ V_bridge = 2 · I_load · R_DS(on) | ✅ Ready / Telemetry Active |

## Category 3: Gate Drive, Slew-Rate, EMI Filtering & Magnetics (`028`–`050`)

| Serial | Ch # | Circuit / Sandbox Title | Subsystem Category | Key Equations / Focus | Status |
|:---:|:---:|---|---|---|:---:|
| `028` | #29 | [028. Asymmetric Gate Drive (R_g(on) / R_g(off) Turn-Off Diode)](../09_Interactive_Sandboxes/asymmetric_gate_drive_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | I_g(on) = (V_drv - V_plt)/(R_g(on) + R_g,int + R_src); I_g(off) = (V_plt - V_f)/((R_g(on) ∥ R_g(off)) + R_g,int + R_snk) | ✅ Ready / Telemetry Active |
| `029` | #30 | [029. Active Miller Clamp Circuit](../09_Interactive_Sandboxes/active_miller_clamp_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | I_miller = C_gd · dV_DS/dt; V_GS,bump = I_miller · R · (1 - e^(-t_edge/(R C_iss))) < V_th | ✅ Ready / Telemetry Active |
| `030` | #31 | [030. Bipolar Totem-Pole Gate Drive Booster](../09_Interactive_Sandboxes/bipolar_totem_pole_gate_drive_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | I_G,pk = (V_CC - V_BE)/(R_G + R_g,int); I_Q,pk ≈ beta_F · I_B, V_GS,max = V_CC - V_BE | ✅ Ready / Telemetry Active |
| `031` | #32 | [031. Negative Turn-Off Bias Gate Drive](../09_Interactive_Sandboxes/negative_turn_off_bias_gate_drive_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | V_GS(off) = -V_neg, V_margin = V_th + \|V_EE\| - ΔV_Miller; I_miller = C_gd · dV_DS/dt | ✅ Ready / Telemetry Active |
| `032` | #33 | [032. Bootstrap Gate Drive Circuit (Diode + Capacitor)](../09_Interactive_Sandboxes/bootstrap_gate_drive_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | C_boot ≥ (Q_g)/(Δ V_boot); V_B,max = V_DC + V_CC - V_f | ✅ Ready / Telemetry Active |
| `033` | #34 | [033. Bootstrap Overvoltage Zener Clamp](../09_Interactive_Sandboxes/bootstrap_overvoltage_zener_clamp_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | V_BS,uncl = V_CC + \|V_S,min\| - V_F; I_Z,pk = (V_BS,uncl - V_Z)/(R_boot) | ✅ Ready / Telemetry Active |
| `034` | #35 | [034. Charge Pump High-Side Gate Drive](../09_Interactive_Sandboxes/charge_pump_high_side_gate_drive_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | I_pump = C_fly · f_osc · (V_CC - 2 V_f); V_CP = V_S + V_CC - 2 V_f | ✅ Ready / Telemetry Active |
| `035` | #36 | [035. Pulse Transformer Isolated Gate Drive](../09_Interactive_Sandboxes/pulse_transformer_isolated_gate_drive_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | V_on · t_on = V_off · t_off (∫ V dt = 0); V_drv · t_on(max) < B_sat · A_e · N_p | ✅ Ready / Telemetry Active |
| `036` | #37 | [036. Gate-Source Bleeder Resistor (R_gs)](../09_Interactive_Sandboxes/gate_source_bleeder_resistor_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | τ_off = R_gs · C_iss; I_leak = V_drv/R_gs, P_Rgs = (V_drv^2)/(R_gs) | ✅ Ready / Telemetry Active |
| `037` | #38 | [037. Gate-Source Bidirectional TVS / Zener Clamp](../09_Interactive_Sandboxes/gate_source_tvs_zener_clamp_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | V_br(clamp) < V_GS(max) (SiC: +20 V / -10 V); C_TVS < 50 pF (avoid slowing switching edges) | ✅ Ready / Telemetry Active |
| `038` | #39 | [038. Gate Ferrite Bead Parasitic Oscillation Damper](../09_Interactive_Sandboxes/gate_ferrite_bead_damper_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | f_osc = (1)/(2π √(L_gate C_iss)); Z_fb(100 MHz) ≥ 2 √(L_gate/C_iss) | ✅ Ready / Telemetry Active |
| `039` | #41 | [039. Two-Level Turn-Off (2LTO) Soft Fault Shutdown](../09_Interactive_Sandboxes/two_level_turn_off_2lto_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | V_CE,pk = V_DC + L_stray · \|di/dt\|; Δ V_step = V_drv - V_int, t_2LTO | ✅ Ready / Telemetry Active |
| `040` | #42 | [040. Active di/dt & dv/dt Slew-Rate Control](../09_Interactive_Sandboxes/active_didt_dvdt_slew_control_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | I_G2 = C_gd · (dV_DS/dt)_target; V_LS = L_source · di_D/dt | ✅ Ready / Telemetry Active |
| `041` | #43 | [041. Saturable Reactor (Mag-Amp / Magnetic Bead) di/dt Limiter](../09_Interactive_Sandboxes/saturable_reactor_didt_limiter_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | t_sat = (N · A_e · Δ B)/(V_bus); E_on = ∫ V_DS(t) I_D(t) dt | ✅ Ready / Telemetry Active |
| `042` | #44 | [042. Differential-Mode LC Input Filter](../09_Interactive_Sandboxes/differential_mode_lc_input_filter_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | f_c = (1)/(2π √(L_DM C_DM)); R_d ≈ √(L_DM/C_DM) | ✅ Ready / Telemetry Active |
| `043` | #45 | [043. Common-Mode Choke + X/Y Capacitor EMI Filter](../09_Interactive_Sandboxes/common_mode_choke_xy_emi_filter_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | f_CM = (1)/(2π √(L_CM · 2 C_Y)); I_leak = 2π f_line (2 C_Y) V_AC | ✅ Ready / Telemetry Active |
| `044` | #46 | [044. Multi-Stage Pi (π) EMI Filter](../09_Interactive_Sandboxes/multi_stage_pi_emi_filter_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | Attn ≈ (f/f_c)^4 (-80 dB/dec) | ✅ Ready / Telemetry Active |
| `045` | #47 | [045. Ferrite Bead + Bypass Capacitor Pi-Filter](../09_Interactive_Sandboxes/ferrite_bead_pi_filter_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | Z_FB(f) = R_FB(f) + j X_FB(f); I_sat ≥ 3 · I_DC | ✅ Ready / Telemetry Active |
| `046` | #48 | [046. Output LC Post-Filter (Ripple Reduction)](../09_Interactive_Sandboxes/output_lc_post_filter_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | f_post = (1)/(2π √(L_post C_out2)) | ✅ Ready / Telemetry Active |
| `047` | #49 | [047. Capacitance Multiplier (Active Ripple Filter)](../09_Interactive_Sandboxes/capacitance_multiplier_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | C_eff ≈ β · C_B; f_c = (1)/(2π R_B C_B) | ✅ Ready / Telemetry Active |
| `048` | #50 | [048. Active EMI Filter (AEF) Cancellation Circuit](../09_Interactive_Sandboxes/active_emi_filter_aef_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | Atten_dB = 20log_10(1 + \|G_loop(s)\|); I_inj(s) = -I_CM,noise(s) | ✅ Ready / Telemetry Active |
| `049` | #51 | [049. Transformer Faraday Shield / Copper Foil Screen](../09_Interactive_Sandboxes/transformer_faraday_shield_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | I_CM,bypass = C_p-sh · dV/dt; Atten_CM = -20log_10(1 - Cov) | ✅ Ready / Telemetry Active |
| `050` | #52 | [050. Y-Capacitor Primary-to-Secondary Return Path](../09_Interactive_Sandboxes/y_capacitor_return_path_lab.html) | Gate Drive, Slew-Rate, EMI Filtering & Magnetics | V_CM,ext/V_sw ≈ (C_ps)/(C_ps + C_Y1); I_leak = 2π f_line C_Y1 V_AC | ✅ Ready / Telemetry Active |

## Category 4: Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits (`051`–`074`)

| Serial | Ch # | Circuit / Sandbox Title | Subsystem Category | Key Equations / Focus | Status |
|:---:|:---:|---|---|---|:---:|
| `051` | #53 | [051. NTC Thermistor Inrush Current Limiter](../09_Interactive_Sandboxes/ntc_thermistor_inrush_limiter_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | I_inrush,pk = (V_pk)/(R_NTC(T_0) + ESR); E_surge = 1/2 C_bulk V_pk^2 | ✅ Ready / Telemetry Active |
| `052` | #54 | [052. NTC Thermistor + Electromagnetic Bypass Relay](../09_Interactive_Sandboxes/ntc_bypass_relay_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | P_saved = I_rms^2 · R_NTC(hot); t_delay > 3 R_NTC C_bulk | ✅ Ready / Telemetry Active |
| `053` | #55 | [053. NTC Thermistor + SCR / Triac Bypass](../09_Interactive_Sandboxes/ntc_scr_triac_bypass_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | P_loss(bypass) = V_TM · I_avg; t_fire ≈ -τ ln (1 - V_th/V_pk) | ✅ Ready / Telemetry Active |
| `054` | #56 | [054. PTC Thermistor Resettable Inrush Limiter](../09_Interactive_Sandboxes/ptc_thermistor_inrush_limiter_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | I_pre,pk = (V_pk)/(R_PTC(25°C) + R_src); R_PTC(T > T_Curie) > 15 kΩ | ✅ Ready / Telemetry Active |
| `055` | #57 | [055. Pre-Charge Resistor + Contactor Circuit](../09_Interactive_Sandboxes/precharge_resistor_contactor_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | τ_pre = R_pre · C_bus; E_Rpre = 1/2 C_bus V_bat^2 | ✅ Ready / Telemetry Active |
| `056` | #58 | [056. Active MOSFET Linear Inrush Limiter](../09_Interactive_Sandboxes/active_mosfet_linear_inrush_limiter_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | dV_out/dt = I_gate/C_gate; I_inrush = C_load · dV_out/dt | ✅ Ready / Telemetry Active |
| `057` | #59 | [057. Hot-Swap / eFuse Controller Circuit](../09_Interactive_Sandboxes/hot_swap_efuse_controller_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | I_LIM = K_ILIM/R_ILIM; V_IMON = 0.25 V/A · I_out | ✅ Ready / Telemetry Active |
| `058` | #60 | [058. HV Startup Trickle-Charge Resistor Network](../09_Interactive_Sandboxes/hv_startup_trickle_charge_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | I_start = (V_bus - V_CC,avg)/(R_start); P_R = (V_bus^2)/(R_start) | ✅ Ready / Telemetry Active |
| `059` | #61 | [059. Depletion-Mode MOSFET HV Startup Current Source](../09_Interactive_Sandboxes/depletion_mosfet_hv_startup_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | I_start ≈ (0.8 \|V_GS(off)\|)/(R_s); V_GS(off) < V_GS = -V_CC = -18.5 V | ✅ Ready / Telemetry Active |
| `060` | #62 | [060. Auxiliary Bias Winding Rectifier & Filter](../09_Interactive_Sandboxes/auxiliary_bias_winding_rectifier_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | V_aux = N_aux/N_sec(V_out + V_f) - V_f,aux; 9.5 V < V_CC < 24 V (OVP window) | ✅ Ready / Telemetry Active |
| `061` | #63 | [061. Linear Pre-Regulator for Controller V_CC](../09_Interactive_Sandboxes/linear_preregulator_vcc_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | V_CC = V_Z - V_BE; P_Q1 = (V_raw - V_CC) · I_load | ✅ Ready / Telemetry Active |
| `062` | #64 | [062. Under-Voltage Lockout (UVLO) Hysteresis Divider](../09_Interactive_Sandboxes/uvlo_hysteresis_divider_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | V_OFF = V_ref (1 + R_top/R_bot); Δ V_hys = I_hys · R_top | ✅ Ready / Telemetry Active |
| `063` | #65 | [063. AC Brownout Detection & Shutdown Circuit](../09_Interactive_Sandboxes/ac_brownout_detection_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | V_BO = V_ref(1 + R_top/R_bo); τ_filt = R_eq · C_bo > 20 ms | ✅ Ready / Telemetry Active |
| `064` | #66 | [064. X-Capacitor Bleeder Resistor Network](../09_Interactive_Sandboxes/x_cap_bleeder_resistor_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | V(t) = V_pk · e^-t / (R_eq C_X); R_max = (1.0 s)/(C_X ln(V_pk/60)) | ✅ Ready / Telemetry Active |
| `065` | #67 | [065. Active IC X-Capacitor Discharge Circuit](../09_Interactive_Sandboxes/active_ic_xcap_discharge_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | t_dis = t_detect + (C_X (V_pk - 60))/(I_dis); P_loss,normal ≈ V_pk · I_leak < 1.2 mW | ✅ Ready / Telemetry Active |
| `066` | #68 | [066. Output Dummy Load / Pre-Load Resistor](../09_Interactive_Sandboxes/output_dummy_load_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | R_dummy = V_out/I_min; P_dummy = (V_out^2)/(R_dummy) | ✅ Ready / Telemetry Active |
| `067` | #69 | [067. Active Minimum Load Switch](../09_Interactive_Sandboxes/active_minimum_load_switch_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | I_th = V_ref/R_sense; P_saved = (V_out2^2)/(R_bleed) | ✅ Ready / Telemetry Active |
| `068` | #70 | [068. Soft-Start Capacitor Charging Circuit](../09_Interactive_Sandboxes/soft_start_cap_charging_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | t_SS = (C_SS · V_ref)/(I_SS); I_inrush = C_out · V_out/t_SS | ✅ Ready / Telemetry Active |
| `069` | #71 | [069. Soft-Stop / Controlled Output Discharge Circuit](../09_Interactive_Sandboxes/soft_stop_output_discharge_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | τ_dis = R_dis · C_out; E_pulse = 1/2 C_out V_out^2 | ✅ Ready / Telemetry Active |
| `070` | #72 | [070. Power-Good (PGOOD) Supervisor & Reset Generator](../09_Interactive_Sandboxes/pgood_supervisor_reset_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | V_UV = V_ref(1 + R_1/R_2); t_RESET = (C_DELAY · 1.00 V)/(1.2 µA) | ✅ Ready / Telemetry Active |
| `071` | #73 | [071. Multi-Rail Voltage Sequencing RC/MOSFET Delay](../09_Interactive_Sandboxes/multi_rail_sequencing_delay_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | t_delay = -R · C · ln(1 - V_th/V_drv) | ✅ Ready / Telemetry Active |
| `072` | #74 | [072. Ratiometric / Simultaneous Rail Tracking Circuit](../09_Interactive_Sandboxes/ratiometric_rail_tracking_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | R_trk1/R_trk2 = V_target/0.80 - 1; V_slave = min(V_TRK, 0.80 V) · G_fb | ✅ Ready / Telemetry Active |
| `073` | #75 | [073. Hold-Up Time Boost Capacitor Bank](../09_Interactive_Sandboxes/holdup_time_boost_bank_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | E_use = 1/2 C_hu (V_init^2 - V_min^2)η; t_hold = E_use/P_load | ✅ Ready / Telemetry Active |
| `074` | #76 | [074. Active ORing / Ideal Diode Controller (Redundant Supplies)](../09_Interactive_Sandboxes/active_oring_ideal_diode_lab.html) | Inrush Limiting, Startup, Auxiliary Bias, Bleeders & Supervisory Circuits | P_MOS = I_load^2 · R_DS(on); P_Schottky = 0.45 · I_load | ✅ Ready / Telemetry Active |

## Category 5: Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes (`075`–`100`)

| Serial | Ch # | Circuit / Sandbox Title | Subsystem Category | Key Equations / Focus | Status |
|:---:|:---:|---|---|---|:---:|
| `075` | #77 | [075. Type I Error Amplifier Compensation Network](../09_Interactive_Sandboxes/type_1_error_amp_comp_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | f_0 = (1)/(2π R_top C_f); G_EA(s) = -(1)/(s R_top C_f) | ✅ Ready / Telemetry Active |
| `076` | #78 | [076. Type II Error Amplifier Compensation Network](../09_Interactive_Sandboxes/type_2_error_amp_comp_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | f_z = (1)/(2π R_z C_z); f_p = (1)/(2π R_z (C_z ∥ C_p)) | ✅ Ready / Telemetry Active |
| `077` | #79 | [077. Type III Error Amplifier Compensation Network](../09_Interactive_Sandboxes/type_3_error_amp_comp_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | f_z1 = (1)/(2π R_z C_z); f_z2 = (1)/(2π (R_top+R_ff) C_ff) | ✅ Ready / Telemetry Active |
| `078` | #80 | [078. TL431 Shunt Regulator + Optocoupler Feedback Network](../09_Interactive_Sandboxes/tl431_optocoupler_feedback_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | V_out = 2.495(1 + R_top/R_bot); f_p,opto = (1)/(2π R_pullup C_comp) | ✅ Ready / Telemetry Active |
| `079` | #81 | [079. Optocoupler Bias & Fast-Lane Feed-Forward Network](../09_Interactive_Sandboxes/opto_bias_fast_lane_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | I_bias = V_F/R_bias | ✅ Ready / Telemetry Active |
| `080` | #82 | [080. Primary-Side Regulation (PSR) Auxiliary Sensing Divider](../09_Interactive_Sandboxes/psr_aux_sensing_divider_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | V_aux,knee = N_a/N_s(V_out + V_F,knee) | ✅ Ready / Telemetry Active |
| `081` | #83 | [081. Transformer-Coupled Isolated Feedback](../09_Interactive_Sandboxes/xfmr_coupled_feedback_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | G_Tfb = (N_p/N_s) · η_demod | ✅ Ready / Telemetry Active |
| `082` | #84 | [082. Digital Isolator / Capacitive Feedback Link](../09_Interactive_Sandboxes/digital_isolator_capacitive_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | I_cm = C_iso · dv/dt | ✅ Ready / Telemetry Active |
| `083` | #85 | [083. Current-Sense Shunt Resistor + Kelvin Filter](../09_Interactive_Sandboxes/current_sense_kelvin_filter_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | V_ESL = L_ESL · di/dt | ✅ Ready / Telemetry Active |
| `084` | #86 | [084. Current-Sense Leading-Edge Blanking (LEB) RC Filter](../09_Interactive_Sandboxes/current_sense_leb_rc_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | τ_leb = R_leb · C_leb | ✅ Ready / Telemetry Active |
| `085` | #87 | [085. Current-Sense Transformer (CT) + Burden Resistor & Reset Diode](../09_Interactive_Sandboxes/ct_burden_reset_diode_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | V_cs = I_pri/N R_burden; (V· t)_on = (V_cs,pk+V_F) t_on | ✅ Ready / Telemetry Active |
| `086` | #88 | [086. Lossless Inductor DCR Current-Sensing RC Network](../09_Interactive_Sandboxes/inductor_dcr_sensing_rc_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | τ_RC = R_s · C_s = L/DCR; V_Cs = I_L · DCR | ✅ Ready / Telemetry Active |
| `087` | #89 | [087. MOSFET R_DS(on) Valley Current Sensing](../09_Interactive_Sandboxes/mosfet_rdson_valley_sense_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | V_valley = -I_valley · R_DS(on)(T_j) | ✅ Ready / Telemetry Active |
| `088` | #90 | [088. Slope Compensation Ramp Injection Circuit](../09_Interactive_Sandboxes/slope_compensation_ramp_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | m_a ≥ 0.5 m_2; m_a = m_osc(R_f)/(R_f + R_slope) | ✅ Ready / Telemetry Active |
| `089` | #91 | [089. Cycle-by-Cycle Peak Current Limit Comparator](../09_Interactive_Sandboxes/cycle_by_cycle_ocp_comparator_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | I_lim = V_ref/R_cs; Δ I_os = V_in/L(t_prop+t_gd) | ✅ Ready / Telemetry Active |
| `090` | #92 | [090. Hiccup-Mode Overcurrent Protection (OCP) Timer](../09_Interactive_Sandboxes/hiccup_mode_ocp_timer_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | t_fault = (C_hic· 2.5 V)/(I_chg); t_cool = (C_hic· 2.0 V)/(I_dis) | ✅ Ready / Telemetry Active |
| `091` | #93 | [091. Foldback Current Limiting Circuit](../09_Interactive_Sandboxes/foldback_current_limiting_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | I_sc = V_BE/(R_sc(1-k)); I_knee = (V_BE + k V_out)/(R_sc(1-k)), k = R_fb1/(R_fb1+R_fb2) | ✅ Ready / Telemetry Active |
| `092` | #94 | [092. Constant-Current / Constant-Voltage (CC/CV) Dual Loop](../09_Interactive_Sandboxes/cc_cv_dual_loop_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | V_CV = V_ref(1 + R_v1/R_v2); I_CC = (V_ref)/(G · R_shunt) | ✅ Ready / Telemetry Active |
| `093` | #95 | [093. Active Droop Current-Sharing Circuit](../09_Interactive_Sandboxes/active_droop_current_share_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | V_IMON = I_out · R_shunt · G; Δ I = (V_os)/(R_shunt· G) | ✅ Ready / Telemetry Active |
| `094` | #96 | [094. Master-Slave Active Current-Sharing Bus](../09_Interactive_Sandboxes/master_slave_share_bus_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | V_CS_BUS = max(I_i R_sh G) - V_F; Δ I_off = (V_os)/(R_sh G) | ✅ Ready / Telemetry Active |
| `095` | #97 | [095. Line Feed-Forward Compensation Network](../09_Interactive_Sandboxes/line_feedforward_comp_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | V_ramp,pk = (V_in· T_sw)/(R_ff C_ramp); G_mod = 20log₁₀(G_mod) | ✅ Ready / Telemetry Active |
| `096` | #98 | [096. Input Voltage Sense Divider (AC/DC)](../09_Interactive_Sandboxes/input_voltage_sense_divider_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | K_div = (R_bot)/(R_top+R_bot); P_loss = (230^2)/(R_tot) | ✅ Ready / Telemetry Active |
| `097` | #99 | [097. Zero-Crossing Detection (ZCD) Winding Sense (CRM/QR)](../09_Interactive_Sandboxes/zcd_winding_sense_qr_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | t_val = π√(L_m C_oss,eq); f_res = (1)/(2π√(L_m C_oss,eq)) | ✅ Ready / Telemetry Active |
| `098` | #100 | [098. Valley Switching Delay Network](../09_Interactive_Sandboxes/valley_switching_delay_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | T_res/2 = π√(L_m C_oss); t_RC = R_th C_del ln(V_plat/V_th) | ✅ Ready / Telemetry Active |
| `099` | #101 | [099. Frequency Foldback / Burst-Mode Light-Load Control](../09_Interactive_Sandboxes/freq_foldback_burst_mode_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | f_sw = f_min + (f_max − f_min)·(V_COMP-1.10)/(1.10); D_burst = (t_burst)/(t_burst+t_sleep) | ✅ Ready / Telemetry Active |
| `100` | #102 | [100. Synchronization (SYNC) Clock Injection Network](../09_Interactive_Sandboxes/sync_clock_injection_lab.html) | Feedback Loops, Compensation, Current Sensing, Sharing & Timing Modes | τ_diff = R_bias C_sync; f_sync/f_free = 1.1–1.3× | ✅ Ready / Telemetry Active |

## Category 6: Thermal, Fault & Specialized Topology Sub-Circuits (`101`–`103`)

| Serial | Ch # | Circuit / Sandbox Title | Subsystem Category | Key Equations / Focus | Status |
|:---:|:---:|---|---|---|:---:|
| `101` | #104 | [101. PTC / Thermal Switch Shutdown Latch](../09_Interactive_Sandboxes/ptc_thermal_switch_shutdown_latch_lab.html) | Thermal, Fault & Specialized Topology Sub-Circuits | R_trip = R_bias·V_TH/(V_REF−V_TH); V_PTC = V_REF·R_PTC/(R_bias+R_PTC) | ✅ Ready / Telemetry Active |
| `102` | #105 | [102. Latched Fault Reset Circuit (SCR / Flip-Flop)](../09_Interactive_Sandboxes/latched_fault_reset_scr_lab.html) | Thermal, Fault & Specialized Topology Sub-Circuits | I_hold ≈ V_BE(1/R_be1 + 1/R_be2 + 1/R_trig); V_CC,off = V_LATCH + I_hold·R_pull | ✅ Ready / Telemetry Active |
| `103` | #106 | [103. Primary-to-Secondary Overvoltage Opto-Latch](../09_Interactive_Sandboxes/overvoltage_opto_latch_lab.html) | Thermal, Fault & Specialized Topology Sub-Circuits | V_OVP = V_Z + I_Z·R_led + V_F(LED); I_Z = V_F/R_bl + I_LED,min | ✅ Ready / Telemetry Active |

## Category 7: Synchronous Rectification, Resonant Tanks & Fast Transients (`104`–`107`)

| Serial | Ch # | Circuit / Sandbox Title | Subsystem Category | Key Equations / Focus | Status |
|:---:|:---:|---|---|---|:---:|
| `104` | #107 | [104. Synchronous Rectifier (SR) Self-Driven Gate Circuit](../09_Interactive_Sandboxes/synchronous_rectifier_self_driven_gate_lab.html) | Synchronous Rectification, Resonant Tanks & Fast Transients | V_GS = V_GW − V_F, P_SR = I²·R_DS(on) | ✅ Ready / Telemetry Active |
| `105` | #108 | [105. Synchronous Rectifier Smart Controller + V_DS Sense](../09_Interactive_Sandboxes/sr_smart_controller_vds_sense_lab.html) | Synchronous Rectification, Resonant Tanks & Fast Transients | V_DS = −I_SR·R_DS(on); off at V_DS > −8 mV | ✅ Ready / Telemetry Active |
| `106` | #109 | [106. LLC Resonant Tank (L_r, L_m, C_r) & Split-Capacitor Network](../09_Interactive_Sandboxes/llc_resonant_tank_split_cap_lab.html) | Synchronous Rectification, Resonant Tanks & Fast Transients | f_r1 = 1/(2π√(L_r·C_r)); f_r2 = 1/(2π√((L_r+L_m)·C_r)) | ✅ Ready / Telemetry Active |
| `107` | #110 | [107. Dynamic Load Transient Booster (DLTB)](../09_Interactive_Sandboxes/dynamic_load_transient_booster_lab.html) | Synchronous Rectification, Resonant Tanks & Fast Transients | ΔV_OUT ≈ ΔI/(2π·f_c·C_out); di/dt = V_L/L_aux | ✅ Ready / Telemetry Active |

## Category 8: PFC, AC Line, Three-Phase & DC-Link Circuits (`108`)

| Serial | Ch # | Circuit / Sandbox Title | Subsystem Category | Key Equations / Focus | Status |
|:---:|:---:|---|---|---|:---:|
| `108` | #112 | [108. PFC Multiplier Input Voltage & Current Shaping Network](../09_Interactive_Sandboxes/pfc_multiplier_current_shaping_lab.html) | PFC, AC Line, Three-Phase & DC-Link Circuits | I_mo = k·I_ac·(V_EA − 1.5)/V_ff² | ✅ Ready / Telemetry Active |
