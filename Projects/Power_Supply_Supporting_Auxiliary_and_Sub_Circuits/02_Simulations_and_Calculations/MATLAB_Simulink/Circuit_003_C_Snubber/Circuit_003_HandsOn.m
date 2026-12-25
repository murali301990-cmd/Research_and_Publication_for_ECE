%% Circuit 003 C snubber: build it yourself, one section at a time
% Open this file in MATLAB and run it section by section (Run Section, or Ctrl+Enter).
% Do the sections in order. To start again, run Step 1 again.
% The matching PDF guide explains every step: Circuit_003_C_Snubber_HandsOn_RevA.pdf
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V_bus = 400;  I_load = 18;  C_oss = 350e-12;          % bus, switched current, switch capacitance
L_loop = 12e-9;  L_bus = 100e-9;                      % short loop, long wiring to the bulk capacitor
C_snub = 100e-9;  ESR = 0.015;                        % the snubber capacitor
R_loop = 0.1;  R_bus = 0.3;  V_f = 0.8;  R_d = 0.05;  % loop, bus wiring, upper diode
k_damp = @(z) exp(-z.*acos(z)./sqrt(1 - z.^2));       % what is left at the first peak
Z      = @(L) sqrt(L/C_oss);
Vpk    = @(L, R) V_bus + V_f + I_load*R + I_load*Z(L).*k_damp(R./(2*Z(L)));
f_ring = @(L) 1./(2*pi*sqrt(L*C_oss));
Vpk_bare = Vpk(L_loop + L_bus, R_loop + R_d + R_bus); % no C_snub: the long loop rings
Vpk_snub = Vpk(L_loop, R_loop + R_d + ESR);           % with C_snub: only the short loop rings
dV_bus   = I_load*sqrt(L_bus/C_snub);                 % swing of the local bus, roughly
fprintf('Without C_snub: peak %.0f V, ringing at %.1f MHz\n', Vpk_bare, f_ring(L_loop + L_bus)/1e6);
fprintf('With C_snub: peak %.0f V, ringing at %.1f MHz, local bus swing about %.0f V\n', ...
    Vpk_snub, f_ring(L_loop)/1e6, dV_bus);

%% Step 1: make a new, empty model
mdl = 'csnub_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: bus, wiring, commutation loop, load and switch
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_bus'], ...
    'Orientation', 'down', 'Position', pos(60, 460, 40, 40), 'dc_voltage', '400');
add_block('ee_lib/Passive/Resistor', [mdl '/R_bus'], 'Position', pos(150, 90, 40, 20), 'R', '0.3');
add_block('ee_lib/Passive/Inductor', [mdl '/L_bus'], 'Position', pos(240, 90, 40, 20), 'l', '100e-9');
add_block('ee_lib/Passive/Inductor', [mdl '/L_loop'], 'Position', pos(570, 90, 40, 20), 'l', '12e-9');
add_block('ee_lib/Passive/Resistor', [mdl '/R_loop'], 'Position', pos(650, 90, 40, 20), 'R', '0.1');
add_block(['ee_lib/Semiconductors &' NL 'Converters/Diode'], [mdl '/D_high'], ...
    'Orientation', 'left', 'Position', pos(735, 90, 30, 20), 'Vf', '0.8', 'Ron', '0.05');
add_block('ee_lib/Sources/Current Source', [mdl '/I_load'], ...
    'Orientation', 'left', 'Position', pos(420, 10, 40, 40), 'dc_current', '18');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_oss'], ...
    'Orientation', 'down', 'Position', pos(810, 460, 20, 40), 'c', '350e-12');
add_block(['ee_lib/Semiconductors &' NL 'Converters/MOSFET' NL '(Ideal,' NL 'Switching)'], ...
    [mdl '/Q1'], 'Position', pos(1040, 455, 40, 50), 'Rds', '0.05', ...
    'Goff', '1e-9', 'diode_Goff', '1e-9');               % the defaults leak and damp the ringing
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate'], 'PulseType', 'Time based', ...
    'Amplitude', '12', 'Period', '8e-6', 'PulseWidth', '50', 'Position', pos(900, 465, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_g'], 'Position', pos(970, 470, 20, 20));
wire('V_bus/LConn 1',  'R_bus/LConn 1');      % + of the bulk supply
wire('R_bus/RConn 1',  'L_bus/LConn 1');
wire('L_bus/RConn 1',  'L_loop/LConn 1');     % the local bus node
wire('L_loop/RConn 1', 'R_loop/LConn 1');
wire('R_loop/RConn 1', 'D_high/RConn 1');     % cathode of the upper diode
wire('D_high/LConn 1', 'C_oss/LConn 1');      % anode: the drain (switch) node
wire('V_bus/LConn 1',  'I_load/RConn 1');     % the load current leaves the bulk supply ...
wire('I_load/LConn 1', 'C_oss/LConn 1');      % ... and enters the drain node
wire('C_oss/LConn 1',  'Q1/RConn 1');
wire('V_bus/RConn 1',  'C_oss/RConn 1');      % the 0 V return
wire('C_oss/RConn 1',  'Q1/RConn 2');
wire('Gate/1', 'S2PS_g/1');
wire('S2PS_g/RConn 1', 'Q1/LConn 1');

%% Step 3: ground, solver, two voltage meters and the scope
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], ...
    'Position', pos(170, 590, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(40, 590, 60, 30));
wire('V_bus/RConn 1', 'GND/LConn 1');
wire('V_bus/RConn 1', 'Solver/RConn 1');
VM = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
add_block(VM, [mdl '/V_DS_meter'],  'Position', pos(1140, 455, 40, 50));
add_block(VM, [mdl '/V_loc_meter'], 'Position', pos(490, 250, 40, 50));
wire('C_oss/LConn 1',  'V_DS_meter/LConn 1');   wire('C_oss/RConn 1', 'V_DS_meter/RConn 2');
wire('L_loop/LConn 1', 'V_loc_meter/LConn 1');  wire('V_bus/RConn 1', 'V_loc_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_V'], ...
    'Unit', 'V', 'Position', pos(1240, 340, 30, 20));
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_Vb'], ...
    'Unit', 'V', 'Position', pos(1240, 200, 30, 20));
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1420, 60, 40, 60));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_V'], ...
    'VariableName', 'vds', 'SaveFormat', 'Timeseries', 'Position', pos(1410, 335, 60, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_Vb'], ...
    'VariableName', 'vb', 'SaveFormat', 'Timeseries', 'Position', pos(1410, 195, 60, 30));
wire('V_DS_meter/RConn 1',  'PS_V/LConn 1');   wire('PS_V/1',  'Log_V/1');
wire('V_loc_meter/RConn 1', 'PS_Vb/LConn 1');  wire('PS_Vb/1', 'Log_Vb/1');
wire('PS_V/1', 'Scope/1');

%% Step 4: solver settings and first run, without the snubber capacitor
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '5e-6', ...
    'MaxStep', '5e-10', 'RelTol', '1e-8');
out = sim(mdl);
t = out.vds.Time;  v = out.vds.Data;
[Vmax, k] = max(v);
w = v - 400;                                              % count the rising crossings of 400 V
up = find(w(1:end-1) < 0 & w(2:end) >= 0 & t(1:end-1) > t(k) & t(1:end-1) < t(k) + 200e-9);
fprintf('Without C_snub: peak %.1f V, %.0f ns after turn-off, ringing at %.1f MHz\n', ...
    Vmax, (t(k) - 4e-6)*1e9, 1e-6/mean(diff(t(up))));

%% Step 5: add the snubber capacitor, its ESR and a current meter
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_meter'], ...
    'Orientation', 'down', 'Position', pos(370, 230, 40, 40));
add_block('ee_lib/Passive/Capacitor', [mdl '/C_snub'], 'Orientation', 'down', ...
    'Position', pos(380, 310, 20, 40), 'c', '100e-9', ...
    'vc_specify', 'on', 'vc_priority', 'High', 'vc', '400');     % starts charged to the bus
add_block('ee_lib/Passive/Resistor', [mdl '/ESR'], 'Orientation', 'down', ...
    'Position', pos(380, 390, 20, 40), 'R', '0.015');
wire('L_loop/LConn 1',  'I_meter/LConn 1');   % from the local bus
wire('I_meter/RConn 2', 'C_snub/LConn 1');
wire('C_snub/RConn 1',  'ESR/LConn 1');
wire('V_bus/RConn 1',   'ESR/RConn 1');       % to the return
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_I'], ...
    'Unit', 'A', 'Position', pos(1240, 270, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_I'], ...
    'VariableName', 'isn', 'SaveFormat', 'Timeseries', 'Position', pos(1410, 265, 60, 30));
wire('I_meter/RConn 1', 'PS_I/LConn 1');  wire('PS_I/1', 'Log_I/1');
out = sim(mdl);
t = out.vds.Time;  v = out.vds.Data;
[Vmax, k] = max(v);
w = v - out.vb.Data;                                      % the ring sits on the local bus voltage
up = find(w(1:end-1) < 0 & w(2:end) >= 0 & t(1:end-1) > t(k) & t(1:end-1) < t(k) + 100e-9);
fprintf('With C_snub: peak %.1f V, ringing at %.1f MHz\n', Vmax, 1e-6/mean(diff(t(up))));
fprintf('Local bus: highest %.1f V.  Capacitor current: highest %.1f A\n', ...
    max(out.vb.Data), max(out.isn.Data));

%% Step 6: experiment - does a bigger capacitor lower the peak?
C_values = [10e-9 47e-9 100e-9 470e-9];
res = zeros(numel(C_values), 3);
for k = 1:numel(C_values)
    set_param([mdl '/C_snub'], 'c', num2str(C_values(k)));
    out = sim(mdl);
    res(k, :) = [max(out.vds.Data), max(out.vb.Data) - 400, I_load*sqrt(L_bus/C_values(k))];
end
set_param([mdl '/C_snub'], 'c', '100e-9');                % put the design value back
disp(array2table([C_values.'*1e9, round(res, 1)], 'VariableNames', ...
    {'C_snub_nF', 'Peak_V_DS_V', 'Bus_swing_V', 'Hand_swing_V'}));

%% Step 7: experiment - what does the loop length do?
L_values = [4e-9 7e-9 12e-9 20e-9 35e-9];
peaks = zeros(size(L_values));
for k = 1:numel(L_values)
    set_param([mdl '/L_loop'], 'l', num2str(L_values(k)));
    out = sim(mdl);
    peaks(k) = max(out.vds.Data);
end
set_param([mdl '/L_loop'], 'l', '12e-9');
hand = Vpk(L_values, R_loop + R_d + ESR);
disp(array2table([L_values.'*1e9, round([hand.' peaks.'], 1), round(100*(peaks.'/400 - 1), 1)], ...
    'VariableNames', {'L_loop_nH', 'Hand_V', 'Peak_V_DS_V', 'Overshoot_pct'}));

%% Step 8: the same circuit written as equations (four Integrator blocks)
%   C_oss  dv/dt  = I_load - il - g*v/R_on          v  = drain voltage, g = 1 when Q1 is on
%   L_loop dil/dt = v - V_f - (R_loop+R_d)*il - vb  il = loop current, never below zero
%   C_snub dvc/dt = il - ib                         vb = vc + ESR*(il - ib), the local bus
%   L_bus  dib/dt = vb - V_bus - R_bus*ib           ib = current in the bus wiring
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';
add_block(K, [mdl '/I_load_eq'], 'Value', '18', 'Position', pos(40, 770, 40, 30));
add_block(A, [mdl '/Sum_C'],    'Inputs', '+--', 'Position', pos(150, 765, 20, 60));
add_block(G, [mdl '/by_Coss'],  'Gain', '1/350e-12', 'Position', pos(220, 780, 70, 30));
add_block(I, [mdl '/v_DS'],     'Position', pos(340, 780, 30, 30));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_eq'], 'PulseType', 'Time based', ...
    'Amplitude', '1', 'Period', '8e-6', 'PulseWidth', '50', ...
    'Orientation', 'left', 'Position', pos(440, 880, 30, 30));
add_block(P, [mdl '/g_times_v'], 'Orientation', 'left', 'Position', pos(340, 860, 30, 40));
add_block(G, [mdl '/by_Ron'],   'Gain', '1/0.05', 'Orientation', 'left', 'Position', pos(230, 865, 50, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_eq'], 'VariableName', 'vds_eq', ...
    'SaveFormat', 'Timeseries', 'Position', pos(560, 780, 60, 30));
add_block(K, [mdl '/V_f_eq'],   'Value', '0.8', 'Position', pos(40, 975, 40, 30));
add_block(A, [mdl '/Sum_L'],    'Inputs', '+---', 'Position', pos(150, 960, 20, 80));
add_block(G, [mdl '/by_Lloop'], 'Gain', '1/12e-9', 'Position', pos(220, 985, 70, 30));
add_block(I, [mdl '/i_loop'],   'LimitOutput', 'on', 'UpperSaturationLimit', 'inf', ...
    'LowerSaturationLimit', '0', 'Position', pos(340, 985, 30, 30));    % this limit is the diode
add_block(G, [mdl '/R_loop_eq'], 'Gain', '0.15', 'Orientation', 'left', 'Position', pos(230, 1065, 50, 30));
add_block(A, [mdl '/Sum_i'],    'Inputs', '+-', 'Position', pos(470, 985, 20, 50));
add_block(G, [mdl '/by_Csnub'], 'Gain', '1/100e-9', 'Position', pos(560, 965, 70, 30));
add_block(I, [mdl '/v_Cs'],     'InitialCondition', '400', 'Position', pos(680, 965, 30, 30));
add_block('simulink/Sources/Step', [mdl '/ESR_eq'], 'Time', '1', 'Before', '0.015', ...
    'After', '1e4', 'Position', pos(560, 1055, 30, 30));      % stays 0.015; Step 9 moves the time
add_block(P, [mdl '/v_ESR'],    'Position', pos(680, 1035, 30, 40));
add_block(A, [mdl '/v_loc'],    'Inputs', '++', 'Position', pos(780, 970, 20, 60));
add_block(K, [mdl '/V_bus_eq'], 'Value', '400', 'Position', pos(40, 1185, 40, 30));
add_block(A, [mdl '/Sum_b'],    'Inputs', '+--', 'Position', pos(150, 1170, 20, 60));
add_block(G, [mdl '/by_Lbus'],  'Gain', '1/100e-9', 'Position', pos(220, 1185, 70, 30));
add_block(I, [mdl '/i_bus'],    'Position', pos(340, 1185, 30, 30));
add_block(G, [mdl '/R_bus_eq'], 'Gain', '0.3', 'Orientation', 'left', 'Position', pos(230, 1265, 50, 30));
conn = {'I_load_eq/1','Sum_C/1';  'i_loop/1','Sum_C/2';  'by_Ron/1','Sum_C/3'; ...
        'Sum_C/1','by_Coss/1';  'by_Coss/1','v_DS/1';  'v_DS/1','Log_eq/1'; ...
        'v_DS/1','g_times_v/1';  'Gate_eq/1','g_times_v/2';  'g_times_v/1','by_Ron/1'; ...
        'v_DS/1','Sum_L/1';  'V_f_eq/1','Sum_L/2';  'R_loop_eq/1','Sum_L/3';  'v_loc/1','Sum_L/4'; ...
        'Sum_L/1','by_Lloop/1';  'by_Lloop/1','i_loop/1';  'i_loop/1','R_loop_eq/1'; ...
        'i_loop/1','Sum_i/1';  'i_bus/1','Sum_i/2';  'Sum_i/1','by_Csnub/1';  'by_Csnub/1','v_Cs/1'; ...
        'Sum_i/1','v_ESR/1';  'ESR_eq/1','v_ESR/2';  'v_Cs/1','v_loc/1';  'v_ESR/1','v_loc/2'; ...
        'v_loc/1','Sum_b/1';  'V_bus_eq/1','Sum_b/2';  'R_bus_eq/1','Sum_b/3'; ...
        'Sum_b/1','by_Lbus/1';  'by_Lbus/1','i_bus/1';  'i_bus/1','R_bus_eq/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
d = out.vds_eq.Data - out.vds.Data;
rms_V = sqrt(trapz(out.vds.Time, d.^2)/out.vds.Time(end));
fprintf('Peak: Simscape %.1f V, equations %.1f V. RMS difference %.2f V\n', ...
    max(out.vds.Data), max(out.vds_eq.Data), rms_V);
figure;  plot(out.vds.Time*1e6, out.vds.Data, out.vds_eq.Time*1e6, out.vds_eq.Data, '--');
xlabel('Time (\mus)');  ylabel('V_{DS} (V)');  legend('Simscape', 'equations');  grid on;

%% Step 9: fault - the solder joint of C_snub opens at 11.5 us
lh = get_param([mdl '/I_meter'], 'LineHandles');
delete_line(lh.LConn(1));                        % cut the wire from the local bus to the meter
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Orientation', 'down', 'Position', pos(370, 150, 40, 40), ...
    'R_closed', '1e-3', 'G_open', '1e-4', 'Threshold', '0.5');      % open = 10 kOhm
wire('L_loop/LConn 1',  'S_fault/LConn 2');
wire('S_fault/RConn 1', 'I_meter/LConn 1');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '11.5e-6', ...
    'Before', '1', 'After', '0', 'Position', pos(150, 155, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], 'Position', pos(240, 160, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
set_param([mdl '/ESR_eq'], 'Time', '11.5e-6');   % the same fault for the equations
set_param(mdl, 'StopTime', '14e-6');             % turn-off at 4 us (healthy) and 12 us (faulty)
out = sim(mdl);
t = out.vds.Time;
fprintf('C_snub connected: %.1f V.  C_snub open: %.1f V\n', ...
    max(out.vds.Data(t < 11.5e-6)), max(out.vds.Data(t >= 11.5e-6)));

%% Step 10: turn the snubber into your own masked block; 4-channel Scope
names = {'S_fault', 'I_meter', 'C_snub', 'ESR'};
h = cellfun(@(n) get_param([mdl '/' n], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'C_Snubber');
snub = [mdl '/C_Snubber'];
set_param(snub, 'Position', pos(330, 200, 120, 110));        % tidy spot for the new block
ports = {'local_bus', 'fault', 'I_out', 'return'};           % names for Conn1..Conn4
for k = 1:4, set_param(sprintf('%s/Conn%d', snub, k), 'Name', ports{k}); end
lh = get_param(snub, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);        % redraw its wires neatly
m = Simulink.Mask.create(snub);                  % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'C_snub_nF', ...
    'Prompt', 'Snubber capacitance [nF]', 'Value', '100');
m.addParameter('Type', 'edit', 'Name', 'ESR_mOhm', ...
    'Prompt', 'Series resistance ESR [mOhm]', 'Value', '15');
m.Initialization = 'C_s = C_snub_nF*1e-9;  R_esr = ESR_mOhm*1e-3;';   % convert to F and Ohm
set_param([snub '/C_snub'], 'c', 'C_s');         % inside the block, use the variable names
set_param([snub '/ESR'], 'R', 'R_esr');
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('Gate/1', 'Scope/2');  wire('PS_I/1', 'Scope/3');  wire('PS_Vb/1', 'Scope/4');
titles = {'CH1 V_DS [V]', 'CH2 V_GS [V]', 'CH3 I_snub [A]', 'CH4 V_bus local [V]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves csnub_handson.slx in this folder
t = out.vds.Time;
fprintf('With your block: C_snub connected %.1f V, open %.1f V\n', ...
    max(out.vds.Data(t < 11.5e-6)), max(out.vds.Data(t >= 11.5e-6)));
% Try it: set_param(snub, 'C_snub_nF', '10'), press Run and watch CH4.
