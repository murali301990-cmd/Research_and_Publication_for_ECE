function r = build_PFC_G8_DigitalControl(modes)
%BUILD_PFC_G8_DIGITALCONTROL  1 kW boost PFC with digital control, 85 to 265 V AC to 400 V DC, 65 kHz.
%   Creates PFC_G8_DigitalControl.slx next to this file, runs it, prints both models next to each other,
%   saves PFC_G8_DigitalControl_waveforms.png and opens a 5-channel Scope.
%
%   The masked block Digital_PFC_Cell holds two models of the same converter:
%     Behavioral_Simulink : averaged equations of choke and bus capacitor, no switching
%     Physical_Simscape   : Simscape Electrical filter, bridge, choke, MOSFET, diode, capacitor, switching at f_sw
%   Each has its own copy of the same digital controller: 12-bit converter, notch filter, voltage loop, multiplier with
%   feed-forward, current loop and supervisor. The Scope overlays the two models.
%   To build it by mouse, step by step, follow PFC_G8_DigitalControl_HandsOn_RevA.pdf.
%
%   build_PFC_G8_DigitalControl({'Line sag'}) runs another event. All: 'None', 'Load step', 'Line sag', 'Brownout'.
%   Needs Simulink, Simscape and Simscape Electrical (tested in R2026b). A run takes about a minute.
%   Re-running overwrites the .slx.

if nargin < 1, modes = {'Load step', 'Brownout'}; end
mdl     = 'PFC_G8_DigitalControl';
here    = fileparts(mfilename('fullpath'));
t_fault = 0.04;      % fault_cmd is 1 for 40 ms from here, a zero crossing of the mains
t_stop  = 0.12;

load_system('simulink'); load_system('ee_lib'); load_system('fl_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');   % the old .slx is about to be overwritten
new_system(mdl);
warning(ws);

cell_ = [mdl '/Digital_PFC_Cell'];
add_block('built-in/Subsystem', cell_, 'Position', [220 80 400 480]);
buildBehavioral([cell_ '/Behavioral_Simulink']);
buildPhysical([cell_ '/Physical_Simscape']);
blk(cell_, 'simulink/Sources/In1', 'fault_cmd', at(40, 230, 30, 14));
set_param([cell_ '/Behavioral_Simulink'], 'Position', at(200, 60, 180, 150));
set_param([cell_ '/Physical_Simscape'], 'Position', at(200, 300, 180, 150));
models = {'Behavioral_Simulink', 'Physical_Simscape'};  suffix = {'_beh', '_ee'};
names = {'v_ac', 'i_choke', 'V_bus', 'V_c', 'state'};
for k = 1:2, sig(cell_, 'fault_cmd/1', [models{k} '/1']); end
for j = 1:5
    for k = 1:2
        blk(cell_, 'simulink/Sinks/Out1', [names{j} suffix{k}], at(500, 40 + 240*(k-1) + 30*j, 30, 14));
        set_param([cell_ '/' names{j} suffix{k}], 'Port', num2str(2*j - 2 + k));
        sig(cell_, sprintf('%s/%d', models{k}, j), [names{j} suffix{k} '/1']);
    end
end
createMask(cell_);

%% top level: 40 ms event pulse, scope, log
blk(mdl, 'simulink/Sources/Pulse Generator', 'Fault_Pulse', at(80, 265, 40, 30), 'Period', '1', 'PulseWidth', '4', 'PhaseDelay', num2str(t_fault));
sig(mdl, 'Fault_Pulse/1', 'Digital_PFC_Cell/1');
blk(mdl, 'simulink/Sinks/Scope', 'Scope_5CH', at(640, 90, 50, 380));
cfg = get_param([mdl '/Scope_5CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '5';
cfg.LayoutDimensions = [5 1];
for k = 1:5
    m = sprintf('Mux_%d', k);
    blk(mdl, 'simulink/Signal Routing/Mux', m, at(540, 75*k + 20, 5, 40), 'Inputs', '2');
    a = sig(mdl, sprintf('Digital_PFC_Cell/%d', 2*k), [m '/1']);      % Simscape first, the equations on top
    b = sig(mdl, sprintf('Digital_PFC_Cell/%d', 2*k-1), [m '/2']);
    set_param(a, 'Name', 'Simscape');  set_param(b, 'Name', 'Equations');
    sig(mdl, [m '/1'], sprintf('Scope_5CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', at(540, 520, 5, 150), 'Inputs', '10');
for k = 1:10, sig(mdl, sprintf('Digital_PFC_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', at(600, 580, 80, 30), 'VariableName', 'pfc', 'SaveFormat', 'Timeseries');
sig(mdl, 'Mux_log/1', 'Log/1');
set_param(mdl, 'Solver', 'ode23tb', 'StopTime', num2str(t_stop), 'MaxStep', '1/(100*65e3)', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on');
titles = {'CH1  v_ac', 'CH2  i_choke', 'CH3  V_bus', 'CH4  V_c', 'CH5  state (0 IDLE, 1 SOFT_START, 2 RUN, 3 FAULT_LATCH)'};  units = {'V', 'A', 'V', 'V', '-'};
cfg.TimeSpan = num2str(t_stop);
cfg.OpenAtSimulationStart = true;
cfg.AxesScaling = 'Auto';
for k = 1:5
    cfg.ActiveDisplay = k;
    cfg.Title = titles{k};  cfg.YLabel = units{k};  cfg.ShowGrid = true;  cfg.ShowLegend = true;
end
save_system(mdl, fullfile(here, [mdl '.slx']));
open_system(mdl);

%% simulate, compare, plot
r = struct();
for k = numel(modes):-1:1                         % the first event runs last and stays on the Scope
    set_param(cell_, 'fault_mode', modes{k});
    out = sim(mdl);
    r = evaluate(out.pfc, t_fault, modes{k});
end
if strcmp(modes{1}, 'Load step')
    plotWaveforms(r, t_fault, modes{1}, fullfile(here, [mdl '_waveforms.png']));
    save_system(mdl, fullfile(here, [mdl '.slx']));
end
open_system([mdl '/Scope_5CH']);
end

% ------------------------------------------------------------------------
function buildController(sys)
% The software of the processor: inputs v_rect, i_L and v_o in volts and amperes, outputs q (gate, 0 or 15 V), d, V_c and state.
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  X = [M 'Product'];  K = 'simulink/Sources/Constant';
UD = 'simulink/Discrete/Unit Delay';  ZH = 'simulink/Discrete/Zero-Order Hold';  D = 'simulink/Discontinuities/';  SAT = [D 'Saturation'];  RL = [D 'Relay'];
LG = 'simulink/Logic and Bit Operations/Logical Operator';  GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';
DT = 'simulink/Signal Attributes/Data Type Conversion';  L = {'Orientation', 'left'};

% block 3: sensing and the 12-bit converter
in = {'v_rect', 'i_L', 'v_o'};
for k = 1:3, add('simulink/Sources/In1', in{k}, at(40, 20 + 40*k, 30, 14)); end
add('simulink/Signal Routing/Mux', 'three', at(130, 50, 5, 110), 'Inputs', '3');
add(G, 'Sensors', at(170, 90, 90, 30), 'Gain', '[H_ac H_i H_v]');
add(SAT, 'ADC_range', at(290, 90, 30, 30), 'UpperLimit', 'V_adc', 'LowerLimit', '0');
add(ZH, 'ADC_sample', at(350, 88, 40, 34), 'SampleTime', 'T');
add([D 'Quantizer'], 'ADC_12bit', at(420, 88, 40, 34), 'QuantizationInterval', 'V_adc/2^N_adc');
add('simulink/Signal Routing/Demux', 'numbers', at(500, 50, 5, 110), 'Outputs', '3');
t = {'v_adc', 'i_adc', 'vo_adc'};
for k = 1:3, add(GO, ['To_' t{k}], at(550, 16 + 40*k, 60, 24), 'GotoTag', t{k});  sig(sys, [in{k} '/1'], sprintf('three/%d', k));  sig(sys, sprintf('numbers/%d', k), ['To_' t{k} '/1']); end
join(sys, {'three/1','Sensors/1'; 'Sensors/1','ADC_range/1'; 'ADC_range/1','ADC_sample/1'; 'ADC_sample/1','ADC_12bit/1'; 'ADC_12bit/1','numbers/1'});

% block 4: slow voltage loop with soft start and notch filter
y = 360;
add(K, 'V_ref', at(40, y - 100, 50, 30), 'Value', 'V_o*H_v');  add(FR, 'On_1', at(40, y - 57, 50, 24), 'GotoTag', 'on');
add(FR, 'L_vo', at(40, y + 58, 60, 24), 'GotoTag', 'vo_adc');  add(ZH, 'slow_vo', at(130, y + 53, 40, 34), 'SampleTime', 'T_v');
add('simulink/Signal Routing/Switch', 'which_ref', at(200, y - 90, 40, 90), 'Threshold', '0.5', 'Criteria', 'u2 > Threshold');
add([D 'Rate Limiter'], 'ramp', at(270, y - 60, 40, 30), 'RisingSlewLimit', 'ramp_Vs*H_v', 'FallingSlewLimit', '-1e6', 'InitialCondition', 'V_start*H_v');
add(ZH, 'slow_ref', at(335, y - 62, 34, 34), 'SampleTime', 'T_v');
add('simulink/Discrete/Discrete Filter', 'Notch', at(210, y + 45, 130, 50), 'Numerator', 'n_num', 'Denominator', 'n_den', 'InitialStates', 'V_start*H_v/sum(n_den)', 'SampleTime', 'T_v');
add(A, 'e_v', at(410, y - 30, 20, 110), 'Inputs', '+-');
add(G, 'b0_v', at(510, y - 45, 60, 30), 'Gain', 'b0_v');  add(UD, 'e_v_old', at(460, y + 40, 34, 30), 'SampleTime', 'T_v');  add(G, 'b1_v', at(510, y + 40, 60, 30), 'Gain', 'b1_v');
add(A, 'y_v', at(600, y - 35, 20, 110), 'Inputs', '+++');  add([D 'Quantizer'], 'bits_v', at(645, y + 6, 30, 28), 'QuantizationInterval', '2^-n_frac');
add(SAT, 'V_c', at(700, y + 5, 30, 30), 'UpperLimit', 'V_c_max', 'LowerLimit', '0');
add(FR, 'On_2', at(710, y - 42, 50, 24), 'GotoTag', 'on');  add(X, 'hold_v', at(790, y - 5, 30, 40));
add(UD, 'y_v_old', at(650, y + 140, 34, 30), 'SampleTime', 'T_v', 'InitialCondition', 'V_c0', L{:});
join(sys, {'V_ref/1','which_ref/1'; 'On_1/1','which_ref/2'; 'L_vo/1','slow_vo/1'; 'slow_vo/1','which_ref/3'; 'which_ref/1','ramp/1'; 'ramp/1','slow_ref/1'; 'slow_ref/1','e_v/1'; ...
     'slow_vo/1','Notch/1'; 'Notch/1','e_v/2'; 'e_v/1','b0_v/1'; 'e_v/1','e_v_old/1'; 'e_v_old/1','b1_v/1'; 'b0_v/1','y_v/1'; 'b1_v/1','y_v/2'; 'y_v/1','bits_v/1'; ...
     'bits_v/1','V_c/1'; 'On_2/1','hold_v/1'; 'V_c/1','hold_v/2'; 'hold_v/1','y_v_old/1'; 'y_v_old/1','y_v/3'});

% block 5: square of the RMS value, multiplier
y = 560;
add(FR, 'L_v', at(40, y + 8, 60, 24), 'GotoTag', 'v_adc');  add(ZH, 'slow_v', at(130, y + 3, 40, 34), 'SampleTime', 'T_v');  add(X, 'squared', at(210, y, 30, 40));
add('simulink/Discrete/Discrete FIR Filter', 'V_rms_sq', at(280, y - 5, 110, 50), 'Coefficients', 'ones(1,N_avg)/N_avg', 'InitialStates', 'V_sq0', 'SampleTime', 'T_v');
add(GO, 'To_v_sq', at(450, y + 48, 60, 24), 'GotoTag', 'v_sq');  add(SAT, 'not_0', at(560, y + 5, 30, 30), 'UpperLimit', '10', 'LowerLimit', '0.15');
add(FR, 'L_v2', at(710, y - 132, 60, 24), 'GotoTag', 'v_adc');
add(X, 'shape', at(890, y - 165, 30, 90), 'Inputs', '**/');  add(G, 'K_mul', at(950, y - 135, 60, 30), 'Gain', 'K_mul');
add(SAT, 'i_ref', at(1040, y - 135, 30, 30), 'UpperLimit', 'I_ref_max*H_i', 'LowerLimit', '0');  add(GO, 'To_iref', at(1100, y - 132, 60, 24), 'GotoTag', 'i_ref');
join(sys, {'L_v/1','slow_v/1'; 'slow_v/1','squared/1'; 'slow_v/1','squared/2'; 'squared/1','V_rms_sq/1'; 'V_rms_sq/1','To_v_sq/1'; 'V_rms_sq/1','not_0/1'; ...
     'hold_v/1','shape/1'; 'L_v2/1','shape/2'; 'not_0/1','shape/3'; 'shape/1','K_mul/1'; 'K_mul/1','i_ref/1'; 'i_ref/1','To_iref/1'});

% block 6: fast current loop with duty feed-forward and anti-windup
y = 740;
add(FR, 'In_iref', at(40, y + 3, 60, 24), 'GotoTag', 'i_ref');  add(FR, 'In_i', at(40, y + 43, 60, 24), 'GotoTag', 'i_adc');  add(A, 'e_i', at(150, y, 20, 70), 'Inputs', '+-');
add(G, 'b0_i', at(250, y - 15, 60, 30), 'Gain', 'b0_i');  add(UD, 'e_i_old', at(200, y + 50, 34, 30), 'SampleTime', 'T');  add(G, 'b1_i', at(250, y + 50, 60, 30), 'Gain', 'b1_i');
add(A, 'y_i', at(350, y, 20, 90), 'Inputs', '+++');  add([D 'Quantizer'], 'bits_i', at(400, y + 31, 30, 28), 'QuantizationInterval', '2^-n_frac');
add(SAT, 'd_fb', at(460, y + 30, 30, 30), 'UpperLimit', '0.3', 'LowerLimit', '-0.3');
add(A, 'd_sum', at(570, y + 30, 20, 80), 'Inputs', '++');  add(SAT, 'd', at(630, y + 55, 30, 30), 'UpperLimit', 'D_max', 'LowerLimit', '0');
add(A, 'used', at(540, y + 135, 20, 60), 'Inputs', '+-', L{:});  add(X, 'hold_i', at(470, y + 140, 30, 40), L{:});  add(FR, 'On_3', at(535, y + 215, 50, 24), 'GotoTag', 'on', L{:});
add(UD, 'y_i_old', at(400, y + 145, 34, 30), 'SampleTime', 'T', L{:});
add(FR, 'F_v', at(40, y + 238, 60, 24), 'GotoTag', 'v_adc');  add(FR, 'F_vo', at(40, y + 278, 60, 24), 'GotoTag', 'vo_adc');
add(X, 'ratio', at(140, y + 235, 30, 70), 'Inputs', '*/');  add(G, 'by_H', at(200, y + 255, 60, 30), 'Gain', 'H_v/H_ac');  add(K, 'one', at(200, y + 205, 40, 30), 'Value', '1');
add(A, 'one_minus', at(300, y + 205, 20, 90), 'Inputs', '+-');  add(SAT, 'D_ff', at(360, y + 235, 30, 30), 'UpperLimit', 'D_max', 'LowerLimit', '0');
join(sys, {'In_iref/1','e_i/1'; 'In_i/1','e_i/2'; 'e_i/1','b0_i/1'; 'e_i/1','e_i_old/1'; 'e_i_old/1','b1_i/1'; 'b0_i/1','y_i/1'; 'b1_i/1','y_i/2'; 'y_i/1','bits_i/1'; 'bits_i/1','d_fb/1'; ...
     'd_fb/1','d_sum/1'; 'D_ff/1','d_sum/2'; 'd_sum/1','d/1'; 'd/1','used/1'; 'D_ff/1','used/2'; 'used/1','hold_i/1'; 'On_3/1','hold_i/2'; 'hold_i/1','y_i_old/1'; 'y_i_old/1','y_i/3'; ...
     'F_v/1','ratio/1'; 'F_vo/1','ratio/2'; 'ratio/1','by_H/1'; 'one/1','one_minus/1'; 'by_H/1','one_minus/2'; 'one_minus/1','D_ff/1'});

% block 7: PWM with a symmetrical triangle, the new duty cycle is used one period later
add(UD, 'one_period', at(700, y + 55, 34, 30), 'SampleTime', 'T');  add(FR, 'On_4', at(700, y - 2, 50, 24), 'GotoTag', 'on');  add(X, 'd_on', at(780, y + 35, 30, 40));
add(['simulink/Sources/Repeating' newline 'Sequence'], 'Triangle', at(780, y + 110, 40, 30), 'rep_seq_t', '[0 T/2 T]', 'rep_seq_y', '[0 1 0]');
add(A, 'compare', at(860, y + 40, 20, 80), 'Inputs', '+-');
add(RL, 'PWM', at(910, y + 65, 40, 30), 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '15', 'OffOutputValue', '0');
add(FR, 'On_5', at(910, y + 8, 50, 24), 'GotoTag', 'on');  add(X, 'gate', at(990, y + 45, 30, 50));
join(sys, {'d/1','one_period/1'; 'On_4/1','d_on/1'; 'one_period/1','d_on/2'; 'd_on/1','compare/1'; 'Triangle/1','compare/2'; 'compare/1','PWM/1'; 'On_5/1','gate/1'; 'PWM/1','gate/2'});

% supervisor: IDLE, SOFT_START, RUN, FAULT_LATCH
y = 1080;
add(FR, 'S_v', at(40, y + 3, 60, 24), 'GotoTag', 'v_sq');  add(FR, 'S_vo', at(40, y + 128, 60, 24), 'GotoTag', 'vo_adc');  add(FR, 'S_i', at(40, y + 203, 60, 24), 'GotoTag', 'i_adc');
add(RL, 'line_on', at(140, y, 40, 30), 'OnSwitchValue', '(V_on*H_ac)^2', 'OffSwitchValue', '(V_uvlo*H_ac)^2');
add(RL, 'line_not_high', at(140, y + 50, 40, 30), 'OnSwitchValue', '(275*H_ac)^2', 'OffSwitchValue', '(270*H_ac)^2', 'OnOutputValue', '0', 'OffOutputValue', '1');
add(RL, 'bus_ready', at(140, y + 100, 40, 30), 'OnSwitchValue', 'V_run*H_v', 'OffSwitchValue', '0.1');
add(RL, 'OVP', at(140, y + 150, 40, 30), 'OnSwitchValue', 'V_ovp*H_v', 'OffSwitchValue', 'V_o*H_v');
add(RL, 'OCP', at(140, y + 200, 40, 30), 'OnSwitchValue', 'I_ocp*H_i', 'OffSwitchValue', '0.9*I_ocp*H_i');
g = {'line_valid', 'AND', 230, 5, 34, 70; 'line_lost', 'NOT', 140, 262, 34, 30; 'UVLO', 'AND', 290, 265, 34, 50; 'not_run', 'NOT', 140, 345, 34, 30; 'in_soft', 'AND', 230, 335, 34, 50; ...
     'no_fault', 'NOT', 620, 200, 34, 30; 'start', 'OR', 620, 10, 34, 50; 'ON', 'AND', 710, 20, 34, 50; 'ready', 'OR', 790, 110, 34, 50; 'RUN', 'AND', 870, 90, 34, 50};
for k = 1:size(g, 1), add(LG, g{k,1}, at(g{k,3}, y + g{k,4}, g{k,5}, g{k,6}), 'Operator', g{k,2}); end
add(LG, 'FAULT', at(540, y + 150, 40, 130), 'Operator', 'OR', 'Inputs', '5');
add(DT, 'soft_num', at(290, y + 345, 50, 30), 'OutDataTypeStr', 'double');  add('simulink/Discrete/Discrete-Time Integrator', 'soft_time', at(360, y + 340, 40, 40), 'SampleTime', 'T');
add(RL, 'too_long', at(430, y + 345, 40, 30), 'OnSwitchValue', 't_soft_max', 'OffSwitchValue', 't_soft_max');
add('simulink/Sources/Pulse Generator', 'Reset', at(290, y + 420, 40, 30), 'Period', '100', 'PulseWidth', '0.001', 'PhaseDelay', 't_reset');
add(LG, 'no_reset', at(375, y + 420, 34, 30), 'Operator', 'NOT');  add(LG, 'keep_fault', at(455, y + 405, 34, 50), 'Operator', 'AND');
add(UD, 'fault_old', at(540, y + 395, 34, 30), 'SampleTime', 'T', L{:});  add(UD, 'on_old', at(660, y + 85, 34, 30), 'SampleTime', 'T', 'InitialCondition', 'running', L{:});
add(UD, 'run_old', at(830, y + 185, 34, 30), 'SampleTime', 'T', 'InitialCondition', 'running', L{:});
add(DT, 'on_num', at(790, y + 20, 50, 26), 'OutDataTypeStr', 'double');  add(DT, 'run_num', at(930, y + 70, 50, 26), 'OutDataTypeStr', 'double');  add(DT, 'fault_num', at(790, y + 255, 50, 26), 'OutDataTypeStr', 'double');
add(G, 'three_times', at(870, y + 253, 40, 30), 'Gain', '3');  add(A, 'state', at(1010, y + 20, 20, 130), 'Inputs', '+++');  add(GO, 'To_on', at(920, y - 32, 50, 24), 'GotoTag', 'on');
join(sys, {'S_v/1','line_on/1'; 'S_v/1','line_not_high/1'; 'line_on/1','line_valid/1'; 'line_not_high/1','line_valid/2'; 'S_vo/1','bus_ready/1'; 'S_vo/1','OVP/1'; 'S_i/1','OCP/1'; ...
     'line_on/1','line_lost/1'; 'line_lost/1','UVLO/1'; 'on_old/1','UVLO/2'; 'run_old/1','not_run/1'; 'on_old/1','in_soft/1'; 'not_run/1','in_soft/2'; 'in_soft/1','soft_num/1'; ...
     'soft_num/1','soft_time/1'; 'soft_time/1','too_long/1'; 'Reset/1','no_reset/1'; 'fault_old/1','keep_fault/1'; 'no_reset/1','keep_fault/2'; 'OVP/1','FAULT/1'; 'OCP/1','FAULT/2'; ...
     'UVLO/1','FAULT/3'; 'too_long/1','FAULT/4'; 'keep_fault/1','FAULT/5'; 'FAULT/1','fault_old/1'; 'FAULT/1','no_fault/1'; 'line_valid/1','start/1'; 'on_old/1','start/2'; 'start/1','ON/1'; ...
     'no_fault/1','ON/2'; 'ON/1','on_old/1'; 'on_old/1','on_num/1'; 'on_num/1','To_on/1'; 'bus_ready/1','ready/1'; 'run_old/1','ready/2'; 'ON/1','RUN/1'; 'ready/1','RUN/2'; 'RUN/1','run_old/1'; ...
     'on_num/1','state/1'; 'RUN/1','run_num/1'; 'run_num/1','state/2'; 'FAULT/1','fault_num/1'; 'fault_num/1','three_times/1'; 'three_times/1','state/3'});
o = {'q', 'gate/1', 800; 'd_out', 'd_on/1', 700; 'V_c_out', 'hold_v/1', 300; 'state_out', 'state/1', 1160};
for k = 1:4, add('simulink/Sinks/Out1', o{k,1}, at(1250, o{k,3}, 30, 14));  sig(sys, o{k,2}, [o{k,1} '/1']); end
end

% ------------------------------------------------------------------------
function buildBehavioral(sys)
% Averaged equations, valid for continuous and discontinuous current (the input filter is left out):
%   d2 = min(1 - d, max(0, 2 L f_sw i/(v d) - d)), and 1 - d while v > v_o + V_D (the bridge charges the bus directly),   
%   L di/dt = v (d + d2) - (v_o + V_D) d2 - R_s i,   C dv_o/dt = i d2/(d + d2) - v_o/R
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  X = [M 'Product'];  K = 'simulink/Sources/Constant';  B = [M 'Bias'];
SAT = 'simulink/Discontinuities/Saturation';  GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  IN = 'simulink/Continuous/Integrator';
mains(sys);
y = 260;
f = {'At_v0', 'v', 40, 3; 'At_d1', 'd', 40, 283; 'At_i1', 'i', 40, 218; 'At_v1', 'v_rect', 40, 338; 'At_v2', 'v_rect', 560, 193; 'At_vo1', 'vo', 400, 443; 'At_i2', 'i', 560, 478; ...
     'At_d2', 'd2', 960, 393; 'At_vo2', 'vo', 1010, 543; 'C_v', 'v_rect', 900, 2; 'C_vo', 'vo', 900, 122};
for k = 1:size(f, 1), add(FR, f{k,1}, at(f{k,3}, y + f{k,4}, 50, 24), 'GotoTag', f{k,2}); end
add([M 'Abs'], 'v_abs', at(120, y, 30, 30));  add(K, 'two_Vf', at(110, y + 50, 50, 30), 'Value', '2*V_f');  add(G, 'R_front', at(110, y + 100, 60, 30), 'Gain', '2*R_d + R_f');
add(A, 'v_less', at(200, y, 20, 130), 'Inputs', '+--');  add(SAT, 'v_rect', at(250, y + 50, 30, 30), 'UpperLimit', '1000', 'LowerLimit', '0');  add(GO, 'To_v_rect', at(320, y + 53, 50, 24), 'GotoTag', 'v_rect');
add(X, 'v_times_d', at(130, y + 295, 30, 50));  add(B, 'not_zero', at(190, y + 305, 40, 30), 'Bias', '1e-3');  add(G, 'two_L_f', at(130, y + 215, 90, 30), 'Gain', '2*L*f_sw');
add(X, 'on_and_off', at(270, y + 220, 30, 110), 'Inputs', '*/');  add(A, 'off_dcm', at(340, y + 260, 20, 60), 'Inputs', '+-+');  add(SAT, 'off_pos', at(385, y + 275, 30, 30), 'UpperLimit', '1', 'LowerLimit', '0');
add(K, 'one', at(270, y + 370, 30, 30), 'Value', '1');
add(FR, 'At_v3', at(120, y + 398, 50, 24), 'GotoTag', 'v_rect');  add('simulink/Logic and Bit Operations/Relational Operator', 'charges', at(200, y + 405, 30, 40), 'Operator', '>');   % mains above the bus: the diodes conduct
add('simulink/Signal Attributes/Data Type Conversion', 'charges_num', at(255, y + 412, 50, 26), 'OutDataTypeStr', 'double');  add(A, 'off_ccm', at(340, y + 365, 20, 60), 'Inputs', '+-');  add([M 'MinMax'], 'd2', at(450, y + 290, 30, 90), 'Inputs', '2');
add(GO, 'To_d2', at(530, y + 370, 50, 24), 'GotoTag', 'd2');  add(A, 'd_total', at(530, y + 270, 20, 70), 'Inputs', '++');  add(B, 'not_zero_2', at(580, y + 290, 40, 30), 'Bias', '1e-6');
add(X, 'v_on', at(650, y + 185, 30, 50));  add(B, 'plus_VD', at(480, y + 440, 40, 30), 'Bias', 'V_D');  add(X, 'v_off', at(650, y + 380, 30, 50));  add(G, 'R_stage', at(640, y + 475, 50, 30), 'Gain', 'R_s');
add(A, 'v_L', at(730, y + 190, 20, 310), 'Inputs', '+--');  add(G, 'by_L', at(780, y + 330, 60, 30), 'Gain', '1/L');
add(IN, 'i_choke', at(870, y + 330, 30, 30), 'LimitOutput', 'on', 'UpperSaturationLimit', '1000', 'LowerSaturationLimit', '0');  add(GO, 'To_i', at(950, y + 333, 50, 24), 'GotoTag', 'i');
add(X, 'i_sample', at(950, y + 230, 30, 60), 'Inputs', '*/');  add(X, 'i_diode', at(1050, y + 250, 30, 60));
add('simulink/Sources/In1', 'fault', at(40, y + 548, 30, 14));  add(G, 'less', at(940, y + 480, 100, 30), 'Gain', 'F_load_en/R_drop');  add(K, 'G_full', at(960, y + 435, 60, 30), 'Value', '1/R_stay + 1/R_drop');
add(A, 'G_load', at(1070, y + 440, 20, 60), 'Inputs', '+-');  add(X, 'i_load', at(1130, y + 460, 30, 80));
add(A, 'i_C', at(1240, y + 270, 20, 220), 'Inputs', '+-');  add(G, 'by_C', at(1290, y + 365, 60, 30), 'Gain', '1/C');
add(IN, 'V_bus', at(1385, y + 365, 30, 30), 'InitialCondition', 'V_start');  add(GO, 'To_vo', at(1450, y + 368, 50, 24), 'GotoTag', 'vo');
buildController([sys '/Digital_Controller']);  set_param([sys '/Digital_Controller'], 'Position', at(1010, y - 20, 180, 180));
add('simulink/Sinks/Terminator', 'unused_q', at(1270, y - 10, 20, 20));  add(GO, 'To_d', at(1270, y + 33, 50, 24), 'GotoTag', 'd');  add(GO, 'To_Vc', at(1270, y + 78, 50, 24), 'GotoTag', 'Vc');  add(GO, 'To_state', at(1270, y + 123, 50, 24), 'GotoTag', 'state');
join(sys, {'At_v0/1','v_abs/1'; 'v_abs/1','v_less/1'; 'two_Vf/1','v_less/2'; 'R_front/1','v_less/3'; 'v_less/1','v_rect/1'; 'v_rect/1','To_v_rect/1'; 'At_i1/1','R_front/1'; 'At_i1/1','two_L_f/1'; ...
     'At_d1/1','v_times_d/1'; 'At_v1/1','v_times_d/2'; 'v_times_d/1','not_zero/1'; 'two_L_f/1','on_and_off/1'; 'not_zero/1','on_and_off/2'; 'on_and_off/1','off_dcm/1'; 'At_d1/1','off_dcm/2'; 'At_v3/1','charges/1'; 'plus_VD/1','charges/2'; 'charges/1','charges_num/1'; 'charges_num/1','off_dcm/3'; ...
     'off_dcm/1','off_pos/1'; 'one/1','off_ccm/1'; 'At_d1/1','off_ccm/2'; 'off_pos/1','d2/1'; 'off_ccm/1','d2/2'; 'At_d1/1','d_total/1'; 'd2/1','d_total/2'; 'd2/1','To_d2/1'; 'd_total/1','not_zero_2/1'; ...
     'At_v2/1','v_on/1'; 'd_total/1','v_on/2'; 'd2/1','v_off/1'; 'At_vo1/1','plus_VD/1'; 'plus_VD/1','v_off/2'; 'At_i2/1','R_stage/1'; 'v_on/1','v_L/1'; 'v_off/1','v_L/2'; 'R_stage/1','v_L/3'; ...
     'v_L/1','by_L/1'; 'by_L/1','i_choke/1'; 'i_choke/1','To_i/1'; 'i_choke/1','i_sample/1'; 'not_zero_2/1','i_sample/2'; 'i_sample/1','i_diode/1'; 'At_d2/1','i_diode/2'; 'i_diode/1','i_C/1'; ...
     'fault/1','less/1'; 'G_full/1','G_load/1'; 'less/1','G_load/2'; 'G_load/1','i_load/1'; 'At_vo2/1','i_load/2'; 'i_load/1','i_C/2'; 'i_C/1','by_C/1'; 'by_C/1','V_bus/1'; 'V_bus/1','To_vo/1'; ...
     'C_v/1','Digital_Controller/1'; 'i_sample/1','Digital_Controller/2'; 'C_vo/1','Digital_Controller/3'; 'Digital_Controller/1','unused_q/1'; 'Digital_Controller/2','To_d/1'; ...
     'Digital_Controller/3','To_Vc/1'; 'Digital_Controller/4','To_state/1'; 'fault/1','lost/1'});
outputs(sys, 'i', 1650);
end

% ------------------------------------------------------------------------
function buildPhysical(sys)
% The circuit of the guide: filter, bridge, boost stage with a second load behind a switch, sensors and the digital controller.
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
NL = newline;
IM = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];  VM = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];  RES = 'ee_lib/Passive/Resistor';  CAP = 'ee_lib/Passive/Capacitor';  IND = 'ee_lib/Passive/Inductor';
MOS = find_system(['ee_lib/Semiconductors &' NL 'Converters'], 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^MOSFET\s*\(Ideal');
S2P = 'nesl_utility/Simulink-PS Converter';  P2S = 'nesl_utility/PS-Simulink Converter';
M = 'simulink/Math Operations/';  K = 'simulink/Sources/Constant';  GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  dn = {'Orientation', 'down'};
mains(sys);
add('simulink/Sources/In1', 'fault', at(40, 148, 30, 14));
sig(sys, 'fault/1', 'lost/1');
add(K, 'all_on', at(40, 200, 30, 30), 'Value', '1');  add([M 'Gain'], 'drop', at(120, 235, 80, 30), 'Gain', 'F_load_en');
add([M 'Add'], 'keep', at(240, 205, 20, 50), 'Inputs', '+-');  add(GO, 'To_keep', at(290, 218, 50, 24), 'GotoTag', 'keep');
join(sys, {'all_on/1','keep/1'; 'fault/1','drop/1'; 'drop/1','keep/2'; 'keep/1','To_keep/1'});
x = 520;
add(FR, 'At_v', at(x - 120, 198, 50, 24), 'GotoTag', 'v');  add(S2P, 'S2PS_v', at(x - 40, 200, 20, 20), 'Unit', 'V');
add('fl_lib/Electrical/Electrical Sources/Controlled Voltage Source', 'V_mains', at(x + 20, 190, 40, 40));
add(IND, 'L_f', at(x + 100, 70, 50, 20), 'l', 'L_f', 'r', 'R_f');
add(CAP, 'C_x', at(x + 200, 180, 20, 40), dn{:}, 'c', 'C_x', 'r', '0.01');  add(CAP, 'C_d', at(x + 270, 150, 20, 40), dn{:}, 'c', '2.2*C_x', 'r', '0.01');  add(RES, 'R_damp', at(x + 270, 230, 20, 40), dn{:}, 'R', 'R_damp');
xy = [360 120; 450 120; 360 290; 450 290];
for k = 1:4, add(DIO, sprintf('D%d', k), at(x + xy(k, 1), xy(k, 2), 30, 30), 'Orientation', 'up', 'Vf', 'V_f', 'Ron', 'R_d'); end
add(CAP, 'C_in', at(x + 540, 200, 20, 40), dn{:}, 'c', 'C_in', 'r', '0.01');  add(VM, 'V_rect', at(x + 610, 195, 40, 50));
add(IND, 'L1', at(x + 690, 70, 50, 20), 'l', 'L', 'r', 'R_L');  add(IM, 'I_L', at(x + 780, 60, 40, 40));
add(MOS{1}, 'Q1', at(x + 910, 200, 40, 50), 'Rds', 'R_on', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add(DIO, 'D5', at(x + 980, 72, 30, 30), 'Vf', 'V_D', 'Ron', 'R_bd');
add(CAP, 'C_bus', at(x + 1070, 200, 20, 40), dn{:}, 'c', 'C', 'r', 'ESR', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_start');
add(RES, 'R_stays', at(x + 1150, 200, 20, 40), dn{:}, 'R', 'R_stay');
add('ee_lib/Switches & Breakers/SPST Switch', 'S_load', at(x + 1240, 130, 40, 40), dn{:}, 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
add(RES, 'R_drops', at(x + 1250, 215, 20, 40), dn{:}, 'R', 'R_drop');  add(VM, 'V_bus', at(x + 1350, 195, 40, 50));
add(['ee_lib/Connectors &' NL 'References/Electrical Reference'], 'GND', at(x + 1065, 380, 30, 30));  add('nesl_utility/Solver Configuration', 'Solver', at(x + 1140, 380, 60, 30));
add(FR, 'At_q', at(x + 780, 213, 50, 24), 'GotoTag', 'q');  add(S2P, 'S2PS_q', at(x + 860, 215, 20, 20));
add(FR, 'At_f', at(x + 1300, 38, 50, 24), 'GotoTag', 'keep', 'Orientation', 'left');  add(S2P, 'S2PS_f', at(x + 1210, 40, 20, 20), 'Orientation', 'left');
w = {'S2PS_v','R1','V_mains','R1'; 'V_mains','L1','L_f','L1'; 'L_f','R1','C_x','L1'; 'C_x','L1','C_d','L1'; 'C_d','R1','R_damp','L1'; 'C_d','L1','D1','L1'; 'D1','L1','D3','R1'; ...
     'V_mains','R2','C_x','R1'; 'C_x','R1','R_damp','R1'; 'R_damp','R1','D2','L1'; 'D2','L1','D4','R1'; 'D1','R1','D2','R1'; 'D3','L1','D4','L1'; 'D2','R1','C_in','L1'; 'C_in','L1','V_rect','L1'; ...
     'V_rect','L1','L1','L1'; 'L1','R1','I_L','L1'; 'I_L','R2','Q1','R1'; 'Q1','R1','D5','L1'; 'D5','R1','C_bus','L1'; 'C_bus','L1','R_stays','L1'; 'R_stays','L1','S_load','L2'; ...
     'S_load','R1','R_drops','L1'; 'S_load','L2','V_bus','L1'; 'D4','L1','C_in','R1'; 'C_in','R1','V_rect','R2'; 'V_rect','R2','Q1','R2'; 'Q1','R2','C_bus','R1'; 'C_bus','R1','R_stays','R1'; ...
     'R_stays','R1','R_drops','R1'; 'R_drops','R1','V_bus','R2'; 'C_bus','R1','GND','L1'; 'C_bus','R1','Solver','R1'; 'S2PS_q','R1','Q1','L1'; 'S2PS_f','R1','S_load','L1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end
m = {'v_rect', 'V_rect', 'V', x + 680, 290;  'i', 'I_L', 'A', x + 860, 20;  'vo', 'V_bus', 'V', x + 1430, 290};
for j = 1:3
    add(P2S, ['PS_' m{j,1}], at(m{j,4}, m{j,5}, 30, 20), 'Unit', m{j,3});  add(GO, ['To_' m{j,1}], at(m{j,4} + 60, m{j,5} - 2, 50, 24), 'GotoTag', m{j,1});
    wire(sys, m{j,2}, 'R1', ['PS_' m{j,1}], 'L1');  sig(sys, ['PS_' m{j,1} '/1'], ['To_' m{j,1} '/1']);
end
sig(sys, 'At_v/1', 'S2PS_v/1');  sig(sys, 'At_q/1', 'S2PS_q/1');  sig(sys, 'At_f/1', 'S2PS_f/1');
buildController([sys '/Digital_Controller']);  set_param([sys '/Digital_Controller'], 'Position', at(900, 500, 180, 180));
c = {'v_rect', 'i', 'vo'};  o = {'q', '', 'Vc', 'state'};
for k = 1:3, add(FR, ['C_' c{k}], at(780, 458 + 60*k, 50, 24), 'GotoTag', c{k});  sig(sys, ['C_' c{k} '/1'], sprintf('Digital_Controller/%d', k)); end
for k = [1 3 4], add(GO, ['To_' o{k}], at(1160, 465 + 45*k, 50, 24), 'GotoTag', o{k});  sig(sys, sprintf('Digital_Controller/%d', k), ['To_' o{k} '/1']); end
add('simulink/Sinks/Terminator', 'unused_d', at(1160, 557, 20, 20));  sig(sys, 'Digital_Controller/2', 'unused_d/1');
outputs(sys, 'i', 1400);
end

% ------------------------------------------------------------------------
function mains(sys)
% Mains voltage. While the event "Line sag" or "Brownout" is active, the voltage is lower.
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';
add('simulink/Sources/Sine Wave', 'Sine', at(40, 40, 40, 30), 'Amplitude', 'V_ac*sqrt(2)', 'Frequency', '2*pi*f_line');
add('simulink/Sources/Constant', 'on', at(120, 90, 30, 30), 'Value', '1');
add([M 'Gain'], 'lost', at(120, 140, 80, 30), 'Gain', 'F_line_en');
add([M 'Add'], 'mains_ok', at(240, 90, 20, 70), 'Inputs', '+-');
add([M 'Product'], 'v_line', at(310, 45, 30, 50));
add('simulink/Signal Routing/Goto', 'To_v', at(380, 58, 50, 24), 'GotoTag', 'v');
join(sys, {'on/1','mains_ok/1'; 'lost/1','mains_ok/2'; 'Sine/1','v_line/1'; 'mains_ok/1','v_line/2'; 'v_line/1','To_v/1'});
end

function outputs(sys, i, x)
% The five outputs, in the order of the Scope channels.
o = {'v_ac_out', 'v'; 'i_choke_out', i; 'V_bus_out', 'vo'; 'V_c_out', 'Vc'; 'state_out', 'state'};
for j = 1:5
    blk(sys, 'simulink/Signal Routing/From', ['O_' o{j,2}], at(x, 495 + 45*j, 50, 24), 'GotoTag', o{j,2});
    blk(sys, 'simulink/Sinks/Out1', o{j,1}, at(x + 110, 500 + 45*j, 30, 14));
    sig(sys, ['O_' o{j,2} '/1'], [o{j,1} '/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Boost PFC with digital control';
m.Description = ['Input filter, diode bridge and boost converter with a digital controller: 12-bit converter, notch filter, voltage loop, multiplier with ' ...
    'mains feed-forward, current loop with duty feed-forward and a supervisor. As averaged equations and as a switching Simscape circuit. ' ...
    'All coefficients are calculated from the parts. fault_cmd = 1 applies the chosen event.'];
groups = {'gLine', 'Mains, bus and load'; 'gParts', 'Power stage'; 'gADC', 'Sensing and converter'; 'gLoop', 'Digital control'; 'gSup', 'Supervisor'; 'gFault', 'Event'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_ac',         'Mains voltage V_ac [V rms]',                    '230',   'gLine'
  'f_line',       'Mains frequency f_line [Hz]',                   '50',    'gLine'
  'V_o',          'Bus voltage V_o [V]',                           '400',   'gLine'
  'P_o',          'Load power P_o [W]',                            '1000',  'gLine'
  'f_sw_kHz',     'Switching and sampling frequency f_sw [kHz]',   '65',    'gParts'
  'L_uH',         'Choke L [uH]',                                  '380',   'gParts'
  'R_L_mOhm',     'Choke resistance R_L [mOhm]',                   '50',    'gParts'
  'R_on_mOhm',    'Transistor on-resistance R_on [mOhm]',          '80',    'gParts'
  'V_f',          'Bridge diode forward voltage V_f [V]',          '0.8',   'gParts'
  'R_d_mOhm',     'Bridge diode on-resistance R_d [mOhm]',         '20',    'gParts'
  'V_D',          'Boost diode forward voltage V_D [V]',           '1',     'gParts'
  'R_bd_mOhm',    'Boost diode on-resistance R_bd [mOhm]',         '50',    'gParts'
  'C_uF',         'Bus capacitor C [uF]',                          '820',   'gParts'
  'ESR_mOhm',     'Capacitor series resistance [mOhm]',            '100',   'gParts'
  'L_f_uH',       'Filter choke L_f [uH]',                         '100',   'gParts'
  'C_x_uF',       'Filter capacitor C_x [uF]',                     '1',     'gParts'
  'V_adc',        'Converter range V_adc [V]',                     '3.3',   'gADC'
  'N_adc',        'Converter resolution N_adc [bit]',              '12',    'gADC'
  'V_ac_fs',      'Rectified voltage at full scale [V]',           '450',   'gADC'
  'I_fs',         'Choke current at full scale [A]',               '25',    'gADC'
  'V_o_fs',       'Bus voltage at full scale [V]',                 '500',   'gADC'
  'f_ci_kHz',     'Current loop crossover f_ci [kHz]',             '4',     'gLoop'
  'f_cv',         'Voltage loop crossover f_cv [Hz]',              '12',    'gLoop'
  'K_m',          'Power per volt of V_c, K_m [W/V]',              '500',   'gLoop'
  'V_c_max',      'Upper limit of V_c [V]',                        '2.3',   'gLoop'
  'D_max',        'Upper limit of the duty cycle D_max',           '0.95',  'gLoop'
  'n_frac',       'Bits behind the point n_frac',                  '24',    'gLoop'
  'V_ovp',        'Over-voltage limit V_ovp [V]',                  '430',   'gSup'
  'I_ocp',        'Over-current limit I_ocp [A]',                  '22',    'gSup'
  'V_uvlo',       'Mains too low below V_uvlo [V rms]',            '75',    'gSup'
  'V_run',        'Bus voltage for RUN, V_run [V]',                '360',   'gSup'
  'ramp_Vs',      'Soft-start ramp [V/s]',                         '750',   'gSup'
  't_reset',      'Time of a manual reset [s]',                    '50',    'gSup'
  'P_low_pct',    'Load step: load power left [%]',                '50',    'gFault'
  'V_sag',        'Line sag: mains voltage [V rms]',               '115',   'gFault'
  'V_brown',      'Brownout: mains voltage [V rms]',               '60',    'gFault'};
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'notch_mode', 'Prompt', 'Notch filter for twice the mains frequency', 'TypeOptions', {'On', 'Off'}, ...
    'Value', 'On', 'Evaluate', 'on', 'Container', 'gLoop');
m.addParameter('Type', 'popup', 'Name', 'start_mode', 'Prompt', 'Start of the simulation', 'TypeOptions', {'Running', 'Cold start'}, ...
    'Value', 'Running', 'Evaluate', 'on', 'Container', 'gSup');
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Event applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'Load step', 'Line sag', 'Brownout'}, ...
    'Value', 'Load step', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'f_sw = f_sw_kHz*1e3;  T = 1/f_sw;  T_v = 10*T;  L = L_uH*1e-6;  C = C_uF*1e-6;  ESR = ESR_mOhm*1e-3;', ...
  'R_L = R_L_mOhm*1e-3;  R_on = R_on_mOhm*1e-3;  R_d = R_d_mOhm*1e-3;  R_bd = R_bd_mOhm*1e-3;', ...
  'L_f = L_f_uH*1e-6;  R_f = 0.1;  C_x = C_x_uF*1e-6;  R_damp = 0.8*sqrt(L_f/C_x);  C_in = 0.47e-6;', ...
  'H_ac = V_adc/V_ac_fs;  H_i = V_adc/I_fs;  H_v = V_adc/V_o_fs;', ...
  'w_i = 2*pi*f_ci_kHz*1e3;  Kp_i = w_i*L/V_o/sqrt(1.01)/H_i;  Ki_i = Kp_i*w_i/10;  b0_i = Kp_i + Ki_i*T/2;  b1_i = -Kp_i + Ki_i*T/2;', ...
  'w_v = 2*pi*f_cv;  Kp_v = w_v*C*V_o/(K_m*H_v)/sqrt(1 + 1/16);  Ki_v = Kp_v*w_v/4;  b0_v = Kp_v + Ki_v*T_v/2;  b1_v = -Kp_v + Ki_v*T_v/2;', ...
  'b0_i = round(b0_i*2^n_frac)/2^n_frac;  b1_i = round(b1_i*2^n_frac)/2^n_frac;  b0_v = round(b0_v*2^n_frac)/2^n_frac;  b1_v = round(b1_v*2^n_frac)/2^n_frac;', ...
  'K_mul = H_i*K_m*H_ac;  I_ref_max = 20;  N_avg = round(1/(2*f_line*T_v));', ...
  'w0 = 2*pi*2*f_line*T_v;  al = sin(w0)/2;  if notch_mode == 1, n_num = [1 -2*cos(w0) 1]/(1 + al);  n_den = [1 -2*cos(w0)/(1 + al) (1 - al)/(1 + al)]; else, n_num = [1 0 0];  n_den = [1 0 0]; end', ...
  'running = double(start_mode == 1);  if running, V_start = V_o;  V_c0 = P_o/0.965/K_m;  V_sq0 = (V_ac*H_ac)^2; else, V_start = sqrt(2)*V_ac;  V_c0 = 0;  V_sq0 = 0; end', ...
  'V_on = V_uvlo + 5;  t_soft_max = 0.3;', ...
  'P_low = P_low_pct/100;  R_stay = V_o^2/(P_o*P_low);  R_drop = V_o^2/(P_o*(1 - P_low));  R_s = R_L + (R_on + R_bd)/2;', ...
  'F_load_en = double(fault_mode == 2);  F_line_en = double(fault_mode == 3)*(1 - V_sag/V_ac) + double(fault_mode == 4)*(1 - V_brown/V_ac);', ...
  'assert(V_o > sqrt(2)*V_ac, ''A boost converter needs a bus voltage above the peak of the mains.'');', ...
  'assert(P_low > 0 && P_low < 1, ''The load power left must be between 0 and 100 %.'');', ...
  'assert(f_ci_kHz*1e3 < f_sw/8, ''The current loop is too fast for this sampling frequency.'');', ...
  'assert(V_ovp < V_o_fs && I_ocp < I_fs, ''The protection limits must be inside the converter range.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, mode)
t = ts.Time;  d = squeeze(ts.Data);  if size(d, 1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu, :);
q = cumtrapz(t, d);  e = 0:1e-5:t(end);  a = diff(interp1(t, q, e))/1e-5;        % average over 10 us
r.t = e(1:end-1).' + 5e-6;  r.v = a(:, 1:2);  r.i = a(:, 3:4);  r.vo = a(:, 5:6);  r.vc = a(:, 7:8);  r.state = round(a(:, 9:10));
h = r.t > t_fault - 0.02 & r.t < t_fault;  f = r.t > t_fault;
x = r.i(h, :).*sign(r.v(h, :));  F = abs(fft(x));  thd = 100*sqrt(sum(F(3:41, :).^2))./F(2, :);  rms_ = sqrt(mean(x.^2));
meas = [mean(r.v(h, :).*x); rms_; mean(r.v(h, :).*x)./(rms_.*sqrt(mean(r.v(h, :).^2))); thd; max(r.vo(h, :)) - min(r.vo(h, :)); mean(r.vc(h, :)); ...
        min(r.vo(f, :)); max(r.vo(f, :)); max(r.i(f, :)); r.state(end, :)];
names = {'before: input power [W]'; 'before: choke current [A rms]'; 'before: PF of the choke current'; 'before: THD of it, n = 2..40 [%]'; 'before: bus ripple [V p-p]'; 'before: mean V_c [V]'; ...
         'lowest bus voltage [V]'; 'highest bus voltage [V]'; 'highest choke current [A]'; 'state at the end'};
fprintf('\n%-34s %10s %10s\n', ['Event: ' mode], 'equations', 'Simscape');
for j = 1:10, fprintf('%-34s %10.4g %10.4g\n', names{j}, meas(j, :)); end
r.table = array2table(meas, 'RowNames', names, 'VariableNames', {'equations', 'Simscape'});
r.rms_diff_pct = 100*sqrt(mean((r.vo(:, 1) - r.vo(:, 2)).^2))/400;
fprintf('Bus voltage, rms difference between the models: %.2f %%\n', r.rms_diff_pct);
if r.rms_diff_pct > 1.5
    warning('PFC:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(r, t_fault, fault_name, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 980]);
tl = tiledlayout(fig, 5, 1, 'TileSpacing', 'compact');
data  = {r.v, r.i, r.vo, r.vc, r.state};
label = {'CH1 v_{ac} (V)', 'CH2 i_{choke} (A)', 'CH3 V_{bus} (V)', 'CH4 V_c (V)', 'CH5 state (-)'};
for k = 1:5
    ax = nexttile(tl);
    h = plot(ax, r.t*1e3, data{k}(:, 2), r.t*1e3, data{k}(:, 1), '--', 'LineWidth', 1.1);
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [0 r.t(end)]*1e3);  xline(ax, (t_fault + [0 0.04])*1e3, ':');
    if k == 1, lg = legend(ax, h, {'Simscape', 'Equations'}, 'Orientation', 'horizontal');  lg.Layout.Tile = 'north'; end
    if k == 5, ylim(ax, [-0.3 3.3]);  yticks(ax, 0:3); end
end
xlabel(tl, 'Time (ms)');
title(tl, sprintf('Digital PFC, 1 kW, 230 V AC: "%s" from %g to %g ms (currents averaged over 10 us)', fault_name, t_fault*1e3, t_fault*1e3 + 40), 'Interpreter', 'none');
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

function join(sys, c)
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
end

function wire(sys, a, ka, b, kb)
% Physical connection. Port keys: L1, R2, ... (LConn or RConn, with its number).
add_line(sys, pport([sys '/' a], ka), pport([sys '/' b], kb), 'autorouting', 'smart');
end

function h = pport(block, key)
ph = get_param(block, 'PortHandles');
h = ph.([key(1) 'Conn'])(str2double(key(2:end)));
end
