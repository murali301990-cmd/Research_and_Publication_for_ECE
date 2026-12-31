function build_T04_High_Voltage_Bus()
%BUILD_T04_HIGH_VOLTAGE_BUS  Builds Models/T04_High_Voltage_Bus.slx: grid, the finished topics 1 to 3, topic 4, stand-ins for topics 5, 6 and 9.
%   Topics 1 to 3 are copied from Models/T03_PFC_Stage.slx, so topic 4 is tested behind the real PFC stage and its control.
%   Every value is a field of a struct from init_High_Voltage_Bus.m and sits in a mask. Tools: model_kit.m. Running it again overwrites the .slx.
evalin('base', 'init_High_Voltage_Bus');
M = 'T04_High_Voltage_Bus';  U3 = 'T03_PFC_Stage';  K = model_kit();
sub = K.sub;  msk = K.msk;  b = K.b;  port = K.port;  sig = K.sig;  net = K.net;  grey = K.colour('grey');  blue = K.colour('blue');
for l = {'simulink', 'ee_lib', 'fl_lib', 'nesl_utility', U3}, load_system(l{1}); end
if bdIsLoaded(M), close_system(M, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');  new_system(M);  warning(ws);
sim = {'SampleTime', 'SimCtrl.Ts_sim'};  fast = {'SampleTime', 'SimCtrl.Ts_log'};  ctl = {'SampleTime', 'SimCtrl.Ts_ctrl'};  relay = {'R_closed', 'Bus.R_K', 'G_open', 'Bus.G_K'};
q_log = {'Steps', '', '', ''; 'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'; 'Ts_log', 'Step of the stored signals', 's', 'SimCtrl.Ts_log'};

%% ------------------------------------------------ upstream: grid, topic 1, topic 2, topic 3
add_block([U3 '/UP_Utility_Grid'], [M '/UP_Utility_Grid'], 'Position', get_param([U3 '/UP_Utility_Grid'], 'Position'));
for q = {'T01_AC_Mains_Input', 'T02_AC_DC_Front_End', 'T03_PFC_Stage'}, add_block([U3 '/' q{1}], [M '/' q{1}], 'Position', get_param([U3 '/' q{1}], 'Position')); end
for l = find_system(M, 'LookUnderMasks', 'all', 'BlockType', 'ToWorkspace')', set_param(l{1}, 'SampleTime', 'SimCtrl.Ts_ctrl'); end      % their signals are stored once in a switching cycle, otherwise the memory fills up

%% ------------------------------------------------ topic 4
T = sub(M, 'T04_High_Voltage_Bus', [1550 110 1750 490], 'red');

% ---- [N1] bus capacitor
P = sub(T, 'N1_Bus_Capacitor', [400 60 540 170], 'orange');
port(P, 'BUS', 'Left', 40, 60);  port(P, 'PGND', 'Left', 40, 300);
b(P, 'isens', 'I_C', 180, 120, 'Orientation', 'down');  b(P, 'cap', 'C_BUS', 180, 220, 'c', 'Bus.C', 'r', 'Bus.ESR', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'Down.V_bus0', 'Orientation', 'down');  b(P, 'vsens', 'V_BUS', 340, 180, 'Orientation', 'down');
net(P, 'BUS', 'I_C.L1', 'V_BUS.L1');  net(P, 'I_C.R2', 'C_BUS.L1');  net(P, 'PGND', 'C_BUS.R1', 'V_BUS.R2');
b(P, 'p2s', 'PS2S_iC', 460, 110, 'Unit', 'A');  b(P, 'p2s', 'PS2S_v', 460, 240, 'Unit', 'V');  net(P, 'I_C.R1', 'PS2S_iC.L1');  net(P, 'V_BUS.R1', 'PS2S_v.L1');
b(P, 'out', 'i_C', 600, 110);  b(P, 'log', 'log_iC', 600, 60, 'VariableName', 'i_C', fast{:});  b(P, 'log', 'log_v', 600, 240, 'VariableName', 'v_b', fast{:});
sig(P, {'PS2S_iC/1', 'i_C/1'; 'PS2S_iC/1', 'log_iC/1'; 'PS2S_v/1', 'log_v/1'});
msk(P, '[N1] Bus capacitor with its series resistance. It carries the 100 Hz power ripple, the current steps of D5 and of the LLC converter, and the load while the mains is missing.', { ...
    'Bus capacitor C_BUS', '', '', ''
    'C', 'Capacitance', 'F', 'Bus.C'
    'ESR', 'Series resistance, 300 Hz, 60 C', 'ohm', 'Bus.ESR'
    'V_bus0', 'Voltage at t = 0', 'V', 'Down.V_bus0'
    'Steps', '', '', ''
    'Ts_log', 'Step of the stored signals', 's', 'SimCtrl.Ts_log'});

% ---- [N2] heat and life of the capacitor
P = sub(T, 'N2_Heating_Lifetime', [900 60 1040 170], 'blue');
b(P, 'in', 'i_C', 40, 100);  b(P, 'fir', 'mean_cycle', 140, 200, 'Coefficients', 'Bus.mean_c', sim{:});  b(P, 'step', 'meter_on', 60, 320, 'Time', 'Bus.t_m', 'Before', '0', 'After', '1', sim{:}, 'BackgroundColor', grey);
b(P, 'dti', 'time_on', 340, 320, sim{:}, 'BackgroundColor', grey);  b(P, 'sat', 'T_low', 430, 320, 'UpperLimit', 'Fe.lim', 'LowerLimit', 'Bus.T_min');
for q = {'all', 100, 'i_C'; 'lf', 210, 'mean_cycle'}'
    b(P, 'product', ['square_' q{1}], 250, q{2}, 'Inputs', '3');  b(P, 'dti', ['sum_' q{1}], 340, q{2}, sim{:}, 'BackgroundColor', blue);  b(P, 'div', ['mean_' q{1}], 520, q{2});
    sig(P, {[q{3} '/1'], ['square_' q{1} '/1']; [q{3} '/1'], ['square_' q{1} '/2']; 'meter_on/1', ['square_' q{1} '/3']; ['square_' q{1} '/1'], ['sum_' q{1} '/1']; ['sum_' q{1} '/1'], ['mean_' q{1} '/1']});
end
sig(P, {'i_C/1', 'mean_cycle/1'; 'meter_on/1', 'time_on/1'; 'time_on/1', 'T_low/1'; 'T_low/1', 'mean_all/2'; 'T_low/1', 'mean_lf/2'});
b(P, 'sum', 'hf_part', 620, 110, 'Inputs', '+-');  b(P, 'sat', 'not_negative', 690, 110, 'UpperLimit', 'Fe.lim', 'LowerLimit', '0');  b(P, 'gain', 'heat_hf', 780, 110, 'Gain', 'Bus.ESR_hf');  b(P, 'gain', 'heat_lf', 780, 220, 'Gain', 'Bus.ESR_lf');  b(P, 'sum', 'P_C', 870, 170, 'Inputs', '++');
b(P, 'gain', 'rise_C', 950, 170, 'Gain', 'Bus.R_th');  b(P, 'const', 'T_air', 950, 240, 'Value', 'Bus.T_air');  b(P, 'sum', 'T_hot', 1030, 200, 'Inputs', '++');  b(P, 'const', 'T_rated', 1030, 330, 'Value', 'Bus.T_0');  b(P, 'sum', 'cooler_by', 1120, 310, 'Inputs', '-+');
b(P, 'gain', 'k_L', 1200, 310, 'Gain', 'Bus.k_L');  b(P, 'exp', 'power_of_2', 1280, 310, 'Operator', 'exp');  b(P, 'gain', 'life', 1360, 310, 'Gain', 'Bus.L_0');  b(P, 'out', 'T_cap', 1460, 200);
sig(P, {'mean_all/1', 'hf_part/1'; 'mean_lf/1', 'hf_part/2'; 'hf_part/1', 'not_negative/1'; 'not_negative/1', 'heat_hf/1'; 'mean_lf/1', 'heat_lf/1'; 'heat_hf/1', 'P_C/1'; 'heat_lf/1', 'P_C/2'; 'P_C/1', 'rise_C/1'; 'rise_C/1', 'T_hot/1'; 'T_air/1', 'T_hot/2'; 'T_hot/1', 'T_cap/1'});
sig(P, {'T_hot/1', 'cooler_by/1'; 'T_rated/1', 'cooler_by/2'; 'cooler_by/1', 'k_L/1'; 'k_L/1', 'power_of_2/1'; 'power_of_2/1', 'life/1'});
b(P, 'sqrt', 'I_C_rms', 620, 30);  b(P, 'sqrt', 'I_lf_rms', 620, 300);  b(P, 'sqrt', 'I_hf_rms', 780, 40);  sig(P, {'mean_all/1', 'I_C_rms/1'; 'mean_lf/1', 'I_lf_rms/1'; 'not_negative/1', 'I_hf_rms/1'});
for w = {'I_C_rms', 710, 0; 'I_hf_rms', 890, 40; 'I_lf_rms', 720, 300; 'P_C', 960, 100; 'life', 1460, 310}', b(P, 'log', ['log_' w{1}], w{2}, w{3}, 'VariableName', w{1}, ctl{:});  sig(P, {[w{1} '/1'], ['log_' w{1} '/1']}); end
msk(P, '[N2] Splits the current of the bus capacitor into the 100 Hz part and the switching part, calculates heat, hot spot and hours of life. Valid in mode 1; the temperature is the one after hours.', { ...
    'Averaging', '', '', ''
    't_m', 'The meter starts at', 's', 'Bus.t_m'
    'T_min', 'Smallest time used for the division', 's', 'Bus.T_min'
    'lim', 'Upper limit, never reached', '-', 'Fe.lim'
    'mean_c', 'Weights of the average over one switching cycle', '-', 'Bus.mean_c'
    'Heat', '', '', ''
    'ESR_lf', 'Series resistance at 100 Hz, 60 C', 'ohm', 'Bus.ESR_lf'
    'ESR_hf', 'Series resistance above 10 kHz, 60 C', 'ohm', 'Bus.ESR_hf'
    'R_th', 'Can to air', 'K/W', 'Bus.R_th'
    'T_air_', 'Air inside the case', 'C', 'Bus.T_air'
    'Life', '', '', ''
    'L_0', 'Life at the rated point', 'h', 'Bus.L_0'
    'T_0', 'Hot spot at the rated point', 'C', 'Bus.T_0'
    'k_L_', 'Doubling for every 10 K less, ln(2)/10', '1/K', 'Bus.k_L'
    'Steps', '', '', ''
    'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'
    'Ts_ctrl', 'Step of the stored signals', 's', 'SimCtrl.Ts_ctrl'});

% ---- [N3] pre-charge and release of the converters
P = sub(T, 'N3_Precharge_Release', [400 440 540 560], 'orange');
port(P, 'BUS', 'Left', 40, 80);  port(P, 'PGND', 'Left', 40, 275);  port(P, 'BUS2', 'Right', 860, 80);
b(P, 'spst', 'K_PRE', 180, 140, relay{:});  b(P, 'res', 'R_PRE', 290, 150, 'R', 'Bus.R_pre');  b(P, 'isens', 'I_PRE', 390, 150);  b(P, 'spst', 'K2', 290, 40, relay{:});  b(P, 'vsens', 'V_K2', 520, 70);  b(P, 'diode', 'D_K', 660, 170, 'Vf', 'Pfc.V_f', 'Ron', 'Pfc.R_f', 'Orientation', 'up');  b(P, 'res', 'R_TEST', 760, 170, 'R', 'Bus.R_short', 'Orientation', 'down');
net(P, 'BUS', 'K2.L2', 'K_PRE.L2');  net(P, 'K_PRE.R1', 'R_PRE.L1');  net(P, 'R_PRE.R1', 'I_PRE.L1');  net(P, 'K2.R1', 'BUS2');  net(P, 'I_PRE.R2', 'BUS2');  net(P, 'BUS', 'V_K2.L1');  net(P, 'V_K2.R2', 'BUS2');  net(P, 'PGND', 'D_K.L1', 'R_TEST.R1');  net(P, 'D_K.R1', 'BUS2');  net(P, 'R_TEST.L1', 'BUS2');
b(P, 'p2s', 'PS2S_dv', 545, 185, 'Unit', 'V');  net(P, 'V_K2.R1', 'PS2S_dv.L1');  b(P, 'goto', 'to_dv', 600, 185, 'GotoTag', 'dv', 'ShowName', 'off');  sig(P, {'PS2S_dv/1', 'to_dv/1'});  b(P, 'from', 'from_dv', 50, 640, 'GotoTag', 'dv', 'ShowName', 'off');  b(P, 'p2s', 'PS2S_iP', 480, 232, 'Unit', 'A');  net(P, 'I_PRE.R1', 'PS2S_iP.L1');  b(P, 'log', 'log_iP', 570, 232, 'VariableName', 'i_pre', fast{:});  sig(P, {'PS2S_iP/1', 'log_iP/1'});
b(P, 'in', 'v_bus_m', 40, 340);  b(P, 'in', 'V_ref', 40, 400);  b(P, 'in', 'TRIP_ALL', 40, 520);
b(P, 'cmp', 'above_385V', 150, 340, 'relop', '>', 'const', 'Bus.V_on');  b(P, 'cmp', 'set_point_ok', 150, 400, 'relop', '>', 'const', 'Bus.V_set');  b(P, 'cmp', 'above_350V', 150, 460, 'relop', '>', 'const', 'Bus.V_off');  b(P, 'not', 'no_trip', 150, 520);
b(P, 'and2', 'may_start', 250, 370);  b(P, 'or2', 'start_or_stay', 330, 380);  b(P, 'and3', 'bus_good', 420, 440);  b(P, 'delay', 'last_good', 420, 340, sim{:}, 'InitialCondition', 'Bus.on_0', 'Orientation', 'left');  b(P, 'conv', 'BUS_01', 510, 380);  b(P, 'out', 'BUS_OK', 860, 380);
sig(P, {'v_bus_m/1', 'above_385V/1'; 'v_bus_m/1', 'above_350V/1'; 'V_ref/1', 'set_point_ok/1'; 'TRIP_ALL/1', 'no_trip/1'; 'above_385V/1', 'may_start/1'; 'set_point_ok/1', 'may_start/2'; 'may_start/1', 'start_or_stay/2'; 'last_good/1', 'start_or_stay/1'});
sig(P, {'start_or_stay/1', 'bus_good/1'; 'above_350V/1', 'bus_good/2'; 'no_trip/1', 'bus_good/3'; 'bus_good/1', 'BUS_01/1'; 'bus_good/1', 'last_good/1'; 'BUS_01/1', 'BUS_OK/1'});
b(P, 'delay', 'last_dv', 140, 640, ctl{:});  b(P, 'cmp', 'charged', 230, 640, 'relop', '<', 'const', 'Bus.dV_pre');  K.one(P, 'one', 420, 560);  b(P, 'not', 'bus_bad', 420, 510);  K.dti(P, 't_on', 510, 550, 'level');  b(P, 'cmp', 'after_20ms', 610, 510, 'relop', '>', 'const', 'Bus.t_pre');  b(P, 'cmp', 'after_50ms', 610, 590, 'relop', '>', 'const', 'Bus.t_fail');
b(P, 'and2', 'ready', 330, 680);  b(P, 'or2', 'ready_or_on', 410, 690);  b(P, 'and3', 'on_state', 500, 700);  b(P, 'delay', 'last_on', 500, 770, ctl{:}, 'InitialCondition', 'Bus.on_0', 'Orientation', 'left');
b(P, 'not', 'not_on', 600, 770);  b(P, 'and2', 'too_late', 690, 760);  b(P, 'or2', 'PRE_FAIL', 770, 770);  b(P, 'delay', 'keep_fail', 770, 840, ctl{:}, 'Orientation', 'left');  b(P, 'not', 'no_fail', 410, 620);
b(P, 'ndelay', 'wait_10ms', 610, 726, 'DelayLength', 'round(Bus.t_run/SimCtrl.Ts_ctrl)', 'InitialCondition', 'Bus.on_0', ctl{:});  b(P, 'or2', 'K2_on', 700, 636);  b(P, 'and2', 'run_ab', 700, 700);  b(P, 'conv', 'RUN_01', 780, 700);  b(P, 'out', 'RUN_AB', 860, 700);  b(P, 'and2', 'KP_on', 600, 450);
b(P, 's2p', 'Relay_Driver_P', 100, 200);  b(P, 's2p', 'Relay_Driver_2', 220, 20);  b(P, 'conv', 'K2_01', 780, 636);  b(P, 'conv', 'KP_01', 690, 450);  b(P, 'log', 'log_KP', 790, 450, 'VariableName', 'K_PRE', ctl{:});  b(P, 'log', 'log_K2', 880, 600, 'VariableName', 'K2', ctl{:});  b(P, 'conv', 'FAIL_01', 850, 770);  b(P, 'log', 'log_fail', 930, 800, 'VariableName', 'PRE_FAIL', ctl{:});
b(P, 'goto', 'to_K2', 880, 660, 'GotoTag', 'K2', 'ShowName', 'off');  b(P, 'goto', 'to_KP', 780, 490, 'GotoTag', 'KP', 'ShowName', 'off');  b(P, 'from', 'from_K2', 130, 20, 'GotoTag', 'K2', 'ShowName', 'off');  b(P, 'from', 'from_KP', 40, 200, 'GotoTag', 'KP', 'ShowName', 'off');
sig(P, {'from_dv/1', 'last_dv/1'; 'last_dv/1', 'charged/1'; 'one/1', 't_on/1'; 'bus_bad/1', 't_on/2'; 't_on/1', 'after_20ms/1'; 't_on/1', 'after_50ms/1'; 'charged/1', 'ready/1'; 'after_20ms/1', 'ready/2'; 'ready/1', 'ready_or_on/1'; 'last_on/1', 'ready_or_on/2'});
sig(P, {'no_fail/1', 'on_state/1'; 'ready_or_on/1', 'on_state/2'; 'bus_good/1', 'on_state/3'; 'on_state/1', 'last_on/1'; 'last_on/1', 'not_on/1'; 'after_50ms/1', 'too_late/1'; 'not_on/1', 'too_late/2'; 'too_late/1', 'PRE_FAIL/1'; 'keep_fail/1', 'PRE_FAIL/2'; 'PRE_FAIL/1', 'keep_fail/1'; 'PRE_FAIL/1', 'FAIL_01/1'; 'FAIL_01/1', 'log_fail/1'; 'keep_fail/1', 'no_fail/1'});
set_param([P '/wait_10ms'], 'Position', [582 710 638 742]);  K.way(P, 'bus_good/1', 'bus_bad/1', [458 440; 458 482; 385 482; 385 510]);
sig(P, {'on_state/1', 'wait_10ms/1'; 'on_state/1', 'K2_on/1'; 'wait_10ms/1', 'K2_on/2'; 'on_state/1', 'run_ab/1'; 'wait_10ms/1', 'run_ab/2'; 'run_ab/1', 'RUN_01/1'; 'RUN_01/1', 'RUN_AB/1'; 'K2_on/1', 'K2_01/1'; 'K2_01/1', 'to_K2/1'; 'K2_01/1', 'log_K2/1'; 'bus_good/1', 'KP_on/1'; 'no_fail/1', 'KP_on/2'; 'KP_on/1', 'KP_01/1'; 'KP_01/1', 'to_KP/1'; 'KP_01/1', 'log_KP/1'});
sig(P, {'from_K2/1', 'Relay_Driver_2/1'; 'from_KP/1', 'Relay_Driver_P/1'});  net(P, 'Relay_Driver_2.R1', 'K2.L1');  net(P, 'Relay_Driver_P.R1', 'K_PRE.L1');
msk(P, '[N3] Says when the bus is ready (BUS_OK), charges the second rail through R_PRE, closes K2 and releases the converters A and B (RUN_AB). A short circuit on this rail ends in PRE_FAIL.', { ...
    'Release of the bus', '', '', ''
    'V_on', 'Converters may start above', 'V', 'Bus.V_on'
    'V_set', 'The set point of topic 3 must be above', 'V', 'Bus.V_set'
    'V_off', 'Converters stop below', 'V', 'Bus.V_off'
    'Pre-charge of the second rail', '', '', ''
    'R_pre', 'Pre-charge resistor R_PRE', 'ohm', 'Bus.R_pre'
    'dV_pre', 'Charged, when the difference is below', 'V', 'Bus.dV_pre'
    't_pre', 'K2 closes not before', 's', 'Bus.t_pre'
    't_fail', 'Not charged by now: PRE_FAIL', 's', 'Bus.t_fail'
    't_run', 'From K2 to RUN_AB, and from RUN_AB off to K2 open', 's', 'Bus.t_run'
    'Contacts and diode', '', '', ''
    'R_K', 'Closed contact', 'ohm', 'Bus.R_K'
    'G_K', 'Open contact', 'S', 'Bus.G_K'
    'V_f', 'D_K, forward voltage', 'V', 'Pfc.V_f'
    'R_f', 'D_K, resistance', 'ohm', 'Pfc.R_f'
    'Start values and test', '', '', ''
    'on_0', '1 = everything is already on at t = 0', '-', 'Bus.on_0'
    'R_short', 'Test: load on the second rail, 0.1 = short circuit', 'ohm', 'Bus.R_short'
    'Steps', '', '', ''
    'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'
    'Ts_log', 'Step of the stored signals', 's', 'SimCtrl.Ts_log'
    'Ts_ctrl', 'Step of the logic', 's', 'SimCtrl.Ts_ctrl'});

% ---- [N4] measuring the bus voltage
P = sub(T, 'N4_Bus_Sensing', [900 230 1040 330], 'green');
port(P, 'BUS', 'Left', 40, 40);  port(P, 'PGND', 'Left', 40, 260);
b(P, 'res', 'R_H', 150, 90, 'R', 'Bus.R_H', 'Orientation', 'down');  b(P, 'res', 'R_LO', 150, 200, 'R', 'Bus.R_Lo*Bus.k_err', 'Orientation', 'down');  b(P, 'cap', 'C_F', 260, 200, 'c', 'Bus.C_F', 'r', 'Bus.R_K', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'Down.V_bus0*Bus.k_div', 'Orientation', 'down');  b(P, 'vsens', 'V_TAP', 370, 200, 'Orientation', 'down');
net(P, 'BUS', 'R_H.L1');  net(P, 'R_H.R1', 'R_LO.L1', 'C_F.L1', 'V_TAP.L1');  net(P, 'PGND', 'R_LO.R1', 'C_F.R1', 'V_TAP.R2');
b(P, 'p2s', 'PS2S_tap', 60, 380, 'Unit', 'V');  net(P, 'V_TAP.R1', 'PS2S_tap.L1');  b(P, 'delay', 'last_tap', 140, 380, sim{:}, 'InitialCondition', 'Down.V_bus0*Bus.k_div');  b(P, 'out', 'v_tap', 1060, 320);
b(P, 'dfilt', 'isolated_amp', 250, 380, 'Numerator', 'Bus.a_iso', 'Denominator', '[1 Bus.a_iso-1]', 'InitialStates', 'Down.V_bus0*Bus.k_div/Bus.a_iso', sim{:});  set_param([P '/isolated_amp'], 'Position', [220 360 280 400]);  b(P, 'gain', 'diff_amp', 360, 380, 'Gain', 'Bus.K_a');  b(P, 'dfilt', 'filter_33us', 470, 380, 'Numerator', 'Bus.a_adc', 'Denominator', '[1 Bus.a_adc-1]', 'InitialStates', 'Down.V_bus0*Bus.k_div*Bus.K_a/Bus.a_adc', sim{:});
b(P, 'sat', 'adc_range', 580, 380, 'UpperLimit', 'Bus.V_ref', 'LowerLimit', '0');  b(P, 'zoh', 'sample', 670, 380, ctl{:});  b(P, 'quant', 'adc_12bit', 760, 380, 'QuantizationInterval', 'Bus.LSB');  b(P, 'gain', 'to_volts', 860, 380, 'Gain', 'Bus.K_back');  b(P, 'out', 'v_bus_m', 1060, 380);  b(P, 'log', 'log_tap', 1070, 270, 'VariableName', 'v_tap', fast{:});
sig(P, {'PS2S_tap/1', 'last_tap/1'; 'last_tap/1', 'v_tap/1'; 'last_tap/1', 'log_tap/1'; 'last_tap/1', 'isolated_amp/1'; 'isolated_amp/1', 'diff_amp/1'; 'diff_amp/1', 'filter_33us/1'; 'filter_33us/1', 'adc_range/1'; 'adc_range/1', 'sample/1'; 'sample/1', 'adc_12bit/1'; 'adc_12bit/1', 'to_volts/1'; 'to_volts/1', 'v_bus_m/1'});
msk(P, '[N4] Divider with filter. The tap goes straight to the comparator on the mains side, and through the isolated amplifier and a 12-bit converter to the controller on the isolated side.', { ...
    'Divider', '', '', ''
    'R_H_', 'Upper resistor, three in series', 'ohm', 'Bus.R_H'
    'R_Lo', 'Lower resistor', 'ohm', 'Bus.R_Lo'
    'C_F_', 'Filter capacitor at the tap', 'F', 'Bus.C_F'
    'R_K', 'Series resistance of this capacitor', 'ohm', 'Bus.R_K'
    'k_div', 'Ratio of the divider', 'V/V', 'Bus.k_div'
    'k_err', 'Test: real ratio by nominal ratio', '-', 'Bus.k_err'
    'Isolated amplifier and filter', '', '', ''
    'a_iso', 'Isolated amplifier: share taken over in one step', '-', 'Bus.a_iso'
    'K_a', 'Second amplifier', 'V/V', 'Bus.K_a'
    'a_adc', 'Filter 33 us: share taken over in one step', '-', 'Bus.a_adc'
    'Converter', '', '', ''
    'V_ref', 'Range', 'V', 'Bus.V_ref'
    'LSB', 'Smallest step', 'V', 'Bus.LSB'
    'K_back', 'Scale in the program', 'V/V', 'Bus.K_back'
    'Start value and steps', '', '', ''
    'V_bus0', 'Bus voltage at t = 0', 'V', 'Down.V_bus0'
    'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'
    'Ts_log', 'Step of the stored signals', 's', 'SimCtrl.Ts_log'
    'Ts_ctrl', 'Sample time of the converter', 's', 'SimCtrl.Ts_ctrl'});

% ---- [N5] overvoltage trip and safe discharge
P = sub(T, 'N5_OVP_Discharge', [400 220 540 390], 'grey');
port(P, 'BUS', 'Left', 40, 40);  port(P, 'PGND', 'Left', 40, 280);
b(P, 'res', 'R_BL', 140, 160, 'R', 'Bus.R_bl', 'Orientation', 'down');  b(P, 'res', 'R_DIS', 300, 90, 'R', 'Bus.R_dis', 'Orientation', 'down');  b(P, 'isens', 'I_DIS', 300, 160, 'Orientation', 'down');  b(P, 'fet', 'Q_DIS', 300, 230, 'Rds', 'Bus.R_Q', 'Vth', 'Bus.V_th', 'Goff', 'Bus.G_Q', 'diode_Vf', 'Pfc.V_bd', 'diode_Ron', 'Pfc.R_bd', 'diode_Goff', 'Bus.G_Q');
net(P, 'BUS', 'R_BL.L1', 'R_DIS.L1');  net(P, 'R_DIS.R1', 'I_DIS.L1');  net(P, 'I_DIS.R2', 'Q_DIS.R1');  net(P, 'PGND', 'R_BL.R1', 'Q_DIS.R2');  b(P, 'p2s', 'PS2S_iD', 420, 130, 'Unit', 'A');  net(P, 'I_DIS.R1', 'PS2S_iD.L1');  b(P, 'log', 'log_iD', 520, 130, 'VariableName', 'i_dis', fast{:});  sig(P, {'PS2S_iD/1', 'log_iD/1'});
b(P, 'in', 'v_tap', 40, 380);  b(P, 'in', 'TRIP', 40, 480);  b(P, 'in', 'PFC_EN', 40, 540);  b(P, 'in', 'AC_OK', 40, 640);  b(P, 'in', 'BUS_OK', 40, 760);
b(P, 'cmp', 'over_430V', 140, 380, 'relop', '>', 'const', 'Bus.V_cmp');  b(P, 'ndelay', 'trip_delay', 240, 380, 'DelayLength', 'Bus.n_trip', sim{:});  b(P, 'or2', 'latch', 330, 390);  b(P, 'delay', 'keep', 330, 450, sim{:}, 'Orientation', 'left');  b(P, 'conv', 'TRIP_01', 420, 390);  b(P, 'log', 'log_trip', 520, 340, 'VariableName', 'TRIP_BUS', fast{:});
b(P, 'or2', 'any_stop', 510, 440);  b(P, 'conv', 'STOP_01', 600, 440);  b(P, 'out', 'TRIP_ALL', 760, 440);  b(P, 'not', 'no_stop', 600, 510);  b(P, 'and2', 'run_ok', 680, 530);  b(P, 'conv', 'RUN_01', 760, 530);  b(P, 'out', 'PFC_RUN', 860, 530);
sig(P, {'v_tap/1', 'over_430V/1'; 'over_430V/1', 'trip_delay/1'; 'trip_delay/1', 'latch/1'; 'keep/1', 'latch/2'; 'latch/1', 'keep/1'; 'latch/1', 'TRIP_01/1'; 'TRIP_01/1', 'log_trip/1'; 'latch/1', 'any_stop/1'; 'TRIP/1', 'any_stop/2'; 'any_stop/1', 'STOP_01/1'; 'STOP_01/1', 'TRIP_ALL/1'; 'any_stop/1', 'no_stop/1'; 'no_stop/1', 'run_ok/1'; 'PFC_EN/1', 'run_ok/2'; 'run_ok/1', 'RUN_01/1'; 'RUN_01/1', 'PFC_RUN/1'});
K.one(P, 'one', 140, 600);  K.dti(P, 't_off', 240, 620, 'level');  b(P, 'cmp', 'after_300ms', 340, 620, 'relop', '>', 'const', 'Bus.t_wait');  b(P, 'const', 'fitted', 340, 680, 'Value', 'Bus.use_dis', 'BackgroundColor', grey);  b(P, 'not', 'loads_off', 340, 760);  b(P, 'cmp', 'below_3s', 340, 840, 'relop', '<', 'const', 'Bus.t_dis');  b(P, 'and4', 'dis_on', 460, 720);
b(P, 'conv', 'DIS_01', 560, 720);  K.dti(P, 't_dis', 560, 840, 'level');  b(P, 'gain', 'Gate_Driver_D', 660, 660, 'Gain', 'Bus.V_gate');  b(P, 's2p', 'S2PS_gD', 750, 660, 'Unit', 'V');  b(P, 'out', 'DIS_ON', 860, 720);
sig(P, {'one/1', 't_off/1'; 'AC_OK/1', 't_off/2'; 't_off/1', 'after_300ms/1'; 'BUS_OK/1', 'loads_off/1'; 'after_300ms/1', 'dis_on/1'; 'fitted/1', 'dis_on/2'; 'loads_off/1', 'dis_on/3'; 'below_3s/1', 'dis_on/4'; 'dis_on/1', 'DIS_01/1'; 'DIS_01/1', 't_dis/1'; 'AC_OK/1', 't_dis/2'; 't_dis/1', 'below_3s/1'; 'DIS_01/1', 'Gate_Driver_D/1'; 'Gate_Driver_D/1', 'S2PS_gD/1'; 'DIS_01/1', 'DIS_ON/1'});  net(P, 'S2PS_gD.R1', 'Q_DIS.L1');
msk(P, '[N5] Comparator at 430 V with a latch, stop signal for all converters, bleeder R_BL and the active discharge R_DIS with Q_DIS after the mains is gone.', { ...
    'Overvoltage trip', '', '', ''
    'V_cmp', 'Level at the tap of the divider, 430 V at the bus', 'V', 'Bus.V_cmp'
    'n_trip', 'Delay of comparator, logic and driver in solver steps', '-', 'Bus.n_trip'
    'Bleeder and active discharge', '', '', ''
    'R_bl', 'Bleeder R_BL, two in series', 'ohm', 'Bus.R_bl'
    'R_dis_', 'Discharge resistor R_DIS', 'ohm', 'Bus.R_dis'
    't_wait', 'Mains missing before the discharge starts', 's', 'Bus.t_wait'
    't_dis_', 'Longest time of the discharge', 's', 'Bus.t_dis'
    'use_dis', '1 = active discharge fitted', '-', 'Bus.use_dis'
    'MOSFET Q_DIS', '', '', ''
    'V_gate', 'Gate voltage', 'V', 'Bus.V_gate'
    'V_th', 'The MOSFET conducts above this gate voltage', 'V', 'Bus.V_th'
    'R_Q', 'On-resistance', 'ohm', 'Bus.R_Q'
    'G_Q', 'Blocking MOSFET', 'S', 'Bus.G_Q'
    'V_bd', 'Body diode, forward voltage', 'V', 'Pfc.V_bd'
    'R_bd', 'Body diode, resistance', 'ohm', 'Pfc.R_bd'
    'Steps', '', '', ''
    'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'
    'Ts_log', 'Step of the stored signals', 's', 'SimCtrl.Ts_log'
    'Ts_ctrl', 'Step of the timers', 's', 'SimCtrl.Ts_ctrl'});

% ---- [N6] input filters of further converters
P = sub(T, 'N6_Converter_Filters', [900 440 1040 560], 'orange');
port(P, 'BUS2', 'Left', 40, 60);  port(P, 'PGND', 'Left', 40, 520);
for q = {'A', 60, 'P_A'; 'B', 320, 'P_B'}'
    y = q{2};  port(P, q{1}, 'Right', 860, y);
    b(P, 'ind', ['L_F' q{1}], 160, y, 'l', 'Bus.L_f', 'r', 'Bus.R_f');  b(P, 'isens', ['I_' q{1}], 280, y);  b(P, 'cap', ['C_F' q{1}], 400, y + 90, 'c', 'Bus.C_f', 'r', 'Bus.ESR_f', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'Bus.V_out0', 'Orientation', 'down');
    b(P, 'res', ['R_D' q{1}], 520, y + 50, 'R', 'Bus.R_d*Bus.use_d + Bus.R_no*(1 - Bus.use_d)', 'Orientation', 'down');  b(P, 'cap', ['C_D' q{1}], 520, y + 130, 'c', 'Bus.C_d', 'r', 'Bus.ESR_f', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'Bus.V_out0', 'Orientation', 'down');  b(P, 'vsens', ['V_' q{1}], 640, y + 90, 'Orientation', 'down');
    net(P, 'BUS2', ['L_F' q{1} '.L1']);  net(P, ['L_F' q{1} '.R1'], ['I_' q{1} '.L1']);  net(P, ['I_' q{1} '.R2'], ['C_F' q{1} '.L1'], ['R_D' q{1} '.L1'], ['V_' q{1} '.L1'], q{1});  net(P, ['R_D' q{1} '.R1'], ['C_D' q{1} '.L1']);  net(P, ['C_D' q{1} '.R1'], ['V_' q{1} '.R2']);
    b(P, 'p2s', ['PS2S_i' q{1}], 280, y + 110, 'Unit', 'A');  b(P, 'p2s', ['PS2S_v' q{1}], 760, y + 90, 'Unit', 'V');  net(P, ['I_' q{1} '.R1'], ['PS2S_i' q{1} '.L1']);  net(P, ['V_' q{1} '.R1'], ['PS2S_v' q{1} '.L1']);
    b(P, 'log', ['log_i' q{1}], 280, y + 160, 'VariableName', ['i_F' q{1}], fast{:});  b(P, 'log', ['log_v' q{1}], 860, y + 90, 'VariableName', ['v_' q{1}], fast{:});  sig(P, {['PS2S_i' q{1} '/1'], ['log_i' q{1} '/1']; ['PS2S_v' q{1} '/1'], ['log_v' q{1} '/1']});
end
rail(P, 'PGND', 460, {'C_FB', 'RConn', 'C_DB', 'RConn'; 'C_FA', 'RConn', 'C_DA', 'RConn'}, 24);
msk(P, '[N6] Input filters of the converters A (topic 6) and B (topic 9), each with a damping branch R_D and C_D. Without this branch the constant power of the converter makes the filter oscillate.', { ...
    'Filter, the same for A and B', '', '', ''
    'L_f', 'Choke, inductance', 'H', 'Bus.L_f'
    'R_f', 'Choke, resistance', 'ohm', 'Bus.R_f'
    'C_f', 'Filter capacitor', 'F', 'Bus.C_f'
    'ESR_f', 'Series resistance of the capacitors', 'ohm', 'Bus.ESR_f'
    'Damping branch', '', '', ''
    'R_d', 'Damping resistor', 'ohm', 'Bus.R_d'
    'C_d', 'Damping capacitor', 'F', 'Bus.C_d'
    'use_d', '1 = damping branch fitted, 0 = left out', '-', 'Bus.use_d'
    'R_no', 'Resistor in place of R_D when it is left out', 'ohm', 'Bus.R_no'
    'Start value and step', '', '', ''
    'V_out0', 'Voltage of the capacitors at t = 0', 'V', 'Bus.V_out0'
    'Ts_log', 'Step of the stored signals', 's', 'SimCtrl.Ts_log'});

% ---- wiring of topic 4: rails for the power, named tags for the signals
port(T, 'BUS', 'Left', 60, 30);  port(T, 'PGND', 'Left', 60, 620);  port(T, 'BUS_LLC', 'Right', 1260, 30);  port(T, 'A', 'Right', 1260, 460);  port(T, 'B', 'Right', 1260, 520);
h = @(p, s, k) get_param(getfield(get_param([T '/' p], 'PortHandles'), s, {k}), 'Position'); %#ok<GFLD>
pin = @(p) get_param([getfield(get_param([T '/' p], 'PortHandles'), 'LConn') getfield(get_param([T '/' p], 'PortHandles'), 'RConn')], 'Position'); %#ok<GFLD>
pr = pin('BUS');  pp = pin('PGND');  pl = pin('BUS_LLC');  x = [200 250];  xr = [730 760];                    % two rails on the left, two on the right
first = true;
for r = {'N1_Bus_Capacitor', 'N5_OVP_Discharge', 'N3_Precharge_Release'}                                           % each line starts at the corner of the one before
    a = h(r{1}, 'LConn', 1);  c = h(r{1}, 'LConn', 2);
    if first, add_line(T, [pr; x(1) pr(2); x(1) a(2); a]);  add_line(T, [pp; x(2) pp(2); x(2) c(2); c]);  first = false;
    else, add_line(T, [x(1) ya; x(1) a(2); a]);  add_line(T, [x(2) pp(2); x(2) c(2); c]); end,  ya = a(2);
end
a = h('N4_Bus_Sensing', 'LConn', 1);  c = h('N4_Bus_Sensing', 'LConn', 2);  add_line(T, [x(1) pr(2); xr(1) pr(2); xr(1) a(2); a]);  add_line(T, [xr(1) pr(2); pl]);  add_line(T, [x(2) pp(2); xr(2) pp(2); xr(2) c(2); c]);
a = h('N3_Precharge_Release', 'RConn', 1);  c = h('N6_Converter_Filters', 'LConn', 1);  e = h('N6_Converter_Filters', 'LConn', 2);  add_line(T, [a; 675 a(2); 675 c(2); c]);  add_line(T, [xr(2) pp(2); xr(2) e(2); e]);
for q = {'A', 1, 1160; 'B', 2, 1130}', a = h('N6_Converter_Filters', 'RConn', q{2});  c = pin(q{1});  add_line(T, [a; q{3} a(2); q{3} c(2); c]); end
ins = {'V_ref', 'TRIP', 'PFC_EN', 'AC_OK'};
for k = 1:4, b(T, 'in', ins{k}, 60, 680 + 40*k);  w = h(ins{k}, 'Outport', 1);  b(T, 'goto', ['to_' ins{k}], w(1) + 80, w(2), 'GotoTag', ins{k}, 'ShowName', 'off');  sig(T, {[ins{k} '/1'], ['to_' ins{k} '/1']}); end
S = find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'RegExp', 'on', 'BlockType', 'SubSystem', 'Name', '^N\d_')';
for s = S
    n = get_param(s{1}, 'Name');
    for k = 1:numel(get_param(s{1}, 'PortHandles').Inport)
        t = get_param(find_system(s{1}, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'BlockType', 'Inport', 'Port', num2str(k)), 'Name');  w = h(n, 'Inport', k);  f = sprintf('%s_in%d', n(1:2), k);
        b(T, 'from', f, w(1) - 62, w(2), 'GotoTag', t{1}, 'ShowName', 'off');  sig(T, {[f '/1'], sprintf('%s/%d', n, k)});
    end
    for k = 1:numel(get_param(s{1}, 'PortHandles').Outport)
        t = get_param(find_system(s{1}, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'BlockType', 'Outport', 'Port', num2str(k)), 'Name');  w = h(n, 'Outport', k);  f = sprintf('%s_out%d', n(1:2), k);
        b(T, 'goto', f, w(1) + 62, w(2), 'GotoTag', t{1}, 'ShowName', 'off');  sig(T, {sprintf('%s/%d', n, k), [f '/1']});
    end
end
outs = {'v_bus_m', 'BUS_OK', 'RUN_AB', 'PFC_RUN', 'TRIP_ALL', 'DIS_ON', 'T_cap', 'i_C'};
for k = 1:8, xo = 560 + 230*mod(k - 1, 3);  yo = 720 + 50*floor((k - 1)/3);  b(T, 'from', ['out_' outs{k}], xo, yo, 'GotoTag', outs{k}, 'ShowName', 'off');  b(T, 'out', outs{k}, xo + 90, yo);  sig(T, {['out_' outs{k} '/1'], [outs{k} '/1']}); end

%% ------------------------------------------------ downstream stand-in: topic 5, LLC converter as a load of constant power with its ripple current
D = sub(M, 'DOWN_T05_LLC', [2020 120 2180 260], 'red');
port(D, 'BUS', 'Left', 40, 60);  port(D, 'PGND', 'Left', 40, 220);  b(D, 'in', 'BUS_OK', 40, 440);
b(D, 'vsens', 'V_IN', 180, 140, 'Orientation', 'down');  b(D, 'ccs', 'LLC_input', 380, 140, 'Orientation', 'up');  net(D, 'BUS', 'V_IN.L1', 'LLC_input.R2');  net(D, 'PGND', 'V_IN.R2', 'LLC_input.L1');  b(D, 'p2s', 'PS2S_vb', 60, 340, 'Unit', 'V');  net(D, 'V_IN.R1', 'PS2S_vb.L1');
b(D, 'delay', 'last_vb', 140, 340, sim{:}, 'InitialCondition', 'Down.V_bus0');  b(D, 'sat', 'vb_low', 230, 340, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_bus_lo');  b(D, 'clock', 't', 140, 510);  b(D, 'lut', 'P_of_t', 230, 510, 'BreakpointsForDimension1', 'Down.P_t', 'Table', 'Down.P_w');  b(D, 'product', 'P_LLC', 330, 460, 'OutDataTypeStr', 'double');
b(D, 'div', 'i_average', 430, 400);  b(D, 'stair', 'half_waves', 430, 480, 'OutValues', 'Bus.pulse', 'tsamp', 'SimCtrl.Ts_sim');  b(D, 'product', 'i_LLC', 520, 410);  b(D, 'sine', 'probe', 430, 560, 'Amplitude', 'Down.I_z', 'Frequency', '2*pi*Bus.f_z', ctl{:}, 'BackgroundColor', grey);  b(D, 'sum', 'probe_sum', 520, 560, 'Inputs', '+', 'BackgroundColor', grey);  b(D, 'sum', 'with_probe', 600, 420, 'Inputs', '++');  b(D, 's2p', 'S2PS_i', 680, 420, 'Unit', 'A');
b(D, 'log', 'log_P', 430, 620, 'VariableName', 'P_LLC', ctl{:});  b(D, 'log', 'log_probe', 620, 560, 'VariableName', 'i_probe', ctl{:});  b(D, 'log', 'log_iLLC', 640, 480, 'VariableName', 'i_LLC', fast{:});
sig(D, {'PS2S_vb/1', 'last_vb/1'; 'last_vb/1', 'vb_low/1'; 't/1', 'P_of_t/1'; 'BUS_OK/1', 'P_LLC/1'; 'P_of_t/1', 'P_LLC/2'; 'P_LLC/1', 'i_average/1'; 'vb_low/1', 'i_average/2'; 'i_average/1', 'i_LLC/1'; 'half_waves/1', 'i_LLC/2'; 'i_LLC/1', 'with_probe/1'; 'probe/1', 'probe_sum/1'; 'probe_sum/1', 'with_probe/2'; 'with_probe/1', 'S2PS_i/1'; 'P_LLC/1', 'log_P/1'; 'probe_sum/1', 'log_probe/1'; 'i_LLC/1', 'log_iLLC/1'});  net(D, 'S2PS_i.R1', 'LLC_input.R1');
msk(D, 'Stand-in for topic 5: the LLC converter, seen from the bus. It takes constant power in half sine waves while BUS_OK is 1.', { ...
    'Power', '', '', ''
    'P_t', 'Times of the power table', 's', 'Down.P_t'
    'P_w', 'Power at these times', 'W', 'Down.P_w'
    'pulse', 'Shape of the input current, average 1', '-', 'Bus.pulse'
    'Test signal for the impedance of the bus', '', '', ''
    'I_z', 'Size, 0 = off', 'A', 'Down.I_z'
    'f_z', 'Frequencies', 'Hz', 'Bus.f_z'
    'Limits and steps', '', '', ''
    'V_bus0', 'Bus voltage at t = 0', 'V', 'Down.V_bus0'
    'V_bus_lo', 'Lowest bus voltage used for the division', 'V', 'Down.V_bus_lo'
    'V_bus_hi', 'Highest bus voltage used for the division', 'V', 'Down.V_bus_hi'
    'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'
    'Ts_log', 'Step of the stored fast signal', 's', 'SimCtrl.Ts_log'
    'Ts_ctrl', 'Step of the stored slow signals', 's', 'SimCtrl.Ts_ctrl'});

%% ------------------------------------------------ downstream stand-in: topics 6 and 9, two converters with constant power behind their filters
E = sub(M, 'DOWN_T06_T09_Converters', [2020 340 2180 490], 'red');
port(E, 'PGND', 'Left', 40, 420);  b(E, 'in', 'RUN_AB', 40, 620);  b(E, 'clock', 't', 60, 720);
for q = {'A', 40, 560, 'P_tA', 'P_wA'; 'B', 240, 800, 'P_tB', 'P_wB'}'
    port(E, q{1}, 'Left', 40, q{2});  y = q{3};
    b(E, 'vsens', ['V_IN_' q{1}], 200, q{2} + 80, 'Orientation', 'down');  b(E, 'ccs', ['Load_' q{1}], 420, q{2} + 80, 'Orientation', 'up');  net(E, q{1}, ['V_IN_' q{1} '.L1'], ['Load_' q{1} '.R2']);
    b(E, 'p2s', ['PS2S_v' q{1}], 160, y - 40, 'Unit', 'V');  if q{1} == 'B', net(E, 'V_IN_B.R1', 'PS2S_vB.L1'); else, K.way(E, 'V_IN_A.R1', 'PS2S_vA.L1', [190 185; 112 185; 112 520]); end,  b(E, 'delay', ['last_v' q{1}], 240, y - 40, sim{:}, 'InitialCondition', 'Bus.V_out0');  b(E, 'sat', ['v_low_' q{1}], 330, y - 40, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_bus_lo');
    b(E, 'lut', ['P_of_t_' q{1}], 240, y + 60, 'BreakpointsForDimension1', ['Down.' q{4}], 'Table', ['Down.' q{5}]);  b(E, 'product', ['P_' q{1}], 340, y + 50, 'OutDataTypeStr', 'double');  b(E, 'div', ['i_in_' q{1}], 440, y);  b(E, 's2p', ['S2PS_i' q{1}], 530, y, 'Unit', 'A');  b(E, 'log', ['log_P' q{1}], 460, y + 80, 'VariableName', ['P_' q{1}], ctl{:});
    sig(E, {['PS2S_v' q{1} '/1'], ['last_v' q{1} '/1']; ['last_v' q{1} '/1'], ['v_low_' q{1} '/1']; 't/1', ['P_of_t_' q{1} '/1']; 'RUN_AB/1', ['P_' q{1} '/1']; ['P_of_t_' q{1} '/1'], ['P_' q{1} '/2']; ['P_' q{1} '/1'], ['i_in_' q{1} '/1']; ['v_low_' q{1} '/1'], ['i_in_' q{1} '/2']; ['i_in_' q{1} '/1'], ['S2PS_i' q{1} '/1']; ['P_' q{1} '/1'], ['log_P' q{1} '/1']});  net(E, ['S2PS_i' q{1} '.R1'], ['Load_' q{1} '.R1']);
end
rail(E, 'PGND', 300, {'V_IN_B', 'RConn', 'Load_B', 'LConn'; 'V_IN_A', 'RConn', 'Load_A', 'LConn'}, 20);
msk(E, 'Stand-in for topic 6 (converter A) and topic 9 (converter B). Each takes constant power while RUN_AB is 1; negative power feeds energy back into the bus.', { ...
    'Converter A', '', '', ''
    'P_tA', 'Times of the power table', 's', 'Down.P_tA'
    'P_wA', 'Power at these times', 'W', 'Down.P_wA'
    'Converter B', '', '', ''
    'P_tB', 'Times of the power table', 's', 'Down.P_tB'
    'P_wB', 'Power at these times', 'W', 'Down.P_wB'
    'Limits and steps', '', '', ''
    'V_out0', 'Voltage at t = 0', 'V', 'Bus.V_out0'
    'V_bus_lo', 'Lowest voltage used for the division', 'V', 'Down.V_bus_lo'
    'V_bus_hi', 'Highest voltage used for the division', 'V', 'Down.V_bus_hi'
    'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'
    'Ts_ctrl', 'Step of the stored signals', 's', 'SimCtrl.Ts_ctrl'});

%% ------------------------------------------------ top level
m = Simulink.Mask.create(T);  m.Type = M;  m.Description = 'Topic 4. Open it to see the six subsystems [N1] to [N6]; every value is in their masks.';  m.Display = 'disp(''TOPIC 4'')';  m.IconOpaque = 'opaque-with-ports';
G = [M '/UP_Utility_Grid'];  Q = [M '/T01_AC_Mains_Input'];  R = [M '/T02_AC_DC_Front_End'];  F = [M '/T03_PFC_Stage'];
at = @(b_, s, k) get_param(getfield(get_param(b_, 'PortHandles'), s, {k}), 'Position'); %#ok<GFLD>
for k = 1:3, u = at(G, 'RConn', k);  w = at(Q, 'LConn', k);  xk = 185 + 12*k;  add_line(M, [u; xk u(2); xk w(2); w]);  if k == 3, pe = [xk w(2)]; end, end
xx = [533 546];
for k = 1:2, u = at(Q, 'RConn', k);  w = at(R, 'LConn', k);  add_line(M, [u; xx(k) u(2); xx(k) w(2); w]);  z = at(F, 'LConn', 2 + k);  add_line(M, [xx(k) w(2); xx(k) 545+14*k; 1055-14*k 545+14*k; 1055-14*k z(2); z]); end
w = at(R, 'LConn', 3);  add_line(M, [pe; pe(1) 480; 559 480; 559 w(2); w]);
for k = 1:2, u = at(R, 'RConn', k);  w = at(F, 'LConn', k);  xk = 922 + 15*k;  add_line(M, [u; xk u(2); xk w(2); w]); end
u = at(F, 'RConn', 1);  w = at(T, 'LConn', 1);  add_line(M, [u; 1412 u(2); 1412 w(2); w]);  u = at(R, 'RConn', 2);  w = at(T, 'LConn', 2);  add_line(M, [952 u(2); 952 80; 1428 80; 1428 w(2); w]);
u = at(T, 'RConn', 1);  w = at(D, 'LConn', 1);  add_line(M, [u; 1889 u(2); 1889 w(2); w]);  w = at(D, 'LConn', 2);  add_line(M, [1428 80; 1903 80; 1903 w(2); w]);
for k = 1:2, u = at(T, 'RConn', 1 + k);  w = at(E, 'LConn', 1 + k);  xk = 1889 - 14*k;  add_line(M, [u; xk u(2); xk w(2); w]); end
z = at(D, 'LConn', 2);  w = at(E, 'LConn', 1);  add_line(M, [1903 z(2); 1903 w(2); w]);
for q = {'v_ac', Q, 1; 'V_RMS', Q, 2; 'AC_OK', Q, 3; 'K1_ON', Q, 4; 'PFC_EN', Q, 5; 'i_ac', Q, 6; 'v_rect', R, 1; 'PF', R, 2; 'THD', R, 3; ...
         'v_bus', F, 1; 'i_L', F, 2; 'd', F, 3; 'V_ref', F, 4; 'P_cmd', F, 5; 'TRIP', F, 6; 'GATE_EN', F, 7; 'T_junction', F, 8; ...
         'v_bus_m', T, 1; 'BUS_OK', T, 2; 'RUN_AB', T, 3; 'PFC_RUN', T, 4; 'TRIP_ALL', T, 5; 'DIS_ON', T, 6; 'T_cap', T, 7; 'i_C', T, 8}'
    u = at(q{2}, 'Outport', q{3});  b(M, 'goto', ['to_' q{1}], u(1) + 58, u(2), 'GotoTag', q{1}, 'ShowName', 'off');  w = at([M '/to_' q{1}], 'Inport', 1);  add_line(M, [u; w]);
end
for q = {R, 1, 'v_ac'; R, 2, 'AC_OK'; F, 1, 'v_rect'; F, 2, 'PFC_RUN'; F, 3, 'V_RMS'; T, 1, 'V_ref'; T, 2, 'TRIP'; T, 3, 'PFC_EN'; T, 4, 'AC_OK'; D, 1, 'BUS_OK'; E, 1, 'RUN_AB'}'
    w = at(q{1}, 'Inport', q{2});  n = sprintf('in_%s_%s', extractBefore(get_param(q{1}, 'Name'), '_'), q{3});  if q{1}(1) == E(1) && strcmp(q{1}, E), n = 'in_CONV_RUN_AB'; end
    b(M, 'from', n, w(1) - 58, w(2), 'GotoTag', q{3}, 'ShowName', 'off');  u = at([M '/' n], 'Outport', 1);  add_line(M, [u; w]);
end
b(M, 'scope', 'Scope', 1290, 700);  set_param([M '/Scope'], 'Position', [2000 600 2060 960]);  cfg = get_param([M '/Scope'], 'ScopeConfiguration');  cfg.NumInputPorts = '8';  cfg.LayoutDimensions = [8 1];
names = {'v_ac', 'i_ac', 'v_bus', 'v_bus_m', 'BUS_OK', 'RUN_AB', 'i_C', 'TRIP_ALL'};
for k = 1:8, w = at([M '/Scope'], 'Inport', k);  b(M, 'from', ['show_' names{k}], w(1) - 90, w(2), 'GotoTag', names{k}, 'ShowName', 'off');  u = at([M '/show_' names{k}], 'Outport', 1);  add_line(M, [u; w]); end
all_ = {'v_ac', 'V_RMS', 'AC_OK', 'K1_ON', 'PFC_EN', 'i_ac', 'v_rect', 'i_L', 'v_bus', 'V_ref', 'P_cmd', 'TRIP', 'GATE_EN', 'v_bus_m', 'BUS_OK', 'RUN_AB', 'PFC_RUN', 'TRIP_ALL', 'DIS_ON', 'T_cap'};
for k = 1:20
    x = 120 + 290*floor((k - 1)/4);  y = 640 + 70*mod(k - 1, 4);  st = {'SampleTime', 'SimCtrl.Ts_ctrl'};  if any(strcmp(all_{k}, {'v_rect', 'i_L', 'v_bus'})), st = {'SampleTime', 'SimCtrl.Ts_log'}; end
    b(M, 'from', ['store_' all_{k}], x, y, 'GotoTag', all_{k}, 'ShowName', 'off');  b(M, 'log', ['log_' all_{k}], x + 110, y, 'VariableName', all_{k}, 'ShowName', 'off', st{:});  sig(M, {['store_' all_{k} '/1'], ['log_' all_{k} '/1']});
end

settings = {'Solver', 'ode1'; 'SolverType', 'Fixed-step'; 'FixedStep', 'SimCtrl.Ts_sim'; 'StopTime', 'SimCtrl.T_stop'; 'ReturnWorkspaceOutputs', 'on'; 'SimscapeLogType', 'none'
            'InitFcn', 'if ~exist(''Bus'', ''var''), init_High_Voltage_Bus; end'};
for k = 1:size(settings, 1), set_param(M, settings{k,1}, settings{k,2}); end
for l = [find_system(M, 'SearchDepth', 1, 'BlockType', 'ToWorkspace'); find_system({T; D; E}, 'LookUnderMasks', 'all', 'BlockType', 'ToWorkspace')]'      % wide enough for the name inside; the input stays where it is
    p = get_param(l{1}, 'Position');  p(3) = max(p(3), p(1) + 7*(4 + strlength(get_param(l{1}, 'VariableName'))) + 14);  set_param(l{1}, 'Position', p);
end
for l = find_system(M, 'SearchDepth', 1, 'BlockType', 'SubSystem')', set_param(l{1}, 'FontSize', 14); end      % the top level is a wide picture
for q = [{M; T; D; E}; find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^N\d_')]', K.tags(q{1});  K.place_names(q{1}); end
ln = find_system(M, 'FindAll', 'on', 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'line', 'Connected', 'off');
assert(isempty(ln), 'Loose lines in: %s', strjoin(unique(get_param(ln, 'Parent')), ', '));      % a line that ends nowhere reads as 0
n = get_param(find_system(M, 'LookUnderMasks', 'all', 'BlockType', 'ToWorkspace'), 'VariableName');  assert(numel(unique(n)) == numel(n), 'Two stored signals have the same name');
save_system(M, fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Models', [M '.slx']));
fprintf('%s built, %d blocks\n', M, numel(find_system(M, 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'block')));
end

function rail(P, port_, x, q, d)
% Ground rail at x. q: from bottom to top, the last terminal of the block on the left and of the block on the right; d: depth of the branch below them.
last = @(b_, side) get_param(getfield(get_param([P '/' b_], 'PortHandles'), side, {numel(getfield(get_param([P '/' b_], 'PortHandles'), side))}), 'Position'); %#ok<GFLD>
h = get_param([P '/' port_], 'PortHandles');  g = get_param([h.LConn h.RConn], 'Position');
for k = 1:size(q, 1)
    a = last(q{k,1}, q{k,2});  c = last(q{k,3}, q{k,4});  y = max(a(2), c(2)) + d;
    if k == 1, add_line(P, [g; x g(2); x y; a(1) y; a]); else, add_line(P, [x y0; x y; a(1) y; a]); end
    add_line(P, [x y; c(1) y; c]);  y0 = y;
end
end
