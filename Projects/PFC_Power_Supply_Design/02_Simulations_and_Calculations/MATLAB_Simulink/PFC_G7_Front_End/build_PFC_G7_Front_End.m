function r = build_PFC_G7_Front_End()
%BUILD_PFC_G7_FRONT_END  Mains front end of a 300 W PFC: inrush limiter, bypass diode, X-capacitor discharge, brownout and OVP.
%   Creates PFC_G7_Front_End.slx next to this file, runs it, prints both models next to each other,
%   saves PFC_G7_Front_End_waveforms.png and opens a 4-channel Scope.
%
%   The masked block Front_End_Cell holds two models of the same circuit. Both use the same control:
%     Behavioral_Simulink : equations of the X capacitor, the charging current and the bus capacitor
%     Physical_Simscape   : Simscape Electrical circuit with plug, relay, resistor, bridge and bypass diode
%   The PFC stage itself is averaged (no switching). The Scope overlays both models.
%   Not in this block: the EMI filter and the surge, which are steps 5 to 8 of the guide.
%   To build it by mouse, step by step, follow PFC_G7_Front_End_HandsOn_RevA.pdf.
%
%   Needs Simulink, Simscape and Simscape Electrical (tested in R2026b). A run takes a few minutes.
%   Re-running overwrites the .slx.

mdl     = 'PFC_G7_Front_End';
here    = fileparts(mfilename('fullpath'));
t_fault = 0.6;      % fault_cmd is 1 for 400 ms from here, a crest of the line
t_stop  = 1.4;

load_system('simulink'); load_system('ee_lib'); load_system('fl_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');   % the old .slx is about to be overwritten
new_system(mdl);
warning(ws);

cell_ = [mdl '/Front_End_Cell'];
add_block('built-in/Subsystem', cell_, 'Position', [220 80 400 400]);
buildBehavioral([cell_ '/Behavioral_Simulink']);
buildPhysical([cell_ '/Physical_Simscape']);
blk(cell_, 'simulink/Sources/In1', 'fault_cmd', at(40, 200, 30, 14));
set_param([cell_ '/Behavioral_Simulink'], 'Position', at(200, 60, 180, 120));
set_param([cell_ '/Physical_Simscape'], 'Position', at(200, 260, 180, 120));
models = {'Behavioral_Simulink', 'Physical_Simscape'};  suffix = {'_beh', '_ee'};
names = {'v_plug', 'i_line', 'PFC_on', 'V_bus'};
for k = 1:2, sig(cell_, 'fault_cmd/1', [models{k} '/1']); end
for j = 1:4
    for k = 1:2
        blk(cell_, 'simulink/Sinks/Out1', [names{j} suffix{k}], at(500, 40 + 200*(k-1) + 32*j, 30, 14));
        set_param([cell_ '/' names{j} suffix{k}], 'Port', num2str(2*j - 2 + k));
        sig(cell_, sprintf('%s/%d', models{k}, j), [names{j} suffix{k} '/1']);
    end
end
createMask(cell_);

%% top level: 400 ms fault pulse, scope, log
blk(mdl, 'simulink/Sources/Pulse Generator', 'Fault_Pulse', at(80, 225, 40, 30), 'Period', '10', 'PulseWidth', '4', 'PhaseDelay', num2str(t_fault));
sig(mdl, 'Fault_Pulse/1', 'Front_End_Cell/1');
blk(mdl, 'simulink/Sinks/Scope', 'Scope_4CH', at(640, 90, 50, 300));
cfg = get_param([mdl '/Scope_4CH'], 'ScopeConfiguration');
cfg.NumInputPorts = '4';
cfg.LayoutDimensions = [4 1];
for k = 1:4
    m = sprintf('Mux_%d', k);
    blk(mdl, 'simulink/Signal Routing/Mux', m, at(540, 75*k + 20, 5, 40), 'Inputs', '2');
    a = sig(mdl, sprintf('Front_End_Cell/%d', 2*k), [m '/1']);      % Simscape first, the equations on top
    b = sig(mdl, sprintf('Front_End_Cell/%d', 2*k-1), [m '/2']);
    set_param(a, 'Name', 'Simscape');  set_param(b, 'Name', 'Equations');
    sig(mdl, [m '/1'], sprintf('Scope_4CH/%d', k));
end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux_log', at(540, 480, 5, 130), 'Inputs', '8');
for k = 1:8, sig(mdl, sprintf('Front_End_Cell/%d', k), sprintf('Mux_log/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', at(600, 530, 80, 30), 'VariableName', 'pfc', 'SaveFormat', 'Timeseries');
sig(mdl, 'Mux_log/1', 'Log/1');
set_param(mdl, 'Solver', 'ode23tb', 'StopTime', num2str(t_stop), 'MaxStep', '2e-5', 'RelTol', '1e-5', 'ReturnWorkspaceOutputs', 'on');
titles = {'CH1  voltage on the plug', 'CH2  i_line after the X capacitors', 'CH3  PFC on', 'CH4  V_bus'};  units = {'V', 'A', '-', 'V'};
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
%        limiter               operation    fault                 V_ac
jobs = {'Resistor and relay', 'Full load', 'Brownout',            '100'
        'Resistor and relay', 'Full load', 'Bus divider wrong',   '230'
        'Resistor and relay', 'Standby',   'Plug pulled',         '264'
        'None',               'Full load', 'None',                '230'
        'Resistor and relay', 'Full load', 'Load drops',          '230'};
r = cell(1, 5);
for k = 1:5                                       % the default choice runs last and stays on the Scope
    set_param(cell_, 'limiter', jobs{k,1}, 'operation', jobs{k,2}, 'fault_mode', jobs{k,3}, 'V_ac', jobs{k,4});
    out = sim(mdl);
    r{k} = evaluate(out.pfc, t_fault, jobs(k, :));
end
plotWaveforms(r, t_fault, jobs, fullfile(here, [mdl '_waveforms.png']));
save_system(mdl, fullfile(here, [mdl '.slx']));
open_system([mdl '/Scope_4CH']);
end

% ------------------------------------------------------------------------
function buildBehavioral(sys)
% Three stores of energy, each with one equation. The bridge and the bypass diode only let current pass towards the bus.
%   C_x dv_x/dt   = plug (v - v_x)/R_line - i_line - dis v_x/R_dis
%   L_line di/dt  = |v_x| - V_diodes - V_bus - (R_inr (1 - relay) + R_loop) i,   i >= 0     charging current
%   C dV_bus/dt   = i + eta g v_x^2/V_bus - i_load
%   i_line        = sign(v_x) i + g v_x
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  X = [M 'Product'];  IN = 'simulink/Continuous/Integrator';  K = 'simulink/Sources/Constant';
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';
mains(sys);  control(sys, 280);
y = 1000;
add(FR, 'P_v', at(40, y + 8, 50, 24), 'GotoTag', 'v');  add(FR, 'P_plug', at(150, y - 32, 60, 24), 'GotoTag', 'plug');  add(A, 'u_plug', at(140, y + 10, 20, 60), 'Inputs', '+-');
add(G, 'by_Rline', at(190, y + 25, 60, 30), 'Gain', '1/R_line');  add(X, 'i_plug', at(290, y, 30, 60));
add(FR, 'P_dis', at(270, y + 148, 50, 24), 'GotoTag', 'dis');  add(G, 'by_Rdis', at(270, y + 105, 60, 30), 'Gain', '1/R_dis');  add(X, 'i_dis', at(370, y + 100, 30, 60));
add(A, 'i_Cx', at(450, y + 10, 20, 110), 'Inputs', '+--');  add(G, 'by_Cx', at(500, y + 50, 50, 30), 'Gain', '1/C_x');
add(IN, 'v_x', at(590, y + 50, 30, 30), 'InitialCondition', 'V_x0');  add(GO, 'To_vx', at(670, y + 53, 50, 24), 'GotoTag', 'vx');
add([M 'Abs'], 'vx_size', at(670, y + 105, 30, 30));  add(FR, 'P_vb', at(660, y + 158, 50, 24), 'GotoTag', 'vb');  add(K, 'V_diodes', at(660, y + 205, 70, 30), 'Value', '2*V_f + V_D');
add(A, 'u_L', at(790, y + 105, 20, 180), 'Inputs', '+---');  add(G, 'by_L', at(840, y + 180, 60, 30), 'Gain', '1/L_line');
add(IN, 'i_ch', at(940, y + 180, 30, 30), 'LimitOutput', 'on', 'UpperSaturationLimit', '1e4', 'LowerSaturationLimit', '0');
add(FR, 'P_relay', at(560, y + 338, 60, 24), 'GotoTag', 'relay');  add(G, 'closed', at(650, y + 335, 60, 30), 'Gain', '-R_inr');  add('simulink/Math Operations/Bias', 'R_all', at(740, y + 335, 90, 30), 'Bias', 'R_inr + R_loop');
add(X, 'u_R', at(870, y + 280, 30, 60));
add(FR, 'P_g', at(900, y + 28, 50, 24), 'GotoTag', 'g');  add(X, 'i_pfc', at(1000, y + 10, 30, 60));
sg = {'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '1', 'OffOutputValue', '-1'};
add('simulink/Discontinuities/Relay', 'polarity', at(900, y - 45, 40, 30), sg{:});  add(X, 'i_ch_ac', at(1080, y + 90, 30, 60));  add(A, 'i_line', at(1160, y + 30, 20, 90), 'Inputs', '++');  add(GO, 'To_i', at(1230, y + 63, 50, 24), 'GotoTag', 'i');
add(X, 'p_pfc', at(1080, y - 30, 30, 60));  add(G, 'eta', at(1140, y - 15, 50, 30), 'Gain', 'eta');  add('simulink/Discontinuities/Saturation', 'vb_ok_2', at(1060, y + 300, 30, 30), 'UpperLimit', '1e4', 'LowerLimit', '50');
add(FR, 'P_vb2', at(980, y + 303, 50, 24), 'GotoTag', 'vb');  add(X, 'i_out', at(1160, y + 250, 30, 70), 'Inputs', '*/');
add(FR, 'P_iload', at(1130, y + 358, 60, 24), 'GotoTag', 'iload');  add(A, 'i_C', at(1260, y + 190, 20, 150), 'Inputs', '++-');  add(G, 'by_C', at(1310, y + 250, 50, 30), 'Gain', '1/C');
add(IN, 'V_bus', at(1400, y + 250, 30, 30), 'InitialCondition', '0', 'LimitOutput', 'on', 'UpperSaturationLimit', '1e4', 'LowerSaturationLimit', '0');  add(GO, 'To_vb', at(1480, y + 253, 50, 24), 'GotoTag', 'vb');
c = {'P_v/1','u_plug/1'; 'v_x/1','u_plug/2'; 'u_plug/1','by_Rline/1'; 'P_plug/1','i_plug/1'; 'by_Rline/1','i_plug/2'; 'v_x/1','by_Rdis/1'; 'by_Rdis/1','i_dis/1'; 'P_dis/1','i_dis/2'; ...
     'i_plug/1','i_Cx/1'; 'i_line/1','i_Cx/2'; 'i_dis/1','i_Cx/3'; 'i_Cx/1','by_Cx/1'; 'by_Cx/1','v_x/1'; 'v_x/1','To_vx/1'; 'v_x/1','vx_size/1'; ...
     'vx_size/1','u_L/1'; 'V_diodes/1','u_L/3'; 'P_vb/1','u_L/2'; 'u_R/1','u_L/4'; 'u_L/1','by_L/1'; 'by_L/1','i_ch/1'; 'P_relay/1','closed/1'; 'closed/1','R_all/1'; 'i_ch/1','u_R/1'; 'R_all/1','u_R/2'; ...
     'v_x/1','i_pfc/2'; 'P_g/1','i_pfc/1'; 'v_x/1','polarity/1'; 'polarity/1','i_ch_ac/1'; 'i_ch/1','i_ch_ac/2'; 'i_pfc/1','i_line/1'; 'i_ch_ac/1','i_line/2'; 'i_line/1','To_i/1'; ...
     'v_x/1','p_pfc/1'; 'i_pfc/1','p_pfc/2'; 'p_pfc/1','eta/1'; 'eta/1','i_out/1'; 'P_vb2/1','vb_ok_2/1'; 'vb_ok_2/1','i_out/2'; 'i_ch/1','i_C/1'; 'i_out/1','i_C/2'; 'P_iload/1','i_C/3'; ...
     'i_C/1','by_C/1'; 'by_C/1','V_bus/1'; 'V_bus/1','To_vb/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
outputs(sys, 280);
end

% ------------------------------------------------------------------------
function buildPhysical(sys)
% Plug, X capacitor with its discharge switch, inrush resistor with relay, bridge, bypass diode, bus capacitor.
% The PFC stage is averaged: it takes g*v from the rectified line and gives eta*g*v^2/V_bus to the bus.
add_block('built-in/Subsystem', sys);
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
NL = newline;
IM = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];  VM = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];  DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];
S2P = 'nesl_utility/Simulink-PS Converter';  P2S = 'nesl_utility/PS-Simulink Converter';  SPST = 'ee_lib/Switches & Breakers/SPST Switch';
RES = 'ee_lib/Passive/Resistor';  CAP = 'ee_lib/Passive/Capacitor';  CS = 'fl_lib/Electrical/Electrical Sources/Controlled Current Source';
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  M = 'simulink/Math Operations/';
mains(sys);  control(sys, 280);
y = 1000;
add('fl_lib/Electrical/Electrical Sources/Controlled Voltage Source', 'V_ac', at(60, y + 180, 40, 40));  add(FR, 'At_v', at(20, y + 308, 50, 24), 'GotoTag', 'v');  add(S2P, 'S2PS_v', at(100, y + 310, 20, 20), 'Unit', 'V', 'Orientation', 'right');
add(RES, 'R_line', at(120, y + 60, 40, 20), 'R', 'R_line');
switchWith(sys, SPST, 'Plug', at(220, y + 40, 40, 40), 'right', '1e-3', 'plug', [60 y - 30]);
add(CAP, 'C_x', at(320, y + 180, 20, 40), 'Orientation', 'down', 'c', 'C_x', 'r', '0.02', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V_x0');
add(VM, 'V_x', at(380, y + 175, 40, 50));
switchWith(sys, SPST, 'S_dis', at(560, y + 110, 40, 40), 'down', '1', 'dis', [420 y + 95]);  add(RES, 'R_dis', at(570, y + 210, 20, 40), 'Orientation', 'down', 'R', 'R_dis');
add(RES, 'R_inr', at(720, y + 60, 40, 20), 'R', 'R_inr');  switchWith(sys, SPST, 'Relay', at(720, y - 20, 40, 40), 'right', '1e-3', 'relay', [590 y - 40]);
add('ee_lib/Passive/Inductor', 'L_line', at(810, y + 60, 50, 20), 'l', 'L_line', 'r', 'R_L');  add(IM, 'I_line', at(900, y + 50, 40, 40));
xy = [990 130; 1080 130; 990 300; 1080 300];
for k = 1:4, add(DIO, sprintf('D%d', k), at(xy(k,1), y + xy(k,2), 30, 30), 'Orientation', 'up', 'Vf', 'V_f', 'Ron', 'R_d'); end
add(CAP, 'C_in', at(1170, y + 200, 20, 40), 'Orientation', 'down', 'c', 'C_in', 'r', '0.05');  add(VM, 'V_rect', at(1230, y + 195, 40, 50));  add(CS, 'PFC_in', at(1330, y + 200, 40, 40), 'Orientation', 'left');
add(DIO, 'D6', at(1400, y + 70, 30, 30), 'Vf', 'V_D', 'Ron', 'R_D6');  add(CS, 'PFC_out', at(1480, y + 200, 40, 40));
add(CAP, 'C_bus', at(1580, y + 200, 20, 40), 'Orientation', 'down', 'c', 'C', 'r', 'ESR', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(CS, 'Load', at(1650, y + 200, 40, 40), 'Orientation', 'left');  add(VM, 'V_bus', at(1750, y + 195, 40, 50));
add(['ee_lib/Connectors &' NL 'References/Electrical Reference'], 'Earth', at(1165, y + 400, 30, 30));  add('nesl_utility/Solver Configuration', 'Solver', at(1230, y + 405, 60, 30));
q = {'PS_vx', 'V', 'vx', 440, 280; 'PS_i', 'A', 'i', 970, 10; 'PS_vr', 'V', 'vr', 1300, 330; 'PS_vb', 'V', 'vb', 1820, 300};
for k = 1:4, add(P2S, q{k,1}, at(q{k,4}, y + q{k,5}, 30, 20), 'Unit', q{k,2});  add(GO, ['To_' q{k,3}], at(q{k,4} + 180, y + q{k,5} - 2, 50, 24), 'GotoTag', q{k,3});
    add('simulink/Continuous/Transfer Fcn', ['Sense_' q{k,3}], at(q{k,4} + 60, y + q{k,5} - 10, 80, 40), 'Numerator', '[1]', 'Denominator', '[1e-5 1]');
    sig(sys, [q{k,1} '/1'], ['Sense_' q{k,3} '/1']);  sig(sys, ['Sense_' q{k,3} '/1'], ['To_' q{k,3} '/1']);
end
z = y + 520;
add(FR, 'P_g', at(1000, z + 3, 50, 24), 'GotoTag', 'g');  add(FR, 'P_vr', at(1000, z + 43, 50, 24), 'GotoTag', 'vr');  add([M 'Product'], 'i_pfc', at(1090, z, 30, 60));
add([M 'Product'], 'p_pfc', at(1180, z + 20, 30, 60));  add([M 'Gain'], 'eta', at(1240, z + 35, 50, 30), 'Gain', 'eta');  add(FR, 'P_vb', at(1160, z + 103, 50, 24), 'GotoTag', 'vb');
add('simulink/Discontinuities/Saturation', 'vb_ok_2', at(1250, z + 100, 30, 30), 'UpperLimit', '1e4', 'LowerLimit', '50');  add([M 'Product'], 'i_out', at(1340, z + 35, 30, 80), 'Inputs', '*/');
add(S2P, 'S2PS_in', at(1300, z - 40, 20, 20), 'Unit', 'A');  add(S2P, 'S2PS_out', at(1420, z + 65, 20, 20), 'Unit', 'A');
add(FR, 'P_iload', at(1550, z - 42, 60, 24), 'GotoTag', 'iload');  add(S2P, 'S2PS_load', at(1640, z - 40, 20, 20), 'Unit', 'A');
c = {'At_v/1','S2PS_v/1'; 'P_g/1','i_pfc/1'; 'P_vr/1','i_pfc/2'; 'i_pfc/1','S2PS_in/1'; 'i_pfc/1','p_pfc/1'; 'P_vr/1','p_pfc/2'; 'p_pfc/1','eta/1'; 'eta/1','i_out/1'; 'P_vb/1','vb_ok_2/1'; 'vb_ok_2/1','i_out/2'; 'i_out/1','S2PS_out/1'; 'P_iload/1','S2PS_load/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
w = {'S2PS_v','R1','V_ac','R1'; 'V_ac','L1','R_line','L1'; 'R_line','R1','Plug','L2'; 'Plug','R1','C_x','L1'; 'C_x','L1','V_x','L1'; 'C_x','L1','S_dis','L2'; 'S_dis','R1','R_dis','L1'; 'C_x','L1','R_inr','L1'; ...
     'R_inr','L1','Relay','L2'; 'Relay','R1','R_inr','R1'; 'R_inr','R1','L_line','L1'; 'L_line','R1','I_line','L1'; 'I_line','R2','D3','R1'; 'D3','R1','D1','L1'; ...
     'V_ac','R2','C_x','R1'; 'C_x','R1','V_x','R2'; 'C_x','R1','R_dis','R1'; 'C_x','R1','D4','R1'; 'D4','R1','D2','L1'; 'D1','R1','D2','R1'; 'D3','L1','D4','L1'; ...
     'D2','R1','C_in','L1'; 'C_in','L1','V_rect','L1'; 'C_in','L1','PFC_in','R2'; 'C_in','L1','D6','L1'; 'D6','R1','C_bus','L1'; 'PFC_out','L1','C_bus','L1'; 'C_bus','L1','Load','R2'; 'C_bus','L1','V_bus','L1'; ...
     'D4','L1','C_in','R1'; 'C_in','R1','V_rect','R2'; 'C_in','R1','PFC_in','L1'; 'C_in','R1','PFC_out','R2'; 'C_in','R1','C_bus','R1'; 'C_bus','R1','Load','L1'; 'C_bus','R1','V_bus','R2'; ...
     'C_in','R1','Earth','L1'; 'Earth','L1','Solver','R1'; 'V_x','R1','PS_vx','L1'; 'I_line','R1','PS_i','L1'; 'V_rect','R1','PS_vr','L1'; 'V_bus','R1','PS_vb','L1'; ...
     'S2PS_in','R1','PFC_in','R1'; 'S2PS_out','R1','PFC_out','R1'; 'S2PS_load','R1','Load','R1'};
for j = 1:size(w, 1), wire(sys, w{j,1}, w{j,2}, w{j,3}, w{j,4}); end
outputs(sys, 280);
end

function switchWith(sys, lib, name, p, o, R, tag, q)
% One switch with the converter and the From block that drive it.
blk(sys, lib, name, p, 'Orientation', o, 'R_closed', R, 'G_open', '1e-9', 'Threshold', '0.5');
blk(sys, 'simulink/Signal Routing/From', ['At_' tag], at(q(1), q(2), 50, 24), 'GotoTag', tag);  blk(sys, 'nesl_utility/Simulink-PS Converter', ['S2PS_' tag], at(q(1) + 80, q(2) + 2, 20, 20));
sig(sys, ['At_' tag '/1'], ['S2PS_' tag '/1']);  wire(sys, ['S2PS_' tag], 'R1', name, 'L1');
end

% ------------------------------------------------------------------------
function mains(sys)
% Mains voltage with its RMS value and the switch "plug". The fault input picks what happens.
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  K = 'simulink/Sources/Constant';  GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';
add('simulink/Sources/In1', 'fault', at(40, 148, 30, 14));  add(GO, 'To_fault', at(120, 200, 50, 24), 'GotoTag', 'fault');
add('simulink/Sources/Sine Wave', 'Sine', at(300, 40, 40, 30), 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*f_line', 'Phase', 'phi_0');
add(K, 'V_rms', at(120, 80, 50, 30), 'Value', 'V_ac');  add([M 'Gain'], 'sag', at(120, 140, 130, 30), 'Gain', 'F_sag*(V_ac - V_sag)');
add([M 'Add'], 'V_now', at(300, 90, 20, 70), 'Inputs', '+-');  add([M 'Product'], 'v_line', at(380, 45, 30, 50));  add(GO, 'To_v', at(450, 58, 50, 24), 'GotoTag', 'v');
add(K, 'in', at(560, 45, 30, 30), 'Value', '1');  add(FR, 'At_fault', at(540, 98, 50, 24), 'GotoTag', 'fault');  add([M 'Gain'], 'pull', at(620, 95, 60, 30), 'Gain', 'F_plug');
add([M 'Add'], 'plugged', at(720, 50, 20, 70), 'Inputs', '+-');  add(GO, 'To_plug', at(780, 73, 50, 24), 'GotoTag', 'plug');
c = {'fault/1','To_fault/1'; 'fault/1','sag/1'; 'V_rms/1','V_now/1'; 'sag/1','V_now/2'; 'Sine/1','v_line/1'; 'V_now/1','v_line/2'; 'v_line/1','To_v/1'; ...
     'in/1','plugged/1'; 'At_fault/1','pull/1'; 'pull/1','plugged/2'; 'plugged/1','To_plug/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
end

% ------------------------------------------------------------------------
function control(sys, y)
% Everything that decides something. Inputs: tags vx (voltage on the X capacitor), vb (bus), fault.
%   relay : inrush resistor bridged, t_relay after the line became good     run : PFC allowed
%   g     : conductance the PFC shows to the line, P/U^2                    dis : X-capacitor discharge on
%   iload : load current of the bus, constant power with under-voltage lockout
add = @(lib, name, p, varargin) blk(sys, lib, name, p, varargin{:});
M = 'simulink/Math Operations/';  A = [M 'Add'];  G = [M 'Gain'];  X = [M 'Product'];  K = 'simulink/Sources/Constant';
GO = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  RL = 'simulink/Discontinuities/Relay';  SAT = 'simulink/Discontinuities/Saturation';
TF = 'simulink/Continuous/Transfer Fcn';  IN = 'simulink/Continuous/Integrator';
sw = @(name, p, on, off, a, b) add(RL, name, p, 'OnSwitchValue', on, 'OffSwitchValue', off, 'OnOutputValue', a, 'OffOutputValue', b);
% line voltage, brownout, relay delay
add(FR, 'C_vx', at(40, y + 18, 50, 24), 'GotoTag', 'vx');  add([M 'Abs'], 'vx_abs', at(130, y + 15, 30, 30));  add(G, 'to_rms', at(200, y + 15, 80, 30), 'Gain', 'pi/(2*sqrt(2))');
add(TF, 'Filter', at(320, y + 10, 80, 40), 'Numerator', '[1]', 'Denominator', '[tau_bo 1]');  sw('Brownout', at(450, y + 15, 40, 30), 'V_on', 'V_off', '1', '0');
add(K, 'one', at(450, y + 65, 30, 30), 'Value', '1');  add(IN, 'Wait', at(540, y + 60, 40, 60), 'ExternalReset', 'rising');
sw('waited', at(620, y + 75, 40, 30), 't_relay', 't_relay', '1', '0');  sw('waited_2', at(620, y + 125, 40, 30), 't_relay + 0.02', 't_relay + 0.02', '1', '0');
add(X, 'relay', at(720, y + 20, 30, 60));  add(GO, 'To_relay', at(790, y + 38, 50, 24), 'GotoTag', 'relay');
add(X, 'start', at(720, y + 100, 30, 60));  add(G, 'full_load', at(790, y + 115, 60, 30), 'Gain', 'k_op');  add(GO, 'To_start', at(890, y + 118, 50, 24), 'GotoTag', 'start');
% voltage loop with its own divider, over-voltage protection with another one
z = y + 220;
add(FR, 'C_vb', at(40, z + 68, 50, 24), 'GotoTag', 'vb');  add(FR, 'C_fault', at(40, z + 118, 50, 24), 'GotoTag', 'fault');  add(G, 'error_', at(130, z + 115, 70, 30), 'Gain', '-F_div*div_err');
add('simulink/Math Operations/Bias', 'divider', at(230, z + 115, 40, 30), 'Bias', '1');  add(X, 'v_div', at(300, z + 65, 30, 60));
add(K, 'V_set', at(300, z + 5, 40, 30), 'Value', 'V_o');  add(A, 'vb_error', at(380, z, 20, 110), 'Inputs', '+-');
add(G, 'Kp_v', at(450, z + 5, 50, 30), 'Gain', 'Kp_v');  add(G, 'Ki_v', at(450, z + 65, 50, 30), 'Gain', 'Ki_v');  add(FR, 'C_start', at(450, z + 115, 50, 24), 'GotoTag', 'start');
add(IN, 'Int_v', at(550, z + 65, 40, 50), 'ExternalReset', 'rising', 'LimitOutput', 'on', 'UpperSaturationLimit', 'P_max', 'LowerSaturationLimit', '0');
add(A, 'P_sum', at(640, z + 5, 20, 90), 'Inputs', '++');  add(SAT, 'P_limit', at(700, z + 35, 30, 30), 'UpperLimit', 'P_max', 'LowerLimit', '0');
sw('OVP', at(300, z + 170, 40, 30), 'V_ovp', 'V_re', '0', '1');  add(X, 'run', at(640, z + 140, 30, 60));  add(GO, 'To_run', at(720, z + 178, 50, 24), 'GotoTag', 'run');
add(X, 'P_ref', at(790, z + 40, 30, 70));  add(SAT, 'U_ok', at(560, z - 45, 30, 30), 'UpperLimit', '400', 'LowerLimit', '40');
add(X, 'g', at(900, z + 20, 30, 80), 'Inputs', '*//');  add(GO, 'To_g', at(980, z + 48, 50, 24), 'GotoTag', 'g');
% discharge of the X capacitor: no change of sign for t_dis
w = y + 460;
add(FR, 'C_vx2', at(40, w + 48, 50, 24), 'GotoTag', 'vx');  add(TF, 'Sense', at(130, w + 40, 80, 40), 'Numerator', '[1]', 'Denominator', '[1e-5 1]');  sw('sign', at(250, w + 45, 40, 30), '10', '-10', '1', '-1');
add(K, 'one_2', at(250, w - 10, 30, 30), 'Value', '1');  add(IN, 'Timer', at(340, w, 40, 60), 'ExternalReset', 'either');  sw('too_long', at(430, w + 15, 40, 30), 't_dis', 't_dis', '1', '1 - k_act');
add(GO, 'To_dis', at(520, w + 18, 50, 24), 'GotoTag', 'dis');
% load
add(FR, 'C_vb2', at(640, w + 38, 50, 24), 'GotoTag', 'vb');  sw('UVLO', at(730, w + 35, 40, 30), 'V_uv_on', 'V_uv_off', '1', '0');  add(FR, 'C_fault2', at(640, w + 88, 50, 24), 'GotoTag', 'fault');
add(G, 'less', at(730, w + 85, 90, 30), 'Gain', '-F_load*(1 - P_low)');  add('simulink/Math Operations/Bias', 'share', at(850, w + 85, 40, 30), 'Bias', '1');
add(X, 'P_load', at(930, w + 40, 30, 70));  add(G, 'P_o', at(990, w + 60, 60, 30), 'Gain', 'P_o*k_op');  add(SAT, 'vb_ok', at(930, w - 10, 30, 30), 'UpperLimit', '1e4', 'LowerLimit', '50');
add(X, 'i_load', at(1090, w + 20, 30, 70), 'Inputs', '*/');  add(GO, 'To_iload', at(1160, w + 43, 60, 24), 'GotoTag', 'iload');
c = {'C_vx/1','vx_abs/1'; 'vx_abs/1','to_rms/1'; 'to_rms/1','Filter/1'; 'Filter/1','Brownout/1'; 'one/1','Wait/1'; 'Brownout/1','Wait/2'; 'Wait/1','waited/1'; 'Wait/1','waited_2/1'; ...
     'Brownout/1','relay/1'; 'waited/1','relay/2'; 'relay/1','To_relay/1'; 'Brownout/1','start/1'; 'waited_2/1','start/2'; 'start/1','full_load/1'; 'full_load/1','To_start/1'; ...
     'C_fault/1','error_/1'; 'error_/1','divider/1'; 'divider/1','v_div/2'; 'C_vb/1','v_div/1'; 'V_set/1','vb_error/1'; 'v_div/1','vb_error/2'; 'vb_error/1','Kp_v/1'; 'vb_error/1','Ki_v/1'; ...
     'Ki_v/1','Int_v/1'; 'C_start/1','Int_v/2'; 'Kp_v/1','P_sum/1'; 'Int_v/1','P_sum/2'; 'P_sum/1','P_limit/1'; 'C_vb/1','OVP/1'; 'C_start/1','run/1'; 'OVP/1','run/2'; 'run/1','To_run/1'; ...
     'P_limit/1','P_ref/1'; 'run/1','P_ref/2'; 'Filter/1','U_ok/1'; 'P_ref/1','g/1'; 'U_ok/1','g/2'; 'U_ok/1','g/3'; 'g/1','To_g/1'; ...
     'C_vx2/1','Sense/1'; 'Sense/1','sign/1'; 'one_2/1','Timer/1'; 'sign/1','Timer/2'; 'Timer/1','too_long/1'; 'too_long/1','To_dis/1'; ...
     'C_vb2/1','UVLO/1'; 'C_vb2/1','vb_ok/1'; 'C_fault2/1','less/1'; 'less/1','share/1'; 'UVLO/1','P_load/1'; 'share/1','P_load/2'; 'P_load/1','P_o/1'; 'P_o/1','i_load/1'; 'vb_ok/1','i_load/2'; 'i_load/1','To_iload/1'};
for j = 1:size(c, 1), sig(sys, c{j,1}, c{j,2}); end
end

function outputs(sys, y)
% The four outputs, in the order of the Scope channels.
o = {'v_plug', 'vx'; 'i_line_out', 'i'; 'PFC_on', 'run'; 'V_bus_out', 'vb'};
for j = 1:4
    blk(sys, 'simulink/Signal Routing/From', ['O_' o{j,2}], at(1500, y + 50*j, 50, 24), 'GotoTag', o{j,2});
    blk(sys, 'simulink/Sinks/Out1', o{j,1}, at(1650, y + 5 + 50*j, 30, 14));
    sig(sys, ['O_' o{j,2} '/1'], [o{j,1} '/1']);
end
end

% ------------------------------------------------------------------------
function createMask(block)
m = Simulink.Mask.create(block);
m.Type = 'Mains front end of a 300 W PFC';
m.Description = ['Inrush limiter with relay, bypass diode, X-capacitor discharge, brownout detector, voltage loop and over-voltage protection, ' ...
    'as equations and as a Simscape circuit. The PFC stage is averaged. fault_cmd = 1 applies the chosen fault.'];
groups = {'gCircuit', 'Circuit'; 'gLine', 'Line and load'; 'gParts', 'Power parts'; 'gLoop', 'Control and protection'; 'gFault', 'Fault injection'};
for k = 1:size(groups, 1)
    g = m.addDialogControl('group', groups{k,1});
    g.Prompt = groups{k,2};
end
p = { ...
  'V_ac',         'Line voltage V_ac [V rms]',                       '230',   'gLine'
  'f_line',       'Line frequency f_line [Hz]',                      '50',    'gLine'
  'phi_on',       'Switched on at this angle of the sine [deg]',     '90',    'gLine'
  'V_o',          'Bus voltage V_o [V]',                             '400',   'gLine'
  'P_o',          'Load power P_o [W]',                              '300',   'gLine'
  'eta_pct',      'Efficiency of the PFC stage [%]',                 '95',    'gLine'
  'R_line',       'Line resistance [Ohm]',                           '0.4',   'gParts'
  'L_line_uH',    'Line and filter inductance [uH]',                 '100',   'gParts'
  'R_L',          'Resistance of this inductance [Ohm]',             '0.1',   'gParts'
  'C_x_uF',       'X capacitors, sum [uF]',                          '2',     'gParts'
  'R_act_kOhm',   'Resistor of the active discharge [kOhm]',         '27',    'gParts'
  'R_bl_kOhm',    'Bleeder resistor [kOhm]',                         '510',   'gParts'
  'R_ntc',        'Inrush resistor [Ohm]',                           '10',    'gParts'
  'V_f',          'Bridge diode forward voltage V_f [V]',            '0.8',   'gParts'
  'R_d_mOhm',     'Bridge diode on-resistance R_d [mOhm]',           '50',    'gParts'
  'V_D',          'Bypass diode forward voltage V_D [V]',            '1',     'gParts'
  'R_D6_mOhm',    'Bypass diode on-resistance [mOhm]',               '20',    'gParts'
  'C_in_uF',      'Film capacitor after the bridge [uF]',            '0.47',  'gParts'
  'C_uF',         'Bus capacitor C [uF]',                            '270',   'gParts'
  'ESR_mOhm',     'Bus capacitor series resistance [mOhm]',          '50',    'gParts'
  't_relay_ms',   'Relay delay after the line is good [ms]',         '100',   'gLoop'
  't_dis_ms',     'Mains counts as lost after [ms]',                 '40',    'gLoop'
  'V_on',         'Brownout: on above [V rms]',                      '82',    'gLoop'
  'V_off',        'Brownout: off below [V rms]',                     '72',    'gLoop'
  'tau_bo',       'Brownout filter time constant [s]',               '0.1',   'gLoop'
  'f_cv',         'Voltage loop crossover f_cv [Hz]',                '10',    'gLoop'
  'P_max',        'Upper limit of the input power [W]',              '380',   'gLoop'
  'V_ovp',        'Over-voltage protection: stop at [V]',            '420',   'gLoop'
  'V_re',         'Over-voltage protection: go on at [V]',           '408',   'gLoop'
  'V_uv_on',      'Load starts at a bus voltage of [V]',             '380',   'gLoop'
  'V_uv_off',     'Load stops at a bus voltage of [V]',              '320',   'gLoop'
  'V_sag',        'Fault: line voltage during the brownout [V rms]', '60',    'gFault'
  'P_low_pct',    'Fault: load power left [%]',                      '10',    'gFault'
  'div_err_pct',  'Fault: divider reads too low by [%]',             '10.7',  'gFault'};
m.addParameter('Type', 'popup', 'Name', 'limiter', 'Prompt', 'Inrush limiter', 'TypeOptions', {'None', 'Resistor and relay'}, ...
    'Value', 'Resistor and relay', 'Evaluate', 'on', 'Container', 'gCircuit');
m.addParameter('Type', 'popup', 'Name', 'discharge', 'Prompt', 'X-capacitor discharge', 'TypeOptions', {'Bleeder resistor', 'Active'}, ...
    'Value', 'Active', 'Evaluate', 'on', 'Container', 'gCircuit');
m.addParameter('Type', 'popup', 'Name', 'operation', 'Prompt', 'Operation', 'TypeOptions', {'Standby', 'Full load'}, ...
    'Value', 'Full load', 'Evaluate', 'on', 'Container', 'gCircuit');
for k = 1:size(p, 1)
    m.addParameter('Type', 'edit', 'Name', p{k,1}, 'Prompt', p{k,2}, 'Value', p{k,3}, 'Container', p{k,4});
end
m.addParameter('Type', 'popup', 'Name', 'fault_mode', 'Prompt', 'Fault applied while fault_cmd = 1', 'TypeOptions', {'None', 'Plug pulled', 'Brownout', 'Load drops', 'Bus divider wrong'}, ...
    'Value', 'Load drops', 'Evaluate', 'on', 'Container', 'gFault');
m.Initialization = sprintf('%s\n', ...
  'phi_0 = phi_on*pi/180;  eta = eta_pct/100;  L_line = L_line_uH*1e-6;  C_x = C_x_uF*1e-6;  C_in = C_in_uF*1e-6;  C = C_uF*1e-6;', ...
  'R_d = R_d_mOhm*1e-3;  R_D6 = R_D6_mOhm*1e-3;  ESR = ESR_mOhm*1e-3;  V_x0 = sqrt(2)*V_ac*sin(phi_0);', ...
  'k_act = double(discharge == 2);  k_op = double(operation == 2);  R_dis = R_bl_kOhm*1e3;  if k_act, R_dis = R_act_kOhm*1e3; end', ...
  'R_inr = R_ntc;  if limiter == 1, R_inr = 1e-3; end', ...
  'R_loop = R_L + 2*R_d + R_D6 + ESR;  t_relay = t_relay_ms*1e-3;  t_dis = t_dis_ms*1e-3;', ...
  'Kp_v = 2*pi*f_cv*C*V_o;  Ki_v = Kp_v*2*pi*f_cv/4;  P_low = P_low_pct/100;  div_err = div_err_pct/100;', ...
  'F_plug = double(fault_mode == 2);  F_sag = double(fault_mode == 3);  F_load = double(fault_mode == 4);  F_div = double(fault_mode == 5);', ...
  'assert(V_off < V_on, ''Brownout: the off value must be below the on value.'');', ...
  'assert(V_re < V_ovp, ''Over-voltage protection: the go-on value must be below the stop value.'');', ...
  'assert(t_dis > 0.5/f_line, ''The mains must count as lost only after more than half a line cycle.'');', ...
  'assert(V_o > sqrt(2)*V_ac, ''A boost PFC needs a bus voltage above the crest of the line.'');');
end

% ------------------------------------------------------------------------
function r = evaluate(ts, t_fault, job)
t = ts.Time;  d = squeeze(ts.Data);  if size(d, 1) ~= numel(t), d = d.'; end
[t, iu] = unique(t, 'last');  d = d(iu, :);
r.t = (0:2e-5:t(end)).';  d = [interp1(t, d, r.t); max(abs(d))];  pk = d(end, :);  d(end, :) = [];
r.v = d(:, 1:2);  r.i = d(:, 3:4);  r.on = d(:, 5:6);  r.vo = d(:, 7:8);
h = r.t > t_fault - 0.1 & r.t < t_fault;  f = r.t > t_fault & r.t < t_fault + 0.4;
meas = [pk(3:4); sqrt(mean(r.i(h, :).^2)); mean(r.vo(h, :)); min(r.vo(f, :)); max(r.vo(f, :)); pk(7:8)];
names = {'highest line current [A]'; 'before the fault: line current [A rms]'; 'before the fault: mean bus voltage [V]'; ...
         'during the fault: lowest bus voltage [V]'; 'during the fault: highest bus voltage [V]'; 'whole run: highest bus voltage [V]'};
first = @(x, lim) arrayfun(@(k) min([NaN; r.t(find(f & abs(x(:, k)) < lim, 1))]) - t_fault, 1:2)*1e3;
switch job{3}
case 'Plug pulled', meas = [meas; first(r.v, 60); first(r.v, 34)];  names = [names; {'plug below 60 V after [ms]'; 'plug below 34 V after [ms]'}];
case 'Brownout',    meas = [meas; first(r.on, 0.5)];  names = [names; {'PFC off after [ms]'}];
end
fprintf('\n%s, %s, fault: %s, %s V AC\n%-44s %10s %10s\n', job{:}, '', 'equations', 'Simscape');
for j = 1:numel(names), fprintf('%-44s %10.2f %10.2f\n', names{j}, meas(j, :)); end
r.table = array2table(meas, 'RowNames', names, 'VariableNames', {'equations', 'Simscape'});
r.rms_diff_pct = 100*sqrt(mean((r.vo(:, 1) - r.vo(:, 2)).^2))/400;
fprintf('Bus voltage, rms difference between the models: %.2f %%\n', r.rms_diff_pct);
if r.rms_diff_pct > 2
    warning('PFC:mismatch', 'The two models disagree. Check the wiring before trusting either one.');
end
end

% ------------------------------------------------------------------------
function plotWaveforms(all_, t_fault, jobs, file)
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1100 950]);
tl = tiledlayout(fig, 4, 2, 'TileSpacing', 'compact');  r = all_{5};
two = @(ax, q, h, x, s) plot(ax, (q.t(h) - s)*1e3, x(h, 2), (q.t(h) - s)*1e3, x(h, 1), '--', 'LineWidth', 1.1);
data  = {r.i, r.vo};  label = {'i_{line} (A)', 'V_{bus} (V)'};
for k = 1:2
    ax = nexttile(tl, [1 2]);  h = r.t >= 0;  p = two(ax, r, h, data{k}, 0);
    ylabel(ax, label{k});  grid(ax, 'on');  xline(ax, (t_fault + [0 0.4])*1e3, ':');  xlim(ax, [0 1400]);
    if k == 1, title(ax, 'Switched on at the crest, relay after 100 ms, load from 300 to 30 W between the dotted lines', 'FontWeight', 'normal');  legend(ax, p, {'Simscape', 'Equations'}, 'Location', 'northeast'); end
    if k == 2, xlabel(ax, 'Time (ms)'); end
end
q = all_{4};   ax = nexttile(tl);  two(ax, q, q.t < 0.03, q.i, 0);   grid(ax, 'on');  title(ax, 'No inrush limiter', 'FontWeight', 'normal');  ylabel(ax, 'i_{line} (A)');  xlabel(ax, 'Time after switching on (ms)');
q = all_{3};   ax = nexttile(tl);  two(ax, q, q.t > t_fault - 0.03 & q.t < t_fault + 0.25, q.v, t_fault);  grid(ax, 'on');  yline(ax, [-60 60], ':');  title(ax, 'Plug pulled in standby, 264 V AC', 'FontWeight', 'normal');  ylabel(ax, 'v_{plug} (V)');  xlabel(ax, 'Time after the plug was pulled (ms)');
for k = 1:2
    q = all_{k};  ax = nexttile(tl);  two(ax, q, q.t > t_fault - 0.1 & q.t < t_fault + 0.7, q.vo, t_fault);  grid(ax, 'on');
    title(ax, sprintf('%s, %s V AC', jobs{k,3}, jobs{k,4}), 'FontWeight', 'normal');  ylabel(ax, 'V_{bus} (V)');  xlabel(ax, 'Time after the fault began (ms)');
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
