function make_waveforms_ch14(qs)
%MAKE_WAVEFORMS_CH13 Build the Simscape models for Chapter 14,
% simulate them and export annotated waveform plots (part 6 of each question).
%
%   make_waveforms_ch14          % all questions
%   make_waveforms_ch14([2 9])   % only Q14.2 and Q14.9
%
% Models are saved to simulations/models/q14_K_*.slx, plots to diagrams/waveforms/q14_K.png.

if nargin < 1, qs = 1:40; end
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
       @q41, @q42, @q43, @q44, @q45, @q46, @q47, @q48, @q49, @q50, @q51, @q52, @q53, @q54, @q55};
for q = qs
    fprintf('\n===== Question 14.%d =====\n', q);
    try
        fns{q}(cfg);
    catch e
        fprintf(2, 'Q14.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

% =========================================================================
%  Chapter-14 helpers: CMOS push-pull output (two switches + output resistance), transmission line
% =========================================================================
function cmos_out(m, tag, node, tu_hi, tu_en, Rout, Vdd)
% tu_hi: 1 = drive high, 0 = drive low (when enabled); tu_en: 1 = enabled (omit [] = always enabled)
add(m, ['Vdd' tag], lib('V'), 'v0', num2str(Vdd)); w(m, ['Vdd' tag ':R1'], 'GND:L1');
add(m, ['Sp' tag], lib('SW'), 'R_closed', num2str(Rout), 'G_open', '1e-9'); add(m, ['Sn' tag], lib('SW'), 'R_closed', num2str(Rout), 'G_open', '1e-9');
iMeas(m, ['idd' tag], ['Vdd' tag ':L1'], ['Sp' tag ':L1']);
w(m, ['Sp' tag ':R2'], node); w(m, ['Sn' tag ':L1'], node); w(m, ['Sn' tag ':R2'], 'GND:L1');
if isempty(tu_en)
    drive(m, ['h' tag], ['Sp' tag ':R1'], tu_hi, '1'); drive(m, ['l' tag], ['Sn' tag ':R1'], [tu_hi(:, 1) 1 - tu_hi(:, 2)], '1');
else
    t = unique([tu_hi(:, 1); tu_en(:, 1)]); hi = interp1(tu_hi(:, 1), tu_hi(:, 2), t, 'previous', 'extrap'); en = interp1(tu_en(:, 1), tu_en(:, 2), t, 'previous', 'extrap');
    drive(m, ['h' tag], ['Sp' tag ':R1'], [t hi.*en], '1'); drive(m, ['l' tag], ['Sn' tag ':R1'], [t (1 - hi).*en], '1');
end
end

function tl(m, name, a, b, Z0, td_ns)
% lossless delay line between node a and node b (both referenced to GND)
add(m, name, 'ee_lib/Passive/Lines/Transmission Line', 'Z0_delay_based', num2str(Z0), 'TD', num2str(td_ns));
w(m, a, [name ':L1']); w(m, [name ':L2'], 'GND:L1'); w(m, [name ':R1'], b); w(m, [name ':R2'], 'GND:L1');
end

function tu = steps(tv, e)
% piecewise-constant table from [t value] rows with edge time e
if nargin < 2, e = 1e-9; end
tu = [tv(1, 1) tv(1, 2)];
for k = 2:size(tv, 1), tu = [tu; tv(k, 1) tu(end, 2); tv(k, 1) + e tv(k, 2)]; end %#ok<AGROW>
end

% =========================================================================
%  Q14.1  Memory read on a 20 MHz bus: 70 ns access time, 60 pF data line, with and without a wait state
% =========================================================================
function q1(cfg)
m = newModel('q14_1_bus_read_timing'); T = 160e-9;
add(m, 'Cb', lib('C'), 'c', '60e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Rk', lib('R'), 'R', '100e3'); w(m, 'Cb:R1', 'GND:L1'); w(m, 'Cb:L1', 'Rk:L1'); w(m, 'Rk:R1', 'GND:L1');
cmos_out(m, 'm', 'Cb:L1', steps([0 0; 70e-9 1], 2e-9), [], 30, 3.3);
vMeas(m, 'd', 'Cb:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-10');
o = sim(m); d = sig(o, 'd');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t20 = d.t(find(d.y > 2.0, 1)); tvalid = d.t(find(d.y > 0.9*3.3, 1));
fprintf('data crosses VIH 2.0 V at %.1f ns, 90%% at %.1f ns; latch at 50 ns sees %.2f V; with one wait state latch at 100 ns sees %.2f V (setup margin %.1f ns)\n', ...
    1e9*t20, 1e9*tvalid, interp1(d.t, d.y, 50e-9 - 5e-9), interp1(d.t, d.y, 100e-9 - 5e-9), 1e9*(100e-9 - 5e-9 - t20));
[f, ax] = newFig(1, 1.6);
plot(ax, d.t*1e9, d.y, 'Color', C('blue'));
for k = 0:3, xline(ax, k*50, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); end
patch(ax, [45 50 50 45], [-0.2 -0.2 3.7 3.7], C('red'), 'FaceAlpha', 0.08, 'EdgeColor', 'none'); patch(ax, [95 100 100 95], [-0.2 -0.2 3.7 3.7], C('green'), 'FaceAlpha', 0.1, 'EdgeColor', 'none');
yline(ax, 2.0, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax, 2, 2.15, 'V_{IH} = 2.0 V', 'Color', C('gray'), 'FontSize', 8);
xlim(ax, [0 160]); ylim(ax, [-0.2 3.7]); ylabel(ax, 'data line (V)'); xlabel(ax, 'time (ns) after the address is valid; 20 MHz clock edges every 50 ns (dotted)');
ttl(f, 'Q14.1  70 ns memory on a 20 MHz bus (30 \Omega driver, 60 pF data line): the read needs a wait state');
text(ax, 21, 1.0, {'latch at 50 ns', '(setup 5 ns, red):', 'data not there yet'}, 'Color', C('red'), 'FontSize', 8);
text(ax, 102, 1.0, {'one wait state: latch', sprintf('at 100 ns, %.0f ns margin', 1e9*(95e-9 - t20))}, 'Color', C('green'), 'FontSize', 8);
mark(ax, 1e9*t20, 2.0, sprintf('valid (V_{IH}) at %.1f ns', 1e9*t20), -0.05, 0.3, C('blue'));
footer(f, m); exportFig(f, cfg, 'q14_1');
end

% =========================================================================
%  Q14.2  Bus contention: two 25 ohm drivers enabled together for 300 ns (turn-around overlap)
% =========================================================================
function q2(cfg)
m = newModel('q14_2_bus_contention'); T = 1e-6;
add(m, 'Cb', lib('C'), 'c', '30e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3');
w(m, 'Cb:R1', 'GND:L1');
cmos_out(m, 'a', 'Cb:L1', [0 1; T 1], steps([0 1; 500e-9 0], 2e-9), 25, 3.3);             % device A drives high until 500 ns
cmos_out(m, 'b', 'Cb:L1', [0 0; T 0], steps([0 0; 200e-9 1], 2e-9), 25, 3.3);             % device B drives low from 200 ns
vMeas(m, 'v', 'Cb:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-9');
o = sim(m); v = sig(o, 'v'); ia = sig(o, 'idda');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = v.t > 250e-9 & v.t < 450e-9;
fprintf('during contention: bus %.2f V, supply current %.1f mA, power in the drivers %.0f mW\n', mean(v.y(z)), 1e3*mean(ia.y(z)), 1e3*3.3*mean(ia.y(z)));
[f, ax] = newFig(2, [1.0 1.1]);
plot(ax(1), v.t*1e9, v.y, 'Color', C('blue'));
xlim(ax(1), [0 1000]); ylim(ax(1), [-0.2 3.7]); ylabel(ax(1), 'bus line (V)'); xlabel(ax(1), 'time (ns): A drives high until 500 ns, B starts driving low at 200 ns');
ttl(f, 'Q14.2  Bus contention: two 25 \Omega CMOS drivers enabled at the same time for 300 ns');
mark(ax(1), 350, mean(v.y(z)), sprintf('%.2f V: neither 0 nor 1', mean(v.y(z))), 0.05, 0.3, C('blue'));
plot(ax(2), ia.t*1e9, 1e3*ia.y, 'Color', C('red'));
xlim(ax(2), [0 1000]); ylim(ax(2), [-5 80]); ylabel(ax(2), 'supply current (mA)'); xlabel(ax(2), 'time (ns)');
mark(ax(2), 350, 1e3*mean(ia.y(z)), sprintf('%.0f mA through both output stages (%.0f mW)', 1e3*mean(ia.y(z)), 1e3*3.3*mean(ia.y(z))), 0.05, -0.25, C('red'));
footer(f, m); exportFig(f, cfg, 'q14_2');
end

% =========================================================================
%  Q14.3  Crosstalk on adjacent bus lines: 3 pF mutual capacitance, victim driven low vs only pulled down
% =========================================================================
function q3(cfg)
m = newModel('q14_3_bus_crosstalk'); T = 60e-9;
add(m, 'Ca', lib('C'), 'c', '30e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0'); w(m, 'Ca:R1', 'GND:L1');
cmos_out(m, 'g', 'Ca:L1', steps([0 0; 10e-9 1], 1e-9), [], 30, 3.3);
nm = {'a', 'b'}; rv = {'30', '10e3'};
for j = 1:2
    s = nm{j};
    add(m, ['Cv' s], lib('C'), 'c', '30e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0'); w(m, ['Cv' s ':R1'], 'GND:L1');
    add(m, ['Cm' s], lib('C'), 'c', '3e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Ca:L1', ['Cm' s ':L1']); w(m, ['Cm' s ':R1'], ['Cv' s ':L1']);
    add(m, ['Rv' s], lib('R'), 'R', rv{j}); w(m, ['Cv' s ':L1'], ['Rv' s ':L1']); w(m, ['Rv' s ':R1'], 'GND:L1');
    vMeas(m, ['v' s], ['Cv' s ':L1'], 'GND:L1');
end
vMeas(m, 'ag', 'Ca:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-11');
o = sim(m); ag = sig(o, 'ag'); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('aggressor rise 10-90 %.2f ns; victim peak: driven (30 ohm) %.0f mV, pulled down (10k) %.0f mV (lasts above 0.8 V for %.1f ns)\n', ...
    1e9*(ag.t(find(ag.y > 0.9*3.3, 1)) - ag.t(find(ag.y > 0.1*3.3, 1))), 1e3*max(va.y), 1e3*max(vb.y), 1e9*sum(diff(vb.t).*(vb.y(1:end - 1) > 0.8)));
[f, ax] = newFig(1, 1.6);
plot(ax, ag.t*1e9, ag.y, 'Color', [C('gray') 0.8]); plot(ax, va.t*1e9, va.y, 'Color', C('green')); plot(ax, vb.t*1e9, vb.y, 'Color', C('red'));
yline(ax, 0.8, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax, 45, 0.95, 'V_{IL} = 0.8 V', 'Color', C('gray'), 'FontSize', 8);
xlim(ax, [0 60]); ylim(ax, [-0.2 3.7]); ylabel(ax, 'V'); xlabel(ax, 'time (ns); 30 pF per line, 3 pF between neighbours');
ttl(f, 'Q14.3  Bus crosstalk (3 pF between lines): victim driven low vs only a 10 k\Omega pull-down');
legend(ax, {'aggressor (30 \Omega driver)', sprintf('victim driven low (30 \\Omega): %.0f mV peak', 1e3*max(va.y)), sprintf('victim only pulled down (10 k\\Omega): %.2f V peak', max(vb.y))}, 'Location', 'east', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q14_3');
end

% =========================================================================
%  Q14.4  Floating bus line (all drivers tri-stated): leakage drifts it into the undefined zone; bus keeper / pull-up
% =========================================================================
function q4(cfg)
m = newModel('q14_4_floating_bus'); T = 20e-3;
nm = {'a', 'b'};
for j = 1:2
    s = nm{j};
    add(m, ['Cb' s], lib('C'), 'c', '50e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3'); w(m, ['Cb' s ':R1'], 'GND:L1');
    add(m, ['Il' s], lib('CI')); w(m, ['Il' s ':L1'], 'GND:L1'); w(m, ['Il' s ':R2'], ['Cb' s ':L1']);
    if j == 1, drive(m, 'il', ['Il' s ':R1'], [0 0; 1e-3 0; 1.001e-3 20e-9; T 20e-9], 'A'); else, w(m, 'S2PS_il:R1', ['Il' s ':R1']); end
    vMeas(m, ['v' s], ['Cb' s ':L1'], 'GND:L1');
end
add(m, 'Vk', lib('V'), 'v0', '3.3'); w(m, 'Vk:R1', 'GND:L1'); add(m, 'Rk', lib('R'), 'R', '100e3'); w(m, 'Vk:L1', 'Rk:L1'); w(m, 'Rk:R1', 'Cbb:L1');
add(m, 'Rin', lib('R'), 'R', '1e12'); w(m, 'Cba:L1', 'Rin:L1'); w(m, 'Rin:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t2 = va.t(find(va.y < 2.0, 1)); t08 = va.t(find(va.y < 0.8, 1));
fprintf('floating: crosses 2.0 V at %.2f ms, 0.8 V at %.2f ms (undefined for %.2f ms); with 100k keeper: %.3f V\n', 1e3*t2, 1e3*t08, 1e3*(t08 - t2), vb.y(end));
[f, ax] = newFig(1, 1.6);
patch(ax, [0 20 20 0], [0.8 0.8 2.0 2.0], C('orange'), 'FaceAlpha', 0.12, 'EdgeColor', 'none', 'HandleVisibility', 'off');
plot(ax, va.t*1e3, va.y, 'Color', C('red')); plot(ax, vb.t*1e3, vb.y, 'Color', C('green'));
text(ax, 14, 1.4, {'undefined input zone', '(0.8-2.0 V): CMOS input', 'draws shoot-through current'}, 'Color', C('orange'), 'FontSize', 8);
xlim(ax, [0 20]); ylim(ax, [-0.2 3.7]); ylabel(ax, 'bus line (V)'); xlabel(ax, 'time (ms); last driver released at 0, 20 nA of leakage into 50 pF from 1 ms');
ttl(f, 'Q14.4  A tri-stated bus line left floating vs held by a 100 k\Omega pull-up (bus keeper)');
legend(ax, {sprintf('floating: drifts through the undefined zone in %.1f ms', 1e3*(t08 - t2)), 'with 100 k\Omega pull-up: stays at 3.3 V'}, 'Location', 'northeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q14_4');
end

% =========================================================================
%  Q14.5  Power-on reset: RC reset (47 k, 1 uF) with and without a discharge diode during a 5 ms supply dropout
% =========================================================================
function q5(cfg)
m = newModel('q14_5_power_on_reset'); T = 0.4;
add(m, 'Vd', lib('CV')); w(m, 'Vd:R2', 'GND:L1');
drive(m, 'vd', 'Vd:R1', [0 0; 2e-3 3.3; 0.2 3.3; 0.2005 0.3; 0.205 0.3; 0.2055 3.3; T 3.3], 'V');
add(m, 'Rs', lib('R'), 'R', '1'); w(m, 'Vd:L1', 'Rs:L1');
add(m, 'Rl', lib('R'), 'R', '330'); w(m, 'Rs:R1', 'Rl:L1'); w(m, 'Rl:R1', 'GND:L1');
nm = {'a', 'b'};
for j = 1:2
    s = nm{j};
    add(m, ['R' s], lib('R'), 'R', '47e3'); add(m, ['C' s], lib('C'), 'c', '1e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Rs:R1', ['R' s ':L1']); w(m, ['R' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    vMeas(m, ['r' s], ['C' s ':L1'], 'GND:L1');
end
add(m, 'Dd', lib('D'), 'Vf', '0.3', 'Ron', '1', 'Goff', '1e-9'); w(m, 'Cb:L1', 'Dd:L1'); w(m, 'Dd:R1', 'Rs:R1');
vMeas(m, 'vdd', 'Rs:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-5');
o = sim(m); vdd = sig(o, 'vdd'); ra = sig(o, 'ra'); rb = sig(o, 'rb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
th = 0.6*3.3;
t1 = ra.t(find(ra.y > th, 1)); za = ra.t > 0.2; zb = rb.t > 0.2;
mina = min(ra.y(za)); minb = min(rb.y(zb)); t2b = rb.t(find(rb.t > 0.206 & rb.y > th, 1)) - 0.2055;
fprintf('first power-up: reset released at %.1f ms; dropout: RC alone dips to %.2f V (no reset), with diode %.2f V, reset again for %.1f ms\n', 1e3*t1, mina, minb, 1e3*t2b);
[f, ax] = newFig(1, 1.6);
plot(ax, vdd.t*1e3, vdd.y, 'Color', [C('gray') 0.8]); plot(ax, ra.t*1e3, ra.y, 'Color', C('red')); plot(ax, rb.t*1e3, rb.y, '--', 'Color', C('green'));
yline(ax, th, ':', 'Color', C('dark'), 'HandleVisibility', 'off'); text(ax, 330, th + 0.15, 'reset threshold 0.6 V_{DD}', 'Color', C('dark'), 'FontSize', 8);
xlim(ax, [0 400]); ylim(ax, [-0.2 3.9]); ylabel(ax, 'V'); xlabel(ax, 'time (ms): power-up, then a 5 ms dropout at 200 ms');
ttl(f, 'Q14.5  RC power-on reset (47 k\Omega, 1 µF): a short supply dropout does not reset the CPU without a discharge diode');
legend(ax, {'V_{DD}', sprintf('RC only: dips to %.2f V, no reset', mina), sprintf('RC + discharge diode: resets again for %.0f ms', 1e3*t2b)}, 'Location', 'southeast', 'Box', 'off');
mark(ax, 1e3*t1, th, sprintf('first reset released after %.0f ms', 1e3*t1), 0.05, -0.3, C('red'));
footer(f, m); exportFig(f, cfg, 'q14_5');
end

% =========================================================================
%  Q14.6  Shared open-drain interrupt line (wired-OR): three devices, 10 k pull-up, 100 pF
% =========================================================================
function q6(cfg)
m = newModel('q14_6_wired_or_irq'); T = 40e-6;
add(m, 'Vp', lib('V'), 'v0', '3.3'); w(m, 'Vp:R1', 'GND:L1'); add(m, 'Rp', lib('R'), 'R', '10e3'); w(m, 'Vp:L1', 'Rp:L1');
add(m, 'Cb', lib('C'), 'c', '100e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3'); w(m, 'Rp:R1', 'Cb:L1'); w(m, 'Cb:R1', 'GND:L1');
sched = {[5 12], [10 20], [28 31]};
for j = 1:3
    add(m, sprintf('Q%d', j), lib('SW'), 'R_closed', '20', 'G_open', '1e-10');
    w(m, 'Rp:R1', sprintf('Q%d:L1', j)); w(m, sprintf('Q%d:R2', j), 'GND:L1');
    a = sched{j}*1e-6; drive(m, sprintf('g%d', j), sprintf('Q%d:R1', j), [0 0; a(1) 0; a(1) + 1e-9 1; a(2) 1; a(2) + 1e-9 0; T 0], '1');
end
vMeas(m, 'irq', 'Rp:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-8');
o = sim(m); v = sig(o, 'irq');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tr = v.t(find(v.t > 20e-6 & v.y > 2.0, 1)) - 20e-6; vol = min(v.y);
fprintf('low level %.3f V; after the last device releases at 20 us the line reaches V_IH 2.0 V after %.2f us (tau %.1f us)\n', vol, 1e6*tr, 1e6*10e3*100e-12);
[f, ax] = newFig(2, [1.3 0.7]);
plot(ax(1), v.t*1e6, v.y, 'Color', C('blue'));
yline(ax(1), 2.0, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); yline(ax(1), 0.8, '--', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(1), [0 40]); ylim(ax(1), [-0.2 3.8]); ylabel(ax(1), '~IRQ line (V)'); xlabel(ax(1), 'time (µs)');
ttl(f, 'Q14.6  Shared open-drain interrupt line (10 k\Omega pull-up, 100 pF): low while ANY device asserts');
mark(ax(1), 20 + 1e6*tr, 2.0, sprintf('released: rises with \\tau = 1 µs, V_{IH} after %.2f µs', 1e6*tr), 0.04, 0.15, C('blue'));
cols = {C('red'), C('orange'), C('green')};
for j = 1:3
    a = sched{j}; plot(ax(2), [0 a(1) a(1) a(2) a(2) 40], j + 0.6*[0 0 1 1 0 0], 'Color', cols{j});
    text(ax(2), 34, j + 0.3, sprintf('device %d pulls low', j), 'Color', cols{j}, 'FontSize', 8);
end
xlim(ax(2), [0 40]); ylim(ax(2), [0.7 3.8]); set(ax(2), 'YTick', []); xlabel(ax(2), 'time (µs): each device''s open-drain output (high = pulling the line low)');
footer(f, m); exportFig(f, cfg, 'q14_6');
end

% =========================================================================
%  Q14.7  Waking from sleep: 2 uA -> 20 mA load step on a 3.3 V LDO (100 kHz loop) with 1 uF vs 10 uF output capacitor
% =========================================================================
function q7(cfg)
m = newModel('q14_7_wakeup_droop'); T = 100e-6;
add(m, 'Vr', lib('V'), 'v0', '3.3'); w(m, 'Vr:R1', 'GND:L1');
nm = {'a', 'b'}; cs = {'1e-6', '10e-6'};
for j = 1:2
    s = nm{j};
    add(m, ['U' s], 'ee_lib/Integrated Circuits/Band-Limited Op-Amp', 'A', '1e3', 'f', '100', 'Rout', '2', 'Vmin', '0', 'Vmax', '5', 'Vdotmax', '1e6', 'V0', '3.3');
    add(m, ['Co' s], lib('C'), 'c', cs{j}, 'c_unit', 'F', 'r', '0.02', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3');
    w(m, 'Vr:L1', ['U' s ':L1']); w(m, ['U' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':R1'], ['Co' s ':L1']); w(m, ['Co' s ':R1'], 'GND:L1');
    add(m, ['Il' s], lib('CI')); w(m, ['Il' s ':L1'], 'GND:L1'); w(m, ['Il' s ':R2'], ['U' s ':R1']);
    if j == 1, drive(m, 'il', ['Il' s ':R1'], [0 2e-6; 20e-6 2e-6; 20.05e-6 20e-3; T 20e-3], 'A'); else, w(m, 'S2PS_il:R1', ['Il' s ':R1']); end
    vMeas(m, ['v' s], ['U' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '5e-8');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('1 uF: min %.3f V (droop %.0f mV); 10 uF: min %.3f V (droop %.0f mV); final %.3f V\n', min(va.y), 1e3*(3.3 - min(va.y)), min(vb.y), 1e3*(3.3 - min(vb.y)), va.y(end));
[f, ax] = newFig(1, 1.6);
plot(ax, (va.t - 20e-6)*1e6, va.y, 'Color', C('red')); plot(ax, (vb.t - 20e-6)*1e6, vb.y, 'Color', C('green'));
yline(ax, 3.0, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax, 60, 3.02, 'brown-out level 3.0 V', 'Color', C('gray'), 'FontSize', 8);
xlim(ax, [-5 80]); ylim(ax, [2.6 3.4]); ylabel(ax, 'V_{DD} (V)'); xlabel(ax, 'time (µs) after the core wakes up (2 µA \rightarrow 20 mA in 50 ns)');
ttl(f, 'Q14.7  MCU wake-up load step on an LDO (100 kHz loop bandwidth): the output capacitor carries the first microseconds');
legend(ax, {sprintf('1 µF: dips to %.2f V', min(va.y)), sprintf('10 µF: dips to %.3f V', min(vb.y))}, 'Location', 'southeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q14_7');
end

% =========================================================================
%  Q14.8  Edge-triggered interrupt over 30 cm of trace: ringing causes extra edges; 47 ohm series termination
% =========================================================================
function q8(cfg)
m = newModel('q14_8_irq_ringing'); T = 80e-9;
nm = {'a', 'b'}; rs = [8 55];
for j = 1:2
    s = nm{j};
    add(m, ['Vd' s], lib('CV')); w(m, ['Vd' s ':R2'], 'GND:L1');
    if j == 1, drive(m, 'd', ['Vd' s ':R1'], [0 0; 10e-9 0; 10.8e-9 3.3; T 3.3], 'V'); else, w(m, 'S2PS_d:R1', ['Vd' s ':R1']); end
    add(m, ['Rs' s], lib('R'), 'R', num2str(rs(j))); w(m, ['Vd' s ':L1'], ['Rs' s ':L1']);
    add(m, ['Rx' s], lib('R'), 'R', '1'); add(m, ['Ci' s], lib('C'), 'c', '4e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    tl(m, ['T' s], ['Rs' s ':R1'], ['Rx' s ':L1'], 63, 2.0);
    w(m, ['Rx' s ':R1'], ['Ci' s ':L1']); w(m, ['Ci' s ':R1'], 'GND:L1');
    add(m, ['Dh' s], lib('D'), 'Vf', '0.6', 'Ron', '5', 'Goff', '1e-9'); add(m, ['Dl' s], lib('D'), 'Vf', '0.6', 'Ron', '5', 'Goff', '1e-9');
    add(m, ['Vc' s], lib('V'), 'v0', '3.3'); w(m, ['Vc' s ':R1'], 'GND:L1');
    w(m, ['Ci' s ':L1'], ['Dh' s ':L1']); w(m, ['Dh' s ':R1'], ['Vc' s ':L1']); w(m, 'GND:L1', ['Dl' s ':L1']); w(m, ['Dl' s ':R1'], ['Ci' s ':L1']);
    vMeas(m, ['r' s], ['Ci' s ':L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '2e-11');
o = sim(m); ra = sig(o, 'ra'); rb = sig(o, 'rb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
cnt = @(s) sum(diff(s.y > 1.65) == 1);
fprintf('unterminated (8 ohm driver): max %.2f V, min after first rise %.2f V, rising crossings of 1.65 V: %d; 55 ohm series: max %.2f V, crossings %d\n', ...
    max(ra.y), min(ra.y(ra.t > 15e-9)), cnt(ra), max(rb.y), cnt(rb));
[f, ax] = newFig(1, 1.6);
plot(ax, ra.t*1e9, ra.y, 'Color', C('red')); plot(ax, rb.t*1e9, rb.y, 'Color', C('green'));
yline(ax, 1.65, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax, 62, 1.8, 'input threshold 1.65 V', 'Color', C('gray'), 'FontSize', 8);
xlim(ax, [5 75]); ylim(ax, [-1 4.6]); ylabel(ax, 'at the MCU interrupt pin (V)'); xlabel(ax, 'time (ns): 30 cm trace (63 \Omega, 2 ns), 4 pF input with clamp diodes');
ttl(f, 'Q14.8  Fast interrupt edge over 30 cm of trace: unterminated ringing vs a series-terminated driver');
legend(ax, {sprintf('8 \\Omega driver: %d rising edges seen', cnt(ra)), sprintf('8 + 47 \\Omega series termination: %d edge', cnt(rb))}, 'Location', 'southeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q14_8');
end

% =========================================================================
%  Q14.9  Slow, noisy interrupt signal (optocoupler + RC, 50 mV noise): plain input vs Schmitt trigger
% =========================================================================
function q9(cfg)
m = newModel('q14_9_slow_noisy_irq'); T = 600e-6;
rng(11); t = (0:0.2e-6:T)'; n = 0.025*randn(size(t));
add(m, 'Vn', lib('CV')); w(m, 'Vn:R2', 'GND:L1'); drive(m, 'n', 'Vn:R1', [t n], 'V');
add(m, 'Sw', lib('SW'), 'R_closed', '50', 'G_open', '1e-9'); add(m, 'Vp', lib('V'), 'v0', '3.3'); w(m, 'Vp:R1', 'GND:L1');
add(m, 'Rp', lib('R'), 'R', '10e3'); add(m, 'Cp', lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3');
w(m, 'Vp:L1', 'Rp:L1'); w(m, 'Rp:R1', 'Cp:L1'); w(m, 'Cp:R1', 'Vn:L1'); w(m, 'Rp:R1', 'Sw:L1'); w(m, 'Sw:R2', 'Vn:L1');      % ground noise under the RC
drive(m, 'g', 'Sw:R1', [0 0; 50e-6 0; 50.01e-6 1; 300e-6 1; 300.01e-6 0; T 0], '1');
vMeas(m, 'v', 'Rp:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-7');
o = sim(m); v = sig(o, 'v');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tt = (0:0.1e-6:T)'; x = interp1(v.t, v.y, tt);
plain = x > 1.65; ne = sum(diff(plain) == 1);
q = true(size(x)); for k = 2:numel(x), if q(k - 1) && x(k) < 1.0, q(k) = false; elseif ~q(k - 1) && x(k) > 2.0, q(k) = true; else, q(k) = q(k - 1); end, end
ns = sum(diff(q) == 1);
fprintf('plain input: %d rising edges (interrupts) for one release; Schmitt (1.0/2.0 V): %d; release slope at 1.65 V %.1f mV/us\n', ne, ns, ...
    1e-3*interp1(tt(2:end), diff(x)/0.1e-6, tt(find(tt > 300e-6 & x > 1.65, 1))));
[f, ax] = newFig(2, [1.3 0.8]);
plot(ax(1), tt*1e6, x, 'Color', C('blue')); yline(ax(1), 1.65, '--', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(1), [0 600]); ylim(ax(1), [-0.3 3.7]); ylabel(ax(1), 'interrupt pin (V)'); xlabel(ax(1), 'time (µs): optocoupler output, 10 k\Omega pull-up + 10 nF, 25 mV rms ground noise');
ttl(f, 'Q14.9  Slow interrupt edge with noise: a plain CMOS input sees many edges, a Schmitt input sees one');
z = tt > 300e-6 & tt < 420e-6;
plot(ax(2), tt*1e6, 1.1*plain + 1.4, 'Color', C('red')); plot(ax(2), tt*1e6, 1.1*q, 'Color', C('green'));
xlim(ax(2), [0 600]); ylim(ax(2), [-0.2 2.7]); set(ax(2), 'YTick', []); xlabel(ax(2), 'time (µs)');
text(ax(2), 430, 2.25, sprintf('plain input: %d interrupts', ne), 'Color', C('red'), 'FontSize', 8); text(ax(2), 430, 0.6, sprintf('Schmitt input: %d interrupt', ns), 'Color', C('green'), 'FontSize', 8);
footer(f, m); exportFig(f, cfg, 'q14_9');
end

% =========================================================================
%  Q14.10  A 150 ns data-ready pulse: polled every 1 us vs captured by an edge-triggered interrupt latch
% =========================================================================
function q10(cfg)
m = newModel('q14_10_drdy_polling'); T = 20e-6;
add(m, 'Cl', lib('C'), 'c', '15e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3'); w(m, 'Cl:R1', 'GND:L1');
starts = [2.3 7.75 12.1 16.6]*1e-6; tv = [0 1];
for k = 1:numel(starts), tv = [tv; starts(k) 0; starts(k) + 150e-9 1]; end %#ok<AGROW>
cmos_out(m, 'd', 'Cl:L1', steps(tv, 3e-9), [], 40, 3.3);
vMeas(m, 'v', 'Cl:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-9');
o = sim(m); v = sig(o, 'v');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tp = (0.5e-6:1e-6:T)'; vp = interp1(v.t, v.y, tp); seen_poll = sum(vp < 1.65);
fe = sum(diff(v.y < 1.65) == 1);
fprintf('4 DRDY pulses of 150 ns; polling every 1 us catches %d; falling-edge interrupt latch catches %d\n', seen_poll, fe);
[f, ax] = newFig(1, 1.6);
plot(ax, v.t*1e6, v.y, 'Color', C('blue')); plot(ax, tp*1e6, vp, 'o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4);
for k = 1:numel(starts), plot(ax, starts(k)*1e6, -0.3, '^', 'Color', C('green'), 'MarkerFaceColor', C('green'), 'MarkerSize', 6, 'HandleVisibility', 'off'); end
xlim(ax, [0 20]); ylim(ax, [-0.6 3.8]); ylabel(ax, '~DRDY (V)'); xlabel(ax, 'time (µs); green triangles: falling edges latched by the interrupt flag');
ttl(f, 'Q14.10  ADC data-ready pulses (150 ns): polling every 1 µs vs an edge-triggered interrupt');
legend(ax, {'~DRDY line', sprintf('polled samples: %d of 4 pulses seen', seen_poll)}, 'Location', 'southeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q14_10');
end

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

% =========================================================================
%  Chapter-13 helpers: clocks, sample-and-hold, op-amp path
% =========================================================================
function tu = clk(Ts, duty, T, t0, e)
% 0/1 table, high for duty*Ts at the start of every period from t0 up to T.
if nargin < 4, t0 = 0; end
if nargin < 5, e = Ts*1e-3; end
k = (t0:Ts:T - Ts*0.5)'; n = numel(k);
tt = [k, k + duty*Ts - e, k + duty*Ts, k + Ts - e]';
uu = repmat([1; 1; 0; 0], 1, n);
tu = [tt(:) uu(:)];
if t0 > 0, tu = [0 0; t0 - e 0; tu]; end
end

function sh(m, tag, node, tu, Ron, Ch)
% Sample-and-hold: switch (Ron) from node to hold capacitor Ch; gate table tu (1 = track).
add(m, ['SW' tag], lib('SW'), 'R_closed', num2str(Ron), 'G_open', '1e-12');
add(m, ['CH' tag], lib('C'), 'c', num2str(Ch), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, node, ['SW' tag ':L1']); w(m, ['SW' tag ':R2'], ['CH' tag ':L1']); w(m, ['CH' tag ':R1'], 'GND:L1');
drive(m, ['g' tag], ['SW' tag ':R1'], tu, '1');
vMeas(m, ['h' tag], ['CH' tag ':L1'], 'GND:L1');
end

function [tk, vk, ts] = held(s, Ts, duty, t0, T)
% Value on the hold capacitor in the middle of each hold phase; ts = sampling instant.
ts = (t0:Ts:T - Ts*0.5)' + duty*Ts;
tk = ts + 0.5*(1 - duty)*Ts; ok = tk <= s.t(end); tk = tk(ok); ts = ts(ok);
vk = interp1(s.t, s.y, tk);
end

function tu = bits(codes, Tc, b, e)
% table for bit b (0 = LSB) of a code sequence, each code held for Tc
if nargin < 4, e = Tc*1e-3; end
k = (0:numel(codes) - 1)'; v = double(bitget(uint32(codes(:)), b + 1));
tt = [k*Tc, (k + 1)*Tc - e]'; uu = [v v]';
tu = [tt(:) uu(:)];
end

function p = OA()
p = 'fl_lib/Electrical/Electrical Elements/Op-Amp';
end
