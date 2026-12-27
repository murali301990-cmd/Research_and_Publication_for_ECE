function r = build_Circuit_011()
%BUILD_CIRCUIT_011  Lab 011: turn-off snubber (polarized RCD) on an IGBT with an inductive load.
%   Creates Circuit_011_Turn_Off_RCD.slx next to this file, runs it, prints the
%   hand values next to the two models, saves Circuit_011_waveforms.png and opens
%   a 4-channel Scope.
%
%   The masked block Turn_Off_RCD_Cell holds two models of the same circuit:
%     Behavioral_Simulink : the circuit equations, one Integrator block
%     Physical_Simscape   : Simscape Electrical (ee_lib) components
%   The Scope overlays them, so a wiring mistake shows up as two different traces.
%   To build it by mouse, step by step, follow Circuit_011_Turn_Off_RCD_HandsOn_RevA.pdf.
%
%   Needs Simulink, Simscape and Simscape Electrical (written for R2026a or
%   later, tested in R2026b). No powerlib blocks. Re-running overwrites the .slx.

mdl     = 'Circuit_011_Turn_Off_RCD';
here    = fileparts(mfilename('fullpath'));
t_fault = 75e-6;     % fault_cmd steps 0 -> 1 here, while the IGBT is off and the snubber is at rest
t_stop  = 125e-6;    % turn-off at 25 and 65 us healthy, at 105 us with the fault

load_system('simulink'); load_system('ee_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
% on a re-run the .slx from last time is on the path; it is about to be overwritten
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');
new_system(mdl);
warning(ws);

NL = newline;
LIB.C    = 'ee_lib/Passive/Capacitor';
LIB.R    = 'ee_lib/Passive/Resistor';
LIB.D    = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
LIB.Q    = ['ee_lib/Semiconductors &' NL 'Converters/IGBT' NL '(Ideal,' NL 'Switching)'];
LIB.SW   = 'ee_lib/Switches & Breakers/SPST Switch';
LIB.V    = 'ee_lib/Sources/Voltage Source';
LIB.I    = 'ee_lib/Sources/Current Source';
LIB.IP   = 'ee_lib/Sources/Pulse Current Source';
LIB.VS   = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
LIB.IS   = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
LIB.GND  = ['ee_lib/Connectors &' NL 'References/Electrical Reference'];
LIB.SC   = 'nesl_utility/Solver Configuration';
LIB.S2P  = 'nesl_utility/Simulink-PS Converter';
LIB.P2S  = 'nesl_utility/PS-Simulink Converter';
LIB.PORT = 'nesl_utility/Connection Port';

cellName = 'Turn_Off_RCD_Cell';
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

% cell outputs, each as behavioral then Simscape: 1-2 V_CE, 3-4 I_C, 5-6 I_Cs, 7-8 V_Cs
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', 'Position', [640 90 690 390]);
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
muxes = {'Mux_V', 'Mux_I', 'Mux_S', 'Mux_C'};
for k = 1:4
    blk(mdl, 'simulink/Signal Routing/Mux', muxes{k}, 'Inputs', '2', 'Position', [540 75*k+20 545 75*k+60]);
    a = sig(mdl, sprintf('%s/%d', cellName, 2*k-1), [muxes{k} '/1']);
    b = sig(mdl, sprintf('%s/%d', cellName, 2*k), [muxes{k} '/2']);
    set_param(a, 'Name', 'Behavioral'); set_param(b, 'Name', 'Simscape');
    sig(mdl, [muxes{k} '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', 'Inputs', '8', 'Position', [540 480 545 610]);
for k = 1:8, sig(mdl, sprintf('%s/%d', cellName, k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', 'VariableName', 'c011', 'SaveFormat', 'Timeseries', ...
    'Position', [600 530 680 560]);
sig(mdl, 'Mux_log/1', 'Log/1');

set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '5e-9', ...
    'RelTol', '1e-6', 'ReturnWorkspaceOutputs', 'on');

titles = {'CH1  V_CE', 'CH2  I_C', 'CH3  I_Cs', 'CH4  V_Cs'};
units  = {'V', 'A', 'A', 'V'};
cfg.TimeSpan = '125e-6';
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
r = evaluate(out.c011, t_fault, cellPath);
plotWaveforms(r, t_fault, get_param(cellPath, 'fault_mode'), fullfile(here, 'Circuit_011_waveforms.png'));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildCellWiring(sys, LIB)
% Gate timing and fault logic. Both models get the same three inputs.
blk(sys, 'simulink/Sources/In1', 'fault_cmd');
blk(sys, 'simulink/Sources/Pulse Generator', 'gate', 'PulseType', 'Time based', 'Amplitude', '1', ...
    'Period', 'T_sw', 'PulseWidth', 'duty_pct', 'PhaseDelay', 't_first');
faults = {'F_diode', 'F_res'};  names = {'D_s_open', 'R_s_open'};
for k = 1:2
    blk(sys, 'simulink/Math Operations/Gain', names{k}, 'Gain', [faults{k} '_en']);
    sig(sys, 'fault_cmd/1', [names{k} '/1']);
end
models = {'Behavioral_Simulink', 'Physical_Simscape'};
for k = 1:2
    sig(sys, 'gate/1', [models{k} '/1']);  sig(sys, 'D_s_open/1', [models{k} '/2']);
    sig(sys, 'R_s_open/1', [models{k} '/3']);
end
names = {'V_CE', 'I_C', 'I_Cs', 'V_Cs'};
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
% One state, the snubber capacitor voltage v_C. i is the load current that the IGBT no longer carries.
%   i     = I_load - i_tail
%   drop  = min(R*i, V_D + 0.02*i)              i takes R_s or D_s, whichever needs less voltage
%   v_CE  = V_on + R_on*I_load  while the gate is on
%   v_CE  = min(v_C + drop, V_bus + 0.8 + 0.02*i)  while it is off
%   C_s dv_C/dt = i_s = (v_CE - v_C)/R + max(0, (v_CE - v_C - V_D)/0.02)
%   A broken resistor is R = R_s + 1e9, a broken diode is V_D = 0.8 + 1e6.
%   Left out: the extra 0.02 ohm drop of the discharge current while the IGBT is on (below 0.1 V).
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 110]);
in = {'gate_Q1', 'D_s_open', 'R_s_open'};
for k = 1:3, blk(sys, 'simulink/Sources/In1', in{k}); end
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';  K = 'simulink/Sources/Constant';
P = 'simulink/Math Operations/Product';  M = 'simulink/Math Operations/MinMax';  S = 'simulink/Signal Routing/Switch';
add = @(lib, name, varargin) blk(sys, lib, name, varargin{:});
add(K, 'I_load', 'Value', 'I_load');
add(['simulink/Sources/Repeating' newline 'Sequence'], 'i_tail', 'rep_seq_t', '[0 t_top-2e-7 t_top-1e-7 t_top t_top+t_f T_sw]', ...
    'rep_seq_y', '[0 0 I_load I_load 0 0]');
add(A, 'i_free', 'Inputs', '+-');
add(G, 'x_1e9', 'Gain', '1e9');                    add(K, 'R_s', 'Value', 'R_s');
add(A, 'R', 'Inputs', '++');                       add(P, 'v_R_path');
add(G, 'x_1e6', 'Gain', '1e6');                    add(K, 'V_Ds', 'Value', '0.8');
add(A, 'V_D', 'Inputs', '++');                     add(G, 'x_Rd', 'Gain', '0.02');
add(A, 'v_D_path', 'Inputs', '++');                add(M, 'drop', 'Function', 'min', 'Inputs', '2');
add(A, 'v_free', 'Inputs', '++');                  add(K, 'V_top', 'Value', 'V_bus + 0.8');
add(A, 'v_limit', 'Inputs', '++');                 add(M, 'v_off', 'Function', 'min', 'Inputs', '2');
add(K, 'v_on', 'Value', 'V_on + R_on*I_load');     add(S, 'v_CE');
add(A, 'v_Rs', 'Inputs', '+-');                    add(P, 'i_Rs', 'Inputs', '*/');
add(A, 'v_over', 'Inputs', '+-');                  add(G, 'inv_Rd', 'Gain', '1/0.02');
add('simulink/Discontinuities/Saturation', 'i_Ds', 'UpperLimit', 'inf', 'LowerLimit', '0', 'ZeroCross', 'off');
add(A, 'i_s', 'Inputs', '++');                     add(G, 'inv_Cs', 'Gain', '1/C_s');
add('simulink/Continuous/Integrator', 'Int_vC', 'InitialCondition', 'V_bus');
add(A, 'i_on', 'Inputs', '+-');                    add(S, 'i_C');
c = {'I_load','i_free/1'; 'i_tail','i_free/2'; 'R_s_open','x_1e9/1'; 'R_s','R/1'; 'x_1e9','R/2'; ...
     'i_free','v_R_path/1'; 'R','v_R_path/2'; 'D_s_open','x_1e6/1'; 'V_Ds','V_D/1'; 'x_1e6','V_D/2'; ...
     'i_free','x_Rd/1'; 'x_Rd','v_D_path/1'; 'V_D','v_D_path/2'; 'v_R_path','drop/1'; 'v_D_path','drop/2'; ...
     'Int_vC','v_free/1'; 'drop','v_free/2'; 'V_top','v_limit/1'; 'x_Rd','v_limit/2'; ...
     'v_free','v_off/1'; 'v_limit','v_off/2'; 'v_on','v_CE/1'; 'gate_Q1','v_CE/2'; 'v_off','v_CE/3'; ...
     'v_CE','v_Rs/1'; 'Int_vC','v_Rs/2'; 'v_Rs','i_Rs/1'; 'R','i_Rs/2'; 'v_Rs','v_over/1'; 'V_D','v_over/2'; ...
     'v_over','inv_Rd/1'; 'inv_Rd','i_Ds/1'; 'i_Rs','i_s/1'; 'i_Ds','i_s/2'; 'i_s','inv_Cs/1'; 'inv_Cs','Int_vC/1'; ...
     'I_load','i_on/1'; 'i_s','i_on/2'; 'i_on','i_C/1'; 'gate_Q1','i_C/2'; 'i_tail','i_C/3'};
for j = 1:size(c, 1), sig(sys, [c{j,1} '/1'], c{j,2}); end
outs = {'V_CE_out', 'v_CE/1'; 'I_C_out', 'i_C/1'; 'I_Cs_out', 'i_s/1'; 'V_Cs_out', 'Int_vC/1'};
for j = 1:4
    blk(sys, 'simulink/Sinks/Out1', outs{j,1});
    sig(sys, outs{j,2}, [outs{j,1} '/1']);
end
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildPhysical(sys, LIB)
% Bus on top, 0 V return at the bottom. I_load and D_fw sit between the bus and the load node.
% I_tail runs beside the ideal IGBT: it takes over the load current just before the gate goes off
% and then falls to zero in t_f, as the current of a real IGBT does.
% Snubber from the load node to 0 V: D_s and R_s side by side, then C_s.
% Blocks are placed by hand: arrangeSystem broke a branched electrical node in lab 001 (R2026b).
add_block('built-in/Subsystem', sys);
at = @(x, y, w, h) [x y x+w y+h];
blk(sys, 'simulink/Sources/In1', 'gate_Q1', 'Position', at(300,473,30,14));
blk(sys, 'simulink/Sources/In1', 'D_s_open', 'Position', at(560,263,30,14));
blk(sys, 'simulink/Sources/In1', 'R_s_open', 'Position', at(920,263,30,14));
diode = {'Vf', '0.8', 'Ron', '0.02', 'Goff', '1e-9'};
blk(sys, LIB.V, 'V_bus', 'dc_voltage', 'V_bus', 'Orientation', 'down', 'Position', at(60,400,40,40));
blk(sys, LIB.I, 'I_load', 'dc_current', 'I_load', 'Orientation', 'up', 'Position', at(200,120,40,40));
blk(sys, LIB.D, 'D_fw', diode{:}, 'Orientation', 'up', 'Position', at(330,125,20,30));
blk(sys, LIB.IS, 'I_C_sense', 'Orientation', 'down', 'Position', at(490,330,40,40));
blk(sys, LIB.Q, 'Q1', 'Vf', 'V_on', 'Ron', 'R_on', 'Goff', '1e-9', 'Position', at(490,455,40,50));
blk(sys, LIB.IP, 'I_tail', 'I2', 'I_load', 'TD', 't_top - 2e-7', 'TR', '1e-7', 'PW', '1e-7', 'TF', 't_f', ...
    'PER', 'T_sw', 'Orientation', 'down', 'Position', at(610,460,40,40));
sw = {'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5', 'Orientation', 'down'};
blk(sys, LIB.SW, 'D_s_sw', sw{:}, 'Position', at(760,250,40,40));
blk(sys, LIB.D, 'D_s', diode{:}, 'Orientation', 'down', 'Position', at(770,345,20,30));
blk(sys, LIB.SW, 'R_s_sw', sw{:}, 'Position', at(1110,250,40,40));
blk(sys, LIB.R, 'R_s', 'R', 'R_s', 'Orientation', 'down', 'Position', at(1120,340,20,40));
blk(sys, LIB.IS, 'I_S_sense', 'Orientation', 'down', 'Position', at(760,440,40,40));
blk(sys, LIB.C, 'C_s', 'c', 'C_s', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_bus', ...
    'Orientation', 'down', 'Position', at(770,540,20,40));
blk(sys, LIB.VS, 'VS_C', 'Position', at(1220,535,40,50));
blk(sys, LIB.VS, 'VS_CE', 'Position', at(1340,400,40,50));
blk(sys, LIB.PORT, '+', 'Side', 'Right', 'Position', at(1600,103,30,14));
blk(sys, LIB.PORT, '-', 'Side', 'Right', 'Position', at(1600,683,30,14));

% control signals: 15 V on the gate; a fault switch opens when its fault signal is 1
blk(sys, 'simulink/Math Operations/Gain', 'V_gate', 'Gain', '15', 'Position', at(360,465,40,30));
blk(sys, LIB.S2P, 'S2PS_Q1', 'Position', at(430,470,20,20));
sig(sys, 'gate_Q1/1', 'V_gate/1');  sig(sys, 'V_gate/1', 'S2PS_Q1/1');
x = [610 970];  f = {'D_s_open', 'R_s_open'};  s = {'D_s_sw', 'R_s_sw'};
for k = 1:2
    blk(sys, 'simulink/Sources/Constant', ['one_' s{k}], 'Value', '1', 'Position', at(x(k)-40,205,20,20));
    blk(sys, 'simulink/Math Operations/Add', ['ok_' s{k}], 'Inputs', '+-', 'Position', at(x(k)+35,240,20,40));
    blk(sys, LIB.S2P, ['S2PS_' s{k}], 'Position', at(x(k)+85,250,20,20));
    sig(sys, ['one_' s{k} '/1'], ['ok_' s{k} '/1']);  sig(sys, [f{k} '/1'], ['ok_' s{k} '/2']);
    sig(sys, ['ok_' s{k} '/1'], ['S2PS_' s{k} '/1']);
end

% electrical wiring: block, port, block, port  (L1 = LConn(1), R2 = RConn(2))
w = {'V_bus','L1','I_load','R1';         'V_bus','L1','D_fw','R1';   'D_fw','R1','+','P'; ...   % bus
     'I_load','L1','D_fw','L1';          'D_fw','L1','I_C_sense','L1'; ...                      % load node
     'D_fw','L1','D_s_sw','L2';          'D_s_sw','L2','R_s_sw','L2'; ...
     'R_s_sw','L2','VS_CE','L1'; ...
     'I_C_sense','R2','Q1','R1';         'Q1','R1','I_tail','L1'; ...                           % collector
     'V_bus','R1','Q1','R2';             'Q1','R2','I_tail','R1'; ...                           % 0 V return
     'I_tail','R1','C_s','R1';           'C_s','R1','VS_C','R2'; ...
     'VS_C','R2','VS_CE','R2';           'VS_CE','R2','-','P'; ...
     'D_s_sw','R1','D_s','L1';           'R_s_sw','R1','R_s','L1'; ...                          % snubber
     'D_s','R1','I_S_sense','L1';        'R_s','R1','I_S_sense','L1'; ...
     'I_S_sense','R2','C_s','L1';        'C_s','L1','VS_C','L1'; ...
     'S2PS_Q1','R1','Q1','L1';           'S2PS_D_s_sw','R1','D_s_sw','L1';  'S2PS_R_s_sw','R1','R_s_sw','L1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end

% measurements: physical signal -> Simulink
m = {'V_CE', 'VS_CE', 'V', 360; 'I_C', 'I_C_sense', 'A', 40; ...
     'I_Cs', 'I_S_sense', 'A', 150; 'V_Cs', 'VS_C', 'V', 520};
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
m.Type = 'Turn-off RCD snubber cell (lab 011)';
m.Description = ['An IGBT switches a constant load current. D_s, C_s and R_s form the turn-off snubber. ' ...
    'Terminal + is the bus, terminal - is the 0 V return. fault_cmd = 1 applies the chosen fault.'];
groups = {'gStage', 'Power stage'; 'gIGBT', 'IGBT'; 'gSnub', 'Snubber'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_bus',      'Bus voltage V_bus [V]',                   '400',  'gStage'
  'I_load',     'Load current I_load [A]',                 '10',   'gStage'
  'f_sw_kHz',   'Switching frequency f_sw [kHz]',          '25',   'gStage'
  'duty_pct',   'Duty cycle D [%]',                        '50',   'gStage'
  'V_on',       'IGBT threshold voltage drop V_on [V]',    '1.5',  'gIGBT'
  'R_on_mOhm',  'IGBT on-resistance R_on [mOhm]',          '20',   'gIGBT'
  't_f_ns',     'Current fall time at turn-off t_f [ns]',  '200',  'gIGBT'
  'C_s_nF',     'Snubber capacitor C_s [nF]',              '56',   'gSnub'
  'R_s',        'Discharge resistor R_s [Ohm]',            '105',  'gSnub'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'D_s open', 'R_s open'}, ...
    'Value', 'D_s open', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'T_sw = 1e-3/f_sw_kHz;  t_first = T_sw/8;  t_top = t_first + T_sw*duty_pct/100;', ...
  'R_on = R_on_mOhm*1e-3;  t_f = t_f_ns*1e-9;  C_s = C_s_nF*1e-9;', ...
  'F_diode_en = double(fault_mode == 2);  F_res_en = double(fault_mode == 3);', ...
  'assert(C_s_nF > 0 && R_s > 0, ''C_s and R_s must be above 0.'');', ...
  'assert(T_sw*duty_pct/100 > 3e-7 && t_top + t_f < T_sw, ''The gate pulse must end, and I_C must fall, inside one period.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, cellPath)
% Hand values from the mask values, next to what each model produced in the last healthy cycle.
p = @(name) str2double(get_param(cellPath, name));
V = p('V_bus');  I = p('I_load');  T = 1e-3/p('f_sw_kHz');  D = p('duty_pct')/100;
tf = p('t_f_ns')*1e-9;  C = p('C_s_nF')*1e-9;  R = p('R_s');
Vc = p('V_on') + p('R_on_mOhm')*1e-3*I;
left = (V - Vc)*exp(-D*T/(R*C));                   % what R_s has not discharged
V0 = Vc + left + 0.8;
hand = nan(6, 1);
if C >= I*tf/(2*V)                                 % V_CE reaches the bus after the current is gone
    hand(1) = I/C/1e6;
    hand(4) = (V0*I*tf/2 + I^2*tf^2/(24*C))*1e6;
end
hand(2) = I + (V - Vc)/R;
hand(3) = Vc + left;
hand(5) = C*(V - Vc)^2/2*(1 - exp(-2*D*T/(R*C)))/T;

t = ts.Time;  d = squeeze(ts.Data);  if size(d,1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu,:);
r.t = t;  r.V_CE = d(:,1:2);  r.I_C = d(:,3:4);  r.I_Cs = d(:,5:6);  r.V_Cs = d(:,7:8);
t1 = T/8;                                          % first turn-on
off = t1 + D*T + floor((t_fault - t1 - D*T)/T)*T;  % last healthy turn-off, then the first one with the fault
on = off - D*T;  offB = off + T;
at  = @(x, tx) x(find(t < tx - 1e-12, 1, 'last'));
E   = @(y, a, b) trapz(t(t >= a & t <= b), y(t >= a & t <= b));
meas = zeros(6, 2);
w = [off + tf, off + tf + 0.5*C*V/I];              % straight part of the rise
for k = 1:2                                        % 1 = behavioral, 2 = Simscape
    v = r.V_CE(:,k);  i = r.I_C(:,k);
    meas(:,k) = [(at(v, w(2)) - at(v, w(1)))/diff(w)/1e6; max(i(t >= on & t < on + 1e-6)); at(r.V_Cs(:,k), off); ...
        E(v.*i, off, off + tf + 0.3e-6)*1e6; E((v - r.V_Cs(:,k)).^2/R, on, off)/T; ...
        E(v.*i, offB, offB + tf + 0.3e-6)*1e6];
end
if strcmp(get_param(cellPath, 'fault_mode'), 'D_s open')
    x = min(1, (V + 0.8 - Vc - left)/(I*R));       % R_s alone: share of t_f until V_CE reaches the bus
    hand(6) = V*I*tf*(x/2 - x^2/3 + (1 - x)^2/2)*1e6;
elseif strcmp(get_param(cellPath, 'fault_mode'), 'R_s open')
    hand(6) = V*I*tf/2*1e6;                        % C_s stays full and takes no current
end
names = {'slope of V_CE at turn-off [V/us]'; 'highest I_C at turn-on [A]'; 'V_Cs left before turn-off [V]'; ...
         'turn-off heat in the IGBT [uJ]'; 'heat in R_s while on [W]'; 'turn-off heat with the fault [uJ]'};
r.table = table(names, hand, meas(:,1), meas(:,2), 'VariableNames', {'quantity', 'hand', 'behavioral', 'Simscape'});
r.rms_diff_pct = 100*sqrt(trapz(t, diff(r.V_CE, 1, 2).^2)/t(end))/V;

fprintf('\nLab 011 turn-off RCD snubber: hand values against the two models\n');
fprintf('%-34s %9s %12s %9s\n', 'quantity', 'hand', 'behavioral', 'Simscape');
for k = 1:numel(names), fprintf('%-34s %9.2f %12.2f %9.2f\n', names{k}, hand(k), meas(k,1), meas(k,2)); end
fprintf('V_CE rms difference between the models: %.3f %% of V_bus\n', r.rms_diff_pct);
if r.rms_diff_pct > 1
    warning('Circuit011:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.V_CE, r.I_C, r.I_Cs, r.V_Cs};
label = {'CH1 V_{CE} (V)', 'CH2 I_C (A)', 'CH3 I_{Cs} (A)', 'CH4 V_{Cs} (V)'};
t1 = 40e-6;  tg = (t1:2e-9:r.t(end)).';            % even grid for all channels
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, tg*1e6, interp1(r.t, data{k}, tg), 'LineWidth', 1.1);
    h(2).LineStyle = '--';
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [t1 r.t(end)]*1e6);  xline(ax, t_fault*1e6, ':', 'fault');
    if k == 1, legend(ax, h, {'Behavioral', 'Simscape'}, 'Location', 'northwest', 'Orientation', 'horizontal'); end
end
xlabel(tl, 'Time (\mus)');
title(tl, sprintf('Lab 011 turn-off RCD snubber: healthy to %g \\mus, then %s', t_fault*1e6, ...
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
