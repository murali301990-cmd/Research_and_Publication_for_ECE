%% 3 kW totem-pole PFC: the tested steps behind the PDF guide
% The guide PFC_3kW_TotemPole_HandsOn_RevA.html builds this model with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (tested in R2026b).

%% Step 0: predict the result with hand formulas
Vo = 400;  Po = 3000;  fs = 100e3;  fl = 50;  L = 150e-6;  C = 1100e-6;
Vac = [180 230 264];
I = Po./(0.98*Vac);  Ipk = sqrt(2)*I;
D = 1 - sqrt(2)*Vac/Vo;                                  % duty of the boost switch at the line peak
dI = sqrt(2)*Vac.*D/(L*fs);                              % choke ripple at the line peak
disp(array2table([Vac; round(I, 2); round(Ipk, 2); round(D, 3); round(dI, 2); round(Ipk + dI/2, 2)].', ...
    'VariableNames', {'V_ac', 'I_rms_A', 'I_peak_A', 'Duty', 'Ripple_A', 'Choke_peak_A'}));
fprintf('Largest ripple %.2f A at 200 V\n', Vo/(4*L*fs));
fprintf('Bus ripple %.1f V peak to peak, hold-up to 320 V %.1f ms\n', Po/(2*pi*fl*C*Vo), C*(Vo^2 - 320^2)/(2*Po)*1e3);
fprintf('Current loop: Kp %.2f V/A, Ki %.0f V/(A s)\n', 2*pi*6e3*L, (2*pi*6e3)*L*2*pi*600);

%% Step 1: make a new, empty model
mdl = 'pfc_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: the power stage
MOS = find_system(['ee_lib/Semiconductors &' NL 'Converters'], 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^MOSFET\s*\(Ideal');
MOS = MOS{1};
fast = {'Rds', '0.04', 'Vth', '6', 'diode_Vf', '3', 'diode_Ron', '0.02', 'Goff', '1e-7', 'diode_Goff', '1e-7'};
slow = {'Rds', '0.02', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.005', 'Goff', '1e-7', 'diode_Goff', '1e-7'};
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_ac'], 'Orientation', 'down', 'Position', pos(60, 300, 40, 40), ...
    'ac_voltage', '230*sqrt(2)', 'ac_frequency', '50');
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_L_meter'], 'Position', pos(170, 235, 40, 40));
add_block('ee_lib/Passive/Inductor', [mdl '/L1'], 'Position', pos(290, 245, 50, 20), 'l', '150e-6', 'r', '0.02');
add_block(MOS, [mdl '/Q1'], 'Position', pos(480, 120, 40, 50), fast{:});
add_block(MOS, [mdl '/Q2'], 'Position', pos(480, 380, 40, 50), fast{:});
add_block(MOS, [mdl '/Q3'], 'Position', pos(720, 120, 40, 50), slow{:});
add_block(MOS, [mdl '/Q4'], 'Position', pos(720, 380, 40, 50), slow{:});
add_block('ee_lib/Passive/Capacitor', [mdl '/C_bus'], 'Orientation', 'down', 'Position', pos(900, 250, 20, 40), ...
    'c', '1100e-6', 'r', '0.05', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '325');
add_block('ee_lib/Passive/Resistor', [mdl '/R_load'], 'Orientation', 'down', 'Position', pos(1000, 250, 20, 40), 'R', '53.33');
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], 'Position', pos(885, 540, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(960, 540, 60, 30));
for k = 1:4
    xy = {[380 135], [380 395], [620 135], [620 395]};
    add_block('nesl_utility/Simulink-PS Converter', sprintf('%s/S2PS_%d', mdl, k), 'Position', pos(xy{k}(1), xy{k}(2), 20, 20));
end
wire('V_ac/LConn 1',      'I_L_meter/LConn 1');   % line -> meter -> choke -> middle of the fast leg
wire('I_L_meter/RConn 2', 'L1/LConn 1');
wire('L1/RConn 1',        'Q1/RConn 2');
wire('Q1/RConn 2',        'Q2/RConn 1');
wire('Q3/RConn 2',        'Q4/RConn 1');
wire('V_ac/RConn 1',      'Q4/RConn 1');          % neutral -> middle of the slow leg
wire('Q1/RConn 1',        'Q3/RConn 1');          % +400 V rail
wire('Q3/RConn 1',        'C_bus/LConn 1');
wire('C_bus/LConn 1',     'R_load/LConn 1');
wire('Q2/RConn 2',        'Q4/RConn 2');          % 0 V rail
wire('Q4/RConn 2',        'C_bus/RConn 1');
wire('C_bus/RConn 1',     'R_load/RConn 1');
wire('C_bus/RConn 1',     'GND/LConn 1');
wire('C_bus/RConn 1',     'Solver/RConn 1');
wire('S2PS_1/RConn 1', 'Q1/LConn 1');
wire('S2PS_2/RConn 1', 'Q2/LConn 1');
wire('S2PS_3/RConn 1', 'Q3/LConn 1');
wire('S2PS_4/RConn 1', 'Q4/LConn 1');

%% Step 3: meters, signal names and scopes
VM  = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
P2S = 'nesl_utility/PS-Simulink Converter';  LOG = 'simulink/Sinks/To Workspace';
GO  = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';
add_block(VM, [mdl '/V_ac_meter'], 'Position', pos(170, 390, 40, 50));
add_block(VM, [mdl '/V_bus_meter'], 'Position', pos(1100, 245, 40, 50));
wire('V_ac/LConn 1',  'V_ac_meter/LConn 1');   wire('V_ac/RConn 1',  'V_ac_meter/RConn 2');
wire('R_load/LConn 1', 'V_bus_meter/LConn 1'); wire('R_load/RConn 1', 'V_bus_meter/RConn 2');
names = {'v', 'i', 'vo'};  units = {'V', 'A', 'V'};
from  = {'V_ac_meter/RConn 1', 'I_L_meter/RConn 1', 'V_bus_meter/RConn 1'};
at_xy = {[250 480], [250 170], [1180 330]};
for k = 1:3
    n = names{k};  x = at_xy{k}(1);  y = at_xy{k}(2);
    add_block(P2S, [mdl '/PS_' n], 'Unit', units{k}, 'Position', pos(x, y, 30, 20));
    add_block(GO,  [mdl '/To_' n], 'GotoTag', n, 'Position', pos(x + 70, y - 2, 50, 24));
    add_block(FR,  [mdl '/At_' n], 'GotoTag', n, 'Position', pos(1420, 100 + 60*k, 50, 24));
    add_block(LOG, [mdl '/Log_' n], 'VariableName', ['log_' n], 'SaveFormat', 'Timeseries', 'Position', pos(1540, 97 + 60*k, 60, 30));
end
wire('V_ac_meter/RConn 1',  'PS_v/LConn 1');   wire('PS_v/1',  'To_v/1');
wire('I_L_meter/RConn 1',   'PS_i/LConn 1');   wire('PS_i/1',  'To_i/1');
wire('V_bus_meter/RConn 1', 'PS_vo/LConn 1');  wire('PS_vo/1', 'To_vo/1');
wire('At_v/1',  'Log_v/1');
wire('At_i/1',  'Log_i/1');
wire('At_vo/1', 'Log_vo/1');

%% Step 4: first run with all gates off: a plain diode rectifier
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '0.1', 'MaxStep', '20e-6', 'RelTol', '1e-6');
Tl    = 0.02;                                                       % one line cycle
tail  = @(ts, T) timeseries(ts.Data(ts.Time >= ts.Time(end) - T), ts.Time(ts.Time >= ts.Time(end) - T));
cyc   = @(o) deal(tail(o.log_v, Tl), tail(o.log_i, Tl), tail(o.log_vo, Tl));
out = sim(mdl);
[v, i, vo] = cyc(out);
[P, Irms, pf, H] = pfc_power(out, Tl);
fprintf('Gates off: P %.0f W, I_rms %.1f A, highest I_L %.0f A, power factor %.2f\n', P, Irms, max(i.Data), pf);
fprintf('THD %.0f %%, bus %.0f to %.0f V, harmonic 3 %.1f A\n', 100*norm(H(2:40))/H(1), min(vo.Data), max(vo.Data), H(3));

%% Step 5: polarity, current loop and PWM, with a fixed current command
A = 'simulink/Math Operations/Add';  G = 'simulink/Math Operations/Gain';  X = 'simulink/Math Operations/Product';
K = 'simulink/Sources/Constant';  RL = 'simulink/Discontinuities/Relay';  UD = 'simulink/Discrete/Unit Delay';
DI = 'simulink/Discrete/Discrete-Time Integrator';  SAT = 'simulink/Discontinuities/Saturation';
low = @(x, y, w, h) pos(x, y + 160, w, h);
add_block(FR, [mdl '/In_v'], 'GotoTag', 'v', 'Position', low(40, 1000, 50, 24));
add_block(FR, [mdl '/In_i'], 'GotoTag', 'i', 'Position', low(40, 900, 50, 24));
add_block(UD, [mdl '/Sample_v'], 'SampleTime', '1e-5', 'Position', low(130, 995, 40, 34));
add_block(UD, [mdl '/Sample_i'], 'SampleTime', '1e-5', 'Position', low(130, 895, 40, 34));
add_block(K,  [mdl '/g_fixed'], 'Value', '0.058', 'Position', low(130, 780, 50, 30));
add_block(X,  [mdl '/i_ref'], 'Position', low(240, 790, 30, 50));
add_block(A,  [mdl '/i_error'], 'Inputs', '+-', 'Position', low(330, 805, 20, 60));
add_block(G,  [mdl '/Kp_i'], 'Gain', '5.65', 'Position', low(400, 790, 50, 30));
add_block(DI, [mdl '/Ki_i'], 'gainval', '21300', 'SampleTime', '1e-5', 'Position', low(405, 850, 40, 40));
add_block(A,  [mdl '/v_mid'], 'Inputs', '--+', 'Position', low(520, 800, 20, 110));
add_block(G,  [mdl '/by_Vo'], 'Gain', '1/400', 'Position', low(580, 840, 60, 30));
add_block(RL, [mdl '/Gate_4'], 'OnSwitchValue', '10', 'OffSwitchValue', '10', 'OnOutputValue', '15', 'OffOutputValue', '0', 'Position', low(400, 980, 40, 30));
add_block(RL, [mdl '/Gate_3'], 'OnSwitchValue', '-10', 'OffSwitchValue', '-10', 'OnOutputValue', '0', 'OffOutputValue', '15', 'Position', low(400, 1050, 40, 30));
add_block(G,  [mdl '/negative'], 'Gain', '1/15', 'Position', low(560, 1050, 50, 30));
add_block(A,  [mdl '/d_high'], 'Inputs', '++', 'Position', low(700, 845, 20, 60));
add_block(SAT, [mdl '/d_limit'], 'UpperLimit', '1', 'LowerLimit', '0', 'Position', low(760, 860, 30, 30));
add_block(['simulink/Sources/Repeating' NL 'Sequence'], [mdl '/Carrier'], 'rep_seq_t', '[0 5e-6 1e-5]', 'rep_seq_y', '[0 1 0]', 'Position', low(755, 930, 40, 30));
add_block(A,  [mdl '/compare'], 'Inputs', '+-', 'Position', low(840, 865, 20, 80));
add_block(RL, [mdl '/PWM_1'], 'OnSwitchValue', '0.01', 'OffSwitchValue', '0.01', 'OnOutputValue', '15', 'OffOutputValue', '0', 'Position', low(910, 850, 40, 30));
add_block(RL, [mdl '/PWM_2'], 'OnSwitchValue', '-0.01', 'OffSwitchValue', '-0.01', 'OnOutputValue', '0', 'OffOutputValue', '15', 'Position', low(910, 930, 40, 30));
add_block(A,  [mdl '/slow_on'], 'Inputs', '++', 'Position', low(560, 980, 20, 50));
add_block(G,  [mdl '/enable'], 'Gain', '1/15', 'Position', low(620, 990, 50, 30));
add_block(X,  [mdl '/Gate_1'], 'Position', low(1010, 850, 30, 40));
add_block(X,  [mdl '/Gate_2'], 'Position', low(1010, 930, 30, 40));
gx = {[1110 858], [1110 938], [1110 1053], [1110 993]};  sx = {[300 133], [300 393], [560 133], [560 393]};
for k = 1:4
    add_block(GO, sprintf('%s/To_g%d', mdl, k), 'GotoTag', sprintf('g%d', k), 'Position', low(gx{k}(1), gx{k}(2), 50, 24));
    add_block(FR, sprintf('%s/At_g%d', mdl, k), 'GotoTag', sprintf('g%d', k), 'Position', pos(sx{k}(1), sx{k}(2), 40, 24));
end
conn = {'In_v/1','Sample_v/1';  'In_i/1','Sample_i/1';  'g_fixed/1','i_ref/1';  'Sample_v/1','i_ref/2'; ...
        'i_ref/1','i_error/1';  'Sample_i/1','i_error/2';  'i_error/1','Kp_i/1';  'i_error/1','Ki_i/1'; ...
        'Kp_i/1','v_mid/1';  'Ki_i/1','v_mid/2';  'Sample_v/1','v_mid/3';  'v_mid/1','by_Vo/1'; ...
        'Sample_v/1','Gate_4/1';  'Sample_v/1','Gate_3/1';  'Gate_3/1','negative/1'; ...
        'by_Vo/1','d_high/1';  'negative/1','d_high/2';  'd_high/1','d_limit/1';  'd_limit/1','compare/1'; ...
        'Carrier/1','compare/2';  'compare/1','PWM_1/1';  'compare/1','PWM_2/1'; ...
        'Gate_4/1','slow_on/1';  'Gate_3/1','slow_on/2';  'slow_on/1','enable/1'; ...
        'PWM_1/1','Gate_1/1';  'enable/1','Gate_1/2';  'PWM_2/1','Gate_2/1';  'enable/1','Gate_2/2'; ...
        'Gate_1/1','To_g1/1';  'Gate_2/1','To_g2/1';  'Gate_3/1','To_g3/1';  'Gate_4/1','To_g4/1'; ...
        'At_g1/1','S2PS_1/1';  'At_g2/1','S2PS_2/1';  'At_g3/1','S2PS_3/1';  'At_g4/1','S2PS_4/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
set_param([mdl '/C_bus'], 'vc', '400');
set_param(mdl, 'StopTime', '0.04', 'MaxStep', '2e-7');
out = sim(mdl);
[v, i, vo] = cyc(out);
[P, Irms, pf, H] = pfc_power(out, Tl);
fprintf('PWM on: P %.0f W, I_rms %.2f A, highest I_L %.1f A, power factor %.4f\n', P, Irms, max(i.Data), pf);
fprintf('THD %.2f %%, bus %.1f to %.1f V\n', 100*norm(H(2:40))/H(1), min(vo.Data), max(vo.Data));

%% Step 6: the voltage loop sets the current command
ZH = 'simulink/Discrete/Zero-Order Hold';  IN = 'simulink/Continuous/Integrator';
delete_line(mdl, 'g_fixed/1', 'i_ref/1');
delete_block([mdl '/g_fixed']);
add_block(FR, [mdl '/In_g'], 'GotoTag', 'g', 'Position', pos(130, 943, 50, 24));
add_block(FR, [mdl '/In_vo'], 'GotoTag', 'vo', 'Position', pos(40, 688, 50, 24));
add_block(UD, [mdl '/Sample_vo'], 'SampleTime', '1e-5', 'InitialCondition', '400', 'Position', pos(120, 683, 40, 34));
add_block(ZH, [mdl '/Hold_vo'], 'SampleTime', '0.01', 'Position', pos(180, 683, 40, 34));
add_block(K,  [mdl '/V_set'], 'Value', '400', 'Position', pos(130, 625, 40, 30));
add_block(A,  [mdl '/vo_error'], 'Inputs', '+-', 'Position', pos(240, 635, 20, 70));
add_block(G,  [mdl '/Kp_v'], 'Gain', '22', 'Position', pos(320, 625, 50, 30));
add_block(DI, [mdl '/Ki_v'], 'gainval', '440', 'SampleTime', '0.01', 'InitialCondition', '3020', 'Position', pos(325, 680, 40, 40));
add_block(A,  [mdl '/P_ref'], 'Inputs', '++', 'Position', pos(430, 640, 20, 70));
add_block(SAT, [mdl '/P_limit'], 'UpperLimit', '4000', 'LowerLimit', '0', 'Position', pos(500, 660, 30, 30));
add_block(X,  [mdl '/v_sq'], 'Position', pos(240, 805, 30, 40));
add_block(A,  [mdl '/lag1_in'], 'Inputs', '+-', 'Position', pos(320, 805, 20, 50));
add_block(G,  [mdl '/lag1_w'], 'Gain', '62.8', 'Position', pos(370, 815, 40, 30));
add_block(IN, [mdl '/lag1'], 'InitialCondition', '230^2', 'Position', pos(440, 815, 30, 30));
add_block(A,  [mdl '/lag2_in'], 'Inputs', '+-', 'Position', pos(520, 805, 20, 50));
add_block(G,  [mdl '/lag2_w'], 'Gain', '62.8', 'Position', pos(570, 815, 40, 30));
add_block(IN, [mdl '/lag2'], 'InitialCondition', '230^2', 'Position', pos(640, 815, 30, 30));
add_block(ZH, [mdl '/Sample_V2'], 'SampleTime', '0.01', 'Position', pos(710, 813, 40, 34));
add_block(X,  [mdl '/g'], 'Inputs', '*/', 'Position', pos(810, 660, 30, 60));
add_block(GO, [mdl '/To_g'], 'GotoTag', 'g', 'Position', pos(890, 678, 50, 24));
conn = {'In_vo/1','Sample_vo/1';  'V_set/1','vo_error/1';  'Sample_vo/1','Hold_vo/1';  'Hold_vo/1','vo_error/2'; ...
        'vo_error/1','Kp_v/1';  'vo_error/1','Ki_v/1';  'Kp_v/1','P_ref/1';  'Ki_v/1','P_ref/2'; ...
        'P_ref/1','P_limit/1';  'P_limit/1','g/1';  'Sample_v/1','v_sq/1';  'Sample_v/1','v_sq/2'; ...
        'v_sq/1','lag1_in/1';  'lag1/1','lag1_in/2';  'lag1_in/1','lag1_w/1';  'lag1_w/1','lag1/1'; ...
        'lag1/1','lag2_in/1';  'lag2/1','lag2_in/2';  'lag2_in/1','lag2_w/1';  'lag2_w/1','lag2/1'; ...
        'lag2/1','Sample_V2/1';  'Sample_V2/1','g/2';  'g/1','To_g/1';  'In_g/1','i_ref/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
set_param(mdl, 'StopTime', '0.1');
out = sim(mdl);
[v, i, vo] = cyc(out);
[P, Irms, pf, H] = pfc_power(out, Tl);
mean_of = @(ts) trapz(ts.Time, ts.Data)/(ts.Time(end) - ts.Time(1));
fprintf('Both loops: average bus %.1f V, bus %.1f to %.1f V, ripple %.1f V\n', mean_of(vo), min(vo.Data), max(vo.Data), max(vo.Data) - min(vo.Data));
fprintf('Input %.0f W, %.2f A, highest I_L %.1f A, power factor %.4f, THD %.2f %%\n', P, Irms, max(i.Data), pf, 100*norm(H(2:40))/H(1));

%% Step 7: power meter and harmonic meter
SW = 'simulink/Sources/Sine Wave';
add_block(FR, [mdl '/M_v'],  'GotoTag', 'v',  'Position', pos(1300, 700, 50, 24));
add_block(FR, [mdl '/M_i'],  'GotoTag', 'i',  'Position', pos(1300, 760, 50, 24));
add_block(FR, [mdl '/M_vo'], 'GotoTag', 'vo', 'Position', pos(1300, 850, 50, 24));
add_block(X,  [mdl '/p_in'], 'Position', pos(1410, 705, 30, 40));
add_block(X,  [mdl '/i_sq'], 'Position', pos(1410, 765, 30, 40));
add_block(X,  [mdl '/vo_sq'], 'Position', pos(1410, 842, 30, 40));
add_block(G,  [mdl '/by_R'], 'Gain', '1/53.33', 'Position', pos(1470, 847, 60, 30));
add_block(IN, [mdl '/E_in'],  'Position', pos(1560, 710, 30, 30));
add_block(IN, [mdl '/Q_i'],   'Position', pos(1560, 770, 30, 30));
add_block(IN, [mdl '/E_out'], 'Position', pos(1560, 847, 30, 30));
add_block(GO, [mdl '/To_is'], 'GotoTag', 'is', 'Position', pos(200, 1010, 40, 24));
add_block(FR, [mdl '/M_is'], 'GotoTag', 'is', 'Position', pos(1300, 975, 50, 24));
add_block(SW, [mdl '/sin_n'], 'Amplitude', '100', 'Frequency', '2*pi*50', 'Position', pos(1300, 920, 40, 30));
add_block(SW, [mdl '/cos_n'], 'Amplitude', '100', 'Frequency', '2*pi*50', 'Phase', 'pi/2', 'Position', pos(1300, 1025, 40, 30));
add_block(X,  [mdl '/x_sin'], 'Position', pos(1410, 930, 30, 40));
add_block(X,  [mdl '/x_cos'], 'Position', pos(1410, 1005, 30, 40));
add_block(IN, [mdl '/a_n'], 'Position', pos(1560, 935, 30, 30));
add_block(IN, [mdl '/b_n'], 'Position', pos(1560, 1010, 30, 30));
logs = {'E_in', 'Q_i', 'E_out', 'a_n', 'b_n'};  yy = [710 770 847 935 1010];
for k = 1:5
    add_block(LOG, [mdl '/Log_' logs{k}], 'VariableName', ['log_' logs{k}], 'SaveFormat', 'Timeseries', 'Position', pos(1650, yy(k), 60, 30));
end
conn = {'M_v/1','p_in/1';  'M_i/1','p_in/2';  'M_i/1','i_sq/1';  'M_i/1','i_sq/2';  'M_vo/1','vo_sq/1';  'M_vo/1','vo_sq/2'; ...
        'vo_sq/1','by_R/1';  'p_in/1','E_in/1';  'i_sq/1','Q_i/1';  'by_R/1','E_out/1'; ...
        'Sample_i/1','To_is/1';  'sin_n/1','x_sin/1';  'M_is/1','x_sin/2';  'M_is/1','x_cos/1';  'cos_n/1','x_cos/2'; ...
        'x_sin/1','a_n/1';  'x_cos/1','b_n/1'; ...
        'E_in/1','Log_E_in/1';  'Q_i/1','Log_Q_i/1';  'E_out/1','Log_E_out/1';  'a_n/1','Log_a_n/1';  'b_n/1','Log_b_n/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
rise = @(ts) ts.Data(end) - interp1(ts.Time, ts.Data, ts.Time(end) - Tl);     % growth in the last line cycle
hn   = @(o) hypot(rise(o.log_a_n), rise(o.log_b_n))/sqrt(2);                  % RMS value of harmonic n
out = sim(mdl);
Ein = rise(out.log_E_in);  Qi = rise(out.log_Q_i);  Eout = rise(out.log_E_out);
fprintf('Scope_E_in rises %.2f J, Scope_E_out rises %.2f J, Scope_Q_i rises %.3f A2s\n', Ein, Eout, Qi);
fprintf('P_in %.0f W, I_rms %.2f A, power factor %.3f, P_out %.0f W, efficiency %.1f %%\n', Ein/Tl, sqrt(Qi/Tl), Ein/Tl/(230*sqrt(Qi/Tl)), Eout/Tl, 100*Eout/Ein);
fprintf('n = 1: a %.2f A, b %.2f A, RMS %.2f A\n', rise(out.log_a_n), rise(out.log_b_n), hn(out));
nn = [3 5 7 9 11 13];  lim = [2.30 1.14 0.77 0.40 0.33 0.21];  hh = 0*nn;
for k = 1:6
    set_param([mdl '/sin_n'], 'Frequency', sprintf('2*pi*%d', 50*nn(k)));
    set_param([mdl '/cos_n'], 'Frequency', sprintf('2*pi*%d', 50*nn(k)));
    out = sim(mdl);  hh(k) = hn(out);
end
disp(array2table([nn; round(hh, 3); lim].', 'VariableNames', {'n', 'Measured_A', 'Limit_A'}));
H = pfc_harmonics(out.log_i, Tl);
lims = inf(1, 40);  lims(3:2:13) = lim;  lims(15:2:39) = 0.15*15./(15:2:39);  lims([2 4 6]) = [1.08 0.43 0.30];  lims(8:2:40) = 0.23*8./(8:2:40);
[r, kr] = max(H(2:40)./lims(2:40));
fprintf('All harmonics 2 to 40: closest to its limit is n = %d, at %.0f %% of the limit. THD %.2f %%\n', kr + 1, 100*r, 100*norm(H(2:40))/H(1));
set_param([mdl '/sin_n'], 'Frequency', '2*pi*50');  set_param([mdl '/cos_n'], 'Frequency', '2*pi*50');

%% Step 8: experiments - line voltage, load, and a voltage loop that is too nervous
ta = zeros(3, 6);  V3 = [180 230 264];
for k = 1:3
    set_param([mdl '/V_ac'], 'ac_voltage', sprintf('%d*sqrt(2)', V3(k)));
    set_param([mdl '/lag1'], 'InitialCondition', sprintf('%d^2', V3(k)));
    set_param([mdl '/lag2'], 'InitialCondition', sprintf('%d^2', V3(k)));
    out = sim(mdl);  [P, Irms, pf, H] = pfc_power(out, Tl);  [~, i, ~] = cyc(out);
    ta(k, :) = [V3(k), round(P), round(Irms, 2), round(max(i.Data), 1), round(pf, 3), round(100*norm(H(2:40))/H(1), 1)];
end
disp(array2table(ta, 'VariableNames', {'V_ac', 'P_in_W', 'I_rms_A', 'Peak_I_L_A', 'PF', 'THD_pct'}));
set_param([mdl '/V_ac'], 'ac_voltage', '230*sqrt(2)');
set_param([mdl '/lag1'], 'InitialCondition', '230^2');  set_param([mdl '/lag2'], 'InitialCondition', '230^2');
tb = zeros(4, 5);  PL = [3000 1500 750 300];
for k = 1:4
    set_param([mdl '/R_load'], 'R', sprintf('%.2f', 160000/PL(k)));
    set_param([mdl '/Ki_v'], 'InitialCondition', num2str(PL(k)));
    out = sim(mdl);  [P, Irms, pf, H] = pfc_power(out, Tl);
    tb(k, :) = [round(160000/PL(k), 2), PL(k), round(Irms, 2), round(pf, 3), round(100*norm(H(2:40))/H(1), 1)];
end
disp(array2table(tb, 'VariableNames', {'R_load_Ohm', 'P_out_W', 'I_rms_A', 'PF', 'THD_pct'}));
set_param([mdl '/R_load'], 'R', '53.33');  set_param([mdl '/Ki_v'], 'InitialCondition', '3020');
set_param([mdl '/Hold_vo'], 'SampleTime', '1e-5');  set_param([mdl '/Ki_v'], 'SampleTime', '1e-5');
out = sim(mdl);  [P, Irms, pf, H] = pfc_power(out, Tl);  out_nervous = out;
fprintf('Bus sampled every 10 us: harmonic 3 %.2f A, THD %.1f %%\n', H(3), 100*norm(H(2:40))/H(1));
set_param([mdl '/Hold_vo'], 'SampleTime', '0.01');  set_param([mdl '/Ki_v'], 'SampleTime', '0.01');

%% Step 9: the same converter written as an energy balance, and a load step
%   p_in = P_ref*(1 - cos(2*pi*100*t)),  p_load = V_o^2*G_load,  E = C*V_o^2/2,  dE/dt = p_in - p_load
add_block(K,  [mdl '/V_set_e'], 'Value', '400', 'Position', pos(40, 1415, 40, 30));
add_block(A,  [mdl '/error_e'], 'Inputs', '+-', 'Position', pos(130, 1425, 20, 70));
add_block(G,  [mdl '/Kp_e'], 'Gain', '22', 'Position', pos(200, 1415, 50, 30));
add_block(DI, [mdl '/Ki_e'], 'gainval', '440', 'SampleTime', '0.01', 'InitialCondition', '3000', 'Position', pos(205, 1470, 40, 40));
add_block(A,  [mdl '/P_ref_e'], 'Inputs', '++', 'Position', pos(310, 1430, 20, 70));
add_block(SAT, [mdl '/P_limit_e'], 'UpperLimit', '4000', 'LowerLimit', '0', 'Position', pos(370, 1450, 30, 30));
add_block(K,  [mdl '/one'], 'Value', '1', 'Position', pos(300, 1560, 30, 30));
add_block(SW, [mdl '/cos_2wt'], 'Amplitude', '1', 'Frequency', '2*pi*100', 'Phase', 'pi/2', 'Position', pos(300, 1620, 40, 30));
add_block(A,  [mdl '/shape'], 'Inputs', '+-', 'Position', pos(390, 1565, 20, 80));
add_block(X,  [mdl '/p_in_e'], 'Position', pos(470, 1460, 30, 50));
add_block(A,  [mdl '/p_C'], 'Inputs', '+-', 'Position', pos(550, 1470, 20, 70));
add_block(IN, [mdl '/Energy'], 'InitialCondition', '88', 'Position', pos(610, 1490, 30, 30));
add_block(G,  [mdl '/two_by_C'], 'Gain', '2/1100e-6', 'Position', pos(680, 1490, 70, 30));
add_block('simulink/Math Operations/Sqrt', [mdl '/V_o_e'], 'Position', pos(790, 1490, 30, 30));
add_block(K,  [mdl '/G_load'], 'Value', '1/53.33', 'Position', pos(680, 1600, 50, 30));
add_block(X,  [mdl '/p_load'], 'Orientation', 'left', 'Position', pos(780, 1580, 30, 50));
add_block(ZH, [mdl '/Sample_e'], 'SampleTime', '0.01', 'Orientation', 'left', 'Position', pos(560, 1690, 40, 34));
add_block(LOG, [mdl '/Log_eq'], 'VariableName', 'log_eq', 'SaveFormat', 'Timeseries', 'Position', pos(900, 1490, 60, 30));
conn = {'V_set_e/1','error_e/1';  'Sample_e/1','error_e/2';  'error_e/1','Kp_e/1';  'error_e/1','Ki_e/1'; ...
        'Kp_e/1','P_ref_e/1';  'Ki_e/1','P_ref_e/2';  'P_ref_e/1','P_limit_e/1';  'P_limit_e/1','p_in_e/1'; ...
        'one/1','shape/1';  'cos_2wt/1','shape/2';  'shape/1','p_in_e/2';  'p_in_e/1','p_C/1';  'p_load/1','p_C/2'; ...
        'p_C/1','Energy/1';  'Energy/1','two_by_C/1';  'two_by_C/1','V_o_e/1';  'two_by_C/1','p_load/1'; ...
        'G_load/1','p_load/2';  'V_o_e/1','Sample_e/1';  'V_o_e/1','Log_eq/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
[~, ~, vo] = cyc(out);  ve = tail(out.log_eq, Tl);
fprintf('Bus, Simscape %.1f to %.1f V, equations %.1f to %.1f V\n', min(vo.Data), max(vo.Data), min(ve.Data), max(ve.Data));
% Load steps: give the load its new value, and start the voltage loop at the old power.
P0 = [3000 1500 3000];  P1 = [1500 3000 300];  out_step = cell(1, 3);  tc = zeros(3, 6);
set_param(mdl, 'StopTime', '0.2');
for k = 1:3
    set_param([mdl '/R_load'], 'R', sprintf('%.2f', 160000/P1(k)));
    set_param([mdl '/G_load'], 'Value', sprintf('1/%.2f', 160000/P1(k)));
    set_param([mdl '/Ki_v'], 'InitialCondition', num2str(P0(k)));
    set_param([mdl '/Ki_e'], 'InitialCondition', num2str(P0(k)));
    out = sim(mdl);  out_step{k} = out;
    tc(k, :) = [P0(k) P1(k) round([min(out.log_vo.Data) max(out.log_vo.Data) min(out.log_eq.Data) max(out.log_eq.Data)])];
end
disp(array2table(tc, 'VariableNames', {'From_W', 'To_W', 'Lowest_V', 'Highest_V', 'Lowest_eq_V', 'Highest_eq_V'}));
set_param([mdl '/R_load'], 'R', '53.33');  set_param([mdl '/G_load'], 'Value', '1/53.33');
set_param([mdl '/Ki_v'], 'InitialCondition', '3020');  set_param(mdl, 'StopTime', '0.1');

%% Step 10: break it on purpose, then protect it
% a) The load falls to 300 W as in Step 9, now with over-voltage protection.
add_block(RL,  [mdl '/OVP'], 'OnSwitchValue', '430', 'OffSwitchValue', '410', 'OnOutputValue', '0', 'OffOutputValue', '1', 'Position', pos(710, 575, 40, 30));
set_param([mdl '/g'], 'Inputs', '*/*');
wire('Sample_vo/1', 'OVP/1');
wire('OVP/1', 'g/3');
set_param([mdl '/R_load'], 'R', '533.33');  set_param([mdl '/Ki_v'], 'InitialCondition', '3000');  set_param(mdl, 'StopTime', '0.2');
out = sim(mdl);  out_ovp = out;
fprintf('3000 W to 300 W with over-voltage protection: highest bus %.0f V\n', max(out.log_vo.Data));
% b) Full load again. The slow leg gets its gate signals 20 us late.
set_param([mdl '/R_load'], 'R', '53.33');  set_param([mdl '/Ki_v'], 'InitialCondition', '3020');
set_param(mdl, 'StopTime', '0.06');
delete_line(mdl, 'At_g3/1', 'S2PS_3/1');  delete_line(mdl, 'At_g4/1', 'S2PS_4/1');
TD = 'simulink/Continuous/Transport Delay';
add_block(TD, [mdl '/Late_3'], 'DelayTime', '20e-6', 'Position', pos(640, 60, 40, 30));
add_block(TD, [mdl '/Late_4'], 'DelayTime', '20e-6', 'Position', pos(640, 450, 40, 30));
wire('At_g3/1', 'Late_3/1');  wire('Late_3/1', 'S2PS_3/1');
wire('At_g4/1', 'Late_4/1');  wire('Late_4/1', 'S2PS_4/1');
out = sim(mdl);  [~, i, ~] = cyc(out);
fprintf('Slow leg 20 us late, pause of 10 V kept: highest current %.1f A\n', max(abs(i.Data)));
for k = 3:4
    set_param(sprintf('%s/Gate_%d', mdl, k), 'OnSwitchValue', '0', 'OffSwitchValue', '0');
end
out = sim(mdl);  out_late = out;  [~, i, ~] = cyc(out);
fprintf('Slow leg 20 us late, no pause: highest current %.1f A\n', max(abs(i.Data)));
set_param([mdl '/Gate_3'], 'OnSwitchValue', '-10', 'OffSwitchValue', '-10');
set_param([mdl '/Gate_4'], 'OnSwitchValue', '10', 'OffSwitchValue', '10');

%% Step 11: turn the power stage into your own masked block; 4-channel Scope
set_param([mdl '/Late_3'], 'DelayTime', '0');  set_param([mdl '/Late_4'], 'DelayTime', '0');   % repair the fault
set_param(mdl, 'StopTime', '0.1');
names = {'Q1', 'Q2', 'Q3', 'Q4', 'L1', 'S2PS_1', 'S2PS_2', 'S2PS_3', 'S2PS_4', 'Late_3', 'Late_4'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'Totem_Pole_Stage');
stage = [mdl '/Totem_Pole_Stage'];
gates = {'g1', 'g3', 'g2', 'g4'};  ports = {'bus_plus', 'line', 'bus_minus', 'neutral'};
in = get_param(find_system(stage, 'SearchDepth', 1, 'BlockType', 'Inport'), 'Handle');  in = [in{:}];
no = str2double(get_param(in, 'Port'));
for k = 1:4                                      % clear port names, in the order in which Simulink made them
    set_param(in(no == k), 'Name', gates{k});
    set_param(sprintf('%s/Conn%d', stage, k), 'Name', ports{k});
end
for k = 1:4, set_param(sprintf('%s/g%d', stage, k), 'Port', num2str(k)); end
set_param([stage '/bus_plus'], 'Side', 'Right');  set_param([stage '/bus_minus'], 'Side', 'Right');
set_param(stage, 'Position', pos(560, 130, 170, 290));       % tidy spot for the new block
for k = 1:4, set_param(sprintf('%s/At_g%d', mdl, k), 'Position', pos(470, 135 + 48*(k - 1), 40, 24)); end
m = Simulink.Mask.create(stage);                 % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'L_uH', 'Prompt', 'Choke [uH]', 'Value', '150');
m.addParameter('Type', 'edit', 'Name', 'R_fast_mOhm', 'Prompt', 'Fast switch on-resistance [mOhm]', 'Value', '40');
set_param([stage '/L1'], 'l', 'L_uH*1e-6');      % inside the block, use the names
set_param([stage '/Q1'], 'Rds', 'R_fast_mOhm*1e-3');  set_param([stage '/Q2'], 'Rds', 'R_fast_mOhm*1e-3');
add_block(GO, [mdl '/To_P'], 'GotoTag', 'P', 'Position', pos(600, 720, 50, 24));
tags = {'v', 'i', 'vo', 'P'};
for k = 1:4
    add_block(FR, [mdl '/S_' tags{k}], 'GotoTag', tags{k}, 'Position', pos(1420, 293 + 50*k, 50, 24));
end
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1540, 330, 50, 200));
lh = get_param(stage, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.Inport lh.LConn lh.RConn]);   % redraw its wires neatly
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('P_limit/1', 'To_P/1');
for k = 1:4, wire(['S_' tags{k} '/1'], sprintf('Scope/%d', k)); end
titles = {'CH1 v_ac [V]', 'CH2 i_L [A]', 'CH3 V_bus [V]', 'CH4 P_ref [W]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
for Lk = [150 75]
    set_param(stage, 'L_uH', num2str(Lk));
    out = sim(mdl);  [~, i, ~] = cyc(out);  H = pfc_harmonics(out.log_i, Tl);
    fprintf('Your block with a choke of %d uH: highest current %.1f A, THD %.1f %%\n', Lk, max(i.Data), 100*norm(H(2:40))/H(1));
end
set_param(stage, 'L_uH', '150');
save_system(mdl, fullfile(tempdir, [mdl '.slx']));   % by mouse: File > Save
