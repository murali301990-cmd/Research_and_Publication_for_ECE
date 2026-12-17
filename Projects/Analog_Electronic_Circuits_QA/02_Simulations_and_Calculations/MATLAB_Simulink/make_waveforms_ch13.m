function make_waveforms_ch13(qs)
%MAKE_WAVEFORMS_CH13 Build the Simscape models for Chapter 13 (Digital Meets Analog),
% simulate them and export annotated waveform plots (part 6 of each question).
%
%   make_waveforms_ch13          % all questions (1..55)
%   make_waveforms_ch13([2 9])   % only Q13.2 and Q13.9
%
% Models are saved to simulations/models/q13_K_*.slx, plots to diagrams/waveforms/q13_K.png.

if nargin < 1, qs = 1:55; end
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
    fprintf('\n===== Question 13.%d =====\n', q);
    try
        fns{q}(cfg);
    catch e
        fprintf(2, 'Q13.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

% =========================================================================
%  Q13.1  12-bit ADC, 3.3 V reference: LSB, staircase and quantization error
% =========================================================================
function q1(cfg)
m = newModel('q13_1_quantization'); T = 2e-3; Ts = 10e-6; duty = 0.6;
LSB = 3.3/4096; f0 = 1170;
t = linspace(0, T, 40001)';
% branch a: slow ramp over 10 LSB; branch b: full-scale sine
add(m, 'Va', lib('CV')); add(m, 'Ra', lib('R'), 'R', '50'); w(m, 'Va:R2', 'GND:L1'); w(m, 'Va:L1', 'Ra:L1');
drive(m, 'va', 'Va:R1', [0 1.0; T 1.0 + 10*LSB], 'V');
add(m, 'Vb', lib('CV')); add(m, 'Rb', lib('R'), 'R', '50'); w(m, 'Vb:R2', 'GND:L1'); w(m, 'Vb:L1', 'Rb:L1');
drive(m, 'vb', 'Vb:R1', [t 1.65 + 1.649*sin(2*pi*f0*t)], 'V');
vMeas(m, 'ina', 'Ra:R1', 'GND:L1'); vMeas(m, 'inb', 'Rb:R1', 'GND:L1');
g = clk(Ts, duty, T);
sh(m, 'a', 'Ra:R1', g, 50, 100e-12); sh(m, 'b', 'Rb:R1', g, 50, 100e-12);
setSim(m, T, 'MaxStep', '1e-7');
o = sim(m); ina = sig(o, 'ina'); inb = sig(o, 'inb'); ha = sig(o, 'ha'); hb = sig(o, 'hb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
q = @(v) min(max(round(v/LSB), 0), 4095);
[~, va, tsa] = held(ha, Ts, duty, 0, T); [~, vb, tsb] = held(hb, Ts, duty, 0, T);
ca = q(va); cb = q(vb);
eq = cb*LSB - vb; eb = cb*LSB - interp1(inb.t, inb.y, tsb);
erms = sqrt(mean(eb.^2)); sqnr = 20*log10(1.649/sqrt(2)/erms);
fprintf('quantization error max %.3f LSB rms %.3f LSB; ', max(abs(eq))/LSB, sqrt(mean(eq.^2))/LSB);
fprintf('LSB %.1f uV; ramp codes %d..%d; total error vs input max %.3f LSB, rms %.1f uV (%.3f LSB, ideal %.1f uV), SQNR %.1f dB (ideal %.1f)\n', ...
    1e6*LSB, min(ca), max(ca), max(abs(eb))/LSB, 1e6*erms, erms/LSB, 1e6*LSB/sqrt(12), sqnr, 6.02*12 + 1.76);
[f, ax] = newFig(2, [1.3 1.2]);
plot(ax(1), ina.t*1e3, (ina.y - 1)*1e3, 'Color', C('blue'));
stairs(ax(1), tsa*1e3, (ca*LSB - 1)*1e3, 'Color', C('red'));
xlim(ax(1), [0.02 2]); ylim(ax(1), [-2 11]); ylabel(ax(1), 'V_{in} - 1.000 V (mV)'); xlabel(ax(1), 'time (ms), slow ramp of 10 LSB');
legend(ax(1), {'analog input', 'ADC code \times LSB'}, 'Location', 'northwest', 'Box', 'off');
ttl(f, 'Q13.1  12-bit ADC with a 3.3 V reference: 1 LSB = 806 µV, error within \pm0.5 LSB');
k = find(diff(ca) > 0, 1) + 1;
mark(ax(1), tsa(k)*1e3, (ca(k)*LSB - 1)*1e3, sprintf('each step = 1 LSB = %.1f µV', 1e6*LSB), 0.05, 0.25, C('red'));
stem(ax(2), tsb*1e3, eq/LSB, 'filled', 'MarkerSize', 2.5, 'Color', C('blue'), 'LineWidth', 0.6);
yline(ax(2), 0.5, '--', 'Color', C('gray')); yline(ax(2), -0.5, '--', 'Color', C('gray'));
xlim(ax(2), [0 2]); ylim(ax(2), [-0.9 0.9]); ylabel(ax(2), 'quantization error (LSB)'); xlabel(ax(2), 'time (ms), full-scale 1.17 kHz sine sampled at 100 kS/s');
text(ax(2), 1.18, 0.74, sprintf('rms %.0f µV = %.3f LSB (ideal 1/\\surd12 = 0.289)', 1e6*sqrt(mean(eq.^2)), sqrt(mean(eq.^2))/LSB), 'Color', C('blue'), 'FontSize', 8, 'BackgroundColor', 'w');
footer(f, m); exportFig(f, cfg, 'q13_1');
end

% =========================================================================
%  Q13.2  8-bit binary-weighted DAC with a 1 % high MSB resistor: DNL, INL, monotonicity
% =========================================================================
function q2(cfg)
m = newModel('q13_2_dac_dnl'); Tc = 20e-6; N = 256; T = N*Tc;
add(m, 'Vref', lib('V'), 'v0', '-2.56'); w(m, 'Vref:R1', 'GND:L1');
add(m, 'U1', OA()); add(m, 'Rf', lib('R'), 'R', '500');
w(m, 'U1:L1', 'GND:L1'); w(m, 'U1:L2', 'Rf:L1'); w(m, 'Rf:R1', 'U1:R1');
codes = 0:N - 1;
for b = 0:7
    r = 1000*2^(7 - b); if b == 7, r = 1010; end
    add(m, sprintf('R%d', b), lib('R'), 'R', num2str(r));
    add(m, sprintf('S%d', b), lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-12');
    w(m, 'Vref:L1', sprintf('R%d:L1', b)); w(m, sprintf('R%d:R1', b), sprintf('S%d:L1', b)); w(m, sprintf('S%d:R2', b), 'U1:L2');
    drive(m, sprintf('b%d', b), sprintf('S%d:R1', b), bits(codes, Tc, b), '1');
end
vMeas(m, 'vo', 'U1:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-6');
o = sim(m); vo = sig(o, 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v = interp1(vo.t, vo.y, (codes + 0.8)*Tc)';
if v(end) < 0, v = -v; end
lsb = (v(end) - v(1))/255; dnl = diff(v)/lsb - 1; inl = (v - (v(1) + lsb*codes'))/lsb;
[dmin, kd] = min(dnl);
fprintf('V(127) %.4f V, V(128) %.4f V, step %.2f mV; avg LSB %.3f mV; DNL min %.3f LSB at %d->%d; INL max %.3f / min %.3f LSB\n', ...
    v(128), v(129), 1e3*(v(129) - v(128)), 1e3*lsb, dmin, kd - 1, kd, max(inl), min(inl));
[f, ax] = newFig(2, [1.3 1.1]);
c = 116:140;
plot(ax(1), c, 10e-3*c, ':', 'Color', C('gray')); stairs(ax(1), c - 0.5, v(c + 1), 'Color', C('blue'));
plot(ax(1), c, v(c + 1), 'o', 'MarkerSize', 3.5, 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'HandleVisibility', 'off');
xlim(ax(1), [116 140]); ylim(ax(1), [1.14 1.42]); ylabel(ax(1), 'V_{out} (V)'); xlabel(ax(1), 'input code (zoom on mid-scale)');
legend(ax(1), {'ideal (10 mV per code)', 'DAC output'}, 'Location', 'northwest', 'Box', 'off');
ttl(f, 'Q13.2  8-bit binary-weighted DAC, MSB resistor 1 % high: non-monotonic at mid-scale');
mark(ax(1), 128, v(129), sprintf('127 \\rightarrow 128: output falls %.1f mV (DNL = %.2f LSB)', -1e3*(v(129) - v(128)), dmin), 0.04, -0.2, C('red'));
plot(ax(2), codes(1:end - 1) + 0.5, dnl, 'Color', C('red')); plot(ax(2), codes, inl, 'Color', C('blue'));
yline(ax(2), -1, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(2), 3, -1.15, 'DNL = -1 LSB: monotonicity limit', 'Color', C('gray'), 'FontSize', 8);
xlim(ax(2), [0 255]); ylim(ax(2), [-1.5 0.9]); ylabel(ax(2), 'LSB'); xlabel(ax(2), 'input code');
legend(ax(2), {'DNL', 'INL (endpoint line)'}, 'Location', 'northeast', 'Box', 'off', 'Orientation', 'horizontal');
[~, ki] = max(abs(inl));
mark(ax(2), codes(ki), inl(ki), sprintf('INL %.2f LSB', inl(ki)), -0.12, 0.25, C('blue'));
footer(f, m); exportFig(f, cfg, 'q13_2');
end

% =========================================================================
%  Q13.3  Li-ion monitor: VDD (LDO) as ADC reference vs a 2.5 V reference
% =========================================================================
function q3(cfg)
m = newModel('q13_3_vdd_reference'); T = 1;
t = linspace(0, T, 1001)'; vb = 4.2 - 1.2*t; vdd = min(3.3, vb - 0.2);
add(m, 'Vb', lib('CV')); w(m, 'Vb:R2', 'GND:L1'); drive(m, 'vb', 'Vb:R1', [t vb], 'V');
add(m, 'Vdd', lib('CV')); w(m, 'Vdd:R2', 'GND:L1'); drive(m, 'vd', 'Vdd:R1', [t vdd], 'V');
add(m, 'Rld', lib('R'), 'R', '330'); w(m, 'Vdd:L1', 'Rld:L1'); w(m, 'Rld:R1', 'GND:L1');
add(m, 'R1', lib('R'), 'R', '100e3'); add(m, 'R2', lib('R'), 'R', '100e3');
add(m, 'C1', lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '2.1');
w(m, 'Vb:L1', 'R1:L1'); w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'GND:L1'); w(m, 'R1:R1', 'C1:L1'); w(m, 'C1:R1', 'GND:L1');
vMeas(m, 'vbat', 'Vb:L1', 'GND:L1'); vMeas(m, 'vdd', 'Vdd:L1', 'GND:L1'); vMeas(m, 'vdiv', 'R1:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-3');
o = sim(m); s1 = sig(o, 'vbat'); s2 = sig(o, 'vdd'); s3 = sig(o, 'vdiv');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tk = (0.01:0.01:T)'; Vb = interp1(s1.t, s1.y, tk); Vd = interp1(s2.t, s2.y, tk); Vx = interp1(s3.t, s3.y, tk);
c1 = min(floor(Vx./Vd*4096), 4095); r1 = 2*c1*3.3/4096;
c2 = min(floor(Vx/2.5*4096), 4095); r2 = 2*c2*2.5/4096;
at = @(r, x) interp1(Vb, r, x);
fprintf('VDD ref: reads %.3f V at 4.0, %.3f at 3.5, %.3f at 3.2, %.3f at 3.02; 2.5 V ref: %.3f at 3.02 V; min of VDD-ref reading %.3f V\n', ...
    at(r1, 4.0), at(r1, 3.5), at(r1, 3.2), at(r1, 3.02), at(r2, 3.02), min(r1));
[f, ax] = newFig(1, 1.7);
plot(ax, Vb, Vb, ':', 'Color', C('gray')); plot(ax, Vb, r1, 'Color', C('red')); plot(ax, Vb, r2, 'Color', C('green'));
plot(ax, Vb, Vd, '--', 'Color', C('orange'), 'LineWidth', 1.1);
xlim(ax, [3.0 4.2]); ylim(ax, [2.6 4.4]);
xlabel(ax, 'true battery voltage (V)   (\leftarrow discharging)'); ylabel(ax, 'V');
ttl(f, 'Q13.3  Battery monitor (100 k/100 k divider, 12-bit ADC): VDD as reference vs a 2.5 V reference');
legend(ax, {'true V_{bat}', 'reading, ADC ref = VDD (3.3 V LDO)', 'reading, ADC ref = 2.5 V', 'VDD (LDO, 200 mV dropout)'}, 'Location', 'southeast', 'Box', 'off');
mark(ax, 3.02, at(r1, 3.02), sprintf('at 3.0 V the firmware still reads %.2f V', at(r1, 3.02)), 0.06, 0.2, C('red'));
mark(ax, 3.5, 3.3, {'LDO in dropout below 3.5 V:', 'the reference falls with V_{bat}'}, -0.03, -0.33, C('orange'));
footer(f, m); exportFig(f, cfg, 'q13_3');
end

% =========================================================================
%  Q13.4  Sensor ground shared with digital return current: ADC offset and noise
% =========================================================================
function q4(cfg)
m = newModel('q13_4_shared_ground'); T = 100e-6; Ts = 1e-6; duty = 0.5; LSB = 3.3/4096;
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Rg' s], lib('R'), 'R', '0.02'); add(m, ['Lg' s], lib('L'), 'l', '5e-9', 'l_unit', 'H');
    add(m, ['Vsn' s], lib('V'), 'v0', '1.0'); add(m, ['Rf' s], lib('R'), 'R', '100');
    add(m, ['Cf' s], lib('C'), 'c', '1e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '1.0');
    add(m, ['Cn' s], lib('C'), 'c', '10e-12', 'c_unit', 'F');
    w(m, ['Rg' s ':R1'], ['Lg' s ':L1']); w(m, ['Lg' s ':R1'], 'GND:L1');
    w(m, ['Vsn' s ':R1'], ['Rg' s ':L1']); w(m, ['Rg' s ':L1'], ['Cn' s ':L1']); w(m, ['Cn' s ':R1'], 'GND:L1');
    w(m, ['Vsn' s ':L1'], ['Rf' s ':L1']); w(m, ['Rf' s ':R1'], ['Cf' s ':L1']); w(m, ['Cf' s ':R1'], 'GND:L1');
    vMeas(m, ['vg' s], ['Rg' s ':L1'], 'GND:L1');
    sh(m, s, ['Rf' s ':R1'], clk(Ts, duty, T), 100, 10e-12);
end
% digital return current (only in branch a): 150 mA bursts at 7.3 MHz, 3 ns edges, on from 0 to 50 us
add(m, 'Id', lib('CI')); w(m, 'Id:L1', 'Rga:L1'); w(m, 'Id:R2', 'GND:L1');
fp = 1/7.3e6; tr = 3e-9; n = floor(50e-6/fp); t0 = (0:n - 1)'*fp;
tt = [t0, t0 + tr, t0 + fp/2, t0 + fp/2 + tr]'; uu = repmat([0; 0.15; 0.15; 0], 1, n);
drive(m, 'id', 'Id:R1', [tt(:) uu(:); T 0], 'A');
setSim(m, T, 'MaxStep', '1e-9');
o = sim(m); vga = sig(o, 'vga'); ha = sig(o, 'ha'); hb = sig(o, 'hb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[~, va, ts] = held(ha, Ts, duty, 0, T); [~, vbb] = held(hb, Ts, duty, 0, T);
ea = (round(va/LSB) - round(1.0/LSB)); eb = (round(vbb/LSB) - round(1.0/LSB));
on = ts > 2e-6 & ts < 50e-6; off = ts > 55e-6;
fprintf('ground trace: peak %.1f mV, mean during burst %.2f mV; shared: mean err %.2f LSB, p-p %d LSB (burst), %d LSB quiet; separate: p-p %d LSB\n', ...
    1e3*max(abs(vga.y)), 1e3*mean(interp1(vga.t, vga.y, linspace(5e-6, 45e-6, 20001))), mean(ea(on)), max(ea(on)) - min(ea(on)), max(ea(off)) - min(ea(off)), max(eb) - min(eb));
[f, ax] = newFig(2, [1.1 1.2]);
plot(ax(1), (vga.t - 20e-6)*1e9, 1e3*vga.y, 'Color', C('red'));
xlim(ax(1), [0 600]); ylim(ax(1), [-480 480]); ylabel(ax(1), 'V_{ground trace} (mV)'); xlabel(ax(1), 'time (ns), zoom during the digital burst');
ttl(f, 'Q13.4  1.000 V sensor, 12-bit ADC: sensor ground shared with 150 mA digital return current');
text(ax(1), 15, 400, 'L\cdotdi/dt spikes on every edge (5 nH \times 150 mA / 3 ns)', 'Color', C('red'), 'FontSize', 8, 'BackgroundColor', 'w');
stairs(ax(2), ts*1e6, ea, 'Color', C('red')); stairs(ax(2), ts*1e6, eb, 'Color', C('green'));
xline(ax(2), 50, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(2), 51, 8.6, 'digital burst ends', 'Color', C('gray'), 'FontSize', 8);
xlim(ax(2), [0 100]); ylim(ax(2), [-5 10]); ylabel(ax(2), 'ADC error (LSB)'); xlabel(ax(2), 'time (µs), 1 MS/s');
legend(ax(2), {'sensor ground shares the digital return', 'sensor ground returned on its own trace'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(2), 25, mean(ea(on)), sprintf('mean %.1f LSB offset, %d LSB p-p', mean(ea(on)), max(ea(on)) - min(ea(on))), 0.34, 0.3, C('red'));
footer(f, m); exportFig(f, cfg, 'q13_4');
end

% =========================================================================
%  Q13.5  Bipolar ADC: 2s-complement codes read as unsigned
% =========================================================================
function q5(cfg)
m = newModel('q13_5_bipolar_codes'); T = 40e-3; Ts = 0.5e-3; duty = 0.5; LSB = 5/4096;
t = linspace(0, T, 8001)';
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [t 2*sin(2*pi*50*t)], 'V');
add(m, 'R1', lib('R'), 'R', '1e3'); add(m, 'C1', lib('C'), 'c', '10e-9', 'c_unit', 'F');
w(m, 'Vs:L1', 'R1:L1'); w(m, 'R1:R1', 'C1:L1'); w(m, 'C1:R1', 'GND:L1');
vMeas(m, 'vin', 'R1:R1', 'GND:L1');
sh(m, 'a', 'R1:R1', clk(Ts, duty, T), 100, 20e-12);
setSim(m, T, 'MaxStep', '5e-6');
o = sim(m); vin = sig(o, 'vin'); h = sig(o, 'ha');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[~, v, ts] = held(h, Ts, duty, 0, T);
c = min(max(round(v/LSB), -2048), 2047);       % signed result
raw = mod(c, 4096);                            % 12-bit 2s-complement register
wrong = raw*LSB;                               % read as unsigned
ok = (raw - 4096*(raw >= 2048))*LSB;           % sign-extended
k = find(c < 0, 1);
fprintf('first negative sample %.4f V -> code %d -> raw 0x%03X (%d) -> unsigned %.3f V; most negative code %d raw 0x%03X -> %.3f V; sign-extended min %.3f V\n', ...
    v(k), c(k), raw(k), raw(k), wrong(k), min(c), mod(min(c), 4096), mod(min(c), 4096)*LSB, min(ok));
[f, ax] = newFig(2, [1.2 1.2]);
plot(ax(1), vin.t*1e3, vin.y, 'Color', C('blue')); stairs(ax(1), ts*1e3, ok, 'Color', C('green'));
xlim(ax(1), [0 40]); ylim(ax(1), [-2.6 3.2]); ylabel(ax(1), 'V'); xlabel(ax(1), 'time (ms)');
legend(ax(1), {'analog input \pm2 V, 50 Hz', 'codes sign-extended: correct'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
ttl(f, 'Q13.5  Bipolar 12-bit ADC (\pm2.5 V, 2s complement) read into an unsigned variable');
stairs(ax(2), ts*1e3, wrong, 'Color', C('red'));
xlim(ax(2), [0 40]); ylim(ax(2), [-0.3 5.6]); ylabel(ax(2), 'firmware value (V)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), ts(k)*1e3, wrong(k), sprintf('just below 0 V: code 0x%03X read as +%.2f V', raw(k), wrong(k)), 0.04, -0.1, C('red'));
k2 = find(c > 0 & ts > 0.02, 1);
mark(ax(2), ts(k2)*1e3, wrong(k2), 'positive half: correct', 0.03, 0.25, C('green'));
footer(f, m); exportFig(f, cfg, 'q13_5');
end

% =========================================================================
%  Q13.6  4-bit voltage-mode R-2R ladder: staircase, and output resistance = R
% =========================================================================
function q6(cfg)
m = newModel('q13_6_r2r_ladder'); Tc = 50e-6; codes = 0:15; T = 16*Tc; Vr = 3.2;
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Rt' s], lib('R'), 'R', '20e3'); w(m, ['Rt' s ':R1'], 'GND:L1');
    for b = 0:3
        add(m, sprintf('B%d%s', b, s), lib('CV')); w(m, sprintf('B%d%s:R2', b, s), 'GND:L1');
        add(m, sprintf('R2_%d%s', b, s), lib('R'), 'R', '20e3');
        w(m, sprintf('B%d%s:L1', b, s), sprintf('R2_%d%s:L1', b, s));
        if k == 1, drive(m, sprintf('d%d', b), sprintf('B%d%s:R1', b, s), [bits(codes, Tc, b, 20e-9)*diag([1 Vr])], 'V');
        else, w(m, sprintf('S2PS_d%d:R1', b), sprintf('B%d%s:R1', b, s)); end
        if b > 0
            add(m, sprintf('R1_%d%s', b - 1, s), lib('R'), 'R', '10e3');
            w(m, sprintf('R2_%d%s:R1', b - 1, s), sprintf('R1_%d%s:L1', b - 1, s)); w(m, sprintf('R1_%d%s:R1', b - 1, s), sprintf('R2_%d%s:R1', b, s));
        end
    end
    w(m, ['Rt' s ':L1'], sprintf('R2_0%s:R1', s));
    vMeas(m, ['v' s], sprintf('R2_3%s:R1', s), 'GND:L1');
end
add(m, 'RL', lib('R'), 'R', '10e3'); w(m, 'R2_3b:R1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tk = (codes + 0.8)*Tc; ua = interp1(va.t, va.y, tk); ub = interp1(vb.t, vb.y, tk);
fprintf('unloaded: code1 %.4f, code8 %.4f, code15 %.4f V; loaded 10k: code8 %.4f, code15 %.4f; ratio %.4f -> Rout %.0f ohm\n', ...
    ua(2), ua(9), ua(16), ub(9), ub(16), ub(16)/ua(16), 10e3*(ua(16)/ub(16) - 1));
[f, ax] = newFig(1, 1.6);
plot(ax, va.t*1e6, va.y, 'Color', C('blue')); plot(ax, vb.t*1e6, vb.y, 'Color', C('red'));
plot(ax, tk*1e6, codes*Vr/16, 'o', 'MarkerSize', 3, 'Color', C('gray'));
xlim(ax, [0 800]); ylim(ax, [-0.2 3.4]); ylabel(ax, 'V_{out} (V)'); xlabel(ax, 'time (µs); the input code counts 0, 1, 2 ... 15, one code per 50 µs');
ttl(f, 'Q13.6  4-bit R-2R ladder (R = 10 k\Omega, V_{ref} = 3.2 V): 200 mV per code, R_{out} = R for every code');
legend(ax, {'unloaded: V_{ref}\times code/16', 'loaded with 10 k\Omega (= R): exactly half', 'ideal'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, tk(16)*1e6, ua(16), sprintf('code 15: %.3f V', ua(16)), -0.05, -0.08, C('blue'));
mark(ax, tk(16)*1e6, ub(16), sprintf('loaded: %.3f V \\rightarrow R_{out} = %.0f \\Omega', ub(16), 10e3*(ua(16)/ub(16) - 1)), -0.05, -0.12, C('red'));
footer(f, m); exportFig(f, cfg, 'q13_6');
end

% =========================================================================
%  Q13.7  10-bit PWM DAC (31.25 kHz) trimming a regulator: ripple vs settling
% =========================================================================
function q7(cfg)
m = newModel('q13_7_pwm_dac'); T = 40e-3; fp = 31.25e3; Tp = 1/fp;
n = round(T/Tp); k = (0:n - 1)'; d = 0.25 + 0.5*(k*Tp >= 5e-3);
e = 10e-9; tt = [k*Tp, k*Tp + d*Tp - e, k*Tp + d*Tp, (k + 1)*Tp - e]'; uu = repmat([3.3; 3.3; 0; 0], 1, n);
add(m, 'Vp', lib('CV')); w(m, 'Vp:R2', 'GND:L1'); drive(m, 'pwm', 'Vp:R1', [tt(:) uu(:)], 'V');
add(m, 'Ro', lib('R'), 'R', '25'); w(m, 'Vp:L1', 'Ro:L1');
% (a) 10 k + 100 nF; (b) 10 k + 1 uF; (c) two poles 10 k + 22 nF, 10 k + 22 nF
add(m, 'Ra', lib('R'), 'R', '10e3'); add(m, 'Ca', lib('C'), 'c', '100e-9', 'c_unit', 'F');
add(m, 'Rb', lib('R'), 'R', '10e3'); add(m, 'Cb', lib('C'), 'c', '1e-6', 'c_unit', 'F');
add(m, 'Rc1', lib('R'), 'R', '10e3'); add(m, 'Cc1', lib('C'), 'c', '33e-9', 'c_unit', 'F');
add(m, 'Rc2', lib('R'), 'R', '10e3'); add(m, 'Cc2', lib('C'), 'c', '33e-9', 'c_unit', 'F');
w(m, 'Ro:R1', 'Ra:L1'); w(m, 'Ra:R1', 'Ca:L1'); w(m, 'Ca:R1', 'GND:L1');
w(m, 'Ro:R1', 'Rb:L1'); w(m, 'Rb:R1', 'Cb:L1'); w(m, 'Cb:R1', 'GND:L1');
w(m, 'Ro:R1', 'Rc1:L1'); w(m, 'Rc1:R1', 'Cc1:L1'); w(m, 'Cc1:R1', 'GND:L1'); w(m, 'Rc1:R1', 'Rc2:L1'); w(m, 'Rc2:R1', 'Cc2:L1'); w(m, 'Cc2:R1', 'GND:L1');
set_param([m '/Ca'], 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0.825');
set_param([m '/Cb'], 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0.825');
set_param([m '/Cc1'], 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0.825'); set_param([m '/Cc2'], 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0.825');
vMeas(m, 'a', 'Ca:L1', 'GND:L1'); vMeas(m, 'b', 'Cb:L1', 'GND:L1'); vMeas(m, 'c', 'Cc2:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m); a = sig(o, 'a'); b = sig(o, 'b'); c = sig(o, 'c');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
LSB = 3.3/1024; tgt = 0.75*3.3; S = {a, b, c}; rp = zeros(1, 3); ts = rp; vend = rp;
for j = 1:3
    s = S{j}; w0 = s.t > T - Tp; rp(j) = max(s.y(w0)) - min(s.y(w0)); vend(j) = mean(s.y(w0));
    bad = find(abs(s.y - tgt) > LSB + rp(j)/2 & s.t > 5e-3, 1, 'last'); ts(j) = s.t(bad) - 5e-3;
end
fprintf('LSB %.2f mV; ripple p-p: a %.2f mV, b %.2f mV, c %.3f mV; settle (to 1 LSB + ripple/2): a %.2f ms, b %.2f ms, c %.2f ms; final %.4f %.4f %.4f\n', ...
    1e3*LSB, 1e3*rp, 1e3*ts, vend);
[f, ax] = newFig(2, [1.3 1.0]);
plot(ax(1), a.t*1e3, a.y, 'Color', C('red')); plot(ax(1), b.t*1e3, b.y, 'Color', C('blue')); plot(ax(1), c.t*1e3, c.y, 'Color', C('green'));
xlim(ax(1), [0 40]); ylim(ax(1), [0.6 2.8]); ylabel(ax(1), 'filtered DAC output (V)'); xlabel(ax(1), 'time (ms); duty steps 25 % \rightarrow 75 % at 5 ms');
legend(ax(1), {sprintf('1 pole, 10 k + 100 nF: %.1f mV p-p, settles in %.1f ms', 1e3*rp(1), 1e3*ts(1)), ...
    sprintf('1 pole, 10 k + 1 µF: %.1f mV p-p, still %.0f mV low after 35 ms', 1e3*rp(2), 1e3*(tgt - vend(2))), ...
    sprintf('2 poles, 2 \\times (10 k + 33 nF): %.2f mV p-p, settles in %.1f ms', 1e3*rp(3), 1e3*ts(3))}, 'Location', 'southeast', 'Box', 'off');
ttl(f, 'Q13.7  10-bit PWM DAC at 31.25 kHz, 3.3 V: one-pole vs two-pole filter (1 LSB = 3.2 mV)');
z = a.t > 30e-3 & a.t < 30.2e-3; zc = c.t > 30e-3 & c.t < 30.2e-3;
plot(ax(2), (a.t(z) - 30e-3)*1e6, 1e3*(a.y(z) - tgt), 'Color', C('red')); plot(ax(2), (c.t(zc) - 30e-3)*1e6, 1e3*(c.y(zc) - tgt), 'Color', C('green'));
yline(ax(2), LSB*1e3/2, ':', 'Color', C('gray')); yline(ax(2), -LSB*1e3/2, ':', 'Color', C('gray'));
xlim(ax(2), [0 200]); ylim(ax(2), [-14 14]); ylabel(ax(2), 'V - 2.475 V (mV)'); xlabel(ax(2), 'time (µs), zoom on the ripple at 75 % duty');
text(ax(2), 150, 11, '\pm0.5 LSB', 'Color', C('gray'), 'FontSize', 8);
footer(f, m); exportFig(f, cfg, 'q13_7');
end

% =========================================================================
%  Q13.8  8-bit R-2R DAC, data bits skewed by 8 ns: major-carry glitch
% =========================================================================
function q8(cfg)
m = newModel('q13_8_dac_glitch'); T = 400e-9; Vr = 2.56; t0 = 100e-9; tr = 2e-9;
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Rt' s], lib('R'), 'R', '2e3'); w(m, ['Rt' s ':R1'], 'GND:L1');
    for b = 0:7
        add(m, sprintf('B%d%s', b, s), lib('CV')); w(m, sprintf('B%d%s:R2', b, s), 'GND:L1');
        add(m, sprintf('R2_%d%s', b, s), lib('R'), 'R', '2e3');
        w(m, sprintf('B%d%s:L1', b, s), sprintf('R2_%d%s:L1', b, s));
        dl = 0; if k == 1 && b == 7, dl = 8e-9; end
        if b == 7, u = [0 0; t0 + dl 0; t0 + dl + tr Vr; T Vr]; else, u = [0 Vr; t0 Vr; t0 + tr 0; T 0]; end
        drive(m, sprintf('d%d%s', b, s), sprintf('B%d%s:R1', b, s), u, 'V');
        if b > 0
            add(m, sprintf('R1_%d%s', b - 1, s), lib('R'), 'R', '1e3');
            w(m, sprintf('R2_%d%s:R1', b - 1, s), sprintf('R1_%d%s:L1', b - 1, s)); w(m, sprintf('R1_%d%s:R1', b - 1, s), sprintf('R2_%d%s:R1', b, s));
        end
    end
    w(m, ['Rt' s ':L1'], sprintf('R2_0%s:R1', s));
    add(m, ['Co' s], lib('C'), 'c', '5e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', num2str(Vr*127/256));
    w(m, sprintf('R2_7%s:R1', s), ['Co' s ':L1']); w(m, ['Co' s ':R1'], 'GND:L1');
    vMeas(m, ['v' s], sprintf('R2_7%s:R1', s), 'GND:L1');
end
setSim(m, T, 'MaxStep', '2e-11');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v1 = Vr*127/256; v2 = Vr*128/256; tt = linspace(t0 - 5e-9, T, 40001)';
ya = interp1(va.t, va.y, tt); yb = interp1(vb.t, vb.y, tt);
ga = trapz(tt, (ya - v2).*(tt > t0)) ; gb = trapz(tt, (yb - v2).*(tt > t0));
fprintf('code127 %.4f V code128 %.4f V; skewed: min %.3f V, glitch area %.2f V*ns; aligned: min %.4f max %.4f, area %.3f V*ns\n', ...
    v1, v2, min(ya), 1e9*ga, min(yb), max(yb), 1e9*gb);
[f, ax] = newFig(1, 1.6);
plot(ax, (va.t - t0)*1e9, va.y, 'Color', C('red')); plot(ax, (vb.t - t0)*1e9, vb.y, 'Color', C('green'));
yline(ax, v1, ':', 'Color', C('gray')); yline(ax, v2, ':', 'Color', C('gray'));
xlim(ax, [-20 80]); ylim(ax, [-0.15 1.55]); ylabel(ax, 'DAC output (V)'); xlabel(ax, 'time (ns) after the data change 127 \rightarrow 128');
ttl(f, 'Q13.8  8-bit R-2R DAC (1 k/2 k, 5 pF): code 127 \rightarrow 128 with the MSB 8 ns late vs all bits aligned');
legend(ax, {'MSB trace 8 ns longer (skew)', 'all data bits aligned (latched DAC)'}, 'Location', 'southeast', 'Box', 'off');
[mn, ka] = min(ya);
mark(ax, (tt(ka) - t0)*1e9, mn, sprintf('output dives to %.2f V: glitch %.1f V\\cdotns', mn, 1e9*ga), 0.06, 0.12, C('red'));
mark(ax, 40, v2, sprintf('target: %.3f V (1 LSB = 10 mV above 1.270 V)', v2), -0.04, 0.2, C('green'));
footer(f, m); exportFig(f, cfg, 'q13_8');
end

% =========================================================================
%  Q13.9  DAC output buffer (1 MHz op-amp, 50 ohm Rout) into 10 nF: ringing and the isolation-resistor fix
% =========================================================================
function q9(cfg)
m = newModel('q13_9_dac_buffer_capload'); T = 40e-6;
nm = {'a', 'b'};
add(m, 'Vd', lib('CV')); w(m, 'Vd:R2', 'GND:L1'); drive(m, 'vd', 'Vd:R1', [0 1; 5e-6 1; 5.01e-6 1.5; T 1.5], 'V');
for k = 1:2
    s = nm{k};
    add(m, ['U' s], 'ee_lib/Integrated Circuits/Band-Limited Op-Amp', 'A', '1e5', 'f', '10', 'Rout', '50', 'Vmin', '0', 'Vmax', '5', ...
        'Vdotmax', '5e6', 'V0', '1');
    add(m, ['CL' s], lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '1');
    w(m, 'Vd:L1', ['U' s ':L1']);
    if k == 1
        w(m, ['U' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':R1'], ['CL' s ':L1']);
        vMeas(m, ['v' s], ['CL' s ':L1'], 'GND:L1');
    else
        add(m, 'Riso', lib('R'), 'R', '47'); w(m, ['U' s ':R1'], ['U' s ':L2']);
        w(m, ['U' s ':R1'], 'Riso:L1'); w(m, 'Riso:R1', ['CL' s ':L1']);
        vMeas(m, ['v' s], ['CL' s ':L1'], 'GND:L1');
    end
    w(m, ['CL' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '2e-9');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ts = @(s) s.t(find(abs(s.y - 1.5) > 0.5*1.5/4096*4 & s.t > 5e-6, 1, 'last')) - 5e-6;
fprintf('direct: peak %.3f V (overshoot %.0f %%), settle to 0.05%% %.2f us; Riso: peak %.3f V (%.1f %%), settle %.2f us\n', ...
    max(va.y), 100*(max(va.y) - 1.5)/0.5, 1e6*ts(va), max(vb.y), 100*(max(vb.y) - 1.5)/0.5, 1e6*ts(vb));
[f, ax] = newFig(1, 1.6);
plot(ax, (va.t - 5e-6)*1e6, va.y, 'Color', C('red')); plot(ax, (vb.t - 5e-6)*1e6, vb.y, 'Color', C('green'));
xlim(ax, [-1 12]); ylim(ax, [0.9 2.0]); ylabel(ax, 'voltage on the 10 nF load (V)'); xlabel(ax, 'time (µs) after the DAC steps 1.0 \rightarrow 1.5 V');
ttl(f, 'Q13.9  DAC buffer (follower, GBW 1 MHz, R_{out} 50 \Omega) driving 10 nF: direct vs 47 \Omega isolation resistor');
legend(ax, {'10 nF directly on the op-amp output', '47 \Omega isolation resistor outside the loop'}, 'Location', 'southeast', 'Box', 'off');
[pk, kk] = max(va.y);
mark(ax, (va.t(kk) - 5e-6)*1e6, pk, sprintf('%.0f %% overshoot, rings for %.1f µs', 100*(pk - 1.5)/0.5, 1e6*ts(va)), 0.05, 0.05, C('red'));
k2 = find(vb.t > 5e-6 + ts(vb), 1);
mark(ax, (vb.t(k2) - 5e-6)*1e6, vb.y(k2), sprintf('settles in %.1f µs, %.1f %% overshoot', 1e6*ts(vb), 100*max(0, max(vb.y) - 1.5)/0.5), 0.05, -0.25, C('green'));
footer(f, m); exportFig(f, cfg, 'q13_9');
end

% =========================================================================
%  Q13.10  4-bit multiplying DAC (current-mode R-2R) as a digital attenuator; feedthrough at code 0
% =========================================================================
function q10(cfg)
m = newModel('q13_10_mdac');
seg = 2e-3; codes = [15 8 2 0]; T = 4*seg + 0.2e-3;
t = linspace(0, T, 200001)';
vin = sin(2*pi*1e3*t).*(t < 4*seg) + 0*t;
vin = vin + (t >= 3*seg).*0.0;                   % code-0 segment also carries a 100 kHz tone (feedthrough test)
vin(t >= 3*seg) = sin(2*pi*100e3*t(t >= 3*seg));
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1'); drive(m, 'vin', 'Vin:R1', [t vin], 'V');
add(m, 'U1', 'ee_lib/Integrated Circuits/Finite-Gain Op-Amp', 'A', '1e5', 'Rin', '1e9', 'Rout', '1', 'Vmin', '-5', 'Vmax', '5');
add(m, 'Rf', lib('R'), 'R', '10e3'); add(m, 'Cs', lib('C'), 'c', '3e-12', 'c_unit', 'F');
w(m, 'U1:L1', 'GND:L1'); w(m, 'U1:L2', 'Rf:L1'); w(m, 'Rf:R1', 'U1:R1');
w(m, 'Vin:L1', 'Cs:L1'); w(m, 'Cs:R1', 'U1:L2');              % stray capacitance reference -> summing node
add(m, 'Rt', lib('R'), 'R', '20e3'); w(m, 'Rt:R1', 'GND:L1');
codeseq = [codes(:); 0];
for b = 0:3
    add(m, sprintf('R2_%d', b), lib('R'), 'R', '20e3');
    add(m, sprintf('Son%d', b), lib('SW'), 'R_closed', '1', 'G_open', '1e-12');
    add(m, sprintf('Sof%d', b), lib('SW'), 'R_closed', '1', 'G_open', '1e-12');
    w(m, sprintf('R2_%d:R1', b), sprintf('Son%d:L1', b)); w(m, sprintf('Son%d:R2', b), 'U1:L2');
    w(m, sprintf('R2_%d:R1', b), sprintf('Sof%d:L1', b)); w(m, sprintf('Sof%d:R2', b), 'GND:L1');
    tu = bits(codeseq, seg, b);
    drive(m, sprintf('on%d', b), sprintf('Son%d:R1', b), tu, '1');
    drive(m, sprintf('of%d', b), sprintf('Sof%d:R1', b), [tu(:, 1) 1 - tu(:, 2)], '1');
    if b > 0
        add(m, sprintf('R1_%d', b - 1), lib('R'), 'R', '10e3');
        w(m, sprintf('R2_%d:L1', b - 1), sprintf('R1_%d:L1', b - 1)); w(m, sprintf('R1_%d:R1', b - 1), sprintf('R2_%d:L1', b));
    end
end
w(m, 'Rt:L1', 'R2_0:L1'); w(m, 'Vin:L1', 'R2_3:L1');
vMeas(m, 'vo', 'U1:R1', 'GND:L1'); vMeas(m, 'vi', 'Vin:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-7');
o = sim(m); vo = sig(o, 'vo'); vi = sig(o, 'vi');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
amp = zeros(1, 4);
for j = 1:4
    z = vo.t > (j - 1)*seg + 0.5e-3 & vo.t < j*seg - 0.1e-3; amp(j) = (max(vo.y(z)) - min(vo.y(z)))/2;
end
fprintf('gain code15 %.4f (ideal %.4f), code8 %.4f (%.4f), code2 %.4f (%.4f); code0 feedthrough at 100 kHz %.4f V pk (%.1f dB), calc %.4f\n', ...
    amp(1), 15/16, amp(2), 8/16, amp(3), 2/16, amp(4), 20*log10(amp(4)), 2*pi*100e3*3e-12*10e3);
[f, ax] = newFig(1, 1.6);
plot(ax, vi.t*1e3, vi.y, ':', 'Color', C('gray'), 'LineWidth', 1); plot(ax, vo.t*1e3, vo.y, 'Color', C('blue'));
xlim(ax, [0 8]); ylim(ax, [-1.3 1.6]); ylabel(ax, 'V'); xlabel(ax, 'time (ms); the code changes every 2 ms: 15, 8, 2, 0');
ttl(f, 'Q13.10  4-bit multiplying DAC (R-2R, R_f = 10 k\Omega) as a digital attenuator for a 1 V sine');
legend(ax, {'reference input (the signal)', 'V_{out} = -V_{in} \times code/16'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
txt = {sprintf('code 15: gain %.3f', amp(1)), sprintf('code 8: %.3f', amp(2)), sprintf('code 2: %.3f', amp(3)), sprintf('code 0 @ 100 kHz: %.3f', amp(4))};
for j = 1:4, text(ax, (j - 1)*2 + 0.08, -1.18, txt{j}, 'Color', C('blue'), 'FontSize', 8); end
footer(f, m); exportFig(f, cfg, 'q13_10');
end

% =========================================================================
%  Q13.11  Unipolar 0-5 V DAC -> +/-5 V with one op-amp (offset + gain 2); 0.1 % resistor mismatch
% =========================================================================
function q11(cfg)
m = newModel('q13_11_bipolar_offset'); T = 4.096e-3;
add(m, 'Vref', lib('V'), 'v0', '5'); w(m, 'Vref:R1', 'GND:L1');
add(m, 'Vd', lib('CV')); w(m, 'Vd:R2', 'GND:L1');
k = (0:4095)'; tt = [k*1e-6, (k + 1)*1e-6 - 1e-9]'; uu = [k k]'*5/4096;
drive(m, 'vd', 'Vd:R1', [tt(:) uu(:)], 'V');
nm = {'a', 'b'}; r2 = {'10e3', '10.01e3'};
for j = 1:2
    s = nm{j};
    add(m, ['U' s], OA()); add(m, ['R1' s], lib('R'), 'R', '10e3'); add(m, ['R2' s], lib('R'), 'R', r2{j});
    w(m, 'Vd:L1', ['U' s ':L1']);                              % DAC -> +
    w(m, 'Vref:L1', ['R1' s ':L1']); w(m, ['R1' s ':R1'], ['U' s ':L2']);
    w(m, ['U' s ':L2'], ['R2' s ':L1']); w(m, ['R2' s ':R1'], ['U' s ':R1']);
    vMeas(m, ['v' s], ['U' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '2e-7');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
c = [0 1024 2048 3072 4095]; tk = (c + 0.8)*1e-6;
ya = interp1(va.t, va.y, tk); yb = interp1(vb.t, vb.y, tk);
fprintf('matched: %s V; R2 +0.1%%: %s V; LSB out %.3f mV; mid-scale error %.2f mV = %.2f LSB\n', mat2str(ya, 5), mat2str(yb, 5), ...
    1e3*10/4096, 1e3*(yb(3) - ya(3)), (yb(3) - ya(3))/(10/4096));
[f, ax] = newFig(2, [1.4 0.9]);
plot(ax(1), va.t*1e3*1000, va.y, 'Color', C('blue'));
xlim(ax(1), [0 4096]); ylim(ax(1), [-5.8 5.8]); ylabel(ax(1), 'V_{out} (V)'); xlabel(ax(1), 'DAC code (0-4095, 0-5 V)');
ttl(f, 'Q13.11  0-5 V 12-bit DAC \rightarrow \pm5 V:  V_{out} = 2 V_{DAC} - V_{ref} (R1 = R2 = 10 k\Omega)');
mark(ax(1), 2048, ya(3), sprintf('code 2048 \\rightarrow %.4f V (bipolar zero)', ya(3)), 0.04, -0.25, C('blue'));
mark(ax(1), 4095, ya(5), sprintf('code 4095 \\rightarrow %.4f V', ya(5)), -0.05, -0.12, C('blue'));
mark(ax(1), 0, ya(1), sprintf('code 0 \\rightarrow %.4f V', ya(1)), 0.04, 0.12, C('blue'));
plot(ax(2), va.t*1e6, 1e3*(vb.y - va.y), 'Color', C('red'));
xlim(ax(2), [0 4096]); ylim(ax(2), [-6 6]); ylabel(ax(2), '\DeltaV_{out} (mV)'); xlabel(ax(2), 'DAC code');
legend(ax(2), {'R2 0.1 % high minus matched'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(2), 2048, 1e3*(yb(3) - ya(3)), sprintf('mid-scale (0 V) shifts %.1f mV = %.1f LSB', 1e3*(yb(3) - ya(3)), (yb(3) - ya(3))/(10/4096)), 0.04, 0.25, C('red'));
footer(f, m); exportFig(f, cfg, 'q13_11');
end

% =========================================================================
%  Q13.12  DAC-programmed coil current (0.4 H, 10 ohm): supply-limited slew and loop compensation
% =========================================================================
function q12(cfg)
m = newModel('q13_12_coil_driver'); T = 12e-3;
add(m, 'Vd', lib('CV')); w(m, 'Vd:R2', 'GND:L1'); drive(m, 'vd', 'Vd:R1', [0 0; 1e-3 0; 1.001e-3 0.1; T 0.1], 'V');
nm = {'a', 'b'};
for j = 1:2
    s = nm{j};
    add(m, ['U' s], 'ee_lib/Integrated Circuits/Band-Limited Op-Amp', 'A', '1e5', 'f', '10', 'Rout', '0.5', 'Vmin', '-15', 'Vmax', '15', ...
        'Vdotmax', '10e6', 'V0', '0');
    add(m, ['Lc' s], lib('L'), 'l', '0.4', 'l_unit', 'H'); add(m, ['Rc' s], lib('R'), 'R', '10'); add(m, ['Rs' s], lib('R'), 'R', '1');
    add(m, ['Cp' s], lib('C'), 'c', '2e-9', 'c_unit', 'F');           % coil self-capacitance
    w(m, ['U' s ':R1'], ['Lc' s ':L1']); w(m, ['Lc' s ':R1'], ['Rc' s ':L1']); w(m, ['Rc' s ':R1'], ['Rs' s ':L1']);
    w(m, ['Lc' s ':L1'], ['Cp' s ':L1']); w(m, ['Cp' s ':R1'], ['Rc' s ':R1']);
    w(m, 'Vd:L1', ['U' s ':L1']);
    if j == 1
        w(m, ['Rs' s ':L1'], ['U' s ':L2']);                             % direct feedback from the sense resistor
    else
        add(m, 'Ri', lib('R'), 'R', '1.5e3'); add(m, 'Rz', lib('R'), 'R', '360e3'); add(m, 'Cz', lib('C'), 'c', '100e-9', 'c_unit', 'F');
        add(m, 'Cl', lib('C'), 'c', '1e-9', 'c_unit', 'F'); add(m, 'Rl', lib('R'), 'R', '1e3');
        w(m, ['Rs' s ':L1'], 'Ri:L1'); w(m, 'Ri:R1', ['U' s ':L2']);
        w(m, ['U' s ':L2'], 'Cz:L1'); w(m, 'Cz:R1', 'Rz:L1'); w(m, 'Rz:R1', ['U' s ':R1']);    % PI: Rz + Cz around the op-amp
        w(m, ['U' s ':R1'], 'Rl:L1'); w(m, 'Rl:R1', 'Cl:L1'); w(m, 'Cl:R1', 'GND:L1');         % output snubber
    end
    iMeas(m, ['i' s], ['Rs' s ':R1'], 'GND:L1');
    vMeas(m, ['vo' s], ['U' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '1e-7');
o = sim(m); ia = sig(o, 'ia'); ib = sig(o, 'ib'); voa = sig(o, 'voa'); vob = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t90 = @(s) s.t(find(s.y > 0.09 & s.t > 1e-3, 1)) - 1e-3;
late = @(s) s.t > 8e-3;
fprintf('direct: i final %.4f A, p-p late %.2f mA, vo p-p late %.2f V, t90 %.2f ms; PI: final %.4f A, p-p late %.3f mA, peak %.4f A, t90 %.2f ms; vo max %.2f V\n', ...
    mean(ia.y(late(ia))), 1e3*(max(ia.y(late(ia))) - min(ia.y(late(ia)))), max(voa.y(late(voa))) - min(voa.y(late(voa))), 1e3*t90(ia), ...
    mean(ib.y(late(ib))), 1e3*(max(ib.y(late(ib))) - min(ib.y(late(ib)))), max(ib.y), 1e3*t90(ib), max(vob.y));
[f, ax] = newFig(2, [1.2 1.1]);
plot(ax(1), (ia.t - 1e-3)*1e3, 1e3*ia.y, 'Color', C('red')); plot(ax(1), (ib.t - 1e-3)*1e3, 1e3*ib.y, 'Color', C('green'));
xlim(ax(1), [-0.5 11]); ylim(ax(1), [-10 135]); ylabel(ax(1), 'coil current (mA)'); xlabel(ax(1), 'time (ms) after the DAC steps 0 \rightarrow 100 mA');
legend(ax(1), {'op-amp drives the coil, feedback straight from R_s', 'PI loop (R_z + C_z) + output snubber'}, 'Location', 'northwest', 'Box', 'off');
ttl(f, 'Q13.12  DAC-set coil current, 0.4 H + 10 \Omega coil, \pm15 V op-amp, 1 \Omega sense: slew and stability');
mark(ax(1), 1e3*t90(ib), 90, sprintf('reaches 90 %% in %.2f ms: L\\cdotdi/dt limited by the 15 V rail', 1e3*t90(ib)), 0.04, -0.35, C('green'));
plot(ax(2), (voa.t - 1e-3)*1e3, voa.y, 'Color', C('red')); plot(ax(2), (vob.t - 1e-3)*1e3, vob.y, 'Color', C('green'));
xlim(ax(2), [-0.5 11]); ylim(ax(2), [-17 17]); ylabel(ax(2), 'op-amp output (V)'); xlabel(ax(2), 'time (ms)');
text(ax(2), 6, 12, sprintf('direct feedback: output oscillates %.0f V p-p', max(voa.y(late(voa))) - min(voa.y(late(voa)))), 'Color', C('red'), 'FontSize', 8, 'BackgroundColor', 'w');
footer(f, m); exportFig(f, cfg, 'q13_12');
end

% =========================================================================
%  Q13.13  Eight-channel DAC sharing one reference trace: channel A steps, channel B glitches
% =========================================================================
function q13(cfg)
m = newModel('q13_13_shared_reference'); T = 4e-6; LSB = 2.5/4096;
nm = {'a', 'b'};
for j = 1:2
    s = nm{j};
    add(m, ['Vr' s], lib('V'), 'v0', '2.5'); w(m, ['Vr' s ':R1'], 'GND:L1');
    add(m, ['Ro' s], lib('R'), 'R', '1'); add(m, ['Lt' s], lib('L'), 'l', '15e-9', 'l_unit', 'H');
    w(m, ['Vr' s ':L1'], ['Ro' s ':L1']); w(m, ['Ro' s ':R1'], ['Lt' s ':L1']);
    add(m, ['Rb' s], lib('R'), 'R', '10e3'); add(m, ['Rc' s], lib('R'), 'R', '10e3');      % channel B, mid-scale (ref/2)
    w(m, ['Lt' s ':R1'], ['Rb' s ':L1']); w(m, ['Rb' s ':R1'], ['Rc' s ':L1']); w(m, ['Rc' s ':R1'], 'GND:L1');
    add(m, ['Ia' s], lib('CI')); w(m, ['Ia' s ':L1'], 'GND:L1'); w(m, ['Ia' s ':R2'], ['Lt' s ':R1']);   % channel A reference current
    add(m, ['Cs' s], lib('C'), 'c', '20e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '2.5');
    w(m, ['Lt' s ':R1'], ['Cs' s ':L1']); w(m, ['Cs' s ':R1'], 'GND:L1');
    vMeas(m, ['vb' s], ['Rb' s ':R1'], 'GND:L1'); vMeas(m, ['vr' s], ['Lt' s ':R1'], 'GND:L1');
end
add(m, 'Cd1', lib('C'), 'c', '100e-9', 'c_unit', 'F', 'r', '0.02', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '2.5');
add(m, 'Cd2', lib('C'), 'c', '10e-6', 'c_unit', 'F', 'r', '0.01', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '2.5');
w(m, 'Ltb:R1', 'Cd1:L1'); w(m, 'Cd1:R1', 'GND:L1'); w(m, 'Ltb:R1', 'Cd2:L1'); w(m, 'Cd2:R1', 'GND:L1');
drive(m, 'ia', 'Iaa:R1', [0 0; 1e-6 0; 1.02e-6 2e-3; T 2e-3], 'A');
w(m, 'S2PS_ia:R1', 'Iab:R1');
setSim(m, T, 'MaxStep', '2e-10');
o = sim(m); vba = sig(o, 'vba'); vbb = sig(o, 'vbb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ea = (vba.y - 1.25)/LSB; eb = (vbb.y - 1.25)/LSB;
fprintf('no decap: ch B min %.2f mV (%.1f LSB), final %.2f mV (%.1f LSB); decap: min %.3f mV (%.2f LSB), final %.3f mV\n', ...
    1e3*min(vba.y - 1.25), min(ea), 1e3*(vba.y(end) - 1.25), ea(end), 1e3*min(vbb.y - 1.25), min(eb), 1e3*(vbb.y(end) - 1.25));
[f, ax] = newFig(1, 1.6);
plot(ax, (vba.t - 1e-6)*1e9, ea, 'Color', C('red')); plot(ax, (vbb.t - 1e-6)*1e9, eb, 'Color', C('green'));
xlim(ax, [-200 2500]); ylim(ax, [-5 2]); ylabel(ax, 'channel B error (LSB of 12 bits)'); xlabel(ax, 'time (ns) after channel A draws 2 mA more reference current');
ttl(f, 'Q13.13  Shared 2.5 V reference (1 \Omega + 15 nH): channel A switches, channel B moves');
legend(ax, {'no decoupling at the REF pin', '100 nF + 10 µF at the REF pin'}, 'Location', 'southeast', 'Box', 'off');
[mn, k] = min(ea);
mark(ax, (vba.t(k) - 1e-6)*1e9, mn, sprintf('dip %.1f LSB (L\\cdotdi/dt)', mn), 0.05, 0.1, C('red'));
mark(ax, 2000, ea(end), sprintf('then %.1f LSB for good (I \\times 1 \\Omega / 2)', ea(end)), -0.05, 0.25, C('red'));
footer(f, m); exportFig(f, cfg, 'q13_13');
end

% =========================================================================
%  Q13.14  1 nA source (1 V into 1 GOhm) through 1 nF of cable, with 10 GOhm leakage: guarded vs unguarded
% =========================================================================
function q14(cfg)
m = newModel('q13_14_nanoamp_guard'); T = 0.6;
add(m, 'Vd', lib('CV')); w(m, 'Vd:R2', 'GND:L1'); drive(m, 'vd', 'Vd:R1', [0 0; 0.05 0; 0.0501 1; T 1], 'V');
nm = {'a', 'b'};
for j = 1:2
    s = nm{j};
    add(m, ['Rh' s], lib('R'), 'R', '1e9'); add(m, ['Rd' s], lib('R'), 'R', '100e6');     % source resistor, DUT
    add(m, ['Cc' s], lib('C'), 'c', '1e-9', 'c_unit', 'F'); add(m, ['Rk' s], lib('R'), 'R', '10e9');
    w(m, 'Vd:L1', ['Rh' s ':L1']); w(m, ['Rh' s ':R1'], ['Rd' s ':L1']);
    iMeas(m, ['i' s], ['Rd' s ':R1'], 'GND:L1');
    w(m, ['Rh' s ':R1'], ['Cc' s ':L1']); w(m, ['Rh' s ':R1'], ['Rk' s ':L1']);
    if j == 1
        w(m, ['Cc' s ':R1'], 'GND:L1'); w(m, ['Rk' s ':R1'], 'GND:L1');           % cable shield at ground
    else
        add(m, 'Ug', OA()); w(m, ['Rh' s ':R1'], 'Ug:L1'); w(m, 'Ug:L2', 'Ug:R1');      % guard follower drives the shield
        w(m, ['Cc' s ':R1'], 'Ug:R1'); w(m, ['Rk' s ':R1'], 'Ug:R1');
    end
end
setSim(m, T, 'MaxStep', '2e-4');
o = sim(m); ia = sig(o, 'ia'); ib = sig(o, 'ib');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ideal = 1/(1e9 + 100e6);
t99 = @(s) s.t(find(abs(s.y - s.y(end)) > 0.01*s.y(end) & s.t > 0.05, 1, 'last')) - 0.05;
fprintf('ideal %.4f nA; unguarded final %.4f nA (%.1f%% low), settle 1%% %.1f ms; guarded final %.4f nA, settle %.2f ms\n', ...
    1e9*ideal, 1e9*ia.y(end), 100*(1 - ia.y(end)/ideal), 1e3*t99(ia), 1e9*ib.y(end), 1e3*t99(ib));
[f, ax] = newFig(1, 1.6);
plot(ax, (ia.t - 0.05)*1e3, 1e9*ia.y, 'Color', C('red')); plot(ax, (ib.t - 0.05)*1e3, 1e9*ib.y, 'Color', C('green'));
yline(ax, 1e9*ideal, ':', 'Color', C('gray'));
xlim(ax, [-20 550]); ylim(ax, [-0.05 1.05]); ylabel(ax, 'current into the 100 M\Omega DUT (nA)'); xlabel(ax, 'time (ms) after the DAC steps 0 \rightarrow 1 V');
ttl(f, 'Q13.14  1 V / 1 G\Omega \approx 0.9 nA source, 1 nF cable, 10 G\Omega insulation: grounded shield vs driven guard');
legend(ax, {'shield at ground', 'shield driven by a guard follower', 'ideal 0.909 nA'}, 'Location', 'southeast', 'Box', 'off');
mark(ax, 1e3*t99(ia), 0.99*1e9*ia.y(end), sprintf('settles (1 %%) in %.0f ms, ends %.1f %% low', 1e3*t99(ia), 100*(1 - ia.y(end)/ideal)), 0.05, -0.3, C('red'));
mark(ax, 1e3*max(t99(ib), 0.2), 1e9*ib.y(end), sprintf('guarded: %.3f nA at once', 1e9*ib.y(end)), 0.05, -0.12, C('green'));
footer(f, m); exportFig(f, cfg, 'q13_14');
end

% =========================================================================
%  Q13.15  DAC trims a regulator through its FB node: Vout vs DAC, and the power-up surprise
% =========================================================================
function q15(cfg)
m = newModel('q13_15_dac_trim_fb'); T = 0.03;
add(m, 'Vref', lib('V'), 'v0', '0.8'); w(m, 'Vref:R1', 'GND:L1');
add(m, 'U1', 'ee_lib/Integrated Circuits/Band-Limited Op-Amp', 'A', '1e4', 'f', '100', 'Rout', '0.05', 'Vmin', '0', 'Vmax', '5', 'Vdotmax', '1e6', 'V0', '0');
add(m, 'R1', lib('R'), 'R', '100e3'); add(m, 'R2', lib('R'), 'R', '47e3'); add(m, 'R3', lib('R'), 'R', '200e3');
add(m, 'RL', lib('R'), 'R', '10'); add(m, 'Co', lib('C'), 'c', '22e-6', 'c_unit', 'F');
w(m, 'Vref:L1', 'U1:L1'); w(m, 'U1:R1', 'R1:L1'); w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'GND:L1'); w(m, 'R1:R1', 'U1:L2');
w(m, 'U1:R1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1'); w(m, 'U1:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1');
add(m, 'Vd', lib('CV')); w(m, 'Vd:R2', 'GND:L1'); w(m, 'Vd:L1', 'R3:L1'); w(m, 'R3:R1', 'R1:R1');
% DAC output: 0 V while the MCU boots (0-10 ms), then code for 1.80 V, then a slow sweep 2.5 -> 0 V
vd18 = 0.8 - (1.8 - 0.8*(1 + 100/47))*200/100;
drive(m, 'vd', 'Vd:R1', [0 0; 10e-3 0; 10.01e-3 vd18; 15e-3 vd18; 15.01e-3 2.5; T 0], 'V');
vMeas(m, 'vo', 'U1:R1', 'GND:L1'); vMeas(m, 'vdac', 'Vd:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-6');
o = sim(m); vo = sig(o, 'vo'); vd = sig(o, 'vdac');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
at = @(s, t) interp1(s.t, s.y, t);
fprintf('Vout boot (DAC 0 V) %.3f V; DAC %.3f V -> %.3f V; DAC 2.5 V -> %.3f V; DAC 1.25 V (t) -> %.3f; DAC 0 at end %.3f\n', ...
    at(vo, 9e-3), vd18, at(vo, 14e-3), at(vo, 15.2e-3), interp1(vd.y(vd.t > 15.1e-3), vo.y(vd.t > 15.1e-3), 1.25), at(vo, T - 1e-4));
[f, ax] = newFig(2, [1.2 1.0]);
plot(ax(1), vo.t*1e3, vo.y, 'Color', C('blue')); plot(ax(1), vd.t*1e3, vd.y, '--', 'Color', C('orange'), 'LineWidth', 1.1);
xlim(ax(1), [0 30]); ylim(ax(1), [-0.2 3.6]); ylabel(ax(1), 'V'); xlabel(ax(1), 'time (ms): MCU boots (DAC = 0 V), sets 1.8 V at 10 ms, sweeps the DAC 2.5 \rightarrow 0 V from 15 ms');
legend(ax(1), {'regulator output', 'DAC voltage into R3'}, 'Location', 'west', 'Box', 'off');
ttl(f, 'Q13.15  Regulator (V_{FB} = 0.8 V, 100 k/47 k) trimmed by a DAC through 200 k into FB');
mark(ax(1), 8, at(vo, 8e-3), sprintf('boot: DAC = 0 V \\rightarrow %.2f V on a 1.8 V rail!', at(vo, 8e-3)), 0.03, -0.18, C('red'));
mark(ax(1), 13, at(vo, 13e-3), sprintf('%.3f V after the code is written', at(vo, 13e-3)), 0.03, -0.12, C('blue'));
z = vd.t > 15.3e-3;
plot(ax(2), vd.y(z), vo.y(z), 'Color', C('blue'));
xlim(ax(2), [0 2.5]); ylim(ax(2), [1.5 3.1]); xlabel(ax(2), 'DAC voltage (V)'); ylabel(ax(2), 'V_{out} (V)');
text(ax(2), 1.35, 2.85, 'V_{out} = 2.50 V + (0.8 V - V_{DAC}) \times R1/R3', 'Color', C('blue'), 'FontSize', 8);
footer(f, m); exportFig(f, cfg, 'q13_15');
end

% =========================================================================
%  Q13.16  Nyquist: 4 kHz and 9 kHz sampled at 10 kS/s (sample-and-hold); the 9 kHz tone aliases to 1 kHz
% =========================================================================
function q16(cfg)
m = newModel('q13_16_aliasing'); T = 3e-3; Ts = 1e-4; duty = 0.3;
t = linspace(0, T, 60001)';
fs = [4e3 9e3]; nm = {'a', 'b'};
for j = 1:2
    s = nm{j};
    add(m, ['V' s], lib('CV')); add(m, ['R' s], lib('R'), 'R', '50'); w(m, ['V' s ':R2'], 'GND:L1'); w(m, ['V' s ':L1'], ['R' s ':L1']);
    drive(m, ['v' s], ['V' s ':R1'], [t sin(2*pi*fs(j)*t + 0.3)], 'V');
    vMeas(m, ['in' s], ['R' s ':R1'], 'GND:L1');
    sh(m, s, ['R' s ':R1'], clk(Ts, duty, T), 50, 1e-9);
end
setSim(m, T, 'MaxStep', '5e-8');
o = sim(m); ina = sig(o, 'ina'); inb = sig(o, 'inb'); ha = sig(o, 'ha'); hb = sig(o, 'hb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[~, va, ts] = held(ha, Ts, duty, 0, T); [~, vb] = held(hb, Ts, duty, 0, T);
% apparent frequency from the samples (zero crossings of the sampled sequence)
n = numel(vb); F = abs(fft(vb - mean(vb))); [~, kk] = max(F(2:floor(n/2))); fa = kk/(n*Ts);
fprintf('samples %d; apparent frequency of the 9 kHz samples %.0f Hz (expected 1 kHz); 4 kHz samples apparent %.0f Hz\n', n, fa, ...
    (find(abs(fft(va - mean(va))) == max(abs(fft(va - mean(va)))), 1) - 1)/(n*Ts));
[f, ax] = newFig(2, [1.1 1.1]);
plot(ax(1), ina.t*1e3, ina.y, 'Color', [C('blue') 0.5], 'LineWidth', 1); plot(ax(1), ts*1e3, va, 'o-', 'Color', C('blue'), 'MarkerSize', 3.5, 'MarkerFaceColor', C('blue'));
xlim(ax(1), [0 3]); ylim(ax(1), [-1.3 1.6]); ylabel(ax(1), 'V'); xlabel(ax(1), 'time (ms): 4 kHz, below f_s/2 = 5 kHz');
legend(ax(1), {'4 kHz input', 'samples at 10 kS/s'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
ttl(f, 'Q13.16  Sampling at 10 kS/s: 4 kHz is captured, 9 kHz comes out as a 1 kHz alias');
plot(ax(2), inb.t*1e3, inb.y, 'Color', [C('red') 0.45], 'LineWidth', 1); plot(ax(2), ts*1e3, vb, 'o-', 'Color', C('red'), 'MarkerSize', 3.5, 'MarkerFaceColor', C('red'));
xlim(ax(2), [0 3]); ylim(ax(2), [-1.3 1.6]); ylabel(ax(2), 'V'); xlabel(ax(2), 'time (ms): 9 kHz, above f_s/2');
legend(ax(2), {'9 kHz input', 'samples: a clean 1 kHz sine'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(2), ts(6)*1e3, vb(6), sprintf('apparent frequency %.0f Hz = 10 kHz - 9 kHz', fa), 0.05, -0.3, C('red'));
footer(f, m); exportFig(f, cfg, 'q13_16');
end

% =========================================================================
%  Q13.17  Scope at a slow timebase: 10 kpts over 10 ms = 1 MS/s, probing a 1.001 MHz clock
% =========================================================================
function q17(cfg)
m = newModel('q13_17_scope_alias'); T = 2.2e-3; f0 = 1.001e6; Ts = 1e-6; duty = 0.2;
add(m, 'Vc', lib('CV')); w(m, 'Vc:R2', 'GND:L1');
tt = []; n = floor(T*f0); k = (0:n - 1)'/f0; e = 2e-9;
tt = [k, k + 0.5/f0 - e, k + 0.5/f0, k + 1/f0 - e]'; uu = repmat([3.3; 3.3; 0; 0], 1, n);
drive(m, 'clk', 'Vc:R1', [tt(:) uu(:)], 'V');
add(m, 'Rs', lib('R'), 'R', '33'); add(m, 'Cp', lib('C'), 'c', '15e-12', 'c_unit', 'F');
w(m, 'Vc:L1', 'Rs:L1'); w(m, 'Rs:R1', 'Cp:L1'); w(m, 'Cp:R1', 'GND:L1');
vMeas(m, 'v', 'Rs:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-9');
o = sim(m); v = sig(o, 'v');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ts = (0:Ts:T - Ts)' + 0.37e-6; vk = interp1(v.t, v.y, ts);      % the scope's ADC samples the probed node every 1 us
hi = vk > 1.65; ed = find(diff(hi) == 1); fa = 1/mean(diff(ts(ed)));
fprintf('real clock %.3f MHz; displayed (1 MS/s samples) period %.3f ms -> %.0f Hz, duty %.2f\n', f0/1e6, 1e3*mean(diff(ts(ed))), fa, mean(hi));
[f, ax] = newFig(2, [1.0 1.2]);
plot(ax(1), v.t*1e6, v.y, 'Color', C('blue'));
xlim(ax(1), [100 105]); ylim(ax(1), [-0.4 3.8]); ylabel(ax(1), 'V'); xlabel(ax(1), 'time (µs): the real signal, a 1.001 MHz clock');
ttl(f, 'Q13.17  Scope at 1 ms/div keeps 10 kpts \rightarrow 1 MS/s: a 1.001 MHz clock is shown as 1 kHz');
plot(ax(2), ts*1e3, vk, '.-', 'Color', C('red'), 'MarkerSize', 4, 'LineWidth', 0.8);
xlim(ax(2), [0 2.2]); ylim(ax(2), [-0.4 3.8]); ylabel(ax(2), 'displayed (V)'); xlabel(ax(2), 'time (ms): what the scope draws from its 1 MS/s samples');
mark(ax(2), ts(ed(1))*1e3, vk(ed(1) + 1), sprintf('a "%.0f Hz" square wave that does not exist', fa), 0.05, -0.25, C('red'));
footer(f, m); exportFig(f, cfg, 'q13_17');
end

% =========================================================================
%  Q13.18  Buck ripple (400.3 kHz) on a sensor signal sampled at 1 kS/s: the 300 Hz alias, and the RC fix
% =========================================================================
function q18(cfg)
m = newModel('q13_18_ripple_alias'); T = 12e-3; Ts = 1e-3/4; duty = 0.01; LSB = 3.3/4096;
t = linspace(0, T, 480001)'; fr = 400.3e3;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [t 1.0 + 0.010*sin(2*pi*fr*t)], 'V');
add(m, 'Rb', lib('R'), 'R', '100'); w(m, 'Vs:L1', 'Rb:L1');                              % unfiltered branch
add(m, 'Rf', lib('R'), 'R', '10e3'); add(m, 'Cf', lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '1');
w(m, 'Vs:L1', 'Rf:L1'); w(m, 'Rf:R1', 'Cf:L1'); w(m, 'Cf:R1', 'GND:L1');
g = clk(Ts, duty, T);
sh(m, 'a', 'Rb:R1', g, 50, 10e-12); sh(m, 'b', 'Rf:R1', g, 50, 10e-12);
setSim(m, T, 'MaxStep', '2.5e-8');
o = sim(m); ha = sig(o, 'ha'); hb = sig(o, 'hb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[~, va, ts] = held(ha, Ts, duty, 0, T); [~, vb] = held(hb, Ts, duty, 0, T);
z = ts > 1e-3; ca = round(va/LSB); cb = round(vb/LSB);
fprintf('unfiltered: p-p %.2f mV (%d codes), filtered: p-p %.3f mV (%d codes); expected alias %.0f Hz\n', 1e3*(max(va(z)) - min(va(z))), max(ca(z)) - min(ca(z)), ...
    1e3*(max(vb(z)) - min(vb(z))), max(cb(z)) - min(cb(z)), abs(fr - round(fr/4e3)*4e3));
[f, ax] = newFig(1, 1.6);
plot(ax, ts*1e3, 1e3*(va - 1), 'o-', 'Color', C('red'), 'MarkerSize', 3, 'MarkerFaceColor', C('red'), 'LineWidth', 1);
plot(ax, ts*1e3, 1e3*(vb - 1), 's-', 'Color', C('green'), 'MarkerSize', 3, 'MarkerFaceColor', C('green'), 'LineWidth', 1);
xlim(ax, [1 12]); ylim(ax, [-14 16]); ylabel(ax, 'sampled V - 1.000 V (mV)'); xlabel(ax, 'time (ms); 4 kS/s, sample aperture 2.5 µs');
ttl(f, 'Q13.18  1.000 V + 10 mV of 400.3 kHz buck ripple, sampled at 4 kS/s: alias vs RC filter');
legend(ax, {sprintf('no filter: a %.0f Hz "signal", %.0f mV p-p', abs(fr - round(fr/4e3)*4e3), 1e3*(max(va(z)) - min(va(z)))), ...
    sprintf('10 k\\Omega + 100 nF (f_c = 159 Hz): %.2f mV p-p', 1e3*(max(vb(z)) - min(vb(z))))}, 'Location', 'north', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q13_18');
end

% =========================================================================
%  Q13.19  Motor current (20 kHz PWM, 1.5 A p-p ripple): sampling at random times vs at mid-on-time
% =========================================================================
function q19(cfg)
m = newModel('q13_19_pwm_current_sampling'); T = 2e-3; fp = 20e3; Tp = 1/fp; D = 0.4;
n = round(T/Tp); k = (0:n - 1)'; e = 20e-9;
tt = [k*Tp, k*Tp + D*Tp - e, k*Tp + D*Tp, (k + 1)*Tp - e]'; uu = repmat([1; 1; 0; 0], 1, n);
add(m, 'Vb', lib('V'), 'v0', '24'); w(m, 'Vb:R1', 'GND:L1');
add(m, 'Sh', lib('SW'), 'R_closed', '0.02', 'G_open', '1e-9'); add(m, 'Dfw', lib('D'), 'Vf', '0.6', 'Ron', '0.02', 'Goff', '1e-9');
add(m, 'Lm', lib('L'), 'l', '300e-6', 'l_unit', 'H', 'i_L', '4.0', 'i_L_specify', 'on', 'i_L_priority', 'High');
add(m, 'Rm', lib('R'), 'R', '0.5'); add(m, 'Ve', lib('V'), 'v0', '6.9'); add(m, 'Rsh', lib('R'), 'R', '0.01');
w(m, 'Vb:L1', 'Sh:L1'); w(m, 'Sh:R2', 'Lm:L1'); w(m, 'GND:L1', 'Dfw:L1'); w(m, 'Dfw:R1', 'Lm:L1');
w(m, 'Lm:R1', 'Rm:L1'); w(m, 'Rm:R1', 'Ve:L1'); w(m, 'Ve:R1', 'Rsh:L1'); w(m, 'Rsh:R1', 'GND:L1');
drive(m, 'g', 'Sh:R1', [tt(:) uu(:)], '1');
vMeas(m, 'vs', 'Rsh:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-7');
o = sim(m); vs = sig(o, 'vs');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
i = vs.y/0.01; z = vs.t > 1e-3; iavg = trapz(vs.t(z), i(z))/(vs.t(find(z, 1, 'last')) - vs.t(find(z, 1)));
tk = 1e-3 + (0:19)'*Tp;
ta = tk + mod((0:19)'*0.37, 1)*Tp; tb = tk + D*Tp/2;
ia = interp1(vs.t, i, ta); ib = interp1(vs.t, i, tb);
fprintf('ripple p-p %.3f A, true average %.3f A; unsynchronized samples: %.3f..%.3f A (err up to %.3f A); centred samples: %.3f..%.3f A\n', ...
    max(i(z)) - min(i(z)), iavg, min(ia), max(ia), max(abs(ia - iavg)), min(ib), max(ib));
[f, ax] = newFig(1, 1.6);
plot(ax, vs.t*1e3, i, 'Color', [C('dark') 0.6], 'LineWidth', 1.1);
plot(ax, ta*1e3, ia, 'o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4.5);
plot(ax, tb*1e3, ib, 's', 'Color', C('green'), 'MarkerFaceColor', C('green'), 'MarkerSize', 4.5);
yline(ax, iavg, ':', 'Color', C('gray'));
xlim(ax, [1 1.5]); ylim(ax, [min(i(z)) - 0.5, max(i(z)) + 0.9]); ylabel(ax, 'motor current (A)'); xlabel(ax, 'time (ms); PWM 20 kHz, 40 % duty, 24 V, 300 µH');
ttl(f, 'Q13.19  PWM motor current: free-running ADC vs ADC triggered at mid on-time');
legend(ax, {'shunt current', sprintf('free-running samples: error up to %.2f A', max(abs(ia - iavg))), ...
    sprintf('triggered at mid on-time: %.3f A = average', mean(ib)), sprintf('true average %.3f A', iavg)}, 'Location', 'north', 'Box', 'off', 'NumColumns', 2);
footer(f, m); exportFig(f, cfg, 'q13_19');
end

% =========================================================================
%  Q13.20  Anti-alias filter: 1-pole RC vs 2-pole Sallen-Key (fc 1 kHz), vs the attenuation 12 bits need
% =========================================================================
function q20(cfg)
m = newModel('q13_20_antialias_order');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
hws = get_param(m, 'ModelWorkspace'); assignin(hws, 'u_vs', [0 0; 1 0]);
add(m, 'FWs', 'simulink/Sources/From Workspace', 'VariableName', 'u_vs', 'Interpolate', 'on');
add(m, 'S2PSs', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V'); add_line(m, 'FWs/1', 'S2PSs/1'); w(m, 'S2PSs:R1', 'Vs:R1');
vMeas(m, 'vi', 'Vs:L1', 'GND:L1');
add(m, 'R0', lib('R'), 'R', '10e3'); add(m, 'C0', lib('C'), 'c', '15.9e-9', 'c_unit', 'F');
w(m, 'Vs:L1', 'R0:L1'); w(m, 'R0:R1', 'C0:L1'); w(m, 'C0:R1', 'GND:L1'); vMeas(m, 'rc', 'R0:R1', 'GND:L1');
% unity-gain Sallen-Key Butterworth: R = 10 k, C1 = 22.5 nF (feedback), C2 = 11.25 nF (to ground)
add(m, 'R1', lib('R'), 'R', '10e3'); add(m, 'R2', lib('R'), 'R', '10e3');
add(m, 'C1', lib('C'), 'c', '22.5e-9', 'c_unit', 'F'); add(m, 'C2', lib('C'), 'c', '11.25e-9', 'c_unit', 'F'); add(m, 'U1', OA());
w(m, 'Vs:L1', 'R1:L1'); w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'C2:L1'); w(m, 'C2:R1', 'GND:L1');
w(m, 'R2:R1', 'U1:L1'); w(m, 'U1:L2', 'U1:R1'); w(m, 'R1:R1', 'C1:L1'); w(m, 'C1:R1', 'U1:R1');
vMeas(m, 'sk', 'U1:R1', 'GND:L1');
setSim(m, 1, 'MaxStep', '1e-5');
fq = [100 300 1e3 3e3 9e3 2e4 5e4 9.9e4];
G = ac_sweep(m, fq, {'rc', 'sk'}, 30);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
dB = 20*log10(G);
fprintf('f: %s\nRC dB: %s\nSK dB: %s\n', mat2str(fq), mat2str(dB(1, :), 4), mat2str(dB(2, :), 4));
[f, ax] = newFig(1, 1.6); bode_axes(ax);
ff = logspace(2, 5, 300);
plot(ax, fq, dB(1, :), 'o-', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4);
plot(ax, fq, dB(2, :), 's-', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 4);
yline(ax, -74, '--', 'Color', C('gray')); text(ax, 120, -70, '12 bits need -74 dB at the folding frequencies', 'Color', C('gray'), 'FontSize', 8);
xline(ax, 9e3, ':', 'Color', C('gray')); xline(ax, 99e3, ':', 'Color', C('gray'));
text(ax, 9.4e3, -92, {'f_s - f_{max}', 'f_s = 10 kS/s'}, 'Color', C('gray'), 'FontSize', 8);
text(ax, 5.3e4, -92, {'f_s - f_{max}', 'f_s = 100 kS/s'}, 'Color', C('gray'), 'FontSize', 8);
xlim(ax, [100 1e5]); ylim(ax, [-100 8]); ylabel(ax, 'gain (dB)'); xlabel(ax, 'frequency (Hz)');
ttl(f, 'Q13.20  Anti-alias filter for a 1 kHz band: RC vs 2-pole Sallen-Key, f_c = 1 kHz');
legend(ax, {'RC 10 k + 15.9 nF', 'Sallen-Key, unity gain'}, 'Location', 'southwest', 'Box', 'off');
k9 = find(fq == 9e3); k99 = find(fq == 9.9e4);
mark(ax, 9e3, dB(1, k9), sprintf('RC: %.0f dB', dB(1, k9)), -0.25, 0.08, C('red'));
mark(ax, 9e3, dB(2, k9), sprintf('2-pole: %.0f dB', dB(2, k9)), -0.25, -0.05, C('blue'));
mark(ax, 9.9e4, dB(2, k99), sprintf('2-pole at 99 kHz: %.0f dB', dB(2, k99)), -0.3, 0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q13_20');
end

% =========================================================================
%  Chapter-13 helper: 3-bit flash ADC (resistor ladder + 7 comparators); offsets in mV per comparator
% =========================================================================
function flash3(m, tag, vin_port, vos)
add(m, ['Vr' tag], lib('V'), 'v0', '3.2'); w(m, ['Vr' tag ':R1'], 'GND:L1');
prev = ['Vr' tag ':L1'];
for k = 8:-1:1
    add(m, sprintf('RL%d%s', k, tag), lib('R'), 'R', '1e3');
    w(m, prev, sprintf('RL%d%s:L1', k, tag)); prev = sprintf('RL%d%s:R1', k, tag);
end
w(m, prev, 'GND:L1');
for k = 1:7    % comparator k threshold = node below resistor k+1 = k*0.4 V
    c = sprintf('K%d%s', k, tag);
    add(m, c, 'ee_lib/Integrated Circuits/Comparator', 'V_OS', num2str(vos(k)), 'V_OL', '0', 'V_OH', '3.3', 'R_OUT', '50', 'Delay', '0');
    w(m, vin_port, [c ':L1']); w(m, sprintf('RL%d%s:R1', k + 1, tag), [c ':L2']);
    vMeas(m, sprintf('t%d%s', k, tag), [c ':R1'], 'GND:L1');
end
end

% =========================================================================
%  Q13.21  3-bit flash ADC: thermometer code from 7 comparators and the encoder
% =========================================================================
function q21(cfg)
m = newModel('q13_21_flash3'); T = 80e-6;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [0 -0.05; T 3.25], 'V');
flash3(m, 'a', 'Vs:L1', zeros(1, 7));
vMeas(m, 'vin', 'Vs:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-8');
o = sim(m); vin = sig(o, 'vin');
th = zeros(numel(vin.t), 7);
for k = 1:7, s = sig(o, sprintf('t%da', k)); th(:, k) = interp1(s.t, s.y, vin.t) > 1.65; end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
code = sum(th, 2);
tr = zeros(1, 7); for k = 1:7, tr(k) = vin.y(find(th(:, k), 1)); end
fprintf('transition input voltages: %s V; codes present %s\n', mat2str(tr, 4), mat2str(unique(code)'));
[f, ax] = newFig(2, [1.4 1.0]);
for k = 1:7
    plot(ax(1), vin.y, k + 0.7*th(:, k), 'Color', C('blue'), 'LineWidth', 1.3);
    text(ax(1), -0.1, k + 0.2, sprintf('C%d (%.1f V)', k, 0.4*k), 'FontSize', 7.5, 'Color', C('dark'), 'HorizontalAlignment', 'right');
end
xlim(ax(1), [-0.8 3.25]); ylim(ax(1), [0.1 8.2]); set(ax(1), 'YTick', []); xlabel(ax(1), 'input voltage (V)'); ylabel(ax(1), 'comparator outputs');
ttl(f, 'Q13.21  3-bit flash ADC (V_{ref} = 3.2 V, 8 \times 1 k\Omega ladder, 7 comparators): thermometer \rightarrow binary');
text(ax(1), 0.15, 0.45, {'input 2.2 V: C1-C5 high, C6-C7 low \rightarrow thermometer 0011111 \rightarrow code 5 = 101'}, 'FontSize', 8, 'Color', C('blue'), 'BackgroundColor', 'w');
plot(ax(2), vin.y, code, 'Color', C('red')); plot(ax(2), vin.y, vin.y/0.4, ':', 'Color', C('gray'));
xlim(ax(2), [-0.8 3.25]); ylim(ax(2), [-0.5 7.8]); xlabel(ax(2), 'input voltage (V)'); ylabel(ax(2), 'output code');
legend(ax(2), {'code = number of comparators that are high', 'V_{in}/LSB (0.4 V)'}, 'Location', 'northwest', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q13_21');
end

% =========================================================================
%  Q13.22  Flash ADC input capacitance + kickback at 100 MS/s: 50 ohm drive vs 500 ohm
% =========================================================================
function q22(cfg)
m = newModel('q13_22_flash_kickback'); T = 100e-9; Ts = 10e-9;
rs = [50 500]; nm = {'a', 'b'};
for j = 1:2
    s = nm{j};
    add(m, ['V' s], lib('V'), 'v0', '1.0'); w(m, ['V' s ':R1'], 'GND:L1');
    add(m, ['R' s], lib('R'), 'R', num2str(rs(j))); add(m, ['C' s], lib('C'), 'c', '15e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '1');
    w(m, ['V' s ':L1'], ['R' s ':L1']); w(m, ['R' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    add(m, ['I' s], lib('CI')); w(m, ['I' s ':L1'], 'GND:L1'); w(m, ['I' s ':R2'], ['R' s ':R1']);
    if j == 1
        k = (0:9)'*Ts; tt = [k, k + 0.2e-9, k + 1.2e-9, k + 1.4e-9]'; uu = repmat([0; 1; 1; 0]*0.5e-3, 1, 10);   % 0.6 pC charge kick each clock
        drive(m, 'ik', ['I' s ':R1'], [tt(:) uu(:)], 'A');
    else
        w(m, 'S2PS_ik:R1', ['I' s ':R1']);
    end
    vMeas(m, ['v' s], ['R' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '2e-11');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
LSB = 2/256; ts = (5:9)'*Ts - 0.5e-9;               % sampling instants just before the next kick
ea = interp1(va.t, va.y, ts) - 1; eb = interp1(vb.t, vb.y, ts) - 1;
fprintf('kick dip: 50R %.1f mV, 500R %.1f mV; error at sampling instant: 50R %.2f mV (%.2f LSB of 8 bit/2V), 500R %.2f mV (%.2f LSB)\n', ...
    1e3*(1 - min(va.y)), 1e3*(1 - min(vb.y)), 1e3*mean(ea), mean(ea)/LSB, 1e3*mean(eb), mean(eb)/LSB);
[f, ax] = newFig(1, 1.6);
plot(ax, va.t*1e9, 1e3*(va.y - 1), 'Color', C('green')); plot(ax, vb.t*1e9, 1e3*(vb.y - 1), 'Color', C('red'));
for k = 0:9, xline(ax, k*10 + 9.5, ':', 'Color', [C('gray') 0.6], 'HandleVisibility', 'off'); end
xlim(ax, [0 100]); ylim(ax, [-58 18]); ylabel(ax, 'ADC input - 1.000 V (mV)'); xlabel(ax, 'time (ns); 100 MS/s, comparators latch at the dotted lines');
ttl(f, 'Q13.22  Flash ADC input (15 pF, 0.6 pC kickback per clock): driven from 50 \Omega vs 500 \Omega');
legend(ax, {sprintf('50 \\Omega: error at sampling %.2f mV', abs(1e3*mean(ea))), sprintf('500 \\Omega: error %.1f mV = %.1f LSB (8 bit, 2 V)', 1e3*mean(eb), mean(eb)/LSB)}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
footer(f, m); exportFig(f, cfg, 'q13_22');
end

% =========================================================================
%  Q13.23  Cycle-by-cycle current limit with a fast comparator: leading-edge spike, RC filter / blanking
% =========================================================================
function q23(cfg)
m = newModel('q13_23_comparator_ocp'); T = 4e-6;
% switch current: leading-edge spike (diode recovery) 6 A for 60 ns, then a ramp 1 -> 3 A over the on-time
t = [0 0.5e-6 0.52e-6 0.58e-6 0.62e-6 2.5e-6 2.52e-6 T]';
i = [0 0 6 6 1 3 0 0]';
nm = {'a', 'b'};
for j = 1:2
    s = nm{j};
    add(m, ['I' s], lib('CI')); add(m, ['Rs' s], lib('R'), 'R', '0.1');
    w(m, ['I' s ':L1'], ['Rs' s ':L1']); w(m, ['I' s ':R2'], 'GND:L1'); w(m, ['Rs' s ':R1'], 'GND:L1');
    if j == 1, drive(m, 'isw', ['I' s ':R1'], [t i], 'A'); else, w(m, 'S2PS_isw:R1', ['I' s ':R1']); end
    add(m, ['Vt' s], lib('V'), 'v0', '0.25'); w(m, ['Vt' s ':R1'], 'GND:L1');
    add(m, ['K' s], 'ee_lib/Integrated Circuits/Comparator', 'V_OS', '0', 'V_OL', '0', 'V_OH', '3.3', 'R_OUT', '50', 'Delay', '20e-9');
    w(m, ['Vt' s ':L1'], ['K' s ':L2']);
    if j == 1
        w(m, ['Rs' s ':L1'], ['K' s ':L1']); vMeas(m, ['vc' s], ['Rs' s ':L1'], 'GND:L1');
    else
        add(m, 'Rf', lib('R'), 'R', '220'); add(m, 'Cf', lib('C'), 'c', '1e-9', 'c_unit', 'F');
        w(m, ['Rs' s ':L1'], 'Rf:L1'); w(m, 'Rf:R1', 'Cf:L1'); w(m, 'Cf:R1', 'GND:L1'); w(m, 'Rf:R1', ['K' s ':L1']);
        vMeas(m, ['vc' s], 'Rf:R1', 'GND:L1');
    end
    vMeas(m, ['o' s], ['K' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '2e-9');
o = sim(m); va = sig(o, 'vca'); vb = sig(o, 'vcb'); oa = sig(o, 'oa'); ob = sig(o, 'ob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tA = oa.t(find(oa.y > 1.65, 1)); tB = ob.t(find(ob.y > 1.65, 1));
fprintf('unfiltered trips at %.3f us (spike); filtered spike peak %.3f V, trips at %.3f us; ideal trip (2.5 A ramp) at %.3f us\n', ...
    1e6*tA, max(vb.y(vb.t < 0.7e-6)), 1e6*tB, 1e6*(0.62e-6 + (2.5 - 1)/(2/(2.5e-6 - 0.62e-6))));
[f, ax] = newFig(2, [1.3 0.8]);
plot(ax(1), va.t*1e6, va.y, 'Color', C('red')); plot(ax(1), vb.t*1e6, vb.y, 'Color', C('green'));
yline(ax(1), 0.25, '--', 'Color', C('gray')); text(ax(1), 3.0, 0.29, 'limit 0.25 V = 2.5 A', 'Color', C('gray'), 'FontSize', 8);
xlim(ax(1), [0 3.5]); ylim(ax(1), [-0.05 0.65]); ylabel(ax(1), 'comparator input (V)'); xlabel(ax(1), 'time (µs)');
legend(ax(1), {'straight from the 0.1 \Omega shunt', 'through 220 \Omega + 1 nF'}, 'Location', 'northeast', 'Box', 'off');
ttl(f, 'Q13.23  Cycle-by-cycle current limit (0.1 \Omega, 2.5 A, fast comparator): the leading-edge spike');
mark(ax(1), 0.55, 0.6, 'diode-recovery spike 6 A', 0.05, -0.05, C('red'));
plot(ax(2), oa.t*1e6, oa.y, 'Color', C('red')); plot(ax(2), ob.t*1e6, ob.y + 0.1, 'Color', C('green'));
xlim(ax(2), [0 3.5]); ylim(ax(2), [-0.5 4]); ylabel(ax(2), 'trip (V)'); xlabel(ax(2), 'time (µs)');
mark(ax(2), 1e6*tA, 3.3, sprintf('false trip at %.2f µs', 1e6*tA), 0.04, -0.3, C('red'));
mark(ax(2), 1e6*tB, 3.4, sprintf('real trip at %.2f µs (2.5 A)', 1e6*tB), 0.04, -0.55, C('green'));
footer(f, m); exportFig(f, cfg, 'q13_23');
end

% =========================================================================
%  Q13.24  Undersampling a 10.7 MHz IF at 4 MS/s: alias at 1.3 MHz, and the S/H bandwidth needed
% =========================================================================
function q24(cfg)
m = newModel('q13_24_undersampling'); T = 6e-6; Ts = 0.25e-6; duty = 0.25; f0 = 10.7e6;
t = linspace(0, T, 120001)';
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [t sin(2*pi*f0*t)], 'V');
add(m, 'Rs', lib('R'), 'R', '25'); w(m, 'Vs:L1', 'Rs:L1');
vMeas(m, 'vin', 'Rs:R1', 'GND:L1');
g = clk(Ts, duty, T, 0, 1e-10);
sh(m, 'a', 'Rs:R1', g, 25, 10e-12); sh(m, 'b', 'Rs:R1', g, 2e3, 10e-12);
setSim(m, T, 'MaxStep', '2e-10');
o = sim(m); vin = sig(o, 'vin'); ha = sig(o, 'ha'); hb = sig(o, 'hb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[~, va, ts] = held(ha, Ts, duty, 0, T); [~, vb] = held(hb, Ts, duty, 0, T);
z = ts > 1e-6; ampA = (max(va(z)) - min(va(z)))/2; ampB = (max(vb(z)) - min(vb(z)))/2;
fprintf('alias freq %.2f MHz (|10.7 - 3*4|); amplitude fast S/H (BW %.0f MHz) %.3f, slow S/H (BW %.1f MHz) %.3f\n', abs(f0 - 3*4e6)/1e6, ...
    1/(2*pi*50*10e-12)/1e6, ampA, 1/(2*pi*2025*10e-12)/1e6, ampB);
[f, ax] = newFig(1, 1.6);
plot(ax, vin.t*1e6, vin.y, 'Color', [C('gray') 0.5], 'LineWidth', 0.6);
plot(ax, ts*1e6, va, 'o-', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 4);
plot(ax, ts*1e6, vb, 's-', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4);
xlim(ax, [0 6]); ylim(ax, [-1.25 1.6]); ylabel(ax, 'V'); xlabel(ax, 'time (µs); samples every 250 ns (4 MS/s)');
ttl(f, 'Q13.24  Undersampling a 10.7 MHz IF at 4 MS/s: a 1.3 MHz alias, if the sampler is fast enough');
legend(ax, {'10.7 MHz input', sprintf('S/H bandwidth 318 MHz: amplitude %.2f', ampA), sprintf('S/H bandwidth 7.9 MHz: amplitude %.2f', ampB)}, ...
    'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
footer(f, m); exportFig(f, cfg, 'q13_24');
end

% =========================================================================
%  Q13.25  Flash ADC with comparator offsets: a narrow code, a missing code and a bubble
% =========================================================================
function q25(cfg)
m = newModel('q13_25_flash_offsets'); T = 80e-6;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [0 -0.05; T 3.25], 'V');
vos = [0 0 300 -300 0 150 -150];   % mV
flash3(m, 'a', 'Vs:L1', vos);
vMeas(m, 'vin', 'Vs:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-8');
o = sim(m); vin = sig(o, 'vin');
th = zeros(numel(vin.t), 7);
for k = 1:7, s = sig(o, sprintf('t%da', k)); th(:, k) = interp1(s.t, s.y, vin.t) > 1.65; end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ones_count = sum(th, 2);
top = zeros(size(ones_count)); for n = 1:numel(top), kk = find(th(n, :), 1, 'last'); if ~isempty(kk), top(n) = kk; end, end
tr = zeros(1, 7); for k = 1:7, tr(k) = vin.y(find(th(:, k), 1)); end
wid = @(c) sum(ones_count == c)*(3.3/numel(ones_count));
fprintf('trip points %s V; count-ones codes %s; priority (highest 1) codes %s; widths count-ones: %s V\n', mat2str(tr, 3), ...
    mat2str(unique(ones_count)'), mat2str(unique(top)'), mat2str(arrayfun(wid, 0:7), 3));
bub = find(diff(th, 1, 2) > 0, 1);
[f, ax] = newFig(1, 1.6);
plot(ax, vin.y, vin.y/0.4, ':', 'Color', C('gray')); plot(ax, vin.y, ones_count, 'Color', C('blue')); plot(ax, vin.y, top + 0.08, '--', 'Color', C('red'));
xlim(ax, [-0.1 3.25]); ylim(ax, [-0.5 8]); xlabel(ax, 'input voltage (V)'); ylabel(ax, 'output code');
ttl(f, 'Q13.25  3-bit flash with comparator offsets (C3 +300, C4 -300, C6 +150, C7 -150 mV)');
legend(ax, {'ideal', 'encoder counts the ones (bubble-tolerant)', 'priority encoder (highest 1 wins)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, 1.25, 4, {'C4 trips at 1.30 V, before C3 (1.50 V):', 'bubble 0001011: priority encoder jumps to 4', 'and code 3 never appears'}, 0.06, -0.25, C('red'));
mark(ax, 2.6, 6, 'code 6 only 0.1 V wide (DNL -0.75 LSB)', 0.03, -0.3, C('blue'));
footer(f, m); exportFig(f, cfg, 'q13_25');
end

% =========================================================================
%  Chapter-13 helper: 8-bit SAR ADC.  Simscape: (optional) sample-and-hold, comparator, DAC (controlled source);
%  Simulink: successive-approximation register (MATLAB Function, one step per bit period Tb).
%  Conversion cycle = 10 Tb: track during slot 9, MSB trial at slot 0, final code after slot 8.
% =========================================================================
function sar8(m, tag, node, Tb, Vref, T, useSH)
if useSH
    sh(m, tag, node, clk(10*Tb, 0.1, T, 9*Tb, Tb*1e-3), 20, 10e-12); vin = ['CH' tag ':L1'];
else
    vin = node;
end
add(m, ['K' tag], 'ee_lib/Integrated Circuits/Comparator', 'V_OS', '0', 'V_OL', '0', 'V_OH', '1', 'R_OUT', '10', 'Delay', '0');
add(m, ['Vd' tag], lib('CV')); w(m, ['Vd' tag ':R2'], 'GND:L1');
add(m, ['Rd' tag], lib('R'), 'R', '10'); add(m, ['Cd' tag], lib('C'), 'c', '1e-12', 'c_unit', 'F');
w(m, ['Vd' tag ':L1'], ['Rd' tag ':L1']); w(m, ['Rd' tag ':R1'], ['Cd' tag ':L1']); w(m, ['Cd' tag ':R1'], 'GND:L1');
w(m, vin, ['K' tag ':L1']); w(m, ['Rd' tag ':R1'], ['K' tag ':L2']);
vMeas(m, ['c' tag], ['K' tag ':R1'], 'GND:L1'); vMeas(m, ['dac' tag], ['Rd' tag ':R1'], 'GND:L1');
add(m, ['TD' tag], 'simulink/Continuous/Transport Delay', 'DelayTime', '1e-9');
add(m, ['ZH' tag], 'simulink/Discrete/Zero-Order Hold', 'SampleTime', sprintf('%.12g', Tb));
add(m, ['SAR' tag], 'simulink/User-Defined Functions/MATLAB Function');
ch = sfroot().find('-isa', 'Stateflow.EMChart', 'Path', [m '/SAR' tag]);
ch.Script = sprintf(['function code = sar(c)\n' ...
    'persistent n cd\n' ...
    'if isempty(n), n = 0; cd = 0; end\n' ...
    'if n == 0\n    cd = 128;\n' ...
    'elseif n <= 8\n    b = 8 - n;\n    if c < 0.5, cd = cd - 2^b; end\n    if b > 0, cd = cd + 2^(b - 1); end\nend\n' ...
    'code = cd;\nn = n + 1; if n >= 10, n = 0; end\n']);
add(m, ['G' tag], 'simulink/Math Operations/Gain', 'Gain', sprintf('%.12g', Vref/256));
add(m, ['S2PSd' tag], 'nesl_utility/Simulink-PS Converter', 'Unit', 'V');
add_line(m, ['PS2S_c' tag '/1'], ['TD' tag '/1']); add_line(m, ['TD' tag '/1'], ['ZH' tag '/1']);
add_line(m, ['ZH' tag '/1'], ['SAR' tag '/1']); add_line(m, ['SAR' tag '/1'], ['G' tag '/1']);
add_line(m, ['G' tag '/1'], ['S2PSd' tag '/1']); w(m, ['S2PSd' tag ':R1'], ['Vd' tag ':R1']);
logSig(m, ['code' tag], ['SAR' tag '/1']);
end

function [tc, codes] = sar_codes(o, tag, Tb, T)
% final code of each conversion (available after slot 8 of each 10-Tb cycle)
s = sig(o, ['code' tag]); tc = (18.5*Tb:10*Tb:T)'; codes = round(interp1(s.t, s.y, tc, 'previous'));
end

% =========================================================================
%  Q13.26  8-bit SAR converting 1.234 V (V_ref 2.56 V): the binary search, bit by bit
% =========================================================================
function q26(cfg)
m = newModel('q13_26_sar_search'); Tb = 1e-6; T = 30e-6; Vref = 2.56;
add(m, 'Vs', lib('V'), 'v0', '1.234'); add(m, 'Rs', lib('R'), 'R', '50'); w(m, 'Vs:R1', 'GND:L1'); w(m, 'Vs:L1', 'Rs:L1');
sar8(m, 'a', 'Rs:R1', Tb, Vref, T, true);
setSim(m, T, 'MaxStep', '2e-9');
o = sim(m); h = sig(o, 'ha'); d = sig(o, 'daca'); c = sig(o, 'ca');
[tc, codes] = sar_codes(o, 'a', Tb, T);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
k = (1:8)'; tt = (10 + k)*Tb - 0.05e-6; dv = interp1(d.t, d.y, tt); cv = interp1(c.t, c.y, tt) > 0.5;
fprintf('held %.4f V; final code %d (%s) = %.3f V; trials: %s V; decisions: %s\n', interp1(h.t, h.y, 15e-6), codes(1), dec2bin(codes(1), 8), ...
    codes(1)*Vref/256, mat2str(dv', 4), mat2str(double(cv')));
[f, ax] = newFig(1, 1.6);
plot(ax, h.t*1e6, h.y, 'Color', C('blue')); stairs(ax, d.t*1e6, d.y, 'Color', C('red'));
xlim(ax, [8.5 20]); ylim(ax, [-0.1 2.3]); ylabel(ax, 'V'); xlabel(ax, 'time (µs); 1 µs per bit');
ttl(f, 'Q13.26  8-bit SAR (V_{ref} = 2.56 V, 10 mV/LSB) converting 1.234 V: one comparison per bit');
legend(ax, {'held input (sample-and-hold)', 'DAC trial voltage'}, 'Location', 'northeast', 'Box', 'off');
for j = 1:8
    text(ax, (10 + j)*Tb*1e6 - 0.55, dv(j) + 0.08 + 0.1*(j == 1), sprintf('b%d=%d', 8 - j, cv(j)), 'FontSize', 7.5, 'Color', C('red'), 'HorizontalAlignment', 'center');
end
mark(ax, 18.7, codes(1)*Vref/256, sprintf('result %d = %s = %.2f V', codes(1), dec2bin(codes(1), 8), codes(1)*Vref/256), -0.05, -0.25, C('red'));
text(ax, 9.0, 2.15, 'track', 'FontSize', 8, 'Color', C('gray'));
footer(f, m); exportFig(f, cfg, 'q13_26');
end

% =========================================================================
%  Q13.27  Driving a SAR input (30 pF sample cap, reset each cycle, 1 us acquisition at 100 kS/s)
% =========================================================================
function q27(cfg)
m = newModel('q13_27_sar_drive'); T = 60e-6; Ts = 10e-6; LSB = 3.3/4096;
rs = [10e3 10e3 50]; cx = [0 2.2e-9 2.2e-9]; nm = {'a', 'b', 'c'};
gt = clk(Ts, 0.1, T, 0, 1e-9);                                    % acquisition: first 1 us of each 10 us
rt = clk(Ts, 0.02, T, 9.7e-6, 1e-9);                              % sample cap reset (0.2 us) before each acquisition
for j = 1:3
    s = nm{j};
    add(m, ['V' s], lib('V'), 'v0', '2.0'); w(m, ['V' s ':R1'], 'GND:L1');
    add(m, ['R' s], lib('R'), 'R', num2str(rs(j))); w(m, ['V' s ':L1'], ['R' s ':L1']);
    if cx(j) > 0
        add(m, ['Cx' s], lib('C'), 'c', num2str(cx(j)), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '2.0');
        w(m, ['R' s ':R1'], ['Cx' s ':L1']); w(m, ['Cx' s ':R1'], 'GND:L1');
    else
        add(m, ['Cp' s], lib('C'), 'c', '5e-12', 'c_unit', 'F'); w(m, ['R' s ':R1'], ['Cp' s ':L1']); w(m, ['Cp' s ':R1'], 'GND:L1');
    end
    add(m, ['S' s], lib('SW'), 'R_closed', '100', 'G_open', '1e-12'); add(m, ['Ch' s], lib('C'), 'c', '30e-12', 'c_unit', 'F');
    add(m, ['Z' s], lib('SW'), 'R_closed', '10', 'G_open', '1e-12');
    w(m, ['R' s ':R1'], ['S' s ':L1']); w(m, ['S' s ':R2'], ['Ch' s ':L1']); w(m, ['Ch' s ':R1'], 'GND:L1');
    w(m, ['Ch' s ':L1'], ['Z' s ':L1']); w(m, ['Z' s ':R2'], 'GND:L1');
    if j == 1, drive(m, 'g', ['S' s ':R1'], gt, '1'); drive(m, 'z', ['Z' s ':R1'], rt, '1');
    else, w(m, 'S2PS_g:R1', ['S' s ':R1']); w(m, 'S2PS_z:R1', ['Z' s ':R1']); end
    vMeas(m, ['in' s], ['R' s ':R1'], 'GND:L1'); vMeas(m, ['h' s], ['Ch' s ':L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '5e-9');
o = sim(m); S = struct();
for j = 1:3, S.(nm{j}) = sig(o, ['h' nm{j}]); S.(['i' nm{j}]) = sig(o, ['in' nm{j}]); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tk = (0:5)'*Ts + 1.05e-6; e = zeros(3, 1);
for j = 1:3, v = interp1(S.(nm{j}).t, S.(nm{j}).y, tk); e(j) = (v(end) - 2.0)/LSB; end
fprintf('error at end of acquisition (last conversion): 10k direct %.1f LSB, 10k+2.2nF %.1f LSB, 50R+2.2nF %.2f LSB; pin dips: b %.1f mV, c %.1f mV\n', e, ...
    1e3*(2 - min(S.ib.y(S.ib.t > 50e-6))), 1e3*(2 - min(S.ic.y(S.ic.t > 50e-6))));
[f, ax] = newFig(2, [1.2 1.0]);
cols = {C('red'), C('orange'), C('green')};
for j = 1:3, plot(ax(1), S.(nm{j}).t*1e6, S.(nm{j}).y, 'Color', cols{j}); end
xlim(ax(1), [49.5 52]); ylim(ax(1), [-0.1 2.3]); ylabel(ax(1), 'sample capacitor (V)'); xlabel(ax(1), 'time (µs): reset, 1 µs acquisition, then hold (last conversion)');
legend(ax(1), {sprintf('10 k\\Omega source, no capacitor: %.0f LSB low', -e(1)), sprintf('10 k\\Omega + 2.2 nF at the pin: %.0f LSB low', -e(2)), ...
    sprintf('op-amp + 50 \\Omega + 2.2 nF: %.2f LSB', abs(e(3)))}, 'Location', 'southeast', 'Box', 'off');
ttl(f, 'Q13.27  Driving a SAR input (30 pF sample cap, 12-bit, 3.3 V): source impedance');
plot(ax(2), S.ib.t*1e6, 1e3*(S.ib.y - 2), 'Color', C('orange')); plot(ax(2), S.ic.t*1e6, 1e3*(S.ic.y - 2), 'Color', C('green'));
xlim(ax(2), [0 60]); ylim(ax(2), [-80 5]); ylabel(ax(2), 'pin - 2.000 V (mV)'); xlabel(ax(2), 'time (µs): every conversion takes charge from the pin capacitor');
text(ax(2), 2, -70, '10 k\Omega cannot replace 30 pF \times 2 V every 10 µs: the pin sags 60 mV on average', 'Color', C('orange'), 'FontSize', 8);
footer(f, m); exportFig(f, cfg, 'q13_27');
end

% =========================================================================
%  Q13.28  SAR reference pin: 8 charge pulses per conversion, 100 nF vs 10 uF decoupling
% =========================================================================
function q28(cfg)
m = newModel('q13_28_sar_reference'); T = 40e-6; Tb = 70e-9; LSB = 2.5/4096;
nm = {'a', 'b'}; cs = {'100e-9', '10e-6'};
% 1 MS/s, 12 bit-trials per conversion (0.1 us each, 50 pC... per trial 10 pC), conversions from 10 us to 30 us
tt = []; uu = [];
for k = 0:19
    t0 = 10e-6 + k*1e-6;
    for b = 0:11
        tb = t0 + b*Tb; tt = [tt; tb; tb + 2e-9; tb + 22e-9; tb + 24e-9]; uu = [uu; 0; 0.5e-3; 0.5e-3; 0]; %#ok<AGROW>
    end
end
for j = 1:2
    s = nm{j};
    add(m, ['Vr' s], lib('V'), 'v0', '2.5'); w(m, ['Vr' s ':R1'], 'GND:L1');
    add(m, ['Ro' s], lib('R'), 'R', '5'); add(m, ['Lt' s], lib('L'), 'l', '3e-9', 'l_unit', 'H');
    add(m, ['Cr' s], lib('C'), 'c', cs{j}, 'c_unit', 'F', 'r', '0.01', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '2.5');
    w(m, ['Vr' s ':L1'], ['Ro' s ':L1']); w(m, ['Ro' s ':R1'], ['Lt' s ':L1']); w(m, ['Lt' s ':R1'], ['Cr' s ':L1']); w(m, ['Cr' s ':R1'], 'GND:L1');
    add(m, ['I' s], lib('CI')); w(m, ['I' s ':L1'], 'GND:L1'); w(m, ['I' s ':R2'], ['Lt' s ':R1']);
    if j == 1, drive(m, 'ir', ['I' s ':R1'], [0 0; tt uu; T 0], 'A'); else, w(m, 'S2PS_ir:R1', ['I' s ':R1']); end
    vMeas(m, ['v' s], ['Lt' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '2e-9');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
td = 10e-6 + (0:19)'*1e-6 + 11*Tb + 0.09e-6;           % last bit decision of each conversion
ea = (interp1(va.t, va.y, td) - 2.5)/LSB; eb = (interp1(vb.t, vb.y, td) - 2.5)/LSB;
fprintf('REF droop at last bit decision: 100 nF first %.2f / last %.2f LSB; 10 uF first %.2f / last %.2f LSB; avg current %.0f uA\n', ...
    ea(1), ea(end), eb(1), eb(end), 1e6*12*10e-12*1e6);
[f, ax] = newFig(1, 1.6);
plot(ax, va.t*1e6, (va.y - 2.5)/LSB, 'Color', C('red')); plot(ax, vb.t*1e6, (vb.y - 2.5)/LSB, 'Color', C('green'));
xlim(ax, [5 40]); ylim(ax, [-1.6 0.3]); ylabel(ax, 'REF pin - 2.500 V (LSB of 12 bits)'); xlabel(ax, 'time (µs): conversions at 1 MS/s from 10 to 30 µs (12 bit trials, 11 pC each)');
ttl(f, 'Q13.28  SAR reference pin (2.5 V source, 5 \Omega + 3 nH) during a burst of conversions');
legend(ax, {'100 nF at REF', '10 µF at REF'}, 'Location', 'southwest', 'Box', 'off');
mark(ax, 1e6*td(end), ea(end), sprintf('100 nF: %.2f LSB by the 20th conversion', ea(end)), -0.05, -0.2, C('red'));
mark(ax, 1e6*td(1), ea(1), sprintf('first conversion %.2f LSB', ea(1)), 0.05, 0.25, C('red'));
mark(ax, 1e6*td(end), eb(end), sprintf('10 µF: %.2f LSB', eb(end)), 0.06, 0.18, C('green'));
footer(f, m); exportFig(f, cfg, 'q13_28');
end

% =========================================================================
%  Q13.29  MCU ADC scanning two channels through 50 k sources: sample-cap memory (crosstalk) vs sample time
% =========================================================================
function q29(cfg)
m = newModel('q13_29_mux_memory'); LSB = 3.3/4096;
ts = [1e-6 10e-6]; T = 4*12e-6 + 4e-6;   % 4 alternating samples, slot 12 us
nm = {'a', 'b', 'c'};   % a: 1 us sample time, b: 10 us, c: 1 us + 100 nF at the pins
for j = 1:3
    s = nm{j}; st = ts(1 + (j == 2));
    add(m, ['V1' s], lib('V'), 'v0', '3.0'); add(m, ['V2' s], lib('V'), 'v0', '0.5');
    w(m, ['V1' s ':R1'], 'GND:L1'); w(m, ['V2' s ':R1'], 'GND:L1');
    add(m, ['R1' s], lib('R'), 'R', '50e3'); add(m, ['R2' s], lib('R'), 'R', '50e3');
    w(m, ['V1' s ':L1'], ['R1' s ':L1']); w(m, ['V2' s ':L1'], ['R2' s ':L1']);
    cp = '10e-12'; if j == 3, cp = '100e-9'; end
    add(m, ['P1' s], lib('C'), 'c', cp, 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.0');
    add(m, ['P2' s], lib('C'), 'c', cp, 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0.5');
    w(m, ['R1' s ':R1'], ['P1' s ':L1']); w(m, ['P1' s ':R1'], 'GND:L1'); w(m, ['R2' s ':R1'], ['P2' s ':L1']); w(m, ['P2' s ':R1'], 'GND:L1');
    add(m, ['M1' s], lib('SW'), 'R_closed', '2e3', 'G_open', '1e-12'); add(m, ['M2' s], lib('SW'), 'R_closed', '2e3', 'G_open', '1e-12');
    add(m, ['Ch' s], lib('C'), 'c', '15e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0.5');
    w(m, ['R1' s ':R1'], ['M1' s ':L1']); w(m, ['R2' s ':R1'], ['M2' s ':L1']); w(m, ['M1' s ':R2'], ['Ch' s ':L1']); w(m, ['M2' s ':R2'], ['Ch' s ':L1']);
    w(m, ['Ch' s ':R1'], 'GND:L1');
    e = 1e-9; t1 = []; u1 = []; t2 = []; u2 = [];
    for k = 0:3
        t0 = k*12e-6 + 1e-6; on = [0 0; t0 0; t0 + e 1; t0 + st 1; t0 + st + e 0];
        if mod(k, 2) == 0, t1 = [t1; on(2:end, :)]; else, t2 = [t2; on(2:end, :)]; end %#ok<AGROW>
    end
    drive(m, ['m1' s], ['M1' s ':R1'], [0 0; t1; T 0], '1'); drive(m, ['m2' s], ['M2' s ':R1'], [0 0; t2; T 0], '1');
    vMeas(m, ['h' s], ['Ch' s ':L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '2e-8');
o = sim(m); H = {sig(o, 'ha'), sig(o, 'hb'), sig(o, 'hc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
r = zeros(3, 4);
for j = 1:3
    st = ts(1 + (j == 2));
    for k = 0:3, r(j, k + 1) = interp1(H{j}.t, H{j}.y, k*12e-6 + 1e-6 + st - 2e-9); end
end
err = (r - repmat([3.0 0.5 3.0 0.5], 3, 1))/LSB;
fprintf('readings (ch1,ch2,ch1,ch2):\n 1us: %s V (err %s LSB)\n 10us: %s V (err %s)\n 1us+100nF: %s V (err %s)\n', ...
    mat2str(r(1, :), 4), mat2str(err(1, :), 3), mat2str(r(2, :), 4), mat2str(err(2, :), 3), mat2str(r(3, :), 4), mat2str(err(3, :), 3));
[f, ax] = newFig(1, 1.6); cols = {C('red'), C('green'), C('blue')};
for j = 1:3, plot(ax, H{j}.t*1e6, H{j}.y, 'Color', cols{j}); end
xlim(ax, [0 T*1e6]); ylim(ax, [0 4.4]); ylabel(ax, 'sample capacitor (V)'); xlabel(ax, 'time (µs): channel 1 (3.0 V), channel 2 (0.5 V), channel 1, channel 2; both through 50 k\Omega');
ttl(f, 'Q13.29  MCU ADC (15 pF sample cap) scanning two 50 k\Omega channels');
legend(ax, {sprintf('1 µs sample time: ch2 reads %.2f V (+%.0f LSB)', r(1, 4), err(1, 4)), sprintf('10 µs sample time: ch2 reads %.3f V', r(2, 4)), ...
    sprintf('1 µs + 100 nF at each pin: ch2 reads %.3f V', r(3, 4))}, 'Location', 'north', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q13_29');
end

% =========================================================================
%  Q13.30  SAR on a 1 kHz sine with and without the sample-and-hold
% =========================================================================
function q30(cfg)
m = newModel('q13_30_sar_no_sh'); Tb = 1e-6; T = 1.2e-3; Vref = 2.56;
t = linspace(0, T, 24001)';
add(m, 'Vs', lib('CV')); add(m, 'Rs', lib('R'), 'R', '50'); w(m, 'Vs:R2', 'GND:L1'); w(m, 'Vs:L1', 'Rs:L1');
drive(m, 'vs', 'Vs:R1', [t 1.28 + 1.2*sin(2*pi*1e3*t)], 'V');
vMeas(m, 'vin', 'Rs:R1', 'GND:L1');
sar8(m, 'a', 'Rs:R1', Tb, Vref, T, true); sar8(m, 'b', 'Rs:R1', Tb, Vref, T, false);
setSim(m, T, 'MaxStep', '5e-8');
o = sim(m); vin = sig(o, 'vin');
[tc, ca] = sar_codes(o, 'a', Tb, T); [~, cb] = sar_codes(o, 'b', Tb, T);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tsamp = tc - 8.5*Tb;                                 % instant the hold began (end of track slot)
ideal = floor(interp1(vin.t, vin.y, tsamp)/(Vref/256));
ea = ca - ideal; eb = cb - ideal; z = tc > 0.1e-3;
fprintf('with S/H: error %d..%d LSB; without: %d..%d LSB (max |err| %d), rms %.2f LSB; slew max %.2f LSB per conversion\n', ...
    min(ea(z)), max(ea(z)), min(eb(z)), max(eb(z)), max(abs(eb(z))), sqrt(mean(eb(z).^2)), 2*pi*1e3*1.2*8e-6/(Vref/256));
[f, ax] = newFig(2, [1.1 1.1]);
plot(ax(1), vin.t*1e3, vin.y/(Vref/256), 'Color', [C('gray') 0.7], 'LineWidth', 1);
stairs(ax(1), tc*1e3, ca, 'Color', C('green')); stairs(ax(1), tc*1e3, cb, 'Color', C('red'));
xlim(ax(1), [0.1 1.1]); ylim(ax(1), [-5 270]); ylabel(ax(1), 'code'); xlabel(ax(1), 'time (ms): 1 kHz sine, 0.08-2.48 V, 100 kS/s');
legend(ax(1), {'input / LSB', 'SAR with sample-and-hold', 'SAR comparing against the live input'}, 'Location', 'southwest', 'Box', 'off');
ttl(f, 'Q13.30  8-bit SAR on a 1 kHz sine: with sample-and-hold vs comparing the moving input directly');
stem(ax(2), tc(z)*1e3, eb(z), 'filled', 'MarkerSize', 2.5, 'Color', C('red'), 'LineWidth', 0.6);
stem(ax(2), tc(z)*1e3, ea(z), 'filled', 'MarkerSize', 2.5, 'Color', C('green'), 'LineWidth', 0.6);
xlim(ax(2), [0.1 1.1]); ylim(ax(2), [-14 14]); ylabel(ax(2), 'code error (LSB)'); xlabel(ax(2), 'time (ms)');
text(ax(2), 0.12, 11, sprintf('without S/H: errors up to %d LSB where the sine is steepest', max(abs(eb(z)))), 'Color', C('red'), 'FontSize', 8);
text(ax(2), 0.12, -11.5, sprintf('with S/H: %d to %d LSB', min(ea(z)), max(ea(z))), 'Color', C('green'), 'FontSize', 8);
footer(f, m); exportFig(f, cfg, 'q13_30');
end

% =========================================================================
%  Chapter-13 helper: op-amp integrator driven by a controlled source (table tu); optional DA branches
% =========================================================================
function integ(m, tag, tu, R, Cv, da)
add(m, ['Vi' tag], lib('CV')); w(m, ['Vi' tag ':R2'], 'GND:L1');
if isnumeric(tu), drive(m, ['u' tag], ['Vi' tag ':R1'], tu, 'V'); else, w(m, tu, ['Vi' tag ':R1']); end
add(m, ['Ri' tag], lib('R'), 'R', num2str(R)); add(m, ['U' tag], OA());
add(m, ['Ci' tag], lib('C'), 'c', num2str(Cv), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, ['Vi' tag ':L1'], ['Ri' tag ':L1']); w(m, ['Ri' tag ':R1'], ['U' tag ':L2']); w(m, ['U' tag ':L1'], 'GND:L1');
w(m, ['U' tag ':L2'], ['Ci' tag ':L1']); w(m, ['Ci' tag ':R1'], ['U' tag ':R1']);
if nargin > 5 && ~isempty(da)       % dielectric absorption: series R-C branches across the capacitor
    for k = 1:size(da, 1)
        add(m, sprintf('Rda%d%s', k, tag), lib('R'), 'R', num2str(da(k, 1)));
        add(m, sprintf('Cda%d%s', k, tag), lib('C'), 'c', num2str(da(k, 2)), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
        w(m, ['U' tag ':L2'], sprintf('Rda%d%s:L1', k, tag)); w(m, sprintf('Rda%d%s:R1', k, tag), sprintf('Cda%d%s:L1', k, tag));
        w(m, sprintf('Cda%d%s:R1', k, tag), ['U' tag ':R1']);
    end
end
vMeas(m, ['o' tag], ['U' tag ':R1'], 'GND:L1');
end

function tz = zero_after(s, t0)
k = find(s.t > t0 & s.y >= 0, 1); if isempty(k), tz = NaN; return; end
tz = interp1(s.y(k - 1:k), s.t(k - 1:k), 0);
end

% =========================================================================
%  Q13.31  Dual-slope: run-up 20 ms with V_in, run-down with -V_ref; the count is independent of R and C
% =========================================================================
function q31(cfg)
m = newModel('q13_31_dual_slope'); T1 = 20e-3; T = 50e-3; Vr = 2.0; Vin = 1.234;
tu = [0 Vin; T1 Vin; T1 + 1e-7 -Vr; T -Vr];
integ(m, 'a', tu, 100e3, 100e-9); integ(m, 'b', 'S2PS_ua:R1', 100e3, 80e-9);
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); a = sig(o, 'oa'); b = sig(o, 'ob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ta = zero_after(a, T1 + 1e-4) - T1; tb = zero_after(b, T1 + 1e-4) - T1;
fprintf('peak a %.3f V, b %.3f V; run-down a %.4f ms, b %.4f ms; Vin = Vref*tdown/T1 = %.4f / %.4f V; 1 MHz counts %d / %d\n', ...
    min(a.y), min(b.y), 1e3*ta, 1e3*tb, Vr*ta/T1, Vr*tb/T1, round(ta*1e6), round(tb*1e6));
[f, ax] = newFig(1, 1.6);
plot(ax, a.t*1e3, a.y, 'Color', C('blue')); plot(ax, b.t*1e3, b.y, 'Color', C('red'));
xline(ax, 20, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax, [0 40]); ylim(ax, [-3.6 0.5]); ylabel(ax, 'integrator output (V)'); xlabel(ax, 'time (ms): run-up 20 ms with V_{in} = 1.234 V, then run-down with V_{ref} = -2.000 V');
ttl(f, 'Q13.31  Dual-slope ADC: the run-down time measures V_{in}/V_{ref}, whatever the RC');
legend(ax, {'R = 100 k\Omega, C = 100 nF', 'C 20 % low (80 nF): steeper, same zero crossing'}, 'Location', 'southeast', 'Box', 'off');
mark(ax, 1e3*(T1 + ta), 0, sprintf('back to 0 after %.3f ms in both: V_{in} = 2 V \\times %.3f/20 = %.4f V', 1e3*ta, 1e3*ta, Vr*ta/T1), -0.04, -0.12, C('dark'));
footer(f, m); exportFig(f, cfg, 'q13_31');
end

% =========================================================================
%  Q13.32  Integrating ADC with 50 Hz hum on the input: integration time 20 ms vs 15 ms
% =========================================================================
function q32(cfg)
m = newModel('q13_32_hum_rejection'); T = 30e-3; t = linspace(0, T, 30001)';
vin = 1.0 + 0.2*sin(2*pi*50*t + 0.7);
integ(m, 'a', [t vin], 100e3, 100e-9);
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); a = sig(o, 'oa');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
RC = 1e-2; avg = @(Ti) -interp1(a.t, a.y, Ti)*RC/Ti;
ph = linspace(0, 2*pi, 13); e15 = zeros(size(ph));
for k = 1:numel(ph), tt = linspace(0, 15e-3, 3001); e15(k) = trapz(tt, 0.2*sin(2*pi*50*tt + ph(k)))/15e-3; end
fprintf('measured average: 20 ms %.5f V (err %.2f mV), 15 ms %.5f V (err %.2f mV), 10 ms %.5f V; 15 ms error range over hum phase +/-%.1f mV\n', ...
    avg(20e-3), 1e3*(avg(20e-3) - 1), avg(15e-3), 1e3*(avg(15e-3) - 1), avg(10e-3), 1e3*max(abs(e15)));
[f, ax] = newFig(2, [1.0 1.2]);
plot(ax(1), t*1e3, vin, 'Color', C('blue')); yline(ax(1), 1, ':', 'Color', C('gray'));
xlim(ax(1), [0 30]); ylim(ax(1), [0.7 1.3]); ylabel(ax(1), 'V_{in} (V)'); xlabel(ax(1), 'time (ms): 1.000 V signal + 0.2 V of 50 Hz hum');
ttl(f, 'Q13.32  Integrating ADC (RC = 10 ms) with 50 Hz hum: integrate for one full line cycle');
plot(ax(2), a.t*1e3, -a.y*RC./max(a.t, 1e-4), 'Color', C('red'));
xlim(ax(2), [2 30]); ylim(ax(2), [0.92 1.12]); ylabel(ax(2), 'running average (V)'); xlabel(ax(2), 'integration time (ms)');
mark(ax(2), 20, avg(20e-3), sprintf('20 ms (one cycle): %.4f V', avg(20e-3)), 0.03, -0.25, C('green'));
mark(ax(2), 15, avg(15e-3), sprintf('15 ms: %.4f V (%+.1f mV)', avg(15e-3), 1e3*(avg(15e-3) - 1)), 0.03, 0.3, C('red'));
footer(f, m); exportFig(f, cfg, 'q13_32');
end

% =========================================================================
%  Q13.33  Voltage-to-frequency converter (integrator + comparator reset, 2 us reset time): linearity
% =========================================================================
function q33(cfg)
m = newModel('q13_33_vfc'); T = 6e-3;
add(m, 'Vi', lib('CV')); w(m, 'Vi:R2', 'GND:L1'); drive(m, 'vi', 'Vi:R1', [0 0.5; 2e-3 0.5; 2.0001e-3 1.0; 4e-3 1.0; 4.0001e-3 2.0; T 2.0], 'V');
add(m, 'Ri', lib('R'), 'R', '10e3'); add(m, 'U1', 'ee_lib/Integrated Circuits/Band-Limited Op-Amp', 'A', '1e5', 'f', '100', 'Rout', '10', 'Vmin', '-5', 'Vmax', '5', 'Vdotmax', '2e7', 'V0', '0');
add(m, 'Ci', lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Vi:L1', 'Ri:L1'); w(m, 'Ri:R1', 'U1:L2'); w(m, 'U1:L1', 'GND:L1'); w(m, 'U1:L2', 'Ci:L1'); w(m, 'Ci:R1', 'U1:R1');
add(m, 'Sr', lib('SW'), 'R_closed', '20', 'G_open', '1e-12'); w(m, 'Ci:L1', 'Sr:L1'); w(m, 'Sr:R2', 'U1:R1');
vMeas(m, 'o', 'U1:R1', 'GND:L1');
% reset logic: Schmitt trigger (on below -2.5 V, off above -0.05 V) closes the reset switch
add(m, 'Neg', 'simulink/Math Operations/Gain', 'Gain', '-1');
add(m, 'Hys', 'simulink/Discontinuities/Relay', 'OnSwitchValue', '2.5', 'OffSwitchValue', '0.05', 'OnOutputValue', '1', 'OffOutputValue', '0');
add(m, 'TDk', 'simulink/Continuous/Transport Delay', 'DelayTime', '0.3e-6');
add(m, 'S2PSk', 'nesl_utility/Simulink-PS Converter', 'Unit', '1');
add_line(m, 'PS2S_o/1', 'Neg/1'); add_line(m, 'Neg/1', 'Hys/1'); add_line(m, 'Hys/1', 'TDk/1'); add_line(m, 'TDk/1', 'S2PSk/1');
w(m, 'S2PSk:R1', 'Sr:R1'); logSig(m, 'k', 'TDk/1');
setSim(m, T, 'MaxStep', '2e-7');
o = sim(m); s = sig(o, 'o'); k = sig(o, 'k');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ed = k.t(find(diff(k.y > 0.5) == 1) + 1);
fr = zeros(1, 3); win = [0.5 2; 2.5 4; 4.5 6]*1e-3; vv = [0.5 1 2];
for j = 1:3, e2 = ed(ed > win(j, 1) & ed < win(j, 2)); fr(j) = (numel(e2) - 1)/(e2(end) - e2(1)); end
fid = vv/(10e3*10e-9*2.5);
fprintf('f out: %.1f / %.1f / %.1f Hz for 0.5/1/2 V; ideal %.0f/%.0f/%.0f; error %.2f/%.2f/%.2f %%; Hz per V %.1f/%.1f/%.1f\n', fr, fid, ...
    100*(fr./fid - 1), fr./vv);
[f, ax] = newFig(2, [1.2 1.0]);
plot(ax(1), s.t*1e3, s.y, 'Color', C('blue'));
xlim(ax(1), [1.6 4.4]); ylim(ax(1), [-2.9 0.4]); ylabel(ax(1), 'integrator (V)'); xlabel(ax(1), 'time (ms): V_{in} steps 0.5 \rightarrow 1.0 \rightarrow 2.0 V at 2 and 4 ms');
ttl(f, 'Q13.33  Voltage-to-frequency converter: 10 k\Omega, 10 nF, Schmitt reset at -2.5 V (~1 µs reset)');
bar(ax(2), vv, fr, 0.35, 'FaceColor', C('blue'), 'EdgeColor', 'none'); plot(ax(2), [0 2.2], [0 2.2]/(10e3*10e-9*2.5), ':', 'Color', C('gray'));
xlim(ax(2), [0 2.3]); ylim(ax(2), [0 10500]); ylabel(ax(2), 'output frequency (Hz)'); xlabel(ax(2), 'V_{in} (V)');
for j = 1:3, text(ax(2), vv(j), fr(j) + 450, sprintf('%.0f Hz (%+.2f %%)', fr(j), 100*(fr(j)/fid(j) - 1)), 'FontSize', 8, 'Color', C('blue'), 'HorizontalAlignment', 'center'); end
text(ax(2), 0.05, 9900, 'dotted: ideal 4000 Hz/V; the fixed reset time compresses the top end', 'FontSize', 8, 'Color', C('gray'));
footer(f, m); exportFig(f, cfg, 'q13_33');
end

% =========================================================================
%  Q13.34  Dielectric absorption in the integrating capacitor: X7R/polyester-like vs polypropylene
% =========================================================================
function q34(cfg)
m = newModel('q13_34_dielectric_absorption'); T1 = 20e-3; T = 80e-3; Vr = 2.0; Vin = 1.0;
% previous reading at -2 V for 20 ms (opposite polarity), then a normal conversion of 1.000 V from 30 ms
tu = [0 -1.6; 20e-3 -1.6; 20.0001e-3 0; 30e-3 0; 30.0001e-3 Vin; 30e-3 + T1 Vin; 30e-3 + T1 + 1e-7 -Vr; T -Vr];
daX = [2e6 1e-9; 20e6 0.5e-9];               % ~1.5 % absorption, time constants 2 ms and 10 ms
daP = [100e6 0.02e-9; 1e9 0.01e-9];           % ~0.03 %
integ(m, 'a', tu, 100e3, 100e-9, daX); integ(m, 'b', 'S2PS_ua:R1', 100e3, 100e-9, daP); integ(m, 'c', 'S2PS_ua:R1', 100e3, 100e-9, []);
add(m, 'Zr', lib('SW'), 'R_closed', '10', 'G_open', '1e-12'); add(m, 'Zs', lib('SW'), 'R_closed', '10', 'G_open', '1e-12'); add(m, 'Zt', lib('SW'), 'R_closed', '10', 'G_open', '1e-12');
w(m, 'Cia:L1', 'Zr:L1'); w(m, 'Zr:R2', 'Cia:R1'); w(m, 'Cib:L1', 'Zs:L1'); w(m, 'Zs:R2', 'Cib:R1'); w(m, 'Cic:L1', 'Zt:L1'); w(m, 'Zt:R2', 'Cic:R1');
drive(m, 'z', 'Zr:R1', [0 0; 20e-3 0; 20.0001e-3 1; 29.9e-3 1; 29.9001e-3 0; T 0], '1'); w(m, 'S2PS_z:R1', 'Zs:R1'); w(m, 'S2PS_z:R1', 'Zt:R1');
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); a = sig(o, 'oa'); b = sig(o, 'ob'); c = sig(o, 'oc');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t0 = 30e-3 + T1; r = @(s) Vr*(zero_after(s, t0 + 1e-4) - t0)/T1;
fprintf('reading of 1.000 V after a -1.6 V conversion: ideal C %.5f V, polypropylene-like %.5f V (%.2f mV), X7R-like %.5f V (%.2f mV)\n', ...
    r(c), r(b), 1e3*(r(b) - 1), r(a), 1e3*(r(a) - 1));
[f, axs] = newFig(2, [1.2 1.0]); ax = axs(1);
plot(axs(2), (a.t - t0)*1e3, 1e3*a.y, 'Color', C('red')); plot(axs(2), (b.t - t0)*1e3, 1e3*b.y, 'Color', C('green')); plot(axs(2), (c.t - t0)*1e3, 1e3*c.y, ':', 'Color', C('dark'), 'LineWidth', 1.2);
yline(axs(2), 0, '-', 'Color', C('gray')); xlim(axs(2), [9.7 10.2]); ylim(axs(2), [-30 30]); ylabel(axs(2), 'mV'); xlabel(axs(2), 'run-down time (ms): zoom on the zero crossing that ends the count');
text(axs(2), 9.72, 22, sprintf('lossy dielectric crosses %.0f µs early = %.1f mV error', 1e6*(1 - r(a))*T1/Vr, 1e3*(1 - r(a))), 'Color', C('red'), 'FontSize', 8);
plot(ax, a.t*1e3, a.y, 'Color', C('red')); plot(ax, b.t*1e3, b.y, 'Color', C('green')); plot(ax, c.t*1e3, c.y, ':', 'Color', C('dark'), 'LineWidth', 1.2);
xlim(ax, [0 65]); ylim(ax, [-2.4 3.6]); ylabel(ax, 'integrator output (V)'); xlabel(ax, 'time (ms): previous conversion of -1.6 V, cap reset 20-30 ms, then convert +1.000 V');
ttl(f, 'Q13.34  Dual-slope integrator: dielectric absorption remembers the previous reading');
legend(ax, {sprintf('lossy dielectric (\\approx1.5 %% DA): reads %.4f V', r(a)), sprintf('polypropylene (\\approx0.03 %% DA): reads %.4f V', r(b)), 'ideal capacitor: 1.0000 V'}, ...
    'Location', 'northeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q13_34');
end

% =========================================================================
%  Q13.35  Battery-temperature NTC read by RC timing (MCU comparator + timer), ratiometric to a 10 k reference
% =========================================================================
function q35(cfg)
m = newModel('q13_35_rc_timing_ntc'); T = 6e-3;
rv = [10e3 10e3 4.4e3]; nm = {'a', 'b', 'c'};   % a: reference 10 k, b: NTC at 25 C (10 k), c: NTC at 45 C (4.4 k)
vdd = [3.3 3.0];
for v = 1:2
    for j = 1:3
        s = sprintf('%s%d', nm{j}, v);
        add(m, ['V' s], lib('V'), 'v0', num2str(vdd(v))); w(m, ['V' s ':R1'], 'GND:L1');
        add(m, ['R' s], lib('R'), 'R', num2str(rv(j))); add(m, ['C' s], lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
        add(m, ['S' s], lib('SW'), 'R_closed', '0.1', 'G_open', '1e-12');
        w(m, ['V' s ':L1'], ['S' s ':L1']); w(m, ['S' s ':R2'], ['R' s ':L1']); w(m, ['R' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
        if v == 1 && j == 1, drive(m, 'g', ['S' s ':R1'], [0 0; 0.5e-3 0; 0.5001e-3 1; T 1], '1'); else, w(m, 'S2PS_g:R1', ['S' s ':R1']); end
        vMeas(m, ['v' s], ['C' s ':L1'], 'GND:L1');
    end
end
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m);
th = 0.5; tc = zeros(2, 3); S = cell(2, 3);
for v = 1:2
    for j = 1:3
        S{v, j} = sig(o, sprintf('v%s%d', nm{j}, v)); x = S{v, j};
        k = find(x.y > th*vdd(v), 1); tc(v, j) = interp1(x.y(k - 1:k), x.t(k - 1:k), th*vdd(v)) - 0.5e-3;
    end
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Rmeas = 10e3*tc(:, 2:3)./tc(:, 1);
fprintf('t to 50%% VDD (us): 3.3V: ref %.1f, 25C %.1f, 45C %.1f; 3.0V: ref %.1f, 25C %.1f, 45C %.1f; R = 10k*t/tref: %s; fixed 1.65 V threshold at 3.0 V gives 45C t %.1f us\n', ...
    1e6*tc(1, :), 1e6*tc(2, :), mat2str(Rmeas, 5), 1e6*(-4.4e3*100e-9*log(1 - 1.65/3.0)));
[f, ax] = newFig(1, 1.6); cols = {C('gray'), C('blue'), C('red')};
for j = 1:3, plot(ax, (S{1, j}.t - 0.5e-3)*1e3, S{1, j}.y, 'Color', cols{j}); plot(ax, (S{2, j}.t - 0.5e-3)*1e3, S{2, j}.y, '--', 'Color', cols{j}, 'LineWidth', 1.1, 'HandleVisibility', 'off'); end
yline(ax, 1.65, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); yline(ax, 1.5, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax, [-0.2 4]); ylim(ax, [-0.1 3.5]); ylabel(ax, 'capacitor voltage (V)'); xlabel(ax, 'time (ms) after the pin starts charging 100 nF (solid: VDD 3.3 V, dashed: 3.0 V)');
ttl(f, 'Q13.35  NTC read by RC timing (100 nF): time to 50 % VDD, NTC vs a 10 k\Omega reference');
legend(ax, {sprintf('10 k\\Omega reference: %.1f µs', 1e6*tc(1, 1)), sprintf('NTC 25 °C (10 k\\Omega): %.1f µs', 1e6*tc(1, 2)), sprintf('NTC 45 °C (4.4 k\\Omega): %.1f µs', 1e6*tc(1, 3))}, 'Location', 'southeast', 'Box', 'off');
mark(ax, 1e3*tc(2, 3), 1.5, sprintf('VDD 3.0 V: same times, R_{NTC} = 10 k \\times t/t_{ref} = %.0f \\Omega', Rmeas(2, 2)), 0.05, 0.25, C('red'));
footer(f, m); exportFig(f, cfg, 'q13_35');
end

% =========================================================================
%  Chapter-13 helper: first-order delta-sigma modulator.  Simscape: op-amp integrator (input R, feedback R
%  from a 1-bit DAC, C).  Simulink: clocked comparator (ZOH at f_s + Sign) with optional dither.
%  bit = 1 when the DAC feeds -V_ref; density of ones = (1 + V_in/V_ref)/2.
% =========================================================================
function ds1(m, tag, vin, fs, Vr, dith)
add(m, ['Ra' tag], lib('R'), 'R', '10e3'); add(m, ['Rb' tag], lib('R'), 'R', '10e3'); add(m, ['U' tag], OA());
add(m, ['Ci' tag], lib('C'), 'c', '1e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, ['Vd' tag], lib('CV')); w(m, ['Vd' tag ':R2'], 'GND:L1');
w(m, vin, ['Ra' tag ':L1']); w(m, ['Ra' tag ':R1'], ['U' tag ':L2']); w(m, ['Vd' tag ':L1'], ['Rb' tag ':L1']); w(m, ['Rb' tag ':R1'], ['U' tag ':L2']);
w(m, ['U' tag ':L1'], 'GND:L1'); w(m, ['U' tag ':L2'], ['Ci' tag ':L1']); w(m, ['Ci' tag ':R1'], ['U' tag ':R1']);
vMeas(m, ['o' tag], ['U' tag ':R1'], 'GND:L1');
add(m, ['TD' tag], 'simulink/Continuous/Transport Delay', 'DelayTime', '1e-9');
add(m, ['ZH' tag], 'simulink/Discrete/Zero-Order Hold', 'SampleTime', sprintf('%.12g', 1/fs));
add(m, ['SG' tag], 'simulink/Math Operations/Sign'); add(m, ['G' tag], 'simulink/Math Operations/Gain', 'Gain', sprintf('%.12g', Vr));
add(m, ['S2PSd' tag], 'nesl_utility/Simulink-PS Converter', 'Unit', 'V');
add_line(m, ['PS2S_o' tag '/1'], ['TD' tag '/1']); add_line(m, ['TD' tag '/1'], ['ZH' tag '/1']);
if dith > 0
    add(m, ['DN' tag], 'simulink/Sources/Uniform Random Number', 'Minimum', sprintf('%g', -dith), 'Maximum', sprintf('%g', dith), ...
        'Seed', '12345', 'SampleTime', sprintf('%.12g', 1/fs));
    add(m, ['SU' tag], 'simulink/Math Operations/Sum', 'Inputs', '++');
    add_line(m, ['ZH' tag '/1'], ['SU' tag '/1']); add_line(m, ['DN' tag '/1'], ['SU' tag '/2']); add_line(m, ['SU' tag '/1'], ['SG' tag '/1']);
else
    add_line(m, ['ZH' tag '/1'], ['SG' tag '/1']);
end
add_line(m, ['SG' tag '/1'], ['G' tag '/1']); add_line(m, ['G' tag '/1'], ['S2PSd' tag '/1']); w(m, ['S2PSd' tag ':R1'], ['Vd' tag ':R1']);
logSig(m, ['d' tag], ['G' tag '/1']);
end

function b = dsbits(o, tag, fs, T, Vr)
% bit stream: one value per clock, taken in the middle of each clock period (1 = DAC at -Vref)
s = sig(o, ['d' tag]); tk = ((0:round(T*fs) - 1)' + 0.5)/fs;
b = double(interp1(s.t, s.y, tk, 'previous') < -0.5*Vr);
end

function [F, P] = bitspec(b, fs)
% one-sided amplitude spectrum (Blackman-Harris window) of a +/-1 bit stream, dBFS
x = 2*b(:) - 1; n = numel(x); k = (0:n - 1)';
wdw = 0.35875 - 0.48829*cos(2*pi*k/n) + 0.14128*cos(4*pi*k/n) - 0.01168*cos(6*pi*k/n);
X = fft((x - mean(x)).*wdw); P = 20*log10(abs(X(1:n/2))/sum(wdw) + 1e-12); F = (0:n/2 - 1)'*fs/n;
end

% =========================================================================
%  Q13.36  First-order delta-sigma modulator: integrator, clocked comparator, 1-bit DAC; V_in = 0.3 V
% =========================================================================
function q36(cfg)
m = newModel('q13_36_ds_modulator'); fs = 1e6; T = 200e-6; Vr = 1;
add(m, 'Vs', lib('V'), 'v0', '0.3'); w(m, 'Vs:R1', 'GND:L1');
ds1(m, 'a', 'Vs:L1', fs, Vr, 0);
setSim(m, T, 'MaxStep', '2e-8');
o = sim(m); s = sig(o, 'oa'); d = sig(o, 'da');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
b = dsbits(o, 'a', fs, T, Vr); p = mean(b(21:end)); p20 = mean(b(21:40));
fprintf('density of ones %.4f (ideal %.4f) -> Vin = %.4f V; first 20 bits after start: %s; 20-bit average %.3f -> %.3f V\n', ...
    p, (1 + 0.3)/2, Vr*(2*p - 1), sprintf('%d', b(21:40)), p20, 2*p20 - 1);
[f, ax] = newFig(2, [1.1 1.0]);
plot(ax(1), s.t*1e6, s.y, 'Color', C('blue'));
xlim(ax(1), [20 60]); ylim(ax(1), [-0.12 0.12]); ylabel(ax(1), 'integrator (V)'); xlabel(ax(1), 'time (µs); clock 1 MHz');
ttl(f, 'Q13.36  First-order \Delta\Sigma modulator (V_{ref} = \pm1 V), V_{in} = 0.300 V: density of ones 0.65');
stairs(ax(2), d.t*1e6, -d.y, 'Color', C('red'));
xlim(ax(2), [20 60]); ylim(ax(2), [-1.4 1.6]); ylabel(ax(2), 'bit (1 = +1)'); xlabel(ax(2), 'time (µs)');
text(ax(2), 21, 1.35, sprintf('bits 21-40: %s  \\rightarrow  %d ones in 20 = %.2f  \\rightarrow  V_{in} \\approx %.2f V', sprintf('%d', b(21:40)), sum(b(21:40)), p20, 2*p20 - 1), ...
    'FontSize', 8, 'Color', C('red'));
text(ax(2), 21, -1.2, sprintf('over 180 µs: density %.4f \\rightarrow V_{in} = %.4f V', p, Vr*(2*p - 1)), 'FontSize', 8, 'Color', C('dark'));
footer(f, m); exportFig(f, cfg, 'q13_36');
end

% =========================================================================
%  Q13.37  Noise shaping: spectrum of the delta-sigma bit stream vs a plain 1-bit quantizer (1 kHz sine)
% =========================================================================
function q37(cfg)
m = newModel('q13_37_noise_shaping'); fs = 256e3; T = 16e-3; Vr = 1; f0 = 1017.3;
t = linspace(0, T, 160001)';
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [t 0.5*sin(2*pi*f0*t)], 'V');
ds1(m, 'a', 'Vs:L1', fs, Vr, 0);
vMeas(m, 'vin', 'Vs:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-7');
o = sim(m); vin = sig(o, 'vin');
b = dsbits(o, 'a', fs, T, Vr);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tk = ((0:numel(b) - 1)' + 0.5)/fs; bq = double(interp1(vin.t, vin.y, tk) > 0);          % plain 1-bit quantizer (no feedback)
[F, P1] = bitspec(b, fs); [~, P0] = bitspec(bq, fs);
band = F > 50 & F < 4e3 & abs(F - f0) > 150; sig_b = abs(F - f0) <= 150;
pw = @(P, z) 10*log10(sum(10.^(P(z)/10)));
snr_ds = pw(P1, sig_b) - pw(P1, band); snr_q = pw(P0, sig_b) - pw(P0, band);
lo = F > 1e3 & F < 3e3; hi = F > 30e3 & F < 60e3;
fprintf('in-band (0-4 kHz) SNR: delta-sigma %.1f dB, plain 1-bit %.1f dB; DS noise floor 1-3 kHz %.1f dB, 30-60 kHz %.1f dB\n', snr_ds, snr_q, ...
    mean(P1(lo & ~sig_b)), mean(P1(hi)));
[f, ax] = newFig(1, 1.6); bode_axes(ax);
plot(ax, F(2:end), P0(2:end), 'Color', [C('gray') 0.7], 'LineWidth', 0.8); plot(ax, F(2:end), P1(2:end), 'Color', C('blue'), 'LineWidth', 0.9);
xline(ax, 4e3, '--', 'Color', C('dark'), 'HandleVisibility', 'off');
xlim(ax, [100 128e3]); ylim(ax, [-150 0]); xlabel(ax, 'frequency (Hz)'); ylabel(ax, 'dBFS');
ttl(f, 'Q13.37  Bit-stream spectra, 1 kHz sine, f_s = 256 kHz: \Delta\Sigma vs a plain 1-bit quantizer');
legend(ax, {sprintf('plain 1-bit quantizer: SNR %.0f dB in 0-4 kHz', snr_q), sprintf('first-order \\Delta\\Sigma: SNR %.0f dB in 0-4 kHz', snr_ds)}, 'Location', 'southwest', 'Box', 'off');
text(ax, 4.3e3, -12, 'signal band edge 4 kHz (OSR = 32)', 'FontSize', 8, 'Color', C('dark'));
text(ax, 4.3e3, -142, '\Delta\Sigma: noise pushed out of the band (+20 dB/decade)', 'FontSize', 8, 'Color', C('blue'), 'BackgroundColor', 'w');
footer(f, m); exportFig(f, cfg, 'q13_37');
end

% =========================================================================
%  Q13.38  Idle tone: first-order modulator with a small DC input (10 mV of +/-1 V), without and with dither
% =========================================================================
function q38(cfg)
m = newModel('q13_38_idle_tone'); fs = 256e3; T = 32e-3; Vr = 1;
add(m, 'Vs', lib('V'), 'v0', '0.01'); w(m, 'Vs:R1', 'GND:L1');
ds1(m, 'a', 'Vs:L1', fs, Vr, 0); ds1(m, 'b', 'Vs:L1', fs, Vr, 0.3);
setSim(m, T, 'MaxStep', '4e-7');
o = sim(m); ba = dsbits(o, 'a', fs, T, Vr); bb = dsbits(o, 'b', fs, T, Vr);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[F, Pa] = bitspec(ba(1:8192), fs); [~, Pb] = bitspec(bb(1:8192), fs);
z = F > 300 & F < 20e3; [pk, k] = max(Pa(z)); Fz = F(z); fpk = Fz(k); [pkb, kb] = max(Pb(z));
fprintf('no dither: idle tone at %.0f Hz (expected %.0f Hz), %.1f dBFS; dither: max in-band line %.1f dBFS at %.0f Hz; mean in 0-20k: %.1f vs %.1f dB; density %.4f / %.4f\n', ...
    fpk, fs*0.01/2, pk, pkb, Fz(kb), mean(Pa(z)), mean(Pb(z)), mean(ba), mean(bb));
[f, ax] = newFig(1, 1.6);
plot(ax, F/1e3, Pa, 'Color', C('red'), 'LineWidth', 0.9); plot(ax, F/1e3, Pb, 'Color', C('green'), 'LineWidth', 0.9);
xlim(ax, [0 20]); ylim(ax, [-140 0]); xlabel(ax, 'frequency (kHz)'); ylabel(ax, 'dBFS');
ttl(f, 'Q13.38  First-order \Delta\Sigma, 10 mV DC input (\pm1 V ref, f_s 256 kHz): idle tone vs dither');
legend(ax, {'no dither', 'dither \pm0.3 V at the quantizer'}, 'Location', 'northeast', 'Box', 'off');
mark(ax, fpk/1e3, pk, sprintf('idle tone %.2f kHz at %.0f dBFS (= f_s \\times V_{in}/V_{ref})', fpk/1e3, pk), 0.05, 0.02, C('red'));
footer(f, m); exportFig(f, cfg, 'q13_38');
end

% =========================================================================
%  Q13.39  Coulomb counting with a delta-sigma ADC: sinc3 filter settling after a load-current step
% =========================================================================
function q39(cfg)
m = newModel('q13_39_sinc3_settling'); fs = 256e3; T = 12e-3; Vr = 1; N = 256;   % output rate 1 kHz
% shunt-amplifier output: 0.1 V (0.5 A) stepping to 0.5 V (2.5 A) at 5.3 ms
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [0 0.1; 5.3e-3 0.1; 5.30001e-3 0.5; T 0.5], 'V');
add(m, 'Rf', lib('R'), 'R', '100'); add(m, 'Cf', lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0.1');
w(m, 'Vs:L1', 'Rf:L1'); w(m, 'Rf:R1', 'Cf:L1'); w(m, 'Cf:R1', 'GND:L1');
ds1(m, 'a', 'Rf:R1', fs, Vr, 0);
setSim(m, T, 'MaxStep', '4e-7');
o = sim(m); b = dsbits(o, 'a', fs, T, Vr);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
x = 2*b - 1; h1 = ones(N, 1)/N; h3 = conv(conv(h1, h1), h1);         % sinc3 = three cascaded N-tap averages
y3 = filter(h3, 1, x); y1 = filter(h1, 1, x);
k = (N:N:numel(x))'; t3 = k/fs; v3 = y3(k); v1 = y1(k);
fprintf('sinc3 outputs (ms: V): %s\nsinc1: %s\n', mat2str([t3*1e3 v3]', 4), mat2str(v1', 4));
[f, ax] = newFig(1, 1.6);
stairs(ax, t3*1e3, v3, 'Color', C('blue')); stairs(ax, t3*1e3, v1, '--', 'Color', C('orange'), 'LineWidth', 1.1);
plot(ax, [0 5.3 5.3 12], [0.1 0.1 0.5 0.5], ':', 'Color', C('gray'));
for j = 1:numel(t3), plot(ax, t3(j)*1e3, v3(j), 'o', 'MarkerSize', 3.5, 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'HandleVisibility', 'off'); end
xlim(ax, [2 12]); ylim(ax, [0 0.6]); ylabel(ax, 'decimated output (V)'); xlabel(ax, 'time (ms); 1 kHz output rate (decimation 256)');
ttl(f, 'Q13.39  Shunt current 0.5 \rightarrow 2.5 A at 5.3 ms through a \Delta\Sigma ADC: sinc3 vs sinc1 filter settling');
legend(ax, {'sinc3 (three cascaded averages)', 'sinc1 (one average)', 'actual input'}, 'Location', 'northwest', 'Box', 'off');
j = find(t3 > 5.3e-3, 1);
mark(ax, t3(j + 1)*1e3, v3(j + 1), sprintf('partial readings: %.3f, %.3f V', v3(j), v3(j + 1)), 0.03, -0.25, C('blue'));
mark(ax, t3(j + 2)*1e3, v3(j + 2), sprintf('3rd output after the step: %.3f V', v3(j + 2)), 0.03, -0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q13_39');
end

% =========================================================================
%  Q13.40  Switched-capacitor delta-sigma input (5 pF at 1 MHz): input-filter resistor as a gain error
% =========================================================================
function q40(cfg)
m = newModel('q13_40_sc_input_filter'); T = 500e-6; fs = 1e6;
rs = [10e3 100 1e3]; cx = [10e-9 10e-9 1e-9]; nm = {'a', 'b', 'c'};
for j = 1:3
    s = nm{j};
    add(m, ['V' s], lib('V'), 'v0', '2.0'); w(m, ['V' s ':R1'], 'GND:L1');
    add(m, ['R' s], lib('R'), 'R', num2str(rs(j))); add(m, ['C' s], lib('C'), 'c', num2str(cx(j)), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '2.0');
    w(m, ['V' s ':L1'], ['R' s ':L1']); w(m, ['R' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    add(m, ['S' s], lib('SW'), 'R_closed', '200', 'G_open', '1e-12'); add(m, ['Cs' s], lib('C'), 'c', '5e-12', 'c_unit', 'F');
    add(m, ['Z' s], lib('SW'), 'R_closed', '200', 'G_open', '1e-12');
    w(m, ['R' s ':R1'], ['S' s ':L1']); w(m, ['S' s ':R2'], ['Cs' s ':L1']); w(m, ['Cs' s ':R1'], 'GND:L1');
    w(m, ['Cs' s ':L1'], ['Z' s ':L1']); w(m, ['Z' s ':R2'], 'GND:L1');
    if j == 1, drive(m, 'p1', ['S' s ':R1'], clk(1/fs, 0.45, T, 0, 2e-9), '1'); drive(m, 'p2', ['Z' s ':R1'], clk(1/fs, 0.45, T, 0.5/fs, 2e-9), '1');
    else, w(m, 'S2PS_p1:R1', ['S' s ':R1']); w(m, 'S2PS_p2:R1', ['Z' s ':R1']); end
    vMeas(m, ['v' s], ['R' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '5e-9');
o = sim(m); V = {sig(o, 'va'), sig(o, 'vb'), sig(o, 'vc')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
avg = zeros(1, 3);
for j = 1:3, z = V{j}.t > T - 20e-6; avg(j) = trapz(V{j}.t(z), V{j}.y(z))/(V{j}.t(find(z, 1, 'last')) - V{j}.t(find(z, 1))); end
Rin = 1/(5e-12*fs);
fprintf('average pin voltage: 10k+10n %.4f V (%.2f %%), 100R+10n %.5f V (%.3f %%), 1k+1n %.4f V (%.2f %%); R_in = 1/(C f) = %.0f k\n', ...
    avg(1), 100*(avg(1)/2 - 1), avg(2), 100*(avg(2)/2 - 1), avg(3), 100*(avg(3)/2 - 1), Rin/1e3);
[f, ax] = newFig(1, 1.6); cols = {C('red'), C('green'), C('orange')};
for j = 1:3, plot(ax, V{j}.t*1e6, 1e3*(V{j}.y - 2), 'Color', cols{j}, 'LineWidth', 1.2); end
xlim(ax, [0 500]); ylim(ax, [-120 10]); ylabel(ax, 'ADC pin - 2.000 V (mV)'); xlabel(ax, 'time (µs); the 5 pF input capacitor is charged and dumped every 1 µs');
ttl(f, 'Q13.40  Switched-capacitor \Delta\Sigma input (5 pF at 1 MHz \rightarrow R_{in} = 200 k\Omega): the input RC filter');
legend(ax, {sprintf('10 k\\Omega + 10 nF: settles %.0f mV low (%.1f %% gain error)', 1e3*(avg(1) - 2), 100*(avg(1)/2 - 1)), ...
    sprintf('100 \\Omega + 10 nF: %.2f mV low', 1e3*(avg(2) - 2)), sprintf('1 k\\Omega + 1 nF: %.1f mV low, larger spikes', 1e3*(avg(3) - 2))}, 'Location', 'southwest', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q13_40');
end

% =========================================================================
%  Q13.41  Sampling vs averaging ADC: 1 V + 10 mV rms wideband noise; S/H samples vs a 1 ms integrator
% =========================================================================
function q41(cfg)
m = newModel('q13_41_sampling_vs_averaging'); T = 20e-3; Ts = 1e-3;
rng(7); t = (0:0.5e-6:T)'; n = 0.0245*randn(size(t));            % noise before the 100 kHz filter
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [t 1 + n], 'V');
add(m, 'Rf', lib('R'), 'R', '100'); add(m, 'Cf', lib('C'), 'c', '15.9e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '1');
w(m, 'Vs:L1', 'Rf:L1'); w(m, 'Rf:R1', 'Cf:L1'); w(m, 'Cf:R1', 'GND:L1');                  % 100 kHz noise bandwidth
vMeas(m, 'vin', 'Rf:R1', 'GND:L1');
sh(m, 'a', 'Rf:R1', clk(Ts, 0.002, T, 0, 1e-8), 50, 100e-12);                            % sampling ADC: 2 us aperture
% averaging ADC: integrator R = 10k, C = 100 nF, reset 5 us at the end of each 1 ms window
add(m, 'Ri', lib('R'), 'R', '10e3'); add(m, 'U1', OA());
add(m, 'Ci', lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Rf:R1', 'Ri:L1'); w(m, 'Ri:R1', 'U1:L2'); w(m, 'U1:L1', 'GND:L1'); w(m, 'U1:L2', 'Ci:L1'); w(m, 'Ci:R1', 'U1:R1');
add(m, 'Zr', lib('SW'), 'R_closed', '10', 'G_open', '1e-12'); w(m, 'Ci:L1', 'Zr:L1'); w(m, 'Zr:R2', 'Ci:R1');
drive(m, 'z', 'Zr:R1', clk(Ts, 0.005, T, 0.995e-3, 1e-8), '1');
vMeas(m, 'oi', 'U1:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-7');
o = sim(m); vin = sig(o, 'vin'); h = sig(o, 'ha'); oi = sig(o, 'oi');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[~, va] = held(h, Ts, 0.002, 0, T);
tk = (2:19)'*Ts - 6e-6; vb = -interp1(oi.t, oi.y, tk)*(10e3*100e-9)/(Ts - 5e-6); va = va(2:end);
z = vin.t > 1e-3; nrms = std(vin.y(z));
fprintf('input noise %.2f mV rms; sampling ADC readings std %.2f mV; averaging (1 ms) std %.3f mV; theory %.3f mV\n', 1e3*nrms, 1e3*std(va), ...
    1e3*std(vb), 1e3*nrms/sqrt(2*100e3*1e-3*pi/2));
[f, ax] = newFig(2, [1.0 1.2]);
plot(ax(1), vin.t*1e3, vin.y, 'Color', [C('gray') 0.8], 'LineWidth', 0.5);
xlim(ax(1), [0 20]); ylim(ax(1), [0.94 1.06]); ylabel(ax(1), 'V_{in} (V)'); xlabel(ax(1), 'time (ms): 1.000 V + 10 mV rms noise, 100 kHz bandwidth');
ttl(f, 'Q13.41  Sampling vs integrating ADC on the same noisy 1.000 V input (one reading per ms)');
plot(ax(2), (1:numel(va))', 1e3*(va - mean(va)), 'o-', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 4);
plot(ax(2), (1:numel(vb))', 1e3*(vb - mean(vb)), 's-', 'Color', C('green'), 'MarkerFaceColor', C('green'), 'MarkerSize', 4);
xlim(ax(2), [0.5 19.5]); ylim(ax(2), [-30 30]); ylabel(ax(2), 'reading - its mean (mV)'); xlabel(ax(2), 'reading number');
legend(ax(2), {sprintf('sampling (2 µs aperture): %.1f mV rms', 1e3*std(va)), sprintf('integrating over 1 ms: %.2f mV rms', 1e3*std(vb))}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
footer(f, m); exportFig(f, cfg, 'q13_41');
end

% =========================================================================
%  Q13.42  Micropower bridge measurement: excitation switched on only for the conversion; filter settling vs energy
% =========================================================================
function q42(cfg)
m = newModel('q13_42_duty_cycled_bridge'); T = 15e-3; LSB = 3.3/2^16;
nm = {'a', 'b'}; cs = {'1e-6', '22e-9'};
for j = 1:2
    s = nm{j};
    add(m, ['Vb' s], lib('V'), 'v0', '3.3'); w(m, ['Vb' s ':R1'], 'GND:L1');
    add(m, ['Sx' s], lib('SW'), 'R_closed', '0.5', 'G_open', '1e-12');
    if j == 1, drive(m, 'ex', ['Sx' s ':R1'], [0 0; 1e-3 0; 1.0001e-3 1; T 1], '1'); else, w(m, 'S2PS_ex:R1', ['Sx' s ':R1']); end
    add(m, ['Ra' s], lib('R'), 'R', '350'); add(m, ['Rb' s], lib('R'), 'R', '350'); add(m, ['Rc' s], lib('R'), 'R', '350'); add(m, ['Rd' s], lib('R'), 'R', '348');
    iMeas(m, ['iex' s], ['Vb' s ':L1'], ['Sx' s ':L1']);
    w(m, ['Sx' s ':R2'], ['Ra' s ':L1']); w(m, ['Ra' s ':R1'], ['Rb' s ':L1']); w(m, ['Rb' s ':R1'], 'GND:L1');
    w(m, ['Sx' s ':R2'], ['Rc' s ':L1']); w(m, ['Rc' s ':R1'], ['Rd' s ':L1']); w(m, ['Rd' s ':R1'], 'GND:L1');
    add(m, ['Rp' s], lib('R'), 'R', '1e3'); add(m, ['Rn' s], lib('R'), 'R', '1e3'); add(m, ['Cd' s], lib('C'), 'c', cs{j}, 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['Cp' s], lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['Cn' s], lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, ['Ra' s ':R1'], ['Rp' s ':L1']); w(m, ['Rc' s ':R1'], ['Rn' s ':L1']); w(m, ['Rp' s ':R1'], ['Cd' s ':L1']); w(m, ['Cd' s ':R1'], ['Rn' s ':R1']);
    w(m, ['Rp' s ':R1'], ['Cp' s ':L1']); w(m, ['Cp' s ':R1'], 'GND:L1'); w(m, ['Rn' s ':R1'], ['Cn' s ':L1']); w(m, ['Cn' s ':R1'], 'GND:L1');
    vMeas(m, ['d' s], ['Rp' s ':R1'], ['Rn' s ':R1']);
end
setSim(m, T, 'MaxStep', '5e-6');
o = sim(m); da = sig(o, 'da'); db = sig(o, 'db'); ie = sig(o, 'iexa');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
vf = da.y(end); ts = @(s) s.t(find(abs(s.y - vf) > 0.5*LSB*2, 1, 'last')) - 1e-3;   % within 1 LSB of 16-bit, +/- 50 mV... (LSB of 3.3 V/65536)
tsa = ts(da); tsb = ts(db); I = mean(ie.y(ie.t > T - 1e-3));
fprintf('bridge output %.3f mV; excitation %.2f mA; settle to 1 LSB(16b) : 1uF %.2f ms, 22nF %.3f ms; energy per reading %.1f uJ vs %.1f uJ (+1 ms conversion)\n', ...
    1e3*vf, 1e3*I, 1e3*tsa, 1e3*tsb, 1e6*3.3*I*(tsa + 1e-3), 1e6*3.3*I*(tsb + 1e-3));
[f, ax] = newFig(1, 1.6);
plot(ax, (da.t - 1e-3)*1e3, 1e3*da.y, 'Color', C('red')); plot(ax, (db.t - 1e-3)*1e3, 1e3*db.y, 'Color', C('green'));
yline(ax, 1e3*vf, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax, [-0.5 14]); ylim(ax, [-0.5 1e3*vf*1.35]); ylabel(ax, 'bridge output at the ADC (mV)'); xlabel(ax, 'time (ms) after the excitation switch closes (350 \Omega bridge, 3.3 V)');
ttl(f, 'Q13.42  Duty-cycled bridge excitation (9.4 mA when on): filter settling sets the energy');
legend(ax, {sprintf('1 k\\Omega + 1 µF differential filter: settles in %.1f ms', 1e3*tsa), sprintf('1 k\\Omega + 22 nF: settles in %.2f ms', 1e3*tsb)}, 'Location', 'southeast', 'Box', 'off');
mark(ax, 1e3*tsb, 1e3*db.y(find(db.t > 1e-3 + tsb, 1)), sprintf('%.1f µJ per reading', 1e6*3.3*I*(tsb + 1e-3)), 0.05, -0.2, C('green'));
mark(ax, 1e3*tsa, 1e3*da.y(find(da.t > 1e-3 + tsa, 1)), sprintf('%.0f µJ per reading', 1e6*3.3*I*(tsa + 1e-3)), -0.05, -0.35, C('red'));
footer(f, m); exportFig(f, cfg, 'q13_42');
end

% =========================================================================
%  Q13.43  Remote sensor, 0.2 V DC + 0.5 V 50 Hz ground difference: single-ended vs differential (CMRR 80 dB)
% =========================================================================
function q43(cfg)
m = newModel('q13_43_ground_offset'); T = 60e-3; t = linspace(0, T, 6001)';
add(m, 'Vg', lib('CV')); drive(m, 'vg', 'Vg:R1', [t 0.2 + 0.5*sin(2*pi*50*t)], 'V');        % remote ground relative to DAQ ground
w(m, 'Vg:R2', 'GND:L1');
add(m, 'Vs', lib('V'), 'v0', '1.0'); w(m, 'Vs:R1', 'Vg:L1');                               % sensor sits on the remote ground
add(m, 'Rw1', lib('R'), 'R', '5'); add(m, 'Rw2', lib('R'), 'R', '5'); w(m, 'Vs:L1', 'Rw1:L1'); w(m, 'Vg:L1', 'Rw2:L1');
add(m, 'Rin', lib('R'), 'R', '1e6'); w(m, 'Rw1:R1', 'Rin:L1'); w(m, 'Rin:R1', 'GND:L1');
add(m, 'Rinn', lib('R'), 'R', '1e6'); w(m, 'Rw2:R1', 'Rinn:L1'); w(m, 'Rinn:R1', 'GND:L1');
vMeas(m, 'se', 'Rw1:R1', 'GND:L1');                                                       % single-ended: signal vs DAQ ground
% differential amplifier: G = 1, CMRR 80 dB modelled as a 1e-4 common-mode gain
add(m, 'Ed', lib('CV')); w(m, 'Ed:R2', 'GND:L1'); vMeas(m, 'dp', 'Rw1:R1', 'GND:L1'); vMeas(m, 'dn', 'Rw2:R1', 'GND:L1');
add(m, 'Sub', 'simulink/Math Operations/Sum', 'Inputs', '+-'); add(m, 'Add', 'simulink/Math Operations/Sum', 'Inputs', '++');
add(m, 'Cm', 'simulink/Math Operations/Sum', 'Inputs', '++'); add(m, 'Gcm', 'simulink/Math Operations/Gain', 'Gain', '0.5e-4');
add_line(m, 'PS2S_dp/1', 'Sub/1'); add_line(m, 'PS2S_dn/1', 'Sub/2'); add_line(m, 'PS2S_dp/1', 'Cm/1'); add_line(m, 'PS2S_dn/1', 'Cm/2');
add_line(m, 'Cm/1', 'Gcm/1'); add_line(m, 'Sub/1', 'Add/1'); add_line(m, 'Gcm/1', 'Add/2');
add(m, 'S2PSe', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V'); add_line(m, 'Add/1', 'S2PSe/1'); w(m, 'S2PSe:R1', 'Ed:R1');
vMeas(m, 'df', 'Ed:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-5');
o = sim(m); se = sig(o, 'se'); df = sig(o, 'df');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = se.t > 20e-3;
fprintf('single-ended: %.3f..%.3f V (mean %.3f); differential: %.5f..%.5f V (error %.2f mV p-p, %.2f mV mean)\n', min(se.y(z)), max(se.y(z)), mean(se.y(z)), ...
    min(df.y(z)), max(df.y(z)), 1e3*(max(df.y(z)) - min(df.y(z))), 1e3*(mean(df.y(z)) - 1));
[f, ax] = newFig(1, 1.6);
plot(ax, se.t*1e3, se.y, 'Color', C('red')); plot(ax, df.t*1e3, df.y, 'Color', C('green'));
yline(ax, 1, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax, [0 60]); ylim(ax, [0.4 2.0]); ylabel(ax, 'DAQ reading (V)'); xlabel(ax, 'time (ms): sensor 1.000 V; its ground is 0.2 V DC + 0.5 V pk 50 Hz away from the DAQ ground');
ttl(f, 'Q13.43  Remote sensor read single-ended vs differentially (CMRR 80 dB)');
legend(ax, {sprintf('single-ended: %.2f-%.2f V', min(se.y(z)), max(se.y(z))), sprintf('differential: %.4f V \\pm%.2f mV', mean(df.y(z)), 0.5e3*(max(df.y(z)) - min(df.y(z))))}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
footer(f, m); exportFig(f, cfg, 'q13_43');
end

% =========================================================================
%  Q13.44  Open DAQ channel: a floating input "reads" its neighbour through the sample capacitor
% =========================================================================
function q44(cfg)
m = newModel('q13_44_floating_channel'); T = 20e-3; LSB = 3.3/4096;
t = linspace(0, T, 4001)';
add(m, 'V1', lib('CV')); w(m, 'V1:R2', 'GND:L1'); drive(m, 'v1', 'V1:R1', [t 1.65 + 1.2*sin(2*pi*100*t)], 'V');
add(m, 'R1', lib('R'), 'R', '1e3'); w(m, 'V1:L1', 'R1:L1');
add(m, 'Cp2', lib('C'), 'c', '10e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '1.65');     % open channel: only pin capacitance
add(m, 'Rl2', lib('R'), 'R', '1e9'); w(m, 'Cp2:R1', 'GND:L1'); w(m, 'Cp2:L1', 'Rl2:L1'); w(m, 'Rl2:R1', 'GND:L1');
add(m, 'M1', lib('SW'), 'R_closed', '1e3', 'G_open', '1e-12'); add(m, 'M2', lib('SW'), 'R_closed', '1e3', 'G_open', '1e-12');
add(m, 'Ch', lib('C'), 'c', '15e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '1.65');
w(m, 'R1:R1', 'M1:L1'); w(m, 'Cp2:L1', 'M2:L1'); w(m, 'M1:R2', 'Ch:L1'); w(m, 'M2:R2', 'Ch:L1'); w(m, 'Ch:R1', 'GND:L1');
Ts = 0.5e-3; drive(m, 'm1', 'M1:R1', clk(Ts, 0.02, T, 0, 1e-8), '1'); drive(m, 'm2', 'M2:R1', clk(Ts, 0.02, T, 0.25e-3, 1e-8), '1');
vMeas(m, 'v2', 'Cp2:L1', 'GND:L1'); vMeas(m, 'vin', 'R1:L1', 'GND:L1'); vMeas(m, 'h', 'Ch:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m); v2 = sig(o, 'v2'); vin = sig(o, 'vin'); h = sig(o, 'h');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tk2 = (0:Ts:T - Ts)' + 0.25e-3 + 0.01e-3 - 1e-8; r2 = interp1(h.t, h.y, tk2); r1 = interp1(vin.t, vin.y, tk2 - 0.25e-3);
c = corrcoef(r1, r2);
fprintf('open channel reads %.2f..%.2f V; correlation with channel 1 %.3f; ratio of swings %.2f\n', min(r2), max(r2), c(1, 2), (max(r2) - min(r2))/(max(r1) - min(r1)));
[f, ax] = newFig(1, 1.6);
plot(ax, vin.t*1e3, vin.y, 'Color', C('blue')); plot(ax, tk2*1e3, r2, 'o-', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 3.5);
xlim(ax, [0 20]); ylim(ax, [0 3.6]); ylabel(ax, 'V'); xlabel(ax, 'time (ms): channel 1 = 100 Hz signal, channel 2 = nothing connected; alternate conversions at 2 kS/s each');
ttl(f, 'Q13.44  An unconnected DAQ channel (10 pF pin, 15 pF sample cap) "measures" its neighbour');
legend(ax, {'channel 1 input', sprintf('readings of the OPEN channel 2 (correlation %.2f)', c(1, 2))}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
footer(f, m); exportFig(f, cfg, 'q13_44');
end

% =========================================================================
%  Q13.45  Power measurement: V and I sampled simultaneously vs through a mux (50 us skew), PF 0.5 load
% =========================================================================
function q45(cfg)
m = newModel('q13_45_mux_skew_power'); T = 0.1;
mains_src(m, T);
add(m, 'Rl', lib('R'), 'R', '20'); add(m, 'Ll', lib('L'), 'l', '0.11', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
iMeas(m, 'i', 'Vs:L1', 'Rl:L1'); w(m, 'Rl:R1', 'Ll:L1'); w(m, 'Ll:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-5');
o = sim(m); v = sig(o, 'v'); i = sig(o, 'i');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fs = 3200; tk = (0.06:1/fs:0.1 - 1/fs)';                % 64 samples per cycle, two whole cycles
vk = interp1(v.t, v.y, tk); ia = interp1(i.t, i.y, tk); ib = interp1(i.t, i.y, tk + 50e-6);
Pa = mean(vk.*ia); Pb = mean(vk.*ib); [~, ~, P0, S0, pf] = acpower(v, i, 0.06, 0.1);
fprintf('true P %.1f W (PF %.3f, S %.1f VA); simultaneous %.1f W (%.2f %%); 50 us skew %.1f W (%.2f %%)\n', P0, pf, S0, Pa, 100*(Pa/P0 - 1), Pb, 100*(Pb/P0 - 1));
[f, ax] = newFig(1, 1.6);
yyaxis(ax, 'left'); plot(ax, (v.t - 0.06)*1e3, v.y, '-', 'Color', C('blue')); ylabel(ax, 'V'); ylim(ax, [-400 400]); ax.YColor = C('blue');
yyaxis(ax, 'right'); plot(ax, (i.t - 0.06)*1e3, i.y, '-', 'Color', C('red')); plot(ax, (tk - 0.06)*1e3, ia, '.', 'Color', C('red'), 'MarkerSize', 7);
plot(ax, (tk - 0.06)*1e3, ib, '.', 'Color', C('orange'), 'MarkerSize', 7); ylabel(ax, 'A'); ylim(ax, [-12 12]); ax.YColor = C('red');
xlim(ax, [0 20]); xlabel(ax, 'time (ms): one mains cycle; dots = current samples (64 per cycle)');
ttl(f, 'Q13.45  230 V into 20 \Omega + 110 mH (PF 0.5): power from simultaneous vs 50 µs-skewed V/I samples');
text(ax, 0.5, 10.5, sprintf('true P = %.1f W;  simultaneous: %.1f W (%+.2f %%);  mux skew 50 µs: %.1f W (%+.1f %%)', P0, Pa, 100*(Pa/P0 - 1), Pb, 100*(Pb/P0 - 1)), ...
    'FontSize', 8, 'Color', C('dark'), 'BackgroundColor', 'w');
footer(f, m); exportFig(f, cfg, 'q13_45');
end

% =========================================================================
%  Chapter-13 helper: charge-pump PLL.  Simscape: charge pump (controlled current source), loop filter
%  (R + C1 to ground, C2 in parallel), optional leakage and clamp.  Simulink: reference phase (from a
%  frequency table), VCO phase (f0 + Kv*Vc, optionally limited), divide-by-N, phase-frequency detector
%  I_cp = Icp * sign(floor(phi_ref) - floor(phi_vco/N)) (cycles).
% =========================================================================
function pll(m, tag, fref_tu, N, Kv, f0, Icp, R, C1, C2, vc0, opt)
if nargin < 12, opt = struct(); end
add(m, ['Rz' tag], lib('R'), 'R', num2str(max(R, 1e-3)));
add(m, ['C1' tag], lib('C'), 'c', num2str(C1), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', num2str(vc0));
add(m, ['C2' tag], lib('C'), 'c', num2str(C2), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', num2str(vc0));
nd = ['C2' tag ':L1'];
add(m, ['Icp' tag], lib('CI')); w(m, ['Icp' tag ':L1'], nd); w(m, ['Icp' tag ':R2'], 'GND:L1');
w(m, nd, ['Rz' tag ':L1']); w(m, ['Rz' tag ':R1'], ['C1' tag ':L1']); w(m, ['C1' tag ':R1'], 'GND:L1'); w(m, ['C2' tag ':R1'], 'GND:L1');
if isfield(opt, 'leak') && opt.leak > 0
    add(m, ['Rlk' tag], lib('R'), 'R', num2str(opt.leak)); w(m, nd, ['Rlk' tag ':L1']); w(m, ['Rlk' tag ':R1'], 'GND:L1');
end
if isfield(opt, 'clamp')
    add(m, ['Dc' tag], lib('D'), 'Vf', '0.4', 'Ron', '1', 'Goff', '1e-9'); add(m, ['Vcl' tag], lib('V'), 'v0', num2str(opt.clamp - 0.4));
    w(m, nd, ['Dc' tag ':L1']); w(m, ['Dc' tag ':R1'], ['Vcl' tag ':L1']); w(m, ['Vcl' tag ':R1'], 'GND:L1');
end
vMeas(m, ['vc' tag], nd, 'GND:L1');
% reference phase (cycles) = integral of f_ref
hws = get_param(m, 'ModelWorkspace'); assignin(hws, ['u_fr' tag], fref_tu);
add(m, ['FWr' tag], 'simulink/Sources/From Workspace', 'VariableName', ['u_fr' tag], 'Interpolate', 'on', 'OutputAfterFinalValue', 'Holding final value');
add(m, ['Ir' tag], 'simulink/Continuous/Integrator'); add_line(m, ['FWr' tag '/1'], ['Ir' tag '/1']);
% VCO: f = f0 + Kv*Vc (limited), phase in cycles, divided by N
add(m, ['Kv' tag], 'simulink/Math Operations/Gain', 'Gain', num2str(Kv)); add(m, ['F0' tag], 'simulink/Math Operations/Bias', 'Bias', num2str(f0));
lo = 0; hi = 1e12; if isfield(opt, 'frange'), lo = opt.frange(1); hi = opt.frange(2); end
add(m, ['Lim' tag], 'simulink/Discontinuities/Saturation', 'UpperLimit', num2str(hi), 'LowerLimit', num2str(lo));
add(m, ['Iv' tag], 'simulink/Continuous/Integrator'); add(m, ['Dv' tag], 'simulink/Math Operations/Gain', 'Gain', sprintf('1/%g', N));
add_line(m, ['PS2S_vc' tag '/1'], ['Kv' tag '/1']); add_line(m, ['Kv' tag '/1'], ['F0' tag '/1']); add_line(m, ['F0' tag '/1'], ['Lim' tag '/1']);
add_line(m, ['Lim' tag '/1'], ['Iv' tag '/1']); add_line(m, ['Iv' tag '/1'], ['Dv' tag '/1']);
logSig(m, ['f' tag], ['Lim' tag '/1']);
% PFD + charge pump
add(m, ['Flr' tag], 'simulink/Math Operations/Rounding Function', 'Operator', 'floor');
add(m, ['Flv' tag], 'simulink/Math Operations/Rounding Function', 'Operator', 'floor');
add(m, ['Df' tag], 'simulink/Math Operations/Sum', 'Inputs', '+-'); add(m, ['Sg' tag], 'simulink/Math Operations/Sign');
add(m, ['Gi' tag], 'simulink/Math Operations/Gain', 'Gain', num2str(Icp)); add(m, ['S2PSi' tag], 'nesl_utility/Simulink-PS Converter', 'Unit', 'A');
add_line(m, ['Ir' tag '/1'], ['Flr' tag '/1']); add_line(m, ['Dv' tag '/1'], ['Flv' tag '/1']);
add_line(m, ['Flr' tag '/1'], ['Df' tag '/1']); add_line(m, ['Flv' tag '/1'], ['Df' tag '/2']);
add_line(m, ['Df' tag '/1'], ['Sg' tag '/1']); add_line(m, ['Sg' tag '/1'], ['Gi' tag '/1']); add_line(m, ['Gi' tag '/1'], ['S2PSi' tag '/1']);
w(m, ['S2PSi' tag ':R1'], ['Icp' tag ':R1']);
logSig(m, ['pe' tag], ['Df' tag '/1']);
add(m, ['Ph' tag], 'simulink/Math Operations/Sum', 'Inputs', '+-'); add_line(m, ['Ir' tag '/1'], ['Ph' tag '/1']); add_line(m, ['Dv' tag '/1'], ['Ph' tag '/2']);
logSig(m, ['ph' tag], ['Ph' tag '/1']);
end

% =========================================================================
%  Q13.46  PLL frequency multiplier x10: 10 kHz reference -> 100 kHz, lock transient
% =========================================================================
function q46(cfg)
m = newModel('q13_46_pll_multiplier'); T = 10e-3;
pll(m, '1', [0 10e3; T 10e3], 10, 20e3, 60e3, 100e-6, 10e3, 100e-9, 10e-9, 0);
setSim(m, T, 'MaxStep', '5e-7');
o = sim(m); vc = sig(o, 'vc1'); fv = sig(o, 'f1'); ph = sig(o, 'ph1');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
k = find(abs(fv.y - 100e3) > 100, 1, 'last'); tl = fv.t(k);
fprintf('free-running 60 kHz -> %.1f Hz final; Vc final %.4f V (ideal 2.000); f within 100 Hz after %.2f ms; peak f %.0f Hz; final phase error %.4f cycles\n', ...
    mean(fv.y(fv.t > 9e-3)), mean(vc.y(vc.t > 9e-3)), 1e3*tl, max(fv.y), mean(ph.y(ph.t > 9e-3)));
[f, ax] = newFig(2, [1.2 1.0]);
plot(ax(1), fv.t*1e3, fv.y/1e3, 'Color', C('blue')); yline(ax(1), 100, ':', 'Color', C('gray'));
xlim(ax(1), [0 10]); ylim(ax(1), [55 125]); ylabel(ax(1), 'VCO frequency (kHz)'); xlabel(ax(1), 'time (ms)');
ttl(f, 'Q13.46  Charge-pump PLL, f_{ref} = 10 kHz, N = 10: the VCO locks to 100 kHz');
mark(ax(1), 1e3*tl, fv.y(k)/1e3, sprintf('within 100 Hz of 100 kHz after %.1f ms', 1e3*tl), 0.05, -0.3, C('blue'));
plot(ax(2), vc.t*1e3, vc.y, 'Color', C('red'));
xlim(ax(2), [0 10]); ylim(ax(2), [-0.2 3.2]); ylabel(ax(2), 'V_c (V)'); xlabel(ax(2), 'time (ms); VCO 60 kHz + 20 kHz/V, I_{cp} 100 µA, 10 k\Omega + 100 nF, 10 nF');
mark(ax(2), 8, mean(vc.y(vc.t > 9e-3)), sprintf('settles at %.3f V = (100 - 60) kHz / 20 kHz/V', mean(vc.y(vc.t > 9e-3))), -0.05, -0.3, C('red'));
footer(f, m); exportFig(f, cfg, 'q13_46');
end

% =========================================================================
%  Q13.47  Loop-filter zero: R = 0, 3.3 k, 10 k (C1 = 100 nF) in the x10 PLL
% =========================================================================
function q47(cfg)
T = 15e-3; rr = [0 3.3e3 10e3]; F = cell(1, 3); names = {'q13_47_pll_damping_R0', 'q13_47_pll_damping_R3k3', 'q13_47_pll_damping'};
for j = 1:3
    m = newModel(names{j});
    pll(m, '1', [0 10e3; T 10e3], 10, 20e3, 90e3, 100e-6, rr(j), 100e-9, 1e-9, 0.5);
    setSim(m, T, 'MaxStep', '5e-7');
    o = sim(m); F{j} = sig(o, 'f1');
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
pk = zeros(1, 3); ts = pk; late = pk;
for j = 1:3
    s = F{j}; pk(j) = max(s.y); z = s.t > T - 3e-3; late(j) = max(s.y(z)) - min(s.y(z));
    k = find(abs(s.y - 100e3) > 200, 1, 'last'); ts(j) = s.t(k);
end
fprintf('peak f: %s Hz; settle to 200 Hz: %s ms; late p-p: %s Hz\n', mat2str(round(pk)), mat2str(1e3*ts, 3), mat2str(round(late)));
[f, ax] = newFig(1, 1.6); cols = {C('red'), C('orange'), C('green')};
for j = 1:3, plot(ax, F{j}.t*1e3, F{j}.y/1e3, 'Color', cols{j}, 'LineWidth', 1.3); end
yline(ax, 100, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax, [0 15]); ylim(ax, [85 125]); ylabel(ax, 'VCO frequency (kHz)'); xlabel(ax, 'time (ms): VCO starts at 90 kHz, target 100 kHz (I_{cp} 100 µA, C1 100 nF, C2 1 nF)');
ttl(f, 'Q13.47  PLL loop-filter zero: no resistor, 3.3 k\Omega (\zeta \approx 0.23), 10 k\Omega (\zeta \approx 0.7)');
legend(ax, {sprintf('R = 0: never settles (%.1f kHz p-p at the end)', late(1)/1e3), sprintf('R = 3.3 k\\Omega: rings, settles in %.1f ms', 1e3*ts(2)), ...
    sprintf('R = 10 k\\Omega: settles in %.1f ms', 1e3*ts(3))}, 'Location', 'northeast', 'Box', 'off');
footer(f, 'q13_47_pll_damping'); exportFig(f, cfg, 'q13_47');
end

% =========================================================================
%  Q13.48  Reference spur: 100 nA leakage on the loop-filter node, C2 = 0.1 nF vs 10 nF
% =========================================================================
function q48(cfg)
m = newModel('q13_48_pll_reference_spur'); T = 12e-3; c2 = [0.1e-9 10e-9];
for j = 1:2
    o_ = struct('leak', 20e6);
    pll(m, num2str(j), [0 10e3; T 10e3], 10, 20e3, 60e3, 100e-6, 10e3, 100e-9, c2(j), 2.0, o_);
end
setSim(m, T, 'MaxStep', '2e-7');
o = sim(m); v1 = sig(o, 'vc1'); v2 = sig(o, 'vc2'); f1 = sig(o, 'f1'); f2 = sig(o, 'f2'); p1 = sig(o, 'ph1');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z1 = v1.t > T - 1e-3; z2 = v2.t > T - 1e-3;
r1 = max(v1.y(z1)) - min(v1.y(z1)); r2 = max(v2.y(z2)) - min(v2.y(z2));
d1 = max(f1.y(f1.t > T - 1e-3)) - min(f1.y(f1.t > T - 1e-3)); d2 = max(f2.y(f2.t > T - 1e-3)) - min(f2.y(f2.t > T - 1e-3));
pe = mean(p1.y(p1.t > T - 1e-3));
fprintf('Vc ripple p-p: C2 0.1n %.2f mV, 10n %.3f mV; VCO dev p-p %.1f / %.2f Hz; static phase error %.4f cycles (%.2f deg, theory %.2f deg); spur beta %.4f / %.5f\n', ...
    1e3*r1, 1e3*r2, d1, d2, pe, 360*pe, 360*(2/20e6)/100e-6, d1/2/10e3, d2/2/10e3);
[f, ax] = newFig(1, 1.6);
plot(ax, (v1.t - (T - 0.3e-3))*1e6, 1e3*(v1.y - mean(v1.y(z1))), 'Color', C('red'));
plot(ax, (v2.t - (T - 0.3e-3))*1e6, 1e3*(v2.y - mean(v2.y(z2))), 'Color', C('green'));
xlim(ax, [0 300]); ylim(ax, [-20 180]); ylabel(ax, 'V_c ripple (mV)'); xlabel(ax, 'time (µs) in lock; f_{ref} = 10 kHz, 100 nA leakage on the loop-filter node');
ttl(f, 'Q13.48  Charge-pump PLL in lock: leakage forces a correction pulse every reference cycle');
legend(ax, {sprintf('C2 = 0.1 nF: %.1f mV p-p \\rightarrow VCO swings %.0f Hz p-p', 1e3*r1, d1), sprintf('C2 = 10 nF: %.2f mV p-p \\rightarrow %.1f Hz p-p', 1e3*r2, d2)}, ...
    'Location', 'northeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q13_48');
end

% =========================================================================
%  Q13.49  Lock range: VCO limited to 60-140 kHz; N = 10 locks, N = 15 (150 kHz) cannot
% =========================================================================
function q49(cfg)
m = newModel('q13_49_pll_lock_range'); T = 12e-3; nn = [10 15];
for j = 1:2
    o_ = struct('frange', [60e3 140e3], 'clamp', 5);
    pll(m, num2str(j), [0 10e3; T 10e3], nn(j), 20e3, 60e3, 100e-6, 10e3, 100e-9, 10e-9, 0, o_);
end
setSim(m, T, 'MaxStep', '5e-7');
o = sim(m); f1 = sig(o, 'f1'); f2 = sig(o, 'f2'); v2 = sig(o, 'vc2'); p2 = sig(o, 'ph2');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('N=10 final %.1f Hz; N=15 final %.1f Hz (target 150000), Vc %.2f V, phase error after 12 ms %.1f cycles (slipping %.0f cycles/s)\n', ...
    mean(f1.y(f1.t > 11e-3)), mean(f2.y(f2.t > 11e-3)), v2.y(end), p2.y(end), (p2.y(end) - interp1(p2.t, p2.y, 6e-3))/6e-3);
[f, ax] = newFig(2, [1.2 1.0]);
plot(ax(1), f1.t*1e3, f1.y/1e3, 'Color', C('green')); plot(ax(1), f2.t*1e3, f2.y/1e3, 'Color', C('red'));
yline(ax(1), 150, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); yline(ax(1), 140, '--', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(1), 0.3, 145, 'VCO maximum 140 kHz', 'Color', C('gray'), 'FontSize', 8);
xlim(ax(1), [0 12]); ylim(ax(1), [55 160]); ylabel(ax(1), 'VCO frequency (kHz)'); xlabel(ax(1), 'time (ms)');
legend(ax(1), {'N = 10: locks at 100 kHz', 'N = 15: needs 150 kHz, stuck at 140 kHz'}, 'Location', 'southeast', 'Box', 'off');
ttl(f, 'Q13.49  PLL lock range: VCO limited to 60-140 kHz, 10 kHz reference, N = 10 vs N = 15');
plot(ax(2), v2.t*1e3, v2.y, 'Color', C('red'));
xlim(ax(2), [0 12]); ylim(ax(2), [-0.3 5.6]); ylabel(ax(2), 'V_c, N = 15 (V)'); xlabel(ax(2), 'time (ms): the charge pump drives V_c into its 5 V clamp; the PFD never stops pumping');
footer(f, m); exportFig(f, cfg, 'q13_49');
end

% =========================================================================
%  Q13.50  Mains-locked sampling clock (64 x f_line): the line steps 50.0 -> 50.5 Hz at 1 s
% =========================================================================
function q50(cfg)
m = newModel('q13_50_pll_mains_sampling'); T = 3;
pll(m, '1', [0 50; 1 50; 1.001 50.5; T 50.5], 64, 1000, 2800, 10e-6, 112e3, 1e-6, 0.1e-6, 0.4);
setSim(m, T, 'MaxStep', '2e-5');
o = sim(m); fv = sig(o, 'f1'); ph = sig(o, 'ph1');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
k = find(abs(fv.y - 64*50.5) > 3.2 & fv.t > 1, 1, 'last');
fprintf('before step %.2f Hz (64x50 = 3200); after %.2f Hz (3232); within 0.1 %% after %.3f s; peak phase error %.3f line cycles = %.1f deg\n', ...
    mean(fv.y(fv.t > 0.8 & fv.t < 1)), mean(fv.y(fv.t > 2.5)), fv.t(k) - 1, max(abs(ph.y(ph.t > 1))), 360*max(abs(ph.y(ph.t > 1))));
[f, ax] = newFig(2, [1.2 1.0]);
plot(ax(1), fv.t, fv.y, 'Color', C('blue')); plot(ax(1), [0 1 1 T], 64*[50 50 50.5 50.5], ':', 'Color', C('gray'));
xlim(ax(1), [0.5 3]); ylim(ax(1), [3180 3260]); ylabel(ax(1), 'sample clock (Hz)'); xlabel(ax(1), 'time (s)');
legend(ax(1), {'PLL output (64 \times f_{line})', '64 \times f_{line}'}, 'Location', 'southeast', 'Box', 'off');
ttl(f, 'Q13.50  Mains-locked sampling clock (N = 64): line steps 50.0 \rightarrow 50.5 Hz at 1 s');
mark(ax(1), fv.t(k), fv.y(k), sprintf('tracks to within 0.1 %% in %.2f s', fv.t(k) - 1), 0.05, -0.3, C('blue'));
plot(ax(2), ph.t, 360*ph.y, 'Color', C('red'));
xlim(ax(2), [0.5 3]); ylabel(ax(2), 'phase error (deg of line)'); xlabel(ax(2), 'time (s): loop bandwidth about 2 Hz, so cycle-to-cycle line noise is ignored');
footer(f, m); exportFig(f, cfg, 'q13_50');
end

% =========================================================================
%  Chapter-13 helpers: LFSR (Fibonacci, taps given as exponents of the feedback polynomial)
% =========================================================================
function b = lfsr(nbits, taps, n)
r = ones(1, nbits); b = zeros(n, 1);
for k = 1:n
    b(k) = r(end); fb = mod(sum(r(taps)), 2); r = [fb r(1:end - 1)];
end
end

function tu = chips(b, Tc, V, tr)
b = b(:); k = (0:numel(b) - 1)'; prev = [b(1); b(1:end - 1)];
tt = [k*Tc, k*Tc + tr]'; uu = [V*prev, V*b]'; tu = [tt(:) uu(:)];
end

% =========================================================================
%  Q13.51  7-bit maximal-length LFSR (x^7 + x^6 + 1): a 127-chip sequence on a 3.3 V output, and its autocorrelation
% =========================================================================
function q51(cfg)
m = newModel('q13_51_lfsr7'); Tc = 1e-6; n = 2*127 + 20; T = n*Tc;
b = lfsr(7, [7 6], n);
add(m, 'Vd', lib('CV')); w(m, 'Vd:R2', 'GND:L1'); drive(m, 'd', 'Vd:R1', chips(b, Tc, 3.3, 5e-9), 'V');
add(m, 'Ro', lib('R'), 'R', '50'); add(m, 'Cl', lib('C'), 'c', '20e-12', 'c_unit', 'F');
w(m, 'Vd:L1', 'Ro:L1'); w(m, 'Ro:R1', 'Cl:L1'); w(m, 'Cl:R1', 'GND:L1');
vMeas(m, 'v', 'Ro:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-8');
o = sim(m); v = sig(o, 'v');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tk = ((0:n - 1)' + 0.5)*Tc; bk = double(interp1(v.t, v.y, tk) > 1.65);
x = 2*bk(1:254) - 1; R = zeros(1, 254);
for L = 0:253, R(L + 1) = sum(x.*circshift(x, -L))/254; end
per = find(all(reshape(bk(1:254), 127, 2) == bk(1:127), 2) == 0);
fprintf('ones in one period %d of 127; sequence repeats after 127 chips: %d; autocorr at 0 = %.3f, off-peak = %.4f (ideal -1/127 = %.4f), peak at %d\n', ...
    sum(bk(1:127)), isempty(per), R(1), mean(R(2:126)), -1/127, find(R(2:end) > 0.9, 1));
[f, ax] = newFig(2, [1.1 1.1]);
plot(ax(1), v.t*1e6, v.y, 'Color', C('blue'));
xlim(ax(1), [0 40]); ylim(ax(1), [-0.4 3.8]); ylabel(ax(1), 'output (V)'); xlabel(ax(1), 'time (µs): first 40 chips at 1 Mchip/s (50 \Omega, 20 pF load)');
ttl(f, 'Q13.51  7-bit LFSR, feedback x^7 + x^6 + 1: a 127-chip maximal-length sequence');
text(ax(1), 0.5, 3.6, sprintf('bits: %s ...', sprintf('%d', bk(1:40))), 'FontSize', 7.5, 'Color', C('blue'));
stem(ax(2), 0:253, R, 'filled', 'MarkerSize', 2, 'Color', C('red'), 'LineWidth', 0.6);
xlim(ax(2), [-3 256]); ylim(ax(2), [-0.2 1.15]); ylabel(ax(2), 'autocorrelation'); xlabel(ax(2), 'shift (chips)');
text(ax(2), 10, 0.6, sprintf('peaks of 1 at 0 and 127 chips; everywhere else -1/127 (%.4f): looks like white noise', mean(R(2:126))), 'FontSize', 8, 'Color', C('red'));
footer(f, m); exportFig(f, cfg, 'q13_51');
end

% =========================================================================
%  Q13.52  PRBS noise generator: 15-bit LFSR at 100 kchip/s, two-pole 5 kHz filter -> analog white noise
% =========================================================================
function q52(cfg)
m = newModel('q13_52_prbs_noise'); Tc = 10e-6; n = 8192; T = n*Tc;
b = lfsr(15, [15 14], n);
add(m, 'Vd', lib('CV')); w(m, 'Vd:R2', 'GND:L1'); drive(m, 'd', 'Vd:R1', chips(b, Tc, 1, 20e-9), 'V');
add(m, 'R1', lib('R'), 'R', '10e3'); add(m, 'C1', lib('C'), 'c', '3.18e-9', 'c_unit', 'F'); add(m, 'R2', lib('R'), 'R', '100e3');
add(m, 'C2', lib('C'), 'c', '0.318e-9', 'c_unit', 'F');
w(m, 'Vd:L1', 'R1:L1'); w(m, 'R1:R1', 'C1:L1'); w(m, 'C1:R1', 'GND:L1'); w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'C2:L1'); w(m, 'C2:R1', 'GND:L1');
vMeas(m, 'raw', 'Vd:L1', 'GND:L1'); vMeas(m, 'flt', 'R2:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m); raw = sig(o, 'raw'); flt = sig(o, 'flt');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fs = 1e6; tt = (0:1/fs:T - 1/fs)'; xr = interp1(raw.t, raw.y, tt); xf = interp1(flt.t, flt.y, tt);
z = tt > 2e-3; xr = xr(z); xf = xf(z); N = 2^floor(log2(numel(xr))); xr = xr(1:N) - mean(xr(1:N)); xf = xf(1:N) - mean(xf(1:N));
seg = 4096; P = @(x) mean(abs(fft(reshape(x, seg, []).*repmat(hann(seg), 1, numel(x)/seg))).^2, 2);
Pr = P(xr); Pf = P(xf); F = (0:seg - 1)'*fs/seg; k = F < 200e3;
Prd = 10*log10(Pr/max(Pr(F > 100 & F < 2e3))); Pfd = 10*log10(Pf/max(Pf(F > 100 & F < 2e3)));
fprintf('filtered noise: rms %.1f mV, mean %.3f V; raw PRBS null at %.0f kHz; raw -3 dB at %.0f kHz; filtered -3 dB at %.1f kHz; kurtosis %.2f\n', ...
    1e3*std(xf), mean(interp1(flt.t, flt.y, tt(z))), F(find(F > 50e3 & Prd < -40, 1))/1e3, F(find(Prd < -3 & F > 1e3, 1))/1e3, F(find(Pfd < -3 & F > 500, 1))/1e3, kurtosis(xf));
[f, ax] = newFig(2, [1.0 1.2]);
plot(ax(1), (raw.t - 20e-3)*1e3, raw.y + 0.6, 'Color', [C('gray') 0.7], 'LineWidth', 0.8); plot(ax(1), (flt.t - 20e-3)*1e3, flt.y, 'Color', C('blue'));
xlim(ax(1), [0 2]); ylim(ax(1), [0 1.8]); ylabel(ax(1), 'V'); xlabel(ax(1), 'time (ms): raw PRBS (offset +0.6 V) and the filtered output');
ttl(f, 'Q13.52  15-bit LFSR at 100 kchip/s through a 2-pole 5 kHz RC filter: a band-limited noise source');
semilogx(ax(2), F(k & F > 0), Prd(k & F > 0), 'Color', C('gray')); semilogx(ax(2), F(k & F > 0), Pfd(k & F > 0), 'Color', C('blue'));
set(ax(2), 'XScale', 'log'); xlim(ax(2), [300 2e5]); ylim(ax(2), [-80 8]); ylabel(ax(2), 'PSD (dB)'); xlabel(ax(2), 'frequency (Hz)');
legend(ax(2), {'raw PRBS: flat, then sinc^2 with a null at f_{clock} = 100 kHz', 'after the 5 kHz filter: flat noise up to 5 kHz'}, 'Location', 'southwest', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q13_52');
end

% =========================================================================
%  Q13.53  1 Gb/s link over a lossy trace: eye diagram with PRBS7 vs a 1010 clock pattern
% =========================================================================
function q53(cfg)
m = newModel('q13_53_prbs_eye'); Tb = 0.4e-9; nb = 254 + 10; T = nb*Tb;
b = lfsr(7, [7 6], nb); c = mod((0:nb - 1)', 2);
nm = {'a', 'b'}; pats = {b, c};
for j = 1:2
    s = nm{j};
    add(m, ['Vd' s], lib('CV')); w(m, ['Vd' s ':R2'], 'GND:L1'); drive(m, ['d' s], ['Vd' s ':R1'], chips(pats{j}, Tb, 1.0, 40e-12), 'V');
    add(m, ['Rs' s], lib('R'), 'R', '50'); w(m, ['Vd' s ':L1'], ['Rs' s ':L1']); prev = ['Rs' s ':R1'];
    for k = 1:6
        add(m, sprintf('Rt%d%s', k, s), lib('R'), 'R', '15'); add(m, sprintf('Lt%d%s', k, s), lib('L'), 'l', '1.5e-9', 'l_unit', 'H');
        add(m, sprintf('Ct%d%s', k, s), lib('C'), 'c', '0.6e-12', 'c_unit', 'F');
        w(m, prev, sprintf('Rt%d%s:L1', k, s)); w(m, sprintf('Rt%d%s:R1', k, s), sprintf('Lt%d%s:L1', k, s));
        w(m, sprintf('Lt%d%s:R1', k, s), sprintf('Ct%d%s:L1', k, s)); w(m, sprintf('Ct%d%s:R1', k, s), 'GND:L1');
        prev = sprintf('Lt%d%s:R1', k, s);
    end
    add(m, ['Rl' s], lib('R'), 'R', '50'); w(m, prev, ['Rl' s ':L1']); w(m, ['Rl' s ':R1'], 'GND:L1');
    vMeas(m, ['r' s], prev, 'GND:L1');
end
setSim(m, T, 'MaxStep', '4e-12');
o = sim(m); ra = sig(o, 'ra'); rb = sig(o, 'rb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
% delay to align: find centre of eye by maximising opening
ph = linspace(0, 2*Tb, 81); best = -inf; dly = 0;
for p = ph
    tk = (10:nb - 2)'*Tb + p; va = interp1(ra.t, ra.y, tk); bb = b(10:nb - 2);
    op = min(va(bb == 1)) - max(va(bb == 0)); if op > best, best = op; dly = p; end
end
tk = (10:nb - 2)'*Tb + dly; vaa = interp1(ra.t, ra.y, tk); bb = b(10:nb - 2); open_a = min(vaa(bb == 1)) - max(vaa(bb == 0));
vbb = interp1(rb.t, rb.y, tk); cc = c(10:nb - 2); open_b = min(vbb(cc == 1)) - max(vbb(cc == 0));
amp = max(ra.y) - min(ra.y);
fprintf('received swing %.3f V; eye opening at best phase: PRBS7 %.3f V (%.0f %%), 1010 clock %.3f V; delay %.2f ns\n', amp, open_a, 100*open_a/0.5, open_b, 1e9*dly);
[f, ax] = newFig(2, [1 1]);
for j = 1:2
    s = {ra, rb}; s = s{j};
    for k = 10:nb - 3
        t0 = k*Tb + dly - Tb; z = s.t >= t0 & s.t <= t0 + 2*Tb;
        plot(ax(j), (s.t(z) - t0)*1e9, s.y(z), 'Color', [C('blue') 0.25], 'LineWidth', 0.6);
    end
    xlim(ax(j), [0 0.8]); ylim(ax(j), [-0.05 0.5]); ylabel(ax(j), 'received (V)');
end
xlabel(ax(1), sprintf('time (ns), PRBS7 at 2.5 Gb/s: eye opening %.0f mV', 1e3*open_a)); xlabel(ax(2), sprintf('time (ns), 1010 clock pattern: opening %.0f mV', 1e3*open_b));
ttl(f, 'Q13.53  2.5 Gb/s through a lossy trace (6 RLC sections, 50 \Omega): PRBS7 eye vs a clock pattern');
footer(f, m); exportFig(f, cfg, 'q13_53');
end

% =========================================================================
%  Q13.54  Measuring a filter's response with PRBS + cross-correlation (10 kHz LC low-pass, Q about 2)
% =========================================================================
function q54(cfg)
m = newModel('q13_54_prbs_system_id'); Tc = 5e-6; nbits = 10; Np = 2^nbits - 1; n = 3*Np; T = n*Tc;
b = lfsr(nbits, [10 7], n);
add(m, 'Vd', lib('CV')); w(m, 'Vd:R2', 'GND:L1'); drive(m, 'd', 'Vd:R1', chips(2*b - 1, Tc, 0.5, 20e-9), 'V');
add(m, 'Rs', lib('R'), 'R', '20'); add(m, 'L1', lib('L'), 'l', '1e-3', 'l_unit', 'H'); add(m, 'C1', lib('C'), 'c', '253e-9', 'c_unit', 'F');
add(m, 'RL', lib('R'), 'R', '120');
w(m, 'Vd:L1', 'Rs:L1'); w(m, 'Rs:R1', 'L1:L1'); w(m, 'L1:R1', 'C1:L1'); w(m, 'C1:R1', 'GND:L1'); w(m, 'L1:R1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vMeas(m, 'x', 'Vd:L1', 'GND:L1'); vMeas(m, 'y', 'L1:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-7');
o = sim(m); x = sig(o, 'x'); y = sig(o, 'y');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tk = ((Np:2*Np - 1)' + 0.5)*Tc; xs = interp1(x.t, x.y, tk); ys = interp1(y.t, y.y, (Np:3*Np - 1)'*Tc + 0.5*Tc);
h = zeros(Np, 1);
for L = 0:Np - 1, h(L + 1) = sum(xs.*ys(L + 1:L + Np))/sum(xs.^2); end
H = fft(h); Fk = (0:Np - 1)'/(Np*Tc); kk = Fk > 500 & Fk < 50e3;
w0 = 2*pi*Fk(kk); Zc = 1./(1j*w0*253e-9); Zp = Zc*120./(Zc + 120); Ht = Zp./(Zp + 20 + 1j*w0*1e-3);
Hm = abs(H(kk)); Hd = 20*log10(Hm); Htd = 20*log10(abs(Ht));
[pk, ip] = max(Hd); Fq = Fk(kk);
fprintf('PRBS estimate: peak %.1f dB at %.2f kHz; theory peak %.1f dB at %.2f kHz; rms error 0.5-20 kHz %.2f dB\n', pk, Fq(ip)/1e3, max(Htd), Fq(Htd == max(Htd))/1e3, ...
    sqrt(mean((Hd(Fq < 20e3) - Htd(Fq < 20e3)).^2)));
[f, ax] = newFig(1, 1.6); bode_axes(ax);
plot(ax, Fq, Htd, 'Color', C('gray'), 'LineWidth', 2.2); plot(ax, Fq, Hd, 'o', 'Color', C('blue'), 'MarkerSize', 3, 'MarkerFaceColor', C('blue'));
xlim(ax, [500 50e3]); ylim(ax, [-45 12]); ylabel(ax, 'gain (dB)'); xlabel(ax, 'frequency (Hz)');
ttl(f, 'Q13.54  Frequency response of an LC filter from one PRBS run (10-bit LFSR, 200 kchip/s) by cross-correlation');
legend(ax, {'calculated response (1 mH, 253 nF, 120 \Omega load)', sprintf('measured from the PRBS: peak %.1f dB at %.1f kHz', pk, Fq(ip)/1e3)}, 'Location', 'southwest', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q13_54');
end

% =========================================================================
%  Q13.55  Spread-spectrum switching: 500 kHz buck with fixed vs PRBS-dithered (+/-5 %) frequency; input-current spectrum
% =========================================================================
function q55(cfg)
m = newModel('q13_55_spread_spectrum'); T = 2e-3; nm = {'a', 'b'};
rng(3); b = lfsr(9, [9 5], 2000);
for j = 1:2
    s = nm{j};
    % gate table: period 2 us nominal; dithered: each period chosen from the PRBS (+/-5 %)
    t = 0; tt = []; uu = []; k = 0;
    while t < T
        k = k + 1; Tp = 2e-6; if j == 2, wd = b(mod(8*k + (0:7), 2000) + 1); Tp = 2e-6*(1 + 0.05*(2*sum(wd(:)'.*2.^(0:7))/255 - 1)); end
        tt = [tt; t; t + 0.42*Tp - 5e-9; t + 0.42*Tp; t + Tp - 5e-9]; uu = [uu; 1; 1; 0; 0]; t = t + Tp; %#ok<AGROW>
    end
    add(m, ['Vb' s], lib('V'), 'v0', '12'); w(m, ['Vb' s ':R1'], 'GND:L1');
    add(m, ['Rn' s], lib('R'), 'R', '0.05'); add(m, ['Ln' s], lib('L'), 'l', '1e-6', 'l_unit', 'H');
    add(m, ['Cn' s], lib('C'), 'c', '10e-6', 'c_unit', 'F', 'r', '0.01', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '12');
    add(m, ['S' s], lib('SW'), 'R_closed', '0.02', 'G_open', '1e-9'); add(m, ['D' s], lib('D'), 'Vf', '0.4', 'Ron', '0.02', 'Goff', '1e-9');
    add(m, ['Lo' s], lib('L'), 'l', '10e-6', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '1');
    add(m, ['Co' s], lib('C'), 'c', '47e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '5');
    add(m, ['Rl' s], lib('R'), 'R', '5');
    iMeas(m, ['i' s], ['Vb' s ':L1'], ['Rn' s ':L1']); w(m, ['Rn' s ':R1'], ['Ln' s ':L1']); w(m, ['Ln' s ':R1'], ['Cn' s ':L1']); w(m, ['Cn' s ':R1'], 'GND:L1');
    w(m, ['Ln' s ':R1'], ['S' s ':L1']); w(m, ['S' s ':R2'], ['Lo' s ':L1']); w(m, 'GND:L1', ['D' s ':L1']); w(m, ['D' s ':R1'], ['Lo' s ':L1']);
    w(m, ['Lo' s ':R1'], ['Co' s ':L1']); w(m, ['Co' s ':R1'], 'GND:L1'); w(m, ['Lo' s ':R1'], ['Rl' s ':L1']); w(m, ['Rl' s ':R1'], 'GND:L1');
    drive(m, ['g' s], ['S' s ':R1'], [tt uu], '1');
end
setSim(m, T, 'MaxStep', '2e-8');
o = sim(m); ia = sig(o, 'ia'); ib = sig(o, 'ib');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fs = 50e6; tq = (0.5e-3:1/fs:T - 1/fs)'; N = 2^floor(log2(numel(tq))); tq = tq(1:N);
xa = interp1(ia.t, ia.y, tq); xb = interp1(ib.t, ib.y, tq); wdw = hann(N);
A = 20*log10(abs(fft((xa - mean(xa)).*wdw))/sum(wdw)*2 + 1e-12); B = 20*log10(abs(fft((xb - mean(xb)).*wdw))/sum(wdw)*2 + 1e-12);
F = (0:N - 1)'*fs/N; z = F > 400e3 & F < 600e3; z2 = F > 1.4e6 & F < 1.6e6;
fprintf('input current mean %.3f A; peak near 500 kHz: fixed %.1f dBA, spread %.1f dBA (%.1f dB lower); near 1.5 MHz: %.1f vs %.1f dBA\n', ...
    mean(xa), max(A(z)), max(B(z)), max(A(z)) - max(B(z)), max(A(z2)), max(B(z2)));
[f, ax] = newFig(1, 1.6);
plot(ax, F/1e6, A, 'Color', C('red'), 'LineWidth', 0.8); plot(ax, F/1e6, B, 'Color', C('green'), 'LineWidth', 0.8);
xlim(ax, [0.2 2.2]); ylim(ax, [-110 0]); ylabel(ax, 'input current (dB re 1 A)'); xlabel(ax, 'frequency (MHz)');
ttl(f, 'Q13.55  12 V \rightarrow 5 V buck at 500 kHz: input-current spectrum, fixed vs PRBS-dithered (\pm5 %) frequency');
legend(ax, {sprintf('fixed 500 kHz: %.1f dB at the fundamental', max(A(z))), sprintf('spread \\pm5 %%: %.1f dB (%.1f dB lower)', max(B(z)), max(A(z)) - max(B(z)))}, 'Location', 'northeast', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q13_55');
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
