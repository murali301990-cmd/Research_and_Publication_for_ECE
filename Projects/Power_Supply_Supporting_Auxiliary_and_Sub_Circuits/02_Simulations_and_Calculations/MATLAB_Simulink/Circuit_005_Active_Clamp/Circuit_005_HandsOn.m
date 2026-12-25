%% Circuit 005 active clamp: build it yourself, one section at a time
% Open this file in MATLAB and run it section by section (Run Section, or Ctrl+Enter).
% Do the sections in order. To start again, run Step 1 again.
% The matching PDF guide explains every step: Circuit_005_Active_Clamp_HandsOn_RevA.pdf
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V_in = 230;  D = 0.45;  T = 10e-6;             % input, duty cycle, switching period
L_m = 370e-6;  L_lk = 4.5e-6;  C_oss = 250e-12;    % magnetizing, leakage, switch capacitance
V_r = 185;  V_f = 1;  I_val = 1.14;            % output seen from the primary, diode, lowest current
T_off  = (1 - D)*T;
I_pk   = I_val + V_in*D*T/L_m;                 % primary current when Q_main opens
V_flat = V_in + V_r + V_f;                     % level of V_DS while the output conducts
Z      = sqrt(L_lk/C_oss);                     % ring impedance of L_lk with C_oss
C_c    = (T_off/pi)^2/L_lk;                    % half a ring of L_lk and C_clamp lasts T_off
V_pk   = V_flat + I_pk*sqrt(L_lk/680e-9);      % peak with the clamp
t_d    = pi/2*sqrt(L_lk*C_oss);                % a quarter ring empties C_oss
E_lk   = 0.5*L_lk*I_pk^2;                      % energy in the leakage inductance
fprintf('Balance V_in*D/(1-D) = %.0f V, flat level of V_DS %.0f V\n', V_in*D/(1 - D), V_flat);
fprintf('Peak current %.2f A, peak V_DS without clamp %.0f V\n', I_pk, V_flat + I_pk*Z);
fprintf('C_clamp %.0f nF, peak V_DS with 680 nF: %.0f V\n', C_c*1e9, V_pk);
fprintf('To reach 0 V: at least %.2f A backwards, dead time about %.0f ns\n', V_flat/Z, t_d*1e9);
fprintf('Leakage energy %.1f uJ per cycle = %.1f W\n', E_lk*1e6, E_lk/T);

%% Step 1: make a new, empty model
mdl = 'aclamp_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: input, transformer, output side and main switch
IND = 'ee_lib/Passive/Inductor';
FET = ['ee_lib/Semiconductors &' NL 'Converters/MOSFET' NL '(Ideal,' NL 'Switching)'];
iL0   = {'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '1.14'};     % current at t = 0
fetset = {'Goff', '1e-9', 'diode_Vf', '0.8', 'diode_Ron', '0.02', 'diode_Goff', '1e-9'};
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_in'], ...
    'Orientation', 'down', 'Position', pos(60, 380, 40, 40), 'dc_voltage', '230');
add_block(IND, [mdl '/L_m'], 'Orientation', 'down', 'Position', pos(190, 110, 20, 40), 'l', '370e-6', iL0{:});
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_r'], ...
    'Orientation', 'up', 'Position', pos(280, 85, 40, 40), 'dc_voltage', '185');
add_block(['ee_lib/Semiconductors &' NL 'Converters/Diode'], [mdl '/D_sec'], 'Orientation', 'up', ...
    'Position', pos(290, 160, 20, 30), 'Vf', '1', 'Ron', '0.02', 'Goff', '1e-9');
add_block(IND, [mdl '/L_lk'], 'Orientation', 'down', 'Position', pos(190, 260, 20, 40), 'l', '4.5e-6', iL0{:});
add_block('ee_lib/Passive/Resistor', [mdl '/R_core'], ...
    'Orientation', 'down', 'Position', pos(270, 260, 20, 40), 'R', '5000');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_oss'], ...
    'Orientation', 'down', 'Position', pos(400, 380, 20, 40), 'c', '250e-12');
add_block(FET, [mdl '/Q_main'], 'Position', pos(620, 375, 40, 50), 'Rds', '0.15', fetset{:});
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_main'], 'PulseType', 'Time based', ...
    'Amplitude', '10', 'Period', '10e-6', 'PulseWidth', '45', 'Position', pos(470, 385, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_m'], 'Position', pos(550, 390, 20, 20));
wire('V_in/LConn 1',  'L_m/LConn 1');        % the V_in rail
wire('L_m/LConn 1',   'V_r/RConn 1');
wire('L_m/RConn 1',   'D_sec/LConn 1');      % the output side takes the current of L_m
wire('D_sec/RConn 1', 'V_r/LConn 1');        % into the + pin: V_r takes energy in
wire('L_m/RConn 1',   'L_lk/LConn 1');
wire('L_lk/LConn 1',  'R_core/LConn 1');   wire('L_lk/RConn 1', 'R_core/RConn 1');
wire('L_lk/RConn 1',  'C_oss/LConn 1');      % the drain node
wire('C_oss/LConn 1', 'Q_main/RConn 1');
wire('V_in/RConn 1',  'C_oss/RConn 1');      % the 0 V return
wire('C_oss/RConn 1', 'Q_main/RConn 2');
wire('Gate_main/1', 'S2PS_m/1');
wire('S2PS_m/RConn 1', 'Q_main/LConn 1');

%% Step 3: ground, solver, meter and the scope
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], ...
    'Position', pos(170, 500, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(40, 500, 60, 30));
wire('V_in/RConn 1', 'GND/LConn 1');
wire('V_in/RConn 1', 'Solver/RConn 1');
add_block(['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'], [mdl '/V_DS_meter'], ...
    'Position', pos(730, 375, 40, 50));
wire('Q_main/RConn 1', 'V_DS_meter/LConn 1');  wire('Q_main/RConn 2', 'V_DS_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_V'], 'Unit', 'V', ...
    'Position', pos(1100, 390, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_V'], ...
    'VariableName', 'vds', 'SaveFormat', 'Timeseries', 'Position', pos(1230, 385, 60, 30));
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1240, 90, 40, 90));
wire('V_DS_meter/RConn 1', 'PS_V/LConn 1');  wire('PS_V/1', 'Log_V/1');
wire('PS_V/1', 'Scope/1');

%% Step 4: solver settings and first run, without any clamp
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '30e-6', 'MaxStep', '2e-9', 'RelTol', '1e-6');
out = sim(mdl);
peak   = @(ts, a, b) max(ts.Data(ts.Time >= a & ts.Time < b));     % highest value between two times
before = @(ts, t0) ts.Data(find(ts.Time < t0 - 1e-12, 1, 'last')); % last value before t0
fprintf('Without clamp: peak V_DS %.0f V, V_DS just before the next turn-on %.0f V\n', ...
    peak(out.vds, 0, 10e-6), before(out.vds, 10e-6));

%% Step 5: add the clamp, with the values of the lab page
add_block(FET, [mdl '/Q_aux'], 'Position', pos(900, 60, 40, 50), 'Rds', '0.2', fetset{:});
add_block('ee_lib/Passive/Capacitor', [mdl '/C_clamp'], 'Orientation', 'up', ...
    'Position', pos(920, 220, 20, 40), 'c', '68e-9', ...
    'vc_specify', 'on', 'vc_priority', 'High', 'vc', '186');       % starts at V_r + V_f
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_clamp_meter'], ...
    'Orientation', 'up', 'Position', pos(910, 300, 40, 40));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_aux'], 'PulseType', 'Time based', ...
    'Amplitude', '10', 'Period', '10e-6', 'Position', pos(730, 70, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_a'], 'Position', pos(820, 75, 20, 20));
wire('Q_main/RConn 1', 'I_clamp_meter/LConn 1');       % from the drain ...
wire('I_clamp_meter/RConn 2', 'C_clamp/LConn 1');
wire('C_clamp/RConn 1', 'Q_aux/RConn 2');              % source of Q_aux
wire('V_in/LConn 1', 'Q_aux/RConn 1');                 % ... up to the V_in rail
wire('Gate_aux/1', 'S2PS_a/1');
wire('S2PS_a/RConn 1', 'Q_aux/LConn 1');
dead = @(td) set_param([mdl '/Gate_aux'], 'PhaseDelay', num2str(4.5e-6 + td, 12), ...
    'PulseWidth', num2str(55 - 2*td/10e-6*100, 12));               % the same gap on both sides
dead(120e-9);
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_I'], 'Unit', 'A', ...
    'Position', pos(1100, 280, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_I'], ...
    'VariableName', 'iclamp', 'SaveFormat', 'Timeseries', 'Position', pos(1230, 275, 60, 30));
wire('I_clamp_meter/RConn 1', 'PS_I/LConn 1');  wire('PS_I/1', 'Log_I/1');
out = sim(mdl);
fprintf('68 nF, 120 ns: peak V_DS %.0f V\n', peak(out.vds, 20e-6, 30e-6));
fprintf('Clamp current when Q_aux opens %.2f A, V_DS just before turn-on %.0f V\n', ...
    before(out.iclamp, 30e-6 - 120e-9), before(out.vds, 30e-6));

%% Step 6: tune it - half a ring in the off-time, and a short dead time
set_param([mdl '/C_clamp'], 'c', '680e-9');
dead(50e-9);
out = sim(mdl);
fprintf('680 nF, 50 ns: peak V_DS %.0f V\n', peak(out.vds, 20e-6, 30e-6));
fprintf('Clamp current: %.2f A at the start, %.2f A when Q_aux opens\n', ...
    before(out.iclamp, 24.6e-6), before(out.iclamp, 30e-6 - 50e-9));
fprintf('V_DS just before turn-on: %.1f V\n', before(out.vds, 30e-6));
c   = out.iclamp.Time >= 20e-6 & out.iclamp.Time <= 30e-6;         % one full cycle
tc  = out.iclamp.Time(c);  ic = out.iclamp.Data(c);
fprintf('Charge into C_clamp %.2f uC, back out %.2f uC\n', ...
    trapz(tc, max(ic, 0))*1e6, trapz(tc, max(-ic, 0))*1e6);
fprintf('Heat in Q_aux %.2f W, hard turn-on at 416 V would cost %.2f W\n', ...
    0.2*trapz(tc, ic.^2)/10e-6, 0.5*250e-12*416^2/10e-6);

%% Step 7: experiments - the dead time, then the size of C_clamp
td_values = [20 35 50 65 120]*1e-9;
rt = zeros(1, 5);
for k = 1:5
    dead(td_values(k));
    out = sim(mdl);
    rt(k) = before(out.vds, 30e-6);
end
dead(50e-9);                                                       % put the design value back
disp(array2table([td_values.'*1e9, round(rt.')], 'VariableNames', {'dead_time_ns', 'V_DS_at_turn_on_V'}));
C_values = [68 170 330 680]*1e-9;
rc = zeros(4, 4);
set_param(mdl, 'StopTime', '60e-6');                               % more cycles to settle
for k = 1:4
    set_param([mdl '/C_clamp'], 'c', num2str(C_values(k)));
    out = sim(mdl);
    rc(k, :) = [5.5e-6/(2*pi*sqrt(4.5e-6*C_values(k))), peak(out.vds, 50e-6, 60e-6), ...
                before(out.iclamp, 60e-6 - 50e-9), before(out.vds, 60e-6)];
end
set_param([mdl '/C_clamp'], 'c', '680e-9');
set_param(mdl, 'StopTime', '30e-6');
disp(array2table([C_values.'*1e9, round(rc, 2)], 'VariableNames', ...
    {'C_clamp_nF', 'rings_in_T_off', 'Peak_V_DS_V', 'I_end_A', 'V_DS_at_turn_on_V'}));

%% Step 8: the same circuit written as equations (four Integrator blocks)
%   L_m   dim/dt = V_in - v - vL                          im = current in L_m
%   L_lk  dip/dt = vL    vL = the smaller of  V_in + V_r + V_f + R_d*(im - ip) - v  and  R_core*(im - ip)
%   C_oss dv/dt  = ip + vL/R_core - ic + ib - g*v/R_on    v  = V_DS, g = 1 when Q_main is on
%   C_c   dvc/dt = ic                                     vc = voltage of C_clamp
%   vx = v - V_in - vc                                    voltage across Q_aux, source to drain
%   ic = ga*vx/R_aux + (vx - 0.8)/R_b                     channel + body diode (never below 0)
%   ib = (-v - 0.8)/R_b                                   body diode of Q_main (never below 0)
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';  LIM = 'simulink/Discontinuities/Saturation';
pass = {'UpperLimit', 'inf', 'LowerLimit', '0', 'ZeroCross', 'off'};   % only positive values pass
pulse = {'PulseType', 'Time based', 'Amplitude', '1', 'Period', '10e-6'};
add_block(K, [mdl '/V_in_eq'],  'Value', '230', 'Position', pos(40, 640, 40, 30));
add_block(A, [mdl '/Sum_m'],    'Inputs', '+--', 'Position', pos(130, 640, 20, 60));
add_block(G, [mdl '/by_Lm'],    'Gain', '1/370e-6', 'Position', pos(190, 655, 70, 30));
add_block(I, [mdl '/i_m'],      'InitialCondition', '1.14', 'Position', pos(300, 655, 30, 30));
add_block(A, [mdl '/I_sec'],    'Inputs', '+-', 'Position', pos(390, 655, 20, 50));
add_block(G, [mdl '/R_d_eq'],   'Gain', '0.02', 'Position', pos(460, 665, 50, 30));
add_block(K, [mdl '/V_top'],    'Value', '416', 'Position', pos(460, 610, 50, 30));
add_block(A, [mdl '/Sum_v'],    'Inputs', '++-', 'Position', pos(570, 620, 20, 70));
add_block(G, [mdl '/R_core_eq'], 'Gain', '5000', 'Position', pos(560, 730, 50, 30));
add_block('simulink/Math Operations/MinMax', [mdl '/v_L'], 'Function', 'min', 'Inputs', '2', ...
    'Position', pos(660, 660, 30, 50));
add_block(G, [mdl '/by_Llk'],   'Gain', '1/4.5e-6', 'Position', pos(740, 670, 70, 30));
add_block(I, [mdl '/i_Llk'],    'InitialCondition', '1.14', 'Position', pos(860, 670, 30, 30));
add_block(G, [mdl '/by_Rcore'], 'Gain', '1/5000', 'Position', pos(740, 730, 70, 30));
add_block(A, [mdl '/Sum_C'],    'Inputs', '++-+-', 'Position', pos(980, 670, 20, 150));
add_block(G, [mdl '/by_Coss'],  'Gain', '1/250e-12', 'Position', pos(1050, 730, 70, 30));
add_block(I, [mdl '/v_DS'],     'Position', pos(1170, 730, 30, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_eq'], 'VariableName', 'vds_eq', ...
    'SaveFormat', 'Timeseries', 'Position', pos(1290, 730, 60, 30));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_m_eq'], pulse{:}, 'PulseWidth', '45', ...
    'Position', pos(1130, 880, 30, 30));
add_block(P, [mdl '/g_times_v'], 'Position', pos(1210, 850, 30, 40));
add_block(G, [mdl '/by_Ron'],   'Gain', '1/0.15', 'Position', pos(1290, 855, 50, 30));
add_block(K, [mdl '/V_b1_eq'],  'Value', '0.8', 'Position', pos(1040, 980, 40, 30));
add_block(A, [mdl '/Sum_b'],    'Inputs', '--', 'Position', pos(1130, 960, 20, 50));
add_block(G, [mdl '/by_Rb1'],   'Gain', '1/0.02', 'Position', pos(1200, 970, 50, 30));
add_block(LIM, [mdl '/i_b'],    pass{:}, 'Position', pos(1300, 970, 30, 30));
add_block(K, [mdl '/V_in_eq2'], 'Value', '230', 'Position', pos(40, 900, 40, 30));
add_block(A, [mdl '/Sum_x'],    'Inputs', '+--', 'Position', pos(130, 880, 20, 70));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_a_eq'], pulse{:}, ...
    'PulseWidth', '54', 'PhaseDelay', '4.55e-6', 'Position', pos(190, 840, 30, 30));
add_block(P, [mdl '/ga_times_vx'], 'Position', pos(280, 850, 30, 40));
add_block(G, [mdl '/by_Raux'],  'Gain', '1/0.2', 'Position', pos(360, 855, 50, 30));
add_block(K, [mdl '/V_b2_eq'],  'Value', '0.8', 'Position', pos(190, 970, 40, 30));
add_block(A, [mdl '/Sum_d'],    'Inputs', '+-', 'Position', pos(280, 940, 20, 50));
add_block(G, [mdl '/by_Rb2'],   'Gain', '1/0.02', 'Position', pos(340, 950, 50, 30));
add_block(LIM, [mdl '/i_body'], pass{:}, 'Position', pos(430, 950, 30, 30));
add_block(A, [mdl '/Sum_ic'],   'Inputs', '++', 'Position', pos(510, 860, 20, 60));
add_block('simulink/Sources/Step', [mdl '/clamp_ok'], 'Time', '1', 'Before', '1', 'After', '0', ...
    'Position', pos(510, 950, 30, 30));                            % stays 1; Step 9 moves the time
add_block(P, [mdl '/i_clamp'],  'Position', pos(590, 880, 30, 40));
add_block(G, [mdl '/by_Cc'],    'Gain', '1/680e-9', 'Position', pos(680, 885, 70, 30));
add_block(I, [mdl '/v_c'],      'InitialCondition', '186', 'Position', pos(800, 885, 30, 30));
conn = {'V_in_eq/1','Sum_m/1';  'v_DS/1','Sum_m/2';  'v_L/1','Sum_m/3';  'Sum_m/1','by_Lm/1'; ...
        'by_Lm/1','i_m/1';  'i_m/1','I_sec/1';  'i_Llk/1','I_sec/2';  'I_sec/1','R_d_eq/1'; ...
        'I_sec/1','R_core_eq/1';  'V_top/1','Sum_v/1';  'R_d_eq/1','Sum_v/2';  'v_DS/1','Sum_v/3'; ...
        'Sum_v/1','v_L/1';  'R_core_eq/1','v_L/2';  'v_L/1','by_Llk/1';  'by_Llk/1','i_Llk/1'; ...
        'v_L/1','by_Rcore/1';  'i_Llk/1','Sum_C/1';  'by_Rcore/1','Sum_C/2';  'i_clamp/1','Sum_C/3'; ...
        'i_b/1','Sum_C/4';  'by_Ron/1','Sum_C/5';  'Sum_C/1','by_Coss/1';  'by_Coss/1','v_DS/1'; ...
        'v_DS/1','Log_eq/1';  'v_DS/1','g_times_v/1';  'Gate_m_eq/1','g_times_v/2'; ...
        'g_times_v/1','by_Ron/1';  'v_DS/1','Sum_b/1';  'V_b1_eq/1','Sum_b/2';  'Sum_b/1','by_Rb1/1'; ...
        'by_Rb1/1','i_b/1';  'v_DS/1','Sum_x/1';  'V_in_eq2/1','Sum_x/2';  'v_c/1','Sum_x/3'; ...
        'Gate_a_eq/1','ga_times_vx/1';  'Sum_x/1','ga_times_vx/2';  'ga_times_vx/1','by_Raux/1'; ...
        'Sum_x/1','Sum_d/1';  'V_b2_eq/1','Sum_d/2';  'Sum_d/1','by_Rb2/1';  'by_Rb2/1','i_body/1'; ...
        'by_Raux/1','Sum_ic/1';  'i_body/1','Sum_ic/2';  'Sum_ic/1','i_clamp/1'; ...
        'clamp_ok/1','i_clamp/2';  'i_clamp/1','by_Cc/1';  'by_Cc/1','v_c/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
d = out.vds_eq.Data - out.vds.Data;
rms_V = sqrt(trapz(out.vds.Time, d.^2)/out.vds.Time(end));
fprintf('Peak: Simscape %.1f V, equations %.1f V. RMS difference %.2f V\n', ...
    max(out.vds.Data), max(out.vds_eq.Data), rms_V);
figure;  plot(out.vds.Time*1e6, out.vds.Data, out.vds_eq.Time*1e6, out.vds_eq.Data, '--');
xlabel('Time (\mus)');  ylabel('V_{DS} (V)');  legend('Simscape', 'equations');  grid on;

%% Step 9: fault - C_clamp breaks open at 12 us
lh = get_param([mdl '/C_clamp'], 'LineHandles');
delete_line(lh.RConn(1));                        % cut the wire from C_clamp to Q_aux
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Orientation', 'up', 'Position', pos(910, 145, 40, 40), ...
    'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
wire('C_clamp/RConn 1', 'S_fault/LConn 2');
wire('S_fault/RConn 1', 'Q_aux/RConn 2');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '12e-6', ...
    'Before', '1', 'After', '0', 'Position', pos(730, 150, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], 'Position', pos(820, 155, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
set_param([mdl '/clamp_ok'], 'Time', '12e-6');   % the same fault for the equations
out = sim(mdl);
for k = 1:3
    fprintf('Cycle %d: peak V_DS %.0f V, V_DS just before the next turn-on %.0f V\n', k, ...
        peak(out.vds, (k-1)*10e-6, k*10e-6), before(out.vds, k*10e-6));
end

%% Step 10: turn the clamp into your own masked block; 4-channel Scope
names = {'I_clamp_meter', 'S_fault', 'C_clamp', 'Q_aux'};
h = cellfun(@(n) get_param([mdl '/' n], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'Active_Clamp');
clamp = [mdl '/Active_Clamp'];
set_param(clamp, 'Position', pos(880, 60, 130, 130));        % tidy spot for the new block
ports = {'gate', 'fault', 'rail', 'I_out', 'drain'};         % names for Conn1..Conn5
for k = 1:5, set_param(sprintf('%s/Conn%d', clamp, k), 'Name', ports{k}); end
lh = get_param(clamp, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);        % redraw its wires neatly
m = Simulink.Mask.create(clamp);                 % same as Ctrl+M
p = {'C_clamp_nF', 'Clamp capacitance [nF]', '680';  'R_aux', 'On-resistance of Q_aux [Ohm]', '0.2'; ...
     'V_c0', 'Clamp voltage at t = 0 [V]', '186'};
for k = 1:3
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3});
end
m.Initialization = 'Cc = C_clamp_nF*1e-9;';
set_param([clamp '/C_clamp'], 'c', 'Cc', 'vc', 'V_c0');      % inside the block, use the names
set_param([clamp '/Q_aux'], 'Rds', 'R_aux');
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('Gate_main/1', 'Scope/2');  wire('Gate_aux/1', 'Scope/3');  wire('PS_I/1', 'Scope/4');
titles = {'CH1 V_DS [V]', 'CH2 V_GS main [V]', 'CH3 V_GS aux [V]', 'CH4 I_clamp [A]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves aclamp_handson.slx in this folder
fprintf('With your block: healthy peak %.0f V, peak after the fault %.0f V\n', ...
    peak(out.vds, 0, 10e-6), peak(out.vds, 10e-6, 20e-6));
% Try it: set_param([mdl '/Fault'], 'Time', '1'), change C_clamp_nF and run again.
