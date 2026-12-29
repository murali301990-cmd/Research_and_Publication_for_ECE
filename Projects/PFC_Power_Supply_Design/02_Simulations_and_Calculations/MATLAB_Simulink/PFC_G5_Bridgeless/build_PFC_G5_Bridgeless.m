function r = build_PFC_G5_Bridgeless()
%BUILD_PFC_G5_BRIDGELESS  300 W boost PFC, 100 kHz, 400 V bus, in four forms: bridge and boost, basic bridgeless, semi-bridgeless, totem-pole.
%   Creates PFC_G5_Bridgeless.slx next to this file, runs it, prints both models next to each other,
%   saves PFC_G5_Bridgeless_waveforms.png and opens a 4-channel Scope.
%
%   The masked block Bridgeless_PFC_Cell holds two models of the same converter. The mask picks the circuit:
%     Behavioral_Simulink : power balance of the bus capacitor, no switching. Four numbers describe the voltage drops of the chosen circuit.
%     Physical_Simscape   : Simscape Electrical circuit, one variant for each choice, switching at f_sw
%   Both use the same voltage loop, multiplier and feed-forward. The Scope overlays them.
%   To build it by mouse, step by step, follow PFC_G5_Bridgeless_HandsOn_RevA.pdf.
%
%   Needs Simulink, Simscape and Simscape Electrical (tested in R2026b). A run takes a few minutes.
%   Re-running overwrites the .slx.

mdl     = 'PFC_G5_Bridgeless';
here    = fileparts(mfilename('fullpath'));
t_fault = 0.04;      % fault_cmd is 1 for 20 ms from here, a zero crossing of the line
t_stop  = 0.1;

load_system('simulink'); load_system('ee_lib'); load_system('fl_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');   % the old .slx is about to be overwritten
new_system(mdl);
warning(ws);

cell_ = [mdl '/Bridgeless_PFC_Cell'];
add_block('built-in/Subsystem', cell_, 'Position', [220 80 400 400]);
buildBehavioral([cell_ '/Behavioral_Simulink']);
buildPhysical([cell_ '/Physical_Simscape']);
blk(cell_, 'simulink/Sources/In1', 'fault_cmd', at(40, 200, 30, 14));
set_param([cell_ '/Behavioral_Simulink'], 'Position', at(200, 60, 180, 120));
set_param([cell_ '/Physical_Simscape'], 'Position', at(200, 260, 180, 120));
models = {'Behavioral_Simulink', 'Physical_Simscape'};  suffix = {'_beh', '_ee'};
names = {'v_ac', 'i_line', 'v_minus', 'V_bus'};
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
sig(mdl, 'Fault_Pulse/1', 'Bridgeless_PFC_Cell/1');
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', at(640, 90, 50, 300));
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
for k = 1:4
    m = sprintf('Mux_%d', k);
    blk(mdl, 'simulink/Signal Routing/Mux', m, at(540, 75*k + 20, 5, 40), 'Inputs', '2');
    a = sig(mdl, sprintf('Bridgeless_PFC_Cell/%d', 2*k), [m '/1']);      % Simscape first, the equations on top
    b = sig(mdl, sprintf('Bridgeless_PFC_Cell/%d', 2*k-1), [m '/2']);
    set_param(a, 'Name', 'Simscape');  set_param(b, 'Name', 'Equations');
    sig(mdl, [m '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', at(540, 480, 5, 130), 'Inputs', '8');
for k = 1:8, sig(mdl, sprintf('Bridgeless_PFC_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', at(600, 530, 80, 30), 'VariableName', 'pfc', 'SaveFormat', 'Timeseries');
sig(mdl, 'Mux_log/1', 'Log/1');
set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '2e-7', 'RelTol', '1e-5', 'ReturnWorkspaceOutputs', 'on');
titles = {'CH1  v_ac', 'CH2  i_line', 'CH3  bus minus against earth', 'CH4  V_bus'};  units = {'V', 'A', 'V', 'V'};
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
circuits = {'Bridge and boost', 'Basic bridgeless', 'Semi-bridgeless', 'Totem-pole'};
jobs = {1, 'None', 0.06; 2, 'None', 0.06; 3, 'None', 0.06; 4, 'Load drops', t_stop; 4, 'Mains lost', t_stop};  r = cell(1, 5);
for k = 1:5                                       % the default choice runs last and stays on the Scope
    set_param(cell_, 'circuit', circuits{jobs{k, 1}}, 'fault_mode', jobs{k, 2});
    set_param(mdl, 'StopTime', num2str(jobs{k, 3}));
    out = sim(mdl);
    r{k} = evaluate(out.pfc, t_fault, circuits{jobs{k, 1}}, jobs{k, 2});
end
plotWaveforms(r, t_fault, circuits, fullfile(here, [mdl '_waveforms.png']));
save_system(mdl, fullfile(here, [mdl '.slx']));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildBehavioral(sys)
% The current loop is taken as perfect: i = g*|v|, limited to I_lim. m = |v|/V_o is the share of time with the current flowing to the bus.
%   C V dV/dt = i (|v| - (V_0 + V_1 m) - i (R_0 + R_1 m)) - P_load        V_0, V_1, R_0, R_1: mask, chosen with the circuit
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  X = [M 'Product'];  K = 'simulink/Sources/Constant';
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  IN = 'simulink/Continuous/Integrator';
mains(sys);
voltageLoop(sys, 300);
command(sys, 660);
y = 860;
add(FR, 'P_v', at(40, y + 3, 50, 24), 'GotoTag', 'v');  add([M 'Abs'], 'abs_v', at(120, y, 30, 30));
add(G, 'm', at(200, y + 60, 60, 30), 'Gain', '1/V_o');
add(G, 'V_1m', at(310, y + 40, 50, 30), 'Gain', 'V_1');  add(K, 'V_0', at(310, y + 90, 50, 30), 'Value', 'V_0');
add(G, 'R_1m', at(310, y + 150, 50, 30), 'Gain', 'R_1');  add(K, 'R_0', at(310, y + 200, 50, 30), 'Value', 'R_0');
add(A, 'R_path', at(420, y + 145, 20, 90), 'Inputs', '++');  add(X, 'v_R', at(500, y + 170, 30, 50));
add(A, 'v_left', at(600, y, 20, 220), 'Inputs', '+---');
add(X, 'p_bus', at(680, y + 90, 30, 60));
add(K, 'P_full', at(500, y + 260, 50, 30), 'Value', 'P_o');
add(G, 'less', at(500, y + 320, 110, 30), 'Gain', 'F_load_en*P_o*(1 - P_low)');
add('simulink/Sources/In1', 'fault', at(40, y + 328, 30, 14));
add(A, 'P_load', at(680, y + 260, 20, 90), 'Inputs', '+-');
add(A, 'p_C', at(780, y + 100, 20, 90), 'Inputs', '+-');
add(X, 'i_C', at(850, y + 130, 30, 60), 'Inputs', '*/');
add(G, 'by_C', at(920, y + 145, 50, 30), 'Gain', '1/C');
add(IN, 'V_bus', at(1000, y + 145, 30, 30), 'InitialCondition', 'V_o');
add(GO, 'To_vo', at(1080, y + 148, 50, 24), 'GotoTag', 'vo');
% bus minus against earth, mean of a switching period: 0 in the positive half wave, then -|v|, or -V_bus for the totem-pole
z = y + 400;
add(FR, 'N_v', at(40, z + 3, 50, 24), 'GotoTag', 'v');
add('simulink/Discontinuities/Saturation', 'negative', at(140, z, 30, 30), 'UpperLimit', '0', 'LowerLimit', '-1e4');
add(G, 'follows', at(220, z, 60, 30), 'Gain', '1 - tp');
add('simulink/Discontinuities/Relay', 'half', at(140, z + 60, 40, 30), 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '0', 'OffOutputValue', '-1');
add(FR, 'N_vo', at(135, z + 118, 50, 24), 'GotoTag', 'vo');  add(X, 'jumps', at(230, z + 65, 30, 60));
add(G, 'if_tp', at(290, z + 80, 50, 30), 'Gain', 'tp');  add(A, 'v_minus', at(400, z + 10, 20, 90), 'Inputs', '++');
c = {'P_v/1','abs_v/1'; 'abs_v/1','m/1'; 'm/1','V_1m/1'; 'm/1','R_1m/1'; 'R_1m/1','R_path/1'; 'R_0/1','R_path/2'; 'R_path/1','v_R/1'; 'I_limit/1','v_R/2'; ...
     'abs_v/1','v_left/1'; 'V_1m/1','v_left/2'; 'V_0/1','v_left/3'; 'v_R/1','v_left/4'; 'v_left/1','p_bus/2'; 'I_limit/1','p_bus/1'; ...
     'p_bus/1','p_C/1'; 'P_full/1','P_load/1'; 'fault/1','less/1'; 'less/1','P_load/2'; 'P_load/1','p_C/2'; ...
     'p_C/1','i_C/1'; 'V_bus/1','i_C/2'; 'i_C/1','by_C/1'; 'by_C/1','V_bus/1'; 'V_bus/1','To_vo/1'; 'fault/1','lost/1'; ...
     'N_v/1','negative/1'; 'negative/1','follows/1'; 'follows/1','v_minus/1'; 'N_v/1','half/1'; 'half/1','jumps/1'; 'N_vo/1','jumps/2'; 'jumps/1','if_tp/1'; 'if_tp/1','v_minus/2'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
add(FR, 'S_pol', at(760, 748, 50, 24), 'GotoTag', 'v');  add('simulink/Discontinuities/Relay', 'sign', at(840, 745, 40, 30), 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '1', 'OffOutputValue', '-1');
add(X, 'i_line', at(920, 700, 30, 60));
sig(sys, 'S_pol/1', 'sign/1');  sig(sys, 'I_limit/1', 'i_line/1');  sig(sys, 'sign/1', 'i_line/2');
outputs(sys, {'i_line/1', 'v_minus/1'});
end

% ------------------------------------------------------------------------
function buildPhysical(sys)
% The four circuits of the guide as variants of one power stage. The mask variable "circuit" picks the active one.
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
NL = newline;
IM = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];  VM = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
CPL = 'ee_lib/Passive/Constant Power Load';
S2P = 'nesl_utility/Simulink-PS Converter';  P2S = 'nesl_utility/PS-Simulink Converter';
M = 'simulink/Math Operations/';  G = [M 'Gain'];  A = [M 'Add'];  X = [M 'Product'];  K = 'simulink/Sources/Constant';
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  SAT = 'simulink/Discontinuities/Saturation';
RL = 'simulink/Discontinuities/Relay';  IN = 'simulink/Continuous/Integrator';
mains(sys);
add('simulink/Sources/In1', 'fault', at(40, 148, 30, 14));
sig(sys, 'fault/1', 'lost/1');
voltageLoop(sys, 300);
command(sys, 660);

% mains, power stage, bus
x = 1250;
add(FR, 'At_v', at(x - 120, 198, 50, 24), 'GotoTag', 'v');  add(S2P, 'S2PS_v', at(x - 40, 200, 20, 20), 'Unit', 'V');
add('fl_lib/Electrical/Electrical Sources/Controlled Voltage Source', 'V_ac', at(x + 20, 190, 40, 40));
add(IM, 'I_line', at(x + 110, 100, 40, 40));
powerStage([sys '/Power_Stage']);  set_param([sys '/Power_Stage'], 'Position', at(x + 300, 80, 160, 220));
add(FR, 'At_gates', at(x + 170, 178, 60, 24), 'GotoTag', 'gates');
add('ee_lib/Passive/Capacitor', 'C_bus', at(x + 600, 215, 20, 40), 'Orientation', 'down', 'c', 'C', 'r', 'ESR', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_o');
add(CPL, 'Load_stays', at(x + 680, 215, 20, 40), 'Orientation', 'down', 'consumed_power', 'P_o*P_low');
add('ee_lib/Switches & Breakers/SPST Switch', 'S_load', at(x + 770, 140, 40, 40), 'Orientation', 'down', 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
add(CPL, 'Load_drops', at(x + 780, 225, 20, 40), 'Orientation', 'down', 'consumed_power', 'P_o*(1 - P_low)', 'min_supply_voltage', '20');
add(VM, 'V_meter', at(x + 880, 205, 40, 50));  add(VM, 'V_minus', at(x + 480, 430, 40, 50));
add(['ee_lib/Connectors &' NL 'References/Electrical Reference'], 'Earth', at(x + 25, 490, 30, 30));
add('nesl_utility/Solver Configuration', 'Solver', at(x + 90, 495, 60, 30));
add(FR, 'At_f', at(x + 590, 48, 50, 24), 'GotoTag', 'keep');  add(S2P, 'S2PS_f', at(x + 680, 50, 20, 20));
for q = {'PS_i', 'A', 'i', 230, 40; 'PS_vo', 'V', 'vo', 960, 300; 'PS_vm', 'V', 'vm', 560, 520}.'
    add(P2S, q{1}, at(x + q{4}, q{5}, 30, 20), 'Unit', q{2});  add(GO, ['To_' q{3}], at(x + q{4} + 60, q{5} - 2, 50, 24), 'GotoTag', q{3});  sig(sys, [q{1} '/1'], ['To_' q{3} '/1']);
end
w = {'S2PS_v','R1','V_ac','R1'; 'V_ac','L1','I_line','L1'; 'I_line','R2','Power_Stage','L1'; 'V_ac','R2','Power_Stage','L2'; ...
     'Power_Stage','R1','C_bus','L1'; 'C_bus','L1','Load_stays','L1'; 'Load_stays','L1','S_load','L2'; 'S_load','R1','Load_drops','L1'; 'S_load','L2','V_meter','L1'; ...
     'Power_Stage','R2','C_bus','R1'; 'C_bus','R1','Load_stays','R1'; 'Load_stays','R1','Load_drops','R1'; 'Load_drops','R1','V_meter','R2'; ...
     'Power_Stage','R2','V_minus','L1'; 'V_ac','R2','Earth','L1'; 'Earth','L1','V_minus','R2'; 'Earth','L1','Solver','R1'; ...
     'S2PS_f','R1','S_load','L1'; 'I_line','R1','PS_i','L1'; 'V_meter','R1','PS_vo','L1'; 'V_minus','R1','PS_vm','L1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end
add(K, 'all_on', at(40, 200, 30, 30), 'Value', '1');  add(G, 'drop', at(120, 235, 80, 30), 'Gain', 'F_load_en');
add(A, 'keep', at(240, 205, 20, 50), 'Inputs', '+-');  add(GO, 'To_keep', at(290, 218, 50, 24), 'GotoTag', 'keep');
sig(sys, 'all_on/1', 'keep/1');  sig(sys, 'fault/1', 'drop/1');  sig(sys, 'drop/1', 'keep/2');  sig(sys, 'keep/1', 'To_keep/1');
sig(sys, 'At_v/1', 'S2PS_v/1');  sig(sys, 'At_f/1', 'S2PS_f/1');  sig(sys, 'At_gates/1', 'Power_Stage/1');

% polarity, current loop, PWM and the five gate signals: same, low, high, slow upper, slow lower
y = 900;
add(FR, 'C_v', at(40, y + 38, 50, 24), 'GotoTag', 'v');  add(RL, 'Polarity', at(120, y + 85, 40, 30), 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '1', 'OffOutputValue', '-1');
add(X, 'v_plus', at(200, y + 35, 30, 40));  add(FR, 'C_i', at(200, y + 118, 50, 24), 'GotoTag', 'i');  add(X, 'i_plus', at(280, y + 90, 30, 40));
add('simulink/Continuous/Transfer Fcn', 'Sense', at(340, y + 90, 80, 40), 'Numerator', '[1]', 'Denominator', '[2e-7 1]');
add(A, 'i_error', at(450, y, 20, 60), 'Inputs', '+-');
add(G, 'Kp_i', at(520, y - 15, 60, 30), 'Gain', 'Kp_i');  add(G, 'Ki_i', at(520, y + 45, 50, 30), 'Gain', 'Ki_i');
add(IN, 'Int_i', at(600, y + 45, 30, 30), 'LimitOutput', 'on', 'UpperSaturationLimit', '0.2', 'LowerSaturationLimit', '-0.2');
add(K, 'one', at(600, y + 105, 30, 30), 'Value', '1');  add(G, 'v_by_Vo', at(520, y + 170, 60, 30), 'Gain', '1/V_o');
add(A, 'd', at(690, y, 20, 130), 'Inputs', '+++-');  add(SAT, 'd_limit', at(740, y + 50, 30, 30), 'UpperLimit', '0.99', 'LowerLimit', '0');
add(['simulink/Sources/Repeating' NL 'Sequence'], 'Carrier', at(735, y + 120, 40, 30), 'rep_seq_t', '[0 0.5 1]/f_sw', 'rep_seq_y', '[0 1 0]');
add(A, 'compare', at(820, y + 55, 20, 80), 'Inputs', '+-');  add(X, 'swap', at(910, y + 105, 30, 40));
relay = {'PWM', 't_dead*f_sw', '15', '0'; 'PWM_1', 't_dead*f_sw', '15', '0'; 'PWM_2', '-t_dead*f_sw', '0', '15'; 'Slow_3', '-10', '0', '15'; 'Slow_4', '10', '15', '0'};
add('simulink/Signal Routing/Mux', 'five', at(1070, y + 40, 6, 260), 'Inputs', '5');  add(GO, 'To_gates', at(1110, y + 158, 60, 24), 'GotoTag', 'gates');
for k = 1:5
    add(RL, relay{k, 1}, at(990, y + 50 + 50*(k - 1), 40, 30), 'OnSwitchValue', relay{k, 2}, 'OffSwitchValue', relay{k, 2}, 'OnOutputValue', relay{k, 3}, 'OffOutputValue', relay{k, 4});
    sig(sys, [relay{k, 1} '/1'], sprintf('five/%d', k));
end
c = {'C_v/1','Polarity/1'; 'C_v/1','v_plus/1'; 'Polarity/1','v_plus/2'; 'Polarity/1','i_plus/1'; 'C_i/1','i_plus/2'; 'i_plus/1','Sense/1'; ...
     'I_limit/1','i_error/1'; 'Sense/1','i_error/2'; 'i_error/1','Kp_i/1'; 'i_error/1','Ki_i/1'; 'Ki_i/1','Int_i/1'; 'Kp_i/1','d/1'; 'Int_i/1','d/2'; 'one/1','d/3'; ...
     'v_plus/1','v_by_Vo/1'; 'v_by_Vo/1','d/4'; 'd/1','d_limit/1'; 'd_limit/1','compare/1'; 'Carrier/1','compare/2'; 'compare/1','PWM/1'; ...
     'compare/1','swap/1'; 'Polarity/1','swap/2'; 'swap/1','PWM_1/1'; 'swap/1','PWM_2/1'; 'C_v/1','Slow_3/1'; 'C_v/1','Slow_4/1'; 'five/1','To_gates/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
add(FR, 'O_i', at(1500, 940, 50, 24), 'GotoTag', 'i');  add(FR, 'O_vm', at(1500, 990, 50, 24), 'GotoTag', 'vm');
outputs(sys, {'O_i/1', 'O_vm/1'});
end

% ------------------------------------------------------------------------
function powerStage(sys)
% Variant subsystem: ports L1 = line, L2 = neutral, R1 = bus plus, R2 = bus minus, input = the five gate signals.
add_block('simulink/Ports & Subsystems/Variant Subsystem', sys);
Simulink.SubSystem.deleteContents(sys);
stagePorts(sys);
name = {'Bridge_and_boost', 'Basic_bridgeless', 'Semi_bridgeless', 'Totem_pole'};
for k = 1:4
    c = [sys '/' name{k}];
    add_block('built-in/Subsystem', c, 'Position', at(250, 40 + 120*(k - 1), 160, 90));
    stagePorts(c);
    circuit(c, k);
    set_param(c, 'VariantControl', sprintf('circuit == %d', k));
end
end

function stagePorts(sys)
blk(sys, 'simulink/Sources/In1', 'gates', at(40, 360, 30, 14));
p = {'line', 40, 80, 'Left'; 'neutral', 40, 200, 'Left'; 'bus_plus', 900, 60, 'Right'; 'bus_minus', 900, 300, 'Right'};
for k = 1:4, add_block('nesl_utility/Connection Port', [sys '/' p{k, 1}], 'Position', at(p{k, 2}, p{k, 3}, 30, 14), 'Side', p{k, 4}); end
for k = 3:4, set_param([sys '/' p{k, 1}], 'Orientation', 'left'); end
end

function circuit(sys, k)
% Circuit k of the guide. Every transistor takes one of the five gate signals.
NL = newline;  S = ['ee_lib/Semiconductors &' NL 'Converters'];
MOS = find_system(S, 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^MOSFET\s*\(Ideal');
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
slow  = @(n, x, y) add([S '/Diode'], n, at(x, y, 30, 30), 'Orientation', 'up', 'Vf', 'V_f', 'Ron', 'R_d');
fast  = @(n, x, y) add([S '/Diode'], n, at(x, y, 30, 30), 'Vf', 'V_D', 'Ron', 'R_bd');
choke = @(n, x, y) add('ee_lib/Passive/Inductor', n, at(x, y, 50, 20), 'l', 'L', 'r', 'R_L');
add('simulink/Signal Routing/Demux', 'gate', at(120, 340, 6, 120), 'Outputs', '5');  sig(sys, 'gates/1', 'gate/1');
P = {'line', 'R1'};  N = {'neutral', 'R1'};  B = {'bus_plus', 'R1'};  O = {'bus_minus', 'R1'};
switch k
case 1
    slow('D1', 180, 100);  slow('D2', 270, 100);  slow('D3', 180, 220);  slow('D4', 270, 220);  choke('L1', 350, 50);  fast('D5', 660, 50);
    transistor('Q1', 520, 200, 1, 'R_on', '0.8');
    w = {P, {'D3','R1'}; {'D3','R1'}, {'D1','L1'}; N, {'D4','R1'}; {'D4','R1'}, {'D2','L1'}; {'D1','R1'}, {'D2','R1'}; {'D2','R1'}, {'L1','L1'}; {'L1','R1'}, {'Q1','R1'}; ...
         {'Q1','R1'}, {'D5','L1'}; {'D5','R1'}, B; {'D3','L1'}, {'D4','L1'}; {'D4','L1'}, {'Q1','R2'}; {'Q1','R2'}, O};
case 2
    choke('L1', 250, 50);  fast('D5', 660, 50);  fast('D6', 760, 110);
    transistor('Q1', 420, 200, 1, 'R_on', '0.8');  transistor('Q2', 620, 200, 1, 'R_on', '0.8');
    w = {P, {'L1','L1'}; {'L1','R1'}, {'Q1','R1'}; {'Q1','R1'}, {'D5','L1'}; N, {'Q2','R1'}; {'Q2','R1'}, {'D6','L1'}; {'D5','R1'}, B; {'D6','R1'}, B; {'Q1','R2'}, {'Q2','R2'}; {'Q2','R2'}, O};
case 3
    slow('D3', 180, 240);  slow('D4', 270, 240);  choke('L1', 350, 50);  choke('L2', 350, 120);  fast('D5', 660, 50);  fast('D6', 760, 110);
    transistor('Q1', 450, 200, 1, 'R_on', '0.8');  transistor('Q2', 640, 200, 1, 'R_on', '0.8');
    w = {P, {'D3','R1'}; {'D3','R1'}, {'L1','L1'}; N, {'D4','R1'}; {'D4','R1'}, {'L2','L1'}; {'L1','R1'}, {'Q1','R1'}; {'Q1','R1'}, {'D5','L1'}; {'L2','R1'}, {'Q2','R1'}; ...
         {'Q2','R1'}, {'D6','L1'}; {'D5','R1'}, B; {'D6','R1'}, B; {'D3','L1'}, {'D4','L1'}; {'D4','L1'}, {'Q1','R2'}; {'Q1','R2'}, {'Q2','R2'}; {'Q2','R2'}, O};
case 4
    choke('L1', 250, 50);
    transistor('Q1', 450, 210, 2, 'R_fast', 'V_sd');  transistor('Q2', 450, 90, 3, 'R_fast', 'V_sd');  transistor('Q3', 670, 90, 4, 'R_slow', '0.8');  transistor('Q4', 670, 210, 5, 'R_slow', '0.8');
    w = {P, {'L1','L1'}; {'L1','R1'}, {'Q1','R1'}; {'Q1','R1'}, {'Q2','R2'}; N, {'Q4','R1'}; {'Q4','R1'}, {'Q3','R2'}; {'Q2','R1'}, {'Q3','R1'}; {'Q3','R1'}, B; {'Q1','R2'}, {'Q4','R2'}; {'Q4','R2'}, O};
end
for j = 1:size(w, 1), wire(sys, w{j,1}{1}, w{j,1}{2}, w{j,2}{1}, w{j,2}{2}); end
    function transistor(n, x, y, g, ron, vsd)
        add(MOS{1}, n, at(x, y, 40, 50), 'Rds', ron, 'Vth', '6', 'diode_Vf', vsd, 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
        add('nesl_utility/Simulink-PS Converter', ['S2PS_' n], at(x - 50, y + 15, 20, 20));
        sig(sys, sprintf('gate/%d', g), ['S2PS_' n '/1']);  wire(sys, ['S2PS_' n], 'R1', n, 'L1');
    end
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
% Bus voltage loop, line voltage feed-forward, multiplier and over-voltage protection: g = K_m V_ea / V_rms^2.
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  IN = 'simulink/Continuous/Integrator';
FR = 'simulink/Signal Routing/From';  GO = 'simulink/Signal Routing/Goto';
add('simulink/Sources/Constant', 'V_set', at(45, y - 5, 40, 30), 'Value', 'V_o');
add(FR, 'L_vo', at(40, y + 58, 50, 24), 'GotoTag', 'vo');
add(A, 'vo_error', at(130, y - 10, 20, 100), 'Inputs', '+-');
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
     'ff1/1','ff2_in/1'; 'ff2/1','V_rms/1'; 'V_rms/1','g/2'; 'V_rms/1','g/3'; 'L_vo2/1','Sense_v/1'; 'Sense_v/1','OVP/1'; 'OVP/1','g/4'; 'g/1','To_g/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
end

function command(sys, y)
% Current command g*|v|, limited to I_lim.
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  FR = 'simulink/Signal Routing/From';
add(FR, 'S_v', at(40, y + 3, 50, 24), 'GotoTag', 'v');  add([M 'Abs'], 'S_abs', at(120, y, 30, 30));
add(FR, 'S_g', at(40, y + 53, 50, 24), 'GotoTag', 'g');  add([M 'Product'], 'i_want', at(220, y + 10, 30, 60));
add('simulink/Discontinuities/Saturation', 'I_limit', at(300, y + 25, 30, 30), 'UpperLimit', 'I_lim', 'LowerLimit', '0');
c = {'S_v/1','S_abs/1'; 'S_abs/1','i_want/1'; 'S_g/1','i_want/2'; 'i_want/1','I_limit/1'};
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
o = {'v_ac_out', 'O_v/1'; 'i_line_out', i{1}; 'v_minus_out', i{2}; 'V_bus_out', 'O_vo/1'};
for j = 1:4
    blk(sys, 'simulink/Sinks/Out1', o{j,1}, at(1650, 845 + 50*j, 30, 14));
    sig(sys, o{j,2}, [o{j,1} '/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Bridgeless boost PFC, four circuits';
m.Description = ['Boost PFC in continuous conduction with a diode bridge, as basic bridgeless, as semi-bridgeless or as totem-pole converter, ' ...
    'with one and the same controller, as equations and as a switching Simscape circuit. fault_cmd = 1 applies the chosen fault.'];
groups = {'gCircuit', 'Circuit'; 'gLine', 'Line, bus and load'; 'gParts', 'Power stage'; 'gLoop', 'Control'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_ac',         'Line voltage V_ac [V rms]',                       '230',   'gLine'
  'f_line',       'Line frequency f_line [Hz]',                      '50',    'gLine'
  'V_o',          'Bus voltage V_o [V]',                             '400',   'gLine'
  'P_o',          'Load power P_o [W]',                              '300',   'gLine'
  'f_sw_kHz',     'Switching frequency f_sw [kHz]',                  '100',   'gParts'
  'L_uH',         'Choke L [uH]',                                    '600',   'gParts'
  'R_L_mOhm',     'Choke resistance R_L [mOhm]',                     '180',   'gParts'
  'R_on_mOhm',    'Circuits 1 to 3: transistor R_on [mOhm]',         '150',   'gParts'
  'V_f',          'Slow diode forward voltage V_f [V]',              '0.8',   'gParts'
  'R_d_mOhm',     'Slow diode on-resistance R_d [mOhm]',             '50',    'gParts'
  'V_D',          'Boost diode forward voltage V_D [V]',             '1',     'gParts'
  'R_bd_mOhm',    'Boost diode on-resistance R_bd [mOhm]',           '100',   'gParts'
  'R_fast_mOhm',  'Totem-pole: fast leg on-resistance [mOhm]',       '50',    'gParts'
  'R_slow_mOhm',  'Totem-pole: slow leg on-resistance [mOhm]',       '50',    'gParts'
  'V_sd',         'Totem-pole: fast leg voltage in the dead time [V]', '3',   'gParts'
  't_dead_ns',    'Dead time [ns]',                                  '100',   'gParts'
  'C_uF',         'Bus capacitor C [uF]',                            '270',   'gParts'
  'ESR_mOhm',     'Capacitor series resistance [mOhm]',              '200',   'gParts'
  'f_ci_kHz',     'Current loop crossover f_ci [kHz]',               '8',     'gLoop'
  'f_cv',         'Voltage loop crossover f_cv [Hz]',                '10',    'gLoop'
  'K_m',          'Multiplier gain K_m [W per V]',                   '100',   'gLoop'
  'V_ea_max',     'Upper limit of the error voltage V_ea [V]',       '4',     'gLoop'
  'I_lim',        'Current limit I_lim [A]',                         '7',     'gLoop'
  'V_ovp',        'Over-voltage protection V_ovp [V]',               '430',   'gLoop'
  'P_low_pct',    'Fault: load power left [%]',                      '10',    'gFault'};
m.addParameter('Type', 'popup', 'Name', 'circuit', 'Prompt', 'Circuit', 'TypeOptions', {'Bridge and boost', 'Basic bridgeless', 'Semi-bridgeless', 'Totem-pole'}, ...
    'Value', 'Totem-pole', 'Evaluate', 'on', 'Container', 'gCircuit');
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'Mains lost', 'Load drops'}, 'Value', 'Mains lost', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'f_sw = f_sw_kHz*1e3;  L = L_uH*1e-6;  R_L = R_L_mOhm*1e-3;  R_on = R_on_mOhm*1e-3;  R_d = R_d_mOhm*1e-3;  R_bd = R_bd_mOhm*1e-3;', ...
  'R_fast = R_fast_mOhm*1e-3;  R_slow = R_slow_mOhm*1e-3;  t_dead = t_dead_ns*1e-9;', ...
  'C = C_uF*1e-6;  ESR = ESR_mOhm*1e-3;  P_low = P_low_pct/100;', ...
  'Kp_i = 2*pi*f_ci_kHz*1e3*L/V_o;  Ki_i = Kp_i*2*pi*f_ci_kHz*1e3/8;', ...
  'Kp_v = 2*pi*f_cv*C*V_o/K_m;  Ki_v = Kp_v*2*pi*f_cv/4;  f_p = 4*f_cv;  V_ea0 = 1.02*P_o/K_m;', ...
  'dt2 = 2*t_dead*f_sw;', ...
  'drops = [2*V_f, V_D, R_L + 2*R_d + R_on, R_bd - R_on; 0, V_D + 0.8, R_L + 2*R_on, R_bd + 0.05 - 2*R_on; V_f, V_D, R_L + R_d + R_on, R_bd - R_on; dt2*V_sd, 0, R_L + R_slow + R_fast, 0];', ...
  'V_0 = drops(circuit, 1);  V_1 = drops(circuit, 2);  R_0 = drops(circuit, 3);  R_1 = drops(circuit, 4);  tp = double(circuit == 4);', ...
  'F_line_en = double(fault_mode == 2);  F_load_en = double(fault_mode == 3);', ...
  'assert(V_o > sqrt(2)*V_ac, ''A boost converter needs a bus voltage above the peak of the line.'');', ...
  'assert(P_low > 0 && P_low < 1, ''The load power left must be between 0 and 100 %.'');', ...
  'assert(dt2 < 0.1, ''The dead time is too long for this switching frequency.'');', ...
  'assert(2*pi*f_ci_kHz*1e3 < f_sw, ''The current loop is too fast for this switching frequency.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, circuit, mode)
t = ts.Time;  d = squeeze(ts.Data);  if size(d, 1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu, :);
q = cumtrapz(t, d);  e = 0:1e-5:t(end);  a = diff(interp1(t, q, e))/1e-5;        % mean of every switching period
s = cumtrapz(t, d(:, 6).^2);  s = diff(interp1(t, s, e)).'/1e-5;
r.t = e(1:end-1).' + 5e-6;  r.v = a(:, 1:2);  r.i = a(:, 3:4);  r.vm = a(:, 5:6);  r.vo = a(:, 7:8);
h = r.t > t_fault - 0.02 & r.t < t_fault;  f = r.t > t_fault;
z = t > t_fault - 0.0052 & t < t_fault - 0.0048;  r.zt = t(z);  r.zvm = d(z, 6);  % bus minus at a crest of the negative half wave
r.noise = sqrt(mean(s(h) - r.vm(h, 2).^2));
meas = [mean(r.v(h, :).*r.i(h, :)); sqrt(mean(r.i(h, :).^2)); mean(r.vm(h, :)); mean(r.vo(h, :)); max(r.vo(h, :)) - min(r.vo(h, :)); min(r.vo(f, :)); max(r.vo(f, :)); max(abs(r.i(f, :)))];
names = {'before: input power [W]'; 'before: line current [A rms]'; 'before: mean of bus minus [V]'; 'before: mean bus voltage [V]'; 'before: bus ripple [V p-p]'; ...
         'then: lowest bus voltage [V]'; 'then: highest bus voltage [V]'; 'then: highest line current [A]'};
fprintf('\n%s, fault: %s\n%-32s %10s %10s\n', circuit, mode, '', 'equations', 'Simscape');
for j = 1:8, fprintf('%-32s %10.3f %10.3f\n', names{j}, meas(j, :)); end
fprintf('%-32s %21.1f\n', 'before: noise of bus minus [V]', r.noise);
r.table = array2table(meas, 'RowNames', names, 'VariableNames', {'equations', 'Simscape'});
r.rms_diff_pct = 100*sqrt(mean((r.vo(:, 1) - r.vo(:, 2)).^2))/400;
fprintf('Bus voltage, rms difference between the models: %.2f %%\n', r.rms_diff_pct);
if r.rms_diff_pct > 1.5
    warning('PFC:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(all_, t_fault, circuits, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1100 900]);
tl = tiledlayout(fig, 4, 4, 'TileSpacing', 'compact');  r = all_{5};
data  = {r.v, r.i, r.vo};  label = {'v_{ac} (V)', 'i_{line} (A)', 'V_{bus} (V)'};
for k = 1:3
    ax = nexttile(tl, [1 4]);
    h = plot(ax, r.t*1e3, data{k}(:, 2), r.t*1e3, data{k}(:, 1), '--', 'LineWidth', 1.1);
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [0 r.t(end)]*1e3);  xline(ax, (t_fault + [0 0.02])*1e3, ':');
    if k == 1, title(ax, sprintf('Totem-pole PFC, 300 W, 230 V AC: mains lost from %g to %g ms', t_fault*1e3, t_fault*1e3 + 20), 'FontWeight', 'normal');  legend(ax, h, {'Simscape', 'Equations'}, 'Location', 'northeast'); end
    if k == 3, xlabel(ax, 'Time (ms)'); end
end
for k = 1:4
    ax = nexttile(tl);  q = all_{k};  plot(ax, (q.zt - q.zt(1))*1e6, q.zvm, 'LineWidth', 1.1);  grid(ax, 'on');  ylim(ax, [-450 50]);  xlim(ax, [0 40]);
    title(ax, circuits{k}, 'FontWeight', 'normal');  xlabel(ax, 'Time (\mus)');  if k == 1, ylabel(ax, 'Bus minus to earth (V)'); end
end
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
