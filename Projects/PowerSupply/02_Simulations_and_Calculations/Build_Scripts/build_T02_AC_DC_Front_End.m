function build_T02_AC_DC_Front_End()
%BUILD_T02_AC_DC_FRONT_END  Builds Models/T02_AC_DC_Front_End.slx: grid, the finished topic 1, topic 2, stand-in for topics 3 and 4.
%   Topic 1 is copied from Models/T01_AC_Mains_Input.slx, so topic 2 is tested behind the real input stage.
%   Fe.mode connects one of five rectifiers between the same terminals: 1 half wave, 2 centre tap, 3 diode bridge, 4 thyristors, 5 MOSFETs.
%   Every value is a field of a struct from init_AC_DC_Front_End.m and sits in a mask. Tools: model_kit.m. Running it again overwrites the .slx.
evalin('base', 'init_AC_DC_Front_End');
M = 'T02_AC_DC_Front_End';  U1 = 'T01_AC_Mains_Input';  K = model_kit();
sub = K.sub;  msk = K.msk;  b = K.b;  port = K.port;  sig = K.sig;  net = K.net;  dti = K.dti;
for l = {'simulink', 'ee_lib', 'fl_lib', 'nesl_utility', U1}, load_system(l{1}); end
if bdIsLoaded(M), close_system(M, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');  new_system(M);  warning(ws);

%% ------------------------------------------------ upstream: grid and topic 1, copied from the finished model
add_block([U1 '/UP_Utility_Grid'], [M '/UP_Utility_Grid'], 'Position', [40 150 150 310]);
add_block([U1 '/' U1], [M '/T01_AC_Mains_Input'], 'Position', [240 130 420 450]);

%% ------------------------------------------------ topic 2
T = sub(M, 'T02_AC_DC_Front_End', [600 130 800 450], 'red');

P = sub(T, 'N4_Power_Factor_Harmonics', [110 150 230 290], 'blue');
port(P, 'L', 'Left', 40, 60);  port(P, 'N', 'Left', 40, 200);  port(P, 'L_A', 'Right', 400, 60);  port(P, 'N_A', 'Right', 400, 200);
b(P, 'isens', 'I_IN', 140, 60);  b(P, 'vsens', 'V_IN', 260, 130, 'Orientation', 'down');
net(P, 'L', 'I_IN.L1');  net(P, 'I_IN.R2', 'V_IN.L1', 'L_A');  net(P, 'N', 'V_IN.R2', 'N_A');
b(P, 'p2s', 'PS2S_i', 60, 340, 'Unit', 'A');  b(P, 'p2s', 'PS2S_v', 60, 450, 'Unit', 'V');  net(P, 'I_IN.R1', 'PS2S_i.L1');  net(P, 'V_IN.R1', 'PS2S_v.L1');
b(P, 'log', 'log_i_in', 160, 300, 'VariableName', 'i_in');  b(P, 'log', 'log_v_in', 160, 500, 'VariableName', 'v_in');
b(P, 'zoh', 'i_sample', 150, 340, 'SampleTime', 'Fe.Ts_m');  b(P, 'zoh', 'v_sample', 150, 450, 'SampleTime', 'Fe.Ts_m');
b(P, 'sine', 'sin_1', 150, 580, 'Amplitude', '1', 'Frequency', '2*pi*Specs.f_line', 'SampleTime', 'Fe.Ts_m', 'BackgroundColor', K.colour('green'));
b(P, 'sine', 'cos_1', 150, 660, 'Amplitude', '1', 'Frequency', '2*pi*Specs.f_line', 'Phase', 'pi/2', 'SampleTime', 'Fe.Ts_m', 'BackgroundColor', K.colour('green'));
q = {'v_v', 450; 'i_v', 380; 'i_i', 310; 'i_sin', 570; 'i_cos', 650};
for k = 1:5, b(P, 'product', q{k,1}, 280, q{k,2});  b(P, 'fir', ['mean_' q{k,1}], 380, q{k,2}, 'Coefficients', 'ones(1,Fe.N_m)/Fe.N_m'); end
sig(P, {'PS2S_i/1', 'log_i_in/1'; 'PS2S_v/1', 'log_v_in/1'; 'PS2S_i/1', 'i_sample/1'; 'PS2S_v/1', 'v_sample/1'; 'i_sample/1', 'i_i/1'; 'i_sample/1', 'i_i/2'; 'i_sample/1', 'i_v/1'; 'v_sample/1', 'i_v/2'; 'v_sample/1', 'v_v/1'; 'v_sample/1', 'v_v/2'});
sig(P, {'i_sample/1', 'i_sin/1'; 'sin_1/1', 'i_sin/2'; 'i_sample/1', 'i_cos/1'; 'cos_1/1', 'i_cos/2'});
for k = 1:5, sig(P, {[q{k,1} '/1'], ['mean_' q{k,1} '/1']}); end
b(P, 'sqrt', 'I_rms', 480, 310);  b(P, 'sqrt', 'V_rms', 480, 450);  b(P, 'product', 'S', 570, 420);  b(P, 'sat', 'S_min', 640, 420, 'UpperLimit', 'Fe.lim', 'LowerLimit', 'Fe.S_min');  b(P, 'div', 'P_by_S', 720, 390);  b(P, 'out', 'PF', 1080, 390);
b(P, 'log', 'log_P_in', 560, 350, 'VariableName', 'P_in');
sig(P, {'mean_i_i/1', 'I_rms/1'; 'mean_v_v/1', 'V_rms/1'; 'I_rms/1', 'S/1'; 'V_rms/1', 'S/2'; 'S/1', 'S_min/1'; 'mean_i_v/1', 'P_by_S/1'; 'S_min/1', 'P_by_S/2'; 'P_by_S/1', 'PF/1'; 'mean_i_v/1', 'log_P_in/1'});
b(P, 'product', 'sin_sq', 480, 570);  b(P, 'product', 'cos_sq', 480, 650);  b(P, 'sum', 'sum_sq', 560, 610, 'Inputs', '++');  b(P, 'gain', 'I1_sq', 640, 610, 'Gain', '2');  b(P, 'sat', 'I1_min', 720, 610, 'UpperLimit', 'Fe.lim', 'LowerLimit', 'Fe.I1_min');
b(P, 'sum', 'rest_sq', 720, 530, 'Inputs', '+-');  b(P, 'sat', 'no_neg', 790, 530, 'UpperLimit', 'Fe.lim', 'LowerLimit', '0');  b(P, 'div', 'ratio', 870, 570);  b(P, 'sqrt', 'root', 940, 570);  b(P, 'gain', 'percent', 1010, 570, 'Gain', '100');  b(P, 'out', 'THD', 1080, 570);
sig(P, {'mean_i_sin/1', 'sin_sq/1'; 'mean_i_sin/1', 'sin_sq/2'; 'mean_i_cos/1', 'cos_sq/1'; 'mean_i_cos/1', 'cos_sq/2'; 'sin_sq/1', 'sum_sq/1'; 'cos_sq/1', 'sum_sq/2'; 'sum_sq/1', 'I1_sq/1'; 'I1_sq/1', 'I1_min/1'; 'mean_i_i/1', 'rest_sq/1'; 'I1_sq/1', 'rest_sq/2'});
sig(P, {'rest_sq/1', 'no_neg/1'; 'no_neg/1', 'ratio/1'; 'I1_min/1', 'ratio/2'; 'ratio/1', 'root/1'; 'root/1', 'percent/1'; 'percent/1', 'THD/1'});
msk(P, '[N4] Meter at the input of topic 2: power, power factor and total harmonic distortion over one mains cycle.', { ...
    'Sampling', '', '', ''
    'Ts_m', 'Sample time', 's', 'Fe.Ts_m'
    'N_m', 'Samples in one mains cycle', '-', 'Fe.N_m'
    'f_line', 'Mains frequency', 'Hz', 'Specs.f_line'
    'Limits of the divisions', '', '', ''
    'S_min', 'Smallest apparent power used', 'VA', 'Fe.S_min'
    'I1_sq_min', 'Smallest square of the fundamental', 'A^2', 'Fe.I1_min'
    'lim', 'Upper limit, never reached', '-', 'Fe.lim'});

P = sub(T, 'N1_Half_and_Full_Wave', [380 40 500 130], 'orange');  link = {'R_closed', 'Fe.R_link', 'G_open', 'Fe.G_link'};
port(P, 'L_A', 'Left', 40, 110);  port(P, 'N_A', 'Left', 40, 420);  port(P, 'RECT_A', 'Right', 640, 110);  port(P, 'PGND', 'Right', 640, 420);
b(P, 'const', 'is_mode_1', 60, 30, 'Value', 'double(Fe.mode==1)', 'BackgroundColor', K.colour('grey'));  b(P, 's2p', 'Link_Driver_1', 140, 30);  b(P, 'spst', 'J1', 240, 90, link{:});  b(P, 'spst', 'J2', 330, 400, link{:});
b(P, 'const', 'is_mode_2', 60, 190, 'Value', 'double(Fe.mode==2)', 'BackgroundColor', K.colour('grey'));  b(P, 's2p', 'Link_Driver_2', 140, 190);  b(P, 'spst', 'J3', 240, 250, link{:});
b(P, 'diode', 'D11', 430, 110, 'Vf', 'Fe.Vf', 'Ron', 'Fe.Rf');  b(P, 'diode', 'D12', 540, 200, 'Vf', 'Fe.Vf', 'Ron', 'Fe.Rf');  b(P, 'diode', 'D13', 540, 350, 'Vf', 'Fe.Vf', 'Ron', 'Fe.Rf');
b(P, 'xfmr', 'T11a', 410, 230, 'n', 'Fe.n_T');  b(P, 'xfmr', 'T11b', 410, 330, 'n', 'Fe.n_T');
sig(P, {'is_mode_1/1', 'Link_Driver_1/1'; 'is_mode_2/1', 'Link_Driver_2/1'});  net(P, 'Link_Driver_1.R1', 'J1.L1');  net(P, 'Link_Driver_1.R1', 'J2.L1');  net(P, 'Link_Driver_2.R1', 'J3.L1');
net(P, 'L_A', 'J1.L2');  net(P, 'L_A', 'J3.L2');  net(P, 'J1.R1', 'D11.L1');  net(P, 'N_A', 'J2.L2');  net(P, 'J2.R1', 'PGND');
net(P, 'J3.R1', 'T11a.L1');  net(P, 'J3.R1', 'T11b.L1');  net(P, 'N_A', 'T11a.L2');  net(P, 'N_A', 'T11b.L2');
net(P, 'T11a.R1', 'D12.L1');  net(P, 'T11b.R2', 'D13.L1');  net(P, 'T11a.R2', 'T11b.R1', 'PGND');  net(P, 'D11.R1', 'RECT_A');  net(P, 'D12.R1', 'RECT_A');  net(P, 'D13.R1', 'RECT_A');
b(P, 'vsens', 'V_D11', 430, 40);  b(P, 'vsens', 'V_D12', 540, 270);  net(P, 'D11.L1', 'V_D11.L1');  net(P, 'D11.R1', 'V_D11.R2');  net(P, 'D12.L1', 'V_D12.L1');  net(P, 'D12.R1', 'V_D12.R2');
b(P, 'p2s', 'PS2S_1', 530, 30, 'Unit', 'V');  b(P, 'p2s', 'PS2S_2', 640, 260, 'Unit', 'V');  b(P, 'log', 'log_v_D11', 620, 30, 'VariableName', 'v_D11');  b(P, 'log', 'log_v_D12', 730, 260, 'VariableName', 'v_D12');
net(P, 'V_D11.R1', 'PS2S_1.L1');  net(P, 'V_D12.R1', 'PS2S_2.L1');  sig(P, {'PS2S_1/1', 'log_v_D11/1'; 'PS2S_2/1', 'log_v_D12/1'});
msk(P, '[N1] Mode 1: half-wave rectifier D11. Mode 2: full-wave rectifier D12, D13 with the centre-tapped transformer T11.', { ...
    'Which circuit', '', '', ''
    'mode', '1 = half wave, 2 = full wave, else off', '-', 'Fe.mode'
    'Diodes D11, D12, D13', '', '', ''
    'Vf', 'Forward voltage', 'V', 'Fe.Vf'
    'Rf', 'Resistance', 'ohm', 'Fe.Rf'
    'Transformer T11', '', '', ''
    'n_T', 'Turns ratio, mains side to each half', '-', 'Fe.n_T'
    'Links J1, J2, J3', '', '', ''
    'R_link', 'Closed link', 'ohm', 'Fe.R_link'
    'G_link', 'Open link', 'S', 'Fe.G_link'});

P = sub(T, 'N2_Diode_Bridge', [380 180 500 270], 'orange');  dio = {'Vf', 'Fe.Vf', 'Ron', 'Fe.Rf', 'Orientation', 'up'};
port(P, 'L_A', 'Left', 40, 160);  port(P, 'N_A', 'Left', 40, 260);  port(P, 'RECT_A', 'Right', 560, 40);  port(P, 'PGND', 'Right', 560, 380);
b(P, 'const', 'is_mode_3', 60, 60, 'Value', 'double(Fe.mode==3)', 'BackgroundColor', K.colour('grey'));  b(P, 's2p', 'Link_Driver_3', 130, 60);  b(P, 'spst', 'J4', 190, 140, link{:});  b(P, 'spst', 'J5', 190, 240, link{:});
b(P, 'diode', 'D1', 290, 120, dio{:});  b(P, 'diode', 'D2', 400, 90, dio{:});  b(P, 'diode', 'D3', 290, 330, dio{:});  b(P, 'diode', 'D4', 400, 330, dio{:});  b(P, 'isens', 'I_D1', 290, 70, 'Orientation', 'up');
sig(P, {'is_mode_3/1', 'Link_Driver_3/1'});  net(P, 'Link_Driver_3.R1', 'J4.L1');  net(P, 'Link_Driver_3.R1', 'J5.L1');
net(P, 'L_A', 'J4.L2');  net(P, 'N_A', 'J5.L2');  net(P, 'J4.R1', 'D3.R1', 'D1.L1');  net(P, 'J5.R1', 'D4.R1', 'D2.L1');  net(P, 'D1.R1', 'I_D1.L1');  net(P, 'I_D1.R2', 'D2.R1', 'RECT_A');  net(P, 'D3.L1', 'D4.L1', 'PGND');
b(P, 'vsens', 'V_D1', 480, 160, 'Orientation', 'up');  net(P, 'D1.L1', 'V_D1.L1');  net(P, 'I_D1.R2', 'V_D1.R2');
b(P, 'p2s', 'PS2S_1', 620, 110, 'Unit', 'A');  b(P, 'p2s', 'PS2S_2', 620, 180, 'Unit', 'V');  b(P, 'log', 'log_i_D1', 710, 110, 'VariableName', 'i_D1');  b(P, 'log', 'log_v_D1', 710, 180, 'VariableName', 'v_D1');
net(P, 'I_D1.R1', 'PS2S_1.L1');  net(P, 'V_D1.R1', 'PS2S_2.L1');  sig(P, {'PS2S_1/1', 'log_i_D1/1'; 'PS2S_2/1', 'log_v_D1/1'});
msk(P, '[N2] Mode 3: diode bridge D1 to D4, the rectifier of this power supply.', { ...
    'Which circuit', '', '', ''
    'mode', '3 = this bridge, else off', '-', 'Fe.mode'
    'Diodes D1 to D4', '', '', ''
    'Vf', 'Forward voltage', 'V', 'Fe.Vf'
    'Rf', 'Resistance', 'ohm', 'Fe.Rf'
    'Links J4, J5', '', '', ''
    'R_link', 'Closed link', 'ohm', 'Fe.R_link'
    'G_link', 'Open link', 'S', 'Fe.G_link'});

P = sub(T, 'N5_Thyristor_Bridge', [380 320 500 410], 'orange');  thy = {'Vf', 'Fe.V_T', 'Ron', 'Fe.R_T', 'Goff', 'Fe.G_T', 'Vgt', 'Fe.V_GT', 'Ih', 'Fe.I_H'};
port(P, 'L_A', 'Left', 40, 160);  port(P, 'N_A', 'Left', 40, 260);  port(P, 'RECT_A', 'Right', 600, 40);  port(P, 'PGND', 'Right', 600, 400);
b(P, 'const', 'is_mode_4', 60, 60, 'Value', 'double(Fe.mode==4)', 'BackgroundColor', K.colour('grey'));  b(P, 's2p', 'Link_Driver_4', 130, 60);  b(P, 'spst', 'J6', 190, 140, link{:});  b(P, 'spst', 'J7', 190, 240, link{:});
b(P, 'thy', 'Q11', 330, 90, thy{:}, 'Orientation', 'up');  b(P, 'thy', 'Q12', 480, 90, thy{:}, 'Orientation', 'up');  b(P, 'diode', 'D14', 320, 340, dio{:});  b(P, 'diode', 'D15', 470, 340, dio{:});
sig(P, {'is_mode_4/1', 'Link_Driver_4/1'});  net(P, 'Link_Driver_4.R1', 'J6.L1');  net(P, 'Link_Driver_4.R1', 'J7.L1');  net(P, 'L_A', 'J6.L2');  net(P, 'N_A', 'J7.L2');
net(P, 'J6.R1', 'D14.R1', 'Q11.R1');  net(P, 'J7.R1', 'D15.R1', 'Q12.R1');  net(P, 'Q11.R2', 'Q12.R2', 'RECT_A');  net(P, 'D14.L1', 'D15.L1', 'PGND');
b(P, 'in', 'v_ac', 40, 560);  b(P, 'in', 'AC_OK', 40, 740);
b(P, 'tf', 'band_pass', 110, 560, 'Numerator', '[4*pi*Specs.f_line*Fe.z_bp 0]', 'Denominator', '[1 4*pi*Specs.f_line*Fe.z_bp (2*pi*Specs.f_line)^2]');  b(P, 'zoh', 'sample', 176, 560, 'SampleTime', 'SimCtrl.Ts_ctrl');      % the ringing after a pulse must not shift the zero crossing
b(P, 'cmp', 'positive', 230, 560, 'relop', '>', 'const', '0');  b(P, 'not', 'negative', 310, 680);  K.one(P, 'one', 230, 500);  dti(P, 'Half_timer', 320, 510, 'either');
b(P, 'clock', 't', 40, 630);  b(P, 'lut', 'alpha_of_t', 210, 630, 'BreakpointsForDimension1', 'Fe.a_t', 'Table', 'Fe.a_deg', 'BackgroundColor', K.colour('green'));
b(P, 'gain', 'to_seconds', 300, 630, 'Gain', '1/(360*Specs.f_line)');  b(P, 'const', 't_lag', 300, 740, 'Value', 'Fe.t_lag');  b(P, 'sum', 't_fire', 390, 610, 'Inputs', '+-');  b(P, 'ne', 'fire', 470, 540);  set_param([P '/fire'], 'Operator', '>=');
b(P, 'cmp', 'pulse_end', 470, 480, 'relop', '<', 'const', 'Fe.t_end');  b(P, 'and4', 'gate_Q11', 570, 540);  b(P, 'and4', 'gate_Q12', 570, 690);  b(P, 'conv', 'ok', 230, 740);  set_param([P '/ok'], 'OutDataTypeStr', 'boolean');
b(P, 'gain', 'Gate_Driver_11', 650, 540, 'Gain', 'Fe.V_gate', 'OutDataTypeStr', 'double');  b(P, 'gain', 'Gate_Driver_12', 650, 690, 'Gain', 'Fe.V_gate', 'OutDataTypeStr', 'double');  b(P, 's2p', 'S2PS_11', 730, 540, 'Unit', 'V');  b(P, 's2p', 'S2PS_12', 730, 690, 'Unit', 'V');
b(P, 'log', 'log_g11', 760, 490, 'VariableName', 'g_Q11');  b(P, 'log', 'log_g12', 760, 740, 'VariableName', 'g_Q12');  b(P, 'log', 'log_alpha', 310, 580, 'VariableName', 'alpha');  b(P, 'const', 'on_4', 470, 760, 'Value', 'Fe.mode==4', 'SampleTime', 'SimCtrl.Ts_ctrl', 'BackgroundColor', K.colour('grey'));
b(P, 'and3', 'run', 520, 610);
sig(P, {'v_ac/1', 'band_pass/1'; 'band_pass/1', 'sample/1'; 'sample/1', 'positive/1'; 'positive/1', 'Half_timer/2'; 'one/1', 'Half_timer/1'; 't/1', 'alpha_of_t/1'; 'alpha_of_t/1', 'to_seconds/1'; 'alpha_of_t/1', 'log_alpha/1'; 'to_seconds/1', 't_fire/1'; 't_lag/1', 't_fire/2'; 'Half_timer/1', 'fire/1'; 't_fire/1', 'fire/2'; 'Half_timer/1', 'pulse_end/1'});
sig(P, {'positive/1', 'negative/1'; 'AC_OK/1', 'ok/1'; 'pulse_end/1', 'gate_Q11/1'; 'fire/1', 'gate_Q11/2'; 'positive/1', 'gate_Q11/3'; 'run/1', 'gate_Q11/4'; 'pulse_end/1', 'gate_Q12/1'; 'fire/1', 'gate_Q12/2'; 'negative/1', 'gate_Q12/3'; 'run/1', 'gate_Q12/4'});
sig(P, {'ok/1', 'run/1'; 'on_4/1', 'run/2'; 'on_4/1', 'run/3'; 'gate_Q11/1', 'Gate_Driver_11/1'; 'gate_Q12/1', 'Gate_Driver_12/1'; 'Gate_Driver_11/1', 'S2PS_11/1'; 'Gate_Driver_12/1', 'S2PS_12/1'; 'Gate_Driver_11/1', 'log_g11/1'; 'Gate_Driver_12/1', 'log_g12/1'});
net(P, 'S2PS_11.R1', 'Q11.L1');  net(P, 'S2PS_12.R1', 'Q12.L1');
msk(P, '[N5] Mode 4: bridge with two thyristors Q11, Q12 and two diodes D14, D15, with its firing control.', { ...
    'Which circuit', '', '', ''
    'mode', '4 = this bridge, else off', '-', 'Fe.mode'
    'Firing angle', '', '', ''
    'a_t', 'Times of the angle table', 's', 'Fe.a_t'
    'a_deg', 'Firing angle at these times', 'deg', 'Fe.a_deg'
    'f_line', 'Mains frequency', 'Hz', 'Specs.f_line'
    'z_bp', 'Damping of the band-pass filter', '-', 'Fe.z_bp'
    't_lag_s', 'Delay of the measured voltage', 's', 'Fe.t_lag'
    't_end', 'End of the gate pulse in each half cycle', 's', 'Fe.t_end'
    'Ts_ctrl', 'Sample time of the controller', 's', 'SimCtrl.Ts_ctrl'
    'Thyristors Q11, Q12', '', '', ''
    'V_T', 'Forward voltage', 'V', 'Fe.V_T'
    'R_T', 'Resistance', 'ohm', 'Fe.R_T'
    'I_H', 'Holding current', 'A', 'Fe.I_H'
    'V_GT', 'Gate trigger voltage', 'V', 'Fe.V_GT'
    'V_gate', 'Height of the gate pulse', 'V', 'Fe.V_gate'
    'G_T', 'Conductance when blocking', 'S', 'Fe.G_T'
    'Diodes D14, D15', '', '', ''
    'Vf', 'Forward voltage', 'V', 'Fe.Vf'
    'Rf', 'Resistance', 'ohm', 'Fe.Rf'
    'Links J6, J7', '', '', ''
    'R_link', 'Closed link', 'ohm', 'Fe.R_link'
    'G_link', 'Open link', 'S', 'Fe.G_link'});

P = sub(T, 'N6_Active_Bridge', [380 460 500 550], 'orange');
fet = {'Rds', 'Fe.R_sr', 'Goff', 'Fe.G_sr', 'Vth', 'Fe.V_th', 'diode_Vf', 'Fe.V_bd', 'diode_Ron', 'Fe.R_bd', 'diode_Goff', 'Fe.G_sr'};
port(P, 'L_A', 'Left', 40, 160);  port(P, 'N_A', 'Left', 40, 260);  port(P, 'RECT_A', 'Right', 600, 40);  port(P, 'PGND', 'Right', 600, 420);
b(P, 'const', 'is_mode_5', 60, 60, 'Value', 'double(Fe.mode==5)', 'BackgroundColor', K.colour('grey'));  b(P, 's2p', 'Link_Driver_5', 130, 60);  b(P, 'spst', 'J8', 190, 140, link{:});  b(P, 'spst', 'J9', 190, 240, link{:});
b(P, 'fet', 'Q21', 330, 100, fet{:});  b(P, 'fet', 'Q22', 480, 100, fet{:});  b(P, 'fet', 'Q23', 330, 340, fet{:});  b(P, 'fet', 'Q24', 480, 340, fet{:});
sig(P, {'is_mode_5/1', 'Link_Driver_5/1'});  net(P, 'Link_Driver_5.R1', 'J8.L1');  net(P, 'Link_Driver_5.R1', 'J9.L1');  net(P, 'L_A', 'J8.L2');  net(P, 'N_A', 'J9.L2');
net(P, 'J8.R1', 'Q23.R1', 'Q21.R2');  net(P, 'J9.R1', 'Q24.R1', 'Q22.R2');  net(P, 'Q21.R1', 'Q22.R1', 'RECT_A');  net(P, 'Q23.R2', 'Q24.R2', 'PGND');
b(P, 'in', 'v_ac', 40, 560);  b(P, 'in', 'AC_OK', 40, 680);
b(P, 'relay', 'positive', 160, 560, 'OnSwitchValue', 'Fe.V_g_on', 'OffSwitchValue', 'Fe.V_g_off', 'OnOutputValue', '1', 'OffOutputValue', '0');  b(P, 'gain', 'minus', 100, 620, 'Gain', '-1');
b(P, 'relay', 'negative', 180, 620, 'OnSwitchValue', 'Fe.V_g_on', 'OffSwitchValue', 'Fe.V_g_off', 'OnOutputValue', '1', 'OffOutputValue', '0');  b(P, 'const', 'on_5', 160, 740, 'Value', 'double(Fe.mode==5)', 'BackgroundColor', K.colour('grey'));
b(P, 'and3', 'gate_Q21_Q24', 280, 570);  b(P, 'and3', 'gate_Q22_Q23', 280, 680);  b(P, 'gain', 'Gate_Driver_21', 380, 570, 'Gain', 'Fe.V_gate', 'OutDataTypeStr', 'double');  b(P, 'gain', 'Gate_Driver_22', 380, 680, 'Gain', 'Fe.V_gate', 'OutDataTypeStr', 'double');
b(P, 's2p', 'S2PS_21', 460, 570, 'Unit', 'V');  b(P, 's2p', 'S2PS_22', 460, 680, 'Unit', 'V');  b(P, 'log', 'log_g21', 480, 520, 'VariableName', 'g_Q21');  b(P, 'log', 'log_g22', 480, 730, 'VariableName', 'g_Q22');
sig(P, {'v_ac/1', 'positive/1'; 'v_ac/1', 'minus/1'; 'minus/1', 'negative/1'; 'positive/1', 'gate_Q21_Q24/1'; 'AC_OK/1', 'gate_Q21_Q24/2'; 'on_5/1', 'gate_Q21_Q24/3'; 'negative/1', 'gate_Q22_Q23/1'; 'AC_OK/1', 'gate_Q22_Q23/2'; 'on_5/1', 'gate_Q22_Q23/3'});
sig(P, {'gate_Q21_Q24/1', 'Gate_Driver_21/1'; 'gate_Q22_Q23/1', 'Gate_Driver_22/1'; 'Gate_Driver_21/1', 'S2PS_21/1'; 'Gate_Driver_22/1', 'S2PS_22/1'; 'Gate_Driver_21/1', 'log_g21/1'; 'Gate_Driver_22/1', 'log_g22/1'});
net(P, 'S2PS_21.R1', 'Q21.L1');  net(P, 'S2PS_21.R1', 'Q24.L1');  net(P, 'S2PS_22.R1', 'Q22.L1');  net(P, 'S2PS_22.R1', 'Q23.L1');
b(P, 'vsens', 'V_Q21', 700, 150, 'Orientation', 'up');  net(P, 'Q21.R2', 'V_Q21.L1');  net(P, 'Q21.R1', 'V_Q21.R2');  b(P, 'p2s', 'PS2S_1', 760, 220, 'Unit', 'V');  b(P, 'log', 'log_v_Q21', 850, 220, 'VariableName', 'v_Q21');  net(P, 'V_Q21.R1', 'PS2S_1.L1');  sig(P, {'PS2S_1/1', 'log_v_Q21/1'});
msk(P, '[N6] Mode 5: active bridge, four MOSFETs Q21 to Q24 that conduct in place of the diodes.', { ...
    'Which circuit', '', '', ''
    'mode', '5 = this bridge, else off', '-', 'Fe.mode'
    'MOSFETs Q21 to Q24', '', '', ''
    'R_sr', 'On-resistance, hot', 'ohm', 'Fe.R_sr'
    'V_th', 'Gate threshold', 'V', 'Fe.V_th'
    'G_sr', 'Conductance when blocking', 'S', 'Fe.G_sr'
    'V_bd', 'Body diode, forward voltage', 'V', 'Fe.V_bd'
    'R_bd', 'Body diode, resistance', 'ohm', 'Fe.R_bd'
    'Gate control', '', '', ''
    'V_g_on', 'Gates on above this mains voltage', 'V', 'Fe.V_g_on'
    'V_g_off', 'Gates off below this mains voltage', 'V', 'Fe.V_g_off'
    'V_gate', 'Height of the gate signal', 'V', 'Fe.V_gate'
    'Links J8, J9', '', '', ''
    'R_link', 'Closed link', 'ohm', 'Fe.R_link'
    'G_link', 'Open link', 'S', 'Fe.G_link'});

P = sub(T, 'N3_Capacitor_Filter', [690 180 810 290], 'orange');
port(P, 'RECT_A', 'Left', 40, 60);  port(P, 'PGND_A', 'Left', 40, 240);  port(P, 'PE', 'Left', 40, 330);  port(P, 'RECT', 'Right', 640, 60);  port(P, 'PGND', 'Right', 640, 240);
b(P, 'isens', 'I_RECT', 130, 60);  b(P, 'cap', 'C_IN', 240, 150, 'c', 'Fe.C_in', 'r', 'Fe.ESR_in', 'Orientation', 'down');  b(P, 'spst', 'J10', 350, 100, link{:}, 'Orientation', 'down');
b(P, 'cap', 'C_F', 340, 180, 'c', 'Fe.C_F', 'r', 'Fe.ESR_F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'Fe.V_F0', 'Orientation', 'down');  b(P, 'vsens', 'V_RECT', 500, 150, 'Orientation', 'down');  b(P, 'cap', 'C_HS', 150, 285, 'c', 'Fe.C_hs', 'r', 'Fe.R_hs', 'Orientation', 'down');
net(P, 'RECT_A', 'I_RECT.L1');  net(P, 'I_RECT.R2', 'C_IN.L1', 'J10.L2');  net(P, 'I_RECT.R2', 'V_RECT.L1', 'RECT');  net(P, 'J10.R1', 'C_F.L1');  net(P, 'PGND_A', 'C_HS.L1', 'C_IN.R1', 'C_F.R1', 'V_RECT.R2', 'PGND');  net(P, 'C_HS.R1', 'PE');
b(P, 'const', 'use_C_F', 330, 20, 'Value', 'Fe.use_CF', 'BackgroundColor', K.colour('grey'));  b(P, 's2p', 'Link_Driver_10', 420, 20);  sig(P, {'use_C_F/1', 'Link_Driver_10/1'});  net(P, 'Link_Driver_10.R1', 'J10.L1');
b(P, 'p2s', 'PS2S_i', 200, 400, 'Unit', 'A');  b(P, 'p2s', 'PS2S_v', 560, 400, 'Unit', 'V');  b(P, 'log', 'log_i_rect', 300, 400, 'VariableName', 'i_rect');  b(P, 'out', 'v_rect', 650, 400);  net(P, 'I_RECT.R1', 'PS2S_i.L1');  net(P, 'V_RECT.R1', 'PS2S_v.L1');  sig(P, {'PS2S_i/1', 'log_i_rect/1'; 'PS2S_v/1', 'v_rect/1'});
msk(P, '[N3] Film capacitor C_IN of the PFC. Link J10 adds the large filter capacitor C_F for the experiments without a PFC.', { ...
    'Film capacitor C_IN', '', '', ''
    'C_in', 'C_IN, capacitance', 'F', 'Fe.C_in'
    'ESR_in', 'C_IN, series resistance', 'ohm', 'Fe.ESR_in'
    'Filter capacitor C_F', '', '', ''
    'use_CF', 'Link J10: 1 = C_F connected, 0 = open', '-', 'Fe.use_CF'
    'C_F_', 'C_F, capacitance', 'F', 'Fe.C_F'
    'ESR_F', 'C_F, series resistance', 'ohm', 'Fe.ESR_F'
    'V_F0', 'C_F, voltage at t = 0', 'V', 'Fe.V_F0'
    'R_link', 'Closed link', 'ohm', 'Fe.R_link'
    'G_link', 'Open link', 'S', 'Fe.G_link'
    'Stray capacitance C_HS', '', '', ''
    'C_hs', 'C_HS, PGND to the heatsink', 'F', 'Fe.C_hs'
    'R_hs', 'Resistance of this path', 'ohm', 'Fe.R_hs'});

port(T, 'L', 'Left', 30, 180);  port(T, 'N', 'Left', 30, 260);  port(T, 'PE', 'Left', 30, 620);  port(T, 'RECT', 'Right', 900, 210);  port(T, 'PGND', 'Right', 900, 260);
b(T, 'in', 'v_ac', 300, 650);  b(T, 'in', 'AC_OK', 300, 690);  b(T, 'out', 'v_rect', 900, 320);  b(T, 'out', 'PF', 900, 740);  b(T, 'out', 'THD', 900, 780);
A = 'N4_Power_Factor_Harmonics';  F = 'N3_Capacitor_Filter';  net(T, 'L', [A '.L1']);  net(T, 'N', [A '.L2']);
h = @(p, s, k) get_param(getfield(get_param([T '/' p], 'PortHandles'), s, {k}), 'Position'); %#ok<GFLD>
pl = h(A, 'RConn', 1);  pn = h(A, 'RConn', 2);  fr = h(F, 'LConn', 1);  fp = h(F, 'LConn', 2);  k = 0;  x = [290 330 560 620];                % four vertical rails: L_A, N_A, RECT_A, PGND
for r = {'N1_Half_and_Full_Wave', 'N2_Diode_Bridge', 'N5_Thyristor_Bridge', 'N6_Active_Bridge'}
    a = h(r{1}, 'LConn', 1);  c = h(r{1}, 'LConn', 2);  d = h(r{1}, 'RConn', 1);  e = h(r{1}, 'RConn', 2);
    if k == 0, add_line(T, [pl; x(1) pl(2); x(1) a(2); a]);  add_line(T, [pn; x(2) pn(2); x(2) c(2); c]);  add_line(T, [d; x(3) d(2); x(3) fr(2); fr]);  add_line(T, [e; x(4) e(2); x(4) fp(2); fp]);
    else, add_line(T, [x(1) pl(2); x(1) a(2); a]);  add_line(T, [x(2) pn(2); x(2) c(2); c]);  add_line(T, [x(3) fr(2); x(3) d(2); d]);  add_line(T, [x(4) fp(2); x(4) e(2); e]); end
    k = k + 1;
end
net(T, 'PE', [F '.L3']);  net(T, [F '.R1'], 'RECT');  net(T, [F '.R2'], 'PGND');
sig(T, {[F '/1'], 'v_rect/1'});
i_ = @(p, k) h(p, 'Inport', k);  o_ = @(p, k) h(p, 'Outport', k);
for q = {A, 1, 'PF', 262; A, 2, 'THD', 248}', u = o_(q{1}, q{2});  w = i_(q{3}, 1);  add_line(T, [u; q{4} u(2); q{4} w(2); w]); end
for q = {'v_ac', 1, 350; 'AC_OK', 2, 364}'
    u = o_(q{1}, 1);  w = i_('N6_Active_Bridge', q{2});  add_line(T, [u; q{3} u(2); q{3} w(2); w]);  e = i_('N5_Thyristor_Bridge', q{2});  add_line(T, [q{3} w(2); q{3} e(2); e]);
end

%% ------------------------------------------------ downstream stand-in: topics 3 and 4, and two test loads
D = sub(M, 'DOWN_T03_PFC_T04_Bus', [960 130 1120 330], 'red');
b(D, 'in', 'PFC_EN', 30, 560);  b(D, 'in', 'V_RMS', 30, 640);  port(D, 'RECT', 'Left', 240, 60);  port(D, 'PGND', 'Left', 240, 290);
b(D, 'const', 'is_resistor', 200, 130, 'Value', 'double(Down.load_kind==2)', 'BackgroundColor', K.colour('grey'));  b(D, 's2p', 'Link_Driver_11', 280, 130);  b(D, 'spst', 'J11', 350, 110, 'R_closed', 'Fe.R_link', 'G_open', 'Fe.G_link', 'Orientation', 'down');  b(D, 'res', 'R_TEST', 340, 210, 'R', 'Down.R_test', 'Orientation', 'down');
b(D, 'vsens', 'V_RECT', 450, 170, 'Orientation', 'down');  b(D, 'ccs', 'PFC_in', 560, 170, 'Orientation', 'up');  b(D, 'diode', 'D6', 640, 60, 'Vf', 'Down.Vf_D6', 'Ron', 'Down.R_D6');  b(D, 'ccs', 'PFC_out', 740, 170);
b(D, 'cap', 'C_BUS', 840, 170, 'c', 'Down.C_bus', 'r', 'Down.ESR', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'Down.V_bus0', 'Orientation', 'down');  b(D, 'ccs', 'Load', 950, 170, 'Orientation', 'up');  b(D, 'vsens', 'V_BUS', 1060, 170, 'Orientation', 'down');
sig(D, {'is_resistor/1', 'Link_Driver_11/1'});  net(D, 'Link_Driver_11.R1', 'J11.L1');  net(D, 'J11.R1', 'R_TEST.L1');
net(D, 'RECT', 'J11.L2', 'V_RECT.L1', 'PFC_in.R2', 'D6.L1');  net(D, 'D6.R1', 'PFC_out.L1', 'C_BUS.L1', 'Load.R2', 'V_BUS.L1');
net(D, 'PGND', 'R_TEST.R1', 'V_RECT.R2', 'PFC_in.L1', 'PFC_out.R2', 'C_BUS.R1', 'Load.L1', 'V_BUS.R2');
b(D, 'p2s', 'PS2S_vr', 480, 480, 'Unit', 'V');  b(D, 'p2s', 'PS2S_vb', 1090, 480, 'Unit', 'V');  net(D, 'V_RECT.R1', 'PS2S_vr.L1');  net(D, 'V_BUS.R1', 'PS2S_vb.L1');
b(D, 'const', 'V_ref', 120, 500, 'Value', 'Specs.Vout_bus');  b(D, 'zoh', 'sample_vb', 120, 740, 'SampleTime', 'SimCtrl.Ts_ctrl');  b(D, 'sum', 'error', 190, 510, 'Inputs', '+-');
b(D, 'gain', 'Kp', 260, 500, 'Gain', 'Ctrl.Kp');  b(D, 'gain', 'Ki', 260, 570, 'Gain', 'Ctrl.Ki');  b(D, 'not', 'off', 120, 600);
b(D, 'dti', 'Integral', 340, 580, 'SampleTime', 'SimCtrl.Ts_ctrl', 'ExternalReset', 'level', 'LimitOutput', 'on', 'UpperSaturationLimit', 'AcIn.P_lim', 'LowerSaturationLimit', '0');
b(D, 'sum', 'P_sum', 420, 540, 'Inputs', '++');  b(D, 'sat', 'P_limit', 490, 540, 'UpperLimit', 'AcIn.P_lim', 'LowerLimit', '0');  b(D, 'sat', 'V_rms_min', 260, 660, 'UpperLimit', 'Down.V_rms_hi', 'LowerLimit', 'Down.V_rms_lo');
b(D, 'pdd', 'g', 580, 600);  b(D, 'const', 'is_PFC', 580, 680, 'Value', 'double(Down.load_kind==1)', 'BackgroundColor', K.colour('grey'));  b(D, 'product', 'g_on', 660, 600, 'Inputs', '3');  b(D, 'product', 'i_pfc', 740, 560);
b(D, 'tf', 'filter_vr', 580, 480, 'Numerator', '[1]', 'Denominator', '[Down.tau_s 1]');  b(D, 'tf', 'filter_vb', 1190, 480, 'Numerator', '[1]', 'Denominator', '[Down.tau_s 1]');      % without these two filters: algebraic loop
b(D, 'const', 'P_cp', 660, 380, 'Value', 'Down.P_cp*(Down.load_kind==3)');  b(D, 'sat', 'V_cp_min', 660, 430, 'UpperLimit', 'Down.V_cp_hi', 'LowerLimit', 'Down.V_cp_lo');  b(D, 'div', 'i_cp', 750, 400);  b(D, 'sum', 'i_sum', 820, 440, 'Inputs', '++');  b(D, 's2p', 'S2PS_in', 880, 440, 'Unit', 'A');
b(D, 'product', 'p_in', 820, 620);  b(D, 'gain', 'eta', 890, 620, 'Gain', 'Down.eta');  b(D, 'sat', 'V_bus_min', 890, 720, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_bus_lo');  b(D, 'div', 'i_out', 970, 640);  b(D, 's2p', 'S2PS_out', 1040, 640, 'Unit', 'A');
b(D, 'relay', 'Load_385_350', 890, 790, 'OnSwitchValue', 'Down.V_ld_on', 'OffSwitchValue', 'Down.V_ld_off', 'OnOutputValue', '1', 'OffOutputValue', '0');  b(D, 'gain', 'P_load', 970, 790, 'Gain', 'Down.P_load');  b(D, 'div', 'i_load', 1050, 760);  b(D, 's2p', 'S2PS_load', 1130, 760, 'Unit', 'A');  b(D, 'out', 'v_bus', 1290, 480);
sig(D, {'PS2S_vr/1', 'filter_vr/1'; 'PS2S_vb/1', 'filter_vb/1'; 'filter_vb/1', 'sample_vb/1'; 'V_ref/1', 'error/1'; 'sample_vb/1', 'error/2'; 'error/1', 'Kp/1'; 'error/1', 'Ki/1'; 'Ki/1', 'Integral/1'; 'PFC_EN/1', 'off/1'; 'off/1', 'Integral/2'; 'Kp/1', 'P_sum/1'; 'Integral/1', 'P_sum/2'; 'P_sum/1', 'P_limit/1'});
sig(D, {'V_RMS/1', 'V_rms_min/1'; 'P_limit/1', 'g/1'; 'V_rms_min/1', 'g/2'; 'V_rms_min/1', 'g/3'; 'g/1', 'g_on/1'; 'PFC_EN/1', 'g_on/2'; 'is_PFC/1', 'g_on/3'; 'filter_vr/1', 'i_pfc/1'; 'g_on/1', 'i_pfc/2'; 'P_cp/1', 'i_cp/1'; 'filter_vr/1', 'V_cp_min/1'; 'V_cp_min/1', 'i_cp/2'; 'i_cp/1', 'i_sum/1'; 'i_pfc/1', 'i_sum/2'; 'i_sum/1', 'S2PS_in/1'});
sig(D, {'i_pfc/1', 'p_in/1'; 'filter_vr/1', 'p_in/2'; 'p_in/1', 'eta/1'; 'eta/1', 'i_out/1'; 'V_bus_min/1', 'i_out/2'; 'i_out/1', 'S2PS_out/1'; 'sample_vb/1', 'V_bus_min/1'; 'sample_vb/1', 'Load_385_350/1'; 'Load_385_350/1', 'P_load/1'; 'P_load/1', 'i_load/1'; 'V_bus_min/1', 'i_load/2'; 'i_load/1', 'S2PS_load/1'; 'PS2S_vb/1', 'v_bus/1'});
net(D, 'S2PS_in.R1', 'PFC_in.R1');  net(D, 'S2PS_out.R1', 'PFC_out.R1');  net(D, 'S2PS_load.R1', 'Load.R1');
msk(D, 'Stand-in for topics 3 and 4: averaged PFC with the 400 V bus, or one of two test loads.', { ...
    'Which load', '', '', ''
    'load_kind', '1 = PFC and bus, 2 = R_TEST, 3 = constant power without PFC', '-', 'Down.load_kind'
    'R_test', 'R_TEST', 'ohm', 'Down.R_test'
    'P_cp', 'Constant power', 'W', 'Down.P_cp'
    'V_cp_lo', 'Lowest voltage used for the constant power', 'V', 'Down.V_cp_lo'
    'V_cp_hi', 'Highest voltage used for the constant power', 'V', 'Down.V_cp_hi'
    'R_link', 'Closed link J11', 'ohm', 'Fe.R_link'
    'G_link', 'Open link J11', 'S', 'Fe.G_link'
    'Bypass diode D6 and C_BUS', '', '', ''
    'Vf_D6', 'D6, forward voltage', 'V', 'Down.Vf_D6'
    'R_D6', 'D6, resistance', 'ohm', 'Down.R_D6'
    'C_bus', 'C_BUS, capacitance', 'F', 'Down.C_bus'
    'ESR', 'C_BUS, series resistance', 'ohm', 'Down.ESR'
    'V_bus0', 'C_BUS, voltage at t = 0', 'V', 'Down.V_bus0'
    'Averaged PFC', '', '', ''
    'V_bus_ref', 'Bus voltage, target', 'V', 'Specs.Vout_bus'
    'K_p', 'Voltage loop, proportional gain', 'W/V', 'Ctrl.Kp'
    'K_i', 'Voltage loop, integral gain', 'W/(V*s)', 'Ctrl.Ki'
    'P_lim', 'Highest input power', 'W', 'AcIn.P_lim'
    'eta_pfc', 'Efficiency of the PFC stage', '-', 'Down.eta'
    'Ts_ctrl', 'Sample time of the controller', 's', 'SimCtrl.Ts_ctrl'
    'Load of the bus', '', '', ''
    'P_ld', 'Load power', 'W', 'Down.P_load'
    'V_ld_on', 'Load starts above', 'V', 'Down.V_ld_on'
    'V_ld_off', 'Load stops below', 'V', 'Down.V_ld_off'
    'Limits and filters of the calculation', '', '', ''
    'V_rms_lo', 'Lowest RMS value used', 'V', 'Down.V_rms_lo'
    'V_rms_hi', 'Highest RMS value used', 'V', 'Down.V_rms_hi'
    'V_bus_lo', 'Lowest bus voltage used', 'V', 'Down.V_bus_lo'
    'V_bus_hi', 'Highest bus voltage used', 'V', 'Down.V_bus_hi'
    'tau_s', 'Filter of the voltage sensors', 's', 'Down.tau_s'});

%% ------------------------------------------------ top level
m = Simulink.Mask.create(T);  m.Type = M;  m.Description = 'Topic 2. Open it to see the six subsystems [N1] to [N6]. Fe.mode selects the rectifier; every value is in their masks.';  m.Display = 'disp(''TOPIC 2'')';  m.IconOpaque = 'opaque-with-ports';
G = [M '/UP_Utility_Grid'];  Q = [M '/T01_AC_Mains_Input'];
at = @(b_, s, k) get_param(getfield(get_param(b_, 'PortHandles'), s, {k}), 'Position'); %#ok<GFLD>
for k = 1:3, u = at(G, 'RConn', k);  w = at(Q, 'LConn', k);  x = 185 + 12*k;  add_line(M, [u; x u(2); x w(2); w]);  if k == 3, pe = [x w(2)]; end, end
for q = [1 2; 1 2; 540 555], u = at(Q, 'RConn', q(1));  w = at(T, 'LConn', q(2));  add_line(M, [u; q(3) u(2); q(3) w(2); w]); end
w = at(T, 'LConn', 3);  add_line(M, [pe; pe(1) 480; 570 480; 570 w(2); w]);
for q = [1 2; 3 4], u = at(T, 'RConn', q(1,1));  w = at(D, 'LConn', q(1,1));  x = 855 + 15*q(1,1);  add_line(M, [u; x u(2); x w(2); w]);  u = at(T, 'RConn', 2);  w = at(D, 'LConn', 2);  add_line(M, [u; 885 u(2); 885 w(2); w]);  break, end
b(M, 'scope', 'Scope', 1290, 700);  set_param([M '/Scope'], 'Position', [1300 520 1360 860]);  cfg = get_param([M '/Scope'], 'ScopeConfiguration');  cfg.NumInputPorts = '8';  cfg.LayoutDimensions = [8 1];
names = {'v_ac', 'AC_OK', 'PFC_EN', 'i_ac', 'v_rect', 'PF', 'THD', 'v_bus'};
o = {at(Q, 'Outport', 1), at(Q, 'Outport', 3), at(Q, 'Outport', 5), at(Q, 'Outport', 6), at(T, 'Outport', 1), at(T, 'Outport', 2), at(T, 'Outport', 3), at(D, 'Outport', 1)};  lane = [525 513 489 477 850 838 826 1185];
for k = 1:8
    p = o{k};  e = at([M '/Scope'], 'Inport', k);  add_line(M, [p; lane(k) p(2); lane(k) e(2); e]);
    x = 1080 + 118*(k == 8);                                    % v_bus comes from the right side of the PFC block
    b(M, 'log', ['log_' names{k}], x + 50, e(2) + 21, 'VariableName', names{k}, 'ShowName', 'off');  add_line(M, [x e(2); x e(2)+21; at([M '/log_' names{k}], 'Inport', 1)]);
end
w = at(T, 'Inport', 1);  add_line(M, [525 o{1}(2); 525 w(2); w]);  w = at(T, 'Inport', 2);  add_line(M, [513 o{2}(2); 513 w(2); w]);
w = at(D, 'Inport', 1);  add_line(M, [489 o{3}(2); 489 90; 920 90; 920 w(2); w]);
u = at(Q, 'Outport', 2);  w = at(D, 'Inport', 2);  add_line(M, [u; 501 u(2); 501 105; 905 105; 905 w(2); w]);
b(M, 'log', 'log_K1_ON', 1130, 500, 'VariableName', 'K1_ON', 'ShowName', 'off');  u = at(Q, 'Outport', 4);  add_line(M, [u; 465 u(2); 465 500; at([M '/log_K1_ON'], 'Inport', 1)]);

settings = {'Solver', 'ode23'; 'StopTime', 'SimCtrl.T_stop'; 'MaxStep', '1e-3'; 'RelTol', '1e-4'; 'ReturnWorkspaceOutputs', 'on'; 'SimscapeLogType', 'none'
            'InitFcn', 'if ~exist(''Fe'', ''var''), init_AC_DC_Front_End; end'};
for k = 1:size(settings, 1), set_param(M, settings{k,1}, settings{k,2}); end
for q = [{M; T; D}; find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^N\d_')]', K.place_names(q{1}); end
ln = find_system(M, 'FindAll', 'on', 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'line', 'Connected', 'off');
assert(isempty(ln), 'Loose lines in: %s', strjoin(unique(get_param(ln, 'Parent')), ', '));      % a line that ends nowhere reads as 0
save_system(M, fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Models', [M '.slx']));
fprintf('%s built, %d blocks\n', M, numel(find_system(M, 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'block')));
end
