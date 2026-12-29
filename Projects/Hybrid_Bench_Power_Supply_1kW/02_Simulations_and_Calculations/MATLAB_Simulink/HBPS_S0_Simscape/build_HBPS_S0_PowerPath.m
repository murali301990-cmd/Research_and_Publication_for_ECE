function build_HBPS_S0_PowerPath()
%BUILD_HBPS_S0_POWERPATH  Builds HBPS_S0_PowerPath.slx from nothing: circuit, control tiers and mask.
%   Simscape circuit with two separate grounds (mains side and 48 V side). The PFC and the LLC are
%   average current sources; the battery switch, its current limit, the diodes and the capacitors are circuit parts.
%   Tier 1 = comparators and latches, Tier 2 = the tested supervisor at 1 kHz, Tier 3 = control code at 65 kHz.
%   All numbers come from 00_Project_Management/HBPS_Parameter_Register.csv and appear in the mask.
%   Needs Simulink, Simscape and Simscape Electrical (tested in R2026b). Then run HBPS_S0_check_model.m.

mdl  = 'HBPS_S0_PowerPath';
here = fileparts(mfilename('fullpath'));
addpath(here, fullfile(here, '..', 'HBPS_S0_Sequencing'));
load_system('simulink'); load_system('fl_lib'); load_system('ee_lib'); load_system('nesl_utility');
if bdIsLoaded(mdl), close_system(mdl, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');  new_system(mdl);  warning(ws);
S = [mdl '/HBPS_System'];
add_block('built-in/Subsystem', S, 'Position', [260 60 480 420]);

%% inside the masked block: one subsystem per job, joined by named signals
sub(S, 'Scenario',        [40 40], 260,   {}, {'ac', 'batt', 'fault_in', 'reset'});
sub(S, 'Tier1_Hardware',  [340 40], 1660,  {'V400', 'V48', 'fault_in', 'batt', 'pfc_en', 'llc_en', 'dis_en', 'arm', 'out_en', 'clear'}, {'pfc_on', 'llc_on', 'dis_on', 'out_on', 'flt'});
sub(S, 'Tier2_Supervisor',[640 40], 520,  {'ac', 'V400', 'V_LLC', 'V48', 'batt', 'flt', 'fault_in', 'dis_on', 'reset'}, {'pfc_en', 'llc_en', 'dis_en', 'arm', 'chg_en', 'out_en', 'clear', 'mode', 'g'});
sub(S, 'Tier3_Control',   [340 420], 500, {'V400', 'V_LLC', 'pfc_on', 'llc_on', 'ac'}, {'P_pfc', 'I_llc_cmd'});
sub(S, 'Average_Stages',  [640 420], 560, {'P_pfc', 'I_llc_cmd', 'V400', 'V_LLC', 'V48', 'pfc_on', 'llc_on', 'chg_en', 'flt', 'dis_on'}, {'i_pfc', 'i_llc', 'i_llc_in', 'i_chg'});
sub(S, 'Power_Circuit',   [940 420], 2400, {'ac', 'i_pfc', 'i_llc_in', 'i_llc', 'i_chg', 'dis_on', 'out_on'}, {'V400', 'V_LLC', 'V48', 'i_pack', 'i_diode', 'v_sw'});
scenario([S '/Scenario']);  tier1([S '/Tier1_Hardware']);  tier2([S '/Tier2_Supervisor']);  tier3([S '/Tier3_Control']);
stages([S '/Average_Stages']);  circuit([S '/Power_Circuit']);
out = {'V400', 'V_LLC', 'V48', 'i_pack', 'i_diode', 'v_sw', 'mode', 'out_on', 'dis_on', 'flt', 'ac'};
for k = 1:numel(out)
    blk(S, 'simulink/Signal Routing/From', ['O_' out{k}], at(980, 30 + 30*k, 60, 20), 'GotoTag', out{k}, 'ShowName', 'off');
    blk(S, 'simulink/Sinks/Out1', [out{k} '_out'], at(1090, 33 + 30*k, 30, 14));
    sig(S, ['O_' out{k} '/1'], [out{k} '_out/1']);
end
mask(S);

%% top level: scope and log
blk(mdl, 'simulink/Sinks/Scope', 'Scope', at(640, 60, 60, 220));
cfg = get_param([mdl '/Scope'], 'ScopeConfiguration');  cfg.NumInputPorts = '4';  cfg.LayoutDimensions = [4 1];
ch = {1, 3, 4, 7};  ti = {'400 V bus', '48 V bus', 'Battery current', 'Supervisor mode'};  un = {'V', 'V', 'A', ''};
for k = 1:4, sig(mdl, sprintf('HBPS_System/%d', ch{k}), sprintf('Scope/%d', k)); end
for k = 1:4, cfg.ActiveDisplay = k;  cfg.Title = ti{k};  cfg.YLabel = un{k};  cfg.ShowGrid = true; end
blk(mdl, 'simulink/Signal Routing/Mux', 'Mux', at(640, 320, 6, 220), 'Inputs', num2str(numel(out)));
for k = 1:numel(out), sig(mdl, sprintf('HBPS_System/%d', k), sprintf('Mux/%d', k)); end
blk(mdl, 'simulink/Sinks/To Workspace', 'Log', at(690, 415, 70, 30), 'VariableName', 'hb', 'SaveFormat', 'Timeseries');
sig(mdl, 'Mux/1', 'Log/1');
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '5.2', 'MaxStep', '1e-3', 'RelTol', '1e-4', 'BooleanDataType', 'off', 'ReturnWorkspaceOutputs', 'on', ...
    'PreLoadFcn', 'addpath(fullfile(fileparts(get_param(bdroot,''FileName'')),''..'',''HBPS_S0_Sequencing''),fileparts(get_param(bdroot,''FileName'')));');
save_system(mdl, fullfile(here, [mdl '.slx']));
end

% ------------------------------------------------------------------------
function scenario(s)
% Event times. The hardware fault lasts 10 us only, so the 1 kHz supervisor alone would miss it.
P = 'simulink/Sources/Pulse Generator';  K = 'simulink/Sources/Constant';
blk(s, K, 'one', at(40, 30, 40, 30), 'Value', '1');
blk(s, P, 'Mains_gap', at(40, 90, 40, 30), 'Amplitude', 'F_gap', 'Period', '100', 'PulseWidth', 't_gap', 'PhaseDelay', '1.5');
blk(s, 'simulink/Math Operations/Add', 'mains', at(150, 40, 20, 70), 'Inputs', '+-');
blk(s, K, 'battery', at(40, 150, 40, 30), 'Value', 'F_batt');
blk(s, P, 'Fault_10us', at(40, 210, 40, 30), 'Amplitude', 'F_fault', 'Period', '100', 'PulseWidth', '10e-6', 'PhaseDelay', '1.5002');
blk(s, P, 'Reset_button', at(40, 270, 40, 30), 'Amplitude', 'F_fault', 'Period', '100', 'PulseWidth', '0.01', 'PhaseDelay', '3');
sig(s, 'one/1', 'mains/1');  sig(s, 'Mains_gap/1', 'mains/2');
sig(s, 'mains/1', 'ac/1');  sig(s, 'battery/1', 'batt/1');  sig(s, 'Fault_10us/1', 'fault_in/1');  sig(s, 'Reset_button/1', 'reset/1');
end

function tier1(s)
% Hardware only: comparators with two levels, two latches and AND gates. Commands arrive one fast cycle later.
R = 'simulink/Discontinuities/Relay';  A = 'simulink/Math Operations/Add';  G = 'simulink/Math Operations/Gain';
c = {'pfc_en', 'llc_en', 'dis_en', 'arm', 'out_en', 'clear'};
for k = 1:6
    q = get_param([s '/' c{k}], 'Position');
    blk(s, 'simulink/Discrete/Unit Delay', ['z_' c{k}], at(100, q(2) - 6, 30, 26), 'SampleTime', '1/65000');  sig(s, [c{k} '/1'], ['z_' c{k} '/1']);
end
blk(s, R, 'V400_window', at(200, 30, 50, 30), 'OnSwitchValue', 'V400_on', 'OffSwitchValue', 'V400_off');
blk(s, R, 'V48_window', at(200, 80, 50, 30), 'OnSwitchValue', 'V48_on', 'OffSwitchValue', 'V48_off');
blk(s, R, 'V48_too_high', at(200, 130, 50, 30), 'OnSwitchValue', 'V48_ovp', 'OffSwitchValue', 'V48_ovp - 1');
blk(s, R, 'V48_low_46V', at(200, 180, 50, 30), 'OnSwitchValue', 'V48_ups + 1e-3', 'OffSwitchValue', 'V48_ups', 'OnOutputValue', '0', 'OffOutputValue', '1');
sig(s, 'V400/1', 'V400_window/1');  for b = {'V48_window', 'V48_too_high', 'V48_low_46V'}, sig(s, 'V48/1', [b{1} '/1']); end
% fault latch: set wins, cleared by the supervisor after the reset button
gate(s, 'any_fault', 'OR', 2, 320, 130, {'V48_too_high', 'fault_in'});  gate(s, 'no_fault_now', 'NOT', 1, 400, 200, {'any_fault'});
gate(s, 'may_clear', 'AND', 2, 470, 190, {'no_fault_now', 'z_clear'});
latch(s, 'Fault_latch', 560, 140, 'any_fault', 'may_clear');  sig(s, 'Fault_latch/1', 'flt/1');  gate(s, 'OK', 'NOT', 1, 780, 60, {'Fault_latch'});
% battery take-over: 46 V comparator, 5 us of comparator and driver delay, latch until the supervisor holds the switch
gate(s, 'not_held', 'NOT', 1, 320, 420, {'z_dis_en'});
gate(s, 'take_over', 'AND', 5, 860, 300, {'V48_low_46V', 'z_arm', 'OK', 'batt', 'not_held'});
blk(s, G, 'up_down', at(920, 310, 40, 30), 'Gain', '2');  blk(s, 'simulink/Sources/Constant', 'one', at(920, 360, 30, 30), 'Value', '1');
blk(s, A, 'rate', at(980, 315, 20, 60), 'Inputs', '+-');  blk(s, G, 'in_us', at(1020, 330, 40, 30), 'Gain', '1e6');
blk(s, 'simulink/Continuous/Integrator', 'Timer_us', at(1080, 330, 30, 30), 'LimitOutput', 'on', 'UpperSaturationLimit', '1e6*t_ups_act + 1', 'LowerSaturationLimit', '0');
blk(s, R, 'time_over', at(1130, 330, 40, 30), 'OnSwitchValue', '1e6*t_ups_act', 'OffSwitchValue', '1e6*t_ups_act/2');
sig(s, 'take_over/1', 'up_down/1');  sig(s, 'up_down/1', 'rate/1');  sig(s, 'one/1', 'rate/2');  sig(s, 'rate/1', 'in_us/1');  sig(s, 'in_us/1', 'Timer_us/1');  sig(s, 'Timer_us/1', 'time_over/1');
gate(s, 'no_battery', 'NOT', 1, 860, 440, {'batt'});  gate(s, 'open_latch', 'OR', 3, 940, 430, {'Fault_latch', 'no_battery', 'z_dis_en'});
gate(s, 'close_latch', 'AND', 2, 1200, 380, {'time_over', 'OK'});
latch(s, 'Switch_latch', 1270, 390, 'close_latch', 'open_latch');
gate(s, 'hold_or_latch', 'OR', 2, 1480, 390, {'z_dis_en', 'Switch_latch'});
gate(s, 'BATT_ON', 'AND', 3, 1550, 390, {'hold_or_latch', 'OK', 'batt'});  sig(s, 'BATT_ON/1', 'dis_on/1');
% enable chain
gate(s, 'PFC_EN', 'AND', 2, 1550, 40, {'z_pfc_en', 'OK'});                    sig(s, 'PFC_EN/1', 'pfc_on/1');
gate(s, 'LLC_EN', 'AND', 3, 1550, 110, {'z_llc_en', 'V400_window', 'OK'});    sig(s, 'LLC_EN/1', 'llc_on/1');
gate(s, 'OUT_EN', 'AND', 3, 1550, 190, {'z_out_en', 'V48_window', 'OK'});     sig(s, 'OUT_EN/1', 'out_on/1');
end

function tier2(s)
blk(s, 'simulink/Sources/Clock', 'time', at(30, 5, 24, 24));
blk(s, 'simulink/Sources/Constant', 'pack_voltage', at(30, 420, 40, 24), 'Value', 'V_pack');
blk(s, 'simulink/Sources/Constant', 'settings', at(30, 470, 60, 24), 'Value', '[V400_on V400_off V48_on V48_off t_ac_lost t_ac_good t_return t_pfc_ramp t_llc_ramp]');
blk(s, 'simulink/Signal Routing/Mux', 'Mux', at(180, 20, 6, 440), 'Inputs', '[1 1 1 1 1 1 1 1 1 1 1 9]');
blk(s, 'simulink/User-Defined Functions/Interpreted MATLAB Function', 'Supervisor_1kHz', at(240, 215, 120, 50), 'MATLABFcn', 'HBPS_S0_tier2_block', 'OutputDimensions', '9', 'SampleTime', '1e-3');
blk(s, 'simulink/Signal Routing/Demux', 'Demux', at(420, 20, 6, 440), 'Outputs', '9');
o = {'time', 'ac', 'V400', 'V_LLC', 'V48', 'pack_voltage', 'batt', 'flt', 'fault_in', 'dis_on', 'reset', 'settings'};
for k = 1:12, sig(s, [o{k} '/1'], sprintf('Mux/%d', k)); end
sig(s, 'Mux/1', 'Supervisor_1kHz/1');  sig(s, 'Supervisor_1kHz/1', 'Demux/1');
o = {'pfc_en', 'llc_en', 'dis_en', 'arm', 'chg_en', 'out_en', 'clear', 'mode', 'g'};
for k = 1:9, sig(s, sprintf('Demux/%d', k), [o{k} '/1']); end
end

function tier3(s)
blk(s, 'simulink/Sources/Clock', 'time', at(30, 5, 24, 24));
blk(s, 'simulink/Sources/Constant', 'settings', at(30, 300, 60, 24), 'Value', '[V400_nom Kp_v400 Ki_v400 P_pfc_max t_pfc_ramp V48_nom I_llc_max t_llc_ramp]');
blk(s, 'simulink/Signal Routing/Mux', 'Mux', at(180, 20, 6, 300), 'Inputs', '[1 1 1 1 1 1 8]');
blk(s, 'simulink/User-Defined Functions/Interpreted MATLAB Function', 'Control_65kHz', at(240, 145, 120, 50), 'MATLABFcn', 'HBPS_S0_tier3_block', 'OutputDimensions', '2', 'SampleTime', '1/65000');
blk(s, 'simulink/Signal Routing/Demux', 'Demux', at(400, 40, 6, 120), 'Outputs', '2');
o = {'time', 'V400', 'V_LLC', 'pfc_on', 'llc_on', 'ac', 'settings'};
for k = 1:7, sig(s, [o{k} '/1'], sprintf('Mux/%d', k)); end
sig(s, 'Mux/1', 'Control_65kHz/1');  sig(s, 'Control_65kHz/1', 'Demux/1');  sig(s, 'Demux/1', 'P_pfc/1');  sig(s, 'Demux/2', 'I_llc_cmd/1');
end

function stages(s)
% Power balance of the two converters and of the charger, as currents for the circuit.
X = 'simulink/Math Operations/Product';  L = 'simulink/Discontinuities/Saturation';  G = 'simulink/Math Operations/Gain';
blk(s, L, 'V400_min', at(120, 110, 30, 30), 'LowerLimit', '50', 'UpperLimit', '1000');  sig(s, 'V400/1', 'V400_min/1');
blk(s, L, 'V48_min', at(120, 210, 30, 30), 'LowerLimit', '20', 'UpperLimit', '1000');   sig(s, 'V48/1', 'V48_min/1');
blk(s, X, 'x_pfc', at(260, 30, 30, 60), 'Inputs', '*/*');       sig(s, 'P_pfc/1', 'x_pfc/1');  sig(s, 'V400_min/1', 'x_pfc/2');  sig(s, 'pfc_on/1', 'x_pfc/3');  sig(s, 'x_pfc/1', 'i_pfc/1');
blk(s, X, 'x_llc', at(260, 110, 30, 40), 'Inputs', '**');       sig(s, 'I_llc_cmd/1', 'x_llc/1');  sig(s, 'llc_on/1', 'x_llc/2');  sig(s, 'x_llc/1', 'i_llc/1');
blk(s, X, 'x_in', at(360, 170, 30, 60), 'Inputs', '**/');       sig(s, 'x_llc/1', 'x_in/1');  sig(s, 'V_LLC/1', 'x_in/2');  sig(s, 'V400_min/1', 'x_in/3');
blk(s, G, 'by_eta', at(420, 185, 50, 30), 'Gain', '1/eta_LLC'); sig(s, 'x_in/1', 'by_eta/1');  sig(s, 'by_eta/1', 'i_llc_in/1');
blk(s, 'simulink/Math Operations/Bias', 'above_regen', at(200, 270, 50, 30), 'Bias', '-V48_regen');  sig(s, 'V48/1', 'above_regen/1');
blk(s, G, 'A_per_V', at(270, 270, 40, 30), 'Gain', '20');       sig(s, 'above_regen/1', 'A_per_V/1');
blk(s, L, 'charger_limit', at(330, 270, 30, 30), 'LowerLimit', '0', 'UpperLimit', 'P_chg_max/V48_regen');  sig(s, 'A_per_V/1', 'charger_limit/1');
gate(s, 'fault_or_battery', 'OR', 2, 200, 330, {'flt', 'dis_on'});  gate(s, 'charger_allowed', 'NOT', 1, 300, 330, {'fault_or_battery'});   % hardware interlock: never charge while the battery feeds the bus
blk(s, X, 'x_chg', at(420, 270, 30, 60), 'Inputs', '***');      sig(s, 'charger_limit/1', 'x_chg/1');  sig(s, 'chg_en/1', 'x_chg/2');  sig(s, 'charger_allowed/1', 'x_chg/3');  sig(s, 'x_chg/1', 'i_chg/1');
end

function circuit(s)
% The Simscape network. GND_P is the mains side, GND_S the 48 V side: no wire joins them.
F = 'fl_lib/Electrical/';  I = [F 'Electrical Sources/Controlled Current Source'];  U = [F 'Electrical Sources/Controlled Voltage Source'];
R = [F 'Electrical Elements/Resistor'];  D = [F 'Electrical Elements/Diode'];  C = 'ee_lib/Passive/Capacitor';  GR = [F 'Electrical Elements/Electrical Reference'];
VM = [F 'Electrical Sensors/Voltage Sensor'];  AM = [F 'Electrical Sensors/Current Sensor'];  Z = 'nesl_utility/Solver Configuration';
S2P = 'nesl_utility/Simulink-PS Converter';  P2S = 'nesl_utility/PS-Simulink Converter';  SW = 'ee_lib/Switches & Breakers/SPST Switch';  Q = 'fl_lib/Physical Signals/';
add = @(l, n, p, varargin) blk(s, l, n, p, varargin{:});
% mains side
add('simulink/Math Operations/Gain', 'mains_peak', at(110, 268, 50, 24), 'Gain', '230*sqrt(2)');  sig(s, 'ac/1', 'mains_peak/1');
i2 = {'mains_peak', 'ps_ac', 'V'; 'i_pfc', 'ps_pfc', 'A'; 'i_llc_in', 'ps_in', 'A'; 'i_llc', 'ps_llc', 'A'; 'i_chg', 'ps_chg', 'A'; 'dis_on', 'ps_dis', '1'; 'out_on', 'ps_out', '1'};
xy = [200 270; 410 330; 760 330; 940 330; 1500 60; 1480 345; 1980 60];  ins = {'ac', 'i_pfc', 'i_llc_in', 'i_llc', 'i_chg', 'dis_on', 'out_on'};
for k = 1:7
    q = xy(k,:);  if k == 1, q(1) = 100; end
    set_param([s '/' ins{k}], 'Position', at(q(1) - 70, q(2) + 3, 30, 14));
    add(S2P, i2{k,2}, at(xy(k,1), xy(k,2), 20, 20), 'Unit', i2{k,3}, 'ShowName', 'off');  sig(s, [i2{k,1} '/1'], [i2{k,2} '/1']); end
v = {'Orientation', 'down'};
add(U, 'Rectified_mains', at(240, 200, 40, 40));  add(R, 'NTC', at(300, 140, 40, 20), 'R', 'R_ntc');  add(D, 'D_bridge', at(360, 135, 30, 30), 'Vf', '1.4', 'Ron', '0.1', 'Goff', '1e-8');
add(I, 'PFC_average', at(440, 200, 40, 40));  add(C, 'C400', at(570, 200, 20, 40), v{:}, 'c', 'C400', 'r', '1e-3', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(VM, 'V400_meter', at(650, 195, 40, 50));  add(I, 'LLC_input', at(800, 200, 40, 40));  add(GR, 'GND_P', at(565, 300, 30, 30), 'ShowName', 'off');  add(Z, 'Solver_P', at(640, 300, 60, 30));
% 48 V side
add(I, 'LLC_output', at(980, 200, 40, 40));  add(C, 'C_LLC', at(1075, 200, 20, 40), v{:}, 'c', 'C_LLC', 'r', '1e-3', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(R, 'Bleed_1', at(1125, 210, 40, 20), v{:}, 'R', '2000');  add(VM, 'V_LLC_meter', at(1190, 195, 40, 50));
add(D, 'Ideal_diode', at(1255, 135, 30, 30), 'Vf', '1e-3', 'Ron', 'R_llc_path', 'Goff', '1e-8');  add(AM, 'I_diode_meter', at(1310, 130, 40, 40));
add(C, 'C48', at(1390, 200, 20, 40), v{:}, 'c', 'C48', 'r', '1e-3', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(R, 'Bleed_2', at(1440, 210, 40, 20), v{:}, 'R', '2000');  add(VM, 'V48_meter', at(1880, 195, 40, 50));  add(GR, 'GND_S', at(1385, 300, 30, 30), 'ShowName', 'off');  add(Z, 'Solver_S', at(1450, 280, 60, 30));
add('fl_lib/Electrical/Electrical Sources/DC Voltage Source', 'Battery_16S', at(1820, 420, 40, 40), 'v0', 'V_pack');
add(R, 'R_pack', at(1740, 390, 40, 20), 'Orientation', 'left', 'R', 'R_pack_path - 2e-3');  add(D, 'Body_diode', at(1665, 385, 30, 30), 'Orientation', 'left', 'Vf', '1e-3', 'Ron', '1e-3', 'Goff', '1e-8');
add(U, 'Limit', at(1580, 400, 40, 40));  add(SW, 'Battery_switch', at(1510, 385, 40, 40), 'Orientation', 'left', 'R_closed', '1e-3', 'G_open', '1e-8', 'Threshold', '0.5');
add(AM, 'I_pack_meter', at(1420, 385, 40, 40), 'Orientation', 'left');  add(I, 'Charger', at(1560, 110, 40, 40));
% current limit of the switch: transistor drop = (V_pack - V48) - 60 A * R, never below zero
add(VM, 'V_across', at(1580, 480, 40, 40));  add([Q 'Sources/PS Constant'], 'drop_at_limit', at(1580, 560, 30, 30), 'constant', 'I_pack_lim*R_pack_path', 'constant_unit', 'V');
add([Q 'Functions/PS Subtract'], 'rest', at(1650, 520, 30, 30));  add([Q 'Nonlinear Operators/PS Saturation'], 'not_below_0', at(1710, 520, 30, 30), 'lower_limit', '0', 'lower_limit_unit', 'V', 'upper_limit', '100', 'upper_limit_unit', 'V');
% loads
add(SW, 'Output_switch', at(2000, 135, 40, 40), 'R_closed', '1e-3', 'G_open', '1e-8', 'Threshold', '0.5');
add('ee_lib/Passive/Constant Power Load', 'All_loads', at(2070, 200, 20, 40), v{:}, 'consumed_power', 'P_load', 'min_supply_voltage', '20');
w = {'ps_ac','R1','Rectified_mains','R1'; 'Rectified_mains','L1','NTC','L1'; 'NTC','R1','D_bridge','L1'; 'D_bridge','R1','C400','L1'; 'PFC_average','P','C400','L1'; ...
     'ps_pfc','R1','PFC_average','R1'; 'C400','L1','V400_meter','L1'; 'C400','L1','LLC_input','N'; 'ps_in','R1','LLC_input','R1'; ...
     'Rectified_mains','R2','C400','R1'; 'PFC_average','N','C400','R1'; 'V400_meter','R2','C400','R1'; 'LLC_input','P','C400','R1'; 'C400','R1','GND_P','L1'; 'C400','R1','Solver_P','R1'; ...
     'ps_llc','R1','LLC_output','R1'; 'LLC_output','P','C_LLC','L1'; 'C_LLC','L1','Bleed_1','L1'; 'C_LLC','L1','V_LLC_meter','L1'; 'C_LLC','L1','Ideal_diode','L1'; ...
     'Ideal_diode','R1','I_diode_meter','L1'; 'I_diode_meter','R2','C48','L1'; 'C48','L1','Bleed_2','L1'; 'C48','L1','V48_meter','L1'; 'C48','L1','Output_switch','L2'; ...
     'ps_out','R1','Output_switch','L1'; 'Output_switch','R1','All_loads','L1'; 'All_loads','R1','C48','R1'; ...
     'LLC_output','N','C48','R1'; 'C_LLC','R1','C48','R1'; 'Bleed_1','R1','C48','R1'; 'V_LLC_meter','R2','C48','R1'; 'Bleed_2','R1','C48','R1'; 'V48_meter','R2','C48','R1'; ...
     'C48','R1','GND_S','L1'; 'C48','R1','Solver_S','R1'; 'Battery_16S','R1','C48','R1'; 'Battery_16S','L1','R_pack','L1'; 'R_pack','R1','Body_diode','L1'; 'Body_diode','R1','Limit','L1'; ...
     'Limit','R2','Battery_switch','L2'; 'Battery_switch','R1','I_pack_meter','L1'; 'I_pack_meter','R2','C48','L1'; 'ps_dis','R1','Battery_switch','L1'; ...
     'ps_chg','R1','Charger','R1'; 'Charger','N','C48','L1'; 'Charger','P','Battery_16S','L1'; ...
     'V_across','L1','Battery_16S','L1'; 'V_across','R2','C48','L1'; 'V_across','R1','rest','L1'; 'drop_at_limit','R1','rest','L2'; 'rest','R1','not_below_0','L1'; 'not_below_0','R1','Limit','R1'};
for k = 1:size(w, 1), wire(s, w{k,:}); end
% measurements, each through a 1 us filter like the RC filter in front of a comparator
m = {'V400', 'V400_meter', 'V'; 'V_LLC', 'V_LLC_meter', 'V'; 'V48', 'V48_meter', 'V'; 'i_pack', 'I_pack_meter', 'A'; 'i_diode', 'I_diode_meter', 'A'; 'v_sw', 'not_below_0', 'V'};
for k = 1:6
    y = 30 + 60*k;
    add(P2S, ['m_' m{k,1}], at(2200, y, 24, 20), 'Unit', m{k,3});  wire(s, m{k,2}, 'R1', ['m_' m{k,1}], 'L1');
    add('simulink/Continuous/Transfer Fcn', ['rc_' m{k,1}], at(2250, y - 8, 60, 36), 'Numerator', '[1]', 'Denominator', '[1e-6 1]');
    set_param([s '/' m{k,1}], 'Position', at(2350, y + 3, 30, 14));
    sig(s, ['m_' m{k,1} '/1'], ['rc_' m{k,1} '/1']);  sig(s, ['rc_' m{k,1} '/1'], [m{k,1} '/1']);
end
end

% ------------------------------------------------------------------------
function mask(b)
here = fileparts(mfilename('fullpath'));
T = readtable(fullfile(here, '..', '..', '..', '00_Project_Management', 'HBPS_Parameter_Register.csv'), 'TextType', 'string');
val = @(n) T.value(T.symbol == n);
P_load = val("P_bench")/val("eta_bench") + (2*val("V_ana")*val("I_ana") + val("V_log")*val("I_log"))/val("eta_aux") + val("P_pd")/val("eta_pd");
m = Simulink.Mask.create(b);
m.Type = 'HBPS power path, Section 0';
m.Description = ['Mains, PFC, LLC, 48 V bus, 16S battery and loads with the four control tiers. PFC and LLC are average sources; ' ...
    'the battery switch with its current limit, the diodes and the capacitors are circuit parts. The values come from HBPS_Parameter_Register.csv.'];
g = {'gCase', 'What happens'; 'gLoad', 'Load and battery'; 'gParts', 'Capacitors and resistances'; 'gLev', 'Switching levels'; 'gTime', 'Times'; 'gCtl', 'Control'};
for k = 1:size(g, 1), c = m.addDialogControl('group', g{k,1});  c.Prompt = g{k,2}; end
m.addParameter('Type', 'popup', 'Name', 'scenario', 'Prompt', 'Scenario', 'TypeOptions', {'Mains lost at 1.5 s, back at 2.5 s', 'Hardware fault of 10 us at 1.5 s, reset at 3 s', 'Mains lost at 1.5 s, no battery'}, ...
    'Value', 'Mains lost at 1.5 s, back at 2.5 s', 'Evaluate', 'on', 'Container', 'gCase');
q = {'P_load', 'Load on the 48 V bus at full load [W]', compose("%.4f", P_load), 'gLoad'; 'V_pack', 'Battery voltage at rest [V]', compose("%g", val("Vpack_rest")), 'gLoad'; ...
     'R_ntc', 'Precharge resistor [ohm]', "70", 'gParts'};
r = {'gParts', {'C400', 'C_LLC', 'C48', 'R_llc_path', 'R_pack_path'}; 'gLev', {'V400_on', 'V400_off', 'V48_on', 'V48_off', 'V48_ups', 'V48_regen', 'V48_ovp', 'I_pack_lim'}; ...
     'gTime', {'t_ac_lost', 't_ac_good', 't_return', 't_pfc_ramp', 't_llc_ramp', 't_ups_act'}; 'gCtl', {'V400_nom', 'Kp_v400', 'Ki_v400', 'P_pfc_max', 'V48_nom', 'I_llc_max', 'eta_LLC', 'P_chg_max'}};
for j = 1:4
    for n = r{j,2}
        k = T.symbol == n{1};  u = T.unit(k);  t = T.meaning(k);  if u ~= "-", t = t + " [" + u + "]"; end
        q(end+1, :) = {n{1}, char(t), compose("%.12g", T.value(k)), r{j,1}}; %#ok<AGROW>
    end
end
for k = 1:size(q, 1), m.addParameter('Type', 'edit', 'Name', q{k,1}, 'Prompt', q{k,2}, 'Value', char(q{k,3}), 'Container', q{k,4}); end
m.Initialization = sprintf('%s\n', ...
  'F_gap = double(scenario ~= 2);  F_fault = double(scenario == 2);  F_batt = double(scenario ~= 3);', ...
  't_gap = 1;  if scenario == 3, t_gap = 50; end', ...
  'assert(V400_on > V400_off && V48_on > V48_off, ''Every start level must be above its stop level.'');', ...
  'assert(V48_ups < V48_nom && V48_ups > V48_off, ''The battery comparator must lie between the output stop level and the bus set-point.'');', ...
  'assert(V48_ovp > V_pack, ''The over-voltage trip must be above the battery voltage.'');', ...
  'assert(R_pack_path > 3e-3, ''The battery path must be above 3 milliohm.'');');
m.Display = 'disp(''Hybrid bench supply\n1 kW power path'')';
end

% ------------------------------------------------------------------------
function sub(S, name, xy, xo, in, out)
% One subsystem with named ports; From and Goto tags of the same names join the subsystems.
s = [S '/' name];  h = 24*max([numel(in), numel(out), 2]) + 10;
add_block('built-in/Subsystem', s, 'Position', at(xy(1) + 80, xy(2), 130, h));
for k = 1:numel(in),  blk(s, 'simulink/Sources/In1', in{k}, at(30, 40*k + 5, 30, 14)); end
for k = 1:numel(out), blk(s, 'simulink/Sinks/Out1', out{k}, at(xo, 40*k + 5, 30, 14)); end
for k = 1:numel(in)
    y = portY(s, 'Inport', k);
    blk(S, 'simulink/Signal Routing/From', [name '_i' num2str(k)], at(xy(1), y - 8, 60, 16), 'GotoTag', in{k}, 'ShowName', 'off');  sig(S, [name '_i' num2str(k) '/1'], sprintf('%s/%d', name, k));
end
for k = 1:numel(out)
    y = portY(s, 'Outport', k);  if any(strcmp(out{k}, {'g'})), blk(S, 'simulink/Sinks/Terminator', ['end_' out{k}], at(xy(1) + 230, y - 8, 16, 16), 'ShowName', 'off');  sig(S, sprintf('%s/%d', name, k), ['end_' out{k} '/1']);  continue; end
    blk(S, 'simulink/Signal Routing/Goto', [name '_o' num2str(k)], at(xy(1) + 225, y - 8, 60, 16), 'GotoTag', out{k}, 'ShowName', 'off');  sig(S, sprintf('%s/%d', name, k), [name '_o' num2str(k) '/1']);
end
end

function y = portY(b, kind, k), h = get_param(b, 'PortHandles');  q = get_param(h.(kind)(k), 'Position');  y = q(2); end

function gate(s, name, op, n, x, y, from)
a = {'Operator', op, 'AllPortsSameDT', 'off', 'OutDataTypeStr', 'Inherit: Logical (see Configuration Parameters: Optimization)'};  if n > 1, a = [a {'Inputs', num2str(n)}]; end
blk(s, 'simulink/Logic and Bit Operations/Logical Operator', name, at(x, y, 34, max(30, 14*n)), a{:});
for k = 1:n, sig(s, [from{k} '/1'], sprintf('%s/%d', name, k)); end
end

function latch(s, name, x, y, set, rst)
% Set-reset latch from a relay: +1 sets, -1 resets, 0 keeps the state.
blk(s, 'simulink/Math Operations/Add', [name '_in'], at(x, y, 20, 50), 'Inputs', '+-');
blk(s, 'simulink/Discontinuities/Relay', name, at(x + 60, y + 10, 40, 30), 'OnSwitchValue', '0.5', 'OffSwitchValue', '-0.5');
sig(s, [set '/1'], [name '_in/1']);  sig(s, [rst '/1'], [name '_in/2']);  sig(s, [name '_in/1'], [name '/1']);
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
