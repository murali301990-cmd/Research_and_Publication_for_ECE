%% Circuit 012 turn-on snubber (series inductor with a reset path): the tested steps behind the PDF guide
% The guide Circuit_012_Turn_On_Snubber_HandsOn_RevA.pdf builds this model with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V = 380;  I = 8.5;  f = 40e3;  t_off = 12.5e-6;    % bus, load current, switching frequency, off-time
t_v = 200e-9;                                      % time in which V_CE falls to zero at turn-on
L_s = 32e-6;  R_s = 10;                            % the snubber
V_br = 700;                                        % breakdown voltage of the IGBT
E_h = V*I*t_v/2;                                   % turn-on heat without a snubber
tau = L_s/R_s;
I_0 = (I + 0.8/R_s)*exp(-t_off/tau) - 0.8/R_s;     % current left in L_s; the 0.8 V of D_s helps to empty it
E_s = I_0*V*t_v/2 + V^2*t_v^2/(24*L_s);            % turn-on heat with the snubber
V_pk = V + 0.8 + 0.8 + I*R_s;                      % V_CE just after turn-off, with both diodes
P_R = L_s*I^2/2*f;                                 % heat in the reset path
fprintf('Without the snubber: %.0f uJ at each turn-on, %.1f W\n', E_h*1e6, E_h*f);
fprintf('Current slope %.1f A/us, rise time %.2f us\n', V/L_s/1e6, L_s*I/V*1e6);
fprintf('Time constant %.1f us, 3 time constants %.1f us, current left %.2f A\n', tau*1e6, 3*tau*1e6, I_0);
fprintf('Turn-on heat %.1f uJ, %.2f W. Peak V_CE %.1f V. Heat in the reset path %.1f W\n', E_s*1e6, E_s*f, V_pk, P_R);
L_n = V*t_v/(2*I);
fprintf('L_n = %.2f uH, best size %.2f uH, total heat then %.2f W\n', L_n*1e6, L_n*4/9*1e6, E_h*f*5/9);

%% Step 1: make a new, empty model
mdl = 'turnon_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: bus, load, freewheel diode and the IGBT with its falling voltage
DIODE = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
dset  = {'Vf', '0.8', 'Ron', '0.02', 'Goff', '1e-9'};     % the same settings for D_fw and D_s
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_bus'], ...
    'Orientation', 'down', 'Position', pos(60, 560, 40, 40), 'dc_voltage', '380');
add_block('ee_lib/Sources/Current Source', [mdl '/I_load'], ...
    'Orientation', 'up', 'Position', pos(190, 90, 40, 40), 'dc_current', '8.5');
add_block(DIODE, [mdl '/D_fw'], 'Orientation', 'up', 'Position', pos(330, 95, 20, 30), dset{:});
add_block('ee_lib/Sources/Pulse Voltage Source', [mdl '/V_fall'], ...
    'Orientation', 'down', 'Position', pos(480, 540, 40, 40), ...
    'V2', '378', 'TD', '4e-6', 'TR', '0.5e-6', 'PW', '0.5e-6', 'TF', '0.2e-6', 'PER', '25e-6');
add_block(['ee_lib/Semiconductors &' NL 'Converters/IGBT' NL '(Ideal,' NL 'Switching)'], ...
    [mdl '/Q1'], 'Position', pos(480, 635, 40, 50), 'Vf', '1.5', 'Ron', '0.02', 'Goff', '1e-9');
add_block(DIODE, [mdl '/D_br'], 'Orientation', 'down', 'Position', pos(660, 590, 20, 30), ...
    'Vf', '700', 'Ron', '0.02', 'Goff', '1e-9');
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate'], 'PulseType', 'Time based', ...
    'Amplitude', '15', 'Period', '25e-6', 'PulseWidth', '50', 'PhaseDelay', '5e-6', ...
    'Position', pos(290, 645, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_g'], 'Position', pos(390, 650, 20, 20));
wire('V_bus/LConn 1',  'I_load/RConn 1');        % the load current leaves the bus ...
wire('V_bus/LConn 1',  'D_fw/RConn 1');          % cathode of the freewheel diode
wire('I_load/LConn 1', 'D_fw/LConn 1');          % ... and comes back at the load node
wire('V_fall/RConn 1', 'Q1/RConn 1');            % the falling voltage sits on top of the ideal IGBT
wire('V_fall/LConn 1', 'D_br/LConn 1');          % breakdown path beside both
wire('V_bus/RConn 1',  'Q1/RConn 2');            % the 0 V return
wire('Q1/RConn 2',     'D_br/RConn 1');
wire('Gate/1', 'S2PS_g/1');
wire('S2PS_g/RConn 1', 'Q1/LConn 1');

%% Step 3: ground, solver, meters and the scopes
CUR = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
VM  = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
P2S = 'nesl_utility/PS-Simulink Converter';  LOG = 'simulink/Sinks/To Workspace';
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], ...
    'Position', pos(170, 790, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(20, 790, 60, 30));
wire('V_bus/RConn 1', 'GND/LConn 1');
wire('V_bus/RConn 1', 'Solver/RConn 1');
add_block(CUR, [mdl '/I_C_meter'], 'Orientation', 'down', 'Position', pos(480, 440, 40, 40));
wire('D_fw/LConn 1',      'I_C_meter/LConn 1');  % load node -> meter -> collector
wire('I_C_meter/RConn 2', 'V_fall/LConn 1');
add_block(VM, [mdl '/V_CE_meter'], 'Position', pos(860, 580, 40, 50));
wire('D_br/LConn 1', 'V_CE_meter/LConn 1');  wire('D_br/RConn 1', 'V_CE_meter/RConn 2');
add_block(P2S, [mdl '/PS_V'], 'Unit', 'V', 'Position', pos(1080, 590, 30, 20));
add_block(P2S, [mdl '/PS_I'], 'Unit', 'A', 'Position', pos(1080, 450, 30, 20));
add_block(LOG, [mdl '/Log_V'], 'VariableName', 'vce', 'SaveFormat', 'Timeseries', 'Position', pos(1270, 585, 60, 30));
add_block(LOG, [mdl '/Log_I'], 'VariableName', 'ic', 'SaveFormat', 'Timeseries', 'Position', pos(1270, 445, 60, 30));
wire('V_CE_meter/RConn 1', 'PS_V/LConn 1');  wire('PS_V/1', 'Log_V/1');
wire('I_C_meter/RConn 1',  'PS_I/LConn 1');  wire('PS_I/1', 'Log_I/1');
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1450, 330, 40, 110));
wire('PS_V/1', 'Scope/1');

%% Step 4: solver settings and first run, without the snubber
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '55e-6', 'MaxStep', '5e-9', 'RelTol', '1e-6');
out = sim(mdl);
hi   = @(ts, a, b) max(ts.Data(ts.Time >= a & ts.Time < b));        % highest value between two times
at   = @(ts, t0) ts.Data(find(ts.Time < t0 - 1e-12, 1, 'last'));    % last value before t0
area = @(t, y, a, b) trapz(t(t >= a & t <= b), y(t >= a & t <= b)); % what an Integrator adds up from a to b
E_Q  = @(o, a, b) area(o.vce.Time, o.vce.Data.*o.ic.Data, a, b);    % heat in the IGBT, in J
fprintf('V_CE while off %.1f V, while on %.2f V\n', at(out.vce, 29e-6), at(out.vce, 40e-6));
fprintf('50 ns after the gate goes on: V_CE %.0f V, I_C %.1f A\n', at(out.vce, 30.05e-6), at(out.ic, 30.05e-6));
E_hard = E_Q(out, 30e-6, 30.2e-6);
fprintf('Turn-on heat %.0f uJ, times 40 kHz: %.1f W\n', E_hard*1e6, E_hard*40e3);

%% Step 5: add the snubber
lh = get_param([mdl '/I_C_meter'], 'LineHandles');
delete_line(lh.LConn(1));                        % cut the wire from the load node to the meter
add_block('ee_lib/Passive/Inductor', [mdl '/L_s'], 'Orientation', 'down', ...
    'Position', pos(490, 270, 20, 40), 'l', '32e-6', 'g', '1e-5');         % g: core loss, 100 kOhm
add_block(DIODE, [mdl '/D_s'], 'Orientation', 'up', 'Position', pos(660, 190, 20, 30), dset{:});
add_block('ee_lib/Passive/Resistor', [mdl '/R_s'], ...
    'Orientation', 'up', 'Position', pos(660, 300, 20, 40), 'R', '10');
add_block(CUR, [mdl '/I_S_meter'], 'Orientation', 'up', 'Position', pos(650, 365, 40, 40));
add_block(VM, [mdl '/V_Ls_meter'], 'Position', pos(860, 265, 40, 50));
wire('D_fw/LConn 1',      'L_s/LConn 1');        % load node -> L_s -> meter -> collector
wire('L_s/RConn 1',       'I_C_meter/LConn 1');
wire('L_s/RConn 1',       'I_S_meter/LConn 1');  % reset path: below L_s -> meter -> R_s -> D_s -> above L_s
wire('I_S_meter/RConn 2', 'R_s/LConn 1');
wire('R_s/RConn 1',       'D_s/LConn 1');
wire('D_s/RConn 1',       'L_s/LConn 1');
wire('L_s/LConn 1',       'V_Ls_meter/LConn 1');  wire('L_s/RConn 1', 'V_Ls_meter/RConn 2');
add_block(P2S, [mdl '/PS_L'], 'Unit', 'V', 'Position', pos(1080, 275, 30, 20));
add_block(P2S, [mdl '/PS_S'], 'Unit', 'A', 'Position', pos(1080, 365, 30, 20));
add_block(LOG, [mdl '/Log_L'], 'VariableName', 'vls', 'SaveFormat', 'Timeseries', 'Position', pos(1270, 270, 60, 30));
add_block(LOG, [mdl '/Log_S'], 'VariableName', 'is', 'SaveFormat', 'Timeseries', 'Position', pos(1270, 360, 60, 30));
wire('V_Ls_meter/RConn 1', 'PS_L/LConn 1');  wire('PS_L/1', 'Log_L/1');
wire('I_S_meter/RConn 1',  'PS_S/LConn 1');  wire('PS_S/1', 'Log_S/1');
out = sim(mdl);
slope = @(ts, a, b) (at(ts, b) - at(ts, a))/(b - a)/1e6;             % per microsecond
fprintf('50 ns after the gate goes on: V_CE %.0f V, I_C %.2f A\n', at(out.vce, 30.05e-6), at(out.ic, 30.05e-6));
fprintf('I_C 0.3 us after %.2f A, 0.6 us after %.2f A, slope %.1f A/us\n', ...
    at(out.ic, 30.3e-6), at(out.ic, 30.6e-6), slope(out.ic, 30.3e-6, 30.6e-6));
fprintf('Peak V_CE at turn-off %.1f V, V_Ls between %.0f V and %.0f V\n', ...
    hi(out.vce, 17.5e-6, 18e-6), min(out.vls.Data), max(out.vls.Data));

%% Step 6: where the heat goes
E_R = @(o, R, a, b) area(o.is.Time, o.is.Data.^2*R, a, b);           % heat in R_s, in J
fprintf('Reset current just before turn-on %.2f A\n', at(out.is, 30e-6));
E1 = E_Q(out, 30e-6, 30.2e-6);  E2 = E_R(out, 10, 5e-6, 30e-6);
fprintf('Turn-on heat in the IGBT %.1f uJ, times 40 kHz: %.2f W\n', E1*1e6, E1*40e3);
fprintf('Meter for R_s %.4g A2s, heat in R_s %.2f mJ in one cycle, times 40 kHz: %.1f W\n', E2/10, E2*1e3, E2*40e3);

%% Step 7: experiments - the size of L_s, then of R_s, then a core that saturates
L_values = [32 4.7 2];                                    % uH
rl = zeros(3, 4);
for k = 1:3
    set_param([mdl '/L_s'], 'l', sprintf('%ge-6', L_values(k)));
    out = sim(mdl);
    rl(k, :) = [40e3*E_Q(out, 30e-6, 30.2e-6), 40e3*E_R(out, 10, 5e-6, 30e-6), 0, 380/L_values(k)];
end
rl(:, 3) = rl(:, 1) + rl(:, 2);
disp(array2table([L_values.', round(rl(:, [4 1 2 3]), 1)], 'VariableNames', {'L_s_uH', 'Slope_A_us', 'IGBT_W', 'R_s_W', 'Sum_W'}));
set_param([mdl '/L_s'], 'l', '32e-6', 'g', '1e-5');         % g: core loss, 100 kOhm
R_values = [5 10 24];                                     % ohms
rr = zeros(3, 4);
for k = 1:3
    set_param([mdl '/R_s'], 'R', num2str(R_values(k)));
    out = sim(mdl);
    rr(k, :) = [hi(out.vce, 17.5e-6, 18e-6), at(out.is, 30e-6), 40e3*E_Q(out, 30e-6, 30.2e-6), 40e3*E_R(out, R_values(k), 5e-6, 30e-6)];
end
disp(array2table([R_values.', round(rr(:, 1)), round(rr(:, 2:3), 2), round(rr(:, 4), 1)], ...
    'VariableNames', {'R_s_Ohm', 'Peak_V_CE_V', 'Current_left_A', 'IGBT_W', 'R_s_W'}));
set_param([mdl '/R_s'], 'R', '10');
% a core that saturates: 100 uH up to 1 A (100 uWb), 1 uH above
lh = get_param([mdl '/L_s'], 'LineHandles');  place = get_param([mdl '/L_s'], 'Position');
delete_line(lh.LConn(1));  delete_line(lh.RConn(1));  delete_block([mdl '/L_s']);
add_block('ee_lib/Passive/Nonlinear Inductor', [mdl '/L_sat'], 'Orientation', 'down', 'Position', place, ...
    'Nw', '1', 'L', '100e-6', 'L_sat', '1e-6', 'magnetic_flux_sat', '100e-6', 'G_parasitic', '1e-5');
around = {'D_fw/LConn 1','L_sat/LConn 1'; 'D_s/RConn 1','L_sat/LConn 1'; 'V_Ls_meter/LConn 1','L_sat/LConn 1'; ...
    'I_C_meter/LConn 1','L_sat/RConn 1'; 'I_S_meter/LConn 1','L_sat/RConn 1'; 'V_Ls_meter/RConn 2','L_sat/RConn 1'};
for k = 1:6, try, wire(around{k,1}, around{k,2}); catch, end, end      % some of these wires are still in place
out = sim(mdl);
E1 = E_Q(out, 30e-6, 30.2e-6);  E2 = E_R(out, 10, 5e-6, 30e-6);
fprintf('Saturating core: I_C 0.2 us after %.2f A, 0.3 us after %.1f A, 0.4 us after %.1f A\n', ...
    at(out.ic, 30.2e-6), at(out.ic, 30.3e-6), at(out.ic, 30.4e-6));
fprintf('Peak V_CE %.0f V, heat in the IGBT %.2f W, heat in R_s %.1f W, sum %.1f W\n', ...
    hi(out.vce, 17.5e-6, 18e-6), E1*40e3, E2*40e3, (E1 + E2)*40e3);
out_sat = out;
lh = get_param([mdl '/L_sat'], 'LineHandles');            % back to the plain inductor
delete_line(lh.LConn(1));  delete_line(lh.RConn(1));  delete_block([mdl '/L_sat']);
add_block('ee_lib/Passive/Inductor', [mdl '/L_s'], 'Orientation', 'down', 'Position', place, 'l', '32e-6', 'g', '1e-5');
for k = 1:6, try, wire(around{k,1}, strrep(around{k,2}, 'L_sat', 'L_s')); catch, end, end

%% Step 8: the same circuit written as equations (one Integrator block)
%   v_on  = v_fall_eq + 1.67                          while the gate is on
%   v_off = min(380.97 + 10.02*i + drop_Ds, 700)      while it is off: the current i of L_s flows through R_s and D_s
%   drop_Ds = min(0.8, 1e5*i)                        0.8 V, and nothing when there is no current
%   L_s di/dt = 380.97 - v_CE                      i stays between 0 and 8.5 A, because D_fw stops conducting there
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';  M = 'simulink/Math Operations/MinMax';
K = 'simulink/Sources/Constant';
add_block(['simulink/Sources/Repeating' NL 'Sequence'], [mdl '/v_fall_eq'], 'rep_seq_t', '[0 4 4.5 5 5.2 25]*1e-6', ...
    'rep_seq_y', '[0 0 378 378 0 0]', 'Position', pos(60, 960, 40, 30));
add_block(K, [mdl '/V_Q1'],      'Value', '1.67', 'Position', pos(60, 1020, 40, 30));
add_block(A, [mdl '/v_on'],      'Inputs', '++', 'Position', pos(180, 970, 20, 70));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_eq'], 'PulseType', 'Time based', ...
    'Amplitude', '1', 'Period', '25e-6', 'PulseWidth', '50', 'PhaseDelay', '5e-6', 'Position', pos(700, 1040, 30, 30));
add_block('simulink/Sources/Step', [mdl '/V_Ds'], 'Time', '1', 'Before', '0.8', 'After', '1e6', ...
    'Position', pos(200, 1150, 30, 30));                           % stays 0.8; Step 9 moves the time
add_block(G, [mdl '/x_1e5'],     'Gain', '1e5', 'Position', pos(190, 1210, 50, 30));
add_block(M, [mdl '/drop_Ds'],      'Function', 'min', 'Inputs', '2', 'Position', pos(320, 1160, 30, 70));
add_block(K, [mdl '/V_node'],    'Value', '380.97', 'Position', pos(310, 1100, 50, 30));
add_block(G, [mdl '/x_Rs'],      'Gain', '10.02', 'Position', pos(310, 1270, 50, 30));
add_block(A, [mdl '/v_free'],    'Inputs', '+++', 'Position', pos(450, 1140, 20, 110));
add_block(K, [mdl '/V_br'],      'Value', '700', 'Position', pos(450, 1290, 40, 30));
add_block(M, [mdl '/v_off'],     'Function', 'min', 'Inputs', '2', 'Position', pos(570, 1160, 30, 70));
add_block('simulink/Signal Routing/Switch', [mdl '/v_CE'], 'Position', pos(800, 1015, 40, 80));
add_block(A, [mdl '/v_L'],       'Inputs', '+-', 'Position', pos(910, 1100, 20, 60));
add_block(G, [mdl '/by_Ls'],     'Gain', '1/32e-6', 'Position', pos(990, 1115, 70, 30));
add_block('simulink/Continuous/Integrator', [mdl '/i_L'], 'InitialCondition', '0', 'LimitOutput', 'on', ...
    'UpperSaturationLimit', '8.5', 'LowerSaturationLimit', '0', 'Position', pos(1120, 1115, 30, 30));
add_block(LOG, [mdl '/Log_eq'],  'VariableName', 'vce_eq', 'SaveFormat', 'Timeseries', 'Position', pos(1270, 1040, 60, 30));
conn = {'v_fall_eq/1','v_on/1';  'V_Q1/1','v_on/2';  'v_on/1','v_CE/1';  'Gate_eq/1','v_CE/2';  'v_off/1','v_CE/3'; ...
        'V_Ds/1','drop_Ds/1';  'i_L/1','x_1e5/1';  'x_1e5/1','drop_Ds/2';  'i_L/1','x_Rs/1'; ...
        'V_node/1','v_free/1';  'drop_Ds/1','v_free/2';  'x_Rs/1','v_free/3';  'v_free/1','v_off/1';  'V_br/1','v_off/2'; ...
        'V_node/1','v_L/1';  'v_CE/1','v_L/2';  'v_L/1','by_Ls/1';  'by_Ls/1','i_L/1';  'v_CE/1','Log_eq/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
d = out.vce_eq.Data - out.vce.Data;
rms_V = sqrt(trapz(out.vce.Time, d.^2)/out.vce.Time(end));
fprintf('V_CE 2 us after turn-off: Simscape %.1f V, equations %.1f V\n', at(out.vce, 19.5e-6), at(out.vce_eq, 19.5e-6));
fprintf('Peak: Simscape %.1f V, equations %.1f V. RMS difference %.2f V\n', max(out.vce.Data), max(out.vce_eq.Data), rms_V);
figure;  plot(out.vce.Time*1e6, out.vce.Data, out.vce_eq.Time*1e6, out.vce_eq.Data, '--');
xlabel('Time (\mus)');  ylabel('V_{CE} (V)');  legend('Simscape', 'equations');  grid on;

%% Step 9: fault - D_s breaks open at 35 us
lh = get_param([mdl '/D_s'], 'LineHandles');
delete_line(lh.LConn(1));                        % cut the wire between R_s and D_s
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Orientation', 'up', 'Position', pos(650, 240, 40, 40), ...
    'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
wire('R_s/RConn 1',     'S_fault/LConn 2');
wire('S_fault/RConn 1', 'D_s/LConn 1');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '35e-6', ...
    'Before', '1', 'After', '0', 'Position', pos(560, 40, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], 'Position', pos(640, 45, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
set_param([mdl '/V_Ds'], 'Time', '35e-6');       % the same fault for the equations
out = sim(mdl);
for t0 = [17.5e-6 42.5e-6]
    e = E_Q(out, t0, t0 + 1.5e-6);
    fprintf('Turn-off at %.1f us: peak V_CE %.0f V, heat in the IGBT %.2f mJ, times 40 kHz: %.0f W\n', ...
        t0*1e6, hi(out.vce, t0, t0 + 1e-6), abs(e)*1e3, abs(e)*40e3);
end
fprintf('With the fault, I_C is %.1f A after 0.4 us and %.1f A after 1 us\n', at(out.ic, 42.9e-6), at(out.ic, 43.5e-6));
d = out.vce_eq.Data - out.vce.Data;
fprintf('RMS difference between the models %.2f V\n', sqrt(trapz(out.vce.Time, d.^2)/out.vce.Time(end)));

%% Step 10: turn the snubber into your own masked block; 4-channel Scope
names = {'S_fault', 'D_s', 'R_s', 'I_S_meter', 'L_s', 'V_Ls_meter'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'TurnOn_Snubber');
snub = [mdl '/TurnOn_Snubber'];
ports = {'fault', 'load', 'V_out', 'I_out', 'collector'};    % names for Conn1..Conn5
for k = 1:5, set_param(sprintf('%s/Conn%d', snub, k), 'Name', ports{k}); end
set_param(snub, 'Position', pos(620, 240, 150, 150));        % tidy spot for the new block
lh = get_param(snub, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);        % redraw its wires neatly
m = Simulink.Mask.create(snub);                  % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'L_s_uH', 'Prompt', 'Snubber inductor [uH]', 'Value', '32');
m.addParameter('Type', 'edit', 'Name', 'R_s', 'Prompt', 'Reset resistor [Ohm]', 'Value', '10');
set_param([snub '/L_s'], 'l', 'L_s_uH*1e-6');    % inside the block, use the names
set_param([snub '/R_s'], 'R', 'R_s');
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('PS_I/1', 'Scope/2');  wire('PS_L/1', 'Scope/3');  wire('PS_S/1', 'Scope/4');
titles = {'CH1 V_CE [V]', 'CH2 I_C [A]', 'CH3 V_Ls [V]', 'CH4 I_Ds [A]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves turnon_handson.slx in this folder
fprintf('With your block: peak V_CE healthy %.0f V, with the fault %.0f V\n', ...
    hi(out.vce, 17.5e-6, 18.5e-6), hi(out.vce, 42.5e-6, 43.5e-6));
