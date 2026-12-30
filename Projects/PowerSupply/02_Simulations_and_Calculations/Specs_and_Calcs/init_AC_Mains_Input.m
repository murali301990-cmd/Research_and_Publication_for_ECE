%% init_AC_Mains_Input.m
% Topic 1, AC Mains Input. Calculates every value that the model T01_AC_Mains_Input.slx uses.
% Struct AcIn = parts of topic 1, Grid = upstream (utility grid), Down = downstream stub (topics 2 to 4).
% Names in brackets are symbols of HBPS_Parameter_Register.csv. "choice" = chosen here, "standard" = from a standard.
startup_init

% ---------------------------------------------------------------- upstream: the utility grid
Grid.V_rms   = Specs.Vac_min;           % V, RMS voltage at the start of the run
Grid.f       = Specs.f_line;            % Hz
Grid.phase   = 0;                       % rad, angle of the sine at t = 0
Grid.t_vec   = [0 1e3];                 % s,  the RMS voltage may change during a run ...
Grid.V_vec   = Grid.V_rms*[1 1];        % V,  ... along this table
Grid.t_plug  = [0 1e3];                 % s,  plug in the socket (1) or pulled (0)
Grid.plug    = [1 1];
Grid.V_surge = 0;                       % V, surge pulse 1.2/50 us added to the mains
Grid.t_surge = 1e-3;                    % s, start of the surge
Grid.tau_1   = 0.405e-6;                % s, rise and
Grid.tau_2   = 68.2e-6;                 % s, fall time constant of a 1.2/50 us pulse
Grid.R_plug  = 1e-3;                    % ohm, plug contact (assumed)

% ---------------------------------------------------------------- 5.1 [N1] mains voltage and source impedance
AcIn.V_pk_min = sqrt(2)*Specs.Vac_min;                     % V, crest at 85 V
AcIn.V_pk_max = sqrt(2)*Specs.Vac_max;                     % V, crest at 265 V
AcIn.P_in     = 1101.4;                                    % W, 85 V, full load, all losses of module 1.1
AcIn.I_rms    = AcIn.P_in/Specs.Vac_min;                   % A
AcIn.I_pk     = sqrt(2)*AcIn.I_rms;                        % A
AcIn.R_L = 0.24;   AcIn.L_L = 0.15/(2*pi*50);              % ohm, H, line conductor    (standard, IEC 60725)
AcIn.R_N = 0.16;   AcIn.L_N = 0.10/(2*pi*50);              % ohm, H, neutral conductor (standard, IEC 60725)
AcIn.Z_s   = hypot(AcIn.R_L + AcIn.R_N, 0.25);             % ohm
AcIn.I_sc  = Specs.Vac_max/AcIn.Z_s;                       % A RMS, short circuit at the socket
AcIn.dV_s  = AcIn.I_rms*(AcIn.R_L + AcIn.R_N);             % V, drop of the supply wires at full load (resistive part)

% ---------------------------------------------------------------- 5.2 [N2] fuse, surge, inrush
AcIn.P_lim    = 1200;                                      % W                                    [P_pfc_max]
AcIn.V_off    = 75;                                        % V RMS, brownout trip                 [Vac_low_trip]
AcIn.I_worst  = AcIn.P_lim/AcIn.V_off;                     % A, highest steady current before the trip
AcIn.I_fuse   = 20;                                        % A, time-lag, 300 V AC or more        (choice)
AcIn.use_fuse = AcIn.I_worst/AcIn.I_fuse;                  % share of the rating
AcIn.R_fuse   = 5e-3;                                      % ohm                                  (assumed)
AcIn.I2t_fuse = 100;                                       % A^2 s, smallest melting value allowed (choice)
AcIn.R_inr    = 22;                                        % ohm, inrush resistor                 (choice)
AcIn.I_inr    = AcIn.V_pk_max/(AcIn.R_inr + AcIn.R_L + AcIn.R_N);   % A, highest charging current
AcIn.E_inr    = 0.5*Boost.C*AcIn.V_pk_max^2;               % J, heat in the resistor per start
AcIn.I2t_inr  = AcIn.E_inr/AcIn.R_inr;                     % A^2 s
AcIn.tau_inr  = AcIn.R_inr*Boost.C;                        % s
AcIn.R_K1     = 5e-3;                                      % ohm, closed relay contact            (assumed)
AcIn.V_mov    = 700;                                       % V, clamping voltage of the varistor  (assumed, 300 V AC type)
AcIn.R_mov    = 0.2;                                       % ohm, slope above the clamping voltage (assumed)
AcIn.R_off    = 1e8;                                       % ohm, varistor at normal voltage      (assumed)
AcIn.G_open   = 1e-9;                                      % S, open relay or plug                (assumed)
AcIn.C_mov    = 0.4;                                       % nF, the varistor block counts in nF    (assumed)
AcIn.V_test   = 1000;   AcIn.R_test = 2;                   % V, ohm, surge test line to neutral   (standard, IEC 61000-4-5)
AcIn.I_mov    = (AcIn.V_test + AcIn.V_pk_max - AcIn.V_mov)/(AcIn.R_test + AcIn.R_mov);     % A
AcIn.V_let    = AcIn.V_mov + AcIn.R_mov*AcIn.I_mov;        % V, what the varistor lets through

% ---------------------------------------------------------------- 5.3 [N3] X and Y capacitors, discharge
AcIn.C_x2  = 1.0e-6;   AcIn.C_x1 = 1.0e-6;                 % F                                    [C_x2, C_x1]
AcIn.C_xd  = 2.2e-6;   AcIn.R_xd = 10;                     % F, ohm, damping branch               [C_xd, R_xd]
AcIn.ESR_x = 0.02;     AcIn.ESR_y = 0.05;                 % ohm, series resistance               (assumed)
AcIn.C_y   = 10e-9;                                        % F, each line to earth                [C_y]
AcIn.R_dis = 150e3;                                        % ohm                                  [R_xdis]
AcIn.C_xsum  = AcIn.C_x1 + AcIn.C_x2 + AcIn.C_xd;          % F
AcIn.tau_x   = AcIn.R_dis*AcIn.C_xsum;                     % s
AcIn.V_2s    = AcIn.V_pk_max*exp(-2/AcIn.tau_x);           % V, left 2 s after the plug is pulled
AcIn.t_60V   = AcIn.tau_x*log(AcIn.V_pk_max/60);           % s
AcIn.P_dis   = Specs.Vac_max^2/AcIn.R_dis;                 % W
AcIn.I_leak  = 2*pi*60*AcIn.C_y*Specs.Vac_max;             % A, earth current at 265 V, 60 Hz
AcIn.I_x     = 2*pi*Specs.f_line*AcIn.C_xsum*Specs.Vac_max;   % A, capacitor current at 265 V
AcIn.V_x0    = 0;                                          % V, X capacitors at t = 0

% ---------------------------------------------------------------- 5.4 [N4] EMI filter
AcIn.L_cm  = 2.2e-3;   AcIn.L_lk = 24e-6;                  % H, choke L3, stray inductance        [L_cm, L_cm_stray]
AcIn.k_cm  = 1 - AcIn.L_lk/(2*AcIn.L_cm);                  % coupling that gives this stray inductance
AcIn.G_cm  = 1e-6;                                         % S, leakage conductance of the choke model (small, keeps the solver stable)
AcIn.R_cm  = 7.1e-3;                                       % ohm per winding                      [R_cm]
AcIn.L_dm  = 102.7e-6;   AcIn.R_dm = 17.3e-3;              % H, ohm, choke L2 at the current crest (module 1.1)
AcIn.f_n   = 3*SimCtrl.f_sw;                               % Hz, first harmonic above 150 kHz
AcIn.I_n   = 0.1267;                                       % A RMS, third harmonic of the PFC ripple (module 1.1)
w = 2*pi*AcIn.f_n;   par = @(a, b) a*b/(a + b);   Zc = @(C) 1/(1j*w*C);
Z2 = par(Zc(AcIn.C_x2), 100);                              % C_X2 beside the test network, 2 x 50 ohm
ZL = 1j*w*(AcIn.L_dm + AcIn.L_lk);
Z1 = par(Zc(AcIn.C_x1), AcIn.R_xd + Zc(AcIn.C_xd));        % C_X1 beside the damping branch
AcIn.V_noise = AcIn.I_n*abs(Z1*Z2/(Z1 + ZL + Z2))/2;       % V RMS at one 50 ohm input
AcIn.dBuV    = 20*log10(AcIn.V_noise/1e-6);                % dBuV with the filter
AcIn.dBuV_0  = 20*log10(50*AcIn.I_n/1e-6);                 % dBuV without it
AcIn.dBuV_lim = 66 - 10*log10(AcIn.f_n/150e3)/log10(500e3/150e3);   % CISPR 32 class B, quasi-peak
AcIn.A_dm    = AcIn.dBuV_0 - AcIn.dBuV;                    % dB, differential-mode attenuation
Lc = AcIn.L_cm*(1 + AcIn.k_cm)/2 + AcIn.L_dm/4;            % both windings side by side; L2 sits in one line only
ZcmY = Zc(2*AcIn.C_y);
AcIn.A_cm    = -20*log10(abs(ZcmY/(ZcmY + 1j*w*Lc + 25))); % dB, common-mode attenuation into 25 ohm
AcIn.f_res   = 1/(2*pi*sqrt((AcIn.L_dm + AcIn.L_lk)*(AcIn.C_x1 + Boost.C_in)));   % Hz, filter choke with the capacitors on its bridge side
clear w par Zc Z1 Z2 ZL Lc ZcmY

% ---------------------------------------------------------------- 5.5 [N5] sensing and zero crossing
AcIn.V_fs    = 450;                                        % V, plus and minus, full scale        (choice)
AcIn.V_adc   = 1.65;                                       % V, half of the 3.3 V converter range
AcIn.K_div   = AcIn.V_adc/AcIn.V_fs;                       % V/V, divider and isolated amplifier
AcIn.LSB     = 2*AcIn.V_adc/4096;                                 % V, 12-bit converter
AcIn.tau_f   = 3.3e3*10e-9;                                % s, 3.3 kohm and 10 nF                (choice)
AcIn.V_zc    = 5;                                          % V, hysteresis of the zero-crossing detector (choice)
AcIn.t_zc_85  = asin(AcIn.V_zc/AcIn.V_pk_min)/(2*pi*Specs.f_line) + AcIn.tau_f;   % s, delay at 85 V
AcIn.t_zc_265 = asin(AcIn.V_zc/AcIn.V_pk_max)/(2*pi*Specs.f_line) + AcIn.tau_f;   % s, delay at 265 V
AcIn.Ts_rms  = 10*SimCtrl.Ts_ctrl;                         % s, RMS sample time                   [N_outer]
AcIn.N_rms   = round(1/(2*Specs.f_line)/AcIn.Ts_rms);      % samples in one half cycle

% ---------------------------------------------------------------- 5.6 [N6] lockout, brownout, dropout
AcIn.V_on    = 82;                                         % V RMS, start allowed above this      (choice)
AcIn.V_hi    = 275;    AcIn.V_hi_ok = 270;                 % V RMS, too high / good again         [Vac_high_trip]
AcIn.V_live  = 50;                                         % V, a live mains is above this at least once in t_lost (choice)
AcIn.t_lost  = 10e-3;                                      % s, mains missing                     [t_ac_lost]
AcIn.t_nozc  = 20e-3;                                      % s, no zero crossing: plug pulled     (choice)
AcIn.t_good  = 0.200;                                      % s, mains good before the start       [t_ac_good]
AcIn.t_pfc   = 20e-3;                                      % s, relay closed before the PFC runs  (choice)
AcIn.t_gap   = 2*asin(AcIn.V_live/AcIn.V_pk_min)/(2*pi*Specs.f_line);   % s, normal time below V_live at 85 V
AcIn.t_hold  = Boost.C*(Specs.Vout_bus^2 - 350^2)/(2*Specs.P_bus);      % s, bus reaches 350 V

% ---------------------------------------------------------------- downstream stub: bridge, averaged PFC, 400 V bus
Down.eta     = Specs.P_bus/(AcIn.P_in - 21.0 - 6.0);       % PFC stage without bridge and filter loss (module 1.1)
Down.C_bus   = Boost.C;   Down.ESR = Boost.ESR;   Down.C_in = Boost.C_in;
Down.P_load  = Specs.P_bus;                                % W
Down.V_ld_on = 385;   Down.V_ld_off = 350;                 % V, the load starts and stops         [V400_on, V400_off]
Down.V_bus0  = 0;                                          % V, bus at t = 0
Down.Vf_D6   = 1.0;   Down.R_D6 = 0.02;                    % V, ohm, charging path                (assumed)
Down.C_par   = 100e-12;                                    % F, primary ground to earth           (assumed)
Down.ESR_in  = 0.05;  Down.R_par = 1;                      % ohm, series resistance of C_IN and C_par (assumed)
Down.V_rms_lo = 40;   Down.V_rms_hi = 400;                 % V, limits of the divider in the averaged PFC
Down.V_bus_lo = 50;   Down.V_bus_hi = 1e4;                 % V, no division by zero while the bus is empty
Down.tau_s   = 10e-6;                                      % s, filter of the two voltage sensors
Down.I_dm    = 0;     Down.I_cm = 0;                       % A peak, noise sources for the filter test
SimCtrl.Ts_sim = SimCtrl.Ts_ctrl/4;                        % s, solver step for 50 Hz runs
SimCtrl.T_stop = 0.7;                                      % s
