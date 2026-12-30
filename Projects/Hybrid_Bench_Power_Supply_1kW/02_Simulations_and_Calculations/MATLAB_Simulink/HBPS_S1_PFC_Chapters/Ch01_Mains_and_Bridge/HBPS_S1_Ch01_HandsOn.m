%% Chapter 1, mains and bridge rectifier: the tested steps behind the PDF guide
% The guide HBPS_S1_Ch01_Mains_and_Bridge_HandsOn_RevA.pdf builds this model with the mouse.
% This file repeats the same steps, so every number in the guide can be checked. It never saves a model called pfc_ch01:
% the finished state of every step is saved as models/ch01_stepN.slx.
% Block names and values are those of areas 1 and 2 of the main model HBPS_S1_PFC.slx.

%% Step 0: predict the result with hand formulas
Vac = 85;  P_in = 1088.9;  Vf = 0.66;  Rf = 0.0167;  R = 6.5;  Vpk = sqrt(2)*Vac;
Ipk = (Vpk - 2*Vf)/(R + 2*Rf);
fprintf('Mains peak %.1f V, R_PFC for %.1f W: %.2f Ohm\n', Vpk, P_in, Vac^2/P_in);
fprintf('Peak current %.2f A, peak behind the bridge %.1f V\n', Ipk, Ipk*R);

%% Step 1: make a new, empty model
mdl = 'pfc_ch01';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('fl_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');
set_param(mdl, 'Solver', 'ode23t', 'StopTime', '0.04', 'MaxStep', '2e-5', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');

%% Step 2: the mains
IM  = 'fl_lib/Electrical/Electrical Sensors/Current Sensor';  VM = 'fl_lib/Electrical/Electrical Sensors/Voltage Sensor';
CVS = 'fl_lib/Electrical/Electrical Sources/Controlled Voltage Source';
P2S = 'nesl_utility/PS-Simulink Converter';  S2P = 'nesl_utility/Simulink-PS Converter';  LBL = 'nesl_utility/Connection Label';
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];  RES = 'ee_lib/Passive/Resistor';  CAP = 'ee_lib/Passive/Capacitor';
out1 = @(b) getfield(get_param([mdl '/' b], 'PortHandles'), 'Outport', {1});                      %#ok<GFLD>
logs = @(b, n) set_param(out1(b), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', n);
add_block('simulink/Sources/Sine Wave', [mdl '/mains'], 'Amplitude', 'sqrt(2)*85', 'Frequency', '2*pi*50', 'Position', pos(40, 150, 40, 40));
add_block(S2P, [mdl '/to_V'], 'Unit', 'V', 'Position', pos(125, 160, 20, 20));
add_block(CVS, [mdl '/V_mains'], 'Position', pos(200, 150, 40, 40));
add_block(IM,  [mdl '/I_ac'], 'Position', pos(290, 70, 40, 40));
add_block(P2S, [mdl '/m_i_ac'], 'Unit', 'A', 'Position', pos(375, 25, 24, 20));
add_block(LBL, [mdl '/AC_L'], 'Label', 'AC_L', 'Orientation', 'right', 'ShowName', 'off', 'Position', pos(420, 92, 40, 20));
add_block(LBL, [mdl '/AC_N'], 'Label', 'AC_N', 'Orientation', 'right', 'ShowName', 'off', 'Position', pos(420, 240, 40, 20));
add_block('simulink/Signal Routing/Goto', [mdl '/tag_v_ac'], 'GotoTag', 'v_ac', 'Position', pos(110, 245, 56, 24));
add_block('simulink/Signal Routing/Goto', [mdl '/tag_i_ac'], 'GotoTag', 'i_ac', 'Position', pos(430, 23, 56, 24));
wire('mains/1', 'tag_v_ac/1');               wire('m_i_ac/1', 'tag_i_ac/1');
wire('mains/1', 'to_V/1');                   wire('to_V/RConn 1', 'V_mains/RConn 1');
wire('V_mains/LConn 1', 'I_ac/LConn 1');     wire('I_ac/RConn 2', 'AC_L/LConn 1');
wire('V_mains/RConn 2', 'AC_N/LConn 1');     wire('I_ac/RConn 1', 'm_i_ac/LConn 1');
logs('mains', 'v_ac');  logs('m_i_ac', 'i_ac');
ch01_keep(mdl, 2);

%% Step 3: the bridge and the resistor
xy = [720 100; 820 100; 720 210; 820 210];
for k = 1:4
    add_block(DIO, sprintf('%s/D%d', mdl, k), 'Orientation', 'up', 'Position', pos(xy(k,1), xy(k,2), 30, 30), 'Vf', '0.66', 'Ron', '0.0167');
end
add_block(LBL, [mdl '/AC_L_bridge'], 'Label', 'AC_L', 'Orientation', 'left', 'ShowName', 'off', 'Position', pos(540, 160, 40, 20));
add_block(LBL, [mdl '/AC_N_bridge'], 'Label', 'AC_N', 'Orientation', 'right', 'ShowName', 'off', 'Position', pos(890, 160, 40, 20));
add_block(RES, [mdl '/R_PFC'], 'Orientation', 'down', 'Position', pos(1090, 150, 20, 40), 'R', '6.5');
add_block(VM,  [mdl '/V_rect'], 'Position', pos(1180, 145, 40, 50));
add_block(P2S, [mdl '/m_v_rect'], 'Unit', 'V', 'Position', pos(1270, 215, 24, 20));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(640, 315, 60, 30));
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND_P'], 'Position', pos(820, 325, 30, 30));
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'NumInputPorts', '3', 'Position', pos(1420, 90, 50, 160));
wire('AC_L_bridge/LConn 1', 'D1/LConn 1');   wire('D1/LConn 1', 'D3/RConn 1');
wire('AC_N_bridge/LConn 1', 'D2/LConn 1');   wire('D2/LConn 1', 'D4/RConn 1');
wire('D1/RConn 1', 'D2/RConn 1');            wire('D3/LConn 1', 'D4/LConn 1');
wire('D2/RConn 1', 'R_PFC/LConn 1');         wire('D4/LConn 1', 'R_PFC/RConn 1');
wire('R_PFC/LConn 1', 'V_rect/LConn 1');     wire('R_PFC/RConn 1', 'V_rect/RConn 2');
wire('D3/LConn 1', 'Solver/RConn 1');        wire('D4/LConn 1', 'GND_P/LConn 1');
wire('V_rect/RConn 1', 'm_v_rect/LConn 1');
add_block('simulink/Signal Routing/From', [mdl '/out_v_ac'], 'GotoTag', 'v_ac', 'Position', pos(1330, 105, 56, 24));
add_block('simulink/Signal Routing/From', [mdl '/out_i_ac'], 'GotoTag', 'i_ac', 'Position', pos(1330, 158, 56, 24));
wire('out_v_ac/1', 'Scope/1');  wire('out_i_ac/1', 'Scope/2');  wire('m_v_rect/1', 'Scope/3');
logs('m_v_rect', 'v_rect');
g1 = struct();
g1.s3 = ch01_measure(sim(mdl), 'Run with the resistor');
ch01_keep(mdl, 3);

%% Step 4: the capacitor behind the bridge
add_block(CAP, [mdl '/C_in'], 'Orientation', 'down', 'Position', pos(1010, 150, 20, 40), 'c', '0.47e-6', 'r', '0.01');
wire('D2/RConn 1', 'C_in/LConn 1');  wire('D4/LConn 1', 'C_in/RConn 1');
g1.s4 = ch01_measure(sim(mdl), 'Run with C_in');
ch01_keep(mdl, 4);

%% Step 5: the voltage across one diode
add_block(VM,  [mdl '/V_D1'], 'Orientation', 'up', 'Position', pos(620, 92, 40, 50));
add_block(P2S, [mdl '/m_v_D1'], 'Unit', 'V', 'Position', pos(560, 30, 24, 20));
add_block('simulink/Sinks/Scope', [mdl '/Scope_D1'], 'NumInputPorts', '1', 'Position', pos(640, 20, 40, 40));
wire('D1/LConn 1', 'V_D1/LConn 1');  wire('D1/RConn 1', 'V_D1/RConn 2');  wire('V_D1/RConn 1', 'm_v_D1/LConn 1');  wire('m_v_D1/1', 'Scope_D1/1');
logs('m_v_D1', 'v_D1');
g1.s5 = ch01_measure(sim(mdl), 'Run with the diode meter', 'w5');
ch01_keep(mdl, 5);

%% Step 6: 230 V and 265 V mains
set_param([mdl '/mains'], 'Amplitude', 'sqrt(2)*230');  set_param([mdl '/R_PFC'], 'R', '50.2');
g1.s6 = ch01_measure(sim(mdl), 'Run at 230 V, R_PFC 50.2 Ohm', 'w6');
set_param([mdl '/mains'], 'Amplitude', 'sqrt(2)*265');  set_param([mdl '/R_PFC'], 'R', '66.8');
g1.s6b = ch01_measure(sim(mdl), 'Run at 265 V, R_PFC 66.8 Ohm');
set_param([mdl '/mains'], 'Amplitude', 'sqrt(2)*85');  set_param([mdl '/R_PFC'], 'R', '6.5');

%% Step 7: break it on purpose
set_param([mdl '/D4'], 'Commented', 'on');
g1.s7 = ch01_measure(sim(mdl), 'Run without D4', 'w7');
set_param([mdl '/D4'], 'Commented', 'off');
g1.s7b = ch01_measure(sim(mdl), 'Run after the repair');

%% Step 8: one block with a mask
all_ = find_system(mdl, 'SearchDepth', 1, 'Type', 'block');
keep_ = all_(~ismember(all_, {[mdl '/Scope'], [mdl '/Scope_D1']}));
Simulink.BlockDiagram.createSubsystem(cell2mat(get_param(keep_, 'Handle')), 'Name', 'PFC_Power_Stage');
cel = [mdl '/PFC_Power_Stage'];
m_ = Simulink.Mask.create(cel);
row_ = {'Vac', 'Mains voltage [V RMS]', '85'; 'f_ac', 'Mains frequency [Hz]', '50'; 'V_f_br', 'Bridge diode: threshold voltage [V]', '0.66'; ...
        'R_f_br', 'Bridge diode: on-resistance [ohm]', '0.0167'; 'C_in', 'Capacitor behind the bridge [F]', '0.47e-6'; 'R_PFC', 'Resistor in place of the PFC [ohm]', '6.5'};
for k = 1:6, m_.addParameter('Type', 'edit', 'Name', row_{k,1}, 'Prompt', row_{k,2}, 'Value', row_{k,3}); end
g1.s8 = ch01_measure(sim(mdl), 'Run with the mask, numbers still in the blocks');
set_param([cel '/mains'], 'Amplitude', 'sqrt(2)*Vac', 'Frequency', '2*pi*f_ac');
for k = 1:4, set_param(sprintf('%s/D%d', cel, k), 'Vf', 'V_f_br', 'Ron', 'R_f_br'); end
set_param([cel '/C_in'], 'c', 'C_in');  set_param([cel '/R_PFC'], 'R', 'R_PFC');
g1.s8b = ch01_measure(sim(mdl), 'Run with the names in the blocks');
set_param(cel, 'Vac', '230', 'R_PFC', '50.2');
g1.s8c = ch01_measure(sim(mdl), 'Run with Vac 230 and R_PFC 50.2 typed in the mask');
set_param(cel, 'Vac', '85', 'R_PFC', '6.5');
ch01_keep(mdl, 8);
