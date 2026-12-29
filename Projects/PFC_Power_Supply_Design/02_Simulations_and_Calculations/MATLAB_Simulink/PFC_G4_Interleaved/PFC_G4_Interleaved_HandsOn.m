%% PFC guide 4, interleaved boost PFC and droop current sharing: the tested steps behind the PDF guide
% The guide PFC_G4_Interleaved_HandsOn_RevA.pdf builds these models with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (tested in R2026b).

%% Step 0: predict the result with hand formulas
P = 600;  Vo = 400;  fs = 100e3;  fl = 50;  L = 600e-6;  C = 540e-6;  Vac = [90 230 264];
Ipk = sqrt(2)*P./(0.95*Vac);  vpk = sqrt(2)*Vac;  D = 1 - vpk/Vo;  dI = vpk.*D/(L*fs);
Kc = (D >= 0.5).*(2*D - 1)./D + (D < 0.5).*(1 - 2*D)./(1 - D);
disp(array2table([Vac; round(P./(0.95*Vac), 2); round(Ipk/2, 2); round(D, 3); round(dI, 2); round(Ipk/2 + dI/2, 2); round(2*dI, 2); round(Kc, 3); round(Kc.*dI, 2)].', ...
    'VariableNames', {'V_ac', 'I_rms_A', 'Phase_peak_A', 'Duty', 'Phase_ripple_A', 'Choke_peak_A', 'Sum_in_step_A', 'K', 'Sum_half_period_A'}));
th = ((1:2000) - 0.5)*pi/2000;  Ic = zeros(3, 4);                       % capacitor current over a half cycle, chokes without ripple
for k = 1:3
    i = Ipk(k)*sin(th);  m = vpk(k)*sin(th)/Vo;  two = max(0, 2*m - 1);  one = 2*m - 2*two;    % share of time with two diodes and with one diode on
    hf = [mean(i.^2.*m - (i.*m).^2), mean(i.^2.*(two + one/4) - (i.*m).^2)];
    Ic(k, :) = round([sqrt(hf), sqrt(hf + (P/Vo)^2/2)], 2);
end
disp(array2table([Vac.' Ic], 'VariableNames', {'V_ac', 'HF_in_step', 'HF_half_period', 'All_in_step', 'All_half_period'}));
fprintf('Bus ripple %.1f V, hold-up to 320 V %.1f ms\n', P/(2*pi*fl*C*Vo), C*(Vo^2 - 320^2)/(2*P)*1e3);
fprintf('Current loop Kp %.4f 1/A, Ki %.0f 1/(A s). Voltage loop Kp %.3f, Ki %.2f\n', 2*pi*8e3*L/Vo, 2*pi*8e3*L/Vo*2*pi*1e3, 2*pi*10*C*Vo/200, 2*pi*10*C*Vo/200*2*pi*2.5);

%% Step 1: make a new, empty model
mdl = 'interleaved_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('fl_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: the power stage: one bridge, two boost phases, one bus capacitor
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
for k = 1:2                                                              % the two phases
    n = num2str(k);  y = 80*(k - 1);  x = 170*(k - 1);
    add_block('ee_lib/Passive/Inductor', [mdl '/L' n], 'Position', pos(520, 70 + y, 50, 20), 'l', '600e-6', 'r', '0.18');
    add_block(IM, [mdl '/I_L' n], 'Position', pos(610, 60 + y, 40, 40));
    add_block(MOS, [mdl '/Q' n], 'Position', pos(740 + x, 220, 40, 50), 'Rds', '0.15', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
    add_block(DIO, [mdl '/D' num2str(4 + k)], 'Position', pos(810 + x, 72 + y, 30, 30), 'Vf', '1', 'Ron', '0.1');
    add_block(S2P, [mdl '/S2PS_q' n], 'Position', pos(690 + x, 235, 20, 20));
    add_block(P2S, [mdl '/PS_iL' n], 'Unit', 'A', 'Position', pos(680 + 170*(k - 1), 10, 30, 20));
    add_block(GO, [mdl '/To_iL' n], 'GotoTag', ['iL' n], 'Position', pos(740 + 170*(k - 1), 8, 50, 24));
end
add_block(IM, [mdl '/I_C'], 'Orientation', 'down', 'Position', pos(1070, 130, 40, 40));
add_block('ee_lib/Passive/Capacitor', [mdl '/C_bus'], 'Orientation', 'down', 'Position', pos(1080, 215, 20, 40), ...
    'c', '540e-6', 'r', '0.1', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '400');
add_block('ee_lib/Passive/Constant Power Load', [mdl '/Load'], 'Orientation', 'down', 'Position', pos(1180, 210, 20, 40), 'consumed_power', '600');
add_block(VM, [mdl '/V_bus'], 'Position', pos(1260, 205, 40, 50));
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], 'Position', pos(1075, 400, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(1160, 405, 60, 30));
add_block(P2S, [mdl '/PS_i'], 'Unit', 'A', 'Position', pos(230, 10, 30, 20));
add_block(P2S, [mdl '/PS_iC'], 'Unit', 'A', 'Position', pos(1150, 40, 30, 20));
add_block(P2S, [mdl '/PS_vo'], 'Unit', 'V', 'Position', pos(1330, 300, 30, 20));
tag = {'v', 60, 120;  'i', 290, 8;  'iC', 1210, 38;  'vo', 1390, 298};
for k = 1:4, add_block(GO, [mdl '/To_' tag{k,1}], 'GotoTag', tag{k,1}, 'Position', pos(tag{k,2}, tag{k,3}, 50, 24)); end
set_param([mdl '/To_v'], 'Orientation', 'left', 'Position', pos(200, 258, 50, 24));
wire('Mains/1', 'S2PS_v/1');             wire('Mains/1', 'To_v/1');           wire('S2PS_v/RConn 1', 'V_ac/RConn 1');
wire('V_ac/LConn 1', 'I_line/LConn 1');  wire('I_line/RConn 2', 'D1/LConn 1');  wire('D1/LConn 1', 'D3/RConn 1');
wire('V_ac/RConn 2', 'D2/LConn 1');      wire('D2/LConn 1', 'D4/RConn 1');
wire('D1/RConn 1', 'D2/RConn 1');        wire('D3/LConn 1', 'D4/LConn 1');
wire('D2/RConn 1', 'L1/LConn 1');        wire('L1/RConn 1', 'I_L1/LConn 1');  wire('I_L1/RConn 2', 'Q1/RConn 1');  wire('Q1/RConn 1', 'D5/LConn 1');
wire('D2/RConn 1', 'L2/LConn 1');        wire('L2/RConn 1', 'I_L2/LConn 1');  wire('I_L2/RConn 2', 'Q2/RConn 1');  wire('Q2/RConn 1', 'D6/LConn 1');
wire('D5/RConn 1', 'I_C/LConn 1');       wire('D6/RConn 1', 'I_C/LConn 1');   wire('I_C/RConn 2', 'C_bus/LConn 1');
wire('I_C/LConn 1', 'Load/LConn 1');     wire('Load/LConn 1', 'V_bus/LConn 1');
wire('D4/LConn 1', 'Q1/RConn 2');        wire('Q1/RConn 2', 'Q2/RConn 2');    wire('Q2/RConn 2', 'C_bus/RConn 1');
wire('C_bus/RConn 1', 'Load/RConn 1');   wire('Load/RConn 1', 'V_bus/RConn 2');
wire('C_bus/RConn 1', 'GND/LConn 1');    wire('C_bus/RConn 1', 'Solver/RConn 1');
wire('S2PS_q1/RConn 1', 'Q1/LConn 1');   wire('S2PS_q2/RConn 1', 'Q2/LConn 1');
wire('I_line/RConn 1', 'PS_i/LConn 1');  wire('PS_i/1', 'To_i/1');
wire('I_L1/RConn 1', 'PS_iL1/LConn 1');  wire('PS_iL1/1', 'To_iL1/1');
wire('I_L2/RConn 1', 'PS_iL2/LConn 1');  wire('PS_iL2/1', 'To_iL2/1');
wire('I_C/RConn 1', 'PS_iC/LConn 1');    wire('PS_iC/1', 'To_iC/1');
wire('V_bus/RConn 1', 'PS_vo/LConn 1');  wire('PS_vo/1', 'To_vo/1');
logs('Mains', 'v');  logs('PS_i', 'i');  logs('PS_iL1', 'iL1');  logs('PS_iL2', 'iL2');  logs('PS_iC', 'iC');  logs('PS_vo', 'vo');

%% Step 3: the meter: power, power factor, harmonics, phase currents, ripple and capacitor current
X = 'simulink/Math Operations/Product';  G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
SQ = 'simulink/Math Operations/Sqrt';  IN = 'simulink/Continuous/Integrator';  SAT = 'simulink/Discontinuities/Saturation';
MX = 'simulink/Signal Routing/Mux';  DX = 'simulink/Signal Routing/Demux';  SEL = 'simulink/Signal Routing/Selector';
DS = 'simulink/Sinks/Display';  UD = 'simulink/Discrete/Unit Delay';  ZH = 'simulink/Discrete/Zero-Order Hold';  SC = 'simulink/Sinks/Scope';
DI = 'simulink/Discrete/Discrete-Time Integrator';  K = 'simulink/Sources/Constant';  RL = 'simulink/Discontinuities/Relay';
SUM = 'simulink/Math Operations/Sum of Elements';
mx = 1560;  from = {'v', 'i', 'iL1', 'iL2', 'iC'};
for k = 1:5, add_block(FR, [mdl '/M_' from{k}], 'GotoTag', from{k}, 'Position', pos(mx, 50 + 60*(k - 1), 50, 24)); end
add_block(X,  [mdl '/i_sq'],  'Position', pos(mx + 80, 330, 30, 40));
add_block(X,  [mdl '/iC_sq'], 'Position', pos(mx + 80, 400, 30, 40));
add_block(MX, [mdl '/six'], 'Inputs', '6', 'Position', pos(mx + 140, 50, 6, 390));
add_block(IN, [mdl '/Area'], 'Position', pos(mx + 170, 230, 30, 30));
add_block(ZH, [mdl '/Sample'], 'SampleTime', '1e-5', 'Position', pos(mx + 225, 228, 40, 34));
add_block(UD, [mdl '/Before'], 'SampleTime', '1e-5', 'Position', pos(mx + 285, 272, 40, 34));
add_block(A,  [mdl '/Rise'], 'Inputs', '+-', 'Position', pos(mx + 350, 232, 20, 70));
add_block(G,  [mdl '/by_Ts'], 'Gain', '1e5', 'Position', pos(mx + 395, 252, 50, 30));
add_block(DX, [mdl '/means'], 'Outputs', '[1 1 4]', 'Position', pos(mx + 475, 60, 6, 400));
add_block(X,  [mdl '/p'], 'Position', pos(mx + 560, 70, 30, 40));
add_block(SW, [mdl '/sin_n'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50*(1:40)', 'SampleTime', '1e-5', 'Position', pos(mx + 505, 195, 40, 30));
add_block(X,  [mdl '/x_sin'], 'Position', pos(mx + 580, 170, 30, 40));
add_block(SW, [mdl '/cos_n'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50*(1:40)', 'Phase', 'pi/2', 'SampleTime', '1e-5', 'Position', pos(mx + 505, 285, 40, 30));
add_block(X,  [mdl '/x_cos'], 'Position', pos(mx + 580, 260, 30, 40));
add_block(MX, [mdl '/all'], 'Inputs', '4', 'Position', pos(mx + 650, 60, 6, 400));
add_block(DI, [mdl '/Sum_up'], 'SampleTime', '1e-5', 'Position', pos(mx + 680, 240, 40, 40));
add_block('simulink/Discrete/Delay', [mdl '/Cycle_ago'], 'DelayLength', '2000', 'Position', pos(mx + 750, 300, 40, 34));
add_block(A,  [mdl '/One_cycle'], 'Inputs', '+-', 'Position', pos(mx + 815, 240, 20, 90));
add_block(G,  [mdl '/by_T'], 'Gain', '50', 'Position', pos(mx + 860, 270, 40, 30));
add_block(DX, [mdl '/split'], 'Outputs', '[1 40 40 1 1 1 1]', 'Position', pos(mx + 930, 40, 6, 640));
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
add_block(SEL, [mdl '/Odd'], 'InputPortWidth', '40', 'Indices', '3:2:39', 'Position', pos(rx + 120, 310, 40, 30));
add_block(K,  [mdl '/Limit_A'], 'Value', '[2.3 1.14 0.77 0.4 0.33 0.21 2.25./(15:2:39)]', 'Position', pos(rx + 100, 365, 130, 30));
add_block(X,  [mdl '/by_limit'], 'Inputs', '*/', 'Position', pos(rx + 270, 315, 30, 40));
add_block('simulink/Math Operations/MinMax', [mdl '/Worst'], 'Function', 'max', 'Inputs', '1', 'Position', pos(rx + 320, 320, 30, 30));
add_block(G,  [mdl '/pct'], 'Gain', '100', 'Position', pos(rx + 370, 320, 40, 30));
add_block(A,  [mdl '/above'], 'Inputs', '+-', 'Position', pos(rx + 270, 545, 20, 60));
add_block(SQ, [mdl '/I_rip'], 'Position', pos(rx + 320, 560, 30, 30));
add_block(SQ, [mdl '/I_Cr'], 'Position', pos(rx + 320, 625, 30, 30));
show = {'P', 'split', 1, 30;  'PF', 'PF', 1, 77;  'I', 'I_rms', 1, 130;  'THD', 'THD', 1, 230;  'A', 'pct', 1, 320; ...
        'I1', 'split', 4, 430;  'I2', 'split', 5, 490;  'rip', 'I_rip', 1, 560;  'IC', 'I_Cr', 1, 625};
for k = 1:9, add_block(DS, [mdl '/Show_' show{k,1}], 'Position', pos(rx + 480, show{k,4}, 90, 30)); end
conn = {'M_v/1','six/1';  'M_i/1','six/2';  'M_iL1/1','six/3';  'M_iL2/1','six/4';  'M_i/1','i_sq/1';  'M_i/1','i_sq/2';  'i_sq/1','six/5'; ...
        'M_iC/1','iC_sq/1';  'M_iC/1','iC_sq/2';  'iC_sq/1','six/6';  'six/1','Area/1';  'Area/1','Sample/1';  'Sample/1','Rise/1';  'Sample/1','Before/1'; ...
        'Before/1','Rise/2';  'Rise/1','by_Ts/1';  'by_Ts/1','means/1';  'means/1','p/1';  'means/2','p/2'; ...
        'means/2','x_sin/1';  'sin_n/1','x_sin/2';  'means/2','x_cos/1';  'cos_n/1','x_cos/2'; ...
        'p/1','all/1';  'x_sin/1','all/2';  'x_cos/1','all/3';  'means/3','all/4';  'all/1','Sum_up/1'; ...
        'Sum_up/1','One_cycle/1';  'Sum_up/1','Cycle_ago/1';  'Cycle_ago/1','One_cycle/2';  'One_cycle/1','by_T/1';  'by_T/1','split/1'; ...
        'split/1','Show_P/1';  'split/1','PF/1';  'split/2','a_sq/1';  'split/2','a_sq/2';  'split/3','b_sq/1';  'split/3','b_sq/2'; ...
        'a_sq/1','In_sq/1';  'b_sq/1','In_sq/2';  'In_sq/1','Sum_all/1';  'Sum_all/1','I_rms/1';  'I_rms/1','Show_I/1';  'I_rms/1','S/1';  'S/1','PF/2';  'PF/1','Show_PF/1'; ...
        'In_sq/1','I_n/1';  'I_n/1','I_1/1';  'In_sq/1','Rest/1';  'Rest/1','Sum_n/1';  'Sum_n/1','I_harm/1';  'I_harm/1','ratio/1';  'I_1/1','ratio/2'; ...
        'ratio/1','THD/1';  'THD/1','Show_THD/1';  'I_n/1','Odd/1';  'Odd/1','by_limit/1';  'Limit_A/1','by_limit/2';  'by_limit/1','Worst/1';  'Worst/1','pct/1';  'pct/1','Show_A/1'; ...
        'split/4','Show_I1/1';  'split/5','Show_I2/1';  'split/6','above/1';  'Sum_all/1','above/2';  'above/1','I_rip/1';  'I_rip/1','Show_rip/1'; ...
        'split/7','I_Cr/1';  'I_Cr/1','Show_IC/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
for k = 1:9, set_param(ph(show{k,2}, show{k,3}), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', ['m_' show{k,1}]); end
for k = 1:2                                                              % both choke currents and the sum on one Scope, the bus on another
    add_block(FR, sprintf('%s/S_iL%d', mdl, k), 'GotoTag', sprintf('iL%d', k), 'Position', pos(mx, 440 + 50*k, 50, 24));
end
add_block(FR, [mdl '/S_i'], 'GotoTag', 'i', 'Position', pos(mx, 590, 50, 24));
add_block(MX, [mdl '/three'], 'Inputs', '3', 'Position', pos(mx + 80, 485, 6, 135));
add_block(SC, [mdl '/Scope_i'], 'Position', pos(mx + 120, 532, 40, 40));
add_block(FR, [mdl '/S_vo'], 'GotoTag', 'vo', 'Position', pos(mx, 650, 50, 24));
add_block(SC, [mdl '/Scope_vo'], 'Position', pos(mx + 120, 642, 40, 40));
wire('S_iL1/1', 'three/1');  wire('S_iL2/1', 'three/2');  wire('S_i/1', 'three/3');  wire('three/1', 'Scope_i/1');  wire('S_vo/1', 'Scope_vo/1');
last = @(o, n) o.logsout.getElement(n).Values.Data(end);                % what a display shows at the end
line_ = @(o) round([last(o, 'm_P')*10, last(o, 'm_I')*1000, last(o, 'm_PF')*1000, last(o, 'm_THD')*10, last(o, 'm_A'), last(o, 'm_I1')*1000, last(o, 'm_I2')*1000, last(o, 'm_rip')*1000, last(o, 'm_IC')*100])./[10 1000 1000 10 1 1000 1000 1000 100];
say  = @(o) fprintf(['Show_P %.1f W, Show_I %.3f A, Show_PF %.3f, Show_THD %.1f %%, Show_A %.0f %%, ' ...
    'Show_I1 %.3f A, Show_I2 %.3f A, Show_rip %.3f A, Show_IC %.2f A\n'], line_(o));
more = @(r) fprintf('At the crest, peak to peak: choke 1 %.2f A, choke 2 %.2f A, sum %.2f A. Highest choke currents %.2f A and %.2f A. Bus %.1f to %.1f V\n', ...
    r.pp1, r.pp2, r.pp, r.iL1max, r.iL2max, r.vmin, r.vmax);

%% Step 4: two current loops with one fixed current command, both carriers in step
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '0.06', 'MaxStep', '2e-7', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
g4 = struct();
cy = 620;
add_block(FR, [mdl '/In_v'], 'GotoTag', 'v', 'Position', pos(40, cy + 38, 50, 24));
add_block('simulink/Math Operations/Abs', [mdl '/v_abs'], 'Position', pos(120, cy + 35, 30, 30));
add_block(K,  [mdl '/g_fixed'], 'Value', '0.0118', 'Position', pos(170, cy - 20, 60, 30));
add_block(X,  [mdl '/i_want'], 'Position', pos(270, cy, 30, 50));
add_block(G,  [mdl '/share'], 'Gain', '0.5', 'Position', pos(330, cy + 10, 50, 30));
add_block(SAT, [mdl '/I_limit'], 'UpperLimit', '7', 'LowerLimit', '0', 'Position', pos(410, cy + 10, 30, 30));
add_block(K,  [mdl '/one'], 'Value', '1', 'Position', pos(200, cy + 90, 30, 30));
add_block(G,  [mdl '/v_by_Vo'], 'Gain', '1/400', 'Position', pos(190, cy + 140, 60, 30));
add_block(A,  [mdl '/d_ff'], 'Inputs', '+-', 'Position', pos(300, cy + 95, 20, 70));
for k = 1:2                                                              % one current loop for each phase
    n = num2str(k);  y = cy + 240*(k - 1);
    add_block(FR, [mdl '/In_iL' n], 'GotoTag', ['iL' n], 'Position', pos(370, y + 78, 50, 24));
    add_block('simulink/Continuous/Transfer Fcn', [mdl '/Sense_' n], 'Numerator', '[1]', 'Denominator', '[2e-7 1]', 'Position', pos(440, y + 70, 80, 40));
    add_block(A,  [mdl '/i_err_' n], 'Inputs', '+-', 'Position', pos(550, y + 10, 20, 60));
    add_block(G,  [mdl '/Kp_' n], 'Gain', '0.0754', 'Position', pos(610, y - 5, 60, 30));
    add_block(G,  [mdl '/Ki_' n], 'Gain', '474', 'Position', pos(610, y + 55, 50, 30));
    add_block(IN, [mdl '/Int_' n], 'LimitOutput', 'on', 'UpperSaturationLimit', '0.2', 'LowerSaturationLimit', '-0.2', 'Position', pos(690, y + 55, 30, 30));
    add_block(A,  [mdl '/d_' n], 'Inputs', '+++', 'Position', pos(770, y, 20, 120));
    add_block(SAT, [mdl '/d_lim_' n], 'UpperLimit', '0.99', 'LowerLimit', '0', 'Position', pos(820, y + 45, 30, 30));
    add_block(['simulink/Sources/Repeating' NL 'Sequence'], [mdl '/Saw_' n], 'rep_seq_t', '[0 1e-5]', 'rep_seq_y', '[0 1]', 'Position', pos(1040, y + 110, 40, 30));
    add_block(A,  [mdl '/cmp_' n], 'Inputs', '+-', 'Position', pos(1120, y + 45, 20, 80));
    add_block(RL, [mdl '/PWM_' n], 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '15', 'OffOutputValue', '0', 'Position', pos(1170, y + 70, 40, 30));
    add_block(GO, [mdl '/To_q' n], 'GotoTag', ['q' n], 'Position', pos(1310, y + 73, 50, 24));
    add_block(FR, [mdl '/At_q' n], 'GotoTag', ['q' n], 'Position', pos(620 + 170*(k - 1), 340, 50, 24));
end
conn = {'In_v/1','v_abs/1';  'g_fixed/1','i_want/1';  'v_abs/1','i_want/2';  'i_want/1','share/1';  'share/1','I_limit/1'; ...
        'one/1','d_ff/1';  'v_abs/1','v_by_Vo/1';  'v_by_Vo/1','d_ff/2'};
for k = 1:2
    n = num2str(k);
    conn = [conn; strrep({'In_iL#/1','Sense_#/1';  'I_limit/1','i_err_#/1';  'Sense_#/1','i_err_#/2';  'i_err_#/1','Kp_#/1';  'i_err_#/1','Ki_#/1';  'Ki_#/1','Int_#/1'; ...
        'Kp_#/1','d_#/1';  'Int_#/1','d_#/2';  'd_ff/1','d_#/3';  'd_#/1','d_lim_#/1';  'd_lim_#/1','cmp_#/1';  'Saw_#/1','cmp_#/2';  'cmp_#/1','PWM_#/1'; ...
        'PWM_#/1','To_q#/1';  'At_q#/1','S2PS_q#/1'}, '#', n)];                                      %#ok<AGROW>
end
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);  say(out);  g4.step = g4_numbers(out, [0.05496 0.05504]);  more(g4.step);

%% Step 5: shift the second carrier by half a period
set_param([mdl '/Saw_2'], 'rep_seq_t', '[0 4.999e-6 5e-6 1e-5]', 'rep_seq_y', '[0.5 1 0 0.5]');
out = sim(mdl);  say(out);  g4.half = g4_numbers(out, [0.05496 0.05504]);  more(g4.half);

%% Step 6: voltage loop, multiplier and feed-forward: one for both phases
vy = 1130;  fy = 1300;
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
add_block(G,  [mdl '/K_m'], 'Gain', '200', 'Position', pos(700, vy + 30, 50, 30));
add_block(X,  [mdl '/g'], 'Inputs', '*//', 'Position', pos(810, vy + 20, 30, 90));
add_block(GO, [mdl '/To_g'], 'GotoTag', 'g', 'Position', pos(890, vy + 53, 50, 24));
add_block(FR, [mdl '/In_g'], 'GotoTag', 'g', 'Position', pos(180, cy - 12, 50, 24));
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
logs('V_ea', 'vea');
out = sim(mdl);  say(out);  g4.both = g4_numbers(out);  more(g4.both);
fprintf('Error voltage V_ea %.2f V on average. Bus ripple %.1f V\n', mean(g4.both.vea), g4.both.vmax - g4.both.vmin);

%% Step 7: experiments: line voltage with and without the shift, and the load
line_v = @(U) cellfun(@(b, p, v) set_param([mdl '/' b], p, v), {'Mains', 'ff1', 'ff2', 'S'}, {'Amplitude', 'InitialCondition', 'InitialCondition', 'Gain'}, ...
    {sprintf('%d*sqrt(2)', U), sprintf('0.9*%d', U), sprintf('0.9*%d', U), num2str(U)});
start  = @(x) cellfun(@(b) set_param([mdl '/' b], 'InitialCondition', num2str(x)), {'Int_v', 'pole'});
Tsaw = {'[0 1e-5]', '[0 4.999e-6 5e-6 1e-5]'};  Ysaw = {'[0 1]', '[0.5 1 0 0.5]'};
shift  = @(half) set_param([mdl '/Saw_2'], 'rep_seq_t', Tsaw{half + 1}, 'rep_seq_y', Ysaw{half + 1});
vac = [90 230 264];  ta = zeros(6, 10);
for j = 1:6
    k = ceil(j/2);  half = mod(j, 2) == 0;  shift(half);  line_v(vac(k));  start(3.05);
    out_ = sim(mdl);  r = g4_numbers(out_, [0.05496 0.05504]);  g4.line{j} = r;
    x = line_(out_);  ta(j, :) = [vac(k), 180*half, x([2 3 4 5]), round(r.pp1, 2), round(r.pp, 2), x([8 9])];
end
line_v(230);
disp(array2table(ta, 'VariableNames', {'V_ac', 'Shift_deg', 'I_rms', 'PF', 'THD', 'Class_A', 'Choke_pp', 'Sum_pp', 'Ripple_rms', 'IC_rms'}));
pl = [600 300 120];  tb = zeros(3, 6);
for k = 1:3
    set_param([mdl '/Load'], 'consumed_power', num2str(pl(k)));  start(1.02*pl(k)/200);
    out_ = sim(mdl);  g4.load{k} = g4_numbers(out_);  x = line_(out_);  tb(k, :) = [pl(k), x([1 2 3 4 5])];
end
set_param([mdl '/Load'], 'consumed_power', '600');  start(3.05);
disp(array2table(tb, 'VariableNames', {'P_out', 'P_in', 'I_rms', 'PF', 'THD', 'Class_A'}));

%% Step 8: current sharing: a copied pulse or two current loops
delete_line(mdl, 'PWM_2/1', 'To_q2/1');
add_block('simulink/Continuous/Transport Delay', [mdl '/half_T'], 'DelayTime', '5e-6', 'Position', pos(1190, cy + 170, 40, 30));
add_block('simulink/Signal Routing/Manual Switch', [mdl '/Loop_2'], 'Position', pos(1250, cy + 295, 40, 60));
set_param([mdl '/To_q2'], 'Position', pos(1420, cy + 313, 50, 24));
wire('PWM_1/1', 'half_T/1');  wire('PWM_2/1', 'Loop_2/1');  wire('half_T/1', 'Loop_2/2');  wire('Loop_2/1', 'To_q2/1');
%      own loop  diode 2  sensor 2  choke 2
tests = {'0', '1',   '[1]',    '600e-6';  '0', '1.8', '[1]',    '600e-6';  '1', '1.8', '[1]',    '600e-6'; ...
         '1', '1',   '[1.05]', '600e-6';  '1', '1',   '[1]',    '480e-6'};
tc = zeros(5, 9);
for k = 1:5
    set_param([mdl '/Loop_2'], 'sw', tests{k,1});  set_param([mdl '/D6'], 'Vf', tests{k,2});                        % by mouse: double-click the switch
    set_param([mdl '/Sense_2'], 'Numerator', tests{k,3});  set_param([mdl '/L2'], 'l', tests{k,4});
    out_ = sim(mdl);  r = g4_numbers(out_);  g4.share{k} = r;  x = line_(out_);
    tc(k, :) = [str2double(tests{k,1}), str2double(tests{k,2}), str2num(tests{k,3}), round(str2double(tests{k,4})*1e6), x([6 7]), round(r.iL1max, 2), round(r.iL2max, 2), x(4)];   %#ok<ST2NM>
end
disp(array2table(tc, 'VariableNames', {'Own_loop', 'Diode_2_V', 'Sensor_2', 'L2_uH', 'I1_mean', 'I2_mean', 'Peak_1', 'Peak_2', 'THD'}));
set_param([mdl '/L2'], 'l', '600e-6');

%% Step 9: phase shedding: switch the second phase off at light load
delete_line(mdl, 'Loop_2/1', 'To_q2/1');
add_block(K,  [mdl '/En_2'], 'Value', '1', 'Position', pos(1250, cy + 380, 40, 30));
add_block(X,  [mdl '/gate_2'], 'Position', pos(1350, cy + 305, 30, 40));
wire('Loop_2/1', 'gate_2/1');  wire('En_2/1', 'gate_2/2');  wire('gate_2/1', 'To_q2/1');
pw = [600 600 120 120];  en = [1 0 1 0];  td = zeros(4, 9);
for k = 1:4
    set_param([mdl '/Load'], 'consumed_power', num2str(pw(k)));  start(1.02*pw(k)/200);
    set_param([mdl '/En_2'], 'Value', num2str(en(k)));  set_param([mdl '/share'], 'Gain', num2str(1/(1 + en(k))));
    out_ = sim(mdl);  r = g4_numbers(out_);  g4.shed{k} = r;  x = line_(out_);
    td(k, :) = [pw(k), 1 + en(k), x([1 4 6 7]), round(r.iL1max, 2), x([8 9])];
end
disp(array2table(td, 'VariableNames', {'P_out', 'Phases', 'P_in', 'THD', 'I1_mean', 'I2_mean', 'Peak_1', 'Ripple_rms', 'IC_rms'}));
set_param([mdl '/Load'], 'consumed_power', '600');  start(3.05);
set_param([mdl '/En_2'], 'Value', '1');  set_param([mdl '/share'], 'Gain', '0.5');

%% Step 10: your own blocks with a mask, and a 4-channel Scope
for q = 1:2
    n = num2str(q);  names = strcat({'L', 'I_L', 'PS_iL', 'Q', 'D', 'S2PS_q'}, {n, n, n, n, num2str(4 + q), n});
    h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
    Simulink.BlockDiagram.createSubsystem(h);    % same as selecting them and pressing Ctrl+G
    set_param([mdl '/Subsystem'], 'Name', ['Boost_Phase_' n]);
    stage = [mdl '/Boost_Phase_' n];
    old = {'Inport', 'Outport', 'PMIOPort'};  new = {{'gate'}, {'iL'}, {'rect_plus', 'bus_plus', 'minus'}};
    for k = 1:3
        c = sort(find_system(stage, 'SearchDepth', 1, 'BlockType', old{k}));
        for j = 1:numel(c), set_param(c{j}, 'Name', new{k}{j}); end
    end
    m = Simulink.Mask.create(stage);             % same as Ctrl+M
    m.addParameter('Type', 'edit', 'Name', 'L_uH', 'Prompt', 'Choke [uH]', 'Value', '600');
    m.addParameter('Type', 'edit', 'Name', 'R_on_mOhm', 'Prompt', 'Transistor on-resistance [mOhm]', 'Value', '150');
    set_param([stage '/L' n], 'l', 'L_uH*1e-6');  set_param([stage '/Q' n], 'Rds', 'R_on_mOhm*1e-3');
end
add_block(SC, [mdl '/Scope'], 'Position', pos(1740, 780, 50, 200));
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');  cfg.NumInputPorts = '4';  cfg.LayoutDimensions = [4 1];
ch = {'v', 'iL1', 'iL2', 'vo'};
for k = 1:4
    add_block(FR, sprintf('%s/CH%d', mdl, k), 'GotoTag', ch{k}, 'Position', pos(1600, 745 + 50*k, 50, 24));
    wire(sprintf('CH%d/1', k), sprintf('Scope/%d', k));
end
out_ = sim(mdl);  fprintf('Mask, 600 uH: ');  say(out_);  more(g4_numbers(out_));
for q = '12', set_param([mdl '/Boost_Phase_' q], 'L_uH', '300'); end
for q = '12', set_param([mdl '/Kp_' q], 'Gain', '0.0377');  set_param([mdl '/Ki_' q], 'Gain', '237'); end
out_ = sim(mdl);  fprintf('Mask, 300 uH: ');  say(out_);  more(g4_numbers(out_));
for q = '12', set_param([mdl '/Boost_Phase_' q], 'L_uH', '600');  set_param([mdl '/Kp_' q], 'Gain', '0.0754');  set_param([mdl '/Ki_' q], 'Gain', '474'); end

%% Step 11: a second small model: two complete converters on one bus, sharing by active droop
%   Each converter is its power balance: p = K_m*V_ea*(1 - cos(2*w*t)), i = p/v. Their set points differ by 2 V.
mdl = 'droop_bench';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);  open_system(mdl);
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');
CS = 'fl_lib/Electrical/Electrical Sources/Controlled Current Source';
ph = @(b, k) getfield(get_param([mdl '/' b], 'PortHandles'), 'Outport', {k});                      %#ok<GFLD>
logs = @(b, n) set_param(ph(b, 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', n);
S = 'AB';  vs = {'401', '399'};
for k = 1:2                                                              % power stages
    s = S(k);  y = 230*(k - 1);
    add_block(S2P, [mdl '/S2PS_' s], 'Unit', 'A', 'Position', pos(150, 100 + y, 20, 20));
    add_block(CS, [mdl '/Conv_' s], 'Position', pos(220, 90 + y, 40, 40));
    add_block('ee_lib/Passive/Capacitor', [mdl '/C_' s], 'Orientation', 'down', 'Position', pos(330, 90 + y, 20, 40), ...
        'c', '270e-6', 'r', '0.2', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '395');
    add_block('ee_lib/Passive/Resistor', [mdl '/Cable_' s], 'Position', pos(400, 50 + y, 40, 20), 'R', '0.05');
    add_block(IM, [mdl '/I_' s], 'Position', pos(490, 40 + y, 40, 40));
    add_block(P2S, [mdl '/PS_i' s], 'Unit', 'A', 'Position', pos(570, 10 + y, 30, 20));
    add_block(GO, [mdl '/To_i' s], 'GotoTag', ['i' s], 'Position', pos(630, 8 + y, 50, 24));
    add_block(FR, [mdl '/At_' s], 'GotoTag', ['c' s], 'Position', pos(70, 98 + y, 50, 24));
end
add_block('ee_lib/Passive/Constant Power Load', [mdl '/Load'], 'Orientation', 'down', 'Position', pos(700, 190, 20, 40), 'consumed_power', '600');
add_block(VM, [mdl '/V_bus'], 'Position', pos(780, 185, 40, 50));
add_block(P2S, [mdl '/PS_v'], 'Unit', 'V', 'Position', pos(850, 280, 30, 20));
add_block(GO, [mdl '/To_v'], 'GotoTag', 'v', 'Position', pos(910, 278, 50, 24));
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], 'Position', pos(615, 420, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(700, 425, 60, 30));
for s = S
    wire(['At_' s '/1'], ['S2PS_' s '/1']);  wire(['S2PS_' s '/RConn 1'], ['Conv_' s '/RConn 1']);
    wire(['Conv_' s '/LConn 1'], ['C_' s '/LConn 1']);  wire(['C_' s '/LConn 1'], ['Cable_' s '/LConn 1']);
    wire(['Cable_' s '/RConn 1'], ['I_' s '/LConn 1']);  wire(['I_' s '/RConn 2'], 'Load/LConn 1');
    wire(['Conv_' s '/RConn 2'], ['C_' s '/RConn 1']);  wire(['C_' s '/RConn 1'], 'Load/RConn 1');
    wire(['I_' s '/RConn 1'], ['PS_i' s '/LConn 1']);  wire(['PS_i' s '/1'], ['To_i' s '/1']);
end
wire('Load/LConn 1', 'V_bus/LConn 1');  wire('Load/RConn 1', 'V_bus/RConn 2');
wire('Load/RConn 1', 'GND/LConn 1');  wire('Load/RConn 1', 'Solver/RConn 1');
wire('V_bus/RConn 1', 'PS_v/LConn 1');  wire('PS_v/1', 'To_v/1');
by = 540;
add_block(FR, [mdl '/In_v'], 'GotoTag', 'v', 'Position', pos(30, by + 338, 50, 24));
add_block('simulink/Continuous/Transfer Fcn', [mdl '/Sense_v'], 'Numerator', '[1]', 'Denominator', '[1e-4 1]', 'Position', pos(100, by + 330, 80, 40));
add_block(SAT, [mdl '/v_ok'], 'UpperLimit', '500', 'LowerLimit', '300', 'Position', pos(655, by + 385, 30, 30));
add_block(SW, [mdl '/Pulse'], 'Amplitude', '-1', 'Bias', '1', 'Frequency', '2*pi*100', 'Phase', 'pi/2', 'Position', pos(650, by + 335, 40, 30));
for k = 1:2                                                              % voltage loops
    s = S(k);  y = by + 160*(k - 1);
    add_block(K,  [mdl '/V_set_' s], 'Value', vs{k}, 'Position', pos(140, y - 5, 40, 30));
    add_block(A,  [mdl '/err_' s], 'Inputs', '+--', 'Position', pos(230, y - 10, 20, 100));
    add_block(G,  [mdl '/Kp_' s], 'Gain', '0.068', 'Position', pos(290, y - 5, 50, 30));
    add_block(G,  [mdl '/Ki_' s], 'Gain', '1.07', 'Position', pos(290, y + 45, 50, 30));
    add_block(IN, [mdl '/Int_' s], 'InitialCondition', '3', 'LimitOutput', 'on', 'UpperSaturationLimit', '4', 'LowerSaturationLimit', '0', 'Position', pos(370, y + 45, 30, 30));
    add_block(A,  [mdl '/pi_' s], 'Inputs', '++', 'Position', pos(440, y - 5, 20, 80));
    add_block('simulink/Continuous/Transfer Fcn', [mdl '/pole_' s], 'Numerator', '[1]', 'Denominator', '[1/(2*pi*40) 1]', 'Position', pos(490, y + 15, 100, 40));
    add_block(SAT, [mdl '/V_ea_' s], 'UpperLimit', '4', 'LowerLimit', '0', 'Position', pos(620, y + 20, 30, 30));
    add_block(G,  [mdl '/K_m_' s], 'Gain', '100', 'Position', pos(680, y + 20, 50, 30));
    add_block(X,  [mdl '/i_' s], 'Inputs', '**/', 'Position', pos(780, y + 10, 30, 70));
    add_block(GO, [mdl '/To_' s], 'GotoTag', ['c' s], 'Position', pos(850, y + 33, 50, 24));
    add_block(G,  [mdl '/I_est_' s], 'Gain', '100/400', 'Orientation', 'left', 'Position', pos(560, y + 90, 60, 30));
    add_block(G,  [mdl '/R_d_' s], 'Gain', '0', 'Orientation', 'left', 'Position', pos(440, y + 90, 60, 30));
    c = strrep({'V_set_#/1','err_#/1';  'Sense_v/1','err_#/2';  'R_d_#/1','err_#/3';  'err_#/1','Kp_#/1';  'err_#/1','Ki_#/1';  'Ki_#/1','Int_#/1';  'Kp_#/1','pi_#/1'; ...
        'Int_#/1','pi_#/2';  'pi_#/1','pole_#/1';  'pole_#/1','V_ea_#/1';  'V_ea_#/1','K_m_#/1';  'K_m_#/1','i_#/1';  'Pulse/1','i_#/2';  'v_ok/1','i_#/3'; ...
        'i_#/1','To_#/1';  'V_ea_#/1','I_est_#/1';  'I_est_#/1','R_d_#/1'}, '#', s);
    if k == 1, wire('In_v/1', 'Sense_v/1');  wire('Sense_v/1', 'v_ok/1'); end
    for j = 1:size(c, 1), wire(c{j,1}, c{j,2}); end
end
sx = 1080;  from = {'iA', 'iB', 'v'};                                    % means over 10 ms, and a Scope
for k = 1:3, add_block(FR, [mdl '/M_' from{k}], 'GotoTag', from{k}, 'Position', pos(sx, 60 + 60*(k - 1), 50, 24)); end
add_block(MX, [mdl '/three'], 'Inputs', '3', 'Position', pos(sx + 90, 50, 6, 165));
add_block(IN, [mdl '/Area'], 'Position', pos(sx + 130, 118, 30, 30));
add_block('simulink/Continuous/Transport Delay', [mdl '/ago'], 'DelayTime', '0.01', 'Position', pos(sx + 190, 160, 40, 30));
add_block(A,  [mdl '/Rise'], 'Inputs', '+-', 'Position', pos(sx + 260, 115, 20, 80));
add_block(G,  [mdl '/by_T'], 'Gain', '100', 'Position', pos(sx + 310, 140, 50, 30));
add_block(DX, [mdl '/means'], 'Outputs', '3', 'Position', pos(sx + 400, 60, 6, 190));
sh = {'IA', 'IB', 'V'};
for k = 1:3, add_block(DS, [mdl '/Show_' sh{k}], 'Position', pos(sx + 470, 75 + 65*(k - 1), 90, 30)); end
add_block(SC, [mdl '/Scope'], 'Position', pos(sx + 470, 300, 50, 120));
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');  cfg.NumInputPorts = '3';  cfg.LayoutDimensions = [3 1];
conn = {'M_iA/1','three/1';  'M_iB/1','three/2';  'M_v/1','three/3';  'three/1','Area/1';  'Area/1','Rise/1';  'Area/1','ago/1';  'ago/1','Rise/2'; ...
        'Rise/1','by_T/1';  'by_T/1','means/1';  'means/1','Show_IA/1';  'means/2','Show_IB/1';  'means/3','Show_V/1'; ...
        'means/1','Scope/1';  'means/2','Scope/2';  'means/3','Scope/3'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
for k = 1:3, set_param(ph('means', k), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', sh{k}); end
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '4', 'MaxStep', '5e-4', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
get_ = @(o, n) o.logsout.getElement(n).Values;
Rd = [0 5 10 20];  te = zeros(4, 7);
for k = 1:4
    for s = S, set_param([mdl '/R_d_' s], 'Gain', num2str(Rd(k))); end
    out_ = sim(mdl);  q = [get_(out_, 'IA').Data(end), get_(out_, 'IB').Data(end), get_(out_, 'V').Data(end)];
    g4.droop{k} = struct('Rd', Rd(k), 't', get_(out_, 'IA').Time, 'IA', get_(out_, 'IA').Data, 'IB', get_(out_, 'IB').Data, 'V', get_(out_, 'V').Data);
    te(k, :) = [Rd(k), round(q(1), 3), round(q(2), 3), round(q(1) - q(2), 3), round(q(1:2)*q(3)), round(q(3), 1)];
end
disp(array2table(te, 'VariableNames', {'R_droop', 'I_A', 'I_B', 'Difference', 'P_A', 'P_B', 'V_bus'}));
for s = S, set_param([mdl '/R_d_' s], 'Gain', '10'); end
set_param([mdl '/Load'], 'consumed_power', '300');                       % the same converters at half load
out_ = sim(mdl);  fprintf('Half load, 10 ohm: Show_IA %.3f A, Show_IB %.3f A, Show_V %.1f V\n', get_(out_, 'IA').Data(end), get_(out_, 'IB').Data(end), get_(out_, 'V').Data(end));
set_param([mdl '/Load'], 'consumed_power', '600');
