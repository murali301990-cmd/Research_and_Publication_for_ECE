function build_T03_PFC_Stage()
%BUILD_T03_PFC_STAGE  Builds Models/T03_PFC_Stage.slx: grid, the finished topics 1 and 2, topic 3, stand-in for topics 4 and 5.
%   Topics 1 and 2 are copied from Models/T02_AC_DC_Front_End.slx, so topic 3 is tested behind the real input stage and the real bridge.
%   Pfc.mode connects one power stage: 1 boost, 2 critical conduction, 3 two phases, 4 totem pole (needs Fe.mode = 0), 5 averaged boost for long runs.
%   Every value is a field of a struct from init_PFC_Stage.m and sits in a mask. Tools: model_kit.m. Running it again overwrites the .slx.
evalin('base', 'init_PFC_Stage');
M = 'T03_PFC_Stage';  U2 = 'T02_AC_DC_Front_End';  K = model_kit();
sub = K.sub;  msk = K.msk;  b = K.b;  port = K.port;  sig = K.sig;  net = K.net;  way = K.way;  grey = K.colour('grey');
for l = {'simulink', 'ee_lib', 'fl_lib', 'nesl_utility', U2}, load_system(l{1}); end
if bdIsLoaded(M), close_system(M, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');  new_system(M);  warning(ws);
link = {'R_closed', 'Pfc.R_link', 'G_open', 'Pfc.G_link'};  fet = {'Vth', 'Pfc.V_th', 'Goff', 'Pfc.G_off', 'diode_Vf', 'Pfc.V_bd', 'diode_Ron', 'Pfc.R_bd', 'diode_Goff', 'Pfc.G_off'};
dio = {'Vf', 'Pfc.V_f', 'Ron', 'Pfc.R_f'};  sim = {'SampleTime', 'SimCtrl.Ts_sim'};  fast = {'SampleTime', 'SimCtrl.Ts_log'};  ctl = {'SampleTime', 'SimCtrl.Ts_ctrl'};
drv = {'Gain', 'Pfc.V_gate', 'OutDataTypeStr', 'double'};
q_link = {'R_link', 'Closed link', 'ohm', 'Pfc.R_link'; 'G_link', 'Open link', 'S', 'Pfc.G_link'};
q_fet = {'V_gate', 'Gate voltage', 'V', 'Pfc.V_gate'; 'V_th', 'The MOSFET conducts above this gate voltage', 'V', 'Pfc.V_th'; 'G_off', 'Blocking MOSFET', 'S', 'Pfc.G_off'; 'V_bd', 'Body diode, forward voltage', 'V', 'Pfc.V_bd'; 'R_bd', 'Body diode, resistance', 'ohm', 'Pfc.R_bd'};
q_log = {'Steps', '', '', ''; 'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'; 'Ts_log', 'Step of the stored signals', 's', 'SimCtrl.Ts_log'};

%% ------------------------------------------------ upstream: grid, topics 1 and 2, copied from the finished model
add_block([U2 '/UP_Utility_Grid'], [M '/UP_Utility_Grid'], 'Position', [40 150 150 310]);
add_block([U2 '/T01_AC_Mains_Input'], [M '/T01_AC_Mains_Input'], 'Position', [240 130 420 450]);
add_block([U2 '/T02_AC_DC_Front_End'], [M '/T02_AC_DC_Front_End'], 'Position', [650 130 830 450]);
for l = find_system(M, 'LookUnderMasks', 'all', 'BlockType', 'ToWorkspace')', set_param(l{1}, 'SampleTime', 'SimCtrl.Ts_ctrl'); end      % their signals are stored once in a switching cycle, otherwise the memory fills up

%% ------------------------------------------------ topic 3
T = sub(M, 'T03_PFC_Stage', [1070 110 1270 490], 'red');

% ---- [N1] boost stage, switched (mode 1) or averaged (mode 5)
P = sub(T, 'N1_Boost_CCM', [400 60 540 190], 'orange');
port(P, 'RECT', 'Left', 40, 140);  port(P, 'PGND', 'Left', 40, 330);  port(P, 'BUS', 'Right', 960, 140);
b(P, 'diode', 'D6', 460, 50, 'Vf', 'Pfc.Vf_D6', 'Ron', 'Pfc.R_D6');
b(P, 'nlind', 'L1', 130, 140, 'parameterization_option', '3', 'Nw', 'Pfc.N_1', 'current_data', 'Pfc.i_tab', 'magnetic_flux_data', 'Pfc.phi_tab');  b(P, 'res', 'R_L1', 220, 140, 'R', 'Pfc.R_L1');  b(P, 'isens', 'I_L1', 310, 140);
b(P, 'spst', 'J11', 420, 130, link{:});  b(P, 'isens', 'I_Q1', 560, 200, 'Orientation', 'down');  b(P, 'fet', 'Q1', 560, 280, 'Rds', 'Pfc.R_on', fet{:});  b(P, 'diode', 'D5', 680, 140, dio{:});  b(P, 'isens', 'I_D5', 800, 140);
b(P, 'vsens', 'V_SW', 640, 230, 'Orientation', 'down');
b(P, 'spst', 'J12', 420, 440, link{:});  b(P, 'isens', 'I_X', 500, 450);  b(P, 'diode', 'D_AVG', 580, 450, 'Vf', 'Pfc.V_avg', 'Ron', 'Pfc.R_avg');  b(P, 'cvs', 'V_AVG', 650, 510, 'Orientation', 'down');  b(P, 'ccs', 'I_AVG', 770, 510);  b(P, 'vsens', 'V_BUS1', 880, 510, 'Orientation', 'down');
net(P, 'RECT', 'L1.L1');  net(P, 'RECT', 'D6.L1');  net(P, 'D6.R1', 'BUS');  net(P, 'L1.R1', 'R_L1.L1');  net(P, 'R_L1.R1', 'I_L1.L1');  net(P, 'I_L1.R2', 'J11.L2', 'J12.L2');
net(P, 'J11.R1', 'I_Q1.L1', 'V_SW.L1', 'D5.L1');  net(P, 'I_Q1.R2', 'Q1.R1');  net(P, 'D5.R1', 'I_D5.L1');  net(P, 'I_D5.R2', 'BUS');  net(P, 'PGND', 'Q1.R2', 'V_SW.R2');
net(P, 'J12.R1', 'I_X.L1');  net(P, 'I_X.R2', 'D_AVG.L1');  net(P, 'D_AVG.R1', 'V_AVG.L1');  net(P, 'PGND', 'V_AVG.R2', 'I_AVG.R2', 'V_BUS1.R2');  net(P, 'BUS', 'I_AVG.L1', 'V_BUS1.L1');
b(P, 'const', 'is_mode_1', 250, 220, 'Value', 'double(Pfc.mode==1)', 'BackgroundColor', grey);  b(P, 's2p', 'Link_Driver_11', 340, 220);  sig(P, {'is_mode_1/1', 'Link_Driver_11/1'});  net(P, 'Link_Driver_11.R1', 'J11.L1');
b(P, 'const', 'is_mode_5', 250, 480, 'Value', 'double(Pfc.mode==5)', 'BackgroundColor', grey);  b(P, 's2p', 'Link_Driver_12', 340, 480);  sig(P, {'is_mode_5/1', 'Link_Driver_12/1'});  net(P, 'Link_Driver_12.R1', 'J12.L1');
b(P, 'in', 'pwm', 40, 640);  b(P, 'in', 'GATE_EN', 40, 720);  b(P, 'in', 'd', 40, 800);
b(P, 'step', 'stuck', 130, 600, 'Time', 'Pfc.t_stuck', 'Before', '0', 'After', '1', sim{:});  b(P, 'or2', 'pwm_or_stuck', 220, 630);  b(P, 'and2', 'gate_Q1', 310, 650);  b(P, 'gain', 'Gate_Driver_1', 400, 650, drv{:});  b(P, 's2p', 'S2PS_g1', 480, 650, 'Unit', 'V');  b(P, 'log', 'log_g1', 490, 700, 'VariableName', 'g_Q1', fast{:});
sig(P, {'pwm/1', 'pwm_or_stuck/2'; 'stuck/1', 'pwm_or_stuck/1'; 'pwm_or_stuck/1', 'gate_Q1/1'; 'GATE_EN/1', 'gate_Q1/2'; 'gate_Q1/1', 'Gate_Driver_1/1'; 'Gate_Driver_1/1', 'S2PS_g1/1'; 'Gate_Driver_1/1', 'log_g1/1'});  net(P, 'S2PS_g1.R1', 'Q1.L1');
b(P, 'product', 'd_on', 220, 790);  b(P, 'const', 'one', 220, 740, 'Value', '1', 'BackgroundColor', grey);  b(P, 'sum', 'off_share', 310, 770, 'Inputs', '+-');
b(P, 'delay', 'hold_v', 400, 880, 'InitialCondition', 'Down.V_bus0', sim{:});  b(P, 'delay', 'hold_i', 400, 960, sim{:});  b(P, 'product', 'v_sw', 510, 800);  b(P, 'product', 'i_out', 510, 940);  b(P, 's2p', 'S2PS_v', 600, 800, 'Unit', 'V');  b(P, 's2p', 'S2PS_i', 600, 940, 'Unit', 'A');
sig(P, {'d/1', 'd_on/2'; 'GATE_EN/1', 'd_on/1'; 'one/1', 'off_share/1'; 'd_on/1', 'off_share/2'; 'off_share/1', 'v_sw/1'; 'hold_v/1', 'v_sw/2'; 'off_share/1', 'i_out/1'; 'hold_i/1', 'i_out/2'; 'v_sw/1', 'S2PS_v/1'; 'i_out/1', 'S2PS_i/1'});
net(P, 'S2PS_v.R1', 'V_AVG.R1');  net(P, 'S2PS_i.R1', 'I_AVG.R1');
b(P, 'p2s', 'PS2S_iL', 715, 660, 'Unit', 'A');  b(P, 'p2s', 'PS2S_iQ', 715, 720, 'Unit', 'A');  b(P, 'p2s', 'PS2S_iD', 715, 780, 'Unit', 'A');  b(P, 'p2s', 'PS2S_vSW', 715, 840, 'Unit', 'V');  b(P, 'p2s', 'PS2S_vB', 715, 900, 'Unit', 'V');  b(P, 'p2s', 'PS2S_iX', 715, 960, 'Unit', 'A');  net(P, 'I_X.R1', 'PS2S_iX.L1');
net(P, 'I_L1.R1', 'PS2S_iL.L1');  net(P, 'I_Q1.R1', 'PS2S_iQ.L1');  net(P, 'I_D5.R1', 'PS2S_iD.L1');  net(P, 'V_SW.R1', 'PS2S_vSW.L1');  net(P, 'V_BUS1.R1', 'PS2S_vB.L1');
b(P, 'out', 'i_1', 960, 660);  b(P, 'out', 'i_Q', 960, 720);  b(P, 'out', 'i_D', 960, 780);  b(P, 'log', 'log_v_sw', 815, 840, 'VariableName', 'v_sw', fast{:});
sig(P, {'PS2S_iL/1', 'i_1/1'; 'PS2S_iQ/1', 'i_Q/1'; 'PS2S_iD/1', 'i_D/1'; 'PS2S_vSW/1', 'log_v_sw/1'; 'PS2S_vB/1', 'hold_v/1'; 'PS2S_iX/1', 'hold_i/1'});
msk(P, '[N1] Boost stage in continuous conduction: L1, Q1, D5 (mode 1), or the same stage averaged over one switching cycle (mode 5). D6 fills the bus past the choke.', [{ ...
    'Which stage', '', '', ''
    'mode', '1 = switched, 5 = averaged', '-', 'Pfc.mode'
    'Choke L1', '', '', ''
    'N_1', 'Turns', '-', 'Pfc.N_1'
    'i_tab', 'Current points of the table', 'A', 'Pfc.i_tab'
    'phi_tab', 'Flux of one turn at these points', 'Wb', 'Pfc.phi_tab'
    'R_L1_', 'Copper resistance, hot', 'ohm', 'Pfc.R_L1'
    'Diodes D5 and D6', '', '', ''
    'V_f', 'D5, forward voltage', 'V', 'Pfc.V_f'
    'R_f', 'D5, resistance', 'ohm', 'Pfc.R_f'
    'Vf_D6', 'D6, forward voltage', 'V', 'Pfc.Vf_D6'
    'R_D6', 'D6, resistance', 'ohm', 'Pfc.R_D6'
    'MOSFET Q1', '', '', ''
    'R_on', 'On-resistance, hot', 'ohm', 'Pfc.R_on'}; q_fet; { ...
    't_stuck', 'Test: PWM stuck at 1 from this time on', 's', 'Pfc.t_stuck'
    'Averaged stage', '', '', ''
    'V_avg', 'D_AVG: forward voltage of Q1 and D5 together', 'V', 'Pfc.V_avg'
    'R_avg', 'D_AVG: resistance of Q1 and D5 together', 'ohm', 'Pfc.R_avg'
    'V_bus0', 'Bus voltage at t = 0', 'V', 'Down.V_bus0'}; q_link; q_log]);

% ---- [N2] sizing meter
P = sub(T, 'N2_Sizing_Meter', [1290 420 1430 550], 'blue');
b(P, 'in', 'i_L', 40, 80);  b(P, 'in', 'i_Q', 40, 220);  b(P, 'in', 'i_D', 40, 310);  b(P, 'step', 'meter_on', 60, 480, 'Time', 'Pfc.t_m', 'Before', '0', 'After', '1', sim{:}, 'BackgroundColor', grey);
q = {'L_sq', 'i_L', 2, 60; 'L_av', 'i_L', 1, 130; 'Q_sq', 'i_Q', 2, 210; 'D_sq', 'i_D', 2, 290; 'D_av', 'i_D', 1, 360};
b(P, 'dti', 'time_on', 280, 470, sim{:}, 'BackgroundColor', grey);  b(P, 'sat', 'T_low', 370, 470, 'UpperLimit', 'Fe.lim', 'LowerLimit', 'Pfc.T_min');  sig(P, {'meter_on/1', 'time_on/1'; 'time_on/1', 'T_low/1'});
for k = 1:5
    b(P, 'product', q{k,1}, 180, q{k,4}, 'Inputs', num2str(q{k,3} + 1));  b(P, 'dti', ['sum_' q{k,1}], 280, q{k,4}, sim{:}, 'BackgroundColor', K.colour('blue'));  b(P, 'div', ['mean_' q{k,1}], 450, q{k,4});
    for j = 1:q{k,3}, sig(P, {[q{k,2} '/1'], sprintf('%s/%d', q{k,1}, j)}); end
    sig(P, {'meter_on/1', sprintf('%s/%d', q{k,1}, q{k,3} + 1); [q{k,1} '/1'], ['sum_' q{k,1} '/1']; ['sum_' q{k,1} '/1'], ['mean_' q{k,1} '/1']; 'T_low/1', ['mean_' q{k,1} '/2']});
end
b(P, 'sqrt', 'I_L_rms', 560, 20);  b(P, 'sqrt', 'I_Q_rms', 560, 170);  b(P, 'sqrt', 'I_D_rms', 560, 260);  b(P, 'gain', 'copper_L1', 560, 70, 'Gain', 'Pfc.R_L1');  b(P, 'gain', 'switching_Q1', 560, 120, 'Gain', 'Pfc.k_sw');  b(P, 'gain', 'channel_Q1', 560, 215, 'Gain', 'Pfc.R_on');
b(P, 'gain', 'slope_D5', 560, 310, 'Gain', 'Pfc.R_f');  b(P, 'gain', 'threshold_D5', 560, 360, 'Gain', 'Pfc.V_f');  b(P, 'const', 'charge_Q1', 560, 420, 'Value', 'Pfc.P_cap');  b(P, 'const', 'T_heatsink', 760, 420, 'Value', 'Pfc.T_hs');
b(P, 'sum', 'P_Q1', 680, 170, 'Inputs', '+++');  b(P, 'sum', 'P_D5', 680, 330, 'Inputs', '++');  b(P, 'gain', 'rise_Q1', 760, 170, 'Gain', 'Pfc.R_thQ');  b(P, 'gain', 'rise_D5', 760, 330, 'Gain', 'Pfc.R_thD');  b(P, 'sum', 'T_Q1', 850, 200, 'Inputs', '++');  b(P, 'sum', 'T_D5', 850, 350, 'Inputs', '++');
sig(P, {'mean_L_sq/1', 'I_L_rms/1'; 'mean_L_sq/1', 'copper_L1/1'; 'mean_L_av/1', 'switching_Q1/1'; 'mean_Q_sq/1', 'I_Q_rms/1'; 'mean_Q_sq/1', 'channel_Q1/1'; 'mean_D_sq/1', 'I_D_rms/1'; 'mean_D_sq/1', 'slope_D5/1'; 'mean_D_av/1', 'threshold_D5/1'});
sig(P, {'switching_Q1/1', 'P_Q1/1'; 'channel_Q1/1', 'P_Q1/2'; 'slope_D5/1', 'P_D5/1'; 'threshold_D5/1', 'P_D5/2'; 'P_Q1/1', 'rise_Q1/1'; 'P_D5/1', 'rise_D5/1'; 'rise_Q1/1', 'T_Q1/1'; 'rise_D5/1', 'T_D5/1'; 'T_heatsink/1', 'T_D5/2'});  way(P, 'charge_Q1/1', 'P_Q1/3', 606);  way(P, 'T_heatsink/1', 'T_Q1/2', 826);
b(P, 'lut', 'flux_L1', 180, 560, 'BreakpointsForDimension1', 'Pfc.i_tab', 'Table', 'Pfc.B_tab', 'BackgroundColor', K.colour('blue'));  b(P, 'log', 'log_B', 290, 560, 'VariableName', 'B_L1', fast{:});  sig(P, {'i_L/1', 'flux_L1/1'; 'flux_L1/1', 'log_B/1'});
for w = {'I_L_rms', 660, 20; 'I_Q_rms', 660, 100; 'I_D_rms', 660, 260; 'copper_L1', 660, 60; 'P_Q1', 780, 110; 'P_D5', 780, 280; 'T_D5', 950, 350}', b(P, 'log', ['log_' w{1}], w{2}, w{3}, 'VariableName', w{1}, ctl{:});  sig(P, {[w{1} '/1'], ['log_' w{1} '/1']}); end
b(P, 'out', 'T_junction', 960, 200);  sig(P, {'T_Q1/1', 'T_junction/1'});
msk(P, '[N2] Sizing meter: RMS and average currents of L1, Q1 and D5, their heat, the junction temperatures and the flux in the core. Valid in mode 1.', { ...
    'Averaging', '', '', ''
    't_m', 'The meter starts at', 's', 'Pfc.t_m'
    'T_min', 'Smallest time used for the division', 's', 'Pfc.T_min'
    'lim', 'Upper limit, never reached', '-', 'Fe.lim'
    'Choke L1', '', '', ''
    'R_L1', 'Copper resistance, hot', 'ohm', 'Pfc.R_L1'
    'i_tab', 'Current points of the table', 'A', 'Pfc.i_tab'
    'B_tab', 'Flux density at these points', 'T', 'Pfc.B_tab'
    'MOSFET Q1', '', '', ''
    'R_on', 'On-resistance, hot', 'ohm', 'Pfc.R_on'
    'k_sw', 'Switching loss for each ampere of average current', 'W/A', 'Pfc.k_sw'
    'P_cap', 'Loss of the output capacitances', 'W', 'Pfc.P_cap'
    'R_thQ', 'Junction to heatsink with pad', 'K/W', 'Pfc.R_thQ'
    'Diode D5', '', '', ''
    'V_f', 'Forward voltage', 'V', 'Pfc.V_f'
    'R_f', 'Resistance', 'ohm', 'Pfc.R_f'
    'R_thD', 'Junction to heatsink with pad', 'K/W', 'Pfc.R_thD'
    'Temperature and steps', '', '', ''
    'T_hs', 'Heatsink', 'C', 'Pfc.T_hs'
    'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'
    'Ts_log', 'Step of the stored fast signals', 's', 'SimCtrl.Ts_log'
    'Ts_ctrl', 'Step of the stored slow signals', 's', 'SimCtrl.Ts_ctrl'});

% ---- [N3] critical conduction
P = sub(T, 'N3_Critical_Conduction', [400 250 540 350], 'orange');
port(P, 'RECT', 'Left', 40, 140);  port(P, 'PGND', 'Left', 40, 300);  port(P, 'BUS', 'Right', 860, 140);
b(P, 'spst', 'J3', 150, 130, link{:});  b(P, 'ind', 'L3', 260, 140, 'l', 'Pfc.L_3', 'r', 'Pfc.R_L3');  b(P, 'isens', 'I_L3', 370, 140);  b(P, 'fet', 'Q3', 510, 230, 'Rds', 'Pfc.R_on', fet{:});  b(P, 'diode', 'D3', 650, 140, dio{:});
net(P, 'RECT', 'J3.L2');  net(P, 'J3.R1', 'L3.L1');  net(P, 'L3.R1', 'I_L3.L1');  net(P, 'I_L3.R2', 'Q3.R1', 'D3.L1');  net(P, 'D3.R1', 'BUS');  net(P, 'PGND', 'Q3.R2');
b(P, 'const', 'is_mode_2', 60, 50, 'Value', 'double(Pfc.mode==2)', 'BackgroundColor', grey);  b(P, 's2p', 'Link_Driver_3', 150, 50);  sig(P, {'is_mode_2/1', 'Link_Driver_3/1'});  net(P, 'Link_Driver_3.R1', 'J3.L1');
b(P, 'in', 'g', 40, 440);  b(P, 'in', 'GATE_EN', 40, 600);  b(P, 'p2s', 'PS2S_i3', 60, 520, 'Unit', 'A');  b(P, 'out', 'i_3', 860, 690);
b(P, 'delay', 'last_g', 100, 440, ctl{:});  b(P, 'gain', 't_on', 170, 440, 'Gain', 'Pfc.K_3');  b(P, 'const', 'run', 540, 380, 'Value', '1', sim{:}, 'BackgroundColor', grey);  b(P, 'dti', 'timer', 620, 400, sim{:}, 'ExternalReset', 'level');  b(P, 'gt', 'on_phase', 250, 450);
b(P, 'cmp', 'zero_current', 170, 520, 'relop', '<', 'const', 'Pfc.I_z');  b(P, 'not', 'off_phase', 340, 480);  b(P, 'and2', 'start', 430, 510);  b(P, 'delay', 'next_step', 520, 510, sim{:});
b(P, 'and2', 'gate_Q3', 430, 590);  b(P, 'gain', 'Gate_Driver_3', 520, 590, drv{:});  b(P, 's2p', 'S2PS_g3', 610, 590, 'Unit', 'V');  b(P, 'log', 'log_g3', 620, 640, 'VariableName', 'g_Q3', fast{:});
sig(P, {'g/1', 'last_g/1'; 'last_g/1', 't_on/1'; 't_on/1', 'on_phase/1'; 'PS2S_i3/1', 'zero_current/1'; 'on_phase/1', 'off_phase/1'; 'off_phase/1', 'start/1'; 'zero_current/1', 'start/2'; 'start/1', 'next_step/1'; 'run/1', 'timer/1'; 'next_step/1', 'timer/2'});
sig(P, {'on_phase/1', 'gate_Q3/1'; 'GATE_EN/1', 'gate_Q3/2'; 'gate_Q3/1', 'Gate_Driver_3/1'; 'Gate_Driver_3/1', 'S2PS_g3/1'; 'Gate_Driver_3/1', 'log_g3/1'});  net(P, 'S2PS_g3.R1', 'Q3.L1');
way(P, 'I_L3.R1', 'PS2S_i3.L1', [414 130; 414 335; 16 335; 16 520]);  way(P, 'timer/1', 'on_phase/2', [666 400; 666 352; 206 352; 206 457]);  way(P, 'PS2S_i3/1', 'i_3/1', 88);
msk(P, '[N3] Boost stage in critical conduction: fixed on-time, the next cycle starts when the choke current is back at zero (mode 2).', [{ ...
    'Which stage', '', '', ''
    'mode', '2 = this stage runs', '-', 'Pfc.mode'
    'Choke L3, diode D3', '', '', ''
    'L_3', 'L3, inductance', 'H', 'Pfc.L_3'
    'R_L3', 'L3, resistance', 'ohm', 'Pfc.R_L3'
    'V_f', 'D3, forward voltage', 'V', 'Pfc.V_f'
    'R_f', 'D3, resistance', 'ohm', 'Pfc.R_f'
    'On-time and restart', '', '', ''
    'K_3', 'On-time for each siemens of g, two times L3', 'H', 'Pfc.K_3'
    'I_z', 'Zero current is detected below', 'A', 'Pfc.I_z'
    'Ts_ctrl', 'Sample time of g', 's', 'SimCtrl.Ts_ctrl'
    'MOSFET Q3', '', '', ''
    'R_on', 'On-resistance, hot', 'ohm', 'Pfc.R_on'}; q_fet; q_link; q_log]);

% ---- [N4] two interleaved phases
P = sub(T, 'N4_Interleaved', [400 410 540 510], 'orange');
port(P, 'RECT', 'Left', 40, 140);  port(P, 'PGND', 'Left', 40, 480);  port(P, 'BUS', 'Right', 860, 140);
b(P, 'spst', 'J4', 140, 130, link{:});  b(P, 'const', 'is_mode_3', 60, 50, 'Value', 'double(Pfc.mode==3)', 'BackgroundColor', grey);  b(P, 's2p', 'Link_Driver_4', 140, 50);  sig(P, {'is_mode_3/1', 'Link_Driver_4/1'});  net(P, 'Link_Driver_4.R1', 'J4.L1');  net(P, 'RECT', 'J4.L2');
for q = {'A', 140; 'B', 320}'
    b(P, 'ind', ['L4' q{1}], 260, q{2}, 'l', 'Pfc.L_4', 'r', ['Pfc.R_4' q{1}]);  b(P, 'isens', ['I_4' q{1}], 370, q{2});  b(P, 'fet', ['Q4' q{1}], 510, q{2} + 80, 'Rds', 'Pfc.R_on', fet{:});  b(P, 'diode', ['D4' q{1}], 650, q{2}, dio{:});
    net(P, 'J4.R1', ['L4' q{1} '.L1']);  net(P, ['L4' q{1} '.R1'], ['I_4' q{1} '.L1']);  net(P, ['I_4' q{1} '.R2'], ['Q4' q{1} '.R1'], ['D4' q{1} '.L1']);  net(P, ['D4' q{1} '.R1'], 'BUS');  net(P, 'PGND', ['Q4' q{1} '.R2']);
end
b(P, 'in', 'd', 40, 640);  b(P, 'in', 'GATE_EN', 40, 860);  b(P, 'p2s', 'PS2S_iA', 60, 560, 'Unit', 'A');  b(P, 'p2s', 'PS2S_iB', 60, 600, 'Unit', 'A');  net(P, 'I_4A.R1', 'PS2S_iA.L1');  net(P, 'I_4B.R1', 'PS2S_iB.L1');
b(P, 'out', 'i_A', 860, 540);  b(P, 'out', 'i_B', 860, 580);  b(P, 'log', 'log_iA', 870, 500, 'VariableName', 'i_A', fast{:});  b(P, 'log', 'log_iB', 870, 620, 'VariableName', 'i_B', fast{:});  sig(P, {'PS2S_iA/1', 'i_A/1'; 'PS2S_iB/1', 'i_B/1'; 'PS2S_iA/1', 'log_iA/1'; 'PS2S_iB/1', 'log_iB/1'});
b(P, 'sum', 'difference', 150, 580, 'Inputs', '+-');  b(P, 'delay', 'sample_AB', 220, 580, ctl{:});  b(P, 'gain', 'balance', 300, 580, 'Gain', 'Pfc.K_bal');  b(P, 'sum', 'd_A', 390, 640, 'Inputs', '-+');  b(P, 'sum', 'd_B', 390, 780, 'Inputs', '++');
b(P, 'stair', 'triangle_A', 390, 705, 'OutValues', 'Pfc.tri', 'tsamp', 'SimCtrl.Ts_sim');  b(P, 'stair', 'triangle_B', 390, 845, 'OutValues', 'Pfc.tri_B', 'tsamp', 'SimCtrl.Ts_sim');
sig(P, {'PS2S_iA/1', 'difference/1'; 'PS2S_iB/1', 'difference/2'; 'difference/1', 'sample_AB/1'; 'sample_AB/1', 'balance/1'; 'balance/1', 'd_A/1'; 'd/1', 'd_A/2'; 'balance/1', 'd_B/1'; 'd/1', 'd_B/2'});
for q = {'A', 660; 'B', 800}'
    b(P, 'gt', ['pwm_' q{1}], 480, q{2});  b(P, 'and2', ['gate_Q4' q{1}], 560, q{2});  b(P, 'gain', ['Gate_Driver_4' q{1}], 650, q{2}, drv{:});  b(P, 's2p', ['S2PS_g4' q{1}], 730, q{2}, 'Unit', 'V');  b(P, 'log', ['log_g4' q{1}], 760, q{2} + 40, 'VariableName', ['g_Q4' q{1}], fast{:});
    sig(P, {['d_' q{1} '/1'], ['pwm_' q{1} '/1']; ['triangle_' q{1} '/1'], ['pwm_' q{1} '/2']; ['pwm_' q{1} '/1'], ['gate_Q4' q{1} '/1']; 'GATE_EN/1', ['gate_Q4' q{1} '/2']; ['gate_Q4' q{1} '/1'], ['Gate_Driver_4' q{1} '/1']; ['Gate_Driver_4' q{1} '/1'], ['S2PS_g4' q{1} '/1']; ['Gate_Driver_4' q{1} '/1'], ['log_g4' q{1} '/1']});
    net(P, ['S2PS_g4' q{1} '.R1'], ['Q4' q{1} '.L1']);
end
msk(P, '[N4] Two boost phases, half a switching cycle apart (mode 3). The balance loop keeps both currents equal.', [{ ...
    'Which stage', '', '', ''
    'mode', '3 = this stage runs', '-', 'Pfc.mode'
    'Chokes and diodes', '', '', ''
    'L_4', 'L4A and L4B, inductance', 'H', 'Pfc.L_4'
    'R_4A', 'L4A, resistance', 'ohm', 'Pfc.R_4A'
    'R_4B', 'L4B, resistance, 20 % higher on purpose', 'ohm', 'Pfc.R_4B'
    'V_f', 'D4A and D4B, forward voltage', 'V', 'Pfc.V_f'
    'R_f', 'D4A and D4B, resistance', 'ohm', 'Pfc.R_f'
    'Balance and PWM', '', '', ''
    'K_bal', 'Duty cycle for each ampere of difference', '1/A', 'Pfc.K_bal'
    'Ts_ctrl', 'Sample time of the balance loop', 's', 'SimCtrl.Ts_ctrl'
    'tri', 'Triangle of phase A', '-', 'Pfc.tri'
    'tri_B', 'Triangle of phase B, half a cycle later', '-', 'Pfc.tri_B'
    'MOSFETs Q4A and Q4B', '', '', ''
    'R_on', 'On-resistance, hot', 'ohm', 'Pfc.R_on'}; q_fet; q_link; q_log]);

% ---- [N5] totem pole
P = sub(T, 'N5_Totem_Pole', [400 570 540 690], 'orange');
port(P, 'L', 'Left', 40, 170);  port(P, 'N', 'Left', 40, 260);  port(P, 'PGND', 'Left', 40, 420);  port(P, 'BUS', 'Right', 960, 60);
b(P, 'vsens', 'V_LN', 110, 215, 'Orientation', 'down');  b(P, 'spst', 'J51', 210, 160, link{:});  b(P, 'spst', 'J52', 210, 250, link{:});  b(P, 'ind', 'L5', 310, 170, 'l', 'Pfc.L_5', 'r', 'Pfc.R_L1');  b(P, 'isens', 'I_L5', 410, 170);
b(P, 'fet', 'Q51', 560, 110, 'Rds', 'Pfc.R_hf', fet{:});  b(P, 'fet', 'Q52', 560, 330, 'Rds', 'Pfc.R_hf', fet{:});  b(P, 'fet', 'Q53', 740, 110, 'Rds', 'Pfc.R_lf', fet{:});  b(P, 'fet', 'Q54', 740, 330, 'Rds', 'Pfc.R_lf', fet{:});  b(P, 'isens', 'I_BUS5', 860, 60);
net(P, 'L', 'V_LN.L1', 'J51.L2');  net(P, 'N', 'V_LN.R2', 'J52.L2');  net(P, 'J51.R1', 'L5.L1');  net(P, 'L5.R1', 'I_L5.L1');  net(P, 'I_L5.R2', 'Q51.R2', 'Q52.R1');  net(P, 'J52.R1', 'Q53.R2', 'Q54.R1');
net(P, 'Q51.R1', 'Q53.R1', 'I_BUS5.L1');  net(P, 'I_BUS5.R2', 'BUS');  net(P, 'PGND', 'Q52.R2', 'Q54.R2');
b(P, 'const', 'is_mode_4', 60, 80, 'Value', 'double(Pfc.mode==4)', 'BackgroundColor', grey);  b(P, 's2p', 'Link_Driver_5', 150, 80);  sig(P, {'is_mode_4/1', 'Link_Driver_5/1'});  net(P, 'Link_Driver_5.R1', 'J51.L1');  net(P, 'Link_Driver_5.R1', 'J52.L1');
b(P, 'in', 'd', 40, 540);  b(P, 'in', 'GATE_EN', 40, 860);  b(P, 'p2s', 'PS2S_v5', 60, 1000, 'Unit', 'V');  b(P, 'p2s', 'PS2S_i5', 780, 480, 'Unit', 'A');  b(P, 'p2s', 'PS2S_iB5', 780, 540, 'Unit', 'A');
way(P, 'V_LN.R1', 'PS2S_v5.L1', [100 455; 12 455; 12 1000]);  net(P, 'I_L5.R1', 'PS2S_i5.L1');  net(P, 'I_BUS5.R1', 'PS2S_iB5.L1');
b(P, 'abs', 'size_i', 860, 480);  b(P, 'abs', 'size_v', 860, 1000);  b(P, 'out', 'i_5', 960, 480);  b(P, 'out', 'v_5', 960, 1000);  b(P, 'log', 'log_i5', 870, 424, 'VariableName', 'i_L5', fast{:});  b(P, 'log', 'log_iB5', 870, 540, 'VariableName', 'i_bus5', fast{:});  b(P, 'log', 'log_v5', 870, 1050, 'VariableName', 'v_LN', fast{:});
sig(P, {'PS2S_i5/1', 'size_i/1'; 'size_i/1', 'i_5/1'; 'PS2S_v5/1', 'size_v/1'; 'size_v/1', 'v_5/1'; 'PS2S_i5/1', 'log_i5/1'; 'PS2S_iB5/1', 'log_iB5/1'; 'PS2S_v5/1', 'log_v5/1'});
b(P, 'stair', 'triangle_5', 60, 590, 'OutValues', 'Pfc.tri', 'tsamp', 'SimCtrl.Ts_sim');  b(P, 'gt', 'pwm_5', 150, 550);  b(P, 'not', 'not_pwm', 230, 600);  b(P, 'delay', 'last_v', 140, 680, sim{:});  b(P, 'gain', 'minus', 200, 760, 'Gain', '-1');
b(P, 'cmp', 'positive', 240, 680, 'relop', '>', 'const', 'Pfc.V_z5');  b(P, 'cmp', 'negative', 290, 760, 'relop', '>', 'const', 'Pfc.V_z5');
q = {'pos_sync', 550, 'positive', 'not_pwm'; 'neg_active', 610, 'negative', 'pwm_5'; 'pos_active', 690, 'positive', 'pwm_5'; 'neg_sync', 750, 'negative', 'not_pwm'};
for k = 1:4, b(P, 'and2', q{k,1}, 390, q{k,2});  sig(P, {[q{k,3} '/1'], [q{k,1} '/1']; [q{k,4} '/1'], [q{k,1} '/2']}); end
sig(P, {'d/1', 'pwm_5/1'; 'triangle_5/1', 'pwm_5/2'; 'pwm_5/1', 'not_pwm/1'; 'last_v/1', 'positive/1'; 'last_v/1', 'minus/1'; 'minus/1', 'negative/1'});
for q = {'51', 580, 'pos_sync', 'neg_active'; '52', 720, 'pos_active', 'neg_sync'}'
    b(P, 'or2', ['want_' q{1}], 460, q{2});  b(P, 'ndelay', ['dead_time_' q{1}], 530, q{2} + 40, 'DelayLength', 'Pfc.n_dead', sim{:});  b(P, 'and3', ['gate_Q' q{1}], 600, q{2});
    sig(P, {[q{3} '/1'], ['want_' q{1} '/1']; [q{4} '/1'], ['want_' q{1} '/2']; ['want_' q{1} '/1'], ['gate_Q' q{1} '/1']; ['want_' q{1} '/1'], ['dead_time_' q{1} '/1']; ['dead_time_' q{1} '/1'], ['gate_Q' q{1} '/2']; 'GATE_EN/1', ['gate_Q' q{1} '/3']});
end
way(P, 'PS2S_v5/1', 'last_v/1', 96);
b(P, 'and2', 'gate_Q53', 600, 810);  b(P, 'and2', 'gate_Q54', 600, 900);  sig(P, {'negative/1', 'gate_Q53/1'; 'GATE_EN/1', 'gate_Q53/2'; 'positive/1', 'gate_Q54/1'; 'GATE_EN/1', 'gate_Q54/2'});
for q = {'51', 580; '52', 720; '53', 810; '54', 900}'
    b(P, 'gain', ['Gate_Driver_' q{1}], 690, q{2}, drv{:});  b(P, 's2p', ['S2PS_' q{1}], 770, q{2}, 'Unit', 'V');  b(P, 'log', ['log_g' q{1}], 800, q{2} + 44, 'VariableName', ['g_Q' q{1}], fast{:});
    sig(P, {['gate_Q' q{1} '/1'], ['Gate_Driver_' q{1} '/1']; ['Gate_Driver_' q{1} '/1'], ['S2PS_' q{1} '/1']; ['Gate_Driver_' q{1} '/1'], ['log_g' q{1} '/1']});  net(P, ['S2PS_' q{1} '.R1'], ['Q' q{1} '.L1']);
end
msk(P, '[N5] Totem pole: rectifier and boost stage in one, between L, N and the bus (mode 4, the bridge of topic 2 is disconnected with Fe.mode = 0).', [{ ...
    'Which stage', '', '', ''
    'mode', '4 = this stage runs', '-', 'Pfc.mode'
    'Choke L5', '', '', ''
    'L_5', 'L5, inductance', 'H', 'Pfc.L_5'
    'R_L5', 'L5, resistance', 'ohm', 'Pfc.R_L1'
    'Gates', '', '', ''
    'tri', 'Triangle of the PWM', '-', 'Pfc.tri'
    'V_z5', 'All gates off below this mains voltage', 'V', 'Pfc.V_z5'
    'n_dead', 'Dead time in solver steps', '-', 'Pfc.n_dead'
    'MOSFETs Q51 to Q54', '', '', ''
    'R_hf', 'Q51 and Q52 (fast), on-resistance, hot', 'ohm', 'Pfc.R_hf'
    'R_lf', 'Q53 and Q54 (slow), on-resistance, hot', 'ohm', 'Pfc.R_lf'}; q_fet; q_link; q_log]);

% ---- [N6] current loop
P = sub(T, 'N6_Current_Loop', [1290 60 1430 250], 'green');
for q = {'v_in', 60; 'g', 130; 'i_L', 200; 'v_bus', 330; 'GATE_EN', 420}', b(P, 'in', q{1}, 40, q{2}); end
b(P, 'zoh', 'sample_v', 130, 60, ctl{:});  b(P, 'zoh', 'sample_i', 130, 200, ctl{:});  b(P, 'zoh', 'sample_vb', 130, 330, ctl{:});  b(P, 'product', 'i_ref', 220, 120);  b(P, 'sum', 'error_i', 300, 160, 'Inputs', '+-');
b(P, 'gain', 'Kp_i', 380, 130, 'Gain', 'Pfc.Kp_i');  b(P, 'gain', 'Ki_i', 380, 220, 'Gain', 'Pfc.Ki_i');  b(P, 'not', 'off', 380, 420);  b(P, 'dti', 'Integral_i', 470, 230, ctl{:}, 'ExternalReset', 'level', 'LimitOutput', 'on', 'UpperSaturationLimit', 'Pfc.d_int', 'LowerSaturationLimit', '-Pfc.d_int');
b(P, 'sat', 'vb_low', 210, 330, 'UpperLimit', 'Pfc.V_hi', 'LowerLimit', 'Pfc.V_lo');  b(P, 'div', 'ratio', 300, 310);  b(P, 'const', 'one', 380, 280, 'Value', '1', 'BackgroundColor', grey);  b(P, 'sum', 'feedforward', 470, 310, 'Inputs', '+-');
b(P, 'sum', 'd_sum', 560, 190, 'Inputs', '+++');  b(P, 'sine', 'probe', 560, 330, 'Amplitude', 'Pfc.A_p', 'Frequency', '2*pi*Pfc.f_p', ctl{:}, 'BackgroundColor', grey);  b(P, 'sum', 'probe_sum', 640, 330, 'Inputs', '+', 'BackgroundColor', grey);  b(P, 'sum', 'with_probe', 720, 200, 'Inputs', '++');
b(P, 'sat', 'd_limit', 800, 200, 'UpperLimit', 'Pfc.d_max', 'LowerLimit', '0');  b(P, 'delay', 'one_cycle', 880, 200, ctl{:});  b(P, 'stair', 'triangle', 880, 290, 'OutValues', 'Pfc.tri', 'tsamp', 'SimCtrl.Ts_sim');  b(P, 'gt', 'pwm_1', 980, 280);
b(P, 'out', 'd', 1080, 200);  b(P, 'out', 'pwm', 1080, 280);
sig(P, {'v_in/1', 'sample_v/1'; 'i_L/1', 'sample_i/1'; 'v_bus/1', 'sample_vb/1'; 'sample_v/1', 'i_ref/1'; 'g/1', 'i_ref/2'; 'i_ref/1', 'error_i/1'; 'sample_i/1', 'error_i/2'; 'error_i/1', 'Kp_i/1'; 'error_i/1', 'Ki_i/1'; 'Ki_i/1', 'Integral_i/1'; 'GATE_EN/1', 'off/1'; 'off/1', 'Integral_i/2'});
sig(P, {'sample_vb/1', 'vb_low/1'; 'sample_v/1', 'ratio/1'; 'vb_low/1', 'ratio/2'; 'one/1', 'feedforward/1'; 'ratio/1', 'feedforward/2'; 'Kp_i/1', 'd_sum/1'; 'Integral_i/1', 'd_sum/2'; 'feedforward/1', 'd_sum/3'});
sig(P, {'d_sum/1', 'with_probe/1'; 'probe/1', 'probe_sum/1'; 'probe_sum/1', 'with_probe/2'; 'with_probe/1', 'd_limit/1'; 'd_limit/1', 'one_cycle/1'; 'one_cycle/1', 'd/1'; 'one_cycle/1', 'pwm_1/1'; 'triangle/1', 'pwm_1/2'; 'pwm_1/1', 'pwm/1'});
for w = {'i_ref', 300, 60, 'i_ref'; 'sample_i', 220, 260, 'i_s'; 'd_sum', 650, 130, 'y_1'; 'with_probe', 800, 130, 'y_2'}', b(P, 'log', ['log_' w{4}], w{2}, w{3}, 'VariableName', w{4}, ctl{:});  sig(P, {[w{1} '/1'], ['log_' w{4} '/1']}); end
msk(P, '[N6] Current loop, one step in every switching cycle: samples in the middle of the on-time, PI controller, feedforward, one step of delay, PWM.', { ...
    'Steps', '', '', ''
    'Ts_ctrl', 'Sample time', 's', 'SimCtrl.Ts_ctrl'
    'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'
    'PI controller', '', '', ''
    'K_p', 'Proportional gain', '1/A', 'Pfc.Kp_i'
    'K_i', 'Integral gain', '1/(A*s)', 'Pfc.Ki_i'
    'd_int', 'Limit of the integral part, both signs', '-', 'Pfc.d_int'
    'd_max', 'Highest duty cycle', '-', 'Pfc.d_max'
    'V_lo', 'Lowest bus voltage used for the division', 'V', 'Pfc.V_lo'
    'V_hi', 'Highest bus voltage used for the division', 'V', 'Pfc.V_hi'
    'PWM', '', '', ''
    'tri', 'Triangle, zero in the middle of the on-time', '-', 'Pfc.tri'
    'Test signal for the loop gain', '', '', ''
    'A_p', 'Size, 0 = off', '-', 'Pfc.A_p'
    'f_p', 'Frequencies', 'Hz', 'Pfc.f_p'});

% ---- [N7] voltage loop and mains feedforward
P = sub(T, 'N7_Voltage_Loop', [900 420 1040 550], 'green');  slow = {'SampleTime', 'Pfc.Ts_v'};
for q = {'V_ref', 60; 'v_bus', 130; 'V_RMS', 330; 'RUN', 250}', b(P, 'in', q{1}, 40, q{2}); end
b(P, 'zoh', 'sample_vb', 130, 130, slow{:});  b(P, 'zoh', 'sample_ref', 130, 60, slow{:});  b(P, 'sum', 'error_v', 210, 100, 'Inputs', '+-');  b(P, 'dfilt', 'notch_100', 300, 100, 'Numerator', 'Pfc.nb', 'Denominator', 'Pfc.na', slow{:});
b(P, 'gain', 'Kp_v', 400, 70, 'Gain', 'Pfc.Kp_v');  b(P, 'gain', 'Ki_v', 400, 150, 'Gain', 'Pfc.Ki_v');  b(P, 'not', 'off', 400, 250);
b(P, 'dti', 'Integral_v', 490, 160, slow{:}, 'InitialCondition', 'Pfc.P_0', 'ExternalReset', 'level', 'LimitOutput', 'on', 'UpperSaturationLimit', 'AcIn.P_lim', 'LowerSaturationLimit', '0');
b(P, 'sum', 'P_sum', 570, 110, 'Inputs', '++');  b(P, 'sat', 'P_limit', 650, 110, 'UpperLimit', 'AcIn.P_lim', 'LowerLimit', '0');  b(P, 'const', 'use_ff', 130, 390, 'Value', 'Pfc.use_ff', 'BackgroundColor', grey);  b(P, 'const', 'V_fixed', 130, 450, 'Value', 'Pfc.V_fix');
b(P, 'switch', 'which_V', 240, 390);  b(P, 'sat', 'V_range', 330, 390, 'UpperLimit', 'Pfc.V_rhi', 'LowerLimit', 'Pfc.V_rlo');  b(P, 'pdd', 'P_by_V2', 750, 180);  b(P, 'out', 'g', 850, 180);  b(P, 'out', 'P_cmd', 850, 110);
sig(P, {'V_ref/1', 'sample_ref/1'; 'v_bus/1', 'sample_vb/1'; 'sample_ref/1', 'error_v/1'; 'sample_vb/1', 'error_v/2'; 'error_v/1', 'notch_100/1'; 'notch_100/1', 'Kp_v/1'; 'notch_100/1', 'Ki_v/1'; 'Ki_v/1', 'Integral_v/1'; 'RUN/1', 'off/1'; 'off/1', 'Integral_v/2'});
sig(P, {'Kp_v/1', 'P_sum/1'; 'Integral_v/1', 'P_sum/2'; 'P_sum/1', 'P_limit/1'; 'P_limit/1', 'P_cmd/1'; 'P_limit/1', 'P_by_V2/1'; 'V_RMS/1', 'which_V/1'; 'use_ff/1', 'which_V/2'; 'V_fixed/1', 'which_V/3'; 'which_V/1', 'V_range/1'; 'V_range/1', 'P_by_V2/2'; 'V_range/1', 'P_by_V2/3'; 'P_by_V2/1', 'g/1'});
b(P, 'log', 'log_e', 410, 20, 'VariableName', 'e_v', ctl{:});  sig(P, {'notch_100/1', 'log_e/1'});
msk(P, '[N7] Voltage loop: error, 100 Hz notch, PI controller with the power as its output, division by the square of the mains voltage.', { ...
    'Steps', '', '', ''
    'Ts_v', 'Sample time, ten controller steps', 's', 'Pfc.Ts_v'
    'Ts_ctrl', 'Step of the stored signals', 's', 'SimCtrl.Ts_ctrl'
    'Notch at 100 Hz', '', '', ''
    'n_b', 'Coefficients of the numerator', '-', 'Pfc.nb'
    'n_a', 'Coefficients of the denominator', '-', 'Pfc.na'
    'PI controller', '', '', ''
    'K_p', 'Proportional gain', 'W/V', 'Pfc.Kp_v'
    'K_i', 'Integral gain', 'W/(V*s)', 'Pfc.Ki_v'
    'P_0', 'Start value of the integral part', 'W', 'Pfc.P_0'
    'P_lim', 'Highest input power', 'W', 'AcIn.P_lim'
    'Mains feedforward', '', '', ''
    'use_ff_', '1 = measured RMS value, 0 = fixed value', '-', 'Pfc.use_ff'
    'V_fix', 'Fixed value', 'V', 'Pfc.V_fix'
    'V_rlo', 'Lowest RMS value used', 'V', 'Pfc.V_rlo'
    'V_rhi', 'Highest RMS value used', 'V', 'Pfc.V_rhi'});

% ---- [N8] sensing, start-up and protection
P = sub(T, 'N8_Startup_Protection', [900 60 1040 330], 'grey');
port(P, 'BUS', 'Left', 40, 40);  port(P, 'PGND', 'Left', 40, 140);  b(P, 'vsens', 'V_BUS', 130, 90, 'Orientation', 'down');  net(P, 'BUS', 'V_BUS.L1');  net(P, 'PGND', 'V_BUS.R2');  b(P, 'p2s', 'PS2S_vb', 190, 166, 'Unit', 'V');  net(P, 'V_BUS.R1', 'PS2S_vb.L1');
q = {'PFC_EN', 700; 'v_rect', 200; 'v_5', 280; 'i_1', 360; 'i_3', 390; 'i_A', 420; 'i_B', 450; 'i_5', 480};  for k = 1:8, b(P, 'in', q{k,1}, 40, q{k,2}); end
b(P, 'const', 'is_mode_4', 130, 240, 'Value', 'double(Pfc.mode==4)', 'BackgroundColor', grey);  b(P, 'switch', 'which_v', 230, 240);  b(P, 'sum', 'i_total', 170, 420, 'Inputs', '+++++');  set_param([P '/i_total'], 'Position', [157 350 183 490]);
sig(P, {'v_5/1', 'which_v/1'; 'is_mode_4/1', 'which_v/2'; 'v_rect/1', 'which_v/3'; 'i_1/1', 'i_total/1'; 'i_3/1', 'i_total/2'; 'i_A/1', 'i_total/3'; 'i_B/1', 'i_total/4'; 'i_5/1', 'i_total/5'});
b(P, 'cmp', 'over_26A', 300, 480, 'relop', '>', 'const', 'Pfc.I_trip');  b(P, 'cmp', 'over_430V', 300, 560, 'relop', '>', 'const', 'Pfc.V_ovp');  b(P, 'or2', 'any_trip', 400, 520);  b(P, 'ndelay', 'trip_delay', 480, 520, 'DelayLength', 'Pfc.n_trip', sim{:});
b(P, 'or2', 'latch', 570, 530);  b(P, 'delay', 'keep', 570, 600, sim{:}, 'Orientation', 'left');  b(P, 'conv', 'TRIP_01', 700, 530);  b(P, 'not', 'no_trip', 660, 600);
b(P, 'delay', 'sample_vb', 300, 640, ctl{:}, 'InitialCondition', 'Down.V_bus0');  b(P, 'relay', 'over_415V', 400, 640, 'OnSwitchValue', 'Pfc.V_soft', 'OffSwitchValue', 'Pfc.V_soft_ok', 'OnOutputValue', '1', 'OffOutputValue', '0');  b(P, 'not', 'no_pause', 490, 640);
b(P, 'and2', 'run_ok', 740, 700);  b(P, 'and2', 'gate_ok', 830, 650);  b(P, 'conv', 'RUN_01', 830, 710);  b(P, 'conv', 'GATE_01', 900, 650);  b(P, 'delay', 'last_step', 960, 650, sim{:});
b(P, 'const', 'slope', 540, 780, 'Value', 'Pfc.S_ref');  b(P, 'not', 'stopped', 820, 790);  b(P, 'dti', 'soft_start', 920, 800, ctl{:}, 'ExternalReset', 'level', 'InitialConditionSource', 'external', 'LimitOutput', 'on', 'UpperSaturationLimit', 'Specs.Vout_bus', 'LowerSaturationLimit', '0');
sig(P, {'i_total/1', 'over_26A/1'; 'PS2S_vb/1', 'over_430V/1'; 'over_26A/1', 'any_trip/1'; 'over_430V/1', 'any_trip/2'; 'any_trip/1', 'trip_delay/1'; 'trip_delay/1', 'latch/1'; 'keep/1', 'latch/2'; 'latch/1', 'keep/1'; 'latch/1', 'TRIP_01/1'; 'latch/1', 'no_trip/1'});
sig(P, {'PS2S_vb/1', 'sample_vb/1'; 'sample_vb/1', 'over_415V/1'; 'over_415V/1', 'no_pause/1'; 'no_trip/1', 'run_ok/1'; 'PFC_EN/1', 'run_ok/2'; 'no_pause/1', 'gate_ok/1'; 'run_ok/1', 'gate_ok/2'; 'run_ok/1', 'RUN_01/1'; 'gate_ok/1', 'GATE_01/1'; 'GATE_01/1', 'last_step/1'; 'run_ok/1', 'stopped/1'; 'slope/1', 'soft_start/1'; 'stopped/1', 'soft_start/2'; 'sample_vb/1', 'soft_start/3'});
for w = {'v_in', 'which_v', 240; 'i_L', 'i_total', 420; 'v_bus', 'PS2S_vb', 166; 'TRIP', 'TRIP_01', 530; 'GATE_EN', 'last_step', 650; 'RUN', 'RUN_01', 710; 'V_ref', 'soft_start', 800}', b(P, 'out', w{1}, 1020, w{3});  sig(P, {[w{2} '/1'], [w{1} '/1']}); end
msk(P, '[N8] Measures the bus and the choke current, starts the PFC softly and stops it: 26 A and 430 V with a latch, 415 V without.', { ...
    'Which stage', '', '', ''
    'mode', 'Power stage in use; 4 = the voltage is measured at the mains', '-', 'Pfc.mode'
    'Trips with a latch', '', '', ''
    'I_trip', 'Choke current', 'A', 'Pfc.I_trip'
    'V_ovp', 'Bus voltage', 'V', 'Pfc.V_ovp'
    'n_trip', 'Delay of comparator, logic and driver in solver steps', '-', 'Pfc.n_trip'
    'Pause without a latch', '', '', ''
    'V_soft', 'The PWM pauses above', 'V', 'Pfc.V_soft'
    'V_soft_ok', 'The PWM runs again below', 'V', 'Pfc.V_soft_ok'
    'Soft start', '', '', ''
    'S_ref', 'Slope of the set point', 'V/s', 'Pfc.S_ref'
    'V_bus_ref', 'Bus voltage, target', 'V', 'Specs.Vout_bus'
    'V_bus0', 'Bus voltage at t = 0', 'V', 'Down.V_bus0'
    'Steps', '', '', ''
    'Ts_ctrl', 'Sample time of the controller', 's', 'SimCtrl.Ts_ctrl'
    'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'});

% ---- wiring of topic 3: four rails for the power, named tags for the signals
port(T, 'RECT', 'Left', 60, 40);  port(T, 'PGND', 'Left', 60, 90);  port(T, 'L', 'Left', 60, 590);  port(T, 'N', 'Left', 60, 630);  port(T, 'BUS', 'Right', 760, 30);
h = @(p, s, k) get_param(getfield(get_param([T '/' p], 'PortHandles'), s, {k}), 'Position'); %#ok<GFLD>
pin = @(p) get_param([getfield(get_param([T '/' p], 'PortHandles'), 'LConn') getfield(get_param([T '/' p], 'PortHandles'), 'RConn')], 'Position'); %#ok<GFLD>
x = [200 240 660];  first = true;
for r = {'N1_Boost_CCM', 'N3_Critical_Conduction', 'N4_Interleaved'}
    a = h(r{1}, 'LConn', 1);  c = h(r{1}, 'LConn', 2);  d = h(r{1}, 'RConn', 1);
    if first, pr = pin('RECT');  pp = pin('PGND');  pb = pin('BUS');  y = [pr(2) pp(2) pb(2)];  add_line(T, [pr; x(1) y(1); x(1) a(2); a]);  add_line(T, [pp; x(2) y(2); x(2) c(2); c]);  add_line(T, [d; x(3) d(2); x(3) y(3); pb]);  first = false;
    else, add_line(T, [x(1) y(1); x(1) a(2); a]);  add_line(T, [x(2) y(2); x(2) c(2); c]);  add_line(T, [x(3) y(3); x(3) d(2); d]); end
end
F = 'N5_Totem_Pole';  c = h(F, 'LConn', 3);  d = h(F, 'RConn', 1);  add_line(T, [x(2) y(2); x(2) c(2); c]);  add_line(T, [x(3) y(3); x(3) d(2); d]);  net(T, 'L', [F '.L1']);  net(T, 'N', [F '.L2']);
a = h('N8_Startup_Protection', 'LConn', 1);  c8 = h('N8_Startup_Protection', 'LConn', 2);  add_line(T, [x(3) y(3); x(3) a(2); a]);  add_line(T, [x(2) c(2); x(2) 730; 720 730; 720 c8(2); c8]);
b(T, 'in', 'v_rect', 60, 780);  b(T, 'in', 'PFC_EN', 60, 820);  b(T, 'in', 'V_RMS', 60, 860);
for q = {'v_rect', 'PFC_EN', 'V_RMS'}, w = h(q{1}, 'Outport', 1);  b(T, 'goto', ['to_' q{1}], w(1) + 80, w(2), 'GotoTag', q{1}, 'ShowName', 'off');  sig(T, {[q{1} '/1'], ['to_' q{1} '/1']}); end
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
outs = {'v_bus', 'i_L', 'd', 'V_ref', 'P_cmd', 'TRIP', 'GATE_EN', 'T_junction'};
for k = 1:8, b(T, 'from', ['out_' outs{k}], 960 + 190*mod(k - 1, 3), 680 + 50*floor((k - 1)/3), 'GotoTag', outs{k}, 'ShowName', 'off');  b(T, 'out', outs{k}, 1050 + 190*mod(k - 1, 3), 680 + 50*floor((k - 1)/3));  sig(T, {['out_' outs{k} '/1'], [outs{k} '/1']}); end

%% ------------------------------------------------ downstream stand-in: topic 4 (bus) and topic 5 (LLC converter as a load of constant power)
D = sub(M, 'DOWN_T04_Bus_T05_LLC', [1550 130 1710 330], 'red');
port(D, 'BUS', 'Left', 40, 60);  port(D, 'PGND', 'Left', 40, 220);  b(D, 'in', 'TRIP', 40, 480);
b(D, 'cap', 'C_BUS', 160, 140, 'c', 'Down.C_bus', 'r', 'Down.ESR', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'Down.V_bus0', 'Orientation', 'down');  b(D, 'vsens', 'V_BUS', 300, 140, 'Orientation', 'down');  b(D, 'ccs', 'LLC_input', 440, 140, 'Orientation', 'up');
net(D, 'BUS', 'C_BUS.L1', 'V_BUS.L1', 'LLC_input.R2');  net(D, 'PGND', 'C_BUS.R1', 'V_BUS.R2', 'LLC_input.L1');  b(D, 'p2s', 'PS2S_vb', 60, 340, 'Unit', 'V');  net(D, 'V_BUS.R1', 'PS2S_vb.L1');
b(D, 'delay', 'last_vb', 140, 340, sim{:}, 'InitialCondition', 'Down.V_bus0');  b(D, 'relay', 'LLC_385_350', 230, 420, 'OnSwitchValue', 'Down.V_ld_on', 'OffSwitchValue', 'Down.V_ld_off', 'OnOutputValue', '1', 'OffOutputValue', '0');  b(D, 'sat', 'vb_low', 330, 340, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_bus_lo');
b(D, 'not', 'no_trip', 140, 480);  b(D, 'clock', 't', 140, 560);  b(D, 'lut', 'P_of_t', 230, 560, 'BreakpointsForDimension1', 'Down.P_t', 'Table', 'Down.P_w');  b(D, 'product', 'P_LLC', 340, 480, 'Inputs', '3', 'OutDataTypeStr', 'double');  b(D, 'div', 'i_LLC', 440, 380);  b(D, 's2p', 'S2PS_i', 530, 380, 'Unit', 'A');  b(D, 'log', 'log_P', 440, 480, 'VariableName', 'P_LLC', ctl{:});
sig(D, {'PS2S_vb/1', 'last_vb/1'; 'last_vb/1', 'LLC_385_350/1'; 'last_vb/1', 'vb_low/1'; 'TRIP/1', 'no_trip/1'; 't/1', 'P_of_t/1'; 'LLC_385_350/1', 'P_LLC/1'; 'no_trip/1', 'P_LLC/2'; 'P_of_t/1', 'P_LLC/3'; 'P_LLC/1', 'i_LLC/1'; 'vb_low/1', 'i_LLC/2'; 'i_LLC/1', 'S2PS_i/1'; 'P_LLC/1', 'log_P/1'});  net(D, 'S2PS_i.R1', 'LLC_input.R1');
msk(D, 'Stand-in for topic 4 (bus capacitor) and topic 5 (LLC converter, seen from the bus as a load of constant power).', { ...
    'Bus capacitor C_BUS', '', '', ''
    'C_bus_', 'Capacitance', 'F', 'Down.C_bus'
    'ESR', 'Series resistance', 'ohm', 'Down.ESR'
    'V_bus0', 'Voltage at t = 0', 'V', 'Down.V_bus0'
    'LLC converter as a load', '', '', ''
    'P_t', 'Times of the power table', 's', 'Down.P_t'
    'P_w', 'Power at these times', 'W', 'Down.P_w'
    'V_ld_on', 'The converter starts above', 'V', 'Down.V_ld_on'
    'V_ld_off', 'The converter stops below', 'V', 'Down.V_ld_off'
    'Limits and steps', '', '', ''
    'V_bus_lo', 'Lowest bus voltage used for the division', 'V', 'Down.V_bus_lo'
    'V_bus_hi', 'Highest bus voltage used for the division', 'V', 'Down.V_bus_hi'
    'Ts_sim', 'Step of the solver', 's', 'SimCtrl.Ts_sim'
    'Ts_ctrl', 'Step of the stored signal', 's', 'SimCtrl.Ts_ctrl'});

%% ------------------------------------------------ top level
m = Simulink.Mask.create(T);  m.Type = M;  m.Description = 'Topic 3. Open it to see the eight subsystems [N1] to [N8]. Pfc.mode selects the power stage; every value is in their masks.';  m.Display = 'disp(''TOPIC 3'')';  m.IconOpaque = 'opaque-with-ports';
G = [M '/UP_Utility_Grid'];  Q = [M '/T01_AC_Mains_Input'];  R = [M '/T02_AC_DC_Front_End'];
at = @(b_, s, k) get_param(getfield(get_param(b_, 'PortHandles'), s, {k}), 'Position'); %#ok<GFLD>
for k = 1:3, u = at(G, 'RConn', k);  w = at(Q, 'LConn', k);  xk = 185 + 12*k;  add_line(M, [u; xk u(2); xk w(2); w]);  if k == 3, pe = [xk w(2)]; end, end
xx = [533 546];
for k = 1:2, u = at(Q, 'RConn', k);  w = at(R, 'LConn', k);  add_line(M, [u; xx(k) u(2); xx(k) w(2); w]);  z = at(T, 'LConn', 2 + k);  add_line(M, [xx(k) w(2); xx(k) 545+14*k; 1055-14*k 545+14*k; 1055-14*k z(2); z]); end
w = at(R, 'LConn', 3);  add_line(M, [pe; pe(1) 480; 559 480; 559 w(2); w]);
for k = 1:2, u = at(R, 'RConn', k);  w = at(T, 'LConn', k);  xk = 922 + 15*k;  add_line(M, [u; xk u(2); xk w(2); w]); end
u = at(T, 'RConn', 1);  w = at(D, 'LConn', 1);  add_line(M, [u; 1412 u(2); 1412 w(2); w]);  u = at(R, 'RConn', 2);  w = at(D, 'LConn', 2);  add_line(M, [952 u(2); 952 80; 1428 80; 1428 w(2); w]);
for q = {'v_ac', Q, 1; 'V_RMS', Q, 2; 'AC_OK', Q, 3; 'K1_ON', Q, 4; 'PFC_EN', Q, 5; 'i_ac', Q, 6; 'v_rect', R, 1; 'PF', R, 2; 'THD', R, 3; ...
         'v_bus', T, 1; 'i_L', T, 2; 'd', T, 3; 'V_ref', T, 4; 'P_cmd', T, 5; 'TRIP', T, 6; 'GATE_EN', T, 7; 'T_junction', T, 8}'
    u = at(q{2}, 'Outport', q{3});  b(M, 'goto', ['to_' q{1}], u(1) + 58, u(2), 'GotoTag', q{1}, 'ShowName', 'off');  w = at([M '/to_' q{1}], 'Inport', 1);  add_line(M, [u; w]);
end
for q = {R, 1, 'v_ac'; R, 2, 'AC_OK'; T, 1, 'v_rect'; T, 2, 'PFC_EN'; T, 3, 'V_RMS'; D, 1, 'TRIP'}'
    w = at(q{1}, 'Inport', q{2});  n = sprintf('in_%s_%s', extractBefore(get_param(q{1}, 'Name'), '_'), q{3});  b(M, 'from', n, w(1) - 58, w(2), 'GotoTag', q{3}, 'ShowName', 'off');  u = at([M '/' n], 'Outport', 1);  add_line(M, [u; w]);
end
b(M, 'scope', 'Scope', 1290, 700);  set_param([M '/Scope'], 'Position', [1530 600 1590 960]);  cfg = get_param([M '/Scope'], 'ScopeConfiguration');  cfg.NumInputPorts = '8';  cfg.LayoutDimensions = [8 1];
names = {'v_ac', 'i_ac', 'v_rect', 'i_L', 'd', 'v_bus', 'V_ref', 'TRIP'};  slow = {'v_ac', 'V_RMS', 'PFC_EN', 'i_ac', 'd', 'V_ref', 'P_cmd', 'TRIP', 'GATE_EN', 'T_junction'};
for k = 1:8, w = at([M '/Scope'], 'Inport', k);  b(M, 'from', ['show_' names{k}], w(1) - 90, w(2), 'GotoTag', names{k}, 'ShowName', 'off');  u = at([M '/show_' names{k}], 'Outport', 1);  add_line(M, [u; w]); end
all_ = {'v_ac', 'V_RMS', 'PFC_EN', 'i_ac', 'v_rect', 'i_L', 'd', 'v_bus', 'V_ref', 'P_cmd', 'TRIP', 'GATE_EN', 'T_junction', 'K1_ON', 'PF', 'THD'};
for k = 1:16
    x = 120 + 290*floor((k - 1)/4);  y = 640 + 70*mod(k - 1, 4);  st = {'SampleTime', 'SimCtrl.Ts_log'};  if any(strcmp(all_{k}, [slow {'K1_ON', 'PF', 'THD'}])), st = {'SampleTime', 'SimCtrl.Ts_ctrl'}; end
    b(M, 'from', ['store_' all_{k}], x, y, 'GotoTag', all_{k}, 'ShowName', 'off');  b(M, 'log', ['log_' all_{k}], x + 110, y, 'VariableName', all_{k}, 'ShowName', 'off', st{:});  sig(M, {['store_' all_{k} '/1'], ['log_' all_{k} '/1']});
end

settings = {'Solver', 'ode1'; 'SolverType', 'Fixed-step'; 'FixedStep', 'SimCtrl.Ts_sim'; 'StopTime', 'SimCtrl.T_stop'; 'ReturnWorkspaceOutputs', 'on'; 'SimscapeLogType', 'none'
            'InitFcn', 'if ~exist(''Pfc'', ''var''), init_PFC_Stage; end'};
for k = 1:size(settings, 1), set_param(M, settings{k,1}, settings{k,2}); end
for q = [{M; T; D}; find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^N\d_')]', K.tags(q{1});  K.place_names(q{1}); end
ln = find_system(M, 'FindAll', 'on', 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'line', 'Connected', 'off');
assert(isempty(ln), 'Loose lines in: %s', strjoin(unique(get_param(ln, 'Parent')), ', '));      % a line that ends nowhere reads as 0
save_system(M, fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Models', [M '.slx']));
fprintf('%s built, %d blocks\n', M, numel(find_system(M, 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'block')));
end
