function r = build_Circuit_010()
%BUILD_CIRCUIT_010  Lab 010: RC Zobel network across an inductive load at the end of a cable.
%   Creates Circuit_010_RC_Zobel.slx next to this file, runs it, prints the
%   hand values next to the two models, saves Circuit_010_waveforms.png and opens
%   a 4-channel Scope.
%
%   The masked block RC_Zobel_Cell holds two models of the same circuit:
%     Behavioral_Simulink : four state equations built from Integrator blocks
%     Physical_Simscape   : Simscape Electrical (ee_lib) components
%   The Scope overlays them, so a wiring mistake shows up as two different traces.
%   To build it by mouse, step by step, follow Circuit_010_RC_Zobel_HandsOn_RevA.pdf.
%
%   Needs Simulink, Simscape and Simscape Electrical (written for R2026a or
%   later, tested in R2026b). No powerlib blocks. Re-running overwrites the .slx.

mdl     = 'Circuit_010_RC_Zobel';
here    = fileparts(mfilename('fullpath'));
t_fault = 46e-6;     % fault_cmd steps 0 -> 1 here, while no current flows in the Zobel branch
t_stop  = 80e-6;     % two healthy cycles at 50 kHz, then two with the fault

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
LIB.SW   = 'ee_lib/Switches & Breakers/SPST Switch';
LIB.V    = 'ee_lib/Sources/Voltage Source';
LIB.VS   = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
LIB.IS   = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
LIB.GND  = ['ee_lib/Connectors &' NL 'References/Electrical Reference'];
LIB.SC   = 'nesl_utility/Solver Configuration';
LIB.S2P  = 'nesl_utility/Simulink-PS Converter';
LIB.P2S  = 'nesl_utility/PS-Simulink Converter';
LIB.PORT = 'nesl_utility/Connection Port';

cellName = 'RC_Zobel_Cell';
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

% cell outputs, each as behavioral then Simscape: 1-2 V_load, 3-4 I_load, 5-6 I_Zobel, 7-8 I_total
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', 'Position', [640 90 690 390]);
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
muxes = {'Mux_V', 'Mux_IL', 'Mux_IZ', 'Mux_IT'};
for k = 1:4
    blk(mdl, 'simulink/Signal Routing/Mux', muxes{k}, 'Inputs', '2', 'Position', [540 75*k+20 545 75*k+60]);
    a = sig(mdl, sprintf('%s/%d', cellName, 2*k-1), [muxes{k} '/1']);
    b = sig(mdl, sprintf('%s/%d', cellName, 2*k), [muxes{k} '/2']);
    set_param(a, 'Name', 'Behavioral'); set_param(b, 'Name', 'Simscape');
    sig(mdl, [muxes{k} '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', 'Inputs', '8', 'Position', [540 480 545 610]);
for k = 1:8, sig(mdl, sprintf('%s/%d', cellName, k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', 'VariableName', 'c010', 'SaveFormat', 'Timeseries', ...
    'Position', [600 530 680 560]);
sig(mdl, 'Mux_log/1', 'Log/1');

set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '1e-9', ...
    'RelTol', '1e-6', 'ReturnWorkspaceOutputs', 'on');

titles = {'CH1  V_load', 'CH2  I_load', 'CH3  I_Zobel', 'CH4  I_total'};
units  = {'V', 'A', 'A', 'A'};
cfg.TimeSpan = '80e-6';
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
r = evaluate(out.c010, t_fault, cellPath);
plotWaveforms(r, t_fault, get_param(cellPath, 'fault_mode'), fullfile(here, 'Circuit_010_waveforms.png'));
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
blk(sys, 'simulink/Math Operations/Add', 'Zobel_ok', 'Inputs', '+-');       % 1 = healthy, 0 = open
sig(sys, 'one/1', 'Zobel_ok/1');  sig(sys, 'F_open/1', 'Zobel_ok/2');
models = {'Behavioral_Simulink', 'Physical_Simscape'};
for k = 1:2
    sig(sys, 'gate/1', [models{k} '/1']);  sig(sys, 'Zobel_ok/1', [models{k} '/2']);
    sig(sys, 'F_short/1', [models{k} '/3']);
end
names = {'V_load', 'I_load', 'I_Zobel', 'I_total'};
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
% Four states: cable current i_s, load voltage v, load current i_L, Zobel capacitor voltage v_c
%   v_L = (V_bus*gate - R_on*i_s - v)/(1 + R_on/R_p)       the MOSFET that is on has R_on
%   L_s di_s/dt = v_L                    i_total = i_s + v_L/R_p
%   C_p dv/dt   = i_total - i_L - i_Z
%   L di_L/dt   = v - R_L*i_L
%   C_Z dv_c/dt = i_Z = Zobel_ok*(v - v_c)*(1/R_Z + short/0.5)
add_block('built-in/Subsystem', sys, 'Position', [0 0 170 110]);
in = {'gate_Q1', 'Zobel_ok', 'short'};
for k = 1:3, blk(sys, 'simulink/Sources/In1', in{k}); end
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';
P = 'simulink/Math Operations/Product';  I = 'simulink/Continuous/Integrator';
add = @(lib, name, varargin) blk(sys, lib, name, varargin{:});
add(G, 'x_Vbus', 'Gain', 'V_bus');                 add(A, 'Sum_s', 'Inputs', '+--');
add(G, 'v_L', 'Gain', '1/(1 + R_on/R_p)');         add(G, 'inv_Ls', 'Gain', '1/L_s');
add(I, 'Int_is');                                  add(G, 'x_Ron', 'Gain', 'R_on');
add(G, 'inv_Rp', 'Gain', '1/R_p');                 add(A, 'i_total', 'Inputs', '++');
add(A, 'Sum_p', 'Inputs', '+--');                  add(G, 'inv_Cp', 'Gain', '1/C_p');
add(I, 'Int_v');
add(A, 'Sum_L', 'Inputs', '+-');                   add(G, 'inv_L', 'Gain', '1/L_load');
add(I, 'Int_iL');                                  add(G, 'x_RL', 'Gain', 'R_L');
add(A, 'Sum_Z', 'Inputs', '+-');                   add(G, 'inv_RZ', 'Gain', '1/R_Z');
add(G, 'inv_Rshort', 'Gain', '1/0.5');             add(P, 'i_short');
add(A, 'Sum_iZ', 'Inputs', '++');                  add(P, 'i_Z');
add(G, 'inv_CZ', 'Gain', '1/C_Z');                 add(I, 'Int_vc');
c = {'gate_Q1','x_Vbus/1'; 'x_Vbus','Sum_s/1'; 'Int_is','x_Ron/1'; 'x_Ron','Sum_s/2'; 'Int_v','Sum_s/3'; ...
     'Sum_s','v_L/1'; 'v_L','inv_Ls/1'; 'inv_Ls','Int_is/1'; 'v_L','inv_Rp/1'; ...
     'Int_is','i_total/1'; 'inv_Rp','i_total/2'; ...
     'i_total','Sum_p/1'; 'Int_iL','Sum_p/2'; 'i_Z','Sum_p/3'; 'Sum_p','inv_Cp/1'; 'inv_Cp','Int_v/1'; ...
     'Int_v','Sum_L/1'; 'x_RL','Sum_L/2'; 'Sum_L','inv_L/1'; 'inv_L','Int_iL/1'; 'Int_iL','x_RL/1'; ...
     'Int_v','Sum_Z/1'; 'Int_vc','Sum_Z/2'; 'Sum_Z','inv_RZ/1'; 'Sum_Z','inv_Rshort/1'; ...
     'inv_Rshort','i_short/1'; 'short','i_short/2'; 'inv_RZ','Sum_iZ/1'; 'i_short','Sum_iZ/2'; ...
     'Sum_iZ','i_Z/1'; 'Zobel_ok','i_Z/2'; 'i_Z','inv_CZ/1'; 'inv_CZ','Int_vc/1'};
for j = 1:size(c, 1), sig(sys, [c{j,1} '/1'], c{j,2}); end
outs = {'V_load_out', 'Int_v/1'; 'I_load_out', 'Int_iL/1'; 'I_Zobel_out', 'i_Z/1'; 'I_total_out', 'i_total/1'};
for j = 1:4
    blk(sys, 'simulink/Sinks/Out1', outs{j,1});
    sig(sys, outs{j,2}, [outs{j,1} '/1']);
end
Simulink.BlockDiagram.arrangeSystem(sys);
end

% ------------------------------------------------------------------------
function buildPhysical(sys, LIB)
% Bus on top, 0 V return at the bottom. Q1 and Q2 form the half-bridge, L_s is the cable.
% Between the load node and 0 V: C_p, the Zobel branch (R_Z + C_Z), the load (L_load + R_L).
% The two gates are exact opposites. Real bridges need a dead time and a high-side driver.
% Blocks are placed by hand: arrangeSystem broke a branched electrical node in lab 001 (R2026b).
add_block('built-in/Subsystem', sys);
at = @(x, y, w, h) [x y x+w y+h];
blk(sys, 'simulink/Sources/In1', 'gate_Q1', 'Position', at(120,168,30,14));
blk(sys, 'simulink/Sources/In1', 'Zobel_ok', 'Position', at(560,458,30,14));
blk(sys, 'simulink/Sources/In1', 'short', 'Position', at(560,633,30,14));
blk(sys, LIB.V, 'V_bus', 'dc_voltage', 'V_bus', 'Orientation', 'down', 'Position', at(60,330,40,40));
fet = {'Rds', 'R_on', 'Goff', '1e-9', 'diode_Vf', '0.8', 'diode_Ron', '0.02', 'diode_Goff', '1e-9'};
blk(sys, LIB.Q, 'Q1', fet{:}, 'Position', at(380,150,40,50));
blk(sys, LIB.Q, 'Q2', fet{:}, 'Position', at(380,560,40,50));
blk(sys, LIB.L, 'L_s', 'l', 'L_s', 'r', '0', 'g', '1/R_p', 'Position', at(480,295,50,30));
blk(sys, LIB.IS, 'I_T_sense', 'Position', at(570,290,40,40));
blk(sys, LIB.C, 'C_p', 'c', 'C_p', 'Orientation', 'down', 'Position', at(640,720,20,40));
blk(sys, LIB.SW, 'F_open_sw', 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5', ...
    'Orientation', 'down', 'Position', at(840,440,40,40));
blk(sys, LIB.IS, 'I_Z_sense', 'Orientation', 'down', 'Position', at(840,530,40,40));
blk(sys, LIB.R, 'R_Z', 'R', 'R_Z', 'Orientation', 'down', 'Position', at(850,620,20,40));
blk(sys, LIB.SW, 'F_short_sw', 'R_closed', '0.5', 'G_open', '1e-9', 'Threshold', '0.5', ...
    'Orientation', 'down', 'Position', at(750,620,40,40));
blk(sys, LIB.C, 'C_Z', 'c', 'C_Z', 'Orientation', 'down', 'Position', at(850,710,20,40));
blk(sys, LIB.IS, 'I_L_sense', 'Orientation', 'down', 'Position', at(1000,390,40,40));
blk(sys, LIB.L, 'L_load', 'l', 'L_load', 'r', '0', 'g', '1e-9', 'Orientation', 'down', ...
    'Position', at(1005,500,30,50));
blk(sys, LIB.R, 'R_L', 'R', 'R_L', 'Orientation', 'down', 'Position', at(1010,610,20,40));
blk(sys, LIB.VS, 'VS_load', 'Position', at(1120,340,40,50));
blk(sys, LIB.PORT, '+', 'Side', 'Right', 'Position', at(1380,83,30,14));
blk(sys, LIB.PORT, '-', 'Side', 'Right', 'Position', at(1380,823,30,14));

% control signals: 10 V on one gate, 0 V on the other; a switch is closed when its input is above 0.5
blk(sys, 'simulink/Math Operations/Gain', 'V_gate1', 'Gain', '10', 'Position', at(220,160,40,30));
blk(sys, 'simulink/Sources/Constant', 'one', 'Value', '1', 'Position', at(120,560,30,30));
blk(sys, 'simulink/Math Operations/Add', 'not_gate', 'Inputs', '+-', 'Position', at(170,565,20,40));
blk(sys, 'simulink/Math Operations/Gain', 'V_gate2', 'Gain', '10', 'Position', at(220,570,40,30));
blk(sys, LIB.S2P, 'S2PS_Q1', 'Position', at(300,165,20,20));
blk(sys, LIB.S2P, 'S2PS_Q2', 'Position', at(300,575,20,20));
sig(sys, 'gate_Q1/1', 'V_gate1/1');  sig(sys, 'V_gate1/1', 'S2PS_Q1/1');
sig(sys, 'one/1', 'not_gate/1');     sig(sys, 'gate_Q1/1', 'not_gate/2');
sig(sys, 'not_gate/1', 'V_gate2/1'); sig(sys, 'V_gate2/1', 'S2PS_Q2/1');
blk(sys, LIB.S2P, 'S2PS_open', 'Position', at(740,455,20,20));   sig(sys, 'Zobel_ok/1', 'S2PS_open/1');
blk(sys, LIB.S2P, 'S2PS_short', 'Position', at(690,630,20,20));  sig(sys, 'short/1', 'S2PS_short/1');

% electrical wiring: block, port, block, port  (L1 = LConn(1), R2 = RConn(2))
w = {'V_bus','L1','Q1','R1';             'Q1','R1','+','P'; ...                 % bus
     'Q1','R2','Q2','R1';                'Q1','R2','L_s','L1'; ...              % switch node -> cable
     'L_s','R1','I_T_sense','L1'; ...
     'I_T_sense','R2','C_p','L1';        'C_p','L1','F_open_sw','L2'; ...       % load node
     'C_p','L1','I_L_sense','L1';        'C_p','L1','VS_load','L1'; ...
     'V_bus','R1','Q2','R2';             'Q2','R2','C_p','R1'; ...              % 0 V return
     'C_p','R1','C_Z','R1';              'C_p','R1','R_L','R1'; ...
     'C_p','R1','VS_load','R2';          'C_p','R1','-','P'; ...
     'F_open_sw','R1','I_Z_sense','L1';  'I_Z_sense','R2','R_Z','L1'; ...       % Zobel branch
     'R_Z','R1','C_Z','L1'; ...
     'R_Z','L1','F_short_sw','L2';       'R_Z','R1','F_short_sw','R1'; ...
     'I_L_sense','R2','L_load','L1';     'L_load','R1','R_L','L1'; ...          % load
     'S2PS_Q1','R1','Q1','L1';           'S2PS_Q2','R1','Q2','L1'; ...
     'S2PS_open','R1','F_open_sw','L1';  'S2PS_short','R1','F_short_sw','L1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end

% measurements: physical signal -> Simulink
m = {'V_load', 'VS_load', 'V', 640; 'I_load', 'I_L_sense', 'A', 420; ...
     'I_Zobel', 'I_Z_sense', 'A', 230; 'I_total', 'I_T_sense', 'A', 150};
for j = 1:4
    blk(sys, LIB.P2S, ['PS2S_' m{j,1}], 'Unit', m{j,3}, 'Position', at(1260,m{j,4},30,20));
    wire(sys, m{j,2}, 'R1', ['PS2S_' m{j,1}], 'P');
    blk(sys, 'simulink/Sinks/Out1', [m{j,1} '_out'], 'Position', at(1380,m{j,4}+3,30,14));
    sig(sys, ['PS2S_' m{j,1} '/1'], [m{j,1} '_out/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'RC Zobel network cell (lab 010)';
m.Description = ['A half-bridge feeds an inductive load through a cable. The Zobel branch R_Z + C_Z sits across the load. ' ...
    'Terminal + is the bus, terminal - is the 0 V return. fault_cmd = 1 applies the chosen fault.'];
groups = {'gStage', 'Half-bridge and cable'; 'gLoad', 'Load'; 'gZobel', 'Zobel network'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_bus',      'Bus voltage V_bus [V]',                          '320',  'gStage'
  'f_sw_kHz',   'Switching frequency f_sw [kHz]',                 '50',   'gStage'
  'duty_pct',   'Duty cycle D [%]',                               '50',   'gStage'
  'R_on_mOhm',  'On-resistance of Q1 and Q2 R_on [mOhm]',         '50',   'gStage'
  'L_s_uH',     'Cable inductance L_s [uH]',                      '1',    'gStage'
  'R_p',        'Damping resistance across L_s R_p [Ohm]',        '3000', 'gStage'
  'L_load_uH',  'Load inductance L_load [uH]',                    '25',   'gLoad'
  'R_L',        'Load resistance R_L [Ohm]',                      '50',   'gLoad'
  'C_p_pF',     'Stray capacitance at the load C_p [pF]',         '10',   'gLoad'
  'R_Z',        'Zobel resistor R_Z [Ohm]',                       '50',   'gZobel'
  'C_Z_nF',     'Zobel capacitor C_Z [nF]',                       '10',   'gZobel'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'C_Z open', 'R_Z short'}, ...
    'Value', 'C_Z open', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'T_sw = 1e-3/f_sw_kHz;  R_on = R_on_mOhm*1e-3;  L_s = L_s_uH*1e-6;', ...
  'L_load = L_load_uH*1e-6;  C_p = C_p_pF*1e-12;  C_Z = C_Z_nF*1e-9;', ...
  'F_open_en = double(fault_mode == 2);  F_short_en = double(fault_mode == 3);', ...
  'assert(R_Z > 0 && C_Z_nF > 0, ''R_Z and C_Z must be above 0.'');', ...
  'assert(duty_pct > 0 && duty_pct < 100, ''The duty cycle must be between 0 and 100 %.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, cellPath)
% Hand values from the mask values, next to what each model produced in the last healthy cycle.
p = @(name) str2double(get_param(cellPath, name));
V = p('V_bus');  T = 1e-3/p('f_sw_kHz');  L = p('L_load_uH')*1e-6;  RL = p('R_L');  RZ = p('R_Z');
Ls = p('L_s_uH')*1e-6;  Rp = p('R_p');  Cp = p('C_p_pF')*1e-12;  CZ = p('C_Z_nF')*1e-9;
matched = abs(CZ*RL^2/L - 1) < 0.02 && abs(RZ/RL - 1) < 0.02;     % the short hand formulas need a matched load
tau = RZ*CZ;  taus = Ls/RL;
hand = nan(6, 1);
hand(2) = V/RL;
if matched
    tpk = log(tau/taus)/(1/taus - 1/tau);          % time of the Zobel current peak
    hand([1 3 4 5]) = [V; V*CZ/(tau - taus)*(exp(-tpk/tau) - exp(-tpk/taus)); V/RL; CZ*V^2/T*tau/(tau + taus)];
end
if strcmp(get_param(cellPath, 'fault_mode'), 'C_Z open')
    Z0 = sqrt(L*Ls/(L + Ls)/Cp);
    hand(6) = V*L/(L + Ls)*(1 + exp(-pi*Z0/(2*Rp)));   % ringing peak, with the loss in R_p
end

t = ts.Time;  d = squeeze(ts.Data);  if size(d,1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu,:);
r.t = t;  r.V_load = d(:,1:2);  r.I_load = d(:,3:4);  r.I_Zobel = d(:,5:6);  r.I_total = d(:,7:8);
t0  = floor(t_fault/T + 1e-9)*T;                   % the fault comes after this turn-on
ok  = t >= t0 - T & t < t0;  bad = t >= t_fault;
at  = @(x, tx) x(find(t < tx - 1e-12, 1, 'last'));
meas = zeros(6, 2);
for k = 1:2                                        % 1 = behavioral, 2 = Simscape
    v = r.V_load(:,k);  i = r.I_Zobel(:,k);
    meas(:,k) = [max(v(ok)); max(r.I_load(ok,k)); max(i(ok)); at(r.I_total(:,k), t0 - T + 0.5e-6); ...
        trapz(t(ok), i(ok).^2)*RZ/T; max(v(bad))];
end
names = {'peak of V_load [V]'; 'highest load current [A]'; 'peak Zobel current [A]'; ...
         'total current after 0.5 us [A]'; 'average power in R_Z [W]'; 'peak V_load after the fault [V]'};
r.table = table(names, hand, meas(:,1), meas(:,2), 'VariableNames', {'quantity', 'hand', 'behavioral', 'Simscape'});
r.rms_diff_pct = 100*sqrt(trapz(t, diff(r.V_load, 1, 2).^2)/t(end))/V;

fprintf('\nLab 010 RC Zobel network: hand values against the two models\n');
fprintf('%-32s %9s %12s %9s\n', 'quantity', 'hand', 'behavioral', 'Simscape');
for k = 1:numel(names), fprintf('%-32s %9.2f %12.2f %9.2f\n', names{k}, hand(k), meas(k,1), meas(k,2)); end
fprintf('V_load rms difference between the models: %.3f %% of V_bus\n', r.rms_diff_pct);
if r.rms_diff_pct > 1
    warning('Circuit010:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.V_load, r.I_load, r.I_Zobel, r.I_total};
label = {'CH1 V_{load} (V)', 'CH2 I_{load} (A)', 'CH3 I_{Zobel} (A)', 'CH4 I_{total} (A)'};
t1 = 15e-6;  tg = (t1:2e-9:r.t(end)).';            % even grid for all channels
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, tg*1e6, interp1(r.t, data{k}, tg), 'LineWidth', 1.1);
    h(2).LineStyle = '--';
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [t1 r.t(end)]*1e6);  xline(ax, t_fault*1e6, ':', 'fault');
    if k == 1, legend(ax, h, {'Behavioral', 'Simscape'}, 'Location', 'northwest', 'Orientation', 'horizontal'); end
end
xlabel(tl, 'Time (\mus)');
title(tl, sprintf('Lab 010 RC Zobel network: healthy to %g \\mus, then %s', t_fault*1e6, ...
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
