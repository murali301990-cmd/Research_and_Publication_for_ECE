%% PFC guide 2, the classic boost PFC: the tested steps behind the PDF guide
% The guide PFC_G2_Boost_CCM_HandsOn_RevA.pdf builds this model with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (tested in R2026b).

%% Step 0: predict the result with hand formulas
P = 300;  Vo = 400;  fs = 100e3;  fl = 50;  L = 600e-6;  C = 270e-6;  Vac = [90 230 264];
Ipk = sqrt(2)*P./(0.95*Vac);  vpk = sqrt(2)*Vac;  D = 1 - vpk/Vo;  dI = vpk.*D/(L*fs);
disp(array2table([Vac; round(P./(0.95*Vac), 2); round(Ipk, 2); round(D, 3); round(dI, 2); round(Ipk + dI/2, 2)].', ...
    'VariableNames', {'V_ac', 'I_rms_A', 'I_peak_A', 'Duty', 'Ripple_A', 'Choke_peak_A'}));
fprintf('Bus ripple %.1f V, hold-up to 320 V %.1f ms\n', P/(2*pi*fl*C*Vo), C*(Vo^2 - 320^2)/(2*P)*1e3);
fprintf('Current loop Kp %.4f 1/A, Ki %.0f 1/(A s). Voltage loop Kp %.3f, Ki %.2f\n', 2*pi*8e3*L/Vo, 2*pi*8e3*L/Vo*2*pi*1e3, 2*pi*10*C*Vo/100, 2*pi*10*C*Vo/100*2*pi*2.5);

%% Step 1: make a new, empty model
mdl = 'boost_handson';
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
add_block('ee_lib/Passive/Inductor', [mdl '/L1'], 'Position', pos(520, 70, 50, 20), 'l', '600e-6', 'r', '0.18');
add_block(IM, [mdl '/I_L'], 'Position', pos(610, 60, 40, 40));
add_block(MOS, [mdl '/Q1'], 'Position', pos(740, 200, 40, 50), 'Rds', '0.15', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add_block(DIO, [mdl '/D5'], 'Position', pos(810, 72, 30, 30), 'Vf', '1', 'Ron', '0.1');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_bus'], 'Orientation', 'down', 'Position', pos(900, 200, 20, 40), ...
    'c', '270e-6', 'r', '0.2', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '310');
add_block('ee_lib/Passive/Constant Power Load', [mdl '/Load'], 'Orientation', 'down', 'Position', pos(980, 200, 20, 40), 'consumed_power', '300');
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
nm = {'p', 'i_sq', 'x_sin', 'x_cos'};
for k = 1:4, add_block(X, [mdl '/' nm{k}], 'Position', pos(mx + 500, 70 + 90*(k - 1), 30, 40)); end
add_block(MX, [mdl '/all'], 'Inputs', '4', 'Position', pos(mx + 580, 70, 6, 310));
add_block(DI, [mdl '/Sum_up'], 'SampleTime', '1e-5', 'Position', pos(mx + 610, 205, 40, 40));
add_block('simulink/Discrete/Delay', [mdl '/Cycle_ago'], 'DelayLength', '2000', 'Position', pos(mx + 680, 265, 40, 34));
add_block(A,  [mdl '/One_cycle'], 'Inputs', '+-', 'Position', pos(mx + 745, 205, 20, 90));
add_block(G,  [mdl '/by_T'], 'Gain', '50', 'Position', pos(mx + 790, 235, 40, 30));
add_block(DX, [mdl '/split'], 'Outputs', '[1 1 40 40]', 'Position', pos(mx + 860, 80, 6, 330));
rx = mx + 930;
add_block(SQ, [mdl '/I_rms'], 'Position', pos(rx, 150, 30, 30));
add_block(G,  [mdl '/S'], 'Gain', '230', 'Position', pos(rx + 70, 110, 50, 30));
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
        'v_and_i/2','i_sq/1';  'v_and_i/2','i_sq/2';  'v_and_i/2','x_sin/1';  'sin_n/1','x_sin/2';  'v_and_i/2','x_cos/1';  'cos_n/1','x_cos/2'; ...
        'p/1','all/1';  'i_sq/1','all/2';  'x_sin/1','all/3';  'x_cos/1','all/4';  'all/1','Sum_up/1'; ...
        'Sum_up/1','One_cycle/1';  'Sum_up/1','Cycle_ago/1';  'Cycle_ago/1','One_cycle/2';  'One_cycle/1','by_T/1';  'by_T/1','split/1'; ...
        'split/1','Show_P/1';  'split/1','PF/1';  'split/2','I_rms/1';  'I_rms/1','Show_I/1';  'I_rms/1','S/1';  'S/1','PF/2';  'PF/1','Show_PF/1'; ...
        'split/3','a_sq/1';  'split/3','a_sq/2';  'split/4','b_sq/1';  'split/4','b_sq/2';  'a_sq/1','In_sq/1';  'b_sq/1','In_sq/2'; ...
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

%% Step 4: first run with the transistor off: a plain rectifier
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '0.06', 'MaxStep', '2e-7', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
g2 = struct();
set_param(mdl, 'MaxStep', '2e-6');
out = sim(mdl);  say(out);  g2.plain = g2_numbers(out);  bus(g2.plain);
set_param(mdl, 'MaxStep', '2e-7');

%% Step 5: current loop and PWM, with a fixed current command
cy = 560;
add_block(FR, [mdl '/In_v'], 'GotoTag', 'v', 'Position', pos(40, cy + 38, 50, 24));
add_block('simulink/Math Operations/Abs', [mdl '/v_abs'], 'Position', pos(120, cy + 35, 30, 30));
add_block(K,  [mdl '/g_fixed'], 'Value', '0.0057', 'Position', pos(200, cy - 40, 60, 30));
add_block(X,  [mdl '/i_want'], 'Position', pos(300, cy - 10, 30, 50));
add_block(SAT, [mdl '/I_limit'], 'UpperLimit', '7', 'LowerLimit', '0', 'Position', pos(370, cy, 30, 30));
add_block(FR, [mdl '/In_iL'], 'GotoTag', 'iL', 'Position', pos(200, cy + 118, 50, 24));
add_block('simulink/Continuous/Transfer Fcn', [mdl '/Sense'], 'Numerator', '[1]', 'Denominator', '[2e-7 1]', 'Position', pos(290, cy + 110, 80, 40));
add_block(A,  [mdl '/i_error'], 'Inputs', '+-', 'Position', pos(450, cy, 20, 60));
add_block(G,  [mdl '/Kp_i'], 'Gain', '0.0754', 'Position', pos(520, cy - 15, 60, 30));
add_block(G,  [mdl '/Ki_i'], 'Gain', '474', 'Position', pos(520, cy + 45, 50, 30));
add_block(IN, [mdl '/Int_i'], 'LimitOutput', 'on', 'UpperSaturationLimit', '0.2', 'LowerSaturationLimit', '-0.2', 'Position', pos(600, cy + 45, 30, 30));
add_block(K,  [mdl '/one'], 'Value', '1', 'Position', pos(600, cy + 105, 30, 30));
add_block(G,  [mdl '/v_by_Vo'], 'Gain', '1/400', 'Position', pos(520, cy + 170, 60, 30));
add_block(A,  [mdl '/d'], 'Inputs', '+++-', 'Position', pos(690, cy, 20, 130));
add_block(SAT, [mdl '/d_limit'], 'UpperLimit', '0.99', 'LowerLimit', '0', 'Position', pos(740, cy + 50, 30, 30));
add_block(['simulink/Sources/Repeating' NL 'Sequence'], [mdl '/Saw'], 'rep_seq_t', '[0 1e-5]', 'rep_seq_y', '[0 1]', 'Position', pos(735, cy + 120, 40, 30));
add_block(A,  [mdl '/compare'], 'Inputs', '+-', 'Position', pos(820, cy + 55, 20, 80));
add_block(RL, [mdl '/PWM'], 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '15', 'OffOutputValue', '0', 'Position', pos(870, cy + 80, 40, 30));
add_block(GO, [mdl '/To_q'], 'GotoTag', 'q', 'Position', pos(950, cy + 83, 50, 24));
add_block(FR, [mdl '/At_q'], 'GotoTag', 'q', 'Position', pos(600, 213, 50, 24));
conn = {'In_v/1','v_abs/1';  'g_fixed/1','i_want/1';  'v_abs/1','i_want/2';  'i_want/1','I_limit/1';  'I_limit/1','i_error/1'; ...
        'In_iL/1','Sense/1';  'Sense/1','i_error/2';  'i_error/1','Kp_i/1';  'i_error/1','Ki_i/1';  'Ki_i/1','Int_i/1'; ...
        'Kp_i/1','d/1';  'Int_i/1','d/2';  'one/1','d/3';  'v_abs/1','v_by_Vo/1';  'v_by_Vo/1','d/4';  'd/1','d_limit/1'; ...
        'd_limit/1','compare/1';  'Saw/1','compare/2';  'compare/1','PWM/1';  'PWM/1','To_q/1';  'At_q/1','S2PS_q/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('I_limit', 'iref');
set_param([mdl '/C_bus'], 'vc', '400');
out = sim(mdl);  say(out);  g2.fixed = g2_numbers(out, [0.0448 0.0452]);  bus(g2.fixed);

%% Step 6: voltage loop, multiplier and feed-forward
vy = 860;  fy = 1040;
delete_line(mdl, 'g_fixed/1', 'i_want/1');  delete_block([mdl '/g_fixed']);
add_block(FR, [mdl '/In_vo'], 'GotoTag', 'vo', 'Position', pos(40, vy + 58, 50, 24));
add_block(K,  [mdl '/V_set'], 'Value', '400', 'Position', pos(45, vy - 5, 40, 30));
add_block(A,  [mdl '/vo_error'], 'Inputs', '+-', 'Position', pos(130, vy - 10, 20, 100));
add_block(G,  [mdl '/Kp_v'], 'Gain', '0.068', 'Position', pos(200, vy - 5, 50, 30));
add_block(G,  [mdl '/Ki_v'], 'Gain', '1.07', 'Position', pos(200, vy + 60, 50, 30));
add_block(IN, [mdl '/Int_v'], 'InitialCondition', '3.05', 'LimitOutput', 'on', 'UpperSaturationLimit', '4', 'LowerSaturationLimit', '0', 'Position', pos(280, vy + 60, 30, 30));
add_block(A,  [mdl '/v_pi'], 'Inputs', '++', 'Position', pos(350, vy, 20, 80));
add_block(A,  [mdl '/pole_in'], 'Inputs', '+-', 'Position', pos(410, vy + 15, 20, 60));
add_block(G,  [mdl '/pole_w'], 'Gain', '2*pi*40', 'Position', pos(460, vy + 30, 60, 30));
add_block(IN, [mdl '/pole'], 'InitialCondition', '3.05', 'Position', pos(550, vy + 30, 30, 30));
add_block(SAT, [mdl '/V_ea'], 'UpperLimit', '4', 'LowerLimit', '0', 'Position', pos(630, vy + 30, 30, 30));
add_block(G,  [mdl '/K_m'], 'Gain', '100', 'Position', pos(700, vy + 30, 50, 30));
add_block(X,  [mdl '/g'], 'Inputs', '*//', 'Position', pos(810, vy + 20, 30, 90));
add_block(GO, [mdl '/To_g'], 'GotoTag', 'g', 'Position', pos(890, vy + 53, 50, 24));
add_block(FR, [mdl '/In_g'], 'GotoTag', 'g', 'Position', pos(200, cy - 9, 50, 24));
add_block(FR, [mdl '/In_v2'], 'GotoTag', 'v', 'Position', pos(40, fy + 18, 50, 24));
add_block('simulink/Math Operations/Abs', [mdl '/v_abs2'], 'Position', pos(120, fy + 15, 30, 30));
for k = 1:2
    n = num2str(k);  x = 220*(k - 1);
    add_block(A,  [mdl '/ff' n '_in'], 'Inputs', '+-', 'Position', pos(200 + x, fy + 15, 20, 60));
    add_block(G,  [mdl '/ff' n '_w'], 'Gain', '2*pi*15', 'Position', pos(250 + x, fy + 30, 60, 30));
    add_block(IN, [mdl '/ff' n], 'InitialCondition', '0.9*230', 'Position', pos(340 + x, fy + 30, 30, 30));
end
add_block(G,  [mdl '/V_rms'], 'Gain', '1.11', 'Position', pos(650, fy + 30, 50, 30));
conn = {'V_set/1','vo_error/1';  'In_vo/1','vo_error/2';  'vo_error/1','Kp_v/1';  'vo_error/1','Ki_v/1';  'Ki_v/1','Int_v/1'; ...
        'Kp_v/1','v_pi/1';  'Int_v/1','v_pi/2';  'v_pi/1','pole_in/1';  'pole/1','pole_in/2';  'pole_in/1','pole_w/1';  'pole_w/1','pole/1'; ...
        'pole/1','V_ea/1';  'V_ea/1','K_m/1';  'K_m/1','g/1';  'g/1','To_g/1';  'In_g/1','i_want/1'; ...
        'In_v2/1','v_abs2/1';  'v_abs2/1','ff1_in/1';  'ff1/1','ff1_in/2';  'ff1_in/1','ff1_w/1';  'ff1_w/1','ff1/1'; ...
        'ff1/1','ff2_in/1';  'ff2/1','ff2_in/2';  'ff2_in/1','ff2_w/1';  'ff2_w/1','ff2/1';  'ff2/1','V_rms/1';  'V_rms/1','g/2';  'V_rms/1','g/3'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('V_ea', 'vea');  logs('V_rms', 'vff');
out = sim(mdl);  say(out);  g2.both = g2_numbers(out, [0.0448 0.0452]);  bus(g2.both);
fprintf('Error voltage V_ea %.2f V on average. Bus ripple %.1f V. Highest harmonic share: n = %d\n', mean(g2.both.vea), g2.both.vmax - g2.both.vmin, g2.both.nworst);

%% Step 7: experiments: line voltage, load, and what each feed-forward does
line_v = @(U) cellfun(@(b, p, v) set_param([mdl '/' b], p, v), {'Mains', 'ff1', 'ff2', 'S'}, {'Amplitude', 'InitialCondition', 'InitialCondition', 'Gain'}, ...
    {sprintf('%d*sqrt(2)', U), sprintf('0.9*%d', U), sprintf('0.9*%d', U), num2str(U)});
start  = @(x) cellfun(@(b) set_param([mdl '/' b], 'InitialCondition', num2str(x)), {'Int_v', 'pole'});
vac = [90 230 264];  ta = zeros(3, 8);
for k = 1:3
    if vac(k) == 230, out_ = out;  r = g2.both;
    else, line_v(vac(k));  out_ = sim(mdl);  r = g2_numbers(out_, [0.0448 0.0452]); end
    g2.line{k} = r;  ta(k, :) = [vac(k), line_(out_), round(r.iLmax, 2)];
end
line_v(230);
disp(array2table(ta, 'VariableNames', {'V_ac', 'P_in', 'I_rms', 'PF', 'THD', 'H3', 'Class_D', 'Peak_iL'}));
pl = [300 150 75];  tb = zeros(3, 7);
for k = 1:3
    if k > 1
        set_param([mdl '/Load'], 'consumed_power', num2str(pl(k)));  start(1.02*pl(k)/100);
        out_ = sim(mdl);  r = g2_numbers(out_);
    else, out_ = out;  r = g2.both; end
    g2.load{k} = r;  tb(k, :) = [pl(k), line_(out_)];
end
set_param([mdl '/Load'], 'consumed_power', '300');  start(3.05);
disp(array2table(tb, 'VariableNames', {'P_out', 'P_in', 'I_rms', 'PF', 'THD', 'H3', 'Class_D'}));
% a) no duty feed-forward
set_param([mdl '/one'], 'Value', '0');  set_param([mdl '/v_by_Vo'], 'Gain', '0');
set_param([mdl '/Int_i'], 'UpperSaturationLimit', '1', 'LowerSaturationLimit', '-1');
out_ = sim(mdl);  fprintf('No duty feed-forward: ');  say(out_);  g2.noduty = g2_numbers(out_);
set_param([mdl '/one'], 'Value', '1');  set_param([mdl '/v_by_Vo'], 'Gain', '1/400');
set_param([mdl '/Int_i'], 'UpperSaturationLimit', '0.2', 'LowerSaturationLimit', '-0.2');
% b) voltage loop three times as fast
set_param([mdl '/Kp_v'], 'Gain', '0.204');  set_param([mdl '/Ki_v'], 'Gain', '9.63');  set_param([mdl '/pole_w'], 'Gain', '2*pi*120');
out_ = sim(mdl);  fprintf('Voltage loop 3 times as fast: ');  say(out_);  g2.nervous = g2_numbers(out_);
set_param([mdl '/Kp_v'], 'Gain', '0.068');  set_param([mdl '/Ki_v'], 'Gain', '1.07');  set_param([mdl '/pole_w'], 'Gain', '2*pi*40');
% c) 90 V, but the line voltage feed-forward stays at 230 V
line_v(90);
for k = 1:2, set_param(sprintf('%s/ff%d_w', mdl, k), 'Gain', '0');  set_param(sprintf('%s/ff%d', mdl, k), 'InitialCondition', '0.9*230'); end
out_ = sim(mdl);  fprintf('90 V, feed-forward frozen: ');  say(out_);  g2.frozen = g2_numbers(out_);
fprintf('Bus at the end %.0f V\n', g2.frozen.vo(end));
for k = 1:2, set_param(sprintf('%s/ff%d_w', mdl, k), 'Gain', '2*pi*15'); end
line_v(230);

%% Step 8: the choke: half the inductance, then a real powder core
set_param([mdl '/L1'], 'l', '300e-6');
out_ = sim(mdl);  fprintf('300 uH: ');  say(out_);  g2.half = g2_numbers(out_, [0.0448 0.0452]);  bus(g2.half);
set_param([mdl '/L1'], 'l', '600e-6');
% Core 0077083A7, 110 turns. AL falls with the ampere-turns: AL = 81 nH*0.01/(0.01 + 2.142e-6*H^1.855), H in oersted.
N = 110;  le = 98.4e-3;  iw = 0:9;  AL = @(i) 81e-9*0.01./(0.01 + 2.142e-6*(N*i/le*4*pi*1e-3).^1.855);
Lw = N^2*AL(iw);  flux = round([0 cumsum((Lw(1:9) + Lw(2:10))/2)]/N*1e6, 1);      % flux in uWb, 1 A steps, trapezoids
disp(array2table([iw; round(N*iw/le*4*pi*1e-3, 1); round(AL(iw)*1e9, 1); round(Lw*1e6); flux].', 'VariableNames', {'i_A', 'H_Oe', 'AL_nH', 'L_uH', 'Flux_uWb'}));
g2.core = struct('i', iw, 'L', Lw);
lh = get_param([mdl '/L1'], 'LineHandles');  delete_line(lh.LConn);  delete_line(lh.RConn);  delete_block([mdl '/L1']);   % on a copy of the model
add_block('ee_lib/Passive/Nonlinear Inductor', [mdl '/L_real'], 'Position', pos(520, 60, 50, 40), 'parameterization_option', '3', 'Nw', '110', ...
    'current_data', mat2str(iw), 'magnetic_flux_data', [mat2str(flux) '*1e-6'], 'interpolation_option', '2');
add_line(mdl, 'D2/RConn 1', 'L_real/LConn 1', 'autorouting', 'smart');  add_line(mdl, 'L_real/RConn 1', 'I_L/LConn 1', 'autorouting', 'smart');
line_v(90);  out_ = sim(mdl);  fprintf('Real core, 90 V: ');  say(out_);  g2.real = g2_numbers(out_, [0.0448 0.0452]);  bus(g2.real);
line_v(230);  out_ = sim(mdl);  fprintf('Real core, 230 V: ');  say(out_);  g2.real230 = g2_numbers(out_, [0.0448 0.0452]);  bus(g2.real230);
lh = get_param([mdl '/L_real'], 'LineHandles');  delete_line(lh.LConn);  delete_line(lh.RConn);  delete_block([mdl '/L_real']);
add_block('ee_lib/Passive/Inductor', [mdl '/L1'], 'Position', pos(520, 70, 50, 20), 'l', '600e-6', 'r', '0.18');
add_line(mdl, 'D2/RConn 1', 'L1/LConn 1', 'autorouting', 'smart');  add_line(mdl, 'L1/RConn 1', 'I_L/LConn 1', 'autorouting', 'smart');

%% Step 9: the same converter as equations, and a mains dropout of 20 ms
%   i = g*|v|,  p_in = i*|v|,  C*dV/dt = (p_in - P)/V.  V_rms comes from the filter of Step 6.
ey = 1200;
add_block(K,  [mdl '/V_set_e'], 'Value', '400', 'Position', pos(45, ey - 5, 40, 30));
add_block(A,  [mdl '/error_e'], 'Inputs', '+-', 'Position', pos(130, ey - 10, 20, 100));
add_block(G,  [mdl '/Kp_e'], 'Gain', '0.068', 'Position', pos(200, ey - 5, 50, 30));
add_block(G,  [mdl '/Ki_e'], 'Gain', '1.07', 'Position', pos(200, ey + 60, 50, 30));
add_block(IN, [mdl '/Int_e'], 'InitialCondition', '3.05', 'LimitOutput', 'on', 'UpperSaturationLimit', '4', 'LowerSaturationLimit', '0', 'Position', pos(280, ey + 60, 30, 30));
add_block(A,  [mdl '/pi_e'], 'Inputs', '++', 'Position', pos(350, ey, 20, 80));
add_block(A,  [mdl '/pole_e_in'], 'Inputs', '+-', 'Position', pos(410, ey + 15, 20, 60));
add_block(G,  [mdl '/pole_e_w'], 'Gain', '2*pi*40', 'Position', pos(460, ey + 30, 60, 30));
add_block(IN, [mdl '/pole_e'], 'InitialCondition', '3.05', 'Position', pos(550, ey + 30, 30, 30));
add_block(SAT, [mdl '/V_ea_e'], 'UpperLimit', '4', 'LowerLimit', '0', 'Position', pos(630, ey + 30, 30, 30));
add_block(G,  [mdl '/K_m_e'], 'Gain', '100', 'Position', pos(700, ey + 30, 50, 30));
add_block(X,  [mdl '/g_e'], 'Inputs', '*//', 'Position', pos(810, ey + 20, 30, 90));
add_block(FR, [mdl '/In_v3'], 'GotoTag', 'v', 'Position', pos(680, ey + 158, 50, 24));
add_block('simulink/Math Operations/Abs', [mdl '/v_abs3'], 'Position', pos(810, ey + 155, 30, 30));
add_block(X,  [mdl '/i_e'], 'Position', pos(890, ey + 55, 30, 40));
add_block(SAT, [mdl '/I_limit_e'], 'UpperLimit', '7', 'LowerLimit', '0', 'Position', pos(950, ey + 60, 30, 30));
add_block(X,  [mdl '/p_e'], 'Position', pos(1020, ey + 65, 30, 40));
add_block(K,  [mdl '/P_load'], 'Value', '300', 'Position', pos(1010, ey + 150, 50, 30));
add_block(A,  [mdl '/p_C'], 'Inputs', '+-', 'Position', pos(1100, ey + 75, 20, 100));
add_block(X,  [mdl '/i_C'], 'Inputs', '*/', 'Position', pos(1160, ey + 105, 30, 60));
add_block(G,  [mdl '/by_C'], 'Gain', '1/270e-6', 'Position', pos(1220, ey + 120, 60, 30));
add_block(IN, [mdl '/V_o_e'], 'InitialCondition', '400', 'Position', pos(1320, ey + 120, 30, 30));
add_block(SC, [mdl '/Scope_eq'], 'Position', pos(1400, ey + 115, 40, 40));
conn = {'V_set_e/1','error_e/1';  'V_o_e/1','error_e/2';  'error_e/1','Kp_e/1';  'error_e/1','Ki_e/1';  'Ki_e/1','Int_e/1'; ...
        'Kp_e/1','pi_e/1';  'Int_e/1','pi_e/2';  'pi_e/1','pole_e_in/1';  'pole_e/1','pole_e_in/2';  'pole_e_in/1','pole_e_w/1';  'pole_e_w/1','pole_e/1'; ...
        'pole_e/1','V_ea_e/1';  'V_ea_e/1','K_m_e/1';  'K_m_e/1','g_e/1';  'V_rms/1','g_e/2';  'V_rms/1','g_e/3'; ...
        'In_v3/1','v_abs3/1';  'g_e/1','i_e/1';  'v_abs3/1','i_e/2';  'i_e/1','I_limit_e/1';  'I_limit_e/1','p_e/1';  'v_abs3/1','p_e/2'; ...
        'p_e/1','p_C/1';  'P_load/1','p_C/2';  'p_C/1','i_C/1';  'V_o_e/1','i_C/2';  'i_C/1','by_C/1';  'by_C/1','V_o_e/1';  'V_o_e/1','Scope_eq/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('V_o_e', 've');  logs('I_limit_e', 'ie');
% two steps switch the mains off at 20 ms and on again at 40 ms
delete_line(mdl, 'Mains/1', 'S2PS_v/1');  delete_line(mdl, 'Mains/1', 'To_v/1');
set_param([mdl '/Mains'], 'Position', pos(280, 187, 40, 34));
ST = 'simulink/Sources/Step';
add_block(ST, [mdl '/Off'], 'Time', '1', 'Before', '1', 'After', '0', 'SampleTime', '0', 'Position', pos(40, 335, 30, 30));
add_block(ST, [mdl '/On'],  'Time', '1', 'Before', '0', 'After', '1', 'SampleTime', '0', 'Position', pos(40, 395, 30, 30));
add_block(A,  [mdl '/Mains_ok'], 'Inputs', '++', 'Position', pos(110, 340, 20, 80));
add_block(X,  [mdl '/v_line'], 'Orientation', 'left', 'Position', pos(210, 195, 30, 40));
wire('Off/1', 'Mains_ok/1');  wire('On/1', 'Mains_ok/2');  wire('Mains/1', 'v_line/1');  wire('Mains_ok/1', 'v_line/2');
wire('v_line/1', 'S2PS_v/1');  wire('v_line/1', 'To_v/1');
set_param(ph('Mains', 1), 'DataLogging', 'off');  logs('v_line', 'v');
out_ = sim(mdl);  r = g2_numbers(out_);  g2.eq = r;
fprintf('Bus, Simscape %.1f to %.1f V, equations %.1f to %.1f V. Line current %.3f and %.3f A RMS\n', min(r.vo), max(r.vo), min(r.ve), max(r.ve), r.I, sqrt(mean(r.ie.^2)));
set_param([mdl '/Off'], 'Time', '0.02');  set_param([mdl '/On'], 'Time', '0.04');  set_param(mdl, 'StopTime', '0.1');
out_ = sim(mdl);  r = g2_numbers(out_);  g2.drop = r;
fprintf('20 ms without mains: bus Simscape %.0f to %.0f V, equations %.0f to %.0f V, highest choke current %.1f A\n', r.vomin, r.vomax, min(r.all_ve), max(r.all_ve), r.iLtop);
% over-voltage protection
add_block(FR, [mdl '/In_vo2'], 'GotoTag', 'vo', 'Position', pos(530, vy + 138, 50, 24));
add_block('simulink/Continuous/Transfer Fcn', [mdl '/Sense_v'], 'Numerator', '[1]', 'Denominator', '[1e-5 1]', 'Position', pos(620, vy + 130, 80, 40));
add_block(RL, [mdl '/OVP'], 'OnSwitchValue', '430', 'OffSwitchValue', '410', 'OnOutputValue', '0', 'OffOutputValue', '1', 'Position', pos(730, vy + 135, 40, 30));
add_block(RL, [mdl '/OVP_e'], 'OnSwitchValue', '430', 'OffSwitchValue', '410', 'OnOutputValue', '0', 'OffOutputValue', '1', 'Position', pos(560, ey + 185, 40, 30));
set_param([mdl '/g'], 'Inputs', '*//*');  set_param([mdl '/g_e'], 'Inputs', '*//*');
wire('In_vo2/1', 'Sense_v/1');  wire('Sense_v/1', 'OVP/1');  wire('OVP/1', 'g/4');  wire('V_o_e/1', 'OVP_e/1');  wire('OVP_e/1', 'g_e/4');
out_ = sim(mdl);  r = g2_numbers(out_);  g2.ovp = r;
fprintf('With over-voltage protection: bus Simscape %.0f to %.0f V, equations %.0f to %.0f V\n', r.vomin, r.vomax, min(r.all_ve), max(r.all_ve));
set_param([mdl '/Off'], 'Time', '1');  set_param([mdl '/On'], 'Time', '1');  set_param(mdl, 'StopTime', '0.06');

%% Step 10: peak current mode control
py = cy + 200;
add_block(G,  [mdl '/Slope'], 'Gain', '0', 'Position', pos(735, py, 50, 30));
add_block(A,  [mdl '/peak'], 'Inputs', '++-', 'Position', pos(860, py - 5, 20, 90));
add_block(RL, [mdl '/Trip'], 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '2', 'OffOutputValue', '0', 'Position', pos(910, py + 25, 40, 30));
add_block('simulink/Sources/Pulse Generator', [mdl '/Clock'], 'Period', '1e-5', 'PulseWidth', '2', 'Position', pos(910, py - 40, 40, 30));
add_block(A,  [mdl '/set_reset'], 'Inputs', '+-', 'Position', pos(990, py - 35, 20, 80));
add_block(RL, [mdl '/Latch'], 'OnSwitchValue', '0.5', 'OffSwitchValue', '-0.5', 'OnOutputValue', '15', 'OffOutputValue', '0', 'Position', pos(1050, py - 10, 40, 30));
delete_line(mdl, 'PWM/1', 'To_q/1');
set_param([mdl '/To_q'], 'Position', pos(1220, cy + 83, 50, 24));
add_block('simulink/Signal Routing/Manual Switch', [mdl '/Mode'], 'Position', pos(1130, cy + 75, 40, 40));
conn = {'Saw/1','Slope/1';  'Slope/1','peak/1';  'Sense/1','peak/2';  'I_limit/1','peak/3';  'peak/1','Trip/1';  'Clock/1','set_reset/1'; ...
        'Trip/1','set_reset/2';  'set_reset/1','Latch/1';  'PWM/1','Mode/1';  'Latch/1','Mode/2';  'Mode/1','To_q/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
set_param([mdl '/Mode'], 'sw', '0');                                   % by mouse: double-click it
set_param([mdl '/V_ea'], 'UpperLimit', '9');  set_param([mdl '/Int_v'], 'UpperSaturationLimit', '9');  set_param([mdl '/I_limit'], 'UpperLimit', '12');
pk = [90 0 4.5; 90 3.33 6.1; 230 0 4.3; 230 3.33 6.1];  td = zeros(4, 8);
for k = 1:4
    line_v(pk(k, 1));  set_param([mdl '/Slope'], 'Gain', num2str(pk(k, 2)));  start(pk(k, 3));
    out_ = sim(mdl);  r = g2_numbers(out_, [0.0448 0.0452]);  g2.peak{k} = r;
    x = line_(out_);  td(k, :) = [pk(k, 1:2), x(1:6)];
end
disp(array2table(td, 'VariableNames', {'V_ac', 'Slope_A', 'P_in', 'I_rms', 'PF', 'THD', 'H3', 'Class_D'}));
set_param([mdl '/V_ea'], 'UpperLimit', '4');  set_param([mdl '/Int_v'], 'UpperSaturationLimit', '4');  set_param([mdl '/I_limit'], 'UpperLimit', '7');
line_v(230);  start(3.05);

%% Step 11: your own block with a mask, and a 4-channel Scope
set_param([mdl '/Mode'], 'sw', '1');                                   % back to average current mode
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
m.addParameter('Type', 'edit', 'Name', 'L_uH', 'Prompt', 'Choke [uH]', 'Value', '600');
m.addParameter('Type', 'edit', 'Name', 'R_on_mOhm', 'Prompt', 'Transistor on-resistance [mOhm]', 'Value', '150');
set_param([stage '/L1'], 'l', 'L_uH*1e-6');  set_param([stage '/Q1'], 'Rds', 'R_on_mOhm*1e-3');
add_block(SC, [mdl '/Scope'], 'Position', pos(1540, 480, 50, 200));
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');  cfg.NumInputPorts = '4';  cfg.LayoutDimensions = [4 1];
ch = {'v', 'i', 'iL', 'vo'};
for k = 1:4
    add_block(FR, sprintf('%s/CH%d', mdl, k), 'GotoTag', ch{k}, 'Position', pos(1400, 445 + 50*k, 50, 24));
    wire(sprintf('CH%d/1', k), sprintf('Scope/%d', k));
end
out_ = sim(mdl);  fprintf('Mask, 600 uH: ');  say(out_);  bus(g2_numbers(out_));
set_param(stage, 'L_uH', '900');  out_ = sim(mdl);  fprintf('Mask, 900 uH: ');  say(out_);  bus(g2_numbers(out_));
set_param(stage, 'L_uH', '600');
