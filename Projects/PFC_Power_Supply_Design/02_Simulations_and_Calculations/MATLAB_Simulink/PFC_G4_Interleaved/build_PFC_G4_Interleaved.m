function r = build_PFC_G4_Interleaved()
%BUILD_PFC_G4_INTERLEAVED  600 W boost PFC with two interleaved phases and active droop, 230 V AC to 400 V DC, 2 x 100 kHz.
%   Creates PFC_G4_Interleaved.slx next to this file, runs it, prints both models next to each other,
%   saves PFC_G4_Interleaved_waveforms.png and opens a 4-channel Scope.
%
%   The masked block Interleaved_PFC_Cell holds two models of the same converter:
%     Behavioral_Simulink : power balance of the bus capacitor, no switching
%     Physical_Simscape   : Simscape Electrical bridge, two chokes, MOSFETs and diodes, one capacitor, switching at f_sw
%   Both use the same voltage loop, multiplier and feed-forward. The Scope overlays them.
%   To build it by mouse, step by step, follow PFC_G4_Interleaved_HandsOn_RevA.pdf.
%
%   Needs Simulink, Simscape and Simscape Electrical (tested in R2026b). A run takes a few minutes.
%   Re-running overwrites the .slx.

mdl     = 'PFC_G4_Interleaved';
here    = fileparts(mfilename('fullpath'));
t_fault = 0.04;      % fault_cmd is 1 for 20 ms from here, a zero crossing of the line
t_stop  = 0.12;

load_system('simulink'); load_system('ee_lib'); load_system('fl_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');   % the old .slx is about to be overwritten
new_system(mdl);
warning(ws);

cell_ = [mdl '/Interleaved_PFC_Cell'];
add_block('built-in/Subsystem', cell_, 'Position', [220 80 400 400]);
buildBehavioral([cell_ '/Behavioral_Simulink']);
buildPhysical([cell_ '/Physical_Simscape']);
blk(cell_, 'simulink/Sources/In1', 'fault_cmd', at(40, 200, 30, 14));
set_param([cell_ '/Behavioral_Simulink'], 'Position', at(200, 60, 180, 120));
set_param([cell_ '/Physical_Simscape'], 'Position', at(200, 260, 180, 120));
models = {'Behavioral_Simulink', 'Physical_Simscape'};  suffix = {'_beh', '_ee'};
names = {'v_ac', 'i_choke_1', 'i_choke_2', 'V_bus'};
for k = 1:2, sig(cell_, 'fault_cmd/1', [models{k} '/1']); end
for j = 1:4
    for k = 1:2
        blk(cell_, 'simulink/Sinks/Out1', [names{j} suffix{k}], at(500, 40 + 200*(k-1) + 32*j, 30, 14));
        set_param([cell_ '/' names{j} suffix{k}], 'Port', num2str(2*j - 2 + k));
        sig(cell_, sprintf('%s/%d', models{k}, j), [names{j} suffix{k} '/1']);
    end
end
createMask(cell_);

%% top level: 20 ms fault pulse, scope, log
blk(mdl, 'simulink/Sources/Pulse Generator', 'Fault_Pulse', at(80, 225, 40, 30), 'Period', '1', 'PulseWidth', '2', 'PhaseDelay', num2str(t_fault));
sig(mdl, 'Fault_Pulse/1', 'Interleaved_PFC_Cell/1');
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', at(640, 90, 50, 300));
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
for k = 1:4
    m = sprintf('Mux_%d', k);
    blk(mdl, 'simulink/Signal Routing/Mux', m, at(540, 75*k + 20, 5, 40), 'Inputs', '2');
    a = sig(mdl, sprintf('Interleaved_PFC_Cell/%d', 2*k), [m '/1']);      % Simscape first, the equations on top
    b = sig(mdl, sprintf('Interleaved_PFC_Cell/%d', 2*k-1), [m '/2']);
    set_param(a, 'Name', 'Simscape');  set_param(b, 'Name', 'Equations');
    sig(mdl, [m '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', at(540, 480, 5, 130), 'Inputs', '8');
for k = 1:8, sig(mdl, sprintf('Interleaved_PFC_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', at(600, 530, 80, 30), 'VariableName', 'pfc', 'SaveFormat', 'Timeseries');
sig(mdl, 'Mux_log/1', 'Log/1');
set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '2e-7', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on');
titles = {'CH1  v_ac', 'CH2  i_choke_1', 'CH3  i_choke_2', 'CH4  V_bus'};  units = {'V', 'A', 'A', 'V'};
cfg.TimeSpan = num2str(t_stop);
cfg.OpenAtSimulationStart = true;
cfg.AxesScaling = 'Auto';
for k = 1:4
    cfg.ActiveDisplay = k;
    cfg.Title = titles{k};  cfg.YLabel = units{k};  cfg.ShowGrid = true;  cfg.ShowLegend = true;
end
save_system(mdl, fullfile(here, [mdl '.slx']));
open_system(mdl);

%% simulate, compare, plot
modes = {'Phase 2 fails', 'Mains lost', 'Load drops'};  r = struct();
for k = 3:-1:1                                    % the default fault runs last and stays on the Scope
    set_param(cell_, 'fault_mode', modes{k});
    out = sim(mdl);
    r = evaluate(out.pfc, t_fault, modes{k});
end
plotWaveforms(r, t_fault, modes{1}, fullfile(here, [mdl '_waveforms.png']));
save_system(mdl, fullfile(here, [mdl '.slx']));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildBehavioral(sys)
% The current loops are taken as perfect: every phase carries its share of the command g*|v|, limited to I_lim.
%   C V dV/dt = i (|v| (1 - V_D/V_o) - 2 V_f - 2 R_d i - R_ph i_1) - P_load,   i = i_1 + i_2,   R_ph = R_L + R_on d_avg
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  X = [M 'Product'];  K = 'simulink/Sources/Constant';
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  IN = 'simulink/Continuous/Integrator';
mains(sys);
voltageLoop(sys, 300);
sharing(sys, 660);
y = 1010;
add(FR, 'P_v', at(40, y + 3, 50, 24), 'GotoTag', 'v');  add([M 'Abs'], 'abs_v', at(120, y, 30, 30));
add(FR, 'P_en', at(400, y + 63, 50, 24), 'GotoTag', 'en');
add(X, 'i_2', at(480, y + 20, 30, 50));  add(A, 'i_both', at(560, y, 20, 60), 'Inputs', '++');
add(G, 'boost_diode', at(200, y - 80, 80, 30), 'Gain', '1 - V_D/V_o');  add(K, 'two_Vf', at(220, y - 35, 50, 30), 'Value', '2*V_f');
add(G, 'R_bridge', at(620, y - 60, 60, 30), 'Gain', '2*R_d');  add(G, 'R_phase', at(560, y - 110, 60, 30), 'Gain', 'R_ph');
add(A, 'v_left', at(760, y - 130, 20, 170), 'Inputs', '+---');
add(X, 'p_bus', at(830, y - 40, 30, 60));
add(K, 'P_full', at(620, y + 110, 50, 30), 'Value', 'P_o');
add(G, 'less', at(620, y + 170, 110, 30), 'Gain', 'F_load_en*P_o*(1 - P_low)');
add('simulink/Sources/In1', 'fault', at(40, y + 178, 30, 14));
add(A, 'P_load', at(780, y + 110, 20, 90), 'Inputs', '+-');
add(A, 'p_C', at(900, y - 20, 20, 90), 'Inputs', '+-');
add(X, 'i_C', at(960, y + 10, 30, 60), 'Inputs', '*/');
add(G, 'by_C', at(1020, y + 25, 50, 30), 'Gain', '1/C');
add(IN, 'V_bus', at(1100, y + 25, 30, 30), 'InitialCondition', 'V_start');
add(GO, 'To_vo', at(1180, y + 28, 50, 24), 'GotoTag', 'vo');
c = {'P_v/1','abs_v/1'; 'I_limit/1','i_2/1'; 'P_en/1','i_2/2'; 'I_limit/1','i_both/1'; 'i_2/1','i_both/2'; 'abs_v/1','boost_diode/1'; ...
     'boost_diode/1','v_left/1'; 'two_Vf/1','v_left/2'; 'I_limit/1','R_phase/1'; 'R_phase/1','v_left/3'; 'i_both/1','R_bridge/1'; 'R_bridge/1','v_left/4'; ...
     'v_left/1','p_bus/1'; 'i_both/1','p_bus/2'; 'p_bus/1','p_C/1'; 'P_full/1','P_load/1'; 'fault/1','less/1'; 'less/1','P_load/2'; 'P_load/1','p_C/2'; ...
     'p_C/1','i_C/1'; 'V_bus/1','i_C/2'; 'i_C/1','by_C/1'; 'by_C/1','V_bus/1'; 'V_bus/1','To_vo/1'; 'fault/1','lost/1'; 'fault/1','one_less/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
outputs(sys, {'I_limit/1', 'i_2/1'});
end

% ------------------------------------------------------------------------
function buildPhysical(sys)
% The circuit of the guide: one bridge, two boost phases with a current loop each, one bus capacitor. New here: a second load behind a switch.
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
NL = newline;
IM = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];  VM = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];  CPL = 'ee_lib/Passive/Constant Power Load';
MOS = find_system(['ee_lib/Semiconductors &' NL 'Converters'], 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^MOSFET\s*\(Ideal');
S2P = 'nesl_utility/Simulink-PS Converter';  P2S = 'nesl_utility/PS-Simulink Converter';
M = 'simulink/Math Operations/';  G = [M 'Gain'];  A = [M 'Add'];  K = 'simulink/Sources/Constant';
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  SAT = 'simulink/Discontinuities/Saturation';
RL = 'simulink/Discontinuities/Relay';  IN = 'simulink/Continuous/Integrator';
mains(sys);
add('simulink/Sources/In1', 'fault', at(40, 148, 30, 14));
sig(sys, 'fault/1', 'lost/1');
voltageLoop(sys, 300);
sharing(sys, 660);
sig(sys, 'fault/1', 'one_less/1');

% power stage
x = 1250;
add(FR, 'At_v', at(x - 120, 198, 50, 24), 'GotoTag', 'v');  add(S2P, 'S2PS_v', at(x - 40, 200, 20, 20), 'Unit', 'V');
add('fl_lib/Electrical/Electrical Sources/Controlled Voltage Source', 'V_ac', at(x + 20, 190, 40, 40));
d  = {'Orientation', 'up', 'Vf', 'V_f', 'Ron', 'R_d'};
xy = [180 120; 270 120; 180 290; 270 290];
for k = 1:4, add(DIO, sprintf('D%d', k), at(x + xy(k, 1), xy(k, 2), 30, 30), d{:}); end
for k = 1:2
    n = num2str(k);  dx = 170*(k - 1);  dy = 80*(k - 1);
    add('ee_lib/Passive/Inductor', ['L' n], at(x + 340, 70 + dy, 50, 20), 'l', 'L', 'r', 'R_L');
    add(IM, ['I_L' n], at(x + 430, 60 + dy, 40, 40));
    add(MOS{1}, ['Q' n], at(x + 560 + dx, 220, 40, 50), 'Rds', 'R_on', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
    add(DIO, ['D' num2str(4 + k)], at(x + 630 + dx, 72 + dy, 30, 30), 'Vf', 'V_D', 'Ron', 'R_bd');
    add(FR, ['At_q' n], at(x + 440 + dx, 340, 50, 24), 'GotoTag', ['q' n]);  add(S2P, ['S2PS_q' n], at(x + 510 + dx, 235, 20, 20));
    add(P2S, ['PS_iL' n], at(x + 510 + dx, 10, 30, 20), 'Unit', 'A');  add(GO, ['To_iL' n], at(x + 570 + dx, 8, 50, 24), 'GotoTag', ['iL' n]);
end
add('ee_lib/Passive/Capacitor', 'C_bus', at(x + 900, 215, 20, 40), 'Orientation', 'down', 'c', 'C', 'r', 'ESR', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_start');
add(CPL, 'Load_stays', at(x + 980, 215, 20, 40), 'Orientation', 'down', 'consumed_power', 'P_o*P_low');
add('ee_lib/Switches & Breakers/SPST Switch', 'S_load', at(x + 1070, 140, 40, 40), 'Orientation', 'down', 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
add(CPL, 'Load_drops', at(x + 1080, 225, 20, 40), 'Orientation', 'down', 'consumed_power', 'P_o*(1 - P_low)', 'min_supply_voltage', '20');
add(VM, 'V_meter', at(x + 1180, 205, 40, 50));
add(['ee_lib/Connectors &' NL 'References/Electrical Reference'], 'GND', at(x + 895, 400, 30, 30));
add('nesl_utility/Solver Configuration', 'Solver', at(x + 970, 400, 60, 30));
add(FR, 'At_f', at(x + 880, 48, 50, 24), 'GotoTag', 'keep');  add(S2P, 'S2PS_f', at(x + 970, 50, 20, 20));
w = {'S2PS_v','R1','V_ac','R1'; 'V_ac','L1','D1','L1'; 'D1','L1','D3','R1'; 'V_ac','R2','D2','L1'; 'D2','L1','D4','R1'; 'D1','R1','D2','R1'; 'D3','L1','D4','L1'; ...
     'D2','R1','L1','L1'; 'L1','R1','I_L1','L1'; 'I_L1','R2','Q1','R1'; 'Q1','R1','D5','L1'; 'D5','R1','C_bus','L1'; ...
     'D2','R1','L2','L1'; 'L2','R1','I_L2','L1'; 'I_L2','R2','Q2','R1'; 'Q2','R1','D6','L1'; 'D6','R1','C_bus','L1'; ...
     'C_bus','L1','Load_stays','L1'; 'Load_stays','L1','S_load','L2'; 'S_load','R1','Load_drops','L1'; 'S_load','L2','V_meter','L1'; ...
     'D4','L1','Q1','R2'; 'Q1','R2','Q2','R2'; 'Q2','R2','C_bus','R1'; 'C_bus','R1','Load_stays','R1'; 'Load_stays','R1','Load_drops','R1'; 'Load_drops','R1','V_meter','R2'; ...
     'C_bus','R1','GND','L1'; 'C_bus','R1','Solver','R1'; 'S2PS_q1','R1','Q1','L1'; 'S2PS_q2','R1','Q2','L1'; 'S2PS_f','R1','S_load','L1'; ...
     'I_L1','R1','PS_iL1','L1'; 'I_L2','R1','PS_iL2','L1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end
add(P2S, 'PS_vo', at(x + 1260, 300, 30, 20), 'Unit', 'V');  add(GO, 'To_vo', at(x + 1320, 298, 50, 24), 'GotoTag', 'vo');
wire(sys, 'V_meter', 'R1', 'PS_vo', 'L1');  sig(sys, 'PS_vo/1', 'To_vo/1');
add(K, 'all_on', at(40, 200, 30, 30), 'Value', '1');  add(G, 'drop', at(120, 235, 80, 30), 'Gain', 'F_load_en');
add(A, 'keep', at(240, 205, 20, 50), 'Inputs', '+-');  add(GO, 'To_keep', at(290, 218, 50, 24), 'GotoTag', 'keep');
sig(sys, 'all_on/1', 'keep/1');  sig(sys, 'fault/1', 'drop/1');  sig(sys, 'drop/1', 'keep/2');  sig(sys, 'keep/1', 'To_keep/1');
sig(sys, 'At_v/1', 'S2PS_v/1');  sig(sys, 'At_f/1', 'S2PS_f/1');

% two current loops, the second carrier half a period later
y = 900;
add(FR, 'C_v', at(40, y + 38, 50, 24), 'GotoTag', 'v');  add([M 'Abs'], 'v_abs', at(120, y + 35, 30, 30));
add(K, 'one', at(190, y - 10, 30, 30), 'Value', '1');  add(G, 'v_by_Vo', at(180, y + 35, 60, 30), 'Gain', '1/V_o');  add(A, 'd_ff', at(280, y - 5, 20, 70), 'Inputs', '+-');
c = {'C_v/1','v_abs/1'; 'v_abs/1','v_by_Vo/1'; 'one/1','d_ff/1'; 'v_by_Vo/1','d_ff/2'};
saw = {'[0 1/f_sw]', '[0 1]'; '[0 0.4999 0.5 1]/f_sw', '[0.5 1 0 0.5]'};
for k = 1:2
    n = num2str(k);  z = y + 240*(k - 1);
    add(FR, ['C_iL' n], at(370, z + 78, 50, 24), 'GotoTag', ['iL' n]);
    add('simulink/Continuous/Transfer Fcn', ['Sense_' n], at(440, z + 70, 80, 40), 'Numerator', '[1]', 'Denominator', '[2e-7 1]');
    add(A, ['i_err_' n], at(550, z + 10, 20, 60), 'Inputs', '+-');
    add(G, ['Kp_' n], at(610, z - 5, 60, 30), 'Gain', 'Kp_i');  add(G, ['Ki_' n], at(610, z + 55, 50, 30), 'Gain', 'Ki_i');
    add(IN, ['Int_' n], at(690, z + 55, 30, 30), 'LimitOutput', 'on', 'UpperSaturationLimit', '0.2', 'LowerSaturationLimit', '-0.2');
    add(A, ['d_' n], at(770, z, 20, 120), 'Inputs', '+++');
    add(SAT, ['d_lim_' n], at(820, z + 45, 30, 30), 'UpperLimit', '0.99', 'LowerLimit', '0');
    add(['simulink/Sources/Repeating' NL 'Sequence'], ['Saw_' n], at(890, z + 110, 40, 30), 'rep_seq_t', saw{k,1}, 'rep_seq_y', saw{k,2});
    add(A, ['cmp_' n], at(960, z + 45, 20, 80), 'Inputs', '+-');
    add(RL, ['PWM_' n], at(1010, z + 70, 40, 30), 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '15', 'OffOutputValue', '0');
    add(GO, ['To_q' n], at(1170, z + 73, 50, 24), 'GotoTag', ['q' n]);
    c = [c; strrep({'C_iL#/1','Sense_#/1'; 'I_limit/1','i_err_#/1'; 'Sense_#/1','i_err_#/2'; 'i_err_#/1','Kp_#/1'; 'i_err_#/1','Ki_#/1'; 'Ki_#/1','Int_#/1'; ...
        'Kp_#/1','d_#/1'; 'Int_#/1','d_#/2'; 'd_ff/1','d_#/3'; 'd_#/1','d_lim_#/1'; 'd_lim_#/1','cmp_#/1'; 'Saw_#/1','cmp_#/2'; 'cmp_#/1','PWM_#/1'; ...
        'At_q#/1','S2PS_q#/1'; 'PS_iL#/1','To_iL#/1'}, '#', n)]; %#ok<AGROW>
end
add([M 'Product'], 'gate_2', at(1100, y + 305, 30, 40));  add(FR, 'C_en', at(1010, y + 368, 50, 24), 'GotoTag', 'en');
c = [c; {'PWM_1/1','To_q1/1'; 'PWM_2/1','gate_2/1'; 'C_en/1','gate_2/2'; 'gate_2/1','To_q2/1'}];
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
add(FR, 'O_iL1', at(1500, 940, 50, 24), 'GotoTag', 'iL1');  add(FR, 'O_iL2', at(1500, 990, 50, 24), 'GotoTag', 'iL2');
outputs(sys, {'O_iL1/1', 'O_iL2/1'});
end

% ------------------------------------------------------------------------
function mains(sys)
% Mains voltage, switched off while the fault "Mains lost" is active.
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';
add('simulink/Sources/Sine Wave', 'Sine', at(40, 40, 40, 30), 'Amplitude', 'V_ac*sqrt(2)', 'Frequency', '2*pi*f_line');
add('simulink/Sources/Constant', 'on', at(120, 90, 30, 30), 'Value', '1');
add([M 'Gain'], 'lost', at(120, 140, 80, 30), 'Gain', 'F_line_en');
add([M 'Add'], 'mains_ok', at(240, 90, 20, 70), 'Inputs', '+-');
add([M 'Product'], 'v_line', at(310, 45, 30, 50));
add('simulink/Signal Routing/Goto', 'To_v', at(380, 58, 50, 24), 'GotoTag', 'v');
c = {'on/1','mains_ok/1'; 'lost/1','mains_ok/2'; 'Sine/1','v_line/1'; 'mains_ok/1','v_line/2'; 'v_line/1','To_v/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
end

% ------------------------------------------------------------------------
function voltageLoop(sys, y)
% Bus voltage loop with active droop, line voltage feed-forward, multiplier and over-voltage protection: g = K_m V_ea / V_rms^2.
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  IN = 'simulink/Continuous/Integrator';
FR = 'simulink/Signal Routing/From';  GO = 'simulink/Signal Routing/Goto';
add('simulink/Sources/Constant', 'V_set', at(45, y - 5, 40, 30), 'Value', 'V_o');
add(FR, 'L_vo', at(40, y + 58, 50, 24), 'GotoTag', 'vo');
add(A, 'vo_error', at(130, y - 10, 20, 130), 'Inputs', '+--');  add(G, 'droop', at(400, y + 110, 90, 30), 'Gain', 'R_dr*K_m/V_o', 'Orientation', 'left');
add(G, 'Kp_v', at(200, y - 5, 50, 30), 'Gain', 'Kp_v');  add(G, 'Ki_v', at(200, y + 60, 50, 30), 'Gain', 'Ki_v');
add(IN, 'Int_v', at(280, y + 60, 30, 30), 'InitialCondition', 'V_ea0', 'LimitOutput', 'on', 'UpperSaturationLimit', 'V_ea_max', 'LowerSaturationLimit', '0');
add(A, 'v_pi', at(350, y, 20, 80), 'Inputs', '++');
add('simulink/Discontinuities/Saturation', 'V_ea', at(630, y + 30, 30, 30), 'UpperLimit', 'V_ea_max', 'LowerLimit', '0');
lag(sys, 'pole', 410, y + 15, '2*pi*f_p', 'V_ea0');
add(G, 'K_m', at(700, y + 30, 50, 30), 'Gain', 'K_m');
add([M 'Product'], 'g', at(810, y + 20, 30, 90), 'Inputs', '*//*');
add(GO, 'To_g', at(890, y + 53, 50, 24), 'GotoTag', 'g');
add(FR, 'L_vo2', at(530, y + 138, 50, 24), 'GotoTag', 'vo');
add('simulink/Continuous/Transfer Fcn', 'Sense_v', at(620, y + 130, 80, 40), 'Numerator', '[1]', 'Denominator', '[1e-5 1]');
add('simulink/Discontinuities/Relay', 'OVP', at(730, y + 135, 40, 30), 'OnSwitchValue', 'V_ovp', 'OffSwitchValue', 'V_ovp - 20', 'OnOutputValue', '0', 'OffOutputValue', '1');
y2 = y + 200;
add(FR, 'L_v', at(40, y2 + 18, 50, 24), 'GotoTag', 'v');  add([M 'Abs'], 'L_abs', at(120, y2 + 15, 30, 30));
lag(sys, 'ff1', 200, y2 + 15, '2*pi*15', '0.9*V_ac');  lag(sys, 'ff2', 420, y2 + 15, '2*pi*15', '0.9*V_ac');
add(G, 'V_rms', at(650, y2 + 30, 50, 30), 'Gain', '1.11');
c = {'V_set/1','vo_error/1'; 'L_vo/1','vo_error/2'; 'vo_error/1','Kp_v/1'; 'vo_error/1','Ki_v/1'; 'Ki_v/1','Int_v/1'; 'Kp_v/1','v_pi/1'; ...
     'Int_v/1','v_pi/2'; 'v_pi/1','pole_in/1'; 'pole/1','V_ea/1'; 'V_ea/1','K_m/1'; 'K_m/1','g/1'; 'L_v/1','L_abs/1'; 'L_abs/1','ff1_in/1'; ...
     'ff1/1','ff2_in/1'; 'ff2/1','V_rms/1'; 'V_rms/1','g/2'; 'V_rms/1','g/3'; 'L_vo2/1','Sense_v/1'; 'Sense_v/1','OVP/1'; 'OVP/1','g/4'; 'g/1','To_g/1'; 'V_ea/1','droop/1'; 'droop/1','vo_error/3'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
end

function sharing(sys, y)
% Current command of one phase: g*|v| divided by the number of phases that work. en = 1: phase 2 works.
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  X = [M 'Product'];  FR = 'simulink/Signal Routing/From';  K = 'simulink/Sources/Constant';
add(FR, 'S_v', at(40, y + 3, 50, 24), 'GotoTag', 'v');  add([M 'Abs'], 'S_abs', at(120, y, 30, 30));
add(FR, 'S_g', at(40, y + 53, 50, 24), 'GotoTag', 'g');
add(K, 'S_one', at(40, y + 100, 30, 30), 'Value', '1');  add([M 'Gain'], 'one_less', at(40, y + 150, 70, 30), 'Gain', 'F_ph_en');
add(A, 'en_2', at(160, y + 105, 20, 70), 'Inputs', '+-');  add('simulink/Signal Routing/Goto', 'To_en', at(230, y + 180, 50, 24), 'GotoTag', 'en');
add(A, 'phases', at(230, y + 95, 20, 50), 'Inputs', '++');
add(X, 'i_phase', at(300, y + 10, 30, 90), 'Inputs', '**/');
add('simulink/Discontinuities/Saturation', 'I_limit', at(370, y + 40, 30, 30), 'UpperLimit', 'I_lim', 'LowerLimit', '0');
c = {'S_v/1','S_abs/1'; 'S_abs/1','i_phase/1'; 'S_g/1','i_phase/2'; 'S_one/1','en_2/1'; 'one_less/1','en_2/2'; 'en_2/1','To_en/1'; ...
     'S_one/1','phases/1'; 'en_2/1','phases/2'; 'phases/1','i_phase/3'; 'i_phase/1','I_limit/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
end

function lag(sys, n, x, y, w, ic)
% First-order low-pass: input n_in/1, output n/1.
M = 'simulink/Math Operations/';
blk(sys, [M 'Add'], [n '_in'], at(x, y, 20, 60), 'Inputs', '+-');
blk(sys, [M 'Gain'], [n '_w'], at(x + 50, y + 15, 60, 30), 'Gain', w);
blk(sys, 'simulink/Continuous/Integrator', n, at(x + 140, y + 15, 30, 30), 'InitialCondition', ic);
sig(sys, [n '_in/1'], [n '_w/1']);  sig(sys, [n '_w/1'], [n '/1']);  sig(sys, [n '/1'], [n '_in/2']);
end

function outputs(sys, i)
% The four outputs, in the order of the Scope channels.
FR = 'simulink/Signal Routing/From';
blk(sys, FR, 'O_v', at(1500, 890, 50, 24), 'GotoTag', 'v');  blk(sys, FR, 'O_vo', at(1500, 1040, 50, 24), 'GotoTag', 'vo');
o = {'v_ac_out', 'O_v/1'; 'i_choke_1_out', i{1}; 'i_choke_2_out', i{2}; 'V_bus_out', 'O_vo/1'};
for j = 1:4
    blk(sys, 'simulink/Sinks/Out1', o{j,1}, at(1650, 845 + 50*j, 30, 14));
    sig(sys, o{j,2}, [o{j,1} '/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Interleaved boost PFC, two phases';
m.Description = ['Diode bridge and two boost phases in continuous conduction, half a switching period apart, with one current loop per phase, a common ' ...
    'voltage loop with active droop, multiplier and line voltage feed-forward, as equations and as a switching Simscape circuit. fault_cmd = 1 applies the chosen fault.'];
groups = {'gLine', 'Line, bus and load'; 'gParts', 'Power stage'; 'gLoop', 'Control'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_ac',         'Line voltage V_ac [V rms]',                     '230',   'gLine'
  'f_line',       'Line frequency f_line [Hz]',                    '50',    'gLine'
  'V_o',          'Bus voltage V_o [V]',                           '400',   'gLine'
  'P_o',          'Load power P_o [W]',                            '600',   'gLine'
  'f_sw_kHz',     'Switching frequency of a phase f_sw [kHz]',     '100',   'gParts'
  'L_uH',         'Choke of a phase L [uH]',                       '600',   'gParts'
  'R_L_mOhm',     'Choke resistance R_L [mOhm]',                   '180',   'gParts'
  'R_on_mOhm',    'Transistor on-resistance R_on [mOhm]',          '150',   'gParts'
  'V_f',          'Bridge diode forward voltage V_f [V]',          '0.8',   'gParts'
  'R_d_mOhm',     'Bridge diode on-resistance R_d [mOhm]',         '50',    'gParts'
  'V_D',          'Boost diode forward voltage V_D [V]',           '1',     'gParts'
  'R_bd_mOhm',     'Boost diode on-resistance R_bd [mOhm]',          '100',   'gParts'
  'C_uF',         'Bus capacitor C [uF]',                          '540',   'gParts'
  'ESR_mOhm',     'Capacitor series resistance [mOhm]',            '100',   'gParts'
  'f_ci_kHz',     'Current loop crossover f_ci [kHz]',             '8',     'gLoop'
  'f_cv',         'Voltage loop crossover f_cv [Hz]',              '10',    'gLoop'
  'K_m',          'Multiplier gain K_m [W per V]',                 '200',   'gLoop'
  'R_dr',         'Droop resistance R_dr [Ohm]',                   '5',     'gLoop'
  'V_ea_max',     'Upper limit of the error voltage V_ea [V]',     '4',     'gLoop'
  'I_lim',        'Choke current limit I_lim [A]',                 '7',     'gLoop'
  'V_ovp',        'Over-voltage protection V_ovp [V]',             '430',   'gLoop'
  'P_low_pct',    'Fault: load power left [%]',                    '10',    'gFault'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'Mains lost', 'Load drops', 'Phase 2 fails'}, ...
    'Value', 'Phase 2 fails', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'f_sw = f_sw_kHz*1e3;  L = L_uH*1e-6;  R_L = R_L_mOhm*1e-3;  R_on = R_on_mOhm*1e-3;  R_d = R_d_mOhm*1e-3;  R_bd = R_bd_mOhm*1e-3;', ...
  'C = C_uF*1e-6;  ESR = ESR_mOhm*1e-3;  P_low = P_low_pct/100;', ...
  'Kp_i = 2*pi*f_ci_kHz*1e3*L/V_o;  Ki_i = Kp_i*2*pi*f_ci_kHz*1e3/8;', ...
  'Kp_v = 2*pi*f_cv*C*V_o/K_m;  Ki_v = Kp_v*2*pi*f_cv/4;  f_p = 4*f_cv;', ...
  'R_ph = R_L + R_on*(1 - 1.2*V_ac/V_o);  V_ea0 = 1.02*P_o/K_m;  V_start = V_o - R_dr*P_o/V_o;', ...
  'F_line_en = double(fault_mode == 2);  F_load_en = double(fault_mode == 3);  F_ph_en = double(fault_mode == 4);', ...
  'assert(V_start > sqrt(2)*V_ac, ''A boost converter needs a bus voltage above the peak of the line, also with droop.'');', ...
  'assert(P_low > 0 && P_low < 1, ''The load power left must be between 0 and 100 %.'');', ...
  'assert(2*pi*f_ci_kHz*1e3 < f_sw, ''The current loop is too fast for this switching frequency.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, mode)
t = ts.Time;  d = squeeze(ts.Data);  if size(d, 1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu, :);
q = cumtrapz(t, d);  e = 0:1e-5:t(end);  a = diff(interp1(t, q, e))/1e-5;        % mean of every switching period
r.t = e(1:end-1).' + 5e-6;  r.v = a(:, 1:2);  r.i1 = a(:, 3:4);  r.i2 = a(:, 5:6);  r.vo = a(:, 7:8);
h = r.t > t_fault - 0.02 & r.t < t_fault;  f = r.t > t_fault;
s = r.t > t_fault + 0.01 & r.t < t_fault + 0.02;                                % second half of the fault
meas = [sqrt(mean(r.i1(h, :).^2)); sqrt(mean(r.i2(h, :).^2)); mean(r.vo(h, :)); max(r.vo(h, :)) - min(r.vo(h, :)); ...
        sqrt(mean(r.i1(s, :).^2)); sqrt(mean(r.i2(s, :).^2)); min(r.vo(f, :)); max(r.vo(f, :)); max(r.i1(f, :))];
names = {'before: choke 1 [A rms]'; 'before: choke 2 [A rms]'; 'before: mean bus voltage [V]'; 'before: bus ripple [V p-p]'; ...
         'fault: choke 1 [A rms]'; 'fault: choke 2 [A rms]'; 'lowest bus voltage [V]'; 'highest bus voltage [V]'; 'highest choke 1 current [A]'};
fprintf('\n%-32s %10s %10s\n', ['Fault: ' mode], 'equations', 'Simscape');
for j = 1:9, fprintf('%-32s %10.3f %10.3f\n', names{j}, meas(j, :)); end
r.table = array2table(meas, 'RowNames', names, 'VariableNames', {'equations', 'Simscape'});
r.rms_diff_pct = 100*sqrt(mean((r.vo(:, 1) - r.vo(:, 2)).^2))/400;
fprintf('Bus voltage, rms difference between the models: %.2f %%\n', r.rms_diff_pct);
if r.rms_diff_pct > 1.5
    warning('PFC:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.v, r.i1, r.i2, r.vo};
label = {'CH1 v_{ac} (V)', 'CH2 i_{choke 1} (A)', 'CH3 i_{choke 2} (A)', 'CH4 V_{bus} (V)'};
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, r.t*1e3, data{k}(:, 2), r.t*1e3, data{k}(:, 1), '--', 'LineWidth', 1.1);
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [0 r.t(end)]*1e3);  xline(ax, (t_fault + [0 0.02])*1e3, ':');
    if k == 1, lg = legend(ax, h, {'Simscape', 'Equations'}, 'Orientation', 'horizontal');  lg.Layout.Tile = 'north'; end
end
xlabel(tl, 'Time (ms)');
title(tl, sprintf('Interleaved PFC, 600 W, 230 V AC: "%s" from %g to %g ms (currents averaged over 10 us)', fault_name, t_fault*1e3, t_fault*1e3 + 20), 'Interpreter', 'none');
exportgraphics(fig, file, 'Resolution', 150);
close(fig);
end

% ------------------------------------------------------------------------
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
