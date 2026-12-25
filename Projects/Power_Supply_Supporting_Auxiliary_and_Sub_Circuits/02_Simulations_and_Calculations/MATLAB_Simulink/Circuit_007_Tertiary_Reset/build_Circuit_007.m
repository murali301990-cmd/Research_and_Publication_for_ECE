function r = build_Circuit_007()
%BUILD_CIRCUIT_007  Lab 007: tertiary reset winding of a single-switch forward converter.
%   Creates Circuit_007_Tertiary_Reset.slx next to this file, runs it, prints the
%   hand values next to the two models, saves Circuit_007_waveforms.png and opens
%   a 4-channel Scope.
%
%   The masked block Tertiary_Reset_Cell holds two models of the same circuit:
%     Behavioral_Simulink : three state equations built from Integrator blocks
%     Physical_Simscape   : Simscape Electrical (ee_lib) components
%   The Scope overlays them, so a wiring mistake shows up as two different traces.
%   To learn how to build it step by step, start with Circuit_007_HandsOn.m.
%
%   Needs Simulink, Simscape and Simscape Electrical (written for R2026a or
%   later, tested in R2026b). No powerlib blocks. Re-running overwrites the .slx.

mdl     = 'Circuit_007_Tertiary_Reset';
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
LIB.T    = 'ee_lib/Passive/Transformers/Mutual Inductor';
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

cellName = 'Tertiary_Reset_Cell';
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

% cell outputs: 1 V_DS beh, 2 V_DS ee, 3 V_GS, 4 I_rst beh, 5 I_rst ee, 6 I_mag beh, 7 I_mag ee
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', 'Position', [640 90 690 390]);
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
muxes = {'Mux_VDS', 1, [1 2]; 'Mux_Irst', 3, [4 5]; 'Mux_Imag', 4, [6 7]};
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
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', 'VariableName', 'c007', 'SaveFormat', 'Timeseries', ...
    'Position', [600 525 680 555]);
sig(mdl, 'Mux_log/1', 'Log/1');

set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '2e-9', ...
    'RelTol', '1e-6', 'ReturnWorkspaceOutputs', 'on');

titles = {'CH1  V_DS', 'CH2  V_GS', 'CH3  I_reset', 'CH4  I_mag'};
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
r = evaluate(out.c007, t_fault, cellPath);
plotWaveforms(r, t_fault, get_param(cellPath, 'fault_mode'), fullfile(here, 'Circuit_007_waveforms.png'));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildCellWiring(sys, LIB)
% Gate timing and fault logic. Both models get the same two inputs.
blk(sys, 'simulink/Sources/In1', 'fault_cmd');
blk(sys, 'simulink/Sources/Pulse Generator', 'gate', 'PulseType', 'Time based', 'Amplitude', '1', ...
    'Period', 'T_sw', 'PulseWidth', 'duty_pct');
faults = {'F_open', 'F_short'};
for k = 1:2
    blk(sys, 'simulink/Math Operations/Gain', faults{k}, 'Gain', [faults{k} '_en']);
    sig(sys, 'fault_cmd/1', [faults{k} '/1']);
end
blk(sys, 'simulink/Sources/Constant', 'one', 'Value', '1');
blk(sys, 'simulink/Math Operations/Add', 'D_ok', 'Inputs', '+-');         % 1 = healthy, 0 = open
sig(sys, 'one/1', 'D_ok/1');  sig(sys, 'F_open/1', 'D_ok/2');
blk(sys, 'simulink/Math Operations/MinMax', 'Q1_on', 'Function', 'max', 'Inputs', '2');
sig(sys, 'gate/1', 'Q1_on/1');  sig(sys, 'F_short/1', 'Q1_on/2');
blk(sys, 'simulink/Math Operations/Gain', 'V_GS_level', 'Gain', '10');
sig(sys, 'Q1_on/1', 'V_GS_level/1');
models = {'Behavioral_Simulink', 'Physical_Simscape'};
for k = 1:2
    sig(sys, 'Q1_on/1', [models{k} '/1']);  sig(sys, 'D_ok/1', [models{k} '/2']);
end
names = {'V_DS_beh', 'V_DS_ee', 'V_GS', 'I_rst_beh', 'I_rst_ee', 'I_mag_beh', 'I_mag_ee'};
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
% Three states: magnetizing current i_m, reset current i_r, drain voltage v.  v1 = V_in - v
%   L_m    di_m/dt = v1
%   L_r_lk di_r/dt = -(k/n)*v1 - V_in - V_f - (R_w + R_d)*i_r      i_r never below 0 (the diode)
%   Coss   dv/dt   = i_m - (k/n)*i_r + i_s - i_Q1 + i_b            L_r_lk = (1 - k^2)*L_r
%   i_s = (v1/R_do + I_load)/2, kept between 0 and I_load          share of the load in D_fwd
%   i_b = body diode of Q1 (0.8 V, 20 mOhm)
% With an open diode, i_r is pulled to zero within a few nanoseconds.
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 110]);
in = {'gate_Q1', 'D_ok'};
for k = 1:2, blk(sys, 'simulink/Sources/In1', in{k}); end
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
K = 'simulink/Sources/Constant';  LIM = 'simulink/Discontinuities/Saturation';
add = @(lib, name, varargin) blk(sys, lib, name, varargin{:});
add(K, 'V_in', 'Value', 'V_in');                   add(A, 'v_1', 'Inputs', '+-');
add(G, 'inv_Lm', 'Gain', '1/L_m');                 add(I, 'Int_im');
add(G, 'half_G', 'Gain', '1/(2*0.02)');            add(K, 'half_load', 'Value', 'I_load/2');
add(A, 'Sum_s', 'Inputs', '++');
add(LIM, 'i_s', 'UpperLimit', 'I_load', 'LowerLimit', '0', 'ZeroCross', 'off');
add(G, 'k_v1', 'Gain', 'k/n');                     add(K, 'V_diode', 'Value', 'V_in + V_f');
add(A, 'Sum_r', 'Inputs', '---');                  add(G, 'R_drop', 'Gain', 'R_w + R_d');
add(G, 'inv_Llk', 'Gain', '1/((1 - k^2)*L_r)');    add(G, 'decay', 'Gain', '-1/2e-9');
add('simulink/Signal Routing/Switch', 'open_or_ok', 'Criteria', 'u2 > Threshold', 'Threshold', '0.5');
add(I, 'Int_ir', 'LimitOutput', 'on', 'UpperSaturationLimit', 'inf', 'LowerSaturationLimit', '0');
add(G, 'k_ir', 'Gain', 'k/n');
add(P, 'g_x_v');                                   add(G, 'inv_Ron', 'Gain', '1/R_on');
add(K, 'V_b', 'Value', '0.8');                     add(A, 'Sum_b', 'Inputs', '--');
add(G, 'inv_Rb', 'Gain', '1/0.02');
add(LIM, 'i_b', 'UpperLimit', 'inf', 'LowerLimit', '0', 'ZeroCross', 'off');
add(A, 'Sum_C', 'Inputs', '++-+-');                add(G, 'inv_C', 'Gain', '1/Coss');
add(I, 'Int_v');
c = {'V_in','v_1/1'; 'Int_v','v_1/2'; 'v_1','inv_Lm/1'; 'inv_Lm','Int_im/1'; ...
     'v_1','half_G/1'; 'half_G','Sum_s/1'; 'half_load','Sum_s/2'; 'Sum_s','i_s/1'; ...
     'v_1','k_v1/1'; 'k_v1','Sum_r/1'; 'V_diode','Sum_r/2'; 'R_drop','Sum_r/3'; 'Int_ir','R_drop/1'; ...
     'Sum_r','inv_Llk/1'; 'inv_Llk','open_or_ok/1'; 'D_ok','open_or_ok/2'; 'Int_ir','decay/1'; ...
     'decay','open_or_ok/3'; 'open_or_ok','Int_ir/1'; 'Int_ir','k_ir/1'; ...
     'gate_Q1','g_x_v/1'; 'Int_v','g_x_v/2'; 'g_x_v','inv_Ron/1'; ...
     'Int_v','Sum_b/1'; 'V_b','Sum_b/2'; 'Sum_b','inv_Rb/1'; 'inv_Rb','i_b/1'; ...
     'Int_im','Sum_C/1'; 'i_s','Sum_C/2'; 'k_ir','Sum_C/3'; 'i_b','Sum_C/4'; 'inv_Ron','Sum_C/5'; ...
     'Sum_C','inv_C/1'; 'inv_C','Int_v/1'};
for j = 1:size(c, 1), sig(sys, [c{j,1} '/1'], c{j,2}); end
outs = {'V_DS_out', 'Int_v/1'; 'I_rst_out', 'Int_ir/1'; 'I_mag_out', 'Int_im/1'};
for j = 1:3
    blk(sys, 'simulink/Sinks/Out1', outs{j,1});
    sig(sys, outs{j,2}, [outs{j,1} '/1']);
end
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildPhysical(sys, LIB)
% V_in rail on top, 0 V return at the bottom. The primary of T1 leads from the rail to the drain.
% The output side (D_fwd, D_fw, I_load) sits across the primary, seen from the primary.
% The reset winding leads from the return (dot end) through D_reset up to the rail.
% Blocks are placed by hand: arrangeSystem broke a branched electrical node in lab 001 (R2026b).
add_block('built-in/Subsystem', sys);
at = @(x, y, w, h) [x y x+w y+h];
blk(sys, 'simulink/Sources/In1', 'gate_Q1', 'Position', at(170,448,30,14));
blk(sys, 'simulink/Sources/In1', 'D_ok', 'Position', at(640,118,30,14));
OUT = {'Vf', '1', 'Ron', '0.02', 'Goff', '1e-9'};
blk(sys, LIB.V, 'V_in', 'dc_voltage', 'V_in', 'Orientation', 'down', 'Position', at(60,200,40,40));
blk(sys, LIB.D, 'D_fwd', OUT{:}, 'Orientation', 'down', 'Position', at(230,90,20,30));
blk(sys, LIB.D, 'D_fw', OUT{:}, 'Orientation', 'up', 'Position', at(230,205,20,30));
blk(sys, LIB.I, 'I_load', 'dc_current', 'I_load', 'Orientation', 'up', 'Position', at(330,200,40,40));
blk(sys, LIB.IS, 'I_1_sense', 'Position', at(450,45,40,40));
blk(sys, LIB.T, 'T1', 'L1', 'L_m', 'L2', 'L_r', 'k', 'k', 'r', '[0.001, R_w]', 'Position', at(560,180,60,80));
blk(sys, LIB.Q, 'Q1', 'Rds', 'R_on', 'Goff', '1e-9', 'diode_Vf', '0.8', 'diode_Ron', '0.02', ...
    'diode_Goff', '1e-9', 'Position', at(420,430,40,50));
blk(sys, LIB.C, 'C_oss', 'c', 'Coss', 'Orientation', 'down', 'Position', at(530,435,20,40));
blk(sys, LIB.VS, 'VS_DS', 'Position', at(700,430,40,50));
blk(sys, LIB.IS, 'I_rst_sense', 'Orientation', 'up', 'Position', at(800,330,40,40));
blk(sys, LIB.SW, 'F_D_switch', 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5', ...
    'Orientation', 'up', 'Position', at(800,155,40,40));
blk(sys, LIB.D, 'D_reset', 'Vf', 'V_f', 'Ron', 'R_d', 'Goff', '1e-9', 'Orientation', 'up', ...
    'Position', at(810,75,20,30));
blk(sys, LIB.PORT, '+', 'Side', 'Right', 'Position', at(1240,33,30,14));
blk(sys, LIB.PORT, '-', 'Side', 'Right', 'Position', at(1240,583,30,14));

% control signals: 10 V on the gate; the switch is closed when its input is above 0.5
blk(sys, 'simulink/Math Operations/Gain', 'V_gate', 'Gain', '10', 'Position', at(230,440,40,30));
blk(sys, LIB.S2P, 'S2PS_Q1', 'Position', at(310,445,20,20));
sig(sys, 'gate_Q1/1', 'V_gate/1');  sig(sys, 'V_gate/1', 'S2PS_Q1/1');
blk(sys, LIB.S2P, 'S2PS_D', 'Position', at(720,115,20,20));  sig(sys, 'D_ok/1', 'S2PS_D/1');

% electrical wiring: block, port, block, port  (L1 = LConn(1), R2 = RConn(2))
w = {'V_in','L1','D_fwd','L1';           'D_fwd','L1','I_1_sense','L1'; ...    % V_in rail
     'I_1_sense','L1','D_reset','R1';    'D_reset','R1','+','P'; ...
     'I_1_sense','R2','T1','L1'; ...                                           % primary, dot end
     'D_fwd','R1','D_fw','R1';           'D_fwd','R1','I_load','R1'; ...       % output side
     'D_fw','L1','I_load','L1';          'I_load','L1','T1','L2'; ...
     'T1','L2','Q1','R1';                'Q1','R1','C_oss','L1'; ...           % drain
     'C_oss','L1','VS_DS','L1'; ...
     'V_in','R1','Q1','R2';              'Q1','R2','C_oss','R1'; ...           % 0 V return
     'C_oss','R1','VS_DS','R2';          'C_oss','R1','T1','R1'; ...           % reset winding, dot end
     'C_oss','R1','-','P'; ...
     'T1','R2','I_rst_sense','L1';       'I_rst_sense','R2','F_D_switch','L2'; ...
     'F_D_switch','R1','D_reset','L1'; ...
     'S2PS_Q1','R1','Q1','L1';           'S2PS_D','R1','F_D_switch','L1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end

% measurements: physical signal -> Simulink. Magnetizing current = I_1 + I_rst/n
m = {'V_DS', 'VS_DS', 'V', 530; 'I_1', 'I_1_sense', 'A', 0; 'I_rst', 'I_rst_sense', 'A', 295};
for j = 1:3
    blk(sys, LIB.P2S, ['PS2S_' m{j,1}], 'Unit', m{j,3}, 'Position', at(960,m{j,4},30,20));
    wire(sys, m{j,2}, 'R1', ['PS2S_' m{j,1}], 'P');
end
blk(sys, 'simulink/Math Operations/Gain', 'by_n', 'Gain', '1/n', 'Position', at(1040,105,40,30));
blk(sys, 'simulink/Math Operations/Add', 'I_mag', 'Inputs', '++', 'Position', at(1120,80,20,50));
o = {'V_DS_out', 'PS2S_V_DS/1', 533; 'I_rst_out', 'PS2S_I_rst/1', 298; 'I_mag_out', 'I_mag/1', 98};
for j = 1:3, blk(sys, 'simulink/Sinks/Out1', o{j,1}, 'Position', at(1240,o{j,3},30,14)); end
sig(sys, 'PS2S_I_1/1', 'I_mag/1');  sig(sys, 'PS2S_I_rst/1', 'by_n/1');  sig(sys, 'by_n/1', 'I_mag/2');
for j = 1:3, sig(sys, o{j,2}, [o{j,1} '/1']); end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Tertiary reset winding cell (lab 007)';
m.Description = ['Primary side of a single-switch forward converter with a reset winding. The output is ' ...
    'seen from the primary. Terminal + is the V_in rail, terminal - is the 0 V return. ' ...
    'fault_cmd = 1 applies the chosen fault.'];
groups = {'gStage', 'Power stage'; 'gReset', 'Transformer and reset diode'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_in',       'DC input voltage V_in [V]',                      '320',  'gStage'
  'f_sw_kHz',   'Switching frequency f_sw [kHz]',                 '100',  'gStage'
  'duty_pct',   'Duty cycle D [%]',                               '40',   'gStage'
  'I_load',     'Load current seen from the primary I_load [A]',  '1.5',  'gStage'
  'C_oss_pF',   'Capacitance at the drain C_oss [pF]',            '250',  'gStage'
  'R_on',       'On-resistance of Q1 R_on [Ohm]',                 '0.3',  'gStage'
  'n',          'Turns ratio n = N_p/N_r',                        '1',    'gReset'
  'L_m_uH',     'Magnetizing inductance L_m [uH]',                '710',  'gReset'
  'L_lk_uH',    'Leakage between primary and reset winding L_lk [uH]', '1', 'gReset'
  'R_w',        'Resistance of the reset winding R_w [Ohm]',      '2',    'gReset'
  'V_f',        'Forward voltage of D_reset V_f [V]',             '0.9',  'gReset'
  'R_d_mOhm',   'On-resistance of D_reset R_d [mOhm]',            '20',   'gReset'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'D_reset open', 'Q1 stuck on'}, ...
    'Value', 'D_reset open', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'T_sw = 1e-3/f_sw_kHz;', ...
  'L_m = L_m_uH*1e-6;  L_r = L_m/n^2;', ...
  'k = sqrt(1 - L_lk_uH/L_m_uH);', ...
  'Coss = C_oss_pF*1e-12;  R_d = R_d_mOhm*1e-3;', ...
  'F_open_en = double(fault_mode == 2);  F_short_en = double(fault_mode == 3);', ...
  'assert(L_lk_uH > 0 && L_lk_uH < L_m_uH, ''L_lk must be above 0 and below L_m.'');', ...
  'assert(duty_pct > 0 && duty_pct < 100, ''The duty cycle must be between 0 and 100 %.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, cellPath)
% Hand values from the mask values, next to what each model produced in the last healthy cycle.
p = @(name) str2double(get_param(cellPath, name));
Vin = p('V_in');  T = 1e-3/p('f_sw_kHz');  D = p('duty_pct')/100;  n = p('n');
Lm = p('L_m_uH')*1e-6;  Llk = p('L_lk_uH')*1e-6;  Co = p('C_oss_pF')*1e-12;
Vrst = n*(Vin + p('V_f'));                         % reset voltage across the primary
I0   = Vrst*sqrt(Co/Lm);                           % the core ends the cycle slightly negative
Im   = Vin*D*T/Lm - I0;                            % magnetizing current when Q1 opens

t = ts.Time;  d = squeeze(ts.Data);  if size(d,1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu,:);
r.t = t;  r.V_DS = d(:,1:2);  r.V_GS = d(:,3);  r.I_rst = d(:,4:5);  r.I_mag = d(:,6:7);
t0  = floor(t_fault/T + 1e-9)*T;                   % the fault comes after this turn-on
ok  = t >= t0 - T & t < t0;  bad = t >= t_fault;
ton = t0 - T + D*T;                                % Q1 opens in the last healthy cycle
at  = @(x, tx) x(find(t < tx - 1e-12, 1, 'last'));
meas = zeros(6, 2);
for k = 1:2                                        % 1 = behavioral, 2 = Simscape
    v = r.V_DS(:,k);  i = r.I_rst(:,k);
    te = t(find(ok & i > 0.01, 1, 'last'));  if isempty(te), te = NaN; end
    meas(:,k) = [at(r.I_mag(:,k), ton); max(v(ok)); (te - ton)*1e6; at(v, t0); ...
                 Vin*trapz(t(ok), i(ok))/T; max(v(bad))];
end
names = {'I_mag when Q1 opens [A]'; 'first peak of V_DS [V]'; 'reset time [us]'; ...
         'V_DS just before turn-on [V]'; 'power sent back to V_in [W]'; 'peak V_DS after the fault [V]'};
hand = [Im; Vin + Vrst + Im*sqrt(Llk/Co); Lm*Im/Vrst*1e6; Vin; 0.5*Lm*Im^2/T; NaN];
if strcmp(get_param(cellPath, 'fault_mode'), 'D_reset open'), hand(6) = Vin + Im*sqrt(Lm/Co); end
r.table = table(names, hand, meas(:,1), meas(:,2), 'VariableNames', {'quantity', 'hand', 'behavioral', 'Simscape'});
r.rms_diff_pct = 100*sqrt(trapz(t, diff(r.V_DS, 1, 2).^2)/t(end))/Vin;

fprintf('\nLab 007 tertiary reset winding: hand values against the two models\n');
fprintf('%-32s %9s %12s %9s\n', 'quantity', 'hand', 'behavioral', 'Simscape');
for k = 1:numel(names), fprintf('%-32s %9.2f %12.2f %9.2f\n', names{k}, hand(k), meas(k,1), meas(k,2)); end
fprintf('V_DS rms difference between the models: %.3f %% of V_in\n', r.rms_diff_pct);
if r.rms_diff_pct > 1
    warning('Circuit007:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.V_DS, r.V_GS, r.I_rst, r.I_mag};
label = {'CH1 V_{DS} (V)', 'CH2 V_{GS} (V)', 'CH3 I_{reset} (A)', 'CH4 I_{mag} (A)'};
tg = (10.0005e-6:2e-9:r.t(end)).';                 % even grid for all channels
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, tg*1e6, interp1(r.t, data{k}, tg), 'LineWidth', 1.1);
    if numel(h) == 2, h(2).LineStyle = '--'; end
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [10 r.t(end)*1e6]);  xline(ax, t_fault*1e6, ':', 'fault');
    if k == 2, ylim(ax, [-1 12]); end
    if k == 1, legend(ax, h, {'Behavioral', 'Simscape'}, 'Location', 'northwest'); end
end
xlabel(tl, 'Time (\mus)');
title(tl, sprintf('Lab 007 tertiary reset winding: healthy to %g \\mus, then %s', t_fault*1e6, ...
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
