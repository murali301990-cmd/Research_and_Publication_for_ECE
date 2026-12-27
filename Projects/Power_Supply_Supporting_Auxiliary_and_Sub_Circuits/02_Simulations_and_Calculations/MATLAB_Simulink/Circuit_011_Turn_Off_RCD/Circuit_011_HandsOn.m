%% Circuit 011 turn-off snubber (polarized RCD): the tested steps behind the PDF guide
% The guide Circuit_011_Turn_Off_RCD_HandsOn_RevA.pdf builds this model with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V = 400;  I = 10;  f = 25e3;  t_on = 20e-6;    % bus, load current, switching frequency, on-time
t_f = 200e-9;                                  % time in which the IGBT current falls to zero
C_s = 56e-9;  R_s = 105;                       % the snubber
V_c = 1.5 + 0.02*I;                            % IGBT voltage while it is on
tau = R_s*C_s;
V_0 = V_c + (V - V_c)*exp(-t_on/tau) + 0.8;    % C_s is not quite empty; the diode adds 0.8 V
E_h = V*I*t_f/2;                               % turn-off heat without a snubber
E_s = V_0*I*t_f/2 + I^2*t_f^2/(24*C_s);        % turn-off heat with the snubber
P_R = C_s*V^2/2*f;                             % heat in R_s
fprintf('Without the snubber: %.0f uJ at each turn-off, %.1f W\n', E_h*1e6, E_h*f);
fprintf('Voltage slope with the snubber %.0f V/us, time constant %.2f us, 3 time constants %.1f us\n', I/C_s/1e6, tau*1e6, 3*tau*1e6);
fprintf('V_CE starts at %.1f V, turn-off heat %.1f uJ, %.2f W\n', V_0, E_s*1e6, E_s*f);
fprintf('Discharge current %.2f A, highest IGBT current %.1f A, heat in R_s %.0f W\n', (V - V_c)/R_s, I + (V - V_c)/R_s, P_R);
C_n = I*t_f/(2*V);
fprintf('C_n = %.2f nF, best size %.2f nF, total heat then %.2f W\n', C_n*1e9, C_n*4/9*1e9, E_h*f*5/9);

%% Step 1: make a new, empty model
mdl = 'rcd_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: bus, load, freewheel diode and the IGBT with its falling current
DIODE = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
dset  = {'Vf', '0.8', 'Ron', '0.02', 'Goff', '1e-9'};     % the same settings for both diodes
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_bus'], ...
    'Orientation', 'down', 'Position', pos(60, 460, 40, 40), 'dc_voltage', '400');
add_block('ee_lib/Sources/Current Source', [mdl '/I_load'], ...
    'Orientation', 'up', 'Position', pos(190, 90, 40, 40), 'dc_current', '10');
add_block(DIODE, [mdl '/D_fw'], 'Orientation', 'up', 'Position', pos(330, 95, 20, 30), dset{:});
add_block(['ee_lib/Semiconductors &' NL 'Converters/IGBT' NL '(Ideal,' NL 'Switching)'], ...
    [mdl '/Q1'], 'Position', pos(480, 475, 40, 50), 'Vf', '1.5', 'Ron', '0.02', 'Goff', '1e-9');
add_block('ee_lib/Sources/Pulse Current Source', [mdl '/I_tail'], ...
    'Orientation', 'down', 'Position', pos(600, 480, 40, 40), ...
    'I2', '10', 'TD', '24.8e-6', 'TR', '0.1e-6', 'PW', '0.1e-6', 'TF', '0.2e-6', 'PER', '40e-6');
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate'], 'PulseType', 'Time based', ...
    'Amplitude', '15', 'Period', '40e-6', 'PulseWidth', '50', 'PhaseDelay', '5e-6', ...
    'Position', pos(310, 485, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_g'], 'Position', pos(400, 490, 20, 20));
wire('V_bus/LConn 1',  'I_load/RConn 1');        % the load current leaves the bus ...
wire('V_bus/LConn 1',  'D_fw/RConn 1');          % cathode of the freewheel diode
wire('I_load/LConn 1', 'D_fw/LConn 1');          % ... and comes back at the load node
wire('Q1/RConn 1',     'I_tail/LConn 1');        % the falling current runs beside the ideal IGBT
wire('V_bus/RConn 1',  'Q1/RConn 2');            % the 0 V return
wire('Q1/RConn 2',     'I_tail/RConn 1');
wire('Gate/1', 'S2PS_g/1');
wire('S2PS_g/RConn 1', 'Q1/LConn 1');

%% Step 3: ground, solver, meters and the scopes
CUR = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
VM  = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
P2S = 'nesl_utility/PS-Simulink Converter';  LOG = 'simulink/Sinks/To Workspace';
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], ...
    'Position', pos(170, 630, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(20, 630, 60, 30));
wire('V_bus/RConn 1', 'GND/LConn 1');
wire('V_bus/RConn 1', 'Solver/RConn 1');
add_block(CUR, [mdl '/I_C_meter'], 'Orientation', 'down', 'Position', pos(480, 175, 40, 40));
wire('D_fw/LConn 1',      'I_C_meter/LConn 1');  % load node -> meter -> collector
wire('I_C_meter/RConn 2', 'Q1/RConn 1');
add_block(VM, [mdl '/V_CE_meter'], 'Position', pos(1180, 290, 40, 50));
wire('D_fw/LConn 1', 'V_CE_meter/LConn 1');  wire('I_tail/RConn 1', 'V_CE_meter/RConn 2');
add_block(P2S, [mdl '/PS_V'], 'Unit', 'V', 'Position', pos(1350, 340, 30, 20));
add_block(P2S, [mdl '/PS_I'], 'Unit', 'A', 'Position', pos(1350, 120, 30, 20));
add_block(LOG, [mdl '/Log_V'], 'VariableName', 'vce', 'SaveFormat', 'Timeseries', 'Position', pos(1540, 335, 60, 30));
add_block(LOG, [mdl '/Log_I'], 'VariableName', 'ic', 'SaveFormat', 'Timeseries', 'Position', pos(1540, 115, 60, 30));
wire('V_CE_meter/RConn 1', 'PS_V/LConn 1');  wire('PS_V/1', 'Log_V/1');
wire('I_C_meter/RConn 1',  'PS_I/LConn 1');  wire('PS_I/1', 'Log_I/1');
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1700, 190, 40, 110));
wire('PS_V/1', 'Scope/1');

%% Step 4: solver settings and first run, without the snubber
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '85e-6', 'MaxStep', '5e-9', 'RelTol', '1e-6');
out = sim(mdl);
hi   = @(ts, a, b) max(ts.Data(ts.Time >= a & ts.Time < b));        % highest value between two times
at   = @(ts, t0) ts.Data(find(ts.Time < t0 - 1e-12, 1, 'last'));    % last value before t0
area = @(t, y, a, b) trapz(t(t >= a & t <= b), y(t >= a & t <= b)); % what an Integrator adds up from a to b
E_Q  = @(o, a, b) area(o.vce.Time, o.vce.Data.*o.ic.Data, a, b);    % heat in the IGBT, in J
fprintf('V_CE while on %.2f V, peak V_CE %.1f V\n', at(out.vce, 24e-6), hi(out.vce, 25e-6, 45e-6));
fprintf('50 ns after the gate goes off: V_CE %.0f V, I_C %.1f A\n', at(out.vce, 25.05e-6), at(out.ic, 25.05e-6));
E_hard = E_Q(out, 25e-6, 25.5e-6);
fprintf('Turn-off heat %.0f uJ, times 25 kHz: %.1f W\n', E_hard*1e6, E_hard*25e3);

%% Step 5: add the snubber
add_block(DIODE, [mdl '/D_s'], 'Orientation', 'down', 'Position', pos(760, 260, 20, 30), dset{:});
add_block('ee_lib/Passive/Resistor', [mdl '/R_s'], ...
    'Orientation', 'down', 'Position', pos(860, 250, 20, 40), 'R', '105');
add_block(CUR, [mdl '/I_S_meter'], 'Orientation', 'down', 'Position', pos(750, 390, 40, 40));
add_block('ee_lib/Passive/Capacitor', [mdl '/C_s'], 'Orientation', 'down', ...
    'Position', pos(760, 480, 20, 40), 'c', '56e-9', ...
    'vc_specify', 'on', 'vc_priority', 'High', 'vc', '400');         % as it is before every turn-on
add_block(VM, [mdl '/V_Cs_meter'], 'Position', pos(980, 470, 40, 50));
wire('D_fw/LConn 1',      'D_s/LConn 1');        % load node -> D_s and R_s side by side
wire('D_s/LConn 1',       'R_s/LConn 1');
wire('D_s/RConn 1',       'I_S_meter/LConn 1');  % -> meter -> C_s -> 0 V
wire('R_s/RConn 1',       'I_S_meter/LConn 1');
wire('I_S_meter/RConn 2', 'C_s/LConn 1');
wire('C_s/RConn 1',       'I_tail/RConn 1');
wire('C_s/LConn 1',       'V_Cs_meter/LConn 1');  wire('C_s/RConn 1', 'V_Cs_meter/RConn 2');
add_block(P2S, [mdl '/PS_S'], 'Unit', 'A', 'Position', pos(1350, 450, 30, 20));
add_block(P2S, [mdl '/PS_C'], 'Unit', 'V', 'Position', pos(1350, 540, 30, 20));
add_block(LOG, [mdl '/Log_S'], 'VariableName', 'is', 'SaveFormat', 'Timeseries', 'Position', pos(1540, 445, 60, 30));
add_block(LOG, [mdl '/Log_C'], 'VariableName', 'vcs', 'SaveFormat', 'Timeseries', 'Position', pos(1540, 535, 60, 30));
wire('I_S_meter/RConn 1',  'PS_S/LConn 1');  wire('PS_S/1', 'Log_S/1');
wire('V_Cs_meter/RConn 1', 'PS_C/LConn 1');  wire('PS_C/1', 'Log_C/1');
out = sim(mdl);
slope = @(ts, a, b) (at(ts, b) - at(ts, a))/(b - a)/1e6;             % in V/us
fprintf('50 ns after the gate goes off: V_CE %.1f V, I_C %.1f A\n', at(out.vce, 25.05e-6), at(out.ic, 25.05e-6));
fprintf('V_CE 1 us after %.0f V, 2 us after %.0f V, slope %.0f V/us\n', ...
    at(out.vce, 26e-6), at(out.vce, 27e-6), slope(out.vce, 26e-6, 27e-6));
fprintf('Highest I_C at turn-on %.1f A, lowest I_Cs %.1f A, peak V_CE %.1f V\n', ...
    hi(out.ic, 45e-6, 46e-6), min(out.is.Data), hi(out.vce, 25e-6, 45e-6));

%% Step 6: where the heat goes
E_R = @(o, R, a, b) area(o.vce.Time, (o.vce.Data - o.vcs.Data).^2/R, a, b);       % heat in R_s, in J
fprintf('V_Cs just before turn-off %.1f V, V_CE just after it %.1f V\n', at(out.vcs, 25e-6), at(out.vce, 25.002e-6));
E1 = E_Q(out, 25e-6, 25.5e-6);  E2 = E_R(out, 105, 5e-6, 45e-6);
fprintf('Turn-off heat in the IGBT %.1f uJ, times 25 kHz: %.2f W\n', E1*1e6, E1*25e3);
fprintf('Meter for R_s %.3f V2s, heat in R_s %.2f mJ in one cycle, times 25 kHz: %.0f W\n', E2*105, E2*1e3, E2*25e3);

%% Step 7: experiments - the size of C_s, then of R_s
C_values = [56 4.7 2.5 1.1];                              % nF
rc = zeros(4, 3);
for k = 1:4
    set_param([mdl '/C_s'], 'c', sprintf('%ge-9', C_values(k)));
    out = sim(mdl);
    rc(k, :) = 25e3*[E_Q(out, 25e-6, 25.5e-6), E_R(out, 105, 5e-6, 45e-6), 0];
end
rc(:, 3) = rc(:, 1) + rc(:, 2);
disp(array2table([C_values.', round(rc, 1)], 'VariableNames', {'C_s_nF', 'IGBT_W', 'R_s_W', 'Sum_W'}));
set_param([mdl '/C_s'], 'c', '56e-9');
R_values = [20 105 250];                                  % ohms
rr = zeros(3, 4);
for k = 1:3
    set_param([mdl '/R_s'], 'R', num2str(R_values(k)));
    out = sim(mdl);
    rr(k, :) = [hi(out.ic, 45e-6, 46e-6), at(out.vcs, 65e-6), 25e3*E_Q(out, 65e-6, 65.5e-6), 25e3*E_R(out, R_values(k), 5e-6, 45e-6)];
end
disp(array2table([R_values.', round(rr(:, 1:3), 1), round(rr(:, 4))], ...
    'VariableNames', {'R_s_Ohm', 'Peak_I_C_A', 'V_Cs_left_V', 'IGBT_W', 'R_s_W'}));
set_param([mdl '/R_s'], 'R', '105');

%% Step 8: the same circuit written as equations (one Integrator block)
%   i     = 10 - i_tail                       current that is looking for a new path at turn-off
%   drop  = min(105*i, 0.8 + 0.02*i)          i takes R_s or D_s, whichever needs less voltage
%   v_off = min(v_C + drop, 400.8 + 0.02*i)   the freewheel diode stops the rise
%   v_CE  = 1.7 while the gate is on, else v_off
%   C_s dv_C/dt = i_s = (v_CE - v_C)/105 + (v_CE - v_C - 0.8)/0.02, second part never below 0
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';  M = 'simulink/Math Operations/MinMax';
K = 'simulink/Sources/Constant';
add_block(K, [mdl '/I_load_eq'], 'Value', '10', 'Position', pos(40, 800, 40, 30));
add_block(['simulink/Sources/Repeating' NL 'Sequence'], [mdl '/i_tail'], 'rep_seq_t', '[0 24.8 24.9 25 25.2 40]*1e-6', ...
    'rep_seq_y', '[0 0 10 10 0 0]', 'Position', pos(40, 870, 40, 30));
add_block(A, [mdl '/i_free'],    'Inputs', '+-', 'Position', pos(150, 805, 20, 100));
add_block(G, [mdl '/x_Rs'],      'Gain', '105', 'Position', pos(240, 780, 50, 30));
add_block(G, [mdl '/x_Rd'],      'Gain', '0.02', 'Position', pos(240, 860, 50, 30));
add_block('simulink/Sources/Step', [mdl '/V_Ds'], 'Time', '1', 'Before', '0.8', 'After', '1e6', ...
    'Position', pos(240, 940, 30, 30));                            % stays 0.8; Step 9 moves the time
add_block(A, [mdl '/Sum_Ds'],    'Inputs', '++', 'Position', pos(370, 860, 20, 60));
add_block(M, [mdl '/drop'],      'Function', 'min', 'Inputs', '2', 'Position', pos(460, 790, 30, 60));
add_block(A, [mdl '/v_free'],    'Inputs', '++', 'Position', pos(560, 800, 20, 60));
add_block(K, [mdl '/V_top'],     'Value', '400.8', 'Position', pos(450, 910, 50, 30));
add_block(A, [mdl '/v_limit'],   'Inputs', '++', 'Position', pos(560, 910, 20, 60));
add_block(M, [mdl '/v_off'],     'Function', 'min', 'Inputs', '2', 'Position', pos(660, 830, 30, 60));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_eq'], 'PulseType', 'Time based', ...
    'Amplitude', '1', 'Period', '40e-6', 'PulseWidth', '50', 'PhaseDelay', '5e-6', 'Position', pos(660, 760, 30, 30));
add_block(K, [mdl '/v_on'],      'Value', '1.7', 'Position', pos(660, 710, 40, 30));
add_block('simulink/Signal Routing/Switch', [mdl '/v_CE'], 'Position', pos(780, 740, 40, 70));
add_block(LOG, [mdl '/Log_eq'],  'VariableName', 'vce_eq', 'SaveFormat', 'Timeseries', 'Position', pos(1540, 760, 60, 30));
add_block(A, [mdl '/v_R'],       'Inputs', '+-', 'Position', pos(880, 830, 20, 60));
add_block(G, [mdl '/by_Rs'],     'Gain', '1/105', 'Position', pos(1050, 820, 60, 30));
add_block(A, [mdl '/v_over'],    'Inputs', '+-', 'Position', pos(960, 910, 20, 60));
add_block(G, [mdl '/by_Rd'],     'Gain', '1/0.02', 'Position', pos(1050, 925, 60, 30));
add_block('simulink/Discontinuities/Saturation', [mdl '/i_Ds'], 'UpperLimit', 'inf', 'LowerLimit', '0', ...
    'ZeroCross', 'off', 'Position', pos(1160, 925, 30, 30));
add_block(A, [mdl '/i_s'],       'Inputs', '++', 'Position', pos(1240, 840, 20, 90));
add_block(G, [mdl '/by_Cs'],     'Gain', '1/56e-9', 'Position', pos(1310, 870, 70, 30));
add_block('simulink/Continuous/Integrator', [mdl '/v_C'], 'InitialCondition', '400', 'Position', pos(1430, 870, 30, 30));
conn = {'I_load_eq/1','i_free/1';  'i_tail/1','i_free/2';  'i_free/1','x_Rs/1';  'i_free/1','x_Rd/1'; ...
        'x_Rd/1','Sum_Ds/1';  'V_Ds/1','Sum_Ds/2';  'x_Rs/1','drop/1';  'Sum_Ds/1','drop/2'; ...
        'drop/1','v_free/1';  'v_C/1','v_free/2';  'x_Rd/1','v_limit/1';  'V_top/1','v_limit/2'; ...
        'v_free/1','v_off/1';  'v_limit/1','v_off/2'; ...
        'v_on/1','v_CE/1';  'Gate_eq/1','v_CE/2';  'v_off/1','v_CE/3';  'v_CE/1','Log_eq/1'; ...
        'v_CE/1','v_R/1';  'v_C/1','v_R/2';  'v_R/1','by_Rs/1';  'v_R/1','v_over/1';  'V_Ds/1','v_over/2'; ...
        'v_over/1','by_Rd/1';  'by_Rd/1','i_Ds/1';  'by_Rs/1','i_s/1';  'i_Ds/1','i_s/2'; ...
        'i_s/1','by_Cs/1';  'by_Cs/1','v_C/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
d = out.vce_eq.Data - out.vce.Data;
rms_V = sqrt(trapz(out.vce.Time, d.^2)/out.vce.Time(end));
fprintf('V_CE 1 us after the gate goes off: Simscape %.1f V, equations %.1f V\n', at(out.vce, 26e-6), at(out.vce_eq, 26e-6));
fprintf('Peak: Simscape %.1f V, equations %.1f V. RMS difference %.2f V\n', max(out.vce.Data), max(out.vce_eq.Data), rms_V);
figure;  plot(out.vce.Time*1e6, out.vce.Data, out.vce_eq.Time*1e6, out.vce_eq.Data, '--');
xlabel('Time (\mus)');  ylabel('V_{CE} (V)');  legend('Simscape', 'equations');  grid on;

%% Step 9: fault - D_s breaks open at 35 us
lh = get_param([mdl '/D_s'], 'LineHandles');
delete_line(lh.RConn(1));                        % cut the wire below D_s
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Orientation', 'down', 'Position', pos(740, 310, 40, 40), ...
    'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
wire('D_s/RConn 1',     'S_fault/LConn 2');
wire('S_fault/RConn 1', 'I_S_meter/LConn 1');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '35e-6', ...
    'Before', '1', 'After', '0', 'Position', pos(520, 40, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], 'Position', pos(600, 45, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
set_param([mdl '/V_Ds'], 'Time', '35e-6');       % the same fault for the equations
out = sim(mdl);
for t0 = [25e-6 65e-6]
    fprintf('Turn-off at %.0f us: V_CE after 100 ns %.0f V, turn-off heat %.0f uJ, times 25 kHz: %.1f W\n', ...
        t0*1e6, at(out.vce, t0 + 0.1e-6), E_Q(out, t0, t0 + 0.5e-6)*1e6, E_Q(out, t0, t0 + 0.5e-6)*25e3);
end
fprintf('Heat in R_s: %.0f W in the healthy cycle, %.0f W in the cycle with the fault\n', ...
    25e3*E_R(out, 105, 5e-6, 45e-6), 25e3*E_R(out, 105, 45e-6, 85e-6));

%% Step 10: turn the snubber into your own masked block; 4-channel Scope
names = {'S_fault', 'D_s', 'R_s', 'I_S_meter', 'C_s', 'V_Cs_meter'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'RCD_Snubber');
snub = [mdl '/RCD_Snubber'];
ports = {'fault', 'node', 'I_out', 'return', 'V_out'};       % names for Conn1..Conn5
for k = 1:5, set_param(sprintf('%s/Conn%d', snub, k), 'Name', ports{k}); end
set_param(snub, 'Position', pos(780, 320, 130, 150));        % tidy spot for the new block
lh = get_param(snub, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);        % redraw its wires neatly
m = Simulink.Mask.create(snub);                  % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'C_s_nF', 'Prompt', 'Snubber capacitor [nF]', 'Value', '56');
m.addParameter('Type', 'edit', 'Name', 'R_s', 'Prompt', 'Discharge resistor [Ohm]', 'Value', '105');
set_param([snub '/C_s'], 'c', 'C_s_nF*1e-9');    % inside the block, use the names
set_param([snub '/R_s'], 'R', 'R_s');
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('PS_I/1', 'Scope/2');  wire('PS_S/1', 'Scope/3');  wire('PS_C/1', 'Scope/4');
titles = {'CH1 V_CE [V]', 'CH2 I_C [A]', 'CH3 I_Cs [A]', 'CH4 V_Cs [V]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves rcd_handson.slx in this folder
fprintf('With your block: V_CE 100 ns after turn-off, healthy %.0f V, with the fault %.0f V\n', ...
    at(out.vce, 25.1e-6), at(out.vce, 65.1e-6));
