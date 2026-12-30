function build_T01_AC_Mains_Input()
%BUILD_T01_AC_MAINS_INPUT  Builds Models/T01_AC_Mains_Input.slx: topic 1 between the utility grid and topics 2 to 4.
%   Every value is a field of a struct from init_AC_Mains_Input.m. Block paths come from docs/02_Simscape_Block_Map.md.
%   Every subsystem has a mask: the struct field is typed into the mask, the block inside uses the mask name (function msk).
%   Colours: red/orange power, blue sensors, green control, yellow relay driver and solver, cyan converters, grey protection and scopes.
%   The blocks are placed by hand; Simulink.BlockDiagram.arrangeSystem is left out because it would undo the left-to-right circuit order.
%   Running it again overwrites the .slx.
evalin('base', 'init_AC_Mains_Input');
M = 'T01_AC_Mains_Input';
for l = {'simulink', 'ee_lib', 'fl_lib', 'nesl_utility'}, load_system(l{1}); end
if bdIsLoaded(M), close_system(M, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');  new_system(M);  warning(ws);

%% ------------------------------------------------ upstream: utility grid
S = sub(M, 'UP_Utility_Grid', [40 120 170 280], 'red');
b(S, 'clock', 't', 40, 100);          b(S, 'lut', 'V_rms_of_t', 110, 100, 'BreakpointsForDimension1', 'Grid.t_vec', 'Table', 'Grid.V_vec');
b(S, 'sine', 'Sine', 110, 170, 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*Grid.f', 'Phase', 'Grid.phase');
b(S, 'product', 'v_mains', 210, 130); b(S, 'step', 'Surge', 40, 240, 'Time', 'Grid.t_surge', 'After', 'Grid.V_surge');
b(S, 'tf', 'Shape_1_2_50us', 130, 240, 'Numerator', '[Grid.tau_2 0]', 'Denominator', '[Grid.tau_1*Grid.tau_2 Grid.tau_1+Grid.tau_2 1]');
b(S, 'sum', 'v_total', 290, 150, 'Inputs', '++');  b(S, 's2p', 'S2PS_v', 350, 150, 'Unit', 'V');
b(S, 'cvs', 'V_grid', 430, 150);      b(S, 'lut', 'Plug_of_t', 350, 40, 'BreakpointsForDimension1', 'Grid.t_plug', 'Table', 'Grid.plug');
b(S, 's2p', 'S2PS_plug', 430, 40);    b(S, 'spst', 'Plug', 520, 70, 'R_closed', 'Grid.R_plug', 'G_open', 'AcIn.G_open');
b(S, 'gnd', 'PE_ground', 430, 270);   b(S, 'solver', 'Solver', 340, 270, 'UseLocalSolver', 'on', 'LocalSolverChoice', 'NE_BACKWARD_EULER_ADVANCER', 'LocalSolverSampleTime', 'SimCtrl.Ts_sim');
port(S, 'L', 'Right', 620, 70);  port(S, 'N', 'Right', 620, 190);  port(S, 'PE', 'Right', 620, 250);
sig(S, {'t/1', 'V_rms_of_t/1'; 'V_rms_of_t/1', 'v_mains/1'; 'Sine/1', 'v_mains/2'; 'v_mains/1', 'v_total/1'; 'Surge/1', 'Shape_1_2_50us/1'; 'Shape_1_2_50us/1', 'v_total/2'; 'v_total/1', 'S2PS_v/1'});
sig(S, {'t/1', 'Plug_of_t/1'; 'Plug_of_t/1', 'S2PS_plug/1'});
net(S, 'S2PS_v.R1', 'V_grid.R1');  net(S, 'S2PS_plug.R1', 'Plug.L1');  net(S, 'V_grid.L1', 'Plug.L2');  net(S, 'Plug.R1', 'L');
net(S, 'V_grid.R2', 'N', 'PE', 'PE_ground.L1', 'Solver.R1');
msk(S, 'Utility grid. The RMS voltage and the plug follow a table over time, so sags and unplugging need no change of the model.', { ...
    'Mains voltage', '', '', ''
    't_vec', 'Times of the voltage table', 's', 'Grid.t_vec'
    'V_vec', 'RMS voltage at these times', 'V', 'Grid.V_vec'
    'f_grid', 'Mains frequency', 'Hz', 'Grid.f'
    'phase', 'Angle of the sine at t = 0', 'rad', 'Grid.phase'
    'Plug', '', '', ''
    't_plug', 'Times of the plug table', 's', 'Grid.t_plug'
    'plug', 'Plug in the socket (1) or pulled (0)', '-', 'Grid.plug'
    'R_plug', 'Contact resistance of the plug', 'ohm', 'Grid.R_plug'
    'G_open', 'Conductance when open', 'S', 'AcIn.G_open'
    'Surge 1.2/50 us', '', '', ''
    'V_surge', 'Height of the surge', 'V', 'Grid.V_surge'
    't_surge', 'Start of the surge', 's', 'Grid.t_surge'
    'tau_1', 'Rise time constant', 's', 'Grid.tau_1'
    'tau_2', 'Fall time constant', 's', 'Grid.tau_2'
    'Solver', '', '', ''
    'Ts_sim', 'Step of the local solver', 's', 'SimCtrl.Ts_sim'});

%% ------------------------------------------------ topic 1
T = sub(M, 'T01_AC_Mains_Input', [270 100 530 420], 'red');
P = sub(T, 'N1_Mains_Impedance', [100 60 210 160], 'orange');
b(P, 'res', 'R_L', 120, 70, 'R', 'AcIn.R_L');  b(P, 'ind', 'L_L', 220, 70, 'l', 'AcIn.L_L', 'r', '0');
b(P, 'res', 'R_N', 120, 170, 'R', 'AcIn.R_N'); b(P, 'ind', 'L_N', 220, 170, 'l', 'AcIn.L_N', 'r', '0');
port(P, 'L_IN', 'Left', 40, 70);  port(P, 'N_IN', 'Left', 40, 170);  port(P, 'L_1', 'Right', 320, 70);  port(P, 'N_1', 'Right', 320, 170);
net(P, 'L_IN', 'R_L.L1');  net(P, 'R_L.R1', 'L_L.L1');  net(P, 'L_L.R1', 'L_1');  net(P, 'N_IN', 'R_N.L1');  net(P, 'R_N.R1', 'L_N.L1');  net(P, 'L_N.R1', 'N_1');
msk(P, '[N1] Resistance and inductance of the mains wiring, after IEC 60725.', { ...
    'Line conductor L', '', '', ''
    'R_L', 'R_L, resistance of the line wire', 'ohm', 'AcIn.R_L'
    'L_L', 'L_L, inductance of the line wire', 'H', 'AcIn.L_L'
    'Neutral conductor N', '', '', ''
    'R_N', 'R_N, resistance of the neutral wire', 'ohm', 'AcIn.R_N'
    'L_N', 'L_N, inductance of the neutral wire', 'H', 'AcIn.L_N'});

P = sub(T, 'N2_Fuse_Surge_Inrush', [290 60 400 160], 'orange');
b(P, 'fuse', 'F1', 110, 100, 'prm', '2', 'I_rated', 'AcIn.I_fuse', 'I2t', 'AcIn.I2t_fuse', 'R_closed', 'AcIn.R_fuse');
b(P, 'isens', 'I_AC', 200, 100);       b(P, 'mov', 'RV1', 300, 170, 'vclamp', 'AcIn.V_mov', 'ron', 'AcIn.R_mov', 'roff', 'AcIn.R_off', 'c', 'AcIn.C_mov', 'Orientation', 'down');
b(P, 'isens', 'I_RV1', 300, 240, 'Orientation', 'down');
b(P, 'res', 'R_INR', 410, 130, 'R', 'AcIn.R_inr');  b(P, 'spst', 'K1', 410, 70, 'R_closed', 'AcIn.R_K1', 'G_open', 'AcIn.G_open');
b(P, 'in', 'K1_ON', 230, 30);          b(P, 's2p', 'K1_Driver', 310, 30);
b(P, 'p2s', 'PS2S_i', 270, 310, 'Unit', 'A');  b(P, 'out', 'i_ac', 350, 310);  b(P, 'p2s', 'PS2S_imov', 430, 240, 'Unit', 'A');  b(P, 'log', 'log_imov', 520, 240, 'VariableName', 'i_mov');
port(P, 'L_1', 'Left', 40, 100);  port(P, 'N_1', 'Left', 40, 280);  port(P, 'L_2', 'Right', 520, 100);  port(P, 'N_2', 'Right', 520, 280);
net(P, 'L_1', 'F1.L1');  net(P, 'F1.R1', 'I_AC.L1');  net(P, 'I_AC.R2', 'RV1.L1', 'R_INR.L1', 'K1.L2');  net(P, 'R_INR.R1', 'K1.R1', 'L_2');
net(P, 'RV1.R1', 'I_RV1.L1');  net(P, 'N_1', 'I_RV1.R2', 'N_2');  net(P, 'K1_Driver.R1', 'K1.L1');  net(P, 'I_AC.R1', 'PS2S_i.L1');  net(P, 'I_RV1.R1', 'PS2S_imov.L1');
sig(P, {'K1_ON/1', 'K1_Driver/1'; 'PS2S_i/1', 'i_ac/1'; 'PS2S_imov/1', 'log_imov/1'});
msk(P, '[N2] Fuse F1, varistor RV1, inrush resistor R_INR with relay contact K1.', { ...
    'Fuse F1', '', '', ''
    'I_fuse', 'F1, rated current', 'A', 'AcIn.I_fuse'
    'I2t_fuse', 'F1, melting value I2t', 'A^2*s', 'AcIn.I2t_fuse'
    'R_fuse', 'F1, resistance', 'ohm', 'AcIn.R_fuse'
    'Varistor RV1', '', '', ''
    'V_mov', 'RV1, clamping voltage', 'V', 'AcIn.V_mov'
    'R_mov', 'RV1, resistance above the clamping voltage', 'ohm', 'AcIn.R_mov'
    'R_off', 'RV1, resistance at normal voltage', 'ohm', 'AcIn.R_off'
    'C_mov', 'RV1, capacitance (this block counts in nF)', 'nF', 'AcIn.C_mov'
    'Inrush limiter', '', '', ''
    'R_inr', 'R_INR, inrush resistor', 'ohm', 'AcIn.R_inr'
    'R_K1', 'K1, closed contact', 'ohm', 'AcIn.R_K1'
    'G_open', 'K1, conductance when open', 'S', 'AcIn.G_open'});

P = sub(T, 'N3_X_Capacitor_Discharge', [480 60 590 160], 'orange');
b(P, 'cap', 'C_X2', 140, 120, 'c', 'AcIn.C_x2', 'r', 'AcIn.ESR_x', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'AcIn.V_x0', 'Orientation', 'down');
b(P, 'res', 'R_DIS', 230, 120, 'R', 'AcIn.R_dis', 'Orientation', 'down');  b(P, 'vsens', 'V_X', 320, 120, 'Orientation', 'down');
b(P, 'p2s', 'PS2S_vx', 400, 200, 'Unit', 'V');  b(P, 'log', 'log_vx', 480, 200, 'VariableName', 'v_x');
port(P, 'L_2', 'Left', 40, 50);  port(P, 'N_2', 'Left', 40, 190);  port(P, 'L_3', 'Right', 460, 50);  port(P, 'N_3', 'Right', 460, 250);
net(P, 'L_2', 'C_X2.L1', 'R_DIS.L1', 'V_X.L1', 'L_3');  net(P, 'N_2', 'C_X2.R1', 'R_DIS.R1', 'V_X.R2', 'N_3');  net(P, 'V_X.R1', 'PS2S_vx.L1');  sig(P, {'PS2S_vx/1', 'log_vx/1'});
msk(P, '[N3] X capacitor on the mains side and its discharge resistor.', { ...
    'Capacitor C_X2', '', '', ''
    'C_x2', 'C_X2, capacitance', 'F', 'AcIn.C_x2'
    'ESR_x', 'C_X2, series resistance', 'ohm', 'AcIn.ESR_x'
    'V_x0', 'C_X2, voltage at t = 0', 'V', 'AcIn.V_x0'
    'Discharge', '', '', ''
    'R_dis', 'R_DIS, discharge resistor', 'ohm', 'AcIn.R_dis'});

P = sub(T, 'N4_EMI_Filter', [670 60 780 180], 'orange');
b(P, 'mutual', 'L3', 130, 130, 'L1', 'AcIn.L_cm', 'L2', 'AcIn.L_cm', 'k', 'AcIn.k_cm', 'r', '[AcIn.R_cm AcIn.R_cm]', 'g', '[AcIn.G_cm AcIn.G_cm]');
b(P, 'cap', 'C_Y1', 250, 270, 'c', 'AcIn.C_y', 'r', 'AcIn.ESR_y', 'Orientation', 'down');  b(P, 'cap', 'C_Y2', 330, 270, 'c', 'AcIn.C_y', 'r', 'AcIn.ESR_y', 'Orientation', 'down');
b(P, 'ind', 'L2', 420, 60, 'l', 'AcIn.L_dm', 'r', 'AcIn.R_dm');
b(P, 'cap', 'C_X1', 520, 130, 'c', 'AcIn.C_x1', 'r', 'AcIn.ESR_x', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'AcIn.V_x0', 'Orientation', 'down');
b(P, 'res', 'R_XD', 610, 100, 'R', 'AcIn.R_xd', 'Orientation', 'down');
b(P, 'cap', 'C_XD', 610, 160, 'c', 'AcIn.C_xd', 'r', 'AcIn.ESR_x', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'AcIn.V_x0', 'Orientation', 'down');
port(P, 'L_3', 'Left', 40, 60);  port(P, 'N_3', 'Left', 40, 200);  port(P, 'PE', 'Left', 40, 340);  port(P, 'L_4', 'Right', 720, 60);  port(P, 'N_4', 'Right', 720, 200);
net(P, 'L_3', 'L3.L1');  net(P, 'L3.L2', 'L2.L1', 'C_Y1.L1');  net(P, 'N_3', 'L3.R1');  net(P, 'L3.R2', 'C_Y2.L1', 'C_X1.R1', 'C_XD.R1', 'N_4');
net(P, 'L2.R1', 'C_X1.L1', 'R_XD.L1', 'L_4');  net(P, 'R_XD.R1', 'C_XD.L1');  net(P, 'C_Y1.R1', 'C_Y2.R1', 'PE');
msk(P, '[N4] Common-mode choke L3, differential choke L2, Y and X capacitors, damping branch.', { ...
    'Common-mode choke L3', '', '', ''
    'L_cm', 'L3, inductance of each winding', 'H', 'AcIn.L_cm'
    'k_cm', 'L3, coupling of the windings', '-', 'AcIn.k_cm'
    'R_cm', 'L3, resistance of each winding', 'ohm', 'AcIn.R_cm'
    'G_cm', 'L3, leakage conductance', 'S', 'AcIn.G_cm'
    'Differential choke L2', '', '', ''
    'L_dm', 'L2, inductance', 'H', 'AcIn.L_dm'
    'R_dm', 'L2, resistance', 'ohm', 'AcIn.R_dm'
    'Y capacitors C_Y1, C_Y2', '', '', ''
    'C_y', 'C_Y1 and C_Y2, capacitance', 'F', 'AcIn.C_y'
    'ESR_y', 'C_Y1 and C_Y2, series resistance', 'ohm', 'AcIn.ESR_y'
    'X capacitor C_X1 and damping R_XD, C_XD', '', '', ''
    'C_x1', 'C_X1, capacitance', 'F', 'AcIn.C_x1'
    'C_xd', 'C_XD, damping capacitor', 'F', 'AcIn.C_xd'
    'R_xd', 'R_XD, damping resistor', 'ohm', 'AcIn.R_xd'
    'ESR_x', 'C_X1 and C_XD, series resistance', 'ohm', 'AcIn.ESR_x'
    'V_x0', 'C_X1 and C_XD, voltage at t = 0', 'V', 'AcIn.V_x0'});

P = sub(T, 'N5_Sensing_Zero_Crossing', [480 250 590 350], 'blue');
b(P, 'vsens', 'V_AC', 110, 100, 'Orientation', 'down');  b(P, 'p2s', 'PS2S_vac', 180, 170, 'Unit', 'V');  b(P, 'gain', 'K_div', 250, 170, 'Gain', 'AcIn.K_div');
b(P, 'tf', 'RC_filter', 330, 170, 'Numerator', '[1]', 'Denominator', '[AcIn.tau_f 1]');  b(P, 'sat', 'ADC_range', 420, 170, 'UpperLimit', 'AcIn.V_adc', 'LowerLimit', '-AcIn.V_adc');
b(P, 'zoh', 'ADC_sample', 490, 170, 'SampleTime', 'SimCtrl.Ts_ctrl');  b(P, 'quant', 'ADC_12bit', 560, 170, 'QuantizationInterval', 'AcIn.LSB');  b(P, 'gain', 'to_volts', 630, 170, 'Gain', '1/AcIn.K_div');
b(P, 'relay', 'ZC_detector', 730, 170, 'OnSwitchValue', 'AcIn.V_zc', 'OffSwitchValue', '-AcIn.V_zc', 'OnOutputValue', '1', 'OffOutputValue', '0');
b(P, 'zoh', 'RMS_sample', 730, 250, 'SampleTime', 'AcIn.Ts_rms');  b(P, 'product', 'square', 800, 250);  b(P, 'fir', 'half_cycle_mean', 880, 250, 'Coefficients', 'ones(1,AcIn.N_rms)/AcIn.N_rms');  b(P, 'sqrt', 'root', 970, 250);
b(P, 'out', 'v_ac', 730, 100);  b(P, 'out', 'half_wave', 830, 170);  b(P, 'log', 'log_half_wave', 850, 110, 'VariableName', 'half_wave');  b(P, 'out', 'V_RMS', 1040, 250);
port(P, 'L_4', 'Left', 40, 50);  port(P, 'N_4', 'Left', 40, 230);
net(P, 'L_4', 'V_AC.L1');  net(P, 'N_4', 'V_AC.R2');  net(P, 'V_AC.R1', 'PS2S_vac.L1');
sig(P, {'PS2S_vac/1', 'K_div/1'; 'K_div/1', 'RC_filter/1'; 'RC_filter/1', 'ADC_range/1'; 'ADC_range/1', 'ADC_sample/1'; 'ADC_sample/1', 'ADC_12bit/1'; 'ADC_12bit/1', 'to_volts/1'});
sig(P, {'to_volts/1', 'v_ac/1'; 'to_volts/1', 'ZC_detector/1'; 'ZC_detector/1', 'half_wave/1'; 'ZC_detector/1', 'log_half_wave/1'; 'to_volts/1', 'RMS_sample/1'; 'RMS_sample/1', 'square/1'; 'RMS_sample/1', 'square/2'; 'square/1', 'half_cycle_mean/1'; 'half_cycle_mean/1', 'root/1'; 'root/1', 'V_RMS/1'});
msk(P, '[N5] Measures the mains voltage, finds the zero crossings and the RMS value of each half cycle.', { ...
    'Divider, filter and converter', '', '', ''
    'K_div', 'Divider and isolated amplifier, ratio', 'V/V', 'AcIn.K_div'
    'tau_f', 'R_F and C_F, time constant', 's', 'AcIn.tau_f'
    'V_adc', 'Converter range, plus and minus', 'V', 'AcIn.V_adc'
    'LSB', 'One step of the 12-bit converter', 'V', 'AcIn.LSB'
    'Ts_ctrl', 'Sample time of the controller', 's', 'SimCtrl.Ts_ctrl'
    'Zero crossing', '', '', ''
    'V_zc', 'Hysteresis, plus and minus', 'V', 'AcIn.V_zc'
    'RMS value', '', '', ''
    'Ts_rms', 'Sample time of the RMS value', 's', 'AcIn.Ts_rms'
    'N_rms', 'Samples in one half cycle', '-', 'AcIn.N_rms'});

P = sub(T, 'N6_Lockout_Brownout_Dropout', [290 250 400 350], 'grey');
b(P, 'in', 'v_ac', 40, 60);  b(P, 'in', 'half_wave', 40, 150);  b(P, 'in', 'V_RMS', 40, 260);
b(P, 'abs', 'size', 110, 60);  b(P, 'cmp', 'above_V_live', 190, 60, 'relop', '>', 'const', 'AcIn.V_live');
one(P, 'one_a', 190, 5);  dti(P, 'Dropout_timer', 280, 40, 'level');   b(P, 'cmp', 'not_lost', 370, 40, 'relop', '<', 'const', 'AcIn.t_lost');
one(P, 'one_b', 190, 112); dti(P, 'Unplug_timer', 280, 140, 'either'); b(P, 'cmp', 'has_crossings', 370, 140, 'relop', '<', 'const', 'AcIn.t_nozc');
b(P, 'relay', 'Brownout_82_75', 190, 230, 'OnSwitchValue', 'AcIn.V_on', 'OffSwitchValue', 'AcIn.V_off', 'OnOutputValue', '1', 'OffOutputValue', '0');
b(P, 'relay', 'Too_high_275_270', 190, 290, 'OnSwitchValue', 'AcIn.V_hi', 'OffSwitchValue', 'AcIn.V_hi_ok', 'OnOutputValue', '0', 'OffOutputValue', '1');
b(P, 'and4', 'AC_GOOD', 460, 160);  b(P, 'not', 'not_good', 540, 230);  one(P, 'one_c', 540, 120);  dti(P, 'Good_timer', 620, 160, 'level');
b(P, 'cmp', 'good_200ms', 700, 160, 'relop', '>=', 'const', 'AcIn.t_good');  b(P, 'and2', 'ok', 780, 160);
b(P, 'delay', 'last_half_wave', 620, 300, 'SampleTime', 'SimCtrl.Ts_ctrl');  b(P, 'ne', 'crossing', 700, 290);  b(P, 'switch', 'at_crossing', 870, 260);  b(P, 'delay', 'last_K1', 870, 330, 'SampleTime', 'SimCtrl.Ts_ctrl', 'Orientation', 'left');
b(P, 'and2', 'K1', 950, 220);  b(P, 'not', 'K1_off', 1010, 290);  one(P, 'one_d', 1010, 170);  dti(P, 'Relay_timer', 1090, 210, 'level');  b(P, 'cmp', 'closed_20ms', 1170, 210, 'relop', '>=', 'const', 'AcIn.t_pfc');  b(P, 'and2', 'run', 1250, 220);
b(P, 'conv', 'num_1', 1330, 100);  b(P, 'conv', 'num_2', 1330, 160);  b(P, 'conv', 'num_3', 1330, 220);
b(P, 'out', 'AC_OK', 1410, 100);  b(P, 'out', 'K1_ON', 1410, 160);  b(P, 'out', 'PFC_EN', 1410, 220);
sig(P, {'v_ac/1', 'size/1'; 'size/1', 'above_V_live/1'; 'one_a/1', 'Dropout_timer/1'; 'above_V_live/1', 'Dropout_timer/2'; 'Dropout_timer/1', 'not_lost/1'; 'one_b/1', 'Unplug_timer/1'; 'half_wave/1', 'Unplug_timer/2'; 'Unplug_timer/1', 'has_crossings/1'});
sig(P, {'V_RMS/1', 'Brownout_82_75/1'; 'V_RMS/1', 'Too_high_275_270/1'; 'not_lost/1', 'AC_GOOD/1'; 'has_crossings/1', 'AC_GOOD/2'; 'Brownout_82_75/1', 'AC_GOOD/3'; 'Too_high_275_270/1', 'AC_GOOD/4'});
sig(P, {'AC_GOOD/1', 'not_good/1'; 'one_c/1', 'Good_timer/1'; 'not_good/1', 'Good_timer/2'; 'Good_timer/1', 'good_200ms/1'; 'good_200ms/1', 'ok/1'; 'AC_GOOD/1', 'ok/2'; 'ok/1', 'num_1/1'; 'num_1/1', 'AC_OK/1'});
sig(P, {'half_wave/1', 'last_half_wave/1'; 'half_wave/1', 'crossing/1'; 'last_half_wave/1', 'crossing/2'; 'ok/1', 'at_crossing/1'; 'crossing/1', 'at_crossing/2'; 'last_K1/1', 'at_crossing/3'; 'at_crossing/1', 'K1/2'; 'ok/1', 'K1/1'; 'K1/1', 'last_K1/1'});
sig(P, {'K1/1', 'num_2/1'; 'num_2/1', 'K1_ON/1'; 'K1/1', 'K1_off/1'; 'one_d/1', 'Relay_timer/1'; 'K1_off/1', 'Relay_timer/2'; 'Relay_timer/1', 'closed_20ms/1'; 'closed_20ms/1', 'run/1'; 'K1/1', 'run/2'; 'run/1', 'num_3/1'; 'num_3/1', 'PFC_EN/1'});
msk(P, '[N6] Decides if the mains is good, closes K1 at a zero crossing and then enables the PFC.', { ...
    'Is the mains there?', '', '', ''
    'V_live', 'A live mains is above this', 'V', 'AcIn.V_live'
    't_lost', 'Mains missing after', 's', 'AcIn.t_lost'
    't_nozc', 'Plug pulled: no crossing for', 's', 'AcIn.t_nozc'
    'RMS window', '', '', ''
    'V_on', 'Start above (brownout)', 'V', 'AcIn.V_on'
    'V_off', 'Stop below (brownout)', 'V', 'AcIn.V_off'
    'V_hi', 'Stop above (too high)', 'V', 'AcIn.V_hi'
    'V_hi_ok', 'Start again below (too high)', 'V', 'AcIn.V_hi_ok'
    'Start sequence', '', '', ''
    't_good', 'Mains good before AC_OK', 's', 'AcIn.t_good'
    't_pfc', 'K1 closed before PFC_EN', 's', 'AcIn.t_pfc'
    'Ts_ctrl', 'Sample time of the controller', 's', 'SimCtrl.Ts_ctrl'});

port(T, 'L_IN', 'Left', 30, 85);  port(T, 'N_IN', 'Left', 30, 135);  port(T, 'PE', 'Left', 30, 210);  port(T, 'L_OUT', 'Right', 880, 85);  port(T, 'N_OUT', 'Right', 880, 145);
b(T, 'out', 'v_ac', 880, 250);  b(T, 'out', 'V_RMS', 880, 290);  b(T, 'out', 'AC_OK', 880, 400);  b(T, 'out', 'K1_ON', 880, 440);  b(T, 'out', 'PFC_EN', 880, 480);  b(T, 'out', 'i_ac', 880, 210);
net(T, 'L_IN', 'N1_Mains_Impedance.L1');  net(T, 'N_IN', 'N1_Mains_Impedance.L2');  net(T, 'N1_Mains_Impedance.R1', 'N2_Fuse_Surge_Inrush.L1');  net(T, 'N1_Mains_Impedance.R2', 'N2_Fuse_Surge_Inrush.L2');
net(T, 'N2_Fuse_Surge_Inrush.R1', 'N3_X_Capacitor_Discharge.L1');  net(T, 'N2_Fuse_Surge_Inrush.R2', 'N3_X_Capacitor_Discharge.L2');  net(T, 'N3_X_Capacitor_Discharge.R1', 'N4_EMI_Filter.L1');  net(T, 'N3_X_Capacitor_Discharge.R2', 'N4_EMI_Filter.L2');
net(T, 'PE', 'N4_EMI_Filter.L3');  net(T, 'N4_EMI_Filter.R1', 'L_OUT', 'N5_Sensing_Zero_Crossing.L1');  net(T, 'N4_EMI_Filter.R2', 'N_OUT', 'N5_Sensing_Zero_Crossing.L2');
A = 'N5_Sensing_Zero_Crossing/';  B = 'N6_Lockout_Brownout_Dropout/';
sig(T, {[A '1'], [B '1']; [A '2'], [B '2']; [A '3'], [B '3']; [B '2'], 'N2_Fuse_Surge_Inrush/1'; 'N2_Fuse_Surge_Inrush/1', 'i_ac/1'; [A '1'], 'v_ac/1'; [A '3'], 'V_RMS/1'; [B '1'], 'AC_OK/1'; [B '2'], 'K1_ON/1'; [B '3'], 'PFC_EN/1'});

%% ------------------------------------------------ downstream stub: topics 2 to 4
D = sub(M, 'DOWN_T02_Bridge_T03_PFC_T04_Bus', [720 120 880 300], 'red');
port(D, 'L', 'Left', 30, 100);  port(D, 'N', 'Left', 30, 240);  port(D, 'PE', 'Left', 30, 420);  b(D, 'in', 'PFC_EN', 30, 560);  b(D, 'in', 'V_RMS', 30, 640);
b(D, 'sine', 'dm_noise', 60, 20, 'Amplitude', 'Down.I_dm', 'Frequency', '2*pi*AcIn.f_n');  b(D, 's2p', 'S2PS_dm', 140, 20, 'Unit', 'A');  b(D, 'ccs', 'I_DM', 130, 150);
b(D, 'sine', 'cm_noise', 60, 350, 'Amplitude', 'Down.I_cm', 'Frequency', '2*pi*AcIn.f_n');  b(D, 's2p', 'S2PS_cm', 140, 350, 'Unit', 'A');  b(D, 'ccs', 'I_CM', 200, 330);
dio = {'Vf', 'Boost.Vf_br', 'Ron', 'Boost.Rf_br', 'Orientation', 'up'};
b(D, 'diode', 'D1', 280, 80, dio{:});  b(D, 'diode', 'D2', 350, 80, dio{:});  b(D, 'diode', 'D3', 280, 270, dio{:});  b(D, 'diode', 'D4', 350, 270, dio{:});
b(D, 'cap', 'C_IN', 430, 170, 'c', 'Down.C_in', 'r', 'Down.ESR_in', 'Orientation', 'down');  b(D, 'vsens', 'V_RECT', 500, 170, 'Orientation', 'down');  b(D, 'ccs', 'PFC_in', 590, 170, 'Orientation', 'up');
b(D, 'diode', 'D6', 660, 40, 'Vf', 'Down.Vf_D6', 'Ron', 'Down.R_D6');  b(D, 'ccs', 'PFC_out', 740, 170);
b(D, 'cap', 'C_BUS', 820, 170, 'c', 'Down.C_bus', 'r', 'Down.ESR', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'Down.V_bus0', 'Orientation', 'down');
b(D, 'ccs', 'Load', 930, 170, 'Orientation', 'up');  b(D, 'vsens', 'V_BUS', 1040, 170, 'Orientation', 'down');  b(D, 'cap', 'C_par', 350, 400, 'c', 'Down.C_par', 'r', 'Down.R_par', 'Orientation', 'left');
net(D, 'S2PS_dm.R1', 'I_DM.R1');  net(D, 'S2PS_cm.R1', 'I_CM.R1');
net(D, 'L', 'I_DM.L1', 'D3.R1', 'D1.L1');  net(D, 'N', 'I_DM.R2', 'I_CM.L1', 'D4.R1', 'D2.L1');  net(D, 'PE', 'I_CM.R2', 'C_par.R1');
net(D, 'D1.R1', 'D2.R1', 'C_IN.L1', 'V_RECT.L1', 'PFC_in.R2', 'D6.L1');  net(D, 'D6.R1', 'PFC_out.L1', 'C_BUS.L1', 'Load.R2', 'V_BUS.L1');
net(D, 'D3.L1', 'D4.L1', 'C_IN.R1', 'V_RECT.R2', 'PFC_in.L1', 'PFC_out.R2', 'C_BUS.R1', 'Load.L1', 'V_BUS.R2', 'C_par.L1');
b(D, 'p2s', 'PS2S_vr', 520, 480, 'Unit', 'V');  b(D, 'p2s', 'PS2S_vb', 1060, 480, 'Unit', 'V');  net(D, 'V_RECT.R1', 'PS2S_vr.L1');  net(D, 'V_BUS.R1', 'PS2S_vb.L1');
b(D, 'const', 'V_ref', 120, 500, 'Value', 'Specs.Vout_bus');  b(D, 'zoh', 'sample_vb', 120, 720, 'SampleTime', 'SimCtrl.Ts_ctrl');  b(D, 'sum', 'error', 190, 510, 'Inputs', '+-');
b(D, 'gain', 'Kp', 260, 500, 'Gain', 'Ctrl.Kp');  b(D, 'gain', 'Ki', 260, 570, 'Gain', 'Ctrl.Ki');  b(D, 'not', 'off', 120, 600);
b(D, 'dti', 'Integral', 340, 580, 'SampleTime', 'SimCtrl.Ts_ctrl', 'ExternalReset', 'level', 'LimitOutput', 'on', 'UpperSaturationLimit', 'AcIn.P_lim', 'LowerSaturationLimit', '0');
b(D, 'sum', 'P_sum', 420, 540, 'Inputs', '++');  b(D, 'sat', 'P_limit', 480, 540, 'UpperLimit', 'AcIn.P_lim', 'LowerLimit', '0');  b(D, 'sat', 'V_rms_min', 260, 640, 'UpperLimit', 'Down.V_rms_hi', 'LowerLimit', 'Down.V_rms_lo');
b(D, 'pdd', 'g', 570, 580);  b(D, 'product', 'g_on', 650, 580);  b(D, 'product', 'i_in', 730, 540);  b(D, 's2p', 'S2PS_in', 810, 470, 'Unit', 'A');
b(D, 'product', 'p_in', 730, 620);  b(D, 'gain', 'eta', 800, 620, 'Gain', 'Down.eta');  b(D, 'sat', 'V_bus_min', 800, 700, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_bus_lo');  b(D, 'div', 'i_out', 890, 640);  b(D, 's2p', 'S2PS_out', 970, 560, 'Unit', 'A');
b(D, 'relay', 'Load_385_350', 890, 730, 'OnSwitchValue', 'Down.V_ld_on', 'OffSwitchValue', 'Down.V_ld_off', 'OnOutputValue', '1', 'OffOutputValue', '0');  b(D, 'gain', 'P_load', 970, 730, 'Gain', 'Down.P_load');  b(D, 'div', 'i_load', 1050, 700);  b(D, 's2p', 'S2PS_load', 1130, 640, 'Unit', 'A');
b(D, 'tf', 'filter_vr', 600, 480, 'Numerator', '[1]', 'Denominator', '[Down.tau_s 1]');  b(D, 'tf', 'filter_vb', 1150, 480, 'Numerator', '[1]', 'Denominator', '[Down.tau_s 1]');      % without these two filters: algebraic loop
b(D, 'log', 'log_vr', 690, 440, 'VariableName', 'v_rect');  b(D, 'out', 'v_bus', 1240, 480);
sig(D, {'dm_noise/1', 'S2PS_dm/1'; 'cm_noise/1', 'S2PS_cm/1'; 'PS2S_vr/1', 'filter_vr/1'; 'PS2S_vb/1', 'filter_vb/1'; 'filter_vb/1', 'sample_vb/1'; 'V_ref/1', 'error/1'; 'sample_vb/1', 'error/2'; 'error/1', 'Kp/1'; 'error/1', 'Ki/1'; 'Ki/1', 'Integral/1'; 'PFC_EN/1', 'off/1'; 'off/1', 'Integral/2'; 'Kp/1', 'P_sum/1'; 'Integral/1', 'P_sum/2'; 'P_sum/1', 'P_limit/1'});
sig(D, {'V_RMS/1', 'V_rms_min/1'; 'P_limit/1', 'g/1'; 'V_rms_min/1', 'g/2'; 'V_rms_min/1', 'g/3'; 'g/1', 'g_on/1'; 'PFC_EN/1', 'g_on/2'; 'g_on/1', 'i_in/1'; 'filter_vr/1', 'i_in/2'; 'i_in/1', 'S2PS_in/1'; 'i_in/1', 'p_in/1'; 'filter_vr/1', 'p_in/2'; 'p_in/1', 'eta/1'; 'eta/1', 'i_out/1'; 'V_bus_min/1', 'i_out/2'; 'i_out/1', 'S2PS_out/1'});
sig(D, {'sample_vb/1', 'V_bus_min/1'; 'sample_vb/1', 'Load_385_350/1'; 'Load_385_350/1', 'P_load/1'; 'P_load/1', 'i_load/1'; 'V_bus_min/1', 'i_load/2'; 'i_load/1', 'S2PS_load/1'; 'PS2S_vr/1', 'log_vr/1'; 'PS2S_vb/1', 'v_bus/1'});
net(D, 'S2PS_in.R1', 'PFC_in.R1');  net(D, 'S2PS_out.R1', 'PFC_out.R1');  net(D, 'S2PS_load.R1', 'Load.R1');
msk(D, 'Stand-in for topics 2 to 4: bridge D1 to D4, averaged PFC, 400 V bus and load.', { ...
    'Bridge D1 to D4 and C_IN', '', '', ''
    'Vf_br', 'D1 to D4, forward voltage', 'V', 'Boost.Vf_br'
    'Rf_br', 'D1 to D4, resistance', 'ohm', 'Boost.Rf_br'
    'C_in', 'C_IN, capacitance', 'F', 'Down.C_in'
    'ESR_in', 'C_IN, series resistance', 'ohm', 'Down.ESR_in'
    'Bypass diode D6 and C_BUS', '', '', ''
    'Vf_D6', 'D6, forward voltage', 'V', 'Down.Vf_D6'
    'R_D6', 'D6, resistance', 'ohm', 'Down.R_D6'
    'C_bus', 'C_BUS, capacitance', 'F', 'Down.C_bus'
    'ESR', 'C_BUS, series resistance', 'ohm', 'Down.ESR'
    'V_bus0', 'C_BUS, voltage at t = 0', 'V', 'Down.V_bus0'
    'C_par', 'Stray capacitance PGND to earth', 'F', 'Down.C_par'
    'R_par', 'Resistance of this path', 'ohm', 'Down.R_par'
    'Averaged PFC', '', '', ''
    'V_bus_ref', 'Bus voltage, target', 'V', 'Specs.Vout_bus'
    'Kp', 'Voltage loop, proportional gain', 'W/V', 'Ctrl.Kp'
    'Ki', 'Voltage loop, integral gain', 'W/(V*s)', 'Ctrl.Ki'
    'P_lim', 'Highest input power', 'W', 'AcIn.P_lim'
    'eta', 'Efficiency of the PFC stage', '-', 'Down.eta'
    'Ts_ctrl', 'Sample time of the controller', 's', 'SimCtrl.Ts_ctrl'
    'Load', '', '', ''
    'P_load', 'Load power', 'W', 'Down.P_load'
    'V_ld_on', 'Load starts above', 'V', 'Down.V_ld_on'
    'V_ld_off', 'Load stops below', 'V', 'Down.V_ld_off'
    'Limits and filters of the calculation', '', '', ''
    'V_rms_lo', 'Lowest RMS value used', 'V', 'Down.V_rms_lo'
    'V_rms_hi', 'Highest RMS value used', 'V', 'Down.V_rms_hi'
    'V_bus_lo', 'Lowest bus voltage used', 'V', 'Down.V_bus_lo'
    'V_bus_hi', 'Highest bus voltage used', 'V', 'Down.V_bus_hi'
    'tau_s', 'Filter of the voltage sensors', 's', 'Down.tau_s'
    'Noise sources for the filter test', '', '', ''
    'I_dm', 'Differential noise, peak', 'A', 'Down.I_dm'
    'I_cm', 'Common-mode noise, peak', 'A', 'Down.I_cm'
    'f_n', 'Noise frequency', 'Hz', 'AcIn.f_n'});

%% ------------------------------------------------ top level
G = 'UP_Utility_Grid';  A = 'T01_AC_Mains_Input';  B = 'DOWN_T02_Bridge_T03_PFC_T04_Bus';
net(M, [G '.R1'], [A '.L1']);  net(M, [G '.R2'], [A '.L2']);  net(M, [G '.R3'], [A '.L3']);
m = Simulink.Mask.create(T);  m.Type = A;  m.Description = 'Topic 1. Open it to see the six subsystems [N1] to [N6]; every value is in their masks.';  m.Display = 'disp(''TOPIC 1'')';  m.IconOpaque = 'opaque-with-ports';
% signals: one vertical lane per signal, so that no wire runs on another one or through a name
b(M, 'scope', 'Scope', 1070, 620);  set_param([M '/Scope'], 'Position', [1040 470 1100 764]);  cfg = get_param([M '/Scope'], 'ScopeConfiguration');  cfg.NumInputPorts = '7';  cfg.LayoutDimensions = [7 1];
names = {'v_ac', 'V_RMS', 'AC_OK', 'K1_ON', 'PFC_EN', 'i_ac', 'v_bus'};
o = [arrayfun(@(k) out_(get_param(T, 'PortHandles'), k), 1:6, 'UniformOutput', false) {out_(get_param(D, 'PortHandles'), 1)}];
i_b = get_param(D, 'PortHandles');  i_s = get_param([M '/Scope'], 'PortHandles');  lane = [602 590 578 566 554 542 900];
for k = 1:7
    p = o{k};  e = get_param(i_s.Inport(k), 'Position');  add_line(M, [p; lane(k) p(2); lane(k) e(2); e]);
    b(M, 'log', ['log_' names{k}], 965, e(2) + 22, 'VariableName', names{k}, 'ShowName', 'off');  h = get_param([M '/log_' names{k}], 'PortHandles');  add_line(M, [918 e(2); 918 e(2)+22; get_param(h.Inport, 'Position')]);
end
for q = [1 2 3; 620 635 690]                                           % L_OUT, N_OUT and PE go to the bridge
    e = get_param(i_b.LConn(q(1)), 'Position');  h = get_param(T, 'PortHandles');
    if q(1) < 3, p = get_param(h.RConn(q(1)), 'Position');  v = [p; q(2) p(2)]; else, p = get_param(h.LConn(3), 'Position');  v = [p; 255 p(2); 255 455; q(2) 455]; end
    add_line(M, [v; q(2) e(2); e]);
end
for q = [5 2; 1 2; 670 650]                                            % PFC_EN and V_RMS also go to the PFC
    e = get_param(i_b.Inport(q(2)), 'Position');  add_line(M, [lane(q(1)) o{q(1)}(2); q(3) o{q(1)}(2); q(3) e(2); e]);
end
settings = {'Solver', 'ode23'; 'StopTime', 'SimCtrl.T_stop'; 'MaxStep', '1e-3'; 'RelTol', '1e-4'; 'ReturnWorkspaceOutputs', 'on'; 'SimscapeLogType', 'all'; 'SimscapeLogName', 'simlog'
            'SimscapeLogLimitData', 'on'; 'SimscapeLogDataHistory', 20000; 'InitFcn', 'if ~exist(''AcIn'', ''var''), init_AC_Mains_Input; end'};
for k = 1:size(settings, 1), set_param(M, settings{k,1}, settings{k,2}); end
for q = [{M; T; S; D}; find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^N\d_')]', place_names(q{1}); end
save_system(M, fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Models', [M '.slx']));
fprintf('%s built, %d blocks\n', M, numel(find_system(M, 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'block')));
end

%% ======================================================================= helpers
function p = out_(h, k),  p = get_param(h.Outport(k), 'Position');  end

function p = sub(sys, name, pos, col)
p = [sys '/' name];  add_block('built-in/Subsystem', p, 'Position', pos, 'BackgroundColor', colour(col), 'ContentPreviewEnabled', 'off');
end

function msk(p, about, q)
% Mask of one subsystem. q: one row per parameter {name, prompt, unit, struct field}; a row with one text only starts a new group.
% The struct field moves into the mask, and every block inside uses the mask name instead. Nothing may be left over on either side.
[~, name] = fileparts(p);  m = Simulink.Mask.create(p);  m.Type = name;  m.Description = about;
tag = regexp(name, '^N\d', 'match', 'once');  if isempty(tag), tag = extractBefore([name '_'], '_'); end
m.Display = sprintf('disp(''%s'')', tag);  m.IconOpaque = 'opaque-with-ports';
if isempty(m.getDialogControl('DescGroupVar'))                        % the same start as in the Mask Editor
    h = m.addDialogControl('Type', 'group', 'Name', 'DescGroupVar', 'Prompt', '%<MaskType>');  h.addDialogControl('Type', 'text', 'Name', 'DescTextVar', 'Prompt', '%<MaskDescription>');
end
top = m.getDialogControl('ParameterGroupVar');  if isempty(top), top = m.addDialogControl('Type', 'group', 'Name', 'ParameterGroupVar', 'Prompt', 'Parameters'); end
g = 'ParameterGroupVar';  B = setdiff(find_system(p, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'Type', 'block'), {p});  used = false(size(q, 1), 1);
for i = 1:size(q, 1)
    if isempty(q{i,4}), g = sprintf('Group_%d', i);  used(i) = true;  top.addDialogControl('Type', 'group', 'Name', g, 'Prompt', q{i,1});  continue, end
    m.addParameter('Type', 'edit', 'Name', q{i,1}, 'Prompt', sprintf('%s (%s)', q{i,2}, q{i,3}), 'Value', q{i,4}, 'Evaluate', 'on', 'Container', g);
end
for k = 1:numel(B)
    d = get_param(B{k}, 'DialogParameters');  if isempty(d), continue, end
    for f = fieldnames(d)'
        try v = get_param(B{k}, f{1}); catch, continue, end
        if ~ischar(v), continue, end
        w = v;
        for i = find(~cellfun(@isempty, q(:,4)))'
            n = regexprep(w, ['(?<![\w.])' regexptranslate('escape', q{i,4}) '(?!\w)'], q{i,1});  used(i) = used(i) | ~strcmp(n, w);  w = n;
        end
        if ~strcmp(v, w), set_param(B{k}, f{1}, w); end
        assert(isempty(regexp(w, '(?<![\w.])(AcIn|Grid|Down|SimCtrl|Specs|Boost|Ctrl)\.\w', 'once')), '%s, %s = %s is not in the mask', B{k}, f{1}, w);
    end
end
assert(all(used), '%s: mask parameter %s is not used inside', name, strjoin(q(~used, 1)', ', '));
end

function c = colour(n)
q = struct('red', [1 .62 .53], 'orange', [1 .80 .55], 'blue', [.70 .84 1], 'green', [.74 .91 .72], 'yellow', [1 .92 .50], 'cyan', [.68 .94 .95], 'grey', [.84 .86 .89]);
c = sprintf('[%.2f %.2f %.2f]', q.(n));
end

function b(sys, kind, name, x, y, varargin)
% One block with its centre at x, y. kind: library path, size and colour.
E = 'fl_lib/Electrical/';  NL = newline;
q = {'res', 'ee_lib/Passive/Resistor', 40 20 'orange';  'cap', 'ee_lib/Passive/Capacitor', 40 20 'orange';  'ind', 'ee_lib/Passive/Inductor', 50 20 'orange'; 'mutual', 'ee_lib/Passive/Transformers/Mutual Inductor', 50 60 'orange'
     'mov', 'ee_lib/Passive/Varistor', 40 20 'orange';  'fuse', 'ee_lib/Switches & Breakers/Fuse', 40 20 'orange';  'spst', 'ee_lib/Switches & Breakers/SPST Switch', 40 40 'orange';  'diode', ['ee_lib/Semiconductors &' NL 'Converters/Diode'], 30 30 'orange'
     'cvs', [E 'Electrical Sources/Controlled Voltage' NL 'Source'], 40 40 'red';  'ccs', [E 'Electrical Sources/Controlled Current' NL 'Source'], 40 40 'red';  'gnd', [E 'Electrical Elements/Electrical Reference'], 30 30 'red'
     'vsens', [E 'Electrical Sensors/Voltage Sensor'], 40 40 'blue';  'isens', [E 'Electrical Sensors/Current Sensor'], 40 40 'blue'
     's2p', ['nesl_utility/Simulink-PS' NL 'Converter'], 20 20 'cyan';  'p2s', ['nesl_utility/PS-Simulink' NL 'Converter'], 20 20 'cyan';  'solver', ['nesl_utility/Solver' NL 'Configuration'], 50 30 'yellow'
     'clock', 'simulink/Sources/Clock', 20 20 'grey';  'sine', 'simulink/Sources/Sine Wave', 40 30 'red';  'step', 'simulink/Sources/Step', 30 30 'red';  'const', 'simulink/Sources/Constant', 40 24 'green'
     'lut', 'simulink/Lookup Tables/1-D Lookup Table', 40 30 'red';  'product', 'simulink/Math Operations/Product', 30 30 'green';  'pdd', 'simulink/Math Operations/Product', 30 50 'green';  'div', 'simulink/Math Operations/Divide', 30 40 'green'
     'sum', 'simulink/Math Operations/Add', 26 40 'green';  'gain', 'simulink/Math Operations/Gain', 44 30 'green';  'abs', 'simulink/Math Operations/Abs', 30 30 'grey';  'sqrt', 'simulink/Math Operations/Sqrt', 30 30 'blue'
     'tf', 'simulink/Continuous/Transfer Fcn', 70 36 'green';  'dti', 'simulink/Discrete/Discrete-Time Integrator', 44 44 'green';  'delay', 'simulink/Discrete/Unit Delay', 34 30 'grey';  'zoh', ['simulink/Discrete/Zero-Order' NL 'Hold'], 34 30 'blue'
     'fir', 'simulink/Discrete/Discrete FIR Filter', 60 36 'blue';  'quant', 'simulink/Discontinuities/Quantizer', 34 30 'blue';  'sat', 'simulink/Discontinuities/Saturation', 34 30 'grey';  'relay', 'simulink/Discontinuities/Relay', 40 30 'grey'
     'cmp', ['simulink/Logic and Bit' NL 'Operations/Compare' NL 'To Constant'], 62 30 'grey';  'and4', ['simulink/Logic and Bit' NL 'Operations/Logical' NL 'Operator'], 34 110 'grey';  'and2', ['simulink/Logic and Bit' NL 'Operations/Logical' NL 'Operator'], 30 36 'grey'
     'not', ['simulink/Logic and Bit' NL 'Operations/Logical' NL 'Operator'], 30 24 'grey';  'ne', ['simulink/Logic and Bit' NL 'Operations/Relational' NL 'Operator'], 30 30 'grey';  'switch', 'simulink/Signal Routing/Switch', 34 60 'grey'
     'conv', 'simulink/Signal Attributes/Data Type Conversion', 34 24 'grey'
     'in', 'simulink/Sources/In1', 30 14 'white';  'out', 'simulink/Sinks/Out1', 30 14 'white';  'log', 'simulink/Sinks/To Workspace', 74 24 'grey';  'scope', 'simulink/Sinks/Scope', 50 220 'grey'};
k = find(strcmp(q(:,1), kind), 1);  w = q{k,3}/2;  h = q{k,4}/2;  o = find(strcmp(varargin, 'Orientation'));
if ~isempty(o) && any(strcmp(varargin{o+1}, {'up', 'down'})), [w, h] = deal(h, w); end
p = [sys '/' name];  add_block(q{k,2}, p, 'Position', [x-w y-h x+w y+h]);
if ~strcmp(q{k,5}, 'white'), c = q{k,5}; if strcmp(name, 'K1_Driver'), c = 'yellow'; end, set_param(p, 'BackgroundColor', colour(c)); end
switch kind
    case 'conv', set_param(p, 'OutDataTypeStr', 'double');
    case 'and4', set_param(p, 'Operator', 'AND', 'Inputs', '4', 'AllPortsSameDT', 'off');
    case 'and2', set_param(p, 'Operator', 'AND', 'Inputs', '2', 'AllPortsSameDT', 'off');
    case 'not',  set_param(p, 'Operator', 'NOT', 'AllPortsSameDT', 'off');
    case 'ne',   set_param(p, 'Operator', '~=');
    case 'pdd',  set_param(p, 'Inputs', '*//');
    case 'switch', set_param(p, 'Criteria', 'u2 ~= 0');
    case 'log',  set_param(p, 'SaveFormat', 'Timeseries', 'MaxDataPoints', 'inf');
    case 'lut',  set_param(p, 'ExtrapMethod', 'Clip');
end
for j = 1:2:numel(varargin), set_param(p, varargin{j}, varargin{j+1}); end
end

function one(sys, name, x, y),  b(sys, 'const', name, x, y, 'Value', '1', 'SampleTime', 'SimCtrl.Ts_ctrl', 'BackgroundColor', colour('grey'));  end
function dti(sys, name, x, y, r),  b(sys, 'dti', name, x, y, 'SampleTime', 'SimCtrl.Ts_ctrl', 'ExternalReset', r, 'BackgroundColor', colour('grey'));  end

function port(sys, name, side, x, y)
o = 'right';  if strcmp(side, 'Right'), o = 'left'; end
add_block('nesl_utility/Connection Port', [sys '/' name], 'Side', side, 'Orientation', o, 'Position', [x-15 y-7 x+15 y+7]);
end

function sig(sys, c)
% c: one row 'from', 'to' for each wire
for k = 1:size(c, 1), add_line(sys, c{k,1}, c{k,2}, 'autorouting', 'smart'); end
end

function net(sys, varargin)
% Joins all named terminals: 'block.L1' or the name of a connection port.
h = zeros(1, numel(varargin));
for k = 1:numel(varargin)
    t = strsplit(varargin{k}, '.');  ph = get_param([sys '/' t{1}], 'PortHandles');
    if isscalar(t), h(k) = [ph.LConn ph.RConn]; elseif t{2}(1) == 'L', h(k) = ph.LConn(str2double(t{2}(2:end))); else, h(k) = ph.RConn(str2double(t{2}(2:end))); end
end
for k = 2:numel(h), add_line(sys, h(k-1), h(k), 'autorouting', 'smart'); end
end

function place_names(mdl)
% Block names go where no wire and no other block is.
names = setdiff(find_system(mdl, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'Type', 'block'), {mdl});
S = zeros(0, 4);                                                       % all pieces of wire: x1 y1 x2 y2
for l = find_system(mdl, 'FindAll', 'on', 'LookUnderMasks', 'all', 'SearchDepth', 1, 'Type', 'line').'
    p = get_param(l, 'Points');  S = [S; p(1:end-1, :) p(2:end, :)]; %#ok<AGROW>
end
P = cell2mat(cellfun(@(b) get_param(b, 'Position'), names(:), 'UniformOutput', false));
for k = 1:numel(names)
    if strcmp(get_param(names{k}, 'ShowName'), 'off'), continue, end
    p = P(k, :);  w = 5.8*numel(get_param(names{k}, 'Name')) + 2;  h = 11;  cx = mean(p([1 3]));  cy = mean(p([2 4]));
    box = struct('bottom', [cx-w/2 p(4)+2 cx+w/2 p(4)+2+h], 'top', [cx-w/2 p(2)-2-h cx+w/2 p(2)-2], ...
                 'right', [p(3)+5 cy-h/2 p(3)+5+w cy+h/2], 'left', [p(1)-5-w cy-h/2 p(1)-5 cy+h/2]);
    try now_ = get_param(names{k}, 'NameLocation'); catch, continue, end
    if ~isfield(box, now_), now_ = 'bottom'; end
    cost = @(r) sum(max(S(:,1), S(:,3)) > r(1) & min(S(:,1), S(:,3)) < r(3) & max(S(:,2), S(:,4)) > r(2) & min(S(:,2), S(:,4)) < r(4)) ...
        + 2*sum(P(:,3) > r(1) & P(:,1) < r(3) & P(:,4) > r(2) & P(:,2) < r(4) & (1:size(P,1)).' ~= k);
    best = cost(box.(now_));  loc = now_;
    for s = {'bottom', 'top', 'right', 'left'}
        c = cost(box.(s{1}));  if c < best, best = c;  loc = s{1}; end
    end
    if ~strcmp(loc, now_), try set_param(names{k}, 'NameLocation', loc); catch, end, end
end
end
