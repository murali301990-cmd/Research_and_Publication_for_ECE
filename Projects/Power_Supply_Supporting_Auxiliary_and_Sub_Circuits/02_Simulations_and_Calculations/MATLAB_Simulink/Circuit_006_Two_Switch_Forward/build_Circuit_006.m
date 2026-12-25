function r = build_Circuit_006()
%BUILD_CIRCUIT_006  Lab 006: two-switch forward primary clamp (two reset diodes).
%   Creates Circuit_006_Two_Switch_Forward.slx next to this file, runs it, prints
%   the hand values next to the two models, saves Circuit_006_waveforms.png and
%   opens a 4-channel Scope.
%
%   The masked block Two_Switch_Forward_Cell holds two models of the same circuit:
%     Behavioral_Simulink : four state equations built from Integrator blocks
%     Physical_Simscape   : Simscape Electrical (ee_lib) components
%   The Scope overlays them, so a wiring mistake shows up as two different traces.
%   To learn how to build it step by step, start with Circuit_006_HandsOn.m.
%
%   Needs Simulink, Simscape and Simscape Electrical (written for R2026a or
%   later, tested in R2026b). No powerlib blocks. Re-running overwrites the .slx.

mdl     = 'Circuit_006_Two_Switch_Forward';
here    = fileparts(mfilename('fullpath'));
t_fault = 32e-6;     % fault_cmd steps 0 -> 1 here, while both switches are on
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
LIB.I    = 'ee_lib/Sources/Current Source';
LIB.VS   = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
LIB.IS   = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
LIB.GND  = ['ee_lib/Connectors &' NL 'References/Electrical Reference'];
LIB.SC   = 'nesl_utility/Solver Configuration';
LIB.S2P  = 'nesl_utility/Simulink-PS Converter';
LIB.P2S  = 'nesl_utility/PS-Simulink Converter';
LIB.PORT = 'nesl_utility/Connection Port';

cellName = 'Two_Switch_Forward_Cell';
cellPath = [mdl '/' cellName];
add_block('built-in/Subsystem', cellPath, 'Position', [220 80 400 420]);
buildBehavioral([cellPath '/Behavioral_Simulink']);
buildPhysical([cellPath '/Physical_Simscape'], LIB);
buildCellWiring(cellPath, LIB);
createMask(cellPath);

%% top level: fault step, ground, solver configuration, scope
blk(mdl, 'simulink/Sources/Step', 'Fault_Step', 'Time', num2str(t_fault), 'Before', '0', 'After', '1', ...
    'Position', [80 235 120 265]);
sig(mdl, 'Fault_Step/1', [cellName '/1']);
blk(mdl, LIB.GND, 'Electrical_Reference', 'Position', [440 460 470 490]);
blk(mdl, LIB.SC,  'Solver_Configuration', 'Position', [300 460 360 490]);
wire(mdl, cellName, 'R2', 'Electrical_Reference', 'P');
wire(mdl, cellName, 'R2', 'Solver_Configuration', 'P');

% cell outputs: 1 V_DS beh, 2 V_DS ee, 3 V_GS Q1, 4 V_GS Q2, 5 I_D1 beh, 6 I_D1 ee,
%               7 I_pri beh, 8 I_pri ee, 9 V_DS1 beh, 10 V_DS1 ee
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', 'Position', [640 90 690 390]);
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
muxes = {'Mux_VDS', 'Mux_VGS', 'Mux_ID1', 'Mux_Ipri'};
for k = 1:4
    blk(mdl, 'simulink/Signal Routing/Mux', muxes{k}, 'Inputs', '2', 'Position', [540 75*k+20 545 75*k+60]);
    a = sig(mdl, sprintf('%s/%d', cellName, 2*k-1), [muxes{k} '/1']);
    b = sig(mdl, sprintf('%s/%d', cellName, 2*k), [muxes{k} '/2']);
    if k == 2, n = {'Q1', 'Q2'}; else, n = {'Behavioral', 'Simscape'}; end
    set_param(a, 'Name', n{1}); set_param(b, 'Name', n{2});
    sig(mdl, [muxes{k} '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', 'Inputs', '10', 'Position', [540 500 545 640]);
for k = 1:10, sig(mdl, sprintf('%s/%d', cellName, k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', 'VariableName', 'c006', 'SaveFormat', 'Timeseries', ...
    'Position', [600 555 680 585]);
sig(mdl, 'Mux_log/1', 'Log/1');

set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '2e-9', ...
    'RelTol', '1e-6', 'ReturnWorkspaceOutputs', 'on');

titles = {'CH1  V_DS of Q2', 'CH2  V_GS', 'CH3  I_D1', 'CH4  I_pri'};
units  = {'V', 'V', 'A', 'A'};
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
r = evaluate(out.c006, t_fault, cellPath);
plotWaveforms(r, t_fault, get_param(cellPath, 'fault_mode'), fullfile(here, 'Circuit_006_waveforms.png'));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildCellWiring(sys, LIB)
% Gate timing and fault logic. Both models get the same four inputs.
blk(sys, 'simulink/Sources/In1', 'fault_cmd');
blk(sys, 'simulink/Sources/Pulse Generator', 'gate', 'PulseType', 'Time based', 'Amplitude', '1', ...
    'Period', 'T_sw', 'PulseWidth', 'duty_pct');
faults = {'F_D1', 'F_D2', 'F_short'};
for k = 1:3
    blk(sys, 'simulink/Math Operations/Gain', faults{k}, 'Gain', [faults{k} '_en']);
    sig(sys, 'fault_cmd/1', [faults{k} '/1']);
end
blk(sys, 'simulink/Sources/Constant', 'one', 'Value', '1');
ok = {'D1_ok', 'D2_ok'};                              % 1 = healthy, 0 = open
for k = 1:2
    blk(sys, 'simulink/Math Operations/Add', ok{k}, 'Inputs', '+-');
    sig(sys, 'one/1', [ok{k} '/1']);
    sig(sys, [faults{k} '/1'], [ok{k} '/2']);
end
blk(sys, 'simulink/Math Operations/MinMax', 'Q2_on', 'Function', 'max', 'Inputs', '2');
sig(sys, 'gate/1', 'Q2_on/1');  sig(sys, 'F_short/1', 'Q2_on/2');
gates = {'V_GS_Q1_level', 'gate/1'; 'V_GS_Q2_level', 'Q2_on/1'};
for k = 1:2
    blk(sys, 'simulink/Math Operations/Gain', gates{k,1}, 'Gain', '10');
    sig(sys, gates{k,2}, [gates{k,1} '/1']);
end
models = {'Behavioral_Simulink', 'Physical_Simscape'};
inputs = {'gate', 'Q2_on', 'D1_ok', 'D2_ok'};
for k = 1:2
    for j = 1:4, sig(sys, [inputs{j} '/1'], sprintf('%s/%d', models{k}, j)); end
end
names = {'V_DS_beh', 'V_DS_ee', 'V_GS_Q1', 'V_GS_Q2', 'I_D1_beh', 'I_D1_ee', 'I_pri_beh', 'I_pri_ee', ...
         'V_DS1_beh', 'V_DS1_ee'};
from  = {'Behavioral_Simulink/1', 'Physical_Simscape/1', 'V_GS_Q1_level/1', 'V_GS_Q2_level/1', ...
         'Behavioral_Simulink/2', 'Physical_Simscape/2', 'Behavioral_Simulink/3', 'Physical_Simscape/3', ...
         'Behavioral_Simulink/4', 'Physical_Simscape/4'};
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
% Four states: magnetizing current i_m, primary current i_p, node voltages v_a and v_b.
% Node a is the source of Q1, node b is the drain of Q2 (V_DS of Q2 = v_b, of Q1 = V_in - v_a).
%   L_m  di_m/dt = v_a - v_b - v_L
%   L_lk di_p/dt = v_L     v_L = v_a - v_b - 0.02*(2*i_s - I_load), kept between
%                                -R_core*i_s and R_core*(I_load - i_s),  i_s = i_p - i_m
%   Coss dv_a/dt = i_Q1 + i_D2 - i_pri        i_pri = i_p + v_L/R_core
%   Coss dv_b/dt = i_pri - i_Q2 - i_D1
%   Switches: on-resistance plus body diode (0.8 V, 20 mOhm). Diodes never go below 0 A.
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 130]);
in = {'gate_Q1', 'gate_Q2', 'D1_ok', 'D2_ok'};
for k = 1:4, blk(sys, 'simulink/Sources/In1', in{k}); end
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';  LIM = 'simulink/Discontinuities/Saturation';
MM = 'simulink/Math Operations/MinMax';
pass = {'UpperLimit', 'inf', 'LowerLimit', '0', 'ZeroCross', 'off'};
add2 = @(lib, name, varargin) blk(sys, lib, name, varargin{:});
add2(A, 'v_ab', 'Inputs', '+-');                   add2(A, 'Sum_m', 'Inputs', '+-');
add2(G, 'inv_Lm', 'Gain', '1/L_m');                add2(I, 'Int_im');
add2(A, 'i_s', 'Inputs', '+-');                    add2(G, 'two_Rdo', 'Gain', '2*0.02');
add2(K, 'Rdo_I', 'Value', '0.02*I_load');          add2(A, 'v_mid', 'Inputs', '++-');
add2(G, 'minus_Rcore', 'Gain', '-R_core');         add2(K, 'Rcore_I', 'Value', 'R_core*I_load');
add2(A, 'upper', 'Inputs', '++');
add2(MM, 'not_below', 'Function', 'max', 'Inputs', '2');
add2(MM, 'v_L', 'Function', 'min', 'Inputs', '2');
add2(G, 'inv_Llk', 'Gain', '1/L_lk');              add2(I, 'Int_ip');
add2(G, 'inv_Rcore', 'Gain', '1/R_core');          add2(A, 'i_pri', 'Inputs', '++');
add2(K, 'V_in', 'Value', 'V_in');                  add2(A, 'v_DS1', 'Inputs', '+-');
add2(P, 'g1_x_v');  add2(P, 'g2_x_v');
add2(G, 'inv_Ron1', 'Gain', '1/R_on');             add2(G, 'inv_Ron2', 'Gain', '1/R_on');
add2(K, 'V_b', 'Value', '0.8');                    add2(K, 'V_f', 'Value', 'V_f');
add2(A, 'Sum_b1', 'Inputs', '--');                 add2(A, 'Sum_b2', 'Inputs', '--');
add2(G, 'inv_Rb1', 'Gain', '1/0.02');              add2(G, 'inv_Rb2', 'Gain', '1/0.02');
add2(LIM, 'i_b1', pass{:});                        add2(LIM, 'i_b2', pass{:});
add2(A, 'Sum_D1', 'Inputs', '+--');                add2(A, 'Sum_D2', 'Inputs', '--');
add2(G, 'inv_Rd1', 'Gain', '1/R_d');               add2(G, 'inv_Rd2', 'Gain', '1/R_d');
add2(LIM, 'i_d1', pass{:});                        add2(LIM, 'i_d2', pass{:});
add2(P, 'i_D1');                                   add2(P, 'i_D2');
add2(A, 'Sum_a', 'Inputs', '+-+-');                add2(A, 'Sum_bn', 'Inputs', '+-+-');
add2(G, 'inv_Ca', 'Gain', '1/Coss');               add2(G, 'inv_Cb', 'Gain', '1/Coss');
add2(I, 'Int_va', 'InitialCondition', 'V_in');     add2(I, 'Int_vb');
c = {'Int_va','v_ab/1'; 'Int_vb','v_ab/2'; 'v_ab','Sum_m/1'; 'v_L','Sum_m/2'; 'Sum_m','inv_Lm/1'; ...
     'inv_Lm','Int_im/1'; 'Int_ip','i_s/1'; 'Int_im','i_s/2'; 'i_s','two_Rdo/1'; 'i_s','minus_Rcore/1'; ...
     'v_ab','v_mid/1'; 'Rdo_I','v_mid/2'; 'two_Rdo','v_mid/3'; 'minus_Rcore','upper/1'; 'Rcore_I','upper/2'; ...
     'v_mid','not_below/1'; 'minus_Rcore','not_below/2'; 'not_below','v_L/1'; 'upper','v_L/2'; ...
     'v_L','inv_Llk/1'; 'inv_Llk','Int_ip/1'; 'v_L','inv_Rcore/1'; 'Int_ip','i_pri/1'; 'inv_Rcore','i_pri/2'; ...
     'V_in','v_DS1/1'; 'Int_va','v_DS1/2'; ...
     'gate_Q1','g1_x_v/1'; 'v_DS1','g1_x_v/2'; 'g1_x_v','inv_Ron1/1'; ...
     'gate_Q2','g2_x_v/1'; 'Int_vb','g2_x_v/2'; 'g2_x_v','inv_Ron2/1'; ...
     'v_DS1','Sum_b1/1'; 'V_b','Sum_b1/2'; 'Sum_b1','inv_Rb1/1'; 'inv_Rb1','i_b1/1'; ...
     'Int_vb','Sum_b2/1'; 'V_b','Sum_b2/2'; 'Sum_b2','inv_Rb2/1'; 'inv_Rb2','i_b2/1'; ...
     'Int_vb','Sum_D1/1'; 'V_in','Sum_D1/2'; 'V_f','Sum_D1/3'; 'Sum_D1','inv_Rd1/1'; 'inv_Rd1','i_d1/1'; ...
     'Int_va','Sum_D2/1'; 'V_f','Sum_D2/2'; 'Sum_D2','inv_Rd2/1'; 'inv_Rd2','i_d2/1'; ...
     'i_d1','i_D1/1'; 'D1_ok','i_D1/2'; 'i_d2','i_D2/1'; 'D2_ok','i_D2/2'; ...
     'inv_Ron1','Sum_a/1'; 'i_b1','Sum_a/2'; 'i_D2','Sum_a/3'; 'i_pri','Sum_a/4'; ...
     'i_pri','Sum_bn/1'; 'inv_Ron2','Sum_bn/2'; 'i_b2','Sum_bn/3'; 'i_D1','Sum_bn/4'; ...
     'Sum_a','inv_Ca/1'; 'inv_Ca','Int_va/1'; 'Sum_bn','inv_Cb/1'; 'inv_Cb','Int_vb/1'};
for k = 1:size(c, 1), sig(sys, [c{k,1} '/1'], c{k,2}); end
outs = {'V_DS_out', 'Int_vb/1'; 'I_D1_out', 'i_D1/1'; 'I_pri_out', 'i_pri/1'; 'V_DS1_out', 'v_DS1/1'};
for k = 1:4
    blk(sys, 'simulink/Sinks/Out1', outs{k,1});
    sig(sys, outs{k,2}, [outs{k,1} '/1']);
end
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildPhysical(sys, LIB)
% V_in rail on top, 0 V return at the bottom. Between them: Q1, node a, L_lk, L_m, node b, Q2.
% The output side (D_fwd, D_fw, I_load) sits across L_m, seen from the primary.
% D1 leads from node b up to the rail, D2 from the return up to node a.
% Blocks are placed by hand: arrangeSystem broke a branched electrical node in lab 001 (R2026b).
add_block('built-in/Subsystem', sys);
at = @(x, y, w, h) [x y x+w y+h];
in = {'gate_Q1', at(60,113,30,14); 'gate_Q2', at(380,473,30,14); 'D1_ok', at(880,193,30,14); 'D2_ok', at(150,403,30,14)};
for k = 1:4, blk(sys, 'simulink/Sources/In1', in{k,1}, 'Position', in{k,2}); end
FET = {'Rds', 'R_on', 'Goff', '1e-9', 'diode_Vf', '0.8', 'diode_Ron', '0.02', 'diode_Goff', '1e-9'};
OUT = {'Vf', '1', 'Ron', '0.02', 'Goff', '1e-9'};
RST = {'Vf', 'V_f', 'Ron', 'R_d', 'Goff', '1e-9', 'Orientation', 'up'};
SW  = {'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5', 'Orientation', 'up'};
blk(sys, LIB.V, 'V_in', 'dc_voltage', 'V_in', 'Orientation', 'down', 'Position', at(60,300,40,40));
blk(sys, LIB.Q, 'Q1', FET{:}, 'Position', at(280,95,40,50));
blk(sys, LIB.C, 'C_oss1', 'c', 'Coss', 'Orientation', 'down', 'Position', at(380,100,20,40));
blk(sys, LIB.VS, 'VS_DS1', 'Position', at(650,80,40,50));
blk(sys, LIB.IS, 'I_pri_sense', 'Position', at(430,200,40,40));
blk(sys, LIB.L, 'L_lk', 'l', 'L_lk', 'Position', at(530,210,40,20));
blk(sys, LIB.R, 'R_core', 'R', 'R_core', 'Position', at(530,160,40,20));
blk(sys, LIB.L, 'L_m', 'l', 'L_m', 'Orientation', 'down', 'Position', at(640,290,20,40));
blk(sys, LIB.D, 'D_fwd', OUT{:}, 'Position', at(710,210,30,20));
blk(sys, LIB.D, 'D_fw', OUT{:}, 'Orientation', 'up', 'Position', at(780,295,20,30));
blk(sys, LIB.I, 'I_load', 'dc_current', 'I_load', 'Orientation', 'up', 'Position', at(860,290,40,40));
blk(sys, LIB.Q, 'Q2', FET{:}, 'Position', at(560,455,40,50));
blk(sys, LIB.C, 'C_oss2', 'c', 'Coss', 'Orientation', 'down', 'Position', at(660,460,20,40));
blk(sys, LIB.VS, 'VS_DS', 'Position', at(760,455,40,50));
blk(sys, LIB.D, 'D1', RST{:}, 'Position', at(1010,110,20,30));
blk(sys, LIB.SW, 'F_D1_switch', SW{:}, 'Position', at(1000,190,40,40));
blk(sys, LIB.IS, 'I_D1_sense', 'Orientation', 'up', 'Position', at(1000,300,40,40));
blk(sys, LIB.D, 'D2', RST{:}, 'Position', at(370,285,20,30));
blk(sys, LIB.SW, 'F_D2_switch', SW{:}, 'Position', at(360,400,40,40));
blk(sys, LIB.PORT, '+', 'Side', 'Right', 'Position', at(1300,43,30,14));
blk(sys, LIB.PORT, '-', 'Side', 'Right', 'Position', at(1300,583,30,14));

% control signals: 10 V on a gate; a switch is closed when its input is above 0.5
g = {'V_gate_Q1', 'gate_Q1', 'S2PS_Q1', at(130,105,40,30), at(210,110,20,20); ...
     'V_gate_Q2', 'gate_Q2', 'S2PS_Q2', at(430,465,40,30), at(500,470,20,20)};
for k = 1:2
    blk(sys, 'simulink/Math Operations/Gain', g{k,1}, 'Gain', '10', 'Position', g{k,4});
    blk(sys, LIB.S2P, g{k,3}, 'Position', g{k,5});
    sig(sys, [g{k,2} '/1'], [g{k,1} '/1']);  sig(sys, [g{k,1} '/1'], [g{k,3} '/1']);
end
blk(sys, LIB.S2P, 'S2PS_D1', 'Position', at(940,190,20,20));  sig(sys, 'D1_ok/1', 'S2PS_D1/1');
blk(sys, LIB.S2P, 'S2PS_D2', 'Position', at(220,400,20,20));  sig(sys, 'D2_ok/1', 'S2PS_D2/1');

% electrical wiring: block, port, block, port  (L1 = LConn(1), R2 = RConn(2))
w = {'V_in','L1','Q1','R1';              'Q1','R1','C_oss1','L1'; ...          % V_in rail
     'C_oss1','L1','VS_DS1','L1';        'VS_DS1','L1','D1','R1'; ...
     'VS_DS1','L1','+','P'; ...
     'Q1','R2','C_oss1','R1';            'C_oss1','R1','VS_DS1','R2'; ...      % node a
     'Q1','R2','I_pri_sense','L1';       'D2','R1','I_pri_sense','L1'; ...
     'I_pri_sense','R2','L_lk','L1';     'L_lk','L1','R_core','L1'; ...        % transformer
     'L_lk','R1','R_core','R1';          'L_lk','R1','L_m','L1'; ...
     'L_m','L1','D_fwd','L1';            'D_fwd','R1','I_load','R1'; ...       % output side
     'I_load','R1','D_fw','R1';          'L_m','R1','D_fw','L1'; ...
     'D_fw','L1','I_load','L1'; ...
     'L_m','R1','Q2','R1';               'Q2','R1','C_oss2','L1'; ...          % node b
     'Q2','R1','VS_DS','L1';             'Q2','R1','I_D1_sense','L1'; ...
     'I_D1_sense','R2','F_D1_switch','L2';  'F_D1_switch','R1','D1','L1'; ...
     'V_in','R1','Q2','R2';              'Q2','R2','C_oss2','R1'; ...          % 0 V return
     'Q2','R2','VS_DS','R2';             'C_oss2','R1','F_D2_switch','L2'; ...
     'F_D2_switch','R1','D2','L1';       'C_oss2','R1','-','P'; ...
     'S2PS_Q1','R1','Q1','L1';           'S2PS_Q2','R1','Q2','L1'; ...
     'S2PS_D1','R1','F_D1_switch','L1';  'S2PS_D2','R1','F_D2_switch','L1'};
for k = 1:size(w, 1), wire(sys, w{k,1}, w{k,2}, w{k,3}, w{k,4}); end

% measurements: physical signal -> Simulink
m = {'V_DS', 'VS_DS', 'V', at(1200,530,30,20); 'I_D1', 'I_D1_sense', 'A', at(1200,400,30,20); ...
     'I_pri', 'I_pri_sense', 'A', at(1200,0,30,20); 'V_DS1', 'VS_DS1', 'V', at(1200,95,30,20)};
for k = 1:4
    conv = ['PS2S_' m{k,1}];  y = m{k,4};
    blk(sys, LIB.P2S, conv, 'Unit', m{k,3}, 'Position', y);
    wire(sys, m{k,2}, 'R1', conv, 'P');
    blk(sys, 'simulink/Sinks/Out1', [m{k,1} '_out'], 'Position', at(1300, y(2) + 3, 30, 14));
    sig(sys, [conv '/1'], [m{k,1} '_out/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Two-switch forward clamp cell (lab 006)';
m.Description = ['Primary side of a two-switch forward converter with two reset diodes. The output is ' ...
    'seen from the primary. Terminal + is the V_in rail, terminal - is the 0 V return. ' ...
    'fault_cmd = 1 applies the chosen fault.'];
groups = {'gStage', 'Power stage'; 'gClamp', 'Reset diodes'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_in',       'DC input voltage V_in [V]',                    '380',  'gStage'
  'f_sw_kHz',   'Switching frequency f_sw [kHz]',               '100',  'gStage'
  'duty_pct',   'Duty cycle D [%]',                             '42',   'gStage'
  'L_m_uH',     'Magnetizing inductance L_m [uH]',              '420',  'gStage'
  'L_lk_uH',    'Leakage inductance L_lk [uH]',                 '4',    'gStage'
  'R_core',     'Core loss resistance R_core [Ohm]',            '2000', 'gStage'
  'I_load',     'Load current seen from the primary I_load [A]', '1.6', 'gStage'
  'C_oss_pF',   'Output capacitance of each switch C_oss [pF]', '250',  'gStage'
  'R_on',       'On-resistance of each switch R_on [Ohm]',      '0.2',  'gStage'
  'V_f',        'Forward voltage of D1 and D2 V_f [V]',         '0.9',  'gClamp'
  'R_d_mOhm',   'On-resistance of D1 and D2 R_d [mOhm]',        '20',   'gClamp'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'D1 open', 'D2 open', 'Q2 stuck on'}, ...
    'Value', 'D1 open', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'T_sw = 1e-3/f_sw_kHz;', ...
  'L_m = L_m_uH*1e-6;  L_lk = L_lk_uH*1e-6;', ...
  'Coss = C_oss_pF*1e-12;  R_d = R_d_mOhm*1e-3;', ...
  'F_D1_en = double(fault_mode == 2);  F_D2_en = double(fault_mode == 3);  F_short_en = double(fault_mode == 4);', ...
  'assert(duty_pct > 0 && duty_pct < 100, ''The duty cycle must be between 0 and 100 %.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, cellPath)
% Hand values from the mask values, next to what each model produced in the last healthy cycle.
p = @(name) str2double(get_param(cellPath, name));
Vin = p('V_in');  T = 1e-3/p('f_sw_kHz');  D = p('duty_pct')/100;  Vf = p('V_f');
Lm = p('L_m_uH')*1e-6;  Llk = p('L_lk_uH')*1e-6;  Co = p('C_oss_pF')*1e-12;
Vrst = Vin + 2*Vf;                                 % reset voltage across the transformer
I0   = Vrst*sqrt((Co/2)/Lm);                       % the core ends the cycle slightly negative
Im   = Vin*D*T/(Lm + Llk) - I0;                    % magnetizing current when the switches open

t = ts.Time;  d = squeeze(ts.Data);  if size(d,1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu,:);
r.t = t;  r.V_DS = d(:,1:2);  r.V_GS = d(:,3:4);  r.I_D1 = d(:,5:6);  r.I_pri = d(:,7:8);  r.V_DS1 = d(:,9:10);
t0  = floor(t_fault/T + 1e-9)*T;                   % the fault comes after this turn-on
ok  = t >= t0 - T & t < t0;  bad = t >= t_fault;
ton = t0 - T + D*T;                                % the switches open in the last healthy cycle
at  = @(x, tx) x(find(t < tx - 1e-12, 1, 'last'));
meas = zeros(6, 2);
for k = 1:2                                        % 1 = behavioral, 2 = Simscape
    v = r.V_DS(:,k);  i = r.I_D1(:,k);
    te = t(find(ok & i > 0.01, 1, 'last'));  if isempty(te), te = NaN; end
    meas(:,k) = [max(v(ok)); at(r.I_pri(:,k), ton); (te - ton)*1e6; at(v, t0); ...
                 Vin*trapz(t(ok), i(ok))/T; max(v(bad))];
end
names = {'peak V_DS, healthy [V]'; 'I_pri when the switches open [A]'; 'reset time [us]'; ...
         'V_DS just before turn-on [V]'; 'power sent back to V_in [W]'; 'peak V_DS of Q2 after fault [V]'};
hand = [Vin + Vf + p('R_d_mOhm')*1e-3*(Im + p('I_load')); Im + p('I_load'); Lm*Im/Vrst*1e6; Vin/2; ...
        0.5*Lm*Im^2/T; NaN];
if strcmp(get_param(cellPath, 'fault_mode'), 'D1 open'), hand(6) = Im*sqrt((Lm + Llk)/Co); end
r.table = table(names, hand, meas(:,1), meas(:,2), 'VariableNames', {'quantity', 'hand', 'behavioral', 'Simscape'});
r.rms_diff_pct = 100*sqrt(trapz(t, diff(r.V_DS, 1, 2).^2)/t(end))/Vin;

fprintf('\nLab 006 two-switch forward clamp: hand values against the two models\n');
fprintf('%-34s %9s %12s %9s\n', 'quantity', 'hand', 'behavioral', 'Simscape');
for k = 1:numel(names), fprintf('%-34s %9.2f %12.2f %9.2f\n', names{k}, hand(k), meas(k,1), meas(k,2)); end
fprintf('V_DS rms difference between the models: %.3f %% of V_in\n', r.rms_diff_pct);
if r.rms_diff_pct > 1
    warning('Circuit006:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.V_DS, r.V_GS, r.I_D1, r.I_pri};
label = {'CH1 V_{DS} Q2 (V)', 'CH2 V_{GS} (V)', 'CH3 I_{D1} (A)', 'CH4 I_{pri} (A)'};
tg = (10.0005e-6:2e-9:r.t(end)).';                 % even grid for all channels
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, tg*1e6, interp1(r.t, data{k}, tg), 'LineWidth', 1.1);
    h(2).LineStyle = '--';
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [10 r.t(end)*1e6]);  xline(ax, t_fault*1e6, ':', 'fault');
    if k == 2, ylim(ax, [-1 12]);  legend(ax, h, {'Q1', 'Q2'}, 'Location', 'southeast'); end
    if k == 4, legend(ax, h, {'Behavioral', 'Simscape'}, 'Location', 'southeast'); end
end
xlabel(tl, 'Time (\mus)');
title(tl, sprintf('Lab 006 two-switch forward: healthy to %g \\mus, then %s', t_fault*1e6, fault_name), 'Interpreter', 'tex');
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
