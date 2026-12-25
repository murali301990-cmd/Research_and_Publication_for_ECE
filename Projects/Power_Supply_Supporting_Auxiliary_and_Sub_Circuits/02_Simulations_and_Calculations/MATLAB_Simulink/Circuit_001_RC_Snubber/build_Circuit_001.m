function r = build_Circuit_001()
%BUILD_CIRCUIT_001  Lab 001: RC snubber across a hard-switched MOSFET.
%   Creates Circuit_001_RC_Snubber.slx next to this file, runs it, prints the
%   hand values next to the two models, saves Circuit_001_waveforms.png and
%   opens a 4-channel Scope.
%
%   The masked block RC_Snubber_Cell holds two models of the same circuit:
%     Behavioral_Simulink : three state equations built from Integrator blocks
%     Physical_Simscape   : Simscape Electrical (ee_lib) components
%   The Scope overlays them, so a wiring mistake shows up as two different traces.
%
%   Needs Simulink, Simscape and Simscape Electrical (written for R2026a or
%   later, tested in R2026b). No powerlib blocks. Re-running overwrites the .slx.

mdl     = 'Circuit_001_RC_Snubber';
here    = fileparts(mfilename('fullpath'));
t_fault = 500e-9;    % fault_cmd steps 0 -> 1 here, one 500 ns window after the start
t_stop  = 1000e-9;   % two windows: healthy, then faulted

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
LIB.SW   = 'ee_lib/Switches & Breakers/SPST Switch';
LIB.VP   = 'ee_lib/Sources/Pulse Voltage Source';
LIB.VS   = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
LIB.IS   = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
LIB.GND  = ['ee_lib/Connectors &' NL 'References/Electrical Reference'];
LIB.SC   = 'nesl_utility/Solver Configuration';
LIB.S2P  = 'nesl_utility/Simulink-PS Converter';
LIB.P2S  = 'nesl_utility/PS-Simulink Converter';
LIB.PORT = 'nesl_utility/Connection Port';

cellPath = [mdl '/RC_Snubber_Cell'];
add_block('built-in/Subsystem', cellPath, 'Position', [220 80 380 380]);
buildBehavioral([cellPath '/Behavioral_Simulink']);
buildPhysical([cellPath '/Physical_Simscape'], LIB);
buildCellWiring(cellPath, LIB);
createMask(cellPath);

%% top level: fault step, ground, solver configuration, scope
blk(mdl, 'simulink/Sources/Step', 'Fault_Step', 'Time', num2str(t_fault), 'Before', '0', 'After', '1', ...
    'Position', [80 215 120 245]);
sig(mdl, 'Fault_Step/1', 'RC_Snubber_Cell/1');
blk(mdl, LIB.GND, 'Electrical_Reference', 'Position', [420 420 450 450]);
blk(mdl, LIB.SC,  'Solver_Configuration', 'Position', [300 420 360 450]);
wire(mdl, 'RC_Snubber_Cell', 'R2', 'Electrical_Reference', 'P');
wire(mdl, 'RC_Snubber_Cell', 'R2', 'Solver_Configuration', 'P');

% cell outputs: 1 V_DS beh, 2 V_DS ee, 3 V_GS, 4 I beh, 5 I ee, 6 V_Cs beh, 7 V_Cs ee
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', 'Position', [620 90 670 370]);
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
pairs = {'Mux_VDS', [1 2], 1; 'Mux_Isnub', [4 5], 3; 'Mux_VCs', [6 7], 4};
for k = 1:size(pairs, 1)
    blk(mdl, 'simulink/Signal Routing/Mux', pairs{k,1}, 'Inputs', '2', 'Position', [520 60+80*k 525 100+80*k]);
    a = sig(mdl, sprintf('RC_Snubber_Cell/%d', pairs{k,2}(1)), [pairs{k,1} '/1']);
    b = sig(mdl, sprintf('RC_Snubber_Cell/%d', pairs{k,2}(2)), [pairs{k,1} '/2']);
    set_param(a, 'Name', 'Behavioral'); set_param(b, 'Name', 'Simscape');
    sig(mdl, [pairs{k,1} '/1'], sprintf('Scope_4CH/%d', pairs{k,3}));
end
set_param(sig(mdl, 'RC_Snubber_Cell/3', 'Scope_4CH/2'), 'Name', 'V_GS');

blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', 'Inputs', '7', 'Position', [520 460 525 580]);
for k = 1:7, sig(mdl, sprintf('RC_Snubber_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', 'VariableName', 'c001', 'SaveFormat', 'Timeseries', ...
    'Position', [580 505 660 535]);
sig(mdl, 'Mux_log/1', 'Log/1');

set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '2e-10', ...
    'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on');

titles = {'CH1  V_DS', 'CH2  V_GS', 'CH3  I_snub', 'CH4  V_Csnub'};
units  = {'V', 'V', 'A', 'V'};
cfg.TimeSpan = num2str(t_stop);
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
r = evaluate(out.c001, t_stop, cellPath);
plotWaveforms(r, fullfile(here, 'Circuit_001_waveforms.png'));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildCellWiring(sys, LIB)
% Gate timing and fault logic. Both models get the same three inputs.
blk(sys, 'simulink/Sources/In1', 'fault_cmd');
blk(sys, 'simulink/Sources/Pulse Generator', 'Off_window', 'PulseType', 'Time based', ...
    'Amplitude', '1', 'Period', 'T_win', 'PulseWidth', 'duty_pct', 'PhaseDelay', 't_off');
blk(sys, 'simulink/Sources/Constant', 'one', 'Value', '1');
blk(sys, 'simulink/Math Operations/Add', 'gate', 'Inputs', '+-');   % 1 = Q1 on
blk(sys, 'simulink/Math Operations/Gain', 'F_open', 'Gain', 'F_open_en');
blk(sys, 'simulink/Math Operations/Gain', 'F_short', 'Gain', 'F_short_en');
blk(sys, 'simulink/Math Operations/Gain', 'V_GS_level', 'Gain', '12');
sig(sys, 'one/1', 'gate/1');
sig(sys, 'Off_window/1', 'gate/2');
sig(sys, 'fault_cmd/1', 'F_open/1');
sig(sys, 'fault_cmd/1', 'F_short/1');
sig(sys, 'gate/1', 'V_GS_level/1');
models = {'Behavioral_Simulink', 'Physical_Simscape'};
for k = 1:2
    sig(sys, 'gate/1',    [models{k} '/1']);
    sig(sys, 'F_open/1',  [models{k} '/2']);
    sig(sys, 'F_short/1', [models{k} '/3']);
end

names = {'V_DS_beh', 'V_DS_ee', 'V_GS', 'I_snub_beh', 'I_snub_ee', 'V_Csnub_beh', 'V_Csnub_ee'};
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
% Three states: loop current i_L, drain voltage v_DS, snubber capacitor voltage v_Cs.
%   L    di_L/dt  = v_in - R_par*i_L - v_DS
%   Coss dv_DS/dt = i_L - i_snub - gate*v_DS/R_on
%   Cs   dv_Cs/dt = i_snub,        i_snub = (v_DS - v_Cs)/R_s
% v_in is the switch-node drive: V_bus pulses with a T_edge rise, one per T_win.
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 90]);   % wide enough for the port names
in = {'gate', 'F_open', 'F_short'};
for k = 1:numel(in), blk(sys, 'simulink/Sources/In1', in{k}); end
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';

blk(sys, 'simulink/Sources/Repeating Sequence', 'Edge_shape', ...
    'rep_seq_t', '[0 t_off t_off+T_edge t_on t_on+1e-12 T_win]', 'rep_seq_y', '[0 0 1 1 0 0]');
blk(sys, G, 'V_bus_gain', 'Gain', 'V_bus');
blk(sys, A, 'Sum_vL', 'Inputs', '+--');
blk(sys, G, 'inv_L', 'Gain', '1/L');
blk(sys, I, 'Int_iL');
blk(sys, G, 'R_par_gain', 'Gain', 'R_par');
blk(sys, A, 'Sum_iC', 'Inputs', '+--');
blk(sys, G, 'inv_Coss', 'Gain', '1/Coss');
blk(sys, I, 'Int_vDS');
blk(sys, P, 'gate_x_vDS');
blk(sys, G, 'inv_Ron', 'Gain', '1/R_on');
blk(sys, 'simulink/Sources/Constant', 'one', 'Value', '1');
blk(sys, A, 'not_open', 'Inputs', '+-');
blk(sys, A, 'Sum_vRs', 'Inputs', '+-');
blk(sys, G, 'inv_Rs', 'Gain', '1/R_s');
blk(sys, P, 'i_snub');
blk(sys, G, 'inv_Cs', 'Gain', '1/Cs');
blk(sys, I, 'Int_vCs', 'ExternalReset', 'level');    % a shorted C_snub is held at 0 V

c = {'Edge_shape/1','V_bus_gain/1'; 'V_bus_gain/1','Sum_vL/1'; ...
     'Int_iL/1','R_par_gain/1'; 'R_par_gain/1','Sum_vL/2'; 'Int_vDS/1','Sum_vL/3'; ...
     'Sum_vL/1','inv_L/1'; 'inv_L/1','Int_iL/1'; ...
     'Int_iL/1','Sum_iC/1'; 'i_snub/1','Sum_iC/2'; 'inv_Ron/1','Sum_iC/3'; ...
     'gate/1','gate_x_vDS/1'; 'Int_vDS/1','gate_x_vDS/2'; 'gate_x_vDS/1','inv_Ron/1'; ...
     'Sum_iC/1','inv_Coss/1'; 'inv_Coss/1','Int_vDS/1'; ...
     'one/1','not_open/1'; 'F_open/1','not_open/2'; ...
     'Int_vDS/1','Sum_vRs/1'; 'Int_vCs/1','Sum_vRs/2'; 'Sum_vRs/1','inv_Rs/1'; ...
     'inv_Rs/1','i_snub/1'; 'not_open/1','i_snub/2'; ...
     'i_snub/1','inv_Cs/1'; 'inv_Cs/1','Int_vCs/1'; 'F_short/1','Int_vCs/2'};
for k = 1:size(c, 1), sig(sys, c{k,1}, c{k,2}); end

outs = {'V_DS', 'Int_vDS/1'; 'I_snub', 'i_snub/1'; 'V_Csnub', 'Int_vCs/1'};
for k = 1:3
    blk(sys, 'simulink/Sinks/Out1', outs{k,1});
    sig(sys, outs{k,2}, [outs{k,1} '/1']);
end
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildPhysical(sys, LIB)
% V_edge -> R_par -> L_loop -> drain (+) ;  drain to return (-): C_oss, Q1,
% and the snubber branch  F_open - I sensor - R_snub - C_snub (F_short across C_snub).
add_block('built-in/Subsystem', sys);
% Blocks are placed by hand so the diagram reads like the schematic: supply on the
% left, drain rail on top, return rail at the bottom. Do not run arrangeSystem on
% this diagram: in R2026b it left a branched electrical node unconnected.
at = @(x, y, w, h) [x y x+w y+h];
in = {'gate', at(40,68,30,14); 'F_open', at(360,78,30,14); 'F_short', at(690,333,30,14)};
for k = 1:3, blk(sys, 'simulink/Sources/In1', in{k,1}, 'Position', in{k,2}); end

blk(sys, LIB.VP, 'V_edge', 'V1', '0', 'V2', 'V_bus', 'TD', 't_off', 'TR', 'T_edge', ...
    'TF', '1e-12', 'PW', 'PW', 'PER', 'T_win', 'Position', at(60,250,40,40));
blk(sys, LIB.R, 'R_par', 'R', 'R_par', 'Position', at(140,150,40,20));
blk(sys, LIB.L, 'L_loop', 'l', 'L', 'Position', at(230,150,40,20));
blk(sys, LIB.Q, 'Q1', 'Rds', 'R_on', 'Position', at(320,240,40,50));
blk(sys, LIB.C, 'C_oss', 'c', 'Coss', 'Orientation', 'down', 'Position', at(430,245,20,40));
blk(sys, LIB.VS, 'VS_DS', 'Position', at(510,240,40,50));
blk(sys, LIB.SW, 'F_open_switch', 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5', ...
    'Orientation', 'down', 'Position', at(620,180,40,40));
blk(sys, LIB.IS, 'I_sense', 'Orientation', 'down', 'Position', at(620,250,40,40));
blk(sys, LIB.R, 'R_snub', 'R', 'R_s', 'Orientation', 'down', 'Position', at(630,320,20,40));
blk(sys, LIB.C, 'C_snub', 'c', 'Cs', 'Orientation', 'down', 'Position', at(630,390,20,40));
blk(sys, LIB.SW, 'F_short_switch', 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5', ...
    'Orientation', 'down', 'Position', at(720,390,40,40));
blk(sys, LIB.VS, 'VS_Cs', 'Position', at(820,385,40,50));
blk(sys, LIB.PORT, '+', 'Side', 'Right', 'Position', at(900,153,30,14));
blk(sys, LIB.PORT, '-', 'Side', 'Right', 'Position', at(900,473,30,14));

% control signals: Simulink -> physical signal
blk(sys, 'simulink/Math Operations/Gain', 'V_gate', 'Gain', '12', 'Position', at(120,60,40,30));
blk(sys, 'simulink/Sources/Constant', 'one', 'Value', '1', 'Position', at(360,30,30,30));
blk(sys, 'simulink/Math Operations/Add', 'closed_when_healthy', 'Inputs', '+-', 'Position', at(500,40,20,55));
s2p = {'S2PS_gate', 'V_gate/1', at(210,65,30,20); 'S2PS_open', 'closed_when_healthy/1', at(560,57,30,20); ...
       'S2PS_short', 'F_short/1', at(760,330,30,20)};
sig(sys, 'gate/1', 'V_gate/1');
sig(sys, 'one/1', 'closed_when_healthy/1');
sig(sys, 'F_open/1', 'closed_when_healthy/2');
for k = 1:3
    blk(sys, LIB.S2P, s2p{k,1}, 'Position', s2p{k,3});
    sig(sys, s2p{k,2}, [s2p{k,1} '/1']);
end

% electrical wiring: block, port, block, port  (L1 = LConn(1), R2 = RConn(2))
w = {'V_edge','L1','R_par','L1';            'R_par','R1','L_loop','L1'; ...
     'Q1','R1','L_loop','R1';               'C_oss','L1','Q1','R1'; ...
     'VS_DS','L1','C_oss','L1';             'F_open_switch','L2','VS_DS','L1'; ...
     '+','P','F_open_switch','L2'; ...                                % end of the drain rail
     'I_sense','L1','F_open_switch','R1';   'R_snub','L1','I_sense','R2'; ...
     'C_snub','L1','R_snub','R1';           'F_short_switch','L2','C_snub','L1'; ...
     'VS_Cs','L1','F_short_switch','L2'; ...                          % end of the snubber branch
     'Q1','R2','V_edge','R1';               'C_oss','R1','Q1','R2'; ...
     'VS_DS','R2','C_oss','R1';             'C_snub','R1','VS_DS','R2'; ...
     'F_short_switch','R1','C_snub','R1';   'VS_Cs','R2','F_short_switch','R1'; ...
     '-','P','VS_Cs','R2'; ...                                        % end of the return rail
     'S2PS_gate','R1','Q1','L1';            'S2PS_open','R1','F_open_switch','L1'; ...
     'S2PS_short','R1','F_short_switch','L1'};
for k = 1:size(w, 1), wire(sys, w{k,1}, w{k,2}, w{k,3}, w{k,4}); end

% measurements: physical signal -> Simulink
m = {'V_DS', 'VS_DS', 'V', at(510,330,30,20), at(575,333,30,14); ...
     'I_snub', 'I_sense', 'A', at(690,285,30,20), at(750,288,30,14); ...
     'V_Csnub', 'VS_Cs', 'V', at(950,385,30,20), at(1010,388,30,14)};
for k = 1:3
    conv = ['PS2S_' m{k,1}];
    blk(sys, LIB.P2S, conv, 'Unit', m{k,3}, 'Position', m{k,4});
    wire(sys, m{k,2}, 'R1', conv, 'P');
    blk(sys, 'simulink/Sinks/Out1', m{k,1}, 'Position', m{k,5});
    sig(sys, [conv '/1'], [m{k,1} '/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'RC snubber cell (lab 001)';
m.Description = ['RC snubber across a hard-switched MOSFET. Terminal + is the drain ' ...
    '(switch node), terminal - is the source (return). fault_cmd = 1 applies the chosen fault.'];
groups = {'gStage', 'Power stage'; 'gSnub', 'Snubber'; 'gTime', 'Timing'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_bus',     'DC bus voltage V_bus [V]',                 '300',  'gStage'
  'L_loop_nH', 'Commutation loop inductance L_loop [nH]',  '45',   'gStage'
  'R_par',     'Loop resistance R_par [Ohm]',              '0.5',  'gStage'
  'C_oss_pF',  'Switch output capacitance C_oss [pF]',     '450',  'gStage'
  'R_on',      'MOSFET on-resistance R_on [Ohm]',          '0.05', 'gStage'
  'R_s',       'Snubber resistance R_s [Ohm]',             '10',   'gSnub'
  'C_s_nF',    'Snubber capacitance C_s [nF]',             '2.2',  'gSnub'
  'f_sw_kHz',  'Switching frequency f_sw [kHz] (power)',   '100',  'gSnub'
  't_off_ns',  'Q1 turn-off instant [ns]',                 '100',  'gTime'
  't_on_ns',   'Q1 turn-on instant [ns]',                  '300',  'gTime'
  'T_edge_ns', 'Switch-node rise time [ns]',               '8',    'gTime'
  'T_win_ns',  'Repetition window [ns]',                   '500',  'gTime'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'Snubber open', 'Capacitor shorted'}, 'Value', 'Snubber open', ...
    'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'L = L_loop_nH*1e-9;  Coss = C_oss_pF*1e-12;  Cs = C_s_nF*1e-9;', ...
  'T_edge = T_edge_ns*1e-9;  t_off = t_off_ns*1e-9;  t_on = t_on_ns*1e-9;  T_win = T_win_ns*1e-9;', ...
  'PW = t_on - t_off - T_edge;              % flat top of the switch-node pulse', ...
  'duty_pct = 100*(t_on - t_off)/T_win;     % Q1 off-time as a share of the window', ...
  'F_open_en = double(fault_mode == 2);  F_short_en = double(fault_mode == 3);', ...
  'assert(PW > 0 && t_on < T_win, ''Need t_off + rise time < turn-on < window.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_stop, cellPath)
% Hand values from the mask values, next to what each model produced.
p = @(name) str2double(get_param(cellPath, name));
V = p('V_bus');  L = p('L_loop_nH')*1e-9;  Rp = p('R_par');  Co = p('C_oss_pF')*1e-12;
Ron = p('R_on');  Rs = p('R_s');  Cs = p('C_s_nF')*1e-9;  fsw = p('f_sw_kHz')*1e3;
tr = p('T_edge_ns')*1e-9;  toff = p('t_off_ns')*1e-9;  ton = p('t_on_ns')*1e-9;  Tw = p('T_win_ns')*1e-9;

Z0 = sqrt(L/Co);  f0 = 1/(2*pi*sqrt(L*Co));  zeta = Rp/(2*Z0);
x = tr*f0;                                        % rise time as a share of the ring period
Vpk_open = V*(1 + sin(pi*x)/(pi*x)*exp(-pi*zeta/sqrt(1 - zeta^2)));
a = [L*Co*Rs*Cs, L*(Co + Cs) + Rp*Co*Rs*Cs, Rp*(Co + Cs) + Rs*Cs, 1];   % V_DS/V_in denominator
poles = roots(a);
% healthy peak: the linear circuit driven by the ramped edge, solved independently
vin = @(t) V*min(1, t/tr);
f = @(t,y) [(vin(t) - Rp*y(1) - y(2))/L; (y(1) - (y(2)-y(3))/Rs)/Co; (y(2)-y(3))/(Rs*Cs)];
[~, y] = ode45(f, [0 ton - toff], [0;0;0], odeset('MaxStep', 1e-10, 'RelTol', 1e-7));
Vpk_tf = max(y(:,2));

t = ts.Time;  d = squeeze(ts.Data);  if size(d,1) ~= numel(t), d = d.'; end
tu = (0:2e-11:t_stop).';
[t, iu] = unique(t);  d = interp1(t, d(iu,:), tu);
r.t = tu;  r.V_DS = d(:,1:2);  r.V_GS = d(:,3);  r.I_snub = d(:,4:5);  r.V_Cs = d(:,6:7);

in = @(a, b) tu >= a & tu <= b;
meas = zeros(5, 2);
for k = 1:2                                        % 1 = behavioral, 2 = Simscape
    v = r.V_DS(:,k);  i = r.I_snub(:,k);
    meas(1,k) = max(v(in(toff, ton)));
    meas(2,k) = trapz(tu(in(0, Tw)), i(in(0, Tw)).^2 * Rs) * fsw;
    meas(3,k) = max(abs(i(in(ton, ton + 50e-9))));
    meas(4,k) = max(v(in(Tw + toff, Tw + ton)));
    w = in(Tw + toff + 10e-9, Tw + ton);  tw = tu(w);  ac = v(w) - V;
    up = find(ac(1:end-1) < 0 & ac(2:end) >= 0);
    meas(5,k) = NaN;                               % NaN = fewer than two ring cycles
    if numel(up) > 1, meas(5,k) = (numel(up) - 1) / (tw(up(end)) - tw(up(1))) / 1e6; end
end
names = {'peak V_DS, healthy [V]'; 'R_s power at f_sw [W]'; 'turn-on discharge peak [A]'; ...
         'peak V_DS, snubber open [V]'; 'ring frequency, snubber open [MHz]'};
hand = [Vpk_tf; Cs*V^2*fsw; V/(Rs + Ron); Vpk_open; f0/1e6];
r.table = table(names, hand, meas(:,1), meas(:,2), 'VariableNames', {'quantity', 'hand', 'behavioral', 'Simscape'});
r.Z0 = Z0;  r.f0 = f0;  r.zeta = zeta;  r.a = a;  r.poles = poles;
r.rms_diff_pct = 100*sqrt(mean(diff(r.V_DS, 1, 2).^2))/V;

fprintf('\nLab 001 RC snubber: hand values against the two models\n');
fprintf('%-38s %9s %12s %9s\n', 'quantity', 'hand', 'behavioral', 'Simscape');
for k = 1:numel(names), fprintf('%-38s %9.2f %12.2f %9.2f\n', names{k}, hand(k), meas(k,1), meas(k,2)); end
fprintf('V_DS rms difference between the models: %.3f %% of V_bus\n', r.rms_diff_pct);
fprintf('Z0 = %.2f Ohm, f0 = %.2f MHz, zeta = %.3f\n', Z0, f0/1e6, zeta);
fprintf('transfer function denominator [s^3 s^2 s 1]: %.4g %.4g %.4g %g\n', a);
for q = poles.', fprintf('pole: %+.4g %+.4gj rad/s\n', real(q), imag(q)); end
if r.rms_diff_pct > 1
    warning('Circuit001:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.V_DS, r.V_GS, r.I_snub, r.V_Cs};
label = {'CH1 V_{DS} (V)', 'CH2 V_{GS} (V)', 'CH3 I_{snub} (A)', 'CH4 V_{Csnub} (V)'};
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, r.t*1e9, data{k}, 'LineWidth', 1.1);
    if numel(h) == 2, h(2).LineStyle = '--'; end
    ylabel(ax, label{k});  grid(ax, 'on');  xline(ax, 500, ':', 'fault');
    if k == 1, legend(ax, h, {'Behavioral', 'Simscape'}, 'Location', 'northeast'); end
end
xlabel(tl, 'Time (ns)');
title(tl, 'Lab 001 RC snubber: healthy (0-500 ns), snubber open (500-1000 ns)');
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
