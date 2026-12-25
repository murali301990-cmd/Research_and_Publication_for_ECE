function r = build_Circuit_005()
%BUILD_CIRCUIT_005  Lab 005: active clamp (auxiliary MOSFET + clamp capacitor).
%   Creates Circuit_005_Active_Clamp.slx next to this file, runs it, prints the
%   hand values next to the two models, saves Circuit_005_waveforms.png and
%   opens a 4-channel Scope.
%
%   The masked block Active_Clamp_Cell holds two models of the same circuit:
%     Behavioral_Simulink : four state equations built from Integrator blocks
%     Physical_Simscape   : Simscape Electrical (ee_lib) components
%   The Scope overlays them, so a wiring mistake shows up as two different traces.
%   To learn how to build it step by step, start with Circuit_005_HandsOn.m.
%
%   Needs Simulink, Simscape and Simscape Electrical (written for R2026a or
%   later, tested in R2026b). No powerlib blocks. Re-running overwrites the .slx.

mdl     = 'Circuit_005_Active_Clamp';
here    = fileparts(mfilename('fullpath'));
t_fault = 32e-6;     % fault_cmd steps 0 -> 1 here, while Q_main is on
t_stop  = 50e-6;     % three healthy cycles at 100 kHz, then two with the fault

load_system('simulink'); load_system('ee_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
% on a re-run the .slx from last time is on the path; it is about to be overwritten
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');
new_system(mdl);
warning(ws);

NL = newline;
LIB.R    = 'ee_lib/Passive/Resistor';
LIB.C    = 'ee_lib/Passive/Capacitor';
LIB.L    = 'ee_lib/Passive/Inductor';
LIB.Q    = ['ee_lib/Semiconductors &' NL 'Converters/MOSFET' NL '(Ideal,' NL 'Switching)'];
LIB.D    = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
LIB.SW   = 'ee_lib/Switches & Breakers/SPST Switch';
LIB.V    = 'ee_lib/Sources/Voltage Source';
LIB.VS   = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
LIB.IS   = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
LIB.GND  = ['ee_lib/Connectors &' NL 'References/Electrical Reference'];
LIB.SC   = 'nesl_utility/Solver Configuration';
LIB.S2P  = 'nesl_utility/Simulink-PS Converter';
LIB.P2S  = 'nesl_utility/PS-Simulink Converter';
LIB.PORT = 'nesl_utility/Connection Port';

cellPath = [mdl '/Active_Clamp_Cell'];
add_block('built-in/Subsystem', cellPath, 'Position', [220 80 380 380]);
buildBehavioral([cellPath '/Behavioral_Simulink']);
buildPhysical([cellPath '/Physical_Simscape'], LIB);
buildCellWiring(cellPath, LIB);
createMask(cellPath);

%% top level: fault step, ground, solver configuration, scope
blk(mdl, 'simulink/Sources/Step', 'Fault_Step', 'Time', num2str(t_fault), 'Before', '0', 'After', '1', ...
    'Position', [80 215 120 245]);
sig(mdl, 'Fault_Step/1', 'Active_Clamp_Cell/1');
blk(mdl, LIB.GND, 'Electrical_Reference', 'Position', [420 420 450 450]);
blk(mdl, LIB.SC,  'Solver_Configuration', 'Position', [300 420 360 450]);
wire(mdl, 'Active_Clamp_Cell', 'R2', 'Electrical_Reference', 'P');
wire(mdl, 'Active_Clamp_Cell', 'R2', 'Solver_Configuration', 'P');

% cell outputs: 1 V_DS beh, 2 V_DS ee, 3 V_GS main, 4 V_GS aux, 5 I beh, 6 I ee, 7 V_c beh, 8 V_c ee
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', 'Position', [620 90 670 370]);
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
pairs = {'Mux_VDS', [1 2], 1; 'Mux_Iclamp', [5 6], 4};
for k = 1:size(pairs, 1)
    blk(mdl, 'simulink/Signal Routing/Mux', pairs{k,1}, 'Inputs', '2', 'Position', [520 180*k-80 525 180*k-40]);
    a = sig(mdl, sprintf('Active_Clamp_Cell/%d', pairs{k,2}(1)), [pairs{k,1} '/1']);
    b = sig(mdl, sprintf('Active_Clamp_Cell/%d', pairs{k,2}(2)), [pairs{k,1} '/2']);
    set_param(a, 'Name', 'Behavioral'); set_param(b, 'Name', 'Simscape');
    sig(mdl, [pairs{k,1} '/1'], sprintf('Scope_4CH/%d', pairs{k,3}));
end
set_param(sig(mdl, 'Active_Clamp_Cell/3', 'Scope_4CH/2'), 'Name', 'V_GS_main');
set_param(sig(mdl, 'Active_Clamp_Cell/4', 'Scope_4CH/3'), 'Name', 'V_GS_aux');

blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', 'Inputs', '8', 'Position', [520 460 525 580]);
for k = 1:8, sig(mdl, sprintf('Active_Clamp_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', 'VariableName', 'c005', 'SaveFormat', 'Timeseries', ...
    'Position', [580 505 660 535]);
sig(mdl, 'Mux_log/1', 'Log/1');

set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '2e-9', ...
    'RelTol', '1e-6', 'ReturnWorkspaceOutputs', 'on');

titles = {'CH1  V_DS', 'CH2  V_GS main', 'CH3  V_GS aux', 'CH4  I_clamp'};
units  = {'V', 'V', 'V', 'A'};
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
r = evaluate(out.c005, t_fault, cellPath);
plotWaveforms(r, t_fault, strrep(get_param(cellPath, 'fault_mode'), '_', '\_'), fullfile(here, 'Circuit_005_waveforms.png'));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildCellWiring(sys, LIB)
% Gate timing and fault logic. Both models get the same three inputs.
blk(sys, 'simulink/Sources/In1', 'fault_cmd');
PG = {'PulseType', 'Time based', 'Amplitude', '1', 'Period', 'T_sw'};
blk(sys, 'simulink/Sources/Pulse Generator', 'gate_main', PG{:}, 'PulseWidth', 'duty_pct');
blk(sys, 'simulink/Sources/Pulse Generator', 'gate_aux', PG{:}, 'PulseWidth', 'aux_pct', 'PhaseDelay', 'aux_delay');
faults = {'F_gate', 'F_open', 'F_short'};
for k = 1:3
    blk(sys, 'simulink/Math Operations/Gain', faults{k}, 'Gain', [faults{k} '_en']);
    sig(sys, 'fault_cmd/1', [faults{k} '/1']);
end
blk(sys, 'simulink/Sources/Constant', 'one', 'Value', '1');
ok = {'drive_ok', 'clamp_ok'};                        % 1 = healthy, 0 = lost or open
for k = 1:2
    blk(sys, 'simulink/Math Operations/Add', ok{k}, 'Inputs', '+-');
    sig(sys, 'one/1', [ok{k} '/1']);
    sig(sys, [faults{k} '/1'], [ok{k} '/2']);
end
blk(sys, 'simulink/Math Operations/Product', 'driven');
blk(sys, 'simulink/Math Operations/MinMax', 'aux_on', 'Function', 'max', 'Inputs', '2');
sig(sys, 'gate_aux/1', 'driven/1');  sig(sys, 'drive_ok/1', 'driven/2');
sig(sys, 'driven/1', 'aux_on/1');    sig(sys, 'F_short/1', 'aux_on/2');
gates = {'V_GS_main_level', 'gate_main/1'; 'V_GS_aux_level', 'aux_on/1'};
for k = 1:2
    blk(sys, 'simulink/Math Operations/Gain', gates{k,1}, 'Gain', '10');
    sig(sys, gates{k,2}, [gates{k,1} '/1']);
end
models = {'Behavioral_Simulink', 'Physical_Simscape'};
inputs = {'gate_main', 'aux_on', 'clamp_ok'};
for k = 1:2
    for j = 1:3, sig(sys, [inputs{j} '/1'], sprintf('%s/%d', models{k}, j)); end
end
names = {'V_DS_beh', 'V_DS_ee', 'V_GS_main', 'V_GS_aux', 'I_clamp_beh', 'I_clamp_ee', 'V_clamp_beh', 'V_clamp_ee'};
from  = {'Behavioral_Simulink/1', 'Physical_Simscape/1', 'V_GS_main_level/1', 'V_GS_aux_level/1', ...
         'Behavioral_Simulink/2', 'Physical_Simscape/2', 'Behavioral_Simulink/3', 'Physical_Simscape/3'};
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
% Four states: magnetizing current i_m, leakage current i_p, drain voltage v_DS, clamp voltage v_c.
%   L_m  di_m/dt = V_in - v_DS - v_L
%   L_lk di_p/dt = v_L     v_L = min(V_in + V_r + V_f + R_d*(i_m - i_p) - v_DS, R_core*(i_m - i_p))
%   Coss dv_DS/dt = i_p + v_L/R_core - i_c + i_b - gate*v_DS/R_on
%   Cc   dv_c/dt = i_c     i_c = channel + body diode of Q_aux, v_x = v_DS - V_in - v_c
%   Body diodes: 0.8 V and 20 mOhm, as in the Simscape MOSFETs. The Saturation blocks run without
%   zero crossings: a diode that rests on its threshold would stall the solver.
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 110]);
in = {'gate_main', 'aux_on', 'clamp_ok'};
for k = 1:3, blk(sys, 'simulink/Sources/In1', in{k}); end
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';  LIM = 'simulink/Discontinuities/Saturation';
pass = {'UpperLimit', 'inf', 'LowerLimit', '0', 'ZeroCross', 'off'};
add2 = @(lib, name, varargin) blk(sys, lib, name, varargin{:});
add2(K, 'V_in', 'Value', 'V_in');                  add2(A, 'Sum_m', 'Inputs', '+--');
add2(G, 'inv_Lm', 'Gain', '1/L_m');                add2(I, 'Int_im', 'InitialCondition', 'I_val');
add2(A, 'i_sec', 'Inputs', '+-');                  add2(G, 'R_d_gain', 'Gain', 'R_d');
add2(K, 'V_top', 'Value', 'V_in + V_r + V_f');     add2(A, 'Sum_v', 'Inputs', '++-');
add2(G, 'R_core_gain', 'Gain', 'R_core');
add2('simulink/Math Operations/MinMax', 'v_L', 'Function', 'min', 'Inputs', '2');
add2(G, 'inv_Llk', 'Gain', '1/L_lk');              add2(I, 'Int_ip', 'InitialCondition', 'I_val');
add2(G, 'inv_Rcore', 'Gain', '1/R_core');          add2(A, 'Sum_iC', 'Inputs', '++-+-');
add2(G, 'inv_Coss', 'Gain', '1/Coss');             add2(I, 'Int_vDS');
add2(P, 'gate_x_vDS');                             add2(G, 'inv_Ron', 'Gain', '1/R_on');
add2(K, 'V_b', 'Value', '0.8');                    add2(A, 'Sum_b', 'Inputs', '--');
add2(G, 'inv_Rb', 'Gain', '1/0.02');               add2(LIM, 'i_b', pass{:});
add2(A, 'v_x', 'Inputs', '+--');                   add2(P, 'on_x_vx');
add2(G, 'inv_Raux', 'Gain', '1/R_aux');            add2(A, 'Sum_d', 'Inputs', '+-');
add2(G, 'inv_Rb2', 'Gain', '1/0.02');              add2(LIM, 'i_body', pass{:});
add2(A, 'Sum_ic', 'Inputs', '++');                 add2(P, 'i_clamp');
add2(G, 'inv_Cc', 'Gain', '1/Cc');                 add2(I, 'Int_vc', 'InitialCondition', 'V_c0');
c = {'V_in','Sum_m/1'; 'Int_vDS','Sum_m/2'; 'v_L','Sum_m/3'; 'Sum_m','inv_Lm/1'; 'inv_Lm','Int_im/1'; ...
     'Int_im','i_sec/1'; 'Int_ip','i_sec/2'; 'i_sec','R_d_gain/1'; 'i_sec','R_core_gain/1'; ...
     'V_top','Sum_v/1'; 'R_d_gain','Sum_v/2'; 'Int_vDS','Sum_v/3'; 'Sum_v','v_L/1'; 'R_core_gain','v_L/2'; ...
     'v_L','inv_Llk/1'; 'inv_Llk','Int_ip/1'; 'v_L','inv_Rcore/1'; ...
     'Int_ip','Sum_iC/1'; 'inv_Rcore','Sum_iC/2'; 'i_clamp','Sum_iC/3'; 'i_b','Sum_iC/4'; 'inv_Ron','Sum_iC/5'; ...
     'Sum_iC','inv_Coss/1'; 'inv_Coss','Int_vDS/1'; ...
     'gate_main','gate_x_vDS/1'; 'Int_vDS','gate_x_vDS/2'; 'gate_x_vDS','inv_Ron/1'; ...
     'Int_vDS','Sum_b/1'; 'V_b','Sum_b/2'; 'Sum_b','inv_Rb/1'; 'inv_Rb','i_b/1'; ...
     'Int_vDS','v_x/1'; 'V_in','v_x/2'; 'Int_vc','v_x/3'; 'aux_on','on_x_vx/1'; 'v_x','on_x_vx/2'; ...
     'on_x_vx','inv_Raux/1'; 'v_x','Sum_d/1'; 'V_b','Sum_d/2'; 'Sum_d','inv_Rb2/1'; 'inv_Rb2','i_body/1'; ...
     'inv_Raux','Sum_ic/1'; 'i_body','Sum_ic/2'; 'Sum_ic','i_clamp/1'; 'clamp_ok','i_clamp/2'; ...
     'i_clamp','inv_Cc/1'; 'inv_Cc','Int_vc/1'};
for k = 1:size(c, 1), sig(sys, [c{k,1} '/1'], c{k,2}); end
outs = {'V_DS_out', 'Int_vDS/1'; 'I_clamp_out', 'i_clamp/1'; 'V_clamp_out', 'Int_vc/1'};
for k = 1:3
    blk(sys, 'simulink/Sinks/Out1', outs{k,1});
    sig(sys, outs{k,2}, [outs{k,1} '/1']);
end
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildPhysical(sys, LIB)
% V_in rail on top, 0 V return at the bottom. Between them: L_m, L_lk, drain, Q_main and C_oss.
% V_r + D_sec stand for the output, seen from the primary. The clamp goes from the drain up to V_in.
% Blocks are placed by hand: arrangeSystem broke a branched electrical node in lab 001 (R2026b).
add_block('built-in/Subsystem', sys);
at = @(x, y, w, h) [x y x+w y+h];
in = {'gate_main', at(440,393,30,14); 'aux_on', at(640,78,30,14); 'clamp_ok', at(700,158,30,14)};
for k = 1:3, blk(sys, 'simulink/Sources/In1', in{k,1}, 'Position', in{k,2}); end
IL  = {'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', 'I_val', 'Orientation', 'down'};
FET = {'Goff', '1e-9', 'diode_Vf', '0.8', 'diode_Ron', '0.02', 'diode_Goff', '1e-9'};
blk(sys, LIB.V, 'V_in', 'dc_voltage', 'V_in', 'Orientation', 'down', 'Position', at(60,380,40,40));
blk(sys, LIB.L, 'L_m', 'l', 'L_m', IL{:}, 'Position', at(190,110,20,40));
blk(sys, LIB.V, 'V_r', 'dc_voltage', 'V_r', 'Orientation', 'up', 'Position', at(280,85,40,40));
blk(sys, LIB.D, 'D_sec', 'Vf', 'V_f', 'Ron', 'R_d', 'Goff', '1e-9', 'Orientation', 'up', 'Position', at(290,160,20,30));
blk(sys, LIB.L, 'L_lk', 'l', 'L_lk', IL{:}, 'Position', at(190,260,20,40));
blk(sys, LIB.R, 'R_core', 'R', 'R_core', 'Orientation', 'down', 'Position', at(270,260,20,40));
blk(sys, LIB.C, 'C_oss', 'c', 'Coss', 'Orientation', 'down', 'Position', at(380,380,20,40));
blk(sys, LIB.Q, 'Q_main', 'Rds', 'R_on', FET{:}, 'Position', at(660,375,40,50));
blk(sys, LIB.VS, 'VS_DS', 'Position', at(770,375,40,50));
blk(sys, LIB.Q, 'Q_aux', 'Rds', 'R_aux', FET{:}, 'Position', at(900,60,40,50));
blk(sys, LIB.SW, 'F_open_switch', 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5', ...
    'Orientation', 'up', 'Position', at(910,145,40,40));
blk(sys, LIB.C, 'C_clamp', 'c', 'Cc', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_c0', ...
    'Orientation', 'up', 'Position', at(920,220,20,40));
blk(sys, LIB.VS, 'VS_clamp', 'Orientation', 'up', 'Position', at(1010,215,40,50));
blk(sys, LIB.IS, 'I_sense', 'Orientation', 'up', 'Position', at(910,300,40,40));
blk(sys, LIB.PORT, '+', 'Side', 'Right', 'Position', at(1200,343,30,14));
blk(sys, LIB.PORT, '-', 'Side', 'Right', 'Position', at(1200,463,30,14));

% control signals: 10 V on a gate; a switch is closed when its input is above 0.5
g = {'V_gate_main', 'gate_main', 'S2PS_main', at(510,385,40,30), at(590,390,20,20); ...
     'V_gate_aux', 'aux_on', 'S2PS_aux', at(720,70,40,30), at(820,75,20,20)};
for k = 1:2
    blk(sys, 'simulink/Math Operations/Gain', g{k,1}, 'Gain', '10', 'Position', g{k,4});
    blk(sys, LIB.S2P, g{k,3}, 'Position', g{k,5});
    sig(sys, [g{k,2} '/1'], [g{k,1} '/1']);  sig(sys, [g{k,1} '/1'], [g{k,3} '/1']);
end
blk(sys, LIB.S2P, 'S2PS_open', 'Position', at(820,155,20,20));
sig(sys, 'clamp_ok/1', 'S2PS_open/1');

% electrical wiring: block, port, block, port  (L1 = LConn(1), R2 = RConn(2))
w = {'V_in','L1','L_m','L1';             'L_m','L1','V_r','R1'; ...            % V_in rail
     'V_in','L1','Q_aux','R1'; ...
     'L_m','R1','D_sec','L1';            'D_sec','R1','V_r','L1'; ...          % output side
     'L_m','R1','L_lk','L1';             'L_lk','L1','R_core','L1'; ...
     'L_lk','R1','R_core','R1';          'L_lk','R1','C_oss','L1'; ...         % drain
     'C_oss','L1','Q_main','R1';         'Q_main','R1','VS_DS','L1'; ...
     'VS_DS','L1','I_sense','L1';        'I_sense','L1','+','P'; ...           % clamp branch
     'I_sense','R2','C_clamp','L1';      'C_clamp','L1','VS_clamp','L1'; ...
     'C_clamp','R1','VS_clamp','R2';     'C_clamp','R1','F_open_switch','L2'; ...
     'F_open_switch','R1','Q_aux','R2'; ...
     'V_in','R1','C_oss','R1';           'C_oss','R1','Q_main','R2'; ...       % 0 V return
     'Q_main','R2','VS_DS','R2';         'C_oss','R1','-','P'; ...
     'S2PS_main','R1','Q_main','L1';     'S2PS_aux','R1','Q_aux','L1'; ...
     'S2PS_open','R1','F_open_switch','L1'};
for k = 1:size(w, 1), wire(sys, w{k,1}, w{k,2}, w{k,3}, w{k,4}); end

% measurements: physical signal -> Simulink
m = {'V_DS', 'VS_DS', 'V', at(1120,400,30,20); 'I_clamp', 'I_sense', 'A', at(1120,280,30,20); ...
     'V_clamp', 'VS_clamp', 'V', at(1120,170,30,20)};
for k = 1:3
    conv = ['PS2S_' m{k,1}];  y = m{k,4};
    blk(sys, LIB.P2S, conv, 'Unit', m{k,3}, 'Position', y);
    wire(sys, m{k,2}, 'R1', conv, 'P');
    blk(sys, 'simulink/Sinks/Out1', [m{k,1} '_out'], 'Position', at(1200, y(2) + 3, 30, 14));
    sig(sys, [conv '/1'], [m{k,1} '_out/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Active clamp cell (lab 005)';
m.Description = ['Active clamp on a flyback switch, output side seen from the primary. Terminal + is ' ...
    'the drain, terminal - is the 0 V return. fault_cmd = 1 applies the chosen fault.'];
groups = {'gStage', 'Power stage'; 'gClamp', 'Clamp'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_in',       'DC input voltage V_in [V]',                    '230',  'gStage'
  'V_r',        'Reflected output voltage V_r [V]',             '185',  'gStage'
  'I_val',      'Lowest magnetizing current I_val [A]',         '1.14', 'gStage'
  'f_sw_kHz',   'Switching frequency f_sw [kHz]',               '100',  'gStage'
  'duty_pct',   'Duty cycle of Q_main D [%]',                   '45',   'gStage'
  'L_m_uH',     'Magnetizing inductance L_m [uH]',              '370',  'gStage'
  'L_lk_uH',    'Leakage inductance L_lk [uH]',                 '4.5',  'gStage'
  'R_core',     'Core loss resistance R_core [Ohm]',            '5000', 'gStage'
  'C_oss_pF',   'Capacitance at the drain C_oss [pF]',          '250',  'gStage'
  'R_on',       'On-resistance of Q_main R_on [Ohm]',           '0.15', 'gStage'
  'V_f',        'Output diode forward voltage V_f [V]',         '1',    'gStage'
  'R_d_mOhm',   'Output diode on-resistance R_d [mOhm]',        '20',   'gStage'
  'C_clamp_nF', 'Clamp capacitance C_clamp [nF]',               '680',  'gClamp'
  'R_aux',      'On-resistance of Q_aux + ESR R_aux [Ohm]',     '0.2',  'gClamp'
  't_dead_ns',  'Dead time t_dead [ns]',                        '50',   'gClamp'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'Q_aux drive lost', 'C_clamp open', 'Q_aux stuck on'}, ...
    'Value', 'C_clamp open', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'T_sw = 1e-3/f_sw_kHz;  t_dead = t_dead_ns*1e-9;', ...
  'L_m = L_m_uH*1e-6;  L_lk = L_lk_uH*1e-6;  Coss = C_oss_pF*1e-12;', ...
  'R_d = R_d_mOhm*1e-3;  Cc = C_clamp_nF*1e-9;', ...
  'V_c0 = V_r + V_f;   % C_clamp starts here', ...
  'aux_delay = duty_pct/100*T_sw + t_dead;   % Q_aux turns on this long after Q_main', ...
  'aux_pct = 100 - duty_pct - 200*t_dead/T_sw;   % on-time of Q_aux, with a dead time on both sides', ...
  'F_gate_en = double(fault_mode == 2);  F_open_en = double(fault_mode == 3);  F_short_en = double(fault_mode == 4);', ...
  'assert(t_dead > 0 && aux_pct > 0, ''Dead time must be above 0 and leave some on-time for Q_aux.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, cellPath)
% Hand values from the mask values, next to what each model produced in the last healthy cycle.
p = @(name) str2double(get_param(cellPath, name));
Vin = p('V_in');  T = 1e-3/p('f_sw_kHz');  D = p('duty_pct')/100;  td = p('t_dead_ns')*1e-9;
Llk = p('L_lk_uH')*1e-6;  Co = p('C_oss_pF')*1e-12;  Cc = p('C_clamp_nF')*1e-9;  Ra = p('R_aux');
Vo = p('V_r') + p('V_f');  Toff = (1 - D)*T;
Ipk  = p('I_val') + Vin*D*T/(p('L_m_uH')*1e-6);
Iend = -Ipk*exp(-Ra*Toff/(2*Llk));                 % half a ring, damped by R_aux

t = ts.Time;  d = squeeze(ts.Data);  if size(d,1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu,:);
r.t = t;  r.V_DS = d(:,1:2);  r.V_GS = d(:,3:4);  r.I_clamp = d(:,5:6);  r.V_clamp = d(:,7:8);
t0  = floor(t_fault/T + 1e-9)*T;                   % the fault comes after this turn-on
ok  = t >= t0 - T & t < t0;  bad = t >= t_fault;
at  = @(x, tx) x(find(t < tx - 1e-12, 1, 'last'));
meas = zeros(6, 2);
for k = 1:2                                        % 1 = behavioral, 2 = Simscape
    v = r.V_DS(:,k);  i = r.I_clamp(:,k);  c = r.V_clamp(:,k);  off = ok & t >= t0 - Toff;
    meas(:,k) = [max(v(ok)); trapz(t(off), c(off))/Toff; at(i, t0 - td); at(v, t0); ...
                 Ra*trapz(t(ok), i(ok).^2)/T; max(v(bad))];
end
names = {'peak V_DS, healthy [V]'; 'mean clamp voltage in T_off [V]'; 'I_clamp when Q_aux opens [A]'; ...
         'V_DS just before turn-on [V]'; 'heat in Q_aux [W]'; 'peak V_DS after the fault [V]'};
hand = [Vin + Vo + Ipk*sqrt(Llk/Cc); Vo + Llk*(Ipk - Iend)/Toff; Iend; 0; ...
        Ra*(Ipk^2 + Iend^2)/4*(1 - D); NaN];
if strcmp(get_param(cellPath, 'fault_mode'), 'C_clamp open'), hand(6) = Vin + Vo + Ipk*sqrt(Llk/Co); end
r.table = table(names, hand, meas(:,1), meas(:,2), 'VariableNames', {'quantity', 'hand', 'behavioral', 'Simscape'});
r.rms_diff_pct = 100*sqrt(trapz(t, diff(r.V_DS, 1, 2).^2)/t(end))/Vin;

fprintf('\nLab 005 active clamp: hand values against the two models\n');
fprintf('%-34s %9s %12s %9s\n', 'quantity', 'hand', 'behavioral', 'Simscape');
for k = 1:numel(names), fprintf('%-34s %9.2f %12.2f %9.2f\n', names{k}, hand(k), meas(k,1), meas(k,2)); end
fprintf('V_DS rms difference between the models: %.3f %% of V_in\n', r.rms_diff_pct);
if r.rms_diff_pct > 1
    warning('Circuit005:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.V_DS, r.V_GS(:,1), r.V_GS(:,2), r.I_clamp};
label = {'CH1 V_{DS} (V)', 'CH2 V_{GS} main (V)', 'CH3 V_{GS} aux (V)', 'CH4 I_{clamp} (A)'};
tg = (10.0005e-6:2e-9:r.t(end)).';                 % even grid: hides 0.05 ns spikes of the ideal switches
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, tg*1e6, interp1(r.t, data{k}, tg), 'LineWidth', 1.1);
    if numel(h) == 2, h(2).LineStyle = '--'; end
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [10 r.t(end)*1e6]);  xline(ax, t_fault*1e6, ':', 'fault');
    if k == 2 || k == 3, ylim(ax, [-1 12]); end
    if k == 4, legend(ax, h, {'Behavioral', 'Simscape'}, 'Location', 'southeast'); end
end
xlabel(tl, 'Time (\mus)');
title(tl, sprintf('Lab 005 active clamp: healthy to %g \\mus, then %s', t_fault*1e6, fault_name), 'Interpreter', 'tex');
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
