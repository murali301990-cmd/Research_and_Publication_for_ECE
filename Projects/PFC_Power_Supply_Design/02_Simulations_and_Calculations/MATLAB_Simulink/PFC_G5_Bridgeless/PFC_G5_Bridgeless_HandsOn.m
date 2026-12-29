%% PFC guide 5, bridgeless PFC: the tested steps behind the PDF guide
% The guide PFC_G5_Bridgeless_HandsOn_RevA.pdf builds these models with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (tested in R2026b).

%% Step 0: predict the losses with hand formulas
% Current i = Ipk*sin, share of time in the off path m = |v|/Vo. Averages over a half cycle:
%   <i> = 2 Ipk/pi,  <i^2> = I^2,  <i m> = Ipk M/2,  <i^2 m> = I^2 M 8/(3 pi),  M = sqrt(2) V_ac/Vo
P = 316;  Vo = 400;  RL = 0.18;  RQ = 0.15;  Vf = 0.8;  Rd = 0.05;  VD = 1;  RD = 0.1;  RG = 0.05;  Vac = [90 230];
T0 = zeros(5, 2);
for k = 1:2
    I = P/Vac(k);  Ip = sqrt(2)*I;  M = sqrt(2)*Vac(k)/Vo;
    ia = 2*Ip/pi;  i2 = I^2;  im = Ip*M/2;  i2m = i2*M*8/(3*pi);
    base = RL*i2 + RQ*(i2 - i2m) + VD*im + RD*i2m;                       % choke, transistor, boost diode
    T0(:, k) = [base + 2*(Vf*ia + Rd*i2);                                % four-diode bridge: two diodes all the time
                base + RQ*(i2 - i2m) + Vf*im + Rd*i2m;                   % return through the other transistor
                base + Vf*ia + Rd*i2;                                    % return diode carries all of it
                RL*i2 + RQ*i2 + Vf*ia + Rd*i2;                           % totem-pole, two diodes in the slow leg
                RL*i2 + RG*i2 + RG*i2];                                  % totem-pole, four transistors
end
disp(array2table(round(T0, 2), 'VariableNames', {'Loss_90V', 'Loss_230V'}, 'RowNames', {'Bridge and boost', 'Basic bridgeless', 'Semi-bridgeless', 'Totem-pole, diodes', 'Totem-pole, transistors'}));
Mv = sqrt(2)*Vac/Vo;
fprintf('Basic bridgeless, 100 kHz part of the bus-minus voltage: %.0f V at 90 V, %.0f V at 230 V\n', Vo*sqrt((2*Mv/pi - Mv.^2/2)/2));

%% Step 1: make a new, empty model
mdl = 'bridgeless_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('fl_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: circuit 1, the bridge and the boost stage, with neutral on earth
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
add_block('ee_lib/Passive/Inductor', [mdl '/L1'], 'Position', pos(560, 70, 50, 20), 'l', '600e-6', 'r', '0.18');
add_block(MOS, [mdl '/Q1'], 'Position', pos(700, 220, 40, 50), 'Rds', '0.15', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add_block(DIO, [mdl '/D5'], 'Position', pos(770, 72, 30, 30), 'Vf', '1', 'Ron', '0.1');
add_block(FR, [mdl '/At_q1'], 'GotoTag', 'q', 'Position', pos(580, 233, 50, 24));
add_block(S2P, [mdl '/S2PS_q1'], 'Position', pos(655, 235, 20, 20));
add_block(IM, [mdl '/I_bus'], 'Position', pos(1010, 67, 40, 40));
add_block('ee_lib/Passive/Capacitor', [mdl '/C_bus'], 'Orientation', 'down', 'Position', pos(1100, 215, 20, 40), ...
    'c', '270e-6', 'r', '0.2', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '400');
add_block('ee_lib/Passive/Constant Power Load', [mdl '/Load'], 'Orientation', 'down', 'Position', pos(1180, 210, 20, 40), 'consumed_power', '300');
add_block(VM, [mdl '/V_bus'], 'Position', pos(1260, 205, 40, 50));
add_block(VM, [mdl '/V_minus'], 'Position', pos(560, 440, 40, 50));
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/Earth'], 'Position', pos(65, 470, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(130, 475, 60, 30));
add_block(P2S, [mdl '/PS_i'], 'Unit', 'A', 'Position', pos(230, 10, 30, 20));
add_block(P2S, [mdl '/PS_ib'], 'Unit', 'A', 'Position', pos(1090, 10, 30, 20));
add_block(P2S, [mdl '/PS_vo'], 'Unit', 'V', 'Position', pos(1330, 300, 30, 20));
add_block(P2S, [mdl '/PS_vm'], 'Unit', 'V', 'Position', pos(650, 520, 30, 20));
tag = {'v', 200, 258;  'i', 290, 8;  'ib', 1150, 8;  'vo', 1390, 298;  'vm', 710, 518};
for k = 1:5, add_block(GO, [mdl '/To_' tag{k,1}], 'GotoTag', tag{k,1}, 'Position', pos(tag{k,2}, tag{k,3}, 50, 24)); end
set_param([mdl '/To_v'], 'Orientation', 'left');
wire('Mains/1', 'S2PS_v/1');             wire('Mains/1', 'To_v/1');           wire('S2PS_v/RConn 1', 'V_ac/RConn 1');
wire('V_ac/LConn 1', 'I_line/LConn 1');  wire('I_line/RConn 2', 'D3/RConn 1');  wire('D3/RConn 1', 'D1/LConn 1');
wire('V_ac/RConn 2', 'D4/RConn 1');      wire('D4/RConn 1', 'D2/LConn 1');
wire('D1/RConn 1', 'D2/RConn 1');        wire('D2/RConn 1', 'L1/LConn 1');
wire('D3/LConn 1', 'D4/LConn 1');        wire('D4/LConn 1', 'Q1/RConn 2');
wire('L1/RConn 1', 'Q1/RConn 1');        wire('Q1/RConn 1', 'D5/LConn 1');    wire('D5/RConn 1', 'I_bus/LConn 1');
wire('I_bus/RConn 2', 'C_bus/LConn 1');  wire('C_bus/LConn 1', 'Load/LConn 1');  wire('Load/LConn 1', 'V_bus/LConn 1');
wire('Q1/RConn 2', 'C_bus/RConn 1');     wire('C_bus/RConn 1', 'Load/RConn 1');  wire('Load/RConn 1', 'V_bus/RConn 2');
wire('D4/LConn 1', 'V_minus/LConn 1');   wire('V_ac/RConn 2', 'Earth/LConn 1');  wire('Earth/LConn 1', 'V_minus/RConn 2');  wire('Earth/LConn 1', 'Solver/RConn 1');
wire('At_q1/1', 'S2PS_q1/1');            wire('S2PS_q1/RConn 1', 'Q1/LConn 1');
wire('I_line/RConn 1', 'PS_i/LConn 1');  wire('PS_i/1', 'To_i/1');
wire('I_bus/RConn 1', 'PS_ib/LConn 1');  wire('PS_ib/1', 'To_ib/1');
wire('V_bus/RConn 1', 'PS_vo/LConn 1');  wire('PS_vo/1', 'To_vo/1');
wire('V_minus/RConn 1', 'PS_vm/LConn 1');  wire('PS_vm/1', 'To_vm/1');
logs('Mains', 'v');  logs('PS_i', 'i');  logs('PS_ib', 'ib');  logs('PS_vo', 'vo');  logs('PS_vm', 'vm');

%% Step 3: the meter: power, power factor, THD, loss of the stage and noise voltage of the bus
X = 'simulink/Math Operations/Product';  G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
SQ = 'simulink/Math Operations/Sqrt';  IN = 'simulink/Continuous/Integrator';  SAT = 'simulink/Discontinuities/Saturation';
MX = 'simulink/Signal Routing/Mux';  DX = 'simulink/Signal Routing/Demux';  SEL = 'simulink/Signal Routing/Selector';
DS = 'simulink/Sinks/Display';  UD = 'simulink/Discrete/Unit Delay';  ZH = 'simulink/Discrete/Zero-Order Hold';  SC = 'simulink/Sinks/Scope';
DI = 'simulink/Discrete/Discrete-Time Integrator';  K = 'simulink/Sources/Constant';  RL = 'simulink/Discontinuities/Relay';
SUM = 'simulink/Math Operations/Sum of Elements';
mx = 1560;  from = {'v', 'i', 'vm', 'vo', 'ib'};
for k = 1:5, add_block(FR, [mdl '/M_' from{k}], 'GotoTag', from{k}, 'Position', pos(mx, 50 + 60*(k - 1), 50, 24)); end
add_block(X,  [mdl '/p_bus'], 'Position', pos(mx + 80, 240, 30, 40));
add_block(X,  [mdl '/vm_sq'], 'Position', pos(mx + 80, 330, 30, 40));
add_block(MX, [mdl '/five'], 'Inputs', '5', 'Position', pos(mx + 140, 50, 6, 330));
add_block(IN, [mdl '/Area'], 'Position', pos(mx + 170, 200, 30, 30));
add_block(ZH, [mdl '/Sample'], 'SampleTime', '1e-5', 'Position', pos(mx + 225, 198, 40, 34));
add_block(UD, [mdl '/Before'], 'SampleTime', '1e-5', 'Position', pos(mx + 285, 242, 40, 34));
add_block(A,  [mdl '/Rise'], 'Inputs', '+-', 'Position', pos(mx + 350, 202, 20, 70));
add_block(G,  [mdl '/by_Ts'], 'Gain', '1e5', 'Position', pos(mx + 395, 222, 50, 30));
add_block(DX, [mdl '/means'], 'Outputs', '[1 1 1 2]', 'Position', pos(mx + 475, 60, 6, 400));
add_block(X,  [mdl '/p'], 'Position', pos(mx + 560, 70, 30, 40));
add_block(SW, [mdl '/sin_n'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50*(1:40)', 'SampleTime', '1e-5', 'Position', pos(mx + 505, 195, 40, 30));
add_block(X,  [mdl '/x_sin'], 'Position', pos(mx + 580, 170, 30, 40));
add_block(SW, [mdl '/cos_n'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50*(1:40)', 'Phase', 'pi/2', 'SampleTime', '1e-5', 'Position', pos(mx + 505, 285, 40, 30));
add_block(X,  [mdl '/x_cos'], 'Position', pos(mx + 580, 260, 30, 40));
add_block(X,  [mdl '/vm_slow'], 'Position', pos(mx + 580, 345, 30, 40));
add_block(MX, [mdl '/all'], 'Inputs', '5', 'Position', pos(mx + 650, 60, 6, 420));
add_block(DI, [mdl '/Sum_up'], 'SampleTime', '1e-5', 'Position', pos(mx + 680, 250, 40, 40));
add_block('simulink/Discrete/Delay', [mdl '/Cycle_ago'], 'DelayLength', '2000', 'Position', pos(mx + 750, 310, 40, 34));
add_block(A,  [mdl '/One_cycle'], 'Inputs', '+-', 'Position', pos(mx + 815, 250, 20, 90));
add_block(G,  [mdl '/by_T'], 'Gain', '50', 'Position', pos(mx + 860, 280, 40, 30));
add_block(DX, [mdl '/split'], 'Outputs', '[1 40 40 1 1 1]', 'Position', pos(mx + 930, 40, 6, 540));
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
add_block(A,  [mdl '/loss'], 'Inputs', '+-', 'Position', pos(rx + 300, 325, 20, 70));
add_block(A,  [mdl '/fast'], 'Inputs', '+-', 'Position', pos(rx + 240, 450, 20, 70));
add_block(SQ, [mdl '/noise'], 'Position', pos(rx + 300, 470, 30, 30));
show = {'P', 'split', 1, 30;  'PF', 'PF', 1, 77;  'I', 'I_rms', 1, 130;  'THD', 'THD', 1, 230;  'loss', 'loss', 1, 345;  'noise', 'noise', 1, 470};
for k = 1:6, add_block(DS, [mdl '/Show_' show{k,1}], 'Position', pos(rx + 480, show{k,4}, 90, 30)); end
conn = {'M_v/1','five/1';  'M_i/1','five/2';  'M_vm/1','five/3';  'M_vo/1','p_bus/1';  'M_ib/1','p_bus/2';  'p_bus/1','five/4'; ...
        'M_vm/1','vm_sq/1';  'M_vm/1','vm_sq/2';  'vm_sq/1','five/5';  'five/1','Area/1';  'Area/1','Sample/1';  'Sample/1','Rise/1';  'Sample/1','Before/1'; ...
        'Before/1','Rise/2';  'Rise/1','by_Ts/1';  'by_Ts/1','means/1';  'means/1','p/1';  'means/2','p/2'; ...
        'means/2','x_sin/1';  'sin_n/1','x_sin/2';  'means/2','x_cos/1';  'cos_n/1','x_cos/2';  'means/3','vm_slow/1';  'means/3','vm_slow/2'; ...
        'p/1','all/1';  'x_sin/1','all/2';  'x_cos/1','all/3';  'vm_slow/1','all/4';  'means/4','all/5';  'all/1','Sum_up/1'; ...
        'Sum_up/1','One_cycle/1';  'Sum_up/1','Cycle_ago/1';  'Cycle_ago/1','One_cycle/2';  'One_cycle/1','by_T/1';  'by_T/1','split/1'; ...
        'split/1','Show_P/1';  'split/1','PF/1';  'split/2','a_sq/1';  'split/2','a_sq/2';  'split/3','b_sq/1';  'split/3','b_sq/2'; ...
        'a_sq/1','In_sq/1';  'b_sq/1','In_sq/2';  'In_sq/1','Sum_all/1';  'Sum_all/1','I_rms/1';  'I_rms/1','Show_I/1';  'I_rms/1','S/1';  'S/1','PF/2';  'PF/1','Show_PF/1'; ...
        'In_sq/1','I_n/1';  'I_n/1','I_1/1';  'In_sq/1','Rest/1';  'Rest/1','Sum_n/1';  'Sum_n/1','I_harm/1';  'I_harm/1','ratio/1';  'I_1/1','ratio/2'; ...
        'ratio/1','THD/1';  'THD/1','Show_THD/1';  'split/1','loss/1';  'split/5','loss/2';  'loss/1','Show_loss/1'; ...
        'split/6','fast/1';  'split/4','fast/2';  'fast/1','noise/1';  'noise/1','Show_noise/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
for k = 1:6, set_param(ph(show{k,2}, show{k,3}), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', ['m_' show{k,1}]); end
scp = {'i', 520, 'Scope_i';  'vm', 590, 'Scope_vm'};                     % the line current and the voltage of bus minus against earth
for k = 1:2
    add_block(FR, [mdl '/S_' scp{k,1}], 'GotoTag', scp{k,1}, 'Position', pos(mx, scp{k,2}, 50, 24));
    add_block(SC, [mdl '/' scp{k,3}], 'Position', pos(mx + 120, scp{k,2} - 8, 40, 40));
    wire(['S_' scp{k,1} '/1'], [scp{k,3} '/1']);
end
last = @(o, n) o.logsout.getElement(n).Values.Data(end);                % what a display shows at the end
line_ = @(o) round([last(o, 'm_P')*10, last(o, 'm_I')*1000, last(o, 'm_PF')*1000, last(o, 'm_THD')*10, last(o, 'm_loss')*100, last(o, 'm_noise')*10])./[10 1000 1000 10 100 10];
say  = @(o) fprintf('Show_P %.1f W, Show_I %.3f A, Show_PF %.3f, Show_THD %.1f %%, Show_loss %.2f W, Show_noise %.1f V\n', line_(o));
more = @(r) fprintf('Bus minus against earth: %.0f to %.0f V. Highest line current %.2f A. Bus %.1f to %.1f V\n', r.vmmin, r.vmmax, r.imax, r.vmin, r.vmax);

%% Step 4: polarity, current loop and PWM, with a fixed current command
cy = 660;
add_block(FR, [mdl '/In_v'], 'GotoTag', 'v', 'Position', pos(40, cy + 38, 50, 24));
add_block(RL, [mdl '/Polarity'], 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '1', 'OffOutputValue', '-1', 'Position', pos(120, cy + 85, 40, 30));
add_block(GO, [mdl '/To_pol'], 'GotoTag', 'pol', 'Position', pos(200, cy + 158, 50, 24));
add_block(X,  [mdl '/v_plus'], 'Position', pos(200, cy + 35, 30, 40));
add_block(K,  [mdl '/g_fixed'], 'Value', '0.0057', 'Position', pos(200, cy - 40, 60, 30));
add_block(X,  [mdl '/i_want'], 'Position', pos(300, cy - 10, 30, 50));
add_block(SAT, [mdl '/I_limit'], 'UpperLimit', '7', 'LowerLimit', '0', 'Position', pos(370, cy, 30, 30));
add_block(FR, [mdl '/In_i'], 'GotoTag', 'i', 'Position', pos(200, cy + 118, 50, 24));
add_block(X,  [mdl '/i_plus'], 'Position', pos(280, cy + 90, 30, 40));
add_block('simulink/Continuous/Transfer Fcn', [mdl '/Sense'], 'Numerator', '[1]', 'Denominator', '[2e-7 1]', 'Position', pos(340, cy + 90, 80, 40));
add_block(A,  [mdl '/i_error'], 'Inputs', '+-', 'Position', pos(450, cy, 20, 60));
add_block(G,  [mdl '/Kp_i'], 'Gain', '0.0754', 'Position', pos(520, cy - 15, 60, 30));
add_block(G,  [mdl '/Ki_i'], 'Gain', '474', 'Position', pos(520, cy + 45, 50, 30));
add_block(IN, [mdl '/Int_i'], 'LimitOutput', 'on', 'UpperSaturationLimit', '0.2', 'LowerSaturationLimit', '-0.2', 'Position', pos(600, cy + 45, 30, 30));
add_block(K,  [mdl '/one'], 'Value', '1', 'Position', pos(600, cy + 105, 30, 30));
add_block(G,  [mdl '/v_by_Vo'], 'Gain', '1/400', 'Position', pos(520, cy + 170, 60, 30));
add_block(A,  [mdl '/d'], 'Inputs', '+++-', 'Position', pos(690, cy, 20, 130));
add_block(SAT, [mdl '/d_limit'], 'UpperLimit', '0.99', 'LowerLimit', '0', 'Position', pos(740, cy + 50, 30, 30));
add_block(['simulink/Sources/Repeating' NL 'Sequence'], [mdl '/Carrier'], 'rep_seq_t', '[0 5e-6 1e-5]', 'rep_seq_y', '[0 1 0]', 'Position', pos(735, cy + 120, 40, 30));
add_block(A,  [mdl '/compare'], 'Inputs', '+-', 'Position', pos(820, cy + 55, 20, 80));
add_block(RL, [mdl '/PWM'], 'OnSwitchValue', '0.01', 'OffSwitchValue', '0.01', 'OnOutputValue', '15', 'OffOutputValue', '0', 'Position', pos(990, cy + 80, 40, 30));
add_block(GO, [mdl '/To_q'], 'GotoTag', 'q', 'Position', pos(1070, cy + 83, 50, 24));
conn = {'In_v/1','Polarity/1';  'Polarity/1','To_pol/1';  'In_v/1','v_plus/1';  'Polarity/1','v_plus/2'; ...
        'g_fixed/1','i_want/1';  'v_plus/1','i_want/2';  'i_want/1','I_limit/1';  'I_limit/1','i_error/1'; ...
        'Polarity/1','i_plus/1';  'In_i/1','i_plus/2';  'i_plus/1','Sense/1';  'Sense/1','i_error/2';  'i_error/1','Kp_i/1';  'i_error/1','Ki_i/1';  'Ki_i/1','Int_i/1'; ...
        'Kp_i/1','d/1';  'Int_i/1','d/2';  'one/1','d/3';  'v_plus/1','v_by_Vo/1';  'v_by_Vo/1','d/4';  'd/1','d_limit/1'; ...
        'd_limit/1','compare/1';  'Carrier/1','compare/2';  'compare/1','PWM/1';  'PWM/1','To_q/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '0.06', 'MaxStep', '2e-7', 'RelTol', '1e-5', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
g5 = struct();
out = sim(mdl);  say(out);  g5.fixed = g5_numbers(out);  more(g5.fixed);

%% Step 5: voltage loop and line voltage feed-forward: circuit 1 complete
vy = 1010;  fy = 1190;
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
add_block('simulink/Math Operations/Abs', [mdl '/v_abs'], 'Position', pos(120, fy + 15, 30, 30));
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
        'In_v2/1','v_abs/1';  'v_abs/1','ff1_in/1';  'ff1/1','ff1_in/2';  'ff1_in/1','ff1_w/1';  'ff1_w/1','ff1/1'; ...
        'ff1/1','ff2_in/1';  'ff2/1','ff2_in/2';  'ff2_in/1','ff2_w/1';  'ff2_w/1','ff2/1';  'ff2/1','V_rms/1';  'V_rms/1','g/2';  'V_rms/1','g/3'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
line_v = @(U) cellfun(@(b, p, v) set_param([mdl '/' b], p, v), {'Mains', 'ff1', 'ff2', 'S'}, {'Amplitude', 'InitialCondition', 'InitialCondition', 'Gain'}, ...
    {sprintf('%d*sqrt(2)', U), sprintf('0.9*%d', U), sprintf('0.9*%d', U), num2str(U)});
zoom_t = [0.0548 0.0552];                                               % 40 us at a crest of the negative half wave
out = sim(mdl);  fprintf('230 V: ');  say(out);  g5.bridge{2} = g5_numbers(out, zoom_t);  more(g5.bridge{2});
line_v(90);  out = sim(mdl);  fprintf('90 V: ');  say(out);  g5.bridge{1} = g5_numbers(out, zoom_t);  more(g5.bridge{1});
line_v(230);

%% Step 6: circuit 2, the basic bridgeless boost: no bridge, a second transistor and a second boost diode
loose = @() delete_line(find_system(mdl, 'FindAll', 'on', 'SearchDepth', 1, 'Type', 'line', 'Connected', 'off'));   % the red dashed rests
drop  = @(b) cellfun(@(x) delete_block([mdl '/' x]), b);
drop({'D1', 'D2'});  loose();
set_param([mdl '/D3'], 'Commented', 'on');  set_param([mdl '/D4'], 'Commented', 'on');       % right-click > Comment Out
add_block(MOS, [mdl '/Q2'], 'Position', pos(870, 220, 40, 50), 'Rds', '0.15', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add_block(DIO, [mdl '/D6'], 'Position', pos(930, 142, 30, 30), 'Vf', '1', 'Ron', '0.1');
add_block(FR, [mdl '/At_q2'], 'GotoTag', 'q', 'Position', pos(760, 303, 50, 24));
add_block(S2P, [mdl '/S2PS_q2'], 'Position', pos(825, 235, 20, 20));
wire('D3/RConn 1', 'L1/LConn 1');        wire('V_ac/RConn 2', 'Q2/RConn 1');  wire('Q2/RConn 1', 'D6/LConn 1');
wire('D6/RConn 1', 'I_bus/LConn 1');     wire('Q2/RConn 2', 'Q1/RConn 2');
wire('At_q2/1', 'S2PS_q2/1');            wire('S2PS_q2/RConn 1', 'Q2/LConn 1');
out = sim(mdl);  fprintf('230 V: ');  say(out);  g5.basic{2} = g5_numbers(out, zoom_t);  more(g5.basic{2});
line_v(90);  out = sim(mdl);  fprintf('90 V: ');  say(out);  g5.basic{1} = g5_numbers(out, zoom_t);  more(g5.basic{1});
line_v(230);

%% Step 7: circuit 3, semi-bridgeless: two chokes, and the two lower bridge diodes come back
set_param([mdl '/D3'], 'Commented', 'off');  set_param([mdl '/D4'], 'Commented', 'off');     % right-click > Uncomment
port  = @(b, s, k) getfield(get_param([mdl '/' b], 'LineHandles'), s, {k});       %#ok<GFLD>
delete_line(port('D6', 'LConn', 1));  delete_line(port('Q2', 'RConn', 1));  loose();         % the wire from neutral to transistor 2
wire('Q2/RConn 1', 'D6/LConn 1');
add_block('ee_lib/Passive/Inductor', [mdl '/L2'], 'Position', pos(560, 150, 50, 20), 'l', '600e-6', 'r', '0.18');
add_block(IM, [mdl '/I_L2'], 'Position', pos(640, 140, 40, 40));
add_block(P2S, [mdl '/PS_iL2'], 'Unit', 'A', 'Position', pos(720, 10, 30, 20));
add_block(GO, [mdl '/To_iL2'], 'GotoTag', 'iL2', 'Position', pos(780, 8, 50, 24));
wire('V_ac/RConn 2', 'L2/LConn 1');      wire('L2/RConn 1', 'I_L2/LConn 1');  wire('I_L2/RConn 2', 'Q2/RConn 1');
wire('I_L2/RConn 1', 'PS_iL2/LConn 1');  wire('PS_iL2/1', 'To_iL2/1');
logs('PS_iL2', 'iL2');
out = sim(mdl);  fprintf('230 V: ');  say(out);  g5.semi{2} = g5_numbers(out, zoom_t);  more(g5.semi{2});
line_v(90);  out = sim(mdl);  fprintf('90 V: ');  say(out);  g5.semi{1} = g5_numbers(out, zoom_t);  more(g5.semi{1});
r = g5.semi{1};  h = r.t < 10;                                          % positive half wave: choke 2 only carries return current
fprintf('90 V, positive half wave: average line current %.2f A, of this %.2f A return through choke 2 and transistor 2\n', mean(r.i(h)), -mean(r.iL2(h)));
line_v(230);

%% Step 8: circuit 4, the totem-pole: one choke, the transistors on top of each other, two slow diodes for the neutral
drop({'D3', 'D5', 'D6', 'L2', 'I_L2', 'PS_iL2', 'To_iL2', 'Q2', 'S2PS_q2', 'At_q2'});  loose();
set_param([mdl '/D4'], 'Position', pos(885, 230, 30, 30));               % drag it to the right
add_block(DIO, [mdl '/D2'], 'Orientation', 'up', 'Position', pos(885, 120, 30, 30), 'Vf', '0.8', 'Ron', '0.05');
add_block(MOS, [mdl '/Q2'], 'Position', pos(700, 110, 40, 50), 'Rds', '0.15', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add_block(FR, [mdl '/At_q2'], 'GotoTag', 'q2', 'Position', pos(580, 123, 50, 24));
add_block(S2P, [mdl '/S2PS_q2'], 'Position', pos(655, 125, 20, 20));
wire('Q2/RConn 2', 'Q1/RConn 1');        wire('Q2/RConn 1', 'I_bus/LConn 1');
wire('D4/RConn 1', 'D2/LConn 1');        wire('D2/RConn 1', 'I_bus/LConn 1');
wire('At_q2/1', 'S2PS_q2/1');            wire('S2PS_q2/RConn 1', 'Q2/LConn 1');
delete_line(mdl, 'compare/1', 'PWM/1');                                 % which transistor is the main switch depends on the polarity
add_block(FR, [mdl '/In_pol'], 'GotoTag', 'pol', 'Position', pos(820, cy + 158, 50, 24));
add_block(X,  [mdl '/swap'], 'Position', pos(910, cy + 75, 30, 40));
add_block(RL, [mdl '/PWM_2'], 'OnSwitchValue', '-0.01', 'OffSwitchValue', '-0.01', 'OnOutputValue', '0', 'OffOutputValue', '15', 'Position', pos(990, cy + 130, 40, 30));
add_block(GO, [mdl '/To_q2'], 'GotoTag', 'q2', 'Position', pos(1070, cy + 133, 50, 24));
wire('compare/1', 'swap/1');  wire('In_pol/1', 'swap/2');  wire('swap/1', 'PWM/1');  wire('swap/1', 'PWM_2/1');  wire('PWM_2/1', 'To_q2/1');
out = sim(mdl);  fprintf('230 V: ');  say(out);  g5.totem{2} = g5_numbers(out, zoom_t);  more(g5.totem{2});
line_v(90);  out = sim(mdl);  fprintf('90 V: ');  say(out);  g5.totem{1} = g5_numbers(out, zoom_t);  more(g5.totem{1});
line_v(230);

%% Step 9: four transistors: a slow leg of transistors, then a fast leg of GaN or SiC
drop({'D2', 'D4'});  loose();
y4 = [110 220];  thr = {'-10', '0', '15'; '10', '15', '0'};              % Q3: upper, on in the negative half wave.  Q4: lower, positive half wave
for k = 1:2
    n = num2str(k + 2);
    add_block(MOS, [mdl '/Q' n], 'Position', pos(870, y4(k), 40, 50), 'Rds', '0.05', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
    add_block(FR, [mdl '/At_q' n], 'GotoTag', ['q' n], 'Position', pos(772, y4(k) + 13 + 70*(k == 2), 42, 24));
    add_block(S2P, [mdl '/S2PS_q' n], 'Position', pos(825, y4(k) + 15, 20, 20));
    add_block(RL, [mdl '/Slow_' n], 'OnSwitchValue', thr{k, 1}, 'OffSwitchValue', thr{k, 1}, 'OnOutputValue', thr{k, 2}, 'OffOutputValue', thr{k, 3}, 'Position', pos(120, cy + 205 + 45*(k - 1), 40, 30));
    add_block(GO, [mdl '/To_q' n], 'GotoTag', ['q' n], 'Position', pos(200, cy + 208 + 45*(k - 1), 50, 24));
    wire('In_v/1', ['Slow_' n '/1']);    wire(['Slow_' n '/1'], ['To_q' n '/1']);
    wire(['At_q' n '/1'], ['S2PS_q' n '/1']);  wire(['S2PS_q' n '/RConn 1'], ['Q' n '/LConn 1']);
end
wire('Q3/RConn 1', 'I_bus/LConn 1');     wire('Q3/RConn 2', 'Q4/RConn 1');    wire('V_ac/RConn 2', 'Q4/RConn 1');  wire('Q4/RConn 2', 'Q1/RConn 2');
line_v(90);  out = sim(mdl);  fprintf('90 V, slow leg 50 mOhm: ');  say(out);  g5.slow = g5_numbers(out, zoom_t);
for b = {'Q1', 'Q2'}, set_param([mdl '/' b{1}], 'Rds', '0.05', 'diode_Vf', '3'); end
out = sim(mdl);  fprintf('90 V, all 50 mOhm: ');  say(out);  g5.four{1} = g5_numbers(out, zoom_t);  more(g5.four{1});
line_v(230);  out = sim(mdl);  fprintf('230 V, all 50 mOhm: ');  say(out);  g5.four{2} = g5_numbers(out, [0.0498 0.0502]);  more(g5.four{2});

%% Step 10: the slow leg switches 10 us late, then your own block with a mask
set_param([mdl '/Slow_4'], 'OffSwitchValue', '-1');                      % lower transistor: off only at -1 V
set_param([mdl '/Slow_3'], 'OnSwitchValue', '1', 'OffSwitchValue', '-10');   % upper transistor: off only at +1 V
out = sim(mdl);  fprintf('Slow leg late: ');  say(out);  g5.late = g5_numbers(out, [0.0498 0.0502]);  more(g5.late);
set_param([mdl '/Slow_4'], 'OffSwitchValue', '10');  set_param([mdl '/Slow_3'], 'OnSwitchValue', '-10');
names = {'Q1', 'Q2', 'Q3', 'Q4', 'S2PS_q1', 'S2PS_q2', 'S2PS_q3', 'S2PS_q4'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'Totem_Pole');
stage = [mdl '/Totem_Pole'];
m = Simulink.Mask.create(stage);                 % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'R_fast_mOhm', 'Prompt', 'Fast leg on-resistance [mOhm]', 'Value', '50');
m.addParameter('Type', 'edit', 'Name', 'R_slow_mOhm', 'Prompt', 'Slow leg on-resistance [mOhm]', 'Value', '50');
who = {'R_fast_mOhm*1e-3', 'R_fast_mOhm*1e-3', 'R_slow_mOhm*1e-3', 'R_slow_mOhm*1e-3'};
for k = 1:4, set_param(sprintf('%s/Q%d', stage, k), 'Rds', who{k}); end
line_v(90);  out = sim(mdl);  fprintf('Mask, 90 V, 50 and 50 mOhm: ');  say(out);
set_param(stage, 'R_fast_mOhm', '150', 'R_slow_mOhm', '20');
out = sim(mdl);  fprintf('Mask, 90 V, 150 and 20 mOhm: ');  say(out);
set_param(stage, 'R_fast_mOhm', '50', 'R_slow_mOhm', '50');  line_v(230);

%% Step 11: a second model: what the body diode costs at every turn-on
mdl = 'recovery_test';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);  open_system(mdl);
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');
NM = ['ee_lib/Semiconductors &' NL 'Converters/N-Channel MOSFET'];
add_block('fl_lib/Electrical/Electrical Sources/DC Voltage Source', [mdl '/V_dc'], 'Position', pos(60, 170, 40, 40), 'v0', '400');
add_block('ee_lib/Passive/Inductor', [mdl '/Choke'], 'Orientation', 'down', 'Position', pos(190, 80, 20, 50), 'l', '600e-6', 'r', '0.18', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '5');
add_block(DIO, [mdl '/D_body'], 'SourceFile', 'ee.semiconductors.diodes.physical', 'Orientation', 'up', 'Position', pos(300, 85, 30, 30), 'I12', '[0.1 20]', 'V12', '[0.6 1]');
add_block(IM, [mdl '/I_Q'], 'Orientation', 'down', 'Position', pos(295, 160, 40, 40));
add_block(NM, [mdl '/Q'], 'Position', pos(300, 250, 40, 50), 'Rds', '0.048', 'Id', '20', 'Vgs', '18', 'Vth', '4.5', 'C_iss', '1118', 'C_rss', '13');
add_block(VM, [mdl '/V_Q'], 'Position', pos(430, 250, 40, 50));
add_block('simulink/Sources/Step', [mdl '/Turn_on'], 'Time', '2e-6', 'After', '18', 'SampleTime', '0', 'Position', pos(40, 330, 30, 30));
add_block(S2P, [mdl '/S2PS_g'], 'Unit', 'V', 'Position', pos(110, 335, 20, 20));
add_block('fl_lib/Electrical/Electrical Sources/Controlled Voltage Source', [mdl '/V_gate'], 'Position', pos(170, 325, 40, 40));
add_block('ee_lib/Passive/Resistor', [mdl '/R_gate'], 'Position', pos(220, 265, 40, 20), 'R', '47');
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], 'Position', pos(65, 430, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(130, 435, 60, 30));
add_block(P2S, [mdl '/PS_iQ'], 'Unit', 'A', 'Position', pos(540, 170, 30, 20));
add_block(P2S, [mdl '/PS_vQ'], 'Unit', 'V', 'Position', pos(540, 265, 30, 20));
add_block(X,  [mdl '/p_Q'], 'Position', pos(620, 200, 30, 40));
add_block(IN, [mdl '/Energy'], 'Position', pos(690, 205, 30, 30));
add_block(G,  [mdl '/in_uJ'], 'Gain', '1e6', 'Position', pos(760, 205, 50, 30));
add_block(DS, [mdl '/Show_E'], 'Position', pos(860, 205, 90, 30));
add_block(SC, [mdl '/Scope'], 'Position', pos(690, 270, 40, 50));  set_param([mdl '/Scope'], 'NumInputPorts', '2');
c = {'V_dc/LConn 1','Choke/LConn 1';  'Choke/LConn 1','D_body/RConn 1';  'Choke/RConn 1','D_body/LConn 1';  'D_body/LConn 1','I_Q/LConn 1'; ...
     'I_Q/RConn 2','Q/RConn 1';  'Q/RConn 1','V_Q/LConn 1';  'Q/RConn 2','V_Q/RConn 2';  'V_dc/RConn 1','Q/RConn 2';  'V_dc/RConn 1','GND/LConn 1'; ...
     'GND/LConn 1','Solver/RConn 1';  'V_gate/LConn 1','R_gate/LConn 1';  'R_gate/RConn 1','Q/LConn 1';  'V_gate/RConn 2','Q/RConn 2'; ...
     'Turn_on/1','S2PS_g/1';  'S2PS_g/RConn 1','V_gate/RConn 1';  'I_Q/RConn 1','PS_iQ/LConn 1';  'V_Q/RConn 1','PS_vQ/LConn 1'; ...
     'PS_iQ/1','p_Q/1';  'PS_vQ/1','p_Q/2';  'p_Q/1','Energy/1';  'Energy/1','in_uJ/1';  'in_uJ/1','Show_E/1';  'PS_iQ/1','Scope/1';  'PS_vQ/1','Scope/2'};
for k = 1:size(c, 1), wire(c{k,1}, c{k,2}); end
ph = @(b, k) getfield(get_param([mdl '/' b], 'PortHandles'), 'Outport', {k});                        %#ok<GFLD>
logs = @(b, n) set_param(ph(b, 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', n);
logs('PS_iQ', 'iQ');  logs('PS_vQ', 'vQ');  logs('in_uJ', 'E');
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '3e-6', 'MaxStep', '2e-9', 'RelTol', '1e-5', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
body = {'no recovery', 'off', '-8.4', '20.1', '-1000', '125';  'SiC body diode', 'peakcharge', '-8.4', '20.1', '-1000', '125'; ...
        'silicon body diode', 'peakcharge', '-11', '26.3', '-100', '1000'};
for k = 1:3
    set_param([mdl '/D_body'], 'Q_param', ['ee.enum.diode.recoveryParam.' body{k,2}], 'iRM', body{k,3}, 'iF', body{k,4}, 'didt', body{k,5}, 'Qrr', body{k,6});
    out = sim(mdl);  i = out.logsout.getElement('iQ').Values;  v = out.logsout.getElement('vQ').Values;  E = last(out, 'E');
    r = struct('name', body{k,1}, 't', (i.Time - 2e-6)*1e9, 'i', i.Data, 'v', interp1(v.Time + (1:numel(v.Time)).'*1e-18, v.Data, i.Time), 'E', E);
    g5.rec{k} = r;
    fprintf('%s: %.1f uJ per turn-on, highest transistor current %.1f A, at 100 kHz %.1f W\n', body{k,1}, E, max(i.Data), E*0.1);
end
