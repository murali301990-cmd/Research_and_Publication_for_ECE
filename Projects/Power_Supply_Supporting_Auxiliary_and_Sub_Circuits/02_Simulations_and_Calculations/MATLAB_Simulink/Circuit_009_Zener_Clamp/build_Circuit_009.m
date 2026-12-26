function r = build_Circuit_009()
%BUILD_CIRCUIT_009  Lab 009: Zener voltage clamp from the drain of a switch to its supply.
%   Creates Circuit_009_Zener_Clamp.slx next to this file, runs it, prints the
%   hand values next to the two models, saves Circuit_009_waveforms.png and opens
%   a 4-channel Scope.
%
%   The masked block Zener_Clamp_Cell holds two models of the same circuit:
%     Behavioral_Simulink : two state equations built from Integrator blocks
%     Physical_Simscape   : Simscape Electrical (ee_lib) components
%   The Scope overlays them, so a wiring mistake shows up as two different traces.
%   To learn how to build it step by step, start with Circuit_009_HandsOn.m.
%
%   Needs Simulink, Simscape and Simscape Electrical (written for R2026a or
%   later, tested in R2026b). No powerlib blocks. Re-running overwrites the .slx.

mdl     = 'Circuit_009_Zener_Clamp';
here    = fileparts(mfilename('fullpath'));
t_fault = 32e-6;     % fault_cmd steps 0 -> 1 here, while Q1 is on
t_stop  = 50e-6;     % three healthy cycles at 100 kHz, then two with the fault

load_system('simulink'); load_system('ee_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
% on a re-run the .slx from last time is on the path; it is about to be overwritten
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');
new_system(mdl);
warning(ws);

NL = newline;
LIB.C    = 'ee_lib/Passive/Capacitor';
LIB.R    = 'ee_lib/Passive/Resistor';
LIB.L    = 'ee_lib/Passive/Inductor';
LIB.Q    = ['ee_lib/Semiconductors &' NL 'Converters/MOSFET' NL '(Ideal,' NL 'Switching)'];
LIB.D    = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
LIB.SW   = 'ee_lib/Switches & Breakers/SPST Switch';
LIB.V    = 'ee_lib/Sources/Voltage Source';
LIB.I    = 'ee_lib/Sources/Current Source';
LIB.VS   = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
LIB.IS   = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
LIB.GND  = ['ee_lib/Connectors &' NL 'References/Electrical Reference'];
LIB.SC   = 'nesl_utility/Solver Configuration';
LIB.S2P  = 'nesl_utility/Simulink-PS Converter';
LIB.P2S  = 'nesl_utility/PS-Simulink Converter';
LIB.PORT = 'nesl_utility/Connection Port';

cellName = 'Zener_Clamp_Cell';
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

% cell outputs: 1 V_DS beh, 2 V_DS ee, 3 V_GS, 4 I_Z beh, 5 I_Z ee, 6 V_Z beh, 7 V_Z ee
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', 'Position', [640 90 690 390]);
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
muxes = {'Mux_VDS', 1, [1 2]; 'Mux_IZ', 3, [4 5]; 'Mux_VZ', 4, [6 7]};
for k = 1:3
    ch = muxes{k,2};  o = muxes{k,3};
    blk(mdl, 'simulink/Signal Routing/Mux', muxes{k,1}, 'Inputs', '2', 'Position', [540 75*ch+20 545 75*ch+60]);
    a = sig(mdl, sprintf('%s/%d', cellName, o(1)), [muxes{k,1} '/1']);
    b = sig(mdl, sprintf('%s/%d', cellName, o(2)), [muxes{k,1} '/2']);
    set_param(a, 'Name', 'Behavioral'); set_param(b, 'Name', 'Simscape');
    sig(mdl, [muxes{k,1} '/1'], sprintf('Scope_4CH/%d', ch));
end
sig(mdl, [cellName '/3'], 'Scope_4CH/2');
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', 'Inputs', '7', 'Position', [540 480 545 600]);
for k = 1:7, sig(mdl, sprintf('%s/%d', cellName, k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', 'VariableName', 'c009', 'SaveFormat', 'Timeseries', ...
    'Position', [600 525 680 555]);
sig(mdl, 'Mux_log/1', 'Log/1');

set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '2e-9', ...
    'RelTol', '1e-6', 'ReturnWorkspaceOutputs', 'on');

titles = {'CH1  V_DS', 'CH2  V_GS', 'CH3  I_Z', 'CH4  V_Z'};
units  = {'V', 'V', 'A', 'V'};
cfg.TimeSpan = '50e-6';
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
r = evaluate(out.c009, t_fault, cellPath);
plotWaveforms(r, t_fault, get_param(cellPath, 'fault_mode'), fullfile(here, 'Circuit_009_waveforms.png'));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildCellWiring(sys, LIB)
% Gate timing and fault logic. Both models get the same three inputs.
blk(sys, 'simulink/Sources/In1', 'fault_cmd');
blk(sys, 'simulink/Sources/Pulse Generator', 'gate', 'PulseType', 'Time based', 'Amplitude', '1', ...
    'Period', 'T_sw', 'PulseWidth', 'duty_pct');
faults = {'F_open', 'F_short'};
for k = 1:2
    blk(sys, 'simulink/Math Operations/Gain', faults{k}, 'Gain', [faults{k} '_en']);
    sig(sys, 'fault_cmd/1', [faults{k} '/1']);
end
blk(sys, 'simulink/Sources/Constant', 'one', 'Value', '1');
blk(sys, 'simulink/Math Operations/Add', 'Zener_ok', 'Inputs', '+-');       % 1 = healthy, 0 = open
sig(sys, 'one/1', 'Zener_ok/1');  sig(sys, 'F_open/1', 'Zener_ok/2');
blk(sys, 'simulink/Math Operations/Gain', 'V_GS_level', 'Gain', '10');
sig(sys, 'gate/1', 'V_GS_level/1');
models = {'Behavioral_Simulink', 'Physical_Simscape'};
for k = 1:2
    sig(sys, 'gate/1', [models{k} '/1']);  sig(sys, 'Zener_ok/1', [models{k} '/2']);
    sig(sys, 'F_short/1', [models{k} '/3']);
end
names = {'V_DS_beh', 'V_DS_ee', 'V_GS', 'I_Z_beh', 'I_Z_ee', 'V_Z_beh', 'V_Z_ee'};
from  = {'Behavioral_Simulink/1', 'Physical_Simscape/1', 'V_GS_level/1', 'Behavioral_Simulink/2', ...
         'Physical_Simscape/2', 'Behavioral_Simulink/3', 'Physical_Simscape/3'};
for k = 1:numel(names)
    blk(sys, 'simulink/Sinks/Out1', names{k});
    sig(sys, from{k}, [names{k} '/1']);
end
blk(sys, LIB.PORT, '+', 'Side', 'Right');
blk(sys, LIB.PORT, '-', 'Side', 'Right');
wire(sys, 'Physical_Simscape', 'R1', '+', 'P');
wire(sys, 'Physical_Simscape', 'R2', '-', 'P');
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildBehavioral(sys)
% Two states: stray inductance current i_L and drain voltage v.  V_a = V_in + 1 V (drop of D_fw)
%   v_L = min(V_a - v, R_p*(I_load - i_L))            D_fw conducts, or it blocks
%   L_lk di_L/dt = v_L
%   Coss dv/dt   = i_L + v_L/R_p - i_Z - i_Q1 + i_b
%   i_Z = (v - V_in - V_f - V_Z)/(R_d + R_Z + Z_ZT), never below 0, times Zener_ok
%   with a shorted Zener:  (v - V_in - V_f)/(R_d + R_Z + 1 mOhm)
%   V_Z = v - V_in - V_f - i_Z*(R_d + R_Z), never below 0   (voltage across the Zener itself)
%   i_b   = body diode of Q1 (0.8 V, 20 mOhm)
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 110]);
in = {'gate_Q1', 'Zener_ok', 'short'};
for k = 1:3, blk(sys, 'simulink/Sources/In1', in{k}); end
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';  LIM = 'simulink/Discontinuities/Saturation';
add = @(lib, name, varargin) blk(sys, lib, name, varargin{:});
add(K, 'V_a', 'Value', 'V_in + 1');                add(A, 'Sum_a', 'Inputs', '+-');
add(K, 'I_max', 'Value', 'I_load');                add(A, 'Sum_i', 'Inputs', '+-');
add(G, 'times_Rp', 'Gain', 'R_p');
add('simulink/Math Operations/MinMax', 'v_L', 'Function', 'min', 'Inputs', '2');
add(G, 'inv_L', 'Gain', '1/L_lk');                 add(I, 'Int_iL');
add(G, 'inv_Rp', 'Gain', '1/R_p');
add(K, 'V_clamp', 'Value', 'V_in + V_f + V_Z');          add(A, 'Sum_Z', 'Inputs', '+-');
add(G, 'inv_R', 'Gain', '1/(R_d + R_Z + Z_ZT)');
add(K, 'V_block', 'Value', 'V_in + V_f');              add(A, 'Sum_S', 'Inputs', '+-');
add(G, 'inv_Rs', 'Gain', '1/(R_d + R_Z + 1e-3)');
add('simulink/Signal Routing/Switch', 'short_or_ok', 'Criteria', 'u2 > Threshold', 'Threshold', '0.5');
add(LIM, 'never_neg', 'UpperLimit', 'inf', 'LowerLimit', '0', 'ZeroCross', 'off');
add(P, 'i_Z');
add(G, 'x_R', 'Gain', 'R_d + R_Z');                add(A, 'Sum_VZ', 'Inputs', '+-');
add(LIM, 'not_neg', 'UpperLimit', 'inf', 'LowerLimit', '0', 'ZeroCross', 'off');
add(P, 'v_Z');
add(P, 'g_x_v');                                   add(G, 'inv_Ron', 'Gain', '1/R_on');
add(K, 'V_b', 'Value', '0.8');                     add(A, 'Sum_b', 'Inputs', '--');
add(G, 'inv_Rb', 'Gain', '1/0.02');
add(LIM, 'i_b', 'UpperLimit', 'inf', 'LowerLimit', '0', 'ZeroCross', 'off');
add(A, 'Sum_C', 'Inputs', '++-+-');                add(G, 'inv_C', 'Gain', '1/Coss');
add(I, 'Int_v');
c = {'V_a','Sum_a/1'; 'Int_v','Sum_a/2'; 'Sum_a','v_L/1'; ...
     'I_max','Sum_i/1'; 'Int_iL','Sum_i/2'; 'Sum_i','times_Rp/1'; 'times_Rp','v_L/2'; ...
     'v_L','inv_L/1'; 'inv_L','Int_iL/1'; 'v_L','inv_Rp/1'; ...
     'Int_v','Sum_Z/1'; 'V_clamp','Sum_Z/2'; 'Sum_Z','inv_R/1'; ...
     'Int_v','Sum_S/1'; 'V_block','Sum_S/2'; 'Sum_S','inv_Rs/1'; ...
     'inv_Rs','short_or_ok/1'; 'short','short_or_ok/2'; 'inv_R','short_or_ok/3'; ...
     'short_or_ok','never_neg/1'; 'never_neg','i_Z/1'; 'Zener_ok','i_Z/2'; ...
     'Sum_S','Sum_VZ/1'; 'i_Z','x_R/1'; 'x_R','Sum_VZ/2'; 'Sum_VZ','not_neg/1'; ...
     'not_neg','v_Z/1'; 'Zener_ok','v_Z/2'; ...
     'gate_Q1','g_x_v/1'; 'Int_v','g_x_v/2'; 'g_x_v','inv_Ron/1'; ...
     'Int_v','Sum_b/1'; 'V_b','Sum_b/2'; 'Sum_b','inv_Rb/1'; 'inv_Rb','i_b/1'; ...
     'Int_iL','Sum_C/1'; 'inv_Rp','Sum_C/2'; 'i_Z','Sum_C/3'; 'i_b','Sum_C/4'; 'inv_Ron','Sum_C/5'; ...
     'Sum_C','inv_C/1'; 'inv_C','Int_v/1'};
for j = 1:size(c, 1), sig(sys, [c{j,1} '/1'], c{j,2}); end
outs = {'V_DS_out', 'Int_v/1'; 'I_Z_out', 'i_Z/1'; 'V_Z_out', 'v_Z/1'};
for j = 1:3
    blk(sys, 'simulink/Sinks/Out1', outs{j,1});
    sig(sys, outs{j,2}, [outs{j,1} '/1']);
end
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildPhysical(sys, LIB)
% V_in rail on top, 0 V return at the bottom. The load (I_load with its freewheel diode D_fw) hangs
% on the rail, then comes the stray inductance L_lk, then the drain. The clamp D_block + D_Z + R_Z
% leads from the drain back up to the rail.
% Blocks are placed by hand: arrangeSystem broke a branched electrical node in lab 001 (R2026b).
add_block('built-in/Subsystem', sys);
at = @(x, y, w, h) [x y x+w y+h];
blk(sys, 'simulink/Sources/In1', 'gate_Q1', 'Position', at(320,618,30,14));
blk(sys, 'simulink/Sources/In1', 'Zener_ok', 'Position', at(740,448,30,14));
blk(sys, 'simulink/Sources/In1', 'short', 'Position', at(740,243,30,14));
blk(sys, LIB.V, 'V_in', 'dc_voltage', 'V_in', 'Orientation', 'down', 'Position', at(60,430,40,40));
blk(sys, LIB.D, 'D_fw', 'Vf', '1', 'Ron', '0.02', 'Goff', '1e-9', 'Orientation', 'up', 'Position', at(230,145,20,30));
blk(sys, LIB.I, 'I_load', 'dc_current', 'I_load', 'Orientation', 'up', 'Position', at(330,140,40,40));
blk(sys, LIB.L, 'L_lk', 'l', 'L_lk', 'r', '0', 'g', '1/R_p', 'Position', at(460,245,50,30));
blk(sys, LIB.Q, 'Q1', 'Rds', 'R_on', 'Goff', '1e-9', 'diode_Vf', '0.8', 'diode_Ron', '0.02', ...
    'diode_Goff', '1e-9', 'Position', at(580,600,40,50));
blk(sys, LIB.C, 'C_oss', 'c', 'Coss', 'Orientation', 'down', 'Position', at(690,605,20,40));
blk(sys, LIB.VS, 'VS_DS', 'Position', at(800,600,40,50));
blk(sys, LIB.D, 'D_block', 'Vf', 'V_f', 'Ron', 'R_d', 'Goff', '1e-9', 'Orientation', 'up', ...
    'Position', at(1010,510,20,30));
blk(sys, LIB.SW, 'F_open_sw', 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5', ...
    'Orientation', 'up', 'Position', at(1000,435,40,40));
blk(sys, LIB.IS, 'I_Z_sense', 'Orientation', 'up', 'Position', at(1000,350,40,40));
blk(sys, LIB.D, 'D_Z', 'Vf', 'V_f', 'Ron', 'R_d', 'Goff', '1e-6', 'ZenerEnable', 'true', ...
    'BV', 'V_Z', 'Rz', 'Z_ZT', 'Orientation', 'down', 'Position', at(1010,235,20,30));
blk(sys, LIB.SW, 'F_short_sw', 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5', ...
    'Orientation', 'up', 'Position', at(900,230,40,40));
blk(sys, LIB.R, 'R_Z', 'R', 'R_Z', 'Orientation', 'down', 'Position', at(1010,145,20,40));
blk(sys, LIB.VS, 'VS_Z', 'Position', at(1110,225,40,50));
blk(sys, LIB.PORT, '+', 'Side', 'Right', 'Position', at(1340,103,30,14));
blk(sys, LIB.PORT, '-', 'Side', 'Right', 'Position', at(1340,743,30,14));

% control signals: 10 V on the gate; a switch is closed when its input is above 0.5
blk(sys, 'simulink/Math Operations/Gain', 'V_gate', 'Gain', '10', 'Position', at(390,610,40,30));
blk(sys, LIB.S2P, 'S2PS_Q1', 'Position', at(470,615,20,20));
sig(sys, 'gate_Q1/1', 'V_gate/1');  sig(sys, 'V_gate/1', 'S2PS_Q1/1');
blk(sys, LIB.S2P, 'S2PS_open', 'Position', at(820,445,20,20));   sig(sys, 'Zener_ok/1', 'S2PS_open/1');
blk(sys, LIB.S2P, 'S2PS_short', 'Position', at(820,240,20,20));  sig(sys, 'short/1', 'S2PS_short/1');

% electrical wiring: block, port, block, port  (L1 = LConn(1), R2 = RConn(2))
w = {'V_in','L1','D_fw','R1';            'D_fw','R1','I_load','R1'; ...        % V_in rail
     'I_load','R1','R_Z','L1';           'R_Z','L1','+','P'; ...
     'D_fw','L1','I_load','L1';          'I_load','L1','L_lk','L1'; ...        % load -> L_lk
     'L_lk','R1','Q1','R1';              'Q1','R1','C_oss','L1'; ...           % drain
     'C_oss','L1','VS_DS','L1';          'C_oss','L1','D_block','L1'; ...
     'V_in','R1','Q1','R2';              'Q1','R2','C_oss','R1'; ...           % 0 V return
     'C_oss','R1','VS_DS','R2';          'C_oss','R1','-','P'; ...
     'D_block','R1','F_open_sw','L2';    'F_open_sw','R1','I_Z_sense','L1'; ...  % clamp, bottom to top
     'I_Z_sense','R2','D_Z','R1';        'D_Z','L1','R_Z','R1'; ...
     'D_Z','R1','F_short_sw','L2';       'D_Z','L1','F_short_sw','R1'; ...
     'D_Z','R1','VS_Z','L1';             'D_Z','L1','VS_Z','R2'; ...           % + at the cathode
     'S2PS_Q1','R1','Q1','L1';           'S2PS_open','R1','F_open_sw','L1'; ...
     'S2PS_short','R1','F_short_sw','L1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end

% measurements: physical signal -> Simulink
m = {'V_DS', 'VS_DS', 'V', 660; 'I_Z', 'I_Z_sense', 'A', 420; 'V_Z', 'VS_Z', 'V', 240};
for j = 1:3
    blk(sys, LIB.P2S, ['PS2S_' m{j,1}], 'Unit', m{j,3}, 'Position', at(1230,m{j,4},30,20));
    wire(sys, m{j,2}, 'R1', ['PS2S_' m{j,1}], 'P');
    blk(sys, 'simulink/Sinks/Out1', [m{j,1} '_out'], 'Position', at(1340,m{j,4}+3,30,14));
    sig(sys, ['PS2S_' m{j,1} '/1'], [m{j,1} '_out/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Zener voltage clamp cell (lab 009)';
m.Description = ['A switch with an inductive load, stray inductance and a Zener clamp from the drain to the rail. ' ...
    'Terminal + is the V_in rail, terminal - is the 0 V return. fault_cmd = 1 applies the chosen fault.'];
groups = {'gStage', 'Power stage'; 'gClamp', 'Zener clamp'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_in',       'DC input voltage V_in [V]',                      '320',  'gStage'
  'f_sw_kHz',   'Switching frequency f_sw [kHz]',                 '100',  'gStage'
  'duty_pct',   'Duty cycle D [%]',                               '40',   'gStage'
  'I_load',     'Load current I_load [A]',                        '2.1',  'gStage'
  'L_lk_uH',    'Stray inductance L_lk [uH]',                     '5',    'gStage'
  'R_p',        'Damping resistance across L_lk R_p [Ohm]',       '3000', 'gStage'
  'C_oss_pF',   'Capacitance at the drain C_oss [pF]',            '220',  'gStage'
  'R_on',       'On-resistance of Q1 R_on [Ohm]',                 '0.3',  'gStage'
  'V_Z',        'Zener voltage V_Z [V]',                          '200',  'gClamp'
  'Z_ZT',       'Zener resistance Z_ZT [Ohm]',                    '0.45', 'gClamp'
  'R_Z',        'Series resistor R_Z [Ohm]',                      '0.5',  'gClamp'
  'V_f',        'Forward voltage of D_block V_f [V]',             '0.9',  'gClamp'
  'R_d_mOhm',   'On-resistance of D_block R_d [mOhm]',            '20',   'gClamp'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'Zener open', 'Zener short'}, ...
    'Value', 'Zener open', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'T_sw = 1e-3/f_sw_kHz;  L_lk = L_lk_uH*1e-6;', ...
  'Coss = C_oss_pF*1e-12;  R_d = R_d_mOhm*1e-3;', ...
  'F_open_en = double(fault_mode == 2);  F_short_en = double(fault_mode == 3);', ...
  'assert(V_Z > 0 && R_Z > 0, ''V_Z and R_Z must be above 0.'');', ...
  'assert(duty_pct > 0 && duty_pct < 100, ''The duty cycle must be between 0 and 100 %.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, cellPath)
% Hand values from the mask values, next to what each model produced in the last healthy cycle.
p = @(name) str2double(get_param(cellPath, name));
Vin = p('V_in');  T = 1e-3/p('f_sw_kHz');  D = p('duty_pct')/100;  I0 = p('I_load');
L = p('L_lk_uH')*1e-6;  Co = p('C_oss_pF')*1e-12;  Rp = p('R_p');  Vcl = p('V_Z') + p('V_f');
It  = sqrt(max(0, I0^2 - Co*Vcl^2/L));         % left in L_lk after charging C_oss to the clamp level
Vc  = Vin + Vcl + It*(p('R_Z') + p('Z_ZT') + p('R_d_mOhm')*1e-3);                         % highest clamp voltage
E   = 0.5*L*It^2;                                  % energy per pulse
Z   = sqrt(L/Co);

t = ts.Time;  d = squeeze(ts.Data);  if size(d,1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu,:);
r.t = t;  r.V_DS = d(:,1:2);  r.V_GS = d(:,3);  r.I_Z = d(:,4:5);  r.V_Z = d(:,6:7);
t0  = floor(t_fault/T + 1e-9)*T;                   % the fault comes after this turn-on
ok  = t >= t0 - T & t < t0;  bad = t >= t_fault;
ton = t0 - T + D*T;                                % Q1 opens in the last healthy cycle
at  = @(x, tx) x(find(t < tx - 1e-12, 1, 'last'));
meas = zeros(6, 2);
for k = 1:2                                        % 1 = behavioral, 2 = Simscape
    v = r.V_DS(:,k);  i = r.I_Z(:,k);  w = i.*r.V_Z(:,k);
    on = t(ok & t > ton & i > 0.01);  if isempty(on), on = NaN; end
    meas(:,k) = [max(v(ok)); max(i(ok)); (on(end) - on(1))*1e9; trapz(t(ok), w(ok))/T; at(v, t0); max(v(bad))];
end
names = {'peak of V_DS [V]'; 'peak Zener current [A]'; 'length of the Zener pulse [ns]'; ...
         'average power in the Zener [W]'; 'V_DS just before turn-on [V]'; 'peak V_DS after the fault [V]'};
hand = [Vc; It; L*It/(Vc - Vin)*1e9; E/T; Vin; NaN];
if strcmp(get_param(cellPath, 'fault_mode'), 'Zener open')
    hand(6) = Vin + I0*Z*exp(-pi*Z/(4*Rp));        % ringing peak, with the loss in R_p
end
r.table = table(names, hand, meas(:,1), meas(:,2), 'VariableNames', {'quantity', 'hand', 'behavioral', 'Simscape'});
r.rms_diff_pct = 100*sqrt(trapz(t, diff(r.V_DS, 1, 2).^2)/t(end))/Vin;

fprintf('\nLab 009 Zener clamp: hand values against the two models\n');
fprintf('%-32s %9s %12s %9s\n', 'quantity', 'hand', 'behavioral', 'Simscape');
for k = 1:numel(names), fprintf('%-32s %9.2f %12.2f %9.2f\n', names{k}, hand(k), meas(k,1), meas(k,2)); end
fprintf('V_DS rms difference between the models: %.3f %% of V_in\n', r.rms_diff_pct);
if r.rms_diff_pct > 1
    warning('Circuit009:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.V_DS, r.V_GS, r.I_Z, r.V_Z};
label = {'CH1 V_{DS} (V)', 'CH2 V_{GS} (V)', 'CH3 I_{Z} (A)', 'CH4 V_{Z} (V)'};
tg = (10.0005e-6:2e-9:r.t(end)).';                 % even grid for all channels
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, tg*1e6, interp1(r.t, data{k}, tg), 'LineWidth', 1.1);
    if numel(h) == 2, h(2).LineStyle = '--'; end
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [10 r.t(end)*1e6]);  xline(ax, t_fault*1e6, ':', 'fault');
    if k == 2, ylim(ax, [-1 12]); end
    if k == 1
        ylim(ax, [-30 1.4*max(r.V_DS(:))]);
        legend(ax, h, {'Behavioral', 'Simscape'}, 'Location', 'northwest', 'Orientation', 'horizontal');
    end
end
xlabel(tl, 'Time (\mus)');
title(tl, sprintf('Lab 009 Zener clamp: healthy to %g \\mus, then %s', t_fault*1e6, ...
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
