%% Circuit 013 Undeland snubber (one snubber for both switches of a half-bridge): the tested steps behind the PDF guide
% The guide Circuit_013_Undeland_Snubber_HandsOn_RevA.pdf builds this model with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V = 400;  I = 24.5;  f = 20e3;                     % bus, load current, switching frequency
L_s = 28.5e-6;  C_s = 129e-9;  R_s = 15;  C_ov = 10e-6;      % the snubber
t_e = 100e-9;                                      % length of one switching edge without a snubber (assumed)
P_hard = 2*(V*I*t_e/2)*f;
fprintf('Without the snubber: %.2f mJ per edge, %.1f W\n', V*I*t_e/2*1e3, P_hard);
fprintf('Current slope %.1f A/us, voltage slope %.0f V/us\n', V/L_s/1e6, I/C_s/1e6);
V_o = 0;
for k = 1:30, P_R = f*(C_s*(V + V_o)^2/2 + L_s*I^2/2);  V_o = sqrt(P_R*R_s);  end
fprintf('Heat in R_s %.0f W, V_ov %.0f V, highest V_CE about %.0f V\n', P_R, V_o, V + V_o);
Z = sqrt(L_s/C_s);  w = 1/sqrt(L_s*C_s);
t1 = L_s*I/V;  t2 = acos(1 - (V + V_o)/V)/w;  t3 = L_s*(V/Z)*sin(w*t2)/V_o;
fprintf('Z %.1f Ohm, hump %.1f A, peak I_C %.1f A\n', Z, V/Z, I + V/Z);
fprintf('Turn-on: %.2f us + %.2f us + %.1f us = %.1f us\n', t1*1e6, t2*1e6, t3*1e6, (t1 + t2 + t3)*1e6);
fprintf('Turn-off: ramp %.2f us + reset %.1f us = %.1f us\n', C_s*(V + V_o)/I*1e6, L_s*I/V_o*1e6, (C_s*(V + V_o)/I + L_s*I/V_o)*1e6);

%% Step 1: make a new, empty model
mdl = 'undeland_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: bus, half-bridge leg and load
DIODE = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
IGBT  = ['ee_lib/Semiconductors &' NL 'Converters/IGBT' NL '(Ideal,' NL 'Switching)'];
dset  = {'Vf', '0.8', 'Ron', '0.02', 'Goff', '1e-9'};     % the same settings for all normal diodes
qset  = {'Vf', '1.5', 'Ron', '0.02', 'Goff', '1e-9'};
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_bus'], ...
    'Orientation', 'down', 'Position', pos(60, 700, 40, 40), 'dc_voltage', '400');
add_block(IGBT, [mdl '/Q1'], 'Position', pos(400, 325, 40, 50), qset{:});
add_block(DIODE, [mdl '/D1'], 'Orientation', 'up', 'Position', pos(520, 335, 20, 30), dset{:});
add_block(IGBT, [mdl '/Q2'], 'Position', pos(400, 645, 40, 50), qset{:});
add_block(DIODE, [mdl '/D2'], 'Orientation', 'up', 'Position', pos(520, 655, 20, 30), dset{:});
add_block(DIODE, [mdl '/D_br'], 'Orientation', 'down', 'Position', pos(620, 655, 20, 30), ...
    'Vf', '1200', 'Ron', '0.02', 'Goff', '1e-9');
add_block('ee_lib/Sources/Current Source', [mdl '/I_load'], ...
    'Orientation', 'down', 'Position', pos(860, 645, 40, 40), 'dc_current', '24.5');
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_1'], 'PulseType', 'Time based', ...
    'Amplitude', '15', 'Period', '50e-6', 'PulseWidth', '38', 'PhaseDelay', '38e-6', 'Position', pos(210, 335, 30, 30));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_2'], 'PulseType', 'Time based', ...
    'Amplitude', '15', 'Period', '50e-6', 'PulseWidth', '50', 'PhaseDelay', '10e-6', 'Position', pos(210, 655, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_1'], 'Position', pos(310, 340, 20, 20));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_2'], 'Position', pos(310, 660, 20, 20));
wire('V_bus/LConn 1',  'Q1/RConn 1');            % bus -> top of the leg
wire('Q1/RConn 1',     'D1/RConn 1');            % each IGBT has a diode beside it
wire('Q1/RConn 2',     'D1/LConn 1');
wire('Q2/RConn 1',     'D2/RConn 1');
wire('Q2/RConn 2',     'D2/LConn 1');
wire('D2/RConn 1',     'D_br/LConn 1');          % breakdown path beside Q2
wire('D2/LConn 1',     'D_br/RConn 1');
wire('V_bus/RConn 1',  'Q2/RConn 2');            % the 0 V return
wire('D_br/RConn 1',   'I_load/RConn 1');
wire('Gate_1/1', 'S2PS_1/1');  wire('S2PS_1/RConn 1', 'Q1/LConn 1');
wire('Gate_2/1', 'S2PS_2/1');  wire('S2PS_2/RConn 1', 'Q2/LConn 1');

%% Step 3: ground, solver, meters and the scopes
CUR = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
VM  = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
P2S = 'nesl_utility/PS-Simulink Converter';  LOG = 'simulink/Sinks/To Workspace';
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], ...
    'Position', pos(170, 830, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(20, 830, 60, 30));
wire('V_bus/RConn 1', 'GND/LConn 1');
wire('V_bus/RConn 1', 'Solver/RConn 1');
add_block(CUR, [mdl '/I_C_meter'], 'Orientation', 'down', 'Position', pos(435, 530, 40, 40));
wire('Q1/RConn 2',        'I_C_meter/LConn 1');  % output node -> meter -> lower switch
wire('I_C_meter/RConn 2', 'Q2/RConn 1');
wire('D1/LConn 1',        'I_load/LConn 1');     % the load pushes its current into the output node
add_block(VM, [mdl '/V_CE_meter'], 'Position', pos(980, 640, 40, 50));
wire('D_br/LConn 1', 'V_CE_meter/LConn 1');  wire('I_load/RConn 1', 'V_CE_meter/RConn 2');
add_block(P2S, [mdl '/PS_V'], 'Unit', 'V', 'Position', pos(1360, 655, 30, 20));
add_block(P2S, [mdl '/PS_I'], 'Unit', 'A', 'Position', pos(1360, 545, 30, 20));
add_block(LOG, [mdl '/Log_V'], 'VariableName', 'vce', 'SaveFormat', 'Timeseries', 'Position', pos(1540, 650, 60, 30));
add_block(LOG, [mdl '/Log_I'], 'VariableName', 'ic', 'SaveFormat', 'Timeseries', 'Position', pos(1540, 540, 60, 30));
wire('V_CE_meter/RConn 1', 'PS_V/LConn 1');  wire('PS_V/1', 'Log_V/1');
wire('I_C_meter/RConn 1',  'PS_I/LConn 1');  wire('PS_I/1', 'Log_I/1');
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1720, 430, 40, 90));
port = @(b, side) get_param(getfield(get_param([mdl '/' b], 'PortHandles'), side), 'Position'); %#ok<GFLD>
to_scope = @(b, y, x) add_line(mdl, [port(b, 'Outport'); x, port(b, 'Outport')*[0; 1]; x, y; 1715, y]);   % a wire with corners at x
y_in = port('Scope', 'Inport');
to_scope('PS_V', y_in(2), 1420);

%% Step 4: solver settings and first run, without the snubber
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '110e-6', 'MaxStep', '2e-8', 'RelTol', '1e-6');
out = sim(mdl);
hi   = @(ts, a, b) max(ts.Data(ts.Time >= a & ts.Time < b));        % highest value between two times
at   = @(ts, t0) ts.Data(find(ts.Time < t0 - 1e-12, 1, 'last'));    % last value before t0
read = @(ts, t0) interp1(ts.Time(diff([-1; ts.Time]) > 0), ts.Data(diff([-1; ts.Time]) > 0), t0);   % a data cursor on a slope
area = @(t, y, a, b) trapz(t(t >= a & t <= b), y(t >= a & t <= b)); % what an Integrator adds up from a to b
fprintf('V_CE while off %.1f V, while on %.2f V\n', at(out.vce, 55e-6), at(out.vce, 80e-6));
fprintf('10 ns after the gate goes on: V_CE %.1f V, I_C %.1f A\n', at(out.vce, 60.01e-6), at(out.ic, 60.01e-6));

%% Step 5: add the snubber
lh = get_param([mdl '/V_bus'], 'LineHandles');
delete_line(lh.LConn(1));                        % cut the wire from the bus to the leg
add_block(CUR, [mdl '/I_L_meter'], 'Orientation', 'down', 'Position', pos(425, 100, 40, 40));
add_block('ee_lib/Passive/Inductor', [mdl '/L_s'], 'Orientation', 'down', ...
    'Position', pos(445, 200, 20, 40), 'l', '28.5e-6', 'g', '1e-5');       % g: core loss, 100 kOhm
add_block(DIODE, [mdl '/D_s'], 'Position', pos(645, 290, 30, 20), dset{:});
add_block(DIODE, [mdl '/D_ov'], 'Position', pos(815, 290, 30, 20), dset{:});
add_block('ee_lib/Passive/Capacitor', [mdl '/C_s'], 'Orientation', 'down', ...
    'Position', pos(700, 370, 20, 40), 'c', '129e-9', 'r', '0');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_ov'], 'Orientation', 'up', ...
    'Position', pos(920, 160, 20, 40), 'c', '10e-6', 'r', '0', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '78');
add_block('ee_lib/Passive/Resistor', [mdl '/R_s'], ...
    'Orientation', 'up', 'Position', pos(820, 160, 20, 40), 'R', '15');
wire('V_bus/LConn 1',     'I_L_meter/LConn 1');  % bus -> meter -> L_s -> top of the leg
wire('I_L_meter/RConn 2', 'L_s/LConn 1');
wire('L_s/RConn 1',       'Q1/RConn 1');
wire('D1/RConn 1',        'D_s/LConn 1');        % top of the leg -> D_s -> node B -> D_ov -> C_ov
wire('D_s/RConn 1',       'D_ov/LConn 1');
wire('D_s/RConn 1',       'C_s/LConn 1');        % C_s from node B to the output node
wire('C_s/RConn 1',       'D1/LConn 1');
wire('D_ov/RConn 1',      'C_ov/LConn 1');
wire('D_ov/RConn 1',      'R_s/LConn 1');
wire('C_ov/RConn 1',      'R_s/RConn 1');
wire('R_s/RConn 1',       'I_L_meter/LConn 1');  % C_ov and R_s go back to the bus
add_block(VM, [mdl '/V_Cs_meter'], 'Position', pos(940, 365, 40, 50));
wire('C_s/LConn 1', 'V_Cs_meter/LConn 1');  wire('C_s/RConn 1', 'V_Cs_meter/RConn 2');
add_block(VM, [mdl '/V_ov_meter'], 'Orientation', 'right', 'Position', pos(1080, 155, 40, 50));
wire('C_ov/LConn 1', 'V_ov_meter/LConn 1');  wire('C_ov/RConn 1', 'V_ov_meter/RConn 2');
add_block(P2S, [mdl '/PS_C'],  'Unit', 'V', 'Position', pos(1360, 380, 30, 20));
add_block(P2S, [mdl '/PS_L'],  'Unit', 'A', 'Position', pos(1360, 110, 30, 20));
add_block(P2S, [mdl '/PS_ov'], 'Unit', 'V', 'Position', pos(1360, 240, 30, 20));
add_block(LOG, [mdl '/Log_C'],  'VariableName', 'vcs', 'SaveFormat', 'Timeseries', 'Position', pos(1540, 375, 60, 30));
add_block(LOG, [mdl '/Log_L'],  'VariableName', 'il', 'SaveFormat', 'Timeseries', 'Position', pos(1540, 105, 60, 30));
add_block(LOG, [mdl '/Log_ov'], 'VariableName', 'vov', 'SaveFormat', 'Timeseries', 'Position', pos(1540, 235, 60, 30));
wire('V_Cs_meter/RConn 1', 'PS_C/LConn 1');   wire('PS_C/1', 'Log_C/1');
wire('I_L_meter/RConn 1',  'PS_L/LConn 1');   wire('PS_L/1', 'Log_L/1');
wire('V_ov_meter/RConn 1', 'PS_ov/LConn 1');  wire('PS_ov/1', 'Log_ov/1');
out = sim(mdl);
slope = @(ts, a, b) (read(ts, b) - read(ts, a))/(b - a)/1e6;             % per microsecond
fprintf('Turn-on: I_C 0.5 us after %.1f A, 1.5 us after %.1f A, slope %.1f A/us\n', ...
    read(out.ic, 60.5e-6), read(out.ic, 61.5e-6), slope(out.ic, 60.5e-6, 61.5e-6));
fprintf('Highest I_C %.1f A, V_Cs then rises to %.0f V\n', hi(out.ic, 60e-6, 85e-6), hi(out.vcs, 60e-6, 85e-6));
fprintf('Turn-off: V_CE 0.5 us after %.0f V, 1.5 us after %.0f V, slope %.0f V/us\n', ...
    read(out.vce, 85.5e-6), read(out.vce, 86.5e-6), slope(out.vce, 85.5e-6, 86.5e-6));
fprintf('Highest V_CE %.0f V\n', hi(out.vce, 85e-6, 109e-6));

%% Step 6: the current of L_s and the heat in R_s
E_R = @(o, R, a, b) area(o.vov.Time, o.vov.Data.^2/R, a, b);         % heat in R_s, in J
t0 = @(ts, a) ts.Time(find(ts.Time > a & abs(ts.Data) < 0.1, 1));    % first time after a without current
fprintf('I_L while Q2 is off %.1f A, highest %.1f A, at zero %.1f us after turn-on\n', ...
    at(out.il, 59e-6), hi(out.il, 60e-6, 85e-6), (t0(out.il, 64e-6) - 60e-6)*1e6);
t8 = out.il.Time(find(out.il.Time > 85e-6 & out.il.Data < -24.4, 1));
fprintf('After turn-off L_s has the full current again after %.1f us\n', (t8 - 85e-6)*1e6);
E1 = E_R(out, 15, 35e-6, 85e-6);
fprintf('V_ov at 35 us %.1f V, at 85 us %.1f V\n', at(out.vov, 35e-6), at(out.vov, 85e-6));
fprintf('Meter for R_s %.4g V2s, heat in R_s %.1f mJ in one cycle, times 20 kHz: %.0f W\n', E1*15, E1*1e3, E1*20e3);

%% Step 7: experiments - smaller parts, then R_s, then the load current the other way
sets = [28.5 129 78; 8 47 40; 2 10 18];                   % L_s in uH, C_s in nF, V_ov at the start
rl = zeros(3, 6);
for k = 1:3
    set_param([mdl '/L_s'], 'l', sprintf('%ge-6', sets(k,1)));  set_param([mdl '/C_s'], 'c', sprintf('%ge-9', sets(k,2)));
    set_param([mdl '/C_ov'], 'vc', num2str(sets(k,3)));
    out = sim(mdl);
    rl(k, :) = [400/sets(k,1), 24.5/sets(k,2)*1e3, hi(out.vce, 85e-6, 109e-6), hi(out.ic, 60e-6, 85e-6), ...
        20e3*E_R(out, 15, 35e-6, 85e-6), at(out.vov, 85e-6) - at(out.vov, 35e-6)];
end
disp(array2table([sets, round(rl, 1)], 'VariableNames', {'L_s_uH', 'C_s_nF', 'V_start', 'A_us', 'V_us', 'Peak_V', 'Peak_A', 'R_s_W', 'Drift_V'}));
set_param([mdl '/L_s'], 'l', '28.5e-6');  set_param([mdl '/C_s'], 'c', '129e-9');
R_values = [10 15 40; 59 78 140];                         % ohms, V_ov at the start
rr = zeros(3, 6);
for k = 1:3
    set_param([mdl '/R_s'], 'R', num2str(R_values(1,k)));  set_param([mdl '/C_ov'], 'vc', num2str(R_values(2,k)));
    out = sim(mdl);
    rr(k, :) = [mean([hi(out.vov, 35e-6, 85e-6), min(out.vov.Data(out.vov.Time > 35e-6 & out.vov.Time < 85e-6))]), hi(out.vce, 85e-6, 109e-6), ...
        (t0(out.il, 64e-6) - 60e-6)*1e6, (out.il.Time(find(out.il.Time > 85e-6 & out.il.Data < -24.4, 1)) - 85e-6)*1e6, ...
        20e3*E_R(out, R_values(1,k), 35e-6, 85e-6), at(out.vov, 85e-6) - at(out.vov, 35e-6)];
end
disp(array2table([R_values.', round(rr, 1)], 'VariableNames', {'R_s_Ohm', 'V_start', 'V_ov', 'Peak_V', 'On_us', 'Off_us', 'R_s_W', 'Drift_V'}));
set_param([mdl '/R_s'], 'R', '15');  set_param([mdl '/C_ov'], 'vc', '78');
set_param([mdl '/I_load'], 'dc_current', '-24.5');        % now Q1 switches the load current
out_rev = sim(mdl);
v1 = out_rev.vce;                                         % V_out; it falls at the slope of C_s when Q1 turns off
fprintf('Load reversed: V_out at the turn-off of Q1 falls %.0f V/us, I_L highest %.1f A, V_out lowest %.0f V, highest %.0f V\n', ...
    -slope(v1, 57.5e-6, 58.5e-6), max(out_rev.il.Data), min(v1.Data), max(v1.Data));
set_param([mdl '/I_load'], 'dc_current', '24.5');

%% Step 8: the same circuit written as equations (three Integrator blocks)
%   v_C  = v_ov + 400.8                           node C, while D_ov conducts
%   v_CE = 2 while the gate is on, else v_C - v_Cs, or 400.8 when L_s carries the whole load current
%   v_P  = 400 + 1e5*i_L, but not below v_CE - 0.8 (D1) and not above v_B + 0.8 (D_s);  v_B = v_CE + v_Cs
%   L_s di_L/dt = 400 - v_P                       i_L never goes below -24.5 A
%   i_ov = current through D_ov: 50*(2 + v_Cs - v_C) while the gate is on, 24.5 + i_L while it is off
%   C_s dv_Cs/dt = i_pos - i_ov, C_ov dv_ov/dt = i_ov - v_ov/15
FROM = 'simulink/Signal Routing/From';  TO = 'simulink/Signal Routing/Goto';  BIAS = 'simulink/Math Operations/Bias';
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';  M = 'simulink/Math Operations/MinMax';
K = 'simulink/Sources/Constant';  SW = 'simulink/Signal Routing/Switch';  INT = 'simulink/Continuous/Integrator';
SAT = 'simulink/Discontinuities/Saturation';
from = @(n, tag, x, y) add_block(FROM, [mdl '/' n], 'GotoTag', tag, 'ShowName', 'on', 'Position', pos(x, y, 50, 20));
to   = @(n, tag, x, y) add_block(TO, [mdl '/' n], 'GotoTag', tag, 'ShowName', 'on', 'Position', pos(x, y, 50, 20));
% row 1: the voltage of Q2
from('F1', 'vC', 60, 1005);  from('F2', 'vCs', 60, 1055);  from('F3', 'iL', 60, 1115);
add_block(A, [mdl '/v_free'], 'Inputs', '+-', 'Position', pos(190, 1005, 20, 70));
add_block(BIAS, [mdl '/i_sum'], 'Bias', '24.5', 'Position', pos(180, 1110, 50, 30));
add_block(K, [mdl '/V_idle'], 'Value', '400.8', 'Position', pos(180, 1175, 50, 30));
add_block(SW, [mdl '/v_off'], 'Threshold', '0.01', 'Criteria', 'u2 > Threshold', 'Position', pos(340, 1085, 40, 80));
add_block(K, [mdl '/V_on'], 'Value', '2', 'Position', pos(470, 1005, 40, 30));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_eq'], 'PulseType', 'Time based', ...
    'Amplitude', '1', 'Period', '50e-6', 'PulseWidth', '50', 'PhaseDelay', '10e-6', 'Position', pos(470, 1060, 30, 30));
add_block(SW, [mdl '/v_CE'], 'Threshold', '0.5', 'Criteria', 'u2 >= Threshold', 'Position', pos(630, 1035, 40, 80));
to('T1', 'v', 780, 1005);  to('T2', 'gate', 630, 980);  to('T3', 'isum', 340, 1195);
add_block(LOG, [mdl '/Log_eq'], 'VariableName', 'vce_eq', 'SaveFormat', 'Timeseries', 'Position', pos(780, 1060, 60, 30));
% row 2: the current of L_s
from('F4', 'v', 60, 1305);  from('F5', 'iL', 60, 1360);  from('F6', 'v', 60, 1430);  from('F7', 'vCs', 60, 1475);
add_block(BIAS, [mdl '/v_low'], 'Bias', '-0.8', 'Position', pos(180, 1300, 50, 30));
add_block(G, [mdl '/x_1e5'], 'Gain', '1e5', 'Position', pos(180, 1355, 50, 30));
add_block(BIAS, [mdl '/v_float'], 'Bias', '400', 'Position', pos(280, 1355, 50, 30));
add_block(M, [mdl '/not_below'], 'Function', 'max', 'Inputs', '2', 'Position', pos(400, 1310, 30, 70));
add_block(A, [mdl '/v_B'], 'Inputs', '++', 'Position', pos(190, 1425, 20, 70));
add_block(BIAS, [mdl '/v_high'], 'Bias', '0.8', 'Position', pos(400, 1445, 50, 30));
add_block(M, [mdl '/v_P'], 'Function', 'min', 'Inputs', '2', 'Position', pos(520, 1345, 30, 70));
add_block(K, [mdl '/V_400'], 'Value', '400', 'Position', pos(520, 1290, 40, 30));
add_block(A, [mdl '/v_L'], 'Inputs', '+-', 'Position', pos(630, 1320, 20, 70));
add_block(G, [mdl '/by_Ls'], 'Gain', '1/28.5e-6', 'Position', pos(710, 1340, 70, 30));
add_block(INT, [mdl '/i_L'], 'InitialCondition', '0', 'LimitOutput', 'on', 'UpperSaturationLimit', 'inf', ...
    'LowerSaturationLimit', '-24.5', 'Position', pos(840, 1340, 30, 30));
to('T4', 'iL', 950, 1345);
% row 3: the two capacitors
from('F8', 'vCs', 60, 1600);  from('F9', 'vC', 60, 1650);
add_block(BIAS, [mdl '/v_B_on'], 'Bias', '2', 'Position', pos(150, 1595, 40, 30));          % node B while Q2 is on
  from('F10', 'iL', 60, 1710);  from('F11', 'gate', 420, 1690);  from('F12', 'isum', 420, 1740);
add_block(A, [mdl '/above'], 'Inputs', '+-', 'Position', pos(225, 1595, 20, 80));
add_block(G, [mdl '/x_50'], 'Gain', '50', 'Position', pos(290, 1620, 40, 30));
add_block(SAT, [mdl '/only_pos'], 'UpperLimit', 'inf', 'LowerLimit', '0', 'Position', pos(380, 1620, 30, 30));
add_block(SAT, [mdl '/i_pos'], 'UpperLimit', 'inf', 'LowerLimit', '0', 'Position', pos(170, 1705, 30, 30));
add_block(SW, [mdl '/i_ov'], 'Threshold', '0.5', 'Criteria', 'u2 >= Threshold', 'Position', pos(560, 1660, 40, 80));
add_block(A, [mdl '/i_Cs'], 'Inputs', '+-', 'Position', pos(680, 1780, 20, 70));
add_block(G, [mdl '/by_Cs'], 'Gain', '1/129e-9', 'Position', pos(740, 1800, 60, 30));
add_block(INT, [mdl '/v_Cs'], 'InitialCondition', '0', 'LimitOutput', 'on', 'UpperSaturationLimit', 'inf', ...
    'LowerSaturationLimit', '-1.6', 'Position', pos(850, 1800, 30, 30));
to('T6', 'vCs', 950, 1805);
add_block(A, [mdl '/i_net'], 'Inputs', '+-', 'Position', pos(680, 1665, 20, 70));
add_block(G, [mdl '/by_Cov'], 'Gain', '1/10e-6', 'Position', pos(740, 1685, 60, 30));
add_block(INT, [mdl '/v_ov'], 'InitialCondition', '78', 'Position', pos(850, 1685, 30, 30));
add_block(G, [mdl '/by_Rs'], 'Gain', '1/15', 'Orientation', 'left', 'Position', pos(780, 1610, 50, 30));
add_block(BIAS, [mdl '/v_C'], 'Bias', '400.8', 'Position', pos(940, 1685, 50, 30));
to('T7', 'vC', 1050, 1690);
conn = {'F1/1','v_free/1'; 'F2/1','v_free/2'; 'F3/1','i_sum/1'; 'v_free/1','v_off/1'; 'i_sum/1','v_off/2'; 'V_idle/1','v_off/3'; ...
    'i_sum/1','T3/1'; 'V_on/1','v_CE/1'; 'Gate_eq/1','v_CE/2'; 'v_off/1','v_CE/3'; 'Gate_eq/1','T2/1'; 'v_CE/1','T1/1'; 'v_CE/1','Log_eq/1'; ...
    'F4/1','v_low/1'; 'v_low/1','not_below/1'; 'F5/1','x_1e5/1'; 'x_1e5/1','v_float/1'; 'v_float/1','not_below/2'; ...
    'F6/1','v_B/1'; 'F7/1','v_B/2'; 'v_B/1','v_high/1'; 'not_below/1','v_P/1'; 'v_high/1','v_P/2'; ...
    'V_400/1','v_L/1'; 'v_P/1','v_L/2'; 'v_L/1','by_Ls/1'; 'by_Ls/1','i_L/1'; 'i_L/1','T4/1'; ...
    'F8/1','v_B_on/1'; 'v_B_on/1','above/1'; 'F9/1','above/2'; 'above/1','x_50/1'; 'x_50/1','only_pos/1'; 'only_pos/1','i_ov/1'; ...
    'F10/1','i_pos/1'; 'F11/1','i_ov/2'; 'F12/1','i_ov/3'; ...
    'i_ov/1','i_net/1'; 'by_Rs/1','i_net/2'; 'i_net/1','by_Cov/1'; 'by_Cov/1','v_ov/1'; 'v_ov/1','by_Rs/1'; 'v_ov/1','v_C/1'; 'v_C/1','T7/1'; ...
    'i_pos/1','i_Cs/1'; 'i_ov/1','i_Cs/2'; 'i_Cs/1','by_Cs/1'; 'by_Cs/1','v_Cs/1'; 'v_Cs/1','T6/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
d = out.vce_eq.Data - out.vce.Data;
rms_V = sqrt(trapz(out.vce.Time, d.^2)/out.vce.Time(end));
fprintf('V_CE 1.5 us after turn-off: Simscape %.0f V, equations %.0f V\n', read(out.vce, 86.5e-6), read(out.vce_eq, 86.5e-6));
fprintf('Peak: Simscape %.0f V, equations %.0f V. RMS difference %.2f V\n', max(out.vce.Data), max(out.vce_eq.Data), rms_V);

%% Step 9: fault - D_s breaks open at 30 us
lh = get_param([mdl '/D_s'], 'LineHandles');
delete_line(lh.LConn(1));                        % cut the wire between the leg and D_s
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Position', pos(550, 280, 40, 40), 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
try, wire('L_s/RConn 1', 'S_fault/LConn 2'); catch, end
wire('S_fault/RConn 1', 'D_s/LConn 1');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '30e-6', ...
    'Before', '1', 'After', '0', 'Orientation', 'left', 'Position', pos(690, 200, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], 'Orientation', 'left', 'Position', pos(590, 205, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
set_param(mdl, 'StopTime', '420e-6');            % eight more turn-offs
out = sim(mdl);
E_Q = @(o, a, b) area(o.vce.Time, o.vce.Data.*o.ic.Data, a, b);
for k = 0:7
    a = 35e-6 + k*50e-6;
    fprintf('Turn-off at %.0f us: peak V_CE %.0f V, V_Cs afterwards %.0f V, heat in Q2 %.1f mJ\n', a*1e6, hi(out.vce, a, a + 24e-6), at(out.vcs, a + 24e-6), E_Q(out, a + 1e-8, a + 24e-6)*1e3);
end
fprintf('Last turn-off, times 20 kHz: %.0f W\n', E_Q(out, 385.01e-6, 409e-6)*20e3);

%% Step 10: turn the snubber into your own masked block; 4-channel Scope
names = {'S_fault', 'D_s', 'D_ov', 'C_s', 'C_ov', 'R_s', 'L_s', 'I_L_meter', 'V_Cs_meter', 'V_ov_meter'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'Undeland');
snub = [mdl '/Undeland'];
ports = {'I_L_out', 'fault', 'V_ov_out', 'leg_top', 'output', 'V_Cs_out', 'bus'};      % names for Conn1..Conn7
for k = 1:7, set_param(sprintf('%s/Conn%d', snub, k), 'Name', ports{k}); end
set_param(snub, 'Position', pos(640, 130, 180, 260));        % tidy spot for the new block
set_param([mdl '/Fault'], 'Orientation', 'right', 'Position', pos(390, 20, 30, 30));
set_param([mdl '/S2PS_fault'], 'Orientation', 'right', 'Position', pos(520, 25, 20, 20));
lh = get_param(snub, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);        % redraw its wires neatly
m = Simulink.Mask.create(snub);                  % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'L_s_uH', 'Prompt', 'Snubber inductor [uH]', 'Value', '28.5');
m.addParameter('Type', 'edit', 'Name', 'C_s_nF', 'Prompt', 'Snubber capacitor [nF]', 'Value', '129');
m.addParameter('Type', 'edit', 'Name', 'R_s', 'Prompt', 'Reset resistor [Ohm]', 'Value', '15');
set_param([snub '/L_s'], 'l', 'L_s_uH*1e-6');    % inside the block, use the names
set_param([snub '/C_s'], 'c', 'C_s_nF*1e-9');
set_param([snub '/R_s'], 'R', 'R_s');
lh = get_param([mdl '/Scope'], 'LineHandles');  delete_line(lh.Inport(1));
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
h_in = getfield(get_param([mdl '/Scope'], 'PortHandles'), 'Inport'); %#ok<GFLD>
q = {'PS_V', 'PS_I', 'PS_C', 'PS_L'};
for k = 1:4, y_in = get_param(h_in(k), 'Position');  to_scope(q{k}, y_in(2), 1405 + 15*k);  end
titles = {'CH1 V_CE of Q2 [V]', 'CH2 I_C of Q2 [A]', 'CH3 V_Cs [V]', 'CH4 I_L [A]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
set_param([mdl '/Fault'], 'Time', '130e-6');     % two healthy turn-offs, then the fault
set_param(mdl, 'StopTime', '260e-6');
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves undeland_handson.slx in this folder
fprintf('With your block: peak V_CE healthy %.0f V, with the fault %.0f V, %.0f V, %.0f V\n', ...
    hi(out.vce, 85e-6, 109e-6), hi(out.vce, 135e-6, 159e-6), hi(out.vce, 185e-6, 209e-6), hi(out.vce, 235e-6, 259e-6));
