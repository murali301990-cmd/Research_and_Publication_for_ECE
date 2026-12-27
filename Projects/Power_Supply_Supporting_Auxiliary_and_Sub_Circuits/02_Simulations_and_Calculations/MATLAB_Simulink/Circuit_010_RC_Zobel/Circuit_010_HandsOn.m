%% Circuit 010 RC Zobel network: the tested steps behind the PDF guide
% The guide Circuit_010_RC_Zobel_HandsOn_RevA.pdf builds this model with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V = 320;  T = 20e-6;                           % bus voltage, period (50 kHz)
L = 25e-6;  R_L = 50;                          % load
L_s = 1e-6;  R_p = 3000;  C_p = 10e-12;        % cable, its losses, capacitance at the load
R_Z = 50;  C_Z = L/R_L^2;                      % the matching rule
tau = R_Z*C_Z;  tau_s = L_s/R_L;               % time constants of the Zobel branch and of the cable
V_0   = V*L/(L + L_s);                         % at the edge the two inductances divide the voltage
L_par = L*L_s/(L + L_s);                       % both inductances feed C_p
Z0    = sqrt(L_par/C_p);                       % ring impedance
V_pk  = V_0*(1 + exp(-pi*Z0/(2*R_p)));         % peak without the Zobel branch
t_pk = log(tau/tau_s)/(1/tau_s - 1/tau);       % time of the Zobel current peak
I_pk = V*C_Z/(tau - tau_s)*(exp(-t_pk/tau) - exp(-t_pk/tau_s));
fprintf('Matching capacitor %.1f nF\n', C_Z*1e9);
fprintf('Without the Zobel branch: ringing at %.1f MHz, peak %.0f V\n', 1e-6/(2*pi*sqrt(L_par*C_p)), V_pk);
fprintf('Load current settles at %.1f A, time constant %.1f us\n', V/R_L, L/R_L*1e6);
fprintf('Zobel current peak %.2f A after %.0f ns\n', I_pk, t_pk*1e9);
fprintf('Heat in the Zobel resistor %.1f W, with the cable %.1f W\n', C_Z*V^2/T, C_Z*V^2/T*tau/(tau + tau_s));

%% Step 1: make a new, empty model
mdl = 'zobel_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: half-bridge, cable and load
FET = ['ee_lib/Semiconductors &' NL 'Converters/MOSFET' NL '(Ideal,' NL 'Switching)'];
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_bus'], ...
    'Orientation', 'down', 'Position', pos(60, 300, 40, 40), 'dc_voltage', '320');
add_block(FET, [mdl '/Q1'], 'Position', pos(330, 130, 40, 50), 'Rds', '0.05', 'Goff', '1e-9', ...
    'diode_Vf', '0.8', 'diode_Ron', '0.02', 'diode_Goff', '1e-9');
add_block(FET, [mdl '/Q2'], 'Position', pos(330, 430, 40, 50), 'Rds', '0.05', 'Goff', '1e-9', ...
    'diode_Vf', '0.8', 'diode_Ron', '0.02', 'diode_Goff', '1e-9');
add_block('ee_lib/Passive/Inductor', [mdl '/L_s'], 'Position', pos(450, 295, 50, 30), ...
    'l', '1e-6', 'r', '0', 'g', '1/3000');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_p'], ...
    'Orientation', 'down', 'Position', pos(680, 600, 20, 40), 'c', '10e-12');
add_block('ee_lib/Passive/Inductor', [mdl '/L_load'], ...
    'Orientation', 'down', 'Position', pos(975, 440, 30, 50), 'l', '25e-6', 'r', '0', 'g', '1e-9');
add_block('ee_lib/Passive/Resistor', [mdl '/R_L'], ...
    'Orientation', 'down', 'Position', pos(980, 550, 20, 40), 'R', '50');
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate'], 'PulseType', 'Time based', ...
    'Amplitude', '10', 'Period', '20e-6', 'PulseWidth', '50', 'Position', pos(110, 140, 30, 30));
add_block('simulink/Sources/Constant', [mdl '/Ten'], 'Value', '10', 'Position', pos(110, 430, 30, 30));
add_block('simulink/Math Operations/Add', [mdl '/Gate_low'], 'Inputs', '+-', 'Position', pos(190, 435, 20, 40));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_1'], 'Position', pos(260, 145, 20, 20));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_2'], 'Position', pos(260, 445, 20, 20));

wire('V_bus/LConn 1', 'Q1/RConn 1');         % the bus
wire('Q1/RConn 2',    'Q2/RConn 1');         % the switch node
wire('Q1/RConn 2',    'L_s/LConn 1');
wire('V_bus/RConn 1', 'Q2/RConn 2');         % the 0 V return
wire('Q2/RConn 2',    'C_p/RConn 1');
wire('L_load/RConn 1', 'R_L/LConn 1');
wire('C_p/RConn 1',   'R_L/RConn 1');
wire('Gate/1', 'S2PS_1/1');  wire('S2PS_1/RConn 1', 'Q1/LConn 1');
wire('Ten/1', 'Gate_low/1');  wire('Gate/1', 'Gate_low/2');      % Q2 is on when Q1 is off
wire('Gate_low/1', 'S2PS_2/1');  wire('S2PS_2/RConn 1', 'Q2/LConn 1');

%% Step 3: ground, solver, meters and the scopes
CUR = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], ...
    'Position', pos(140, 660, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(20, 660, 60, 30));
wire('V_bus/RConn 1', 'GND/LConn 1');
wire('V_bus/RConn 1', 'Solver/RConn 1');
add_block(CUR, [mdl '/I_T_meter'], 'Position', pos(560, 290, 40, 40));
wire('L_s/RConn 1', 'I_T_meter/LConn 1');                 % cable -> meter -> load node
wire('I_T_meter/RConn 2', 'C_p/LConn 1');
add_block(CUR, [mdl '/I_L_meter'], 'Orientation', 'down', 'Position', pos(970, 340, 40, 40));
wire('C_p/LConn 1', 'I_L_meter/LConn 1');                 % load node -> meter -> L_load
wire('I_L_meter/RConn 2', 'L_load/LConn 1');
add_block(['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'], [mdl '/V_meter'], ...
    'Position', pos(1110, 330, 40, 50));
wire('C_p/LConn 1', 'V_meter/LConn 1');  wire('C_p/RConn 1', 'V_meter/RConn 2');
sig = {'V', 'V_meter', 'V', 610, 'v';  'T', 'I_T_meter', 'A', 130, 'iT';  'L', 'I_L_meter', 'A', 390, 'iL'};
for k = 1:3
    add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_' sig{k,1}], 'Unit', sig{k,3}, ...
        'Position', pos(1280, sig{k,4}, 30, 20));
    add_block('simulink/Sinks/To Workspace', [mdl '/Log_' sig{k,1}], 'VariableName', sig{k,5}, ...
        'SaveFormat', 'Timeseries', 'Position', pos(1470, sig{k,4}-5, 60, 30));
end
wire('V_meter/RConn 1', 'PS_V/LConn 1');    wire('PS_V/1', 'Log_V/1');
wire('I_T_meter/RConn 1', 'PS_T/LConn 1');  wire('PS_T/1', 'Log_T/1');
wire('I_L_meter/RConn 1', 'PS_L/LConn 1');  wire('PS_L/1', 'Log_L/1');
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1640, 330, 40, 110));
wire('PS_V/1', 'Scope/1');

%% Step 4: solver settings and first run, without the Zobel branch
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '50e-6', 'MaxStep', '1e-9', 'RelTol', '1e-6');
out = sim(mdl);
hi  = @(ts, a, b) max(ts.Data(ts.Time >= a & ts.Time < b));        % highest value between two times
lo  = @(ts, a, b) min(ts.Data(ts.Time >= a & ts.Time < b));        % lowest value between two times
at  = @(ts, t0) ts.Data(find(ts.Time < t0 - 1e-12, 1, 'last'));    % last value before t0
z = out.v.Time > 20e-6 & out.v.Time < 20.3e-6;  tz = out.v.Time(z);  vz = out.v.Data(z);
ip = find(vz(2:end-1) > vz(1:end-2) & vz(2:end-1) >= vz(3:end)) + 1;
fprintf('Peak voltage %.0f V, ringing at %.1f MHz\n', hi(out.v, 20e-6, 30e-6), 1e-6/mean(diff(tz(ip(1:5)))));
fprintf('Load current: %.2f A after 0.5 us, %.2f A at the end\n', at(out.iL, 20.5e-6), at(out.iL, 30e-6));

%% Step 5: add the Zobel branch
add_block(CUR, [mdl '/I_Z_meter'], 'Orientation', 'down', 'Position', pos(820, 440, 40, 40));
add_block('ee_lib/Passive/Resistor', [mdl '/R_Z'], ...
    'Orientation', 'down', 'Position', pos(830, 505, 20, 40), 'R', '50');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_Z'], ...
    'Orientation', 'down', 'Position', pos(830, 580, 20, 40), 'c', '10e-9');
wire('C_p/LConn 1', 'I_Z_meter/LConn 1');                 % load node -> meter -> R_Z -> C_Z -> 0 V
wire('I_Z_meter/RConn 2', 'R_Z/LConn 1');
wire('R_Z/RConn 1', 'C_Z/LConn 1');
wire('C_Z/RConn 1', 'C_p/RConn 1');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_Z'], 'Unit', 'A', 'Position', pos(1280, 250, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_Z'], ...
    'VariableName', 'iZ', 'SaveFormat', 'Timeseries', 'Position', pos(1470, 245, 60, 30));
wire('I_Z_meter/RConn 1', 'PS_Z/LConn 1');  wire('PS_Z/1', 'Log_Z/1');
out = sim(mdl);
fprintf('With the Zobel branch: peak voltage %.1f V, peak Zobel current %.2f A\n', ...
    hi(out.v, 20e-6, 30e-6), hi(out.iZ, 20e-6, 30e-6));
fprintf('Total current from 0.2 us after the edge: highest %.2f A, lowest %.2f A\n', ...
    hi(out.iT, 20.2e-6, 30e-6), lo(out.iT, 20.2e-6, 30e-6));

%% Step 6: two currents that add up to a flat line, and the heat in R_Z
fprintf('0.5 us after the edge: load %.2f A, Zobel %.2f A, total %.2f A\n', ...
    at(out.iL, 20.5e-6), at(out.iZ, 20.5e-6), at(out.iT, 20.5e-6));
c  = out.iZ.Time >= 20e-6 & out.iZ.Time <= 40e-6;
H  = trapz(out.iZ.Time(c), out.iZ.Data(c).^2);            % what the heat meter reads, in A^2 s
P  = H*50/20e-6;
fprintf('Heat meter %.2f uA2s in one cycle, heat in R_Z %.1f W\n', H*1e6, P);
fprintf('Peak power in R_Z %.0f W\n', hi(out.iZ, 20e-6, 30e-6)^2*50);

%% Step 7: experiments - other values, then the impedance over frequency
R_values = [50 50 50 15];  C_values = [2 10 50 2];         % ohms and nF
rv = zeros(4, 4);
for k = 1:4
    set_param([mdl '/R_Z'], 'R', num2str(R_values(k)));
    set_param([mdl '/C_Z'], 'c', sprintf('%ge-9', C_values(k)));
    out = sim(mdl);
    c = out.iZ.Time >= 20e-6 & out.iZ.Time <= 40e-6;
    rv(k, :) = [hi(out.v, 20e-6, 30e-6), hi(out.iT, 20e-6, 30e-6), at(out.iT, 20.5e-6), ...
        trapz(out.iZ.Time(c), out.iZ.Data(c).^2)*R_values(k)/20e-6];
end
disp(array2table([R_values.', C_values.', round(rv(:, 1)), round(rv(:, 2:3), 2), round(rv(:, 4), 1)], ...
    'VariableNames', {'R_Z_Ohm', 'C_Z_nF', 'Peak_V', 'Peak_total_A', 'Total_after_500ns_A', 'Heat_W'}));
set_param([mdl '/C_Z'], 'c', '10e-9');
set_param([mdl '/Gate'], 'Period', '1');                   % Q1 stays on
f_values = [10e3 100e3 1e6 5e6];                           % test frequencies in Hz
Zr = zeros(4, 2);
for k = 1:4
    f = f_values(k);
    set_param([mdl '/V_bus'], 'dc_voltage', '0', 'ac_voltage', '0.5', 'ac_frequency', num2str(f));
    set_param(mdl, 'StopTime', num2str(3/f + 6e-6), 'MaxStep', num2str(1/f/400));
    R_test = {'1e9', '50'};                                % 1e9 ohms = as good as removed
    for j = 1:2
        set_param([mdl '/R_Z'], 'R', R_test{j});
        out = sim(mdl);  t1 = out.v.Time(end) - 1/f;       % the last cycle
        Zr(k, j) = hi(out.v, t1, 1)/hi(out.iT, t1, 1);
    end
end
disp(array2table([f_values.'/1e3, round(abs(50 + 1i*2*pi*f_values.'*25e-6)), round(Zr, 1)], ...
    'VariableNames', {'f_kHz', 'By_hand_R_and_L', 'Z_without_Zobel_Ohm', 'Z_with_Zobel_Ohm'}));
set_param([mdl '/V_bus'], 'dc_voltage', '320', 'ac_voltage', '0', 'ac_frequency', '60');
set_param([mdl '/Gate'], 'Period', '20e-6');
set_param(mdl, 'StopTime', '50e-6', 'MaxStep', '1e-9');

%% Step 8: the same circuit written as equations (four Integrator blocks)
%   v_L = 320*g - 0.05*i_s - v              g = 1 while Q1 is on
%   L_s  di_s/dt = v_L                      i_s = current in L_s
%   C_p  dv/dt   = i_s + v_L/3000 - i_L - i_Z
%   L    di_L/dt = v - 50*i_L
%   C_Z  dv_c/dt = i_Z = (v - v_c)/50
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';  I = 'simulink/Continuous/Integrator';
add_block('simulink/Sources/Pulse Generator', [mdl '/V_sw'], 'PulseType', 'Time based', ...
    'Amplitude', '320', 'Period', '20e-6', 'PulseWidth', '50', 'Position', pos(60, 800, 30, 30));
add_block(A, [mdl '/Sum_s'],    'Inputs', '+--', 'Position', pos(150, 790, 20, 70));
add_block(G, [mdl '/by_Ls'],    'Gain', '1/1e-6', 'Position', pos(230, 810, 60, 30));
add_block(I, [mdl '/i_s'],      'Position', pos(350, 810, 30, 30));
add_block(G, [mdl '/R_on_eq'],  'Gain', '0.05', 'Orientation', 'left', 'Position', pos(240, 890, 60, 30));
add_block(G, [mdl '/by_Rp'],    'Gain', '1/3000', 'Position', pos(350, 950, 60, 30));
add_block(A, [mdl '/Sum_p'],    'Inputs', '++--', 'Position', pos(490, 800, 20, 130));
add_block(G, [mdl '/by_Cp'],    'Gain', '1/10e-12', 'Position', pos(560, 850, 70, 30));
add_block(I, [mdl '/v_load'],   'Position', pos(690, 850, 30, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_eq'], 'VariableName', 'v_eq', ...
    'SaveFormat', 'Timeseries', 'Position', pos(1290, 850, 60, 30));
add_block(A, [mdl '/Sum_L'],    'Inputs', '+-', 'Position', pos(820, 940, 20, 50));
add_block(G, [mdl '/by_L'],     'Gain', '1/25e-6', 'Position', pos(890, 950, 70, 30));
add_block(I, [mdl '/i_L'],      'Position', pos(1020, 950, 30, 30));
add_block(G, [mdl '/R_L_eq'],   'Gain', '50', 'Orientation', 'left', 'Position', pos(900, 1020, 60, 30));
add_block(A, [mdl '/Sum_Z'],    'Inputs', '+-', 'Position', pos(820, 1100, 20, 50));
add_block(G, [mdl '/by_RZ'],    'Gain', '1/50', 'Position', pos(890, 1110, 60, 30));
add_block('simulink/Sources/Step', [mdl '/Zobel_ok'], 'Time', '1', 'Before', '1', 'After', '0', ...
    'Position', pos(905, 1180, 30, 30));
add_block('simulink/Math Operations/Product', [mdl '/i_Z'], 'Position', pos(1010, 1115, 30, 40));
add_block(G, [mdl '/by_CZ'],    'Gain', '1/10e-9', 'Position', pos(1110, 1120, 70, 30));
add_block(I, [mdl '/v_CZ'],     'Position', pos(1240, 1120, 30, 30));
conn = {'V_sw/1','Sum_s/1';  'i_s/1','R_on_eq/1';  'R_on_eq/1','Sum_s/2';  'v_load/1','Sum_s/3'; ...
        'Sum_s/1','by_Ls/1';  'by_Ls/1','i_s/1';  'Sum_s/1','by_Rp/1'; ...
        'i_s/1','Sum_p/1';  'by_Rp/1','Sum_p/2';  'i_L/1','Sum_p/3';  'i_Z/1','Sum_p/4'; ...
        'Sum_p/1','by_Cp/1';  'by_Cp/1','v_load/1';  'v_load/1','Log_eq/1'; ...
        'v_load/1','Sum_L/1';  'R_L_eq/1','Sum_L/2';  'Sum_L/1','by_L/1';  'by_L/1','i_L/1';  'i_L/1','R_L_eq/1'; ...
        'v_load/1','Sum_Z/1';  'v_CZ/1','Sum_Z/2';  'Sum_Z/1','by_RZ/1';  'by_RZ/1','i_Z/1';  'Zobel_ok/1','i_Z/2'; ...
        'i_Z/1','by_CZ/1';  'by_CZ/1','v_CZ/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
d = out.v_eq.Data - out.v.Data;
fprintf('Peak: Simscape %.1f V, equations %.1f V. Largest difference %.2f V\n', ...
    max(out.v.Data), max(out.v_eq.Data), max(abs(d)));
figure;  plot(out.v.Time*1e6, out.v.Data, out.v_eq.Time*1e6, out.v_eq.Data, '--');
xlabel('Time (\mus)');  ylabel('V_{load} (V)');  legend('Simscape', 'equations');  grid on;

%% Step 9: fault - the Zobel branch breaks open at 26 us
lh = get_param([mdl '/I_Z_meter'], 'LineHandles');
delete_line(lh.LConn(1));                        % cut the wire from the load node to the meter
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Orientation', 'down', 'Position', pos(820, 365, 40, 40), ...
    'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
wire('C_p/LConn 1', 'S_fault/LConn 2');
wire('S_fault/RConn 1', 'I_Z_meter/LConn 1');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '26e-6', ...
    'Before', '1', 'After', '0', 'Position', pos(690, 215, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], 'Position', pos(770, 220, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
set_param([mdl '/Zobel_ok'], 'Time', '26e-6');
out = sim(mdl);
fprintf('Edge at 20 us, healthy: peak voltage %.1f V, peak total current %.2f A\n', ...
    hi(out.v, 20e-6, 25e-6), hi(out.iT, 20e-6, 25e-6));
fprintf('Edge at 30 us, branch open: lowest voltage %.0f V\n', lo(out.v, 30e-6, 35e-6));
fprintf('Edge at 40 us, branch open: peak voltage %.0f V, peak Zobel current %.2f A\n', ...
    hi(out.v, 40e-6, 45e-6), hi(out.iZ, 40e-6, 45e-6));

%% Step 10: turn the branch into your own masked block; 4-channel Scope
names = {'S_fault', 'I_Z_meter', 'R_Z', 'C_Z'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'RC_Zobel');
zob = [mdl '/RC_Zobel'];
ports = {'fault', 'I_out', 'node', 'return'};    % names for Conn1..Conn4
for k = 1:4, set_param(sprintf('%s/Conn%d', zob, k), 'Name', ports{k}); end
set_param(zob, 'Position', pos(790, 420, 110, 130));         % tidy spot for the new block
lh = get_param(zob, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);        % redraw its wires neatly
m = Simulink.Mask.create(zob);                   % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'R_Z', 'Prompt', 'Zobel resistor [Ohm]', 'Value', '50');
m.addParameter('Type', 'edit', 'Name', 'C_Z_nF', 'Prompt', 'Zobel capacitor [nF]', 'Value', '10');
set_param([zob '/R_Z'], 'R', 'R_Z');             % inside the block, use the names
set_param([zob '/C_Z'], 'c', 'C_Z_nF*1e-9');
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('PS_L/1', 'Scope/2');  wire('PS_Z/1', 'Scope/3');  wire('PS_T/1', 'Scope/4');
titles = {'CH1 V_load [V]', 'CH2 I_load [A]', 'CH3 I_Zobel [A]', 'CH4 I_total [A]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves zobel_handson.slx in this folder
fprintf('With your block: healthy peak %.1f V, peak after the fault %.0f V\n', ...
    hi(out.v, 20e-6, 25e-6), hi(out.v, 40e-6, 45e-6));
