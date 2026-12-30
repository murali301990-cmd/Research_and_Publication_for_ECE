%% init_AC_DC_Front_End.m
% Topic 2, AC-DC Front-End. Calculates every value that the model T02_AC_DC_Front_End.slx uses.
% Struct Fe = parts of topic 2. AcIn and Grid = topic 1 (upstream), Down = stand-in for topics 3 and 4 (downstream).
% "choice" = chosen here, "standard" = from a standard, "assumed" = typical value, no part chosen yet.
init_AC_Mains_Input

% ---------------------------------------------------------------- which rectifier is connected
Fe.mode   = 3;                          % 1 half wave, 2 full wave with centre tap, 3 diode bridge, 4 thyristor bridge, 5 active bridge
Fe.R_link = 1e-4;                       % ohm, closed link J1 to J9    (assumed)
Fe.G_link = 1e-9;                       % S, open link                 (assumed)

% ---------------------------------------------------------------- 5.1 [N1] half-wave and full-wave rectifier
Fe.V_nom   = 230;                       % V RMS, mains of the comparison  (choice)
Fe.V_m     = sqrt(2)*Fe.V_nom;          % V, crest
Fe.R_test  = 100;                       % ohm, test load of the comparison (choice)
Fe.V_hw    = Fe.V_m/pi;                 % V, average, half wave
Fe.V_hw_rms = Fe.V_m/2;                 % V RMS, half wave
Fe.r_hw    = sqrt((Fe.V_hw_rms/Fe.V_hw)^2 - 1);     % ripple factor
Fe.V_fw    = 2*Fe.V_m/pi;               % V, average, full wave and bridge
Fe.V_fw_rms = Fe.V_m/sqrt(2);           % V RMS
Fe.r_fw    = sqrt((Fe.V_fw_rms/Fe.V_fw)^2 - 1);
Fe.V_R_ct  = 2*Fe.V_m;                  % V, reverse voltage with the centre tap
Fe.n_T     = 1;                         % turns ratio of T11, mains side to each half (choice)

% ---------------------------------------------------------------- 5.2 [N2] diode bridge
Fe.Vf = Boost.Vf_br;   Fe.Rf = Boost.Rf_br;                    % V, ohm, straight-line model at 125 C   [V_f_br, R_f_br]
Fe.I_D_avg = AcIn.I_pk/pi;                                     % A, average current of one diode at 85 V
Fe.I_D_rms = AcIn.I_pk/2;                                      % A RMS
Fe.P_D     = Fe.Vf*Fe.I_D_avg + Fe.Rf*Fe.I_D_rms^2;            % W, one diode
Fe.P_br    = 4*Fe.P_D;                                         % W, bridge at 85 V
I265       = 1057.4/265;                                       % A RMS at 265 V (module 1.1)
Fe.P_br265 = 2*(Fe.Vf*2*sqrt(2)/pi*I265 + Fe.Rf*I265^2);       % W, bridge at 265 V
Fe.P_trip  = 2*(Fe.Vf*2*sqrt(2)/pi*AcIn.I_worst + Fe.Rf*AcIn.I_worst^2);   % W, just before the brownout trip
Fe.V_R     = AcIn.V_pk_max + Fe.Vf;                            % V, reverse voltage at 265 V
Fe.Rth_jh  = 1.0;                                              % K/W, all four junctions to the heatsink (assumed)
Fe.T_j     = 80 + Fe.Rth_jh*Fe.P_trip;                         % C, with the heatsink at its limit of 80 C
Fe.Rth_ha  = (80 - 50)/Fe.P_trip;                              % K/W, heatsink to air of 50 C, for the bridge alone

% ---------------------------------------------------------------- 5.3 [N3] capacitor filter
Fe.C_in   = Boost.C_in;   Fe.ESR_in = Down.ESR_in;             % F, ohm, film capacitor of the PFC      [C_in]
Fe.C_F    = Boost.C;      Fe.ESR_F  = Boost.ESR;               % F, ohm, the bus capacitor used as a filter [C400, ESR_hot]
Fe.use_CF = 0;                                                 % 1 = link J10 connects C_F
Fe.V_F0   = 0;                                                 % V, C_F at t = 0
Fe.C_hs   = Down.C_par;   Fe.R_hs = Down.R_par;                % F, ohm, stray capacitance PGND to the heatsink (assumed)
Fe.V_c    = Fe.V_m - 2*Fe.Vf;                                  % V, highest capacitor voltage at 230 V
th1 = fzero(@(x) Fe.C_F*(Fe.V_c^2 - (Fe.V_c*sin(x))^2)/2 - Specs.P_bus*(pi/2 + x)/(2*pi*Specs.f_line), [0.2 1.5]);
Fe.th1    = th1*180/pi;                                        % degrees, the diodes start to conduct
Fe.V_min  = Fe.V_c*sin(th1);                                   % V, lowest capacitor voltage
Fe.dV_F   = Fe.V_c - Fe.V_min;                                 % V, ripple, peak to peak
Fe.th2    = 90 + asind(Specs.P_bus/(2*pi*Specs.f_line*Fe.C_F*Fe.V_c^2));     % degrees, the diodes stop
Fe.th_c   = Fe.th2 - Fe.th1;                                   % degrees, conduction angle
Fe.I_F_0  = 2*pi*Specs.f_line*Fe.C_F*Fe.V_c*cos(th1) + Specs.P_bus/Fe.V_min;                % A, peak without any resistance
Fe.R_F    = 2*Fe.Rf + Fe.ESR_F;                                % ohm, two diodes and the capacitor
wt        = 2*pi*Specs.f_line*Fe.R_F*Fe.C_F;                   % rad, time constant R_F*C_F as an angle
x         = linspace(0, 0.3, 3001);                            % rad after the start of the pulse
Fe.I_F_pk = max(2*pi*Specs.f_line*Fe.C_F*Fe.V_c/sqrt(1 + wt^2)*(cos(th1 + x - atan(wt)) - cos(th1 - atan(wt))*exp(-x/wt)) + Specs.P_bus/Fe.V_min);   % A, peak with this resistance
Fe.C_85   = 2*Specs.P_bus*0.01/(AcIn.V_pk_min^2);              % F, at 85 V this capacitor would be empty after 10 ms

% ---------------------------------------------------------------- 5.4 [N4] power factor and harmonics
Fe.N_m    = 200;                                               % samples in one mains cycle              (choice)
Fe.Ts_m   = 1/Specs.f_line/Fe.N_m;                             % s
Fe.S_min  = 1;   Fe.I1_min = 1e-4;   Fe.lim = 1e9;             % VA, A^2, no division by zero without current
Fe.PF_hw  = 1/sqrt(2);                                         % half wave with a resistor
Fe.THD_hw = 100;                                               % percent
n = 2:40;   L = zeros(1, 40);                                  % limits of IEC 61000-3-2, class A, A RMS (standard)
L([3 5 7 9 11 13]) = [2.30 1.14 0.77 0.40 0.33 0.21];   L(15:2:39) = 0.15*15./(15:2:39);
L([2 4 6]) = [1.08 0.43 0.30];                          L(8:2:40)  = 0.23*8./(8:2:40);
Fe.IEC = L(n);

% ---------------------------------------------------------------- 5.5 [N5] thyristor bridge, two thyristors and two diodes
Fe.V_T    = 1.0;   Fe.R_T = 0.015;                             % V, ohm, thyristor in conduction          (assumed)
Fe.I_H    = 0.05;                                              % A, holding current                       (assumed)
Fe.V_GT   = 3;     Fe.V_gate = 10;                             % V, trigger level of the block, gate pulse (assumed)
Fe.G_T    = 1e-7;                                              % S, blocking thyristor                    (assumed)
Fe.a_t    = [0 1e3];                                           % s,       the firing angle may change during a run ...
Fe.a_deg  = [90 90];                                           % degrees, ... along this table
Fe.z_bp   = 0.7;                                               % damping of the band-pass filter in front of the zero crossing (choice)
Fe.t_lag  = AcIn.tau_f + 2*SimCtrl.Ts_ctrl;                    % s, delay of the measured voltage: filter, two samplings
Fe.t_end  = 9.95e-3;                                           % s, the gate pulse ends before the next half cycle (choice)
Fe.a_set  = [0 30 60 90 120 150];                              % degrees, firing angles of the test          (choice)
Fe.V_a    = Fe.V_m/pi*(1 + cosd(Fe.a_set));                    % V, average output with a resistor load
Fe.V_a_rms = Fe.V_m*sqrt(1 - Fe.a_set/180 + sind(2*Fe.a_set)/(2*pi))/sqrt(2);     % V RMS
a1 = (cosd(180) - 1)/(2*pi);   b1 = 0.5;                       % fundamental at 90 degrees, share of V_m/R
Fe.PF_90  = sqrt(1 - 0.5);                                     % power factor at 90 degrees
Fe.THD_90 = 100*sqrt(0.5/(a1^2 + b1^2) - 1);                   % percent
Fe.a_1    = 179;   Fe.a_2 = 80;   Fe.t_ramp = 0.8;             % degrees, degrees, s, soft charging       (choice)
Fe.L_s    = AcIn.L_L + AcIn.L_N + AcIn.L_dm + AcIn.L_lk;       % H, everything in series with the pulse
da        = (Fe.a_1 - Fe.a_2)*pi/180*0.01/Fe.t_ramp + 2*pi*Specs.f_line*SimCtrl.Ts_ctrl;    % rad per half cycle, plus one step of the controller
Fe.dV_soft = AcIn.V_pk_max*da;                                 % V, step of the bus per pulse at the start of the ramp
s         = AcIn.V_pk_max*2*pi*Specs.f_line;                   % V/s, slope of the mains near its zero crossing
T1        = (1.5*Boost.C*Fe.dV_soft*Fe.L_s/s)^(1/3);           % s, from the firing until the mains has fallen to the bus voltage
Fe.I_soft = s*T1^2/(2*Fe.L_s);                                 % A, highest current while the bus is charged
Fe.t_fire = T1;

% ---------------------------------------------------------------- 5.6 [N6] active bridge, four MOSFETs
Fe.Rds_25 = 22e-3;   Fe.k_hot = 1.45;                          % ohm at 25 C, factor when hot             (assumed)
Fe.R_sr   = Fe.Rds_25*Fe.k_hot;                                % ohm
Fe.V_bd   = 0.8;     Fe.R_bd = 0.02;                           % V, ohm, body diode                       (assumed)
Fe.V_th   = 3;       Fe.G_sr = 1e-7;                           % V, threshold; S, blocking                (assumed)
Fe.V_g_on = 20;      Fe.V_g_off = 15;                          % V, the gates follow the mains voltage outside this window (choice)
x1 = asin(Fe.V_g_on/AcIn.V_pk_min);   x2 = asin(Fe.V_g_off/AcIn.V_pk_min);                                 % rad, body diodes alone near zero
Fe.P_sr   = 2*Fe.R_sr*AcIn.I_rms^2;                            % W, channels at 85 V
Fe.P_bd   = 2*Fe.V_bd*AcIn.I_pk*(x1^2 + x2^2)/2/pi;            % W, body diodes near the zero crossing
Fe.P_ab   = Fe.P_sr + Fe.P_bd;                                 % W, active bridge at 85 V
Fe.P_save = Fe.P_br - Fe.P_ab;                                 % W
Fe.P_ab265 = 2*Fe.R_sr*I265^2 + 2*Fe.V_bd*sqrt(2)*I265*((Fe.V_g_on/AcIn.V_pk_max)^2 + (Fe.V_g_off/AcIn.V_pk_max)^2)/2/pi;      % W at 265 V
Fe.R_even = Fe.P_br/2/AcIn.I_rms^2;                            % ohm, with this hot resistance nothing is saved
clear I265 th1 wt x n L a1 b1 da s T1 x1 x2

% ---------------------------------------------------------------- downstream stand-in: averaged PFC, 400 V bus, test loads
Down.load_kind = 1;                                            % 1 = PFC of topic 3 and bus, 2 = resistor R_TEST, 3 = converter with constant power, no PFC
Down.R_test = Fe.R_test;                                       % ohm
Down.P_cp   = Specs.P_bus;                                     % W
Down.V_cp_lo = 50;   Down.V_cp_hi = 1e3;                       % V, limits of the division
SimCtrl.Ts_sim = SimCtrl.Ts_ctrl/2;                            % s, solver step
SimCtrl.T_stop = 0.7;                                          % s
