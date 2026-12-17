function make_waveforms_ch06(qs)
%MAKE_WAVEFORMS_CH05 Build the Simscape models for Chapter 6 (Filters),
% simulate them and export annotated waveform plots (part 6 of each question).
%
%   make_waveforms_ch06          % all questions
%   make_waveforms_ch06([2 9])   % only Q6.2 and Q6.9
%
% Models are saved to simulations/models/q6_K_*.slx, plots to diagrams/waveforms/q6_K.png.

if nargin < 1, qs = 1:30; end
here = fileparts(mfilename('fullpath'));
cfg.models = fullfile(here, 'models');
cfg.plots  = fullfile(here, '..', 'diagrams', 'waveforms');
if ~exist(cfg.models, 'dir'), mkdir(cfg.models); end
if ~exist(cfg.plots, 'dir'), mkdir(cfg.plots); end
load_system('fl_lib'); load_system('nesl_utility'); load_system('ee_lib');
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 8.5, 'defaultLineLineWidth', 1.6);

fns = arrayfun(@(k) str2func(sprintf('q%d', k)), 1:30, 'UniformOutput', false);
for q = qs
    fprintf('\n===== Question 6.%d =====\n', q);
    try
        fns{q}(cfg);
    catch e
        fprintf(2, 'Q6.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

% =========================================================================
%  Chapter-6 helpers: op-amp (Band-Limited Op-Amp, L1 = +, L2 = -, R1 = out)
%  with an optional input offset source.  oa() returns the name of the port
%  that acts as the "+" input (behind the Vos source when vos is given).
% =========================================================================
function pin = oa(m, nm, varargin)
p = struct('A', 1e6, 'f', 1, 'sr', 1e6, 'vmin', -15, 'vmax', 15, 'rout', 1, 'rin', 1e12, 'vos', [], 'ideal', false);
for k = 1:2:numel(varargin), p.(varargin{k}) = varargin{k+1}; end
if p.ideal
    add(m, nm, 'fl_lib/Electrical/Electrical Elements/Op-Amp');
else
    add(m, nm, 'ee_lib/Integrated Circuits/Band-Limited Op-Amp', 'A', num2str(p.A), 'f', num2str(p.f), ...
        'Vdotmax', num2str(p.sr), 'Vmin', num2str(p.vmin), 'Vmax', num2str(p.vmax), 'Rout', num2str(p.rout), 'Rin', num2str(p.rin), 'V0', num2str(max(p.vmin, min(0, p.vmax))));
end
pin = [nm ':L1'];
if ~isempty(p.vos)
    add(m, ['Vos_' nm], lib('V'), 'v0', num2str(p.vos));
    w(m, ['Vos_' nm ':L1'], [nm ':L1']); pin = ['Vos_' nm ':R1'];
end
end

function cs(m, nm, node, val, T, g)
% Constant current val (A) pushed into 'node' (returns via GND).
if nargin < 6, g = 'GND:L1'; end
add(m, nm, lib('CI')); w(m, [nm ':L1'], node); w(m, [nm ':R2'], g);
drive(m, nm, [nm ':R1'], [0 val; T val], 'A');
end

function g = gnet(m, s)
% Separate ground + solver for copy s of a multi-copy model; returns its ground port.
add(m, ['Solver' s], 'nesl_utility/Solver Configuration'); add(m, ['GND' s], lib('GND'));
w(m, ['Solver' s ':R1'], ['GND' s ':L1']); g = ['GND' s ':L1'];
end

% =========================================================================
%  Chapter-6 helpers
% =========================================================================
function sweep_src(m)
% sinusoidal test source for ac_sweep: drive 'vs' into 'Vs', measure 'vi'
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [0 0; 1 0], 'V');
vMeas(m, 'vi', 'Vs:L1', 'GND:L1');
end

function c = cap(m, nm, val, varargin)
c = add(m, nm, lib('C'), 'c', sprintf('%.9g', val), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0', varargin{:});
end

function semi_bode(ax, ff, H, col, sty)
if nargin < 5, sty = '-'; end
semilogx(ax, ff, 20*log10(abs(H)), sty, 'Color', col, 'LineWidth', 1.1);
end

function dots(ax, fq, G, col, mk)
if nargin < 5, mk = 'o'; end
semilogx(ax, fq, 20*log10(G), mk, 'MarkerFaceColor', col, 'MarkerEdgeColor', 'w', 'MarkerSize', 6, 'HandleVisibility', 'off');
end

% =========================================================================
%  Q6.1  1 kHz RC lowpass: one section, two cascaded (unbuffered), two buffered
% =========================================================================
function q1(cfg)
m = newModel('q6_1_cascaded_rc'); sweep_src(m);
R = 1e3; Cv = 1/(2*pi*1e3*R);
add(m, 'Ra', lib('R'), 'R', num2str(R)); cap(m, 'Ca', Cv);
w(m, 'Vs:L1', 'Ra:L1'); w(m, 'Ra:R1', 'Ca:L1'); w(m, 'Ca:R1', 'GND:L1');
add(m, 'Rb1', lib('R'), 'R', num2str(R)); cap(m, 'Cb1', Cv); add(m, 'Rb2', lib('R'), 'R', num2str(R)); cap(m, 'Cb2', Cv);
w(m, 'Vs:L1', 'Rb1:L1'); w(m, 'Rb1:R1', 'Cb1:L1'); w(m, 'Cb1:R1', 'GND:L1'); w(m, 'Rb1:R1', 'Rb2:L1'); w(m, 'Rb2:R1', 'Cb2:L1'); w(m, 'Cb2:R1', 'GND:L1');
add(m, 'Rc1', lib('R'), 'R', num2str(R)); cap(m, 'Cc1', Cv); add(m, 'Rc2', lib('R'), 'R', num2str(R)); cap(m, 'Cc2', Cv);
w(m, 'Vs:L1', 'Rc1:L1'); w(m, 'Rc1:R1', 'Cc1:L1'); w(m, 'Cc1:R1', 'GND:L1');
p = oa(m, 'Uc', 'ideal', true); w(m, 'Rc1:R1', p); w(m, 'Uc:R1', 'Uc:L2');
w(m, 'Uc:R1', 'Rc2:L1'); w(m, 'Rc2:R1', 'Cc2:L1'); w(m, 'Cc2:R1', 'GND:L1');
vMeas(m, 'oa', 'Ca:L1', 'GND:L1'); vMeas(m, 'ob', 'Cb2:L1', 'GND:L1'); vMeas(m, 'oc', 'Cc2:L1', 'GND:L1');
setSim(m, 1);
fq = [100 300 1e3 3e3 10e3 30e3 100e3];
G = ac_sweep(m, fq, {'oa', 'ob', 'oc'});
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
GdB = 20*log10(G);
fprintf('f: %s\none: %s\ncascade: %s\nbuffered: %s\n', num2str(fq), num2str(GdB(1, :), '%.2f '), num2str(GdB(2, :), '%.2f '), num2str(GdB(3, :), '%.2f '));
ff = logspace(1.5, 5.3, 300); s = 1j*ff/1e3;
H1 = 1./(1 + s); H3 = H1.^2; H2 = 1./(1 + 3*s + s.^2);
[f, ax] = newFig(1, 1.9); set(ax, 'XScale', 'log');
cols = {C('green'), C('red'), C('blue')};
semi_bode(ax, ff, H1, cols{1}); semi_bode(ax, ff, H2, cols{2}); semi_bode(ax, ff, H3, cols{3});
for k = 1:3, dots(ax, fq, G(k, :), cols{k}); end
xlim(ax, [30 2e5]); ylim(ax, [-90 5]); ylabel(ax, 'gain (dB)'); xlabel(ax, 'frequency (Hz)   (dots: Simscape)');
legend(ax, {'one section, 1 k\Omega + 159 nF', 'two identical sections, unbuffered', 'two sections with a buffer between'}, 'Location', 'southwest', 'Box', 'off');
mark(ax, 1e3, GdB(1, 3), sprintf('%.1f dB at 1 kHz', GdB(1, 3)), 0.03, 0.08, cols{1});
mark(ax, 1e3, GdB(3, 3), sprintf('%.1f dB', GdB(3, 3)), 0.03, 0.02, cols{3});
mark(ax, 1e3, GdB(2, 3), sprintf('%.1f dB: the 2nd section loads the 1st', GdB(2, 3)), 0.04, -0.07, cols{2});
mark(ax, 1e5, GdB(2, 7), sprintf('100 kHz: %.0f / %.0f dB (40 dB/decade)', GdB(2, 7), GdB(3, 7)), -0.04, 0.2, cols{2});
ttl(f, 'Q6.1  Cascading RC lowpass sections: steeper skirts, but a soft knee and loading between stages');
footer(f, m); exportFig(f, cfg, 'q6_1');
end

% =========================================================================
%  Q6.2  12 V, 200 kHz PWM into a 22 uH / 22 uF output filter: ripple and load-step ringing
% =========================================================================
function q2(cfg)
m = newModel('q6_2_pwm_lc_filter'); T = 3e-3; fs = 200e3;
t = (0:1/fs/40:T)'; pw = 12*(mod(t*fs, 1) < 0.5);
add(m, 'Vp', lib('CV')); w(m, 'Vp:R2', 'GND:L1'); drive(m, 'vp', 'Vp:R1', [t pw], 'V');
add(m, 'L', lib('L'), 'l', '22e-6', 'l_unit', 'H', 'r', '0.02', 'r_unit', 'Ohm', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '-0.331');
add(m, 'Co', lib('C'), 'c', '22e-6', 'c_unit', 'F', 'r', '0.005', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '6');
add(m, 'Rl', lib('R'), 'R', '600'); add(m, 'Rs', lib('R'), 'R', '6.67'); add(m, 'Sw', lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-9');
w(m, 'Vp:L1', 'L:L1'); w(m, 'L:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1'); w(m, 'L:R1', 'Rl:L1'); w(m, 'Rl:R1', 'GND:L1');
w(m, 'L:R1', 'Sw:L1'); w(m, 'Sw:R2', 'Rs:L1'); w(m, 'Rs:R1', 'GND:L1');
drive(m, 'sw', 'Sw:R1', [0 0; 1.5e-3 0; 1.5e-3 + 1e-8 1; T 1], '1');
vMeas(m, 'vo', 'L:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-7');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v = sig(o, 'vo');
z1 = v.t > 1.45e-3 & v.t < 1.47e-3; z2 = v.t > 2.95e-3 & v.t < 2.97e-3;
rp1 = max(v.y(z1)) - min(v.y(z1)); rp2 = max(v.y(z2)) - min(v.y(z2)); zz = v.t > 1.5e-3 & v.t < 2e-3; dip = 6 - min(v.y(zz));
f0 = 1/(2*pi*sqrt(22e-6*22e-6));
fprintf('f0 %.2f kHz, Z0 %.2f ohm; ripple light %.1f mV p-p, heavy %.1f mV p-p; dip at 0.01->0.9 A step %.2f V\n', f0/1e3, 1, 1e3*rp1, 1e3*rp2, dip);
[f, ax] = newFig(2, [1.2 0.9]);
plot(ax(1), v.t*1e3, v.y, 'Color', C('blue'));
xlim(ax(1), [1 3]); ylim(ax(1), [4.5 6.8]); ylabel(ax(1), 'V_{out} (V)');
mark(ax(1), 1.6, min(v.y(zz)), sprintf('load step 10 mA \\rightarrow 0.9 A: dips %.2f V and rings at f_0 = %.1f kHz', dip, f0/1e3), 0.03, -0.12, C('blue'));
text(ax(1), 1.02, 6.6, 'light load (600 \Omega): Q is high, the LC rings for many cycles', 'FontSize', 8, 'Color', C('dark'));
zz2 = v.t > 1.45e-3 & v.t < 1.47e-3; zz3 = v.t > 2.95e-3 & v.t < 2.97e-3;
plot(ax(2), (v.t(zz2) - 1.45e-3)*1e6, 1e3*(v.y(zz2) - mean(v.y(zz2))), 'Color', C('orange'));
plot(ax(2), (v.t(zz3) - 2.95e-3)*1e6, 1e3*(v.y(zz3) - mean(v.y(zz3))), 'Color', C('red'));
xlim(ax(2), [0 20]); ylim(ax(2), [-25 35]); ylabel(ax(2), 'ripple (mV)'); xlabel(ax(2), 'time (µs): 200 kHz PWM, 50 % duty, into 22 µH + 22 µF');
legend(ax(2), {sprintf('600 \\Omega load: %.1f mV p-p', 1e3*rp1), sprintf('6 \\Omega load: %.1f mV p-p', 1e3*rp2)}, 'Location', 'northeast', 'Box', 'off');
ttl(f, 'Q6.2  PWM output LC filter (f_0 = 7.2 kHz): low ripple, but a lightly damped resonance');
footer(f, m); exportFig(f, cfg, 'q6_2');
end

% =========================================================================
%  Q6.3  1 kOhm + 100 nF lowpass: an ideal capacitor vs an MLCC with ESR and ESL
% =========================================================================
function q3(cfg)
m = newModel('q6_3_rc_parasitics'); sweep_src(m);
add(m, 'Ra', lib('R'), 'R', '1e3'); cap(m, 'Ca', 100e-9); w(m, 'Vs:L1', 'Ra:L1'); w(m, 'Ra:R1', 'Ca:L1'); w(m, 'Ca:R1', 'GND:L1');
add(m, 'Rb', lib('R'), 'R', '1e3'); cap(m, 'Cb', 100e-9); add(m, 'Rb2', lib('R'), 'R', '0.02');
add(m, 'Lb', lib('L'), 'l', '1e-9', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
add(m, 'Cp', lib('C'), 'c', '0.1e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Vs:L1', 'Rb:L1'); w(m, 'Rb:R1', 'Cb:L1'); w(m, 'Cb:R1', 'Rb2:L1'); w(m, 'Rb2:R1', 'Lb:L1'); w(m, 'Lb:R1', 'GND:L1');
w(m, 'Vs:L1', 'Cp:L1'); w(m, 'Cp:R1', 'Rb:R1');
vMeas(m, 'oa', 'Ca:L1', 'GND:L1'); vMeas(m, 'ob', 'Rb:R1', 'GND:L1');
setSim(m, 1);
fq = [1e3 1e4 1e5 1e6 5e6 15.9e6 50e6 2e8];
G = ac_sweep(m, fq, {'oa', 'ob'}, 30);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
GdB = 20*log10(G);
fprintf('f: %s\nideal: %s\nreal: %s\n', num2str(fq), num2str(GdB(1, :), '%.1f '), num2str(GdB(2, :), '%.1f '));
ff = logspace(2, 8.6, 400); w0 = 2*pi*ff;
Zc = 0.02 + 1j*w0*1e-9 + 1./(1j*w0*100e-9); Zr = 1./(1/1e3 + 1j*w0*0.1e-12);
Hr = Zc./(Zr + Zc); Hi = 1./(1 + 1j*w0*1e3*100e-9);
[f, ax] = newFig(1, 1.8); set(ax, 'XScale', 'log');
semi_bode(ax, ff, Hi, C('gray'), '--'); semi_bode(ax, ff, Hr, C('red'));
dots(ax, fq, G(1, :), C('gray')); dots(ax, fq, G(2, :), C('red'));
xlim(ax, [100 4e8]); ylim(ax, [-130 5]); ylabel(ax, 'gain (dB)'); xlabel(ax, 'frequency (Hz)   (dots: Simscape)');
legend(ax, {'ideal R and C: -20 dB/decade forever', 'MLCC with 20 m\Omega ESR + 1 nH ESL, resistor with 0.1 pF'}, 'Location', 'southwest', 'Box', 'off');
mark(ax, 15.9e6, GdB(2, 6), sprintf('best %.0f dB at the capacitor''s self-resonance (16 MHz)', GdB(2, 6)), -0.04, -0.08, C('red'));
mark(ax, 2e8, GdB(2, 8), sprintf('200 MHz: only %.0f dB (ideal %.0f dB)', GdB(2, 8), GdB(1, 8)), -0.05, 0.25, C('red'));
ttl(f, 'Q6.3  Ultimate attenuation of a real RC lowpass: capacitor ESL and resistor capacitance');
footer(f, m); exportFig(f, cfg, 'q6_3');
end

% =========================================================================
%  Q6.4  3-pole LC Butterworth (1 MHz, 50 Ohm): properly terminated vs 1 MOhm load vs 0 Ohm source
% =========================================================================
function q4(cfg)
m = newModel('q6_4_lc_termination'); sweep_src(m);
fc = 1e6; R0 = 50; C1 = 1/(2*pi*fc*R0); L2 = 2*R0/(2*pi*fc);
cfgs = {'a', 50, 50; 'b', 50, 1e6; 'c', 1e-3, 50};
for k = 1:3
    [s, rs, rl] = cfgs{k, :};
    add(m, ['Rs' s], lib('R'), 'R', num2str(rs)); cap(m, ['C1' s], C1); cap(m, ['C3' s], C1);
    add(m, ['L' s], lib('L'), 'l', num2str(L2), 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
    add(m, ['Rl' s], lib('R'), 'R', num2str(rl));
    w(m, 'Vs:L1', ['Rs' s ':L1']); w(m, ['Rs' s ':R1'], ['C1' s ':L1']); w(m, ['C1' s ':R1'], 'GND:L1');
    w(m, ['Rs' s ':R1'], ['L' s ':L1']); w(m, ['L' s ':R1'], ['C3' s ':L1']); w(m, ['C3' s ':R1'], 'GND:L1');
    w(m, ['L' s ':R1'], ['Rl' s ':L1']); w(m, ['Rl' s ':R1'], 'GND:L1');
    vMeas(m, ['o' s], ['L' s ':R1'], 'GND:L1');
end
setSim(m, 1);
fq = [1e5 3e5 5e5 7e5 8.5e5 1e6 1.4e6 2e6 5e6];
G = ac_sweep(m, fq, {'oa', 'ob', 'oc'}, 60);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
GdB = 20*log10(G); GdB(1, :) = GdB(1, :) + 6.0206; GdB(2, :) = GdB(2, :);
fprintf('f: %s\n50/50 (+6dB ref): %s\n50/1M: %s\n0/50: %s\n', num2str(fq), num2str(GdB(1, :), '%.2f '), num2str(GdB(2, :), '%.2f '), num2str(GdB(3, :), '%.2f '));
[f, ax] = newFig(1, 1.8); set(ax, 'XScale', 'log');
cols = {C('blue'), C('red'), C('orange')};
for k = 1:3, semilogx(ax, fq, GdB(k, :), '-o', 'Color', cols{k}, 'MarkerFaceColor', cols{k}, 'MarkerEdgeColor', 'w', 'MarkerSize', 6); end
xlim(ax, [8e4 6e6]); ylim(ax, [-45 22]); ylabel(ax, 'gain relative to the ideal passband (dB)'); xlabel(ax, 'frequency (Hz)   (Simscape points, 3-pole LC Butterworth for f_c = 1 MHz in a 50 \Omega system)');
legend(ax, {'50 \Omega source, 50 \Omega load (as designed; +6 dB to remove the divider)', '50 \Omega source, 1 M\Omega load (scope input)', '0 \Omega source (op-amp), 50 \Omega load'}, 'Location', 'southwest', 'Box', 'off');
[pk, ip] = max(GdB(2, :)); [pk3, ip3] = max(GdB(3, :));
mark(ax, fq(6), GdB(1, 6), sprintf('%.1f dB at 1 MHz', GdB(1, 6)), 0.04, -0.15, cols{1});
mark(ax, fq(ip), pk, sprintf('+%.0f dB peak at %.2f MHz', pk, fq(ip)/1e6), 0.04, 0.03, cols{2});
mark(ax, fq(ip3), pk3, sprintf('+%.1f dB at %.2f MHz', pk3, fq(ip3)/1e6), -0.05, 0.12, cols{3});
ttl(f, 'Q6.4  A passive LC filter is only Butterworth with the source and load it was designed for');
footer(f, m); exportFig(f, cfg, 'q6_4');
end

% =========================================================================
%  Q6.5  Same f_3dB = 1 kHz: three buffered RC sections vs a 3-pole LC Butterworth
% =========================================================================
function q5(cfg)
m = newModel('q6_5_rc_vs_butterworth'); sweep_src(m);
fs = 1e3/sqrt(2^(1/3) - 1); R = 1e3; Cs = 1/(2*pi*fs*R);
node = 'Vs:L1';
for k = 1:3
    s = num2str(k);
    add(m, ['R' s], lib('R'), 'R', num2str(R)); cap(m, ['C' s], Cs);
    w(m, node, ['R' s ':L1']); w(m, ['R' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    p = oa(m, ['U' s], 'ideal', true); w(m, ['R' s ':R1'], p); w(m, ['U' s ':R1'], ['U' s ':L2']); node = ['U' s ':R1'];
end
vMeas(m, 'orc', node, 'GND:L1');
R0 = 1e3; C1 = 1/(2*pi*1e3*R0); L2 = 2*R0/(2*pi*1e3);
add(m, 'Rsb', lib('R'), 'R', num2str(R0)); cap(m, 'Cb1', C1); cap(m, 'Cb3', C1);
add(m, 'Lb', lib('L'), 'l', num2str(L2), 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0'); add(m, 'Rlb', lib('R'), 'R', num2str(R0));
w(m, 'Vs:L1', 'Rsb:L1'); w(m, 'Rsb:R1', 'Cb1:L1'); w(m, 'Cb1:R1', 'GND:L1'); w(m, 'Rsb:R1', 'Lb:L1'); w(m, 'Lb:R1', 'Cb3:L1'); w(m, 'Cb3:R1', 'GND:L1');
w(m, 'Lb:R1', 'Rlb:L1'); w(m, 'Rlb:R1', 'GND:L1');
vMeas(m, 'obw', 'Lb:R1', 'GND:L1');
setSim(m, 1);
fq = [100 300 700 1e3 2e3 5e3 10e3];
G = ac_sweep(m, fq, {'orc', 'obw'}, 30);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
GdB = 20*log10(G); GdB(2, :) = GdB(2, :) + 6.0206;
fprintf('f: %s\nRC x3: %s\nButterworth: %s\n', num2str(fq), num2str(GdB(1, :), '%.2f '), num2str(GdB(2, :), '%.2f '));
ff = logspace(1.5, 4.3, 300); Hrc = (1./(1 + 1j*ff/fs)).^3; Hb = 1./sqrt(1 + (ff/1e3).^6);
[f, ax] = newFig(1, 1.8); set(ax, 'XScale', 'log');
semi_bode(ax, ff, Hrc, C('orange')); semi_bode(ax, ff, Hb, C('blue'));
dots(ax, fq, G(1, :), C('orange')); dots(ax, fq, 10.^(GdB(2, :)/20), C('blue'));
xlim(ax, [50 2e4]); ylim(ax, [-75 5]); ylabel(ax, 'gain (dB)'); xlabel(ax, 'frequency (Hz)   (dots: Simscape; both -3 dB at 1 kHz)');
legend(ax, {'three buffered RC sections (each at 1.96 kHz)', '3-pole LC Butterworth (1 k\Omega terminations, +6 dB)'}, 'Location', 'southwest', 'Box', 'off');
mark(ax, 2e3, GdB(1, 5), sprintf('2 kHz: %.1f dB', GdB(1, 5)), 0.04, 0.06, C('orange'));
mark(ax, 2e3, GdB(2, 5), sprintf('2 kHz: %.1f dB', GdB(2, 5)), -0.04, -0.12, C('blue'));
mark(ax, 1e4, GdB(1, 7), sprintf('10 kHz: %.0f dB', GdB(1, 7)), -0.03, 0.12, C('orange'));
mark(ax, 1e4, GdB(2, 7), sprintf('10 kHz: %.0f dB', GdB(2, 7)), -0.03, -0.12, C('blue'));
mark(ax, 700, GdB(1, 3), sprintf('700 Hz: %.1f dB (soft knee)', GdB(1, 3)), -0.04, -0.15, C('orange'));
ttl(f, 'Q6.5  Same order, same -3 dB point: RC cascade vs Butterworth (resonant LC) response');
footer(f, m); exportFig(f, cfg, 'q6_5');
end

% =========================================================================
%  Chapter-6 helper: unity-gain Sallen-Key lowpass, input node 'in', returns output port name
%  R1 = R2 = R, C1 (from the middle node to the output) and C2 (from + input to ground)
% =========================================================================
function o = sk_lp(m, s, in, f0, Q, R, varargin)
w0 = 2*pi*f0; c1 = 2*Q/(w0*R); c2 = 1/(2*Q*w0*R);
add(m, ['Ra' s], lib('R'), 'R', num2str(R)); add(m, ['Rb' s], lib('R'), 'R', num2str(R));
cap(m, ['C1' s], c1); cap(m, ['C2' s], c2);
if isempty(varargin), varargin = {'ideal', true}; end
p = oa(m, ['U' s], varargin{:});
w(m, in, ['Ra' s ':L1']); w(m, ['Ra' s ':R1'], ['Rb' s ':L1']); w(m, ['Rb' s ':R1'], p);
w(m, p, ['C2' s ':L1']); w(m, ['C2' s ':R1'], 'GND:L1');
w(m, ['Ra' s ':R1'], ['C1' s ':L1']); w(m, ['C1' s ':R1'], ['U' s ':R1']); w(m, ['U' s ':R1'], ['U' s ':L2']);
o = ['U' s ':R1'];
end

% =========================================================================
%  Q6.6  Op-amp gyrator as a 0.1 H inductor: parallel LC with 100 nF vs a real 0.1 H coil
% =========================================================================
function q6(cfg)
m = newModel('q6_6_gyrator'); sweep_src(m);
% a: real inductor 0.1 H with 100 ohm winding resistance
add(m, 'Rsa', lib('R'), 'R', '10e3'); cap(m, 'Cpa', 100e-9);
add(m, 'La', lib('L'), 'l', '0.1', 'l_unit', 'H', 'r', '100', 'r_unit', 'Ohm', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
w(m, 'Vs:L1', 'Rsa:L1'); w(m, 'Rsa:R1', 'Cpa:L1'); w(m, 'Cpa:R1', 'GND:L1'); w(m, 'Rsa:R1', 'La:L1'); w(m, 'La:R1', 'GND:L1');
% b: gyrator: X --C (10 nF)-- A --R (100k)-- GND ; follower from A ; RL (100) from follower out to X
add(m, 'Rsb', lib('R'), 'R', '10e3'); cap(m, 'Cpb', 100e-9);
w(m, 'Vs:L1', 'Rsb:L1'); w(m, 'Rsb:R1', 'Cpb:L1'); w(m, 'Cpb:R1', 'GND:L1');
cap(m, 'Cg', 10e-9); add(m, 'Rg', lib('R'), 'R', '100e3'); add(m, 'RLg', lib('R'), 'R', '100');
p = oa(m, 'Ug', 'A', 1e5, 'f', 100, 'sr', 10e6, 'vmin', -12, 'vmax', 12, 'rout', 1);
w(m, 'Rsb:R1', 'Cg:L1'); w(m, 'Cg:R1', 'Rg:L1'); w(m, 'Rg:R1', 'GND:L1'); w(m, 'Cg:R1', p); w(m, 'Ug:R1', 'Ug:L2');
w(m, 'Ug:R1', 'RLg:L1'); w(m, 'RLg:R1', 'Rsb:R1');
vMeas(m, 'oa', 'Rsa:R1', 'GND:L1'); vMeas(m, 'ob', 'Rsb:R1', 'GND:L1');
setSim(m, 1);
fq = [300 800 1200 1450 1592 1750 2100 3000 8000];
G = ac_sweep(m, fq, {'oa', 'ob'}, 60);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
GdB = 20*log10(G);
fprintf('f: %s\nreal L: %s\ngyrator: %s\n', num2str(fq), num2str(GdB(1, :), '%.2f '), num2str(GdB(2, :), '%.2f '));
ff = logspace(2.2, 4, 400); w0 = 2*pi*ff;
ZL = 100 + 1j*w0*0.1; ZLg = 100 + 1j*w0*100*100e3*10e-9;
Ht = @(Z) 1./(1 + 10e3*(1j*w0*100e-9 + 1./Z));
[f, ax] = newFig(1, 1.8); set(ax, 'XScale', 'log');
semi_bode(ax, ff, Ht(ZL), C('dark'), '--'); semi_bode(ax, ff, Ht(ZLg), C('blue'));
dots(ax, fq, G(1, :), C('dark')); dots(ax, fq, G(2, :), C('blue'));
xlim(ax, [150 1e4]); ylim(ax, [-45 3]); ylabel(ax, 'gain (dB)'); xlabel(ax, 'frequency (Hz)   (dots: Simscape)');
legend(ax, {'real 0.1 H inductor (100 \Omega winding) || 100 nF', 'gyrator: L = R_L R C = 100 \Omega \times 100 k\Omega \times 10 nF = 0.1 H'}, 'Location', 'southwest', 'Box', 'off');
mark(ax, 1592, GdB(2, 5), sprintf('peak %.2f dB at 1.59 kHz (Q set by the 100 \\Omega R_L)', GdB(2, 5)), 0.04, -0.06, C('blue'));
ttl(f, 'Q6.6  A gyrator turns a capacitor into an inductor: 0.1 H from one op-amp, 10 nF and two resistors');
footer(f, m); exportFig(f, cfg, 'q6_6');
end

% =========================================================================
%  Q6.7  9.5 A load step, overcurrent trip at 10 A after a 1 kHz 2-pole filter: Bessel / Butterworth / Chebyshev
% =========================================================================
function q7(cfg)
m = newModel('q6_7_filter_overshoot_trip'); T = 3e-3;
add(m, 'Vi', lib('CV')); w(m, 'Vi:R2', 'GND:L1'); drive(m, 'vi', 'Vi:R1', [0 0; 0.5e-3 0; 0.5e-3 + 1e-7 0.95; T 0.95], 'V');
nm = {'a', 'b', 'c'}; f0 = [1274 1000 1050]; Q = [0.5773 0.7071 0.9565];
for k = 1:3, o = sk_lp(m, nm{k}, 'Vi:L1', f0(k), Q(k), 10e3); vMeas(m, ['o' nm{k}], o, 'GND:L1'); end
setSim(m, T, 'MaxStep', '1e-6');
r = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v = {sig(r, 'oa'), sig(r, 'ob'), sig(r, 'oc')}; pk = zeros(1, 3); tc = pk;
for k = 1:3, pk(k) = max(v{k}.y); i = find(v{k}.y > 0.95*0.95, 1); tc(k) = v{k}.t(i) - 0.5e-3; end
fprintf('peak (A): Bessel %.3f, Butterworth %.3f, Chebyshev %.3f; overshoot %.1f %% %.1f %% %.1f %%; t to 95%%: %.0f %.0f %.0f us\n', 10*pk, 100*(pk/0.95 - 1), 1e6*tc);
[f, ax] = newFig(1, 1.7);
cols = {C('green'), C('blue'), C('red')};
for k = 1:3, plot(ax, (v{k}.t - 0.5e-3)*1e3, 10*v{k}.y, 'Color', cols{k}); end
yline(ax, 10, '--', 'Color', C('dark')); text(ax, 1.6, 10.2, 'overcurrent trip threshold 10 A', 'FontSize', 8, 'Color', C('dark'));
yline(ax, 9.5, ':', 'Color', C('gray'));
xlim(ax, [-0.2 2.3]); ylim(ax, [0 11.5]); ylabel(ax, 'filtered current reading (A)'); xlabel(ax, 'time after a 0 \rightarrow 9.5 A load step (ms); 2-pole filters with f_{3dB} = 1 kHz');
legend(ax, {sprintf('Bessel: peak %.2f A', 10*pk(1)), sprintf('Butterworth: peak %.2f A', 10*pk(2)), sprintf('Chebyshev 1 dB: peak %.2f A  \\rightarrow false trip', 10*pk(3))}, 'Location', 'southeast', 'Box', 'off');
ttl(f, 'Q6.7  Filter overshoot in a protection path: a legal 9.5 A step reads as 10.9 A after a Chebyshev filter');
footer(f, m); exportFig(f, cfg, 'q6_7');
end

% =========================================================================
%  Q6.8  1 kHz Sallen-Key lowpass with a real op-amp: stopband rises again at high frequency
% =========================================================================
function q8(cfg)
m = newModel('q6_8_sk_feedthrough'); sweep_src(m);
oi = sk_lp(m, 'a', 'Vs:L1', 1e3, 0.7071, 10e3);
orl = sk_lp(m, 'b', 'Vs:L1', 1e3, 0.7071, 10e3, 'A', 1e5, 'f', 10, 'sr', 1e6, 'vmin', -12, 'vmax', 12, 'rout', 50);
vMeas(m, 'oa', oi, 'GND:L1'); vMeas(m, 'ob', orl, 'GND:L1');
setSim(m, 1);
fq = [300 1e3 3e3 1e4 3e4 1e5 3e5 1e6 3e6];
G = ac_sweep(m, fq, {'oa', 'ob'}, 30);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
GdB = 20*log10(G);
fprintf('f: %s\nideal: %s\nreal (1 MHz, 50 ohm): %s\n', num2str(fq), num2str(GdB(1, :), '%.1f '), num2str(GdB(2, :), '%.1f '));
[~, imn] = min(GdB(2, :));
[f, ax] = newFig(1, 1.8); set(ax, 'XScale', 'log');
semilogx(ax, fq, GdB(1, :), '--o', 'Color', C('gray'), 'MarkerFaceColor', C('gray'), 'MarkerEdgeColor', 'w');
semilogx(ax, fq, GdB(2, :), '-o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
xlim(ax, [200 5e6]); ylim(ax, [-130 5]); ylabel(ax, 'gain (dB)'); xlabel(ax, 'frequency (Hz)   (Simscape points; unity-gain Sallen-Key Butterworth, f_c = 1 kHz, R = 10 k\Omega)');
legend(ax, {'ideal op-amp: -40 dB/decade forever', 'op-amp with 1 MHz GBW and 50 \Omega open-loop output resistance'}, 'Location', 'southwest', 'Box', 'off');
mark(ax, fq(imn), GdB(2, imn), sprintf('best %.0f dB at %.0f kHz, then it rises', GdB(2, imn), fq(imn)/1e3), 0.04, -0.08, C('red'));
mark(ax, 3e6, GdB(2, end), sprintf('3 MHz: %.0f dB', GdB(2, end)), -0.04, 0.12, C('red'));
ttl(f, 'Q6.8  Sallen-Key lowpass stopband: signal leaks through C1 into the op-amp''s output impedance');
footer(f, m); exportFig(f, cfg, 'q6_8');
end

% =========================================================================
%  Q6.9  Measuring f0 and Q of a 2nd-order lowpass from its step response (Q = 2, f0 = 1 kHz)
% =========================================================================
function q9(cfg)
m = newModel('q6_9_q_from_step'); T = 6e-3;
add(m, 'Vi', lib('CV')); w(m, 'Vi:R2', 'GND:L1'); drive(m, 'vi', 'Vi:R1', [0 0; 0.5e-3 0; 0.5e-3 + 1e-7 1; T 1], 'V');
o = sk_lp(m, 'a', 'Vi:L1', 1e3, 2, 10e3); vMeas(m, 'o', o, 'GND:L1');
setSim(m, T, 'MaxStep', '1e-6');
r = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v = sig(r, 'o'); y = v.y; t = v.t - 0.5e-3;
[pks, locs] = findpeaks(y, t, 'MinPeakProminence', 0.01);
os = pks(1) - 1; Td = locs(2) - locs(1); fd = 1/Td;
zeta = -log(os)/sqrt(pi^2 + log(os)^2); Qm = 1/(2*zeta); f0m = fd/sqrt(1 - zeta^2);
fprintf('overshoot %.1f %%, ring period %.3f ms (fd %.1f Hz) -> zeta %.3f, Q %.2f, f0 %.1f Hz\n', 100*os, 1e3*Td, fd, zeta, Qm, f0m);
[f, ax] = newFig(1, 1.7);
plot(ax, t*1e3, y, 'Color', C('blue')); yline(ax, 1, ':', 'Color', C('gray'));
xlim(ax, [-0.3 5]); ylim(ax, [-0.1 1.6]); ylabel(ax, 'output (V)'); xlabel(ax, 'time after a 1 V input step (ms)');
mark(ax, 1e3*locs(1), pks(1), sprintf('overshoot %.1f %% \\rightarrow \\zeta = %.3f, Q = %.2f', 100*os, zeta, Qm), 0.05, 0.06, C('blue'));
mark(ax, 1e3*locs(2), pks(2), sprintf('ring period %.3f ms \\rightarrow f_d = %.0f Hz, f_0 = f_d/\\surd(1 - \\zeta^2) = %.0f Hz', 1e3*Td, fd, f0m), 0.04, 0.1, C('blue'));
ttl(f, 'Q6.9  Reading f_0 and Q off a scope: overshoot gives the damping, ring period gives the frequency');
footer(f, m); exportFig(f, cfg, 'q6_9');
end

% =========================================================================
%  Q6.10  Negative-impedance converter across a lossy 10 kHz tank: -12 k raises Q, -9 k makes it oscillate
% =========================================================================
function q10(cfg)
m = newModel('q6_10_nic_tank'); T = 4e-3;
L0 = 10e-3; C0 = 1/((2*pi*10e3)^2*L0);
add(m, 'Ct', lib('C'), 'c', sprintf('%.9g', C0), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '1'); add(m, 'Lt', lib('L'), 'l', num2str(L0), 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
add(m, 'Rp', lib('R'), 'R', '10e3');
w(m, 'Ct:R1', 'GND:L1'); w(m, 'Ct:L1', 'Lt:L1'); w(m, 'Lt:R1', 'GND:L1'); w(m, 'Ct:L1', 'Rp:L1'); w(m, 'Rp:R1', 'GND:L1');
p = oa(m, 'U', 'A', 1e5, 'f', 100, 'sr', 10e6, 'vmin', -10, 'vmax', 10, 'rout', 1);
add(m, 'Rn', lib('R'), 'R', '12e3'); add(m, 'Ra', lib('R'), 'R', '10e3'); add(m, 'Rb', lib('R'), 'R', '10e3');
w(m, 'Ct:L1', p); w(m, p, 'Rn:L1'); w(m, 'Rn:R1', 'U:R1'); w(m, 'U:R1', 'Ra:L1'); w(m, 'Ra:R1', 'U:L2'); w(m, 'U:L2', 'Rb:L1'); w(m, 'Rb:R1', 'GND:L1');
vMeas(m, 'v', 'Ct:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-7');
rn = [1e9 12e3 9e3]; res = cell(1, 3); Qx = zeros(1, 3);
for k = 1:3
    set_param([m '/Rn'], 'R', sprintf('%g', rn(k)));
    o = sim(m); res{k} = sig(o, 'v');
    [pk, lc] = findpeaks(res{k}.y, res{k}.t, 'MinPeakDistance', 8e-5);
    sel = lc > 0.05e-3 & lc < 1.5e-3; pk = pk(sel); lc = lc(sel);
    if numel(pk) > 3, dec = log(pk(1)/pk(4))/3; Qx(k) = pi/dec; end
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('Q from ring-down: tank %.1f, with -12k %.1f, with -9k %.1f (negative = growing); final amplitude -9k %.2f V\n', Qx, max(abs(res{3}.y(res{3}.t > 3e-3))));
[f, ax] = newFig(3, [0.8 0.8 0.8]);
cols = {C('dark'), C('blue'), C('red')};
lab = {sprintf('tank alone (10 mH, 25 nF, 10 k\\Omega loss): Q = %.0f', Qx(1)), sprintf('with -12 k\\Omega from the NIC: Q = %.0f', Qx(2)), sprintf('with -9 k\Omega: net negative resistance, the oscillation grows (%.1f V after 3 ms) until the rails stop it', max(abs(res{3}.y(res{3}.t > 3e-3))))};
yl = [1.2 1.2 3.2];
for k = 1:3
    plot(ax(k), res{k}.t*1e3, res{k}.y, 'Color', cols{k}, 'LineWidth', 0.8); xlim(ax(k), [0 4]); ylim(ax(k), [-yl(k) yl(k)]);
    ylabel(ax(k), 'V_{tank} (V)'); legend(ax(k), lab(k), 'Location', 'northeast', 'Box', 'off');
end
xlabel(ax(3), 'time (ms): the tank capacitor starts charged to 1 V');
ttl(f, 'Q6.10  NIC across a tank: cancelling loss raises Q, over-cancelling makes an oscillator');
footer(f, m); exportFig(f, cfg, 'q6_10');
end

% =========================================================================
%  Helpers copied verbatim from make_waveforms.m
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
