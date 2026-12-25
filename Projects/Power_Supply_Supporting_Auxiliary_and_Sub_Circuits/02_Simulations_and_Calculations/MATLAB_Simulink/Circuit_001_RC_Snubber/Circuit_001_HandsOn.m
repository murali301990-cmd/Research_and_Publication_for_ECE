%% Circuit 001 RC snubber: build it yourself, one section at a time
% Open this file in MATLAB and run it section by section (Run Section, or Ctrl+Enter).
% Do the sections in order. To start again, run Step 1 again.
% The matching PDF guide explains every step: Circuit_001_RC_Snubber_HandsOn_RevA.pdf
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V_bus = 300;   L = 45e-9;   C_oss = 450e-12;   R_par = 0.5;
t_r   = 8e-9;  C_s = 2.2e-9;  f_sw = 100e3;
Z0   = sqrt(L/C_oss);                    % characteristic impedance [Ohm]
f0   = 1/(2*pi*sqrt(L*C_oss));           % ring frequency [Hz]
zeta = R_par/(2*Z0);                     % damping of the loop
x    = t_r*f0;                           % edge time as a share of one ring period
Vpk_bare = V_bus*(1 + sin(pi*x)/(pi*x)*exp(-pi*zeta/sqrt(1 - zeta^2)));
P_Rs = C_s*V_bus^2*f_sw;                 % power burnt in the snubber resistor [W]
fprintf('Z0 = %.1f Ohm, f0 = %.1f MHz, peak without snubber = %.0f V, P_Rs = %.1f W\n', ...
    Z0, f0/1e6, Vpk_bare, P_Rs);

%% Step 1: make a new, empty model
mdl = 'snubber_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: the power loop (source, loop resistance, loop inductance, switch capacitance)
% Layout used here: drain rail on top, return rail at the bottom, parts hanging between.
add_block('ee_lib/Sources/Pulse Voltage Source', [mdl '/V_edge'], ...
    'Orientation', 'down', 'Position', pos(60, 380, 40, 40), ...
    'V1', '0', 'V2', '300', 'TD', '100e-9', 'TR', '8e-9', 'TF', '1e-12', ...
    'PW', '192e-9', 'PER', '500e-9');
add_block('ee_lib/Passive/Resistor', [mdl '/R_par'], ...
    'Position', pos(150, 50, 40, 20), 'R', '0.5');
add_block('ee_lib/Passive/Inductor', [mdl '/L_loop'], ...
    'Position', pos(250, 50, 40, 20), 'l', '45e-9');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_oss'], ...
    'Orientation', 'down', 'Position', pos(340, 380, 20, 40), 'c', '450e-12');
wire('V_edge/LConn 1', 'R_par/LConn 1');      % source + to R_par
wire('R_par/RConn 1',  'L_loop/LConn 1');
wire('L_loop/RConn 1', 'C_oss/LConn 1');      % this is the drain node
wire('V_edge/RConn 1', 'C_oss/RConn 1');      % this is the return node

%% Step 3: ground, solver, voltage meter and scope
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], ...
    'Position', pos(170, 480, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], ...
    'Position', pos(40, 480, 60, 30));
wire('V_edge/RConn 1', 'GND/LConn 1');
wire('V_edge/RConn 1', 'Solver/RConn 1');
add_block(['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'], [mdl '/V_DS_meter'], ...
    'Position', pos(800, 370, 40, 50));
wire('L_loop/RConn 1', 'V_DS_meter/LConn 1');  % + terminal on the drain
wire('V_edge/RConn 1', 'V_DS_meter/RConn 2');  % - terminal on the return
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_V'], ...
    'Unit', 'V', 'Position', pos(890, 140, 30, 20));
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1030, 50, 40, 60));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_V'], ...
    'VariableName', 'vds', 'SaveFormat', 'Timeseries', 'Position', pos(1020, 135, 60, 30));
wire('V_DS_meter/RConn 1', 'PS_V/LConn 1');
wire('PS_V/1', 'Scope/1');
wire('PS_V/1', 'Log_V/1');

%% Step 4: solver settings and first run
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '300e-9', ...
    'MaxStep', '2e-10', 'RelTol', '1e-6');
out = sim(mdl);
v = out.vds.Data;  t = out.vds.Time;
[Vpk, k] = max(v);
up = find(v(1:end-1) < 300 & v(2:end) >= 300);      % moments where v rises through 300 V
f_ring = 1/mean(diff(t(up)));
fprintf('No snubber: peak %.1f V at %.1f ns, ringing at %.1f MHz\n', ...
    Vpk, t(k)*1e9, f_ring/1e6);

%% Step 5: add the RC snubber, with a current meter in series
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_meter'], ...
    'Orientation', 'down', 'Position', pos(440, 200, 40, 40));
add_block('ee_lib/Passive/Resistor', [mdl '/R_s'], ...
    'Orientation', 'down', 'Position', pos(450, 290, 20, 40), 'R', '10');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_s'], ...
    'Orientation', 'down', 'Position', pos(450, 380, 20, 40), 'c', '2.2e-9');
wire('L_loop/RConn 1',  'I_meter/LConn 1');   % from the drain
wire('I_meter/RConn 2', 'R_s/LConn 1');
wire('R_s/RConn 1',     'C_s/LConn 1');
wire('V_edge/RConn 1',  'C_s/RConn 1');       % back to the return
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_I'], ...
    'Unit', 'A', 'Position', pos(960, 265, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_I'], ...
    'VariableName', 'isn', 'SaveFormat', 'Timeseries', 'Position', pos(1020, 260, 60, 30));
wire('I_meter/RConn 1', 'PS_I/LConn 1');
wire('PS_I/1', 'Log_I/1');
out = sim(mdl);
fprintf('With snubber: peak %.1f V, peak snubber current %.1f A\n', ...
    max(out.vds.Data), max(out.isn.Data));

%% Step 6: experiment - what does R_s do?
R_values = [2 5 10 20 50];
peaks = zeros(size(R_values));
for k = 1:numel(R_values)
    set_param([mdl '/R_s'], 'R', num2str(R_values(k)));
    out = sim(mdl);
    peaks(k) = max(out.vds.Data);
end
set_param([mdl '/R_s'], 'R', '10');                  % put the design value back
disp(table(R_values.', round(peaks.', 1), 'VariableNames', {'R_s_Ohm', 'Peak_V_DS_V'}));

%% Step 7: add the MOSFET with its gate drive, and a voltage meter on C_s
add_block(['ee_lib/Semiconductors &' NL 'Converters/MOSFET' NL '(Ideal,' NL 'Switching)'], ...
    [mdl '/Q1'], 'Position', pos(700, 370, 40, 50), 'Rds', '0.05');
wire('L_loop/RConn 1', 'Q1/RConn 1');         % drain
wire('V_edge/RConn 1', 'Q1/RConn 2');         % source
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate'], 'PulseType', 'Time based', ...
    'Amplitude', '12', 'Period', '500e-9', 'PulseWidth', '60', 'PhaseDelay', '300e-9', ...
    'Position', pos(590, 130, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_g'], ...
    'Position', pos(650, 135, 20, 20));
wire('Gate/1', 'S2PS_g/1');
wire('S2PS_g/RConn 1', 'Q1/LConn 1');
add_block(['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'], [mdl '/V_Cs_meter'], ...
    'Position', pos(530, 370, 40, 50));
wire('C_s/LConn 1', 'V_Cs_meter/LConn 1');
wire('C_s/RConn 1', 'V_Cs_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_Vcs'], ...
    'Unit', 'V', 'Position', pos(960, 335, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_Vcs'], ...
    'VariableName', 'vcs', 'SaveFormat', 'Timeseries', 'Position', pos(1020, 330, 60, 30));
wire('V_Cs_meter/RConn 1', 'PS_Vcs/LConn 1');
wire('PS_Vcs/1', 'Log_Vcs/1');
set_param(mdl, 'StopTime', '500e-9');
out = sim(mdl);
t = out.isn.Time;
fprintf('Turn-off: peak %.1f V, charging %.1f A. Turn-on: discharge %.1f A\n', ...
    max(out.vds.Data), max(out.isn.Data), -min(out.isn.Data(t > 300e-9)));

%% Step 8: the same circuit written as equations (three Integrator blocks)
%   L     di/dt  = v_in - R_par*i - v        i  = loop current
%   C_oss dv/dt  = i - i_s - g*v/R_on        v  = drain voltage, g = 1 when Q1 is on
%   C_s   dvc/dt = i_s = (v - vc)/R_s        vc = snubber capacitor voltage
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
add_block('simulink/Sources/Repeating Sequence', [mdl '/v_in'], ...
    'Position', pos(60, 650, 30, 30), 'rep_seq_y', '[0 0 300 300 0 0]', ...
    'rep_seq_t', '[0 100e-9 108e-9 300e-9 300.001e-9 500e-9]');
add_block(A, [mdl '/Sum_L'],  'Inputs', '+--', 'Position', pos(140, 640, 20, 60));
add_block(G, [mdl '/by_L'],   'Gain', '1/45e-9', 'Position', pos(190, 655, 60, 30));
add_block(I, [mdl '/i_L'],    'Position', pos(290, 655, 30, 30));
add_block(G, [mdl '/R_par_eq'], 'Gain', '0.5', 'Orientation', 'left', ...
    'Position', pos(220, 730, 40, 30));
add_block(A, [mdl '/Sum_C'],  'Inputs', '+--', 'Position', pos(380, 640, 20, 60));
add_block(G, [mdl '/by_Coss'], 'Gain', '1/450e-12', 'Position', pos(430, 655, 70, 30));
add_block(I, [mdl '/v_DS'],   'Position', pos(540, 655, 30, 30));
add_block(P, [mdl '/g_times_v'], 'Orientation', 'left', 'Position', pos(480, 755, 30, 40));
add_block(G, [mdl '/by_Ron'], 'Gain', '1/0.05', 'Orientation', 'left', ...
    'Position', pos(390, 760, 50, 30));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_eq'], 'PulseType', 'Time based', ...
    'Amplitude', '1', 'Period', '500e-9', 'PulseWidth', '60', 'PhaseDelay', '300e-9', ...
    'Orientation', 'left', 'Position', pos(580, 735, 30, 30));
add_block(A, [mdl '/v_minus_vc'], 'Inputs', '+-', 'Position', pos(640, 650, 20, 40));
add_block(G, [mdl '/by_Rs'],  'Gain', '1/10', 'Position', pos(690, 655, 40, 30));
add_block(P, [mdl '/i_s'],    'Position', pos(760, 650, 30, 40));
add_block('simulink/Sources/Step', [mdl '/Snubber_ok'], 'Time', '1', 'Before', '1', ...
    'After', '0', 'Position', pos(700, 720, 30, 30));   % stays 1; Step 9 moves the time
add_block(G, [mdl '/by_Cs'],  'Gain', '1/2.2e-9', 'Position', pos(830, 655, 60, 30));
add_block(I, [mdl '/v_Cs'],   'Position', pos(930, 655, 30, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_eq'], 'VariableName', 'vds_eq', ...
    'SaveFormat', 'Timeseries', 'Position', pos(620, 590, 60, 30));
conn = {'v_in/1','Sum_L/1';  'Sum_L/1','by_L/1';  'by_L/1','i_L/1';  'i_L/1','R_par_eq/1'; ...
        'R_par_eq/1','Sum_L/2';  'v_DS/1','Sum_L/3';  'i_L/1','Sum_C/1';  'i_s/1','Sum_C/2'; ...
        'by_Ron/1','Sum_C/3';  'Sum_C/1','by_Coss/1';  'by_Coss/1','v_DS/1'; ...
        'Gate_eq/1','g_times_v/1';  'v_DS/1','g_times_v/2';  'g_times_v/1','by_Ron/1'; ...
        'v_DS/1','v_minus_vc/1';  'v_Cs/1','v_minus_vc/2';  'v_minus_vc/1','by_Rs/1'; ...
        'by_Rs/1','i_s/1';  'Snubber_ok/1','i_s/2';  'i_s/1','by_Cs/1';  'by_Cs/1','v_Cs/1'; ...
        'v_DS/1','Log_eq/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
d = out.vds_eq.Data - out.vds.Data;
fprintf('Equations against Simscape: largest difference %.2f V\n', max(abs(d)));
figure;  plot(out.vds.Time*1e9, out.vds.Data, out.vds_eq.Time*1e9, out.vds_eq.Data, '--');
xlabel('Time (ns)');  ylabel('V_{DS} (V)');  legend('Simscape', 'equations');  grid on;

%% Step 9: fault - the snubber goes open-circuit at 500 ns
lh = get_param([mdl '/I_meter'], 'LineHandles');
delete_line(lh.LConn(1));                        % cut the wire from the drain to the meter
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Orientation', 'down', 'Position', pos(440, 120, 40, 40), ...
    'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
wire('L_loop/RConn 1',  'S_fault/LConn 2');
wire('S_fault/RConn 1', 'I_meter/LConn 1');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '500e-9', ...
    'Before', '1', 'After', '0', 'Position', pos(290, 90, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], ...
    'Position', pos(390, 95, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
set_param([mdl '/Snubber_ok'], 'Time', '500e-9');  % the same fault for the equations
set_param(mdl, 'StopTime', '1e-6');
out = sim(mdl);
t = out.vds.Time;
fprintf('Healthy turn-off: %.1f V.  Snubber open: %.1f V\n', ...
    max(out.vds.Data(t < 500e-9)), max(out.vds.Data(t >= 500e-9)));

%% Step 10: turn the snubber into your own masked block; 4-channel Scope
names = {'S_fault', 'I_meter', 'R_s', 'C_s', 'V_Cs_meter'};
h = cellfun(@(n) get_param([mdl '/' n], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'RC_Snubber');
snub = [mdl '/RC_Snubber'];
set_param(snub, 'Position', pos(490, 200, 80, 130));       % tidy spot for the new block
ports = {'drain', 'fault', 'I_out', 'Vcs_out', 'return'};     % names for Conn1..Conn5
for k = 1:5, set_param(sprintf('%s/Conn%d', snub, k), 'Name', ports{k}); end
lh = get_param(snub, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);       % redraw its wires neatly
m = Simulink.Mask.create(snub);                  % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'R_s', ...
    'Prompt', 'Snubber resistance [Ohm]', 'Value', '10');
m.addParameter('Type', 'edit', 'Name', 'C_s', ...
    'Prompt', 'Snubber capacitance [F]', 'Value', '2.2e-9');
set_param([snub '/R_s'], 'R', 'R_s');            % inside the block, use the variable names
set_param([snub '/C_s'], 'c', 'C_s');
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('Gate/1', 'Scope/2');  wire('PS_I/1', 'Scope/3');  wire('PS_Vcs/1', 'Scope/4');
titles = {'CH1 V_DS [V]', 'CH2 V_GS [V]', 'CH3 I_snub [A]', 'CH4 V_Cs [V]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves snubber_handson.slx in this folder
t = out.vds.Time;
fprintf('With your block: healthy peak %.1f V, snubber open %.1f V\n', ...
    max(out.vds.Data(t < 500e-9)), max(out.vds.Data(t >= 500e-9)));
% Try it: set_param(snub, 'R_s', '33'), press Run and watch CH1.
