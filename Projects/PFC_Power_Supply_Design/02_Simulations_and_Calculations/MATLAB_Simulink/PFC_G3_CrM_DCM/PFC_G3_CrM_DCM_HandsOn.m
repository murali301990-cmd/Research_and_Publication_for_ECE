%% PFC guide 3, critical and discontinuous conduction: the tested steps behind the PDF guide
% The guide PFC_G3_CrM_DCM_HandsOn_RevA.pdf builds this model with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (tested in R2026b).

%% Step 0: predict the result with hand formulas
P = 150;  Vo = 400;  L = 330e-6;  C = 150e-6;  Vac = [90 230 264];  g = P/0.95./Vac.^2;  vpk = sqrt(2)*Vac;
disp(array2table([Vac; round(P/0.95./Vac, 3); round(2*L*g*1e6, 2); round(2*g.*vpk, 2); round((1 - vpk/Vo)./(2*L*g)/1e3, 1); round(1./(2*L*g)/1e3)].', ...
    'VariableNames', {'V_ac', 'I_rms_A', 'On_time_us', 'Choke_peak_A', 'f_peak_kHz', 'f_zero_kHz'}));
v = vpk.'*sin(linspace(0, pi, 1e4));  s = v./(1 - v/Vo);  h = @(n) 2*mean(s.*sin(n*linspace(0, pi, 1e4)), 2);  H = zeros(3, 20);
for k = 1:20, H(:, k) = h(2*k - 1); end
fprintf('DCM with a constant on-time: third harmonic %.0f, %.0f, %.0f %%, THD %.0f, %.0f, %.0f %%\n', 100*abs(H(:, 2)./H(:, 1)), 100*vecnorm(H(:, 2:end), 2, 2)./H(:, 1));
fprintf('Bus ripple %.1f V, bus after 20 ms without mains %.0f V. Voltage loop Kp %.4f, Ki %.2f\n', P/(2*pi*50*C*Vo), sqrt(Vo^2 - 2*P*0.02/C), 2*pi*10*C*Vo/50, 2*pi*10*C*Vo/50*2*pi*2.5);

%% Step 1: make a new, empty model
mdl = 'crm_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('fl_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: the power stage
MOS = find_system(['ee_lib/Semiconductors &' NL 'Converters'], 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^MOSFET\s*\(Ideal');  MOS = MOS{1};
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];  IM = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
VM  = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
P2S = 'nesl_utility/PS-Simulink Converter';  S2P = 'nesl_utility/Simulink-PS Converter';
GO  = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  SW = 'simulink/Sources/Sine Wave';
ph   = @(b, k) getfield(get_param([mdl '/' b], 'PortHandles'), 'Outport', {k});                      %#ok<GFLD>
logs = @(b, n) set_param(ph(b, 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', n);
add_block('fl_lib/Electrical/Electrical Sources/Controlled Voltage Source', [mdl '/V_ac'], 'Position', pos(60, 190, 40, 40));
add_block(S2P, [mdl '/S2PS_v'], 'Unit', 'V', 'Orientation', 'left', 'Position', pos(150, 200, 20, 20));
add_block(SW, [mdl '/Mains'], 'Amplitude', '230*sqrt(2)', 'Frequency', '2*pi*50', 'Orientation', 'left', 'Position', pos(230, 193, 40, 34));
add_block(IM, [mdl '/I_line'], 'Position', pos(160, 60, 40, 40));
xy = [360 120; 450 120; 360 290; 450 290];
for k = 1:4
    add_block(DIO, sprintf('%s/D%d', mdl, k), 'Orientation', 'up', 'Position', pos(xy(k, 1), xy(k, 2), 30, 30), 'Vf', '0.8', 'Ron', '0.05');
end
add_block('ee_lib/Passive/Inductor', [mdl '/L1'], 'Position', pos(520, 70, 50, 20), 'l', '330e-6', 'r', '0.2');
add_block(IM, [mdl '/I_L'], 'Position', pos(610, 60, 40, 40));
add_block(MOS, [mdl '/Q1'], 'Position', pos(740, 200, 40, 50), 'Rds', '0.3', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add_block(DIO, [mdl '/D5'], 'Position', pos(810, 72, 30, 30), 'Vf', '1', 'Ron', '0.1');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_bus'], 'Orientation', 'down', 'Position', pos(900, 200, 20, 40), ...
    'c', '150e-6', 'r', '0.4', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '400');
add_block('ee_lib/Passive/Constant Power Load', [mdl '/Load'], 'Orientation', 'down', 'Position', pos(980, 200, 20, 40), 'consumed_power', '150');
add_block(VM, [mdl '/V_bus'], 'Position', pos(1060, 195, 40, 50));
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], 'Position', pos(890, 400, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(970, 405, 60, 30));
add_block(S2P, [mdl '/S2PS_q'], 'Position', pos(680, 215, 20, 20));
add_block(P2S, [mdl '/PS_i'], 'Unit', 'A', 'Position', pos(230, 10, 30, 20));
add_block(P2S, [mdl '/PS_iL'], 'Unit', 'A', 'Position', pos(680, 10, 30, 20));
add_block(P2S, [mdl '/PS_vo'], 'Unit', 'V', 'Position', pos(1130, 290, 30, 20));
tag = {'v', 60, 120;  'i', 290, 8;  'iL', 740, 8;  'vo', 1190, 288};
for k = 1:4, add_block(GO, [mdl '/To_' tag{k,1}], 'GotoTag', tag{k,1}, 'Position', pos(tag{k,2}, tag{k,3}, 50, 24)); end
set_param([mdl '/To_v'], 'Orientation', 'left', 'Position', pos(200, 258, 50, 24));
wire('Mains/1', 'S2PS_v/1');             wire('Mains/1', 'To_v/1');           wire('S2PS_v/RConn 1', 'V_ac/RConn 1');
wire('V_ac/LConn 1', 'I_line/LConn 1');  wire('I_line/RConn 2', 'D1/LConn 1');  wire('D1/LConn 1', 'D3/RConn 1');
wire('V_ac/RConn 2', 'D2/LConn 1');      wire('D2/LConn 1', 'D4/RConn 1');
wire('D1/RConn 1', 'D2/RConn 1');        wire('D3/LConn 1', 'D4/LConn 1');
wire('D2/RConn 1', 'L1/LConn 1');        wire('L1/RConn 1', 'I_L/LConn 1');   wire('I_L/RConn 2', 'Q1/RConn 1');
wire('Q1/RConn 1', 'D5/LConn 1');        wire('D5/RConn 1', 'C_bus/LConn 1');  wire('C_bus/LConn 1', 'Load/LConn 1');
wire('Load/LConn 1', 'V_bus/LConn 1');   wire('D4/LConn 1', 'Q1/RConn 2');    wire('Q1/RConn 2', 'C_bus/RConn 1');
wire('C_bus/RConn 1', 'Load/RConn 1');   wire('Load/RConn 1', 'V_bus/RConn 2');
wire('C_bus/RConn 1', 'GND/LConn 1');    wire('C_bus/RConn 1', 'Solver/RConn 1');
wire('S2PS_q/RConn 1', 'Q1/LConn 1');
wire('I_line/RConn 1', 'PS_i/LConn 1');  wire('PS_i/1', 'To_i/1');
wire('I_L/RConn 1', 'PS_iL/LConn 1');    wire('PS_iL/1', 'To_iL/1');
wire('V_bus/RConn 1', 'PS_vo/LConn 1');  wire('PS_vo/1', 'To_vo/1');
logs('Mains', 'v');  logs('PS_i', 'i');  logs('PS_iL', 'iL');  logs('PS_vo', 'vo');

%% Step 3: the meter: power, power factor and all harmonics up to 40
X = 'simulink/Math Operations/Product';  G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
SQ = 'simulink/Math Operations/Sqrt';  IN = 'simulink/Continuous/Integrator';  SAT = 'simulink/Discontinuities/Saturation';
MX = 'simulink/Signal Routing/Mux';  DX = 'simulink/Signal Routing/Demux';  SEL = 'simulink/Signal Routing/Selector';
DS = 'simulink/Sinks/Display';  UD = 'simulink/Discrete/Unit Delay';  ZH = 'simulink/Discrete/Zero-Order Hold';  SC = 'simulink/Sinks/Scope';
DI = 'simulink/Discrete/Discrete-Time Integrator';  K = 'simulink/Sources/Constant';  RL = 'simulink/Discontinuities/Relay';
mx = 1330;
add_block(FR, [mdl '/M_v'], 'GotoTag', 'v', 'Position', pos(mx, 60, 50, 24));
add_block(FR, [mdl '/M_i'], 'GotoTag', 'i', 'Position', pos(mx, 120, 50, 24));
add_block(MX, [mdl '/both'], 'Inputs', '2', 'Position', pos(mx + 80, 55, 6, 95));
add_block(IN, [mdl '/Area'], 'Position', pos(mx + 110, 88, 30, 30));
add_block(ZH, [mdl '/Sample'], 'SampleTime', '1e-5', 'Position', pos(mx + 165, 86, 40, 34));
add_block(UD, [mdl '/Before'], 'SampleTime', '1e-5', 'Position', pos(mx + 225, 130, 40, 34));
add_block(A,  [mdl '/Rise'], 'Inputs', '+-', 'Position', pos(mx + 290, 90, 20, 70));
add_block(G,  [mdl '/by_Ts'], 'Gain', '1e5', 'Position', pos(mx + 335, 110, 50, 30));
add_block(DX, [mdl '/v_and_i'], 'Outputs', '2', 'Position', pos(mx + 415, 60, 6, 130));
add_block(SW, [mdl '/sin_n'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50*(1:40)', 'SampleTime', '1e-5', 'Position', pos(mx + 405, 275, 40, 30));
add_block(SW, [mdl '/cos_n'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50*(1:40)', 'Phase', 'pi/2', 'SampleTime', '1e-5', 'Position', pos(mx + 405, 355, 40, 30));
nm = {'p', 'x_sin', 'x_cos'};
for k = 1:3, add_block(X, [mdl '/' nm{k}], 'Position', pos(mx + 500, [70 250 340]*((1:3) == k).', 30, 40)); end
add_block(MX, [mdl '/all'], 'Inputs', '3', 'Position', pos(mx + 580, 70, 6, 310));
add_block(DI, [mdl '/Sum_up'], 'SampleTime', '1e-5', 'Position', pos(mx + 610, 205, 40, 40));
add_block('simulink/Discrete/Delay', [mdl '/Cycle_ago'], 'DelayLength', '2000', 'Position', pos(mx + 680, 265, 40, 34));
add_block(A,  [mdl '/One_cycle'], 'Inputs', '+-', 'Position', pos(mx + 745, 205, 20, 90));
add_block(G,  [mdl '/by_T'], 'Gain', '50', 'Position', pos(mx + 790, 235, 40, 30));
add_block(DX, [mdl '/split'], 'Outputs', '[1 40 40]', 'Position', pos(mx + 860, 80, 6, 330));
rx = mx + 930;
add_block('simulink/Math Operations/Sum of Elements', [mdl '/Sum_all'], 'Position', pos(rx - 10, 150, 30, 30));
add_block(SQ, [mdl '/I_rms'], 'Position', pos(rx + 40, 150, 30, 30));
add_block(G,  [mdl '/S'], 'Gain', '230', 'Position', pos(rx + 110, 110, 50, 30));
add_block(X,  [mdl '/PF'], 'Inputs', '*/', 'Position', pos(rx + 240, 82, 30, 40));
add_block(X,  [mdl '/a_sq'], 'Position', pos(rx - 10, 270, 30, 40));
add_block(X,  [mdl '/b_sq'], 'Position', pos(rx - 10, 345, 30, 40));
add_block(A,  [mdl '/In_sq'], 'Inputs', '++', 'Position', pos(rx + 50, 280, 20, 90));
add_block(SQ, [mdl '/I_n'], 'Position', pos(rx + 100, 310, 30, 30));
add_block(SEL, [mdl '/I_1'], 'InputPortWidth', '40', 'Indices', '1', 'Position', pos(rx + 170, 215, 40, 30));
add_block(SEL, [mdl '/I_3'], 'InputPortWidth', '40', 'Indices', '3', 'Position', pos(rx + 170, 270, 40, 30));
add_block(SEL, [mdl '/Rest'], 'InputPortWidth', '40', 'Indices', '2:40', 'Position', pos(rx + 100, 390, 40, 30));
add_block('simulink/Math Operations/Sum of Elements', [mdl '/Sum_n'], 'Position', pos(rx + 165, 390, 30, 30));
add_block(SQ, [mdl '/I_harm'], 'Position', pos(rx + 220, 390, 30, 30));
add_block(X,  [mdl '/ratio_3'], 'Inputs', '*/', 'Position', pos(rx + 290, 262, 30, 40));
add_block(X,  [mdl '/ratio'], 'Inputs', '*/', 'Position', pos(rx + 290, 385, 30, 40));
add_block(G,  [mdl '/H3'], 'Gain', '100', 'Position', pos(rx + 350, 267, 50, 30));
add_block(G,  [mdl '/THD'], 'Gain', '100', 'Position', pos(rx + 350, 390, 50, 30));
add_block(SEL, [mdl '/Odd'], 'InputPortWidth', '40', 'Indices', '3:2:39', 'Position', pos(rx + 170, 450, 40, 30));
add_block(G,  [mdl '/Limit_D'], 'Gain', '[3.4 1.9 1 0.5 0.35 3.85./(13:2:39)]*1e-3', 'Position', pos(rx + 100, 510, 120, 40));
add_block(X,  [mdl '/by_limit'], 'Inputs', '*/', 'Position', pos(rx + 290, 465, 30, 40));
add_block('simulink/Math Operations/MinMax', [mdl '/Worst'], 'Function', 'max', 'Inputs', '1', 'Position', pos(rx + 350, 470, 30, 30));
add_block(G,  [mdl '/pct'], 'Gain', '100', 'Position', pos(rx + 400, 470, 40, 30));
show = {'P', 'split', 40;  'PF', 'PF', 87;  'I', 'I_rms', 150;  'H3', 'H3', 267;  'THD', 'THD', 390;  'D', 'pct', 470};
for k = 1:6, add_block(DS, [mdl '/Show_' show{k,1}], 'Position', pos(rx + 480, show{k,3}, 90, 30)); end
conn = {'M_v/1','both/1';  'M_i/1','both/2';  'both/1','Area/1';  'Area/1','Sample/1';  'Sample/1','Rise/1';  'Sample/1','Before/1'; ...
        'Before/1','Rise/2';  'Rise/1','by_Ts/1';  'by_Ts/1','v_and_i/1';  'v_and_i/1','p/1';  'v_and_i/2','p/2'; ...
        'v_and_i/2','x_sin/1';  'sin_n/1','x_sin/2';  'v_and_i/2','x_cos/1';  'cos_n/1','x_cos/2'; ...
        'p/1','all/1';  'x_sin/1','all/2';  'x_cos/1','all/3';  'all/1','Sum_up/1'; ...
        'Sum_up/1','One_cycle/1';  'Sum_up/1','Cycle_ago/1';  'Cycle_ago/1','One_cycle/2';  'One_cycle/1','by_T/1';  'by_T/1','split/1'; ...
        'split/1','Show_P/1';  'split/1','PF/1';  'In_sq/1','Sum_all/1';  'Sum_all/1','I_rms/1';  'I_rms/1','Show_I/1';  'I_rms/1','S/1';  'S/1','PF/2';  'PF/1','Show_PF/1'; ...
        'split/2','a_sq/1';  'split/2','a_sq/2';  'split/3','b_sq/1';  'split/3','b_sq/2';  'a_sq/1','In_sq/1';  'b_sq/1','In_sq/2'; ...
        'In_sq/1','I_n/1';  'I_n/1','I_1/1';  'I_n/1','I_3/1';  'I_3/1','ratio_3/1';  'I_1/1','ratio_3/2';  'ratio_3/1','H3/1';  'H3/1','Show_H3/1'; ...
        'In_sq/1','Rest/1';  'Rest/1','Sum_n/1';  'Sum_n/1','I_harm/1';  'I_harm/1','ratio/1';  'I_1/1','ratio/2';  'ratio/1','THD/1';  'THD/1','Show_THD/1'; ...
        'I_n/1','Odd/1';  'Odd/1','by_limit/1';  'split/1','Limit_D/1';  'Limit_D/1','by_limit/2';  'by_limit/1','Worst/1';  'Worst/1','pct/1';  'pct/1','Show_D/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
for k = 1:6, set_param(ph(show{k,2}, 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', ['m_' show{k,1}]); end
add_block(FR, [mdl '/S_iL'], 'GotoTag', 'iL', 'Position', pos(mx, 230, 50, 24));
add_block(FR, [mdl '/S_vo'], 'GotoTag', 'vo', 'Position', pos(mx, 300, 50, 24));
add_block(SC, [mdl '/Scope_iL'], 'Position', pos(mx + 110, 222, 40, 40));
add_block(SC, [mdl '/Scope_vo'], 'Position', pos(mx + 110, 292, 40, 40));
wire('S_iL/1', 'Scope_iL/1');  wire('S_vo/1', 'Scope_vo/1');
last = @(o, n) o.logsout.getElement(n).Values.Data(end);                % what a display shows at the end
line_ = @(o) round([last(o, 'm_P'), last(o, 'm_I')*1000, last(o, 'm_PF')*1000, last(o, 'm_THD')*10, last(o, 'm_H3')*10, last(o, 'm_D')])./[1 1000 1000 10 10 1];
say  = @(o) fprintf('Show_P %.1f W, Show_I %.3f A, Show_PF %.3f, Show_THD %.1f %%, Show_H3 %.1f %%, Show_D %.0f %%\n', ...
    last(o, 'm_P'), last(o, 'm_I'), last(o, 'm_PF'), last(o, 'm_THD'), last(o, 'm_H3'), last(o, 'm_D'));
bus  = @(r) fprintf('Highest choke current %.2f A, bus %.1f to %.1f V in the last line cycle\n', r.iLmax, r.vmin, r.vmax);
freq = @(r) fprintf('Switching frequency %.0f kHz at the crest, up to %.0f kHz near the zero crossing, %.0f kHz on average\n', r.fcrest, r.fmax, r.fmean);

%% Step 4: critical conduction with a constant on-time
cy = 560;  TF = 'simulink/Continuous/Transfer Fcn';  SWI = 'simulink/Signal Routing/Switch';  AB = 'simulink/Math Operations/Abs';
add_block(K,  [mdl '/up'], 'Value', '1e6', 'Position', pos(40, cy - 40, 50, 30));
add_block(FR, [mdl '/Q_now'], 'GotoTag', 'q', 'Position', pos(40, cy + 13, 50, 24));
add_block(K,  [mdl '/down'], 'Value', '-1e9', 'Position', pos(40, cy + 60, 50, 30));
add_block(SWI, [mdl '/Charge'], 'Criteria', 'u2 >= Threshold', 'Threshold', '7.5', 'Position', pos(130, cy - 5, 40, 60));
add_block(IN, [mdl '/Timer'], 'LimitOutput', 'on', 'UpperSaturationLimit', '100', 'LowerSaturationLimit', '0', 'Position', pos(210, cy + 10, 30, 30));
add_block(K,  [mdl '/t_fixed'], 'Value', '1.87', 'Position', pos(560, cy + 58, 50, 30));
add_block(A,  [mdl '/t_left'], 'Inputs', '+-', 'Position', pos(720, cy + 5, 20, 90));
add_block(RL, [mdl '/Time_up'], 'OnSwitchValue', '0', 'OffSwitchValue', '-0.1', 'OnOutputValue', '2', 'OffOutputValue', '0', 'Position', pos(780, cy + 35, 40, 30));
add_block(FR, [mdl '/In_iL'], 'GotoTag', 'iL', 'Position', pos(40, cy + 438, 50, 24));
add_block(TF, [mdl '/Sense'], 'Numerator', '[1]', 'Denominator', '[5e-8 1]', 'Position', pos(120, cy + 430, 80, 40));
add_block(RL, [mdl '/ZCD'], 'OnSwitchValue', '0.02', 'OffSwitchValue', '0.02', 'OnOutputValue', '0', 'OffOutputValue', '1', 'Position', pos(780, cy + 395, 40, 30));
add_block(RL, [mdl '/Too_high'], 'OnSwitchValue', '7', 'OffSwitchValue', '6.9', 'OnOutputValue', '2', 'OffOutputValue', '0', 'Position', pos(780, cy + 530, 40, 30));
add_block(A,  [mdl '/set_reset'], 'Inputs', '+--', 'Position', pos(1050, cy + 130, 20, 180));
add_block(RL, [mdl '/Latch'], 'OnSwitchValue', '0.5', 'OffSwitchValue', '-0.5', 'OnOutputValue', '15', 'OffOutputValue', '0', 'Position', pos(1110, cy + 205, 40, 30));
add_block(GO, [mdl '/To_q'], 'GotoTag', 'q', 'Position', pos(1190, cy + 208, 50, 24));
add_block(FR, [mdl '/At_q'], 'GotoTag', 'q', 'Position', pos(600, 213, 50, 24));
conn = {'up/1','Charge/1';  'Q_now/1','Charge/2';  'down/1','Charge/3';  'Charge/1','Timer/1';  'Timer/1','t_left/1';  't_fixed/1','t_left/2'; ...
        't_left/1','Time_up/1';  'In_iL/1','Sense/1';  'Sense/1','ZCD/1';  'Sense/1','Too_high/1';  'ZCD/1','set_reset/1';  'Time_up/1','set_reset/2'; ...
        'Too_high/1','set_reset/3';  'set_reset/1','Latch/1';  'Latch/1','To_q/1';  'At_q/1','S2PS_q/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('Latch', 'q');
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '0.06', 'MaxStep', '1e-6', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
g3 = struct();  z = [0.0449 0.0452];                                    % time window for the zoomed pictures: the crest is at 45 ms
out = sim(mdl);  say(out);  g3.fixed = g3_numbers(out, z);  bus(g3.fixed);  freq(g3.fixed);

%% Step 5: voltage loop and feed-forward: the on-time becomes 2 L g
vy = 1200;  fy = 1380;
lh = get_param([mdl '/t_fixed'], 'LineHandles');  delete_line(lh.Outport);  delete_block([mdl '/t_fixed']);
add_block(FR, [mdl '/In_vo'], 'GotoTag', 'vo', 'Position', pos(40, vy + 58, 50, 24));
add_block(K,  [mdl '/V_set'], 'Value', '400', 'Position', pos(45, vy - 5, 40, 30));
add_block(A,  [mdl '/vo_error'], 'Inputs', '+-', 'Position', pos(130, vy - 10, 20, 100));
add_block(G,  [mdl '/Kp_v'], 'Gain', '0.0754', 'Position', pos(200, vy - 5, 60, 30));
add_block(G,  [mdl '/Ki_v'], 'Gain', '1.18', 'Position', pos(200, vy + 60, 50, 30));
add_block(IN, [mdl '/Int_v'], 'InitialCondition', '3.05', 'LimitOutput', 'on', 'UpperSaturationLimit', '4', 'LowerSaturationLimit', '0', 'Position', pos(280, vy + 60, 30, 30));
add_block(A,  [mdl '/v_pi'], 'Inputs', '++', 'Position', pos(350, vy, 20, 80));
add_block(A,  [mdl '/pole_in'], 'Inputs', '+-', 'Position', pos(410, vy + 15, 20, 60));
add_block(G,  [mdl '/pole_w'], 'Gain', '2*pi*40', 'Position', pos(460, vy + 30, 60, 30));
add_block(IN, [mdl '/pole'], 'InitialCondition', '3.05', 'Position', pos(550, vy + 30, 30, 30));
add_block(SAT, [mdl '/V_ea'], 'UpperLimit', '4', 'LowerLimit', '0', 'Position', pos(630, vy + 30, 30, 30));
add_block(G,  [mdl '/K_m'], 'Gain', '50', 'Position', pos(700, vy + 30, 50, 30));
add_block(X,  [mdl '/g'], 'Inputs', '*//', 'Position', pos(810, vy + 20, 30, 90));
add_block(GO, [mdl '/To_g'], 'GotoTag', 'g', 'Position', pos(890, vy + 53, 50, 24));
add_block(FR, [mdl '/In_v2'], 'GotoTag', 'v', 'Position', pos(40, fy + 18, 50, 24));
add_block(AB, [mdl '/v_abs2'], 'Position', pos(120, fy + 15, 30, 30));
for k = 1:2
    n = num2str(k);  x = 220*(k - 1);
    add_block(A,  [mdl '/ff' n '_in'], 'Inputs', '+-', 'Position', pos(200 + x, fy + 15, 20, 60));
    add_block(G,  [mdl '/ff' n '_w'], 'Gain', '2*pi*15', 'Position', pos(250 + x, fy + 30, 60, 30));
    add_block(IN, [mdl '/ff' n], 'InitialCondition', '0.9*230', 'Position', pos(340 + x, fy + 30, 30, 30));
end
add_block(G,  [mdl '/V_rms'], 'Gain', '1.11', 'Position', pos(650, fy + 30, 50, 30));
add_block(FR, [mdl '/In_g'], 'GotoTag', 'g', 'Position', pos(40, cy + 113, 50, 24));
add_block(G,  [mdl '/two_L'], 'Gain', '660', 'Position', pos(120, cy + 110, 60, 30));
conn = {'V_set/1','vo_error/1';  'In_vo/1','vo_error/2';  'vo_error/1','Kp_v/1';  'vo_error/1','Ki_v/1';  'Ki_v/1','Int_v/1'; ...
        'Kp_v/1','v_pi/1';  'Int_v/1','v_pi/2';  'v_pi/1','pole_in/1';  'pole/1','pole_in/2';  'pole_in/1','pole_w/1';  'pole_w/1','pole/1'; ...
        'pole/1','V_ea/1';  'V_ea/1','K_m/1';  'K_m/1','g/1';  'g/1','To_g/1';  'In_g/1','two_L/1';  'two_L/1','t_left/2'; ...
        'In_v2/1','v_abs2/1';  'v_abs2/1','ff1_in/1';  'ff1/1','ff1_in/2';  'ff1_in/1','ff1_w/1';  'ff1_w/1','ff1/1'; ...
        'ff1/1','ff2_in/1';  'ff2/1','ff2_in/2';  'ff2_in/1','ff2_w/1';  'ff2_w/1','ff2/1';  'ff2/1','V_rms/1';  'V_rms/1','g/2';  'V_rms/1','g/3'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('V_ea', 'vea');  logs('V_rms', 'vff');  logs('two_L', 'ton');
out = sim(mdl);  say(out);  g3.crm = g3_numbers(out, z);  bus(g3.crm);  freq(g3.crm);
fprintf('Error voltage V_ea %.2f V, on-time %.2f us on average. Bus ripple %.1f V\n', mean(g3.crm.vea), mean(g3.crm.ton), g3.crm.vmax - g3.crm.vmin);

%% Step 6: experiments with critical conduction: line voltage, load, a late start
line_v = @(U) cellfun(@(b, p, v) set_param([mdl '/' b], p, v), {'Mains', 'ff1', 'ff2', 'S'}, {'Amplitude', 'InitialCondition', 'InitialCondition', 'Gain'}, ...
    {sprintf('%d*sqrt(2)', U), sprintf('0.9*%d', U), sprintf('0.9*%d', U), num2str(U)});
start  = @(x) cellfun(@(b) set_param([mdl '/' b], 'InitialCondition', num2str(x)), {'Int_v', 'pole'});
vac = [90 230 264];  ta = zeros(3, 9);
for k = 1:3
    if vac(k) == 230, out_ = out;  r = g3.crm;
    else, line_v(vac(k));  out_ = sim(mdl);  r = g3_numbers(out_, z); end
    if k == 1, r = g3_numbers(out_, [z 1]); end
    g3.line{k} = r;  x = line_(out_);  ta(k, :) = [vac(k), x(1:5), round(r.iLmax, 2), round([r.fcrest r.fmax])];
end
line_v(230);
disp(array2table(ta, 'VariableNames', {'V_ac', 'P_in', 'I_rms', 'PF', 'THD', 'H3', 'Peak_iL', 'f_crest', 'f_max'}));
set_param([mdl '/Load'], 'consumed_power', '75');  start(1.53);
out_ = sim(mdl);  fprintf('75 W: ');  say(out_);  r = g3_numbers(out_, z);  g3.half = r;  freq(r);
set_param([mdl '/Load'], 'consumed_power', '150');  start(3.05);
delete_line(mdl, 'ZCD/1', 'set_reset/1');
add_block('simulink/Continuous/Transport Delay', [mdl '/Late'], 'DelayTime', '0.7e-6', 'Position', pos(900, cy + 395, 40, 30));
wire('ZCD/1', 'Late/1');  wire('Late/1', 'set_reset/1');
out_ = sim(mdl);  fprintf('Start 0.7 us late: ');  say(out_);  g3.late = g3_numbers(out_, z);  freq(g3.late);
delete_line(mdl, 'ZCD/1', 'Late/1');  delete_line(mdl, 'Late/1', 'set_reset/1');  delete_block([mdl '/Late']);  wire('ZCD/1', 'set_reset/1');

%% Step 7: discontinuous conduction with a fixed clock of 40 kHz
MS = 'simulink/Signal Routing/Manual Switch';
delete_line(mdl, 'two_L/1', 't_left/2');  delete_line(mdl, 'ZCD/1', 'set_reset/1');
add_block(G,  [mdl '/by_f'], 'Gain', '25', 'Position', pos(210, cy + 135, 50, 30));
add_block(FR, [mdl '/In_v'], 'GotoTag', 'v', 'Position', pos(40, cy + 233, 50, 24));
add_block(AB, [mdl '/v_abs'], 'Position', pos(110, cy + 230, 30, 30));
add_block(G,  [mdl '/v_by_Vo'], 'Gain', '0', 'Position', pos(170, cy + 230, 60, 30));
add_block(K,  [mdl '/one'], 'Value', '1', 'Position', pos(245, cy + 187, 30, 30));
add_block(A,  [mdl '/room'], 'Inputs', '+-', 'Position', pos(305, cy + 185, 20, 70));
add_block(X,  [mdl '/t_sq'], 'Position', pos(370, cy + 150, 30, 50));
add_block(SQ, [mdl '/t_dcm'], 'Position', pos(440, cy + 160, 30, 30));
add_block(MS, [mdl '/On_time'], 'Position', pos(600, cy + 100, 40, 60));
add_block('simulink/Sources/Pulse Generator', [mdl '/Clock'], 'Period', '2.5e-5', 'PulseWidth', '2', 'Position', pos(780, cy + 460, 40, 30));
add_block(MS, [mdl '/Start'], 'Position', pos(900, cy + 405, 40, 60));
conn = {'two_L/1','by_f/1';  'by_f/1','t_sq/1';  'In_v/1','v_abs/1';  'v_abs/1','v_by_Vo/1';  'one/1','room/1';  'v_by_Vo/1','room/2';  'room/1','t_sq/2'; ...
        't_sq/1','t_dcm/1';  'two_L/1','On_time/1';  't_dcm/1','On_time/2';  'On_time/1','t_left/2';  'ZCD/1','Start/1';  'Clock/1','Start/2';  'Start/1','set_reset/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
set_param(ph('two_L', 1), 'DataLogging', 'off');  logs('On_time', 'ton');
set_param([mdl '/On_time'], 'sw', '0');  set_param([mdl '/Start'], 'sw', '0');      % by mouse: double-click them
start(1.55);  out_ = sim(mdl);  fprintf('DCM, constant on-time: ');  say(out_);  g3.dcm1 = g3_numbers(out_, z);  bus(g3.dcm1);
set_param([mdl '/v_by_Vo'], 'Gain', '1/400');  start(3.05);
tb = zeros(3, 8);
for k = 1:3
    line_v(vac(k));  out_ = sim(mdl);  r = g3_numbers(out_, z);  g3.dcm{k} = r;  x = line_(out_);
    tb(k, :) = [vac(k), x(1:5), round([r.iLmax, max(r.ton)], 2)];
end
line_v(230);
disp(array2table(tb, 'VariableNames', {'V_ac', 'P_in', 'I_rms', 'PF', 'THD', 'H3', 'Peak_iL', 'On_time_max'}));

%% Step 8: mixed mode: continuous near the crest, critical near the zero crossing
add_block(X,  [mdl '/i_want'], 'Position', pos(300, cy + 290, 30, 50));
add_block(SAT, [mdl '/I_limit'], 'UpperLimit', '3.5', 'LowerLimit', '0', 'Position', pos(370, cy + 300, 30, 30));
add_block(K,  [mdl '/Band'], 'Value', '1', 'Position', pos(370, cy + 365, 30, 30));
add_block('simulink/Math Operations/MinMax', [mdl '/smaller'], 'Function', 'min', 'Inputs', '2', 'Position', pos(440, cy + 340, 30, 50));
add_block(A,  [mdl '/i_up'], 'Inputs', '++', 'Position', pos(520, cy + 285, 20, 60));
add_block(A,  [mdl '/i_low'], 'Inputs', '+-', 'Position', pos(520, cy + 360, 20, 60));
add_block(A,  [mdl '/to_top'], 'Inputs', '+-', 'Position', pos(680, cy + 250, 20, 60));
add_block(A,  [mdl '/to_bottom'], 'Inputs', '+-', 'Position', pos(680, cy + 380, 20, 60));
add_block(RL, [mdl '/Peak_hit'], 'OnSwitchValue', '0', 'OffSwitchValue', '-0.01', 'OnOutputValue', '2', 'OffOutputValue', '0', 'Position', pos(780, cy + 265, 40, 30));
delete_line(mdl, 'Sense/1', 'ZCD/1');  delete_line(mdl, 'Time_up/1', 'set_reset/2');
add_block(MS, [mdl '/Stop'], 'Position', pos(900, cy + 180, 40, 60));
conn = {'In_g/1','i_want/1';  'v_abs/1','i_want/2';  'i_want/1','I_limit/1';  'I_limit/1','smaller/1';  'Band/1','smaller/2';  'I_limit/1','i_up/1';  'smaller/1','i_up/2'; ...
        'I_limit/1','i_low/1';  'smaller/1','i_low/2';  'Sense/1','to_top/1';  'i_up/1','to_top/2';  'Sense/1','to_bottom/1';  'i_low/1','to_bottom/2'; ...
        'to_bottom/1','ZCD/1';  'to_top/1','Peak_hit/1';  'Time_up/1','Stop/1';  'Peak_hit/1','Stop/2';  'Stop/1','set_reset/2'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('I_limit', 'iref');
set_param([mdl '/Start'], 'sw', '1');  set_param([mdl '/Stop'], 'sw', '0');
mx_ = [90 9; 90 1; 90 0.5; 230 0.5];  tc = zeros(4, 9);
for k = 1:4
    line_v(mx_(k, 1));  set_param([mdl '/Band'], 'Value', num2str(mx_(k, 2)));
    out_ = sim(mdl);  r = g3_numbers(out_, [z 1]);  g3.mix{k} = r;  x = line_(out_);
    tc(k, :) = [mx_(k, :), x(1:4), round(r.iLmax, 2), round([r.fcrest r.fmax])];
end
line_v(230);  set_param([mdl '/Band'], 'Value', '1');
disp(array2table(tc, 'VariableNames', {'V_ac', 'Band_A', 'P_in', 'I_rms', 'PF', 'THD', 'Peak_iL', 'f_crest', 'f_max'}));

%% Step 9: the choke as an equation: an integrator that cannot go below zero
%   L di/dt = |v| while Q1 is on, |v| - V_o while it is off, and i never falls below 0. That limit is the diode.
set_param([mdl '/On_time'], 'sw', '1');  set_param([mdl '/Stop'], 'sw', '1');        % back to critical conduction
ey = 1580;
add_block(K,  [mdl '/up_e'], 'Value', '1e6', 'Position', pos(40, ey - 40, 50, 30));
add_block(FR, [mdl '/Q_e'], 'GotoTag', 'qe', 'Position', pos(40, ey + 13, 50, 24));
add_block(K,  [mdl '/down_e'], 'Value', '-1e9', 'Position', pos(40, ey + 60, 50, 30));
add_block(SWI, [mdl '/Charge_e'], 'Criteria', 'u2 >= Threshold', 'Threshold', '7.5', 'Position', pos(130, ey - 5, 40, 60));
add_block(IN, [mdl '/Timer_e'], 'LimitOutput', 'on', 'UpperSaturationLimit', '100', 'LowerSaturationLimit', '0', 'Position', pos(210, ey + 10, 30, 30));
add_block(FR, [mdl '/In_ton'], 'GotoTag', 'ton', 'Position', pos(300, ey + 60, 50, 24));
add_block(GO, [mdl '/To_ton'], 'GotoTag', 'ton', 'Position', pos(680, cy + 163, 50, 24));
add_block(A,  [mdl '/t_left_e'], 'Inputs', '+-', 'Position', pos(400, ey + 5, 20, 90));
add_block(RL, [mdl '/Time_up_e'], 'OnSwitchValue', '0', 'OffSwitchValue', '-0.1', 'OnOutputValue', '2', 'OffOutputValue', '0', 'Position', pos(460, ey + 35, 40, 30));
add_block(FR, [mdl '/In_v3'], 'GotoTag', 'v', 'Position', pos(40, ey + 143, 50, 24));
add_block(AB, [mdl '/v_abs3'], 'Position', pos(120, ey + 140, 30, 30));
add_block(K,  [mdl '/zero'], 'Value', '0', 'Position', pos(40, ey + 200, 50, 30));
add_block(FR, [mdl '/Q_e2'], 'GotoTag', 'qe', 'Position', pos(40, ey + 253, 50, 24));
add_block(FR, [mdl '/In_vo3'], 'GotoTag', 'vo', 'Position', pos(40, ey + 303, 50, 24));
add_block(SWI, [mdl '/v_right'], 'Criteria', 'u2 >= Threshold', 'Threshold', '7.5', 'Position', pos(130, ey + 235, 40, 60));
add_block(A,  [mdl '/v_L'], 'Inputs', '+-', 'Position', pos(220, ey + 145, 20, 130));
add_block(G,  [mdl '/by_L'], 'Gain', '1/330e-6', 'Position', pos(280, ey + 195, 60, 30));
add_block(IN, [mdl '/i_e'], 'LimitOutput', 'on', 'UpperSaturationLimit', '20', 'LowerSaturationLimit', '0', 'Position', pos(380, ey + 195, 30, 30));
add_block(RL, [mdl '/ZCD_e'], 'OnSwitchValue', '0.02', 'OffSwitchValue', '0.001', 'OnOutputValue', '0', 'OffOutputValue', '1', 'Position', pos(460, ey + 195, 40, 30));
add_block(A,  [mdl '/set_reset_e'], 'Inputs', '+-', 'Position', pos(560, ey + 60, 20, 100));
add_block(RL, [mdl '/Latch_e'], 'OnSwitchValue', '0.5', 'OffSwitchValue', '-0.5', 'OnOutputValue', '15', 'OffOutputValue', '0', 'Position', pos(620, ey + 95, 40, 30));
add_block(GO, [mdl '/To_qe'], 'GotoTag', 'qe', 'Position', pos(700, ey + 98, 50, 24));
add_block(SC, [mdl '/Scope_e'], 'Position', pos(560, ey + 240, 40, 40));
conn = {'up_e/1','Charge_e/1';  'Q_e/1','Charge_e/2';  'down_e/1','Charge_e/3';  'Charge_e/1','Timer_e/1';  'Timer_e/1','t_left_e/1';  'On_time/1','To_ton/1'; ...
        'In_ton/1','t_left_e/2';  't_left_e/1','Time_up_e/1';  'In_v3/1','v_abs3/1';  'zero/1','v_right/1';  'Q_e2/1','v_right/2';  'In_vo3/1','v_right/3'; ...
        'v_abs3/1','v_L/1';  'v_right/1','v_L/2';  'v_L/1','by_L/1';  'by_L/1','i_e/1';  'i_e/1','ZCD_e/1';  'i_e/1','Scope_e/1'; ...
        'ZCD_e/1','set_reset_e/1';  'Time_up_e/1','set_reset_e/2';  'set_reset_e/1','Latch_e/1';  'Latch_e/1','To_qe/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('i_e', 'ie');
out_ = sim(mdl);  r = g3_numbers(out_, z);  g3.eq = r;
fprintf('Average choke current %.3f A in Simscape, %.3f A from the equation\n', mean(r.iL), mean(r.ie));

%% Step 10: your own block with a mask, and a 4-channel Scope
names = {'L1', 'I_L', 'PS_iL', 'Q1', 'D5', 'S2PS_q'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'Boost_Stage');
stage = [mdl '/Boost_Stage'];
old = {'Inport', 'Outport', 'PMIOPort'};  new = {{'gate'}, {'iL'}, {'rect_plus', 'bus_plus', 'minus'}};
for k = 1:3
    c = sort(find_system(stage, 'SearchDepth', 1, 'BlockType', old{k}));
    for j = 1:numel(c), set_param(c{j}, 'Name', new{k}{j}); end
end
m = Simulink.Mask.create(stage);                 % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'L_uH', 'Prompt', 'Choke [uH]', 'Value', '330');
m.addParameter('Type', 'edit', 'Name', 'R_on_mOhm', 'Prompt', 'Transistor on-resistance [mOhm]', 'Value', '300');
set_param([stage '/L1'], 'l', 'L_uH*1e-6');  set_param([stage '/Q1'], 'Rds', 'R_on_mOhm*1e-3');
add_block(SC, [mdl '/Scope'], 'Position', pos(1540, 680, 50, 200));
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');  cfg.NumInputPorts = '4';  cfg.LayoutDimensions = [4 1];
ch = {'v', 'i', 'iL', 'vo'};
for k = 1:4
    add_block(FR, sprintf('%s/CH%d', mdl, k), 'GotoTag', ch{k}, 'Position', pos(1400, 645 + 50*k, 50, 24));
    wire(sprintf('CH%d/1', k), sprintf('Scope/%d', k));
end
out_ = sim(mdl);  fprintf('Mask, 330 uH: ');  say(out_);  r = g3_numbers(out_);  bus(r);  freq(r);
set_param(stage, 'L_uH', '165');  set_param([mdl '/two_L'], 'Gain', '330');  out_ = sim(mdl);  fprintf('Mask, 165 uH: ');  say(out_);  r = g3_numbers(out_);  bus(r);  freq(r);
set_param(stage, 'L_uH', '330');  set_param([mdl '/two_L'], 'Gain', '660');

%% Step 11: a second small model: how a real chip finds the zero of the current
%   C_oss rings with the choke. A winding with a tenth of the turns shows the choke voltage. Its fall starts the next pulse.
mdl = 'zcd_bench';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);  open_system(mdl);
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');
DCV = ['fl_lib/Electrical/Electrical Sources/DC Voltage' NL 'Source'];
add_block(DCV, [mdl '/V_in'], 'v0', '127', 'Position', pos(60, 200, 40, 40));
add_block('ee_lib/Passive/Inductor', [mdl '/L1'], 'Position', pos(200, 110, 50, 20), 'l', '330e-6', 'r', '0.2');
add_block(IM, [mdl '/I_L'], 'Position', pos(330, 100, 40, 40));
add_block('fl_lib/Electrical/Electrical Elements/Ideal Transformer', [mdl '/Aux'], 'n', '10', 'Position', pos(200, 20, 50, 50));
add_block('ee_lib/Passive/Resistor', [mdl '/R_aux'], 'Orientation', 'down', 'Position', pos(460, 20, 20, 40), 'R', '10e3');
add_block(VM, [mdl '/V_aux'], 'Position', pos(530, 15, 40, 50));
add_block(MOS, [mdl '/Q1'], 'Position', pos(460, 200, 40, 50), 'Rds', '0.3', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_oss'], 'Orientation', 'down', 'Position', pos(560, 205, 20, 40), 'c', '150e-12', 'r', '1');
add_block(VM, [mdl '/V_drain'], 'Position', pos(640, 200, 40, 50));
add_block(DIO, [mdl '/D5'], 'Position', pos(760, 112, 30, 30), 'Vf', '1', 'Ron', '0.1');
add_block(DCV, [mdl '/V_bus'], 'v0', '400', 'Position', pos(860, 200, 40, 40));
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], 'Position', pos(560, 330, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(640, 335, 60, 30));
add_block(P2S, [mdl '/PS_aux'], 'Unit', 'V', 'Position', pos(620, 60, 30, 20));
add_block(P2S, [mdl '/PS_vd'], 'Unit', 'V', 'Position', pos(730, 270, 30, 20));
add_block(P2S, [mdl '/PS_iL'], 'Unit', 'A', 'Position', pos(400, 60, 30, 20));
add_block(S2P, [mdl '/S2PS_q'], 'Position', pos(400, 215, 20, 20));
add_block(FR, [mdl '/At_q'], 'GotoTag', 'q', 'Position', pos(320, 213, 50, 24));
wire('V_in/LConn 1', 'L1/LConn 1');      wire('V_in/LConn 1', 'Aux/LConn 1');  wire('L1/RConn 1', 'I_L/LConn 1');  wire('L1/RConn 1', 'Aux/LConn 2');
wire('I_L/RConn 2', 'Q1/RConn 1');       wire('Q1/RConn 1', 'C_oss/LConn 1');  wire('C_oss/LConn 1', 'V_drain/LConn 1');  wire('C_oss/LConn 1', 'D5/LConn 1');
wire('D5/RConn 1', 'V_bus/LConn 1');     wire('V_in/RConn 1', 'Q1/RConn 2');   wire('Q1/RConn 2', 'C_oss/RConn 1');
wire('C_oss/RConn 1', 'V_drain/RConn 2');  wire('V_drain/RConn 2', 'V_bus/RConn 1');  wire('C_oss/RConn 1', 'GND/LConn 1');  wire('C_oss/RConn 1', 'Solver/RConn 1');
wire('Aux/RConn 2', 'R_aux/LConn 1');    wire('R_aux/LConn 1', 'V_aux/LConn 1');  wire('Aux/RConn 1', 'R_aux/RConn 1');  wire('R_aux/RConn 1', 'V_aux/RConn 2');
wire('R_aux/RConn 1', 'C_oss/RConn 1');  wire('S2PS_q/RConn 1', 'Q1/LConn 1');  wire('At_q/1', 'S2PS_q/1');
wire('V_aux/RConn 1', 'PS_aux/LConn 1');  wire('V_drain/RConn 1', 'PS_vd/LConn 1');  wire('I_L/RConn 1', 'PS_iL/LConn 1');
by = 440;  TD = 'simulink/Continuous/Transport Delay';
add_block(K,  [mdl '/up'], 'Value', '1e6', 'Position', pos(40, by - 40, 50, 30));
add_block(FR, [mdl '/Q_now'], 'GotoTag', 'q', 'Position', pos(40, by + 13, 50, 24));
add_block(K,  [mdl '/down'], 'Value', '-1e9', 'Position', pos(40, by + 60, 50, 30));
add_block(SWI, [mdl '/Charge'], 'Criteria', 'u2 >= Threshold', 'Threshold', '7.5', 'Position', pos(130, by - 5, 40, 60));
add_block(IN, [mdl '/Timer'], 'LimitOutput', 'on', 'UpperSaturationLimit', '100', 'LowerSaturationLimit', '0', 'Position', pos(210, by + 10, 30, 30));
add_block(K,  [mdl '/t_on'], 'Value', '4', 'Position', pos(210, by + 60, 40, 30));
add_block(A,  [mdl '/t_left'], 'Inputs', '+-', 'Position', pos(300, by + 5, 20, 90));
add_block(RL, [mdl '/Time_up'], 'OnSwitchValue', '0', 'OffSwitchValue', '-0.1', 'OnOutputValue', '3', 'OffOutputValue', '0', 'Position', pos(360, by + 35, 40, 30));
add_block(FR, [mdl '/In_aux'], 'GotoTag', 'aux', 'Position', pos(40, by + 148, 50, 24));
add_block(RL, [mdl '/Armed'], 'OnSwitchValue', '1.5', 'OffSwitchValue', '0', 'OnOutputValue', '1', 'OffOutputValue', '0', 'Position', pos(120, by + 145, 40, 30));
add_block(TD, [mdl '/Before'], 'DelayTime', '0.1e-6', 'Position', pos(200, by + 185, 40, 30));
add_block(A,  [mdl '/Fell'], 'Inputs', '-+', 'Position', pos(280, by + 145, 20, 70));
add_block(TD, [mdl '/Wait'], 'DelayTime', '1e-9', 'Position', pos(340, by + 165, 40, 30));
add_block('simulink/Sources/Step', [mdl '/Kick'], 'Time', '1e-7', 'Before', '1', 'After', '0', 'SampleTime', '0', 'Position', pos(340, by + 230, 40, 30));
add_block(A,  [mdl '/set_reset'], 'Inputs', '-++', 'Position', pos(460, by + 40, 20, 220));
add_block(RL, [mdl '/Latch'], 'OnSwitchValue', '0.5', 'OffSwitchValue', '-1.5', 'OnOutputValue', '15', 'OffOutputValue', '0', 'Position', pos(520, by + 135, 40, 30));
add_block(GO, [mdl '/To_q'], 'GotoTag', 'q', 'Position', pos(600, by + 138, 50, 24));
add_block(GO, [mdl '/To_aux'], 'GotoTag', 'aux', 'Position', pos(690, 58, 50, 24));
add_block(SC, [mdl '/Scope'], 'Position', pos(900, 440, 50, 150));
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');  cfg.NumInputPorts = '3';  cfg.LayoutDimensions = [3 1];
conn = {'up/1','Charge/1';  'Q_now/1','Charge/2';  'down/1','Charge/3';  'Charge/1','Timer/1';  'Timer/1','t_left/1';  't_on/1','t_left/2';  't_left/1','Time_up/1'; ...
        'PS_aux/1','To_aux/1';  'In_aux/1','Armed/1';  'Armed/1','Fell/1';  'Armed/1','Before/1';  'Before/1','Fell/2';  'Fell/1','Wait/1'; ...
        'Time_up/1','set_reset/1';  'Wait/1','set_reset/2';  'Kick/1','set_reset/3';  'set_reset/1','Latch/1';  'Latch/1','To_q/1'; ...
        'PS_vd/1','Scope/1';  'PS_iL/1','Scope/2';  'PS_aux/1','Scope/3'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
ph = @(b, k) getfield(get_param([mdl '/' b], 'PortHandles'), 'Outport', {k});                      %#ok<GFLD>
logs = @(b, n) set_param(ph(b, 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', n);
logs('PS_vd', 'vd');  logs('PS_iL', 'iL');  logs('PS_aux', 'aux');  logs('Latch', 'q');
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '1e-4', 'MaxStep', '1e-8', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
vb = [127 200 325];  wb = [0.001 0.35 1.05];  td = zeros(9, 5);
for k = 1:9
    U = vb(ceil(k/3));  w = wb(mod(k - 1, 3) + 1);
    set_param([mdl '/V_in'], 'v0', num2str(U));  set_param([mdl '/Wait'], 'DelayTime', [num2str(w) 'e-6']);
    r = g3_bench(sim(mdl));  g3.bench{k} = r;  td(k, :) = [U, round(w, 2), round(r.vd_on), round(0.5*150e-12*max(r.vd_on, 0)^2*1e6, 1), round(r.f)];
end
disp(array2table(td, 'VariableNames', {'V_in', 'Wait_us', 'V_drain_at_start', 'Energy_uJ', 'f_kHz'}));
set_param([mdl '/V_in'], 'v0', '127');  set_param([mdl '/Wait'], 'DelayTime', '1e-9');      % back to the first run
