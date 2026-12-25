function r = build_Circuit_003()
%BUILD_CIRCUIT_003  Lab 003: C snubber (local bus decoupling capacitor) on a half-bridge.
%   Creates Circuit_003_C_Snubber.slx next to this file, runs it, prints the
%   hand values next to the two models, saves Circuit_003_waveforms.png and
%   opens a 4-channel Scope.
%
%   The masked block C_Snubber_Cell holds two models of the same circuit:
%     Behavioral_Simulink : four state equations built from Integrator blocks
%     Physical_Simscape   : Simscape Electrical (ee_lib) components
%   The Scope overlays them, so a wiring mistake shows up as two different traces.
%   To learn how to build it step by step, start with Circuit_003_HandsOn.m.
%
%   Needs Simulink, Simscape and Simscape Electrical (written for R2026a or
%   later, tested in R2026b). No powerlib blocks. Re-running overwrites the .slx.

mdl     = 'Circuit_003_C_Snubber';
here    = fileparts(mfilename('fullpath'));
t_fault = 11.5e-6;   % fault_cmd steps 0 -> 1 here, while Q1 is on
t_stop  = 14e-6;     % turn-off at 4 us (healthy) and at 12 us (faulty)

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
LIB.I    = 'ee_lib/Sources/Current Source';
LIB.VS   = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
LIB.IS   = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
LIB.GND  = ['ee_lib/Connectors &' NL 'References/Electrical Reference'];
LIB.SC   = 'nesl_utility/Solver Configuration';
LIB.S2P  = 'nesl_utility/Simulink-PS Converter';
LIB.P2S  = 'nesl_utility/PS-Simulink Converter';
LIB.PORT = 'nesl_utility/Connection Port';

cellPath = [mdl '/C_Snubber_Cell'];
add_block('built-in/Subsystem', cellPath, 'Position', [220 80 380 380]);
buildBehavioral([cellPath '/Behavioral_Simulink']);
buildPhysical([cellPath '/Physical_Simscape'], LIB);
buildCellWiring(cellPath, LIB);
createMask(cellPath);

%% top level: fault step, ground, solver configuration, scope
blk(mdl, 'simulink/Sources/Step', 'Fault_Step', 'Time', num2str(t_fault), 'Before', '0', 'After', '1', ...
    'Position', [80 215 120 245]);
sig(mdl, 'Fault_Step/1', 'C_Snubber_Cell/1');
blk(mdl, LIB.GND, 'Electrical_Reference', 'Position', [420 420 450 450]);
blk(mdl, LIB.SC,  'Solver_Configuration', 'Position', [300 420 360 450]);
wire(mdl, 'C_Snubber_Cell', 'R2', 'Electrical_Reference', 'P');
wire(mdl, 'C_Snubber_Cell', 'R2', 'Solver_Configuration', 'P');

% cell outputs: 1 V_DS beh, 2 V_DS ee, 3 V_GS, 4 I beh, 5 I ee, 6 V_loc beh, 7 V_loc ee
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', 'Position', [620 90 670 370]);
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
pairs = {'Mux_VDS', [1 2], 1; 'Mux_Isnub', [4 5], 3; 'Mux_Vloc', [6 7], 4};
for k = 1:size(pairs, 1)
    blk(mdl, 'simulink/Signal Routing/Mux', pairs{k,1}, 'Inputs', '2', 'Position', [520 60+80*k 525 100+80*k]);
    a = sig(mdl, sprintf('C_Snubber_Cell/%d', pairs{k,2}(1)), [pairs{k,1} '/1']);
    b = sig(mdl, sprintf('C_Snubber_Cell/%d', pairs{k,2}(2)), [pairs{k,1} '/2']);
    set_param(a, 'Name', 'Behavioral'); set_param(b, 'Name', 'Simscape');
    sig(mdl, [pairs{k,1} '/1'], sprintf('Scope_4CH/%d', pairs{k,3}));
end
set_param(sig(mdl, 'C_Snubber_Cell/3', 'Scope_4CH/2'), 'Name', 'V_GS');

blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', 'Inputs', '7', 'Position', [520 460 525 580]);
for k = 1:7, sig(mdl, sprintf('C_Snubber_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', 'VariableName', 'c003', 'SaveFormat', 'Timeseries', ...
    'Position', [580 505 660 535]);
sig(mdl, 'Mux_log/1', 'Log/1');

set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '5e-10', ...
    'RelTol', '1e-8', 'ReturnWorkspaceOutputs', 'on');

titles = {'CH1  V_DS', 'CH2  V_GS', 'CH3  I_snub', 'CH4  V_bus local'};
units  = {'V', 'V', 'A', 'V'};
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
r = evaluate(out.c003, t_fault, cellPath);
plotWaveforms(r, t_fault, get_param(cellPath, 'fault_mode'), fullfile(here, 'Circuit_003_waveforms.png'));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildCellWiring(sys, LIB)
% Gate timing and fault logic. Both models get the same three inputs.
blk(sys, 'simulink/Sources/In1', 'fault_cmd');
blk(sys, 'simulink/Sources/Pulse Generator', 'gate', 'PulseType', 'Time based', ...   % 1 = Q1 on
    'Amplitude', '1', 'Period', 'T_sw', 'PulseWidth', 'duty_pct', 'PhaseDelay', '0');
blk(sys, 'simulink/Math Operations/Gain', 'V_GS_level', 'Gain', '12');
sig(sys, 'gate/1', 'V_GS_level/1');
blk(sys, 'simulink/Sources/Constant', 'one', 'Value', '1');
f = {'F_open', 'snub_ok'; 'F_esr', 'esr_ok'};          % 1 = healthy, 0 = fault present
for k = 1:2
    blk(sys, 'simulink/Math Operations/Gain', f{k,1}, 'Gain', [f{k,1} '_en']);
    sig(sys, 'fault_cmd/1', [f{k,1} '/1']);
    blk(sys, 'simulink/Math Operations/Add', f{k,2}, 'Inputs', '+-');
    sig(sys, 'one/1', [f{k,2} '/1']);
    sig(sys, [f{k,1} '/1'], [f{k,2} '/2']);
end
models = {'Behavioral_Simulink', 'Physical_Simscape'};
inputs = {'gate', 'snub_ok', 'esr_ok'};
for k = 1:2
    for j = 1:3, sig(sys, [inputs{j} '/1'], sprintf('%s/%d', models{k}, j)); end
end
names = {'V_DS_beh', 'V_DS_ee', 'V_GS', 'I_snub_beh', 'I_snub_ee', 'V_loc_beh', 'V_loc_ee'};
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
% Four states: drain voltage v_DS, loop current i_loop, capacitor voltage v_Cs, bus current i_bus.
%   Coss   dv_DS/dt   = I_load - i_loop - gate*v_DS/R_on
%   L_loop di_loop/dt = v_DS - V_f - (R_loop + R_d)*i_loop - v_loc     i_loop >= 0 (upper diode)
%   Cs     dv_Cs/dt   = i_loop - i_bus
%   L_bus  di_bus/dt  = v_loc - V_bus - R_bus*i_bus
%   v_loc = v_Cs + r*(i_loop - i_bus),  r = ESR, plus dESR or R_open while a fault is on
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 110]);
in = {'gate', 'snub_ok', 'esr_ok'};
for k = 1:numel(in), blk(sys, 'simulink/Sources/In1', in{k}); end
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';
add2 = @(lib, name, varargin) blk(sys, lib, name, varargin{:});
add2(K, 'I_load', 'Value', 'I_load');              add2(A, 'Sum_iC', 'Inputs', '+--');
add2(G, 'inv_Coss', 'Gain', '1/Coss');             add2(I, 'Int_vDS');
add2(P, 'gate_x_vDS');                             add2(G, 'inv_Ron', 'Gain', '1/R_on');
add2(K, 'V_f', 'Value', 'V_f');                    add2(A, 'Sum_vL', 'Inputs', '+---');
add2(G, 'inv_Lloop', 'Gain', '1/L_loop');          add2(G, 'R_loop_gain', 'Gain', 'R_loop + R_d');
add2(I, 'Int_iloop', 'LimitOutput', 'on', 'UpperSaturationLimit', 'inf', 'LowerSaturationLimit', '0');
add2(A, 'i_snub', 'Inputs', '+-');                 add2(G, 'inv_Cs', 'Gain', '1/Cs');
add2(I, 'Int_vCs', 'InitialCondition', 'V_bus');
add2(K, 'R_all', 'Value', 'ESR + dESR + R_open');  add2(G, 'R_open_gain', 'Gain', 'R_open');
add2(G, 'dESR_gain', 'Gain', 'dESR');              add2(A, 'r_snub', 'Inputs', '+--');
add2(P, 'v_r');                                    add2(A, 'v_loc', 'Inputs', '++');
add2(K, 'V_bus', 'Value', 'V_bus');                add2(A, 'Sum_vb', 'Inputs', '+--');
add2(G, 'inv_Lbus', 'Gain', '1/L_bus');            add2(I, 'Int_ibus');
add2(G, 'R_bus_gain', 'Gain', 'R_bus');
c = {'I_load','Sum_iC/1'; 'Int_iloop','Sum_iC/2'; 'inv_Ron','Sum_iC/3'; 'Sum_iC','inv_Coss/1'; ...
     'inv_Coss','Int_vDS/1'; 'gate','gate_x_vDS/1'; 'Int_vDS','gate_x_vDS/2'; 'gate_x_vDS','inv_Ron/1'; ...
     'Int_vDS','Sum_vL/1'; 'V_f','Sum_vL/2'; 'R_loop_gain','Sum_vL/3'; 'v_loc','Sum_vL/4'; ...
     'Sum_vL','inv_Lloop/1'; 'inv_Lloop','Int_iloop/1'; 'Int_iloop','R_loop_gain/1'; ...
     'Int_iloop','i_snub/1'; 'Int_ibus','i_snub/2'; 'i_snub','inv_Cs/1'; 'inv_Cs','Int_vCs/1'; ...
     'snub_ok','R_open_gain/1'; 'esr_ok','dESR_gain/1'; 'R_all','r_snub/1'; 'R_open_gain','r_snub/2'; ...
     'dESR_gain','r_snub/3'; 'i_snub','v_r/1'; 'r_snub','v_r/2'; 'Int_vCs','v_loc/1'; 'v_r','v_loc/2'; ...
     'v_loc','Sum_vb/1'; 'V_bus','Sum_vb/2'; 'R_bus_gain','Sum_vb/3'; 'Sum_vb','inv_Lbus/1'; ...
     'inv_Lbus','Int_ibus/1'; 'Int_ibus','R_bus_gain/1'};
for k = 1:size(c, 1), sig(sys, [c{k,1} '/1'], c{k,2}); end
outs = {'V_DS_out', 'Int_vDS/1'; 'I_snub_out', 'i_snub/1'; 'V_loc_out', 'v_loc/1'};
for k = 1:3
    blk(sys, 'simulink/Sinks/Out1', outs{k,1});
    sig(sys, outs{k,2}, [outs{k,1} '/1']);
end
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildPhysical(sys, LIB)
% Bus wiring on the left, commutation loop on the right, snubber branch between them.
% Blocks are placed by hand: arrangeSystem broke a branched electrical node in lab 001 (R2026b).
add_block('built-in/Subsystem', sys);
at = @(x, y, w, h) [x y x+w y+h];
in = {'gate', at(880,473,30,14); 'snub_ok', at(150,163,30,14); 'esr_ok', at(100,393,30,14)};
for k = 1:3, blk(sys, 'simulink/Sources/In1', in{k,1}, 'Position', in{k,2}); end
blk(sys, LIB.V, 'V_bus', 'dc_voltage', 'V_bus', 'Orientation', 'down', 'Position', at(40,460,40,40));
blk(sys, LIB.R, 'R_bus', 'R', 'R_bus', 'Position', at(150,90,40,20));
blk(sys, LIB.L, 'L_bus', 'l', 'L_bus', 'Position', at(240,90,40,20));
blk(sys, LIB.L, 'L_loop', 'l', 'L_loop', 'Position', at(570,90,40,20));
blk(sys, LIB.R, 'R_loop', 'R', 'R_loop', 'Position', at(650,90,40,20));
blk(sys, LIB.D, 'D_high', 'Vf', 'V_f', 'Ron', 'R_d', 'Orientation', 'left', 'Position', at(735,90,30,20));
blk(sys, LIB.I, 'I_load', 'dc_current', 'I_load', 'Orientation', 'left', 'Position', at(420,10,40,40));
blk(sys, LIB.C, 'C_oss', 'c', 'Coss', 'Orientation', 'down', 'Position', at(810,460,20,40));
blk(sys, LIB.Q, 'Q1', 'Rds', 'R_on', 'Goff', '1e-9', 'diode_Goff', '1e-9', 'Position', at(1090,455,40,50));
blk(sys, LIB.VS, 'VS_DS', 'Position', at(1190,455,40,50));
SW = {'Threshold', '0.5', 'Orientation', 'down'};
blk(sys, LIB.SW, 'F_open_switch', 'R_closed', '1e-4', 'G_open', '1/R_open', SW{:}, 'Position', at(370,150,40,40));
blk(sys, LIB.IS, 'I_sense', 'Orientation', 'down', 'Position', at(370,220,40,40));
blk(sys, LIB.C, 'C_snub', 'c', 'Cs', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_bus', ...
    'Orientation', 'down', 'Position', at(380,290,20,40));
blk(sys, LIB.R, 'R_ESR', 'R', 'ESR', 'Orientation', 'down', 'Position', at(380,350,20,30));
blk(sys, LIB.R, 'R_extra', 'R', 'dESR', 'Orientation', 'down', 'Position', at(380,420,20,40));
blk(sys, LIB.SW, 'F_esr_switch', 'R_closed', '1e-4', 'G_open', '1e-9', SW{:}, 'Position', at(260,420,40,40));
blk(sys, LIB.VS, 'VS_loc', 'Position', at(490,250,40,50));
blk(sys, LIB.PORT, '+', 'Side', 'Right', 'Position', at(1420,413,30,14));
blk(sys, LIB.PORT, '-', 'Side', 'Right', 'Position', at(1420,533,30,14));

% control signals: a switch is closed when its input is above 0.5
blk(sys, 'simulink/Math Operations/Gain', 'V_gate', 'Gain', '12', 'Position', at(940,465,40,30));
sig(sys, 'gate/1', 'V_gate/1');
s2p = {'S2PS_gate', 'V_gate', at(1020,470,20,20); 'S2PS_open', 'snub_ok', at(240,160,20,20); ...
       'S2PS_esr', 'esr_ok', at(180,390,20,20)};
for k = 1:3
    blk(sys, LIB.S2P, s2p{k,1}, 'Position', s2p{k,3});
    sig(sys, [s2p{k,2} '/1'], [s2p{k,1} '/1']);
end

% electrical wiring: block, port, block, port  (L1 = LConn(1), R2 = RConn(2))
w = {'V_bus','L1','R_bus','L1';          'R_bus','R1','L_bus','L1'; ...          % bus wiring
     'L_bus','R1','L_loop','L1';         'L_loop','R1','R_loop','L1'; ...        % loop
     'R_loop','R1','D_high','R1';        'D_high','L1','C_oss','L1'; ...
     'V_bus','L1','I_load','R1';         'I_load','L1','C_oss','L1'; ...         % load
     'C_oss','L1','Q1','R1';             'Q1','R1','VS_DS','L1'; ...             % drain
     'C_oss','L1','+','P'; ...
     'L_loop','L1','F_open_switch','L2'; 'F_open_switch','R1','I_sense','L1'; ... % snubber branch
     'I_sense','R2','C_snub','L1';       'C_snub','R1','R_ESR','L1'; ...
     'R_ESR','R1','R_extra','L1';        'R_extra','L1','F_esr_switch','L2'; ...
     'R_extra','R1','F_esr_switch','R1'; 'L_loop','L1','VS_loc','L1'; ...
     'V_bus','R1','R_extra','R1';        'R_extra','R1','VS_loc','R2'; ...       % 0 V return
     'R_extra','R1','C_oss','R1';        'C_oss','R1','Q1','R2'; ...
     'Q1','R2','VS_DS','R2';             'C_oss','R1','-','P'; ...
     'S2PS_gate','R1','Q1','L1';         'S2PS_open','R1','F_open_switch','L1'; ...
     'S2PS_esr','R1','F_esr_switch','L1'};
for k = 1:size(w, 1), wire(sys, w{k,1}, w{k,2}, w{k,3}, w{k,4}); end

% measurements: physical signal -> Simulink
m = {'V_DS', 'VS_DS', 'V', at(1300,340,30,20); 'I_snub', 'I_sense', 'A', at(1300,270,30,20); ...
     'V_loc', 'VS_loc', 'V', at(1300,200,30,20)};
for k = 1:3
    conv = ['PS2S_' m{k,1}];  y = m{k,4};
    blk(sys, LIB.P2S, conv, 'Unit', m{k,3}, 'Position', y);
    wire(sys, m{k,2}, 'R1', conv, 'P');
    blk(sys, 'simulink/Sinks/Out1', [m{k,1} '_out'], 'Position', at(1420, y(2) + 3, 30, 14));
    sig(sys, [conv '/1'], [m{k,1} '_out/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'C snubber cell (lab 003)';
m.Description = ['Capacitor across a half-bridge, close to the switches. Terminal + is the drain ' ...
    '(switch node), terminal - is the 0 V return. fault_cmd = 1 applies the chosen fault.'];
groups = {'gStage', 'Power stage'; 'gPar', 'Loop and bus wiring'; 'gSnub', 'Snubber'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_bus',      'DC bus voltage V_bus [V]',                    '400', 'gStage'
  'I_load',     'Switched load current I_load [A]',            '18',  'gStage'
  'f_sw_kHz',   'Switching frequency f_sw [kHz]',              '125', 'gStage'
  'duty_pct',   'Q1 on-time [% of the period]',                '50',  'gStage'
  'R_on_mOhm',  'MOSFET on-resistance R_on [mOhm]',            '50',  'gStage'
  'C_oss_pF',   'Switch output capacitance C_oss [pF]',        '350', 'gStage'
  'V_f',        'Upper diode forward voltage V_f [V]',         '0.8', 'gStage'
  'R_d_mOhm',   'Upper diode on-resistance R_d [mOhm]',        '50',  'gStage'
  'L_loop_nH',  'Commutation loop inductance L_loop [nH]',     '12',  'gPar'
  'R_loop_mOhm','Commutation loop resistance R_loop [mOhm]',   '100', 'gPar'
  'L_bus_nH',   'Bus wiring inductance L_bus [nH]',            '100', 'gPar'
  'R_bus',      'Bus wiring and bulk capacitor resistance R_bus [Ohm]', '0.3', 'gPar'
  'C_snub_nF',  'Snubber capacitance C_snub [nF]',             '100', 'gSnub'
  'ESR_mOhm',   'Snubber series resistance ESR [mOhm]',        '15',  'gSnub'
  'ESR_bad_mOhm', 'ESR during the high-ESR fault [mOhm]',      '250', 'gFault'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'C_snub open', 'C_snub high ESR'}, ...
    'Value', 'C_snub open', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'T_sw = 1e-3/f_sw_kHz;  R_on = R_on_mOhm*1e-3;  Coss = C_oss_pF*1e-12;  R_d = R_d_mOhm*1e-3;', ...
  'L_loop = L_loop_nH*1e-9;  R_loop = R_loop_mOhm*1e-3;  L_bus = L_bus_nH*1e-9;', ...
  'Cs = C_snub_nF*1e-9;  ESR = ESR_mOhm*1e-3;  dESR = (ESR_bad_mOhm - ESR_mOhm)*1e-3;', ...
  'R_open = 1e4;   % an open joint: 10 kOhm, so that leftover inductor current has a path', ...
  'F_open_en = double(fault_mode == 2);  F_esr_en = double(fault_mode == 3);', ...
  'assert(dESR > 0, ''The faulty ESR must be larger than the healthy ESR.'');', ...
  'assert(Cs > 20*Coss, ''C_snub must be much larger than C_oss (at least 20 times).'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, cellPath)
% Hand values from the mask values, next to what each model produced.
p = @(name) str2double(get_param(cellPath, name));
Vb = p('V_bus');  I = p('I_load');  f = p('f_sw_kHz')*1e3;  Co = p('C_oss_pF')*1e-12;
Ll = p('L_loop_nH')*1e-9;  Lb = p('L_bus_nH')*1e-9;  Cs = p('C_snub_nF')*1e-9;  E = p('ESR_mOhm')*1e-3;
Rb = p('R_bus');  Rl = (p('R_loop_mOhm') + p('R_d_mOhm'))*1e-3;
kd = @(z) exp(-z*acos(z)/sqrt(1 - z^2));
pk = @(L, R) Vb + p('V_f') + I*R + I*sqrt(L/Co)*kd(R/2*sqrt(Co/L));
P_esr = f*(Lb*I^2*E/(E + Rb) + 0.5*Ll*I^2*E/(E + Rl));   % slow ring at both edges, fast ring at turn-off

t = ts.Time;  d = squeeze(ts.Data);  if size(d,1) ~= numel(t), d = d.'; end
[t, iu] = unique(t);  d = d(iu,:);
r.t = t;  r.V_DS = d(:,1:2);  r.V_GS = d(:,3);  r.I_snub = d(:,4:5);  r.V_loc = d(:,6:7);
T = 1/f;  t_off = T*p('duty_pct')/100;  t_off2 = T + t_off;
ok = t < t_fault;  bad = t >= t_off2;  cyc = t >= t_off & t < min(t_fault, t_off2);
meas = zeros(4, 2);
for k = 1:2                                        % 1 = behavioral, 2 = Simscape
    v = r.V_DS(:,k);  i = r.I_snub(:,k);
    meas(:,k) = [max(v(ok)); max(r.V_loc(ok,k)) - Vb; E*f*trapz(t(cyc), i(cyc).^2); max(v(bad))];
end
names = {'peak V_DS, healthy [V]'; 'local bus swing [V]'; 'heat in the ESR [W]'; 'peak V_DS after the fault [V]'};
hand = [pk(Ll, Rl + E); I*sqrt(Lb/Cs); P_esr; NaN];
switch get_param(cellPath, 'fault_mode')
    case 'C_snub open',     hand(4) = pk(Ll + Lb, Rl + Rb);
    case 'C_snub high ESR', hand(4) = pk(Ll, Rl + p('ESR_bad_mOhm')*1e-3);
end
r.table = table(names, hand, meas(:,1), meas(:,2), 'VariableNames', {'quantity', 'hand', 'behavioral', 'Simscape'});
r.rms_diff_pct = 100*sqrt(trapz(t, diff(r.V_DS, 1, 2).^2)/t(end))/Vb;

fprintf('\nLab 003 C snubber: hand values against the two models\n');
fprintf('%-32s %9s %12s %9s\n', 'quantity', 'hand', 'behavioral', 'Simscape');
for k = 1:numel(names), fprintf('%-32s %9.2f %12.2f %9.2f\n', names{k}, hand(k), meas(k,1), meas(k,2)); end
fprintf('V_DS rms difference between the models: %.3f %% of V_bus\n', r.rms_diff_pct);
if r.rms_diff_pct > 1
    warning('Circuit003:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.V_DS, r.V_GS, r.I_snub, r.V_loc};
label = {'CH1 V_{DS} (V)', 'CH2 V_{GS} (V)', 'CH3 I_{snub} (A)', 'CH4 local bus (V)'};
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, r.t*1e6, data{k}, 'LineWidth', 1.1);
    if numel(h) == 2, h(2).LineStyle = '--'; end
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [3 r.t(end)*1e6]);  xline(ax, t_fault*1e6, ':', 'fault');
    if k == 4, ylim(ax, [0 1.1*max(r.V_DS(:))]);  end   % cuts off a model-only spike, see the guide, Step 10
    if k == 3, legend(ax, h, {'Behavioral', 'Simscape'}, 'Location', 'northeast'); end
end
xlabel(tl, 'Time (\mus)');
title(tl, sprintf('Lab 003 C snubber: healthy to %g \\mus, then %s', t_fault*1e6, strrep(fault_name, '_', '\_')));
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
