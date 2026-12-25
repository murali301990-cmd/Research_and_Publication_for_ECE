%% Circuit 002 RCD clamp: build it yourself, one section at a time
% Open this file in MATLAB and run it section by section (Run Section, or Ctrl+Enter).
% Do the sections in order. To start again, run Step 1 again.
% The matching PDF guide explains every step: Circuit_002_RCD_Clamp_HandsOn_RevA.pdf
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V_in = 320;  V_r = 120;  I_pk = 2.4;  f_sw = 100e3;   % input, reflected output, peak current
L_m = 220e-6;  L_lk = 3.5e-6;  C_oss = 180e-12;       % magnetizing, leakage, switch capacitance
R_c = 47e3;  C_c = 4.7e-9;                            % the clamp parts
t_on  = (L_m + L_lk)*I_pk/V_in;                       % time to reach I_pk
E_lk  = 0.5*L_lk*I_pk^2;                              % energy trapped in the leakage [J]
Vpk_bare = V_in + V_r + I_pk*sqrt(L_lk/C_oss);        % no clamp: L_lk rings with C_oss
V_c   = 0.5*(V_r + sqrt(V_r^2 + 4*E_lk*f_sw*R_c));    % clamp voltage from the energy balance
fprintf('On-time %.3f us, leakage energy %.2f uJ, peak without clamp %.0f V\n', ...
    t_on*1e6, E_lk*1e6, Vpk_bare);
fprintf('Clamp voltage %.0f V, peak with clamp %.0f V, heat in R_c %.2f W, ripple %.1f V\n', ...
    V_c, V_in + V_c, V_c^2/R_c, V_c/(R_c*C_c*f_sw));

%% Step 1: make a new, empty model
mdl = 'rcd_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: input source, transformer primary, switch
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_in'], ...
    'Orientation', 'down', 'Position', pos(60, 460, 40, 40), 'dc_voltage', '320');
add_block('ee_lib/Passive/Inductor', [mdl '/L_m'], ...
    'Orientation', 'down', 'Position', pos(230, 110, 20, 40), 'l', '220e-6');
add_block('ee_lib/Passive/Resistor', [mdl '/R_par'], ...
    'Orientation', 'down', 'Position', pos(230, 230, 20, 40), 'R', '1');
add_block('ee_lib/Passive/Inductor', [mdl '/L_lk'], ...
    'Orientation', 'down', 'Position', pos(230, 310, 20, 40), 'l', '3.5e-6');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_oss'], ...
    'Orientation', 'down', 'Position', pos(560, 460, 20, 40), 'c', '180e-12');
add_block(['ee_lib/Semiconductors &' NL 'Converters/MOSFET' NL '(Ideal,' NL 'Switching)'], ...
    [mdl '/Q1'], 'Position', pos(780, 455, 40, 50), 'Rds', '0.5', ...
    'Goff', '1e-9', 'diode_Goff', '1e-9');               % the defaults leak and damp the ringing
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate'], 'PulseType', 'Time based', ...
    'Amplitude', '10', 'Period', '10e-6', 'PulseWidth', '16.85', ...
    'Position', pos(630, 465, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_g'], ...
    'Position', pos(700, 470, 20, 20));
wire('V_in/LConn 1',  'L_m/LConn 1');         % the +320 V rail
wire('L_m/RConn 1',   'R_par/LConn 1');       % node x, between the two inductances
wire('R_par/RConn 1', 'L_lk/LConn 1');
wire('L_lk/RConn 1',  'C_oss/LConn 1');       % the drain node
wire('C_oss/LConn 1', 'Q1/RConn 1');
wire('V_in/RConn 1',  'C_oss/RConn 1');       % the 0 V return
wire('C_oss/RConn 1', 'Q1/RConn 2');
wire('Gate/1', 'S2PS_g/1');
wire('S2PS_g/RConn 1', 'Q1/LConn 1');

%% Step 3: the output side seen from the primary; ground, solver, meter, scope
add_block(['ee_lib/Semiconductors &' NL 'Converters/Diode'], [mdl '/D_sec'], ...
    'Orientation', 'up', 'Position', pos(340, 165, 20, 30));
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_r'], ...
    'Orientation', 'up', 'Position', pos(330, 105, 40, 40), 'dc_voltage', '120');
wire('R_par/LConn 1', 'D_sec/LConn 1');       % anode at node x
wire('D_sec/RConn 1', 'V_r/LConn 1');         % cathode to + of V_r
wire('L_m/LConn 1',   'V_r/RConn 1');         % - of V_r on the 320 V rail
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], ...
    'Position', pos(170, 590, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], ...
    'Position', pos(40, 590, 60, 30));
wire('V_in/RConn 1', 'GND/LConn 1');
wire('V_in/RConn 1', 'Solver/RConn 1');
add_block(['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'], [mdl '/V_DS_meter'], ...
    'Position', pos(880, 455, 40, 50));
wire('C_oss/LConn 1', 'V_DS_meter/LConn 1');
wire('C_oss/RConn 1', 'V_DS_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_V'], ...
    'Unit', 'V', 'Position', pos(990, 330, 30, 20));
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1130, 60, 40, 60));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_V'], ...
    'VariableName', 'vds', 'SaveFormat', 'Timeseries', 'Position', pos(1120, 325, 60, 30));
wire('V_DS_meter/RConn 1', 'PS_V/LConn 1');
wire('PS_V/1', 'Scope/1');
wire('PS_V/1', 'Log_V/1');

%% Step 4: solver settings and first run, without a clamp
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '10e-6', ...
    'MaxStep', '2e-9', 'RelTol', '1e-6');
out = sim(mdl);
v = out.vds.Data;  t = out.vds.Time;
[Vpk, k] = max(v);
near = t > t(k) + 50e-9 & t < 4e-6;                     % the fast ringing after the peak
w = v(near);  tw = t(near);
up = find(w(1:end-1) < 440 & w(2:end) >= 440);          % 440 V = V_in + V_r
f_ring = 1/mean(diff(tw(up)));
fprintf('No clamp: peak %.1f V at %.2f us, ringing at %.2f MHz\n', Vpk, t(k)*1e6, f_ring/1e6);

%% Step 5: add the clamp (diode, capacitor, resistor) with two meters
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_meter'], ...
    'Orientation', 'up', 'Position', pos(440, 325, 40, 40));
add_block(['ee_lib/Semiconductors &' NL 'Converters/Diode'], [mdl '/D_c'], ...
    'Orientation', 'up', 'Position', pos(450, 260, 20, 30));
add_block('ee_lib/Passive/Capacitor', [mdl '/C_c'], ...
    'Orientation', 'up', 'Position', pos(450, 110, 20, 40), 'c', '4.7e-9');
add_block('ee_lib/Passive/Resistor', [mdl '/R_c'], ...
    'Orientation', 'up', 'Position', pos(550, 110, 20, 40), 'R', '47e3');
add_block(['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'], [mdl '/V_c_meter'], ...
    'Orientation', 'up', 'Position', pos(650, 105, 40, 50));
wire('C_oss/LConn 1',   'I_meter/LConn 1');   % from the drain
wire('I_meter/RConn 2', 'D_c/LConn 1');       % anode
wire('D_c/RConn 1',     'C_c/LConn 1');       % cathode: the clamp node
wire('C_c/LConn 1',     'R_c/LConn 1');
wire('C_c/LConn 1',     'V_c_meter/LConn 1');
wire('L_m/LConn 1',     'C_c/RConn 1');       % other end on the 320 V rail
wire('C_c/RConn 1',     'R_c/RConn 1');
wire('C_c/RConn 1',     'V_c_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_I'], ...
    'Unit', 'A', 'Position', pos(990, 260, 30, 20));
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_Vc'], ...
    'Unit', 'V', 'Position', pos(990, 190, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_I'], ...
    'VariableName', 'icl', 'SaveFormat', 'Timeseries', 'Position', pos(1120, 255, 60, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_Vc'], ...
    'VariableName', 'vc', 'SaveFormat', 'Timeseries', 'Position', pos(1120, 185, 60, 30));
wire('I_meter/RConn 1',   'PS_I/LConn 1');   wire('PS_I/1',  'Log_I/1');
wire('V_c_meter/RConn 1', 'PS_Vc/LConn 1');  wire('PS_Vc/1', 'Log_Vc/1');
set_param(mdl, 'StopTime', '600e-6', 'MaxStep', '5e-9');  % 60 cycles: C_c starts empty
out = sim(mdl);
last = @(ts, T) ts.Data(ts.Time > ts.Time(end) - T);      % the samples of the last T seconds
avg  = @(ts, T) trapz(ts.Time(ts.Time > ts.Time(end) - T), last(ts, T))/T;     % time average
T = 10e-6;                                                % one switching period
Vc_end = avg(out.vc, T);
fprintf('After 60 cycles: clamp %.1f V, ripple %.1f V, heat in R_c %.2f W\n', ...
    Vc_end, max(last(out.vc, T)) - min(last(out.vc, T)), Vc_end^2/R_c);
fprintf('Peak V_DS %.1f V, peak clamp current %.2f A\n', max(last(out.vds, T)), max(last(out.icl, T)));

%% Step 6: improve the hand formula, then start with a charged capacitor
% C_oss must first be charged from V_in + V_r up to V_in + V_c. That uses leakage energy.
a = @(R) 0.5*C_oss*f_sw*R;
Vc_hand = @(R) V_r + (sqrt(V_r^2 + 4*(1 + a(R))*E_lk*f_sw*R) - V_r)/(2*(1 + a(R)));
fprintf('Improved hand value: clamp %.1f V, peak %.1f V\n', Vc_hand(R_c), V_in + Vc_hand(R_c));
set_param([mdl '/C_c'], 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '256');
set_param(mdl, 'StopTime', '40e-6', 'MaxStep', '2e-9');
out = sim(mdl);
fprintf('Short run, starting charged: clamp %.1f V, peak V_DS %.1f V\n', ...
    avg(out.vc, T), max(last(out.vds, T)));

%% Step 7: experiment - what does R_c do?
R_values = [10e3 22e3 47e3 100e3];
res = zeros(numel(R_values), 4);
set_param(mdl, 'StopTime', '400e-6', 'MaxStep', '5e-9');
for k = 1:numel(R_values)
    R = R_values(k);
    set_param([mdl '/R_c'], 'R', num2str(R));
    set_param([mdl '/C_c'], 'vc', num2str(Vc_hand(R)));  % start close to the answer
    out = sim(mdl);
    Vc_sim = avg(out.vc, T);
    res(k, :) = [Vc_hand(R), Vc_sim, max(last(out.vds, T)), Vc_sim^2/R];
end
set_param([mdl '/R_c'], 'R', '47e3');                    % put the design values back
set_param([mdl '/C_c'], 'vc', '256');
disp(array2table([R_values.'/1e3, round(res, 1)], 'VariableNames', ...
    {'R_c_kOhm', 'Vc_hand_V', 'Vc_sim_V', 'Peak_V_DS_V', 'Heat_W'}));

%% Step 8: the same circuit written as equations (four Integrator blocks)
%   L_m   dim/dt = -u                              im = magnetizing current
%   L_lk  dip/dt = V_in + u - R_par*ip - v         ip = current in the leakage inductance
%   C_oss dv/dt  = ip - ic - g*v/R_on              v  = drain voltage, g = 1 when Q1 is on
%   C_c   dvc/dt = ic - vc/R_c                     vc = clamp voltage
%   u  = output-side curve of (im - ip),  ic = clamp-diode curve of (v - V_in - vc)
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
D = 'simulink/Lookup Tables/1-D Lookup Table';
add_block(A, [mdl '/Sum_s'],   'Inputs', '+-', 'Position', pos(100, 780, 20, 50));
add_block(D, [mdl '/Output_side'], 'BreakpointsForDimension1', '[-1 0 1]', ...
    'Table', '[120.6-1e6 120.6 120.9]', 'ExtrapMethod', 'Linear', ...
    'NamePlacement', 'alternate', 'Position', pos(170, 785, 50, 40));
add_block(G, [mdl '/by_Lm'],   'Gain', '-1/220e-6', 'Position', pos(300, 790, 70, 30));
add_block(I, [mdl '/i_m'],     'Position', pos(420, 790, 30, 30));
add_block('simulink/Sources/Constant', [mdl '/V_in_eq'], 'Value', '320', ...
    'NamePlacement', 'alternate', 'Position', pos(40, 890, 40, 30));
add_block(A, [mdl '/Sum_p'],   'Inputs', '++--', 'Position', pos(230, 890, 20, 80));
add_block(G, [mdl '/by_Llk'],  'Gain', '1/3.5e-6', 'Position', pos(300, 915, 70, 30));
add_block(I, [mdl '/i_p'],     'Position', pos(420, 915, 30, 30));
add_block(G, [mdl '/R_par_eq'], 'Gain', '1', 'Orientation', 'left', ...
    'Position', pos(320, 985, 40, 30));
add_block(A, [mdl '/Sum_C'],   'Inputs', '+--', 'NamePlacement', 'alternate', ...
    'Position', pos(540, 900, 20, 60));
add_block(G, [mdl '/by_Coss'], 'Gain', '1/180e-12', 'Position', pos(600, 915, 70, 30));
add_block(I, [mdl '/v_DS'],    'Position', pos(720, 915, 30, 30));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_eq'], 'PulseType', 'Time based', ...
    'Amplitude', '1', 'Period', '10e-6', 'PulseWidth', '16.85', ...
    'Orientation', 'left', 'Position', pos(760, 1010, 30, 30));
add_block(P, [mdl '/g_times_v'], 'Orientation', 'left', 'Position', pos(660, 1000, 30, 40));
add_block(G, [mdl '/by_Ron'],  'Gain', '1/0.5', 'Orientation', 'left', ...
    'Position', pos(570, 1005, 50, 30));
add_block(A, [mdl '/Sum_d'],   'Inputs', '+--', 'NamePlacement', 'alternate', ...
    'Position', pos(230, 1090, 20, 60));
add_block(D, [mdl '/Clamp_diode'], 'BreakpointsForDimension1', '[0 0.6 0.9]', ...
    'Table', '[0 0 1]', 'ExtrapMethod', 'Linear', 'Position', pos(300, 1100, 50, 40));
add_block('simulink/Sources/Step', [mdl '/Clamp_ok'], 'Time', '1', 'Before', '1', ...
    'After', '0', 'Position', pos(310, 1175, 30, 30));      % stays 1; Step 9 moves the time
add_block(P, [mdl '/i_c'],     'Position', pos(420, 1105, 30, 40));
add_block(A, [mdl '/Sum_Cc'],  'Inputs', '+-', 'NamePlacement', 'alternate', ...
    'Position', pos(540, 1105, 20, 50));
add_block(G, [mdl '/by_Cc'],   'Gain', '1/4.7e-9', 'Position', pos(600, 1115, 70, 30));
add_block(I, [mdl '/v_c'],     'InitialCondition', '256', 'Position', pos(720, 1115, 30, 30));
add_block(G, [mdl '/by_Rc'],   'Gain', '1/47e3', 'Orientation', 'left', ...
    'Position', pos(610, 1185, 60, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_eq'], 'VariableName', 'vds_eq', ...
    'SaveFormat', 'Timeseries', 'Position', pos(840, 915, 60, 30));
conn = {'i_m/1','Sum_s/1';  'i_p/1','Sum_s/2';  'Sum_s/1','Output_side/1'; ...
        'Output_side/1','by_Lm/1';  'by_Lm/1','i_m/1'; ...
        'V_in_eq/1','Sum_p/1';  'Output_side/1','Sum_p/2';  'R_par_eq/1','Sum_p/3'; ...
        'v_DS/1','Sum_p/4';  'Sum_p/1','by_Llk/1';  'by_Llk/1','i_p/1';  'i_p/1','R_par_eq/1'; ...
        'i_p/1','Sum_C/1';  'i_c/1','Sum_C/2';  'by_Ron/1','Sum_C/3'; ...
        'Sum_C/1','by_Coss/1';  'by_Coss/1','v_DS/1';  'v_DS/1','Log_eq/1'; ...
        'v_DS/1','g_times_v/1';  'Gate_eq/1','g_times_v/2';  'g_times_v/1','by_Ron/1'; ...
        'v_DS/1','Sum_d/1';  'V_in_eq/1','Sum_d/2';  'v_c/1','Sum_d/3'; ...
        'Sum_d/1','Clamp_diode/1';  'Clamp_diode/1','i_c/1';  'Clamp_ok/1','i_c/2'; ...
        'i_c/1','Sum_Cc/1';  'by_Rc/1','Sum_Cc/2';  'Sum_Cc/1','by_Cc/1';  'by_Cc/1','v_c/1'; ...
        'v_c/1','by_Rc/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
set_param(mdl, 'StopTime', '40e-6', 'MaxStep', '2e-9');
out = sim(mdl);
d = out.vds_eq.Data - out.vds.Data;
fprintf('Peak: Simscape %.1f V, equations %.1f V. RMS difference %.2f V\n', ...
    max(out.vds.Data), max(out.vds_eq.Data), sqrt(mean(d.^2)));
figure;  plot(out.vds.Time*1e6, out.vds.Data, out.vds_eq.Time*1e6, out.vds_eq.Data, '--');
xlabel('Time (\mus)');  ylabel('V_{DS} (V)');  legend('Simscape', 'equations');  grid on;

%% Step 9: fault - the clamp goes open-circuit at 20 us
lh = get_param([mdl '/D_c'], 'LineHandles');
delete_line(lh.RConn(1));                        % cut the wire from the diode to the clamp node
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Orientation', 'up', 'Position', pos(440, 190, 40, 40), ...
    'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
wire('D_c/RConn 1',     'S_fault/LConn 2');
wire('S_fault/RConn 1', 'C_c/LConn 1');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '20e-6', ...
    'Before', '1', 'After', '0', 'Position', pos(310, 230, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], ...
    'Position', pos(385, 235, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
set_param([mdl '/Clamp_ok'], 'Time', '20e-6');   % the same fault for the equations
out = sim(mdl);
t = out.vds.Time;
fprintf('Clamp working: %.1f V.  Clamp open: %.1f V\n', ...
    max(out.vds.Data(t < 20e-6)), max(out.vds.Data(t >= 20e-6)));

%% Step 10: turn the clamp into your own masked block; 4-channel Scope
names = {'S_fault', 'I_meter', 'D_c', 'C_c', 'R_c', 'V_c_meter'};
h = cellfun(@(n) get_param([mdl '/' n], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'RCD_Clamp');
clamp = [mdl '/RCD_Clamp'];
set_param(clamp, 'Position', pos(470, 180, 100, 130));       % tidy spot for the new block
ports = {'rail', 'Vc_out', 'fault', 'I_out', 'drain'};        % names for Conn1..Conn5
for k = 1:5, set_param(sprintf('%s/Conn%d', clamp, k), 'Name', ports{k}); end
lh = get_param(clamp, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);       % redraw its wires neatly
m = Simulink.Mask.create(clamp);                 % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'R_c', ...
    'Prompt', 'Clamp resistance [Ohm]', 'Value', '47e3');
m.addParameter('Type', 'edit', 'Name', 'C_c', ...
    'Prompt', 'Clamp capacitance [F]', 'Value', '4.7e-9');
set_param([clamp '/R_c'], 'R', 'R_c');           % inside the block, use the variable names
set_param([clamp '/C_c'], 'c', 'C_c');
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('Gate/1', 'Scope/2');  wire('PS_I/1', 'Scope/3');  wire('PS_Vc/1', 'Scope/4');
titles = {'CH1 V_DS [V]', 'CH2 V_GS [V]', 'CH3 I_clamp [A]', 'CH4 V_clamp [V]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves rcd_handson.slx in this folder
t = out.vds.Time;
fprintf('With your block: clamp working %.1f V, clamp open %.1f V\n', ...
    max(out.vds.Data(t < 20e-6)), max(out.vds.Data(t >= 20e-6)));
% Try it: set_param(clamp, 'R_c', '100e3'), press Run and watch CH1 and CH4.
