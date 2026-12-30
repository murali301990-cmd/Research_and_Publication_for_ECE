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
circuit(b);  control(b);  trips(b);  colours(b);  mask(b);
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
% Four areas, each complete in itself. They are joined only by net connectors (Connection Label), so no wire runs from area to area.
F = 'fl_lib/Electrical/';  AM = [F 'Electrical Sensors/Current Sensor'];  VM = [F 'Electrical Sensors/Voltage Sensor'];
NLC = newline;  DIO = ['ee_lib/Semiconductors &' NLC 'Converters/Diode'];  RES = 'ee_lib/Passive/Resistor';  CAP = 'ee_lib/Passive/Capacitor';
MOS = find_system(['ee_lib/Semiconductors &' NLC 'Converters'], 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^MOSFET\s*\(Ideal');
S2P = 'nesl_utility/Simulink-PS Converter';  dn = {'Orientation', 'down'};  FROM = 'simulink/Signal Routing/From';
area(s, '1  Mains and EMI filter', [0 0 760 300], [0.92 0.96 1.00]);   area(s, '2  Bridge rectifier', [790 0 760 300], [1.00 0.96 0.86]);
area(s, '3  Boost converter', [0 330 760 300], [1.00 0.93 0.91]);      area(s, '4  400 V bus and load', [790 330 760 300], [0.92 0.98 0.93]);
area(s, '5  Digital control', [0 660 760 190], [0.95 0.93 1.00]);      area(s, '6  Hardware trips', [790 660 760 190], [0.99 0.90 0.90]);
area(s, '7  Signals to the scope', [1580 0 250 850], [0.95 0.96 0.97]);

% ---- area 1: mains and EMI filter
o = [0 0];  add = @(l, n, p, varargin) blk(s, l, n, p + [o o], varargin{:});
add('simulink/Sources/Sine Wave', 'mains', at(25, 180, 40, 40), 'Amplitude', 'sqrt(2)*Vac', 'Frequency', '2*pi*f_ac', 'SampleTime', '0');
add(S2P, 'to_V', at(90, 190, 20, 20), 'Unit', 'V', 'ShowName', 'off');  sig(s, 'mains/1', 'to_V/1');
add([F 'Electrical Sources/Controlled Voltage Source'], 'V_mains', at(150, 180, 40, 40));  add(AM, 'I_ac', at(230, 100, 40, 40));
add(CAP, 'C_x2', at(325, 180, 20, 40), dn{:}, 'c', 'C_x2', 'r', '0.02');  add('ee_lib/Passive/Inductor', 'L2_filter', at(385, 120, 50, 20), 'l', 'L_dm', 'r', 'R_dm');
add(CAP, 'C_x1', at(475, 180, 20, 40), dn{:}, 'c', 'C_x1', 'r', '0.02');  add(CAP, 'C_xd', at(560, 150, 20, 40), dn{:}, 'c', 'C_xd', 'r', '0.02');  add(RES, 'R_xd', at(560, 205, 20, 40), dn{:}, 'R', 'R_xd');
wires(s, {'to_V','R1','V_mains','R1'; 'V_mains','L1','I_ac','L1'; 'I_ac','R2','L2_filter','L1'; 'C_x2','L1','L2_filter','L1'; 'L2_filter','R1','C_x1','L1'; 'C_xd','R1','R_xd','L1'});
net(s, 'AC_L', o + [670 NaN], 'right', 'L2_filter', 'R1');  wire(s, 'C_xd', 'L1', 'L2_filter', 'R1');
net(s, 'AC_N', o + [0 14], 'down', 'V_mains', 'R2');  net(s, 'AC_N', [0 14], 'down', 'C_x2', 'R1');  net(s, 'AC_N', [0 14], 'down', 'C_x1', 'R1');  net(s, 'AC_N', [0 10], 'down', 'R_xd', 'R1');
meas(s, 'i_ac', 'I_ac', 'A', o + [250 50]);  add('simulink/Signal Routing/Goto', 'tag_v_ac', at(80, 264, 56, 24), 'GotoTag', 'v_ac', 'ShowName', 'off', 'BackgroundColor', TAG);  sig(s, 'mains/1', 'tag_v_ac/1');

% ---- area 2: bridge
o = [790 0];  add = @(l, n, p, varargin) blk(s, l, n, p + [o o], varargin{:});
xy = [170 95; 290 95; 170 205; 290 205];
for k = 1:4, add(DIO, sprintf('D%d', k), at(xy(k,1), xy(k,2), 30, 30), 'Orientation', 'up', 'Vf', 'V_f_br', 'Ron', 'R_f_br'); end
add(CAP, 'C_in', at(430, 150, 20, 40), dn{:}, 'c', 'C_in', 'r', '0.01');  add(VM, 'V_rect', at(640, 130, 40, 50));
wires(s, {'D1','L1','D3','R1'; 'D2','L1','D4','R1'; 'D1','R1','D2','R1'; 'D3','L1','D4','L1'; 'D2','R1','C_in','L1'});
net(s, 'AC_L', o + [100 165], 'left', 'D1', 'L1');  net(s, 'AC_N', o + [355 165], 'right', 'D2', 'L1');  net(s, 'RECT', o + [510 NaN], 'right', 'D2', 'R1');  net(s, 'GND_P', o + [355 NaN], 'right', 'D4', 'L1');
net(s, 'GND_P', [0 14], 'down', 'C_in', 'R1');  meter(s, 'V_rect', 'RECT', 'GND_P', 'v_rect');

% ---- area 3: boost converter
o = [0 330];  add = @(l, n, p, varargin) blk(s, l, n, p + [o o], varargin{:});
add('ee_lib/Passive/Nonlinear Inductor', 'L1_choke', at(100, 110, 50, 20), 'parameterization_option', '3', 'Nw', 'N_pfc', 'current_data', 'i_tab', 'magnetic_flux_data', 'phi_tab');
add(RES, 'R_L1', at(185, 110, 40, 20), 'R', 'R_L1');  add(AM, 'I_L', at(255, 100, 40, 40));
add(MOS{1}, 'Q1', at(345, 175, 40, 50), 'Rds', 'R_on', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.02', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add(DIO, 'D5', at(440, 115, 30, 30), 'Vf', 'V_f_sic', 'Ron', 'R_f_sic');  add(AM, 'I_D', at(510, 110, 40, 40));  add(VM, 'V_DS', at(680, 160, 40, 50));
add(FROM, 'at_gate', at(205, 188, 60, 24), 'GotoTag', 'gate', 'ShowName', 'off', 'BackgroundColor', TAG);  add(S2P, 'to_gate', at(290, 190, 20, 20), 'ShowName', 'off');  sig(s, 'at_gate/1', 'to_gate/1');
wires(s, {'L1_choke','R1','R_L1','L1'; 'R_L1','R1','I_L','L1'; 'I_L','R2','D5','L1'; 'Q1','R1','D5','L1'; 'D5','R1','I_D','L1'; 'to_gate','R1','Q1','L1'});
net(s, 'RECT', o + [65 NaN], 'left', 'L1_choke', 'L1');  net(s, 'SW', o + [410 95], 'up', 'D5', 'L1');  net(s, 'BUS400', o + [590 NaN], 'right', 'I_D', 'R2');  net(s, 'GND_P', [0 14], 'down', 'Q1', 'R2');
meas(s, 'i_L', 'I_L', 'A', o + [275 50]);  meas(s, 'i_D', 'I_D', 'A', o + [530 50]);  meter(s, 'V_DS', 'SW', 'GND_P', 'v_DS');

% ---- area 4: bus and load
o = [790 330];  add = @(l, n, p, varargin) blk(s, l, n, p + [o o], varargin{:});
add(AM, 'I_C', at(120, 130, 40, 40), dn{:}, 'NamePlacement', 'alternate');  add(CAP, 'C400', at(125, 195, 20, 40), dn{:}, 'c', 'C400', 'r', 'ESR', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', 'V400_nom');
add(RES, 'R_bleed', at(330, 150, 20, 40), dn{:}, 'R', '330e3');
add('ee_lib/Switches & Breakers/SPST Switch', 'Load_switch', at(410, 80, 40, 40), 'R_closed', '1e-3', 'G_open', '1e-9', 'Threshold', '0.5');
add('ee_lib/Passive/Constant Power Load', 'LLC_input', at(480, 150, 20, 40), dn{:}, 'consumed_power', 'P_load', 'min_supply_voltage', '300');  add(VM, 'V400_meter', at(650, 150, 40, 50));
add(FROM, 'at_load', at(300, 32, 66, 24), 'GotoTag', 'load_on', 'ShowName', 'off', 'BackgroundColor', TAG);  add(S2P, 'to_load', at(385, 34, 20, 20), 'ShowName', 'off');  sig(s, 'at_load/1', 'to_load/1');
add('nesl_utility/Solver Configuration', 'Solver', at(240, 240, 60, 30));  add(['ee_lib/Connectors &' NLC 'References/Electrical Reference'], 'GND_ref', at(335, 265, 26, 22), 'ShowName', 'off');
wires(s, {'I_C','R2','C400','L1'; 'to_load','R1','Load_switch','L1'; 'Load_switch','R1','LLC_input','L1'; 'R_bleed','L1','Load_switch','L2'; 'Solver','R1','GND_ref','L1'});
net(s, 'BUS400', o + [70 NaN], 'left', 'Load_switch', 'L2');  wire(s, 'I_C', 'L1', 'Load_switch', 'L2');
net(s, 'GND_P', [0 12], 'down', 'C400', 'R1');  net(s, 'GND_P', [0 14], 'down', 'R_bleed', 'R1');  net(s, 'GND_P', [0 14], 'down', 'LLC_input', 'R1');  net(s, 'GND_P', o + [400 255], 'right', 'GND_ref', 'L1');
meas(s, 'i_C', 'I_C', 'A', o + [185 185]);  meter(s, 'V400_meter', 'BUS400', 'GND_P', 'V400');

% ---- area 7: outputs
q = {'v_ac', 'i_ac', 'v_rect', 'i_L', 'V400', 'i_D', 'v_DS', 'i_C', 'trip', 'd', 'P_cmd', 'gate'};
for k = 1:12
    blk(s, FROM, ['out_' q{k}], at(1610, 10 + 62*k, 66, 24), 'GotoTag', q{k}, 'ShowName', 'off', 'BackgroundColor', TAG);
    blk(s, 'simulink/Sinks/Out1', q{k}, at(1740, 15 + 62*k, 30, 14));  sig(s, ['out_' q{k} '/1'], [q{k} '/1']);
end
end

function c = TAG, c = '[1 0.97 0.80]'; end
function c = netcolor(n)
% The same colours as in the guide: brown live, blue neutral, orange rectified, violet switching node, red 400 V bus, grey GND_P
k = {'AC_L', 'AC_N', 'RECT', 'SW', 'BUS400', 'GND_P'};  v = {'[0.78 0.55 0.35]', '[0.45 0.65 0.90]', '[1 0.70 0.35]', '[0.72 0.55 0.90]', '[0.95 0.45 0.42]', '[0.72 0.76 0.80]'};  c = v{strcmp(k, n)};
end
function area(s, name, r, c), add_block('built-in/Area', [s '/' name], 'Position', [r(1) r(2) r(1)+r(3) r(2)+r(4)], 'ForegroundColor', mat2str(c), 'FontSize', 15, 'FontWeight', 'bold'); end
function wires(s, w), for k = 1:size(w, 1), wire(s, w{k,:}); end, end
function net(s, name, xy, dir, block, port)
% Net connector. xy = place of its pin (NaN: level with the port); [0 d] with 'down' or 'up' = distance d from the port.
h = pport([s '/' block], port);  q = get_param(h, 'Position');  if xy(1) == 0, xy = q + [0 xy(2)]*(1 - 2*strcmp(dir, 'up')); end;  if isnan(xy(2)), xy(2) = q(2); end
switch dir, case 'right', p = [xy(1) xy(2)-8 xy(1)+16 xy(2)+8]; case 'left', p = [xy(1)-16 xy(2)-8 xy(1) xy(2)+8]; case 'down', p = [xy(1)-8 xy(2) xy(1)+8 xy(2)+16]; case 'up', p = [xy(1)-8 xy(2)-16 xy(1)+8 xy(2)]; end
b = add_block('nesl_utility/Connection Label', [s '/' name], 'MakeNameUnique', 'on', 'Position', p, 'Orientation', dir, 'Label', name, 'ShowName', 'off', 'BackgroundColor', netcolor(name));
l = get_param(b, 'PortHandles');  add_line(s, l.LConn(1), h, 'autorouting', 'smart');
end
function meas(s, tag, sensor, unit, xy)
blk(s, 'nesl_utility/PS-Simulink Converter', ['m_' tag], [xy xy + [24 20]], 'Unit', unit, 'ShowName', 'off');  wire(s, sensor, 'R1', ['m_' tag], 'L1');
blk(s, 'simulink/Signal Routing/Goto', ['tag_' tag], [xy + [42 -2] xy + [98 22]], 'GotoTag', tag, 'ShowName', 'off', 'BackgroundColor', TAG);  sig(s, ['m_' tag '/1'], ['tag_' tag '/1']);
end
function meter(s, block, a, b, tag)
% A voltmeter stands alone: both pins go to net connectors, the reading leaves to the left.
net(s, a, [0 12], 'up', block, 'L1');  net(s, b, [0 26], 'down', block, 'R2');  p = get_param([s '/' block], 'Position');  xy = [p(1) - 44, p(4) + 8];
blk(s, 'nesl_utility/PS-Simulink Converter', ['m_' tag], [xy xy + [24 20]], 'Unit', 'V', 'Orientation', 'left', 'ShowName', 'off');  wire(s, block, 'R1', ['m_' tag], 'L1');
blk(s, 'simulink/Signal Routing/Goto', ['tag_' tag], [xy + [-74 -2] xy + [-18 22]], 'GotoTag', tag, 'Orientation', 'left', 'ShowName', 'off', 'BackgroundColor', TAG);  sig(s, ['m_' tag '/1'], ['tag_' tag '/1']);
end

% ------------------------------------------------------------------------
function control(S)
% Digital control: sampled once per PWM period in the middle of the on-time; the result is used one period later.
s = [S '/Digital_control'];  sub(S, 'Digital_control', [160 720], 900, {'v_rect', 'i_L', 'V400'}, {'d', 'P_cmd', 'pwm'});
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
s = [S '/Hardware_trip'];  sub(S, 'Hardware_trip', [950 720], 760, {'i_L', 'V400', 'pwm'}, {'gate', 'trip', 'load_on'});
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
function colours(b)
% Blocks coloured by what they do: blue measured, violet calculated, orange PWM, red trip, yellow logic, green gate driver, grey test event
c = {'Digital_control', '[0.86 0.93 1.00]', {'v_rect', 'i_L', 'V400', 'ADC'}; 'Digital_control', '[0.90 0.86 1.00]', {'settings', 'Interrupt_65kHz', 'one_period'}; 'Digital_control', '[1.00 0.88 0.72]', {'triangle', 'compare', 'PWM', 'pwm', 'd', 'P_cmd'}; ...
     'Hardware_trip', '[0.86 0.93 1.00]', {'i_L', 'V400'}; 'Hardware_trip', '[1.00 0.80 0.78]', {'over_current', 'over_voltage', 'path_delay', 'latch', 'trip'}; 'Hardware_trip', '[1.00 0.95 0.70]', {'any', 'num', 'no_trip', 'pwm_or_stuck', 'gate_on', 'not_drop', 'load', 'num2', 'load_on'}; ...
     'Hardware_trip', '[0.80 0.94 0.82]', {'driver_15V', 'gate'}; 'Hardware_trip', '[1.00 0.88 0.72]', {'pwm'}; 'Hardware_trip', '[0.88 0.90 0.93]', {'event', 'stuck', 'drop'}};
for k = 1:size(c, 1), for n = c{k,3}, set_param([b '/' c{k,1} '/' n{1}], 'BackgroundColor', c{k,2}); end, end
for n = {'Digital_control', 'Hardware_trip'}, set_param([b '/' n{1}], 'ContentPreviewEnabled', 'off'); end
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
    blk(S, 'simulink/Signal Routing/From', [name '_i' num2str(k)], at(xy(1), y - 10, 66, 20), 'GotoTag', in{k}, 'ShowName', 'off', 'BackgroundColor', TAG);  sig(S, [name '_i' num2str(k) '/1'], sprintf('%s/%d', name, k));
end
for k = 1:numel(out)
    y = portY(s, 'Outport', k);
    blk(S, 'simulink/Signal Routing/Goto', [name '_o' num2str(k)], at(xy(1) + 285, y - 10, 66, 20), 'GotoTag', out{k}, 'ShowName', 'off', 'BackgroundColor', TAG);  sig(S, sprintf('%s/%d', name, k), [name '_o' num2str(k) '/1']);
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
