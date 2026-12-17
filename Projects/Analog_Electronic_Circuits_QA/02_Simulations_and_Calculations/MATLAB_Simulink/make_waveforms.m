function make_waveforms(qs)
%MAKE_WAVEFORMS Build the Simscape models for the T1.1/T1.2 questions, simulate
% them and export annotated waveform plots for the book (part 6 of each question).
%
%   make_waveforms          % all questions (1..10)
%   make_waveforms([2 9])   % only Q1.2 and Q1.9
%
% Models are saved to simulations/models/*.slx (open them in Simulink),
% plots to diagrams/waveforms/q1_N.png.  Requires Simulink + Simscape.

if nargin < 1, qs = 1:75; end
here = fileparts(mfilename('fullpath'));
cfg.models = fullfile(here, 'models');
cfg.plots  = fullfile(here, '..', 'diagrams', 'waveforms');
if ~exist(cfg.models, 'dir'), mkdir(cfg.models); end
if ~exist(cfg.plots, 'dir'), mkdir(cfg.plots); end
load_system('fl_lib'); load_system('nesl_utility'); load_system('ee_lib');
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 8.5, 'defaultLineLineWidth', 1.6);

fns = {@q1, @q2, @q3, @q4, @q5, @q6, @q7, @q8, @q9, @q10, @q11, @q12, @q13, @q14, @q15, @q16, @q17, @q18, @q19, @q20, @q21, @q22, @q23, @q24, @q25, @q26, @q27, @q28, @q29, @q30, @q31, @q32, @q33, @q34, @q35, @q36, @q37, @q38, @q39, @q40, @q41, @q42, @q43, @q44, @q45, @q46, @q47, @q48, @q49, @q50, @q51, @q52, @q53, @q54, @q55, @q56, @q57, @q58, @q59, @q60, @q61, @q62, @q63, @q64, @q65, @q66, @q67, @q68, @q69, @q70, @q71, @q72, @q73, @q74, @q75};
for q = qs
    fprintf('\n===== Question 1.%d =====\n', q);
    try
        fns{q}(cfg);
    catch e
        fprintf(2, 'Q1.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

% =========================================================================
%  Q1.1  15 V across 1 kOhm: resistor body temperature (electro-thermal)
% =========================================================================
function q1(cfg)
m = newModel('q1_1_resistor_heating');
add(m, 'Vsrc', lib('CV'));
add(m, 'R1k', lib('R'), 'R', '1000');
iMeas(m, 'i', 'Vsrc:L1', 'R1k:L1');
w(m, 'R1k:R1', 'GND:L1'); w(m, 'Vsrc:R2', 'GND:L1');
vMeas(m, 'v', 'R1k:L1', 'GND:L1');
drive(m, 'vin', 'Vsrc:R1', [0 0; 5 0; 5.001 15; 200 15], 'V');
% electrical power P = V*I -> heat into the resistor body
add(m, 'Pmul', 'simulink/Math Operations/Product');
add(m, 'Psign', 'simulink/Math Operations/Gain', 'Gain', '1');
add_line(m, 'PS2S_v/1', 'Pmul/1'); add_line(m, 'PS2S_i/1', 'Pmul/2');
add_line(m, 'Pmul/1', 'Psign/1');
add(m, 'S2PS_P', 'nesl_utility/Simulink-PS Converter', 'Unit', 'W');
add_line(m, 'Psign/1', 'S2PS_P/1');
logSig(m, 'P', 'Pmul/1');
% thermal network (its own solver configuration)
add(m, 'SolverT', 'nesl_utility/Solver Configuration');
add(m, 'Tref', lib('TREF'));
add(m, 'Heat', lib('HFS'));
add(m, 'Body', lib('TM'), 'mass', '1e-4', 'mass_unit', 'kg', 'sp_heat', '500', 'sp_heat_unit', 'J/(kg*K)', ...
    'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
add(m, 'Ambient', lib('TM'), 'mass', '1e3', 'mass_unit', 'kg', 'sp_heat', '1000', 'sp_heat_unit', 'J/(kg*K)', ...
    'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
add(m, 'Rth', lib('CHT'), 'area', '1e-4', 'area_unit', 'm^2', 'thickness', '1e-3', 'thickness_unit', 'm', ...
    'th_cond', num2str(1e-3/(355*1e-4)), 'th_cond_unit', 'W/(m*K)');
w(m, 'S2PS_P:R1', 'Heat:R1');
w(m, 'Heat:L1', 'Tref:L1'); w(m, 'Heat:R2', 'Body:L1');
w(m, 'Body:L1', 'Rth:L1'); w(m, 'Rth:R1', 'Ambient:L1');
w(m, 'SolverT:R1', 'Body:L1');
add(m, 'Tsens', lib('TS'));
w(m, 'Tsens:L1', 'Body:L1'); w(m, 'Tsens:R1', 'Tref:L1');
ps2sl(m, 'T', 'Tsens:R2', 'K');
setSim(m, 120, 'MaxStep', '0.05');

% 1/4 W part: Rth = 355 K/W, C = 0.05 J/K;  1/2 W part: Rth = 180 K/W, C = 0.12 J/K
v = struct('name', {'1/4 W part (R_{th} = 355 K/W)', '1/2 W part (R_{th} = 180 K/W)'}, ...
           'Rth', {355, 180}, 'mass', {1e-4, 2.4e-4});
for k = 1:2
    set_param([m '/Rth'], 'th_cond', num2str(1e-3/(v(k).Rth*1e-4)));
    set_param([m '/Body'], 'mass', num2str(v(k).mass));
    o = sim(m);
    T = sig(o, 'T'); T.y = abs(T.y) - 273.15;
    if T.y(end) < T.y(1)            % heat source polarity guard
        set_param([m '/Psign'], 'Gain', '-1'); o = sim(m); T = sig(o, 'T'); T.y = abs(T.y) - 273.15;
    end
    r(k).T = T; r(k).P = sig(o, 'P');
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);

tau = 355*0.05; Tfin = r(1).T.y(end);
T63 = interp1(r(1).T.t, r(1).T.y, 5 + tau);
fprintf('P = %.1f mW, T_final(1/4W) = %.1f C, T(5+tau) = %.1f C, T_final(1/2W) = %.1f C\n', ...
    1e3*r(1).P.y(end), Tfin, T63, r(2).T.y(end));

[f, ax] = newFig(2, [1 2.6]);
plot(ax(1), r(1).P.t, 1e3*r(1).P.y, 'Color', C('orange'));
ylim(ax(1), [-30 300]); xlim(ax(1), [0 120]); ylabel(ax(1), 'P (mW)');
ttl(f, 'Q1.1  15 V across 1 k\Omega: power and resistor body temperature');
mark(ax(1), 30, 1e3*r(1).P.y(end), sprintf('P = V^2/R = %.0f mW (90%% of 1/4 W)', 1e3*r(1).P.y(end)), 0.03, -0.45, C('orange'));
plot(ax(2), r(1).T.t, r(1).T.y, 'Color', C('red'));
plot(ax(2), r(2).T.t, r(2).T.y, 'Color', C('blue'));
yline(ax(2), 70, ':', 'Color', C('gray'), 'LineWidth', 1);
text(ax(2), 119, 72.5, '70 °C: typical rating-ambient knee', 'FontSize', 7.5, 'Color', C('gray'), 'HorizontalAlignment', 'right');
xlim(ax(2), [0 120]); ylim(ax(2), [15 120]); ylabel(ax(2), 'T_{body} (°C)'); xlabel(ax(2), 'time (s)');
mark(ax(2), 5, 25, 'power on, 25 °C ambient', 0.03, 0.12, C('dark'));
mark(ax(2), 5+tau, T63, sprintf('t = \\tau_{th} = %.1f s: 63%% of rise (%.0f °C)', tau, T63), 0.05, -0.1, C('red'));
mark(ax(2), 110, Tfin, sprintf('1/4 W part settles at %.0f °C  (+%.0f °C)', Tfin, Tfin-25), -0.02, 0.1, C('red'));
mark(ax(2), 110, r(2).T.y(end), sprintf('1/2 W part: %.0f °C  (derated, cooler)', r(2).T.y(end)), -0.02, -0.14, C('blue'));
legend(ax(2), {'1/4 W resistor', '1/2 W resistor'}, 'Location', 'southeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q1_1');
end

% =========================================================================
%  Q1.2  50 mOhm shunt with 2 nH ESL, 2 A PWM load
% =========================================================================
function q2(cfg)
m = newModel('q1_2_shunt_esl');
add(m, 'VIN', lib('V'), 'v0', '12');
add(m, 'Load', lib('CI'));
add(m, 'Rs', lib('R'), 'R', '0.05');
add(m, 'ESL', lib('L'), 'l', '2e-9', 'l_unit', 'H');
add(m, 'Rf', lib('R'), 'R', '100');
add(m, 'Cf', lib('C'), 'c', '1e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Load:L1', 'Rs:L1'); w(m, 'Rs:R1', 'ESL:L1'); w(m, 'ESL:R1', 'GND:L1');
w(m, 'VIN:R1', 'GND:L1');
w(m, 'Rs:L1', 'Rf:L1'); w(m, 'Rf:R1', 'Cf:L1'); w(m, 'Cf:R1', 'GND:L1');
vMeas(m, 'vs', 'Rs:L1', 'GND:L1'); vMeas(m, 'vf', 'Cf:L1', 'GND:L1');
iMeas(m, 'il', 'VIN:L1', 'Load:R2');
tr = 20e-9; T = 10e-6;
tu = [0 0];
for k = 0:2
    t0 = 2e-6 + k*T;
    tu = [tu; t0 0; t0+tr 2; t0+T/2 2; t0+T/2+tr 0]; %#ok<AGROW>
end
tu = [tu; 30e-6 0];
drive(m, 'iload', 'Load:R1', tu, 'A');
setSim(m, 25e-6, 'MaxStep', '1e-9');
o = sim(m); vs = sig(o, 'vs'); vf = sig(o, 'vf'); il = sig(o, 'il');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
pk = max(vs.y); nk = min(vs.y);
fprintf('V_sense flat = %.1f mV, peak = %.0f mV, neg peak = %.0f mV, filtered = %.1f mV\n', ...
    1e3*interp1(vs.t, vs.y, 5e-6), 1e3*pk, 1e3*nk, 1e3*interp1(vf.t, vf.y, 6e-6));

[f, ax] = newFig(2, [1 2.2]);
us = 1e6;
plot(ax(1), il.t*us, il.y, 'Color', C('dark'));
ylim(ax(1), [-0.4 2.6]); xlim(ax(1), [0 25]); ylabel(ax(1), 'I_{load} (A)');
ttl(f, 'Q1.2  2 A PWM load through a 50 m\Omega shunt with 2 nH ESL');
mark(ax(1), 4.5, 2, '2 A, edges 20 ns  (di/dt = 100 A/µs)', 0.02, -0.4, C('dark'));
plot(ax(2), vs.t*us, 1e3*vs.y, 'Color', C('orange'));
plot(ax(2), vf.t*us, 1e3*vf.y, 'Color', C('blue'));
xlim(ax(2), [0 25]); ylim(ax(2), [-280 380]); ylabel(ax(2), 'V_{sense} (mV)'); xlabel(ax(2), 'time (µs)');
yline(ax(2), 100, ':', 'Color', C('gray'), 'LineWidth', 1);
w1 = vs.t < 10e-6; yy = vs.y; yy(~w1) = 0; [~, ip] = max(yy); [~, in] = min(yy);
mark(ax(2), vs.t(ip)*us, 1e3*pk, sprintf('+%.0f mV spike: L\\cdotdi/dt = 2 nH \\times 100 A/µs', 1e3*pk-100), 0.04, 0.0, C('orange'));
mark(ax(2), vs.t(in)*us, 1e3*nk, sprintf('%.0f mV spike on the falling edge', 1e3*nk), 0.04, 0.0, C('orange'));
mark(ax(2), 14.5, 100, '100 mV = 2 A \times 50 m\Omega', 0.02, 0.2, C('dark'));
mark(ax(2), 19.5, 1e3*interp1(vf.t, vf.y, 19.5e-6), 'after 100 \Omega / 1 nF RC: spikes gone', 0.0, -0.25, C('blue'));
legend(ax(2), {'raw shunt voltage', 'RC-filtered (\tau = 100 ns)'}, 'Location', 'northeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q1_2');
end

% =========================================================================
%  Q1.3  5k || 10k on a 3.3 V step: branch currents and power
% =========================================================================
function q3(cfg)
m = newModel('q1_3_parallel_resistors');
add(m, 'Vsrc', lib('CV'));
add(m, 'R5k', lib('R'), 'R', '5000'); add(m, 'R10k', lib('R'), 'R', '10000');
add(m, 'Node', lib('R'), 'R', '1e-6');
w(m, 'Vsrc:L1', 'Node:L1');
iMeas(m, 'i5', 'Node:R1', 'R5k:L1'); iMeas(m, 'i10', 'Node:R1', 'R10k:L1');
w(m, 'R5k:R1', 'GND:L1'); w(m, 'R10k:R1', 'GND:L1'); w(m, 'Vsrc:R2', 'GND:L1');
vMeas(m, 'v', 'Node:R1', 'GND:L1');
drive(m, 'vin', 'Vsrc:R1', [0 0; 2e-3 0; 2.01e-3 3.3; 6e-3 3.3; 6.01e-3 0; 10e-3 0], 'V');
setSim(m, 10e-3, 'MaxStep', '2e-6');
o = sim(m); v = sig(o, 'v'); i5 = sig(o, 'i5'); i10 = sig(o, 'i10');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ms = 1e3;
fprintf('I5k = %.3f mA, I10k = %.3f mA, P5k = %.2f mW, P10k = %.2f mW\n', 1e3*max(i5.y), 1e3*max(i10.y), ...
    1e3*max(i5.y.*interp1(v.t, v.y, i5.t)), 1e3*max(i10.y.*interp1(v.t, v.y, i10.t)));

[f, ax] = newFig(3, [1 1.5 1.5]);
plot(ax(1), v.t*ms, v.y, 'Color', C('dark')); ylim(ax(1), [-0.4 4]); xlim(ax(1), [0 10]); ylabel(ax(1), 'V (V)');
ttl(f, 'Q1.3  3.3 V applied to 5 k\Omega || 10 k\Omega  (= 3.33 k\Omega)');
mark(ax(1), 4, 3.3, '3.3 V across both resistors (parallel = same voltage)', 0.02, -0.42, C('dark'));
plot(ax(2), i5.t*ms, 1e3*i5.y, 'Color', C('orange'));
plot(ax(2), i10.t*ms, 1e3*i10.y, 'Color', C('blue'));
plot(ax(2), i5.t*ms, 1e3*(i5.y + interp1(i10.t, i10.y, i5.t)), '--', 'Color', C('gray'), 'LineWidth', 1.1);
xlim(ax(2), [0 10]); ylim(ax(2), [-0.1 1.25]); ylabel(ax(2), 'I (mA)');
mark(ax(2), 4, 0.66, 'I_{5k} = 0.66 mA', 0.03, -0.18, C('orange'));
mark(ax(2), 5, 0.33, 'I_{10k} = 0.33 mA  (half: smaller R carries more)', 0.03, -0.18, C('blue'));
mark(ax(2), 3, 0.99, 'total 0.99 mA = 3.3 V / 3.33 k\Omega', 0.03, 0.12, C('gray'));
p5 = 1e3*i5.y.*interp1(v.t, v.y, i5.t); p10 = 1e3*i10.y.*interp1(v.t, v.y, i10.t);
plot(ax(3), i5.t*ms, p5, 'Color', C('orange')); plot(ax(3), i10.t*ms, p10, 'Color', C('blue'));
xlim(ax(3), [0 10]); ylim(ax(3), [-0.2 2.8]); ylabel(ax(3), 'P (mW)'); xlabel(ax(3), 'time (ms)');
mark(ax(3), 4, max(p5), sprintf('P_{5k} = %.2f mW', max(p5)), 0.03, -0.25, C('orange'));
mark(ax(3), 5, max(p10), sprintf('P_{10k} = %.2f mW  (2\\times less)', max(p10)), 0.03, -0.25, C('blue'));
footer(f, m); exportFig(f, cfg, 'q1_3');
end

% =========================================================================
%  Q1.4  3.3 V rail, 100 mOhm + 50 nH trace each way, 0.1 A -> 1 A load step
% =========================================================================
function q4(cfg)
m = newModel('q1_4_trace_ir_drop');
add(m, 'REG', lib('V'), 'v0', '3.3');
add(m, 'Rsup', lib('R'), 'R', '0.1'); add(m, 'Lsup', lib('L'), 'l', '50e-9', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0.1');
add(m, 'Rret', lib('R'), 'R', '0.1'); add(m, 'Lret', lib('L'), 'l', '50e-9', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0.1');
add(m, 'Cdec', lib('C'), 'c', '10e-6', 'c_unit', 'F', 'r', '5e-3', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.28');
add(m, 'Load', lib('CI'));
w(m, 'REG:L1', 'Rsup:L1'); w(m, 'Rsup:R1', 'Lsup:L1');
w(m, 'Lsup:R1', 'Load:R2'); w(m, 'Lsup:R1', 'Cdec:L1');
w(m, 'Load:L1', 'Lret:L1'); w(m, 'Cdec:R1', 'Lret:L1');
w(m, 'Lret:R1', 'Rret:L1'); w(m, 'Rret:R1', 'REG:R1'); w(m, 'REG:R1', 'GND:L1');
vMeas(m, 'vchip', 'Lsup:R1', 'Lret:L1');
vMeas(m, 'vgnd', 'Lret:L1', 'GND:L1');
drive(m, 'iload', 'Load:R1', [0 0.1; 1e-3 0.1; 1.001e-3 1; 3e-3 1; 3.001e-3 0.1; 5e-3 0.1], 'A');
setSim(m, 5e-3, 'MaxStep', '1e-6');
o = sim(m); vc = sig(o, 'vchip'); vg = sig(o, 'vgnd');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('V_chip light = %.3f V, heavy = %.3f V, min = %.3f V, ground shift heavy = %.0f mV\n', ...
    interp1(vc.t, vc.y, 0.9e-3), interp1(vc.t, vc.y, 2.9e-3), min(vc.y(vc.t > 0.1e-3)), 1e3*interp1(vg.t, vg.y, 2.9e-3));

[f, ax] = newFig(2, [2 1.2]);
ms = 1e3;
plot(ax(1), vc.t*ms, vc.y, 'Color', C('blue'));
yline(ax(1), 3.3, ':', 'Color', C('gray'), 'LineWidth', 1);
xlim(ax(1), [0 5]); ylim(ax(1), [3.0 3.36]); ylabel(ax(1), 'V_{chip} (V)');
ttl(f, 'Q1.4  Voltage at the chip pins: 3.30 V regulator, 0.1 \Omega trace each way');
text(ax(1), 4.95, 3.31, 'regulator output 3.30 V', 'FontSize', 7.5, 'Color', C('gray'), 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
mark(ax(1), 0.6, interp1(vc.t, vc.y, 0.6e-3), sprintf('%.2f V at 0.1 A (20 mV lost)', interp1(vc.t, vc.y, 0.6e-3)), 0.02, -0.25, C('blue'));
mark(ax(1), 2.4, interp1(vc.t, vc.y, 2.4e-3), sprintf('%.2f V at 1 A: 0.2 V IR drop', interp1(vc.t, vc.y, 2.4e-3)), 0.03, 0.25, C('blue'));
vv = vc.y; vv(vc.t < 0.1e-3) = inf; [mn, imn] = min(vv);
plot(ax(2), vg.t*ms, 1e3*vg.y, 'Color', C('orange'));
xlim(ax(2), [0 5]); ylim(ax(2), [-10 130]); ylabel(ax(2), 'V_{gnd} (mV)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 2.4, 1e3*interp1(vg.t, vg.y, 2.4e-3), 'chip ground sits 100 mV above regulator ground', 0.03, -0.45, C('orange'));
footer(f, m); exportFig(f, cfg, 'q1_4');
end

% =========================================================================
%  Q1.5  DMM burden resistance -> MCU brown-out reset loop
% =========================================================================
function q5(cfg)
m = newModel('q1_5_dmm_burden_bor');
add(m, 'Supply', lib('CV'));
add(m, 'Rmeter', lib('R'), 'R', '1.8');
add(m, 'Cbulk', lib('C'), 'c', '47e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'MCU', lib('CI'));
w(m, 'Supply:L1', 'Rmeter:L1'); w(m, 'Rmeter:R1', 'Cbulk:L1'); w(m, 'Rmeter:R1', 'MCU:R2');
w(m, 'Cbulk:R1', 'GND:L1'); w(m, 'MCU:L1', 'GND:L1'); w(m, 'Supply:R2', 'GND:L1');
drive(m, 'vsup', 'Supply:R1', [0 0; 0.5e-3 0; 0.7e-3 3.3; 40e-3 3.3], 'V');
vMeas(m, 'vb', 'Cbulk:L1', 'GND:L1');
% MCU behaviour: reset / boot surge / run, sampled every 10 us
add(m, 'Clk', 'simulink/Sources/Clock');
add(m, 'ZOHv', 'simulink/Discrete/Unit Delay', 'SampleTime', '1e-5', 'InitialCondition', '0');
add(m, 'ZOHt', 'simulink/Discrete/Zero-Order Hold', 'SampleTime', '1e-5');
add(m, 'Logic', 'simulink/User-Defined Functions/MATLAB Function');
ch = sfroot().find('-isa', 'Stateflow.EMChart', 'Path', [m '/Logic']);
ch.Script = strjoin({
 'function [i, st] = mcu(v, t)'
 '% 0 = held in reset (BOR), 1 = boot surge (radio cal), 2 = running'
 'persistent state tEnter'
 'if isempty(state), state = 0; tEnter = 0; end'
 'switch state'
 '  case 0'
 '    if v < 2.9, tEnter = t; end'
 '    if v >= 2.9 && t - tEnter >= 1e-3, state = 1; tEnter = t; end'
 '  case 1'
 '    if v < 2.7, state = 0; tEnter = t; elseif t - tEnter >= 3e-3, state = 2; end'
 '  otherwise'
 '    if v < 2.7, state = 0; tEnter = t; end'
 'end'
 'if state == 0, i = 0.005; elseif state == 1, i = 0.4; else, i = 0.1; end'
 'st = state;'}, newline);
add_line(m, 'PS2S_vb/1', 'ZOHv/1'); add_line(m, 'Clk/1', 'ZOHt/1');
add_line(m, 'ZOHv/1', 'Logic/1'); add_line(m, 'ZOHt/1', 'Logic/2');
add(m, 'S2PS_i', 'nesl_utility/Simulink-PS Converter', 'Unit', 'A');
add_line(m, 'Logic/1', 'S2PS_i/1'); w(m, 'S2PS_i:R1', 'MCU:R1');
logSig(m, 'iload', 'Logic/1'); logSig(m, 'state', 'Logic/2');
setSim(m, 30e-3, 'MaxStep', '1e-5');
cases = {'1.8', '0.01'};
for k = 1:2
    set_param([m '/Rmeter'], 'R', cases{k});
    o = sim(m); r(k).v = sig(o, 'vb'); r(k).i = sig(o, 'iload'); r(k).s = sig(o, 'state'); %#ok<AGROW>
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('mA range: min V = %.2f V, resets = %d; 10 A range: min V after boot = %.3f V, final state = %d\n', ...
    min(r(1).v.y(r(1).v.t > 2e-3)), sum(diff(r(1).s.y) < 0 & r(1).s.y(2:end) == 0), ...
    min(r(2).v.y(r(2).v.t > 2e-3)), r(2).s.y(end));

[f, ax] = newFig(2, [2 1.2]);
ms = 1e3;
plot(ax(1), r(2).v.t*ms, r(2).v.y, 'Color', C('green'));
plot(ax(1), r(1).v.t*ms, r(1).v.y, 'Color', C('red'));
yline(ax(1), 2.7, '--', 'Color', C('dark'), 'LineWidth', 1);
text(ax(1), 29.8, 2.66, 'BOR threshold 2.7 V', 'FontSize', 7.5, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
xlim(ax(1), [0 30]); ylim(ax(1), [0 3.6]); ylabel(ax(1), 'V_{board} (V)');
ttl(f, 'Q1.5  MCU rail with a DMM in series: mA range (1.8 \Omega) vs 10 A range (0.01 \Omega)');
iboot = find(r(1).s.y == 1, 1); tb = r(1).s.t(iboot);
vminr = min(r(1).v.y(r(1).v.t > tb & r(1).v.t < tb + 2e-3));
mark(ax(1), tb*ms + 0.15, vminr, '400 mA boot surge: rail heads for 3.3 - 0.4\times1.8 = 2.58 V', 0.04, -0.2, C('red'));
irst = find(diff(r(1).s.y) < 0, 1) + 1; tr = r(1).s.t(irst);
mark(ax(1), tr*ms, interp1(r(1).v.t, r(1).v.y, tr), 'below 2.7 V \rightarrow BOR reset, current drops, rail recovers', 0.04, -0.38, C('red'));
mark(ax(1), 22, interp1(r(2).v.t, r(2).v.y, 22e-3), '10 A range: boots once, runs at 3.30 V', -0.02, -0.72, C('green'));
legend(ax(1), {'10 A range (0.01 \Omega)', 'mA range (1.8 \Omega)'}, 'Location', 'southeast', 'Box', 'off');
stairs(ax(2), r(1).i.t*ms, 1e3*r(1).i.y, 'Color', C('red'));
xlim(ax(2), [0 30]); ylim(ax(2), [-30 460]); ylabel(ax(2), 'I_{MCU} (mA)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), tb*ms, 400, 'boot \rightarrow reset \rightarrow retry ... forever', 0.03, -0.12, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_5');
end

% =========================================================================
%  Q1.6  27k/10k divider from 12 V, 10k and 100k loads switched on
% =========================================================================
function q6(cfg)
m = newModel('q1_6_divider_loading');
add(m, 'VIN', lib('V'), 'v0', '12');
add(m, 'R1', lib('R'), 'R', '27e3'); add(m, 'R2', lib('R'), 'R', '10e3');
add(m, 'Cnode', lib('C'), 'c', '100e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.2432');
add(m, 'SWL', lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-12');
add(m, 'RL', lib('R'), 'R', '10e3');
w(m, 'VIN:L1', 'R1:L1'); w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'GND:L1'); w(m, 'VIN:R1', 'GND:L1');
w(m, 'R1:R1', 'Cnode:L1'); w(m, 'Cnode:R1', 'GND:L1');
w(m, 'R1:R1', 'SWL:L1'); w(m, 'SWL:R2', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
drive(m, 'sw', 'SWL:R1', [0 0; 2e-3 0; 2e-3+1e-9 1; 6e-3 1; 6e-3+1e-9 0; 8e-3 0], '1');
vMeas(m, 'vout', 'R1:R1', 'GND:L1');
setSim(m, 8e-3, 'MaxStep', '5e-6');
loads = [10e3 100e3];
for k = 1:2
    set_param([m '/RL'], 'R', num2str(loads(k))); o = sim(m); r(k).v = sig(o, 'vout'); %#ok<AGROW>
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v0 = interp1(r(1).v.t, r(1).v.y, 1e-3); v10 = interp1(r(1).v.t, r(1).v.y, 4e-3); v100 = interp1(r(2).v.t, r(2).v.y, 4e-3);
fprintf('unloaded %.3f V, 10k load %.3f V, 100k load %.3f V\n', v0, v10, v100);

[f, ax] = newFig(1, 1.6);
ms = 1e3;
plot(ax, r(2).v.t*ms, r(2).v.y, 'Color', C('blue'));
plot(ax, r(1).v.t*ms, r(1).v.y, 'Color', C('red'));
xlim(ax, [0 8]); ylim(ax, [0 4]); ylabel(ax, 'V_{out} (V)'); xlabel(ax, 'time (ms)');
ttl(f, 'Q1.6  12 V divider (27 k\Omega / 10 k\Omega, R_{th} = 7.3 k\Omega) with a load connected at 2 ms');
xline(ax, 2, ':', 'load ON', 'Color', C('gray'), 'LabelVerticalAlignment', 'top', 'LabelOrientation', 'horizontal', 'FontSize', 7.5);
xline(ax, 6, ':', 'load OFF', 'Color', C('gray'), 'LabelVerticalAlignment', 'top', 'LabelOrientation', 'horizontal', 'FontSize', 7.5);
mark(ax, 1, v0, sprintf('unloaded: %.2f V', v0), 0.02, 0.1, C('dark'));
mark(ax, 4, v100, sprintf('100 k\\Omega load: %.2f V  (-%.1f%%)', v100, 100*(1-v100/v0)), 0.03, 0.1, C('blue'));
mark(ax, 4, v10, sprintf('10 k\\Omega load: %.2f V  (-%.0f%%)', v10, 100*(1-v10/v0)), 0.03, -0.12, C('red'));
legend(ax, {'R_L = 100 k\Omega (13.7 \times R_{th})', 'R_L = 10 k\Omega (1.4 \times R_{th})'}, 'Location', 'southeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q1_6');
end

% =========================================================================
%  Q1.7  2.5/4.85 Ohm divider used as a "3.3 V supply", 0 -> 100 mA load
% =========================================================================
function q7(cfg)
m = newModel('q1_7_divider_as_supply');
add(m, 'V5', lib('V'), 'v0', '5');
add(m, 'R1', lib('R'), 'R', '2.5'); add(m, 'R2', lib('R'), 'R', '4.85');
add(m, 'Load', lib('CI'));
iMeas(m, 'itop', 'V5:L1', 'R1:L1');
w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'GND:L1'); w(m, 'V5:R1', 'GND:L1');
w(m, 'R1:R1', 'Load:R2'); w(m, 'Load:L1', 'GND:L1');
drive(m, 'iload', 'Load:R1', [0 0; 2e-3 0; 2.001e-3 0.1; 6e-3 0.1; 6.001e-3 0; 8e-3 0], 'A');
vMeas(m, 'vout', 'R1:R1', 'GND:L1');
setSim(m, 8e-3, 'MaxStep', '5e-6');
o = sim(m); v = sig(o, 'vout'); it = sig(o, 'itop');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
vn = interp1(v.t, v.y, 1e-3); vl = interp1(v.t, v.y, 4e-3);
in = interp1(it.t, it.y, 1e-3); il = interp1(it.t, it.y, 4e-3);
fprintf('Vout %.3f -> %.3f V, I_R1 %.3f -> %.3f A, Pdiv idle %.2f W\n', vn, vl, in, il, 5*in);

[f, ax] = newFig(2, [1.6 1.3]);
ms = 1e3;
plot(ax(1), v.t*ms, v.y, 'Color', C('blue'));
xlim(ax(1), [0 8]); ylim(ax(1), [3.05 3.38]); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q1.7  5 V \rightarrow "3.3 V" with a 2.5 \Omega / 4.85 \Omega divider, load steps 0 \rightarrow 100 mA');
mark(ax(1), 1, vn, sprintf('%.2f V with no load', vn), 0.02, -0.3, C('blue'));
mark(ax(1), 4, vl, sprintf('%.3f V at 100 mA: -5%% droop (R_{th} = 1.65 \\Omega)', vl), 0.03, 0.3, C('blue'));
plot(ax(2), it.t*ms, it.y, 'Color', C('red')); ylabel(ax(2), 'I_{R1} (A)'); ylim(ax(2), [0 0.95]);
xlim(ax(2), [0 8]); xlabel(ax(2), 'time (ms)');
mark(ax(2), 1, in, sprintf('%.2f A = %.1f W burned with NO load', in, 5*in), 0.02, -0.35, C('red'));
mark(ax(2), 4, il, sprintf('%.2f A while the load gets only 0.33 W', il), 0.03, 0.15, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_7');
end

% =========================================================================
%  Q1.8  16.8 V pack, switched 1M/220k divider, 100 nF + 10 pF ADC sample
% =========================================================================
function q8(cfg)
m = newModel('q1_8_battery_monitor');
add(m, 'PACK', lib('V'), 'v0', '16.8');
add(m, 'Qen', lib('SW'), 'R_closed', '1', 'G_open', '1e-12');
add(m, 'R1', lib('R'), 'R', '1e6'); add(m, 'R2', lib('R'), 'R', '220e3');
add(m, 'Cadc', lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Sacq', lib('SW'), 'R_closed', '1000', 'G_open', '1e-14');
add(m, 'Csh', lib('C'), 'c', '10e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Srst', lib('SW'), 'R_closed', '10', 'G_open', '1e-14');
w(m, 'Qen:R2', 'R1:L1'); w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'GND:L1');
w(m, 'PACK:R1', 'GND:L1');
w(m, 'R1:R1', 'Cadc:L1'); w(m, 'Cadc:R1', 'GND:L1');
w(m, 'R1:R1', 'Sacq:L1'); w(m, 'Sacq:R2', 'Csh:L1'); w(m, 'Csh:R1', 'GND:L1');
w(m, 'Csh:L1', 'Srst:L1'); w(m, 'Srst:R2', 'GND:L1');
e = 1e-9; ta = [110e-3 150e-3]; wa = 20e-6;
drive(m, 'en', 'Qen:R1', [0 0; 10e-3 0; 10e-3+e 1; 0.3 1], '1');
acq = [0 0]; rst = [0 1];
for t0 = ta
    acq = [acq; t0 0; t0+e 1; t0+wa 1; t0+wa+e 0]; %#ok<AGROW>
    rst = [rst; t0-e 1; t0 0; t0+wa+2e-6 0; t0+wa+2e-6+e 1]; %#ok<AGROW>
end
acq = [acq; 0.3 0]; rst = [rst; 0.3 1];
drive(m, 'acq', 'Sacq:R1', acq, '1'); drive(m, 'rst', 'Srst:R1', rst, '1');
vMeas(m, 'vadc', 'Cadc:L1', 'GND:L1');
iMeas(m, 'idiv', 'PACK:L1', 'Qen:L1');
setSim(m, 0.2, 'MaxStep', '2e-5', 'RelTol', '1e-8', 'AbsTol', '1e-11');
o = sim(m); v = sig(o, 'vadc'); id = sig(o, 'idiv');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
vb = interp1(v.t, v.y, ta(1) - 1e-6); va = min(v.y(v.t > ta(1) & v.t < ta(1) + 1e-4));
fprintf('V_adc before sample %.4f V, droop %.3f mV, I_div %.2f uA, V(10+5tau) %.4f V\n', ...
    vb, 1e3*(vb - va), 1e6*interp1(id.t, id.y, 0.1), interp1(v.t, v.y, 0.1));

[f, ax] = newFig(2, [1.5 1]);
ms = 1e3;
plot(ax(1), v.t*ms, v.y, 'Color', C('blue'));
xlim(ax(1), [0 200]); ylim(ax(1), [-0.2 3.6]); ylabel(ax(1), 'V_{ADC} (V)'); xlabel(ax(1), 'time (ms)');
ttl(f, 'Q1.8  4S pack monitor: divider switched on at 10 ms, ADC samples at 110 ms and 150 ms');
vt = interp1(v.t, v.y, 28e-3);
mark(ax(1), 10, 0, 'Q_{en} ON: 13.8 µA drawn only from now', 0.1, 0.06, C('dark'));
mark(ax(1), 28, vt, sprintf('\\tau = 180 k\\Omega \\times 100 nF = 18 ms (%.2f V = 63%%)', vt), 0.1, -0.25, C('blue'));
mark(ax(1), 110, vb, sprintf('ADC sample 100 ms after enable (5.6\\tau): %.3f V = %.1f%% of final 3.030 V', vb, 100*vb/3.0295), 0.02, -0.3, C('blue'));
xline(ax(1), 150, ':', 'Color', C('gray'));
% zoom on the charge-sharing droop at the first sample
z = v.t > ta(1) - 30e-6 & v.t < ta(1) + 120e-6;
plot(ax(2), (v.t(z) - ta(1))*1e6, 1e3*(v.y(z) - vb), 'Color', C('red'));
xlim(ax(2), [-30 120]); ylim(ax(2), [-0.45 0.12]); ylabel(ax(2), '\DeltaV_{ADC} (mV)'); xlabel(ax(2), 'time from sample instant (µs)');
mark(ax(2), 20, 1e3*(va - vb), sprintf('zoom: 10 pF sample cap steals charge, droop %.2f mV (< 0.5 LSB = 0.4 mV)', 1e3*(vb - va)), 0.03, 0.2, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_8');
end

% =========================================================================
%  Q1.9  12 V -> 3.3 V synchronous buck, FB divider, SW->FB coupling
% =========================================================================
function q9(cfg)
m = newModel('q1_9_buck_feedback');
add(m, 'VIN', lib('V'), 'v0', '12');
add(m, 'HS', lib('SW'), 'R_closed', '0.02', 'G_open', '1e-9');
add(m, 'LS', lib('SW'), 'R_closed', '0.02', 'G_open', '1e-9');
add(m, 'L1', lib('L'), 'l', '4.7e-6', 'l_unit', 'H', 'r', '0.02', 'r_unit', 'Ohm', ...
    'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '1', 'i_L_unit', 'A');
add(m, 'Cout', lib('C'), 'c', '22e-6', 'c_unit', 'F', 'r', '0.005', 'r_unit', 'Ohm', ...
    'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.328');
add(m, 'Rload', lib('R'), 'R', '3.3');
add(m, 'Rtop', lib('R'), 'R', '31.6e3'); add(m, 'Rbot', lib('R'), 'R', '10e3');
add(m, 'Cfb', lib('C'), 'c', '10e-12', 'c_unit', 'F');
add(m, 'Ccpl', lib('C'), 'c', '0.2e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Rcpl', lib('R'), 'R', '1e12');
add(m, 'Csw', lib('C'), 'c', '100e-12', 'c_unit', 'F');
w(m, 'VIN:L1', 'HS:L1'); w(m, 'HS:R2', 'LS:L1'); w(m, 'LS:R2', 'GND:L1'); w(m, 'VIN:R1', 'GND:L1');
w(m, 'HS:R2', 'L1:L1'); w(m, 'L1:R1', 'Cout:L1'); w(m, 'Cout:R1', 'GND:L1');
w(m, 'L1:R1', 'Rload:L1'); w(m, 'Rload:R1', 'GND:L1');
w(m, 'L1:R1', 'Rtop:L1'); w(m, 'Rtop:R1', 'Rbot:L1'); w(m, 'Rbot:R1', 'GND:L1');
w(m, 'Rtop:R1', 'Cfb:L1'); w(m, 'Cfb:R1', 'GND:L1');
w(m, 'HS:R2', 'Ccpl:L1'); w(m, 'Ccpl:R1', 'Rcpl:L1'); w(m, 'Rcpl:R1', 'Rtop:R1');
w(m, 'HS:R2', 'Csw:L1'); w(m, 'Csw:R1', 'GND:L1');
vMeas(m, 'vsw', 'HS:R2', 'GND:L1'); vMeas(m, 'vfb', 'Rtop:R1', 'GND:L1'); vMeas(m, 'vout', 'L1:R1', 'GND:L1');
% voltage-mode controller: integrator on (0.8 V - V_FB), 500 kHz PWM
add(m, 'Vref', 'simulink/Sources/Constant', 'Value', '0.8');
add(m, 'Err', 'simulink/Math Operations/Sum', 'Inputs', '+-');
add(m, 'Int', 'simulink/Continuous/Integrator', 'InitialCondition', '0.2795');
add(m, 'Ki', 'simulink/Math Operations/Gain', 'Gain', '1100');
add(m, 'Lim', 'simulink/Discontinuities/Saturation', 'UpperLimit', '0.9', 'LowerLimit', '0.05');
add(m, 'Saw', 'simulink/Sources/Repeating Sequence', 'rep_seq_t', '[0 2e-6]', 'rep_seq_y', '[0 1]');
add(m, 'Cmp', 'simulink/Logic and Bit Operations/Relational Operator', 'Operator', '>');
add(m, 'Not', 'simulink/Logic and Bit Operations/Logical Operator', 'Operator', 'NOT');
add(m, 'D1', 'simulink/Signal Attributes/Data Type Conversion', 'OutDataTypeStr', 'double');
add(m, 'D2', 'simulink/Signal Attributes/Data Type Conversion', 'OutDataTypeStr', 'double');
add(m, 'S2PS_hs', 'nesl_utility/Simulink-PS Converter'); add(m, 'S2PS_ls', 'nesl_utility/Simulink-PS Converter');
add_line(m, 'Vref/1', 'Err/1'); add_line(m, 'PS2S_vfb/1', 'Err/2');
add_line(m, 'Err/1', 'Ki/1'); add_line(m, 'Ki/1', 'Int/1'); add_line(m, 'Int/1', 'Lim/1');
add_line(m, 'Lim/1', 'Cmp/1'); add_line(m, 'Saw/1', 'Cmp/2');
add_line(m, 'Cmp/1', 'D1/1'); add_line(m, 'Cmp/1', 'Not/1'); add_line(m, 'Not/1', 'D2/1');
add_line(m, 'D1/1', 'S2PS_hs/1'); add_line(m, 'D2/1', 'S2PS_ls/1');
w(m, 'S2PS_hs:R1', 'HS:R1'); w(m, 'S2PS_ls:R1', 'LS:R1');
setSim(m, 1.2e-3, 'MaxStep', '4e-9', 'RelTol', '1e-5');
cpl = {'1e12', '100'};
for k = 1:2
    set_param([m '/Rcpl'], 'R', cpl{k}); o = sim(m);
    r(k).sw = sig(o, 'vsw'); r(k).fb = sig(o, 'vfb'); r(k).vo = sig(o, 'vout'); %#ok<AGROW>
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t0 = 1.19e-3; t1 = t0 + 5e-6;
z1 = r(1).fb.t > t0 & r(1).fb.t < t1; z2 = r(2).fb.t > t0 & r(2).fb.t < t1;
zo = r(1).vo.t > t0 & r(1).vo.t < t1;
fprintf('Vout avg %.3f V ripple %.1f mV, VFB clean %.4f..%.4f V, coupled peak %.3f V\n', ...
    mean(r(1).vo.y(zo)), 1e3*(max(r(1).vo.y(zo)) - min(r(1).vo.y(zo))), min(r(1).fb.y(z1)), max(r(1).fb.y(z1)), max(r(2).fb.y(z2)));

[f, ax] = newFig(3, [1 1.5 1]);
us = @(t) (t - t0)*1e6;
zs = r(1).sw.t > t0 & r(1).sw.t < t1;
plot(ax(1), us(r(1).sw.t(zs)), r(1).sw.y(zs), 'Color', C('dark'));
xlim(ax(1), [0 5]); ylim(ax(1), [-2 14]); ylabel(ax(1), 'V_{SW} (V)');
ttl(f, 'Q1.9  Buck 12 V \rightarrow 3.3 V at 500 kHz: switch node and feedback pin');
mark(ax(1), 0.25, 12, '0 \leftrightarrow 12 V in nanoseconds (aggressor)', 0.04, -0.25, C('dark'));
plot(ax(2), us(r(2).fb.t(z2)), r(2).fb.y(z2), 'Color', C('red'));
plot(ax(2), us(r(1).fb.t(z1)), r(1).fb.y(z1), 'Color', C('blue'));
xlim(ax(2), [0 5]); ylim(ax(2), [0.5 1.12]); ylabel(ax(2), 'V_{FB} (V)');
[pk, ip] = max(r(2).fb.y(z2)); tz = r(2).fb.t(z2);
mark(ax(2), us(tz(ip)), pk, sprintf('\\pm%.2f V spike on every SW edge: 0.2 pF SW\\rightarrowFB vs 10 pF FB node', pk - 0.8), 0.03, -0.02, C('red'));
mark(ax(2), 3.2, 0.8, 'good layout: flat 0.800 V = V_{ref}', 0.03, -0.32, C('blue'));
legend(ax(2), {'FB trace routed next to SW', 'FB kept short, over ground'}, 'Location', 'northeast', 'Box', 'off');
plot(ax(3), us(r(1).vo.t(zo)), r(1).vo.y(zo), 'Color', C('green'));
xlim(ax(3), [0 5]); ylabel(ax(3), 'V_{out} (V)'); xlabel(ax(3), 'time (µs)');
vo = mean(r(1).vo.y(zo)); ylim(ax(3), vo + [-0.012 0.012]);
mark(ax(3), 2.5, vo, sprintf('V_{out} avg %.3f V (ideal 0.8 \\times 4.16 = 3.328 V), 12 mV ripple', vo), 0.03, 0.3, C('green'));
footer(f, m); exportFig(f, cfg, 'q1_9');
end

% =========================================================================
%  Q1.10  10M/10M divider measured with a DMM, a 1x and a 10x probe
% =========================================================================
function q10(cfg)
m = newModel('q1_10_meter_loading');
add(m, 'V10', lib('V'), 'v0', '10');
add(m, 'R1', lib('R'), 'R', '10e6'); add(m, 'R2', lib('R'), 'R', '10e6');
add(m, 'Cpar', lib('C'), 'c', '2e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '5');
add(m, 'Probe', lib('SW'), 'R_closed', '100', 'G_open', '1e-16');
add(m, 'Rin', lib('R'), 'R', '10e6');
add(m, 'Cin', lib('C'), 'c', '100e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'V10:L1', 'R1:L1'); w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'GND:L1'); w(m, 'V10:R1', 'GND:L1');
w(m, 'R1:R1', 'Cpar:L1'); w(m, 'Cpar:R1', 'GND:L1');
w(m, 'R1:R1', 'Probe:L1'); w(m, 'Probe:R2', 'Rin:L1'); w(m, 'Rin:R1', 'GND:L1');
w(m, 'Probe:R2', 'Cin:L1'); w(m, 'Cin:R1', 'GND:L1');
drive(m, 'p', 'Probe:R1', [0 0; 1e-3 0; 1e-3+1e-9 1; 5e-3 1; 5e-3+1e-9 0; 7e-3 0], '1');
vMeas(m, 'vmid', 'R1:R1', 'GND:L1');
setSim(m, 7e-3, 'MaxStep', '5e-6', 'RelTol', '1e-6');
meters = struct('R', {10e6, 1e6, 10e6}, 'C', {100e-12, 110e-12, 12e-12});
for k = 1:3
    set_param([m '/Rin'], 'R', num2str(meters(k).R)); set_param([m '/Cin'], 'c', num2str(meters(k).C));
    o = sim(m); r(k).v = sig(o, 'vmid'); %#ok<AGROW>
end
set_param([m '/Rin'], 'R', '10e6'); set_param([m '/Cin'], 'c', '100e-12');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
vd = interp1(r(1).v.t, r(1).v.y, 4.5e-3); v1 = interp1(r(2).v.t, r(2).v.y, 4.5e-3);
tauD = (10e6/3)*100e-12;
fprintf('true %.2f V, DMM %.3f V, 1x %.3f V, 10x %.3f V, tau_DMM = %.0f us\n', ...
    interp1(r(1).v.t, r(1).v.y, 0.9e-3), vd, v1, interp1(r(3).v.t, r(3).v.y, 4.5e-3), 1e6*tauD);

[f, ax] = newFig(1, 1.6);
ms = 1e3;
plot(ax, r(1).v.t*ms, r(1).v.y, 'Color', C('red'));
plot(ax, r(3).v.t*ms, r(3).v.y, '--', 'Color', C('orange'), 'LineWidth', 1.2);
plot(ax, r(2).v.t*ms, r(2).v.y, 'Color', C('blue'));
xlim(ax, [0 7]); ylim(ax, [0 5.8]); ylabel(ax, 'V_{mid} (V)'); xlabel(ax, 'time (ms)');
ttl(f, 'Q1.10  10 V across 10 M\Omega + 10 M\Omega: what the instrument actually sees');
xline(ax, 1, ':', 'probe ON', 'Color', C('gray'), 'LabelVerticalAlignment', 'top', 'LabelOrientation', 'horizontal', 'FontSize', 7.5);
xline(ax, 5, ':', 'probe OFF', 'Color', C('gray'), 'LabelVerticalAlignment', 'top', 'LabelOrientation', 'horizontal', 'FontSize', 7.5);
mark(ax, 0.5, 5, 'true mid-point 5.00 V', 0.03, -0.17, C('dark'));
vt = interp1(r(1).v.t, r(1).v.y, 1e-3 + tauD);
mark(ax, 1e3*(1e-3 + tauD), vt, sprintf('\\tau = 3.3 M\\Omega \\times 100 pF = %.0f µs', 1e6*tauD), 0.04, 0.12, C('red'));
mark(ax, 3.5, vd, sprintf('DMM / 10\\times probe (10 M\\Omega): %.2f V  (-33%%)', vd), 0.02, 0.14, C('red'));
mark(ax, 3.5, v1, sprintf('1\\times scope probe (1 M\\Omega): %.2f V  (-83%%)', v1), 0.02, 0.17, C('blue'));
legend(ax, {'DMM 10 M\Omega || 100 pF', '10\times probe 10 M\Omega || 12 pF', '1\times probe 1 M\Omega || 110 pF'}, ...
    'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');
mark(ax, 1.0, min(r(1).v.y(r(1).v.t > 0.99e-3 & r(1).v.t < 1.05e-3)), 'touch: 2 pF node charge dumps into 100 pF meter C', 0.06, 0.05, C('gray'));
footer(f, m); exportFig(f, cfg, 'q1_10');
end

% =========================================================================
%  Q1.11  Thevenin equivalence: 30 V 10k/10k divider vs 15 V + 5k, R_L swept
% =========================================================================
function q11(cfg)
m = newModel('q1_11_thevenin_sweep');
add(m, 'V30', lib('V'), 'v0', '30');
add(m, 'R1', lib('R'), 'R', '10e3'); add(m, 'R2', lib('R'), 'R', '10e3');
add(m, 'RLa', lib('VR'));
add(m, 'V15', lib('V'), 'v0', '15'); add(m, 'Rth', lib('R'), 'R', '5e3');
add(m, 'RLb', lib('VR'));
w(m, 'V30:L1', 'R1:L1'); w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'GND:L1'); w(m, 'V30:R1', 'GND:L1');
iMeas(m, 'ia', 'R1:R1', 'RLa:L2'); w(m, 'RLa:R1', 'GND:L1');
w(m, 'V15:L1', 'Rth:L1'); w(m, 'V15:R1', 'GND:L1');
iMeas(m, 'ib', 'Rth:R1', 'RLb:L2'); w(m, 'RLb:R1', 'GND:L1');
vMeas(m, 'va', 'R1:R1', 'GND:L1'); vMeas(m, 'vb', 'Rth:R1', 'GND:L1');
t = linspace(0, 1, 401)'; rl = 100*10.^(4*t);        % 100 ohm -> 1 Mohm, log sweep
drive(m, 'rl', 'RLa:L1', [t rl], 'Ohm');   % Variable Resistor: L1 = R signal, L2 = +, R1 = -
add(m, 'S2PS_rl2', 'nesl_utility/Simulink-PS Converter', 'Unit', 'Ohm');
add_line(m, 'FW_rl/1', 'S2PS_rl2/1'); w(m, 'S2PS_rl2:R1', 'RLb:L1');
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb'); ia = sig(o, 'ia'); ib = sig(o, 'ib');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
R = 100*10.^(4*va.t); Pa = va.y.*interp1(ia.t, ia.y, va.t); Pb = vb.y.*interp1(ib.t, ib.y, vb.t);
Rb = 100*10.^(4*vb.t);
[pm, ipm] = max(Pa);
v10 = interp1(R, va.y, 10e3); v50 = interp1(R, va.y, 50e3);
fprintf('max diff actual vs Thevenin %.2e V; Pmax %.2f mW at %.0f ohm; V(10k)=%.3f V; V(50k)=%.3f V\n', ...
    max(abs(va.y - interp1(vb.t, vb.y, va.t))), 1e3*pm, R(ipm), v10, v50);

[f, ax] = newFig(2, [1.3 1.3]);
semilogx(ax(1), R, va.y, 'Color', C('blue'), 'LineWidth', 3);
semilogx(ax(1), Rb, vb.y, '--', 'Color', C('orange'), 'LineWidth', 1.6);
ax(1).XScale = 'log'; xlim(ax(1), [100 1e6]); ylim(ax(1), [0 16.5]); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q1.11  30 V divider (10 k\Omega / 10 k\Omega) vs its Thevenin model (15 V + 5 k\Omega), R_L swept 100 \Omega \rightarrow 1 M\Omega');
yline(ax(1), 15, ':', 'Color', C('gray'), 'LineWidth', 1);
mark(ax(1), 5e3, 7.5, 'R_L = R_{th} = 5 k\Omega: V_{out} = 7.5 V (half)', -0.06, 0.25, C('dark'));
mark(ax(1), 10e3, v10, sprintf('R_L = 10 k\\Omega: %.1f V (Exercise 1.10)', v10), 0.07, -0.25, C('blue'));
mark(ax(1), 50e3, v50, sprintf('R_L = 10 R_{th}: %.2f V = 91%% of 15 V', v50), 0.04, -0.12, C('blue'));
legend(ax(1), {'actual divider', 'Thevenin model (identical)'}, 'Location', 'southeast', 'Box', 'off');
semilogx(ax(2), R, 1e3*Pa, 'Color', C('red'), 'LineWidth', 3);
semilogx(ax(2), Rb, 1e3*Pb, '--', 'Color', C('orange'), 'LineWidth', 1.6);
ax(2).XScale = 'log'; xlim(ax(2), [100 1e6]); ylim(ax(2), [0 13]); ylabel(ax(2), 'P_{load} (mW)'); xlabel(ax(2), 'R_{load} (\Omega, log scale)');
mark(ax(2), R(ipm), 1e3*pm, sprintf('maximum power %.2f mW at R_L = R_{th}', 1e3*pm), 0.08, 0.0, C('red'));
mark(ax(2), 10e3, 1e3*interp1(R, Pa, 10e3), '10 mW at 10 k\Omega', 0.08, -0.25, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_11');
end

% =========================================================================
%  Q1.12  Li-ion cell: OCV 4.0 V, R0 60 mOhm + (40 mOhm || 25 F), 2 A then 10 A pulse
% =========================================================================
function q12(cfg)
m = newModel('q1_12_cell_dcir');
add(m, 'OCV', lib('V'), 'v0', '4.0');
add(m, 'R0', lib('R'), 'R', '0.06');
add(m, 'R1', lib('R'), 'R', '0.04');
add(m, 'C1', lib('C'), 'c', '25', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Load', lib('CI'));
w(m, 'OCV:L1', 'R0:L1'); w(m, 'R0:R1', 'R1:L1'); w(m, 'R0:R1', 'C1:L1');
w(m, 'R1:R1', 'Load:R2'); w(m, 'C1:R1', 'R1:R1');
w(m, 'Load:L1', 'GND:L1'); w(m, 'OCV:R1', 'GND:L1');
vMeas(m, 'vt', 'R1:R1', 'GND:L1');
e = 1e-4;
drive(m, 'il', 'Load:R1', [0 0; 5 0; 5+e 2; 25 2; 25+e 10; 27 10; 27+e 2; 40 2; 40+e 0; 50 0], 'A');
logSig(m, 'iload', 'FW_il/1');
setSim(m, 50, 'MaxStep', '5e-3');
o = sim(m); v = sig(o, 'vt'); il = sig(o, 'iload');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
g = @(t) interp1(v.t, v.y, t);
fprintf('V(4)=%.3f V(5.01)=%.3f V(24.9)=%.3f V(25.01)=%.3f V(26.99)=%.3f V(49)=%.3f\n', ...
    g(4), g(5.01), g(24.9), g(25.01), g(26.99), g(49));
d10 = (g(24.9) - g(25.01))/8; d2 = (g(24.9) - g(26.99))/8;
fprintf('DCIR 10 ms = %.1f mOhm, DCIR 2 s = %.1f mOhm\n', 1e3*d10, 1e3*d2);

[f, ax] = newFig(2, [1.8 1]);
plot(ax(1), v.t, v.y, 'Color', C('blue'));
yline(ax(1), 3.0, '--', 'Color', C('red'), 'LineWidth', 1);
text(ax(1), 0.5, 2.98, 'UVLO 3.0 V', 'FontSize', 7.5, 'Color', C('red'), 'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
xlim(ax(1), [0 50]); ylim(ax(1), [2.8 4.3]); ylabel(ax(1), 'V_{terminal} (V)');
ttl(f, 'Q1.12  Li-ion cell (OCV 4.0 V, R_0 = 60 m\Omega, R_1 = 40 m\Omega || 25 F): 2 A load, then a 10 A pulse');
mark(ax(1), 2.5, g(2.5), 'OCV 4.00 V at rest', 0.02, 0.1, C('dark'));
mark(ax(1), 5.01, g(5.01), sprintf('instant drop to %.2f V: R_0 \\times 2 A', g(5.01)), 0.03, -0.32, C('blue'));
mark(ax(1), 24.5, g(24.5), sprintf('settles to %.2f V: (R_0 + R_1) \\times 2 A', g(24.5)), -0.03, 0.12, C('blue'));
mark(ax(1), 25.01, g(25.01), sprintf('10 A: instant %.2f V  \\rightarrow  DCIR(10 ms) = %.0f m\\Omega', g(25.01), 1e3*d10), -0.04, -0.12, C('red'));
mark(ax(1), 26.99, g(26.99), sprintf('end of 2 s pulse %.2f V  \\rightarrow  DCIR(2 s) = %.0f m\\Omega', g(26.99), 1e3*d2), 0.04, -0.1, C('red'));
mark(ax(1), 44, g(44), 'load off: slow recovery (\tau = R_1 C_1 = 1 s)', 0.02, -0.38, C('dark'));
plot(ax(2), il.t, il.y, 'Color', C('dark'));
xlim(ax(2), [0 50]); ylim(ax(2), [-1 11.5]); ylabel(ax(2), 'I_{load} (A)'); xlabel(ax(2), 'time (s)');
footer(f, m); exportFig(f, cfg, 'q1_12');
end

% =========================================================================
%  Q1.13  Zener regulator: 15-20 V in, 300 ohm, 5.1 V zener with R_dyn = 7 ohm
% =========================================================================
function q13(cfg)
m = newModel('q1_13_zener_rdyn');
add(m, 'Vin', lib('CV'));
add(m, 'R', lib('R'), 'R', '300');
add(m, 'DZ', lib('D'), 'Vf', '4.80', 'Ron', '7', 'Goff', '1e-9');   % piecewise-linear zener: knee + R_dyn
w(m, 'Vin:L1', 'R:L1'); w(m, 'Vin:R2', 'GND:L1');
iMeas(m, 'iz', 'R:R1', 'DZ:L1'); w(m, 'DZ:R1', 'GND:L1');
vMeas(m, 'vout', 'R:R1', 'GND:L1'); vMeas(m, 'vin', 'Vin:L1', 'GND:L1');
t = linspace(0, 40e-3, 801)'; vin = 17.5 + 2.5*sin(2*pi*100*t);
drive(m, 'vin', 'Vin:R1', [t vin], 'V');
setSim(m, 40e-3, 'MaxStep', '2e-5');
o = sim(m); vo = sig(o, 'vout'); vi = sig(o, 'vin'); iz = sig(o, 'iz');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('Vout %.3f..%.3f (pp %.0f mV), Iz %.1f..%.1f mA\n', min(vo.y), max(vo.y), 1e3*(max(vo.y)-min(vo.y)), 1e3*min(iz.y), 1e3*max(iz.y));

[f, ax] = newFig(3, [1 1.3 1]);
ms = 1e3;
plot(ax(1), vi.t*ms, vi.y, 'Color', C('dark'));
xlim(ax(1), [0 40]); ylim(ax(1), [14 21]); ylabel(ax(1), 'V_{in} (V)');
ttl(f, 'Q1.13  Zener regulator: V_{in} = 15 \rightarrow 20 V, R = 300 \Omega, 5.1 V zener (R_{dyn} = 7 \Omega)');
mark(ax(1), 2.5, 20, 'input swings 15 V \leftrightarrow 20 V (5 V p-p)', 0.03, -0.3, C('dark'));
plot(ax(2), vo.t*ms, vo.y, 'Color', C('blue'));
xlim(ax(2), [0 40]); ylim(ax(2), [4.98 5.2]); ylabel(ax(2), 'V_{out} (V)');
[mx, imx] = max(vo.y); [mn, imn] = min(vo.y);
mark(ax(2), vo.t(imx)*ms, mx, sprintf('%.3f V at 20 V in', mx), 0.03, 0.0, C('blue'));
mark(ax(2), vo.t(imn)*ms, mn, sprintf('%.3f V at 15 V in:  \\DeltaV_{out} = %.0f mV (1/44 of \\DeltaV_{in})', mn, 1e3*(mx-mn)), 0.03, 0.12, C('blue'));
plot(ax(3), iz.t*ms, 1e3*iz.y, 'Color', C('orange'));
xlim(ax(3), [0 40]); ylim(ax(3), [25 58]); ylabel(ax(3), 'I_Z (mA)'); xlabel(ax(3), 'time (ms)');
[ix, iix] = max(iz.y); [in, iin] = min(iz.y);
mark(ax(3), iz.t(iix)*ms, 1e3*ix, sprintf('%.0f mA', 1e3*ix), 0.03, -0.1, C('orange'));
mark(ax(3), iz.t(iin)*ms, 1e3*in, sprintf('%.0f mA:  \\DeltaI = %.0f mA \\times 7 \\Omega = %.0f mV', 1e3*in, 1e3*(ix-in), 7e3*(ix-in)), 0.03, 0.15, C('orange'));
footer(f, m); exportFig(f, cfg, 'q1_13');
end

% =========================================================================
%  Q1.14  50 ohm line (2 ns), 10 ohm driver: open end vs Thevenin 100/100 termination
% =========================================================================
function q14(cfg)
m = newModel('q1_14_thevenin_termination');
add(m, 'Drv', lib('CV')); add(m, 'Rs', lib('R'), 'R', '10');
w(m, 'Drv:R2', 'GND:L1'); w(m, 'Drv:L1', 'Rs:L1');
N = 40; prev = 'Rs:R1';
for k = 1:N
    add(m, sprintf('L%d', k), lib('L'), 'l', '2.5e-9', 'l_unit', 'H');
    add(m, sprintf('C%d', k), lib('C'), 'c', '1e-12', 'c_unit', 'F');
    w(m, prev, sprintf('L%d:L1', k)); w(m, sprintf('L%d:R1', k), sprintf('C%d:L1', k)); w(m, sprintf('C%d:R1', k), 'GND:L1');
    prev = sprintf('L%d:R1', k);
end
far = prev;
add(m, 'V33', lib('V'), 'v0', '3.3'); w(m, 'V33:R1', 'GND:L1');
add(m, 'Rtop', lib('R'), 'R', '1e9'); add(m, 'Rbot', lib('R'), 'R', '1e9');
w(m, 'V33:L1', 'Rtop:L1'); w(m, 'Rtop:R1', far); w(m, far, 'Rbot:L1'); w(m, 'Rbot:R1', 'GND:L1');
vMeas(m, 'vfar', far, 'GND:L1'); vMeas(m, 'vnear', 'Rs:R1', 'GND:L1');
drive(m, 'drv', 'Drv:R1', [0 0; 1e-9 0; 1.3e-9 3.3; 40e-9 3.3], 'V');
setSim(m, 25e-9, 'MaxStep', '5e-12', 'RelTol', '1e-5');
set_param([m '/Solver'], 'DoDC', 'on');            % start from the DC operating point (idle line)
o = sim(m); r(1).v = sig(o, 'vfar');
set_param([m '/Rtop'], 'R', '100'); set_param([m '/Rbot'], 'R', '100');
o = sim(m); r(2).v = sig(o, 'vfar');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('open: peak %.2f V, final-ish %.2f; terminated: start %.3f final %.3f, overshoot %.3f\n', ...
    max(r(1).v.y), r(1).v.y(end), r(2).v.y(1), r(2).v.y(end), max(r(2).v.y));

[f, ax] = newFig(1, 1.8);
ns = 1e9;
plot(ax, r(1).v.t*ns, r(1).v.y, 'Color', C('red'));
plot(ax, r(2).v.t*ns, r(2).v.y, 'Color', C('blue'));
yline(ax, 3.3, ':', 'Color', C('gray'), 'LineWidth', 1);
xlim(ax, [0 25]); ylim(ax, [-1 6.2]); ylabel(ax, 'V at receiver (V)'); xlabel(ax, 'time (ns)');
ttl(f, 'Q1.14  3.3 V driver (10 \Omega) into a 50 \Omega, 2 ns line: open end vs Thevenin termination (100 \Omega / 100 \Omega)');
[pk, ip] = max(r(1).v.y);
mark(ax, 5.5, interp1(r(1).v.t, r(1).v.y, 5.5e-9), 'open end: 5.5 V plateau = 2 \times 2.75 V incident (\Gamma = +1)', 0.04, 0.03, C('red'));
[mn, imn] = min(r(1).v.y(r(1).v.t > 6e-9)); tt = r(1).v.t(r(1).v.t > 6e-9);
mark(ax, tt(imn)*ns, mn, sprintf('rings to %.1f V (source \\Gamma = -0.67)', mn), 0.04, -0.05, C('red'));
mark(ax, 18, r(2).v.y(end), sprintf('terminated: clean step, settles at %.3f V', r(2).v.y(end)), 0.0, -0.3, C('blue'));
mark(ax, 0.5, r(2).v.y(1), sprintf('idle level %.3f V (driver low)', r(2).v.y(1)), 0.03, 0.12, C('blue'));
legend(ax, {'unterminated (far end open)', 'Thevenin 100 \Omega to 3.3 V / 100 \Omega to GND'}, 'Location', 'southeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q1_14');
end

% =========================================================================
%  Q1.15  Black box (4 V, 2k/2k): open, 10k load, 1k load  -> measure R_th
% =========================================================================
function q15(cfg)
m = newModel('q1_15_measure_thevenin');
add(m, 'V4', lib('V'), 'v0', '4');
add(m, 'Ra', lib('R'), 'R', '2e3'); add(m, 'Rb', lib('R'), 'R', '2e3');
add(m, 'Rdmm', lib('R'), 'R', '10e6');
add(m, 'S1', lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-12'); add(m, 'RL1', lib('R'), 'R', '10e3');
add(m, 'S2', lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-12'); add(m, 'RL2', lib('R'), 'R', '1e3');
w(m, 'V4:L1', 'Ra:L1'); w(m, 'Ra:R1', 'Rb:L1'); w(m, 'Rb:R1', 'GND:L1'); w(m, 'V4:R1', 'GND:L1');
w(m, 'Ra:R1', 'Rdmm:L1'); w(m, 'Rdmm:R1', 'GND:L1');
w(m, 'Ra:R1', 'S1:L1'); w(m, 'S1:R2', 'RL1:L1'); w(m, 'RL1:R1', 'GND:L1');
w(m, 'Ra:R1', 'S2:L1'); w(m, 'S2:R2', 'RL2:L1'); w(m, 'RL2:R1', 'GND:L1');
e = 1e-9;
drive(m, 's1', 'S1:R1', [0 0; 2e-3 0; 2e-3+e 1; 4e-3 1; 4e-3+e 0; 8e-3 0], '1');
drive(m, 's2', 'S2:R1', [0 0; 4e-3 0; 4e-3+e 1; 6e-3 1; 6e-3+e 0; 8e-3 0], '1');
vMeas(m, 'v', 'Ra:R1', 'GND:L1');
setSim(m, 8e-3, 'MaxStep', '1e-5');
o = sim(m); v = sig(o, 'v');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
g = @(t) interp1(v.t, v.y, t); voc = g(1e-3); v10 = g(3e-3); v1 = g(5e-3);
fprintf('Voc %.4f, V(10k) %.4f, V(1k) %.4f, Rth from 10k = %.1f ohm\n', voc, v10, v1, 10e3*(voc/v10 - 1));

[f, ax] = newFig(1, 1.6);
ms = 1e3;
plot(ax, v.t*ms, v.y, 'Color', C('blue'));
xlim(ax, [0 8]); ylim(ax, [0 2.6]); ylabel(ax, 'V_{terminals} (V)'); xlabel(ax, 'time (ms)');
ttl(f, 'Q1.15  Unknown source measured with a DMM: open circuit, then a 10 k\Omega load, then a 1 k\Omega load');
for x = [2 4 6], xline(ax, x, ':', 'Color', C('gray')); end
text(ax, 1, 2.45, 'open', 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('gray'));
text(ax, 3, 2.45, 'R_L = 10 k\Omega', 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('gray'));
text(ax, 5, 2.45, 'R_L = 1 k\Omega', 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('gray'));
text(ax, 7, 2.45, 'open', 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('gray'));
mark(ax, 1, voc, sprintf('V_{oc} = %.3f V  \\rightarrow  V_{th}', voc), 0.0, -0.35, C('dark'));
mark(ax, 3, v10, sprintf('%.3f V  \\rightarrow  R_{th} = 10k \\times (V_{oc}/V_L - 1) = %.2f k\\Omega', v10, 10*(voc/v10 - 1)), 0.0, -0.52, C('blue'));
mark(ax, 5, v1, sprintf('%.3f V = V_{oc}/2  \\rightarrow  R_L = R_{th} (half-voltage check)', v1), 0.02, -0.36, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_15');
end

% =========================================================================
%  Q1.16  Sine, square, triangle of 10 V peak into 100 ohm: rms and power
% =========================================================================
function q16(cfg)
m = newModel('q1_16_rms_power');
f0 = 50; t = linspace(0, 0.06, 6001)';
sq = 10*sign(sin(2*pi*f0*t)); sq(sq == 0) = 10;
tri = 10*(2/pi)*asin(sin(2*pi*f0*t));
W = {'sin', 10*sin(2*pi*f0*t); 'sqr', sq; 'tri', tri};
for k = 1:3
    n = W{k, 1};
    add(m, ['V' n], lib('CV')); add(m, ['R' n], lib('R'), 'R', '100');
    w(m, ['V' n ':R2'], 'GND:L1'); iMeas(m, ['i' n], ['V' n ':L1'], ['R' n ':L1']); w(m, ['R' n ':R1'], 'GND:L1');
    vMeas(m, ['v' n], ['R' n ':L1'], 'GND:L1');
    drive(m, n, ['V' n ':R1'], [t W{k, 2}], 'V');
end
setSim(m, 0.06, 'MaxStep', '1e-5');
o = sim(m);
for k = 1:3
    n = W{k, 1}; v = sig(o, ['v' n]); i = sig(o, ['i' n]);
    tt = linspace(0.02, 0.06, 40001)'; vv = interp1(v.t, v.y, tt); ii = interp1(i.t, i.y, tt);
    r(k).t = v.t; r(k).v = v.y; r(k).p = v.y.*interp1(i.t, i.y, v.t); %#ok<AGROW>
    r(k).rms = sqrt(mean(vv.^2)); r(k).P = mean(vv.*ii); r(k).avg = mean(abs(vv)); %#ok<AGROW>
    fprintf('%s: rms %.3f V, P %.3f W, avg|v| %.3f V, avg-meter reads %.3f V\n', n, r(k).rms, r(k).P, r(k).avg, 1.1107*r(k).avg);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);

[f, ax] = newFig(2, [1.5 1.2]);
cols = {C('blue'), C('red'), C('green')}; ms = 1e3;
for k = 1:3, plot(ax(1), r(k).t*ms, r(k).v, 'Color', cols{k}); end
for k = 1:3, yline(ax(1), r(k).rms, '--', 'Color', cols{k}, 'LineWidth', 1); end
xlim(ax(1), [0 40]); ylim(ax(1), [-15.5 14]); ylabel(ax(1), 'V (V)');
ttl(f, 'Q1.16  Three 10 V-peak, 50 Hz waveforms into 100 \Omega: same peak, different rms and power');
mark(ax(1), 26, r(2).rms, sprintf('square: rms = peak = %.2f V', r(2).rms), 0.02, 0.1, C('red'));
mark(ax(1), 33, r(1).rms, sprintf('sine: rms = 0.707 \\times peak = %.2f V', r(1).rms), 0.0, -0.12, C('blue'));
mark(ax(1), 37, r(3).rms, sprintf('triangle: rms = 0.577 \\times peak = %.2f V', r(3).rms), -0.02, -0.22, C('green'));
legend(ax(1), {'sine', 'square', 'triangle'}, 'Location', 'south', 'Box', 'off', 'Orientation', 'horizontal');
for k = 1:3, plot(ax(2), r(k).t*ms, r(k).p, 'Color', [cols{k} 0.55], 'LineWidth', 1.2); end
for k = 1:3, yline(ax(2), r(k).P, '-', 'Color', cols{k}, 'LineWidth', 2); end
xlim(ax(2), [0 40]); ylim(ax(2), [-0.1 1.25]); ylabel(ax(2), 'P (W)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 5, r(2).P, sprintf('square: average %.2f W', r(2).P), 0.02, 0.1, C('red'));
mark(ax(2), 15, r(1).P, sprintf('sine: %.2f W  (= V_{rms}^2/R)', r(1).P), 0.02, 0.2, C('blue'));
mark(ax(2), 31, r(3).P, sprintf('triangle: %.3f W', r(3).P), 0.02, -0.17, C('green'));
footer(f, m); exportFig(f, cfg, 'q1_16');
end

% =========================================================================
%  Q1.17  LDO PSRR: 5 V in with 100 Hz hum (200 mV pp) + 1 MHz ripple (50 mV pp)
% =========================================================================
function q17(cfg)
m = newModel('q1_17_ldo_psrr');
add(m, 'Vin', lib('CV')); add(m, 'Cin', lib('R'), 'R', '50');
add(m, 'Vout', lib('CV')); add(m, 'Rload', lib('R'), 'R', '33');
w(m, 'Vin:R2', 'GND:L1'); w(m, 'Vin:L1', 'Cin:L1'); w(m, 'Cin:R1', 'GND:L1');
w(m, 'Vout:R2', 'GND:L1'); w(m, 'Vout:L1', 'Rload:L1'); w(m, 'Rload:R1', 'GND:L1');
vMeas(m, 'vin', 'Vin:L1', 'GND:L1'); vMeas(m, 'vout', 'Vout:L1', 'GND:L1');
add(m, 'Hum', 'simulink/Sources/Sine Wave', 'Amplitude', '0.1', 'Frequency', num2str(2*pi*100));
add(m, 'Rip', 'simulink/Sources/Sine Wave', 'Amplitude', '0.025', 'Frequency', num2str(2*pi*1e6));
add(m, 'Sum', 'simulink/Math Operations/Sum', 'Inputs', '++');
add(m, 'Bias5', 'simulink/Math Operations/Bias', 'Bias', '5');
add(m, 'PSRR', 'simulink/Continuous/Transfer Fcn', 'Numerator', sprintf('1e-3*[%g 1]', 1/(2*pi*1e4)), ...
    'Denominator', sprintf('[%g 1]', 1/(2*pi*1e7)));
add(m, 'Bias33', 'simulink/Math Operations/Bias', 'Bias', '3.3');
add(m, 'S2PS_in', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V');
add(m, 'S2PS_out', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V');
add_line(m, 'Hum/1', 'Sum/1'); add_line(m, 'Rip/1', 'Sum/2');
add_line(m, 'Sum/1', 'Bias5/1'); add_line(m, 'Bias5/1', 'S2PS_in/1');
add_line(m, 'Sum/1', 'PSRR/1'); add_line(m, 'PSRR/1', 'Bias33/1'); add_line(m, 'Bias33/1', 'S2PS_out/1');
w(m, 'S2PS_in:R1', 'Vin:R1'); w(m, 'S2PS_out:R1', 'Vout:R1');
setSim(m, 12e-3, 'MaxStep', '2.5e-8', 'RelTol', '1e-7');
o = sim(m); vi = sig(o, 'vin'); vo = sig(o, 'vout');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = vo.t > 2e-3; hf = vo.t > 10e-3 & vo.t < 10.01e-3;
fprintf('Vin pp %.1f mV, Vout pp %.2f mV, Vout HF pp %.2f mV\n', 1e3*(max(vi.y)-min(vi.y)), 1e3*(max(vo.y(z))-min(vo.y(z))), ...
    1e3*(max(vo.y(hf))-min(vo.y(hf))));
% slow component of the output: average each 1 us
[f, ax] = newFig(3, [1.1 1.1 1.1]);
ms = 1e3;
envplot(ax(1), vi, C('dark'), 2e-3, 12e-3);
xlim(ax(1), [2 12]); ylim(ax(1), [4.85 5.15]); ylabel(ax(1), 'V_{in} (V)');
ttl(f, 'Q1.17  LDO 5 V \rightarrow 3.3 V: PSRR 60 dB at 100 Hz, 20 dB at 1 MHz');
mark(ax(1), 4.5, 5.1, 'input: 200 mV p-p hum at 100 Hz + 50 mV p-p ripple at 1 MHz (thick band)', 0.03, 0.02, C('dark'));
vo2 = vo; vo2.y = 1e3*(vo.y - 3.3); envplot(ax(2), vo2, C('blue'), 2e-3, 12e-3);
xlim(ax(2), [2 12]); ylim(ax(2), [-4 4]); ylabel(ax(2), 'V_{out} - 3.3 V (mV)');
mark(ax(2), 4.5, 2.6, 'output: 5 mV p-p (1 MHz ripple / 10)  +  0.2 mV p-p hum (/1000, hidden)', 0.03, 0.08, C('blue'));
zz = vo.t > 10e-3 & vo.t < 10.003e-3; us = @(t) (t - 10e-3)*1e6;
plot(ax(3), us(vi.t(zz)), 1e3*(vi.y(zz) - mean(vi.y(zz))), 'Color', C('dark'));
plot(ax(3), us(vo.t(zz)), 1e3*(vo.y(zz) - mean(vo.y(zz))), 'Color', C('blue'));
xlim(ax(3), [0 3]); ylim(ax(3), [-32 32]); ylabel(ax(3), 'ripple (mV)'); xlabel(ax(3), 'zoom: time (µs), at t = 10 ms');
mark(ax(3), 0.25, 25, 'in: 50 mV p-p at 1 MHz', 0.03, 0.0, C('dark'));
mark(ax(3), 1.25, 1e3*max(vo.y(zz) - mean(vo.y(zz))), 'out: 5 mV p-p  (20 dB = 10\times)', 0.04, 0.25, C('blue'));
legend(ax(3), {'input ripple', 'output ripple'}, 'Location', 'southeast', 'Box', 'off', 'Orientation', 'horizontal');
footer(f, m); exportFig(f, cfg, 'q1_17');
end

function envplot(ax, s, col, t0, t1)
% Min/max envelope in 5 us bins (shows a 1 MHz band on a millisecond axis).
edges = t0:5e-6:t1; [~, ~, b] = histcounts(s.t, edges); ok = b > 0;
lo = accumarray(b(ok), s.y(ok), [numel(edges)-1 1], @min, NaN);
hi = accumarray(b(ok), s.y(ok), [numel(edges)-1 1], @max, NaN);
tc = 1e3*(edges(1:end-1) + 2.5e-6)'; g = ~isnan(lo);
fill(ax, [tc(g); flipud(tc(g))], [lo(g); flipud(hi(g))], col, 'FaceAlpha', 0.35, 'EdgeColor', col, 'LineWidth', 0.5);
end

% =========================================================================
%  Q1.18  Generator (50 ohm) set to 0 dBm, 1 MHz: 50 ohm load vs 1 Mohm scope
% =========================================================================
function q18(cfg)
m = newModel('q1_18_generator_50ohm');
add(m, 'EMF', lib('CV')); add(m, 'Rs', lib('R'), 'R', '50');
add(m, 'Cs', lib('C'), 'c', '15e-12', 'c_unit', 'F');
add(m, 'Rscope', lib('R'), 'R', '1e6');
add(m, 'SW', lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-12'); add(m, 'Rterm', lib('R'), 'R', '50');
w(m, 'EMF:R2', 'GND:L1'); w(m, 'EMF:L1', 'Rs:L1');
w(m, 'Rs:R1', 'Rscope:L1'); w(m, 'Rscope:R1', 'GND:L1'); w(m, 'Rs:R1', 'Cs:L1'); w(m, 'Cs:R1', 'GND:L1');
w(m, 'Rs:R1', 'SW:L1'); w(m, 'SW:R2', 'Rterm:L1'); w(m, 'Rterm:R1', 'GND:L1');
vMeas(m, 'v', 'Rs:R1', 'GND:L1');
t = linspace(0, 6e-6, 6001)'; a = 2*sqrt(2)*sqrt(1e-3*50);   % EMF peak = 2 x 0.316 V
drive(m, 'emf', 'EMF:R1', [t a*sin(2*pi*1e6*t)], 'V');
e = 1e-12;
drive(m, 'sw', 'SW:R1', [0 1; 3e-6 1; 3e-6+e 0; 6e-6 0], '1');
setSim(m, 6e-6, 'MaxStep', '2e-9');
o = sim(m); v = sig(o, 'v');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
p1 = max(v.y(v.t > 1e-6 & v.t < 3e-6)); p2 = max(v.y(v.t > 4e-6));
fprintf('50 ohm: %.3f V peak (%.3f Vpp, %.3f Vrms), Hi-Z: %.3f V peak (%.3f Vpp)\n', p1, 2*p1, p1/sqrt(2), p2, 2*p2);
[f, ax] = newFig(1, 1.7);
us = 1e6;
plot(ax, v.t*us, v.y, 'Color', C('blue'));
xline(ax, 3, ':', 'Color', C('gray'));
text(ax, 1.5, 0.78, '50 \Omega terminator ON', 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('gray'));
text(ax, 4.5, 0.78, 'terminator OFF (scope 1 M\Omega only)', 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('gray'));
xlim(ax, [0 6]); ylim(ax, [-0.85 0.85]); ylabel(ax, 'V at scope (V)'); xlabel(ax, 'time (µs)');
ttl(f, 'Q1.18  Generator set to 0 dBm (50 \Omega output), 1 MHz: what the scope shows with and without 50 \Omega');
[~, i1] = max(v.y .* (v.t > 1e-6 & v.t < 2e-6)); [~, i2] = max(v.y .* (v.t > 4e-6 & v.t < 5e-6));
mark(ax, v.t(i1)*us, p1, sprintf('%.3f V peak = %.3f V p-p = 0.224 V rms = 0 dBm (as set)', p1, 2*p1), 0.03, -0.18, C('blue'));
mark(ax, v.t(i2)*us, p2, sprintf('%.3f V peak = %.2f V p-p: 2\\times (+6 dB)', p2, 2*p2), -0.03, 0.0, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_18');
end

% =========================================================================
%  Q1.19  10 MHz clock with 1 ns edges through 1 GHz / 350 MHz / 100 MHz bandwidth
% =========================================================================
function q19(cfg)
m = newModel('q1_19_rise_time_bw');
add(m, 'Clk', lib('CV')); w(m, 'Clk:R2', 'GND:L1');
bw = [1e9 350e6 100e6]; tags = {'a', 'b', 'c'};
for k = 1:3
    c = 1/(2*pi*bw(k)*50);
    add(m, ['R' tags{k}], lib('R'), 'R', '50');
    add(m, ['C' tags{k}], lib('C'), 'c', num2str(c), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Clk:L1', ['R' tags{k} ':L1']); w(m, ['R' tags{k} ':R1'], ['C' tags{k} ':L1']); w(m, ['C' tags{k} ':R1'], 'GND:L1');
    vMeas(m, ['v' tags{k}], ['C' tags{k} ':L1'], 'GND:L1');
end
vMeas(m, 'vs', 'Clk:L1', 'GND:L1');
T = 100e-9; e = 1.25e-9; tu = [0 0];
for k = 0:2, t0 = 5e-9 + k*T; tu = [tu; t0 0; t0+e 3.3; t0+T/2 3.3; t0+T/2+e 0]; end %#ok<AGROW>
drive(m, 'clk', 'Clk:R1', [tu; 400e-9 0], 'V');
setSim(m, 220e-9, 'MaxStep', '5e-12');
o = sim(m); vs = sig(o, 'vs');
for k = 1:3, r(k) = sig(o, ['v' tags{k}]); end %#ok<AGROW>
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tr = @(s) diff(arrayfun(@(lv) s.t(find(s.y >= lv & s.t > 100e-9 & s.t < 150e-9, 1)), [0.33 2.97]));
trs = tr(vs); for k = 1:3, trk(k) = tr(r(k)); end %#ok<AGROW>
fprintf('tr source %.3f ns; 1G %.3f, 350M %.3f, 100M %.3f ns\n', 1e9*trs, 1e9*trk);

[f, ax] = newFig(2, [1 1.6]);
ns = 1e9; cols = {C('green'), C('blue'), C('red')};
plot(ax(1), vs.t*ns, vs.y, 'Color', C('dark'), 'LineWidth', 1);
plot(ax(1), r(3).t*ns, r(3).y, 'Color', C('red'));
xlim(ax(1), [0 220]); ylim(ax(1), [-0.4 3.9]); ylabel(ax(1), 'V (V)');
ttl(f, 'Q1.19  10 MHz, 3.3 V clock with 1 ns edges seen through 1 GHz, 350 MHz and 100 MHz bandwidth');
mark(ax(1), 30, 3.3, '10 MHz clock (period 100 ns)', 0.02, -0.25, C('dark'));
z = vs.t > 103e-9 & vs.t < 115e-9; sh = @(t) t*ns - 105;
plot(ax(2), sh(vs.t(z)), vs.y(z), '--', 'Color', C('dark'), 'LineWidth', 1.2);
for k = 1:3, zk = r(k).t > 103e-9 & r(k).t < 115e-9; plot(ax(2), sh(r(k).t(zk)), r(k).y(zk), 'Color', cols{k}); end
yline(ax(2), 0.33, ':', '10 %', 'Color', C('gray')); yline(ax(2), 2.97, ':', '90 %', 'Color', C('gray'), 'LabelVerticalAlignment', 'bottom');
xlim(ax(2), [-1 9]); ylim(ax(2), [-0.2 3.6]); ylabel(ax(2), 'V (V)'); xlabel(ax(2), 'zoom on one rising edge: time (ns)');
bwname = {'1 GHz', '350 MHz', '100 MHz'};
for k = 1:3
    tx = r(k).t(find(r(k).y >= 1.65 & r(k).t > 100e-9, 1));
    mark(ax(2), sh(tx), 1.65, sprintf('%s: t_r = %.2f ns', bwname{k}, 1e9*trk(k)), 0.12, 0.38 - 0.17*k, cols{k});
end
legend(ax(2), {'source (1.00 ns)', '1 GHz', '350 MHz', '100 MHz'}, 'Location', 'southeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q1_19');
end

% =========================================================================
%  Q1.20  3.3 V LVCMOS driver -> trace (20 nH) -> receiver (15 pF): levels and margins
% =========================================================================
function q20(cfg)
m = newModel('q1_20_logic_levels');
add(m, 'Drv', lib('CV')); add(m, 'Rs', lib('R'), 'R', '33');
add(m, 'Ltr', lib('L'), 'l', '20e-9', 'l_unit', 'H');
add(m, 'Cin', lib('C'), 'c', '15e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Drv:R2', 'GND:L1'); w(m, 'Drv:L1', 'Rs:L1'); w(m, 'Rs:R1', 'Ltr:L1'); w(m, 'Ltr:R1', 'Cin:L1'); w(m, 'Cin:R1', 'GND:L1');
vMeas(m, 'v', 'Cin:L1', 'GND:L1');
T = 40e-9; e = 1e-9; tu = [0 0];
for k = 0:2, t0 = 5e-9 + k*T; tu = [tu; t0 0; t0+e 3.3; t0+T/2 3.3; t0+T/2+e 0]; end %#ok<AGROW>
drive(m, 'd', 'Drv:R1', [tu; 200e-9 0], 'V');
setSim(m, 100e-9, 'MaxStep', '2e-11');
o = sim(m); v = sig(o, 'v');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('peak %.2f V, min %.2f V\n', max(v.y), min(v.y));
[f, ax] = newFig(1, 1.9);
ns = 1e9;
patch(ax, [0 100 100 0], [2.0 2.0 4.6 4.6], C('green'), 'FaceAlpha', 0.07, 'EdgeColor', 'none', 'HandleVisibility', 'off');
patch(ax, [0 100 100 0], [0.8 0.8 2.0 2.0], C('orange'), 'FaceAlpha', 0.10, 'EdgeColor', 'none', 'HandleVisibility', 'off');
patch(ax, [0 100 100 0], [-1.2 -1.2 0.8 0.8], C('blue'), 'FaceAlpha', 0.07, 'EdgeColor', 'none', 'HandleVisibility', 'off');
plot(ax, v.t*ns, v.y, 'Color', C('dark'));
yline(ax, 3.5, '--', 'Color', C('red'), 'LineWidth', 1.2);
yline(ax, -0.5, ':', 'Color', C('red'), 'LineWidth', 1);
xlim(ax, [0 100]); ylim(ax, [-1.2 4.6]); ylabel(ax, 'V at receiver (V)'); xlabel(ax, 'time (ns)');
ttl(f, 'Q1.20  3.3 V LVCMOS output through 33 \Omega + 20 nH into 15 pF: logic levels and noise margins');
text(ax, 99, 2.15, 'valid HIGH  (V_{IH} = 2.0 V)', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'FontSize', 8, 'Color', C('green'));
text(ax, 99, 1.4, 'undefined 0.8-2.0 V', 'HorizontalAlignment', 'right', 'FontSize', 8, 'Color', C('orange'));
text(ax, 99, 0.65, 'valid LOW  (V_{IL} = 0.8 V)', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top', 'FontSize', 8, 'Color', C('blue'));
text(ax, 99, 3.55, '74HC at 5 V needs V_{IH} = 3.5 V', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'FontSize', 8, 'Color', C('red'));
text(ax, 99, -0.55, 'abs. max -0.5 V', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top', 'FontSize', 7.5, 'Color', C('red'));
[pk, ip] = max(v.y); [mn, imn] = min(v.y);
mark(ax, v.t(ip)*ns, pk, sprintf('overshoot %.2f V (L-C ringing)', pk), 0.04, 0.09, C('dark'));
mark(ax, v.t(imn)*ns, mn, sprintf('undershoot %.2f V', mn), 0.04, 0.02, C('dark'));
mark(ax, 20, 3.3, 'settles at 3.3 V: never reaches 3.5 V \rightarrow 74HC sees "maybe"', 0.02, -0.17, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_20');
end

% =========================================================================
%  Q1.21  Exercise 1.17: 10 V step into R1 = R2 = 10k, C = 0.1 uF
% =========================================================================
function q21(cfg)
m = newModel('q1_21_rc_thevenin');
add(m, 'Vin', lib('CV')); add(m, 'R1', lib('R'), 'R', '10e3'); add(m, 'R2', lib('R'), 'R', '10e3');
add(m, 'C', lib('C'), 'c', '0.1e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Vin:R2', 'GND:L1'); w(m, 'Vin:L1', 'R1:L1'); w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'GND:L1');
iMeas(m, 'ic', 'R1:R1', 'C:L1'); w(m, 'C:R1', 'GND:L1');
vMeas(m, 'vc', 'R1:R1', 'GND:L1'); vMeas(m, 'vin', 'Vin:L1', 'GND:L1');
e = 1e-8;
drive(m, 'vin', 'Vin:R1', [0 0; 1e-3 0; 1e-3+e 10; 5e-3 10; 5e-3+e 0; 10e-3 0], 'V');
setSim(m, 8e-3, 'MaxStep', '2e-6');
o = sim(m); vc = sig(o, 'vc'); vi = sig(o, 'vin'); ic = sig(o, 'ic');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
g = @(t) interp1(vc.t, vc.y, t);
t10 = vc.t(find(vc.y >= 0.5 & vc.t > 1e-3, 1)); t90 = vc.t(find(vc.y >= 4.5 & vc.t > 1e-3, 1));
fprintf('V(tau)=%.3f V(5tau)=%.3f tr=%.3f ms Ic0=%.3f mA\n', g(1.5e-3), g(3.5e-3), 1e3*(t90-t10), 1e3*max(ic.y));
[f, ax] = newFig(2, [1.6 1]);
ms = 1e3;
plot(ax(1), vi.t*ms, vi.y, '--', 'Color', C('gray'), 'LineWidth', 1.1);
plot(ax(1), vc.t*ms, vc.y, 'Color', C('blue'));
yline(ax(1), 5, ':', 'Color', C('dark'), 'LineWidth', 1);
xlim(ax(1), [0 8]); ylim(ax(1), [-0.5 11]); ylabel(ax(1), 'V (V)');
ttl(f, 'Q1.21  10 V step into R_1 = R_2 = 10 k\Omega, C = 0.1 µF  \rightarrow  Thevenin: 5 V behind 5 k\Omega, \tau = 0.5 ms');
mark(ax(1), 1.5, g(1.5e-3), sprintf('t = \\tau = 0.5 ms: %.2f V (63%% of 5 V)', g(1.5e-3)), 0.04, -0.12, C('blue'));
mark(ax(1), 3.5, g(3.5e-3), sprintf('5\\tau: %.2f V (99.3%%)  -  not 10 V!', g(3.5e-3)), 0.03, 0.12, C('blue'));
mark(ax(1), 5.5, g(5.5e-3), sprintf('input off: decays to 37%% (%.2f V) after \\tau', g(5.5e-3)), 0.04, 0.1, C('blue'));
mark(ax(1), 2.5, 10, 'V_{in} step 10 V', 0.03, -0.06, C('gray'));
plot(ax(2), ic.t*ms, 1e3*ic.y, 'Color', C('red'));
xlim(ax(2), [0 8]); ylim(ax(2), [-1.2 1.2]); ylabel(ax(2), 'I_C (mA)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 1.0, 1e3*max(ic.y), sprintf('I_C = 10 V / 10 k\\Omega = %.2f mA at t = 0^+', 1e3*max(ic.y)), 0.04, -0.15, C('red'));
mark(ax(2), 5.0, 1e3*min(ic.y), 'discharge: -5 V / 5 k\Omega = -1 mA', 0.04, 0.2, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_21');
end

% =========================================================================
%  Q1.22  Hot-plug inrush: 12 V into 220 uF through 0.2 ohm vs 5 ms soft-start
% =========================================================================
function q22(cfg)
m = newModel('q1_22_inrush');
add(m, 'Vs', lib('CV')); add(m, 'Rp', lib('R'), 'R', '0.2');
add(m, 'Cb', lib('C'), 'c', '220e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Vs:R2', 'GND:L1'); w(m, 'Vs:L1', 'Rp:L1'); iMeas(m, 'i', 'Rp:R1', 'Cb:L1'); w(m, 'Cb:R1', 'GND:L1');
vMeas(m, 'vc', 'Cb:L1', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 1e-3 0; 1.001e-3 12; 20e-3 12], 'V');
setSim(m, 12e-3, 'MaxStep', '2e-7');
o = sim(m); r(1).i = sig(o, 'i'); r(1).v = sig(o, 'vc');
set_param(m, 'StopTime', '12e-3');
hws = get_param(m, 'ModelWorkspace'); assignin(hws, 'u_vs', [0 0; 1e-3 0; 6e-3 12; 20e-3 12]);
o = sim(m); r(2).i = sig(o, 'i'); r(2).v = sig(o, 'vc');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('hard: Ipk %.1f A; soft: Ipk %.3f A\n', max(r(1).i.y), max(r(2).i.y));
[f, ax] = newFig(3, [1.3 1 1]);
ms = 1e3;
plot(ax(1), r(1).i.t*ms, r(1).i.y, 'Color', C('red'));
xlim(ax(1), [0.9 1.4]); ylim(ax(1), [-3 66]); ylabel(ax(1), 'I_{inrush} (A)'); xlabel(ax(1), 'time (ms)  - hard hot-plug, zoomed');
ttl(f, 'Q1.22  12 V hot-plug into 220 µF through 0.2 \Omega (cable + connector + ESR): hard switch vs 5 ms soft-start');
mark(ax(1), 1.001, max(r(1).i.y), sprintf('peak %.0f A = 12 V / 0.2 \\Omega', max(r(1).i.y)), 0.06, -0.05, C('red'));
mark(ax(1), 1.044, max(r(1).i.y)*exp(-1), '\tau = 0.2 \Omega \times 220 µF = 44 µs (37%)', 0.06, 0.05, C('red'));
plot(ax(2), r(2).v.t*ms, r(2).v.y, 'Color', C('green'));
xlim(ax(2), [0 12]); ylim(ax(2), [-1 14]); ylabel(ax(2), 'V_C (V)');
mark(ax(2), 6, 12, 'soft-start: V_C ramps 0 \rightarrow 12 V in 5 ms (2.4 V/ms)', 0.03, -0.3, C('green'));
plot(ax(3), r(2).i.t*ms, 1e3*r(2).i.y, 'Color', C('blue'));
xlim(ax(3), [0 12]); ylim(ax(3), [-50 700]); ylabel(ax(3), 'I (mA)'); xlabel(ax(3), 'time (ms)');
mark(ax(3), 3.5, 1e3*interp1(r(2).i.t, r(2).i.y, 3.5e-3), sprintf('I = C dV/dt = 220 µF \\times 2.4 V/ms = %.0f mA (\\approx110\\times less)', 1e3*max(r(2).i.y)), 0.03, -0.3, C('blue'));
footer(f, m); exportFig(f, cfg, 'q1_22');
end

% =========================================================================
%  Q1.23  RC delay 15k / 1 nF into a Schmitt buffer (VT+ 1.8 V, VT- 1.1 V at 3.3 V)
% =========================================================================
function q23(cfg)
m = newModel('q1_23_rc_delay');
add(m, 'Vin', lib('CV')); add(m, 'R', lib('R'), 'R', '15e3');
add(m, 'C', lib('C'), 'c', '1e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Vin:R2', 'GND:L1'); w(m, 'Vin:L1', 'R:L1'); w(m, 'R:R1', 'C:L1'); w(m, 'C:R1', 'GND:L1');
vMeas(m, 'vrc', 'C:L1', 'GND:L1'); vMeas(m, 'vin', 'Vin:L1', 'GND:L1');
add(m, 'Schmitt', 'simulink/Discontinuities/Relay', 'OnSwitchValue', '1.8', 'OffSwitchValue', '1.1', ...
    'OnOutputValue', '3.3', 'OffOutputValue', '0');
add_line(m, 'PS2S_vrc/1', 'Schmitt/1'); logSig(m, 'vout', 'Schmitt/1');
e = 1e-9;
drive(m, 'vin', 'Vin:R1', [0 0; 10e-6 0; 10e-6+e 3.3; 60e-6 3.3; 60e-6+e 0; 200e-6 0], 'V');
setSim(m, 130e-6, 'MaxStep', '1e-8');
o = sim(m); vr = sig(o, 'vrc'); vi = sig(o, 'vin'); vo = sig(o, 'vout');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tu = vo.t(find(vo.y > 1.65, 1)); td = vo.t(find(vo.y < 1.65 & vo.t > tu, 1));
fprintf('rise delay %.2f us, fall delay %.2f us, out width %.2f us\n', 1e6*(tu-10e-6), 1e6*(td-60e-6), 1e6*(td-tu));
[f, ax] = newFig(2, [1.7 1]);
us = 1e6;
plot(ax(1), vi.t*us, vi.y, '--', 'Color', C('gray'), 'LineWidth', 1.1);
plot(ax(1), vr.t*us, vr.y, 'Color', C('blue'));
yline(ax(1), 1.8, ':', 'V_{T+} 1.8 V', 'Color', C('red'), 'LabelHorizontalAlignment', 'left');
yline(ax(1), 1.1, ':', 'V_{T-} 1.1 V', 'Color', C('red'), 'LabelHorizontalAlignment', 'left', 'LabelVerticalAlignment', 'bottom');
xlim(ax(1), [0 130]); ylim(ax(1), [-0.3 3.8]); ylabel(ax(1), 'V (V)');
ttl(f, 'Q1.23  RC delay: 15 k\Omega + 1 nF (\tau = 15 µs) into a Schmitt buffer at 3.3 V');
mark(ax(1), tu*us, 1.8, sprintf('crosses V_{T+} after %.1f µs = \\tau ln(3.3/1.5)', 1e6*(tu-10e-6)), 0.04, 0.1, C('blue'));
mark(ax(1), td*us, 1.1, sprintf('crosses V_{T-} after %.1f µs = \\tau ln(3.3/1.1)', 1e6*(td-60e-6)), 0.04, 0.15, C('blue'));
plot(ax(2), vi.t*us, vi.y, '--', 'Color', C('gray'), 'LineWidth', 1.1);
plot(ax(2), vo.t*us, vo.y, 'Color', C('red'));
xlim(ax(2), [0 130]); ylim(ax(2), [-0.4 4.2]); ylabel(ax(2), 'V_{out} (V)'); xlabel(ax(2), 'time (µs)');
mark(ax(2), (tu+td)/2*us, 3.3, sprintf('output %.1f µs wide (input 50 µs): asymmetric thresholds stretch the pulse', 1e6*(td-tu)), -0.08, 0.1, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_23');
end

% =========================================================================
%  Q1.24  Decoupling: 0.2 A, 20 ns load burst on 3.3 V behind 10 nH of supply inductance
% =========================================================================
function q24(cfg)
m = newModel('q1_24_decoupling');
add(m, 'Vreg', lib('V'), 'v0', '3.3'); add(m, 'Lp', lib('L'), 'l', '10e-9', 'l_unit', 'H', 'r', '0.02', 'r_unit', 'Ohm');
add(m, 'Cd', lib('C'), 'c', '100e-9', 'c_unit', 'F', 'r', '0.02', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3');
add(m, 'Lm', lib('L'), 'l', '1e-9', 'l_unit', 'H');
add(m, 'Load', lib('CI'));
w(m, 'Vreg:R1', 'GND:L1'); w(m, 'Vreg:L1', 'Lp:L1');
w(m, 'Lp:R1', 'Load:R2'); w(m, 'Load:L1', 'GND:L1');
w(m, 'Lp:R1', 'Lm:L1'); w(m, 'Lm:R1', 'Cd:L1'); w(m, 'Cd:R1', 'GND:L1');
% on-die + package capacitance at the load node (every chip has some; also keeps the network well-posed)
add(m, 'Cdie', lib('C'), 'c', '0.5e-9', 'c_unit', 'F', 'r', '0.3', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3');
w(m, 'Lp:R1', 'Cdie:L1'); w(m, 'Cdie:R1', 'GND:L1');
vMeas(m, 'v', 'Lp:R1', 'GND:L1');
e = 2e-9;
drive(m, 'i', 'Load:R1', [0 0; 10e-9 0; 10e-9+e 0.2; 30e-9 0.2; 30e-9+e 0; 200e-9 0], 'A');
setSim(m, 100e-9, 'MaxStep', '5e-11');
cs = {'1e-15', '10e-9', '100e-9'};
for k = 1:3
    set_param([m '/Cd'], 'c', cs{k}); o = sim(m); r(k).v = sig(o, 'v'); %#ok<AGROW>
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:3, fprintf('C=%s: min %.3f V max %.3f\n', cs{k}, min(r(k).v.y), max(r(k).v.y)); end
[f, ax] = newFig(1, 1.9);
ns = 1e9; cols = {C('red'), C('orange'), C('blue')};
area(ax, [10 30], [4.9 4.9], 'BaseValue', 1.9, 'FaceColor', [0.9 0.9 0.9], 'EdgeColor', 'none', 'HandleVisibility', 'off');
for k = 1:3, plot(ax, r(k).v.t*ns, r(k).v.y, 'Color', cols{k}); end
yline(ax, 3.3*0.95, ':', '-5 % (3.135 V)', 'Color', C('gray'), 'LabelHorizontalAlignment', 'left');
xlim(ax, [0 100]); ylim(ax, [1.9 4.9]); ylabel(ax, 'V at the chip (V)'); xlabel(ax, 'time (ns)');
ttl(f, 'Q1.24  0.2 A, 20 ns load burst on a 3.3 V rail fed through 10 nH: no decap vs 10 nF vs 100 nF');
text(ax, 20, 4.8, 'load = 0.2 A', 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('gray'));
[mn, i1] = min(r(1).v.y); mark(ax, r(1).v.t(i1)*ns, mn, sprintf('no decap: %.2f V to %.2f V (10 nH rings with the die capacitance)', mn, max(r(1).v.y)), 0.04, -0.03, C('red'));
[mn, i2] = min(r(2).v.y); mark(ax, r(2).v.t(i2)*ns, mn, sprintf('10 nF: %.2f V  (Q/C = 4 nC / 10 nF = 0.4 V)', mn), 0.05, -0.04, C('orange'));
[mn, i3] = min(r(3).v.y); mark(ax, r(3).v.t(i3)*ns, mn, sprintf('100 nF: %.2f V  (Q/C is only 40 mV; ESL + ringing add the rest)', mn), 0.05, 0.3, C('blue'));
legend(ax, {'no decoupling', '10 nF', '100 nF'}, 'Location', 'northeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q1_24');
end

% =========================================================================
%  Q1.25  Bleeder: 47 uF charged to 325 V, 220k vs 100k bleeder
% =========================================================================
function q25(cfg)
m = newModel('q1_25_bleeder');
add(m, 'C', lib('C'), 'c', '47e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '325');
add(m, 'Rb', lib('R'), 'R', '220e3');
w(m, 'C:L1', 'Rb:L1'); w(m, 'Rb:R1', 'GND:L1'); w(m, 'C:R1', 'GND:L1');
vMeas(m, 'v', 'C:L1', 'GND:L1');
setSim(m, 60, 'MaxStep', '0.02');
o = sim(m); r(1).v = sig(o, 'v');
set_param([m '/Rb'], 'R', '100e3'); o = sim(m); r(2).v = sig(o, 'v');
set_param([m '/Rb'], 'R', '220e3');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t50 = arrayfun(@(k) r(k).v.t(find(r(k).v.y <= 50, 1)), 1:2);
fprintf('t(50V): 220k %.2f s, 100k %.2f s; V(tau)=%.1f\n', t50, interp1(r(1).v.t, r(1).v.y, 10.34));
[f, ax] = newFig(1, 1.8);
plot(ax, r(1).v.t, r(1).v.y, 'Color', C('red'));
plot(ax, r(2).v.t, r(2).v.y, 'Color', C('blue'));
yline(ax, 50, '--', 'Color', C('green'), 'LineWidth', 1.2);
text(ax, 59, 54, 'safe to touch: < 50 V', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'FontSize', 8, 'Color', C('green'));
xlim(ax, [0 60]); ylim(ax, [0 350]); ylabel(ax, 'V_{bus} (V)'); xlabel(ax, 'time after power-off (s)');
ttl(f, 'Q1.25  47 µF bulk capacitor at 325 V after unplugging: 220 k\Omega vs 100 k\Omega bleeder');
mark(ax, 0, 325, '325 V, ½CV² = 2.5 J stored', 0.03, -0.04, C('dark'));
mark(ax, 10.34, interp1(r(1).v.t, r(1).v.y, 10.34), '\tau = 220 k\Omega \times 47 µF = 10.3 s: 37% = 120 V', 0.04, 0.1, C('red'));
mark(ax, t50(1), 50, sprintf('220 k\\Omega: < 50 V after %.1f s', t50(1)), 0.04, 0.17, C('red'));
mark(ax, t50(2), 50, sprintf('100 k\\Omega: %.1f s (but 1.06 W at 325 V)', t50(2)), 0.03, -0.1, C('blue'));
legend(ax, {'220 k\Omega bleeder (0.48 W)', '100 k\Omega bleeder (1.06 W)'}, 'Location', 'northeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q1_25');
end

% =========================================================================
%  Q1.26  Differentiator: 1 pF + 50 ohm (RC = 50 ps), 5 V steps at 1, 0.5, 0.25 V/ns
% =========================================================================
function q26(cfg)
m = newModel('q1_26_differentiator');
tr = [5e-9 10e-9 20e-9]; tg = {'a', 'b', 'c'};
for k = 1:3
    add(m, ['V' tg{k}], lib('CV')); add(m, ['C' tg{k}], lib('C'), 'c', '1e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['R' tg{k}], lib('R'), 'R', '50');
    w(m, ['V' tg{k} ':R2'], 'GND:L1'); w(m, ['V' tg{k} ':L1'], ['C' tg{k} ':L1']); w(m, ['C' tg{k} ':R1'], ['R' tg{k} ':L1']);
    w(m, ['R' tg{k} ':R1'], 'GND:L1');
    vMeas(m, ['o' tg{k}], ['R' tg{k} ':L1'], 'GND:L1'); vMeas(m, ['i' tg{k}], ['V' tg{k} ':L1'], 'GND:L1');
    drive(m, ['s' tg{k}], ['V' tg{k} ':R1'], [0 0; 5e-9 0; 5e-9+tr(k) 5; 100e-9 5], 'V');
end
setSim(m, 40e-9, 'MaxStep', '2e-12');
o = sim(m);
for k = 1:3, r(k).o = sig(o, ['o' tg{k}]); r(k).i = sig(o, ['i' tg{k}]); end %#ok<AGROW>
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:3, fprintf('%g V/ns: plateau %.1f mV\n', 5/(tr(k)*1e9), 1e3*interp1(r(k).o.t, r(k).o.y, 5e-9 + tr(k)/2)); end
[f, ax] = newFig(2, [1 1.5]);
ns = 1e9; cols = {C('red'), C('orange'), C('blue')};
for k = 1:3, plot(ax(1), r(k).i.t*ns, r(k).i.y, 'Color', cols{k}); end
xlim(ax(1), [0 35]); ylim(ax(1), [-0.4 5.8]); ylabel(ax(1), 'V_{in} (V)');
ttl(f, 'Q1.26  RC differentiator, C = 1 pF, R = 50 \Omega (RC = 50 ps): 5 V steps with three slew rates');
mark(ax(1), 7.5, 2.5, '1 V/ns', 0.02, 0.22, C('red')); mark(ax(1), 15, 5, '0.5 V/ns', 0.02, -0.25, C('orange'));
mark(ax(1), 20, 3.75, '0.25 V/ns', 0.03, -0.25, C('blue'));
for k = 1:3, plot(ax(2), r(k).o.t*ns, 1e3*r(k).o.y, 'Color', cols{k}); end
xlim(ax(2), [0 35]); ylim(ax(2), [-5 62]); ylabel(ax(2), 'V_{out} (mV)'); xlabel(ax(2), 'time (ns)');
for k = 1:3
    pl = 1e3*interp1(r(k).o.t, r(k).o.y, 5e-9 + tr(k)/2);
    mark(ax(2), (5e-9 + tr(k)/2)*ns, pl, sprintf('%.1f mV = RC \\times %.2g V/ns, lasts %g ns', pl, 5/(tr(k)*1e9), tr(k)*1e9), 0.06, 0.08, cols{k});
end
footer(f, m); exportFig(f, cfg, 'q1_26');
end

% =========================================================================
%  Q1.27  PWM DAC: 3.3 V, 10 kHz, 50 % into 10k + 1 uF (tau 10 ms) vs 10k + 10 nF (tau 0.1 ms)
% =========================================================================
function q27(cfg)
m = newModel('q1_27_pwm_dac');
add(m, 'Pwm', lib('CV')); w(m, 'Pwm:R2', 'GND:L1');
cs = [1e-6 10e-9]; tg = {'a', 'b'};
for k = 1:2
    add(m, ['R' tg{k}], lib('R'), 'R', '10e3');
    add(m, ['C' tg{k}], lib('C'), 'c', num2str(cs(k)), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Pwm:L1', ['R' tg{k} ':L1']); w(m, ['R' tg{k} ':R1'], ['C' tg{k} ':L1']); w(m, ['C' tg{k} ':R1'], 'GND:L1');
    vMeas(m, ['v' tg{k}], ['C' tg{k} ':L1'], 'GND:L1');
end
vMeas(m, 'pwm', 'Pwm:L1', 'GND:L1');
T = 100e-6; e = 50e-9; n = 700; tu = zeros(4*n, 2);
for k = 0:n-1
    t0 = k*T; tu(4*k+1:4*k+4, :) = [t0 0; t0+e 3.3; t0+T/2 3.3; t0+T/2+e 0];
end
drive(m, 'pwm', 'Pwm:R1', tu, 'V');
setSim(m, 60e-3, 'MaxStep', '1e-6');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb'); vp = sig(o, 'pwm');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = va.t > 59.8e-3; zb = vb.t > 59.8e-3;
fprintf('tau10ms: avg %.3f, ripple %.2f mV; tau0.1ms: ripple %.0f mV; V(10ms)=%.3f\n', mean(va.y(z)), 1e3*(max(va.y(z))-min(va.y(z))), ...
    1e3*(max(vb.y(zb))-min(vb.y(zb))), interp1(va.t, va.y, 10e-3));
[f, ax] = newFig(3, [1.4 1 1]);
ms = 1e3;
plot(ax(1), vb.t*ms, vb.y, 'Color', [C('orange') 0.6], 'LineWidth', 0.8);
plot(ax(1), va.t*ms, va.y, 'Color', C('blue'));
xlim(ax(1), [0 60]); ylim(ax(1), [-0.2 3.6]); ylabel(ax(1), 'V_{DAC} (V)'); xlabel(ax(1), 'time (ms)');
ttl(f, 'Q1.27  PWM DAC (3.3 V, 10 kHz, 50 %): 10 k\Omega + 1 µF (\tau = 10 ms) vs 10 k\Omega + 10 nF (\tau = 0.1 ms)');
mark(ax(1), 10, interp1(va.t, va.y, 10e-3), sprintf('\\tau = 10 ms: %.2f V (63%% of 1.65 V)', interp1(va.t, va.y, 10e-3)), 0.03, -0.18, C('blue'));
mark(ax(1), 50, mean(va.y(z)), sprintf('settles to %.3f V = D \\times 3.3 V after ~5\\tau = 50 ms', mean(va.y(z))), -0.03, 0.22, C('blue'));
mark(ax(1), 30, 2.05, '\tau = 0.1 ms: settles at once, but a thick ripple band', 0.03, 0.27, C('orange'));
legend(ax(1), {'10 k\Omega + 10 nF', '10 k\Omega + 1 µF'}, 'Location', 'southeast', 'Box', 'off');
t0z = 59.7e-3; us = @(t) (t - t0z)*1e6;
zz = va.t > t0z; rpa = 1e3*(max(va.y(z)) - min(va.y(z)));
plot(ax(2), us(va.t(zz)), 1e3*(va.y(zz) - mean(va.y(z))), 'Color', C('blue'));
xlim(ax(2), [0 300]); ylim(ax(2), [-8 8]); ylabel(ax(2), 'ripple (mV)');
mark(ax(2), 75, 1e3*(interp1(va.t, va.y, t0z + 75e-6) - mean(va.y(z))), sprintf('\\tau = 10 ms >> T: triangle, %.1f mV p-p = V D(1-D) T/\\tau', rpa), 0.04, 0.3, C('blue'));
zb2 = vb.t > t0z; rpb = max(vb.y(zb2)) - min(vb.y(zb2));
plot(ax(3), us(vb.t(zb2)), vb.y(zb2), 'Color', C('orange'));
xlim(ax(3), [0 300]); ylim(ax(3), [0.8 2.5]); ylabel(ax(3), 'V (V)'); xlabel(ax(3), 'zoom on the last 0.3 ms: time (µs)');
[~, ib] = max(vb.y(zb2)); tb = vb.t(zb2);
mark(ax(3), us(tb(ib)), max(vb.y(zb2)), sprintf('\\tau = 0.1 ms \\approx T: exponentials, %.2f V p-p ripple', rpb), 0.06, 0.0, C('orange'));
footer(f, m); exportFig(f, cfg, 'q1_27');
end

% =========================================================================
%  Q1.28  Soft-start: 2 uA into 10 nF (compliance 3 V) vs 3 V through 1.5 Mohm into 10 nF
% =========================================================================
function q28(cfg)
m = newModel('q1_28_softstart_ramp');
add(m, 'Iss', lib('CI')); add(m, 'Css', lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Dcl', lib('D'), 'Vf', '0.6', 'Ron', '1', 'Goff', '1e-12'); add(m, 'Vcl', lib('V'), 'v0', '2.4');
% source current INTO the capacitor
w(m, 'Iss:R2', 'GND:L1'); w(m, 'Iss:L1', 'Css:L1'); w(m, 'Css:R1', 'GND:L1');
w(m, 'Css:L1', 'Dcl:L1'); w(m, 'Dcl:R1', 'Vcl:L1'); w(m, 'Vcl:R1', 'GND:L1');
add(m, 'V3', lib('V'), 'v0', '3'); add(m, 'Rrc', lib('R'), 'R', '1.5e6');
add(m, 'Crc', lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Sw', lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-12');
w(m, 'V3:R1', 'GND:L1'); w(m, 'V3:L1', 'Sw:L1'); w(m, 'Sw:R2', 'Rrc:L1'); w(m, 'Rrc:R1', 'Crc:L1'); w(m, 'Crc:R1', 'GND:L1');
vMeas(m, 'vss', 'Css:L1', 'GND:L1'); vMeas(m, 'vrc', 'Crc:L1', 'GND:L1');
drive(m, 'iss', 'Iss:R1', [0 0; 1e-3 0; 1e-3+1e-7 2e-6; 40e-3 2e-6], 'A');
drive(m, 'sw', 'Sw:R1', [0 0; 1e-3 0; 1e-3+1e-7 1; 40e-3 1], '1');
setSim(m, 30e-3, 'MaxStep', '2e-5');
o = sim(m); vs = sig(o, 'vss'); vr = sig(o, 'vrc');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t08s = vs.t(find(vs.y >= 0.8, 1)) - 1e-3; t08r = vr.t(find(vr.y >= 0.8, 1)) - 1e-3; t3 = vs.t(find(vs.y >= 2.95, 1)) - 1e-3;
fprintf('0.8 V: ramp %.2f ms, RC %.2f ms; ramp reaches 2.95 V at %.2f ms; RC at end %.2f V\n', 1e3*t08s, 1e3*t08r, 1e3*t3, vr.y(end));
[f, ax] = newFig(1, 1.9);
ms = 1e3;
plot(ax, vs.t*ms, vs.y, 'Color', C('blue')); plot(ax, vr.t*ms, vr.y, 'Color', C('red'));
yline(ax, 0.8, ':', 'V_{REF} = 0.8 V', 'Color', C('gray'), 'LabelHorizontalAlignment', 'left');
xlim(ax, [0 30]); ylim(ax, [-0.1 3.4]); ylabel(ax, 'V_{SS} (V)'); xlabel(ax, 'time (ms)');
ttl(f, 'Q1.28  Soft-start, 10 nF: 2 µA current source (ramp) vs 3 V through 1.5 M\Omega (RC), same initial current');
mark(ax, 1e3*(t08s + 1e-3), 0.8, sprintf('ramp: 0.8 V after %.1f ms (= C V / I)', 1e3*t08s), -0.03, 0.12, C('blue'));
mark(ax, 1e3*(t08r + 1e-3), 0.8, sprintf('RC: 0.8 V after %.2f ms', 1e3*t08r), 0.05, -0.1, C('red'));
mark(ax, 9, interp1(vs.t, vs.y, 9e-3), 'straight line: dV/dt = I/C = 0.2 V/ms', -0.04, 0.12, C('blue'));
mark(ax, 1e3*(t3 + 1e-3), 2.95, 'ramp stops: current source out of compliance (3 V)', 0.03, 0.05, C('blue'));
mark(ax, 25, interp1(vr.t, vr.y, 25e-3), sprintf('RC still curving toward 3 V (\\tau = 15 ms): %.2f V', interp1(vr.t, vr.y, 25e-3)), -0.03, -0.25, C('red'));
legend(ax, {'2 µA into 10 nF', '3 V via 1.5 M\Omega into 10 nF'}, 'Location', 'southeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q1_28');
end

% =========================================================================
%  Q1.29  Crosstalk: 3.3 V, 1 ns aggressor edge, 0.5 pF coupling into a high-Z vs 50 ohm-driven victim
% =========================================================================
function q29(cfg)
m = newModel('q1_29_crosstalk');
add(m, 'Ag', lib('CV')); w(m, 'Ag:R2', 'GND:L1');
rv = [10e3 50]; tg = {'a', 'b'};
for k = 1:2
    add(m, ['Cc' tg{k}], lib('C'), 'c', '0.5e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['Rv' tg{k}], lib('R'), 'R', num2str(rv(k)));
    add(m, ['Cv' tg{k}], lib('C'), 'c', '5e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Ag:L1', ['Cc' tg{k} ':L1']); w(m, ['Cc' tg{k} ':R1'], ['Rv' tg{k} ':L1']); w(m, ['Rv' tg{k} ':R1'], 'GND:L1');
    w(m, ['Cc' tg{k} ':R1'], ['Cv' tg{k} ':L1']); w(m, ['Cv' tg{k} ':R1'], 'GND:L1');
    vMeas(m, ['v' tg{k}], ['Rv' tg{k} ':L1'], 'GND:L1');
end
vMeas(m, 'ag', 'Ag:L1', 'GND:L1');
drive(m, 'ag', 'Ag:R1', [0 0; 10e-9 0; 11e-9 3.3; 160e-9 3.3; 161e-9 0; 400e-9 0], 'V');
setSim(m, 300e-9, 'MaxStep', '2e-11');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb'); ag = sig(o, 'ag');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('high-Z victim peak %.0f mV; 50 ohm victim peak %.1f mV\n', 1e3*max(va.y), 1e3*max(vb.y));
[f, ax] = newFig(2, [0.9 1.6]);
ns = 1e9;
plot(ax(1), ag.t*ns, ag.y, 'Color', C('dark'));
xlim(ax(1), [0 300]); ylim(ax(1), [-0.4 4]); ylabel(ax(1), 'aggressor (V)');
ttl(f, 'Q1.29  Crosstalk: 3.3 V aggressor, 1 ns edges, 0.5 pF coupling into a victim net (5 pF to ground)');
mark(ax(1), 60, 3.3, '3.3 V/ns edges', 0.02, -0.3, C('dark'));
plot(ax(2), va.t*ns, 1e3*va.y, 'Color', C('red')); plot(ax(2), vb.t*ns, 1e3*vb.y, 'Color', C('blue'));
xlim(ax(2), [0 300]); ylim(ax(2), [-360 360]); ylabel(ax(2), 'victim (mV)'); xlabel(ax(2), 'time (ns)');
[pa, ia] = max(va.y); [pb, ib] = max(vb.y);
mark(ax(2), va.t(ia)*ns, 1e3*pa, sprintf('high-Z victim (10 k\\Omega): %.0f mV spike, decays with \\tau = 55 ns', 1e3*pa), 0.05, 0.02, C('red'));
mark(ax(2), vb.t(ib)*ns, 1e3*pb, sprintf('50 \\Omega-driven victim: %.0f mV = R C_c dV/dt', 1e3*pb), 0.08, -0.3, C('blue'));
mark(ax(2), 161, 1e3*min(va.y), 'falling edge: negative spike (below ground!)', 0.04, 0.12, C('red'));
legend(ax(2), {'victim with 10 k\Omega pull-down', 'victim driven by 50 \Omega'}, 'Location', 'northeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q1_29');
end

% =========================================================================
%  Q1.30  Broken probe connection: 5 V, 1 kHz square through 2 pF into 1 Mohm || 15 pF
% =========================================================================
function q30(cfg)
m = newModel('q1_30_broken_probe');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
add(m, 'Rok', lib('R'), 'R', '50'); add(m, 'Rs1', lib('R'), 'R', '1e6');
add(m, 'Cs1', lib('C'), 'c', '15e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Cbrk', lib('C'), 'c', '2e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Rs2', lib('R'), 'R', '1e6');
add(m, 'Cs2', lib('C'), 'c', '15e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Vs:L1', 'Rok:L1'); w(m, 'Rok:R1', 'Rs1:L1'); w(m, 'Rs1:R1', 'GND:L1'); w(m, 'Rok:R1', 'Cs1:L1'); w(m, 'Cs1:R1', 'GND:L1');
w(m, 'Vs:L1', 'Cbrk:L1'); w(m, 'Cbrk:R1', 'Rs2:L1'); w(m, 'Rs2:R1', 'GND:L1'); w(m, 'Cbrk:R1', 'Cs2:L1'); w(m, 'Cs2:R1', 'GND:L1');
vMeas(m, 'ok', 'Rok:R1', 'GND:L1'); vMeas(m, 'brk', 'Cbrk:R1', 'GND:L1');
e = 20e-9; tu = [0 0];
for k = 0:2, t0 = 0.1e-3 + k*1e-3; tu = [tu; t0 0; t0+e 5; t0+0.5e-3 5; t0+0.5e-3+e 0]; end %#ok<AGROW>
drive(m, 'vs', 'Vs:R1', [tu; 4e-3 0], 'V');
setSim(m, 2.2e-3, 'MaxStep', '1e-7', 'RelTol', '1e-8', 'AbsTol', '1e-10');
o = sim(m); vo = sig(o, 'ok'); vb = sig(o, 'brk');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('broken: peak %.3f V, min %.3f V\n', max(vb.y), min(vb.y));
[f, ax] = newFig(2, [1.3 1.3]);
ms = 1e3;
plot(ax(1), vo.t*ms, vo.y, 'Color', C('green'));
xlim(ax(1), [0 2.2]); ylim(ax(1), [-0.5 5.8]); ylabel(ax(1), 'good probe (V)');
ttl(f, 'Q1.30  5 V, 1 kHz square wave on a 1 M\Omega || 15 pF scope input: good probe vs broken tip (~2 pF)');
mark(ax(1), 0.35, 5, 'good connection: clean 5 V square wave', 0.03, -0.25, C('green'));
plot(ax(2), vb.t*ms, vb.y, 'Color', C('red'));
xlim(ax(2), [0 2.2]); ylim(ax(2), [-0.75 0.75]); ylabel(ax(2), 'broken probe (V)'); xlabel(ax(2), 'time (ms)');
[pk, ip] = max(vb.y);
mark(ax(2), vb.t(ip)*ms, pk, sprintf('spike %.2f V = 5 V \\times 2 pF/(2 + 15) pF', pk), 0.04, -0.05, C('red'));
[mn, imn] = min(vb.y); mark(ax(2), vb.t(imn)*ms, mn, 'negative spike on every falling edge', 0.04, 0.1, C('red'));
mark(ax(2), 1.2, 0, 'decays with \tau = 1 M\Omega \times 17 pF = 17 µs: a "differentiated" square wave', 0.02, 0.15, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_30');
end

% =========================================================================
%  Q1.31  Pulse test: 5 V for 5 us across 10 uH (linear) vs 10 uH saturating at 2 A
% =========================================================================
function q31(cfg)
m = newModel('q1_31_inductor_saturation');
add(m, 'Vp', lib('CV')); w(m, 'Vp:R2', 'GND:L1');
add(m, 'Ra', lib('R'), 'R', '0.05'); add(m, 'La', lib('L'), 'l', '10e-6', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
add(m, 'Rb', lib('R'), 'R', '0.05');
add(m, 'Lb', 'ee_lib/Passive/Nonlinear Inductor', 'parameterization_option', '2', 'Nw', '1', 'L', '10e-6', 'L_unit', 'H', ...
    'L_sat', '1e-6', 'L_sat_unit', 'H', 'magnetic_flux_sat', '20e-6', 'magnetic_flux_sat_unit', 'Wb');
w(m, 'Vp:L1', 'Ra:L1'); iMeas(m, 'ia', 'Ra:R1', 'La:L1'); w(m, 'La:R1', 'GND:L1');
w(m, 'Vp:L1', 'Rb:L1'); iMeas(m, 'ib', 'Rb:R1', 'Lb:L1'); w(m, 'Lb:R1', 'GND:L1');
vMeas(m, 'v', 'Vp:L1', 'GND:L1');
e = 1e-9;
drive(m, 'vp', 'Vp:R1', [0 0; 1e-6 0; 1e-6+e 5; 6e-6 5; 6e-6+e -5; 30e-6 -5], 'V');
setSim(m, 12e-6, 'MaxStep', '5e-9');
o = sim(m); ia = sig(o, 'ia'); ib = sig(o, 'ib'); v = sig(o, 'v');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ga = @(t) interp1(ia.t, ia.y, t); gb = @(t) interp1(ib.t, ib.y, t);
fprintf('linear: slope %.3f A/us, I(6us)=%.2f; sat: I(6us)=%.2f, t at 2A = %.2f us\n', (ga(3e-6)-ga(2e-6))*1e-6/1e-6, ga(6e-6), gb(6e-6), 1e6*ib.t(find(ib.y >= 2, 1)));
[f, ax] = newFig(2, [0.8 1.8]);
us = 1e6;
plot(ax(1), v.t*us, v.y, 'Color', C('dark'));
xlim(ax(1), [0 12]); ylim(ax(1), [-6.5 6.5]); ylabel(ax(1), 'V_L (V)');
ttl(f, 'Q1.31  Inductor pulse test (+5 V for 5 µs, then -5 V): 10 µH ideal vs 10 µH saturating at 2 A');
mark(ax(1), 3.5, 5, '+5 V for 5 µs = 25 V·µs', 0.03, -0.3, C('dark')); mark(ax(1), 8, -5, '-5 V resets the current', 0.03, 0.3, C('dark'));
plot(ax(2), ia.t*us, ia.y, 'Color', C('blue')); plot(ax(2), ib.t*us, ib.y, 'Color', C('red'));
yline(ax(2), 2, ':', 'I_{sat} = 2 A', 'Color', C('gray'), 'LabelHorizontalAlignment', 'left');
xlim(ax(2), [0 12]); ylim(ax(2), [-0.5 8]); ylabel(ax(2), 'I_L (A)'); xlabel(ax(2), 'time (µs)');
mark(ax(2), 3.5, ga(3.5e-6), 'slope 0.5 A/µs  \rightarrow  L = V/(dI/dt) = 5 V / 0.5 A/µs = 10 µH', -0.03, 0.27, C('blue'));
mark(ax(2), 6, ga(6e-6), sprintf('ideal: %.2f A after 5 µs (energy ½LI^2 = %.0f µJ)', ga(6e-6), 0.5*10*ga(6e-6)^2), 0.04, -0.06, C('blue'));
mark(ax(2), 6, gb(6e-6), sprintf('saturating: slope jumps 10\\times above 2 A \\rightarrow %.1f A', gb(6e-6)), 0.04, 0.02, C('red'));
legend(ax(2), {'10 µH, no saturation', '10 µH, saturates at 2 A (L_{sat} = 1 µH)'}, 'Location', 'northwest', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q1_31');
end

% =========================================================================
%  Q1.32  Open-loop synchronous buck: 12 V, 50 %, 200 kHz, 22 uH, 47 uF, 3 ohm
% =========================================================================
function q32(cfg)
m = newModel('q1_32_buck_volt_second');
add(m, 'VIN', lib('V'), 'v0', '12');
add(m, 'HS', lib('SW'), 'R_closed', '0.01', 'G_open', '1e-9'); add(m, 'LS', lib('SW'), 'R_closed', '0.01', 'G_open', '1e-9');
add(m, 'L1', lib('L'), 'l', '22e-6', 'l_unit', 'H', 'r', '0.02', 'r_unit', 'Ohm', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '2');
add(m, 'Co', lib('C'), 'c', '47e-6', 'c_unit', 'F', 'r', '0.01', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '5.97');
add(m, 'Rl', lib('R'), 'R', '3');
add(m, 'Csw', lib('C'), 'c', '100e-12', 'c_unit', 'F');
w(m, 'VIN:L1', 'HS:L1'); w(m, 'HS:R2', 'LS:L1'); w(m, 'LS:R2', 'GND:L1'); w(m, 'VIN:R1', 'GND:L1');
w(m, 'HS:R2', 'Csw:L1'); w(m, 'Csw:R1', 'GND:L1');
iMeas(m, 'il', 'HS:R2', 'L1:L1'); w(m, 'L1:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1'); w(m, 'L1:R1', 'Rl:L1'); w(m, 'Rl:R1', 'GND:L1');
vMeas(m, 'vsw', 'HS:R2', 'GND:L1'); vMeas(m, 'vo', 'L1:R1', 'GND:L1'); vMeas(m, 'vl', 'HS:R2', 'L1:R1');
add(m, 'Ph', 'simulink/Sources/Pulse Generator', 'PulseType', 'Time based', 'Period', '5e-6', 'PulseWidth', '50', 'Amplitude', '1');
add(m, 'Pl', 'simulink/Sources/Pulse Generator', 'PulseType', 'Time based', 'Period', '5e-6', 'PulseWidth', '50', 'Amplitude', '1', 'PhaseDelay', '2.5e-6');
add(m, 'S1', 'nesl_utility/Simulink-PS Converter'); add(m, 'S2', 'nesl_utility/Simulink-PS Converter');
add_line(m, 'Ph/1', 'S1/1'); add_line(m, 'Pl/1', 'S2/1'); w(m, 'S1:R1', 'HS:R1'); w(m, 'S2:R1', 'LS:R1');
setSim(m, 0.6e-3, 'MaxStep', '1e-8');
o = sim(m); il = sig(o, 'il'); vsw = sig(o, 'vsw'); vo = sig(o, 'vo'); vl = sig(o, 'vl');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t0 = 0.58e-3; t1 = t0 + 15e-6; z = @(s) s.t > t0 & s.t < t1;
zi = z(il); zo = z(vo); zl = z(vl);
fprintf('Vout avg %.3f, ripple %.1f mV; IL avg %.3f, ripple %.3f A pp; VL avg %.3f\n', mean(vo.y(zo)), 1e3*(max(vo.y(zo))-min(vo.y(zo))), ...
    mean(il.y(zi)), max(il.y(zi))-min(il.y(zi)), trapz(vl.t(zl), vl.y(zl))/(vl.t(find(zl,1,'last'))-vl.t(find(zl,1))));
us = @(t) (t - t0)*1e6;
[f, ax] = newFig(3, [1.1 1.2 1]);
plot(ax(1), us(vl.t(zl)), vl.y(zl), 'Color', C('dark'));
xlim(ax(1), [0 15]); ylim(ax(1), [-8 8]); ylabel(ax(1), 'V_L (V)');
ttl(f, 'Q1.32  Synchronous buck, 12 V in, 50 % at 200 kHz, 22 µH, 3 \Omega load: volt-second balance');
mark(ax(1), 1.2, 12 - mean(vo.y(zo)), sprintf('+%.1f V for 2.5 µs (HS on)', 12 - mean(vo.y(zo))), 0.03, 0.05, C('dark'));
mark(ax(1), 3.7, -mean(vo.y(zo)), sprintf('-%.1f V for 2.5 µs (LS on)  \\rightarrow  average V_L = 0', mean(vo.y(zo))), 0.03, -0.05, C('dark'));
plot(ax(2), us(il.t(zi)), il.y(zi), 'Color', C('blue'));
yline(ax(2), mean(il.y(zi)), ':', 'Color', C('gray'));
xlim(ax(2), [0 15]); ylim(ax(2), [1.4 2.6]); ylabel(ax(2), 'I_L (A)');
[mx, imx] = max(il.y(zi)); ti = il.t(zi);
mark(ax(2), us(ti(imx)), mx, sprintf('ripple %.2f A p-p = (V_{in}-V_{out}) D T / L', mx - min(il.y(zi))), 0.04, 0.05, C('blue'));
mark(ax(2), 10, mean(il.y(zi)), sprintf('average %.2f A = load current', mean(il.y(zi))), 0.04, -0.3, C('blue'));
plot(ax(3), us(vo.t(zo)), vo.y(zo), 'Color', C('green'));
xlim(ax(3), [0 15]); ylabel(ax(3), 'V_{out} (V)'); xlabel(ax(3), 'time (µs), steady state');
ylim(ax(3), mean(vo.y(zo)) + [-0.03 0.03]);
mark(ax(3), 7.5, mean(vo.y(zo)), sprintf('V_{out} = D \\times V_{in} = %.2f V, %.0f mV ripple', mean(vo.y(zo)), 1e3*(max(vo.y(zo))-min(vo.y(zo)))), 0.03, 0.32, C('green'));
footer(f, m); exportFig(f, cfg, 'q1_32');
end

% =========================================================================
%  Q1.33  230 V : 12 V transformer, 10 H magnetizing inductance, 12 ohm load vs no load
% =========================================================================
function q33(cfg)
m = newModel('q1_33_transformer');
add(m, 'Vac', lib('CV')); w(m, 'Vac:R2', 'GND:L1');
add(m, 'Lm', lib('L'), 'l', '10', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '-0.10347');   % steady-state magnetizing current at t = 0 (no DC offset)
add(m, 'T', lib('IT'), 'n', num2str(230/12));
add(m, 'G2', lib('GND'));
add(m, 'RL', lib('R'), 'R', '12');
iMeas(m, 'ip', 'Vac:L1', 'T:L1'); w(m, 'T:L2', 'GND:L1');
w(m, 'T:L1', 'Lm:L1'); w(m, 'Lm:R1', 'GND:L1');
w(m, 'T:R1', 'RL:L1'); w(m, 'RL:R1', 'T:R2'); w(m, 'T:R2', 'G2:L1');
vMeas(m, 'vp', 'T:L1', 'GND:L1'); vMeas(m, 'vs', 'T:R1', 'T:R2');
t = linspace(0, 0.1, 10001)';
drive(m, 'vac', 'Vac:R1', [t 230*sqrt(2)*sin(2*pi*50*t)], 'V');
setSim(m, 0.06, 'MaxStep', '2e-5');
o = sim(m); r(1).ip = sig(o, 'ip'); vp = sig(o, 'vp'); vs = sig(o, 'vs');
if max(abs(vs.y)) > 1000      % ratio convention guard
    set_param([m '/T'], 'n', num2str(12/230)); o = sim(m); r(1).ip = sig(o, 'ip'); vp = sig(o, 'vp'); vs = sig(o, 'vs');
end
set_param([m '/RL'], 'R', '1e9'); o = sim(m); r(2).ip = sig(o, 'ip');
set_param([m '/RL'], 'R', '12');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
zz = vs.t > 0.02;
irms = @(s) sqrt(mean(interp1(s.t, s.y, linspace(0.02, 0.06, 4001)).^2));
fprintf('Vs peak %.2f V (rms %.2f), Ip rms loaded %.1f mA, unloaded %.1f mA\n', max(vs.y(zz)), max(vs.y(zz))/sqrt(2), 1e3*irms(r(1).ip), 1e3*irms(r(2).ip));
[f, ax] = newFig(3, [1 1 1.4]);
ms = 1e3;
plot(ax(1), vp.t*ms, vp.y, 'Color', C('dark'));
xlim(ax(1), [0 60]); ylim(ax(1), [-400 400]); ylabel(ax(1), 'V_{pri} (V)');
ttl(f, 'Q1.33  230 V : 12 V, 50 Hz transformer (n = 19.2): 12 \Omega load (1 A) vs no load');
mark(ax(1), 5, 325, '230 V rms = 325 V peak', 0.02, -0.25, C('dark'));
plot(ax(2), vs.t*ms, vs.y, 'Color', C('green'));
xlim(ax(2), [0 60]); ylim(ax(2), [-20 20]); ylabel(ax(2), 'V_{sec} (V)');
mark(ax(2), 5, max(vs.y), sprintf('%.1f V peak = %.1f V rms = 230 V / 19.2', max(vs.y), max(vs.y)/sqrt(2)), 0.02, -0.25, C('green'));
plot(ax(3), r(1).ip.t*ms, 1e3*r(1).ip.y, 'Color', C('blue')); plot(ax(3), r(2).ip.t*ms, 1e3*r(2).ip.y, 'Color', C('red'));
xlim(ax(3), [0 60]); ylim(ax(3), [-160 160]); ylabel(ax(3), 'I_{pri} (mA)'); xlabel(ax(3), 'time (ms)');
mark(ax(3), 25, 1e3*interp1(r(1).ip.t, r(1).ip.y, 25e-3), sprintf('loaded: %.0f mA rms (1 A / 19.2 = 52 mA, plus magnetizing)', 1e3*irms(r(1).ip)), 0.02, 0.2, C('blue'));
win = r(2).ip.t > 0.035 & r(2).ip.t < 0.045; [mn, imn] = min(r(2).ip.y(win)); tt = r(2).ip.t(win);
mark(ax(3), tt(imn)*ms, 1e3*mn, sprintf('no load: %.0f mA rms magnetizing current, 90° behind V', 1e3*irms(r(2).ip)), 0.04, 0.08, C('red'));
legend(ax(3), {'12 \Omega load', 'no load'}, 'Location', 'southoutside', 'Box', 'off', 'Orientation', 'horizontal');
footer(f, m); exportFig(f, cfg, 'q1_33');
end

% =========================================================================
%  Q1.34  Ferrite bead (1 uH) + 10 uF: load step rings at 50 kHz; damped version
% =========================================================================
function q34(cfg)
m = newModel('q1_34_bead_resonance');
add(m, 'Vr', lib('V'), 'v0', '3.3'); w(m, 'Vr:R1', 'GND:L1');
add(m, 'Fb', lib('L'), 'l', '1e-6', 'l_unit', 'H', 'r', '0.05', 'r_unit', 'Ohm', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0.1');
add(m, 'C1', lib('C'), 'c', '10e-6', 'c_unit', 'F', 'r', '0.005', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.295');
add(m, 'Rd', lib('R'), 'R', '1e9');
add(m, 'Cd', lib('C'), 'c', '47e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.295');
add(m, 'Ld', lib('CI'));
w(m, 'Vr:L1', 'Fb:L1'); w(m, 'Fb:R1', 'C1:L1'); w(m, 'C1:R1', 'GND:L1');
w(m, 'Fb:R1', 'Rd:L1'); w(m, 'Rd:R1', 'Cd:L1'); w(m, 'Cd:R1', 'GND:L1');
w(m, 'Fb:R1', 'Ld:R2'); w(m, 'Ld:L1', 'GND:L1');
vMeas(m, 'v', 'Fb:R1', 'GND:L1');
drive(m, 'i', 'Ld:R1', [0 0.1; 0.1e-3 0.1; 0.1e-3+1e-7 0.5; 0.3e-3 0.5; 0.3e-3+1e-7 0.1; 1e-3 0.1], 'A');
setSim(m, 0.5e-3, 'MaxStep', '1e-7');
o = sim(m); r(1).v = sig(o, 'v');
set_param([m '/Rd'], 'R', '0.33'); o = sim(m); r(2).v = sig(o, 'v');
set_param([m '/Rd'], 'R', '1e9');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2, fprintf('case %d: min %.3f max %.3f\n', k, min(r(k).v.y), max(r(k).v.y)); end
[f, ax] = newFig(1, 1.9);
us = 1e6;
area(ax, [100 300], [3.6 3.6], 'BaseValue', 3.0, 'FaceColor', [0.92 0.92 0.92], 'EdgeColor', 'none', 'HandleVisibility', 'off');
plot(ax, r(1).v.t*us, r(1).v.y, 'Color', C('red')); plot(ax, r(2).v.t*us, r(2).v.y, 'Color', C('blue'));
xlim(ax, [0 500]); ylim(ax, [3.0 3.6]); ylabel(ax, 'V after the bead (V)'); xlabel(ax, 'time (µs)');
ttl(f, 'Q1.34  Ferrite bead (~1 µH at low frequency) + 10 µF ceramic: 0.1 \rightarrow 0.5 A load step');
text(ax, 200, 3.57, 'load 0.5 A', 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('gray'));
[mn, imn] = min(r(1).v.y); mark(ax, r(1).v.t(imn)*us, mn, sprintf('undamped: rings at f_0 = 1/2\\pi\\surd(LC) = 50 kHz, dips to %.2f V', mn), 0.04, 0.02, C('red'));
[mx, imx] = max(r(1).v.y); mark(ax, r(1).v.t(imx)*us, mx, sprintf('load release: overshoot to %.2f V', mx), 0.04, -0.02, C('red'));
[mn2, imn2] = min(r(2).v.y); mark(ax, r(2).v.t(imn2)*us, mn2, sprintf('damped (0.33 \\Omega + 47 µF): %.2f V, no ringing', mn2), 0.05, 0.25, C('blue'));
legend(ax, {'bead + 10 µF only', 'with R_d = \surd(L/C) damping leg'}, 'Location', 'northeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q1_34');
end

% =========================================================================
%  Q1.35  Synchronous boost: 5 V in, 50 %, 200 kHz, 22 uH, 47 uF, 20 ohm (10 V, 0.5 A)
% =========================================================================
function q35(cfg)
m = newModel('q1_35_boost');
add(m, 'VIN', lib('V'), 'v0', '5');
add(m, 'L1', lib('L'), 'l', '22e-6', 'l_unit', 'H', 'r', '0.02', 'r_unit', 'Ohm', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '1');
add(m, 'LS', lib('SW'), 'R_closed', '0.01', 'G_open', '1e-9'); add(m, 'HS', lib('SW'), 'R_closed', '0.01', 'G_open', '1e-9');
add(m, 'Co', lib('C'), 'c', '47e-6', 'c_unit', 'F', 'r', '0.01', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '9.9');
add(m, 'Rl', lib('R'), 'R', '20');
iMeas(m, 'il', 'VIN:L1', 'L1:L1'); w(m, 'VIN:R1', 'GND:L1');
w(m, 'L1:R1', 'LS:L1'); w(m, 'LS:R2', 'GND:L1'); w(m, 'L1:R1', 'HS:L1');
w(m, 'HS:R2', 'Co:L1'); w(m, 'Co:R1', 'GND:L1'); w(m, 'HS:R2', 'Rl:L1'); w(m, 'Rl:R1', 'GND:L1');
vMeas(m, 'vsw', 'L1:R1', 'GND:L1'); vMeas(m, 'vo', 'HS:R2', 'GND:L1');
add(m, 'Pl', 'simulink/Sources/Pulse Generator', 'PulseType', 'Time based', 'Period', '5e-6', 'PulseWidth', '50', 'Amplitude', '1');
add(m, 'Ph', 'simulink/Sources/Pulse Generator', 'PulseType', 'Time based', 'Period', '5e-6', 'PulseWidth', '50', 'Amplitude', '1', 'PhaseDelay', '2.5e-6');
add(m, 'S1', 'nesl_utility/Simulink-PS Converter'); add(m, 'S2', 'nesl_utility/Simulink-PS Converter');
add_line(m, 'Pl/1', 'S1/1'); add_line(m, 'Ph/1', 'S2/1'); w(m, 'S1:R1', 'LS:R1'); w(m, 'S2:R1', 'HS:R1');
setSim(m, 3e-3, 'MaxStep', '1e-8');
o = sim(m); il = sig(o, 'il'); vsw = sig(o, 'vsw'); vo = sig(o, 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t0 = 2.98e-3; t1 = t0 + 15e-6; zi = il.t > t0 & il.t < t1; zo = vo.t > t0 & vo.t < t1; zs = vsw.t > t0 & vsw.t < t1;
fprintf('Vout avg %.3f ripple %.1f mV; IL avg %.3f pp %.3f\n', mean(vo.y(zo)), 1e3*(max(vo.y(zo))-min(vo.y(zo))), mean(il.y(zi)), max(il.y(zi))-min(il.y(zi)));
us = @(t) (t - t0)*1e6;
[f, ax] = newFig(3, [1 1.2 1]);
plot(ax(1), us(vsw.t(zs)), vsw.y(zs), 'Color', C('dark'));
xlim(ax(1), [0 15]); ylim(ax(1), [-1.5 12.5]); ylabel(ax(1), 'V_{SW} (V)');
ttl(f, 'Q1.35  Synchronous boost, 5 V in, 50 % at 200 kHz, 22 µH, 20 \Omega load: output = 2 \times input');
mark(ax(1), 1.2, 0, 'LS on: V_L = +5 V (stores energy)', 0.03, 0.25, C('dark'));
mark(ax(1), 3.7, mean(vo.y(zo)), 'HS on: V_L = 5 - 10 = -5 V (delivers to output)', 0.03, -0.25, C('dark'));
plot(ax(2), us(il.t(zi)), il.y(zi), 'Color', C('blue'));
xlim(ax(2), [0 15]); ylim(ax(2), [0.5 1.5]); ylabel(ax(2), 'I_L = I_{in} (A)');
[mx, imx] = max(il.y(zi)); ti = il.t(zi);
mark(ax(2), us(ti(imx)), mx, sprintf('I_{in} = %.2f A avg = 2 \\times I_{out}; ripple %.2f A p-p', mean(il.y(zi)), mx - min(il.y(zi))), 0.04, 0.05, C('blue'));
plot(ax(3), us(vo.t(zo)), vo.y(zo), 'Color', C('green'));
xlim(ax(3), [0 15]); ylim(ax(3), mean(vo.y(zo)) + [-0.08 0.08]); ylabel(ax(3), 'V_{out} (V)'); xlabel(ax(3), 'time (µs), steady state');
mark(ax(3), 7.5, mean(vo.y(zo)), sprintf('V_{out} = V_{in}/(1-D) = %.2f V, %.0f mV ripple', mean(vo.y(zo)), 1e3*(max(vo.y(zo))-min(vo.y(zo)))), 0.03, 0.32, C('green'));
footer(f, m); exportFig(f, cfg, 'q1_35');
end

% =========================================================================
%  Rectifier helpers: floating AC secondary (EMF + winding R) and a 4-diode bridge
% =========================================================================
function ac_secondary(m, vrms, rw, tstop)
% Nodes: 'Rw:R1' = secondary terminal A, 'Vac:R2' = terminal B.  'Isec' measures the winding current.
add(m, 'Vac', lib('CV')); add(m, 'Rw', lib('R'), 'R', num2str(rw)); add(m, 'Rfl', lib('R'), 'R', '1e7');
iMeas(m, 'isec', 'Vac:L1', 'Rw:L1'); w(m, 'Vac:R2', 'Rfl:L1'); w(m, 'Rfl:R1', 'GND:L1');
t = linspace(0, tstop, round(tstop*20000) + 1)';
drive(m, 'vac', 'Vac:R1', [t vrms*sqrt(2)*sin(2*pi*50*t)], 'V');
end

function bridge(m, a, b, pos)
% Diodes: anode = L1, cathode = R1.  Output + at pos, output - at GND.
for k = 1:4, add(m, sprintf('D%d', k), lib('D'), 'Vf', '0.7', 'Ron', '0.05', 'Goff', '1e-9'); end
w(m, a, 'D1:L1'); w(m, 'D1:R1', pos); w(m, b, 'D2:L1'); w(m, 'D2:R1', pos);
w(m, 'GND:L1', 'D3:L1'); w(m, 'D3:R1', a); w(m, 'GND:L1', 'D4:L1'); w(m, 'D4:R1', b);
end

% =========================================================================
%  Q1.36  12 V rms, 50 Hz: half-wave vs full-wave bridge into 100 ohm (no filter cap)
% =========================================================================
function q36(cfg)
r = struct(); nm = {'halfwave', 'bridge'};
for k = 1:2
    m = newModel(sprintf('q1_36_rectifier_%s', nm{k}));
    ac_secondary(m, 12, 0.1, 0.05);
    add(m, 'RL', lib('R'), 'R', '100'); w(m, 'RL:R1', 'GND:L1');
    if k == 1
        add(m, 'D1', lib('D'), 'Vf', '0.7', 'Ron', '0.05', 'Goff', '1e-9');
        w(m, 'Rw:R1', 'D1:L1'); w(m, 'D1:R1', 'RL:L1'); w(m, 'Vac:R2', 'GND:L1');
    else
        bridge(m, 'Rw:R1', 'Vac:R2', 'RL:L1');
    end
    vMeas(m, 'vo', 'RL:L1', 'GND:L1'); vMeas(m, 'vs', 'Rw:R1', 'Vac:R2');
    setSim(m, 0.05, 'MaxStep', '2e-5');
    o = sim(m); r(k).vo = sig(o, 'vo'); r(k).vs = sig(o, 'vs');
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
fprintf('half-wave peak %.2f V, bridge peak %.2f V\n', max(r(1).vo.y), max(r(2).vo.y));
[f, ax] = newFig(3, [1 1 1]);
ms = 1e3;
plot(ax(1), r(1).vs.t*ms, r(1).vs.y, 'Color', C('dark'));
xlim(ax(1), [0 50]); ylim(ax(1), [-20 20]); ylabel(ax(1), 'V_{sec} (V)');
ttl(f, 'Q1.36  12 V rms (17 V peak), 50 Hz into 100 \Omega: half-wave vs full-wave bridge, no filter capacitor');
mark(ax(1), 5, 17, '12 V rms = 17.0 V peak', 0.02, -0.25, C('dark'));
plot(ax(2), r(1).vo.t*ms, r(1).vo.y, 'Color', C('orange'));
xlim(ax(2), [0 50]); ylim(ax(2), [-2 20]); ylabel(ax(2), 'half-wave (V)');
mark(ax(2), 5, max(r(1).vo.y), sprintf('%.1f V peak (17.0 - 0.7 V), 50 Hz pulses', max(r(1).vo.y)), 0.02, -0.2, C('orange'));
mark(ax(2), 15, 0, 'negative half-cycles blocked', 0.02, 0.3, C('orange'));
plot(ax(3), r(2).vo.t*ms, r(2).vo.y, 'Color', C('blue'));
xlim(ax(3), [0 50]); ylim(ax(3), [-2 20]); ylabel(ax(3), 'bridge (V)'); xlabel(ax(3), 'time (ms)');
mark(ax(3), 5, max(r(2).vo.y), sprintf('%.1f V peak (two diodes: 17.0 - 1.4 V), 100 Hz', max(r(2).vo.y)), 0.02, -0.2, C('blue'));
mark(ax(3), 10, 0, 'flat gaps near 0 V: |v| < 2 V_f, no diode conducts', 0.02, 0.3, C('blue'));
footer(f, sprintf('q1_36_rectifier_halfwave / _bridge')); exportFig(f, cfg, 'q1_36');
end

% =========================================================================
%  Q1.37  Exercise 1.20 (50 Hz): bridge, 8.2 V rms, 1000 uF, 10 mA constant load
% =========================================================================
function q37(cfg)
m = newModel('q1_37_filtered_supply');
ac_secondary(m, 8.2, 0.5, 0.3);
add(m, 'C', lib('C'), 'c', '1000e-6', 'c_unit', 'F', 'r', '0.05', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Load', lib('CI'));
bridge(m, 'Rw:R1', 'Vac:R2', 'C:L1'); w(m, 'C:R1', 'GND:L1');
w(m, 'C:L1', 'Load:R2'); w(m, 'Load:L1', 'GND:L1');
drive(m, 'il', 'Load:R1', [0 0.01; 1 0.01], 'A');
vMeas(m, 'vo', 'C:L1', 'GND:L1');
setSim(m, 0.3, 'MaxStep', '2e-5');
o = sim(m); vo = sig(o, 'vo'); is = sig(o, 'isec');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = vo.t > 0.2;
fprintf('Vdc max %.3f min %.3f avg %.3f ripple %.1f mV; inrush peak %.2f A\n', max(vo.y(z)), min(vo.y(z)), mean(vo.y(z)), 1e3*(max(vo.y(z))-min(vo.y(z))), max(abs(is.y)));
[f, ax] = newFig(2, [1.2 1.5]);
ms = 1e3;
plot(ax(1), vo.t*ms, vo.y, 'Color', C('blue'));
xlim(ax(1), [0 300]); ylim(ax(1), [-0.5 12.5]); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q1.37  Bridge + 1000 µF, 8.2 V rms, 10 mA load: 10 V DC with < 0.1 V p-p ripple');
mark(ax(1), 5, interp1(vo.t, vo.y, 5e-3), 'charges in the first quarter-cycle', 0.03, -0.25, C('blue'));
mark(ax(1), 150, mean(vo.y(z)), sprintf('%.2f V DC = 11.6 V peak - 2 diode drops', mean(vo.y(z))), 0.02, -0.3, C('blue'));
zz = vo.t > 0.25 & vo.t < 0.29;
plot(ax(2), (vo.t(zz) - 0.25)*ms, vo.y(zz), 'Color', C('blue'));
xlim(ax(2), [0 40]); ylabel(ax(2), 'V_{out} zoom (V)'); xlabel(ax(2), 'time (ms), steady state');
ylim(ax(2), mean(vo.y(z)) + [-0.09 0.09]);
[mx, ix] = max(vo.y(zz)); tz = vo.t(zz);
mark(ax(2), (tz(ix) - 0.25)*ms, mx, sprintf('ripple %.0f mV p-p at 100 Hz  (I/2fC = 100 mV)', 1e3*(max(vo.y(z))-min(vo.y(z)))), 0.04, 0.05, C('blue'));
[mn, in] = min(vo.y(zz));
mark(ax(2), (tz(in) - 0.25)*ms, mn, 'linear discharge: 10 mA / 1000 µF = 10 V/s', 0.04, 0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q1_37');
end

% =========================================================================
%  Q1.38 / Q1.40 share a heavily loaded capacitor-input rectifier
% =========================================================================
function [is, vo, vs] = cap_input_rectifier(cfg, m)
m = newModel(m);
ac_secondary(m, 12, 0.3, 0.42);
add(m, 'C', lib('C'), 'c', '2200e-6', 'c_unit', 'F', 'r', '0.03', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '14.5');
add(m, 'RL', lib('R'), 'R', '15');
bridge(m, 'Rw:R1', 'Vac:R2', 'C:L1'); w(m, 'C:R1', 'GND:L1'); w(m, 'C:L1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vMeas(m, 'vo', 'C:L1', 'GND:L1'); vMeas(m, 'vs', 'Vac:L1', 'Vac:R2');
setSim(m, 0.42, 'MaxStep', '1e-5');
o = sim(m); is = sig(o, 'isec'); vo = sig(o, 'vo'); vs = sig(o, 'vs');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end

function q38(cfg)
[is, vo, vs] = cap_input_rectifier(cfg, 'q1_38_charging_current');
tt = linspace(0.32, 0.42, 20001)'; ii = interp1(is.t, is.y, tt); vv = interp1(vo.t, vo.y, tt);
iload = mean(vv)/15; irms = sqrt(mean(ii.^2)); iavg = mean(abs(ii)); ipk = max(abs(ii));
fprintf('Vdc %.2f, Iload %.3f A, |I| avg %.3f, rms %.3f, peak %.2f, crest %.2f\n', mean(vv), iload, iavg, irms, ipk, ipk/irms);
[f, ax] = newFig(2, [1.1 1.5]);
ms = 1e3;
plot(ax(1), (vo.t - 0.32)*ms, vo.y, 'Color', C('blue'));
xlim(ax(1), [0 60]); ylabel(ax(1), 'V_{out} (V)'); ylim(ax(1), mean(vv) + [-1.2 1.2]);
ttl(f, 'Q1.38  12 V rms bridge + 2200 µF, 1 A DC load: the transformer current is short, tall pulses');
mark(ax(1), 30, mean(vv), sprintf('%.1f V DC, %.1f A load, %.2f V p-p ripple', mean(vv), iload, max(vv) - min(vv)), 0.02, -0.3, C('blue'));
plot(ax(2), (is.t - 0.32)*ms, is.y, 'Color', C('red'));
yline(ax(2), iload, ':', 'Color', C('gray'));
text(ax(2), 6.6, iload - 0.28, sprintf('DC load %.2f A', iload), 'Color', C('gray'), 'FontSize', 11);
yline(ax(2), irms, '--', 'Color', C('red'));
text(ax(2), 6.6, irms + 0.3, sprintf('rms %.2f A', irms), 'Color', C('red'), 'FontSize', 11);
xlim(ax(2), [0 60]); ylim(ax(2), [-ipk*1.15 ipk*1.15]); ylabel(ax(2), 'I_{sec} (A)'); xlabel(ax(2), 'time (ms), steady state');
[~, ip] = max(ii);
mark(ax(2), (tt(ip) - 0.32)*ms, ipk, sprintf('peak %.1f A: only conducts near the voltage peaks', ipk), 0.04, -0.02, C('red'));
mark(ax(2), 37, -ipk*0.8, sprintf('rms %.2f A = %.1f \\times the DC load: size fuse, transformer and C ripple rating for this', irms, irms/iload), -0.02, 0.0, C('red'));
footer(f, 'q1_38_charging_current'); exportFig(f, cfg, 'q1_38');
end

% =========================================================================
%  Q1.39  Symmetrical voltage doubler: 12 V rms, 2 x 470 uF, 1 kohm load
% =========================================================================
function q39(cfg)
m = newModel('q1_39_voltage_doubler');
ac_secondary(m, 12, 0.3, 0.3);
add(m, 'Da', lib('D'), 'Vf', '0.7', 'Ron', '0.05', 'Goff', '1e-9'); add(m, 'Db', lib('D'), 'Vf', '0.7', 'Ron', '0.05', 'Goff', '1e-9');
add(m, 'C1', lib('C'), 'c', '470e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'C2', lib('C'), 'c', '470e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'RL', lib('R'), 'R', '1000');
% A -> Da -> top (+V);  bottom (GND) -> Db -> A;  C1: top..B, C2: B..GND
w(m, 'Rw:R1', 'Da:L1'); w(m, 'Da:R1', 'C1:L1'); w(m, 'C1:R1', 'Vac:R2');
w(m, 'GND:L1', 'Db:L1'); w(m, 'Db:R1', 'Rw:R1'); w(m, 'Vac:R2', 'C2:L1'); w(m, 'C2:R1', 'GND:L1');
w(m, 'C1:L1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vMeas(m, 'vo', 'C1:L1', 'GND:L1'); vMeas(m, 'vc2', 'C2:L1', 'GND:L1');
setSim(m, 0.3, 'MaxStep', '2e-5');
o = sim(m); vo = sig(o, 'vo'); vc2 = sig(o, 'vc2');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = vo.t > 0.2;
fprintf('doubler Vout avg %.2f ripple %.2f; C2 %.2f\n', mean(vo.y(z)), max(vo.y(z)) - min(vo.y(z)), mean(vc2.y(z)));
[f, ax] = newFig(2, [1.4 1.2]);
ms = 1e3;
plot(ax(1), vo.t*ms, vo.y, 'Color', C('blue')); plot(ax(1), vc2.t*ms, vc2.y, 'Color', C('green'));
xlim(ax(1), [0 300]); ylim(ax(1), [-1 36]); ylabel(ax(1), 'V (V)');
ttl(f, 'Q1.39  Voltage doubler from 12 V rms (17 V peak): two half-wave rectifiers stacked, 1 k\Omega load');
mark(ax(1), 220, mean(vo.y(z)), sprintf('V_{out} = %.1f V  \\approx  2 \\times (17.0 - 0.7) V', mean(vo.y(z))), -0.02, -0.15, C('blue'));
mark(ax(1), 220, mean(vc2.y(z)), sprintf('lower capacitor: %.1f V (one peak)', mean(vc2.y(z))), -0.02, -0.15, C('green'));
legend(ax(1), {'V_{out} (top of C1)', 'C2 alone'}, 'Location', 'southeast', 'Box', 'off');
zz = vo.t > 0.25 & vo.t < 0.29;
plot(ax(2), (vo.t(zz) - 0.25)*ms, vo.y(zz), 'Color', C('blue'));
xlim(ax(2), [0 40]); ylim(ax(2), mean(vo.y(z)) + [-0.6 0.6]); ylabel(ax(2), 'V_{out} zoom (V)'); xlabel(ax(2), 'time (ms), steady state');
mark(ax(2), 20, mean(vo.y(z)), sprintf('%.2f V p-p ripple at 100 Hz (C1, C2 recharge alternately)', max(vo.y(z)) - min(vo.y(z))), 0.03, 0.32, C('blue'));
footer(f, m); exportFig(f, cfg, 'q1_39');
end

% =========================================================================
%  Q1.40  Line-current harmonics and power factor of the capacitor-input rectifier
% =========================================================================
function q40(cfg)
[is, vo, vs] = cap_input_rectifier(cfg, 'q1_40_line_harmonics');
fs = 100e3; tt = (0.32:1/fs:0.42 - 1/fs)'; ii = interp1(is.t, is.y, tt); vv = interp1(vs.t, vs.y, tt);
N = numel(tt); X = abs(fft(ii))/N*2; fr = (0:N-1)'*fs/N;
h = 1:2:19; amp = arrayfun(@(k) X(round(k*50*N/fs) + 1), h);
P = mean(ii.*vv); S = sqrt(mean(ii.^2))*sqrt(mean(vv.^2)); pf = P/S;
thd = sqrt(sum(amp(2:end).^2))/amp(1);
fprintf('PF %.2f, THD %.0f %%, h1 %.2f A, h3 %.2f, h5 %.2f\n', pf, 100*thd, amp(1), amp(2), amp(3));
[f, ax] = newFig(2, [1.2 1.4]);
ms = 1e3;
i1 = amp(1)*sin(2*pi*50*tt + angle(sum(ii.*exp(-1j*2*pi*50*tt))) + pi/2);
plot(ax(1), (tt - 0.32)*ms, ii, 'Color', C('red')); plot(ax(1), (tt - 0.32)*ms, i1, '--', 'Color', C('gray'), 'LineWidth', 1.1);
plot(ax(1), (tt - 0.32)*ms, vv/max(vv)*max(ii)*0.9, ':', 'Color', C('dark'), 'LineWidth', 1);
xlim(ax(1), [0 60]); ylim(ax(1), [-max(ii)*1.2 max(ii)*1.75]); ylabel(ax(1), 'I_{line} (A)');
ttl(f, 'Q1.40  12 V rms bridge + 2200 µF, 1 A load: line-current harmonics and power factor');
mark(ax(1), 25, i1(round(0.0053*fs)), sprintf('its 50 Hz component (%.2f A peak)', amp(1)), 0.04, 0.05, C('gray'));
legend(ax(1), {'actual line current', '50 Hz fundamental', 'voltage (scaled)'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
bar(ax(2), h, amp, 0.55, 'FaceColor', C('red'), 'EdgeColor', 'none');
ax(2).XTick = h; xlim(ax(2), [0 20]); ylim(ax(2), [0 max(amp)*1.25]); ylabel(ax(2), 'harmonic amplitude (A)');
xlabel(ax(2), 'harmonic number (x 50 Hz)');
mark(ax(2), 3, amp(2), sprintf('3rd (150 Hz): %.0f%% of the fundamental', 100*amp(2)/amp(1)), 0.04, 0.05, C('red'));
mark(ax(2), 9, amp(5), sprintf('power factor %.2f, current THD %.0f%%', pf, 100*thd), 0.05, 0.35, C('dark'));
footer(f, 'q1_40_line_harmonics'); exportFig(f, cfg, 'q1_40');
end

% =========================================================================
%  Model-building helpers
% =========================================================================
% =========================================================================
%  Q1.41  Diode clamp: stiff 5 V reference vs 2k/1k divider vs divider + 15 uF bypass
% =========================================================================
function q41(cfg)
m = newModel('q1_41_diode_clamp');
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
t = linspace(0, 0.01, 20001)';
drive(m, 'vin', 'Vin:R1', [t 10*(2/pi)*asin(sin(2*pi*1000*t))], 'V');
add(m, 'V5', lib('V'), 'v0', '5'); w(m, 'V5:R1', 'GND:L1');
add(m, 'V15', lib('V'), 'v0', '15'); w(m, 'V15:R1', 'GND:L1');
nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    add(m, ['R' s], lib('R'), 'R', '1000');
    add(m, ['D' s], lib('D'), 'Vf', '0.6', 'Ron', '0.1', 'Goff', '1e-9');
    w(m, 'Vin:L1', ['R' s ':L1']); w(m, ['R' s ':R1'], ['D' s ':L1']);
    vMeas(m, ['v' s], ['R' s ':R1'], 'GND:L1');
    if k == 1
        w(m, ['D' s ':R1'], 'V5:L1');
    else
        add(m, ['Rt' s], lib('R'), 'R', '2000'); add(m, ['Rb' s], lib('R'), 'R', '1000');
        w(m, 'V15:L1', ['Rt' s ':L1']); w(m, ['Rt' s ':R1'], ['Rb' s ':L1']); w(m, ['Rb' s ':R1'], 'GND:L1');
        w(m, ['D' s ':R1'], ['Rb' s ':L1']);
        vMeas(m, ['ref' s], ['Rb' s ':L1'], 'GND:L1');
    end
end
add(m, 'Cby', lib('C'), 'c', '15e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '5');
w(m, 'Rbc:L1', 'Cby:L1'); w(m, 'Cby:R1', 'GND:L1');
setSim(m, 0.01, 'MaxStep', '1e-6');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb'); vc = sig(o, 'vc'); rb = sig(o, 'refb'); rc = sig(o, 'refc');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = va.t > 0.008;
fprintf('stiff max %.2f, divider max %.2f, bypassed max %.2f; ref b max %.2f, ref c max %.3f\n', ...
    max(va.y(z)), max(vb.y(vb.t > 0.008)), max(vc.y(vc.t > 0.008)), max(rb.y), max(rc.y(rc.t > 0.008)));
[f, ax] = newFig(2, [1.5 1.0]);
ms = 1e3; t0 = 0.008;
tt = linspace(0, 0.01, 20001)';
plot(ax(1), (tt - t0)*ms, 10*(2/pi)*asin(sin(2*pi*1000*tt)), ':', 'Color', C('gray'), 'LineWidth', 1.1);
plot(ax(1), (vb.t - t0)*ms, vb.y, 'Color', C('orange'));
plot(ax(1), (vc.t - t0)*ms, vc.y, 'Color', C('green'));
plot(ax(1), (va.t - t0)*ms, va.y, 'Color', C('blue'));
xlim(ax(1), [0 2]); ylim(ax(1), [-11 13]); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q1.41  1 k\Omega + diode clamp, \pm10 V triangle: the clamp is only as good as its reference');
legend(ax(1), {'input', 'clamp to 2k/1k divider', 'divider + 15 µF bypass', 'clamp to stiff 5 V'}, ...
    'Location', 'southoutside', 'Box', 'off', 'Orientation', 'horizontal', 'NumColumns', 2);
mark(ax(1), 1.3, max(va.y(z)), sprintf('stiff 5 V: clamps at %.1f V', max(va.y(z))), 0.04, 0.14, C('blue'));
zb = vb.t > t0; [vbm, ib] = max(vb.y(zb)); tb = vb.t(zb);
mark(ax(1), (tb(ib) - t0)*ms, vbm, sprintf('divider: rises to %.1f V (667 \\Omega reference)', vbm), 0.05, 0.12, C('orange'));
plot(ax(2), (rb.t - t0)*ms, rb.y, 'Color', C('orange')); plot(ax(2), (rc.t - t0)*ms, rc.y, 'Color', C('green'));
xlim(ax(2), [0 2]); ylim(ax(2), [4.5 7.5]); ylabel(ax(2), 'V_{ref} (V)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), (tb(ib) - t0)*ms, max(rb.y(zb)), 'clamp current pulls the divider node up', 0.05, -0.05, C('orange'));
mark(ax(2), 1.2, interp1(rc.t, rc.y, t0 + 1.2e-3), sprintf('15 µF holds it near %.2f V', max(rc.y(rc.t > t0))), 0.03, -0.3, C('green'));
footer(f, m); exportFig(f, cfg, 'q1_41');
end

% =========================================================================
%  Q1.42  ESD clamp diodes on a 3.3 V input: overvoltage back-powers the rail
% =========================================================================
function q42(cfg)
m = newModel('q1_42_input_clamp_injection');
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
T = 0.1; t = linspace(0, T, round(T*1e5) + 1)';
drive(m, 'vin', 'Vin:R1', [t 10*sin(2*pi*1000*t)], 'V');
add(m, 'V33', lib('V'), 'v0', '3.3'); w(m, 'V33:R1', 'GND:L1');
nm = {'a', 'b'}; rs = {'1000', '10000'};
for k = 1:2
    s = nm{k};
    add(m, ['Rs' s], lib('R'), 'R', rs{k});
    add(m, ['Dh' s], lib('D'), 'Vf', '0.6', 'Ron', '1', 'Goff', '1e-9');
    add(m, ['Dl' s], lib('D'), 'Vf', '0.6', 'Ron', '1', 'Goff', '1e-9');
    add(m, ['Dldo' s], lib('D'), 'Vf', '0.001', 'Ron', '0.05', 'Goff', '1e-9');
    add(m, ['Cr' s], lib('C'), 'c', '1e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3');
    add(m, ['Rl' s], lib('R'), 'R', '33000');
    w(m, 'Vin:L1', ['Rs' s ':L1']);
    iMeas(m, ['i' s], ['Rs' s ':R1'], ['Dh' s ':L1']);
    w(m, ['Dl' s ':R1'], ['Rs' s ':R1']); w(m, ['Dl' s ':L1'], 'GND:L1');
    w(m, 'V33:L1', ['Dldo' s ':L1']); w(m, ['Dldo' s ':R1'], ['Dh' s ':R1']);
    w(m, ['Dh' s ':R1'], ['Cr' s ':L1']); w(m, ['Cr' s ':R1'], 'GND:L1');
    w(m, ['Dh' s ':R1'], ['Rl' s ':L1']); w(m, ['Rl' s ':R1'], 'GND:L1');
    vMeas(m, ['vp' s], ['Rs' s ':R1'], 'GND:L1'); vMeas(m, ['vr' s], ['Dh' s ':R1'], 'GND:L1');
end
add(m, 'Dz', lib('D'), 'Vf', '3.6', 'Ron', '0.5', 'Goff', '1e-9');
w(m, 'Dhb:R1', 'Dz:L1'); w(m, 'Dz:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-6');
o = sim(m); vpa = sig(o, 'vpa'); vra = sig(o, 'vra'); vpb = sig(o, 'vpb'); vrb = sig(o, 'vrb'); ia = sig(o, 'ia');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = vra.t > 0.08;
fprintf('1k: rail %.2f V (max %.2f), pin max %.2f, inj peak %.2f mA; 10k+zener: rail max %.2f\n', ...
    mean(vra.y(z)), max(vra.y), max(vpa.y), 1e3*max(ia.y), max(vrb.y));
[f, ax] = newFig(2, [1.3 1.2]);
ms = 1e3;
plot(ax(1), vra.t*ms, vra.y, 'Color', C('red')); plot(ax(1), vrb.t*ms, vrb.y, 'Color', C('green'));
yline(ax(1), 4.0, '--', 'Color', C('gray')); text(ax(1), 76, 4.45, 'MCU abs. max 4.0 V', 'Color', C('gray'), 'FontSize', 8);
xlim(ax(1), [0 100]); ylim(ax(1), [0 10]); ylabel(ax(1), 'V_{DD} rail (V)');
ttl(f, 'Q1.42  \pm10 V into a 3.3 V MCU pin via its ESD clamp diodes: the rail gets back-powered');
legend(ax(1), {'1 k\Omega series, no rail clamp', '10 k\Omega series + 3.6 V clamp on rail'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 70, mean(vra.y(z)), sprintf('rail pumped from 3.3 V to %.1f V', mean(vra.y(z))), -0.03, -0.3, C('red'));
mark(ax(1), 40, interp1(vrb.t, vrb.y, 0.04), sprintf('stays \\leq %.2f V', max(vrb.y)), 0.03, -0.18, C('green'));
plot(ax(2), (vpa.t - 0.09)*ms, vpa.y, 'Color', C('red')); plot(ax(2), (vpa.t - 0.09)*ms, 1e3*ia.y, ':', 'Color', C('dark'), 'LineWidth', 1.2);
xlim(ax(2), [0 3]); ylim(ax(2), [-2 10]); ylabel(ax(2), 'pin (V), I_{inj} (mA)'); xlabel(ax(2), 'time (ms), 1 k\Omega case, steady state');
zz = vpa.t > 0.09 & vpa.t < 0.091; tp = vpa.t(zz); [pm, ip] = max(vpa.y(zz));
mark(ax(2), (tp(ip) - 0.09)*ms, pm, sprintf('pin = V_{DD} + 0.6 = %.1f V', pm), 0.05, 0.02, C('red'));
[nm2, in2] = min(vpa.y(zz)); mark(ax(2), (tp(in2) - 0.09)*ms, nm2, 'clamped at -0.6 V by the GND diode', 0.04, 0.12, C('red'));
ia2 = 1e3*ia.y(zz); [im, ii2] = max(ia2); mark(ax(2), (tp(ii2) - 0.09)*ms, im, sprintf('current into the V_{DD} clamp diode: %.1f mA peak', im), 0.3, 0.33, C('dark'));
footer(f, m); exportFig(f, cfg, 'q1_42');
end

% =========================================================================
%  Q1.43  Diode-OR battery backup for an RTC: silicon vs Schottky
% =========================================================================
function q43(cfg)
m = newModel('q1_43_battery_backup');
add(m, 'V5', lib('CV')); w(m, 'V5:R2', 'GND:L1');
drive(m, 'v5', 'V5:R1', [0 5; 0.02 5; 0.025 0; 0.05 0], 'V');
add(m, 'Vcell', lib('V'), 'v0', '3.0'); w(m, 'Vcell:R1', 'GND:L1');
nm = {'si', 'sk'}; vf = {'0.6', '0.3'};
for k = 1:2
    s = nm{k};
    add(m, ['D1' s], lib('D'), 'Vf', vf{k}, 'Ron', '1', 'Goff', '1e-9');
    add(m, ['D2' s], lib('D'), 'Vf', vf{k}, 'Ron', '1', 'Goff', '1e-9');
    add(m, ['Rc' s], lib('R'), 'R', '15');
    add(m, ['Cr' s], lib('C'), 'c', '1e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', num2str(5 - str2double(vf{k})));
    add(m, ['Rr' s], lib('R'), 'R', '30000');
    w(m, 'V5:L1', ['D1' s ':L1']);
    iMeas(m, ['ib' s], 'Vcell:L1', ['Rc' s ':L1']); w(m, ['Rc' s ':R1'], ['D2' s ':L1']);
    w(m, ['D1' s ':R1'], ['D2' s ':R1']); w(m, ['D1' s ':R1'], ['Cr' s ':L1']); w(m, ['Cr' s ':R1'], 'GND:L1');
    w(m, ['D1' s ':R1'], ['Rr' s ':L1']); w(m, ['Rr' s ':R1'], 'GND:L1');
    vMeas(m, ['vr' s], ['D1' s ':R1'], 'GND:L1');
end
vMeas(m, 'v5m', 'V5:L1', 'GND:L1');
setSim(m, 0.05, 'MaxStep', '2e-5');
o = sim(m); v5 = sig(o, 'v5m'); vsi = sig(o, 'vrsi'); vsk = sig(o, 'vrsk'); isi = sig(o, 'ibsi'); isk = sig(o, 'ibsk');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
a = vsi.t < 0.015; b = vsi.t > 0.04;
fprintf('Si: %.2f -> %.2f V, Schottky: %.2f -> %.2f V; cell current before %.2f uA, after Si %.1f uA, Sk %.1f uA; min Si %.2f\n', ...
    mean(vsi.y(a)), mean(vsi.y(b)), mean(vsk.y(vsk.t < 0.015)), mean(vsk.y(vsk.t > 0.04)), 1e6*mean(isi.y(isi.t < 0.015)), ...
    1e6*mean(isi.y(isi.t > 0.04)), 1e6*mean(isk.y(isk.t > 0.04)), min(vsi.y));
[f, ax] = newFig(2, [1.4 1.0]);
ms = 1e3;
plot(ax(1), v5.t*ms, v5.y, ':', 'Color', C('gray'), 'LineWidth', 1.3);
plot(ax(1), vsi.t*ms, vsi.y, 'Color', C('orange')); plot(ax(1), vsk.t*ms, vsk.y, 'Color', C('blue'));
yline(ax(1), 1.8, '--', 'Color', C('red')); text(ax(1), 1, 1.55, 'RTC minimum supply 1.8 V', 'Color', C('red'), 'FontSize', 8);
xlim(ax(1), [0 50]); ylim(ax(1), [0 5.8]); ylabel(ax(1), 'V (V)');
ttl(f, 'Q1.43  Diode-OR battery backup: +5 V main supply and 3 V coin cell feeding a real-time clock');
legend(ax(1), {'+5 V main', 'V_{RTC}, silicon diodes', 'V_{RTC}, Schottky diodes'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 10, mean(vsi.y(a)), sprintf('mains on: %.1f V / %.1f V (5 V - V_f)', mean(vsi.y(a)), mean(vsk.y(vsk.t < 0.015))), 0.03, -0.18, C('orange'));
mark(ax(1), 40, mean(vsk.y(vsk.t > 0.04)), sprintf('cell takes over: %.1f V (Schottky) / %.1f V (Si)', mean(vsk.y(vsk.t > 0.04)), mean(vsi.y(b))), -0.03, -0.24, C('blue'));
plot(ax(2), isi.t*ms, 1e6*isi.y, 'Color', C('orange')); plot(ax(2), isk.t*ms, 1e6*isk.y, '--', 'Color', C('blue'));
xlim(ax(2), [0 50]); ylim(ax(2), [-10 110]); ylabel(ax(2), 'I_{cell} (µA)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 10, 0, 'D2 reverse-biased: cell supplies nothing and is never charged', 0.03, 0.55, C('dark'));
mark(ax(2), 40, 1e6*mean(isk.y(isk.t > 0.04)), 'about 90 µA, no interruption at the change-over', -0.03, -0.62, C('blue'));
footer(f, m); exportFig(f, cfg, 'q1_43');
end

% =========================================================================
%  Q1.44  Relay coil turn-off: flyback diode vs diode + 24 V zener vs 60 V MOSFET avalanche
% =========================================================================
function q44(cfg)
m = newModel('q1_44_relay_flyback');
add(m, 'V12', lib('V'), 'v0', '12'); w(m, 'V12:R1', 'GND:L1');
nm = {'a', 'b', 'c'}; vf = {'0.7', '24.7', '60'};
for k = 1:3
    s = nm{k};
    add(m, ['L' s], lib('L'), 'l', '0.1', 'l_unit', 'H', 'r', '120', 'r_unit', 'Ohm', ...
        'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0.1', 'i_L_unit', 'A');
    add(m, ['Q' s], lib('SW'), 'R_closed', '0.05', 'G_open', '1e-9');
    add(m, ['D' s], lib('D'), 'Vf', vf{k}, 'Ron', '0.2', 'Goff', '1e-9');
    add(m, ['Cd' s], lib('C'), 'c', '1e-9', 'c_unit', 'F', 'r', '10000', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    iMeas(m, ['i' s], 'V12:L1', ['L' s ':L1']);
    w(m, ['L' s ':R1'], ['Q' s ':L1']); w(m, ['Q' s ':R2'], 'GND:L1');
    w(m, ['L' s ':R1'], ['Cd' s ':L1']); w(m, ['Cd' s ':R1'], 'GND:L1');
    w(m, ['L' s ':R1'], ['D' s ':L1']);
    if k < 3, w(m, ['D' s ':R1'], 'V12:L1'); else, w(m, ['D' s ':R1'], 'GND:L1'); end
    drive(m, ['g' s], ['Q' s ':R1'], [0 1; 1e-3 1; 1e-3 + 1e-8 0; 4e-3 0], '1');
    vMeas(m, ['vd' s], ['L' s ':R1'], 'GND:L1');
end
setSim(m, 4e-3, 'MaxStep', '1e-6');
o = sim(m);
r = struct();
for k = 1:3, r(k).v = sig(o, ['vd' nm{k}]); r(k).i = sig(o, ['i' nm{k}]); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:3
    tt = r(k).i.t; ii = r(k).i.y; j = find(tt > 1e-3 & ii < 0.01, 1);
    r(k).toff = (tt(j) - 1e-3)*1e3; r(k).vpk = max(r(k).v.y);
    fprintf('case %d: Vdrain peak %.1f V, current < 10 mA after %.3f ms\n', k, r(k).vpk, r(k).toff);
end
[f, ax] = newFig(2, [1.4 1.1]);
ms = 1e3; t0 = 1e-3; cols = {C('blue'), C('green'), C('red')};
for k = 1:3, plot(ax(1), (r(k).v.t - t0)*ms, r(k).v.y, 'Color', cols{k}); end
xlim(ax(1), [-0.2 1.6]); ylim(ax(1), [-4 70]); ylabel(ax(1), 'V_{drain} (V)');
ttl(f, 'Q1.44  12 V relay coil (0.1 H, 120 \Omega, 100 mA) switched off by a low-side MOSFET');
legend(ax(1), {'flyback diode', 'diode + 24 V zener', 'no diode: MOSFET avalanches at 60 V'}, 'Location', 'east', 'Box', 'off');
mark(ax(1), 0.05, r(1).vpk, sprintf('%.1f V = 12 V + one diode drop', r(1).vpk), 0.05, 0.12, cols{1});
mark(ax(1), 0.05, r(2).vpk, sprintf('%.0f V = 12 + 24 + 0.7', r(2).vpk), 0.18, 0.06, cols{2});
mark(ax(1), 0.02, r(3).vpk, '60 V avalanche: the MOSFET absorbs ½LI^2 = 0.5 mJ', 0.2, -0.04, cols{3});
for k = 1:3, plot(ax(2), (r(k).i.t - t0)*ms, 1e3*r(k).i.y, 'Color', cols{k}); end
xlim(ax(2), [-0.2 1.6]); ylim(ax(2), [-5 110]); ylabel(ax(2), 'I_{coil} (mA)'); xlabel(ax(2), 'time after turn-off (ms)');
mark(ax(2), r(1).toff*0.5, 1e3*interp1(r(1).i.t, r(1).i.y, t0 + r(1).toff*0.5e-3), sprintf('diode only: slow exponential, %.1f ms to 10 mA', r(1).toff), 0.05, 0.25, cols{1});
mark(ax(2), r(2).toff, 10, sprintf('zener: linear ramp, %.2f ms', r(2).toff), 0.06, 0.35, cols{2});
mark(ax(2), r(3).toff, 10, sprintf('%.2f ms', r(3).toff), 0.04, 0.12, cols{3});
footer(f, m); exportFig(f, cfg, 'q1_44');
end

% =========================================================================
%  Q1.45  Resonant (LC + diode) charging vs resistive charging of 10 uF from 12 V
% =========================================================================
function q45(cfg)
m = newModel('q1_45_resonant_charging');
add(m, 'V12', lib('V'), 'v0', '12'); w(m, 'V12:R1', 'GND:L1');
add(m, 'R', lib('R'), 'R', '3.16');
add(m, 'Cr', lib('C'), 'c', '10e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'L', lib('L'), 'l', '100e-6', 'l_unit', 'H', 'r', '0.05', 'r_unit', 'Ohm', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
add(m, 'D', lib('D'), 'Vf', '0.3', 'Ron', '0.01', 'Goff', '1e-9');
add(m, 'Cl', lib('C'), 'c', '10e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
iMeas(m, 'ir', 'V12:L1', 'R:L1'); w(m, 'R:R1', 'Cr:L1'); w(m, 'Cr:R1', 'GND:L1');
iMeas(m, 'il', 'V12:L1', 'L:L1'); w(m, 'L:R1', 'D:L1'); w(m, 'D:R1', 'Cl:L1'); w(m, 'Cl:R1', 'GND:L1');
vMeas(m, 'vr', 'Cr:L1', 'GND:L1'); vMeas(m, 'vl', 'Cl:L1', 'GND:L1');
setSim(m, 300e-6, 'MaxStep', '2e-8');
o = sim(m); vr = sig(o, 'vr'); vl = sig(o, 'vl'); ir = sig(o, 'ir'); il = sig(o, 'il');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Esr = trapz(ir.t, 12*ir.y); Ecr = 0.5*10e-6*vr.y(end)^2;
Esl = trapz(il.t, 12*il.y); Ecl = 0.5*10e-6*vl.y(end)^2;
j = find(il.y > 1e-3, 1, 'last');
fprintf('RC: Vc %.2f, Esrc %.3f mJ, Ec %.3f mJ (%.0f%%); LC: Vc %.2f, Ipk %.2f A, tf %.1f us, Esrc %.3f mJ, Ec %.3f mJ (%.0f%%)\n', ...
    vr.y(end), 1e3*Esr, 1e3*Ecr, 100*Ecr/Esr, vl.y(end), max(il.y), 1e6*il.t(j), 1e3*Esl, 1e3*Ecl, 100*Ecl/Esl);
[f, ax] = newFig(2, [1.3 1.1]);
us = 1e6;
plot(ax(1), vr.t*us, vr.y, 'Color', C('orange')); plot(ax(1), vl.t*us, vl.y, 'Color', C('blue'));
yline(ax(1), 12, ':', 'Color', C('gray'));
xlim(ax(1), [0 300]); ylim(ax(1), [-1 27]); ylabel(ax(1), 'V_C (V)');
ttl(f, 'Q1.45  Charging 10 µF from 12 V: through 3.16 \Omega vs through 100 µH + diode (same 3.8 A peak)');
legend(ax(1), {'resistor', 'inductor + diode'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 200, vl.y(end), sprintf('%.1f V \\approx 2 V_{in}, stops at t_f = \\pi\\surd(LC) = %.0f µs', vl.y(end), 1e6*il.t(j)), -0.02, -0.17, C('blue'));
mark(ax(1), 200, vr.y(end), sprintf('12 V: %.0f%% of the energy lost in R', 100*(1 - Ecr/Esr)), -0.02, -0.2, C('orange'));
plot(ax(2), ir.t*us, ir.y, 'Color', C('orange')); plot(ax(2), il.t*us, il.y, 'Color', C('blue'));
xlim(ax(2), [0 300]); ylim(ax(2), [-0.3 4.5]); ylabel(ax(2), 'I (A)'); xlabel(ax(2), 'time (µs)');
[ip, k] = max(il.y);
mark(ax(2), il.t(k)*us, ip, sprintf('half-sine, %.2f A peak; %.0f%% of the source energy ends up in C', ip, 100*Ecl/Esl), 0.04, -0.02, C('blue'));
mark(ax(2), 20, interp1(ir.t, ir.y, 20e-6), 'exponential, \tau = RC = 32 µs', 0.06, 0.1, C('orange'));
footer(f, m); exportFig(f, cfg, 'q1_45');
end

% =========================================================================
%  Q1.46  10 V, 1 kHz across 10 mH and across 10 uF: reactance and 90-degree phase
% =========================================================================
function q46(cfg)
m = newModel('q1_46_reactance_L_vs_C');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
T = 5e-3; t = linspace(0, T, 50001)';
drive(m, 'vs', 'Vs:R1', [t 10*sin(2*pi*1000*t)], 'V');
add(m, 'L', lib('L'), 'l', '10e-3', 'l_unit', 'H', 'r', '1e-3', 'r_unit', 'Ohm', ...
    'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', num2str(-10/(2*pi*1000*0.01)), 'i_L_unit', 'A');
add(m, 'Rc', lib('R'), 'R', '1e-3');
add(m, 'C', lib('C'), 'c', '10e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
iMeas(m, 'il', 'Vs:L1', 'L:L1'); w(m, 'L:R1', 'GND:L1');
iMeas(m, 'ic', 'Vs:L1', 'Rc:L1'); w(m, 'Rc:R1', 'C:L1'); w(m, 'C:R1', 'GND:L1');
vMeas(m, 'v', 'Vs:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m); v = sig(o, 'v'); il = sig(o, 'il'); ic = sig(o, 'ic');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = il.t > 2e-3;
fprintf('IL pk %.4f A (XL %.1f), IC pk %.4f A (XC %.2f)\n', max(il.y(z)), 10/max(il.y(z)), max(ic.y(z)), 10/max(ic.y(z)));
[f, ax] = newFig(2, [1.0 1.4]);
ms = 1e3; t0 = 2e-3;
plot(ax(1), (v.t - t0)*ms, v.y, 'Color', C('dark'));
xlim(ax(1), [0 2]); ylim(ax(1), [-13 13]); ylabel(ax(1), 'V (V)');
ttl(f, 'Q1.46  10 V peak, 1 kHz across 10 mH and across 10 µF: reactance and the 90° phase shift');
mark(ax(1), 0.25, 10, 'voltage peak at 0.25 ms', 0.03, -0.12, C('dark'));
plot(ax(2), (il.t - t0)*ms, il.y, 'Color', C('orange')); plot(ax(2), (ic.t - t0)*ms, ic.y, 'Color', C('blue'));
xlim(ax(2), [0 2]); ylim(ax(2), [-0.8 0.95]); ylabel(ax(2), 'I (A)'); xlabel(ax(2), 'time (ms)');
legend(ax(2), {'I_L (10 mH)', 'I_C (10 µF)'}, 'Location', 'northeast', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(2), 0, max(ic.y(z)), sprintf('I_C = %.3f A peak (X_C = %.1f \\Omega), peaks 90° BEFORE V', max(ic.y(z)), 10/max(ic.y(z))), 0.03, 0.08, C('blue'));
mark(ax(2), 0.5, max(il.y(z)), sprintf('I_L = %.3f A peak (X_L = %.1f \\Omega), peaks 90° AFTER V', max(il.y(z)), 10/max(il.y(z))), 0.03, 0.22, C('orange'));
footer(f, m); exportFig(f, cfg, 'q1_46');
end

% =========================================================================
%  Q1.47  Real 100 nF decoupling capacitor (ESR 20 mOhm, ESL 1 nH): |Z| vs frequency
% =========================================================================
function q47(cfg)
m = newModel('q1_47_decap_impedance');
add(m, 'Is', lib('CI'));
add(m, 'Cd', lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Ld', lib('L'), 'l', '1e-9', 'l_unit', 'H', 'r', '0.02', 'r_unit', 'Ohm', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
w(m, 'Is:L1', 'Ld:L1'); w(m, 'Ld:R1', 'Cd:L1'); w(m, 'Cd:R1', 'GND:L1'); w(m, 'Is:R2', 'GND:L1');
vMeas(m, 'v', 'Ld:L1', 'GND:L1');
fq = [0.1 0.3 1 3 8 15.915 30 100 300]*1e6; I0 = 0.01; zs = zeros(size(fq)); ps = zs;
hws = get_param(m, 'ModelWorkspace');
for k = 1:numel(fq)
    T = 24/fq(k); t = linspace(0, T, 24*400 + 1)';
    if k == 1
        drive(m, 'is', 'Is:R1', [t I0*sin(2*pi*fq(k)*t)], 'A');
    else
        assignin(hws, 'u_is', [t I0*sin(2*pi*fq(k)*t)]);
    end
    setSim(m, T, 'MaxStep', num2str(1/fq(k)/400));
    o = sim(m); v = sig(o, 'v');
    tt = linspace(8/fq(k), v.t(end), 16*400 + 1)'; vv = interp1(v.t, v.y, tt); vv = vv - mean(vv);
    a = 2*mean(vv.*sin(2*pi*fq(k)*tt)); b = 2*mean(vv.*cos(2*pi*fq(k)*tt));
    zs(k) = hypot(a, b)/I0; ps(k) = atan2d(b, a);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('f(MHz) |Z|(ohm) phase(deg):\n'); fprintf('  %6.1f  %8.4f  %6.1f\n', [fq/1e6; zs; ps]);
ff = logspace(4, 9, 600); w2 = 2*pi*ff;
Z = 0.02 + 1j*w2*1e-9 + 1./(1j*w2*100e-9);
[f, ax] = newFig(2, [1.6 0.9]);
set(ax, 'XScale', 'log'); set(ax(1), 'YScale', 'log');
kc = ff <= 1e8; kl = ff >= 1e6;
loglog(ax(1), ff(kc), 1./(w2(kc)*100e-9), '--', 'Color', C('blue'), 'LineWidth', 1.0);
loglog(ax(1), ff(kl), w2(kl)*1e-9, '--', 'Color', C('orange'), 'LineWidth', 1.0);
loglog(ax(1), ff, abs(Z), 'Color', C('dark'));
loglog(ax(1), fq, zs, 'o', 'MarkerSize', 6, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
xlim(ax(1), [1e4 1e9]); ylim(ax(1), [1e-3 300]); ylabel(ax(1), '|Z| (\Omega)');
ttl(f, 'Q1.47  Real 100 nF decoupling capacitor (ESR 20 m\Omega, ESL 1 nH): impedance vs frequency');
legend(ax(1), {'ideal 100 nF: 1/\omegaC', '1 nH: \omegaL', 'real capacitor', 'Simscape points'}, 'Location', 'southwest', 'Box', 'off', 'NumColumns', 2);
[zm, km] = min(zs);
plot(ax(1), [fq(km) 1.2e7], [zm 0.0045], '-', 'Color', [C('red') 0.6], 'LineWidth', 0.8, 'HandleVisibility', 'off');
text(ax(1), 6e6, 0.0045, sprintf('self-resonance 15.9 MHz: |Z| = ESR = %.0f m\\Omega', 1e3*zm), 'Color', C('red'), 'FontSize', 7.8, ...
    'BackgroundColor', 'w', 'EdgeColor', C('red'), 'Margin', 1.5);
plot(ax(1), [1e5 1.25e5], [zs(1) 45], '-', 'Color', [C('blue') 0.6], 'LineWidth', 0.8, 'HandleVisibility', 'off');
text(ax(1), 1.3e5, 45, sprintf('100 kHz: %.1f \\Omega (capacitive)', zs(1)), 'Color', C('blue'), 'FontSize', 7.8, ...
    'BackgroundColor', 'w', 'EdgeColor', C('blue'), 'Margin', 1.5);
mark(ax(1), 3e8, zs(end), sprintf('300 MHz: %.2f \\Omega, behaves as an inductor', zs(end)), -0.04, 0.08, C('orange'));
semilogx(ax(2), ff, angle(Z)*180/pi, 'Color', C('dark')); semilogx(ax(2), fq, ps, 'o', 'MarkerSize', 6, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
xlim(ax(2), [1e4 1e9]); ylim(ax(2), [-100 100]); ax(2).YTick = -90:45:90; ylabel(ax(2), 'phase of Z (°)'); xlabel(ax(2), 'frequency (Hz)');
mark(ax(2), 1e6, -90, '-90°: current leads (capacitive)', 0.03, 0.3, C('blue'));
mark(ax(2), 1e8, 90, '+90°: current lags (inductive)', -0.03, -0.3, C('orange'));
footer(f, m); exportFig(f, cfg, 'q1_47');
end

% =========================================================================
%  Q1.48  Series RC at 1 kHz, R = X_C = 1 k: V_R and V_C are 7.07 V each, not 5 V
% =========================================================================
function q48(cfg)
m = newModel('q1_48_rc_phasors');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
T = 6e-3; t = linspace(0, T, 60001)';
drive(m, 'vs', 'Vs:R1', [t 10*sin(2*pi*1000*t)], 'V');
add(m, 'R', lib('R'), 'R', '1000');
add(m, 'C', lib('C'), 'c', num2str(1/(2*pi*1000*1000)), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Vs:L1', 'R:L1'); w(m, 'R:R1', 'C:L1'); w(m, 'C:R1', 'GND:L1');
vMeas(m, 'vin', 'Vs:L1', 'GND:L1'); vMeas(m, 'vr', 'R:L1', 'R:R1'); vMeas(m, 'vc', 'C:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m); vin = sig(o, 'vin'); vr = sig(o, 'vr'); vc = sig(o, 'vc');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tt = linspace(3e-3, 6e-3, 30001)';
ph = @(s) deal(hypot(2*mean(interp1(s.t, s.y, tt).*sin(2*pi*1000*tt)), 2*mean(interp1(s.t, s.y, tt).*cos(2*pi*1000*tt))), ...
    atan2d(2*mean(interp1(s.t, s.y, tt).*cos(2*pi*1000*tt)), 2*mean(interp1(s.t, s.y, tt).*sin(2*pi*1000*tt))));
[ai, pi_] = ph(vin); [ar, pr] = ph(vr); [ac, pc] = ph(vc);
fprintf('Vin %.2f@%.1f, VR %.3f@%.1f, VC %.3f@%.1f, I %.3f mA\n', ai, pi_, ar, pr, ac, pc, ar);
[f, ax] = newFig(2, [1.3 1.3]);
ms = 1e3; t0 = 4e-3;
plot(ax(1), (vin.t - t0)*ms, vin.y, 'Color', C('dark')); plot(ax(1), (vr.t - t0)*ms, vr.y, 'Color', C('orange')); plot(ax(1), (vc.t - t0)*ms, vc.y, 'Color', C('blue'));
xlim(ax(1), [0 2]); ylim(ax(1), [-12 15]); ylabel(ax(1), 'V (V)'); xlabel(ax(1), 'time (ms)');
ttl(f, 'Q1.48  10 V peak, 1 kHz into 1 k\Omega + 159 nF (X_C = 1 k\Omega): the part voltages add as phasors');
legend(ax(1), {'V_{in}', 'V_R', 'V_C'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 0.125, ar, sprintf('V_R = %.2f V peak, %.0f° ahead of V_{in}', ar, pr - pi_), 0.03, -0.12, C('orange'));
mark(ax(1), 1.375, ac, sprintf('V_C = %.2f V peak, %.0f° behind', ac, pi_ - pc), 0.02, -0.12, C('blue'));
axis(ax(2), 'equal'); hold(ax(2), 'on');
vecs = {[0 ai], [ar*cosd(pr - pi_) ar*sind(pr - pi_)], [ac*cosd(pc - pi_) ac*sind(pc - pi_)]};
cols = {C('dark'), C('orange'), C('blue')};
quiver(ax(2), 0, 0, ai, 0, 0, 'Color', cols{1}, 'LineWidth', 2, 'MaxHeadSize', 0.25);
quiver(ax(2), 0, 0, vecs{2}(1), vecs{2}(2), 0, 'Color', cols{2}, 'LineWidth', 2, 'MaxHeadSize', 0.35);
quiver(ax(2), vecs{2}(1), vecs{2}(2), vecs{3}(1), vecs{3}(2), 0, 'Color', cols{3}, 'LineWidth', 2, 'MaxHeadSize', 0.35);
xlim(ax(2), [-1 22]); ylim(ax(2), [-2 8.5]); ylabel(ax(2), 'imaginary (V)'); xlabel(ax(2), 'real (V)');
text(ax(2), 6.5, -0.9, sprintf('V_{in} = %.1f V \\angle 0°', ai), 'Color', cols{1}, 'FontSize', 8.5, 'FontWeight', 'bold');
text(ax(2), -0.5, 6.6, sprintf('V_R = %.2f \\angle +45°', ar), 'Color', cols{2}, 'FontSize', 8.5, 'FontWeight', 'bold');
text(ax(2), 7.0, 6.6, sprintf('V_C = %.2f \\angle -45°', ac), 'Color', cols{3}, 'FontSize', 8.5, 'FontWeight', 'bold');
text(ax(2), 12.2, 3.0, {'7.07 + 7.07 = 14.1 as numbers,', 'but V_R + V_C = 10 V as phasors', '(\surd(7.07^2 + 7.07^2) = 10)'}, 'Color', C('dark'), 'FontSize', 8);
footer(f, m); exportFig(f, cfg, 'q1_48');
end

% =========================================================================
%  Q1.49  Measuring an unknown impedance with a scope and a 100 ohm sense resistor
% =========================================================================
function q49(cfg)
m = newModel('q1_49_measure_impedance');
add(m, 'Vg', lib('CV')); add(m, 'Rg', lib('R'), 'R', '50');
T = 6e-3; t = linspace(0, T, 60001)';
drive(m, 'vg', 'Vg:R1', [t 2*sin(2*pi*1000*t)], 'V');
add(m, 'Ldut', lib('L'), 'l', '10e-3', 'l_unit', 'H', 'r', '30', 'r_unit', 'Ohm', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
add(m, 'Rs', lib('R'), 'R', '100');
w(m, 'Vg:L1', 'Rg:L1'); w(m, 'Rg:R1', 'Ldut:L1'); w(m, 'Ldut:R1', 'Rs:L1'); w(m, 'Rs:R1', 'GND:L1'); w(m, 'Vg:R2', 'GND:L1');
vMeas(m, 'ch1', 'Ldut:L1', 'GND:L1'); vMeas(m, 'ch2', 'Rs:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m); c1 = sig(o, 'ch1'); c2 = sig(o, 'ch2');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tt = linspace(3e-3, 6e-3, 30001)'; w0 = 2*pi*1000;
P = @(s) 2*mean(interp1(s.t, s.y, tt).*exp(-1j*w0*tt));
V1 = P(c1); V2 = P(c2); I = V2/100; Zt = V1/I; Zd = Zt - 100;
dt = angle(V1/V2)/w0;
fprintf('CH1 %.3f V pk, CH2 %.3f V pk, dt %.1f us (%.1f deg); Ztot %.1f%+.1fj, Zdut %.2f%+.2fj = %.1f ohm @ %.1f deg; L = %.2f mH\n', ...
    abs(V1), abs(V2), 1e6*dt, angle(V1/V2)*180/pi, real(Zt), imag(Zt), real(Zd), imag(Zd), abs(Zd), angle(Zd)*180/pi, 1e3*imag(Zd)/w0);
[f, ax] = newFig(1, 1.6);
us = 1e6; t0 = 4e-3;
plot(ax, (c1.t - t0)*us, c1.y, 'Color', C('orange')); plot(ax, (c2.t - t0)*us, c2.y, 'Color', C('blue'));
xlim(ax, [0 1500]); ylim(ax, [-3.4 2.9]); ylabel(ax, 'V (V)'); xlabel(ax, 'time (µs)');
ttl(f, 'Q1.49  Measuring an unknown part (10 mH, 30 \Omega) with a 100 \Omega sense resistor at 1 kHz');
legend(ax, {'CH1: across DUT + R_s', 'CH2: across R_s (= current \times 100 \Omega)'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
z = c1.t > t0 & c1.t < t0 + 1e-3; [a1, i1] = max(c1.y(z)); tz = c1.t(z); [a2, i2] = max(c2.y(z)); tz2 = c2.t(z);
mark(ax, (tz(i1) - t0)*us, a1, sprintf('CH1 %.2f V peak', a1), -0.03, 0.06, C('orange'));
mark(ax, (tz2(i2) - t0)*us, a2, sprintf('CH2 %.3f V peak  \\rightarrow  I = %.2f mA peak; peaks %.0f µs later (%.1f°)', a2, 10*a2, 1e6*dt, angle(V1/V2)*180/pi), 0.03, -0.18, C('blue'));
text(ax, 20, -2.75, {sprintf('Z_{total} = %.0f\\angle%.1f° \\Omega = %.0f + j%.1f \\Omega', abs(Zt), angle(Zt)*180/pi, real(Zt), imag(Zt)), ...
    sprintf('Z_{DUT} = Z_{total} - 100 = %.1f + j%.1f \\Omega  \\rightarrow  R = %.0f \\Omega, L = %.2f mH', real(Zd), imag(Zd), real(Zd), 1e3*imag(Zd)/w0)}, ...
    'Color', C('dark'), 'FontSize', 8, 'BackgroundColor', 'w', 'EdgeColor', C('gray'), 'Margin', 3);
footer(f, m); exportFig(f, cfg, 'q1_49');
end

% =========================================================================
%  Q1.50  Capacitive-dropper supply: 230 V, 50 Hz -> 470 nF X2 -> bridge -> 12 V zener
% =========================================================================
function q50(cfg)
m = newModel('q1_50_capacitive_dropper');
T = 0.4;
ac_secondary(m, 230, 100, T);
add(m, 'Cx', lib('C'), 'c', '470e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Co', lib('C'), 'c', '470e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '12');
add(m, 'Dz', lib('D'), 'Vf', '12', 'Ron', '1', 'Goff', '1e-9');
add(m, 'RL', lib('R'), 'R', '680');
w(m, 'Rw:R1', 'Cx:L1');
bridge(m, 'Cx:R1', 'Vac:R2', 'Co:L1'); w(m, 'Co:R1', 'GND:L1');
w(m, 'Co:L1', 'Dz:L1'); w(m, 'Dz:R1', 'GND:L1'); w(m, 'Co:L1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vMeas(m, 'vo', 'Co:L1', 'GND:L1'); vMeas(m, 'vac', 'Vac:L1', 'Vac:R2'); vMeas(m, 'vcx', 'Cx:L1', 'Cx:R1');
setSim(m, T, 'MaxStep', '2e-5');
o = sim(m); is = sig(o, 'isec'); vo = sig(o, 'vo'); va = sig(o, 'vac'); vx = sig(o, 'vcx');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tt = linspace(0.3, 0.4, 20001)'; ii = interp1(is.t, is.y, tt); vv = interp1(va.t, va.y, tt); xx = interp1(vx.t, vx.y, tt); oo = interp1(vo.t, vo.y, tt);
irms = sqrt(mean(ii.^2)); pcx = mean(xx.*ii); pr = mean(ii.^2)*100; pin = mean(vv.*ii); pl = mean(oo.^2)/680;
fprintf('Irms %.1f mA, Vout %.2f V, load %.1f mA, P_in %.3f W, P_R %.3f W, P_Cx %.4f W, P_load %.3f W, Vcx pk %.0f V\n', ...
    1e3*irms, mean(oo), 1e3*mean(oo)/680, pin, pr, pcx, pl, max(abs(xx)));
[f, ax] = newFig(2, [1.4 1.0]);
ms = 1e3; t0 = 0.36;
yyl = 400;
plot(ax(1), (va.t - t0)*ms, va.y/yyl*60, ':', 'Color', C('dark'), 'LineWidth', 1.2);
plot(ax(1), (is.t - t0)*ms, 1e3*is.y, 'Color', C('red'));
xlim(ax(1), [0 40]); ylim(ax(1), [-75 85]); ylabel(ax(1), 'I_{mains} (mA)');
ttl(f, 'Q1.50  Capacitive dropper on 230 V, 50 Hz: 470 nF X2 + 100 \Omega, bridge, 12 V zener, 680 \Omega load');
legend(ax(1), {'mains voltage (scaled, 325 V peak)', 'mains current'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
[ip, k] = max(1e3*ii(tt > t0 & tt < t0 + 0.02)); tq = tt(tt > t0 & tt < t0 + 0.02);
mark(ax(1), (tq(k) - t0)*ms, ip, sprintf('%.0f mA rms set by X_C = 6.8 k\\Omega; leads V by almost 90°', 1e3*irms), 0.04, -0.06, C('red'));
plot(ax(2), (vo.t - t0)*ms, vo.y, 'Color', C('blue'));
xlim(ax(2), [0 40]); ylim(ax(2), [-4 16]); ylabel(ax(2), 'V_{out} (V)'); xlabel(ax(2), 'time (ms), steady state');
mark(ax(2), 20, mean(oo), sprintf('%.1f V, %.1f mA load', mean(oo), 1e3*mean(oo)/680), 0.03, -0.17, C('blue'));
text(ax(2), 0.6, 0.6, {sprintf('mains power in: %.2f W  (load %.2f W, zener + diodes + R the rest)', pin, pl), ...
    sprintf('X2 capacitor: %.3f W (reactive, no heat)  |  a resistor dropping the same current: %.1f W', abs(pcx), irms*218)}, ...
    'Color', C('dark'), 'FontSize', 8, 'BackgroundColor', 'w', 'EdgeColor', C('gray'), 'Margin', 3);
footer(f, m); exportFig(f, cfg, 'q1_50');
end

% =========================================================================
%  T1.11 helper: 230 V rms, 50 Hz controlled source between 'Vs:L1' and GND
% =========================================================================
function mains_src(m, T)
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
t = linspace(0, T, round(T*200000) + 1)';
drive(m, 'vs', 'Vs:R1', [t 230*sqrt(2)*sin(2*pi*50*t)], 'V');
vMeas(m, 'v', 'Vs:L1', 'GND:L1');
end

function [vr, ir, P, S, pf, ph] = acpower(v, i, t0, t1)
% rms, real/apparent power, PF and phase (current relative to voltage, + = leads) over [t0 t1]
tt = linspace(t0, t1, 40001)'; vv = interp1(v.t, v.y, tt); ii = interp1(i.t, i.y, tt);
vr = sqrt(mean(vv.^2)); ir = sqrt(mean(ii.^2)); P = mean(vv.*ii); S = vr*ir; pf = P/S;
w0 = 2*pi*50; ph = angle(mean(ii.*exp(-1j*w0*tt))/mean(vv.*exp(-1j*w0*tt)))*180/pi;
end

% =========================================================================
%  Q1.51  10 uF across 230 V, 50 Hz: current flows, average power is zero
% =========================================================================
function q51(cfg)
m = newModel('q1_51_capacitor_power'); T = 0.1;
mains_src(m, T);
add(m, 'Rs', lib('R'), 'R', '0.01');
add(m, 'C', lib('C'), 'c', '10e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
iMeas(m, 'i', 'Vs:L1', 'Rs:L1'); w(m, 'Rs:R1', 'C:L1'); w(m, 'C:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-5');
o = sim(m); v = sig(o, 'v'); i = sig(o, 'i');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[vr, ir, P, S, pf, ph] = acpower(v, i, 0.04, 0.1);
fprintf('Vrms %.1f, Irms %.4f, P %.4f W, S %.1f VA, PF %.4f, phase %.1f\n', vr, ir, P, S, pf, ph);
tt = linspace(0.04, 0.08, 8001)'; vv = interp1(v.t, v.y, tt); ii = interp1(i.t, i.y, tt); pp = vv.*ii;
[f, ax] = newFig(2, [1.2 1.3]);
ms = 1e3; t0 = 0.04; x = (tt - t0)*ms;
plot(ax(1), x, vv, 'Color', C('dark')); plot(ax(1), x, ii*300, 'Color', C('blue'));
xlim(ax(1), [0 40]); ylim(ax(1), [-420 480]); ylabel(ax(1), 'V (V),  I \times 300');
ttl(f, 'Q1.51  10 µF across 230 V, 50 Hz: 0.72 A flows, but the average power is zero');
legend(ax(1), {'v(t), 325 V peak', sprintf('i(t) \\times 300, %.2f A rms, leads by 90°', ir)}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
area(ax(2), x, max(pp, 0), 'FaceColor', C('red'), 'FaceAlpha', 0.25, 'EdgeColor', 'none');
area(ax(2), x, min(pp, 0), 'FaceColor', C('green'), 'FaceAlpha', 0.25, 'EdgeColor', 'none');
plot(ax(2), x, pp, 'Color', C('dark')); yline(ax(2), 0, '-', 'Color', C('gray'));
xlim(ax(2), [0 40]); ylim(ax(2), [-230 260]); ylabel(ax(2), 'p(t) = v \times i (W)'); xlabel(ax(2), 'time (ms), steady state');
[pm, k] = max(pp(x < 10));
mark(ax(2), x(k), pm, sprintf('capacitor charging: takes energy (%.0f W peak)', pm), 0.03, 0.02, C('red'));
[pn, k2] = min(pp(x < 10));
mark(ax(2), x(k2), pn, 'discharging: gives the same energy back', 0.03, -0.02, C('green'));
mark(ax(2), 30, 0, sprintf('average P = %.3f W;  V_{rms} \\times I_{rms} = %.0f VA (reactive)', P, S), 0.0, 0.33, C('dark'));
footer(f, m); exportFig(f, cfg, 'q1_51');
end

% =========================================================================
%  Q1.52  1 k + 1 uF in series on 230 V, 50 Hz: power, apparent power, PF
% =========================================================================
function q52(cfg)
m = newModel('q1_52_series_rc_power'); T = 0.12;
mains_src(m, T);
add(m, 'R', lib('R'), 'R', '1000');
add(m, 'C', lib('C'), 'c', '1e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
iMeas(m, 'i', 'Vs:L1', 'R:L1'); w(m, 'R:R1', 'C:L1'); w(m, 'C:R1', 'GND:L1');
vMeas(m, 'vr', 'R:L1', 'R:R1'); vMeas(m, 'vc', 'C:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-5');
o = sim(m); v = sig(o, 'v'); i = sig(o, 'i'); vr_ = sig(o, 'vr'); vc = sig(o, 'vc');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[vr, ir, P, S, pf, ph] = acpower(v, i, 0.06, 0.12);
[~, ~, PR] = acpower(vr_, i, 0.06, 0.12); [~, ~, PC] = acpower(vc, i, 0.06, 0.12);
fprintf('Irms %.2f mA, P %.3f W (R %.3f, C %.4f), S %.2f VA, PF %.3f, phase %.1f\n', 1e3*ir, P, PR, PC, S, pf, ph);
tt = linspace(0.08, 0.12, 8001)'; vv = interp1(v.t, v.y, tt); ii = interp1(i.t, i.y, tt);
pr = interp1(vr_.t, vr_.y, tt).*ii; pc = interp1(vc.t, vc.y, tt).*ii;
[f, ax] = newFig(2, [1.1 1.4]);
ms = 1e3; x = (tt - 0.08)*ms;
plot(ax(1), x, vv, 'Color', C('dark')); plot(ax(1), x, ii*3000, 'Color', C('blue'));
xlim(ax(1), [0 40]); ylim(ax(1), [-400 530]); ylabel(ax(1), 'V (V),  I \times 3000');
ttl(f, 'Q1.52  1 k\Omega + 1 µF in series on 230 V, 50 Hz: where the power goes, and the power factor');
legend(ax(1), {'v(t)', sprintf('i(t) \\times 3000: %.1f mA rms, leads by %.0f°', 1e3*ir, ph)}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
plot(ax(2), x, vv.*ii, 'Color', C('dark')); plot(ax(2), x, pr, 'Color', C('red')); plot(ax(2), x, pc, 'Color', C('blue'));
yline(ax(2), P, '--', 'Color', C('red'), 'LineWidth', 1);
xlim(ax(2), [0 40]); ylim(ax(2), [-30 36]); ylabel(ax(2), 'p(t) (W)'); xlabel(ax(2), 'time (ms), steady state');
legend(ax(2), {'total v \times i', 'resistor', 'capacitor'}, 'Location', 'northeast', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(2), 39, P, sprintf('average: %.2f W, all in R (C: %.3f W)', P, abs(PC)), -0.02, -0.42, C('red'));
mark(ax(2), 1, 0, sprintf('S = V_{rms}I_{rms} = %.1f VA,  PF = P/S = %.2f = cos %.0f°', S, pf, ph), 0.02, -0.48, C('dark'));
footer(f, m); exportFig(f, cfg, 'q1_52');
end

% =========================================================================
%  Q1.53  Motor-like RL load (20 ohm + 50 mH) on 230 V: parallel-capacitor PF correction
% =========================================================================
function q53(cfg)
m = newModel('q1_53_pf_correction'); T = 0.2;
mains_src(m, T);
Cc = (2*pi*50*0.05)/(2*pi*50*(20^2 + (2*pi*50*0.05)^2));
for s = {'a', 'b'}
    k = s{1};
    add(m, ['R' k], lib('R'), 'R', '20');
    add(m, ['L' k], lib('L'), 'l', '0.05', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
    add(m, ['N' k], lib('R'), 'R', '1e-4');
    iMeas(m, ['i' k], 'Vs:L1', ['N' k ':L1']);
    w(m, ['N' k ':R1'], ['R' k ':L1']); w(m, ['R' k ':R1'], ['L' k ':L1']); w(m, ['L' k ':R1'], 'GND:L1');
end
% case b: correction capacitor across the load, after the line-current sensor
add(m, 'Cpf', lib('C'), 'c', num2str(Cc), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Rcs', lib('R'), 'R', '0.01');
w(m, 'Nb:R1', 'Rcs:L1'); w(m, 'Rcs:R1', 'Cpf:L1'); w(m, 'Cpf:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-5');
o = sim(m); v = sig(o, 'v'); ia = sig(o, 'ia'); ib = sig(o, 'ib');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
r = struct();
[r.vr, r.ia, r.Pa, r.Sa, r.pfa, r.pha] = acpower(v, ia, 0.12, 0.2);
[~, r.ib, r.Pb, r.Sb, r.pfb, r.phb] = acpower(v, ib, 0.12, 0.2);
fprintf('C = %.1f uF; before: I %.2f A, P %.0f W, S %.0f VA, PF %.3f, ph %.1f; after: I %.2f A, P %.0f W, S %.0f VA, PF %.3f, ph %.1f\n', ...
    1e6*Cc, r.ia, r.Pa, r.Sa, r.pfa, r.pha, r.ib, r.Pb, r.Sb, r.pfb, r.phb);
tt = linspace(0.16, 0.2, 8001)'; x = (tt - 0.16)*1e3;
[f, ax] = newFig(1, 1.7);
plot(ax, x, interp1(v.t, v.y, tt)/30, ':', 'Color', C('dark'), 'LineWidth', 1.3);
plot(ax, x, interp1(ia.t, ia.y, tt), 'Color', C('orange')); plot(ax, x, interp1(ib.t, ib.y, tt), 'Color', C('blue'));
xlim(ax, [0 40]); ylim(ax, [-24 19]); ylabel(ax, 'line current (A)'); xlabel(ax, 'time (ms), steady state');
ttl(f, sprintf('Q1.53  20 \\Omega + 50 mH motor-like load on 230 V, 50 Hz, before and after a %.0f µF parallel capacitor', 1e6*Cc));
legend(ax, {'mains voltage / 30', 'line current, load alone', sprintf('line current with %.0f µF across the load', 1e6*Cc)}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
ta = x(find(interp1(ia.t, ia.y, tt) == max(interp1(ia.t, ia.y, tt)), 1));
mark(ax, ta, r.ia*sqrt(2), sprintf('%.2f A rms, lags %.0f°, PF %.2f', r.ia, -r.pha, r.pfa), 0.03, 0.02, C('orange'));
tb = x(find(interp1(ib.t, ib.y, tt) == min(interp1(ib.t, ib.y, tt)), 1));
mark(ax, tb, -r.ib*sqrt(2), sprintf('%.2f A rms, in phase, PF %.2f', r.ib, r.pfb), -0.03, -0.12, C('blue'));
text(ax, 20, -21, sprintf('real power unchanged: %.0f W  \\rightarrow  %.0f W;  apparent power %.0f VA \\rightarrow %.0f VA', r.Pa, r.Pb, r.Sa, r.Sb), ...
    'Color', C('dark'), 'FontSize', 8, 'BackgroundColor', 'w', 'EdgeColor', C('gray'), 'Margin', 2, 'HorizontalAlignment', 'center');
footer(f, m); exportFig(f, cfg, 'q1_53');
end

% =========================================================================
%  Q1.54  Bench: V_rms x I_rms is not watts (small fan motor, 300 ohm + 1.5 H)
% =========================================================================
function q54(cfg)
m = newModel('q1_54_measure_real_power'); T = 0.2;
mains_src(m, T);
add(m, 'R', lib('R'), 'R', '300');
add(m, 'L', lib('L'), 'l', '1.5', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
iMeas(m, 'i', 'Vs:L1', 'R:L1'); w(m, 'R:R1', 'L:L1'); w(m, 'L:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-5');
o = sim(m); v = sig(o, 'v'); i = sig(o, 'i');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[vr, ir, P, S, pf, ph] = acpower(v, i, 0.12, 0.2);
dt = -ph/360/50;
fprintf('Vrms %.1f, Irms %.4f, S %.1f VA, P %.1f W, PF %.3f, phase %.1f, dt %.2f ms\n', vr, ir, S, P, pf, ph, 1e3*dt);
tt = linspace(0.16, 0.2, 8001)'; x = (tt - 0.16)*1e3; vv = interp1(v.t, v.y, tt); ii = interp1(i.t, i.y, tt); pp = vv.*ii;
[f, ax] = newFig(2, [1.2 1.3]);
plot(ax(1), x, vv, 'Color', C('dark')); plot(ax(1), x, ii*500, 'Color', C('blue'));
xlim(ax(1), [0 40]); ylim(ax(1), [-540 480]); ylabel(ax(1), 'V (V),  I \times 500');
ttl(f, 'Q1.54  Fan motor (300 \Omega + 1.5 H) on 230 V: the DMM product says 95 VA, the real power is 51 W');
legend(ax(1), {'CH1: v(t)', 'CH2: i(t) \times 500 (current probe)'}, 'Location', 'south', 'Box', 'off', 'Orientation', 'horizontal');
[~, k1] = max(vv(x < 20)); [~, k2] = max(ii(x < 20 & x > x(k1)));
xi = x(x < 20 & x > x(k1));
mark(ax(1), xi(k2), max(ii(x < 20 & x > x(k1)))*500, sprintf('current peaks %.2f ms after voltage = %.0f° \\rightarrow PF = cos %.0f° = %.2f', 1e3*dt, -ph, -ph, pf), 0.03, 0.06, C('blue'));
plot(ax(2), x, pp, 'Color', C('dark')); yline(ax(2), P, '--', 'Color', C('red'), 'LineWidth', 1.2); yline(ax(2), S, ':', 'Color', C('gray'), 'LineWidth', 1.2);
yline(ax(2), 0, '-', 'Color', C('gray'));
xlim(ax(2), [0 40]); ylim(ax(2), [-60 190]); ylabel(ax(2), 'scope math: v \times i (W)'); xlabel(ax(2), 'time (ms), steady state');
mark(ax(2), 37, P, sprintf('mean of v \\times i = real power %.1f W', P), -0.02, -0.2, C('red'));
mark(ax(2), 37, S, sprintf('V_{rms} \\times I_{rms} = %.0f VA (apparent)', S), -0.02, 0.1, C('gray'));
[pn, kn] = min(pp(x < 20)); mark(ax(2), x(kn), pn, 'negative: the coil returns energy to the mains', 0.03, -0.02, C('green'));
footer(f, m); exportFig(f, cfg, 'q1_54');
end

% =========================================================================
%  Q1.55  EMI-filter X capacitor + bleeder: reactive current, standby watts, discharge on unplug
% =========================================================================
function q55(cfg)
m = newModel('q1_55_xcap_bleeder'); T = 1.3;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
t = linspace(0, T, round(T*200000) + 1)';
drive(m, 'vs', 'Vs:R1', [t 230*sqrt(2)*sin(2*pi*50*t)], 'V');
cs = {'470e-9', '2.2e-6'}; rb = {'1e6', '220e3'}; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['S' s], lib('SW'), 'R_closed', '0.01', 'G_open', '1e-12');
    add(m, ['C' s], lib('C'), 'c', cs{k}, 'c_unit', 'F', 'r', '0.05', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['Rb' s], lib('R'), 'R', rb{k});
    iMeas(m, ['i' s], 'Vs:L1', ['S' s ':L1']); w(m, ['S' s ':R2'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    w(m, ['C' s ':L1'], ['Rb' s ':L1']); w(m, ['Rb' s ':R1'], 'GND:L1');
    drive(m, ['g' s], ['S' s ':R1'], [0 1; 0.105 1; 0.105 + 1e-6 0; T 0], '1');
    vMeas(m, ['vc' s], ['C' s ':L1'], 'GND:L1');
end
vMeas(m, 'v', 'Vs:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-5');
o = sim(m); v = sig(o, 'v'); ia = sig(o, 'ia'); ib = sig(o, 'ib'); va = sig(o, 'vca'); vb = sig(o, 'vcb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[~, Ia, Pa, Sa, pfa] = acpower(v, ia, 0.02, 0.1); [~, Ib, Pb, Sb, pfb] = acpower(v, ib, 0.02, 0.1);
t60a = va.t(find(va.y < 60 & va.t > 0.105, 1)) - 0.105; t60b = vb.t(find(vb.y < 60 & vb.t > 0.105, 1)) - 0.105;
fprintf('470n/1M: I %.1f mA, P %.1f mW, S %.2f VA, PF %.4f, 60 V after %.3f s; 2.2u/220k: I %.1f mA, P %.1f mW, S %.2f VA, PF %.4f, 60 V after %.3f s\n', ...
    1e3*Ia, 1e3*Pa, Sa, pfa, t60a, 1e3*Ib, 1e3*Pb, Sb, pfb, t60b);
[f, ax] = newFig(2, [1.1 1.3]);
tt = linspace(0.02, 0.1, 16001)'; x = (tt - 0.06)*1e3;
plot(ax(1), x, 1e3*interp1(ia.t, ia.y, tt), 'Color', C('blue')); plot(ax(1), x, 1e3*interp1(ib.t, ib.y, tt), 'Color', C('red'));
plot(ax(1), x, interp1(v.t, v.y, tt)*0.75, ':', 'Color', C('dark'), 'LineWidth', 1.2);
xlim(ax(1), [0 40]); ylim(ax(1), [-300 380]); ylabel(ax(1), 'I (mA), V \times 0.75');
ttl(f, 'Q1.55  EMI-filter X capacitor + bleeder on 230 V: amps of reactive current, milliwatts of real power');
legend(ax(1), {sprintf('470 nF + 1 M\\Omega: %.0f mA rms, %.0f mW', 1e3*Ia, 1e3*Pa), sprintf('2.2 µF + 220 k\\Omega: %.0f mA rms, %.0f mW', 1e3*Ib, 1e3*Pb), 'mains voltage (scaled)'}, ...
    'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal', 'NumColumns', 2);
plot(ax(2), (va.t - 0.105), va.y, 'Color', C('blue')); plot(ax(2), (vb.t - 0.105), vb.y, 'Color', C('red'));
yline(ax(2), 60, '--', 'Color', C('gray')); xline(ax(2), 1, '--', 'Color', C('gray'));
text(ax(2), 1.02, 325, {'safety limit:', '< 60 V in 1 s'}, 'Color', C('gray'), 'FontSize', 8);
xlim(ax(2), [-0.05 1.2]); ylim(ax(2), [-20 360]); ylabel(ax(2), 'V_{X-cap} (V)'); xlabel(ax(2), 'time after unplugging at the mains peak (s)');
mark(ax(2), t60a, 60, sprintf('%.2f s (\\tau = 0.47 s)', t60a), 0.04, 0.22, C('blue'));
mark(ax(2), t60b, 60, sprintf('%.2f s (\\tau = 0.48 s)', t60b), 0.04, 0.42, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_55');
end

% =========================================================================
%  T1.12 helper: sinusoidal sweep of a model whose source is driven by 'u_vs'
%  Returns gain and phase (deg) of each logged output tag relative to 'vi'.
% =========================================================================
function [G, P] = ac_sweep(m, fq, tags, ncyc)
if nargin < 4, ncyc = 24; end
hws = get_param(m, 'ModelWorkspace');
G = zeros(numel(tags), numel(fq)); P = G;
for k = 1:numel(fq)
    f0 = fq(k); T = ncyc/f0;
    t = linspace(0, T, ncyc*200 + 1)';
    assignin(hws, 'u_vs', [t sin(2*pi*f0*t)]);
    set_param(m, 'StopTime', sprintf('%.12g', T), 'MaxStep', sprintf('%.12g', 1/f0/200));
    o = sim(m); vi = sig(o, 'vi');
    tt = linspace(T - 12/f0, min(T, vi.t(end)), 12*400 + 1)'; e = exp(-1j*2*pi*f0*tt);
    Vi = mean(interp1(vi.t, vi.y, tt).*e);
    for j = 1:numel(tags)
        s = sig(o, tags{j}); H = mean(interp1(s.t, s.y, tt).*e)/Vi;
        G(j, k) = abs(H); P(j, k) = angle(H)*180/pi;
    end
end
end

function bode_axes(ax)
set(ax, 'XScale', 'log');
end

% =========================================================================
%  Q1.56  RC lowpass 1 k + 159 nF (f3dB = 1 kHz): magnitude and phase vs frequency
% =========================================================================
function q56(cfg)
m = newModel('q1_56_rc_lowpass_bode');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 1 0], 'V');
add(m, 'R', lib('R'), 'R', '1000');
add(m, 'C', lib('C'), 'c', num2str(1/(2*pi*1000*1000)), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Vs:L1', 'R:L1'); w(m, 'R:R1', 'C:L1'); w(m, 'C:R1', 'GND:L1');
vMeas(m, 'vi', 'Vs:L1', 'GND:L1'); vMeas(m, 'vo', 'C:L1', 'GND:L1');
setSim(m, 1);
fq = [0.1 0.3 1 sqrt(3) 2 3 10 30 100]*1e3;
[G, P] = ac_sweep(m, fq, {'vo'});
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('f(Hz)  gain(dB)  phase(deg)\n'); fprintf('%8.0f %8.2f %7.1f\n', [fq; 20*log10(G); P]);
ff = logspace(1, 6, 500); H = 1./(1 + 1j*ff/1000);
[f, ax] = newFig(2, [1.5 1.0]); bode_axes(ax);
semilogx(ax(1), ff, 20*log10(abs(H)), 'Color', C('dark'));
semilogx(ax(1), [10 1000 1e6], [0 0 -60], '--', 'Color', C('gray'), 'LineWidth', 1);
semilogx(ax(1), fq, 20*log10(G), 'o', 'MarkerSize', 6, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
xlim(ax(1), [10 1e6]); ylim(ax(1), [-65 8]); ylabel(ax(1), 'V_{out}/V_{in} (dB)');
ttl(f, 'Q1.56  RC lowpass, 1 k\Omega + 159 nF: f_{3dB} = 1/(2\piRC) = 1 kHz, then -20 dB/decade (-6 dB/octave)');
legend(ax(1), {'exact |H| = 1/\surd(1 + (f/f_0)^2)', 'straight-line asymptotes', 'Simscape points'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(1), 1000, 20*log10(G(3)), sprintf('1 kHz: %.2f dB (= 1/\\surd2)', 20*log10(G(3))), -0.03, -0.14, C('red'));
mark(ax(1), fq(4), 20*log10(G(4)), sprintf('1.73 kHz = \\surd3 f_0: %.2f dB (half voltage)', 20*log10(G(4))), 0.04, 0.03, C('red'));
mark(ax(1), 1e4, 20*log10(G(7)), sprintf('10 kHz: %.1f dB; 100 kHz: %.1f dB  (-20 dB per decade)', 20*log10(G(7)), 20*log10(G(9))), -0.03, -0.25, C('red'));
semilogx(ax(2), ff, angle(H)*180/pi, 'Color', C('dark'));
semilogx(ax(2), fq, P, 'o', 'MarkerSize', 6, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
xlim(ax(2), [10 1e6]); ylim(ax(2), [-100 10]); ax(2).YTick = -90:15:0; ylabel(ax(2), 'phase (°)'); xlabel(ax(2), 'frequency (Hz)');
mark(ax(2), 1000, P(3), sprintf('%.0f° at f_0', P(3)), -0.04, -0.2, C('red'));
mark(ax(2), fq(4), P(4), sprintf('%.0f° at \\surd3 f_0', P(4)), 0.04, 0.22, C('red'));
mark(ax(2), 1e4, P(7), sprintf('%.0f° a decade above (within 6° of -90°)', P(7)), 0.04, 0.3, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_56');
end

% =========================================================================
%  Q1.57  AC-coupling capacitor on a 1 Gb/s link: baseline wander on a long run of 1s
% =========================================================================
function q57(cfg)
m = newModel('q1_57_ac_coupling_wander');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
ub = 1e-9; tr = 50e-12;
bits = [repmat([1 0], 1, 500), ones(1, 2000), repmat([1 0], 1, 750)];
nb = numel(bits); tb = (0:nb-1)*ub; lev = 0.8*(2*bits - 1); lp = [lev(1) lev(1:end-1)];
tv = reshape([tb; tb + tr], 1, []); vv = reshape([lp; lev], 1, []);
tv = [tv nb*ub]; vv = [vv lev(end)];
drive(m, 'vs', 'Vs:R1', [tv' vv'], 'V');
cs = {'100e-9', '1e-6'}; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Rs' s], lib('R'), 'R', '50'); add(m, ['Rt' s], lib('R'), 'R', '50');
    add(m, ['C' s], lib('C'), 'c', cs{k}, 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Vs:L1', ['Rs' s ':L1']); w(m, ['Rs' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], ['Rt' s ':L1']); w(m, ['Rt' s ':R1'], 'GND:L1');
    vMeas(m, ['v' s], ['Rt' s ':L1'], 'GND:L1');
end
setSim(m, nb*ub, 'MaxStep', '2e-11');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = va.t > 2.9e-6 & va.t < 3e-6; z2 = vb.t > 2.9e-6 & vb.t < 3e-6;
fprintf('end of 2000-bit run: 100nF %.3f V, 1uF %.3f V (start 0.400)\n', mean(va.y(z)), mean(vb.y(z2)));
[f, ax] = newFig(2, [1.3 1.1]);
us = 1e6;
plot(ax(1), vb.t*us, vb.y, 'Color', C('blue'), 'LineWidth', 0.6); plot(ax(1), va.t*us, va.y, 'Color', C('red'), 'LineWidth', 0.6);
yline(ax(1), 0, '--', 'Color', C('gray'));
xlim(ax(1), [0 4.5]); ylim(ax(1), [-0.75 0.75]); ylabel(ax(1), 'receiver (V)'); xlabel(ax(1), 'time (µs)');
ttl(f, 'Q1.57  1 Gb/s link, \pm0.4 V into 50 \Omega via 100 nF or 1 µF AC coupling: 1010..., 2000 ones, 1010...');
legend(ax(1), {'C_{AC} = 1 µF (\tau = 100 µs)', 'C_{AC} = 100 nF (\tau = 10 µs)'}, 'Location', 'southeast', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 2.95, mean(va.y(z)), sprintf('100 nF: drooped from 0.40 to %.2f V during 2 µs of ones', mean(va.y(z))), -0.02, 0.22, C('red'));
mark(ax(1), 2.95, mean(vb.y(z2)), sprintf('1 µF: %.3f V', mean(vb.y(z2))), 0.06, 0.12, C('blue'));
zz = va.t > 3.0e-6 & va.t < 3.03e-6;
plot(ax(2), (va.t(zz) - 3e-6)*1e9, va.y(zz), 'Color', C('red'));
zz2 = vb.t > 3.0e-6 & vb.t < 3.03e-6;
plot(ax(2), (vb.t(zz2) - 3e-6)*1e9, vb.y(zz2), 'Color', C('blue'));
yline(ax(2), 0, '--', 'Color', C('gray'));
xlim(ax(2), [0 30]); ylim(ax(2), [-0.95 0.7]); ylabel(ax(2), 'receiver (V)'); xlabel(ax(2), 'time after the run of ones (ns)');
mark(ax(2), 4.5, min(va.y(zz)), sprintf('100 nF: 1010 pattern now swings %.2f ... %.2f V, shifted off 0 V', min(va.y(zz)), max(va.y(zz))), 0.04, 0.22, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_57');
end

% =========================================================================
%  Q1.58  Two-stage RC bandpass (Exercise 1.24): 100 Hz highpass + 10 kHz lowpass, 100 ohm source
% =========================================================================
function q58(cfg)
m = newModel('q1_58_rc_bandpass');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 1 0], 'V'); vMeas(m, 'vi', 'Vs:L1', 'GND:L1');
% a: scaled (1k, then 10k), b: equal impedances (1k, 1k), c: scaled but loaded by 10 k
cfgs = {'a', 1000, 10e3, 0; 'b', 100, 1000, 0; 'c', 1000, 10e3, 10e3};
for k = 1:3
    [s, r1, r2, rl] = cfgs{k, :};
    c1 = 1/(2*pi*100*r1); c2 = 1/(2*pi*10e3*r2);
    add(m, ['Rg' s], lib('R'), 'R', '100');
    add(m, ['C1' s], lib('C'), 'c', num2str(c1), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['R1' s], lib('R'), 'R', num2str(r1)); add(m, ['R2' s], lib('R'), 'R', num2str(r2));
    add(m, ['C2' s], lib('C'), 'c', num2str(c2), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Vs:L1', ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['C1' s ':L1']); w(m, ['C1' s ':R1'], ['R1' s ':L1']); w(m, ['R1' s ':R1'], 'GND:L1');
    w(m, ['C1' s ':R1'], ['R2' s ':L1']); w(m, ['R2' s ':R1'], ['C2' s ':L1']); w(m, ['C2' s ':R1'], 'GND:L1');
    if rl > 0, add(m, ['RL' s], lib('R'), 'R', num2str(rl)); w(m, ['R2' s ':R1'], ['RL' s ':L1']); w(m, ['RL' s ':R1'], 'GND:L1'); end
    vMeas(m, ['vo' s], ['R2' s ':R1'], 'GND:L1');
end
setSim(m, 1);
fq = [10 30 100 300 1000 3000 10e3 30e3 100e3];
[G, P] = ac_sweep(m, fq, {'voa', 'vob', 'voc'});
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
GdB = 20*log10(G);
fprintf('f: '); fprintf('%8.0f', fq); fprintf('\n');
for j = 1:3, fprintf('%s: ', cfgs{j, 1}); fprintf('%8.2f', GdB(j, :)); fprintf('\n'); end
ff = logspace(0.5, 5.5, 400); wv = 2*pi*ff;
Hc = @(r1, r2, rl) arrayfun(@(w0) bp(w0, r1, r2, rl), wv);
[f, ax] = newFig(1, 1.8); set(ax, 'XScale', 'log');
cols = {C('blue'), C('orange'), C('red')}; lab = {'scaled: 1 k\Omega then 10 k\Omega (unloaded)', 'too low: 100 \Omega then 1 k\Omega', 'scaled, but loaded by 10 k\Omega'};
args = {{1000, 10e3, 0}, {100, 1000, 0}, {1000, 10e3, 10e3}};
for j = 1:3
    semilogx(ax, ff, 20*log10(abs(Hc(args{j}{:}))), 'Color', cols{j});
end
for j = 1:3
    semilogx(ax, fq, GdB(j, :), 'o', 'MarkerSize', 6, 'MarkerFaceColor', cols{j}, 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
end
xlim(ax, [3 3e5]); ylim(ax, [-32 4]); ylabel(ax, 'V_{out}/V_{in} (dB)'); xlabel(ax, 'frequency (Hz)  (dots: Simscape)');
ttl(f, 'Q1.58  RC bandpass: 100 Hz highpass then 10 kHz lowpass, driven from 100 \Omega');
legend(ax, lab, 'Location', 'northeast', 'Box', 'off');
mark(ax, 1000, GdB(1, 5), sprintf('scaled: %.1f dB mid-band, -3 dB near 100 Hz and 10 kHz', GdB(1, 5)), 0.03, 0.1, cols{1});
mark(ax, 300, GdB(2, 4), sprintf('R_1 = 100 \\Omega (= source): %.1f dB mid-band', GdB(2, 5)), 0.0, -0.65, cols{2});
mark(ax, 300, GdB(3, 4), sprintf('10 k\\Omega load: %.1f dB mid-band', GdB(3, 5)), 0.0, -0.45, cols{3});
footer(f, m); exportFig(f, cfg, 'q1_58');
end

function H = bp(w0, r1, r2, rl)
% 100 ohm source -> C1 -> node A (R1 to gnd) -> R2 -> node B (C2 [|| RL] to gnd)
c1 = 1/(2*pi*100*r1); c2 = 1/(2*pi*10e3*r2);
zb = 1/(1j*w0*c2); if rl > 0, zb = 1/(1/zb + 1/rl); end
za = 1/(1/r1 + 1/(r2 + zb));
H = za/(100 + 1/(1j*w0*c1) + za) * zb/(r2 + zb);
end

% =========================================================================
%  Q1.59  10x scope probe = generalized voltage divider: compensation
% =========================================================================
function q59(cfg)
m = newModel('q1_59_probe_compensation');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
T = 4e-3;
t =[0 1e-6 0.5e-3 0.5e-3 + 1e-6 1e-3 1e-3 + 1e-6 1.5e-3 1.5e-3 + 1e-6 2e-3 2e-3 + 1e-6 2.5e-3 2.5e-3 + 1e-6 3e-3 3e-3 + 1e-6 3.5e-3 3.5e-3 + 1e-6 4e-3];
v = [0 1 1 0 0 1 1 0 0 1 1 0 0 1 1 0 0];
drive(m, 'vs', 'Vs:R1', [t' v'], 'V');
cp = {'10e-12', '13.33e-12', '17e-12'}; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    add(m, ['Rg' s], lib('R'), 'R', '50');
    add(m, ['Rp' s], lib('R'), 'R', '9e6');
    add(m, ['Cp' s], lib('C'), 'c', cp{k}, 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['Ri' s], lib('R'), 'R', '1e6');
    add(m, ['Ci' s], lib('C'), 'c', '120e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Vs:L1', ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['Rp' s ':L1']); w(m, ['Rg' s ':R1'], ['Cp' s ':L1']);
    w(m, ['Rp' s ':R1'], ['Ri' s ':L1']); w(m, ['Cp' s ':R1'], ['Ri' s ':L1']); w(m, ['Ri' s ':R1'], 'GND:L1');
    w(m, ['Ri' s ':L1'], ['Ci' s ':L1']); w(m, ['Ci' s ':R1'], 'GND:L1');
    vMeas(m, ['v' s], ['Ri' s ':L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m); r = {sig(o, 'va'), sig(o, 'vb'), sig(o, 'vc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:3
    z = r{k}.t > 2e-3 + 2e-6 & r{k}.t < 2e-3 + 4e-6; e = r{k}.t > 2.45e-3 & r{k}.t < 2.5e-3;
    fprintf('case %d: just after edge %.4f, end of half period %.4f (x10: %.3f / %.3f V)\n', k, mean(r{k}.y(z)), mean(r{k}.y(e)), 10*mean(r{k}.y(z)), 10*mean(r{k}.y(e)));
end
[f, ax] = newFig(1, 1.6);
cols = {C('orange'), C('green'), C('red')};
for k = 1:3, plot(ax, (r{k}.t - 2e-3)*1e3, 10*r{k}.y, 'Color', cols{k}); end
xlim(ax, [-0.1 1.9]); ylim(ax, [-0.7 1.55]); ylabel(ax, 'scope reading (V, \times10 probe)'); xlabel(ax, 'time (ms), 1 kHz 0-1 V square wave');
ttl(f, 'Q1.59  10\times probe (9 M\Omega || C_p) on a 1 M\Omega || 120 pF scope input: compensated at C_p = 13.3 pF');
legend(ax, {'C_p = 10 pF: under-compensated', 'C_p = 13.3 pF: compensated', 'C_p = 17 pF: over-compensated'}, 'Location', 'south', 'Box', 'off', 'Orientation', 'horizontal');
k = 1; z = r{k}.t > 2e-3 & r{k}.t < 2e-3 + 4e-6; y0 = 10*max(r{k}.y(z));
mark(ax, 0.004, y0, sprintf('starts at %.2f V, creeps up (\\tau \\approx 0.12 ms)', y0), 0.03, -0.25, cols{1});
k = 3; z = r{k}.t > 2e-3 & r{k}.t < 2e-3 + 4e-6; y0 = 10*max(r{k}.y(z));
mark(ax, 0.004, y0, sprintf('overshoots to %.2f V, decays to 1.00 V', y0), 0.05, 0.03, cols{3});
mark(ax, 0.3, 1.0, 'flat 1.00 V: the divider ratio is 1/10 at every frequency', 0.05, -0.17, cols{2});
footer(f, m); exportFig(f, cfg, 'q1_59');
end

% =========================================================================
%  Q1.60  RC filter on an analog supply: 5 V buck with 30 mV p-p at 500 kHz -> 10 ohm + 22 uF
% =========================================================================
function q60(cfg)
m = newModel('q1_60_rc_supply_filter');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
T = 3e-3; fs = 500e3; n = round(T*fs);
tt = (0:2*n)'/(2*fs); vv = 5 + 0.015*(-1).^(0:2*n)';
drive(m, 'vs', 'Vs:R1', [tt vv], 'V');
esr = {'0.005', '0.5'}; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['R' s], lib('R'), 'R', '10');
    add(m, ['C' s], lib('C'), 'c', '22e-6', 'c_unit', 'F', 'r', esr{k}, 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '4.9');
    add(m, ['I' s], lib('CI'));
    w(m, 'Vs:L1', ['R' s ':L1']); w(m, ['R' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    w(m, ['I' s ':L1'], 'GND:L1'); w(m, ['I' s ':R2'], ['R' s ':R1']);
    drive(m, ['il' s], ['I' s ':R1'], [0 0.01; T 0.01], 'A');
    vMeas(m, ['v' s], ['C' s ':L1'], 'GND:L1');
end
vMeas(m, 'vi', 'Vs:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-8');
o = sim(m); vi = sig(o, 'vi'); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = @(s) s.t > 2.9e-3 & s.t < 3e-3;
ppa = max(va.y(z(va))) - min(va.y(z(va))); ppb = max(vb.y(z(vb))) - min(vb.y(z(vb)));
fprintf('Vout %.4f V (drop %.3f), ripple in 30 mV -> ceramic %.1f uV (%.1f dB), electrolytic %.2f mV (%.1f dB)\n', ...
    mean(va.y(z(va))), 5 - mean(va.y(z(va))), 1e6*ppa, 20*log10(ppa/0.03), 1e3*ppb, 20*log10(ppb/0.03));
[f, ax] = newFig(2, [1.3 1.3]);
t0 = 2.99e-3; us = 1e6;
zz = @(s) s.t > t0 & s.t < t0 + 8e-6;
plot(ax(1), (vi.t(zz(vi)) - t0)*us, 1e3*(vi.y(zz(vi)) - 5), 'Color', C('dark'));
plot(ax(1), (vb.t(zz(vb)) - t0)*us, 1e3*(vb.y(zz(vb)) - mean(vb.y(z(vb)))), 'Color', C('orange'));
xlim(ax(1), [0 8]); ylim(ax(1), [-22 26]); ylabel(ax(1), 'AC ripple (mV)');
ttl(f, 'Q1.60  10 \Omega + 22 µF filter on a 5 V buck rail (30 mV p-p at 500 kHz) feeding a 10 mA analog load');
legend(ax(1), {'buck output: 30 mV p-p', sprintf('after filter, electrolytic (ESR 0.5 \\Omega): %.2f mV p-p', 1e3*ppb)}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
plot(ax(2), (va.t(zz(va)) - t0)*us, 1e6*(va.y(zz(va)) - mean(va.y(z(va)))), 'Color', C('blue'));
xlim(ax(2), [0 8]); ylim(ax(2), [-40 50]); ylabel(ax(2), 'AC ripple (µV)'); xlabel(ax(2), 'time (µs), steady state');
legend(ax(2), {sprintf('after filter, ceramic (ESR 5 m\\Omega): %.0f µV p-p = %.0f dB', 1e6*ppa, 20*log10(ppa/0.03))}, 'Location', 'north', 'Box', 'off');
text(ax(2), 0.2, -30, sprintf('DC: 5.000 V \\rightarrow %.3f V (10 mA \\times 10 \\Omega = 0.1 V drop);  f_{3dB} = 1/(2\\pi \\cdot 10 \\cdot 22µ) = 723 Hz', mean(va.y(z(va)))), ...
    'Color', C('dark'), 'FontSize', 8, 'BackgroundColor', 'w', 'EdgeColor', C('gray'), 'Margin', 2);
footer(f, m); exportFig(f, cfg, 'q1_60');
end

% =========================================================================
%  Q1.61  Parallel LC tank (10 uH, 2.53 nF, f0 = 1 MHz) fed through R: Q = R/X0, ringing
% =========================================================================
function q61(cfg)
m = newModel('q1_61_lc_tank');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 1 0], 'V'); vMeas(m, 'vi', 'Vs:L1', 'GND:L1');
L = 10e-6; Cv = 1/((2*pi*1e6)^2*L); X0 = 2*pi*1e6*L;
rs = [5 20]*X0; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['R' s], lib('R'), 'R', num2str(rs(k)));
    add(m, ['L' s], lib('L'), 'l', num2str(L), 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
    add(m, ['C' s], lib('C'), 'c', num2str(Cv), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Vs:L1', ['R' s ':L1']); w(m, ['R' s ':R1'], ['L' s ':L1']); w(m, ['L' s ':R1'], 'GND:L1');
    w(m, ['R' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    vMeas(m, ['vo' s], ['C' s ':L1'], 'GND:L1');
end
setSim(m, 1);
fq = [0.5 0.7 0.85 0.9 0.95 0.975 1 1.025 1.05 1.1 1.2 1.5 2]*1e6;
[G, P] = ac_sweep(m, fq, {'voa', 'vob'}, 160);
% step response (ringing)
hws = get_param(m, 'ModelWorkspace');
assignin(hws, 'u_vs', [0 0; 0.5e-6 0; 0.5e-6 + 1e-9 1; 30e-6 1]);
set_param(m, 'StopTime', '30e-6', 'MaxStep', '5e-9');
o = sim(m); sa = sig(o, 'voa'); sb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('X0 %.1f ohm, C %.4g F; f: ', X0, Cv); fprintf('%6.3f', fq/1e6); fprintf('\n');
fprintf('Q5 : '); fprintf('%6.3f', G(1, :)); fprintf('\nQ20: '); fprintf('%6.3f', G(2, :)); fprintf('\n');
bw = @(q) 1e6/q;
fprintf('expected -3 dB bandwidth: Q5 %.0f kHz, Q20 %.0f kHz\n', bw(5)/1e3, bw(20)/1e3);
% ringing decay: peaks of Q20 response
for cyc = [1 3 6.37 10]
    zc = sb.t > 0.5e-6 + (cyc - 0.5)*1e-6 & sb.t < 0.5e-6 + (cyc + 0.5)*1e-6;
    fprintf('Q20 envelope around cycle %.1f: %.3f\n', cyc, max(abs(sb.y(zc))));
end
ff = linspace(0.4e6, 2.1e6, 800); wv = 2*pi*ff;
Ht = @(R) abs(1./(1 + R*(1./(1j*wv*L) + 1j*wv*Cv)));
[f, ax] = newFig(2, [1.4 1.2]);
plot(ax(1), ff/1e6, Ht(rs(1)), 'Color', C('orange')); plot(ax(1), ff/1e6, Ht(rs(2)), 'Color', C('blue'));
plot(ax(1), fq/1e6, G(1, :), 'o', 'MarkerSize', 5, 'MarkerFaceColor', C('orange'), 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
plot(ax(1), fq/1e6, G(2, :), 'o', 'MarkerSize', 5, 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
yline(ax(1), 1/sqrt(2), ':', 'Color', C('gray'));
xlim(ax(1), [0.4 2.1]); ylim(ax(1), [0 1.15]); ylabel(ax(1), 'V_{out}/V_{in}'); xlabel(ax(1), 'frequency (MHz)  (dots: Simscape)');
ttl(f, 'Q1.61  Parallel LC tank, 10 µH || 2.53 nF (f_0 = 1 MHz, X_0 = 62.8 \Omega) fed through R: Q = R/X_0');
legend(ax(1), {sprintf('R = %.0f \\Omega: Q = 5, BW = 200 kHz', rs(1)), sprintf('R = %.0f \\Omega: Q = 20, BW = 50 kHz', rs(2))}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 1, G(2, 7), sprintf('at f_0 the tank is an open circuit: V_{out} = V_{in} (%.3f)', G(2, 7)), -0.03, 0.0, C('blue'));
plot(ax(2), (sa.t - 0.5e-6)*1e6, sa.y, 'Color', C('orange')); plot(ax(2), (sb.t - 0.5e-6)*1e6, sb.y, 'Color', C('blue'));
tdec = 20/pi;
plot(ax(2), [0 25], [0 0], '-', 'Color', C('gray'), 'LineWidth', 0.6, 'HandleVisibility', 'off');
plot(ax(2), linspace(0, 25, 200), exp(-linspace(0, 25, 200)/tdec)/20, '--', 'Color', [C('blue') 0.6], 'LineWidth', 1);
xlim(ax(2), [-0.5 25]); ylim(ax(2), [-0.24 0.3]); ylabel(ax(2), 'V_{out} (V)'); xlabel(ax(2), 'time after a 1 V input step (µs) = cycles at 1 MHz');
legend(ax(2), {'Q = 5 (first swing 1/Q = 0.2 V)', 'Q = 20 (first swing 0.05 V)', 'envelope (1/Q)e^{-\pi t f_0/Q}'}, 'Location', 'northeast', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(2), tdec, exp(-1)/20, sprintf('Q = 20: falls to 1/e in Q/\\pi = %.1f cycles', tdec), 0.03, 0.25, C('blue'));
footer(f, m); exportFig(f, cfg, 'q1_61');
end

% =========================================================================
%  Q1.62  Series LC trap (100 uH + 253 pF, 1 MHz) across a 50 ohm line: notch depth set by ESR
% =========================================================================
function q62(cfg)
m = newModel('q1_62_lc_trap');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 1 0], 'V'); vMeas(m, 'vi', 'Vs:L1', 'GND:L1');
L = 100e-6; Cv = 1/((2*pi*1e6)^2*L); esr = [1 0.1]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Rs' s], lib('R'), 'R', '50');
    add(m, ['L' s], lib('L'), 'l', num2str(L), 'l_unit', 'H', 'r', num2str(esr(k)), 'r_unit', 'Ohm', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
    add(m, ['C' s], lib('C'), 'c', num2str(Cv), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Vs:L1', ['Rs' s ':L1']); w(m, ['Rs' s ':R1'], ['L' s ':L1']); w(m, ['L' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    vMeas(m, ['vo' s], ['Rs' s ':R1'], 'GND:L1');
end
setSim(m, 1);
fq = [0.5 0.8 0.9 0.95 0.97 0.99 1 1.01 1.03 1.05 1.1 1.2 1.5 2]*1e6;
[G, ~] = ac_sweep(m, fq, {'voa', 'vob'}, 200);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
GdB = 20*log10(G);
fprintf('f: '); fprintf('%7.2f', fq/1e6); fprintf('\nESR1  : '); fprintf('%7.1f', GdB(1, :)); fprintf('\nESR0.1: '); fprintf('%7.1f', GdB(2, :)); fprintf('\n');
ff = linspace(0.45e6, 2.05e6, 2000); wv = 2*pi*ff;
Hn = @(r) 20*log10(abs((r + 1j*wv*L + 1./(1j*wv*Cv))./(50 + r + 1j*wv*L + 1./(1j*wv*Cv))));
[f, ax] = newFig(1, 1.6);
plot(ax, ff/1e6, Hn(1), 'Color', C('orange')); plot(ax, ff/1e6, Hn(0.1), 'Color', C('blue'));
plot(ax, fq/1e6, GdB(1, :), 'o', 'MarkerSize', 5, 'MarkerFaceColor', C('orange'), 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
plot(ax, fq/1e6, GdB(2, :), 'o', 'MarkerSize', 5, 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
yline(ax, -3, ':', 'Color', C('gray'));
xlim(ax, [0.45 2.05]); ylim(ax, [-62 6]); ylabel(ax, 'V_{out}/V_{in} (dB)'); xlabel(ax, 'frequency (MHz)  (dots: Simscape)');
ttl(f, 'Q1.62  Series LC trap, 100 µH + 253 pF across a 50 \Omega line: 1 MHz notch, depth set by ESR');
legend(ax, {'inductor ESR 1 \Omega', 'inductor ESR 0.1 \Omega'}, 'Location', 'southeast', 'Box', 'off');
mark(ax, 1, GdB(1, 7), sprintf('ESR 1 \\Omega: %.1f dB = 20 log(1/51)', GdB(1, 7)), 0.04, 0.1, C('orange'));
mark(ax, 1, GdB(2, 7), sprintf('ESR 0.1 \\Omega: %.1f dB', GdB(2, 7)), 0.04, 0.03, C('blue'));
mark(ax, 0.95, GdB(1, 4), sprintf('-3 dB width \\approx R_s/(2\\piL) = 80 kHz; at 0.95 MHz only %.1f dB', GdB(1, 4)), -0.03, -0.25, C('dark'));
footer(f, m); exportFig(f, cfg, 'q1_62');
end

% =========================================================================
%  Q1.63  1 MHz lowpass: single RC (1 k + 160 pF) vs 3rd-order LC Butterworth (50 ohm terminated)
% =========================================================================
function q63(cfg)
m = newModel('q1_63_lc_vs_rc_lowpass');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 1 0], 'V'); vMeas(m, 'vi', 'Vs:L1', 'GND:L1');
add(m, 'Ra', lib('R'), 'R', '1000');
add(m, 'Ca', lib('C'), 'c', '160e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Vs:L1', 'Ra:L1'); w(m, 'Ra:R1', 'Ca:L1'); w(m, 'Ca:R1', 'GND:L1');
vMeas(m, 'voa', 'Ca:L1', 'GND:L1');
c1 = 1/(2*pi*1e6*50); l2 = 2*50/(2*pi*1e6);
add(m, 'Rs', lib('R'), 'R', '50'); add(m, 'RL', lib('R'), 'R', '50');
add(m, 'C1', lib('C'), 'c', num2str(c1), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'L2', lib('L'), 'l', num2str(l2), 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
add(m, 'C3', lib('C'), 'c', num2str(c1), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Vs:L1', 'Rs:L1'); w(m, 'Rs:R1', 'C1:L1'); w(m, 'C1:R1', 'GND:L1'); w(m, 'Rs:R1', 'L2:L1');
w(m, 'L2:R1', 'C3:L1'); w(m, 'C3:R1', 'GND:L1'); w(m, 'L2:R1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vMeas(m, 'vob', 'RL:L1', 'GND:L1');
setSim(m, 1);
fq = [0.1 0.3 0.5 0.7 1 1.5 2 3 5 10]*1e6;
[G, ~] = ac_sweep(m, fq, {'voa', 'vob'}, 40);
G(2, :) = 2*G(2, :);
hws = get_param(m, 'ModelWorkspace');
assignin(hws, 'u_vs', [0 0; 0.2e-6 0; 0.2e-6 + 1e-9 1; 3e-6 1]);
set_param(m, 'StopTime', '3e-6', 'MaxStep', '2e-9');
o = sim(m); sa = sig(o, 'voa'); sb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
GdB = 20*log10(G);
fprintf('C1=C3 %.3g F, L2 %.3g H\nf: ', c1, l2); fprintf('%7.1f', fq/1e6); fprintf('\nRC: '); fprintf('%7.1f', GdB(1, :)); fprintf('\nLC: '); fprintf('%7.1f', GdB(2, :)); fprintf('\n');
fprintf('step: LC overshoot %.1f %%, RC 10-90 %.0f ns\n', 100*(2*max(sb.y) - 1), 1e9*2.2*1000*160e-12);
ff = logspace(4.7, 7.3, 400); fr = ff/1e6;
[f, ax] = newFig(2, [1.5 1.0]); set(ax(1), 'XScale', 'log');
semilogx(ax(1), ff/1e6, 20*log10(1./sqrt(1 + fr.^2)), 'Color', C('orange'));
semilogx(ax(1), ff/1e6, 20*log10(1./sqrt(1 + fr.^6)), 'Color', C('blue'));
semilogx(ax(1), fq/1e6, GdB(1, :), 'o', 'MarkerSize', 5, 'MarkerFaceColor', C('orange'), 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
semilogx(ax(1), fq/1e6, GdB(2, :), 'o', 'MarkerSize', 5, 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
xlim(ax(1), [0.05 20]); ylim(ax(1), [-75 5]); ylabel(ax(1), 'gain (dB, passband = 0)'); xlabel(ax(1), 'frequency (MHz)  (dots: Simscape)');
ttl(f, 'Q1.63  1 MHz lowpass: RC (1 k\Omega + 160 pF) vs 3rd-order LC Butterworth (50 \Omega terminated)');
legend(ax(1), {'RC: -20 dB/decade', 'LC: -60 dB/decade'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(1), 0.5, GdB(1, 3), sprintf('0.5 MHz: RC already %.1f dB, LC %.2f dB', GdB(1, 3), GdB(2, 3)), -0.02, -0.2, C('dark'));
mark(ax(1), 3, GdB(2, 8), sprintf('3 MHz: LC %.0f dB vs RC %.0f dB', GdB(2, 8), GdB(1, 8)), 0.04, 0.05, C('blue'));
mark(ax(1), 10, GdB(2, 10), sprintf('10 MHz: LC %.0f dB vs RC %.0f dB', GdB(2, 10), GdB(1, 10)), -0.04, 0.12, C('blue'));
plot(ax(2), (sa.t - 0.2e-6)*1e6, sa.y, 'Color', C('orange')); plot(ax(2), (sb.t - 0.2e-6)*1e6, 2*sb.y, 'Color', C('blue'));
xlim(ax(2), [-0.2 2.8]); ylim(ax(2), [-0.1 1.25]); ylabel(ax(2), 'step response'); xlabel(ax(2), 'time (µs)');
[ob, kb] = max(2*sb.y); mark(ax(2), (sb.t(kb) - 0.2e-6)*1e6, ob, sprintf('LC: %.0f %% overshoot, rings (sharp cutoff costs time-domain behaviour)', 100*(ob - 1)), 0.03, 0.06, C('blue'));
footer(f, m); exportFig(f, cfg, 'q1_63');
end

% =========================================================================
%  Q1.64  Hold-up capacitor: 24 V bus, 12 W constant-power DC-DC (UVLO 18 V), PSU drops out
% =========================================================================
function q64(cfg)
m = newModel('q1_64_holdup_capacitor');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
T = 0.03;
drive(m, 'vs', 'Vs:R1', [0 24; 0.005 24; 0.0051 0; T 0], 'V');
cs = [470e-6 1000e-6]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['D' s], lib('D'), 'Vf', '0.7', 'Ron', '0.02', 'Goff', '1e-9');
    add(m, ['C' s], lib('C'), 'c', num2str(cs(k)), 'c_unit', 'F', 'r', '0.05', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '23.3');
    add(m, ['I' s], lib('CI'));
    w(m, 'Vs:L1', ['D' s ':L1']); w(m, ['D' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    w(m, ['I' s ':L1'], 'GND:L1'); w(m, ['I' s ':R2'], ['D' s ':R1']);
    % constant-power load: I = P / max(V, 5 V)
    add(m, ['VSn' s], lib('VS')); w(m, ['VSn' s ':L1'], ['D' s ':R1']); w(m, ['VSn' s ':R2'], 'GND:L1');
    add(m, ['Sat' s], 'fl_lib/Physical Signals/Nonlinear Operators/PS Saturation', 'upper_limit', '100', 'upper_limit_unit', 'V', 'lower_limit', '5', 'lower_limit_unit', 'V');
    add(m, ['Pw' s], 'fl_lib/Physical Signals/Sources/PS Constant', 'constant', '12', 'constant_unit', 'W');
    add(m, ['Dv' s], 'fl_lib/Physical Signals/Functions/PS Divide');
    w(m, ['VSn' s ':R1'], ['Sat' s ':L1']); w(m, ['Pw' s ':R1'], ['Dv' s ':L1']); w(m, ['Sat' s ':R1'], ['Dv' s ':L2']);
    w(m, ['Dv' s ':R1'], ['I' s ':R1']);
    ps2sl(m, ['v' s], ['VSn' s ':R1'], 'V');
end
setSim(m, T, 'MaxStep', '2e-5');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ta = va.t(find(va.y < 18 & va.t > 0.005, 1)) - 0.0051; tb = vb.t(find(vb.y < 18 & vb.t > 0.005, 1)) - 0.0051;
th = @(c) c*(23.3^2 - 18^2)/(2*12);
fprintf('hold-up to 18 V: 470uF %.2f ms (calc %.2f), 1000uF %.2f ms (calc %.2f); resistive-load estimate 470uF %.2f ms\n', ...
    1e3*ta, 1e3*th(470e-6), 1e3*tb, 1e3*th(1000e-6), 1e3*(-(23.3^2/12)*470e-6*log(18/23.3)));
[f, ax] = newFig(1, 1.6);
ms = 1e3;
plot(ax, (va.t - 0.0051)*ms, va.y, 'Color', C('red')); plot(ax, (vb.t - 0.0051)*ms, vb.y, 'Color', C('blue'));
yline(ax, 18, '--', 'Color', C('gray')); text(ax, 16, 18.8, 'DC-DC undervoltage lockout 18 V', 'Color', C('gray'), 'FontSize', 8);
xline(ax, 10, ':', 'Color', C('dark')); text(ax, 11.5, 4, {'target: ride through', '10 ms (half a mains', 'cycle dropout)'}, 'Color', C('dark'), 'FontSize', 8);
xlim(ax, [-4 22]); ylim(ax, [0 27]); ylabel(ax, 'bus voltage (V)'); xlabel(ax, 'time after the 24 V supply drops out (ms)');
ttl(f, 'Q1.64  Storage capacitor after an OR-ing diode: 12 W constant-power load, 24 V supply lost at t = 0');
legend(ax, {'470 µF', '1000 µF'}, 'Location', 'southwest', 'Box', 'off');
mark(ax, 1e3*ta, 18, sprintf('470 µF: %.1f ms', 1e3*ta), -0.03, -0.2, C('red'));
mark(ax, 1e3*tb, 18, sprintf('1000 µF: %.1f ms', 1e3*tb), 0.03, -0.3, C('blue'));
mark(ax, 2, interp1(va.t, va.y, 0.0071), 'constant power: current rises as V falls, so the curve bends down', 0.04, 0.2, C('red'));
footer(f, m); exportFig(f, cfg, 'q1_64');
end

% =========================================================================
%  Q1.65  Probing a 1 MHz tank: 10x probe vs 1x probe + cable detune it (generalized Thevenin load)
% =========================================================================
function q65(cfg)
m = newModel('q1_65_probe_detunes_tank');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 1 0], 'V'); vMeas(m, 'vi', 'Vs:L1', 'GND:L1');
L = 25.33e-6; Ct = 1e-9;
loads = {[], [10e6 12e-12], [1e6 110e-12]}; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    add(m, ['R' s], lib('R'), 'R', '20000');
    add(m, ['L' s], lib('L'), 'l', num2str(L), 'l_unit', 'H', 'r', '0.05', 'r_unit', 'Ohm', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
    add(m, ['C' s], lib('C'), 'c', num2str(Ct), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Vs:L1', ['R' s ':L1']); w(m, ['R' s ':R1'], ['L' s ':L1']); w(m, ['L' s ':R1'], 'GND:L1');
    w(m, ['R' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    if ~isempty(loads{k})
        add(m, ['Rp' s], lib('R'), 'R', num2str(loads{k}(1)));
        add(m, ['Cp' s], lib('C'), 'c', num2str(loads{k}(2)), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
        w(m, ['R' s ':R1'], ['Rp' s ':L1']); w(m, ['Rp' s ':R1'], 'GND:L1'); w(m, ['R' s ':R1'], ['Cp' s ':L1']); w(m, ['Cp' s ':R1'], 'GND:L1');
    end
    vMeas(m, ['vo' s], ['C' s ':L1'], 'GND:L1');
end
setSim(m, 1);
fq = [0.92 0.935 0.945 0.95 0.955 0.965 0.98 0.99 0.994 0.998 1.0 1.004 1.01 1.025 1.05]*1e6;
[G, ~] = ac_sweep(m, fq, {'voa', 'vob', 'voc'}, 400);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
f0 = @(cx) 1/(2*pi*sqrt(L*(Ct + cx)));
fprintf('f0: none %.4f, 10x %.4f, 1x %.4f MHz\n', f0(0)/1e6, f0(12e-12)/1e6, f0(110e-12)/1e6);
fprintf('f: '); fprintf('%7.3f', fq/1e6); fprintf('\n');
for j = 1:3, fprintf('%s: ', nm{j}); fprintf('%7.3f', G(j, :)); fprintf('\n'); end
ff = linspace(0.91e6, 1.06e6, 1500); wv = 2*pi*ff;
Hk = @(rp, cp) abs(1./(1 + 20000*(1./(0.05 + 1j*wv*L) + 1j*wv*(Ct + cp) + (rp > 0)./max(rp, 1))));
[f, ax] = newFig(1, 1.6);
cols = {C('dark'), C('blue'), C('red')};
plot(ax, ff/1e6, Hk(0, 0), 'Color', cols{1}); plot(ax, ff/1e6, Hk(10e6, 12e-12), 'Color', cols{2}); plot(ax, ff/1e6, Hk(1e6, 110e-12), 'Color', cols{3});
for j = 1:3, plot(ax, fq/1e6, G(j, :), 'o', 'MarkerSize', 5, 'MarkerFaceColor', cols{j}, 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off'); end
xline(ax, 1, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax, [0.91 1.06]); ylim(ax, [0 1.5]); ylabel(ax, 'V_{tank}/V_{in}'); xlabel(ax, 'frequency (MHz)  (dots: Simscape)');
ttl(f, 'Q1.65  A 1 MHz tank (25.3 µH || 1 nF, Q \approx 126) fed from 20 k\Omega, measured with different probes');
legend(ax, {'no probe: f_0 = 1.000 MHz', sprintf('10\\times probe (10 M\\Omega || 12 pF): %.3f MHz', f0(12e-12)/1e6), sprintf('1\\times probe + cable (1 M\\Omega || 110 pF): %.3f MHz', f0(110e-12)/1e6)}, ...
    'Location', 'northwest', 'Box', 'off');
k1 = find(fq == 1e6);
mark(ax, 1, G(3, k1), sprintf('at the real 1 MHz the 1\\times probe reads %.2f instead of %.2f', G(3, k1), G(1, k1)), 0.03, 0.65, cols{3});
footer(f, m); exportFig(f, cfg, 'q1_65');
end

% =========================================================================
%  Q1.66  Pushbutton contact bounce: raw pull-up node vs RC filter + Schmitt trigger
% =========================================================================
function q66(cfg)
m = newModel('q1_66_switch_debounce');
add(m, 'V33', lib('V'), 'v0', '3.3'); w(m, 'V33:R1', 'GND:L1');
add(m, 'Rpu', lib('R'), 'R', '10e3'); add(m, 'Rf', lib('R'), 'R', '10e3');
add(m, 'Cf', lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3');
add(m, 'SW', lib('SW'), 'R_closed', '0.1', 'G_open', '1e-9');
w(m, 'V33:L1', 'Rpu:L1'); w(m, 'Rpu:R1', 'SW:L1'); w(m, 'SW:R2', 'GND:L1');
w(m, 'Rpu:R1', 'Rf:L1'); w(m, 'Rf:R1', 'Cf:L1'); w(m, 'Cf:R1', 'GND:L1');
% press at 5 ms with bounce, release at 30 ms with bounce (1 = closed)
ev = [0 0; 5.00 1; 5.06 0; 5.25 1; 5.33 0; 5.70 1; 6.05 0; 6.20 1; ...
      30.0 0; 30.08 1; 30.20 0; 30.45 1; 30.55 0; 50 0];
tt = 0; uu = 0; e = 1e-6;
for k = 1:size(ev, 1)
    t0 = ev(k, 1)*1e-3;
    if k > 1, tt(end + 1) = t0; uu(end + 1) = uu(end); end %#ok<AGROW>
    tt(end + 1) = t0 + e; uu(end + 1) = ev(k, 2); %#ok<AGROW>
end
drive(m, 'sw', 'SW:R1', [tt' uu'], '1');
vMeas(m, 'raw', 'Rpu:R1', 'GND:L1'); vMeas(m, 'flt', 'Cf:L1', 'GND:L1');
setSim(m, 0.05, 'MaxStep', '5e-6');
o = sim(m); raw = sig(o, 'raw'); flt = sig(o, 'flt');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
% logic interpretation
t = linspace(0, 0.05, 200001)'; r = interp1(raw.t, raw.y, t); fv = interp1(flt.t, flt.y, t);
dr = r > 1.65; nraw = sum(abs(diff(dr)));
VTp = 2.0; VTm = 1.0; q = true(size(t));
for k = 2:numel(t)
    if q(k - 1) && fv(k) < VTm, q(k) = false; elseif ~q(k - 1) && fv(k) > VTp, q(k) = true; else, q(k) = q(k - 1); end
end
nflt = sum(abs(diff(q)));
tf1 = t(find(~q, 1)); tr1 = t(find(~q, 1, 'last'));
fprintf('raw logic edges %d, Schmitt output edges %d; output falls at %.2f ms, rises at %.2f ms; min filtered %.2f V\n', ...
    nraw, nflt, 1e3*tf1, 1e3*tr1, min(fv));
[f, ax] = newFig(2, [1.3 1.3]);
ms = 1e3;
plot(ax(1), t*ms, r, 'Color', C('red'));
xlim(ax(1), [4.5 7]); ylim(ax(1), [-0.4 4.2]); ylabel(ax(1), 'raw switch node (V)'); xlabel(ax(1), 'time (ms), zoom on the press');
ttl(f, 'Q1.66  Pushbutton (10 k\Omega pull-up): contact bounce vs RC (10 k\Omega, 100 nF) + Schmitt debounce');
mark(ax(1), 5.3, 0, sprintf('bounce: %d logic edges for one press-and-release', nraw), 0.04, 0.82, C('red'));
plot(ax(2), t*ms, fv, 'Color', C('blue')); plot(ax(2), t*ms, 3.3*q, 'Color', C('green'));
yline(ax(2), VTp, '--', 'Color', C('gray')); yline(ax(2), VTm, '--', 'Color', C('gray'));
text(ax(2), 45.5, VTp + 0.18, 'V_{T+} 2.0 V', 'Color', C('gray'), 'FontSize', 8); text(ax(2), 45.5, VTm - 0.18, 'V_{T-} 1.0 V', 'Color', C('gray'), 'FontSize', 8);
xlim(ax(2), [0 50]); ylim(ax(2), [-0.4 4.2]); ylabel(ax(2), 'V'); xlabel(ax(2), 'time (ms)');
legend(ax(2), {'RC-filtered node', 'Schmitt-trigger output'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(2), 1e3*tf1, VTm, sprintf('one clean falling edge at %.2f ms', 1e3*tf1), 0.03, -0.18, C('green'));
mark(ax(2), 1e3*tr1, VTp, sprintf('one clean rising edge at %.2f ms', 1e3*tr1), 0.03, -0.42, C('green'));
footer(f, m); exportFig(f, cfg, 'q1_66');
end

% =========================================================================
%  Q1.67  LED from a 3.3 V GPIO through 82 ohm: red (Vf 1.8 V) vs blue (Vf 2.9 V), supply sweep 3.0-3.6 V
% =========================================================================
function q67(cfg)
m = newModel('q1_67_led_resistor');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 3.0; 1 3.6], 'V');
leds = {'red', 1.8, 10; 'blue', 2.9, 15; 'bluehi', 3.1, 15}; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    add(m, ['Rg' s], lib('R'), 'R', '20'); add(m, ['R' s], lib('R'), 'R', '82');
    add(m, ['D' s], lib('D'), 'Vf', num2str(leds{k, 2}), 'Ron', num2str(leds{k, 3}), 'Goff', '1e-9');
    iMeas(m, ['i' s], 'Vs:L1', ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['R' s ':L1']); w(m, ['R' s ':R1'], ['D' s ':L1']); w(m, ['D' s ':R1'], 'GND:L1');
end
vMeas(m, 'v', 'Vs:L1', 'GND:L1');
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'v'); ia = sig(o, 'ia'); ib = sig(o, 'ib'); ic = sig(o, 'ic');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
at = @(s, vv) 1e3*interp1(v.y, s.y, vv);
fprintf('at 3.3 V: red %.2f mA, blue(2.9) %.2f mA, blue(3.1) %.2f mA; at 3.0 V: red %.2f, blue %.2f, bluehi %.2f; at 3.6 V: red %.2f, blue %.2f, bluehi %.2f\n', ...
    at(ia, 3.3), at(ib, 3.3), at(ic, 3.3), at(ia, 3.0), at(ib, 3.0), at(ic, 3.0), at(ia, 3.6), at(ib, 3.6), at(ic, 3.6));
fprintf('blue with 10 ohm resistor at 3.3V: %.2f mA (calc)\n', 1e3*(3.3 - 2.9)/(20 + 10 + 15));
[f, ax] = newFig(1, 1.6);
plot(ax, v.y, 1e3*ia.y, 'Color', C('red')); plot(ax, v.y, 1e3*ib.y, 'Color', C('blue')); plot(ax, v.y, 1e3*ic.y, '--', 'Color', C('blue'));
xline(ax, 3.3, ':', 'Color', C('gray'));
xlim(ax, [3.0 3.6]); ylim(ax, [-1 20]); ylabel(ax, 'LED current (mA)'); xlabel(ax, 'GPIO supply voltage (V)');
ttl(f, 'Q1.67  LED on a 3.3 V GPIO (20 \Omega output) through 82 \Omega: red vs blue');
legend(ax, {'red LED, V_f 1.8 V', 'blue LED, V_f 2.9 V (typical)', 'blue LED, V_f 3.1 V (high end of spread)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, 3.3, at(ia, 3.3), sprintf('red: %.1f mA, changes only \\pm%.0f %% over 3.0-3.6 V', at(ia, 3.3), 100*(at(ia, 3.6) - at(ia, 3.0))/2/at(ia, 3.3)), 0.03, 0.1, C('red'));
mark(ax, 3.3, at(ib, 3.3), sprintf('blue: only %.1f mA and \\times%.0f over the supply range', at(ib, 3.3), at(ib, 3.6)/max(at(ib, 3.0), 1e-3)), 0.03, 0.2, C('blue'));
mark(ax, 3.3, at(ic, 3.3), sprintf('high-V_f blue: %.1f mA (barely lit)', at(ic, 3.3)), 0.03, -0.06, C('blue'));
footer(f, m); exportFig(f, cfg, 'q1_67');
end

% =========================================================================
%  Q1.68  Ground bounce through connector ground pins: 8 lines switch, 1 quiet line watched
% =========================================================================
function q68(cfg)
m = newModel('q1_68_connector_ground_bounce');
lg = [10e-9 2.5e-9]; nm = {'a', 'b'};
T = 20e-9; tr = 1e-9; t0 = 2e-9;
for k = 1:2
    s = nm{k};
    add(m, ['Lg' s], lib('L'), 'l', num2str(lg(k)), 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
    w(m, ['Lg' s ':R1'], 'GND:L1');
    dg = ['Lg' s ':L1'];
    for j = 1:8
        b = sprintf('%s%d', s, j);
        add(m, ['V' b], lib('CV')); add(m, ['R' b], lib('R'), 'R', '33');
        add(m, ['C' b], lib('C'), 'c', '10e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
        w(m, ['V' b ':R2'], dg); w(m, ['V' b ':L1'], ['R' b ':L1']); w(m, ['R' b ':R1'], ['C' b ':L1']); w(m, ['C' b ':R1'], 'GND:L1');
        if k == 1 && j == 1
            drive(m, 'vs', ['V' b ':R1'], [0 0; t0 0; t0 + tr 3.3; T 3.3], 'V');
        else
            w(m, 'S2PS_vs:R1', ['V' b ':R1']);
        end
    end
    add(m, ['Rq' s], lib('R'), 'R', '33');
    add(m, ['Cq' s], lib('C'), 'c', '10e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, dg, ['Rq' s ':L1']); w(m, ['Rq' s ':R1'], ['Cq' s ':L1']); w(m, ['Cq' s ':R1'], 'GND:L1');
    vMeas(m, ['q' s], ['Cq' s ':L1'], 'GND:L1'); vMeas(m, ['g' s], dg, 'GND:L1');
    vMeas(m, ['a' s], ['C' s '1:L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '1e-11');
o = sim(m); qa = sig(o, 'qa'); qb = sig(o, 'qb'); ga = sig(o, 'ga'); gb = sig(o, 'gb'); aa = sig(o, 'aa'); ab = sig(o, 'ab');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('ground pin bounce: 1 pin %.2f V (quiet line %.2f V), 4 pins %.2f V (quiet line %.2f V)\n', ...
    max(abs(ga.y)), max(abs(qa.y)), max(abs(gb.y)), max(abs(qb.y)));
[f, ax] = newFig(2, [1.0 1.4]);
ns = 1e9;
plot(ax(1), aa.t*ns, aa.y, 'Color', C('red')); plot(ax(1), ab.t*ns, ab.y, 'Color', C('blue'));
xlim(ax(1), [0 14]); ylim(ax(1), [-1 6.2]); ylabel(ax(1), 'switching line (V)');
ttl(f, 'Q1.68  Connector ground bounce: 8 lines switch 0 \rightarrow 3.3 V in 1 ns, a quiet 9th line is watched');
legend(ax(1), {'1 ground pin (10 nH)', '4 ground pins (2.5 nH)'}, 'Location', 'southeast', 'Box', 'off', 'Orientation', 'horizontal');
plot(ax(2), qa.t*ns, qa.y, 'Color', C('red')); plot(ax(2), qb.t*ns, qb.y, 'Color', C('blue'));
yline(ax(2), 0, ':', 'Color', C('gray'));
xlim(ax(2), [0 14]); ylim(ax(2), [-2.2 2.2]); ylabel(ax(2), 'quiet line at receiver (V)'); xlabel(ax(2), 'time (ns)');
[pa, ka] = max(abs(qa.y)); mark(ax(2), qa.t(ka)*ns, qa.y(ka), sprintf('1 ground pin: %.2f V glitch on a line that should stay at 0 V', qa.y(ka)), 0.04, 0.05, C('red'));
[pb, kb] = max(abs(qb.y)); mark(ax(2), qb.t(kb)*ns, qb.y(kb), sprintf('4 ground pins: %.2f V', qb.y(kb)), 0.12, -0.15, C('blue'));
footer(f, m); exportFig(f, cfg, 'q1_68');
end

% =========================================================================
%  Q1.69  10 k pot as a divider from 10 V: output vs wiper position, unloaded / 100 k / 10 k load
% =========================================================================
function q69(cfg)
m = newModel('q1_69_loaded_pot');
add(m, 'V10', lib('V'), 'v0', '10'); w(m, 'V10:R1', 'GND:L1');
x = linspace(0, 1, 201)'; tt = x;
Rt = 10e3; loads = [0 100e3 10e3]; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    add(m, ['Rtop' s], lib('VR')); add(m, ['Rbot' s], lib('VR'));
    w(m, 'V10:L1', ['Rtop' s ':L2']); w(m, ['Rtop' s ':R1'], ['Rbot' s ':L2']); w(m, ['Rbot' s ':R1'], 'GND:L1');
    if k == 1
        drive(m, 'rtop', ['Rtop' s ':L1'], [tt Rt*(1 - x) + 1], 'Ohm');
        drive(m, 'rbot', ['Rbot' s ':L1'], [tt Rt*x + 1], 'Ohm');
    else
        w(m, 'S2PS_rtop:R1', ['Rtop' s ':L1']); w(m, 'S2PS_rbot:R1', ['Rbot' s ':L1']);
    end
    if loads(k) > 0
        add(m, ['RL' s], lib('R'), 'R', num2str(loads(k))); w(m, ['Rtop' s ':R1'], ['RL' s ':L1']); w(m, ['RL' s ':R1'], 'GND:L1');
    end
    vMeas(m, ['v' s], ['Rtop' s ':R1'], 'GND:L1');
end
setSim(m, 1, 'MaxStep', '2e-3');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb'); vc = sig(o, 'vc');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
xx = linspace(0, 1, 1001)'; ya = interp1(va.t, va.y, xx); yb = interp1(vb.t, vb.y, xx); yc = interp1(vc.t, vc.y, xx);
[eb, kb] = max(ya - yb); [ec, kc] = max(ya - yc);
fprintf('max error: 100k load %.3f V at x=%.2f; 10k load %.3f V at x=%.2f; at mid: %.2f / %.2f / %.2f V\n', eb, xx(kb), ec, xx(kc), ya(501), yb(501), yc(501));
[f, ax] = newFig(2, [1.4 1.0]);
plot(ax(1), xx*100, ya, 'Color', C('dark')); plot(ax(1), xx*100, yb, 'Color', C('blue')); plot(ax(1), xx*100, yc, 'Color', C('red'));
xlim(ax(1), [0 100]); ylim(ax(1), [0 10.5]); ylabel(ax(1), 'V_{wiper} (V)');
ttl(f, 'Q1.69  10 k\Omega linear pot across 10 V, wiper loaded by nothing, 100 k\Omega and 10 k\Omega');
legend(ax(1), {'unloaded: straight line', '100 k\Omega load', '10 k\Omega load'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 50, yc(501), sprintf('mid-scale: %.2f V instead of 5.00 V', yc(501)), 0.04, -0.18, C('red'));
plot(ax(2), xx*100, ya - yb, 'Color', C('blue')); plot(ax(2), xx*100, ya - yc, 'Color', C('red'));
xlim(ax(2), [0 100]); ylim(ax(2), [0 1.9]); ylabel(ax(2), 'error (V)'); xlabel(ax(2), 'wiper position (% of rotation)');
mark(ax(2), 100*xx(kc), ec, sprintf('10 k\\Omega load: worst %.2f V low at %.0f %% rotation', ec, 100*xx(kc)), 0.04, -0.12, C('red'));
mark(ax(2), 100*xx(kb), eb, sprintf('100 k\\Omega: worst %.2f V', eb), 0.06, 0.15, C('blue'));
footer(f, m); exportFig(f, cfg, 'q1_69');
end

% =========================================================================
%  Q1.70  Switching a capacitor-input load on 230 V: relay closing at the peak vs zero-cross SSR
% =========================================================================
function q70(cfg)
m = newModel('q1_70_relay_vs_ssr_inrush');
T = 0.04;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
t = linspace(0, T, round(T*200000) + 1)';
drive(m, 'vs', 'Vs:R1', [t 230*sqrt(2)*sin(2*pi*50*t)], 'V');
tc = [0.005 0.010]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['S' s], lib('SW'), 'R_closed', '0.01', 'G_open', '1e-9');
    add(m, ['Rl' s], lib('R'), 'R', '1.0');
    add(m, ['Rr' s], lib('R'), 'R', '1e7');
    iMeas(m, ['i' s], 'Vs:L1', ['S' s ':L1']); w(m, ['S' s ':R2'], ['Rl' s ':L1']);
    for d = 1:4, add(m, sprintf('D%d%s', d, s), lib('D'), 'Vf', '0.8', 'Ron', '0.05', 'Goff', '1e-9'); end
    add(m, ['Cb' s], lib('C'), 'c', '22e-6', 'c_unit', 'F', 'r', '0.5', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['RL' s], lib('R'), 'R', '3300');
    A = ['Rl' s ':R1']; B = 'GND:L1'; P = ['Cb' s ':L1']; N = ['Cb' s ':R1'];
    w(m, A, ['D1' s ':L1']); w(m, ['D1' s ':R1'], P); w(m, B, ['D2' s ':L1']); w(m, ['D2' s ':R1'], P);
    w(m, N, ['D3' s ':L1']); w(m, ['D3' s ':R1'], A); w(m, N, ['D4' s ':L1']); w(m, ['D4' s ':R1'], B);
    w(m, P, ['RL' s ':L1']); w(m, ['RL' s ':R1'], N); w(m, N, ['Rr' s ':L1']); w(m, ['Rr' s ':R1'], 'GND:L1');
    drive(m, ['g' s], ['S' s ':R1'], [0 0; tc(k) 0; tc(k) + 1e-7 1; T 1], '1');
end
setSim(m, T, 'MaxStep', '2e-6');
o = sim(m); ia = sig(o, 'ia'); ib = sig(o, 'ib');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ss = @(s) max(abs(s.y(s.t > 0.032)));
fprintf('inrush peak: closing at peak %.1f A, at zero cross %.1f A; steady-state peak %.2f / %.2f A\n', max(abs(ia.y)), max(abs(ib.y)), ss(ia), ss(ib));
[f, ax] = newFig(2, [1.2 1.2]);
ms = 1e3;
plot(ax(1), ia.t*ms, ia.y, 'Color', C('red'));
xlim(ax(1), [0 40]); ylim(ax(1), [-30 260]); ylabel(ax(1), 'line current (A)');
ttl(f, 'Q1.70  Switching on a bridge + 22 µF load from 230 V: relay at the peak vs zero-cross SSR');
mark(ax(1), ia.t(find(abs(ia.y) == max(abs(ia.y)), 1))*ms, max(abs(ia.y)), sprintf('relay closes at the 325 V peak: %.0f A inrush spike', max(abs(ia.y))), 0.03, -0.08, C('red'));
plot(ax(2), ib.t*ms, ib.y, 'Color', C('blue'));
xlim(ax(2), [0 40]); ylim(ax(2), [-2.7 1.7]); ylabel(ax(2), 'line current (A)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), ib.t(find(abs(ib.y) == max(abs(ib.y)), 1))*ms, ib.y(find(abs(ib.y) == max(abs(ib.y)), 1)), ...
    sprintf('zero-cross SSR turns on at 0 V: peak only %.2f A (scale 100\\times smaller)', max(abs(ib.y))), 0.03, 0.2, C('blue'));
footer(f, m); exportFig(f, cfg, 'q1_70');
end

% =========================================================================
%  Q1.71  3.3 V regulator feedback divider (0.8 V ref, 75k/24k, both E24): Monte Carlo 1 % vs 5 %
% =========================================================================
function q71(cfg)
m = newModel('q1_71_feedback_divider_tolerance');
add(m, 'Vo', lib('CV')); w(m, 'Vo:R2', 'GND:L1');
add(m, 'Rt', lib('R'), 'R', '75e3'); add(m, 'Rb', lib('R'), 'R', '24e3'); add(m, 'RL', lib('R'), 'R', '3.3');
w(m, 'Vo:L1', 'Rt:L1'); w(m, 'Rt:R1', 'Rb:L1'); w(m, 'Rb:R1', 'GND:L1'); w(m, 'Vo:L1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vMeas(m, 'fb', 'Rt:R1', 'GND:L1'); vMeas(m, 'vo', 'Vo:L1', 'GND:L1');
add(m, 'Vref', 'simulink/Sources/Constant', 'Value', '0.8');
add(m, 'Err', 'simulink/Math Operations/Sum', 'Inputs', '+-');
add(m, 'Ki', 'simulink/Math Operations/Gain', 'Gain', '2e4');
add(m, 'Int', 'simulink/Continuous/Integrator', 'InitialCondition', '0');
add(m, 'S2PS_v', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V');
add_line(m, 'Vref/1', 'Err/1', 'autorouting', 'on'); add_line(m, 'PS2S_fb/1', 'Err/2', 'autorouting', 'on');
add_line(m, 'Err/1', 'Ki/1', 'autorouting', 'on'); add_line(m, 'Ki/1', 'Int/1', 'autorouting', 'on'); add_line(m, 'Int/1', 'S2PS_v/1', 'autorouting', 'on');
w(m, 'S2PS_v:R1', 'Vo:R1');
setSim(m, 2e-3, 'MaxStep', '2e-6');
rng(7); N = 150; tol = [0.01 0.05]; vout = zeros(2, N);
for k = 1:2
    for n = 1:N
        set_param([m '/Rt'], 'R', num2str(75e3*(1 + tol(k)*(2*rand - 1))));
        set_param([m '/Rb'], 'R', num2str(24e3*(1 + tol(k)*(2*rand - 1))));
        set_param([m '/Vref'], 'Value', num2str(0.8*(1 + 0.01*(2*rand - 1))));
        o = sim(m); v = sig(o, 'vo'); vout(k, n) = v.y(end);
    end
end
set_param([m '/Rt'], 'R', '75e3'); set_param([m '/Rb'], 'R', '24e3'); set_param([m '/Vref'], 'Value', '0.8');
o = sim(m); vnom = sig(o, 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
wc = @(t) [0.8*0.99*(1 + 75*(1 - t)/(24*(1 + t))), 0.8*1.01*(1 + 75*(1 + t)/(24*(1 - t)))];
w1 = wc(0.01); w5 = wc(0.05);
fprintf('nominal %.4f V; 1%%: mean %.4f, std %.4f, min %.4f, max %.4f (worst-case %.3f..%.3f); 5%%: mean %.4f, std %.4f, min %.4f, max %.4f (worst-case %.3f..%.3f)\n', ...
    vnom.y(end), mean(vout(1, :)), std(vout(1, :)), min(vout(1, :)), max(vout(1, :)), w1, mean(vout(2, :)), std(vout(2, :)), min(vout(2, :)), max(vout(2, :)), w5);
[f, ax] = newFig(1, 1.6);
edges = 3.0:0.01:3.6;
histogram(ax, vout(2, :), edges, 'FaceColor', C('orange'), 'FaceAlpha', 0.55, 'EdgeColor', 'w');
histogram(ax, vout(1, :), edges, 'FaceColor', C('blue'), 'FaceAlpha', 0.75, 'EdgeColor', 'w');
xline(ax, w5, '--', 'Color', C('orange'), 'LineWidth', 1.2, 'HandleVisibility', 'off'); xline(ax, w1, '--', 'Color', C('blue'), 'LineWidth', 1.2, 'HandleVisibility', 'off');
xline(ax, 3.3, ':', 'Color', C('dark'), 'HandleVisibility', 'off');
yl = ylim(ax); ylim(ax, [0 yl(2)*1.35]);
xlim(ax, [3.0 3.6]); ylabel(ax, 'number of boards (of 150)'); xlabel(ax, 'V_{out} (V), Simscape Monte Carlo');
ttl(f, 'Q1.71  3.3 V rail set by V_{ref} = 0.8 V (\pm1 %) and a 75 k / 24 k divider: 1 % vs 5 % resistors');
legend(ax, {sprintf('5 %% resistors: \\sigma = %.0f mV, worst case %.2f-%.2f V', 1e3*std(vout(2, :)), w5), ...
    sprintf('1 %% resistors: \\sigma = %.0f mV, worst case %.2f-%.2f V', 1e3*std(vout(1, :)), w1)}, 'Location', 'northwest', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q1_71');
end

% =========================================================================
%  Q1.72  0.44 W in an SMD resistor (330 ohm on 12 V): 0603 vs 1206 vs 2512 body temperature
% =========================================================================
function q72(cfg)
m = newModel('q1_72_smd_resistor_temperature');
add(m, 'SolverT', 'nesl_utility/Solver Configuration'); add(m, 'Tref', lib('TREF'));
pk = 12^2/330;
sz = {'0603', 0.1, 4e-3; '1206', 0.25, 12e-3; '2512', 1.0, 50e-3};
for k = 1:3
    s = sz{k, 1}; Rth = (155 - 70)/sz{k, 2};
    add(m, ['H' s], lib('HFS'));
    add(m, ['B' s], lib('TM'), 'mass', num2str(sz{k, 3}/500), 'mass_unit', 'kg', 'sp_heat', '500', 'sp_heat_unit', 'J/(kg*K)', ...
        'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
    add(m, ['A' s], lib('TM'), 'mass', '1e3', 'mass_unit', 'kg', 'sp_heat', '1000', 'sp_heat_unit', 'J/(kg*K)', ...
        'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
    add(m, ['R' s], lib('CHT'), 'area', '1e-4', 'area_unit', 'm^2', 'thickness', '1e-3', 'thickness_unit', 'm', ...
        'th_cond', num2str(1e-3/(Rth*1e-4)), 'th_cond_unit', 'W/(m*K)');
    w(m, ['H' s ':R2'], 'Tref:L1'); w(m, ['H' s ':L1'], ['B' s ':L1']); w(m, ['B' s ':L1'], ['R' s ':L1']); w(m, ['R' s ':R1'], ['A' s ':L1']);
    if k == 1, w(m, 'SolverT:R1', ['B' s ':L1']); drive(m, 'p', ['H' s ':R1'], [0 0; 2 0; 2.001 pk; 200 pk], 'W');
    else, w(m, 'S2PS_p:R1', ['H' s ':R1']); end
    add(m, ['T' s], lib('TS')); w(m, ['T' s ':L1'], ['B' s ':L1']); w(m, ['T' s ':R1'], 'Tref:L1'); ps2sl(m, ['t' s], ['T' s ':R2'], 'K');
end
% electrical part: 12 V across 330 ohm (the 0.44 W being dissipated)
add(m, 'V12', lib('V'), 'v0', '12'); add(m, 'R330', lib('R'), 'R', '330');
w(m, 'V12:L1', 'R330:L1'); w(m, 'R330:R1', 'GND:L1'); w(m, 'V12:R1', 'GND:L1');
setSim(m, 60, 'MaxStep', '0.05');
o = sim(m); T = {sig(o, 't0603'), sig(o, 't1206'), sig(o, 't2512')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:3, fprintf('%s: Rth %.0f K/W, final %.0f C\n', sz{k, 1}, (155 - 70)/sz{k, 2}, T{k}.y(end) - 273.15); end
[f, ax] = newFig(1, 1.6);
cols = {C('red'), C('orange'), C('blue')};
for k = 1:3, plot(ax, T{k}.t, T{k}.y - 273.15, 'Color', cols{k}); end
yline(ax, 155, '--', 'Color', C('gray')); text(ax, 20, 140, 'typical maximum film temperature 155 °C', 'Color', C('gray'), 'FontSize', 8);
xlim(ax, [0 60]); ylim(ax, [0 420]); ylabel(ax, 'resistor body temperature (°C)'); xlabel(ax, 'time (s), 0.44 W applied at t = 2 s, 25 °C ambient');
ttl(f, 'Q1.72  330 \Omega across 12 V = 0.44 W: what the SMD package size does to the resistor temperature');
legend(ax, {'0603 (rated 0.1 W, \approx850 K/W)', '1206 (rated 0.25 W, \approx340 K/W)', '2512 (rated 1 W, \approx85 K/W)'}, 'Location', 'east', 'Box', 'off');
for k = 1:3
    mark(ax, 50, T{k}.y(end) - 273.15, sprintf('%s: %.0f °C', sz{k, 1}, T{k}.y(end) - 273.15), 0.0, -0.06 + 0.12*(k == 3), cols{k});
end
footer(f, m); exportFig(f, cfg, 'q1_72');
end

% =========================================================================
%  Q1.73  10:1 divider over 0-85 C: TCR tracking (thick-film parts vs thin-film network)
% =========================================================================
function q73(cfg)
m = newModel('q1_73_tcr_divider_drift');
add(m, 'V10', lib('V'), 'v0', '10'); w(m, 'V10:R1', 'GND:L1');
Tc = linspace(0, 85, 171)'; tt = linspace(0, 1, 171)';
cases = {'a', 100e-6, 100e-6; 'b', 100e-6, -100e-6; 'c', 25e-6, 23e-6};
for k = 1:3
    [s, at, ab] = cases{k, :};
    add(m, ['Rt' s], lib('VR')); add(m, ['Rb' s], lib('VR'));
    w(m, 'V10:L1', ['Rt' s ':L2']); w(m, ['Rt' s ':R1'], ['Rb' s ':L2']); w(m, ['Rb' s ':R1'], 'GND:L1');
    drive(m, ['rt' s], ['Rt' s ':L1'], [tt 90e3*(1 + at*(Tc - 25))], 'Ohm');
    drive(m, ['rb' s], ['Rb' s ':L1'], [tt 10e3*(1 + ab*(Tc - 25))], 'Ohm');
    vMeas(m, ['v' s], ['Rt' s ':R1'], 'GND:L1');
end
setSim(m, 1, 'MaxStep', '2e-3');
o = sim(m); v = {sig(o, 'va'), sig(o, 'vb'), sig(o, 'vc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
x = linspace(0, 1, 171)'; Tx = x*85; e = zeros(171, 3);
for k = 1:3, y = interp1(v{k}.t, v{k}.y, x); e(:, k) = 1e6*(y/1.0 - 1); end
fprintf('error at 0 C / 85 C (ppm): tracking thick %.0f/%.0f, opposite thick %.0f/%.0f, thin-film network %.0f/%.0f\n', e(1, 1), e(end, 1), e(1, 2), e(end, 2), e(1, 3), e(end, 3));
[f, ax] = newFig(1, 1.6);
plot(ax, Tx, e(:, 2), 'Color', C('red')); plot(ax, Tx, e(:, 1), 'Color', C('orange')); plot(ax, Tx, e(:, 3), 'Color', C('blue'));
yline(ax, 0, ':', 'Color', C('gray'));
xlim(ax, [0 85]); ylim(ax, [-12500 6500]); ylabel(ax, 'divider ratio error (ppm)'); xlabel(ax, 'temperature (°C)');
ttl(f, 'Q1.73  90 k / 10 k divider (ratio 0.1000) from 0 to 85 °C: it''s the TCR mismatch that matters');
legend(ax, {'thick film, +100 / -100 ppm/°C (worst-case mismatch)', 'thick film, both +100 ppm/°C (tracking)', 'thin-film network: 25 ppm abs, 2 ppm/°C tracking'}, 'Location', 'northeast', 'Box', 'off');
mark(ax, 85, e(end, 2), sprintf('%.0f ppm = %.2f %% at 85 °C', e(end, 2), e(end, 2)/1e4), -0.03, 0.08, C('red'));
mark(ax, 0, e(1, 2), sprintf('%.0f ppm at 0 °C', e(1, 2)), 0.04, -0.06, C('red'));
mark(ax, 60, interp1(Tx, e(:, 3), 60), sprintf('network: %.0f ppm at 85 °C', e(end, 3)), 0.02, -0.2, C('blue'));
footer(f, m); exportFig(f, cfg, 'q1_73');
end

% =========================================================================
%  Q1.74  MLCC DC-bias derating: "10 uF" X5R 0603 on a 5 V rail is ~3 uF -> 3x the buck ripple
% =========================================================================
function q74(cfg)
m = newModel('q1_74_mlcc_dc_bias_ripple');
T = 40e-6; fs = 500e3; n = round(T*fs);
tt = (0:2*n)'/(2*fs); ii = 0.5*(-1).^(0:2*n)';
cv = [10e-6 3.3e-6]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['I' s], lib('CI'));
    add(m, ['C' s], lib('C'), 'c', num2str(cv(k)), 'c_unit', 'F', 'r', '0.003', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, ['I' s ':L1'], 'GND:L1'); w(m, ['I' s ':R2'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    if k == 1, drive(m, 'il', ['I' s ':R1'], [tt ii], 'A'); else, w(m, 'S2PS_il:R1', ['I' s ':R1']); end
    vMeas(m, ['v' s], ['C' s ':L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '5e-9');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = @(s) s.t > 30e-6;
ppa = max(va.y(z(va))) - min(va.y(z(va))); ppb = max(vb.y(z(vb))) - min(vb.y(z(vb)));
fprintf('ripple: 10uF %.1f mV (calc %.1f), 3.3uF %.1f mV (calc %.1f)\n', 1e3*ppa, 1e3/(8*fs*10e-6), 1e3*ppb, 1e3/(8*fs*3.3e-6));
vb_ = [0 1 2 3 4 5 6.3]; cr = [100 92 78 60 45 33 25];
[f, ax] = newFig(2, [1.1 1.3]);
plot(ax(1), vb_, cr, '-o', 'Color', C('dark'), 'MarkerFaceColor', C('dark'), 'MarkerSize', 4);
xline(ax(1), 5, '--', 'Color', C('red'));
xlim(ax(1), [0 6.5]); ylim(ax(1), [0 110]); ylabel(ax(1), 'C (% of nominal)'); xlabel(ax(1), 'DC bias (V)');
mark(ax(1), 5, 33, 'on a 5 V rail: about 33 % \rightarrow "10 µF" behaves like 3.3 µF', 0.04, 0.35, C('red'));
text(ax(1), 0.15, 12, 'typical shape for a 10 µF / 6.3 V X5R 0603 (check the maker''s curve for your part)', 'Color', C('gray'), 'FontSize', 7.5);
ttl(f, 'Q1.74  MLCC DC bias: a "10 µF" X5R 0603 on a 5 V rail, 500 kHz buck with 1 A p-p ripple');
us = 1e6; t0 = 30e-6;
plot(ax(2), (va.t(z(va)) - t0)*us, 1e3*(va.y(z(va)) - mean(va.y(z(va)))), 'Color', C('blue'));
plot(ax(2), (vb.t(z(vb)) - t0)*us, 1e3*(vb.y(z(vb)) - mean(vb.y(z(vb)))), 'Color', C('red'));
xlim(ax(2), [0 8]); ylim(ax(2), [-55 70]); ylabel(ax(2), 'output ripple (mV)'); xlabel(ax(2), 'time (µs), steady state');
legend(ax(2), {sprintf('10 µF as marked: %.0f mV p-p', 1e3*ppa), sprintf('3.3 µF effective at 5 V: %.0f mV p-p', 1e3*ppb)}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
footer(f, m); exportFig(f, cfg, 'q1_74');
end

% =========================================================================
%  Q1.75  I2C rise time with the wrong pull-up (102 / 472 / 473 markings), 200 pF bus
% =========================================================================
function q75(cfg)
m = newModel('q1_75_i2c_pullup_rise');
add(m, 'V33', lib('V'), 'v0', '3.3'); w(m, 'V33:R1', 'GND:L1');
rp = [1e3 4.7e3 47e3]; nm = {'a', 'b', 'c'}; T = 30e-6;
for k = 1:3
    s = nm{k};
    add(m, ['Rp' s], lib('R'), 'R', num2str(rp(k)));
    add(m, ['Cb' s], lib('C'), 'c', '200e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3');
    add(m, ['Q' s], lib('SW'), 'R_closed', '50', 'G_open', '1e-10');
    w(m, 'V33:L1', ['Rp' s ':L1']); w(m, ['Rp' s ':R1'], ['Cb' s ':L1']); w(m, ['Cb' s ':R1'], 'GND:L1');
    w(m, ['Rp' s ':R1'], ['Q' s ':L1']); w(m, ['Q' s ':R2'], 'GND:L1');
    if k == 1, drive(m, 'g', ['Q' s ':R1'], [0 0; 1e-6 0; 1e-6 + 1e-9 1; 2e-6 1; 2e-6 + 1e-9 0; T 0], '1');
    else, w(m, 'S2PS_g:R1', ['Q' s ':R1']); end
    vMeas(m, ['v' s], ['Cb' s ':L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '5e-9');
o = sim(m); v = {sig(o, 'va'), sig(o, 'vb'), sig(o, 'vc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tr = zeros(1, 3); vol = tr;
for k = 1:3
    s = v{k}; z = s.t > 2e-6;
    t30 = s.t(find(z & s.y > 0.3*3.3, 1)); t70 = s.t(find(z & s.y > 0.7*3.3, 1)); tr(k) = t70 - t30;
    vol(k) = min(s.y);
end
fprintf('rise 30-70%%: 1k %.0f ns, 4.7k %.0f ns, 47k %.0f ns; VOL %.3f / %.3f / %.3f V\n', 1e9*tr, vol);
[f, ax] = newFig(1, 1.6);
cols = {C('green'), C('blue'), C('red')};
for k = 1:3, plot(ax, (v{k}.t - 2e-6)*1e6, v{k}.y, 'Color', cols{k}); end
yline(ax, 0.3*3.3, ':', 'Color', C('gray')); yline(ax, 0.7*3.3, ':', 'Color', C('gray'));
text(ax, 6.5, 0.3*3.3 - 0.15, '30 % V_{DD}', 'Color', C('gray'), 'FontSize', 8); text(ax, 6.5, 0.7*3.3 + 0.15, '70 % V_{DD}', 'Color', C('gray'), 'FontSize', 8);
xlim(ax, [-1.2 15]); ylim(ax, [-0.2 3.9]); ylabel(ax, 'SDA (V)'); xlabel(ax, 'time after the device releases the line (µs)');
ttl(f, 'Q1.75  I^2C line, 200 pF bus, released at t = 0: pull-up "102", "472" or a misplaced "473"');
legend(ax, {sprintf('1 k\\Omega (102): t_r = %.0f ns', 1e9*tr(1)), sprintf('4.7 k\\Omega (472): t_r = %.0f ns', 1e9*tr(2)), sprintf('47 k\\Omega (473): t_r = %.1f µs', 1e6*tr(3))}, ...
    'Location', 'southeast', 'Box', 'off');
mark(ax, 0.84, 0.7*3.3, 'fast mode (400 kHz) needs t_r \leq 300 ns; standard mode \leq 1000 ns', 0.03, 0.12, C('dark'));
footer(f, m); exportFig(f, cfg, 'q1_75');
end

function p = lib(key)
E = 'fl_lib/Electrical/'; T = 'fl_lib/Thermal/';
switch key
    case 'R',    p = [E 'Electrical Elements/Resistor'];
    case 'C',    p = [E 'Electrical Elements/Capacitor'];
    case 'L',    p = [E 'Electrical Elements/Inductor'];
    case 'SW',   p = [E 'Electrical Elements/Switch'];
    case 'GND',  p = [E 'Electrical Elements/Electrical Reference'];
    case 'V',    p = [E 'Electrical Sources/DC Voltage Source'];
    case 'CV',   p = [E 'Electrical Sources/Controlled Voltage Source'];
    case 'CI',   p = [E 'Electrical Sources/Controlled Current Source'];
    case 'VS',   p = [E 'Electrical Sensors/Voltage Sensor'];
    case 'IS',   p = [E 'Electrical Sensors/Current Sensor'];
    case 'TM',   p = [T 'Thermal Elements/Thermal Mass'];
    case 'CHT',  p = [T 'Thermal Elements/Conductive Heat Transfer'];
    case 'TREF', p = [T 'Thermal Elements/Thermal Reference'];
    case 'HFS',  p = [T 'Thermal Sources/Controlled Heat Flow Rate Source'];
    case 'TS',   p = [T 'Thermal Sensors/Temperature Sensor'];
    case 'VR',   p = [E 'Electrical Elements/Variable Resistor'];
    case 'D',    p = [E 'Electrical Elements/Diode'];
    case 'IT',   p = [E 'Electrical Elements/Ideal Transformer'];
end
end

function m = newModel(name)
if bdIsLoaded(name), close_system(name, 0); end
new_system(name); m = name;
add(m, 'Solver', 'nesl_utility/Solver Configuration');
add(m, 'GND', lib('GND'));
w(m, 'Solver:R1', 'GND:L1');
end

function h = add(m, name, src, varargin)
persistent n
if isempty(n), n = 0; end
n = n + 1;
col = mod(n, 8); row = floor(n/8);
h = add_block(src, [m '/' name], 'Position', [40+col*140, 40+mod(row, 12)*110, 90+col*140, 80+mod(row, 12)*110]);
if ~isempty(varargin), set_param(h, varargin{:}); end
end

function w(m, a, b)
% Connect two physical ports given as 'Block:L1' / 'Block:R2'.
add_line(m, port(m, a), port(m, b), 'autorouting', 'on');
end

function h = port(m, spec)
s = split(spec, ':'); ph = get_param([m '/' s{1}], 'PortHandles');
side = s{2}(1); k = str2double(s{2}(2:end));
if side == 'L', h = ph.LConn(k); else, h = ph.RConn(k); end
end

function vMeas(m, tag, a, b)
add(m, ['VS_' tag], lib('VS'));
w(m, ['VS_' tag ':L1'], a); w(m, ['VS_' tag ':R2'], b);
ps2sl(m, tag, ['VS_' tag ':R1'], 'V');
end

function iMeas(m, tag, a, b)
% Current sensor in series: current flows from a into + and out of - to b.
add(m, ['IS_' tag], lib('IS'));
w(m, a, ['IS_' tag ':L1']); w(m, ['IS_' tag ':R2'], b);
ps2sl(m, tag, ['IS_' tag ':R1'], 'A');
end

function ps2sl(m, tag, psport, unit)
add(m, ['PS2S_' tag], 'nesl_utility/PS-Simulink Converter', 'Unit', unit);
w(m, psport, ['PS2S_' tag ':L1']);
logSig(m, tag, ['PS2S_' tag '/1']);
end

function logSig(m, tag, src)
add(m, ['log_' tag], 'simulink/Sinks/To Workspace', 'VariableName', tag, 'SaveFormat', 'Timeseries');
add_line(m, src, ['log_' tag '/1'], 'autorouting', 'on');
end

function drive(m, tag, target, tu, unit)
hws = get_param(m, 'ModelWorkspace'); assignin(hws, ['u_' tag], tu);
add(m, ['FW_' tag], 'simulink/Sources/From Workspace', 'VariableName', ['u_' tag], ...
    'Interpolate', 'on', 'OutputAfterFinalValue', 'Holding final value');
add(m, ['S2PS_' tag], 'nesl_utility/Simulink-PS Converter', 'Unit', unit);
add_line(m, ['FW_' tag '/1'], ['S2PS_' tag '/1'], 'autorouting', 'on');
w(m, ['S2PS_' tag ':R1'], target);
end

function setSim(m, stop, varargin)
set_param(m, 'StopTime', num2str(stop), 'Solver', 'ode23t', 'RelTol', '1e-6', ...
    'AbsTol', 'auto', 'ReturnWorkspaceOutputs', 'on', 'SimscapeLogType', 'none', varargin{:});
try, Simulink.BlockDiagram.arrangeSystem(m); catch, end
end

function s = sig(o, tag)
ts = o.get(tag); s.t = ts.Time; s.y = squeeze(ts.Data);
end

% =========================================================================
%  Plot helpers
% =========================================================================
function c = C(name)
switch name
    case 'blue',   c = [0.114 0.306 0.847];
    case 'red',    c = [0.784 0.161 0.161];
    case 'orange', c = [0.851 0.400 0.024];
    case 'green',  c = [0.082 0.502 0.239];
    case 'gray',   c = [0.45 0.47 0.50];
    case 'dark',   c = [0.12 0.16 0.22];
end
end

function [f, ax] = newFig(n, heights)
f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [1 1 17 3 + 3.4*sum(heights)], 'Color', 'w');
tl = tiledlayout(f, round(sum(heights)*10), 1, 'TileSpacing', 'compact', 'Padding', 'compact');
f.UserData = tl; ax = gobjects(1, n); r0 = 1;
for k = 1:n
    hk = round(heights(k)*10);
    ax(k) = nexttile(tl, r0, [hk 1]); r0 = r0 + hk;
    hold(ax(k), 'on'); grid(ax(k), 'on'); box(ax(k), 'on');
    ax(k).GridAlpha = 0.12; ax(k).MinorGridAlpha = 0.06; ax(k).XMinorGrid = 'on';
    ax(k).TickDir = 'out'; ax(k).LineWidth = 0.7; ax(k).Layer = 'top';
end
end

function ttl(f, str)
title(f.UserData, str, 'FontWeight', 'bold', 'FontSize', 10, 'Color', C('dark'));
end

function mark(ax, x, y, txt, dx, dy, col)
% Marker on the curve, leader line, and a boxed label offset by (dx, dy)
% (fractions of the axis span).  The label is nudged to stay inside the axes.
xl = xlim(ax); yl = ylim(ax); xlim(ax, xl); ylim(ax, yl);
if strcmp(ax.XScale, 'log'), tx = 10^(log10(x) + dx*diff(log10(xl))); else, tx = x + dx*diff(xl); end
ty = y + dy*diff(yl);
if dx < 0, ha = 'right'; else, ha = 'left'; end
t = text(ax, tx, ty, txt, 'FontSize', 7.8, 'Color', col, 'HorizontalAlignment', ha, 'VerticalAlignment', 'middle', ...
    'BackgroundColor', [1 1 1], 'EdgeColor', col, 'Margin', 1.5, 'LineWidth', 0.5);
e = t.Extent; px = 0.012*diff(xl); py = 0.03*diff(yl); sx = 0; sy = 0;
if strcmp(ax.XScale, 'log'), px = 0; end
if e(1) + e(3) > xl(2) - px, sx = xl(2) - px - (e(1) + e(3)); end
if e(1) + sx < xl(1) + px, sx = xl(1) + px - e(1); end
if e(2) + e(4) > yl(2) - py, sy = yl(2) - py - (e(2) + e(4)); end
if e(2) + sy < yl(1) + py, sy = yl(1) + py - e(2); end
t.Position = t.Position + [sx sy 0]; tx = tx + sx; ty = ty + sy;
ln = plot(ax, [x tx], [y ty], '-', 'Color', [col 0.6], 'LineWidth', 0.8, 'HandleVisibility', 'off');
plot(ax, x, y, 'o', 'MarkerSize', 5, 'MarkerFaceColor', col, 'MarkerEdgeColor', 'w', 'LineWidth', 0.8, 'HandleVisibility', 'off');
uistack(ln, 'bottom'); uistack(t, 'top');
end

function footer(f, model)
subtitle(f.UserData, ['Simscape model: simulations/models/' model '.slx'], 'Interpreter', 'none', ...
    'FontSize', 7, 'Color', C('gray'), 'FontName', 'Segoe UI');
end

function exportFig(f, cfg, name)
file = fullfile(cfg.plots, [name '.png']);
exportgraphics(f, file, 'Resolution', 220, 'BackgroundColor', 'white');
close(f); fprintf('wrote %s\n', file);
end
