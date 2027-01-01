%% init_Isolated_SMPS.m
% Topic 5, Isolated SMPS. Calculates every value that the model T05_Isolated_SMPS.slx uses.
% Struct Iso = parts and control of topic 5. Bus = topic 4 (upstream), Up = stand-in for topics 1 to 3 (it uses the voltage loop in Pfc), Down = stand-ins for topics 6 to 9 (downstream).
% Many fields hold six numbers, one for each main stage: LLC, two-switch forward, half bridge, full bridge, phase-shifted full bridge, LLC averaged. Iso.mode picks one of them.
% Names in brackets are symbols of HBPS_Parameter_Register.csv. "choice" = chosen here, "assumed" = typical value, no part chosen yet.
% Data sheets: "CFD7" = MOSFET IPP60R090CFD7, "SR" = MOSFET IPP051N15N5, "UCC" = UCC24612-1 (SLUSCM5A), "ETD49", "ETD29", "N87" = TDK, "TL" = TL431 (SLVS543), "SFH" = SFH617A-3, "ISO" = ISO7721 (SLLSEP3).
init_High_Voltage_Bus

% ---------------------------------------------------------------- which main stage runs, solver steps
Iso.mode   = 1;                                                                     % 1 LLC; 2 two-switch forward; 3 half bridge; 4 full bridge; 5 phase-shifted full bridge; 6 LLC, averaged (long runs)
Vb = Specs.Vout_bus;   Vlo = Down.V_ld_off;   Vhi = Specs.V_ovp;                    % V, bus: nominal, lowest and highest
Iso.V_o    = DCDC.Vout;   Iso.P_o = DCDC.Pout;   Iso.I_o = Iso.P_o/Iso.V_o;         % V, W, A                                  [V48_nom, P_LLC]
Iso.f_s    = 100e3;                                                                 % Hz, stages 2 to 5                        (choice)
Iso.t_dead = [192 192 192 192 288 192]*1e-9;                                        % s, dead time between two switches of a leg, 10 or 15 solver steps (choice)
Iso.R_link = 1e-4;   Iso.G_link = 1e-9;                                             % ohm, S, links J of the stages that are not used (assumed)
Iso.V_gate = Pfc.V_gate;   Iso.V_th = Pfc.V_th;                                     % V, gate driver supply, switching level of the MOSFET blocks
Iso.G_off  = 1e-7;                                                                  % S, blocking MOSFET                       (assumed)
Iso.Rds_25 = 0.090;   Iso.k_R = 0.171/0.075;                                        % ohm, -, largest on-resistance at 25 C, rise up to 150 C (CFD7)
Iso.R_on   = Iso.Rds_25*(1 + (Iso.k_R - 1)*(100 - 25)/125);                         % ohm, primary MOSFET at 100 C
Iso.V_bd   = 1.0;    Iso.R_bd = 0.02;                                               % V, ohm, its body diode                   (CFD7, assumed)
Iso.C_oss  = 751e-12;   Iso.C_er = 73e-12;                                          % F, output capacitance 0 to 400 V: same time, same energy (CFD7)
Iso.Q_oss  = Iso.C_oss*400;   Iso.C_leg = 2*Iso.C_oss;                              % As, F, charge of one MOSFET, capacitance at the middle of a leg
Iso.Q_sw   = 21e-9;   Iso.R_g = 10 + 8;   Iso.V_pl = 5.5;                           % As, ohm, V, switching charge, gate resistor with the 8 ohm inside, plateau (assumed, choice, CFD7)
Iso.t_sw   = Iso.Q_sw*Iso.R_g/(Iso.V_gate - Iso.V_pl);                              % s, voltage and current cross each other

% ---------------------------------------------------------------- 5.6 [N6] transformer of every stage, core ETD49 of N87
%                 LLC    forward  half b.  full b.  phase s. averaged
Iso.N_p    = [    16      24       12       24       20       16 ];                % turns, primary                           (choice)
Iso.N_s    = [     4       8        4        4        4        4 ];                % turns, secondary (two halves, forward: one) (choice)
Iso.g      = [   1.3       0        0        0      0.3      1.3 ];                % mm, air gap; phase shift: more magnetising current helps the switching (choice)
Iso.A_e    = 211e-6;   Iso.V_e = 24.1e-6;   Iso.l_N = 0.086;   Iso.A_N = 269.4e-6;  % m2, m3, m, m2: core area, volume, mean turn, winding window (ETD49)
Iso.n      = Iso.N_p./Iso.N_s;                                                      % turns ratio
Iso.A_L    = 3800e-9*ones(1, 6);   j = Iso.g > 0;   Iso.A_L(j) = 314e-9*Iso.g(j).^-0.741;     % H, per turn squared, without and with gap (ETD49)
Iso.L_m    = Iso.A_L.*Iso.N_p.^2;                                                   % H, magnetising inductance
Iso.L_lk   = [11.7 2.5 2.5 2.5 2.5 11.7]*1e-9.*Iso.N_p.^2;                          % H, leakage: windings side by side (LLC), interleaved (others) (assumed)
rho = 1.724e-8*(1 + 0.00393*80);   Iso.k_cu = 0.35;   Iso.k_ac = 1.5;               % ohm m, copper at 100 C; copper share of the window; more resistance at 100 kHz (assumed)
Iso.A_p    = 0.5*Iso.k_cu*Iso.A_N./Iso.N_p;   Iso.A_s = 0.5*Iso.k_cu*Iso.A_N./(2*Iso.N_s);    % m2, copper of one turn, half of the window for each side
Iso.R_p    = Iso.k_ac*rho*Iso.N_p*Iso.l_N./Iso.A_p;   Iso.R_s = Iso.k_ac*rho*Iso.N_s*Iso.l_N./Iso.A_s;      % ohm, windings
pv = [57 375 390]*1e3;   fv = [25 100 300]*1e3;   Bv = [0.2 0.2 0.1];               % W/m3 at 100 C, Hz, T                     (N87)
Iso.al     = log(pv(2)/pv(1))/log(fv(2)/fv(1));                                     % exponent of the frequency
Iso.be     = (log(pv(2)/pv(3)) - Iso.al*log(fv(2)/fv(3)))/log(Bv(2)/Bv(3));         % exponent of the flux density
Iso.k_c    = pv(2)/(fv(2)^Iso.al*Bv(2)^Iso.be);                                     % W/m3, Steinmetz equation
Iso.B_sat  = 0.39;                                                                  % T at 100 C                               (N87)
Iso.R_th   = 11;   Iso.T_air = Bus.T_air;                                           % K/W, C, transformer to air               (assumed) [T_air]

% ---------------------------------------------------------------- 5.7 [N7] rectifier
Iso.V_ds   = [2*Iso.V_o, Vhi/3 + Iso.V_o*0, 2*Vhi/2/3, 2*Vhi/6, 2*Vhi/5, 2*Iso.V_o];           % V, blocking voltage of a rectifier at 430 V, without ringing
Iso.R_sr   = [7.6 18 18 18 18 7.6]*1e-3;                                            % ohm at 100 C: 150 V type (SR, read from the curve), 250 V type (assumed)
Iso.V_bs   = 0.75;   Iso.R_bs = 2e-3;                                               % V, ohm, body diode                       (SR, read from the curve)
Iso.V_son  = 0.240;  Iso.V_soff = 0.009;   Iso.V_arm = 0.5;                         % V, controller: on, off, armed again      (UCC)
Iso.t_son  = 80e-9;  Iso.t_soff = 16e-9;   Iso.t_smin = 375e-9;                     % s, delay on, delay off, shortest on-time (UCC)
Iso.use_sr = 1;                                                                     % 1 = synchronous rectifier, 0 = body diodes only (test)
Iso.L_o    = [1e-6 47e-6 15e-6 15e-6 15e-6 1e-6];   Iso.R_Lo = 4e-3;                % H, ohm, output choke, bridged by a link in stages 1 and 6 (choice, assumed)
Iso.C_o    = 2200e-6;   Iso.ESR_o = 6e-3;                                           % F, ohm, output capacitor                 [C_LLC] (assumed)
Iso.R_path = 0.010;                                                                 % ohm, ideal diode and wiring              [R_llc_path]
Iso.V_x    = Iso.V_o + Iso.I_o*(Iso.R_path + Iso.R_sr + Iso.R_s + Iso.R_Lo*[0 1 1 1 1 0]);     % V, average voltage that the transformer has to deliver

% ---------------------------------------------------------------- 5.2 [N2] two-switch forward
Iso.D_max2 = 0.45;                                                                  % the core needs the same time for its reset (choice)
Iso.D_2    = Iso.V_x(2)*Iso.n(2)/Vb;   Iso.D_2lo = Iso.V_x(2)*Iso.n(2)/Vlo;         % duty cycle at 400 V and 350 V
Iso.dI_2   = Iso.V_x(2)*(1 - Iso.D_2)/(Iso.L_o(2)*Iso.f_s);                         % A, ripple of the choke, peak to peak
Iso.I_m2   = Vb*Iso.D_2/(Iso.L_m(2)*Iso.f_s);                                       % A, magnetising current at the end of the pulse
Iso.t_r2   = Iso.D_2/Iso.f_s;                                                       % s, reset time, same as the on-time
Iso.B_2    = Vb*Iso.D_2/(Iso.f_s*Iso.N_p(2)*Iso.A_e);                               % T, highest flux density, one direction only
Iso.I_pk2  = (Iso.I_o + Iso.dI_2/2)/Iso.n(2) + Iso.I_m2;                            % A, highest switch current
Iso.I_rms2 = sqrt(Iso.D_2*((Iso.I_o/Iso.n(2) + Iso.I_m2/2)^2 + (Iso.dI_2/Iso.n(2) + Iso.I_m2)^2/12));      % A RMS, both switches: a trapezoid of load current and magnetising current

% ---------------------------------------------------------------- 5.3 [N3] half bridge and full bridge
Iso.D_3    = Iso.V_x(3)*2*Iso.n(3)/Vb;   Iso.D_4 = Iso.V_x(4)*Iso.n(4)/Vb;          % share of each half cycle with voltage, at 400 V
Iso.D_3lo  = Iso.D_3*Vb/Vlo;   Iso.D_4lo = Iso.D_4*Vb/Vlo;                          % the same at 350 V
Iso.B_3    = Iso.D_3*Vb/2/(4*Iso.f_s*Iso.N_p(3)*Iso.A_e);                           % T, half bridge: half the voltage, half the turns
Iso.B_4    = Iso.D_4*Vb/(4*Iso.f_s*Iso.N_p(4)*Iso.A_e);                             % T, full bridge
Iso.dI_3   = Iso.V_x(3)*(1 - Iso.D_3)/(Iso.L_o(3)*2*Iso.f_s);                       % A, ripple of the choke
Iso.I_rms3 = Iso.I_o/Iso.n(3)*sqrt(Iso.D_3);   Iso.I_rms4 = Iso.I_o/Iso.n(4)*sqrt(Iso.D_4);    % A RMS, primary winding
Iso.C_sp   = 4.7e-6;   Iso.ESR_f = 5e-3;                                            % F, ohm, each of the two split capacitors, film (choice, assumed)
Iso.dV_sp  = Iso.I_o/Iso.n(3)*Iso.D_3/(2*Iso.f_s)/(2*Iso.C_sp);                     % V, ripple of the middle voltage

% ---------------------------------------------------------------- 5.4 [N4] phase-shifted full bridge
Iso.L_r5   = 21e-6;   Iso.R_r = 15e-3;                                              % H, ohm, choke in series with the transformer (choice, assumed)
Iso.L_z    = Iso.L_r5 + Iso.L_lk(5);                                                % H, all the inductance that moves the lagging leg
Iso.R_lost = 4*Iso.L_z*Iso.f_s/Iso.n(5)^2;                                          % ohm, the lost duty acts like a resistor at the output
Iso.D_lost = 4*Iso.L_z*Iso.f_s*Iso.I_o/(Iso.n(5)*Vb);                               % lost duty at full load
Iso.k_m5   = Iso.L_m(5)/(Iso.L_m(5) + Iso.L_z);                                      % share of the bus voltage at the transformer: L_R and L_M divide it
Iso.D_e5   = Iso.V_x(5)*Iso.n(5)/(Vb*Iso.k_m5);                                     % part of the half cycle with voltage at the output choke
Iso.D_5    = Iso.D_e5 + Iso.D_lost;                                                 % phase shift that is needed, 1 = half a cycle
Iso.D_5lo  = Iso.D_5*Vb/Vlo;                                                        % the same at 350 V
Iso.B_5    = Iso.V_x(5)*Iso.n(5)/(4*Iso.f_s*Iso.N_p(5)*Iso.A_e);                    % T
Iso.dI_5   = Iso.V_x(5)*(1 - Iso.D_e5)/(Iso.L_o(5)*2*Iso.f_s);        % A, ripple of the output choke
Iso.I_m5   = Iso.V_x(5)*Iso.n(5)/(4*Iso.L_m(5)*Iso.f_s);                            % A, peak of the magnetising current
ia = Iso.I_o/Iso.n(5) + Iso.I_m5;   ib = -Iso.I_o/Iso.n(5) + Iso.I_m5;              % A, primary current at the end of the free-wheeling time and after the change of direction
Iso.I_rms5 = sqrt(Iso.D_e5*((Iso.I_o/Iso.n(5))^2 + Iso.I_m5^2/3) + (1 - Iso.D_5)*ia^2 + Iso.D_lost*(ia^2 + ia*ib + ib^2)/3);     % A RMS: power pulse, free-wheeling, change of direction
Iso.E_zvs  = Iso.Q_oss*Vb;                                                          % J, energy that one leg needs for a loss-free transition
Iso.w_z    = 1/sqrt(Iso.L_z*Iso.C_leg);   Iso.Z_z = sqrt(Iso.L_z/Iso.C_leg);        % rad/s, ohm, choke and capacitance of the leg
Iso.t_z    = pi/2/Iso.w_z;                                                          % s, a quarter of this oscillation: the best dead time
Iso.I_zvs  = Vb/(Iso.Z_z*sin(min(pi/2, Iso.w_z*Iso.t_dead(5))));                    % A, primary current from which the leg gets to the other side within the dead time
Iso.I_ozvs = (Iso.I_zvs - Iso.I_m5)*Iso.n(5) + Iso.dI_5/2;                          % A, load from which the first leg switches without loss

% ---------------------------------------------------------------- 5.5 [N5] LLC resonant converter
Iso.C_r    = 3*39e-9;   Iso.L_r = 13.5e-6;                                          % F, H, resonant capacitor; choke with the leakage (choice)
Iso.L_rx   = Iso.L_r - Iso.L_lk(1);                                                 % H, separate choke, the transformer brings the rest
Iso.ESR_r  = 10e-3;                                                                 % ohm, resonant capacitor                  (assumed)
Iso.f_r    = 1/(2*pi*sqrt(Iso.L_r*Iso.C_r));   Iso.Z_r = sqrt(Iso.L_r/Iso.C_r);     % Hz, ohm, resonance
Iso.lam    = Iso.L_r/Iso.L_m(1);                                                    % -, 1/L_n
Iso.R_ac   = 8/pi^2*Iso.n(1)^2*Iso.V_x(1)/Iso.I_o;   Iso.Q = Iso.Z_r/Iso.R_ac;      % ohm, -, load seen by the tank, quality factor
Iso.M_g    = @(x, Q) 1./sqrt((1 + Iso.lam*(1 - 1./x.^2)).^2 + (Q*(x - 1./x)).^2);   % gain with sine waves (first harmonic)
Iso.k_q    = 0.24;                                                                  % -, the real currents are no sine waves: fitted to the exact steady state at half and full load. Only above the resonance: below it the load changes the gain by less than 1 percent
Iso.M_c    = @(x, Q) 1./(1 + Iso.lam*(1 - 1./x.^2) + Iso.k_q*Q*max(x - 1./x, 0));  % corrected gain, within 1.6 percent of the exact values
Iso.V_r1   = Iso.V_x(1) + Iso.I_o*pi^2/8*(Iso.R_on + Iso.R_p(1) + Iso.ESR_r + Iso.R_r)/Iso.n(1)^2;       % V, output voltage with all resistances of the tank
Iso.M_nom  = 2*Iso.n(1)*Iso.V_r1/Vb;   Iso.M_lo = Iso.M_nom*Vb/Vlo;   Iso.M_hi = 2*Iso.n(1)*Iso.V_o/Vhi;    % gain at 400 V, at 350 V, at 430 V without load
Iso.f_min  = DCDC.f_min;   Iso.f_max = DCDC.f_max;                                  % Hz                                       [f_llc_min, f_llc_max]
fz_ = @(G, M, a, b) fzero(@(x) G(x, Iso.Q) - M, [a b])*Iso.f_r;
Iso.f_fha  = fz_(Iso.M_g, Iso.M_nom, 0.7, 2);                                       % Hz, 400 V, full load, calculated with sine waves
Iso.f_nom  = fz_(Iso.M_c, Iso.M_nom, 0.7, 2);   Iso.f_lo = fz_(Iso.M_c, Iso.M_lo, 0.7, 1.2);  % Hz, corrected: 400 V and 350 V, full load
Iso.f_hi   = Iso.f_r/sqrt(1 - (1/Iso.M_hi - 1)/Iso.lam);                            % Hz, 430 V without load: exact, no current in the rectifier
Iso.I_m    = Iso.n(1)*Iso.V_x(1)/(4*Iso.L_m(1)*Iso.f_r);                            % A, peak of the magnetising current at resonance
Iso.I_p    = sqrt((pi*Iso.I_o/(2*sqrt(2)*Iso.n(1)))^2 + (Iso.I_m/sqrt(3))^2);       % A RMS, primary winding at resonance
Iso.I_ppk  = hypot(pi*Iso.I_o/(2*Iso.n(1)), Iso.I_m);                               % A, its peak, first harmonic
Iso.V_Cr   = Iso.I_ppk/(2*pi*Iso.f_r*Iso.C_r);                                      % V, peak of the AC voltage of C_R
Iso.t_zvs  = 2*Iso.Q_oss/Iso.I_m;                                                   % s, time that the leg needs to change over
Iso.V_fav  = 1e-3;                                                                  % V, diode of the averaged stage               (choice)
Iso.I_srr  = pi/4*Iso.I_o;                                                          % A RMS, each rectifier
Iso.B_1    = Iso.n(1)*Iso.V_x(1)/(4*Iso.f_r*Iso.N_p(1)*Iso.A_e);                    % T, at resonance
Iso.L_e    = pi^2/4*Iso.L_r/Iso.n(1)^2;                                             % H, averaged stage: inductance seen from the output
Iso.R_e    = pi^2/8*((Iso.R_on + Iso.R_p(1) + Iso.ESR_r + Iso.R_r)/Iso.n(1)^2 + Iso.R_sr(1) + Iso.R_s(1));  % ohm, averaged stage: all resistances
Iso.R_x    = Iso.k_q*pi^2/8*Iso.Z_r/Iso.n(1)^2;                                     % ohm, averaged stage: above the resonance the tank acts like the resistor R_x (x - 1/x)
Iso.s_hi   = Iso.f_max/Iso.f_r - Iso.f_r/Iso.f_max;                                 % -, averaged stage: largest value of x - 1/x, at the highest frequency

% ---------------------------------------------------------------- 5.6 [N6] heat of every transformer at 400 V, full load
Iso.B_pk   = [Iso.n(1)*Iso.V_x(1)/(4*Iso.f_nom*Iso.N_p(1)*Iso.A_e), Iso.B_2/2, Iso.B_3, Iso.B_4, Iso.B_5];   Iso.B_pk(6) = Iso.B_pk(1);     % T, half of the flux swing
Iso.f_t    = [Iso.f_nom Iso.f_s*[1 1 1 1] Iso.f_nom];                               % Hz
Iso.P_core = Iso.k_c*Iso.f_t.^Iso.al.*Iso.B_pk.^Iso.be*Iso.V_e;                     % W
Iso.V_eff2 = [(Iso.n(1)*Iso.V_x(1))^2, 2*Iso.D_2*Vb^2, Iso.D_3*(Vb/2)^2, Iso.D_4*Vb^2, Iso.V_x(5)*Iso.n(5)*Vb];   Iso.V_eff2(6) = Iso.V_eff2(1);     % V^2, square of the RMS voltage at the primary
Iso.R_c    = Iso.V_eff2./Iso.P_core;                                                % ohm, core loss as a resistor across L_M
Iso.I_pr   = [Iso.I_p, Iso.I_rms2, Iso.I_rms3, Iso.I_rms4, Iso.I_rms5, Iso.I_p];       % A RMS, primary winding
is2 = @(D) Iso.I_o^2*(1 + D)/4;                                                     % A^2, one half of a centre tap: full current, then half of it
Iso.I_s2   = [2*Iso.I_srr^2, Iso.D_2*Iso.I_o^2, 2*is2(Iso.D_3), 2*is2(Iso.D_4), Iso.I_o^2*(1 - Iso.D_lost/3), 2*Iso.I_srr^2];       % A^2, both halves together; phase shift: L_R keeps the current in one half
Iso.P_cu   = Iso.R_p.*Iso.I_pr.^2 + Iso.R_s.*Iso.I_s2;                              % W
Iso.T_tr   = Iso.T_air + Iso.R_th*(Iso.P_core + Iso.P_cu);                          % C

% ---------------------------------------------------------------- heat of all five stages side by side, 400 V, full load
Iso.n_ser  = [1 2 1 2 2 1];   Iso.n_q = [2 2 2 4 4 2];                              % primary MOSFETs in series, MOSFETs in all
Iso.P_q    = Iso.n_ser.*Iso.R_on.*Iso.I_pr.^2;                                      % W, primary MOSFETs, resistance only
Iso.I_on   = [0, (Iso.I_o - Iso.dI_2/2)/Iso.n(2), (Iso.I_o - Iso.dI_3/2)/Iso.n(3), (Iso.I_o - Iso.dI_3/2)/Iso.n(4), 0, 0];      % A, current at the moment of closing; 0 = the switch closes at 0 V
Iso.P_on   = Iso.n_q.*Iso.f_t.*(0.5*Vb/2*Iso.I_on*Iso.t_sw + 0.5*Iso.C_er*(Vb/2)^2*(Iso.I_on > 0));       % W, closing with half of the bus voltage across the MOSFET (not in the model)
Iso.I_sr2  = Iso.I_s2;   Iso.I_sr2(2) = Iso.I_o^2;                                  % A^2, both rectifiers together; forward: the second one carries the free-wheeling current
Iso.P_sr   = Iso.R_sr.*Iso.I_sr2 + [2 2 2 2 2 2].*Iso.f_t*Iso.t_son*Iso.V_bs*Iso.I_o.*[0 1 1 1 1 0];      % W, both rectifiers: resistance, body diode during the delay on (LLC: the current starts at 0)
Iso.P_ch   = (Iso.R_Lo*[0 1 1 1 1 0] + Iso.R_path)*Iso.I_o^2;                       % W, output choke, ideal diode and wiring
Iso.P_sum  = Iso.P_q + Iso.P_on + Iso.P_core + Iso.P_cu + Iso.P_sr + Iso.P_ch;      % W
Iso.eta    = Iso.P_o./(Iso.P_o + Iso.P_sum);                                        % efficiency without gate drivers and control

% ---------------------------------------------------------------- 5.1 [N1] flyback: auxiliary supply 12 V, 2 A from the bus, core ETD29
Iso.V_a    = 12;   Iso.I_a = 2;   Iso.P_a = Iso.V_a*Iso.I_a;   Iso.R_a = Iso.V_a/Iso.I_a;       % V, A, W, ohm             (choice)
Iso.f_a    = SimCtrl.f_sw;   Iso.eta_a = 0.85;                                      % Hz, efficiency                           (choice, assumed) [eta_aux]
Iso.V_a_lo = 100;   Iso.V_a_off = 90;                                               % V, it starts above this bus voltage and stops below (choice)
Iso.D_a    = 0.45;                                                                  % largest duty cycle                       (choice)
Iso.L_amax = (Iso.V_a_lo*Iso.D_a)^2*Iso.eta_a/(2*Iso.P_a*Iso.f_a);                  % H, largest primary inductance for this duty cycle
Iso.N_pa   = 48;   Iso.N_sa = 6;   Iso.g_a = 0.45;                                  % turns, mm                                (choice)
Iso.L_a    = 124e-9*Iso.g_a^-0.7*Iso.N_pa^2;                                        % H, primary inductance                    (ETD29)
Iso.n_a    = Iso.N_pa/Iso.N_sa;                                                     % turns ratio
Iso.I_apk  = sqrt(2*Iso.P_a/(Iso.eta_a*Iso.L_a*Iso.f_a));                           % A, peak of the primary current, the same at every bus voltage
Iso.I_alim = 1.7;                                                                   % A, current limit                         (choice)
Iso.B_a    = Iso.L_a*Iso.I_alim/(Iso.N_pa*76.0e-6);                                 % T, at the current limit
Iso.D_a400 = Iso.L_a*Iso.I_apk*Iso.f_a/Vb;   Iso.D_a100 = Iso.D_a400*Vb/Iso.V_a_lo; % duty cycle at 400 V and at 100 V
Iso.V_fa   = 0.7;    Iso.R_fa = 0.02;                                               % V, ohm, output diode, 150 V Schottky     (assumed)
Iso.V_or   = Iso.n_a*(Iso.V_a + Iso.V_fa);                                          % V, output voltage seen from the primary
Iso.t_dm   = Iso.L_a*Iso.I_apk/Iso.V_or;                                            % s, time in which the core gives its energy away
Iso.L_la   = 0.015*Iso.L_a;                                                         % H, leakage, 1.5 percent                  (assumed)
Iso.V_cl   = 170;                                                                   % V, wanted clamp voltage                  (choice)
Iso.P_cl   = 0.5*Iso.L_la*Iso.I_apk^2*Iso.f_a*Iso.V_cl/(Iso.V_cl - Iso.V_or);       % W, heat in the clamp resistor
Iso.R_cl0  = Iso.V_cl^2/Iso.P_cl;   Iso.R_cl = 27e3;   Iso.C_cl = 10e-9;            % ohm, ohm, F, calculated and chosen       (choice)
Iso.V_clr  = fzero(@(v) v^2/Iso.R_cl - 0.5*Iso.L_la*Iso.I_apk^2*Iso.f_a*v/(v - Iso.V_or), [Iso.V_or + 1, 1000]);      % V, clamp voltage with the chosen resistor
Iso.V_qa   = Vhi + Iso.V_clr;                                                       % V, highest voltage of the switch Q_A (800 V type)
Iso.V_da   = Iso.V_a + Vhi/Iso.n_a;                                                 % V, reverse voltage of the output diode
Iso.R_qa   = 1.4;                                                                   % ohm, switch Q_A at 100 C, 800 V type     (assumed)
Iso.C_a    = 1000e-6;   Iso.ESR_a = 0.012;                                          % F, ohm, output capacitor                 (choice, assumed)
Iso.dV_a   = Iso.n_a*Iso.I_apk*Iso.ESR_a;                                           % V, ripple, mostly from the series resistance
Iso.V_tl   = 2.495;                                                                 % V, reference                             (TL)
Iso.k_a    = Iso.V_tl/Iso.V_a;                                                      % V/V, divider at the output
Iso.CTR    = 1.0;    Iso.CTR_min = 0.34/1.0;                                        % A/A, optocoupler 1.0 to 2.0 at 10 mA; 0.34 at 1 mA (SFH)
Iso.R_led  = 1.0e3;  Iso.R_pu = 4.7e3;   Iso.f_opto = 10e3;                         % ohm, ohm, Hz, LED resistor, pull-up, pole of the optocoupler (choice, choice, assumed)
Iso.K_cs   = 0.4;                                                                   % A/V, current command for 1 V at the feedback pin (choice)
Iso.f_ca   = 800;                                                                   % Hz, crossover of this loop               (choice)
Iso.G_a    = Iso.V_a/Iso.I_apk;   Iso.f_pa = 1/(pi*Iso.R_a*Iso.C_a);                % V/A, Hz, output voltage for the peak current: gain at 0 Hz, pole
Iso.K_opt  = Iso.CTR*Iso.R_pu/Iso.R_led*Iso.K_cs;                                   % A/V, from the LED resistor to the current command
Iso.K_pa   = abs(1 + 1j*Iso.f_ca/Iso.f_pa)/(Iso.G_a*Iso.K_opt*Iso.k_a);             % V/V, gain around the TL431 for this crossover
Iso.f_za   = 100;   Iso.K_ia = 2*pi*Iso.f_za*Iso.K_pa;                              % Hz, 1/s, zero of the controller          (choice)
Iso.V_aon  = 11;   Iso.V_aoff = 10;                                                 % V, AUX_OK on and off                     (choice)
Iso.t_ssa  = 10e-3;                                                                 % s, soft start of the current limit       (choice)

% ---------------------------------------------------------------- 5.8 [N8] control of the main stage
Iso.t_ss   = 0.020;                                                                 % s, ramp of the set point                 [t_llc_ramp]
Iso.V_ovp  = 62;   Iso.t_trip = Pfc.t_trip;                                         % V, s, overvoltage trip, longest trip time [V48_ovp, t_trip_max]
Iso.I_ocp  = [16 13 13 9 9 16];                                                     % A, trip level of the primary current     (choice)
Iso.V_pg   = 44;   Iso.V_pgoff = 40;                                                % V, power good on and off                 [V48_on, V48_off]
Iso.V_skip = 0.5;                                                                   % V, above the set point by this much: no pulses (choice)
Iso.k_o    = 1/32;   Iso.LSB = 3.3/4096;                                            % V/V, V, divider and 12-bit converter     (choice)
Iso.tau_o  = 10e-6;                                                                 % s, filter before the converter           (choice)
Iso.u_max  = [1 Iso.D_max2 0.92 0.92 0.92 1];                                       % largest control value                    (choice)
Iso.fb     = 1;                                                                     % 1 = digital isolator, 2 = optocoupler in the path of the control value
Iso.t_iso  = 11e-9;                                                                 % s, delay of the digital isolator         (ISO, typical)
Iso.I_smax = Iso.I_ocp(1) + 430/2/Iso.L_r*Iso.t_trip;                               % A, a short circuit can only drive the current up to this value: 215 V at L_R until the trip works
Iso.k_div  = 1;                                                                     % test: 1 = divider in order, less = it reports too little
Iso.k_res  = 1;                                                                     % drive reserve of the controller output: 1 for the digital isolator, 2 for an optocoupler that may lose half of its transfer ratio
Iso.k_ctr  = 1;                                                                     % test: transfer ratio by its nominal value
Iso.f_osc  = [0 1 1 1 1 0]*Iso.f_s;                                                 % Hz, fixed frequency; 0 = the control value sets it
x = Iso.f_nom/Iso.f_r;   D_ = 0.01;   Vf = @(x) (Vb/(2*Iso.n(1)) - Iso.R_x*(x - 1/x)*Iso.I_o)/(1 + Iso.lam*(1 - 1/x^2));      % V, voltage of the averaged stage at 400 V and full load
Iso.K_f    = (Vf(x - D_) - Vf(x + D_))/(2*D_*Iso.f_r);                              % V/Hz, output voltage for the frequency
%             LLC                            forward        half bridge      full bridge   phase shifted
Iso.K_u    = [Iso.K_f*(Iso.f_max - Iso.f_min), Vb/Iso.n(2), Vb/(2*Iso.n(3)), Vb/Iso.n(4), Vb*Iso.k_m5/Iso.n(5)];   Iso.K_u(6) = Iso.K_u(1);      % V, output voltage for the control value 1
Iso.L_f    = [Iso.L_e Iso.L_o(2:5) Iso.L_e];                                        % H, inductance of the output filter
Iso.R_f    = [Iso.R_e + Iso.R_x*(x - 1/x), [1 1 1 1]*Iso.R_Lo + Iso.R_sr(2:5) + Iso.R_s(2:5) + [0 0 0 Iso.R_lost], 0];   Iso.R_f(6) = Iso.R_f(1);      % ohm, its resistance
Iso.C_48   = 1000e-6;   Iso.ESR_48 = 10e-3;                                         % F, ohm, capacitor on the 48 V bus        [C48] (assumed)
Iso.f_c    = [900 1500 1500 1500 1500 900];                                         % Hz, crossover                            (choice)
Iso.f_z1   = [0 200 250 250 130 0];   Iso.f_z2 = [2500 600 900 900 4000 2500];      % Hz, zeros of the controller              (choice)
Iso.f_p    = 20e3;                                                                  % Hz, pole of the D part                   (choice)
Iso.P_step = Iso.P_o/2;                                                             % W, load step for the test                (choice)
Iso        = iso_loop(Iso, SimCtrl);                                                % K_p, K_i, K_d, phase margin and gain margin of all stages
Iso.u_0    = 0;   Iso.v_0 = 0;   Iso.v_a0 = 0;   Iso.v_cl0 = 0;   Iso.on_0 = 0;   Iso.v_cr0 = 0;        % start values: integrator, output, 12 V, clamp, logic, middle of the capacitors; all 0 = cold start
Iso.u_a0   = 0;   Iso.th_0 = 0.5*Iso.f_s/(800*SimCtrl.f_sw)*[1 1 1 1 1 1];           % V, -, voltage loop of the flyback, phase of the oscillator (half a step)
Iso.t_m    = 0;                                                                     % s, the meters for heat start here
Iso.f_tst  = 0;   Iso.a_tst = 0;                                                    % Hz, V, test signal for the loop gain, 0 = off

Iso.b_d    = Iso.K_d*2*pi*Iso.f_p/(1 + 2*pi*Iso.f_p*SimCtrl.Ts_ctrl);               % V/V, D part in the sampled controller: weight ...
Iso.a_d    = 1/(1 + 2*pi*Iso.f_p*SimCtrl.Ts_ctrl);                                  % ... and memory
Iso.S_ref  = Iso.V_o/Iso.t_ss;   Iso.S_a = Iso.I_alim/Iso.t_ssa;                    % V/s, A/s, slopes of the two soft starts
Iso.sel    = eye(6);   Iso.sw = [1 1 1 1 1 0];   Iso.no_L = [1 0 0 0 0 1];   Iso.one_w = [0 1 0 0 0 0];   Iso.none = 1 - Iso.one_w;      % switches of the modes: stage used; switched; without choke; forward (one winding)

% ---------------------------------------------------------------- upstream stand-in: topics 1 to 3, with the times measured in topic 4
Up.V_pk    = 325 - 2*Down.Vf_D6;                                                    % V, peak of 230 V behind the bridge
Up.R_up    = AcIn.R_inr;                                                            % ohm, inrush path                         [topic 1]
Up.t_ac    = 0.2202;   Up.t_pfc = Up.t_ac + AcIn.t_pfc;                             % s, mains good, PFC stage may run         (measured in topic 4)

% ---------------------------------------------------------------- downstream stand-in: 48 V bus with the converters of topic 6
Down.P_wA  = [0 0];   Down.P_wB = [0 0];   Down.P_w = [0 0];                        % W, nothing else on the 400 V bus: topic 5 takes all of it
Down.t_48  = [0 1e3];   Down.P_48 = Iso.P_o*[1 1];                                  % s, W, load of the 48 V bus
Down.R_48  = 1e6;                                                                   % ohm, a resistor across the 48 V bus; small = short circuit (test)
Down.V_48lo = 20;                                                                   % V, no division by zero while the bus is empty
Down.t_sc  = 1e3;   Down.R_sc = 0.02;                                               % s, ohm, moment and resistance of a short circuit (test)
Iso = rmfield(Iso, {'M_g', 'M_c'});                                                          % only numbers stay in the struct
clear Vb Vlo Vhi j rho pv fv Bv fz_ D_ x Vf is2 ia ib

[SimCtrl, Pfc, Bus, Iso] = iso_steps(SimCtrl, Pfc, Bus, Iso);                       % everything that depends on the solver step
