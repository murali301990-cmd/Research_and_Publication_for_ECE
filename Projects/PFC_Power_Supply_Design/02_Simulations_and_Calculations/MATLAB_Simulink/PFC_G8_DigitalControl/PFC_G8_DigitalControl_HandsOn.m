%% PFC guide 8, digital PFC control: the tested steps behind the PDF guide
% The guide PFC_G8_DigitalControl_HandsOn_RevA.pdf builds this model with the mouse.
% This file repeats the same steps, so every number in the guide can be checked.
% Run it section by section (Ctrl+Enter), in order. To start again, run Step 1 again.
% Needs Simulink, Simscape and Simscape Electrical (tested in R2026b). No powergui: that library is not part of R2026b.

%% Step 0: predict the result with hand formulas
P = 1000;  eta = 0.96;  Vo = 400;  fs = 65e3;  T = 1/fs;  Tv = 10*T;  L = 380e-6;  C = 820e-6;  Vac = [85 230 265];
Hv = 3.3/500;  Hac = 3.3/450;  Hi = 3.3/25;  Km = 500;
Ipk = sqrt(2)*P./(eta*Vac);  vpk = sqrt(2)*Vac;  D = 1 - vpk/Vo;  dI = vpk.*D/(L*fs);
disp(array2table([Vac; round(P./(eta*Vac), 2); round(Ipk, 2); round(D, 3); round(dI, 2); round(Ipk + dI/2, 2)].', ...
    'VariableNames', {'V_ac', 'I_rms_A', 'I_peak_A', 'Duty', 'Ripple_A', 'Choke_peak_A'}));
fprintf('Bus ripple %.1f V, hold-up to 320 V %.1f ms\n', P/(2*pi*50*C*Vo), C*(Vo^2 - 320^2)/(2*P)*1e3);
Kp = 2*pi*4000*L/Vo/sqrt(1.01)/Hi;  Ki = Kp*2*pi*400;  Kpv = 2*pi*12*C*Vo/(Km*Hv)/sqrt(1 + 1/16);  Kiv = Kpv*2*pi*3;
fprintf('Current PI: b0 %.5f, b1 %.5f. Voltage PI: b0 %.4f, b1 %.4f. Kmul %.3f\n', Kp + Ki*T/2, -Kp + Ki*T/2, Kpv + Kiv*Tv/2, -Kpv + Kiv*Tv/2, Hi*Km*Hac);
fprintf('Phase margins: current loop %.1f deg, voltage loop %.1f deg, with the notch filter %.1f deg\n', 90 - atand(0.1) - 360*4000*1.5*T, ...
    atand(4) - 360*12*1.5*Tv, atand(4) - 360*12*1.5*Tv - atand(0.12/(1 - 0.12^2)));

%% Step 1: make a new, empty model
mdl = 'digital_pfc_handson';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl);
open_system(mdl);
load_system('ee_lib');  load_system('fl_lib');  load_system('nesl_utility');
NL   = newline;                          % some library names contain line breaks
pos  = @(x, y, w, h) [x, y, x+w, y+h];   % block position from left, top, width, height
wire = @(a, b) add_line(mdl, a, b, 'autorouting', 'smart');

%% Step 2: blocks 1 and 2: filter, bridge and boost stage
MOS = find_system(['ee_lib/Semiconductors &' NL 'Converters'], 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^MOSFET\s*\(Ideal');  MOS = MOS{1};
DIO = ['ee_lib/Semiconductors &' NL 'Converters/Diode'];  IM = ['ee_lib/Sensors &' NL 'Transducers/Current Sensor'];
VM  = ['ee_lib/Sensors &' NL 'Transducers/Voltage Sensor'];  CAP = 'ee_lib/Passive/Capacitor';  IND = 'ee_lib/Passive/Inductor';  RES = 'ee_lib/Passive/Resistor';
P2S = 'nesl_utility/PS-Simulink Converter';  S2P = 'nesl_utility/Simulink-PS Converter';
GO  = 'simulink/Signal Routing/Goto';  FR = 'simulink/Signal Routing/From';  SW = 'simulink/Sources/Sine Wave';
ph   = @(b, k) getfield(get_param([mdl '/' b], 'PortHandles'), 'Outport', {k});                      %#ok<GFLD>
logs = @(b, n) set_param(ph(b, 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', n);
add_block('fl_lib/Electrical/Electrical Sources/Controlled Voltage Source', [mdl '/V_ac'], 'Position', pos(60, 190, 40, 40));
add_block(S2P, [mdl '/S2PS_v'], 'Unit', 'V', 'Orientation', 'left', 'Position', pos(150, 200, 20, 20));
add_block(SW, [mdl '/Mains'], 'Amplitude', '230*sqrt(2)', 'Frequency', '2*pi*50', 'Orientation', 'left', 'Position', pos(215, 193, 40, 34));
add_block(IM, [mdl '/I_line'], 'Position', pos(110, 60, 40, 40));
add_block(IND, [mdl '/L_f'], 'Position', pos(210, 70, 50, 20), 'l', '100e-6', 'r', '0.1');
add_block(CAP, [mdl '/C_x'], 'Orientation', 'down', 'Position', pos(300, 180, 20, 40), 'c', '1e-6', 'r', '0.01');
add_block(CAP, [mdl '/C_d'], 'Orientation', 'down', 'Position', pos(370, 150, 20, 40), 'c', '2.2e-6', 'r', '0.01');
add_block(RES, [mdl '/R_d'], 'Orientation', 'down', 'Position', pos(370, 230, 20, 40), 'R', '8');
xy = [460 120; 550 120; 460 290; 550 290];
for k = 1:4
    add_block(DIO, sprintf('%s/D%d', mdl, k), 'Orientation', 'up', 'Position', pos(xy(k, 1), xy(k, 2), 30, 30), 'Vf', '0.8', 'Ron', '0.02');
end
add_block(CAP, [mdl '/C_in'], 'Orientation', 'down', 'Position', pos(640, 200, 20, 40), 'c', '0.47e-6', 'r', '0.01');
add_block(VM, [mdl '/V_rect'], 'Position', pos(710, 195, 40, 50));
add_block(IND, [mdl '/L1'], 'Position', pos(790, 70, 50, 20), 'l', '380e-6', 'r', '0.05');
add_block(IM, [mdl '/I_L'], 'Position', pos(880, 60, 40, 40));
add_block(MOS, [mdl '/Q1'], 'Position', pos(1010, 200, 40, 50), 'Rds', '0.08', 'Vth', '6', 'diode_Vf', '0.8', 'diode_Ron', '0.05', 'Goff', '1e-7', 'diode_Goff', '1e-7');
add_block(DIO, [mdl '/D5'], 'Position', pos(1080, 72, 30, 30), 'Vf', '1', 'Ron', '0.05');
add_block(CAP, [mdl '/C_bus'], 'Orientation', 'down', 'Position', pos(1170, 200, 20, 40), 'c', '820e-6', 'r', '0.1', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '400');
add_block(RES, [mdl '/R_load'], 'Orientation', 'down', 'Position', pos(1250, 200, 20, 40), 'R', '160');
add_block(VM, [mdl '/V_bus'], 'Position', pos(1330, 195, 40, 50));
add_block(['ee_lib/Connectors &' NL 'References/Electrical Reference'], [mdl '/GND'], 'Position', pos(1165, 400, 30, 30));
add_block('nesl_utility/Solver Configuration', [mdl '/Solver'], 'Position', pos(1240, 405, 60, 30));
add_block(S2P, [mdl '/S2PS_q'], 'Position', pos(960, 215, 20, 20));
tag = {'i', 'I_line', 'A', 180, 10;  'v', 'V_rect', 'V', 780, 290;  'iL', 'I_L', 'A', 940, 10;  'vo', 'V_bus', 'V', 1400, 290};
for k = 1:4
    add_block(P2S, [mdl '/PS_' tag{k,1}], 'Unit', tag{k,3}, 'Position', pos(tag{k,4}, tag{k,5}, 30, 20));
    add_block(GO, [mdl '/To_' tag{k,1}], 'GotoTag', tag{k,1}, 'Position', pos(tag{k,4} + 60, tag{k,5} - 2, 50, 24));
end
add_block(GO, [mdl '/To_vac'], 'GotoTag', 'vac', 'Orientation', 'left', 'Position', pos(190, 258, 50, 24));
wire('Mains/1', 'S2PS_v/1');             wire('Mains/1', 'To_vac/1');         wire('S2PS_v/RConn 1', 'V_ac/RConn 1');
wire('V_ac/LConn 1', 'I_line/LConn 1');  wire('I_line/RConn 2', 'L_f/LConn 1');  wire('L_f/RConn 1', 'C_x/LConn 1');
wire('C_x/LConn 1', 'C_d/LConn 1');      wire('C_d/RConn 1', 'R_d/LConn 1');  wire('C_d/LConn 1', 'D1/LConn 1');
wire('D1/LConn 1', 'D3/RConn 1');        wire('V_ac/RConn 2', 'C_x/RConn 1');  wire('C_x/RConn 1', 'R_d/RConn 1');
wire('R_d/RConn 1', 'D2/LConn 1');       wire('D2/LConn 1', 'D4/RConn 1');
wire('D1/RConn 1', 'D2/RConn 1');        wire('D3/LConn 1', 'D4/LConn 1');
wire('D2/RConn 1', 'C_in/LConn 1');      wire('C_in/LConn 1', 'V_rect/LConn 1');  wire('V_rect/LConn 1', 'L1/LConn 1');
wire('L1/RConn 1', 'I_L/LConn 1');       wire('I_L/RConn 2', 'Q1/RConn 1');   wire('Q1/RConn 1', 'D5/LConn 1');
wire('D5/RConn 1', 'C_bus/LConn 1');     wire('C_bus/LConn 1', 'R_load/LConn 1');  wire('R_load/LConn 1', 'V_bus/LConn 1');
wire('D4/LConn 1', 'C_in/RConn 1');      wire('C_in/RConn 1', 'V_rect/RConn 2');  wire('V_rect/RConn 2', 'Q1/RConn 2');
wire('Q1/RConn 2', 'C_bus/RConn 1');     wire('C_bus/RConn 1', 'R_load/RConn 1');  wire('R_load/RConn 1', 'V_bus/RConn 2');
wire('C_bus/RConn 1', 'GND/LConn 1');    wire('C_bus/RConn 1', 'Solver/RConn 1');  wire('S2PS_q/RConn 1', 'Q1/LConn 1');
for k = 1:4, wire([tag{k,2} '/RConn 1'], ['PS_' tag{k,1} '/LConn 1']);  wire(['PS_' tag{k,1} '/1'], ['To_' tag{k,1} '/1']);  logs(['PS_' tag{k,1}], tag{k,1}); end
logs('Mains', 'vac');

%% Step 3: block 7, the pulse width modulator. Checkpoint 1: open-loop test with DC
A = 'simulink/Math Operations/Add';  G = 'simulink/Math Operations/Gain';  X = 'simulink/Math Operations/Product';  K = 'simulink/Sources/Constant';
SAT = 'simulink/Discontinuities/Saturation';  RL = 'simulink/Discontinuities/Relay';  UD = 'simulink/Discrete/Unit Delay';  ZH = 'simulink/Discrete/Zero-Order Hold';
SC = 'simulink/Sinks/Scope';  DS = 'simulink/Sinks/Display';  MX = 'simulink/Signal Routing/Mux';  DX = 'simulink/Signal Routing/Demux';
cy = 560;
add_block(K,  [mdl '/d_fixed'], 'Value', '0.5', 'Position', pos(1170, cy + 25, 50, 30));
add_block(UD, [mdl '/one_period'], 'SampleTime', '1/65e3', 'InitialCondition', '0.5', 'Position', pos(1260, cy + 23, 40, 34));
add_block(['simulink/Sources/Repeating' NL 'Sequence'], [mdl '/Triangle'], 'rep_seq_t', '[0 0.5 1]/65e3', 'rep_seq_y', '[0 1 0]', 'Position', pos(1260, cy + 95, 40, 30));
add_block(A,  [mdl '/compare'], 'Inputs', '+-', 'Position', pos(1400, cy + 25, 20, 90));
add_block(RL, [mdl '/PWM'], 'OnOutputValue', '15', 'Position', pos(1445, cy + 55, 40, 30));
add_block(GO, [mdl '/To_q'], 'GotoTag', 'q', 'Position', pos(1600, cy + 58, 50, 24));
add_block(FR, [mdl '/At_q'], 'GotoTag', 'q', 'Position', pos(870, 213, 50, 24));
wire('d_fixed/1', 'one_period/1');  wire('one_period/1', 'compare/1');  wire('Triangle/1', 'compare/2');  wire('compare/1', 'PWM/1');
wire('PWM/1', 'To_q/1');  wire('At_q/1', 'S2PS_q/1');
for k = {'v', 'iL', 'vo'}
    j = find(strcmp(k{1}, {'v', 'iL', 'vo'}));
    add_block(FR, [mdl '/S_' k{1}], 'GotoTag', k{1}, 'Position', pos(1700, cy - 30 + 60*j, 50, 24));
    add_block(SC, [mdl '/Scope_' k{1}], 'Position', pos(1790, cy - 38 + 60*j, 40, 40));
    wire(['S_' k{1} '/1'], ['Scope_' k{1} '/1']);
end
set_param([mdl '/Mains'], 'Amplitude', '200', 'Frequency', '0', 'Phase', 'pi/2');              % frequency 0: a DC source of 200 V
set_param(mdl, 'Solver', 'ode23tb', 'StopTime', '0.06', 'MaxStep', '1/(100*65e3)', 'RelTol', '1e-4', 'ReturnWorkspaceOutputs', 'on', 'SignalLoggingName', 'logsout');
g8 = struct();
out = sim(mdl);  g8.dc = g8_numbers(out, [0.0599 0.05996]);  r = g8.dc;
fprintf('Duty 0.5, 200 V DC: bus %.1f V, choke current %.2f A, ripple %.2f A\n', r.voend, r.iLend, r.ripple);
set_param([mdl '/d_fixed'], 'Value', '0.6');  set_param([mdl '/one_period'], 'InitialCondition', '0.6');  set_param([mdl '/C_bus'], 'vc', '490');
out_ = sim(mdl);  r = g8_numbers(out_, [0.0599 0.05996]);  g8.dc6 = r;
fprintf('Duty 0.6, 200 V DC: bus %.1f V, choke current %.2f A, ripple %.2f A\n', r.voend, r.iLend, r.ripple);
set_param([mdl '/d_fixed'], 'Value', '0.5');  set_param([mdl '/one_period'], 'InitialCondition', '0.5');  set_param([mdl '/C_bus'], 'vc', '400');

%% Step 4: block 3, sensing and the analog-to-digital converter
tg = {'v', 'iL', 'vo'};
for k = 1:3, add_block(FR, [mdl '/A_' tg{k}], 'GotoTag', tg{k}, 'Position', pos(40, cy - 32 + 42*k, 50, 24)); end
add_block(MX, [mdl '/three'], 'Inputs', '3', 'Position', pos(125, cy, 6, 128));
add_block(G,  [mdl '/Sensors'], 'Gain', '[3.3/450 3.3/25 3.3/500]', 'Position', pos(160, cy + 42, 140, 44));
add_block(SAT, [mdl '/ADC_range'], 'UpperLimit', '3.3', 'LowerLimit', '0', 'Position', pos(330, cy + 49, 30, 30));
add_block(ZH, [mdl '/ADC_sample'], 'SampleTime', '1/65e3', 'Position', pos(390, cy + 47, 40, 34));
add_block('simulink/Discontinuities/Quantizer', [mdl '/ADC_12bit'], 'QuantizationInterval', '3.3/4096', 'Position', pos(460, cy + 49, 40, 30));
add_block(DX, [mdl '/numbers'], 'Outputs', '3', 'Position', pos(535, cy, 6, 128));
nm = {'v_adc', 'i_adc', 'vo_adc'};
for k = 1:3
    wire(['A_' tg{k} '/1'], sprintf('three/%d', k));
    add_block(GO, [mdl '/To_' nm{k}], 'GotoTag', nm{k}, 'Position', pos(580, cy - 32 + 42*k, 60, 24));
    add_block(DS, [mdl '/Show_' nm{k}], 'Position', pos(580, cy + 110 + 42*k, 90, 26));
    wire(sprintf('numbers/%d', k), ['To_' nm{k} '/1']);  wire(sprintf('numbers/%d', k), ['Show_' nm{k} '/1']);
end
c = {'three/1','Sensors/1'; 'Sensors/1','ADC_range/1'; 'ADC_range/1','ADC_sample/1'; 'ADC_sample/1','ADC_12bit/1'; 'ADC_12bit/1','numbers/1'};
for k = 1:size(c, 1), wire(c{k,1}, c{k,2}); end
logs('ADC_12bit', 'adc');
out = sim(mdl);  a = squeeze(out.logsout.getElement('adc').Values.Data);  if size(a, 2) ~= 3, a = a.'; end
fprintf('Show_v_adc %.4f V, Show_i_adc %.4f V, Show_vo_adc %.4f V\n', a(end, :));
fprintf('Back in volts and amperes: %.1f V, %.2f A, %.1f V\n', a(end, :)./[3.3/450 3.3/25 3.3/500]);

%% Step 5: block 6, the digital current loop. Checkpoint 2: step of the current command
delete_line(mdl, 'd_fixed/1', 'one_period/1');  delete_block([mdl '/d_fixed']);
add_block('simulink/Sources/Step', [mdl '/i_test'], 'Time', '0.002', 'Before', '5*0.132', 'After', '7*0.132', 'SampleTime', '0', 'Position', pos(700, cy - 5, 30, 30));
add_block(FR, [mdl '/In_i'], 'GotoTag', 'i_adc', 'Position', pos(690, cy + 48, 50, 24));
add_block(A,  [mdl '/e_i'], 'Inputs', '+-', 'Position', pos(770, cy - 10, 20, 90));
add_block(G,  [mdl '/b0_i'], 'Gain', '0.18346', 'Position', pos(835, cy - 40, 60, 30));
add_block(UD, [mdl '/e_i_old'], 'SampleTime', '1/65e3', 'Position', pos(790 + 25, cy + 40, 34, 30));
add_block(G,  [mdl '/b1_i'], 'Gain', '-0.17650', 'Position', pos(865, cy + 40, 60, 30));
add_block(A,  [mdl '/y_i'], 'Inputs', '+++', 'Position', pos(950, cy - 30, 20, 110));
add_block('simulink/Discontinuities/Quantizer', [mdl '/bits_i'], 'QuantizationInterval', '2^-24', 'Position', pos(990, cy + 11, 30, 28));
add_block(SAT, [mdl '/d_fb'], 'UpperLimit', '0.3', 'LowerLimit', '-0.3', 'Position', pos(1040, cy + 10, 30, 30));
add_block(UD, [mdl '/y_i_old'], 'SampleTime', '1/65e3', 'Orientation', 'left', 'Position', pos(975, cy + 95, 34, 30));
add_block(A,  [mdl '/used'], 'Inputs', '+-', 'Orientation', 'left', 'Position', pos(1090, cy + 85, 20, 60));
add_block(FR, [mdl '/In_v'], 'GotoTag', 'v_adc', 'Position', pos(690, cy + 158, 50, 24));
add_block(FR, [mdl '/In_vo'], 'GotoTag', 'vo_adc', 'Position', pos(690, cy + 198, 50, 24));
add_block(X,  [mdl '/ratio'], 'Inputs', '*/', 'Position', pos(780, cy + 160, 30, 60));
add_block(G,  [mdl '/by_H'], 'Gain', '0.9', 'Position', pos(840, cy + 175, 50, 30));
add_block(K,  [mdl '/one'], 'Value', '1', 'Position', pos(845, cy + 135, 30, 26));
add_block(A,  [mdl '/one_minus'], 'Inputs', '+-', 'Position', pos(920, cy + 140, 20, 60));
add_block(SAT, [mdl '/D_ff'], 'UpperLimit', '0.95', 'LowerLimit', '0', 'Position', pos(975, cy + 155, 30, 30));
add_block(A,  [mdl '/d_sum'], 'Inputs', '++', 'Position', pos(1150, cy + 5, 20, 70));
add_block(SAT, [mdl '/d'], 'UpperLimit', '0.95', 'LowerLimit', '0', 'Position', pos(1195, cy + 25, 30, 30));
c = {'i_test/1','e_i/1'; 'In_i/1','e_i/2'; 'e_i/1','b0_i/1'; 'e_i/1','e_i_old/1'; 'e_i_old/1','b1_i/1'; 'b0_i/1','y_i/1'; 'b1_i/1','y_i/2'; 'y_i/1','bits_i/1'; 'bits_i/1','d_fb/1'; ...
     'd/1','used/1'; 'D_ff/1','used/2'; 'used/1','y_i_old/1'; 'y_i_old/1','y_i/3'; 'In_v/1','ratio/1'; 'In_vo/1','ratio/2'; 'ratio/1','by_H/1'; 'one/1','one_minus/1'; 'by_H/1','one_minus/2'; 'one_minus/1','D_ff/1'; ...
     'd_fb/1','d_sum/1'; 'D_ff/1','d_sum/2'; 'd_sum/1','d/1'; 'd/1','one_period/1'};
for k = 1:size(c, 1), wire(c{k,1}, c{k,2}); end
logs('d', 'd');
set_param(mdl, 'StopTime', '0.004');
set_param([mdl '/L_f'], 'l', '1e-6');  set_param([mdl '/C_d'], 'c', '1e-9');                     % first without the filter, as in the hand calculation
out_ = sim(mdl);  g8.nofilt = g8_step(out_, 0.002, 5, 7);  r = g8.nofilt;
fprintf('4 kHz, no filter: the current passes 90 %% of the step after %d samples, overshoot %.0f %%, within 2 %% after %.2f ms\n', r.n90, r.over, r.settle);
set_param([mdl '/L_f'], 'l', '100e-6');  set_param([mdl '/C_d'], 'c', '2.2e-6');
out = sim(mdl);  g8.step = g8_step(out, 0.002, 5, 7);  r = g8.step;
fprintf('4 kHz: the current passes 90 %% of the step after %d samples, overshoot %.0f %%, within 2 %% after %.2f ms\n', r.n90, r.over, r.settle);
% the same loop with a crossover of 6.5 kHz
set_param([mdl '/b0_i'], 'Gain', '0.30166');  set_param([mdl '/b1_i'], 'Gain', '-0.28328');
out_ = sim(mdl);  g8.step65 = g8_step(out_, 0.002, 5, 7);  r = g8.step65;
fprintf('6.5 kHz: the current passes 90 %% of the step after %d samples, overshoot %.0f %%, within 2 %% after %.2f ms\n', r.n90, r.over, r.settle);
set_param([mdl '/b0_i'], 'Gain', '0.18346');  set_param([mdl '/b1_i'], 'Gain', '-0.17650');

%% Step 6: the meter, and the first run on AC
mx = 1950;
add_block(FR, [mdl '/M_v'], 'GotoTag', 'vac', 'Position', pos(mx, 88, 50, 24));
add_block(FR, [mdl '/M_i'], 'GotoTag', 'i', 'Position', pos(mx, 168, 50, 24));
add_block(SW, [mdl '/sin_1'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50', 'Position', pos(mx + 5, 235, 40, 30));
add_block(SW, [mdl '/cos_1'], 'Amplitude', 'sqrt(2)', 'Frequency', '2*pi*50', 'Phase', 'pi/2', 'Position', pos(mx + 5, 300, 40, 30));
nm = {'p', 'v_sq', 'i_sq', 'x_sin', 'x_cos'};
for k = 1:5, add_block(X, [mdl '/' nm{k}], 'Position', pos(mx + 140, 10 + 70*k, 30, 40)); end
add_block(MX, [mdl '/five'], 'Inputs', '5', 'Position', pos(mx + 215, 80, 6, 320));
add_block('simulink/Continuous/Integrator', [mdl '/Area'], 'Position', pos(mx + 250, 225, 30, 30));
add_block(ZH, [mdl '/each_cycle'], 'SampleTime', '0.02', 'Position', pos(mx + 310, 223, 40, 34));
add_block(UD, [mdl '/cycle_before'], 'SampleTime', '0.02', 'Position', pos(mx + 380, 280, 40, 34));
add_block(A,  [mdl '/one_cycle'], 'Inputs', '+-', 'Position', pos(mx + 450, 220, 20, 90));
add_block(G,  [mdl '/by_Tl'], 'Gain', '50', 'Position', pos(mx + 495, 250, 40, 30));
add_block(DX, [mdl '/means'], 'Outputs', '5', 'Position', pos(mx + 565, 80, 6, 370));
rx = mx + 620;
SQ = 'simulink/Math Operations/Sqrt';
add_block(SQ, [mdl '/V_rms'], 'Position', pos(rx, 180, 30, 30));
add_block(SQ, [mdl '/I_rms'], 'Position', pos(rx, 250, 30, 30));
add_block(X,  [mdl '/S'], 'Position', pos(rx + 80, 200, 30, 50));
add_block(X,  [mdl '/PF'], 'Inputs', '*/', 'Position', pos(rx + 170, 125, 30, 50));
add_block(X,  [mdl '/a_sq'], 'Position', pos(rx, 330, 30, 40));
add_block(X,  [mdl '/b_sq'], 'Position', pos(rx, 400, 30, 40));
add_block(A,  [mdl '/I1_sq'], 'Inputs', '++', 'Position', pos(rx + 80, 340, 20, 90));
add_block(A,  [mdl '/rest_sq'], 'Inputs', '+-', 'Position', pos(rx + 140, 300, 20, 80));
add_block(X,  [mdl '/share'], 'Inputs', '*/', 'Position', pos(rx + 200, 330, 30, 60));
add_block(SQ, [mdl '/root'], 'Position', pos(rx + 260, 345, 30, 30));
add_block(G,  [mdl '/THD'], 'Gain', '100', 'Position', pos(rx + 315, 345, 40, 30));
show = {'P', 'means', 70;  'PF', 'PF', 135;  'I', 'I_rms', 250;  'THD', 'THD', 345};
for k = 1:4, add_block(DS, [mdl '/Show_' show{k,1}], 'Position', pos(rx + 410, show{k,3}, 90, 30)); end
c = {'M_v/1','p/1'; 'M_i/1','p/2'; 'M_v/1','v_sq/1'; 'M_v/1','v_sq/2'; 'M_i/1','i_sq/1'; 'M_i/1','i_sq/2'; 'M_i/1','x_sin/1'; 'sin_1/1','x_sin/2'; ...
     'M_i/1','x_cos/1'; 'cos_1/1','x_cos/2'; 'p/1','five/1'; 'v_sq/1','five/2'; 'i_sq/1','five/3'; 'x_sin/1','five/4'; 'x_cos/1','five/5'; ...
     'five/1','Area/1'; 'Area/1','each_cycle/1'; 'each_cycle/1','one_cycle/1'; 'each_cycle/1','cycle_before/1'; 'cycle_before/1','one_cycle/2'; ...
     'one_cycle/1','by_Tl/1'; 'by_Tl/1','means/1'; 'means/1','Show_P/1'; 'means/1','PF/1'; 'means/2','V_rms/1'; 'means/3','I_rms/1'; 'I_rms/1','Show_I/1'; ...
     'V_rms/1','S/1'; 'I_rms/1','S/2'; 'S/1','PF/2'; 'PF/1','Show_PF/1'; 'means/4','a_sq/1'; 'means/4','a_sq/2'; 'means/5','b_sq/1'; 'means/5','b_sq/2'; ...
     'a_sq/1','I1_sq/1'; 'b_sq/1','I1_sq/2'; 'means/3','rest_sq/1'; 'I1_sq/1','rest_sq/2'; 'rest_sq/1','share/1'; 'I1_sq/1','share/2'; ...
     'share/1','root/1'; 'root/1','THD/1'; 'THD/1','Show_THD/1'};
for k = 1:size(c, 1), wire(c{k,1}, c{k,2}); end
for k = 1:4, set_param(ph(show{k,2}, 1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', ['m_' show{k,1}]); end
% the current command follows the rectified mains: a fixed gain instead of the step
delete_line(mdl, 'i_test/1', 'e_i/1');  delete_block([mdl '/i_test']);
add_block(FR, [mdl '/In_v2'], 'GotoTag', 'v_adc', 'Position', pos(560, cy - 82, 50, 24));
add_block(G,  [mdl '/g_fixed'], 'Gain', '0.354', 'Position', pos(640, cy - 85, 50, 30));
wire('In_v2/1', 'g_fixed/1');  wire('g_fixed/1', 'e_i/1');
last = @(o, n) o.logsout.getElement(n).Values.Data(end);                % what a display shows at the end
say  = @(o) fprintf('Show_P %.1f W, Show_I %.3f A, Show_PF %.4f, Show_THD %.2f %%\n', last(o, 'm_P'), last(o, 'm_I'), last(o, 'm_PF'), last(o, 'm_THD'));
bus  = @(r) fprintf('Bus %.1f V on average, %.1f to %.1f V in the last line cycle, highest choke current %.2f A\n', r.vomean, r.vmin, r.vmax, r.iLmax);
set_param([mdl '/Mains'], 'Amplitude', '230*sqrt(2)', 'Frequency', '2*pi*50', 'Phase', '0');  set_param([mdl '/one_period'], 'InitialCondition', '0.95');
set_param(mdl, 'StopTime', '0.04');
out = sim(mdl);  say(out);  g8.fixed = g8_numbers(out);  bus(g8.fixed);

%% Step 7: blocks 4 and 5, the voltage loop, the notch filter and the multiplier
vy = 900;  QZ = 'simulink/Discontinuities/Quantizer';
delete_line(mdl, 'In_v2/1', 'g_fixed/1');  delete_line(mdl, 'g_fixed/1', 'e_i/1');  delete_block([mdl '/g_fixed']);  delete_block([mdl '/In_v2']);
add_block(FR, [mdl '/In_iref'], 'GotoTag', 'i_ref', 'Position', pos(680, cy - 1, 60, 24));
add_block(K,  [mdl '/V_ref'], 'Value', '2.64', 'Position', pos(280, vy - 25, 50, 30));
add_block(FR, [mdl '/In_vo2'], 'GotoTag', 'vo_adc', 'Position', pos(40, vy + 48, 60, 24));
add_block(ZH, [mdl '/slow_vo'], 'SampleTime', '10/65e3', 'Position', pos(130, vy + 43, 40, 34));
add_block('simulink/Discrete/Discrete Filter', [mdl '/Notch'], 'Numerator', '[0.953965 -1.899022 0.953965]', 'Denominator', '[1 -1.899022 0.907930]', ...
    'InitialStates', '2.64/0.008908', 'SampleTime', '10/65e3', 'Position', pos(200, vy + 35, 130, 50));
add_block(A,  [mdl '/e_v'], 'Inputs', '+-', 'Position', pos(390, vy - 20, 20, 90));
add_block(G,  [mdl '/b0_v'], 'Gain', '7.2809', 'Position', pos(490, vy - 45, 60, 30));
add_block(UD, [mdl '/e_v_old'], 'SampleTime', '10/65e3', 'Position', pos(440, vy + 40, 34, 30));
add_block(G,  [mdl '/b1_v'], 'Gain', '-7.2598', 'Position', pos(490, vy + 40, 60, 30));
add_block(A,  [mdl '/y_v'], 'Inputs', '+++', 'Position', pos(580, vy - 35, 20, 110));
add_block(QZ, [mdl '/bits_v'], 'QuantizationInterval', '2^-24', 'Position', pos(620, vy + 6, 30, 28));
add_block(SAT, [mdl '/Vc'], 'UpperLimit', '2.3', 'LowerLimit', '0', 'Position', pos(670, vy + 5, 30, 30));
add_block(UD, [mdl '/y_v_old'], 'SampleTime', '10/65e3', 'InitialCondition', '2.08', 'Orientation', 'left', 'Position', pos(620, vy + 90, 34, 30));
add_block(FR, [mdl '/In_v3'], 'GotoTag', 'v_adc', 'Position', pos(40, vy + 178, 60, 24));
add_block(ZH, [mdl '/slow_v'], 'SampleTime', '10/65e3', 'Position', pos(130, vy + 173, 40, 34));
add_block(X,  [mdl '/squared'], 'Position', pos(210, vy + 170, 30, 40));
add_block('simulink/Discrete/Discrete FIR Filter', [mdl '/V_rms_sq'], 'Coefficients', 'ones(1,65)/65', 'InitialStates', '(230*3.3/450)^2', 'SampleTime', '10/65e3', 'Position', pos(280, vy + 165, 110, 50));
add_block(SAT, [mdl '/not_0'], 'UpperLimit', '10', 'LowerLimit', '0.15', 'Position', pos(560, vy + 175, 30, 30));
add_block(FR, [mdl '/In_v4'], 'GotoTag', 'v_adc', 'Position', pos(740, vy + 58, 60, 24));
add_block(X,  [mdl '/shape'], 'Inputs', '**/', 'Position', pos(870, vy + 5, 30, 90));
add_block(G,  [mdl '/K_mul'], 'Gain', '0.484', 'Position', pos(930, vy + 35, 50, 30));
add_block(SAT, [mdl '/i_ref'], 'UpperLimit', '2.64', 'LowerLimit', '0', 'Position', pos(1010, vy + 35, 30, 30));
add_block(GO, [mdl '/To_iref'], 'GotoTag', 'i_ref', 'Position', pos(1080, vy + 38, 60, 24));
c = {'In_vo2/1','slow_vo/1'; 'slow_vo/1','Notch/1'; 'V_ref/1','e_v/1'; 'Notch/1','e_v/2'; 'e_v/1','b0_v/1'; 'e_v/1','e_v_old/1'; 'e_v_old/1','b1_v/1'; ...
     'b0_v/1','y_v/1'; 'b1_v/1','y_v/2'; 'y_v/1','bits_v/1'; 'bits_v/1','Vc/1'; 'Vc/1','y_v_old/1'; 'y_v_old/1','y_v/3'; ...
     'In_v3/1','slow_v/1'; 'slow_v/1','squared/1'; 'slow_v/1','squared/2'; 'squared/1','V_rms_sq/1'; 'V_rms_sq/1','not_0/1'; ...
     'Vc/1','shape/1'; 'In_v4/1','shape/2'; 'not_0/1','shape/3'; 'shape/1','K_mul/1'; 'K_mul/1','i_ref/1'; 'i_ref/1','To_iref/1'; 'In_iref/1','e_i/1'};
for k = 1:size(c, 1), wire(c{k,1}, c{k,2}); end
logs('Vc', 'vc');  logs('i_ref', 'iref');  logs('V_ref', 'vref');
set_param(mdl, 'StopTime', '0.06');
out = sim(mdl);  say(out);  g8.ac{2} = g8_numbers(out);  r = g8.ac{2};  bus(r);
fprintf('Vc %.2f V. Second method: PF %.4f, THD up to n = 40 %.2f %%, highest share of a class A limit %.0f %% (n = %d)\n', last(out, 'vc'), r.PF2, r.THD, r.worst, r.nworst);

%% Step 8: experiments: mains voltage, load, and what each part of the software does
row  = @(o) round([last(o, 'm_P'), last(o, 'm_I')*1000, last(o, 'm_PF')*1000, last(o, 'm_THD')*100])./[1 1000 1000 100];
line_v = @(U) cellfun(@(b, p, v) set_param([mdl '/' b], p, v), {'Mains', 'V_rms_sq'}, {'Amplitude', 'InitialStates'}, {sprintf('%d*sqrt(2)', U), sprintf('(%d*3.3/450)^2', U)});
vac = [85 230 265];  ta = zeros(3, 6);
for k = 1:3
    if k == 2, out_ = out;  r = g8.ac{2};  else, line_v(vac(k));  out_ = sim(mdl);  r = g8_numbers(out_);  g8.ac{k} = r; end
    ta(k, :) = [vac(k), row(out_), round(r.iLmax, 2)];
end
fprintf('85 V: THD up to n = 40 %.2f %%\n', g8.ac{1}.THD);
line_v(85);  set_param([mdl '/D_ff'], 'UpperLimit', '0.98');  set_param([mdl '/d'], 'UpperLimit', '0.98');
out_ = sim(mdl);  fprintf('85 V, duty limit 0.98: ');  say(out_);  g8.d98 = g8_numbers(out_);
set_param([mdl '/D_ff'], 'UpperLimit', '0.95');  set_param([mdl '/d'], 'UpperLimit', '0.95');
line_v(230);
disp(array2table(ta, 'VariableNames', {'V_ac', 'P_in', 'I_rms', 'PF', 'THD', 'Peak_iL'}));
pl = [1000 500 200];  tb = zeros(3, 5);
for k = 1:3
    if k == 1, out_ = out;  r = g8.ac{2};
    else, set_param([mdl '/R_load'], 'R', num2str(400^2/pl(k)));  set_param([mdl '/y_v_old'], 'InitialCondition', num2str(pl(k)/0.965/500));  out_ = sim(mdl);  r = g8_numbers(out_); end
    g8.load{k} = r;  tb(k, :) = [pl(k), row(out_)];
end
set_param([mdl '/R_load'], 'R', '160');  set_param([mdl '/y_v_old'], 'InitialCondition', '2.08');
disp(array2table(tb, 'VariableNames', {'P_out', 'P_in', 'I_rms', 'PF', 'THD'}));
% a) no notch filter
set_param([mdl '/Notch'], 'Numerator', '1', 'Denominator', '1', 'InitialStates', '0');
out_ = sim(mdl);  fprintf('No notch filter: ');  say(out_);  g8.nonotch = g8_numbers(out_);  fprintf('Third harmonic %.1f %%, with the filter %.1f %%\n', g8.nonotch.H3, g8.ac{2}.H3);
set_param([mdl '/Notch'], 'Numerator', '[0.953965 -1.899022 0.953965]', 'Denominator', '[1 -1.899022 0.907930]', 'InitialStates', '2.64/0.008908');
% b) no duty feed-forward
set_param([mdl '/one'], 'Value', '0');  set_param([mdl '/by_H'], 'Gain', '0');  set_param([mdl '/d_fb'], 'UpperLimit', '0.95', 'LowerLimit', '-0.95');
out_ = sim(mdl);  fprintf('No duty feed-forward: ');  say(out_);  g8.noff = g8_numbers(out_);
set_param([mdl '/one'], 'Value', '1');  set_param([mdl '/by_H'], 'Gain', '0.9');  set_param([mdl '/d_fb'], 'UpperLimit', '0.3', 'LowerLimit', '-0.3');
% c) current loop with 6.5 kHz
set_param([mdl '/b0_i'], 'Gain', '0.30166');  set_param([mdl '/b1_i'], 'Gain', '-0.28328');
out_ = sim(mdl);  fprintf('Current loop 6.5 kHz: ');  say(out_);  g8.fast = g8_numbers(out_);  bus(g8.fast);
set_param([mdl '/b0_i'], 'Gain', '0.18346');  set_param([mdl '/b1_i'], 'Gain', '-0.17650');

%% Step 9: numbers with a limited number of bits
qb = [24 12 8];  td = zeros(3, 5);
set_param([mdl '/y_v_old'], 'InitialCondition', '1.9');  set_param(mdl, 'StopTime', '0.08');         % a wrong start value, so the loop has work to do
for k = 1:3
    n = qb(k);  set_param([mdl '/bits_v'], 'QuantizationInterval', sprintf('2^-%d', n));  set_param([mdl '/bits_i'], 'QuantizationInterval', sprintf('2^-%d', n + 3*(k > 1)));
    if k > 1, set_param([mdl '/b0_v'], 'Gain', sprintf('%d/2^%d', round(7.2809*2^n), n));  set_param([mdl '/b1_v'], 'Gain', sprintf('%d/2^%d', round(-7.2598*2^n), n)); end
    out_ = sim(mdl);  r = g8_numbers(out_);
    g8.bits{k} = r;  x = row(out_);  td(k, :) = [n, x(1), x(3:4), round(r.vomean, 1)];
end
disp(array2table(td, 'VariableNames', {'Bits', 'P_in', 'PF', 'THD', 'Bus'}));
set_param([mdl '/bits_v'], 'QuantizationInterval', '2^-24');  set_param([mdl '/bits_i'], 'QuantizationInterval', '2^-24');
set_param([mdl '/b0_v'], 'Gain', '7.2809');  set_param([mdl '/b1_v'], 'Gain', '-7.2598');  set_param([mdl '/y_v_old'], 'InitialCondition', '2.08');  set_param(mdl, 'StopTime', '0.06');

%% Step 10: the supervisor: IDLE, SOFT_START, RUN and FAULT_LATCH
sy = 1260;  LG = 'simulink/Logic and Bit Operations/Logical Operator';
add_block(FR, [mdl '/In_v5'], 'GotoTag', 'v_sq', 'Position', pos(40, sy + 3, 60, 24));
add_block(RL, [mdl '/line_on'], 'OnSwitchValue', '0.3442', 'OffSwitchValue', '0.3025', 'Position', pos(140, sy, 40, 30));
add_block(RL, [mdl '/line_not_high'], 'OnSwitchValue', '4.067', 'OffSwitchValue', '3.92', 'OnOutputValue', '0', 'OffOutputValue', '1', 'Position', pos(140, sy + 50, 40, 30));
add_block(LG, [mdl '/line_valid'], 'Operator', 'AND', 'Position', pos(230, sy + 5, 34, 70));
add_block(FR, [mdl '/In_vo3'], 'GotoTag', 'vo_adc', 'Position', pos(40, sy + 128, 60, 24));
add_block(RL, [mdl '/bus_ready'], 'OnSwitchValue', '2.376', 'OffSwitchValue', '0.1', 'Position', pos(140, sy + 100, 40, 30));
add_block(RL, [mdl '/OVP'], 'OnSwitchValue', '2.838', 'OffSwitchValue', '2.64', 'Position', pos(140, sy + 150, 40, 30));
add_block(FR, [mdl '/In_i2'], 'GotoTag', 'i_adc', 'Position', pos(40, sy + 203, 60, 24));
add_block(RL, [mdl '/OCP'], 'OnSwitchValue', '2.904', 'OffSwitchValue', '2.64', 'Position', pos(140, sy + 200, 40, 30));
add_block(LG, [mdl '/line_lost'], 'Operator', 'NOT', 'Position', pos(140, sy + 262, 34, 30));
add_block(LG, [mdl '/UVLO'], 'Operator', 'AND', 'Position', pos(290, sy + 265, 34, 50));
add_block(LG, [mdl '/not_run'], 'Operator', 'NOT', 'Position', pos(140, sy + 345, 34, 30));
add_block(LG, [mdl '/in_soft'], 'Operator', 'AND', 'Position', pos(230, sy + 335, 34, 50));
add_block('simulink/Discrete/Discrete-Time Integrator', [mdl '/soft_time'], 'SampleTime', '1/65e3', 'Position', pos(350, sy + 340, 40, 40));
add_block(RL, [mdl '/too_long'], 'OnSwitchValue', '0.3', 'OffSwitchValue', '0.3', 'Position', pos(420, sy + 345, 40, 30));
add_block('simulink/Sources/Pulse Generator', [mdl '/Reset'], 'Period', '100', 'PulseWidth', '0.001', 'PhaseDelay', '50', 'Position', pos(290, sy + 420, 40, 30));
add_block(LG, [mdl '/no_reset'], 'Operator', 'NOT', 'Position', pos(375, sy + 420, 34, 30));
add_block(LG, [mdl '/keep_fault'], 'Operator', 'AND', 'Position', pos(455, sy + 405, 34, 50));
add_block(LG, [mdl '/FAULT'], 'Operator', 'OR', 'Inputs', '5', 'Position', pos(540, sy + 150, 40, 130));
add_block(UD, [mdl '/fault_old'], 'SampleTime', '1/65e3', 'Orientation', 'left', 'Position', pos(540, sy + 395, 34, 30));
add_block(LG, [mdl '/no_fault'], 'Operator', 'NOT', 'Position', pos(620, sy + 200, 34, 30));
add_block(LG, [mdl '/start'], 'Operator', 'OR', 'Position', pos(620, sy + 10, 34, 50));
add_block(LG, [mdl '/ON'], 'Operator', 'AND', 'Position', pos(710, sy + 20, 34, 50));
add_block(UD, [mdl '/on_old'], 'SampleTime', '1/65e3', 'InitialCondition', '1', 'Orientation', 'left', 'Position', pos(660, sy + 85, 34, 30));
add_block(LG, [mdl '/ready'], 'Operator', 'OR', 'Position', pos(790, sy + 110, 34, 50));
add_block(LG, [mdl '/RUN'], 'Operator', 'AND', 'Position', pos(870, sy + 90, 34, 50));
add_block(UD, [mdl '/run_old'], 'SampleTime', '1/65e3', 'InitialCondition', '1', 'Orientation', 'left', 'Position', pos(830, sy + 185, 34, 30));
add_block(G,  [mdl '/three_times'], 'Gain', '3', 'Position', pos(870, sy + 255, 40, 30));
DT = 'simulink/Signal Attributes/Data Type Conversion';
add_block(DT, [mdl '/on_num'], 'OutDataTypeStr', 'double', 'Position', pos(790, sy + 15, 60, 30));
add_block(DT, [mdl '/run_num'], 'OutDataTypeStr', 'double', 'Position', pos(930 - 10, sy + 70, 50, 26));
add_block(DT, [mdl '/fault_num'], 'OutDataTypeStr', 'double', 'Position', pos(790, sy + 255, 60, 30));
add_block(DT, [mdl '/soft_num'], 'OutDataTypeStr', 'double', 'Position', pos(280, sy + 345, 50, 30));
add_block(A,  [mdl '/state'], 'Inputs', '+++', 'Position', pos(980, sy + 20, 20, 130));
add_block(DS, [mdl '/Show_state'], 'Position', pos(1050, sy + 70, 70, 30));
add_block(GO, [mdl '/To_on'], 'GotoTag', 'on', 'Position', pos(980, sy - 32, 50, 24));
add_block(GO, [mdl '/To_v_sq'], 'GotoTag', 'v_sq', 'Position', pos(560, vy + 238, 60, 24));
c = {'V_rms_sq/1','To_v_sq/1'; 'In_v5/1','line_on/1'; 'In_v5/1','line_not_high/1'; 'line_on/1','line_valid/1'; 'line_not_high/1','line_valid/2'; ...
     'In_vo3/1','bus_ready/1'; 'In_vo3/1','OVP/1'; 'In_i2/1','OCP/1'; 'line_on/1','line_lost/1'; 'line_lost/1','UVLO/1'; 'on_old/1','UVLO/2'; ...
     'run_old/1','not_run/1'; 'on_old/1','in_soft/1'; 'not_run/1','in_soft/2'; 'in_soft/1','soft_num/1'; 'soft_num/1','soft_time/1'; 'soft_time/1','too_long/1'; ...
     'Reset/1','no_reset/1'; 'fault_old/1','keep_fault/1'; 'no_reset/1','keep_fault/2'; 'OVP/1','FAULT/1'; 'OCP/1','FAULT/2'; 'UVLO/1','FAULT/3'; ...
     'too_long/1','FAULT/4'; 'keep_fault/1','FAULT/5'; 'FAULT/1','fault_old/1'; 'FAULT/1','no_fault/1'; 'line_valid/1','start/1'; 'on_old/1','start/2'; ...
     'start/1','ON/1'; 'no_fault/1','ON/2'; 'ON/1','on_old/1'; 'on_old/1','on_num/1'; 'on_num/1','To_on/1'; 'bus_ready/1','ready/1'; 'run_old/1','ready/2'; 'ON/1','RUN/1'; 'ready/1','RUN/2'; ...
     'RUN/1','run_old/1'; 'on_num/1','state/1'; 'RUN/1','run_num/1'; 'run_num/1','state/2'; 'FAULT/1','fault_num/1'; 'fault_num/1','three_times/1'; 'three_times/1','state/3'; 'state/1','Show_state/1'};
for k = 1:size(c, 1), wire(c{k,1}, c{k,2}); end
logs('state', 'state');
% the supervisor acts: soft start of the reference, both PI controllers held at zero, gate off
delete_line(mdl, 'V_ref/1', 'e_v/1');  delete_line(mdl, 'Vc/1', 'shape/1');  delete_line(mdl, 'Vc/1', 'y_v_old/1');
delete_line(mdl, 'used/1', 'y_i_old/1');  delete_line(mdl, 'PWM/1', 'To_q/1');  delete_line(mdl, 'one_period/1', 'compare/1');
set_param([mdl '/V_ref'], 'Position', pos(40, vy - 120, 50, 30));
add_block(FR, [mdl '/On_1'], 'GotoTag', 'on', 'Position', pos(40, vy - 72, 50, 24));
add_block('simulink/Signal Routing/Switch', [mdl '/which_ref'], 'Threshold', '0.5', 'Criteria', 'u2 > Threshold', 'Position', pos(200, vy - 100, 40, 80));
add_block('simulink/Discontinuities/Rate Limiter', [mdl '/ramp'], 'RisingSlewLimit', '4.95', 'FallingSlewLimit', '-1e6', 'InitialCondition', '2.64', 'Position', pos(270, vy - 75, 40, 30));
add_block(ZH, [mdl '/slow_ref'], 'SampleTime', '10/65e3', 'Position', pos(335, vy - 77, 34, 34));
add_block(X,  [mdl '/hold_v'], 'Position', pos(770, vy - 5, 30, 40));
add_block(FR, [mdl '/On_2'], 'GotoTag', 'on', 'Position', pos(690, vy - 42, 50, 24));
add_block(X,  [mdl '/hold_i'], 'Orientation', 'left', 'Position', pos(1030, cy + 92, 30, 40));
add_block(FR, [mdl '/On_3'], 'GotoTag', 'on', 'Orientation', 'left', 'Position', pos(1090, cy + 215, 50, 24));
add_block(X,  [mdl '/d_on'], 'Position', pos(1335, cy - 5, 30, 40));
add_block(FR, [mdl '/On_4'], 'GotoTag', 'on', 'Position', pos(1250, cy - 42, 50, 24));
add_block(X,  [mdl '/gate'], 'Position', pos(1525, cy + 45, 30, 50));
add_block(FR, [mdl '/On_5'], 'GotoTag', 'on', 'Position', pos(1445, cy + 8, 50, 24));
add_block(DS, [mdl '/Show_d'], 'Position', pos(1445, cy - 45, 70, 26));
add_block(DS, [mdl '/Show_Vc'], 'Position', pos(870, vy - 40, 70, 26));
c = {'V_ref/1','which_ref/1'; 'On_1/1','which_ref/2'; 'slow_vo/1','which_ref/3'; 'which_ref/1','ramp/1'; 'ramp/1','slow_ref/1'; 'slow_ref/1','e_v/1'; ...
     'Vc/1','hold_v/2'; 'On_2/1','hold_v/1'; 'hold_v/1','y_v_old/1'; 'hold_v/1','shape/1'; 'hold_v/1','Show_Vc/1'; 'used/1','hold_i/1'; 'On_3/1','hold_i/2'; ...
     'hold_i/1','y_i_old/1'; 'one_period/1','d_on/2'; 'On_4/1','d_on/1'; 'd_on/1','compare/1'; 'd_on/1','Show_d/1'; ...
     'PWM/1','gate/2'; 'On_5/1','gate/1'; 'gate/1','To_q/1'};
for k = 1:size(c, 1), wire(c{k,1}, c{k,2}); end
set_param(ph('V_ref', 1), 'DataLogging', 'off');  logs('slow_ref', 'vref');
set_param(ph('Vc', 1), 'DataLogging', 'off');  logs('hold_v', 'vc');  set_param(ph('d', 1), 'DataLogging', 'off');  logs('d_on', 'd');
% a) start-up with half load: the bus is charged to 325 V, the software starts in IDLE
cold = @(q) cellfun(@(b, p, v) set_param([mdl '/' b], p, v{1 + q}), {'C_bus', 'R_load', 'on_old', 'run_old', 'V_rms_sq', 'y_v_old', 'ramp', 'Notch'}, ...
    {'vc', 'R', 'InitialCondition', 'InitialCondition', 'InitialStates', 'InitialCondition', 'InitialCondition', 'InitialStates'}, ...
    {{'400', '325'}, {'160', '320'}, {'1', '0'}, {'1', '0'}, {'(230*3.3/450)^2', '0'}, {'2.08', '0'}, {'2.64', '2.145'}, {'2.64/0.008908', '2.145/0.008908'}});
cold(1);  set_param(mdl, 'StopTime', '0.16');
out_ = sim(mdl);  r = g8_numbers(out_);  g8.start = r;
fprintf('Start-up: SOFT_START after %.1f ms, RUN after %.1f ms, highest bus %.1f V, highest choke current %.1f A, state at the end %d\n', r.tstate(1), r.tstate(2), r.vomax, r.iLtop, last(out_, 'state'));
cold(0);
% b) over-current: the limit is set to 6 A for this test
set_param([mdl '/OCP'], 'OnSwitchValue', '0.792', 'OffSwitchValue', '0.5');  set_param(mdl, 'StopTime', '0.01');
out_ = sim(mdl);  r = g8_numbers(out_);  g8.ocp = r;
fprintf('Over-current test at 6 A: FAULT_LATCH after %.2f ms, highest choke current %.2f A, state at the end %d\n', r.tstate(3), r.iLtop, last(out_, 'state'));
set_param([mdl '/Reset'], 'PhaseDelay', '0.005');  out_ = sim(mdl);  r = g8_numbers(out_);  g8.reset = r;
fprintf('The same with a reset at 5 ms: state at the end %d\n', last(out_, 'state'));
set_param([mdl '/Reset'], 'PhaseDelay', '50');
set_param([mdl '/OCP'], 'OnSwitchValue', '2.904', 'OffSwitchValue', '2.64');

%% Step 11: checkpoint 3: the closed loop on AC with load and line transients
ST = 'simulink/Sources/Step';
delete_line(mdl, 'Mains/1', 'S2PS_v/1');  delete_line(mdl, 'Mains/1', 'To_vac/1');
set_param([mdl '/Mains'], 'Position', pos(300, 425, 40, 34));
add_block(ST, [mdl '/Line_step'], 'Time', '10', 'Before', '1', 'After', '0.5', 'SampleTime', '0', 'Orientation', 'left', 'Position', pos(305, 480, 30, 30));
add_block(X,  [mdl '/v_line'], 'Orientation', 'left', 'Position', pos(220, 435, 30, 50));
set_param([mdl '/To_vac'], 'Position', pos(120, 478, 50, 24));  set_param([mdl '/S2PS_v'], 'Position', pos(150, 200, 20, 20));
wire('Mains/1', 'v_line/1');  wire('Line_step/1', 'v_line/2');  wire('v_line/1', 'S2PS_v/1');  wire('v_line/1', 'To_vac/1');
set_param(ph('Mains', 1), 'DataLogging', 'off');  logs('v_line', 'vac');
set_param([mdl '/R_load'], 'R', '320');
add_block('ee_lib/Switches & Breakers/SPST Switch', [mdl '/S_load'], 'Orientation', 'down', 'Position', pos(1420, 90, 40, 40), 'Threshold', '0.5');
add_block(RES, [mdl '/R_step'], 'Orientation', 'down', 'Position', pos(1450, 200, 20, 40), 'R', '320');
add_block(S2P, [mdl '/S2PS_s'], 'Position', pos(1370, 30, 20, 20));
add_block(ST, [mdl '/Load_step'], 'Time', '10', 'Before', '1', 'After', '0', 'SampleTime', '0', 'Position', pos(1300, 25, 30, 30));
wire('Load_step/1', 'S2PS_s/1');  wire('S2PS_s/RConn 1', 'S_load/LConn 1');  wire('V_bus/LConn 1', 'S_load/LConn 2');  wire('S_load/RConn 1', 'R_step/LConn 1');  wire('R_step/RConn 1', 'V_bus/RConn 2');
tr = @(name, r, o) fprintf('%s: bus %.1f to %.1f V, highest choke current %.1f A, state at the end %d\n', name, r.vomin, r.vomax, r.iLtop, last(o, 'state'));
set_param(mdl, 'StopTime', '0.08');
set_param([mdl '/Load_step'], 'Time', '0.02');
out_ = sim(mdl);  r = g8_numbers(out_);  g8.down = r;  tr('Load 1000 W to 500 W', r, out_);
set_param([mdl '/Load_step'], 'Before', '0', 'After', '1');  set_param([mdl '/y_v_old'], 'InitialCondition', '1.03');
out_ = sim(mdl);  r = g8_numbers(out_);  g8.up = r;  tr('Load 500 W to 1000 W', r, out_);
set_param([mdl '/Load_step'], 'Before', '1', 'After', '0', 'Time', '10');  set_param([mdl '/y_v_old'], 'InitialCondition', '2.08');
set_param([mdl '/Line_step'], 'Time', '0.02');
out_ = sim(mdl);  r = g8_numbers(out_);  g8.sag = r;  tr('Mains 230 V to 115 V', r, out_);
set_param([mdl '/Line_step'], 'After', '60/230');
out_ = sim(mdl);  r = g8_numbers(out_);  g8.brown = r;  tr('Mains 230 V to 60 V', r, out_);
fprintf('FAULT_LATCH %.1f ms after the brownout began\n', r.tstate(3) - 20);
set_param([mdl '/Line_step'], 'Time', '10', 'After', '0.5');
% almost the whole load disappears
set_param([mdl '/R_load'], 'R', '3200');  set_param([mdl '/R_step'], 'R', '168.4');  set_param([mdl '/Load_step'], 'Time', '0.02');
out_ = sim(mdl);  r = g8_numbers(out_);  g8.dump = r;  tr('Load 1000 W to 50 W', r, out_);
set_param([mdl '/OVP'], 'OnSwitchValue', '2.772');                       % the limit is set to 420 V for this test
out_ = sim(mdl);  r = g8_numbers(out_);  g8.ovp = r;  tr('The same with the limit at 420 V', r, out_);
fprintf('FAULT_LATCH %.1f ms after the load was lost\n', r.tstate(3) - 20);
set_param([mdl '/OVP'], 'OnSwitchValue', '2.838');
set_param([mdl '/R_load'], 'R', '320');  set_param([mdl '/R_step'], 'R', '320');  set_param([mdl '/Load_step'], 'Time', '10');

%% Step 12: your own block with a mask: the digital controller
delete_line(mdl, 'numbers/1', 'Show_v_adc/1');  delete_line(mdl, 'numbers/2', 'Show_i_adc/1');  delete_line(mdl, 'numbers/3', 'Show_vo_adc/1');
for k = {'Show_v_adc', 'Show_i_adc', 'Show_vo_adc'}, delete_block([mdl '/' k{1}]); end
all_ = find_system(mdl, 'SearchDepth', 1, 'Type', 'block');  keep = false(size(all_));
for k = 1:numel(all_)                            % by mouse: a selection box around everything below the circuit
    q = get_param(all_{k}, 'Position');  keep(k) = q(2) > 512 && q(1) < 1650;
end
keep = keep & ~ismember(all_, strcat([mdl '/'], {'A_v', 'A_iL', 'A_vo', 'To_q', 'Show_d', 'Show_Vc', 'Show_state'}));
h = cellfun(@(b) get_param(b, 'Handle'), all_(keep));
Simulink.BlockDiagram.createSubsystem(h);        % same as selecting them and pressing Ctrl+G
set_param([mdl '/Subsystem'], 'Name', 'Digital_Controller', 'Position', pos(560, cy, 200, 170));
ctl = [mdl '/Digital_Controller'];
from = {'three/1', 'v'; 'three/2', 'iL'; 'three/3', 'vo'};                 % name every port after what is connected inside
for p = find_system(ctl, 'SearchDepth', 1, 'BlockType', 'Inport').'
    q = get_param(p{1}, 'PortConnectivity');  set_param(p{1}, 'Name', from{q(1).DstPort + 1, 2});
end
to = {'gate', 'q'; 'd_on', 'd_out'; 'hold_v', 'Vc_out'; 'state', 'state_out'};
for p = find_system(ctl, 'SearchDepth', 1, 'BlockType', 'Outport').'
    q = get_param(p{1}, 'PortConnectivity');  s = get_param(q(1).SrcBlock, 'Name');  set_param(p{1}, 'Name', to{strcmp(to(:, 1), s), 2});
end
near = {'Show_d', 8, 26; 'To_q', 51, 24; 'Show_Vc', 93, 26; 'Show_state', 135, 26};          % move the four targets next to the block
for k = 1:4, set_param([mdl '/' near{k,1}], 'Position', pos(810, cy + near{k,2}, 70, near{k,3})); end
q = get_param(ctl, 'LineHandles');  Simulink.BlockDiagram.routeLine(q.Outport);  Simulink.BlockDiagram.routeLine(q.Inport);
for d_ = {'Inport', 'Outport'}
    p = find_system(ctl, 'SearchDepth', 1, 'BlockType', d_{1});
    fprintf('%s:', d_{1});  for k = 1:numel(p), fprintf(' %s=%s', get_param(p{k}, 'Port'), get_param(p{k}, 'Name')); end,  fprintf('\n');
end
m = Simulink.Mask.create(ctl);                   % same as Ctrl+M
m.addParameter('Type', 'edit', 'Name', 'V_set', 'Prompt', 'Bus voltage [V]', 'Value', '400');
m.addParameter('Type', 'edit', 'Name', 'V_ovp', 'Prompt', 'Over-voltage limit [V]', 'Value', '430');
m.addParameter('Type', 'edit', 'Name', 'I_ocp', 'Prompt', 'Over-current limit [A]', 'Value', '22');
set_param([ctl '/V_ref'], 'Value', 'V_set*0.0066');  set_param([ctl '/OVP'], 'OnSwitchValue', 'V_ovp*0.0066');  set_param([ctl '/OCP'], 'OnSwitchValue', 'I_ocp*0.132');
set_param(mdl, 'StopTime', '0.06');
out_ = sim(mdl);  fprintf('Mask, 400 V: ');  say(out_);  bus(g8_numbers(out_));
set_param(ctl, 'V_set', '390');  set_param(mdl, 'StopTime', '0.08');  out_ = sim(mdl);  fprintf('Mask, 390 V: ');  say(out_);  bus(g8_numbers(out_));
set_param(ctl, 'V_set', '400');

%% Step 13: the same converter as equations, with a copy of your controller
ey = 1000;
add_block(ctl, [mdl '/Controller_e'], 'Position', pos(1010, ey - 10, 200, 170));
for b = find_system([mdl '/Controller_e'], 'LookUnderMasks', 'all', 'SearchDepth', 1, 'Type', 'block').'                % the copy must not record the same names
    q = get_param(b{1}, 'PortHandles');  for j = q.Outport, set_param(j, 'DataLogging', 'off'); end
end
add_block(FR, [mdl '/In_vac'], 'GotoTag', 'vac', 'Position', pos(40, ey + 3, 50, 24));
add_block('simulink/Math Operations/Abs', [mdl '/v_abs'], 'Position', pos(120, ey, 30, 30));
add_block(K,  [mdl '/two_Vf'], 'Value', '1.6', 'Position', pos(110, ey + 50, 50, 30));
add_block(G,  [mdl '/R_front'], 'Gain', '0.14', 'Position', pos(110, ey + 100, 50, 30));
add_block(A,  [mdl '/v_less'], 'Inputs', '+--', 'Position', pos(200, ey, 20, 130));
add_block(SAT, [mdl '/v_rect_e'], 'UpperLimit', '500', 'LowerLimit', '0', 'Position', pos(250, ey + 50, 30, 30));
add_block(FR, [mdl '/At_d1'], 'GotoTag', 'd_e', 'Position', pos(40, ey + 283, 50, 24));
add_block(FR, [mdl '/At_i1'], 'GotoTag', 'i_e', 'Position', pos(40, ey + 218, 50, 24));
add_block(FR, [mdl '/At_v1'], 'GotoTag', 'v_e', 'Position', pos(40, ey + 338, 50, 24));
add_block(X,  [mdl '/v_times_d'], 'Position', pos(130, ey + 295, 30, 50));
add_block('simulink/Math Operations/Bias', [mdl '/not_zero'], 'Bias', '1e-3', 'Position', pos(190, ey + 305, 40, 30));
add_block(G,  [mdl '/two_L_f'], 'Gain', '2*380e-6*65e3', 'Position', pos(130, ey + 215, 90, 30));
add_block(X,  [mdl '/on_and_off'], 'Inputs', '*/', 'Position', pos(270, ey + 220, 30, 110));
add_block(A,  [mdl '/off_dcm'], 'Inputs', '+-', 'Position', pos(340, ey + 260, 20, 60));
add_block(SAT, [mdl '/off_pos'], 'UpperLimit', '1', 'LowerLimit', '0', 'Position', pos(385, ey + 275, 30, 30));
add_block(K,  [mdl '/one_e'], 'Value', '1', 'Position', pos(270, ey + 370, 30, 30));
add_block(A,  [mdl '/off_ccm'], 'Inputs', '+-', 'Position', pos(340, ey + 365, 20, 60));
add_block('simulink/Math Operations/MinMax', [mdl '/d2'], 'Inputs', '2', 'Position', pos(450, ey + 290, 30, 90));
add_block(A,  [mdl '/d_total'], 'Inputs', '++', 'Position', pos(530, ey + 270, 20, 70));
add_block('simulink/Math Operations/Bias', [mdl '/not_zero_2'], 'Bias', '1e-6', 'Position', pos(580, ey + 290, 40, 30));
add_block(FR, [mdl '/At_v2'], 'GotoTag', 'v_e', 'Position', pos(560, ey + 193, 50, 24));
add_block(X,  [mdl '/v_on'], 'Position', pos(650, ey + 185, 30, 50));
add_block(FR, [mdl '/At_vo1'], 'GotoTag', 'vo_e', 'Position', pos(400, ey + 443, 50, 24));
add_block('simulink/Math Operations/Bias', [mdl '/plus_VD'], 'Bias', '1', 'Position', pos(480, ey + 440, 40, 30));
add_block(X,  [mdl '/v_off'], 'Position', pos(650, ey + 380, 30, 50));
add_block(FR, [mdl '/At_i2'], 'GotoTag', 'i_e', 'Position', pos(560, ey + 478, 50, 24));
add_block(G,  [mdl '/R_stage'], 'Gain', '0.12', 'Position', pos(640, ey + 475, 50, 30));
add_block(A,  [mdl '/v_L'], 'Inputs', '+--', 'Position', pos(730, ey + 190, 20, 310));
add_block(G,  [mdl '/by_L'], 'Gain', '1/380e-6', 'Position', pos(780, ey + 330, 60, 30));
add_block('simulink/Continuous/Integrator', [mdl '/i_choke'], 'LimitOutput', 'on', 'UpperSaturationLimit', '100', 'LowerSaturationLimit', '0', 'Position', pos(870, ey + 330, 30, 30));
add_block(GO, [mdl '/To_i_e'], 'GotoTag', 'i_e', 'Position', pos(950, ey + 333, 50, 24));
add_block(X,  [mdl '/i_sample'], 'Inputs', '*/', 'Position', pos(950, ey + 230, 30, 60));
add_block(X,  [mdl '/i_diode'], 'Position', pos(1050, ey + 250, 30, 60));
add_block(FR, [mdl '/At_d2'], 'GotoTag', 'd2_e', 'Position', pos(960, ey + 393, 50, 24));
add_block(ST, [mdl '/Load_step_e'], 'Time', '10', 'Before', '1', 'After', '0', 'SampleTime', '0', 'Position', pos(960, ey + 440, 30, 30));
add_block('simulink/Math Operations/Bias', [mdl '/one_more'], 'Bias', '1', 'Position', pos(1020, ey + 440, 40, 30));
add_block(FR, [mdl '/At_vo2'], 'GotoTag', 'vo_e', 'Position', pos(1010, ey + 493, 50, 24));
add_block(X,  [mdl '/half_loads'], 'Position', pos(1100, ey + 445, 30, 60));
add_block(G,  [mdl '/by_320'], 'Gain', '1/320', 'Position', pos(1155, ey + 460, 50, 30));
add_block(A,  [mdl '/i_C'], 'Inputs', '+-', 'Position', pos(1240, ey + 270, 20, 220));
add_block(G,  [mdl '/by_C'], 'Gain', '1/820e-6', 'Position', pos(1290, ey + 365, 60, 30));
add_block('simulink/Continuous/Integrator', [mdl '/V_o_e'], 'InitialCondition', '400', 'Position', pos(1385, ey + 365, 30, 30));
add_block(GO, [mdl '/To_vo_e'], 'GotoTag', 'vo_e', 'Position', pos(1450, ey + 368, 50, 24));
add_block(GO, [mdl '/To_v_e'], 'GotoTag', 'v_e', 'Position', pos(320, ey + 53, 50, 24));
add_block(GO, [mdl '/To_d2'], 'GotoTag', 'd2_e', 'Position', pos(530, ey + 370, 50, 24));
add_block(FR, [mdl '/C_v'], 'GotoTag', 'v_e', 'Position', pos(900, ey + 2, 50, 24));
add_block(FR, [mdl '/C_vo'], 'GotoTag', 'vo_e', 'Position', pos(900, ey + 122, 50, 24));
add_block('simulink/Sinks/Terminator', [mdl '/unused_q'], 'Position', pos(1270, ey, 20, 20));
add_block(GO, [mdl '/To_d_e'], 'GotoTag', 'd_e', 'Position', pos(1270, ey + 40, 50, 24));
add_block(DS, [mdl '/Show_Vc_e'], 'Position', pos(1270, ey + 85, 70, 26));
add_block(DS, [mdl '/Show_state_e'], 'Position', pos(1270, ey + 125, 70, 26));
port = @(n) get_param([mdl '/Digital_Controller/' n], 'Port');             % number of a port of the controller
c = {'In_vac/1','v_abs/1'; 'v_abs/1','v_less/1'; 'two_Vf/1','v_less/2'; 'R_front/1','v_less/3'; 'v_less/1','v_rect_e/1'; 'v_rect_e/1','To_v_e/1'; 'At_i1/1','R_front/1'; ...
     'At_i1/1','two_L_f/1'; 'At_d1/1','v_times_d/1'; 'At_v1/1','v_times_d/2'; 'v_times_d/1','not_zero/1'; 'two_L_f/1','on_and_off/1'; 'not_zero/1','on_and_off/2'; ...
     'on_and_off/1','off_dcm/1'; 'At_d1/1','off_dcm/2'; 'off_dcm/1','off_pos/1'; 'one_e/1','off_ccm/1'; 'At_d1/1','off_ccm/2'; 'off_pos/1','d2/1'; 'off_ccm/1','d2/2'; ...
     'At_d1/1','d_total/1'; 'd2/1','d_total/2'; 'd2/1','To_d2/1'; 'd_total/1','not_zero_2/1'; 'At_v2/1','v_on/1'; 'd_total/1','v_on/2'; 'd2/1','v_off/1'; 'At_vo1/1','plus_VD/1'; ...
     'plus_VD/1','v_off/2'; 'At_i2/1','R_stage/1'; 'v_on/1','v_L/1'; 'v_off/1','v_L/2'; 'R_stage/1','v_L/3'; 'v_L/1','by_L/1'; 'by_L/1','i_choke/1'; 'i_choke/1','To_i_e/1'; ...
     'i_choke/1','i_sample/1'; 'not_zero_2/1','i_sample/2'; 'i_sample/1','i_diode/1'; 'At_d2/1','i_diode/2'; 'i_diode/1','i_C/1'; 'Load_step_e/1','one_more/1'; ...
     'one_more/1','half_loads/1'; 'At_vo2/1','half_loads/2'; 'half_loads/1','by_320/1'; 'by_320/1','i_C/2'; 'i_C/1','by_C/1'; 'by_C/1','V_o_e/1'; 'V_o_e/1','To_vo_e/1'; ...
     'C_v/1',['Controller_e/' port('v')]; 'i_sample/1',['Controller_e/' port('iL')]; 'C_vo/1',['Controller_e/' port('vo')]; ...
     ['Controller_e/' port('q')],'unused_q/1'; ['Controller_e/' port('d_out')],'To_d_e/1'; ['Controller_e/' port('Vc_out')],'Show_Vc_e/1'; ['Controller_e/' port('state_out')],'Show_state_e/1'};
for k = 1:size(c, 1), wire(c{k,1}, c{k,2}); end
logs('i_choke', 'ie');  logs('V_o_e', 've');
both = @(name, r) fprintf('%s: bus Simscape %.1f to %.1f V, equations %.1f to %.1f V, difference %.2f %% RMS\n', name, r.vomin, r.vomax, r.vemin, r.vemax, r.diff);
set_param(mdl, 'StopTime', '0.06');
out_ = sim(mdl);  r = g8_numbers(out_);  g8.eq = r;  both('Steady state', r);
fprintf('Input power Simscape %.1f W, equations %.1f W. Current %.3f A and %.3f A RMS. THD up to n = 40 %.2f %% and %.2f %%\n', r.P, r.Pe, r.I, r.Ie, r.THD, r.THDe);
fprintf('Power balance in Simscape: output %.1f W, losses %.1f W, efficiency of the model %.1f %%\n', r.Pout/160, r.P - r.Pout/160, 100*r.Pout/160/r.P);
set_param([mdl '/Load_step'], 'Time', '0.02');  set_param([mdl '/Load_step_e'], 'Time', '0.02');
out_ = sim(mdl);  r = g8_numbers(out_);  g8.eqload = r;  both('Load 1000 W to 500 W', r);
set_param([mdl '/Load_step'], 'Time', '10');  set_param([mdl '/Load_step_e'], 'Time', '10');  set_param([mdl '/Line_step'], 'Time', '0.02');
out_ = sim(mdl);  r = g8_numbers(out_);  g8.eqsag = r;  both('Mains 230 V to 115 V', r);
set_param([mdl '/Line_step'], 'Time', '10');
