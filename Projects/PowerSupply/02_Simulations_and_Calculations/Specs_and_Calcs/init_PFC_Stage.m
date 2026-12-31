%% init_PFC_Stage.m
% Topic 3, PFC Stage. Calculates every value that the model T03_PFC_Stage.slx uses.
% Struct Pfc = parts and control of topic 3. AcIn, Grid = topic 1, Fe = topic 2 (upstream), Down = stand-in for topics 4 and 5 (downstream).
% Names in brackets are symbols of HBPS_Parameter_Register.csv. "choice" = chosen here, "assumed" = typical value, no part chosen yet.
init_AC_DC_Front_End

% ---------------------------------------------------------------- which power stage runs
Pfc.mode   = 1;                         % 1 boost, continuous current; 2 critical conduction; 3 two phases; 4 totem pole; 5 boost, averaged (long runs)
Pfc.R_link = 1e-4;   Pfc.G_link = 1e-9; % ohm, S, link J1 of the averaged stage (assumed)
Pfc.V_gate = 12;     Pfc.V_th = 6;      % V, gate driver supply [V_drv], switching level of the MOSFET blocks (choice)
Pfc.G_off  = 1e-7;                      % S, blocking MOSFET                         (assumed)
Pfc.V_bd   = 0.8;    Pfc.R_bd = 0.02;   % V, ohm, body diode                         (assumed)

% ---------------------------------------------------------------- 5.1 [N1] boost stage in continuous conduction
Vo = Specs.Vout_bus;   fs = SimCtrl.f_sw;   Pfc.V_o = Vo;
th = ((1:2000) - 0.5)/2000*pi;                                 % one half cycle in 2000 parts
Pfc.i_tab  = linspace(0, 60, 121);                             % A, current points of the choke table
L_of       = @(i) Boost.AL*Boost.N^2*0.01./(0.01 + Boost.mu_b*(Boost.N*abs(i)/Boost.le/79.577).^Boost.mu_c);      % H, inductance falls with the current
Pfc.L_tab  = L_of(Pfc.i_tab);
Pfc.phi_tab = cumtrapz(Pfc.i_tab, Pfc.L_tab)/Boost.N;          % Wb, flux of one turn
Pfc.N_1    = Boost.N;                                          % turns                                     [N_pfc]
Pfc.L_0    = L_of(0);   Pfc.L_pk = L_of(AcIn.I_pk);   Pfc.L_trip = L_of(Specs.I_trip);                  % H, without current, at the crest, at the trip
Pfc.R_L1   = 1.724e-8*(1 + 0.00393*80)*Boost.N*0.0894/(pi/4*0.0018^2);     % ohm, 4.29 m of 1.8 mm wire at 100 C      [d_wire, MLT_pfc]
Pfc.D_pk   = 1 - AcIn.V_pk_min/Vo;                             % duty cycle at the crest of 85 V
Pfc.dI_pk  = AcIn.V_pk_min*Pfc.D_pk/(Pfc.L_pk*fs);             % A, ripple of the choke current at the crest
Pfc.dI_max = Vo/4/(Pfc.L_0*fs);                                % A, largest ripple of all (duty cycle 0.5)
Pfc.i_top  = AcIn.I_pk + Pfc.dI_pk/2;                          % A, highest choke current at full load
Pfc.V_f = Boost.Vf_D;   Pfc.R_f = Boost.Rf_D;                  % V, ohm, SiC diode                         [V_f_sic, R_f_sic]
Pfc.R_on = 0.040*(1 + (2.265 - 1)*(100 - 25)/125);             % ohm, MOSFET at 100 C                      [Rds_25, Rds_ratio]
Pfc.Vf_D6 = Down.Vf_D6;   Pfc.R_D6 = Down.R_D6;                % V, ohm, bypass diode                      (assumed)
v = AcIn.V_pk_min*sin(th);   i = AcIn.I_pk*sin(th);   D = 1 - v/Vo;   L = L_of(i);   dI = v.*D./(L*fs);
P_c = AcIn.V_pk_min^2*Pfc.D_pk/(4*Pfc.L_0*fs);                 % W, below this power the current touches zero at the crest of 85 V
Pfc.P_crit = P_c;
Pfc.P_dcm  = P_c/2;                                            % W, power of the test with pauses in the current         (choice)

% ---------------------------------------------------------------- 5.2 [N2] choke, MOSFET and diode: currents, heat, flux
Pfc.I_L  = sqrt(mean(i.^2 + dI.^2/12));   Pfc.I_Lav = mean(i);                      % A
Pfc.I_Q  = sqrt(mean(D.*(i.^2 + dI.^2/12)));                                        % A RMS, MOSFET
Pfc.I_D  = sqrt(mean((1 - D).*(i.^2 + dI.^2/12)));   Pfc.I_Dav = mean((1 - D).*i);  % A, boost diode
Pfc.t_r = 44e-9*5.5/(12 - 5);   Pfc.t_f = 44e-9*3.0/5;                              % s, current and voltage cross each other       [Q_sw, R_g, V_drv, V_plateau]
Pfc.k_sw = 0.5*Vo*(Pfc.t_r + Pfc.t_f)*fs;                                           % W per A, switching loss of the MOSFET
Pfc.P_cap = (12.6e-6 + 34e-9*Vo - 5.2e-6)*fs;                                       % W, output capacitances                        [E_oss, Q_c_sic, E_c_sic]
Pfc.P_Qc = Pfc.R_on*Pfc.I_Q^2;   Pfc.P_Qs = Pfc.k_sw*Pfc.I_Lav;   Pfc.P_Q = Pfc.P_Qc + Pfc.P_Qs + Pfc.P_cap;                      % W, MOSFET
Pfc.P_D  = Pfc.V_f*Pfc.I_Dav + Pfc.R_f*Pfc.I_D^2;                                   % W, diode
Pfc.P_Cu = Pfc.R_L1*Pfc.I_L^2;                                                      % W, copper of the choke
Pfc.T_hs = 80;   Pfc.R_thQ = 0.55 + 0.5;   Pfc.R_thD = 1.38 + 0.5;                  % C, K/W, junction to heatsink with its pad     [T_hs, R_pad]
Pfc.T_Q  = Pfc.T_hs + Pfc.R_thQ*Pfc.P_Q;   Pfc.T_D = Pfc.T_hs + Pfc.R_thD*Pfc.P_D;  % C
Ae = 360e-6;   Pfc.B_pk = interp1(Pfc.i_tab, Pfc.phi_tab, Pfc.i_top)/Ae;   Pfc.B_trip = interp1(Pfc.i_tab, Pfc.phi_tab, Specs.I_trip)/Ae;     % T, core [Ae_pfc]
Pfc.B_tab = Pfc.phi_tab/Ae;                                                         % T, flux density for the same current points
Pfc.T_min = 1e-6;                                                                   % s, no division by zero before the meter starts
Pfc.J    = AcIn.I_rms/(pi/4*1.8^2);                                                 % A/mm2
Pfc.t_m  = 0.02;                                                                    % s, the meter starts here (choice, a whole number of half cycles before the end)
Pfc.V_avg = Pfc.V_f*Pfc.I_Dav/Pfc.I_Lav;                                            % V, and
Pfc.R_avg = (Pfc.R_on*Pfc.I_Q^2 + Pfc.R_f*Pfc.I_D^2)/Pfc.I_L^2;                     % ohm: one part with the conduction loss of Q1 and D5 together, for mode 5

% ---------------------------------------------------------------- 5.3 [N3] critical conduction
Pfc.P_3  = 250;                                                                     % W, power of this comparison      (choice, one small stage)
Pfc.L_3  = 150e-6;   Pfc.R_L3 = 0.03;                                               % H, ohm                           (choice, assumed)
Pfc.t_on3 = 2*Pfc.L_3*Pfc.P_3/Specs.Vac_min^2;                                      % s, the same on-time over the whole half cycle
Pfc.i_pk3 = 2*sqrt(2)*Pfc.P_3/Specs.Vac_min;                                        % A, twice the crest of the mains current
Pfc.f_3lo = (1 - AcIn.V_pk_min/Vo)/Pfc.t_on3;   Pfc.f_3hi = 1/Pfc.t_on3;            % Hz, at the crest and near zero
Pfc.K_3  = 2*Pfc.L_3;                                                               % H, on-time = K_3*g
Pfc.I_z  = 0.05;                                                                    % A, zero current detected         (choice)

% ---------------------------------------------------------------- 5.4 [N4] two interleaved phases
Pfc.L_4  = 2*Pfc.L_pk;   Pfc.R_4A = Pfc.R_L1;   Pfc.R_4B = 1.2*Pfc.R_L1;            % H, ohm, each phase; B is 20 percent worse on purpose
Pfc.dI_4 = AcIn.V_pk_min*Pfc.D_pk/(Pfc.L_4*fs);                                     % A, ripple of one phase at the crest of 85 V
Pfc.K_c  = (2*Pfc.D_pk - 1)/Pfc.D_pk;                                               % ripple of the sum by ripple of one phase, for D above 0.5
Pfc.dI_4s = Pfc.K_c*Pfc.dI_4;                                                       % A, ripple of the sum
Pfc.f_bal = 300;   Pfc.K_bal = 2*pi*Pfc.f_bal*Pfc.L_4/Vo/2;                         % Hz, 1/A, balance of the two phases    (choice)

% ---------------------------------------------------------------- 5.5 [N5] totem pole, no bridge
Pfc.R_hf = 0.040*1.4;                                                               % ohm, fast SiC or GaN switch, hot (assumed)
Pfc.R_lf = 0.020*1.45;                                                              % ohm, slow MOSFET, hot            (assumed)
Pfc.L_5  = Pfc.L_pk;                                                                % H, the same choke as L1 at the crest, constant
Pfc.V_z5 = 5;                                                                       % V, all gates off around the zero crossing (choice)
Pfc.t_dead = 150e-9;                                                                % s, dead time                     (choice)
Pfc.P_cond1 = Fe.P_br + Pfc.P_Qc + Pfc.P_D;                                         % W, conduction loss with the bridge
Pfc.P_cond5 = (Pfc.R_hf + Pfc.R_lf)*Pfc.I_L^2;                                      % W, always one fast and one slow switch

% ---------------------------------------------------------------- 5.6 [N6] current loop
Pfc.f_ci = 3000;                                                                    % Hz, crossover                    (choice, was 4000 in the register)
Ts = SimCtrl.Ts_ctrl;   Pfc.T_d = 1.5*Ts;                                           % s, one step to calculate, half a step to hold
Pfc.Kp_i = 2*pi*Pfc.f_ci*Pfc.L_pk/Vo/sqrt(1 + 0.1^2);                               % 1/A
Pfc.Ki_i = Pfc.Kp_i*2*pi*Pfc.f_ci/10;                                               % 1/(A s), corner of the PI at a tenth of the crossover
Pfc.PM_i = 90 - 360*Pfc.f_ci*Pfc.T_d - atand(0.1);                                  % degrees
Pfc.f_180 = fzero(@(f) 90 - 360*f*Pfc.T_d - atand(Pfc.f_ci/10/f), [2e3 2e4]);       % Hz, phase is -180 degrees
Ti = @(f) Pfc.Kp_i*sqrt(1 + (Pfc.f_ci/10./f).^2)*Vo./(2*pi*f*Pfc.L_pk);
Pfc.GM_i = -20*log10(Ti(Pfc.f_180));                                                % dB
Pfc.PM_4k = 90 - 360*4000*Pfc.T_d - atand(0.1);   Pfc.GM_4k = 20*log10(fzero(@(f) 90 - 360*f*Pfc.T_d - atand(400/f), [2e3 2e4])/4000);      % the same with the old crossover
Pfc.A_p = 0;   Pfc.f_p = [500 1000 2000 3000 4500 7000 10500 15000];                % test signal of the loop measurement: size (0 = off) and frequencies in Hz
Pfc.d_int = 0.3;   Pfc.d_max = 0.97;                                                % limits of the integrator and of the duty cycle (choice)
Pfc.V_lo  = 50;    Pfc.V_hi = 1e4;                                                  % V, no division by zero

% ---------------------------------------------------------------- 5.7 [N7] voltage loop and mains feedforward
Pfc.Ts_v = 10*Ts;                                                                   % s, every tenth controller step        [N_outer]
Pfc.Kp_v = Ctrl.Kp;   Pfc.Ki_v = Ctrl.Ki;                                           % W/V, W/(V s)                          [Kp_v400, Ki_v400]
Pfc.CV   = Boost.C*Vo;                                                              % W s/V, power that lifts the bus by 1 V per second
Gv = @(f) abs(Pfc.Kp_v + Pfc.Ki_v./(1j*2*pi*f))./(2*pi*f*Pfc.CV);
Pfc.f_cv = fzero(@(f) Gv(f) - 1, [2 60]);                                           % Hz, crossover
w0 = 2*pi*2*Specs.f_line*Pfc.Ts_v;   al = sin(w0)/2;                                % notch at 100 Hz with Q = 1
Pfc.nb = [1 -2*cos(w0) 1]/(1 + al);   Pfc.na = [1 -2*cos(w0)/(1 + al) (1 - al)/(1 + al)];
Pfc.a_n = atand((Pfc.f_cv/100)/(1 - (Pfc.f_cv/100)^2));                             % degrees, phase lag of the notch at the crossover
Pfc.PM_v = atand(2*pi*Pfc.f_cv*Pfc.Kp_v/Pfc.Ki_v) - Pfc.a_n - 360*Pfc.f_cv*1.5*Pfc.Ts_v;      % degrees
Pfc.dV_100 = Specs.P_bus/(2*pi*Specs.f_line*Boost.C*Vo);                            % V, ripple of the bus, peak to peak
Pfc.P_100  = Pfc.Kp_v*Pfc.dV_100/2;                                                 % W, ripple in the power command without the notch
Pfc.THD_100 = 100*Pfc.P_100/AcIn.P_in/2;                                            % percent, third harmonic that this would make
Pfc.P_0  = 0;                                                                       % W, start value of the integrator
Pfc.use_ff = 1;   Pfc.V_fix = 230;                                                   % 1 = divide by the square of the measured RMS value, 0 = by the square of V_fix (V)
Pfc.V_rlo = 40;   Pfc.V_rhi = 400;                                                  % V, limits of this division             (choice)
Pfc.t_ramp = 0.100;                                                                 % s, soft start from 120 V to 400 V     (choice, was 0.060 in the register)
Pfc.S_ref  = (Vo - AcIn.V_pk_min)/Pfc.t_ramp;                                       % V/s, slope of the set point
Pfc.P_ramp = Boost.C*Vo*Pfc.S_ref;                                                  % W, power into the capacitor at the end of the ramp
Pfc.P_ramp60 = Boost.C*Vo*(Vo - AcIn.V_pk_min)/0.060;                               % W, the same with 0.060 s: above the limit of 1200 W
Pfc.dP    = 0.9*Specs.P_bus;                                                        % W, load step of the test, 10 to 100 percent
zz = Pfc.Kp_v/(2*sqrt(Pfc.Ki_v*Pfc.CV));   wn = sqrt(Pfc.Ki_v/Pfc.CV);              % the loop as a second-order system
tt = linspace(0, 0.2, 20001);   s1 = wn*(zz + sqrt(zz^2 - 1));   s2 = wn*(zz - sqrt(zz^2 - 1));
Pfc.dV_step = max(real(Pfc.dP/Pfc.CV*(exp(-s2*tt) - exp(-s1*tt))/(s1 - s2)));       % V, dip of the bus after this step

% ---------------------------------------------------------------- 5.8 [N8] start-up and protection
Pfc.I_trip = Specs.I_trip;   Pfc.I_ok = 0.9*Specs.I_trip;                           % A, comparator                          [I_pfc_trip]
Pfc.V_ovp  = Specs.V_ovp;                                                           % V, latched                             [V400_ovp]
Pfc.V_soft = 415;   Pfc.V_soft_ok = 405;                                            % V, stop switching, run again; no latch (choice)
Pfc.t_trip = 500e-9;                                                                % s, comparator, logic, gate driver      [t_trip_max]
Pfc.t_stuck = 1e3;                                                                  % s, from here on the PWM of Q1 is stuck at 1  (test only)
Pfc.t_430  = Boost.C*(Specs.V_ovp^2 - Vo^2)/(2*Specs.P_bus);                        % s, load lost at full power: time until 430 V without the soft stop
Pfc.dI_over = AcIn.V_pk_max*Pfc.t_trip/Pfc.L_trip;                                  % A, rise of the current during the delay, 265 V
Pfc.t_up   = Boost.C*(Specs.Vout_bus^2 - AcIn.V_pk_min^2)/(2*AcIn.P_lim*Down.eta);             % s, shortest charge from 120 V to 400 V, at the power limit
clear th v i D L dI P_c Ae Ts Ti Gv w0 al zz wn tt s1 s2 fs Vo L_of

% ---------------------------------------------------------------- downstream stand-in: bus capacitor and LLC converter
Down.P_t = [0 1e3];                                                                 % s, the power of the LLC converter may change during a run ...
Down.P_w = Specs.P_bus*[1 1];                                                       % W, ... along this table
SimCtrl.N_sim  = 200;   if Pfc.mode == 5, SimCtrl.N_sim = 2; end                    % solver steps per switching cycle; the averaged stage needs only 2
[SimCtrl, Pfc] = pfc_steps(SimCtrl, Pfc);                                           % solver step, triangles of the PWM, delays in solver steps
SimCtrl.T_stop = 0.03;   if Pfc.mode == 5, SimCtrl.T_stop = 0.5; end                % s
