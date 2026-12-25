%% Circuit 006 two-switch forward clamp: build it yourself, one section at a time
% Open this file in MATLAB and run it section by section (Run Section, or Ctrl+Enter).
% Do the sections in order. To start again, run Step 1 again.
% The matching PDF guide explains every step: Circuit_006_Two_Switch_Forward_HandsOn_RevA.pdf
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V_in = 380;  D = 0.42;  T = 10e-6;             % input, duty cycle, switching period
L_m = 420e-6;  L_lk = 4e-6;  I_load = 1.6;     % magnetizing, leakage, load seen from the primary
V_f = 0.9;  R_d = 0.02;  C_oss = 250e-12;      % reset diodes, capacitance of each switch
I_mag   = V_in*D*T/L_m;                        % magnetizing current when the switches open
I_pri   = I_mag + I_load;                      % total primary current
t_reset = L_m*I_mag/(V_in + 2*V_f);            % time to bring the core back to zero
E_mag   = 0.5*L_m*I_mag^2;                     % energy in the core
t_hand  = L_lk*I_load/(V_in + 2*V_f);          % time to hand the load over
D_max   = (V_in + 2*V_f)/(2*V_in + 2*V_f);     % on-time and reset time just fill one period
V_free  = (V_in + I_mag*sqrt((L_m + L_lk)/(C_oss/2)))/2;     % each switch without diodes
fprintf('Magnetizing current %.2f A, primary current %.2f A\n', I_mag, I_pri);
fprintf('Peak V_DS: without diodes %.0f V, with diodes %.0f V\n', V_free, V_in + V_f + R_d*I_pri);
fprintf('Reset time %.2f us, idle V_DS %.0f V\n', t_reset*1e6, V_in/2);
fprintf('Core energy %.2f mJ per cycle = %.0f W going round\n', E_mag*1e3, E_mag/T);
fprintf('Load handover %.0f ns, largest duty cycle %.1f %%\n', t_hand*1e9, D_max*100);

%% Step 1: make a new, empty model
mdl = 'tsf_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: input, two switches, transformer and output side
FET = ['ee_lib/Semiconductors &' NL 'Converters/MOSFET' NL '(Ideal,' NL 'Switching)'];
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
IND = 'ee_lib/Passive/Inductor';  CAP = 'ee_lib/Passive/Capacitor';
fetset = {'Rds', '0.2', 'Goff', '1e-9', 'diode_Vf', '0.8', 'diode_Ron', '0.02', 'diode_Goff', '1e-9'};
outset = {'Vf', '1', 'Ron', '0.02', 'Goff', '1e-9'};           % output diodes, seen from the primary
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_in'], ...
    'Orientation', 'down', 'Position', pos(60, 300, 40, 40), 'dc_voltage', '380');
add_block(FET, [mdl '/Q1'], 'Position', pos(280, 95, 40, 50), fetset{:});
add_block(CAP, [mdl '/C_oss1'], 'Orientation', 'down', 'Position', pos(380, 100, 20, 40), 'c', '250e-12');
add_block(FET, [mdl '/Q2'], 'Position', pos(560, 455, 40, 50), fetset{:});
add_block(CAP, [mdl '/C_oss2'], 'Orientation', 'down', 'Position', pos(660, 460, 20, 40), 'c', '250e-12');
add_block(IND, [mdl '/L_lk'], 'Position', pos(530, 210, 40, 20), 'l', '4e-6');
add_block('ee_lib/Passive/Resistor', [mdl '/R_core'], 'Position', pos(530, 160, 40, 20), 'R', '2000');
add_block(IND, [mdl '/L_m'], 'Orientation', 'down', 'Position', pos(640, 290, 20, 40), 'l', '420e-6');
add_block(DIO, [mdl '/D_fwd'], 'Position', pos(710, 210, 30, 20), outset{:});
add_block(DIO, [mdl '/D_fw'], 'Orientation', 'up', 'Position', pos(780, 295, 20, 30), outset{:});
add_block('ee_lib/Sources/Current Source', [mdl '/I_load'], ...
    'Orientation', 'up', 'Position', pos(860, 290, 40, 40), 'dc_current', '1.6');
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate'], 'PulseType', 'Time based', ...
    'Amplitude', '10', 'Period', '10e-6', 'PulseWidth', '42', 'Position', pos(140, 465, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_1'], 'Position', pos(210, 110, 20, 20));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_2'], 'Position', pos(470, 470, 20, 20));

wire('V_in/LConn 1',  'Q1/RConn 1');         % the V_in rail
wire('Q1/RConn 1',    'C_oss1/LConn 1');
wire('Q1/RConn 2',    'C_oss1/RConn 1');     % node a: source of Q1
wire('L_lk/LConn 1',  'R_core/LConn 1');   wire('L_lk/RConn 1', 'R_core/RConn 1');
wire('L_lk/RConn 1',  'L_m/LConn 1');
wire('L_m/LConn 1',   'D_fwd/LConn 1');      % the output side sits across L_m
wire('D_fwd/RConn 1', 'I_load/RConn 1');     % the source pushes current out of its + pin,
wire('I_load/RConn 1', 'D_fw/RConn 1');      % so + goes to the bottom
wire('L_m/RConn 1',   'D_fw/LConn 1');
wire('D_fw/LConn 1',  'I_load/LConn 1');
wire('L_m/RConn 1',   'Q2/RConn 1');         % node b: drain of Q2
wire('Q2/RConn 1',    'C_oss2/LConn 1');
wire('V_in/RConn 1',  'Q2/RConn 2');         % the 0 V return
wire('Q2/RConn 2',    'C_oss2/RConn 1');
wire('Gate/1', 'S2PS_1/1');  wire('S2PS_1/RConn 1', 'Q1/LConn 1');     % one signal, both gates
wire('Gate/1', 'S2PS_2/1');  wire('S2PS_2/RConn 1', 'Q2/LConn 1');

%% Step 3: ground, solver, meters and the scope
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], ...
    'Position', pos(170, 600, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(40, 600, 60, 30));
wire('V_in/RConn 1', 'GND/LConn 1');
wire('V_in/RConn 1', 'Solver/RConn 1');
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_pri_meter'], ...
    'Position', pos(430, 200, 40, 40));
wire('Q1/RConn 2', 'I_pri_meter/LConn 1');             % node a -> meter -> L_lk
wire('I_pri_meter/RConn 2', 'L_lk/LConn 1');
add_block(['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'], [mdl '/V_DS_meter'], ...
    'Position', pos(760, 455, 40, 50));
wire('Q2/RConn 1', 'V_DS_meter/LConn 1');  wire('Q2/RConn 2', 'V_DS_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_V'], 'Unit', 'V', ...
    'Position', pos(1180, 530, 30, 20));
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_I'], 'Unit', 'A', ...
    'Position', pos(1180, 20, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_V'], ...
    'VariableName', 'vds', 'SaveFormat', 'Timeseries', 'Position', pos(1300, 525, 60, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_I'], ...
    'VariableName', 'ipri', 'SaveFormat', 'Timeseries', 'Position', pos(1300, 15, 60, 30));
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1310, 230, 40, 110));
wire('V_DS_meter/RConn 1', 'PS_V/LConn 1');  wire('PS_V/1', 'Log_V/1');
wire('I_pri_meter/RConn 1', 'PS_I/LConn 1');  wire('PS_I/1', 'Log_I/1');
wire('PS_V/1', 'Scope/1');

%% Step 4: solver settings and first run, without the reset diodes
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '30e-6', 'MaxStep', '2e-9', 'RelTol', '1e-6');
out = sim(mdl);
peak   = @(ts, a, b) max(ts.Data(ts.Time >= a & ts.Time < b));     % highest value between two times
before = @(ts, t0) ts.Data(find(ts.Time < t0 - 1e-12, 1, 'last')); % last value before t0
fprintf('Primary current when the switches open: %.2f A\n', before(out.ipri, 4.2e-6));
fprintf('Without diodes: peak V_DS %.0f V\n', peak(out.vds, 0, 10e-6));

%% Step 5: add the two reset diodes
rstset = {'Vf', '0.9', 'Ron', '0.02', 'Goff', '1e-9'};
add_block(DIO, [mdl '/D1'], 'Orientation', 'up', 'Position', pos(1010, 110, 20, 30), rstset{:});
add_block(DIO, [mdl '/D2'], 'Orientation', 'up', 'Position', pos(370, 285, 20, 30), rstset{:});
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_D_meter'], ...
    'Orientation', 'up', 'Position', pos(1000, 300, 40, 40));
wire('Q2/RConn 1', 'I_D_meter/LConn 1');               % node b -> meter -> D1 -> rail
wire('I_D_meter/RConn 2', 'D1/LConn 1');
wire('D1/RConn 1', 'C_oss1/LConn 1');
wire('C_oss2/RConn 1', 'D2/LConn 1');                  % 0 V return -> D2 -> node a
wire('D2/RConn 1', 'I_pri_meter/LConn 1');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_D'], 'Unit', 'A', ...
    'Position', pos(1180, 400, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_D'], ...
    'VariableName', 'idio', 'SaveFormat', 'Timeseries', 'Position', pos(1300, 395, 60, 30));
wire('I_D_meter/RConn 1', 'PS_D/LConn 1');  wire('PS_D/1', 'Log_D/1');
out = sim(mdl);
fprintf('With diodes: peak V_DS %.1f V, just before the next turn-on %.0f V\n', ...
    peak(out.vds, 10e-6, 20e-6), before(out.vds, 20e-6));

%% Step 6: follow the current through one reset
t0 = 14.2e-6;                                                      % the switches open in cycle 2
c  = out.idio.Time >= t0 & out.idio.Time < 20e-6;
t  = out.idio.Time(c);  iD = out.idio.Data(c);
k3 = find(iD > 0.01, 1, 'last');                                   % the core is empty
fprintf('I_pri when the switches open: %.2f A\n', before(out.ipri, t0));
fprintf('Diode current: starts at %.2f A, %.2f A after 50 ns, zero after %.2f us\n', ...
    max(iD), before(out.idio, t0 + 50e-9), (t(k3) - t0)*1e6);
fprintf('I_pri in the middle of the reset: %+.2f A\n', before(out.ipri, t0 + 2e-6));
fprintf('Energy sent back to V_in: %.2f mJ = %.0f W\n', 380*trapz(t, iD)*1e3, 380*trapz(t, iD)/10e-6);

%% Step 7: experiments - the duty cycle, then the leakage inductance
D_values = [30 42 48 50 52 54];
rd = zeros(6, 3);
set_param(mdl, 'StopTime', '60e-6');                               % six cycles
for k = 1:6
    set_param([mdl '/Gate'], 'PulseWidth', num2str(D_values(k)));
    out = sim(mdl);
    rd(k, :) = [peak(out.ipri, 0, 10e-6), peak(out.ipri, 50e-6, 60e-6), peak(out.vds, 50e-6, 60e-6)];
end
disp(array2table([D_values.', round(rd, 2)], 'VariableNames', ...
    {'duty_percent', 'I_pri_cycle_1_A', 'I_pri_cycle_6_A', 'Peak_V_DS_V'}));
set_param([mdl '/Gate'], 'PulseWidth', '42');                      % put the design values back
set_param(mdl, 'StopTime', '30e-6');
L_values = [1 4 15]*1e-6;
rl = zeros(3, 2);
for k = 1:3
    set_param([mdl '/L_lk'], 'l', num2str(L_values(k)));
    out = sim(mdl);
    n = find(out.ipri.Time > 20e-6 & out.ipri.Data >= 1.3, 1);     % the primary carries the load
    rl(k, :) = [peak(out.vds, 20e-6, 30e-6), (out.ipri.Time(n) - 20e-6)*1e9];
end
set_param([mdl '/L_lk'], 'l', '4e-6');
disp(array2table([L_values.'*1e6, round(rl, 1)], 'VariableNames', ...
    {'L_lk_uH', 'Peak_V_DS_V', 'ns_to_1_3_A'}));

%% Step 8: the same circuit written as equations (three Integrator blocks)
%   Q1 and Q2 do the same thing at the same time, so one voltage v is enough:
%   v = V_DS of both switches, and the transformer sees V_in - 2v
%   L_m   dim/dt = V_in - 2v - vL                         im = magnetizing current
%   L_lk  dip/dt = vL                                     ip = primary current
%   C_oss dv/dt  = ip + vL/R_core - g*v/R_on - iD         g = 1 when the gates are on
%   is = ip - im                                          share that goes to the output
%   vL = V_in - 2v - R_do*(2*is - I_load), but never below -R_core*is
%                                          and never above  R_core*(I_load - is)
%   iD = (v - V_in - V_f)/R_d                             reset diodes (never below 0)
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';  MM = 'simulink/Math Operations/MinMax';
add_block(K, [mdl '/V_in_eq'],   'Value', '380', 'Position', pos(40, 750, 40, 30));
add_block(A, [mdl '/Sum_ab'],    'Inputs', '+--', 'Position', pos(130, 750, 20, 70));
add_block(A, [mdl '/Sum_m'],     'Inputs', '+-', 'Position', pos(850, 700, 20, 50));
add_block(G, [mdl '/by_Lm'],     'Gain', '1/420e-6', 'Position', pos(910, 710, 70, 30));
add_block(I, [mdl '/i_m'],       'Position', pos(1030, 710, 30, 30));
add_block(A, [mdl '/i_s'],       'Inputs', '+-', 'Position', pos(130, 900, 20, 50));
add_block(G, [mdl '/two_R_do'],  'Gain', '2*0.02', 'Position', pos(210, 850, 60, 30));
add_block(K, [mdl '/R_do_I'],    'Value', '0.02*1.6', 'Position', pos(210, 800, 60, 30));
add_block(A, [mdl '/v_mid'],     'Inputs', '++-', 'Position', pos(340, 760, 20, 110));
add_block(G, [mdl '/minus_Rcore'], 'Gain', '-2000', 'Position', pos(210, 910, 60, 30));
add_block(K, [mdl '/Rcore_I'],   'Value', '2000*1.6', 'Position', pos(340, 960, 60, 30));
add_block(A, [mdl '/upper'],     'Inputs', '++', 'Position', pos(450, 920, 20, 60));
add_block(MM, [mdl '/not_below'], 'Function', 'max', 'Inputs', '2', 'Position', pos(450, 800, 30, 50));
add_block(MM, [mdl '/v_L'],      'Function', 'min', 'Inputs', '2', 'Position', pos(550, 810, 30, 50));
add_block(G, [mdl '/by_Llk'],    'Gain', '1/4e-6', 'Position', pos(640, 820, 60, 30));
add_block(I, [mdl '/i_p'],       'Position', pos(750, 820, 30, 30));
add_block(G, [mdl '/by_Rcore'],  'Gain', '1/2000', 'Position', pos(640, 880, 60, 30));
add_block(A, [mdl '/Sum_C'],     'Inputs', '++--', 'Position', pos(850, 820, 20, 130));
add_block(G, [mdl '/by_Coss'],   'Gain', '1/250e-12', 'Position', pos(910, 870, 70, 30));
add_block(I, [mdl '/v_DS'],      'Position', pos(1030, 870, 30, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_eq'], 'VariableName', 'vds_eq', ...
    'SaveFormat', 'Timeseries', 'Position', pos(1180, 870, 60, 30));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_eq'], 'PulseType', 'Time based', ...
    'Amplitude', '1', 'Period', '10e-6', 'PulseWidth', '42', 'Position', pos(550, 1000, 30, 30));
add_block(P, [mdl '/g_times_v'], 'Position', pos(640, 1005, 30, 40));
add_block(G, [mdl '/by_Ron'],    'Gain', '1/0.2', 'Position', pos(720, 1010, 60, 30));
add_block(K, [mdl '/V_clamp'],   'Value', '380 + 0.9', 'Position', pos(540, 1100, 60, 30));
add_block(A, [mdl '/Sum_D'],     'Inputs', '+-', 'Position', pos(640, 1080, 20, 50));
add_block(G, [mdl '/by_Rd'],     'Gain', '1/0.02', 'Position', pos(710, 1090, 60, 30));
add_block('simulink/Discontinuities/Saturation', [mdl '/i_D'], 'UpperLimit', 'inf', 'LowerLimit', '0', ...
    'ZeroCross', 'off', 'Position', pos(810, 1090, 30, 30));       % only positive values pass
conn = {'V_in_eq/1','Sum_ab/1';  'v_DS/1','Sum_ab/2';  'v_DS/1','Sum_ab/3';  'Sum_ab/1','Sum_m/1'; ...
        'v_L/1','Sum_m/2';  'Sum_m/1','by_Lm/1';  'by_Lm/1','i_m/1';  'i_p/1','i_s/1';  'i_m/1','i_s/2'; ...
        'i_s/1','two_R_do/1';  'i_s/1','minus_Rcore/1';  'Sum_ab/1','v_mid/1';  'R_do_I/1','v_mid/2'; ...
        'two_R_do/1','v_mid/3';  'v_mid/1','not_below/1';  'minus_Rcore/1','not_below/2'; ...
        'minus_Rcore/1','upper/1';  'Rcore_I/1','upper/2';  'not_below/1','v_L/1';  'upper/1','v_L/2'; ...
        'v_L/1','by_Llk/1';  'by_Llk/1','i_p/1';  'v_L/1','by_Rcore/1';  'i_p/1','Sum_C/1'; ...
        'by_Rcore/1','Sum_C/2';  'by_Ron/1','Sum_C/3';  'i_D/1','Sum_C/4';  'Sum_C/1','by_Coss/1'; ...
        'by_Coss/1','v_DS/1';  'v_DS/1','Log_eq/1';  'Gate_eq/1','g_times_v/1';  'v_DS/1','g_times_v/2'; ...
        'g_times_v/1','by_Ron/1';  'v_DS/1','Sum_D/1';  'V_clamp/1','Sum_D/2';  'Sum_D/1','by_Rd/1'; ...
        'by_Rd/1','i_D/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
d = out.vds_eq.Data - out.vds.Data;
rms_V = sqrt(trapz(out.vds.Time, d.^2)/out.vds.Time(end));
fprintf('Peak: Simscape %.1f V, equations %.1f V. RMS difference %.2f V\n', ...
    max(out.vds.Data), max(out.vds_eq.Data), rms_V);
figure;  plot(out.vds.Time*1e6, out.vds.Data, out.vds_eq.Time*1e6, out.vds_eq.Data, '--');
xlabel('Time (\mus)');  ylabel('V_{DS} (V)');  legend('Simscape', 'equations');  grid on;

%% Step 9: fault - D1 breaks open at 12 us
lh = get_param([mdl '/D1'], 'LineHandles');
delete_line(lh.LConn(1));                        % cut the wire from the meter to D1
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Orientation', 'up', 'Position', pos(1000, 200, 40, 40), ...
    'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
wire('I_D_meter/RConn 2', 'S_fault/LConn 2');
wire('S_fault/RConn 1', 'D1/LConn 1');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '12e-6', ...
    'Before', '1', 'After', '0', 'Position', pos(850, 140, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], 'Position', pos(920, 145, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
add_block(['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'], [mdl '/V_DS1_meter'], ...
    'Position', pos(650, 100, 40, 50));          % a second meter, across Q1
wire('C_oss1/LConn 1', 'V_DS1_meter/LConn 1');  wire('C_oss1/RConn 1', 'V_DS1_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_V1'], 'Unit', 'V', ...
    'Position', pos(1180, 95, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_V1'], ...
    'VariableName', 'vds1', 'SaveFormat', 'Timeseries', 'Position', pos(1300, 90, 60, 30));
wire('V_DS1_meter/RConn 1', 'PS_V1/LConn 1');  wire('PS_V1/1', 'Log_V1/1');
out = sim(mdl);
for k = 1:2
    fprintf('Cycle %d: peak V_DS of Q1 %.0f V, of Q2 %.0f V\n', k, ...
        peak(out.vds1, (k-1)*10e-6, k*10e-6), peak(out.vds, (k-1)*10e-6, k*10e-6));
end

%% Step 10: turn the clamp into your own masked block; 4-channel Scope
names = {'I_D_meter', 'S_fault', 'D1', 'D2'};
h = cellfun(@(n) get_param([mdl '/' n], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'Reset_Clamp');
clamp = [mdl '/Reset_Clamp'];
set_param(clamp, 'Position', pos(1010, 240, 120, 150));       % tidy spot for the new block
ports = {'rail', 'fault', 'node_a', 'I_out', 'node_b', 'return'};    % names for Conn1..Conn6
for k = 1:6, set_param(sprintf('%s/Conn%d', clamp, k), 'Name', ports{k}); end
lh = get_param(clamp, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);        % redraw its wires neatly
m = Simulink.Mask.create(clamp);                 % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'V_f', ...
    'Prompt', 'Forward voltage of D1 and D2 [V]', 'Value', '0.9');
m.addParameter('Type', 'edit', 'Name', 'R_d_mOhm', ...
    'Prompt', 'On-resistance of D1 and D2 [mOhm]', 'Value', '20');
m.Initialization = 'R_d = R_d_mOhm*1e-3;';
for n = {'D1', 'D2'}                             % inside the block, use the names
    set_param([clamp '/' n{1}], 'Vf', 'V_f', 'Ron', 'R_d');
end
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('Gate/1', 'Scope/2');  wire('PS_D/1', 'Scope/3');  wire('PS_I/1', 'Scope/4');
titles = {'CH1 V_DS of Q2 [V]', 'CH2 V_GS [V]', 'CH3 I_D1 [A]', 'CH4 I_pri [A]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves tsf_handson.slx in this folder
fprintf('With your block: healthy peak %.0f V, peak after the fault %.0f V\n', ...
    peak(out.vds, 0, 10e-6), peak(out.vds, 10e-6, 20e-6));
% Try it: set_param([mdl '/Fault'], 'Time', '1'), change V_f and run again.
