%% startup_init.m
% Loads the structs that every model in this project uses. The project runs it when it opens.
% Names in brackets are the symbols in HBPS_Parameter_Register.csv.

% Targets, the same as docs/00_System_Specs.md
Specs.Vac_min  = 85;        % V RMS   [Vac_min]
Specs.Vac_max  = 265;       % V RMS   [Vac_max]
Specs.f_line   = 50;        % Hz
Specs.Vout_bus = 400;       % V       [V400_nom]
Specs.Vout_tol = 5;         % V       [V400_tol]
Specs.P_LLC    = 1000;      % W       [P_LLC]
Specs.eta_LLC  = 0.96;      % -       [eta_LLC]
Specs.P_bus    = Specs.P_LLC/Specs.eta_LLC;     % W, load of the 400 V bus
Specs.PF_min   = 0.99;      % -       [PF]
Specs.THD_max  = 5;         % %
Specs.PM_min   = 50;        % degrees
Specs.GM_min   = 10;        % dB
Specs.V_ovp    = 430;       % V       [V400_ovp]
Specs.I_trip   = 26;        % A       [I_pfc_trip]

% Simulation and controller time steps
SimCtrl.f_sw    = 65e3;                         % Hz [f_sw]
SimCtrl.Ts_ctrl = 1/SimCtrl.f_sw;               % s, one controller step per switching cycle
SimCtrl.Ts_sim  = 1/(200*SimCtrl.f_sw);         % s, 200 solver steps per switching cycle
SimCtrl.T_stop  = 0.06;                         % s, three mains cycles

% Boost PFC power stage, approved as module 1.1
Boost.N     = 48;           % turns of the choke             [N_pfc]
Boost.AL    = 189e-9;       % H per turn squared, no bias    [AL_pfc]
Boost.le    = 0.144;        % m, magnetic path length        [le_pfc]
Boost.mu_b  = 6.413e-8;     % permeability fit               [hf60_b]
Boost.mu_c  = 2.291;        % permeability fit               [hf60_c]
Boost.C     = 820e-6;       % F                              [C400]
Boost.ESR   = 0.026;        % ohm, hot                       [ESR_hot]
Boost.C_in  = 0.47e-6;      % F                              [C_in]
Boost.Rds   = 0.040*2.265;  % ohm at 150 C                   [Rds_25 x Rds_ratio]
Boost.Vf_D  = 0.98;         % V, SiC diode                   [V_f_sic]
Boost.Rf_D  = 0.045;        % ohm, SiC diode                 [R_f_sic]
Boost.Vf_br = 0.66;         % V, bridge diode                [V_f_br]
Boost.Rf_br = 0.0167;       % ohm, bridge diode              [R_f_br]

% LLC converter: targets only, not designed yet
DCDC.Vout  = 48;            % V  [V48_nom]
DCDC.Pout  = Specs.P_LLC;   % W
DCDC.f_min = 100e3;         % Hz
DCDC.f_max = 250e3;         % Hz

% Control: start values from PFC Guide 8, still to be designed for this project with /calc-stage
Ctrl.f_ci = 4000;           % Hz, current loop crossover     [f_ci_pfc]
Ctrl.Kp   = 23.5;           % W/V, voltage loop              [Kp_v400]
Ctrl.Ki   = 443;            % W/(V s), voltage loop          [Ki_v400]
