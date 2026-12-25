%% Circuit 004 energy-recovery LCD snubber: build it yourself, one section at a time
% Open this file in MATLAB and run it section by section (Run Section, or Ctrl+Enter).
% Do the sections in order. To start again, run Step 1 again.
% The matching PDF guide explains every step: Circuit_004_LCD_Snubber_HandsOn_RevA.pdf
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V_bus = 400;  I_load = 20;  f_sw = 50e3;       % bus, load current, switching frequency
C_oss = 200e-12;  V_f = 1.2;                   % output capacitance of Q1, diode drop
C_s = 22e-9;  L_s = 4.5e-6;  L_r = 15e-6;      % the three snubber parts
N = 2;                                         % turns ratio of the return winding
V_ret = (V_bus + V_f)/N;                       % the bus, seen through the return winding
didt  = V_bus/L_s;                             % current slope at turn-on
dvdt  = @(C) I_load/C;                         % voltage slope at turn-off
V_pk  = V_bus + V_f + I_load*sqrt(L_s/C_s);    % L_s empties itself into C_s
V_on  = 2*(V_bus + V_f + V_ret) - V_pk;        % what is left on C_s at the next turn-on
I_pk  = (V_on - V_ret)/sqrt(L_r/C_s);          % peak recovery current
t_res = pi*sqrt(L_r*C_s);                      % time to empty C_s
E_Cs  = 0.5*C_s*V_pk^2;                        % energy in C_s at the peak
fprintf('Turn-off slope: %.0f V/us without C_s, %.0f V/us with it\n', dvdt(C_oss)/1e6, dvdt(C_s)/1e6);
fprintf('Turn-on slope with L_s: %.1f A/us\n', didt/1e6);
fprintf('Peak V_CE %.0f V, C_s at turn-on %.0f V, recovery peak %.1f A, reset %.2f us\n', ...
    V_pk, V_on, I_pk, t_res*1e6);
fprintf('Energy in C_s %.2f mJ: a resistor would burn %.0f W\n', E_Cs*1e3, E_Cs*f_sw);

%% Step 1: make a new, empty model
mdl = 'lcd_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: bus, load, freewheel diode and switch
DIODE = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
dset  = {'Vf', '1.2', 'Ron', '0.02', 'Goff', '1e-9'};     % the same settings for every diode
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_bus'], ...
    'Orientation', 'down', 'Position', pos(60, 340, 40, 40), 'dc_voltage', '400');
add_block('ee_lib/Sources/Current Source', [mdl '/I_load'], ...
    'Orientation', 'up', 'Position', pos(190, 90, 40, 40), 'dc_current', '20');
add_block(DIODE, [mdl '/D_fw'], 'Orientation', 'up', 'Position', pos(290, 95, 20, 30), dset{:});
add_block(['ee_lib/Semiconductors &' NL 'Converters/IGBT' NL '(Ideal,' NL 'Switching)'], ...
    [mdl '/Q1'], 'Position', pos(560, 375, 40, 50), 'Vf', '1.3', 'Ron', '0.02', 'Goff', '1e-9');
add_block(DIODE, [mdl '/D_Q1'], 'Orientation', 'up', 'Position', pos(650, 385, 20, 30), dset{:});
add_block('ee_lib/Passive/Capacitor', [mdl '/C_oss'], ...
    'Orientation', 'down', 'Position', pos(720, 380, 20, 40), 'c', '200e-12');
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_C_meter'], ...
    'Orientation', 'down', 'Position', pos(560, 270, 40, 40));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate'], 'PulseType', 'Time based', ...
    'Amplitude', '15', 'Period', '20e-6', 'PulseWidth', '50', 'Position', pos(400, 385, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_g'], 'Position', pos(480, 390, 20, 20));
wire('V_bus/LConn 1',  'I_load/RConn 1');        % the load current leaves the bus ...
wire('V_bus/LConn 1',  'D_fw/RConn 1');          % cathode of the freewheel diode
wire('I_load/LConn 1', 'D_fw/LConn 1');          % ... and comes back at the load node
wire('D_fw/LConn 1',   'I_C_meter/LConn 1');     % load node to the collector
wire('I_C_meter/RConn 2', 'Q1/RConn 1');
wire('Q1/RConn 1',     'D_Q1/RConn 1');          % diode inside the IGBT package
wire('D_Q1/RConn 1',   'C_oss/LConn 1');
wire('V_bus/RConn 1',  'Q1/RConn 2');            % the 0 V return
wire('Q1/RConn 2',     'D_Q1/LConn 1');
wire('D_Q1/LConn 1',   'C_oss/RConn 1');
wire('Gate/1', 'S2PS_g/1');
wire('S2PS_g/RConn 1', 'Q1/LConn 1');

%% Step 3: ground, solver, meters and the scope
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], ...
    'Position', pos(170, 500, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(40, 500, 60, 30));
wire('V_bus/RConn 1', 'GND/LConn 1');
wire('V_bus/RConn 1', 'Solver/RConn 1');
VM = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
add_block(VM, [mdl '/V_CE_meter'], 'Position', pos(790, 375, 40, 50));
wire('C_oss/LConn 1', 'V_CE_meter/LConn 1');  wire('C_oss/RConn 1', 'V_CE_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_V'], 'Unit', 'V', 'Position', pos(1200, 340, 30, 20));
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_I'], 'Unit', 'A', 'Position', pos(1200, 270, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_V'], ...
    'VariableName', 'vce', 'SaveFormat', 'Timeseries', 'Position', pos(1370, 335, 60, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_I'], ...
    'VariableName', 'ic', 'SaveFormat', 'Timeseries', 'Position', pos(1370, 265, 60, 30));
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1380, 40, 40, 60));
wire('V_CE_meter/RConn 1', 'PS_V/LConn 1');  wire('PS_V/1', 'Log_V/1');
wire('I_C_meter/RConn 1',  'PS_I/LConn 1');  wire('PS_I/1', 'Log_I/1');
wire('PS_V/1', 'Scope/1');

%% Step 4: solver settings and first run, without any snubber
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '30e-6', 'MaxStep', '2e-9', 'RelTol', '1e-6');
out = sim(mdl);
first = @(ts, level, t0) find(ts.Time > t0 & ts.Data >= level, 1);            % first sample above a level
line  = @(T, D, k, level) T(k-1) + (level - D(k-1))*(T(k) - T(k-1))/(D(k) - D(k-1));   % between two samples
cross = @(ts, level, t0) line(ts.Time, ts.Data, first(ts, level, t0), level); % exact crossing time
slope = @(ts, a, b, t0) (b - a)/(cross(ts, b, t0) - cross(ts, a, t0));        % average slope a -> b
fprintf('Without snubber: V_CE rises at %.0f V/us, peak %.0f V\n', ...
    slope(out.vce, 40, 360, 9.9e-6)/1e6, max(out.vce.Data));
fprintf('I_C goes from 2 to 18 A in %.2f ns\n', ...
    (cross(out.ic, 18, 19.9e-6) - cross(out.ic, 2, 19.9e-6))*1e9);

%% Step 5: add L_s, D1 and C_s
lh = get_param([mdl '/I_C_meter'], 'LineHandles');
delete_line(lh.LConn(1));                        % cut the wire from the load node to the collector
add_block('ee_lib/Passive/Inductor', [mdl '/L_s'], 'Position', pos(400, 190, 40, 20), 'l', '4.5e-6');
add_block('ee_lib/Passive/Resistor', [mdl '/R_core'], 'Position', pos(400, 240, 40, 20), 'R', '1000');
add_block(DIODE, [mdl '/D1'], 'Position', pos(740, 190, 30, 20), dset{:});
add_block('ee_lib/Passive/Capacitor', [mdl '/C_s'], 'Orientation', 'down', ...
    'Position', pos(920, 380, 20, 40), 'c', '22e-9', ...
    'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');           % starts empty
add_block(VM, [mdl '/V_Cs_meter'], 'Position', pos(1000, 375, 40, 50));
wire('D_fw/LConn 1', 'L_s/LConn 1');       wire('L_s/LConn 1', 'R_core/LConn 1');
wire('L_s/RConn 1',  'I_C_meter/LConn 1'); wire('L_s/RConn 1', 'R_core/RConn 1');
wire('L_s/RConn 1',  'D1/LConn 1');        % collector node to the anode of D1
wire('D1/RConn 1',   'C_s/LConn 1');
wire('C_oss/RConn 1', 'C_s/RConn 1');      % to the return
wire('C_s/LConn 1',  'V_Cs_meter/LConn 1');  wire('C_s/RConn 1', 'V_Cs_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_Vc'], 'Unit', 'V', 'Position', pos(1200, 200, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_Vc'], ...
    'VariableName', 'vcs', 'SaveFormat', 'Timeseries', 'Position', pos(1370, 195, 60, 30));
wire('V_Cs_meter/RConn 1', 'PS_Vc/LConn 1');  wire('PS_Vc/1', 'Log_Vc/1');
set_param(mdl, 'StopTime', '40e-6');
out = sim(mdl);
peak = @(ts, a, b) max(ts.Data(ts.Time >= a & ts.Time < b));       % highest value between two times
fprintf('First turn-off:  %6.0f V/us, peak %.0f V\n', slope(out.vce, 40, 360, 9.9e-6)/1e6, peak(out.vce, 10e-6, 20e-6));
fprintf('Second turn-off: %6.0f V/us, peak %.0f V\n', slope(out.vce, 40, 360, 29.9e-6)/1e6, peak(out.vce, 30e-6, 40e-6));
fprintf('Turn-on: I_C rises at %.1f A/us\n', slope(out.ic, 2, 18, 19.9e-6)/1e6);

%% Step 6: add the recovery branch D2, L_r and the return winding
add_block(DIODE, [mdl '/D2'], 'Orientation', 'left', 'Position', pos(880, 90, 30, 20), dset{:});
add_block('ee_lib/Passive/Inductor', [mdl '/L_r'], 'Orientation', 'left', ...
    'Position', pos(790, 90, 40, 20), 'l', '15e-6');
add_block('ee_lib/Passive/Resistor', [mdl '/R_r'], 'Orientation', 'left', ...
    'Position', pos(700, 90, 40, 20), 'R', '0.05');
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_ret'], 'Orientation', 'left', ...
    'Position', pos(610, 80, 40, 40), 'dc_voltage', '200.6');      % (400 + 1.2)/2
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_rec_meter'], ...
    'Orientation', 'left', 'Position', pos(520, 80, 40, 40));
wire('C_s/LConn 1',   'D2/LConn 1');          % from C_s
wire('D2/RConn 1',    'L_r/LConn 1');
wire('L_r/RConn 1',   'R_r/LConn 1');
wire('R_r/RConn 1',   'V_ret/LConn 1');       % current enters the + pin: V_ret takes energy in
wire('V_ret/RConn 1', 'I_rec_meter/LConn 1');
wire('I_rec_meter/RConn 2', 'L_s/RConn 1');   % back to the collector
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_Ir'], 'Unit', 'A', 'Position', pos(1200, 130, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_Ir'], ...
    'VariableName', 'irec', 'SaveFormat', 'Timeseries', 'Position', pos(1370, 125, 60, 30));
wire('I_rec_meter/RConn 1', 'PS_Ir/LConn 1');  wire('PS_Ir/1', 'Log_Ir/1');
out = sim(mdl);
fprintf('Second turn-off: %.0f V/us, peak %.0f V\n', slope(out.vce, 40, 360, 29.9e-6)/1e6, peak(out.vce, 30e-6, 40e-6));
at   = @(ts, t0) ts.Data(find(ts.Time >= t0, 1));                  % value at one moment
on   = out.irec.Time >= 20e-6 & out.irec.Time < 30e-6;             % Q1 is on
flow = out.irec.Time(on & out.irec.Data > 0.1);                    % recovery current is flowing
fprintf('C_s at turn-on %.0f V, lowest value %.1f V\n', at(out.vcs, 20e-6), min(out.vcs.Data(out.vcs.Time > 20e-6 & out.vcs.Time < 30e-6)));
fprintf('Recovery current: peak %.1f A, gone after %.2f us\n', peak(out.irec, 20e-6, 30e-6), (flow(end) - 20e-6)*1e6);
fprintf('Q1 carries both currents: I_C rises at %.1f A/us and peaks at %.1f A\n', ...
    slope(out.ic, 2, 18, 19.9e-6)/1e6, peak(out.ic, 20e-6, 30e-6));
cyc   = out.irec.Time >= 10e-6 & out.irec.Time <= 30e-6;           % one full cycle
E_ret = 200.6*trapz(out.irec.Time(cyc), out.irec.Data(cyc));       % energy taken in by V_ret
E_pk  = 0.5*22e-9*peak(out.vcs, 10e-6, 20e-6)^2;
E_off = 400*22e-9*(peak(out.vcs, 10e-6, 20e-6) - at(out.vcs, 20e-6));   % goes back through L_s and D_fw
fprintf('Energy per cycle: %.2f mJ in C_s\n', E_pk*1e3);
fprintf('Returned: %.2f mJ by the winding + %.2f mJ through L_s and D_fw\n', E_ret*1e3*400/401.2, E_off*1e3);

%% Step 7: experiments - the return winding, then the size of C_s
N_values = [1 2 3];
res = zeros(3, 4);
for k = 1:3
    set_param([mdl '/V_ret'], 'dc_voltage', num2str(401.2/N_values(k)));
    out = sim(mdl);
    won = out.vcs.Time > 21e-6 & out.vcs.Time < 30e-6;
    res(k, :) = [401.2/N_values(k), min(out.vcs.Data(won)), peak(out.irec, 20e-6, 30e-6), ...
                 slope(out.vce, 40, 360, 29.9e-6)/1e6];
end
set_param([mdl '/V_ret'], 'dc_voltage', '200.6');                  % put the design value back
disp(array2table([N_values.', round(res, 1)], 'VariableNames', ...
    {'N', 'V_ret_V', 'C_s_left_V', 'I_rec_peak_A', 'dvdt_V_per_us'}));
C_values = [10e-9 22e-9 47e-9];
rc = zeros(3, 4);
for k = 1:3
    set_param([mdl '/C_s'], 'c', num2str(C_values(k)));
    out = sim(mdl);
    rc(k, :) = [slope(out.vce, 40, 360, 29.9e-6)/1e6, peak(out.vce, 30e-6, 40e-6), ...
                401.2 + I_load*sqrt(L_s/C_values(k)), peak(out.irec, 20e-6, 30e-6)];
end
set_param([mdl '/C_s'], 'c', '22e-9');
disp(array2table([C_values.'*1e9, round(rc, 1)], 'VariableNames', ...
    {'C_s_nF', 'dvdt_V_per_us', 'Peak_V_CE_V', 'Hand_peak_V', 'I_rec_peak_A'}));

%% Step 8: the same circuit written as equations (four Integrator blocks)
%   L_s   diL/dt = vL        vL  = the smaller of  V_bus + V_f + R_d*(I - iL) - v  and  R_core*(I - iL)
%   C_oss dv/dt  = iL + vL/R_core - i1 + ir + iQd - g*iQ                 v  = V_CE, g = 1 when Q1 is on
%   C_s   dvc/dt = i1 - ir                                               vc = voltage of C_s
%   L_r   dir/dt = vc - v - V_f - V_ret - (R_r + R_d)*ir                 ir = recovery current, never below 0
%   i1 = (v - vc - V_f)/R_d,  iQ = (v - 1.3)/R_on,  iQd = (-v - V_f)/R_d      all three never below 0
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';  LIM = 'simulink/Discontinuities/Saturation';
pass = {'UpperLimit', 'inf', 'LowerLimit', '0', 'ZeroCross', 'off'};   % only positive values pass
add_block(K, [mdl '/I_load_eq'], 'Value', '20', 'Position', pos(40, 690, 40, 30));
add_block(A, [mdl '/I_fw'],     'Inputs', '+-', 'Position', pos(130, 690, 20, 50));
add_block(G, [mdl '/R_d_eq'],   'Gain', '0.02', 'Position', pos(200, 660, 50, 30));
add_block(K, [mdl '/V_top'],    'Value', '401.2', 'Position', pos(200, 610, 50, 30));
add_block(A, [mdl '/Sum_v'],    'Inputs', '++-', 'Position', pos(310, 610, 20, 70));
add_block(G, [mdl '/R_core_eq'], 'Gain', '1000', 'Position', pos(300, 720, 50, 30));
add_block('simulink/Math Operations/MinMax', [mdl '/v_L'], 'Function', 'min', 'Inputs', '2', ...
    'Position', pos(400, 650, 30, 50));
add_block(G, [mdl '/by_Ls'],    'Gain', '1/4.5e-6', 'Position', pos(480, 660, 70, 30));
add_block(I, [mdl '/i_Ls'],     'Position', pos(600, 660, 30, 30));
add_block(G, [mdl '/by_Rcore'], 'Gain', '1/1000', 'Position', pos(480, 720, 70, 30));
add_block(A, [mdl '/Sum_C'],    'Inputs', '++-++-', 'Position', pos(760, 660, 20, 160));
add_block(G, [mdl '/by_Coss'],  'Gain', '1/200e-12', 'Position', pos(830, 725, 70, 30));
add_block(I, [mdl '/v_CE'],     'Position', pos(950, 725, 30, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_eq'], 'VariableName', 'vce_eq', ...
    'SaveFormat', 'Timeseries', 'Position', pos(1370, 725, 60, 30));
add_block(K, [mdl '/V_on_eq'],  'Value', '1.3', 'Position', pos(1010, 810, 40, 30));
add_block(A, [mdl '/Sum_Q'],    'Inputs', '+-', 'Position', pos(1100, 795, 20, 50));
add_block(G, [mdl '/by_Ron'],   'Gain', '1/0.02', 'Position', pos(1160, 805, 50, 30));
add_block(LIM, [mdl '/i_Q'],    pass{:}, 'Position', pos(1250, 805, 30, 30));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_eq'], 'PulseType', 'Time based', ...
    'Amplitude', '1', 'Period', '20e-6', 'PulseWidth', '50', 'Position', pos(1250, 865, 30, 30));
add_block(P, [mdl '/g_times_i'], 'Position', pos(1340, 815, 30, 40));
add_block(K, [mdl '/V_f_eq'],   'Value', '1.2', 'Position', pos(1010, 930, 40, 30));
add_block(A, [mdl '/Sum_Qd'],   'Inputs', '--', 'Position', pos(1100, 910, 20, 50));
add_block(G, [mdl '/by_Rd'],    'Gain', '1/0.02', 'Position', pos(1160, 920, 50, 30));
add_block(LIM, [mdl '/i_Qd'],   pass{:}, 'Position', pos(1250, 920, 30, 30));
add_block(A, [mdl '/Sum_1'],    'Inputs', '+--', 'Position', pos(130, 960, 20, 60));
add_block(K, [mdl '/V_f1_eq'],  'Value', '1.2', 'Position', pos(40, 1005, 40, 30));
add_block(G, [mdl '/by_Rd1'],   'Gain', '1/0.02', 'Position', pos(190, 975, 50, 30));
add_block(LIM, [mdl '/i_D1'],   pass{:}, 'Position', pos(280, 975, 30, 30));
add_block(A, [mdl '/Sum_s'],    'Inputs', '+-', 'Position', pos(360, 975, 20, 50));
add_block(G, [mdl '/by_Cs'],    'Gain', '1/22e-9', 'Position', pos(420, 985, 70, 30));
add_block(I, [mdl '/v_Cs'],     'Position', pos(530, 985, 30, 30));
add_block(K, [mdl '/V_drops'],  'Value', '201.8', 'Position', pos(530, 1080, 50, 30));
add_block(A, [mdl '/Sum_r'],    'Inputs', '+---', 'Position', pos(630, 1030, 20, 80));
add_block('simulink/Sources/Step', [mdl '/D2_ok'], 'Time', '1', 'Before', '1', 'After', '0', ...
    'Position', pos(630, 1140, 30, 30));                           % stays 1; Step 9 moves the time
add_block(P, [mdl '/if_ok'],    'Position', pos(700, 1055, 30, 40));
add_block(G, [mdl '/by_Lr'],    'Gain', '1/15e-6', 'Position', pos(770, 1060, 70, 30));
add_block(I, [mdl '/i_rec'],    'LimitOutput', 'on', 'UpperSaturationLimit', 'inf', ...
    'LowerSaturationLimit', '0', 'Position', pos(880, 1060, 30, 30));                % the diode D2
add_block(G, [mdl '/R_r_eq'],   'Gain', '0.07', 'Orientation', 'left', 'Position', pos(770, 1130, 50, 30));
conn = {'I_load_eq/1','I_fw/1';  'i_Ls/1','I_fw/2';  'I_fw/1','R_d_eq/1';  'I_fw/1','R_core_eq/1'; ...
        'V_top/1','Sum_v/1';  'R_d_eq/1','Sum_v/2';  'v_CE/1','Sum_v/3'; ...
        'Sum_v/1','v_L/1';  'R_core_eq/1','v_L/2';  'v_L/1','by_Ls/1';  'by_Ls/1','i_Ls/1'; ...
        'v_L/1','by_Rcore/1';  'i_Ls/1','Sum_C/1';  'by_Rcore/1','Sum_C/2';  'i_D1/1','Sum_C/3'; ...
        'i_rec/1','Sum_C/4';  'i_Qd/1','Sum_C/5';  'g_times_i/1','Sum_C/6'; ...
        'Sum_C/1','by_Coss/1';  'by_Coss/1','v_CE/1';  'v_CE/1','Log_eq/1'; ...
        'v_CE/1','Sum_Q/1';  'V_on_eq/1','Sum_Q/2';  'Sum_Q/1','by_Ron/1';  'by_Ron/1','i_Q/1'; ...
        'i_Q/1','g_times_i/1';  'Gate_eq/1','g_times_i/2'; ...
        'v_CE/1','Sum_Qd/1';  'V_f_eq/1','Sum_Qd/2';  'Sum_Qd/1','by_Rd/1';  'by_Rd/1','i_Qd/1'; ...
        'v_CE/1','Sum_1/1';  'v_Cs/1','Sum_1/2';  'V_f1_eq/1','Sum_1/3';  'Sum_1/1','by_Rd1/1'; ...
        'by_Rd1/1','i_D1/1';  'i_D1/1','Sum_s/1';  'i_rec/1','Sum_s/2';  'Sum_s/1','by_Cs/1'; ...
        'by_Cs/1','v_Cs/1';  'v_Cs/1','Sum_r/1';  'v_CE/1','Sum_r/2';  'V_drops/1','Sum_r/3'; ...
        'R_r_eq/1','Sum_r/4';  'Sum_r/1','if_ok/1';  'D2_ok/1','if_ok/2';  'if_ok/1','by_Lr/1'; ...
        'by_Lr/1','i_rec/1';  'i_rec/1','R_r_eq/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
d = out.vce_eq.Data - out.vce.Data;
rms_V = sqrt(trapz(out.vce.Time, d.^2)/out.vce.Time(end));
fprintf('Peak: Simscape %.1f V, equations %.1f V. RMS difference %.2f V\n', ...
    max(out.vce.Data), max(out.vce_eq.Data), rms_V);
figure;  plot(out.vce.Time*1e6, out.vce.Data, out.vce_eq.Time*1e6, out.vce_eq.Data, '--');
xlabel('Time (\mus)');  ylabel('V_{CE} (V)');  legend('Simscape', 'equations');  grid on;

%% Step 9: fault - D2 fails open at 29 us
lh = get_param([mdl '/D2'], 'LineHandles');
delete_line(lh.LConn(1));                        % cut the wire from C_s to D2
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Orientation', 'up', 'Position', pos(990, 250, 40, 40), ...
    'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
wire('C_s/LConn 1',     'S_fault/LConn 2');
wire('S_fault/RConn 1', 'D2/LConn 1');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '29e-6', ...
    'Before', '1', 'After', '0', 'Position', pos(1100, 455, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], 'Orientation', 'left', 'Position', pos(1100, 260, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
set_param([mdl '/D2_ok'], 'Time', '29e-6');      % the same fault for the equations
set_param(mdl, 'StopTime', '100e-6');            % five turn-offs: 10, 30, 50, 70 and 90 us
out = sim(mdl);
for t0 = 10e-6:20e-6:90e-6
    fprintf('Turn-off at %2.0f us: %6.0f V/us, peak %.0f V\n', t0*1e6, ...
        slope(out.vce, 40, 360, t0 - 0.1e-6)/1e6, peak(out.vce, t0, t0 + 10e-6));
end

%% Step 10: turn the snubber into your own masked block; 4-channel Scope
names = {'D1', 'C_s', 'V_Cs_meter', 'S_fault', 'D2', 'L_r', 'R_r', 'V_ret', 'I_rec_meter'};
h = cellfun(@(n) get_param([mdl '/' n], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'LCD_Snubber');
snub = [mdl '/LCD_Snubber'];
set_param(snub, 'Position', pos(860, 170, 130, 130));        % tidy spot for the new block
ports = {'I_rec_out', 'collector', 'V_Cs_out', 'fault', 'return'};        % names for Conn1..Conn5
for k = 1:5, set_param(sprintf('%s/Conn%d', snub, k), 'Name', ports{k}); end
set_param([snub '/collector'], 'Side', 'Left');             % inputs left, meter signals right
lh = get_param(snub, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);        % redraw its wires neatly
m = Simulink.Mask.create(snub);                  % same as Ctrl+M
p = {'C_s_nF', 'Snubber capacitance [nF]', '22';  'L_r_uH', 'Recovery inductance [uH]', '15'; ...
     'N_ret',  'Turns ratio of the return winding', '2';  'V_bus', 'Bus voltage [V]', '400'};
for k = 1:4
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3});
end
m.Initialization = 'Cs = C_s_nF*1e-9;  Lr = L_r_uH*1e-6;  Vret = (V_bus + 1.2)/N_ret;';
set_param([snub '/C_s'], 'c', 'Cs');             % inside the block, use the variable names
set_param([snub '/L_r'], 'l', 'Lr');
set_param([snub '/V_ret'], 'dc_voltage', 'Vret');
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('PS_I/1', 'Scope/2');  wire('PS_Ir/1', 'Scope/3');  wire('PS_Vc/1', 'Scope/4');
titles = {'CH1 V_CE [V]', 'CH2 I_C [A]', 'CH3 I_rec [A]', 'CH4 V_Cs [V]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves lcd_handson.slx in this folder
fprintf('With your block: healthy peak %.0f V, last peak after the fault %.0f V\n', ...
    peak(out.vce, 0, 29e-6), peak(out.vce, 90e-6, 100e-6));
% Try it: set_param(snub, 'N_ret', '1'), press Run and watch CH4.
