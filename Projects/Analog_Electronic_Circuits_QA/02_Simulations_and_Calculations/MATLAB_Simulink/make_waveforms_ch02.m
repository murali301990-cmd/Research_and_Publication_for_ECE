function make_waveforms_ch02(qs)
%MAKE_WAVEFORMS_CH02 Build the Simscape models for Chapter 2 (Bipolar Transistors),
% simulate them and export annotated waveform plots (part 6 of each question).
%
%   make_waveforms_ch02          % all questions (1..70)
%   make_waveforms_ch02([2 9])   % only Q2.2 and Q2.9
%
% Models are saved to simulations/models/q2_N_*.slx (open them in Simulink),
% plots to diagrams/waveforms/q2_N.png.  Requires Simulink, Simscape and
% Simscape Electrical (NPN/PNP Bipolar Transistor, SPICE NPN, op-amp blocks).

if nargin < 1, qs = 1:70; end
here = fileparts(mfilename('fullpath'));
cfg.models = fullfile(here, 'models');
cfg.plots  = fullfile(here, '..', 'diagrams', 'waveforms');
if ~exist(cfg.models, 'dir'), mkdir(cfg.models); end
if ~exist(cfg.plots, 'dir'), mkdir(cfg.plots); end
load_system('fl_lib'); load_system('nesl_utility'); load_system('ee_lib');
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 8.5, 'defaultLineLineWidth', 1.6);

fns = {@q1, @q2, @q3, @q4, @q5, @q6, @q7, @q8, @q9, @q10, @q11, @q12, @q13, @q14, @q15, @q16, @q17, @q18, @q19, @q20, ...
       @q21, @q22, @q23, @q24, @q25, @q26, @q27, @q28, @q29, @q30, @q31, @q32, @q33, @q34, @q35, @q36, @q37, @q38, @q39, @q40, ...
       @q41, @q42, @q43, @q44, @q45, @q46, @q47, @q48, @q49, @q50, @q51, @q52, @q53, @q54, @q55, @q56, @q57, @q58, @q59, @q60, ...
       @q61, @q62, @q63, @q64, @q65, @q66, @q67, @q68, @q69, @q70};
for q = qs
    fprintf('\n===== Question 2.%d =====\n', q);
    try
        fns{q}(cfg);
    catch e
        fprintf(2, 'Q2.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

% =========================================================================
%  Q2.1  Output characteristics: IC vs VCE for IB = 10..50 uA (beta = 100)
% =========================================================================
function q1(cfg)
m = newModel('q2_1_output_curves');
npn(m, 'Q', 'BF', '100', 'VAF', '100');
add(m, 'Ib', lib('CI')); add(m, 'Vc', lib('CV'));
iMeas(m, 'ib', 'Ib:L1', 'Q:L1'); w(m, 'Ib:R2', 'GND:L1');
iMeas(m, 'ic', 'Vc:L1', 'Q:R1'); w(m, 'Vc:R2', 'GND:L1'); w(m, 'Q:R2', 'GND:L1');
vMeas(m, 'vce', 'Q:R1', 'GND:L1');
drive(m, 'vc', 'Vc:R1', [0 0; 1 10], 'V');
drive(m, 'ibs', 'Ib:R1', [0 10e-6; 1 10e-6], 'A');
setSim(m, 1, 'MaxStep', '2e-3');
hws = get_param(m, 'ModelWorkspace'); ibv = (10:10:50)*1e-6; r = struct();
for k = 1:numel(ibv)
    assignin(hws, 'u_ibs', [0 ibv(k); 1 ibv(k)]);
    o = sim(m); r(k).v = sig(o, 'vce'); r(k).i = sig(o, 'ic'); r(k).ib = sig(o, 'ib');
end
% IC vs IB at VCE = 5 V (second run: sweep IB, hold VCE)
assignin(hws, 'u_vc', [0 5; 1 5]); assignin(hws, 'u_ibs', [0 0; 1 60e-6]);
o = sim(m); sb = cut(sig(o, 'ib'), 0.01); sc = cut(sig(o, 'ic'), 0.01);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ic5 = arrayfun(@(s) interp1(s.v.y, s.i.y, 5), r); ic02 = arrayfun(@(s) interp1(s.v.y, s.i.y, 0.1), r);
fprintf('IB sign check %.2g; IC at 5 V: %s mA; IC at 0.1 V: %s mA; beta(20uA,5V) = %.1f\n', r(1).ib.y(end), ...
    sprintf('%.3f ', 1e3*ic5), sprintf('%.3f ', 1e3*ic02), ic5(2)/20e-6);
fprintf('IC at VCE 2 V and 10 V for IB 20 uA: %.3f / %.3f mA\n', 1e3*interp1(r(2).v.y, r(2).i.y, 2), 1e3*interp1(r(2).v.y, r(2).i.y, 10));
[f, ax] = newFig(2, [1.5 1.0]);
cols = {C('gray'), C('blue'), C('green'), C('orange'), C('red')};
for k = 1:numel(ibv)
    plot(ax(1), r(k).v.y, 1e3*r(k).i.y, 'Color', cols{k});
    text(ax(1), 10.1, 1e3*r(k).i.y(end), sprintf('I_B = %d µA', round(1e6*ibv(k))), 'Color', cols{k}, 'FontSize', 7.8);
end
patch(ax(1), [0 0.25 0.25 0], [0 0 6 6], C('red'), 'FaceAlpha', 0.07, 'EdgeColor', 'none');
text(ax(1), 0.3, 5.75, 'saturation (V_{CE} < 0.2 V): I_C < \beta I_B', 'Color', C('red'), 'FontSize', 7.8);
xlim(ax(1), [0 12.2]); ylim(ax(1), [0 6]); ylabel(ax(1), 'I_C (mA)'); xlabel(ax(1), 'V_{CE} (V)');
ttl(f, 'Q2.1  NPN output characteristics (\beta = 100, V_A = 100 V): the collector is a current source');
mark(ax(1), 5, 1e3*ic5(2), sprintf('I_B = 20 µA, V_{CE} = 5 V: I_C = %.2f mA (\\beta = %.0f)', 1e3*ic5(2), ic5(2)/20e-6), -0.03, -0.09, C('blue'));
plot(ax(2), 1e6*sb.y, 1e3*sc.y, 'Color', C('blue'));
xlim(ax(2), [0 60]); ylim(ax(2), [0 7]); ylabel(ax(2), 'I_C (mA) at V_{CE} = 5 V'); xlabel(ax(2), 'I_B (µA)');
[~, k40] = min(abs(sb.y - 40e-6)); mark(ax(2), 1e6*sb.y(k40), 1e3*sc.y(k40), sprintf('straight line: slope I_C/I_B = %.0f', sc.y(k40)/sb.y(k40)), -0.05, 0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q2_1');
end

% =========================================================================
%  Q2.2  DMM diode test on all six pin pairs of an NPN (1 mA, 3 V open-circuit)
% =========================================================================
function q2(cfg)
m = newModel('q2_2_dmm_pin_test'); delete_block([m '/Solver']); delete_block([m '/GND']);
pr = {'B', 'E'; 'B', 'C'; 'E', 'B'; 'C', 'B'; 'C', 'E'; 'E', 'C'};
pin = struct('B', 'L1', 'C', 'R1', 'E', 'R2');
for k = 1:6
    q = sprintf('Qt%d', k); npn(m, q, 'BF', '150', 'BR', '3');
    add(m, sprintf('Vt%d', k), lib('V'), 'v0', '3'); add(m, sprintf('Rt%d', k), lib('R'), 'R', '2400');
    g = sprintf('G%d', k); add(m, g, lib('GND')); add(m, sprintf('Sv%d', k), 'nesl_utility/Solver Configuration');
    w0(m, sprintf('Sv%d:R1', k), [g ':L1']);
    w0(m, sprintf('Vt%d:R1', k), [g ':L1']); w0(m, sprintf('Vt%d:L1', k), sprintf('Rt%d:L1', k));
    w0(m, sprintf('Rt%d:R1', k), [q ':' pin.(pr{k, 1})]); w0(m, [q ':' pin.(pr{k, 2})], [g ':L1']);
    tg = sprintf('v%d', k); add(m, ['VS_' tg], lib('VS'));
    w0(m, ['VS_' tg ':L1'], sprintf('Rt%d:R1', k)); w0(m, ['VS_' tg ':R2'], [g ':L1']); ps2sl(m, tg, ['VS_' tg ':R1'], 'V');
end
setSim(m, 1e-3, 'MaxStep', '1e-5');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v = zeros(1, 6); for k = 1:6, s = sig(o, sprintf('v%d', k)); v(k) = s.y(end); end
fprintf('readings (red lead first): '); for k = 1:6, fprintf('%s+ %s-: %.3f V; ', pr{k, 1}, pr{k, 2}, v(k)); end; fprintf('\n');
[f, ax] = newFig(1, 1.5);
lab = arrayfun(@(k) sprintf('%s(+) to %s(-)', pr{k, 1}, pr{k, 2}), 1:6, 'UniformOutput', false);
cl = repmat(C('gray'), 6, 1); cl(v < 1, :) = repmat(C('blue'), sum(v < 1), 1);
b = bar(ax, 1:6, v, 0.55, 'FaceColor', 'flat', 'EdgeColor', 'none'); b.CData = cl;
set(ax, 'XTick', 1:6, 'XTickLabel', lab); xlim(ax, [0.4 6.6]); ylim(ax, [0 3.6]);
ylabel(ax, 'DMM diode-test reading (V)'); yline(ax, 2.9, ':', 'Color', C('gray'));
for k = 1:6
    if v(k) < 1, txt = sprintf('%.3f V', v(k)); else, txt = 'OL'; end
    text(ax, k, v(k) + 0.12, txt, 'HorizontalAlignment', 'center', 'FontSize', 8.5, 'FontWeight', 'bold', 'Color', cl(k, :));
end
text(ax, 1.5, 2.0, {'base = the pin that conducts', 'to both others with the red', '(+) lead on it: an NPN', 'B-E reads a few mV above B-C', 'C-E: open in both directions'}, 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('dark'));
ttl(f, 'Q2.2  Identifying an NPN with a DMM diode test (1 mA, 3 V open circuit): six pin pairs');
footer(f, m); exportFig(f, cfg, 'q2_2');
end

% =========================================================================
%  Q2.3  Power NPN: beta falls at high collector current (SPICE model with IKF)
% =========================================================================
function q3(cfg)
m = newModel('q2_3_beta_vs_ic');
add(m, 'Q', spnpn(), 'IS', '1e-12', 'BF', '120', 'IKF', '1.2', 'ISE', '5e-11', 'NE', '1.6', 'VAF', '100', 'RE', '0.02', 'RB', '2', 'RC', '0.03');
add(m, 'Vb', lib('CV')); add(m, 'Vc', lib('V'), 'v0', '4');
iMeas(m, 'ib', 'Vb:L1', 'Q:L1'); w(m, 'Vb:R2', 'GND:L1');
iMeas(m, 'ic', 'Vc:L1', 'Q:R1'); w(m, 'Vc:R1', 'GND:L1'); w(m, 'Q:R3', 'GND:L1'); w(m, 'Q:R2', 'GND:L1');
drive(m, 'vb', 'Vb:R1', [0 0.45; 1 1.35], 'V');
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); ib = sig(o, 'ib'); ic = sig(o, 'ic');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ok = ic.y > 1e-4; I = ic.y(ok); B = ic.y(ok)./ib.y(ok);
bat = @(x) interp1(I, B, x);
[bm, km] = max(B);
fprintf('beta: 1 mA %.0f, 10 mA %.0f, 100 mA %.0f, peak %.0f at %.0f mA, 1 A %.0f, 3 A %.1f; IB for 3 A: %.0f mA\n', ...
    bat(1e-3), bat(1e-2), bat(0.1), bm, 1e3*I(km), bat(1), bat(3), 1e3*3/bat(3));
[f, ax] = newFig(1, 1.6);
plot(ax, I, B, 'Color', C('blue')); set(ax, 'XScale', 'log');
xlim(ax, [1e-3 5]); ylim(ax, [0 140]); ylabel(ax, '\beta = I_C / I_B  (V_{CE} = 4 V)'); xlabel(ax, 'collector current I_C (A)');
yline(ax, 25, '--', 'Color', C('red')); text(ax, 1.2e-3, 30, 'design value: datasheet minimum, \beta = 25 at 3 A', 'Color', C('red'), 'FontSize', 7.8);
mark(ax, I(km), bm, sprintf('peak \\beta = %.0f at %.0f mA', bm, 1e3*I(km)), -0.25, 0.08, C('blue'));
mark(ax, 1, bat(1), sprintf('1 A: \\beta = %.0f', bat(1)), -0.2, -0.2, C('orange'));
mark(ax, 3, bat(3), sprintf('3 A: \\beta = %.0f  ->  I_B = %.0f mA', bat(3), 1e3*3/bat(3)), -0.05, 0.3, C('red'));
mark(ax, 2e-3, bat(2e-3), sprintf('low current: \\beta = %.0f', bat(2e-3)), 0.04, -0.25, C('gray'));
ttl(f, 'Q2.3  Power NPN (SPICE model, I_{KF} = 1.2 A): current gain collapses at high collector current');
footer(f, m); exportFig(f, cfg, 'q2_3');
end

% =========================================================================
%  Q2.4  Wrong footprint: C and E swapped -> transistor runs in reverse-active mode
% =========================================================================
function q4(cfg)
m = newModel('q2_4_pinout_swap');
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1'); drive(m, 'vin', 'Vin:R1', [0 0; 1 3.3], 'V');
add(m, 'Vcc', lib('V'), 'v0', '5'); w(m, 'Vcc:R1', 'GND:L1');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k}; npn(m, ['Q' s], 'BF', '150', 'BR', '2');
    add(m, ['Rb' s], lib('R'), 'R', '1200'); add(m, ['Rl' s], lib('R'), 'R', '220');
    w(m, 'Vin:L1', ['Rb' s ':L1']); w(m, ['Rb' s ':R1'], ['Q' s ':L1']);
    if k == 1, cp = 'R1'; ep = 'R2'; else, cp = 'R2'; ep = 'R1'; end   % b: collector and emitter swapped
    iMeas(m, ['i' s], 'Vcc:L1', ['Rl' s ':L1']); w(m, ['Rl' s ':R1'], ['Q' s ':' cp]); w(m, ['Q' s ':' ep], 'GND:L1');
    vMeas(m, ['v' s], ['Q' s ':' cp], 'GND:L1');
end
vMeas(m, 'vi', 'Vin:L1', 'GND:L1');
setSim(m, 1, 'MaxStep', '2e-3');
o = sim(m); t0 = 0.005; vi = cut(sig(o, 'vi'), t0); ia = cut(sig(o, 'ia'), t0); ib = cut(sig(o, 'ib'), t0); va = cut(sig(o, 'va'), t0); vb = cut(sig(o, 'vb'), t0);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ibase = (3.3 - 0.7)/1200;
fprintf('at 3.3 V in: correct %.2f mA (Vce %.3f V), swapped %.2f mA (Vce %.2f V), IB ~ %.2f mA, reverse beta %.2f\n', ...
    1e3*ia.y(end), va.y(end), 1e3*ib.y(end), vb.y(end), 1e3*ibase, ib.y(end)/ibase);
[f, ax] = newFig(2, [1.2 0.9]);
plot(ax(1), vi.y, 1e3*ia.y, 'Color', C('blue')); plot(ax(1), vi.y, 1e3*ib.y, 'Color', C('red'));
xlim(ax(1), [0 3.3]); ylim(ax(1), [0 26]); ylabel(ax(1), 'load current (mA)');
legend(ax(1), {'correct pinout (normal, \beta_F = 150)', 'C and E swapped (reverse mode, \beta_R = 2)'}, 'Location', 'east', 'Box', 'off');
mark(ax(1), 3.3, 1e3*ia.y(end), sprintf('%.1f mA: saturated, load fully on', 1e3*ia.y(end)), -0.05, -0.15, C('blue'));
mark(ax(1), 3.3, 1e3*ib.y(end), sprintf('%.1f mA: only \\beta_R \\times I_B, load dim', 1e3*ib.y(end)), -0.05, 0.25, C('red'));
plot(ax(2), vi.y, va.y, 'Color', C('blue')); plot(ax(2), vi.y, vb.y, 'Color', C('red'));
xlim(ax(2), [0 3.3]); ylim(ax(2), [0 5.5]); ylabel(ax(2), 'V across transistor (V)'); xlabel(ax(2), 'logic input (V), 1.2 k\Omega base resistor');
mark(ax(2), 3.3, vb.y(end), sprintf('swapped: %.2f V across the part', vb.y(end)), -0.05, 0.28, C('red'));
ttl(f, 'Q2.4  BC547 (CBE) on a 2N3904 (EBC) footprint: collector and emitter swapped, 5 V / 220 \Omega load');
footer(f, m); exportFig(f, cfg, 'q2_4');
end

% =========================================================================
%  Q2.5  Base-resistor (fixed IB) bias: the collector voltage follows the beta spread
% =========================================================================
function q5(cfg)
m = newModel('q2_5_beta_spread');
add(m, 'Vcc', lib('V'), 'v0', '15'); w(m, 'Vcc:R1', 'GND:L1');
% A: fixed base current 15 V / 1.43 M  ->  10 uA
npn(m, 'Qa', 'BF', '100', 'VAF', '1e4');
add(m, 'Rba', lib('R'), 'R', '1.43e6'); add(m, 'Rca', lib('R'), 'R', '7500');
w(m, 'Vcc:L1', 'Rba:L1'); w(m, 'Rba:R1', 'Qa:L1'); w(m, 'Vcc:L1', 'Rca:L1'); w(m, 'Rca:R1', 'Qa:R1'); w(m, 'Qa:R2', 'GND:L1');
% B: divider + emitter resistor (VB = 1.6 V, RE = 1 k -> 1 mA)
npn(m, 'Qb', 'BF', '100', 'VAF', '1e4');
add(m, 'R1b', lib('R'), 'R', '82e3'); add(m, 'R2b', lib('R'), 'R', '10e3'); add(m, 'Rcb', lib('R'), 'R', '7500'); add(m, 'Reb', lib('R'), 'R', '1000');
w(m, 'Vcc:L1', 'R1b:L1'); w(m, 'R1b:R1', 'Qb:L1'); w(m, 'R2b:L1', 'Qb:L1'); w(m, 'R2b:R1', 'GND:L1');
w(m, 'Vcc:L1', 'Rcb:L1'); w(m, 'Rcb:R1', 'Qb:R1'); w(m, 'Qb:R2', 'Reb:L1'); w(m, 'Reb:R1', 'GND:L1');
vMeas(m, 'vca', 'Qa:R1', 'GND:L1'); vMeas(m, 'vcb', 'Qb:R1', 'GND:L1');
setSim(m, 1e-3, 'MaxStep', '1e-5');
bv = [50 75 100 150 200 250 300]; va = bv; vb = bv;
for k = 1:numel(bv)
    set_param([m '/Qa'], 'BF', num2str(bv(k))); set_param([m '/Qb'], 'BF', num2str(bv(k)));
    o = sim(m); a = sig(o, 'vca'); b = sig(o, 'vcb'); va(k) = a.y(end); vb(k) = b.y(end);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('beta: %s\n VC fixed-IB: %s\n VC divider+RE: %s\n', sprintf('%6d', bv), sprintf('%6.2f', va), sprintf('%6.2f', vb));
[f, ax] = newFig(1, 1.6);
plot(ax, bv, va, '-o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4);
plot(ax, bv, vb, '-o', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 4);
patch(ax, [50 300 300 50], [0 0 0.5 0.5], C('red'), 'FaceAlpha', 0.08, 'EdgeColor', 'none');
text(ax, 255, 0.85, 'saturated', 'Color', C('red'), 'FontSize', 7.8);
xlim(ax, [40 310]); ylim(ax, [0 15]); ylabel(ax, 'quiescent collector voltage V_C (V)'); xlabel(ax, 'transistor \beta (same part number, production spread)');
legend(ax, {'fixed base current: 1.43 M\Omega from +15 V', 'divider (82 k/10 k) + 1 k\Omega emitter resistor'}, 'Location', 'northeast', 'Box', 'off');
mark(ax, 50, va(1), sprintf('\\beta = 50: V_C = %.1f V', va(1)), 0.06, 0.03, C('red'));
mark(ax, 100, va(3), sprintf('\\beta = 100: V_C = %.1f V (design)', va(3)), 0.06, -0.12, C('red'));
mark(ax, 200, va(5), sprintf('\\beta = 200: V_C = %.2f V', va(5)), 0.02, 0.2, C('red'));
mark(ax, 300, vb(end), sprintf('%.1f-%.1f V over \\beta = 50-300', min(vb), max(vb)), -0.05, 0.2, C('blue'));
ttl(f, 'Q2.5  CE stage (R_C = 7.5 k\Omega, 15 V): fixed-I_B bias follows \beta, V_B + R_E bias does not');
footer(f, m); exportFig(f, cfg, 'q2_5');
end

% =========================================================================
%  Q2.6  LED driver from 3.3 V logic (10 k base, 330 ohm, LED): how much beta is needed
% =========================================================================
function q6(cfg)
m = newModel('q2_6_led_switch');
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1'); drive(m, 'vin', 'Vin:R1', [0 0; 1 3.3], 'V');
add(m, 'Vcc', lib('V'), 'v0', '3.3'); w(m, 'Vcc:R1', 'GND:L1');
bv = {'100', '25', '10'}; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k}; npn(m, ['Q' s], 'BF', bv{k});
    add(m, ['Rb' s], lib('R'), 'R', '10e3'); add(m, ['Rc' s], lib('R'), 'R', '330');
    add(m, ['D' s], lib('D'), 'Vf', '1.85', 'Ron', '8', 'Goff', '1e-9');
    if k == 1, iMeas(m, 'ibase', 'Vin:L1', 'Rba:L1'); else, w(m, 'Vin:L1', ['Rb' s ':L1']); end
    w(m, ['Rb' s ':R1'], ['Q' s ':L1']);
    iMeas(m, ['i' s], 'Vcc:L1', ['Rc' s ':L1']); w(m, ['Rc' s ':R1'], ['D' s ':L1']); w(m, ['D' s ':R1'], ['Q' s ':R1']); w(m, ['Q' s ':R2'], 'GND:L1');
    vMeas(m, ['v' s], ['Q' s ':R1'], 'GND:L1');
end
vMeas(m, 'vi', 'Vin:L1', 'GND:L1');
setSim(m, 1, 'MaxStep', '2e-3');
o = sim(m); t0 = 0.005; vi = cut(sig(o, 'vi'), t0); I = {cut(sig(o, 'ia'), t0), cut(sig(o, 'ib'), t0), cut(sig(o, 'ic'), t0)}; V = {cut(sig(o, 'va'), t0), cut(sig(o, 'vb'), t0), cut(sig(o, 'vc'), t0)};
ibs = sig(o, 'ibase');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('at 3.3 V: IB %.3f mA; LED current beta100 %.2f mA (Vce %.3f), beta25 %.2f mA (Vce %.3f), beta10 %.2f mA (Vce %.2f); min beta needed %.1f\n', ...
    1e3*ibs.y(end), 1e3*I{1}.y(end), V{1}.y(end), 1e3*I{2}.y(end), V{2}.y(end), 1e3*I{3}.y(end), V{3}.y(end), I{1}.y(end)/ibs.y(end));
[f, ax] = newFig(2, [1.2 0.9]);
cols = {C('blue'), C('green'), C('red')};
on = vi.y > 0.4; for k = 1:3, plot(ax(1), vi.y, 1e3*I{k}.y, 'Color', cols{k}); plot(ax(2), vi.y(on), V{k}.y(on), 'Color', cols{k}); end
xlim(ax(1), [0 3.3]); ylim(ax(1), [0 5]); ylabel(ax(1), 'LED current (mA)');
legend(ax(1), {'\beta = 100 (typical 2N3904)', '\beta = 25 (conservative minimum)', '\beta = 10 (not enough)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 3.3, 1e3*I{1}.y(end), sprintf('%.2f mA, set by the 330 \\Omega', 1e3*I{1}.y(end)), -0.05, -0.22, C('blue'));
mark(ax(1), 3.3, 1e3*I{3}.y(end), sprintf('\\beta = 10: %.2f mA, not saturated', 1e3*I{3}.y(end)), -0.05, -0.3, C('red'));
xlim(ax(2), [0 3.3]); ylim(ax(2), [0 1.6]); ylabel(ax(2), 'V_{CE} (V)'); xlabel(ax(2), 'logic input (V)');
mark(ax(2), 3.3, V{1}.y(end), sprintf('saturated: V_{CE} = %.0f mV', 1e3*V{1}.y(end)), -0.35, 0.35, C('blue'));
mark(ax(2), 3.3, V{3}.y(end), sprintf('\\beta = 10: V_{CE} = %.2f V', V{3}.y(end)), -0.05, 0.42, C('red'));
ttl(f, 'Q2.6  LED switch from a 3.3 V logic output: 10 k\Omega base resistor, 330 \Omega, LED V_f \approx 1.9 V');
footer(f, m); exportFig(f, cfg, 'q2_6');
end

% =========================================================================
%  Q2.7  12 V / 12 W lamp: cold-filament inrush pulls the switch out of saturation
% =========================================================================
function q7(cfg)
m = newModel('q2_7_lamp_inrush'); T = 1.0;
add(m, 'Vcc', lib('V'), 'v0', '12'); w(m, 'Vcc:R1', 'GND:L1');
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1'); drive(m, 'vin', 'Vin:R1', [0 0; 0.02 0; 0.02001 5; T 5], 'V');
npn(m, 'Q', 'BF', '40', 'IS', '1e-12', 'RC', '0.05', 'RB', '0.5', 'VAF', '200');
add(m, 'Rb', lib('R'), 'R', '86'); w(m, 'Vin:L1', 'Rb:L1'); w(m, 'Rb:R1', 'Q:L1'); w(m, 'Q:R2', 'GND:L1');
add(m, 'Lamp', lib('VR'));
iMeas(m, 'i', 'Vcc:L1', 'Lamp:L2'); w(m, 'Lamp:R1', 'Q:R1');
vMeas(m, 'vce', 'Q:R1', 'GND:L1'); vMeas(m, 'vl', 'Lamp:L2', 'Q:R1');
% filament temperature rise th (K): Cth dth/dt = P - th/Rth;  R = 1.2 ohm * (1 + 0.0045 th)
add(m, 'Pm', 'simulink/Math Operations/Product'); add_line(m, 'PS2S_i/1', 'Pm/1'); add_line(m, 'PS2S_vl/1', 'Pm/2');
add(m, 'Sub', 'simulink/Math Operations/Sum', 'Inputs', '+-'); add_line(m, 'Pm/1', 'Sub/1');
add(m, 'Gc', 'simulink/Math Operations/Gain', 'Gain', '1/0.0063'); add_line(m, 'Sub/1', 'Gc/1');
add(m, 'Int', 'simulink/Continuous/Integrator'); add_line(m, 'Gc/1', 'Int/1');
add(m, 'Gl', 'simulink/Math Operations/Gain', 'Gain', '1/167'); add_line(m, 'Int/1', 'Gl/1'); add_line(m, 'Gl/1', 'Sub/2');
add(m, 'Gr', 'simulink/Math Operations/Gain', 'Gain', '1.2*0.0045'); add_line(m, 'Int/1', 'Gr/1');
add(m, 'Bias', 'simulink/Math Operations/Bias', 'Bias', '1.2'); add_line(m, 'Gr/1', 'Bias/1');
add(m, 'S2PS_R', 'nesl_utility/Simulink-PS Converter', 'Unit', 'Ohm'); add_line(m, 'Bias/1', 'S2PS_R/1'); w(m, 'S2PS_R:R1', 'Lamp:L1');
setSim(m, T, 'MaxStep', '1e-4');
rb = [86 18]; r = struct();
for k = 1:2
    set_param([m '/Rb'], 'R', num2str(rb(k)));
    o = sim(m); r(k).i = sig(o, 'i'); r(k).v = sig(o, 'vce');
    ok = r(k).i.t > 2e-3; r(k).i.t = r(k).i.t(ok); r(k).i.y = r(k).i.y(ok); r(k).v.t = r(k).v.t(ok); r(k).v.y = r(k).v.y(ok);
    r(k).p = r(k).i.y.*r(k).v.y; r(k).E = trapz(r(k).i.t, r(k).p);
    [r(k).pk, kk] = max(r(k).p); r(k).tpk = r(k).i.t(kk); r(k).imax = max(r(k).i.y);
    r(k).t2 = r(k).i.t(find(r(k).v.y < 1 & r(k).i.t > 0.021, 1)) - 0.02;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2
    fprintf('Rb %d: IB %.0f mA, I peak %.2f A, P peak %.1f W at %.1f ms, energy %.0f mJ, saturated after %.0f ms, final I %.3f A, Vce %.3f V\n', rb(k), ...
        1e3*(5 - 0.8)/rb(k), r(k).imax, r(k).pk, 1e3*(r(k).tpk - 0.02), 1e3*r(k).E, 1e3*r(k).t2, r(k).i.y(end), r(k).v.y(end));
end
[f, ax] = newFig(3, [1 0.8 0.9]); x = @(s) 1e3*(s.t - 0.02);
cols = {C('red'), C('blue')};
for k = 1:2
    plot(ax(1), x(r(k).i), r(k).i.y, 'Color', cols{k}); plot(ax(2), x(r(k).v), r(k).v.y, 'Color', cols{k});
    plot(ax(3), x(r(k).i), r(k).p, 'Color', cols{k});
end
for a = ax, xlim(a, [-20 900]); end
ylim(ax(1), [0 11]); ylabel(ax(1), 'lamp current (A)');
legend(ax(1), {sprintf('I_B = %.0f mA (forced \\beta 20 at the hot 1 A)', 1e3*4.2/86), sprintf('I_B = %.0f mA (enough for the cold inrush)', 1e3*4.2/18)}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 50, interp1(r(1).i.t, r(1).i.y, 0.07), sprintf('limited to \\beta I_B \\approx %.1f A for %.0f ms', r(1).imax, 1e3*r(1).t2), 0.05, 0.25, C('red'));
mark(ax(1), 0.3, r(2).imax, sprintf('%.1f A cold inrush', r(2).imax), 0.06, -0.05, C('blue'));
ylim(ax(2), [0 12.5]); ylabel(ax(2), 'V_{CE} (V)');
mark(ax(2), 100, interp1(r(1).v.t, r(1).v.y, 0.12), sprintf('out of saturation: V_{CE} = %.1f V', interp1(r(1).v.t, r(1).v.y, 0.12)), 0.06, -0.05, C('red'));
ylim(ax(3), [0 max(r(1).pk, r(2).pk)*1.25]); ylabel(ax(3), 'P_{transistor} (W)'); xlabel(ax(3), 'time after turn-on (ms)');
mark(ax(3), 1e3*(r(1).tpk - 0.02), r(1).pk, sprintf('%.0f W peak, %.0f mJ', r(1).pk, 1e3*r(1).E), 0.06, -0.08, C('red'));
mark(ax(3), 1e3*(r(2).tpk - 0.02), r(2).pk, sprintf('%.1f W peak, %.0f mJ', r(2).pk, 1e3*r(2).E), 0.1, 0.1, C('blue'));
ttl(f, 'Q2.7  Switching a 12 V, 12 W lamp (cold filament 1.2 \Omega, hot 12 \Omega) with a \beta = 40 power NPN');
footer(f, m); exportFig(f, cfg, 'q2_7');
end

% =========================================================================
%  Q2.8  Saturated switch storage time at 100 kHz: plain, speed-up capacitor, Baker clamp
% =========================================================================
function q8(cfg)
m = newModel('q2_8_storage_time'); T = 30e-6;
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
t = [0 2e-6 2.01e-6 7e-6 7.01e-6 T]; drive(m, 'vin', 'Vin:R1', [t' [0 0 5 5 0 0]'], 'V');
add(m, 'Vcc', lib('V'), 'v0', '5'); w(m, 'Vcc:R1', 'GND:L1');
nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k}; npn(m, ['Q' s], 'BF', '150', 'TF', '0.0004', 'TR', '0.25', 'C_BC', '4', 'C_BE', '8');
    add(m, ['Rb' s], lib('R'), 'R', '4700'); add(m, ['Rc' s], lib('R'), 'R', '1000');
    w(m, 'Vin:L1', ['Rb' s ':L1']); w(m, ['Rb' s ':R1'], ['Q' s ':L1']);
    w(m, 'Vcc:L1', ['Rc' s ':L1']); w(m, ['Rc' s ':R1'], ['Q' s ':R1']); w(m, ['Q' s ':R2'], 'GND:L1');
    vMeas(m, ['v' s], ['Q' s ':R1'], 'GND:L1');
end
add(m, 'Cb', lib('C'), 'c', '100e-12', 'c_unit', 'F'); w(m, 'Cb:L1', 'Rbb:L1'); w(m, 'Cb:R1', 'Rbb:R1');
add(m, 'Ds', lib('D'), 'Vf', '0.3', 'Ron', '1', 'Goff', '1e-9'); w(m, 'Ds:L1', 'Qc:L1'); w(m, 'Ds:R1', 'Qc:R1');
vMeas(m, 'vi', 'Vin:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-9');
o = sim(m); vi = sig(o, 'vi'); V = {sig(o, 'va'), sig(o, 'vb'), sig(o, 'vc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
td = zeros(1, 3); ton = td; vs = td;
for k = 1:3
    s = V{k}; td(k) = s.t(find(s.t > 7.01e-6 & s.y > 2.5, 1)) - 7.01e-6;
    ton(k) = s.t(find(s.t > 2.01e-6 & s.y < 2.5, 1)) - 2.01e-6; vs(k) = interp1(s.t, s.y, 6e-6);
end
fprintf('turn-on delay (ns): %s; turn-off delay to 50%% (ns): %s; VCE(on) (V): %s\n', sprintf('%.0f ', 1e9*ton), sprintf('%.0f ', 1e9*td), sprintf('%.3f ', vs));
[f, ax] = newFig(2, [0.6 1.4]); x = @(s) 1e6*s.t;
plot(ax(1), x(vi), vi.y, 'Color', C('dark')); xlim(ax(1), [1 10]); ylim(ax(1), [-0.5 6]); ylabel(ax(1), 'input (V)');
cols = {C('red'), C('blue'), C('green')};
for k = 1:3, plot(ax(2), x(V{k}), V{k}.y, 'Color', cols{k}); end
xlim(ax(2), [1 10]); ylim(ax(2), [-0.3 6.3]); ylabel(ax(2), 'collector (V)'); xlabel(ax(2), 'time (µs)');
xline(ax(2), 7.01, ':', 'Color', C('gray'));
legend(ax(2), {'4.7 k\Omega base resistor only', '+ 100 pF speed-up capacitor', '+ Schottky (Baker) clamp B-C'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(2), 7.01 + 1e6*td(1), 2.5, sprintf('storage delay %.0f ns', 1e9*td(1)), 0.1, 0.12, C('red'));
mark(ax(2), 7.01 + 1e6*td(2), 2.5, sprintf('%.0f ns', 1e9*td(2)), -0.05, 0.3, C('blue'));
mark(ax(2), 7.01 + 1e6*td(3), 2.5, sprintf('%.0f ns', 1e9*td(3)), -0.08, 0.1, C('green'));
mark(ax(2), 5, vs(3), sprintf('clamped: V_{CE} = %.2f V', vs(3)), -0.1, 0.25, C('green'));
ttl(f, 'Q2.8  Saturated NPN switch (5 V, 1 k\Omega load): input falls at 7 µs, the collector waits for stored charge');
footer(f, m); exportFig(f, cfg, 'q2_8');
end

% =========================================================================
%  Q2.9  High-side PNP load switch into 47 uF: inrush = beta x IB, and the shared rail dips
% =========================================================================
function q9(cfg)
m = newModel('q2_9_pnp_load_switch'); T = 8e-3;
add(m, 'Vs', lib('V'), 'v0', '5'); w(m, 'Vs:R1', 'GND:L1');
add(m, 'Rs', lib('R'), 'R', '0.5'); w(m, 'Vs:L1', 'Rs:L1');
add(m, 'Rmcu', lib('R'), 'R', '100'); w(m, 'Rs:R1', 'Rmcu:L1'); w(m, 'Rmcu:R1', 'GND:L1');
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1'); drive(m, 'vin', 'Vin:R1', [0 0; 1e-3 0; 1.001e-3 3.3; T 3.3], 'V');
pnp(m, 'Q3', 'BF', '120', 'IS', '1e-13', 'RC', '0.1', 'VAF', '100');
npn(m, 'Q2', 'BF', '100');
add(m, 'R1', lib('R'), 'R', '10e3'); add(m, 'R2', lib('R'), 'R', '220'); add(m, 'R3', lib('R'), 'R', '10e3');
w(m, 'Vin:L1', 'R1:L1'); w(m, 'R1:R1', 'Q2:L1'); w(m, 'Q2:R2', 'GND:L1');
w(m, 'Rs:R1', 'Q3:R1'); w(m, 'R3:L1', 'Q3:R1'); w(m, 'R3:R1', 'Q3:L1'); w(m, 'Q3:L1', 'R2:L1'); w(m, 'R2:R1', 'Q2:R1');
add(m, 'Cl', lib('C'), 'c', '47e-6', 'c_unit', 'F', 'r', '0.05', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Rl', lib('R'), 'R', '50');
iMeas(m, 'il', 'Q3:R2', 'Cl:L1'); w(m, 'Cl:R1', 'GND:L1'); w(m, 'Cl:L1', 'Rl:L1'); w(m, 'Rl:R1', 'GND:L1');
vMeas(m, 'rail', 'Rs:R1', 'GND:L1'); vMeas(m, 'vo', 'Cl:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-6');
r2 = [220 3300]; r = struct();
for k = 1:2
    set_param([m '/R2'], 'R', num2str(r2(k)));
    o = sim(m); r(k).il = sig(o, 'il'); r(k).rail = sig(o, 'rail'); r(k).vo = sig(o, 'vo');
    r(k).ipk = max(r(k).il.y(r(k).il.t > 0.9e-3)); r(k).dip = min(r(k).rail.y(r(k).rail.t > 0.9e-3));
    r(k).t90 = r(k).vo.t(find(r(k).vo.y > 0.9*r(k).vo.y(end), 1)) - 1e-3;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2, fprintf('R2 %d: inrush %.2f A, rail min %.3f V, load 90%% after %.2f ms, final %.3f V\n', r2(k), r(k).ipk, r(k).dip, 1e3*r(k).t90, r(k).vo.y(end)); end
[f, ax] = newFig(2, [1 1]); x = @(s) 1e3*(s.t - 1e-3); cols = {C('red'), C('blue')};
for k = 1:2, plot(ax(1), x(r(k).il), r(k).il.y, 'Color', cols{k}); plot(ax(2), x(r(k).rail), r(k).rail.y, 'Color', cols{k}); end
xlim(ax(1), [-0.3 5]); ylim(ax(1), [0 1.25*r(1).ipk]); ylabel(ax(1), 'load inrush (A)');
legend(ax(1), {'R2 = 220 \Omega (I_B \approx 19 mA)', 'R2 = 3.3 k\Omega (I_B \approx 1.1 mA)'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 1e3*(r(1).il.t(find(r(1).il.y == r(1).ipk & r(1).il.t > 0.9e-3, 1)) - 1e-3), r(1).ipk, sprintf('%.2f A \\approx \\beta I_B', r(1).ipk), 0.05, -0.05, C('red'));
mark(ax(1), 1.5, interp1(r(2).il.t, r(2).il.y, 2.5e-3), sprintf('%.2f A, charges 47 µF in %.1f ms', r(2).ipk, 1e3*r(2).t90), 0.04, 0.3, C('blue'));
xlim(ax(2), [-0.3 5]); ylim(ax(2), [3.9 5.05]); ylabel(ax(2), 'shared 5 V rail (V)'); xlabel(ax(2), 'time after the enable input goes high (ms)');
yline(ax(2), 4.5, '--', 'Color', C('gray')); text(ax(2), 3.2, 4.45, 'MCU brown-out 4.5 V', 'Color', C('gray'), 'FontSize', 7.8);
mark(ax(2), 1e3*(r(1).rail.t(find(r(1).rail.y == r(1).dip, 1)) - 1e-3), r(1).dip, sprintf('dips to %.2f V', r(1).dip), 0.05, 0.05, C('red'));
mark(ax(2), 1, interp1(r(2).rail.t, r(2).rail.y, 2e-3), sprintf('%.2f V', r(2).dip), 0.05, -0.25, C('blue'));
ttl(f, 'Q2.9  PNP high-side switch (5 V, 0.5 \Omega source) turning on a board with 47 µF + 50 \Omega');
footer(f, m); exportFig(f, cfg, 'q2_9');
end

% =========================================================================
%  Q2.10  Two-transistor emitter-coupled Schmitt trigger (1 k, 1 k, 20 ohm, +5 V)
% =========================================================================
function q10(cfg)
m = newModel('q2_10_schmitt'); T = 2;
add(m, 'Vcc', lib('V'), 'v0', '5'); w(m, 'Vcc:R1', 'GND:L1');
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
t = linspace(0, T, 801)'; drive(m, 'vin', 'Vin:R1', [t 1.5*(1 - abs(1 - t))], 'V');
npn(m, 'Q4', 'BF', '100'); npn(m, 'Q5', 'BF', '100');
add(m, 'Rin', lib('R'), 'R', '100'); add(m, 'R7', lib('R'), 'R', '1000'); add(m, 'R8', lib('R'), 'R', '1000'); add(m, 'R9', lib('R'), 'R', '20');
add(m, 'R6', lib('R'), 'R', '25e3');
w(m, 'Vin:L1', 'Rin:L1'); w(m, 'Rin:R1', 'Q4:L1');
w(m, 'Vcc:L1', 'R7:L1'); w(m, 'R7:R1', 'Q4:R1'); w(m, 'Q4:R1', 'Q5:L1'); w(m, 'R6:L1', 'Q5:L1'); w(m, 'R6:R1', 'GND:L1');
w(m, 'Vcc:L1', 'R8:L1'); w(m, 'R8:R1', 'Q5:R1');
w(m, 'Q4:R2', 'R9:L1'); w(m, 'Q5:R2', 'R9:L1'); w(m, 'R9:R1', 'GND:L1');
vMeas(m, 'vi', 'Vin:L1', 'GND:L1'); vMeas(m, 'vo', 'Q5:R1', 'GND:L1'); vMeas(m, 've', 'R9:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-4');
o = sim(m); vi = cut(sig(o, 'vi'), 0.01); vo = cut(sig(o, 'vo'), 0.01); ve = cut(sig(o, 've'), 0.01);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
up = vi.t < 1; dn = ~up;
kup = find(up & vo.y > 2.5, 1); kdn = find(dn & vo.y < 2.5, 1);
vth_up = vi.y(kup); vth_dn = vi.y(kdn);
fprintf('output goes high at Vin = %.3f V (rising), low at %.3f V (falling); hysteresis %.0f mV; VE high/low states %.0f / %.0f mV\n', ...
    vth_up, vth_dn, 1e3*(vth_up - vth_dn), 1e3*interp1(ve.t, ve.y, 0.2), 1e3*interp1(ve.t, ve.y, 1.0));
[f, ax] = newFig(2, [1 1.1]);
plot(ax(1), vi.t, vi.y, 'Color', C('dark')); plot(ax(1), vo.t, vo.y/5, 'Color', C('blue'));
yline(ax(1), vth_up, ':', 'Color', C('red')); yline(ax(1), vth_dn, ':', 'Color', C('green'));
xlim(ax(1), [0 2]); ylim(ax(1), [0 1.65]); ylabel(ax(1), 'V'); xlabel(ax(1), 'time (s): slow triangle input');
legend(ax(1), {'input', 'output / 5'}, 'Location', 'northeast', 'Box', 'off');
plot(ax(2), vi.y(up), vo.y(up), 'Color', C('red')); plot(ax(2), vi.y(dn), vo.y(dn), '--', 'Color', C('green'));
xlim(ax(2), [0.4 1.1]); ylim(ax(2), [-0.3 5.6]); ylabel(ax(2), 'output (V)'); xlabel(ax(2), 'input (V)');
mark(ax(2), vth_up, 2.5, sprintf('rising input: switches at %.0f mV', 1e3*vth_up), 0.06, 0.25, C('red'));
mark(ax(2), vth_dn, 2.5, sprintf('falling input: switches back at %.0f mV', 1e3*vth_dn), -0.06, -0.25, C('green'));
ttl(f, 'Q2.10  Emitter-coupled Schmitt trigger (R_7 = R_8 = 1 k\Omega, R_9 = 20 \Omega, +5 V): two thresholds');
footer(f, m); exportFig(f, cfg, 'q2_10');
end

% =========================================================================
%  Q2.11  10 k source into a 1 k load: direct vs through an emitter follower (+-10 V, RE 4.7 k)
% =========================================================================
function q11(cfg)
m = newModel('q2_11_follower_buffer'); T = 4e-3;
add(m, 'Vs', lib('CV')); w0(m, 'Vs:R2', 'GND:L1');
t = linspace(0, T, 4001)'; drive(m, 'vs', 'Vs:R1', [t sin(2*pi*1e3*t)], 'V');
add(m, 'Vp', lib('V'), 'v0', '10'); add(m, 'Vn', lib('V'), 'v0', '10');
w0(m, 'Vp:R1', 'GND:L1'); w0(m, 'Vn:L1', 'GND:L1');
add(m, 'Rsa', lib('R'), 'R', '10e3'); add(m, 'RLa', lib('R'), 'R', '1000');
w0(m, 'Vs:L1', 'Rsa:L1'); w0(m, 'Rsa:R1', 'RLa:L1'); w0(m, 'RLa:R1', 'GND:L1');
npn(m, 'Q', 'BF', '100');
add(m, 'Rsb', lib('R'), 'R', '10e3'); add(m, 'RE', lib('R'), 'R', '4700'); add(m, 'RLb', lib('R'), 'R', '1000');
w0(m, 'Vs:L1', 'Rsb:L1'); w0(m, 'Rsb:R1', 'Q:L1'); w0(m, 'Vp:L1', 'Q:R1');
w0(m, 'Q:R2', 'RE:L1'); w0(m, 'RE:R1', 'Vn:R1'); w0(m, 'Q:R2', 'RLb:L1'); w0(m, 'RLb:R1', 'GND:L1');
vM(m, 'vi', 'Vs:L1', 'GND:L1'); vM(m, 'va', 'RLa:L1', 'GND:L1'); vM(m, 'vb', 'RLb:L1', 'GND:L1'); vM(m, 'vbase', 'Rsb:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-6');
o = sim(m); vi = cut(sig(o, 'vi'), 1e-3); va = cut(sig(o, 'va'), 1e-3); vb = cut(sig(o, 'vb'), 1e-3); vB = cut(sig(o, 'vbase'), 1e-3);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
pp = @(s) max(s.y) - min(s.y);
ga = pp(va)/pp(vi); gb = pp(vb)/pp(vi); gB = pp(vB)/pp(vi);
fprintf('gain direct %.3f, follower %.3f (base %.3f); out DC %.3f V; IE ~ %.2f mA\n', ga, gb, gB, mean(vb.y), 1e3*((mean(vb.y) + 10)/4700 + mean(vb.y)/1000));
[f, ax] = newFig(1, 1.6); x = @(s) 1e3*s.t;
plot(ax, x(vi), vi.y, ':', 'Color', C('dark')); plot(ax, x(va), va.y, 'Color', C('red')); plot(ax, x(vb), vb.y - mean(vb.y), 'Color', C('blue'));
xlim(ax, [1 4]); ylim(ax, [-1.3 1.6]); ylabel(ax, 'V (follower output: ac part)'); xlabel(ax, 'time (ms)');
legend(ax, {'source EMF, 1 V peak (10 k\Omega internal)', '1 k\Omega load connected directly', '1 k\Omega load driven by the emitter follower'}, 'Location', 'north', 'Orientation', 'horizontal', 'NumColumns', 2, 'Box', 'off');
mark(ax, 1.25, max(va.y), sprintf('direct: gain %.3f (1k/11k)', ga), 0.03, 0.12, C('red'));
mark(ax, 3.25, max(vb.y - mean(vb.y)), sprintf('follower: gain %.2f', gb), 0.03, -0.12, C('blue'));
ttl(f, 'Q2.11  A 10 k\Omega source driving a 1 k\Omega load: direct, and through an emitter follower (\beta = 100)');
footer(f, m); exportFig(f, cfg, 'q2_11');
end

% =========================================================================
%  Q2.12  NPN follower, +-10 V, RE = 1 k, load 1 k to ground: clips at -5 V on negative swings
% =========================================================================
function q12(cfg)
m = newModel('q2_12_follower_clipping'); T = 3e-3;
add(m, 'Vs', lib('CV')); w0(m, 'Vs:R2', 'GND:L1');
t = linspace(0, T, 3001)'; drive(m, 'vs', 'Vs:R1', [t 10*sin(2*pi*1e3*t)], 'V');
add(m, 'Vp', lib('V'), 'v0', '10'); add(m, 'Vn', lib('V'), 'v0', '10'); w0(m, 'Vp:R1', 'GND:L1'); w0(m, 'Vn:L1', 'GND:L1');
npn(m, 'Q', 'BF', '100'); add(m, 'Rb', lib('R'), 'R', '100'); add(m, 'RE', lib('R'), 'R', '1000'); add(m, 'RL', lib('R'), 'R', '1000');
w0(m, 'Vs:L1', 'Rb:L1'); w0(m, 'Rb:R1', 'Q:L1'); w0(m, 'Vp:L1', 'Q:R1'); w0(m, 'Q:R2', 'RE:L1'); w0(m, 'RE:R1', 'Vn:R1');
w0(m, 'Q:R2', 'RL:L1'); w0(m, 'RL:R1', 'GND:L1');
vM(m, 'vi', 'Vs:L1', 'GND:L1'); vM(m, 'vo', 'RL:L1', 'GND:L1'); vM(m, 'vbe', 'Q:L1', 'Q:R2');
setSim(m, T, 'MaxStep', '2e-6');
o = sim(m); vi = cut(sig(o, 'vi'), 1e-3); vo = cut(sig(o, 'vo'), 1e-3); vbe = cut(sig(o, 'vbe'), 1e-3);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
kc = find(vo.y < -4.9, 1);
fprintf('out max %.2f V, min %.3f V; clipping starts at input %.2f V; min VBE %.2f V\n', max(vo.y), min(vo.y), vi.y(kc), min(vbe.y));
[f, ax] = newFig(2, [1.4 0.6]); x = @(s) 1e3*s.t;
plot(ax(1), x(vi), vi.y, ':', 'Color', C('dark')); plot(ax(1), x(vo), vo.y, 'Color', C('blue'));
xlim(ax(1), [1 3]); ylim(ax(1), [-11 16]); ylabel(ax(1), 'V');
legend(ax(1), {'input, 10 V peak', 'output (emitter, 1 k\Omega load)'}, 'Location', 'northwest', 'Orientation', 'horizontal', 'Box', 'off');
[mx, k1] = max(vo.y); mark(ax(1), 1e3*vo.t(k1), mx, sprintf('+%.2f V: the transistor sources the load current', mx), 0.04, 0.1, C('blue'));
[mn, k2] = min(vo.y); mark(ax(1), 1e3*vo.t(k2), mn, sprintf('flat at %.2f V: transistor off, R_E and R_L form a divider', mn), 0.04, 0.12, C('red'));
plot(ax(2), x(vbe), vbe.y, 'Color', C('orange')); xlim(ax(2), [1 3]); ylim(ax(2), [-6 1.5]); ylabel(ax(2), 'V_{BE} (V)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 1e3*vbe.t(find(vbe.y == min(vbe.y), 1)), min(vbe.y), sprintf('B-E reverse biased by %.1f V', -min(vbe.y)), 0.04, 0.3, C('orange'));
ttl(f, 'Q2.12  NPN follower on \pm10 V (R_E = 1 k\Omega to -10 V, 1 k\Omega load): it can source but not sink');
footer(f, m); exportFig(f, cfg, 'q2_12');
end

% =========================================================================
%  Q2.13  +10 V, 0-100 mA from 20 V: plain zener (91 ohm) vs zener + emitter follower (1.3 k)
% =========================================================================
function q13(cfg)
m = newModel('q2_13_zener_follower'); T = 1;
add(m, 'Vin', lib('V'), 'v0', '20'); w0(m, 'Vin:R1', 'GND:L1');
add(m, 'Ra', lib('R'), 'R', '91'); add(m, 'Da', lib('D'), 'Vf', '9.95', 'Ron', '5', 'Goff', '1e-9');
iM(m, 'iza', 'Ra:R1', 'Da:L1'); w0(m, 'Vin:L1', 'Ra:L1'); w0(m, 'Da:R1', 'GND:L1');
add(m, 'La', lib('CI')); w0(m, 'La:L1', 'GND:L1'); w0(m, 'La:R2', 'Ra:R1');
add(m, 'Rb', lib('R'), 'R', '1300'); add(m, 'Db', lib('D'), 'Vf', '10.55', 'Ron', '5', 'Goff', '1e-9');
iM(m, 'izb', 'Rb:R1', 'Db:L1'); w0(m, 'Vin:L1', 'Rb:L1'); w0(m, 'Db:R1', 'GND:L1');
npn(m, 'Q', 'BF', '60', 'IS', '1e-13', 'RC', '0.1'); add(m, 'Rc', lib('R'), 'R', '22');
w0(m, 'Vin:L1', 'Rc:L1'); w0(m, 'Rc:R1', 'Q:R1'); w0(m, 'Rb:R1', 'Q:L1');
add(m, 'Lb', lib('CI')); w0(m, 'Lb:L1', 'GND:L1'); w0(m, 'Lb:R2', 'Q:R2');
drive(m, 'il', 'La:R1', [0 0; 1 0.1], 'A');
add(m, 'S2PS_il2', 'nesl_utility/Simulink-PS Converter', 'Unit', 'A'); add_line(m, 'FW_il/1', 'S2PS_il2/1'); w0(m, 'S2PS_il2:R1', 'Lb:R1');
vM(m, 'va', 'Ra:R1', 'GND:L1'); vM(m, 'vb', 'Q:R2', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-3');
o = sim(m); va = cut(sig(o, 'va'), 0.01); vb = cut(sig(o, 'vb'), 0.01); iza = cut(sig(o, 'iza'), 0.01); izb = cut(sig(o, 'izb'), 0.01);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
il = 0.1*va.t; at = @(s, t0) interp1(s.t, s.y, t0);
fprintf('plain zener: Vout %.3f -> %.3f V, Iz %.1f -> %.1f mA (Pz no load %.2f W); follower: Vout %.3f -> %.3f V, Iz %.2f -> %.2f mA, PQ full load %.2f W, Pz %.0f mW\n', ...
    at(va, 0.012), va.y(end), 1e3*at(iza, 0.012), 1e3*iza.y(end), at(va, 0.012)*at(iza, 0.012), at(vb, 0.012), vb.y(end), 1e3*at(izb, 0.012), 1e3*izb.y(end), 0.1*(20 - 2.2 - vb.y(end)), 1e3*10.6*at(izb, 0.012));
[f, ax] = newFig(2, [1.1 1.0]);
plot(ax(1), 1e3*il, va.y, 'Color', C('red')); plot(ax(1), 1e3*0.1*vb.t, vb.y, 'Color', C('blue'));
xlim(ax(1), [0 100]); ylim(ax(1), [9.2 10.6]); ylabel(ax(1), 'V_{out} (V)');
legend(ax(1), {'plain zener, 91 \Omega', 'zener (1.3 k\Omega) + emitter follower'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(1), 100, va.y(end), sprintf('zener alone: %.2f -> %.2f V', at(va, 0.012), va.y(end)), -0.05, 0.25, C('red'));
mark(ax(1), 100, vb.y(end), sprintf('follower: %.2f -> %.2f V', at(vb, 0.012), vb.y(end)), -0.05, -0.25, C('blue'));
plot(ax(2), 1e3*il, 1e3*iza.y, 'Color', C('red')); plot(ax(2), 1e3*0.1*izb.t, 1e3*izb.y, 'Color', C('blue'));
xlim(ax(2), [0 100]); ylim(ax(2), [0 125]); ylabel(ax(2), 'zener current (mA)'); xlabel(ax(2), 'load current (mA), V_{in} = 20 V');
mark(ax(2), 2, 1e3*at(iza, 0.012), sprintf('%.0f mA at no load (%.1f W in the zener)', 1e3*at(iza, 0.012), at(va, 0.012)*at(iza, 0.012)), 0.04, -0.08, C('red'));
mark(ax(2), 100, 1e3*izb.y(end), sprintf('%.1f-%.1f mA over the whole load range', 1e3*izb.y(end), 1e3*at(izb, 0.012)), -0.05, 0.2, C('blue'));
ttl(f, 'Q2.13  +10 V, 0-100 mA from 20 V: zener alone vs zener + emitter follower');
footer(f, m); exportFig(f, cfg, 'q2_13');
end

% =========================================================================
%  Q2.14  Follower driving 100 pF (1 m of coax): fast rising edge, RC falling edge
% =========================================================================
function q14(cfg)
m = newModel('q2_14_follower_cap_load'); T = 2e-6;
add(m, 'Vs', lib('CV')); w0(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0.6; 0.2e-6 0.6; 0.202e-6 4.6; 0.8e-6 4.6; 0.802e-6 0.6; T 0.6], 'V');
add(m, 'Vcc', lib('V'), 'v0', '5'); w0(m, 'Vcc:R1', 'GND:L1');
re = {'1000', '220'}; nm = {'a', 'b'};
for k = 1:2
    s = nm{k}; npn(m, ['Q' s], 'BF', '100', 'TF', '0.0003', 'C_BC', '3', 'C_BE', '8');
    add(m, ['Rb' s], lib('R'), 'R', '100'); add(m, ['RE' s], lib('R'), 'R', re{k});
    add(m, ['Cl' s], lib('C'), 'c', '100e-12', 'c_unit', 'F');
    w0(m, 'Vs:L1', ['Rb' s ':L1']); w0(m, ['Rb' s ':R1'], ['Q' s ':L1']); w0(m, 'Vcc:L1', ['Q' s ':R1']);
    w0(m, ['Q' s ':R2'], ['RE' s ':L1']); w0(m, ['RE' s ':R1'], 'GND:L1'); w0(m, ['Q' s ':R2'], ['Cl' s ':L1']); w0(m, ['Cl' s ':R1'], 'GND:L1');
    vM(m, ['v' s], ['Q' s ':R2'], 'GND:L1');
end
vM(m, 'vi', 'Vs:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-9');
o = sim(m); vi = sig(o, 'vi'); V = {sig(o, 'va'), sig(o, 'vb')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tr = zeros(1, 2); tf = tr; lo = tr; hi = tr;
for k = 1:2
    s = V{k}; lo(k) = interp1(s.t, s.y, 0.19e-6); hi(k) = interp1(s.t, s.y, 0.79e-6); d = hi(k) - lo(k);
    r = s.t > 0.2e-6 & s.t < 0.8e-6; fl = s.t > 0.8e-6;
    tr(k) = s.t(find(r & s.y > lo(k) + 0.9*d, 1)) - s.t(find(r & s.y > lo(k) + 0.1*d, 1));
    tf(k) = s.t(find(fl & s.y < lo(k) + 0.1*d, 1)) - s.t(find(fl & s.y < lo(k) + 0.9*d, 1));
end
fprintf('RE 1k: rise %.1f ns, fall %.0f ns, levels %.2f-%.2f V; RE 220: rise %.1f ns, fall %.0f ns; quiescent I (low) %.1f / %.1f mA\n', ...
    1e9*tr(1), 1e9*tf(1), lo(1), hi(1), 1e9*tr(2), 1e9*tf(2), 1e3*lo(1)/1000, 1e3*lo(2)/220);
[f, ax] = newFig(1, 1.6); x = @(s) 1e6*s.t;
plot(ax, x(vi), vi.y, ':', 'Color', C('dark')); plot(ax, x(V{1}), V{1}.y, 'Color', C('red')); plot(ax, x(V{2}), V{2}.y, 'Color', C('blue'));
xlim(ax, [0 1.6]); ylim(ax, [-0.3 5.6]); ylabel(ax, 'V'); xlabel(ax, 'time (µs)');
legend(ax, {'base drive (0.6-4.6 V)', 'emitter, R_E = 1 k\Omega', 'emitter, R_E = 220 \Omega'}, 'Location', 'northeast', 'Box', 'off');
mark(ax, 0.21, 2.3, sprintf('rising: %.1f ns (transistor sources the current)', 1e9*tr(1)), 0.04, 0.02, C('dark'));
mark(ax, 0.8 + 1e6*tf(1)/2, interp1(V{1}.t, V{1}.y, 0.8e-6 + tf(1)/2), sprintf('falling, R_E = 1 k\\Omega: %.0f ns (2.2 R_E C)', 1e9*tf(1)), 0.04, 0.1, C('red'));
mark(ax, 0.8 + 1e6*tf(2)/2, interp1(V{2}.t, V{2}.y, 0.8e-6 + tf(2)/2), sprintf('R_E = 220 \\Omega: %.0f ns', 1e9*tf(2)), 0.05, -0.12, C('blue'));
ttl(f, 'Q2.14  Emitter follower driving 100 pF (1 m of coax): edges are not symmetrical');
footer(f, m); exportFig(f, cfg, 'q2_14');
end

% =========================================================================
%  Q2.15  AC-coupled follower (15 V, RE 7.5 k): divider bias 130 k/150 k vs base resistor 750 k
% =========================================================================
function q15(cfg)
m = newModel('q2_15_follower_bias'); T = 2.205; t1 = 2.2;
add(m, 'Vcc', lib('V'), 'v0', '15'); w0(m, 'Vcc:R1', 'GND:L1');
add(m, 'Vs', lib('CV')); w0(m, 'Vs:R2', 'GND:L1');
t = [0; linspace(t1, T, 5001)']; drive(m, 'vs', 'Vs:R1', [t 6*sin(2*pi*1e3*(t - t1)).*(t > t1)], 'V');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k}; npn(m, ['Q' s], 'BF', '100');
    add(m, ['C1' s], lib('C'), 'c', '0.47e-6', 'c_unit', 'F'); add(m, ['RE' s], lib('R'), 'R', '7500');
    w0(m, 'Vs:L1', ['C1' s ':L1']); w0(m, ['C1' s ':R1'], ['Q' s ':L1']); w0(m, 'Vcc:L1', ['Q' s ':R1']);
    w0(m, ['Q' s ':R2'], ['RE' s ':L1']); w0(m, ['RE' s ':R1'], 'GND:L1');
    vM(m, ['v' s], ['Q' s ':R2'], 'GND:L1');
end
add(m, 'R1', lib('R'), 'R', '130e3'); add(m, 'R2', lib('R'), 'R', '150e3'); add(m, 'RB', lib('R'), 'R', '750e3');
w0(m, 'Vcc:L1', 'R1:L1'); w0(m, 'R1:R1', 'Qa:L1'); w0(m, 'R2:L1', 'Qa:L1'); w0(m, 'R2:R1', 'GND:L1');
w0(m, 'Vcc:L1', 'RB:L1'); w0(m, 'RB:R1', 'Qb:L1');
setSim(m, T, 'MaxStep', '2e-5');
bv = [50 100 150 200 300]; ea = bv; eb = bv; W = struct();
for k = 1:numel(bv)
    set_param([m '/Qa'], 'BF', num2str(bv(k))); set_param([m '/Qb'], 'BF', num2str(bv(k)));
    o = sim(m); a = sig(o, 'va'); b = sig(o, 'vb');
    ea(k) = interp1(a.t, a.y, t1 - 1e-3); eb(k) = interp1(b.t, b.y, t1 - 1e-3);
    if bv(k) == 300, W.a = a; W.b = b; end
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('beta: %s\n VE divider: %s\n VE 750k:    %s\n', sprintf('%7d', bv), sprintf('%7.2f', ea), sprintf('%7.2f', eb));
z = W.a.t > t1; fprintf('beta 300, 6 V peak in: divider out %.2f..%.2f V, 750k out %.2f..%.2f V\n', min(W.a.y(z)), max(W.a.y(z)), min(W.b.y(z)), max(W.b.y(z)));
[f, ax] = newFig(2, [1 1.1]);
plot(ax(1), bv, ea, '-o', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 4);
plot(ax(1), bv, eb, '-o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4);
xlim(ax(1), [40 310]); ylim(ax(1), [0 15]); ylabel(ax(1), 'quiescent V_E (V)'); xlabel(ax(1), 'transistor \beta');
legend(ax(1), {'divider 130 k / 150 k (stiff)', '750 k\Omega from +15 V ("don''t do this")'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 250, interp1(bv, ea, 250), sprintf('%.2f-%.2f V over \\beta = 50-300', min(ea), max(ea)), -0.02, -0.3, C('blue'));
mark(ax(1), 300, eb(end), sprintf('\\beta = 300: V_E = %.1f V', eb(end)), -0.05, -0.12, C('red'));
mark(ax(1), 50, eb(1), sprintf('\\beta = 50: %.1f V', eb(1)), 0.04, -0.15, C('red'));
x = 1e3*(W.a.t - t1); plot(ax(2), x, W.a.y, 'Color', C('blue')); plot(ax(2), 1e3*(W.b.t - t1), W.b.y, 'Color', C('red'));
xlim(ax(2), [0 3]); ylim(ax(2), [-3 21]); ylabel(ax(2), 'V_E (V)'); xlabel(ax(2), 'time (ms), 6 V peak 1 kHz input, \beta = 300');
yline(ax(2), 15, ':', 'Color', C('gray'));
zb = W.b.t > t1; [mxb, kb] = max(W.b.y(zb)); tb = W.b.t(zb); [mnb, kb2] = min(W.b.y(zb));
mark(ax(2), 1e3*(tb(kb) - t1), mxb, sprintf('750 k\\Omega bias: flat-topped at %.1f V (base hits the supply)', mxb), 0.03, 0.14, C('red'));
mark(ax(2), 1.75, interp1(W.a.t, W.a.y, t1 + 1.75e-3), sprintf('divider: clean, %.1f-%.1f V', min(W.a.y(z)), max(W.a.y(z))), 0.04, -0.07, C('blue'));
ttl(f, 'Q2.15  AC-coupled follower (15 V, R_E = 7.5 k\Omega): stiff divider bias vs one base resistor');
footer(f, m); exportFig(f, cfg, 'q2_15');
end

% =========================================================================
%  Q2.16  1 mA transistor current sink (+10 V, 8.2 k/1.6 k divider, RE = 1 k) vs 10 V + 10 k resistor
% =========================================================================
function q16(cfg)
m = newModel('q2_16_current_source');
add(m, 'Vcc', lib('V'), 'v0', '10'); w0(m, 'Vcc:R1', 'GND:L1');
npn(m, 'Q', 'BF', '100', 'VAF', '100');
add(m, 'R1', lib('R'), 'R', '8200'); add(m, 'R2', lib('R'), 'R', '1600'); add(m, 'RE', lib('R'), 'R', '1000');
w0(m, 'Vcc:L1', 'R1:L1'); w0(m, 'R1:R1', 'Q:L1'); w0(m, 'R2:L1', 'Q:L1'); w0(m, 'R2:R1', 'GND:L1'); w0(m, 'Q:R2', 'RE:L1'); w0(m, 'RE:R1', 'GND:L1');
add(m, 'Ra', lib('VR')); add(m, 'Rb', lib('VR')); add(m, 'Rr', lib('R'), 'R', '10e3');
iM(m, 'ia', 'Vcc:L1', 'Ra:L2'); w0(m, 'Ra:R1', 'Q:R1');
w0(m, 'Vcc:L1', 'Rr:L1'); iM(m, 'ib', 'Rr:R1', 'Rb:L2'); w0(m, 'Rb:R1', 'GND:L1');
drive(m, 'rl', 'Ra:L1', [0 1; 1 15e3], 'Ohm');
add(m, 'S2PS_rl2', 'nesl_utility/Simulink-PS Converter', 'Unit', 'Ohm'); add_line(m, 'FW_rl/1', 'S2PS_rl2/1'); w0(m, 'S2PS_rl2:R1', 'Rb:L1');
vM(m, 'vc', 'Q:R1', 'GND:L1'); vM(m, 've', 'Q:R2', 'GND:L1');
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); ia = cut(sig(o, 'ia'), 0.005); ib = cut(sig(o, 'ib'), 0.005); vc = cut(sig(o, 'vc'), 0.005); ve = cut(sig(o, 've'), 0.005);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
R = 1 + (15e3 - 1)*ia.t; at = @(s, r) interp1(R, s.y, r);
k = find(ia.y < 0.98*at(ia, 1000), 1); Rc = R(k);
fprintf('transistor: I %.4f mA at 1k, %.4f mA at 5k, compliance (2%% drop) at RL %.0f ohm, VC %.2f V, VE %.3f V; resistor: %.3f mA at 1k, %.3f mA at 5k\n', ...
    1e3*at(ia, 1000), 1e3*at(ia, 5000), Rc, interp1(R, vc.y, Rc), at(ve, 1000), 1e3*at(ib, 1000), 1e3*at(ib, 5000));
[f, ax] = newFig(2, [1.2 0.9]);
plot(ax(1), R/1e3, 1e3*ia.y, 'Color', C('blue')); plot(ax(1), R/1e3, 1e3*ib.y, 'Color', C('red'));
xline(ax(1), Rc/1e3, ':', 'Color', C('gray'));
xlim(ax(1), [0 15]); ylim(ax(1), [0 1.25]); ylabel(ax(1), 'load current (mA)');
legend(ax(1), {'transistor current sink (V_B = 1.6 V, R_E = 1 k\Omega)', '10 V through a 10 k\Omega resistor'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(1), 5, 1e3*at(ia, 5000), sprintf('%.3f mA at 1 k\\Omega, %.3f mA at 5 k\\Omega', 1e3*at(ia, 1000), 1e3*at(ia, 5000)), 0.02, 0.12, C('blue'));
mark(ax(1), Rc/1e3, 1e3*at(ia, Rc), sprintf('compliance limit: R_L = %.1f k\\Omega (V_C = %.2f V)', Rc/1e3, interp1(R, vc.y, Rc)), 0.02, -0.25, C('gray'));
mark(ax(1), 5, 1e3*at(ib, 5000), sprintf('resistor: %.2f -> %.2f mA', 1e3*at(ib, 1000), 1e3*at(ib, 5000)), 0.02, -0.12, C('red'));
plot(ax(2), R/1e3, vc.y, 'Color', C('blue')); plot(ax(2), R/1e3, ve.y, '--', 'Color', C('green'));
xlim(ax(2), [0 15]); ylim(ax(2), [0 10.5]); ylabel(ax(2), 'V'); xlabel(ax(2), 'load resistance R_L (k\Omega), from +10 V to the collector');
legend(ax(2), {'collector V_C', 'emitter V_E'}, 'Location', 'northeast', 'Box', 'off');
ttl(f, 'Q2.16  NPN current sink (+10 V, V_B = 1.6 V, R_E = 1 k\Omega): constant current until saturation');
footer(f, m); exportFig(f, cfg, 'q2_16');
end

% =========================================================================
%  Q2.17  Two white LEDs (20 mA) from a 9-16 V automotive rail: resistor vs current sink with red-LED reference
% =========================================================================
function q17(cfg)
m = newModel('q2_17_led_current_sink');
add(m, 'Vs', lib('CV')); w0(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [0 8; 1 16], 'V');
% A: resistor 260 ohm sized for 20 mA at 12 V
add(m, 'Ra', lib('R'), 'R', '260'); add(m, 'D1a', lib('D'), 'Vf', '2.9', 'Ron', '10', 'Goff', '1e-9'); add(m, 'D2a', lib('D'), 'Vf', '2.9', 'Ron', '10', 'Goff', '1e-9');
iM(m, 'ia', 'Vs:L1', 'Ra:L1'); w0(m, 'Ra:R1', 'D1a:L1'); w0(m, 'D1a:R1', 'D2a:L1'); w0(m, 'D2a:R1', 'GND:L1');
% B: NPN sink, red LED reference (1.6 V) from a 2.2 k pull-up, RE = 47 ohm
npn(m, 'Q', 'BF', '100', 'IS', '1e-13', 'VAF', '100');
add(m, 'D1b', lib('D'), 'Vf', '2.9', 'Ron', '10', 'Goff', '1e-9'); add(m, 'D2b', lib('D'), 'Vf', '2.9', 'Ron', '10', 'Goff', '1e-9');
add(m, 'Rp', lib('R'), 'R', '2200'); add(m, 'Dr', lib('D'), 'Vf', '1.55', 'Ron', '8', 'Goff', '1e-9'); add(m, 'RE', lib('R'), 'R', '47');
iM(m, 'ib', 'Vs:L1', 'D1b:L1'); w0(m, 'D1b:R1', 'D2b:L1'); w0(m, 'D2b:R1', 'Q:R1'); w0(m, 'Q:R2', 'RE:L1'); w0(m, 'RE:R1', 'GND:L1');
w0(m, 'Vs:L1', 'Rp:L1'); w0(m, 'Rp:R1', 'Q:L1'); w0(m, 'Dr:L1', 'Q:L1'); w0(m, 'Dr:R1', 'GND:L1');
vM(m, 'v', 'Vs:L1', 'GND:L1'); vM(m, 'vce', 'Q:R1', 'Q:R2');
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = cut(sig(o, 'v'), 0.005); ia = cut(sig(o, 'ia'), 0.005); ib = cut(sig(o, 'ib'), 0.005); vce = cut(sig(o, 'vce'), 0.005);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
at = @(s, x) interp1(v.y, s.y, x);
fprintf('resistor: %.1f / %.1f / %.1f mA at 9/12/16 V; sink: %.2f / %.2f / %.2f mA; Q power at 16 V %.0f mW; LED power each %.0f mW\n', ...
    1e3*at(ia, 9), 1e3*at(ia, 12), 1e3*at(ia, 16), 1e3*at(ib, 9), 1e3*at(ib, 12), 1e3*at(ib, 16), 1e3*at(ib, 16)*at(vce, 16), 1e3*at(ib, 16)*3.1);
k = find(v.y > 8 & ib.y > 0.95*at(ib, 12), 1); fprintf('sink reaches 95%% of its current at %.2f V\n', v.y(k));
[f, ax] = newFig(1, 1.6);
plot(ax, v.y, 1e3*ia.y, 'Color', C('red')); plot(ax, v.y, 1e3*ib.y, 'Color', C('blue'));
patch(ax, [9 16 16 9], [0 0 40 40], C('gray'), 'FaceAlpha', 0.06, 'EdgeColor', 'none');
text(ax, 13.4, 3, 'automotive rail 9-16 V', 'Color', C('gray'), 'FontSize', 7.8);
xlim(ax, [8 16]); ylim(ax, [0 40]); ylabel(ax, 'LED current (mA)'); xlabel(ax, 'supply voltage (V)');
legend(ax, {'260 \Omega series resistor', 'NPN current sink: red-LED reference, R_E = 47 \Omega'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, 9, 1e3*at(ia, 9), sprintf('%.1f mA at 9 V', 1e3*at(ia, 9)), 0.04, -0.12, C('red'));
mark(ax, 16, 1e3*at(ia, 16), sprintf('%.1f mA at 16 V', 1e3*at(ia, 16)), -0.05, -0.05, C('red'));
mark(ax, 13, 1e3*at(ib, 13), sprintf('%.1f-%.1f mA over 9-16 V', 1e3*at(ib, 9), 1e3*at(ib, 16)), 0.02, -0.25, C('blue'));
ttl(f, 'Q2.17  Two white LEDs on a 9-16 V rail: series resistor vs transistor current sink');
footer(f, m); exportFig(f, cfg, 'q2_17');
end

% =========================================================================
%  Q2.18  Early effect: output resistance of a 1 mA sink with 1 V vs 5 V across RE (VA = 50 V)
% =========================================================================
function q18(cfg)
m = newModel('q2_18_sink_output_resistance');
add(m, 'Vc', lib('CV')); w0(m, 'Vc:R2', 'GND:L1'); drive(m, 'vc', 'Vc:R1', [0 0; 1 30], 'V');
vb = {'1.65', '5.65'}; re = {'1000', '5000'}; nm = {'a', 'b'};
for k = 1:2
    s = nm{k}; npn(m, ['Q' s], 'BF', '100', 'VAF', '50');
    add(m, ['Vb' s], lib('V'), 'v0', vb{k}); add(m, ['RE' s], lib('R'), 'R', re{k});
    w0(m, ['Vb' s ':R1'], 'GND:L1'); w0(m, ['Vb' s ':L1'], ['Q' s ':L1']); w0(m, ['Q' s ':R2'], ['RE' s ':L1']); w0(m, ['RE' s ':R1'], 'GND:L1');
    iM(m, ['i' s], 'Vc:L1', ['Q' s ':R1']);
end
vM(m, 'v', 'Vc:L1', 'GND:L1');
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = cut(sig(o, 'v'), 0.005); ia = cut(sig(o, 'ia'), 0.005); ib = cut(sig(o, 'ib'), 0.005);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
at = @(s, x) interp1(v.y, s.y, x);
ra = (10)/(at(ia, 20) - at(ia, 10)); rb = 10/(at(ib, 20) - at(ib, 10));
fprintf('RE 1k: %.4f / %.4f / %.4f mA at 5/10/20 V, Rout %.2f Mohm; RE 5k: %.4f / %.4f / %.4f mA, Rout %.2f Mohm; plain ro = VA/IC = %.0f k\n', ...
    1e3*at(ia, 5), 1e3*at(ia, 10), 1e3*at(ia, 20), ra/1e6, 1e3*at(ib, 7), 1e3*at(ib, 10), 1e3*at(ib, 20), rb/1e6, 50/1e-3/1e3);
[f, ax] = newFig(1, 1.6);
plot(ax, v.y, 1e3*ia.y, 'Color', C('red')); plot(ax, v.y, 1e3*ib.y, 'Color', C('blue'));
xlim(ax, [0 30]); ylim(ax, [0.9 1.04]); ylabel(ax, 'sink current (mA)'); xlabel(ax, 'collector voltage (V)');
legend(ax, {'V_B = 1.65 V, R_E = 1 k\Omega (1 V across R_E)', 'V_B = 5.65 V, R_E = 5 k\Omega (5 V across R_E)'}, 'Location', 'southeast', 'Box', 'off');
mark(ax, 20, 1e3*at(ia, 20), sprintf('R_{out} = %.2f M\\Omega', ra/1e6), -0.05, 0.12, C('red'));
mark(ax, 25, 1e3*at(ib, 25), sprintf('R_{out} = %.1f M\\Omega', rb/1e6), -0.05, -0.15, C('blue'));
mark(ax, 1.2, 1e3*at(ia, 1.2), 'saturates below 1.1 V', 0.04, -0.2, C('red'));
mark(ax, 5.3, 1e3*at(ib, 5.3), 'compliance starts at 5.1 V', 0.04, -0.35, C('blue'));
ttl(f, 'Q2.18  1 mA current sinks with an Early voltage of 50 V: more emitter degeneration, flatter current');
footer(f, m); exportFig(f, cfg, 'q2_18');
end

% =========================================================================
%  Q2.19  12 mA loop current over a long cable vs a 3 V voltage signal, with 1 V of 50 Hz ground noise
% =========================================================================
function q19(cfg)
m = newModel('q2_19_current_loop'); T = 0.06;
t = linspace(0, T, 6001)';
% current loop: 24 V supply, transmitter sink (VB = 3.0 V, RE 200 -> ~12 mA), cable 2 x Rw, receiver 250 ohm, noise in the return
add(m, 'Vl', lib('V'), 'v0', '24'); w0(m, 'Vl:R1', 'GND:L1');
add(m, 'Rrx', lib('R'), 'R', '250'); add(m, 'Rw1', lib('VR')); add(m, 'Rw2', lib('VR'));
npn(m, 'Q', 'BF', '100'); add(m, 'Vb', lib('V'), 'v0', '3.05'); add(m, 'RE', lib('R'), 'R', '200');
add(m, 'Vn', lib('CV')); add(m, 'Vn2', lib('CV'));
w0(m, 'Vl:L1', 'Rrx:L1'); w0(m, 'Rrx:R1', 'Rw1:L2'); w0(m, 'Rw1:R1', 'Q:R1');
w0(m, 'Q:R2', 'RE:L1'); w0(m, 'RE:R1', 'Vn:L1'); w0(m, 'Vb:L1', 'Q:L1'); w0(m, 'Vb:R1', 'Vn:L1');
w0(m, 'Vn:R2', 'Rw2:L2'); w0(m, 'Rw2:R1', 'GND:L1');
drive(m, 'n', 'Vn:R1', [t sin(2*pi*50*t)], 'V');
% voltage link: 3 V source at the far end, same noise in its ground, 10 k receiver
add(m, 'Vsig', lib('V'), 'v0', '3'); add(m, 'Rw3', lib('VR')); add(m, 'Rin', lib('R'), 'R', '10e3');
w0(m, 'Vsig:L1', 'Rw3:L2'); w0(m, 'Rw3:R1', 'Rin:L1'); w0(m, 'Rin:R1', 'GND:L1'); w0(m, 'Vsig:R1', 'Vn2:L1'); w0(m, 'Vn2:R2', 'GND:L1');
add(m, 'S2PS_n2', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V'); add_line(m, 'FW_n/1', 'S2PS_n2/1'); w0(m, 'S2PS_n2:R1', 'Vn2:R1');
drive(m, 'rw', 'Rw1:L1', [0 1; T 1], 'Ohm');
for nmv = {'Rw2', 'Rw3'}
    add(m, ['S2PS_' nmv{1}], 'nesl_utility/Simulink-PS Converter', 'Unit', 'Ohm'); add_line(m, 'FW_rw/1', ['S2PS_' nmv{1} '/1']); w0(m, ['S2PS_' nmv{1} ':R1'], [nmv{1} ':L1']);
end
vM(m, 'vrx', 'Vl:L1', 'Rrx:R1'); vM(m, 'vv', 'Rin:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-5');
hws = get_param(m, 'ModelWorkspace'); rw = [1 250]; r = struct();
for k = 1:2
    assignin(hws, 'u_rw', [0 rw(k); T rw(k)]);
    o = sim(m); r(k).rx = cut(sig(o, 'vrx'), 0.02); r(k).vv = cut(sig(o, 'vv'), 0.02);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
pp = @(s) max(s.y) - min(s.y);
for k = 1:2
    fprintf('cable %g ohm per wire: loop -> receiver %.4f V mean (%.3f mA), %.2f mV p-p noise; voltage link: %.3f V mean, %.0f mV p-p noise\n', ...
        rw(k), mean(r(k).rx.y), 1e3*mean(r(k).rx.y)/250, 1e3*pp(r(k).rx), mean(r(k).vv.y), 1e3*pp(r(k).vv));
end
[f, ax] = newFig(2, [1 1]); x = @(s) 1e3*(s.t - 0.02);
plot(ax(1), x(r(1).vv), r(1).vv.y, 'Color', C('red')); plot(ax(1), x(r(2).vv), r(2).vv.y, '--', 'Color', C('orange'));
xlim(ax(1), [0 40]); ylim(ax(1), [1.2 5.2]); ylabel(ax(1), 'received V (V)');
legend(ax(1), {'voltage link, 2 \Omega cable', 'voltage link, 500 \Omega cable'}, 'Location', 'north', 'Orientation', 'horizontal', 'Box', 'off');
mark(ax(1), 15, min(r(1).vv.y), sprintf('ground noise adds directly: %.0f mV p-p on a 3 V signal', 1e3*pp(r(1).vv)), 0.03, -0.05, C('red'));
plot(ax(2), x(r(1).rx), r(1).rx.y, 'Color', C('blue')); plot(ax(2), x(r(2).rx), r(2).rx.y, '--', 'Color', C('green'));
xlim(ax(2), [0 40]); ylim(ax(2), [2.88 2.93]); ylabel(ax(2), 'V across 250 \Omega (V)'); xlabel(ax(2), 'time (ms), 1 V peak 50 Hz between the two grounds');
legend(ax(2), {'12 mA loop, 2 \Omega cable', '12 mA loop, 500 \Omega cable'}, 'Location', 'north', 'Orientation', 'horizontal', 'Box', 'off');
mark(ax(2), 20, mean(r(1).rx.y), sprintf('%.2f mA, noise %.2f mV p-p, same with 500 \\Omega of cable', 1e3*mean(r(1).rx.y)/250, 1e3*pp(r(1).rx)), 0.03, -0.3, C('blue'));
ttl(f, 'Q2.19  A sensor value over a long cable: 3 V voltage signal vs 12 mA transistor current loop');
footer(f, m); exportFig(f, cfg, 'q2_19');
end

% =========================================================================
%  Q2.20  Current-sink drift with temperature: plain (VB = 1.65 V) vs PNP-follower V_BE compensation
% =========================================================================
function q20(cfg)
m = newModel('q2_20_sink_tempco');
add(m, 'Vcc', lib('V'), 'v0', '15'); w0(m, 'Vcc:R1', 'GND:L1');
% A: fixed 1.65 V on the base, RE = 1 k, load 4.7 k to +15 V
npn(m, 'Qa', 'BF', '100'); add(m, 'Vba', lib('V'), 'v0', '1.65'); add(m, 'REa', lib('R'), 'R', '1000'); add(m, 'RLa', lib('R'), 'R', '4700');
w0(m, 'Vba:R1', 'GND:L1'); w0(m, 'Vba:L1', 'Qa:L1'); w0(m, 'Qa:R2', 'REa:L1'); w0(m, 'REa:R1', 'GND:L1');
iM(m, 'ia', 'Vcc:L1', 'RLa:L1'); w0(m, 'RLa:R1', 'Qa:R1');
% B: Vin = 1.0 V into a PNP follower (R1 10 k from +15 V), which drives Q2's base; R2 = 1 k
pnp(m, 'Q1', 'BF', '100'); npn(m, 'Q2', 'BF', '100');
add(m, 'Vin', lib('V'), 'v0', '1.0'); add(m, 'R1', lib('R'), 'R', '10e3'); add(m, 'R2', lib('R'), 'R', '1000'); add(m, 'RLb', lib('R'), 'R', '4700');
w0(m, 'Vin:R1', 'GND:L1'); w0(m, 'Vin:L1', 'Q1:L1'); w0(m, 'Q1:R2', 'GND:L1');
w0(m, 'Vcc:L1', 'R1:L1'); w0(m, 'R1:R1', 'Q1:R1'); w0(m, 'Q1:R1', 'Q2:L1');
w0(m, 'Q2:R2', 'R2:L1'); w0(m, 'R2:R1', 'GND:L1'); iM(m, 'ib', 'Vcc:L1', 'RLb:L1'); w0(m, 'RLb:R1', 'Q2:R1');
setSim(m, 1e-3, 'MaxStep', '1e-5');
Tv = 0:10:80; Ia = Tv; Ib = Tv;
for k = 1:numel(Tv)
    for q = {'Qa', 'Q1', 'Q2'}, set_param([m '/' q{1}], 'TdeviceEquCoeff', num2str(Tv(k))); end
    o = sim(m); a = sig(o, 'ia'); b = sig(o, 'ib'); Ia(k) = a.y(end); Ib(k) = b.y(end);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
k25 = find(Tv == 20) + 0; i25a = interp1(Tv, Ia, 25); i25b = interp1(Tv, Ib, 25);
fprintf('T: %s\n plain (uA): %s\n comp  (uA): %s\n plain tempco %.0f ppm/C (%.2f uA/C), comp %.0f ppm/C\n', sprintf('%7d', Tv), sprintf('%7.1f', 1e6*Ia), sprintf('%7.1f', 1e6*Ib), ...
    1e6*(Ia(end) - Ia(1))/80/i25a, 1e6*(Ia(end) - Ia(1))/80, 1e6*(Ib(end) - Ib(1))/80/i25b);
[f, ax] = newFig(1, 1.6);
plot(ax, Tv, 100*(Ia/i25a - 1), '-o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4);
plot(ax, Tv, 100*(Ib/i25b - 1), '-o', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 4);
xlim(ax, [-3 83]); ylim(ax, [-7 12]); ylabel(ax, 'change of sink current from 25 °C (%)'); xlabel(ax, 'transistor temperature (°C)');
legend(ax, {sprintf('fixed V_B = 1.65 V, R_E = 1 k\\Omega (%.3f mA at 25 °C)', 1e3*i25a), sprintf('PNP follower V_{BE} compensation, V_{in} = 1.0 V (%.3f mA)', 1e3*i25b)}, 'Location', 'northwest', 'Box', 'off');
mark(ax, 80, 100*(Ia(end)/i25a - 1), sprintf('+%.1f %% at 80 °C (%.0f ppm/°C)', 100*(Ia(end)/i25a - 1), 1e6*(Ia(end) - Ia(1))/80/i25a), -0.05, -0.15, C('red'));
mark(ax, 80, 100*(Ib(end)/i25b - 1), sprintf('%+.2f %% at 80 °C', 100*(Ib(end)/i25b - 1)), -0.05, -0.15, C('blue'));
ttl(f, 'Q2.20  1 mA current sink from 0 to 80 °C: V_{BE} drifts -2 mV/°C unless it is cancelled');
footer(f, m); exportFig(f, cfg, 'q2_20');
end

% =========================================================================
%  Q2.21  CE amplifier with emitter degeneration: +20 V, 110 k/10 k, RC 10 k, RE 1 k, 0.1 uF (gain -10)
% =========================================================================
function q21(cfg)
m = newModel('q2_21_ce_amplifier'); T = 0.05;
add(m, 'Vcc', lib('V'), 'v0', '20'); w0(m, 'Vcc:R1', 'GND:L1');
add(m, 'Vs', lib('CV')); w0(m, 'Vs:R2', 'GND:L1');
t = linspace(0, T, 50001)'; drive(m, 'vs', 'Vs:R1', [t 0.5*sin(2*pi*1e3*t)], 'V');
npn(m, 'Q', 'BF', '100');
add(m, 'C', lib('C'), 'c', '0.1e-6', 'c_unit', 'F'); add(m, 'R1', lib('R'), 'R', '110e3'); add(m, 'R2', lib('R'), 'R', '10e3');
add(m, 'RC', lib('R'), 'R', '10e3'); add(m, 'RE', lib('R'), 'R', '1000');
iM(m, 'iin', 'Vs:L1', 'C:L1'); w0(m, 'C:R1', 'Q:L1'); w0(m, 'Vcc:L1', 'R1:L1'); w0(m, 'R1:R1', 'Q:L1'); w0(m, 'R2:L1', 'Q:L1'); w0(m, 'R2:R1', 'GND:L1');
w0(m, 'Vcc:L1', 'RC:L1'); w0(m, 'RC:R1', 'Q:R1'); w0(m, 'Q:R2', 'RE:L1'); w0(m, 'RE:R1', 'GND:L1');
vM(m, 'vi', 'Vs:L1', 'GND:L1'); vM(m, 'vc', 'Q:R1', 'GND:L1'); vM(m, 've', 'Q:R2', 'GND:L1'); vM(m, 'vb', 'Q:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); vi = cut(sig(o, 'vi'), 0.04); vc = cut(sig(o, 'vc'), 0.04); ve = cut(sig(o, 've'), 0.04); vb = cut(sig(o, 'vb'), 0.04); ii = cut(sig(o, 'iin'), 0.04);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
pp = @(s) max(s.y) - min(s.y);
G = -pp(vc)/pp(vb); Gs = -pp(vc)/pp(vi); Zin = pp(vi)/pp(ii);
fprintf('Q point: VB %.3f VE %.3f VC %.3f V (IC %.3f mA); gain base->collector %.2f, source->collector %.2f; Zin %.1f k\n', ...
    mean(vb.y), mean(ve.y), mean(vc.y), 1e3*(20 - mean(vc.y))/10e3, G, Gs, Zin/1e3);
[f, ax] = newFig(2, [0.8 1.2]); x = @(s) 1e3*(s.t - 0.04);
plot(ax(1), x(vi), vi.y, 'Color', C('dark')); plot(ax(1), x(ve), ve.y - mean(ve.y), '--', 'Color', C('green'));
xlim(ax(1), [0 5]); ylim(ax(1), [-0.7 0.95]); ylabel(ax(1), 'input (V)');
legend(ax(1), {'input 0.5 V peak, 1 kHz', 'emitter (ac part)'}, 'Location', 'north', 'Orientation', 'horizontal', 'Box', 'off');
plot(ax(2), x(vc), vc.y, 'Color', C('blue')); yline(ax(2), mean(vc.y), ':', 'Color', C('gray'));
xlim(ax(2), [0 5]); ylim(ax(2), [3 17.5]); ylabel(ax(2), 'collector (V)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 1e3*(vc.t(find(vc.y == max(vc.y), 1)) - 0.04), max(vc.y), sprintf('gain = %.2f (ideal -R_C/R_E = -10)', Gs), 0.04, 0.05, C('blue'));
mark(ax(2), 4.6, mean(vc.y), sprintf('quiescent V_C = %.2f V (I_C = %.2f mA)', mean(vc.y), (20 - mean(vc.y))/10), -0.05, -0.38, C('gray'));
ttl(f, 'Q2.21  CE amplifier, +20 V, R_C = 10 k\Omega, R_E = 1 k\Omega: inverted and amplified about 10\times');
footer(f, m); exportFig(f, cfg, 'q2_21');
end

% =========================================================================
%  Q2.22  Unity-gain phase splitter (+20 V, 150 k/62 k, 4.99 k/4.99 k): unloaded vs one 10 k load on each output
% =========================================================================
function q22(cfg)
m = newModel('q2_22_phase_splitter'); T = 0.05;
add(m, 'Vcc', lib('V'), 'v0', '20'); w0(m, 'Vcc:R1', 'GND:L1');
add(m, 'Vs', lib('CV')); w0(m, 'Vs:R2', 'GND:L1');
t = linspace(0, T, 50001)'; drive(m, 'vs', 'Vs:R1', [t 2*sin(2*pi*1e3*t)], 'V');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k}; npn(m, ['Q' s], 'BF', '100');
    add(m, ['Ci' s], lib('C'), 'c', '1e-6', 'c_unit', 'F'); add(m, ['R1' s], lib('R'), 'R', '150e3'); add(m, ['R2' s], lib('R'), 'R', '62e3');
    add(m, ['RC' s], lib('R'), 'R', '4990'); add(m, ['RE' s], lib('R'), 'R', '4990');
    w0(m, 'Vs:L1', ['Ci' s ':L1']); w0(m, ['Ci' s ':R1'], ['Q' s ':L1']); w0(m, 'Vcc:L1', ['R1' s ':L1']); w0(m, ['R1' s ':R1'], ['Q' s ':L1']);
    w0(m, ['R2' s ':L1'], ['Q' s ':L1']); w0(m, ['R2' s ':R1'], 'GND:L1');
    w0(m, 'Vcc:L1', ['RC' s ':L1']); w0(m, ['RC' s ':R1'], ['Q' s ':R1']); w0(m, ['Q' s ':R2'], ['RE' s ':L1']); w0(m, ['RE' s ':R1'], 'GND:L1');
    vM(m, ['c' s], ['Q' s ':R1'], 'GND:L1'); vM(m, ['e' s], ['Q' s ':R2'], 'GND:L1');
end
for p = {'R1', 'R2'}   % b: 10 k load (ac-coupled) on each output
    add(m, ['Cl' p{1}], lib('C'), 'c', '10e-6', 'c_unit', 'F'); add(m, ['RL' p{1}], lib('R'), 'R', '10e3');
end
w0(m, 'Qb:R1', 'ClR1:L1'); w0(m, 'ClR1:R1', 'RLR1:L1'); w0(m, 'RLR1:R1', 'GND:L1');
w0(m, 'Qb:R2', 'ClR2:L1'); w0(m, 'ClR2:R1', 'RLR2:L1'); w0(m, 'RLR2:R1', 'GND:L1');
vM(m, 'vi', 'Vs:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); g = @(n) cut(sig(o, n), 0.04);
vi = g('vi'); ca = g('ca'); ea = g('ea'); cb = g('cb'); eb = g('eb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
pp = @(s) (max(s.y) - min(s.y))/2;
fprintf('in %.3f; unloaded: C %.3f E %.3f V peak (Q: VC %.2f VE %.2f); loaded: C %.3f E %.3f V peak\n', pp(vi), pp(ca), pp(ea), mean(ca.y), mean(ea.y), pp(cb), pp(eb));
[f, ax] = newFig(2, [1 1]); x = @(s) 1e3*(s.t - 0.04);
plot(ax(1), x(ca), ca.y - mean(ca.y), 'Color', C('blue')); plot(ax(1), x(ea), ea.y - mean(ea.y), 'Color', C('red'));
xlim(ax(1), [0 3]); ylim(ax(1), [-2.6 4.4]); ylabel(ax(1), 'unloaded (V, ac)');
legend(ax(1), {'\phi_1: collector', '\phi_2: emitter'}, 'Location', 'northeast', 'Orientation', 'horizontal', 'Box', 'off');
mark(ax(1), 0.25, max(ea.y - mean(ea.y)), sprintf('emitter %.2f V peak', pp(ea)), 0.03, 0.08, C('red'));
mark(ax(1), 0.75, max(ca.y - mean(ca.y)), sprintf('collector %.2f V peak, inverted', pp(ca)), 0.03, 0.08, C('blue'));
plot(ax(2), x(cb), cb.y - mean(cb.y), 'Color', C('blue')); plot(ax(2), x(eb), eb.y - mean(eb.y), 'Color', C('red'));
xlim(ax(2), [0 3]); ylim(ax(2), [-2.6 3.4]); ylabel(ax(2), '10 k\Omega on each (V, ac)'); xlabel(ax(2), 'time (ms), 2 V peak input');
mark(ax(2), 0.25, max(eb.y - mean(eb.y)), sprintf('emitter %.2f V peak (barely changed)', pp(eb)), 0.03, 0.1, C('red'));
mark(ax(2), 0.75, max(cb.y - mean(cb.y)), sprintf('collector %.2f V peak: R_C || R_L', pp(cb)), 0.03, 0.12, C('blue'));
ttl(f, 'Q2.22  Unity-gain phase splitter (R_C = R_E = 4.99 k\Omega): equal outputs only while unloaded');
footer(f, m); exportFig(f, cfg, 'q2_22');
end

% =========================================================================
%  Q2.23  Supply ripple on the CE amplifier: 100 mV at 100 Hz on +20 V, with and without an RC supply filter
% =========================================================================
function q23(cfg)
m = newModel('q2_23_ce_supply_ripple'); T = 0.4;
add(m, 'Vcc', lib('CV')); w0(m, 'Vcc:R2', 'GND:L1');
t = linspace(0, T, 80001)'; drive(m, 'vcc', 'Vcc:R1', [t 20 + 0.1*sin(2*pi*100*t)], 'V');
add(m, 'Vs', lib('CV')); w0(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [t 0.01*sin(2*pi*1e3*t)], 'V');
add(m, 'Rf', lib('R'), 'R', '100'); add(m, 'Cf', lib('C'), 'c', '470e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '19.85');
w0(m, 'Vcc:L1', 'Rf:L1'); w0(m, 'Rf:R1', 'Cf:L1'); w0(m, 'Cf:R1', 'GND:L1');
nm = {'a', 'b'}; sup = {'Vcc:L1', 'Rf:R1'};
for k = 1:2
    s = nm{k}; npn(m, ['Q' s], 'BF', '100');
    add(m, ['C' s], lib('C'), 'c', '1e-6', 'c_unit', 'F'); add(m, ['R1' s], lib('R'), 'R', '110e3'); add(m, ['R2' s], lib('R'), 'R', '10e3');
    add(m, ['RC' s], lib('R'), 'R', '10e3'); add(m, ['RE' s], lib('R'), 'R', '1000');
    w0(m, 'Vs:L1', ['C' s ':L1']); w0(m, ['C' s ':R1'], ['Q' s ':L1']); w0(m, sup{k}, ['R1' s ':L1']); w0(m, ['R1' s ':R1'], ['Q' s ':L1']);
    w0(m, ['R2' s ':L1'], ['Q' s ':L1']); w0(m, ['R2' s ':R1'], 'GND:L1');
    w0(m, sup{k}, ['RC' s ':L1']); w0(m, ['RC' s ':R1'], ['Q' s ':R1']); w0(m, ['Q' s ':R2'], ['RE' s ':L1']); w0(m, ['RE' s ':R1'], 'GND:L1');
    vM(m, ['v' s], ['Q' s ':R1'], 'GND:L1');
end
vM(m, 'vr', 'Vcc:L1', 'GND:L1'); vM(m, 'vf', 'Rf:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-5');
o = sim(m); va = cut(sig(o, 'va'), 0.3); vb = cut(sig(o, 'vb'), 0.3); vr = cut(sig(o, 'vr'), 0.3); vf = cut(sig(o, 'vf'), 0.3);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tt = linspace(0.301, 0.391, 36001)'; tt = tt(1:end-1); dm = @(s) interp1(s.t, s.y, tt) - mean(interp1(s.t, s.y, tt)); h100 = @(s) 2*abs(mean(dm(s).*exp(-1j*2*pi*100*tt))); h1k = @(s) 2*abs(mean(dm(s).*exp(-1j*2*pi*1e3*tt)));
fprintf('ripple 100 Hz (mV peak): supply %.1f, filtered supply %.2f, output unfiltered %.1f, output filtered %.2f; signal 1 kHz out %.1f / %.1f mV (in 10 mV)\n', ...
    1e3*h100(vr), 1e3*h100(vf), 1e3*h100(va), 1e3*h100(vb), 1e3*h1k(va), 1e3*h1k(vb));
[f, ax] = newFig(2, [1 1]); x = @(s) 1e3*(s.t - 0.3);
plot(ax(1), x(va), va.y - mean(va.y), 'Color', C('red')); plot(ax(1), x(vr), vr.y - mean(vr.y), ':', 'Color', C('dark'));
xlim(ax(1), [0 30]); ylim(ax(1), [-0.32 0.36]); ylabel(ax(1), 'V (ac part)');
legend(ax(1), {'collector, R_C fed straight from the rail', 'rail ripple 100 mV peak, 100 Hz'}, 'Location', 'north', 'Orientation', 'horizontal', 'Box', 'off');
mark(ax(1), 2.5, interp1(va.t, va.y, 0.3025) - mean(va.y), sprintf('100 Hz ripple at the output: %.0f mV peak', 1e3*h100(va)), 0.05, -0.38, C('red'));
plot(ax(2), x(vb), vb.y - mean(vb.y), 'Color', C('blue'));
xlim(ax(2), [0 30]); ylim(ax(2), [-0.25 0.32]); ylabel(ax(2), 'V (ac part)'); xlabel(ax(2), 'time (ms), 10 mV 1 kHz signal at the input');
mark(ax(2), 12.25, interp1(vb.t, vb.y, 0.31225) - mean(vb.y), sprintf('100 \\Omega + 470 µF filter: ripple %.1f mV peak, signal %.0f mV peak', 1e3*h100(vb), 1e3*h1k(vb)), 0.04, 0.25, C('blue'));
ttl(f, 'Q2.23  CE amplifier (gain 10) on a +20 V rail with 100 mV of 100 Hz ripple: unfiltered vs RC-filtered');
footer(f, m); exportFig(f, cfg, 'q2_23');
end

% =========================================================================
%  Q2.24  Transconductance stage as a coil driver: 0-1.5 V control -> 0-0.9 A through a 6 ohm coil (RE = 1 ohm)
% =========================================================================
function q24(cfg)
m = newModel('q2_24_coil_driver');
add(m, 'Vcc', lib('V'), 'v0', '12'); w0(m, 'Vcc:R1', 'GND:L1');
add(m, 'Vin', lib('CV')); w0(m, 'Vin:R2', 'GND:L1'); drive(m, 'vin', 'Vin:R1', [0 0; 1 3.2], 'V');
npn(m, 'Q', 'BF', '60', 'IS', '1e-12', 'RC', '0.05', 'RB', '1');
add(m, 'Rb', lib('R'), 'R', '10'); add(m, 'RE', lib('R'), 'R', '1'); add(m, 'Rcoil', lib('R'), 'R', '6');
w0(m, 'Vin:L1', 'Rb:L1'); w0(m, 'Rb:R1', 'Q:L1'); iM(m, 'i', 'Vcc:L1', 'Rcoil:L1'); w0(m, 'Rcoil:R1', 'Q:R1');
w0(m, 'Q:R2', 'RE:L1'); w0(m, 'RE:R1', 'GND:L1');
vM(m, 'vi', 'Vin:L1', 'GND:L1'); vM(m, 'vce', 'Q:R1', 'Q:R2');
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); vi = cut(sig(o, 'vi'), 0.005); i = cut(sig(o, 'i'), 0.005); vce = cut(sig(o, 'vce'), 0.005);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
P = i.y.*vce.y; [Pm, kp] = max(P); at = @(s, x) interp1(vi.y, s.y, x);
d = diff(i.y)./diff(vi.y); gm = interp1(vi.y(1:end-1), d, 1.2);
ks = find(vce.y < 0.3, 1);
fprintf('I at 1.0/1.5 V in: %.3f / %.3f A; gm at 1.2 V %.3f A/V; max P %.2f W at I %.3f A (Vin %.2f V); saturates at Vin %.2f V, I %.3f A\n', ...
    at(i, 1.0), at(i, 1.5), gm, Pm, i.y(kp), vi.y(kp), vi.y(ks), i.y(ks));
[f, ax] = newFig(2, [1.1 1]);
plot(ax(1), vi.y, i.y, 'Color', C('blue')); plot(ax(1), vi.y, max(vi.y - 0.7, 0)/1, ':', 'Color', C('gray'));
xlim(ax(1), [0 3.2]); ylim(ax(1), [0 2.2]); ylabel(ax(1), 'coil current (A)');
legend(ax(1), {'simulated', 'ideal (V_{in} - 0.7 V)/R_E'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 1.2, at(i, 1.2), sprintf('g_m = \\DeltaI/\\DeltaV = %.2f A/V (\\approx 1/R_E)', gm), 0.04, -0.12, C('blue'));
mark(ax(1), vi.y(ks), i.y(ks), sprintf('saturates: %.2f A = 12 V/(6 + 1 \\Omega + ...)', i.y(ks)), -0.05, 0.22, C('red'));
plot(ax(2), vi.y, P, 'Color', C('red')); xlim(ax(2), [0 3.2]); ylim(ax(2), [0 6.5]); ylabel(ax(2), 'P_{transistor} (W)'); xlabel(ax(2), 'control voltage V_{in} (V)');
mark(ax(2), vi.y(kp), Pm, sprintf('%.2f W at %.2f A (half the supply across the coil)', Pm, i.y(kp)), 0.04, -0.1, C('red'));
ttl(f, 'Q2.24  NPN transconductance stage as a coil driver: 12 V, 6 \Omega coil, R_E = 1 \Omega');
footer(f, m); exportFig(f, cfg, 'q2_24');
end

% =========================================================================
%  Q2.25  DC troubleshooting of the CE stage of Q2.21: node voltages for typical faults
% =========================================================================
function q25(cfg)
m = newModel('q2_25_ce_faults');
add(m, 'Vcc', lib('V'), 'v0', '20'); w0(m, 'Vcc:R1', 'GND:L1');
npn(m, 'Q', 'BF', '100');
add(m, 'R1', lib('R'), 'R', '110e3'); add(m, 'R2', lib('R'), 'R', '10e3'); add(m, 'RC', lib('R'), 'R', '10e3'); add(m, 'RE', lib('R'), 'R', '1000');
add(m, 'Rce', lib('R'), 'R', '1e12');
w0(m, 'Vcc:L1', 'R1:L1'); w0(m, 'R1:R1', 'Q:L1'); w0(m, 'R2:L1', 'Q:L1'); w0(m, 'R2:R1', 'GND:L1');
w0(m, 'Vcc:L1', 'RC:L1'); w0(m, 'RC:R1', 'Q:R1'); w0(m, 'Q:R2', 'RE:L1'); w0(m, 'RE:R1', 'GND:L1');
w0(m, 'Rce:L1', 'Q:R1'); w0(m, 'Rce:R1', 'Q:R2');
vM(m, 'vb', 'Q:L1', 'GND:L1'); vM(m, 've', 'Q:R2', 'GND:L1'); vM(m, 'vc', 'Q:R1', 'GND:L1');
setSim(m, 1e-3, 'MaxStep', '1e-5');
fl = {'good board', 'R2 (10k) open', 'R1 (110k) open', 'R_E open', 'C-E short', 'R_C open'};
set1 = {{}, {'R2', 'R', '1e12'}, {'R1', 'R', '1e12'}, {'RE', 'R', '1e12'}, {'Rce', 'R', '0.5'}, {'RC', 'R', '1e12'}};
V = zeros(numel(fl), 3);
for k = 1:numel(fl)
    for b = {'R1', '110e3'; 'R2', '10e3'; 'RE', '1000'; 'RC', '10e3'; 'Rce', '1e12'}', set_param([m '/' b{1}], 'R', b{2}); end
    if ~isempty(set1{k}), set_param([m '/' set1{k}{1}], set1{k}{2}, set1{k}{3}); end
    o = sim(m); b = sig(o, 'vb'); e = sig(o, 've'); c = sig(o, 'vc'); V(k, :) = [b.y(end) e.y(end) c.y(end)];
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:numel(fl), fprintf('%-16s VB %6.2f  VE %6.2f  VC %6.2f\n', fl{k}, V(k, 1), V(k, 2), V(k, 3)); end
[f, ax] = newFig(1, 1.7);
b = bar(ax, V, 0.85, 'EdgeColor', 'none'); b(1).FaceColor = C('green'); b(2).FaceColor = C('orange'); b(3).FaceColor = C('blue');
set(ax, 'XTick', 1:numel(fl), 'XTickLabel', fl); xlim(ax, [0.4 numel(fl) + 0.6]); ylim(ax, [0 23]); ylabel(ax, 'DC voltage to ground (V)');
legend(ax, {'V_B', 'V_E', 'V_C'}, 'Location', 'northwest', 'Orientation', 'horizontal', 'Box', 'off');
for k = 1:numel(fl)
    for j = 1:3
        text(ax, k + (j - 2)*0.283, V(k, j) + 0.6, sprintf('%.1f', V(k, j)), 'HorizontalAlignment', 'center', 'FontSize', 7.2, 'Color', C('dark'));
    end
end
ttl(f, 'Q2.25  DC readings of the CE stage (+20 V, 110 k/10 k, R_C 10 k, R_E 1 k) for common faults');
footer(f, m); exportFig(f, cfg, 'q2_25');
end

% =========================================================================
%  Q2.26  Ebers-Moll: IC vs VBE on a log scale (60 mV/decade, 18 mV doubles the current)
% =========================================================================
function q26(cfg)
m = newModel('q2_26_ic_vs_vbe');
npn(m, 'Q', 'BF', '100', 'IS', '1e-14', 'VAF', '1e4');
add(m, 'Vb', lib('CV')); add(m, 'Vc', lib('V'), 'v0', '5');
iM(m, 'ib', 'Vb:L1', 'Q:L1'); w0(m, 'Vb:R2', 'GND:L1'); iM(m, 'ic', 'Vc:L1', 'Q:R1'); w0(m, 'Vc:R1', 'GND:L1'); w0(m, 'Q:R2', 'GND:L1');
drive(m, 'vb', 'Vb:R1', [0 0.40; 1 0.80], 'V'); vM(m, 'v', 'Vb:L1', 'GND:L1');
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = cut(sig(o, 'v'), 0.005); ic = cut(sig(o, 'ic'), 0.005); ib = cut(sig(o, 'ib'), 0.005);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ok = ic.y > 1e-10; vv = v.y(ok); I = ic.y(ok);
V1 = interp1(log10(I), vv, -3); V10 = interp1(log10(I), vv, -2); V100u = interp1(log10(I), vv, -4); V2 = interp1(log10(I), vv, log10(2e-3));
fprintf('VBE at 100 uA %.4f, 1 mA %.4f, 2 mA %.4f, 10 mA %.4f V; per decade %.1f mV; doubling %.1f mV; beta at 1 mA %.1f; gm at 1 mA %.1f mS\n', ...
    V100u, V1, V2, V10, 1e3*(V10 - V1), 1e3*(V2 - V1), 1e-3/interp1(vv, ib.y(ok), V1), 1e3*1e-3/0.025693);
[f, ax] = newFig(1, 1.6);
semilogy(ax, vv, I, 'Color', C('blue')); semilogy(ax, vv, ib.y(ok), '--', 'Color', C('red'));
set(ax, 'YScale', 'log'); xlim(ax, [0.4 0.8]); ylim(ax, [1e-9 0.1]); ylabel(ax, 'current (A)'); xlabel(ax, 'V_{BE} (V)');
legend(ax, {'I_C', 'I_B = I_C/\beta'}, 'Location', 'northwest', 'Box', 'off');
for d = [-4 -3 -2]
    vd = interp1(log10(I), vv, d); plot(ax, vd, 10^d, 'o', 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w', 'MarkerSize', 5, 'HandleVisibility', 'off');
    text(ax, vd + 0.006, 10^d/2.2, sprintf('%.0f mV', 1e3*vd), 'Color', C('blue'), 'FontSize', 7.8);
end
text(ax, 0.6, 3e-8, {sprintf('one decade of I_C per %.1f mV of V_{BE}', 1e3*(V10 - V1)), sprintf('I_C doubles every %.1f mV', 1e3*(V2 - V1)), sprintf('g_m = I_C/V_T = %.0f mS at 1 mA (r_e = %.1f \\Omega)', 1e3*1e-3/0.025693, 25.693)}, 'FontSize', 8, 'Color', C('dark'));
ttl(f, 'Q2.26  Ebers-Moll: I_C = I_S e^{V_{BE}/V_T} (I_S = 10^{-14} A, 25 °C), log scale');
footer(f, m); exportFig(f, cfg, 'q2_26');
end

% =========================================================================
%  Q2.27  Thermal runaway: power NPN at fixed V_BE vs with a 2 ohm emitter resistor (10 V, Rth 40 K/W)
% =========================================================================
function q27(cfg)
m = newModel('q2_27_thermal_runaway');
add(m, 'Vcc', lib('V'), 'v0', '10'); w0(m, 'Vcc:R1', 'GND:L1');
npn(m, 'Qa', 'BF', '50', 'IS', '1e-12', 'RB', '0.5', 'RC', '0.05'); add(m, 'Vba', lib('V'), 'v0', '0.6');
w0(m, 'Vba:R1', 'GND:L1'); w0(m, 'Vba:L1', 'Qa:L1'); iM(m, 'ia', 'Vcc:L1', 'Qa:R1'); w0(m, 'Qa:R2', 'GND:L1');
npn(m, 'Qb', 'BF', '50', 'IS', '1e-12', 'RB', '0.5', 'RC', '0.05'); add(m, 'Vbb', lib('V'), 'v0', '0.7'); add(m, 'RE', lib('R'), 'R', '2');
w0(m, 'Vbb:R1', 'GND:L1'); w0(m, 'Vbb:L1', 'Qb:L1'); iM(m, 'ib', 'Vcc:L1', 'Qb:R1'); w0(m, 'Qb:R2', 'RE:L1'); w0(m, 'RE:R1', 'GND:L1');
vM(m, 'veb', 'Qb:R2', 'GND:L1');
setSim(m, 1e-3, 'MaxStep', '1e-5');
% set both to 50 mA at 25 C (search the base voltages)
for q = {'Qa', 'Qb'}, set_param([m '/' q{1}], 'TdeviceEquCoeff', '25'); end
va = 0.55; vb = 0.75;
for it = 1:25
    set_param([m '/Vba'], 'v0', sprintf('%.6f', va)); set_param([m '/Vbb'], 'v0', sprintf('%.6f', vb));
    o = sim(m); a = sig(o, 'ia'); b = sig(o, 'ib');
    va = va + 0.025693*log(0.05/a.y(end)); vb = vb + (0.05 - b.y(end))*2.2;
end
fprintf('base voltages for 50 mA at 25 C: fixed %.4f V, degenerated %.4f V\n', va, vb);
Tv = 25:5:150; Ia = Tv; Ib = Tv; Pa = Tv; Pb = Tv; Rth = 40; Ta = 25;
for k = 1:numel(Tv)
    for q = {'Qa', 'Qb'}, set_param([m '/' q{1}], 'TdeviceEquCoeff', num2str(Tv(k))); end
    o = sim(m); a = sig(o, 'ia'); b = sig(o, 'ib'); e = sig(o, 'veb');
    Ia(k) = a.y(end); Ib(k) = b.y(end); Pa(k) = Ia(k)*10; Pb(k) = Ib(k)*(10 - e.y(end));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Ja = Ta + Rth*Pa; Jb = Ta + Rth*Pb;
kb = find(Jb - Tv < 0, 1); Teq = interp1(Jb(kb-1:kb) - Tv(kb-1:kb), Tv(kb-1:kb), 0); Ieq = interp1(Tv, Ib, Teq);
fprintf('T: %s\n Ia mA: %s\n Ib mA: %s\n degenerated equilibrium Tj = %.1f C, IC = %.1f mA; fixed-VBE: Ia doubles every %.1f C\n', sprintf('%6d', Tv), sprintf('%6.0f', 1e3*Ia), sprintf('%6.1f', 1e3*Ib), Teq, 1e3*Ieq, 10*log(2)/log(Ia(3)/Ia(1)));
[f, ax] = newFig(2, [1 1.1]);
semilogy(ax(1), Tv, 1e3*Ia, '-o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 3.5); semilogy(ax(1), Tv, 1e3*Ib, '-o', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 3.5);
set(ax(1), 'YScale', 'log', 'YTick', [30 100 300 1000 3000 10000]); xlim(ax(1), [20 155]); ylim(ax(1), [30 2e4]); ylabel(ax(1), 'I_C (mA)');
legend(ax(1), {'fixed V_{BE} (base held at a constant voltage)', 'base voltage + 2 \Omega emitter resistor'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 75, interp1(Tv, 1e3*Ia, 75), sprintf('x%.0f from 25 to 75 °C', Ia(Tv == 75)/Ia(1)), 0.04, 0.05, C('red'));
mark(ax(1), 150, 1e3*Ib(end), sprintf('%.0f mA at 150 °C', 1e3*Ib(end)), -0.05, 0.2, C('blue'));
plot(ax(2), Tv, Tv, ':', 'Color', C('gray')); plot(ax(2), Tv, Ja, 'Color', C('red')); plot(ax(2), Tv, Jb, 'Color', C('blue'));
xlim(ax(2), [20 155]); ylim(ax(2), [0 300]); xlabel(ax(2), 'assumed junction temperature T_j (°C)'); ylabel(ax(2), 'T_a + R_{th} P (°C)');
legend(ax(2), {'T_j itself', 'fixed V_{BE}: heating it would cause', '2 \Omega R_E: heating it would cause'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(2), Teq, Teq, sprintf('stable point: T_j = %.0f °C, I_C = %.0f mA', Teq, 1e3*Ieq), 0.04, -0.2, C('blue'));
mark(ax(2), 45, interp1(Tv, Ja, 45), 'always above T_j: runaway', 0.05, 0.05, C('red'));
ttl(f, 'Q2.27  Power NPN at 50 mA, 10 V, R_{th} = 40 K/W: fixed V_{BE} runs away, emitter degeneration settles');
footer(f, m); exportFig(f, cfg, 'q2_27');
end

% =========================================================================
%  Q2.28  Small-signal limits: g_m = IC/VT; a 10 mV base wiggle at 1 mA gives a lopsided collector current
% =========================================================================
function q28(cfg)
m = newModel('q2_28_gm_nonlinearity'); T = 3e-3;
npn(m, 'Q', 'BF', '100', 'IS', '1e-14', 'VAF', '1e4');
add(m, 'Vb', lib('CV')); add(m, 'Vc', lib('V'), 'v0', '5');
w0(m, 'Vb:L1', 'Q:L1'); w0(m, 'Vb:R2', 'GND:L1'); iM(m, 'ic', 'Vc:L1', 'Q:R1'); w0(m, 'Vc:R1', 'GND:L1'); w0(m, 'Q:R2', 'GND:L1');
vb0 = 0.025693*log(1e-3/1e-14);
t = linspace(0, T, 6001)'; drive(m, 'vb', 'Vb:R1', [t vb0 + 0.001*sin(2*pi*1e3*t)], 'V');
setSim(m, T, 'MaxStep', '2e-6');
hws = get_param(m, 'ModelWorkspace'); am = [0.001 0.010]; r = struct();
for k = 1:2
    assignin(hws, 'u_vb', [t vb0 + am(k)*sin(2*pi*1e3*t)]);
    o = sim(m); r(k).ic = cut(sig(o, 'ic'), 1e-3);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2
    i0 = 1e-3*1.0; up = max(r(k).ic.y)/i0 - 1; dn = 1 - min(r(k).ic.y)/i0;
    fprintf('%.0f mV peak: IC %.4f..%.4f mA (+%.1f %% / -%.1f %%), mean %.4f mA\n', 1e3*am(k), 1e3*min(r(k).ic.y), 1e3*max(r(k).ic.y), 100*up, 100*dn, 1e3*mean(r(k).ic.y));
end
[f, ax] = newFig(2, [1 1]); x = @(s) 1e3*(s.t - 1e-3);
plot(ax(1), x(r(1).ic), 1e3*r(1).ic.y, 'Color', C('blue')); yline(ax(1), 1, ':', 'Color', C('gray'));
xlim(ax(1), [0 2]); ylim(ax(1), [0.94 1.07]); ylabel(ax(1), 'I_C (mA)');
mark(ax(1), 0.25, 1e3*max(r(1).ic.y), sprintf('1 mV peak: \\pm%.1f %% (g_m = 38.9 mS, linear)', 100*(max(r(1).ic.y)/1e-3 - 1)), 0.04, 0.0, C('blue'));
plot(ax(2), x(r(2).ic), 1e3*r(2).ic.y, 'Color', C('red')); yline(ax(2), 1, ':', 'Color', C('gray'));
xlim(ax(2), [0 2]); ylim(ax(2), [0.5 1.7]); ylabel(ax(2), 'I_C (mA)'); xlabel(ax(2), 'time (ms), V_{BE} = 0.710 V + sine (1 mA bias)');
mark(ax(2), 0.25, 1e3*max(r(2).ic.y), sprintf('10 mV peak: +%.0f %%', 100*(max(r(2).ic.y)/1e-3 - 1)), 0.04, -0.05, C('red'));
mark(ax(2), 0.75, 1e3*min(r(2).ic.y), sprintf('-%.0f %%: the exponential distorts', 100*(1 - min(r(2).ic.y)/1e-3)), 0.04, 0.1, C('red'));
ttl(f, 'Q2.28  Collector current of a 1 mA transistor driven by a 1 mV and a 10 mV base-emitter sine');
footer(f, m); exportFig(f, cfg, 'q2_28');
end

% =========================================================================
%  Q2.29  RF rectification: 1 MHz AM interference (50 mV, 1 kHz) on the base of a 1 mA stage
% =========================================================================
function q29(cfg)
m = newModel('q2_29_rf_rectification'); T = 4e-3;
add(m, 'Vcc', lib('V'), 'v0', '10'); w0(m, 'Vcc:R1', 'GND:L1');
t = linspace(0, T, 160001)'; rf = 0.02*(1 + 0.8*sin(2*pi*1e3*t)).*sin(2*pi*1e6*t);
add(m, 'Vrf', lib('CV')); w0(m, 'Vrf:R2', 'GND:L1'); drive(m, 'rf', 'Vrf:R1', [t rf], 'V');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k}; npn(m, ['Q' s], 'BF', '100');
    add(m, ['Vb' s], lib('V'), 'v0', '1.65'); add(m, ['Rb' s], lib('R'), 'R', '4700'); add(m, ['RE' s], lib('R'), 'R', '1000');
    add(m, ['CE' s], lib('C'), 'c', '10e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0.95'); add(m, ['RC' s], lib('R'), 'R', '4700');
    add(m, ['Cc' s], lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '-1.6');
    w0(m, ['Vb' s ':R1'], 'GND:L1'); w0(m, ['Vb' s ':L1'], ['Rb' s ':L1']); w0(m, ['Rb' s ':R1'], ['Q' s ':L1']);
    w0(m, ['Q' s ':R2'], ['RE' s ':L1']); w0(m, ['RE' s ':R1'], 'GND:L1'); w0(m, ['Q' s ':R2'], ['CE' s ':L1']); w0(m, ['CE' s ':R1'], 'GND:L1');
    w0(m, 'Vcc:L1', ['RC' s ':L1']); w0(m, ['RC' s ':R1'], ['Q' s ':R1']);
    % output low-pass 10 kHz (audio band) to see the demodulated tone
    add(m, ['Rl' s], lib('R'), 'R', '1000'); add(m, ['Cl' s], lib('C'), 'c', '16e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '5.3');
    w0(m, ['Q' s ':R1'], ['Rl' s ':L1']); w0(m, ['Rl' s ':R1'], ['Cl' s ':L1']); w0(m, ['Cl' s ':R1'], 'GND:L1');
    vM(m, ['o' s], ['Cl' s ':L1'], 'GND:L1');
end
% a: RF coupled straight to the base; b: through 1 k + 1 nF RC filter at the base
w0(m, 'Vrf:L1', 'Cca:L1'); w0(m, 'Cca:R1', 'Qa:L1');
add(m, 'Rf', lib('R'), 'R', '1000'); add(m, 'Cf', lib('C'), 'c', '2.2e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '1.6');
w0(m, 'Vrf:L1', 'Ccb:L1'); w0(m, 'Ccb:R1', 'Rf:L1'); w0(m, 'Rf:R1', 'Qb:L1'); w0(m, 'Qb:L1', 'Cf:L1'); w0(m, 'Cf:R1', 'GND:L1');
vM(m, 'vrf', 'Vrf:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2.5e-8');
o = sim(m); oa = cut(sig(o, 'oa'), 2e-3); ob = cut(sig(o, 'ob'), 2e-3); vrf = cut(sig(o, 'vrf'), 2e-3);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tt = linspace(2.0005e-3, 3.9995e-3, 20001)';
h1 = @(s) 2*abs(mean((interp1(s.t, s.y, tt) - mean(interp1(s.t, s.y, tt))).*exp(-1j*2*pi*1e3*tt)));
fprintf('demodulated 1 kHz at the output: unfiltered %.1f mV peak (DC %.3f V), with RC filter %.2f mV peak (DC %.3f V)\n', 1e3*h1(oa), mean(oa.y), 1e3*h1(ob), mean(ob.y));
[f, ax] = newFig(2, [0.8 1.2]); x = @(s) 1e3*(s.t - 2e-3);
plot(ax(1), x(vrf), 1e3*vrf.y, 'Color', C('gray'), 'LineWidth', 0.5);
xlim(ax(1), [0 2]); ylim(ax(1), [-40 48]); ylabel(ax(1), 'RF at the input (mV)');
text(ax(1), 0.55, 42, '1 MHz carrier, 20 mV, 80 % AM at 1 kHz (e.g. a nearby transmitter)', 'FontSize', 7.8, 'Color', C('dark'));
plot(ax(2), x(oa), 1e3*(oa.y - mean(oa.y)), 'Color', C('red')); plot(ax(2), x(ob), 1e3*(ob.y - mean(ob.y)), 'Color', C('blue'));
xlim(ax(2), [0 2]); ylim(ax(2), [-1.6*1e3*h1(oa) 2.2*1e3*h1(oa)]); ylabel(ax(2), 'audio-band output (mV, ac)'); xlabel(ax(2), 'time (ms)');
legend(ax(2), {'RF straight onto the base', '1 k\Omega + 2.2 nF RF filter at the base'}, 'Location', 'north', 'Orientation', 'horizontal', 'Box', 'off');
mark(ax(2), 0.25, 1e3*(interp1(oa.t, oa.y, 2.25e-3) - mean(oa.y)), sprintf('demodulated 1 kHz tone: %.0f mV peak', 1e3*h1(oa)), 0.04, 0.12, C('red'));
mark(ax(2), 1.25, 1e3*(interp1(ob.t, ob.y, 3.25e-3) - mean(ob.y)), sprintf('filtered: %.1f mV peak', 1e3*h1(ob)), 0.04, -0.15, C('blue'));
ttl(f, 'Q2.29  A 1 mA CE stage (emitter bypassed) picks up AM radio: the B-E junction demodulates RF');
footer(f, m); exportFig(f, cfg, 'q2_29');
end

% =========================================================================
%  Q2.30  Delta-VBE thermometer: one transistor at 10 uA and 100 uA, 0-125 C
% =========================================================================
function q30(cfg)
m = newModel('q2_30_delta_vbe');
nm = {'a', 'b'}; iv = {'10e-6', '100e-6'};
for k = 1:2
    s = nm{k}; npn(m, ['Q' s], 'BF', '100');
    add(m, ['I' s], lib('CI')); w0(m, ['I' s ':L1'], ['Q' s ':R1']); w0(m, ['I' s ':R2'], 'GND:L1');
    w0(m, ['Q' s ':R1'], ['Q' s ':L1']); w0(m, ['Q' s ':R2'], 'GND:L1');
    add(m, ['K' s], 'simulink/Sources/Constant', 'Value', iv{k}); add(m, ['S2PS_' s], 'nesl_utility/Simulink-PS Converter', 'Unit', 'A');
    add_line(m, ['K' s '/1'], ['S2PS_' s '/1']); w0(m, ['S2PS_' s ':R1'], ['I' s ':R1']);
    vM(m, ['v' s], ['Q' s ':L1'], 'GND:L1');
end
setSim(m, 1e-3, 'MaxStep', '1e-5');
Tv = 0:12.5:125; Va = Tv; Vb = Tv;
for k = 1:numel(Tv)
    for q = {'Qa', 'Qb'}, set_param([m '/' q{1}], 'TdeviceEquCoeff', num2str(Tv(k))); end
    o = sim(m); a = sig(o, 'va'); b = sig(o, 'vb'); Va(k) = abs(a.y(end)); Vb(k) = abs(b.y(end));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
dV = Vb - Va; th = 8.617e-5*(Tv + 273.15)*log(10);
fprintf('T: %s\n VBE(100u): %s\n dVBE mV: %s\n theory mV: %s\n VBE tempco %.2f mV/C; dVBE slope %.4f mV/C\n', sprintf('%7.1f', Tv), sprintf('%7.4f', Vb), sprintf('%7.2f', 1e3*dV), sprintf('%7.2f', 1e3*th), ...
    1e3*(Vb(end) - Vb(1))/125, 1e3*(dV(end) - dV(1))/125);
if Va(1) > Vb(1), dV = -dV; end
[f, ax] = newFig(2, [1 1]);
plot(ax(1), Tv, 1e3*Vb, '-o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4); plot(ax(1), Tv, 1e3*Va, '-o', 'Color', C('orange'), 'MarkerFaceColor', C('orange'), 'MarkerSize', 4);
xlim(ax(1), [-5 130]); ylim(ax(1), [300 800]); ylabel(ax(1), 'V_{BE} (mV)');
legend(ax(1), {'I_C = 100 µA', 'I_C = 10 µA'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 62.5, 1e3*interp1(Tv, Vb, 62.5), sprintf('V_{BE}: %.2f mV/°C (CTAT)', 1e3*(Vb(end) - Vb(1))/125), -0.05, -0.25, C('red'));
plot(ax(2), Tv, 1e3*abs(dV), '-o', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 4); plot(ax(2), Tv, 1e3*th, ':', 'Color', C('dark'));
xlim(ax(2), [-5 130]); ylim(ax(2), [50 82]); ylabel(ax(2), '\DeltaV_{BE} (mV)'); xlabel(ax(2), 'temperature (°C)');
legend(ax(2), {'simulated V_{BE}(100 µA) - V_{BE}(10 µA)', '(kT/q) ln 10'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(2), 25, 1e3*interp1(Tv, abs(dV), 25), sprintf('%.2f mV at 25 °C', 1e3*interp1(Tv, abs(dV), 25)), 0.04, -0.15, C('blue'));
mark(ax(2), 125, 1e3*abs(dV(end)), sprintf('+%.3f mV/°C, proportional to T (PTAT)', 1e3*(abs(dV(end)) - abs(dV(1)))/125), -0.05, -0.2, C('blue'));
ttl(f, 'Q2.30  One transistor at 10 µA and 100 µA: V_{BE} falls with T, \DeltaV_{BE} rises exactly with T');
footer(f, m); exportFig(f, cfg, 'q2_30');
end

% =========================================================================
%  Q2.31  Grounded-emitter stage (RC 5 k, +10 V, 1 mA) vs 225 ohm emitter degeneration: linearity
% =========================================================================
function q31(cfg)
m = newModel('q2_31_ce_linearity'); T = 3e-3;
add(m, 'Vcc', lib('V'), 'v0', '10'); w0(m, 'Vcc:R1', 'GND:L1');
t = linspace(0, T, 6001)'; tri = 2/pi*asin(sin(2*pi*1e3*t));
nm = {'a', 'b'}; re = {'1e-3', '225'};
for k = 1:2
    s = nm{k}; npn(m, ['Q' s], 'BF', '100', 'VAF', '1e4');
    add(m, ['Vb' s], lib('CV')); add(m, ['RC' s], lib('R'), 'R', '5000'); add(m, ['RE' s], lib('R'), 'R', re{k});
    w0(m, ['Vb' s ':R2'], 'GND:L1'); w0(m, ['Vb' s ':L1'], ['Q' s ':L1']); w0(m, 'Vcc:L1', ['RC' s ':L1']); w0(m, ['RC' s ':R1'], ['Q' s ':R1']);
    w0(m, ['Q' s ':R2'], ['RE' s ':L1']); w0(m, ['RE' s ':R1'], 'GND:L1');
    vM(m, ['v' s], ['Q' s ':R1'], 'GND:L1');
    drive(m, ['b' s], ['Vb' s ':R1'], [t 0.7 + 0*t], 'V');
end
setSim(m, T, 'MaxStep', '2e-6');
hws = get_param(m, 'ModelWorkspace');
% find the base bias for VC = 5 V in each stage (bisection on a DC run)
vb = [0.6 0.85]; amp = [0.015 0.15]; bias = [0 0];
for k = 1:2
    lo = vb(k) - 0.15; hi = vb(k) + 0.15;
    for it = 1:30
        mid = (lo + hi)/2; assignin(hws, ['u_b' nm{k}], [t mid + 0*t]); assignin(hws, ['u_b' nm{3 - k}], [t 0.5 + 0*t]);
        set_param(m, 'StopTime', '1e-4'); o = sim(m); v = sig(o, ['v' nm{k}]);
        if v.y(end) > 5, lo = mid; else, hi = mid; end
    end
    bias(k) = mid;
end
set_param(m, 'StopTime', sprintf('%.12g', T));
for k = 1:2, assignin(hws, ['u_b' nm{k}], [t bias(k) + amp(k)*tri]); end
o = sim(m); va = cut(sig(o, 'va'), 1e-3); vb2 = cut(sig(o, 'vb'), 1e-3);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ga = (max(va.y) - min(va.y))/(2*amp(1)); gb = (max(vb2.y) - min(vb2.y))/(2*amp(2));
% incremental gain near the two ends of the swing
tt = va.t; d = gradient(va.y)./gradient(interp1(t, amp(1)*tri, tt));
gl = median(d(va.y > max(va.y) - 1.2 & va.y < max(va.y) - 0.4 & isfinite(d))); gh = median(d(va.y > min(va.y) + 0.4 & va.y < min(va.y) + 1.2 & isfinite(d)));
db = gradient(vb2.y)./gradient(interp1(t, amp(2)*tri, vb2.t)); gbl = median(db(vb2.y > max(vb2.y) - 1.2 & vb2.y < max(vb2.y) - 0.4 & isfinite(db))); gbh = median(db(vb2.y > min(vb2.y) + 0.4 & vb2.y < min(vb2.y) + 1.2 & isfinite(db)));
fprintf('bias VB %.4f / %.4f V; grounded: out %.2f..%.2f V (avg gain %.0f, local %.0f at 8.5 V, %.0f at 1.5 V); degenerated: %.2f..%.2f V (avg %.1f, local %.1f / %.1f)\n', ...
    bias(1), bias(2), min(va.y), max(va.y), ga, abs(gl), abs(gh), min(vb2.y), max(vb2.y), gb, abs(gbl), abs(gbh));
[f, ax] = newFig(2, [1 1]); x = @(s) 1e3*(s.t - 1e-3);
plot(ax(1), x(va), va.y, 'Color', C('red')); plot(ax(1), 1e3*(t - 1e-3), 5 - 5*tri, ':', 'Color', C('gray'));
xlim(ax(1), [0 2]); ylim(ax(1), [-0.3 11.5]); ylabel(ax(1), 'V_C (V)');
legend(ax(1), {'grounded emitter, 15 mV peak triangle in', 'a linear output would be this'}, 'Location', 'north', 'Orientation', 'horizontal', 'Box', 'off');
mark(ax(1), 0.62, interp1(va.t, va.y, 1.62e-3), sprintf('gain %.0f near the top (low I_C)', abs(gl)), 0.04, 0.08, C('red'));
mark(ax(1), 0.12, interp1(va.t, va.y, 1.12e-3), sprintf('gain %.0f near the bottom (high I_C)', abs(gh)), 0.04, -0.06, C('red'));
plot(ax(2), x(vb2), vb2.y, 'Color', C('blue')); plot(ax(2), 1e3*(t - 1e-3), 5 - gb*amp(2)*tri, ':', 'Color', C('gray'));
xlim(ax(2), [0 2]); ylim(ax(2), [-0.3 11.5]); ylabel(ax(2), 'V_C (V)'); xlabel(ax(2), 'time (ms)');
legend(ax(2), {'225 \Omega emitter resistor, 150 mV peak triangle in', 'linear reference'}, 'Location', 'north', 'Orientation', 'horizontal', 'Box', 'off');
mark(ax(2), 0.62, interp1(vb2.t, vb2.y, 1.62e-3), sprintf('gain %.1f top, %.1f bottom: straight', abs(gbl), abs(gbh)), 0.04, -0.06, C('blue'));
ttl(f, 'Q2.31  CE stage, R_C = 5 k\Omega, +10 V, 1 mA: grounded emitter vs 225 \Omega emitter resistor');
footer(f, m); exportFig(f, cfg, 'q2_31');
end

% =========================================================================
%  Q2.32  Bias drift with temperature: grounded emitter (fixed VB) vs 1 k emitter resistor (bypassed)
% =========================================================================
function q32(cfg)
m = newModel('q2_32_bias_tempco');
add(m, 'Vcc', lib('V'), 'v0', '20'); w0(m, 'Vcc:R1', 'GND:L1');
npn(m, 'Qa', 'BF', '100'); add(m, 'R1a', lib('R'), 'R', '270e3'); add(m, 'R2a', lib('R'), 'R', '10e3'); add(m, 'RCa', lib('R'), 'R', '10e3');
w0(m, 'Vcc:L1', 'R1a:L1'); w0(m, 'R1a:R1', 'Qa:L1'); w0(m, 'R2a:L1', 'Qa:L1'); w0(m, 'R2a:R1', 'GND:L1');
w0(m, 'Vcc:L1', 'RCa:L1'); w0(m, 'RCa:R1', 'Qa:R1'); w0(m, 'Qa:R2', 'GND:L1');
npn(m, 'Qb', 'BF', '100'); add(m, 'R1b', lib('R'), 'R', '110e3'); add(m, 'R2b', lib('R'), 'R', '10e3'); add(m, 'RCb', lib('R'), 'R', '10e3'); add(m, 'REb', lib('R'), 'R', '1000');
w0(m, 'Vcc:L1', 'R1b:L1'); w0(m, 'R1b:R1', 'Qb:L1'); w0(m, 'R2b:L1', 'Qb:L1'); w0(m, 'R2b:R1', 'GND:L1');
w0(m, 'Vcc:L1', 'RCb:L1'); w0(m, 'RCb:R1', 'Qb:R1'); w0(m, 'Qb:R2', 'REb:L1'); w0(m, 'REb:R1', 'GND:L1');
vM(m, 'va', 'Qa:R1', 'GND:L1'); vM(m, 'vb', 'Qb:R1', 'GND:L1');
setSim(m, 1e-3, 'MaxStep', '1e-5');
% trim R1a so that VCa = 10 V at 25 C
set_param([m '/Qa'], 'TdeviceEquCoeff', '25'); set_param([m '/Qb'], 'TdeviceEquCoeff', '25');
lo = 150e3; hi = 400e3;
for it = 1:30
    mid = (lo + hi)/2; set_param([m '/R1a'], 'R', sprintf('%.6g', mid)); o = sim(m); a = sig(o, 'va');
    if a.y(end) > 10, hi = mid; else, lo = mid; end
end
fprintf('R1a trimmed to %.1f k for VC = 10 V at 25 C\n', mid/1e3);
Tv = 0:5:60; Va = Tv; Vb = Tv;
for k = 1:numel(Tv)
    for q = {'Qa', 'Qb'}, set_param([m '/' q{1}], 'TdeviceEquCoeff', num2str(Tv(k))); end
    o = sim(m); a = sig(o, 'va'); b = sig(o, 'vb'); Va(k) = a.y(end); Vb(k) = b.y(end);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('T: %s\n VC grounded: %s\n VC with RE: %s\n', sprintf('%6d', Tv), sprintf('%6.2f', Va), sprintf('%6.2f', Vb));
[f, ax] = newFig(1, 1.6);
plot(ax, Tv, Va, '-o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4); plot(ax, Tv, Vb, '-o', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 4);
yline(ax, 10, ':', 'Color', C('gray'));
xlim(ax, [-3 63]); ylim(ax, [0 21]); ylabel(ax, 'quiescent collector voltage (V)'); xlabel(ax, 'transistor temperature (°C)');
legend(ax, {sprintf('grounded emitter, base from a divider (V_C = 10 V at 25 °C)'), 'same stage with 1 k\Omega emitter resistor (bypassed)'}, 'Location', 'southwest', 'Box', 'off');
mark(ax, 0, Va(1), sprintf('0 °C: %.1f V', Va(1)), 0.04, 0.0, C('red'));
k45 = find(Tv == 45); mark(ax, 45, Va(k45), sprintf('45 °C: %.1f V, already 2.9 V off', Va(k45)), 0.03, 0.12, C('red'));
mark(ax, 60, Vb(end), sprintf('%.1f-%.1f V over 0-60 °C', min(Vb), max(Vb)), -0.05, 0.12, C('blue'));
ttl(f, 'Q2.32  CE stage at 1 mA, R_C = 10 k\Omega, +20 V: quiescent point vs temperature');
footer(f, m); exportFig(f, cfg, 'q2_32');
end

% =========================================================================
%  Q2.33  Gain-of-50 stage with stable bias: RE split 180 ohm + 820 ohm bypassed by 100 uF (frequency response)
% =========================================================================
function q33(cfg)
m = newModel('q2_33_split_emitter');
add(m, 'Vcc', lib('V'), 'v0', '20'); w0(m, 'Vcc:R1', 'GND:L1');
add(m, 'Vs', lib('CV')); w0(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [0 0; 1 0], 'V');
delete_line(m, 'FW_vs/1', 'S2PS_vs/1'); add(m, 'Gs', 'simulink/Math Operations/Gain', 'Gain', '0.01'); add_line(m, 'FW_vs/1', 'Gs/1'); add_line(m, 'Gs/1', 'S2PS_vs/1');
npn(m, 'Q', 'BF', '100');
add(m, 'C1', lib('C'), 'c', '10e-6', 'c_unit', 'F'); add(m, 'R1', lib('R'), 'R', '110e3'); add(m, 'R2', lib('R'), 'R', '10e3');
add(m, 'RC', lib('R'), 'R', '10e3'); add(m, 'RE1', lib('R'), 'R', '180'); add(m, 'RE2', lib('R'), 'R', '820');
add(m, 'CE', lib('C'), 'c', '100e-6', 'c_unit', 'F');
w0(m, 'Vs:L1', 'C1:L1'); w0(m, 'C1:R1', 'Q:L1'); w0(m, 'Vcc:L1', 'R1:L1'); w0(m, 'R1:R1', 'Q:L1'); w0(m, 'R2:L1', 'Q:L1'); w0(m, 'R2:R1', 'GND:L1');
w0(m, 'Vcc:L1', 'RC:L1'); w0(m, 'RC:R1', 'Q:R1'); w0(m, 'Q:R2', 'RE1:L1'); w0(m, 'RE1:R1', 'RE2:L1'); w0(m, 'RE2:R1', 'GND:L1');
w0(m, 'RE1:R1', 'CE:L1'); w0(m, 'CE:R1', 'GND:L1');
vM(m, 'vi', 'Vs:L1', 'GND:L1'); vM(m, 'vo', 'Q:R1', 'GND:L1');
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); vq = sig(o, 'vo'); fprintf('quiescent VC %.2f V\n', vq.y(end));
assignin(get_param(m, 'ModelWorkspace'), 'u_vs', [0 0; 1 0]);
set_param([m '/CE'], 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0.77');
set_param([m '/C1'], 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '-1.59');
fq = logspace(0, 7.5, 31);
[Gv, Pv] = ac_sweep(m, fq, {'vo'}, 40);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
gdb = 20*log10(Gv); [gm, km] = max(Gv); f3l = interp1(gdb(1:km), fq(1:km), 20*log10(gm/sqrt(2)));
f3h = interp1(gdb(km:end), fq(km:end), 20*log10(gm/sqrt(2)));
fprintf('mid-band gain %.1f (%.1f dB) at %.0f Hz; gain at 1 Hz %.2f; -3 dB at %.1f Hz and %.0f kHz\n', gm, 20*log10(gm), fq(km), Gv(1), f3l, f3h/1e3);
[f, ax] = newFig(1, 1.6);
semilogx(ax, fq, gdb, '-o', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 3.5); set(ax, 'XScale', 'log');
xlim(ax, [1 3.5e7]); ylim(ax, [10 40]); ylabel(ax, 'gain (dB)'); xlabel(ax, 'frequency (Hz)');
yline(ax, 20*log10(10), ':', 'Color', C('gray')); text(ax, 1.3, 21.5, 'DC/low f: R_C/(R_{E1}+R_{E2}) \approx 10', 'Color', C('gray'), 'FontSize', 7.8);
text(ax, 1.3e2, 36, sprintf('mid-band: R_C/(R_{E1} + r_e) = %.0f (%.1f dB)', gm, 20*log10(gm)), 'Color', C('blue'), 'FontSize', 8);
plot(ax, f3l, 20*log10(gm/sqrt(2)), 'o', 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w'); text(ax, f3l*1.3, 20*log10(gm/sqrt(2)) - 2.2, sprintf('-3 dB at %.0f Hz (C_E bypass)', f3l), 'Color', C('red'), 'FontSize', 8);
plot(ax, f3h, 20*log10(gm/sqrt(2)), 'o', 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w'); text(ax, f3h/1.3, 20*log10(gm/sqrt(2)) - 2.2, sprintf('-3 dB at %.0f kHz (Miller, T2.12)', f3h/1e3), 'Color', C('red'), 'FontSize', 8, 'HorizontalAlignment', 'right');
ttl(f, 'Q2.33  Gain-of-50 CE stage: R_E = 180 \Omega + 820 \Omega bypassed by 100 µF, I_C \approx 1 mA');
footer(f, m); exportFig(f, cfg, 'q2_33');
end

% =========================================================================
%  Q2.34  Single Li-ion cell (4.2 -> 3.0 V): divider + RE bias vs collector-to-base feedback bias
% =========================================================================
function q34(cfg)
m = newModel('q2_34_battery_bias');
add(m, 'Vb', lib('CV')); w0(m, 'Vb:R2', 'GND:L1'); drive(m, 'vbat', 'Vb:R1', [0 2.8; 1 4.4], 'V');
npn(m, 'Qa', 'BF', '150'); add(m, 'R1a', lib('R'), 'R', '39e3'); add(m, 'R2a', lib('R'), 'R', '10e3'); add(m, 'RCa', lib('R'), 'R', '3000'); add(m, 'REa', lib('R'), 'R', '220');
w0(m, 'Vb:L1', 'R1a:L1'); w0(m, 'R1a:R1', 'Qa:L1'); w0(m, 'R2a:L1', 'Qa:L1'); w0(m, 'R2a:R1', 'GND:L1');
w0(m, 'Vb:L1', 'RCa:L1'); w0(m, 'RCa:R1', 'Qa:R1'); w0(m, 'Qa:R2', 'REa:L1'); w0(m, 'REa:R1', 'GND:L1');
npn(m, 'Qb', 'BF', '150'); add(m, 'RF', lib('R'), 'R', '220e3'); add(m, 'RCb', lib('R'), 'R', '3000');
w0(m, 'Vb:L1', 'RCb:L1'); w0(m, 'RCb:R1', 'Qb:R1'); w0(m, 'Qb:R1', 'RF:L1'); w0(m, 'RF:R1', 'Qb:L1'); w0(m, 'Qb:R2', 'GND:L1');
vM(m, 'v', 'Vb:L1', 'GND:L1'); vM(m, 'va', 'Qa:R1', 'GND:L1'); vM(m, 'vb', 'Qb:R1', 'GND:L1');
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = cut(sig(o, 'v'), 0.005); va = cut(sig(o, 'va'), 0.005); vb = cut(sig(o, 'vb'), 0.005);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
at = @(s, x) interp1(v.y, s.y, x);
fprintf('VC divider: %.2f / %.2f / %.2f V at 3.0/3.7/4.2; VC feedback: %.2f / %.2f / %.2f V\n', at(va, 3), at(va, 3.7), at(va, 4.2), at(vb, 3), at(vb, 3.7), at(vb, 4.2));
[f, ax] = newFig(1, 1.6);
plot(ax, v.y, va.y, 'Color', C('red')); plot(ax, v.y, vb.y, 'Color', C('blue')); plot(ax, v.y, v.y/2, ':', 'Color', C('gray'));
patch(ax, [3 4.2 4.2 3], [0 0 4.5 4.5], C('gray'), 'FaceAlpha', 0.06, 'EdgeColor', 'none');
xlim(ax, [2.8 4.4]); ylim(ax, [0 4.5]); ylabel(ax, 'quiescent collector voltage (V)'); xlabel(ax, 'battery voltage (V)');
legend(ax, {'divider 39 k/10 k + R_E 220 \Omega', 'collector-to-base feedback, R_F = 220 k\Omega', 'ideal: V_{bat}/2'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, 3.0, at(va, 3.0), sprintf('3.0 V: %.2f V, only %.2f V below the battery', at(va, 3.0), 3.0 - at(va, 3.0)), 0.04, 0.05, C('red'));
mark(ax, 4.2, at(va, 4.2), sprintf('4.2 V: %.2f V (moves the wrong way)', at(va, 4.2)), -0.05, -0.08, C('red'));
mark(ax, 3.7, at(vb, 3.7), sprintf('%.2f / %.2f / %.2f V at 3.0 / 3.7 / 4.2 V', at(vb, 3), at(vb, 3.7), at(vb, 4.2)), 0.02, 0.2, C('blue'));
ttl(f, 'Q2.34  CE stage from one Li-ion cell (R_C = 3 k\Omega): which bias survives 4.2 -> 3.0 V?');
footer(f, m); exportFig(f, cfg, 'q2_34');
end

% =========================================================================
%  Q2.35  Emitter bypass capacitor returned through a shared ground trace: 2 mV of ground noise x gain
% =========================================================================
function q35(cfg)
m = newModel('q2_35_bypass_ground'); T = 0.1;
add(m, 'Vcc', lib('V'), 'v0', '20'); w0(m, 'Vcc:R1', 'GND:L1');
t = [0; linspace(0.06, T, 40001)']; gn = 0.002*sign(sin(2*pi*1e4*(t - 0.06))).*(t > 0.06);
add(m, 'Vg', lib('CV')); w0(m, 'Vg:R2', 'GND:L1'); drive(m, 'g', 'Vg:R1', [t gn], 'V');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k}; npn(m, ['Q' s], 'BF', '100');
    add(m, ['R1' s], lib('R'), 'R', '110e3'); add(m, ['R2' s], lib('R'), 'R', '10e3'); add(m, ['RC' s], lib('R'), 'R', '10e3');
    add(m, ['RE1' s], lib('R'), 'R', '180'); add(m, ['RE2' s], lib('R'), 'R', '820'); add(m, ['CE' s], lib('C'), 'c', '100e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0.77');
    w0(m, 'Vcc:L1', ['R1' s ':L1']); w0(m, ['R1' s ':R1'], ['Q' s ':L1']); w0(m, ['R2' s ':L1'], ['Q' s ':L1']); w0(m, ['R2' s ':R1'], 'GND:L1');
    w0(m, 'Vcc:L1', ['RC' s ':L1']); w0(m, ['RC' s ':R1'], ['Q' s ':R1']); w0(m, ['Q' s ':R2'], ['RE1' s ':L1']); w0(m, ['RE1' s ':R1'], ['RE2' s ':L1']);
    w0(m, ['RE2' s ':R1'], 'GND:L1'); w0(m, ['RE1' s ':R1'], ['CE' s ':L1']);
    vM(m, ['v' s], ['Q' s ':R1'], 'GND:L1');
end
w0(m, 'CEa:R1', 'Vg:L1');      % a: C_E returns through the noisy shared trace
w0(m, 'CEb:R1', 'GND:L1');     % b: C_E returns to the stage's own (input) ground
vM(m, 'vg', 'Vg:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-6');
o = sim(m); va = cut(sig(o, 'va'), 0.0605); vb = cut(sig(o, 'vb'), 0.0605); vg = cut(sig(o, 'vg'), 0.0605);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tu = linspace(0.07, 0.1, 30001)'; tu = tu(1:end-1); pp = @(s) max(interp1(s.t, s.y, tu)) - min(interp1(s.t, s.y, tu)); f1 = @(s) 2*abs(mean((interp1(s.t, s.y, tu) - mean(interp1(s.t, s.y, tu))).*exp(-1j*2*pi*1e4*tu)));
fprintf('ground noise %.1f mV p-p; output noise: shared return %.0f mV p-p (10 kHz gain %.1f), own return %.3f mV p-p; quiescent %.2f V\n', 1e3*pp(vg), 1e3*pp(va), f1(va)/f1(vg), 1e3*pp(vb), mean(vb.y));
[f, ax] = newFig(2, [0.7 1.3]); x = @(s) 1e3*s.t;
plot(ax(1), x(vg), 1e3*vg.y, 'Color', C('orange')); xlim(ax(1), [80 80.4]); ylim(ax(1), [-3 3.5]); ylabel(ax(1), 'mV');
text(ax(1), 80.01, 2.9, 'ground-trace drop from a digital load current (10 kHz)', 'FontSize', 7.8, 'Color', C('dark'));
plot(ax(2), x(va), va.y - mean(va.y(va.t > 0.07)), 'Color', C('red')); plot(ax(2), x(vb), vb.y - mean(vb.y(vb.t > 0.07)), 'Color', C('blue'));
xlim(ax(2), [80 80.4]); ylim(ax(2), [-0.15 0.2]); ylabel(ax(2), 'collector (V, ac)'); xlabel(ax(2), 'time (ms)');
legend(ax(2), {'C_E returned through the shared trace', 'C_E returned to the input ground (star)'}, 'Location', 'north', 'Orientation', 'horizontal', 'Box', 'off');
mark(ax(2), 80.02, max(va.y(va.t > 0.07)) - mean(va.y), sprintf('%.0f mV p-p: 4 mV of ground noise amplified %.0f\\times', 1e3*pp(va), f1(va)/f1(vg)), 0.04, 0.05, C('red'));
mark(ax(2), 80.3, 0, sprintf('%.2f mV p-p', 1e3*pp(vb)), 0.03, -0.18, C('blue'));
ttl(f, 'Q2.35  Gain-of-50 stage: where the emitter bypass capacitor returns to ground matters');
footer(f, m); exportFig(f, cfg, 'q2_35');
end

% =========================================================================
%  Q2.36  Simple NPN current mirror programmed by 14.4 k from +15 V: output current vs output voltage (Early effect)
% =========================================================================
function q36(cfg)
m = newModel('q2_36_simple_mirror');
add(m, 'Vcc', lib('V'), 'v0', '15'); w0(m, 'Vcc:R1', 'GND:L1');
npn(m, 'Q1', 'BF', '100', 'VAF', '74'); npn(m, 'Q2', 'BF', '100', 'VAF', '74');
add(m, 'Rp', lib('R'), 'R', '14400');
add(m, 'Vo', lib('CV')); w0(m, 'Vo:R2', 'GND:L1'); drive(m, 'vo', 'Vo:R1', [0 0; 1 15], 'V');
iM(m, 'ip', 'Vcc:L1', 'Rp:L1'); w0(m, 'Rp:R1', 'Q1:R1'); w0(m, 'Q1:R1', 'Q1:L1'); w0(m, 'Q1:L1', 'Q2:L1');
w0(m, 'Q1:R2', 'GND:L1'); w0(m, 'Q2:R2', 'GND:L1');
iM(m, 'io', 'Vo:L1', 'Q2:R1'); vM(m, 'vm', 'Vo:L1', 'GND:L1'); vM(m, 'vb', 'Q1:L1', 'GND:L1');
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); ip = cut(sig(o, 'ip'), 0.005); io = cut(sig(o, 'io'), 0.005); vm = cut(sig(o, 'vm'), 0.005); vb = cut(sig(o, 'vb'), 0.005);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
at = @(s, v) interp1(vm.y, s.y, v);
Ip = mean(ip.y(vm.y > 2)); k = find(io.y > 0.98*at(io, 1), 1); Vsat = vm.y(k);
ro = (15 - 5)/(at(io, 15) - at(io, 5));
fprintf('programming current %.4f mA (VB %.3f V); output %.4f mA at 1 V, %.4f at 5 V, %.4f at 10 V, %.4f at 15 V; saturation edge (2%% below the 1 V current) %.2f V; spread 1-15 V %.1f %%; rout %.0f kohm; 0.3 V: %.3f mA\n', ...
    1e3*Ip, mean(vb.y(vm.y > 2)), 1e3*at(io, 1), 1e3*at(io, 5), 1e3*at(io, 10), 1e3*at(io, 15), Vsat, 100*(at(io, 15) - at(io, 1))/at(io, 1), ro/1e3, 1e3*at(io, 0.3));
[f, ax] = newFig(1, 1.6);
plot(ax, vm.y, 1e3*io.y, 'Color', C('blue')); yline(ax, 1e3*Ip, '--', 'Color', C('gray'), 'LineWidth', 1);
xlim(ax, [0 15]); ylim(ax, [0.7 1.25]); xlabel(ax, 'output (load) voltage V_{out} (V)'); ylabel(ax, 'output current (mA)');
legend(ax, {'mirror output I_{out}', 'programming current I_P'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, Vsat, 1e3*at(io, Vsat), sprintf('saturation edge: %.2f V', Vsat), 0.03, -0.3, C('gray'));
mark(ax, 5, 1e3*at(io, 5), sprintf('%.3f mA at 5 V', 1e3*at(io, 5)), 0.04, 0.17, C('blue'));
mark(ax, 15, 1e3*at(io, 15), sprintf('%.3f mA at 15 V: +%.0f %% (r_{out} = %.0f k\\Omega)', 1e3*at(io, 15), 100*(at(io, 15) - at(io, 1))/at(io, 1), ro/1e3), -0.03, -0.25, C('red'));
ttl(f, 'Q2.36  Simple NPN current mirror (14.4 k from +15 V, V_A = 74 V): output current vs load voltage');
footer(f, m); exportFig(f, cfg, 'q2_36');
end

% =========================================================================
%  Q2.37  1:4 mirror with unbalanced emitter resistors (1 k / 250 ohm) vs plain 1:1: ratio vs programming current
% =========================================================================
function q37(cfg)
m = newModel('q2_37_ratio_mirror');
add(m, 'Vcc', lib('V'), 'v0', '12'); w0(m, 'Vcc:R1', 'GND:L1');
t = linspace(0, 1, 2001)'; Rt = 3.5e3*10.^(2.3*t);
nm = {'a', 'b'}; re1 = {[], '1000'}; re2 = {[], '250'};
for k = 1:2
    s = nm{k};
    npn(m, ['Q1' s], 'BF', '100', 'VAF', '1e4'); npn(m, ['Q2' s], 'BF', '100', 'VAF', '1e4');
    add(m, ['Rp' s], lib('VR')); add(m, ['Vo' s], lib('V'), 'v0', '3');
    iM(m, ['ip' s], 'Vcc:L1', ['Rp' s ':L2']); w0(m, ['Rp' s ':R1'], ['Q1' s ':R1']);
    w0(m, ['Q1' s ':R1'], ['Q1' s ':L1']); w0(m, ['Q1' s ':L1'], ['Q2' s ':L1']);
    w0(m, ['Vo' s ':R1'], 'GND:L1'); iM(m, ['io' s], ['Vo' s ':L1'], ['Q2' s ':R1']);
    if isempty(re1{k})
        w0(m, ['Q1' s ':R2'], 'GND:L1'); w0(m, ['Q2' s ':R2'], 'GND:L1');
    else
        add(m, ['Re1' s], lib('R'), 'R', re1{k}); add(m, ['Re2' s], lib('R'), 'R', re2{k});
        w0(m, ['Q1' s ':R2'], ['Re1' s ':L1']); w0(m, ['Re1' s ':R1'], 'GND:L1');
        w0(m, ['Q2' s ':R2'], ['Re2' s ':L1']); w0(m, ['Re2' s ':R1'], 'GND:L1');
    end
end
drive(m, 'rp', 'Rpa:L1', [t Rt], 'Ohm');
add(m, 'S2PS_rp2', 'nesl_utility/Simulink-PS Converter', 'Unit', 'Ohm'); add_line(m, 'FW_rp/1', 'S2PS_rp2/1'); w0(m, 'S2PS_rp2:R1', 'Rpb:L1');
setSim(m, 1, 'MaxStep', '5e-4');
o = sim(m); ipa = cut(sig(o, 'ipa'), 0.01); ioa = cut(sig(o, 'ioa'), 0.01); ipb = cut(sig(o, 'ipb'), 0.01); iob = cut(sig(o, 'iob'), 0.01);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ra = ioa.y./ipa.y; rb = iob.y./ipb.y;
at = @(I, r, x) interp1(log10(I.y), r, log10(x));
fprintf('1:1 mirror ratio %.3f at 30 uA, %.3f at 1 mA; 1:4 ratio %.3f at 30 uA, %.3f at 100 uA, %.3f at 300 uA, %.3f at 1 mA, %.3f at 2 mA; at 1 mA: out %.3f mA\n', ...
    at(ipa, ra, 30e-6), at(ipa, ra, 1e-3), at(ipb, rb, 30e-6), at(ipb, rb, 100e-6), at(ipb, rb, 300e-6), at(ipb, rb, 1e-3), at(ipb, rb, 2e-3), 1e3*interp1(log10(ipb.y), iob.y, -3));
[f, ax] = newFig(1, 1.6);
semilogx(ax, 1e3*ipb.y, rb, 'Color', C('blue')); semilogx(ax, 1e3*ipa.y, ra, 'Color', C('red'));
set(ax, 'XScale', 'log'); xlim(ax, [0.02 3]); ylim(ax, [0 4.8]); xlabel(ax, 'programming current I_P (mA)'); ylabel(ax, 'I_{out} / I_P');
legend(ax, {'1:4 mirror, R_{E1} = 1 k\Omega, R_{E2} = 250 \Omega', '1:1 mirror, no emitter resistors'}, 'Location', 'southeast', 'Box', 'off');
yline(ax, 4, ':', 'Color', C('gray'), 'LineWidth', 1, 'HandleVisibility', 'off');
mark(ax, 1, at(ipb, rb, 1e-3), sprintf('%.2f at 1 mA (%.0f %% low: V_{BE} difference)', at(ipb, rb, 1e-3), 100*(1 - at(ipb, rb, 1e-3)/4)), -0.04, -0.3, C('blue'));
mark(ax, 0.1, at(ipb, rb, 100e-6), sprintf('%.2f at 100 \\muA', at(ipb, rb, 100e-6)), 0.04, 0.12, C('blue'));
mark(ax, 0.03, at(ipb, rb, 30e-6), sprintf('%.2f at 30 \\muA', at(ipb, rb, 30e-6)), 0.0, 0.3, C('blue'));
mark(ax, 0.1, at(ipa, ra, 100e-6), sprintf('plain mirror: %.2f', at(ipa, ra, 100e-6)), 0.04, -0.16, C('red'));
ttl(f, 'Q2.37  Ratio mirror with emitter resistors: the 1:4 ratio only holds near the design current');
footer(f, m); exportFig(f, cfg, 'q2_37');
end

% =========================================================================
%  Q2.38  Simple vs Wilson mirror: current error vs beta and output-voltage dependence
% =========================================================================
function q38(cfg)
m = newModel('q2_38_wilson_mirror');
add(m, 'Vcc', lib('V'), 'v0', '15'); w0(m, 'Vcc:R1', 'GND:L1');
add(m, 'Vo', lib('CV')); w0(m, 'Vo:R2', 'GND:L1'); drive(m, 'vo', 'Vo:R1', [0 0; 1 15], 'V');
add(m, 'Vo2', lib('CV')); w0(m, 'Vo2:R2', 'GND:L1');
add(m, 'S2PS_vo2', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V'); add_line(m, 'FW_vo/1', 'S2PS_vo2/1'); w0(m, 'S2PS_vo2:R1', 'Vo2:R1');
% (a) simple mirror
npn(m, 'Qa1', 'BF', '100', 'VAF', '74'); npn(m, 'Qa2', 'BF', '100', 'VAF', '74'); add(m, 'Rpa', lib('R'), 'R', '14400');
iM(m, 'ipa', 'Vcc:L1', 'Rpa:L1'); w0(m, 'Rpa:R1', 'Qa1:R1'); w0(m, 'Qa1:R1', 'Qa1:L1'); w0(m, 'Qa1:L1', 'Qa2:L1');
w0(m, 'Qa1:R2', 'GND:L1'); w0(m, 'Qa2:R2', 'GND:L1'); iM(m, 'ioa', 'Vo:L1', 'Qa2:R1');
% (b) Wilson mirror: Q1 (base = Bn, collector = A), Q2 (diode), Q3 (base = A, emitter = Bn, collector = out)
npn(m, 'Qb1', 'BF', '100', 'VAF', '74'); npn(m, 'Qb2', 'BF', '100', 'VAF', '74'); npn(m, 'Qb3', 'BF', '100', 'VAF', '74'); add(m, 'Rpb', lib('R'), 'R', '13700');
iM(m, 'ipb', 'Vcc:L1', 'Rpb:L1'); w0(m, 'Rpb:R1', 'Qb1:R1'); w0(m, 'Qb1:R1', 'Qb3:L1');
w0(m, 'Qb2:R1', 'Qb2:L1'); w0(m, 'Qb2:L1', 'Qb1:L1'); w0(m, 'Qb3:R2', 'Qb2:R1');
w0(m, 'Qb1:R2', 'GND:L1'); w0(m, 'Qb2:R2', 'GND:L1'); iM(m, 'iob', 'Vo2:L1', 'Qb3:R1');
vM(m, 'vm', 'Vo:L1', 'GND:L1');
setSim(m, 1, 'MaxStep', '1e-3');
bt = [10 20 30 50 100 200 500];
Ea = zeros(size(bt)); Eb = Ea; curves = [];
for k = 1:numel(bt)
    for q = {'Qa1', 'Qa2', 'Qb1', 'Qb2', 'Qb3'}, set_param([m '/' q{1}], 'BF', num2str(bt(k))); end
    o = sim(m); ipa = cut(sig(o, 'ipa'), 0.005); ioa = cut(sig(o, 'ioa'), 0.005); ipb = cut(sig(o, 'ipb'), 0.005); iob = cut(sig(o, 'iob'), 0.005); vm = cut(sig(o, 'vm'), 0.005);
    at = @(s, v) interp1(vm.y, s.y, v);
    Ea(k) = at(ioa, 5)/at(ipa, 5); Eb(k) = at(iob, 5)/at(ipb, 5);
    if bt(k) == 100, curves = struct('v', vm.y, 'a', ioa.y./mean(ipa.y), 'b', iob.y./mean(ipb.y), 'Ipa', mean(ipa.y), 'Ipb', mean(ipb.y)); end
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('beta: %s\n simple Iout/Ip at 5 V: %s\n Wilson: %s\n', sprintf('%6d', bt), sprintf('%7.4f', Ea), sprintf('%7.4f', Eb));
cv = curves; at2 = @(y, v) interp1(cv.v, y, v);
fprintf('beta 100: simple %.4f / %.4f / %.4f at 1/5/15 V (Ip %.4f mA); Wilson %.4f / %.4f / %.4f (Ip %.4f mA); output change 1-15 V: simple %.1f %%, Wilson %.2f %%\n', ...
    at2(cv.a, 1), at2(cv.a, 5), at2(cv.a, 15), 1e3*cv.Ipa, at2(cv.b, 2), at2(cv.b, 5), at2(cv.b, 15), 1e3*cv.Ipb, 100*(at2(cv.a, 15)/at2(cv.a, 1) - 1), 100*(at2(cv.b, 15)/at2(cv.b, 2) - 1));
[f, ax] = newFig(2, [1.0 1.0]);
semilogx(ax(1), bt, 100*(Ea - 1), '-o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4); semilogx(ax(1), bt, 100*(Eb - 1), '-o', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 4);
set(ax(1), 'XScale', 'log', 'XTick', bt, 'XTickLabel', arrayfun(@num2str, bt, 'UniformOutput', false)); xlim(ax(1), [8 600]); ylim(ax(1), [-22 9]);
ylabel(ax(1), 'I_{out}/I_P - 1 (%)'); xlabel(ax(1), '\beta of all transistors (V_{out} = 5 V)');
legend(ax(1), {'simple mirror', 'Wilson mirror'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 20, 100*(Ea(2) - 1), sprintf('simple, \\beta = 20: %.1f %%', 100*(Ea(2) - 1)), 0.06, -0.22, C('red'));
mark(ax(1), 20, 100*(Eb(2) - 1), sprintf('Wilson: %.1f %%', 100*(Eb(2) - 1)), 0.06, 0.3, C('blue'));
plot(ax(2), cv.v, cv.a, 'Color', C('red')); plot(ax(2), cv.v, cv.b, 'Color', C('blue'));
xlim(ax(2), [0 15]); ylim(ax(2), [0.8 1.3]); ylabel(ax(2), 'I_{out}/I_P'); xlabel(ax(2), 'output voltage V_{out} (V), \beta = 100');
mark(ax(2), 15, at2(cv.a, 15), sprintf('simple: +%.0f %% from 1 to 15 V', 100*(at2(cv.a, 15)/at2(cv.a, 1) - 1)), -0.03, 0.12, C('red'));
mark(ax(2), 15, at2(cv.b, 15), sprintf('Wilson: +%.1f %% from 2 to 15 V', 100*(at2(cv.b, 15)/at2(cv.b, 2) - 1)), -0.03, -0.25, C('blue'));
ttl(f, 'Q2.38  Simple vs Wilson current mirror: beta error and Early-effect error (V_A = 74 V)');
footer(f, m); exportFig(f, cfg, 'q2_38');
end

% =========================================================================
%  Q2.39  Mirror transistors at different temperatures: simple vs 1 k emitter resistors (+20 V, 18 k)
% =========================================================================
function q39(cfg)
m = newModel('q2_39_mirror_thermal');
add(m, 'Vcc', lib('V'), 'v0', '20'); w0(m, 'Vcc:R1', 'GND:L1');
nm = {'a', 'b'}; rp = {'19300', '18000'};
for k = 1:2
    s = nm{k};
    npn(m, ['Q1' s], 'BF', '100', 'VAF', '1e4'); npn(m, ['Q2' s], 'BF', '100', 'VAF', '1e4');
    add(m, ['Rp' s], lib('R'), 'R', rp{k}); add(m, ['Vo' s], lib('V'), 'v0', '10'); w0(m, ['Vo' s ':R1'], 'GND:L1');
    iM(m, ['ip' s], 'Vcc:L1', ['Rp' s ':L1']); w0(m, ['Rp' s ':R1'], ['Q1' s ':R1']); w0(m, ['Q1' s ':R1'], ['Q1' s ':L1']); w0(m, ['Q1' s ':L1'], ['Q2' s ':L1']);
    iM(m, ['io' s], ['Vo' s ':L1'], ['Q2' s ':R1']);
end
add(m, 'Re1', lib('R'), 'R', '1000'); add(m, 'Re2', lib('R'), 'R', '1000');
w0(m, 'Q1a:R2', 'GND:L1'); w0(m, 'Q2a:R2', 'GND:L1');
w0(m, 'Q1b:R2', 'Re1:L1'); w0(m, 'Re1:R1', 'GND:L1'); w0(m, 'Q2b:R2', 'Re2:L1'); w0(m, 'Re2:R1', 'GND:L1');
setSim(m, 1e-3, 'MaxStep', '1e-5');
dT = 0:1:10; Ra = dT; Rb = dT; Ia = dT; Ib = dT;
for k = 1:numel(dT)
    for q = {'Q1a', 'Q1b'}, set_param([m '/' q{1}], 'TdeviceEquCoeff', '25'); end
    for q = {'Q2a', 'Q2b'}, set_param([m '/' q{1}], 'TdeviceEquCoeff', num2str(25 + dT(k))); end
    o = sim(m); Ra(k) = sig(o, 'ioa').y(end)/sig(o, 'ipa').y(end); Rb(k) = sig(o, 'iob').y(end)/sig(o, 'ipb').y(end);
    Ia(k) = sig(o, 'ioa').y(end); Ib(k) = sig(o, 'iob').y(end);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('dT: %s\n simple ratio: %s\n 1k ratio:    %s\n simple at 0 K: Iout %.4f mA; 1k at 0 K: %.4f mA; per K near 0: simple %.1f %%/K, 1k %.2f %%/K\n', sprintf('%6d', dT), sprintf('%6.3f', Ra), sprintf('%6.3f', Rb), 1e3*Ia(1), 1e3*Ib(1), 100*(Ra(2)/Ra(1) - 1), 100*(Rb(2)/Rb(1) - 1));
[f, ax] = newFig(1, 1.6);
plot(ax, dT, Ra./Ra(1), '-o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4); plot(ax, dT, Rb./Rb(1), '-o', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 4);
xlim(ax, [0 10]); ylim(ax, [0.9 2.8]); xlabel(ax, 'output transistor warmer than the programming transistor by \DeltaT (K)'); ylabel(ax, 'I_{out}/I_P, relative to \DeltaT = 0');
legend(ax, {'simple mirror', 'with 1 k\Omega emitter resistors'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, 5, Ra(6)/Ra(1), sprintf('simple, 5 K: x%.2f', Ra(6)/Ra(1)), 0.03, -0.12, C('red'));
mark(ax, 10, Ra(11)/Ra(1), sprintf('simple, 10 K: x%.2f', Ra(11)/Ra(1)), -0.03, -0.08, C('red'));
mark(ax, 10, Rb(11)/Rb(1), sprintf('1 k\\Omega: only +%.1f %% at 10 K', 100*(Rb(11)/Rb(1) - 1)), -0.03, 0.2, C('blue'));
ttl(f, 'Q2.39  A few kelvin between the two mirror transistors move the output current by tens of percent');
footer(f, m); exportFig(f, cfg, 'q2_39');
end

% =========================================================================
%  Q2.40  Debugging a 1 mA mirror: DC readings for common faults
% =========================================================================
function q40(cfg)
m = newModel('q2_40_mirror_faults');
add(m, 'Vcc', lib('V'), 'v0', '15'); w0(m, 'Vcc:R1', 'GND:L1');
npn(m, 'Q1', 'BF', '100', 'VAF', '74'); npn(m, 'Q2', 'BF', '100', 'VAF', '74');
add(m, 'Rp', lib('R'), 'R', '14400'); add(m, 'Rb2', lib('R'), 'R', '0.01'); add(m, 'Re2', lib('R'), 'R', '0.01'); add(m, 'Rcs', lib('R'), 'R', '1e12');
add(m, 'Vo', lib('V'), 'v0', '5'); w0(m, 'Vo:R1', 'GND:L1');
iM(m, 'ip', 'Vcc:L1', 'Rp:L1'); w0(m, 'Rp:R1', 'Q1:R1'); w0(m, 'Q1:R1', 'Q1:L1'); w0(m, 'Q1:R2', 'GND:L1');
w0(m, 'Q1:L1', 'Rb2:L1'); w0(m, 'Rb2:R1', 'Q2:L1'); w0(m, 'Q2:R2', 'Re2:L1'); w0(m, 'Re2:R1', 'GND:L1');
w0(m, 'Rcs:L1', 'Q1:R1'); w0(m, 'Rcs:R1', 'GND:L1');
iM(m, 'io', 'Vo:L1', 'Q2:R1'); vM(m, 'vb', 'Q1:L1', 'GND:L1');
setSim(m, 1e-3, 'MaxStep', '1e-5');
fl = {'good board', 'R_P 10x too big', 'Q2 base trace open', 'Q2 emitter open', 'Q1 C-E short', 'Q2 different (I_S x2)', 'load node at 0.1 V'};
chg = {{}, {'Rp', 'R', '144000'}, {'Rb2', 'R', '1e12'}, {'Re2', 'R', '1e12'}, {'Rcs', 'R', '0.5'}, {'Q2', 'IS', '2e-14'}, {'Vo', 'v0', '0.1'}};
res = zeros(numel(fl), 3);
for k = 1:numel(fl)
    for b = {'Rp', 'R', '14400'; 'Rb2', 'R', '0.01'; 'Re2', 'R', '0.01'; 'Rcs', 'R', '1e12'; 'Q2', 'IS', '1e-14'; 'Vo', 'v0', '5'}', set_param([m '/' b{1}], b{2}, b{3}); end
    if ~isempty(chg{k}), set_param([m '/' chg{k}{1}], chg{k}{2}, chg{k}{3}); end
    o = sim(m); res(k, :) = [sig(o, 'vb').y(end), 1e3*sig(o, 'ip').y(end), 1e3*sig(o, 'io').y(end)];
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:numel(fl), fprintf('%-24s VB %6.3f V  Ip %7.4f mA  Iout %7.4f mA\n', fl{k}, res(k, 1), res(k, 2), res(k, 3)); end
[f, ax] = newFig(1, 1.7);
b = bar(ax, res(:, 2:3), 0.8, 'EdgeColor', 'none'); b(1).FaceColor = C('orange'); b(2).FaceColor = C('blue');
set(ax, 'XTick', 1:numel(fl), 'XTickLabel', fl); xlim(ax, [0.4 numel(fl) + 0.6]); ylim(ax, [0 3.0]); ylabel(ax, 'current (mA)');
legend(ax, {'programming current I_P (in R_P)', 'output current I_{out}'}, 'Location', 'west', 'Box', 'off');
for k = 1:numel(fl)
    text(ax, k - 0.2, res(k, 2) + 0.07, sprintf('%.2f', res(k, 2)), 'HorizontalAlignment', 'center', 'FontSize', 7.4, 'Color', C('dark'));
    text(ax, k + 0.2, res(k, 3) + 0.07, sprintf('%.2f', res(k, 3)), 'HorizontalAlignment', 'center', 'FontSize', 7.4, 'Color', C('dark'));
    text(ax, k, 2.8, sprintf('V_B %.2f V', res(k, 1)), 'HorizontalAlignment', 'center', 'FontSize', 7.4, 'Color', C('gray'));
end
ttl(f, 'Q2.40  Mirror (14.4 k, +15 V, load at 5 V): currents and base voltage for common faults');
footer(f, m); exportFig(f, cfg, 'q2_40');
end

% =========================================================================
%  T2.9 helpers: long-tailed pair between +5 V (Vcc) and -5 V (Vee), inputs V1:L1 / V2:L1
% =========================================================================
function dsupplies(m)
add(m, 'Vcc', lib('V'), 'v0', '5'); w0(m, 'Vcc:R1', 'GND:L1');
add(m, 'Vee', lib('V'), 'v0', '5'); w0(m, 'Vee:L1', 'GND:L1');     % Vee:R1 is at -5 V
end
function dinputs(m, t, v1, v2)
add(m, 'V1', lib('CV')); w0(m, 'V1:R2', 'GND:L1'); drive(m, 'v1', 'V1:R1', [t v1], 'V');
add(m, 'V2', lib('CV')); w0(m, 'V2:R2', 'GND:L1'); drive(m, 'v2', 'V2:R1', [t v2], 'V');
end
function setdrive(m, tag, tab)
assignin(get_param(m, 'ModelWorkspace'), ['u_' tag], tab);
end
function dpair(m, s, tail, re, rc1, rc2, is2)
% tail 'R' = 22 k resistor, 'I' = transistor current source (200 uA). rc1 = '' connects Q1's collector straight to Vcc.
npn(m, ['Q1' s], 'BF', '200', 'VAF', '1e4'); npn(m, ['Q2' s], 'BF', '200', 'VAF', '1e4', 'IS', is2);
add(m, ['Re1' s], lib('R'), 'R', re); add(m, ['Re2' s], lib('R'), 'R', re);
w0(m, 'V1:L1', ['Q1' s ':L1']); w0(m, 'V2:L1', ['Q2' s ':L1']);
w0(m, ['Q1' s ':R2'], ['Re1' s ':L1']); w0(m, ['Q2' s ':R2'], ['Re2' s ':L1']);
if strcmp(tail, 'R')
    add(m, ['Rt' s], lib('R'), 'R', '22000');
    w0(m, ['Re1' s ':R1'], ['Rt' s ':L1']); w0(m, ['Re2' s ':R1'], ['Rt' s ':L1']); w0(m, ['Rt' s ':R1'], 'Vee:R1');
else
    npn(m, ['Q3' s], 'BF', '200', 'VAF', '100'); add(m, ['Re3' s], lib('R'), 'R', '2950'); add(m, ['Vb3' s], lib('V'), 'v0', '3.76');
    w0(m, ['Vb3' s ':L1'], 'GND:L1'); w0(m, ['Vb3' s ':R1'], ['Q3' s ':L1']);
    w0(m, ['Q3' s ':R1'], ['Re1' s ':R1']); w0(m, ['Q3' s ':R1'], ['Re2' s ':R1']);
    w0(m, ['Q3' s ':R2'], ['Re3' s ':L1']); w0(m, ['Re3' s ':R1'], 'Vee:R1');
end
if isempty(rc1)
    w0(m, 'Vcc:L1', ['Q1' s ':R1']);
else
    add(m, ['Rc1' s], lib('R'), 'R', rc1); w0(m, 'Vcc:L1', ['Rc1' s ':L1']); w0(m, ['Rc1' s ':R1'], ['Q1' s ':R1']);
end
add(m, ['Rc2' s], lib('R'), 'R', rc2); w0(m, 'Vcc:L1', ['Rc2' s ':L1']); w0(m, ['Rc2' s ':R1'], ['Q2' s ':R1']);
vM(m, ['vo' s], ['Q2' s ':R1'], 'GND:L1'); vM(m, ['vp' s], ['Q1' s ':R1'], 'GND:L1');
end
function a = fund(s, f, t0, t1)
% amplitude of the component at frequency f over [t0, t1] (an integer number of cycles)
tt = linspace(t0, t1, round((t1 - t0)*f*400) + 1)'; tt = tt(1:end-1); y = interp1(s.t, s.y, tt);
a = 2*abs(mean((y - mean(y)).*exp(-1j*2*pi*f*tt)));
end

% =========================================================================
%  Q2.41  Long-tailed pair with a 22 k tail resistor: differential gain 10, common-mode gain 0.55
% =========================================================================
function q41(cfg)
m = newModel('q2_41_long_tailed_pair'); T = 4e-3;
dsupplies(m); t = linspace(0, T, 40001)';
dinputs(m, t, 0*t, 0*t); dpair(m, 'a', 'R', '1000', '', '25000', '1e-14');
vM(m, 'va', 'Rta:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-6');
setdrive(m, 'v1', [t 0.005*sin(2*pi*1e3*t)]); setdrive(m, 'v2', [t -0.005*sin(2*pi*1e3*t)]);
o = sim(m); vd = cut(sig(o, 'voa'), 0.5e-3); q = mean(vd.y); Gd = fund(vd, 1e3, 1e-3, 4e-3)/0.010;
setdrive(m, 'v1', [t 1.0*sin(2*pi*1e3*t)]); setdrive(m, 'v2', [t 1.0*sin(2*pi*1e3*t)]);
o2 = sim(m); vc = cut(sig(o2, 'voa'), 0.5e-3); Gc = fund(vc, 1e3, 1e-3, 4e-3)/1.0; vtail = cut(sig(o2, 'va'), 0.5e-3);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
re = 0.025693/100e-6;
fprintf('quiescent output %.3f V; differential gain %.2f (theory RC/2(RE+re) = %.2f); common-mode gain %.3f (theory %.3f); CMRR %.1f = %.1f dB (theory %.1f)\n', ...
    q, Gd, 25e3/(2*(1e3 + re)), Gc, 25e3/(2*22e3 + 1e3 + re), Gd/Gc, 20*log10(Gd/Gc), 22e3/(1e3 + re));
[f, ax] = newFig(2, [1.0 1.0]);
tm = vd.t*1e3; plot(ax(1), tm, 1e3*0.010*10*sin(2*pi*1e3*vd.t), '--', 'Color', C('gray')); plot(ax(1), tm, 1e3*(vd.y - q), 'Color', C('blue'));
xlim(ax(1), [1 3]); ylim(ax(1), [-130 140]); ylabel(ax(1), 'output (mV, ac)');
legend(ax(1), {'10 \times the differential input (10 mV p-p: +5 mV / -5 mV)', 'output (collector of Q2)'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 1.25, 1e3*Gd*0.010, sprintf('differential gain %.1f', Gd), 0.05, -0.2, C('blue'));
plot(ax(2), vc.t*1e3, vc.y - mean(vc.y), 'Color', C('red')); plot(ax(2), vc.t*1e3, -0.55*sin(2*pi*1e3*vc.t), '--', 'Color', C('gray'));
xlim(ax(2), [1 3]); ylim(ax(2), [-0.8 0.9]); ylabel(ax(2), 'output (V, ac)'); xlabel(ax(2), 'time (ms)');
legend(ax(2), {'output for 1 V (peak) on both inputs', '-0.55 \times the common-mode input'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(2), 1.75, Gc, sprintf('common-mode gain %.2f: CMRR = %.0f (%.0f dB)', Gc, Gd/Gc, 20*log10(Gd/Gc)), 0.05, -0.28, C('red'));
ttl(f, 'Q2.41  Long-tailed pair (22 k tail, R_C 25 k, R_E 1 k): differential vs common mode');
footer(f, m); exportFig(f, cfg, 'q2_41');
end

% =========================================================================
%  Q2.42  Replace the 22 k tail by a 200 uA current source: common-mode gain and common-mode input range
% =========================================================================
function q42(cfg)
m = newModel('q2_42_tail_current_source'); T = 4e-3;
dsupplies(m); t = linspace(0, T, 40001)';
dinputs(m, t, 0*t, 0*t); dpair(m, 'a', 'R', '1000', '', '25000', '1e-14'); dpair(m, 'b', 'I', '1000', '', '25000', '1e-14');
vM(m, 'ta', 'Rta:L1', 'GND:L1'); vM(m, 'tb', 'Q3b:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-6');
setdrive(m, 'v1', [t 1.0*sin(2*pi*1e3*t)]); setdrive(m, 'v2', [t 1.0*sin(2*pi*1e3*t)]);
o = sim(m); Ga = fund(cut(sig(o, 'voa'), 0.5e-3), 1e3, 1e-3, 4e-3); Gb = fund(cut(sig(o, 'vob'), 0.5e-3), 1e3, 1e-3, 4e-3);
setdrive(m, 'v1', [t 0.005*sin(2*pi*1e3*t)]); setdrive(m, 'v2', [t -0.005*sin(2*pi*1e3*t)]);
o = sim(m); Gda = fund(cut(sig(o, 'voa'), 0.5e-3), 1e3, 1e-3, 4e-3)/0.010; Gdb = fund(cut(sig(o, 'vob'), 0.5e-3), 1e3, 1e-3, 4e-3)/0.010;
% common-mode input sweep (both inputs together, DC)
tr = [0 1]'; setdrive(m, 'v1', [tr [-4.5; 4.5]]); setdrive(m, 'v2', [tr [-4.5; 4.5]]);
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); vo_a = cut(sig(o, 'voa'), 0.005); vo_b = cut(sig(o, 'vob'), 0.005); vcm = -4.5 + 9*vo_a.t;
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ia = abs(vcm) < 1.5; ib = vcm > -3.3 & vcm < 2.0;
sa = polyfit(vcm(ia), vo_a.y(ia), 1); sb = polyfit(vcm(ib), vo_b.y(ib), 1);
flat = find(abs(vo_b.y - interp1(vcm, vo_b.y, 0)) < 0.02);
vlo = vcm(flat(1)); vhi = vcm(flat(end));
fprintf('resistor tail: Gd %.2f, Gcm %.3f, CMRR %.0f (%.1f dB); current source: Gd %.2f, Gcm %.4f, CMRR %.0f (%.1f dB); DC slope resistor %.3f, source %.4f; CM range of the source version %.2f to %.2f V; quiescent out %.2f V\n', ...
    Gda, Ga, Gda/Ga, 20*log10(Gda/Ga), Gdb, Gb, Gdb/Gb, 20*log10(Gdb/Gb), sa(1), sb(1), vlo, vhi, interp1(vcm, vo_b.y, 0));
[f, ax] = newFig(1, 1.7);
plot(ax, vcm, vo_a.y, 'Color', C('red')); plot(ax, vcm, vo_b.y, 'Color', C('blue'));
xlim(ax, [-4.5 4.5]); ylim(ax, [0 5.3]); xlabel(ax, 'common-mode input voltage (V), both inputs together'); ylabel(ax, 'output DC voltage (V)');
legend(ax, {sprintf('22 k tail resistor: slope %.2f', sa(1)), sprintf('200 \\muA current-source tail: slope %.3f', sb(1))}, 'Location', 'southwest', 'Box', 'off');
mark(ax, 0, interp1(vcm, vo_a.y, 0), sprintf('CMRR %.0f (%.0f dB)', Gda/Ga, 20*log10(Gda/Ga)), 0.08, 0.3, C('red'));
mark(ax, -1.5, interp1(vcm, vo_b.y, -1.5), sprintf('CMRR %.0f (%.0f dB)', Gdb/Gb, 20*log10(Gdb/Gb)), 0.05, 0.28, C('blue'));
mark(ax, vlo, interp1(vcm, vo_b.y, vlo), sprintf('source runs out of voltage: %.1f V', vlo), 0.02, -0.22, C('blue'));
ttl(f, 'Q2.42  Resistor tail vs current-source tail: common-mode gain and range');
footer(f, m); exportFig(f, cfg, 'q2_42');
end

% =========================================================================
%  Q2.43  Differential output of a balanced pair: mismatch of the collector resistors turns common-mode noise into signal
% =========================================================================
function q43(cfg)
m = newModel('q2_43_cmrr_mismatch'); T = 4e-3;
dsupplies(m); t = linspace(0, T, 40001)';
dinputs(m, t, 0*t, 0*t); dpair(m, 'a', 'R', '1000', '25000', '25000', '1e-14'); dpair(m, 'b', 'I', '1000', '25000', '25000', '1e-14');
setSim(m, T, 'MaxStep', '2e-6');
dl = [0.001 0.005 0.01 0.02 0.05];
Gda = 0; Gdb = 0; ca = dl; cb = dl;
setdrive(m, 'v1', [t 0.005*sin(2*pi*1e3*t)]); setdrive(m, 'v2', [t -0.005*sin(2*pi*1e3*t)]);
o = sim(m); dd = @(o, s) struct('t', cut(sig(o, ['vp' s]), 0.5e-3).t, 'y', cut(sig(o, ['vp' s]), 0.5e-3).y - cut(sig(o, ['vo' s]), 0.5e-3).y);
Gda = fund(dd(o, 'a'), 1e3, 1e-3, 4e-3)/0.010; Gdb = fund(dd(o, 'b'), 1e3, 1e-3, 4e-3)/0.010;
setdrive(m, 'v1', [t 1.0*sin(2*pi*1e3*t)]); setdrive(m, 'v2', [t 1.0*sin(2*pi*1e3*t)]);
for k = 1:numel(dl)
    set_param([m '/Rc2a'], 'R', num2str(25e3*(1 + dl(k)))); set_param([m '/Rc2b'], 'R', num2str(25e3*(1 + dl(k))));
    o = sim(m); ca(k) = fund(dd(o, 'a'), 1e3, 1e-3, 4e-3); cb(k) = fund(dd(o, 'b'), 1e3, 1e-3, 4e-3);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('differential-output gain: resistor tail %.2f, current-source tail %.2f\nmismatch %%: %s\n CM->diff gain (resistor tail): %s\n CM->diff gain (source tail):   %s\n CMRR dB resistor: %s\n CMRR dB source:   %s\n', ...
    Gda, Gdb, sprintf('%8.1f', 100*dl), sprintf('%8.5f', ca), sprintf('%8.5f', cb), sprintf('%8.1f', 20*log10(Gda./ca)), sprintf('%8.1f', 20*log10(Gdb./cb)));
[f, ax] = newFig(1, 1.6);
semilogx(ax, 100*dl, 20*log10(Gda./ca), '-o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4);
semilogx(ax, 100*dl, 20*log10(Gdb./cb), '-o', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 4);
set(ax, 'XScale', 'log', 'XTick', 100*dl, 'XTickLabel', arrayfun(@(x) sprintf('%g', x), 100*dl, 'UniformOutput', false)); xlim(ax, [0.07 7]); ylim(ax, [40 160]);
xlabel(ax, 'mismatch between the two collector resistors (%)'); ylabel(ax, 'CMRR of the differential output (dB)');
legend(ax, {'22 k tail resistor', '200 \muA current-source tail'}, 'Location', 'southwest', 'Box', 'off');
mark(ax, 100*dl(3), 20*log10(Gda(1)/ca(3)), sprintf('1 %%: %.0f dB', 20*log10(Gda/ca(3))), 0.08, -0.12, C('red'));
mark(ax, 100*dl(3), 20*log10(Gdb(1)/cb(3)), sprintf('1 %%: %.0f dB', 20*log10(Gdb/cb(3))), 0.08, 0.14, C('blue'));
ttl(f, 'Q2.43  Balanced pair, differential output: CMRR is set by the symmetry of the two sides');
footer(f, m); exportFig(f, cfg, 'q2_43');
end

% =========================================================================
%  Q2.44  Differential pair as a comparator: transfer curve, and a thermistor over-temperature trip at 60 C
% =========================================================================
function q44(cfg)
m = newModel('q2_44_pair_comparator');
dsupplies(m); tr = [0 1]';
dinputs(m, tr, [-0.15; 0.15], [0; 0]); dpair(m, 'a', 'I', '0.01', '25000', '25000', '1e-14');
vM(m, 'v1', 'V1:L1', 'GND:L1');
setSim(m, 1, 'MaxStep', '1e-3');
o = sim(m); a = cut(sig(o, 'vpa'), 0.005); b = cut(sig(o, 'voa'), 0.005); vin = -0.15 + 0.3*a.t;
Ic1 = (5 - a.y)/25e3; Ic2 = (5 - b.y)/25e3; It = Ic1 + Ic2; fr = Ic2./It;           % fraction in Q2 (the output side)
v90 = interp1(fr, vin, 0.9); v10 = interp1(fr, vin, 0.1); v99 = interp1(fr, vin, 0.99); vlin = interp1(fr, vin, 0.5 + 0.05);
% thermistor divider: NTC 10 k (B = 3950) against 10 k from +5 V, trip at 60 C
Tc = linspace(40, 80, 401)'; Rn = 10e3*exp(3950*(1./(Tc + 273.15) - 1/298.15)); Vt = 5*Rn./(Rn + 10e3);
Vr = interp1(Tc, Vt, 60);
t2 = linspace(0, 1, 401)'; setdrive(m, 'v1', [t2 Vt]); setdrive(m, 'v2', [t2 Vr*ones(size(t2))]);
o = sim(m); oc = cut(sig(o, 'voa'), 0.005); pc = cut(sig(o, 'vpa'), 0.005); Tt = 40 + 40*oc.t;
q2hi = max(oc.y); q2lo = min(oc.y);
k1 = find(oc.y < q2hi - 0.1*(q2hi - q2lo), 1); k2 = find(oc.y < q2hi - 0.9*(q2hi - q2lo), 1);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('transfer: Q2 takes 90 %% of the tail current at %.1f mV, 99 %% at %.1f mV, 10-90 %% window %.1f mV; linear (55 %%) at %.1f mV; tail %.1f uA\nthermistor: Vref (60 C) %.4f V; slope %.1f mV/K; output high %.2f V, low %.2f V; 10-90 %% transition from %.2f C to %.2f C (%.2f K)\n', ...
    1e3*v90, 1e3*v99, 1e3*(v90 - v10), 1e3*vlin, 1e6*mean(It), Vr, 1e3*(interp1(Tc, Vt, 59) - interp1(Tc, Vt, 61))/2, q2hi, q2lo, Tt(k1), Tt(k2), Tt(k2) - Tt(k1));
[f, ax] = newFig(2, [1.0 1.0]);
plot(ax(1), 1e3*vin, 1e6*Ic1, 'Color', C('red')); plot(ax(1), 1e3*vin, 1e6*Ic2, 'Color', C('blue'));
xlim(ax(1), [-150 150]); ylim(ax(1), [0 215]); ylabel(ax(1), 'collector current (\muA)'); xlabel(ax(1), 'differential input v_1 - v_2 (mV)');
legend(ax(1), {'Q1 (non-inverting side)', 'Q2 (output side)'}, 'Location', 'west', 'Box', 'off');
mark(ax(1), 1e3*v90, 0.9*1e6*mean(It), sprintf('90 %% steered at %.0f mV', 1e3*v90), -0.03, -0.2, C('blue'));
mark(ax(1), 1e3*v10, 0.1*1e6*mean(It), sprintf('10 %% at %.0f mV', 1e3*v10), 0.03, 0.2, C('blue'));
plot(ax(2), Tt, oc.y, 'Color', C('blue')); plot(ax(2), Tt, pc.y, '--', 'Color', C('gray'));
xlim(ax(2), [40 80]); ylim(ax(2), [q2lo - 0.4 q2hi + 0.5]); ylabel(ax(2), 'collector voltage (V)'); xlabel(ax(2), 'thermistor temperature (\circC)');
legend(ax(2), {'Q2 collector (output)', 'Q1 collector'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(2), Tt(k1), oc.y(k1), sprintf('90 %% to 10 %% within %.1f K', Tt(k2) - Tt(k1)), 0.06, 0.18, C('blue'));
ttl(f, 'Q2.44  Differential pair as a comparator: current steering and a 60 \circC trip');
footer(f, m); exportFig(f, cfg, 'q2_44');
end

% =========================================================================
%  Q2.45  Input offset of a pair: 0-10 % mismatch of I_S shifts the balance point by V_T ln(1+e)
% =========================================================================
function q45(cfg)
m = newModel('q2_45_pair_offset');
dsupplies(m); tr = [0 1]';
dinputs(m, tr, [-0.010; 0.010], [0; 0]); dpair(m, 'a', 'I', '0.01', '25000', '25000', '1e-14');
setSim(m, 1, 'MaxStep', '1e-3');
ep = [0 0.02 0.05 0.10]; vos = ep; curves = cell(size(ep));
for k = 1:numel(ep)
    set_param([m '/Q2a'], 'IS', num2str(1e-14*(1 + ep(k))));
    o = sim(m); a = cut(sig(o, 'vpa'), 0.005); b = cut(sig(o, 'voa'), 0.005); vin = -0.010 + 0.020*a.t; d = b.y - a.y;
    vos(k) = interp1(d, vin, 0); curves{k} = [vin d];
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
th = 0.025693*log(1 + ep);
fprintf('I_S mismatch %%: %s\n zero-output input (mV): %s\n V_T ln(1+e) (mV): %s\n', sprintf('%7.1f', 100*ep), sprintf('%7.3f', 1e3*vos), sprintf('%7.3f', 1e3*th));
cl = {C('blue'), C('green'), C('orange'), C('red')};
[f, ax] = newFig(1, 1.6);
for k = 1:numel(ep), plot(ax, 1e3*curves{k}(:, 1), curves{k}(:, 2), 'Color', cl{k}); end
xlim(ax, [-10 10]); ylim(ax, [-1.5 1.5]); xlabel(ax, 'differential input v_1 - v_2 (mV)'); ylabel(ax, 'V(Q2 collector) - V(Q1 collector) (V)');
legend(ax, arrayfun(@(e) sprintf('I_S of Q2 %+g %%', 100*e), ep, 'UniformOutput', false), 'Location', 'northwest', 'Box', 'off');
xline(ax, 0, ':', 'Color', C('gray'), 'LineWidth', 1, 'HandleVisibility', 'off'); yline(ax, 0, ':', 'Color', C('gray'), 'LineWidth', 1, 'HandleVisibility', 'off');
for k = 2:numel(ep), mark(ax, 1e3*vos(k), 0, sprintf('%.2f mV', 1e3*vos(k)), 0.0 + 0.02*k, -0.1*(k - 1) - 0.1, cl{k}); end
ttl(f, 'Q2.45  Input offset of a long-tailed pair: the balance point moves by V_T ln(1 + \epsilon)');
footer(f, m); exportFig(f, cfg, 'q2_45');
end

% =========================================================================
%  T2.10 helpers: complementary push-pull output stage on +/-12 V
% =========================================================================
function ppsupplies(m)
add(m, 'Vcc', lib('V'), 'v0', '12'); w0(m, 'Vcc:R1', 'GND:L1');
add(m, 'Vee', lib('V'), 'v0', '12'); w0(m, 'Vee:L1', 'GND:L1');     % Vee:R1 is at -12 V
end
function ppout(m, b1, b2, re, rl)
% Q1 (NPN, upper) and Q2 (PNP, lower) emitter followers sharing the load rl.  b1/b2: base node ports.
npn(m, 'Q1', 'BF', '100', 'IS', '1e-14', 'VAF', '1e4'); pnp(m, 'Q2', 'BF', '100', 'IS', '1e-14', 'VAF', '1e4');
add(m, 'Rc1', lib('R'), 'R', '0.01'); iM(m, 'ic1', 'Vcc:L1', 'Rc1:L1'); w0(m, 'Rc1:R1', 'Q1:R1');
w0(m, b1, 'Q1:L1'); w0(m, b2, 'Q2:L1'); w0(m, 'Q2:R2', 'Vee:R1');
add(m, 'Re1', lib('R'), 'R', re); add(m, 'Re2', lib('R'), 'R', re); add(m, 'RL', lib('R'), 'R', rl);
w0(m, 'Q1:R2', 'Re1:L1'); w0(m, 'Q2:R1', 'Re2:L1'); w0(m, 'Re1:R1', 'RL:L1'); w0(m, 'Re2:R1', 'RL:L1'); w0(m, 'RL:R1', 'GND:L1');
vM(m, 'vo', 'RL:L1', 'GND:L1');
end
function abbias(m, rb)
% two diode-connected transistors with resistors rb to the rails; the input drives their midpoint (V1:L1).
npn(m, 'D1', 'BF', '100', 'IS', '1e-14', 'VAF', '1e4'); npn(m, 'D2', 'BF', '100', 'IS', '1e-14', 'VAF', '1e4');
add(m, 'Rt', lib('R'), 'R', rb); add(m, 'Rb', lib('R'), 'R', rb); add(m, 'Rd1', lib('R'), 'R', '1e12');
w0(m, 'Vcc:L1', 'Rt:L1'); w0(m, 'Rt:R1', 'D1:R1'); w0(m, 'D1:R1', 'D1:L1'); w0(m, 'D1:R2', 'V1:L1');
w0(m, 'V1:L1', 'D2:R1'); w0(m, 'D2:R1', 'D2:L1'); w0(m, 'D2:R2', 'Rb:L1'); w0(m, 'Rb:R1', 'Vee:R1');
w0(m, 'Rd1:L1', 'D1:R1'); w0(m, 'Rd1:R1', 'V1:L1');
end
function ppin(m, t, v)
add(m, 'V1', lib('CV')); w0(m, 'V1:R2', 'GND:L1'); drive(m, 'v1', 'V1:R1', [t v], 'V');
end
function [d, a1] = thd(s, f, t0, t1)
n = round((t1 - t0)*f)*512; tt = t0 + (0:n-1)'*(t1 - t0)/n; y = interp1(s.t, s.y, tt);
Y = fft(y - mean(y))/n*2; k = round((t1 - t0)*f); a1 = abs(Y(k + 1)); h = abs(Y((2:15)*k + 1));
d = sqrt(sum(h.^2))/a1;
end

% =========================================================================
%  Q2.46  Class-B complementary followers: crossover distortion
% =========================================================================
function q46(cfg)
m = newModel('q2_46_class_b_crossover'); T = 3e-3; t = linspace(0, T, 30001)';
ppsupplies(m); ppin(m, t, 5*sin(2*pi*1e3*t)); ppout(m, 'V1:L1', 'V1:L1', '0.01', '100');
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m); vo = cut(sig(o, 'vo'), 2e-4); [d, a1] = thd(vo, 1e3, 1e-3, 3e-3);
tt = linspace(1e-3, 2e-3, 100001)'; y = interp1(vo.t, vo.y, tt); dead = mean(abs(y) < 0.01);
small = zeros(1, 3); amp = [1 2 5];
for k = 1:3
    setdrive(m, 'v1', [t amp(k)*sin(2*pi*1e3*t)]); o2 = sim(m); small(k) = thd(cut(sig(o2, 'vo'), 2e-4), 1e3, 1e-3, 3e-3);
end
setdrive(m, 'v1', [t 5*sin(2*pi*1e3*t)]);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('5 V sine: output peak %.3f V, fundamental %.3f V, THD %.1f %%, output dead (<10 mV) %.1f %% of the time; THD at 1/2/5 V: %.1f / %.1f / %.1f %%\n', max(y), a1, 100*d, 100*dead, 100*small);
[f, ax] = newFig(2, [1.2 0.9]);
plot(ax(1), vo.t*1e3, 5*sin(2*pi*1e3*vo.t), '--', 'Color', C('gray')); plot(ax(1), vo.t*1e3, vo.y, 'Color', C('blue'));
xlim(ax(1), [1 2.6]); ylim(ax(1), [-6 8]); ylabel(ax(1), 'V'); legend(ax(1), {'input', 'output across 100 \Omega'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 1.25, max(y), sprintf('peak %.2f V (one V_{BE} short)', max(y)), 0.04, 0.12, C('blue'));
mark(ax(1), 1.5, 0, sprintf('dead zone: %.0f %% of every cycle', 100*dead), 0.05, 0.28, C('red'));
plot(ax(2), vo.t*1e3, vo.y - 5*sin(2*pi*1e3*vo.t), 'Color', C('red'));
xlim(ax(2), [1 2.6]); ylim(ax(2), [-1.1 1.1]); ylabel(ax(2), 'output - input (V)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 1.25, interp1(vo.t, vo.y - 5*sin(2*pi*1e3*vo.t), 1.25e-3), sprintf('THD %.0f %% at 5 V, %.0f %% at 1 V', 100*small(3), 100*small(1)), 0.05, -0.18, C('red'));
ttl(f, 'Q2.46  Class-B complementary emitter followers (\pm12 V, 100 \Omega): crossover distortion');
footer(f, m); exportFig(f, cfg, 'q2_46');
end

% =========================================================================
%  Q2.47  Two-diode (class-AB) bias removes the crossover distortion; its quiescent current
% =========================================================================
function q47(cfg)
m = newModel('q2_47_class_ab_bias'); T = 3e-3; t = linspace(0, T, 30001)';
ppsupplies(m); ppin(m, t, 5*sin(2*pi*1e3*t)); abbias(m, '1000'); ppout(m, 'D1:R1', 'D2:R2', '1', '100');
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m); vo = cut(sig(o, 'vo'), 2e-4); [d, a1] = thd(vo, 1e3, 1e-3, 3e-3);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
% class-B reference (bases tied together) and quiescent current of the AB stage
m2 = newModel('q2_47_class_b_ref'); ppsupplies(m2); ppin(m2, t, 5*sin(2*pi*1e3*t)); ppout(m2, 'V1:L1', 'V1:L1', '1', '100');
setSim(m2, T, 'MaxStep', '1e-6'); o2 = sim(m2); vb = cut(sig(o2, 'vo'), 2e-4); db = thd(vb, 1e3, 1e-3, 3e-3); close_system(m2, 0);
m3 = newModel('q2_47_quiescent'); ppsupplies(m3); ppin(m3, [0; 1], [0; 0]); abbias(m3, '1000');
npn(m3, 'Q1', 'BF', '100', 'IS', '1e-14', 'VAF', '1e4'); pnp(m3, 'Q2', 'BF', '100', 'IS', '1e-14', 'VAF', '1e4');
add(m3, 'Re1', lib('R'), 'R', '1'); add(m3, 'Re2', lib('R'), 'R', '1');
w0(m3, 'D1:R1', 'Q1:L1'); w0(m3, 'D2:R2', 'Q2:L1'); iM(m3, 'iq', 'Vcc:L1', 'Q1:R1'); w0(m3, 'Q2:R2', 'Vee:R1');
w0(m3, 'Q1:R2', 'Re1:L1'); w0(m3, 'Q2:R1', 'Re2:L1'); w0(m3, 'Re1:R1', 'Re2:R1'); vM(m3, 'vm', 'Re1:R1', 'GND:L1'); vM(m3, 'vb', 'D1:R1', 'D2:R2');
setSim(m3, 1e-3, 'MaxStep', '1e-5'); o3 = sim(m3); iq = sig(o3, 'iq'); vbias = sig(o3, 'vb'); vm = sig(o3, 'vm'); close_system(m3, 0);
fprintf('class B THD %.2f %%, class AB THD %.3f %% (5 V, 100 ohm, 1 ohm emitter resistors); AB quiescent current %.2f mA, bias spread %.3f V, midpoint %.4f V; AB output peak %.3f V\n', 100*db, 100*d, 1e3*iq.y(end), vbias.y(end), vm.y(end), max(vo.y));
[f, ax] = newFig(2, [1.2 0.9]);
plot(ax(1), vb.t*1e3, vb.y, 'Color', C('red')); plot(ax(1), vo.t*1e3, vo.y, 'Color', C('blue'));
xlim(ax(1), [1 2.6]); ylim(ax(1), [-6 8]); ylabel(ax(1), 'output (V)'); legend(ax(1), {'class B (bases tied)', 'class AB (two diodes)'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 1.25, max(vo.y), sprintf('THD: %.1f %% (B) \\rightarrow %.2f %% (AB)', 100*db, 100*d), 0.04, 0.12, C('blue'));
plot(ax(2), vb.t*1e3, vb.y, 'Color', C('red')); plot(ax(2), vo.t*1e3, vo.y, 'Color', C('blue'));
xlim(ax(2), [1.44 1.56]); ylim(ax(2), [-1.5 1.5]); ylabel(ax(2), 'zoom at the crossing (V)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 1.5, 0, sprintf('AB: both transistors on (%.1f mA quiescent)', 1e3*iq.y(end)), 0.06, 0.3, C('blue'));
ttl(f, 'Q2.47  Class-AB bias with two diode-connected transistors removes the crossover step');
footer(f, 'q2_47_class_ab_bias'); exportFig(f, cfg, 'q2_47');
end

% =========================================================================
%  Q2.48  Class-B efficiency and transistor dissipation vs output amplitude (8 ohm load)
% =========================================================================
function q48(cfg)
m = newModel('q2_48_efficiency'); T = 3e-3; t = linspace(0, T, 30001)';
ppsupplies(m); ppin(m, t, 5*sin(2*pi*1e3*t)); ppout(m, 'V1:L1', 'V1:L1', '0.01', '8');
setSim(m, T, 'MaxStep', '2e-6');
amp = [1.65 2.65 3.65 4.65 5.65 6.65 7.65 8.3 9.15 10.2 11.2 12];
Po = amp; Ps = amp; Vp = amp;
for k = 1:numel(amp)
    setdrive(m, 'v1', [t amp(k)*sin(2*pi*1e3*t)]); o = sim(m);
    vo = sig(o, 'vo'); i1 = sig(o, 'ic1'); tt = linspace(1e-3, 3e-3, 20001)'; tt = tt(1:end-1);
    y = interp1(vo.t, vo.y, tt); Po(k) = mean(y.^2)/8; Ps(k) = 2*12*mean(interp1(i1.t, i1.y, tt)); Vp(k) = (max(y) - min(y))/2;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
eta = Po./Ps; Pd = Ps - Po;
fprintf('amplitude: %s\n out peak V: %s\n P_load W: %s\n P_supply W: %s\n efficiency %%: %s\n dissipation W (both): %s\n', sprintf('%6.1f', amp), sprintf('%6.2f', Vp), sprintf('%6.2f', Po), sprintf('%6.2f', Ps), sprintf('%6.1f', 100*eta), sprintf('%6.2f', Pd));
[f, ax] = newFig(2, [1.0 1.0]);
plot(ax(1), Vp, 100*eta, '-o', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 4); plot(ax(1), Vp, 100*pi/4*Vp/12, '--', 'Color', C('gray'));
xlim(ax(1), [0 11]); ylim(ax(1), [0 90]); ylabel(ax(1), 'efficiency (%)'); legend(ax(1), {'simulated', '(\pi/4)\cdotV_p/V_{CC}'}, 'Location', 'northwest', 'Box', 'off');
[~, km] = max(eta); mark(ax(1), Vp(km), 100*eta(km), sprintf('%.0f %% at %.1f V peak', 100*eta(km), Vp(km)), -0.04, -0.2, C('blue'));
plot(ax(2), Vp, Po, '-o', 'Color', C('green'), 'MarkerFaceColor', C('green'), 'MarkerSize', 4); plot(ax(2), Vp, Pd, '-o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4);
xlim(ax(2), [0 11]); ylim(ax(2), [0 9]); ylabel(ax(2), 'power (W)'); xlabel(ax(2), 'output peak voltage (V)');
legend(ax(2), {'in the load', 'in the two transistors'}, 'Location', 'northwest', 'Box', 'off');
[pm, kd] = max(Pd); mark(ax(2), Vp(kd), pm, sprintf('worst-case heating %.2f W at %.1f V peak', pm, Vp(kd)), 0.04, 0.18, C('red'));
ttl(f, 'Q2.48  Class-B stage into 8 \Omega from \pm12 V: efficiency and where the power goes');
footer(f, m); exportFig(f, cfg, 'q2_48');
end

% =========================================================================
%  Q2.49  Quiescent current vs output-transistor temperature: bias diodes coupled or not
% =========================================================================
function q49(cfg)
m = newModel('q2_49_ab_thermal'); ppsupplies(m); ppin(m, [0; 1], [0; 0]); abbias(m, '1000');
npn(m, 'Q1', 'BF', '100', 'IS', '1e-14', 'VAF', '1e4'); pnp(m, 'Q2', 'BF', '100', 'IS', '1e-14', 'VAF', '1e4');
add(m, 'Re1', lib('R'), 'R', '1'); add(m, 'Re2', lib('R'), 'R', '1');
w0(m, 'D1:R1', 'Q1:L1'); w0(m, 'D2:R2', 'Q2:L1'); iM(m, 'iq', 'Vcc:L1', 'Q1:R1'); w0(m, 'Q2:R2', 'Vee:R1');
w0(m, 'Q1:R2', 'Re1:L1'); w0(m, 'Q2:R1', 'Re2:L1'); w0(m, 'Re1:R1', 'Re2:R1');
setSim(m, 1e-3, 'MaxStep', '1e-5');
Tv = 25:5:85; res = zeros(4, numel(Tv)); rv = {'0.01', '1'};
for j = 1:2
    set_param([m '/Re1'], 'R', rv{j}); set_param([m '/Re2'], 'R', rv{j});
    for coupled = [0 1]
        for k = 1:numel(Tv)
            for q = {'Q1', 'Q2'}, set_param([m '/' q{1}], 'TdeviceEquCoeff', num2str(Tv(k))); end
            Td = 25 + coupled*(Tv(k) - 25);
            for q = {'D1', 'D2'}, set_param([m '/' q{1}], 'TdeviceEquCoeff', num2str(Td)); end
            o = sim(m); res((j - 1)*2 + coupled + 1, k) = sig(o, 'iq').y(end);
        end
    end
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
n = find(Tv == 75);
fprintf('Iq mA at 25 C / 75 C: no RE, diodes cold %.1f / %.1f; no RE, coupled %.1f / %.1f; 1 ohm RE, cold %.1f / %.1f; 1 ohm, coupled %.1f / %.1f\n', ...
    1e3*res(1, 1), 1e3*res(1, n), 1e3*res(2, 1), 1e3*res(2, n), 1e3*res(3, 1), 1e3*res(3, n), 1e3*res(4, 1), 1e3*res(4, n));
[f, ax] = newFig(1, 1.7);
cl = {C('red'), C('green'), C('orange'), C('blue')};
for k = 1:4, semilogy(ax, Tv, 1e3*res(k, :), '-o', 'Color', cl{k}, 'MarkerFaceColor', cl{k}, 'MarkerSize', 3.5); end
set(ax, 'YScale', 'log'); xlim(ax, [25 85]); ylim(ax, [5 3000]); xlabel(ax, 'output transistor temperature (\circC)'); ylabel(ax, 'quiescent current (mA)');
legend(ax, {'0 \Omega, diodes stay at 25 \circC', '0 \Omega, diodes at transistor temperature', '1 \Omega, diodes stay at 25 \circC', '1 \Omega, diodes at transistor temperature'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, 75, 1e3*res(1, n), sprintf('%.0f mA', 1e3*res(1, n)), -0.03, 0.0, cl{1});
mark(ax, 75, 1e3*res(3, n), sprintf('%.0f mA', 1e3*res(3, n)), 0.04, 0.0, cl{3});
mark(ax, 75, 1e3*res(4, n), sprintf('%.1f mA (stable)', 1e3*res(4, n)), 0.0, -0.1, cl{4});
ttl(f, 'Q2.49  Class-AB quiescent current vs temperature: couple the bias diodes and add emitter resistors');
footer(f, m); exportFig(f, cfg, 'q2_49');
end

% =========================================================================
%  Q2.50  Push-pull bring-up faults: scope pictures
% =========================================================================
function q50(cfg)
m = newModel('q2_50_pp_faults'); T = 3e-3; t = linspace(0, T, 30001)';
ppsupplies(m); ppin(m, t, 5*sin(2*pi*1e3*t)); abbias(m, '1000'); ppout(m, 'D1:R1', 'D2:R2', '1', '100');
add(m, 'Rd2', lib('R'), 'R', '1e12'); w0(m, 'Rd2:L1', 'V1:L1'); w0(m, 'Rd2:R1', 'D2:R2');
setSim(m, T, 'MaxStep', '1e-6');
fl = {'good board', 'upper transistor (Q1) open', 'both bias diodes shorted out', 'lower bias resistor open'};
res = cell(1, 4); st = zeros(4, 3);
for k = 1:4
    set_param([m '/Rc1'], 'R', '0.01'); set_param([m '/Rd1'], 'R', '1e12'); set_param([m '/Rd2'], 'R', '1e12'); set_param([m '/Rb'], 'R', '1000');
    switch k
        case 2, set_param([m '/Rc1'], 'R', '1e12');
        case 3, set_param([m '/Rd1'], 'R', '0.01'); set_param([m '/Rd2'], 'R', '0.01');
        case 4
            set_param([m '/Rb'], 'R', '1e12');
    end
    o = sim(m); v = cut(sig(o, 'vo'), 2e-4); res{k} = v; tt = linspace(1e-3, 3e-3, 20001)'; y = interp1(v.t, v.y, tt);
    st(k, :) = [max(y) min(y) mean(y)];
end
set_param([m '/Rd2'], 'R', '1e12'); set_param([m '/Rb'], 'R', '1000');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:4, fprintf('%-30s max %6.3f  min %6.3f  mean %6.3f V\n', fl{k}, st(k, 1), st(k, 2), st(k, 3)); end
[f, ax] = newFig(4, [0.6 0.6 0.6 0.6]);
cl = {C('blue'), C('red'), C('orange'), C('green')};
for k = 1:4
    plot(ax(k), res{k}.t*1e3, 5*sin(2*pi*1e3*res{k}.t), '--', 'Color', C('gray'), 'LineWidth', 0.8); plot(ax(k), res{k}.t*1e3, res{k}.y, 'Color', cl{k});
    xlim(ax(k), [1 3]); ylim(ax(k), [-8 9]); ylabel(ax(k), 'V');
    text(ax(k), 1.02, 7, sprintf('%s: output %.2f to %.2f V', fl{k}, st(k, 2), st(k, 1)), 'FontSize', 7.8, 'Color', cl{k});
end
xlabel(ax(4), 'time (ms)');
ttl(f, 'Q2.50  Class-AB push-pull (\pm12 V, 100 \Omega, 5 V sine): output for common faults');
footer(f, m); exportFig(f, cfg, 'q2_50');
end

%%QFUNCS%%

% =========================================================================
%  Chapter 2 block helpers (Simscape Electrical semiconductors)
% =========================================================================
function npn(m, name, varargin)
% NPN Bipolar Transistor, equation parameters.  Ports: B = L1, C = R1, E = R2.
add(m, name, sprintf('ee_lib/Semiconductors &\nConverters/NPN Bipolar\nTransistor'), 'parameterization', '2', 'prmEquCoeff', '2', ...
    'BF', '100', 'IS', '1e-14', 'VAF', '100', varargin{:});
end

function pnp(m, name, varargin)
% PNP Bipolar Transistor, equation parameters.  Ports: B = L1, E = R1, C = R2 (differs from the NPN block).
add(m, name, sprintf('ee_lib/Semiconductors &\nConverters/PNP Bipolar\nTransistor'), 'parameterization', '2', 'prmEquCoeff', '2', ...
    'BF', '100', 'IS', '1e-14', 'VAF', '100', varargin{:});
end

function s = cut(s, t0)
% Drop the first samples (t < t0): Simscape start-up transient of the initial operating point.
k = s.t >= t0; s.t = s.t(k); s.y = s.y(k);
end

function vM(m, tag, a, b)
% vMeas() with straight (non-autorouted) connections.
add(m, ['VS_' tag], lib('VS'));
w0(m, ['VS_' tag ':L1'], a); w0(m, ['VS_' tag ':R2'], b);
ps2sl(m, tag, ['VS_' tag ':R1'], 'V');
end

function iM(m, tag, a, b)
% iMeas() with straight (non-autorouted) connections.
add(m, ['IS_' tag], lib('IS'));
w0(m, a, ['IS_' tag ':L1']); w0(m, ['IS_' tag ':R2'], b);
ps2sl(m, tag, ['IS_' tag ':R1'], 'A');
end

function w0(m, a, b)
% Like w() but without autorouting (straight connection between the two ports).
add_line(m, port(m, a), port(m, b));
end

function p = spnpn()
% SPICE NPN (Gummel-Poon).  Ports: B = L1, C = R1, substrate = R2, E = R3.
p = sprintf('ee_lib/Additional\nComponents/SPICE Semiconductors/SPICE NPN');
end

% =========================================================================
%  Helpers copied verbatim from make_waveforms.m
% =========================================================================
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
