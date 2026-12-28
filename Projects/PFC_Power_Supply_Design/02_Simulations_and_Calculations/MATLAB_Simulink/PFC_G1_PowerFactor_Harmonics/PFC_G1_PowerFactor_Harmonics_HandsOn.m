%% PFC guide 1, power factor and harmonics: the tested steps behind the PDF guide
% The guide PFC_G1_PowerFactor_Harmonics_HandsOn_RevA.pdf builds this model with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (tested in R2026b).

%% Step 0: predict the result with hand formulas
U = 230;  P = 200;  w = 2*pi*50;  Vpk = sqrt(2)*U;
fprintf('Resistor %.1f Ohm, current %.3f A\n', U^2/P, P/U);
fprintf('Motor: I %.3f A, R %.2f Ohm, L %.0f mH, C to repair it %.1f uF\n', P/(U*0.6), P/(P/(U*0.6))^2, ...
    U/(P/(U*0.6))*0.8/w*1e3, P*tan(acos(0.6))/(w*U^2)*1e6);

%% Step 1: make a new, empty model
mdl = 'pf_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: the mains and circuit A, a resistor
IM  = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];  VM = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
P2S = 'nesl_utility/PS-Simulink Converter';  LBL = 'nesl_utility/Connection Label';
GO  = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  SC = 'simulink/Sinks/Scope';
RES = 'ee_lib/Passive/Resistor';  CAP = 'ee_lib/Passive/Capacitor';  IND = 'ee_lib/Passive/Inductor';
ph  = @(b, k) getfield(get_param([mdl '/' b], 'PortHandles'), 'Outport', {k});                      %#ok<GFLD>
logs = @(b, k, n) set_param(ph(b, k), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', n);
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_ac'], 'Orientation', 'down', 'Position', pos(140, 60, 40, 40), ...
    'ac_voltage', '230*sqrt(2)', 'ac_frequency', '50');
add_block(VM, [mdl '/V_meter'], 'Position', pos(230, 55, 40, 50));
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], 'Position', pos(145, 170, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(230, 175, 60, 30));
add_block(LBL, [mdl '/Live'], 'Label', 'L', 'Orientation', 'left', 'Position', pos(60, 25, 40, 20));
add_block(LBL, [mdl '/Neutral'], 'Label', 'N', 'Orientation', 'left', 'Position', pos(60, 125, 40, 20));
add_block(P2S, [mdl '/PS_v'], 'Unit', 'V', 'Position', pos(330, 125, 30, 20));
add_block(GO, [mdl '/To_v'], 'GotoTag', 'v', 'Position', pos(400, 123, 50, 24));
wire('V_ac/LConn 1', 'Live/LConn 1');        wire('V_ac/RConn 1', 'Neutral/LConn 1');
wire('V_ac/LConn 1', 'V_meter/LConn 1');     wire('V_ac/RConn 1', 'V_meter/RConn 2');
wire('V_ac/RConn 1', 'GND/LConn 1');         wire('V_ac/RConn 1', 'Solver/RConn 1');
wire('V_meter/RConn 1', 'PS_v/LConn 1');     wire('PS_v/1', 'To_v/1');
logs('PS_v', 1, 'v');
y = 330;
add_block(LBL, [mdl '/L_A'], 'Label', 'L', 'Orientation', 'left', 'Position', pos(60, y + 10, 40, 20));
add_block(LBL, [mdl '/N_A'], 'Label', 'N', 'Orientation', 'left', 'Position', pos(60, y + 110, 40, 20));
add_block(IM,  [mdl '/I_A'], 'Position', pos(140, y, 40, 40));
add_block(RES, [mdl '/R_A'], 'Orientation', 'down', 'Position', pos(330, y + 40, 20, 40), 'R', '264.5');
add_block(P2S, [mdl '/PS_iA'], 'Unit', 'A', 'Position', pos(220, y - 45, 30, 20));
add_block(GO,  [mdl '/To_iA'], 'GotoTag', 'iA', 'Position', pos(280, y - 47, 50, 24));
wire('L_A/LConn 1', 'I_A/LConn 1');  wire('I_A/RConn 2', 'R_A/LConn 1');  wire('R_A/RConn 1', 'N_A/LConn 1');
wire('I_A/RConn 1', 'PS_iA/LConn 1');  wire('PS_iA/1', 'To_iA/1');
logs('PS_iA', 1, 'iA');

%% Step 3: the meter: power, power factor, distortion and harmonics
X = 'simulink/Math Operations/Product';  G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
SQ = 'simulink/Math Operations/Sqrt';  IN = 'simulink/Continuous/Integrator';  SAT = 'simulink/Discontinuities/Saturation';
SW = 'simulink/Sources/Sine Wave';  MX = 'simulink/Signal Routing/Mux';  DX = 'simulink/Signal Routing/Demux';
DS = 'simulink/Sinks/Display';  SEL = 'simulink/Signal Routing/Selector';  TD = 'simulink/Continuous/Transport Delay';
mx = 1080;
add_block(FR, [mdl '/M_v'], 'GotoTag', 'v',  'Position', pos(mx, 75, 50, 24));
add_block(FR, [mdl '/M_i'], 'GotoTag', 'iA', 'Position', pos(mx, 205, 50, 24));
add_block(SW, [mdl '/sin_n'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50*[1 2 3 4 5 7 9 11 13]', 'Position', pos(mx + 5, 265, 40, 30));
add_block(SW, [mdl '/cos_n'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50*[1 2 3 4 5 7 9 11 13]', 'Phase', 'pi/2', 'Position', pos(mx + 5, 345, 40, 30));
add_block(X,  [mdl '/p'],     'Position', pos(mx + 120, 80, 30, 40));
add_block(X,  [mdl '/i_sq'],  'Position', pos(mx + 120, 160, 30, 40));
add_block(X,  [mdl '/x_sin'], 'Position', pos(mx + 120, 240, 30, 40));
add_block(X,  [mdl '/x_cos'], 'Position', pos(mx + 120, 320, 30, 40));
add_block(MX, [mdl '/all'],   'Inputs', '4', 'Position', pos(mx + 200, 80, 6, 280));
add_block(IN, [mdl '/Area'],  'Position', pos(mx + 240, 205, 30, 30));
add_block(TD, [mdl '/Cycle_ago'], 'DelayTime', '0.02', 'BufferSize', '16384', 'Position', pos(mx + 300, 260, 40, 30));
add_block(A,  [mdl '/One_cycle'], 'Inputs', '+-', 'Position', pos(mx + 370, 200, 20, 90));
add_block(G,  [mdl '/by_T'],  'Gain', '50', 'Position', pos(mx + 420, 230, 40, 30));
add_block(DX, [mdl '/split'], 'Outputs', '[1 1 9 9]', 'Position', pos(mx + 490, 100, 6, 290));
add_block(SQ, [mdl '/I_rms'], 'Position', pos(mx + 560, 165, 30, 30));
add_block(X,  [mdl '/a_sq'],  'Position', pos(mx + 550, 270, 30, 40));
add_block(X,  [mdl '/b_sq'],  'Position', pos(mx + 550, 340, 30, 40));
add_block(A,  [mdl '/In_sq'], 'Inputs', '++', 'Position', pos(mx + 620, 280, 20, 90));
add_block(SQ, [mdl '/I_n'],   'Position', pos(mx + 680, 310, 30, 30));
add_block(SEL, [mdl '/I_1'],  'InputPortWidth', '9', 'Indices', '1', 'Position', pos(mx + 760, 235, 40, 30));
add_block(SEL, [mdl '/I1_sq'], 'InputPortWidth', '9', 'Indices', '1', 'Position', pos(mx + 680, 400, 40, 30));
add_block(G,  [mdl '/S'],     'Gain', '230', 'Position', pos(mx + 640, 120, 50, 30));
add_block(G,  [mdl '/S_1'],   'Gain', '230', 'Position', pos(mx + 840, 235, 50, 30));
add_block(X,  [mdl '/PF'],    'Inputs', '*/', 'Position', pos(mx + 940, 100, 30, 40));
add_block(X,  [mdl '/DPF'],   'Inputs', '*/', 'Position', pos(mx + 940, 215, 30, 40));
add_block(A,  [mdl '/rest_sq'], 'Inputs', '+-', 'Position', pos(mx + 760, 385, 20, 50));
add_block(SAT, [mdl '/not_neg'], 'UpperLimit', 'inf', 'LowerLimit', '0', 'Position', pos(mx + 810, 395, 30, 30));
add_block(SQ, [mdl '/I_harm'], 'Position', pos(mx + 870, 395, 30, 30));
add_block(X,  [mdl '/ratio'], 'Inputs', '*/', 'Position', pos(mx + 940, 395, 30, 40));
add_block(G,  [mdl '/THD'],   'Gain', '100', 'Position', pos(mx + 1000, 400, 50, 30));
show = {'P', 'split', 1, 40, 30;  'I', 'I_rms', 1, 165, 30;  'PF', 'PF', 1, 105, 30;  'DPF', 'DPF', 1, 220, 30; ...
        'THD', 'THD', 1, 400, 30;  'I_n', 'I_n', 1, 480, 180};
for k = 1:6
    add_block(DS, [mdl '/Show_' show{k,1}], 'Position', pos(mx + 1100, show{k,4}, 90, show{k,5}));
end
conn = {'M_v/1','p/1';  'M_i/1','p/2';  'M_i/1','i_sq/1';  'M_i/1','i_sq/2';  'M_i/1','x_sin/1';  'sin_n/1','x_sin/2'; ...
        'M_i/1','x_cos/1';  'cos_n/1','x_cos/2';  'p/1','all/1';  'i_sq/1','all/2';  'x_sin/1','all/3';  'x_cos/1','all/4'; ...
        'all/1','Area/1';  'Area/1','One_cycle/1';  'Area/1','Cycle_ago/1';  'Cycle_ago/1','One_cycle/2'; ...
        'One_cycle/1','by_T/1';  'by_T/1','split/1';  'split/2','I_rms/1';  'I_rms/1','S/1';  'split/1','PF/1';  'S/1','PF/2'; ...
        'split/3','a_sq/1';  'split/3','a_sq/2';  'split/4','b_sq/1';  'split/4','b_sq/2';  'a_sq/1','In_sq/1';  'b_sq/1','In_sq/2'; ...
        'In_sq/1','I_n/1';  'I_n/1','I_1/1';  'I_1/1','S_1/1';  'split/1','DPF/1';  'S_1/1','DPF/2'; ...
        'In_sq/1','I1_sq/1';  'split/2','rest_sq/1';  'I1_sq/1','rest_sq/2';  'rest_sq/1','not_neg/1';  'not_neg/1','I_harm/1'; ...
        'I_harm/1','ratio/1';  'I_1/1','ratio/2';  'ratio/1','THD/1'; ...
        'split/1','Show_P/1';  'I_rms/1','Show_I/1';  'PF/1','Show_PF/1';  'DPF/1','Show_DPF/1';  'THD/1','Show_THD/1';  'I_n/1','Show_I_n/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
for k = 1:6, logs(show{k,2}, show{k,3}, ['m_' show{k,1}]); end
add_block(SC, [mdl '/Scope_vi'], 'NumInputPorts', '2', 'Position', pos(mx + 120, 440, 40, 50));
wire('M_v/1', 'Scope_vi/1');  wire('M_i/1', 'Scope_vi/2');
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '0.2', 'MaxStep', '20e-6', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
get  = @(o, n) o.logsout.getElement(n).Values;                                 % one logged signal
last = @(o, n) reshape(o.logsout.getElement(n).Values.Data(end, :), 1, []);     % what the Display shows at the end
num  = @(o, c) g1_numbers(getfield(get(o, 'v'), 'Time'), getfield(get(o, 'v'), 'Data'), interp1(getfield(get(o, c), 'Time'), getfield(get(o, c), 'Data'), getfield(get(o, 'v'), 'Time')));   %#ok<GFLD>
show_all = @(o) fprintf('Displays: P %.1f W, I %.3f A, PF %.3f, DPF %.3f, THD %.1f %%\nI_n: %s\n', last(o, 'm_P'), last(o, 'm_I'), last(o, 'm_PF'), last(o, 'm_DPF'), last(o, 'm_THD'), sprintf('%.3f ', last(o, 'm_I_n')));
g1 = struct();                                                                 % results for the pictures
out = sim(mdl);
show_all(out);

%% Step 4: circuit B, a motor: the current comes late
y = 560;
add_block(LBL, [mdl '/L_B'], 'Label', 'L', 'Orientation', 'left', 'Position', pos(60, y + 10, 40, 20));
add_block(LBL, [mdl '/N_B'], 'Label', 'N', 'Orientation', 'left', 'Position', pos(60, y + 110, 40, 20));
add_block(IM,  [mdl '/I_B'], 'Position', pos(140, y, 40, 40));
add_block(IND, [mdl '/Coil_B'], 'Position', pos(400, y + 10, 50, 20), 'l', '0.404');
add_block(RES, [mdl '/R_B'], 'Orientation', 'down', 'Position', pos(520, y + 40, 20, 40), 'R', '95.22');
add_block(P2S, [mdl '/PS_iB'], 'Unit', 'A', 'Position', pos(220, y - 45, 30, 20));
add_block(GO,  [mdl '/To_iB'], 'GotoTag', 'iB', 'Position', pos(280, y - 47, 50, 24));
wire('L_B/LConn 1', 'I_B/LConn 1');  wire('I_B/RConn 2', 'Coil_B/LConn 1');  wire('Coil_B/RConn 1', 'R_B/LConn 1');
wire('R_B/RConn 1', 'N_B/LConn 1');  wire('I_B/RConn 1', 'PS_iB/LConn 1');  wire('PS_iB/1', 'To_iB/1');
logs('PS_iB', 1, 'iB');
set_param([mdl '/M_i'], 'GotoTag', 'iB');
out = sim(mdl);  show_all(out);
r = num(out, 'iB');  fprintf('The current crosses zero %.2f ms late, highest current %.2f A\n', r.phi/w*1e3, r.pk);
g1.B0 = out;
add_block(CAP, [mdl '/Cap_B'], 'Orientation', 'down', 'Position', pos(300, y + 40, 20, 40), 'c', '16e-6', 'r', '1');
wire('I_B/RConn 2', 'Cap_B/LConn 1');  wire('Cap_B/RConn 1', 'N_B/LConn 1');
out = sim(mdl);  show_all(out);
g1.B1 = out;

%% Step 5: circuit C, the plain rectifier
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];  CPL = 'ee_lib/Passive/Constant Power Load';
dset = {'Vf', '0.8', 'Ron', '0.05'};
% One rectifier circuit: labels, current meter, series part, bridge, load of constant power, bus meter
y = 830;  c = 'C';
add_block(LBL, [mdl '/L_' c], 'Label', 'L', 'Orientation', 'left', 'Position', pos(60, y + 60, 40, 20));
add_block(LBL, [mdl '/N_' c], 'Label', 'N', 'Orientation', 'left', 'Position', pos(60, y + 130, 40, 20));
add_block(IM,  [mdl '/I_' c], 'Position', pos(140, y + 50, 40, 40));
add_block(RES, [mdl '/R_' c], 'Position', pos(240, y + 60, 40, 20), 'R', '1');
add_block(DIO, [mdl '/D1_' c], 'Orientation', 'up', 'Position', pos(340, y + 10, 20, 30), dset{:});
add_block(DIO, [mdl '/D2_' c], 'Orientation', 'up', 'Position', pos(430, y + 10, 20, 30), dset{:});
add_block(DIO, [mdl '/D3_' c], 'Orientation', 'up', 'Position', pos(340, y + 160, 20, 30), dset{:});
add_block(DIO, [mdl '/D4_' c], 'Orientation', 'up', 'Position', pos(430, y + 160, 20, 30), dset{:});
add_block(CAP, [mdl '/Cap_' c], 'Orientation', 'down', 'Position', pos(560, y + 80, 20, 40), 'c', '220e-6', 'r', '0.1', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '300');
add_block(CPL, [mdl '/Load_' c], 'Orientation', 'down', 'Position', pos(660, y + 80, 30, 40), 'consumed_power', '200');
add_block(VM,  [mdl '/V_' c], 'Position', pos(760, y + 75, 40, 50));
add_block(P2S, [mdl '/PS_i' c], 'Unit', 'A', 'Position', pos(220, y - 5, 30, 20));
add_block(GO,  [mdl '/To_i' c], 'GotoTag', ['i' c], 'Position', pos(270, y - 7, 50, 24));
add_block(P2S, [mdl '/PS_v' c], 'Unit', 'V', 'Position', pos(830, y + 145, 30, 20));
add_block(SC,  [mdl '/Scope_V' c], 'Position', pos(910, y + 140, 30, 30));
bridge = @(c, s) {['L_' c '/LConn 1'],['I_' c '/LConn 1'];  ['I_' c '/RConn 2'],[s '/LConn 1'];  [s '/RConn 1'],['D1_' c '/LConn 1']; ...
        ['D1_' c '/LConn 1'],['D3_' c '/RConn 1'];  ['N_' c '/LConn 1'],['D2_' c '/LConn 1'];  ['D2_' c '/LConn 1'],['D4_' c '/RConn 1']; ...
        ['D1_' c '/RConn 1'],['D2_' c '/RConn 1'];  ['D3_' c '/LConn 1'],['D4_' c '/LConn 1']; ...
        ['I_' c '/RConn 1'],['PS_i' c '/LConn 1'];  ['PS_i' c '/1'],['To_i' c '/1']; ...
        ['Load_' c '/LConn 1'],['V_' c '/LConn 1'];  ['Load_' c '/RConn 1'],['V_' c '/RConn 2']; ...
        ['V_' c '/RConn 1'],['PS_v' c '/LConn 1'];  ['PS_v' c '/1'],['Scope_V' c '/1']};
conn = [bridge('C', 'R_C'); {'D2_C/RConn 1','Cap_C/LConn 1';  'Cap_C/LConn 1','Load_C/LConn 1';  'D4_C/LConn 1','Cap_C/RConn 1';  'Cap_C/RConn 1','Load_C/RConn 1'}];
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('PS_iC', 1, 'iC');  logs('PS_vC', 1, 'VC');
set_param([mdl '/M_i'], 'GotoTag', 'iC');
tail = @(ts) ts.Data(ts.Time >= ts.Time(end) - 0.02);
rel  = @(ts) (ts.Time - (ts.Time(end) - 0.02))*1e3;                              % time in the last line cycle, ms
cond = @(ts) rel(ts) > 0 & rel(ts) < 10 & abs(ts.Data) > 0.01;                  % the bridge conducts, first half wave
show_on = @(ts) fprintf('The bridge conducts from %.2f to %.2f ms after the zero crossing\n', min(subsref(rel(ts), substruct('()', {cond(ts)}))), max(subsref(rel(ts), substruct('()', {cond(ts)}))));
out = sim(mdl);  show_all(out);
r = num(out, 'iC');
fprintf('Highest current %.2f A, crest factor %.2f, bus %.1f to %.1f V\n', r.pk, r.CF, min(tail(get(out, 'VC'))), max(tail(get(out, 'VC'))));
show_on(get(out, 'iC'));
g1.C = out;

%% Step 6: compare the harmonics with the limits
K = 'simulink/Sources/Constant';
add_block(SEL, [mdl '/Odd'], 'InputPortWidth', '9', 'Indices', '[3 5 6 7 8 9]', 'Position', pos(mx + 560, 700, 40, 30));
add_block(K,  [mdl '/Limit_A'], 'Value', '[2.30 1.14 0.77 0.40 0.33 0.21]', 'Position', pos(mx + 640, 760, 170, 30));
add_block(G,  [mdl '/Limit_D'], 'Gain', '[3.4 1.9 1.0 0.5 0.35 0.296]*1e-3', 'Position', pos(mx + 640, 885, 170, 30));
add_block(X,  [mdl '/by_A'], 'Inputs', '*/', 'Position', pos(mx + 900, 705, 30, 80));
add_block(X,  [mdl '/by_D'], 'Inputs', '*/', 'Position', pos(mx + 900, 845, 30, 70));
add_block(G,  [mdl '/pct_A'], 'Gain', '100', 'Position', pos(mx + 980, 730, 50, 30));
add_block(G,  [mdl '/pct_D'], 'Gain', '100', 'Position', pos(mx + 980, 865, 50, 30));
add_block(DS, [mdl '/Show_A'], 'Position', pos(mx + 1100, 685, 90, 122));
add_block(DS, [mdl '/Show_D'], 'Position', pos(mx + 1100, 840, 90, 122));
conn = {'I_n/1','Odd/1';  'Odd/1','by_A/1';  'Limit_A/1','by_A/2';  'by_A/1','pct_A/1';  'pct_A/1','Show_A/1'; ...
        'split/1','Limit_D/1';  'Odd/1','by_D/1';  'Limit_D/1','by_D/2';  'by_D/1','pct_D/1';  'pct_D/1','Show_D/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('pct_A', 1, 'm_A');  logs('pct_D', 1, 'm_D');
out = sim(mdl);  In = last(out, 'm_I_n');
disp(array2table([[3 5 7 9 11 13]; round(In([3 5:9]), 3); round(last(out, 'm_A')); round(last(out, 'm_D'))].', 'VariableNames', {'n', 'I_n_A', 'Share_A_pct', 'Share_D_pct'}));
r = num(out, 'iC');
fprintf('All harmonics 2 to 40: worst for Class A n = %d at %.0f %%, worst for Class D n = %d at %.0f %%\n', r.nA, r.A, r.nD, r.D);
g1.lim = r;

%% Step 7: circuit D, a choke in front of the bridge
y = 1090;  c = 'D';
add_block(LBL, [mdl '/L_' c], 'Label', 'L', 'Orientation', 'left', 'Position', pos(60, y + 60, 40, 20));
add_block(LBL, [mdl '/N_' c], 'Label', 'N', 'Orientation', 'left', 'Position', pos(60, y + 130, 40, 20));
add_block(IM,  [mdl '/I_' c], 'Position', pos(140, y + 50, 40, 40));
add_block(IND, [mdl '/Choke_' c], 'Position', pos(235, y + 60, 50, 20), 'l', '10e-3', 'r', '1.5');
add_block(DIO, [mdl '/D1_' c], 'Orientation', 'up', 'Position', pos(340, y + 10, 20, 30), dset{:});
add_block(DIO, [mdl '/D2_' c], 'Orientation', 'up', 'Position', pos(430, y + 10, 20, 30), dset{:});
add_block(DIO, [mdl '/D3_' c], 'Orientation', 'up', 'Position', pos(340, y + 160, 20, 30), dset{:});
add_block(DIO, [mdl '/D4_' c], 'Orientation', 'up', 'Position', pos(430, y + 160, 20, 30), dset{:});
add_block(CAP, [mdl '/Cap_' c], 'Orientation', 'down', 'Position', pos(560, y + 80, 20, 40), 'c', '220e-6', 'r', '0.1', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '290');
add_block(CPL, [mdl '/Load_' c], 'Orientation', 'down', 'Position', pos(660, y + 80, 30, 40), 'consumed_power', '200');
add_block(VM,  [mdl '/V_' c], 'Position', pos(760, y + 75, 40, 50));
add_block(P2S, [mdl '/PS_i' c], 'Unit', 'A', 'Position', pos(220, y - 5, 30, 20));
add_block(GO,  [mdl '/To_i' c], 'GotoTag', ['i' c], 'Position', pos(270, y - 7, 50, 24));
add_block(P2S, [mdl '/PS_v' c], 'Unit', 'V', 'Position', pos(830, y + 145, 30, 20));
add_block(SC,  [mdl '/Scope_V' c], 'Position', pos(910, y + 140, 30, 30));
conn = [bridge('D', 'Choke_D'); {'D2_D/RConn 1','Cap_D/LConn 1';  'Cap_D/LConn 1','Load_D/LConn 1';  'D4_D/LConn 1','Cap_D/RConn 1';  'Cap_D/RConn 1','Load_D/RConn 1'}];
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('PS_iD', 1, 'iD');  logs('PS_vD', 1, 'VD');
set_param([mdl '/M_i'], 'GotoTag', 'iD');
LL = [10 20 30 40];  tb = zeros(4, 9);  g1.D = cell(1, 4);
for k = 1:4
    set_param([mdl '/Choke_D'], 'l', sprintf('%de-3', LL(k)));
    out = sim(mdl);  g1.D{k} = out;  VD = tail(get(out, 'VD'));  r = num(out, 'iD');
    tb(k, :) = [LL(k), round([last(out, 'm_I'), last(out, 'm_PF'), last(out, 'm_DPF')], 3), round(last(out, 'm_THD'), 1), round(max(last(out, 'm_D'))), round(r.D), round(min(VD)), round(max(VD))];
end
disp(array2table(tb, 'VariableNames', {'L_mH', 'I_A', 'PF', 'DPF', 'THD_pct', 'Worst_D_pct', 'All_D_pct', 'Vmin', 'Vmax'}));
show_all(out);  fprintf('Highest current %.2f A, crest factor %.2f\n', r.pk, r.CF);  show_on(get(out, 'iD'));
disp(array2table([[3 5 7 9 11 13]; round(last(out, 'm_A')); round(last(out, 'm_D'))].', 'VariableNames', {'n', 'Share_A_pct', 'Share_D_pct'}));

%% Step 8: circuit E, the valley-fill
y = 1350;  c = 'E';
add_block(LBL, [mdl '/L_' c], 'Label', 'L', 'Orientation', 'left', 'Position', pos(60, y + 60, 40, 20));
add_block(LBL, [mdl '/N_' c], 'Label', 'N', 'Orientation', 'left', 'Position', pos(60, y + 130, 40, 20));
add_block(IM,  [mdl '/I_' c], 'Position', pos(140, y + 50, 40, 40));
add_block(RES, [mdl '/R_' c], 'Position', pos(240, y + 60, 40, 20), 'R', '1');
add_block(DIO, [mdl '/D1_' c], 'Orientation', 'up', 'Position', pos(340, y + 10, 20, 30), dset{:});
add_block(DIO, [mdl '/D2_' c], 'Orientation', 'up', 'Position', pos(430, y + 10, 20, 30), dset{:});
add_block(DIO, [mdl '/D3_' c], 'Orientation', 'up', 'Position', pos(340, y + 230, 20, 30), dset{:});
add_block(DIO, [mdl '/D4_' c], 'Orientation', 'up', 'Position', pos(430, y + 230, 20, 30), dset{:});
vf = {'c', '100e-6', 'r', '0.2', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '160'};
add_block(CAP, [mdl '/Cap1_E'], 'Orientation', 'down', 'Position', pos(540, y + 10, 20, 40), vf{:});
add_block(RES, [mdl '/R_fill'], 'Orientation', 'down', 'Position', pos(540, y + 80, 20, 30), 'R', '10');
add_block(DIO, [mdl '/D_series'], 'Orientation', 'down', 'Position', pos(540, y + 140, 20, 30), dset{:});
add_block(CAP, [mdl '/Cap2_E'], 'Orientation', 'down', 'Position', pos(540, y + 210, 20, 40), vf{:});
add_block(DIO, [mdl '/D_low'], 'Orientation', 'up', 'Position', pos(620, y + 180, 20, 30), dset{:});
add_block(DIO, [mdl '/D_high'], 'Orientation', 'up', 'Position', pos(690, y + 50, 20, 30), dset{:});
add_block(CAP, [mdl '/Film_E'], 'Orientation', 'down', 'Position', pos(770, y + 110, 20, 40), 'c', '1e-6', 'r', '0.1', 'vc_specify', 'on', 'vc_priority', 'None', 'vc', '160');
add_block(CPL, [mdl '/Load_' c], 'Orientation', 'down', 'Position', pos(840, y + 110, 30, 40), 'consumed_power', '200');
add_block(VM,  [mdl '/V_' c], 'Position', pos(910, y + 105, 40, 50));
add_block(P2S, [mdl '/PS_i' c], 'Unit', 'A', 'Position', pos(220, y - 5, 30, 20));
add_block(GO,  [mdl '/To_i' c], 'GotoTag', ['i' c], 'Position', pos(270, y - 7, 50, 24));
add_block(P2S, [mdl '/PS_v' c], 'Unit', 'V', 'Position', pos(980, y + 180, 30, 20));
add_block(SC,  [mdl '/Scope_V' c], 'Position', pos(1035, y + 175, 30, 30));
conn = [bridge('E', 'R_E'); {'D2_E/RConn 1','Cap1_E/LConn 1';  'Cap1_E/RConn 1','R_fill/LConn 1';  'R_fill/RConn 1','D_series/LConn 1'; ...
        'D_series/RConn 1','Cap2_E/LConn 1';  'Cap2_E/RConn 1','D4_E/LConn 1';  'Cap2_E/RConn 1','D_low/LConn 1';  'D_low/RConn 1','Cap1_E/RConn 1'; ...
        'Cap2_E/LConn 1','D_high/LConn 1';  'D_high/RConn 1','Cap1_E/LConn 1';  'Cap1_E/LConn 1','Film_E/LConn 1';  'Film_E/LConn 1','Load_E/LConn 1'; ...
        'Cap2_E/RConn 1','Film_E/RConn 1';  'Film_E/RConn 1','Load_E/RConn 1'}];
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('PS_iE', 1, 'iE');  logs('PS_vE', 1, 'VE');
set_param([mdl '/M_i'], 'GotoTag', 'iE');
out = sim(mdl);  show_all(out);  g1.E = out;
r = num(out, 'iE');  VE = tail(get(out, 'VE'));
fprintf('Highest current %.2f A, crest factor %.2f, bus %.0f to %.0f V\n', r.pk, r.CF, min(VE), max(VE));  show_on(get(out, 'iE'));
disp(array2table([[3 5 7 9 11 13]; round(last(out, 'm_A')); round(last(out, 'm_D'))].', 'VariableNames', {'n', 'Share_A_pct', 'Share_D_pct'}));
fprintf('All harmonics 2 to 40: worst for Class A n = %d at %.0f %%, worst for Class D n = %d at %.0f %%\n', r.nA, r.A, r.nD, r.D);
tc = zeros(5, 7);
for k = 1:5
    r = num(out, ['i' char(64 + k)]);  tc(k, :) = [k, round(r.P, 1), round(r.I, 3), round(r.PF, 3), round(r.DPF, 3), round(r.THD, 1), round(r.CF, 2)];
end
disp(array2table(tc, 'VariableNames', {'Circuit', 'P_W', 'I_A', 'PF', 'DPF', 'THD_pct', 'Crest'}));

%% Step 9: circuit D written as equations
%   While the bridge conducts:  L di/dt = |v| - V_bus - 2 Vf - R i,  i never below zero;  C dV_bus/dt = i - P/V_bus
SGN = 'simulink/Math Operations/Sign';  ABS = 'simulink/Math Operations/Abs';
ey = 1080;
add_block(FR, [mdl '/In_v'], 'GotoTag', 'v', 'Position', pos(mx, ey + 13, 50, 24));
add_block(ABS, [mdl '/abs_v'], 'Position', pos(mx + 90, ey + 10, 30, 30));
add_block(K,  [mdl '/two_Vf'], 'Value', '1.6', 'Position', pos(mx + 90, ey + 100, 40, 30));
add_block(A,  [mdl '/v_choke'], 'Inputs', '+---', 'Position', pos(mx + 190, ey + 5, 20, 170));
add_block(G,  [mdl '/by_L'], 'Gain', '1/40e-3', 'Position', pos(mx + 250, ey + 75, 60, 30));
add_block(IN, [mdl '/i_bridge'], 'LimitOutput', 'on', 'UpperSaturationLimit', 'inf', 'LowerSaturationLimit', '0', 'Position', pos(mx + 350, ey + 70, 40, 40));
add_block(G,  [mdl '/R_i'], 'Gain', '1.6', 'Orientation', 'left', 'Position', pos(mx + 350, ey + 150, 50, 30));
add_block(A,  [mdl '/i_cap'], 'Inputs', '+-', 'Position', pos(mx + 470, ey + 75, 20, 70));
add_block(G,  [mdl '/by_C'], 'Gain', '1/220e-6', 'Position', pos(mx + 530, ey + 95, 60, 30));
add_block(IN, [mdl '/V_bus_e'], 'InitialCondition', '290', 'Position', pos(mx + 630, ey + 95, 30, 30));
add_block(K,  [mdl '/P_e'], 'Value', '200', 'Position', pos(mx + 640, ey + 170, 40, 30));
add_block(X,  [mdl '/i_load_e'], 'Inputs', '*/', 'Orientation', 'left', 'Position', pos(mx + 560, ey + 175, 30, 50));
add_block(SGN, [mdl '/sign_v'], 'Position', pos(mx + 460, ey + 10, 30, 30));
add_block(X,  [mdl '/i_line'], 'Position', pos(mx + 720, ey + 15, 30, 50));
add_block(GO, [mdl '/To_iX'], 'GotoTag', 'iX', 'Position', pos(mx + 800, ey + 28, 50, 24));
add_block(SC, [mdl '/Scope_Ve'], 'Position', pos(mx + 800, ey + 95, 30, 30));
conn = {'In_v/1','abs_v/1';  'abs_v/1','v_choke/1';  'V_bus_e/1','v_choke/2';  'two_Vf/1','v_choke/3';  'R_i/1','v_choke/4'; ...
        'v_choke/1','by_L/1';  'by_L/1','i_bridge/1';  'i_bridge/1','R_i/1';  'i_bridge/1','i_cap/1';  'i_load_e/1','i_cap/2'; ...
        'i_cap/1','by_C/1';  'by_C/1','V_bus_e/1';  'P_e/1','i_load_e/1';  'V_bus_e/1','i_load_e/2'; ...
        'In_v/1','sign_v/1';  'sign_v/1','i_line/1';  'i_bridge/1','i_line/2';  'i_line/1','To_iX/1';  'V_bus_e/1','Scope_Ve/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('i_line', 1, 'iX');  logs('V_bus_e', 1, 'VX');
set_param([mdl '/M_i'], 'GotoTag', 'iX');
out = sim(mdl);  g1.X = out;
te = zeros(2, 7);  who_ = {'iD', 'iX'};  bus_ = {'VD', 'VX'};
for k = 1:2
    r = num(out, who_{k});  Vb = tail(get(out, bus_{k}));
    te(k, :) = [k, round(r.I, 3), round(r.pk, 2), round(r.PF, 3), round(r.THD, 1), round(min(Vb), 1), round(max(Vb), 1)];
end
disp(array2table(te, 'VariableNames', {'Model', 'I_A', 'Peak_A', 'PF', 'THD_pct', 'Vmin', 'Vmax'}));
show_all(out);

%% Step 10: break it on purpose
% a) One bridge diode of circuit C is open: right-click D1_C > Comment Out
set_param([mdl '/D1_C'], 'Commented', 'on');
set_param([mdl '/M_i'], 'GotoTag', 'iC');
out = sim(mdl);  show_all(out);  g1.open = out;
r = num(out, 'iC');  VC = tail(get(out, 'VC'));  In = last(out, 'm_I_n');
fprintf('Diode open: harmonic 2 %.2f A, harmonic 4 %.2f A (Class A limits 1.08 A and 0.43 A), mean %.2f A, highest current %.1f A, bus %.0f to %.0f V\n', ...
    In(2), In(4), abs(r.dc), r.pk, min(VC), max(VC));
set_param([mdl '/D1_C'], 'Commented', 'off');
% b) The bulk capacitor of circuit C dries out
CC = [470 220 100 47];  td = zeros(4, 7);  g1.age = cell(1, 4);
for k = 1:4
    set_param([mdl '/Cap_C'], 'c', sprintf('%de-6', CC(k)));
    out = sim(mdl);  g1.age{k} = out;  r = num(out, 'iC');  VC = tail(get(out, 'VC'));
    td(k, :) = [CC(k), round(last(out, 'm_PF'), 3), round(r.THD), round(r.pk, 2), round(min(VC)), round(max(VC)), round(max(VC) - min(VC))];
end
disp(array2table(td, 'VariableNames', {'C_uF', 'PF', 'THD_pct', 'Peak_A', 'Vmin', 'Vmax', 'Ripple_V'}));
set_param([mdl '/Cap_C'], 'c', '220e-6');

%% Step 11: make your own block and compare the currents on a 4-channel Scope
y0 = 1090;
parts = {'Choke_D', 'D1_D', 'D2_D', 'D3_D', 'D4_D', 'Cap_D'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), parts);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'Rectifier_D');
own = [mdl '/Rectifier_D'];
names = {'bus_plus', 'line', 'bus_minus', 'neutral'};                    % clear port names, in the order Simulink made them
for k = 1:4, set_param(sprintf('%s/Conn%d', own, k), 'Name', names{k}); end
set_param(own, 'Position', pos(300, y0 + 55, 130, 90));
m = Simulink.Mask.create(own);                   % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'L_mH', 'Prompt', 'Choke [mH]', 'Value', '40');
m.addParameter('Type', 'edit', 'Name', 'C_uF', 'Prompt', 'Bulk capacitor [uF]', 'Value', '220');
set_param([own '/Choke_D'], 'l', 'L_mH*1e-3');   % inside the block, use the names
set_param([own '/Cap_D'], 'c', 'C_uF*1e-6');
lh = get_param(own, 'LineHandles');  Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);   % redraw its wires neatly
tags = {'v', 'iC', 'iD', 'iE'};
for k = 1:4
    add_block(FR, [mdl '/S_' tags{k}], 'GotoTag', tags{k}, 'Position', pos(620, 330 + 50*k, 50, 24));
end
add_block(SC, [mdl '/Scope'], 'Position', pos(760, 370, 50, 200));
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
for k = 1:4, wire(['S_' tags{k} '/1'], sprintf('Scope/%d', k)); end
titles = {'CH1 v_ac [V]', 'CH2 i plain rectifier [A]', 'CH3 i with choke [A]', 'CH4 i valley-fill [A]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
set_param([mdl '/M_i'], 'GotoTag', 'iD');
for Lk = [40 5]
    set_param(own, 'L_mH', num2str(Lk));
    out = sim(mdl);  r = num(out, 'iD');
    fprintf('Your block with a choke of %d mH: PF %.3f, highest current %.2f A\n', Lk, last(out, 'm_PF'), r.pk);
end
set_param(own, 'L_mH', '40');
save_system(mdl, fullfile(tempdir, [mdl '.slx']));   % by mouse: File > Save
