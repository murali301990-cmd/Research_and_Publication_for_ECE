function r = build_PFC_G6_Buck_SingleStage()
%BUILD_PFC_G6_BUCK_SINGLESTAGE  60 W, 48 V lamp supply with one PFC stage in three forms: buck, buck-boost, flyback.
%   Creates PFC_G6_Buck_SingleStage.slx next to this file, runs it, prints both models next to each other,
%   saves PFC_G6_Buck_SingleStage_waveforms.png and opens a 4-channel Scope.
%
%   The masked block Lamp_PFC_Cell holds two models of the same converter. The mask picks the circuit:
%     Behavioral_Simulink : energy of one switching period, no switching
%     Physical_Simscape   : Simscape Electrical circuit, one variant for each choice, switching at f_sw
%   Both work with a fixed on-time in discontinuous conduction and use the same voltage loop. The Scope overlays them.
%   To build it by mouse, step by step, follow PFC_G6_Buck_SingleStage_HandsOn_RevA.pdf.
%
%   Needs Simulink, Simscape and Simscape Electrical (tested in R2026b). A run takes a few minutes.
%   Re-running overwrites the .slx.

mdl     = 'PFC_G6_Buck_SingleStage';
here    = fileparts(mfilename('fullpath'));
t_fault = 0.04;      % fault_cmd is 1 for 20 ms from here, a zero crossing of the line
t_stop  = 0.12;

load_system('simulink'); load_system('ee_lib'); load_system('fl_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');   % the old .slx is about to be overwritten
new_system(mdl);
warning(ws);

cell_ = [mdl '/Lamp_PFC_Cell'];
add_block('built-in/Subsystem', cell_, 'Position', [220 80 400 400]);
buildBehavioral([cell_ '/Behavioral_Simulink']);
buildPhysical([cell_ '/Physical_Simscape']);
blk(cell_, 'simulink/Sources/In1', 'fault_cmd', at(40, 200, 30, 14));
set_param([cell_ '/Behavioral_Simulink'], 'Position', at(200, 60, 180, 120));
set_param([cell_ '/Physical_Simscape'], 'Position', at(200, 260, 180, 120));
models = {'Behavioral_Simulink', 'Physical_Simscape'};  suffix = {'_beh', '_ee'};
names = {'v_ac', 'i_line', 'v_Q', 'V_out'};
for k = 1:2, sig(cell_, 'fault_cmd/1', [models{k} '/1']); end
for j = 1:4
    for k = 1:2
        blk(cell_, 'simulink/Sinks/Out1', [names{j} suffix{k}], at(500, 40 + 200*(k-1) + 32*j, 30, 14));
        set_param([cell_ '/' names{j} suffix{k}], 'Port', num2str(2*j - 2 + k));
        sig(cell_, sprintf('%s/%d', models{k}, j), [names{j} suffix{k} '/1']);
    end
end
createMask(cell_);

%% top level: 20 ms fault pulse, scope, log
blk(mdl, 'simulink/Sources/Pulse Generator', 'Fault_Pulse', at(80, 225, 40, 30), 'Period', '1', 'PulseWidth', '2', 'PhaseDelay', num2str(t_fault));
sig(mdl, 'Fault_Pulse/1', 'Lamp_PFC_Cell/1');
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', at(640, 90, 50, 300));
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
for k = 1:4
    m = sprintf('Mux_%d', k);
    blk(mdl, 'simulink/Signal Routing/Mux', m, at(540, 75*k + 20, 5, 40), 'Inputs', '2');
    a = sig(mdl, sprintf('Lamp_PFC_Cell/%d', 2*k), [m '/1']);      % Simscape first, the equations on top
    b = sig(mdl, sprintf('Lamp_PFC_Cell/%d', 2*k-1), [m '/2']);
    set_param(a, 'Name', 'Simscape');  set_param(b, 'Name', 'Equations');
    sig(mdl, [m '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', at(540, 480, 5, 130), 'Inputs', '8');
for k = 1:8, sig(mdl, sprintf('Lamp_PFC_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', at(600, 530, 80, 30), 'VariableName', 'pfc', 'SaveFormat', 'Timeseries');
sig(mdl, 'Mux_log/1', 'Log/1');
set_param(mdl, 'Solver', 'ode23tb', 'StopTime', num2str(t_stop), 'MaxStep', '2e-7', 'RelTol', '1e-5', 'ReturnWorkspaceOutputs', 'on');
titles = {'CH1  v_ac', 'CH2  i_line without switching ripple', 'CH3  transistor voltage (equations: highest value)', 'CH4  V_out'};  units = {'V', 'A', 'V', 'V'};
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
circuits = {'Buck', 'Buck-boost', 'Flyback'};
jobs = {1, 'None', 0.04; 2, 'None', 0.04; 3, 'Load drops', t_stop; 3, 'Mains lost', t_stop};  r = cell(1, 4);
for k = 1:4                                       % the default choice runs last and stays on the Scope
    set_param(cell_, 'circuit', circuits{jobs{k, 1}}, 'fault_mode', jobs{k, 2});
    set_param(mdl, 'StopTime', num2str(jobs{k, 3}));
    out = sim(mdl);
    r{k} = evaluate(out.pfc, t_fault, circuits{jobs{k, 1}}, jobs{k, 2});
end
plotWaveforms(r, t_fault, circuits, fullfile(here, [mdl '_waveforms.png']));
save_system(mdl, fullfile(here, [mdl '.slx']));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildBehavioral(sys)
% Energy of one switching period, discontinuous conduction. kb = 1 for the buck, kf = 1 for the flyback, else 0. n = 1 without transformer.
%   u    = max(0, |v| - 2 V_f - kb V_o)      voltage across the choke while the transistor is on
%   I_pk = d T_s u / L,   i = d I_pk / 2     peak and mean of the current taken from the line
%   d_2  = d u / (n (V_o + V_D))             share of the period with the current falling
%   P    = (u + kb V_o) i - V_D n I_pk d_2/2 - R_1 I_pk^2 d/3 - R_2 (n I_pk)^2 d_2/3 - P_clamp,   C dV/dt = P/V - V/R_lamp
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  X = [M 'Product'];  K = 'simulink/Sources/Constant';
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  SAT = 'simulink/Discontinuities/Saturation';
mains(sys);
add('simulink/Sources/In1', 'fault', at(40, 148, 30, 14));  sig(sys, 'fault/1', 'lost/1');
voltageLoop(sys, 280);
y = 560;
add(FR, 'P_v', at(40, y + 18, 50, 24), 'GotoTag', 'v');  add([M 'Abs'], 'abs_v', at(120, y + 15, 30, 30));
add(K, 'V_against', at(115, y + 75, 100, 30), 'Value', '2*V_f + kb*V_o');  add(A, 'u_raw', at(250, y + 10, 20, 90), 'Inputs', '+-');
add(SAT, 'u', at(300, y + 40, 30, 30), 'UpperLimit', '1e4', 'LowerLimit', '0');
add(FR, 'P_d', at(290, y + 108, 50, 24), 'GotoTag', 'd');  add(X, 'du', at(380, y + 50, 30, 60));
add(G, 'I_pk', at(450, y + 65, 60, 30), 'Gain', 'T_s/L');  add(X, 'd_Ipk', at(550, y + 90, 30, 60));
add(G, 'i_mean', at(620, y + 105, 50, 30), 'Gain', '0.5');  add(G, 'd_2', at(450, y + 5, 90, 30), 'Gain', '1/(n*(V_o + V_D))');
add(X, 'sq_1', at(720, y + 90, 30, 60));  add(X, 'd2_Ipk', at(620, y + 10, 30, 60));  add(X, 'sq_2', at(720, y + 10, 30, 60));
% power taken from the rectified line, and the five losses
add(K, 'V_help', at(450, y - 115, 60, 30), 'Value', 'kb*V_o');  add(A, 'u_all', at(560, y - 110, 20, 80), 'Inputs', '++');
add(X, 'p_1', at(820, y - 80, 30, 60));
add(G, 'by_VD', at(820, y + 25, 90, 30), 'Gain', 'V_D*n/2');  add(G, 'by_R2', at(820, y + 75, 90, 30), 'Gain', 'R_2*n^2/3');  add(G, 'by_R1', at(820, y + 125, 90, 30), 'Gain', 'R_1/3');
add(X, 'I_sq', at(620, y + 190, 30, 60));  add(G, 'k_leak', at(690, y + 205, 110, 30), 'Gain', '0.5*L_leak*f_sw*R_cl');  add('simulink/Math Operations/Bias', 'plus_VR', at(830, y + 205, 60, 30), 'Bias', '(n*V_o/2)^2');
add([M 'Sqrt'], 'V_root', at(920, y + 205, 30, 30));  add('simulink/Math Operations/Bias', 'V_clamp', at(980, y + 205, 60, 30), 'Bias', 'n*V_o/2');
add(X, 'V_sq', at(1080, y + 190, 30, 60));  add(G, 'by_Rcl', at(1140, y + 205, 60, 30), 'Gain', 'kf/R_cl');  add([M 'MinMax'], 'P_clamp', at(1240, y + 150, 30, 60), 'Function', 'min', 'Inputs', '2');
add(A, 'P_out', at(1000, y - 85, 20, 270), 'Inputs', '+----');
add(FR, 'P_vo', at(1040, y + 98, 50, 24), 'GotoTag', 'vo');  add(X, 'i_in', at(1120, y + 20, 30, 70), 'Inputs', '*/');
add(G, 'by_R', at(1180, y + 100, 60, 30), 'Gain', 'P_o/V_o^2');  add(X, 'i_lamp', at(1300, y + 85, 30, 50));
add(K, 'full', at(1080, y + 330, 40, 30), 'Value', '1');  add(G, 'less', at(1050, y + 380, 100, 30), 'Gain', 'F_load_en*(1 - P_low)');  add(A, 'share', at(1200, y + 325, 20, 90), 'Inputs', '+-');
add(A, 'i_C', at(1380, y + 40, 20, 90), 'Inputs', '+-');  add(G, 'by_C', at(1430, y + 70, 50, 30), 'Gain', '1/C');
add('simulink/Continuous/Integrator', 'V_out', at(1510, y + 70, 30, 30), 'InitialCondition', 'V_o', 'LimitOutput', 'on', 'UpperSaturationLimit', '1e4', 'LowerSaturationLimit', '0.1');
add(GO, 'To_vo', at(1580, y + 73, 50, 24), 'GotoTag', 'vo');
c = {'P_v/1','abs_v/1'; 'abs_v/1','u_raw/1'; 'V_against/1','u_raw/2'; 'u_raw/1','u/1'; 'u/1','du/1'; 'P_d/1','du/2'; 'du/1','I_pk/1'; 'du/1','d_2/1'; ...
     'I_pk/1','d_Ipk/1'; 'P_d/1','d_Ipk/2'; 'd_Ipk/1','i_mean/1'; 'I_pk/1','d2_Ipk/2'; 'd_2/1','d2_Ipk/1'; 'I_pk/1','sq_1/1'; 'd_Ipk/1','sq_1/2'; 'd2_Ipk/1','sq_2/1'; 'I_pk/1','sq_2/2'; ...
     'u/1','u_all/2'; 'V_help/1','u_all/1'; 'u_all/1','p_1/1'; 'i_mean/1','p_1/2'; 'd2_Ipk/1','by_VD/1'; 'sq_2/1','by_R2/1'; 'sq_1/1','by_R1/1'; ...
     'I_pk/1','I_sq/1'; 'I_pk/1','I_sq/2'; 'I_sq/1','k_leak/1'; 'k_leak/1','plus_VR/1'; 'plus_VR/1','V_root/1'; 'V_root/1','V_clamp/1'; 'V_clamp/1','V_sq/1'; 'V_clamp/1','V_sq/2'; 'V_sq/1','by_Rcl/1'; ...
     'by_Rcl/1','P_clamp/2'; 'p_1/1','P_clamp/1'; 'p_1/1','P_out/1'; 'by_VD/1','P_out/2'; 'by_R2/1','P_out/3'; 'by_R1/1','P_out/4'; 'P_clamp/1','P_out/5'; ...
     'P_out/1','i_in/1'; 'P_vo/1','i_in/2'; 'P_vo/1','by_R/1'; 'by_R/1','i_lamp/1'; 'full/1','share/1'; 'fault/1','less/1'; 'less/1','share/2'; 'share/1','i_lamp/2'; ...
     'i_in/1','i_C/1'; 'i_lamp/1','i_C/2'; 'i_C/1','by_C/1'; 'by_C/1','V_out/1'; 'V_out/1','To_vo/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
% line current with its sign, and the highest transistor voltage: |v|, plus V_o for the buck-boost, plus the clamp voltage for the flyback
add(FR, 'S_pol', at(1230, 890, 50, 24), 'GotoTag', 'v');  add('simulink/Discontinuities/Relay', 'sign', at(1310, 887, 40, 30), 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '1', 'OffOutputValue', '-1');
add(X, 'i_line', at(1390, 870, 30, 60));  add(G, 'if_fly', at(1160, 1025, 60, 30), 'Gain', 'kf');  add(K, 'if_bb', at(1150, 1075, 90, 30), 'Value', '(1 - kb - kf)*(V_o + V_D)');
add(A, 'v_Q', at(1390, 990, 20, 130), 'Inputs', '+++');
c = {'S_pol/1','sign/1'; 'i_mean/1','i_line/1'; 'sign/1','i_line/2'; 'abs_v/1','v_Q/1'; 'V_clamp/1','if_fly/1'; 'if_fly/1','v_Q/2'; 'if_bb/1','v_Q/3'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
outputs(sys, {'i_line/1', 'v_Q/1'}, 840);
end

% ------------------------------------------------------------------------
function buildPhysical(sys)
% Bridge, one of three power stages, output capacitor and lamp. The mask variable "circuit" picks the active stage.
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
NL = newline;
IM = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];  VM = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
S2P = 'nesl_utility/Simulink-PS Converter';  P2S = 'nesl_utility/PS-Simulink Converter';
M = 'simulink/Math Operations/';  G = [M 'Gain'];  A = [M 'Add'];  K = 'simulink/Sources/Constant';
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';
mains(sys);
add('simulink/Sources/In1', 'fault', at(40, 148, 30, 14));
sig(sys, 'fault/1', 'lost/1');
voltageLoop(sys, 280);
% PWM
add(FR, 'C_d', at(40, 603, 50, 24), 'GotoTag', 'd');
add(['simulink/Sources/Repeating' NL 'Sequence'], 'Carrier', at(45, 660, 40, 30), 'rep_seq_t', '[0 0.5 1]*T_s', 'rep_seq_y', '[0 1 0]');
add(A, 'compare', at(140, 595, 20, 100), 'Inputs', '+-');
add('simulink/Discontinuities/Relay', 'PWM', at(200, 630, 40, 30), 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '15', 'OffOutputValue', '0');
add(GO, 'To_gate', at(280, 633, 50, 24), 'GotoTag', 'gate');
sig(sys, 'C_d/1', 'compare/1');  sig(sys, 'Carrier/1', 'compare/2');  sig(sys, 'compare/1', 'PWM/1');  sig(sys, 'PWM/1', 'To_gate/1');
% mains, bridge, power stage, output
x = 1000;
add(FR, 'At_v', at(x - 120, 198, 50, 24), 'GotoTag', 'v');  add(S2P, 'S2PS_v', at(x - 40, 200, 20, 20), 'Unit', 'V');
add('fl_lib/Electrical/Electrical Sources/Controlled Voltage Source', 'V_ac', at(x + 20, 190, 40, 40));
add(IM, 'I_line', at(x + 110, 60, 40, 40));
xy = [230 130; 320 130; 230 300; 320 300];
for k = 1:4, add(DIO, sprintf('D%d', k), at(x + xy(k,1), xy(k,2), 30, 30), 'Orientation', 'up', 'Vf', 'V_f', 'Ron', 'R_d'); end
powerStage([sys '/Power_Stage']);  set_param([sys '/Power_Stage'], 'Position', at(x + 480, 100, 160, 220));
add(FR, 'At_gate', at(x + 390, 198, 50, 24), 'GotoTag', 'gate');  add(GO, 'To_vq', at(x + 700, 40, 50, 24), 'GotoTag', 'vq');
add('ee_lib/Passive/Capacitor', 'C_out', at(x + 780, 215, 20, 40), 'Orientation', 'down', 'c', 'C', 'r', 'ESR', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_o');
add('ee_lib/Passive/Resistor', 'Lamp_stays', at(x + 860, 215, 20, 40), 'Orientation', 'down', 'R', 'V_o^2/(P_o*P_low)');
add('ee_lib/Switches & Breakers/SPST Switch', 'S_load', at(x + 950, 140, 40, 40), 'Orientation', 'down', 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
add('ee_lib/Passive/Resistor', 'Lamp_drops', at(x + 960, 225, 20, 40), 'Orientation', 'down', 'R', 'V_o^2/(P_o*(1 - P_low))');
add(VM, 'V_meter', at(x + 1060, 205, 40, 50));
add(['ee_lib/Connectors &' NL 'References/Electrical Reference'], 'Earth', at(x + 325, 430, 30, 30));
add('nesl_utility/Solver Configuration', 'Solver', at(x + 390, 435, 60, 30));
add(FR, 'At_f', at(x + 770, 48, 50, 24), 'GotoTag', 'keep');  add(S2P, 'S2PS_f', at(x + 860, 50, 20, 20));
for q = {'PS_i', 'A', 'i_raw', 190, 10; 'PS_vo', 'V', 'vo', 1130, 300}.'
    add(P2S, q{1}, at(x + q{4}, q{5}, 30, 20), 'Unit', q{2});  add(GO, ['To_' q{3}], at(x + q{4} + 60, q{5} - 2, 50, 24), 'GotoTag', q{3});  sig(sys, [q{1} '/1'], ['To_' q{3} '/1']);
end
w = {'S2PS_v','R1','V_ac','R1'; 'V_ac','L1','I_line','L1'; 'I_line','R2','D3','R1'; 'D3','R1','D1','L1'; 'V_ac','R2','D4','R1'; 'D4','R1','D2','L1'; ...
     'D1','R1','D2','R1'; 'D2','R1','Power_Stage','L1'; 'D3','L1','D4','L1'; 'D4','L1','Power_Stage','L2'; 'D4','L1','Earth','L1'; 'Earth','L1','Solver','R1'; ...
     'Power_Stage','R1','C_out','L1'; 'C_out','L1','Lamp_stays','L1'; 'Lamp_stays','L1','S_load','L2'; 'S_load','R1','Lamp_drops','L1'; 'S_load','L2','V_meter','L1'; ...
     'Power_Stage','R2','C_out','R1'; 'C_out','R1','Lamp_stays','R1'; 'Lamp_stays','R1','Lamp_drops','R1'; 'Lamp_drops','R1','V_meter','R2'; ...
     'S2PS_f','R1','S_load','L1'; 'I_line','R1','PS_i','L1'; 'V_meter','R1','PS_vo','L1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end
add(K, 'all_on', at(40, 190, 30, 30), 'Value', '1');  add(G, 'drop', at(120, 225, 80, 30), 'Gain', 'F_load_en');
add(A, 'keep', at(240, 195, 20, 50), 'Inputs', '+-');  add(GO, 'To_keep', at(290, 208, 50, 24), 'GotoTag', 'keep');
sig(sys, 'all_on/1', 'keep/1');  sig(sys, 'fault/1', 'drop/1');  sig(sys, 'drop/1', 'keep/2');  sig(sys, 'keep/1', 'To_keep/1');
sig(sys, 'At_v/1', 'S2PS_v/1');  sig(sys, 'At_f/1', 'S2PS_f/1');  sig(sys, 'At_gate/1', 'Power_Stage/1');  sig(sys, 'Power_Stage/1', 'To_vq/1');
% the current pulses, smoothed as an EMI filter would do
add(FR, 'O_i', at(1310, 660, 50, 24), 'GotoTag', 'i_raw');  add('simulink/Continuous/Transfer Fcn', 'EMI_filter', at(1400, 652, 80, 40), 'Numerator', '[1]', 'Denominator', '[5e-5 1]');
sig(sys, 'O_i/1', 'EMI_filter/1');  add(FR, 'O_vq', at(1500, 750, 50, 24), 'GotoTag', 'vq');
outputs(sys, {'EMI_filter/1', 'O_vq/1'}, 560);
end

% ------------------------------------------------------------------------
function powerStage(sys)
% Variant subsystem: ports L1, L2 = rectified line plus and minus, R1, R2 = output plus and minus, input = gate voltage, output = transistor voltage.
add_block('simulink/Ports & Subsystems/Variant Subsystem', sys);
Simulink.SubSystem.deleteContents(sys);
stagePorts(sys);
name = {'Buck', 'Buck_boost', 'Flyback'};
for k = 1:3
    c = [sys '/' name{k}];
    add_block('built-in/Subsystem', c, 'Position', at(250, 40 + 120*(k - 1), 160, 90));
    stagePorts(c);
    circuit(c, k);
    set_param(c, 'VariantControl', sprintf('circuit == %d', k));
end
end

function stagePorts(sys)
blk(sys, 'simulink/Sources/In1', 'gate', at(40, 400, 30, 14));  blk(sys, 'simulink/Sinks/Out1', 'v_Q', at(1000, 460, 30, 14));
p = {'line_plus', 40, 60, 'Left'; 'line_minus', 40, 330, 'Left'; 'out_plus', 1000, 90, 'Right'; 'out_minus', 1000, 330, 'Right'};
for k = 1:4, add_block('nesl_utility/Connection Port', [sys '/' p{k, 1}], 'Position', at(p{k, 2}, p{k, 3}, 30, 14), 'Side', p{k, 4}); end
for k = 3:4, set_param([sys '/' p{k, 1}], 'Orientation', 'left'); end
end

function circuit(sys, k)
% Circuit k of the guide.
NL = newline;  D = ['ee_lib/Semiconductors &' NL 'Converters'];  VM = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];
MOS = find_system(D, 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^MOSFET\s*\(Ideal');
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
fast  = @(p, o) add([D '/Diode'], 'D5', p, 'Orientation', o, 'Vf', 'V_D', 'Ron', 'R_bd');
choke = @(n, p, o, l, r) add('ee_lib/Passive/Inductor', n, p, 'Orientation', o, 'l', l, 'r', r);
q = {250, 100; 250, 100; 480, 230};  x = q{k, 1};  y = q{k, 2};
add(MOS{1}, 'Q1', at(x, y, 40, 50), 'Rds', 'R_on', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add('nesl_utility/Simulink-PS Converter', 'S2PS_q', at(x - 50, y + 15, 20, 20));  sig(sys, 'gate/1', 'S2PS_q/1');  wire(sys, 'S2PS_q', 'R1', 'Q1', 'L1');
add(VM, 'V_Q', at(x + 110, y + 160, 40, 50));  add('nesl_utility/PS-Simulink Converter', 'PS_vq', at(900, 457, 30, 20), 'Unit', 'V');
wire(sys, 'V_Q', 'R1', 'PS_vq', 'L1');  sig(sys, 'PS_vq/1', 'v_Q/1');
P = {'line_plus', 'R1'};  N = {'line_minus', 'R1'};  B = {'out_plus', 'R1'};  O = {'out_minus', 'R1'};
switch k
case 1
    fast(at(480, 220, 30, 30), 'up');  choke('L1', at(620, 87, 50, 20), 'right', 'L', 'R_L');
    w = {P, {'Q1','R1'}; {'Q1','R2'}, {'D5','R1'}; {'Q1','R2'}, {'L1','L1'}; {'L1','R1'}, B; N, {'D5','L1'}; {'D5','L1'}, O};
case 2                                                                  % the output is upside down: its plus side is the line minus
    choke('L1', at(480, 200, 20, 50), 'down', 'L', 'R_L');  fast(at(700, 180, 30, 30), 'left');
    w = {P, {'Q1','R1'}; {'Q1','R2'}, {'L1','L1'}; {'L1','R1'}, N; {'Q1','R2'}, {'D5','R1'}; N, B; {'D5','L1'}, O};
case 3
    choke('L_leak', at(260, 57, 50, 20), 'right', 'L_leak', '0.01');  choke('L_m', at(430, 90, 20, 50), 'down', 'L', 'R_L');
    add('fl_lib/Electrical/Electrical Elements/Ideal Transformer', 'T1', at(620, 85, 50, 80), 'n', 'n');  fast(at(780, 150, 30, 30), 'right');
    add('ee_lib/Passive/Capacitor', 'C_clamp', at(180, 110, 20, 40), 'Orientation', 'down', 'c', 'C_cl', 'r', '0.1', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'n*V_o');
    add('ee_lib/Passive/Resistor', 'R_clamp', at(250, 110, 20, 40), 'Orientation', 'down', 'R', 'R_cl');
    add([D '/Diode'], 'D_clamp', at(175, 190, 30, 30), 'Orientation', 'up', 'Vf', '0.8', 'Ron', '0.05');
    add(['ee_lib/Connectors &' NL 'References/Electrical Reference'], 'Earth_2', at(860, 400, 30, 30));
    w = {P, {'C_clamp','L1'}; {'C_clamp','L1'}, {'R_clamp','L1'}; P, {'L_leak','L1'}; {'L_leak','R1'}, {'L_m','L1'}; {'L_m','L1'}, {'T1','L1'}; {'L_m','R1'}, {'T1','L2'}; ...
         {'L_m','R1'}, {'Q1','R1'}; {'Q1','R1'}, {'D_clamp','L1'}; {'D_clamp','R1'}, {'C_clamp','R1'}; {'C_clamp','R1'}, {'R_clamp','R1'}; N, {'Q1','R2'}; ...
         {'T1','R2'}, {'D5','L1'}; {'D5','R1'}, B; {'T1','R1'}, O; O, {'Earth_2','L1'}};
end
for j = 1:size(w, 1), wire(sys, w{j,1}{1}, w{j,1}{2}, w{j,2}{1}, w{j,2}{2}); end
wire(sys, 'Q1', 'R1', 'V_Q', 'L1');  wire(sys, 'Q1', 'R2', 'V_Q', 'R2');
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
% Slow output voltage loop. Its output is the share of on-time d, the same for the whole half wave. Above V_ovp the switching stops.
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  FR = 'simulink/Signal Routing/From';
add('simulink/Sources/Constant', 'V_set', at(195, y - 5, 40, 30), 'Value', 'V_o');
add(FR, 'L_vo', at(40, y + 58, 50, 24), 'GotoTag', 'vo');
add('simulink/Continuous/Transfer Fcn', 'Sense', at(130, y + 50, 80, 40), 'Numerator', '[1]', 'Denominator', '[2e-7 1]');
add(A, 'vo_error', at(280, y - 10, 20, 100), 'Inputs', '+-');
add(G, 'Kp_v', at(350, y - 5, 50, 30), 'Gain', 'Kp_v');  add(G, 'Ki_v', at(350, y + 60, 50, 30), 'Gain', 'Ki_v');
add('simulink/Continuous/Integrator', 'Int_v', at(430, y + 60, 30, 30), 'InitialCondition', 'd_0', 'LimitOutput', 'on', 'UpperSaturationLimit', 'd_max', 'LowerSaturationLimit', '0');
add(A, 'd_sum', at(500, y, 20, 80), 'Inputs', '++');
add('simulink/Discontinuities/Saturation', 'd_limit', at(550, y + 25, 30, 30), 'UpperLimit', 'd_max', 'LowerLimit', '0');
add('simulink/Discontinuities/Relay', 'OVP', at(545, y + 105, 40, 30), 'OnSwitchValue', 'V_ovp', 'OffSwitchValue', 'V_ovp - 3', 'OnOutputValue', '0', 'OffOutputValue', '1');
add([M 'Product'], 'd_ok', at(630, y + 30, 30, 60));  add('simulink/Signal Routing/Goto', 'To_d', at(700, y + 48, 50, 24), 'GotoTag', 'd');
c = {'V_set/1','vo_error/1'; 'L_vo/1','Sense/1'; 'Sense/1','vo_error/2'; 'vo_error/1','Kp_v/1'; 'vo_error/1','Ki_v/1'; 'Ki_v/1','Int_v/1'; 'Kp_v/1','d_sum/1'; 'Int_v/1','d_sum/2'; ...
     'd_sum/1','d_limit/1'; 'd_limit/1','d_ok/1'; 'Sense/1','OVP/1'; 'OVP/1','d_ok/2'; 'd_ok/1','To_d/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
end

function outputs(sys, i, y)
% The four outputs, in the order of the Scope channels.
FR = 'simulink/Signal Routing/From';
blk(sys, FR, 'O_v', at(1500, y, 50, 24), 'GotoTag', 'v');  blk(sys, FR, 'O_vo', at(1500, y + 260, 50, 24), 'GotoTag', 'vo');
o = {'v_ac_out', 'O_v/1', 5; 'i_line_out', i{1}, 105; 'v_Q_out', i{2}, 195; 'V_out_out', 'O_vo/1', 265};
for j = 1:4
    blk(sys, 'simulink/Sinks/Out1', o{j,1}, at(1650, y + o{j,3}, 30, 14));
    sig(sys, o{j,2}, [o{j,1} '/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Lamp supply with one PFC stage, three circuits';
m.Description = ['Buck, buck-boost or flyback PFC in discontinuous conduction with a fixed on-time and one slow voltage loop, ' ...
    'as equations and as a switching Simscape circuit. fault_cmd = 1 applies the chosen fault.'];
groups = {'gCircuit', 'Circuit'; 'gLine', 'Line and lamp'; 'gParts', 'Power stage'; 'gLoop', 'Control'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_ac',         'Line voltage V_ac [V rms]',                       '230',   'gLine'
  'f_line',       'Line frequency f_line [Hz]',                      '50',    'gLine'
  'V_o',          'Output voltage V_o [V]',                          '48',    'gLine'
  'P_o',          'Lamp power P_o [W]',                              '60',    'gLine'
  'f_sw_kHz',     'Switching frequency f_sw [kHz]',                  '100',   'gParts'
  'L_b_uH',       'Buck, buck-boost: choke L [uH]',                  '33',    'gParts'
  'R_Lb_mOhm',    'Buck, buck-boost: choke resistance [mOhm]',       '30',    'gParts'
  'R_onb_mOhm',   'Buck, buck-boost: transistor R_on [mOhm]',        '150',   'gParts'
  'L_m_uH',       'Flyback: magnetizing inductance L_m [uH]',        '80',    'gParts'
  'R_Lm_mOhm',    'Flyback: primary resistance [mOhm]',              '50',    'gParts'
  'R_onf_mOhm',   'Flyback: transistor R_on [mOhm]',                 '300',   'gParts'
  'n_f',          'Flyback: turns ratio n',                          '2',     'gParts'
  'leak_pct',     'Flyback: leakage inductance [% of L_m]',          '1.5',   'gParts'
  'R_cl_kOhm',    'Flyback: clamp resistor [kOhm]',                  '8.2',   'gParts'
  'C_cl_nF',      'Flyback: clamp capacitor [nF]',                   '22',    'gParts'
  'V_f',          'Bridge diode forward voltage V_f [V]',            '0.8',   'gParts'
  'R_d_mOhm',     'Bridge diode on-resistance R_d [mOhm]',           '50',    'gParts'
  'V_D',          'Output diode forward voltage V_D [V]',            '0.6',   'gParts'
  'R_bd_mOhm',    'Output diode on-resistance R_bd [mOhm]',          '30',    'gParts'
  'C_uF',         'Output capacitor C [uF]',                         '2200',  'gParts'
  'ESR_mOhm',     'Capacitor series resistance [mOhm]',              '20',    'gParts'
  'f_cv',         'Voltage loop crossover f_cv [Hz]',                '8',     'gLoop'
  'd_max',        'Upper limit of the on-time share d_max',          '0.4',   'gLoop'
  'V_ovp',        'Over-voltage protection V_ovp [V]',               '56',    'gLoop'
  'P_low_pct',    'Fault: lamp power left [%]',                      '10',    'gFault'};
m.addParameter('Type', 'popup', 'Name', 'circuit', 'Prompt', 'Circuit', 'TypeOptions', {'Buck', 'Buck-boost', 'Flyback'}, ...
    'Value', 'Flyback', 'Evaluate', 'on', 'Container', 'gCircuit');
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', ...
    'TypeOptions', {'None', 'Mains lost', 'Load drops'}, 'Value', 'Mains lost', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'kb = double(circuit == 1);  kf = double(circuit == 3);  f_sw = f_sw_kHz*1e3;  T_s = 1/f_sw;', ...
  'n = 1;  L = L_b_uH*1e-6;  R_L = R_Lb_mOhm*1e-3;  R_on = R_onb_mOhm*1e-3;', ...
  'if circuit == 3, n = n_f;  L = L_m_uH*1e-6;  R_L = R_Lm_mOhm*1e-3;  R_on = R_onf_mOhm*1e-3; end', ...
  'L_leak = L_m_uH*1e-6*leak_pct/100;  R_cl = R_cl_kOhm*1e3;  C_cl = C_cl_nF*1e-9;', ...
  'R_d = R_d_mOhm*1e-3;  R_bd = R_bd_mOhm*1e-3;  C = C_uF*1e-6;  ESR = ESR_mOhm*1e-3;  P_low = P_low_pct/100;', ...
  'R_1 = 2*R_d + R_on + R_L;  R_2 = R_bd + R_L*(1 - kf);', ...
  'V_p = sqrt(2)*V_ac;  a_z = kb*asin(min(1, V_o/V_p));  b_1 = (pi - 2*a_z - sin(2*a_z))/pi;', ...
  'd_0 = sqrt(4*L*1.1*P_o/(V_p^2*T_s*b_1));', ...
  'Kp_v = 2*pi*f_cv*d_0*V_o*C/(2*P_o);  Ki_v = Kp_v*2*P_o/(V_o^2*C);', ...
  'F_line_en = double(fault_mode == 2);  F_load_en = double(fault_mode == 3);', ...
  'assert(P_low > 0 && P_low < 1, ''The lamp power left must be between 0 and 100 %.'');', ...
  'assert(~kb || V_o < 0.8*V_p, ''A buck stage needs a line peak well above the output voltage.'');', ...
  'if kb, d_dcm = V_o/V_p; else, d_dcm = 1/(1 + V_p/(n*V_o)); end', ...
  'assert(d_0 < d_dcm, ''The current does not reach zero in every period. Choose a smaller inductance.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, circuit, mode)
t = ts.Time;  d = squeeze(ts.Data);  if size(d, 1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu, :);
q = cumtrapz(t, d);  e = 0:1e-5:t(end) + 1e-9;  a = diff(interp1(t, q, e, 'linear', 'extrap'))/1e-5;        % mean of every switching period
r.t = e(1:end-1).' + 5e-6;  r.v = a(:, 1:2);  r.i = a(:, 3:4);  r.vo = a(:, 7:8);
h = r.t > t_fault - 0.02 & r.t < t_fault;  f = r.t > t_fault;  w = t > t_fault - 0.02 & t < t_fault;
th = 2*pi*50*r.t(h);  H = @(k, x) abs(mean(x(h, :).*exp(-1i*k*th)));
I = sqrt(mean(r.i(h, :).^2));  P = mean(r.v(h, :).*r.i(h, :));
meas = [P; I; P./(sqrt(mean(r.v(h, :).^2)).*I); 100*H(3, r.i)./H(1, r.i); max(d(w, 5:6)); mean(r.vo(h, :)); max(r.vo(h, :)) - min(r.vo(h, :))];
names = {'before: input power [W]'; 'before: line current [A rms]'; 'before: power factor'; 'before: third harmonic [%]'; 'before: highest transistor voltage [V]'; ...
         'before: mean output voltage [V]'; 'before: output ripple [V p-p]'};
if any(f)
    meas = [meas; min(r.vo(f, :)); max(r.vo(f, :))];  names = [names; {'then: lowest output voltage [V]'; 'then: highest output voltage [V]'}];
end
fprintf('\n%s, fault: %s\n%-40s %10s %10s\n', circuit, mode, '', 'equations', 'Simscape');
for j = 1:numel(names), fprintf('%-40s %10.3f %10.3f\n', names{j}, meas(j, :)); end
z = t >= t_fault - 0.02 - 1e-9 & t <= t_fault;  r.zt = t(z) - t_fault + 0.02;  r.zvq = d(z, 5:6);
r.table = array2table(meas, 'RowNames', names, 'VariableNames', {'equations', 'Simscape'});
r.rms_diff_pct = 100*sqrt(mean((r.vo(:, 1) - r.vo(:, 2)).^2))/48;
fprintf('Output voltage, rms difference between the models: %.2f %%\n', r.rms_diff_pct);
if r.rms_diff_pct > 2
    warning('PFC:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(all_, t_fault, circuits, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1100 900]);
tl = tiledlayout(fig, 4, 3, 'TileSpacing', 'compact');  r = all_{4};
data  = {r.v, r.i, r.vo};  label = {'v_{ac} (V)', 'i_{line} (A)', 'V_{out} (V)'};
for k = 1:3
    ax = nexttile(tl, [1 3]);
    h = plot(ax, r.t*1e3, data{k}(:, 2), r.t*1e3, data{k}(:, 1), '--', 'LineWidth', 1.1);
    ylabel(ax, label{k});  grid(ax, 'on');  xlim(ax, [0 r.t(end)]*1e3);  xline(ax, (t_fault + [0 0.02])*1e3, ':');
    if k == 1, title(ax, sprintf('Flyback PFC, 60 W, 230 V AC: mains lost from %g to %g ms', t_fault*1e3, t_fault*1e3 + 20), 'FontWeight', 'normal');  ylim(ax, [-400 600]);  legend(ax, h, {'Simscape', 'Equations'}, 'Location', 'northeast', 'Orientation', 'horizontal'); end
    if k == 3, xlabel(ax, 'Time (ms)'); end
end
for k = 1:3
    ax = nexttile(tl);  q = all_{k};  h = q.t > t_fault - 0.02 & q.t < t_fault;
    plot(ax, (q.t(h) - t_fault + 0.02)*1e3, q.i(h, 2), (q.t(h) - t_fault + 0.02)*1e3, q.i(h, 1), '--', 'LineWidth', 1.1);  grid(ax, 'on');  ylim(ax, [-0.6 0.6]);
    title(ax, circuits{k}, 'FontWeight', 'normal');  xlabel(ax, 'Time in one line cycle (ms)');  if k == 1, ylabel(ax, 'i_{line} (A)'); end
end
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
