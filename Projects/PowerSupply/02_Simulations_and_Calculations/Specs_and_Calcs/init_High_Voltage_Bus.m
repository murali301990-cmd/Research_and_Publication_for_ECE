%% init_High_Voltage_Bus.m
% Topic 4, High-Voltage DC Bus. Calculates every value that the model T04_High_Voltage_Bus.slx uses.
% Struct Bus = parts of topic 4. AcIn, Grid = topic 1, Fe = topic 2, Pfc = topic 3 (upstream), Down = stand-ins for topics 5, 6 and 9 (downstream).
% Names in brackets are symbols of HBPS_Parameter_Register.csv. "choice" = chosen here, "assumed" = typical value, no part chosen yet.
% "TDK" = data sheet of the capacitor B43547A5827M0, "TI" = data sheet SBAS786C of the isolated amplifier AMC1311B.
init_PFC_Stage

% ---------------------------------------------------------------- 5.1 [N1] bus capacitor: ripple and hold-up
P = Specs.P_bus;   Vo = Specs.Vout_bus;   w1 = 2*pi*Specs.f_line;                   % W, V, rad/s
Bus.C      = Boost.C;   Bus.ESR = Boost.ESR;                                        % F, ohm (300 Hz, 60 C)                [C400, ESR_hot]
Bus.V_R    = 450;   Bus.V_S = 1.10*Bus.V_R;                                         % V, rated and surge voltage           (TDK)
Bus.tol    = 0.20;  Bus.old = 0.20;                                                 % tolerance when new, loss of capacitance at the end of life   (TDK)
Bus.dV_100 = P/(w1*Bus.C*Vo);                                                       % V, ripple at 100 Hz, peak to peak
Bus.dV_esr = Pfc.i_top*Bus.ESR;                                                     % V, step at the series resistance when D5 takes over the choke current
Bus.E      = 0.5*Bus.C*Vo^2;                                                        % J, stored energy
Bus.t_hold = Bus.C*(Vo^2 - Down.V_ld_off^2)/(2*P);                                  % s, from 400 V to 350 V at full load
Bus.C_10   = 2*P*AcIn.t_lost/(Vo^2 - Down.V_ld_off^2);                              % F, capacitance for a hold-up time of 10 ms
Bus.C_new  = Bus.C*(1 - Bus.tol);   Bus.C_end = Bus.C_new*(1 - Bus.old);            % F, smallest when new, smallest at the end of life
Bus.t_new  = Bus.t_hold*Bus.C_new/Bus.C;   Bus.t_end = Bus.t_hold*Bus.C_end/Bus.C;  % s, hold-up time with these values
Bus.V_340  = sqrt(Vo^2 - 2*P*AcIn.t_lost/Bus.C_end);                                % V, the converters would have to run down to this voltage for 10 ms

% ---------------------------------------------------------------- 5.2 [N2] heat and life of the capacitor
Bus.k_300  = 0.54;   Bus.k_hf = 0.32;                                               % ESR at 300 Hz and above 10 kHz, divided by the ESR at 100 Hz, 60 C   (TDK, read from the curve)
Bus.ESR_lf = Bus.ESR/Bus.k_300;   Bus.ESR_hf = Bus.k_hf*Bus.ESR_lf;                 % ohm, at 100 Hz and at the switching frequencies
Bus.f_llc  = 120e3;                                                                 % Hz, LLC converter near its resonance (choice, inside 100 to 250 kHz)
Bus.I_lf   = P/(sqrt(2)*Vo);                                                        % A RMS, 100 Hz part
Bus.I_pfc  = sqrt(Pfc.I_D^2 - (P/Vo)^2 - Bus.I_lf^2);                               % A RMS, 65 kHz part from D5
Bus.I_llc  = P/Vo*sqrt(pi^2/4 - 1);                                                 % A RMS, 120 kHz part of a half bridge: half sine waves
Bus.I_hf   = hypot(Bus.I_pfc, Bus.I_llc);   Bus.I_C = hypot(Bus.I_lf, Bus.I_hf);    % A RMS
Bus.P_C    = Bus.ESR_lf*Bus.I_lf^2 + Bus.ESR_hf*Bus.I_hf^2;                         % W, heat in the capacitor
Bus.I_eq   = sqrt(Bus.P_C/Bus.ESR_lf);                                              % A RMS, the 100 Hz current with the same heat
Bus.d = 0.035;   Bus.l = 0.080;                                                     % m, size of the can                   (TDK)
Bus.A      = pi*Bus.d*Bus.l + pi/4*Bus.d^2;   Bus.h = 10;                           % m2, W/(m2 K), side and top, still air (assumed)
Bus.R_th   = 1/(Bus.h*Bus.A);                                                       % K/W, can to air
Bus.T_air  = 50;                                                                    % C, air inside the case               [T_air]
Bus.I_R    = 4.23;   Bus.L_0 = 8000;   Bus.T_R = 105;                               % A RMS at 100 Hz, h, C: rated point   (TDK)
Bus.T_0    = Bus.T_R + Bus.R_th*Bus.ESR_lf*Bus.I_R^2;                               % C, hot spot at the rated point
Bus.T_C    = Bus.T_air + Bus.R_th*Bus.P_C;                                          % C, hot spot here
Bus.k_L    = log(2)/10;                                                             % 1/K, the life doubles for every 10 K less (rule of thumb)
Bus.L_C    = Bus.L_0*exp(Bus.k_L*(Bus.T_0 - Bus.T_C));                              % h
Bus.L_max  = 15*8760;                                                               % h, nobody should promise more than about 15 years (choice)
Bus.L_70   = Bus.L_0*exp(Bus.k_L*(Bus.T_0 - Bus.T_C - 20));                         % h, the same with 70 C air
Bus.t_m    = 0.01;   Bus.T_min = 1e-6;                                              % s, the meter starts here; no division by zero (choice)

% ---------------------------------------------------------------- 5.6 [N6] input filters of further converters (before 5.3, because 5.3 needs their capacitance)
Down.P_A   = 300;   Down.P_B = 200;                                                 % W, converter A (topic 6) and B (topic 9)     (choice)
Bus.L_f    = 1.0e-3;   Bus.R_f = 0.30;                                              % H, ohm, filter choke                         (choice, assumed)
Bus.C_f    = 1.0e-6;   Bus.ESR_f = 0.01;                                            % F, ohm, film capacitor                       (choice, assumed)
Bus.f_f    = 1/(2*pi*sqrt(Bus.L_f*Bus.C_f));   Bus.Z_f = sqrt(Bus.L_f/Bus.C_f);     % Hz, ohm, resonance and characteristic impedance
Bus.R_nA   = Vo^2/Down.P_A;   Bus.R_nB = Vo^2/Down.P_B;                             % ohm, size of the negative input resistance
Bus.Z_pk0  = Bus.L_f/(Bus.C_f*(Bus.R_f + Bus.ESR_f));                               % ohm, peak of the filter without damping
Bus.P_un   = Bus.R_f*Bus.C_f*Vo^2/Bus.L_f;                                          % W, above this power the undamped filter oscillates
Bus.s_un   = 0.5*(Down.P_A/(Bus.C_f*Vo^2) - (Bus.R_f + Bus.ESR_f)/Bus.L_f);         % 1/s, growth of this oscillation, converter A
Bus.C_d    = 4.7e-6;   Bus.n = Bus.C_d/Bus.C_f;                                     % F, damping capacitor                         (choice)
Bus.R_opt  = Bus.Z_f*sqrt((2 + Bus.n)*(4 + 3*Bus.n)/(2*Bus.n^2*(4 + Bus.n)));       % ohm, best damping resistor for this n
Bus.R_d    = 18;                                                                    % ohm, standard value                          (choice)
Bus.Z_pk   = Bus.Z_f*sqrt(2*(2 + Bus.n))/Bus.n;                                     % ohm, peak of the filter with this damping
Bus.dB_A   = 20*log10(Bus.R_nA/Bus.Z_pk);                                           % dB, distance to the converter A
Bus.A_100k = 40*log10(100e3/Bus.f_f);                                               % dB, damping of the ripple current at 100 kHz
r_d = roots([Bus.L_f*Bus.C_f*Bus.C_d*Bus.R_d, ...                            % poles with converter A; all real parts must be negative
    Bus.L_f*(Bus.C_f + Bus.C_d) + Bus.C_d*Bus.R_d*(Bus.R_f*Bus.C_f - Bus.L_f/Bus.R_nA), ...
    Bus.R_f*(Bus.C_f + Bus.C_d) - Bus.L_f/Bus.R_nA + Bus.C_d*Bus.R_d*(1 - Bus.R_f/Bus.R_nA), 1 - Bus.R_f/Bus.R_nA]);
Bus.s_damp = max(real(r_d));   Bus.f_damp = max(imag(r_d))/(2*pi);                  % 1/s, Hz, the slowest pole and its frequency
Bus.use_d  = 1;                                                                     % 1 = damping branch fitted, 0 = left out (test)
Bus.R_no   = 1e7;                                                                   % ohm, stands for the branch that is left out
Bus.f_z    = [5 15 25 35 45 170 240];                                               % Hz, test signal for the impedance of the bus (choice, no pair adds up to 100 Hz)
K_v = @(f) (Pfc.Kp_v + Pfc.Ki_v./(1j*2*pi*f)).*exp(-1j*2*pi*f*1.5*Pfc.Ts_v);        % W/V, voltage loop of topic 3: PI controller, delay ...
z1  = @(f) exp(-1j*2*pi*f*Pfc.Ts_v);   N_v = @(f) (Pfc.nb(1) + Pfc.nb(2)*z1(f) + Pfc.nb(3)*z1(f).^2)./(Pfc.na(1) + Pfc.na(2)*z1(f) + Pfc.na(3)*z1(f).^2);      % ... and notch
Bus.eta    = 0.98;                                                                  % efficiency between the mains and the bus at 230 V (topic 3)
Z_b = @(f) 1./(1j*2*pi*f*Bus.C + Bus.eta*K_v(f).*N_v(f)/Vo);                        % ohm, impedance of the bus with the voltage loop
Bus.Z_b    = abs(Z_b(Bus.f_z));                                                     % ohm, at the test frequencies
ff = logspace(0, 3, 3001);   [Bus.Z_max, k] = max(abs(Z_b(ff)));   Bus.f_max = ff(k);      % ohm, Hz, highest value
Bus.R_n    = Vo^2/P;   Bus.dB_b = 20*log10(Bus.R_n/Bus.Z_max);                      % ohm, dB, all converters together, distance

% ---------------------------------------------------------------- 5.3 [N3] pre-charge and soft start
Bus.V_on   = Down.V_ld_on;   Bus.V_off = Down.V_ld_off;                             % V, converters may start above, must stop below [V400_on, V400_off]
Bus.V_set  = 399;                                                                   % V, and the set point of topic 3 must have arrived (choice)
Bus.C_out  = 2*(Bus.C_f + Bus.C_d);                                                 % F, capacitors behind the second rail
Bus.R_pre  = 220;                                                                   % ohm, pre-charge resistor of this rail        (choice)
Bus.tau_pre = Bus.R_pre*Bus.C_out;                                                  % s
Bus.I_pre  = Vo/Bus.R_pre;   Bus.E_pre = 0.5*Bus.C_out*Vo^2;                        % A, J, first current, heat for each start
Bus.dV_pre = 10;   Bus.t_10 = Bus.tau_pre*log(Vo/Bus.dV_pre);                       % V, s, rail counts as charged below this difference, after this time (choice)
Bus.t_pre  = 0.020;                                                                 % s, K2 closes not before this time            (choice)
Bus.V_left = Vo*exp(-Bus.t_pre/Bus.tau_pre);                                        % V, difference that is left for K2
Bus.t_fail = 0.050;                                                                 % s, not charged by now: short circuit         (choice)
Bus.E_fail = Vo^2/Bus.R_pre*Bus.t_fail;                                             % J, heat in R_PRE with a short circuit
Bus.t_run  = 0.010;                                                                 % s, from K2 to the start of the converters, contacts have settled (choice)
Bus.R_K    = 5e-3;   Bus.G_K = 1e-9;                                                % ohm, S, closed and open contact              (assumed)
Bus.R_short = 1e9;                                                                  % ohm, load on the second rail; 0.1 = short circuit (test)
q  = roots([Bus.L_f*Bus.C_f*Bus.C_d*Bus.R_d, Bus.L_f*(Bus.C_f + Bus.C_d) + Bus.C_d*Bus.R_d*Bus.R_f*Bus.C_f, Bus.R_f*(Bus.C_f + Bus.C_d) + Bus.C_d*Bus.R_d, 1]);
tt = linspace(0, 1.5e-3, 15001);   y = ones(size(tt));                              % K2 closed without pre-charge: exact step response of one filter
for j = 1:3, m = q;  m(j) = [];   y = y + (1 + q(j)*Bus.C_d*Bus.R_d)/(Bus.L_f*Bus.C_f*Bus.C_d*Bus.R_d*q(j)*prod(q(j) - m))*exp(q(j)*tt); end
Bus.V_hard = Vo*max(real(y));                                                       % V, highest voltage at the converters
Bus.on_0   = 0;   Bus.V_out0 = 0;                                                   % state of the logic and voltage of the rail at t = 0

% ---------------------------------------------------------------- 5.4 [N4] measuring the bus voltage
Bus.R_H    = 3*665e3;   Bus.R_Lo = 8.06e3;   Bus.C_F = 1e-9;                        % ohm, ohm, F, divider and its filter          (choice, E96)
Bus.k_div  = Bus.R_Lo/(Bus.R_H + Bus.R_Lo);                                         % V/V
Bus.V_fs   = 2.0/Bus.k_div;                                                         % V, bus voltage at the end of the 2 V range   (TI)
Bus.V_tap  = Vo*Bus.k_div;                                                          % V, tap at 400 V
Bus.P_div  = Vo^2/(Bus.R_H + Bus.R_Lo);                                             % W, heat in the divider
Bus.tau_F  = Bus.C_F*Bus.R_H*Bus.R_Lo/(Bus.R_H + Bus.R_Lo);                         % s
Bus.tau_iso = 1.6e-6;                                                               % s, delay of the isolated amplifier           (TI, typical)
Bus.K_a    = 1.5;   Bus.tau_a = AcIn.tau_f;                                         % V/V, s, amplifier and filter before the converter (choice)
Bus.V_ref  = 3.3;   Bus.LSB = Bus.V_ref/4096;                                       % V, 12-bit converter
Bus.LSB_V  = Bus.LSB/(Bus.K_a*Bus.k_div);                                           % V of the bus for one step
Bus.code   = round(Bus.V_tap*Bus.K_a/Bus.LSB);                                      % code at 400 V
Bus.K_back = 1/(Bus.K_a*Bus.k_div);                                                 % V/V, scale in the program
Bus.t_sum  = Bus.tau_F + Bus.tau_iso + Bus.tau_a;                                   % s, sum of all lags
Bus.err    = [0.2 0.2 0.093 0.16 0.025 0.04 0.2 0.2];                               % percent of 400 V: divider 0.1 %; amplifier gain, offset, both drifts over 40 K, linearity; second amplifier; reference (TI, largest; the others assumed)
Bus.e_max  = sum(Bus.err)/100*Vo;   Bus.e_rss = norm(Bus.err)/100*Vo;               % V, all errors in one direction; usual sum
Bus.k_err  = 1;                                                                     % test: real divider ratio by nominal ratio

% ---------------------------------------------------------------- 5.5 [N5] overvoltage trip and safe discharge
Bus.V_ovp  = Specs.V_ovp;   Bus.V_cmp = Bus.V_ovp*Bus.k_div;                        % V, trip level at the bus and at the tap      [V400_ovp]
Bus.t_trip = Pfc.t_trip;                                                            % s, comparator, logic, isolator, driver       [t_trip_max]
Bus.P_reg  = 500;                                                                   % W, a braking motor feeds this back           (choice, test)
Bus.S_reg  = Bus.P_reg/(Bus.C*Bus.V_ovp);                                           % V/s, slope of the bus at 430 V
Bus.t_430  = (Bus.C + Bus.C_out)*(Bus.V_ovp^2 - Vo^2)/(2*Bus.P_reg);                % s, from 400 V to 430 V
Bus.t_ovp  = Bus.tau_F + Bus.t_trip;                                                % s, from 430 V to the trip signal
Bus.dV_ovp = Bus.S_reg*Bus.t_ovp;                                                   % V, the bus rises this much in the meantime
Bus.dV_26  = Specs.I_trip/Bus.C*Bus.t_ovp;                                          % V, the same with the highest choke current
Bus.R_bl   = 2*33e3;                                                                % ohm, bleeder, always connected               (choice)
Bus.P_bl   = Vo^2/Bus.R_bl;                                                         % W
Bus.R_all  = 1/(1/Bus.R_bl + 1/(Bus.R_H + Bus.R_Lo));                               % ohm, bleeder and divider
Bus.t_bl   = Bus.R_all*Bus.C*log(Vo/60);                                            % s, 400 V to 60 V without the active discharge
Bus.I_leak = 0.3e-6*(Bus.C*1e6*Bus.V_R)^0.7 + 4e-6;                                 % A, largest leakage current                   (TDK)
Bus.R_dis  = 1e3;                                                                   % ohm, active discharge                        (choice)
Bus.P_dis  = Vo^2/Bus.R_dis;                                                        % W, for a moment
Bus.t_60   = Bus.C/(1/Bus.R_dis + 1/Bus.R_all)*log(Vo/60);                          % s, 400 V to 60 V with it
Bus.t_60s  = Bus.C/(1/Bus.R_dis + 1/Bus.R_all)*log(Bus.V_off/60);                   % s, 350 V to 60 V
Bus.t_wait = 0.3;   Bus.t_dis = 3;                                                  % s, mains missing before it starts, longest time (choice)
Bus.V_gate = Pfc.V_gate;   Bus.V_th = Pfc.V_th;   Bus.R_Q = 2;   Bus.G_Q = 1e-7;    % V, V, ohm, S, MOSFET Q_DIS                   (choice, assumed)
Bus.use_dis = 1;                                                                    % 1 = active discharge fitted, 0 = bleeder only (test)

% ---------------------------------------------------------------- downstream stand-ins: topic 5 (LLC converter), topic 6 (converter A), topic 9 (converter B)
Down.P_t  = [0 1e3];   Down.P_w  = (P - Down.P_A - Down.P_B)*[1 1];                 % s, W, power of the LLC converter; the sum stays at 1041.7 W
Down.P_tA = [0 1e3];   Down.P_wA = Down.P_A*[1 1];                                  % s, W, converter A
Down.P_tB = [0 1e3];   Down.P_wB = Down.P_B*[1 1];                                  % s, W, converter B; negative = feeds back
Down.I_z  = 0;                                                                      % A, test signal for the impedance of the bus, 0 = off
clear P Vo w1 K_v z1 N_v Z_b ff k q r_d tt y j m

[SimCtrl, Pfc, Bus] = bus_steps(SimCtrl, Pfc, Bus);                                 % everything that depends on the solver step
