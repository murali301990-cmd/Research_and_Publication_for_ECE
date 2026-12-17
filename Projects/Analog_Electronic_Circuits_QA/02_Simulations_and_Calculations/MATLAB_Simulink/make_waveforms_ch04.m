function make_waveforms_ch04(qs)
%MAKE_WAVEFORMS_CH04 Build the Simscape models for the Chapter 4 (Operational
% Amplifiers) questions, simulate them and export annotated waveform plots
% for the book (part 6 of each question).
%
%   make_waveforms_ch04          % all questions
%   make_waveforms_ch04([2 9])   % only Q4.2 and Q4.9
%
% Models are saved to simulations/models/q4_K_*.slx (open them in Simulink),
% plots to diagrams/waveforms/q4_K.png.  Requires Simulink + Simscape + Simscape Electrical.

if nargin < 1, qs = 1:50; end
here = fileparts(mfilename('fullpath'));
cfg.models = fullfile(here, 'models');
cfg.plots  = fullfile(here, '..', 'diagrams', 'waveforms');
if ~exist(cfg.models, 'dir'), mkdir(cfg.models); end
if ~exist(cfg.plots, 'dir'), mkdir(cfg.plots); end
load_system('fl_lib'); load_system('nesl_utility'); load_system('ee_lib');
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 8.5, 'defaultLineLineWidth', 1.6);

fns = arrayfun(@(k) str2func(sprintf('q%d', k)), 1:50, 'UniformOutput', false);
for q = qs
    fprintf('\n===== Question 4.%d =====\n', q);
    try
        fns{q}(cfg);
    catch e
        fprintf(2, 'Q4.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

% =========================================================================
%  Q4.1  Inverting amplifier with finite open-loop gain: closed-loop gain and virtual ground
% =========================================================================
function q1(cfg)
m = newModel('q4_1_finite_gain'); dcInit(m);
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); t = linspace(0, 30e-3, 3001)'; drive(m, 'vi', 'Vi:R1', [t 0.1*sin(2*pi*100*t)], 'V'); vG(m, 'vin', 'Vi:L1');
A = [1e5 1e3 100]; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    opa(m, ['U' s], A(k), 1e9, 1e9, 15, -15, 1);
    add(m, ['R1' s], lib('R'), 'R', '1000'); add(m, ['R2' s], lib('R'), 'R', '10000');
    w(m, 'Vi:L1', ['R1' s ':L1']); w(m, ['R1' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['R2' s ':L1']); w(m, ['R2' s ':R1'], ['U' s ':R1']);
    gw(m, ['U' s ':L1']); vG(m, ['vo' s], ['U' s ':R1']); vG(m, ['vm' s], ['U' s ':L2']);
end
simCfg(m, 30e-3, 'MaxStep', '2e-5');
o = sim(m); r = struct();
for k = 1:3
    vo = sig(o, ['vo' nm{k}]); vm = sig(o, ['vm' nm{k}]); z = vo.t > 10e-3;
    r(k).g = -(max(vo.y(z)) - min(vo.y(z)))/0.2; r(k).vm = (max(vm.y(z)) - min(vm.y(z)))/2; r(k).vo = vo; r(k).vmt = vm;
    r(k).th = -10/(1 + 11/A(k));
    fprintf('A = %g: closed-loop gain %.4f (theory %.4f), summing node %.3g V pk\n', A(k), r(k).g, r(k).th, r(k).vm);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.2 1.2]); ms = 1e3; cols = {C('blue'), C('green'), C('red')};
for k = 1:3, plot(ax(1), (r(k).vo.t - 10e-3)*ms, r(k).vo.y, 'Color', cols{k}); end
xlim(ax(1), [0 20]); ylim(ax(1), [-1.3 1.6]); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q4.1  Inverting amplifier R_2/R_1 = 10, 0.1 V pk in: open-loop gain A = 10^5, 10^3 and 100');
legend(ax(1), {sprintf('A = 10^5: gain %.4f', r(1).g), sprintf('A = 10^3: gain %.3f', r(2).g), sprintf('A = 100: gain %.3f', r(3).g)}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
for k = 1:3, plot(ax(2), (r(k).vmt.t - 10e-3)*ms, 1e3*r(k).vmt.y, 'Color', cols{k}); end
set(ax(2), 'YScale', 'linear'); xlim(ax(2), [0 20]); ylim(ax(2), [-12 12]); ylabel(ax(2), 'V_- (mV)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 2.5, 1e3*r(3).vm, sprintf('A = 100: %.1f mV pk = V_{out}/A', 1e3*r(3).vm), 0.04, 0.05, cols{3});
mark(ax(2), 7.5, -1e3*r(2).vm, sprintf('A = 10^3: %.2f mV', 1e3*r(2).vm), 0.04, -0.15, cols{2});
mark(ax(2), 12.5, 0, sprintf('A = 10^5: %.0f µV: a true "virtual ground"', 1e6*r(1).vm), 0.04, 0.25, cols{1});
footer(f, m); exportFig(f, cfg, 'q4_1');
end

% =========================================================================
%  Q4.2  Swapped op-amp inputs: positive feedback latches the output at a rail
% =========================================================================
function q2(cfg)
m = newModel('q4_2_swapped_inputs'); dcInit(m);
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); t = linspace(0, 20e-3, 4001)'; drive(m, 'vi', 'Vi:R1', [t sin(2*pi*100*t)], 'V'); vG(m, 'vin', 'Vi:L1');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    opa(m, ['U' s], 2e5, 1e6, 0.5e6, 13.5, -13.5, 50);
    add(m, ['R1' s], lib('R'), 'R', '10000'); add(m, ['R2' s], lib('R'), 'R', '10000');
    w(m, ['R1' s ':R1'], ['U' s ':R1']); gw(m, ['R2' s ':R1']); vG(m, ['vo' s], ['U' s ':R1']);
end
% a: correct non-inverting amp (signal on +, divider to -); b: inputs swapped
w(m, 'Vi:L1', 'Ua:L1'); w(m, 'R1a:L1', 'Ua:L2'); w(m, 'R2a:L1', 'Ua:L2');
w(m, 'Vi:L1', 'Ub:L2'); w(m, 'R1b:L1', 'Ub:L1'); w(m, 'R2b:L1', 'Ub:L1');
simCfg(m, 20e-3, 'MaxStep', '5e-6');
o = sim(m); vi = sig(o, 'vin'); va = sig(o, 'voa'); vb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ga = (max(va.y) - min(va.y))/2; tsw = vb.t(find(abs(diff(sign(vb.y))) > 0, 2));
fprintf('correct: %.2f V pk (gain %.2f); swapped: output %.2f V from %.3f ms on\n', ga, ga, min(vb.y), 1e3*vb.t(find(vb.y < -13, 1)));
[f, ax] = newFig(1, 2.3); ms = 1e3;
plot(ax(1), vi.t*ms, vi.y, ':', 'Color', C('gray'), 'LineWidth', 1.2);
plot(ax(1), va.t*ms, va.y, 'Color', C('blue')); plot(ax(1), vb.t*ms, vb.y, 'Color', C('red'));
xlim(ax(1), [0 20]); ylim(ax(1), [-16 18]); xlabel(ax(1), 'time (ms)'); ylabel(ax(1), 'V (V)');
ttl(f, 'Q4.2  Gain-of-2 non-inverting amplifier, 1 V pk in: correct wiring vs + and - inputs swapped');
legend(ax(1), {'input', 'correct: negative feedback', 'swapped: positive feedback'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 2.5, ga, sprintf('%.2f V pk: gain 2', ga), 0.03, 0.1, C('blue'));
mark(ax(1), 10, min(vb.y), sprintf('swapped: slams to %.1f V and stays there', min(vb.y)), 0.03, 0.12, C('red'));
text(ax(1), 0.5, -5.5, 'a 1 V input can never flip it back: that needs |V_{in}| > V_{sat}/2 = 6.7 V', 'FontSize', 8, 'Color', C('red'));
footer(f, m); exportFig(f, cfg, 'q4_2');
end

% =========================================================================
%  Q4.3  Feedback around a power stage: MOSFET follower vs op-amp regulated pass element
% =========================================================================
function q3(cfg)
m = newModel('q4_3_feedback_regulator'); dcInit(m);
add(m, 'V12', lib('V'), 'v0', '12'); gw(m, 'V12:R1');
add(m, 'Vref', lib('V'), 'v0', '2.5'); gw(m, 'Vref:R1');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    fet(m, ['Q' s], 'NMOS', 4, 2.0, 'C_iss', '1000', 'C_rss', '100'); w(m, 'V12:L1', ['Q' s ':R1']);
    add(m, ['IL' s], lib('CI')); gw(m, ['IL' s ':L1']); w(m, ['IL' s ':R2'], ['Q' s ':R2']);
    drive(m, ['il' s], ['IL' s ':R1'], [0 0.1; 2e-3 0.1; 2.001e-3 1; 6e-3 1; 6.001e-3 0.1; 10e-3 0.1], 'A');
    add(m, ['Co' s], lib('C'), 'c', '10e-6', 'c_unit', 'F'); w(m, ['Q' s ':R2'], ['Co' s ':L1']); gw(m, ['Co' s ':R1']);
    vG(m, ['vo' s], ['Q' s ':R2']);
end
add(m, 'Vg', lib('V'), 'v0', '7.26'); gw(m, 'Vg:R1'); w(m, 'Vg:L1', 'Qa:L1');
opa(m, 'U', 2e5, 1e6, 1e6, 11.5, 0, 50); add(m, 'R1', lib('R'), 'R', '10000'); add(m, 'R2', lib('R'), 'R', '10000');
w(m, 'Vref:L1', 'U:L1'); w(m, 'Qb:R2', 'R2:L1'); w(m, 'R2:R1', 'U:L2'); w(m, 'U:L2', 'R1:L1'); gw(m, 'R1:R1');
add(m, 'Rgb', lib('R'), 'R', '1000'); add(m, 'Ccomp', lib('C'), 'c', '1e-9', 'c_unit', 'F');
w(m, 'U:R1', 'Rgb:L1'); w(m, 'Rgb:R1', 'Qb:L1'); w(m, 'U:L2', 'Ccomp:L1'); w(m, 'Ccomp:R1', 'U:R1');
simCfg(m, 10e-3, 'MaxStep', '2e-7');
o = sim(m); va = sig(o, 'voa'); vb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2
    if k == 1, v = va; else, v = vb; end
    r(k).lo = mean(v.y(v.t > 1.5e-3 & v.t < 2e-3)); r(k).hi = mean(v.y(v.t > 5e-3 & v.t < 6e-3)); r(k).v = v;
    r(k).dip = min(v.y(v.t > 2e-3 & v.t < 3e-3));
    fprintf('case %d: 0.1 A %.4f V, 1 A %.4f V, change %.1f mV, transient min %.3f V\n', k, r(k).lo, r(k).hi, 1e3*(r(k).hi - r(k).lo), r(k).dip);
end
[f, ax] = newFig(1, 2.3); ms = 1e3;
plot(ax(1), va.t*ms, va.y, 'Color', C('red')); plot(ax(1), vb.t*ms, vb.y, 'Color', C('blue'));
xlim(ax(1), [1 9]); ylim(ax(1), [4.4 5.45]); xlabel(ax(1), 'time (ms), load 0.1 A \rightarrow 1 A at 2 ms, back at 6 ms'); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q4.3  5 V from 12 V with a MOSFET pass element: fixed gate (no feedback) vs op-amp feedback loop');
legend(ax(1), {'gate held at 7.26 V (source follower)', 'op-amp drives the gate: V_{out} = 2.5 V \times (1 + R_2/R_1)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 4, r(1).hi, sprintf('no feedback: %.0f mV droop at 1 A', 1e3*(r(1).lo - r(1).hi)), 0.04, -0.15, C('red'));
mark(ax(1), 7.5, r(2).hi, sprintf('feedback: %.2f mV change', 1e3*abs(r(2).hi - r(2).lo)), 0.04, 0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_3');
end

% =========================================================================
%  Q4.4  The "virtual ground" is only virtual at low frequency (GBW = 1 MHz, gain -10)
% =========================================================================
function q4(cfg)
m = newModel('q4_4_virtual_ground_freq');
add(m, 'VS', lib('CV')); gw(m, 'VS:R2'); drive(m, 'vs', 'VS:R1', [0 0; 1 0], 'V'); vG(m, 'vi', 'VS:L1');
opa(m, 'U', 2e5, 1e6, 1e9, 15, -15, 10);
add(m, 'R1', lib('R'), 'R', '1000'); add(m, 'R2', lib('R'), 'R', '10000');
w(m, 'VS:L1', 'R1:L1'); w(m, 'R1:R1', 'U:L2'); w(m, 'U:L2', 'R2:L1'); w(m, 'R2:R1', 'U:R1'); gw(m, 'U:L1');
vG(m, 'vo', 'U:R1'); vG(m, 'vm', 'U:L2');
dcInit(m); simCfg(m, 1e-3, 'MaxStep', '1e-6');
fq = logspace(1, 6.5, 12);
[G, ~] = acsw(m, fq, {'vo', 'vm'}, 16, 0.1);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
gv = interp1(log10(fq), G(2, :), [2 4 5]); go = interp1(log10(fq), G(1, :), [2 4 5]); f3 = 10^interp1(20*log10(G(1, :)/G(1, 1)), log10(fq), -3);
fprintf('V-/Vin at 100 Hz %.2e, 10 kHz %.3f, 100 kHz %.3f; gain %.3f/%.3f/%.3f; f3dB %.0f kHz\n', gv, go, f3/1e3);
[f, ax] = newFig(1, 2.3);
loglog(ax(1), fq, G(1, :), 'o-', 'Color', C('blue'), 'MarkerSize', 4); loglog(ax(1), fq, G(2, :), 'o-', 'Color', C('red'), 'MarkerSize', 4);
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [10 3e6]); ylim(ax(1), [1e-5 30]); xlabel(ax(1), 'frequency (Hz)'); ylabel(ax(1), '|V| / |V_{in}|');
ttl(f, 'Q4.4  Gain -10, GBW 1 MHz: closed-loop gain and the "virtual ground" versus frequency');
legend(ax(1), {'|V_{out}/V_{in}|', '|V_-/V_{in}| (the "virtual ground")'}, 'Location', 'southeast', 'Box', 'off');
text(ax(1), 100*1.2, gv(1)*2.5, sprintf('%.1e at 100 Hz', gv(1)), 'FontSize', 8, 'Color', C('red'));
text(ax(1), 1e5*0.6, gv(3)*2.6, sprintf('%.2f at 100 kHz', gv(3)), 'FontSize', 8, 'Color', C('red'), 'HorizontalAlignment', 'right');
text(ax(1), f3*1.3, 10, sprintf('f_{3dB} = %.0f kHz = GBW/11', f3/1e3), 'FontSize', 8, 'Color', C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_4');
end

% =========================================================================
%  Q4.5  Desensitization: closed-loop gain of 10 with open-loop gain 10^3 ... 10^6
% =========================================================================
function q5(cfg)
m = newModel('q4_5_desensitization'); dcInit(m);
add(m, 'Vi', lib('V'), 'v0', '0.5'); gw(m, 'Vi:R1');
A = [1e3 1e4 1e5 1e6];
for k = 1:4
    s = sprintf('%d', k);
    opa(m, ['U' s], A(k), 1e9, 1e9, 15, -15, 1);
    add(m, ['R1' s], lib('R'), 'R', '1000'); add(m, ['R2' s], lib('R'), 'R', '9000');
    w(m, 'Vi:L1', ['U' s ':L1']); w(m, ['U' s ':R1'], ['R2' s ':L1']); w(m, ['R2' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['R1' s ':L1']); gw(m, ['R1' s ':R1']);
    vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 1e-3, 'MaxStep', '1e-5');
o = sim(m); g = zeros(1, 4);
for k = 1:4, v = sig(o, sprintf('vo%d', k)); g(k) = v.y(end)/0.5; end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
err = 100*(g/10 - 1); fprintf('A %g: G %.5f err %.4f %%\n', [A; g; err]);
[f, ax] = newFig(1, 2.2);
semilogx(ax(1), A, g, 'o-', 'Color', C('blue'), 'MarkerFaceColor', C('blue'));
set(ax(1), 'XScale', 'log'); xlim(ax(1), [5e2 2e6]); ylim(ax(1), [9.88 10.01]); xlabel(ax(1), 'open-loop gain A'); ylabel(ax(1), 'closed-loop gain');
yline(ax(1), 10, '--', 'Color', C('gray')); text(ax(1), 6e2, 10.004, 'ideal 1 + R_2/R_1 = 10', 'FontSize', 8, 'Color', C('gray'));
ttl(f, 'Q4.5  Non-inverting gain of 10: closed-loop gain versus open-loop gain A');
dxs = [0.05 0.05 0.03 -0.05]; dys = [0.1 -0.2 -0.3 -0.45];
for k = 1:4, mark(ax(1), A(k), g(k), sprintf('A = 10^%d: %.4f (%.3f %%)', round(log10(A(k))), g(k), err(k)), dxs(k), dys(k), C('blue')); end
footer(f, m); exportFig(f, cfg, 'q4_5');
end

% =========================================================================
%  Q4.6  Inverting amplifier input impedance and source loading (R1 = 10 k, gain -10)
% =========================================================================
function q6(cfg)
m = newModel('q4_6_inverting_input_z'); dcInit(m);
add(m, 'Vs', lib('CV')); gw(m, 'Vs:R2'); t = linspace(0, 10e-3, 2001)'; drive(m, 'vs', 'Vs:R1', [t 0.1*sin(2*pi*1000*t)], 'V');
nm = {'a', 'b'}; rs = {'10e3', '1e-3'};
for k = 1:2
    s = nm{k};
    opa(m, ['U' s], 1e6, 1e9, 1e9, 15, -15, 1);
    add(m, ['Rs' s], lib('R'), 'R', rs{k}); add(m, ['R1' s], lib('R'), 'R', '10e3'); add(m, ['R2' s], lib('R'), 'R', '100e3');
    w(m, 'Vs:L1', ['Rs' s ':L1']); w(m, ['Rs' s ':R1'], ['R1' s ':L1']); gw(m, ['U' s ':L1']);
    w(m, ['R1' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['R2' s ':L1']); w(m, ['R2' s ':R1'], ['U' s ':R1']);
    vG(m, ['vo' s], ['U' s ':R1']); vG(m, ['vin' s], ['R1' s ':L1']);
end
simCfg(m, 10e-3, 'MaxStep', '1e-5');
o = sim(m); va = sig(o, 'voa'); vb = sig(o, 'vob'); ia = sig(o, 'vina'); ib = sig(o, 'vinb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ga = (max(va.y) - min(va.y))/0.2; gb = (max(vb.y) - min(vb.y))/0.2;
fprintf('input node: %.4f V pk of 0.1 V; gain %.3f (expected -R2/(Rs+R1) = %.3f)\n', max(ia.y), ga, 100/20);
[f, ax] = newFig(1, 2.0); ms = 1e3;
plot(ax(1), t*ms, 0.1*sin(2*pi*1000*t), ':', 'Color', C('gray'), 'LineWidth', 1.2);
plot(ax(1), ia.t*ms, ia.y, 'Color', C('red')); plot(ax(1), va.t*ms, va.y/10, 'Color', C('blue'));
xlim(ax(1), [0 4]); ylim(ax(1), [-0.12 0.12]); xlabel(ax(1), 'time (ms)'); ylabel(ax(1), 'V (V), output shown \div 10');
ttl(f, 'Q4.6  Inverting amplifier with R_1 = 10 k\Omega fed from a 10 k\Omega source: the source is loaded');
legend(ax(1), {'open-circuit source voltage', 'voltage at the R_1 input (source loaded by R_1)', 'V_{out} \div 10'}, 'Location', 'south', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 0.25, max(ia.y), sprintf('only %.3f V pk reaches R_1: divider R_1/(R_s + R_1) = 1/2', max(ia.y)), 0.04, 0.07, C('red'));
mark(ax(1), 0.75, -max(va.y)/10, sprintf('gain %.2f instead of -10', ga), 0.04, -0.08, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_6');
end

% =========================================================================
%  Q4.7  Non-inverting amplifier input range and common-mode swing: follower with rail limits
% =========================================================================
function q7(cfg)
m = newModel('q4_7_follower_range'); dcInit(m);
add(m, 'V15', lib('V'), 'v0', '15'); gw(m, 'V15:R1');
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [0 -14; 1 14], 'V'); vG(m, 'vin', 'Vi:L1');
nm = {'a', 'b'}; lim = [13.4 3.9];
for k = 1:2
    s = nm{k};
    opa(m, ['U' s], 2e5, 1e6, 1e8, lim(k), -lim(k), 25);
    add(m, ['RL' s], lib('R'), 'R', '1000');
    w(m, 'Vi:L1', ['U' s ':L1']); w(m, ['U' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':R1'], ['RL' s ':L1']); gw(m, ['RL' s ':R1']);
    vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vin'); z = v.t > 0.005; x = v.y(z); va = sig(o, 'voa'); vb = sig(o, 'vob'); ya = va.y(z); yb = vb.y(z);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('follower: unity gain, clips at +%.2f / %.2f V (15 V supplies) and +%.2f / %.2f V (5 V supplies); gain error mid-range %.4f\n', max(ya), min(ya), max(yb), min(yb), yat(x, ya, 2)/2);
[f, ax] = newFig(1, 2.2);
plot(ax(1), x, x, ':', 'Color', C('gray'), 'LineWidth', 1.2); plot(ax(1), x, ya, 'Color', C('blue')); plot(ax(1), x, yb, 'Color', C('red'));
xlim(ax(1), [-14 14]); ylim(ax(1), [-15 15]); xlabel(ax(1), 'input voltage (V)'); ylabel(ax(1), 'output voltage (V)');
ttl(f, 'Q4.7  Unity-gain follower into 1 k\Omega: output swing is set by the supplies, not by the gain');
legend(ax(1), {'ideal', 'op-amp output limited to \pm13.4 V (\pm15 V supplies)', 'output limited to \pm3.9 V (\pm5 V supplies)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), max(ya), max(ya), sprintf('clips at +%.1f V', max(ya)), -0.04, -0.2, C('blue'));
mark(ax(1), max(yb), max(yb), sprintf('clips at +%.1f V', max(yb)), 0.1, -0.1, C('red'));
footer(f, m); exportFig(f, cfg, 'q4_7');
end

% =========================================================================
%  Q4.8  Difference amplifier: resistor mismatch and CMRR
% =========================================================================
function q8(cfg)
m = newModel('q4_8_difference_amp'); dcInit(m);
add(m, 'Vcm', lib('CV')); gw(m, 'Vcm:R2'); drive(m, 'vcm', 'Vcm:R1', [0 -5; 1 5], 'V'); vG(m, 'vcmm', 'Vcm:L1');
tol = [0 0.001 0.01]; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    opa(m, ['U' s], 1e6, 1e9, 1e9, 15, -15, 1);
    add(m, ['R1' s], lib('R'), 'R', '10000'); add(m, ['R2' s], lib('R'), 'R', '100000');
    add(m, ['R3' s], lib('R'), 'R', '10000'); add(m, ['R4' s], lib('R'), 'R', sprintf('%.8g', 100000*(1 - tol(k))));
    w(m, 'Vcm:L1', ['R1' s ':L1']); w(m, ['R1' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['R2' s ':L1']); w(m, ['R2' s ':R1'], ['U' s ':R1']);
    w(m, 'Vcm:L1', ['R3' s ':L1']); w(m, ['R3' s ':R1'], ['U' s ':L1']); w(m, ['U' s ':L1'], ['R4' s ':L1']); gw(m, ['R4' s ':R1']);
    vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vcmm'); z = v.t > 0.005; x = v.y(z); cols = {C('blue'), C('green'), C('red')};
for k = 1:3
    vo = sig(o, ['vo' nm{k}]); r(k).y = vo.y(z); r(k).acm = (yat(x, r(k).y, 4.9) - yat(x, r(k).y, -4.9))/9.8; r(k).cmrr = 20*log10(10/max(abs(r(k).acm), 1e-12));
    fprintf('R4 tolerance %.1f %%: Acm %.3e, CMRR %.1f dB, output at 5 V common mode %.3f V\n', 100*tol(k), r(k).acm, r(k).cmrr, yat(x, r(k).y, 5));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(1, 2.2);
for k = 1:3, plot(ax(1), x, 1e3*r(k).y, 'Color', cols{k}); end
xlim(ax(1), [-5 5]); xlabel(ax(1), 'common-mode input voltage (V), both inputs together'); ylabel(ax(1), 'output (mV)');
ttl(f, 'Q4.8  Difference amplifier (gain 10): a common-mode input reaches the output through resistor mismatch');
legend(ax(1), {'matched resistors', 'R_4 low by 0.1 %', 'R_4 low by 1 %'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 4.9, 1e3*r(2).y(end), sprintf('0.1 %%: CMRR %.0f dB (%.1f mV at 4.9 V)', r(2).cmrr, 1e3*r(2).y(end)), -0.05, 0.12, cols{2});
mark(ax(1), 4.9, 1e3*r(3).y(end), sprintf('1 %%: CMRR %.0f dB (%.0f mV at 4.9 V)', r(3).cmrr, 1e3*r(3).y(end)), -0.05, -0.12, cols{3});
mark(ax(1), 2, 0, 'matched: 0 mV (ideal op-amp)', 0.05, 0.15, cols{1});
footer(f, m); exportFig(f, cfg, 'q4_8');
end

% =========================================================================
%  Q4.9  Summing / inverting stage as a mixer: three inputs, one op-amp
% =========================================================================
function q9(cfg)
m = newModel('q4_9_summing_amp'); dcInit(m);
t = linspace(0, 5e-3, 5001)';
srcs = {'A', 'B', 'C'}; amp = [0.5 0.25 0.125]; frq = [1000 3000 7000]; rin = [10000 10000 20000];
opa(m, 'U', 1e6, 1e9, 1e9, 15, -15, 1); gw(m, 'U:L1'); add(m, 'Rf', lib('R'), 'R', '10000');
for k = 1:3
    add(m, ['V' srcs{k}], lib('CV')); gw(m, ['V' srcs{k} ':R2']); drive(m, ['v' lower(srcs{k})], ['V' srcs{k} ':R1'], [t amp(k)*sin(2*pi*frq(k)*t)], 'V');
    add(m, ['R' srcs{k}], lib('R'), 'R', sprintf('%g', rin(k))); w(m, ['V' srcs{k} ':L1'], ['R' srcs{k} ':L1']); w(m, ['R' srcs{k} ':R1'], 'U:L2');
end
w(m, 'U:L2', 'Rf:L1'); w(m, 'Rf:R1', 'U:R1'); vG(m, 'vo', 'U:R1'); vG(m, 'vm', 'U:L2');
simCfg(m, 5e-3, 'MaxStep', '5e-6');
o = sim(m); vo = sig(o, 'vo'); vm = sig(o, 'vm');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ideal = -(10/10*amp(1)*sin(2*pi*frq(1)*vo.t) + 10/10*amp(2)*sin(2*pi*frq(2)*vo.t) + 10/20*amp(3)*sin(2*pi*frq(3)*vo.t));
err = max(abs(vo.y - ideal)); fprintf('sum: max error vs ideal %.2e V; peak %.3f V; summing node peak %.2e V\n', err, max(abs(vo.y)), max(abs(vm.y)));
tu = (0:4999)'*1e-6; yu = interp1(vo.t, vo.y, tu); Y = abs(fft(yu))/5000*2; fr = (0:4999)'/5e-3;
for k = 1:3, [~, j] = min(abs(fr - frq(k))); h(k) = Y(j); end
fprintf('tone amplitudes at 1/3/7 kHz: %.4f %.4f %.4f V (expected 0.5, 0.25, 0.0625)\n', h);
[f, ax] = newFig(2, [1.2 1.0]); ms = 1e3;
plot(ax(1), vo.t*ms, vo.y, 'Color', C('blue')); plot(ax(1), vo.t*ms, ideal, ':', 'Color', C('red'), 'LineWidth', 1.1);
xlim(ax(1), [0 3]); ylim(ax(1), [-1.2 1.2]); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q4.9  Inverting summing amplifier: three tones, gains -1, -1 and -0.5, one op-amp');
legend(ax(1), {'simulated output', 'ideal -(V_A + V_B + V_C/2)'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
bar(ax(2), frq/1e3, h, 0.5, 'FaceColor', C('blue'), 'EdgeColor', 'none'); xlim(ax(2), [0 8.5]); ylim(ax(2), [0 0.62]); ylabel(ax(2), 'tone amplitude at the output (V)'); xlabel(ax(2), 'frequency (kHz)');
for k = 1:3, text(ax(2), frq(k)/1e3, h(k) + 0.04, sprintf('%.3f V', h(k)), 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('blue')); end
text(ax(2), 3.4, 0.5, {sprintf('summing node moves only %.1f µV pk:', 1e6*max(abs(vm.y))), 'the sources cannot load each other'}, 'FontSize', 8, 'Color', C('dark'));
footer(f, m); exportFig(f, cfg, 'q4_9');
end

% =========================================================================
%  Q4.10  Op-amp output driving a 100 pF cable-like load: unity-gain follower ringing
% =========================================================================
function q10(cfg)
m = newModel('q4_10_follower_cap_load');
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [0 0; 1e-6 0; 1.01e-6 1; 40e-6 1], 'V'); vG(m, 'vin', 'Vi:L1');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    opa(m, ['U' s], 2e5, 2e6, 1e8, 15, -15, 100);
    w(m, 'Vi:L1', ['U' s ':L1']);
    add(m, ['Cl' s], lib('C'), 'c', '10e-9', 'c_unit', 'F'); gw(m, ['Cl' s ':R1']);
    if k == 1
        w(m, ['U' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':R1'], ['Cl' s ':L1']);
    else
        add(m, ['Rx' s], lib('R'), 'R', '50'); w(m, ['U' s ':R1'], ['Rx' s ':L1']); w(m, ['Rx' s ':R1'], ['Cl' s ':L1']);
        add(m, ['Rf' s], lib('R'), 'R', '1000'); add(m, ['Cf' s], lib('C'), 'c', '4.7e-9', 'c_unit', 'F');
        w(m, ['Cl' s ':L1'], ['Rf' s ':L1']); w(m, ['Rf' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':R1'], ['Cf' s ':L1']); w(m, ['Cf' s ':R1'], ['U' s ':L2']);
    end
    vG(m, ['vo' s], ['Cl' s ':L1']);
end
dcInit(m); simCfg(m, 40e-6, 'MaxStep', '2e-9');
o = sim(m); va = sig(o, 'voa'); vb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
r(1).pk = max(va.y); r(2).pk = max(vb.y); r(1).v = va; r(2).v = vb;
for k = 1:2, v = r(k).v; r(k).ts = 1e6*(v.t(find(abs(v.y - 1) > 0.02 & v.t > 1e-6, 1, 'last')) - 1e-6); end
fprintf('direct: overshoot %.1f %%, settles (2 %%) after %.2f us; 50 ohm + dual-path feedback: overshoot %.1f %%, %.2f us\n', 100*(r(1).pk - 1), r(1).ts, 100*(r(2).pk - 1), r(2).ts);
[f, ax] = newFig(1, 2.2); us = 1e6;
plot(ax(1), (va.t - 1e-6)*us, va.y, 'Color', C('red')); plot(ax(1), (vb.t - 1e-6)*us, vb.y, 'Color', C('blue'));
xlim(ax(1), [-0.5 12]); ylim(ax(1), [-0.1 1.8]); xlabel(ax(1), 'time after the input step (µs)'); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q4.10  Unity-gain follower driving 10 nF: direct vs isolation + dual-path feedback');
legend(ax(1), {'direct: R_{out} + C_L add a pole inside the loop', '50 \Omega + R_f 1 k\Omega from the load + C_f 4.7 nF from the output pin'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 0.9, r(1).pk, sprintf('%.0f %% overshoot, rings for %.1f µs', 100*(r(1).pk - 1), r(1).ts), 0.15, -0.05, C('red'));
mark(ax(1), 8, 1, sprintf('%.0f %% overshoot, settles in %.1f µs', 100*max(r(2).pk - 1, 0), r(2).ts), 0.04, -0.25, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_10');
end

% =========================================================================
%  Q4.11  Floating-load current source: I = Vin/R for any load up to the output limit
% =========================================================================
function q11(cfg)
RL = [10 100 1e3 5e3 10e3 12e3 15e3 20e3]; I = zeros(size(RL)); V = I;
m = newModel('q4_11_floating_load_cs'); dcInit(m);
add(m, 'Vin', lib('V'), 'v0', '1'); gw(m, 'Vin:R1');
opa(m, 'U', 2e5, 1e6, 1e8, 13.4, -13.4, 1);
add(m, 'R', lib('R'), 'R', '1000'); add(m, 'RL', lib('R'), 'R', '1000');
w(m, 'Vin:L1', 'U:L1'); w(m, 'U:L2', 'R:L1'); gw(m, 'R:R1');
iMeas(m, 'il', 'U:R1', 'RL:L1'); w(m, 'RL:R1', 'U:L2'); vG(m, 'vo', 'U:R1');
simCfg(m, 1e-3, 'MaxStep', '1e-4');
for k = 1:numel(RL)
    set_param([m '/RL'], 'R', sprintf('%.6g', RL(k))); o = sim(m); i = sig(o, 'il'); v = sig(o, 'vo'); I(k) = i.y(end); V(k) = v.y(end);
    fprintf('RL %6.0f ohm: I %.4f mA, output %.2f V\n', RL(k), 1e3*I(k), V(k));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.1 1.1]);
set(ax(1), 'XScale', 'log'); set(ax(2), 'XScale', 'log'); plot(ax(1), RL, 1e3*I, 'o-', 'Color', C('blue'), 'MarkerFaceColor', C('blue'));
xlim(ax(1), [8 3e4]); ylim(ax(1), [0 1.2]); ylabel(ax(1), 'load current (mA)');
ttl(f, 'Q4.11  Op-amp current source (V_{in} = 1 V, R = 1 k\Omega, floating load): current vs load resistance');
mark(ax(1), 1e3, 1e3*I(3), sprintf('%.3f mA from 10 \\Omega to 12 k\\Omega: I = V_{in}/R', 1e3*I(3)), 0.1, -0.2, C('blue'));
mark(ax(1), 15e3, 1e3*I(7), sprintf('%.2f mA: output has hit the %.1f V limit', 1e3*I(7), V(7)), -0.05, 0.25, C('red'));
plot(ax(2), RL, V, 'o-', 'Color', C('red'), 'MarkerFaceColor', C('red')); yline(ax(2), 13.4, '--', 'Color', C('gray'));
xlim(ax(2), [8 3e4]); ylim(ax(2), [0 15]); ylabel(ax(2), 'op-amp output (V)'); xlabel(ax(2), 'load resistance (\Omega)');
mark(ax(2), 10e3, V(5), sprintf('V_{out} = I(R_L + R) = %.1f V at 10 k\\Omega', V(5)), -0.05, 0.1, C('red'));
footer(f, m); exportFig(f, cfg, 'q4_11');
end

% =========================================================================
%  Q4.12  High-current MOSFET current sink (battery-discharge / electronic load): constant 1 A, dissipation vs supply
% =========================================================================
function q12(cfg)
RL = [0.5 2 4 6 8 10 10.5]; I = zeros(size(RL)); P = I; Vd = I;
m = newModel('q4_12_mosfet_cs'); dcInit(m);
add(m, 'V12', lib('V'), 'v0', '12'); gw(m, 'V12:R1'); add(m, 'Vin', lib('V'), 'v0', '1'); gw(m, 'Vin:R1');
fet(m, 'Q', 'NMOS', 4, 3, 'C_iss', '2000', 'C_rss', '200'); add(m, 'RL', lib('R'), 'R', '4'); add(m, 'Rs', lib('R'), 'R', '1');
opa(m, 'U', 2e5, 1e6, 1e8, 13.4, -13.4, 50);
w(m, 'V12:L1', 'RL:L1'); iMeas(m, 'i', 'RL:R1', 'Q:R1'); w(m, 'Q:R2', 'Rs:L1'); gw(m, 'Rs:R1');
w(m, 'Vin:L1', 'U:L1'); w(m, 'Q:R2', 'U:L2'); w(m, 'U:R1', 'Q:L1'); vG(m, 'vd', 'Q:R1');
simCfg(m, 1e-3, 'MaxStep', '1e-5');
for k = 1:numel(RL)
    set_param([m '/RL'], 'R', sprintf('%.6g', RL(k))); o = sim(m); i = sig(o, 'i'); v = sig(o, 'vd'); I(k) = i.y(end); Vd(k) = v.y(end);
    P(k) = (Vd(k) - 1)*I(k); fprintf('RL %5.1f ohm: I %.4f A, V_drain %.2f V, P_FET %.2f W\n', RL(k), I(k), Vd(k), P(k));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.1 1.1]);
plot(ax(1), RL, I, 'o-', 'Color', C('blue'), 'MarkerFaceColor', C('blue')); xlim(ax(1), [0 11]); ylim(ax(1), [0 1.2]); ylabel(ax(1), 'load current (A)');
ttl(f, 'Q4.12  Op-amp + MOSFET current sink (1 V, R_S = 1 \Omega) on a 12 V source');
mark(ax(1), 6, I(4), sprintf('%.3f A for every load from 0.5 to 10.5 \Omega', I(4)), 0.05, -0.2, C('blue'));
bar(ax(2), RL, P, 0.35, 'FaceColor', C('red'), 'EdgeColor', 'none'); xlim(ax(2), [0 11]); ylim(ax(2), [0 12]); ylabel(ax(2), 'MOSFET power (W)'); xlabel(ax(2), 'load resistance (\Omega)');
mark(ax(2), 0.5, P(1), sprintf('%.1f W with a 0.5 \\Omega load: the MOSFET burns the rest of the 12 V', P(1)), 0.1, -0.1, C('red'));
footer(f, m); exportFig(f, cfg, 'q4_12');
end

% =========================================================================
%  Q4.13  Integrator: ramp rate, hold and reset
% =========================================================================
function q13(cfg)
m = newModel('q4_13_integrator'); dcInit(m);
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [0 0; 0.5e-3 0; 0.5001e-3 0.5; 1.5e-3 0.5; 1.5001e-3 0; 2.5e-3 0; 2.5001e-3 0.5; 6e-3 0.5], 'V'); vG(m, 'vin', 'Vi:L1');
opa(m, 'U', 2e5, 1e6, 1e8, 13.4, -13.4, 1); add(m, 'R', lib('R'), 'R', '10000'); add(m, 'C', lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'SW', lib('SW'), 'R_closed', '10', 'G_open', '1e-12'); drive(m, 'rst', 'SW:R1', [0 0; 1.8e-3 0; 1.8001e-3 1; 2.2e-3 1; 2.2001e-3 0; 6e-3 0], '1');
gw(m, 'U:L1'); w(m, 'Vi:L1', 'R:L1'); w(m, 'R:R1', 'U:L2'); w(m, 'U:L2', 'C:L1'); w(m, 'C:R1', 'U:R1'); w(m, 'U:L2', 'SW:L1'); w(m, 'SW:R2', 'U:R1'); vG(m, 'vo', 'U:R1');
simCfg(m, 6e-3, 'MaxStep', '2e-6');
o = sim(m); vi = sig(o, 'vin'); vo = sig(o, 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v1 = interp1(vo.t, vo.y, [0.5e-3 1.0e-3 1.5e-3 1.7e-3 2.4e-3 6e-3]);
slope = (v1(2) - v1(1))/0.5; fprintf('ramp slope %.2f V/ms (expected -V/RC = -0.5/0.1ms = -5); at 1.5 ms %.3f V; held %.3f V at 1.7 ms; after reset %.3f V; end %.2f V\n', slope, v1(3), v1(4), v1(5), v1(6));
[f, ax] = newFig(2, [0.8 1.4]); ms = 1e3;
plot(ax(1), vi.t*ms, vi.y, 'Color', C('gray')); xlim(ax(1), [0 6]); ylim(ax(1), [-0.1 0.7]); ylabel(ax(1), 'V_{in} (V)');
ttl(f, 'Q4.13  Inverting integrator (R = 10 k\Omega, C = 10 nF, RC = 0.1 ms): ramp, hold, reset, ramp to the rail');
plot(ax(2), vo.t*ms, vo.y, 'Color', C('blue')); xlim(ax(2), [0 6]); ylim(ax(2), [-15 2]); ylabel(ax(2), 'V_{out} (V)'); xlabel(ax(2), 'time (ms)');
xline(ax(2), 2, ':', 'Color', C('gray')); text(ax(2), 0.1, -9, 'reset switch closed 1.8-2.2 ms (dotted line)', 'FontSize', 8, 'Color', C('gray'));
mark(ax(2), 1.0, v1(2), sprintf('ramp %.2f V/ms = -V_{in}/RC', slope), 0.05, 0.08, C('blue'));
mark(ax(2), 1.7, v1(4), sprintf('V_{in} = 0: holds %.2f V', v1(4)), 0.12, -0.06, C('blue'));
mark(ax(2), 5.6, min(vo.y), sprintf('keeps integrating until the output limit: %.1f V', min(vo.y)), -0.03, 0.15, C('red'));
footer(f, m); exportFig(f, cfg, 'q4_13');
end

% =========================================================================
%  Q4.14  Integrator drift: Vos = 5 mV integrates to the rail; a parallel R_f stops it
% =========================================================================
function q14(cfg)
m = newModel('q4_14_integrator_drift');
nm = {'a', 'b'}; r = struct();
add(m, 'Vos', lib('V'), 'v0', '0.005'); gw(m, 'Vos:R1');
for k = 1:2
    s = nm{k};
    opa(m, ['U' s], 2e5, 1e6, 1e8, 13.4, -13.4, 1); add(m, ['R' s], lib('R'), 'R', '10000'); add(m, ['C' s], lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Vos:L1', ['U' s ':L1']); gw(m, ['R' s ':L1']); w(m, ['R' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['C' s ':L1']); w(m, ['C' s ':R1'], ['U' s ':R1']);
    vG(m, ['vo' s], ['U' s ':R1']);
end
add(m, 'Rf', lib('R'), 'R', '1e6'); w(m, 'Ub:L2', 'Rf:L1'); w(m, 'Rf:R1', 'Ub:R1');
simCfg(m, 0.4, 'MaxStep', '1e-4');
o = sim(m); va = sig(o, 'voa'); vb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
trail = va.t(find(va.y > 13.0, 1)); sl = (interp1(va.t, va.y, 0.1) - interp1(va.t, va.y, 0.05))/0.05;
fprintf('no Rf: slope %.1f V/s (expected %.1f), rail after %.0f ms; with 1 M: settles at %.3f V (expected %.3f), tau %.1f ms\n', sl, 0.005/(10e3*10e-9), 1e3*trail, vb.y(end), 0.005*101, 1e3*1e6*10e-9);
[f, ax] = newFig(1, 2.3); ms = 1e3;
plot(ax(1), va.t*ms, va.y, 'Color', C('red')); plot(ax(1), vb.t*ms, vb.y, 'Color', C('blue'));
xlim(ax(1), [0 400]); ylim(ax(1), [-1 15]); xlabel(ax(1), 'time (ms)'); ylabel(ax(1), 'V_{out} (V), input grounded');
ttl(f, 'Q4.14  Integrator, input grounded, 5 mV offset: drift to the rail vs a 1 M\Omega feedback resistor');
legend(ax(1), {'pure integrator (R = 10 k\Omega, C = 10 nF)', 'with 1 M\Omega across C (DC gain -100)'}, 'Location', 'east', 'Box', 'off');
mark(ax(1), 1e3*trail, 13.0, sprintf('V_{os}/RC = %.0f V/s: at the rail after %.0f ms', sl, 1e3*trail), -0.04, -0.2, C('red'));
mark(ax(1), 300, vb.y(end), sprintf('settles at %.2f V = V_{os}(1 + R_f/R) (time constant 10 ms)', vb.y(end)), -0.04, 0.1, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_14');
end

% =========================================================================
%  Q4.15  AC-coupled non-inverting amplifier: the missing DC return path for the bias current
% =========================================================================
function q15(cfg)
m = newModel('q4_15_bias_return');
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); t = linspace(0, 0.4, 40001)'; drive(m, 'vi', 'Vi:R1', [t 0.005*sin(2*pi*1000*t)], 'V');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    opa(m, ['U' s], 2e5, 1e6, 1e8, 13.4, -13.4, 1); add(m, ['Cc' s], lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['R1' s], lib('R'), 'R', '1000'); add(m, ['R2' s], lib('R'), 'R', '10000');
    add(m, ['Ib' s], lib('CI')); gw(m, ['Ib' s ':L1']); w(m, ['Ib' s ':R2'], ['U' s ':L1']); drive(m, ['ib' s], ['Ib' s ':R1'], [0 -1e-6; 0.4 -1e-6], 'A');
    w(m, 'Vi:L1', ['Cc' s ':L1']); w(m, ['Cc' s ':R1'], ['U' s ':L1']);
    w(m, ['U' s ':R1'], ['R2' s ':L1']); w(m, ['R2' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['R1' s ':L1']); gw(m, ['R1' s ':R1']); vG(m, ['vo' s], ['U' s ':R1']);
end
add(m, 'Rb', lib('R'), 'R', '100e3'); w(m, 'Ub:L1', 'Rb:L1'); gw(m, 'Rb:R1');
simCfg(m, 0.4, 'MaxStep', '5e-5');
o = sim(m); va = sig(o, 'voa'); vb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
trail = va.t(find(va.y > 13.0, 1)); vbf = mean(vb.y(vb.t > 0.3)); vbs = interp1(vb.t, vb.y, 0.2); sl = (interp1(va.t, va.y, 0.008) - interp1(va.t, va.y, 0.002))/0.006;
fprintf('no resistor: ramps %.0f V/s (Ib/C x gain 11 = %.0f), at the rail after %.0f ms; 100 k: output %.3f V (expected 11 x 0.1 V = 1.1 V)\n', sl, 1e-6/10e-9*11, 1e3*trail, vbf);
[f, ax] = newFig(1, 2.3); ms = 1e3;
plot(ax(1), va.t*ms, va.y, 'Color', C('red')); plot(ax(1), vb.t*ms, vb.y, 'Color', C('blue'));
xlim(ax(1), [0 100]); ylim(ax(1), [-1 15]); xlabel(ax(1), 'time (ms)'); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q4.15  AC-coupled gain-of-11 stage, 1 µA bias current: with and without a DC return resistor');
legend(ax(1), {'no resistor: I_B charges C', 'R_B = 100 k\Omega to ground'}, 'Location', 'east', 'Box', 'off');
mark(ax(1), 1e3*trail, 13.0, sprintf('%.0f V/s: at the rail after %.0f ms', sl, 1e3*trail), -0.04, -0.2, C('red'));
mark(ax(1), 70, vbf, sprintf('R_B: output offset %.2f V = (1 + R_2/R_1) I_B R_B', vbf), -0.04, 0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_15');
end

% =========================================================================
%  Q4.16  Comparator without and with hysteresis on a noisy ramp
% =========================================================================
function q16(cfg)
m = newModel('q4_16_hysteresis'); dcInit(m);
t = linspace(0, 20e-3, 20001)'; vin = -3 + 300*t + 0.4*sin(2*pi*3000*t);
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t vin], 'V'); vG(m, 'vin', 'Vi:L1');
opa(m, 'Ua', 2e5, 1e7, 1e9, 13.4, -13.4, 10); w(m, 'Vi:L1', 'Ua:L1'); gw(m, 'Ua:L2'); vG(m, 'voa', 'Ua:R1');
opa(m, 'Ub', 2e5, 1e7, 1e9, 13.4, -13.4, 10); add(m, 'R1', lib('R'), 'R', '1000'); add(m, 'R2', lib('R'), 'R', '10000');
w(m, 'Vi:L1', 'R1:L1'); w(m, 'R1:R1', 'Ub:L1'); w(m, 'Ub:L1', 'R2:L1'); w(m, 'R2:R1', 'Ub:R1'); gw(m, 'Ub:L2'); vG(m, 'vob', 'Ub:R1');
simCfg(m, 20e-3, 'MaxStep', '5e-6');
o = sim(m); va = sig(o, 'voa'); vb = sig(o, 'vob'); vi = sig(o, 'vin');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
zz = va.t > 1e-3; na = sum(diff(va.y(zz) > 0) ~= 0); zb = vb.t > 1e-3; nb = sum(diff(vb.y(zb) > 0) ~= 0);
vbt = vb.t(zb); ib0 = find(diff(vb.y(zb) > 0) ~= 0, 1); ib = find(vb.t == vbt(ib0)); thr = interp1(vi.t, vi.y, vb.t(ib));
fprintf('transitions: plain comparator %d, with hysteresis %d; Schmitt switches at Vin = %.2f V (expected %.2f)\n', na, nb, thr, 13.4*1000/10000*10/1);
[f, ax] = newFig(2, [1.0 1.0]); ms = 1e3;
plot(ax(1), vi.t*ms, vi.y, 'Color', C('gray')); yline(ax(1), 0, ':', 'Color', C('gray')); xlim(ax(1), [8 16]); ylim(ax(1), [-2 4]); ylabel(ax(1), 'V_{in} (V)');
ttl(f, 'Q4.16  Noisy ramp into a comparator: without and with hysteresis (\pm1.34 V)');
text(ax(1), 8.1, 3.3, 'ramp 0.3 V/ms + 0.4 V pk, 3 kHz "noise"', 'FontSize', 8, 'Color', C('dark'));
plot(ax(2), va.t*ms, va.y, 'Color', C('red')); plot(ax(2), vb.t*ms, vb.y, 'Color', C('blue'));
xlim(ax(2), [8 16]); ylim(ax(2), [-24 24]); ylabel(ax(2), 'comparator output (V)'); xlabel(ax(2), 'time (ms)');
legend(ax(2), {'no hysteresis', 'Schmitt trigger: R_1 = 1 k\Omega, R_2 = 10 k\Omega'}, 'Location', 'northwest', 'Box', 'off');
na4 = sum(diff(va.y(va.t > 8e-3 & va.t < 12e-3) > 0) ~= 0);
text(ax(2), 8.1, -19, sprintf('plain comparator: %d output transitions around the 0 V threshold', na), 'FontSize', 8, 'Color', C('red'));
mark(ax(2), 1e3*vb.t(ib), 0, sprintf('Schmitt: %d transition, at V_{in} = %.2f V', nb, thr), -0.04, -0.25, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_16');
end

% =========================================================================
%  Q4.17  Simple active half-wave rectifier: slew limiting causes a notch; the clamped version does not
% =========================================================================
function q17(cfg)
m = newModel('q4_17_rectifier_slew'); dcInit(m);
t = linspace(0, 1e-3, 5001)'; vin = sin(2*pi*5000*t);
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t vin], 'V'); vG(m, 'vin', 'Vi:L1');
% a: simple follower rectifier, diode inside the loop
opa(m, 'Ua', 2e5, 4e6, 5e5, 13.4, -13.4, 10); add(m, 'Da', lib('D'), 'Vf', '0.6', 'Ron', '0.05', 'Goff', '1e-9'); add(m, 'RLa', lib('R'), 'R', '10000');
w(m, 'Vi:L1', 'Ua:L1'); w(m, 'Ua:R1', 'Da:L1'); w(m, 'Da:R1', 'RLa:L1'); gw(m, 'RLa:R1'); w(m, 'Da:R1', 'Ua:L2'); vG(m, 'voa', 'Da:R1'); vG(m, 'vga', 'Ua:R1');
% b: inverting rectifier with a clamp diode D2 that keeps the op-amp out of saturation
opa(m, 'Ub', 2e5, 4e6, 5e5, 13.4, -13.4, 1); add(m, 'D1', lib('D'), 'Vf', '0.6', 'Ron', '0.05', 'Goff', '1e-9'); add(m, 'D2', lib('D'), 'Vf', '0.6', 'Ron', '0.05', 'Goff', '1e-9');
add(m, 'R1', lib('R'), 'R', '10000'); add(m, 'R2', lib('R'), 'R', '10000'); add(m, 'RLb', lib('R'), 'R', '10000');
w(m, 'Vi:L1', 'R1:L1'); w(m, 'R1:R1', 'Ub:L2'); gw(m, 'Ub:L1');
w(m, 'Ub:R1', 'D1:L1'); w(m, 'D1:R1', 'R2:L1'); w(m, 'R2:R1', 'Ub:L2');
w(m, 'Ub:L2', 'D2:L1'); w(m, 'D2:R1', 'Ub:R1');
w(m, 'D1:R1', 'RLb:L1'); gw(m, 'RLb:R1'); vG(m, 'vob', 'D1:R1'); vG(m, 'vgb', 'Ub:R1');
simCfg(m, 1e-3, 'MaxStep', '2e-7');
o = sim(m); va = sig(o, 'voa'); vb = sig(o, 'vob'); vga = sig(o, 'vga'); vgb = sig(o, 'vgb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ia = interp1(t, vin, va.t); ea = max(ia, 0); eb = max(-interp1(t, vin, vb.t), 0);
za = va.t > 0.4e-3; zb = vb.t > 0.4e-3;
ra = sqrt(mean((va.y(za) - ea(za)).^2)); rb = sqrt(mean((vb.y(zb) - eb(zb)).^2));
[~, k] = max(ea(za) > 0.05 & va.y(za) < 0.02); % not used, delay below
tr = va.t(find(va.t > 0.4e-3 & ia > 0 & diff([0; ia]) > 0 & va.y > 0.5*ia, 1)); t0 = 0.4e-3 + (0.4e-3 - mod(0.4e-3, 2e-4)) * 0 ; %#ok<NASGU>
fprintf('simple rectifier: rms error %.3f V; op-amp output swings to %.1f V; improved: rms error %.3f V, op-amp output stays within %.2f..%.2f V\n', ra, min(vga.y), rb, min(vgb.y), max(vgb.y));
[f, ax] = newFig(2, [1.0 1.0]); us = 1e6;
plot(ax(1), t*us, vin, ':', 'Color', C('gray'), 'LineWidth', 1.1); plot(ax(1), va.t*us, va.y, 'Color', C('red')); plot(ax(1), t*us, ea(1:numel(t)) * 0 + max(vin, 0), '--', 'Color', C('dark'));
xlim(ax(1), [400 800]); ylim(ax(1), [-1.2 1.4]); ylabel(ax(1), 'V (V)');
ttl(f, 'Q4.17  Half-wave rectifier, 1 V pk at 5 kHz, op-amp slew rate 0.5 V/\mus: diode inside the loop');
legend(ax(1), {'input', 'simple rectifier output', 'ideal'}, 'Location', 'southwest', 'Box', 'off', 'Orientation', 'horizontal');
plot(ax(2), vb.t*us, vb.y, 'Color', C('blue')); plot(ax(2), t*us, max(-vin, 0), '--', 'Color', C('dark')); plot(ax(2), vgb.t*us, vgb.y, 'Color', C('green'));
xlim(ax(2), [400 800]); ylim(ax(2), [-1.2 1.9]); ylabel(ax(2), 'V (V)'); xlabel(ax(2), 'time (µs)');
legend(ax(2), {'clamped inverting rectifier output', 'ideal', 'op-amp output (stays within one diode drop)'}, 'Location', 'southwest', 'Box', 'off', 'Orientation', 'horizontal');
text(ax(1), 410, 1.2, sprintf('op-amp output swings to %.1f V while the diode is off: rms error %.3f V', min(vga.y), ra), 'FontSize', 8, 'Color', C('red'));
text(ax(2), 410, 1.75, sprintf('rms error %.3f V (clamp keeps the op-amp output within %.2f..%.2f V)', rb, min(vgb.y), max(vgb.y)), 'FontSize', 8, 'Color', C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_17');
end

% =========================================================================
%  Q4.18  Precision rectifier versus a plain diode for small signals
% =========================================================================
function q18(cfg)
m = newModel('q4_18_precision_rectifier'); dcInit(m);
t = linspace(0, 4e-3, 4001)'; amp = [0.1 1];
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t 1*sin(2*pi*1000*t)], 'V'); vG(m, 'vin', 'Vi:L1');
add(m, 'Dp', lib('D'), 'Vf', '0.6', 'Ron', '0.05', 'Goff', '1e-9'); add(m, 'RLp', lib('R'), 'R', '10000');
w(m, 'Vi:L1', 'Dp:L1'); w(m, 'Dp:R1', 'RLp:L1'); gw(m, 'RLp:R1'); vG(m, 'vp', 'Dp:R1');
opa(m, 'U', 2e5, 4e6, 5e5, 13.4, -13.4, 10); add(m, 'Da', lib('D'), 'Vf', '0.6', 'Ron', '0.05', 'Goff', '1e-9'); add(m, 'RLa', lib('R'), 'R', '10000');
w(m, 'Vi:L1', 'U:L1'); w(m, 'U:R1', 'Da:L1'); w(m, 'Da:R1', 'RLa:L1'); gw(m, 'RLa:R1'); w(m, 'Da:R1', 'U:L2'); vG(m, 'va', 'Da:R1');
simCfg(m, 4e-3, 'MaxStep', '2e-6');
nm = {'0.1 V', '1 V'}; res = cell(1, 2);
hws = get_param(m, 'ModelWorkspace');
for k = 1:2
    assignin(hws, 'u_vi', [t amp(k)*sin(2*pi*1000*t)]);
    o = sim(m); res{k}.vp = sig(o, 'vp'); res{k}.va = sig(o, 'va'); res{k}.vi = sig(o, 'vin');
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2, pk(k, :) = [max(res{k}.vp.y) max(res{k}.va.y)]; end
fprintf('peak output for 0.1 V pk in: diode %.3f V, active %.3f V; for 1 V pk in: diode %.3f V, active %.3f V\n', pk(1, 1), pk(1, 2), pk(2, 1), pk(2, 2));
[f, ax] = newFig(2, [1.0 1.0]); ms = 1e3;
for k = 1:2
    plot(ax(k), res{k}.vi.t*ms, res{k}.vi.y, ':', 'Color', C('gray'), 'LineWidth', 1.1); plot(ax(k), res{k}.vp.t*ms, res{k}.vp.y, 'Color', C('red')); plot(ax(k), res{k}.va.t*ms, res{k}.va.y, 'Color', C('blue'));
    xlim(ax(k), [0 4]); ylabel(ax(k), sprintf('V (V), %s pk in', nm{k})); ylim(ax(k), amp(k)*[-1.25 1.45]);
end
xlabel(ax(2), 'time (ms)');
ttl(f, 'Q4.18  Half-wave rectifier at 1 kHz: plain diode vs op-amp with the diode in the feedback loop');
legend(ax(1), {'input', 'plain diode', 'active rectifier'}, 'Location', 'southwest', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 0.25, pk(1, 2), sprintf('active: %.3f V pk (0.1 V in)', pk(1, 2)), 0.1, 0.0, C('blue'));
mark(ax(1), 2.25, pk(1, 1), sprintf('plain diode: %.3f V pk', pk(1, 1)), 0.1, 0.12, C('red'));
mark(ax(2), 0.25, pk(2, 2), sprintf('active: %.3f V', pk(2, 2)), 0.1, 0.05, C('blue'));
mark(ax(2), 2.25, pk(2, 1), sprintf('diode: %.3f V (drop %.2f V)', pk(2, 1), 1 - pk(2, 1)), 0.1, 0.18, C('red'));
footer(f, m); exportFig(f, cfg, 'q4_18');
end

% =========================================================================
%  Q4.19  Triangle / square-wave oscillator: comparator + integrator
% =========================================================================
function q19(cfg)
m = newModel('q4_19_triangle_osc');
opa(m, 'U1', 2e5, 1e7, 1e9, 13.4, -13.4, 10); opa(m, 'U2', 2e5, 1e7, 1e9, 13.4, -13.4, 10);
add(m, 'R1', lib('R'), 'R', '10000'); add(m, 'C1', lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '-1');
add(m, 'R3', lib('R'), 'R', '10000'); add(m, 'R4', lib('R'), 'R', '27000');
gw(m, 'U1:L2'); gw(m, 'U2:L1');
w(m, 'U1:R1', 'R1:L1'); w(m, 'R1:R1', 'U2:L2'); w(m, 'U2:L2', 'C1:L1'); w(m, 'C1:R1', 'U2:R1');
w(m, 'U2:R1', 'R3:L1'); w(m, 'R3:R1', 'U1:L1'); w(m, 'U1:L1', 'R4:L1'); w(m, 'R4:R1', 'U1:R1');
vG(m, 'sq', 'U1:R1'); vG(m, 'tri', 'U2:R1');
simCfg(m, 1.5e-3, 'MaxStep', '5e-8');
o = sim(m); sq = sig(o, 'sq'); tri = sig(o, 'tri');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = tri.t > 0.3e-3; tt = tri.t(z); yy = tri.y(z); zc = tt(find(diff(yy > 0) > 0)); fr = 1/mean(diff(zc));
pp = [max(yy) min(yy)]; fprintf('triangle: %.2f..%.2f V pp %.2f, frequency %.0f Hz (theory %.0f Hz, +-%.2f V)\n', pp(2), pp(1), pp(1) - pp(2), fr, 27/(4*10*1e4*10e-9*1e3)*1e3*0+ (27000/(4*10000*10000*10e-9)), 13.4*10/27);
[f, ax] = newFig(2, [1 1]); ms = 1e3;
plot(ax(1), sq.t*ms, sq.y, 'Color', C('red')); xlim(ax(1), [0.3 1.0]); ylim(ax(1), [-16 16]); ylabel(ax(1), 'square wave (V)');
ttl(f, 'Q4.19  Triangle/square-wave generator: Schmitt trigger + integrator (R = 10 k\Omega, C = 10 nF)');
plot(ax(2), tri.t*ms, tri.y, 'Color', C('blue')); xlim(ax(2), [0.3 1.0]); ylim(ax(2), [-7 7]); ylabel(ax(2), 'triangle wave (V)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 1e3*tt(find(yy == max(yy), 1)), pp(1), sprintf('+%.2f V = V_{sat}R_3/R_4', pp(1)), 0.03, -0.15, C('blue'));
mark(ax(2), 1e3*zc(2), 0, sprintf('f = %.0f Hz = R_4/(4R_3RC)', fr), 0.02, 0.35, C('blue'));
text(ax(1), 0.32, -15, sprintf('square wave +-%.1f V (op-amp output limit)', max(sq.y)), 'FontSize', 8, 'Color', C('red'));
footer(f, m); exportFig(f, cfg, 'q4_19');
end

% =========================================================================
%  Q4.20  Sallen-Key unity-gain low-pass: Q sets the peaking
% =========================================================================
function q20(cfg)
m = newModel('q4_20_sallen_key');
add(m, 'VS', lib('CV')); gw(m, 'VS:R2'); drive(m, 'vs', 'VS:R1', [0 0; 1 0], 'V'); vG(m, 'vi', 'VS:L1');
nm = {'a', 'b'}; c1 = {'20e-9', '160e-9'}; rr = {'10e3', '10e3'}; ce = {'10e-9', '10e-9'};
for k = 1:2
    s = nm{k}; opa(m, ['U' s], 2e5, 2e7, 1e9, 13.4, -13.4, 10);
    add(m, ['Ra' s], lib('R'), 'R', rr{k}); add(m, ['Rb' s], lib('R'), 'R', rr{k}); add(m, ['Cf' s], lib('C'), 'c', c1{k}, 'c_unit', 'F'); add(m, ['Cg' s], lib('C'), 'c', ce{k}, 'c_unit', 'F');
    w(m, 'VS:L1', ['Ra' s ':L1']); w(m, ['Ra' s ':R1'], ['Rb' s ':L1']); w(m, ['Rb' s ':R1'], ['U' s ':L1']); w(m, ['U' s ':L1'], ['Cg' s ':L1']); gw(m, ['Cg' s ':R1']);
    w(m, ['Ra' s ':R1'], ['Cf' s ':L1']); w(m, ['Cf' s ':R1'], ['U' s ':R1']); w(m, ['U' s ':L2'], ['U' s ':R1']); vG(m, ['vo' s], ['U' s ':R1']);
end
dcInit(m); simCfg(m, 5e-3, 'MaxStep', '1e-5');
fq = logspace(2, 4.2, 17);
[G, ~] = acsw(m, fq, {'voa', 'vob'}, 12, 0.1);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Q = [0.5*sqrt(20/10) 0.5*sqrt(160/10)]; f0 = [1/(2*pi*1e4*sqrt(20e-9*10e-9)) 1/(2*pi*1e4*sqrt(160e-9*10e-9))];
fx = logspace(2, 4.2, 400); gdb = 20*log10(G);
for k = 1:2, [pkv(k), ip] = max(gdb(k, :)); pkf(k) = fq(ip); g3(k) = 10^interp1(gdb(k, end:-1:1) - gdb(k, 1), log10(fq(end:-1:1)), -3); end
fprintf('Sallen-Key: Q %.3f f0 %.0f Hz: peak %.2f dB at %.0f Hz, -3 dB at %.0f Hz;  Q %.1f f0 %.0f Hz: peak %.2f dB at %.0f Hz; gain at 10 kHz: %.1f / %.1f dB\n', Q(1), f0(1), pkv(1), pkf(1), g3(1), Q(2), f0(2), pkv(2), pkf(2), interp1(log10(fq), gdb(1, :), 4), interp1(log10(fq), gdb(2, :), 4));
[f, ax] = newFig(1, 2.1);
semilogx(ax(1), fq, gdb(1, :), 'o-', 'Color', C('blue'), 'MarkerSize', 4); semilogx(ax(1), fq, gdb(2, :), 'o-', 'Color', C('red'), 'MarkerSize', 4);
set(ax(1), 'XScale', 'log'); xlim(ax(1), [100 16000]); ylim(ax(1), [-50 10]); xlabel(ax(1), 'frequency (Hz)'); ylabel(ax(1), 'gain (dB)');
ttl(f, 'Q4.20  Unity-gain Sallen-Key low-pass (R = 10 k\Omega, C_2 = 10 nF): C_1 = 20 nF vs 160 nF');
legend(ax(1), {sprintf('C_1 = 20 nF: Q = %.2f (Butterworth)', Q(1)), sprintf('C_1 = 160 nF: Q = %.1f', Q(2))}, 'Location', 'southwest', 'Box', 'off');
yline(ax(1), -3, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
mark(ax(1), g3(1), -3, sprintf('-3 dB at %.0f Hz (theory f_0 = %.0f Hz)', g3(1), f0(1)), 0.12, -0.15, C('blue'));
mark(ax(1), pkf(2), pkv(2), sprintf('peak %.1f dB at %.0f Hz (Q = %.1f: 20 log Q = %.1f dB)', pkv(2), pkf(2), Q(2), 20*log10(Q(2))), 0.1, 0.1, C('red'));
footer(f, m); exportFig(f, cfg, 'q4_20');
end

% =========================================================================
%  Q4.21  Input offset voltage: output offset = Vos x noise gain
% =========================================================================
function q21(cfg)
G = [1 10 100 1000]; m = newModel('q4_21_offset_voltage'); dcInit(m);
for k = 1:4
    s = sprintf('%d', k);
    add(m, ['Vos' s], lib('V'), 'v0', '0.001'); gw(m, ['Vos' s ':R1']);
    opa(m, ['U' s], 2e5, 1e7, 1e9, 13.4, -13.4, 10); add(m, ['R1' s], lib('R'), 'R', '1000'); add(m, ['R2' s], lib('R'), 'R', sprintf('%g', max((G(k) - 1)*1000, 1e-3)));
    w(m, ['Vos' s ':L1'], ['U' s ':L1']); w(m, ['U' s ':L2'], ['R1' s ':L1']); gw(m, ['R1' s ':R1']);
    w(m, ['U' s ':L2'], ['R2' s ':L1']); w(m, ['R2' s ':R1'], ['U' s ':R1']); vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 1e-3, 'MaxStep', '1e-4');
o = sim(m); vo = zeros(1, 4); for k = 1:4, v = sig(o, ['vo' num2str(k)]); vo(k) = v.y(end); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('Vos 1 mV: output offset %.4f %.4f %.4f %.4f V for gains %d %d %d %d (expected G x 1 mV)\n', vo, G);
[f, ax] = newFig(1, 2.1);
loglog(ax(1), G, 1e3*vo, 'o-', 'Color', C('blue'), 'MarkerFaceColor', C('blue')); set(ax(1), 'XScale', 'log', 'YScale', 'log');
xlim(ax(1), [0.6 1600]); ylim(ax(1), [0.5 3000]); xlabel(ax(1), 'closed-loop (noise) gain'); ylabel(ax(1), 'output offset (mV)');
ttl(f, 'Q4.21  Output offset of a non-inverting amplifier with V_{os} = 1 mV: V_{out} = G \times V_{os}');
for k = 1:3, text(ax(1), G(k)*1.15, 1e3*vo(k)*0.62, sprintf('%.1f mV (G = %d)', 1e3*vo(k), G(k)), 'FontSize', 8, 'Color', C('blue')); end
text(ax(1), G(4)*0.85, 1e3*vo(4)*0.6, sprintf('%.0f mV (G = %d)', 1e3*vo(4), G(4)), 'FontSize', 8, 'Color', C('blue'), 'HorizontalAlignment', 'right');
text(ax(1), 0.8, 700, 'gain 1000 puts 1 mV of offset at 1.0 V: 7 % of a 13.4 V swing', 'FontSize', 8, 'Color', C('dark'));
footer(f, m); exportFig(f, cfg, 'q4_21');
end

% =========================================================================
%  Q4.22  Input bias current: error = Ib x Rf, cancelled by a matching resistor on the + input
% =========================================================================
function q22(cfg)
R = [10e3 100e3 1e6 10e6]; m = newModel('q4_22_bias_current'); dcInit(m);
for k = 1:4
    for c = 1:2
        s = sprintf('%d%d', k, c);
        opa(m, ['U' s], 2e5, 1e7, 1e9, 13.4, -13.4, 10);
        add(m, ['R1' s], lib('R'), 'R', sprintf('%g', R(k))); add(m, ['R2' s], lib('R'), 'R', sprintf('%g', R(k)));
        add(m, ['Ib' s], lib('CI')); gw(m, ['Ib' s ':L1']); w(m, ['Ib' s ':R2'], ['U' s ':L2']); drive(m, ['ib' s], ['Ib' s ':R1'], [0 1e-7; 1 1e-7], 'A');
        gw(m, ['R1' s ':L1']); w(m, ['R1' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['R2' s ':L1']); w(m, ['R2' s ':R1'], ['U' s ':R1']);
        if c == 1
            gw(m, ['U' s ':L1']);
        else
            add(m, ['Rc' s], lib('R'), 'R', sprintf('%g', R(k)/2)); add(m, ['Ip' s], lib('CI')); gw(m, ['Ip' s ':L1']); w(m, ['Ip' s ':R2'], ['U' s ':L1']); drive(m, ['ip' s], ['Ip' s ':R1'], [0 1e-7; 1 1e-7], 'A');
            w(m, ['U' s ':L1'], ['Rc' s ':L1']); gw(m, ['Rc' s ':R1']);
        end
        vG(m, ['vo' s], ['U' s ':R1']);
    end
end
simCfg(m, 1e-3, 'MaxStep', '1e-4');
o = sim(m); e = zeros(4, 2); for k = 1:4, for c = 1:2, v = sig(o, sprintf('vo%d%d', k, c)); e(k, c) = v.y(end); end, end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('Ib 100 nA: output error without compensation %.4f %.4f %.4f %.4f V; with R/2 on the + input %.2e %.2e %.2e %.2e V (R = 10k 100k 1M 10M)\n', e(:, 1), e(:, 2));
[f, ax] = newFig(1, 2.1);
loglog(ax(1), R, 1e3*abs(e(:, 1)), 'o-', 'Color', C('red'), 'MarkerFaceColor', C('red'));
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [6e3 2e7]); ylim(ax(1), [0.08 3000]); xlabel(ax(1), 'R_1 = R_2 (\Omega)'); ylabel(ax(1), '|output error| (mV)');
ttl(f, 'Q4.22  Unity inverting amplifier, I_B = 100 nA into each input: output error vs resistor value');
legend(ax(1), {'+ input grounded: error = I_B R_2'}, 'Location', 'northwest', 'Box', 'off');
for k = 1:3, text(ax(1), R(k)*1.1, 1e3*abs(e(k, 1))*0.6, sprintf('%.3g mV', 1e3*abs(e(k, 1))), 'FontSize', 8, 'Color', C('red')); end
text(ax(1), R(4)*0.9, 1e3*abs(e(4, 1))*0.6, sprintf('%.4g mV', 1e3*abs(e(4, 1))), 'FontSize', 8, 'Color', C('red'), 'HorizontalAlignment', 'right');
text(ax(1), 7e3, 0.17, {sprintf('with R/2 on the + input the error is %.0e mV (zero): equal bias currents cancel;', 1e3*max(abs(e(:, 2)))), 'real parts keep the offset current I_{os}, typically 10-30 % of I_B'}, 'FontSize', 8, 'Color', C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_22');
end

% =========================================================================
%  Q4.23  Slew rate: a follower with 1 V/us cannot follow 100 kHz at large amplitude
% =========================================================================
function q23(cfg)
m = newModel('q4_23_slew'); dcInit(m); amp = [1 8]; t = linspace(0, 30e-6, 3001)'; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Vi' s], lib('CV')); gw(m, ['Vi' s ':R2']); drive(m, ['vi' s], ['Vi' s ':R1'], [t amp(k)*sin(2*pi*1e5*t)], 'V'); vG(m, ['vin' s], ['Vi' s ':L1']);
    opa(m, ['U' s], 2e5, 1e7, 1e6, 13.4, -13.4, 10); w(m, ['Vi' s ':L1'], ['U' s ':L1']); w(m, ['U' s ':R1'], ['U' s ':L2']); vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 30e-6, 'MaxStep', '2e-8');
o = sim(m); va = sig(o, 'voa'); vb = sig(o, 'vob'); ia = sig(o, 'vina'); ib = sig(o, 'vinb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
sl = @(v) max(abs(diff(v.y)./diff(v.t)))/1e6;
fprintf('1 V pk: max slope %.3f V/us (needed %.3f), max error %.3f V; 8 V pk: max slope %.3f V/us (needed %.2f), output peak %.2f V, full-power bandwidth for 8 V = %.1f kHz\n', sl(va), 2*pi*1e5*1/1e6, max(abs(va.y - ia.y)), sl(vb), 2*pi*1e5*8/1e6, max(vb.y), 1e6/(2*pi*8)/1e3);
[f, ax] = newFig(2, [1 1.2]); us = 1e6;
plot(ax(1), ia.t*us, ia.y, ':', 'Color', C('gray'), 'LineWidth', 1.1); plot(ax(1), va.t*us, va.y, 'Color', C('blue')); xlim(ax(1), [0 30]); ylim(ax(1), [-1.5 1.5]); ylabel(ax(1), 'V (V)');
ttl(f, 'Q4.23  Unity-gain follower, slew rate 1 V/\mus, 100 kHz sine: 1 V pk vs 8 V pk');
legend(ax(1), {'input', 'output, 1 V pk'}, 'Location', 'northeast', 'Box', 'off');
text(ax(1), 1, -1.2, sprintf('needs %.2f V/\\mus: below the limit, output follows (error %.3f V)', 2*pi*1e5/1e6, max(abs(va.y - ia.y))), 'FontSize', 8, 'Color', C('blue'));
plot(ax(2), ib.t*us, ib.y, ':', 'Color', C('gray'), 'LineWidth', 1.1); plot(ax(2), vb.t*us, vb.y, 'Color', C('red')); xlim(ax(2), [0 30]); ylim(ax(2), [-10 10]); ylabel(ax(2), 'V (V)'); xlabel(ax(2), 'time (µs)');
legend(ax(2), {'input', 'output, 8 V pk'}, 'Location', 'northeast', 'Box', 'off');
k = find(vb.t > 8e-6 & vb.t < 9e-6, 1);
mark(ax(2), 7.5, interp1(vb.t*us, vb.y, 7.5), sprintf('slope limited to %.2f V/\\mus: a triangle of %.1f V pk', sl(vb), max(vb.y)), 0.06, -0.25, C('red'));
text(ax(2), 1, -9, sprintf('full-power bandwidth for 8 V pk: SR/(2\\pi V_p) = %.1f kHz', 1e6/(2*pi*8)/1e3), 'FontSize', 8, 'Color', C('dark'));
footer(f, m); exportFig(f, cfg, 'q4_23');
end

% =========================================================================
%  Q4.24  Gain-bandwidth trade-off: bandwidth = GBW / gain
% =========================================================================
function q24(cfg)
G = [1 10 100 1000]; m = newModel('q4_24_gbw');
add(m, 'VS', lib('CV')); gw(m, 'VS:R2'); drive(m, 'vs', 'VS:R1', [0 0; 1 0], 'V'); vG(m, 'vi', 'VS:L1'); tags = cell(1, 4);
for k = 1:4
    s = sprintf('%d', k); tags{k} = ['vo' s];
    opa(m, ['U' s], 2e5, 1e6, 1e9, 13.4, -13.4, 10); add(m, ['R1' s], lib('R'), 'R', '1000'); add(m, ['R2' s], lib('R'), 'R', sprintf('%g', max((G(k) - 1)*1000, 1e-3)));
    w(m, 'VS:L1', ['U' s ':L1']); w(m, ['U' s ':R1'], ['R2' s ':R1']); w(m, ['R2' s ':L1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['R1' s ':L1']); gw(m, ['R1' s ':R1']); vG(m, tags{k}, ['U' s ':R1']);
end
dcInit(m); simCfg(m, 1e-3, 'MaxStep', '1e-6');
fq = logspace(2, 6.5, 19);
[Gm, ~] = acsw(m, fq, tags, 14, 0.001);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
gdb = 20*log10(Gm); f3 = zeros(1, 4);
for k = 1:4, d = gdb(k, :) - gdb(k, 1); i = find(d < -3, 1); f3(k) = 10^interp1(d([i-1 i]), log10(fq([i-1 i])), -3); end
fprintf('closed-loop gain %.1f %.1f %.1f %.1f dB; -3 dB at %.0f %.0f %.1f %.1f kHz (GBW/G = %.0f %.0f %.0f %.0f kHz)\n', gdb(:, 1), f3/1e3, 1e3./G);
[f, ax] = newFig(1, 2.1); cols = {C('blue'), C('green'), C('orange'), C('red')};
for k = 1:4, semilogx(ax(1), fq, gdb(k, :), 'o-', 'Color', cols{k}, 'MarkerSize', 3); end
set(ax(1), 'XScale', 'log'); xlim(ax(1), [100 3e6]); ylim(ax(1), [-10 65]); xlabel(ax(1), 'frequency (Hz)'); ylabel(ax(1), 'closed-loop gain (dB)');
ttl(f, 'Q4.24  Non-inverting amplifier, op-amp GBW = 1 MHz: gains of 1, 10, 100 and 1000');
legend(ax(1), {'G = 1', 'G = 10', 'G = 100', 'G = 1000'}, 'Location', 'southwest', 'Box', 'off');
for k = 1:4, mark(ax(1), f3(k), gdb(k, 1) - 3, sprintf('%.0f kHz', f3(k)/1e3), 0.0, 0.1*(2 - mod(k, 2)), cols{k}); end
footer(f, m); exportFig(f, cfg, 'q4_24');
end

% =========================================================================
%  Q4.25  DC error budget of a gain-of-1001 sensor amplifier: Vos and Ib
% =========================================================================
function q25(cfg)
vos = [0.5e-3 0 0.5e-3]; ib = [0 50e-9 50e-9]; m = newModel('q4_25_error_budget'); dcInit(m); nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    opa(m, ['U' s], 2e5, 1e7, 1e9, 13.4, -13.4, 10); add(m, ['Vos' s], lib('V'), 'v0', sprintf('%.6g', vos(k))); gw(m, ['Vos' s ':R1']); add(m, ['Rs' s], lib('R'), 'R', '1000');
    w(m, ['Vos' s ':L1'], ['Rs' s ':L1']); w(m, ['Rs' s ':R1'], ['U' s ':L1']);
    add(m, ['Ip' s], lib('CI')); gw(m, ['Ip' s ':L1']); w(m, ['Ip' s ':R2'], ['U' s ':L1']); drive(m, ['ip' s], ['Ip' s ':R1'], [0 ib(k); 1 ib(k)], 'A');
    add(m, ['In' s], lib('CI')); gw(m, ['In' s ':L1']); w(m, ['In' s ':R2'], ['U' s ':L2']); drive(m, ['in' s], ['In' s ':R1'], [0 ib(k); 1 ib(k)], 'A');
    add(m, ['R1' s], lib('R'), 'R', '100'); add(m, ['R2' s], lib('R'), 'R', '100000');
    w(m, ['U' s ':R1'], ['R2' s ':R1']); w(m, ['R2' s ':L1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['R1' s ':L1']); gw(m, ['R1' s ':R1']); vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 1e-3, 'MaxStep', '1e-4');
o = sim(m); v = zeros(1, 3); for k = 1:3, x = sig(o, ['vo' nm{k}]); v(k) = x.y(end); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Gn = 1 + 100e3/100;
fprintf('output offset: Vos only %.4f V; Ib only %.4f V; both %.4f V (theory %.4f, %.4f, %.4f); referred to input %.3f mV\n', v, Gn*0.5e-3, Gn*(-50e-9*1e3) + 50e-9*1e5, Gn*0.5e-3 + Gn*(-50e-9*1e3) + 50e-9*1e5, 1e3*v(3)/Gn);
[f, ax] = newFig(1, 2.0);
bar(ax(1), 1:3, 1e3*v, 0.5, 'FaceColor', C('blue'), 'EdgeColor', 'none'); set(ax(1), 'XTick', 1:3, 'XTickLabel', {'V_{os} = 0.5 mV only', 'I_B = 50 nA only', 'both'});
ylabel(ax(1), 'output offset (mV)'); ylim(ax(1), [-120 700]); xlim(ax(1), [0.4 3.6]);
ttl(f, 'Q4.25  Gain-of-1001 amplifier (R_s = 1 k\Omega, R_1 = 100 \Omega, R_2 = 100 k\Omega): output DC error sources');
for k = 1:3, text(ax(1), k, 1e3*v(k) + sign(v(k))*40, sprintf('%.1f mV', 1e3*v(k)), 'HorizontalAlignment', 'center', 'FontSize', 9, 'Color', C('blue')); end
text(ax(1), 0.5, 650, sprintf('referred to the input: %.2f mV of a signal that is a few mV: %.0f %% of 1 V full scale', 1e3*v(3)/Gn, 100*v(3)/1), 'FontSize', 8, 'Color', C('dark'));
yline(ax(1), 0, '-', 'Color', C('gray'), 'HandleVisibility', 'off');
footer(f, m); exportFig(f, cfg, 'q4_25');
end

% =========================================================================
%  Q4.26  Peak detector with leakage droop and reset
% =========================================================================
function q26(cfg)
m = newModel('q4_26_peak_detector'); dcInit(m);
t = linspace(0, 10e-3, 10001)'; A = 1*(t < 2e-3) + 2*(t >= 2e-3 & t < 5e-3) + 0.5*(t >= 5e-3);
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t A.*sin(2*pi*2000*t)], 'V'); vG(m, 'vin', 'Vi:L1');
opa(m, 'U', 2e5, 4e6, 5e5, 13.4, -13.4, 10); add(m, 'D', lib('D'), 'Vf', '0.6', 'Ron', '0.05', 'Goff', '1e-9');
add(m, 'C', lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0'); add(m, 'Il', lib('CI')); gw(m, 'Il:L1'); drive(m, 'il', 'Il:R1', [0 1e-6; 1 1e-6], 'A');
add(m, 'SW', lib('SW'), 'R_closed', '10', 'G_open', '1e-12'); drive(m, 'rst', 'SW:R1', [0 0; 8e-3 0; 8.0001e-3 1; 8.4e-3 1; 8.4001e-3 0; 10e-3 0], '1');
w(m, 'Vi:L1', 'U:L1'); w(m, 'U:R1', 'D:L1'); w(m, 'D:R1', 'C:L1'); gw(m, 'C:R1'); w(m, 'C:L1', 'U:L2'); w(m, 'Il:R2', 'C:L1'); w(m, 'SW:L1', 'C:L1'); gw(m, 'SW:R2'); vG(m, 'vo', 'C:L1');
simCfg(m, 10e-3, 'MaxStep', '2e-6');
o = sim(m); vi = sig(o, 'vin'); vo = sig(o, 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v = interp1(vo.t, vo.y, [1.9e-3 4.9e-3 6.0e-3 7.5e-3 7.99e-3 8.5e-3 10e-3]);
slope = -(v(4) - v(3))/1.5;
fprintf('held %.3f V after 1 V burst; %.3f V after 2 V burst (4.9 ms); droop %.3f V/ms between 6 and 7.5 ms (expected I/C = 1uA/10nF = 0.1 V/ms); %.3f V before reset, %.3f V after reset\n', v(1), v(2), slope, v(5), v(6));
[f, ax] = newFig(1, 2.2); ms = 1e3;
plot(ax(1), vi.t*ms, vi.y, 'Color', C('gray'), 'LineWidth', 0.6); plot(ax(1), vo.t*ms, vo.y, 'Color', C('blue'));
xlim(ax(1), [0 10]); ylim(ax(1), [-2.6 3.0]); ylabel(ax(1), 'V (V)'); xlabel(ax(1), 'time (ms)');
ttl(f, 'Q4.26  Peak detector, 10 nF hold capacitor, 1 \muA leakage: 1 V, 2 V and 0.5 V bursts, then reset');
legend(ax(1), {'input (2 kHz bursts)', 'detector output'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(1), 1.9, v(1), sprintf('holds %.2f V peak', v(1)), 0.04, 0.12, C('blue'));
mark(ax(1), 4.9, v(2), sprintf('steps to %.2f V', v(2)), 0.0, 0.2, C('blue'));
mark(ax(1), 6.8, interp1(vo.t*ms, vo.y, 6.8), sprintf('droop %.2f V/ms = I/C; 0.5 V bursts ignored', slope), -0.05, -0.18, C('red'));
mark(ax(1), 8.2, 0.1, 'reset switch closed', 0.03, -0.2, C('dark'));
footer(f, m); exportFig(f, cfg, 'q4_26');
end

% =========================================================================
%  Q4.27  Sample-and-hold: acquisition, droop, hold
% =========================================================================
function q27(cfg)
m = newModel('q4_27_sample_hold'); dcInit(m);
t = linspace(0, 12e-3, 12001)';
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t 1*sin(2*pi*100*t)], 'V'); vG(m, 'vin', 'Vi:L1');
add(m, 'SW', lib('SW'), 'R_closed', '1000', 'G_open', '1e-12');
sp = zeros(size(t)); for k = [0 4.0 8.0], sp(t >= k*1e-3 & t < (k + 0.3)*1e-3) = 1; end
drive(m, 'smp', 'SW:R1', [t sp], '1');
add(m, 'C', lib('C'), 'c', '1e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0'); add(m, 'Il', lib('CI')); gw(m, 'Il:L1'); drive(m, 'il', 'Il:R1', [0 5e-8; 1 5e-8], 'A');
opa(m, 'U', 2e5, 4e6, 5e5, 13.4, -13.4, 10);
w(m, 'Vi:L1', 'SW:L1'); w(m, 'SW:R2', 'C:L1'); gw(m, 'C:R1'); w(m, 'Il:R2', 'C:L1'); w(m, 'C:L1', 'U:L1'); w(m, 'U:R1', 'U:L2'); vG(m, 'vo', 'U:R1');
simCfg(m, 12e-3, 'MaxStep', '2e-6');
o = sim(m); vi = sig(o, 'vin'); vo = sig(o, 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ts = [0.3 4.3 8.3]*1e-3; vs = interp1(vo.t, vo.y, ts); vin_s = interp1(vi.t, vi.y, ts);
vend = interp1(vo.t, vo.y, [3.99 7.99]*1e-3); dr = (vs(1:2) - vend)/3.69;
fprintf('sampled %.3f %.3f %.3f V (input there %.3f %.3f %.3f); droop %.3f / %.3f V/ms over the hold (expected I/C = 50nA/1nF = 0.05 V/ms)\n', vs, vin_s, dr);
[f, ax] = newFig(2, [1.4 0.6]); ms = 1e3;
plot(ax(1), vi.t*ms, vi.y, ':', 'Color', C('gray'), 'LineWidth', 1.1); plot(ax(1), vo.t*ms, vo.y, 'Color', C('blue')); xlim(ax(1), [0 12]); ylim(ax(1), [-1.2 1.6]); ylabel(ax(1), 'V (V)');
plot(ax(2), t*ms, sp, 'Color', C('dark')); xlim(ax(2), [0 12]); ylim(ax(2), [-0.2 1.3]); ylabel(ax(2), 'sample'); xlabel(ax(2), 'time (ms)');
ttl(f, 'Q4.27  Sample-and-hold: 100 Hz input, 0.3 ms windows, 1 nF hold capacitor, 50 nA leakage');
legend(ax(1), {'input', 'held output'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 0.3, vs(1), sprintf('samples %.2f V', vs(1)), 0.05, 0.3, C('blue'));
mark(ax(1), 2.2, interp1(vo.t*ms, vo.y, 2.2), sprintf('droop %.3f V/ms = I/C', dr(1)), 0.04, 0.2, C('red'));
mark(ax(1), 8.3, vs(3), sprintf('samples %.2f V', vs(3)), 0.04, -0.3, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_27');
end

% =========================================================================
%  Q4.28  Clamp (DC restorer): passive diode vs op-amp loop
% =========================================================================
function q28(cfg)
m = newModel('q4_28_clamp'); dcInit(m);
t = linspace(0, 6e-3, 6001)';
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t 1*sin(2*pi*1000*t)], 'V'); vG(m, 'vin', 'Vi:L1');
add(m, 'Cp', lib('C'), 'c', '1e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0'); add(m, 'Dp', lib('D'), 'Vf', '0.6', 'Ron', '0.05', 'Goff', '1e-9'); add(m, 'RLp', lib('R'), 'R', '100000');
w(m, 'Vi:L1', 'Cp:L1'); w(m, 'Cp:R1', 'Dp:R1'); gw(m, 'Dp:L1'); w(m, 'Cp:R1', 'RLp:L1'); gw(m, 'RLp:R1'); vG(m, 'vp', 'Cp:R1');
add(m, 'Ca', lib('C'), 'c', '1e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0'); add(m, 'Da', lib('D'), 'Vf', '0.6', 'Ron', '0.05', 'Goff', '1e-9'); add(m, 'RLa', lib('R'), 'R', '100000');
opa(m, 'U', 2e5, 4e6, 5e5, 13.4, -13.4, 10);
w(m, 'Vi:L1', 'Ca:L1'); w(m, 'Ca:R1', 'Da:R1'); w(m, 'Ca:R1', 'U:L2'); w(m, 'U:R1', 'Da:L1'); gw(m, 'U:L1'); w(m, 'Ca:R1', 'RLa:L1'); gw(m, 'RLa:R1'); vG(m, 'va', 'Ca:R1');
simCfg(m, 6e-3, 'MaxStep', '2e-6');
o = sim(m); vi = sig(o, 'vin'); vp = sig(o, 'vp'); va = sig(o, 'va');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
k = vi.t > 4e-3;
fprintf('passive clamp: min %.3f V max %.3f V; op-amp clamp: min %.4f V max %.3f V (input +-1 V sine)\n', min(vp.y(k)), max(vp.y(k)), min(va.y(k)), max(va.y(k)));
[f, ax] = newFig(2, [1.0 1.0]); ms = 1e3;
for j = 1:2
    plot(ax(j), vi.t*ms, vi.y, ':', 'Color', C('gray'), 'LineWidth', 1.1); xlim(ax(j), [0 6]); ylim(ax(j), [-1.5 2.5]); ylabel(ax(j), 'V (V)');
end
plot(ax(1), vp.t*ms, vp.y, 'Color', C('red')); plot(ax(2), va.t*ms, va.y, 'Color', C('blue')); xlabel(ax(2), 'time (ms)');
ttl(f, 'Q4.28  Clamp: a 1 V sine through 1 \muF, clamped by a diode (top) and by an op-amp loop (bottom)');
legend(ax(1), {'input', 'diode clamp'}, 'Location', 'northeast', 'Box', 'off'); legend(ax(2), {'input', 'op-amp clamp'}, 'Location', 'northeast', 'Box', 'off');
yline(ax(1), 0, '-', 'Color', C('gray'), 'HandleVisibility', 'off'); yline(ax(2), 0, '-', 'Color', C('gray'), 'HandleVisibility', 'off');
mark(ax(1), 5.25, min(vp.y(k)), sprintf('negative peaks stop at %.2f V', min(vp.y(k))), 0.05, 0.25, C('red'));
mark(ax(2), 5.25, min(va.y(k)), sprintf('negative peaks stop at %.3f V', min(va.y(k))), 0.05, 0.25, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_28');
end

% =========================================================================
%  Q4.29  Precision absolute-value (full-wave) circuit
% =========================================================================
function q29(cfg)
m = newModel('q4_29_abs_value'); dcInit(m); t = linspace(0, 3e-3, 3001)'; amp = [1 0.1];
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t sin(2*pi*1000*t)], 'V'); vG(m, 'vin', 'Vi:L1');
dp = {'Vf', '0.6', 'Ron', '0.05', 'Goff', '1e-9'};
opa(m, 'U1', 2e5, 4e6, 5e5, 13.4, -13.4, 10); add(m, 'R1', lib('R'), 'R', '10000'); add(m, 'Rf', lib('R'), 'R', '10000'); add(m, 'D1', lib('D'), dp{:}); add(m, 'D2', lib('D'), dp{:});
gw(m, 'U1:L1'); w(m, 'Vi:L1', 'R1:L1'); w(m, 'R1:R1', 'U1:L2'); w(m, 'U1:L2', 'Rf:L1'); w(m, 'U1:R1', 'D1:L1'); w(m, 'D1:R1', 'U1:L2'); w(m, 'U1:R1', 'D2:R1'); w(m, 'D2:L1', 'Rf:R1');
opa(m, 'U2', 2e5, 4e6, 5e5, 13.4, -13.4, 10); add(m, 'Ra', lib('R'), 'R', '10000'); add(m, 'Rb', lib('R'), 'R', '5000'); add(m, 'Rg', lib('R'), 'R', '10000');
gw(m, 'U2:L1'); w(m, 'Vi:L1', 'Ra:L1'); w(m, 'Rf:R1', 'Rb:L1'); w(m, 'Ra:R1', 'U2:L2'); w(m, 'Rb:R1', 'U2:L2'); w(m, 'U2:L2', 'Rg:L1'); w(m, 'Rg:R1', 'U2:R1'); vG(m, 'vo', 'U2:R1'); vG(m, 'vh', 'Rf:R1');
simCfg(m, 3e-3, 'MaxStep', '2e-6');
hws = get_param(m, 'ModelWorkspace'); res = cell(1, 2);
for k = 1:2
    assignin(hws, 'u_vi', [t amp(k)*sin(2*pi*1000*t)]); o = sim(m); res{k}.vi = sig(o, 'vin'); res{k}.vo = sig(o, 'vo'); res{k}.vh = sig(o, 'vh');
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2, q = res{k}.vi.t > 0.5e-3; e(k) = sqrt(mean((res{k}.vo.y(q) - abs(res{k}.vi.y(q))).^2)); pkv(k) = max(res{k}.vo.y); end
fprintf('1 V pk: output peak %.3f V, rms error vs |Vin| %.4f V; 0.1 V pk: peak %.3f V, rms error %.4f V\n', pkv(1), e(1), pkv(2), e(2));
[f, ax] = newFig(2, [1.0 1.0]); ms = 1e3; nm = {'1 V', '0.1 V'};
for k = 1:2
    plot(ax(k), res{k}.vi.t*ms, res{k}.vi.y, ':', 'Color', C('gray'), 'LineWidth', 1.1); plot(ax(k), res{k}.vh.t*ms, res{k}.vh.y, '--', 'Color', C('orange')); plot(ax(k), res{k}.vo.t*ms, res{k}.vo.y, 'Color', C('blue'));
    xlim(ax(k), [0 3]); ylim(ax(k), amp(k)*[-1.3 1.5]); ylabel(ax(k), sprintf('V (V), %s pk in', nm{k}));
end
xlabel(ax(2), 'time (ms)'); legend(ax(1), {'input', 'half-wave stage', '|input|'}, 'Location', 'southwest', 'Box', 'off', 'Orientation', 'horizontal');
ttl(f, 'Q4.29  Precision full-wave rectifier (absolute-value circuit) at 1 kHz: 1 V and 0.1 V peak inputs');
mark(ax(1), 0.25, pkv(1), sprintf('%.3f V peak, error %.1f mV rms', pkv(1), 1e3*e(1)), 0.05, 0.12, C('blue'));
mark(ax(2), 0.25, pkv(2), sprintf('%.3f V peak, error %.2f mV rms', pkv(2), 1e3*e(2)), 0.05, 0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_29');
end

% =========================================================================
%  Q4.30  Slew-limited peak detector: simple loop vs clamped loop
% =========================================================================
function q30(cfg)
m = newModel('q4_30_peak_slew'); dcInit(m); t = linspace(0, 400e-6, 8001)'; nm = {'s', 'f'}; sr = [5e5 2e7];
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t (0.5 + 0.5*(t >= 150e-6)).*sin(2*pi*20e3*t)], 'V'); vG(m, 'vin', 'Vi:L1');
for k = 1:2
    s = nm{k}; opa(m, ['U' s], 2e5, 4e6, sr(k), 13.4, -13.4, 10); add(m, ['D' s], lib('D'), 'Vf', '0.6', 'Ron', '0.05', 'Goff', '1e-9');
    add(m, ['C' s], lib('C'), 'c', '1e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Vi:L1', ['U' s ':L1']); w(m, ['U' s ':R1'], ['D' s ':L1']); w(m, ['D' s ':R1'], ['C' s ':L1']); gw(m, ['C' s ':R1']); w(m, ['C' s ':L1'], ['U' s ':L2']); vG(m, ['vp' s], ['C' s ':L1']); vG(m, ['vu' s], ['U' s ':R1']);
end
simCfg(m, 400e-6, 'MaxStep', '5e-8');
o = sim(m); vi = sig(o, 'vin'); ps = sig(o, 'vps'); pc = sig(o, 'vpf'); us = sig(o, 'vus'); uc = sig(o, 'vuf');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('20 kHz, 0.5 V then 1 V pk (step at 150 us): SR 0.5 V/us detector holds %.3f V (op-amp output min %.2f V); SR 20 V/us detector holds %.3f V (op-amp output min %.2f V)\n', ps.y(end), min(us.y), pc.y(end), min(uc.y));
[f, ax] = newFig(2, [1.0 1.0]); us_ = 1e6;
plot(ax(1), vi.t*us_, vi.y, ':', 'Color', C('gray'), 'LineWidth', 1.1); plot(ax(1), ps.t*us_, ps.y, 'Color', C('red')); plot(ax(1), pc.t*us_, pc.y, 'Color', C('blue')); xlim(ax(1), [0 400]); ylim(ax(1), [-1.3 1.5]); ylabel(ax(1), 'V (V)');
plot(ax(2), us.t*us_, us.y, 'Color', C('red')); plot(ax(2), uc.t*us_, uc.y, 'Color', C('blue')); xlim(ax(2), [0 400]); ylim(ax(2), [-15 5]); ylabel(ax(2), 'op-amp output (V)'); xlabel(ax(2), 'time (µs)');
ttl(f, 'Q4.30  Peak detector at 20 kHz, input amplitude 0.5 V then 1 V: slew rate 0.5 V/\mus vs 20 V/\mus');
legend(ax(1), {'input', 'SR 0.5 V/\mus', 'SR 20 V/\mus'}, 'Location', 'southeast', 'Box', 'off', 'Orientation', 'horizontal'); legend(ax(2), {'SR 0.5 V/\mus', 'SR 20 V/\mus'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 380, ps.y(end), sprintf('slow op-amp: holds only %.2f V', ps.y(end)), -0.4, -0.3, C('red'));
mark(ax(1), 380, pc.y(end), sprintf('fast op-amp: holds %.2f V', pc.y(end)), -0.4, 0.1, C('blue'));
mark(ax(2), 120, min(us.y), sprintf('slow: swings to %.1f V between peaks', min(us.y)), 0.05, 0.2, C('red'));
footer(f, m); exportFig(f, cfg, 'q4_30');
end

% =========================================================================
%  Q4.31  Current-input integrator: bias-current ramp = IB / C
% =========================================================================
function q31(cfg)
ib = [40e-9 4e-9 0.4e-9]; m = newModel('q4_31_integrator_bias'); nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    opa(m, ['U' s], 2e5, 1e6, 1e8, 13.4, -13.4, 10); add(m, ['C' s], lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['Ib' s], lib('CI')); gw(m, ['Ib' s ':L1']); w(m, ['Ib' s ':R2'], ['U' s ':L2']); drive(m, ['ib' s], ['Ib' s ':R1'], [0 -ib(k); 10 -ib(k)], 'A');
    gw(m, ['U' s ':L1']); w(m, ['U' s ':L2'], ['C' s ':L1']); w(m, ['C' s ':R1'], ['U' s ':R1']); vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 5, 'MaxStep', '5e-3');
o = sim(m); v = cell(1, 3); r = zeros(1, 3); for k = 1:3, v{k} = sig(o, ['vo' nm{k}]); q = v{k}.t > 1 & v{k}.t < 4; p = polyfit(v{k}.t(q), v{k}.y(q), 1); r(k) = p(1); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('ramp rate %.4f %.4f %.4f V/s for IB = 40 nA, 4 nA, 0.4 nA with C = 0.1 uF (expected IB/C = 0.4 0.04 0.004)\n', abs(r));
[f, ax] = newFig(1, 2.1); cols = {C('red'), C('orange'), C('blue')};
for k = 1:3, plot(ax(1), v{k}.t, v{k}.y, 'Color', cols{k}); end
xlim(ax(1), [0 5]); ylim(ax(1), sort(sign(r(1))*[-0.2 2.4])); xlabel(ax(1), 'time (s)'); ylabel(ax(1), 'output (V)');
ttl(f, 'Q4.31  Current-input integrator, C = 0.1 \muF, no input signal: bias-current ramp');
legend(ax(1), {'I_B = 40 nA', 'I_B = 4 nA', 'I_B = 0.4 nA'}, 'Location', 'west', 'Box', 'off');
dys = [-0.1 -0.22 0.1]; for k = 1:3, mark(ax(1), 4.0, interp1(v{k}.t, v{k}.y, 4.0), sprintf('%.3f V/s = I_B/C', abs(r(k))), -0.06, dys(k), cols{k}); end
footer(f, m); exportFig(f, cfg, 'q4_31');
end

% =========================================================================
%  Q4.32  Voltage-input integrator: total error current IB + Vos/R
% =========================================================================
function q32(cfg)
ib = [40e-9 4e-12 0.1e-9]; vos = [25e-6 3e-3 25e-6]; m = newModel('q4_32_integrator_offset'); nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    opa(m, ['U' s], 2e5, 1e6, 1e8, 13.4, -13.4, 10); add(m, ['C' s], lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0'); add(m, ['R' s], lib('R'), 'R', '1e6');
    add(m, ['Vo' s], lib('V'), 'v0', sprintf('%.6g', -vos(k))); gw(m, ['Vo' s ':R1']); w(m, ['Vo' s ':L1'], ['U' s ':L1']);
    add(m, ['Ib' s], lib('CI')); gw(m, ['Ib' s ':L1']); w(m, ['Ib' s ':R2'], ['U' s ':L2']); drive(m, ['ib' s], ['Ib' s ':R1'], [0 -ib(k); 10 -ib(k)], 'A');
    gw(m, ['R' s ':L1']); w(m, ['R' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['C' s ':L1']); w(m, ['C' s ':R1'], ['U' s ':R1']); vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 5, 'MaxStep', '5e-3');
o = sim(m); v = cell(1, 3); r = zeros(1, 3); for k = 1:3, v{k} = sig(o, ['vo' nm{k}]); q = v{k}.t > 1 & v{k}.t < 4; p = polyfit(v{k}.t(q), v{k}.y(q), 1); r(k) = p(1); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Ie = ib + vos/1e6;
fprintf('ramp %.5f %.5f %.5f V/s; error current IE = IB + Vos/R = %.3f %.3f %.3f nA (expected IE/C = %.5f %.5f %.5f V/s)\n', abs(r), 1e9*Ie, Ie/100e-9);
[f, ax] = newFig(1, 2.1); cols = {C('red'), C('orange'), C('blue')};
for k = 1:3, plot(ax(1), v{k}.t, v{k}.y, 'Color', cols{k}); end
xlim(ax(1), [0 5]); xlabel(ax(1), 'time (s)'); ylabel(ax(1), 'output (V)'); s_ = sign(r(1)); ylim(ax(1), sort(s_*[-0.2 2.4]));
ttl(f, 'Q4.32  Voltage-input integrator (R = 1 M\Omega, C = 0.1 \muF, input grounded): drift from I_B and V_{os}');
legend(ax(1), {'bipolar: I_B 40 nA, V_{os} 25 \muV', 'CMOS: I_B 4 pA, V_{os} 3 mV', 'bias-cancelled: I_B 0.1 nA, V_{os} 25 \muV'}, 'Location', 'west', 'Box', 'off');
mark(ax(1), 4.0, interp1(v{1}.t, v{1}.y, 4.0), sprintf('%.3f V/s (I_E = %.1f nA)', abs(r(1)), 1e9*Ie(1)), -0.08, -0.12*s_, cols{1});
mark(ax(1), 4.0, interp1(v{2}.t, v{2}.y, 4.0), sprintf('%.3f V/s (I_E = %.1f nA)', abs(r(2)), 1e9*Ie(2)), -0.08, 0.18*s_, cols{2});
mark(ax(1), 4.0, interp1(v{3}.t, v{3}.y, 4.0), sprintf('%.4f V/s (I_E = %.3f nA)', abs(r(3)), 1e9*Ie(3)), -0.08, 0.3*s_, cols{3});
footer(f, m); exportFig(f, cfg, 'q4_32');
end

% =========================================================================
%  Q4.33  T-network feedback: 10 Mohm equivalent, and its offset penalty
% =========================================================================
function q33(cfg)
m = newModel('q4_33_t_network'); dcInit(m); nm = {'a', 'b', 'c', 'd'}; iin = [1e-6 1e-6 0 0]; tn = [0 1 0 1];
for k = 1:4
    s = nm{k};
    opa(m, ['U' s], 2e5, 1e7, 1e9, 13.4, -13.4, 10); add(m, ['Vo' s], lib('V'), 'v0', '0.001'); gw(m, ['Vo' s ':R1']); w(m, ['Vo' s ':L1'], ['U' s ':L1']);
    add(m, ['Ii' s], lib('CI')); gw(m, ['Ii' s ':L1']); w(m, ['Ii' s ':R2'], ['U' s ':L2']); drive(m, ['ii' s], ['Ii' s ':R1'], [0 -iin(k); 1 -iin(k)], 'A');
    if tn(k) == 0
        add(m, ['Rf' s], lib('R'), 'R', '10e6'); w(m, ['Rf' s ':L1'], ['U' s ':L2']); w(m, ['Rf' s ':R1'], ['U' s ':R1']);
    else
        add(m, ['Ra' s], lib('R'), 'R', '100e3'); add(m, ['Rb' s], lib('R'), 'R', '100e3'); add(m, ['Rc' s], lib('R'), 'R', '1020');
        w(m, ['Ra' s ':L1'], ['U' s ':L2']); w(m, ['Ra' s ':R1'], ['Rb' s ':L1']); w(m, ['Rb' s ':R1'], ['U' s ':R1']); w(m, ['Ra' s ':R1'], ['Rc' s ':L1']); gw(m, ['Rc' s ':R1']);
    end
    vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 1e-3, 'MaxStep', '1e-4');
o = sim(m); y = zeros(1, 4); for k = 1:4, x = sig(o, ['vo' nm{k}]); y(k) = x.y(end); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Rt = 200e3 + 100e3*100e3/1020;
fprintf('1 uA in: 10M gives %.3f V, T-network %.3f V (Req = %.3f Mohm); no input, Vos 1 mV: 10M gives %.2f mV, T-network %.1f mV\n', y(1), y(2), Rt/1e6, 1e3*y(3), 1e3*y(4));
[f, ax] = newFig(1, 2.0);
bar(ax(1), 1:2, 1e3*[y(3) y(4)], 0.5, 'FaceColor', C('blue'), 'EdgeColor', 'none'); set(ax(1), 'XTick', 1:2, 'XTickLabel', {'10 M\Omega resistor', 'T-network (100 k, 100 k, 1.02 k)'}); xlim(ax(1), [0.4 2.6]); ylim(ax(1), [0 130]);
ylabel(ax(1), 'output offset (mV) for V_{os} = 1 mV');
ttl(f, 'Q4.33  T-network vs 10 M\Omega feedback resistor: same gain, but the T-network multiplies V_{os}');
for k = 1:2, text(ax(1), k, 1e3*y(2 + k) + 5, sprintf('%.1f mV', 1e3*y(2 + k)), 'HorizontalAlignment', 'center', 'FontSize', 9, 'Color', C('blue')); end
text(ax(1), 0.5, 120, sprintf('with 1 \\muA input both give the same output: %.2f V (10 M\\Omega) and %.2f V (T-network)', y(1), y(2)), 'FontSize', 8, 'Color', C('dark'));
footer(f, m); exportFig(f, cfg, 'q4_33');
end

% =========================================================================
%  Q4.34  FET leakage across the integrator capacitor: single switch vs two-switch cure
% =========================================================================
function q34(cfg)
m = newModel('q4_34_fet_leakage'); t = [0 0.5 0.5001 3]'; ii = [1e-6 1e-6 0 0]';
for k = 1:3
    s = char('a' + k - 1);
    opa(m, ['U' s], 2e5, 1e6, 1e8, 13.4, -13.4, 10); add(m, ['C' s], lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['Ii' s], lib('CI')); gw(m, ['Ii' s ':L1']); w(m, ['Ii' s ':R2'], ['U' s ':L2']); drive(m, ['ii' s], ['Ii' s ':R1'], [t -ii], 'A');
    gw(m, ['U' s ':L1']); w(m, ['U' s ':L2'], ['C' s ':L1']); w(m, ['C' s ':R1'], ['U' s ':R1']);
    gl = '1e-9'; if k == 1, gl = '1e-15'; end
    if k <= 2
        add(m, ['S1' s], lib('SW'), 'R_closed', '10', 'G_open', gl); drive(m, ['c1' s], ['S1' s ':R1'], [0 0; 1 0], '1'); w(m, ['S1' s ':L1'], ['U' s ':L2']); w(m, ['S1' s ':R2'], ['U' s ':R1']);
    else
        add(m, ['S1' s], lib('SW'), 'R_closed', '10', 'G_open', gl); add(m, ['S2' s], lib('SW'), 'R_closed', '10', 'G_open', gl); add(m, ['R2' s], lib('R'), 'R', '10000');
        drive(m, ['c1' s], ['S1' s ':R1'], [0 0; 1 0], '1'); drive(m, ['c2' s], ['S2' s ':R1'], [0 0; 1 0], '1');
        w(m, ['S1' s ':L1'], ['U' s ':L2']); w(m, ['S1' s ':R2'], ['S2' s ':L1']); w(m, ['S2' s ':R2'], ['U' s ':R1']); w(m, ['S2' s ':L1'], ['R2' s ':L1']); gw(m, ['R2' s ':R1']);
    end
    vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 3, 'MaxStep', '2e-3');
o = sim(m); v = {sig(o, 'voa'), sig(o, 'vob'), sig(o, 'voc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
y1 = cellfun(@(x) interp1(x.t, x.y, 0.6), v); y2 = cellfun(@(x) interp1(x.t, x.y, 3.0), v);
fprintf('held value at 0.6 s: %.4f %.4f %.4f V; at 3.0 s: %.4f %.4f %.4f V; droop over 2.4 s: %.4f %.4f %.4f V\n', y1, y2, y2 - y1);
[f, ax] = newFig(1, 2.1); cols = {C('gray'), C('red'), C('blue')};
plot(ax(1), v{1}.t, v{1}.y, '--', 'Color', cols{1}); plot(ax(1), v{2}.t, v{2}.y, 'Color', cols{2}); plot(ax(1), v{3}.t, v{3}.y, 'Color', cols{3});
xlim(ax(1), [0 3]); s_ = sign(y1(1)); ylim(ax(1), sort(s_*[-0.4 6.0])); xlabel(ax(1), 'time (s)'); ylabel(ax(1), 'output (V)');
ttl(f, 'Q4.34  Integrator charged to 5 V then held: leaky reset FET (1 G\Omega off-state) vs the two-switch cure');
legend(ax(1), {'ideal switch (no leakage)', 'single leaky FET across C', 'two-switch cure, R_2 to ground'}, 'Location', 'east', 'Box', 'off');
mark(ax(1), 2.9, y2(2), sprintf('droops %.3f V in 2.4 s', abs(y2(2) - y1(2))), -0.05, -0.2*s_, cols{2});
mark(ax(1), 2.9, y2(3), sprintf('droops %.4f V', abs(y2(3) - y1(3))), -0.05, 0.18*s_, cols{3});
footer(f, m); exportFig(f, cfg, 'q4_34');
end

% =========================================================================
%  Q4.35  Differentiator: basic vs stabilised with R1 and C2
% =========================================================================
function q35(cfg)
m = newModel('q4_35_differentiator'); dcInit(m); t = linspace(0, 4e-3, 20001)'; tri = 2*abs(2*mod(t*1000 + 0.25, 1) - 1) - 1; nm = {'a', 'b'};
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t tri], 'V'); vG(m, 'vin', 'Vi:L1');
for k = 1:2
    s = nm{k}; opa(m, ['U' s], 2e5, 1e6, 1e8, 13.4, -13.4, 10); add(m, ['C1' s], lib('C'), 'c', '10e-9', 'c_unit', 'F'); add(m, ['R2' s], lib('R'), 'R', '10000'); gw(m, ['U' s ':L1']);
    if k == 1
        w(m, 'Vi:L1', 'C1a:L1'); w(m, 'C1a:R1', 'Ua:L2');
    else
        add(m, 'R1b', lib('R'), 'R', '1000'); add(m, 'C2b', lib('C'), 'c', '1e-9', 'c_unit', 'F');
        w(m, 'Vi:L1', 'R1b:L1'); w(m, 'R1b:R1', 'C1b:L1'); w(m, 'C1b:R1', 'Ub:L2'); w(m, 'C2b:L1', 'Ub:L2'); w(m, 'C2b:R1', 'Ub:R1');
    end
    w(m, ['R2' s ':L1'], ['U' s ':L2']); w(m, ['R2' s ':R1'], ['U' s ':R1']); vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 4e-3, 'MaxStep', '2e-7');
o = sim(m); vi = sig(o, 'vin'); va = sig(o, 'voa'); vb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
q = va.t > 2e-3 & va.t < 4e-3; pa = max(abs(va.y(q))); pb = max(abs(vb.y(q)));
qa = va.t > 2.2e-3 & va.t < 2.45e-3; ra = max(va.y(qa)) - min(va.y(qa)); qb = vb.t > 2.2e-3 & vb.t < 2.45e-3; rb = max(vb.y(qb)) - min(vb.y(qb));
fprintf('triangle 4 V/ms: ideal output +-0.400 V; basic peak %.3f V, flat-section ripple %.3f V pp; stabilised peak %.3f V, ripple %.3f V pp\n', pa, ra, pb, rb);
[f, ax] = newFig(2, [1.0 1.0]); ms = 1e3;
plot(ax(1), va.t*ms, va.y, 'Color', C('red')); plot(ax(2), vb.t*ms, vb.y, 'Color', C('blue'));
for j = 1:2, xlim(ax(j), [2 4]); ylim(ax(j), [-1.6 1.6]); ylabel(ax(j), 'output (V)'); yline(ax(j), 0.4, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); yline(ax(j), -0.4, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); end
xlabel(ax(2), 'time (ms)');
ttl(f, 'Q4.35  Differentiator (C_1 = 10 nF, R_2 = 10 k\Omega) driven by a 1 kHz triangle (ideal output \pm0.4 V)');
legend(ax(1), {'basic differentiator'}, 'Location', 'northeast', 'Box', 'off'); legend(ax(2), {'with R_1 = 1 k\Omega and C_2 = 1 nF'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 2.77, interp1(va.t*ms, va.y, 2.77), sprintf('rings: peak %.2f V instead of 0.40 V', pa), 0.05, 0.15, C('red'));
mark(ax(2), 2.6, interp1(vb.t*ms, vb.y, 2.6), sprintf('flat sections at +-%.2f V (peak %.2f V)', abs(mean(vb.y(vb.t > 2.3e-3 & vb.t < 2.45e-3))), pb), 0.05, 0.3, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_35');
end

% =========================================================================
%  Q4.36  Single-supply ac amplifier: defective (ground-centred) vs rail-to-rail vs mid-supply bias
% =========================================================================
function q36(cfg)
m = newModel('q4_36_single_supply_ac'); dcInit(m);
t = linspace(0, 4e-3, 8001)'; vin = 0.01*sin(2*pi*1000*t);
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t vin], 'V'); vG(m, 'vin', 'Vi:L1');
lim = [10.5 1.5; 11.98 0.02; 10.5 1.5]; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    opa(m, ['U' s], 2e5, 4e6, 1e7, lim(k, 1), lim(k, 2), 10);
    add(m, ['Rf' s], lib('R'), 'R', '100e3'); add(m, ['Rg' s], lib('R'), 'R', '1000');
    w(m, ['Rf' s ':L1'], ['U' s ':R1']); w(m, ['Rf' s ':R1'], ['U' s ':L2']); w(m, ['Rg' s ':L1'], ['U' s ':L2']);
    if k < 3
        add(m, ['Ci' s], lib('C'), 'c', '100e-9', 'c_unit', 'F'); add(m, ['Rb' s], lib('R'), 'R', '1e6');
        w(m, 'Vi:L1', ['Ci' s ':L1']); w(m, ['Ci' s ':R1'], ['U' s ':L1']); w(m, ['Rb' s ':L1'], ['U' s ':L1']); gw(m, ['Rb' s ':R1']); gw(m, ['Rg' s ':R1']);
    else
        add(m, 'Vp', lib('V'), 'v0', '12'); gw(m, 'Vp:R1');
        add(m, 'R1c', lib('R'), 'R', '220e3'); add(m, 'R2c', lib('R'), 'R', '220e3'); add(m, 'C1c', lib('C'), 'c', '220e-9', 'c_unit', 'F'); add(m, 'C2c', lib('C'), 'c', '15e-6', 'c_unit', 'F');
        w(m, 'Vp:L1', 'R1c:L1'); w(m, 'R1c:R1', 'R2c:L1'); gw(m, 'R2c:R1'); w(m, 'R1c:R1', 'Uc:L1');
        w(m, 'Vi:L1', 'C1c:L1'); w(m, 'C1c:R1', 'Uc:L1'); w(m, 'Rgc:R1', 'C2c:L1'); gw(m, 'C2c:R1');
    end
    vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 4e-3, 'MaxStep', '2e-6');
o = sim(m); v = {sig(o, 'voa'), sig(o, 'vob'), sig(o, 'voc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
pk = @(x) [min(x.y(x.t > 1e-3)) max(x.y(x.t > 1e-3))];
pa = pk(v{1}); pb = pk(v{2}); pc = pk(v{3});
fprintf('10 mV pk in, gain 101: defective %.3f to %.3f V; rail-to-rail %.3f to %.3f V; biased %.3f to %.3f V (mean %.3f V)\n', pa, pb, pc, mean(v{3}.y(v{3}.t > 1e-3)));
[f, ax] = newFig(3, [1 1 1]); ms = 1e3; cols = {C('red'), C('orange'), C('blue')};
for k = 1:3
    plot(ax(k), v{k}.t*ms, v{k}.y, 'Color', cols{k}); xlim(ax(k), [0 4]); ylim(ax(k), [-1 13]); ylabel(ax(k), 'output (V)');
    yline(ax(k), 12, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); yline(ax(k), 0, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
end
xlabel(ax(3), 'time (ms)');
ttl(f, 'Q4.36  10 mV, 1 kHz microphone signal, gain 101, one +12 V supply (dotted lines = rails)');
legend(ax(1), {'411-type op-amp, input centred on ground'}, 'Location', 'northwest', 'Box', 'off');
legend(ax(2), {'rail-to-rail-output op-amp, input centred on ground'}, 'Location', 'northwest', 'Box', 'off');
legend(ax(3), {'411-type op-amp, input biased at V+/2 (220 k / 220 k)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 2.0, interp1(v{1}.t*ms, v{1}.y, 2.0), sprintf('stuck at %.2f V: no signal', mean(v{1}.y(v{1}.t > 1e-3))), 0.05, 0.4, cols{1});
mark(ax(2), 2.25, interp1(v{2}.t*ms, v{2}.y, 2.25), sprintf('half-wave only: %.2f to %.2f V', pb), 0.05, 0.4, cols{2});
mark(ax(3), 2.25, interp1(v{3}.t*ms, v{3}.y, 2.25), sprintf('full wave on a %.2f V level: %.2f to %.2f V', mean(v{3}.y(v{3}.t > 1e-3)), pc), 0.04, -0.3, cols{3});
footer(f, m); exportFig(f, cfg, 'q4_36');
end

% =========================================================================
%  Q4.37  5 V single supply: general-purpose vs ground-sensing rail-to-rail output
% =========================================================================
function q37(cfg)
m = newModel('q4_37_output_swing'); dcInit(m);
t = linspace(0, 2e-3, 8001)'; vin = 1.5*(1 - abs(1 - t/1e-3));
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t vin], 'V'); vG(m, 'vin', 'Vi:L1');
lim = [3.5 1.5; 4.98 0.02]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    opa(m, ['U' s], 2e5, 4e6, 1e7, lim(k, 1), lim(k, 2), 10); add(m, ['Rf' s], lib('R'), 'R', '30e3'); add(m, ['Rg' s], lib('R'), 'R', '10e3');
    w(m, 'Vi:L1', ['U' s ':L1']); w(m, ['Rf' s ':L1'], ['U' s ':R1']); w(m, ['Rf' s ':R1'], ['U' s ':L2']); w(m, ['Rg' s ':L1'], ['U' s ':L2']); gw(m, ['Rg' s ':R1']);
    vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 2e-3, 'MaxStep', '5e-7');
o = sim(m); vi = sig(o, 'vin'); va = sig(o, 'voa'); vb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('gain 4 on +5 V: general-purpose output spans %.2f to %.2f V (input %.3f to %.3f V linear); ground-sensing %.2f to %.2f V (input up to %.3f V linear)\n', min(va.y), max(va.y), 0.375, 0.875, min(vb.y), max(vb.y), 4.98/4);
[f, ax] = newFig(2, [1.0 1.2]); ms = 1e3;
plot(ax(1), vi.t*ms, vi.y, 'Color', C('dark')); xlim(ax(1), [0 2]); ylim(ax(1), [0 1.7]); ylabel(ax(1), 'input (V)');
plot(ax(2), va.t*ms, va.y, 'Color', C('red')); plot(ax(2), vb.t*ms, vb.y, 'Color', C('blue')); xlim(ax(2), [0 2]); ylim(ax(2), [-0.4 7.4]); ylabel(ax(2), 'output (V)'); xlabel(ax(2), 'time (ms)');
yline(ax(2), 5, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); yline(ax(2), 0, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
ttl(f, 'Q4.37  Gain-of-4 amplifier on a single +5 V supply: 0 to 1.5 V triangle input');
legend(ax(1), {'input: ground to 1.5 V'}, 'Location', 'northeast', 'Box', 'off');
legend(ax(2), {'general-purpose (1.5 V from each rail)', 'ground-sensing, rail-to-rail output'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(2), 0.1, 1.5, sprintf('flat at %.2f V (input < 0.375 V)', min(va.y)), 0.04, 0.3, C('red'));
mark(ax(2), 0.82, interp1(va.t*ms, va.y, 0.82), sprintf('clips at %.2f V (input > 0.875 V)', max(va.y)), 0.06, -0.15, C('red'));
mark(ax(2), 0.83, interp1(vb.t*ms, vb.y, 0.83), sprintf('follows 4 x V_{in} up to %.2f V', max(vb.y)), -0.04, 0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_37');
end

% =========================================================================
%  Q4.38  Single-supply photometer: 10 Mohm, full scale 5 V for 0.5 uA; offset against the zero stop
% =========================================================================
function q38(cfg)
m = newModel('q4_38_photometer'); dcInit(m);
T = 1; t = [0 T]'; ip = [0 0.5e-6]'; vos = [0 10e-3 -10e-3]; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    opa(m, ['U' s], 2e5, 1e5, 1e5, 5, 0, 100); add(m, ['Rf' s], lib('R'), 'R', '10e6'); add(m, ['Cf' s], lib('C'), 'c', '10e-12', 'c_unit', 'F');
    add(m, ['Vo' s], lib('V'), 'v0', sprintf('%.6g', vos(k))); gw(m, ['Vo' s ':R1']); w(m, ['Vo' s ':L1'], ['U' s ':L1']);
    add(m, ['Ii' s], lib('CI')); gw(m, ['Ii' s ':L1']); w(m, ['Ii' s ':R2'], ['U' s ':L2']); drive(m, ['ii' s], ['Ii' s ':R1'], [t ip], 'A');
    w(m, ['Rf' s ':L1'], ['U' s ':R1']); w(m, ['Rf' s ':R1'], ['U' s ':L2']); w(m, ['Cf' s ':L1'], ['U' s ':R1']); w(m, ['Cf' s ':R1'], ['U' s ':L2']);
    vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, T, 'MaxStep', '1e-4');
o = sim(m); v = {sig(o, 'voa'), sig(o, 'vob'), sig(o, 'voc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ideal = @(x) 10e6*0.5e-6*x.t/T;
e = cellfun(@(x) 1e3*(x.y - ideal(x)), v, 'UniformOutput', false);
fprintf('full scale %.4f V (ideal Vos = 0); error at mid-scale %.2f %.2f %.2f mV; output at zero current %.2f %.2f %.2f mV; at end %.3f %.3f %.3f V\n', v{1}.y(end), ...
    interp1(v{1}.t, e{1}, T/2), interp1(v{2}.t, e{2}, T/2), interp1(v{3}.t, e{3}, T/2), 1e3*v{1}.y(2), 1e3*v{2}.y(2), 1e3*v{3}.y(2), v{1}.y(end), v{2}.y(end), v{3}.y(end));
[f, ax] = newFig(2, [1.0 1.0]); cols = {C('dark'), C('orange'), C('red')};
for k = 1:3, plot(ax(1), 500*v{k}.t/T, v{k}.y, 'Color', cols{k}); end
xlim(ax(1), [0 500]); ylim(ax(1), [-0.4 5.4]); ylabel(ax(1), 'output (V)'); xlabel(ax(1), 'photocurrent (nA)');
for k = 1:3, plot(ax(2), 500*v{k}.t/T, e{k}, 'Color', cols{k}); end
xlim(ax(2), [0 5]); ylim(ax(2), [-14 14]); xlabel(ax(2), 'photocurrent (nA), first 1 % of the range'); ylabel(ax(2), 'error vs 10 M\Omega \times I (mV)');
ttl(f, 'Q4.38  Photometer, R_f = 10 M\Omega, C_f = 10 pF, +5 V supply: effect of \pm10 mV offset');
legend(ax(1), {'V_{os} = 0', 'V_{os} = +10 mV', 'V_{os} = -10 mV'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(2), 3, interp1(500*v{2}.t/T, e{2}, 3), sprintf('+%.1f mV: offset adds', interp1(v{2}.t, e{2}, T*0.006)), 0.06, 0.2, cols{2});
mark(ax(2), 3, interp1(500*v{3}.t/T, e{3}, 3), sprintf('error %.1f mV', interp1(v{3}.t, e{3}, T*0.006)), 0.06, -0.15, cols{3});
footer(f, m); exportFig(f, cfg, 'q4_38');
end

% =========================================================================
%  Q4.39  Rail splitter: follower with 1 uF bypass, load step, damping resistor
% =========================================================================
function q39(cfg)
m = newModel('q4_39_rail_splitter'); dcInit(m); nm = {'a', 'b', 'c'}; rs = [0 5 15];
add(m, 'Vb', lib('V'), 'v0', '9'); gw(m, 'Vb:R1');
for k = 1:3
    s = nm{k};
    opa(m, ['U' s], 2e5, 7e5, 3e5, 8.4, 0.6, 10);
    add(m, ['Rt' s], lib('R'), 'R', '100e3'); add(m, ['Rb' s], lib('R'), 'R', '100e3'); add(m, ['Cr' s], lib('C'), 'c', '100e-9', 'c_unit', 'F');
    w(m, ['Rt' s ':L1'], 'Vb:L1'); w(m, ['Rt' s ':R1'], ['Rb' s ':L1']); gw(m, ['Rb' s ':R1']); w(m, ['Rt' s ':R1'], ['U' s ':L1']); w(m, ['Cr' s ':L1'], ['U' s ':L1']); gw(m, ['Cr' s ':R1']);
    add(m, ['Cp' s], lib('C'), 'c', '1e-6', 'c_unit', 'F'); add(m, ['Cn' s], lib('C'), 'c', '1e-6', 'c_unit', 'F');
    add(m, ['Rs' s], lib('R'), 'R', sprintf('%.6g', max(rs(k), 1e-3)));
    w(m, ['U' s ':R1'], ['Rs' s ':L1']); w(m, ['U' s ':R1'], ['U' s ':L2']);
    w(m, ['Cp' s ':L1'], 'Vb:L1'); w(m, ['Cp' s ':R1'], ['Rs' s ':R1']); w(m, ['Cn' s ':L1'], ['Rs' s ':R1']); gw(m, ['Cn' s ':R1']);
    add(m, ['Il' s], lib('CI')); gw(m, ['Il' s ':L1']); w(m, ['Il' s ':R2'], ['Rs' s ':R1']); drive(m, ['il' s], ['Il' s ':R1'], [0 0; 50e-6 0; 50.01e-6 4.5e-3; 0.4e-3 4.5e-3], 'A');
    vG(m, ['vo' s], ['Rs' s ':R1']);
end
simCfg(m, 0.4e-3, 'MaxStep', '2e-8');
o = sim(m); v = {sig(o, 'voa'), sig(o, 'vob'), sig(o, 'voc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
base = cellfun(@(x) interp1(x.t, x.y, 40e-6), v); fin = cellfun(@(x) interp1(x.t, x.y, 0.38e-3), v);
dev = cellfun(@(x, b) 1e3*(x.y - b), v, num2cell(base), 'UniformOutput', false);
pkd = cellfun(@(d, x) min(d(x.t > 50e-6)), dev, v); 
fprintf('4.5 mA load step: peak dip %.1f %.1f %.1f mV; final dc shift %.2f %.2f %.2f mV; Rs = 0, 5, 15 ohm; rest level %.3f V\n', pkd, 1e3*(fin - base), base(1));
[f, ax] = newFig(1, 2.1); cols = {C('red'), C('orange'), C('blue')}; us = 1e6;
for k = 1:3, plot(ax(1), v{k}.t*us, dev{k}, 'Color', cols{k}); end
xlim(ax(1), [0 400]); ylim(ax(1), [-80 20]); xlabel(ax(1), 'time (\mus)'); ylabel(ax(1), 'output change (mV)');
ttl(f, 'Q4.39  Rail splitter (follower + 2 \times 1 \muF) hit by a 4.5 mA load step at 50 \mus');
legend(ax(1), {'R_s = 0', 'R_s = 5 \Omega', 'R_s = 15 \Omega'}, 'Location', 'east', 'Box', 'off');
mark(ax(1), 53, pkd(1), sprintf('R_s = 0: dip %.0f mV, rings', pkd(1)), 0.08, 0.05, cols{1});
mark(ax(1), 390, 1e3*(fin(3) - base(3)), sprintf('R_s = 15 \\Omega: settles %.0f mV low (dc output resistance)', 1e3*(fin(3) - base(3))), -0.04, 0.2, cols{3});
footer(f, m); exportFig(f, cfg, 'q4_39');
end

% =========================================================================
%  Q4.40  Zero-crossing detector with input protection (R1 + D1/D2 + attenuator + Schmitt)
% =========================================================================
function q40(cfg)
m = newModel('q4_40_zero_cross'); dcInit(m);
t = linspace(0, 40e-3, 16001)'; vin = 100*sin(2*pi*50*t);
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t vin], 'V'); vG(m, 'vin', 'Vi:L1');
add(m, 'Vp', lib('V'), 'v0', '5'); gw(m, 'Vp:R1');
add(m, 'R1', lib('R'), 'R', '47e3'); add(m, 'D1', lib('D'), 'Vf', '0.6', 'Ron', '1', 'Goff', '1e-9'); add(m, 'D2', lib('D'), 'Vf', '0.6', 'Ron', '1', 'Goff', '1e-9');
add(m, 'R2', lib('R'), 'R', '7500'); add(m, 'R3', lib('R'), 'R', '6200'); add(m, 'Ra', lib('R'), 'R', '10e3'); add(m, 'Rf', lib('R'), 'R', '1e6'); add(m, 'Rpd', lib('R'), 'R', '10e3');
opa(m, 'U', 2e5, 1e6, 1e8, 5, 0, 100);
w(m, 'Vi:L1', 'R1:L1'); w(m, 'R1:R1', 'D1:L1'); w(m, 'D1:R1', 'Vp:L1'); gw(m, 'D2:L1'); w(m, 'D2:R1', 'R1:R1');
w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'R3:L1'); gw(m, 'R3:R1'); w(m, 'R2:R1', 'Ra:L1'); w(m, 'Ra:R1', 'U:L1'); w(m, 'U:R1', 'Rf:L1'); w(m, 'Rf:R1', 'U:L1'); gw(m, 'U:L2');
vG(m, 'va', 'R1:R1'); vG(m, 'vb', 'R2:R1'); vG(m, 'vo', 'U:R1');
simCfg(m, 40e-3, 'MaxStep', '1e-5');
o = sim(m); vi = sig(o, 'vin'); va = sig(o, 'va'); vb = sig(o, 'vb'); vo = sig(o, 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
q = vi.t > 2e-3;
nt = sum(abs(diff(vo.y > 2.5)) > 0);
fprintf('100 V pk input: node A %.3f to %.3f V; comparator input %.3f to %.3f V; output %.2f to %.2f V, %d transitions in 40 ms (4 expected); R1 power at 150 V rms = %.2f W\n', min(va.y(q)), max(va.y(q)), min(vb.y(q)), max(vb.y(q)), min(vo.y), max(vo.y), nt, 150^2/47e3);
[f, ax] = newFig(3, [0.9 1.0 0.9]); ms = 1e3;
plot(ax(1), vi.t*ms, vi.y, 'Color', C('dark')); xlim(ax(1), [0 40]); ylim(ax(1), [-130 130]); ylabel(ax(1), 'input (V)');
plot(ax(2), va.t*ms, va.y, 'Color', C('orange')); plot(ax(2), vb.t*ms, vb.y, 'Color', C('blue')); xlim(ax(2), [0 40]); ylim(ax(2), [-1.5 10]); ylabel(ax(2), 'node voltage (V)');
plot(ax(3), vo.t*ms, vo.y, 'Color', C('red')); xlim(ax(3), [0 40]); ylim(ax(3), [-1 6]); ylabel(ax(3), 'output (V)'); xlabel(ax(3), 'time (ms)');
ttl(f, 'Q4.40  Zero-crossing detector on a 100 V peak, 50 Hz input: R_1 and two diodes protect a +5 V comparator');
legend(ax(2), {'after R_1 (clamped by D_1, D_2)', 'comparator input (after R_2/R_3)'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(2), 5, max(va.y(q)), sprintf('clamped at +%.2f V', max(va.y(q))), 0.05, 0.12, C('orange'));
mark(ax(2), 33, min(va.y(q)), sprintf('%.2f V', min(va.y(q))), 0.03, 0.2, C('orange'));
mark(ax(2), 15, min(vb.y(q)), sprintf('comparator input min %.2f V', min(vb.y(q))), 0.05, -0.12, C('blue'));
mark(ax(3), 12, 5, sprintf('clean 0 / %.1f V logic output, %d edges', max(vo.y), nt), 0.05, -0.2, C('red'));
footer(f, m); exportFig(f, cfg, 'q4_40');
end

% =========================================================================
%  Q4.41  Load-current sensing: differential amplifier on a 0.5 mohm shunt, 1 % resistors, 1 V common mode
% =========================================================================
function q41(cfg)
T = 0.2; t = [0 T]'; vd = 0.05*[0 1]'; nm = {'a', 'b', 'c'};
cm = [1 1 0]; r2 = [20000 19800 19800]; r4 = [20000 20200 20200];
m = newModel('q4_41_current_sense'); dcInit(m);
for k = 1:3
    s = nm{k};
    add(m, ['Vp' s], lib('CV')); gw(m, ['Vp' s ':R2']); drive(m, ['vp' s], ['Vp' s ':R1'], [t cm(k) + vd/2], 'V');
    add(m, ['Vn' s], lib('CV')); gw(m, ['Vn' s ':R2']); drive(m, ['vn' s], ['Vn' s ':R1'], [t cm(k) - vd/2], 'V');
    opa(m, ['U' s], 1e5, 1e6, 3e5, 10.5, 0, 50);
    add(m, ['R1' s], lib('R'), 'R', '100'); add(m, ['R3' s], lib('R'), 'R', '100'); add(m, ['R2' s], lib('R'), 'R', sprintf('%.6g', r2(k))); add(m, ['R4' s], lib('R'), 'R', sprintf('%.6g', r4(k)));
    w(m, ['Vn' s ':L1'], ['R1' s ':L1']); w(m, ['R1' s ':R1'], ['U' s ':L2']); w(m, ['R2' s ':L1'], ['U' s ':L2']); w(m, ['R2' s ':R1'], ['U' s ':R1']);
    w(m, ['Vp' s ':L1'], ['R3' s ':L1']); w(m, ['R3' s ':R1'], ['U' s ':L1']); w(m, ['R4' s ':L1'], ['U' s ':L1']); gw(m, ['R4' s ':R1']);
    vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, T, 'MaxStep', '1e-4');
o = sim(m); v = {sig(o, 'voa'), sig(o, 'vob'), sig(o, 'voc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
iL = @(x) 100*x.t/T; err = cellfun(@(x) 1e3*(x.y - 200*vd(2)*x.t/T), v, 'UniformOutput', false);
fprintf('full scale output %.3f %.3f %.3f V; error at 0 A %.1f %.1f %.1f mV; error at 100 A %.1f %.1f %.1f mV\n', v{1}.y(end), v{2}.y(end), v{3}.y(end), ...
    interp1(v{1}.t, err{1}, 0.002), interp1(v{2}.t, err{2}, 0.002), interp1(v{3}.t, err{3}, 0.002), err{1}(end), err{2}(end), err{3}(end));
[f, ax] = newFig(2, [1.0 1.0]); cols = {C('dark'), C('red'), C('blue')};
for k = 1:3, plot(ax(1), iL(v{k}), v{k}.y, 'Color', cols{k}); end
xlim(ax(1), [0 100]); ylim(ax(1), [-0.5 11]); ylabel(ax(1), 'output (V)'); xlabel(ax(1), 'load current (A)');
for k = 1:3, plot(ax(2), iL(v{k}), err{k}, 'Color', cols{k}); end
xlim(ax(2), [0 100]); ylim(ax(2), [-150 50]); ylabel(ax(2), 'error vs 200 \times V_{shunt} (mV)'); xlabel(ax(2), 'load current (A)');
ttl(f, 'Q4.41  Differential current-sense amplifier (gain 200, 0.5 m\Omega shunt): ideal and 1 % resistors');
legend(ax(1), {'matched resistors, 1 V common mode', '1 % mismatch, 1 V common mode', '1 % mismatch, no common mode'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(2), 3, interp1(iL(v{2}), err{2}, 3), sprintf('common-mode error +%.0f mV', interp1(iL(v{2}), err{2}, 2) - interp1(iL(v{3}), err{3}, 2)), 0.06, 0.2, C('red'));
mark(ax(2), 90, err{3}(end - 5), sprintf('gain error %.0f mV at 100 A (-1 %%)', err{3}(end)), -0.04, 0.2, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_41');
end

% =========================================================================
%  Q4.42  Offset budget of the current sensor at 10 A (5 mV across the shunt)
% =========================================================================
function q42(cfg)
vos = [3e-3 80e-6 40e-6 5e-6]; nm = {'a', 'b', 'c', 'd'}; m = newModel('q4_42_sense_offset'); dcInit(m);
for k = 1:4
    s = nm{k};
    add(m, ['Vp' s], lib('V'), 'v0', sprintf('%.9g', 0.005 + vos(k))); gw(m, ['Vp' s ':R1']);
    opa(m, ['U' s], 1e7, 1e6, 3e5, 10.5, 0, 50);
    add(m, ['R1' s], lib('R'), 'R', '100'); add(m, ['R3' s], lib('R'), 'R', '100'); add(m, ['R2' s], lib('R'), 'R', '20000'); add(m, ['R4' s], lib('R'), 'R', '20000');
    gw(m, ['R1' s ':L1']); w(m, ['R1' s ':R1'], ['U' s ':L2']); w(m, ['R2' s ':L1'], ['U' s ':L2']); w(m, ['R2' s ':R1'], ['U' s ':R1']);
    w(m, ['Vp' s ':L1'], ['R3' s ':L1']); w(m, ['R3' s ':R1'], ['U' s ':L1']); w(m, ['R4' s ':L1'], ['U' s ':L1']); gw(m, ['R4' s ':R1']);
    vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, 5e-3, 'MaxStep', '1e-4');
o = sim(m); y = zeros(1, 4); for k = 1:4, x = sig(o, ['vo' nm{k}]); y(k) = x.y(end); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
pe = 100*(y - 1)/1;
fprintf('10 A (5 mV across the shunt) should read 1.000 V; outputs %.4f %.4f %.4f %.4f V; errors %.2f %.2f %.2f %.2f %%\n', y, pe);
[f, ax] = newFig(1, 2.0); names = {'LM358A\newline3 mV', 'LT1006\newline80 \muV', 'LT1077A\newline40 \muV', 'zero-drift\newline5 \muV'};
bar(ax(1), 1:4, abs(pe), 0.55, 'FaceColor', C('blue'), 'EdgeColor', 'none'); set(ax(1), 'XTick', 1:4, 'XTickLabel', names, 'YScale', 'log'); xlim(ax(1), [0.4 4.6]); ylim(ax(1), [0.03 150]);
yline(ax(1), 1, '--', 'Color', C('red'), 'LineWidth', 1.0, 'HandleVisibility', 'off'); text(ax(1), 4.55, 1.25, '1 % target', 'Color', C('red'), 'FontSize', 8, 'HorizontalAlignment', 'right');
ylabel(ax(1), 'error at 10 A (% of reading)');
for k = 1:4, text(ax(1), k, abs(pe(k))*1.5, sprintf('%.2f %%', abs(pe(k))), 'HorizontalAlignment', 'center', 'FontSize', 9, 'Color', C('blue')); end
ttl(f, 'Q4.42  Current sensor at 10 A (5 mV signal, gain 200): error from op-amp offset');
footer(f, m); exportFig(f, cfg, 'q4_42');
end

% =========================================================================
%  Q4.43  Stuck-node tracer: gain 100 with back-to-back Schottky diodes in the feedback
% =========================================================================
function q43(cfg)
T = 1; t = linspace(0, T, 4001)'; vin = 1e-4*10.^(4*t/T); nm = {'a', 'b'};
m = newModel('q4_43_stuck_node'); dcInit(m);
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [t vin], 'V'); vG(m, 'vin', 'Vi:L1');
for k = 1:2
    s = nm{k};
    opa(m, ['U' s], 2e5, 3.5e5, 1.2e5, 1.4, -1.4, 50); add(m, ['R1' s], lib('R'), 'R', '1000'); add(m, ['R2' s], lib('R'), 'R', '100e3');
    w(m, 'Vi:L1', ['R1' s ':L1']); w(m, ['R1' s ':R1'], ['U' s ':L2']); gw(m, ['U' s ':L1']); w(m, ['R2' s ':L1'], ['U' s ':L2']); w(m, ['R2' s ':R1'], ['U' s ':R1']);
    if k == 2
        add(m, 'Da', lib('D'), 'Vf', '0.25', 'Ron', '20', 'Goff', '1e-9'); add(m, 'Db', lib('D'), 'Vf', '0.25', 'Ron', '20', 'Goff', '1e-9');
        w(m, 'Da:L1', 'Ub:L2'); w(m, 'Da:R1', 'Ub:R1'); w(m, 'Db:L1', 'Ub:R1'); w(m, 'Db:R1', 'Ub:L2');
    end
    vG(m, ['vo' s], ['U' s ':R1']);
end
simCfg(m, T, 'MaxStep', '5e-4');
o = sim(m); vi = sig(o, 'vin'); va = sig(o, 'voa'); vb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
dA = 100*abs(va.y)/0.4; dB = 100*abs(vb.y)/0.4; at = @(d, v0) interp1(vi.y, d, v0);
fprintf('meter deflection (full scale 0.4 V): at 100 uV %.1f %.1f %%; 1 mV %.1f %.1f %%; 10 mV %.1f %.1f %%; 100 mV %.1f %.1f %%; 1 V %.1f %.1f %% (no diodes, with diodes)\n', ...
    at(dA, 1e-4), at(dB, 1e-4), at(dA, 1e-3), at(dB, 1e-3), at(dA, 1e-2), at(dB, 1e-2), at(dA, 1e-1), at(dB, 1e-1), at(dA, 1), at(dB, 1));
[f, ax] = newFig(1, 2.1);
semilogx(ax(1), vi.y, dA, 'Color', C('gray')); semilogx(ax(1), vi.y, dB, 'Color', C('blue')); set(ax(1), 'XScale', 'log'); xlim(ax(1), [1e-4 1]); ylim(ax(1), [0 350]);
xlabel(ax(1), 'input voltage (V)'); ylabel(ax(1), 'meter deflection (% of full scale)'); yline(ax(1), 100, ':', 'Color', C('red'), 'HandleVisibility', 'off');
ttl(f, 'Q4.43  Stuck-node tracer (gain 100, full scale 0.4 V): diodes compress large inputs');
legend(ax(1), {'no diodes (pegs far off scale)', 'with 1N5711-type diodes'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 1e-3, at(dB, 1e-3), sprintf('1 mV: %.0f %%', at(dB, 1e-3)), 0.04, 0.2, C('blue'));
mark(ax(1), 1e-1, at(dB, 1e-1), sprintf('100 mV: %.0f %%', at(dB, 1e-1)), -0.04, -0.2, C('blue'));
mark(ax(1), 1, at(dB, 1), sprintf('1 V: %.0f %%', at(dB, 1)), -0.04, -0.28, C('blue'));
footer(f, m); exportFig(f, cfg, 'q4_43');
end

% =========================================================================
%  Q4.44  Integrating suntan monitor: dose = integral of photocurrent, alarm at 5000 nA s
% =========================================================================
function q44(cfg)
m = newModel('q4_44_suntan'); T = 8000;
tp = [0 2000 2000.01 4000 4000.01 T]'; ip = 1e-9*[1 1 0.1 0.1 1 1]';
opa(m, 'U1', 2e5, 1e5, 1e5, 9, 0, 100); add(m, 'C1', lib('C'), 'c', '2e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Ii', lib('CI')); gw(m, 'Ii:L1'); w(m, 'Ii:R2', 'U1:L2'); drive(m, 'ii', 'Ii:R1', [tp ip], 'A'); gw(m, 'U1:L1'); w(m, 'U1:L2', 'C1:L1'); w(m, 'C1:R1', 'U1:R1'); vG(m, 'vint', 'U1:R1');
opa(m, 'U2', 2e5, 1e5, 1e5, 9, 0, 100); add(m, 'Vr', lib('V'), 'v0', '2.5'); gw(m, 'Vr:R1'); w(m, 'Vr:L1', 'U2:L2');
add(m, 'Ra', lib('R'), 'R', '100e3'); add(m, 'Rf', lib('R'), 'R', '10e6');
w(m, 'U1:R1', 'Ra:L1'); w(m, 'Ra:R1', 'U2:L1'); w(m, 'U2:R1', 'Rf:L1'); w(m, 'Rf:R1', 'U2:L1'); vG(m, 'valarm', 'U2:R1');
simCfg(m, T, 'MaxStep', '5');
o = sim(m); vi = sig(o, 'vint'); va = sig(o, 'valarm');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ta = va.t(find(va.y > 4.5, 1)); vint_end = vi.y(end); sl = (interp1(vi.t, vi.y, 1500) - interp1(vi.t, vi.y, 500))/1000;
fprintf('slope in full sun %.3f mV/s; slope in haze %.4f mV/s; alarm at %.0f s (integrator %.3f V); integrator at 2000 s %.3f V, at 4000 s %.3f V\n', 1e3*sl, 1e3*(interp1(vi.t, vi.y, 3500) - interp1(vi.t, vi.y, 2500))/1000, ta, interp1(vi.t, vi.y, ta), interp1(vi.t, vi.y, 2000), interp1(vi.t, vi.y, 4000));
[f, ax] = newFig(3, [0.8 1.0 0.8]);
plot(ax(1), tp, 1e9*ip, 'Color', C('dark')); xlim(ax(1), [0 T]); ylim(ax(1), [0 1.3]); ylabel(ax(1), 'photocurrent (nA)');
plot(ax(2), vi.t, vi.y, 'Color', C('blue')); xlim(ax(2), [0 T]); ylim(ax(2), [-0.2 4.2]); ylabel(ax(2), 'integrator output (V)'); yline(ax(2), 2.5, ':', 'Color', C('red'), 'HandleVisibility', 'off');
plot(ax(3), va.t, va.y, 'Color', C('red')); xlim(ax(3), [0 T]); ylim(ax(3), [-1 10]); ylabel(ax(3), 'alarm output (V)'); xlabel(ax(3), 'time (s)');
ttl(f, 'Q4.44  Suntan monitor: 2 \muF integrator, 1 nA = 0.5 mV/s, Schmitt trigger at 2.5 V');
mark(ax(2), 1000, interp1(vi.t, vi.y, 1000), sprintf('%.2f mV/s in full sun', 1e3*sl), 0.04, 0.2, C('blue'));
mark(ax(2), 3000, interp1(vi.t, vi.y, 3000), 'slope 10 times smaller in haze', 0.04, 0.2, C('blue'));
mark(ax(3), ta, 9, sprintf('alarm at %.0f s', ta), -0.04, -0.2, C('red'));
footer(f, m); exportFig(f, cfg, 'q4_44');
end

% =========================================================================
%  Q4.45  General-purpose lab amplifier: gains 0, 20, 40 dB, f_T = 16 MHz
% =========================================================================
function q45(cfg)
G = [1 10 100]; m = newModel('q4_45_lab_amp');
add(m, 'VS', lib('CV')); gw(m, 'VS:R2'); drive(m, 'vs', 'VS:R1', [0 0; 1 0], 'V'); vG(m, 'vi', 'VS:L1'); tags = cell(1, 3);
for k = 1:3
    s = sprintf('%d', k); tags{k} = ['vo' s];
    opa(m, ['U' s], 1e6, 16e6, 55e6, 13.4, -13.4, 10); add(m, ['R1' s], lib('R'), 'R', '1000'); add(m, ['R2' s], lib('R'), 'R', sprintf('%g', max((G(k) - 1)*1000, 1e-3)));
    w(m, 'VS:L1', ['U' s ':L1']); w(m, ['U' s ':R1'], ['R2' s ':R1']); w(m, ['R2' s ':L1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['R1' s ':L1']); gw(m, ['R1' s ':R1']); vG(m, tags{k}, ['U' s ':R1']);
end
dcInit(m); simCfg(m, 1e-3, 'MaxStep', '1e-7');
fq = logspace(3, 7.25, 18);
[Gm, ~] = acsw(m, fq, tags, 14, 0.001);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
gdb = 20*log10(Gm); g100 = interp1(log10(fq), gdb', 5)';
fprintf('gain at 1 kHz %.2f %.2f %.2f dB; at 100 kHz %.2f %.2f %.2f dB (ideal 0, 20, 40); full-power slew need at 100 kHz and 15 V pk: %.1f V/us\n', gdb(:, 1), g100, 2*pi*1e5*15/1e6);
[f, ax] = newFig(1, 2.1); cols = {C('blue'), C('green'), C('red')};
for k = 1:3, semilogx(ax(1), fq, gdb(k, :), 'o-', 'Color', cols{k}, 'MarkerSize', 3); end
set(ax(1), 'XScale', 'log'); xlim(ax(1), [1e3 2e7]); ylim(ax(1), [-8 46]); xlabel(ax(1), 'frequency (Hz)'); ylabel(ax(1), 'closed-loop gain (dB)'); xline(ax(1), 1e5, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
ttl(f, 'Q4.45  Lab amplifier gains of 0, 20, 40 dB with an f_T = 16 MHz op-amp');
legend(ax(1), {'gain 1 (0 dB)', 'gain 10 (20 dB)', 'gain 100 (40 dB)'}, 'Location', 'southwest', 'Box', 'off');
dys = [-0.12 -0.14 0.1]; for k = 1:3, mark(ax(1), 1e5, g100(k), sprintf('%.2f dB at 100 kHz', g100(k)), 0.08, dys(k), cols{k}); end
footer(f, m); exportFig(f, cfg, 'q4_45');
end

% =========================================================================
%  helpers for T4.10: phase margin from an analytic loop gain, overshoot of a step response
% =========================================================================
function pm = pmg(Lf)
f = logspace(2, 8, 80001)'; L = Lf(f); i = find(abs(L) < 1, 1); ph = unwrap(angle(L)); pm = 180 + ph(i)*180/pi;
end
function [os, yf] = ovs(t, y, t0)
yf = mean(y(end - round(0.05*numel(y)):end)); os = 100*(max(y(t > t0)) - yf)/yf;
end
function stepFollower(m, s, f2, Av, fT, G)
% non-inverting amplifier of gain G with output pole f2 (Rout 1 k and CL)
opa(m, ['U' s], Av, fT, 1e9, 13.4, -13.4, 1000);
add(m, ['CL' s], lib('C'), 'c', sprintf('%.6g', 1/(2*pi*1000*f2)), 'c_unit', 'F'); gw(m, ['CL' s ':R1']); w(m, ['U' s ':R1'], ['CL' s ':L1']);
w(m, 'Vi:L1', ['U' s ':L1']);
if G == 1
    w(m, ['U' s ':R1'], ['U' s ':L2']);
else
    add(m, ['Ra' s], lib('R'), 'R', '1000'); add(m, ['Rb' s], lib('R'), 'R', sprintf('%.6g', (G - 1)*1000));
    w(m, ['U' s ':R1'], ['Rb' s ':R1']); w(m, ['Rb' s ':L1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['Ra' s ':L1']); gw(m, ['Ra' s ':R1']);
end
vG(m, ['vo' s], ['U' s ':R1']);
end
function m = srcModel(name, drv, unitAmp)
m = newModel(name); add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vs', 'Vi:R1', drv, 'V'); vG(m, 'vi', 'Vi:L1');
end

% =========================================================================
%  Q4.46  Stability criterion: follower with a second pole at 3 MHz, 1 MHz, 400 kHz
% =========================================================================
function q46(cfg)
f2 = [3e6 1e6 4e5]; Av = 1e5; fT = 1e6; f1 = fT/Av; nm = {'a', 'b', 'c'}; amp = 0.1;
t = [0 1e-6 1e-6 + 1e-9 30e-6]'; y = amp*[0 0 1 1]';
m = srcModel('q4_46_phase_margin', [t y]);
for k = 1:3, stepFollower(m, nm{k}, f2(k), Av, fT, 1); end
dcInit(m); simCfg(m, 30e-6, 'MaxStep', '5e-9');
o = sim(m); v = {sig(o, 'voa'), sig(o, 'vob'), sig(o, 'voc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
os = zeros(1, 3); pm = zeros(1, 3); tp = zeros(1, 3);
for k = 1:3
    os(k) = ovs(v{k}.t, v{k}.y, 1e-6); pm(k) = pmg(@(f) Av./(1 + 1j*f/f1)./(1 + 1j*f/f2(k)));
    [~, i] = max(v{k}.y); tp(k) = (v{k}.t(i) - 1e-6)*1e6;
end
m2 = srcModel('q4_46_phase_margin_ac', [0 0; 1 0]);
for k = 1:3, stepFollower(m2, nm{k}, f2(k), Av, fT, 1); end
dcInit(m2); simCfg(m2, 1e-3, 'MaxStep', '1e-6');
fq = [1e5 2e5 3e5 4e5 5e5 6e5 8e5 1e6 1.3e6 1.7e6 2.2e6 3e6 4e6];
[Gm, ~] = acsw(m2, fq, {'voa', 'vob', 'voc'}, 14, 0.01);
save_system(m2, fullfile(cfg.models, [m2 '.slx'])); close_system(m2, 0);
gdb = 20*log10(Gm); pk = max(gdb, [], 2)';
fprintf('phase margin %.0f %.0f %.0f deg; step overshoot %.1f %.1f %.1f %%; closed-loop peaking %.1f %.1f %.1f dB\n', pm, os, pk);
[f, ax] = newFig(2, [1.0 1.0]); cols = {C('blue'), C('orange'), C('red')};
for k = 1:3, plot(ax(1), (v{k}.t - 1e-6)*1e6, v{k}.y/amp, 'Color', cols{k}); end
xlim(ax(1), [-1 8]); ylim(ax(1), [-0.1 1.9]); xlabel(ax(1), 'time after the step (\mus)'); ylabel(ax(1), 'follower output / input step');
for k = 1:3, semilogx(ax(2), fq, gdb(k, :), 'o-', 'Color', cols{k}, 'MarkerSize', 3); end
set(ax(2), 'XScale', 'log'); xlim(ax(2), [1e5 4e6]); ylim(ax(2), [-8 14]); xlabel(ax(2), 'frequency (Hz)'); ylabel(ax(2), 'closed-loop gain (dB)');
ttl(f, 'Q4.46  Unity-gain follower with a 1 MHz crossover: second pole at 3 MHz, 1 MHz and 400 kHz');
legend(ax(1), {sprintf('f_2 = 3 MHz: PM %.0f°, overshoot %.1f %%', pm(1), os(1)), sprintf('f_2 = 1 MHz: PM %.0f°, overshoot %.0f %%', pm(2), os(2)), sprintf('f_2 = 400 kHz: PM %.0f°, overshoot %.0f %%', pm(3), os(3))}, 'Location', 'northeast', 'Box', 'off');
[~, i] = max(gdb(3, :)); mark(ax(2), fq(i), gdb(3, i), sprintf('+%.1f dB peak', gdb(3, i)), -0.25, 0.28, cols{3});
[~, i] = max(gdb(2, :)); mark(ax(2), fq(i), gdb(2, i), sprintf('+%.1f dB peak', gdb(2, i)), 0.05, 0.3, cols{2});
footer(f, m); exportFig(f, cfg, 'q4_46');
end

% =========================================================================
%  Q4.47  Dominant-pole compensation: unity-gain compensated (fT 1 MHz) versus decompensated (fT 5 MHz)
% =========================================================================
function q47(cfg)
fT = [1e6 5e6]; Av = 1e5; f2 = 3e6; nm = {'a', 'b'}; amp = 0.1;
t = [0 1e-6 1e-6 + 1e-9 20e-6]'; y = amp*[0 0 1 1]';
m = srcModel('q4_47_decompensated', [t y]);
for k = 1:2, stepFollower(m, nm{k}, f2, Av, fT(k), 1); end
dcInit(m); simCfg(m, 20e-6, 'MaxStep', '5e-9');
o = sim(m); v = {sig(o, 'voa'), sig(o, 'vob')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
os = zeros(1, 2); pm1 = zeros(1, 2); pm10 = zeros(1, 2);
for k = 1:2
    os(k) = ovs(v{k}.t, v{k}.y, 1e-6);
    pm1(k) = pmg(@(f) Av./(1 + 1j*f/(fT(k)/Av))./(1 + 1j*f/f2)); pm10(k) = pmg(@(f) 0.1*Av./(1 + 1j*f/(fT(k)/Av))./(1 + 1j*f/f2));
end
m2 = srcModel('q4_47_decompensated_ac', [0 0; 1 0]);
for k = 1:2, stepFollower(m2, nm{k}, f2, Av, fT(k), 10); end
dcInit(m2); simCfg(m2, 1e-3, 'MaxStep', '1e-6');
fq = logspace(4.3, 6.7, 17); [Gm, ~] = acsw(m2, fq, {'voa', 'vob'}, 14, 0.01);
save_system(m2, fullfile(cfg.models, [m2 '.slx'])); close_system(m2, 0);
gdb = 20*log10(Gm); f3 = zeros(1, 2);
for k = 1:2, d = gdb(k, :) - 20; i = find(d < -3, 1); f3(k) = 10^interp1(d([i-1 i]), log10(fq([i-1 i])), -3); end
fprintf('follower: PM %.0f %.0f deg, overshoot %.1f %.1f %%; gain of 10: PM %.0f %.0f deg, -3 dB at %.0f %.0f kHz\n', pm1, os, pm10, f3/1e3);
[f, ax] = newFig(2, [1.0 1.0]); cols = {C('blue'), C('red')};
for k = 1:2, plot(ax(1), (v{k}.t - 1e-6)*1e6, v{k}.y/amp, 'Color', cols{k}); end
xlim(ax(1), [-1 12]); ylim(ax(1), [-0.1 1.7]); xlabel(ax(1), 'time after the step (\mus)'); ylabel(ax(1), 'follower output / input step');
for k = 1:2, semilogx(ax(2), fq, gdb(k, :), 'o-', 'Color', cols{k}, 'MarkerSize', 3); end
set(ax(2), 'XScale', 'log'); xlim(ax(2), [2e4 5e6]); ylim(ax(2), [-6 26]); xlabel(ax(2), 'frequency (Hz)'); ylabel(ax(2), 'closed-loop gain, G = 10 (dB)'); yline(ax(2), 17, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
ttl(f, 'Q4.47  Same second pole (3 MHz): compensated for G = 1 (f_T 1 MHz) versus decompensated (f_T 5 MHz)');
legend(ax(1), {sprintf('compensated, G = 1: PM %.0f°', pm1(1)), sprintf('decompensated, G = 1: PM %.0f°', pm1(2))}, 'Location', 'northeast', 'Box', 'off');
[~, i] = max(v{2}.y); mark(ax(1), (v{2}.t(i) - 1e-6)*1e6, v{2}.y(i)/amp, sprintf('%.0f %% overshoot', os(2)), 0.15, 0.0, cols{2});
legend(ax(2), {sprintf('compensated: -3 dB at %.0f kHz', f3(1)/1e3), sprintf('decompensated: -3 dB at %.0f kHz', f3(2)/1e3)}, 'Location', 'southwest', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q4_47');
end

% =========================================================================
%  Q4.48  Low closed-loop gain is harder to stabilise: G = 1, 2, 5, 10 with the same op-amp
% =========================================================================
function q48(cfg)
G = [1 2 5 10]; Av = 1e5; fT = 1e6; f1 = fT/Av; f2 = 4e5; nm = {'a', 'b', 'c', 'd'}; vout = 0.5;
t = [0 1e-6 1e-6 + 1e-9 25e-6]'; 
m = newModel('q4_48_gain_stability'); drvs = cell(1, 4);
for k = 1:4
    s = nm{k}; add(m, ['Vi' s], lib('CV')); gw(m, ['Vi' s ':R2']); drive(m, ['vs' s], ['Vi' s ':R1'], [t vout/G(k)*[0 0 1 1]'], 'V');
    opa(m, ['U' s], Av, fT, 1e9, 13.4, -13.4, 1000); add(m, ['CL' s], lib('C'), 'c', sprintf('%.6g', 1/(2*pi*1000*f2)), 'c_unit', 'F'); gw(m, ['CL' s ':R1']); w(m, ['U' s ':R1'], ['CL' s ':L1']);
    w(m, ['Vi' s ':L1'], ['U' s ':L1']);
    if G(k) == 1
        w(m, ['U' s ':R1'], ['U' s ':L2']);
    else
        add(m, ['Ra' s], lib('R'), 'R', '1000'); add(m, ['Rb' s], lib('R'), 'R', sprintf('%.6g', (G(k) - 1)*1000));
        w(m, ['U' s ':R1'], ['Rb' s ':R1']); w(m, ['Rb' s ':L1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['Ra' s ':L1']); gw(m, ['Ra' s ':R1']);
    end
    vG(m, ['vo' s], ['U' s ':R1']);
end
dcInit(m); simCfg(m, 25e-6, 'MaxStep', '5e-9');
o = sim(m); v = cell(1, 4); for k = 1:4, v{k} = sig(o, ['vo' nm{k}]); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
os = zeros(1, 4); pm = zeros(1, 4); fc = zeros(1, 4);
for k = 1:4
    os(k) = ovs(v{k}.t, v{k}.y, 1e-6); pm(k) = pmg(@(f) Av/G(k)./(1 + 1j*f/f1)./(1 + 1j*f/f2));
    ff = logspace(2, 8, 80001)'; L = Av/G(k)./sqrt(1 + (ff/f1).^2)./sqrt(1 + (ff/f2).^2); fc(k) = ff(find(L < 1, 1));
end
fprintf('G = 1/2/5/10: crossover %.0f %.0f %.0f %.0f kHz; PM %.0f %.0f %.0f %.0f deg; step overshoot %.1f %.1f %.1f %.1f %%\n', fc/1e3, pm, os);
[f, ax] = newFig(1, 2.1); cols = {C('red'), C('orange'), C('green'), C('blue')};
for k = 1:4, plot(ax(1), (v{k}.t - 1e-6)*1e6, v{k}.y/vout, 'Color', cols{k}); end
xlim(ax(1), [-1 16]); ylim(ax(1), [-0.1 1.8]); xlabel(ax(1), 'time after the step (\mus)'); ylabel(ax(1), 'output / final value');
ttl(f, 'Q4.48  Same op-amp (f_T 1 MHz, second pole 400 kHz): step response for closed-loop gains of 1, 2, 5, 10');
lg = arrayfun(@(k) sprintf('G = %d: PM %.0f°, overshoot %.0f %%', G(k), pm(k), os(k)), 1:4, 'UniformOutput', false);
legend(ax(1), lg, 'Location', 'northeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q4_48');
end

% =========================================================================
%  Q4.49  A small capacitor across the feedback resistor: 91 k / 10 k, input capacitance 20 pF
% =========================================================================
function q49(cfg)
R2 = 91e3; R1 = 10e3; Cin = 20e-12; C1 = [0 1.5e-12 3e-12]; Av = 1e5; fT = 10e6; f1 = fT/Av; nm = {'a', 'b', 'c'}; amp = 0.05;
t = [0 0.5e-6 0.5e-6 + 1e-9 6e-6]'; y = amp*[0 0 1 1]';
m = srcModel('q4_49_feedback_capacitor', [t y]);
for k = 1:3
    s = nm{k}; opa(m, ['U' s], Av, fT, 1e9, 13.4, -13.4, 10); w(m, 'Vi:L1', ['U' s ':L1']);
    add(m, ['Ra' s], lib('R'), 'R', '10000'); add(m, ['Rb' s], lib('R'), 'R', '91000');
    w(m, ['U' s ':R1'], ['Rb' s ':R1']); w(m, ['Rb' s ':L1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['Ra' s ':L1']); gw(m, ['Ra' s ':R1']);
    add(m, ['Cn' s], lib('C'), 'c', '20e-12', 'c_unit', 'F'); w(m, ['U' s ':L2'], ['Cn' s ':L1']); gw(m, ['Cn' s ':R1']);
    if C1(k) > 0, add(m, ['Cf' s], lib('C'), 'c', sprintf('%.6g', C1(k)), 'c_unit', 'F'); w(m, ['Cf' s ':L1'], ['U' s ':L2']); w(m, ['Cf' s ':R1'], ['U' s ':R1']); end
    vG(m, ['vo' s], ['U' s ':R1']);
end
dcInit(m); simCfg(m, 6e-6, 'MaxStep', '2e-9');
o = sim(m); v = {sig(o, 'voa'), sig(o, 'vob'), sig(o, 'voc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
os = zeros(1, 3); pm = zeros(1, 3);
for k = 1:3
    os(k) = ovs(v{k}.t, v{k}.y, 0.5e-6);
    pm(k) = pmg(@(f) Av./(1 + 1j*f/f1).*(R1/(R1 + R2)).*(1 + 1j*2*pi*f*R2*C1(k))./(1 + 1j*2*pi*f*(R1*R2/(R1 + R2))*(Cin + C1(k))));
end
fprintf('no C: PM %.0f deg, overshoot %.1f %%; 1.5 pF: PM %.0f deg, %.1f %%; 3 pF: PM %.0f deg, %.1f %%; final value %.3f V (ideal %.3f)\n', pm(1), os(1), pm(2), os(2), pm(3), os(3), mean(v{1}.y(end-200:end)), amp*(1 + R2/R1));
[f, ax] = newFig(1, 2.1); cols = {C('red'), C('orange'), C('blue')};
for k = 1:3, plot(ax(1), (v{k}.t - 0.5e-6)*1e6, v{k}.y/(amp*(1 + R2/R1)), 'Color', cols{k}); end
xlim(ax(1), [-0.5 4]); ylim(ax(1), [-0.1 1.7]); xlabel(ax(1), 'time after the step (\mus)'); ylabel(ax(1), 'output / final value');
ttl(f, 'Q4.49  Gain 10.1 (91 k / 10 k), 20 pF at the inverting input: feedback capacitor of 0, 1.5, 3 pF');
legend(ax(1), arrayfun(@(k) sprintf('C_1 = %.1f pF: PM %.0f°, overshoot %.0f %%', C1(k)*1e12, pm(k), os(k)), 1:3, 'UniformOutput', false), 'Location', 'southeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q4_49');
end

% =========================================================================
%  Q4.50  Differentiator: stabilising resistor R1 (C 10 nF, Rf 10 k, R1 about 0 or 1 k)
% =========================================================================
function q50(cfg)
R1 = [1 1000]; Rf = 1e4; Cd = 10e-9; Av = 1e5; fT = 1e6; f1 = fT/Av; nm = {'a', 'b'};
tp = [0 0.2e-3 1.2e-3 1.6e-3]'; yp = [0 0 0.5 0.5]';
m = newModel('q4_50_differentiator'); add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [tp yp], 'V'); vG(m, 'vin', 'Vi:L1');
for k = 1:2
    s = nm{k}; opa(m, ['U' s], Av, fT, 1e9, 13.4, -13.4, 50); add(m, ['C' s], lib('C'), 'c', '10e-9', 'c_unit', 'F'); add(m, ['R1' s], lib('R'), 'R', sprintf('%.6g', R1(k))); add(m, ['Rf' s], lib('R'), 'R', '10000');
    w(m, 'Vi:L1', ['C' s ':L1']); w(m, ['C' s ':R1'], ['R1' s ':L1']); w(m, ['R1' s ':R1'], ['U' s ':L2']); gw(m, ['U' s ':L1']);
    w(m, ['Rf' s ':L1'], ['U' s ':L2']); w(m, ['Rf' s ':R1'], ['U' s ':R1']); vG(m, ['vo' s], ['U' s ':R1']);
end
dcInit(m); simCfg(m, 1.6e-3, 'MaxStep', '2e-7');
o = sim(m); v = {sig(o, 'voa'), sig(o, 'vob')}; vi = sig(o, 'vin');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
pm = zeros(1, 2);
for k = 1:2, pm(k) = pmg(@(f) Av./(1 + 1j*f/f1).*(1 + 1j*2*pi*f*R1(k)*Cd)./(1 + 1j*2*pi*f*(R1(k) + Rf)*Cd)); end
plat = interp1(v{2}.t, v{2}.y, 0.9e-3); ring = [max(abs(v{1}.y(v{1}.t > 0.2e-3 & v{1}.t < 0.3e-3) + 0.05)) max(abs(v{2}.y(v{2}.t > 0.2e-3 & v{2}.t < 0.3e-3) + 0.05))];
late = max(abs(v{1}.y(v{1}.t > 0.6e-3 & v{1}.t < 1.0e-3) + 0.05));
w1 = v{1}.t > 0.2e-3 & v{1}.t < 0.5e-3; tt = v{1}.t(w1); yy = v{1}.y(w1) + 0.05; zc = tt(find(yy(1:end-1).*yy(2:end) < 0)); fr = (numel(zc) - 1)/(2*(zc(end) - zc(1)));
fprintf(['R1 about 0: first extreme %.1f mV (plateau -50), ringing at %.1f kHz, amplitude %.1f mV at 0.45-0.5 ms; R1 = 1 k: largest deviation from -50 mV after the edge %.2f mV' char(10)], 1e3*min(v{1}.y(v{1}.t > 0.2e-3 & v{1}.t < 0.25e-3)), fr/1e3, 1e3*max(abs(v{1}.y(v{1}.t > 0.45e-3 & v{1}.t < 0.5e-3) + 0.05)), 1e3*max(abs(v{2}.y(v{2}.t > 0.25e-3 & v{2}.t < 1.0e-3) + 0.05)));
fprintf('PM %.1f %.1f deg; ideal plateau -0.050 V, with R1 = 1 k %.4f V; ringing amplitude right after the ramp starts %.3f %.3f V; without R1 still %.3f V at 0.6-1.0 ms\n', pm, plat, ring, late);
[f, ax] = newFig(2, [0.7 1.2]); cols = {C('red'), C('blue')};
plot(ax(1), vi.t*1e3, vi.y, 'Color', C('dark')); xlim(ax(1), [0 1.6]); ylim(ax(1), [-0.1 0.6]); ylabel(ax(1), 'input ramp (V)');
for k = 1:2, plot(ax(2), v{k}.t*1e3, v{k}.y*1e3, 'Color', cols{k}); end
xlim(ax(2), [0 1.6]); ylim(ax(2), [-500 400]); xlabel(ax(2), 'time (ms)'); ylabel(ax(2), 'differentiator output (mV)'); yline(ax(2), -50, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
ttl(f, 'Q4.50  Differentiator R_f C = 100 \mus on a 500 V/s ramp: stabilising resistor R_1 about 0 versus 1 k');
legend(ax(2), {sprintf('R_1 = 1 \\Omega (about 0): PM %.0f°', pm(1)), sprintf('R_1 = 1 k\\Omega: PM %.0f°', pm(2))}, 'Location', 'southeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q4_50');
end

% ---- end of questions (new questions are inserted above this line) ----

% =========================================================================
%  Chapter 3/4 helpers: Simscape Electrical semiconductor and IC blocks
%  MOSFET / JFET / IGBT ports: L1 = gate, R1 = drain (collector), R2 = source (emitter)
%  Op-amp ports: L1 = +in, L2 = -in, R1 = output (referenced to ground)
% =========================================================================
function p = ee(key)
S = sprintf('ee_lib/Semiconductors &\nConverters/'); I = 'ee_lib/Integrated Circuits/';
switch key
    case 'NMOS', p = [S 'N-Channel MOSFET'];
    case 'PMOS', p = [S 'P-Channel MOSFET'];
    case 'NJFET', p = [S 'N-Channel JFET'];
    case 'PJFET', p = [S 'P-Channel JFET'];
    case 'NPN', p = [S sprintf('NPN Bipolar\nTransistor')];
    case 'PNP', p = [S sprintf('PNP Bipolar\nTransistor')];
    case 'IGBT', p = [S 'N-Channel IGBT'];
    case 'OA', p = [I 'Band-Limited Op-Amp'];
    case 'OAF', p = [I 'Finite-Gain Op-Amp'];
    case 'CMP', p = [I 'Comparator'];
end
end

function gw(m, p)
% Wire port p to the model's GND block with a straight (non-autorouted) line:
% autorouted lines to the shared GND block can join the wrong net.
add_line(m, port(m, p), port(m, 'GND:L1'), 'autorouting', 'off');
end

function vG(m, tag, a)
% Voltage of port a with respect to ground.
add(m, ['VS_' tag], lib('VS'));
w(m, ['VS_' tag ':L1'], a); gw(m, ['VS_' tag ':R2']);
ps2sl(m, tag, ['VS_' tag ':R1'], 'V');
end

function [G, P] = acsw(m, fq, tags, ncyc, amp)
% ac_sweep with a chosen source amplitude (small-signal sweeps of amplifiers)
hws = get_param(m, 'ModelWorkspace');
G = zeros(numel(tags), numel(fq)); P = G;
for k = 1:numel(fq)
    f0 = fq(k); T = ncyc/f0;
    t = linspace(0, T, ncyc*200 + 1)';
    assignin(hws, 'u_vs', [t amp*sin(2*pi*f0*t)]);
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

function simCfg(m, stop, varargin)
% Same solver settings as setSim, but without Simulink.BlockDiagram.arrangeSystem:
% in R2026b the automatic layout can break physical lines that branch at one port.
set_param(m, 'StopTime', sprintf('%.12g', stop), 'Solver', 'ode23t', 'RelTol', '1e-6', ...
    'AbsTol', 'auto', 'ReturnWorkspaceOutputs', 'on', 'SimscapeLogType', 'none', varargin{:});
end

function dcInit(m)
% start the simulation from the DC operating point (no initial-condition transient)
set_param([m '/Solver'], 'DoDC', 'on');
end

function s = cut(s, z)
% keep the samples where z is true (drops the initial-condition transient of a sweep)
s.t = s.t(z); s.y = s.y(z);
end

function y = yat(x, y, x0)
% interp1 on a sweep whose x samples may repeat
[x, iu] = unique(x); y = interp1(x, y(iu), x0);
end

function jfet(m, name, idss, vp, lam)
% Equation-parameterized n-JFET: I_D = Beta (V_GS - Vt0)^2 (1 + lam V_DS), so I_DSS = Beta*Vp^2.
if nargin < 5, lam = 0; end
add(m, name, ee('NJFET'), 'parameterization', 'ee.enum.semiconductors.paramJFET.equationParameters', ...
    'Beta', sprintf('%.6g', idss/vp^2), 'Vt0', sprintf('%.6g', vp), 'Lchannel', sprintf('%.6g', lam), 'IS', '1e-14');
end

function cmosInv(m, name, beta, inp, vdd, vth)
% CMOS inverter: n-FET [name 'N'] and p-FET [name 'P'], supply current logged as ['idd' name].
% Output node = [name 'N:R1'].
if nargin < 6, vth = 1; end
fet(m, [name 'N'], 'NMOS', beta, vth, 'C_iss', '5', 'C_rss', '1');
fet(m, [name 'P'], 'PMOS', beta, -vth, 'C_iss', '5', 'C_rss', '1');
w(m, inp, [name 'N:L1']); w(m, inp, [name 'P:L1']); gw(m, [name 'N:R2']);
iMeas(m, ['idd' name], vdd, [name 'P:R2']); w(m, [name 'P:R1'], [name 'N:R1']);
end

function pwrFet(m, name, key, rds, vth)
% Datasheet-parameterized power MOSFET: Rds(on) at 10 V / 20 A, C_iss 2 nF, C_rss 200 pF.
add(m, name, ee(key), 'parameterization', 'ee.enum.mosfet.parameterization.datasheet', 'Rds', rds, 'Id', '20', ...
    'Vgs', '10', 'Vth', vth, 'RD', '0.001', 'C_iss', '2000', 'C_rss', '200');
end

function opa(m, name, A, gbw, sr, vmax, vmin, rout)
% Band-Limited Op-Amp: DC gain A, gain-bandwidth gbw (Hz), slew sr (V/s), output limits, output resistance.
if nargin < 8, rout = 10; end
add(m, name, ee('OA'), 'A', sprintf('%.6g', A), 'f', sprintf('%.6g', gbw/A), 'Vdotmax', sprintf('%.6g', sr), ...
    'Vmax', sprintf('%.6g', vmax), 'Vmin', sprintf('%.6g', vmin), 'Rout', sprintf('%.6g', rout), 'Rin', '1e12', 'V0', sprintf('%.6g', max(0, vmin)));
end

function fet(m, name, key, beta, vth, varargin)
% Equation-parameterized MOSFET: saturation ID = (Beta/2)(VGS - Vth)^2, i.e. k = Beta/2.
add(m, name, ee(key), 'parameterization', 'ee.enum.mosfet.parameterization.equation', ...
    'Beta', num2str(beta), 'Vth', num2str(vth), varargin{:});
end

% =========================================================================
%  Helpers copied verbatim from make_waveforms.m (local functions cannot be shared)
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
