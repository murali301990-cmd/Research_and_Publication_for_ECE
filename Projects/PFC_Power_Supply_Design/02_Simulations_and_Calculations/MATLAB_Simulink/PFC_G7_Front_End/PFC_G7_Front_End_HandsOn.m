%% PFC guide 7, the mains front end: the tested steps behind the PDF guide
% The guide PFC_G7_Front_End_HandsOn_RevA.pdf builds these models with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (tested in R2026b).

%% Step 0: predict the result with hand formulas
% Inrush: a series resonant circuit switched on at the crest. Ipk = V/Z exp(-z acos(z)/sqrt(1-z^2)), Z = sqrt(L/C), z = R/(2 Z)
Vp = 230*sqrt(2);  C = 270e-6;
for a = [700e-6 0.4+0.1+0.1+0.18+0.1+0.05; 100e-6 0.4+0.1+0.1+0.02+0.05].'
    Z = sqrt(a(1)/C);  z = a(2)/2/Z;  s = sqrt(1 - z^2);
    fprintf('Inrush through %.0f uH and %.2f Ohm: %.0f A, bus up to %.0f V\n', a(1)*1e6, a(2), (Vp - 2)/Z*exp(-z/s*acos(z)), (Vp - 2)*(1 + exp(-pi*z/s)));
end
w = 2*pi*2e5;  dB = @(v) 20*log10(v*1e6);                               % 200 kHz: first harmonic above 150 kHz
Ir = 400/(600e-6*1e5*pi^2*4)/sqrt(2);  V0 = Ir/(w*0.47e-6)/2;
lim = 56 - 10*log10(200/150)/log10(500/150);
fprintf('Differential noise at 200 kHz: %.3f A, %.1f dBuV without filter, limit (average) %.1f dBuV\n', Ir, dB(V0), lim);
fprintf('Bleeder for 2 uF: %.0f kOhm for 60 V in 2 s, %.0f kOhm for 34 V in 1 s\n', 2/(2e-6*log(264*sqrt(2)/60))/1e3, 1/(2e-6*log(264*sqrt(2)/34))/1e3);
fprintf('Bus from 400 to 420 V with 270 W too much: %.1f ms\n', 0.5*C*(420^2 - 400^2)/270*1e3);

%% Step 1: make a new, empty model
mdl = 'inrush_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('fl_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: mains, bridge, choke and an empty bus capacitor
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];  IM = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
VM  = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];  REF = ['ee_lib/Connectors &' NL 'References/Electrical Reference'];
P2S = 'nesl_utility/PS-Simulink Converter';  S2P = 'nesl_utility/Simulink-PS Converter';  SOL = 'nesl_utility/Solver Configuration';
GO  = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  SW = 'simulink/Sources/Sine Wave';
RES = 'ee_lib/Passive/Resistor';  IND = 'ee_lib/Passive/Inductor';  CAP = 'ee_lib/Passive/Capacitor';
SRC = 'fl_lib/Electrical/Electrical Sources/Controlled Voltage Source';  SPST = 'ee_lib/Switches & Breakers/SPST Switch';
ph   = @(b, k) getfield(get_param([mdl '/' b], 'PortHandles'), 'Outport', {k});                      %#ok<GFLD>
logs = @(b, n) set_param(ph(b, 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', n);
add_block(SRC, [mdl '/V_ac'], 'Position', pos(60, 230, 40, 40));
add_block(S2P, [mdl '/S2PS_v'], 'Unit', 'V', 'Orientation', 'left', 'Position', pos(150, 400, 20, 20));
add_block(SW, [mdl '/Mains'], 'Amplitude', '230*sqrt(2)', 'Frequency', '2*pi*50', 'Phase', 'pi/2', 'Orientation', 'left', 'Position', pos(300, 393, 40, 34));
add_block(RES, [mdl '/R_line'], 'Position', pos(120, 70, 40, 20), 'R', '0.4');
add_block(IND, [mdl '/L_line'], 'Position', pos(260, 70, 50, 20), 'l', '100e-6', 'r', '0.1');
add_block(IM, [mdl '/I_line'], 'Position', pos(500, 60, 40, 40));
xy = [600 130; 690 130; 600 320; 690 320];
for k = 1:4
    add_block(DIO, sprintf('%s/D%d', mdl, k), 'Orientation', 'up', 'Position', pos(xy(k, 1), xy(k, 2), 30, 30), 'Vf', '0.8', 'Ron', '0.05');
end
add_block(CAP, [mdl '/C_in'], 'Orientation', 'down', 'Position', pos(780, 230, 20, 40), 'c', '0.47e-6', 'r', '0.05');
add_block(VM, [mdl '/V_rect'], 'Position', pos(850, 225, 40, 50));
add_block(IND, [mdl '/L1'], 'Position', pos(940, 120, 50, 20), 'l', '600e-6', 'r', '0.18');
add_block(IM, [mdl '/I_L'], 'Position', pos(1030, 110, 40, 40));
add_block(DIO, [mdl '/D5'], 'Position', pos(1110, 115, 30, 30), 'Vf', '1', 'Ron', '0.1');
add_block(CAP, [mdl '/C_bus'], 'Orientation', 'down', 'Position', pos(1200, 230, 20, 40), 'c', '270e-6', 'r', '0.05', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add_block(VM, [mdl '/V_bus'], 'Position', pos(1320, 225, 40, 50));
add_block(REF, [mdl '/Earth'], 'Position', pos(775, 470, 30, 30));
add_block(SOL, [mdl '/Solver'], 'Position', pos(850, 475, 60, 30));
cv = {'PS_i', 'A', 560, 20, 'i'; 'PS_iL', 'A', 1100, 60, 'iL'; 'PS_vr', 'V', 930, 330, 'vr'; 'PS_vb', 'V', 1400, 330, 'vb'};
for k = 1:4
    add_block(P2S, [mdl '/' cv{k,1}], 'Unit', cv{k,2}, 'Position', pos(cv{k,3}, cv{k,4}, 30, 20));
    add_block(GO, [mdl '/To_' cv{k,5}], 'GotoTag', cv{k,5}, 'Position', pos(cv{k,3} + 60, cv{k,4} - 2, 50, 24));
end
wire('Mains/1', 'S2PS_v/1');              wire('S2PS_v/RConn 1', 'V_ac/RConn 1');
wire('V_ac/LConn 1', 'R_line/LConn 1');   wire('R_line/RConn 1', 'L_line/LConn 1');  wire('L_line/RConn 1', 'I_line/LConn 1');
wire('I_line/RConn 2', 'D3/RConn 1');     wire('D3/RConn 1', 'D1/LConn 1');
wire('V_ac/RConn 2', 'D4/RConn 1');       wire('D4/RConn 1', 'D2/LConn 1');    wire('D1/RConn 1', 'D2/RConn 1');
wire('D3/LConn 1', 'D4/LConn 1');         wire('D4/LConn 1', 'Earth/LConn 1');  wire('Earth/LConn 1', 'Solver/RConn 1');
wire('D2/RConn 1', 'C_in/LConn 1');       wire('C_in/LConn 1', 'V_rect/LConn 1');  wire('C_in/LConn 1', 'L1/LConn 1');
wire('L1/RConn 1', 'I_L/LConn 1');        wire('I_L/RConn 2', 'D5/LConn 1');    wire('D5/RConn 1', 'C_bus/LConn 1');
wire('C_bus/LConn 1', 'V_bus/LConn 1');   wire('D4/LConn 1', 'C_in/RConn 1');   wire('C_in/RConn 1', 'V_rect/RConn 2');
wire('C_in/RConn 1', 'C_bus/RConn 1');    wire('C_bus/RConn 1', 'V_bus/RConn 2');
sen = {'I_line', 'I_L', 'V_rect', 'V_bus'};
for k = 1:4, wire([sen{k} '/RConn 1'], [cv{k,1} '/LConn 1']);  wire([cv{k,1} '/1'], ['To_' cv{k,5} '/1']);  logs(cv{k,1}, cv{k,5}); end

%% Step 3: the meter for highest values, and the first switch-on
X = 'simulink/Math Operations/Product';  G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';  AB = 'simulink/Math Operations/Abs';
SQ = 'simulink/Math Operations/Sqrt';  IN = 'simulink/Continuous/Integrator';  TF = 'simulink/Continuous/Transfer Fcn';
MX = 'simulink/Signal Routing/Mux';  DX = 'simulink/Signal Routing/Demux';  MM = 'simulink/Math Operations/MinMax';  ME = 'simulink/Discrete/Memory';
DS = 'simulink/Sinks/Display';  UD = 'simulink/Discrete/Unit Delay';  ZH = 'simulink/Discrete/Zero-Order Hold';  SC = 'simulink/Sinks/Scope';
K = 'simulink/Sources/Constant';  RL = 'simulink/Discontinuities/Relay';  ST = 'simulink/Sources/Step';  SAT = 'simulink/Discontinuities/Saturation';
RS = ['simulink/Sources/Repeating' NL 'Sequence'];  PG = 'simulink/Sources/Pulse Generator';
mx = 1600;  from = {'i', 'iL', 'vr', 'vb'};
for k = 1:4, add_block(FR, [mdl '/M_' from{k}], 'GotoTag', from{k}, 'Position', pos(mx, 58 + 60*(k - 1), 50, 24)); end
add_block(AB, [mdl '/size_i'], 'Position', pos(mx + 80, 55, 30, 30));
add_block(MX, [mdl '/four'], 'Inputs', '4', 'Position', pos(mx + 150, 40, 6, 240));
add_block(MM, [mdl '/larger'], 'Function', 'max', 'Inputs', '2', 'Position', pos(mx + 230, 145, 30, 50));
add_block(ME, [mdl '/so_far'], 'Orientation', 'left', 'Position', pos(mx + 225, 250, 40, 30));
add_block(DX, [mdl '/highest'], 'Outputs', '4', 'Position', pos(mx + 330, 50, 6, 240));
show = {'I_line', 1; 'I_choke', 2; 'V_rect', 3; 'V_bus', 4};
for k = 1:4
    add_block(DS, [mdl '/Show_' show{k,1}], 'Position', pos(mx + 420, 65 + 60*(k - 1), 90, 30));
end
add_block(SC, [mdl '/Scope'], 'Position', pos(mx + 440, 330, 40, 80));  set_param([mdl '/Scope'], 'NumInputPorts', '2');
add_block(FR, [mdl '/S_i'], 'GotoTag', 'i', 'Position', pos(mx + 330, 333, 50, 24));
add_block(FR, [mdl '/S_vb'], 'GotoTag', 'vb', 'Position', pos(mx + 330, 378, 50, 24));
conn = {'M_i/1','size_i/1';  'size_i/1','four/1';  'M_iL/1','four/2';  'M_vr/1','four/3';  'M_vb/1','four/4';  'four/1','larger/1';  'so_far/1','larger/2'; ...
        'larger/1','so_far/1';  'larger/1','highest/1';  'S_i/1','Scope/1';  'S_vb/1','Scope/2'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
for k = 1:4, wire(sprintf('highest/%d', k), ['Show_' show{k,1} '/1']);  set_param(ph('highest', k), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', ['m_' show{k,1}]); end
last = @(o, n) o.logsout.getElement(n).Values.Data(end);                % what a display shows at the end
say  = @(o) fprintf('Show_I_line %.1f A, Show_I_choke %.1f A, Show_V_rect %.0f V, Show_V_bus %.1f V\n', last(o, 'm_I_line'), last(o, 'm_I_choke'), last(o, 'm_V_rect'), last(o, 'm_V_bus'));
keep = @(o, n) struct('t', o.logsout.getElement(n).Values.Time, 'y', squeeze(o.logsout.getElement(n).Values.Data));
set_param(mdl, 'Solver', 'ode23tb', 'StopTime', '0.12', 'MaxStep', '5e-6', 'RelTol', '1e-5', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
g7 = struct();
out = sim(mdl);  fprintf('No limiter, no bypass diode: ');  say(out);
for n = {'i', 'vb'}, g7.bare.(n{1}) = keep(out, n{1}); end

%% Step 4: the bypass diode, the resistor and its relay
loose  = @() delete_line(find_system(mdl, 'FindAll', 'on', 'SearchDepth', 1, 'Type', 'line', 'Connected', 'off'));   % the red dashed rests
drop   = @(b) cellfun(@(x) delete_block([mdl '/' x]), b);
port   = @(b, s, k) max(0, getfield(get_param([mdl '/' b], 'LineHandles'), s, {k}));                  %#ok<GFLD>
unwire = @(b, s, k) arrayfun(@(h) delete_line(h), nonzeros(port(b, s, k)));       % delete the wire at one pin of a block
add_block(DIO, [mdl '/D6'], 'Position', pos(1000, 10, 30, 30), 'Vf', '1', 'Ron', '0.02');
wire('D2/RConn 1', 'D6/LConn 1');         wire('D6/RConn 1', 'C_bus/LConn 1');
set_param(mdl, 'StopTime', '0.12');  out = sim(mdl);  fprintf('With the bypass diode: ');  say(out);
for n = {'i', 'vb'}, g7.byp.(n{1}) = keep(out, n{1}); end
unwire('L_line', 'RConn', 1);  loose();
add_block(RES, [mdl '/R_inr'], 'Position', pos(400, 70, 40, 20), 'R', '10');
add_block(SPST, [mdl '/Relay'], 'Position', pos(400, 130, 40, 40), 'R_closed', '0.01', 'G_open', '1e-9', 'Threshold', '0.5');
add_block(ST, [mdl '/Relay_on'], 'Time', '0.1', 'Before', '0', 'After', '1', 'Position', pos(260, 125, 30, 30));
add_block(S2P, [mdl '/S2PS_r'], 'Position', pos(340, 130, 20, 20));
wire('L_line/RConn 1', 'R_inr/LConn 1');  wire('R_inr/RConn 1', 'I_line/LConn 1');
wire('R_inr/LConn 1', 'Relay/LConn 2');   wire('R_inr/RConn 1', 'Relay/RConn 1');
wire('Relay_on/1', 'S2PS_r/1');           wire('S2PS_r/RConn 1', 'Relay/LConn 1');
out = sim(mdl);  fprintf('10 Ohm, relay after 100 ms: ');  say(out);
for n = {'i', 'vb'}, g7.ntc.(n{1}) = keep(out, n{1}); end
E = trapz(g7.ntc.i.t, g7.ntc.i.y.^2)*10;  fprintf('Energy in the resistor %.1f J\n', E);
set_param([mdl '/R_inr'], 'R', '1');
out = sim(mdl);  fprintf('Hot thermistor, 1 Ohm: ');  say(out);
set_param([mdl '/R_inr'], 'R', '10');  set_param([mdl '/Relay_on'], 'Time', '0');  set_param([mdl '/C_bus'], 'vc', '200');
out = sim(mdl);  fprintf('Mains back at 200 V bus, relay still closed: ');  say(out);
for n = {'i', 'vb'}, g7.back.(n{1}) = keep(out, n{1}); end

%% Step 5: a surge from the mains: varistor and bypass diode
set_param([mdl '/Mains'], 'Phase', '0');  set_param([mdl '/C_bus'], 'vc', '400');  set_param([mdl '/R_line'], 'R', '2');
delete_line(mdl, 'Mains/1', 'S2PS_v/1');
add_block(A,  [mdl '/v_all'], 'Inputs', '++', 'Orientation', 'left', 'Position', pos(220, 385, 20, 70));
add_block(ST, [mdl '/Surge'], 'Time', '0.005', 'Before', '0', 'After', '1031', 'Orientation', 'left', 'Position', pos(460, 460, 30, 30));
add_block(TF, [mdl '/Shape'], 'Numerator', '[68.2e-6 0]', 'Denominator', '[68.2e-6*0.405e-6 68.605e-6 1]', 'Orientation', 'left', 'Position', pos(280, 453, 130, 44));
wire('Mains/1', 'v_all/1');  wire('Surge/1', 'Shape/1');  wire('Shape/1', 'v_all/2');  wire('v_all/1', 'S2PS_v/1');
add_block(RES, [mdl '/R_load'], 'Orientation', 'down', 'Position', pos(1260, 230, 20, 40), 'R', '533');
wire('C_bus/LConn 1', 'R_load/LConn 1');  wire('C_bus/RConn 1', 'R_load/RConn 1');
set_param([mdl '/D6'], 'Commented', 'on');
set_param(mdl, 'StopTime', '0.006', 'MaxStep', '1e-7');
out = sim(mdl);  fprintf('Surge, nothing against it: ');  say(out);
for n = {'i', 'vr', 'iL', 'vb'}, g7.s0.(n{1}) = keep(out, n{1}); end
add_block('ee_lib/Passive/Varistor', [mdl '/MOV'], 'Orientation', 'down', 'Position', pos(200, 130, 20, 40), 'vclamp', '700', 'ron', '0.2', 'roff', '1e8', 'rseries', '1e-4', 'c', '400');
add_block(IM, [mdl '/I_mov'], 'Orientation', 'down', 'Position', pos(190, 180, 40, 40));
wire('R_line/RConn 1', 'MOV/LConn 1');    wire('MOV/RConn 1', 'I_mov/LConn 1');  wire('I_mov/RConn 2', 'V_ac/RConn 2');
add_block(P2S, [mdl '/PS_im'], 'Unit', 'A', 'Position', pos(280, 215, 30, 20));
add_block(DS, [mdl '/Show_I_mov'], 'Position', pos(380, 210, 90, 30));
wire('I_mov/RConn 1', 'PS_im/LConn 1');   wire('PS_im/1', 'Show_I_mov/1');  logs('PS_im', 'im');
out = sim(mdl);  fprintf('Varistor: ');  say(out);
for n = {'i', 'vr', 'iL', 'vb', 'im'}, g7.s1.(n{1}) = keep(out, n{1}); end
fprintf('Highest varistor current %.0f A\n', max(g7.s1.im.y));
set_param([mdl '/D6'], 'Commented', 'off');
out = sim(mdl);  fprintf('Varistor and bypass diode: ');  say(out);
for n = {'i', 'vr', 'iL', 'vb', 'im'}, g7.s2.(n{1}) = keep(out, n{1}); end
fprintf('Highest varistor current %.0f A\n', max(g7.s2.im.y));

%% Step 6: a second model: the mains as a test laboratory sees it, and a noise meter
mdl = 'emi_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);  open_system(mdl);
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');
ph   = @(b, k) getfield(get_param([mdl '/' b], 'PortHandles'), 'Outport', {k});                      %#ok<GFLD>
logs = @(b, n) set_param(ph(b, 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', n);
add_block(REF, [mdl '/Earth'], 'Position', pos(35, 440, 30, 30));
add_block(SOL, [mdl '/Solver'], 'Position', pos(95, 445, 60, 30));
q = {'L', 60, 'down'; 'N', 330, 'down'};                                % line and neutral, each with 50 uH and 50 Ohm
for k = 1:2
    y = q{k,2};
    add_block(IND, [mdl '/L_' q{k,1}], 'Position', pos(110, y, 50, 20), 'l', '50e-6', 'r', '0.01');
    add_block(CAP, [mdl '/C_' q{k,1}], 'Orientation', 'down', 'Position', pos(220, y + 30, 20, 40), 'c', '0.1e-6', 'r', '1e-3');
    add_block(RES, [mdl '/R_' q{k,1}], 'Orientation', 'down', 'Position', pos(220, y + 100, 20, 40), 'R', '50');
    add_block(VM, [mdl '/V_' q{k,1}], 'Position', pos(290, y + 95, 40, 50));
    add_block(P2S, [mdl '/PS_' q{k,1}], 'Unit', 'V', 'Position', pos(370, y + 130, 30, 20));
    add_block(GO, [mdl '/To_' q{k,1}], 'GotoTag', ['v' q{k,1}], 'Position', pos(430, y + 128, 50, 24));
    add_block(REF, [mdl '/Earth_' q{k,1}], 'Position', pos(215, y + 170, 30, 30));
    wire('Earth/LConn 1', ['L_' q{k,1} '/LConn 1']);  wire(['L_' q{k,1} '/RConn 1'], ['C_' q{k,1} '/LConn 1']);  wire(['C_' q{k,1} '/RConn 1'], ['R_' q{k,1} '/LConn 1']);
    wire(['R_' q{k,1} '/LConn 1'], ['V_' q{k,1} '/LConn 1']);  wire(['R_' q{k,1} '/RConn 1'], ['V_' q{k,1} '/RConn 2']);  wire(['R_' q{k,1} '/RConn 1'], ['Earth_' q{k,1} '/LConn 1']);
    wire(['V_' q{k,1} '/RConn 1'], ['PS_' q{k,1} '/LConn 1']);  wire(['PS_' q{k,1} '/1'], ['To_' q{k,1} '/1']);
end
wire('Earth/LConn 1', 'Solver/RConn 1');
add_block(CAP, [mdl '/C_in'], 'Orientation', 'down', 'Position', pos(820, 180, 20, 40), 'c', '0.47e-6', 'r', '0.01');
add_block('fl_lib/Electrical/Electrical Sources/Controlled Current Source', [mdl '/I_rip'], 'Position', pos(900, 180, 40, 40));
add_block(S2P, [mdl '/S2PS_i'], 'Unit', 'A', 'Orientation', 'left', 'Position', pos(990, 190, 20, 20));
add_block(RS, [mdl '/Ripple'], 'rep_seq_t', '[0 2.5e-6 1e-5]', 'rep_seq_y', '[-0.625 0.625 -0.625]', 'Orientation', 'left', 'Position', pos(1050, 185, 40, 30));
wire('L_L/RConn 1', 'C_in/LConn 1');      wire('L_N/RConn 1', 'C_in/RConn 1');
wire('C_in/LConn 1', 'I_rip/LConn 1');    wire('C_in/RConn 1', 'I_rip/RConn 2');
wire('Ripple/1', 'S2PS_i/1');             wire('S2PS_i/RConn 1', 'I_rip/RConn 1');
% the meter: differential and common part, and the 200 kHz component of each in dB above 1 uV
mx = 1200;
add_block(FR, [mdl '/M_L'], 'GotoTag', 'vL', 'Position', pos(mx, 58, 50, 24));   add_block(FR, [mdl '/M_N'], 'GotoTag', 'vN', 'Position', pos(mx, 148, 50, 24));
add_block(A, [mdl '/minus'], 'Inputs', '+-', 'Position', pos(mx + 100, 110, 20, 50));   add_block(A, [mdl '/plus'], 'Inputs', '++', 'Position', pos(mx + 100, 190, 20, 50));
add_block(G, [mdl '/half_d'], 'Gain', '0.5', 'Position', pos(mx + 150, 120, 40, 30));    add_block(G, [mdl '/half_c'], 'Gain', '0.5', 'Position', pos(mx + 150, 200, 40, 30));
add_block(MX, [mdl '/three'], 'Inputs', '3', 'Position', pos(mx + 225, 40, 6, 220));
add_block(SW, [mdl '/sin_2'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*200e3', 'Position', pos(mx + 225, 290, 40, 30));
add_block(SW, [mdl '/cos_2'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*200e3', 'Phase', 'pi/2', 'Position', pos(mx + 225, 350, 40, 30));
add_block(X, [mdl '/x_sin'], 'Position', pos(mx + 310, 135, 30, 50));    add_block(X, [mdl '/x_cos'], 'Position', pos(mx + 310, 235, 30, 50));
add_block(MX, [mdl '/six'], 'Inputs', '2', 'Position', pos(mx + 375, 140, 6, 140));
add_block(IN, [mdl '/Area'], 'Position', pos(mx + 410, 195, 30, 30));
add_block(ZH, [mdl '/Sample'], 'SampleTime', '1e-3', 'Position', pos(mx + 465, 193, 40, 34));
add_block(UD, [mdl '/Before'], 'SampleTime', '1e-3', 'Position', pos(mx + 525, 247, 40, 34));
add_block(A, [mdl '/Rise'], 'Inputs', '+-', 'Position', pos(mx + 590, 197, 20, 80));
add_block(G, [mdl '/by_T'], 'Gain', '1e3', 'Position', pos(mx + 635, 222, 50, 30));
add_block(X, [mdl '/square'], 'Position', pos(mx + 715, 217, 30, 40));
add_block(DX, [mdl '/a_b'], 'Outputs', '[3 3]', 'Position', pos(mx + 775, 190, 6, 95));
add_block(A, [mdl '/sum_ab'], 'Inputs', '++', 'Position', pos(mx + 815, 195, 20, 85));
add_block(SQ, [mdl '/rms'], 'Position', pos(mx + 860, 222, 30, 30));
add_block(SAT, [mdl '/not_0'], 'UpperLimit', '1e4', 'LowerLimit', '1e-9', 'Position', pos(mx + 915, 222, 30, 30));
add_block('simulink/Math Operations/Math Function', [mdl '/log10'], 'Operator', 'log10', 'Position', pos(mx + 970, 222, 40, 30));
add_block(G, [mdl '/times_20'], 'Gain', '20', 'Position', pos(mx + 1035, 222, 40, 30));
add_block('simulink/Math Operations/Bias', [mdl '/micro'], 'Bias', '120', 'Position', pos(mx + 1100, 222, 40, 30));
add_block(DX, [mdl '/show'], 'Outputs', '3', 'Position', pos(mx + 1170, 150, 6, 170));
show = {'line', 'DM', 'CM'};
for k = 1:3, add_block(DS, [mdl '/Show_' show{k}], 'Position', pos(mx + 1230, 162 + 57*(k - 1), 90, 30));  wire(sprintf('show/%d', k), ['Show_' show{k} '/1']); end
conn = {'M_L/1','three/1';  'M_L/1','minus/1';  'M_N/1','minus/2';  'M_L/1','plus/1';  'M_N/1','plus/2';  'minus/1','half_d/1';  'plus/1','half_c/1';  'half_d/1','three/2';  'half_c/1','three/3'; ...
        'three/1','x_sin/1';  'sin_2/1','x_sin/2';  'three/1','x_cos/1';  'cos_2/1','x_cos/2';  'x_sin/1','six/1';  'x_cos/1','six/2';  'six/1','Area/1'; ...
        'Area/1','Sample/1';  'Sample/1','Rise/1';  'Sample/1','Before/1';  'Before/1','Rise/2';  'Rise/1','by_T/1';  'by_T/1','square/1';  'by_T/1','square/2'; ...
        'square/1','a_b/1';  'a_b/1','sum_ab/1';  'a_b/2','sum_ab/2';  'sum_ab/1','rms/1';  'rms/1','not_0/1';  'not_0/1','log10/1';  'log10/1','times_20/1';  'times_20/1','micro/1';  'micro/1','show/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
for k = 1:3, set_param(ph('show', k), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', ['m_' show{k}]); end
logs('PS_L', 'vL');  logs('PS_N', 'vN');
sayn = @(o) fprintf('Show_line %.1f dBuV, Show_DM %.1f dBuV, Show_CM %.1f dBuV\n', last(o, 'm_line'), last(o, 'm_DM'), last(o, 'm_CM'));
set_param(mdl, 'Solver', 'ode23tb', 'StopTime', '0.008', 'MaxStep', '5e-8', 'RelTol', '1e-5', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
out = sim(mdl);  fprintf('No filter: ');  sayn(out);  g7.n0 = g7_spectrum(out);

%% Step 7: the differential-mode filter
loose  = @() delete_line(find_system(mdl, 'FindAll', 'on', 'SearchDepth', 1, 'Type', 'line', 'Connected', 'off'));
drop   = @(b) cellfun(@(x) delete_block([mdl '/' x]), b);
port   = @(b, s, k) max(0, getfield(get_param([mdl '/' b], 'LineHandles'), s, {k}));                  %#ok<GFLD>
unwire = @(b, s, k) arrayfun(@(h) delete_line(h), nonzeros(port(b, s, k)));
add_block(CAP, [mdl '/C_x2'], 'Orientation', 'down', 'Position', pos(740, 180, 20, 40), 'c', '1e-6', 'r', '0.02');
wire('C_in/LConn 1', 'C_x2/LConn 1');     wire('C_in/RConn 1', 'C_x2/RConn 1');
out = sim(mdl);  fprintf('1 uF more: ');  sayn(out);
for b = {'C_in', 'C_x2'}, unwire(b{1}, 'LConn', 1);  unwire(b{1}, 'RConn', 1); end
unwire('L_L', 'RConn', 1);  unwire('L_N', 'RConn', 1);  unwire('C_L', 'LConn', 1);  unwire('C_N', 'LConn', 1);  unwire('I_rip', 'LConn', 1);  unwire('I_rip', 'RConn', 2);  loose();
add_block(IND, [mdl '/L_d1'], 'Position', pos(610, 60, 50, 20), 'l', '100e-6', 'r', '0.05');
add_block(IND, [mdl '/L_d2'], 'Position', pos(610, 330, 50, 20), 'l', '100e-6', 'r', '0.05');
add_block(CAP, [mdl '/C_x1'], 'Orientation', 'down', 'Position', pos(530, 180, 20, 40), 'c', '1e-6', 'r', '0.02');
wire('L_L/RConn 1', 'C_L/LConn 1');       wire('L_N/RConn 1', 'C_N/LConn 1');
wire('L_L/RConn 1', 'C_x1/LConn 1');      wire('L_N/RConn 1', 'C_x1/RConn 1');
wire('C_x1/LConn 1', 'L_d1/LConn 1');     wire('C_x1/RConn 1', 'L_d2/LConn 1');
wire('L_d1/RConn 1', 'C_x2/LConn 1');     wire('L_d2/RConn 1', 'C_x2/RConn 1');
wire('C_x2/LConn 1', 'C_in/LConn 1');     wire('C_x2/RConn 1', 'C_in/RConn 1');
wire('C_in/LConn 1', 'I_rip/LConn 1');    wire('C_in/RConn 1', 'I_rip/RConn 2');
out = sim(mdl);  fprintf('Differential filter: ');  sayn(out);  g7.n1 = g7_spectrum(out);

%% Step 8: common-mode noise, the common-mode choke, Y capacitors and a shield
add_block(SRC, [mdl '/V_drain'], 'Position', pos(900, 360, 40, 40));
add_block(S2P, [mdl '/S2PS_d'], 'Unit', 'V', 'Orientation', 'left', 'Position', pos(990, 370, 20, 20));
add_block(TF, [mdl '/Edges'], 'Numerator', '[1]', 'Denominator', '[2e-8 1]', 'Orientation', 'left', 'Position', pos(1050, 360, 80, 40));
add_block(PG, [mdl '/Drain'], 'Amplitude', '400', 'Period', '1e-5', 'PulseWidth', '75', 'PhaseDelay', '2.5e-6', 'Orientation', 'left', 'Position', pos(1170, 365, 40, 30));
add_block(CAP, [mdl '/C_par'], 'Position', pos(820, 455, 40, 20), 'Orientation', 'left', 'c', '100e-12', 'r', '1');
add_block(REF, [mdl '/Earth_P'], 'Position', pos(755, 500, 30, 30));
wire('Drain/1', 'Edges/1');               wire('Edges/1', 'S2PS_d/1');           wire('S2PS_d/RConn 1', 'V_drain/RConn 1');
wire('C_in/RConn 1', 'V_drain/RConn 2');  wire('V_drain/LConn 1', 'C_par/LConn 1');  wire('C_par/RConn 1', 'Earth_P/LConn 1');
out = sim(mdl);  fprintf('Drain with 100 pF to earth: ');  sayn(out);  g7.n2 = g7_spectrum(out);
drop({'L_d1', 'L_d2'});  loose();
add_block('fl_lib/Electrical/Electrical Elements/Mutual Inductor', [mdl '/T_cm'], 'Position', pos(605, 170, 60, 60), 'L1', '15', 'L1_unit', 'mH', 'L2', '15', 'L2_unit', 'mH', 'k', '1 - 0.1/15');
add_block(RES, [mdl '/R_core'], 'Position', pos(615, 100, 40, 20), 'R', '47e3');
wire('C_x1/LConn 1', 'T_cm/LConn 1');     wire('T_cm/LConn 2', 'C_x2/LConn 1');
wire('C_x1/RConn 1', 'T_cm/RConn 1');     wire('T_cm/RConn 2', 'C_x2/RConn 1');
wire('C_x1/LConn 1', 'R_core/LConn 1');   wire('R_core/RConn 1', 'C_x2/LConn 1');
out = sim(mdl);  fprintf('Common-mode choke: ');  sayn(out);
add_block(CAP, [mdl '/C_y1'], 'Orientation', 'down', 'Position', pos(690, 400, 20, 40), 'c', '4.7e-9', 'r', '0.05');
add_block(CAP, [mdl '/C_y2'], 'Orientation', 'down', 'Position', pos(750, 400, 20, 40), 'c', '4.7e-9', 'r', '0.05');
wire('C_x2/LConn 1', 'C_y1/LConn 1');     wire('C_x2/RConn 1', 'C_y2/LConn 1');
add_block(REF, [mdl '/Earth_Y'], 'Position', pos(685, 480, 30, 30));
wire('C_y1/RConn 1', 'Earth_Y/LConn 1');  wire('C_y2/RConn 1', 'C_y1/RConn 1');
out = sim(mdl);  fprintf('Choke and Y capacitors: ');  sayn(out);
set_param([mdl '/C_par'], 'c', '10e-12');
out = sim(mdl);  fprintf('And a shield, 10 pF: ');  sayn(out);  g7.n3 = g7_spectrum(out);

%% Step 9: a third model: what stays on the plug
mdl = 'plug_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);  open_system(mdl);
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');
ph   = @(b, k) getfield(get_param([mdl '/' b], 'PortHandles'), 'Outport', {k});                      %#ok<GFLD>
logs = @(b, n) set_param(ph(b, 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', n);
add_block(SRC, [mdl '/V_ac'], 'Position', pos(60, 180, 40, 40));
add_block(S2P, [mdl '/S2PS_v'], 'Unit', 'V', 'Orientation', 'left', 'Position', pos(150, 190, 20, 20));
add_block(SW, [mdl '/Mains'], 'Amplitude', '264*sqrt(2)', 'Frequency', '2*pi*50', 'Orientation', 'left', 'Position', pos(215, 183, 40, 34));
add_block(RES, [mdl '/R_line'], 'Position', pos(110, 80, 40, 20), 'R', '0.4');
add_block(SPST, [mdl '/Plug'], 'Position', pos(240, 60, 40, 40), 'R_closed', '0.01', 'G_open', '1e-10', 'Threshold', '0.5');
add_block(ST, [mdl '/Pull_it'], 'Time', '0.025', 'Before', '1', 'After', '0', 'Position', pos(110, 20, 30, 30));
add_block(S2P, [mdl '/S2PS_p'], 'Position', pos(185, 25, 20, 20));
add_block(CAP, [mdl '/C_x'], 'Orientation', 'down', 'Position', pos(350, 180, 20, 40), 'c', '2e-6', 'r', '0.02');
add_block(IM, [mdl '/I_b'], 'Orientation', 'down', 'Position', pos(510, 110, 40, 40));
add_block(RES, [mdl '/R_bleed'], 'Orientation', 'down', 'Position', pos(520, 230, 20, 40), 'R', '1e6');
add_block(VM, [mdl '/V_plug'], 'Position', pos(640, 175, 40, 50));
add_block(REF, [mdl '/Earth'], 'Position', pos(345, 330, 30, 30));
add_block(SOL, [mdl '/Solver'], 'Position', pos(410, 335, 60, 30));
add_block(P2S, [mdl '/PS_ib'], 'Unit', 'A', 'Position', pos(600, 60, 30, 20));  add_block(P2S, [mdl '/PS_v'], 'Unit', 'V', 'Position', pos(720, 240, 30, 20));
add_block(X, [mdl '/p'], 'Position', pos(850, 60, 30, 50));                      add_block(IN, [mdl '/E'], 'Position', pos(910, 70, 30, 30));
add_block(G, [mdl '/mW'], 'Gain', '50*1e3', 'Position', pos(970, 70, 60, 30));   add_block(DS, [mdl '/Show_mW'], 'Position', pos(1070, 70, 90, 30));
add_block(DS, [mdl '/Show_v'], 'Position', pos(1070, 235, 90, 30));               add_block(SC, [mdl '/Scope'], 'Position', pos(1090, 150, 40, 40));
conn = {'Mains/1','S2PS_v/1';  'S2PS_v/RConn 1','V_ac/RConn 1';  'V_ac/LConn 1','R_line/LConn 1';  'R_line/RConn 1','Plug/LConn 2';  'Pull_it/1','S2PS_p/1';  'S2PS_p/RConn 1','Plug/LConn 1'; ...
        'Plug/RConn 1','C_x/LConn 1';  'C_x/LConn 1','I_b/LConn 1';  'I_b/RConn 2','R_bleed/LConn 1';  'C_x/LConn 1','V_plug/LConn 1';  'V_ac/RConn 2','C_x/RConn 1'; ...
        'C_x/RConn 1','R_bleed/RConn 1';  'C_x/RConn 1','V_plug/RConn 2';  'C_x/RConn 1','Earth/LConn 1';  'Earth/LConn 1','Solver/RConn 1'; ...
        'I_b/RConn 1','PS_ib/LConn 1';  'V_plug/RConn 1','PS_v/LConn 1';  'PS_ib/1','p/1';  'PS_v/1','p/2';  'p/1','E/1';  'E/1','mW/1';  'mW/1','Show_mW/1';  'PS_v/1','Show_v/1';  'PS_v/1','Scope/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('PS_v', 'v');  logs('mW', 'mW');
set_param(mdl, 'Solver', 'ode23tb', 'StopTime', '2.025', 'MaxStep', '2e-4', 'RelTol', '1e-5', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
for a = {'1e6', '510e3'}
    set_param([mdl '/R_bleed'], 'R', a{1});
    set_param(mdl, 'StopTime', '2.025');  out = sim(mdl);  v = keep(out, 'v');  g7.(['b' num2str(numel(a{1}))]) = v;
    [~, k] = min(abs(v.t - 1.025));  fprintf('R_bleed %s: 1 s after the plug was pulled %.1f V, 2 s after it Show_v %.1f V\n', a{1}, v.y(k), v.y(end));
end
set_param([mdl '/Mains'], 'Amplitude', '230*sqrt(2)');  set_param(mdl, 'StopTime', '0.02');
out = sim(mdl);  fprintf('510 kOhm at 230 V, one line cycle: Show_mW %.1f mW\n', last(out, 'mW'));
set_param([mdl '/Mains'], 'Amplitude', '264*sqrt(2)');

%% Step 10: active discharge: connect the resistor only when the mains is gone
drop  = @(b) cellfun(@(x) delete_block([mdl '/' x]), b);
loose = @() delete_line(find_system(mdl, 'FindAll', 'on', 'SearchDepth', 1, 'Type', 'line', 'Connected', 'off'));
drop({'R_bleed'});  loose();
add_block(SPST, [mdl '/S_dis'], 'Orientation', 'down', 'Position', pos(510, 180, 40, 40), 'R_closed', '10', 'G_open', '1e-10', 'Threshold', '0.5');
add_block(RES, [mdl '/R_dis'], 'Orientation', 'down', 'Position', pos(520, 250, 20, 40), 'R', '27e3');
add_block(FR, [mdl '/At_on'], 'GotoTag', 'on', 'Position', pos(395, 178, 50, 24));  add_block(S2P, [mdl '/S2PS_s'], 'Position', pos(465, 180, 20, 20));
add_block(GO, [mdl '/To_v'], 'GotoTag', 'v', 'Position', pos(800, 285, 50, 24));
dy = 440;
add_block(FR, [mdl '/In_v'], 'GotoTag', 'v', 'Position', pos(60, dy + 3, 50, 24));
add_block(TF, [mdl '/Sense'], 'Numerator', '[1]', 'Denominator', '[1e-5 1]', 'Position', pos(135, dy - 5, 75, 40));
add_block(RL, [mdl '/sign'], 'OnSwitchValue', '10', 'OffSwitchValue', '-10', 'OnOutputValue', '1', 'OffOutputValue', '-1', 'Position', pos(245, dy, 40, 30));
add_block(K, [mdl '/clock_1'], 'Value', '1', 'Position', pos(245, dy - 60, 40, 30));
add_block(IN, [mdl '/Timer'], 'ExternalReset', 'either', 'Position', pos(340, dy - 48, 40, 54));
add_block(RL, [mdl '/too_long'], 'OnSwitchValue', '0.04', 'OffSwitchValue', '0.04', 'OnOutputValue', '1', 'OffOutputValue', '0', 'Position', pos(430, dy - 36, 40, 30));
add_block(GO, [mdl '/To_on'], 'GotoTag', 'on', 'Position', pos(520, dy - 33, 50, 24));
conn = {'I_b/RConn 2','S_dis/LConn 2';  'S_dis/RConn 1','R_dis/LConn 1';  'R_dis/RConn 1','C_x/RConn 1';  'At_on/1','S2PS_s/1';  'S2PS_s/RConn 1','S_dis/LConn 1';  'PS_v/1','To_v/1'; ...
        'In_v/1','Sense/1';  'Sense/1','sign/1';  'clock_1/1','Timer/1';  'sign/1','Timer/2';  'Timer/1','too_long/1';  'too_long/1','To_on/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
logs('Timer', 'timer');
set_param(mdl, 'StopTime', '0.3', 'MaxStep', '1e-4');  out = sim(mdl);  g7.act = keep(out, 'v');  g7.tim = keep(out, 'timer');  v = g7.act;
f = @(u) (v.t(find(v.t > 0.025 & abs(v.y) < u, 1)) - 0.025)*1e3;
fprintf('Limit 40 ms: below 60 V after %.0f ms, below 34 V after %.0f ms, Show_v at the end %.1f V\n', f(60), f(34), v.y(end));
set_param([mdl '/Mains'], 'Amplitude', '230*sqrt(2)');  set_param(mdl, 'StopTime', '0.02');
out = sim(mdl);  fprintf('Limit 40 ms at 230 V, one line cycle: Show_mW %.2f mW\n', last(out, 'mW'));
set_param([mdl '/too_long'], 'OnSwitchValue', '0.008', 'OffSwitchValue', '0.008');
out = sim(mdl);  fprintf('Limit 8 ms at 230 V, one line cycle: Show_mW %.1f mW\n', last(out, 'mW'));  g7.bad = keep(out, 'v');
set_param([mdl '/too_long'], 'OnSwitchValue', '0.04', 'OffSwitchValue', '0.04');  set_param([mdl '/Mains'], 'Amplitude', '264*sqrt(2)');

%% Step 11: a fourth model: the brownout detector
mdl = 'guard_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);  open_system(mdl);
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');
ph   = @(b, k) getfield(get_param([mdl '/' b], 'PortHandles'), 'Outport', {k});                      %#ok<GFLD>
logs = @(b, n) set_param(ph(b, 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', n);
add_block(RS, [mdl '/U_grid'], 'rep_seq_t', '[0 1 2 3 4]', 'rep_seq_y', '[90 90 60 90 90]', 'Position', pos(40, 45, 40, 30));
add_block(A, [mdl '/U'], 'Inputs', '+-', 'Position', pos(130, 47, 20, 60));
add_block(SW, [mdl '/sine'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50', 'Position', pos(130, 135, 40, 30));
add_block(X, [mdl '/v'], 'Position', pos(210, 65, 30, 50));
add_block(AB, [mdl '/v_abs'], 'Position', pos(270, 75, 30, 30));
add_block(G, [mdl '/k_div'], 'Gain', '0.0339', 'Position', pos(330, 75, 60, 30));
add_block(TF, [mdl '/Filter'], 'Numerator', '[1]', 'Denominator', '[0.1 1]', 'Position', pos(420, 70, 70, 40));
add_block(RL, [mdl '/Brownout'], 'OnSwitchValue', '2.5', 'OffSwitchValue', '2.195', 'OnOutputValue', '1', 'OffOutputValue', '0', 'Position', pos(530, 75, 40, 30));
add_block(GO, [mdl '/To_run'], 'GotoTag', 'run', 'Position', pos(630, 78, 50, 24));
add_block(GO, [mdl '/To_U'], 'GotoTag', 'U', 'Position', pos(210, 8, 50, 24));
% the converter in one line: voltage loop, input power, bus capacitor
y = 280;
add_block(K, [mdl '/V_set'], 'Value', '400', 'Position', pos(40, y + 5, 40, 30));
add_block(A, [mdl '/error'], 'Inputs', '+-', 'Position', pos(130, y + 5, 20, 90));
add_block(G, [mdl '/Kp'], 'Gain', '6.8', 'Position', pos(200, y, 50, 30));        add_block(G, [mdl '/Ki'], 'Gain', '107', 'Position', pos(200, y + 60, 50, 30));
add_block(IN, [mdl '/Int'], 'ExternalReset', 'rising', 'LimitOutput', 'on', 'UpperSaturationLimit', '360', 'LowerSaturationLimit', '0', 'Position', pos(290, y + 60, 40, 40));
add_block(FR, [mdl '/At_run'], 'GotoTag', 'run', 'Position', pos(200, y + 110, 50, 24));
add_block(A, [mdl '/P_sum'], 'Inputs', '++', 'Position', pos(370, y + 10, 20, 80));
add_block(SAT, [mdl '/P_max'], 'UpperLimit', '360', 'LowerLimit', '0', 'Position', pos(420, y + 35, 30, 30));
add_block(X, [mdl '/P_in'], 'Position', pos(530, y + 40, 30, 50));                 add_block(FR, [mdl '/At_run2'], 'GotoTag', 'run', 'Position', pos(445, y + 85, 50, 24));
add_block(X, [mdl '/p_t'], 'Position', pos(630, y + 25, 30, 50));                  add_block(SW, [mdl '/pulse'], 'Amplitude', '1', 'Bias', '1', 'Frequency', '2*pi*100', 'Phase', '-pi/2', 'Position', pos(570, y - 25, 40, 30));
add_block(A, [mdl '/p_C'], 'Inputs', '+-', 'Position', pos(700, y + 45, 20, 90));
add_block(X, [mdl '/i_C'], 'Inputs', '*/', 'Position', pos(770, y + 75, 30, 50));
add_block(IN, [mdl '/V_bus'], 'InitialCondition', '325', 'LimitOutput', 'on', 'UpperSaturationLimit', '1000', 'LowerSaturationLimit', '1', 'Position', pos(925, y + 85, 30, 30));
add_block(G, [mdl '/by_C'], 'Gain', '1/270e-6', 'Position', pos(830, y + 85, 65, 30));
add_block(GO, [mdl '/To_vb'], 'GotoTag', 'vb', 'Position', pos(990, y + 88, 50, 24));
add_block(FR, [mdl '/At_vb'], 'GotoTag', 'vb', 'Position', pos(40, y + 62, 50, 24));  add_block(FR, [mdl '/At_vb2'], 'GotoTag', 'vb', 'Position', pos(680, y + 160, 50, 24));
add_block(ST, [mdl '/P_load'], 'Time', '0.5', 'Before', '300', 'After', '300', 'Position', pos(400, y + 150, 30, 30));
add_block(FR, [mdl '/At_vb3'], 'GotoTag', 'vb', 'Position', pos(400, y + 208, 50, 24));
add_block(RL, [mdl '/Load_on'], 'OnSwitchValue', '380', 'OffSwitchValue', '320', 'OnOutputValue', '1', 'OffOutputValue', '0', 'Position', pos(490, y + 205, 40, 30));
add_block(X, [mdl '/p_load'], 'Position', pos(580, y + 150, 30, 50));
add_block(FR, [mdl '/At_U'], 'GotoTag', 'U', 'Position', pos(620, 218, 50, 24));   add_block(G, [mdl '/losses'], 'Gain', '1/0.95', 'Position', pos(620, 160, 55, 30));
add_block(X, [mdl '/I_new'], 'Inputs', '*/', 'Position', pos(720, 170, 30, 60));   add_block(TF, [mdl '/I'], 'Numerator', '[1]', 'Denominator', '[0.005 1]', 'Position', pos(780, 180, 80, 40));
add_block(GO, [mdl '/To_I'], 'GotoTag', 'I', 'Position', pos(895, 188, 50, 24));   add_block(FR, [mdl '/At_I'], 'GotoTag', 'I', 'Position', pos(0, 128, 50, 24));
add_block(G, [mdl '/Z_grid'], 'Gain', '1', 'Position', pos(70, 125, 40, 30));
mx = 1120;
add_block(FR, [mdl '/M_I'], 'GotoTag', 'I', 'Position', pos(mx, 58, 50, 24));      add_block(FR, [mdl '/M_vb'], 'GotoTag', 'vb', 'Position', pos(mx, 118, 50, 24));
add_block(MX, [mdl '/two'], 'Inputs', '2', 'Position', pos(mx + 90, 50, 6, 100));  add_block(MM, [mdl '/larger'], 'Function', 'max', 'Inputs', '2', 'Position', pos(mx + 140, 80, 30, 50));
add_block(ME, [mdl '/so_far'], 'Orientation', 'left', 'Position', pos(mx + 135, 160, 40, 30));  add_block(DX, [mdl '/highest'], 'Outputs', '2', 'Position', pos(mx + 220, 50, 6, 110));
add_block(DS, [mdl '/Show_I'], 'Position', pos(mx + 280, 60, 90, 30));             add_block(DS, [mdl '/Show_V'], 'Position', pos(mx + 280, 118, 90, 30));
add_block(SC, [mdl '/Scope'], 'Position', pos(mx + 290, 230, 40, 180));  set_param([mdl '/Scope'], 'NumInputPorts', '4');
tag = {'U', 'I', 'run', 'vb'};
for k = 1:4, add_block(FR, [mdl '/S_' tag{k}], 'GotoTag', tag{k}, 'Position', pos(mx + 180, 236 + 45*(k - 1), 50, 24));  wire(['S_' tag{k} '/1'], sprintf('Scope/%d', k)); end
conn = {'U_grid/1','U/1';  'At_I/1','Z_grid/1';  'Z_grid/1','U/2';  'U/1','v/1';  'U/1','To_U/1';  'sine/1','v/2';  'v/1','v_abs/1';  'v_abs/1','k_div/1';  'k_div/1','Filter/1';  'Filter/1','Brownout/1';  'Brownout/1','To_run/1'; ...
        'V_set/1','error/1';  'At_vb/1','error/2';  'error/1','Kp/1';  'error/1','Ki/1';  'Ki/1','Int/1';  'At_run/1','Int/2';  'Kp/1','P_sum/1';  'Int/1','P_sum/2';  'P_sum/1','P_max/1';  'P_max/1','P_in/1';  'At_run2/1','P_in/2'; ...
        'P_in/1','p_t/2';  'pulse/1','p_t/1';  'p_t/1','p_C/1';  'p_load/1','p_C/2';  'p_C/1','i_C/1';  'At_vb2/1','i_C/2';  'i_C/1','by_C/1';  'by_C/1','V_bus/1';  'V_bus/1','To_vb/1'; ...
        'P_load/1','p_load/1';  'At_vb3/1','Load_on/1';  'Load_on/1','p_load/2';  'P_in/1','losses/1';  'losses/1','I_new/1';  'At_U/1','I_new/2';  'I_new/1','I/1';  'I/1','To_I/1'; ...
        'M_I/1','two/1';  'M_vb/1','two/2';  'two/1','larger/1';  'so_far/1','larger/2';  'larger/1','so_far/1';  'larger/1','highest/1';  'highest/1','Show_I/1';  'highest/2','Show_V/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
c = {'U', 'U'; 'I', 'I'; 'Brownout', 'run'; 'V_bus', 'vb'; 'Filter', 'vf'};  for k = 1:5, logs(c{k,1}, c{k,2}); end
set_param(ph('highest', 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', 'm_I');  set_param(ph('highest', 2), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', 'm_V');
offs = @(o) sum(diff(squeeze(o.logsout.getElement('run').Values.Data)) < -0.5);
sayg = @(o) fprintf('Show_I %.2f A, Show_V %.1f V, switched off %d times\n', last(o, 'm_I'), last(o, 'm_V'), offs(o));
band = @(on, off) set_param([mdl '/Brownout'], 'OnSwitchValue', on, 'OffSwitchValue', off);
set_param(mdl, 'Solver', 'ode23tb', 'StopTime', '4', 'MaxStep', '5e-4', 'RelTol', '1e-5', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
band('0.5', '0.1');      out = sim(mdl);  fprintf('No detector: ');  sayg(out);  for n = {'U', 'I', 'run', 'vb'}, g7.g0.(n{1}) = keep(out, n{1}); end
band('2.35', '2.349');   out = sim(mdl);  fprintf('One threshold: ');  sayg(out);  for n = {'U', 'I', 'run', 'vb'}, g7.g1.(n{1}) = keep(out, n{1}); end
band('2.5', '2.195');    out = sim(mdl);  fprintf('82 V on, 72 V off: ');  sayg(out);  for n = {'U', 'I', 'run', 'vb'}, g7.g2.(n{1}) = keep(out, n{1}); end
r = g7.g2;  d = diff(r.run.y);  t = r.run.t(2:end);  g = @(x) interp1(r.U.t, r.U.y, x);
fprintf('Off at %.1f V, on again at %.1f V on the inlet\n', g(t(find(d < -0.5, 1)) - 1e-3), g(t(find(d > 0.5, 1, 'last')) - 1e-3));

%% Step 12: over-voltage protection, and its own divider
set_param([mdl '/U_grid'], 'rep_seq_t', '[0 1 2 3 4]', 'rep_seq_y', '[230 230 230 230 230]');  set_param([mdl '/P_load'], 'After', '30');
set_param(mdl, 'StopTime', '1', 'MaxStep', '2e-4');
out = sim(mdl);  fprintf('Load from 300 to 30 W, no protection: ');  sayg(out);  g7.o0 = keep(out, 'vb');
delete_line(mdl, 'At_vb/1', 'error/2');  delete_line(mdl, 'P_max/1', 'P_in/1');  delete_line(mdl, 'Kp/1', 'P_sum/1');  delete_line(mdl, 'Int/1', 'P_sum/2');  delete_line(mdl, 'P_sum/1', 'P_max/1');
add_block(G, [mdl '/Divider'], 'Gain', '1', 'Position', pos(60, y + 90, 40, 30));  set_param([mdl '/At_vb'], 'Position', pos(-30, y + 93, 50, 24));
add_block(RL, [mdl '/OVP'], 'OnSwitchValue', '420', 'OffSwitchValue', '408', 'OnOutputValue', '0', 'OffOutputValue', '1', 'Position', pos(160, y + 160, 40, 30));
add_block(X, [mdl '/allow'], 'Position', pos(455, y + 5, 30, 50));  set_param([mdl '/P_sum'], 'Position', pos(350, y - 10, 20, 80));  set_param([mdl '/P_max'], 'Position', pos(395, y + 15, 30, 30));
wire('Kp/1', 'P_sum/1');  wire('Int/1', 'P_sum/2');  wire('P_sum/1', 'P_max/1');
wire('At_vb/1', 'Divider/1');  wire('Divider/1', 'error/2');  wire('Divider/1', 'OVP/1');  wire('P_max/1', 'allow/1');  wire('OVP/1', 'allow/2');  wire('allow/1', 'P_in/1');
out = sim(mdl);  fprintf('OVP at 420 V: ');  sayg(out);  g7.o1 = keep(out, 'vb');
v = g7.o1;  k = find(v.t > 0.5 & v.y >= 419.9, 1);  j = find(v.t > v.t(k) & v.y < 408, 1);
fprintf('420 V reached %.1f ms after the load change, 408 V %.0f ms later\n', (v.t(k) - 0.5)*1e3, (v.t(j) - v.t(k))*1e3);
set_param([mdl '/Divider'], 'Gain', '1/1.12');
out = sim(mdl);  fprintf('Divider 12 %% wrong, OVP on the same divider: ');  sayg(out);  g7.o2 = keep(out, 'vb');
delete_line(mdl, 'Divider/1', 'OVP/1');
add_block(FR, [mdl '/Own_vb'], 'GotoTag', 'vb', 'Position', pos(60, y + 163, 50, 24));  wire('Own_vb/1', 'OVP/1');
out = sim(mdl);  fprintf('Divider 12 %% wrong, OVP with its own divider: ');  sayg(out);  g7.o3 = keep(out, 'vb');
set_param([mdl '/Divider'], 'Gain', '1');

%% Step 13: your own block: the brownout detector with a mask
set_param([mdl '/U_grid'], 'rep_seq_t', '[0 1 2 3 4]', 'rep_seq_y', '[90 90 60 90 90]');  set_param([mdl '/P_load'], 'After', '300');  set_param(mdl, 'StopTime', '4', 'MaxStep', '5e-4');
names = {'v_abs', 'k_div', 'Filter', 'Brownout'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'Line_Guard');
guard = [mdl '/Line_Guard'];
mk = Simulink.Mask.create(guard);                % same as Ctrl+M
mk.addParameter('Type', 'edit', 'Name', 'V_on', 'Prompt', 'Switch on above [V rms]', 'Value', '82');
mk.addParameter('Type', 'edit', 'Name', 'V_off', 'Prompt', 'Switch off below [V rms]', 'Value', '72');
mk.addParameter('Type', 'edit', 'Name', 'tau', 'Prompt', 'Filter time constant [s]', 'Value', '0.1');
set_param([guard '/k_div'], 'Gain', '2.5/(2*sqrt(2)/pi*V_on)');  set_param([guard '/Filter'], 'Denominator', '[tau 1]');  set_param([guard '/Brownout'], 'OffSwitchValue', '2.5*V_off/V_on');
out = sim(mdl);  fprintf('Mask 82 V, 72 V, 0.1 s: ');  sayg(out);
set_param(guard, 'V_on', '75', 'V_off', '55');
out = sim(mdl);  fprintf('Mask 75 V, 55 V, 0.1 s: ');  sayg(out);
set_param(guard, 'V_on', '82', 'V_off', '72');
