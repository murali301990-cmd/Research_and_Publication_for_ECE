%% PFC guide 6, buck, buck-boost and single-stage PFC: the tested steps behind the PDF guide
% The guide PFC_G6_Buck_SingleStage_HandsOn_RevA.pdf builds these models with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (tested in R2026b).

%% Step 0: predict the result with hand formulas
% Discontinuous conduction, fixed on-time. Mean line current: buck D^2 Ts (|v| - Vo)/(2 L), buck-boost and flyback D^2 Ts |v|/(2 L)
Pin = 66;  Vo = 48;  Ts = 1e-5;  L = 33e-6;  Lp = 80e-6;  n = 2;  Vac = [90 230 264];  Vp = sqrt(2)*Vac;
m = Vo./Vp;  a = asin(m);  b1 = (pi - 2*a - sin(2*a))/pi;  rm = sqrt(((pi - 2*a).*(1/2 + m.^2) - 1.5*sin(2*a))/pi);
PF = b1/sqrt(2)./rm;  Dk = sqrt(4*L*Pin./(Vp.^2*Ts.*b1));  Db = sqrt(4*L*Pin./(Vp.^2*Ts));  Df = sqrt(4*Lp*Pin./(Vp.^2*Ts));
disp(array2table(round([Vac; Dk; (Vp - Vo).*Dk*Ts/L; PF; 100*sqrt(1./PF.^2 - 1); Db; Vp.*Db*Ts/L; Df; Vp.*Df*Ts/Lp; Df.*(1 + Vp/(n*Vo))].', 3), 'VariableNames', ...
    {'V_ac', 'D_buck', 'Ipk_buck', 'PF_buck', 'THD_buck', 'D_buckboost', 'Ipk_buckboost', 'D_flyback', 'Ipk_flyback', 'On_plus_fall_flyback'}));
fprintf('Output ripple %.2f V peak to peak with 2200 uF\n', 60/(2*pi*50*2200e-6*Vo));

%% Step 1: make a new, empty model
mdl = 'lamp_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('fl_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: circuit 1, the bridge and the buck stage
MOS = find_system(['ee_lib/Semiconductors &' NL 'Converters'], 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^MOSFET\s*\(Ideal');  MOS = MOS{1};
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];  IM = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
VM  = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];  REF = ['ee_lib/Connectors &' NL 'References/Electrical Reference'];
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
add_block(MOS, [mdl '/Q1'], 'Position', pos(690, 100, 40, 50), 'Rds', '0.15', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add_block(FR, [mdl '/At_q'], 'GotoTag', 'q', 'Position', pos(560, 113, 50, 24));
add_block(S2P, [mdl '/S2PS_q'], 'Position', pos(640, 115, 20, 20));
add_block(DIO, [mdl '/D5'], 'Orientation', 'up', 'Position', pos(705, 240, 30, 30), 'Vf', '0.6', 'Ron', '0.03');
add_block('ee_lib/Passive/Inductor', [mdl '/L1'], 'Position', pos(790, 185, 50, 20), 'l', '33e-6', 'r', '0.03');
add_block(IM, [mdl '/I_L'], 'Position', pos(880, 175, 40, 40));
add_block(IM, [mdl '/I_bus'], 'Position', pos(1010, 175, 40, 40));
add_block('ee_lib/Passive/Capacitor', [mdl '/C_out'], 'Orientation', 'down', 'Position', pos(1100, 245, 20, 40), ...
    'c', '2200e-6', 'r', '0.02', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '48');
add_block('ee_lib/Passive/Resistor', [mdl '/Lamp'], 'Orientation', 'down', 'Position', pos(1180, 240, 20, 40), 'R', '38.4');
add_block(VM, [mdl '/V_out'], 'Position', pos(1260, 235, 40, 50));
add_block(VM, [mdl '/V_Q'], 'Position', pos(580, 210, 40, 50));
add_block(REF, [mdl '/Earth'], 'Position', pos(495, 470, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(560, 475, 60, 30));
cv = {'PS_i', 'A', 230, 10, 'i'; 'PS_iL', 'A', 950, 60, 'iL'; 'PS_ib', 'A', 1090, 120, 'ib'; 'PS_vo', 'V', 1330, 330, 'vo'; 'PS_vq', 'V', 780, 330, 'vq'};
for k = 1:5
    add_block(P2S, [mdl '/' cv{k,1}], 'Unit', cv{k,2}, 'Position', pos(cv{k,3}, cv{k,4}, 30, 20));
    add_block(GO, [mdl '/To_' cv{k,5}], 'GotoTag', cv{k,5}, 'Position', pos(cv{k,3} + 60, cv{k,4} - 2, 50, 24));
end
add_block(GO, [mdl '/To_v'], 'GotoTag', 'v', 'Orientation', 'left', 'Position', pos(200, 258, 50, 24));
wire('Mains/1', 'S2PS_v/1');             wire('Mains/1', 'To_v/1');           wire('S2PS_v/RConn 1', 'V_ac/RConn 1');
wire('V_ac/LConn 1', 'I_line/LConn 1');  wire('I_line/RConn 2', 'D3/RConn 1');  wire('D3/RConn 1', 'D1/LConn 1');
wire('V_ac/RConn 2', 'D4/RConn 1');      wire('D4/RConn 1', 'D2/LConn 1');    wire('D1/RConn 1', 'D2/RConn 1');
wire('D3/LConn 1', 'D4/LConn 1');        wire('D4/LConn 1', 'Earth/LConn 1');  wire('Earth/LConn 1', 'Solver/RConn 1');
wire('D2/RConn 1', 'Q1/RConn 1');        wire('Q1/RConn 2', 'D5/RConn 1');    wire('D5/LConn 1', 'D4/LConn 1');
wire('Q1/RConn 2', 'L1/LConn 1');        wire('L1/RConn 1', 'I_L/LConn 1');   wire('I_L/RConn 2', 'I_bus/LConn 1');
wire('I_bus/RConn 2', 'C_out/LConn 1');  wire('C_out/LConn 1', 'Lamp/LConn 1');  wire('Lamp/LConn 1', 'V_out/LConn 1');
wire('D5/LConn 1', 'C_out/RConn 1');     wire('C_out/RConn 1', 'Lamp/RConn 1');  wire('Lamp/RConn 1', 'V_out/RConn 2');
wire('Q1/RConn 1', 'V_Q/LConn 1');       wire('Q1/RConn 2', 'V_Q/RConn 2');
wire('At_q/1', 'S2PS_q/1');              wire('S2PS_q/RConn 1', 'Q1/LConn 1');
sen = {'I_line', 'I_L', 'I_bus', 'V_out', 'V_Q'};
for k = 1:5, wire([sen{k} '/RConn 1'], [cv{k,1} '/LConn 1']);  wire([cv{k,1} '/1'], ['To_' cv{k,5} '/1']);  logs(cv{k,1}, cv{k,5}); end
logs('Mains', 'v');

%% Step 3: the meter: power, power factor, THD, third harmonic, loss and output voltage
X = 'simulink/Math Operations/Product';  G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
SQ = 'simulink/Math Operations/Sqrt';  IN = 'simulink/Continuous/Integrator';  SAT = 'simulink/Discontinuities/Saturation';
MX = 'simulink/Signal Routing/Mux';  DX = 'simulink/Signal Routing/Demux';  SEL = 'simulink/Signal Routing/Selector';
DS = 'simulink/Sinks/Display';  UD = 'simulink/Discrete/Unit Delay';  ZH = 'simulink/Discrete/Zero-Order Hold';  SC = 'simulink/Sinks/Scope';
DI = 'simulink/Discrete/Discrete-Time Integrator';  K = 'simulink/Sources/Constant';  RL = 'simulink/Discontinuities/Relay';
SUM = 'simulink/Math Operations/Sum of Elements';
mx = 1560;  from = {'v', 'i', 'vo', 'ib'};
for k = 1:4, add_block(FR, [mdl '/M_' from{k}], 'GotoTag', from{k}, 'Position', pos(mx, 60 + 75*(k - 1), 50, 24)); end
add_block(X,  [mdl '/p_out'], 'Position', pos(mx + 80, 270, 30, 40));
add_block(MX, [mdl '/four'], 'Inputs', '4', 'Position', pos(mx + 140, 50, 6, 280));
add_block(IN, [mdl '/Area'], 'Position', pos(mx + 170, 175, 30, 30));
add_block(ZH, [mdl '/Sample'], 'SampleTime', '1e-5', 'Position', pos(mx + 225, 173, 40, 34));
add_block(UD, [mdl '/Before'], 'SampleTime', '1e-5', 'Position', pos(mx + 285, 217, 40, 34));
add_block(A,  [mdl '/Rise'], 'Inputs', '+-', 'Position', pos(mx + 350, 177, 20, 70));
add_block(G,  [mdl '/by_Ts'], 'Gain', '1e5', 'Position', pos(mx + 395, 197, 50, 30));
add_block(DX, [mdl '/means'], 'Outputs', '4', 'Position', pos(mx + 475, 60, 6, 400));
add_block(X,  [mdl '/p'], 'Position', pos(mx + 560, 70, 30, 40));
add_block(SW, [mdl '/sin_n'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50*(1:40)', 'SampleTime', '1e-5', 'Position', pos(mx + 505, 205, 40, 30));
add_block(X,  [mdl '/x_sin'], 'Position', pos(mx + 580, 180, 30, 40));
add_block(SW, [mdl '/cos_n'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50*(1:40)', 'Phase', 'pi/2', 'SampleTime', '1e-5', 'Position', pos(mx + 505, 285, 40, 30));
add_block(X,  [mdl '/x_cos'], 'Position', pos(mx + 580, 260, 30, 40));
add_block(MX, [mdl '/all'], 'Inputs', '5', 'Position', pos(mx + 650, 60, 6, 420));
add_block(DI, [mdl '/Sum_up'], 'SampleTime', '1e-5', 'Position', pos(mx + 680, 250, 40, 40));
add_block('simulink/Discrete/Delay', [mdl '/Cycle_ago'], 'DelayLength', '2000', 'Position', pos(mx + 750, 310, 40, 34));
add_block(A,  [mdl '/One_cycle'], 'Inputs', '+-', 'Position', pos(mx + 815, 250, 20, 90));
add_block(G,  [mdl '/by_T'], 'Gain', '50', 'Position', pos(mx + 860, 280, 40, 30));
add_block(DX, [mdl '/split'], 'Outputs', '[1 40 40 1 1]', 'Position', pos(mx + 930, 40, 6, 480));
rx = mx + 1000;
add_block(X,  [mdl '/a_sq'], 'Position', pos(rx, 145, 30, 40));
add_block(X,  [mdl '/b_sq'], 'Position', pos(rx, 235, 30, 40));
add_block(A,  [mdl '/In_sq'], 'Inputs', '++', 'Position', pos(rx + 60, 160, 20, 90));
add_block(SUM, [mdl '/Sum_all'], 'Position', pos(rx + 120, 130, 30, 30));
add_block(SQ, [mdl '/I_rms'], 'Position', pos(rx + 175, 130, 30, 30));
add_block(G,  [mdl '/S'], 'Gain', '230', 'Position', pos(rx + 235, 95, 50, 30));
add_block(X,  [mdl '/PF'], 'Inputs', '*/', 'Position', pos(rx + 320, 72, 30, 40));
add_block(SQ, [mdl '/I_n'], 'Position', pos(rx + 120, 190, 30, 30));
add_block(SEL, [mdl '/I_1'], 'InputPortWidth', '40', 'Indices', '1', 'Position', pos(rx + 180, 190, 40, 30));
add_block(SEL, [mdl '/Rest'], 'InputPortWidth', '40', 'Indices', '2:40', 'Position', pos(rx + 120, 250, 40, 30));
add_block(SUM, [mdl '/Sum_n'], 'Position', pos(rx + 185, 250, 30, 30));
add_block(SQ, [mdl '/I_harm'], 'Position', pos(rx + 240, 250, 30, 30));
add_block(X,  [mdl '/ratio'], 'Inputs', '*/', 'Position', pos(rx + 300, 225, 30, 40));
add_block(G,  [mdl '/THD'], 'Gain', '100', 'Position', pos(rx + 360, 230, 50, 30));
add_block(SEL, [mdl '/I_3'], 'InputPortWidth', '40', 'Indices', '3', 'Position', pos(rx + 180, 320, 40, 30));
add_block(X,  [mdl '/ratio_3'], 'Inputs', '*/', 'Position', pos(rx + 300, 315, 30, 40));
add_block(G,  [mdl '/H3'], 'Gain', '100', 'Position', pos(rx + 360, 320, 50, 30));
add_block(A,  [mdl '/loss'], 'Inputs', '+-', 'Position', pos(rx + 300, 395, 20, 70));
show = {'P', 'split', 1, 30;  'PF', 'PF', 1, 77;  'I', 'I_rms', 1, 130;  'THD', 'THD', 1, 230;  'H3', 'H3', 1, 320;  'loss', 'loss', 1, 415;  'Vo', 'split', 5, 480};
for k = 1:7, add_block(DS, [mdl '/Show_' show{k,1}], 'Position', pos(rx + 480, show{k,4}, 90, 30)); end
conn = {'M_v/1','four/1';  'M_i/1','four/2';  'M_vo/1','four/3';  'M_vo/1','p_out/1';  'M_ib/1','p_out/2';  'p_out/1','four/4'; ...
        'four/1','Area/1';  'Area/1','Sample/1';  'Sample/1','Rise/1';  'Sample/1','Before/1';  'Before/1','Rise/2';  'Rise/1','by_Ts/1';  'by_Ts/1','means/1'; ...
        'means/1','p/1';  'means/2','p/2';  'means/2','x_sin/1';  'sin_n/1','x_sin/2';  'means/2','x_cos/1';  'cos_n/1','x_cos/2'; ...
        'p/1','all/1';  'x_sin/1','all/2';  'x_cos/1','all/3';  'means/4','all/4';  'means/3','all/5';  'all/1','Sum_up/1'; ...
        'Sum_up/1','One_cycle/1';  'Sum_up/1','Cycle_ago/1';  'Cycle_ago/1','One_cycle/2';  'One_cycle/1','by_T/1';  'by_T/1','split/1'; ...
        'split/1','Show_P/1';  'split/1','PF/1';  'split/2','a_sq/1';  'split/2','a_sq/2';  'split/3','b_sq/1';  'split/3','b_sq/2'; ...
        'a_sq/1','In_sq/1';  'b_sq/1','In_sq/2';  'In_sq/1','Sum_all/1';  'Sum_all/1','I_rms/1';  'I_rms/1','Show_I/1';  'I_rms/1','S/1';  'S/1','PF/2';  'PF/1','Show_PF/1'; ...
        'In_sq/1','I_n/1';  'I_n/1','I_1/1';  'In_sq/1','Rest/1';  'Rest/1','Sum_n/1';  'Sum_n/1','I_harm/1';  'I_harm/1','ratio/1';  'I_1/1','ratio/2'; ...
        'ratio/1','THD/1';  'THD/1','Show_THD/1';  'I_n/1','I_3/1';  'I_3/1','ratio_3/1';  'I_1/1','ratio_3/2';  'ratio_3/1','H3/1';  'H3/1','Show_H3/1'; ...
        'split/1','loss/1';  'split/4','loss/2';  'loss/1','Show_loss/1';  'split/5','Show_Vo/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
for k = 1:7, set_param(ph(show{k,2}, show{k,3}), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', ['m_' show{k,1}]); end
scp = {'iL', 440, 'Scope_iL';  'vq', 510, 'Scope_vq';  'vo', 580, 'Scope_vo'};       % choke current, transistor voltage, output voltage
for k = 1:3
    add_block(FR, [mdl '/S_' scp{k,1}], 'GotoTag', scp{k,1}, 'Position', pos(mx, scp{k,2}, 50, 24));
    add_block(SC, [mdl '/' scp{k,3}], 'Position', pos(mx + 120, scp{k,2} - 8, 40, 40));
    wire(['S_' scp{k,1} '/1'], [scp{k,3} '/1']);
end
last = @(o, n) o.logsout.getElement(n).Values.Data(end);                % what a display shows at the end
say  = @(o) fprintf('Show_P %.1f W, Show_I %.3f A, Show_PF %.3f, Show_THD %.1f %%, Show_H3 %.1f %%, Show_loss %.2f W, Show_Vo %.1f V\n', ...
    last(o, 'm_P'), last(o, 'm_I'), last(o, 'm_PF'), last(o, 'm_THD'), last(o, 'm_H3'), last(o, 'm_loss'), last(o, 'm_Vo'));
more = @(r) fprintf('Highest choke current %.2f A, highest transistor voltage %.0f V, output %.2f to %.2f V\n', r.iLmax, r.vqmax, r.vmin, r.vmax);

%% Step 4: a fixed on-time, and nothing else
cy = 660;
add_block(K,  [mdl '/d_fixed'], 'Value', '0.1', 'Position', pos(760, cy + 40, 60, 30));
add_block(['simulink/Sources/Repeating' NL 'Sequence'], [mdl '/Carrier'], 'rep_seq_t', '[0 5e-6 1e-5]', 'rep_seq_y', '[0 1 0]', 'Position', pos(775, cy + 120, 40, 30));
add_block(A,  [mdl '/compare'], 'Inputs', '+-', 'Position', pos(870, cy + 35, 20, 120));
add_block(RL, [mdl '/PWM'], 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '15', 'OffOutputValue', '0', 'Position', pos(940, cy + 80, 40, 30));
add_block(GO, [mdl '/To_q'], 'GotoTag', 'q', 'Position', pos(1030, cy + 83, 50, 24));
wire('d_fixed/1', 'compare/1');  wire('Carrier/1', 'compare/2');  wire('compare/1', 'PWM/1');  wire('PWM/1', 'To_q/1');
set_param(mdl, 'Solver', 'ode23tb', 'StopTime', '0.04', 'MaxStep', '2e-7', 'RelTol', '1e-5', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
line_v = @(U, d) cellfun(@(b, p, v) set_param([mdl '/' b], p, v), {'Mains', 'S', 'd_fixed'}, {'Amplitude', 'Gain', 'Value'}, {sprintf('%d*sqrt(2)', U), num2str(U), d});
zoom_t = [0.03499 0.03503];                                             % four switching periods at a crest
g6 = struct();
out = sim(mdl);  fprintf('230 V: ');  say(out);  g6.buck{2} = g6_numbers(out, zoom_t);  more(g6.buck{2});
line_v(90, '0.31');  out = sim(mdl);  fprintf('90 V: ');  say(out);  g6.buck{1} = g6_numbers(out, zoom_t);  more(g6.buck{1});

%% Step 5: circuit 2, the buck-boost stage: the same parts, wired differently
loose = @() delete_line(find_system(mdl, 'FindAll', 'on', 'SearchDepth', 1, 'Type', 'line', 'Connected', 'off'));   % the red dashed rests
drop  = @(b) cellfun(@(x) delete_block([mdl '/' x]), b);
port  = @(b, s, k) max(0, getfield(get_param([mdl '/' b], 'LineHandles'), s, {k}));                  %#ok<GFLD>
unwire = @(b, s, k) arrayfun(@(h) delete_line(h), nonzeros(port(b, s, k)));       % delete the wire at one pin of a block
drop({'D5', 'L1', 'I_L', 'I_bus'});  loose();
unwire('C_out', 'RConn', 1);  unwire('Lamp', 'RConn', 1);  unwire('V_out', 'RConn', 2);  loose();  % the wire at the bottom of the output
wire('C_out/RConn 1', 'Lamp/RConn 1');   wire('Lamp/RConn 1', 'V_out/RConn 2');
add_block('ee_lib/Passive/Inductor', [mdl '/L1'], 'Orientation', 'down', 'Position', pos(715, 195, 20, 50), 'l', '33e-6', 'r', '0.03');
add_block(IM, [mdl '/I_L'], 'Orientation', 'down', 'Position', pos(705, 262, 40, 40));
add_block(DIO, [mdl '/D5'], 'Orientation', 'left', 'Position', pos(860, 175, 30, 30), 'Vf', '0.6', 'Ron', '0.03');
add_block(IM, [mdl '/I_bus'], 'Position', pos(1010, 375, 40, 40));
wire('Q1/RConn 2', 'L1/LConn 1');        wire('L1/RConn 1', 'I_L/LConn 1');   wire('I_L/RConn 2', 'D4/LConn 1');
wire('Q1/RConn 2', 'D5/RConn 1');        wire('D4/LConn 1', 'I_bus/LConn 1');
wire('I_L/RConn 1', 'PS_iL/LConn 1');    wire('I_bus/RConn 1', 'PS_ib/LConn 1');
wire('I_bus/RConn 2', 'C_out/LConn 1');  wire('D5/LConn 1', 'C_out/RConn 1');
line_v(90, '0.23');   out = sim(mdl);  fprintf('90 V: ');  say(out);  g6.bb{1} = g6_numbers(out, zoom_t);  more(g6.bb{1});
line_v(230, '0.09');  out = sim(mdl);  fprintf('230 V: ');  say(out);  g6.bb{2} = g6_numbers(out, zoom_t);  more(g6.bb{2});

%% Step 6: circuit 3, the flyback: the choke gets a second winding, and the output is isolated
drop({'D5', 'V_Q', 'Q1', 'At_q', 'S2PS_q', 'L1', 'I_L', 'I_bus'});  loose();
for b = {'C_out', 'Lamp', 'V_out'}, unwire(b{1}, 'LConn', 1);  unwire(b{1}, 'RConn', 1 + strcmp(b{1}, 'V_out')); end,  loose();   % no wire may lead back to the mains side
wire('C_out/LConn 1', 'Lamp/LConn 1');   wire('Lamp/LConn 1', 'V_out/LConn 1');
wire('C_out/RConn 1', 'Lamp/RConn 1');   wire('Lamp/RConn 1', 'V_out/RConn 2');
add_block('ee_lib/Passive/Inductor', [mdl '/L_m'], 'Orientation', 'down', 'Position', pos(690, 70, 20, 50), 'l', '80e-6', 'r', '0.05');
add_block(IM, [mdl '/I_L'], 'Orientation', 'down', 'Position', pos(680, 150, 40, 40));
add_block('fl_lib/Electrical/Electrical Elements/Ideal Transformer', [mdl '/T1'], 'Position', pos(790, 90, 50, 80), 'n', '2');
add_block(MOS, [mdl '/Q1'], 'Position', pos(740, 250, 40, 50), 'Rds', '0.3', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add_block(FR, [mdl '/At_q'], 'GotoTag', 'q', 'Position', pos(600, 263, 50, 24));
add_block(S2P, [mdl '/S2PS_q'], 'Position', pos(690, 265, 20, 20));
add_block(VM, [mdl '/V_Q'], 'Position', pos(840, 250, 40, 50));
add_block(DIO, [mdl '/D5'], 'Position', pos(900, 180, 30, 30), 'Vf', '0.6', 'Ron', '0.03');
add_block(IM, [mdl '/I_bus'], 'Position', pos(1010, 175, 40, 40));
add_block(REF, [mdl '/Earth_2'], 'Position', pos(1095, 400, 30, 30));
wire('D2/RConn 1', 'L_m/LConn 1');       wire('L_m/LConn 1', 'T1/LConn 1');   wire('L_m/RConn 1', 'I_L/LConn 1');
wire('I_L/RConn 2', 'T1/LConn 2');       wire('I_L/RConn 2', 'Q1/RConn 1');   wire('Q1/RConn 2', 'D4/LConn 1');
wire('T1/RConn 2', 'D5/LConn 1');        wire('D5/RConn 1', 'I_bus/LConn 1');  wire('I_bus/RConn 2', 'C_out/LConn 1');
wire('T1/RConn 1', 'C_out/RConn 1');     wire('C_out/RConn 1', 'Earth_2/LConn 1');
wire('Q1/RConn 1', 'V_Q/LConn 1');       wire('Q1/RConn 2', 'V_Q/RConn 2');
wire('At_q/1', 'S2PS_q/1');              wire('S2PS_q/RConn 1', 'Q1/LConn 1');
wire('I_L/RConn 1', 'PS_iL/LConn 1');    wire('I_bus/RConn 1', 'PS_ib/LConn 1');  wire('V_Q/RConn 1', 'PS_vq/LConn 1');
line_v(90, '0.36');   out = sim(mdl);  fprintf('90 V: ');  say(out);  g6.fly{1} = g6_numbers(out, zoom_t);  more(g6.fly{1});
line_v(230, '0.14');  out = sim(mdl);  fprintf('230 V: ');  say(out);  g6.fly{2} = g6_numbers(out, zoom_t);  more(g6.fly{2});

%% Step 7: a real transformer leaks: leakage inductance and a clamp
unwire('L_m', 'LConn', 1);  unwire('T1', 'LConn', 1);  loose();
add_block('ee_lib/Passive/Inductor', [mdl '/L_leak'], 'Position', pos(610, 60, 50, 20), 'l', '1.2e-6', 'r', '0.01');
add_block(DIO, [mdl '/D_clamp'], 'Orientation', 'up', 'Position', pos(555, 200, 30, 30), 'Vf', '0.8', 'Ron', '0.05');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_clamp'], 'Orientation', 'down', 'Position', pos(560, 120, 20, 40), 'c', '22e-9', 'r', '0.1', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '96');
add_block('ee_lib/Passive/Resistor', [mdl '/R_clamp'], 'Orientation', 'down', 'Position', pos(620, 120, 20, 40), 'R', '8200');
wire('D2/RConn 1', 'L_leak/LConn 1');    wire('L_leak/RConn 1', 'L_m/LConn 1');   wire('L_m/LConn 1', 'T1/LConn 1');
wire('D2/RConn 1', 'C_clamp/LConn 1');   wire('C_clamp/LConn 1', 'R_clamp/LConn 1');
wire('D_clamp/RConn 1', 'C_clamp/RConn 1');  wire('C_clamp/RConn 1', 'R_clamp/RConn 1');  wire('Q1/RConn 1', 'D_clamp/LConn 1');
line_v(90, '0.36');   out = sim(mdl);  fprintf('90 V: ');  say(out);  g6.leak{1} = g6_numbers(out, zoom_t);  more(g6.leak{1});
line_v(230, '0.14');  out = sim(mdl);  fprintf('230 V: ');  say(out);  g6.leak{2} = g6_numbers(out, zoom_t);  more(g6.leak{2});

%% Step 8: the voltage loop: one slow controller for the output, and no current loop at all
delete_line(mdl, 'd_fixed/1', 'compare/1');  delete_block([mdl '/d_fixed']);
add_block(FR, [mdl '/In_vo'], 'GotoTag', 'vo', 'Position', pos(180, cy + 78, 50, 24));
add_block('simulink/Continuous/Transfer Fcn', [mdl '/Sense'], 'Numerator', '[1]', 'Denominator', '[2e-7 1]', 'Position', pos(265, cy + 70, 75, 40));
add_block(K,  [mdl '/V_set'], 'Value', '48', 'Position', pos(285, cy + 10, 40, 30));
add_block(A,  [mdl '/vo_error'], 'Inputs', '+-', 'Position', pos(370, cy, 20, 120));
add_block(G,  [mdl '/Kp_v'], 'Gain', '0.006', 'Position', pos(450, cy + 5, 60, 30));
add_block(G,  [mdl '/Ki_v'], 'Gain', '0.142', 'Position', pos(450, cy + 80, 60, 30));
add_block(IN, [mdl '/Int_v'], 'InitialCondition', '0.14', 'LimitOutput', 'on', 'UpperSaturationLimit', '0.4', 'LowerSaturationLimit', '0', 'Position', pos(560, cy + 80, 30, 30));
add_block(A,  [mdl '/d'], 'Inputs', '++', 'Position', pos(650, cy + 10, 20, 100));
add_block(SAT, [mdl '/d_limit'], 'UpperLimit', '0.4', 'LowerLimit', '0', 'Position', pos(730, cy + 45, 30, 30));
conn = {'V_set/1','vo_error/1';  'In_vo/1','Sense/1';  'Sense/1','vo_error/2';  'vo_error/1','Kp_v/1';  'vo_error/1','Ki_v/1';  'Ki_v/1','Int_v/1'; ...
        'Kp_v/1','d/1';  'Int_v/1','d/2';  'd/1','d_limit/1';  'd_limit/1','compare/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('d_limit', 'duty');  set_param(mdl, 'StopTime', '0.06');
line_v = @(U, d) cellfun(@(b, p, v) set_param([mdl '/' b], p, v), {'Mains', 'S', 'Int_v'}, {'Amplitude', 'Gain', 'InitialCondition'}, {sprintf('%d*sqrt(2)', U), num2str(U), d});
line_v(90, '0.36');   out = sim(mdl);  fprintf('90 V: ');  say(out);  g6.loop{1} = g6_numbers(out, zoom_t);  more(g6.loop{1});
line_v(230, '0.14');  out = sim(mdl);  fprintf('230 V: ');  say(out);  g6.loop{2} = g6_numbers(out, zoom_t);  more(g6.loop{2});

%% Step 9: the price of a single stage: a quiet output or a clean mains current
set_param([mdl '/Kp_v'], 'Gain', '0.06');  set_param([mdl '/Ki_v'], 'Gain', '1.42');
out = sim(mdl);  fprintf('230 V, loop ten times faster: ');  say(out);  g6.fast = g6_numbers(out, zoom_t);  more(g6.fast);
set_param([mdl '/Kp_v'], 'Gain', '0.006');  set_param([mdl '/Ki_v'], 'Gain', '0.142');

%% Step 10: your own block: the transformer of a flyback with a mask
names = {'L_leak', 'L_m', 'I_L', 'T1'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'Flyback_Trafo');
stage = [mdl '/Flyback_Trafo'];
mk = Simulink.Mask.create(stage);                % same as Ctrl+M
mk.addParameter('Type', 'edit', 'Name', 'L_m_uH', 'Prompt', 'Magnetizing inductance [uH]', 'Value', '80');
mk.addParameter('Type', 'edit', 'Name', 'leak_pct', 'Prompt', 'Leakage [% of it]', 'Value', '1.5');
mk.addParameter('Type', 'edit', 'Name', 'n', 'Prompt', 'Turns ratio', 'Value', '2');
set_param([stage '/L_m'], 'l', 'L_m_uH*1e-6');  set_param([stage '/L_leak'], 'l', 'L_m_uH*1e-6*leak_pct/100');  set_param([stage '/T1'], 'n', 'n');
out = sim(mdl);  fprintf('Mask, 80 uH, 1.5 %%, 2: ');  say(out);  r = g6_numbers(out, zoom_t);  more(r);
set_param(stage, 'leak_pct', '3');
out = sim(mdl);  fprintf('Mask, 80 uH, 3 %%, 2: ');  say(out);  r = g6_numbers(out, zoom_t);  more(r);
set_param(stage, 'leak_pct', '1.5');

%% Step 11: a second model: the LLC converter as a single-stage PFC
mdl = 'llc_lamp';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);  open_system(mdl);
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');
IND = 'ee_lib/Passive/Inductor';  SRC = 'fl_lib/Electrical/Electrical Sources/Controlled Voltage Source';
add_block(SW, [mdl '/Mains'], 'Amplitude', '230*sqrt(2)', 'Frequency', '0', 'Phase', 'pi/2', 'Position', pos(40, 40, 40, 34));
add_block('simulink/Math Operations/Abs', [mdl '/v_abs'], 'Position', pos(120, 42, 30, 30));
add_block(G,  [mdl '/g'], 'Gain', '62/230^2', 'Position', pos(190, 42, 60, 30));
add_block(FR, [mdl '/In_i'], 'GotoTag', 'i_f', 'Position', pos(195, -28, 50, 24));
add_block(A,  [mdl '/i_error'], 'Inputs', '+-', 'Position', pos(300, -30, 20, 100));
add_block(G,  [mdl '/Kp_f'], 'Gain', '2000', 'Position', pos(360, -20, 50, 30));
add_block(G,  [mdl '/Ki_f'], 'Gain', '2e7', 'Position', pos(360, 40, 50, 30));
add_block(IN, [mdl '/Int_f'], 'LimitOutput', 'on', 'UpperSaturationLimit', '15e3', 'LowerSaturationLimit', '-15e3', 'Position', pos(445, 40, 30, 30));
add_block('simulink/Lookup Tables/1-D Lookup Table', [mdl '/f_table'], 'BreakpointsForDimension1', '[56 111 163 230 282 314 325]', 'Table', '1e3*[48.8 53.6 59.2 69.0 80.4 91.0 95.5]', ...
    'ExtrapMethod', 'Clip', 'Position', pos(355, 86, 60, 40));
add_block(A,  [mdl '/f_sum'], 'Inputs', '+++', 'Position', pos(510, -20, 20, 150));
add_block(SAT, [mdl '/f_limit'], 'UpperLimit', '120e3', 'LowerLimit', '48e3', 'Position', pos(560, 40, 30, 30));
add_block(IN, [mdl '/turns'], 'Position', pos(625, 40, 30, 30));
add_block(G,  [mdl '/two_pi'], 'Gain', '2*pi', 'Position', pos(690, 40, 50, 30));
add_block('simulink/Math Operations/Trigonometric Function', [mdl '/sine'], 'Position', pos(775, 40, 40, 30));
add_block(RL, [mdl '/PWM_H'], 'OnSwitchValue', '0.06', 'OffSwitchValue', '0.06', 'OnOutputValue', '15', 'OffOutputValue', '0', 'Position', pos(860, 15, 40, 30));
add_block(RL, [mdl '/PWM_L'], 'OnSwitchValue', '-0.06', 'OffSwitchValue', '-0.06', 'OnOutputValue', '0', 'OffOutputValue', '15', 'Position', pos(860, 70, 40, 30));
go = {'q_H', 940, 18; 'q_L', 940, 73};
for k = 1:2, add_block(GO, [mdl '/To_' go{k,1}], 'GotoTag', go{k,1}, 'Position', pos(go{k,2}, go{k,3}, 50, 24)); end
add_block(GO, [mdl '/To_v'], 'GotoTag', 'v', 'Position', pos(200, 100, 50, 24));
add_block(FR, [mdl '/At_v'], 'GotoTag', 'v', 'Position', pos(10, 283, 50, 24));
add_block(S2P, [mdl '/S2PS_v'], 'Unit', 'V', 'Position', pos(80, 285, 20, 20));
add_block(SRC, [mdl '/V_in'], 'Position', pos(130, 275, 40, 40));
add_block(IM, [mdl '/I_in'], 'Position', pos(200, 180, 40, 40));
for q = {'q_H', 'Q_H', 200; 'q_L', 'Q_L', 330}.'
    add_block(MOS, [mdl '/' q{2}], 'Position', pos(370, q{3}, 40, 50), 'Rds', '0.2', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
    add_block(FR, [mdl '/At_' q{1}], 'GotoTag', q{1}, 'Position', pos(250, q{3} + 13, 50, 24));
    add_block(S2P, [mdl '/S2PS_' q{1}], 'Position', pos(325, q{3} + 15, 20, 20));
    wire(['At_' q{1} '/1'], ['S2PS_' q{1} '/1']);  wire(['S2PS_' q{1} '/RConn 1'], [q{2} '/LConn 1']);
end
add_block('ee_lib/Passive/Capacitor', [mdl '/C_r'], 'Position', pos(480, 280, 40, 20), 'c', '27e-9', 'r', '0.05');
add_block(IND, [mdl '/L_r'], 'Position', pos(550, 280, 50, 20), 'l', '94e-6', 'r', '0.1');
add_block(IM, [mdl '/I_r'], 'Position', pos(625, 270, 40, 40));
add_block(IND, [mdl '/L_m'], 'Orientation', 'down', 'Position', pos(710, 310, 20, 50), 'l', '376e-6', 'r', '0.1');
add_block('fl_lib/Electrical/Electrical Elements/Ideal Transformer', [mdl '/T1'], 'Position', pos(790, 295, 50, 80), 'n', '3.4');
xy = [900 210; 980 210; 900 390; 980 390];
for k = 1:4, add_block(DIO, sprintf('%s/D%d', mdl, k), 'Orientation', 'up', 'Position', pos(xy(k,1), xy(k,2), 30, 30), 'Vf', '0.5', 'Ron', '0.02'); end
add_block(IM, [mdl '/I_out'], 'Position', pos(1050, 170, 40, 40));
add_block('fl_lib/Electrical/Electrical Sources/DC Voltage Source', [mdl '/V_lamp'], 'Position', pos(1130, 290, 40, 40), 'v0', '48');
add_block(REF, [mdl '/Earth'], 'Position', pos(135, 470, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(200, 475, 60, 30));
add_block(REF, [mdl '/Earth_2'], 'Position', pos(1135, 470, 30, 30));
add_block(P2S, [mdl '/PS_in'], 'Unit', 'A', 'Position', pos(255, 155, 30, 20));
add_block(P2S, [mdl '/PS_r'], 'Unit', 'A', 'Position', pos(700, 220, 30, 20));
add_block(P2S, [mdl '/PS_out'], 'Unit', 'A', 'Position', pos(1130, 145, 30, 20));
go = {'i_in', 300, 153; 'i_r', 760, 218; 'i_out', 1190, 143};
for k = 1:3, add_block(GO, [mdl '/To_' go{k,1}], 'GotoTag', go{k,1}, 'Position', pos(go{k,2}, go{k,3}, 50, 24)); end
c = {'Mains/1','v_abs/1';  'v_abs/1','g/1';  'In_i/1','i_error/1';  'g/1','i_error/2';  'i_error/1','Kp_f/1';  'i_error/1','Ki_f/1';  'Ki_f/1','Int_f/1';  'Kp_f/1','f_sum/1';  'Int_f/1','f_sum/2';  'v_abs/1','f_table/1';  'f_table/1','f_sum/3';  'f_sum/1','f_limit/1'; ...
      'v_abs/1','To_v/1';  'f_limit/1','turns/1';  'turns/1','two_pi/1';  'two_pi/1','sine/1';  'sine/1','PWM_H/1';  'sine/1','PWM_L/1'; ...
     'PWM_H/1','To_q_H/1';  'PWM_L/1','To_q_L/1';  'At_v/1','S2PS_v/1';  'S2PS_v/RConn 1','V_in/RConn 1'; ...
     'V_in/LConn 1','I_in/LConn 1';  'I_in/RConn 2','Q_H/RConn 1';  'Q_H/RConn 2','Q_L/RConn 1';  'Q_L/RConn 2','V_in/RConn 2';  'V_in/RConn 2','Earth/LConn 1';  'Earth/LConn 1','Solver/RConn 1'; ...
     'Q_H/RConn 2','C_r/LConn 1';  'C_r/RConn 1','L_r/LConn 1';  'L_r/RConn 1','I_r/LConn 1';  'I_r/RConn 2','L_m/LConn 1';  'L_m/LConn 1','T1/LConn 1'; ...
     'L_m/RConn 1','T1/LConn 2';  'L_m/RConn 1','Q_L/RConn 2'; ...
     'T1/RConn 1','D3/RConn 1';  'D3/RConn 1','D1/LConn 1';  'T1/RConn 2','D4/RConn 1';  'D4/RConn 1','D2/LConn 1';  'D1/RConn 1','D2/RConn 1';  'D2/RConn 1','I_out/LConn 1'; ...
     'I_out/RConn 2','V_lamp/LConn 1';  'V_lamp/RConn 1','D4/LConn 1';  'D4/LConn 1','D3/LConn 1';  'V_lamp/RConn 1','Earth_2/LConn 1'; ...
     'I_in/RConn 1','PS_in/LConn 1';  'PS_in/1','To_i_in/1';  'I_r/RConn 1','PS_r/LConn 1';  'PS_r/1','To_i_r/1';  'I_out/RConn 1','PS_out/LConn 1';  'PS_out/1','To_i_out/1'};
for k = 1:size(c, 1), wire(c{k,1}, c{k,2}); end
% meter: the input current without its switching part, power, and the power factor of a half wave
y = 580;
add_block(FR, [mdl '/M_i'], 'GotoTag', 'i_in', 'Position', pos(40, y + 88, 50, 24));
add_block(FR, [mdl '/M_v'], 'GotoTag', 'v', 'Position', pos(40, y + 8, 50, 24));
add_block('simulink/Continuous/Transfer Fcn', [mdl '/Filter'], 'Numerator', '[1]', 'Denominator', '[2e-5 1]', 'Position', pos(110, y + 80, 65, 40));
add_block(GO, [mdl '/To_i_f'], 'GotoTag', 'i_f', 'Position', pos(195, y + 168, 50, 24));
add_block('simulink/Continuous/Transfer Fcn', [mdl '/Smooth'], 'Numerator', '[1]', 'Denominator', '[1e-4 1]', 'Position', pos(195, y + 80, 65, 40));
add_block(X,  [mdl '/p'], 'Position', pos(300, y, 30, 40));
add_block(X,  [mdl '/v_sq'], 'Position', pos(300, y + 60, 30, 40));
add_block(X,  [mdl '/i_sq'], 'Position', pos(300, y + 120, 30, 40));
t3 = {'E_p', 'E_v', 'E_i'};
for k = 1:3, add_block(IN, [mdl '/' t3{k}], 'InitialCondition', '1e-9', 'Position', pos(360, y + 5 + 60*(k - 1), 30, 30)); end
add_block(X,  [mdl '/v_and_i'], 'Position', pos(440, y + 85, 30, 40));
add_block(SQ, [mdl '/root'], 'Position', pos(510, y + 90, 30, 30));
add_block(X,  [mdl '/PF'], 'Inputs', '*/', 'Position', pos(590, y + 25, 30, 60));
add_block('simulink/Continuous/Transfer Fcn', [mdl '/Mean'], 'Numerator', '[1]', 'Denominator', '[1e-4 1]', 'Position', pos(440, y - 50, 80, 40));
add_block(DS, [mdl '/Show_P'], 'Position', pos(700, y - 45, 90, 30));
add_block(G,  [mdl '/kHz'], 'Gain', '1e-3', 'Position', pos(860, 120, 50, 30));
add_block(DS, [mdl '/Show_f'], 'Position', pos(980, 120, 90, 30));
add_block(DS, [mdl '/Show_PF'], 'Position', pos(700, y + 40, 90, 30));
add_block(SC, [mdl '/Scope'], 'Position', pos(700, y + 110, 40, 60));  set_param([mdl '/Scope'], 'NumInputPorts', '2');
add_block(FR, [mdl '/M_r'], 'GotoTag', 'i_r', 'Position', pos(600, y + 143, 50, 24));
c = {'M_i/1','Filter/1';  'Filter/1','To_i_f/1';  'M_v/1','p/1';  'Filter/1','Smooth/1';  'Smooth/1','p/2';  'M_v/1','v_sq/1';  'M_v/1','v_sq/2';  'Smooth/1','i_sq/1';  'Smooth/1','i_sq/2'; ...
     'p/1','E_p/1';  'v_sq/1','E_v/1';  'i_sq/1','E_i/1';  'E_v/1','v_and_i/1';  'E_i/1','v_and_i/2';  'v_and_i/1','root/1';  'E_p/1','PF/1';  'root/1','PF/2'; ...
     'PF/1','Show_PF/1';  'p/1','Mean/1';  'Mean/1','Show_P/1';  'Smooth/1','Scope/1';  'M_r/1','Scope/2';  'f_limit/1','kHz/1';  'kHz/1','Show_f/1'};
for k = 1:size(c, 1), wire(c{k,1}, c{k,2}); end
ph = @(b, k) getfield(get_param([mdl '/' b], 'PortHandles'), 'Outport', {k});                        %#ok<GFLD>
logs = @(b, n) set_param(ph(b, 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', n);
logs('v_abs', 'v');  logs('f_limit', 'f');  logs('Smooth', 'i');  logs('PS_r', 'ir');  logs('PS_out', 'iout');  logs('Mean', 'P');  logs('PF', 'PF');
set_param(mdl, 'Solver', 'ode23tb', 'StopTime', '3e-3', 'MaxStep', '2e-7', 'RelTol', '1e-5', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
for a = [90 30 10]                                                      % three moments of the sine wave, held still
    set_param([mdl '/Mains'], 'Phase', sprintf('%g/180*pi', a));
    out = sim(mdl);  s = out.logsout.getElement('ir').Values;  h = s.Time > 2.5e-3;
    fprintf('%d degrees, %.0f V: Show_f %.1f kHz, Show_P %.1f W (wanted %.1f W), highest resonant current %.2f A\n', a, 325.3*sind(a), last(out, 'f')/1e3, last(out, 'P'), 124*sind(a)^2, max(s.Data(h)));
end
set_param([mdl '/Mains'], 'Frequency', '2*pi*50', 'Phase', '0');  set_param(mdl, 'StopTime', '0.01');
out = sim(mdl);  q = struct();
for b = {'v', 'f', 'i', 'ir', 'iout'}, s = out.logsout.getElement(b{1}).Values;  [x, k] = unique(s.Time, 'last');  y = squeeze(s.Data);  q.(b{1}) = [x, y(k)]; end
Pout = 48*trapz(q.iout(:,1), q.iout(:,2))/0.01;  g6.llc = q;
fprintf('One half wave: Show_PF %.3f, output %.1f W on average, highest resonant current %.2f A, frequency %.1f to %.1f kHz\n', last(out, 'PF'), Pout, max(abs(q.ir(:,2))), min(q.f(:,2))/1e3, max(q.f(:,2))/1e3);
