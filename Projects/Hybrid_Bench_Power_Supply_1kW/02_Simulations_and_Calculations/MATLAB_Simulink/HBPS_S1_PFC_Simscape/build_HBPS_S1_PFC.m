function build_HBPS_S1_PFC
%BUILD_HBPS_S1_PFC  Builds HBPS_S1_PFC.slx: the switching power stage of the PFC (Section 1, module 1.1) with its mask.
%   Mains, EMI filter, bridge, choke with falling inductance, MOSFET, SiC diode, bus capacitor, LLC as constant power load,
%   digital control at 65 kHz and the two hardware trips. All values come from HBPS_Parameter_Register.csv.
%   Needs Simulink, Simscape and Simscape Electrical (R2026b). Overwrites the .slx. Then run HBPS_S1_check_model.m.
here = fileparts(mfilename('fullpath'));  addpath(here);
mdl = 'HBPS_S1_PFC';
load_system('simulink');  load_system('ee_lib');  load_system('fl_lib');  load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
w = warning('off', 'Simulink:Engine:MdlFileShadowing');  new_system(mdl);  warning(w);
b = [mdl '/PFC_Power_Stage'];
add_block('built-in/Subsystem', b, 'Position', at(120, 80, 220, 330));
circuit(b);  control(b);  trips(b);  mask(b);
n = {'v_ac', 'i_ac', 'v_rect', 'i_L', 'V400', 'i_D', 'v_DS', 'i_C', 'trip', 'd', 'P_cmd', 'gate'};
blk(mdl, 'simulink/Signal Routing/Mux', 'all', at(440, 90, 6, 310), 'Inputs', '12');
for k = 1:12, sig(mdl, sprintf('PFC_Power_Stage/%d', k), sprintf('all/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'log', at(520, 230, 80, 30), 'VariableName', 'hb', 'SaveFormat', 'Timeseries', 'MaxDataPoints', 'inf');
sig(mdl, 'all/1', 'log/1');
blk(mdl, 'simulink/Sinks/Scope', 'Scope', at(540, 320, 40, 60), 'NumInputPorts', '4');
s = {'i_L', 'V400', 'v_rect', 'trip'};  for k = 1:4, sig(mdl, sprintf('PFC_Power_Stage/%d', find(strcmp(n, s{k}))), sprintf('Scope/%d', k)); end
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '0.06', 'MaxStep', '1/(40*65e3)', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on', 'SaveTime', 'off', 'SaveOutput', 'off');
set_param(mdl, 'SimscapeLogType', 'none');
save_system(mdl, fullfile(here, [mdl '.slx']));  close_system(mdl, 0);  fprintf('built %s.slx\n', mdl);
end

% ------------------------------------------------------------------------
function circuit(s)
add = @(l, n, p, varargin) blk(s, l, n, p, varargin{:});
F = 'fl_lib/Electrical/';  AM = [F 'Electrical Sensors/Current Sensor'];  VM = [F 'Electrical Sensors/Voltage Sensor'];
NLC = newline;  DIO = ['ee_lib/Semiconductors &' NLC 'Converters/Diode'];  RES = 'ee_lib/Passive/Resistor';  CAP = 'ee_lib/Passive/Capacitor';
MOS = find_system(['ee_lib/Semiconductors &' NLC 'Converters'], 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^MOSFET\s*\(Ideal');
S2P = 'nesl_utility/Simulink-PS Converter';  P2S = 'nesl_utility/PS-Simulink Converter';  dn = {'Orientation', 'down'};
% mains and filter
add('simulink/Sources/Sine Wave', 'mains', at(30, 205, 40, 40), 'Amplitude', 'sqrt(2)*Vac', 'Frequency', '2*pi*f_ac', 'SampleTime', '0');
add(S2P, 'to_V', at(95, 215, 20, 20), 'Unit', 'V', 'ShowName', 'off');  sig(s, 'mains/1', 'to_V/1');
add([F 'Electrical Sources/Controlled Voltage Source'], 'V_mains', at(140, 205, 40, 40));
add(AM, 'I_ac', at(200, 90, 40, 40));
add(CAP, 'C_x2', at(265, 205, 20, 40), dn{:}, 'c', 'C_x2', 'r', '0.02');
add('ee_lib/Passive/Inductor', 'L2_filter', at(310, 100, 50, 20), 'l', 'L_dm', 'r', 'R_dm');
add(CAP, 'C_x1', at(395, 205, 20, 40), dn{:}, 'c', 'C_x1', 'r', '0.02');
add(CAP, 'C_xd', at(455, 165, 20, 40), dn{:}, 'c', 'C_xd', 'r', '0.02');  add(RES, 'R_xd', at(455, 245, 20, 40), dn{:}, 'R', 'R_xd');
xy = [540 140; 630 140; 540 300; 630 300];
for k = 1:4, add(DIO, sprintf('B%d', k), at(xy(k,1), xy(k,2), 30, 30), 'Orientation', 'up', 'Vf', 'V_f_br', 'Ron', 'R_f_br'); end
% boost stage
add(CAP, 'C_in', at(725, 205, 20, 40), dn{:}, 'c', 'C_in', 'r', '0.01');  add(VM, 'V_rect', at(785, 200, 40, 50));
add('ee_lib/Passive/Nonlinear Inductor', 'L1_choke', at(860, 100, 50, 20), 'parameterization_option', '3', 'Nw', 'N_pfc', 'current_data', 'i_tab', 'magnetic_flux_data', 'phi_tab');
add(RES, 'R_L1', at(935, 100, 40, 20), 'R', 'R_L1');  add(AM, 'I_L', at(1000, 90, 40, 40));
add(MOS{1}, 'Q1', at(1090, 205, 40, 50), 'Rds', 'R_on', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.02', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add(VM, 'V_DS', at(1170, 200, 40, 50));  add(DIO, 'D5', at(1235, 95, 30, 30), 'Vf', 'V_f_sic', 'Ron', 'R_f_sic');  add(AM, 'I_D', at(1290, 90, 40, 40));
add(AM, 'I_C', at(1375, 150, 40, 40), dn{:}, 'NamePlacement', 'alternate');  add(CAP, 'C400', at(1385, 230, 20, 40), dn{:}, 'c', 'C400', 'r', 'ESR', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V400_nom');
add(VM, 'V400_meter', at(1460, 200, 40, 50));  add(RES, 'R_bleed', at(1570, 205, 20, 40), dn{:}, 'R', '330e3');
add('ee_lib/Switches & Breakers/SPST Switch', 'Load_switch', at(1620, 95, 40, 40), 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
add('ee_lib/Passive/Constant Power Load', 'LLC_input', at(1700, 205, 20, 40), dn{:}, 'consumed_power', 'P_load', 'min_supply_voltage', '300');
add(['ee_lib/Connectors &' NLC 'References/Electrical Reference'], 'GND_P', at(1380, 400, 30, 30), 'ShowName', 'off');  add('nesl_utility/Solver Configuration', 'Solver', at(1240, 395, 60, 30));
add('simulink/Signal Routing/From', 'at_gate', at(985, 218, 50, 24), 'GotoTag', 'gate');  add(S2P, 'to_gate', at(1050, 220, 20, 20), 'ShowName', 'off');  sig(s, 'at_gate/1', 'to_gate/1');
add('simulink/Signal Routing/From', 'at_load', at(1495, 38, 60, 24), 'GotoTag', 'load_on');  add(S2P, 'to_load', at(1575, 40, 20, 20), 'ShowName', 'off');  sig(s, 'at_load/1', 'to_load/1');
w = {'to_V','R1','V_mains','R1'; 'V_mains','L1','I_ac','L1'; 'I_ac','R2','C_x2','L1'; 'C_x2','L1','L2_filter','L1'; 'L2_filter','R1','C_x1','L1'; 'C_x1','L1','C_xd','L1'; 'C_xd','R1','R_xd','L1'; ...
     'C_xd','L1','B1','L1'; 'B1','L1','B3','R1'; 'V_mains','R2','C_x2','R1'; 'C_x2','R1','C_x1','R1'; 'C_x1','R1','R_xd','R1'; 'R_xd','R1','B2','L1'; 'B2','L1','B4','R1'; ...
     'B1','R1','B2','R1'; 'B3','L1','B4','L1'; 'B2','R1','C_in','L1'; 'C_in','L1','V_rect','L1'; 'V_rect','L1','L1_choke','L1'; 'L1_choke','R1','R_L1','L1'; 'R_L1','R1','I_L','L1'; ...
     'I_L','R2','Q1','R1'; 'Q1','R1','V_DS','L1'; 'V_DS','L1','D5','L1'; 'D5','R1','I_D','L1'; 'I_D','R2','I_C','L1'; 'I_C','R2','C400','L1'; 'I_D','R2','V400_meter','L1'; ...
     'V400_meter','L1','R_bleed','L1'; 'R_bleed','L1','Load_switch','L2'; 'Load_switch','R1','LLC_input','L1'; 'to_load','R1','Load_switch','L1'; 'to_gate','R1','Q1','L1'; ...
     'B4','L1','C_in','R1'; 'C_in','R1','V_rect','R2'; 'V_rect','R2','Q1','R2'; 'Q1','R2','V_DS','R2'; 'V_DS','R2','C400','R1'; 'C400','R1','V400_meter','R2'; 'V400_meter','R2','R_bleed','R1'; ...
     'R_bleed','R1','LLC_input','R1'; 'C400','R1','GND_P','L1'; 'C400','R1','Solver','R1'};
for k = 1:size(w, 1), wire(s, w{k,:}); end
m = {'i_ac', 'I_ac', 'A'; 'v_rect', 'V_rect', 'V'; 'i_L', 'I_L', 'A'; 'V400', 'V400_meter', 'V'; 'i_D', 'I_D', 'A'; 'v_DS', 'V_DS', 'V'; 'i_C', 'I_C', 'A'};
x = [200 785 1000 1460 1290 1170 1440];  y = [40 300 40 300 40 300 160];
for k = 1:7
    add(P2S, ['m_' m{k,1}], at(x(k) + 5, y(k), 24, 20), 'Unit', m{k,3}, 'ShowName', 'off');  wire(s, m{k,2}, 'R1', ['m_' m{k,1}], 'L1');
    add('simulink/Signal Routing/Goto', ['tag_' m{k,1}], at(x(k) + 45, y(k) - 2, 50, 24), 'GotoTag', m{k,1}, 'ShowName', 'off');  sig(s, ['m_' m{k,1} '/1'], ['tag_' m{k,1} '/1']);
end
add('simulink/Signal Routing/Goto', 'tag_v_ac', at(95, 268, 50, 24), 'GotoTag', 'v_ac', 'ShowName', 'off');  sig(s, 'mains/1', 'tag_v_ac/1');
o = {'v_ac', 'i_ac', 'v_rect', 'i_L', 'V400', 'i_D', 'v_DS', 'i_C', 'trip', 'd', 'P_cmd', 'gate'};
for k = 1:12
    add('simulink/Signal Routing/From', ['out_' o{k}], at(1810, 40 + 40*k, 60, 20), 'GotoTag', o{k}, 'ShowName', 'off');
    add('simulink/Sinks/Out1', o{k}, at(1910, 43 + 40*k, 30, 14));  sig(s, ['out_' o{k} '/1'], [o{k} '/1']);
end
end

% ------------------------------------------------------------------------
function control(S)
% Digital control: sampled once per PWM period in the middle of the on-time; the result is used one period later.
s = [S '/Digital_control'];  sub(S, 'Digital_control', [120 520], 900, {'v_rect', 'i_L', 'V400'}, {'d', 'P_cmd', 'pwm'});
blk(s, 'simulink/Sources/Clock', 'time', at(33, -20, 24, 24));
blk(s, 'simulink/Sources/Constant', 'settings', at(20, 180, 280, 30), 'Value', '[V400_nom Kp_v400 Ki_v400 P_pfc_max Vac L_ctrl f_ci_pfc P_start f_ac]');
blk(s, 'simulink/Signal Routing/Mux', 'inputs', at(340, 20, 6, 200), 'Inputs', '[1 1 1 1 9]');
sig(s, 'time/1', 'inputs/1');  sig(s, 'v_rect/1', 'inputs/2');  sig(s, 'i_L/1', 'inputs/3');  sig(s, 'V400/1', 'inputs/4');  sig(s, 'settings/1', 'inputs/5');
blk(s, 'simulink/Discrete/Zero-Order Hold', 'ADC', at(380, 103, 40, 34), 'SampleTime', '1/f_sw');
blk(s, 'simulink/User-Defined Functions/Interpreted MATLAB Function', 'Interrupt_65kHz', at(450, 100, 140, 40), 'MATLABFcn', 'HBPS_S1_PFC_control', 'OutputDimensions', '2', 'SampleTime', '1/f_sw');
blk(s, 'simulink/Discrete/Unit Delay', 'one_period', at(620, 103, 34, 34), 'SampleTime', '1/f_sw', 'InitialCondition', '[0; P_start]');
blk(s, 'simulink/Signal Routing/Demux', 'two', at(690, 90, 6, 60), 'Outputs', '2');
blk(s, ['simulink/Sources/Repeating' newline 'Sequence'], 'triangle', at(690, 200, 40, 30), 'rep_seq_t', '[0 0.5 1]/f_sw', 'rep_seq_y', '[0 1 0]');
blk(s, 'simulink/Math Operations/Add', 'compare', at(770, 130, 20, 90), 'Inputs', '+-');
blk(s, 'simulink/Discontinuities/Relay', 'PWM', at(820, 160, 40, 30), 'OnSwitchValue', '0', 'OffSwitchValue', '0', 'OnOutputValue', '1', 'OffOutputValue', '0');
sig(s, 'inputs/1', 'ADC/1');  sig(s, 'ADC/1', 'Interrupt_65kHz/1');  sig(s, 'Interrupt_65kHz/1', 'one_period/1');  sig(s, 'one_period/1', 'two/1');
sig(s, 'two/1', 'd/1');  sig(s, 'two/2', 'P_cmd/1');  sig(s, 'two/1', 'compare/1');  sig(s, 'triangle/1', 'compare/2');  sig(s, 'compare/1', 'PWM/1');  sig(s, 'PWM/1', 'pwm/1');
end

% ------------------------------------------------------------------------
function trips(S)
% Tier 1: two comparators, delay of the whole trip path, latch. Nothing here waits for software.
s = [S '/Hardware_trip'];  sub(S, 'Hardware_trip', [700 520], 760, {'i_L', 'V400', 'pwm'}, {'gate', 'trip', 'load_on'});
R = 'simulink/Discontinuities/Relay';
blk(s, R, 'over_current', at(120, 32, 40, 30), 'OnSwitchValue', 'I_pfc_trip', 'OffSwitchValue', '0.9*I_pfc_trip');
blk(s, R, 'over_voltage', at(120, 77, 40, 30), 'OnSwitchValue', 'V400_ovp', 'OffSwitchValue', 'V400_nom');
sig(s, 'i_L/1', 'over_current/1');  sig(s, 'V400/1', 'over_voltage/1');
gate(s, 'any', 'OR', 2, 200, 50, {'over_current', 'over_voltage'});
blk(s, 'simulink/Signal Attributes/Data Type Conversion', 'num', at(255, 50, 40, 30), 'OutDataTypeStr', 'double');  sig(s, 'any/1', 'num/1');
blk(s, 'simulink/Continuous/Transport Delay', 'path_delay', at(320, 50, 40, 30), 'DelayTime', 't_trip_max', 'BufferSize', '4096');  sig(s, 'num/1', 'path_delay/1');
blk(s, R, 'latch', at(390, 50, 40, 30), 'OnSwitchValue', '0.5', 'OffSwitchValue', '-0.5');  sig(s, 'path_delay/1', 'latch/1');
sig(s, 'latch/1', 'trip/1');
gate(s, 'no_trip', 'NOT', 1, 470, 100, {'latch'});
blk(s, 'simulink/Sources/Step', 'event', at(30, 210, 40, 30), 'Time', 't_event', 'Before', '0', 'After', '1', 'SampleTime', '0');
blk(s, 'simulink/Math Operations/Gain', 'stuck', at(120, 170, 60, 30), 'Gain', 'F_stuck');  blk(s, 'simulink/Math Operations/Gain', 'drop', at(120, 230, 60, 30), 'Gain', 'F_drop');
sig(s, 'event/1', 'stuck/1');  sig(s, 'event/1', 'drop/1');
gate(s, 'pwm_or_stuck', 'OR', 2, 250, 130, {'pwm', 'stuck'});
gate(s, 'gate_on', 'AND', 2, 560, 110, {'pwm_or_stuck', 'no_trip'});
blk(s, 'simulink/Math Operations/Gain', 'driver_15V', at(640, 40, 50, 30), 'Gain', '15', 'OutDataTypeStr', 'double', 'ParamDataTypeStr', 'double');  sig(s, 'gate_on/1', 'driver_15V/1');  sig(s, 'driver_15V/1', 'gate/1');
gate(s, 'not_drop', 'NOT', 1, 250, 230, {'drop'});
gate(s, 'load', 'AND', 2, 560, 180, {'not_drop', 'no_trip'});                % a trip also stops the LLC (decision of 2026-12-29)
blk(s, 'simulink/Signal Attributes/Data Type Conversion', 'num2', at(640, 180, 40, 30), 'OutDataTypeStr', 'double');  sig(s, 'load/1', 'num2/1');  sig(s, 'num2/1', 'load_on/1');
end

% ------------------------------------------------------------------------
function mask(b)
here = fileparts(mfilename('fullpath'));
T = readtable(fullfile(here, '..', '..', '..', '00_Project_Management', 'HBPS_Parameter_Register.csv'), 'TextType', 'string');
val = @(n) T.value(T.symbol == n);  H = jsondecode(fileread(fullfile(here, '..', '..', 'Python', 'S1_1_hand.json')));
m = Simulink.Mask.create(b);
m.Type = 'HBPS PFC power stage, Section 1';
m.Description = ['1 kW boost PFC, 85 to 265 V AC to 400 V DC at 65 kHz, switching model with EMI filter, falling choke inductance, digital control ' ...
    'and two hardware trips. Switching and core losses are not in the model. The values come from HBPS_Parameter_Register.csv.'];
g = {'gCase', 'What happens'; 'gChoke', 'Choke L1'; 'gFilter', 'EMI filter'; 'gParts', 'Switches and capacitors'; 'gCtl', 'Control and trips'};
for k = 1:size(g, 1), c = m.addDialogControl('group', g{k,1});  c.Prompt = g{k,2}; end
m.addParameter('Type', 'popup', 'Name', 'scenario', 'Prompt', 'Case', 'TypeOptions', {'Normal operation', 'Load drops to zero', 'Gate stuck on'}, 'Value', 'Normal operation', 'Evaluate', 'on', 'Container', 'gCase');
R_on = val("Rds_25")*(1 + (val("Rds_ratio") - 1)*(100 - 25)/125);
f = @(x) compose("%.12g", x);
q = {'Vac', 'Mains voltage [V RMS]', "85", 'gCase'; 'f_ac', 'Mains frequency [Hz]', "50", 'gCase'; 'P_load', 'Power taken by the LLC [W]', f(H.P400), 'gCase'; 't_event', 'Time of the event [s]', "0.045", 'gCase'; ...
     'R_L1', 'Choke L1: copper resistance at 100 C [ohm]', f(H.R1), 'gChoke'; 'L_dm', 'Filter choke with the stray inductance of the common-mode choke [H]', f(H.Ldm), 'gFilter'; ...
     'R_dm', 'Resistance of both filter chokes at 100 C [ohm]', f(H.Rf), 'gFilter'; 'R_on', 'MOSFET on-resistance at 100 C [ohm]', f(R_on), 'gParts'; 'ESR', 'Bus capacitor: series resistance at high frequency, hot [ohm]', f(val("ESR_hot")), 'gParts'};
r = {'gChoke', {'N_pfc', 'AL_pfc', 'le_pfc', 'hf60_b', 'hf60_c'}; 'gFilter', {'C_x1', 'C_x2', 'C_xd', 'R_xd'}; 'gParts', {'C_in', 'C400', 'V_f_sic', 'R_f_sic', 'V_f_br', 'R_f_br'}; ...
     'gCtl', {'f_sw', 'V400_nom', 'Kp_v400', 'Ki_v400', 'P_pfc_max', 'f_ci_pfc', 'V400_ovp', 'I_pfc_trip', 't_trip_max'}};
for j = 1:4
    for n = r{j,2}
        k = T.symbol == n{1};  assert(sum(k) == 1, n{1});  u = T.unit(k);  t = T.meaning(k);  if u ~= "-", t = t + " [" + u + "]"; end
        q(end+1, :) = {n{1}, char(t), f(T.value(k)), r{j,1}}; %#ok<AGROW>
    end
end
for k = 1:size(q, 1), m.addParameter('Type', 'edit', 'Name', q{k,1}, 'Prompt', q{k,2}, 'Value', char(q{k,3}), 'Container', q{k,4}); end
m.Initialization = sprintf('%s\n', ...
  'F_drop = double(scenario == 2);  F_stuck = double(scenario == 3);', ...
  'i_tab = linspace(0, 60, 121);  L_tab = AL_pfc*N_pfc^2*0.01./(0.01 + hf60_b*(N_pfc*i_tab/le_pfc/79.577).^hf60_c);   % choke inductance against current', ...
  'phi_tab = cumtrapz(i_tab, L_tab)/N_pfc;                                                                        % flux per turn', ...
  'P_start = P_load*1.02;  L_ctrl = (L_tab(1) + interp1(i_tab, L_tab, sqrt(2)*P_start/Vac))/2;', ...
  'assert(V400_nom > sqrt(2)*Vac, ''A boost converter needs a bus voltage above the peak of the mains.'');', ...
  'assert(V400_ovp > V400_nom, ''The over-voltage trip must be above the set-point.'');', ...
  'assert(I_pfc_trip > sqrt(2)*P_start/Vac, ''The current trip must be above the peak of the mains current.'');');
m.Display = 'disp(''HBPS PFC\n85-265 V AC\nto 400 V DC\n1 kW, 65 kHz'')';
end

% ------------------------------------------------------------------------
function sub(S, name, xy, xo, in, out)
% One subsystem with named ports; From and Goto tags of the same names join the subsystems.
s = [S '/' name];  h = 24*max([numel(in), numel(out), 2]) + 10;
add_block('built-in/Subsystem', s, 'Position', at(xy(1) + 100, xy(2), 150, h));
for k = 1:numel(in),  blk(s, 'simulink/Sources/In1', in{k}, at(30, 40*k + 5, 30, 14)); end
for k = 1:numel(out), blk(s, 'simulink/Sinks/Out1', out{k}, at(xo, 40*k + 5, 30, 14)); end
for k = 1:numel(in)
    y = portY(s, 'Inport', k);
    blk(S, 'simulink/Signal Routing/From', [name '_i' num2str(k)], at(xy(1), y - 8, 60, 16), 'GotoTag', in{k}, 'ShowName', 'off');  sig(S, [name '_i' num2str(k) '/1'], sprintf('%s/%d', name, k));
end
for k = 1:numel(out)
    y = portY(s, 'Outport', k);
    blk(S, 'simulink/Signal Routing/Goto', [name '_o' num2str(k)], at(xy(1) + 285, y - 8, 60, 16), 'GotoTag', out{k}, 'ShowName', 'off');  sig(S, sprintf('%s/%d', name, k), [name '_o' num2str(k) '/1']);
end
end

function y = portY(b, kind, k), h = get_param(b, 'PortHandles');  q = get_param(h.(kind)(k), 'Position');  y = q(2); end

function gate(s, name, op, n, x, y, from)
a = {'Operator', op, 'AllPortsSameDT', 'off', 'OutDataTypeStr', 'Inherit: Logical (see Configuration Parameters: Optimization)'};  if n > 1, a = [a {'Inputs', num2str(n)}]; end
blk(s, 'simulink/Logic and Bit Operations/Logical Operator', name, at(x, y, 34, max(30, 14*n)), a{:});
for k = 1:n, sig(s, [from{k} '/1'], sprintf('%s/%d', name, k)); end
end


function p = at(x, y, w, h), p = [x y x+w y+h]; end
function blk(sys, lib, name, p, varargin), add_block(lib, [sys '/' name], 'Position', p, varargin{:}); end
function sig(sys, from, to), add_line(sys, from, to, 'autorouting', 'smart'); end
function wire(sys, a, ka, b, kb), add_line(sys, pport([sys '/' a], ka), pport([sys '/' b], kb), 'autorouting', 'smart'); end
function h = pport(block, key)
% L1, R2 = connection port; P = the pin where a current source delivers its current, N = the other pin
if key == "P", key = 'L1'; elseif key == "N", key = 'R2'; end
ph = get_param(block, 'PortHandles');  h = ph.([key(1) 'Conn'])(str2double(key(2:end)));
end
