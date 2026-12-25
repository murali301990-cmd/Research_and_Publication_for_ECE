%% Circuit 008 TVS diode clamp: build it yourself, one section at a time
% Open this file in MATLAB and run it section by section (Run Section, or Ctrl+Enter).
% Do the sections in order. To start again, run Step 1 again.
% The matching PDF guide explains every step: Circuit_008_TVS_Clamp_HandsOn_RevA.pdf
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V_in = 200;  T = 10e-6;  I_load = 3.2;         % input, period, load current
L_lk = 5e-6;  C_oss = 220e-12;                 % stray inductance, capacitance at the drain
V_BR = 380;  R_dyn = 10.9;  V_f = 0.9;         % TVS breakdown, TVS resistance, blocking diode
V_open = V_in + I_load*sqrt(L_lk/C_oss);       % peak without the TVS
V_C    = V_f + V_BR + I_load*R_dyn;            % highest clamp voltage
t_p    = L_lk*I_load/(V_C - V_in);             % time until the stray current is zero
P_PP   = V_C*I_load;                           % peak power in the TVS
E_p    = 0.5*L_lk*I_load^2*V_C/(V_C - V_in);   % energy per pulse
fprintf('Peak V_DS without the TVS %.0f V\n', V_open);
fprintf('With it: clamp voltage %.0f V, pulse length %.0f ns\n', V_C, t_p*1e9);
fprintf('Peak power %.0f W\n', P_PP);
fprintf('Energy %.0f uJ per pulse = %.1f W average at 100 kHz\n', E_p*1e6, E_p/T);

%% Step 1: make a new, empty model
mdl = 'tvs_handson';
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
    'Orientation', 'down', 'Position', pos(60, 260, 40, 40), 'dc_voltage', '200');
add_block(DIO, [mdl '/D_fw'], 'Orientation', 'up', 'Position', pos(230, 105, 20, 30), ...
    'Vf', '1', 'Ron', '0.02', 'Goff', '1e-9');
add_block('ee_lib/Sources/Current Source', [mdl '/I_load'], ...
    'Orientation', 'up', 'Position', pos(330, 100, 40, 40), 'dc_current', '3.2');
add_block('ee_lib/Passive/Inductor', [mdl '/L_lk'], 'Position', pos(550, 205, 50, 30), ...
    'l', '5e-6', 'r', '0', 'g', '1/3000');
add_block(FET, [mdl '/Q1'], 'Position', pos(620, 350, 40, 50), 'Rds', '0.3', 'Goff', '1e-9', ...
    'diode_Vf', '0.8', 'diode_Ron', '0.02', 'diode_Goff', '1e-9');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_oss'], ...
    'Orientation', 'down', 'Position', pos(730, 355, 20, 40), 'c', '220e-12');
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate'], 'PulseType', 'Time based', ...
    'Amplitude', '10', 'Period', '10e-6', 'PulseWidth', '40', 'Position', pos(375, 360, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS'], 'Position', pos(500, 365, 20, 20));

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
    'Position', pos(140, 600, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(20, 600, 60, 30));
wire('V_in/RConn 1', 'GND/LConn 1');
wire('V_in/RConn 1', 'Solver/RConn 1');
lh = get_param([mdl '/L_lk'], 'LineHandles');
delete_line(lh.LConn(1));                              % open the wire in front of L_lk
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_L_meter'], ...
    'Position', pos(460, 200, 40, 40));
wire('I_load/LConn 1', 'I_L_meter/LConn 1');           % load -> meter -> L_lk
wire('I_L_meter/RConn 2', 'L_lk/LConn 1');
add_block(['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'], [mdl '/V_DS_meter'], ...
    'Position', pos(810, 350, 40, 50));
wire('C_oss/LConn 1', 'V_DS_meter/LConn 1');  wire('C_oss/RConn 1', 'V_DS_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_V'], 'Unit', 'V', ...
    'Position', pos(1130, 600, 30, 20));
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_L'], 'Unit', 'A', ...
    'Position', pos(1130, 50, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_V'], ...
    'VariableName', 'vds', 'SaveFormat', 'Timeseries', 'Position', pos(1370, 595, 60, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_L'], ...
    'VariableName', 'iL', 'SaveFormat', 'Timeseries', 'Position', pos(1370, 45, 60, 30));
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1380, 180, 40, 110));
wire('V_DS_meter/RConn 1', 'PS_V/LConn 1');  wire('PS_V/1', 'Log_V/1');
wire('I_L_meter/RConn 1', 'PS_L/LConn 1');  wire('PS_L/1', 'Log_L/1');
wire('PS_V/1', 'Scope/1');

%% Step 4: solver settings and first run, without the TVS
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '30e-6', 'MaxStep', '2e-9', 'RelTol', '1e-6');
out = sim(mdl);
peak   = @(ts, a, b) max(ts.Data(ts.Time >= a & ts.Time < b));     % highest value between two times
before = @(ts, t0) ts.Data(find(ts.Time < t0 - 1e-12, 1, 'last')); % last value before t0
fprintf('Current in L_lk when Q1 opens: %.2f A\n', before(out.iL, 14e-6));
fprintf('Without the TVS: peak V_DS %.0f V, before turn-on %.0f V\n', ...
    peak(out.vds, 10e-6, 20e-6), before(out.vds, 20e-6));

%% Step 5: connect the TVS and its blocking diode
add_block(DIO, [mdl '/D_block'], 'Orientation', 'down', 'Position', pos(960, 240, 20, 30), ...
    'Vf', '0.9', 'Ron', '0.02', 'Goff', '1e-9');
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_TVS_meter'], ...
    'Orientation', 'down', 'Position', pos(950, 390, 40, 40));
add_block(DIO, [mdl '/D_TVS'], 'Orientation', 'up', 'Position', pos(960, 490, 20, 30), ...
    'Vf', '0.9', 'Ron', '0.02', 'Goff', '1e-9', 'ZenerEnable', 'true', 'BV', '380', 'Rz', '10.9');
wire('C_oss/LConn 1', 'D_block/LConn 1');              % drain -> D_block -> meter -> TVS -> 0 V
wire('D_block/RConn 1', 'I_TVS_meter/LConn 1');
wire('I_TVS_meter/RConn 2', 'D_TVS/RConn 1');          % the cathode of the TVS is on top
wire('D_TVS/LConn 1', 'C_oss/RConn 1');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_T'], 'Unit', 'A', ...
    'Position', pos(1130, 440, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_T'], ...
    'VariableName', 'itvs', 'SaveFormat', 'Timeseries', 'Position', pos(1370, 435, 60, 30));
wire('I_TVS_meter/RConn 1', 'PS_T/LConn 1');  wire('PS_T/1', 'Log_T/1');
add_block('simulink/Math Operations/Product', [mdl '/P_TVS'], 'Position', pos(1250, 505, 30, 40));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_P'], ...
    'VariableName', 'ptvs', 'SaveFormat', 'Timeseries', 'Position', pos(1370, 510, 60, 30));
wire('PS_T/1', 'P_TVS/1');  wire('PS_V/1', 'P_TVS/2');  wire('P_TVS/1', 'Log_P/1');
out = sim(mdl);
fprintf('With the TVS: peak V_DS %.0f V, peak TVS current %.2f A, peak power %.0f W\n', ...
    peak(out.vds, 10e-6, 20e-6), peak(out.itvs, 10e-6, 20e-6), peak(out.ptvs, 10e-6, 20e-6));

%% Step 6: look inside one pulse
t0 = 14e-6;                                                        % Q1 opens in cycle 2
c  = out.itvs.Time >= t0 & out.itvs.Time < 20e-6;
t  = out.itvs.Time(c);  iT = out.itvs.Data(c);  pT = out.ptvs.Data(c);
on = find(iT > 0.01);                                              % while the TVS conducts
E_pulse = trapz(t, pT);
fprintf('The TVS starts %.0f ns after Q1 opens and conducts for %.0f ns\n', ...
    (t(on(1)) - t0)*1e9, (t(on(end)) - t(on(1)))*1e9);
fprintf('Energy %.1f uJ per pulse = %.1f W average\n', E_pulse*1e6, E_pulse/10e-6);

%% Step 7: experiments - breakdown voltage, then stray inductance
V_values = [250 300 380 450];                                      % TVS breakdown voltage in volts
rv = zeros(4, 4);
for k = 1:4
    set_param([mdl '/D_TVS'], 'BV', num2str(V_values(k)));
    out = sim(mdl);
    c = out.ptvs.Time >= 20e-6;  E = trapz(out.ptvs.Time(c), out.ptvs.Data(c));    % last cycle
    rv(k, :) = [peak(out.vds, 20e-6, 30e-6), peak(out.ptvs, 20e-6, 30e-6), E*1e6, E/10e-6];
end
set_param([mdl '/D_TVS'], 'BV', '380');                            % put the design value back
disp(array2table([V_values.', round(rv(:, 1:2)), round(rv(:, 3:4), 1)], 'VariableNames', ...
    {'V_BR_V', 'Peak_V_DS_V', 'Peak_power_W', 'Energy_uJ', 'Average_power_W'}));
L_values = [1 5 12];                                               % stray inductance in microhenry
rl = zeros(3, 4);
for k = 1:3
    set_param([mdl '/L_lk'], 'l', sprintf('%g*1e-6', L_values(k)));
    out = sim(mdl);
    c = out.ptvs.Time >= 20e-6;  E = trapz(out.ptvs.Time(c), out.ptvs.Data(c));
    rl(k, :) = [peak(out.vds, 20e-6, 30e-6), peak(out.itvs, 20e-6, 30e-6), E*1e6, E/10e-6];
end
set_param([mdl '/L_lk'], 'l', '5e-6');
disp(array2table([L_values.', round(rl(:, 1)), round(rl(:, 2), 2), round(rl(:, 3:4), 1)], 'VariableNames', ...
    {'L_lk_uH', 'Peak_V_DS_V', 'Peak_I_TVS_A', 'Energy_uJ', 'Average_power_W'}));

%% Step 8: the same circuit written as equations (two Integrator blocks)
%   v    = V_DS,  V_a = V_in + 1 V (drop of D_fw)
%   vL   = the smaller of  V_a - v  and  R_p*(I_load - iL)       D_fw conducts, or it blocks
%   L_lk diL/dt = vL                                             iL = current in L_lk
%   i_T  = (v - 380.9)/10.92, never below 0                      the TVS and its blocking diode
%   C_oss dv/dt = iL + vL/R_p - i_T - g*v/R_on                   g = 1 when the gate is on
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';
add_block(K, [mdl '/V_a'],      'Value', '200 + 1', 'Position', pos(40, 750, 60, 30));
add_block(A, [mdl '/Sum_a'],    'Inputs', '+-', 'Position', pos(170, 750, 20, 50));
add_block(K, [mdl '/I_max'],    'Value', '3.2', 'Position', pos(40, 850, 60, 30));
add_block(A, [mdl '/Sum_i'],    'Inputs', '+-', 'Position', pos(170, 850, 20, 50));
add_block(G, [mdl '/times_Rp'], 'Gain', '3000', 'Position', pos(230, 860, 60, 30));
add_block('simulink/Math Operations/MinMax', [mdl '/v_L'], 'Function', 'min', 'Inputs', '2', ...
    'Position', pos(340, 770, 40, 50));
add_block(G, [mdl '/by_Llk'],   'Gain', '1/5e-6', 'Position', pos(430, 780, 60, 30));
add_block(I, [mdl '/i_L'],      'Position', pos(540, 780, 30, 30));
add_block(G, [mdl '/by_Rp'],    'Gain', '1/3000', 'Position', pos(430, 870, 60, 30));
add_block(A, [mdl '/Sum_C'],    'Inputs', '++--', 'Position', pos(660, 770, 20, 140));
add_block(G, [mdl '/by_Coss'],  'Gain', '1/220e-12', 'Position', pos(730, 825, 70, 30));
add_block(I, [mdl '/v_DS'],     'Position', pos(850, 825, 30, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_eq'], 'VariableName', 'vds_eq', ...
    'SaveFormat', 'Timeseries', 'Position', pos(1000, 825, 60, 30));
add_block(K, [mdl '/V_clamp'],  'Value', '380 + 0.9', 'Position', pos(230, 990, 70, 30));
add_block(A, [mdl '/Sum_T'],    'Inputs', '+-', 'Position', pos(350, 970, 20, 50));
add_block(G, [mdl '/by_Rdyn'],  'Gain', '1/(10.9 + 0.02)', 'Position', pos(440, 980, 80, 30));
add_block('simulink/Discontinuities/Saturation', [mdl '/i_T'], 'UpperLimit', 'inf', 'LowerLimit', '0', ...
    'ZeroCross', 'off', 'Position', pos(570, 980, 30, 30));                 % diode: never below 0
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_eq'], 'PulseType', 'Time based', ...
    'Amplitude', '1', 'Period', '10e-6', 'PulseWidth', '40', 'Position', pos(350, 1080, 30, 30));
add_block(P, [mdl '/g_times_v'], 'Position', pos(440, 1070, 30, 40));
add_block(G, [mdl '/by_Ron'],   'Gain', '1/0.3', 'Position', pos(530, 1075, 60, 30));
conn = {'V_a/1','Sum_a/1';  'v_DS/1','Sum_a/2';  'Sum_a/1','v_L/1'; ...
        'I_max/1','Sum_i/1';  'i_L/1','Sum_i/2';  'Sum_i/1','times_Rp/1';  'times_Rp/1','v_L/2'; ...
        'v_L/1','by_Llk/1';  'by_Llk/1','i_L/1';  'v_L/1','by_Rp/1'; ...
        'v_DS/1','Sum_T/1';  'V_clamp/1','Sum_T/2';  'Sum_T/1','by_Rdyn/1';  'by_Rdyn/1','i_T/1'; ...
        'v_DS/1','g_times_v/1';  'Gate_eq/1','g_times_v/2';  'g_times_v/1','by_Ron/1'; ...
        'i_L/1','Sum_C/1';  'by_Rp/1','Sum_C/2';  'i_T/1','Sum_C/3';  'by_Ron/1','Sum_C/4'; ...
        'Sum_C/1','by_Coss/1';  'by_Coss/1','v_DS/1';  'v_DS/1','Log_eq/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
d = out.vds_eq.Data - out.vds.Data;
rms_V = sqrt(trapz(out.vds.Time, d.^2)/out.vds.Time(end));
fprintf('Peak: Simscape %.1f V, equations %.1f V. RMS difference %.2f V\n', ...
    max(out.vds.Data), max(out.vds_eq.Data), rms_V);
figure;  plot(out.vds.Time*1e6, out.vds.Data, out.vds_eq.Time*1e6, out.vds_eq.Data, '--');
xlabel('Time (\mus)');  ylabel('V_{DS} (V)');  legend('Simscape', 'equations');  grid on;

%% Step 9: fault - the TVS breaks open at 12 us
lh = get_param([mdl '/D_block'], 'LineHandles');
delete_line(lh.RConn(1));                        % cut the wire from D_block to the meter
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Orientation', 'down', 'Position', pos(950, 310, 40, 40), ...
    'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
wire('D_block/RConn 1', 'S_fault/LConn 2');
wire('S_fault/RConn 1', 'I_TVS_meter/LConn 1');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '12e-6', ...
    'Before', '1', 'After', '0', 'Position', pos(760, 110, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], 'Position', pos(840, 115, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
out = sim(mdl);
for k = 1:2
    fprintf('Cycle %d: peak V_DS %.0f V, peak TVS current %.2f A\n', k, ...
        peak(out.vds, (k-1)*10e-6, k*10e-6), peak(out.itvs, (k-1)*10e-6 + 4e-6, k*10e-6));
end

%% Step 10: turn the clamp into your own masked block; 4-channel Scope
names = {'D_block', 'S_fault', 'I_TVS_meter', 'D_TVS'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'TVS_Clamp');
tvs = [mdl '/TVS_Clamp'];
ports = {'fault', 'drain', 'return', 'I_out'};   % names for Conn1..Conn4
for k = 1:4, set_param(sprintf('%s/Conn%d', tvs, k), 'Name', ports{k}); end
set_param(tvs, 'Position', pos(940, 230, 90, 130));          % tidy spot for the new block
lh = get_param(tvs, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);        % redraw its wires neatly
m = Simulink.Mask.create(tvs);                   % same as Ctrl+M
par = {'V_BR', 'Breakdown voltage of the TVS [V]', '380';  'R_dyn', 'Resistance of the TVS [Ohm]', '10.9'; ...
       'V_f', 'Forward voltage of D_block [V]', '0.9'};
for k = 1:3
    m.addParameter('Type', 'edit', 'Name', par{k,1}, 'Prompt', par{k,2}, 'Value', par{k,3});
end
m.Initialization = 'assert(V_BR > 0 && R_dyn > 0, ''V_BR and R_dyn must be above 0.'');';
set_param([tvs '/D_TVS'], 'BV', 'V_BR', 'Rz', 'R_dyn');           % inside the block, use the names
set_param([tvs '/D_block'], 'Vf', 'V_f');
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('Gate/1', 'Scope/2');  wire('PS_T/1', 'Scope/3');  wire('P_TVS/1', 'Scope/4');
titles = {'CH1 V_DS [V]', 'CH2 V_GS [V]', 'CH3 I_TVS [A]', 'CH4 P_TVS [W]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves tvs_handson.slx in this folder
fprintf('With your block: healthy peak %.0f V, peak after the fault %.0f V\n', ...
    peak(out.vds, 0, 10e-6), peak(out.vds, 10e-6, 20e-6));
% Try it: set_param([mdl '/Fault'], 'Time', '1'), change V_BR and run again.
