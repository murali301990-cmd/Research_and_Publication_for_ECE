function build_T05_Isolated_SMPS()
%BUILD_T05_ISOLATED_SMPS  Builds Models/T05_Isolated_SMPS.slx: stand-in for topics 1 to 3, the finished topic 4, topic 5, stand-ins for topics 6 to 9.
%   Topic 4 is copied from Models/T04_High_Voltage_Bus.slx, so topic 5 is tested behind the real 400 V bus.
%   Topics 1 to 3 are one small block: the MATLAB Home licence allows 1000 nonvirtual blocks in a model, and all five topics together need more.
%   Every value is a field of a struct from init_Isolated_SMPS.m and sits in a mask. Tools: model_kit.m. Running it again overwrites the .slx.
evalin('base', 'init_Isolated_SMPS');
M = 'T05_Isolated_SMPS';  U4 = 'T04_High_Voltage_Bus';  K = model_kit();
sub = K.sub;  msk = K.msk;  b = K.b;  port = K.port;  sig = K.sig;  net = K.net;  way = K.way;  grey = K.colour('grey');  blue = K.colour('blue');
for l = {'simulink', 'ee_lib', 'fl_lib', 'nesl_utility', U4}, load_system(l{1}); end
if bdIsLoaded(M), close_system(M, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');  new_system(M);  warning(ws);
Ts = 'Iso.Ts(Iso.mode)';  st = {'SampleTime', Ts};  fast = {'SampleTime', 'Iso.Ts_log(Iso.mode)'};  ctl = {'SampleTime', 'SimCtrl.Ts_ctrl'};  bus = {'SampleTime', 'SimCtrl.Ts_sim'};
drv = {'Gain', 'Iso.V_gate', 'OutDataTypeStr', 'double'};  fet = {'Rds', 'Iso.R_on', 'Vth', 'Iso.V_th', 'Goff', 'Iso.G_off', 'diode_Vf', 'Iso.V_bd', 'diode_Ron', 'Iso.R_bd', 'diode_Goff', 'Iso.G_off'};
link = {'R_closed', 'Iso.R_link', 'G_open', 'Iso.G_link'};  cap0 = {'vc_specify', 'on', 'vc_priority', 'High'};
q_fet = {'MOSFETs', '', '', ''; 'R_on', 'On-resistance at 100 C', 'ohm', 'Iso.R_on'; 'V_gate', 'Gate voltage', 'V', 'Iso.V_gate'; 'V_th', 'The MOSFET conducts above this gate voltage', 'V', 'Iso.V_th'; ...
    'G_off', 'Blocking MOSFET', 'S', 'Iso.G_off'; 'V_bd', 'Body diode, forward voltage', 'V', 'Iso.V_bd'; 'R_bd', 'Body diode, resistance', 'ohm', 'Iso.R_bd'};
q_link = @(k) {'Links J to the transformer', '', '', ''; 'used', '1 = this stage is used (from Iso.mode)', '-', sprintf('Iso.sel(%d, Iso.mode)', k); 'R_link', 'Closed link', 'ohm', 'Iso.R_link'; 'G_link', 'Open link', 'S', 'Iso.G_link'};
q_st = {'Ts', 'Step of the solver and of the logic', 's', Ts};  q_log = {'Ts_log', 'Step of the stored signals', 's', 'Iso.Ts_log(Iso.mode)'};  q_ctl = {'Ts_ctrl', 'Step of the controller', 's', 'SimCtrl.Ts_ctrl'};

%% ------------------------------------------------ upstream stand-in: topics 1 to 3, mains to PFC stage. Then topic 4 and the converters straight on the 400 V bus
U = sub(M, 'UP_T01_T03_PFC', [100 120 260 320], 'red');  slow = {'SampleTime', 'Pfc.Ts_v'};
port(U, 'BUS', 'Right', 860, 60);  port(U, 'PGND', 'Right', 860, 240);
b(U, 'cvs', 'V_PEAK', 200, 150, 'Orientation', 'down');  b(U, 'res', 'R_UP', 310, 60, 'R', 'Up.R_up');  b(U, 'diode', 'D_UP', 410, 60, 'Vf', 'Pfc.V_f', 'Ron', 'Pfc.R_f');  b(U, 'ccs', 'I_PFC', 520, 150);  b(U, 'vsens', 'V_UP', 640, 150, 'Orientation', 'down');  b(U, 'gnd', 'PGND_ref', 740, 290);  b(U, 'solver', 'Solver', 640, 300, 'UseLocalSolver', 'on', 'LocalSolverChoice', 'NE_BACKWARD_EULER_ADVANCER', 'LocalSolverSampleTime', 'SimCtrl.Ts_sim');
net(U, 'V_PEAK.L1', 'R_UP.L1');  net(U, 'R_UP.R1', 'D_UP.L1');  net(U, 'D_UP.R1', 'I_PFC.L1');  net(U, 'I_PFC.L1', 'V_UP.L1');  net(U, 'V_UP.L1', 'BUS');  net(U, 'V_PEAK.R2', 'I_PFC.R2');  net(U, 'I_PFC.R2', 'V_UP.R2');  net(U, 'V_UP.R2', 'PGND');  net(U, 'PGND_ref.L1', 'PGND');  net(U, 'Solver.R1', 'PGND');
b(U, 'const', 'V_pk', 60, 150, 'Value', 'Up.V_pk');  b(U, 's2p', 'S2PS_pk', 130, 150, 'Unit', 'V');  sig(U, {'V_pk/1', 'S2PS_pk/1'});  net(U, 'S2PS_pk.R1', 'V_PEAK.R1');
b(U, 'step', 'mains_good', 60, 340, 'Time', 'Up.t_ac', 'Before', '0', 'After', '1', ctl{:});  b(U, 'step', 'pfc_on', 60, 400, 'Time', 'Up.t_pfc', 'Before', '0', 'After', '1', ctl{:});  b(U, 'const', 'no_trip', 60, 460, 'Value', '0', ctl{:});  b(U, 'out', 'AC_OK', 860, 340);  b(U, 'out', 'PFC_EN', 860, 400);  b(U, 'out', 'TRIP', 860, 460);  sig(U, {'mains_good/1', 'AC_OK/1'; 'pfc_on/1', 'PFC_EN/1'; 'no_trip/1', 'TRIP/1'});
b(U, 'in', 'PFC_RUN', 40, 720);  b(U, 'zoh', 'run', 110, 720, ctl{:});  b(U, 'not', 'stopped', 190, 720);  b(U, 'const', 'slope', 190, 560, 'Value', 'Pfc.S_ref', ctl{:});  b(U, 'p2s', 'PS2S_v', 190, 640, 'Unit', 'V');  net(U, 'V_UP.R1', 'PS2S_v.L1');  b(U, 'delay', 'last_v', 270, 640, bus{:}, 'InitialCondition', 'Down.V_bus0');
b(U, 'dti', 'soft_start', 380, 580, ctl{:}, 'ExternalReset', 'level', 'InitialConditionSource', 'external', 'LimitOutput', 'on', 'UpperSaturationLimit', 'Specs.Vout_bus', 'LowerSaturationLimit', '0');  b(U, 'out', 'V_ref', 860, 560);  b(U, 'zoh', 'sample_ref', 470, 610, slow{:});  b(U, 'zoh', 'sample_vb', 470, 670, slow{:});  b(U, 'sum', 'error_v', 550, 640, 'Inputs', '+-');  b(U, 'dfilt', 'notch_100', 630, 640, 'Numerator', 'Pfc.nb', 'Denominator', 'Pfc.na', slow{:});
b(U, 'gain', 'Kp_v', 720, 620, 'Gain', 'Pfc.Kp_v');  b(U, 'dti', 'Ki_v', 720, 700, slow{:}, 'gainval', 'Pfc.Ki_v', 'ExternalReset', 'level', 'LimitOutput', 'on', 'UpperSaturationLimit', 'AcIn.P_lim', 'LowerSaturationLimit', '0', 'InitialCondition', 'Pfc.P_0');  b(U, 'sum', 'P_sum', 810, 660, 'Inputs', '++');  b(U, 'sat', 'P_limit', 880, 660, 'UpperLimit', 'AcIn.P_lim', 'LowerLimit', '0');
b(U, 'sine', 'pulsating', 810, 760, 'Amplitude', '1', 'Bias', '1', 'Frequency', '4*pi*Specs.f_line', 'Phase', '-pi/2', bus{:});  b(U, 'gain', 'eta', 960, 660, 'Gain', 'Bus.eta');  b(U, 'product', 'P_bus', 1050, 700, 'Inputs', '3');  b(U, 'sat', 'v_low', 960, 800, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_bus_lo');  b(U, 'div', 'i_pfc', 1140, 740);  b(U, 's2p', 'S2PS_ip', 1220, 740, 'Unit', 'A');  net(U, 'S2PS_ip.R1', 'I_PFC.R1');
sig(U, {'PFC_RUN/1', 'run/1'; 'run/1', 'stopped/1'; 'slope/1', 'soft_start/1'; 'stopped/1', 'soft_start/2'; 'PS2S_v/1', 'last_v/1'; 'last_v/1', 'soft_start/3'; 'soft_start/1', 'V_ref/1'; 'soft_start/1', 'sample_ref/1'; 'last_v/1', 'sample_vb/1'; 'sample_ref/1', 'error_v/1'; 'sample_vb/1', 'error_v/2'; 'error_v/1', 'notch_100/1'; 'notch_100/1', 'Kp_v/1'; 'notch_100/1', 'Ki_v/1'; 'stopped/1', 'Ki_v/2'; 'Kp_v/1', 'P_sum/1'; 'Ki_v/1', 'P_sum/2'; 'P_sum/1', 'P_limit/1'
    'P_limit/1', 'eta/1'; 'eta/1', 'P_bus/1'; 'pulsating/1', 'P_bus/2'; 'run/1', 'P_bus/3'; 'P_bus/1', 'i_pfc/1'; 'last_v/1', 'v_low/1'; 'v_low/1', 'i_pfc/2'; 'i_pfc/1', 'S2PS_ip/1'});
msk(U, 'Stand-in for topics 1 to 3: the capacitor is charged from the mains, then the PFC stage brings the bus to 400 V with the voltage loop of topic 3. Its power pulsates with 100 Hz.', { ...
    'Charging from the mains', '', '', ''
    'V_pk_', 'Peak of the mains behind the bridge', 'V', 'Up.V_pk'
    'R_up', 'Average resistance of the inrush path', 'ohm', 'Up.R_up'
    'V_f', 'Diode, forward voltage', 'V', 'Pfc.V_f'
    'R_f', 'Diode, resistance', 'ohm', 'Pfc.R_f'
    'Start sequence of topics 1 and 3', '', '', ''
    't_ac', 'Mains good', 's', 'Up.t_ac'
    't_pfc', 'PFC stage may run', 's', 'Up.t_pfc'
    'S_ref', 'Slope of the set point', 'V/s', 'Pfc.S_ref'
    'V_out', 'Bus voltage', 'V', 'Specs.Vout_bus'
    'Voltage loop of topic 3', '', '', ''
    'K_p', 'Proportional gain', 'W/V', 'Pfc.Kp_v'
    'K_i', 'Integral gain', 'W/(V*s)', 'Pfc.Ki_v'
    'nb', 'Notch 100 Hz, numerator', '-', 'Pfc.nb'
    'na', 'Notch 100 Hz, denominator', '-', 'Pfc.na'
    'P_lim', 'Power limit', 'W', 'AcIn.P_lim'
    'P_0', 'Power command at t = 0', 'W', 'Pfc.P_0'
    'eta_', 'Efficiency between mains and bus', '-', 'Bus.eta'
    'f_line', 'Mains frequency', 'Hz', 'Specs.f_line'
    'Limits and steps', '', '', ''
    'V_bus0', 'Bus voltage at t = 0', 'V', 'Down.V_bus0'
    'V_bus_lo', 'Lowest bus voltage used for the division', 'V', 'Down.V_bus_lo'
    'V_bus_hi', 'Upper limit, never reached', 'V', 'Down.V_bus_hi'
    'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'
    'Ts_ctrl', 'Step of the controller', 's', 'SimCtrl.Ts_ctrl'
    'Ts_v', 'Step of the voltage loop', 's', 'Pfc.Ts_v'});
add_block([U4 '/T04_High_Voltage_Bus'], [M '/T04_High_Voltage_Bus'], 'Position', [520 110 720 490]);  add_block([U4 '/DOWN_T06_T09_Converters'], [M '/DOWN_T06_T09_Converters'], 'Position', [1040 470 1200 620]);

%% ------------------------------------------------ topic 5
T = sub(M, 'T05_Isolated_SMPS', [1040 60 1220 400], 'red');

% ---- [N0] link between the net of the 400 V bus and the faster net of topic 5
P = sub(T, 'N0_Bus_Link', [160 80 300 220], 'grey');
port(P, 'BUS', 'Left', 40, 60);  port(P, 'PGND', 'Left', 40, 240);  port(P, 'LINK', 'Right', 900, 60);  port(P, 'LGND', 'Right', 900, 240);
b(P, 'vsens', 'V_BUS5', 130, 150, 'Orientation', 'down');  b(P, 'ccs', 'I_BUS5', 250, 150, 'Orientation', 'up');  net(P, 'BUS', 'V_BUS5.L1', 'I_BUS5.R2');  net(P, 'PGND', 'V_BUS5.R2', 'I_BUS5.L1');
b(P, 'cvs', 'V_LINK5', 560, 150, 'Orientation', 'down');  b(P, 'isens', 'I_LINK5', 700, 60);  b(P, 'gnd', 'LGND_ref', 800, 290);  b(P, 'solver', 'Solver_5', 690, 300, 'UseLocalSolver', 'on', 'LocalSolverChoice', 'NE_BACKWARD_EULER_ADVANCER', 'LocalSolverSampleTime', Ts);
net(P, 'V_LINK5.L1', 'I_LINK5.L1');  net(P, 'I_LINK5.R2', 'LINK');  net(P, 'V_LINK5.R2', 'LGND');  net(P, 'LGND_ref.L1', 'LGND');  net(P, 'Solver_5.R1', 'LGND');
b(P, 'p2s', 'PS2S_vb', 130, 400, 'Unit', 'V');  net(P, 'V_BUS5.R1', 'PS2S_vb.L1');  b(P, 'delay', 'last_vb', 230, 400, bus{:}, 'InitialCondition', 'Down.V_bus0');  b(P, 's2p', 'S2PS_vb', 460, 400, 'Unit', 'V');  net(P, 'S2PS_vb.R1', 'V_LINK5.R1');  b(P, 'out', 'v_link', 900, 400);
b(P, 'p2s', 'PS2S_iL', 820, 480, 'Unit', 'A', 'Orientation', 'left');  net(P, 'I_LINK5.R1', 'PS2S_iL.L1');  b(P, 'delay', 'last_iL', 720, 480, st{:}, 'Orientation', 'left');  b(P, 'dti', 'charge', 620, 480, st{:}, 'IntegratorMethod', 'Integration: Forward Euler', 'Orientation', 'left');  b(P, 'zoh', 'sample', 530, 480, bus{:}, 'Orientation', 'left');
b(P, 'delay', 'charge_before', 440, 540, bus{:}, 'Orientation', 'left');  b(P, 'sum', 'new_charge', 340, 490, 'Inputs', '+-', 'Orientation', 'left');  b(P, 'gain', 'by_step', 240, 490, 'Gain', '1/SimCtrl.Ts_sim', 'Orientation', 'left');  b(P, 's2p', 'S2PS_iB', 150, 490, 'Unit', 'A', 'Orientation', 'left');  net(P, 'S2PS_iB.R1', 'I_BUS5.R1');
b(P, 'log', 'log_ilink', 700, 560, 'VariableName', 'i_link', fast{:});  b(P, 'log', 'log_ibus', 240, 570, 'VariableName', 'i_from_bus', bus{:});
sig(P, {'PS2S_vb/1', 'last_vb/1'; 'last_vb/1', 'S2PS_vb/1'; 'last_vb/1', 'v_link/1'; 'PS2S_iL/1', 'last_iL/1'; 'last_iL/1', 'charge/1'; 'last_iL/1', 'log_ilink/1'; 'charge/1', 'sample/1'; 'sample/1', 'new_charge/1'; 'sample/1', 'charge_before/1'; 'charge_before/1', 'new_charge/2'; 'new_charge/1', 'by_step/1'; 'by_step/1', 'S2PS_iB/1'; 'by_step/1', 'log_ibus/1'});
msk(P, '[N0] Joins two electrical nets with different solver steps. Topic 5 gets the bus voltage; the bus gets the charge that topic 5 has taken. No part of the real board: it only saves computing time.', { ...
    'Steps', '', '', ''
    'Ts_sim', 'Step of topics 1 to 4', 's', 'SimCtrl.Ts_sim'
    q_st{:}
    q_log{:}
    'Start value', '', '', ''
    'V_bus0', 'Bus voltage at t = 0', 'V', 'Down.V_bus0'});

% ---- [N1] flyback: auxiliary supply
P = sub(T, 'N1_Flyback', [160 640 300 780], 'orange');
port(P, 'LINK', 'Left', 40, 60);  port(P, 'LGND', 'Left', 40, 420);
b(P, 'ind', 'L_LA', 330, 60, 'l', 'Iso.L_la', 'r', 'Iso.R_link');  b(P, 'ind', 'L_A', 440, 150, 'l', 'Iso.L_a', 'r', 'Iso.R_link', 'Orientation', 'down');  b(P, 'xfmr', 'T_A', 560, 150, 'n', 'Iso.n_a');
b(P, 'res', 'R_CL', 130, 130, 'R', 'Iso.R_cl', 'Orientation', 'down');  b(P, 'cap', 'C_CL', 220, 130, 'c', 'Iso.C_cl', 'r', 'Iso.R_link', cap0{:}, 'vc', 'Iso.v_cl0', 'Orientation', 'up');  b(P, 'diode', 'D_CL', 330, 240, 'Vf', 'Iso.V_bd', 'Ron', 'Iso.R_bd', 'Goff', 'Iso.G_off', 'Orientation', 'left');
b(P, 'fet', 'Q_A', 440, 290, 'Rds', 'Iso.R_qa', fet{3:end});  b(P, 'isens', 'I_QA', 440, 365, 'Orientation', 'down');  b(P, 'vsens', 'V_QA', 560, 330, 'Orientation', 'down');
b(P, 'diode', 'D_A', 680, 250, 'Vf', 'Iso.V_fa', 'Ron', 'Iso.R_fa', 'Goff', 'Iso.G_off');  b(P, 'isens', 'I_DA', 770, 250);  b(P, 'cap', 'C_A', 860, 340, 'c', 'Iso.C_a', 'r', 'Iso.ESR_a', cap0{:}, 'vc', 'Iso.v_a0', 'Orientation', 'down');  b(P, 'res', 'R_A', 950, 340, 'R', 'Iso.R_a', 'Orientation', 'down');  b(P, 'vsens', 'V_12', 1050, 340, 'Orientation', 'down');  b(P, 'ccs', 'I_AVA', 1150, 340);  b(P, 'gnd', 'AGND', 860, 430);
b(P, 'ccs', 'I_AVL', 50, 240, 'Orientation', 'up');
net(P, 'LINK', 'L_LA.L1');  net(P, 'LINK', 'R_CL.L1');  net(P, 'LINK', 'C_CL.R1');  net(P, 'LINK', 'I_AVL.R2');  net(P, 'L_LA.R1', 'L_A.L1', 'T_A.L1');  net(P, 'L_A.R1', 'T_A.L2');  net(P, 'L_A.R1', 'Q_A.R1');  net(P, 'Q_A.R1', 'D_CL.L1');  net(P, 'Q_A.R1', 'V_QA.L1');  net(P, 'D_CL.R1', 'C_CL.L1');  net(P, 'D_CL.R1', 'R_CL.R1');
net(P, 'Q_A.R2', 'I_QA.L1');  net(P, 'LGND', 'I_QA.R2');  net(P, 'I_QA.R2', 'V_QA.R2');  net(P, 'LGND', 'I_AVL.L1');
net(P, 'T_A.R2', 'D_A.L1');  net(P, 'D_A.R1', 'I_DA.L1');  net(P, 'I_DA.R2', 'C_A.L1');  net(P, 'I_DA.R2', 'R_A.L1');  net(P, 'I_DA.R2', 'V_12.L1');  net(P, 'I_DA.R2', 'I_AVA.L1');  net(P, 'T_A.R1', 'R_A.R1');  net(P, 'C_A.R1', 'R_A.R1');  net(P, 'R_A.R1', 'V_12.R2');  net(P, 'V_12.R2', 'I_AVA.R2');  net(P, 'C_A.R1', 'AGND.L1');
b(P, 'in', 'v_link', 40, 560);  b(P, 'relay', 'above_100V', 130, 560, 'OnSwitchValue', 'Iso.V_a_lo', 'OffSwitchValue', 'Iso.V_a_off');  b(P, 'pulse', 'clock_65k', 130, 640, 'PulseType', 'Sample based', 'Period', 'Iso.n_cyc(Iso.mode)', 'PulseWidth', 'round(Iso.D_a*Iso.n_cyc(Iso.mode))', st{:});  b(P, 'const', 'switched', 130, 710, 'Value', 'Iso.sw(Iso.mode)', 'BackgroundColor', grey);
b(P, 'and3', 'window', 250, 640);  b(P, 'and2', 'tripped', 440, 700);  b(P, 'or2', 'trip_or_stay', 350, 720);  b(P, 'delay', 'last_trip', 440, 770, st{:}, 'Orientation', 'left');  b(P, 'not', 'not_yet', 520, 700);  b(P, 'and2', 'gate_QA', 600, 650);  b(P, 'gain', 'Gate_Driver_A', 690, 650, drv{:});  b(P, 's2p', 'S2PS_gA', 780, 650, 'Unit', 'V');  net(P, 'S2PS_gA.R1', 'Q_A.L1');
b(P, 'p2s', 'PS2S_iQ', 120, 820, 'Unit', 'A');  net(P, 'I_QA.R1', 'PS2S_iQ.L1');  b(P, 'delay', 'last_iQ', 200, 820, st{:});  b(P, 'gt', 'peak', 290, 810);
sig(P, {'v_link/1', 'above_100V/1'; 'above_100V/1', 'window/1'; 'clock_65k/1', 'window/2'; 'switched/1', 'window/3'; 'window/1', 'tripped/1'; 'trip_or_stay/1', 'tripped/2'; 'tripped/1', 'last_trip/1'; 'last_trip/1', 'trip_or_stay/2'; 'tripped/1', 'not_yet/1'; 'window/1', 'gate_QA/1'; 'not_yet/1', 'gate_QA/2'; 'gate_QA/1', 'Gate_Driver_A/1'; 'Gate_Driver_A/1', 'S2PS_gA/1'; 'PS2S_iQ/1', 'last_iQ/1'; 'last_iQ/1', 'peak/1'; 'peak/1', 'trip_or_stay/1'});
b(P, 'p2s', 'PS2S_v12', 1180, 480, 'Unit', 'V', 'Orientation', 'left');  net(P, 'V_12.R1', 'PS2S_v12.L1');  b(P, 'delay', 'last_v12', 1180, 560, st{:}, 'InitialCondition', 'Iso.v_a0');  b(P, 'gain', 'divider', 1180, 640, 'Gain', 'Iso.k_a', 'Orientation', 'left');  b(P, 'const', 'V_TL431', 1180, 700, 'Value', 'Iso.V_tl', 'Orientation', 'left');  b(P, 'sum', 'error', 1090, 660, 'Inputs', '-+', 'Orientation', 'left');
b(P, 'gain', 'K_pa', 1010, 620, 'Gain', 'Iso.K_pa', 'Orientation', 'left');  b(P, 'dti', 'K_ia', 1010, 720, st{:}, 'gainval', 'Iso.K_ia', 'LimitOutput', 'on', 'UpperSaturationLimit', 'Iso.I_alim/Iso.K_opt', 'LowerSaturationLimit', '0', 'InitialCondition', 'Iso.u_a0', 'Orientation', 'left');  b(P, 'sum', 'TL431', 930, 680, 'Inputs', '++', 'Orientation', 'left');  b(P, 'dfilt', 'opto', 830, 760, 'Numerator', 'Iso.a_opt(Iso.mode)', 'Denominator', '[1 Iso.a_opt(Iso.mode)-1]', 'InitialStates', 'Iso.u_a0/Iso.a_opt(Iso.mode)', st{:}, 'Orientation', 'left');
b(P, 'gain', 'to_current', 730, 760, 'Gain', 'Iso.K_opt', 'Orientation', 'left');  b(P, 'min', 'smaller', 640, 780, 'Orientation', 'left');  b(P, 'sat', 'i_cmd', 560, 850, 'UpperLimit', 'Iso.I_alim', 'LowerLimit', '0', 'Orientation', 'left');  b(P, 'const', 'slope', 640, 940, 'Value', 'Iso.S_a');  b(P, 'dti', 'soft_start', 740, 880, st{:}, 'ExternalReset', 'level', 'LimitOutput', 'on', 'UpperSaturationLimit', 'Iso.I_alim', 'LowerSaturationLimit', '0', 'InitialCondition', 'Iso.on_0*Iso.I_alim');  b(P, 'not', 'off', 640, 1000);
sig(P, {'PS2S_v12/1', 'last_v12/1'; 'last_v12/1', 'divider/1'; 'divider/1', 'error/1'; 'V_TL431/1', 'error/2'; 'error/1', 'K_pa/1'; 'error/1', 'K_ia/1'; 'K_pa/1', 'TL431/1'; 'K_ia/1', 'TL431/2'; 'TL431/1', 'opto/1'; 'opto/1', 'to_current/1'; 'to_current/1', 'smaller/1'; 'slope/1', 'soft_start/1'; 'above_100V/1', 'off/1'; 'off/1', 'soft_start/2'; 'soft_start/1', 'smaller/2'; 'smaller/1', 'i_cmd/1'; 'i_cmd/1', 'peak/2'});
b(P, 'product', 'square', 200, 930);  b(P, 'gain', 'half_L_f', 290, 930, 'Gain', '0.5*Iso.L_a*Iso.f_a*(1 - Iso.sw(Iso.mode))');  b(P, 'sat', 'v_link_low', 130, 1010, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_bus_lo');  b(P, 'div', 'i_in', 390, 1031);  b(P, 's2p', 'S2PS_iAL', 480, 1060, 'Unit', 'A', 'Orientation', 'left');  net(P, 'S2PS_iAL.R1', 'I_AVL.R1');
b(P, 'sat', 'v12_low', 1090, 940, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', '1');  b(P, 'gain', 'eta', 1090, 1000, 'Gain', 'Iso.eta_a');  b(P, 'div', 'i_out', 1190, 970);  b(P, 's2p', 'S2PS_iAA', 1250, 900, 'Unit', 'A', 'Orientation', 'up');  net(P, 'S2PS_iAA.R1', 'I_AVA.R1');  b(P, 'relay', 'aux_good', 1260, 600, 'OnSwitchValue', 'Iso.V_aon', 'OffSwitchValue', 'Iso.V_aoff');  b(P, 'out', 'AUX_OK', 1350, 600);
sig(P, {'i_cmd/1', 'square/1'; 'i_cmd/1', 'square/2'; 'square/1', 'half_L_f/1'; 'half_L_f/1', 'i_in/1'; 'v_link/1', 'v_link_low/1'; 'v_link_low/1', 'i_in/2'; 'i_in/1', 'S2PS_iAL/1'; 'half_L_f/1', 'eta/1'; 'last_v12/1', 'v12_low/1'; 'eta/1', 'i_out/1'; 'v12_low/1', 'i_out/2'; 'i_out/1', 'S2PS_iAA/1'; 'last_v12/1', 'aux_good/1'; 'aux_good/1', 'AUX_OK/1'});
b(P, 'p2s', 'PS2S_vQ', 680, 480, 'Unit', 'V');  net(P, 'V_QA.R1', 'PS2S_vQ.L1');  b(P, 'p2s', 'PS2S_iD', 860, 520, 'Unit', 'A');  net(P, 'I_DA.R1', 'PS2S_iD.L1');
for q = {'vQA', 765, 480, 'PS2S_vQ', 'v_QA'; 'iDA', 960, 520, 'PS2S_iD', 'i_DA'; 'iQA', 269, 747, 'last_iQ', 'i_QA'; 'v12', 1300, 540, 'last_v12', 'v_12'; 'icmd', 470, 900, 'i_cmd', 'i_cmd'; 'gA', 765, 600, 'gate_QA', 'g_QA'}', b(P, 'log', ['log_' q{1}], q{2}, q{3}, 'VariableName', q{5}, fast{:});  sig(P, {[q{4} '/1'], ['log_' q{1} '/1']}); end
msk(P, '[N1] Flyback converter. It makes 12 V, 24 W for controller, drivers and fans from the bus, before the main stage runs. The voltage comes back through a TL431 and an optocoupler.', { ...
    'Transformer', '', '', ''
    'L_a', 'Primary inductance', 'H', 'Iso.L_a'
    'L_la_', 'Leakage inductance', 'H', 'Iso.L_la'
    'n_a', 'Turns ratio, primary to secondary', '-', 'Iso.n_a'
    'Switch and clamp', '', '', ''
    'R_qa', 'Q_A, on-resistance at 100 C', 'ohm', 'Iso.R_qa'
    'R_cl_', 'Clamp resistor R_CL', 'ohm', 'Iso.R_cl'
    'C_cl_', 'Clamp capacitor C_CL', 'F', 'Iso.C_cl'
    'V_gate', 'Gate voltage', 'V', 'Iso.V_gate'
    'V_th', 'The MOSFET conducts above this gate voltage', 'V', 'Iso.V_th'
    'G_off', 'Blocking MOSFET and diodes', 'S', 'Iso.G_off'
    'V_bd', 'Body diode and clamp diode, forward voltage', 'V', 'Iso.V_bd'
    'R_bd', 'Body diode and clamp diode, resistance', 'ohm', 'Iso.R_bd'
    'R_link', 'Smallest series resistance', 'ohm', 'Iso.R_link'
    'Output', '', '', ''
    'V_fa', 'Output diode, forward voltage', 'V', 'Iso.V_fa'
    'R_fa', 'Output diode, resistance', 'ohm', 'Iso.R_fa'
    'C_a_', 'Output capacitor', 'F', 'Iso.C_a'
    'ESR_a', 'Its series resistance', 'ohm', 'Iso.ESR_a'
    'R_a_', 'Load', 'ohm', 'Iso.R_a'
    'V_aon', 'AUX_OK goes on above', 'V', 'Iso.V_aon'
    'V_aoff', 'AUX_OK goes off below', 'V', 'Iso.V_aoff'
    'Current control', '', '', ''
    'V_a_lo', 'Starts above this bus voltage', 'V', 'Iso.V_a_lo'
    'V_a_off', 'Stops below this bus voltage', 'V', 'Iso.V_a_off'
    'D_a', 'Largest duty cycle', '-', 'Iso.D_a'
    'I_alim', 'Current limit', 'A', 'Iso.I_alim'
    'S_a', 'Soft start: slope of the current limit', 'A/s', 'Iso.S_a'
    'n_cyc', 'Solver steps in one cycle of 65 kHz', '-', 'Iso.n_cyc(Iso.mode)'
    'Voltage loop', '', '', ''
    'k_a', 'Divider at the output', 'V/V', 'Iso.k_a'
    'V_tl', 'Reference of the TL431', 'V', 'Iso.V_tl'
    'K_pa_', 'P gain around the TL431', 'V/V', 'Iso.K_pa'
    'K_ia_', 'I gain around the TL431', '1/s', 'Iso.K_ia'
    'a_opt', 'Optocoupler: share taken over in one step', '-', 'Iso.a_opt(Iso.mode)'
    'K_opt', 'From the LED resistor to the current command', 'A/V', 'Iso.K_opt'
    'Averaged stage, only in mode 6', '', '', ''
    'sw', '1 = switched, 0 = averaged', '-', 'Iso.sw(Iso.mode)'
    'f_a', 'Switching frequency', 'Hz', 'Iso.f_a'
    'eta_a', 'Efficiency', '-', 'Iso.eta_a'
    'V_bus_lo', 'Lowest bus voltage used for the division', 'V', 'Down.V_bus_lo'
    'V_bus_hi', 'Upper limit, never reached', 'V', 'Down.V_bus_hi'
    'Start values and steps', '', '', ''
    'v_cl0', 'Clamp capacitor at t = 0', 'V', 'Iso.v_cl0'
    'v_a0', 'Output capacitor at t = 0', 'V', 'Iso.v_a0'
    'u_a0', 'Voltage loop at t = 0', 'V', 'Iso.u_a0'
    'on_0', '1 = already running at t = 0', '-', 'Iso.on_0'
    q_st{:}
    q_log{:}});

% ---- [N2] two-switch forward
P = sub(T, 'N2_Two_Switch_Forward', [600 80 740 230], 'orange');
port(P, 'LINK', 'Left', 40, 50);  port(P, 'LGND', 'Left', 40, 390);  port(P, 'P1', 'Right', 700, 150);  port(P, 'P2', 'Right', 700, 290);
b(P, 'fet', 'Q_F1', 240, 100, fet{:});  b(P, 'diode', 'D_F1', 240, 330, 'Vf', 'Iso.V_bd', 'Ron', 'Iso.R_bd', 'Goff', 'Iso.G_off', 'Orientation', 'up');  b(P, 'diode', 'D_F2', 400, 100, 'Vf', 'Iso.V_bd', 'Ron', 'Iso.R_bd', 'Goff', 'Iso.G_off', 'Orientation', 'up');  b(P, 'fet', 'Q_F2', 400, 340, fet{:});  b(P, 'spst', 'J_F1', 560, 140, link{:});  b(P, 'spst', 'J_F2', 560, 280, link{:});
net(P, 'LINK', 'Q_F1.R1');  net(P, 'Q_F1.R1', 'D_F2.R1');  net(P, 'Q_F1.R2', 'D_F1.R1');  net(P, 'Q_F1.R2', 'J_F1.L2');  net(P, 'D_F2.L1', 'Q_F2.R1');  net(P, 'Q_F2.R1', 'J_F2.L2');  net(P, 'LGND', 'D_F1.L1');  net(P, 'D_F1.L1', 'Q_F2.R2');  net(P, 'J_F1.R1', 'P1');  net(P, 'J_F2.R1', 'P2');
b(P, 'const', 'used_2', 440, 200, 'Value', 'Iso.sel(2, Iso.mode)', 'BackgroundColor', grey);  b(P, 's2p', 'Link_Driver_2', 500, 200);  sig(P, {'used_2/1', 'Link_Driver_2/1'});  net(P, 'Link_Driver_2.R1', 'J_F1.L1');  net(P, 'Link_Driver_2.R1', 'J_F2.L1');
for q = {'theta', 480; 'u', 540; 'EN', 600}', b(P, 'in', q{1}, 40, q{2}); end
b(P, 'gt', 'on_time', 150, 510, 'Operator', '<');  b(P, 'const', 'used', 150, 660, 'Value', 'Iso.sel(2, Iso.mode)', 'BackgroundColor', grey);  b(P, 'and3', 'pulse_F', 260, 570);  b(P, 'zdelay', 'dead_time', 360, 570, 'DelayLength', 'Iso.n_dead(Iso.mode)', st{:});  b(P, 'gain', 'Gate_Driver_F', 470, 500, drv{:});  b(P, 's2p', 'S2PS_gF', 560, 500, 'Unit', 'V');  net(P, 'S2PS_gF.R1', 'Q_F1.L1');  net(P, 'S2PS_gF.R1', 'Q_F2.L1');
b(P, 'and2', 'SR_on', 470, 570);  b(P, 'or2', 'power_time', 470, 640);  b(P, 'not', 'free_time', 550, 640);  b(P, 'and2', 'FW_on', 620, 660);  b(P, 'mux', 'both', 690, 610, 'Inputs', '2');  b(P, 'conv', 'W2_01', 740, 610);  b(P, 'out', 'W2', 820, 610);
sig(P, {'theta/1', 'on_time/1'; 'u/1', 'on_time/2'; 'on_time/1', 'pulse_F/1'; 'EN/1', 'pulse_F/2'; 'used/1', 'pulse_F/3'; 'pulse_F/1', 'dead_time/1'; 'dead_time/1', 'Gate_Driver_F/1'; 'Gate_Driver_F/1', 'S2PS_gF/1'; 'dead_time/1', 'SR_on/2'; 'pulse_F/1', 'SR_on/1'; 'pulse_F/1', 'power_time/1'; 'dead_time/1', 'power_time/2'; 'power_time/1', 'free_time/1'; 'free_time/1', 'FW_on/1'; 'used/1', 'FW_on/2'; 'SR_on/1', 'both/1'; 'FW_on/1', 'both/2'; 'both/1', 'W2_01/1'; 'W2_01/1', 'W2/1'});
b(P, 'log', 'log_gF', 690, 440, 'VariableName', 'g_F', fast{:});  sig(P, {'Gate_Driver_F/1', 'log_gF/1'});
msk(P, '[N2] Two-switch forward converter, primary side. Both switches close together; when they open, D_F1 and D_F2 send the magnetising energy back to the bus and the core is reset.', [q_link(2); q_fet; { ...
    'Timing', '', '', ''
    'n_dead', 'Delay of the gate signal, in solver steps', '-', 'Iso.n_dead(Iso.mode)'
    q_st{:}
    q_log{:}}]);

% ---- [N3] half bridge and full bridge
P = sub(T, 'N3_Half_Full_Bridge', [600 260 740 410], 'orange');
port(P, 'LINK', 'Left', 40, 50);  port(P, 'LGND', 'Left', 40, 430);  port(P, 'P1', 'Right', 980, 170);  port(P, 'P2', 'Right', 980, 320);
b(P, 'cap', 'C_S1', 160, 140, 'c', 'Iso.C_sp', 'r', 'Iso.ESR_f', cap0{:}, 'vc', 'Iso.v_cr0', 'Orientation', 'down');  b(P, 'cap', 'C_S2', 160, 360, 'c', 'Iso.C_sp', 'r', 'Iso.ESR_f', cap0{:}, 'vc', 'Iso.v_cr0', 'Orientation', 'down');
b(P, 'fet', 'Q_B1', 400, 110, fet{:});  b(P, 'fet', 'Q_B2', 400, 370, fet{:});  b(P, 'fet', 'Q_B3', 660, 110, fet{:});  b(P, 'fet', 'Q_B4', 660, 370, fet{:});  b(P, 'spst', 'J_B1', 860, 160, link{:});  b(P, 'spst', 'J_B2', 860, 310, link{:});  b(P, 'spst', 'J_B3', 240, 250, link{:});
net(P, 'LINK', 'C_S1.L1');  net(P, 'C_S1.L1', 'Q_B1.R1');  net(P, 'Q_B1.R1', 'Q_B3.R1');  net(P, 'C_S1.R1', 'C_S2.L1');  net(P, 'C_S1.R1', 'J_B3.L2');  net(P, 'LGND', 'C_S2.R1');  net(P, 'C_S2.R1', 'Q_B2.R2');  net(P, 'Q_B2.R2', 'Q_B4.R2');  net(P, 'Q_B1.R2', 'Q_B2.R1');  net(P, 'Q_B1.R2', 'J_B1.L2');  net(P, 'Q_B3.R2', 'Q_B4.R1');  net(P, 'Q_B3.R2', 'J_B2.L2');  net(P, 'J_B1.R1', 'P1');  net(P, 'J_B2.R1', 'P2');  net(P, 'J_B3.R1', 'P2');
b(P, 'const', 'half', 140, 600, 'Value', 'Iso.sel(3, Iso.mode)', 'BackgroundColor', grey);  b(P, 'const', 'full', 140, 660, 'Value', 'Iso.sel(4, Iso.mode)', 'BackgroundColor', grey);  b(P, 'or2', 'used_3', 230, 620);  b(P, 'conv', 'used_01', 300, 620);  b(P, 's2p', 'Link_Driver_31', 750, 40);  b(P, 's2p', 'Link_Driver_32', 860, 214);  b(P, 's2p', 'Link_Driver_33', 120, 250);
for q = {'31', 670, 40, 'any'; '32', 790, 214, 'full'; '33', 48, 250, 'half'}', b(P, 'from', ['from_' q{1}], q{2}, q{3}, 'GotoTag', q{4}, 'ShowName', 'off');  sig(P, {['from_' q{1} '/1'], ['Link_Driver_' q{1} '/1']}); end
for q = {'any', 380, 600, 'used_01'; 'full', 230, 680, 'full'; 'half', 230, 560, 'half'}', b(P, 'goto', ['to_' q{1}], q{2}, q{3}, 'GotoTag', q{1}, 'ShowName', 'off');  sig(P, {[q{4} '/1'], ['to_' q{1} '/1']}); end
net(P, 'Link_Driver_31.R1', 'J_B1.L1');  net(P, 'Link_Driver_32.R1', 'J_B2.L1');  net(P, 'Link_Driver_33.R1', 'J_B3.L1');  sig(P, {'half/1', 'used_3/1'; 'full/1', 'used_3/2'; 'used_3/1', 'used_01/1'});
for q = {'theta', 480; 'u', 530; 'EN', 740}', b(P, 'in', q{1}, 40, q{2}); end
b(P, 'gain', 'half_u', 130, 530, 'Gain', '0.5');  b(P, 'const', 'half_cycle', 130, 800, 'Value', '0.5');  b(P, 'sum', 'later', 230, 790, 'Inputs', '+-');  b(P, 'gt', 'time_A', 460, 500, 'Operator', '<');  b(P, 'gt', 'time_B', 380, 790, 'Operator', '<');  b(P, 'cmp', 'second_half', 330, 720, 'relop', '>=', 'const', '0');
b(P, 'and3', 'pulse_A', 560, 540);  b(P, 'and4', 'pulse_B', 560, 740);  b(P, 'zdelay', 'dead_A', 650, 540, 'DelayLength', 'Iso.n_dead(Iso.mode)', st{:});  b(P, 'zdelay', 'dead_B', 650, 740, 'DelayLength', 'Iso.n_dead(Iso.mode)', st{:});
sig(P, {'u/1', 'half_u/1'; 'theta/1', 'time_A/1'; 'half_u/1', 'time_A/2'; 'theta/1', 'later/1'; 'half_cycle/1', 'later/2'; 'later/1', 'time_B/1'; 'half_u/1', 'time_B/2'; 'later/1', 'second_half/1'; 'time_A/1', 'pulse_A/1'; 'used_3/1', 'pulse_A/2'; 'EN/1', 'pulse_A/3'; 'used_3/1', 'pulse_B/1'; 'second_half/1', 'pulse_B/2'; 'time_B/1', 'pulse_B/3'; 'EN/1', 'pulse_B/4'; 'pulse_A/1', 'dead_A/1'; 'pulse_B/1', 'dead_B/1'});
b(P, 'product', 'gate_B4', 760, 580);  b(P, 'product', 'gate_B3', 760, 800);  b(P, 'conv', 'gA_01', 720, 520);  b(P, 'conv', 'gB_01', 720, 720);
for q = {'1', 850, 520, 'gA_01'; '4', 850, 580, 'gate_B4'; '2', 850, 720, 'gB_01'; '3', 850, 800, 'gate_B3'}', b(P, 'gain', ['Gate_Driver_B' q{1}], q{2}, q{3}, drv{:});  b(P, 'goto', ['to_g' q{1}], q{2} + 100, q{3}, 'GotoTag', ['g' q{1}], 'ShowName', 'off');  sig(P, {[q{4} '/1'], ['Gate_Driver_B' q{1} '/1']; ['Gate_Driver_B' q{1} '/1'], ['to_g' q{1} '/1']}); end
for q = {'1', 330, 110; '2', 330, 390; '3', 590, 110; '4', 590, 390}', b(P, 'from', ['from_g' q{1}], q{2} - 72, q{3} + 22*(q{1} == '1' | q{1} == '3') + 0, 'GotoTag', ['g' q{1}], 'ShowName', 'off');  b(P, 's2p', ['S2PS_gB' q{1}], q{2}, q{3} + 22*(q{1} == '1' | q{1} == '3'), 'Unit', 'V');  sig(P, {['from_g' q{1} '/1'], ['S2PS_gB' q{1} '/1']});  net(P, ['S2PS_gB' q{1} '.R1'], ['Q_B' q{1} '.L1']); end
sig(P, {'dead_A/1', 'gA_01/1'; 'dead_B/1', 'gB_01/1'; 'gA_01/1', 'gate_B4/1'; 'full/1', 'gate_B4/2'; 'gB_01/1', 'gate_B3/1'; 'full/1', 'gate_B3/2'});
b(P, 'or2', 'power_A', 760, 660);  b(P, 'or2', 'power_B', 760, 860);  b(P, 'not', 'free_A', 850, 860);  b(P, 'not', 'free_B', 850, 660);  b(P, 'and2', 'SR_A', 940, 850);  b(P, 'and2', 'SR_B', 940, 670);  b(P, 'mux', 'both', 1050, 760, 'Inputs', '2');  b(P, 'conv', 'W3_01', 1100, 760);  b(P, 'out', 'W3', 1170, 760);
sig(P, {'pulse_A/1', 'power_A/1'; 'dead_A/1', 'power_A/2'; 'pulse_B/1', 'power_B/1'; 'dead_B/1', 'power_B/2'; 'power_A/1', 'free_B/1'; 'power_B/1', 'free_A/1'; 'free_A/1', 'SR_A/1'; 'used_3/1', 'SR_A/2'; 'free_B/1', 'SR_B/1'; 'used_3/1', 'SR_B/2'; 'SR_A/1', 'both/1'; 'SR_B/1', 'both/2'; 'both/1', 'W3_01/1'; 'W3_01/1', 'W3/1'});
b(P, 'log', 'log_gA', 960, 480, 'VariableName', 'g_A', fast{:});  b(P, 'log', 'log_gB', 960, 752, 'VariableName', 'g_B', fast{:});  sig(P, {'Gate_Driver_B1/1', 'log_gA/1'; 'Gate_Driver_B2/1', 'log_gB/1'});
msk(P, '[N3] Half bridge and full bridge, primary side. The full bridge puts +400 V and -400 V on the transformer. The half bridge uses only one leg; its other end sits on the middle of two capacitors, so the transformer gets +200 V and -200 V.', [ ...
    {'Links J to the transformer', '', '', ''; 'half_', '1 = half bridge is used (from Iso.mode)', '-', 'Iso.sel(3, Iso.mode)'; 'full_', '1 = full bridge is used (from Iso.mode)', '-', 'Iso.sel(4, Iso.mode)'; 'R_link', 'Closed link', 'ohm', 'Iso.R_link'; 'G_link', 'Open link', 'S', 'Iso.G_link'
     'Split capacitors', '', '', ''; 'C_sp', 'Each capacitor', 'F', 'Iso.C_sp'; 'ESR_f', 'Its series resistance', 'ohm', 'Iso.ESR_f'; 'v_cr0', 'Voltage at t = 0', 'V', 'Iso.v_cr0'}; q_fet; { ...
    'Timing', '', '', ''
    'n_dead', 'Dead time in solver steps', '-', 'Iso.n_dead(Iso.mode)'
    q_st{:}
    q_log{:}}]);

% ---- [N4] phase-shifted full bridge
P = sub(T, 'N4_Phase_Shift_Bridge', [600 440 740 590], 'orange');
port(P, 'LINK', 'Left', 40, 0);  port(P, 'LGND', 'Left', 40, 380);  port(P, 'P1', 'Right', 1100, 120);  port(P, 'P2', 'Right', 1100, 250);
b(P, 'fet', 'Q_C1', 200, 60, fet{:});  b(P, 'fet', 'Q_C2', 200, 320, fet{:});  b(P, 'fet', 'Q_D1', 630, 60, fet{:});  b(P, 'fet', 'Q_D2', 630, 320, fet{:});  b(P, 'cap', 'C_C', 290, 320, 'c', 'Iso.C_leg', 'r', 'Iso.R_link', cap0{:}, 'vc', 'Iso.v_cr0', 'Orientation', 'down');  b(P, 'cap', 'C_D', 720, 320, 'c', 'Iso.C_leg', 'r', 'Iso.R_link', cap0{:}, 'vc', 'Iso.v_cr0', 'Orientation', 'down');
b(P, 'vsens', 'V_C', 370, 320, 'Orientation', 'down');  b(P, 'vsens', 'V_D', 800, 320, 'Orientation', 'down');  b(P, 'ind', 'L_R4', 870, 120, 'l', 'Iso.L_r5', 'r', 'Iso.R_r');  b(P, 'spst', 'J_P1', 990, 110, link{:});  b(P, 'spst', 'J_P2', 990, 240, link{:});
net(P, 'LINK', 'Q_C1.R1');  net(P, 'Q_C1.R1', 'Q_D1.R1');  net(P, 'Q_C1.R2', 'Q_C2.R1');  net(P, 'Q_C1.R2', 'C_C.L1');  net(P, 'C_C.L1', 'V_C.L1');  net(P, 'V_C.L1', 'L_R4.L1');  net(P, 'Q_D1.R2', 'Q_D2.R1');  net(P, 'Q_D1.R2', 'C_D.L1');  net(P, 'C_D.L1', 'V_D.L1');  net(P, 'V_D.L1', 'J_P2.L2');  net(P, 'LGND', 'Q_C2.R2');  net(P, 'Q_C2.R2', 'C_C.R1');  net(P, 'C_C.R1', 'V_C.R2');  net(P, 'V_C.R2', 'Q_D2.R2');  net(P, 'Q_D2.R2', 'C_D.R1');  net(P, 'C_D.R1', 'V_D.R2');
net(P, 'L_R4.R1', 'J_P1.L2');  net(P, 'J_P1.R1', 'P1');  net(P, 'J_P2.R1', 'P2');
b(P, 'const', 'used', 160, 720, 'Value', 'Iso.sel(5, Iso.mode)', 'BackgroundColor', grey);  b(P, 'goto', 'to_on', 260, 760, 'GotoTag', 'on', 'ShowName', 'off');  b(P, 'from', 'from_on', 860, 10, 'GotoTag', 'on', 'ShowName', 'off');  b(P, 's2p', 'Link_Driver_4', 930, 10);  sig(P, {'used/1', 'to_on/1'; 'from_on/1', 'Link_Driver_4/1'});  net(P, 'Link_Driver_4.R1', 'J_P1.L1');  net(P, 'Link_Driver_4.R1', 'J_P2.L1');
for q = {'theta', 500; 'u', 610; 'EN', 670}', b(P, 'in', q{1}, 40, q{2}); end
b(P, 'gain', 'half_u', 120, 610, 'Gain', '0.5');  b(P, 'sum', 'shifted', 210, 600, 'Inputs', '+-');  b(P, 'const', 'one_cycle', 210, 660, 'Value', '1');  b(P, 'mod', 'wrap', 300, 610);  b(P, 'cmp', 'phase_C', 400, 500, 'relop', '<', 'const', '0.5');  b(P, 'cmp', 'phase_D', 400, 610, 'relop', '<', 'const', '0.5');  b(P, 'and2', 'run', 260, 700);
sig(P, {'u/1', 'half_u/1'; 'theta/1', 'phase_C/1'; 'theta/1', 'shifted/1'; 'half_u/1', 'shifted/2'; 'shifted/1', 'wrap/1'; 'one_cycle/1', 'wrap/2'; 'wrap/1', 'phase_D/1'; 'EN/1', 'run/1'; 'used/1', 'run/2'});
for q = {'C', 500, 'Q_C1', 'Q_C2', 140; 'D', 780, 'Q_D1', 'Q_D2', 560}'
    y = q{2};  c = q{1};
    b(P, 'and2', ['high_' c], 600, y);  b(P, 'not', ['low_' c '0'], 520, y + 80);  b(P, 'and2', ['low_' c], 600, y + 90);  b(P, 'zdelay', ['dead_' c '1'], 690, y, 'DelayLength', 'Iso.n_dead(Iso.mode)', st{:});  b(P, 'zdelay', ['dead_' c '2'], 690, y + 90, 'DelayLength', 'Iso.n_dead(Iso.mode)', st{:});
    b(P, 'and2', ['on_' c '1'], 790, y - 8);  b(P, 'and2', ['on_' c '2'], 790, y + 82);
    for k = '12', b(P, 'gain', ['Gate_Driver_' c k], 880, y - 8 + 90*(k == '2'), drv{:});  b(P, 'goto', ['to_g' c k], 980, y - 8 + 90*(k == '2'), 'GotoTag', ['g' c k], 'ShowName', 'off');  sig(P, {['on_' c k '/1'], ['Gate_Driver_' c k '/1']; ['Gate_Driver_' c k '/1'], ['to_g' c k '/1']}); end
    sig(P, {['phase_' c '/1'], ['high_' c '/1']; 'run/1', ['high_' c '/2']; ['phase_' c '/1'], ['low_' c '0/1']; ['low_' c '0/1'], ['low_' c '/1']; 'run/1', ['low_' c '/2']; ['high_' c '/1'], ['dead_' c '1/1']; ['low_' c '/1'], ['dead_' c '2/1']; ['high_' c '/1'], ['on_' c '1/1']; ['dead_' c '1/1'], ['on_' c '1/2']; ['low_' c '/1'], ['on_' c '2/1']; ['dead_' c '2/1'], ['on_' c '2/2']});
    for k = '12', yy = 80 + 262*(k == '2');  b(P, 'from', ['from_g' c k], q{5} - 74, yy, 'GotoTag', ['g' c k], 'ShowName', 'off');  b(P, 's2p', ['S2PS_g' c k], q{5}, yy, 'Unit', 'V');  sig(P, {['from_g' c k '/1'], ['S2PS_g' c k '/1']});  net(P, ['S2PS_g' c k '.R1'], ['Q_' c k '.L1']); end
end
b(P, 'and2', 'plus_now', 1090, 520);  b(P, 'and2', 'plus_then', 1090, 580);  b(P, 'or2', 'plus', 1170, 550);  b(P, 'not', 'no_plus', 1240, 550);  b(P, 'and2', 'minus_now', 1090, 780);  b(P, 'and2', 'minus_then', 1090, 840);  b(P, 'or2', 'minus', 1170, 810);  b(P, 'not', 'no_minus', 1240, 810);  b(P, 'and2', 'SR_A', 1320, 790);  b(P, 'and2', 'SR_B', 1320, 570);  b(P, 'mux', 'both', 1400, 680, 'Inputs', '2');  b(P, 'conv', 'W4_01', 1450, 680);  b(P, 'out', 'W4', 1530, 680);
sig(P, {'high_C/1', 'plus_now/1'; 'low_D/1', 'plus_now/2'; 'dead_C1/1', 'plus_then/1'; 'dead_D2/1', 'plus_then/2'; 'plus_now/1', 'plus/1'; 'plus_then/1', 'plus/2'; 'plus/1', 'no_plus/1'; 'low_C/1', 'minus_now/1'; 'high_D/1', 'minus_now/2'; 'dead_C2/1', 'minus_then/1'; 'dead_D1/1', 'minus_then/2'; 'minus_now/1', 'minus/1'; 'minus_then/1', 'minus/2'; 'minus/1', 'no_minus/1'});
b(P, 'from', 'from_on2', 1180, 680, 'GotoTag', 'on', 'ShowName', 'off');  sig(P, {'no_minus/1', 'SR_A/1'; 'from_on2/1', 'SR_A/2'; 'no_plus/1', 'SR_B/1'; 'from_on2/1', 'SR_B/2'; 'SR_A/1', 'both/1'; 'SR_B/1', 'both/2'; 'both/1', 'W4_01/1'; 'W4_01/1', 'W4/1'});
b(P, 'p2s', 'PS2S_vC', 430, 410, 'Unit', 'V');  net(P, 'V_C.R1', 'PS2S_vC.L1');  b(P, 'p2s', 'PS2S_vD', 860, 410, 'Unit', 'V');  net(P, 'V_D.R1', 'PS2S_vD.L1');
for q = {'vC', 520, 410, 'PS2S_vC', 'v_C'; 'vD', 950, 410, 'PS2S_vD', 'v_D'; 'gC2', 1100, 460, 'Gate_Driver_C2', 'g_C2'; 'gD1', 1100, 720, 'Gate_Driver_D1', 'g_D1'; 'gD2', 1100, 900, 'Gate_Driver_D2', 'g_D2'; 'gC1', 1100, 425, 'Gate_Driver_C1', 'g_C1'}', b(P, 'log', ['log_' q{1}], q{2}, q{3}, 'VariableName', q{5}, fast{:});  sig(P, {[q{4} '/1'], ['log_' q{1} '/1']}); end
msk(P, '[N4] Phase-shifted full bridge, primary side. Every switch is on for half the cycle. The shift between the legs C and D sets the power. The energy in L_R charges the capacitance of the legs, so the switches close at 0 V.', [q_link(5); q_fet; { ...
    'Zero-voltage switching', '', '', ''
    'L_r5', 'Series choke L_R', 'H', 'Iso.L_r5'
    'R_r', 'Its resistance', 'ohm', 'Iso.R_r'
    'C_leg', 'Capacitance of a leg, two MOSFETs', 'F', 'Iso.C_leg'
    'v_cr0', 'Its voltage at t = 0', 'V', 'Iso.v_cr0'
    'Timing', '', '', ''
    'n_dead', 'Dead time in solver steps', '-', 'Iso.n_dead(Iso.mode)'
    q_st{:}
    q_log{:}}]);

% ---- [N5] LLC resonant converter, switched and averaged
P = sub(T, 'N5_LLC_Resonant', [600 634 740 814], 'orange');
port(P, 'LINK', 'Left', 40, 50);  port(P, 'LGND', 'Left', 40, 430);  port(P, 'P1', 'Right', 860, 170);  port(P, 'P2', 'Right', 860, 300);  port(P, 'OUT', 'Right', 1220, 170);  port(P, 'SGND', 'Right', 1220, 430);
b(P, 'fet', 'Q_L1', 200, 110, fet{:});  b(P, 'fet', 'Q_L2', 200, 370, fet{:});  b(P, 'cap', 'C_HB', 290, 370, 'c', 'Iso.C_leg', 'r', 'Iso.R_link', cap0{:}, 'vc', 'Iso.v_cr0', 'Orientation', 'down');  b(P, 'vsens', 'V_HB', 390, 370, 'Orientation', 'down');  b(P, 'ind', 'L_R5', 500, 170, 'l', 'Iso.L_rx', 'r', 'Iso.R_r');  b(P, 'spst', 'J_L1', 740, 160, link{:});  b(P, 'spst', 'J_L2', 740, 290, link{:});
b(P, 'cap', 'C_R', 540, 370, 'c', 'Iso.C_r', 'r', 'Iso.ESR_r', cap0{:}, 'vc', 'Iso.v_cr0', 'Orientation', 'down');  b(P, 'vsens', 'V_CR', 640, 370, 'Orientation', 'down');  b(P, 'ccs', 'I_AV5', 48, 240, 'Orientation', 'up');
net(P, 'LINK', 'Q_L1.R1');  net(P, 'LINK', 'I_AV5.R2');  net(P, 'Q_L1.R2', 'Q_L2.R1');  net(P, 'Q_L1.R2', 'C_HB.L1');  net(P, 'C_HB.L1', 'V_HB.L1');  net(P, 'V_HB.L1', 'L_R5.L1');  net(P, 'L_R5.R1', 'J_L1.L2');  net(P, 'J_L1.R1', 'P1');  net(P, 'C_R.L1', 'V_CR.L1');  net(P, 'V_CR.L1', 'J_L2.L2');  net(P, 'J_L2.R1', 'P2');  net(P, 'LGND', 'I_AV5.L1');  net(P, 'LGND', 'Q_L2.R2');  net(P, 'Q_L2.R2', 'C_HB.R1');  net(P, 'C_HB.R1', 'V_HB.R2');  net(P, 'V_HB.R2', 'C_R.R1');  net(P, 'C_R.R1', 'V_CR.R2');
b(P, 'cvs', 'E_AV', 960, 300, 'Orientation', 'down');  b(P, 'ind', 'L_E', 1010, 170, 'l', 'Iso.L_e', 'r', 'Iso.R_e');  b(P, 'isens', 'I_AVO', 1080, 170);  b(P, 'diode', 'D_AV', 1150, 170, 'Vf', 'Iso.V_fav', 'Ron', 'Iso.R_link', 'Goff', 'Iso.G_link');  net(P, 'E_AV.L1', 'L_E.L1');  net(P, 'L_E.R1', 'I_AVO.L1');  net(P, 'I_AVO.R2', 'D_AV.L1');  net(P, 'D_AV.R1', 'OUT');  net(P, 'E_AV.R2', 'SGND');
b(P, 'const', 'used', 160, 700, 'Value', 'Iso.sel(1, Iso.mode)', 'BackgroundColor', grey);  b(P, 'goto', 'to_on', 260, 740, 'GotoTag', 'on', 'ShowName', 'off');  b(P, 'from', 'from_on', 620, 60, 'GotoTag', 'on', 'ShowName', 'off');  b(P, 's2p', 'Link_Driver_5', 690, 60);  sig(P, {'used/1', 'to_on/1'; 'from_on/1', 'Link_Driver_5/1'});  net(P, 'Link_Driver_5.R1', 'J_L1.L1');  net(P, 'Link_Driver_5.R1', 'J_L2.L1');
for q = {'theta', 520; 'EN', 650; 'f_sw', 860; 'v_link', 1000}', b(P, 'in', q{1}, 40, q{2}); end
b(P, 'cmp', 'first_half', 160, 520, 'relop', '<', 'const', '0.5');  b(P, 'and2', 'run', 260, 660);  b(P, 'and2', 'high', 360, 520);  b(P, 'not', 'other_half', 270, 590);  b(P, 'and2', 'low', 360, 600);  b(P, 'zdelay', 'dead_1', 450, 520, 'DelayLength', 'Iso.n_dead(Iso.mode)', st{:});  b(P, 'zdelay', 'dead_2', 450, 600, 'DelayLength', 'Iso.n_dead(Iso.mode)', st{:});  b(P, 'and2', 'on_1', 540, 512);  b(P, 'and2', 'on_2', 540, 592);
sig(P, {'theta/1', 'first_half/1'; 'EN/1', 'run/1'; 'used/1', 'run/2'; 'first_half/1', 'high/1'; 'run/1', 'high/2'; 'first_half/1', 'other_half/1'; 'other_half/1', 'low/1'; 'run/1', 'low/2'; 'high/1', 'dead_1/1'; 'low/1', 'dead_2/1'; 'high/1', 'on_1/1'; 'dead_1/1', 'on_1/2'; 'low/1', 'on_2/1'; 'dead_2/1', 'on_2/2'});
for k = '12', y = 512 + 80*(k == '2');  b(P, 'gain', ['Gate_Driver_L' k], 630, y, drv{:});  b(P, 'goto', ['to_gL' k], 730, y, 'GotoTag', ['gL' k], 'ShowName', 'off');  yy = 130 + 262*(k == '2');  b(P, 'from', ['from_gL' k], 100, yy, 'GotoTag', ['gL' k], 'ShowName', 'off');  b(P, 's2p', ['S2PS_gL' k], 155, yy, 'Unit', 'V');  sig(P, {['on_' k '/1'], ['Gate_Driver_L' k '/1']; ['Gate_Driver_L' k '/1'], ['to_gL' k '/1']; ['from_gL' k '/1'], ['S2PS_gL' k '/1']});  net(P, ['S2PS_gL' k '.R1'], ['Q_L' k '.L1']); end
b(P, 'mux', 'both', 360, 690, 'Inputs', '2');  b(P, 'conv', 'W5_01', 440, 690);  b(P, 'out', 'W5', 540, 690);  sig(P, {'used/1', 'both/1'; 'used/1', 'both/2'; 'both/1', 'W5_01/1'; 'W5_01/1', 'W5/1'});

b(P, 'gain', 'by_f_r', 130, 860, 'Gain', '1/Iso.f_r');  b(P, 'const', 'one', 130, 920, 'Value', '1');  b(P, 'div', 'inverse', 230, 910);  b(P, 'product', 'inv_sq', 320, 960);  b(P, 'gain', 'lam_', 400, 960, 'Gain', 'Iso.lam');  b(P, 'const', 'one_lam', 400, 1010, 'Value', '1 + Iso.lam');  b(P, 'sum', 'gain_line', 490, 990, 'Inputs', '-+');  b(P, 'sum', 'slope', 320, 870, 'Inputs', '+-');
b(P, 'p2s', 'PS2S_iav', 1080, 560, 'Unit', 'A', 'Orientation', 'down');  net(P, 'I_AVO.R1', 'PS2S_iav.L1');  b(P, 'delay', 'last_iav', 1080, 640, st{:}, 'Orientation', 'left');  b(P, 'gain', 'R_x_', 1000, 700, 'Gain', 'Iso.R_x', 'Orientation', 'left');  b(P, 'sat', 'v_low', 130, 1070, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_bus_lo');
b(P, 'sat', 'above_f_r', 405, 870, 'UpperLimit', 'Iso.s_hi', 'LowerLimit', '0');  b(P, 'product', 'drop', 490, 830);  b(P, 'gain', 'by_2n', 400, 1080, 'Gain', '1/(2*Iso.n(1))');  b(P, 'sum', 'rest', 610, 870, 'Inputs', '-+');  b(P, 'div', 'E_0', 700, 890);  b(P, 'sat', 'not_neg', 790, 890, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', '0');  b(P, 'div', 'gain_M', 790, 820);
b(P, 'const', 'averaged', 790, 990, 'Value', 'Iso.sel(6, Iso.mode)', 'BackgroundColor', grey);  b(P, 'product', 'E_out', 900, 940, 'Inputs', '3', 'Position', [885 910 915 970]);  b(P, 's2p', 'S2PS_E', 1020, 940, 'Unit', 'V');  net(P, 'S2PS_E.R1', 'E_AV.R1');
b(P, 'product', 'power', 960, 1070);  b(P, 'div', 'i_bus', 1040, 1100);  b(P, 's2p', 'S2PS_iAV5', 1120, 1100, 'Unit', 'A');  net(P, 'S2PS_iAV5.R1', 'I_AV5.R1');
sig(P, {'f_sw/1', 'by_f_r/1'; 'by_f_r/1', 'slope/1'; 'one/1', 'inverse/1'; 'by_f_r/1', 'inverse/2'; 'inverse/1', 'slope/2'; 'inverse/1', 'inv_sq/1'; 'inverse/1', 'inv_sq/2'; 'inv_sq/1', 'lam_/1'; 'lam_/1', 'gain_line/1'; 'one_lam/1', 'gain_line/2'; 'PS2S_iav/1', 'last_iav/1'; 'last_iav/1', 'R_x_/1'; 'v_link/1', 'v_low/1'; 'R_x_/1', 'drop/1'; 'slope/1', 'above_f_r/1'; 'above_f_r/1', 'drop/2'; 'v_low/1', 'by_2n/1'
    'drop/1', 'rest/1'; 'by_2n/1', 'rest/2'; 'rest/1', 'E_0/1'; 'gain_line/1', 'E_0/2'; 'E_0/1', 'not_neg/1'; 'E_0/1', 'gain_M/1'; 'by_2n/1', 'gain_M/2'; 'not_neg/1', 'E_out/1'; 'averaged/1', 'E_out/2'; 'EN/1', 'E_out/3'
    'E_out/1', 'S2PS_E/1'; 'E_out/1', 'power/1'; 'last_iav/1', 'power/2'; 'power/1', 'i_bus/1'; 'v_low/1', 'i_bus/2'; 'i_bus/1', 'S2PS_iAV5/1'});
b(P, 'p2s', 'PS2S_vHB', 400, 470, 'Unit', 'V');  net(P, 'V_HB.R1', 'PS2S_vHB.L1');  b(P, 'p2s', 'PS2S_vCr', 760, 430, 'Unit', 'V');  net(P, 'V_CR.R1', 'PS2S_vCr.L1');
for q = {'vHB', 490, 460, 'PS2S_vHB', 'v_HB'; 'vCr', 850, 430, 'PS2S_vCr', 'v_Cr'; 'gL1', 740, 470, 'Gate_Driver_L1', 'g_L1'; 'gL2', 740, 640, 'Gate_Driver_L2', 'g_L2'; 'M', 990, 820, 'gain_M', 'M_llc'}', b(P, 'log', ['log_' q{1}], q{2}, q{3}, 'VariableName', q{5}, fast{:});  sig(P, {[q{4} '/1'], ['log_' q{1} '/1']}); end
msk(P, '[N5] LLC resonant converter, primary side. Two MOSFETs, each on for half the cycle, drive L_R, C_R and the transformer. The frequency sets the output voltage. Mode 6 calculates the same converter without switching, for long runs.', [q_link(1); q_fet; { ...
    'Resonant tank', '', '', ''
    'L_rx', 'Series choke L_R (the transformer brings the rest)', 'H', 'Iso.L_rx'
    'R_r', 'Its resistance', 'ohm', 'Iso.R_r'
    'C_r_', 'Resonant capacitor C_R', 'F', 'Iso.C_r'
    'ESR_r', 'Its series resistance', 'ohm', 'Iso.ESR_r'
    'C_leg', 'Capacitance of the leg, two MOSFETs', 'F', 'Iso.C_leg'
    'v_cr0', 'Voltage of C_R and of the leg at t = 0', 'V', 'Iso.v_cr0'
    'Timing', '', '', ''
    'n_dead', 'Dead time in solver steps', '-', 'Iso.n_dead(Iso.mode)'
    q_st{:}
    q_log{:}
    'Averaged stage, only in mode 6', '', '', ''
    'used_6', '1 = averaged stage is used (from Iso.mode)', '-', 'Iso.sel(6, Iso.mode)'
    'f_r', 'Resonant frequency', 'Hz', 'Iso.f_r'
    'R_x', 'Tank above the resonance: resistance at the output for x - 1/x = 1', 'ohm', 'Iso.R_x'
    's_hi', 'Largest value of x - 1/x, at 250 kHz. Below the resonance the limit is 0', '-', 'Iso.s_hi'
    'lam', 'L_r divided by L_m', '-', 'Iso.lam'
    'n_', 'Turns ratio', '-', 'Iso.n(1)'
    'L_e_', 'Inductance seen from the output', 'H', 'Iso.L_e'
    'R_e', 'All resistances, seen from the output', 'ohm', 'Iso.R_e'
    'V_fav', 'Diode at the output, forward voltage', 'V', 'Iso.V_fav'
    'V_bus_lo', 'Lowest bus voltage used for the division', 'V', 'Down.V_bus_lo'
    'V_bus_hi', 'Upper limit, never reached', 'V', 'Down.V_bus_hi'}]);

% ---- [N6] high-frequency transformer with flux, heat and temperature
P = sub(T, 'N6_HF_Transformer', [1075 180 1215 330], 'orange');
port(P, 'P1', 'Left', 40, 60);  port(P, 'P2', 'Left', 40, 330);  port(P, 'A', 'Right', 860, 70);  port(P, 'CT', 'Right', 860, 190);  port(P, 'B', 'Right', 860, 310);
b(P, 'isens', 'I_P', 120, 60);  b(P, 'ind', 'L_LK', 220, 60, 'l', 'Iso.L_lk(Iso.mode)', 'r', 'Iso.R_p(Iso.mode)');  b(P, 'ind', 'L_M', 320, 140, 'l', 'Iso.L_m(Iso.mode)', 'r', 'Iso.R_link', 'Orientation', 'down');  b(P, 'isens', 'I_M', 320, 240, 'Orientation', 'down');  b(P, 'res', 'R_C', 410, 190, 'R', 'Iso.R_c(Iso.mode)', 'Orientation', 'down');  b(P, 'vsens', 'V_M', 500, 190, 'Orientation', 'down');
b(P, 'xfmr', 'T_A', 640, 110, 'n', 'Iso.n(Iso.mode)');  b(P, 'xfmr', 'T_B', 640, 270, 'n', 'Iso.n(Iso.mode)');  b(P, 'res', 'R_SA', 760, 70, 'R', 'Iso.R_s(Iso.mode)');  b(P, 'res', 'R_SB', 760, 310, 'R', 'Iso.R_s(Iso.mode)');
net(P, 'P1', 'I_P.L1');  net(P, 'I_P.R2', 'L_LK.L1');  net(P, 'L_LK.R1', 'L_M.L1');  net(P, 'L_M.L1', 'R_C.L1');  net(P, 'R_C.L1', 'V_M.L1');  net(P, 'V_M.L1', 'T_A.L1');  net(P, 'T_A.L1', 'T_B.L1');  net(P, 'L_M.R1', 'I_M.L1');  net(P, 'P2', 'I_M.R2');  net(P, 'I_M.R2', 'R_C.R1');  net(P, 'R_C.R1', 'V_M.R2');  net(P, 'V_M.R2', 'T_B.L2');  net(P, 'T_B.L2', 'T_A.L2');
net(P, 'T_A.R2', 'R_SA.L1');  net(P, 'R_SA.R1', 'A');  net(P, 'T_A.R1', 'CT');  net(P, 'T_B.R2', 'CT');  net(P, 'T_B.R1', 'R_SB.L1');  net(P, 'R_SB.R1', 'B');
b(P, 'p2s', 'PS2S_ip', 120, 420, 'Unit', 'A');  net(P, 'I_P.R1', 'PS2S_ip.L1');  b(P, 'p2s', 'PS2S_im', 380, 340, 'Unit', 'A');  net(P, 'I_M.R1', 'PS2S_im.L1');  b(P, 'p2s', 'PS2S_vm', 560, 400, 'Unit', 'V');  net(P, 'V_M.R1', 'PS2S_vm.L1');
b(P, 'delay', 'last_ip', 200, 420, st{:});  b(P, 'delay', 'last_vm', 640, 400, st{:});  b(P, 'gain', 'to_flux', 460, 340, 'Gain', 'Iso.L_m(Iso.mode)/(Iso.N_p(Iso.mode)*Iso.A_e)');  b(P, 'out', 'i_p', 300, 380);
b(P, 'in', 'i_A', 40, 560);  b(P, 'in', 'i_B', 40, 610);  b(P, 'in', 'f_sw', 40, 800);  b(P, 'step', 'meter_on', 60, 700, 'Time', 'Iso.t_m', 'Before', '0', 'After', '1', st{:}, 'BackgroundColor', grey);
b(P, 'product', 'square_p', 200, 500, 'Inputs', '3');  b(P, 'product', 'square_A', 200, 560, 'Inputs', '3');  b(P, 'product', 'square_B', 200, 620, 'Inputs', '3');  b(P, 'abs', 'size_v', 200, 745);  b(P, 'product', 'metered_v', 280, 738);  b(P, 'dti', 'time_on', 280, 680, st{:}, 'BackgroundColor', grey);  b(P, 'sat', 'T_low', 370, 680, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Iso.Ts(Iso.mode)');
b(P, 'gain', 'R_p_', 290, 500, 'Gain', 'Iso.R_p(Iso.mode)');  b(P, 'sum', 'both_s', 290, 590, 'Inputs', '++');  b(P, 'gain', 'R_s_', 370, 590, 'Gain', 'Iso.R_s(Iso.mode)');  b(P, 'sum', 'p_cu', 450, 540, 'Inputs', '++');  b(P, 'dti', 'sum_cu', 530, 540, st{:}, 'BackgroundColor', blue);  b(P, 'div', 'P_cu', 620, 550);  b(P, 'dti', 'sum_v', 370, 738, st{:}, 'BackgroundColor', blue);  b(P, 'div', 'mean_v', 460, 730);
b(P, 'div', 'volt_sec', 540, 770);  b(P, 'gain', 'B_peak', 620, 770, 'Gain', '1/(4*Iso.N_p(Iso.mode)*Iso.A_e)');  b(P, 'const', 'beta', 620, 830, 'Value', 'Iso.be');  b(P, 'exp', 'B_beta', 710, 790, 'Operator', 'pow');  b(P, 'const', 'alpha', 460, 860, 'Value', 'Iso.al');  b(P, 'exp', 'f_alpha', 560, 850, 'Operator', 'pow');  b(P, 'product', 'both_', 790, 820);  b(P, 'gain', 'P_core', 870, 820, 'Gain', 'Iso.k_c*Iso.V_e');
b(P, 'sum', 'P_tr', 870, 640, 'Inputs', '++');  b(P, 'gain', 'rise_tr', 950, 640, 'Gain', 'Iso.R_th');  b(P, 'const', 'T_air', 950, 700, 'Value', 'Iso.T_air');  b(P, 'sum', 'T_hot5', 1030, 670, 'Inputs', '++');  b(P, 'out', 'T_transf', 1110, 670);
sig(P, {'PS2S_ip/1', 'last_ip/1'; 'last_ip/1', 'i_p/1'; 'PS2S_im/1', 'to_flux/1'; 'PS2S_vm/1', 'last_vm/1'; 'last_ip/1', 'square_p/1'; 'last_ip/1', 'square_p/2'; 'meter_on/1', 'square_p/3'; 'i_A/1', 'square_A/1'; 'i_A/1', 'square_A/2'; 'meter_on/1', 'square_A/3'; 'i_B/1', 'square_B/1'; 'i_B/1', 'square_B/2'; 'meter_on/1', 'square_B/3'; 'last_vm/1', 'size_v/1'; 'size_v/1', 'metered_v/2'; 'meter_on/1', 'metered_v/1'; 'meter_on/1', 'time_on/1'; 'time_on/1', 'T_low/1'
    'square_p/1', 'R_p_/1'; 'square_A/1', 'both_s/1'; 'square_B/1', 'both_s/2'; 'both_s/1', 'R_s_/1'; 'R_p_/1', 'p_cu/1'; 'R_s_/1', 'p_cu/2'; 'p_cu/1', 'sum_cu/1'; 'sum_cu/1', 'P_cu/1'; 'T_low/1', 'P_cu/2'; 'metered_v/1', 'sum_v/1'; 'sum_v/1', 'mean_v/1'; 'T_low/1', 'mean_v/2'; 'mean_v/1', 'volt_sec/1'; 'f_sw/1', 'volt_sec/2'; 'volt_sec/1', 'B_peak/1'; 'B_peak/1', 'B_beta/1'; 'beta/1', 'B_beta/2'; 'f_sw/1', 'f_alpha/1'; 'alpha/1', 'f_alpha/2'
    'B_beta/1', 'both_/1'; 'f_alpha/1', 'both_/2'; 'both_/1', 'P_core/1'; 'P_cu/1', 'P_tr/1'; 'P_core/1', 'P_tr/2'; 'P_tr/1', 'rise_tr/1'; 'rise_tr/1', 'T_hot5/1'; 'T_air/1', 'T_hot5/2'; 'T_hot5/1', 'T_transf/1'});
for q = {'ip', 300, 450, 'last_ip', 'i_p'; 'im', 440, 300, 'PS2S_im', 'i_m'; 'flux', 560, 340, 'to_flux', 'B_tr'; 'vm', 740, 400, 'last_vm', 'v_m'; 'Pcu', 720, 505, 'P_cu', 'P_cu'; 'Pcore', 970, 820, 'P_core', 'P_core'; 'Bpk', 720, 740, 'B_peak', 'B_peak'}', b(P, 'log', ['log_' q{1}], q{2}, q{3}, 'VariableName', q{5}, fast{:});  sig(P, {[q{4} '/1'], ['log_' q{1} '/1']}); end
msk(P, '[N6] Transformer of the main stage on one ETD49 core. Every stage has its own number of turns; Iso.mode picks them. The meter calculates copper loss, core loss and the temperature after hours.', { ...
    'Windings', '', '', ''
    'N_p', 'Primary turns', '-', 'Iso.N_p(Iso.mode)'
    'n', 'Turns ratio, primary to one secondary half', '-', 'Iso.n(Iso.mode)'
    'R_p', 'Primary winding, 100 kHz, 100 C', 'ohm', 'Iso.R_p(Iso.mode)'
    'R_s', 'Each secondary half', 'ohm', 'Iso.R_s(Iso.mode)'
    'L_lk_', 'Leakage inductance', 'H', 'Iso.L_lk(Iso.mode)'
    'Core', '', '', ''
    'L_m_', 'Magnetising inductance', 'H', 'Iso.L_m(Iso.mode)'
    'R_c', 'Core loss as a resistor', 'ohm', 'Iso.R_c(Iso.mode)'
    'A_e', 'Core area', 'm^2', 'Iso.A_e'
    'V_e', 'Core volume', 'm^3', 'Iso.V_e'
    'k_c', 'Core loss: factor', '-', 'Iso.k_c'
    'al', 'Core loss: exponent of the frequency', '-', 'Iso.al'
    'be', 'Core loss: exponent of the flux density', '-', 'Iso.be'
    'Heat', '', '', ''
    'R_th', 'Transformer to air', 'K/W', 'Iso.R_th'
    'T_air_', 'Air inside the case', 'C', 'Iso.T_air'
    't_m', 'The meter starts at', 's', 'Iso.t_m'
    'R_link', 'Smallest series resistance', 'ohm', 'Iso.R_link'
    'V_bus_hi', 'Upper limit, never reached', '-', 'Down.V_bus_hi'
    'Steps', '', '', ''
    q_st{:}
    q_log{:}});

% ---- [N7] synchronous rectifier, output choke and capacitor
P = sub(T, 'N7_Synchronous_Rectifier', [1460 180 1600 430], 'orange');
port(P, 'A', 'Left', 40, 60);  port(P, 'CT', 'Left', 40, 150);  port(P, 'B', 'Left', 40, 420);  port(P, 'AV', 'Left', 640, 30);  port(P, 'VBUS48', 'Right', 1180, 150);  port(P, 'SGND', 'Right', 1180, 350);
sr = {'Rds', 'Iso.R_sr(Iso.mode)', 'Vth', 'Iso.V_th', 'Goff', 'Iso.G_off', 'diode_Vf', 'Iso.V_bs', 'diode_Ron', 'Iso.R_bs', 'diode_Goff', 'Iso.G_off'};
b(P, 'fet', 'Q_SA', 170, 210, sr{:});  b(P, 'isens', 'I_SA', 170, 290, 'Orientation', 'up');  b(P, 'vsens', 'V_SA', 260, 250, 'Orientation', 'up');  b(P, 'spst', 'J_S1', 300, 410, link{:});  b(P, 'spst', 'J_S2', 300, 140, link{:});  b(P, 'fet', 'Q_SB', 440, 210, sr{:});  b(P, 'isens', 'I_SB', 440, 290, 'Orientation', 'up');  b(P, 'vsens', 'V_SB', 530, 250, 'Orientation', 'up');
b(P, 'ind', 'L_O', 640, 200, 'l', 'Iso.L_o(Iso.mode)', 'r', 'Iso.R_Lo');  b(P, 'spst', 'J_LO', 640, 120, link{:});  b(P, 'isens', 'I_LO', 740, 150);  b(P, 'cap', 'C_O', 830, 250, 'c', 'Iso.C_o', 'r', 'Iso.ESR_o', cap0{:}, 'vc', 'Iso.v_0', 'Orientation', 'down');  b(P, 'vsens', 'V_O5', 920, 250, 'Orientation', 'down');  b(P, 'res', 'R_PATH', 1000, 150, 'R', 'Iso.R_path');  b(P, 'isens', 'I_O5', 1090, 150);  b(P, 'gnd', 'SGND_ref', 830, 400);
net(P, 'A', 'Q_SA.R1');  net(P, 'Q_SA.R1', 'V_SA.R2');  net(P, 'Q_SA.R2', 'I_SA.R2');  net(P, 'CT', 'J_S2.L2');  net(P, 'J_S2.R1', 'Q_SB.R1');  net(P, 'B', 'J_S1.L2');  net(P, 'J_S1.R1', 'Q_SB.R1');  net(P, 'Q_SB.R1', 'V_SB.R2');  net(P, 'Q_SB.R2', 'I_SB.R2');  net(P, 'CT', 'J_LO.L2');  net(P, 'CT', 'L_O.L1');  net(P, 'J_LO.R1', 'I_LO.L1');  net(P, 'L_O.R1', 'I_LO.L1');
net(P, 'I_LO.R2', 'C_O.L1');  net(P, 'C_O.L1', 'V_O5.L1');  net(P, 'V_O5.L1', 'R_PATH.L1');  net(P, 'R_PATH.R1', 'I_O5.L1');  net(P, 'I_O5.R2', 'VBUS48');  net(P, 'AV', 'C_O.L1');  net(P, 'I_SA.L1', 'I_SB.L1');  net(P, 'I_SA.L1', 'V_SA.L1');  net(P, 'I_SB.L1', 'V_SB.L1');  net(P, 'V_SB.L1', 'C_O.R1');  net(P, 'C_O.R1', 'V_O5.R2');  net(P, 'V_O5.R2', 'SGND');  net(P, 'C_O.R1', 'SGND_ref.L1');
for q = {'1', 220, 480, 'Iso.none(Iso.mode)', 'J_S1'; '2', 275, 90, 'Iso.one_w(Iso.mode)', 'J_S2'; '3', 560, 60, 'Iso.no_L(Iso.mode)', 'J_LO'}', b(P, 'const', ['link_' q{1}], q{2}, q{3}, 'Value', q{4}, 'BackgroundColor', grey);  b(P, 's2p', ['Link_Driver_S' q{1}], q{2} + 50, q{3});  sig(P, {['link_' q{1} '/1'], ['Link_Driver_S' q{1} '/1']});  net(P, ['Link_Driver_S' q{1} '.R1'], [q{5} '.L1']); end
b(P, 'p2s', 'PS2S_vA', 130, 620, 'Unit', 'V');  net(P, 'V_SA.R1', 'PS2S_vA.L1');  b(P, 'p2s', 'PS2S_vB', 130, 670, 'Unit', 'V');  net(P, 'V_SB.R1', 'PS2S_vB.L1');  b(P, 'mux', 'v_sd', 190, 645, 'Inputs', '2');  b(P, 'delay', 'last_v', 250, 645, st{:});  b(P, 'relay', 'conducts', 340, 645, 'OnSwitchValue', 'Iso.V_son', 'OffSwitchValue', 'Iso.V_soff');
b(P, 'zdelay', 'delay_80ns', 420, 690, 'DelayLength', 'Iso.n_son(Iso.mode)', st{:});  b(P, 'and2', 'wants_on', 500, 655);  b(P, 'or2', 'on_or_held', 580, 670);  b(P, 'and3', 'gate_SR', 670, 690);  b(P, 'conv', 'gate_01', 750, 690);  b(P, 'gain', 'Gate_Driver_S', 830, 690, drv{:});  b(P, 'demux', 'split_g', 900, 690, 'Outputs', '2');  b(P, 's2p', 'S2PS_gA', 960, 670, 'Unit', 'V');  b(P, 's2p', 'S2PS_gB', 960, 710, 'Unit', 'V');  net(P, 'S2PS_gA.R1', 'Q_SA.L1');  net(P, 'S2PS_gB.R1', 'Q_SB.L1');
b(P, 'delay', 'last_g', 750, 780, st{:}, 'Orientation', 'left');  b(P, 'zdelay', 'g_375ns', 660, 830, 'DelayLength', 'Iso.n_smin(Iso.mode)', st{:}, 'Orientation', 'left');  b(P, 'not', 'was_off', 580, 830, 'Orientation', 'left');  b(P, 'and2', 'hold', 500, 790, 'Orientation', 'left');
b(P, 'not', 'is_off', 750, 900);  b(P, 'and2', 'just_off', 830, 890);  b(P, 'not', 'stays', 900, 890);  b(P, 'cmp', 'blocks', 340, 960, 'relop', '<', 'const', '-Iso.V_arm');  b(P, 'and2', 'keeps', 970, 910);  b(P, 'or2', 'armed', 1040, 950);  b(P, 'delay', 'last_arm', 1040, 1010, st{:}, 'Orientation', 'left', 'InitialCondition', '1');
for k = 2:5, b(P, 'in', sprintf('W%d', k), 40, 1040 + 40*k); end,  b(P, 'or4', 'may_conduct', 200, 1180, 'Position', [185 1100 215 1260]);  b(P, 'const', 'use_sr', 200, 1310, 'Value', 'Iso.use_sr', 'BackgroundColor', grey);  b(P, 'and2', 'allowed', 300, 1189);
sig(P, {'PS2S_vA/1', 'v_sd/1'; 'PS2S_vB/1', 'v_sd/2'; 'v_sd/1', 'last_v/1'; 'last_v/1', 'conducts/1'; 'conducts/1', 'delay_80ns/1'; 'conducts/1', 'wants_on/1'; 'delay_80ns/1', 'wants_on/2'; 'wants_on/1', 'on_or_held/1'; 'hold/1', 'on_or_held/2'; 'on_or_held/1', 'gate_SR/1'; 'last_arm/1', 'gate_SR/2'; 'allowed/1', 'gate_SR/3'; 'gate_SR/1', 'gate_01/1'; 'gate_01/1', 'Gate_Driver_S/1'; 'Gate_Driver_S/1', 'split_g/1'; 'split_g/1', 'S2PS_gA/1'; 'split_g/2', 'S2PS_gB/1'
    'gate_SR/1', 'last_g/1'; 'last_g/1', 'hold/1'; 'last_g/1', 'g_375ns/1'; 'g_375ns/1', 'was_off/1'; 'was_off/1', 'hold/2'; 'gate_SR/1', 'is_off/1'; 'last_g/1', 'just_off/1'; 'is_off/1', 'just_off/2'; 'just_off/1', 'stays/1'; 'stays/1', 'keeps/1'; 'last_arm/1', 'keeps/2'; 'last_v/1', 'blocks/1'; 'keeps/1', 'armed/1'; 'blocks/1', 'armed/2'; 'armed/1', 'last_arm/1'
    'W2/1', 'may_conduct/1'; 'W3/1', 'may_conduct/2'; 'W4/1', 'may_conduct/3'; 'W5/1', 'may_conduct/4'; 'may_conduct/1', 'allowed/1'; 'use_sr/1', 'allowed/2'});
b(P, 'p2s', 'PS2S_iA', 480, 1100, 'Unit', 'A');  net(P, 'I_SA.R1', 'PS2S_iA.L1');  b(P, 'p2s', 'PS2S_iB', 480, 1170, 'Unit', 'A');  net(P, 'I_SB.R1', 'PS2S_iB.L1');  b(P, 'delay', 'last_iA', 560, 1100, st{:});  b(P, 'delay', 'last_iB', 560, 1170, st{:});  b(P, 'out', 'i_A', 660, 1060);  b(P, 'gain', 'in_winding', 660, 1200, 'Gain', 'Iso.none(Iso.mode)', 'BackgroundColor', grey);  b(P, 'out', 'i_B', 740, 1200);  b(P, 'mux', 'i_sd', 640, 1130, 'Inputs', '2');
b(P, 'product', 'heat_now', 720, 1120, 'Inputs', '3');  b(P, 'step', 'meter_on', 640, 1260, 'Time', 'Iso.t_m', 'Before', '0', 'After', '1', st{:}, 'BackgroundColor', grey);  b(P, 'dti', 'heat_sum', 800, 1120, st{:}, 'BackgroundColor', blue);  b(P, 'dti', 'time_on', 800, 1260, st{:}, 'BackgroundColor', grey);  b(P, 'sat', 'T_low', 880, 1260, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Iso.Ts(Iso.mode)');  b(P, 'div', 'P_each', 960, 1150);
sig(P, {'PS2S_iA/1', 'last_iA/1'; 'PS2S_iB/1', 'last_iB/1'; 'last_iA/1', 'i_A/1'; 'last_iB/1', 'in_winding/1'; 'in_winding/1', 'i_B/1'; 'last_iA/1', 'i_sd/1'; 'last_iB/1', 'i_sd/2'; 'last_v/1', 'heat_now/1'; 'i_sd/1', 'heat_now/2'; 'meter_on/1', 'heat_now/3'; 'heat_now/1', 'heat_sum/1'; 'meter_on/1', 'time_on/1'; 'time_on/1', 'T_low/1'; 'heat_sum/1', 'P_each/1'; 'T_low/1', 'P_each/2'});
b(P, 'p2s', 'PS2S_vo', 1025, 420, 'Unit', 'V');  net(P, 'V_O5.R1', 'PS2S_vo.L1');  b(P, 'delay', 'last_vo', 1100, 420, st{:}, 'InitialCondition', 'Iso.v_0');  b(P, 'out', 'v_o48', 1180, 420);  b(P, 'p2s', 'PS2S_io', 1090, 230, 'Unit', 'A', 'Orientation', 'down');  net(P, 'I_O5.R1', 'PS2S_io.L1');  b(P, 'out', 'i_o48', 1180, 290);  b(P, 'p2s', 'PS2S_iLo', 740, 480, 'Unit', 'A');  net(P, 'I_LO.R1', 'PS2S_iLo.L1');
sig(P, {'PS2S_vo/1', 'last_vo/1'; 'last_vo/1', 'v_o48/1'; 'PS2S_io/1', 'i_o48/1'});
for q = {'iLo', 830, 480, 'PS2S_iLo', 'i_Lo'; 'vsd', 340, 590, 'last_v', 'v_sr'; 'gSR', 840, 620, 'gate_01', 'g_SR'; 'isr', 730, 1050, 'i_sd', 'i_sr'; 'PSR', 1060, 1150, 'P_each', 'P_SR'; 'vo', 1180, 480, 'last_vo', 'v_o'}', b(P, 'log', ['log_' q{1}], q{2}, q{3}, 'VariableName', q{5}, fast{:});  sig(P, {[q{4} '/1'], ['log_' q{1} '/1']}); end
msk(P, '[N7] Two MOSFETs instead of two diodes, with a controller that watches their voltage: on after the body diode conducts, off just before the current reaches zero. Then the output choke (not for the LLC converter) and the output capacitor.', { ...
    'Rectifier MOSFETs', '', '', ''
    'R_sr', 'On-resistance at 100 C', 'ohm', 'Iso.R_sr(Iso.mode)'
    'V_bs', 'Body diode, forward voltage', 'V', 'Iso.V_bs'
    'R_bs', 'Body diode, resistance', 'ohm', 'Iso.R_bs'
    'V_gate', 'Gate voltage', 'V', 'Iso.V_gate'
    'V_th', 'The MOSFET conducts above this gate voltage', 'V', 'Iso.V_th'
    'G_off', 'Blocking MOSFET', 'S', 'Iso.G_off'
    'use_sr_', '1 = synchronous rectifier, 0 = body diodes only', '-', 'Iso.use_sr'
    'Controller of the rectifier', '', '', ''
    'V_son', 'Switches on when the body diode has more than', 'V', 'Iso.V_son'
    'V_soff', 'Switches off when the voltage is below', 'V', 'Iso.V_soff'
    'V_arm', 'Ready again after a blocking voltage of', 'V', 'Iso.V_arm'
    'n_son', 'Delay on, in solver steps', '-', 'Iso.n_son(Iso.mode)'
    'n_smin', 'Shortest on-time, in solver steps', '-', 'Iso.n_smin(Iso.mode)'
    'Links (from Iso.mode)', '', '', ''
    'none', 'J_S1: Q_SB on winding B', '-', 'Iso.none(Iso.mode)'
    'one_w', 'J_S2: Q_SB as free-wheeling switch (forward)', '-', 'Iso.one_w(Iso.mode)'
    'no_L', 'J_LO: no output choke (LLC)', '-', 'Iso.no_L(Iso.mode)'
    'R_link', 'Closed link', 'ohm', 'Iso.R_link'
    'G_link', 'Open link', 'S', 'Iso.G_link'
    'Output filter', '', '', ''
    'L_o', 'Output choke', 'H', 'Iso.L_o(Iso.mode)'
    'R_Lo', 'Its resistance', 'ohm', 'Iso.R_Lo'
    'C_o_', 'Output capacitor', 'F', 'Iso.C_o'
    'ESR_o', 'Its series resistance', 'ohm', 'Iso.ESR_o'
    'R_path_', 'Ideal diode and wiring to the 48 V bus', 'ohm', 'Iso.R_path'
    'v_0', 'Voltage at t = 0', 'V', 'Iso.v_0'
    'Meter and steps', '', '', ''
    't_m', 'The meter starts at', 's', 'Iso.t_m'
    'V_bus_hi', 'Upper limit, never reached', '-', 'Down.V_bus_hi'
    q_st{:}
    q_log{:}});

% ---- [N8] isolated feedback: control, protection, oscillator
P = sub(T, 'N8_Isolated_Feedback', [1200 560 1340 750], 'green');
b(P, 'in', 'v_o48', 40, 100);  b(P, 'dfilt', 'filter_10us', 140, 100, 'Numerator', 'Iso.a_o(Iso.mode)', 'Denominator', '[1 Iso.a_o(Iso.mode)-1]', 'InitialStates', 'Iso.v_0/Iso.a_o(Iso.mode)', st{:});  b(P, 'gain', 'divider', 240, 100, 'Gain', 'Iso.k_o*Iso.k_div');  b(P, 'zoh', 'sample', 320, 100, ctl{:});  b(P, 'quant', 'adc_12bit', 390, 100, 'QuantizationInterval', 'Iso.LSB');  b(P, 'gain', 'to_volts', 470, 100, 'Gain', '1/Iso.k_o');  b(P, 'sine', 'test_sine', 470, 40, 'Amplitude', 'Iso.a_tst', 'Frequency', '2*pi*Iso.f_tst', ctl{:}, 'BackgroundColor', grey);  b(P, 'sum', 'with_test', 560, 90, 'Inputs', '++');
b(P, 'const', 'slope', 390, 220, 'Value', 'Iso.S_ref', ctl{:});  b(P, 'not', 'stopped', 390, 280);  b(P, 'dti', 'V_ref48', 480, 230, ctl{:}, 'gainval', '1', 'ExternalReset', 'level', 'LimitOutput', 'on', 'UpperSaturationLimit', 'Iso.V_o', 'LowerSaturationLimit', '0', 'InitialCondition', 'Iso.on_0*Iso.V_o');  b(P, 'sum', 'error', 650, 160, 'Inputs', '-+');
b(P, 'gain', 'K_p', 750, 100, 'Gain', 'Iso.K_p(Iso.mode)');  b(P, 'dti', 'K_i', 750, 170, ctl{:}, 'gainval', 'Iso.K_i(Iso.mode)', 'ExternalReset', 'level', 'LimitOutput', 'on', 'UpperSaturationLimit', 'Iso.u_max(Iso.mode)*Iso.k_res', 'LowerSaturationLimit', '0', 'InitialCondition', 'Iso.u_0/Iso.k_ctr');  b(P, 'dfilt', 'K_d', 750, 250, 'Numerator', 'Iso.b_d(Iso.mode)*[1 -1]', 'Denominator', '[1 -Iso.a_d]', 'InitialStates', '0', ctl{:});  b(P, 'sum', 'PID', 860, 170, 'Inputs', '+++');  b(P, 'sat', 'u_range', 930, 170, 'UpperLimit', 'Iso.u_max(Iso.mode)*Iso.k_res', 'LowerLimit', '0');
b(P, 'zdelay', 'digital_isolator', 1040, 120, 'DelayLength', 'Iso.n_iso(Iso.mode)', st{:}, 'InitialCondition', 'Iso.u_0');  b(P, 'gain', 'CTR_', 1000, 230, 'Gain', 'Iso.k_ctr');  b(P, 'dfilt', 'optocoupler', 1100, 230, 'Numerator', 'Iso.a_opt(Iso.mode)', 'Denominator', '[1 Iso.a_opt(Iso.mode)-1]', 'InitialStates', 'Iso.u_0/Iso.a_opt(Iso.mode)', st{:});  b(P, 'const', 'isolator', 1100, 175, 'Value', 'double(Iso.fb == 1)', 'BackgroundColor', grey);  b(P, 'switch', 'path', 1200, 175);  b(P, 'sat', 'u_limits', 1280, 175, 'UpperLimit', 'Iso.u_max(Iso.mode)', 'LowerLimit', '0');  b(P, 'out', 'u', 1380, 175);
sig(P, {'v_o48/1', 'filter_10us/1'; 'filter_10us/1', 'divider/1'; 'divider/1', 'sample/1'; 'sample/1', 'adc_12bit/1'; 'adc_12bit/1', 'to_volts/1'; 'to_volts/1', 'with_test/2'; 'test_sine/1', 'with_test/1'; 'slope/1', 'V_ref48/1'; 'stopped/1', 'V_ref48/2'; 'with_test/1', 'error/1'; 'V_ref48/1', 'error/2'; 'error/1', 'K_p/1'; 'error/1', 'K_i/1'; 'stopped/1', 'K_i/2'; 'error/1', 'K_d/1'; 'K_p/1', 'PID/1'; 'K_i/1', 'PID/2'; 'K_d/1', 'PID/3'; 'PID/1', 'u_range/1'
    'u_range/1', 'digital_isolator/1'; 'u_range/1', 'CTR_/1'; 'CTR_/1', 'optocoupler/1'; 'digital_isolator/1', 'path/1'; 'isolator/1', 'path/2'; 'optocoupler/1', 'path/3'; 'path/1', 'u_limits/1'; 'u_limits/1', 'u/1'});
b(P, 'in', 'i_p', 40, 420);  b(P, 'abs', 'size_i', 120, 420);  b(P, 'cmp', 'over_current', 210, 420, 'relop', '>', 'const', 'Iso.I_ocp(Iso.mode)');  b(P, 'cmp', 'over_62V', 210, 360, 'relop', '>', 'const', 'Iso.V_ovp');  b(P, 'or2', 'fault', 310, 390);  b(P, 'zdelay', 'trip_delay', 390, 390, 'DelayLength', 'Iso.n_trip(Iso.mode)', st{:});  b(P, 'or2', 'latch', 470, 400);  b(P, 'delay', 'keep', 470, 460, st{:}, 'Orientation', 'left');  b(P, 'conv', 'TRIP_01', 560, 400);  b(P, 'out', 'TRIP_ISO', 660, 400);
for q = {'AUX_OK', 520; 'BUS_OK', 560; 'TRIP_ALL', 600}', b(P, 'in', q{1}, 40, q{2}); end,  b(P, 'not', 'no_latch', 560, 480);  b(P, 'not', 'no_trip', 130, 600);  b(P, 'and4', 'run', 660, 540);  b(P, 'delay', 'last_run', 740, 600, st{:}, 'Orientation', 'left', 'InitialCondition', 'Iso.on_0');  b(P, 'zoh', 'run_ctl', 300, 330, ctl{:}, 'Orientation', 'up');
b(P, 'relay', 'pulses_ok', 760, 340, 'OffSwitchValue', '-Iso.V_skip', 'OnSwitchValue', '-0.5*Iso.V_skip');  b(P, 'and2', 'enable', 860, 440);  b(P, 'conv', 'EN_01', 940, 440);  b(P, 'out', 'EN', 1040, 440);
b(P, 'relay', 'above_44V', 660, 660, 'OnSwitchValue', 'Iso.V_pg', 'OffSwitchValue', 'Iso.V_pgoff');  b(P, 'and2', 'good', 760, 680);  b(P, 'conv', 'PG_01', 840, 680);  b(P, 'out', 'PG', 940, 680);
sig(P, {'i_p/1', 'size_i/1'; 'size_i/1', 'over_current/1'; 'v_o48/1', 'over_62V/1'; 'over_62V/1', 'fault/1'; 'over_current/1', 'fault/2'; 'fault/1', 'trip_delay/1'; 'trip_delay/1', 'latch/1'; 'keep/1', 'latch/2'; 'latch/1', 'keep/1'; 'latch/1', 'TRIP_01/1'; 'TRIP_01/1', 'TRIP_ISO/1'; 'latch/1', 'no_latch/1'; 'no_latch/1', 'run/1'; 'AUX_OK/1', 'run/2'; 'BUS_OK/1', 'run/3'; 'TRIP_ALL/1', 'no_trip/1'; 'no_trip/1', 'run/4'; 'run/1', 'last_run/1'; 'last_run/1', 'run_ctl/1'; 'run_ctl/1', 'stopped/1'
    'error/1', 'pulses_ok/1'; 'pulses_ok/1', 'enable/1'; 'run/1', 'enable/2'; 'enable/1', 'EN_01/1'; 'EN_01/1', 'EN/1'; 'to_volts/1', 'above_44V/1'; 'above_44V/1', 'good/1'; 'run/1', 'good/2'; 'good/1', 'PG_01/1'; 'PG_01/1', 'PG/1'});
b(P, 'gain', 'f_range', 1000, 560, 'Gain', 'Iso.f_max - Iso.f_min');  b(P, 'const', 'f_top', 1000, 620, 'Value', 'Iso.f_max');  b(P, 'sum', 'f_llc', 1090, 590, 'Inputs', '-+');  b(P, 'const', 'f_fixed', 1090, 700, 'Value', 'Iso.f_osc(Iso.mode)', 'BackgroundColor', grey);  b(P, 'switch', 'f_used', 1190, 650);  b(P, 'out', 'f_sw', 1300, 590);
b(P, 'gain', 'times_Ts', 1280, 700, 'Gain', 'Iso.Ts(Iso.mode)');  b(P, 'sum', 'add', 1370, 710, 'Inputs', '++');  b(P, 'const', 'one_cycle', 1370, 780, 'Value', '1');  b(P, 'mod', 'phase', 1450, 720);  b(P, 'delay', 'last_phase', 1450, 640, st{:}, 'Orientation', 'left', 'InitialCondition', 'Iso.th_0(Iso.mode)');  b(P, 'out', 'theta', 1560, 720);
sig(P, {'u_limits/1', 'f_range/1'; 'f_range/1', 'f_llc/1'; 'f_top/1', 'f_llc/2'; 'f_fixed/1', 'f_used/1'; 'f_fixed/1', 'f_used/2'; 'f_llc/1', 'f_used/3'; 'f_used/1', 'f_sw/1'; 'f_used/1', 'times_Ts/1'; 'times_Ts/1', 'add/2'; 'last_phase/1', 'add/1'; 'add/1', 'phase/1'; 'one_cycle/1', 'phase/2'; 'phase/1', 'last_phase/1'; 'phase/1', 'theta/1'});
for q = {'vm', 560, 0, 'to_volts', 'v_o_m', 'c'; 'vt', 660, 40, 'with_test', 'v_o_t', 'c'; 'e', 850, 302, 'error', 'e_48', 'c'; 'f', 1300, 540, 'f_used', 'f_sw', 'f'; 'en', 1060, 375, 'EN_01', 'EN5', 'f'}', w = fast;  if q{6} == 'c', w = ctl; end, b(P, 'log', ['log_' q{1}], q{2}, q{3}, 'VariableName', q{5}, w{:});  sig(P, {[q{4} '/1'], ['log_' q{1} '/1']}); end
msk(P, '[N8] Measures the 48 V, compares it with the set point and calculates the control value: frequency, duty cycle or phase shift. The value crosses the isolation barrier through a digital isolator or an optocoupler. Trips stop everything until the next start.', { ...
    'Measuring', '', '', ''
    'k_o', 'Divider', 'V/V', 'Iso.k_o'
    'k_div', '1 = divider in order, less = it reports too little (test)', '-', 'Iso.k_div'
    'a_o', 'Filter 10 us: share taken over in one step', '-', 'Iso.a_o(Iso.mode)'
    'LSB', 'Smallest step of the converter', 'V', 'Iso.LSB'
    'Controller', '', '', ''
    'V_o', 'Set point', 'V', 'Iso.V_o'
    'S_ref', 'Soft start: slope of the set point', 'V/s', 'Iso.S_ref'
    'K_p_', 'P gain', '1/V', 'Iso.K_p(Iso.mode)'
    'K_i_', 'I gain', '1/(V s)', 'Iso.K_i(Iso.mode)'
    'b_d', 'D part: weight', '1/V', 'Iso.b_d(Iso.mode)'
    'a_d', 'D part: memory', '-', 'Iso.a_d'
    'u_max', 'Largest control value', '-', 'Iso.u_max(Iso.mode)'
    'k_res', 'Drive reserve for the optocoupler', '-', 'Iso.k_res'
    'V_skip', 'No pulses when the output is too high by', 'V', 'Iso.V_skip'
    'Isolation barrier', '', '', ''
    'fb', '1 = digital isolator, 2 = optocoupler', '-', 'Iso.fb'
    'n_iso', 'Digital isolator: delay in solver steps', '-', 'Iso.n_iso(Iso.mode)'
    'k_ctr', 'Optocoupler: transfer ratio by its nominal value', '-', 'Iso.k_ctr'
    'a_opt', 'Optocoupler: share taken over in one step', '-', 'Iso.a_opt(Iso.mode)'
    'Oscillator', '', '', ''
    'f_osc', 'Fixed frequency, 0 = set by the control value', 'Hz', 'Iso.f_osc(Iso.mode)'
    'f_max', 'LLC: highest frequency', 'Hz', 'Iso.f_max'
    'f_min', 'LLC: lowest frequency', 'Hz', 'Iso.f_min'
    'th_0', 'Phase at t = 0', '-', 'Iso.th_0(Iso.mode)'
    'Protection', '', '', ''
    'V_ovp', 'Overvoltage trip', 'V', 'Iso.V_ovp'
    'I_ocp', 'Trip level of the primary current', 'A', 'Iso.I_ocp(Iso.mode)'
    'n_trip', 'Delay of the trip in solver steps', '-', 'Iso.n_trip(Iso.mode)'
    'V_pg', 'Power good above', 'V', 'Iso.V_pg'
    'V_pgoff', 'Not good below', 'V', 'Iso.V_pgoff'
    'Start values, test signal, steps', '', '', ''
    'on_0', '1 = already running at t = 0', '-', 'Iso.on_0'
    'u_0', 'Control value at t = 0', '-', 'Iso.u_0'
    'v_0', 'Output voltage at t = 0', 'V', 'Iso.v_0'
    'a_tst', 'Test signal for the loop gain: size, 0 = off', 'V', 'Iso.a_tst'
    'f_tst', 'Test signal: frequency', 'Hz', 'Iso.f_tst'
    q_st{:}
    q_log{:}
    q_ctl{:}});

% ---- wiring of topic 5: rails for the power, named tags for the signals
h = @(p, s, k) get_param(getfield(get_param([T '/' p], 'PortHandles'), s, {k}), 'Position'); %#ok<GFLD>
pin = @(p) get_param([getfield(get_param([T '/' p], 'PortHandles'), 'LConn') getfield(get_param([T '/' p], 'PortHandles'), 'RConn')], 'Position'); %#ok<GFLD>
step_ = @(a, c, x) add_line(T, [a; x a(2); x c(2); c]);  y = @(p, s, k) h(p, s, k)*[0; 1];
port(T, 'BUS', 'Left', 60, y('N0_Bus_Link', 'LConn', 1));  port(T, 'PGND', 'Left', 60, y('N0_Bus_Link', 'LConn', 2));  port(T, 'VBUS48', 'Right', 1800, y('N7_Synchronous_Rectifier', 'RConn', 1));  port(T, 'SGND', 'Right', 1800, y('N7_Synchronous_Rectifier', 'RConn', 2));
add_line(T, [pin('BUS'); h('N0_Bus_Link', 'LConn', 1)]);  add_line(T, [pin('PGND'); h('N0_Bus_Link', 'LConn', 2)]);
S = {'N2_Two_Switch_Forward', 'N3_Half_Full_Bridge', 'N4_Phase_Shift_Bridge', 'N5_LLC_Resonant'};
for k = 1:2                                                                         % LINK and LGND run down between the first two columns, P1 and P2 between the next two
    a = h('N0_Bus_Link', 'RConn', k);  x = 405 + 25*k;  c = h(S{1}, 'LConn', k);  add_line(T, [a; x a(2); x c(2); c]);  y1 = c(2);
    for s = S(2:4), c = h(s{1}, 'LConn', k);  add_line(T, [x y1; x c(2); c]);  y1 = c(2); end
    c = h('N1_Flyback', 'LConn', k);  xf = 115 + 15*k;  yf = 805 + 13*k;  add_line(T, [x y1; x yf; xf yf; xf c(2); c]);                  % the flyback gets them from below
    a = h(S{1}, 'RConn', k);  x = 845 + 25*k;  c = h('N6_HF_Transformer', 'LConn', k);  add_line(T, [a; x a(2); x c(2); c]);  y1 = c(2);
    for s = S(2:4), a = h(s{1}, 'RConn', k);  if a(2) > y1, add_line(T, [x y1; x a(2); a]);  y1 = a(2); else, add_line(T, [x a(2); a]); end, end
end
for k = 1:3, step_(h('N6_HF_Transformer', 'RConn', k), h('N7_Synchronous_Rectifier', 'LConn', k), 1352 - 12*k); end
a = h('N5_LLC_Resonant', 'RConn', 3);  c = h('N7_Synchronous_Rectifier', 'LConn', 4);  add_line(T, [a; 925 a(2); 925 480; 1442 480; 1442 c(2); c]);
a = h('N5_LLC_Resonant', 'RConn', 4);  c = h('N7_Synchronous_Rectifier', 'RConn', 2);  add_line(T, [c; 1715 c(2); 1715 505; 945 505; 945 a(2); a]);      % the averaged stage has its return here
add_line(T, [h('N7_Synchronous_Rectifier', 'RConn', 1); pin('VBUS48')]);  add_line(T, [1715 c(2); pin('SGND')]);
ins = {'BUS_OK', 'TRIP_ALL'};
for k = 1:2, b(T, 'in', ins{k}, 60, 840 + 45*k);  w = h(ins{k}, 'Outport', 1);  b(T, 'goto', ['to_' ins{k}], w(1) + 80, w(2), 'GotoTag', ins{k}, 'ShowName', 'off');  sig(T, {[ins{k} '/1'], ['to_' ins{k} '/1']}); end
for s = find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'RegExp', 'on', 'BlockType', 'SubSystem', 'Name', '^N\d_')'
    n = get_param(s{1}, 'Name');
    for q = {'Inport', 'from', 'in', -62; 'Outport', 'goto', 'out', 62}'
        for k = 1:numel(get_param(s{1}, 'PortHandles').(q{1}))
            t = get_param(find_system(s{1}, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'BlockType', q{1}, 'Port', num2str(k)), 'Name');  w = h(n, q{1}, k);  f = sprintf('%s_%s%d', n(1:2), q{3}, k);
            b(T, q{2}, f, w(1) + q{4}, w(2), 'GotoTag', t{1}, 'ShowName', 'off');  if q{4} < 0, sig(T, {[f '/1'], sprintf('%s/%d', n, k)}); else, sig(T, {sprintf('%s/%d', n, k), [f '/1']}); end
        end
    end
end
outs = {'v_o48', 'i_o48', 'PG', 'AUX_OK', 'TRIP_ISO', 'f_sw', 'u', 'EN', 'T_transf', 'i_p'};
for k = 1:10, xo = 480 + 230*mod(k - 1, 5);  yo = 885 + 45*floor((k - 1)/5);  b(T, 'from', ['out_' outs{k}], xo, yo, 'GotoTag', outs{k}, 'ShowName', 'off');  b(T, 'out', outs{k}, xo + 90, yo);  sig(T, {['out_' outs{k} '/1'], [outs{k} '/1']}); end

%% ------------------------------------------------ downstream stand-in: 48 V bus with the converters of topic 6
D = sub(M, 'DOWN_T06_48V_Bus', [1500 150 1660 330], 'red');
port(D, 'VBUS48', 'Left', 40, 60);  port(D, 'SGND', 'Left', 40, 260);  b(D, 'in', 'PG', 40, 420);
b(D, 'cap', 'C_48', 140, 160, 'c', 'Iso.C_48', 'r', 'Iso.ESR_48', cap0{:}, 'vc', 'Iso.v_0', 'Orientation', 'down');  b(D, 'vsens', 'V_48', 240, 160, 'Orientation', 'down');  b(D, 'res', 'R_48', 340, 160, 'R', 'Down.R_48', 'Orientation', 'down');  b(D, 'ccs', 'Load_48', 450, 160, 'Orientation', 'up');  b(D, 'spst', 'S_SC', 560, 110, 'R_closed', 'Down.R_sc', 'G_open', 'Iso.G_link', 'Orientation', 'down');
net(D, 'VBUS48', 'C_48.L1');  net(D, 'C_48.L1', 'V_48.L1');  net(D, 'V_48.L1', 'R_48.L1');  net(D, 'R_48.L1', 'Load_48.R2');  net(D, 'Load_48.R2', 'S_SC.L2');  net(D, 'SGND', 'C_48.R1');  net(D, 'C_48.R1', 'V_48.R2');  net(D, 'V_48.R2', 'R_48.R1');  net(D, 'R_48.R1', 'Load_48.L1');  net(D, 'Load_48.L1', 'S_SC.R1');
b(D, 'p2s', 'PS2S_v48', 130, 340, 'Unit', 'V');  net(D, 'V_48.R1', 'PS2S_v48.L1');  b(D, 'delay', 'last_v48', 210, 340, st{:}, 'InitialCondition', 'Iso.v_0');  b(D, 'sat', 'v_low', 290, 340, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_48lo');  b(D, 'clock', 't', 130, 480);  b(D, 'lut', 'P_of_t', 210, 480, 'BreakpointsForDimension1', 'Down.t_48', 'Table', 'Down.P_48');  b(D, 'product', 'P_load', 300, 450);  b(D, 'div', 'i_load', 390, 400);  b(D, 's2p', 'S2PS_i48', 480, 400, 'Unit', 'A');  net(D, 'S2PS_i48.R1', 'Load_48.R1');
b(D, 'step', 'short_now', 640, 340, 'Time', 'Down.t_sc', 'Before', '0', 'After', '1', st{:});  b(D, 's2p', 'S2PS_sc', 720, 340);  net(D, 'S2PS_sc.R1', 'S_SC.L1');
sig(D, {'PS2S_v48/1', 'last_v48/1'; 'last_v48/1', 'v_low/1'; 't/1', 'P_of_t/1'; 'PG/1', 'P_load/1'; 'P_of_t/1', 'P_load/2'; 'P_load/1', 'i_load/1'; 'v_low/1', 'i_load/2'; 'i_load/1', 'S2PS_i48/1'; 'short_now/1', 'S2PS_sc/1'});
b(D, 'log', 'log_v48', 290, 280, 'VariableName', 'v_48', fast{:});  b(D, 'log', 'log_i48', 480, 460, 'VariableName', 'i_48', fast{:});  sig(D, {'last_v48/1', 'log_v48/1'; 'i_load/1', 'log_i48/1'});
msk(D, 'Stand-in for topic 6: the 48 V bus with its capacitor and a load of constant power that runs while power good is 1. A switch makes a short circuit for the test.', { ...
    '48 V bus', '', '', ''
    'C_48_', 'Capacitor on the bus', 'F', 'Iso.C_48'
    'ESR_48', 'Its series resistance', 'ohm', 'Iso.ESR_48'
    'v_0', 'Voltage at t = 0', 'V', 'Iso.v_0'
    'Load', '', '', ''
    't_48', 'Times of the power table', 's', 'Down.t_48'
    'P_48', 'Power at these times', 'W', 'Down.P_48'
    'R_48_', 'Resistor across the bus', 'ohm', 'Down.R_48'
    'V_48lo', 'Lowest voltage used for the division', 'V', 'Down.V_48lo'
    'V_bus_hi', 'Upper limit, never reached', 'V', 'Down.V_bus_hi'
    'Short circuit (test)', '', '', ''
    't_sc', 'Moment', 's', 'Down.t_sc'
    'R_sc', 'Resistance', 'ohm', 'Down.R_sc'
    'G_link', 'Open switch', 'S', 'Iso.G_link'
    'Steps', '', '', ''
    q_st{:}
    q_log{:}});

%% ------------------------------------------------ top level
m = Simulink.Mask.create(T);  m.Type = M;  m.Description = 'Topic 5. Open it to see the subsystems [N0] to [N8]; every value is in their masks. The number Iso.mode picks the main stage.';  m.Display = 'disp(''TOPIC 5'')';  m.IconOpaque = 'opaque-with-ports';
H = [M '/T04_High_Voltage_Bus'];  E = [M '/DOWN_T06_T09_Converters'];
at = @(b_, s, k) get_param(getfield(get_param(b_, 'PortHandles'), s, {k}), 'Position'); %#ok<GFLD>
line_ = @(a, c, x) add_line(M, [a; x a(2); x c(2); c]);
line_(at(U, 'RConn', 1), at(H, 'LConn', 1), 378);  line_(at(U, 'RConn', 2), at(H, 'LConn', 2), 393);  u = at(U, 'RConn', 2);                         % bus and ground to topic 4
line_(at(H, 'RConn', 1), at(T, 'LConn', 1), 850);  z = at(T, 'LConn', 2);  w = at(E, 'LConn', 1);  add_line(M, [393 u(2); 393 40; 910 40; 910 z(2); z]);  add_line(M, [910 z(2); 910 w(2); w]);      % ground runs above topic 4
for k = 1:2, line_(at(H, 'RConn', 1 + k), at(E, 'LConn', 1 + k), 850 - 14*k); end
for k = 1:2, line_(at(T, 'RConn', k), at(D, 'LConn', k), 1360 + 15*k); end
tg = {'AC_OK', U, 1; 'PFC_EN', U, 2; 'TRIP', U, 3; 'V_ref', U, 4; 'v_bus_m', H, 1; 'BUS_OK', H, 2; 'RUN_AB', H, 3; 'PFC_RUN', H, 4; 'TRIP_ALL', H, 5; 'DIS_ON', H, 6; 'T_cap', H, 7; 'i_C', H, 8};
for k = 1:10, tg(end+1, :) = {outs{k}, T, k}; end %#ok<AGROW>
for q = tg', u = at(q{2}, 'Outport', q{3});  b(M, 'goto', ['to_' q{1}], u(1) + 58, u(2), 'GotoTag', q{1}, 'ShowName', 'off');  w = at([M '/to_' q{1}], 'Inport', 1);  add_line(M, [u; w]); end
b(M, 'from', 'trip_3', 130, 510, 'GotoTag', 'TRIP', 'ShowName', 'off');  b(M, 'from', 'trip_5', 130, 550, 'GotoTag', 'TRIP_ISO', 'ShowName', 'off');  b(M, 'or2', 'any_trip', 220, 530);  b(M, 'conv', 'trip_01', 290, 530);  b(M, 'goto', 'to_TRIP_ANY', 380, 530, 'GotoTag', 'TRIP_ANY', 'ShowName', 'off');  sig(M, {'trip_3/1', 'any_trip/1'; 'trip_5/1', 'any_trip/2'; 'any_trip/1', 'trip_01/1'; 'trip_01/1', 'to_TRIP_ANY/1'});
for q = {U, 1, 'PFC_RUN'; H, 1, 'V_ref'; H, 2, 'TRIP_ANY'; H, 3, 'PFC_EN'; H, 4, 'AC_OK'; T, 1, 'BUS_OK'; T, 2, 'TRIP_ALL'; E, 1, 'RUN_AB'; D, 1, 'PG'}'
    w = at(q{1}, 'Inport', q{2});  n = get_param(q{1}, 'Name');  n = sprintf('in_%s_%s', n(1:min(8, end)), q{3});
    b(M, 'from', n, w(1) - 58, w(2), 'GotoTag', q{3}, 'ShowName', 'off');  u = at([M '/' n], 'Outport', 1);  add_line(M, [u; w]);
end
b(M, 'scope', 'Scope', 1290, 700);  set_param([M '/Scope'], 'Position', [1560 440 1620 840]);  cfg = get_param([M '/Scope'], 'ScopeConfiguration');  cfg.NumInputPorts = '8';  cfg.LayoutDimensions = [8 1];
names = {'v_bus_m', 'BUS_OK', 'AUX_OK', 'v_o48', 'i_o48', 'f_sw', 'i_p', 'TRIP_ALL'};
for k = 1:8, w = at([M '/Scope'], 'Inport', k);  b(M, 'from', ['show_' names{k}], w(1) - 90, w(2), 'GotoTag', names{k}, 'ShowName', 'off');  u = at([M '/show_' names{k}], 'Outport', 1);  add_line(M, [u; w]); end
all_ = {'AC_OK', 'PFC_EN', 'V_ref', 'v_bus_m', 'BUS_OK', 'PFC_RUN', 'TRIP_ALL', 'PG', 'AUX_OK', 'TRIP_ISO', 'u', 'i_o48', 'T_transf'};
for k = 1:numel(all_)
    x = 120 + 290*floor((k - 1)/4);  y = 700 + 70*mod(k - 1, 4);  s_ = ctl;  if any(strcmp(all_{k}, {'TRIP_ISO', 'u', 'i_o48', 'AUX_OK', 'PG'})), s_ = fast; end
    b(M, 'from', ['store_' all_{k}], x, y, 'GotoTag', all_{k}, 'ShowName', 'off');  b(M, 'log', ['log_' all_{k}], x + 110, y, 'VariableName', all_{k}, 'ShowName', 'off', s_{:});  sig(M, {['store_' all_{k} '/1'], ['log_' all_{k} '/1']});
end

settings = {'Solver', 'ode1'; 'SolverType', 'Fixed-step'; 'FixedStep', Ts; 'EnableMultiTasking', 'off'; 'StopTime', 'SimCtrl.T_stop'; 'ReturnWorkspaceOutputs', 'on'; 'SimscapeLogType', 'none'
            'InitFcn', 'if ~exist(''Iso'', ''var''), init_Isolated_SMPS; end'};
for k = 1:size(settings, 1), set_param(M, settings{k,1}, settings{k,2}); end
for l = [find_system(M, 'SearchDepth', 1, 'BlockType', 'ToWorkspace'); find_system({U; T; D}, 'LookUnderMasks', 'all', 'BlockType', 'ToWorkspace')]'      % wide enough for the name inside; the input stays where it is
    p = get_param(l{1}, 'Position');  p(3) = max(p(3), p(1) + 7*(4 + strlength(get_param(l{1}, 'VariableName'))) + 14);  set_param(l{1}, 'Position', p);
end
for l = find_system(M, 'SearchDepth', 1, 'BlockType', 'SubSystem')', set_param(l{1}, 'FontSize', 14); end      % the top level is a wide picture
for l = find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'RegExp', 'on', 'BlockType', 'SubSystem', 'Name', '^N\d_')', set_param(l{1}, 'FontSize', 13); end
for q = [{M; U; T; D}; find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^N\d_')]', K.tags(q{1});  K.place_names(q{1}); end
ln = find_system(M, 'FindAll', 'on', 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'line', 'Connected', 'off');
assert(isempty(ln), 'Loose lines in: %s', strjoin(unique(cellstr(get_param(ln, 'Parent'))), ', '));      % a line that ends nowhere reads as 0
for l = find_system(M, 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'block')', h_ = get_param(l{1}, 'PortHandles');  w = get_param([h_.LConn h_.RConn h_.Inport], 'Line');  if iscell(w), w = [w{:}]; end, assert(all(w > 0), 'Open port at %s', l{1}); end
n = get_param(find_system(M, 'LookUnderMasks', 'all', 'BlockType', 'ToWorkspace'), 'VariableName');  [u, ~, j] = unique(n);  assert(numel(u) == numel(n), 'Two stored signals have the same name: %s', strjoin(u(accumarray(j, 1) > 1), ', '));
save_system(M, fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Models', [M '.slx']));
fprintf('%s built, %d blocks\n', M, numel(find_system(M, 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'block')));
end
