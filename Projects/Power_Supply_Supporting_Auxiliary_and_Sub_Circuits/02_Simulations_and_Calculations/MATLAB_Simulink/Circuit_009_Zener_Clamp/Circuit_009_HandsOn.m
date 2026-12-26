%% Circuit 009 Zener voltage clamp: build it yourself, one section at a time
% Open this file in MATLAB and run it section by section (Run Section, or Ctrl+Enter).
% Do the sections in order. To start again, run Step 1 again.
% The matching PDF guide explains every step: Circuit_009_Zener_Clamp_HandsOn_RevA.pdf
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V_in = 320;  T = 10e-6;  I_load = 2.1;         % input, period, load current
L_lk = 5e-6;  C_oss = 220e-12;                 % stray inductance, capacitance at the drain
V_Z = 200;  Z_ZT = 0.45;  R_Z = 0.5;           % Zener voltage, Zener resistance, series resistor
V_f = 0.9;                                     % blocking diode
Z0     = sqrt(L_lk/C_oss);                     % ohms: volts of spike per ampere
V_open = V_in + I_load*Z0;                     % peak without the clamp
V_C    = V_in + V_f + V_Z + I_load*(Z_ZT + R_Z);   % highest clamped voltage
I_min  = (V_f + V_Z)/Z0;                       % below this current the Zener never conducts
I_pk   = sqrt(I_load^2 - I_min^2);             % what is left after C_oss took its share
E_p    = 0.5*L_lk*I_pk^2;                      % energy per pulse
fprintf('Peak V_DS without the clamp %.0f V, with it %.0f V\n', V_open, V_C);
fprintf('The Zener conducts only above %.2f A\n', I_min);
fprintf('Peak Zener current %.2f A, pulse length %.0f ns\n', I_pk, L_lk*I_pk/V_Z*1e9);
fprintf('Energy %.1f uJ per pulse = %.2f W average at 100 kHz\n', E_p*1e6, E_p/T);

%% Step 1: make a new, empty model
mdl = 'zener_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: input, load, stray inductance and switch
FET = ['ee_lib/Semiconductors &' NL 'Converters/MOSFET' NL '(Ideal,' NL 'Switching)'];
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_in'], ...
    'Orientation', 'down', 'Position', pos(60, 400, 40, 40), 'dc_voltage', '320');
add_block(DIO, [mdl '/D_fw'], 'Orientation', 'up', 'Position', pos(230, 145, 20, 30), ...
    'Vf', '1', 'Ron', '0.02', 'Goff', '1e-9');
add_block('ee_lib/Sources/Current Source', [mdl '/I_load'], ...
    'Orientation', 'up', 'Position', pos(330, 140, 40, 40), 'dc_current', '2.1');
add_block('ee_lib/Passive/Inductor', [mdl '/L_lk'], 'Position', pos(550, 245, 50, 30), ...
    'l', '5e-6', 'r', '0', 'g', '1/3000');
add_block(FET, [mdl '/Q1'], 'Position', pos(620, 550, 40, 50), 'Rds', '0.3', 'Goff', '1e-9', ...
    'diode_Vf', '0.8', 'diode_Ron', '0.02', 'diode_Goff', '1e-9');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_oss'], ...
    'Orientation', 'down', 'Position', pos(730, 555, 20, 40), 'c', '220e-12');
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate'], 'PulseType', 'Time based', ...
    'Amplitude', '10', 'Period', '10e-6', 'PulseWidth', '40', 'Position', pos(375, 560, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS'], 'Position', pos(500, 565, 20, 20));

wire('V_in/LConn 1',  'D_fw/RConn 1');       % the V_in rail
wire('D_fw/RConn 1',  'I_load/RConn 1');     % the source pushes current out of its + pin,
wire('D_fw/LConn 1',  'I_load/LConn 1');     % so + goes to the bottom
wire('I_load/LConn 1', 'L_lk/LConn 1');      % load -> stray inductance -> drain
wire('L_lk/RConn 1',  'Q1/RConn 1');
wire('Q1/RConn 1',    'C_oss/LConn 1');
wire('V_in/RConn 1',  'Q1/RConn 2');         % the 0 V return
wire('Q1/RConn 2',    'C_oss/RConn 1');
wire('Gate/1', 'S2PS/1');  wire('S2PS/RConn 1', 'Q1/LConn 1');

%% Step 3: ground, solver, meters and the scope
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], ...
    'Position', pos(140, 740, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(20, 740, 60, 30));
wire('V_in/RConn 1', 'GND/LConn 1');
wire('V_in/RConn 1', 'Solver/RConn 1');
lh = get_param([mdl '/L_lk'], 'LineHandles');
delete_line(lh.LConn(1));                              % open the wire in front of L_lk
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_L_meter'], ...
    'Position', pos(460, 240, 40, 40));
wire('I_load/LConn 1', 'I_L_meter/LConn 1');           % load -> meter -> L_lk
wire('I_L_meter/RConn 2', 'L_lk/LConn 1');
add_block(['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'], [mdl '/V_DS_meter'], ...
    'Position', pos(810, 550, 40, 50));
wire('C_oss/LConn 1', 'V_DS_meter/LConn 1');  wire('C_oss/RConn 1', 'V_DS_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_V'], 'Unit', 'V', ...
    'Position', pos(1230, 740, 30, 20));
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_L'], 'Unit', 'A', ...
    'Position', pos(1230, 40, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_V'], ...
    'VariableName', 'vds', 'SaveFormat', 'Timeseries', 'Position', pos(1470, 735, 60, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_L'], ...
    'VariableName', 'iL', 'SaveFormat', 'Timeseries', 'Position', pos(1470, 35, 60, 30));
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1480, 510, 40, 110));
wire('V_DS_meter/RConn 1', 'PS_V/LConn 1');  wire('PS_V/1', 'Log_V/1');
wire('I_L_meter/RConn 1', 'PS_L/LConn 1');  wire('PS_L/1', 'Log_L/1');
wire('PS_V/1', 'Scope/1');

%% Step 4: solver settings and first run, without the clamp
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '30e-6', 'MaxStep', '2e-9', 'RelTol', '1e-6');
out = sim(mdl);
peak   = @(ts, a, b) max(ts.Data(ts.Time >= a & ts.Time < b));     % highest value between two times
before = @(ts, t0) ts.Data(find(ts.Time < t0 - 1e-12, 1, 'last')); % last value before t0
fprintf('Current in L_lk when Q1 opens: %.2f A\n', before(out.iL, 14e-6));
fprintf('Without the clamp: peak V_DS %.0f V, before turn-on %.0f V\n', ...
    peak(out.vds, 10e-6, 20e-6), before(out.vds, 20e-6));

%% Step 5: connect the Zener clamp from the drain up to the V_in rail
add_block(DIO, [mdl '/D_block'], 'Orientation', 'up', 'Position', pos(960, 460, 20, 30), ...
    'Vf', '0.9', 'Ron', '0.02', 'Goff', '1e-9');
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_Z_meter'], ...
    'Orientation', 'up', 'Position', pos(950, 310, 40, 40));
add_block(DIO, [mdl '/D_Z'], 'Orientation', 'down', 'Position', pos(960, 230, 20, 30), ...
    'Vf', '0.9', 'Ron', '0.02', 'Goff', '1e-6', 'ZenerEnable', 'true', 'BV', '200', 'Rz', '0.45');
add_block('ee_lib/Passive/Resistor', [mdl '/R_Z'], ...
    'Orientation', 'down', 'Position', pos(960, 145, 20, 40), 'R', '0.5');
wire('C_oss/LConn 1', 'D_block/LConn 1');              % drain -> D_block -> meter -> D_Z -> R_Z -> rail
wire('D_block/RConn 1', 'I_Z_meter/LConn 1');
wire('I_Z_meter/RConn 2', 'D_Z/RConn 1');              % the cathode of the Zener points to the drain
wire('D_Z/LConn 1', 'R_Z/RConn 1');
wire('R_Z/LConn 1', 'I_load/RConn 1');
add_block(['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'], [mdl '/V_Z_meter'], ...
    'Position', pos(1070, 220, 40, 50));
wire('D_Z/RConn 1', 'V_Z_meter/LConn 1');              % + to the cathode, - to the anode
wire('D_Z/LConn 1', 'V_Z_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_I'], 'Unit', 'A', ...
    'Position', pos(1230, 400, 30, 20));
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_Z'], 'Unit', 'V', ...
    'Position', pos(1230, 230, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_I'], ...
    'VariableName', 'iz', 'SaveFormat', 'Timeseries', 'Position', pos(1470, 395, 60, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_Z'], ...
    'VariableName', 'vz', 'SaveFormat', 'Timeseries', 'Position', pos(1470, 225, 60, 30));
wire('I_Z_meter/RConn 1', 'PS_I/LConn 1');  wire('PS_I/1', 'Log_I/1');
wire('V_Z_meter/RConn 1', 'PS_Z/LConn 1');  wire('PS_Z/1', 'Log_Z/1');
out = sim(mdl);
fprintf('With the clamp: peak V_DS %.0f V, peak Zener current %.2f A, Zener voltage %.0f V\n', ...
    peak(out.vds, 10e-6, 20e-6), peak(out.iz, 10e-6, 20e-6), peak(out.vz, 10e-6, 20e-6));

%% Step 6: look inside one pulse
t0 = 14e-6;                                                        % Q1 opens in cycle 2
c  = out.iz.Time >= t0 & out.iz.Time < 20e-6;
t  = out.iz.Time(c);  i = out.iz.Data(c);  v = out.vz.Data(c);
on = find(i > 0.01);                                               % while the Zener conducts
E_pulse = trapz(t, i.*v);                                          % energy = area under current x voltage
fprintf('The Zener starts %.0f ns after Q1 opens and conducts for %.0f ns\n', ...
    (t(on(1)) - t0)*1e9, (t(on(end)) - t(on(1)))*1e9);
fprintf('Peak power %.0f W, energy %.1f uJ per pulse = %.2f W average\n', ...
    max(i.*v), E_pulse*1e6, E_pulse/10e-6);

%% Step 7: experiments - Zener voltage, then the other end of the clamp
E_last = @(o) trapz(o.iz.Time(o.iz.Time >= 20e-6), ...             % energy in the last cycle
    o.iz.Data(o.iz.Time >= 20e-6).*o.vz.Data(o.iz.Time >= 20e-6));
V_values = [100 150 200 250];                                      % Zener voltage in volts
rv = zeros(4, 4);
for k = 1:4
    set_param([mdl '/D_Z'], 'BV', num2str(V_values(k)));
    out = sim(mdl);
    rv(k, :) = [peak(out.vds, 20e-6, 30e-6), peak(out.iz, 20e-6, 30e-6), E_last(out)*1e6, E_last(out)/10e-6];
end
disp(array2table([V_values.', round(rv(:, 1)), round(rv(:, 2:4), 2)], 'VariableNames', ...
    {'V_Z_V', 'Peak_V_DS_V', 'Peak_I_Z_A', 'Energy_uJ', 'Average_power_W'}));
lh = get_param([mdl '/R_Z'], 'LineHandles');
delete_line(lh.LConn(1));                                          % take the clamp off the rail ...
wire('R_Z/LConn 1', 'C_oss/RConn 1');                              % ... and connect it to 0 V
G_values = [520 200];                                              % same peak as before; same Zener as before
rg = zeros(2, 3);
for k = 1:2
    set_param([mdl '/D_Z'], 'BV', num2str(G_values(k)));
    out = sim(mdl);
    rg(k, :) = [peak(out.vds, 20e-6, 30e-6), E_last(out)*1e6, E_last(out)/10e-6];
end
disp(array2table([G_values.', round(rg(:, 1)), round(rg(:, 2:3), 1)], 'VariableNames', ...
    {'V_Z_to_0V_V', 'Peak_V_DS_V', 'Energy_uJ', 'Average_power_W'}));
lh = get_param([mdl '/R_Z'], 'LineHandles');
delete_line(lh.LConn(1));                                          % back to the rail, back to 200 V
wire('R_Z/LConn 1', 'I_load/RConn 1');
set_param([mdl '/D_Z'], 'BV', '200');

%% Step 8: the same circuit written as equations (two Integrator blocks)
%   v    = V_DS,  V_a = V_in + 1 V (drop of D_fw)
%   vL   = the smaller of  V_a - v  and  R_p*(I_load - iL)       D_fw conducts, or it blocks
%   L_lk diL/dt = vL                                             iL = current in L_lk
%   i_Z  = (v - 520.9)/0.97, never below 0                       D_block, D_Z and R_Z in series
%   C_oss dv/dt = iL + vL/R_p - i_Z - g*v/R_on                   g = 1 when the gate is on
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';
add_block(K, [mdl '/V_a'],      'Value', '320 + 1', 'Position', pos(40, 900, 60, 30));
add_block(A, [mdl '/Sum_a'],    'Inputs', '+-', 'Position', pos(170, 900, 20, 50));
add_block(K, [mdl '/I_max'],    'Value', '2.1', 'Position', pos(40, 1000, 60, 30));
add_block(A, [mdl '/Sum_i'],    'Inputs', '+-', 'Position', pos(170, 1000, 20, 50));
add_block(G, [mdl '/times_Rp'], 'Gain', '3000', 'Position', pos(230, 1010, 60, 30));
add_block('simulink/Math Operations/MinMax', [mdl '/v_L'], 'Function', 'min', 'Inputs', '2', ...
    'Position', pos(340, 920, 40, 50));
add_block(G, [mdl '/by_Llk'],   'Gain', '1/5e-6', 'Position', pos(430, 930, 60, 30));
add_block(I, [mdl '/i_L'],      'Position', pos(540, 930, 30, 30));
add_block(G, [mdl '/by_Rp'],    'Gain', '1/3000', 'Position', pos(430, 1020, 60, 30));
add_block(A, [mdl '/Sum_C'],    'Inputs', '++--', 'Position', pos(660, 920, 20, 140));
add_block(G, [mdl '/by_Coss'],  'Gain', '1/220e-12', 'Position', pos(730, 975, 70, 30));
add_block(I, [mdl '/v_DS'],     'Position', pos(850, 975, 30, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_eq'], 'VariableName', 'vds_eq', ...
    'SaveFormat', 'Timeseries', 'Position', pos(1000, 975, 60, 30));
add_block(K, [mdl '/V_clamp'],  'Value', '320 + 200 + 0.9', 'Position', pos(200, 1140, 100, 30));
add_block(A, [mdl '/Sum_Z'],    'Inputs', '+-', 'Position', pos(350, 1120, 20, 50));
add_block(G, [mdl '/by_R'],     'Gain', '1/(0.45 + 0.5 + 0.02)', 'Position', pos(420, 1130, 110, 30));
add_block('simulink/Discontinuities/Saturation', [mdl '/i_Z'], 'UpperLimit', 'inf', 'LowerLimit', '0', ...
    'ZeroCross', 'off', 'Position', pos(570, 1130, 30, 30));                % diode: never below 0
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_eq'], 'PulseType', 'Time based', ...
    'Amplitude', '1', 'Period', '10e-6', 'PulseWidth', '40', 'Position', pos(350, 1230, 30, 30));
add_block(P, [mdl '/g_times_v'], 'Position', pos(440, 1220, 30, 40));
add_block(G, [mdl '/by_Ron'],   'Gain', '1/0.3', 'Position', pos(530, 1225, 60, 30));
conn = {'V_a/1','Sum_a/1';  'v_DS/1','Sum_a/2';  'Sum_a/1','v_L/1'; ...
        'I_max/1','Sum_i/1';  'i_L/1','Sum_i/2';  'Sum_i/1','times_Rp/1';  'times_Rp/1','v_L/2'; ...
        'v_L/1','by_Llk/1';  'by_Llk/1','i_L/1';  'v_L/1','by_Rp/1'; ...
        'v_DS/1','Sum_Z/1';  'V_clamp/1','Sum_Z/2';  'Sum_Z/1','by_R/1';  'by_R/1','i_Z/1'; ...
        'v_DS/1','g_times_v/1';  'Gate_eq/1','g_times_v/2';  'g_times_v/1','by_Ron/1'; ...
        'i_L/1','Sum_C/1';  'by_Rp/1','Sum_C/2';  'i_Z/1','Sum_C/3';  'by_Ron/1','Sum_C/4'; ...
        'Sum_C/1','by_Coss/1';  'by_Coss/1','v_DS/1';  'v_DS/1','Log_eq/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
d = out.vds_eq.Data - out.vds.Data;
rms_V = sqrt(trapz(out.vds.Time, d.^2)/out.vds.Time(end));
fprintf('Peak: Simscape %.1f V, equations %.1f V. RMS difference %.2f V\n', ...
    max(out.vds.Data), max(out.vds_eq.Data), rms_V);
figure;  plot(out.vds.Time*1e6, out.vds.Data, out.vds_eq.Time*1e6, out.vds_eq.Data, '--');
xlabel('Time (\mus)');  ylabel('V_{DS} (V)');  legend('Simscape', 'equations');  grid on;

%% Step 9: fault - the Zener breaks open at 12 us
lh = get_param([mdl '/D_block'], 'LineHandles');
delete_line(lh.RConn(1));                        % cut the wire from D_block to the meter
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Orientation', 'up', 'Position', pos(950, 385, 40, 40), ...
    'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
wire('D_block/RConn 1', 'S_fault/LConn 2');
wire('S_fault/RConn 1', 'I_Z_meter/LConn 1');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '12e-6', ...
    'Before', '1', 'After', '0', 'Position', pos(700, 340, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], 'Position', pos(780, 345, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
out = sim(mdl);
for k = 1:2
    fprintf('Cycle %d: peak V_DS %.0f V, peak Zener current %.2f A\n', k, ...
        peak(out.vds, (k-1)*10e-6, k*10e-6), peak(out.iz, (k-1)*10e-6 + 4e-6, k*10e-6));
end

%% Step 10: turn the clamp into your own masked block; 4-channel Scope
names = {'D_block', 'S_fault', 'I_Z_meter', 'D_Z', 'V_Z_meter', 'R_Z'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'Zener_Clamp');
zcl = [mdl '/Zener_Clamp'];
ports = {'rail', 'V_out', 'fault', 'I_out', 'drain'};        % names for Conn1..Conn5
for k = 1:5, set_param(sprintf('%s/Conn%d', zcl, k), 'Name', ports{k}); end
set_param(zcl, 'Position', pos(950, 260, 100, 170));         % tidy spot for the new block
lh = get_param(zcl, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);        % redraw its wires neatly
m = Simulink.Mask.create(zcl);                   % same as Ctrl+M
par = {'V_Z', 'Zener voltage [V]', '200';  'Z_ZT', 'Zener resistance [Ohm]', '0.45'; ...
       'R_Z', 'Series resistor [Ohm]', '0.5';  'V_f', 'Forward voltage of D_block [V]', '0.9'};
for k = 1:4
    m.addParameter('Type', 'edit', 'Name', par{k,1}, 'Prompt', par{k,2}, 'Value', par{k,3});
end
m.Initialization = 'assert(V_Z > 0 && R_Z > 0, ''V_Z and R_Z must be above 0.'');';
set_param([zcl '/D_Z'], 'BV', 'V_Z', 'Rz', 'Z_ZT');          % inside the block, use the names
set_param([zcl '/R_Z'], 'R', 'R_Z');  set_param([zcl '/D_block'], 'Vf', 'V_f');
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('Gate/1', 'Scope/2');  wire('PS_I/1', 'Scope/3');  wire('PS_Z/1', 'Scope/4');
titles = {'CH1 V_DS [V]', 'CH2 V_GS [V]', 'CH3 I_Z [A]', 'CH4 V_Z [V]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves zener_handson.slx in this folder
fprintf('With your block: healthy peak %.0f V, peak after the fault %.0f V\n', ...
    peak(out.vds, 0, 10e-6), peak(out.vds, 10e-6, 20e-6));
% Try it: set_param([mdl '/Fault'], 'Time', '1'), change V_Z and run again.
