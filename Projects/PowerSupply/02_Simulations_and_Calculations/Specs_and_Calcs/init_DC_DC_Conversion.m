%% init_DC_DC_Conversion.m
% Topic 6, DC-DC Conversion. Calculates every value that the model T06_DC_DC_Conversion.slx uses.
% Struct Dc = parts and control of topic 6. Iso = topic 5 (upstream), Up = stand-in for topics 1 to 5, Down = stand-ins for the bench output and for topic 7, the battery pack.
% Two converters hang on the 48 V bus: the bench stage (two phases, four switches each, 0 to 60 V, 20 A, 600 W) and the battery converter (one phase, four switches, both directions).
% Fields with four numbers belong to four working points of the bench stage: 24 V 20 A, 30 V 20 A, 48 V 12.5 A, 60 V 10 A.
% Names in brackets are symbols of HBPS_Parameter_Register.csv. "choice" = chosen here, "assumed" = typical value, no part chosen yet.
% Data sheets: "CSD" = MOSFET CSD19532Q5B (TI, SLPS414B), "WE" = choke 7443641500 (Wuerth, rev. 006.000), "STPS" = Schottky diode STPS30M100S (ST, DS6171), "LM5176" = SNVSAI1D, "LM5170" = SNVSAQ6D, "SPRABU2" = slope rule (TI).
init_Isolated_SMPS

% ---------------------------------------------------------------- targets
Dc.V_i     = Iso.V_o;   Dc.V_ilo = Iso.V_pgoff;   Dc.V_ihi = Iso.V_ovp;             % V, 48 V bus: nominal, outputs stop, trip     [V48_nom, V48_off, V48_ovp]
Dc.f_bb    = 130e3;                                                                 % Hz, switching frequency of both converters    [f_bb]
Dc.V_omax  = 60;   Dc.I_omax = 20;   Dc.P_omax = 600;                               % V, A, W, bench output                         [V_bench, I_bench, P_bench]
Dc.V_pt    = [24 30 48 60];   Dc.I_pt = [20 20 12.5 10];                            % V, A, the four working points                 (choice)
Dc.N_ph    = 2;                                                                     % phases of the bench stage                     (choice)

% ---------------------------------------------------------------- 6.4 [N4] MOSFET and dead time, the same MOSFET everywhere
Dc.R_25    = 4.9e-3;   Dc.k_R = 1.55;                                               % ohm, -, largest on-resistance at 10 V and 25 C, factor at 100 C (CSD, read from the curve)
Dc.R_on    = Dc.R_25*Dc.k_R;                                                        % ohm, MOSFET at 100 C
Dc.V_bd    = 0.8;   Dc.R_bd = 2e-3;   Dc.G_off = 1e-7;                              % V, ohm, S, body diode, blocking MOSFET        (CSD, assumed, assumed)
Dc.V_gate  = Pfc.V_gate;   Dc.V_th = Pfc.V_th;                                      % V, gate driver supply, switching level of the MOSFET blocks
Dc.Q_sw    = 8.7e-9 + 13e-9 - 9.5e-9;   Dc.Q_rr = 249e-9;   Dc.Q_oss = 128e-9;      % As, switching charge, reverse recovery, output charge at 50 V (CSD)
Dc.Q_g     = 48e-9;                                                                 % As, whole gate charge                         (CSD)
Dc.R_g     = 3.3 + 1.2 + 1.5;   Dc.V_pl = 4;                                        % ohm, V, gate resistor with MOSFET and driver, plateau (choice, CSD, assumed; assumed)
Dc.t_sw    = Dc.Q_sw*Dc.R_g/(Dc.V_gate - Dc.V_pl);                                  % s, voltage and current cross each other
Dc.t_dmin  = 22e-9 + 6e-9 - 7e-9;                                                   % s, turn-off delay + fall time - turn-on delay (CSD)
Dc.t_dead  = 3/(800*SimCtrl.f_sw);                                                  % s, 57.7 ns: three solver steps; controllers use 45 ns (LM5176) and 40 ns (LM5170) (choice)
Dc.sync    = 1;                                                                     % 1 = synchronous rectifier, 0 = body diodes only (test)
Dc.ph2     = 1;                                                                     % 1 = second phase runs, 0 = one phase only (test)

% ---------------------------------------------------------------- 6.1 [N1] buck stage: choke and input capacitor
Dc.dI_w    = 0.62*Dc.I_omax/Dc.N_ph;                                                % A, wanted ripple at half duty: 62 percent of 10 A, two phases cancel it at the output (choice)
Dc.L_0     = Dc.V_i/(4*Dc.f_bb*Dc.dI_w);                                            % H, calculated choke: the ripple is largest at a duty cycle of 0.5
Dc.L       = 15e-6;   Dc.R_L = 2.64e-3;   Dc.I_sat = 22;   Dc.I_rat = 30;           % H, ohm, A, A, chosen choke: 10 percent less inductance at 22 A, 50 K warmer at 30 A (WE)
Dc.C_in    = 100e-6;   Dc.ESR_in = 3e-3;                                            % F, ohm, input capacitor of each converter     (choice, assumed)
Dc.R_s     = 2*Dc.R_on + Dc.R_L;                                                    % ohm, one phase: always two MOSFETs and the choke carry the current

% ---------------------------------------------------------------- 6.3 [N3] three regions, one rule for both duty cycles
Dc.d_t     = 0.08;                                                                  % -, share of a cycle that a switching leg gets at least near V_in = V_out: 615 ns (choice)
Dc.h_on    = 0.08;   Dc.h_off = 0.10;                                               % -, both legs switch while V_out/V_in is closer to 1 than this, with hysteresis (choice)
Dc.m_up    = 1.00;   Dc.m_dn = 0.985;                                               % -, current mode: from this ratio on the comparator ends the pulse of leg B, below the second one that of leg A (choice)
Dc.bb      = 1;                                                                     % 1 = three regions, 2 = both legs together like a classical buck-boost (test)
Dc.del     = Dc.t_dead*Dc.f_bb;                                                     % -, dead time as a share of the cycle: every leg loses it
for k_ = 1:4, q_(k_) = dc_point(Dc, Dc.V_pt(k_), Dc.I_pt(k_)); end                  %#ok<SAGROW>
Dc.m_pt    = [q_.m];   Dc.dA = [q_.dA];   Dc.dB = [q_.dB];   Dc.I_L = [q_.I_L];   Dc.dI = [q_.dI];   Dc.u_pt = [q_.up];        % -, -, -, A, A, -, ratio m, duty cycles, choke current, ripple peak to peak, 1 = boost
Dc.I_pk    = Dc.I_L + Dc.dI/2;                                                      % A, peak of the choke current
Dc.I_rms   = sqrt(Dc.I_L.^2 + Dc.dI.^2/12);                                         % A RMS, choke
Dc.D_cl    = Dc.V_pt./(Dc.V_pt + Dc.V_i);                                           % -, classical buck-boost: both legs with the same duty cycle
Dc.I_cl    = Dc.I_pt/Dc.N_ph./(1 - Dc.D_cl);   Dc.dI_cl = Dc.V_i*Dc.D_cl/(Dc.L*Dc.f_bb);        % A, A, its choke current and ripple
Dc.P_cl    = 2*(2*Dc.R_on + Dc.R_L)*(Dc.I_cl.^2 + Dc.dI_cl.^2/12) + 2*2*2*Dc.del*Dc.I_cl.*(Dc.V_bd + Dc.R_bd*Dc.I_cl);        % W, its heat without switching loss, both phases

% ---------------------------------------------------------------- 6.4 [N4] two phases, half a cycle apart
Dc.k_2     = @(D) abs(1 - 2*D)./max(D, 1 - D);                                      % -, ripple of the sum against the ripple of one phase
Dc.D_sw    = Dc.dA.*(1 - Dc.u_pt) + Dc.dB.*Dc.u_pt;                                 % -, duty cycle of the leg that makes the ripple
Dc.dI_sum  = Dc.dI.*Dc.k_2(Dc.D_sw);                                                % A, ripple of both chokes together (buck: at the output, boost: at the input)
Dc.D_rc    = 0.25;   Dc.V_rc = Dc.D_rc*Dc.V_i;   Dc.I_rc = 10;                      % -, V, A, test point for the cancellation: a quarter of a cycle (choice)
Dc.dI_rc   = Dc.V_rc*(1 - Dc.D_rc)/(Dc.L*Dc.f_bb);   Dc.dI_rs = Dc.dI_rc*Dc.k_2(Dc.D_rc);       % A, A, one choke, sum of both
frac_ = @(D) 2*D - floor(2*D);
Dc.I_cin   = 2*Dc.I_L.*sqrt(frac_(Dc.dA).*(1 - frac_(Dc.dA)))/2;                    % A RMS, input capacitor, two phases, buck pulses without ripple
Dc.I_cin1  = 2*Dc.I_L.*sqrt(Dc.dA.*(1 - Dc.dA));                                    % A RMS, the same with one phase for all the current
Dc.I_cout  = 2*Dc.I_L.*sqrt(frac_(1 - Dc.dB).*(1 - frac_(1 - Dc.dB)))/2;            % A RMS, output capacitor, boost pulses without ripple

% ---------------------------------------------------------------- 6.2 [N2] boost stage: output capacitor, right-half-plane zero
Dc.C_out   = 2*470e-6;   Dc.ESR_o = 5e-3;                                           % F, ohm, output capacitor                      (choice, assumed)
Dc.L_x     = 150e-6;                                                                % H, a ten times larger choke, only to see the right-half-plane zero (test)
Dc.R_pt    = Dc.V_pt./Dc.I_pt;                                                      % ohm, load resistor of the working point
Dc.L_e     = Dc.L/Dc.N_ph*max(Dc.m_pt, 1).^2;                                       % H, choke seen from the output
Dc.f_0     = 1./(2*pi*sqrt(Dc.L_e*Dc.C_out));                                       % Hz, resonance of choke and output capacitor
Dc.f_rhp   = Dc.R_pt./(2*pi*Dc.L_e);   Dc.f_rhp(Dc.m_pt < 1) = Inf;                 % Hz, right-half-plane zero, only when leg B switches
Dc.f_rhlo  = 6*(Dc.V_ilo/60)^2/(2*pi*Dc.L/Dc.N_ph);                                 % Hz, its lowest value: bus 40 V, 60 V, 10 A
Dc.t_x     = Dc.L_x/Dc.N_ph*Dc.m_pt(4)^2/Dc.R_pt(4);                                 % s, with this choke the output gets less current for so long after the duty cycle has gone up
Dc.dV_o    = (Dc.ESR_o*Dc.I_pk + (Dc.I_pt - Dc.I_L).*Dc.dB/(Dc.f_bb*Dc.C_out)).*(Dc.dB > 0) + Dc.ESR_o*Dc.dI_sum.*(Dc.dB == 0);      % V, output ripple: in boost the series resistance sees the peak of one choke, and the capacitor delivers the missing current
Dc.k_ohp   = 1;                                                                     % test: 1 = output divider in order, less = it reports too little

% ---------------------------------------------------------------- heat of the bench stage at the four points, both phases together
D1_ = Dc.dA;   D4_ = 1 - Dc.dB;
Dc.P_con   = 2*2*Dc.R_on*Dc.I_rms.^2;                                               % W, resistance of the MOSFETs: two carry the current at every moment
Dc.P_cu    = 2*Dc.R_L*Dc.I_rms.^2;                                                  % W, copper of both chokes
Dc.n_leg   = (Dc.dA < 1) + (Dc.dB > 0);                                             % legs that switch in a phase
Dc.P_dt    = 2*Dc.n_leg.*2*Dc.del.*Dc.I_L.*(Dc.V_bd + Dc.R_bd*Dc.I_L);              % W, body diode during both dead times of a cycle
Dc.V_sw    = [Dc.V_i Dc.V_i Dc.V_i 60];                                             % V, the voltage that the switching leg has to move
Dc.P_sw    = 2*Dc.n_leg*Dc.f_bb.*Dc.V_sw.*(0.5*(Dc.I_L - Dc.dI/2)*Dc.t_sw + 0.5*Dc.I_pk*Dc.t_sw + Dc.Q_rr + Dc.Q_oss);      % W, crossing of voltage and current, recovery, output charge (not in the model)
Dc.P_g     = 2*2*Dc.n_leg*Dc.Q_g*Dc.V_gate*Dc.f_bb;                                 % W, gate drive, from the 12 V                  (not in the model)
Dc.P_out   = Dc.V_pt.*Dc.I_pt;
Dc.P_mod   = Dc.P_con + Dc.P_cu + Dc.P_dt;                                          % W, the part that the model shows
Dc.eta     = Dc.P_out./(Dc.P_out + Dc.P_mod + Dc.P_sw + Dc.P_g);                    % -, efficiency with all parts
Dc.P_q1    = Dc.R_on*Dc.I_rms.^2.*Dc.dA + (Dc.dA < 1)*Dc.f_bb.*Dc.V_sw.*(0.5*(Dc.I_L - Dc.dI/2)*Dc.t_sw + 0.5*Dc.I_pk*Dc.t_sw + Dc.Q_rr + Dc.Q_oss);        % W, Q1, the hottest one in buck
Dc.R_th    = 0.8 + 3;   Dc.T_q1 = 80 + Dc.R_th*Dc.P_q1;                             % K/W, C, MOSFET through the board to the heatsink (CSD, assumed) [T_hs]
Dc.P_bd    = Dc.I_L(1)*(Dc.V_bd + Dc.R_bd*Dc.I_L(1))*(1 - Dc.dA(1));                % W, body diode instead of Q2 at 24 V, one phase
Dc.P_scho  = 0.475*Dc.I_L(1)*(1 - Dc.dA(1)) + 0.006*Dc.I_rms(1)^2*(1 - Dc.dA(1));   % W, a Schottky diode instead of Q2             (STPS)
Dc.P_q2    = Dc.R_on*Dc.I_rms(1)^2*(1 - Dc.dA(1));                                  % W, Q2 as synchronous rectifier, resistance only

% ---------------------------------------------------------------- 6.6 [N6] control of the bench stage
Dc.ctrl    = 2;                                                                     % 1 = voltage mode, 2 = peak current mode, 3 = fixed ratio m (test)
Dc.t_set   = [0 1e3];   Dc.V_set = [24 24];   Dc.t_ss = 10e-3;                      % s, V, s, set point over time, ramp for 60 V   (choice)
Dc.k_pg    = 0.95;                                                                  % -, output counts as good above this share of the set point (choice)
Dc.V_bbov  = 63;   Dc.I_lim = 18;   Dc.I_trip = Dc.I_sat;                           % V, A, A, overvoltage trip, limit in every cycle, trip [V_out_ovp] (choice, WE)
Dc.t_trip  = Pfc.t_trip;                                                            % s, longest trip time                          [t_trip_max]
Dc.m_a     = 2.0e6;                                                                 % A/s, slope compensation                       (choice)
Dc.S_a     = Dc.m_a/Dc.f_bb;                                                        % A, the same slope over one whole cycle
Dc.m_2     = Dc.V_i*(1 - Dc.h_on)/Dc.L;   Dc.m_amin = 0.5*Dc.m_2;                   % A/s, steepest falling slope in the buck region, smallest allowed compensation (SPRABU2)
Dc.al      = @(Vo, ma) -(Vo/Dc.L - ma)/((Dc.V_i - Vo)/Dc.L + ma);                   % -, a disturbance is multiplied by this from cycle to cycle
Dc.V_sub   = 36;   Dc.al_0 = Dc.al(Dc.V_sub, 0);   Dc.al_1 = Dc.al(Dc.V_sub, Dc.m_a);       % V, -, -, test point: without and with slope compensation (choice)
Dc.D_amx   = 0.94;   Dc.D_bmx = 0.45;   Dc.m_max = 1.7;                             % -, longest pulse of the leg that the comparator ends; largest ratio (choice)
Dc.LSB     = 75/2^16;                                                               % V, 16-bit converter for 75 V                  (choice)
Dc.tau_o   = 5e-6;                                                                  % s, filter before the converter                (choice)
Dc.f_c     = 2500;   Dc.f_z = Dc.f_c/8;                                             % Hz, Hz, crossover and zero, current mode      (choice)
Dc.f_cv    = 2600;   Dc.f_zv = [400 700];   Dc.f_pv = 40e3;                         % Hz, crossover, both zeros, pole, voltage mode (choice)
Dc.f_g     = [1000 2500 5000];                                                      % Hz, here the test measures the loop gain        (choice)
Dc.I_step  = 10;                                                                    % A, load step for the test                     (choice)

% ---------------------------------------------------------------- 6.5 [N5] battery converter
Dc.V_bat   = [40 51.2 55.2 58.4];                                                   % V, pack: empty, nominal, charging voltage, limit [Vpack_min, Vpack_nom, choice, Vpack_max]
Dc.L_b     = Dc.L;   Dc.R_Lb = Dc.R_L;                                              % H, ohm, the same choke                        (WE)
Dc.C_pk    = 2*470e-6;   Dc.ESR_pk = 5e-3;                                          % F, ohm, capacitor at the pack side            (choice, assumed)
Dc.P_bus   = (45 + 25)/0.87 + 100/0.95;                                             % W, other loads of the 48 V bus: +-15 V, 5 V, USB port [V_ana, V_log, eta_aux, P_pd, eta_pd]
Dc.eta_be  = 0.94;                                                                  % -, bench channel in the power budget          [eta_bench]
Dc.P_back  = Dc.P_omax/Dc.eta_be + Dc.P_bus;                                        % W, everything on the bus when the mains fails
Dc.V_ups   = 46;                                                                    % V, the pack holds the bus at this voltage     [V48_ups]
Dc.I_bd    = Dc.P_back/Dc.V_ups;                                                    % A, choke current then (pack above the bus)
Dc.I_blim  = 20;   Dc.I_bcc = 4;   Dc.I_btr = 24;                                  % A, A, A, largest choke current, charging current: 0.2 C of 20 Ah, trip: the choke has 30 percent less inductance at 26 A (choice, choice, WE)
Dc.P_chg   = 250;                                                                   % W, charger limit                              [P_chg_max]
Dc.P_sur   = DCDC.Pout - Dc.P_back;                                                 % W, left for the pack when the bench needs all its power
mb_ = Dc.V_bat(3)/Dc.V_i;   Dc.dB_b = 1 - 1/mb_;   Dc.I_Lb = Dc.I_bcc*mb_;          % -, A, at the charging voltage: duty cycle of leg B, choke current
Dc.dI_b    = Dc.V_i*Dc.dB_b/(Dc.L_b*Dc.f_bb);                                       % A, ripple of this choke
Dc.P_bch   = (2*Dc.R_on + Dc.R_Lb)*(Dc.I_Lb^2 + Dc.dI_b^2/12);   Dc.P_bdi = (2*Dc.R_on + Dc.R_Lb)*Dc.I_bd^2;      % W, W, conduction loss while charging and in backup

% ---------------------------------------------------------------- 6.7 [N7] charging control
Dc.V_cv    = Dc.V_bat(3);   Dc.I_end = 1;   Dc.V_re = 53.6;                         % V, A, V, 3.45 V per cell, full below 0.05 C, start again at 3.35 V per cell (choice)
Dc.t_full  = 0.5e-3;                                                                % s, the current must stay low for this time    (choice, short for the test)
Dc.V_pkov  = 60;   Dc.V_pklo = Dc.V_bat(1);                                         % V, V, overvoltage trip at the pack side, no discharge below (choice) [Vpack_min]
Dc.f_ci    = 3200;   Dc.f_zi = 320;                                                 % Hz, current loop: crossover, zero             (choice)
Dc.f_ccv   = 150;   Dc.k_u = 1.4;                                                   % Hz, -, constant-voltage loop with the pack, damping without it (choice)
Dc.f_cb    = 500;   Dc.f_zb = 100;                                                  % Hz, loop that holds the bus: crossover, zero  (choice)
Dc.R_pk    = 0.030;                                                                 % ohm, pack, switches and wiring                [R_pack_path]
Dc.I_endm  = Dc.I_end*(1 + Dc.ESR_pk/Dc.R_pk);                                      % A, average pack current when a sample first shows 1 A: the controller samples while Q8 is open, and then the pack gets a little less
Dc.aw      = 1;                                                                     % 1 = the waiting loops follow the chosen one, 0 = they do not (test)
Dc.K_t     = 0.2/SimCtrl.Ts_ctrl;                                                   % 1/s, how fast they follow                     (choice)
Dc.u_far   = 200;                                                                   % A, limit of a waiting loop                    (choice)
Dc.u_Lm    = 12;                                                                    % V, largest voltage of the I part of the current loop (choice)

% ---------------------------------------------------------------- upstream stand-in: topics 1 to 5
Up.C_O     = Iso.C_o;   Up.ESR_O = Iso.ESR_o;   Up.R_path = Iso.R_path;             % F, ohm, ohm, output of topic 5
Up.V_src   = Iso.V_o;                                                               % V
I_ = Iso.P_step/Iso.V_o;   C_ = Iso.C_o + Iso.C_48;                                 % A, F, load step of topic 5 and the capacitors on the bus
Up.Z_up    = Iso.dv(1)/(I_*exp(-0.7/sqrt(1 - 0.49)*acos(0.7)));                     % ohm, a choke with a resistor across it behaves like the voltage loop: same dip as in topic 5
Up.L_up    = C_*Up.Z_up^2;   Up.R_upx = Up.Z_up/(2*0.7);                            % H, ohm, this choke and resistor
Up.t_off   = 1e3;   Up.t_on = 2e3;   Up.t_ext = 1e3;                                % s, mains fails, mains is back, another topic trips (test)
Up.t_P     = [0 1e3];   Up.P_oth = Dc.P_bus*[1 1];                                  % s, W, other loads of the 48 V bus
Up.aux     = 1;                                                                     % 1 = 12 V and 5 V are there
Up.v_48    = Iso.V_o;                                                               % V, bus at t = 0

% ---------------------------------------------------------------- downstream stand-ins: bench output, battery pack of topic 7
Down.R_bb  = 1e6;   Down.t_bb = [0 1e3];   Down.I_bb = [20 20];                     % ohm, s, A, bench load: resistor, and a current over time
Down.t_sb  = 1e3;   Down.R_sb = 0.02;                                               % s, ohm, short circuit at the bench output     (test)
Down.soc   = [0 .05 .1 .2 .4 .6 .8 .9 .95 .98 1];                                   % -, state of charge
Down.V_oc  = 16*[2.5 3.0 3.2 3.25 3.29 3.31 3.33 3.34 3.36 3.42 3.60];              % V, 16 cells LiFePO4 without load              (assumed, topic 7 replaces it)
Down.Q_pk  = 20;   Down.k_fast = 1;   Down.soc_0 = 0.5;                             % Ah, -, -, pack, time faster than in reality, state at t = 0 (assumed, test, choice)
Down.t_cut = 1e3;                                                                   % s, the BMS opens the pack switch              (test)
Down.bat   = 1;                                                                     % 1 = pack connected and released

% ---------------------------------------------------------------- start values and test signals
Dc.v_o0    = 0;   Dc.i_L0 = [0 0];   Dc.r_0 = 0;                                    % V, A, V, bench output, both chokes, set-point ramp; all 0 = cold start
Dc.x_0     = 0;   Dc.x_0v = 0;   Dc.m_0 = 0;                                        % A, V, -, integrator of the current mode, of the voltage mode, ratio m
Dc.v_pk0   = interp1(Down.soc, Down.V_oc, Down.soc_0);   Dc.i_B0 = 0;               % V, A, pack side, choke of the battery converter
Dc.x_cv0   = 0;   Dc.x_b0 = 0;                                                      % A, A, integrators of the charging voltage and of the bus voltage
Dc.m_b0    = Dc.v_pk0/Dc.V_i;                                                       % -, ratio m of the battery converter at t = 0
Dc.en_bb   = 1;   Dc.en_bat = 1;                                                    % 1 = bench output switched on, battery converter switched on
Dc.m_s     = 0;   Dc.t_s = 1e3;                                                     % -, s, step of the ratio m (control 3), its moment (test)
Dc.a_tst   = 0;   Dc.f_tst = 0;   Dc.a_m = 0;   Dc.f_m = 0;                         % V, Hz, -, Hz, test signals for the loop gain and for the ratio m, 0 = off
Dc.k_mis   = 1;   Dc.k_mt = 0.995;                                                  % -, -, on-time of phase 2 against phase 1, and its value in the test
Dc.dI_mis  = (1 - Dc.k_mt)*Dc.m_pt(1)*Dc.V_i/(2*Dc.R_s);                            % A, in voltage mode: so much more in phase 1, so much less in phase 2
Dc.t_m     = 0;                                                                     % s, the heat meters start here

Dc         = dc_loop(Dc, Iso, SimCtrl);                                             % gains, phase margins, gain margins, dip after the load step
Dc         = rmfield(Dc, {'k_2', 'al'});                                            % only numbers stay in the struct
clear k_ q_ frac_ D1_ D4_ mb_ I_ C_

[SimCtrl, Pfc, Bus, Iso, Dc] = dc_steps(SimCtrl, Pfc, Bus, Iso, Dc);                % everything that depends on the solver step
