function r = build_Circuit_002()
%BUILD_CIRCUIT_002  Lab 002: RCD clamp on a flyback switch.
%   Creates Circuit_002_RCD_Clamp.slx next to this file, runs it, prints the
%   hand values next to the two models, saves Circuit_002_waveforms.png and
%   opens a 4-channel Scope.
%
%   The masked block RCD_Clamp_Cell holds two models of the same circuit:
%     Behavioral_Simulink : four state equations built from Integrator blocks
%     Physical_Simscape   : Simscape Electrical (ee_lib) components
%   The Scope overlays them, so a wiring mistake shows up as two different traces.
%   To learn how to build it step by step, start with Circuit_002_HandsOn.m.
%
%   Needs Simulink, Simscape and Simscape Electrical (written for R2026a or
%   later, tested in R2026b). No powerlib blocks. Re-running overwrites the .slx.

mdl     = 'Circuit_002_RCD_Clamp';
here    = fileparts(mfilename('fullpath'));
t_fault = 300e-6;    % fault_cmd steps 0 -> 1 here; by then the clamp voltage has settled
t_stop  = 320e-6;    % two more cycles at 100 kHz, with the fault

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

cellPath = [mdl '/RCD_Clamp_Cell'];
add_block('built-in/Subsystem', cellPath, 'Position', [220 80 380 380]);
buildBehavioral([cellPath '/Behavioral_Simulink']);
buildPhysical([cellPath '/Physical_Simscape'], LIB);
buildCellWiring(cellPath, LIB);
createMask(cellPath);

%% top level: fault step, ground, solver configuration, scope
blk(mdl, 'simulink/Sources/Step', 'Fault_Step', 'Time', num2str(t_fault), 'Before', '0', 'After', '1', ...
    'Position', [80 215 120 245]);
sig(mdl, 'Fault_Step/1', 'RCD_Clamp_Cell/1');
blk(mdl, LIB.GND, 'Electrical_Reference', 'Position', [420 420 450 450]);
blk(mdl, LIB.SC,  'Solver_Configuration', 'Position', [300 420 360 450]);
wire(mdl, 'RCD_Clamp_Cell', 'R2', 'Electrical_Reference', 'P');
wire(mdl, 'RCD_Clamp_Cell', 'R2', 'Solver_Configuration', 'P');

% cell outputs: 1 V_DS beh, 2 V_DS ee, 3 V_GS, 4 I beh, 5 I ee, 6 V_c beh, 7 V_c ee
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', 'Position', [620 90 670 370]);
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
pairs = {'Mux_VDS', [1 2], 1; 'Mux_Iclamp', [4 5], 3; 'Mux_Vc', [6 7], 4};
for k = 1:size(pairs, 1)
    blk(mdl, 'simulink/Signal Routing/Mux', pairs{k,1}, 'Inputs', '2', 'Position', [520 60+80*k 525 100+80*k]);
    a = sig(mdl, sprintf('RCD_Clamp_Cell/%d', pairs{k,2}(1)), [pairs{k,1} '/1']);
    b = sig(mdl, sprintf('RCD_Clamp_Cell/%d', pairs{k,2}(2)), [pairs{k,1} '/2']);
    set_param(a, 'Name', 'Behavioral'); set_param(b, 'Name', 'Simscape');
    sig(mdl, [pairs{k,1} '/1'], sprintf('Scope_4CH/%d', pairs{k,3}));
end
set_param(sig(mdl, 'RCD_Clamp_Cell/3', 'Scope_4CH/2'), 'Name', 'V_GS');

blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', 'Inputs', '7', 'Position', [520 460 525 580]);
for k = 1:7, sig(mdl, sprintf('RCD_Clamp_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', 'VariableName', 'c002', 'SaveFormat', 'Timeseries', ...
    'Position', [580 505 660 535]);
sig(mdl, 'Mux_log/1', 'Log/1');

set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '4e-9', ...
    'RelTol', '1e-6', 'ReturnWorkspaceOutputs', 'on');

titles = {'CH1  V_DS', 'CH2  V_GS', 'CH3  I_clamp', 'CH4  V_clamp'};
units  = {'V', 'V', 'A', 'V'};
cfg.TimeSpan = '40e-6';                 % the scope ends on two healthy and two faulty cycles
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
r = evaluate(out.c002, t_fault, cellPath);
plotWaveforms(r, t_fault, lower(get_param(cellPath, 'fault_mode')), fullfile(here, 'Circuit_002_waveforms.png'));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildCellWiring(sys, LIB)
% Gate timing and fault logic. Both models get the same four inputs.
blk(sys, 'simulink/Sources/In1', 'fault_cmd');
blk(sys, 'simulink/Sources/Pulse Generator', 'gate', 'PulseType', 'Time based', ...   % 1 = Q1 on
    'Amplitude', '1', 'Period', 'T_sw', 'PulseWidth', 'duty_pct', 'PhaseDelay', '0');
blk(sys, 'simulink/Math Operations/Gain', 'V_GS_level', 'Gain', '10');
sig(sys, 'gate/1', 'V_GS_level/1');
faults = {'F_diode', 'F_res', 'F_short'};
for k = 1:3
    blk(sys, 'simulink/Math Operations/Gain', faults{k}, 'Gain', [faults{k} '_en']);
    sig(sys, 'fault_cmd/1', [faults{k} '/1']);
end
blk(sys, 'simulink/Sources/Constant', 'one', 'Value', '1');
ok = {'diode_ok', 'res_ok'};                          % 1 = part connected, 0 = open
for k = 1:2
    blk(sys, 'simulink/Math Operations/Add', ok{k}, 'Inputs', '+-');
    sig(sys, 'one/1', [ok{k} '/1']);
    sig(sys, [faults{k} '/1'], [ok{k} '/2']);
end
models = {'Behavioral_Simulink', 'Physical_Simscape'};
inputs = {'gate', 'diode_ok', 'res_ok', 'F_short'};
for k = 1:2
    for j = 1:4, sig(sys, [inputs{j} '/1'], sprintf('%s/%d', models{k}, j)); end
end
names = {'V_DS_beh', 'V_DS_ee', 'V_GS', 'I_clamp_beh', 'I_clamp_ee', 'V_clamp_beh', 'V_clamp_ee'};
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
% Four states: magnetizing current i_m, leakage current i_p, drain voltage v_DS, clamp voltage v_c.
%   L_m   di_m/dt = -u                          u   = output-side curve of (i_m - i_p)
%   L_lk  di_p/dt = V_in + u - R_par*i_p - v_DS
%   Coss  dv_DS/dt = i_p - i_c - i_b - gate*v_DS/R_on   i_b = body-diode curve of v_DS
%                                              i_c = clamp-diode curve of (v_DS - V_in - v_c)
%   Cc    dv_c/dt = i_c - v_c/Rc
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 110]);
in = {'gate', 'diode_ok', 'res_ok', 'F_short'};
for k = 1:numel(in), blk(sys, 'simulink/Sources/In1', in{k}); end
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
T = 'simulink/Lookup Tables/1-D Lookup Table';
add2 = @(lib, name, varargin) blk(sys, lib, name, varargin{:});
add2(A, 'Sum_s', 'Inputs', '+-');
add2(T, 'Output_side', 'BreakpointsForDimension1', '[-1 0 1]', ...
    'Table', 'V_r + V_f + [-1e6 0 R_d]', 'ExtrapMethod', 'Linear');
add2(G, 'inv_Lm', 'Gain', '-1/L_m');               add2(I, 'Int_im');
add2('simulink/Sources/Constant', 'V_in', 'Value', 'V_in');
add2(A, 'Sum_vL', 'Inputs', '++--');
add2(G, 'inv_Llk', 'Gain', '1/L_lk');              add2(I, 'Int_ip');
add2(G, 'R_par_gain', 'Gain', 'R_par');
add2(A, 'Sum_iC', 'Inputs', '+---');
add2(T, 'Body_diode', 'BreakpointsForDimension1', '[-0.801 -0.8 0]', ...
    'Table', '[-1 0 0]', 'ExtrapMethod', 'Linear');
add2(G, 'inv_Coss', 'Gain', '1/Coss');             add2(I, 'Int_vDS');
add2(P, 'gate_x_vDS');                             add2(G, 'inv_Ron', 'Gain', '1/R_on');
add2(A, 'Sum_vD', 'Inputs', '+--');
add2(T, 'Clamp_diode', 'BreakpointsForDimension1', 'V_f + [-1 0 R_d]', ...
    'Table', '[0 0 1]', 'ExtrapMethod', 'Linear');
add2(P, 'i_clamp');                                add2(P, 'i_Rc');
add2(A, 'Sum_iCc', 'Inputs', '+-');
add2(G, 'inv_Cc', 'Gain', '1/Cc');                 add2(G, 'inv_Rc', 'Gain', '1/Rc');
add2(I, 'Int_vc', 'ExternalReset', 'level', 'InitialConditionSource', 'external');
add2('simulink/Signal Routing/Switch', 'v_c_start', 'Criteria', 'u2 > Threshold', 'Threshold', '0.5');
add2('simulink/Sources/Constant', 'zero', 'Value', '0');
add2('simulink/Sources/Constant', 'V_c0', 'Value', 'V_c0');    % shorted C_clamp: held at 0 V
c = {'Int_im','Sum_s/1'; 'Int_ip','Sum_s/2'; 'Sum_s','Output_side/1'; 'Output_side','inv_Lm/1'; ...
     'inv_Lm','Int_im/1'; 'V_in','Sum_vL/1'; 'Output_side','Sum_vL/2'; 'R_par_gain','Sum_vL/3'; ...
     'Int_vDS','Sum_vL/4'; 'Sum_vL','inv_Llk/1'; 'inv_Llk','Int_ip/1'; 'Int_ip','R_par_gain/1'; ...
     'Int_ip','Sum_iC/1'; 'i_clamp','Sum_iC/2'; 'inv_Ron','Sum_iC/3'; ...
     'Int_vDS','Body_diode/1'; 'Body_diode','Sum_iC/4'; 'Sum_iC','inv_Coss/1'; ...
     'inv_Coss','Int_vDS/1'; 'gate','gate_x_vDS/1'; 'Int_vDS','gate_x_vDS/2'; 'gate_x_vDS','inv_Ron/1'; ...
     'Int_vDS','Sum_vD/1'; 'V_in','Sum_vD/2'; 'Int_vc','Sum_vD/3'; 'Sum_vD','Clamp_diode/1'; ...
     'Clamp_diode','i_clamp/1'; 'diode_ok','i_clamp/2'; 'Int_vc','inv_Rc/1'; 'inv_Rc','i_Rc/1'; ...
     'res_ok','i_Rc/2'; 'i_clamp','Sum_iCc/1'; 'i_Rc','Sum_iCc/2'; 'Sum_iCc','inv_Cc/1'; ...
     'inv_Cc','Int_vc/1'; 'F_short','Int_vc/2'; 'zero','v_c_start/1'; 'F_short','v_c_start/2'; ...
     'V_c0','v_c_start/3'; 'v_c_start','Int_vc/3'};
for k = 1:size(c, 1), sig(sys, [c{k,1} '/1'], c{k,2}); end
outs = {'V_DS', 'Int_vDS/1'; 'I_clamp', 'i_clamp/1'; 'V_clamp', 'Int_vc/1'};
outs(:,1) = strcat(outs(:,1), '_out');
for k = 1:3
    blk(sys, 'simulink/Sinks/Out1', outs{k,1});
    sig(sys, outs{k,2}, [outs{k,1} '/1']);
end
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildPhysical(sys, LIB)
% V_in rail on top, 0 V return at the bottom. Between them: L_m, R_par, L_lk, drain, Q1 and C_oss.
% V_r + D_sec stand for the output, seen from the primary. The clamp goes from the drain up to V_in.
% Blocks are placed by hand: arrangeSystem broke a branched electrical node in lab 001 (R2026b).
add_block('built-in/Subsystem', sys);
at = @(x, y, w, h) [x y x+w y+h];
in = {'gate', at(560,523,30,14); 'diode_ok', at(300,273,30,14); ...
      'res_ok', at(500,193,30,14); 'F_short', at(765,193,30,14)};
for k = 1:4, blk(sys, 'simulink/Sources/In1', in{k,1}, 'Position', in{k,2}); end
D = {'Vf', 'V_f', 'Ron', 'R_d'};
SW = {'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5', 'Orientation', 'up'};
blk(sys, LIB.V, 'V_in', 'dc_voltage', 'V_in', 'Orientation', 'down', 'Position', at(60,510,40,40));
blk(sys, LIB.L, 'L_m', 'l', 'L_m', 'Orientation', 'down', 'Position', at(180,110,20,40));
blk(sys, LIB.R, 'R_par', 'R', 'R_par', 'Orientation', 'down', 'Position', at(180,230,20,40));
blk(sys, LIB.L, 'L_lk', 'l', 'L_lk', 'Orientation', 'down', 'Position', at(180,310,20,40));
blk(sys, LIB.V, 'V_r', 'dc_voltage', 'V_r', 'Orientation', 'up', 'Position', at(270,105,40,40));
blk(sys, LIB.D, 'D_sec', D{:}, 'Orientation', 'up', 'Position', at(280,165,20,30));
blk(sys, LIB.C, 'C_oss', 'c', 'Coss', 'Orientation', 'down', 'Position', at(480,510,20,40));
blk(sys, LIB.Q, 'Q1', 'Rds', 'R_on', 'Goff', '1e-9', 'diode_Goff', '1e-9', 'Position', at(780,505,40,50));
blk(sys, LIB.VS, 'VS_DS', 'Position', at(880,505,40,50));
blk(sys, LIB.C, 'C_clamp', 'c', 'Cc', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_c0', ...
    'Orientation', 'up', 'Position', at(430,110,20,40));
blk(sys, LIB.R, 'R_clamp', 'R', 'Rc', 'Orientation', 'up', 'Position', at(640,110,20,40));
blk(sys, LIB.SW, 'F_res_switch', SW{:}, 'Position', at(630,180,40,40));
blk(sys, LIB.SW, 'F_short_switch', SW{:}, 'Position', at(870,110,40,40));
blk(sys, LIB.VS, 'VS_clamp', 'Orientation', 'up', 'Position', at(980,105,40,50));
blk(sys, LIB.SW, 'F_diode_switch', SW{:}, 'Position', at(420,260,40,40));
blk(sys, LIB.D, 'D_clamp', D{:}, 'Orientation', 'up', 'Position', at(430,330,20,30));
blk(sys, LIB.IS, 'I_sense', 'Orientation', 'up', 'Position', at(420,395,40,40));
blk(sys, LIB.PORT, '+', 'Side', 'Right', 'Position', at(1130,423,30,14));
blk(sys, LIB.PORT, '-', 'Side', 'Right', 'Position', at(1130,583,30,14));

% control signals: a switch is closed when its input is above 0.5
blk(sys, 'simulink/Math Operations/Gain', 'V_gate', 'Gain', '10', 'Position', at(620,515,40,30));
sig(sys, 'gate/1', 'V_gate/1');
blk(sys, LIB.S2P, 'S2PS_gate', 'Position', at(700,520,20,20));
sig(sys, 'V_gate/1', 'S2PS_gate/1');
s2p = {'S2PS_diode', 'diode_ok', at(360,270,20,20); 'S2PS_res', 'res_ok', at(580,190,20,20); ...
       'S2PS_short', 'F_short', at(825,190,20,20)};
for k = 1:3
    blk(sys, LIB.S2P, s2p{k,1}, 'Position', s2p{k,3});
    sig(sys, [s2p{k,2} '/1'], [s2p{k,1} '/1']);
end

% electrical wiring: block, port, block, port  (L1 = LConn(1), R2 = RConn(2))
w = {'V_in','L1','L_m','L1';             'L_m','L1','V_r','R1'; ...            % V_in rail
     'L_m','L1','C_clamp','R1';          'C_clamp','R1','R_clamp','R1'; ...
     'R_clamp','R1','F_short_switch','R1'; 'F_short_switch','R1','VS_clamp','R2'; ...
     'L_m','R1','R_par','L1';            'R_par','L1','D_sec','L1'; ...        % output side
     'D_sec','R1','V_r','L1';            'R_par','R1','L_lk','L1'; ...
     'L_lk','R1','C_oss','L1';           'C_oss','L1','Q1','R1'; ...           % drain
     'C_oss','L1','VS_DS','L1';          'C_oss','L1','+','P'; ...
     'I_sense','L1','C_oss','L1';        'I_sense','R2','D_clamp','L1'; ...    % clamp branch
     'D_clamp','R1','F_diode_switch','L2'; 'F_diode_switch','R1','C_clamp','L1'; ...
     'C_clamp','L1','F_res_switch','L2'; 'F_res_switch','R1','R_clamp','L1'; ...
     'C_clamp','L1','F_short_switch','L2'; 'F_short_switch','L2','VS_clamp','L1'; ...
     'V_in','R1','C_oss','R1';           'C_oss','R1','Q1','R2'; ...           % 0 V return
     'C_oss','R1','VS_DS','R2';          'C_oss','R1','-','P'; ...
     'S2PS_gate','R1','Q1','L1';         'S2PS_diode','R1','F_diode_switch','L1'; ...
     'S2PS_res','R1','F_res_switch','L1'; 'S2PS_short','R1','F_short_switch','L1'};
for k = 1:size(w, 1), wire(sys, w{k,1}, w{k,2}, w{k,3}, w{k,4}); end

% measurements: physical signal -> Simulink
m = {'V_DS', 'VS_DS', 'V', at(1070,370,30,20); 'I_clamp', 'I_sense', 'A', at(1070,310,30,20); ...
     'V_clamp', 'VS_clamp', 'V', at(1070,250,30,20)};
for k = 1:3
    conv = ['PS2S_' m{k,1}];  y = m{k,4};
    blk(sys, LIB.P2S, conv, 'Unit', m{k,3}, 'Position', y);
    wire(sys, m{k,2}, 'R1', conv, 'P');
    blk(sys, 'simulink/Sinks/Out1', [m{k,1} '_out'], 'Position', at(1150, y(2) + 3, 30, 14));
    sig(sys, [conv '/1'], [m{k,1} '_out/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'RCD clamp cell (lab 002)';
m.Description = ['RCD clamp on a flyback switch, output side seen from the primary. Terminal + is ' ...
    'the drain, terminal - is the 0 V return. fault_cmd = 1 applies the chosen fault.'];
groups = {'gStage', 'Power stage'; 'gClamp', 'Clamp'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_in',     'DC input voltage V_in [V]',                 '320', 'gStage'
  'V_r',      'Reflected output voltage V_r [V]',          '120', 'gStage'
  'I_pk',     'Peak primary current I_pk [A]',             '2.4', 'gStage'
  'f_sw_kHz', 'Switching frequency f_sw [kHz]',            '100', 'gStage'
  'L_m_uH',   'Magnetizing inductance L_m [uH]',           '220', 'gStage'
  'L_lk_uH',  'Leakage inductance L_lk [uH]',              '3.5', 'gStage'
  'C_oss_pF', 'Switch output capacitance C_oss [pF]',      '180', 'gStage'
  'R_on',     'MOSFET on-resistance R_on [Ohm]',           '0.5', 'gStage'
  'R_par',    'Winding resistance R_par [Ohm]',            '1',   'gStage'
  'R_c_k',    'Clamp resistance R_c [kOhm]',               '47',  'gClamp'
  'C_c_nF',   'Clamp capacitance C_c [nF]',                '4.7', 'gClamp'
  'V_f',      'Diode forward voltage V_f [V]',             '0.6', 'gClamp'
  'R_d',      'Diode on-resistance R_d [Ohm]',             '0.3', 'gClamp'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'Clamp diode open', 'Clamp resistor open', 'Clamp capacitor shorted'}, ...
    'Value', 'Clamp diode open', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'L_m = L_m_uH*1e-6;  L_lk = L_lk_uH*1e-6;  Coss = C_oss_pF*1e-12;', ...
  'Rc = R_c_k*1e3;  Cc = C_c_nF*1e-9;  T_sw = 1e-3/f_sw_kHz;', ...
  't_on = -(L_m + L_lk)/(R_on + R_par)*log(1 - I_pk*(R_on + R_par)/V_in);   % time to reach I_pk', ...
  'duty_pct = 100*t_on/T_sw;', ...
  'E_lk = 0.5*L_lk*I_pk^2;  a = 0.5*Coss*Rc/T_sw;', ...
  'V_c0 = V_r + (sqrt(V_r^2 + 4*(1 + a)*E_lk*Rc/T_sw) - V_r)/(2*(1 + a));  % C_clamp starts here', ...
  'F_diode_en = double(fault_mode == 2);  F_res_en = double(fault_mode == 3);  F_short_en = double(fault_mode == 4);', ...
  'assert(t_on + L_m*I_pk/V_r < T_sw, ''The core does not reset: lower I_pk, L_m or f_sw.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, cellPath)
% Hand values from the mask values, next to what each model produced in the last healthy cycle.
p = @(name) str2double(get_param(cellPath, name));
Vin = p('V_in');  Vr = p('V_r');  Ipk = p('I_pk');  f = p('f_sw_kHz')*1e3;  T = 1/f;
Llk = p('L_lk_uH')*1e-6;  Co = p('C_oss_pF')*1e-12;  Rc = p('R_c_k')*1e3;  Cc = p('C_c_nF')*1e-9;
Elk = 0.5*Llk*Ipk^2;  a = 0.5*Co*f*Rc;
Vc = Vr + (sqrt(Vr^2 + 4*(1 + a)*Elk*f*Rc) - Vr)/(2*(1 + a));
Vpk_open = Vin + Vr + Ipk*sqrt(Llk/Co);

t = ts.Time;  d = squeeze(ts.Data);  if size(d,1) ~= numel(t), d = d.'; end
[t, iu] = unique(t);  d = d(iu,:);
r.t = t;  r.V_DS = d(:,1:2);  r.V_GS = d(:,3);  r.I_clamp = d(:,4:5);  r.V_clamp = d(:,6:7);
ok = t >= t_fault - T & t < t_fault;  bad = t >= t_fault;
meas = zeros(5, 2);
for k = 1:2                                        % 1 = behavioral, 2 = Simscape
    v = r.V_DS(:,k);  c = r.V_clamp(:,k);
    meas(:,k) = [trapz(t(ok), c(ok))/T; max(v(ok)); max(c(ok)) - min(c(ok)); ...
                 trapz(t(ok), c(ok).^2)/T/Rc; max(v(bad))];
end
names = {'clamp voltage, mean [V]'; 'peak V_DS, healthy [V]'; 'clamp ripple [V]'; ...
         'heat in R_c [W]'; 'peak V_DS after the fault [V]'};
hand = [Vc; Vin + Vc; Vc/(Rc*Cc*f); Vc^2/Rc; NaN];
if strcmp(get_param(cellPath, 'fault_mode'), 'Clamp diode open'), hand(5) = Vpk_open; end
r.table = table(names, hand, meas(:,1), meas(:,2), 'VariableNames', {'quantity', 'hand', 'behavioral', 'Simscape'});
r.rms_diff_pct = 100*sqrt(trapz(t, diff(r.V_DS, 1, 2).^2)/t(end))/Vin;

fprintf('\nLab 002 RCD clamp: hand values against the two models\n');
fprintf('%-32s %9s %12s %9s\n', 'quantity', 'hand', 'behavioral', 'Simscape');
for k = 1:numel(names), fprintf('%-32s %9.2f %12.2f %9.2f\n', names{k}, hand(k), meas(k,1), meas(k,2)); end
fprintf('V_DS rms difference between the models: %.3f %% of V_in\n', r.rms_diff_pct);
if r.rms_diff_pct > 1
    warning('Circuit002:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.V_DS, r.V_GS, r.I_clamp, r.V_clamp};
label = {'CH1 V_{DS} (V)', 'CH2 V_{GS} (V)', 'CH3 I_{clamp} (A)', 'CH4 V_{clamp} (V)'};
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, r.t*1e6, data{k}, 'LineWidth', 1.1);
    if numel(h) == 2, h(2).LineStyle = '--'; end
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, t_fault*1e6 + [-20 20]);  xline(ax, t_fault*1e6, ':', 'fault');
    if k == 3, legend(ax, h, {'Behavioral', 'Simscape'}, 'Location', 'northeast'); end
end
xlabel(tl, 'Time (\mus)');
title(tl, sprintf('Lab 002 RCD clamp: healthy to %g \\mus, then %s', t_fault*1e6, fault_name));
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
