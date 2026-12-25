function r = build_Circuit_004()
%BUILD_CIRCUIT_004  Lab 004: energy-recovery LCD snubber on a hard-switched IGBT.
%   Creates Circuit_004_LCD_Snubber.slx next to this file, runs it, prints the
%   hand values next to the two models, saves Circuit_004_waveforms.png and
%   opens a 4-channel Scope.
%
%   The masked block LCD_Snubber_Cell holds two models of the same circuit:
%     Behavioral_Simulink : four state equations built from Integrator blocks
%     Physical_Simscape   : Simscape Electrical (ee_lib) components
%   The Scope overlays them, so a wiring mistake shows up as two different traces.
%   To learn how to build it step by step, start with Circuit_004_HandsOn.m.
%
%   The return winding (1:N, back to the bus through D3) is modelled as the voltage
%   it shows on the primary side, V_ret = (V_bus + V_f)/N. Core reset is not modelled.
%
%   Needs Simulink, Simscape and Simscape Electrical (written for R2026a or
%   later, tested in R2026b). No powerlib blocks. Re-running overwrites the .slx.

mdl     = 'Circuit_004_LCD_Snubber';
here    = fileparts(mfilename('fullpath'));
t_fault = 29e-6;     % fault_cmd steps 0 -> 1 here, while Q1 is on and C_s is empty
t_stop  = 100e-6;    % at 50 kHz: turn-offs at 10, 30, 50, 70 and 90 us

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
LIB.Q    = ['ee_lib/Semiconductors &' NL 'Converters/IGBT' NL '(Ideal,' NL 'Switching)'];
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

cellPath = [mdl '/LCD_Snubber_Cell'];
add_block('built-in/Subsystem', cellPath, 'Position', [220 80 380 400]);
buildBehavioral([cellPath '/Behavioral_Simulink']);
buildPhysical([cellPath '/Physical_Simscape'], LIB);
buildCellWiring(cellPath, LIB);
createMask(cellPath);

%% top level: fault step, ground, solver configuration, scope
blk(mdl, 'simulink/Sources/Step', 'Fault_Step', 'Time', num2str(t_fault), 'Before', '0', 'After', '1', ...
    'Position', [80 225 120 255]);
sig(mdl, 'Fault_Step/1', 'LCD_Snubber_Cell/1');
blk(mdl, LIB.GND, 'Electrical_Reference', 'Position', [420 440 450 470]);
blk(mdl, LIB.SC,  'Solver_Configuration', 'Position', [300 440 360 470]);
wire(mdl, 'LCD_Snubber_Cell', 'R2', 'Electrical_Reference', 'P');
wire(mdl, 'LCD_Snubber_Cell', 'R2', 'Solver_Configuration', 'P');

% cell outputs in pairs (behavioral, Simscape): V_CE, I_C, I_rec, V_Cs
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', 'Position', [620 90 670 390]);
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
pairs = {'Mux_VCE', 'Mux_IC', 'Mux_Irec', 'Mux_VCs'};
for k = 1:4
    blk(mdl, 'simulink/Signal Routing/Mux', pairs{k}, 'Inputs', '2', 'Position', [520 30+75*k 525 70+75*k]);
    a = sig(mdl, sprintf('LCD_Snubber_Cell/%d', 2*k-1), [pairs{k} '/1']);
    b = sig(mdl, sprintf('LCD_Snubber_Cell/%d', 2*k),   [pairs{k} '/2']);
    set_param(a, 'Name', 'Behavioral'); set_param(b, 'Name', 'Simscape');
    sig(mdl, [pairs{k} '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', 'Inputs', '8', 'Position', [520 480 525 610]);
for k = 1:8, sig(mdl, sprintf('LCD_Snubber_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', 'VariableName', 'c004', 'SaveFormat', 'Timeseries', ...
    'Position', [580 530 660 560]);
sig(mdl, 'Mux_log/1', 'Log/1');

set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '2e-9', ...
    'RelTol', '1e-6', 'ReturnWorkspaceOutputs', 'on');

titles = {'CH1  V_CE', 'CH2  I_C', 'CH3  I_rec', 'CH4  V_Cs'};
units  = {'V', 'A', 'A', 'V'};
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
r = evaluate(out.c004, t_fault, cellPath);
plotWaveforms(r, t_fault, get_param(cellPath, 'fault_mode'), fullfile(here, 'Circuit_004_waveforms.png'));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildCellWiring(sys, LIB)
% Gate timing and fault logic. Both models get the same three inputs.
blk(sys, 'simulink/Sources/In1', 'fault_cmd');
blk(sys, 'simulink/Sources/Pulse Generator', 'gate', 'PulseType', 'Time based', ...   % 1 = Q1 on
    'Amplitude', '1', 'Period', 'T_sw', 'PulseWidth', 'duty_pct', 'PhaseDelay', '0');
blk(sys, 'simulink/Sources/Constant', 'one', 'Value', '1');
f = {'F_d2', 'd2_ok'; 'F_cs', 'cs_ok'};                % 1 = healthy, 0 = fault present
for k = 1:2
    blk(sys, 'simulink/Math Operations/Gain', f{k,1}, 'Gain', [f{k,1} '_en']);
    sig(sys, 'fault_cmd/1', [f{k,1} '/1']);
    blk(sys, 'simulink/Math Operations/Add', f{k,2}, 'Inputs', '+-');
    sig(sys, 'one/1', [f{k,2} '/1']);
    sig(sys, [f{k,1} '/1'], [f{k,2} '/2']);
end
models = {'Behavioral_Simulink', 'Physical_Simscape'};
inputs = {'gate', 'd2_ok', 'cs_ok'};
for k = 1:2
    for j = 1:3, sig(sys, [inputs{j} '/1'], sprintf('%s/%d', models{k}, j)); end
end
names = {'V_CE', 'I_C', 'I_rec', 'V_Cs'};  tag = {'_beh', '_ee'};
for j = 1:4
    for k = 1:2
        blk(sys, 'simulink/Sinks/Out1', [names{j} tag{k}]);
        sig(sys, sprintf('%s/%d', models{k}, j), [names{j} tag{k} '/1']);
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
% Four states: current in L_s, collector voltage v_CE, voltage of C_s, recovery current i_rec.
%   Ls   diL/dt   = vL      vL = min( V_bus + V_f + R_d*(I_load - iL) - v_CE ,  R_core*(I_load - iL) )
%   Coss dv_CE/dt = iL + vL/R_core - i1 + i_rec + iQd - gate*iQ
%   Cs   dv_Cs/dt = i1 - i_rec
%   Lr   di_rec/dt = v_Cs - v_CE - V_f - V_ret - (R_r + R_d)*i_rec      i_rec >= 0 (diode D2)
%   i1 = (v_CE - v_Cs - V_f)/R_d,  iQ = (v_CE - V_on)/R_on,  iQd = (-v_CE - V_f)/R_d,  all >= 0
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 130]);
in = {'gate', 'd2_ok', 'cs_ok'};
for k = 1:numel(in), blk(sys, 'simulink/Sources/In1', in{k}); end
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';  LIM = 'simulink/Discontinuities/Saturation';
% zero-crossing detection is off here: a diode resting exactly at its threshold stalls the solver
pass = {'UpperLimit', 'inf', 'LowerLimit', '0', 'ZeroCross', 'off'};
add2 = @(lib, name, varargin) blk(sys, lib, name, varargin{:});
add2(K, 'I_load', 'Value', 'I_load');        add2(A, 'i_fw', 'Inputs', '+-');
add2(G, 'R_d_gain', 'Gain', 'R_d');          add2(K, 'V_top', 'Value', 'V_bus + V_f');
add2(A, 'Sum_v', 'Inputs', '++-');           add2(G, 'R_core_gain', 'Gain', 'R_core');
add2('simulink/Math Operations/MinMax', 'v_L', 'Function', 'min', 'Inputs', '2');
add2(G, 'inv_Ls', 'Gain', '1/Ls');           add2(I, 'Int_iL');
add2(G, 'inv_Rcore', 'Gain', '1/R_core');    add2(A, 'i_C', 'Inputs', '++-+');
add2(A, 'Sum_C', 'Inputs', '++-');           add2(G, 'inv_Coss', 'Gain', '1/Coss');
add2(I, 'Int_vCE');
add2(K, 'V_on', 'Value', 'V_on');            add2(A, 'Sum_Q', 'Inputs', '+-');
add2(G, 'inv_Ron', 'Gain', '1/R_on');        add2(LIM, 'i_Q', pass{:});
add2(P, 'gate_x_iQ');
add2(K, 'V_f', 'Value', 'V_f');              add2(A, 'Sum_Qd', 'Inputs', '--');
add2(G, 'inv_Rd', 'Gain', '1/R_d');          add2(LIM, 'i_Qd', pass{:});
add2(A, 'Sum_1', 'Inputs', '+--');           add2(G, 'inv_Rd1', 'Gain', '1/R_d');
add2(LIM, 'i_1', pass{:});                   add2(P, 'i_D1');
add2(A, 'i_Cs', 'Inputs', '+-');             add2(G, 'inv_Cs', 'Gain', '1/Cs');
add2(I, 'Int_vCs');
add2(K, 'V_drops', 'Value', 'V_f + V_ret');  add2(A, 'Sum_r', 'Inputs', '+---');
add2(P, 'if_ok');                            add2(G, 'inv_Lr', 'Gain', '1/Lr');
add2(I, 'Int_irec', 'LimitOutput', 'on', 'UpperSaturationLimit', 'inf', 'LowerSaturationLimit', '0');
add2(G, 'R_r_gain', 'Gain', 'R_r + R_d');
c = {'I_load','i_fw/1'; 'Int_iL','i_fw/2'; 'i_fw','R_d_gain/1'; 'i_fw','R_core_gain/1'; ...
     'V_top','Sum_v/1'; 'R_d_gain','Sum_v/2'; 'Int_vCE','Sum_v/3'; 'Sum_v','v_L/1'; 'R_core_gain','v_L/2'; ...
     'v_L','inv_Ls/1'; 'inv_Ls','Int_iL/1'; 'v_L','inv_Rcore/1'; ...
     'Int_iL','i_C/1'; 'inv_Rcore','i_C/2'; 'i_D1','i_C/3'; 'Int_irec','i_C/4'; ...
     'i_C','Sum_C/1'; 'i_Qd','Sum_C/2'; 'gate_x_iQ','Sum_C/3'; 'Sum_C','inv_Coss/1'; 'inv_Coss','Int_vCE/1'; ...
     'Int_vCE','Sum_Q/1'; 'V_on','Sum_Q/2'; 'Sum_Q','inv_Ron/1'; 'inv_Ron','i_Q/1'; ...
     'gate','gate_x_iQ/1'; 'i_Q','gate_x_iQ/2'; ...
     'Int_vCE','Sum_Qd/1'; 'V_f','Sum_Qd/2'; 'Sum_Qd','inv_Rd/1'; 'inv_Rd','i_Qd/1'; ...
     'Int_vCE','Sum_1/1'; 'Int_vCs','Sum_1/2'; 'V_f','Sum_1/3'; 'Sum_1','inv_Rd1/1'; 'inv_Rd1','i_1/1'; ...
     'i_1','i_D1/1'; 'cs_ok','i_D1/2'; 'i_D1','i_Cs/1'; 'Int_irec','i_Cs/2'; 'i_Cs','inv_Cs/1'; ...
     'inv_Cs','Int_vCs/1'; 'Int_vCs','Sum_r/1'; 'Int_vCE','Sum_r/2'; 'V_drops','Sum_r/3'; ...
     'R_r_gain','Sum_r/4'; 'Sum_r','if_ok/1'; 'd2_ok','if_ok/2'; 'if_ok','inv_Lr/1'; ...
     'inv_Lr','Int_irec/1'; 'Int_irec','R_r_gain/1'};
for k = 1:size(c, 1), sig(sys, [c{k,1} '/1'], c{k,2}); end
outs = {'V_CE_out', 'Int_vCE/1'; 'I_C_out', 'i_C/1'; 'I_rec_out', 'Int_irec/1'; 'V_Cs_out', 'Int_vCs/1'};
for k = 1:4
    blk(sys, 'simulink/Sinks/Out1', outs{k,1});
    sig(sys, outs{k,2}, [outs{k,1} '/1']);
end
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildPhysical(sys, LIB)
% Load and freewheel diode top left, switch below, recovery branch on top, C_s on the right.
% Blocks are placed by hand: arrangeSystem broke a branched electrical node in lab 001 (R2026b).
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 130]);
at = @(x, y, w, h) [x y x+w y+h];
in = {'gate', at(330,393,30,14); 'd2_ok', at(1130,153,30,14); 'cs_ok', at(1130,283,30,14)};
for k = 1:3, blk(sys, 'simulink/Sources/In1', in{k,1}, 'Position', in{k,2}); end
DI = {'Vf', 'V_f', 'Ron', 'R_d', 'Goff', '1e-9'};
blk(sys, LIB.V, 'V_bus', 'dc_voltage', 'V_bus', 'Orientation', 'down', 'Position', at(60,340,40,40));
blk(sys, LIB.I, 'I_load', 'dc_current', 'I_load', 'Orientation', 'up', 'Position', at(190,90,40,40));
blk(sys, LIB.D, 'D_fw', DI{:}, 'Orientation', 'up', 'Position', at(290,95,20,30));
blk(sys, LIB.L, 'L_s', 'l', 'Ls', 'Position', at(400,190,40,20));
blk(sys, LIB.R, 'R_core', 'R', 'R_core', 'Position', at(400,240,40,20));
blk(sys, LIB.IS, 'I_C_sense', 'Orientation', 'down', 'Position', at(560,270,40,40));
blk(sys, LIB.Q, 'Q1', 'Vf', 'V_on', 'Ron', 'R_on', 'Goff', '1e-9', 'Position', at(560,375,40,50));
blk(sys, LIB.D, 'D_Q1', DI{:}, 'Orientation', 'up', 'Position', at(650,385,20,30));
blk(sys, LIB.C, 'C_oss', 'c', 'Coss', 'Orientation', 'down', 'Position', at(720,380,20,40));
blk(sys, LIB.VS, 'VS_CE', 'Position', at(790,375,40,50));
blk(sys, LIB.D, 'D1', DI{:}, 'Position', at(740,190,30,20));
SW = {'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5'};
blk(sys, LIB.SW, 'F_cs_switch', SW{:}, 'Orientation', 'down', 'Position', at(910,270,40,40));
blk(sys, LIB.C, 'C_s', 'c', 'Cs', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0', ...
    'Orientation', 'down', 'Position', at(920,380,20,40));
blk(sys, LIB.VS, 'VS_Cs', 'Position', at(1000,375,40,50));
blk(sys, LIB.SW, 'F_d2_switch', SW{:}, 'Orientation', 'up', 'Position', at(990,120,40,40));
blk(sys, LIB.D, 'D2', DI{:}, 'Orientation', 'left', 'Position', at(880,50,30,20));
blk(sys, LIB.L, 'L_r', 'l', 'Lr', 'Orientation', 'left', 'Position', at(790,50,40,20));
blk(sys, LIB.R, 'R_r', 'R', 'R_r', 'Orientation', 'left', 'Position', at(700,50,40,20));
blk(sys, LIB.V, 'V_ret', 'dc_voltage', 'V_ret', 'Orientation', 'left', 'Position', at(610,40,40,40));
blk(sys, LIB.IS, 'I_rec_sense', 'Orientation', 'left', 'Position', at(520,40,40,40));
blk(sys, LIB.PORT, '+', 'Side', 'Right', 'Position', at(1480,453,30,14));
blk(sys, LIB.PORT, '-', 'Side', 'Right', 'Position', at(1480,513,30,14));

% control signals: a switch is closed when its input is above 0.5
blk(sys, 'simulink/Math Operations/Gain', 'V_gate', 'Gain', '15', 'Position', at(400,385,40,30));
sig(sys, 'gate/1', 'V_gate/1');
blk(sys, LIB.S2P, 'S2PS_gate', 'Position', at(480,390,20,20));
sig(sys, 'V_gate/1', 'S2PS_gate/1');
s2p = {'S2PS_d2', 'd2_ok', at(1190,150,20,20); 'S2PS_cs', 'cs_ok', at(1190,280,20,20)};
for k = 1:2
    blk(sys, LIB.S2P, s2p{k,1}, 'Position', s2p{k,3});
    sig(sys, [s2p{k,2} '/1'], [s2p{k,1} '/1']);
end

% electrical wiring: block, port, block, port  (L1 = LConn(1), R2 = RConn(2))
w = {'V_bus','L1','I_load','R1';       'V_bus','L1','D_fw','R1'; ...            % bus to load and D_fw
     'I_load','L1','D_fw','L1';        'D_fw','L1','L_s','L1'; ...              % load node
     'L_s','L1','R_core','L1';         'L_s','R1','R_core','R1'; ...
     'L_s','R1','I_C_sense','L1';      'I_C_sense','R2','Q1','R1'; ...          % collector
     'Q1','R1','D_Q1','R1';            'D_Q1','R1','C_oss','L1'; ...
     'C_oss','L1','VS_CE','L1';        'L_s','R1','D1','L1'; ...
     'D1','R1','F_cs_switch','L2';     'F_cs_switch','R1','C_s','L1'; ...       % C_s branch
     'C_s','L1','VS_Cs','L1'; ...
     'D1','R1','F_d2_switch','L2';     'F_d2_switch','R1','D2','L1'; ...        % recovery branch
     'D2','R1','L_r','L1';             'L_r','R1','R_r','L1'; ...
     'R_r','R1','V_ret','L1';          'V_ret','R1','I_rec_sense','L1'; ...
     'I_rec_sense','R2','L_s','R1'; ...
     'V_bus','R1','Q1','R2';           'Q1','R2','D_Q1','L1'; ...               % 0 V return
     'D_Q1','L1','C_oss','R1';         'C_oss','R1','VS_CE','R2'; ...
     'C_oss','R1','C_s','R1';          'C_s','R1','VS_Cs','R2'; ...
     'L_s','R1','+','P';               'C_s','R1','-','P'; ...
     'S2PS_gate','R1','Q1','L1';       'S2PS_d2','R1','F_d2_switch','L1'; ...
     'S2PS_cs','R1','F_cs_switch','L1'};
for k = 1:size(w, 1), wire(sys, w{k,1}, w{k,2}, w{k,3}, w{k,4}); end

% measurements: physical signal -> Simulink
m = {'V_CE', 'VS_CE', 'V'; 'I_C', 'I_C_sense', 'A'; 'I_rec', 'I_rec_sense', 'A'; 'V_Cs', 'VS_Cs', 'V'};
y = [390 340 90 210];
for k = 1:4
    conv = ['PS2S_' m{k,1}];
    blk(sys, LIB.P2S, conv, 'Unit', m{k,3}, 'Position', at(1340, y(k), 30, 20));
    wire(sys, m{k,2}, 'R1', conv, 'P');
    blk(sys, 'simulink/Sinks/Out1', [m{k,1} '_out'], 'Position', at(1480, y(k) + 3, 30, 14));
    sig(sys, [conv '/1'], [m{k,1} '_out/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Energy-recovery LCD snubber cell (lab 004)';
m.Description = ['IGBT with a turn-on inductor L_s, a turn-off capacitor C_s and a recovery branch that ' ...
    'sends the energy back to the bus. Terminal + is the collector, terminal - is the 0 V return. ' ...
    'fault_cmd = 1 applies the chosen fault.'];
groups = {'gStage', 'Power stage'; 'gSnub', 'Snubber'; 'gRec', 'Energy recovery'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_bus',     'DC bus voltage V_bus [V]',                    '400',  'gStage'
  'I_load',    'Load current I_load [A]',                     '20',   'gStage'
  'f_sw_kHz',  'Switching frequency f_sw [kHz]',              '50',   'gStage'
  'duty_pct',  'Q1 on-time [% of the period]',                '50',   'gStage'
  'V_on',      'IGBT threshold voltage drop V_on [V]',        '1.3',  'gStage'
  'R_on_mOhm', 'IGBT on-resistance R_on [mOhm]',              '20',   'gStage'
  'C_oss_pF',  'IGBT output capacitance C_oss [pF]',          '200',  'gStage'
  'V_f',       'Forward voltage of all diodes V_f [V]',       '1.2',  'gStage'
  'R_d_mOhm',  'On-resistance of all diodes R_d [mOhm]',      '20',   'gStage'
  'L_s_uH',    'Turn-on inductor L_s [uH]',                   '4.5',  'gSnub'
  'R_core',    'Core loss resistance across L_s [Ohm]',       '1000', 'gSnub'
  'C_s_nF',    'Turn-off capacitor C_s [nF]',                 '22',   'gSnub'
  'L_r_uH',    'Recovery inductor L_r [uH]',                  '15',   'gRec'
  'R_r_mOhm',  'Resistance of the recovery branch R_r [mOhm]', '50',  'gRec'
  'N_ret',     'Turns ratio of the return winding N',         '2',    'gRec'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'D2 open', 'C_s open'}, ...
    'Value', 'D2 open', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'T_sw = 1e-3/f_sw_kHz;  R_on = R_on_mOhm*1e-3;  Coss = C_oss_pF*1e-12;  R_d = R_d_mOhm*1e-3;', ...
  'Ls = L_s_uH*1e-6;  Cs = C_s_nF*1e-9;  Lr = L_r_uH*1e-6;  R_r = R_r_mOhm*1e-3;', ...
  'V_ret = (V_bus + V_f)/N_ret;   % the bus, seen through the return winding and D3', ...
  'F_d2_en = double(fault_mode == 2);  F_cs_en = double(fault_mode == 3);', ...
  'assert(N_ret >= 1, ''The return winding needs a turns ratio of 1 or more.'');', ...
  'assert(Cs > 20*Coss, ''C_s must be much larger than C_oss (at least 20 times).'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, cellPath)
% Hand values from the mask values, next to what each model produced.
p = @(name) str2double(get_param(cellPath, name));
Vb = p('V_bus');  I = p('I_load');  T = 1e-3/p('f_sw_kHz');  Vf = p('V_f');  Co = p('C_oss_pF')*1e-12;
Ls = p('L_s_uH')*1e-6;  Cs = p('C_s_nF')*1e-9;  Lr = p('L_r_uH')*1e-6;  Vr = (Vb + Vf)/p('N_ret');
Vpk = Vb + Vf + I*sqrt(Ls/Cs);                 % peak voltage
Von = min(Vpk, 2*(Vb + Vf + Vr) - Vpk);        % what is left on C_s at the next turn-on

t = ts.Time;  d = squeeze(ts.Data);  if size(d,1) ~= numel(t), d = d.'; end
[t, iu] = unique(t);  d = d(iu,:);
r.t = t;  r.V_CE = d(:,1:2);  r.I_C = d(:,3:4);  r.I_rec = d(:,5:6);  r.V_Cs = d(:,7:8);
t_off = T*p('duty_pct')/100;                   % first turn-off; first turn-on that matters is at T
n = 1 + floor((t(end) - t_off)/T);             % number of turn-offs in the run
last = t_off + (n - 1)*T;                      % the last one
n_bad = sum(t_off + (0:n-1)*T > t_fault);      % turn-offs after the fault
meas = zeros(6, 2);
for k = 1:2                                    % 1 = behavioral, 2 = Simscape
    v = r.V_CE(:,k);  i = r.I_C(:,k);  ir = r.I_rec(:,k);  vc = r.V_Cs(:,k);
    on = t >= T & t < min(T + t_off, t_fault);
    meas(:,k) = [slope(t, v, 0.1*Vb, 0.9*Vb, t_off - 1e-7)/1e6; slope(t, i, 0.1*I, 0.9*I, T - 1e-8)/1e6; ...
                 max(v(t < t_fault)); interp1(t, vc, T); max(ir(on)); max(v(t >= last))];
end
names = {'turn-off slope [V/us]'; 'turn-on slope [A/us]'; 'peak V_CE, healthy [V]'; ...
         'C_s at the next turn-on [V]'; 'peak recovery current [A]'; 'last peak after the fault [V]'};
hand = [I/(Cs + Co)/1e6; (Vb/Ls + (Von - Vr)/Lr)/1e6; Vpk; Von; (Von - Vr)*sqrt(Cs/Lr); Vpk];
% the turn-on slope has two parts: the load current through L_s and the recovery current through L_r
switch get_param(cellPath, 'fault_mode')
    case 'D2 open'                             % C_s is never emptied: every turn-off adds L_s energy
        hand(6) = Vb + Vf + I*sqrt(n_bad*Ls/Cs);
    case 'C_s open'                            % L_s rings with C_oss alone, damped by R_core
        z = sqrt(Ls/Co)/(2*p('R_core'));
        hand(6) = Vb + Vf + I*sqrt(Ls/Co)*exp(-z*acos(z)/sqrt(1 - z^2));
end
r.table = table(names, hand, meas(:,1), meas(:,2), 'VariableNames', {'quantity', 'hand', 'behavioral', 'Simscape'});
r.rms_diff_pct = 100*sqrt(trapz(t, diff(r.V_CE, 1, 2).^2)/t(end))/Vb;

cyc = t >= t_off & t <= t_off + T;             % one healthy cycle, Simscape
r.E_Cs  = 0.5*Cs*max(r.V_Cs(cyc,2))^2;
r.E_ret = Vb/p('N_ret')*trapz(t(cyc), r.I_rec(cyc,2));
r.E_off = Vb*Cs*(max(r.V_Cs(cyc,2)) - meas(4,2));

fprintf('\nLab 004 energy-recovery LCD snubber: hand values against the two models\n');
fprintf('%-32s %9s %12s %9s\n', 'quantity', 'hand', 'behavioral', 'Simscape');
for k = 1:numel(names), fprintf('%-32s %9.1f %12.1f %9.1f\n', names{k}, hand(k), meas(k,1), meas(k,2)); end
fprintf('Energy per cycle: %.2f mJ in C_s; returned %.2f mJ by the winding, %.2f mJ through L_s and D_fw\n', ...
    r.E_Cs*1e3, r.E_ret*1e3, r.E_off*1e3);
fprintf('V_CE rms difference between the models: %.3f %% of V_bus\n', r.rms_diff_pct);
if r.rms_diff_pct > 1
    warning('Circuit004:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

function s = slope(t, y, a, b, t0)
% Average slope between the levels a and b on the first rise after t0.
s = (b - a)/(cross(t, y, b, t0) - cross(t, y, a, t0));
end

function tc = cross(t, y, level, t0)
k = find(t > t0 & y >= level, 1);
tc = t(k-1) + (level - y(k-1))*(t(k) - t(k-1))/(y(k) - y(k-1));
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.V_CE, r.I_C, r.I_rec, r.V_Cs};
label = {'CH1 V_{CE} (V)', 'CH2 I_C (A)', 'CH3 I_{rec} (A)', 'CH4 V_{Cs} (V)'};
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, r.t*1e6, data{k}, 'LineWidth', 1.1);
    h(2).LineStyle = '--';
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [0 r.t(end)*1e6]);  xline(ax, t_fault*1e6, ':', 'fault');
    if k == 3, legend(ax, h, {'Behavioral', 'Simscape'}, 'Location', 'northeast'); end
end
xlabel(tl, 'Time (\mus)');
title(tl, sprintf('Lab 004 LCD snubber: healthy to %g \\mus, then %s', t_fault*1e6, strrep(fault_name, '_', '\_')));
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
