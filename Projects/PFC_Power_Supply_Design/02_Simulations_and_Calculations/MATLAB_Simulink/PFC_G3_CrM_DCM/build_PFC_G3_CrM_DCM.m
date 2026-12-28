function r = build_PFC_G3_CrM_DCM()
%BUILD_PFC_G3_CRM_DCM  150 W boost PFC in critical, discontinuous or mixed conduction, 230 V AC to 400 V DC.
%   Creates PFC_G3_CrM_DCM.slx next to this file, runs it in all three modes, prints both models next to each other,
%   saves PFC_G3_CrM_DCM_waveforms.png and opens a 4-channel Scope.
%
%   The masked block CrM_DCM_PFC_Cell holds two models of the same converter:
%     Behavioral_Simulink : power balance of the bus capacitor, no switching
%     Physical_Simscape   : Simscape Electrical bridge, choke, MOSFET, diode, capacitor, every switching cycle
%   Both use the same voltage loop and feed-forward. The Scope overlays them. The mask has a menu for the mode:
%     critical conduction (constant on-time, start at zero current), discontinuous (fixed clock) or mixed mode.
%   To build it by mouse, step by step, follow PFC_G3_CrM_DCM_HandsOn_RevA.pdf.
%
%   Needs Simulink, Simscape and Simscape Electrical (tested in R2026b). The four runs take a few minutes.
%   Re-running overwrites the .slx.

mdl     = 'PFC_G3_CrM_DCM';
here    = fileparts(mfilename('fullpath'));
t_fault = 0.04;      % fault_cmd is 1 for 20 ms from here, a zero crossing of the line
t_stop  = 0.14;

load_system('simulink'); load_system('ee_lib'); load_system('fl_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');   % the old .slx is about to be overwritten
new_system(mdl);
warning(ws);

cell_ = [mdl '/CrM_DCM_PFC_Cell'];
add_block('built-in/Subsystem', cell_, 'Position', [220 80 400 400]);
buildBehavioral([cell_ '/Behavioral_Simulink']);
buildPhysical([cell_ '/Physical_Simscape']);
blk(cell_, 'simulink/Sources/In1', 'fault_cmd', at(40, 200, 30, 14));
set_param([cell_ '/Behavioral_Simulink'], 'Position', at(200, 60, 180, 120));
set_param([cell_ '/Physical_Simscape'], 'Position', at(200, 260, 180, 120));
models = {'Behavioral_Simulink', 'Physical_Simscape'};  suffix = {'_beh', '_ee'};
names = {'v_ac', 'i_choke', 'V_bus', 'V_ea'};
for k = 1:2, sig(cell_, 'fault_cmd/1', [models{k} '/1']); end
for j = 1:4
    for k = 1:2
        blk(cell_, 'simulink/Sinks/Out1', [names{j} suffix{k}], at(500, 40 + 200*(k-1) + 32*j, 30, 14));
        set_param([cell_ '/' names{j} suffix{k}], 'Port', num2str(2*j - 2 + k));
        sig(cell_, sprintf('%s/%d', models{k}, j), [names{j} suffix{k} '/1']);
    end
end
blk(cell_, 'simulink/Sinks/Out1', 'gate_ee', at(500, 420, 30, 14));
sig(cell_, 'Physical_Simscape/5', 'gate_ee/1');
createMask(cell_);

%% top level: 20 ms fault pulse, scope, log
blk(mdl, 'simulink/Sources/Pulse Generator', 'Fault_Pulse', at(80, 225, 40, 30), 'Period', '1', 'PulseWidth', '2', 'PhaseDelay', num2str(t_fault));
sig(mdl, 'Fault_Pulse/1', 'CrM_DCM_PFC_Cell/1');
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', at(640, 90, 50, 300));
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
for k = 1:4
    m = sprintf('Mux_%d', k);
    blk(mdl, 'simulink/Signal Routing/Mux', m, at(540, 75*k + 20, 5, 40), 'Inputs', '2');
    a = sig(mdl, sprintf('CrM_DCM_PFC_Cell/%d', 2*k), [m '/1']);      % Simscape first, the equations on top
    b = sig(mdl, sprintf('CrM_DCM_PFC_Cell/%d', 2*k-1), [m '/2']);
    set_param(a, 'Name', 'Simscape');  set_param(b, 'Name', 'Equations');
    sig(mdl, [m '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', at(540, 480, 5, 145), 'Inputs', '9');
for k = 1:9, sig(mdl, sprintf('CrM_DCM_PFC_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', at(600, 530, 80, 30), 'VariableName', 'crm', 'SaveFormat', 'Timeseries');
sig(mdl, 'Mux_log/1', 'Log/1');
set_param(mdl, 'Solver', 'ode23t', 'StopTime', num2str(t_stop), 'MaxStep', '1e-6', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on');
titles = {'CH1  v_ac', 'CH2  i_choke', 'CH3  V_bus', 'CH4  V_ea'};  units = {'V', 'A', 'V', 'V'};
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
modes = {'Critical (CrM)', 'Discontinuous (DCM)', 'Mixed (CCM and CrM)'};  r = struct();
job = {1, 'Load drops'; 2, 'Mains lost'; 3, 'Mains lost'; 1, 'Mains lost'};
for k = 1:4                                       % the default mode and fault run last and stay on the Scope
    set_param(cell_, 'cond_mode', modes{job{k,1}}, 'fault_mode', job{k,2});
    out = sim(mdl);
    r = evaluate(out.crm, t_fault, [modes{job{k,1}} ', ' job{k,2}]);
end
plotWaveforms(r, t_fault, 'Mains lost', fullfile(here, [mdl '_waveforms.png']));
save_system(mdl, fullfile(here, [mdl '.slx']));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildBehavioral(sys)
% All three modes give the same average choke current, g*|v|. So one set of equations serves them all.
% The triangles make the rms value higher than the average: factor 4/3 in the resistances.
%   C V dV/dt = i (|v| (1 - V_D/V_o) - 2 V_f - R_s i) - P_load,   R_s = 2 R_d + R_L + R_on d_avg
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  X = [M 'Product'];  K = 'simulink/Sources/Constant';
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  IN = 'simulink/Continuous/Integrator';
mains(sys);
voltageLoop(sys, 300);
y = 660;
add(FR, 'P_v', at(40, y + 3, 50, 24), 'GotoTag', 'v');  add([M 'Abs'], 'abs_v', at(120, y, 30, 30));
add(FR, 'P_g', at(40, y + 63, 50, 24), 'GotoTag', 'g');
add(X, 'i_want', at(200, y + 30, 30, 50));
add('simulink/Discontinuities/Saturation', 'I_limit', at(260, y + 40, 30, 30), 'UpperLimit', 'I_lim/2', 'LowerLimit', '0');
add(G, 'boost_diode', at(200, y - 40, 80, 30), 'Gain', '1 - V_D/V_o');
add(K, 'two_Vf', at(330, y - 10, 50, 30), 'Value', '2*V_f');
add(G, 'R_s', at(330, y + 95, 50, 30), 'Gain', 'R_s');
add(A, 'v_left', at(420, y - 40, 20, 170), 'Inputs', '+--');
add(X, 'p_bus', at(490, y + 35, 30, 50));
add(K, 'P_full', at(40, y + 200, 50, 30), 'Value', 'P_o');
add(G, 'less', at(120, y + 260, 110, 30), 'Gain', 'F_load_en*P_o*(1 - P_low)');
add('simulink/Sources/In1', 'fault', at(40, y + 268, 30, 14));
add(A, 'P_load', at(270, y + 200, 20, 90), 'Inputs', '+-');
add(A, 'p_C', at(570, y + 40, 20, 90), 'Inputs', '+-');
add(X, 'i_C', at(630, y + 70, 30, 60), 'Inputs', '*/');
add(G, 'by_C', at(690, y + 85, 50, 30), 'Gain', '1/C');
add(IN, 'V_bus', at(780, y + 85, 30, 30), 'InitialCondition', 'V_o');
add(GO, 'To_vo', at(870, y + 88, 50, 24), 'GotoTag', 'vo');
c = {'P_v/1','abs_v/1'; 'abs_v/1','i_want/1'; 'P_g/1','i_want/2'; 'i_want/1','I_limit/1'; 'abs_v/1','boost_diode/1'; 'boost_diode/1','v_left/1'; ...
     'two_Vf/1','v_left/2'; 'I_limit/1','R_s/1'; 'R_s/1','v_left/3'; 'v_left/1','p_bus/1'; 'I_limit/1','p_bus/2'; 'p_bus/1','p_C/1'; ...
     'P_full/1','P_load/1'; 'fault/1','less/1'; 'less/1','P_load/2'; 'P_load/1','p_C/2'; 'p_C/1','i_C/1'; 'V_bus/1','i_C/2'; ...
     'i_C/1','by_C/1'; 'by_C/1','V_bus/1'; 'V_bus/1','To_vo/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
sig(sys, 'fault/1', 'lost/1');
outputs(sys, 'I_limit/1', 1100);
end

% ------------------------------------------------------------------------
function buildPhysical(sys)
% The circuit of the guide. New here: a menu for the mode, and a second load behind a switch.
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
NL = newline;
IM = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];  VM = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];  CPL = 'ee_lib/Passive/Constant Power Load';
MOS = find_system(['ee_lib/Semiconductors &' NL 'Converters'], 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^MOSFET\s*\(Ideal');
S2P = 'nesl_utility/Simulink-PS Converter';  P2S = 'nesl_utility/PS-Simulink Converter';
M = 'simulink/Math Operations/';  G = [M 'Gain'];  A = [M 'Add'];  K = 'simulink/Sources/Constant';  X = [M 'Product'];
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  SAT = 'simulink/Discontinuities/Saturation';
RL = 'simulink/Discontinuities/Relay';  IN = 'simulink/Continuous/Integrator';
mains(sys);
add('simulink/Sources/In1', 'fault', at(40, 148, 30, 14));
sig(sys, 'fault/1', 'lost/1');
voltageLoop(sys, 300);

% power stage
x = 1250;
add(FR, 'At_v', at(x - 120, 198, 50, 24), 'GotoTag', 'v');  add(S2P, 'S2PS_v', at(x - 40, 200, 20, 20), 'Unit', 'V');
add('fl_lib/Electrical/Electrical Sources/Controlled Voltage Source', 'V_ac', at(x + 20, 190, 40, 40));
d  = {'Orientation', 'up', 'Vf', 'V_f', 'Ron', 'R_d'};
xy = [180 120; 270 120; 180 290; 270 290];
for k = 1:4, add(DIO, sprintf('D%d', k), at(x + xy(k, 1), xy(k, 2), 30, 30), d{:}); end
add('ee_lib/Passive/Inductor', 'L1', at(x + 340, 70, 50, 20), 'l', 'L', 'r', 'R_L');
add(IM, 'I_L', at(x + 430, 60, 40, 40));
add(MOS{1}, 'Q1', at(x + 560, 200, 40, 50), 'Rds', 'R_on', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add(DIO, 'D5', at(x + 630, 72, 30, 30), 'Vf', 'V_D', 'Ron', 'R_bd');
add('ee_lib/Passive/Capacitor', 'C_bus', at(x + 720, 200, 20, 40), 'Orientation', 'down', 'c', 'C', 'r', 'ESR', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_o');
add(CPL, 'Load_stays', at(x + 800, 200, 20, 40), 'Orientation', 'down', 'consumed_power', 'P_o*P_low');
add('ee_lib/Switches & Breakers/SPST Switch', 'S_load', at(x + 890, 130, 40, 40), 'Orientation', 'down', 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
add(CPL, 'Load_drops', at(x + 900, 215, 20, 40), 'Orientation', 'down', 'consumed_power', 'P_o*(1 - P_low)', 'min_supply_voltage', '20');
add(VM, 'V_meter', at(x + 1000, 195, 40, 50));
add(['ee_lib/Connectors &' NL 'References/Electrical Reference'], 'GND', at(x + 715, 380, 30, 30));
add('nesl_utility/Solver Configuration', 'Solver', at(x + 790, 380, 60, 30));
add(FR, 'At_q', at(x + 430, 213, 50, 24), 'GotoTag', 'q');  add(S2P, 'S2PS_q', at(x + 510, 215, 20, 20));
add(FR, 'At_f', at(x + 700, 138, 50, 24), 'GotoTag', 'keep');  add(S2P, 'S2PS_f', at(x + 780, 140, 20, 20));
w = {'S2PS_v','R1','V_ac','R1'; 'V_ac','L1','D1','L1'; 'D1','L1','D3','R1'; 'V_ac','R2','D2','L1'; 'D2','L1','D4','R1'; 'D1','R1','D2','R1'; ...
     'D3','L1','D4','L1'; 'D2','R1','L1','L1'; 'L1','R1','I_L','L1'; 'I_L','R2','Q1','R1'; 'Q1','R1','D5','L1'; 'D5','R1','C_bus','L1'; ...
     'C_bus','L1','Load_stays','L1'; 'Load_stays','L1','S_load','L2'; 'S_load','R1','Load_drops','L1'; 'S_load','L2','V_meter','L1'; ...
     'D4','L1','Q1','R2'; 'Q1','R2','C_bus','R1'; 'C_bus','R1','Load_stays','R1'; 'Load_stays','R1','Load_drops','R1'; 'Load_drops','R1','V_meter','R2'; ...
     'C_bus','R1','GND','L1'; 'C_bus','R1','Solver','R1'; 'S2PS_q','R1','Q1','L1'; 'S2PS_f','R1','S_load','L1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end
m = {'iL', 'I_L', 'A', x + 510, 20;  'vo', 'V_meter', 'V', x + 1080, 290};
for j = 1:2
    add(P2S, ['PS_' m{j,1}], at(m{j,4}, m{j,5}, 30, 20), 'Unit', m{j,3});
    add(GO, ['To_' m{j,1}], at(m{j,4} + 60, m{j,5} - 2, 50, 24), 'GotoTag', m{j,1});
    wire(sys, m{j,2}, 'R1', ['PS_' m{j,1}], 'L1');
    sig(sys, ['PS_' m{j,1} '/1'], ['To_' m{j,1} '/1']);
end
add(K, 'all_on', at(40, 200, 30, 30), 'Value', '1');  add(G, 'drop', at(120, 235, 80, 30), 'Gain', 'F_load_en');
add(A, 'keep', at(240, 205, 20, 50), 'Inputs', '+-');  add(GO, 'To_keep', at(290, 218, 50, 24), 'GotoTag', 'keep');
sig(sys, 'all_on/1', 'keep/1');  sig(sys, 'fault/1', 'drop/1');  sig(sys, 'drop/1', 'keep/2');  sig(sys, 'keep/1', 'To_keep/1');
sig(sys, 'At_v/1', 'S2PS_v/1');  sig(sys, 'At_q/1', 'S2PS_q/1');  sig(sys, 'At_f/1', 'S2PS_f/1');

% on-time, current comparators, start and stop
SWI = 'simulink/Signal Routing/Switch';  MP = 'simulink/Signal Routing/Multiport Switch';
y = 700;
add(K, 'up', at(40, y - 40, 50, 30), 'Value', '1e6');  add(FR, 'Q_now', at(40, y + 13, 50, 24), 'GotoTag', 'q');
add(K, 'down', at(40, y + 60, 50, 30), 'Value', '-1e9');
add(SWI, 'Charge', at(130, y - 5, 40, 60), 'Criteria', 'u2 >= Threshold', 'Threshold', '7.5');
add(IN, 'Timer', at(210, y + 10, 30, 30), 'LimitOutput', 'on', 'UpperSaturationLimit', '100', 'LowerSaturationLimit', '0');
add(FR, 'C_g', at(40, y + 113, 50, 24), 'GotoTag', 'g');  add(G, 'two_L', at(120, y + 110, 60, 30), 'Gain', '2*L*1e6');
add(FR, 'C_v', at(40, y + 233, 50, 24), 'GotoTag', 'v');  add([M 'Abs'], 'v_abs', at(110, y + 230, 30, 30));
add(FR, 'C_vo', at(20, y + 183, 50, 24), 'GotoTag', 'vo');
add('simulink/Continuous/Transfer Fcn', 'Sense_vo', at(90, y + 175, 70, 40), 'Numerator', '[1]', 'Denominator', '[1e-5 1]');      % also keeps the solver out of an algebraic loop
  add(X, 'v_by_vo', at(180, y + 180, 30, 50), 'Inputs', '/*');
add(K, 'one', at(240, y + 160, 30, 30), 'Value', '1');  add(A, 'room', at(300, y + 160, 20, 70), 'Inputs', '+-');
add(SAT, 'room_pos', at(340, y + 180, 30, 30), 'UpperLimit', '1', 'LowerLimit', '0');
add(X, 't_sq', at(400, y + 130, 30, 50));  add(G, 'by_f', at(450, y + 140, 50, 30), 'Gain', '1e6/f_dcm');
add('simulink/Math Operations/Sqrt', 't_dcm', at(530, y + 140, 30, 30));
add(K, 'mode', at(520, y + 70, 40, 30), 'Value', 'cond_mode');
add(MP, 'On_time', at(610, y + 70, 40, 120), 'Inputs', '3');
add(A, 't_left', at(720, y + 5, 20, 90), 'Inputs', '+-');
add(RL, 'Time_up', at(780, y + 35, 40, 30), 'OnSwitchValue', '0', 'OffSwitchValue', '-0.1', 'OnOutputValue', '2', 'OffOutputValue', '0');
add(X, 'i_want', at(300, y + 290, 30, 50));  add(SAT, 'I_limit', at(370, y + 300, 30, 30), 'UpperLimit', 'I_lim/2', 'LowerLimit', '0');
add(K, 'Band', at(350, y + 365, 50, 30), 'Value', 'Band_A');
add('simulink/Math Operations/MinMax', 'smaller', at(440, y + 340, 30, 50), 'Function', 'min', 'Inputs', '2');
add(A, 'i_up', at(520, y + 285, 20, 60), 'Inputs', '++');  add(A, 'i_low', at(520, y + 360, 20, 60), 'Inputs', '+-');
add(FR, 'C_iL', at(40, y + 448, 50, 24), 'GotoTag', 'iL');
add('simulink/Continuous/Transfer Fcn', 'Sense', at(120, y + 440, 80, 40), 'Numerator', '[1]', 'Denominator', '[5e-8 1]');
add(A, 'to_top', at(680, y + 260, 20, 60), 'Inputs', '+-');  add(A, 'to_bottom', at(680, y + 370, 20, 60), 'Inputs', '+-');
add(RL, 'Peak_hit', at(780, y + 275, 40, 30), 'OnSwitchValue', '0', 'OffSwitchValue', '-0.01', 'OnOutputValue', '2', 'OffOutputValue', '0');
add(RL, 'At_low', at(780, y + 385, 40, 30), 'OnSwitchValue', '0.02', 'OffSwitchValue', '0.02', 'OnOutputValue', '0', 'OffOutputValue', '1');
add(RL, 'ZCD', at(780, y + 445, 40, 30), 'OnSwitchValue', '0.02', 'OffSwitchValue', '0.02', 'OnOutputValue', '0', 'OffOutputValue', '1');
add('simulink/Sources/Pulse Generator', 'Clock', at(780, y + 505, 40, 30), 'Period', '1/f_dcm', 'PulseWidth', '2');
add(RL, 'Too_high', at(780, y + 565, 40, 30), 'OnSwitchValue', 'I_lim', 'OffSwitchValue', '0.98*I_lim', 'OnOutputValue', '2', 'OffOutputValue', '0');
% no pulses below 5 V: without mains there is no current to detect, and Q1 would restart every 0.1 us
add(FR, 'C_v2', at(620, y + 628, 50, 24), 'GotoTag', 'v');  add([M 'Abs'], 'v_abs2', at(700, y + 625, 30, 30));
add(RL, 'No_mains', at(780, y + 625, 40, 30), 'OnSwitchValue', '5', 'OffSwitchValue', '4', 'OnOutputValue', '0', 'OffOutputValue', '2');
add(FR, 'sel_1', at(860, y + 173, 50, 24), 'GotoTag', 'mode');  add(FR, 'sel_2', at(860, y + 373, 50, 24), 'GotoTag', 'mode');
add(GO, 'To_mode', at(610, y + 23, 50, 24), 'GotoTag', 'mode');
add(MP, 'Stop', at(940, y + 160, 40, 120), 'Inputs', '3');  add(MP, 'Start', at(940, y + 360, 40, 120), 'Inputs', '3');
add(A, 'set_reset', at(1050, y + 200, 20, 260), 'Inputs', '+---');
add(RL, 'Latch', at(1110, y + 315, 40, 30), 'OnSwitchValue', '0.5', 'OffSwitchValue', '-0.5', 'OnOutputValue', '15', 'OffOutputValue', '0');
add(GO, 'To_q', at(1190, y + 318, 50, 24), 'GotoTag', 'q');
c = {'up/1','Charge/1'; 'Q_now/1','Charge/2'; 'down/1','Charge/3'; 'Charge/1','Timer/1'; 'Timer/1','t_left/1'; 'C_g/1','two_L/1'; ...
     'C_v/1','v_abs/1'; 'C_vo/1','Sense_vo/1'; 'Sense_vo/1','v_by_vo/1'; 'v_abs/1','v_by_vo/2'; 'one/1','room/1'; 'v_by_vo/1','room/2'; 'room/1','room_pos/1'; ...
     'two_L/1','t_sq/1'; 'room_pos/1','t_sq/2'; 't_sq/1','by_f/1'; 'by_f/1','t_dcm/1'; 'mode/1','On_time/1'; 'mode/1','To_mode/1'; ...
     'two_L/1','On_time/2'; 't_dcm/1','On_time/3'; 'two_L/1','On_time/4'; 'On_time/1','t_left/2'; 't_left/1','Time_up/1'; ...
     'C_g/1','i_want/1'; 'v_abs/1','i_want/2'; 'i_want/1','I_limit/1'; 'I_limit/1','smaller/1'; 'Band/1','smaller/2'; 'I_limit/1','i_up/1'; ...
     'smaller/1','i_up/2'; 'I_limit/1','i_low/1'; 'smaller/1','i_low/2'; 'C_iL/1','Sense/1'; 'Sense/1','to_top/1'; 'i_up/1','to_top/2'; ...
     'Sense/1','to_bottom/1'; 'i_low/1','to_bottom/2'; 'to_top/1','Peak_hit/1'; 'to_bottom/1','At_low/1'; 'Sense/1','ZCD/1'; 'Sense/1','Too_high/1'; ...
     'sel_1/1','Stop/1'; 'Time_up/1','Stop/2'; 'Time_up/1','Stop/3'; 'Peak_hit/1','Stop/4'; ...
     'sel_2/1','Start/1'; 'ZCD/1','Start/2'; 'Clock/1','Start/3'; 'At_low/1','Start/4'; ...
     'Start/1','set_reset/1'; 'Stop/1','set_reset/2'; 'Too_high/1','set_reset/3'; 'C_v2/1','v_abs2/1'; 'v_abs2/1','No_mains/1'; 'No_mains/1','set_reset/4'; 'set_reset/1','Latch/1'; 'Latch/1','To_q/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
add(FR, 'O_iL', at(1450, 940, 50, 24), 'GotoTag', 'iL');
outputs(sys, 'O_iL/1', 1450);
add(FR, 'O_q', at(1450, 1090, 50, 24), 'GotoTag', 'q');  add('simulink/Sinks/Out1', 'gate_out', at(1600, 1095, 30, 14));
sig(sys, 'O_q/1', 'gate_out/1');
end

% ------------------------------------------------------------------------
function mains(sys)
% Mains voltage, switched off while the fault "Mains lost" is active.
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';
add('simulink/Sources/Sine Wave', 'Sine', at(40, 40, 40, 30), 'Amplitude', 'V_ac*sqrt(2)', 'Frequency', '2*pi*f_line');
add('simulink/Sources/Constant', 'on', at(120, 90, 30, 30), 'Value', '1');
add([M 'Gain'], 'lost', at(120, 140, 80, 30), 'Gain', 'F_line_en');
add([M 'Add'], 'mains_ok', at(240, 90, 20, 70), 'Inputs', '+-');
add([M 'Product'], 'v_line', at(310, 45, 30, 50));
add('simulink/Signal Routing/Goto', 'To_v', at(380, 58, 50, 24), 'GotoTag', 'v');
c = {'on/1','mains_ok/1'; 'lost/1','mains_ok/2'; 'Sine/1','v_line/1'; 'mains_ok/1','v_line/2'; 'v_line/1','To_v/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
end

% ------------------------------------------------------------------------
function voltageLoop(sys, y)
% Bus voltage loop, line voltage feed-forward and over-voltage protection: g = K_m V_ea / V_rms^2.
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  IN = 'simulink/Continuous/Integrator';
FR = 'simulink/Signal Routing/From';  GO = 'simulink/Signal Routing/Goto';
add('simulink/Sources/Constant', 'V_set', at(45, y - 5, 40, 30), 'Value', 'V_o');
add(FR, 'L_vo', at(40, y + 58, 50, 24), 'GotoTag', 'vo');
add(A, 'vo_error', at(130, y - 10, 20, 100), 'Inputs', '+-');
add(G, 'Kp_v', at(200, y - 5, 50, 30), 'Gain', 'Kp_v');  add(G, 'Ki_v', at(200, y + 60, 50, 30), 'Gain', 'Ki_v');
add(IN, 'Int_v', at(280, y + 60, 30, 30), 'InitialCondition', 'V_ea0', 'LimitOutput', 'on', 'UpperSaturationLimit', 'V_ea_max', 'LowerSaturationLimit', '0');
add(A, 'v_pi', at(350, y, 20, 80), 'Inputs', '++');
add('simulink/Discontinuities/Saturation', 'V_ea', at(630, y + 30, 30, 30), 'UpperLimit', 'V_ea_max', 'LowerLimit', '0');
lag(sys, 'pole', 410, y + 15, '2*pi*f_p', 'V_ea0');
add(G, 'K_m', at(700, y + 30, 50, 30), 'Gain', 'K_m');
add([M 'Product'], 'g', at(810, y + 20, 30, 90), 'Inputs', '*//*');
add(GO, 'To_g', at(890, y + 53, 50, 24), 'GotoTag', 'g');
add(FR, 'L_vo2', at(530, y + 138, 50, 24), 'GotoTag', 'vo');
add('simulink/Continuous/Transfer Fcn', 'Sense_v', at(620, y + 130, 80, 40), 'Numerator', '[1]', 'Denominator', '[1e-5 1]');
add('simulink/Discontinuities/Relay', 'OVP', at(730, y + 135, 40, 30), 'OnSwitchValue', 'V_ovp', 'OffSwitchValue', 'V_ovp - 20', 'OnOutputValue', '0', 'OffOutputValue', '1');
y2 = y + 200;
add(FR, 'L_v', at(40, y2 + 18, 50, 24), 'GotoTag', 'v');  add([M 'Abs'], 'L_abs', at(120, y2 + 15, 30, 30));
lag(sys, 'ff1', 200, y2 + 15, '2*pi*15', '0.9*V_ac');  lag(sys, 'ff2', 420, y2 + 15, '2*pi*15', '0.9*V_ac');
add(G, 'V_rms', at(650, y2 + 30, 50, 30), 'Gain', '1.11');
c = {'V_set/1','vo_error/1'; 'L_vo/1','vo_error/2'; 'vo_error/1','Kp_v/1'; 'vo_error/1','Ki_v/1'; 'Ki_v/1','Int_v/1'; 'Kp_v/1','v_pi/1'; ...
     'Int_v/1','v_pi/2'; 'v_pi/1','pole_in/1'; 'pole/1','V_ea/1'; 'V_ea/1','K_m/1'; 'K_m/1','g/1'; 'L_v/1','L_abs/1'; 'L_abs/1','ff1_in/1'; ...
     'ff1/1','ff2_in/1'; 'ff2/1','V_rms/1'; 'V_rms/1','g/2'; 'V_rms/1','g/3'; 'L_vo2/1','Sense_v/1'; 'Sense_v/1','OVP/1'; 'OVP/1','g/4'; 'g/1','To_g/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
end

function lag(sys, n, x, y, w, ic)
% First-order low-pass: input n_in/1, output n/1.
M = 'simulink/Math Operations/';
blk(sys, [M 'Add'], [n '_in'], at(x, y, 20, 60), 'Inputs', '+-');
blk(sys, [M 'Gain'], [n '_w'], at(x + 50, y + 15, 60, 30), 'Gain', w);
blk(sys, 'simulink/Continuous/Integrator', n, at(x + 140, y + 15, 30, 30), 'InitialCondition', ic);
sig(sys, [n '_in/1'], [n '_w/1']);  sig(sys, [n '_w/1'], [n '/1']);  sig(sys, [n '/1'], [n '_in/2']);
end

function outputs(sys, i, x)
% The four outputs, in the order of the Scope channels.
FR = 'simulink/Signal Routing/From';
blk(sys, FR, 'O_v', at(x, 890, 50, 24), 'GotoTag', 'v');  blk(sys, FR, 'O_vo', at(x, 990, 50, 24), 'GotoTag', 'vo');
blk(sys, 'simulink/Signal Routing/Goto', 'To_ea', at(700, 260, 50, 24), 'GotoTag', 'ea');  sig(sys, 'V_ea/1', 'To_ea/1');
blk(sys, FR, 'O_ea', at(x, 1040, 50, 24), 'GotoTag', 'ea');
o = {'v_ac_out', 'O_v/1'; 'i_choke_out', i; 'V_bus_out', 'O_vo/1'; 'V_ea_out', 'O_ea/1'};
for j = 1:4
    blk(sys, 'simulink/Sinks/Out1', o{j,1}, at(x + 150, 845 + 50*j, 30, 14));
    sig(sys, o{j,2}, [o{j,1} '/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Boost PFC in critical, discontinuous or mixed conduction';
m.Description = ['Diode bridge and boost converter for small power, as equations and as a switching Simscape circuit. Critical conduction uses a ' ...
    'constant on-time and starts at zero current. Discontinuous conduction uses a fixed clock and a corrected on-time. Mixed mode keeps the current ' ...
    'in a band. The average current is the same in all three. fault_cmd = 1 applies the chosen fault.'];
groups = {'gLine', 'Line, bus and load'; 'gParts', 'Power stage'; 'gLoop', 'Control'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_ac',         'Line voltage V_ac [V rms]',                     '230',   'gLine'
  'f_line',       'Line frequency f_line [Hz]',                    '50',    'gLine'
  'V_o',          'Bus voltage V_o [V]',                           '400',   'gLine'
  'P_o',          'Load power P_o [W]',                            '150',   'gLine'
  'L_uH',         'Choke L [uH]',                                  '330',   'gParts'
  'R_L_mOhm',     'Choke resistance R_L [mOhm]',                   '200',   'gParts'
  'R_on_mOhm',    'Transistor on-resistance R_on [mOhm]',          '300',   'gParts'
  'V_f',          'Bridge diode forward voltage V_f [V]',          '0.8',   'gParts'
  'R_d_mOhm',     'Bridge diode on-resistance R_d [mOhm]',         '50',    'gParts'
  'V_D',          'Boost diode forward voltage V_D [V]',           '1',     'gParts'
  'R_bd_mOhm',     'Boost diode on-resistance R_bd [mOhm]',          '100',   'gParts'
  'C_uF',         'Bus capacitor C [uF]',                          '150',   'gParts'
  'ESR_mOhm',     'Capacitor series resistance [mOhm]',            '400',   'gParts'
  'f_dcm_kHz',    'Clock for discontinuous conduction f_dcm [kHz]', '40',   'gLoop'
  'Band_A',       'Band for mixed mode, half its height [A]',      '1',     'gLoop'
  'f_cv',         'Voltage loop crossover f_cv [Hz]',              '10',    'gLoop'
  'K_m',          'Power per volt of V_ea, K_m [W per V]',         '50',   'gLoop'
  'V_ea_max',     'Upper limit of the error voltage V_ea [V]',     '4',     'gLoop'
  'I_lim',        'Choke current limit I_lim [A]',                 '7',     'gLoop'
  'V_ovp',        'Over-voltage protection V_ovp [V]',             '430',   'gLoop'
  'P_low_pct',    'Fault: load power left [%]',                    '10',    'gFault'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'Mains lost', 'Load drops'}, ...
    'Value', 'Mains lost', 'Evaluate', 'on', 'Container', 'gFault');
m.addParameter('Type', 'popup', 'Name', 'cond_mode', 'Prompt', 'Conduction mode', ...
    'TypeOptions', {'Critical (CrM)', 'Discontinuous (DCM)', 'Mixed (CCM and CrM)'}, ...
    'Value', 'Critical (CrM)', 'Evaluate', 'on', 'Container', 'gLoop');
m.Initialization = sprintf('%s\n', ...
  'f_dcm = f_dcm_kHz*1e3;  L = L_uH*1e-6;  R_L = R_L_mOhm*1e-3;  R_on = R_on_mOhm*1e-3;  R_d = R_d_mOhm*1e-3;  R_bd = R_bd_mOhm*1e-3;', ...
  'C = C_uF*1e-6;  ESR = ESR_mOhm*1e-3;  P_low = P_low_pct/100;', ...
  'Kp_v = 2*pi*f_cv*C*V_o/K_m;  Ki_v = Kp_v*2*pi*f_cv/4;  f_p = 4*f_cv;', ...
  'R_s = 4/3*(2*R_d + R_L + R_on*(1 - 1.2*V_ac/V_o));  V_ea0 = 1.02*P_o/K_m;', ...
  'F_line_en = double(fault_mode == 2);  F_load_en = double(fault_mode == 3);', ...
  'assert(V_o > sqrt(2)*V_ac, ''A boost converter needs a bus voltage above the peak of the line.'');', ...
  'assert(P_low > 0 && P_low < 1, ''The load power left must be between 0 and 100 %.'');', ...
  'assert(Band_A > 0, ''The band must be larger than zero.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, mode)
t = ts.Time;  d = squeeze(ts.Data);  if size(d, 1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu, :);
q = cumtrapz(t, d);  e = 0:2e-4:t(end);  a = diff(interp1(t, q, e))/2e-4;        % mean of every 0.2 ms: no switching ripple
r.t = e(1:end-1).' + 1e-4;  r.v = a(:, 1:2);  r.i = a(:, 3:4);  r.vo = a(:, 5:6);  r.ea = a(:, 7:8);
k = t > t_fault - 0.02 & t < t_fault;  tk = t(diff([d(1, 9); d(:, 9)]) > 7 & k);  c = abs(mod(tk, 0.01) - 0.005) < 2e-4;  dt = diff(tk);
h = r.t > t_fault - 0.02 & r.t < t_fault;  f = r.t > t_fault;
meas = [sqrt(mean(r.i(h, :).^2)); mean(r.ea(h, :)); max(r.vo(h, :)) - min(r.vo(h, :)); min(r.vo(f, :)); max(r.vo(f, :)); max(r.i(f, :))];
names = {'before: choke current [A rms]'; 'before: mean V_ea [V]'; 'before: bus ripple [V p-p]'; 'lowest bus voltage [V]'; 'highest bus voltage [V]'; 'highest choke current [A]'};
fprintf('\n%-32s %10s %10s\n', ['Fault: ' mode], 'equations', 'Simscape');
for j = 1:6, fprintf('%-32s %10.3f %10.3f\n', names{j}, meas(j, :)); end
r.table = array2table(meas, 'RowNames', names, 'VariableNames', {'equations', 'Simscape'});
r.rms_diff_pct = 100*sqrt(mean((r.vo(:, 1) - r.vo(:, 2)).^2))/400;
fprintf('Before the fault: choke peak %.2f A, %.0f kHz at the crest\n', max(d(k, 4)), 1e-3/mean(dt(c(1:end-1))));
fprintf('Bus voltage, rms difference between the models: %.2f %%\n', r.rms_diff_pct);
if r.rms_diff_pct > 1.5
    warning('PFC:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 820]);
tl = tiledlayout(fig, 4, 1, 'TileSpacing', 'compact');
data  = {r.v, r.i, r.vo, r.ea};
label = {'CH1 v_{ac} (V)', 'CH2 i_{choke} (A)', 'CH3 V_{bus} (V)', 'CH4 V_{ea} (V)'};
for k = 1:4
    ax = nexttile(tl);
    h = plot(ax, r.t*1e3, data{k}(:, 2), r.t*1e3, data{k}(:, 1), '--', 'LineWidth', 1.1);
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [0 r.t(end)]*1e3);  xline(ax, (t_fault + [0 0.02])*1e3, ':');
    if k == 1, lg = legend(ax, h, {'Simscape', 'Equations'}, 'Orientation', 'horizontal');  lg.Layout.Tile = 'north'; end
end
xlabel(tl, 'Time (ms)');
title(tl, sprintf('Boost PFC in critical conduction, 150 W, 230 V AC: "%s" from %g to %g ms (currents averaged over 0.2 ms)', fault_name, t_fault*1e3, t_fault*1e3 + 20), 'Interpreter', 'none');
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
