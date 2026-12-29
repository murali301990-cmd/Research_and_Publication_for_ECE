function r = build_Circuit_013()
%BUILD_CIRCUIT_013  Lab 013: Undeland snubber, one snubber for both switches of a half-bridge leg.
%   Creates Circuit_013_Undeland_Snubber.slx next to this file, runs it, prints the
%   hand values next to the two models, saves Circuit_013_waveforms.png and opens
%   a 4-channel Scope.
%
%   The masked block Undeland_Snubber_Cell holds two models of the same circuit:
%     Behavioral_Simulink : the circuit equations, three Integrator blocks
%     Physical_Simscape   : Simscape Electrical (ee_lib) components
%   The Scope overlays them, so a wiring mistake shows up as two different traces.
%   To build it by mouse, step by step, follow Circuit_013_Undeland_Snubber_HandsOn_RevA.pdf.
%
%   Needs Simulink, Simscape and Simscape Electrical (written for R2026a or
%   later, tested in R2026b). No powerlib blocks. Re-running overwrites the .slx.

mdl     = 'Circuit_013_Undeland_Snubber';
here    = fileparts(mfilename('fullpath'));
t_fault = 130e-6;    % fault_cmd steps 0 -> 1 here, while Q2 is on and D_s has no current
t_stop  = 260e-6;    % Q2 on at 10, 60, 110, 160, 210 us; off at 35, 85, 135, 185, 235 us

load_system('simulink'); load_system('ee_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
% on a re-run the .slx from last time is on the path; it is about to be overwritten
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');
new_system(mdl);
warning(ws);

NL = newline;
LIB.L    = 'ee_lib/Passive/Inductor';
LIB.R    = 'ee_lib/Passive/Resistor';
LIB.D    = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
LIB.Q    = ['ee_lib/Semiconductors &' NL 'Converters/IGBT' NL '(Ideal,' NL 'Switching)'];
LIB.SW   = 'ee_lib/Switches & Breakers/SPST Switch';
LIB.V    = 'ee_lib/Sources/Voltage Source';
LIB.I    = 'ee_lib/Sources/Current Source';
LIB.C    = 'ee_lib/Passive/Capacitor';
LIB.VS   = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
LIB.IS   = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
LIB.GND  = ['ee_lib/Connectors &' NL 'References/Electrical Reference'];
LIB.SC   = 'nesl_utility/Solver Configuration';
LIB.S2P  = 'nesl_utility/Simulink-PS Converter';
LIB.P2S  = 'nesl_utility/PS-Simulink Converter';
LIB.PORT = 'nesl_utility/Connection Port';

cellName = 'Undeland_Snubber_Cell';
cellPath = [mdl '/' cellName];
add_block('built-in/Subsystem', cellPath, 'Position', [220 80 400 440]);
buildBehavioral([cellPath '/Behavioral_Simulink']);
buildPhysical([cellPath '/Physical_Simscape'], LIB);
buildCellWiring(cellPath, LIB);
createMask(cellPath);

%% top level: fault step, ground, solver configuration, scope
blk(mdl, 'simulink/Sources/Step', 'Fault_Step', 'Time', num2str(t_fault), 'Before', '0', 'After', '1', ...
    'Position', [80 225 120 255]);
sig(mdl, 'Fault_Step/1', [cellName '/1']);
blk(mdl, LIB.GND, 'Electrical_Reference', 'Position', [440 490 470 520]);
blk(mdl, LIB.SC,  'Solver_Configuration', 'Position', [300 490 360 520]);
wire(mdl, cellName, 'R2', 'Electrical_Reference', 'P');
wire(mdl, cellName, 'R2', 'Solver_Configuration', 'P');

% cell outputs, each as behavioral then Simscape: 1-2 V_CE, 3-4 I_C, 5-6 V_Cs, 7-8 I_L, 9-10 V_ov
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', 'Position', [640 90 690 390]);
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
muxes = {'Mux_V', 'Mux_I', 'Mux_C', 'Mux_L'};
for k = 1:4
    blk(mdl, 'simulink/Signal Routing/Mux', muxes{k}, 'Inputs', '2', 'Position', [540 75*k+20 545 75*k+60]);
    a = sig(mdl, sprintf('%s/%d', cellName, 2*k-1), [muxes{k} '/1']);
    b = sig(mdl, sprintf('%s/%d', cellName, 2*k), [muxes{k} '/2']);
    set_param(a, 'Name', 'Behavioral'); set_param(b, 'Name', 'Simscape');
    sig(mdl, [muxes{k} '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', 'Inputs', '10', 'Position', [540 480 545 640]);
for k = 1:10, sig(mdl, sprintf('%s/%d', cellName, k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', 'VariableName', 'c013', 'SaveFormat', 'Timeseries', ...
    'Position', [600 530 680 560]);
sig(mdl, 'Mux_log/1', 'Log/1');

set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '2e-8', ...
    'RelTol', '1e-6', 'ReturnWorkspaceOutputs', 'on');

titles = {'CH1  V_CE of Q2', 'CH2  I_C of Q2', 'CH3  V_Cs', 'CH4  I_L'};
units  = {'V', 'A', 'V', 'A'};
cfg.TimeSpan = '260e-6';
cfg.OpenAtSimulationStart = true;
cfg.AxesScaling = 'Auto';
for k = 1:4
    cfg.ActiveDisplay = k;
    cfg.Title = titles{k};  cfg.YLabel = units{k};
    cfg.ShowGrid = true;    cfg.ShowLegend = true;
end

save_system(mdl, fullfile(here, [mdl '.slx']));
open_system(mdl);

%% simulate, check against hand values, plot
out = sim(mdl);
r = evaluate(out.c013, t_fault, cellPath);
plotWaveforms(r, t_fault, get_param(cellPath, 'fault_mode'), fullfile(here, 'Circuit_013_waveforms.png'));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildCellWiring(sys, LIB)
% Gate timing and fault logic. Both models get the same inputs; only the Simscape model needs the gate of Q1.
blk(sys, 'simulink/Sources/In1', 'fault_cmd');
blk(sys, 'simulink/Sources/Pulse Generator', 'gate_2', 'PulseType', 'Time based', 'Amplitude', '1', ...
    'Period', 'T_sw', 'PulseWidth', 'duty_pct', 'PhaseDelay', 't_first');
blk(sys, 'simulink/Sources/Pulse Generator', 'gate_1', 'PulseType', 'Time based', 'Amplitude', '1', ...
    'Period', 'T_sw', 'PulseWidth', 'width_1', 'PhaseDelay', 't_first + T_sw*duty_pct/100 + t_dead');
faults = {'F_diode', 'F_res'};  names = {'D_s_open', 'R_s_open'};
for k = 1:2
    blk(sys, 'simulink/Math Operations/Gain', names{k}, 'Gain', [faults{k} '_en']);
    sig(sys, 'fault_cmd/1', [names{k} '/1']);
end
models = {'Behavioral_Simulink', 'Physical_Simscape'};
for k = 1:2
    sig(sys, 'gate_2/1', [models{k} '/1']);  sig(sys, 'D_s_open/1', [models{k} '/2']);
    sig(sys, 'R_s_open/1', [models{k} '/3']);
end
sig(sys, 'gate_1/1', 'Physical_Simscape/4');
names = {'V_CE', 'I_C', 'V_Cs', 'I_L', 'V_ov'};
suffix = {'_beh', '_ee'};
for j = 1:5
    for k = 1:2
        blk(sys, 'simulink/Sinks/Out1', [names{j} suffix{k}]);
        sig(sys, sprintf('%s/%d', models{k}, j), [names{j} suffix{k} '/1']);
    end
end
blk(sys, LIB.PORT, '+', 'Side', 'Right');
blk(sys, LIB.PORT, '-', 'Side', 'Right');
wire(sys, 'Physical_Simscape', 'R1', '+', 'P');
wire(sys, 'Physical_Simscape', 'R2', '-', 'P');
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildBehavioral(sys)
% Three states: i_L (from the bus into the leg), v_Cs and v_ov. The load current I_load flows into the output node.
%   V_d   = 0.8 + 0.02*I_load                     drop of a diode
%   v_C   = V_bus + 0.8 + v_ov                    node C, while D_ov conducts
%   v_off = min(v_C - v_Cs, V_br)                 Q2 off, until L_s carries the whole load current; then V_bus + V_d
%   v     = V_on + R_on*(I_load + i_L)  while the gate is on, else v_off
%   v_P   = V_bus + 1e5*i_L, not below v - V_d (D1) and not above v + v_Cs + V_d (D_s)
%   L_s di_L/dt = V_bus - v_P                     i_L never goes below -I_load
%   Gate on : i_L > 0 flows through D_s into C_s, or through D_ov into C_ov when node B reaches v_C
%   Gate off: I_load + i_L flows through C_s (until it is empty) and D_ov into C_ov, or breaks Q2 down at V_br
%   The gains of 50 are the 0.02 ohm of the diodes. An open diode D_s is 1e6 V of extra drop.
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 130]);
in = {'gate_Q2', 'D_s_open', 'R_s_open'};
for k = 1:3, blk(sys, 'simulink/Sources/In1', in{k}); end
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';  B = 'simulink/Math Operations/Bias';
P = 'simulink/Math Operations/Product';  M = 'simulink/Math Operations/MinMax';  S = 'simulink/Signal Routing/Switch';
N = 'simulink/Continuous/Integrator';  T = 'simulink/Discontinuities/Saturation';
add = @(lib, name, varargin) blk(sys, lib, name, varargin{:});
pos = {'UpperLimit', 'inf', 'LowerLimit', '0'};  two = {'Inputs', '2'};
% voltage of Q2
add(B, 'v_C', 'Bias', 'V_bus + 0.8');              add(A, 'v_free', 'Inputs', '+-');
add('simulink/Sources/Constant', 'V_break', 'Value', 'V_br');
add('simulink/Sources/Constant', 'V_idle', 'Value', 'V_bus + 0.8 + 0.02*I_load');
add(M, 'v_top', 'Function', 'min', two{:});        add(B, 'i_sum', 'Bias', 'I_load');
add(S, 'v_off', 'Threshold', '1e-3', 'Criteria', 'u2 > Threshold');
add(G, 'x_Ron', 'Gain', 'R_on');                   add(B, 'v_on', 'Bias', 'V_on');
add(S, 'v', 'Threshold', '0.5', 'Criteria', 'u2 >= Threshold');
% inductor
add(B, 'v_low', 'Bias', '-(0.8 + 0.02*I_load)');   add(G, 'x_1e5', 'Gain', '1e5');
add(B, 'v_float', 'Bias', 'V_bus');                add(M, 'not_below', 'Function', 'max', two{:});
add(A, 'v_B', 'Inputs', '++');                     add(G, 'x_1e6', 'Gain', '1e6');
add(A, 'v_Bd', 'Inputs', '++');                    add(B, 'v_high', 'Bias', '0.8 + 0.02*I_load');
add(M, 'v_P', 'Function', 'min', two{:});          add(B, 'minus_v_L', 'Bias', '-V_bus');
add(G, 'by_Ls', 'Gain', '-1/L_s');
add(N, 'Int_iL', 'InitialCondition', '0', 'LimitOutput', 'on', 'UpperSaturationLimit', 'inf', 'LowerSaturationLimit', '-I_load');
% gate on: how the current of D_s divides between C_s and D_ov
add(T, 'i_pos', pos{:});                           add(A, 'above', 'Inputs', '++-');
add(G, 'x_50a', 'Gain', '50');                     add(T, 'pos_a', pos{:});
add(A, 'i_Cs_on', 'Inputs', '+-');
% gate off: what does not break Q2 down goes to C_ov; C_s carries it until it is empty
add(A, 'to_break', 'Inputs', '+-');                add(G, 'x_50b', 'Gain', '50');
add(T, 'pos_b', pos{:});                           add(M, 'i_x', 'Function', 'min', two{:});
add(A, 'filled', 'Inputs', '++');                  add(B, 'plus_16', 'Bias', '1.6');
add(G, 'x_50c', 'Gain', '50');                     add(T, 'pos_c', pos{:});
add(A, 'i_load_part', 'Inputs', '+-');             add(M, 'i_empty', 'Function', 'min', two{:});
add(G, 'minus', 'Gain', '-1');
% capacitors
add(S, 'i_Cs', 'Threshold', '0.5', 'Criteria', 'u2 >= Threshold');  add(G, 'by_Cs', 'Gain', '1/C_s');
add(N, 'Int_vCs', 'InitialCondition', '0');
add(S, 'i_ov', 'Threshold', '0.5', 'Criteria', 'u2 >= Threshold');
add(G, 'by_Rs', 'Gain', '1/R_s');                  add('simulink/Sources/Constant', 'one', 'Value', '1');
add(A, 'R_ok', 'Inputs', '+-');                    add(P, 'i_Rs');
add(A, 'i_net', 'Inputs', '+-');                   add(G, 'by_Cov', 'Gain', '1/C_ov');
add(N, 'Int_vov', 'InitialCondition', 'V_start');
add(A, 'i_C_on', 'Inputs', '+-');                  add(A, 'i_break', 'Inputs', '+-');                 add(S, 'i_C', 'Threshold', '0.5', 'Criteria', 'u2 >= Threshold');
c = {'Int_vov','v_C/1'; 'v_C','v_free/1'; 'Int_vCs','v_free/2'; 'v_free','v_top/1'; 'V_break','v_top/2'; 'Int_iL','i_sum/1'; ...
     'v_top','v_off/1'; 'i_sum','v_off/2'; 'V_idle','v_off/3'; 'i_sum','x_Ron/1'; 'x_Ron','v_on/1'; ...
     'v_on','v/1'; 'gate_Q2','v/2'; 'v_off','v/3'; ...
     'v','v_low/1'; 'Int_iL','x_1e5/1'; 'x_1e5','v_float/1'; 'v_low','not_below/1'; 'v_float','not_below/2'; ...
     'v','v_B/1'; 'Int_vCs','v_B/2'; 'D_s_open','x_1e6/1'; 'v_B','v_Bd/1'; 'x_1e6','v_Bd/2'; 'v_Bd','v_high/1'; ...
     'not_below','v_P/1'; 'v_high','v_P/2'; 'v_P','minus_v_L/1'; 'minus_v_L','by_Ls/1'; 'by_Ls','Int_iL/1'; ...
     'Int_iL','i_pos/1'; 'v_on','above/1'; 'Int_vCs','above/2'; 'v_C','above/3'; 'above','x_50a/1'; 'x_50a','pos_a/1'; ...
     'i_pos','i_Cs_on/1'; 'pos_a','i_Cs_on/2'; ...
     'V_break','to_break/1'; 'v_free','to_break/2'; 'to_break','x_50b/1'; 'x_50b','pos_b/1'; 'i_sum','i_x/1'; 'pos_b','i_x/2'; ...
     'Int_vCs','filled/1'; 'x_1e6','filled/2'; 'filled','plus_16/1'; 'plus_16','x_50c/1'; 'x_50c','pos_c/1'; ...
     'i_x','i_load_part/1'; 'i_pos','i_load_part/2'; 'i_load_part','i_empty/1'; 'pos_c','i_empty/2'; 'i_empty','minus/1'; ...
     'i_Cs_on','i_Cs/1'; 'gate_Q2','i_Cs/2'; 'minus','i_Cs/3'; 'i_Cs','by_Cs/1'; 'by_Cs','Int_vCs/1'; ...
     'pos_a','i_ov/1'; 'gate_Q2','i_ov/2'; 'i_x','i_ov/3'; 'Int_vov','by_Rs/1'; 'one','R_ok/1'; 'R_s_open','R_ok/2'; ...
     'by_Rs','i_Rs/1'; 'R_ok','i_Rs/2'; 'i_ov','i_net/1'; 'i_Rs','i_net/2'; 'i_net','by_Cov/1'; 'by_Cov','Int_vov/1'; ...
     'i_sum','i_break/1'; 'i_x','i_break/2'; 'i_sum','i_C_on/1'; 'pos_a','i_C_on/2'; 'i_C_on','i_C/1'; 'gate_Q2','i_C/2'; 'i_break','i_C/3'};
for j = 1:size(c, 1), sig(sys, [c{j,1} '/1'], c{j,2}); end
outs = {'V_CE_out', 'v/1'; 'I_C_out', 'i_C/1'; 'V_Cs_out', 'Int_vCs/1'; 'I_L_out', 'Int_iL/1'; 'V_ov_out', 'Int_vov/1'};
for j = 1:5
    blk(sys, 'simulink/Sinks/Out1', outs{j,1});
    sig(sys, outs{j,2}, [outs{j,1} '/1']);
end
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildPhysical(sys, LIB)
% Bus on top, 0 V return at the bottom. L_s feeds the leg (Q1 above, Q2 below, each with its diode).
% D_s joins the top of the leg to node B, D_ov joins node B to node C. C_s sits between node B and the output node.
% C_ov and R_s sit between node C and the bus. D_br is the breakdown of Q2: it conducts above V_br.
% Blocks are placed by hand: arrangeSystem broke a branched electrical node in lab 001 (R2026b).
add_block('built-in/Subsystem', sys);
at = @(x, y, w, h) [x y x+w y+h];
blk(sys, 'simulink/Sources/In1', 'gate_Q2', 'Position', at(60,783,30,14));
blk(sys, 'simulink/Sources/In1', 'D_s_open', 'Position', at(480,43,30,14));
blk(sys, 'simulink/Sources/In1', 'R_s_open', 'Position', at(900,43,30,14));
blk(sys, 'simulink/Sources/In1', 'gate_Q1', 'Position', at(60,433,30,14));
diode = {'Vf', '0.8', 'Ron', '0.02', 'Goff', '1e-9'};  igbt = {'Vf', 'V_on', 'Ron', 'R_on', 'Goff', '1e-9'};
sw = {'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5'};
blk(sys, LIB.V, 'V_bus', 'dc_voltage', 'V_bus', 'Orientation', 'down', 'Position', at(20,840,40,40));
blk(sys, LIB.IS, 'I_L_sense', 'Orientation', 'down', 'Position', at(425,180,40,40));
blk(sys, LIB.L, 'L_s', 'l', 'L_s', 'g', '1e-5', 'Orientation', 'down', 'Position', at(445,280,20,40));
blk(sys, LIB.Q, 'Q1', igbt{:}, 'Position', at(400,415,40,50));
blk(sys, LIB.D, 'D1', diode{:}, 'Orientation', 'up', 'Position', at(520,425,20,30));
blk(sys, LIB.IS, 'I_C_sense', 'Orientation', 'down', 'Position', at(435,650,40,40));
blk(sys, LIB.Q, 'Q2', igbt{:}, 'Position', at(400,765,40,50));
blk(sys, LIB.D, 'D2', diode{:}, 'Orientation', 'up', 'Position', at(520,775,20,30));
blk(sys, LIB.D, 'D_br', 'Vf', 'V_br', 'Ron', '0.02', 'Goff', '1e-9', 'Orientation', 'down', 'Position', at(640,775,20,30));
blk(sys, LIB.I, 'I_load', 'dc_current', 'I_load', 'Orientation', 'down', 'Position', at(850,770,40,40));
blk(sys, LIB.SW, 'D_s_sw', sw{:}, 'Position', at(570,360,40,40));
blk(sys, LIB.D, 'D_s', diode{:}, 'Position', at(680,370,30,20));
blk(sys, LIB.C, 'C_s', 'c', 'C_s', 'r', '0', 'Orientation', 'down', 'Position', at(790,460,20,40));
blk(sys, LIB.D, 'D_ov', diode{:}, 'Position', at(870,370,30,20));
blk(sys, LIB.R, 'R_s', 'R', 'R_s', 'Orientation', 'up', 'Position', at(970,280,20,40));
blk(sys, LIB.SW, 'R_s_sw', sw{:}, 'Orientation', 'up', 'Position', at(960,190,40,40));
blk(sys, LIB.C, 'C_ov', 'c', 'C_ov', 'r', '0', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_start', ...
    'Orientation', 'up', 'Position', at(1090,230,20,40));
blk(sys, LIB.VS, 'VS_ov', 'Position', at(1220,225,40,50));
blk(sys, LIB.VS, 'VS_C', 'Position', at(1220,455,40,50));
blk(sys, LIB.VS, 'VS_CE', 'Position', at(1220,765,40,50));
blk(sys, LIB.PORT, '+', 'Side', 'Right', 'Position', at(1660,123,30,14));
blk(sys, LIB.PORT, '-', 'Side', 'Right', 'Position', at(1660,923,30,14));

% control signals: 15 V on the gates; a fault switch opens when its fault signal is 1
q = {'gate_Q1', 'V_gate1', 'S2PS_Q1', 440; 'gate_Q2', 'V_gate2', 'S2PS_Q2', 790};
for k = 1:2
    blk(sys, 'simulink/Math Operations/Gain', q{k,2}, 'Gain', '15', 'Position', at(200,q{k,4}-15,40,30));
    blk(sys, LIB.S2P, q{k,3}, 'Position', at(300,q{k,4}-10,20,20));
    sig(sys, [q{k,1} '/1'], [q{k,2} '/1']);  sig(sys, [q{k,2} '/1'], [q{k,3} '/1']);
end
q = {'D_s_open', 'one_D', 'ok_D_s', 'S2PS_D_s', 480; 'R_s_open', 'one_R', 'ok_R_s', 'S2PS_R_s', 900};
for k = 1:2
    blk(sys, 'simulink/Sources/Constant', q{k,2}, 'Value', '1', 'Position', at(q{k,5}+5,5,20,20));
    blk(sys, 'simulink/Math Operations/Add', q{k,3}, 'Inputs', '+-', 'Position', at(q{k,5}+90,15,20,40));
    blk(sys, LIB.S2P, q{k,4}, 'Position', at(q{k,5}+160,25,20,20));
    sig(sys, [q{k,2} '/1'], [q{k,3} '/1']);  sig(sys, [q{k,1} '/1'], [q{k,3} '/2']);  sig(sys, [q{k,3} '/1'], [q{k,4} '/1']);
end

% electrical wiring: block, port, block, port  (L1 = LConn(1), R2 = RConn(2))
w = {'V_bus','L1','I_L_sense','L1';      'I_L_sense','R2','L_s','L1'; ...                       % bus and L_s
     'L_s','R1','Q1','R1';               'Q1','R1','D1','R1';        'D1','R1','D_s_sw','L2'; ... % top of the leg
     'D_s_sw','R1','D_s','L1';           'D_s','R1','D_ov','L1';     'D_s','R1','C_s','L1'; ... % node B
     'D_ov','R1','R_s','L1';             'D_ov','R1','C_ov','L1';    'C_ov','L1','VS_ov','L1'; ... % node C
     'R_s','R1','R_s_sw','L2';           'R_s_sw','R1','I_L_sense','L1'; 'C_ov','R1','R_s_sw','R1'; ... % back to the bus
     'C_ov','R1','VS_ov','R2';           'C_ov','R1','+','P'; ...
     'Q1','R2','D1','L1';                'Q1','R2','I_C_sense','L1'; 'D1','L1','C_s','R1'; ...  % output node
     'D1','L1','I_load','L1';            'C_s','L1','VS_C','L1';     'C_s','R1','VS_C','R2'; ...
     'I_C_sense','R2','Q2','R1';         'Q2','R1','D2','R1';        'D2','R1','D_br','L1';  'D_br','L1','VS_CE','L1'; ...
     'V_bus','R1','Q2','R2';             'Q2','R2','D2','L1';        'D2','L1','D_br','R1'; ...  % 0 V return
     'D_br','R1','I_load','R1';          'I_load','R1','VS_CE','R2'; 'VS_CE','R2','-','P'; ...
     'S2PS_Q1','R1','Q1','L1';           'S2PS_Q2','R1','Q2','L1'; ...
     'S2PS_D_s','R1','D_s_sw','L1';      'S2PS_R_s','R1','R_s_sw','L1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end

% measurements: physical signal -> Simulink
m = {'V_CE', 'VS_CE', 'V', 780; 'I_C', 'I_C_sense', 'A', 660; 'V_Cs', 'VS_C', 'V', 480; ...
     'I_L', 'I_L_sense', 'A', 340; 'V_ov', 'VS_ov', 'V', 250};
for j = 1:5
    blk(sys, LIB.P2S, ['PS2S_' m{j,1}], 'Unit', m{j,3}, 'Position', at(1520,m{j,4},30,20));
    wire(sys, m{j,2}, 'R1', ['PS2S_' m{j,1}], 'P');
    blk(sys, 'simulink/Sinks/Out1', [m{j,1} '_out'], 'Position', at(1660,m{j,4}+3,30,14));
    sig(sys, ['PS2S_' m{j,1} '/1'], [m{j,1} '_out/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Undeland snubber cell (lab 013)';
m.Description = ['A half-bridge leg with one Undeland snubber for both switches. A constant load current flows into ' ...
    'the output node. Terminal + is the bus, terminal - is the 0 V return. fault_cmd = 1 applies the chosen fault.'];
groups = {'gStage', 'Power stage'; 'gIGBT', 'IGBTs'; 'gSnub', 'Snubber'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_bus',      'Bus voltage V_bus [V]',                   '400',  'gStage'
  'I_load',     'Load current I_load [A]',                 '24.5', 'gStage'
  'f_sw_kHz',   'Switching frequency f_sw [kHz]',          '20',   'gStage'
  'duty_pct',   'Duty cycle of Q2 [%]',                    '50',   'gStage'
  't_dead_us',  'Dead time t_dead [us]',                   '3',    'gStage'
  'V_on',       'IGBT threshold voltage drop V_on [V]',    '1.5',  'gIGBT'
  'R_on_mOhm',  'IGBT on-resistance R_on [mOhm]',          '20',   'gIGBT'
  'V_br',       'Breakdown voltage V_br [V]',              '1200', 'gIGBT'
  'L_s_uH',     'Snubber inductor L_s [uH]',               '28.5', 'gSnub'
  'C_s_nF',     'Snubber capacitor C_s [nF]',              '129',  'gSnub'
  'C_ov_uF',    'Clamp capacitor C_ov [uF]',               '10',   'gSnub'
  'R_s',        'Reset resistor R_s [Ohm]',                '15',   'gSnub'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'D_s open', 'R_s open'}, ...
    'Value', 'D_s open', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'T_sw = 1e-3/f_sw_kHz;  t_first = T_sw/5;  t_dead = t_dead_us*1e-6;', ...
  'width_1 = 100 - duty_pct - 200*t_dead/T_sw;', ...
  'R_on = R_on_mOhm*1e-3;  L_s = L_s_uH*1e-6;  C_s = C_s_nF*1e-9;  C_ov = C_ov_uF*1e-6;', ...
  'a_C = C_s*R_s/T_sw/2;  a_L = L_s*I_load^2*R_s/T_sw/2;', ...
  'V_ov = (a_C*V_bus + sqrt((a_C*V_bus)^2 + (1 - a_C)*(a_C*V_bus^2 + a_L)))/(1 - a_C);', ...
  'V_start = 0.93*V_ov;', ...
  'F_diode_en = double(fault_mode == 2);  F_res_en = double(fault_mode == 3);', ...
  'assert(I_load > 0 && L_s_uH > 0 && C_s_nF > 0 && C_ov_uF > 0 && R_s > 0, ''I_load, L_s, C_s, C_ov and R_s must be above 0.'');', ...
  'assert(a_C < 1, ''C_s*R_s*f_sw is too large: C_ov would never settle.'');', ...
  'assert(V_br > V_bus + V_ov, ''V_br must be above V_bus + V_ov.'');', ...
  'assert(width_1 > 0, ''The dead time leaves no on-time for Q1.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, cellPath)
% Hand values from the mask values, next to what each model produced in the last healthy cycle.
p = @(name) str2double(get_param(cellPath, name));
V = p('V_bus');  I = p('I_load');  T = 1e-3/p('f_sw_kHz');  D = p('duty_pct')/100;
L = p('L_s_uH')*1e-6;  C = p('C_s_nF')*1e-9;  R = p('R_s');
a = C*R/T/2;  b = L*I^2*R/T/2;
Vov = (a*V + sqrt((a*V)^2 + (1 - a)*(a*V^2 + b)))/(1 - a);       % rms value from the energy balance
hand = [V/L/1e6; I/C/1e6; I + V*sqrt(C/L); V + Vov; Vov; Vov^2/R; nan];

t = ts.Time;  d = squeeze(ts.Data);  if size(d,1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu,:);
r.t = t;  r.V_CE = d(:,1:2);  r.I_C = d(:,3:4);  r.V_Cs = d(:,5:6);  r.I_L = d(:,7:8);  r.V_ov = d(:,9:10);
on  = T/5 + (floor((t_fault - T/5)/T) - 1)*T;      % the turn-on one cycle before the fault cycle
off = on + D*T;  onF = off + (1 - D)*T;  offF = onF + D*T;       % its turn-off, then the first turn-off after the fault
at  = @(x, tx) x(find(t < tx - 1e-12, 1, 'last'));
meas = zeros(7, 2);
t1 = L*I/V;  t2 = C*(V + Vov)/I;
for k = 1:2                                        % 1 = behavioral, 2 = Simscape
    v = r.V_CE(:,k);  i = r.I_C(:,k);  cyc = t >= off - T & t <= off;
    meas(:,k) = [(at(i, on + 0.8*t1) - at(i, on + 0.2*t1))/(0.6*t1)/1e6; (at(v, off + 0.6*t2) - at(v, off + 0.2*t2))/(0.4*t2)/1e6; ...
        max(i(t >= on & t < off)); max(v(t >= off & t < onF)); sqrt(trapz(t(cyc), r.V_ov(cyc,k).^2)/T); ...
        trapz(t(cyc), r.V_ov(cyc,k).^2)/T/R; max(v(t > offF & t < offF + (1 - D)*T))];
end
if strcmp(get_param(cellPath, 'fault_mode'), 'D_s open')
    hand(7) = min(V + 0.8 + I*sqrt(L/C), p('V_br'));            % L_s and C_s swing freely above the bus
end
names = {'slope of I_C at turn-on [A/us]'; 'slope of V_CE at turn-off [V/us]'; 'highest I_C [A]'; 'highest V_CE [V]'; ...
         'rms voltage of C_ov [V]'; 'heat in R_s [W]'; 'first V_CE peak with the fault [V]'};
r.table = table(names, hand, meas(:,1), meas(:,2), 'VariableNames', {'quantity', 'hand', 'behavioral', 'Simscape'});
r.rms_diff_pct = 100*max(sqrt(trapz(t, diff(r.V_CE, 1, 2).^2)/t(end))/V, sqrt(trapz(t, diff(r.I_C, 1, 2).^2)/t(end))/I);

fprintf('\nLab 013 Undeland snubber: hand values against the two models\n');
fprintf('%-34s %9s %12s %9s\n', 'quantity', 'hand', 'behavioral', 'Simscape');
for k = 1:numel(names), fprintf('%-34s %9.2f %12.2f %9.2f\n', names{k}, hand(k), meas(k,1), meas(k,2)); end
fprintf('Largest rms difference between the models (V_CE, I_C): %.3f %%\n', r.rms_diff_pct);
if r.rms_diff_pct > 1
    warning('Circuit013:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.V_CE, r.I_C, r.V_Cs, r.I_L};
label = {'CH1 V_{CE} (V)', 'CH2 I_C (A)', 'CH3 V_{Cs} (V)', 'CH4 I_L (A)'};
t1 = 50e-6;  tg = (t1:1e-8:r.t(end)).';            % even grid for all channels
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, tg*1e6, interp1(r.t, data{k}, tg), 'LineWidth', 1.1);
    h(2).LineStyle = '--';
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [t1 r.t(end)]*1e6);  xline(ax, t_fault*1e6, ':', 'fault');
    if k == 1, legend(ax, h, {'Behavioral', 'Simscape'}, 'Location', 'northwest', 'Orientation', 'horizontal'); end
end
xlabel(tl, 'Time (\mus)');
title(tl, sprintf('Lab 013 Undeland snubber: healthy to %g \\mus, then %s', t_fault*1e6, ...
    strrep(fault_name, '_', '\_')), 'Interpreter', 'tex');
exportgraphics(fig, file, 'Resolution', 150);
close(fig);
end

% ------------------------------------------------------------------------
function blk(sys, lib, name, varargin)
add_block(lib, [sys '/' name], varargin{:});
end

function h = sig(sys, from, to)
h = add_line(sys, from, to, 'autorouting', 'smart');
end

function wire(sys, a, ka, b, kb)
% Physical connection. Port keys: L1, R2, ... (LConn/RConn index); P = only port.
add_line(sys, pport([sys '/' a], ka), pport([sys '/' b], kb), 'autorouting', 'smart');
end

function h = pport(block, key)
ph = get_param(block, 'PortHandles');
if key == "P"
    h = [ph.LConn ph.RConn];  h = h(1);
elseif key(1) == 'L'
    h = ph.LConn(str2double(key(2:end)));
else
    h = ph.RConn(str2double(key(2:end)));
end
end
