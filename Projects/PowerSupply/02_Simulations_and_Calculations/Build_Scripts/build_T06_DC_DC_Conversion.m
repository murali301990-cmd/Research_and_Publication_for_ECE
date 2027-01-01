function build_T06_DC_DC_Conversion()
%BUILD_T06_DC_DC_CONVERSION  Builds Models/T06_DC_DC_Conversion.slx: stand-in for topics 1 to 5, topic 6, stand-ins for the bench output and for the battery pack of topic 7.
%   Topic 6 has two converters on the 48 V bus: the bench stage [N1] to [N4] with its control [N6], and the battery converter [N5] with its control [N7].
%   Every value is a field of a struct from init_DC_DC_Conversion.m and sits in a mask. Tools: model_kit.m. Running it again overwrites the .slx.
evalin('base', 'init_DC_DC_Conversion');
M = 'T06_DC_DC_Conversion';  K = model_kit();
sub = K.sub;  msk = K.msk;  b = K.b;  port = K.port;  sig = K.sig;  net = K.net;  grey = K.colour('grey');  blue = K.colour('blue');
for l = {'simulink', 'ee_lib', 'fl_lib', 'nesl_utility'}, load_system(l{1}); end
if bdIsLoaded(M), close_system(M, 0); end
ws = warning('off', 'Simulink:Engine:MdlFileShadowing');  new_system(M);  warning(ws);
st = {'SampleTime', 'Dc.Ts'};  fast = {'SampleTime', 'Dc.Ts_log'};  ctl = {'SampleTime', 'SimCtrl.Ts_ctrl'};  gr = {'BackgroundColor', grey};
fet = {'Rds', 'Dc.R_on', 'Vth', 'Dc.V_th', 'Goff', 'Dc.G_off', 'diode_Vf', 'Dc.V_bd', 'diode_Ron', 'Dc.R_bd', 'diode_Goff', 'Dc.G_off'};
cap0 = {'vc_specify', 'on', 'vc_priority', 'High', 'Orientation', 'down'};  ind0 = {'i_L_specify', 'on', 'i_L_priority', 'High'};  lim = @(a, b_) {'LimitOutput', 'on', 'UpperSaturationLimit', a, 'LowerSaturationLimit', b_};
q_fet = {'MOSFETs', '', '', ''; 'R_on', 'On-resistance at 100 C', 'ohm', 'Dc.R_on'; 'V_th', 'The MOSFET conducts above this gate voltage', 'V', 'Dc.V_th'; 'G_off', 'Blocking MOSFET', 'S', 'Dc.G_off'; 'V_bd', 'Body diode, forward voltage', 'V', 'Dc.V_bd'; 'R_bd', 'Body diode, resistance', 'ohm', 'Dc.R_bd'};
q_st = {'Ts', 'Step of the solver and of the logic', 's', 'Dc.Ts'};  q_log = {'Ts_log', 'Step of the stored signals', 's', 'Dc.Ts_log'};  q_ctl = {'Ts_ctrl', 'Step of the controller', 's', 'SimCtrl.Ts_ctrl'};
q_lo = {'V_low', 'Lowest voltage used for a division', 'V', 'Down.V_48lo'; 'V_big', 'Upper limit, never reached', 'V', 'Down.V_bus_hi'};

%% ------------------------------------------------ upstream stand-in: topics 1 to 5, the 48 V bus
U = sub(M, 'UP_T01_T05_48V_Bus', [100 120 270 330], 'red');
port(U, 'VBUS48', 'Right', 1040, 60);  port(U, 'SGND', 'Right', 1040, 300);
b(U, 'cvs', 'V_SRC', 110, 180, 'Orientation', 'down');  b(U, 'spst', 'S_MAINS', 210, 50, 'R_closed', 'Iso.R_link', 'G_open', 'Iso.G_link');  b(U, 'ind', 'L_UP', 330, 60, 'l', 'Up.L_up', 'r', 'Iso.R_link');  b(U, 'res', 'R_UPX', 330, 130, 'R', 'Up.R_upx');  b(U, 'diode', 'D_UP', 430, 60, 'Vf', 'Iso.V_fav', 'Ron', 'Iso.R_link', 'Goff', 'Iso.G_link');
b(U, 'cap', 'C_O', 520, 180, 'c', 'Up.C_O', 'r', 'Up.ESR_O', cap0{:}, 'vc', 'Up.v_48');  b(U, 'res', 'R_PATH', 610, 60, 'R', 'Up.R_path');  b(U, 'cap', 'C_48', 710, 180, 'c', 'Iso.C_48', 'r', 'Iso.ESR_48', cap0{:}, 'vc', 'Up.v_48');  b(U, 'vsens', 'V_48', 810, 180, 'Orientation', 'down');  b(U, 'ccs', 'LOAD_48', 920, 180, 'Orientation', 'up');
b(U, 'gnd', 'SGND_ref', 920, 350);  b(U, 'solver', 'Solver', 810, 360, 'UseLocalSolver', 'on', 'LocalSolverChoice', 'NE_BACKWARD_EULER_ADVANCER', 'LocalSolverSampleTime', 'Dc.Ts');
net(U, 'V_SRC.L1', 'S_MAINS.L2');  net(U, 'S_MAINS.R1', 'L_UP.L1');  net(U, 'S_MAINS.R1', 'R_UPX.L1');  net(U, 'L_UP.R1', 'D_UP.L1');  net(U, 'R_UPX.R1', 'D_UP.L1');  net(U, 'D_UP.R1', 'C_O.L1');  net(U, 'C_O.L1', 'R_PATH.L1');  net(U, 'R_PATH.R1', 'C_48.L1');  net(U, 'C_48.L1', 'V_48.L1');  net(U, 'V_48.L1', 'LOAD_48.R2');  net(U, 'LOAD_48.R2', 'VBUS48');
net(U, 'V_SRC.R2', 'C_O.R1');  net(U, 'C_O.R1', 'C_48.R1');  net(U, 'C_48.R1', 'V_48.R2');  net(U, 'V_48.R2', 'LOAD_48.L1');  net(U, 'LOAD_48.L1', 'SGND');  net(U, 'SGND_ref.L1', 'SGND');  net(U, 'Solver.R1', 'SGND');
b(U, 'const', 'V_48nom', 230, 260, 'Value', 'Up.V_src', 'Orientation', 'left');  b(U, 's2p', 'S2PS_src', 150, 260, 'Unit', 'V', 'Orientation', 'left');  sig(U, {'V_48nom/1', 'S2PS_src/1'});  net(U, 'S2PS_src.R1', 'V_SRC.R1');
b(U, 'step', 'mains_there', 60, 420, 'Time', 'Up.t_off', 'Before', '1', 'After', '0', st{:});  b(U, 'step', 'mains_back', 60, 480, 'Time', 'Up.t_on', 'Before', '0', 'After', '1', st{:});  b(U, 'or2', 'mains', 150, 450);  b(U, 'not', 'no_trip', 150, 530);  b(U, 'and2', 'topic_5_runs', 240, 490);  b(U, 'conv', 'on_01', 310, 490);  b(U, 's2p', 'S2PS_on', 370, 490);  net(U, 'S2PS_on.R1', 'S_MAINS.L1');
b(U, 'in', 'TRIP_DC', 40, 620);  b(U, 'step', 'other_trip', 60, 680, 'Time', 'Up.t_ext', 'Before', '0', 'After', '1', st{:});  b(U, 'or2', 'any_trip', 150, 650);  b(U, 'conv', 'trip_01', 240, 650);  b(U, 'out', 'TRIP_ALL', 1040, 650);
sig(U, {'mains_there/1', 'mains/1'; 'mains_back/1', 'mains/2'; 'mains/1', 'topic_5_runs/1'; 'any_trip/1', 'no_trip/1'; 'no_trip/1', 'topic_5_runs/2'; 'topic_5_runs/1', 'on_01/1'; 'on_01/1', 'S2PS_on/1'; 'TRIP_DC/1', 'any_trip/1'; 'other_trip/1', 'any_trip/2'; 'any_trip/1', 'trip_01/1'; 'trip_01/1', 'TRIP_ALL/1'});
b(U, 'p2s', 'PS2S_v48', 760, 250, 'Unit', 'V');  net(U, 'V_48.R1', 'PS2S_v48.L1');  b(U, 'delay', 'last_v48', 520, 430, st{:}, 'InitialCondition', 'Up.v_48');  b(U, 'relay', 'above_44V', 640, 430, 'OnSwitchValue', 'Iso.V_pg', 'OffSwitchValue', 'Iso.V_pgoff');  b(U, 'out', 'PG', 1040, 430);
b(U, 'clock', 't', 440, 560);  b(U, 'lut', 'P_of_t', 520, 560, 'BreakpointsForDimension1', 'Up.t_P', 'Table', 'Up.P_oth');  b(U, 'out', 'P_oth', 1040, 590);  b(U, 'sat', 'v_low', 640, 500, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_48lo');  b(U, 'div', 'i_other', 740, 530);  b(U, 's2p', 'S2PS_i48', 830, 530, 'Unit', 'A');  net(U, 'S2PS_i48.R1', 'LOAD_48.R1');  b(U, 'const', 'supply_12V', 860, 480, 'Value', 'Up.aux', gr{:});  b(U, 'out', 'AUX_OK', 1040, 480);
sig(U, {'PS2S_v48/1', 'last_v48/1'; 'last_v48/1', 'above_44V/1'; 'above_44V/1', 'PG/1'; 't/1', 'P_of_t/1'; 'P_of_t/1', 'P_oth/1'; 'last_v48/1', 'v_low/1'; 'P_of_t/1', 'i_other/1'; 'v_low/1', 'i_other/2'; 'i_other/1', 'S2PS_i48/1'; 'supply_12V/1', 'AUX_OK/1'});
b(U, 'log', 'log_v48', 640, 380, 'VariableName', 'v_48', fast{:});  b(U, 'log', 'log_i48', 830, 590, 'VariableName', 'i_48', fast{:});  sig(U, {'last_v48/1', 'log_v48/1'; 'i_other/1', 'log_i48/1'});
msk(U, 'Stand-in for topics 1 to 5: a 48 V source behind a choke with a resistor across it. This pair dips after a load step like the LLC converter of topic 5 with its voltage loop. The ideal diode lets no current back.', [{ ...
    'Source', '', '', ''
    'V_src', 'Bus voltage', 'V', 'Up.V_src'
    'L_up_', 'Choke in place of the voltage loop', 'H', 'Up.L_up'
    'R_upx_', 'Resistor across it', 'ohm', 'Up.R_upx'
    'V_id', 'Ideal diode, forward voltage', 'V', 'Iso.V_fav'
    'R_link', 'Closed switch', 'ohm', 'Iso.R_link'
    'G_link', 'Open switch', 'S', 'Iso.G_link'
    'Capacitors and wiring', '', '', ''
    'C_O_', 'Output capacitor of topic 5', 'F', 'Up.C_O'
    'ESR_O', 'Its series resistance', 'ohm', 'Up.ESR_O'
    'R_path_', 'Ideal diode and wiring', 'ohm', 'Up.R_path'
    'C_48_', 'Capacitor on the bus', 'F', 'Iso.C_48'
    'ESR_48', 'Its series resistance', 'ohm', 'Iso.ESR_48'
    'v_480', 'Voltage at t = 0', 'V', 'Up.v_48'
    'Other loads of the bus', '', '', ''
    't_P', 'Times of the power table', 's', 'Up.t_P'
    'P_tab', 'Power at these times', 'W', 'Up.P_oth'};  q_lo; { ...
    'Signals', '', '', ''
    'V_pg', 'Power good from', 'V', 'Iso.V_pg'
    'V_pgoff', 'Power good off below', 'V', 'Iso.V_pgoff'
    'aux', '1 = 12 V and 5 V are there', '-', 'Up.aux'
    'Test', '', '', ''
    't_off', 'The mains fails', 's', 'Up.t_off'
    't_on', 'The mains is back', 's', 'Up.t_on'
    't_ext', 'Another topic trips', 's', 'Up.t_ext'
    'Steps', '', '', ''}; q_st; q_log]);

%% ------------------------------------------------ topic 6
T = sub(M, 'T06_DC_DC_Conversion', [560 90 740 470], 'red');

% ---- [N1] buck stage, phase 1: input capacitor, Q1, Q2, choke
P = sub(T, 'N1_Buck_Stage', [300 80 440 270], 'orange');
port(P, 'VBUS48', 'Left', 40, 60);  port(P, 'SGND', 'Left', 40, 380);  port(P, 'LX', 'Right', 960, 220);  port(P, 'VIN', 'Right', 960, 60);
b(P, 'isens', 'I_IN', 120, 60);  b(P, 'vsens', 'V_IN', 210, 210, 'Orientation', 'down');  b(P, 'cap', 'C_IN', 310, 150, 'c', 'Dc.C_in', 'r', 'Dc.ESR_in', cap0{:}, 'vc', 'Up.v_48');  b(P, 'isens', 'I_CIN', 310, 270, 'Orientation', 'down');
b(P, 'isens', 'I_Q1', 540, 105, 'Orientation', 'down');  b(P, 'fet', 'Q1', 540, 170, fet{:});  b(P, 'fet', 'Q2', 540, 310, fet{:});  b(P, 'vsens', 'V_SWA', 640, 300, 'Orientation', 'down');  b(P, 'ind', 'L1', 750, 220, 'l', 'Dc.L', 'r', 'Dc.R_L', ind0{:}, 'i_L', 'Dc.i_L0(1)');  b(P, 'isens', 'I_L1', 850, 220);
net(P, 'VBUS48', 'I_IN.L1');  net(P, 'I_IN.R2', 'V_IN.L1');  net(P, 'V_IN.L1', 'C_IN.L1');  net(P, 'C_IN.L1', 'I_Q1.L1');  net(P, 'I_Q1.L1', 'VIN');  net(P, 'C_IN.R1', 'I_CIN.L1');  net(P, 'I_Q1.R2', 'Q1.R1');  net(P, 'Q1.R2', 'Q2.R1');  net(P, 'Q1.R2', 'V_SWA.L1');  net(P, 'V_SWA.L1', 'L1.L1');  net(P, 'L1.R1', 'I_L1.L1');  net(P, 'I_L1.R2', 'LX');
net(P, 'SGND', 'V_IN.R2');  net(P, 'V_IN.R2', 'I_CIN.R2');  net(P, 'I_CIN.R2', 'Q2.R2');  net(P, 'Q2.R2', 'V_SWA.R2');
for q = {'1', 170; '2', 310}', b(P, 'in', ['g_' q{1}], 410, q{2});  b(P, 's2p', ['S2PS_g' q{1}], 465, q{2}, 'Unit', 'V');  sig(P, {['g_' q{1} '/1'], ['S2PS_g' q{1} '/1']});  net(P, ['S2PS_g' q{1} '.R1'], ['Q' q{1} '.L1']); end
b(P, 'p2s', 'PS2S_vin', 160, 480, 'Unit', 'V');  net(P, 'V_IN.R1', 'PS2S_vin.L1');  b(P, 'p2s', 'PS2S_iQ1', 160, 560, 'Unit', 'A');  net(P, 'I_Q1.R1', 'PS2S_iQ1.L1');  b(P, 'p2s', 'PS2S_vA', 160, 640, 'Unit', 'V');  net(P, 'V_SWA.R1', 'PS2S_vA.L1');  b(P, 'p2s', 'PS2S_iL1', 160, 720, 'Unit', 'A');  net(P, 'I_L1.R1', 'PS2S_iL1.L1');
b(P, 'p2s', 'PS2S_iin', 120, 440, 'Unit', 'A', 'Orientation', 'down');  net(P, 'I_IN.R1', 'PS2S_iin.L1');  b(P, 'p2s', 'PS2S_iCin', 360, 440, 'Unit', 'A', 'Orientation', 'down');  net(P, 'I_CIN.R1', 'PS2S_iCin.L1');
b(P, 'delay', 'last_vin', 860, 480, st{:}, 'InitialCondition', 'Up.v_48');  b(P, 'out', 'v_in', 960, 480);  b(P, 'delay', 'last_iL1', 860, 720, st{:}, 'InitialCondition', 'Dc.i_L0(1)');  b(P, 'out', 'i_L1', 960, 720);
b(P, 'product', 'from_bus', 280, 530);  b(P, 'product', 'to_choke', 280, 680);  b(P, 'sum', 'heat_now', 370, 600, 'Inputs', '+-');  b(P, 'step', 'meter_on', 370, 790, 'Time', 'Dc.t_m', 'Before', '0', 'After', '1', st{:}, gr{:});  b(P, 'product', 'counts', 460, 610);  b(P, 'dti', 'heat_sum', 550, 610, st{:}, 'BackgroundColor', blue);  b(P, 'dti', 'time_on', 550, 790, st{:}, gr{:});  b(P, 'sat', 'T_low', 630, 790, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Dc.Ts');  b(P, 'div', 'P_mean', 720, 620);
sig(P, {'PS2S_vin/1', 'last_vin/1'; 'last_vin/1', 'v_in/1'; 'PS2S_iL1/1', 'last_iL1/1'; 'last_iL1/1', 'i_L1/1'; 'PS2S_vin/1', 'from_bus/1'; 'PS2S_iQ1/1', 'from_bus/2'; 'PS2S_vA/1', 'to_choke/1'; 'PS2S_iL1/1', 'to_choke/2'; 'from_bus/1', 'heat_now/1'; 'to_choke/1', 'heat_now/2'; 'heat_now/1', 'counts/1'; 'meter_on/1', 'counts/2'; 'counts/1', 'heat_sum/1'; 'meter_on/1', 'time_on/1'; 'time_on/1', 'T_low/1'; 'heat_sum/1', 'P_mean/1'; 'T_low/1', 'P_mean/2'});
logs(P, fast, {'iin', 200, 850, 'PS2S_iin', 'i_in'; 'iCin', 440, 850, 'PS2S_iCin', 'i_Cin'; 'vSWA', 280, 620, 'PS2S_vA', 'v_SWA'; 'iL1', 960, 780, 'last_iL1', 'i_L1'; 'PA', 820, 620, 'P_mean', 'P_A'});
msk(P, '[N1] Buck stage. Q1 connects the choke to the 48 V bus, Q2 connects it to ground. Together with a choke they make every voltage below 48 V. The input capacitor delivers the pulses of Q1. A meter shows the heat in Q1 and Q2.', [{ ...
    'Input capacitor', '', '', ''
    'C_in_', 'Input capacitor', 'F', 'Dc.C_in'
    'ESR_in', 'Its series resistance', 'ohm', 'Dc.ESR_in'
    'v_480', 'Voltage at t = 0', 'V', 'Up.v_48'
    'Choke', '', '', ''
    'L', 'Choke', 'H', 'Dc.L'
    'R_L', 'Its resistance', 'ohm', 'Dc.R_L'
    'i_L0', 'Current at t = 0', 'A', 'Dc.i_L0(1)'}; q_fet; { ...
    'Heat meter and steps', '', '', ''
    't_m', 'The meter starts at', 's', 'Dc.t_m'
    'V_big', 'Upper limit, never reached', '-', 'Down.V_bus_hi'}; q_st; q_log]);

% ---- [N2] boost stage, phase 1: Q3, Q4, output capacitor
P = sub(T, 'N2_Boost_Stage', [1000 80 1140 270], 'orange');
port(P, 'LX', 'Left', 40, 220);  port(P, 'OUT2', 'Left', 40, 50);  port(P, 'SGND', 'Left', 40, 380);  port(P, 'VBB', 'Right', 960, 50);
b(P, 'isens', 'I_LX', 100, 220);  b(P, 'vsens', 'V_SWB', 130, 325, 'Orientation', 'down');  b(P, 'isens', 'I_Q4', 330, 90, 'Orientation', 'up');  b(P, 'fet', 'Q4', 330, 150, fet{:});  b(P, 'fet', 'Q3', 330, 300, fet{:});  b(P, 'cap', 'C_OUT', 500, 150, 'c', 'Dc.C_out', 'r', 'Dc.ESR_o', cap0{:}, 'vc', 'Dc.v_o0');  b(P, 'isens', 'I_COUT', 500, 270, 'Orientation', 'down');  b(P, 'vsens', 'V_OUT', 650, 210, 'Orientation', 'down');  b(P, 'isens', 'I_OUT', 790, 50);
net(P, 'OUT2', 'I_Q4.R2');  net(P, 'I_Q4.R2', 'C_OUT.L1');  net(P, 'C_OUT.L1', 'V_OUT.L1');  net(P, 'V_OUT.L1', 'I_OUT.L1');  net(P, 'I_OUT.R2', 'VBB');  net(P, 'I_Q4.L1', 'Q4.R1');  net(P, 'LX', 'I_LX.L1');  net(P, 'I_LX.R2', 'V_SWB.L1');  net(P, 'V_SWB.L1', 'Q4.R2');  net(P, 'Q4.R2', 'Q3.R1');  net(P, 'C_OUT.R1', 'I_COUT.L1');  net(P, 'SGND', 'V_SWB.R2');  net(P, 'V_SWB.R2', 'Q3.R2');  net(P, 'Q3.R2', 'I_COUT.R2');  net(P, 'I_COUT.R2', 'V_OUT.R2');
for q = {'4', 150; '3', 300}', b(P, 'in', ['g_' q{1}], 225, q{2});  b(P, 's2p', ['S2PS_g' q{1}], 275, q{2}, 'Unit', 'V');  sig(P, {['g_' q{1} '/1'], ['S2PS_g' q{1} '/1']});  net(P, ['S2PS_g' q{1} '.R1'], ['Q' q{1} '.L1']); end
b(P, 'p2s', 'PS2S_iLX', 160, 560, 'Unit', 'A');  net(P, 'I_LX.R1', 'PS2S_iLX.L1');  b(P, 'p2s', 'PS2S_vB', 160, 480, 'Unit', 'V');  net(P, 'V_SWB.R1', 'PS2S_vB.L1');  b(P, 'p2s', 'PS2S_vo', 160, 640, 'Unit', 'V');  net(P, 'V_OUT.R1', 'PS2S_vo.L1');  b(P, 'p2s', 'PS2S_iQ4', 160, 720, 'Unit', 'A');  net(P, 'I_Q4.R1', 'PS2S_iQ4.L1');  b(P, 'p2s', 'PS2S_iCo', 560, 440, 'Unit', 'A', 'Orientation', 'down');  net(P, 'I_COUT.R1', 'PS2S_iCo.L1');  b(P, 'p2s', 'PS2S_io', 790, 440, 'Unit', 'A', 'Orientation', 'down');  net(P, 'I_OUT.R1', 'PS2S_io.L1');
b(P, 'delay', 'last_vo', 860, 680, st{:}, 'InitialCondition', 'Dc.v_o0');  b(P, 'out', 'v_out', 960, 680);  b(P, 'delay', 'last_io', 860, 520, st{:});  b(P, 'out', 'i_out', 960, 520);
b(P, 'product', 'from_choke', 280, 530);  b(P, 'product', 'to_output', 280, 680);  b(P, 'sum', 'heat_now', 370, 600, 'Inputs', '+-');  b(P, 'step', 'meter_on', 370, 790, 'Time', 'Dc.t_m', 'Before', '0', 'After', '1', st{:}, gr{:});  b(P, 'product', 'counts', 460, 610);  b(P, 'dti', 'heat_sum', 550, 610, st{:}, 'BackgroundColor', blue);  b(P, 'dti', 'time_on', 550, 790, st{:}, gr{:});  b(P, 'sat', 'T_low', 630, 790, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Dc.Ts');  b(P, 'div', 'P_mean', 720, 620);
sig(P, {'PS2S_vo/1', 'last_vo/1'; 'last_vo/1', 'v_out/1'; 'PS2S_io/1', 'last_io/1'; 'last_io/1', 'i_out/1'; 'PS2S_vB/1', 'from_choke/1'; 'PS2S_iLX/1', 'from_choke/2'; 'PS2S_vo/1', 'to_output/1'; 'PS2S_iQ4/1', 'to_output/2'; 'from_choke/1', 'heat_now/1'; 'to_output/1', 'heat_now/2'; 'heat_now/1', 'counts/1'; 'meter_on/1', 'counts/2'; 'counts/1', 'heat_sum/1'; 'meter_on/1', 'time_on/1'; 'time_on/1', 'T_low/1'; 'heat_sum/1', 'P_mean/1'; 'T_low/1', 'P_mean/2'});
logs(P, fast, {'vSWB', 280, 470, 'PS2S_vB', 'v_SWB'; 'iQ4', 280, 790, 'PS2S_iQ4', 'i_Q4'; 'iCo', 660, 480, 'PS2S_iCo', 'i_Cout'; 'vo', 960, 740, 'last_vo', 'v_out'; 'io', 960, 580, 'last_io', 'i_out'; 'PB', 820, 620, 'P_mean', 'P_B'});
msk(P, '[N2] Boost stage. Q3 connects the choke to ground, so its current rises; then Q4 sends this current to the output. So the output can be higher than 48 V. The currents of both phases meet at the output capacitor.', [{ ...
    'Output capacitor', '', '', ''
    'C_out_', 'Output capacitor', 'F', 'Dc.C_out'
    'ESR_o', 'Its series resistance', 'ohm', 'Dc.ESR_o'
    'v_o0', 'Voltage at t = 0', 'V', 'Dc.v_o0'}; q_fet; { ...
    'Heat meter and steps', '', '', ''
    't_m', 'The meter starts at', 's', 'Dc.t_m'
    'V_big', 'Upper limit, never reached', '-', 'Down.V_bus_hi'}; q_st; q_log]);

% ---- [N3] the three regions: one rule for both duty cycles, two clocks, comparators. A wire with two signals carries phase 1 and phase 2
P = sub(T, 'N3_Four_Switch_Modes', [600 960 740 1130], 'green');
b(P, 'in', 'm', 40, 120);  b(P, 'const', 'one', 110, 180, 'Value', '1');  b(P, 'sum', 'from_one', 190, 130, 'Inputs', '+-');  b(P, 'abs', 'distance', 260, 130);  b(P, 'relay', 'near_48V', 340, 130, 'OnSwitchValue', 'Dc.h_off', 'OffSwitchValue', 'Dc.h_on', 'OnOutputValue', '0', 'OffOutputValue', 'Dc.d_t');  b(P, 'sum', 'rest', 430, 140, 'Inputs', '-+');
b(P, 'min', 'm_low', 340, 210);  b(P, 'min', 'm_high', 340, 280, 'Function', 'max');  b(P, 'product', 'D_A', 530, 170);  b(P, 'div', 'share_Q4', 530, 260);  b(P, 'sum', 'D_B', 620, 250, 'Inputs', '-+');
b(P, 'sum', 'one_m', 340, 360, 'Inputs', '++');  b(P, 'div', 'D_both', 430, 345);  b(P, 'const', 'classic', 620, 340, 'Value', 'double(Dc.bb == 2)', gr{:});  b(P, 'switch', 'use_A', 740, 170);  b(P, 'switch', 'use_B', 740, 300);
sig(P, {'m/1', 'from_one/1'; 'one/1', 'from_one/2'; 'from_one/1', 'distance/1'; 'distance/1', 'near_48V/1'; 'near_48V/1', 'rest/1'; 'one/1', 'rest/2'; 'm/1', 'm_low/1'; 'one/1', 'm_low/2'; 'm/1', 'm_high/1'; 'one/1', 'm_high/2'; 'rest/1', 'D_A/1'; 'm_low/1', 'D_A/2'; 'rest/1', 'share_Q4/1'; 'm_high/1', 'share_Q4/2'; 'share_Q4/1', 'D_B/1'; 'one/1', 'D_B/2'; 'm/1', 'one_m/1'; 'one/1', 'one_m/2'; 'm/1', 'D_both/1'; 'one_m/1', 'D_both/2'
    'D_both/1', 'use_A/1'; 'classic/1', 'use_A/2'; 'D_A/1', 'use_A/3'; 'D_both/1', 'use_B/1'; 'classic/1', 'use_B/2'; 'D_B/1', 'use_B/3'});
b(P, 'relay', 'boost_region', 340, 460, 'OnSwitchValue', 'Dc.m_up', 'OffSwitchValue', 'Dc.m_dn');  b(P, 'not', 'buck_region', 430, 430);  b(P, 'const', 'peak_mode', 430, 530, 'Value', 'double(Dc.ctrl == 2)', gr{:});  b(P, 'and2', 'ends_A', 530, 440);  b(P, 'and2', 'ends_B', 530, 510);
b(P, 'const', 'D_Amax', 740, 90, 'Value', 'Dc.D_amx');  b(P, 'const', 'D_Bmax', 740, 380, 'Value', 'Dc.D_bmx');  b(P, 'switch', 'window_A', 860, 130);  b(P, 'switch', 'window_B', 860, 340);  b(P, 'gain', 'both_A', 950, 130, 'Gain', '[1 Dc.k_mis]');
sig(P, {'m/1', 'boost_region/1'; 'boost_region/1', 'buck_region/1'; 'buck_region/1', 'ends_A/1'; 'peak_mode/1', 'ends_A/2'; 'boost_region/1', 'ends_B/1'; 'peak_mode/1', 'ends_B/2'; 'D_Amax/1', 'window_A/1'; 'ends_A/1', 'window_A/2'; 'use_A/1', 'window_A/3'; 'D_Bmax/1', 'window_B/1'; 'ends_B/1', 'window_B/2'; 'use_B/1', 'window_B/3'; 'window_A/1', 'both_A/1'});
b(P, 'const', 'f_times_Ts', 110, 640, 'Value', 'Dc.Ts*Dc.f_bb');  b(P, 'sum', 'add', 200, 650, 'Inputs', '++');  b(P, 'const', 'one_cycle', 200, 720, 'Value', '1');  b(P, 'mod', 'theta', 290, 660);  b(P, 'delay', 'last_theta', 290, 590, st{:}, 'Orientation', 'left', 'InitialCondition', 'Dc.th_0');  b(P, 'gt', 'new_cycle', 400, 620, 'Operator', '<');  b(P, 'demux', 'split', 400, 700, 'Outputs', '2');  b(P, 'out', 'theta_1', 490, 690);  b(P, 'log', 'theta_2', 490, 740, 'VariableName', 'theta_2', fast{:});
sig(P, {'f_times_Ts/1', 'add/2'; 'last_theta/1', 'add/1'; 'add/1', 'theta/1'; 'one_cycle/1', 'theta/2'; 'theta/1', 'last_theta/1'; 'theta/1', 'new_cycle/1'; 'last_theta/1', 'new_cycle/2'; 'theta/1', 'split/1'; 'split/1', 'theta_1/1'; 'split/2', 'theta_2/1'});
b(P, 'in', 'i_L1', 40, 800);  b(P, 'in', 'i_L2', 40, 840);  b(P, 'mux', 'i_L', 110, 820, 'Inputs', '2');  b(P, 'in', 'i_cmd', 40, 920);  b(P, 'switch', 'D_now', 640, 470);  b(P, 'sum', 'to_end', 330, 800, 'Inputs', '+-');  b(P, 'gain', 'slope', 410, 800, 'Gain', 'Dc.S_a');  b(P, 'sum', 'i_ramp', 490, 830, 'Inputs', '++');  b(P, 'gt', 'reached', 580, 850);  b(P, 'cmp', 'over_limit', 580, 930, 'relop', '>', 'const', 'Dc.I_lim');
b(P, 'and2', 'trip_A', 680, 800);  b(P, 'and2', 'trip_B', 680, 880);  b(P, 'or2', 'end_A', 770, 810);  b(P, 'or2', 'end_B', 770, 890);
for q = {'A', 800, 530; 'B', 880, 760}'
    b(P, 'not', ['running_' q{1}], 860, q{3} + 90);  b(P, 'and2', ['stays_' q{1}], 950, q{3} + 80);  b(P, 'or2', ['held_' q{1}], 1040, q{3} + 90);  b(P, 'delay', ['last_' q{1}], 1040, q{3} + 30, st{:}, 'Orientation', 'left');  b(P, 'gt', ['in_time_' q{1}], 1040, q{3} - 30, 'Operator', '<');  b(P, 'not', ['free_' q{1}], 1120, q{3} + 90);  b(P, 'and2', ['pulse_' q{1}], 1210, q{3} - 20);  b(P, 'conv', ['w_' q{1} '_01'], 1300, q{3} - 20);  b(P, 'out', ['w_' q{1}], 1400, q{3} - 20);
    sig(P, {'new_cycle/1', ['running_' q{1} '/1']; ['running_' q{1} '/1'], ['stays_' q{1} '/2']; ['last_' q{1} '/1'], ['stays_' q{1} '/1']; ['stays_' q{1} '/1'], ['held_' q{1} '/1']; ['end_' q{1} '/1'], ['held_' q{1} '/2']; ['held_' q{1} '/1'], ['last_' q{1} '/1']; ['held_' q{1} '/1'], ['free_' q{1} '/1']; 'theta/1', ['in_time_' q{1} '/1']; ['in_time_' q{1} '/1'], ['pulse_' q{1} '/1']; ['free_' q{1} '/1'], ['pulse_' q{1} '/2']; ['pulse_' q{1} '/1'], ['w_' q{1} '_01/1']; ['w_' q{1} '_01/1'], ['w_' q{1} '/1']});
end
sig(P, {'i_L1/1', 'i_L/1'; 'i_L2/1', 'i_L/2'; 'use_A/1', 'D_now/1'; 'buck_region/1', 'D_now/2'; 'use_B/1', 'D_now/3'; 'theta/1', 'to_end/1'; 'D_now/1', 'to_end/2'; 'to_end/1', 'slope/1'; 'slope/1', 'i_ramp/1'; 'i_L/1', 'i_ramp/2'; 'i_ramp/1', 'reached/1'; 'i_cmd/1', 'reached/2'; 'i_L/1', 'over_limit/1'; 'reached/1', 'trip_A/1'; 'ends_A/1', 'trip_A/2'; 'reached/1', 'trip_B/1'; 'ends_B/1', 'trip_B/2'; 'trip_A/1', 'end_A/1'; 'over_limit/1', 'end_A/2'; 'trip_B/1', 'end_B/1'; 'over_limit/1', 'end_B/2'; 'both_A/1', 'in_time_A/2'; 'window_B/1', 'in_time_B/2'});
logs(P, ctl, {'dA', 740, 30, 'use_A', 'd_A'; 'dB', 860, 420, 'use_B', 'd_B'; 'near', 430, 80, 'near_48V', 'x_near'; 'reg', 430, 590, 'boost_region', 'boost'});
logs(P, fast, {'ramp', 580, 980, 'i_ramp', 'i_ramp'; 'wA', 1400, 560, 'w_A_01', 'w_A'; 'wB', 1400, 790, 'w_B_01', 'w_B'});
msk(P, '[N3] Four switches, one rule. The wanted ratio m = V_out / V_in gives both duty cycles: below 1 leg A switches (buck), above 1 leg B switches (boost), and close to 1 both switch with a small fixed share. In current mode the comparator ends the pulse; the slope compensation crosses zero at the expected end, so it does not change the current. The wires carry two signals, one for each phase.', [{ ...
    'Three regions', '', '', ''
    'd_t', 'Share of a cycle that both legs get near 48 V', '-', 'Dc.d_t'
    'h_on', 'Both legs switch when m is closer to 1 than', '-', 'Dc.h_on'
    'h_off', 'Only one leg again when m is further than', '-', 'Dc.h_off'
    'm_up', 'Current mode: leg B is controlled from m', '-', 'Dc.m_up'
    'm_dn', 'Leg A is controlled again below m', '-', 'Dc.m_dn'
    'bb', '1 = three regions, 2 = classical buck-boost (test)', '-', 'Dc.bb'
    'Clock', '', '', ''
    'f_bb', 'Switching frequency', 'Hz', 'Dc.f_bb'
    'th_0', 'Both phases at t = 0, in cycles', '-', 'Dc.th_0'
    'k_mis', 'On-time of phase 2 against phase 1 (test)', '-', 'Dc.k_mis'
    'Comparators', '', '', ''
    'ctrl', '1 = voltage mode, 2 = peak current mode, 3 = fixed m', '-', 'Dc.ctrl'
    'S_a', 'Slope compensation over one cycle', 'A', 'Dc.S_a'
    'I_lim', 'Limit in every cycle', 'A', 'Dc.I_lim'
    'D_amx', 'Longest pulse of leg A', '-', 'Dc.D_amx'
    'D_bmx', 'Longest pulse of leg B', '-', 'Dc.D_bmx'
    'Steps', '', '', ''}; q_st; q_log; q_ctl]);

% ---- [N4] dead time for all eight MOSFETs of the bench stage, and the power path of phase 2
P = sub(T, 'N4_Sync_Multiphase', [600 400 740 640], 'orange');
port(P, 'VIN', 'Left', 560, 60);  port(P, 'SGND', 'Left', 560, 380);  port(P, 'OUT2', 'Right', 1180, 60);
b(P, 'fet', 'Q1b', 680, 130, fet{:});  b(P, 'fet', 'Q2b', 680, 290, fet{:});  b(P, 'ind', 'L2', 800, 210, 'l', 'Dc.L', 'r', 'Dc.R_L', ind0{:}, 'i_L', 'Dc.i_L0(2)');  b(P, 'isens', 'I_L2', 900, 210);  b(P, 'fet', 'Q4b', 1060, 130, fet{:});  b(P, 'fet', 'Q3b', 1060, 290, fet{:});
net(P, 'VIN', 'Q1b.R1');  net(P, 'Q1b.R2', 'Q2b.R1');  net(P, 'Q1b.R2', 'L2.L1');  net(P, 'L2.R1', 'I_L2.L1');  net(P, 'I_L2.R2', 'Q4b.R2');  net(P, 'Q4b.R2', 'Q3b.R1');  net(P, 'Q4b.R1', 'OUT2');  net(P, 'SGND', 'Q2b.R2');  net(P, 'Q2b.R2', 'Q3b.R2');
for q = {'1b', 600, 130; '2b', 600, 290; '4b', 980, 130; '3b', 980, 290}', b(P, 'from', ['from_g' q{1}], q{2} - 70, q{3}, 'GotoTag', ['g' q{1}], 'ShowName', 'off');  b(P, 's2p', ['S2PS_g' q{1}], q{2}, q{3}, 'Unit', 'V');  sig(P, {['from_g' q{1} '/1'], ['S2PS_g' q{1} '/1']});  net(P, ['S2PS_g' q{1} '.R1'], ['Q' q{1} '.L1']); end
b(P, 'p2s', 'PS2S_iL2', 900, 440, 'Unit', 'A', 'Orientation', 'down');  net(P, 'I_L2.R1', 'PS2S_iL2.L1');  b(P, 'delay', 'last_iL2', 1000, 480, st{:}, 'InitialCondition', 'Dc.i_L0(2)');  b(P, 'out', 'i_L2', 1180, 480);  sig(P, {'PS2S_iL2/1', 'last_iL2/1'; 'last_iL2/1', 'i_L2/1'});
b(P, 'in', 'w_A', 40, 560);  b(P, 'in', 'w_B', 40, 720);  b(P, 'in', 'EN', 40, 860);  b(P, 'not', 'not_A', 120, 620);  b(P, 'not', 'not_B', 120, 780);  b(P, 'const', 'use_sync', 120, 680, 'Value', 'Dc.sync', gr{:});  b(P, 'and2', 'low_A', 210, 630);  b(P, 'and2', 'high_B', 210, 770);  b(P, 'const', 'phases', 120, 920, 'Value', '[1 Dc.ph2]', gr{:});  b(P, 'and2', 'on_12', 210, 880);  b(P, 'conv', 'on_12_01', 290, 880);
b(P, 'mux', 'wanted', 340, 690, 'Inputs', '4', 'Position', [337 540 343 840]);  b(P, 'mux', 'allowed', 360, 930, 'Inputs', '4', 'Position', [357 860 363 1000]);  b(P, 'and2', 'run', 430, 700);  b(P, 'zdelay', 'dead_time', 520, 760, 'DelayLength', 'Dc.n_dead', st{:});  b(P, 'and2', 'gates', 610, 710);  b(P, 'gain', 'Gate_Driver', 700, 710, 'Gain', 'Dc.V_gate', 'OutDataTypeStr', 'double');  b(P, 'demux', 'split_g', 780, 710, 'Outputs', '8', 'Position', [777 560 783 860]);
b(P, 'conv', 'w_A_01', 210, 560);  b(P, 'conv', 'w_B_01', 210, 710);  b(P, 'conv', 'low_A_01', 280, 640);  b(P, 'conv', 'high_B_01', 280, 780);
sig(P, {'w_A/1', 'not_A/1'; 'w_B/1', 'not_B/1'; 'not_A/1', 'low_A/1'; 'use_sync/1', 'low_A/2'; 'use_sync/1', 'high_B/1'; 'not_B/1', 'high_B/2'; 'w_A/1', 'w_A_01/1'; 'w_B/1', 'w_B_01/1'; 'low_A/1', 'low_A_01/1'; 'high_B/1', 'high_B_01/1'; 'w_A_01/1', 'wanted/1'; 'low_A_01/1', 'wanted/2'; 'w_B_01/1', 'wanted/3'; 'high_B_01/1', 'wanted/4'; 'EN/1', 'on_12/1'; 'phases/1', 'on_12/2'; 'on_12/1', 'on_12_01/1'
    'on_12_01/1', 'allowed/1'; 'on_12_01/1', 'allowed/2'; 'on_12_01/1', 'allowed/3'; 'on_12_01/1', 'allowed/4'; 'wanted/1', 'run/1'; 'allowed/1', 'run/2'; 'run/1', 'gates/1'; 'run/1', 'dead_time/1'; 'dead_time/1', 'gates/2'; 'gates/1', 'Gate_Driver/1'; 'Gate_Driver/1', 'split_g/1'});
g = {'1', '1b', '2', '2b', '3', '3b', '4', '4b'};
for k = 1:8, y = getfield(get_param([P '/split_g'], 'PortHandles'), 'Outport', {k});  y = get_param(y, 'Position');  if mod(k, 2), b(P, 'out', ['g_' g{k}], 1180, y(2)); else, b(P, 'goto', ['to_g' g{k}], 880, y(2), 'GotoTag', ['g' g{k}], 'ShowName', 'off'); end, end %#ok<GFLD>
for k = 1:8, if mod(k, 2), to = ['g_' g{k} '/1']; else, to = ['to_g' g{k} '/1']; end, sig(P, {sprintf('split_g/%d', k), to}); end
logs(P, st, {'gates', 740, 920, 'Gate_Driver', 'v_gates'});  logs(P, fast, {'iL2', 1180, 530, 'last_iL2', 'i_L2'});
msk(P, '[N4] Two things in one module. Bottom: dead time. Every MOSFET switches on a little later than its partner switches off, for all eight MOSFETs in one wire. Top: the second phase. It is the same power path once more, half a cycle later, so the ripple of both chokes cancels.', [{ ...
    'Second phase', '', '', ''
    'ph2', '1 = second phase runs, 0 = one phase only (test)', '-', 'Dc.ph2'
    'L', 'Choke', 'H', 'Dc.L'
    'R_L', 'Its resistance', 'ohm', 'Dc.R_L'
    'i_L0', 'Current at t = 0', 'A', 'Dc.i_L0(2)'}; q_fet; { ...
    'Gate drive', '', '', ''
    'V_gate', 'Gate voltage', 'V', 'Dc.V_gate'
    'n_dead', 'Dead time, in solver steps', '-', 'Dc.n_dead'
    'sync', '1 = synchronous rectifier, 0 = body diodes only (test)', '-', 'Dc.sync'
    'Steps', '', '', ''}; q_st; q_log]);

% ---- [N5] battery converter: the same four switches once more, current in both directions
P = sub(T, 'N5_Bidirectional_Battery', [600 720 740 890], 'orange');
port(P, 'VBUS48', 'Left', 40, 60);  port(P, 'SGND', 'Left', 40, 380);  port(P, 'PACK', 'Right', 1180, 60);
b(P, 'cap', 'C_BB', 130, 210, 'c', 'Dc.C_in', 'r', 'Dc.ESR_in', cap0{:}, 'vc', 'Up.v_48');  b(P, 'fet', 'Q5', 340, 130, fet{:});  b(P, 'fet', 'Q6', 340, 290, fet{:});  b(P, 'vsens', 'V_SWC', 430, 300, 'Orientation', 'down');  b(P, 'ind', 'L_B', 520, 210, 'l', 'Dc.L_b', 'r', 'Dc.R_Lb', ind0{:}, 'i_L', 'Dc.i_B0');  b(P, 'isens', 'I_LB', 610, 210);
b(P, 'fet', 'Q8', 800, 130, fet{:});  b(P, 'fet', 'Q7', 800, 290, fet{:});  b(P, 'cap', 'C_PK', 920, 210, 'c', 'Dc.C_pk', 'r', 'Dc.ESR_pk', cap0{:}, 'vc', 'Dc.v_pk0');  b(P, 'vsens', 'V_PK', 1010, 210, 'Orientation', 'down');  b(P, 'isens', 'I_PK', 1100, 60);
net(P, 'VBUS48', 'C_BB.L1');  net(P, 'C_BB.L1', 'Q5.R1');  net(P, 'Q5.R2', 'Q6.R1');  net(P, 'Q5.R2', 'V_SWC.L1');  net(P, 'V_SWC.L1', 'L_B.L1');  net(P, 'L_B.R1', 'I_LB.L1');  net(P, 'I_LB.R2', 'Q8.R2');  net(P, 'Q8.R2', 'Q7.R1');  net(P, 'Q8.R1', 'C_PK.L1');  net(P, 'C_PK.L1', 'V_PK.L1');  net(P, 'V_PK.L1', 'I_PK.L1');  net(P, 'I_PK.R2', 'PACK');
net(P, 'SGND', 'C_BB.R1');  net(P, 'C_BB.R1', 'Q6.R2');  net(P, 'Q6.R2', 'V_SWC.R2');  net(P, 'V_SWC.R2', 'Q7.R2');  net(P, 'Q7.R2', 'C_PK.R1');  net(P, 'C_PK.R1', 'V_PK.R2');
for q = {'5', 265, 130; '6', 265, 290; '8', 725, 130; '7', 725, 290}', b(P, 'from', ['from_g' q{1}], q{2} - 70, q{3}, 'GotoTag', ['g' q{1}], 'ShowName', 'off');  b(P, 's2p', ['S2PS_g' q{1}], q{2}, q{3}, 'Unit', 'V');  sig(P, {['from_g' q{1} '/1'], ['S2PS_g' q{1} '/1']});  net(P, ['S2PS_g' q{1} '.R1'], ['Q' q{1} '.L1']); end
b(P, 'p2s', 'PS2S_iLb', 660, 440, 'Unit', 'A', 'Orientation', 'down');  net(P, 'I_LB.R1', 'PS2S_iLb.L1');  b(P, 'delay', 'last_iLb', 860, 480, st{:}, 'InitialCondition', 'Dc.i_B0');  b(P, 'out', 'i_Lb', 1180, 480);  b(P, 'p2s', 'PS2S_vpk', 960, 440, 'Unit', 'V', 'Orientation', 'down');  net(P, 'V_PK.R1', 'PS2S_vpk.L1');  b(P, 'delay', 'last_vpk', 1060, 560, st{:}, 'InitialCondition', 'Dc.v_pk0');  b(P, 'out', 'v_pk', 1180, 560);
b(P, 'p2s', 'PS2S_ipk', 1100, 440, 'Unit', 'A', 'Orientation', 'down');  net(P, 'I_PK.R1', 'PS2S_ipk.L1');  b(P, 'delay', 'last_ipk', 1060, 665, st{:});  b(P, 'out', 'i_pk', 1180, 665);  b(P, 'p2s', 'PS2S_vC', 480, 440, 'Unit', 'V', 'Orientation', 'down');  net(P, 'V_SWC.R1', 'PS2S_vC.L1');
sig(P, {'PS2S_iLb/1', 'last_iLb/1'; 'last_iLb/1', 'i_Lb/1'; 'PS2S_vpk/1', 'last_vpk/1'; 'last_vpk/1', 'v_pk/1'; 'PS2S_ipk/1', 'last_ipk/1'; 'last_ipk/1', 'i_pk/1'});
b(P, 'in', 'm_b', 40, 680);  b(P, 'const', 'one', 110, 740, 'Value', '1');  b(P, 'sum', 'from_one', 190, 690, 'Inputs', '+-');  b(P, 'abs', 'distance', 260, 690);  b(P, 'relay', 'near_48V', 340, 690, 'OnSwitchValue', 'Dc.h_off', 'OffSwitchValue', 'Dc.h_on', 'OnOutputValue', '0', 'OffOutputValue', 'Dc.d_t');  b(P, 'sum', 'rest', 430, 700, 'Inputs', '-+');
b(P, 'min', 'm_low', 340, 770);  b(P, 'min', 'm_high', 340, 840, 'Function', 'max');  b(P, 'product', 'D_A', 530, 730);  b(P, 'div', 'share_Q8', 530, 820);  b(P, 'out', 'q_B', 1180, 840);
b(P, 'in', 'theta_1', 40, 940);  b(P, 'gain', 'twice', 110, 940, 'Gain', '2');  b(P, 'const', 'one_half', 110, 1000, 'Value', '1');  b(P, 'sum', 'minus_one', 200, 950, 'Inputs', '+-');  b(P, 'abs', 'triangle', 280, 950);  b(P, 'gt', 'Q5_on', 640, 740, 'Operator', '<');  b(P, 'gt', 'Q8_on', 640, 900, 'Operator', '<');  b(P, 'not', 'Q6_on', 710, 790);  b(P, 'not', 'Q7_on', 710, 860);
b(P, 'mux', 'wanted', 790, 820, 'Inputs', '4', 'Position', [787 720 793 920]);  b(P, 'in', 'EN_B', 40, 1060);  b(P, 'and2', 'run', 860, 830);  b(P, 'zdelay', 'dead_time', 940, 880, 'DelayLength', 'Dc.n_dead', st{:});  b(P, 'and2', 'gates', 1020, 830);  b(P, 'gain', 'Gate_Driver', 860, 980, 'Gain', 'Dc.V_gate', 'OutDataTypeStr', 'double');  b(P, 'demux', 'split_g', 940, 980, 'Outputs', '4', 'Position', [937 930 943 1030]);
for k = 1:4, b(P, 'goto', sprintf('to_g%d', k + 4), 1030, 940 + 28*(k - 1), 'GotoTag', sprintf('g%d', k + 4), 'ShowName', 'off'); end
sig(P, {'m_b/1', 'from_one/1'; 'one/1', 'from_one/2'; 'from_one/1', 'distance/1'; 'distance/1', 'near_48V/1'; 'near_48V/1', 'rest/1'; 'one/1', 'rest/2'; 'm_b/1', 'm_low/1'; 'one/1', 'm_low/2'; 'm_b/1', 'm_high/1'; 'one/1', 'm_high/2'; 'rest/1', 'D_A/1'; 'm_low/1', 'D_A/2'; 'rest/1', 'share_Q8/1'; 'm_high/1', 'share_Q8/2'; 'share_Q8/1', 'q_B/1'
    'theta_1/1', 'twice/1'; 'twice/1', 'minus_one/1'; 'one_half/1', 'minus_one/2'; 'minus_one/1', 'triangle/1'; 'triangle/1', 'Q5_on/1'; 'D_A/1', 'Q5_on/2'; 'triangle/1', 'Q8_on/1'; 'share_Q8/1', 'Q8_on/2'; 'Q5_on/1', 'Q6_on/1'; 'Q8_on/1', 'Q7_on/1'; 'Q5_on/1', 'wanted/1'; 'Q6_on/1', 'wanted/2'; 'Q7_on/1', 'wanted/3'; 'Q8_on/1', 'wanted/4'
    'wanted/1', 'run/1'; 'EN_B/1', 'run/2'; 'run/1', 'gates/1'; 'run/1', 'dead_time/1'; 'dead_time/1', 'gates/2'; 'gates/1', 'Gate_Driver/1'; 'Gate_Driver/1', 'split_g/1'; 'split_g/1', 'to_g5/1'; 'split_g/2', 'to_g6/1'; 'split_g/3', 'to_g7/1'; 'split_g/4', 'to_g8/1'});
logs(P, fast, {'vSWC', 560, 500, 'PS2S_vC', 'v_SWC'; 'iLb', 1060, 490, 'last_iLb', 'i_Lb'; 'vpk', 1180, 612, 'last_vpk', 'v_pk'; 'ipk', 1180, 717, 'last_ipk', 'i_pk'; 'tri', 380, 1000, 'triangle', 'triangle'});
logs(P, ctl, {'dAb', 640, 680, 'D_A', 'd_Ab'; 'qB', 1060, 775, 'share_Q8', 'share_Q8'});
msk(P, '[N5] Battery converter. Left the 48 V bus, right the pack. The four switches follow the same rule as in [N3]. Nothing in the circuit knows a direction: if the average voltage in front of the choke is higher than behind it, the pack is charged, if it is lower, the pack feeds the bus.', [{ ...
    'Capacitors', '', '', ''
    'C_in_', 'Capacitor at the bus side', 'F', 'Dc.C_in'
    'ESR_in', 'Its series resistance', 'ohm', 'Dc.ESR_in'
    'v_480', 'Bus voltage at t = 0', 'V', 'Up.v_48'
    'C_pk_', 'Capacitor at the pack side', 'F', 'Dc.C_pk'
    'ESR_pk', 'Its series resistance', 'ohm', 'Dc.ESR_pk'
    'v_pk0', 'Pack voltage at t = 0', 'V', 'Dc.v_pk0'
    'Choke', '', '', ''
    'L_b_', 'Choke', 'H', 'Dc.L_b'
    'R_Lb', 'Its resistance', 'ohm', 'Dc.R_Lb'
    'i_B0', 'Current at t = 0', 'A', 'Dc.i_B0'}; q_fet; { ...
    'Three regions and gate drive', '', '', ''
    'd_t', 'Share of a cycle that both legs get near 48 V', '-', 'Dc.d_t'
    'h_on', 'Both legs switch when m is closer to 1 than', '-', 'Dc.h_on'
    'h_off', 'Only one leg again when m is further than', '-', 'Dc.h_off'
    'V_gate', 'Gate voltage', 'V', 'Dc.V_gate'
    'n_dead', 'Dead time, in solver steps', '-', 'Dc.n_dead'
    'Steps', '', '', ''}; q_st; q_log; q_ctl]);

% ---- [N6] control of the bench stage: measuring, soft start, voltage mode and current mode, trips
P = sub(T, 'N6_Voltage_Current_Mode', [220 960 360 1180], 'green');
b(P, 'in', 'v_out', 40, 100);  b(P, 'dfilt', 'filter_5us', 140, 100, 'Numerator', 'Dc.a_o', 'Denominator', '[1 Dc.a_o-1]', 'InitialStates', 'Dc.v_o0/Dc.a_o', st{:});  b(P, 'gain', 'divider', 240, 100, 'Gain', 'Dc.k_ohp');  b(P, 'zoh', 'sample', 320, 100, ctl{:});  b(P, 'quant', 'adc_16bit', 390, 100, 'QuantizationInterval', 'Dc.LSB');  b(P, 'sine', 'test_sine', 390, 40, 'Amplitude', 'Dc.a_tst', 'Frequency', '2*pi*Dc.f_tst', ctl{:}, gr{:});  b(P, 'sum', 'with_test', 480, 90, 'Inputs', '++');
b(P, 'in', 'v_in', 40, 860);  b(P, 'dfilt', 'filter_in', 140, 860, 'Numerator', 'Dc.a_o', 'Denominator', '[1 Dc.a_o-1]', 'InitialStates', 'Up.v_48/Dc.a_o', st{:});  b(P, 'zoh', 'sample_in', 240, 860, ctl{:});  b(P, 'sat', 'v_low', 320, 860, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_48lo');
b(P, 'const', 'slope', 110, 230, 'Value', 'Dc.S_ref', ctl{:});  b(P, 'dti', 'ramp', 220, 240, ctl{:}, 'gainval', '1', 'ExternalReset', 'level', lim('Dc.V_omax', '0'), 'InitialCondition', 'Dc.r_0');  b(P, 'clock', 't', 40, 340);  b(P, 'zoh', 't_ctl', 110, 340, ctl{:});  b(P, 'lut', 'set_point', 220, 340, 'BreakpointsForDimension1', 'Dc.t_set', 'Table', 'Dc.V_set');  b(P, 'min', 'V_ref', 320, 280);  b(P, 'sum', 'error', 580, 180, 'Inputs', '-+');
b(P, 'gain', 'K_p', 700, 60, 'Gain', 'Dc.K_p');  b(P, 'dti', 'K_i', 700, 130, ctl{:}, 'gainval', 'Dc.K_i', 'ExternalReset', 'level', lim('Dc.I_lim', '0'), 'InitialCondition', 'Dc.x_0');  b(P, 'sum', 'PI', 790, 90, 'Inputs', '++');  b(P, 'sat', 'I_range', 860, 90, 'UpperLimit', 'Dc.I_lim', 'LowerLimit', '0');  b(P, 'delay', 'next_i', 940, 90, ctl{:}, 'InitialCondition', 'Dc.x_0');  b(P, 'out', 'i_cmd', 1180, 90);
b(P, 'gain', 'K_pv', 700, 220, 'Gain', 'Dc.K_pv');  b(P, 'dti', 'K_iv', 700, 290, ctl{:}, 'gainval', 'Dc.K_iv', 'ExternalReset', 'level', lim('Dc.V_omax', '-Dc.V_omax'), 'InitialCondition', 'Dc.x_0v');  b(P, 'dfilt', 'K_dv', 700, 370, 'Numerator', 'Dc.b_d*[1 -1]', 'Denominator', '[1 -Dc.a_d]', 'InitialStates', '0', ctl{:});  b(P, 'sum', 'PID', 800, 290, 'Inputs', '++++', 'Position', [787 250 813 330]);  b(P, 'div', 'm_volt', 880, 300);
b(P, 'div', 'm_ratio', 580, 420);  b(P, 'const', 'm_start', 480, 520, 'Value', 'Dc.m_0', gr{:});  b(P, 'step', 'm_step', 480, 570, 'Time', 'Dc.t_s', 'Before', '0', 'After', 'Dc.m_s', ctl{:}, gr{:});  b(P, 'sine', 'm_sine', 480, 620, 'Amplitude', 'Dc.a_m', 'Frequency', '2*pi*Dc.f_m', ctl{:}, gr{:});  b(P, 'sum', 'm_fixed', 580, 570, 'Inputs', '+++', 'Position', [567 540 593 600]);
b(P, 'const', 'current_mode', 700, 470, 'Value', 'double(Dc.ctrl == 2)', gr{:});  b(P, 'const', 'voltage_mode', 860, 400, 'Value', 'double(Dc.ctrl == 1)', gr{:});  b(P, 'switch', 'current_or_fixed', 800, 470);  b(P, 'switch', 'which', 960, 400);  b(P, 'sat', 'm_range', 1030, 400, 'UpperLimit', 'Dc.m_max', 'LowerLimit', '0');  b(P, 'delay', 'next_m', 1100, 400, ctl{:}, 'InitialCondition', 'Dc.m_0');  b(P, 'out', 'm', 1180, 400);
sig(P, {'v_out/1', 'filter_5us/1'; 'filter_5us/1', 'divider/1'; 'divider/1', 'sample/1'; 'sample/1', 'adc_16bit/1'; 'adc_16bit/1', 'with_test/2'; 'test_sine/1', 'with_test/1'; 'with_test/1', 'error/1'; 'slope/1', 'ramp/1'; 'ramp/1', 'V_ref/1'; 't/1', 't_ctl/1'; 't_ctl/1', 'set_point/1'; 'set_point/1', 'V_ref/2'; 'V_ref/1', 'error/2'; 'v_in/1', 'filter_in/1'; 'filter_in/1', 'sample_in/1'; 'sample_in/1', 'v_low/1'
    'error/1', 'K_p/1'; 'error/1', 'K_i/1'; 'K_p/1', 'PI/1'; 'K_i/1', 'PI/2'; 'PI/1', 'I_range/1'; 'I_range/1', 'next_i/1'; 'next_i/1', 'i_cmd/1'; 'error/1', 'K_pv/1'; 'error/1', 'K_iv/1'; 'error/1', 'K_dv/1'; 'V_ref/1', 'PID/1'; 'K_pv/1', 'PID/2'; 'K_iv/1', 'PID/3'; 'K_dv/1', 'PID/4'; 'PID/1', 'm_volt/1'; 'v_low/1', 'm_volt/2'
    'with_test/1', 'm_ratio/1'; 'v_low/1', 'm_ratio/2'; 'm_start/1', 'm_fixed/1'; 'm_step/1', 'm_fixed/2'; 'm_sine/1', 'm_fixed/3'; 'm_ratio/1', 'current_or_fixed/1'; 'current_mode/1', 'current_or_fixed/2'; 'm_fixed/1', 'current_or_fixed/3'; 'm_volt/1', 'which/1'; 'voltage_mode/1', 'which/2'; 'current_or_fixed/1', 'which/3'; 'which/1', 'm_range/1'; 'm_range/1', 'next_m/1'; 'next_m/1', 'm/1'});
for q = {'i_L1', 700; 'i_L2', 740; 'FAULT_B', 780; 'AUX_OK', 960; 'PG', 1010; 'TRIP_ALL', 1060}', b(P, 'in', q{1}, 40, q{2}); end
b(P, 'cmp', 'over_1', 700, 690, 'relop', '>', 'const', 'Dc.I_trip');  b(P, 'cmp', 'over_2', 700, 740, 'relop', '>', 'const', 'Dc.I_trip');  b(P, 'cmp', 'over_63V', 700, 640, 'relop', '>', 'const', 'Dc.V_bbov');  b(P, 'or4', 'fault', 800, 720);  b(P, 'zdelay', 'trip_delay', 880, 720, 'DelayLength', 'Dc.n_trip', st{:});  b(P, 'or2', 'latch', 960, 730);  b(P, 'delay', 'keep', 960, 790, st{:}, 'Orientation', 'left');  b(P, 'conv', 'TRIP_01', 1040, 730);  b(P, 'out', 'TRIP_DC', 1180, 730);
b(P, 'not', 'no_latch', 800, 850);  b(P, 'not', 'no_trip', 140, 1060);  b(P, 'and3', 'both_may', 880, 940);  b(P, 'conv', 'RUN_01', 960, 940);  b(P, 'out', 'RUN', 1180, 940);  b(P, 'const', 'switched_on', 800, 1060, 'Value', 'Dc.en_bb', gr{:});  b(P, 'and3', 'bench_may', 960, 1040);  b(P, 'conv', 'EN_01', 1040, 1040);  b(P, 'out', 'EN', 1180, 1040);  b(P, 'zoh', 'run_ctl', 140, 420, ctl{:}, 'Orientation', 'up');  b(P, 'not', 'stopped', 140, 290);
b(P, 'gain', 'limit_95', 320, 1130, 'Gain', 'Dc.k_pg');  b(P, 'gt', 'near_set', 420, 1120, 'Operator', '>=');  b(P, 'and2', 'good', 960, 1120);  b(P, 'conv', 'OK_01', 1040, 1120);  b(P, 'out', 'OUT_OK', 1180, 1120);
sig(P, {'v_out/1', 'over_63V/1'; 'i_L1/1', 'over_1/1'; 'i_L2/1', 'over_2/1'; 'over_63V/1', 'fault/1'; 'over_1/1', 'fault/2'; 'over_2/1', 'fault/3'; 'FAULT_B/1', 'fault/4'; 'fault/1', 'trip_delay/1'; 'trip_delay/1', 'latch/1'; 'keep/1', 'latch/2'; 'latch/1', 'keep/1'; 'latch/1', 'TRIP_01/1'; 'TRIP_01/1', 'TRIP_DC/1'; 'latch/1', 'no_latch/1'; 'TRIP_ALL/1', 'no_trip/1'; 'no_latch/1', 'both_may/1'; 'AUX_OK/1', 'both_may/2'; 'no_trip/1', 'both_may/3'
    'both_may/1', 'RUN_01/1'; 'RUN_01/1', 'RUN/1'; 'both_may/1', 'bench_may/1'; 'PG/1', 'bench_may/2'; 'switched_on/1', 'bench_may/3'; 'bench_may/1', 'EN_01/1'; 'EN_01/1', 'EN/1'; 'EN_01/1', 'run_ctl/1'; 'run_ctl/1', 'stopped/1'; 'stopped/1', 'ramp/2'; 'stopped/1', 'K_i/2'; 'stopped/1', 'K_iv/2'; 'set_point/1', 'limit_95/1'; 'adc_16bit/1', 'near_set/1'; 'limit_95/1', 'near_set/2'; 'near_set/1', 'good/1'; 'bench_may/1', 'good/2'; 'good/1', 'OK_01/1'; 'OK_01/1', 'OUT_OK/1'});
logs(P, ctl, {'vm', 480, 20, 'adc_16bit', 'v_om'; 'vt', 580, 120, 'with_test', 'v_test'; 'ref', 400, 250, 'V_ref', 'V_ref'; 'icmd', 1040, 40, 'next_i', 'i_cmd'; 'm', 1180, 450, 'next_m', 'm'});
msk(P, '[N6] Control of the bench stage. It measures the output once in two cycles. Voltage mode: a PID controller sets the ratio m. Current mode: a PI controller sets the peak current of both chokes, and the comparators in [N3] do the rest. Below: trips, latch and release.', [{ ...
    'Measuring', '', '', ''
    'a_o', 'Filter of 5 us: share in one step', '-', 'Dc.a_o'
    'k_ohp', 'Output divider, 1 = in order (test)', '-', 'Dc.k_ohp'
    'LSB', '16-bit converter, one step', 'V', 'Dc.LSB'
    'Set point', '', '', ''
    't_set', 'Times of the set-point table', 's', 'Dc.t_set'
    'V_set', 'Output voltage at these times', 'V', 'Dc.V_set'
    'V_omax', 'Largest output voltage', 'V', 'Dc.V_omax'
    'S_ref', 'Slope of the soft start', 'V/s', 'Dc.S_ref'
    'k_pg', 'Output counts as good above this share', '-', 'Dc.k_pg'
    'ctrl', '1 = voltage mode, 2 = peak current mode, 3 = fixed m', '-', 'Dc.ctrl'
    'Current mode', '', '', ''
    'K_p_', 'Proportional gain', 'A/V', 'Dc.K_p'
    'K_i_', 'Integral gain', 'A/(V*s)', 'Dc.K_i'
    'I_lim', 'Largest command for the peak of a choke', 'A', 'Dc.I_lim'
    'Voltage mode', '', '', ''
    'K_pv_', 'Proportional gain', 'V/V', 'Dc.K_pv'
    'K_iv_', 'Integral gain', 'V/(V*s)', 'Dc.K_iv'
    'b_d', 'D part, weight', '-', 'Dc.b_d'
    'a_d', 'D part, memory', '-', 'Dc.a_d'
    'm_max', 'Largest ratio m', '-', 'Dc.m_max'}; q_lo; { ...
    'Trips and release', '', '', ''
    'I_trip', 'Trip of the choke current', 'A', 'Dc.I_trip'
    'V_bbov', 'Trip of the output voltage', 'V', 'Dc.V_bbov'
    'n_trip', 'Trip delay, in solver steps', '-', 'Dc.n_trip'
    'en_bb', '1 = bench output switched on', '-', 'Dc.en_bb'
    'Values at t = 0', '', '', ''
    'v_o0', 'Output voltage', 'V', 'Dc.v_o0'
    'v_480', 'Bus voltage', 'V', 'Up.v_48'
    'r_0', 'Soft-start ramp', 'V', 'Dc.r_0'
    'x_0', 'Integrator, current mode', 'A', 'Dc.x_0'
    'x_0v', 'Integrator, voltage mode', 'V', 'Dc.x_0v'
    'm_0', 'Ratio m, also the fixed value of control 3', '-', 'Dc.m_0'
    'Test signals', '', '', ''
    'a_tst', 'Sine on the measured voltage, amplitude', 'V', 'Dc.a_tst'
    'f_tst', 'Its frequency', 'Hz', 'Dc.f_tst'
    'a_m', 'Sine on the fixed ratio, amplitude', '-', 'Dc.a_m'
    'f_m', 'Its frequency', 'Hz', 'Dc.f_m'
    'm_s', 'Step of the fixed ratio', '-', 'Dc.m_s'
    't_s', 'Moment of the step', 's', 'Dc.t_s'
    'Steps', '', '', ''}; q_st; q_ctl]);

% ---- [N7] charging control: four wishes, the smallest one wins; then the current controller
P = sub(T, 'N7_CC_CV_Charging', [980 960 1120 1300], 'green');
in_ = {'v_pk', 100; 'v_in', 260; 'i_pk', 620; 'P_oth', 420; 'v_out', 470; 'i_out', 510; 'i_Lb', 760; 'q_B', 820; 'BAT_OK', 960; 'RUN', 1000}';
for q = in_, b(P, 'in', q{1}, 40, q{2}); end
for q = {'v_pk', 100; 'v_in', 260; 'i_pk', 620; 'i_Lb', 760}', b(P, 'zoh', ['s_' q{1}], 110, q{2}, ctl{:}); end
b(P, 'const', 'V_full', 110, 50, 'Value', 'Dc.V_cv');  b(P, 'sum', 'room_cv', 200, 70, 'Inputs', '+-');  b(P, 'const', 'V_hold', 110, 320, 'Value', 'Dc.V_ups');  b(P, 'sum', 'room_bus', 200, 280, 'Inputs', '+-');
for q = {'cv', 70, 'Dc.K_pu', 'Dc.K_iu', 'Dc.x_cv0'; 'bus', 280, 'Dc.K_pb', 'Dc.K_ib', 'Dc.x_b0'}', y = q{2};
    b(P, 'gain', ['P_' q{1}], 300, y - 30, 'Gain', q{3});  b(P, 'gain', ['I_' q{1}], 300, y + 30, 'Gain', q{4});  b(P, 'sum', ['push_' q{1}], 390, y + 50, 'Inputs', '++');  b(P, 'dti', ['x_' q{1}], 470, y + 60, ctl{:}, 'gainval', '1', 'ExternalReset', 'level', lim('Dc.u_far', '-Dc.u_far'), 'InitialCondition', q{5});  b(P, 'sum', ['u_' q{1}], 560, y, 'Inputs', '++');  b(P, 'sum', ['behind_' q{1}], 560, y + 120, 'Inputs', '+-', 'Orientation', 'left');  b(P, 'gain', ['follow_' q{1}], 470, y + 120, 'Gain', 'Dc.K_t*Dc.aw', 'Orientation', 'left');
    sig(P, {['room_' q{1} '/1'], ['P_' q{1} '/1']; ['room_' q{1} '/1'], ['I_' q{1} '/1']; ['I_' q{1} '/1'], ['push_' q{1} '/1']; ['follow_' q{1} '/1'], ['push_' q{1} '/2']; ['push_' q{1} '/1'], ['x_' q{1} '/1']; ['P_' q{1} '/1'], ['u_' q{1} '/1']; ['x_' q{1} '/1'], ['u_' q{1} '/2']; ['u_' q{1} '/1'], ['behind_' q{1} '/2']; ['behind_' q{1} '/1'], ['follow_' q{1} '/1']});
end
b(P, 'product', 'P_bench', 110, 490);  b(P, 'zoh', 's_bench', 180, 490, ctl{:});  b(P, 'gain', 'with_loss', 260, 490, 'Gain', '1/Dc.eta_be');  b(P, 'zoh', 's_oth', 180, 430, ctl{:});  b(P, 'const', 'P_total', 260, 430, 'Value', 'DCDC.Pout');  b(P, 'sum', 'P_free', 350, 470, 'Inputs', '+--', 'Position', [337 440 363 500]);  b(P, 'sat', 'P_allowed', 430, 470, 'UpperLimit', 'Dc.P_chg', 'LowerLimit', '0');  b(P, 'sat', 'v_low', 430, 530, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_48lo');  b(P, 'div', 'i_power', 520, 500);
b(P, 'const', 'I_cc', 430, 590, 'Value', 'Dc.I_bcc');  b(P, 'product', 'i_cc', 520, 590);  b(P, 'min', 'smallest', 700, 320, 'Inputs', '4', 'Position', [685 270 715 370]);  b(P, 'cmp', 'has_charge', 520, 680, 'relop', '>', 'const', 'Dc.V_pklo');  b(P, 'gain', 'may_give', 620, 680, 'Gain', '-Dc.I_blim', 'OutDataTypeStr', 'double');  b(P, 'min', 'i_ref', 800, 340, 'Function', 'max');
sig(P, {'v_pk/1', 's_v_pk/1'; 'v_in/1', 's_v_in/1'; 'i_pk/1', 's_i_pk/1'; 'i_Lb/1', 's_i_Lb/1'; 'V_full/1', 'room_cv/1'; 's_v_pk/1', 'room_cv/2'; 's_v_in/1', 'room_bus/1'; 'V_hold/1', 'room_bus/2'; 'v_out/1', 'P_bench/1'; 'i_out/1', 'P_bench/2'; 'P_bench/1', 's_bench/1'; 's_bench/1', 'with_loss/1'; 'P_oth/1', 's_oth/1'; 'P_total/1', 'P_free/1'; 's_oth/1', 'P_free/2'; 'with_loss/1', 'P_free/3'; 'P_free/1', 'P_allowed/1'; 'P_allowed/1', 'i_power/1'; 's_v_pk/1', 'v_low/1'; 'v_low/1', 'i_power/2'
    'u_cv/1', 'smallest/1'; 'u_bus/1', 'smallest/2'; 'i_power/1', 'smallest/3'; 'i_cc/1', 'smallest/4'; 'smallest/1', 'i_ref/1'; 's_v_pk/1', 'has_charge/1'; 'has_charge/1', 'may_give/1'; 'may_give/1', 'i_ref/2'; 'i_ref/1', 'behind_cv/1'; 'i_ref/1', 'behind_bus/1'; 'I_cc/1', 'i_cc/1'});
b(P, 'delay', 'last_q', 110, 820, ctl{:}, 'InitialCondition', '1');  b(P, 'div', 'to_choke', 880, 360);  b(P, 'sat', 'i_limit', 950, 360, 'UpperLimit', 'Dc.I_blim', 'LowerLimit', '-Dc.I_blim');  b(P, 'sum', 'e_i', 1030, 370, 'Inputs', '+-');  b(P, 'gain', 'K_pc', 1120, 330, 'Gain', 'Dc.K_pc');  b(P, 'dti', 'K_ic', 1120, 410, ctl{:}, 'gainval', 'Dc.K_ic', 'ExternalReset', 'level', lim('Dc.u_Lm', '-Dc.u_Lm'), 'InitialCondition', '0');  b(P, 'sum', 'v_ahead', 1220, 360, 'Inputs', '+++', 'Position', [1207 330 1233 390]);  b(P, 'sat', 'bus_low', 1030, 260, 'UpperLimit', 'Down.V_bus_hi', 'LowerLimit', 'Down.V_48lo');  b(P, 'div', 'ratio', 1300, 350);  b(P, 'sat', 'm_range', 1370, 350, 'UpperLimit', 'Dc.m_max', 'LowerLimit', '0');  b(P, 'delay', 'next_m', 1440, 350, ctl{:}, 'InitialCondition', 'Dc.m_b0');  b(P, 'out', 'm_b', 1530, 350);
sig(P, {'q_B/1', 'last_q/1'; 'i_ref/1', 'to_choke/1'; 'last_q/1', 'to_choke/2'; 'to_choke/1', 'i_limit/1'; 'i_limit/1', 'e_i/1'; 's_i_Lb/1', 'e_i/2'; 'e_i/1', 'K_pc/1'; 'e_i/1', 'K_ic/1'; 's_v_pk/1', 'v_ahead/1'; 'K_pc/1', 'v_ahead/2'; 'K_ic/1', 'v_ahead/3'; 'v_ahead/1', 'ratio/1'; 's_v_in/1', 'bus_low/1'; 'bus_low/1', 'ratio/2'; 'ratio/1', 'm_range/1'; 'm_range/1', 'next_m/1'; 'next_m/1', 'm_b/1'});
b(P, 'gt', 'cv_now', 880, 460, 'Operator', '<=');  b(P, 'gt', 'bus_now', 880, 210, 'Operator', '<=');  b(P, 'cmp', 'small_i', 880, 560, 'relop', '<', 'const', 'Dc.I_end');  b(P, 'and2', 'nearly', 960, 500);  b(P, 'not', 'not_yet', 1030, 540);  b(P, 'const', 'one', 1030, 480, 'Value', '1', ctl{:});  b(P, 'dti', 'timer', 1110, 500, ctl{:}, 'gainval', '1', 'ExternalReset', 'level', 'InitialCondition', '0');  b(P, 'cmp', 'long_enough', 1190, 500, 'relop', '>=', 'const', 'Dc.t_full');
b(P, 'or2', 'set_full', 1280, 510);  b(P, 'cmp', 'below_re', 1190, 620, 'relop', '<', 'const', 'Dc.V_re');  b(P, 'not', 'stay', 1280, 620);  b(P, 'and2', 'full', 1360, 540);  b(P, 'delay', 'last_full', 1360, 460, ctl{:}, 'Orientation', 'left');  b(P, 'not', 'charge', 1200, 700, 'Orientation', 'left');  b(P, 'conv', 'charge_01', 1120, 690, 'Orientation', 'left');  b(P, 'conv', 'FULL_01', 1440, 540);  b(P, 'out', 'FULL', 1530, 540);
sig(P, {'u_cv/1', 'cv_now/1'; 'i_ref/1', 'cv_now/2'; 'u_bus/1', 'bus_now/1'; 'i_ref/1', 'bus_now/2'; 's_i_pk/1', 'small_i/1'; 'cv_now/1', 'nearly/1'; 'small_i/1', 'nearly/2'; 'nearly/1', 'not_yet/1'; 'one/1', 'timer/1'; 'not_yet/1', 'timer/2'; 'timer/1', 'long_enough/1'; 'long_enough/1', 'set_full/1'; 'last_full/1', 'set_full/2'; 's_v_pk/1', 'below_re/1'; 'below_re/1', 'stay/1'; 'set_full/1', 'full/1'; 'stay/1', 'full/2'; 'full/1', 'last_full/1'; 'full/1', 'FULL_01/1'; 'FULL_01/1', 'FULL/1'});
b(P, 'delay', 'was_full', 1280, 700, ctl{:}, 'Orientation', 'left');  sig(P, {'full/1', 'was_full/1'; 'was_full/1', 'charge/1'; 'charge/1', 'charge_01/1'; 'charge_01/1', 'i_cc/2'});
b(P, 'const', 'switched_on', 110, 1050, 'Value', 'Dc.en_bat', gr{:});  b(P, 'and3', 'release', 200, 1000);  b(P, 'conv', 'EN_01', 290, 1000);  b(P, 'out', 'EN_B', 1530, 1000);  b(P, 'zoh', 'run_ctl', 290, 920, ctl{:});  b(P, 'not', 'stopped', 380, 920);
b(P, 'abs', 'size_i', 620, 800);  b(P, 'cmp', 'over_24A', 700, 800, 'relop', '>', 'const', 'Dc.I_btr');  b(P, 'cmp', 'over_60V', 700, 860, 'relop', '>', 'const', 'Dc.V_pkov');  b(P, 'or2', 'fault', 800, 880);  b(P, 'conv', 'FAULT_01', 880, 880);  b(P, 'out', 'FAULT_B', 1530, 830);
sig(P, {'BAT_OK/1', 'release/1'; 'RUN/1', 'release/2'; 'switched_on/1', 'release/3'; 'release/1', 'EN_01/1'; 'EN_01/1', 'EN_B/1'; 'EN_01/1', 'run_ctl/1'; 'run_ctl/1', 'stopped/1'; 'stopped/1', 'x_cv/2'; 'stopped/1', 'x_bus/2'; 'stopped/1', 'K_ic/2'; 'i_Lb/1', 'size_i/1'; 'size_i/1', 'over_24A/1'; 'v_pk/1', 'over_60V/1'; 'over_24A/1', 'fault/1'; 'over_60V/1', 'fault/2'; 'fault/1', 'FAULT_01/1'; 'FAULT_01/1', 'FAULT_B/1'});
logs(P, ctl, {'iref', 880, 300, 'i_ref', 'i_ref'; 'ucv', 640, 30, 'u_cv', 'u_cv'; 'ubus', 640, 240, 'u_bus', 'u_bus'; 'ipow', 620, 530, 'i_power', 'i_power'; 'mb', 1530, 300, 'next_m', 'm_b'; 'cvn', 960, 440, 'cv_now', 'cv_now'; 'busn', 960, 190, 'bus_now', 'bus_now'});
msk(P, '[N7] Charging control. Four parts each ask for a current: the charging current, the charging voltage, the free power and the bus voltage. The smallest one wins. If the bus falls below its limit, this number becomes negative and the pack feeds the bus. The current controller then sets the ratio m of [N5].', [{ ...
    'Constant current and power', '', '', ''
    'I_bcc', 'Charging current', 'A', 'Dc.I_bcc'
    'P_chg', 'Charger limit', 'W', 'Dc.P_chg'
    'P_tot', 'Power of topic 5', 'W', 'DCDC.Pout'
    'eta_be', 'Bench stage in the power budget', '-', 'Dc.eta_be'
    'Constant voltage', '', '', ''
    'V_cv', 'Charging voltage', 'V', 'Dc.V_cv'
    'K_pu', 'Proportional gain', 'A/V', 'Dc.K_pu'
    'K_iu', 'Integral gain', 'A/(V*s)', 'Dc.K_iu'
    'I_end', 'Pack is full below', 'A', 'Dc.I_end'
    't_full', 'For at least', 's', 'Dc.t_full'
    'V_re', 'Charging starts again below', 'V', 'Dc.V_re'
    'Backup: the pack holds the bus', '', '', ''
    'V_ups', 'Bus voltage', 'V', 'Dc.V_ups'
    'K_pb', 'Proportional gain', 'A/V', 'Dc.K_pb'
    'K_ib', 'Integral gain', 'A/(V*s)', 'Dc.K_ib'
    'V_pklo', 'No discharge below', 'V', 'Dc.V_pklo'
    'Clean handover', '', '', ''
    'K_t', 'The waiting loops follow the chosen one', '1/s', 'Dc.K_t'
    'aw', '1 = they follow, 0 = they do not (test)', '-', 'Dc.aw'
    'u_far', 'Limit of a waiting loop', 'A', 'Dc.u_far'
    'x_cv0', 'Voltage loop, integrator at t = 0', 'A', 'Dc.x_cv0'
    'x_b0', 'Bus loop, integrator at t = 0', 'A', 'Dc.x_b0'
    'Current controller', '', '', ''
    'K_pc_', 'Proportional gain', 'V/A', 'Dc.K_pc'
    'K_ic_', 'Integral gain', 'V/(A*s)', 'Dc.K_ic'
    'I_blim', 'Largest choke current', 'A', 'Dc.I_blim'
    'u_Lm', 'Limit of the I part', 'V', 'Dc.u_Lm'
    'm_max', 'Largest ratio m', '-', 'Dc.m_max'
    'm_b0', 'Ratio m at t = 0', '-', 'Dc.m_b0'}; q_lo; { ...
    'Trips and release', '', '', ''
    'I_btr', 'Trip of the choke current', 'A', 'Dc.I_btr'
    'V_pkov', 'Trip of the pack voltage', 'V', 'Dc.V_pkov'
    'en_bat', '1 = battery converter switched on', '-', 'Dc.en_bat'
    'Steps', '', '', ''}; q_ctl]);

% ---- wiring of topic 6: rails for the power, named tags for the signals
h = @(p, s, k) get_param(getfield(get_param([T '/' p], 'PortHandles'), s, {k}), 'Position'); %#ok<GFLD>
pin = @(p) get_param([getfield(get_param([T '/' p], 'PortHandles'), 'LConn') getfield(get_param([T '/' p], 'PortHandles'), 'RConn')], 'Position'); %#ok<GFLD>
ln_ = @(varargin) add_line(T, cell2mat(varargin'));  y = @(p, s, k) h(p, s, k)*[0; 1];
port(T, 'VBUS48', 'Left', 60, y('N1_Buck_Stage', 'LConn', 1));  port(T, 'SGND', 'Left', 60, y('N1_Buck_Stage', 'LConn', 2));  port(T, 'VBB', 'Right', 1420, y('N2_Boost_Stage', 'RConn', 1));  port(T, 'PACK', 'Right', 1420, y('N5_Bidirectional_Battery', 'RConn', 1));
a = h('N1_Buck_Stage', 'LConn', 1);  c = h('N5_Bidirectional_Battery', 'LConn', 1);  ln_(pin('VBUS48'), a);  ln_([130 a(2)], [130 c(2)], c);
a = h('N1_Buck_Stage', 'LConn', 2);  c = h('N4_Sync_Multiphase', 'LConn', 2);  e = h('N5_Bidirectional_Battery', 'LConn', 2);  f = h('N2_Boost_Stage', 'LConn', 3);  ln_(pin('SGND'), a);  ln_([160 a(2)], [160 c(2)], c);  ln_([160 c(2)], [160 675], [870 675], [870 f(2)], f);  ln_([160 675], [160 e(2)], e);
a = h('N1_Buck_Stage', 'RConn', 1);  c = h('N2_Boost_Stage', 'LConn', 1);  ln_(a, [840 a(2)], [840 c(2)], c);
a = h('N1_Buck_Stage', 'RConn', 2);  c = h('N4_Sync_Multiphase', 'LConn', 1);  ln_(a, [475 a(2)], [475 c(2)], c);
a = h('N4_Sync_Multiphase', 'RConn', 1);  c = h('N2_Boost_Stage', 'LConn', 2);  ln_(a, [855 a(2)], [855 c(2)], c);
ln_(h('N2_Boost_Stage', 'RConn', 1), pin('VBB'));  ln_(h('N5_Bidirectional_Battery', 'RConn', 1), pin('PACK'));
ins = {'PG', 'AUX_OK', 'TRIP_ALL', 'P_oth', 'BAT_OK'};
for k = 1:5, b(T, 'in', ins{k}, 60 + 280*(k - 1), 1380);  w = h(ins{k}, 'Outport', 1);  b(T, 'goto', ['to_' ins{k}], w(1) + 70, w(2), 'GotoTag', ins{k}, 'ShowName', 'off');  sig(T, {[ins{k} '/1'], ['to_' ins{k} '/1']}); end
for s = find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'RegExp', 'on', 'BlockType', 'SubSystem', 'Name', '^N\d_')'
    n = get_param(s{1}, 'Name');
    for q = {'Inport', 'from', 'in', -62; 'Outport', 'goto', 'out', 62}'
        for k = 1:numel(get_param(s{1}, 'PortHandles').(q{1}))
            t = get_param(find_system(s{1}, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'BlockType', q{1}, 'Port', num2str(k)), 'Name');  w = h(n, q{1}, k);  f = sprintf('%s_%s%d', n(1:2), q{3}, k);
            b(T, q{2}, f, w(1) + q{4}, w(2), 'GotoTag', t{1}, 'ShowName', 'off');  if q{4} < 0, sig(T, {[f '/1'], sprintf('%s/%d', n, k)}); else, sig(T, {sprintf('%s/%d', n, k), [f '/1']}); end
        end
    end
end
outs = {'v_out', 'i_out', 'v_pk', 'i_pk', 'TRIP_DC', 'OUT_OK', 'FULL', 'm', 'i_cmd'};
for k = 1:9, yo = 945 + 38*k;  b(T, 'from', ['out_' outs{k}], 1330, yo, 'GotoTag', outs{k}, 'ShowName', 'off');  b(T, 'out', outs{k}, 1420, yo);  sig(T, {['out_' outs{k} '/1'], [outs{k} '/1']}); end

%% ------------------------------------------------ downstream stand-ins: bench output, battery pack
D = sub(M, 'DOWN_Bench_Output', [1040 90 1210 240], 'red');
port(D, 'VBB', 'Left', 40, 60);  port(D, 'SGND', 'Left', 40, 260);
b(D, 'res', 'R_BB', 140, 160, 'R', 'Down.R_bb', 'Orientation', 'down');  b(D, 'vsens', 'V_BB', 240, 160, 'Orientation', 'down');  b(D, 'ccs', 'LOAD_BB', 350, 160, 'Orientation', 'up');  b(D, 'spst', 'S_SB', 460, 150, 'R_closed', 'Down.R_sb', 'G_open', 'Iso.G_link', 'Orientation', 'down');
net(D, 'VBB', 'R_BB.L1');  net(D, 'R_BB.L1', 'V_BB.L1');  net(D, 'V_BB.L1', 'LOAD_BB.R2');  net(D, 'LOAD_BB.R2', 'S_SB.L2');  net(D, 'SGND', 'R_BB.R1');  net(D, 'R_BB.R1', 'V_BB.R2');  net(D, 'V_BB.R2', 'LOAD_BB.L1');  net(D, 'LOAD_BB.L1', 'S_SB.R1');
b(D, 'p2s', 'PS2S_vbb', 130, 340, 'Unit', 'V');  net(D, 'V_BB.R1', 'PS2S_vbb.L1');  b(D, 'delay', 'last_vbb', 210, 340, st{:}, 'InitialCondition', 'Dc.v_o0');  b(D, 'sat', 'has_voltage', 290, 340, 'UpperLimit', '1', 'LowerLimit', '0');  b(D, 'clock', 't', 130, 420);  b(D, 'lut', 'I_of_t', 210, 420, 'BreakpointsForDimension1', 'Down.t_bb', 'Table', 'Down.I_bb');  b(D, 'product', 'i_load', 380, 380);  b(D, 's2p', 'S2PS_ibb', 460, 380, 'Unit', 'A');  net(D, 'S2PS_ibb.R1', 'LOAD_BB.R1');
b(D, 'step', 'short_now', 560, 340, 'Time', 'Down.t_sb', 'Before', '0', 'After', '1', st{:});  b(D, 's2p', 'S2PS_sb', 640, 340);  net(D, 'S2PS_sb.R1', 'S_SB.L1');
sig(D, {'PS2S_vbb/1', 'last_vbb/1'; 'last_vbb/1', 'has_voltage/1'; 't/1', 'I_of_t/1'; 'has_voltage/1', 'i_load/1'; 'I_of_t/1', 'i_load/2'; 'i_load/1', 'S2PS_ibb/1'; 'short_now/1', 'S2PS_sb/1'});  logs(D, fast, {'ibb', 460, 440, 'i_load', 'i_load'});
msk(D, 'Stand-in for a user at the bench output: a resistor, a current that follows a table, and a switch that makes a short circuit for the test.', [{ ...
    'Load', '', '', ''
    'R_bb_', 'Resistor', 'ohm', 'Down.R_bb'
    't_bb', 'Times of the current table', 's', 'Down.t_bb'
    'I_tab', 'Current at these times', 'A', 'Down.I_bb'
    'v_o0', 'Voltage at t = 0', 'V', 'Dc.v_o0'
    'Short circuit (test)', '', '', ''
    't_sb', 'Moment', 's', 'Down.t_sb'
    'R_sb', 'Resistance', 'ohm', 'Down.R_sb'
    'G_link', 'Open switch', 'S', 'Iso.G_link'
    'Steps', '', '', ''}; q_st; q_log]);

E = sub(M, 'DOWN_T07_Battery', [1040 320 1210 470], 'red');
port(E, 'PACK', 'Left', 40, 60);  port(E, 'SGND', 'Left', 40, 260);
b(E, 'spst', 'S_PACK', 150, 50, 'R_closed', 'Iso.R_link', 'G_open', 'Iso.G_link');  b(E, 'res', 'R_PK', 250, 60, 'R', 'Dc.R_pk');  b(E, 'isens', 'I_BAT', 350, 60);  b(E, 'cvs', 'V_OC', 450, 160, 'Orientation', 'down');
net(E, 'PACK', 'S_PACK.L2');  net(E, 'S_PACK.R1', 'R_PK.L1');  net(E, 'R_PK.R1', 'I_BAT.L1');  net(E, 'I_BAT.R2', 'V_OC.L1');  net(E, 'V_OC.R2', 'SGND');
b(E, 'p2s', 'PS2S_ib', 130, 340, 'Unit', 'A');  net(E, 'I_BAT.R1', 'PS2S_ib.L1');  b(E, 'zoh', 'sample', 210, 340, ctl{:});  b(E, 'gain', 'per_Ah', 300, 340, 'Gain', 'Down.k_fast/(3600*Down.Q_pk)');  b(E, 'dti', 'charge', 400, 340, ctl{:}, 'gainval', '1', lim('1', '0'), 'InitialCondition', 'Down.soc_0');  b(E, 'lut', 'V_of_charge', 500, 340, 'BreakpointsForDimension1', 'Down.soc', 'Table', 'Down.V_oc');  b(E, 's2p', 'S2PS_oc', 590, 340, 'Unit', 'V');  net(E, 'S2PS_oc.R1', 'V_OC.R1');
b(E, 'step', 'pack_switch', 130, 430, 'Time', 'Down.t_cut', 'Before', '1', 'After', '0', st{:});  b(E, 's2p', 'S2PS_pk', 210, 430);  net(E, 'S2PS_pk.R1', 'S_PACK.L1');  b(E, 'const', 'released', 400, 430, 'Value', 'Down.bat', gr{:});  b(E, 'out', 'BAT_OK', 590, 430);
sig(E, {'PS2S_ib/1', 'sample/1'; 'sample/1', 'per_Ah/1'; 'per_Ah/1', 'charge/1'; 'charge/1', 'V_of_charge/1'; 'V_of_charge/1', 'S2PS_oc/1'; 'pack_switch/1', 'S2PS_pk/1'; 'released/1', 'BAT_OK/1'});  logs(E, ctl, {'soc', 500, 400, 'charge', 'soc'; 'voc', 590, 290, 'V_of_charge', 'v_oc'});
msk(E, 'Stand-in for topic 7: 16 LiFePO4 cells as a voltage source that follows the state of charge, with one resistor. Time can run faster, so a whole handover fits into some milliseconds.', [{ ...
    'Pack', '', '', ''
    'soc_tab', 'State of charge', '-', 'Down.soc'
    'V_tab', 'Voltage without load at these points', 'V', 'Down.V_oc'
    'R_pk_', 'Pack, switches and wiring', 'ohm', 'Dc.R_pk'
    'Q_pk', 'Capacity', 'Ah', 'Down.Q_pk'
    'soc_0', 'State of charge at t = 0', '-', 'Down.soc_0'
    'bat', '1 = pack released by the BMS', '-', 'Down.bat'
    'Test', '', '', ''
    'k_fast', 'Charging runs faster than in reality', '-', 'Down.k_fast'
    't_cut', 'The pack switch opens', 's', 'Down.t_cut'
    'R_link', 'Closed switch', 'ohm', 'Iso.R_link'
    'G_link', 'Open switch', 'S', 'Iso.G_link'
    'Steps', '', '', ''}; q_st; q_ctl]);

%% ------------------------------------------------ top level
m = Simulink.Mask.create(T);  m.Type = M;  m.Description = 'Topic 6. Open it to see the subsystems [N1] to [N7]; every value is in their masks.';  m.Display = 'disp(''TOPIC 6'')';  m.IconOpaque = 'opaque-with-ports';
at = @(b_, s, k) get_param(getfield(get_param(b_, 'PortHandles'), s, {k}), 'Position'); %#ok<GFLD>
line_ = @(a, c, x) add_line(M, [a; x a(2); x c(2); c]);
for k = 1:2, line_(at(U, 'RConn', k), at(T, 'LConn', k), 400 + 15*k); end
line_(at(T, 'RConn', 1), at(D, 'LConn', 1), 900);  line_(at(T, 'RConn', 2), at(E, 'LConn', 1), 885);
u = at(U, 'RConn', 2);  c = at(D, 'LConn', 2);  e = at(E, 'LConn', 2);  add_line(M, [430 u(2); 430 510; 930 510; 930 e(2); e]);  add_line(M, [930 e(2); 930 c(2); c]);      % ground runs below topic 6
tg = {'PG', U, 1; 'P_oth', U, 2; 'TRIP_ALL', U, 3; 'AUX_OK', U, 4; 'BAT_OK', E, 1};  for k = 1:3, n = get_param(find_system(U, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'BlockType', 'Outport', 'Port', num2str(k)), 'Name');  tg{k, 1} = n{1}; end
n = get_param(find_system(U, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'BlockType', 'Outport', 'Port', '4'), 'Name');  tg{4, 1} = n{1};
for k = 1:9, tg(end+1, :) = {outs{k}, T, k}; end %#ok<AGROW>
for q = tg', u = at(q{2}, 'Outport', q{3});  b(M, 'goto', ['to_' q{1}], u(1) + 62, u(2), 'GotoTag', q{1}, 'ShowName', 'off');  w = at([M '/to_' q{1}], 'Inport', 1);  add_line(M, [u; w]); end
for q = {U, 1, 'TRIP_DC'; T, 1, 'PG'; T, 2, 'AUX_OK'; T, 3, 'TRIP_ALL'; T, 4, 'P_oth'; T, 5, 'BAT_OK'}'
    w = at(q{1}, 'Inport', q{2});  n = get_param(q{1}, 'Name');  n = sprintf('in_%s_%s', n(1:min(8, end)), q{3});
    b(M, 'from', n, w(1) - 58, w(2), 'GotoTag', q{3}, 'ShowName', 'off');  u = at([M '/' n], 'Outport', 1);  add_line(M, [u; w]);
end
b(M, 'scope', 'Scope', 1290, 700);  set_param([M '/Scope'], 'Position', [1140 560 1200 960]);  cfg = get_param([M '/Scope'], 'ScopeConfiguration');  cfg.NumInputPorts = '8';  cfg.LayoutDimensions = [8 1];
names = {'v_out', 'i_out', 'm', 'i_cmd', 'v_pk', 'i_pk', 'OUT_OK', 'TRIP_ALL'};
for k = 1:8, w = at([M '/Scope'], 'Inport', k);  b(M, 'from', ['show_' names{k}], w(1) - 90, w(2), 'GotoTag', names{k}, 'ShowName', 'off');  u = at([M '/show_' names{k}], 'Outport', 1);  add_line(M, [u; w]); end
all_ = {'PG', 'AUX_OK', 'TRIP_DC', 'TRIP_ALL', 'OUT_OK', 'FULL', 'BAT_OK', 'P_oth'};
for k = 1:numel(all_)
    x = 120 + 290*floor((k - 1)/4);  y = 620 + 70*mod(k - 1, 4);  s_ = ctl;  if any(strcmp(all_{k}, {'TRIP_DC', 'TRIP_ALL', 'PG'})), s_ = fast; end
    b(M, 'from', ['store_' all_{k}], x, y, 'GotoTag', all_{k}, 'ShowName', 'off');  b(M, 'log', ['log_' all_{k}], x + 110, y, 'VariableName', all_{k}, 'ShowName', 'off', s_{:});  sig(M, {['store_' all_{k} '/1'], ['log_' all_{k} '/1']});
end

settings = {'Solver', 'ode1'; 'SolverType', 'Fixed-step'; 'FixedStep', 'Dc.Ts'; 'EnableMultiTasking', 'off'; 'StopTime', 'SimCtrl.T_stop'; 'ReturnWorkspaceOutputs', 'on'; 'SimscapeLogType', 'none'
            'InitFcn', 'if ~exist(''Dc'', ''var''), init_DC_DC_Conversion; end'};
for k = 1:size(settings, 1), set_param(M, settings{k,1}, settings{k,2}); end
for l = [find_system(M, 'SearchDepth', 1, 'BlockType', 'ToWorkspace'); find_system({U; T; D; E}, 'LookUnderMasks', 'all', 'BlockType', 'ToWorkspace')]'      % wide enough for the name inside; the input stays where it is
    p = get_param(l{1}, 'Position');  p(3) = max(p(3), p(1) + 7*(4 + strlength(get_param(l{1}, 'VariableName'))) + 14);  set_param(l{1}, 'Position', p);
end
for l = find_system(M, 'SearchDepth', 1, 'BlockType', 'SubSystem')', set_param(l{1}, 'FontSize', 14); end      % the top level is a wide picture
for l = find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'RegExp', 'on', 'BlockType', 'SubSystem', 'Name', '^N\d_')', set_param(l{1}, 'FontSize', 13); end
for q = [{M; U; T; D; E}; find_system(T, 'LookUnderMasks', 'all', 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^N\d_')]', K.tags(q{1});  K.clear_way(q{1});  K.place_names(q{1}); end
ln = find_system(M, 'FindAll', 'on', 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'line', 'Connected', 'off');
assert(isempty(ln), 'Loose lines in: %s', strjoin(unique(cellstr(get_param(ln, 'Parent'))), ', '));      % a line that ends nowhere reads as 0
for l = find_system(M, 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'block')', h_ = get_param(l{1}, 'PortHandles');  w = get_param([h_.LConn h_.RConn h_.Inport], 'Line');  if iscell(w), w = [w{:}]; end, assert(all(w > 0), 'Open port at %s', l{1}); end
n = get_param(find_system(M, 'LookUnderMasks', 'all', 'BlockType', 'ToWorkspace'), 'VariableName');  [u, ~, j] = unique(n);  assert(numel(u) == numel(n), 'Two stored signals have the same name: %s', strjoin(u(accumarray(j, 1) > 1), ', '));
save_system(M, fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Models', [M '.slx']));
fprintf('%s built, %d blocks\n', M, numel(find_system(M, 'LookUnderMasks', 'all', 'FollowLinks', 'off', 'Type', 'block')));

    function logs(s_, rate, r_)                                                     % stored signals: {name, x, y, block, name in the workspace}
        for r1 = r_', b(s_, 'log', ['log_' r1{1}], r1{2}, r1{3}, 'VariableName', r1{5}, rate{:});  sig(s_, {[r1{4} '/1'], ['log_' r1{1} '/1']}); end
    end
end
