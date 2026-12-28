function r = build_PFC_G1_PowerFactor_Harmonics()
%BUILD_PFC_G1_POWERFACTOR_HARMONICS  Rectifier with a mains choke, 230 V AC, 200 W.
%   Creates PFC_G1_PowerFactor_Harmonics.slx next to this file, runs it, prints both models next
%   to each other, saves PFC_G1_PowerFactor_Harmonics_waveforms.png and opens a 4-channel Scope.
%
%   The masked block Rectifier_Cell holds two models of circuit D of the guide:
%     Behavioral_Simulink : two equations, one for the choke and one for the bulk capacitor
%     Physical_Simscape   : Simscape Electrical diodes, choke, capacitor and constant-power load
%   The Scope overlays them, so a mistake shows up as two different traces.
%   To build it by mouse, step by step, follow PFC_G1_PowerFactor_Harmonics_HandsOn_RevA.pdf.
%
%   Needs Simulink, Simscape and Simscape Electrical (tested in R2026b).
%   Re-running overwrites the .slx.

mdl     = 'PFC_G1_PowerFactor_Harmonics';
here    = fileparts(mfilename('fullpath'));
t_fault = 0.2;       % fault_cmd steps 0 -> 1 here, at a zero crossing of the line
t_stop  = 0.4;

load_system('simulink'); load_system('ee_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');   % the old .slx is about to be overwritten
new_system(mdl);
warning(ws);

cell_ = [mdl '/Rectifier_Cell'];
add_block('built-in/Subsystem', cell_, 'Position', [220 80 400 400]);
buildBehavioral([cell_ '/Behavioral_Simulink']);
buildPhysical([cell_ '/Physical_Simscape']);
blk(cell_, 'simulink/Sources/In1', 'fault_cmd', at(40, 200, 30, 14));
set_param([cell_ '/Behavioral_Simulink'], 'Position', at(200, 60, 180, 120));
set_param([cell_ '/Physical_Simscape'], 'Position', at(200, 260, 180, 120));
models = {'Behavioral_Simulink', 'Physical_Simscape'};  suffix = {'_beh', '_ee'};
names = {'v_ac', 'i_line', 'V_bus', 'PF'};
for k = 1:2, sig(cell_, 'fault_cmd/1', [models{k} '/1']); end
for j = 1:4
    for k = 1:2
        blk(cell_, 'simulink/Sinks/Out1', [names{j} suffix{k}], at(500, 40 + 200*(k-1) + 32*j, 30, 14));
        set_param([cell_ '/' names{j} suffix{k}], 'Port', num2str(2*j - 2 + k));
        sig(cell_, sprintf('%s/%d', models{k}, j), [names{j} suffix{k} '/1']);
    end
end
createMask(cell_);

%% top level: fault step, scope, log
blk(mdl, 'simulink/Sources/Step', 'Fault_Step', at(80, 225, 40, 30), 'Time', num2str(t_fault), 'SampleTime', '0');
sig(mdl, 'Fault_Step/1', 'Rectifier_Cell/1');
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', at(640, 90, 50, 300));
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
for k = 1:4
    m = sprintf('Mux_%d', k);
    blk(mdl, 'simulink/Signal Routing/Mux', m, at(540, 75*k + 20, 5, 40), 'Inputs', '2');
    a = sig(mdl, sprintf('Rectifier_Cell/%d', 2*k), [m '/1']);      % Simscape first, the equations on top
    b = sig(mdl, sprintf('Rectifier_Cell/%d', 2*k-1), [m '/2']);
    set_param(a, 'Name', 'Simscape');  set_param(b, 'Name', 'Equations');
    sig(mdl, [m '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', at(540, 480, 5, 130), 'Inputs', '8');
for k = 1:8, sig(mdl, sprintf('Rectifier_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', at(600, 530, 80, 30), 'VariableName', 'rect', 'SaveFormat', 'Timeseries');
sig(mdl, 'Mux_log/1', 'Log/1');
set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '20e-6', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on');
titles = {'CH1  v_ac', 'CH2  i_line', 'CH3  V_bus', 'CH4  power factor'};  units = {'V', 'A', 'V', ''};
cfg.TimeSpan = num2str(t_stop);
cfg.OpenAtSimulationStart = true;
cfg.AxesScaling = 'Auto';
for k = 1:4
    cfg.ActiveDisplay = k;
    cfg.Title = titles{k};  cfg.YLabel = units{k};  cfg.ShowGrid = true;  cfg.ShowLegend = true;
end
save_system(mdl, fullfile(here, [mdl '.slx']));
open_system(mdl);

%% simulate, compare, plot
modes = {'Bridge diode open', 'Bulk capacitor dried out'};  r = struct();
for k = 2:-1:1                                    % the default fault runs last and stays on the Scope
    set_param(cell_, 'fault_mode', modes{k});
    out = sim(mdl);
    r = evaluate(out.rect, t_fault, modes{k});
end
plotWaveforms(r, t_fault, modes{1}, fullfile(here, [mdl '_waveforms.png']));
save_system(mdl, fullfile(here, [mdl '.slx']));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildBehavioral(sys)
% Two states: choke current i (never below zero) and bulk capacitor voltage V_bus.
%   L di/dt = v_rect - V_bus - 2 V_f - R i,   C dV_bus/dt = i - P_o/V_bus
%   Diode open: v_rect = 0 in the positive half wave.  Capacitor dried out: C falls to C_left of its value.
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  X = [M 'Product'];  K = 'simulink/Sources/Constant';
IN = 'simulink/Continuous/Integrator';  SAT = 'simulink/Discontinuities/Saturation';
add('simulink/Sources/In1', 'fault', at(40, 263, 30, 14));
add('simulink/Sources/Sine Wave', 'v_line', at(40, 65, 40, 30), 'Amplitude', 'V_ac*sqrt(2)', 'Frequency', '2*pi*f_line');
add([M 'Abs'], 'abs_v', at(150, 65, 30, 30));
add(SAT, 'positive', at(150, 150, 30, 30), 'UpperLimit', 'inf', 'LowerLimit', '0');
add(G,   'open', at(120, 255, 60, 30), 'Gain', 'F_open_en');
add(X,   'missing', at(240, 160, 30, 40));
add(A,   'v_rect', at(310, 65, 20, 70), 'Inputs', '+-');
add(K,   'two_Vf', at(310, 190, 50, 30), 'Value', '2*V_f');
add(A,   'v_choke', at(420, 70, 20, 170), 'Inputs', '+---');
add(G,   'by_L', at(480, 140, 50, 30), 'Gain', '1/L');
add(IN,  'i', at(570, 135, 40, 40), 'LimitOutput', 'on', 'UpperSaturationLimit', 'inf', 'LowerSaturationLimit', '0');
add(G,   'R_i', at(570, 230, 60, 30), 'Gain', 'R_L + 2*R_d', 'Orientation', 'left');
add(A,   'i_cap', at(690, 145, 20, 70), 'Inputs', '+-');
add(G,   'aged', at(560, 330, 80, 30), 'Gain', 'F_age_en*(1/C_left - 1)');
add(K,   'one', at(600, 390, 30, 30), 'Value', '1');
add(A,   'factor', at(690, 335, 20, 80));
add(X,   'i_eff', at(760, 165, 30, 50));
add(G,   'by_C', at(830, 175, 50, 30), 'Gain', '1/C');
add(IN,  'V_bus', at(920, 175, 30, 30), 'InitialCondition', 'V_start');
add(K,   'P_load', at(920, 270, 40, 30), 'Value', 'P_o');
add(X,   'i_load', at(830, 275, 30, 50), 'Inputs', '*/', 'Orientation', 'left');
add([M 'Sign'], 'sign_v', at(690, 40, 30, 30));
add(X,   'i_line', at(860, 45, 30, 50));
c = {'v_line','abs_v/1'; 'v_line','positive/1'; 'positive','missing/1'; 'fault','open/1'; 'open','missing/2'; 'abs_v','v_rect/1'; ...
     'missing','v_rect/2'; 'v_rect','v_choke/1'; 'V_bus','v_choke/2'; 'two_Vf','v_choke/3'; 'R_i','v_choke/4'; 'v_choke','by_L/1'; ...
     'by_L','i/1'; 'i','R_i/1'; 'i','i_cap/1'; 'i_load','i_cap/2'; 'fault','aged/1'; 'aged','factor/1'; 'one','factor/2'; ...
     'i_cap','i_eff/1'; 'factor','i_eff/2'; 'i_eff','by_C/1'; 'by_C','V_bus/1'; 'P_load','i_load/1'; 'V_bus','i_load/2'; ...
     'v_line','sign_v/1'; 'sign_v','i_line/1'; 'i','i_line/2'};
for j = 1:size(c, 1), sig(sys, [c{j,1} '/1'], c{j,2}); end
powerFactor(sys, 'v_line/1', 'i_line/1', 480);
o = {'v_ac_out', 'v_line/1'; 'i_line_out', 'i_line/1'; 'V_bus_out', 'V_bus/1'; 'PF_out', 'PF/1'};
for j = 1:4
    add('simulink/Sinks/Out1', o{j,1}, at(1100, 480 + 50*j, 30, 14));
    sig(sys, o{j,2}, [o{j,1} '/1']);
end
end

% ------------------------------------------------------------------------
function buildPhysical(sys)
% Circuit D of the guide. New here: a switch in series with diode D1, and the bulk capacitor in two parts,
% the larger one behind a switch. fault_cmd operates them.
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
NL = newline;
IM = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];  VM = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];  CAP = 'ee_lib/Passive/Capacitor';
SPST = 'ee_lib/Switches & Breakers/SPST Switch';  S2P = 'nesl_utility/Simulink-PS Converter';  P2S = 'nesl_utility/PS-Simulink Converter';
G = 'simulink/Math Operations/Gain';  A = 'simulink/Math Operations/Add';  K = 'simulink/Sources/Constant';
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';
sw = {'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5'};
d  = {'Orientation', 'up', 'Vf', 'V_f', 'Ron', 'R_d'};
ic = {'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_start'};
add('ee_lib/Sources/Voltage Source', 'V_ac', at(60, 230, 40, 40), 'Orientation', 'down', 'ac_voltage', 'V_ac*sqrt(2)', 'ac_frequency', 'f_line');
add(VM, 'V_meter', at(140, 225, 40, 50));
add(IM, 'I_meter', at(210, 165, 40, 40));
add('ee_lib/Passive/Inductor', 'Choke', at(300, 175, 50, 20), 'l', 'L', 'r', 'R_L');
add(SPST, 'D1_switch', at(400, 110, 40, 40), 'Orientation', 'up', sw{:});
add(DIO, 'D1', at(410, 40, 20, 30), d{:});   add(DIO, 'D2', at(520, 40, 20, 30), d{:});
add(DIO, 'D3', at(410, 330, 20, 30), d{:});  add(DIO, 'D4', at(520, 330, 20, 30), d{:});
add(CAP, 'C_rest', at(640, 180, 20, 40), 'Orientation', 'down', 'c', 'C*C_left', 'r', 'ESR', ic{:});
add(SPST, 'C_switch', at(740, 110, 40, 40), 'Orientation', 'down', sw{:});
add(CAP, 'C_lost', at(750, 200, 20, 40), 'Orientation', 'down', 'c', 'C*(1 - C_left)', 'r', 'ESR', ic{:});
add('ee_lib/Passive/Constant Power Load', 'Load', at(870, 180, 30, 40), 'Orientation', 'down', 'consumed_power', 'P_o');
add(VM, 'V_bus_meter', at(970, 175, 40, 50));
add(['ee_lib/Connectors &' NL 'References/Electrical Reference'], 'GND', at(65, 400, 30, 30));
add('nesl_utility/Solver Configuration', 'Solver', at(130, 400, 60, 30));
w = {'V_ac','L1','I_meter','L1'; 'I_meter','R2','Choke','L1'; 'Choke','R1','D1_switch','L2'; 'D1_switch','R1','D1','L1'; ...
     'Choke','R1','D3','R1'; 'V_ac','R1','D2','L1'; 'D2','L1','D4','R1'; 'D1','R1','D2','R1'; 'D3','L1','D4','L1'; ...
     'D2','R1','C_rest','L1'; 'C_rest','L1','C_switch','L2'; 'C_switch','R1','C_lost','L1'; 'C_switch','L2','Load','L1'; ...
     'D4','L1','C_rest','R1'; 'C_rest','R1','C_lost','R1'; 'C_lost','R1','Load','R1'; 'Load','L1','V_bus_meter','L1'; ...
     'Load','R1','V_bus_meter','R2'; 'V_ac','L1','V_meter','L1'; 'V_ac','R1','V_meter','R2'; 'V_ac','R1','GND','L1'; 'V_ac','R1','Solver','R1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end
m = {'v', 'V_meter', 'V', 220, 300;  'i', 'I_meter', 'A', 280, 110;  'vo', 'V_bus_meter', 'V', 1050, 260};
for j = 1:3
    add(P2S, ['PS_' m{j,1}], at(m{j,4}, m{j,5}, 30, 20), 'Unit', m{j,3});
    add(GO, ['To_' m{j,1}], at(m{j,4} + 60, m{j,5} - 2, 50, 24), 'GotoTag', m{j,1});
    wire(sys, m{j,2}, 'R1', ['PS_' m{j,1}], 'L1');
    sig(sys, ['PS_' m{j,1} '/1'], ['To_' m{j,1} '/1']);
end
% faults: 1 = switch closed
add('simulink/Sources/In1', 'fault', at(40, 563, 30, 14));
add(K, 'one', at(130, 610, 30, 30), 'Value', '1');
f = {'open', 'F_open_en', 'D1_switch', 520, 330, 120;  'aged', 'F_age_en', 'C_switch', 680, 660, 120};
for j = 1:2
    n = f{j,1};  y = f{j,4};
    add(G, n, at(130, y, 60, 30), 'Gain', f{j,2});
    add(A, ['keep_' n], at(230, y, 20, 60), 'Inputs', '-+');
    add(GO, ['To_' n], at(290, y + 18, 60, 24), 'GotoTag', n);
    add(FR, ['At_' n], at(f{j,5} - 70, f{j,6} - 90*(j == 2), 50, 24), 'GotoTag', n);
    add(S2P, ['S2PS_' n], at(f{j,5} + 10, f{j,6} + 2 - 90*(j == 2), 20, 20));
    sig(sys, 'fault/1', [n '/1']);  sig(sys, [n '/1'], ['keep_' n '/1']);  sig(sys, 'one/1', ['keep_' n '/2']);
    sig(sys, ['keep_' n '/1'], ['To_' n '/1']);  sig(sys, ['At_' n '/1'], ['S2PS_' n '/1']);
    wire(sys, ['S2PS_' n], 'R1', f{j,3}, 'L1');
end
add(FR, 'M_v', at(480, 495, 50, 24), 'GotoTag', 'v');  add(FR, 'M_i', at(480, 555, 50, 24), 'GotoTag', 'i');
add(FR, 'M_vo', at(1000, 625, 50, 24), 'GotoTag', 'vo');
powerFactor(sys, 'M_v/1', 'M_i/1', 480);
o = {'v_ac_out', 'M_v/1'; 'i_line_out', 'M_i/1'; 'V_bus_out', 'M_vo/1'; 'PF_out', 'PF/1'};
for j = 1:4
    add('simulink/Sinks/Out1', o{j,1}, at(1100, 480 + 50*j, 30, 14));
    sig(sys, o{j,2}, [o{j,1} '/1']);
end
end

% ------------------------------------------------------------------------
function powerFactor(sys, v, i, y)
% Power factor of the last line cycle: mean(v i) / (V_ac * rms(i)).
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';
add([M 'Product'], 'p', at(580, y + 10, 30, 40));  add([M 'Product'], 'i_sq', at(580, y + 80, 30, 40));
add('simulink/Signal Routing/Mux', 'both', at(640, y + 10, 5, 110), 'Inputs', '2');
add('simulink/Continuous/Integrator', 'Area', at(680, y + 50, 30, 30));
add('simulink/Continuous/Transport Delay', 'Cycle_ago', at(730, y + 100, 40, 30), 'DelayTime', '1/f_line', 'BufferSize', '16384');
add([M 'Add'], 'One_cycle', at(800, y + 50, 20, 80), 'Inputs', '+-');
add([M 'Gain'], 'by_T', at(840, y + 75, 50, 30), 'Gain', 'f_line');
add('simulink/Signal Routing/Demux', 'split', at(915, y + 45, 5, 90), 'Outputs', '2');
add('simulink/Discontinuities/Saturation', 'floor', at(940, y + 110, 25, 25), 'UpperLimit', 'inf', 'LowerLimit', '1e-6');
add([M 'Sqrt'], 'I_rms', at(980, y + 108, 30, 30));
add([M 'Gain'], 'by_V', at(940, y + 50, 40, 30), 'Gain', '1/V_ac');
add([M 'Product'], 'PF', at(1040, y + 55, 30, 50), 'Inputs', '*/');
c = {v,'p/1'; i,'p/2'; i,'i_sq/1'; i,'i_sq/2'; 'p/1','both/1'; 'i_sq/1','both/2'; 'both/1','Area/1'; 'Area/1','One_cycle/1'; ...
     'Area/1','Cycle_ago/1'; 'Cycle_ago/1','One_cycle/2'; 'One_cycle/1','by_T/1'; 'by_T/1','split/1'; 'split/1','by_V/1'; ...
     'split/2','floor/1'; 'floor/1','I_rms/1'; 'by_V/1','PF/1'; 'I_rms/1','PF/2'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Rectifier with mains choke';
m.Description = ['Diode bridge with a choke on the mains side, a bulk capacitor and a constant-power load, as two equations ' ...
    'and as a Simscape circuit. Set the choke to a small value to get a plain rectifier. fault_cmd = 1 applies the chosen fault.'];
groups = {'gLine', 'Line and load'; 'gParts', 'Choke, bridge and capacitor'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_ac',         'Line voltage V_ac [V rms]',                     '230',   'gLine'
  'f_line',       'Line frequency f_line [Hz]',                    '50',    'gLine'
  'P_o',          'Load power P_o [W]',                            '200',   'gLine'
  'L_mH',         'Choke L [mH]',                                  '40',    'gParts'
  'R_L',          'Choke resistance R_L [Ohm]',                    '1.5',   'gParts'
  'V_f',          'Diode forward voltage V_f [V]',                 '0.8',   'gParts'
  'R_d_mOhm',     'Diode on-resistance R_d [mOhm]',                '50',    'gParts'
  'C_uF',         'Bulk capacitor C [uF]',                         '220',   'gParts'
  'ESR_mOhm',     'Series resistance of each capacitor part [mOhm]', '100', 'gParts'
  'C_left_pct',   'Fault: capacitance left after ageing [%]',      '25',    'gFault'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'Bridge diode open', 'Bulk capacitor dried out'}, ...
    'Value', 'Bridge diode open', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'L = L_mH*1e-3;  R_d = R_d_mOhm*1e-3;  C = C_uF*1e-6;  ESR = ESR_mOhm*1e-3;', ...
  'C_left = C_left_pct/100;  V_start = 0.9*V_ac*sqrt(2);', ...
  'F_open_en = double(fault_mode == 2);  F_age_en = double(fault_mode == 3);', ...
  'assert(L > 0, ''The equations need a choke. For a plain rectifier type a small value, such as 1 mH.'');', ...
  'assert(C_left > 0 && C_left < 1, ''The capacitance left must be between 0 and 100 %.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, mode)
Tl = 0.02;  t = ts.Time;  d = squeeze(ts.Data);  if size(d, 1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu, :);
r.t = t;  r.v = d(:, 1:2);  r.i = d(:, 3:4);  r.vo = d(:, 5:6);  r.PF = d(:, 7:8);
win = [t_fault, t(end)];  meas = zeros(4, 4);
for q = 1:2
    k = t >= win(q) - Tl & t < win(q);
    for j = 1:2
        meas(:, 2*q - 2 + j) = [sqrt(trapz(t(k), r.i(k, j).^2)/(max(t(k)) - min(t(k)))); max(abs(r.i(k, j))); r.PF(find(k, 1, 'last'), j); min(r.vo(k, j))];
    end
end
names = {'line current [A rms]'; 'highest line current [A]'; 'power factor'; 'lowest bus voltage [V]'};
fprintf('\n%-28s %21s   %s\n%-28s %10s %10s   %10s %10s\n', 'Rectifier with choke', 'healthy', mode, '', 'equations', 'Simscape', 'equations', 'Simscape');
for j = 1:4, fprintf('%-28s %10.3f %10.3f   %10.3f %10.3f\n', names{j}, meas(j, :)); end
r.table = array2table(meas, 'RowNames', names, 'VariableNames', {'eq_healthy', 'ee_healthy', 'eq_fault', 'ee_fault'});
k = t >= 0.1;
r.rms_diff_pct = 100*sqrt(trapz(t(k), (r.vo(k, 1) - r.vo(k, 2)).^2)/(t(end) - 0.1))/mean(r.vo(k, 2));
fprintf('Bus voltage, rms difference between the models from 100 ms on: %.2f %%\n', r.rms_diff_pct);
if r.rms_diff_pct > 1
    warning('PFC:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.v, r.i, r.vo, r.PF};
label = {'CH1 v_{ac} (V)', 'CH2 i_{line} (A)', 'CH3 V_{bus} (V)', 'CH4 power factor'};
tg = (0.12:2e-5:0.32).';
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, tg*1e3, interp1(r.t, data{k}(:, 2), tg), tg*1e3, interp1(r.t, data{k}(:, 1), tg), '--', 'LineWidth', 1.1);
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [tg(1) tg(end)]*1e3);  xline(ax, t_fault*1e3, ':', 'fault');
    if k == 1, lg = legend(ax, h, {'Simscape', 'Equations'}, 'Orientation', 'horizontal');  lg.Layout.Tile = 'north'; end
end
xlabel(tl, 'Time (ms)');
title(tl, sprintf('Rectifier with a 40 mH choke, 200 W: healthy to %g ms, then "%s"', t_fault*1e3, fault_name), 'Interpreter', 'none');
exportgraphics(fig, file, 'Resolution', 150);
close(fig);
end

% ------------------------------------------------------------------------
function p = at(x, y, w, h)
p = [x y x+w y+h];
end

function blk(sys, lib, name, p, varargin)
add_block(lib, [sys '/' name], 'Position', p, varargin{:});
end

function h = sig(sys, from, to)
h = add_line(sys, from, to, 'autorouting', 'smart');
end

function wire(sys, a, ka, b, kb)
% Physical connection. Port keys: L1, R2, ... (LConn or RConn, with its number).
add_line(sys, pport([sys '/' a], ka), pport([sys '/' b], kb), 'autorouting', 'smart');
end

function h = pport(block, key)
ph = get_param(block, 'PortHandles');
h = ph.([key(1) 'Conn'])(str2double(key(2:end)));
end
