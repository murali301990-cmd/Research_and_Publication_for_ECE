function P = aux184_params()
%AUX184_PARAMS Parameters of circuit 184, supercapacitor backup (lab 180).
P.C_vec       = [44 55 48 52];  % cell capacitances [F]
P.ESR_cell    = 0.012;          % series resistance per cell [Ohm] (the HTML lab uses 0.010)
P.V_init_cell = 1.10;           % initial voltage per cell [V]
P.V_sc_max    = 10.8;           % stack float voltage [V]
P.V_uv        = 5.0;            % backup converter cut-off [V]
P.V_cell_max  = 2.7;            % cell rating [V]
P.I_chg       = 2.0;            % charge current limit [A]
P.K_chg       = 50;             % charger voltage-loop gain [A/V]
P.P_load_W    = 144;            % constant-power load during the outage [W]
P.eta         = 0.92;           % backup converter efficiency
P.I_bal       = 0.5;            % balancer current limit [A]
P.K_bal       = 20;             % balancer gain [A/V]
P.t_fail      = 45;             % input lost [s]
P.t_stop      = 55;             % end of simulation [s]
P.tau_i       = 1e-3;           % current-loop lag [s], also breaks the algebraic loop
end
