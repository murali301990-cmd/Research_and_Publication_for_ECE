function r = build_Circuit_012()
%BUILD_CIRCUIT_012  Lab 012: turn-on snubber (series inductor with a reset path) on an IGBT with an inductive load.
%   Creates Circuit_012_Turn_On_Snubber.slx next to this file, runs it, prints the
%   hand values next to the two models, saves Circuit_012_waveforms.png and opens
%   a 4-channel Scope.
%
%   The masked block Turn_On_Snubber_Cell holds two models of the same circuit:
%     Behavioral_Simulink : the circuit equations, one Integrator block
%     Physical_Simscape   : Simscape Electrical (ee_lib) components
%   The Scope overlays them, so a wiring mistake shows up as two different traces.
%   To build it by mouse, step by step, follow Circuit_012_Turn_On_Snubber_HandsOn_RevA.pdf.
%
%   Needs Simulink, Simscape and Simscape Electrical (written for R2026a or
%   later, tested in R2026b). No powerlib blocks. Re-running overwrites the .slx.

mdl     = 'Circuit_012_Turn_On_Snubber';
here    = fileparts(mfilename('fullpath'));
t_fault = 60e-6;     % fault_cmd steps 0 -> 1 here, while Q1 is on and D_s has no current
t_stop  = 97e-6;     % turn-on at 5, 30 and 55 us healthy; the fault shows at 67.5 us (off) and 80 us (on)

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
LIB.VP   = 'ee_lib/Sources/Pulse Voltage Source';
LIB.VS   = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
LIB.IS   = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
LIB.GND  = ['ee_lib/Connectors &' NL 'References/Electrical Reference'];
LIB.SC   = 'nesl_utility/Solver Configuration';
LIB.S2P  = 'nesl_utility/Simulink-PS Converter';
LIB.P2S  = 'nesl_utility/PS-Simulink Converter';
LIB.PORT = 'nesl_utility/Connection Port';

cellName = 'Turn_On_Snubber_Cell';
cellPath = [mdl '/' cellName];
add_block('built-in/Subsystem', cellPath, 'Position', [220 80 400 400]);
buildBehavioral([cellPath '/Behavioral_Simulink']);
buildPhysical([cellPath '/Physical_Simscape'], LIB);
buildCellWiring(cellPath, LIB);
createMask(cellPath);

%% top level: fault step, ground, solver configuration, scope
blk(mdl, 'simulink/Sources/Step', 'Fault_Step', 'Time', num2str(t_fault), 'Before', '0', 'After', '1', ...
    'Position', [80 225 120 255]);
sig(mdl, 'Fault_Step/1', [cellName '/1']);
blk(mdl, LIB.GND, 'Electrical_Reference', 'Position', [440 440 470 470]);
blk(mdl, LIB.SC,  'Solver_Configuration', 'Position', [300 440 360 470]);
wire(mdl, cellName, 'R2', 'Electrical_Reference', 'P');
wire(mdl, cellName, 'R2', 'Solver_Configuration', 'P');

% cell outputs, each as behavioral then Simscape: 1-2 V_CE, 3-4 I_C, 5-6 V_Ls, 7-8 I_Ds
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', 'Position', [640 90 690 390]);
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
muxes = {'Mux_V', 'Mux_I', 'Mux_L', 'Mux_S'};
for k = 1:4
    blk(mdl, 'simulink/Signal Routing/Mux', muxes{k}, 'Inputs', '2', 'Position', [540 75*k+20 545 75*k+60]);
    a = sig(mdl, sprintf('%s/%d', cellName, 2*k-1), [muxes{k} '/1']);
    b = sig(mdl, sprintf('%s/%d', cellName, 2*k), [muxes{k} '/2']);
    set_param(a, 'Name', 'Behavioral'); set_param(b, 'Name', 'Simscape');
    sig(mdl, [muxes{k} '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', 'Inputs', '8', 'Position', [540 480 545 610]);
for k = 1:8, sig(mdl, sprintf('%s/%d', cellName, k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', 'VariableName', 'c012', 'SaveFormat', 'Timeseries', ...
    'Position', [600 530 680 560]);
sig(mdl, 'Mux_log/1', 'Log/1');

set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '5e-9', ...
    'RelTol', '1e-6', 'ReturnWorkspaceOutputs', 'on');

titles = {'CH1  V_CE', 'CH2  I_C', 'CH3  V_Ls', 'CH4  I_Ds'};
units  = {'V', 'A', 'V', 'A'};
cfg.TimeSpan = '97e-6';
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
r = evaluate(out.c012, t_fault, cellPath);
plotWaveforms(r, t_fault, get_param(cellPath, 'fault_mode'), fullfile(here, 'Circuit_012_waveforms.png'));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildCellWiring(sys, LIB)
% Gate timing and fault logic. Both models get the same three inputs.
blk(sys, 'simulink/Sources/In1', 'fault_cmd');
blk(sys, 'simulink/Sources/Pulse Generator', 'gate', 'PulseType', 'Time based', 'Amplitude', '1', ...
    'Period', 'T_sw', 'PulseWidth', 'duty_pct', 'PhaseDelay', 't_first');
faults = {'F_diode', 'F_ind'};  names = {'D_s_open', 'L_s_short'};
for k = 1:2
    blk(sys, 'simulink/Math Operations/Gain', names{k}, 'Gain', [faults{k} '_en']);
    sig(sys, 'fault_cmd/1', [names{k} '/1']);
end
models = {'Behavioral_Simulink', 'Physical_Simscape'};
for k = 1:2
    sig(sys, 'gate/1', [models{k} '/1']);  sig(sys, 'D_s_open/1', [models{k} '/2']);
    sig(sys, 'L_s_short/1', [models{k} '/3']);
end
names = {'V_CE', 'I_C', 'V_Ls', 'I_Ds'};
suffix = {'_beh', '_ee'};
for j = 1:4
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
% One state, the snubber inductor current i_L. It stays between 0 and I_load, because D_fw stops
% conducting when Q1 carries the whole load current. V_A is the load node while D_fw conducts.
%   V_A   = V_bus + 0.8 + 0.02*I_load
%   v_Ds  = min(V_D, 1e5*i_L)                     0.8 V, and nothing when there is no current
%   v_off = min(V_A + (R_s + 0.02)*i_L + v_Ds, V_br)
%   v     = v_fall + V_on + R_on*I_load  while the gate is on, else v_off
%   L_s di_L/dt = V_A - v
%   A broken diode is V_D = 0.8 + 1e6. A shorted inductor is L_s/1000, and its reset voltage is not shown.
%   Left out: the 0.02 ohm drops change a little while the current rises (below 0.4 V).
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 110]);
in = {'gate_Q1', 'D_s_open', 'L_s_short'};
for k = 1:3, blk(sys, 'simulink/Sources/In1', in{k}); end
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';  K = 'simulink/Sources/Constant';
P = 'simulink/Math Operations/Product';  M = 'simulink/Math Operations/MinMax';  S = 'simulink/Signal Routing/Switch';
add = @(lib, name, varargin) blk(sys, lib, name, varargin{:});
add(['simulink/Sources/Repeating' newline 'Sequence'], 'v_fall', 'rep_seq_t', '[0 t_first-1e-6 t_first-5e-7 t_first t_first+t_v T_sw]', ...
    'rep_seq_y', '[0 0 V_bus-2 V_bus-2 0 0]');
add(K, 'v_Q1', 'Value', 'V_on + R_on*I_load');     add(A, 'v_on', 'Inputs', '++');
add(K, 'V_A', 'Value', 'V_bus + 0.8 + 0.02*I_load');
add(G, 'x_1e6', 'Gain', '1e6');                    add(K, 'V_Ds', 'Value', '0.8');
add(A, 'V_D', 'Inputs', '++');                     add(G, 'x_1e5', 'Gain', '1e5');
add(M, 'v_Ds', 'Function', 'min', 'Inputs', '2');  add(G, 'x_Rs', 'Gain', 'R_s + 0.02');
add(A, 'drop', 'Inputs', '++');                    add(A, 'v_free', 'Inputs', '++');
add(K, 'V_break', 'Value', 'V_br');                add(M, 'v_off', 'Function', 'min', 'Inputs', '2');
add(S, 'v');                                       add(A, 'v_L', 'Inputs', '+-');
add(G, 'inv_Ls', 'Gain', '1/L_s');                 add(G, 'x_999', 'Gain', '999');
add(K, 'one', 'Value', '1');                       add(A, 'short_1000', 'Inputs', '++');
add(P, 'di_dt');
add('simulink/Continuous/Integrator', 'Int_iL', 'InitialCondition', '0', 'LimitOutput', 'on', ...
    'UpperSaturationLimit', 'I_load', 'LowerSaturationLimit', '0', 'ShowSaturationPort', 'on');
% outputs
add(A, 'not_short', 'Inputs', '+-');               add(P, 'drop_seen');
add(A, 'v_free_seen', 'Inputs', '++');             add(M, 'v_off_seen', 'Function', 'min', 'Inputs', '2');
add(S, 'v_CE');                                    add(A, 'v_reset', 'Inputs', '+--');
add(G, 'inv_Rs', 'Gain', '1/(R_s + 0.02)');
add('simulink/Discontinuities/Saturation', 'i_D', 'UpperLimit', 'inf', 'LowerLimit', '0');
add(A, 'i_break', 'Inputs', '+-');                 add(P, 'i_break_seen');  add(P, 'i_D_seen');
add(K, 'zero', 'Value', '0');                      add(S, 'i_C');           add(S, 'i_Ds');
add(A, 'v_Ls_free', 'Inputs', '+-');               add(S, 'v_Ls_on');       add(P, 'v_Ls');
c = {'v_fall','v_on/1'; 'v_Q1','v_on/2'; 'D_s_open','x_1e6/1'; 'V_Ds','V_D/1'; 'x_1e6','V_D/2'; ...
     'Int_iL','x_1e5/1'; 'V_D','v_Ds/1'; 'x_1e5','v_Ds/2'; 'Int_iL','x_Rs/1'; 'x_Rs','drop/1'; 'v_Ds','drop/2'; ...
     'V_A','v_free/1'; 'drop','v_free/2'; 'v_free','v_off/1'; 'V_break','v_off/2'; ...
     'v_on','v/1'; 'gate_Q1','v/2'; 'v_off','v/3'; 'V_A','v_L/1'; 'v','v_L/2'; 'v_L','inv_Ls/1'; ...
     'L_s_short','x_999/1'; 'one','short_1000/1'; 'x_999','short_1000/2'; 'inv_Ls','di_dt/1'; 'short_1000','di_dt/2'; ...
     'di_dt','Int_iL/1'; 'one','not_short/1'; 'L_s_short','not_short/2'; 'drop','drop_seen/1'; 'not_short','drop_seen/2'; ...
     'V_A','v_free_seen/1'; 'drop_seen','v_free_seen/2'; 'v_free_seen','v_off_seen/1'; 'V_break','v_off_seen/2'; ...
     'v_on','v_CE/1'; 'gate_Q1','v_CE/2'; 'v_off_seen','v_CE/3'; ...
     'v_off','v_reset/1'; 'V_A','v_reset/2'; 'v_Ds','v_reset/3'; 'v_reset','inv_Rs/1'; 'inv_Rs','i_D/1'; ...
     'Int_iL','i_break/1'; 'i_D','i_break/2'; 'i_break','i_break_seen/1'; 'not_short','i_break_seen/2'; ...
     'i_D','i_D_seen/1'; 'not_short','i_D_seen/2'; 'Int_iL','i_C/1'; 'gate_Q1','i_C/2'; 'i_break_seen','i_C/3'; ...
     'zero','i_Ds/1'; 'gate_Q1','i_Ds/2'; 'i_D_seen','i_Ds/3'; 'V_A','v_Ls_free/1'; 'v_CE','v_Ls_free/2'; ...
     'zero','v_Ls_on/1'; 'v_Ls_free','v_Ls_on/3'; 'v_Ls_on','v_Ls/1'; 'not_short','v_Ls/2'};
for j = 1:size(c, 1), sig(sys, [c{j,1} '/1'], c{j,2}); end
sig(sys, 'Int_iL/2', 'v_Ls_on/2');                 % 1 while i_L is at I_load: D_fw is off, L_s has no voltage
outs = {'V_CE_out', 'v_CE/1'; 'I_C_out', 'i_C/1'; 'V_Ls_out', 'v_Ls/1'; 'I_Ds_out', 'i_Ds/1'};
for j = 1:4
    blk(sys, 'simulink/Sinks/Out1', outs{j,1});
    sig(sys, outs{j,2}, [outs{j,1} '/1']);
end
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildPhysical(sys, LIB)
% Bus on top, 0 V return at the bottom. I_load and D_fw sit between the bus and the load node.
% L_s joins the load node to the collector. Reset path beside it: I_S_sense, R_s, D_s, upwards.
% V_fall sits on top of the ideal IGBT: V_CE then falls to zero in t_v, as in a real IGBT.
% D_br is the breakdown of the IGBT: it conducts above V_br.
% Blocks are placed by hand: arrangeSystem broke a branched electrical node in lab 001 (R2026b).
add_block('built-in/Subsystem', sys);
at = @(x, y, w, h) [x y x+w y+h];
blk(sys, 'simulink/Sources/In1', 'gate_Q1', 'Position', at(270,783,30,14));
blk(sys, 'simulink/Sources/In1', 'D_s_open', 'Position', at(700,263,30,14));
blk(sys, 'simulink/Sources/In1', 'L_s_short', 'Position', at(120,323,30,14));
diode = {'Vf', '0.8', 'Ron', '0.02', 'Goff', '1e-9'};
blk(sys, LIB.V, 'V_bus', 'dc_voltage', 'V_bus', 'Orientation', 'down', 'Position', at(60,560,40,40));
blk(sys, LIB.I, 'I_load', 'dc_current', 'I_load', 'Orientation', 'up', 'Position', at(200,120,40,40));
blk(sys, LIB.D, 'D_fw', diode{:}, 'Orientation', 'up', 'Position', at(330,125,20,30));
sw = {'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5'};
blk(sys, LIB.SW, 'L_s_sw', sw{:}, 'Orientation', 'down', 'Position', at(320,320,40,40));
blk(sys, LIB.L, 'L_s', 'l', 'L_s', 'g', '1e-5', 'Orientation', 'down', 'Position', at(500,320,20,40));
blk(sys, LIB.IS, 'I_C_sense', 'Orientation', 'down', 'Position', at(490,540,40,40));
blk(sys, LIB.VP, 'V_fall', 'V2', 'V_bus - 2', 'TD', 't_first - 1e-6', 'TR', '5e-7', 'PW', '5e-7', 'TF', 't_v', ...
    'PER', 'T_sw', 'Orientation', 'down', 'Position', at(490,660,40,40));
blk(sys, LIB.Q, 'Q1', 'Vf', 'V_on', 'Ron', 'R_on', 'Goff', '1e-9', 'Position', at(490,765,40,50));
blk(sys, LIB.D, 'D_br', 'Vf', 'V_br', 'Ron', '0.02', 'Goff', '1e-9', 'Orientation', 'down', 'Position', at(700,720,20,30));
blk(sys, LIB.D, 'D_s', diode{:}, 'Orientation', 'up', 'Position', at(960,190,20,30));
blk(sys, LIB.SW, 'D_s_sw', sw{:}, 'Orientation', 'up', 'Position', at(950,280,40,40));
blk(sys, LIB.R, 'R_s', 'R', 'R_s', 'Orientation', 'up', 'Position', at(960,370,20,40));
blk(sys, LIB.IS, 'I_S_sense', 'Orientation', 'up', 'Position', at(950,450,40,40));
blk(sys, LIB.VS, 'VS_L', 'Position', at(1180,320,40,50));
blk(sys, LIB.VS, 'VS_CE', 'Position', at(1180,710,40,50));
blk(sys, LIB.PORT, '+', 'Side', 'Right', 'Position', at(1600,63,30,14));
blk(sys, LIB.PORT, '-', 'Side', 'Right', 'Position', at(1600,883,30,14));

% control signals: 15 V on the gate; D_s_sw opens and L_s_sw closes when its fault signal is 1
blk(sys, 'simulink/Math Operations/Gain', 'V_gate', 'Gain', '15', 'Position', at(330,775,40,30));
blk(sys, LIB.S2P, 'S2PS_Q1', 'Position', at(410,780,20,20));
sig(sys, 'gate_Q1/1', 'V_gate/1');  sig(sys, 'V_gate/1', 'S2PS_Q1/1');
blk(sys, 'simulink/Sources/Constant', 'one', 'Value', '1', 'Position', at(710,205,20,20));
blk(sys, 'simulink/Math Operations/Add', 'ok_D_s', 'Inputs', '+-', 'Position', at(785,240,20,40));
blk(sys, LIB.S2P, 'S2PS_D_s', 'Position', at(840,250,20,20));
sig(sys, 'one/1', 'ok_D_s/1');  sig(sys, 'D_s_open/1', 'ok_D_s/2');  sig(sys, 'ok_D_s/1', 'S2PS_D_s/1');
blk(sys, LIB.S2P, 'S2PS_L_s', 'Position', at(200,320,20,20));
sig(sys, 'L_s_short/1', 'S2PS_L_s/1');

% electrical wiring: block, port, block, port  (L1 = LConn(1), R2 = RConn(2))
w = {'V_bus','L1','I_load','R1';         'V_bus','L1','D_fw','R1';   'D_fw','R1','+','P'; ...   % bus
     'I_load','L1','D_fw','L1';          'D_fw','L1','L_s_sw','L2'; ...                         % load node
     'L_s_sw','L2','L_s','L1';           'L_s','L1','D_s','R1';      'D_s','R1','VS_L','L1'; ...
     'L_s_sw','R1','L_s','R1';           'L_s','R1','I_C_sense','L1'; ...                       % collector side
     'L_s','R1','I_S_sense','L1';        'L_s','R1','VS_L','R2'; ...
     'I_S_sense','R2','R_s','L1';        'R_s','R1','D_s_sw','L2';   'D_s_sw','R1','D_s','L1'; ... % reset path
     'I_C_sense','R2','V_fall','L1';     'V_fall','L1','D_br','L1';  'D_br','L1','VS_CE','L1'; ... % IGBT
     'V_fall','R1','Q1','R1';            'V_bus','R1','Q1','R2';     'Q1','R2','D_br','R1'; ...  % 0 V return
     'D_br','R1','VS_CE','R2';           'VS_CE','R2','-','P'; ...
     'S2PS_Q1','R1','Q1','L1';           'S2PS_D_s','R1','D_s_sw','L1';  'S2PS_L_s','R1','L_s_sw','L1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end

% measurements: physical signal -> Simulink
m = {'V_CE', 'VS_CE', 'V', 720; 'I_C', 'I_C_sense', 'A', 590; ...
     'V_Ls', 'VS_L', 'V', 340; 'I_Ds', 'I_S_sense', 'A', 480};
for j = 1:4
    blk(sys, LIB.P2S, ['PS2S_' m{j,1}], 'Unit', m{j,3}, 'Position', at(1480,m{j,4},30,20));
    wire(sys, m{j,2}, 'R1', ['PS2S_' m{j,1}], 'P');
    blk(sys, 'simulink/Sinks/Out1', [m{j,1} '_out'], 'Position', at(1600,m{j,4}+3,30,14));
    sig(sys, ['PS2S_' m{j,1} '/1'], [m{j,1} '_out/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Turn-on snubber cell (lab 012)';
m.Description = ['An IGBT switches a constant load current. L_s, D_s and R_s form the turn-on snubber. ' ...
    'Terminal + is the bus, terminal - is the 0 V return. fault_cmd = 1 applies the chosen fault.'];
groups = {'gStage', 'Power stage'; 'gIGBT', 'IGBT'; 'gSnub', 'Snubber'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_bus',      'Bus voltage V_bus [V]',                   '380',  'gStage'
  'I_load',     'Load current I_load [A]',                 '8.5',  'gStage'
  'f_sw_kHz',   'Switching frequency f_sw [kHz]',          '40',   'gStage'
  'duty_pct',   'Duty cycle D [%]',                        '50',   'gStage'
  'V_on',       'IGBT threshold voltage drop V_on [V]',    '1.5',  'gIGBT'
  'R_on_mOhm',  'IGBT on-resistance R_on [mOhm]',          '20',   'gIGBT'
  't_v_ns',     'Voltage fall time at turn-on t_v [ns]',   '200',  'gIGBT'
  'V_br',       'Breakdown voltage V_br [V]',              '700',  'gIGBT'
  'L_s_uH',     'Snubber inductor L_s [uH]',               '32',   'gSnub'
  'R_s',        'Reset resistor R_s [Ohm]',                '10',   'gSnub'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'D_s open', 'L_s short'}, ...
    'Value', 'D_s open', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'T_sw = 1e-3/f_sw_kHz;  t_first = T_sw/5;', ...
  'R_on = R_on_mOhm*1e-3;  t_v = t_v_ns*1e-9;  L_s = L_s_uH*1e-6;', ...
  'F_diode_en = double(fault_mode == 2);  F_ind_en = double(fault_mode == 3);', ...
  'assert(L_s_uH > 0 && R_s > 0, ''L_s and R_s must be above 0.'');', ...
  'assert(V_br > V_bus + 2, ''V_br must be above the bus voltage.'');', ...
  'assert(T_sw*duty_pct/100 > t_v && T_sw*(1 - duty_pct/100) > 1.1e-6 && t_first > 1.1e-6, ''On-time or off-time is too short.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, cellPath)
% Hand values from the mask values, next to what each model produced in the last healthy cycle.
p = @(name) str2double(get_param(cellPath, name));
V = p('V_bus');  I = p('I_load');  T = 1e-3/p('f_sw_kHz');  D = p('duty_pct')/100;  Vbr = p('V_br');
tv = p('t_v_ns')*1e-9;  L = p('L_s_uH')*1e-6;  R = p('R_s') + 0.02;
VA = V + 0.8 + 0.02*I;                             % load node while D_fw conducts
tau = L/R;  a = I + 0.8/R;  b = 0.8/R;             % reset current: a*exp(-t/tau) - b, until it reaches zero
tr = min((1 - D)*T, tau*log(a/b));
left = max(0, a*exp(-(1 - D)*T/tau) - b);
hand = nan(6, 1);
long = L >= V*tv/(2*I);                            % the current reaches I_load after V_CE has fallen
if long
    hand(1) = V/L/1e6;
    hand(4) = (left*V*tv/2 + V^2*tv^2/(24*L))*1e6;
end
hand(2) = min(VA + 0.8 + I*R, Vbr);
hand(3) = left;
hand(5) = p('R_s')*(a^2*tau/2*(1 - exp(-2*tr/tau)) - 2*a*b*tau*(1 - exp(-tr/tau)) + b^2*tr)/T;

t = ts.Time;  d = squeeze(ts.Data);  if size(d,1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu,:);
r.t = t;  r.V_CE = d(:,1:2);  r.I_C = d(:,3:4);  r.V_Ls = d(:,5:6);  r.I_Ds = d(:,7:8);
on  = T/5 + floor((t_fault - T/5)/T)*T;            % last healthy turn-on; the fault comes in this cycle or the next
off = on + D*T;  if off < t_fault, off = off + T; end      % first turn-off with the fault
onB = off + (1 - D)*T;                             % first turn-on after it
at  = @(x, tx) x(find(t < tx - 1e-12, 1, 'last'));
E   = @(y, a, b) trapz(t(t >= a & t <= b), y(t >= a & t <= b));
x = L*I/V - tv/2;  w = on + tv + [0.1 0.8]*max(x, 0);      % straight part of the current rise
mode = get_param(cellPath, 'fault_mode');
if strcmp(mode, 'L_s short'), wf = [onB, onB + tv]; else, wf = [off, off + 1.5*L*I/(Vbr - VA) + 1e-7]; end
meas = zeros(6, 2);
for k = 1:2                                        % 1 = behavioral, 2 = Simscape
    v = r.V_CE(:,k);  i = r.I_C(:,k);
    meas(:,k) = [(at(i, w(2)) - at(i, w(1)))/max(diff(w), eps)/1e6; max(v(t >= on - (1-D)*T - 1e-9 & t < on)); ...
        at(r.I_Ds(:,k), on); E(v.*i, on, on + tv)*1e6; E(r.I_Ds(:,k).^2*p('R_s'), on - (1-D)*T - 1e-9, on)/T; ...
        E(v.*i, wf(1), wf(2))*1e6];
end
if strcmp(mode, 'D_s open')
    hand(6) = L*I^2/2*Vbr/(Vbr - VA)*1e6;          % the energy of L_s, plus what the bus adds meanwhile
elseif strcmp(mode, 'L_s short')
    hand(6) = V*I*tv/2*1e6;
end
names = {'slope of I_C at turn-on [A/us]'; 'highest V_CE at turn-off [V]'; 'reset current left at turn-on [A]'; ...
         'turn-on heat in the IGBT [uJ]'; 'heat in R_s [W]'; 'heat pulse with the fault [uJ]'};
r.table = table(names, hand, meas(:,1), meas(:,2), 'VariableNames', {'quantity', 'hand', 'behavioral', 'Simscape'});
r.rms_diff_pct = 100*sqrt(trapz(t, diff(r.V_CE, 1, 2).^2)/t(end))/V;

fprintf('\nLab 012 turn-on snubber: hand values against the two models\n');
fprintf('%-34s %9s %12s %9s\n', 'quantity', 'hand', 'behavioral', 'Simscape');
for k = 1:numel(names), fprintf('%-34s %9.2f %12.2f %9.2f\n', names{k}, hand(k), meas(k,1), meas(k,2)); end
fprintf('V_CE rms difference between the models: %.3f %% of V_bus\n', r.rms_diff_pct);
if r.rms_diff_pct > 1
    warning('Circuit012:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.V_CE, r.I_C, r.V_Ls, r.I_Ds};
label = {'CH1 V_{CE} (V)', 'CH2 I_C (A)', 'CH3 V_{Ls} (V)', 'CH4 I_{Ds} (A)'};
t1 = 25e-6;  tg = (t1:2e-9:r.t(end)).';            % even grid for all channels
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, tg*1e6, interp1(r.t, data{k}, tg), 'LineWidth', 1.1);
    h(2).LineStyle = '--';
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [t1 r.t(end)]*1e6);  xline(ax, t_fault*1e6, ':', 'fault');
    if k == 1, legend(ax, h, {'Behavioral', 'Simscape'}, 'Location', 'northwest', 'Orientation', 'horizontal'); end
end
xlabel(tl, 'Time (\mus)');
title(tl, sprintf('Lab 012 turn-on snubber: healthy to %g \\mus, then %s', t_fault*1e6, ...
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
