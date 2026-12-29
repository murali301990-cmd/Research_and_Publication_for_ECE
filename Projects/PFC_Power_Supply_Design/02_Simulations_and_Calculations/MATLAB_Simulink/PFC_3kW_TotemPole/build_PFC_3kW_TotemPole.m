function r = build_PFC_3kW_TotemPole()
%BUILD_PFC_3KW_TOTEMPOLE  3 kW bridgeless totem-pole PFC, 180-264 V AC to 400 V DC.
%   Creates PFC_3kW_TotemPole.slx next to this file, runs it, prints the hand
%   values next to the two models, saves PFC_3kW_TotemPole_waveforms.png and opens a
%   4-channel Scope.
%
%   The masked block PFC_Cell holds two models of the same converter:
%     Behavioral_Simulink : energy balance of the bus capacitor, no switching
%     Physical_Simscape   : Simscape Electrical switches at 100 kHz, with both control loops
%   The Scope overlays them, so a mistake shows up as two different traces.
%   To build it by mouse, step by step, follow PFC_3kW_TotemPole_HandsOn_RevA.html.
%
%   Needs Simulink, Simscape and Simscape Electrical (tested in R2026b).
%   Re-running overwrites the .slx.

mdl     = 'PFC_3kW_TotemPole';
here    = fileparts(mfilename('fullpath'));
t_fault = 0.1;       % fault_cmd steps 0 -> 1 here, at a zero crossing of the line
t_stop  = 0.2;

load_system('simulink'); load_system('ee_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');   % the old .slx is about to be overwritten
new_system(mdl);
warning(ws);

cell_ = [mdl '/PFC_Cell'];
add_block('built-in/Subsystem', cell_, 'Position', [220 80 400 400]);
buildBehavioral([cell_ '/Behavioral_Simulink']);
buildPhysical([cell_ '/Physical_Simscape']);
blk(cell_, 'simulink/Sources/In1', 'fault_cmd', at(40, 200, 30, 14));
set_param([cell_ '/Behavioral_Simulink'], 'Position', at(200, 60, 180, 120));
set_param([cell_ '/Physical_Simscape'], 'Position', at(200, 260, 180, 120));
models = {'Behavioral_Simulink', 'Physical_Simscape'};  suffix = {'_beh', '_ee'};
names = {'v_ac', 'i_L', 'V_bus', 'P_ref'};
for k = 1:2, sig(cell_, 'fault_cmd/1', [models{k} '/1']); end
for j = 1:4
    for k = 1:2
        blk(cell_, 'simulink/Sinks/Out1', [names{j} suffix{k}], at(500, 40 + 200*(k-1) + 32*j, 30, 14));
        set_param([cell_ '/' names{j} suffix{k}], 'Port', num2str(2*j - 2 + k));
        sig(cell_, sprintf('%s/%d', models{k}, j), [names{j} suffix{k} '/1']);
    end
end
createMask(cell_);

%% top level: fault step, scope, log
blk(mdl, 'simulink/Sources/Step', 'Fault_Step', at(80, 225, 40, 30), 'Time', num2str(t_fault), 'SampleTime', '0');
sig(mdl, 'Fault_Step/1', 'PFC_Cell/1');
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', at(640, 90, 50, 300));
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
for k = 1:4
    m = sprintf('Mux_%d', k);
    blk(mdl, 'simulink/Signal Routing/Mux', m, at(540, 75*k + 20, 5, 40), 'Inputs', '2');
    a = sig(mdl, sprintf('PFC_Cell/%d', 2*k), [m '/1']);      % Simscape first, the equations on top
    b = sig(mdl, sprintf('PFC_Cell/%d', 2*k-1), [m '/2']);
    set_param(a, 'Name', 'Simscape');  set_param(b, 'Name', 'Equations');
    sig(mdl, [m '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', at(540, 480, 5, 130), 'Inputs', '8');
for k = 1:8, sig(mdl, sprintf('PFC_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', at(600, 530, 80, 30), 'VariableName', 'pfc', 'SaveFormat', 'Timeseries');
sig(mdl, 'Mux_log/1', 'Log/1');
set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '2e-7', 'RelTol', '1e-6', 'ReturnWorkspaceOutputs', 'on');
titles = {'CH1  v_ac', 'CH2  i_L', 'CH3  V_bus', 'CH4  P_ref'};  units = {'V', 'A', 'V', 'W'};
cfg.TimeSpan = num2str(t_stop);
cfg.OpenAtSimulationStart = true;
cfg.AxesScaling = 'Auto';
for k = 1:4
    cfg.ActiveDisplay = k;
    cfg.Title = titles{k};  cfg.YLabel = units{k};  cfg.ShowGrid = true;  cfg.ShowLegend = true;
end
save_system(mdl, fullfile(here, [mdl '.slx']));
open_system(mdl);

%% simulate, check against hand values, plot
out = sim(mdl);
r = evaluate(out.pfc, t_fault, cell_);
plotWaveforms(r, t_fault, get_param(cell_, 'fault_mode'), fullfile(here, 'PFC_3kW_TotemPole_waveforms.png'));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildBehavioral(sys)
% One state, the energy of the bus capacitor: E = C V_bus^2 / 2.
%   dE/dt = p_in - p_load,   p_in = P_ref (1 - cos 2wt),   p_load = V_bus^2 G_load
%   P_ref = the PI voltage loop, sampled at the zero crossings, 0 while the over-voltage protection is active
%   i_L   = P_ref sqrt(2)/V_ac sin wt   (no 100 kHz ripple, no losses)
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
[A, G, X, K, RL, ZH, DI, SAT, IN] = libs();
SW = 'simulink/Sources/Sine Wave';
add('simulink/Sources/In1', 'fault', at(40, 433, 30, 14));
add(K,   'V_set',    at(40, 45, 40, 30), 'Value', 'V_o');
add(A,   'error',    at(130, 55, 20, 70), 'Inputs', '+-');
add(G,   'Kp',       at(200, 45, 50, 30), 'Gain', 'Kp_v');
add(DI,  'Ki',       at(205, 100, 40, 40), 'gainval', 'Ki_v', 'SampleTime', 'T_v', 'InitialCondition', 'P_o');
add(A,   'P_cmd',    at(310, 60, 20, 70));
add(SAT, 'P_limit',  at(370, 80, 30, 30), 'UpperLimit', 'P_max', 'LowerLimit', '0');
add(X,   'P_ref',    at(450, 80, 30, 50));
add(X,   'p_in',     at(560, 90, 30, 50));
add(K,   'one',      at(390, 190, 30, 30), 'Value', '1');
add(SW,  'cos_2wt',  at(390, 250, 40, 30), 'Amplitude', '1', 'Frequency', '4*pi*f_line', 'Phase', 'pi/2');
add(A,   'shape',    at(480, 195, 20, 80), 'Inputs', '+-');
add(A,   'p_C',      at(640, 100, 20, 70), 'Inputs', '+-');
add(IN,  'Energy',   at(700, 120, 30, 30), 'InitialCondition', 'C*V_o^2/2');
add(G,   'two_by_C', at(770, 120, 70, 30), 'Gain', '2/C');
add('simulink/Math Operations/Sqrt', 'V_bus', at(880, 120, 30, 30));
add(RL,  'OVP',      at(400, 330, 40, 30), 'OnSwitchValue', 'V_ovp', 'OffSwitchValue', 'V_ovp - 20', 'OnOutputValue', '0', 'OffOutputValue', '1');
add(G,   'G_drop',   at(560, 425, 70, 30), 'Gain', '-0.9*F_load_en*P_o/V_o^2');
add(K,   'G_full',   at(560, 370, 70, 30), 'Value', 'P_o/V_o^2');
add(A,   'G_load',   at(690, 375, 20, 70));
add(X,   'p_load',   at(770, 340, 30, 50), 'Orientation', 'left');
add(ZH,  'Sample',   at(560, 520, 40, 34), 'SampleTime', 'T_v', 'Orientation', 'left');
add(SW,  'sin_wt',   at(700, 620, 40, 30), 'Amplitude', '1', 'Frequency', '2*pi*f_line');
add(G,   'v_peak',   at(800, 620, 70, 30), 'Gain', 'V_ac*sqrt(2)');
add(G,   'i_per_W',  at(800, 680, 70, 30), 'Gain', 'sqrt(2)/V_ac');
add(X,   'i_L',      at(920, 690, 30, 50));
c = {'V_set','error/1'; 'Sample','error/2'; 'error','Kp/1'; 'error','Ki/1'; 'Kp','P_cmd/1'; 'Ki','P_cmd/2'; ...
     'P_cmd','P_limit/1'; 'P_limit','P_ref/1'; 'OVP','P_ref/2'; 'P_ref','p_in/1'; 'one','shape/1'; 'cos_2wt','shape/2'; ...
     'shape','p_in/2'; 'p_in','p_C/1'; 'p_load','p_C/2'; 'p_C','Energy/1'; 'Energy','two_by_C/1'; 'two_by_C','V_bus/1'; ...
     'two_by_C','p_load/1'; 'G_load','p_load/2'; 'G_full','G_load/1'; 'G_drop','G_load/2'; 'fault','G_drop/1'; ...
     'V_bus','Sample/1'; 'V_bus','OVP/1'; 'sin_wt','v_peak/1'; 'sin_wt','i_per_W/1'; 'i_per_W','i_L/1'; 'P_ref','i_L/2'};
for j = 1:size(c, 1), sig(sys, [c{j,1} '/1'], c{j,2}); end
o = {'v_ac_out', 'v_peak'; 'i_L_out', 'i_L'; 'V_bus_out', 'V_bus'; 'P_ref_out', 'P_ref'};
for j = 1:4
    add('simulink/Sinks/Out1', o{j,1}, at(1050, 560 + 50*j, 30, 14));
    sig(sys, [o{j,2} '/1'], [o{j,1} '/1']);
end
end

% ------------------------------------------------------------------------
function buildPhysical(sys)
% Same blocks as in the guide. New here: the 90 % part of the load sits behind a switch, and the gate
% signals of the slow leg can be delayed. fault_cmd operates both.
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
[A, G, X, K, RL, ZH, DI, SAT, IN, UD] = libs();
NL = newline;
MOS = find_system(['ee_lib/Semiconductors &' NL 'Converters'], 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^MOSFET\s*\(Ideal');
MOS = MOS{1};
IS = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];  VS = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
S2P = 'nesl_utility/Simulink-PS Converter';  P2S = 'nesl_utility/PS-Simulink Converter';
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';
RES = 'ee_lib/Passive/Resistor';
off = {'Goff', '1e-7', 'diode_Goff', '1e-7'};
fast = [{'Rds', 'R_fast', 'Vth', '6', 'diode_Vf', '3', 'diode_Ron', '0.02'} off];
slow = [{'Rds', 'R_slow', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.005'} off];

% power stage
add('ee_lib/Sources/Voltage Source', 'V_ac', at(60, 300, 40, 40), 'Orientation', 'down', ...
    'ac_voltage', 'V_ac*sqrt(2)', 'ac_frequency', 'f_line');
add(IS, 'I_L_meter', at(170, 235, 40, 40));
add('ee_lib/Passive/Inductor', 'L1', at(290, 245, 50, 20), 'l', 'L', 'r', 'R_L');
add(MOS, 'Q1', at(480, 120, 40, 50), fast{:});  add(MOS, 'Q2', at(480, 380, 40, 50), fast{:});
add(MOS, 'Q3', at(720, 120, 40, 50), slow{:});  add(MOS, 'Q4', at(720, 380, 40, 50), slow{:});
add('ee_lib/Passive/Capacitor', 'C_bus', at(900, 250, 20, 40), 'Orientation', 'down', 'c', 'C', 'r', 'ESR', ...
    'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_o');
add(RES, 'R_load_10', at(1000, 250, 20, 40), 'Orientation', 'down', 'R', '10*V_o^2/P_o');
add('ee_lib/Switches & Breakers/SPST Switch', 'Load_switch', at(1110, 210, 40, 40), 'Orientation', 'down', ...
    'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
add(RES, 'R_load_90', at(1120, 290, 20, 40), 'Orientation', 'down', 'R', 'V_o^2/(0.9*P_o)');
add(VS, 'V_bus_meter', at(1260, 245, 40, 50));  add(VS, 'V_ac_meter', at(170, 390, 40, 50));
add(['ee_lib/Connectors &' NL 'References/Electrical Reference'], 'GND', at(885, 540, 30, 30));
add('nesl_utility/Solver Configuration', 'Solver', at(960, 540, 60, 30));
w = {'V_ac','L1','I_L_meter','L1';  'I_L_meter','R2','L1','L1';  'L1','R1','Q1','R2';  'Q1','R2','Q2','R1'; ...
     'Q3','R2','Q4','R1';  'V_ac','R1','Q4','R1';  'Q1','R1','Q3','R1';  'Q3','R1','C_bus','L1'; ...
     'C_bus','L1','R_load_10','L1';  'R_load_10','L1','Load_switch','L2';  'Load_switch','R1','R_load_90','L1'; ...
     'Load_switch','L2','V_bus_meter','L1';  'Q2','R2','Q4','R2';  'Q4','R2','C_bus','R1'; ...
     'C_bus','R1','R_load_10','R1';  'R_load_10','R1','R_load_90','R1';  'R_load_90','R1','V_bus_meter','R2'; ...
     'C_bus','R1','GND','L1';  'C_bus','R1','Solver','R1';  'V_ac','L1','V_ac_meter','L1';  'V_ac','R1','V_ac_meter','R2'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end
gx = {[380 135], [380 395], [620 135], [620 395]};
for k = 1:4
    n = num2str(k);
    add(FR, ['At_g' n], at(gx{k}(1) - 80, gx{k}(2) - 2, 40, 24), 'GotoTag', ['g' n]);
    add(S2P, ['S2PS_' n], at(gx{k}(1), gx{k}(2), 20, 20));
    sig(sys, ['At_g' n '/1'], ['S2PS_' n '/1']);
    wire(sys, ['S2PS_' n], 'R1', ['Q' n], 'L1');
end
m = {'v', 'V_ac_meter', 'V', 250, 480;  'i', 'I_L_meter', 'A', 250, 170;  'vo', 'V_bus_meter', 'V', 1340, 330};
for j = 1:3
    add(P2S, ['PS_' m{j,1}], at(m{j,4}, m{j,5}, 30, 20), 'Unit', m{j,3});
    add(GO, ['To_' m{j,1}], at(m{j,4} + 70, m{j,5} - 2, 50, 24), 'GotoTag', m{j,1});
    wire(sys, m{j,2}, 'R1', ['PS_' m{j,1}], 'L1');
    sig(sys, ['PS_' m{j,1} '/1'], ['To_' m{j,1} '/1']);
end

% voltage loop, line voltage feed-forward and over-voltage protection
add(FR, 'In_vo', at(40, 688, 50, 24), 'GotoTag', 'vo');
add(UD, 'Sample_vo', at(120, 683, 40, 34), 'SampleTime', 'T_sw', 'InitialCondition', 'V_o');
add(ZH, 'Hold_vo', at(180, 683, 40, 34), 'SampleTime', 'T_v');
add(K,  'V_set', at(130, 625, 40, 30), 'Value', 'V_o');
add(A,  'vo_error', at(240, 635, 20, 70), 'Inputs', '+-');
add(G,  'Kp_v', at(320, 625, 50, 30), 'Gain', 'Kp_v');
add(DI, 'Ki_v', at(325, 680, 40, 40), 'gainval', 'Ki_v', 'SampleTime', 'T_v', 'InitialCondition', 'P_o');
add(A,  'P_cmd', at(430, 640, 20, 70));
add(SAT, 'P_limit', at(500, 660, 30, 30), 'UpperLimit', 'P_max', 'LowerLimit', '0');
add(RL, 'OVP', at(500, 575, 40, 30), 'OnSwitchValue', 'V_ovp', 'OffSwitchValue', 'V_ovp - 20', 'OnOutputValue', '0', 'OffOutputValue', '1');
add(X,  'P_ref', at(620, 640, 30, 50));
add(X,  'g', at(810, 660, 30, 60), 'Inputs', '*/');
add(GO, 'To_g', at(890, 678, 50, 24), 'GotoTag', 'g');
add(X,  'v_sq', at(240, 805, 30, 40));
for k = 1:2
    n = num2str(k);  x = 200*(k - 1);
    add(A,  ['lag' n '_in'], at(320 + x, 805, 20, 50), 'Inputs', '+-');
    add(G,  ['lag' n '_w'], at(370 + x, 815, 40, 30), 'Gain', '62.8');
    add(IN, ['lag' n], at(440 + x, 815, 30, 30), 'InitialCondition', 'V_ac^2');
end
add(ZH, 'Sample_V2', at(710, 813, 40, 34), 'SampleTime', 'T_v');

% current loop, polarity, PWM
add(FR, 'In_v', at(40, 1160, 50, 24), 'GotoTag', 'v');   add(UD, 'Sample_v', at(130, 1155, 40, 34), 'SampleTime', 'T_sw');
add(FR, 'In_i', at(40, 1060, 50, 24), 'GotoTag', 'i');   add(UD, 'Sample_i', at(130, 1055, 40, 34), 'SampleTime', 'T_sw');
add(FR, 'In_g', at(130, 943, 50, 24), 'GotoTag', 'g');
add(X,  'i_ref', at(240, 950, 30, 50));
add(A,  'i_error', at(330, 965, 20, 60), 'Inputs', '+-');
add(G,  'Kp_i', at(400, 950, 50, 30), 'Gain', 'Kp_i');
add(DI, 'Ki_i', at(405, 1010, 40, 40), 'gainval', 'Ki_i', 'SampleTime', 'T_sw');
add(A,  'v_mid', at(520, 960, 20, 110), 'Inputs', '--+');
add(G,  'by_Vo', at(580, 1000, 60, 30), 'Gain', '1/V_o');
g = {'OnOutputValue', '15', 'OffOutputValue', '0'};  ng = {'OnOutputValue', '0', 'OffOutputValue', '15'};
add(RL, 'Gate_4', at(400, 1140, 40, 30), 'OnSwitchValue', 'pause_V', 'OffSwitchValue', 'pause_V', g{:});
add(RL, 'Gate_3', at(400, 1210, 40, 30), 'OnSwitchValue', '-pause_V', 'OffSwitchValue', '-pause_V', ng{:});
add(G,  'negative', at(560, 1210, 50, 30), 'Gain', '1/15');
add(A,  'd_high', at(700, 1005, 20, 60));
add(SAT, 'd_limit', at(760, 1020, 30, 30), 'UpperLimit', '1', 'LowerLimit', '0');
add(['simulink/Sources/Repeating' NL 'Sequence'], 'Carrier', at(755, 1090, 40, 30), 'rep_seq_t', '[0 T_sw/2 T_sw]', 'rep_seq_y', '[0 1 0]');
add(A,  'compare', at(840, 1025, 20, 80), 'Inputs', '+-');
add(RL, 'PWM_1', at(910, 1010, 40, 30), 'OnSwitchValue', '0.01', 'OffSwitchValue', '0.01', g{:});
add(RL, 'PWM_2', at(910, 1090, 40, 30), 'OnSwitchValue', '-0.01', 'OffSwitchValue', '-0.01', ng{:});
add(A,  'slow_on', at(560, 1140, 20, 50));
add(G,  'enable', at(620, 1150, 50, 30), 'Gain', '1/15');
add(X,  'Gate_1', at(1010, 1010, 30, 40));  add(X, 'Gate_2', at(1010, 1090, 30, 40));
gy = [1018 1098];
for k = 1:2, add(GO, sprintf('To_g%d', k), at(1110, gy(k), 50, 24), 'GotoTag', sprintf('g%d', k)); end

% faults: the load switch opens, or the slow leg takes its delayed gate signals
add('simulink/Sources/In1', 'fault', at(940, 1303, 30, 14));
add(G,  'late', at(1010, 1295, 60, 30), 'Gain', 'F_late_en');
add(G,  'drop', at(1010, 1360, 60, 30), 'Gain', 'F_load_en');
add(K,  'one', at(1010, 1420, 30, 30), 'Value', '1');
add(A,  'closed', at(1110, 1370, 20, 70), 'Inputs', '-+');
add(GO, 'To_load', at(1170, 1393, 50, 24), 'GotoTag', 'load');
add(FR, 'At_load', at(960, 175, 50, 24), 'GotoTag', 'load');
add(S2P, 'S2PS_load', at(1050, 177, 20, 20));
sig(sys, 'At_load/1', 'S2PS_load/1');  wire(sys, 'S2PS_load', 'R1', 'Load_switch', 'L1');
for k = [4 3]
    n = num2str(k);  y = 1150 + 70*(4 - k);
    add('simulink/Continuous/Transport Delay', ['Delay_' n], at(740, y + 20, 40, 30), 'DelayTime', 'T_late');
    add('simulink/Signal Routing/Switch', ['Pick_' n], at(1110, y, 30, 50), 'Criteria', 'u2 > Threshold', 'Threshold', '0.5');
    add(GO, ['To_g' n], at(1180, y + 13, 50, 24), 'GotoTag', ['g' n]);
    sig(sys, ['Gate_' n '/1'], ['Delay_' n '/1']);  sig(sys, ['Delay_' n '/1'], ['Pick_' n '/1']);
    sig(sys, 'late/1', ['Pick_' n '/2']);           sig(sys, ['Gate_' n '/1'], ['Pick_' n '/3']);
    sig(sys, ['Pick_' n '/1'], ['To_g' n '/1']);
end
c = {'In_vo','Sample_vo/1'; 'Sample_vo','Hold_vo/1'; 'Sample_vo','OVP/1'; 'V_set','vo_error/1'; 'Hold_vo','vo_error/2'; ...
     'vo_error','Kp_v/1'; 'vo_error','Ki_v/1'; 'Kp_v','P_cmd/1'; 'Ki_v','P_cmd/2'; 'P_cmd','P_limit/1'; ...
     'OVP','P_ref/1'; 'P_limit','P_ref/2'; 'P_ref','g/1'; 'Sample_V2','g/2'; 'g','To_g/1'; ...
     'In_v','Sample_v/1'; 'In_i','Sample_i/1'; 'Sample_v','v_sq/1'; 'Sample_v','v_sq/2'; ...
     'v_sq','lag1_in/1'; 'lag1','lag1_in/2'; 'lag1_in','lag1_w/1'; 'lag1_w','lag1/1'; ...
     'lag1','lag2_in/1'; 'lag2','lag2_in/2'; 'lag2_in','lag2_w/1'; 'lag2_w','lag2/1'; 'lag2','Sample_V2/1'; ...
     'In_g','i_ref/1'; 'Sample_v','i_ref/2'; 'i_ref','i_error/1'; 'Sample_i','i_error/2'; ...
     'i_error','Kp_i/1'; 'i_error','Ki_i/1'; 'Kp_i','v_mid/1'; 'Ki_i','v_mid/2'; 'Sample_v','v_mid/3'; 'v_mid','by_Vo/1'; ...
     'Sample_v','Gate_4/1'; 'Sample_v','Gate_3/1'; 'Gate_3','negative/1'; 'by_Vo','d_high/1'; 'negative','d_high/2'; ...
     'd_high','d_limit/1'; 'd_limit','compare/1'; 'Carrier','compare/2'; 'compare','PWM_1/1'; 'compare','PWM_2/1'; ...
     'Gate_4','slow_on/1'; 'Gate_3','slow_on/2'; 'slow_on','enable/1'; 'PWM_1','Gate_1/1'; 'enable','Gate_1/2'; ...
     'PWM_2','Gate_2/1'; 'enable','Gate_2/2'; 'Gate_1','To_g1/1'; 'Gate_2','To_g2/1'; ...
     'fault','late/1'; 'fault','drop/1'; 'drop','closed/1'; 'one','closed/2'; 'closed','To_load/1'};
for j = 1:size(c, 1), sig(sys, [c{j,1} '/1'], c{j,2}); end
o = {'v_ac_out', 'v'; 'i_L_out', 'i'; 'V_bus_out', 'vo'};
for j = 1:3
    add(FR, ['Out_' o{j,2}], at(1420, 95 + 50*j, 50, 24), 'GotoTag', o{j,2});
    add('simulink/Sinks/Out1', o{j,1}, at(1540, 100 + 50*j, 30, 14));
    sig(sys, ['Out_' o{j,2} '/1'], [o{j,1} '/1']);
end
add('simulink/Sinks/Out1', 'P_ref_out', at(900, 620, 30, 14));
sig(sys, 'P_ref/1', 'P_ref_out/1');
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = '3 kW totem-pole PFC';
m.Description = ['Bridgeless totem-pole boost PFC with average current control, as an energy balance and as a ' ...
    'switching Simscape circuit. fault_cmd = 1 applies the chosen fault.'];
groups = {'gLine', 'Line and output'; 'gStage', 'Power stage'; 'gCtrl', 'Control'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_ac',         'Line voltage V_ac [V rms]',                     '230',   'gLine'
  'f_line',       'Line frequency f_line [Hz]',                    '50',    'gLine'
  'V_o',          'Bus voltage V_o [V]',                           '400',   'gLine'
  'P_o',          'Output power P_o [W]',                          '3000',  'gLine'
  'f_sw_kHz',     'Switching frequency f_sw [kHz]',                '100',   'gStage'
  'L_uH',         'Choke L [uH]',                                  '150',   'gStage'
  'R_L_mOhm',     'Choke resistance R_L [mOhm]',                   '20',    'gStage'
  'C_uF',         'Bus capacitor C [uF]',                          '1100',  'gStage'
  'ESR_mOhm',     'Bus capacitor series resistance [mOhm]',        '50',    'gStage'
  'R_fast_mOhm',  'Fast switch on-resistance [mOhm]',              '40',    'gStage'
  'R_slow_mOhm',  'Slow switch on-resistance [mOhm]',              '20',    'gStage'
  'f_ci_kHz',     'Current loop crossover [kHz]',                  '6',     'gCtrl'
  'Kp_v',         'Voltage loop gain K_pv [W/V]',                  '22',    'gCtrl'
  'T_iv_ms',      'Voltage loop integral time T_iv [ms]',          '50',    'gCtrl'
  'P_max',        'Power limit P_max [W]',                         '4000',  'gCtrl'
  'V_ovp',        'Over-voltage protection V_ovp [V]',             '430',   'gCtrl'
  'pause_V',      'Pause of all switches below |v_ac| = [V]',      '10',    'gCtrl'
  'late_us',      'Fault: delay of the slow leg [us]',             '20',    'gFault'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'Load drops to 10 %', 'Slow leg late'}, ...
    'Value', 'Load drops to 10 %', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'T_sw = 1e-3/f_sw_kHz;  T_v = 1/(2*f_line);  T_late = late_us*1e-6;', ...
  'L = L_uH*1e-6;  R_L = R_L_mOhm*1e-3;  C = C_uF*1e-6;  ESR = ESR_mOhm*1e-3;', ...
  'R_fast = R_fast_mOhm*1e-3;  R_slow = R_slow_mOhm*1e-3;', ...
  'Kp_i = 2*pi*f_ci_kHz*1e3*L;  Ki_i = Kp_i*2*pi*f_ci_kHz*1e3/10;  Ki_v = Kp_v/(T_iv_ms*1e-3);', ...
  'F_load_en = double(fault_mode == 2);  F_late_en = double(fault_mode == 3);', ...
  'assert(V_o > V_ac*sqrt(2), ''A boost PFC needs a bus voltage above the line peak.'');', ...
  'assert(V_ovp > V_o + 15, ''V_ovp must be above the bus ripple.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, cell_)
% Hand values from the mask, next to what each model gives in the last healthy line cycle.
p = @(name) str2double(get_param(cell_, name));
Vac = p('V_ac');  P = p('P_o');  Vo = p('V_o');  C = p('C_uF')*1e-6;  fl = p('f_line');  Tl = 1/fl;
t = ts.Time;  d = squeeze(ts.Data);  if size(d, 1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu, :);
r.t = t;  r.v = d(:, 1:2);  r.i = d(:, 3:4);  r.vo = d(:, 5:6);  r.P = d(:, 7:8);
k = t >= t_fault - Tl & t < t_fault;  a = t >= t_fault;
avg = @(y) trapz(t(k), y(k))/(max(t(k)) - min(t(k)));
D1 = 1 - sqrt(2)*Vac/Vo;  dI = sqrt(2)*Vac*D1/(p('L_uH')*1e-6*p('f_sw_kHz')*1e3);   % ripple at the line peak
hand = [P/Vac; sqrt(2)*P/Vac + dI/2; 1; Vo; P/(2*pi*fl*C*Vo); nan];
if strcmp(get_param(cell_, 'fault_mode'), 'Load drops to 10 %'), hand(6) = p('V_ovp'); end
meas = zeros(6, 2);
for j = 1:2
    Irms = sqrt(avg(r.i(:, j).^2));
    meas(:, j) = [Irms; max(r.i(k, j)); avg(r.v(:, j).*r.i(:, j))/(sqrt(avg(r.v(:, j).^2))*Irms); ...
        avg(r.vo(:, j)); max(r.vo(k, j)) - min(r.vo(k, j)); max(r.vo(a, j))];
end
names = {'line current [A rms]'; 'highest choke current [A]'; 'power factor'; 'average bus voltage [V]'; ...
         'bus ripple [V peak to peak]'; 'highest bus voltage, with fault [V]'};
r.table = table(names, hand, meas(:, 1), meas(:, 2), 'VariableNames', {'quantity', 'hand', 'equations', 'Simscape'});
r.rms_diff_pct = 100*sqrt(avg((r.vo(:, 1) - r.vo(:, 2)).^2))/Vo;
fprintf('\n3 kW totem-pole PFC: hand values against the two models\n%-38s %9s %10s %9s\n', 'quantity', 'hand', 'equations', 'Simscape');
for j = 1:6, fprintf('%-38s %9.3f %10.3f %9.3f\n', names{j}, hand(j), meas(j, 1), meas(j, 2)); end
fprintf('Bus voltage, rms difference between the models before the fault: %.2f %% of V_o\n', r.rms_diff_pct);
fprintf('Highest choke current after the fault: %.1f A\n', max(abs(r.i(a, 2))));
if r.rms_diff_pct > 1
    warning('PFC:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.v, r.i, r.vo, r.P};
label = {'CH1 v_{ac} (V)', 'CH2 i_L (A)', 'CH3 V_{bus} (V)', 'CH4 P_{ref} (W)'};
tg = (0.04:2e-6:r.t(end)).';
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, tg*1e3, interp1(r.t, data{k}(:, 2), tg), tg*1e3, interp1(r.t, data{k}(:, 1), tg), '--', 'LineWidth', 1.1);
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [tg(1) tg(end)]*1e3);  xline(ax, t_fault*1e3, ':', 'fault');
    if k == 1, legend(ax, h, {'Simscape', 'Equations'}, 'Location', 'northwest', 'Orientation', 'horizontal'); end
end
xlabel(tl, 'Time (ms)');
title(tl, sprintf('3 kW totem-pole PFC: healthy to %g ms, then "%s"', t_fault*1e3, fault_name), 'Interpreter', 'none');
exportgraphics(fig, file, 'Resolution', 150);
close(fig);
end

% ------------------------------------------------------------------------
function [A, G, X, K, RL, ZH, DI, SAT, IN, UD] = libs()
M = 'simulink/Math Operations/';
A = [M 'Add'];  G = [M 'Gain'];  X = [M 'Product'];  K = 'simulink/Sources/Constant';
RL = 'simulink/Discontinuities/Relay';  SAT = 'simulink/Discontinuities/Saturation';
ZH = 'simulink/Discrete/Zero-Order Hold';  DI = 'simulink/Discrete/Discrete-Time Integrator';
UD = 'simulink/Discrete/Unit Delay';  IN = 'simulink/Continuous/Integrator';
end

function p = at(x, y, w, h)
p = [x y x+w y+h];
end

function blk(sys, lib, name, p, varargin)
add_block(lib, [sys '/' name], 'Position', p, varargin{:});
end

function h = sig(sys, from, to)
h = add_line(sys, from, to, 'autorouting', 'smart');
end

function wire(sys, a, ka, b, kb)
% Physical connection. Port keys: L1, R2, ... (LConn or RConn, with its number).
add_line(sys, pport([sys '/' a], ka), pport([sys '/' b], kb), 'autorouting', 'smart');
end

function h = pport(block, key)
ph = get_param(block, 'PortHandles');
h = ph.([key(1) 'Conn'])(str2double(key(2:end)));
end
