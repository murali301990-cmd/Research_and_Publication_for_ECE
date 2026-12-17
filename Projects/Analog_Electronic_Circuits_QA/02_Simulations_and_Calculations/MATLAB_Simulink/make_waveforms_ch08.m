function make_waveforms_ch08(qs)
%MAKE_WAVEFORMS_CH08 Build the Simscape models for Chapter 8 (Low-Noise Techniques),
% simulate them and export annotated plots for part 6 of each question.
%
%   make_waveforms_ch08          % all questions (1..45)
%   make_waveforms_ch08([2 9])   % only Q8.2 and Q8.9
%
% Noise comes from Simscape Electrical noise sources (resistor thermal noise,
% voltage/current sources with a white-noise PSD), each with a fixed seed.  The
% noise bandwidth of a source is 1/(2*Ts), Ts = its noise sample time.
% Models are saved to simulations/models/q8_K_*.slx, plots to diagrams/waveforms/q8_K.png.

if nargin < 1, qs = 1:45; end
here = fileparts(mfilename('fullpath'));
cfg.models = fullfile(here, 'models');
cfg.plots  = fullfile(here, '..', 'diagrams', 'waveforms');
if ~exist(cfg.models, 'dir'), mkdir(cfg.models); end
if ~exist(cfg.plots, 'dir'), mkdir(cfg.plots); end
load_system('fl_lib'); load_system('nesl_utility'); load_system('ee_lib');
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 8.5, 'defaultLineLineWidth', 1.6);

fns = {@q1, @q2, @q3, @q4, @q5, @q6, @q7, @q8, @q9, @q10, @q11, @q12, @q13, @q14, @q15, ...
       @q16, @q17, @q18, @q19, @q20, @q21, @q22, @q23, @q24, @q25, @q26, @q27, @q28, @q29, @q30, ...
       @q31, @q32, @q33, @q34, @q35, @q36, @q37, @q38, @q39, @q40, @q41, @q42, @q43, @q44, @q45};
for q = qs
    fprintf('\n===== Question 8.%d =====\n', q);
    try
        fns{q}(cfg);
    catch e
        fprintf(2, 'Q8.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

% =========================================================================
%  Q8.1  Johnson noise of 100 ohm ... 1 Mohm resistors in a 10 kHz noise bandwidth
% =========================================================================
function q1(cfg)
m = newModel('q8_1_johnson_noise');
Rv = [100 1e3 1e4 1e5 1e6]; Ts = 50e-6;
for k = 1:5
    nm = sprintf('R%d', k); [ta, tb] = nR(m, nm, Rv(k), Ts, 10 + k);
    w(m, tb, 'GND:L1'); vMeas(m, sprintf('v%d', k), ta, 'GND:L1');
end
setSim(m, 2, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
kB = 1.380649e-23; T = 298.15; B = 1/(2*Ts);
vr = zeros(1, 5); y = cell(1, 5);
for k = 1:5
    y{k} = rs(sig(o, sprintf('v%d', k)), Ts, Ts/2); vr(k) = std(y{k});
    fprintf('R = %8.0f: rms %.4g uV, theory %.4g uV, density %.4g nV/rtHz\n', Rv(k), 1e6*vr(k), 1e6*sqrt(4*kB*T*Rv(k)*B), 1e9*vr(k)/sqrt(B));
end
y3 = y{3}; n = 400; nw = floor(numel(y3)/n); pp = zeros(1, nw);
for j = 1:nw, s = y3((j-1)*n+1:j*n); pp(j) = max(s) - min(s); end
fprintf('10k: pp in 20 ms windows: mean %.3g uV = %.2f x rms; whole 2 s record pp %.3g uV = %.2f x rms\n', ...
    1e6*mean(pp), mean(pp)/vr(3), 1e6*(max(y3)-min(y3)), (max(y3)-min(y3))/vr(3));
[f, ax] = newFig(3, [1 1 1]);
tt = (0:numel(y3)-1)'*Ts*1e3;
plot(ax(1), tt, 1e6*y3, 'Color', C('blue'), 'LineWidth', 0.8);
yline(ax(1), 1e6*vr(3)*[-1 1], ':', 'Color', C('dark'), 'LineWidth', 1.1);
xlim(ax(1), [0 20]); ylim(ax(1), [-6 6]); ylabel(ax(1), 'v_n (µV)'); xlabel(ax(1), 'time (ms)');
ttl(f, 'Q8.1  Johnson noise of a resistor, 25 °C, 10 kHz noise bandwidth: e_n = \surd(4kTRB)');
s = y3(1:400); [mx, imx] = max(s);
mark(ax(1), tt(imx), 1e6*mx, sprintf('10 k\\Omega: %.2f µV rms, %.1f µV p-p in 20 ms (%.1f \\times rms)', 1e6*vr(3), 1e6*pp(1), pp(1)/vr(3)), 0.04, 0.1, C('blue'));
edges = linspace(-6, 6, 49); hc = histcounts(1e6*y3, edges, 'Normalization', 'pdf');
bar(ax(2), (edges(1:end-1) + edges(2:end))/2, hc, 1, 'FaceColor', C('blue'), 'FaceAlpha', 0.35, 'EdgeColor', 'none');
xx = linspace(-6, 6, 300); sg = 1e6*vr(3);
plot(ax(2), xx, exp(-xx.^2/(2*sg^2))/(sg*sqrt(2*pi)), 'Color', C('red'));
xlim(ax(2), [-6 6]); ylabel(ax(2), 'probability density'); xlabel(ax(2), 'v_n (µV)');
mark(ax(2), sg, exp(-0.5)/(sg*sqrt(2*pi)), sprintf('Gaussian, \\sigma = %.2f µV = rms', sg), 0.05, 0.2, C('red'));
mark(ax(2), 3*sg, exp(-4.5)/(sg*sqrt(2*pi)), sprintf('|v| > 3\\sigma: %.2f %% of samples', 100*mean(abs(y3) > 3*vr(3))), 0.03, 0.35, C('dark'));
RR = logspace(1.7, 6.3, 100);
loglog(ax(3), RR, 1e6*sqrt(4*kB*T*RR*B), 'Color', C('gray'));
loglog(ax(3), Rv, 1e6*vr, 'o', 'MarkerSize', 7, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
set(ax(3), 'XScale', 'log', 'YScale', 'log'); xlim(ax(3), [50 2e6]); ylim(ax(3), [0.05 50]);
ylabel(ax(3), 'rms in 10 kHz (µV)'); xlabel(ax(3), 'resistance (\Omega)');
for k = [1 3 5]
    text(ax(3), Rv(k)*1.25, 1e6*vr(k)*0.62, sprintf('%.3g µV (%.3g nV/\\surdHz)', 1e6*vr(k), 1e9*vr(k)/sqrt(B)), 'FontSize', 7.8, 'Color', C('red'));
end
legend(ax(3), {'\surd(4kTRB), 4kT = 1.65\times10^{-20} J', 'Simscape resistor noise'}, 'Location', 'northwest', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q8_1');
end

% =========================================================================
%  Q8.2  Shot noise of a dc current vs Johnson noise of the 100 k sense resistor
% =========================================================================
function q2(cfg)
m = newModel('q8_2_shot_vs_johnson');
q = 1.602177e-19; Iv = [0 0.1e-6 1e-6 10e-6]; R = 1e5; Ts = 50e-6;
for k = 1:4
    [ta, tb] = nR(m, sprintf('R%d', k), R, Ts, 20 + k); w(m, tb, 'GND:L1');
    if Iv(k) > 0
        nI(m, sprintf('I%d', k), sqrt(2*q*Iv(k)), Ts, 30 + k, Iv(k));
        w(m, sprintf('I%d:L1', k), ta); w(m, sprintf('I%d:R1', k), 'GND:L1');
    end
    vMeas(m, sprintf('v%d', k), ta, 'GND:L1');
end
setSim(m, 2, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
kB = 1.380649e-23; T = 298.15; B = 1/(2*Ts);
d = zeros(1, 4); y = cell(1, 4); vdc = d;
for k = 1:4
    y{k} = rs(sig(o, sprintf('v%d', k)), Ts, Ts/2); d(k) = std(y{k})/sqrt(B); vdc(k) = mean(y{k});
    fprintf('I = %5.2f uA: Vdc %.4f V, density %.4g nV/rtHz (shot %.4g, Johnson %.4g, total %.4g)\n', 1e6*Iv(k), vdc(k), 1e9*d(k), ...
        1e9*sqrt(2*q*Iv(k))*R, 1e9*sqrt(4*kB*T*R), 1e9*sqrt(2*q*Iv(k)*R^2 + 4*kB*T*R));
end
fprintf('crossover I*R = 2kT/q = %.1f mV -> I = %.3g uA\n', 1e3*2*kB*T/q, 1e6*2*kB*T/q/R);
[f, ax] = newFig(2, [1.2 1.2]);
tt = (0:numel(y{1})-1)'*Ts*1e3; cols = {C('gray'), C('green'), C('blue'), C('red')}; off = [0 -50 -100 -170];
for k = 1:4, plot(ax(1), tt, 1e6*(y{k} - vdc(k)) + off(k), 'Color', cols{k}, 'LineWidth', 0.7); end
xlim(ax(1), [0 40]); ylim(ax(1), [-240 30]); ylabel(ax(1), 'v_n, ac part, offset (µV)'); xlabel(ax(1), 'time (ms)');
ax(1).YTick = [];
lab = {'resistor alone (I = 0)', 'I = 0.1 µA (V = 10 mV)', 'I = 1 µA (V = 0.1 V)', 'I = 10 µA (V = 1 V)'};
for k = 1:4
    text(ax(1), 39.5, off(k) + 22, sprintf('%.1f µV rms', 1e6*d(k)*sqrt(B)), 'FontSize', 7.8, 'Color', cols{k}, 'HorizontalAlignment', 'right', 'BackgroundColor', 'w', 'EdgeColor', cols{k}, 'Margin', 1);
end
legend(ax(1), lab, 'Location', 'southoutside', 'Orientation', 'horizontal', 'NumColumns', 2, 'Box', 'off');
ttl(f, 'Q8.2  Shot noise \surd(2qI) of a dc current into a noisy 100 k\Omega resistor, 10 kHz bandwidth');
II = logspace(-8.3, -4.7, 200);
loglog(ax(2), II*1e6, 1e9*sqrt(2*q*II)*R, '--', 'Color', C('orange'), 'LineWidth', 1.1);
loglog(ax(2), II*1e6, 1e9*sqrt(4*kB*T*R)*ones(size(II)), ':', 'Color', C('gray'), 'LineWidth', 1.3);
loglog(ax(2), II*1e6, 1e9*sqrt(2*q*II*R^2 + 4*kB*T*R), 'Color', C('dark'));
loglog(ax(2), Iv(2:4)*1e6, 1e9*d(2:4), 'o', 'MarkerSize', 7, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
set(ax(2), 'XScale', 'log', 'YScale', 'log'); xlim(ax(2), [0.005 20]); ylim(ax(2), [3 500]);
ylabel(ax(2), 'noise density (nV/\surdHz)'); xlabel(ax(2), 'dc current I (µA)');
legend(ax(2), {'shot: R\surd(2qI)', 'Johnson: \surd(4kTR) = 40.6 nV/\surdHz', 'total (rss)', 'Simscape'}, 'Location', 'northwest', 'Box', 'off');
xc = 1e6*2*kB*T/q/R;
plot(ax(2), xc, 1e9*sqrt(4*kB*T*R), 's', 'MarkerSize', 7, 'MarkerFaceColor', C('orange'), 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
text(ax(2), xc*1.3, 1e9*sqrt(4*kB*T*R)*0.62, sprintf('equal at I R = 2kT/q = %.0f mV (I = %.2f µA)', 1e3*2*kB*T/q, xc), 'FontSize', 7.8, 'Color', C('orange'));
footer(f, m); exportFig(f, cfg, 'q8_2');
end

% =========================================================================
%  Q8.3  1/f noise of a BMS current-sense amplifier: 10 nV/rtHz white, 100 Hz corner
%        (1/f part made by a stack of RC sections, each driven by its own noise current)
% =========================================================================
function q3(cfg)
m = newModel('q8_3_flicker_noise');
enw = 10e-9; fc = 100; fk = 10.^(-1:0.5:3.5); Rk = 1e3;
cc = enw^2*fc/(pi/log(10));
nV(m, 'Vw', enw, 5e-3, 41);
w(m, 'Vw:R1', 'GND:L1'); prev = 'Vw:L1';
for k = 1:numel(fk)
    r = sprintf('R%d', k); c = sprintf('C%d', k); s = sprintf('I%d', k);
    add(m, r, lib('R'), 'R', num2str(Rk));
    add(m, c, lib('C'), 'c', sprintf('%.12g', 1/(2*pi*Rk*fk(k))), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    nI(m, s, sqrt(cc/fk(k))/Rk, 5e-3, 50 + k);
    w(m, prev, [r ':L1']); w(m, [r ':L1'], [c ':L1']); w(m, [r ':R1'], [c ':R1']);
    w(m, [s ':R1'], [r ':L1']); w(m, [s ':L1'], [r ':R1']); prev = [r ':R1'];
end
vMeas(m, 'vo', prev, 'GND:L1');
hn = [find_system(m, 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^I\d+$'); {[m '/Vw']}];
% run 1: low band (noise sample time 5 ms -> 100 Hz bandwidth), 420 s
setSim(m, 420, 'MaxStep', '5e-3');
o1 = sim(m); s1 = sig(o1, 'vo');
% run 2: high band (10 us -> 50 kHz bandwidth), 1.2 s
for j = 1:numel(hn), set_param(hn{j}, 'sample_time', '1e-5'); end
setSim(m, 1.2, 'MaxStep', '1e-5');
o2 = sim(m); s2 = sig(o2, 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
y1 = rs(s1, 5e-3, 20, 420); y2 = rs(s2, 1e-5, 0.2, 1.2);
[fl, dl] = nsd(y1, 200, 2^14); [fh, dh] = nsd(y2, 1e5, 2^12);
bandv = @(fq, d, a, b) sqrt(trapz(fq(fq >= a & fq <= b), d(fq >= a & fq <= b).^2));
vlo = bandv(fl, dl, 0.1, 10); vhi = bandv(fh, dh, 1e3, 1e4);
th = @(a, b) enw*sqrt(fc*log(b/a) + (b - a));
Y = fft(y1 - mean(y1)); N = numel(y1); fq = (0:N-1)'*200/N; fq = min(fq, 200 - fq);
yb = real(ifft(Y.*(fq >= 0.1 & fq <= 10)));
fprintf('0.1-10 Hz: %.4g nV rms (theory %.4g, white only %.4g); time-domain %.4g nV rms, pp(60 s) %.4g nV\n', ...
    1e9*vlo, 1e9*th(0.1, 10), 1e9*enw*sqrt(9.9), 1e9*std(yb), 1e9*(max(yb(1:12000)) - min(yb(1:12000))));
fprintf('1-10 kHz: %.4g nV rms (theory %.4g, white only %.4g)\n', 1e9*vhi, 1e9*th(1e3, 1e4), 1e9*enw*sqrt(9e3));
fprintf('density at 1 Hz %.4g, 10 Hz %.4g, 100 Hz %.4g (low run) ; 1 kHz %.4g, 10 kHz %.4g nV/rtHz (high run)\n', ...
    1e9*interp1(fl, dl, 1), 1e9*interp1(fl, dl, 10), 1e9*mean(dh(fh > 90 & fh < 110)), 1e9*mean(dh(fh > 900 & fh < 1100)), 1e9*mean(dh(fh > 9e3 & fh < 1.1e4)));
[f, ax] = newFig(2, [1.4 1]);
zl = fl >= 0.08 & fl <= 40; zh = fh >= 40 & fh <= 3e4;
ff = logspace(-1.2, 4.5, 300);
loglog(ax(1), fl(zl), 1e9*dl(zl), 'Color', [C('blue') 0.6], 'LineWidth', 0.8);
loglog(ax(1), fh(zh), 1e9*dh(zh), 'Color', [C('blue') 0.6], 'LineWidth', 0.8);
loglog(ax(1), ff, 1e9*enw*sqrt(1 + fc./ff), 'Color', C('dark'), 'LineWidth', 1.4);
loglog(ax(1), ff, 1e9*enw*ones(size(ff)), ':', 'Color', C('gray'), 'LineWidth', 1.2);
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [0.08 3e4]); ylim(ax(1), [4 600]);
ylabel(ax(1), 'e_n (nV/\surdHz)'); xlabel(ax(1), 'frequency (Hz)');
legend(ax(1), {'Simscape (0.1 Hz - 40 Hz run)', 'Simscape (40 Hz - 30 kHz run)', 'e_n = 10 nV \surd(1 + f_c/f), f_c = 100 Hz', 'datasheet "white" 10 nV/\surdHz'}, 'Location', 'northeast', 'Box', 'off');
ttl(f, 'Q8.3  Amplifier noise with a 100 Hz 1/f corner: the band you integrate decides the noise');
plot(ax(1), 100, 1e9*enw*sqrt(2), 'o', 'MarkerSize', 6, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
text(ax(1), 130, 1e9*enw*sqrt(2)*1.6, 'f_c: 1/f = white (\surd2 \times 10 nV)', 'FontSize', 7.8, 'Color', C('red'));
text(ax(1), 0.12, 6, sprintf('0.1-10 Hz: %.0f nV rms (white alone: %.0f nV)', 1e9*vlo, 1e9*enw*sqrt(9.9)), 'FontSize', 7.8, 'Color', C('red'), 'BackgroundColor', 'w');
text(ax(1), 300, 6, sprintf('1-10 kHz: %.0f nV rms', 1e9*vhi), 'FontSize', 7.8, 'Color', C('red'), 'BackgroundColor', 'w');
tt = (0:12000-1)'*5e-3;
plot(ax(2), tt, 1e9*yb(1:12000), 'Color', C('blue'), 'LineWidth', 0.8);
xlim(ax(2), [0 60]); ylim(ax(2), [-900 900]); ylabel(ax(2), '0.1-10 Hz band (nV)'); xlabel(ax(2), 'time (s)');
[mx, imx] = max(yb(1:12000));
mark(ax(2), tt(imx), 1e9*mx, sprintf('%.0f nV rms, %.2f µV p-p in 60 s: slow wander, not "hiss"', 1e9*std(yb), 1e6*(max(yb(1:12000)) - min(yb(1:12000)))), 0.04, 0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q8_3');
end

% =========================================================================
%  Q8.4  Burst ("popcorn") noise: random-telegraph steps on top of white noise, x101 amplifier
% =========================================================================
function q4(cfg)
m = newModel('q8_4_burst_noise');
T = 2; tau = 5e-3; dV = 5e-6; rng(4);
tk = 0; st = 0; tv = 0; yv = 0;
while tk < T
    tk = tk - tau*log(rand); st = 1 - st;
    tv = [tv tk tk + 1e-9]; yv = [yv (1-st)*dV st*dV]; %#ok<AGROW>
end
add(m, 'Vb', lib('CV')); w(m, 'Vb:R2', 'GND:L1');
drive(m, 'vb', 'Vb:R1', [tv' yv'], 'V');
nV(m, 'Vw', 10e-9, 50e-6, 61);
w(m, 'Vb:L1', 'Vw:R1');
opa(m, 'U1', 10e6);
add(m, 'R1', lib('R'), 'R', '1000'); add(m, 'R2', lib('R'), 'R', '100e3');
w(m, 'Vw:L1', 'U1:L1'); w(m, 'U1:L2', 'R1:L1'); w(m, 'R1:R1', 'GND:L1'); w(m, 'U1:L2', 'R2:L1'); w(m, 'R2:R1', 'U1:R1');
vMeas(m, 'vo', 'U1:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '50e-6');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
y = rs(sig(o, 'vo'), 50e-6, 25e-6);
[fq, d] = nsd(y/101, 2e4, 2^12);
nsw = sum(diff(yv(1:2:end)) ~= 0);
fprintf('transitions %d in %.0f s (mean dwell %.2f ms); output levels %.1f / %.1f uV; white part %.3g uV rms out\n', ...
    numel(tv(2:2:end)), T, 1e3*T/numel(tv(2:2:end)), 0, 101*dV*1e6, 101*10e-9*sqrt(1e4)*1e6);
fprintf('input-referred density: 10 Hz %.4g, 64 Hz %.4g, 1 kHz %.4g, 5 kHz %.4g nV/rtHz; RTS theory LF %.4g nV/rtHz, corner %.1f Hz\n', ...
    1e9*mean(d(fq > 8 & fq < 12)), 1e9*mean(d(fq > 55 & fq < 75)), 1e9*mean(d(fq > 900 & fq < 1100)), 1e9*mean(d(fq > 4500 & fq < 5500)), 1e9*sqrt(dV^2*tau/2), 1/(pi*tau));
[f, ax] = newFig(3, [1 0.9 1]);
tt = (0:numel(y)-1)'*50e-6*1e3;
plot(ax(1), tt, 1e3*y, 'Color', C('blue'), 'LineWidth', 0.6);
stairs(ax(1), tv*1e3, 1e3*101*yv, 'Color', C('orange'), 'LineWidth', 1.1);
xlim(ax(1), [0 100]); ylim(ax(1), [-0.45 0.95]); ylabel(ax(1), 'V_{out} (mV)'); xlabel(ax(1), 'time (ms)');
legend(ax(1), {'amplifier output (\times101)', 'hidden two-level "popcorn" step'}, 'Location', 'southoutside', 'Box', 'off', 'Orientation', 'horizontal');
ttl(f, 'Q8.4  Burst (popcorn) noise: random 5 µV steps (mean dwell 5 ms) under 10 nV/\surdHz white noise');
mark(ax(1), 30, 1e3*101*dV, sprintf('%.2f mV step at output = 5 µV at the input', 1e3*101*dV), 0.02, -0.45, C('orange'));
edges = linspace(-0.4, 0.9, 66); hc = histcounts(1e3*y, edges, 'Normalization', 'pdf');
bar(ax(2), (edges(1:end-1) + edges(2:end))/2, hc, 1, 'FaceColor', C('blue'), 'FaceAlpha', 0.4, 'EdgeColor', 'none');
xlim(ax(2), [-0.4 0.9]); ylabel(ax(2), 'pdf'); xlabel(ax(2), 'V_{out} (mV)');
[pk, ipk] = max(hc);
mark(ax(2), 1e3*101*dV, interp1((edges(1:end-1) + edges(2:end))/2, hc, 1e3*101*dV), 'two humps: bimodal, not Gaussian', 0.06, 0.1, C('blue'));
loglog(ax(3), fq(2:end), 1e9*d(2:end), 'Color', [C('blue') 0.7], 'LineWidth', 0.8);
ff = logspace(0, 4, 200);
loglog(ax(3), ff, 1e9*sqrt(dV^2*tau/2./(1 + (pi*ff*tau).^2) + (10e-9)^2), 'Color', C('dark'));
set(ax(3), 'XScale', 'log', 'YScale', 'log'); xlim(ax(3), [5 1e4]); ylim(ax(3), [5 500]);
ylabel(ax(3), 'input e_n (nV/\surdHz)'); xlabel(ax(3), 'frequency (Hz)');
text(ax(3), 7, 40, sprintf('flat to f = 1/(\\pi\\tau) = %.0f Hz, then 1/f^2 (-20 dB/dec in V)', 1/(pi*tau)), 'FontSize', 7.8, 'Color', C('dark'));
text(ax(3), 1500, 25, 'white 10 nV/\surdHz floor', 'FontSize', 7.8, 'Color', C('dark'));
footer(f, m); exportFig(f, cfg, 'q8_4');
end

% =========================================================================
%  Q8.5  50 Hz mains pickup through 1 pF of stray capacitance into 1 M and 10 k nodes
% =========================================================================
function q5(cfg)
m = newModel('q8_5_mains_pickup');
T = 0.1; mains_src(m, T);
Cv = [1e-12 1e-12 0.01e-12]; Rv = [1e6 1e4 1e6];
for k = 1:3
    c = sprintf('Cs%d', k); r = sprintf('R%d', k);
    add(m, c, lib('C'), 'c', sprintf('%.12g', Cv(k)), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    [ta, tb] = nR(m, r, Rv(k), 20e-6, 70 + k);
    w(m, 'Vs:L1', [c ':L1']); w(m, [c ':R1'], ta); w(m, tb, 'GND:L1');
    vMeas(m, sprintf('v%d', k), ta, 'GND:L1');
end
setSim(m, T, 'MaxStep', '5e-6');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t0 = 0.06; v = cell(1, 3); vr = zeros(1, 3); a50 = vr;
for k = 1:3
    s = sig(o, sprintf('v%d', k)); z = s.t >= t0; v{k} = s; tt = linspace(t0, T, 20001)'; yy = interp1(s.t, s.y, tt);
    vr(k) = sqrt(mean(yy.^2)); a50(k) = abs(2*mean(yy.*exp(-1j*2*pi*50*tt)))/sqrt(2);
    fprintf('case %d: total %.4g mV rms, 50 Hz part %.4g mV rms (theory %.4g mV)\n', k, 1e3*vr(k), 1e3*a50(k), 1e3*230*2*pi*50*Cv(k)*Rv(k));
end
[f, ax] = newFig(2, [1.1 1.1]); ms = @(t) (t - t0)*1e3;
s = v{1}; z = s.t >= t0;
plot(ax(1), ms(s.t(z)), 1e3*s.y(z), 'Color', C('red'));
xlim(ax(1), [0 40]); ylim(ax(1), [-160 160]); ylabel(ax(1), 'V_{node} (mV)');
ttl(f, 'Q8.5  230 V, 50 Hz coupling through 1 pF of stray capacitance into a high-impedance node');
[mx, imx] = max(s.y(z)); ts = s.t(z);
mark(ax(1), ms(ts(imx)), 1e3*mx, sprintf('1 M\\Omega node, 1 pF: %.1f mV rms of hum', 1e3*a50(1)), 0.04, 0.05, C('red'));
for k = 2:3
    s = v{k}; z = s.t >= t0; cl = {C('blue'), C('green')};
    plot(ax(2), ms(s.t(z)), 1e3*s.y(z), 'Color', cl{k-1}, 'LineWidth', 1.0);
end
xlim(ax(2), [0 40]); ylim(ax(2), [-1.6 1.6]); ylabel(ax(2), 'V_{node} (mV)'); xlabel(ax(2), 'time (ms)');
legend(ax(2), {'10 k\Omega node, same 1 pF', '1 M\Omega node behind a grounded shield (0.01 pF left)'}, 'Location', 'southoutside', 'Box', 'off', 'Orientation', 'horizontal');
s = v{2}; z = s.t >= t0; ts = s.t(z); [mx, imx] = max(s.y(z));
mark(ax(2), ms(ts(imx)), 1e3*mx, sprintf('%.2f mV rms: 100\\times lower impedance, 100\\times less hum', 1e3*a50(2)), 0.03, 0.08, C('blue'));
s = v{3}; z = s.t >= t0; ts = s.t(z); [mn, imn] = min(s.y(z));
mark(ax(2), ms(ts(imn)), 1e3*mn, sprintf('shielded: %.2f mV rms of 50 Hz', 1e3*a50(3)), 0.03, -0.1, C('green'));
footer(f, m); exportFig(f, cfg, 'q8_5');
end
% =========================================================================
%  Q8.6  SNR of a 2 uV, 100 Hz signal from a 5 k source, 4 nV/rtHz amplifier, 1 kHz bandwidth
% =========================================================================
function q6(cfg)
m = newModel('q8_6_snr');
Ts = 0.5e-3; T = 20;
add(m, 'Vsig', lib('CV')); w(m, 'Vsig:R2', 'GND:L1');
t = linspace(0, T, 200001)'; drive(m, 'vsig', 'Vsig:R1', [t 2e-6*sqrt(2)*sin(2*pi*100*t)], 'V');
[ta, tb] = nR(m, 'Rs', 5e3, Ts, 81); w(m, 'Vsig:L1', tb);
nV(m, 'En', 4e-9, Ts, 82); w(m, ta, 'En:R1');
vMeas(m, 'vin', 'En:L1', 'GND:L1'); vMeas(m, 'vsrc', ta, 'GND:L1');
setSim(m, T, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tt = (Ts/2:Ts:T)'; kB = 1.380649e-23; Tk = 298.15;
res = zeros(2, 3); nm = {'vsrc', 'vin'};
for k = 1:2
    y = interp1(sig(o, nm{k}).t, sig(o, nm{k}).y, tt); ph = exp(-1j*2*pi*100*tt);
    A = 2*mean(y.*ph); s = real(A*conj(ph)); n = y - s;
    res(k, :) = [abs(A)/sqrt(2) std(n) 20*log10(abs(A)/sqrt(2)/std(n))];
    if k == 2, yy = y; ss = s; end
end
fprintf('source only: signal %.4g uV, noise %.4g nV rms, SNR %.2f dB\n', 1e6*res(1,1), 1e9*res(1,2), res(1,3));
fprintf('with amp:    signal %.4g uV, noise %.4g nV rms, SNR %.2f dB; theory noise %.4g nV, SNR %.2f dB; NF %.2f dB\n', ...
    1e6*res(2,1), 1e9*res(2,2), res(2,3), 1e9*sqrt(4*kB*Tk*5e3 + 16e-18)*sqrt(1000), 20*log10(2e-6/(sqrt(4*kB*Tk*5e3 + 16e-18)*sqrt(1000))), res(1,3) - res(2,3));
[f, ax] = newFig(2, [1.2 1]);
ms = (tt - tt(1))*1e3;
plot(ax(1), ms, 1e6*yy, 'Color', [C('blue') 0.7], 'LineWidth', 0.7); plot(ax(1), ms, 1e6*ss, 'Color', C('red'));
xlim(ax(1), [0 50]); ylim(ax(1), [-4.5 4.5]); ylabel(ax(1), 'v_{in} (µV)'); xlabel(ax(1), 'time (ms)');
legend(ax(1), {'signal + source noise + amplifier noise (1 kHz bandwidth)', 'recovered 100 Hz component'}, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');
ttl(f, 'Q8.6  SNR of a 2 µV rms signal from a 5 k\Omega source with a 4 nV/\surdHz amplifier, B = 1 kHz');
mark(ax(1), 2.5, 1e6*2e-6*sqrt(2), sprintf('signal %.2f µV rms, noise %.0f nV rms: SNR = %.1f dB', 1e6*res(2,1), 1e9*res(2,2), res(2,3)), 0.04, 0.08, C('red'));
[fq, d] = nsd(yy - ss, 1/Ts, 2^11);
plot(ax(2), fq(2:end), 1e9*d(2:end), 'Color', [C('blue') 0.7], 'LineWidth', 0.8);
yline(ax(2), 1e9*sqrt(4*kB*Tk*5e3), ':', 'Color', C('gray'), 'LineWidth', 1.2);
yline(ax(2), 1e9*sqrt(4*kB*Tk*5e3 + 16e-18), 'Color', C('dark'), 'LineWidth', 1.2);
xlim(ax(2), [0 1000]); ylim(ax(2), [0 14]); ylabel(ax(2), 'noise (nV/\surdHz)'); xlabel(ax(2), 'frequency (Hz)');
mark(ax(2), 300, 1e9*sqrt(4*kB*Tk*5e3 + 16e-18), sprintf('total \\surd(9.07^2 + 4^2) = %.2f nV/\\surdHz', 1e9*sqrt(4*kB*Tk*5e3 + 16e-18)), 0.0, 0.25, C('dark'));
mark(ax(2), 20, 1e9*sqrt(4*kB*Tk*5e3), 'source alone: \surd(4kTR_s) = 9.07 nV/\surdHz', 0.03, -0.3, C('gray'));
footer(f, m); exportFig(f, cfg, 'q8_6');
end

% =========================================================================
%  Q8.7  Noise figure versus source resistance: en = 4 nV/rtHz, in = 1 pA/rtHz
% =========================================================================
function q7(cfg)
m = newModel('q8_7_noise_figure');
Ts = 10e-6; Rv = [100 1e3 4e3 20e3 100e3]; en = 4e-9; in = 1e-12;
for k = 1:numel(Rv)
    for a = 0:1
        b = sprintf('%d%d', k, a);
        [ta, tb] = nR(m, ['R' b], Rv(k), Ts, 100 + 2*k + a); w(m, tb, 'GND:L1');
        if a
            nI(m, ['I' b], in, Ts, 200 + k); w(m, ['I' b ':L1'], ta); w(m, ['I' b ':R1'], 'GND:L1');
            nV(m, ['E' b], en, Ts, 300 + k); w(m, ta, ['E' b ':R1']); vMeas(m, ['v' b], ['E' b ':L1'], 'GND:L1');
        else
            vMeas(m, ['v' b], ta, 'GND:L1');
        end
    end
end
setSim(m, 0.5, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
kB = 1.380649e-23; Tk = 298.15; B = 1/(2*Ts); NF = zeros(size(Rv)); dt = NF; ds = NF;
for k = 1:numel(Rv)
    s0 = rs(sig(o, sprintf('v%d0', k)), Ts, Ts/2); s1 = rs(sig(o, sprintf('v%d1', k)), Ts, Ts/2);
    ds(k) = std(s0)/sqrt(B); dt(k) = std(s1)/sqrt(B); NF(k) = 20*log10(dt(k)/ds(k));
    fprintf('Rs = %6.0f: source %.4g nV/rtHz, total %.4g nV/rtHz, NF %.2f dB (theory %.2f dB)\n', Rv(k), 1e9*ds(k), 1e9*dt(k), NF(k), ...
        10*log10(1 + (en^2 + in^2*Rv(k)^2)/(4*kB*Tk*Rv(k))));
end
RR = logspace(1.5, 5.5, 300); nft = 10*log10(1 + (en^2 + in^2*RR.^2)./(4*kB*Tk*RR));
[f, ax] = newFig(2, [1.1 1.1]);
loglog(ax(1), RR, 1e9*sqrt(4*kB*Tk*RR), ':', 'Color', C('gray'), 'LineWidth', 1.3);
loglog(ax(1), RR, 1e9*en*ones(size(RR)), '--', 'Color', C('blue'), 'LineWidth', 1.1);
loglog(ax(1), RR, 1e9*in*RR, '--', 'Color', C('orange'), 'LineWidth', 1.1);
loglog(ax(1), RR, 1e9*sqrt(4*kB*Tk*RR + en^2 + in^2*RR.^2), 'Color', C('dark'));
loglog(ax(1), Rv, 1e9*dt, 'o', 'MarkerSize', 7, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [30 3e5]); ylim(ax(1), [0.5 400]);
ylabel(ax(1), 'input noise (nV/\surdHz)');
legend(ax(1), {'source \surd(4kTR_s)', 'e_n = 4 nV/\surdHz', 'i_n R_s (i_n = 1 pA/\surdHz)', 'total', 'Simscape'}, 'Location', 'northwest', 'Box', 'off', 'NumColumns', 2);
ttl(f, 'Q8.7  Noise figure vs source resistance: lowest at R_s = e_n/i_n = 4 k\Omega');
set(ax(2), 'XScale', 'log'); semilogx(ax(2), RR, nft, 'Color', C('dark'));
semilogx(ax(2), Rv, NF, 'o', 'MarkerSize', 7, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
xlim(ax(2), [30 3e5]); ylim(ax(2), [0 16]); ylabel(ax(2), 'NF (dB)'); xlabel(ax(2), 'source resistance R_s (\Omega)');
mark(ax(2), Rv(3), NF(3), sprintf('R_s = 4 k\\Omega: NF = %.2f dB (minimum)', NF(3)), 0.0, 0.35, C('red'));
mark(ax(2), Rv(1), NF(1), sprintf('100 \\Omega: %.1f dB (e_n dominates)', NF(1)), 0.04, 0.2, C('red'));
mark(ax(2), Rv(5), NF(5), sprintf('100 k\\Omega: %.1f dB (i_n R_s dominates)', NF(5)), -0.04, 0.25, C('red'));
footer(f, m); exportFig(f, cfg, 'q8_7');
end

% =========================================================================
%  Q8.8  50 ohm receive chain: 6 dB of loss before vs after a 1 dB-NF, 20 dB LNA (Friis)
% =========================================================================
function q8(cfg)
kB = 1.380649e-23; Tk = 298.15; Ts = 5e-6;
en = sqrt((10^(1/10) - 1)*4*kB*Tk*12.5);
cases = {'lna', 'pad_lna', 'lna_pad'}; out = zeros(3, 2);
for c = 1:3
    m = newModel(['q8_8_friis_' cases{c}]);
    [ta, tb] = nR(m, 'Rs', 50, Ts, 401); w(m, tb, 'GND:L1'); node = ta; nn = 0;
    order = {{'lna'}, {'pad', 'lna'}, {'lna', 'pad'}}; ord = order{c};
    for j = 1:numel(ord)
        nn = nn + 1; p = sprintf('%d', nn);
        if strcmp(ord{j}, 'pad')
            [a1, b1] = nR(m, ['Pa' p], 150.48, Ts, 410 + nn); [a2, b2] = nR(m, ['Ps' p], 37.35, Ts, 420 + nn); [a3, b3] = nR(m, ['Pb' p], 150.48, Ts, 430 + nn);
            w(m, node, a1); w(m, b1, 'GND:L1'); w(m, node, a2); w(m, b2, a3); w(m, b3, 'GND:L1'); node = b2;
        else
            add(m, ['Rt' p], lib('R'), 'R', '50'); w(m, node, ['Rt' p ':L1']); w(m, ['Rt' p ':R1'], 'GND:L1');
            nV(m, ['En' p], en, Ts, 440 + nn); w(m, node, ['En' p ':R1']);
            opa(m, ['U' p], 1e10); add(m, ['Rf' p], lib('R'), 'R', '1900'); add(m, ['Rg' p], lib('R'), 'R', '100');
            w(m, ['En' p ':L1'], ['U' p ':L1']); w(m, ['U' p ':L2'], ['Rg' p ':L1']); w(m, ['Rg' p ':R1'], 'GND:L1');
            w(m, ['U' p ':L2'], ['Rf' p ':L1']); w(m, ['Rf' p ':R1'], ['U' p ':R1']);
            add(m, ['Ro' p], lib('R'), 'R', '50'); w(m, ['U' p ':R1'], ['Ro' p ':L1']); node = ['Ro' p ':R1'];
        end
    end
    add(m, 'RL', lib('R'), 'R', '50'); w(m, node, 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
    vMeas(m, 'vo', node, 'GND:L1');
    setSim(m, 0.2, 'MaxStep', sprintf('%.12g', Ts/4));
    o = sim(m); y1 = rs(sig(o, 'vo'), Ts, Ts/2);
    nb = find_system(m, 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^(P[asb]\dn|En\d)$');
    for j = 1:numel(nb), set_param(nb{j}, 'PSD', '0'); end
    o = sim(m); y0 = rs(sig(o, 'vo'), Ts, Ts/2);
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
    out(c, :) = [std(y1) std(y0)];
    fprintf('%-8s: output noise %.4g nV/rtHz, from source only %.4g nV/rtHz, NF %.2f dB\n', cases{c}, 1e9*std(y1)*sqrt(2*Ts), 1e9*std(y0)*sqrt(2*Ts), 20*log10(std(y1)/std(y0)));
end
NF = 20*log10(out(:, 1)./out(:, 2));
fprintf('Friis: pad first %.2f dB, LNA first %.2f dB\n', 10*log10(4 + (10^0.1 - 1)*4), 10*log10(10^0.1 + 3/100));
[f, ax] = newFig(1, 1.6);
bar(ax(1), 1:3, NF, 0.55, 'FaceColor', C('blue'), 'FaceAlpha', 0.75, 'EdgeColor', 'none');
th = [1, 10*log10(4 + (10^0.1 - 1)*4), 10*log10(10^0.1 + 3/100)];
plot(ax(1), 1:3, th, 'd', 'MarkerSize', 8, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
ax(1).XTick = 1:3; ax(1).XTickLabel = {'source \rightarrow LNA', 'source \rightarrow 6 dB pad \rightarrow LNA', 'source \rightarrow LNA \rightarrow 6 dB pad'};
xlim(ax(1), [0.4 3.6]); ylim(ax(1), [0 8.5]); ylabel(ax(1), 'system noise figure (dB)');
legend(ax(1), {'Simscape (noisy 50 \Omega source, pad resistors, LNA e_n)', 'Friis: F = F_1 + (F_2 - 1)/G_1'}, 'Location', 'northwest', 'Box', 'off');
for c = 1:3, text(ax(1), c, NF(c) + 0.45, sprintf('%.2f dB', NF(c)), 'HorizontalAlignment', 'center', 'FontSize', 9, 'Color', C('dark'), 'FontWeight', 'bold'); end
ttl(f, 'Q8.8  Where the loss goes: 6 dB of cable/pad loss before vs after a 1 dB NF, 20 dB LNA');
footer(f, 'q8_8_friis_*'); exportFig(f, cfg, 'q8_8');
end

% =========================================================================
%  Q8.9  Y-factor: a 1 k source resistor at 23 degC (hot) and in liquid nitrogen (cold)
% =========================================================================
function q9(cfg)
m = newModel('q8_9_y_factor');
Ts = 10e-6; Tc = [23 -196]; en = 1e-9;
for k = 1:2
    p = sprintf('%d', k);
    [ta, tb] = nR(m, ['R' p], 1e3, Ts, 500 + k, Tc(k)); w(m, tb, 'GND:L1');
    nV(m, ['E' p], en, Ts, 510 + k); w(m, ta, ['E' p ':R1']);
    vMeas(m, ['v' p], ['E' p ':L1'], 'GND:L1');
end
setSim(m, 1, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
kB = 1.380649e-23; B = 1/(2*Ts);
yh = rs(sig(o, 'v1'), Ts, Ts/2); yc = rs(sig(o, 'v2'), Ts, Ts/2);
Y = var(yh)/var(yc); Th = 296.15; Tl = 77.15; Te = (Th - Y*Tl)/(Y - 1);
fprintf('hot %.4g nV/rtHz, cold %.4g nV/rtHz, Y = %.3f (%.2f dB) -> Te = %.1f K (true %.1f K), NF = %.2f dB\n', ...
    1e9*std(yh)/sqrt(B), 1e9*std(yc)/sqrt(B), Y, 10*log10(Y), Te, en^2/(4*kB*1e3), 10*log10(1 + Te/290));
[f, ax] = newFig(2, [1 1.1]);
ms = (0:numel(yh)-1)'*Ts*1e3;
plot(ax(1), ms, 1e6*yh, 'Color', C('red'), 'LineWidth', 0.6); plot(ax(1), ms, 1e6*yc, 'Color', C('blue'), 'LineWidth', 0.6);
xlim(ax(1), [0 5]); ylim(ax(1), [-2.5 2.5]); ylabel(ax(1), 'v_{in} (µV)'); xlabel(ax(1), 'time (ms)');
legend(ax(1), {sprintf('source at 296 K: %.2f nV/\\surdHz', 1e9*std(yh)/sqrt(B)), sprintf('source at 77 K (LN_2): %.2f nV/\\surdHz', 1e9*std(yc)/sqrt(B))}, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');
ttl(f, 'Q8.9  Y-factor: measure total noise with the source hot and cold, then T_e = (T_h - Y T_c)/(Y - 1)');
TT = linspace(0, 320, 200); P = 4*kB*1e3*TT + en^2;
plot(ax(2), TT, 1e18*P, 'Color', C('dark'));
plot(ax(2), [Th Tl], 1e18*[var(yh) var(yc)]/B, 'o', 'MarkerSize', 7, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
plot(ax(2), -Te, 0, 's', 'MarkerSize', 7, 'MarkerFaceColor', C('orange'), 'MarkerEdgeColor', 'w');
plot(ax(2), [-Te Tl], [0 1e18*var(yc)/B], '--', 'Color', C('orange'), 'LineWidth', 1);
xlim(ax(2), [-60 330]); ylim(ax(2), [0 21]); ylabel(ax(2), 'noise power (nV^2/Hz)'); xlabel(ax(2), 'source temperature (K)');
mark(ax(2), Th, 1e18*var(yh)/B, sprintf('Y = P_{hot}/P_{cold} = %.2f (%.2f dB)', Y, 10*log10(Y)), -0.05, 0.08, C('red'));
mark(ax(2), -Te, 0, sprintf('line extrapolates to -T_e: T_e = %.1f K \\rightarrow NF = %.2f dB', Te, 10*log10(1 + Te/290)), 0.06, 0.35, C('orange'));
footer(f, m); exportFig(f, cfg, 'q8_9');
end

% =========================================================================
%  Q8.10  10 mOhm current shunt + 50 nV/rtHz amplifier: noise figure is huge, resolution is what counts
% =========================================================================
function q10(cfg)
m = newModel('q8_10_shunt_noise');
Ts = 50e-6; G = 50;
for a = 0:1
    p = sprintf('%d', a);
    nI(m, ['Id' p], 1e-15, Ts, 600 + a, 1.0);
    [ta, tb] = nR(m, ['Rsh' p], 0.01, Ts, 610 + a); w(m, ['Id' p ':L1'], ta); w(m, ['Id' p ':R1'], 'GND:L1'); w(m, tb, 'GND:L1');
    nV(m, ['E' p], a*50e-9 + (1 - a)*1e-15, Ts, 620 + a); w(m, ta, ['E' p ':R1']);
    opa(m, ['U' p], 1e8); add(m, ['Rf' p], lib('R'), 'R', num2str((G - 1)*1e3)); add(m, ['Rg' p], lib('R'), 'R', '1000');
    w(m, ['E' p ':L1'], ['U' p ':L1']); w(m, ['U' p ':L2'], ['Rg' p ':L1']); w(m, ['Rg' p ':R1'], 'GND:L1');
    w(m, ['U' p ':L2'], ['Rf' p ':L1']); w(m, ['Rf' p ':R1'], ['U' p ':R1']);
    vMeas(m, ['v' p], ['U' p ':R1'], 'GND:L1');
end
setSim(m, 1, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
kB = 1.380649e-23; Tk = 298.15; B = 1/(2*Ts);
y0 = rs(sig(o, 'v0'), Ts, 0.01 + Ts/2); y1 = rs(sig(o, 'v1'), Ts, 0.01 + Ts/2);
fprintf('Vout dc %.4f V; shunt-only out noise %.4g uV rms (%.4g pV/rtHz in), with amp %.4g uV rms (%.4g nV/rtHz in) -> %.3f mA rms; NF %.1f dB\n', ...
    mean(y1), 1e6*std(y0), 1e12*std(y0)/G/sqrt(B), 1e6*std(y1), 1e9*std(y1)/G/sqrt(B), 1e3*std(y1)/G/0.01, 20*log10(std(y1)/std(y0)));
fprintf('theory: shunt %.4g pV/rtHz; SNR at 1 A = %.1f dB\n', 1e12*sqrt(4*kB*Tk*0.01), 20*log10(0.5/std(y1)));
[f, ax] = newFig(2, [1 1]);
ms = (0:numel(y1)-1)'*Ts*1e3;
plot(ax(1), ms, 1e3*(y1 - mean(y1))/G/0.01, 'Color', C('blue'), 'LineWidth', 0.7);
xlim(ax(1), [0 50]); ylim(ax(1), [-2.5 2.5]); ylabel(ax(1), 'I_{noise} equiv. (mA)'); xlabel(ax(1), 'time (ms)');
ttl(f, 'Q8.10  1 A through a 10 m\Omega shunt, \times50 amplifier with 50 nV/\surdHz, 10 kHz bandwidth');
[mx, imx] = max(y1(1:1000) - mean(y1));
mark(ax(1), ms(imx), 1e3*mx/G/0.01, sprintf('amplifier e_n: %.0f µV rms out = %.2f mA rms of apparent current', 1e6*std(y1), 1e3*std(y1)/G/0.01), 0.04, 0.12, C('blue'));
plot(ax(2), ms, 1e6*(y0 - mean(y0)), 'Color', C('green'), 'LineWidth', 0.7);
xlim(ax(2), [0 50]); ylim(ax(2), [-0.3 0.3]); ylabel(ax(2), 'V_{out} noise (µV)'); xlabel(ax(2), 'time (ms)');
[mx, imx] = max(y0(1:1000) - mean(y0));
mark(ax(2), ms(imx), 1e6*mx, sprintf('noiseless amplifier: shunt Johnson noise only, %.3f µV rms out (12.8 pV/\\surdHz)', 1e6*std(y0)), 0.04, 0.12, C('green'));
footer(f, m); exportFig(f, cfg, 'q8_10');
end
% =========================================================================
%  T8.3 helper: common-emitter BJT stage with explicit noise sources
%  N paralleled NPNs (Simscape NPN block), each with r_bb' (Johnson), collector shot
%  noise sqrt(2qIc) and base shot noise sqrt(2qIb); emitter current-source biased and
%  bypassed; source resistance Rs (+ optional series filter resistor Rf), both noisy.
%  Returns the input-referred noise density (V/rtHz, 300 Hz-3 kHz) and the stage gain.
% =========================================================================
function [en_in, G, Icm] = bjt_noise(cfg, name, Ic, Rs, N, rbb, Rf, Ts)
q = 1.602177e-19; beta = 100;
m = newModel(name);
add(m, 'Vcc', lib('V'), 'v0', '10'); w(m, 'Vcc:R1', 'GND:L1');
add(m, 'Vee', lib('V'), 'v0', '10'); w(m, 'Vee:L1', 'GND:L1');
RC = 5/(N*Ic); add(m, 'RC', lib('R'), 'R', sprintf('%.12g', RC)); w(m, 'Vcc:L1', 'RC:L1');
add(m, 'Iee', elib('NI'), 'dc_current', sprintf('%.12g', N*Ic*(1 + 1/beta)));
w(m, 'Iee:L1', 'Vee:R1');
ve = -0.025693*log(Ic/1e-14) - Ic/beta*(Rs + Rf + rbb);
add(m, 'Ce', lib('C'), 'c', '10', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', sprintf('%.6f', ve));
w(m, 'Ce:R1', 'GND:L1');
add(m, 'Vt', lib('CV')); w(m, 'Vt:R2', 'GND:L1');
drive(m, 'vt', 'Vt:R1', [0 0; 1 0], 'V');
[ra, rb] = nR(m, 'Rs', max(Rs, 1e-3), Ts, 700); w(m, 'Vt:L1', rb); nodeIn = ra;
if Rf > 0
    [fa, fb] = nR(m, 'Rf', Rf, Ts, 701); w(m, nodeIn, fb); nodeIn = fa;
end
for k = 1:N
    p = sprintf('%d', k);
    add(m, ['Q' p], elib('NPN'), 'parameterization', '2', 'IS', '1e-14', 'BF', num2str(beta), 'C_BC', '0.1', 'C_BE', '0.1', 'RB', '0.001');
    [ba, bb] = nR(m, ['Rbb' p], rbb, Ts, 710 + k); w(m, nodeIn, bb); w(m, ba, ['Q' p ':L1']);
    w(m, 'RC:R1', ['Q' p ':R1']); w(m, 'Iee:R1', ['Q' p ':R2']); if k == 1, w(m, ['Q' p ':R2'], 'Ce:L1'); end
    nI(m, ['Inc' p], sqrt(2*q*Ic), Ts, 720 + k); w(m, ['Inc' p ':L1'], ['Q' p ':R1']); w(m, ['Inc' p ':R1'], ['Q' p ':R2']);
    nI(m, ['Inb' p], sqrt(2*q*Ic/beta), Ts, 730 + k); w(m, ['Inb' p ':L1'], ['Q' p ':L1']); w(m, ['Inb' p ':R1'], ['Q' p ':R2']);
end
vMeas(m, 'vc', 'RC:R1', 'GND:L1');
T = 0.35; setSim(m, T, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m); s = sig(o, 'vc');
y = rs(s, Ts, 0.05 + Ts/2); Icm = (10 - mean(y))/RC/N;
[fq, d] = nsd(y, 1/Ts, 2^12); dout = sqrt(mean(d(fq > 300 & fq < 3000).^2));
nb = find_system(m, 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^(Rsn|Rfn|Rbb\d+n|Inc\d+|Inb\d+)$');
for j = 1:numel(nb), set_param(nb{j}, 'PSD', '0'); end
t = linspace(0, T, 70001)'; assignin(get_param(m, 'ModelWorkspace'), 'u_vt', [t 1e-6*sin(2*pi*1000*t)]);
o = sim(m); s = sig(o, 'vc');
tt = linspace(0.1, T, 50001)'; yy = interp1(s.t, s.y, tt); yy = yy - mean(yy); G = abs(2*mean(yy.*exp(-1j*2*pi*1000*tt)))/1e-6;
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
en_in = dout/G;
end

function [en, in] = bjt_theory(Ic, rbb, N)
kB = 1.380649e-23; T = 298.15; q = 1.602177e-19; VT = kB*T/q;
en = sqrt(4*kB*T*rbb/N + VT^2*2*q./(N*Ic)); in = sqrt(2*q*N*Ic/100);
end

% =========================================================================
%  Q8.11  BJT e_n and i_n versus collector current (r_bb' = 100 ohm, beta = 100)
% =========================================================================
function q11(cfg)
Icv = [10e-6 100e-6 1e-3]; Ts = 20e-6; kB = 1.380649e-23; T = 298.15;
E = zeros(size(Icv)); I = E; G = E; Ica = E;
for k = 1:numel(Icv)
    [e0, G(k), Ica(k)] = bjt_noise(cfg, sprintf('q8_11_bjt_en_%duA', round(1e6*Icv(k))), Icv(k), 0, 1, 100, 0, Ts);
    e1 = bjt_noise(cfg, sprintf('q8_11_bjt_in_%duA', round(1e6*Icv(k))), Icv(k), 100e3, 1, 100, 0, Ts);
    E(k) = e0; I(k) = sqrt(max(e1^2 - e0^2 - 4*kB*T*1e5, 0))/1e5;
    [et, it] = bjt_theory(Icv(k), 100, 1);
    fprintf('Ic %6.0f uA (meas %.1f uA, gain %.1f): en %.3g nV/rtHz (theory %.3g), in %.3g pA/rtHz (theory %.3g)\n', ...
        1e6*Icv(k), 1e6*Ica(k), G(k), 1e9*E(k), 1e9*et, 1e12*I(k), 1e12*it);
end
II = logspace(-5.3, -2.7, 100); [et, it] = bjt_theory(II, 100, 1);
[f, ax] = newFig(1, 1.8);
yyaxis(ax(1), 'left');
loglog(ax(1), 1e6*II, 1e9*et, '-', 'Color', C('blue')); loglog(ax(1), 1e6*Icv, 1e9*E, 'o', 'MarkerSize', 7, 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w');
set(ax(1), 'YScale', 'log'); ylim(ax(1), [0.5 20]); ylabel(ax(1), 'e_n (nV/\surdHz)'); ax(1).YColor = C('blue');
yyaxis(ax(1), 'right');
loglog(ax(1), 1e6*II, 1e12*it, '-', 'Color', C('red')); loglog(ax(1), 1e6*Icv, 1e12*I, 's', 'MarkerSize', 7, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
set(ax(1), 'YScale', 'log'); ylim(ax(1), [0.05 5]); ylabel(ax(1), 'i_n (pA/\surdHz)'); ax(1).YColor = C('red');
set(ax(1), 'XScale', 'log'); xlim(ax(1), [5 2000]); xlabel(ax(1), 'collector current I_C (µA)');
legend(ax(1), {'e_n = \surd(4kTr_{bb''} + 2qI_C r_e^2)', 'Simscape e_n (R_s = 0)', 'i_n = \surd(2qI_C/\beta)', 'Simscape i_n (R_s = 100 k\Omega)'}, 'Location', 'north', 'Box', 'off', 'NumColumns', 2);
ttl(f, 'Q8.11  BJT input noise vs I_C (r_{bb''} = 100 \Omega, \beta = 100): e_n falls, i_n rises');
yyaxis(ax(1), 'left');
for k = 1:3
    text(ax(1), 1e6*Icv(k)*1.12, 1e9*E(k)*1.18, sprintf('%.2f nV', 1e9*E(k)), 'Color', C('blue'), 'FontSize', 7.8);
end
yyaxis(ax(1), 'right');
for k = 1:3
    text(ax(1), 1e6*Icv(k)*1.12, 1e12*I(k)*0.8, sprintf('%.2f pA', 1e12*I(k)), 'Color', C('red'), 'FontSize', 7.8);
end
text(ax(1), 7, 0.075, 'e_n floor at high I_C: \surd(4kT \times 100 \Omega) = 1.28 nV/\surdHz (r_{bb''})', 'Color', C('dark'), 'FontSize', 7.8);
footer(f, 'q8_11_bjt_en_*, q8_11_bjt_in_*'); exportFig(f, cfg, 'q8_11');
end

% =========================================================================
%  Q8.12  10 k source: choose I_C for lowest noise (optimum near V_T sqrt(beta)/R_s)
% =========================================================================
function q12(cfg)
Icv = [5e-6 25e-6 100e-6 1e-3]; Rs = 10e3; Ts = 20e-6; kB = 1.380649e-23; T = 298.15;
Et = zeros(size(Icv)); NF = Et;
for k = 1:numel(Icv)
    Et(k) = bjt_noise(cfg, sprintf('q8_12_bjt_rs10k_%duA', round(1e6*Icv(k))), Icv(k), Rs, 1, 100, 0, Ts);
    NF(k) = 20*log10(Et(k)/sqrt(4*kB*T*Rs));
    [et, it] = bjt_theory(Icv(k), 100, 1); tt = sqrt(et^2 + (it*Rs)^2 + 4*kB*T*Rs);
    fprintf('Ic %5.0f uA: total input %.3g nV/rtHz (theory %.3g), NF %.2f dB (theory %.2f)\n', 1e6*Icv(k), 1e9*Et(k), 1e9*tt, NF(k), 20*log10(tt/sqrt(4*kB*T*Rs)));
end
fprintf('Ic,opt = VT sqrt(beta)/Rs = %.1f uA\n', 1e6*kB*T/1.602177e-19*10/Rs);
II = logspace(-6, -2.5, 200); [et, it] = bjt_theory(II, 100, 1); tt = sqrt(et.^2 + (it*Rs).^2 + 4*kB*T*Rs);
[f, ax] = newFig(2, [1.2 1]);
loglog(ax(1), 1e6*II, 1e9*tt, 'Color', C('dark'));
loglog(ax(1), 1e6*II, 1e9*et, '--', 'Color', C('blue'), 'LineWidth', 1.1);
loglog(ax(1), 1e6*II, 1e9*it*Rs, '--', 'Color', C('red'), 'LineWidth', 1.1);
loglog(ax(1), 1e6*II, 1e9*sqrt(4*kB*T*Rs)*ones(size(II)), ':', 'Color', C('gray'), 'LineWidth', 1.3);
loglog(ax(1), 1e6*Icv, 1e9*Et, 'o', 'MarkerSize', 7, 'MarkerFaceColor', C('orange'), 'MarkerEdgeColor', 'w');
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [1 3000]); ylim(ax(1), [1 100]);
ylabel(ax(1), 'input noise (nV/\surdHz)');
legend(ax(1), {'total', 'e_n', 'i_n R_s', 'R_s = 10 k\Omega: 12.8 nV/\surdHz', 'Simscape'}, 'Location', 'north', 'Box', 'off', 'NumColumns', 3);
ttl(f, 'Q8.12  10 k\Omega source: noise vs BJT collector current, best near I_C = V_T\surd\beta/R_s = 26 µA');
set(ax(2), 'XScale', 'log');
semilogx(ax(2), 1e6*II, 20*log10(tt/sqrt(4*kB*T*Rs)), 'Color', C('dark'));
semilogx(ax(2), 1e6*Icv, NF, 'o', 'MarkerSize', 7, 'MarkerFaceColor', C('orange'), 'MarkerEdgeColor', 'w');
xlim(ax(2), [1 3000]); ylim(ax(2), [0 6]); ylabel(ax(2), 'NF (dB)'); xlabel(ax(2), 'collector current I_C (µA)');
mark(ax(2), 1e6*Icv(2), NF(2), sprintf('25 µA: NF = %.2f dB', NF(2)), 0.0, 0.45, C('orange'));
mark(ax(2), 1e6*Icv(4), NF(4), sprintf('1 mA ("more current = less noise"?): %.2f dB', NF(4)), -0.04, 0.2, C('orange'));
footer(f, 'q8_12_bjt_rs10k_*'); exportFig(f, cfg, 'q8_12');
end

% =========================================================================
%  Q8.13  8 ohm source (loudspeaker as microphone): r_bb', EMI series resistor, paralleling
% =========================================================================
function q13(cfg)
Ts = 20e-6; kB = 1.380649e-23; T = 298.15;
cfgs = {1, 0; 1, 100; 4, 10}; lab = {'1 BJT, no filter', '1 BJT + 100 \Omega EMI resistor', '4 BJTs + 10 \Omega + bead'};
E = zeros(1, 3);
for k = 1:3
    E(k) = bjt_noise(cfg, sprintf('q8_13_speaker_mic_%d', k), 10e-3, 8, cfgs{k, 1}, 40, cfgs{k, 2}, Ts);
    [et, it] = bjt_theory(10e-3, 40, cfgs{k, 1});
    th = sqrt(et^2 + (it*(8 + cfgs{k, 2}))^2 + 4*kB*T*(8 + cfgs{k, 2}));
    fprintf('%-28s: input noise %.3g nV/rtHz (theory %.3g), NF %.2f dB\n', lab{k}, 1e9*E(k), 1e9*th, 20*log10(E(k)/sqrt(4*kB*T*8)));
end
[f, ax] = newFig(1, 1.6);
b = bar(ax(1), 1:3, 1e9*E, 0.55, 'FaceColor', C('blue'), 'FaceAlpha', 0.75, 'EdgeColor', 'none');
yline(ax(1), 1e9*sqrt(4*kB*T*8), ':', 'Color', C('red'), 'LineWidth', 1.4);
ax(1).XTick = 1:3; ax(1).XTickLabel = lab; xlim(ax(1), [0.4 3.6]); ylim(ax(1), [0 2]);
ylabel(ax(1), 'input noise (nV/\surdHz)');
for k = 1:3, text(ax(1), k, 1e9*E(k) + 0.08, sprintf('%.2f nV/\\surdHz, NF %.1f dB', 1e9*E(k), 20*log10(E(k)/sqrt(4*kB*T*8))), 'HorizontalAlignment', 'center', 'FontSize', 8.5, 'Color', C('dark'), 'FontWeight', 'bold'); end
text(ax(1), 0.5, 1e9*sqrt(4*kB*T*8) + 0.06, '8 \Omega source: 0.36 nV/\surdHz', 'Color', C('red'), 'FontSize', 7.8);
ttl(f, 'Q8.13  8 \Omega source, BJTs at 10 mA (r_{bb''} = 40 \Omega): every series ohm counts');
footer(f, 'q8_13_speaker_mic_*'); exportFig(f, cfg, 'q8_13');
end

% =========================================================================
%  Q8.14  BJT current sink, 1 mA: output noise current versus emitter degeneration
% =========================================================================
function q14(cfg)
q = 1.602177e-19; kB = 1.380649e-23; T = 298.15; VT = kB*T/q; Ts = 20e-6;
REv = [0 100 1000 10000]; Ion = zeros(size(REv)); Idc = Ion;
for k = 1:numel(REv)
    m = newModel(sprintf('q8_14_current_sink_RE%d', REv(k)));
    vb = VT*log(1e-3/1e-14) + 1e-3*REv(k);
    add(m, 'Vb', lib('V'), 'v0', sprintf('%.6f', vb)); w(m, 'Vb:R1', 'GND:L1');
    add(m, 'Vcc', lib('V'), 'v0', '15'); w(m, 'Vcc:R1', 'GND:L1');
    add(m, 'Q', elib('NPN'), 'parameterization', '2', 'IS', '1e-14', 'BF', '100', 'C_BC', '0.1', 'C_BE', '0.1', 'RB', '0.001');
    w(m, 'Vb:L1', 'Q:L1');
    iMeas(m, 'io', 'Vcc:L1', 'Q:R1');
    nI(m, 'Inc', sqrt(2*q*1e-3), Ts, 801); w(m, 'Inc:L1', 'Q:R1'); w(m, 'Inc:R1', 'Q:R2');
    if REv(k) > 0
        [ea, eb] = nR(m, 'RE', REv(k), Ts, 802); w(m, 'Q:R2', ea); w(m, eb, 'GND:L1');
    else
        w(m, 'Q:R2', 'GND:L1');
    end
    setSim(m, 0.3, 'MaxStep', sprintf('%.12g', Ts/4));
    o = sim(m); y = rs(sig(o, 'io'), Ts, 0.05 + Ts/2);
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
    [fq, d] = nsd(y, 1/Ts, 2^12); Ion(k) = sqrt(mean(d(fq > 300 & fq < 3000).^2)); Idc(k) = mean(y);
    re = VT/Idc(k);
    th = sqrt(2*q*Idc(k)*(re/(re + REv(k)))^2 + (REv(k) > 0)*4*kB*T/max(REv(k), 1)*(REv(k)/(re + REv(k)))^2);
    fprintf('RE %5.0f: Idc %.4g mA, output noise %.3g pA/rtHz (theory %.3g), I*RE = %.3g V\n', REv(k), 1e3*Idc(k), 1e12*Ion(k), 1e12*th, Idc(k)*REv(k));
end
[f, ax] = newFig(1, 1.6);
x = 1:numel(REv);
bar(ax(1), x, 1e12*Ion, 0.55, 'FaceColor', C('blue'), 'FaceAlpha', 0.75, 'EdgeColor', 'none');
yline(ax(1), 1e12*sqrt(2*q*1e-3), ':', 'Color', C('red'), 'LineWidth', 1.4);
ax(1).XTick = x; ax(1).XTickLabel = {'R_E = 0', 'R_E = 100 \Omega (0.1 V)', 'R_E = 1 k\Omega (1 V)', 'R_E = 10 k\Omega (10 V)'};
xlim(ax(1), [0.4 4.6]); ylim(ax(1), [0 21]); ylabel(ax(1), 'output noise current (pA/\surdHz)');
for k = x, text(ax(1), k, 1e12*Ion(k) + 0.8, sprintf('%.2f pA/\\surdHz', 1e12*Ion(k)), 'HorizontalAlignment', 'center', 'FontSize', 9, 'Color', C('dark'), 'FontWeight', 'bold'); end
text(ax(1), 2.6, 1e12*sqrt(2*q*1e-3) + 0.7, 'full shot noise of 1 mA: \surd(2qI) = 17.9 pA/\surdHz', 'Color', C('red'), 'FontSize', 7.8);
text(ax(1), 2.6, 15, 'with I R_E >> 2kT/q the output noise \rightarrow \surd(4kT/R_E)', 'Color', C('dark'), 'FontSize', 7.8);
ttl(f, 'Q8.14  1 mA BJT current sink: emitter degeneration suppresses shot noise');
footer(f, 'q8_14_current_sink_RE*'); exportFig(f, cfg, 'q8_14');
end

% =========================================================================
%  Q8.15  From noise-figure "datasheet" points back to e_n and i_n (I_C = 100 uA)
% =========================================================================
function q15(cfg)
Ts = 20e-6; kB = 1.380649e-23; T = 298.15; Rv = [100 1e3 10e3 100e3 1e6]; NF = zeros(size(Rv)); Et = NF;
for k = 1:numel(Rv)
    Et(k) = bjt_noise(cfg, sprintf('q8_15_nf_vs_rs_%d', k), 100e-6, Rv(k), 1, 100, 0, Ts);
    NF(k) = 20*log10(Et(k)/sqrt(4*kB*T*Rv(k)));
end
% step 3: invert two points (lowest and highest Rs)
en = sqrt(Et(1)^2 - 4*kB*T*Rv(1)); in = sqrt(Et(end)^2 - 4*kB*T*Rv(end) - en^2)/Rv(end);
[et, it] = bjt_theory(100e-6, 100, 1);
fprintf('NF (dB) at Rs = 100,1k,10k,100k,1M: %s\n', sprintf('%.2f ', NF));
fprintf('extracted en %.3g nV/rtHz (model %.3g), in %.3g pA/rtHz (model %.3g), Rs,opt = %.3g k, NFmin %.2f dB\n', ...
    1e9*en, 1e9*et, 1e12*in, 1e12*it, 1e-3*en/in, 10*log10(1 + 2*en*in/(4*kB*T)));
RR = logspace(1.5, 6.5, 300); nfc = 10*log10(1 + (en^2 + (in*RR).^2)./(4*kB*T*RR));
[f, ax] = newFig(1, 1.6);
set(ax(1), 'XScale', 'log');
semilogx(ax(1), RR, nfc, 'Color', C('dark'));
semilogx(ax(1), Rv, NF, 'o', 'MarkerSize', 8, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
xlim(ax(1), [30 3e6]); ylim(ax(1), [0 14]); ylabel(ax(1), 'NF (dB)'); xlabel(ax(1), 'source resistance R_s (\Omega)');
legend(ax(1), {sprintf('rebuilt from e_n = %.2f nV/\\surdHz, i_n = %.2f pA/\\surdHz', 1e9*en, 1e12*in), 'Simscape "datasheet" points, I_C = 100 µA'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), Rv(1), NF(1), sprintf('100 \\Omega: %.1f dB \\rightarrow e_n', NF(1)), 0.05, 0.05, C('red'));
mark(ax(1), Rv(end), NF(end), sprintf('1 M\\Omega: %.1f dB \\rightarrow i_n', NF(end)), -0.05, 0.05, C('red'));
mark(ax(1), en/in, 10*log10(1 + 2*en*in/(4*kB*T)), sprintf('minimum %.2f dB at R_s = e_n/i_n = %.1f k\\Omega', 10*log10(1 + 2*en*in/(4*kB*T)), 1e-3*en/in), 0.0, 0.3, C('dark'));
ttl(f, 'Q8.15  Reading NF vs R_s backwards: low-R_s NF gives e_n, high-R_s NF gives i_n');
footer(f, 'q8_15_nf_vs_rs_*'); exportFig(f, cfg, 'q8_15');
end
% =========================================================================
%  T8.4 helper: noisy source resistance Rs (temperature T) into an amplifier input
%  modelled by e_n (series) and i_n (+ dc gate/base current idc) at the input node.
%  Logs the amplifier input-referred voltage as 'v<tag>'.
% =========================================================================
function amp_branch(m, tag, Rs, en, in, Ts, seed, T, idc)
if nargin < 8, T = 25; end
if nargin < 9, idc = 0; end
[ta, tb] = nR(m, ['R' tag], Rs, Ts, seed, T); w(m, tb, 'GND:L1');
if in > 0 || idc ~= 0
    nI(m, ['I' tag], max(in, 1e-20), Ts, seed + 1, idc); w(m, ['I' tag ':L1'], ta); w(m, ['I' tag ':R1'], 'GND:L1');
end
if en > 0
    nV(m, ['E' tag], en, Ts, seed + 2); w(m, ta, ['E' tag ':R1']); vMeas(m, ['v' tag], ['E' tag ':L1'], 'GND:L1');
else
    vMeas(m, ['v' tag], ta, 'GND:L1');
end
end

% =========================================================================
%  Q8.16  BJT (1 nV, 1.8 pA) versus JFET (4 nV, 5 fA) total input noise versus source resistance
% =========================================================================
function q16(cfg)
m = newModel('q8_16_bjt_vs_jfet');
Ts = 10e-6; Rv = [100 1e3 1e4 1e5 1e6 1e7]; amps = [1e-9 1.8e-12; 4e-9 5e-15];
for k = 1:numel(Rv)
    for a = 1:2, amp_branch(m, sprintf('%d%d', k, a), Rv(k), amps(a, 1), amps(a, 2), Ts, 900 + 10*k + 3*a); end
end
setSim(m, 0.5, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
kB = 1.380649e-23; T = 298.15; B = 1/(2*Ts); D = zeros(2, numel(Rv));
for k = 1:numel(Rv)
    for a = 1:2, D(a, k) = std(rs(sig(o, sprintf('v%d%d', k, a)), Ts, Ts/2))/sqrt(B); end
    fprintf('Rs %8.0f: source %.4g, BJT total %.4g (NF %.2f dB), JFET total %.4g nV/rtHz (NF %.2f dB)\n', Rv(k), 1e9*sqrt(4*kB*T*Rv(k)), ...
        1e9*D(1,k), 20*log10(D(1,k)/sqrt(4*kB*T*Rv(k))), 1e9*D(2,k), 20*log10(D(2,k)/sqrt(4*kB*T*Rv(k))));
end
RR = logspace(1.5, 7.5, 300); tot = @(a) sqrt(4*kB*T*RR + amps(a,1)^2 + (amps(a,2)*RR).^2);
d = tot(1) - tot(2); ix = find(diff(sign(d)) ~= 0, 1); Rx = RR(ix);
fprintf('crossover Rs = %.3g k (BJT better below)\n', Rx/1e3);
[f, ax] = newFig(1, 1.8);
loglog(ax(1), RR, 1e9*sqrt(4*kB*T*RR), ':', 'Color', C('gray'), 'LineWidth', 1.3);
loglog(ax(1), RR, 1e9*tot(1), 'Color', C('blue')); loglog(ax(1), RR, 1e9*tot(2), 'Color', C('red'));
loglog(ax(1), Rv, 1e9*D(1,:), 'o', 'MarkerSize', 7, 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w');
loglog(ax(1), Rv, 1e9*D(2,:), 's', 'MarkerSize', 7, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [30 3e7]); ylim(ax(1), [0.5 2e4]);
ylabel(ax(1), 'total input noise (nV/\surdHz)'); xlabel(ax(1), 'source resistance R_s (\Omega)');
legend(ax(1), {'source alone \surd(4kTR_s)', 'BJT: e_n 1 nV/\surdHz, i_n 1.8 pA/\surdHz', 'JFET: e_n 4 nV/\surdHz, i_n 5 fA/\surdHz', 'Simscape BJT', 'Simscape JFET'}, 'Location', 'northwest', 'Box', 'off');
plot(ax(1), Rx, 1e9*interp1(RR, tot(1), Rx), 'd', 'MarkerSize', 8, 'MarkerFaceColor', C('orange'), 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
text(ax(1), Rx*1.4, 1e9*interp1(RR, tot(1), Rx)*0.6, sprintf('crossover %.1f k\\Omega', Rx/1e3), 'Color', C('orange'), 'FontSize', 8);
text(ax(1), 150, 0.75, sprintf('100 \\Omega: BJT %.2f, JFET %.2f nV/\\surdHz', 1e9*D(1,1), 1e9*D(2,1)), 'Color', C('dark'), 'FontSize', 7.8);
text(ax(1), 2e5, 1.5e4*0.5, sprintf('1 M\\Omega: BJT %.0f, JFET %.0f nV/\\surdHz', 1e9*D(1,5), 1e9*D(2,5)), 'Color', C('dark'), 'FontSize', 7.8);
ttl(f, 'Q8.16  BJT vs JFET input stage: total input noise vs source resistance');
footer(f, m); exportFig(f, cfg, 'q8_16');
end

% =========================================================================
%  Q8.17  JFET input on a 10 G source: gate leakage (shot noise and offset) at 25 vs 85 degC
% =========================================================================
function q17(cfg)
m = newModel('q8_17_jfet_leakage_temp');
q = 1.602177e-19; Ts = 1e-3; Tc = [25 85]; Ig = 1e-12*2.^((Tc - 25)/10);
for k = 1:2
    amp_branch(m, sprintf('%d', k), 10e9, 5e-9, sqrt(2*q*Ig(k)), Ts, 950 + 5*k, Tc(k), Ig(k));
end
setSim(m, 40, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
kB = 1.380649e-23; B = 1/(2*Ts); D = zeros(1, 2); Vo = D; y = cell(1, 2);
for k = 1:2
    y{k} = rs(sig(o, sprintf('v%d', k)), Ts, 2 + Ts/2); D(k) = std(y{k})/sqrt(B); Vo(k) = mean(y{k});
    jn = sqrt(4*kB*(Tc(k) + 273.15)*1e10); sh = sqrt(2*q*Ig(k))*1e10;
    fprintf('%2d degC: Ig %.4g pA, offset %.4g V, noise %.4g uV/rtHz (Johnson %.4g, shot*Rs %.4g, en 0.005)\n', Tc(k), 1e12*Ig(k), Vo(k), 1e6*D(k), 1e6*jn, 1e6*sh);
end
[f, ax] = newFig(2, [1.1 1]);
tt = (0:numel(y{1})-1)'*Ts;
plot(ax(1), tt, y{1}, 'Color', C('blue'), 'LineWidth', 0.6); plot(ax(1), tt, y{2}, 'Color', C('red'), 'LineWidth', 0.6);
xlim(ax(1), [0 30]); ylim(ax(1), [-0.15 0.85]); ylabel(ax(1), 'amplifier input (V)'); xlabel(ax(1), 'time (s)');
legend(ax(1), {'25 °C: I_G = 1 pA', '85 °C: I_G = 64 pA (doubles every 10 °C)'}, 'Location', 'northwest', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 20, Vo(2), sprintf('offset I_G R_s = %.2f V', Vo(2)), 0.03, -0.18, C('red'));
mark(ax(1), 8, Vo(1), sprintf('offset %.3f V', Vo(1)), 0.03, 0.22, C('blue'));
ttl(f, 'Q8.17  JFET input, 10 G\Omega source: gate leakage grows 64\times from 25 °C to 85 °C');
b = bar(ax(2), [1 2], 1e6*[sqrt(4*kB*298.15*1e10) sqrt(4*kB*358.15*1e10); 1e10*sqrt(2*q*Ig(1)) 1e10*sqrt(2*q*Ig(2)); D(1) D(2)]', 'grouped');
b(1).FaceColor = C('gray'); b(2).FaceColor = C('orange'); b(3).FaceColor = C('blue');
ax(2).XTick = [1 2]; ax(2).XTickLabel = {'25 °C', '85 °C'}; ylabel(ax(2), 'noise (µV/\surdHz)'); ylim(ax(2), [0 60]);
legend(ax(2), {'Johnson of 10 G\Omega', 'gate shot noise \times R_s', 'Simscape total'}, 'Location', 'northwest', 'Box', 'off');
for k = 1:2, text(ax(2), k + 0.22, 1e6*D(k) + 3, sprintf('%.1f', 1e6*D(k)), 'HorizontalAlignment', 'center', 'FontSize', 8.5, 'Color', C('blue')); end
footer(f, m); exportFig(f, cfg, 'q8_17');
end

% =========================================================================
%  Q8.18  Battery-powered front end, 1 k source: input noise versus bias current (power)
% =========================================================================
function q18(cfg)
Icv = [10e-6 100e-6 1e-3]; Ts = 20e-6; kB = 1.380649e-23; T = 298.15; Et = zeros(size(Icv));
for k = 1:numel(Icv)
    Et(k) = bjt_noise(cfg, sprintf('q8_18_battery_frontend_%duA', round(1e6*Icv(k))), Icv(k), 1e3, 1, 100, 0, Ts);
    fprintf('Ic %5.0f uA: P(3 V) %.3g mW, input noise %.3g nV/rtHz, NF %.2f dB, 230 mAh coin cell life %.0f h\n', 1e6*Icv(k), 3*Icv(k)*1e3, ...
        1e9*Et(k), 20*log10(Et(k)/sqrt(4*kB*T*1e3)), 0.23/Icv(k));
end
fprintf('Ic,opt for 1k = %.0f uA\n', 1e6*0.025693*10/1e3);
[f, ax] = newFig(1, 1.6);
yyaxis(ax(1), 'left');
semilogx(ax(1), 1e6*Icv, 1e9*Et, 'o-', 'MarkerSize', 7, 'MarkerFaceColor', C('blue'), 'Color', C('blue'));
ylim(ax(1), [0 8]); ylabel(ax(1), 'input noise, 1 k\Omega source (nV/\surdHz)'); ax(1).YColor = C('blue');
yyaxis(ax(1), 'right');
semilogx(ax(1), 1e6*Icv, 0.23./Icv, 's--', 'MarkerSize', 7, 'MarkerFaceColor', C('red'), 'Color', C('red'));
set(ax(1), 'YScale', 'log'); ylim(ax(1), [100 1e5]); ylabel(ax(1), 'CR2032 (230 mAh) life (h)'); ax(1).YColor = C('red');
set(ax(1), 'XScale', 'log'); xlim(ax(1), [5 2000]); xlabel(ax(1), 'input-stage bias current (µA)');
yyaxis(ax(1), 'left');
yline(ax(1), 1e9*sqrt(4*kB*T*1e3), ':', 'Color', C('gray'), 'LineWidth', 1.3);
for k = 1:3, text(ax(1), 1e6*Icv(k)*(1.15 - 0.9*(k == 3)), 1e9*Et(k) + 0.45 + 0.6*(k == 3), sprintf('%.2f nV/\\surdHz, NF %.1f dB', 1e9*Et(k), 20*log10(Et(k)/sqrt(4*kB*T*1e3))), 'Color', C('blue'), 'FontSize', 7.8, 'HorizontalAlignment', 'left'); end
text(ax(1), 6, 1e9*sqrt(4*kB*T*1e3) - 0.4, '1 k\Omega source: 4.06 nV/\surdHz', 'Color', C('gray'), 'FontSize', 7.8);
ttl(f, 'Q8.18  Battery sensor front end: noise vs bias current (and coin-cell life) for a 1 k\Omega source');
footer(f, 'q8_18_battery_frontend_*'); exportFig(f, cfg, 'q8_18');
end

% =========================================================================
%  Q8.19  Four paralleled BJTs with V_BE mismatch: current sharing vs emitter ballast resistors
% =========================================================================
function q19(cfg)
dv = [-6 -2 2 6]*1e-3; ISv = 1e-14*exp(-dv/0.025693); Rb = [0 1 4.7]; Ish = zeros(numel(Rb), 4);
for r = 1:numel(Rb)
    m = newModel(sprintf('q8_19_parallel_ballast_%d', r));
    add(m, 'Vcc', lib('V'), 'v0', '5'); w(m, 'Vcc:R1', 'GND:L1');
    add(m, 'Vb', lib('V'), 'v0', '0.7'); w(m, 'Vb:R1', 'GND:L1');
    add(m, 'Iee', elib('NI'), 'dc_current', '0.0404');
    add(m, 'Vee', lib('V'), 'v0', '5'); w(m, 'Vee:L1', 'GND:L1'); w(m, 'Iee:L1', 'Vee:R1');
    for k = 1:4
        p = sprintf('%d', k);
        add(m, ['Q' p], elib('NPN'), 'parameterization', '2', 'IS', sprintf('%.6g', ISv(k)), 'BF', '100', 'C_BC', '0.1', 'C_BE', '0.1', 'RB', '0.001');
        w(m, 'Vb:L1', ['Q' p ':L1']); iMeas(m, ['ic' p], 'Vcc:L1', ['Q' p ':R1']);
        if Rb(r) > 0
            add(m, ['Re' p], lib('R'), 'R', num2str(Rb(r))); w(m, ['Q' p ':R2'], ['Re' p ':L1']); w(m, 'Iee:R1', ['Re' p ':R1']);
        else
            w(m, 'Iee:R1', ['Q' p ':R2']);
        end
    end
    setSim(m, 1e-3);
    o = sim(m);
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
    for k = 1:4, s = sig(o, sprintf('ic%d', k)); Ish(r, k) = s.y(end); end
    fprintf('Rballast %.1f ohm: currents %s mA (max/min %.2f); ballast noise %.3g nV/rtHz, emitter drop %.0f mV\n', Rb(r), ...
        sprintf('%.2f ', 1e3*Ish(r, :)), max(Ish(r,:))/min(Ish(r,:)), 1e9*sqrt(4*1.380649e-23*298.15*Rb(r)/4), 1e3*0.01*Rb(r));
end
[f, ax] = newFig(1, 1.6);
b = bar(ax(1), 1:3, 1e3*Ish, 'grouped'); cl = {C('blue'), C('green'), C('orange'), C('red')};
for k = 1:4, b(k).FaceColor = cl{k}; b(k).EdgeColor = 'none'; end
yline(ax(1), 10, ':', 'Color', C('dark'), 'LineWidth', 1.2);
ax(1).XTick = 1:3; ax(1).XTickLabel = {'no ballast', '1 \Omega each (10 mV drop)', '4.7 \Omega each (47 mV drop)'};
ylabel(ax(1), 'collector current (mA)'); ylim(ax(1), [0 24]);
legend(ax(1), {'\DeltaV_{BE} = -6 mV', '-2 mV', '+2 mV', '+6 mV'}, 'Location', 'northeast', 'Box', 'off', 'NumColumns', 4);
for r = 1:3, text(ax(1), r, 15, sprintf('max/min = %.2f', max(Ish(r,:))/min(Ish(r,:))), 'HorizontalAlignment', 'center', 'FontSize', 8.5, 'Color', C('dark')); end
ttl(f, 'Q8.19  Four paralleled BJTs (40 mA total), V_{BE} spread \pm6 mV: emitter ballast forces sharing');
footer(f, 'q8_19_parallel_ballast_*'); exportFig(f, cfg, 'q8_19');
end

% =========================================================================
%  Q8.20  10 ohm source, amplifier 2 nV/rtHz + 0.5 pA/rtHz: direct vs 1:10 step-up transformer
% =========================================================================
function q20(cfg)
m = newModel('q8_20_transformer_stepup');
Ts = 50e-6; T = 2; t = linspace(0, T, 400001)';
for a = 1:2
    p = sprintf('%d', a);
    add(m, ['Vs' p], lib('CV')); w(m, ['Vs' p ':R2'], 'GND:L1');
    drive(m, ['vs' p], ['Vs' p ':R1'], [t 1e-6*sqrt(2)*sin(2*pi*1000*t)], 'V');
    [ta, tb] = nR(m, ['Rs' p], 10, Ts, 960 + a); w(m, ['Vs' p ':L1'], tb); node = ta;
    if a == 2
        add(m, 'T1', lib('IT'), 'n', '0.1'); w(m, node, 'T1:L1'); w(m, 'T1:L2', 'GND:L1'); w(m, 'T1:R2', 'GND:L1'); node = 'T1:R1';
    end
    nI(m, ['In' p], 0.5e-12, Ts, 970 + a); w(m, ['In' p ':L1'], node); w(m, ['In' p ':R1'], 'GND:L1');
    nV(m, ['En' p], 2e-9, Ts, 980 + a); w(m, node, ['En' p ':R1']); vMeas(m, ['v' p], ['En' p ':L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
kB = 1.380649e-23; Tk = 298.15; tt = (0.1 + Ts/2:Ts:T)'; ph = exp(-1j*2*pi*1000*tt); R = zeros(2, 4); yy = cell(1, 2);
for a = 1:2
    s = sig(o, sprintf('v%d', a)); y = interp1(s.t, s.y, tt); A = 2*mean(y.*ph); sg = real(A*conj(ph)); n = y - sg; yy{a} = y;
    gain = abs(A)/(1e-6*sqrt(2)); dn = std(n)*sqrt(2*Ts);
    R(a, :) = [gain abs(A)/sqrt(2) std(n) 20*log10(abs(A)/sqrt(2)/std(n))];
    fprintf('case %d: signal gain %.3f, signal %.4g uV rms, noise %.4g uV rms (%.4g nV/rtHz, %.4g nV/rtHz at source), SNR %.2f dB, NF %.2f dB\n', a, gain, 1e6*R(a,2), 1e6*R(a,3), 1e9*dn, 1e9*dn/gain, R(a,4), 20*log10(dn/gain/sqrt(4*kB*Tk*10)));
end
[f, ax] = newFig(2, [1 1]);
ms = (tt - tt(1))*1e3;
plot(ax(1), ms, 1e6*yy{1}, 'Color', C('red'), 'LineWidth', 0.7);
xlim(ax(1), [0 10]); ylim(ax(1), [-6 6]); ylabel(ax(1), 'amp input (µV)');
mark(ax(1), 0.25, 1.4, sprintf('direct: 1 µV signal under %.2f µV noise, SNR %.1f dB', 1e6*R(1,3), R(1,4)), 0.03, 0.3, C('red'));
plot(ax(2), ms, 1e6*yy{2}, 'Color', C('blue'), 'LineWidth', 0.7);
xlim(ax(2), [0 10]); ylim(ax(2), [-25 25]); ylabel(ax(2), 'amp input (µV)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 0.25, 14, sprintf('1:10 transformer: signal \\times10, SNR %.1f dB (+%.1f dB)', R(2,4), R(2,4) - R(1,4)), 0.03, 0.25, C('blue'));
ttl(f, 'Q8.20  10 \Omega source, 1 µV at 1 kHz, amplifier 2 nV/\surdHz + 0.5 pA/\surdHz, B = 10 kHz');
footer(f, m); exportFig(f, cfg, 'q8_20');
end
% =========================================================================
%  T8.5 helper: op-amp with input noise sources (e_n at +in, i_n at both inputs)
%  Builds op-amp 'U<p>' and returns the names of its +in node (after e_n) and -in node.
% =========================================================================
function [pin, nin] = noisy_opamp(m, p, en, in, Ts, seed, gbw)
if nargin < 7, gbw = 1e8; end
opa(m, ['U' p], gbw);
nV(m, ['En' p], en, Ts, seed); w(m, ['En' p ':L1'], ['U' p ':L1']); pin = ['En' p ':R1']; nin = ['U' p ':L2'];
if in > 0
    nI(m, ['Inp' p], in, Ts, seed + 1); w(m, ['U' p ':L1'], ['Inp' p ':L1']); w(m, ['Inp' p ':R1'], 'GND:L1');
    nI(m, ['Inn' p], in, Ts, seed + 2); w(m, ['U' p ':L2'], ['Inn' p ':L1']); w(m, ['Inn' p ':R1'], 'GND:L1');
end
end

function d = band_density(s, Ts, f1, f2)
y = rs(s, Ts, 0.02 + Ts/2); [fq, dd] = nsd(y, 1/Ts, 2^12); d = sqrt(mean(dd(fq > f1 & fq < f2).^2));
end

% =========================================================================
%  Q8.21  Non-inverting x101 (100 ohm / 10 k), 1 k source, e_n 3 nV, i_n 1 pA: noise budget
% =========================================================================
function q21(cfg)
m = newModel('q8_21_noninv_noise');
Ts = 10e-6; kB = 1.380649e-23; T = 298.15;
[pin, nin] = noisy_opamp(m, '1', 3e-9, 1e-12, Ts, 1001);
[a, b] = nR(m, 'Rs', 1e3, Ts, 1010); w(m, b, 'GND:L1'); w(m, a, pin);
[a1, b1] = nR(m, 'R1', 100, Ts, 1011); w(m, nin, a1); w(m, b1, 'GND:L1');
[a2, b2] = nR(m, 'R2', 10e3, Ts, 1012); w(m, nin, a2); w(m, b2, 'U1:R1');
vMeas(m, 'vo', 'U1:R1', 'GND:L1');
setSim(m, 0.5, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m); s = sig(o, 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
y = rs(s, Ts, 0.02 + Ts/2); [fq, dd] = nsd(y, 1/Ts, 2^12); dout = sqrt(mean(dd(fq > 100 & fq < 3000).^2));
Rp = 100*10e3/(10.1e3); G = 101;
c = [3e-9, sqrt(4*kB*T*1e3), sqrt(4*kB*T*Rp), 1e-12*1e3, 1e-12*Rp];
fprintf('output %.4g nV/rtHz -> input-referred %.4g nV/rtHz; theory %.4g; rms in 10 kHz out %.4g uV\n', 1e9*dout, 1e9*dout/G, 1e9*sqrt(sum(c.^2)), 1e6*dout*100);
fprintf('contributions (input, nV/rtHz): en %.3g, Rs %.3g, R1||R2 %.3g, in*Rs %.3g, in*(R1||R2) %.3g\n', 1e9*c);
[f, ax] = newFig(2, [1 1.1]);
set(ax(1), 'XScale', 'log');
semilogx(ax(1), fq(2:end), 1e9*dd(2:end)/G, 'Color', [C('blue') 0.7], 'LineWidth', 0.8);
yline(ax(1), 1e9*sqrt(sum(c.^2)), 'Color', C('dark'), 'LineWidth', 1.3);
xlim(ax(1), [20 4e4]); ylim(ax(1), [0 10]); ylabel(ax(1), 'input-referred (nV/\surdHz)'); xlabel(ax(1), 'frequency (Hz)');
mark(ax(1), 300, 1e9*sqrt(sum(c.^2)), sprintf('Simscape %.2f nV/\\surdHz (output %.0f nV/\\surdHz = \\times101)', 1e9*dout/G, 1e9*dout), 0.03, 0.3, C('dark'));
ttl(f, 'Q8.21  Non-inverting \times101 (100 \Omega/10 k\Omega), R_s = 1 k\Omega, e_n = 3 nV, i_n = 1 pA: noise budget');
bar(ax(2), 1:5, 1e9*c, 0.55, 'FaceColor', C('orange'), 'EdgeColor', 'none');
ax(2).XTick = 1:5; ax(2).XTickLabel = {'op-amp e_n', 'R_s Johnson', 'R_1||R_2 Johnson', 'i_n R_s', 'i_n (R_1||R_2)'};
ylabel(ax(2), 'input-referred (nV/\surdHz)'); ylim(ax(2), [0 5]);
for k = 1:5, text(ax(2), k, 1e9*c(k) + 0.25, sprintf('%.2f', 1e9*c(k)), 'HorizontalAlignment', 'center', 'FontSize', 8.5, 'Color', C('dark')); end
footer(f, m); exportFig(f, cfg, 'q8_21');
end

% =========================================================================
%  Q8.22  G = 10 feedback network scaled from 100/900 ohm to 100k/900k: noise vs load and capacitance
% =========================================================================
function q22(cfg)
m = newModel('q8_22_network_scaling');
Ts = 10e-6; kB = 1.380649e-23; T = 298.15; R1v = [100 1e3 1e4 1e5];
for k = 1:4
    p = sprintf('%d', k);
    [pin, nin] = noisy_opamp(m, p, 3e-9, 1e-12, Ts, 1100 + 10*k);
    w(m, pin, 'GND:L1');
    [a1, b1] = nR(m, ['R1' p], R1v(k), Ts, 1105 + 10*k); w(m, nin, a1); w(m, b1, 'GND:L1');
    [a2, b2] = nR(m, ['R2' p], 9*R1v(k), Ts, 1106 + 10*k); w(m, nin, a2); w(m, b2, ['U' p ':R1']);
    vMeas(m, ['vo' p], ['U' p ':R1'], 'GND:L1');
end
setSim(m, 0.5, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
D = zeros(1, 4); TH = D;
for k = 1:4
    D(k) = band_density(sig(o, sprintf('vo%d', k)), Ts, 100, 3000)/10; Rp = 0.9*R1v(k);
    TH(k) = sqrt(9e-18 + 4*kB*T*Rp + (1e-12*Rp)^2);
    fprintf('R1 %6.0f / R2 %7.0f: input noise %.4g nV/rtHz (theory %.4g); load at 1 V out %.4g mA; pole with 5 pF at -in: %.4g MHz\n', ...
        R1v(k), 9*R1v(k), 1e9*D(k), 1e9*TH(k), 1e3/(10*R1v(k)), 1e-6/(2*pi*Rp*5e-12));
end
[f, ax] = newFig(1, 1.6);
bar(ax(1), 1:4, 1e9*D, 0.55, 'FaceColor', C('blue'), 'FaceAlpha', 0.75, 'EdgeColor', 'none');
yline(ax(1), 3, ':', 'Color', C('red'), 'LineWidth', 1.3);
ax(1).XTick = 1:4; ax(1).XTickLabel = {'100 \Omega / 900 \Omega', '1 k / 9 k', '10 k / 90 k', '100 k / 900 k'};
ylabel(ax(1), 'input-referred noise (nV/\surdHz)'); ylim(ax(1), [0 150]);
for k = 1:4
    text(ax(1), k, 1e9*D(k) + 5, {sprintf('%.2f nV/\\surdHz', 1e9*D(k)), sprintf('load %.3g mA at 1 V', 1e3/(10*R1v(k))), sprintf('5 pF pole %.3g MHz', 1e-6/(2*pi*0.9*R1v(k)*5e-12))}, ...
        'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('dark'), 'VerticalAlignment', 'bottom');
end
text(ax(1), 0.55, 130, 'dotted red line: op-amp e_n = 3 nV/\surdHz', 'Color', C('red'), 'FontSize', 8);
ttl(f, 'Q8.22  Same gain of 10, four impedance levels: noise, output loading and the -input pole');
footer(f, m); exportFig(f, cfg, 'q8_22');
end

% =========================================================================
%  Q8.23  Op-amp PSRR: 20 mV, 100 kHz switcher ripple on a 5 V rail, 40 dB PSRR, x10 stage, RC rail filter
% =========================================================================
function q23(cfg)
m = newModel('q8_23_psrr_ripple');
T = 2e-3; t = linspace(0, T, 200001)'; psrr = 10^(-40/20);
for k = 1:2
    p = sprintf('%d', k);
    add(m, ['Vr' p], lib('CV')); w(m, ['Vr' p ':R2'], 'GND:L1');
    drive(m, ['vr' p], ['Vr' p ':R1'], [t 5 + 0.01*sign(sin(2*pi*1e5*t)) + 0.0*t], 'V');
    if k == 2
        add(m, 'Rf', lib('R'), 'R', '10'); add(m, 'Cf', lib('C'), 'c', '10e-6', 'c_unit', 'F', 'r', '0.01', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '4.99');
        w(m, 'Vr2:L1', 'Rf:L1'); w(m, 'Rf:R1', 'Cf:L1'); w(m, 'Cf:R1', 'GND:L1'); add(m, 'Rld', lib('R'), 'R', '5000'); w(m, 'Rf:R1', 'Rld:L1'); w(m, 'Rld:R1', 'GND:L1');
        rail = 'Rf:R1';
    else
        rail = 'Vr1:L1';
    end
    vMeas(m, ['vs' p], rail, 'GND:L1');
    add(m, ['Gp' p], 'simulink/Math Operations/Gain', 'Gain', sprintf('%.12g', psrr));
    add(m, ['Hp' p], 'simulink/Continuous/Transfer Fcn', 'Numerator', '[1 0]', 'Denominator', '[1 2*pi*100]');
    add(m, ['Bp' p], 'simulink/Math Operations/Bias', 'Bias', '-5');
    add_line(m, ['PS2S_vs' p '/1'], ['Bp' p '/1'], 'autorouting', 'on'); add_line(m, ['Bp' p '/1'], ['Hp' p '/1'], 'autorouting', 'on'); add_line(m, ['Hp' p '/1'], ['Gp' p '/1'], 'autorouting', 'on');
    add(m, ['Sp' p], 'nesl_utility/Simulink-PS Converter', 'Unit', 'V'); add_line(m, ['Gp' p '/1'], ['Sp' p '/1'], 'autorouting', 'on');
    add(m, ['Ve' p], lib('CV')); w(m, ['Sp' p ':R1'], ['Ve' p ':R1']); w(m, ['Ve' p ':R2'], 'GND:L1');
    opa(m, ['U' p], 1e7); add(m, ['R1' p], lib('R'), 'R', '1000'); add(m, ['R2' p], lib('R'), 'R', '9000');
    w(m, ['Ve' p ':L1'], ['U' p ':L1']); w(m, ['U' p ':L2'], ['R1' p ':L1']); w(m, ['R1' p ':R1'], 'GND:L1');
    w(m, ['U' p ':L2'], ['R2' p ':L1']); w(m, ['R2' p ':R1'], ['U' p ':R1']);
    vMeas(m, ['vo' p], ['U' p ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '5e-8');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = @(s) s.t > 1.5e-3; R = zeros(2, 2);
for k = 1:2
    vs = sig(o, sprintf('vs%d', k)); vo = sig(o, sprintf('vo%d', k));
    R(k, :) = [max(vs.y(z(vs))) - min(vs.y(z(vs))), max(vo.y(z(vo))) - min(vo.y(z(vo)))];
    fprintf('case %d: rail ripple %.4g mV pp, output ripple %.4g mV pp\n', k, 1e3*R(k, 1), 1e3*R(k, 2));
end
[f, ax] = newFig(2, [1 1.1]); us = @(t) (t - 1.95e-3)*1e6;
for k = 1:2
    vs = sig(o, sprintf('vs%d', k)); zz = vs.t > 1.95e-3; cl = {C('red'), C('green')};
    plot(ax(1), us(vs.t(zz)), 1e3*(vs.y(zz) - 5), 'Color', cl{k});
    vo = sig(o, sprintf('vo%d', k)); zz = vo.t > 1.95e-3;
    plot(ax(2), us(vo.t(zz)), 1e3*vo.y(zz), 'Color', cl{k});
end
xlim(ax(1), [0 50]); ylim(ax(1), [-14 14]); ylabel(ax(1), 'rail - 5 V (mV)');
legend(ax(1), {'rail straight from the switcher', 'after 10 \Omega + 10 µF'}, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');
xlim(ax(2), [0 50]); ylim(ax(2), [-2 2]); ylabel(ax(2), 'V_{out}, input grounded (mV)'); xlabel(ax(2), 'time (µs)');
vo = sig(o, 'vo1'); zz = vo.t > 1.95e-3; ts = vo.t(zz); [mx, im] = max(vo.y(zz));
mark(ax(2), us(ts(im)), 1e3*mx, sprintf('no filter: %.2f mV p-p at the output', 1e3*R(1, 2)), 0.04, 0.05, C('red'));
mark(ax(2), 25, 0, sprintf('RC-filtered rail: %.3f mV p-p', 1e3*R(2, 2)), 0.03, -0.3, C('green'));
ttl(f, 'Q8.23  20 mV p-p, 100 kHz rail ripple into a \times10 op-amp stage with 40 dB PSRR at 100 kHz');
footer(f, m); exportFig(f, cfg, 'q8_23');
end

% =========================================================================
%  T8.5 helper: white + 1/f noise voltage source (stack of RC sections, as in Q8.3)
%  between 'GND' and the returned terminal.
% =========================================================================
function top = flicker_src(m, p, enw, fc, Ts, seed)
fk = 10.^(-1:0.5:3.5); Rk = 1e3; cc = enw^2*fc/(pi/log(10));
nV(m, ['Vw' p], enw, Ts, seed); w(m, ['Vw' p ':R1'], 'GND:L1'); prev = ['Vw' p ':L1'];
for k = 1:numel(fk)
    r = sprintf('R%s_%d', p, k); c = sprintf('C%s_%d', p, k); s = sprintf('I%s_%d', p, k);
    add(m, r, lib('R'), 'R', num2str(Rk));
    add(m, c, lib('C'), 'c', sprintf('%.12g', 1/(2*pi*Rk*fk(k))), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    nI(m, s, sqrt(cc/fk(k))/Rk, Ts, seed + k);
    w(m, prev, [r ':L1']); w(m, [r ':L1'], [c ':L1']); w(m, [r ':R1'], [c ':R1']);
    w(m, [s ':R1'], [r ':L1']); w(m, [s ':L1'], [r ':R1']); prev = [r ':R1'];
end
top = prev;
end

% =========================================================================
%  Q8.24  Op-amp A (2 nV/rtHz, 1/f corner 200 Hz) vs op-amp B (6 nV/rtHz, corner 2 Hz)
% =========================================================================
function q24(cfg)
m = newModel('q8_24_flicker_opamp_choice');
spec = [2e-9 200; 6e-9 2];
for a = 1:2
    top = flicker_src(m, sprintf('%d', a), spec(a, 1), spec(a, 2), 5e-3, 1200 + 20*a);
    vMeas(m, sprintf('v%d', a), top, 'GND:L1');
end
hn = find_system(m, 'SearchDepth', 1, 'RegExp', 'on', 'Name', '^(I\d_\d+|Vw\d)$');
setSim(m, 420, 'MaxStep', '5e-3');
o1 = sim(m);
for j = 1:numel(hn), set_param(hn{j}, 'sample_time', '1e-5'); end
setSim(m, 1.2, 'MaxStep', '1e-5');
o2 = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
bandv = @(fq, d, x1, x2) sqrt(trapz(fq(fq >= x1 & fq <= x2), d(fq >= x1 & fq <= x2).^2));
th = @(enw, fc, x1, x2) enw*sqrt(fc*log(x2/x1) + (x2 - x1));
F = cell(2, 4); V = zeros(2, 2);
for a = 1:2
    y1 = rs(sig(o1, sprintf('v%d', a)), 5e-3, 20, 420); y2 = rs(sig(o2, sprintf('v%d', a)), 1e-5, 0.2, 1.2);
    [fl, dl] = nsd(y1, 200, 2^14); [fh, dh] = nsd(y2, 1e5, 2^12); F(a, :) = {fl, dl, fh, dh};
    V(a, :) = [bandv(fl, dl, 0.1, 10) bandv(fh, dh, 1e3, 1e4)];
    fprintf('op-amp %c: 0.1-10 Hz %.4g nV rms (theory %.4g, ~%.3g uV pp); 1-10 kHz %.4g nV rms (theory %.4g); en(1 kHz) %.3g nV/rtHz\n', 'A' + a - 1, ...
        1e9*V(a,1), 1e9*th(spec(a,1), spec(a,2), 0.1, 10), 6.6e6*V(a,1), 1e9*V(a,2), 1e9*th(spec(a,1), spec(a,2), 1e3, 1e4), 1e9*mean(dh(fh > 900 & fh < 1100)));
end
[f, ax] = newFig(1, 1.8); cl = {C('blue'), C('red')};
for a = 1:2
    fl = F{a,1}; dl = F{a,2}; fh = F{a,3}; dh = F{a,4}; zl = fl >= 0.08 & fl <= 40; zh = fh >= 40 & fh <= 3e4;
    loglog(ax(1), fl(zl), 1e9*dl(zl), 'Color', [cl{a} 0.55], 'LineWidth', 0.8, 'HandleVisibility', 'off');
    loglog(ax(1), fh(zh), 1e9*dh(zh), 'Color', [cl{a} 0.55], 'LineWidth', 0.8, 'HandleVisibility', 'off');
    ff = logspace(-1.2, 4.5, 300); loglog(ax(1), ff, 1e9*spec(a,1)*sqrt(1 + spec(a,2)./ff), 'Color', cl{a}, 'LineWidth', 1.4);
end
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [0.08 3e4]); ylim(ax(1), [1 200]);
ylabel(ax(1), 'e_n (nV/\surdHz)'); xlabel(ax(1), 'frequency (Hz)');
legend(ax(1), {'A: 2 nV/\surdHz, 1/f corner 200 Hz', 'B: 6 nV/\surdHz, 1/f corner 2 Hz'}, 'Location', 'northeast', 'Box', 'off');
text(ax(1), 0.1, 1.6, sprintf('0.1-10 Hz:  A %.0f nV rms,  B %.0f nV rms  \\rightarrow B wins', 1e9*V(1,1), 1e9*V(2,1)), 'Color', C('dark'), 'FontSize', 8, 'BackgroundColor', 'w');
text(ax(1), 60, 1.6, sprintf('1-10 kHz:  A %.0f nV,  B %.0f nV  \\rightarrow A wins', 1e9*V(1,2), 1e9*V(2,2)), 'Color', C('dark'), 'FontSize', 8, 'BackgroundColor', 'w');
ttl(f, 'Q8.24  The lower 1 kHz e_n is not always quieter: integrate over your band');
footer(f, m); exportFig(f, cfg, 'q8_24');
end

% =========================================================================
%  Q8.25  Inverting summer: 8 inputs x 10 k, R_f = 10 k (noise gain 9) vs single input (noise gain 2)
% =========================================================================
function q25(cfg)
m = newModel('q8_25_summer_noise_gain');
Ts = 10e-6; kB = 1.380649e-23; T = 298.15; N = [1 8];
for a = 1:2
    p = sprintf('%d', a);
    [pin, nin] = noisy_opamp(m, p, 5e-9, 1e-12, Ts, 1300 + 30*a);
    w(m, pin, 'GND:L1');
    [fa, fb] = nR(m, ['Rf' p], 1e4, Ts, 1305 + 30*a); w(m, nin, fa); w(m, fb, ['U' p ':R1']);
    for k = 1:N(a)
        [ia, ib] = nR(m, sprintf('Ri%s_%d', p, k), 1e4, Ts, 1310 + 30*a + k); w(m, nin, ia); w(m, ib, 'GND:L1');
    end
    vMeas(m, ['vo' p], ['U' p ':R1'], 'GND:L1');
end
setSim(m, 0.5, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
D = zeros(1, 2);
for a = 1:2
    D(a) = band_density(sig(o, sprintf('vo%d', a)), Ts, 100, 3000);
    ng = 1 + N(a); th = sqrt((ng*5e-9)^2 + (N(a) + 1)*4*kB*T*1e4 + (1e-12*1e4)^2);
    fprintf('%d input(s): noise gain %d, output %.4g nV/rtHz (theory %.4g); e_n part %.3g, resistors %.3g nV/rtHz\n', N(a), ng, 1e9*D(a), 1e9*th, 1e9*ng*5e-9, 1e9*sqrt((N(a) + 1)*4*kB*T*1e4));
end
[f, ax] = newFig(1, 1.6);
th = @(n) [ (1 + n)*5, sqrt((n + 1))*1e9*sqrt(4*kB*T*1e4), 10];
bb = bar(ax(1), 1:2, [th(1); th(8)], 'grouped');
bb(1).FaceColor = C('blue'); bb(2).FaceColor = C('orange'); bb(3).FaceColor = C('gray');
for k = 1:3, bb(k).EdgeColor = 'none'; bb(k).FaceAlpha = 0.75; end
plot(ax(1), 1:2, 1e9*D, 'd', 'MarkerSize', 10, 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
ax(1).XTick = 1:2; ax(1).XTickLabel = {'1 input (noise gain 2)', '8 inputs (noise gain 9)'}; xlim(ax(1), [0.4 2.6]);
ylabel(ax(1), 'output noise (nV/\surdHz)'); ylim(ax(1), [0 80]);
legend(ax(1), {'e_n \times noise gain', 'all resistors (rss)', 'i_n R_f', 'Simscape total (rss)'}, 'Location', 'northwest', 'Box', 'off');
for a = 1:2, text(ax(1), a + 0.1, 1e9*D(a) + 5, sprintf('total %.1f nV/\\surdHz', 1e9*D(a)), 'Color', C('red'), 'FontSize', 9, 'FontWeight', 'bold'); end
ttl(f, 'Q8.25  Inverting summer, 10 k\Omega inputs and feedback, e_n = 5 nV/\surdHz: extra inputs raise noise gain');
footer(f, m); exportFig(f, cfg, 'q8_25');
end
% =========================================================================
%  T8.6 helper: transimpedance amplifier. The inverting input is the photodiode node.
%  o: Rf, Cin, Cf, gbw, en (V/rtHz, 0 = off), Ts (noise sample time, [] = no noise), sig (current table or [])
%  Output node 'U1:R1' is logged as 'vo'.
% =========================================================================
function tia(m, o)
opa(m, 'U1', o.gbw);
if o.en > 0
    nV(m, 'En', o.en, o.Ts, 2010); w(m, 'En:L1', 'U1:L1'); w(m, 'En:R1', 'GND:L1');
else
    w(m, 'U1:L1', 'GND:L1');
end
add(m, 'Cin', lib('C'), 'c', sprintf('%.12g', o.Cin), 'c_unit', 'F'); w(m, 'U1:L2', 'Cin:L1'); w(m, 'Cin:R1', 'GND:L1');
if ~isempty(o.Ts)
    [ta, tb] = nR(m, 'Rf', o.Rf, o.Ts, 2001); w(m, 'U1:L2', ta); w(m, tb, 'U1:R1');
else
    add(m, 'Rf', lib('R'), 'R', sprintf('%.12g', o.Rf)); w(m, 'U1:L2', 'Rf:L1'); w(m, 'Rf:R1', 'U1:R1');
end
if o.Cf > 0
    add(m, 'Cf', lib('C'), 'c', sprintf('%.12g', o.Cf), 'c_unit', 'F'); w(m, 'U1:L2', 'Cf:L1'); w(m, 'Cf:R1', 'U1:R1');
end
if ~isempty(o.sig)
    add(m, 'Ipd', lib('CI')); w(m, 'Ipd:L1', 'GND:L1'); w(m, 'Ipd:R2', 'U1:L2');
    drive(m, 'ipd', 'Ipd:R1', o.sig, 'A');
end
vMeas(m, 'vo', 'U1:R1', 'GND:L1');
end

function o = tia_opts(Rf, Cin, Cf, gbw, en, Ts, sig)
o = struct('Rf', Rf, 'Cin', Cin, 'Cf', Cf, 'gbw', gbw, 'en', en, 'Ts', Ts, 'sig', sig);
end

function [os, tr, bw] = step_metrics(t, y, t0, vfinal)
% overshoot (%), 10-90 rise time (s) and -3 dB bandwidth estimate 0.35/tr
yy = y(t >= t0); tt = t(t >= t0) - t0; os = 100*(max(yy) - vfinal)/abs(vfinal);
i1 = find(abs(yy) >= 0.1*abs(vfinal), 1); i2 = find(abs(yy) >= 0.9*abs(vfinal), 1); tr = tt(i2) - tt(i1); bw = 0.35/tr;
end

% =========================================================================
%  Q8.26  Photodiode TIA, R_f = 1 M, C_in = 20 pF, GBW 10 MHz: step response vs C_f
% =========================================================================
function q26(cfg)
Rf = 1e6; Cin = 20e-12; gbw = 1e7; Cfv = [0 0.56e-12 3e-12]; t0 = 20e-6;
tt = linspace(0, 100e-6, 20001)'; sg = 1e-7*(tt >= t0);
Y = cell(1, 3); M = zeros(3, 3);
for k = 1:3
    m = newModel(sprintf('q8_26_tia_step_%d', k));
    tia(m, tia_opts(Rf, Cin, Cfv(k), gbw, 0, [], [tt sg]));
    setSim(m, 100e-6, 'MaxStep', '5e-9');
    o = sim(m); s = sig(o, 'vo'); Y{k} = s;
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
    [os, tr, bw] = step_metrics(s.t, s.y, t0, 0.1); M(k, :) = [os, 1e9*tr, 1e-3*bw];
    fprintf('Cf %.2f pF: overshoot %.1f %%, rise %.0f ns, BW ~ %.0f kHz\n', 1e12*Cfv(k), os, 1e9*tr, 1e-3*bw);
end
fRC = 1/(2*pi*Rf*Cin); fc = sqrt(gbw*fRC); Cfo = sqrt(Cin/(2*pi*Rf*gbw));
fprintf('f_RC = %.1f kHz, f_c = sqrt(GBW f_RC) = %.0f kHz, Cf,opt = %.2f pF\n', 1e-3*fRC, 1e-3*fc, 1e12*Cfo);
[f, ax] = newFig(1, 1.7); cl = {C('red'), C('green'), C('blue')};
for k = 1:3, plot(ax(1), (Y{k}.t - t0)*1e6, Y{k}.y, 'Color', cl{k}); end
xlim(ax(1), [-2 30]); ylim(ax(1), [-0.02 0.2]); ylabel(ax(1), 'V_{out} for a 0.1 µA step (V)'); xlabel(ax(1), 'time after the step (µs)');
legend(ax(1), {sprintf('C_f = 0:  overshoot %.0f %%, rings', M(1,1)), sprintf('C_f = 0.56 pF:  overshoot %.1f %%, rise %.0f ns', M(2,1), M(2,2)), sprintf('C_f = 3 pF:  overshoot %.1f %%, rise %.0f ns (slow)', M(3,1), M(3,2))}, 'Location', 'southeast', 'Box', 'off');
yline(ax(1), 0.1, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
mark(ax(1), 1.75, 0.1 + 0.1*M(1,1)/100, sprintf('R_f I = 0.1 V; without C_f the peak is %.0f %% high', M(1,1)), 0.15, 0.0, C('red'));
ttl(f, 'Q8.26  Photodiode TIA, R_f = 1 M\Omega, C_{in} = 20 pF, GBW = 10 MHz: C_f buys stability');
footer(f, 'q8_26_tia_step_*'); exportFig(f, cfg, 'q8_26');
end

% =========================================================================
%  Q8.27  The e_n C noise: output noise density vs frequency for C_in = 10 pF and 100 pF
% =========================================================================
function q27(cfg)
Rf = 1e6; gbw = 1e7; en = 5e-9; Ts = 50e-9; Cinv = [10e-12 100e-12]; kB = 1.380649e-23; T = 298.15;
D = cell(1, 2); F = D;
for k = 1:2
    m = newModel(sprintf('q8_27_tia_noise_%d', k));
    tia(m, tia_opts(Rf, Cinv(k), 0.7e-12*(1 + 3*(k == 2)), gbw, en, Ts, []));
    setSim(m, 4e-3, 'MaxStep', sprintf('%.12g', Ts/4));
    o = sim(m); s = sig(o, 'vo'); y = rs(s, Ts, 0.4e-3 + Ts/2);
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
    [F{k}, D{k}] = nsd(y, 1/Ts, 2^13);
    rmsv = sqrt(trapz(F{k}(F{k} > 1e3 & F{k} < 2e6), D{k}(F{k} > 1e3 & F{k} < 2e6).^2));
    fprintf('Cin %3.0f pF: output density 10 kHz %.3g, 100 kHz %.3g, peak %.3g nV/rtHz; rms 1k-2 MHz %.3g mV; Rf Johnson %.3g nV/rtHz; en*2piC*Rf at 100 kHz %.3g nV/rtHz\n', ...
        1e12*Cinv(k), 1e9*interp1(F{k}, D{k}, 1e4), 1e9*interp1(F{k}, D{k}, 1e5), 1e9*max(D{k}(F{k} > 1e4 & F{k} < 2e6)), 1e3*rmsv, 1e9*sqrt(4*kB*T*Rf), 1e9*en*2*pi*1e5*Cinv(k)*Rf);
end
[f, ax] = newFig(1, 1.8); set(ax(1), 'XScale', 'log', 'YScale', 'log'); cl = {C('blue'), C('red')};
for k = 1:2
    z = F{k} >= 300 & F{k} <= 3e6; loglog(ax(1), F{k}(z), 1e9*D{k}(z), 'Color', [cl{k} 0.8], 'LineWidth', 1.0);
end
yline(ax(1), 1e9*sqrt(4*kB*T*Rf), ':', 'Color', C('gray'), 'LineWidth', 1.3);
ff = logspace(3.3, 6, 200); w = 2*pi*ff;
for k = 1:2
    Cfk = 0.7e-12*(1 + 3*(k == 2)); Zr = 1./(1 + 1j*w*Rf*Cfk);
    th = sqrt(4*kB*T*Rf*abs(Zr).^2 + en^2*abs(1 + 1j*w*Rf*Cinv(k).*Zr).^2);
    loglog(ax(1), ff, 1e9*th, '--', 'Color', cl{k}*0.6, 'LineWidth', 1.1);
    fprintf('Cin %3.0f pF: Cf %.1f pF, theory at 100 kHz %.3g nV/rtHz; plateau en(1+Cin/Cf) = %.3g nV/rtHz\n', 1e12*Cinv(k), 1e12*Cfk, 1e9*interp1(ff, th, 1e5), 1e9*en*(1 + Cinv(k)/Cfk));
end
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [2e3 3e6]); ylim(ax(1), [20 600]);
ylabel(ax(1), 'output noise (nV/\surdHz)'); xlabel(ax(1), 'frequency (Hz)');
legend(ax(1), {'C_{in} = 10 pF (Simscape)', 'C_{in} = 100 pF (Simscape)', 'R_f Johnson: 129 nV/\surdHz', 'theory, 10 pF (C_f 0.7 pF)', 'theory, 100 pF (C_f 2.8 pF)'}, 'Location', 'northeast', 'Box', 'off');
ttl(f, 'Q8.27  TIA with R_f = 1 M\Omega, e_n = 5 nV/\surdHz: the e_nC term adds noise gain 1 + C_{in}/C_f');
footer(f, 'q8_27_tia_noise_*'); exportFig(f, cfg, 'q8_27');
end

% =========================================================================
%  Q8.28  Choosing R_f: signal, noise current and bandwidth for R_f = 100 k, 1 M, 10 M (C_in = 20 pF)
% =========================================================================
function q28(cfg)
Rv = [1e5 1e6 1e7]; Cin = 20e-12; gbw = 1e7; en = 5e-9; Ts = 100e-9; kB = 1.380649e-23; T = 298.15; B = zeros(1, 3); N = B; S = B;
for k = 1:3
    Cf = sqrt(Cin/(2*pi*Rv(k)*gbw)); m = newModel(sprintf('q8_28_tia_rf_%d', k));
    tia(m, tia_opts(Rv(k), Cin, Cf, gbw, en, Ts, []));
    setSim(m, 4e-3, 'MaxStep', sprintf('%.12g', Ts/4));
    o = sim(m); y = rs(sig(o, 'vo'), Ts, 0.4e-3 + Ts/2);
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
    [fq, d] = nsd(y, 1/Ts, 2^13); zb = fq > 1e3 & fq < 1e5;
    N(k) = sqrt(mean(d(zb).^2))/Rv(k);
    B(k) = 1/(2*pi*Rv(k)*Cf);
    fprintf('Rf %8.0f: Cf %.2f pF; in(1-100 kHz) %.3g fA/rtHz (Johnson %.3g, en/Rf %.3g); 1/(2 pi Rf Cf) = %.3g kHz; 1 nA signal -> %.3g mV; SNR in 100 kHz %.1f dB\n', ...
        Rv(k), 1e12*Cf, 1e15*N(k), 1e15*sqrt(4*kB*T/Rv(k)), 1e15*en/Rv(k), 1e-3*B(k), 1e-9*Rv(k)*1e3, 20*log10(1e-9/(N(k)*sqrt(1e5))));
end
[f, ax] = newFig(2, [1.1 1]);
loglog(ax(1), Rv, 1e15*N, 'o-', 'MarkerSize', 8, 'MarkerFaceColor', C('blue'), 'Color', C('blue'));
loglog(ax(1), Rv, 1e15*sqrt(4*kB*T./Rv), '--', 'Color', C('gray'), 'LineWidth', 1.2);
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [8e4 1.3e7]); ylim(ax(1), [20 900]);
ylabel(ax(1), 'input noise current (fA/\surdHz)'); legend(ax(1), {'Simscape (1-100 kHz)', '\surd(4kT/R_f)'}, 'Location', 'northeast', 'Box', 'off');
for k = 1:3, text(ax(1), Rv(k)*(1.15 - 0.45*(k == 3)), 1e15*N(k)*1.35, sprintf('%.0f fA/\\surdHz', 1e15*N(k)), 'Color', C('blue'), 'FontSize', 8); end
ttl(f, 'Q8.28  Choosing R_f: bigger R_f means less noise current but less bandwidth (C_{in} = 20 pF)');
snr = 20*log10(1e-9./(N*sqrt(1e5)));
semilogx(ax(2), Rv, snr, 's-', 'MarkerSize', 8, 'MarkerFaceColor', C('green'), 'Color', C('green'));
set(ax(2), 'XScale', 'log'); xlim(ax(2), [8e4 1.3e7]); ylim(ax(2), [0 52]); ylabel(ax(2), 'SNR of a 1 nA signal, 100 kHz (dB)'); xlabel(ax(2), 'feedback resistor R_f (\Omega)');
ha = {'left', 'center', 'right'};
for k = 1:3, text(ax(2), Rv(k), snr(k) + 9, sprintf('%.1f dB, BW %.0f kHz', snr(k), 1e-3*B(k)), 'Color', C('green'), 'FontSize', 8, 'HorizontalAlignment', ha{k}); end
footer(f, 'q8_28_tia_rf_*'); exportFig(f, cfg, 'q8_28');
end

% =========================================================================
%  Q8.29  Zero bias (60 pF) vs reverse-biased photodiode (15 pF): bandwidth and noise
% =========================================================================
function q29(cfg)
Cv = [60e-12 15e-12]; Rf = 1e6; gbw = 1e7; en = 5e-9; Ts = 100e-9; t0 = 20e-6; tt = linspace(0, 100e-6, 20001)'; sg = 1e-7*(tt >= t0);
R = zeros(2, 4); kB = 1.380649e-23; T = 298.15;
for k = 1:2
    Cf = sqrt(Cv(k)/(2*pi*Rf*gbw));
    m = newModel(sprintf('q8_29_photodiode_bias_step_%d', k));
    tia(m, tia_opts(Rf, Cv(k), Cf, gbw, 0, [], [tt sg])); setSim(m, 100e-6, 'MaxStep', '5e-9');
    o = sim(m); s = sig(o, 'vo'); [os, tr, bw] = step_metrics(s.t, s.y, t0, 0.1);
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
    m = newModel(sprintf('q8_29_photodiode_bias_noise_%d', k));
    tia(m, tia_opts(Rf, Cv(k), Cf, gbw, en, Ts, [])); setSim(m, 4e-3, 'MaxStep', sprintf('%.12g', Ts/4));
    o = sim(m); y = rs(sig(o, 'vo'), Ts, 0.4e-3 + Ts/2); [fq, d] = nsd(y, 1/Ts, 2^13);
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
    rmsn = sqrt(trapz(fq(fq > 1e3 & fq < 1e6), d(fq > 1e3 & fq < 1e6).^2));
    R(k, :) = [1e-3*bw, rmsn*1e3, os, Cf*1e12];
    fprintf('Cin %.0f pF (Cf %.2f pF): rise-time BW %.0f kHz, overshoot %.1f %%, output noise 1k-1M %.3g mV rms -> input %.3g nA rms\n', 1e12*Cv(k), 1e12*Cf, 1e-3*bw, os, rmsn*1e3, 1e9*rmsn/Rf);
end
[f, ax] = newFig(2, [1 1]);
lab = {'zero bias: C_{in} = 60 pF', 'reverse bias: C_{in} = 15 pF'};
b = bar(ax(1), 1:2, R(:, 1), 0.5, 'FaceColor', C('blue'), 'EdgeColor', 'none');
ax(1).XTick = 1:2; ax(1).XTickLabel = lab; ylabel(ax(1), 'bandwidth, 0.35/t_r (kHz)'); ylim(ax(1), [0 520]); xlim(ax(1), [0.4 2.6]);
bar(ax(2), 1:2, 1e3*R(:, 2), 0.5, 'FaceColor', C('orange'), 'EdgeColor', 'none');
ax(2).XTick = 1:2; ax(2).XTickLabel = lab; ylabel(ax(2), 'output noise 1 kHz-1 MHz (µV rms)'); ylim(ax(2), [0 210]); xlim(ax(2), [0.4 2.6]);
for k = 1:2
    text(ax(1), k, R(k, 1) + 35, sprintf('%.0f kHz (overshoot %.0f %%)', R(k, 1), R(k, 3)), 'HorizontalAlignment', 'center', 'FontSize', 8.5, 'Color', C('blue'), 'FontWeight', 'bold');
    text(ax(2), k, 1e3*R(k, 2) + 15, sprintf('%.0f µV rms = %.2f nA rms at the input', 1e3*R(k, 2), 1e3*R(k, 2)/1e3), 'HorizontalAlignment', 'center', 'FontSize', 8.5, 'Color', C('orange'), 'FontWeight', 'bold');
end
ttl(f, 'Q8.29  Less photodiode capacitance (reverse bias): more bandwidth, less noise');
footer(f, 'q8_29_photodiode_bias_*'); exportFig(f, cfg, 'q8_29');
end

% =========================================================================
%  Q8.30  Output filter: 100 kHz low-pass after a 1 M TIA whose noise peaks near its 800 kHz bandwidth
% =========================================================================
function q30(cfg)
Rf = 1e6; Cin = 20e-12; gbw = 1e7; en = 5e-9; Ts = 50e-9; Cf = 0.4e-12;
m = newModel('q8_30_tia_output_filter');
tia(m, tia_opts(Rf, Cin, Cf, gbw, en, Ts, []));
add(m, 'Ro', lib('R'), 'R', '1590'); add(m, 'Co', lib('C'), 'c', '1e-9', 'c_unit', 'F');
w(m, 'U1:R1', 'Ro:L1'); w(m, 'Ro:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1'); vMeas(m, 'vf', 'Ro:R1', 'GND:L1');
setSim(m, 4e-3, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m); y1 = rs(sig(o, 'vo'), Ts, 0.4e-3 + Ts/2); y2 = rs(sig(o, 'vf'), Ts, 0.4e-3 + Ts/2);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[fq, d1] = nsd(y1, 1/Ts, 2^13); [~, d2] = nsd(y2, 1/Ts, 2^13);
r1 = std(y1); r2 = std(y2);
fprintf('output noise: unfiltered %.4g mV rms, after 100 kHz RC %.4g mV rms (ratio %.2f); input-referred %.3g nA vs %.3g nA\n', 1e3*r1, 1e3*r2, r1/r2, 1e9*r1/Rf, 1e9*r2/Rf);
fprintf('density at 10 kHz %.3g, 100 kHz %.3g, 500 kHz %.3g (unfiltered); filtered 500 kHz %.3g nV/rtHz\n', 1e9*interp1(fq, d1, 1e4), 1e9*interp1(fq, d1, 1e5), 1e9*interp1(fq, d1, 5e5), 1e9*interp1(fq, d2, 5e5));
[f, ax] = newFig(2, [1.1 1]);
set(ax(1), 'XScale', 'log', 'YScale', 'log'); z = fq >= 1e3 & fq <= 5e6;
loglog(ax(1), fq(z), 1e9*d1(z), 'Color', C('red')); loglog(ax(1), fq(z), 1e9*d2(z), 'Color', C('blue'));
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [1e3 5e6]); ylim(ax(1), [20 2e3]);
ylabel(ax(1), 'output noise (nV/\surdHz)'); xlabel(ax(1), 'frequency (Hz)');
legend(ax(1), {'TIA output', 'after 1.59 k\Omega + 1 nF (100 kHz)'}, 'Location', 'northwest', 'Box', 'off');
ttl(f, 'Q8.30  Band-limiting the TIA output removes the noise peak the signal does not need');
ms = (0:1999)*Ts*1e6;
plot(ax(2), ms, 1e3*(y1(1:2000) - mean(y1)), 'Color', [C('red') 0.8], 'LineWidth', 0.6); plot(ax(2), ms, 1e3*(y2(1:2000) - mean(y2)), 'Color', C('blue'), 'LineWidth', 1.0);
xlim(ax(2), [0 100]); ylim(ax(2), [-0.8 0.8]); ylabel(ax(2), 'noise (mV)'); xlabel(ax(2), 'time (µs)');
mark(ax(2), 20, 1e3*(y2(400) - mean(y2)), sprintf('rms %.2f mV (red: %.2f mV)', 1e3*r2, 1e3*r1), 0.05, 0.45, C('blue'));
footer(f, m); exportFig(f, cfg, 'q8_30');
end
% =========================================================================
%  Q8.31  Measuring e_n and i_n of an unknown amplifier with two source resistors (0 and 100 k)
% =========================================================================
function q31(cfg)
m = newModel('q8_31_measure_en_in');
Ts = 10e-6; en = 4e-9; in = 0.5e-12; kB = 1.380649e-23; T = 298.15;
amp_branch(m, '0', 1e-3, en, in, Ts, 2101); amp_branch(m, '1', 1e5, en, in, Ts, 2111);
setSim(m, 1, 'MaxStep', sprintf('%.12g', Ts/4));
o = sim(m); y0 = rs(sig(o, 'v0'), Ts, 0.02 + Ts/2); y1 = rs(sig(o, 'v1'), Ts, 0.02 + Ts/2);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[fq, d0] = nsd(y0, 1/Ts, 2^12); [~, d1] = nsd(y1, 1/Ts, 2^12); z = fq > 500 & fq < 3000;
D0 = sqrt(mean(d0(z).^2)); D1 = sqrt(mean(d1(z).^2));
en_m = D0; in_m = sqrt(D1^2 - D0^2 - 4*kB*T*1e5)/1e5;
fprintf('density Rs=0: %.4g nV/rtHz, Rs=100k: %.4g nV/rtHz -> en %.4g nV/rtHz (true %.3g), in %.4g pA/rtHz (true %.3g)\n', 1e9*D0, 1e9*D1, 1e9*en_m, 1e9*en, 1e12*in_m, 1e12*in);
fprintf('contribution of 100k Johnson: %.4g nV/rtHz, in*Rs %.4g nV/rtHz\n', 1e9*sqrt(4*kB*T*1e5), 1e9*in*1e5);
[f, ax] = newFig(1, 1.7); set(ax(1), 'XScale', 'log', 'YScale', 'log'); zz = fq >= 100 & fq <= 4e4;
loglog(ax(1), fq(zz), 1e9*d0(zz), 'Color', [C('blue') 0.8], 'LineWidth', 0.9);
loglog(ax(1), fq(zz), 1e9*d1(zz), 'Color', [C('red') 0.8], 'LineWidth', 0.9);
yline(ax(1), 1e9*sqrt(4*kB*T*1e5), ':', 'Color', C('gray'), 'LineWidth', 1.3);
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [100 4e4]); ylim(ax(1), [1 300]);
ylabel(ax(1), 'input-referred noise (nV/\surdHz)'); xlabel(ax(1), 'frequency (Hz)');
legend(ax(1), {sprintf('input shorted: %.2f nV/\\surdHz = e_n', 1e9*D0), sprintf('R_s = 100 k\\Omega: %.1f nV/\\surdHz', 1e9*D1), '100 k\Omega Johnson 40.6 nV/\surdHz'}, 'Location', 'southwest', 'Box', 'off');
text(ax(1), 130, 150, sprintf('i_n = \\surd(%.1f^2 - %.1f^2 - %.1f^2) nV / 100 k\\Omega = %.2f pA/\\surdHz', 1e9*D1, 1e9*D0, 1e9*sqrt(4*kB*T*1e5), 1e12*in_m), 'FontSize', 8.5, 'Color', C('dark'));
ttl(f, 'Q8.31  Two measurements give e_n and i_n: input shorted, then a large source resistor');
footer(f, m); exportFig(f, cfg, 'q8_31');
end

% =========================================================================
%  Q8.32  Noise-equivalent bandwidth: one-pole RC vs two-pole (Q = 0.707) low-pass at 1 kHz
% =========================================================================
function q32(cfg)
m = newModel('q8_32_noise_bandwidth');
Ts = 10e-6; en = 100e-9; fc = 1000;
for k = 1:3
    nV(m, sprintf('V%d', k), en, Ts, 2200 + k); w(m, sprintf('V%d:R1', k), 'GND:L1');
end
vMeas(m, 'v1', 'V1:L1', 'GND:L1');
add(m, 'R2', lib('R'), 'R', num2str(1/(2*pi*fc*100e-9))); add(m, 'C2', lib('C'), 'c', '100e-9', 'c_unit', 'F');
w(m, 'V2:L1', 'R2:L1'); w(m, 'R2:R1', 'C2:L1'); w(m, 'C2:R1', 'GND:L1'); vMeas(m, 'v2', 'R2:R1', 'GND:L1');
L = 1/((2*pi*fc)^2*100e-9); Rb = sqrt(2*L/100e-9);
add(m, 'R3', lib('R'), 'R', num2str(Rb)); add(m, 'L3', lib('L'), 'l', sprintf('%.12g', L), 'l_unit', 'H'); add(m, 'C3', lib('C'), 'c', '100e-9', 'c_unit', 'F');
w(m, 'V3:L1', 'R3:L1'); w(m, 'R3:R1', 'L3:L1'); w(m, 'L3:R1', 'C3:L1'); w(m, 'C3:R1', 'GND:L1'); vMeas(m, 'v3', 'L3:R1', 'GND:L1');
setSim(m, 4, 'MaxStep', sprintf('%.12g', Ts/2));
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
y = cell(1, 3); r = zeros(1, 3);
for k = 1:3, y{k} = rs(sig(o, sprintf('v%d', k)), Ts, 0.05 + Ts/2); r(k) = std(y{k}); end
neb1 = (r(2)/en)^2; neb2 = (r(3)/en)^2;
fprintf('rms: unfiltered(50 kHz) %.4g uV, 1-pole %.4g uV, 2-pole %.4g uV\n', 1e6*r);
fprintf('noise bandwidth: 1-pole %.0f Hz (theory %.0f), 2-pole %.0f Hz (theory %.0f)\n', neb1, pi/2*fc, neb2, 1.11*fc);
[f, ax] = newFig(2, [1.1 1.1]);
[fq, d] = nsd(y{2}, 1/Ts, 2^13); [~, d3] = nsd(y{3}, 1/Ts, 2^13);
set(ax(1), 'XScale', 'log'); z = fq >= 30 & fq <= 3e4;
semilogx(ax(1), fq(z), 1e9*d(z), 'Color', C('blue'), 'LineWidth', 1.0); semilogx(ax(1), fq(z), 1e9*d3(z), 'Color', C('red'), 'LineWidth', 1.0);
yline(ax(1), 100/sqrt(2), ':', 'Color', C('gray'));
plot(ax(1), [1 1]*pi/2*fc, [0 100], '--', 'Color', C('blue'), 'LineWidth', 1.0); plot(ax(1), [1 1]*1.11*fc, [0 100], '--', 'Color', C('red'), 'LineWidth', 1.0);
xlim(ax(1), [30 3e4]); ylim(ax(1), [0 130]); ylabel(ax(1), 'noise (nV/\surdHz)'); xlabel(ax(1), 'frequency (Hz)');
legend(ax(1), {'1-pole RC output', '2-pole Butterworth output', '-3 dB level', sprintf('brick wall 1.57 f_{3dB}: %.0f Hz', neb1), sprintf('brick wall 1.11 f_{3dB}: %.0f Hz', neb2)}, 'Location', 'northeast', 'Box', 'off');
ttl(f, 'Q8.32  100 nV/\surdHz noise through a 1 kHz low-pass: rms = e_n\surdNEB, NEB > f_{3dB}');
ms = (0:1999)*Ts*1e3;
plot(ax(2), ms, 1e6*y{2}(1:2000), 'Color', C('blue'), 'LineWidth', 0.8); plot(ax(2), ms, 1e6*y{3}(1:2000), 'Color', C('red'), 'LineWidth', 0.8);
xlim(ax(2), [0 20]); ylim(ax(2), [-16 16]); ylabel(ax(2), 'output (µV)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 5, 1e6*r(2), sprintf('1-pole: %.2f µV rms;  2-pole: %.2f µV rms', 1e6*r(2), 1e6*r(3)), 0.04, 0.3, C('dark'));
footer(f, m); exportFig(f, cfg, 'q8_32');
end

% =========================================================================
%  Q8.33  Gaussian noise on a true-rms meter, an average-responding meter and a scope (p-p)
% =========================================================================
function q33(cfg)
m = newModel('q8_33_rms_meters');
Ts = 10e-6; nV(m, 'V', 200e-9, Ts, 2301); w(m, 'V:R1', 'GND:L1'); vMeas(m, 'v', 'V:L1', 'GND:L1');
setSim(m, 4, 'MaxStep', sprintf('%.12g', Ts/2));
o = sim(m); y = rs(sig(o, 'v'), Ts, 0.01 + Ts/2);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tr = std(y); avgm = mean(abs(y))*pi/(2*sqrt(2)); N = floor(numel(y)/2000); pp = zeros(1, N);
for k = 1:N, s = y((k-1)*2000+1:k*2000); pp(k) = max(s) - min(s); end
fprintf('true rms %.4g uV; average-responding meter reads %.4g uV (ratio %.3f); mean scope p-p %.4g uV (%.2f x rms); p-p/6.6 = %.4g uV\n', 1e6*tr, 1e6*avgm, avgm/tr, 1e6*mean(pp), mean(pp)/tr, 1e6*mean(pp)/6.6);
fprintf('fraction beyond 3.3 sigma: %.4f %% (Gaussian 0.097 %%)\n', 100*mean(abs(y) > 3.3*tr));
[f, ax] = newFig(2, [1.1 1.1]);
ms = (0:1999)*Ts*1e3;
plot(ax(1), ms, 1e6*y(1:2000), 'Color', C('blue'), 'LineWidth', 0.7);
yline(ax(1), 1e6*tr*[-1 1], '--', 'Color', C('red'), 'LineWidth', 1.1);
xlim(ax(1), [0 20]); ylim(ax(1), [-230 230]); ylabel(ax(1), 'noise (µV)'); xlabel(ax(1), 'time (ms), 20 ms scope window');
mark(ax(1), 6, 1e6*max(y(1:2000)), sprintf('scope p-p \\approx %.0f µV = %.1f \\times rms', 1e6*mean(pp), mean(pp)/tr), 0.04, 0.1, C('blue'));
ttl(f, 'Q8.33  Gaussian noise: rms, p-p and what an average-responding meter reports');
bar(ax(2), 1:3, 1e6*[tr avgm mean(pp)], 0.55, 'FaceColor', C('blue'), 'EdgeColor', 'none', 'FaceAlpha', 0.8);
ax(2).XTick = 1:3; ax(2).XTickLabel = {'true-rms meter', 'average-responding (sine-calibrated)', 'scope p-p (20 ms)'};
ylabel(ax(2), 'reading (µV)'); ylim(ax(2), [0 430]);
vals = [tr avgm mean(pp)];
for k = 1:3, text(ax(2), k, 1e6*vals(k) + 25, sprintf('%.1f µV', 1e6*vals(k)), 'HorizontalAlignment', 'center', 'FontSize', 9, 'FontWeight', 'bold', 'Color', C('dark')); end
footer(f, m); exportFig(f, cfg, 'q8_33');
end

% =========================================================================
%  Q8.34  Measuring a rail with the scope's full bandwidth vs a 20 MHz bandwidth limit
% =========================================================================
function q34(cfg)
m = newModel('q8_34_scope_bw_limit');
T = 40e-6; dt = 0.5e-9; t = (0:dt:T)'; fsw = 500e3;
rip = 0.010*(2*abs(2*(t*fsw - floor(t*fsw + 0.5))) - 1);
spk = zeros(size(t)); for k = 0:round(T*fsw) - 1, tk = k/fsw + 0.2e-6; z = t >= tk; spk(z) = spk(z) + 0.05*exp(-(t(z) - tk)/20e-9).*sin(2*pi*90e6*(t(z) - tk)); end
add(m, 'Vr', lib('CV')); w(m, 'Vr:R2', 'GND:L1'); drive(m, 'vr', 'Vr:R1', [t rip + spk], 'V');
nV(m, 'Vn', 100e-9, 1e-9, 2401); w(m, 'Vr:L1', 'Vn:R1');
add(m, 'Rf', lib('R'), 'R', '1000'); add(m, 'Cf', lib('C'), 'c', sprintf('%.12g', 1/(2*pi*1000*20e6)), 'c_unit', 'F');
w(m, 'Vn:L1', 'Rf:L1'); w(m, 'Rf:R1', 'Cf:L1'); w(m, 'Cf:R1', 'GND:L1');
vMeas(m, 'vfull', 'Vn:L1', 'GND:L1'); vMeas(m, 'vlim', 'Rf:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '0.25e-9');
o = sim(m); a = sig(o, 'vfull'); b = sig(o, 'vlim');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
za = a.t > 4e-6; zb = b.t > 4e-6; ppa = max(a.y(za)) - min(a.y(za)); ppb = max(b.y(zb)) - min(b.y(zb));
fprintf('full bandwidth: %.4g mV p-p; 20 MHz limit: %.4g mV p-p; ripple alone 20 mV p-p\n', 1e3*ppa, 1e3*ppb);
[f, ax] = newFig(2, [1 1]); us = 1e6;
zz = a.t > 10e-6 & a.t < 16e-6; plot(ax(1), a.t(zz)*us, 1e3*a.y(zz), 'Color', C('red'), 'LineWidth', 0.6);
zz = b.t > 10e-6 & b.t < 16e-6; plot(ax(2), b.t(zz)*us, 1e3*b.y(zz), 'Color', C('blue'), 'LineWidth', 0.8);
for k = 1:2, xlim(ax(k), [10 16]); ylim(ax(k), [-90 90]); ylabel(ax(k), 'rail ac (mV)'); end
xlabel(ax(2), 'time (µs)');
mark(ax(1), 12.2, 30, sprintf('full bandwidth: %.0f mV p-p (90 MHz spikes + wideband noise)', 1e3*ppa), 0.03, 0.2, C('red'));
mark(ax(2), 13.0, 10, sprintf('20 MHz limit: %.0f mV p-p (500 kHz ripple 20 mV p-p)', 1e3*ppb), 0.03, 0.45, C('blue'));
ttl(f, 'Q8.34  Same rail, two answers: the scope bandwidth setting decides the "ripple"');
footer(f, m); exportFig(f, cfg, 'q8_34');
end

% =========================================================================
%  Q8.35  BMS cell-sense RC filter (1 k + C): noise versus multiplexer settling time
% =========================================================================
function q35(cfg)
m = newModel('q8_35_bms_rc_filter');
Ts = 5e-6; en = 1e-6; Cv = [10e-9 100e-9 1e-6]; R = 1000; step_ = 0.05;
tt = linspace(0, 20e-3, 40001)'; sg = step_*(tt >= 1e-3);
for k = 1:3
    p = sprintf('%d', k);
    nV(m, ['Vn' p], en, Ts, 2500 + k); add(m, ['Vs' p], lib('CV')); w(m, ['Vs' p ':R2'], 'GND:L1');
    drive(m, ['vs' p], ['Vs' p ':R1'], [tt sg], 'V');
    w(m, ['Vs' p ':L1'], ['Vn' p ':R1']);
    add(m, ['R' p], lib('R'), 'R', '1000'); add(m, ['C' p], lib('C'), 'c', sprintf('%.12g', Cv(k)), 'c_unit', 'F');
    w(m, ['Vn' p ':L1'], ['R' p ':L1']); w(m, ['R' p ':R1'], ['C' p ':L1']); w(m, ['C' p ':R1'], 'GND:L1');
    vMeas(m, ['v' p], ['R' p ':R1'], 'GND:L1');
end
setSim(m, 20e-3, 'MaxStep', '1e-6');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Rn = zeros(1, 3); Tsm = Rn;
for k = 1:3
    s = sig(o, sprintf('v%d', k)); z = s.t > 8e-3; yy = rs(s, Ts, 8e-3 + Ts/2); Rn(k) = std(yy);
    tau = R*Cv(k); Tsm(k) = tau*log(step_/0.1e-3);
    fprintf('C %4.0f nF: tau %.0f us, corner %.3g kHz, noise %.4g uV rms, settle to 0.1 mV in %.3g ms\n', 1e9*Cv(k), 1e6*tau, 1/(2*pi*tau)/1e3, 1e6*Rn(k), 1e3*Tsm(k));
end
[f, ax] = newFig(2, [1.2 1]); cl = {C('red'), C('green'), C('blue')};
for k = 1:3
    s = sig(o, sprintf('v%d', k)); plot(ax(1), (s.t - 1e-3)*1e3, 1e3*s.y, 'Color', cl{k}, 'LineWidth', 0.9);
end
xlim(ax(1), [-0.3 8]); ylim(ax(1), [-5 62]); ylabel(ax(1), 'filter output (mV)'); xlabel(ax(1), 'time after the multiplexer switches (ms)');
legend(ax(1), {sprintf('10 nF: %.1f µV rms', 1e6*Rn(1)), sprintf('100 nF: %.1f µV rms', 1e6*Rn(2)), sprintf('1 µF: %.1f µV rms', 1e6*Rn(3))}, 'Location', 'southeast', 'Box', 'off');
ttl(f, 'Q8.35  BMS cell-sense RC filter (1 k\Omega + C): less noise costs slower settling');
yyaxis(ax(2), 'left'); loglog(ax(2), Cv*1e9, 1e6*Rn, 'o-', 'MarkerFaceColor', C('blue'), 'Color', C('blue')); set(ax(2), 'YScale', 'log'); ylabel(ax(2), 'noise (µV rms)'); ax(2).YColor = C('blue'); ylim(ax(2), [1 500]);
yyaxis(ax(2), 'right'); loglog(ax(2), Cv*1e9, 1e3*Tsm, 's-', 'MarkerFaceColor', C('red'), 'Color', C('red')); set(ax(2), 'YScale', 'log'); ylabel(ax(2), 'settle to 0.1 mV (ms)'); ax(2).YColor = C('red'); ylim(ax(2), [0.02 20]);
set(ax(2), 'XScale', 'log'); xlim(ax(2), [6 1700]); xlabel(ax(2), 'filter capacitor (nF)');
footer(f, m); exportFig(f, cfg, 'q8_35');
end
% =========================================================================
%  T8.8 helper: lock-in demodulator on a logged PS signal: multiply by 2*sin / 2*cos
%  reference at f0 and low-pass (two cascaded first-order sections, time constant tau).
% =========================================================================
function [X, Y] = lockin(t, v, f0, phase, tau)
dt = t(2) - t(1); a = exp(-dt/tau);
x = 2*v.*sin(2*pi*f0*t + phase); y = 2*v.*cos(2*pi*f0*t + phase);
X = filter(1 - a, [1 -a], filter(1 - a, [1 -a], x)); Y = filter(1 - a, [1 -a], filter(1 - a, [1 -a], y));
end

% =========================================================================
%  Q8.36  Lock-in: recover a 1 uV, 1 kHz signal buried 30 dB below the noise
% =========================================================================
function q36(cfg)
m = newModel('q8_36_lockin_recovery');
f0 = 1000; A = 1e-6*sqrt(2); Ts = 10e-6; T = 4; t = (0:1e-5:T)';
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [t A*sin(2*pi*f0*t)], 'V');
nV(m, 'Vn', 300e-9, Ts, 3601); w(m, 'Vs:L1', 'Vn:R1'); vMeas(m, 'v', 'Vn:L1', 'GND:L1');
setSim(m, T, 'MaxStep', sprintf('%.12g', Ts/2));
o = sim(m); s = sig(o, 'v');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tt = (Ts/2:Ts:T)'; v = interp1(s.t, s.y, tt);
taus = [0.01 0.1 0.3]; X = cell(1, 3); nr = zeros(1, 3);
for k = 1:3
    X{k} = lockin(tt, v, f0, 0, taus(k)); z = tt > 1.5;
    nr(k) = std(X{k}(z));
    fprintf('tau %.2f s: mean %.4g uV rms-equivalent, noise on output %.4g uV (theory %.4g)\n', taus(k), 1e6*mean(X{k}(z))/sqrt(2), 1e6*nr(k)/sqrt(2), 1e6*300e-9*sqrt(1/(8*taus(k))));
end
fprintf('broadband noise %.4g uV rms; signal 1 uV rms -> SNR %.1f dB before; after tau 0.3 s: %.1f dB\n', 1e6*std(v), 20*log10(1e-6/(std(v - A*sin(2*pi*f0*tt)))), 20*log10(1e-6/(nr(3)/sqrt(2))));
[f, ax] = newFig(2, [1 1.3]);
zz = tt > 0.1 & tt < 0.11;
plot(ax(1), (tt(zz) - 0.1)*1e3, 1e6*v(zz), 'Color', C('gray'), 'LineWidth', 0.8); plot(ax(1), (tt(zz) - 0.1)*1e3, 1e6*A*sin(2*pi*f0*tt(zz)), 'Color', C('red'), 'LineWidth', 1.3);
xlim(ax(1), [0 10]); ylim(ax(1), [-250 420]); ylabel(ax(1), 'µV'); xlabel(ax(1), 'time (ms)');
legend(ax(1), {'signal + noise', 'the 1 µV rms signal'}, 'Location', 'northeast', 'Box', 'off', 'Orientation', 'horizontal');
ttl(f, 'Q8.36  Lock-in detection: multiply by the reference, then low-pass (two poles, time constant \tau)');
cl = {C('gray'), C('blue'), C('red')};
for k = 1:3, plot(ax(2), tt, 1e6*X{k}/sqrt(2), 'Color', cl{k}, 'LineWidth', 0.9); end
yline(ax(2), 1, ':', 'Color', C('dark'), 'LineWidth', 1.2, 'HandleVisibility', 'off');
xlim(ax(2), [0 4]); ylim(ax(2), [-2 8]); ylabel(ax(2), 'in-phase output (µV rms)'); xlabel(ax(2), 'time (s)');
legend(ax(2), {sprintf('\\tau = 10 ms: noise %.2f µV', 1e6*nr(1)/sqrt(2)), sprintf('\\tau = 100 ms: noise %.2f µV', 1e6*nr(2)/sqrt(2)), sprintf('\\tau = 300 ms: noise %.2f µV', 1e6*nr(3)/sqrt(2))}, 'Location', 'northeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q8_36');
end

% =========================================================================
%  Q8.37  Dual-phase (I/Q) lock-in: signal phase unknown
% =========================================================================
function q37(cfg)
m = newModel('q8_37_lockin_quadrature');
f0 = 1000; A = 10e-6*sqrt(2); Ts = 10e-6; T = 2; t = (0:1e-5:T)'; ph = 60*pi/180;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [t A*sin(2*pi*f0*t + ph)], 'V');
nV(m, 'Vn', 100e-9, Ts, 3701); w(m, 'Vs:L1', 'Vn:R1'); vMeas(m, 'v', 'Vn:L1', 'GND:L1');
setSim(m, T, 'MaxStep', sprintf('%.12g', Ts/2));
o = sim(m); s = sig(o, 'v');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tt = (Ts/2:Ts:T)'; v = interp1(s.t, s.y, tt); [X, Y] = lockin(tt, v, f0, 0, 0.05); z = tt > 0.6;
x = mean(X(z))/sqrt(2); y = mean(Y(z))/sqrt(2); R = hypot(x, y); th = atan2(y, x)*180/pi;
fprintf('X %.4g uV, Y %.4g uV, R %.4g uV, phase %.2f deg (true 10 uV, 60 deg); X-only single phase reads %.4g uV\n', 1e6*x, 1e6*y, 1e6*R, th, 1e6*x);
errX = cos(ph);
fprintf('single-phase would read cos(60) = %.2f of true\n', errX);
[f, ax] = newFig(2, [1 1.3]);
plot(ax(1), tt, 1e6*X/sqrt(2), 'Color', C('blue')); plot(ax(1), tt, 1e6*Y/sqrt(2), 'Color', C('orange')); plot(ax(1), tt, 1e6*hypot(X, Y)/sqrt(2), 'Color', C('red'));
xlim(ax(1), [0 2]); ylim(ax(1), [0 13]); ylabel(ax(1), 'µV rms'); xlabel(ax(1), 'time (s)');
legend(ax(1), {sprintf('X = %.2f µV', 1e6*x), sprintf('Y = %.2f µV', 1e6*y), sprintf('R = \\surd(X^2 + Y^2) = %.2f µV', 1e6*R)}, 'Location', 'southeast', 'Box', 'off');
ttl(f, 'Q8.37  Unknown phase: one multiplier reads cos(\phi) of the signal, two (I and Q) read all of it');
plot(ax(2), 0, 0, '.', 'Color', 'w'); quiver(ax(2), 0, 0, 1e6*x, 1e6*y, 0, 'Color', C('red'), 'LineWidth', 1.6, 'MaxHeadSize', 0.2);
plot(ax(2), [0 1e6*x], [0 0], 'Color', C('blue'), 'LineWidth', 3); plot(ax(2), [1 1]*1e6*x, [0 1e6*y], 'Color', C('orange'), 'LineWidth', 2);
axis(ax(2), [-1 11 -1 11]); daspect(ax(2), [1 1 1]); xlabel(ax(2), 'X, in phase (µV)'); ylabel(ax(2), 'Y, quadrature (µV)');
text(ax(2), 1e6*x*0.5, 1e6*y*0.75, sprintf('\\phi = %.1f°', th), 'Color', C('red'), 'FontSize', 9);
footer(f, m); exportFig(f, cfg, 'q8_37');
end

% =========================================================================
%  Q8.38  Measuring a 1 mOhm cell impedance: 1 A ac at 1 kHz buried in inverter noise
% =========================================================================
function q38(cfg)
m = newModel('q8_38_cell_impedance_lockin');
f0 = 1000; Ac = 1*sqrt(2); Rc = 1e-3; Ts = 10e-6; T = 3; t = (0:1e-5:T)';
add(m, 'Ve', lib('CV')); w(m, 'Ve:R2', 'GND:L1');
drive(m, 've', 'Ve:R1', [t Ac*sin(2*pi*f0*t)], 'V');
add(m, 'Vint', lib('CV')); drive(m, 'vint', 'Vint:R1', [t 0.02*sin(2*pi*10050*t) + 0.002*sin(2*pi*50*t)], 'V');
add(m, 'Rcell', lib('R'), 'R', '0.001'); add(m, 'Rinj', lib('R'), 'R', '1');
w(m, 'Ve:L1', 'Rinj:L1'); w(m, 'Rcell:R1', 'GND:L1');
nV(m, 'Vn', 200e-9, Ts, 3801); w(m, 'Rcell:L1', 'Vint:R2'); w(m, 'Vint:L1', 'Vn:R1'); vMeas(m, 'v', 'Vn:L1', 'GND:L1'); iMeas(m, 'i', 'Rinj:R1', 'Rcell:L1');
setSim(m, T, 'MaxStep', sprintf('%.12g', Ts/2));
o = sim(m); s = sig(o, 'v'); si = sig(o, 'i');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tt = (Ts/2:Ts:T)'; v = interp1(s.t, s.y, tt); ic = interp1(si.t, si.y, tt);
[X, Y] = lockin(tt, v, f0, 0, 0.1); [Xi, Yi] = lockin(tt, ic, f0, 0, 0.1); z = tt > 1.5;
Z = (mean(X(z)) + 1j*mean(Y(z)))/(mean(Xi(z)) + 1j*mean(Yi(z)));
fprintf('Z = %.4g mOhm, phase %.2f deg (true 1 mOhm); pk interference on v %.3g mV, signal %.3g mV rms; std of |Z| %.3g uOhm\n', 1e3*abs(Z), angle(Z)*180/pi, 1e3*max(abs(v)), 1e3*Rc*abs(mean(Xi(z)))/sqrt(2)*1, ...
    1e6*std(hypot(X(z), Y(z))./hypot(Xi(z), Yi(z))));
[f, ax] = newFig(2, [1 1]);
zz = tt > 1 & tt < 1.01;
plot(ax(1), (tt(zz) - 1)*1e3, 1e3*v(zz), 'Color', C('gray'), 'LineWidth', 0.8); plot(ax(1), (tt(zz) - 1)*1e3, 1e3*Rc*ic(zz), 'Color', C('blue'), 'LineWidth', 1.2);
xlim(ax(1), [0 10]); ylim(ax(1), [-30 45]); ylabel(ax(1), 'cell voltage ac (mV)'); xlabel(ax(1), 'time (ms)');
legend(ax(1), {'measured: signal + inverter ripple + noise', 'wanted 1 kHz response'}, 'Location', 'northeast', 'Box', 'off', 'Orientation', 'horizontal');
ttl(f, 'Q8.38  Cell impedance by synchronous detection: 1 mV of signal under 20 mV of interference');
plot(ax(2), tt, 1e3*hypot(X, Y)./hypot(Xi, Yi), 'Color', C('red'));
xlim(ax(2), [0 3]); ylim(ax(2), [0 2]); ylabel(ax(2), '|Z| estimate (m\Omega)'); xlabel(ax(2), 'time (s), \tau = 100 ms');
mark(ax(2), 2.2, 1e3*abs(Z), sprintf('|Z| = %.3f m\\Omega, phase %.1f°', 1e3*abs(Z), angle(Z)*180/pi), 0.0, 0.3, C('red'));
footer(f, m); exportFig(f, cfg, 'q8_38');
end

% =========================================================================
%  Q8.39  Capacitance multiplier (emitter follower) vs plain RC and no filter
% =========================================================================
function q39(cfg)
m = newModel('q8_39_capacitance_multiplier');
T = 1.2; t = (0:5e-5:T)';
add(m, 'Vr', lib('CV')); w(m, 'Vr:R2', 'GND:L1'); drive(m, 'vr', 'Vr:R1', [t 15 + 0.1*sin(2*pi*100*t)], 'V');
add(m, 'Q', elib('NPN'), 'parameterization', '2', 'IS', '1e-14', 'BF', '100', 'C_BC', '5', 'C_BE', '10', 'RB', '0.5');
add(m, 'Rb', lib('R'), 'R', '1000'); add(m, 'Cb', lib('C'), 'c', '100e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '13.7');
w(m, 'Vr:L1', 'Q:R1'); w(m, 'Vr:L1', 'Rb:L1'); w(m, 'Rb:R1', 'Cb:L1'); w(m, 'Cb:R1', 'GND:L1'); w(m, 'Rb:R1', 'Q:L1');
add(m, 'RL', lib('R'), 'R', '130'); add(m, 'CL', lib('C'), 'c', '10e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '13');
w(m, 'Q:R2', 'RL:L1'); w(m, 'RL:R1', 'GND:L1'); w(m, 'Q:R2', 'CL:L1'); w(m, 'CL:R1', 'GND:L1'); vMeas(m, 'vo', 'Q:R2', 'GND:L1');
add(m, 'Rs', lib('R'), 'R', '10'); add(m, 'Cs', lib('C'), 'c', '100e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '13.9');
add(m, 'RL2', lib('R'), 'R', '130');
w(m, 'Vr:L1', 'Rs:L1'); w(m, 'Rs:R1', 'Cs:L1'); w(m, 'Cs:R1', 'GND:L1'); w(m, 'Rs:R1', 'RL2:L1'); w(m, 'RL2:R1', 'GND:L1');
vMeas(m, 'vrc', 'Rs:R1', 'GND:L1'); vMeas(m, 'vin', 'Vr:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-5');
o = sim(m); vo = sig(o, 'vo'); vrc = sig(o, 'vrc'); vin = sig(o, 'vin');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = @(s) s.t > 1.1;
pp = @(s) max(s.y(z(s))) - min(s.y(z(s)));
fprintf('input ripple %.4g mVpp; multiplier out %.4g mVpp (%.1f dB), dc %.3f V; 10 ohm RC out %.4g mVpp (%.1f dB), dc %.3f V\n', 1e3*pp(vin), 1e3*pp(vo), 20*log10(pp(vo)/pp(vin)), mean(vo.y(z(vo))), 1e3*pp(vrc), 20*log10(pp(vrc)/pp(vin)), mean(vrc.y(z(vrc))));
[f, ax] = newFig(3, [1 1 1]); cl = {C('gray'), C('green'), C('blue')};
zz = @(s) s.t > 1.17 & s.t < 1.19;
plot(ax(1), (vin.t(zz(vin)) - 1.17)*1e3, 1e3*(vin.y(zz(vin)) - mean(vin.y(z(vin)))), 'Color', cl{1});
plot(ax(2), (vrc.t(zz(vrc)) - 1.17)*1e3, 1e3*(vrc.y(zz(vrc)) - mean(vrc.y(z(vrc)))), 'Color', cl{2});
plot(ax(3), (vo.t(zz(vo)) - 1.17)*1e3, 1e3*(vo.y(zz(vo)) - mean(vo.y(z(vo)))), 'Color', cl{3});
for k = 1:3, xlim(ax(k), [0 20]); ylim(ax(k), [-130 170]); ylabel(ax(k), 'ac (mV)'); end
xlabel(ax(3), 'time (ms)');
mark(ax(1), 2.5, 100, sprintf('input rail: %.0f mV p-p at 100 Hz', 1e3*pp(vin)), 0.06, 0.1, C('dark'));
mark(ax(2), 2.5, 1e3*pp(vrc)/2, sprintf('10 \\Omega + 100 µF: %.0f mV p-p, dc %.2f V', 1e3*pp(vrc), mean(vrc.y(z(vrc)))), 0.06, 0.3, C('green'));
mark(ax(3), 7.5, 1e3*pp(vo)/2, sprintf('multiplier (1 k\\Omega, 100 µF, NPN): %.1f mV p-p, dc %.2f V', 1e3*pp(vo), mean(vo.y(z(vo)))), 0.03, 0.35, C('blue'));
ttl(f, 'Q8.39  Capacitance multiplier: the 100 µF works against the base current, not the load current');
footer(f, m); exportFig(f, cfg, 'q8_39');
end

% =========================================================================
%  Q8.40  Cleaning a switcher rail for an analog load: LC without damping rings; damped LC and RC
% =========================================================================
function q40(cfg)
m = newModel('q8_40_lc_filter_damping');
T = 3e-3; t = (0:2e-8:T)'; f0 = 500e3;
v = 5 + 0.02*sign(sin(2*pi*f0*t)); v(t > 1e-3) = v(t > 1e-3) + 0.1;
add(m, 'V', lib('CV')); w(m, 'V:R2', 'GND:L1'); drive(m, 'vin', 'V:R1', [t v], 'V');
nm = {'lc', 'damped', 'rc'};
for k = 1:3
    s = nm{k}; add(m, ['C' s], lib('C'), 'c', '47e-6', 'c_unit', 'F', 'r', '0.01', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '5');
    add(m, ['RL' s], lib('R'), 'R', '100');
    if k < 3
        add(m, ['L' s], lib('L'), 'l', '4.7e-6', 'l_unit', 'H', 'r', '0.02', 'r_unit', 'Ohm', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0.05');
        w(m, 'V:L1', ['L' s ':L1']); w(m, ['L' s ':R1'], ['C' s ':L1']);
    else
        add(m, 'Rr', lib('R'), 'R', '2.2'); w(m, 'V:L1', 'Rr:L1'); w(m, 'Rr:R1', ['C' s ':L1']);
    end
    w(m, ['C' s ':R1'], 'GND:L1'); w(m, ['C' s ':L1'], ['RL' s ':L1']); w(m, ['RL' s ':R1'], 'GND:L1');
    vMeas(m, ['v' s], ['C' s ':L1'], 'GND:L1');
end
add(m, 'Rd', lib('R'), 'R', '0.33'); add(m, 'Cd', lib('C'), 'c', '470e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '5');
w(m, 'Cdamped:L1', 'Rd:L1'); w(m, 'Rd:R1', 'Cd:L1'); w(m, 'Cd:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-7');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
S = {sig(o, 'vlc'), sig(o, 'vdamped'), sig(o, 'vrc')}; R = zeros(3, 2);
for k = 1:3
    s = S{k}; zr = s.t > 0.7e-3 & s.t < 0.98e-3; zs = s.t > 1e-3 & s.t < 3e-3;
    R(k, :) = [max(s.y(zr)) - min(s.y(zr)), max(s.y(zs)) - (mean(s.y(s.t > 2.8e-3)))];
end
fprintf('ripple mVpp: LC %.3g, damped %.3g, RC %.3g; overshoot after 100 mV step: LC %.3g mV, damped %.3g mV, RC %.3g mV\n', 1e3*R(:,1), 1e3*R(:,2));
fprintf('LC resonance %.3g kHz, characteristic Z %.3g ohm\n', 1/(2*pi*sqrt(4.7e-6*47e-6))/1e3, sqrt(4.7e-6/47e-6));
[f, ax] = newFig(2, [1.3 1]); cl = {C('red'), C('blue'), C('green')};
for k = 1:3
    s = S{k}; plot(ax(1), s.t*1e3, 1e3*(s.y - 5), 'Color', cl{k}, 'LineWidth', 0.8);
end
xlim(ax(1), [0.9 3]); ylim(ax(1), [-30 220]); ylabel(ax(1), 'output - 5 V (mV)'); xlabel(ax(1), 'time (ms): +100 mV input step at 1 ms');
legend(ax(1), {sprintf('bare LC: overshoot %.0f mV', 1e3*R(1,2)), sprintf('LC + damping branch: %.0f mV', 1e3*R(2,2)), sprintf('2.2 \\Omega RC: %.0f mV', 1e3*R(3,2))}, 'Location', 'northeast', 'Box', 'off');
ttl(f, 'Q8.40  A low-loss LC filter rings; a series R-C damping branch tames it');
bar(ax(2), 1:3, 1e3*R(:,1), 0.55, 'FaceColor', C('blue'), 'EdgeColor', 'none', 'FaceAlpha', 0.8);
set(ax(2), 'YScale', 'log'); ax(2).XTick = 1:3; ax(2).XTickLabel = {'bare LC', 'damped LC', '2.2 \Omega RC'}; ylabel(ax(2), 'ripple (mV p-p)'); ylim(ax(2), [0.05 20]); xlim(ax(2), [0.4 3.6]);
for k = 1:3, text(ax(2), k, 1e3*R(k,1)*1.6, sprintf('%.2f mV', 1e3*R(k,1)), 'HorizontalAlignment', 'center', 'FontSize', 9); end
footer(f, m); exportFig(f, cfg, 'q8_40');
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

% =========================================================================
%  Extra helpers for the noise chapter (Simscape Electrical blocks)
% =========================================================================
function p = elib(key)
switch key
    case 'NR',   p = 'ee_lib/Passive/Resistor';
    case 'NV',   p = 'ee_lib/Sources/Voltage Source';
    case 'NI',   p = 'ee_lib/Sources/Current Source';
    case 'OPA',  p = 'ee_lib/Integrated Circuits/Band-Limited Op-Amp';
    case 'NPN',  p = sprintf('ee_lib/Semiconductors &\nConverters/NPN Bipolar\nTransistor');
    case 'PNP',  p = sprintf('ee_lib/Semiconductors &\nConverters/PNP Bipolar\nTransistor');
    case 'NJF',  p = sprintf('ee_lib/Semiconductors &\nConverters/N-Channel JFET');
    case 'MI',   p = 'ee_lib/Passive/Transformers/Mutual Inductor';
end
end

function [ta, tb] = nR(m, name, R, Ts, seed, T)
% Resistor with Johnson noise: noiseless R (block name) in series with a white noise
% voltage source (block [name 'n'], PSD 4kTR, bandwidth 1/(2 Ts)) at temperature T (degC).
% Returns the two outer terminals.
if nargin < 6, T = 25; end
add(m, name, lib('R'), 'R', sprintf('%.12g', R));
nV(m, [name 'n'], sqrt(4*1.380649e-23*(T + 273.15)*R), Ts, seed);
w(m, [name ':R1'], [name 'n:L1']); ta = [name ':L1']; tb = [name 'n:R1'];
end

function nV(m, name, en, Ts, seed, vdc)
% Voltage source (L1 = +, R1 = -): dc value plus white noise of density en (V/rtHz).
if nargin < 6, vdc = 0; end
add(m, name, elib('NV'), 'dc_voltage', sprintf('%.12g', vdc), 'noise_mode', 'ee.enum.sources.noise.Enabled', ...
    'repeatability', 'ee.enum.sources.repeatability.SpecifySeed', 'user_seed', num2str(seed), ...
    'PSD', sprintf('%.12g', en^2), 'sample_time', sprintf('%.12g', Ts));
end

function nI(m, name, in, Ts, seed, idc)
% Current source: pushes idc plus white noise of density in (A/rtHz) out of L1 (returns into R1).
if nargin < 6, idc = 0; end
add(m, name, elib('NI'), 'dc_current', sprintf('%.12g', idc), 'noise_mode', 'ee.enum.sources.noise.Enabled', ...
    'repeatability', 'ee.enum.sources.repeatability.SpecifySeed', 'user_seed', num2str(seed), ...
    'PSD', sprintf('%.12g', in^2), 'sample_time', sprintf('%.12g', Ts));
end

function opa(m, name, gbw, A0)
% Single-pole op-amp (L1 = +in, L2 = -in, R1 = out): gain A0, GBW gbw, rails +/-15 V, fast slew.
if nargin < 4, A0 = 1e6; end
add(m, name, elib('OPA'), 'A', sprintf('%.12g', A0), 'f', sprintf('%.12g', gbw/A0), 'Rin', '1e12', ...
    'Rout', '1', 'Vdotmax', '1e9', 'Vmin', '-15', 'Vmax', '15');
end

function y = rs(s, Ts, t0, t1)
% Uniformly resampled copy of logged signal s on [t0, t1] with step Ts.
if nargin < 4, t1 = s.t(end); end
tt = (t0:Ts:t1)'; y = interp1(s.t, s.y, tt);
end

function [f, d] = nsd(y, fs, nfft)
% One-sided noise spectral density (units/rtHz) by Welch averaging.
[P, f] = pwelch(y - mean(y), hann(nfft), nfft/2, nfft, fs); d = sqrt(P);
end
