%% Circuit 007 tertiary reset winding: build it yourself, one section at a time
% Open this file in MATLAB and run it section by section (Run Section, or Ctrl+Enter).
% Do the sections in order. To start again, run Step 1 again.
% The matching PDF guide explains every step: Circuit_007_Tertiary_Reset_HandsOn_RevA.pdf
% Needs Simulink, Simscape and Simscape Electrical (written for R2026a+, tested in R2026b).

%% Step 0: predict the result with hand formulas
V_in = 320;  D = 0.40;  T = 10e-6;  n = 1;     % input, duty cycle, period, turns ratio N_p/N_r
L_m = 710e-6;  L_lk = 1e-6;  I_load = 1.5;     % magnetizing, leakage, load seen from the primary
V_f = 0.9;  C_oss = 250e-12;                   % reset diode, capacitance at the drain
I_mag   = V_in*D*T/L_m;                        % magnetizing current when Q1 opens
V_free  = V_in + I_mag*sqrt(L_m/C_oss);        % peak without the reset winding
V_flat  = V_in + n*(V_in + V_f);               % level during the reset
V_peak  = V_flat + I_mag*sqrt(L_lk/C_oss);     % plus the kick of the leakage
t_reset = L_m*I_mag/(n*(V_in + V_f));          % time to bring the core back to zero
D_max   = n*(V_in + V_f)/(V_in + n*(V_in + V_f));    % on-time and reset just fill one period
E_mag   = 0.5*L_m*I_mag^2;                     % energy in the core
fprintf('Magnetizing current %.2f A, Q1 current %.2f A\n', I_mag, I_mag + I_load);
fprintf('Peak V_DS without the reset winding %.0f V\n', V_free);
fprintf('With it: flat level %.0f V, first peak %.0f V\n', V_flat, V_peak);
fprintf('Reset time %.2f us, largest duty cycle %.1f %%\n', t_reset*1e6, D_max*100);
fprintf('Core energy %.2f mJ per cycle = %.0f W going round\n', E_mag*1e3, E_mag/T);
fprintf('Reverse voltage of the reset diode %.0f V\n', V_in*(1 + 1/n));

%% Step 1: make a new, empty model
mdl = 'trw_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: input, transformer, output side and switch
FET = ['ee_lib/Semiconductors &' NL 'Converters/MOSFET' NL '(Ideal,' NL 'Switching)'];
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
outset = {'Vf', '1', 'Ron', '0.02', 'Goff', '1e-9'};           % output diodes, seen from the primary
add_block('ee_lib/Sources/Voltage Source', [mdl '/V_in'], ...
    'Orientation', 'down', 'Position', pos(60, 200, 40, 40), 'dc_voltage', '320');
add_block(DIO, [mdl '/D_fwd'], 'Orientation', 'down', 'Position', pos(230, 90, 20, 30), outset{:});
add_block(DIO, [mdl '/D_fw'], 'Orientation', 'up', 'Position', pos(230, 205, 20, 30), outset{:});
add_block('ee_lib/Sources/Current Source', [mdl '/I_load'], ...
    'Orientation', 'up', 'Position', pos(330, 200, 40, 40), 'dc_current', '1.5');
add_block('ee_lib/Passive/Transformers/Mutual Inductor', [mdl '/T1'], 'Position', pos(560, 180, 60, 80), ...
    'L1', '710e-6', 'L2', '710e-6', 'k', 'sqrt(1 - 1/710)', 'r', '[0.001, 2]');
add_block(FET, [mdl '/Q1'], 'Position', pos(420, 430, 40, 50), 'Rds', '0.3', 'Goff', '1e-9', ...
    'diode_Vf', '0.8', 'diode_Ron', '0.02', 'diode_Goff', '1e-9');
add_block('ee_lib/Passive/Capacitor', [mdl '/C_oss'], ...
    'Orientation', 'down', 'Position', pos(530, 435, 20, 40), 'c', '250e-12');
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate'], 'PulseType', 'Time based', ...
    'Amplitude', '10', 'Period', '10e-6', 'PulseWidth', '40', 'Position', pos(170, 440, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS'], 'Position', pos(290, 445, 20, 20));

wire('V_in/LConn 1',  'D_fwd/LConn 1');      % the V_in rail
wire('D_fwd/LConn 1', 'T1/LConn 1');         % primary, dot end
wire('D_fwd/RConn 1', 'D_fw/RConn 1');       % the output side sits across the primary
wire('D_fwd/RConn 1', 'I_load/RConn 1');     % the source pushes current out of its + pin,
wire('D_fw/LConn 1',  'I_load/LConn 1');     % so + goes to the bottom
wire('I_load/LConn 1', 'T1/LConn 2');        % primary, other end = drain node
wire('T1/LConn 2',    'Q1/RConn 1');
wire('Q1/RConn 1',    'C_oss/LConn 1');
wire('V_in/RConn 1',  'Q1/RConn 2');         % the 0 V return
wire('Q1/RConn 2',    'C_oss/RConn 1');
wire('C_oss/RConn 1', 'T1/RConn 1');         % reset winding: dot end to 0 V, other end still open
wire('Gate/1', 'S2PS/1');  wire('S2PS/RConn 1', 'Q1/LConn 1');

%% Step 3: ground, solver, meters and the scope
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], ...
    'Position', pos(140, 570, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(20, 570, 60, 30));
wire('V_in/RConn 1', 'GND/LConn 1');
wire('V_in/RConn 1', 'Solver/RConn 1');
lh = get_param([mdl '/T1'], 'LineHandles');
delete_line(lh.LConn(1));                              % open the wire to the dot end
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_1_meter'], ...
    'Position', pos(450, 45, 40, 40));
wire('D_fwd/LConn 1', 'I_1_meter/LConn 1');            % rail -> meter -> primary
wire('I_1_meter/RConn 2', 'T1/LConn 1');
add_block(['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'], [mdl '/V_DS_meter'], ...
    'Position', pos(700, 430, 40, 50));
wire('C_oss/LConn 1', 'V_DS_meter/LConn 1');  wire('C_oss/RConn 1', 'V_DS_meter/RConn 2');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_V'], 'Unit', 'V', ...
    'Position', pos(960, 540, 30, 20));
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_1'], 'Unit', 'A', ...
    'Position', pos(960, 0, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_V'], ...
    'VariableName', 'vds', 'SaveFormat', 'Timeseries', 'Position', pos(1200, 535, 60, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_1'], ...
    'VariableName', 'i1', 'SaveFormat', 'Timeseries', 'Position', pos(1200, -5, 60, 30));
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', pos(1210, 365, 40, 110));
wire('V_DS_meter/RConn 1', 'PS_V/LConn 1');  wire('PS_V/1', 'Log_V/1');
wire('I_1_meter/RConn 1', 'PS_1/LConn 1');  wire('PS_1/1', 'Log_1/1');
wire('PS_V/1', 'Scope/1');

%% Step 4: solver settings and first run, without the reset diode
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '30e-6', 'MaxStep', '2e-9', 'RelTol', '1e-6');
out = sim(mdl);
peak   = @(ts, a, b) max(ts.Data(ts.Time >= a & ts.Time < b));     % highest value between two times
before = @(ts, t0) ts.Data(find(ts.Time < t0 - 1e-12, 1, 'last')); % last value before t0
fprintf('Primary winding current when Q1 opens: %.2f A\n', before(out.i1, 4e-6));
fprintf('Without the reset diode: peak V_DS %.0f V\n', peak(out.vds, 0, 10e-6));

%% Step 5: connect the reset winding through its diode
add_block(DIO, [mdl '/D_reset'], 'Orientation', 'up', 'Position', pos(810, 75, 20, 30), ...
    'Vf', '0.9', 'Ron', '0.02', 'Goff', '1e-9');
add_block(['ee_lib/Sensors &' NL 'Transducers/Current Sensor'], [mdl '/I_rst_meter'], ...
    'Orientation', 'up', 'Position', pos(800, 330, 40, 40));
wire('T1/RConn 2', 'I_rst_meter/LConn 1');             % reset winding -> meter -> diode -> rail
wire('I_rst_meter/RConn 2', 'D_reset/LConn 1');
wire('D_reset/RConn 1', 'I_1_meter/LConn 1');
add_block('nesl_utility/PS-Simulink Converter', [mdl '/PS_R'], 'Unit', 'A', ...
    'Position', pos(960, 295, 30, 20));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_R'], ...
    'VariableName', 'irst', 'SaveFormat', 'Timeseries', 'Position', pos(1200, 290, 60, 30));
wire('I_rst_meter/RConn 1', 'PS_R/LConn 1');  wire('PS_R/1', 'Log_R/1');
add_block('simulink/Math Operations/Gain', [mdl '/by_n'], 'Gain', '1', 'Position', pos(1040, 105, 30, 30));
add_block('simulink/Math Operations/Add', [mdl '/I_mag'], 'Inputs', '++', 'Position', pos(1110, 80, 20, 50));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_M'], ...
    'VariableName', 'imag', 'SaveFormat', 'Timeseries', 'Position', pos(1200, 90, 60, 30));
wire('PS_1/1', 'I_mag/1');  wire('PS_R/1', 'by_n/1');  % I_mag = I_1 + I_rst/n
wire('by_n/1', 'I_mag/2');  wire('I_mag/1', 'Log_M/1');
out = sim(mdl);
fprintf('With the reset winding: first peak %.0f V, flat level %.0f V, before turn-on %.0f V\n', ...
    peak(out.vds, 10e-6, 20e-6), before(out.vds, 17e-6), before(out.vds, 20e-6));

%% Step 6: follow the current through one reset
t0 = 14e-6;                                                        % Q1 opens in cycle 2
c  = out.irst.Time >= t0 & out.irst.Time < 20e-6;
t  = out.irst.Time(c);  iR = out.irst.Data(c);
k3 = find(iR > 0.01, 1, 'last');                                   % the core is empty
fprintf('I_mag when Q1 opens: %.2f A, just before the next turn-on: %.2f A\n', ...
    before(out.imag, t0), before(out.imag, 20e-6));
fprintf('Reset diode: first peak %.2f A, zero after %.2f us\n', max(iR), (t(k3) - t0)*1e6);
fprintf('Middle of the reset: I_1 %.2f A, I_rst %.2f A\n', before(out.i1, 16.5e-6), before(out.irst, 16.5e-6));
fprintf('Energy sent back to V_in: %.2f mJ = %.0f W\n', 320*trapz(t, iR)*1e3, 320*trapz(t, iR)/10e-6);

%% Step 7: experiments - turns ratio and duty cycle, then the leakage
cases = [1 40; 1 52; 1.4 52; 0.7 36];                              % N_p/N_r, duty cycle in percent
rd = zeros(4, 4);
set_param(mdl, 'StopTime', '60e-6');                               % six cycles
for k = 1:4
    n = cases(k, 1);
    set_param([mdl '/T1'], 'L2', sprintf('710e-6/%g^2', n));       % inductance goes with turns squared
    set_param([mdl '/by_n'], 'Gain', sprintf('1/%g', n));
    set_param([mdl '/Gate'], 'PulseWidth', num2str(cases(k, 2)));
    out = sim(mdl);
    rd(k, :) = [100*n/(1 + n), peak(out.imag, 0, 10e-6), peak(out.imag, 50e-6, 60e-6), ...
                peak(out.vds, 50e-6, 60e-6)];
end
disp(array2table([cases, round(rd(:, 1), 1), round(rd(:, 2:3), 2), round(rd(:, 4))], 'VariableNames', ...
    {'Np_by_Nr', 'duty_percent', 'D_max_percent', 'I_mag_cycle_1_A', 'I_mag_cycle_6_A', 'Peak_V_DS_V'}));
set_param([mdl '/T1'], 'L2', '710e-6');                            % put the design values back
set_param([mdl '/by_n'], 'Gain', '1');
set_param([mdl '/Gate'], 'PulseWidth', '40');
set_param(mdl, 'StopTime', '30e-6');
L_values = [0.25 1 3];                                             % leakage in microhenry
rl = zeros(3, 2);
for k = 1:3
    set_param([mdl '/T1'], 'k', sprintf('sqrt(1 - %g/710)', L_values(k)));
    out = sim(mdl);
    rl(k, :) = [sqrt(1 - L_values(k)/710), peak(out.vds, 20e-6, 30e-6)];
end
set_param([mdl '/T1'], 'k', 'sqrt(1 - 1/710)');
disp(array2table([L_values.', round(rl(:, 1), 5), round(rl(:, 2))], 'VariableNames', ...
    {'L_lk_uH', 'coupling_k', 'Peak_V_DS_V'}));

%% Step 8: the same circuit written as equations (three Integrator blocks)
%   v  = V_DS, and the primary sees  v1 = V_in - v
%   L_m   dim/dt = v1                                     im = magnetizing current
%   L_lk  dir/dt = -k*v1 - V_in - V_f - 2.02*ir           ir = reset current, never below 0
%   C_oss dv/dt  = im - k*ir + is - g*v/R_on              g = 1 when the gate is on
%   is = 25*v1 + 0.75, kept between 0 and I_load          share of the load current in D_fwd
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';
add_block(K, [mdl '/V_in_eq'],  'Value', '320', 'Position', pos(40, 720, 40, 30));
add_block(A, [mdl '/v_1'],      'Inputs', '+-', 'Position', pos(130, 720, 20, 50));
add_block(G, [mdl '/by_Lm'],    'Gain', '1/710e-6', 'Position', pos(330, 680, 70, 30));
add_block(I, [mdl '/i_m'],      'Position', pos(590, 680, 30, 30));
add_block(G, [mdl '/by_2Rdo'],  'Gain', '1/(2*0.02)', 'Position', pos(220, 750, 70, 30));
add_block(K, [mdl '/half_load'], 'Value', '1.5/2', 'Position', pos(330, 800, 50, 30));
add_block(A, [mdl '/Sum_s'],    'Inputs', '++', 'Position', pos(430, 755, 20, 50));
add_block('simulink/Discontinuities/Saturation', [mdl '/i_s'], 'UpperLimit', '1.5', 'LowerLimit', '0', ...
    'ZeroCross', 'off', 'Position', pos(590, 765, 30, 30));
add_block(G, [mdl '/k_v1'],     'Gain', 'sqrt(1 - 1/710)', 'Position', pos(220, 870, 70, 30));
add_block(K, [mdl '/V_diode'],  'Value', '320 + 0.9', 'Position', pos(220, 920, 60, 30));
add_block(A, [mdl '/Sum_r'],    'Inputs', '---', 'Position', pos(360, 870, 20, 110));
add_block(G, [mdl '/by_Llk'],   'Gain', '1/1e-6', 'Position', pos(420, 910, 60, 30));
add_block(I, [mdl '/i_r'],      'LimitOutput', 'on', 'UpperSaturationLimit', 'inf', ...
    'LowerSaturationLimit', '0', 'Position', pos(520, 910, 30, 30));        % the diode: never below 0
add_block(G, [mdl '/R_w_i'],    'Gain', '2.02', 'Orientation', 'left', 'Position', pos(420, 980, 60, 30));
add_block(G, [mdl '/k_ir'],     'Gain', 'sqrt(1 - 1/710)', 'Position', pos(600, 910, 70, 30));
add_block(A, [mdl '/Sum_C'],    'Inputs', '++--', 'Position', pos(740, 720, 20, 130));
add_block(G, [mdl '/by_Coss'],  'Gain', '1/250e-12', 'Position', pos(800, 770, 70, 30));
add_block(I, [mdl '/v_DS'],     'Position', pos(920, 770, 30, 30));
add_block('simulink/Sinks/To Workspace', [mdl '/Log_eq'], 'VariableName', 'vds_eq', ...
    'SaveFormat', 'Timeseries', 'Position', pos(1060, 770, 60, 30));
add_block('simulink/Sources/Pulse Generator', [mdl '/Gate_eq'], 'PulseType', 'Time based', ...
    'Amplitude', '1', 'Period', '10e-6', 'PulseWidth', '40', 'Position', pos(470, 1050, 30, 30));
add_block(P, [mdl '/g_times_v'], 'Position', pos(550, 1055, 30, 40));
add_block(G, [mdl '/by_Ron'],   'Gain', '1/0.3', 'Position', pos(620, 1060, 60, 30));
conn = {'V_in_eq/1','v_1/1';  'v_DS/1','v_1/2';  'v_1/1','by_Lm/1';  'by_Lm/1','i_m/1'; ...
        'v_1/1','by_2Rdo/1';  'by_2Rdo/1','Sum_s/1';  'half_load/1','Sum_s/2';  'Sum_s/1','i_s/1'; ...
        'v_1/1','k_v1/1';  'k_v1/1','Sum_r/1';  'V_diode/1','Sum_r/2';  'R_w_i/1','Sum_r/3'; ...
        'Sum_r/1','by_Llk/1';  'by_Llk/1','i_r/1';  'i_r/1','R_w_i/1';  'i_r/1','k_ir/1'; ...
        'i_m/1','Sum_C/1';  'i_s/1','Sum_C/2';  'k_ir/1','Sum_C/3';  'by_Ron/1','Sum_C/4'; ...
        'Sum_C/1','by_Coss/1';  'by_Coss/1','v_DS/1';  'v_DS/1','Log_eq/1'; ...
        'Gate_eq/1','g_times_v/1';  'v_DS/1','g_times_v/2';  'g_times_v/1','by_Ron/1'};
for k = 1:size(conn, 1), wire(conn{k,1}, conn{k,2}); end
out = sim(mdl);
d = out.vds_eq.Data - out.vds.Data;
rms_V = sqrt(trapz(out.vds.Time, d.^2)/out.vds.Time(end));
fprintf('Peak: Simscape %.1f V, equations %.1f V. RMS difference %.2f V\n', ...
    max(out.vds.Data), max(out.vds_eq.Data), rms_V);
figure;  plot(out.vds.Time*1e6, out.vds.Data, out.vds_eq.Time*1e6, out.vds_eq.Data, '--');
xlabel('Time (\mus)');  ylabel('V_{DS} (V)');  legend('Simscape', 'equations');  grid on;

%% Step 9: fault - the reset diode breaks open at 12 us
lh = get_param([mdl '/D_reset'], 'LineHandles');
delete_line(lh.LConn(1));                        % cut the wire from the meter to D_reset
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_fault'], ...
    'Orientation', 'up', 'Position', pos(800, 155, 40, 40), ...
    'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
wire('I_rst_meter/RConn 2', 'S_fault/LConn 2');
wire('S_fault/RConn 1', 'D_reset/LConn 1');
add_block('simulink/Sources/Step', [mdl '/Fault'], 'Time', '12e-6', ...
    'Before', '1', 'After', '0', 'Position', pos(650, 110, 30, 30));
add_block('nesl_utility/Simulink-PS Converter', [mdl '/S2PS_fault'], 'Position', pos(720, 115, 20, 20));
wire('Fault/1', 'S2PS_fault/1');
wire('S2PS_fault/RConn 1', 'S_fault/LConn 1');   % 1 = switch closed, 0 = open
out = sim(mdl);
for k = 1:2
    fprintf('Cycle %d: peak V_DS %.0f V, peak reset current %.2f A\n', k, ...
        peak(out.vds, (k-1)*10e-6, k*10e-6), peak(out.irst, (k-1)*10e-6 + 4e-6, k*10e-6));
end

%% Step 10: turn the transformer and its diode into your own masked block; 4-channel Scope
names = {'T1', 'I_rst_meter', 'S_fault', 'D_reset'};
h = cellfun(@(b) get_param([mdl '/' b], 'Handle'), names);
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'Reset_Transformer');
xfmr = [mdl '/Reset_Transformer'];
ports = {'rail', 'primary', 'fault', 'drain', 'I_out', 'return'};    % names for Conn1..Conn6
for k = 1:6, set_param(sprintf('%s/Conn%d', xfmr, k), 'Name', ports{k}); end
set_param(xfmr, 'Position', pos(800, 170, 110, 150));        % tidy spot for the new block
lh = get_param(xfmr, 'LineHandles');
Simulink.BlockDiagram.routeLine([lh.LConn lh.RConn]);        % redraw its wires neatly
m = Simulink.Mask.create(xfmr);                  % same as Ctrl+M
par = {'n', 'Turns ratio N_p/N_r', '1';  'L_m_uH', 'Magnetizing inductance [uH]', '710'; ...
       'L_lk_uH', 'Leakage inductance [uH]', '1';  'V_f', 'Forward voltage of the diode [V]', '0.9'};
for k = 1:4
    m.addParameter('Type', 'edit', 'Name', par{k,1}, 'Prompt', par{k,2}, 'Value', par{k,3});
end
m.Initialization = 'L_m = L_m_uH*1e-6;  L_r = L_m/n^2;  k = sqrt(1 - L_lk_uH/L_m_uH);';
set_param([xfmr '/T1'], 'L1', 'L_m', 'L2', 'L_r', 'k', 'k');      % inside the block, use the names
set_param([xfmr '/D_reset'], 'Vf', 'V_f');
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
wire('Gate/1', 'Scope/2');  wire('PS_R/1', 'Scope/3');  wire('I_mag/1', 'Scope/4');
titles = {'CH1 V_DS [V]', 'CH2 V_GS [V]', 'CH3 I_reset [A]', 'CH4 I_mag [A]'};
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = titles{k};  cfg.ShowGrid = true;  end
out = sim(mdl);
open_system([mdl '/Scope']);
save_system(mdl);                                % saves trw_handson.slx in this folder
fprintf('With your block: healthy peak %.0f V, peak after the fault %.0f V\n', ...
    peak(out.vds, 0, 10e-6), peak(out.vds, 10e-6, 20e-6));
% Try it: set_param([mdl '/Fault'], 'Time', '1'), change L_lk_uH and run again.
