function make_waveforms_ch16(qs)
%MAKE_WAVEFORMS_CH16 Build the Simscape models for Chapter 16 (Inverter and Motor-Control
% Hardware), simulate them and export annotated waveform plots (part 6 of each question).
%
%   make_waveforms_ch16          % all questions
%   make_waveforms_ch16([2 4])   % only Q16.2 and Q16.4
%
% Models are saved to simulations/models/q16_K_*.slx, plots to diagrams/waveforms/q16_K.png.

if nargin < 1, qs = 1:65; end
here = fileparts(mfilename('fullpath'));
cfg.models = fullfile(here, 'models');
cfg.plots  = fullfile(here, '..', 'diagrams', 'waveforms');
if ~exist(cfg.models, 'dir'), mkdir(cfg.models); end
if ~exist(cfg.plots, 'dir'), mkdir(cfg.plots); end
load_system('fl_lib'); load_system('nesl_utility'); load_system('ee_lib');
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 8.5, 'defaultLineLineWidth', 1.6);

fns = arrayfun(@(k) str2func(sprintf('q%d', k)), 1:65, 'UniformOutput', false);
for q = qs
    fprintf('\n===== Question 16.%d =====\n', q);
    try
        fns{q}(cfg);
    catch e
        fprintf(2, 'Q16.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

% =========================================================================
%  Chapter-16 helpers
% =========================================================================
function leg(m, P, N, swsuffix)
% Half-bridge leg between nodes P and N.  Switch node = 'SH:R2'.  Gate inputs 'SH:R1', 'SL:R1'
% (> 0.5 = on).  Anti-parallel diodes DH (SW -> P) and DL (N -> SW).
if nargin < 4, swsuffix = ''; end
sh = ['SH' swsuffix]; sl = ['SL' swsuffix]; dh = ['DH' swsuffix]; dl = ['DL' swsuffix];
add(m, sh, lib('SW'), 'R_closed', '0.005', 'G_open', '1e-9');
add(m, sl, lib('SW'), 'R_closed', '0.005', 'G_open', '1e-9');
add(m, dh, lib('D'), 'Vf', '0.8', 'Ron', '0.005', 'Goff', '1e-9');
add(m, dl, lib('D'), 'Vf', '0.8', 'Ron', '0.005', 'Goff', '1e-9');
w(m, P, [sh ':L1']); w(m, [sh ':R2'], [sl ':L1']); w(m, [sl ':R2'], N);
w(m, [sh ':R2'], [dh ':L1']); w(m, [dh ':R1'], P);
w(m, N, [dl ':L1']); w(m, [dl ':R1'], [sh ':R2']);
end

function gate(m, tag, src, target)
% Simulink logic/boolean signal 'src' (block/port) -> double -> PS -> switch control port.
add(m, ['DT_' tag], 'simulink/Signal Attributes/Data Type Conversion', 'OutDataTypeStr', 'double');
add(m, ['S2PS_' tag], 'nesl_utility/Simulink-PS Converter', 'Unit', '1');
add_line(m, src, ['DT_' tag '/1'], 'autorouting', 'on');
add_line(m, ['DT_' tag '/1'], ['S2PS_' tag '/1'], 'autorouting', 'on');
w(m, ['S2PS_' tag ':R1'], target);
end

function pulse(m, tag, T, delay, width, target)
% Rectangular gate: period T, on from delay for 'width' seconds each period.
add(m, ['PG_' tag], 'simulink/Sources/Pulse Generator', 'Period', sprintf('%.12g', T), ...
    'PulseWidth', sprintf('%.12g', 100*width/T), 'PhaseDelay', sprintf('%.12g', delay), 'Amplitude', '1');
gate(m, tag, ['PG_' tag '/1'], target);
logSig(m, ['g' tag], ['PG_' tag '/1']);
end

function [m, hws] = cell_model(name, Ls, Vb, I0, tf)
% Hard-switched commutation cell (low-side switch, high-side freewheel diode, inductive load I0).
% The switch is a variable resistor: 5 mOhm on, 100 kOhm off, log ramp over tf (sets di/dt and dv/dt).
% Turn-off at 3 us, turn-on at 4 us.  Logs: vds, isw, vp (diode cathode / bus at the cell).
m = newModel(name);
add(m, 'Vb', lib('V'), 'v0', num2str(Vb)); w(m, 'Vb:R1', 'GND:L1');
add(m, 'Ls', lib('L'), 'l', sprintf('%.12g', Ls));
w(m, 'Vb:L1', 'Ls:L1');
add(m, 'DH', lib('D'), 'Vf', '1.5', 'Ron', '0.005', 'Goff', '1e-9');
add(m, 'I0', lib('CI')); w(m, 'I0:R2', 'Ls:R1'); w(m, 'I0:L1', 'DH:L1'); w(m, 'DH:R1', 'Ls:R1');
drive(m, 'i0', 'I0:R1', [0 0; 2e-6 I0; 1 I0], 'A');
add(m, 'Coss', lib('C'), 'c', '400e-12', 'c_unit', 'F'); w(m, 'DH:L1', 'Coss:L1'); w(m, 'Coss:R1', 'GND:L1');
add(m, 'Q', lib('VR'), 'Rmin', '1e-3');
iMeas(m, 'isw', 'DH:L1', 'Q:L2'); w(m, 'Q:R1', 'GND:L1');
r = logspace(log10(0.005), 5, 60);
t1 = 3e-6 + linspace(0, tf, 60); t2 = 4e-6 + linspace(0, tf, 60);
drive(m, 'rq', 'Q:L1', [0 0.005; t1' r'; t2' fliplr(r)'; 1 0.005], 'Ohm');
vMeas(m, 'vds', 'DH:L1', 'GND:L1'); vMeas(m, 'vp', 'Ls:R1', 'GND:L1');
setSim(m, 4.6e-6, 'MaxStep', '5e-11');
hws = get_param(m, 'ModelWorkspace');
end

function [E, t0, t1] = sw_energy(v, i, ta, tb, skew)
% Energy of v*i over [ta tb]; current delayed by 'skew' seconds (probe skew).
if nargin < 5, skew = 0; end
tt = linspace(ta, tb, 20001)';
vv = interp1(v.t, v.y, tt); ii = interp1(i.t + skew, i.y, tt, 'linear', 'extrap');
E = trapz(tt, vv.*ii); t0 = ta; t1 = tb;
end

% =========================================================================
%  Q16.1  One inverter leg, sine-triangle PWM: phase voltage and current
% =========================================================================
function q1(cfg)
m = newModel('q16_1_spwm_leg'); T = 0.06; fs = 10e3; ma = 0.8; f0 = 50;
add(m, 'Vp', lib('V'), 'v0', '200'); add(m, 'Vn', lib('V'), 'v0', '200');
w(m, 'Vp:R1', 'GND:L1'); w(m, 'Vn:L1', 'GND:L1');
leg(m, 'Vp:L1', 'Vn:R1');
add(m, 'Rl', lib('R'), 'R', '2'); add(m, 'Ll', lib('L'), 'l', '5e-3');
iMeas(m, 'iph', 'SH:R2', 'Rl:L1'); w(m, 'Rl:R1', 'Ll:L1'); w(m, 'Ll:R1', 'GND:L1');
add(m, 'Cn', lib('C'), 'c', '1e-9', 'c_unit', 'F'); w(m, 'SH:R2', 'Cn:L1'); w(m, 'Cn:R1', 'GND:L1');
vMeas(m, 'vsw', 'SH:R2', 'GND:L1');
add(m, 'Ref', 'simulink/Sources/Sine Wave', 'Amplitude', num2str(ma), 'Frequency', sprintf('%.12g', 2*pi*f0));
add(m, 'Tri', 'simulink/Sources/Repeating Sequence', 'rep_seq_t', sprintf('[0 %.12g %.12g]', 0.5/fs, 1/fs), 'rep_seq_y', '[-1 1 -1]');
add(m, 'Cmp', 'simulink/Logic and Bit Operations/Relational Operator', 'Operator', '>=');
add_line(m, 'Ref/1', 'Cmp/1', 'autorouting', 'on'); add_line(m, 'Tri/1', 'Cmp/2', 'autorouting', 'on');
add(m, 'Inv', 'simulink/Logic and Bit Operations/Logical Operator', 'Operator', 'NOT', 'Inputs', '1');
add_line(m, 'Cmp/1', 'Inv/1', 'autorouting', 'on');
gate(m, 'h', 'Cmp/1', 'SH:R1'); gate(m, 'l', 'Inv/1', 'SL:R1');
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m); v = sig(o, 'vsw'); i = sig(o, 'iph');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ta = T - 1/f0; tt = linspace(ta, T, 200001)'; e = exp(-1j*2*pi*f0*tt);
V1 = 2*mean(interp1(v.t, v.y, tt).*e); I1 = 2*mean(interp1(i.t, i.y, tt).*e);
Z = 2 + 1j*2*pi*f0*5e-3;
fprintf('V1 = %.2f V pk (theory %.2f), I1 = %.2f A pk (theory %.2f), lag %.2f deg (theory %.2f)\n', ...
    abs(V1), ma*200, abs(I1), ma*200/abs(Z), angle(V1/I1)*180/pi, angle(Z)*180/pi);
ii = interp1(i.t, i.y, tt); ipk = max(ii); [~, k0] = min(abs(tt - (ta + 0.005)));
% ripple: pk-pk over one switching period around the voltage peak and around the zero crossing
win = @(tc) tt >= tc - 0.5/fs & tt <= tc + 0.5/fs;
tc1 = ta + 0.005; tc2 = ta;   % voltage peak (sin = 1) and voltage zero crossing
ir = ii - real(I1*exp(1j*2*pi*f0*tt));
rp1 = max(ir(win(tc1))) - min(ir(win(tc1))); rp2 = max(ir(win(tc2 + 1e-4))) - min(ir(win(tc2 + 1e-4)));
fprintf('ripple theory (VDC^2/4 - v^2)/(VDC L fsw): at V peak %.2f A, at V zero %.2f A\n', (200^2 - 160^2)/(400*5e-3*fs), 200^2/(400*5e-3*fs));
fprintf('ipk = %.2f A, ripple pk-pk at V peak %.2f A, at V zero %.2f A\n', ipk, rp1, rp2);
vll_spwm = sqrt(3)/2*400/sqrt(2); vll_sv = 400/sqrt(2);
fprintf('max Vll rms: SPWM m=1 %.1f V, SVPWM %.1f V (+%.1f %%)\n', vll_spwm, vll_sv, (vll_sv/vll_spwm - 1)*100);
[f, ax] = newFig(2, [1 1]); tm = (tt - ta)*1e3;
vv = interp1(v.t, v.y, tt);
plot(ax(1), tm, vv, 'Color', [C('gray') 0.35], 'LineWidth', 0.5);
plot(ax(1), tm, real(V1*exp(1j*2*pi*f0*tt)), 'Color', C('blue'), 'LineWidth', 2);
ylim(ax(1), [-260 260]); xlim(ax(1), [0 20]); ylabel(ax(1), 'switch node vs midpoint (V)');
legend(ax(1), {'PWM switch node (\pm200 V)', 'fundamental (50 Hz)'}, 'Location', 'southwest', 'Box', 'on', 'Color', 'w');
mark(ax(1), 5, abs(V1), sprintf('fundamental %.1f V pk = m \\times V_{DC}/2', abs(V1)), 0.06, 0.08, C('blue'));
plot(ax(2), tm, ii, 'Color', C('red'));
ylim(ax(2), [-90 90]); xlim(ax(2), [0 20]); ylabel(ax(2), 'phase current (A)'); xlabel(ax(2), 'time in the last 50 Hz cycle (ms)');
[~, kp] = max(ii);
mark(ax(2), tm(kp), ii(kp), sprintf('%.1f A pk, lags V by %.1f°', ipk, angle(V1/I1)*180/pi), 0.1, 0.1, C('red'));
mark(ax(2), tm(k0), ii(k0), sprintf('ripple %.1f A pk-pk at V peak', rp1), -0.06, -0.35, C('orange'));
ttl(f, 'Q16.1  Inverter leg, 400 V bus, sine-triangle PWM m = 0.8, 10 kHz, 2 \Omega + 5 mH load');
footer(f, m); exportFig(f, cfg, 'q16_1');
end

% =========================================================================
%  Q16.2  Dead time: output-voltage error depends on the current sign
% =========================================================================
function q2(cfg)
m = newModel('q16_2_dead_time'); fs = 20e3; Tp = 1/fs; td = 1e-6; T = 12*Tp;
add(m, 'Vp', lib('V'), 'v0', '200'); add(m, 'Vn', lib('V'), 'v0', '200');
w(m, 'Vp:R1', 'GND:L1'); w(m, 'Vn:L1', 'GND:L1');
leg(m, 'Vp:L1', 'Vn:R1');
add(m, 'Cn', lib('C'), 'c', '1e-9', 'c_unit', 'F'); w(m, 'SH:R2', 'Cn:L1'); w(m, 'Cn:R1', 'GND:L1');
add(m, 'Iload', lib('CI')); w(m, 'Iload:R2', 'SH:R2'); w(m, 'Iload:L1', 'GND:L1');
drive(m, 'il', 'Iload:R1', [0 20; 1 20], 'A');
pulse(m, 'h', Tp, td, Tp/2 - td, 'SH:R1');
pulse(m, 'l', Tp, Tp/2 + td, Tp/2 - td, 'SL:R1');
vMeas(m, 'vsw', 'SH:R2', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-8');
hws = get_param(m, 'ModelWorkspace'); res = cell(1, 3); cur = [20 -20 0.5];
for k = 1:3
    assignin(hws, 'u_il', [0 cur(k); 1 cur(k)]);
    o = sim(m); res{k} = struct('v', sig(o, 'vsw'), 'gh', sig(o, 'gh'), 'gl', sig(o, 'gl'));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
avg = zeros(1, 3);
for k = 1:3
    tv = res{k}.v.t; yv = res{k}.v.y; sel = tv >= T - 6*Tp; avg(k) = trapz(tv(sel), yv(sel))/(tv(end) - min(tv(sel)));
end
fprintf('average switch node: +20 A %.3f V, -20 A %.3f V, +0.5 A %.3f V (ideal 0; td*fs*Vdc = %.2f V)\n', avg, td*fs*400);
[f, ax] = newFig(3, [0.55 1 1]);
t0 = T - Tp;
g = res{1};
stairs(ax(1), (g.gh.t - t0)*1e6, g.gh.y*1.0 + 1.4, 'Color', C('blue'));
stairs(ax(1), (g.gl.t - t0)*1e6, g.gl.y*1.0, 'Color', C('green'));
ylim(ax(1), [-0.3 2.7]); yticks(ax(1), [0.5 1.9]); yticklabels(ax(1), {'low gate', 'high gate'});
for k = 1:2
    xl = [[-1 3]; [23 29]]; xl = xl(k, :);
end
xlim(ax(1), [-1 51]);
text(ax(1), 25.5, 2.35, 'dead time 1 µs', 'FontSize', 7.8, 'Color', C('dark'), 'HorizontalAlignment', 'center');
cols = {C('blue'), C('red')};
win = {[23 30], [-1 6]};
for p = 1:2
    a = ax(p + 1);
    for k = 1:2
        s = res{k}.v; tk = (s.t - t0)*1e6; 
        plot(a, tk, s.y, 'Color', cols{k});
    end
    xlim(a, win{p}); ylim(a, [-260 260]); ylabel(a, 'switch node (V)');
end
legend(ax(2), {'+20 A (leg sourcing)', '-20 A (leg sinking)'}, 'Location', 'west', 'Box', 'off');
xlabel(ax(3), 'time (µs)');
text(ax(2), 23.3, 225, 'high-side turns OFF at 25 µs', 'FontSize', 7.8, 'Color', C('dark'));
text(ax(3), -0.7, 225, 'low side OFF at 0 µs, high side ON at 1 µs', 'FontSize', 7.8, 'Color', C('dark'));
mark(ax(2), 25.5, 200.8, '-20 A: upper diode holds +200 V for 1 µs', 0.12, -0.25, C('red'));
mark(ax(3), 0.5, -200.8, '+20 A: lower diode holds -200 V for 1 µs', 0.1, 0.3, C('blue'));
ttl(f, sprintf('Q16.2  Dead time 1 µs at 20 kHz, 400 V: average error %.2f V (+20 A) and +%.2f V (-20 A)', avg(1), avg(2)));
footer(f, m); exportFig(f, cfg, 'q16_2');
end

% =========================================================================
%  Q16.3  Commutation-loop inductance: turn-off overshoot at 800 V / 200 A
% =========================================================================
function q3(cfg)
Lv = [5e-9 20e-9 50e-9]; res = cell(1, 3);
for k = 1:3
    [m, ~] = cell_model('q16_3_commutation_loop', Lv(k), 800, 200, 300e-9);
    o = sim(m); res{k} = struct('v', sig(o, 'vds'), 'i', sig(o, 'isw'));
    if k == 2, save_system(m, fullfile(cfg.models, [m '.slx'])); end
    close_system(m, 0);
end
m = 'q16_3_commutation_loop';
pk = zeros(1, 3); didt = pk; fr = pk; pdi = pk;
for k = 1:3
    s = res{k}.v; sel = s.t > 3e-6 & s.t < 3.6e-6; pk(k) = max(s.y(sel));
    is = res{k}.i; j90 = find(is.t > 3e-6 & is.y < 180, 1); j10 = find(is.t > 3e-6 & is.y < 20, 1);
    t90 = is.t(j90); t10 = is.t(j10);
    didt(k) = 160/(t10 - t90);
    fr(k) = 1/(2*pi*sqrt(Lv(k)*400e-12));
    tq = linspace(3e-6, 3.4e-6, 8001)'; [tu, iu] = unique(is.t); iq = interp1(tu, is.y(iu), tq);
    pdi(k) = max(-gradient(iq, tq));
end
fprintf('peak Vds: %s V\n di/dt: %s A/ns\n ring f: %s MHz\n L*di/dt: %s V\n', num2str(pk, '%.1f '), num2str(didt*1e-9, '%.2f '), ...
    num2str(fr*1e-6, '%.1f '), num2str(Lv.*didt, '%.1f '));
fprintf(' peak di/dt %s A/ns, L*peak di/dt %s V\n', num2str(pdi*1e-9, '%.2f '), num2str(Lv.*pdi, '%.1f '));
cols = {C('green'), C('orange'), C('red')};
[f, ax] = newFig(2, [1.15 0.8]);
for k = 1:3
    plot(ax(1), (res{k}.v.t - 3e-6)*1e9, res{k}.v.y, 'Color', cols{k});
    plot(ax(2), (res{k}.i.t - 3e-6)*1e9, res{k}.i.y, 'Color', cols{k});
end
xlim(ax(1), [-20 400]); xlim(ax(2), [-20 400]); ylim(ax(1), [-50 1320]); ylim(ax(2), [-40 230]);
yline(ax(1), 1200, '--', 'Color', C('gray')); text(ax(1), 250, 1245, '1200 V device rating', 'FontSize', 7.8, 'Color', C('gray'));
ylabel(ax(1), 'V_{DS} (V)'); ylabel(ax(2), 'switch current (A)'); xlabel(ax(2), 'time from turn-off command (ns)');
legend(ax(1), arrayfun(@(L) sprintf('L_{loop} = %g nH', L*1e9), Lv, 'UniformOutput', false), 'Location', 'southeast', 'Box', 'off');
for k = 1:3
    [~, j] = max(res{k}.v.y .* (res{k}.v.t > 3e-6 & res{k}.v.t < 3.6e-6));
    dxs = [0.3 0.2 0.1]; dys = [-0.16 -0.02 0.0];
    mark(ax(1), (res{k}.v.t(j) - 3e-6)*1e9, pk(k), sprintf('%.0f V', pk(k)), dxs(k), dys(k), cols{k});
end
mark(ax(2), 15, 100, sprintf('di/dt \\approx %.1f A/ns', didt(2)*1e-9), 0.12, 0.1, C('dark'));
ttl(f, 'Q16.3  Turn-off at 800 V / 200 A: overshoot = L_{loop} \times di/dt, ringing with C_{oss} = 400 pF');
footer(f, m); exportFig(f, cfg, 'q16_3');
end

% =========================================================================
%  Q16.4  Switching-loss measurement: effect of voltage/current probe skew
% =========================================================================
function q4(cfg)
[m, ~] = cell_model('q16_4_probe_skew', 20e-9, 800, 200, 300e-9);
o = sim(m); v = sig(o, 'vds'); i = sig(o, 'isw');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
sk = [-5 -2 0 2 5]*1e-9; Eoff = zeros(size(sk)); Eon = Eoff;
for k = 1:numel(sk)
    Eoff(k) = sw_energy(v, i, 2.95e-6, 3.6e-6, sk(k));
    Eon(k)  = sw_energy(v, i, 3.95e-6, 4.55e-6, sk(k));
end
k0 = find(sk == 0);
fprintf('skew ns: %s\nEoff mJ: %s\nEon mJ: %s\nEoff err %%: %s\nEon err %%: %s\n', num2str(sk*1e9), num2str(Eoff*1e3, '%.3f '), ...
    num2str(Eon*1e3, '%.3f '), num2str((Eoff/Eoff(k0) - 1)*100, '%.1f '), num2str((Eon/Eon(k0) - 1)*100, '%.1f '));
[f, ax] = newFig(3, [0.8 0.8 0.9]);
tn = @(t) (t - 3e-6)*1e9;
plot(ax(1), tn(v.t), v.y, 'Color', C('blue')); ylabel(ax(1), 'V_{DS} (V)'); ylim(ax(1), [-50 1100]);
plot(ax(2), tn(i.t), i.y, 'Color', C('red')); plot(ax(2), tn(i.t) + 5, i.y, '--', 'Color', C('orange'));
ylabel(ax(2), 'I_D (A)'); ylim(ax(2), [-20 230]);
legend(ax(2), {'true current', 'current probe 5 ns late'}, 'Location', 'northeast', 'Box', 'off');
tt = linspace(2.95e-6, 3.6e-6, 5001)';
p0 = interp1(v.t, v.y, tt).*interp1(i.t, i.y, tt); p5 = interp1(v.t, v.y, tt).*interp1(i.t + 5e-9, i.y, tt, 'linear', 'extrap');
plot(ax(3), tn(tt), p0/1e3, 'Color', C('green')); plot(ax(3), tn(tt), p5/1e3, '--', 'Color', C('orange'));
ylabel(ax(3), 'p = v \times i (kW)'); xlabel(ax(3), 'time from turn-off command (ns)');
for a = ax, xlim(a, [-20 400]); end
[~, j] = max(p0); mark(ax(3), tn(tt(j)), p0(j)/1e3, sprintf('true E_{off} = %.2f mJ', Eoff(k0)*1e3), -0.1, -0.1, C('green'));
[~, j] = max(p5); mark(ax(3), tn(tt(j)), p5(j)/1e3, sprintf('5 ns skew: %.2f mJ (%+.0f %%)', Eoff(end)*1e3, (Eoff(end)/Eoff(k0) - 1)*100), 0.12, 0.0, C('orange'));
ttl(f, 'Q16.4  Turn-off energy from V_{DS} \times I_D: a 5 ns probe skew changes the measured E_{off}');
footer(f, m); exportFig(f, cfg, 'q16_4');
end

% =========================================================================
%  Q16.5  Conduction vs switching loss per switch versus switching frequency
% =========================================================================
function q5(cfg)
[m, ~] = cell_model('q16_5_loss_vs_fsw', 20e-9, 800, 200, 300e-9);
o = sim(m); v = sig(o, 'vds'); i = sig(o, 'isw');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Eoff = sw_energy(v, i, 2.95e-6, 3.6e-6); Eon = sw_energy(v, i, 3.95e-6, 4.55e-6);
tt = linspace(3.7e-6, 3.9e-6, 2001)'; Ioff = mean(interp1(i.t, i.y, tt));
Irms = 200; Ipk = Irms*sqrt(2); ma = 0.9; pf = 0.9; Rhot = 6.5e-3;
Isw = Ipk*sqrt(1/8 + ma*pf/(3*pi));
Pc = Isw^2*Rhot;
kE = (Eon + Eoff)/200*Ipk/pi;            % average switching energy per period (E ~ I, half-sine)
fsw = linspace(2e3, 40e3, 400); Ps = kE*fsw; Pt = Pc + Ps;
fx = Pc/kE;
fprintf('Eon %.3f mJ, Eoff %.3f mJ at 800 V/200 A; leakage-free off current %.4f A\n', Eon*1e3, Eoff*1e3, Ioff);
fprintf('Isw rms %.1f A, Pcond %.1f W, switching %.2f W/kHz, crossover %.1f kHz, P(10k) %.1f W, P(20k) %.1f W\n', ...
    Isw, Pc, kE*1e3, fx*1e-3, Pc + kE*10e3, Pc + kE*20e3);
[f, ax] = newFig(1, 1.8);
plot(ax, fsw*1e-3, Pc*ones(size(fsw)), 'Color', C('blue'));
plot(ax, fsw*1e-3, Ps, 'Color', C('orange')); plot(ax, fsw*1e-3, Pt, 'Color', C('red'), 'LineWidth', 2.2);
xlim(ax, [0 40]); ylim(ax, [0 1.05*max(Pt)]); xlabel(ax, 'switching frequency (kHz)'); ylabel(ax, 'loss per switch (W)');
legend(ax, {'conduction: I_{rms}^2 R_{DS(on),hot}', 'switching: f_{sw}(E_{on}+E_{off}) \times I_{pk}/(\pi I_{ref})', 'total'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, fx*1e-3, Pc, sprintf('equal at %.1f kHz', fx*1e-3), 0.06, -0.12, C('dark'));
mark(ax, 10, Pc + kE*10e3, sprintf('10 kHz: %.0f W', Pc + kE*10e3), -0.04, 0.12, C('red'));
mark(ax, 20, Pc + kE*20e3, sprintf('20 kHz: %.0f W', Pc + kE*20e3), -0.04, 0.12, C('red'));
mark(ax, 30, kE*30e3, sprintf('E_{on}+E_{off} = %.2f mJ at 800 V/200 A', (Eon + Eoff)*1e3), 0.03, -0.1, C('orange'));
ttl(f, 'Q16.5  SiC switch, 200 A rms phase, 800 V: loss per switch vs switching frequency');
footer(f, m); exportFig(f, cfg, 'q16_5');
end

% =========================================================================
%  Q16.6  Gate charge: driver peak current, gate power, Rg choice
% =========================================================================
function q6(cfg)
m = newModel('q16_6_gate_charge'); Qg = 1e-6; dV = 22; Cg = Qg/dV;
add(m, 'Vd', lib('CV')); w(m, 'Vd:R2', 'GND:L1');
drive(m, 'vd', 'Vd:R1', [0 -4; 3e-6 -4; 3.005e-6 18; 6e-6 18; 6.005e-6 -4; 9e-6 -4], 'V');
add(m, 'Rext', lib('R'), 'R', '2.5'); add(m, 'Rint', lib('R'), 'R', '2');
add(m, 'Cg', lib('C'), 'c', sprintf('%.12g', Cg), 'c_unit', 'F');
iMeas(m, 'ig', 'Vd:L1', 'Rext:L1'); w(m, 'Rext:R1', 'Rint:L1'); w(m, 'Rint:R1', 'Cg:L1'); w(m, 'Cg:R1', 'GND:L1');
vMeas(m, 'vgs', 'Cg:L1', 'GND:L1');
setSim(m, 9e-6, 'MaxStep', '2e-9');
hws = get_param(m, 'ModelWorkspace'); rv = [2.5 10]; res = cell(1, 2);
for k = 1:2
    set_param([m '/Rext'], 'R', num2str(rv(k)));
    o = sim(m); res{k} = struct('v', sig(o, 'vgs'), 'i', sig(o, 'ig'));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ipk = zeros(1, 2); tr = ipk; Q = ipk;
for k = 1:2
    v = res{k}.v; i = res{k}.i; [tu, iu] = unique(i.t);
    ipk(k) = max(i.y); tt = linspace(3e-6, 6e-6, 30001)'; Q(k) = trapz(tt, interp1(tu, i.y(iu), tt));
    [tv, iv] = unique(v.t); vv = interp1(tv, v.y(iv), tt);
    tr(k) = tt(find(vv > -4 + 0.9*22, 1)) - tt(find(vv > -4 + 0.1*22, 1));
end
fs = 20e3; Pg = Qg*dV*fs;
fprintf('ipk %s A, 10-90%% rise %s ns, Q %s uC, Pgate(20 kHz) %.3f W, in Rint (2.5 ohm case) %.3f W\n', num2str(ipk, '%.2f '), ...
    num2str(tr*1e9, '%.0f '), num2str(Q*1e6, '%.3f '), Pg, Pg*2/4.5);
cols = {C('blue'), C('orange')};
[f, ax] = newFig(2, [1 0.9]);
for k = 1:2
    plot(ax(1), (res{k}.v.t - 3e-6)*1e9, res{k}.v.y, 'Color', cols{k});
    plot(ax(2), (res{k}.i.t - 3e-6)*1e9, res{k}.i.y, 'Color', cols{k});
end
for a = ax, xlim(a, [-100 3600]); end
ylim(ax(1), [-6 21]); ylabel(ax(1), 'die V_{GS} (V)'); ylim(ax(2), [-6 6]); ylabel(ax(2), 'gate current (A)'); xlabel(ax(2), 'time from turn-on command (ns)');
legend(ax(1), {'R_{G,ext} = 2.5 \Omega', 'R_{G,ext} = 10 \Omega'}, 'Location', 'south', 'Box', 'off', 'NumColumns', 2);
mark(ax(2), 5, ipk(1), sprintf('%.2f A peak = 22 V / 4.5 \\Omega', ipk(1)), 0.08, -0.05, C('blue'));
mark(ax(2), 5, ipk(2), sprintf('%.2f A peak', ipk(2)), 0.1, -0.22, C('orange'));
mark(ax(1), 600, interp1(unique(res{1}.v.t), res{1}.v.y(1:numel(unique(res{1}.v.t))), 3.6e-6), sprintf('10-90%%: %.0f ns', tr(1)*1e9), 0.05, -0.25, C('blue'));
ttl(f, sprintf('Q16.6  -4/+18 V drive of Q_G = 1 µC: %.2f µC delivered, %.2f W at 20 kHz', Q(1)*1e6, Pg));
footer(f, m); exportFig(f, cfg, 'q16_6');
end

% =========================================================================
%  Q16.7  Bootstrap supply: droop per pulse and collapse at 100 % duty
% =========================================================================
function q7(cfg)
m = newModel('q16_7_bootstrap'); fs = 10e3; Tp = 1/fs; te = 50e-9; T = 5.3e-3;
% switch-node waveform: low 0-0.3 ms, PWM D = 0.5 to 2.3 ms, held high to 4.3 ms, PWM to 5.3 ms
pw = @(t0) [t0 0; t0 + te 400; t0 + Tp/2 400; t0 + Tp/2 + te 0];
P = [0 0]; tq = [];
for t0 = 0.3e-3:Tp:2.25e-3, P = [P; pw(t0)]; tq = [tq; t0 + te]; end %#ok<AGROW>
P = [P; 2.3e-3 0; 2.3e-3 + te 400; 4.3e-3 400; 4.3e-3 + te 0]; tq = [tq; 2.3e-3 + te];
for t0 = 4.4e-3:Tp:5.25e-3, P = [P; pw(t0)]; tq = [tq; t0 + te]; end %#ok<AGROW>
tv = P(:, 1); yv = P(:, 2);
add(m, 'Vsw', lib('CV')); w(m, 'Vsw:R2', 'GND:L1'); drive(m, 'vsw', 'Vsw:R1', [tv yv; 1 0], 'V');
add(m, 'Vcc', lib('V'), 'v0', '15'); w(m, 'Vcc:R1', 'GND:L1');
add(m, 'Rb', lib('R'), 'R', '2'); add(m, 'Db', lib('D'), 'Vf', '0.7', 'Ron', '0.05', 'Goff', '1e-9');
add(m, 'Cb', lib('C'), 'c', '1e-6', 'c_unit', 'F');
w(m, 'Vcc:L1', 'Rb:L1'); w(m, 'Rb:R1', 'Db:L1'); w(m, 'Db:R1', 'Cb:L1'); w(m, 'Cb:R1', 'Vsw:L1');
add(m, 'Iq', lib('CI')); w(m, 'Iq:R2', 'Cb:L1'); w(m, 'Iq:L1', 'Vsw:L1'); drive(m, 'iq', 'Iq:R1', [0 3e-3; 1 3e-3], 'A');
pt = [0 0]; for t0 = tq', pt = [pt; t0 0; t0 + 1e-9 2; t0 + 0.5e-6 2; t0 + 0.5e-6 + 1e-9 0]; end %#ok<AGROW>
add(m, 'Ig', lib('CI')); w(m, 'Ig:R2', 'Cb:L1'); w(m, 'Ig:L1', 'Vsw:L1'); drive(m, 'ig', 'Ig:R1', [pt; 1 0], 'A');
vMeas(m, 'vbs', 'Cb:L1', 'Vsw:L1');
setSim(m, T, 'MaxStep', '2e-7');
cv = [1e-6 10e-6]; res = cell(1, 2);
for k = 1:2
    set_param([m '/Cb'], 'c', sprintf('%.12g', cv(k)));
    o = sim(m); res{k} = sig(o, 'vbs');
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v0 = zeros(1, 2); vmin = v0; tuv = v0; dp = v0;
for k = 1:2
    s = res{k}; [tu, iu] = unique(s.t); y = s.y(iu);
    v0(k) = interp1(tu, y, 2.3e-3 - 1e-6); sel = tu > 2.3e-3 & tu < 4.3e-3; vmin(k) = min(y(sel));
    j = find(sel & y < 12, 1); if isempty(j), tuv(k) = NaN; else, tuv(k) = tu(j) - 2.3e-3; end
    dp(k) = interp1(tu, y, 1.3e-3 - 1e-7) - interp1(tu, y, 1.3e-3 + 1e-6);
end
fprintf('VBS before hold %s V, min during 2 ms hold %s V, time to 12 V UVLO %s ms, droop per turn-on %s V\n', ...
    num2str(v0, '%.2f '), num2str(vmin, '%.2f '), num2str(tuv*1e3, '%.3f '), num2str(dp, '%.3f '));
cols = {C('red'), C('green')};
[f, ax] = newFig(1, 1.8);
for k = 1:2, plot(ax, res{k}.t*1e3, res{k}.y, 'Color', cols{k}); end
xlim(ax, [0 5.3]); ylim(ax, [0 16.5]); xlabel(ax, 'time (ms)'); ylabel(ax, 'bootstrap voltage V_{BS} (V)');
yline(ax, 12, '--', 'Color', C('gray')); text(ax, 0.35, 11.4, 'driver UVLO 12 V', 'FontSize', 7.8, 'Color', C('gray'));
patch(ax, [2.3 4.3 4.3 2.3], [0 0 16.5 16.5], C('gray'), 'FaceAlpha', 0.06, 'EdgeColor', 'none', 'HandleVisibility', 'off');
text(ax, 3.3, 15.9, 'high side held ON (100 % duty)', 'FontSize', 7.8, 'Color', C('dark'), 'HorizontalAlignment', 'center');
legend(ax, {'C_{boot} = 1 µF', 'C_{boot} = 10 µF'}, 'Location', 'southwest', 'Box', 'off');
mark(ax, 2.3 + tuv(1)*1e3, 12, sprintf('UVLO after %.2f ms', tuv(1)*1e3), 0.06, -0.12, C('red'));
mark(ax, 4.29, vmin(2), sprintf('%.2f V after 2 ms', vmin(2)), 0.04, 0.12, C('green'));
mark(ax, 1.3, v0(1), sprintf('%.2f V per turn-on (Q_G/C)', dp(1)), 0.03, -0.2, C('red'));
ttl(f, 'Q16.7  Bootstrap from 15 V: Q_G = 1 µC per turn-on + 3 mA driver load, 400 V switch node');
footer(f, m); exportFig(f, cfg, 'q16_7');
end

% =========================================================================
%  Q16.8  Miller turn-on: dv/dt into the gate of the OFF switch
% =========================================================================
function q8(cfg)
m = newModel('q16_8_miller_turn_on');
add(m, 'Vd', lib('CV')); w(m, 'Vd:R2', 'GND:L1'); drive(m, 'vd', 'Vd:R1', [0 0; 1e-6 0; 1.016e-6 800; 2 800], 'V');
add(m, 'Vg', lib('CV')); w(m, 'Vg:R2', 'GND:L1'); drive(m, 'vg', 'Vg:R1', [0 0; 1 0], 'V');
add(m, 'Rext', lib('R'), 'R', '10'); add(m, 'Rint', lib('R'), 'R', '1');
add(m, 'Cgs', lib('C'), 'c', '10e-9', 'c_unit', 'F'); add(m, 'Cgd', lib('C'), 'c', '60e-12', 'c_unit', 'F');
w(m, 'Vg:L1', 'Rext:L1'); w(m, 'Rext:R1', 'Rint:L1'); w(m, 'Rint:R1', 'Cgs:L1'); w(m, 'Cgs:R1', 'GND:L1');
w(m, 'Cgd:L1', 'Rint:R1'); w(m, 'Cgd:R1', 'Vd:L1');
vMeas(m, 'vgs', 'Cgs:L1', 'GND:L1');
setSim(m, 1.5e-6, 'MaxStep', '2e-10');
hws = get_param(m, 'ModelWorkspace');
cs_ = struct('voff', {0, -4, 0, -4}, 'r', {10, 10, 0.3, 0.3});
lab = {'0 V off, R_{G,off} = 10 \Omega', '-4 V off, R_{G,off} = 10 \Omega', '0 V off + Miller clamp (0.3 \Omega)', '-4 V off + Miller clamp'};
res = cell(1, 4); pk = zeros(1, 4); rise = pk;
for k = 1:4
    assignin(hws, 'u_vg', [0 cs_(k).voff; 1 cs_(k).voff]); set_param([m '/Rext'], 'R', num2str(cs_(k).r));
    o = sim(m); res{k} = sig(o, 'vgs'); pk(k) = max(res{k}.y(res{k}.t > 0.9e-6)); rise(k) = pk(k) - cs_(k).voff;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('peak Vgs: %s V, rise above Voff: %s V; Cgd*dv/dt = %.2f A; divider limit %.2f V\n', num2str(pk, '%.2f '), num2str(rise, '%.2f '), 60e-12*50e9, 800*60e-12/(10e-9 + 60e-12));
cols = {C('red'), C('orange'), C('blue'), C('green')};
[f, ax] = newFig(1, 1.8);
for k = 1:4, plot(ax, (res{k}.t - 1e-6)*1e9, res{k}.y, 'Color', cols{k}); end
xlim(ax, [-20 300]); ylim(ax, [-8.5 6]); xlabel(ax, 'time from start of the 50 V/ns drain edge (ns)'); ylabel(ax, 'die V_{GS} of the OFF switch (V)');
yline(ax, 1.8, '--', 'Color', C('gray')); text(ax, 200, 2.15, 'V_{th} at 150 °C = 1.8 V', 'FontSize', 7.8, 'Color', C('gray'));
legend(ax, lab, 'Location', 'south', 'Box', 'off', 'NumColumns', 2);
for k = 1:4
    [~, j] = max(res{k}.y .* (res{k}.t > 0.9e-6) - 100*(res{k}.t <= 0.9e-6));
    dxs = [0.12 0.12 0.2 0.22]; dys = [0.04 0.02 0.08 0.1];
    mark(ax, (res{k}.t(j) - 1e-6)*1e9, pk(k), sprintf('%.2f V', pk(k)), dxs(k), dys(k), cols{k});
end
ttl(f, 'Q16.8  800 V edge at 50 V/ns: C_{GD} = 60 pF injects 3 A into the gate of the OFF switch');
footer(f, m); exportFig(f, cfg, 'q16_8');
end

% =========================================================================
%  Q16.9  DESAT protection: blanking capacitor vs false trips and SC time
% =========================================================================
function q9(cfg)
m = newModel('q16_9_desat'); ton = 0.5e-6; T = 6e-6;
add(m, 'Vcc', lib('V'), 'v0', '15'); w(m, 'Vcc:R1', 'GND:L1');
add(m, 'Cb', lib('C'), 'c', '100e-12', 'c_unit', 'F'); w(m, 'Cb:R1', 'GND:L1');
add(m, 'Ich', lib('CI')); w(m, 'Ich:L1', 'Cb:L1'); w(m, 'Ich:R2', 'GND:L1');
drive(m, 'ich', 'Ich:R1', [0 500e-6; 1 500e-6], 'A');
add(m, 'Sb', lib('SW'), 'R_closed', '1', 'G_open', '1e-12'); w(m, 'Sb:L1', 'Cb:L1'); w(m, 'Sb:R2', 'GND:L1');
drive(m, 'sb', 'Sb:R1', [0 1; ton 1; ton + 1e-9 0; 1 0], '1');
add(m, 'Rd', lib('R'), 'R', '1000'); add(m, 'Dd', lib('D'), 'Vf', '0.7', 'Ron', '0.1', 'Goff', '1e-12');
w(m, 'Cb:L1', 'Rd:L1'); w(m, 'Rd:R1', 'Dd:L1');
add(m, 'Dc', lib('D'), 'Vf', '0.7', 'Ron', '0.1', 'Goff', '1e-12'); w(m, 'Cb:L1', 'Dc:L1'); w(m, 'Dc:R1', 'Vcc:L1');
add(m, 'Vds', lib('CV')); w(m, 'Vds:L1', 'Dd:R1'); w(m, 'Vds:R2', 'GND:L1');
drive(m, 'vds', 'Vds:R1', [0 800; 1 800], 'V');
vMeas(m, 'vdes', 'Cb:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-9');
hws = get_param(m, 'ModelWorkspace');
wn = [0 800; ton 800; ton + 0.2e-6 100; ton + 1.2e-6 2.5; 1 2.5]; ws = [0 800; 1 800];
cv = [47e-12 100e-12 220e-12]; res = cell(2, 3); td = nan(2, 3);
for k = 1:3
    set_param([m '/Cb'], 'c', sprintf('%.12g', cv(k)));
    for j = 1:2
        if j == 1, assignin(hws, 'u_vds', wn); else, assignin(hws, 'u_vds', ws); end
        o = sim(m); s = sig(o, 'vdes'); res{j, k} = s;
        q = find(s.t > ton & s.y >= 9, 1); if ~isempty(q), td(j, k) = s.t(q) - ton; end
    end
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('Cblank pF: %s\nnormal turn-on trip after (us): %s\nshort-circuit trip after (us): %s\ntheory C*9V/0.5mA (us): %s\n', ...
    num2str(cv*1e12), num2str(td(1, :)*1e6, '%.3f '), num2str(td(2, :)*1e6, '%.3f '), num2str(cv*9/500e-6*1e6, '%.3f '));
cols = {C('red'), C('green'), C('orange')};
[f, ax] = newFig(2, [0.6 1.2]);
tn = @(t) (t - ton)*1e6;
plot(ax(1), tn(wn(1:4, 1)), wn(1:4, 2), 'Color', C('blue')); plot(ax(1), [-0.5 5.5], [800 800], 'Color', C('red'));
xlim(ax(1), [-0.3 5.5]); ylim(ax(1), [-50 900]); ylabel(ax(1), 'V_{DS} (V)');
legend(ax(1), {'normal turn-on (slow tail to 2.5 V)', 'hard short circuit (V_{DS} stays at 800 V)'}, 'Location', 'east', 'Box', 'off');
for k = 1:3
    plot(ax(2), tn(res{2, k}.t), res{2, k}.y, 'Color', cols{k});
    plot(ax(2), tn(res{1, k}.t), res{1, k}.y, '--', 'Color', cols{k}, 'HandleVisibility', 'off');
end
yline(ax(2), 9, '--', 'Color', C('gray')); text(ax(2), 4.2, 9.6, 'DESAT threshold 9 V', 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(2), [-0.3 5.5]); ylim(ax(2), [0 17]); ylabel(ax(2), 'DESAT pin (V)'); xlabel(ax(2), 'time from turn-on command (µs)');
legend(ax(2), arrayfun(@(c) sprintf('C_{blank} = %g pF', c*1e12), cv, 'UniformOutput', false), 'Location', 'northwest', 'Box', 'off');
text(ax(2), 2.2, 2.2, 'dashed: normal turn-on', 'FontSize', 7.8, 'Color', C('dark'));
mark(ax(2), td(1, 1)*1e6, 9, sprintf('47 pF: FALSE trip at %.2f µs (V_{DS} still in its tail)', td(1, 1)*1e6), 0.04, 0.42, C('red'));
mark(ax(2), td(2, 2)*1e6, 9, sprintf('100 pF: short detected at %.2f µs', td(2, 2)*1e6), 0.06, 0.16, C('green'));
mark(ax(2), td(2, 3)*1e6, 9, sprintf('220 pF: %.2f µs, beyond SiC short-circuit time', td(2, 3)*1e6), -0.04, -0.3, C('orange'));
ttl(f, 'Q16.9  DESAT: 500 µA into C_{blank}, 1 k\Omega + HV diode to the drain, 9 V threshold');
footer(f, m); exportFig(f, cfg, 'q16_9');
end

% =========================================================================
%  Q16.10  Isolation barrier capacitance x dv/dt: common-mode current, ground bounce
% =========================================================================
function q10(cfg)
m = newModel('q16_10_cmti'); t0 = 5e-9; T = 60e-9;
add(m, 'Vsw', lib('CV')); w(m, 'Vsw:R2', 'GND:L1'); drive(m, 'vsw', 'Vsw:R1', [0 0; 1 0], 'V');
add(m, 'Cbar', lib('C'), 'c', '12e-12', 'c_unit', 'F'); w(m, 'Vsw:L1', 'Cbar:L1');
add(m, 'Lg', lib('L'), 'l', '10e-9'); add(m, 'Rg', lib('R'), 'R', '0.5');
iMeas(m, 'icm', 'Cbar:R1', 'Lg:L1'); w(m, 'Lg:R1', 'Rg:L1'); w(m, 'Rg:R1', 'GND:L1');
vMeas(m, 'vx', 'Cbar:R1', 'GND:L1'); vMeas(m, 'vs', 'Vsw:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-11');
hws = get_param(m, 'ModelWorkspace');
cs_ = struct('c', {2e-12, 12e-12, 12e-12}, 'dv', {100e9, 50e9, 100e9});
lab = {'2 pF barrier, 100 V/ns', '12 pF barrier, 50 V/ns', '12 pF barrier, 100 V/ns'};
res = cell(1, 3); ip = zeros(1, 3); vp = ip;
for k = 1:3
    tr = pi/2*800/cs_(k).dv; tt = linspace(0, tr, 81)';
    assignin(hws, 'u_vsw', [0 0; t0 + tt 400*(1 - cos(pi*tt/tr)); 1 800]);
    set_param([m '/Cbar'], 'c', sprintf('%.12g', cs_(k).c));
    o = sim(m); res{k} = struct('i', sig(o, 'icm'), 'v', sig(o, 'vx'), 's', sig(o, 'vs'));
    ip(k) = max(abs(res{k}.i.y)); vp(k) = max(abs(res{k}.v.y));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('peak CM current %s A (C*dv/dt %s A), peak ground bounce %s V\n', num2str(ip, '%.3f '), ...
    num2str([cs_.c].*[cs_.dv], '%.3f '), num2str(vp, '%.3f '));
cols = {C('green'), C('orange'), C('red')};
[f, ax] = newFig(3, [0.6 0.9 0.9]);
for k = 1:3
    plot(ax(1), res{k}.s.t*1e9, res{k}.s.y, 'Color', cols{k});
    plot(ax(2), res{k}.i.t*1e9, res{k}.i.y, 'Color', cols{k});
    plot(ax(3), res{k}.v.t*1e9, res{k}.v.y, 'Color', cols{k});
end
for a = ax, xlim(a, [0 45]); end
ylabel(ax(1), 'switch node (V)'); ylim(ax(1), [-50 900]);
ylabel(ax(2), 'barrier current (A)'); ylim(ax(2), [-0.6 2.2]);
ylabel(ax(3), 'logic-ground bounce (V)'); xlabel(ax(3), 'time (ns)');
legend(ax(2), lab, 'Location', 'northeast', 'Box', 'off');
for k = 1:3
    [~, j] = max(abs(res{k}.i.y)); dys = [-0.25 0.12 0.1];
    mark(ax(2), res{k}.i.t(j)*1e9, res{k}.i.y(j), sprintf('%.2f A', ip(k)), 0.1, dys(k), cols{k});
end
[~, j] = max(abs(res{3}.v.y)); mark(ax(3), res{3}.v.t(j)*1e9, res{3}.v.y(j), sprintf('%.2f V on a 10 nH + 0.5 \\Omega return', res{3}.v.y(j)), 0.1, -0.05, C('red'));
ttl(f, 'Q16.10  Common-mode current through the isolation barrier = C_{barrier} \times dv/dt');
footer(f, m); exportFig(f, cfg, 'q16_10');
end

% =========================================================================
%  T16.3 helpers: three-phase inverter with battery cable and DC-link capacitor
% =========================================================================
function m = inv3_model(name, ma, Cdc, T)
% 400 V battery (10 mOhm + 5 uH cable) -> DC link (Cdc, 1 mOhm ESR) -> three SPWM legs (10 kHz)
% -> star R-L load (0.57 Ohm + 0.88 mH per phase, floating neutral).  Logs ibat, icap, vdc, ia.
m = newModel(name); fs = 10e3; f0 = 50;
add(m, 'Vb', lib('V'), 'v0', '400'); w(m, 'Vb:R1', 'GND:L1');
add(m, 'Rbat', lib('R'), 'R', '0.01'); add(m, 'Lc', lib('L'), 'l', '5e-6');
w(m, 'Vb:L1', 'Rbat:L1'); iMeas(m, 'ibat', 'Rbat:R1', 'Lc:L1');
add(m, 'Resr', lib('R'), 'R', '0.001'); add(m, 'Cdc', lib('C'), 'c', sprintf('%.12g', Cdc), 'c_unit', 'F', ...
    'vc', '400', 'vc_unit', 'V', 'vc_specify', 'on', 'vc_priority', 'High');
iMeas(m, 'icap', 'Lc:R1', 'Resr:L1'); w(m, 'Resr:R1', 'Cdc:L1'); w(m, 'Cdc:R1', 'GND:L1');
vMeas(m, 'vdc', 'Resr:R1', 'GND:L1');
add(m, 'Tri', 'simulink/Sources/Repeating Sequence', 'rep_seq_t', sprintf('[0 %.12g %.12g]', 0.5/fs, 1/fs), 'rep_seq_y', '[-1 1 -1]');
ph = 'abc';
for k = 1:3
    s = ph(k);
    leg(m, 'Lc:R1', 'GND:L1', s);
    add(m, ['Rl' s], lib('R'), 'R', '0.57'); add(m, ['Ll' s], lib('L'), 'l', '0.88e-3');
    if k == 1, iMeas(m, 'ia', ['SH' s ':R2'], ['Rl' s ':L1']); else, w(m, ['SH' s ':R2'], ['Rl' s ':L1']); end
    w(m, ['Rl' s ':R1'], ['Ll' s ':L1']); if k > 1, w(m, ['Ll' s ':R1'], 'Lla:R1'); end
    add(m, ['Cn' s], lib('C'), 'c', '1e-9', 'c_unit', 'F'); add(m, ['Rn' s], lib('R'), 'R', '10');   % node capacitance, damped
    w(m, ['SH' s ':R2'], ['Rn' s ':L1']); w(m, ['Rn' s ':R1'], ['Cn' s ':L1']); w(m, ['Cn' s ':R1'], 'GND:L1');
    add(m, ['Ref' s], 'simulink/Sources/Sine Wave', 'Amplitude', num2str(ma), 'Frequency', sprintf('%.12g', 2*pi*f0), ...
        'Phase', sprintf('%.12g', -2*pi/3*(k - 1)));
    add(m, ['Cmp' s], 'simulink/Logic and Bit Operations/Relational Operator', 'Operator', '>=');
    add_line(m, ['Ref' s '/1'], ['Cmp' s '/1'], 'autorouting', 'on'); add_line(m, 'Tri/1', ['Cmp' s '/2'], 'autorouting', 'on');
    add(m, ['Inv' s], 'simulink/Logic and Bit Operations/Logical Operator', 'Operator', 'NOT', 'Inputs', '1');
    add_line(m, ['Cmp' s '/1'], ['Inv' s '/1'], 'autorouting', 'on');
    gate(m, ['h' s], ['Cmp' s '/1'], ['SH' s ':R1']); gate(m, ['l' s], ['Inv' s '/1'], ['SL' s ':R1']);
end
add(m, 'Cnn', lib('C'), 'c', '1e-9', 'c_unit', 'F'); w(m, 'Lla:R1', 'Cnn:L1'); w(m, 'Cnn:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-7');
end

function y = rs(s, ta, tb, n)
% resample a logged signal on a uniform grid over [ta tb]
[tu, iu] = unique(s.t); y = interp1(tu, s.y(iu), linspace(ta, tb, n)');
end

function k = kcap(M, pf)
% DC-link capacitor rms current / phase rms current for sine-triangle PWM (classic Kolar result)
k = sqrt(2*M.*(sqrt(3)/(4*pi) + (sqrt(3)/pi - 9*M/16).*pf.^2));
end

% =========================================================================
%  Q16.11  DC-link capacitor ripple current of a three-phase inverter
% =========================================================================
function q11(cfg)
T = 0.03; ta = 0.01; n = 400001; mv = [0.45 0.9]; res = cell(1, 2);
for k = 1:2
    m = inv3_model('q16_11_dclink_ripple_current', mv(k), 500e-6, T);
    o = sim(m); res{k} = struct('ic', sig(o, 'icap'), 'ib', sig(o, 'ibat'), 'ia', sig(o, 'ia'));
    if k == 2, save_system(m, fullfile(cfg.models, [m '.slx'])); end
    close_system(m, 0);
end
Z = 0.57 + 1j*2*pi*50*0.88e-3; pf = cos(angle(Z)); tt = linspace(ta, T, n)';
Ic = zeros(1, 2); Iph = Ic; Ib = Ic; Iavg = Ic;
for k = 1:2
    ic = rs(res{k}.ic, ta, T, n); ia = rs(res{k}.ia, ta, T, n); ib = rs(res{k}.ib, ta, T, n);
    Ic(k) = sqrt(mean((ic - mean(ic)).^2)); Iph(k) = sqrt(mean(ia.^2)); Ib(k) = sqrt(mean((ib - mean(ib)).^2)); Iavg(k) = mean(ib);
end
fprintf('pf %.3f; m %s: Iph rms %s A, Icap rms %s A, ratio %s (formula %s), Ibat avg %s A, Ibat ripple rms %s A\n', pf, ...
    num2str(mv), num2str(Iph, '%.1f '), num2str(Ic, '%.1f '), num2str(Ic./Iph, '%.3f '), num2str(kcap(mv, pf), '%.3f '), ...
    num2str(Iavg, '%.1f '), num2str(Ib, '%.2f '));
[f, ax] = newFig(2, [1 0.9]);
t1 = 0.025; t2 = t1 + 1e-3; sel = @(s) s.t >= t1 & s.t <= t2;
s = res{2}.ic; plot(ax(1), (s.t(sel(s)) - t1)*1e3, s.y(sel(s)), 'Color', C('red'), 'LineWidth', 1.0);
s = res{2}.ib; plot(ax(1), (s.t(sel(s)) - t1)*1e3, s.y(sel(s)), 'Color', C('blue'));
xlim(ax(1), [0 1]); ylim(ax(1), [-450 650]); ylabel(ax(1), 'current (A)'); xlabel(ax(1), 'time, 1 ms window (10 PWM periods)');
legend(ax(1), {'capacitor current', 'battery current'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
text(ax(1), 0.02, -390, sprintf('m = 0.9:  I_{C,rms} = %.1f A  for  I_{ph,rms} = %.1f A', Ic(2), Iph(2)), 'FontSize', 8.5, 'Color', C('red'), 'FontWeight', 'bold');
mm = linspace(0, 1.15, 200);
plot(ax(2), mm, kcap(mm, pf), 'Color', C('gray')); plot(ax(2), mm, kcap(mm, 1), '--', 'Color', C('gray'));
plot(ax(2), mv, Ic./Iph, 'o', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 6);
xlim(ax(2), [0 1.15]); ylim(ax(2), [0 0.75]); xlabel(ax(2), 'modulation index m'); ylabel(ax(2), 'I_{C,rms} / I_{ph,rms}');
legend(ax(2), {sprintf('formula, cos\\phi = %.2f', pf), 'formula, cos\phi = 1', 'Simscape'}, 'Location', 'southeast', 'Box', 'off');
for k = 1:2
    mark(ax(2), mv(k), Ic(k)/Iph(k), sprintf('m = %.2f: %.3f', mv(k), Ic(k)/Iph(k)), -0.12 + 0.06*(k == 1), 0.22, C('red'));
end
ttl(f, 'Q16.11  DC-link capacitor ripple current, 400 V, 10 kHz SPWM, 500 µF film capacitor');
footer(f, 'q16_11_dclink_ripple_current'); exportFig(f, cfg, 'q16_11');
end

% =========================================================================
%  Q16.12  DC-link voltage ripple vs capacitance (and where the ripple current goes)
% =========================================================================
function q12(cfg)
T = 0.03; ta = 0.01; n = 400001; cv = [100e-6 300e-6 1000e-6]; res = cell(1, 3);
for k = 1:3
    m = inv3_model('q16_12_dclink_voltage_ripple', 0.9, cv(k), T);
    o = sim(m); res{k} = struct('v', sig(o, 'vdc'), 'ib', sig(o, 'ibat'), 'ic', sig(o, 'icap'));
    if k == 2, save_system(m, fullfile(cfg.models, [m '.slx'])); end
    close_system(m, 0);
end
dv = zeros(1, 3); ibr = dv; icr = dv; dvs = dv;
for k = 1:3
    v = rs(res{k}.v, ta, T, n); ib = rs(res{k}.ib, ta, T, n); ic = rs(res{k}.ic, ta, T, n);
    dv(k) = max(v) - min(v); ibr(k) = sqrt(mean((ib - mean(ib)).^2)); icr(k) = sqrt(mean((ic - mean(ic)).^2));
    % worst single-PWM-period pk-pk
    np = round((T - ta)*10e3); seg = reshape(v(1:floor(numel(v)/np)*np), [], np); dvs(k) = max(max(seg) - min(seg));
end
fres = 1./(2*pi*sqrt(5e-6*cv));
fprintf('C uF %s: dV pk-pk total %s V, worst per-PWM-period %s V; Ibat ripple rms %s A; Icap rms %s A; cable resonance %s kHz\n', ...
    num2str(cv*1e6), num2str(dv, '%.2f '), num2str(dvs, '%.2f '), num2str(ibr, '%.1f '), num2str(icr, '%.1f '), num2str(fres/1e3, '%.2f '));
cols = {C('red'), C('orange'), C('green')};
[f, ax] = newFig(2, [1 0.8]);
t1 = 0.02; t2 = t1 + 2e-3;
for k = 1:3
    s = res{k}.v; j = s.t >= t1 & s.t <= t2; plot(ax(1), (s.t(j) - t1)*1e3, s.y(j), 'Color', cols{k}, 'LineWidth', 1.1);
    s = res{k}.ib; j = s.t >= t1 & s.t <= t2; plot(ax(2), (s.t(j) - t1)*1e3, s.y(j), 'Color', cols{k}, 'LineWidth', 1.1);
end
xlim(ax(1), [0 2]); xlim(ax(2), [0 2]); ylabel(ax(1), 'DC-link voltage (V)'); ylabel(ax(2), 'battery current (A)');
xlabel(ax(2), 'time, 2 ms window'); ylim(ax(1), [345 455]);
legend(ax(1), arrayfun(@(c, d) sprintf('%g µF: %.1f V pk-pk', c*1e6, d), cv, dv, 'UniformOutput', false), 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
legend(ax(2), arrayfun(@(c, b) sprintf('%g µF: ripple %.0f A rms', c*1e6, b), cv, ibr, 'UniformOutput', false), 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
ttl(f, 'Q16.12  DC-link ripple vs capacitance: 400 V, m = 0.9, 201 A rms phase, 5 µH battery cable');
footer(f, 'q16_12_dclink_voltage_ripple'); exportFig(f, cfg, 'q16_12');
end

% =========================================================================
%  Q16.13  Film capacitor hot spot: I^2 ESR heating through a two-node thermal network
% =========================================================================
function q13(cfg)
m = newModel('q16_13_cap_hotspot'); T = 3000;
tp = [0 113; 1800 113; 1800.1 250; 1860 250; 1860.1 113; T 113];   % ripple-current profile (A rms)
add(m, 'SolverT', 'nesl_utility/Solver Configuration'); add(m, 'Tref', lib('TREF'));
add(m, 'Heat', lib('HFS'));
add(m, 'Core', lib('TM'), 'mass', '0.1', 'mass_unit', 'kg', 'sp_heat', '1000', 'sp_heat_unit', 'J/(kg*K)', ...
    'T_specify', 'on', 'T_priority', 'High', 'T', '338.15', 'T_unit', 'K');
add(m, 'Case', lib('TM'), 'mass', '0.8', 'mass_unit', 'kg', 'sp_heat', '1000', 'sp_heat_unit', 'J/(kg*K)', ...
    'T_specify', 'on', 'T_priority', 'High', 'T', '338.15', 'T_unit', 'K');
add(m, 'Cool', lib('TM'), 'mass', '1e6', 'mass_unit', 'kg', 'sp_heat', '1000', 'sp_heat_unit', 'J/(kg*K)', ...
    'T_specify', 'on', 'T_priority', 'High', 'T', '338.15', 'T_unit', 'K');
add(m, 'R1', lib('CHT'), 'area', '1', 'area_unit', 'm^2', 'thickness', '1', 'thickness_unit', 'm', 'th_cond', num2str(1/0.8), 'th_cond_unit', 'W/(m*K)');
add(m, 'R2', lib('CHT'), 'area', '1', 'area_unit', 'm^2', 'thickness', '1', 'thickness_unit', 'm', 'th_cond', num2str(1/1.2), 'th_cond_unit', 'W/(m*K)');
w(m, 'Heat:L1', 'Tref:L1'); w(m, 'Heat:R2', 'Core:L1');
w(m, 'Core:L1', 'R1:L1'); w(m, 'R1:R1', 'Case:L1'); w(m, 'Case:L1', 'R2:L1'); w(m, 'R2:R1', 'Cool:L1');
w(m, 'SolverT:R1', 'Core:L1');
add(m, 'Tsens', lib('TS')); w(m, 'Tsens:L1', 'Core:L1'); w(m, 'Tsens:R1', 'Tref:L1'); ps2sl(m, 'T', 'Tsens:R2', 'K');
hws = get_param(m, 'ModelWorkspace');
drive(m, 'p', 'Heat:R1', [tp(:, 1) tp(:, 2).^2*1e-3], 'W');
setSim(m, T, 'MaxStep', '1');
esr = [1e-3 2e-3]; res = cell(1, 2);
for k = 1:2
    assignin(hws, 'u_p', [tp(:, 1) tp(:, 2).^2*esr(k)]);
    o = sim(m); s = sig(o, 'T'); s.y = abs(s.y) - 273.15;
    if s.y(end) < 65, s.y = 130 - s.y; end
    res{k} = s;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Tss = zeros(1, 2); Tpk = Tss; Tb = Tss;
for k = 1:2
    s = res{k}; Tb(k) = interp1(s.t, s.y, 1799); Tpk(k) = max(s.y); Tss(k) = s.y(end);
end
fprintf('ESR 1/2 mOhm: P cont %s W, T before boost %s C, peak after 60 s boost %s C, end %s C, steady theory %s C\n', ...
    num2str(113^2*esr, '%.1f '), num2str(Tb, '%.1f '), num2str(Tpk, '%.1f '), num2str(Tss, '%.1f '), num2str(65 + 113^2*esr*2.0, '%.1f '));
cols = {C('green'), C('red')};
[f, ax] = newFig(2, [0.45 1]);
plot(ax(1), tp(:, 1)/60, tp(:, 2), 'Color', C('blue')); ylim(ax(1), [0 300]); xlim(ax(1), [0 50]); ylabel(ax(1), 'I_{C,rms} (A)');
text(ax(1), 31.3, 270, '250 A for 60 s', 'FontSize', 7.8, 'Color', C('blue'));
for k = 1:2, plot(ax(2), res{k}.t/60, res{k}.y, 'Color', cols{k}); end
yline(ax(2), 105, '--', 'Color', C('gray')); text(ax(2), 1, 107.5, 'hot-spot limit 105 °C', 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(2), [0 50]); ylim(ax(2), [60 160]); ylabel(ax(2), 'hot-spot temperature (°C)'); xlabel(ax(2), 'time (min)');
legend(ax(2), {'ESR 1 mΩ (12.8 W)', 'ESR 2 mΩ (25.5 W)'}, 'Location', 'southeast', 'Box', 'off');
for k = 1:2
    [~, j] = max(res{k}.y); mark(ax(2), res{k}.t(j)/60, Tpk(k), sprintf('%.1f °C after the boost', Tpk(k)), 0.05, 0.12 - 0.05*k, cols{k});
    mark(ax(2), 25, interp1(res{k}.t, res{k}.y, 1500), sprintf('%.1f °C', interp1(res{k}.t, res{k}.y, 1500)), -0.08, 0.1, cols{k});
end
ttl(f, 'Q16.13  Film DC-link capacitor hot spot: I^2 ESR, R_{th} 0.8 + 1.2 K/W, 65 °C coolant');
footer(f, m); exportFig(f, cfg, 'q16_13');
end

% =========================================================================
%  Q16.14  Busbar inductance and the module snubber capacitor
% =========================================================================
function q14(cfg)
m = newModel('q16_14_snubber'); tf = 300e-9; Vb = 800; I0 = 200;
add(m, 'Vb', lib('V'), 'v0', num2str(Vb)); w(m, 'Vb:R1', 'GND:L1');
add(m, 'Lbus', lib('L'), 'l', '30e-9'); add(m, 'Lmod', lib('L'), 'l', '5e-9');
w(m, 'Vb:L1', 'Lbus:L1'); w(m, 'Lbus:R1', 'Lmod:L1');
add(m, 'Csn', lib('C'), 'c', '0.47e-6', 'c_unit', 'F', 'vc', num2str(Vb), 'vc_unit', 'V', 'vc_specify', 'on', 'vc_priority', 'High');
add(m, 'Rsn', lib('R'), 'R', '0.001'); add(m, 'Lsn', lib('L'), 'l', '3e-9');
add(m, 'Ssn', lib('SW'), 'R_closed', '1e-6', 'G_open', '1e-12');
w(m, 'Lbus:R1', 'Ssn:L1'); w(m, 'Ssn:R2', 'Csn:L1'); w(m, 'Csn:R1', 'Rsn:L1'); w(m, 'Rsn:R1', 'Lsn:L1'); w(m, 'Lsn:R1', 'GND:L1');
drive(m, 'ssn', 'Ssn:R1', [0 1; 1 1], '1');
add(m, 'DH', lib('D'), 'Vf', '1.5', 'Ron', '0.005', 'Goff', '1e-9');
add(m, 'I0', lib('CI')); w(m, 'I0:R2', 'Lmod:R1'); w(m, 'I0:L1', 'DH:L1'); w(m, 'DH:R1', 'Lmod:R1');
drive(m, 'i0', 'I0:R1', [0 0; 2e-6 I0; 1 I0], 'A');
add(m, 'Coss', lib('C'), 'c', '400e-12', 'c_unit', 'F'); w(m, 'DH:L1', 'Coss:L1'); w(m, 'Coss:R1', 'GND:L1');
add(m, 'Q', lib('VR'), 'Rmin', '1e-3');
iMeas(m, 'isw', 'DH:L1', 'Q:L2'); w(m, 'Q:R1', 'GND:L1');
r = logspace(log10(0.005), 5, 60); t1 = 3e-6 + linspace(0, tf, 60);
drive(m, 'rq', 'Q:L1', [0 0.005; t1' r'; 1 1e5], 'Ohm');
vMeas(m, 'vds', 'DH:L1', 'GND:L1'); vMeas(m, 'vbus', 'Lbus:R1', 'GND:L1');
setSim(m, 6e-6, 'MaxStep', '5e-11');
hws = get_param(m, 'ModelWorkspace');
cs_ = struct('on', {0, 1, 1}, 'r', {0.001, 0.001, 0.25});
lab = {'no snubber (35 nH loop)', '0.47 µF film snubber at the module', '0.47 µF + 0.25 \Omega (damped)'};
res = cell(1, 3); vpk = zeros(1, 3); ring = vpk; vbr = vpk;
for k = 1:3
    assignin(hws, 'u_ssn', [0 cs_(k).on; 1 cs_(k).on]); set_param([m '/Rsn'], 'R', num2str(cs_(k).r));
    o = sim(m); res{k} = struct('v', sig(o, 'vds'), 'b', sig(o, 'vbus'));
    v = res{k}.v; vpk(k) = max(v.y(v.t > 2.9e-6));
    vv = rs(v, 4.0e-6, 6e-6, 20001); ring(k) = (max(vv) - min(vv))/2;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('peak Vds %s V; ring amplitude 1-3 us after turn-off %s V; f(Lbus,Csn) = %.2f MHz, Z0 = %.3f ohm\n', num2str(vpk, '%.1f '), ...
    num2str(ring, '%.1f '), 1/(2*pi*sqrt(30e-9*0.47e-6))/1e6, sqrt(30e-9/0.47e-6));
cols = {C('red'), C('orange'), C('green')};
[f, ax] = newFig(2, [1 0.8]);
for k = 1:3
    plot(ax(1), (res{k}.v.t - 3e-6)*1e9, res{k}.v.y, 'Color', cols{k}, 'LineWidth', 1.3);
    plot(ax(2), (res{k}.v.t - 3e-6)*1e6, res{k}.v.y, 'Color', cols{k}, 'LineWidth', 1.1);
end
xlim(ax(1), [0 600]); ylim(ax(1), [-50 1250]); ylabel(ax(1), 'V_{DS} (V)'); xlabel(ax(1), 'time from turn-off command (ns)');
legend(ax(1), lab, 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
yline(ax(1), 1200, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(1), 10, 1225, '1200 V rating', 'FontSize', 7.8, 'Color', C('gray'));
dys = [0.06 0.2 -0.2];
for k = 1:3
    v = res{k}.v; [~, j] = max(v.y .* (v.t > 2.9e-6)); mark(ax(1), (v.t(j) - 3e-6)*1e9, vpk(k), sprintf('%.0f V', vpk(k)), 0.1, dys(k), cols{k});
end
xlim(ax(2), [0 3]); ylim(ax(2), [650 1000]); ylabel(ax(2), 'V_{DS} (V)'); xlabel(ax(2), 'time from turn-off command (µs)');
text(ax(2), 1.1, 960, sprintf('L_{bus}-C_{sn} ring at %.2f MHz: %.0f V undamped, %.0f V with 0.25 \\Omega', ...
    1/(2*pi*sqrt(30e-9*0.47e-6))/1e6, ring(2), ring(3)), 'FontSize', 8, 'Color', C('dark'));
ttl(f, 'Q16.14  800 V / 200 A turn-off: 30 nH busbar + 5 nH module, with and without a snubber capacitor');
footer(f, m); exportFig(f, cfg, 'q16_14');
end

% =========================================================================
%  Q16.15  Precharge, contactor timing and discharge of the DC link
% =========================================================================
function q15(cfg)
m = newModel('q16_15_precharge'); T = 0.5; Cdc = 500e-6;
add(m, 'Vb', lib('V'), 'v0', '800'); w(m, 'Vb:R1', 'GND:L1');
add(m, 'Rc', lib('R'), 'R', '0.02'); add(m, 'Lcab', lib('L'), 'l', '1e-6');
w(m, 'Vb:L1', 'Rc:L1'); iMeas(m, 'ibat', 'Rc:R1', 'Lcab:L1');
add(m, 'Kpre', lib('SW'), 'R_closed', '1e-4', 'G_open', '1e-9'); add(m, 'Rpre', lib('R'), 'R', '50');
add(m, 'Kmain', lib('SW'), 'R_closed', '2e-4', 'G_open', '1e-9');
w(m, 'Lcab:R1', 'Kpre:L1'); w(m, 'Kpre:R2', 'Rpre:L1'); w(m, 'Lcab:R1', 'Kmain:L1');
add(m, 'Rins', lib('R'), 'R', '10e3'); w(m, 'Lcab:R1', 'Rins:L1'); w(m, 'Rins:R1', 'GND:L1');   % contactor-side snubber / insulation path
add(m, 'Cdc', lib('C'), 'c', sprintf('%.12g', Cdc), 'c_unit', 'F', 'r', '1e-3', 'vc', '0', 'vc_unit', 'V', 'vc_specify', 'on', 'vc_priority', 'High');
w(m, 'Rpre:R1', 'Cdc:L1'); w(m, 'Kmain:R2', 'Cdc:L1'); w(m, 'Cdc:R1', 'GND:L1');
add(m, 'Rbl', lib('R'), 'R', '82e3'); w(m, 'Cdc:L1', 'Rbl:L1'); w(m, 'Rbl:R1', 'GND:L1');
add(m, 'Kdis', lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-9'); add(m, 'Rdis', lib('R'), 'R', '30');
w(m, 'Cdc:L1', 'Kdis:L1'); w(m, 'Kdis:R2', 'Rdis:L1'); w(m, 'Rdis:R1', 'GND:L1');
add(m, 'Iload', lib('CI')); w(m, 'Iload:R2', 'Cdc:L1'); w(m, 'Iload:L1', 'GND:L1');
drive(m, 'il', 'Iload:R1', [0 0; 0.2 0; 0.2001 20; 0.3 20; 0.3001 0; 1 0], 'A');
vMeas(m, 'vdc', 'Cdc:L1', 'GND:L1');
drive(m, 'kpre', 'Kpre:R1', [0 1; 1 1], '1');
drive(m, 'kmain', 'Kmain:R1', [0 0; 1 0], '1');
drive(m, 'kdis', 'Kdis:R1', [0 0; 0.35 0; 0.3501 1; 1 1], '1');
setSim(m, T, 'MaxStep', '2e-6');
hws = get_param(m, 'ModelWorkspace');
tc = [0.125 0.010]; res = cell(1, 2);
for k = 1:2
    assignin(hws, 'u_kpre', [0 1; tc(k) + 0.02 1; tc(k) + 0.0201 0; 0.33 0; 1 0]);
    assignin(hws, 'u_kmain', [0 0; tc(k) 0; tc(k) + 1e-5 1; 0.33 1; 0.3301 0; 1 0]);
    o = sim(m); res{k} = struct('v', sig(o, 'vdc'), 'i', sig(o, 'ibat'));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
vcl = zeros(1, 2); ipk = vcl; ipre = max(res{1}.i.y(res{1}.i.t < 0.1));
for k = 1:2
    vcl(k) = interp1(unique(res{k}.v.t), res{k}.v.y(1:numel(unique(res{k}.v.t))), tc(k));
    s = res{k}.i; ipk(k) = max(s.y(s.t > tc(k) & s.t < tc(k) + 0.01));
end
s = res{1}.v; j = find(s.t > 0.35 & s.y < 60, 1); t60 = s.t(j) - 0.35;
Epre = 0.5*Cdc*800^2;
fprintf('precharge peak %.1f A, tau %.1f ms; V at main close %s V; peak current after close %s A; Epre %.0f J\n', ipre, 50*Cdc*1e3, ...
    num2str(vcl, '%.1f '), num2str(ipk, '%.0f '), Epre);
fprintf('active discharge 30 ohm to 60 V in %.1f ms (theory %.1f ms); passive 82k: tau %.1f s, to 60 V %.1f s, bleeder loss %.2f W\n', ...
    t60*1e3, 30*Cdc*log(800/60)*1e3, 82e3*Cdc, 82e3*Cdc*log(800/60), 800^2/82e3);
cols = {C('green'), C('red')};
[f, ax] = newFig(2, [1 1]);
for k = 1:2
    plot(ax(1), res{k}.v.t*1e3, res{k}.v.y, 'Color', cols{k});
    s = res{k}.i; plot(ax(2), s.t*1e3, max(abs(s.y), 0.1), 'Color', cols{k}, 'LineWidth', 1.2);
end
set(ax(2), 'YScale', 'log', 'YTick', [1 10 100 1e3 1e4]); ylim(ax(2), [0.5 3e4]); xlim(ax(2), [0 500]); xlim(ax(1), [0 500]); ylim(ax(1), [-30 870]);
ylabel(ax(1), 'DC-link voltage (V)'); ylabel(ax(2), '|battery current| (A)'); xlabel(ax(2), 'time (ms)');
legend(ax(2), {'main contactor at 125 ms (5\tau)', 'main contactor at 10 ms (too early)'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
yline(ax(1), 60, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(1), 420, 85, '60 V', 'FontSize', 7.8, 'Color', C('gray'));
mark(ax(1), tc(2)*1e3, vcl(2), sprintf('%.0f V when the contactor closes', vcl(2)), 0.08, -0.05, C('red'));
mark(ax(1), 350 + t60*1e3, 60, sprintf('active discharge: < 60 V in %.1f ms', t60*1e3), -0.3, 0.45, C('blue'));
text(ax(2), 22, 30, sprintf('precharge %.0f A = 800 V / 50 \\Omega', ipre), 'FontSize', 8, 'Color', C('green'), 'FontWeight', 'bold');
mark(ax(2), tc(2)*1e3, ipk(2), sprintf('%.1f kA inrush: contactor weld risk', ipk(2)/1e3), 0.12, -0.04, C('red'));
text(ax(2), 132, 250, sprintf('%.0f A when K1 closes at 5\\tau', ipk(1)), 'FontSize', 8, 'Color', C('green'), 'FontWeight', 'bold');
text(ax(2), 205, 2.2, '20 A load 200-300 ms', 'FontSize', 7.8, 'Color', C('dark'));
ttl(f, 'Q16.15  Precharge of a 500 µF DC link from 800 V through 50 \Omega, then key-off discharge');
footer(f, m); exportFig(f, cfg, 'q16_15');
end

% =========================================================================
%  Q16.16  Phase-current shunt: Kelvin connection, shunt ESL and the matched RC filter
% =========================================================================
function q16(cfg)
m = newModel('q16_16_shunt_kelvin'); T = 10e-6; I = 150; tr = 75e-9; Rs = 0.5e-3; Ls = 0.5e-9;
add(m, 'Isrc', lib('CI')); w(m, 'Isrc:R2', 'GND:L1');
add(m, 'Rcu', lib('R'), 'R', '0.25e-3'); add(m, 'Lcu', lib('L'), 'l', '3e-9');
add(m, 'Rsh', lib('R'), 'R', sprintf('%.12g', Rs)); add(m, 'Lsh', lib('L'), 'l', sprintf('%.12g', Ls));
iMeas(m, 'i', 'Isrc:L1', 'Rcu:L1'); w(m, 'Rcu:R1', 'Lcu:L1'); w(m, 'Lcu:R1', 'Rsh:L1');
w(m, 'Rsh:R1', 'Lsh:L1'); w(m, 'Lsh:R1', 'GND:L1');
% RC filters: 1 = Kelvin, tau = Ls/Rs = 1 us;  2 = Kelvin, tau = 0.1 us;  3 = non-Kelvin, tau = 1 us
src = {'Rsh:L1', 'Rsh:L1', 'Rcu:L1'}; cf = [10e-9 1e-9 10e-9];
for k = 1:3
    rk = sprintf('Rf%d', k); ck = sprintf('Cf%d', k);
    add(m, rk, lib('R'), 'R', '100'); add(m, ck, lib('C'), 'c', sprintf('%.12g', cf(k)), 'c_unit', 'F');
    w(m, src{k}, [rk ':L1']); w(m, [rk ':R1'], [ck ':L1']); w(m, [ck ':R1'], 'GND:L1');
    vMeas(m, sprintf('vf%d', k), [ck ':L1'], 'GND:L1');
end
vMeas(m, 'vk', 'Rsh:L1', 'GND:L1'); vMeas(m, 'vnk', 'Rcu:L1', 'GND:L1');
drive(m, 'i', 'Isrc:R1', [0 0; 1e-6 0; 1e-6 + tr I; 7e-6 I; 7e-6 + tr 0; T 0], 'A');
setSim(m, T, 'MaxStep', '1e-10');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tg = {'i', 'vk', 'vnk', 'vf1', 'vf2', 'vf3'}; r = struct();
for k = 1:6, r.(tg{k}) = sig(o, tg{k}); end
if mean(r.i.y) < 0, for k = 1:6, r.(tg{k}).y = -r.(tg{k}).y; end, end
ideal = @(t) interp1(r.i.t, r.i.y, t)*Rs*1e3;          % mV
e1 = max(abs(r.vf1.y*1e3 - ideal(r.vf1.t)));
j = r.vf2.t > 1e-6 & r.vf2.t < 3e-6; pk2 = max(r.vf2.y(j))*1e3;
j = r.vf3.t > 6.5e-6 & r.vf3.t < 7e-6; dc3 = mean(r.vf3.y(j))*1e3;
fprintf('ideal %.1f mV; raw Kelvin spike %.2f V, non-Kelvin spike %.2f V (dc %.1f mV); matched RC max error %.2f mV; tau 0.1us peak %.0f mV; non-Kelvin filtered dc %.1f mV (+%.0f %%)\n', ...
    I*Rs*1e3, max(r.vk.y), max(r.vnk.y), I*0.75, e1, pk2, dc3, (dc3/(I*Rs*1e3) - 1)*100);
[f, ax] = newFig(3, [0.5 0.9 1]); us = @(s) s.t*1e6;
plot(ax(1), us(r.i), r.i.y, 'Color', C('blue')); ylim(ax(1), [-20 200]); set(ax(1), 'YTick', [0 150]); ylabel(ax(1), 'i (A)'); xlim(ax(1), [0 10]);
text(ax(1), 1.3, 110, '150 A in 75 ns = 2 A/ns', 'FontSize', 7.8, 'Color', C('blue'));
plot(ax(2), us(r.vnk), r.vnk.y, 'Color', C('red'), 'LineWidth', 1.2); plot(ax(2), us(r.vk), r.vk.y, 'Color', C('orange'), 'LineWidth', 1.2);
xlim(ax(2), [0 10]); ylim(ax(2), [-9 9]); ylabel(ax(2), 'raw sense voltage (V)');
legend(ax(2), {'non-Kelvin: pads + 0.25 mΩ, 3 nH copper', 'Kelvin: across the shunt only (0.5 nH ESL)'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
mark(ax(2), 1.03, max(r.vnk.y), sprintf('%.1f V spike', max(r.vnk.y)), 0.06, -0.05, C('red'));
mark(ax(2), 1.03, max(r.vk.y), sprintf('%.2f V spike', max(r.vk.y)), 0.1, -0.3, C('orange'));
plot(ax(3), us(r.i), r.i.y*Rs*1e3, ':', 'Color', C('dark'), 'LineWidth', 2.2);
plot(ax(3), us(r.vf3), r.vf3.y*1e3, 'Color', C('red')); plot(ax(3), us(r.vf2), r.vf2.y*1e3, 'Color', C('orange'));
plot(ax(3), us(r.vf1), r.vf1.y*1e3, 'Color', C('green'));
xlim(ax(3), [0 10]); ylim(ax(3), [-30 260]); ylabel(ax(3), 'filtered (mV)'); xlabel(ax(3), 'time (µs)');
legend(ax(3), {'ideal i × 0.5 mΩ', 'non-Kelvin + RC 1 µs', 'Kelvin + RC 0.1 µs', 'Kelvin + RC 1 µs = L/R (matched)'}, ...
    'Location', 'northeast', 'Box', 'on', 'Color', 'w');
mark(ax(3), 6.6, dc3, sprintf('%.0f mV: +%.0f %% (copper in path)', dc3, (dc3/(I*Rs*1e3) - 1)*100), -0.03, 0.22, C('red'));
mark(ax(3), 1.3, 250, sprintf('%.0f mV overshoot (off scale)', pk2), 0.12, 0.0, C('orange'));
mark(ax(3), 2.2, I*Rs*1e3, 'matched RC = ideal 75 mV', 0.0, -0.15, C('green'));
ttl(f, 'Q16.16  0.5 mΩ / 0.5 nH shunt at 2 A/ns: Kelvin connection and the L/R-matched RC filter');
footer(f, m); exportFig(f, cfg, 'q16_16');
end

% =========================================================================
%  Q16.17  800 V bus-voltage divider: stray capacitance, filter capacitor, compensation
% =========================================================================
function q17(cfg)
m = newModel('q16_17_bus_divider'); T = 60e-6; Rt = 4e6; Rb = 10e3; k0 = Rb/(Rt + Rb);
add(m, 'Vbus', lib('CV')); w(m, 'Vbus:R2', 'GND:L1'); add(m, 'Rsrc', lib('R'), 'R', '1');
add(m, 'Rt', lib('R'), 'R', sprintf('%.12g', Rt)); add(m, 'Rb', lib('R'), 'R', sprintf('%.12g', Rb));
add(m, 'Ct', lib('C'), 'c', '0.25e-12', 'c_unit', 'F', 'vc', sprintf('%.12g', 400*(1 - k0)), 'vc_unit', 'V', 'vc_specify', 'on', 'vc_priority', 'High');
add(m, 'Cb', lib('C'), 'c', '10e-12', 'c_unit', 'F', 'vc', sprintf('%.12g', 400*k0), 'vc_unit', 'V', 'vc_specify', 'on', 'vc_priority', 'High');
w(m, 'Vbus:L1', 'Rsrc:L1'); w(m, 'Rsrc:R1', 'Rt:L1'); w(m, 'Rt:R1', 'Rb:L1'); w(m, 'Rb:R1', 'GND:L1');
w(m, 'Rt:L1', 'Ct:L1'); w(m, 'Ct:R1', 'Rb:L1'); w(m, 'Rb:L1', 'Cb:L1'); w(m, 'Cb:R1', 'GND:L1');
vMeas(m, 'vo', 'Rb:L1', 'GND:L1'); vMeas(m, 'vb', 'Vbus:L1', 'GND:L1');
drive(m, 'v', 'Vbus:R1', [0 400; 5e-6 400; 6e-6 800; T 800], 'V');
setSim(m, T, 'MaxStep', '1e-8', 'RelTol', '1e-8');
cs = struct('ct', {0.25e-12, 0.25e-12, 2.5e-12}, 'cb', {10e-12, 1e-9, 1e-9});
lab = {'C_b = 10 pF (amplifier input only)', 'C_b = 1 nF filter', 'C_b = 1 nF + C_t = 2.5 pF (R_tC_t = R_bC_b)'};
res = cell(1, 3); vpk = zeros(1, 3); ts = vpk;
for k = 1:3
    set_param([m '/Ct'], 'c', sprintf('%.12g', cs(k).ct)); set_param([m '/Cb'], 'c', sprintf('%.12g', cs(k).cb));
    o = sim(m); v = sig(o, 'vo'); b = sig(o, 'vb');
    if mean(b.y) < 0, v.y = -v.y; b.y = -b.y; end
    res{k} = struct('v', v, 'b', b); vpk(k) = max(v.y);
    bad = find(abs(v.y - 800*k0) > 0.01*800*k0 & v.t > 5e-6, 1, 'last'); ts(k) = v.t(bad) - 5e-6;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('k0 1/%.1f, full scale %.3f V at 800 V; peak out %s V; settle to 1%% %s us; P divider %.3f W; tau case2 %.1f us\n', ...
    1/k0, 800*k0, num2str(vpk, '%.3f '), num2str(ts*1e6, '%.2f '), 800^2/(Rt + Rb), Rb*1e-9*1e6);
cols = {C('red'), C('orange'), C('green')};
[f, ax] = newFig(2, [0.45 1]);
plot(ax(1), res{1}.b.t*1e6, res{1}.b.y, 'Color', C('blue')); ylim(ax(1), [300 900]); xlim(ax(1), [0 40]); ylabel(ax(1), 'V_{bus} (V)');
text(ax(1), 7, 700, '400 → 800 V in 1 µs (test step)', 'FontSize', 7.8, 'Color', C('blue'));
for k = 1:3, plot(ax(2), res{k}.v.t*1e6, res{k}.v.y, 'Color', cols{k}); end
yline(ax(2), 800*k0, '--', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(2), 31, 800*k0 + 0.12, sprintf('%.3f V = 800 V / %.0f', 800*k0, 1/k0), 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(2), [0 40]); ylim(ax(2), [-0.9 3.1]); ylabel(ax(2), 'amplifier input (V)'); xlabel(ax(2), 'time (µs)');
legend(ax(2), lab, 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
text(ax(2), 6.4, 2.82, sprintf('\\uparrow spike to %.1f V (input range 0-2 V)', vpk(1)), 'FontSize', 7.8, 'Color', C('red'), 'FontWeight', 'bold');
v = res{2}.v; mark(ax(2), (ts(2) + 5e-6)*1e6, interp1(v.t, v.y, ts(2) + 5e-6), [sprintf('within 1 %% after %.0f µs ', ts(2)*1e6) '(\tau = R_bC_b = 10 µs)'], -0.25, -0.17, C('orange'));
ttl(f, 'Q16.17  800 V bus sense: 4 MΩ + 10 kΩ divider, 0.25 pF stray across the top resistor');
footer(f, m); exportFig(f, cfg, 'q16_17');
end

% =========================================================================
%  Q16.18  PWM-synchronous sampling of the phase current
% =========================================================================
function q18(cfg)
T = 0.03; ta = 0.01;
m = inv3_model('q16_18_sync_sampling', 0.9, 500e-6, T);
o = sim(m); s = sig(o, 'ia'); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[tu, iu] = unique(s.t); ia = @(t) interp1(tu, s.y(iu), t);
tt = linspace(ta, T, 400001)'; A = @(t) [sin(2*pi*50*t) cos(2*pi*50*t) ones(size(t))];
c = A(tt)\ia(tt); fund = @(t) A(t)*c;
rip = ia(tt) - fund(tt);
sch = {(ta:50e-6:T)', (ta:50e-6:T)' + 12.5e-6, (ta:1/13.7e3:T)'};
lab = {'synchronous: at the PWM-period centres (20 kHz)', 'synchronous but 12.5 µs late', 'free-running 13.7 kHz'};
er = zeros(2, 3); E = cell(1, 3);
for k = 1:3
    t = sch{k}(sch{k} <= T); E{k} = struct('t', t, 'e', ia(t) - fund(t));
    er(:, k) = [sqrt(mean(E{k}.e.^2)); max(abs(E{k}.e))];
end
fprintf('fundamental %.1f A pk; ripple pk-pk %.1f A; sample error rms %s A, max %s A\n', hypot(c(1), c(2)), ...
    max(rip) - min(rip), num2str(er(1, :), '%.2f '), num2str(er(2, :), '%.2f '));
cols = {C('green'), C('red'), C('orange')};
[f, ax] = newFig(2, [1 1]);
[~, jp] = max(fund(tt(tt < 0.03))); t0 = tt(jp) - 0.25e-3; t1 = t0 + 0.5e-3; j = s.t >= t0 & s.t <= t1;
plot(ax(1), (s.t(j) - t0)*1e6, s.y(j), 'Color', [0.6 0.62 0.66], 'LineWidth', 1.0);
tf_ = linspace(t0, t1, 400)'; plot(ax(1), (tf_ - t0)*1e6, fund(tf_), '--', 'Color', C('dark'), 'LineWidth', 1.4);
for k = 1:2
    t = sch{k}(sch{k} >= t0 & sch{k} <= t1); plot(ax(1), (t - t0)*1e6, ia(t), 'o', 'Color', cols{k}, 'MarkerFaceColor', cols{k}, 'MarkerSize', 5);
end
xlim(ax(1), [0 500]); ylabel(ax(1), 'phase current (A)'); xlabel(ax(1), 'time near the current peak (µs)');
yl = ylim(ax(1)); ylim(ax(1), [yl(1) - 0.35*diff(yl) yl(2) + 0.05*diff(yl)]);
legend(ax(1), {'i_a with PWM ripple', '50 Hz fundamental', 'samples at period centres', 'samples 12.5 µs late'}, ...
    'Location', 'south', 'Box', 'on', 'Color', 'w', 'NumColumns', 2);
for k = 1:3
    plot(ax(2), (E{k}.t - ta)*1e3, E{k}.e, '.', 'Color', cols{k}, 'MarkerSize', 7);
end
xlim(ax(2), [0 20]); ylim(ax(2), [-1.3 1.6]*max(er(2, :))); ylabel(ax(2), 'sample − fundamental (A)'); xlabel(ax(2), 'time (ms), one 50 Hz cycle');
legend(ax(2), arrayfun(@(k) sprintf('%s: %.2f A rms', lab{k}, er(1, k)), 1:3, 'UniformOutput', false), 'Location', 'north', 'Box', 'on', 'Color', 'w', 'FontSize', 7.5);
ttl(f, 'Q16.18  Sampling the phase current: 400 V, m = 0.9, 10 kHz SPWM, 0.88 mH motor phase');
footer(f, 'q16_18_sync_sampling'); exportFig(f, cfg, 'q16_18');
end

% =========================================================================
%  Q16.19  Low-side leg shunt: amplifier settling vs the sampling window
% =========================================================================
function q19(cfg)
m = newModel('q16_19_leg_shunt_settling'); T = 12e-6; t0 = 1e-6; V0 = 0.15; dt = 0.5e-9;
add(m, 'Vsh', lib('CV')); w(m, 'Vsh:R2', 'GND:L1');
add(m, 'Rf', lib('R'), 'R', '100'); add(m, 'Cf', lib('C'), 'c', '330e-12', 'c_unit', 'F');
w(m, 'Vsh:L1', 'Rf:L1'); w(m, 'Rf:R1', 'Cf:L1'); w(m, 'Cf:R1', 'GND:L1');
add(m, 'VSb', lib('VS')); w(m, 'VSb:L1', 'Cf:L1'); w(m, 'VSb:R2', 'GND:L1');      % ideal buffer
add(m, 'Vamp', lib('CV')); w(m, 'VSb:R1', 'Vamp:R1'); w(m, 'Vamp:R2', 'GND:L1');
add(m, 'La', lib('L'), 'l', '253e-6'); add(m, 'Ca', lib('C'), 'c', '100e-12', 'c_unit', 'F'); add(m, 'Ra', lib('R'), 'R', '1125');
w(m, 'Vamp:L1', 'La:L1'); w(m, 'La:R1', 'Ca:L1'); w(m, 'Ca:R1', 'GND:L1'); w(m, 'La:R1', 'Ra:L1'); w(m, 'Ra:R1', 'GND:L1');
vMeas(m, 'vin', 'Vsh:L1', 'GND:L1'); vMeas(m, 'vo', 'Ca:L1', 'GND:L1');
t = (0:dt:T)';
wave = @(W) V0*min(max((t - t0)/20e-9, 0), 1).*(t < t0 + W) + V0*max(1 - (t - t0 - W)/20e-9, 0).*(t >= t0 + W) ...
    + 0.06*exp(-(t - t0)/150e-9).*sin(2*pi*20e6*(t - t0)).*(t >= t0);
drive(m, 'v', 'Vsh:R1', [t wave(10e-6)], 'V');
setSim(m, T, 'MaxStep', '2e-9');
hws = get_param(m, 'ModelWorkspace');
Wv = [10e-6 2.4e-6 0.8e-6]; res = cell(1, 3); err = zeros(1, 3);
for k = 1:3
    assignin(hws, 'u_v', [t wave(Wv(k))]);
    o = sim(m); vi = sig(o, 'vin'); vo = sig(o, 'vo');
    if mean(vi.y) < 0, vi.y = -vi.y; end
    if mean(vo.y) < 0, vo.y = -vo.y; end
    res{k} = struct('vi', vi, 'vo', vo); err(k) = (interp1(vo.t, vo.y, t0 + Wv(k)/2)/V0 - 1)*100;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
vo = res{1}.vo; j = vo.t > t0 & vo.t < t0 + 10e-6;
bad = find(abs(vo.y(j) - V0) > 0.01*V0, 1, 'last'); tj = vo.t(j); tset = tj(bad) - t0;
Ww = linspace(0.3e-6, 10e-6, 300); ew = (interp1(vo.t, vo.y, t0 + Ww/2)/V0 - 1)*100;
fprintf('settle to 1%% %.2f us (min window %.2f us, m max %.3f at 10 kHz); error at centre for W = %s us: %s %%\n', tset*1e6, 2*tset*1e6, ...
    1 - 2*2*tset/100e-6, num2str(Wv*1e6, '%.1f '), num2str(err, '%.1f '));
cols = {C('green'), C('orange'), C('red')};
[f, ax] = newFig(2, [1 0.8]);
plot(ax(1), (res{1}.vi.t - t0)*1e6, res{1}.vi.y*1e3, 'Color', [0.7 0.72 0.75], 'LineWidth', 0.9);
for k = 1:3
    s = res{k}.vo; plot(ax(1), (s.t - t0)*1e6, s.y*1e3, 'Color', cols{k});
end
for k = 1:3
    s = res{k}.vo; ts_ = t0 + Wv(k)/2; mark(ax(1), Wv(k)/2*1e6, interp1(s.t, s.y, ts_)*1e3, sprintf('W = %.1f µs: %+.1f %%', Wv(k)*1e6, err(k)), 0.03 + 0.03*(k == 2), 0.13*(k < 3) - 0.3*(k == 3), cols{k});
end
xlim(ax(1), [-0.5 10.5]); ylim(ax(1), [-190 250]); ylabel(ax(1), 'shunt / amplifier output (mV)'); xlabel(ax(1), 'time from low-side turn-on (µs); dot = ADC sample at the window centre');
legend(ax(1), [{'shunt voltage (150 mV + edge ring)'}, arrayfun(@(x) sprintf('amplifier out, window %.1f µs', x*1e6), Wv, 'UniformOutput', false)], ...
    'Location', 'southeast', 'Box', 'on', 'Color', 'w', 'NumColumns', 2);
plot(ax(2), Ww*1e6, ew, 'Color', C('blue')); yline(ax(2), 0, '-', 'Color', C('gray'), 'HandleVisibility', 'off');
yline(ax(2), [-1 1], ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(2), [0 10]); ylim(ax(2), [-60 30]); ylabel(ax(2), 'error at sample (%)'); xlabel(ax(2), 'low-side on-time W (µs);  W = 100 µs × (1 − m)/2 at the current peak');
mark(ax(2), 2*tset*1e6, interp1(Ww, ew, 2*tset), sprintf('W_{min} = %.1f µs for 1 %%  (m ≤ %.2f)', 2*tset*1e6, 1 - 4*tset/100e-6), 0.06, -0.35, C('blue'));
ttl(f, 'Q16.19  Low-side leg shunt (150 A × 1 mΩ) through RC + 1 MHz amplifier: is the sample settled?');
footer(f, m); exportFig(f, cfg, 'q16_19');
end

% =========================================================================
%  Q16.20  Overcurrent trip: hardware comparator vs the ADC / software path
% =========================================================================
function q20(cfg)
m = newModel('q16_20_overcurrent_trip'); T = 150e-6; L = 50e-6; R = 0.05; V = 800; Ith = 600;
add(m, 'Vb', lib('V'), 'v0', num2str(V)); w(m, 'Vb:R1', 'GND:L1');
add(m, 'S', lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-9'); w(m, 'Vb:L1', 'S:L1');
add(m, 'D', lib('D'), 'Vf', '0.8', 'Ron', '1e-3', 'Goff', '1e-9'); w(m, 'D:L1', 'GND:L1'); w(m, 'D:R1', 'S:R2');
add(m, 'Lf', lib('L'), 'l', sprintf('%.12g', L)); add(m, 'Rf', lib('R'), 'R', num2str(R));
iMeas(m, 'i', 'S:R2', 'Lf:L1'); w(m, 'Lf:R1', 'Rf:L1'); w(m, 'Rf:R1', 'GND:L1');
drive(m, 's', 'S:R1', [0 1; 1 1], '1');
setSim(m, T, 'MaxStep', '1e-7'); hws = get_param(m, 'ModelWorkspace');
tc = -L/R*log(1 - Ith*R/V);
bud = [1 0 0 0; 0 0 2 5; 0 50 2 5]*1e-6;      % comparator+driver | wait for sample | amplifier+filter | ADC+software
td = sum(bud, 2)'; res = cell(1, 3); ipk = zeros(1, 3);
for k = 1:3
    assignin(hws, 'u_s', [0 1; tc + td(k) 1; tc + td(k) + 1e-8 0; 1 0]);
    o = sim(m); s = sig(o, 'i'); if mean(s.y) < 0, s.y = -s.y; end
    res{k} = s; ipk(k) = max(s.y);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('di/dt %.1f A/us; crossing %.1f us; trip delay %s us; peak %s A\n', V/L/1e6, tc*1e6, num2str(td*1e6, '%.0f '), num2str(ipk, '%.0f '));
cols = {C('green'), C('orange'), C('red')};
lab = {'hardware comparator (1 µs)', 'ADC path, sample right after crossing (7 µs)', 'ADC path, worst case (57 µs)'};
[f, ax] = newFig(2, [1 0.6]);
for k = 3:-1:1, plot(ax(1), res{k}.t*1e6, res{k}.y, 'Color', cols{k}); end
yline(ax(1), Ith, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(1), 2, Ith + 70, 'trip threshold 600 A', 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(1), [0 150]); ylim(ax(1), [0 1900]); ylabel(ax(1), 'phase current (A)'); xlabel(ax(1), 'time from the fault (µs)');
legend(ax(1), lab(3:-1:1), 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
for k = 1:3
    [~, j] = max(res{k}.y); mark(ax(1), res{k}.t(j)*1e6, ipk(k), sprintf('%.0f A', ipk(k)), 0.05, 0.02 + 0.04*(k == 3) - 0.1*(k == 1), cols{k});
end
b = barh(ax(2), 1:3, bud*1e6, 'stacked', 'BarWidth', 0.55);
bc = {C('green'), [0.75 0.77 0.8], C('blue'), C('orange')}; for k = 1:4, b(k).FaceColor = bc{k}; b(k).EdgeColor = 'none'; end
set(ax(2), 'YTick', 1:3, 'YTickLabel', {'comparator', 'ADC, best', 'ADC, worst'}, 'YDir', 'reverse');
xlim(ax(2), [0 62]); xlabel(ax(2), 'delay from threshold crossing to gate-off (µs)');
legend(ax(2), {'comparator + driver', 'wait for next 20 kHz sample', 'isolated amp + filter', 'ADC + software'}, 'Location', 'southeast', 'Box', 'on', 'Color', 'w', 'NumColumns', 2, 'FontSize', 7.5);
ttl(f, 'Q16.20  Phase-to-ground fault, 800 V into 50 µH (16 A/µs): how fast does each path trip?');
footer(f, m); exportFig(f, cfg, 'q16_20');
end

% =========================================================================
%  Q16.21  Current-loop bandwidth vs the PWM / computation delay
% =========================================================================
function q21(cfg)
m = newModel('q16_21_current_loop'); T = 3.5e-3; L = 0.2e-3; R = 0.02; Td = 150e-6; t0 = 0.5e-3; I = 100;
add(m, 'Vinv', lib('CV')); w(m, 'Vinv:R2', 'GND:L1');
add(m, 'Rs', lib('R'), 'R', num2str(R)); add(m, 'Ls', lib('L'), 'l', sprintf('%.12g', L));
w(m, 'Vinv:L1', 'Rs:L1'); w(m, 'Rs:R1', 'Ls:L1'); iMeas(m, 'i', 'Ls:R1', 'GND:L1');
add(m, 'Ref', 'simulink/Sources/Step', 'Time', num2str(t0), 'After', num2str(I));
add(m, 'Err', 'simulink/Math Operations/Sum', 'Inputs', '+-');
add(m, 'Kp', 'simulink/Math Operations/Gain', 'Gain', 'Kp');
add(m, 'Ki', 'simulink/Math Operations/Gain', 'Gain', 'Ki');
add(m, 'Int', 'simulink/Continuous/Integrator');
add(m, 'PI', 'simulink/Math Operations/Sum', 'Inputs', '++');
add(m, 'Dly', 'simulink/Continuous/Transport Delay', 'DelayTime', 'Td', 'BufferSize', '200000');
add(m, 'Sg', 'simulink/Math Operations/Gain', 'Gain', 'sg');
add(m, 'S2PS_v', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V');
cn = {'Ref/1', 'Err/1'; 'PS2S_i/1', 'Err/2'; 'Err/1', 'Kp/1'; 'Err/1', 'Ki/1'; 'Ki/1', 'Int/1'; 'Kp/1', 'PI/1'; 'Int/1', 'PI/2'; ...
      'PI/1', 'Dly/1'; 'Dly/1', 'Sg/1'; 'Sg/1', 'S2PS_v/1'};
for k = 1:size(cn, 1), add_line(m, cn{k, 1}, cn{k, 2}, 'autorouting', 'on'); end
w(m, 'S2PS_v:R1', 'Vinv:R1'); logSig(m, 'v', 'Dly/1');
setSim(m, T, 'MaxStep', '2e-6'); hws = get_param(m, 'ModelWorkspace');
assignin(hws, 'Td', Td); assignin(hws, 'sg', 1);
fc = [300 600 1200]; res = cell(1, 3); os = zeros(1, 3); tr = os; pm = 90 - 360*fc*Td;
for k = 1:3
    wc = 2*pi*fc(k); assignin(hws, 'Kp', wc*L); assignin(hws, 'Ki', wc*R);
    o = sim(m); s = sig(o, 'i');
    if k == 1 && (max(abs(s.y)) > 5*I || s.y(end) < 0), assignin(hws, 'sg', -1); o = sim(m); s = sig(o, 'i'); end
    v = sig(o, 'v'); res{k} = struct('i', s, 'v', v);
    os(k) = (max(s.y) - I)/I*100; j = s.t > t0;
    tr(k) = s.t(find(j & s.y >= 0.9*I, 1)) - s.t(find(j & s.y >= 0.1*I, 1));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('fc %s Hz: PM %s deg, overshoot %s %%, rise 10-90 %s us, Kp*I %s V\n', num2str(fc), num2str(pm, '%.0f '), ...
    num2str(os, '%.1f '), num2str(tr*1e6, '%.0f '), num2str(2*pi*fc*L*I, '%.0f '));
cols = {C('green'), C('orange'), C('red')};
[f, ax] = newFig(2, [1 0.7]);
plot(ax(1), [-0.2 0 0 3]*1, [0 0 I I], '--', 'Color', C('gray'), 'LineWidth', 1);
for k = 1:3, plot(ax(1), (res{k}.i.t - t0)*1e3, res{k}.i.y, 'Color', cols{k}); end
xlim(ax(1), [-0.2 3]); ylim(ax(1), [-10 175]); ylabel(ax(1), 'd-axis current (A)'); xlabel(ax(1), 'time from the 100 A reference step (ms)');
legend(ax(1), [{'reference'}, arrayfun(@(k) sprintf('f_c = %d Hz  (PM %.0f°)', fc(k), pm(k)), 1:3, 'UniformOutput', false)], 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
for k = 2:3
    [mx, j] = max(res{k}.i.y); mark(ax(1), (res{k}.i.t(j) - t0)*1e3, mx, sprintf('%+.0f %% overshoot', os(k)), 0.06, 0.1 - 0.04*(k == 3), cols{k});
end
j = find(res{1}.i.t > t0 & res{1}.i.y >= 0.9*I, 1); mark(ax(1), (res{1}.i.t(j) - t0)*1e3, 0.9*I, sprintf('no overshoot, 10-90 %% in %.2f ms', tr(1)*1e3), 0.04, -0.3, cols{1});
for k = 1:3, plot(ax(2), (res{k}.v.t - t0)*1e3, res{k}.v.y*sign(mean(res{k}.v.y(res{k}.v.t > t0 + 2e-3))), 'Color', cols{k}); end
yline(ax(2), 230, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(2), 1.6, 265, 'linear limit ≈ V_{DC}/√3 = 230 V at 400 V', 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(2), [-0.2 3]); ylim(ax(2), [-220 300]); ylabel(ax(2), 'voltage command (V)'); xlabel(ax(2), 'time (ms);  plant 0.2 mH + 20 mΩ, delay 1.5·T_s = 150 µs at 10 kHz');
ttl(f, 'Q16.21  PI current loop with 1.5-sample PWM delay: how high can the bandwidth go?');
footer(f, m); exportFig(f, cfg, 'q16_21');
end

% =========================================================================
%  Q16.22  Resolver: RC input filters and the angle error from mismatch
% =========================================================================
function q22(cfg)
m = newModel('q16_22_resolver'); fe = 10e3; Ve = 4; kr = 0.5; fel = 100; T = 1/fel; dt = 1e-6;
t = (0:dt:T + 1e-4)'; th = 2*pi*fel*t; ex = Ve*sin(2*pi*fe*t);
add(m, 'Vex', lib('CV')); add(m, 'Rex', lib('R'), 'R', '50'); w(m, 'Vex:R2', 'GND:L1'); w(m, 'Vex:L1', 'Rex:L1'); w(m, 'Rex:R1', 'GND:L1');
drive(m, 'e', 'Vex:R1', [t ex], 'V');
ch = {'s', 'c'}; wav = {kr*ex.*sin(th), kr*ex.*cos(th)};
for k = 1:2
    n = ch{k}; add(m, ['V' n], lib('CV')); w(m, ['V' n ':R2'], 'GND:L1');
    add(m, ['R' n], lib('R'), 'R', '1000'); add(m, ['C' n], lib('C'), 'c', '10e-9', 'c_unit', 'F');
    w(m, ['V' n ':L1'], ['R' n ':L1']); w(m, ['R' n ':R1'], ['C' n ':L1']); w(m, ['C' n ':R1'], 'GND:L1');
    drive(m, n, ['V' n ':R1'], [t wav{k}], 'V'); vMeas(m, ['v' n], ['C' n ':L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '1e-6');
Cc = [10e-9 10.1e-9 11e-9]; res = cell(1, 3); epk = zeros(1, 3); eoff = epk;
tk = ((0:floor(T*fe) - 1)' + 0.25)/fe; tk = tk(tk > 2e-4); thk = 2*pi*fel*tk;
for k = 1:3
    set_param([m '/Cc'], 'c', sprintf('%.12g', Cc(k)));
    o = sim(m); vs = sig(o, 'vs'); vc = sig(o, 'vc');
    S = interp1(vs.t, vs.y, tk); Co = interp1(vc.t, vc.y, tk);
    if k == 1, sgs = sign(S(round(end/4))); sgc = sign(Co(1)); end
    S = S*sgs; Co = Co*sgc; vs.y = vs.y*sgs; vc.y = vc.y*sgc;
    e = angle(exp(1i*(atan2(S, Co) - thk)))*180/pi;
    res{k} = struct('vs', vs, 'vc', vc, 'S', S, 'Co', Co, 'e', e); eoff(k) = mean(e); epk(k) = max(abs(e - mean(e)));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('C_cos %s nF: angle error offset %s deg, ripple pk %s deg (fc %.1f kHz)\n', num2str(Cc*1e9, '%.1f '), num2str(eoff, '%.3f '), num2str(epk, '%.3f '), 1/(2*pi*1e3*10e-9)/1e3);
[f, ax] = newFig(2, [1 0.9]);
r = res{1};
plot(ax(1), r.vs.t*1e3, r.vs.y, 'Color', [C('blue') 0.55], 'LineWidth', 0.5);
plot(ax(1), r.vc.t*1e3, r.vc.y, 'Color', [C('orange') 0.55], 'LineWidth', 0.5);
plot(ax(1), tk*1e3, r.S, '.', 'Color', C('blue'), 'MarkerSize', 7); plot(ax(1), tk*1e3, r.Co, '.', 'Color', C('orange'), 'MarkerSize', 7);
xlim(ax(1), [0 10]); ylim(ax(1), [-2.6 2.6]); ylabel(ax(1), 'filtered winding (V)'); xlabel(ax(1), 'time (ms);  10 kHz excitation, 100 Hz electrical (one revolution shown); dots = sample at each excitation peak');
legend(ax(1), {'SIN winding after 1 kΩ / 10 nF', 'COS winding after 1 kΩ / 10 nF', 'SIN samples', 'COS samples'}, 'Location', 'southoutside', 'Box', 'on', 'Color', 'w', 'NumColumns', 4);
cols = {C('green'), C('blue'), C('red')};
for k = 1:3, plot(ax(2), thk*180/pi, res{k}.e, 'Color', cols{k}); end
xlim(ax(2), [0 360]); ylim(ax(2), [-2.2 2.2]); set(ax(2), 'XTick', 0:45:360);
ylabel(ax(2), 'angle error (° electrical)'); xlabel(ax(2), 'rotor angle θ (° electrical)');
legend(ax(2), arrayfun(@(k) sprintf('COS filter C = %.1f nF (%+.0f %%)', Cc(k)*1e9, (Cc(k)/10e-9 - 1)*100), 1:3, 'UniformOutput', false), 'Location', 'southoutside', 'Box', 'on', 'Color', 'w', 'NumColumns', 3);
[~, j] = max(res{3}.e); mark(ax(2), thk(j)*180/pi, res{3}.e(j), sprintf('±%.2f° (+10 %% C mismatch)', epk(3)), 0.05, 0.05, C('red'));
[~, j] = max(res{2}.e); mark(ax(2), thk(j)*180/pi, res{2}.e(j), sprintf('±%.2f° (+1 %%, C0G)', epk(2)), 0.12, 0.25, C('blue'));
ttl(f, 'Q16.22  Resolver: SIN/COS through RC filters, sampled at the excitation peak, angle = atan2');
footer(f, m); exportFig(f, cfg, 'q16_22');
end

% =========================================================================
%  Q16.23  Encoder line: switch-node dv/dt into single-ended vs RS-422
% =========================================================================
function q23(cfg)
m = newModel('q16_23_encoder_line'); T = 100e-6; dt = 2e-9; t = (0:dt:T)';
clip = @(x) min(max(x, 0), 1);
sn = 800*clip((t - 35e-6)/16e-9) - 800*clip((t - 65e-6)/16e-9);
enc = movmean(5*double(mod(t*50e3, 1) < 0.5), 10);
add(m, 'Vsn', lib('CV')); w(m, 'Vsn:R2', 'GND:L1'); drive(m, 'sn', 'Vsn:R1', [t sn], 'V'); vMeas(m, 'sn', 'Vsn:L1', 'GND:L1');
nm = {'se', 'p', 'n'}; src = {enc, enc, 5 - enc}; cc = {'2e-12', '2e-12', '2.1e-12'};
for k = 1:3
    n = nm{k}; add(m, ['V' n], lib('CV')); w(m, ['V' n ':R2'], 'GND:L1'); drive(m, n, ['V' n ':R1'], [t src{k}], 'V');
    add(m, ['Rd' n], lib('R'), 'R', '50'); add(m, ['Lw' n], lib('L'), 'l', '1e-6');
    add(m, ['Cw' n], lib('C'), 'c', '500e-12', 'c_unit', 'F'); add(m, ['Ck' n], lib('C'), 'c', cc{k}, 'c_unit', 'F');
    w(m, ['V' n ':L1'], ['Rd' n ':L1']); w(m, ['Rd' n ':R1'], ['Lw' n ':L1']); w(m, ['Lw' n ':R1'], ['Cw' n ':L1']); w(m, ['Cw' n ':R1'], 'GND:L1');
    w(m, 'Vsn:L1', ['Ck' n ':L1']); w(m, ['Ck' n ':R1'], ['Lw' n ':R1']);
end
add(m, 'Rin', lib('R'), 'R', '10e3'); w(m, 'Lwse:R1', 'Rin:L1'); w(m, 'Rin:R1', 'GND:L1');
add(m, 'Rt', lib('R'), 'R', '120'); w(m, 'Lwp:R1', 'Rt:L1'); w(m, 'Rt:R1', 'Lwn:R1');
vMeas(m, 'se', 'Lwse:R1', 'GND:L1'); vMeas(m, 'd', 'Lwp:R1', 'Lwn:R1');
setSim(m, T, 'MaxStep', '2e-9');
o = sim(m); se = sig(o, 'se'); d = sig(o, 'd'); s = sig(o, 'sn');
if mean(s.y) < 0, s.y = -s.y; end
if max(se.y) < 2, se.y = -se.y; end
if interp1(d.t, d.y, 5e-6) < 0, d.y = -d.y; end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
lse = se.y > 1.65; ese = sum(abs(diff(lse(se.t > 1e-6)))); fprintf('ideal edges after 1 us: %d\n', sum(abs(diff(enc(t > 1e-6) > 2.5))));
j0 = find(d.t > 1e-6, 1); st = d.y(j0) > 0; ed = 0; for j = j0 + 1:numel(d.y), if st && d.y(j) < -0.2, st = false; ed = ed + 1; elseif ~st && d.y(j) > 0.2, st = true; ed = ed + 1; end, end
w1 = se.t > 34e-6 & se.t < 37e-6; w2 = se.t > 64e-6 & se.t < 67e-6;
dd1 = d.t > 34e-6 & d.t < 37e-6; dd2 = d.t > 64e-6 & d.t < 67e-6;
fprintf('single-ended: spike to %.2f V (line low), dip to %.2f V (line high), edges %d (ideal 10); diff: disturbance %.3f / %.3f V on +/-%.2f V, edges %d\n', ...
    max(se.y(w1)), min(se.y(w2)), ese, max(abs(d.y(dd1) - interp1(d.t, d.y, 34e-6))), max(abs(d.y(dd2) - interp1(d.t, d.y, 64e-6))), max(d.y(d.t > 5e-6 & d.t < 9e-6)), ed);
[f, ax] = newFig(3, [0.45 1 1]);
plot(ax(1), s.t*1e6, s.y, 'Color', C('gray')); ylim(ax(1), [-100 950]); xlim(ax(1), [0 100]); ylabel(ax(1), 'SW node (V)'); set(ax(1), 'YTick', [0 800]);
text(ax(1), 37, 600, '800 V in 16 ns = 50 V/ns', 'FontSize', 7.8, 'Color', C('gray'));
plot(ax(2), se.t*1e6, se.y, 'Color', C('red')); yline(ax(2), 1.65, '--', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(2), 1, 2.2, 'logic threshold 1.65 V', 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(2), [0 100]); ylim(ax(2), [-3 6.5]); ylabel(ax(2), 'single-ended rx (V)');
[mx, j] = max(se.y(w1)); tt = se.t(w1); mark(ax(2), tt(j)*1e6, mx, sprintf('%.1f V spike in the low state → false edge', mx), -0.04, 0.15, C('red'));
[mn, j] = min(se.y(w2)); tt = se.t(w2); mark(ax(2), tt(j)*1e6, mn, sprintf('dip to %.1f V', mn), 0.04, -0.22, C('red'));
plot(ax(3), d.t*1e6, d.y, 'Color', C('green')); yline(ax(3), [-0.2 0.2], ':', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(3), 1, 0.75, 'RS-422 receiver ±200 mV', 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(3), [0 100]); ylim(ax(3), [-7 7]); ylabel(ax(3), 'differential rx (V)'); xlabel(ax(3), 'time (µs);  50 kHz encoder A channel, 50 Ω driver, 1 µH + 500 pF line, 2 pF coupling (2.1 pF on the − wire)');
dv = d.y(dd1); tt = d.t(dd1); [~, j] = max(abs(dv - dv(1))); mark(ax(3), tt(j)*1e6, dv(j), sprintf('only the 5 %% coupling mismatch gets through: %.2f V on a ±%.1f V signal', abs(dv(j) - dv(1)), abs(dv(1))), 0.05, 0.3, C('green'));
ttl(f, 'Q16.23  Encoder line next to the inverter: single-ended vs differential (RS-422) under 50 V/ns');
footer(f, m); exportFig(f, cfg, 'q16_23');
end

% =========================================================================
%  Q16.24  Hall sensor: pull-up + RC filter delay -> commutation angle error
% =========================================================================
function q24(cfg)
m = newModel('q16_24_hall_filter'); T = 3e-3; fel = 400; dt = 1e-6; t = (0:dt:T)';
add(m, 'V5', lib('V'), 'v0', '5'); w(m, 'V5:R1', 'GND:L1');
add(m, 'Rpu', lib('R'), 'R', '10e3'); w(m, 'V5:L1', 'Rpu:L1');
add(m, 'S', lib('SW'), 'R_closed', '10', 'G_open', '1e-9'); w(m, 'Rpu:R1', 'S:L1'); w(m, 'S:R2', 'GND:L1');
add(m, 'Rf', lib('R'), 'R', '10e3'); add(m, 'Cf', lib('C'), 'c', '4.7e-9', 'c_unit', 'F');
w(m, 'Rpu:R1', 'Rf:L1'); w(m, 'Rf:R1', 'Cf:L1'); w(m, 'Cf:R1', 'GND:L1');
drive(m, 'h', 'S:R1', [t double(mod(t*fel + 0.1, 1) < 0.5)], '1');
vMeas(m, 'out', 'Rpu:R1', 'GND:L1'); vMeas(m, 'in', 'Cf:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-6');
Cv_ = [4.7e-9 1e-9]; res = cell(1, 2); tdr = zeros(1, 2); tdf = tdr; tr0 = 1e-3; tf0 = 2.25e-3;
for k = 1:2
    set_param([m '/Cf'], 'c', sprintf('%.12g', Cv_(k)));
    o = sim(m); vo = sig(o, 'out'); vi = sig(o, 'in');
    if max(vo.y) < 0, vo.y = -vo.y; vi.y = -vi.y; end
    res{k} = struct('vo', vo, 'vi', vi);
    tdr(k) = vi.t(find(vi.t > tr0 & vi.y >= 3.0, 1)) - tr0; tdf(k) = vi.t(find(vi.t > tf0 & vi.y <= 2.0, 1)) - tf0;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('C %s nF: rising delay %s us, falling %s us; angle at 400 Hz: %s / %s deg\n', num2str(Cv_*1e9, '%.1f '), num2str(tdr*1e6, '%.1f '), ...
    num2str(tdf*1e6, '%.1f '), num2str(360*fel*tdr, '%.1f '), num2str(360*fel*tdf, '%.1f '));
[f, ax] = newFig(2, [1 0.8]);
plot(ax(1), res{1}.vo.t*1e3, res{1}.vo.y, 'Color', [0.6 0.62 0.65]);
plot(ax(1), res{1}.vi.t*1e3, res{1}.vi.y, 'Color', C('red')); plot(ax(1), res{2}.vi.t*1e3, res{2}.vi.y, 'Color', C('green'));
yline(ax(1), [3 2], '--', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(1), 0.05, 3.25, 'Schmitt V_{T+} = 3.0 V', 'FontSize', 7.8, 'Color', C('gray')); text(ax(1), 0.05, 1.75, 'V_{T−} = 2.0 V', 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(1), [0 3]); ylim(ax(1), [-0.4 6.4]); ylabel(ax(1), 'Hall signal (V)'); xlabel(ax(1), 'time (ms);  400 Hz electrical = 6000 rpm with 4 pole pairs');
legend(ax(1), {'open-collector output (10 kΩ pull-up)', 'MCU pin, 10 kΩ + 4.7 nF', 'MCU pin, 10 kΩ + 1 nF'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
mark(ax(1), (tr0 + tdr(1))*1e3, 3, sprintf('rising: +%.0f µs', tdr(1)*1e6), 0.06, 0.2, C('red'));
mark(ax(1), (tf0 + tdf(1))*1e3, 2, sprintf('falling: +%.0f µs', tdf(1)*1e6), 0.05, -0.2, C('red'));
fq = linspace(0, 1000, 200); lc = {C('red'), C('green')};
for k = 1:2
    plot(ax(2), fq, 360*fq*tdr(k), '-', 'Color', lc{k}); plot(ax(2), fq, 360*fq*tdf(k), '--', 'Color', lc{k});
end
xlim(ax(2), [0 1000]); ylim(ax(2), [0 35]); ylabel(ax(2), 'commutation lag (° el.)'); xlabel(ax(2), 'electrical frequency (Hz)');
legend(ax(2), {'4.7 nF, rising edge', '4.7 nF, falling edge', '1 nF, rising edge', '1 nF, falling edge'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w', 'NumColumns', 2);
mark(ax(2), 400, 360*400*tdr(1), sprintf('%.1f° at 400 Hz', 360*400*tdr(1)), 0.06, 0.1, C('red'));
mark(ax(2), 400, 360*400*tdr(2), sprintf('%.1f°', 360*400*tdr(2)), 0.06, 0.08, C('green'));
ttl(f, 'Q16.24  Hall sensor through pull-up + RC noise filter: delay becomes commutation angle error');
footer(f, m); exportFig(f, cfg, 'q16_24');
end

% =========================================================================
%  Q16.25  Back-EMF zero-crossing: divider + RC filter phase lag vs speed
% =========================================================================
function q25(cfg)
m = newModel('q16_25_bemf_zc'); Rt = 390e3; Rb = 10e3; Cb = 10e-9; tau = Rt*Rb/(Rt + Rb)*Cb; k = Rb/(Rt + Rb);
add(m, 'Vph', lib('CV')); w(m, 'Vph:R2', 'GND:L1');
add(m, 'Rt', lib('R'), 'R', num2str(Rt)); add(m, 'Rb', lib('R'), 'R', num2str(Rb)); add(m, 'Cb', lib('C'), 'c', '10e-9', 'c_unit', 'F');
w(m, 'Vph:L1', 'Rt:L1'); w(m, 'Rt:R1', 'Rb:L1'); w(m, 'Rb:R1', 'GND:L1'); w(m, 'Rt:R1', 'Cb:L1'); w(m, 'Cb:R1', 'GND:L1');
vMeas(m, 'vf', 'Cb:L1', 'GND:L1'); vMeas(m, 'vp', 'Vph:L1', 'GND:L1');
fq = [50 100 200 400 800]; lag = zeros(size(fq)); hws = get_param(m, 'ModelWorkspace'); res = [];
drive(m, 'p', 'Vph:R1', [0 200; 1 200], 'V'); setSim(m, 1, 'MaxStep', '1e-6');
for n = 1:numel(fq)
    f0 = fq(n); T = 2/f0 + 0.2/f0; t = (0:1e-6:T)';
    vp = 200 + 150*sin(2*pi*f0*t) + 30*(2*double(mod(t*20e3, 1) < 0.5) - 1);
    assignin(hws, 'u_p', [t vp]); set_param(m, 'StopTime', num2str(T));
    o = sim(m); vf = sig(o, 'vf'); if mean(vf.y) < 0, vf.y = -vf.y; end
    tz = 1/f0; tc = vf.t(find(vf.t > tz - 0.05/f0 & vf.y >= 200*k, 1));
    lag(n) = (tc - tz)*f0*360;
    if f0 == 800, res = struct('vf', vf, 't', t, 'vp', vp, 'tz', tz, 'tc', tc, 'f0', f0); end
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tu_ = (res.vf.t(1):1e-6:res.vf.t(end))'; yu_ = interp1(res.vf.t, res.vf.y, tu_); dr_ = yu_ - movmean(yu_, 50); rip = max(dr_(tu_ > 1e-3)) - min(dr_(tu_ > 1e-3));
fprintf('tau %.1f us (fc %.0f Hz); lag at %s Hz: %s deg (theory %s); ripple at filter %.0f mV pp\n', tau*1e6, 1/(2*pi*tau), num2str(fq), ...
    num2str(lag, '%.1f '), num2str(atand(2*pi*fq*tau), '%.1f '), 1e3*rip);
[f, ax] = newFig(2, [1 0.8]);
plot(ax(1), res.t*1e3, res.vp*k, 'Color', [0.72 0.74 0.77], 'LineWidth', 0.5);
plot(ax(1), res.vf.t*1e3, res.vf.y, 'Color', C('blue'));
yline(ax(1), 200*k, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(1), 2.05, 200*k + 0.6, 'comparator ref. = V_{DC}/2 ÷ 40 = 5 V', 'FontSize', 7.8, 'Color', C('gray'), 'BackgroundColor', 'w');
xlim(ax(1), [0 2.75]); ylim(ax(1), [0 10.5]); ylabel(ax(1), 'divided phase voltage (V)'); xlabel(ax(1), 'time (ms);  800 Hz electrical back-EMF + 20 kHz PWM ripple, 390 kΩ / 10 kΩ ∥ 10 nF');
legend(ax(1), {'phase voltage ÷ 40 (unfiltered)', 'filtered (τ = 97.5 µs)'}, 'Location', 'southoutside', 'Box', 'on', 'Color', 'w', 'NumColumns', 2);
mark(ax(1), res.tz*1e3, 200*k, 'true zero crossing', -0.08, 0.3, C('dark'));
mark(ax(1), res.tc*1e3, 200*k, sprintf('detected %.0f µs later = %.0f° el.', (res.tc - res.tz)*1e6, lag(end)), 0.05, -0.3, C('blue'));
ff = linspace(0, 1000, 200); plot(ax(2), ff, atand(2*pi*ff*tau), '-', 'Color', C('gray'));
plot(ax(2), fq, lag, 'o', 'MarkerSize', 6, 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w');
xlim(ax(2), [0 1000]); ylim(ax(2), [0 35]); ylabel(ax(2), 'zero-crossing lag (° el.)'); xlabel(ax(2), 'electrical frequency (Hz)');
legend(ax(2), {'atan(ωτ)', 'simulated'}, 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
mark(ax(2), 100, lag(2), sprintf('%.1f° at 100 Hz', lag(2)), 0.05, 0.2, C('blue'));
ttl(f, 'Q16.25  Back-EMF zero-crossing detection: the anti-ripple filter costs phase at high speed');
footer(f, m); exportFig(f, cfg, 'q16_25');
end

% =========================================================================
%  T16.6 helper: a source whose value is a function of a measured signal
% =========================================================================
function fbDrive(m, tag, target, expr, src, unit, sgn, tlag)
% Feedback source: target = sgn * expr(measured u), with a first-order lag tlag
% (no direct feedthrough, so Simulink sees no algebraic loop).
add(m, ['Lag_' tag], 'simulink/Continuous/Transfer Fcn', 'Numerator', '1', 'Denominator', sprintf('[%g 1]', tlag));
add_line(m, src, ['Lag_' tag '/1'], 'autorouting', 'on');
add(m, ['Fcn_' tag], 'simulink/User-Defined Functions/Fcn', 'Expr', expr);
add_line(m, ['Lag_' tag '/1'], ['Fcn_' tag '/1'], 'autorouting', 'on');
add(m, ['Sgn_' tag], 'simulink/Math Operations/Gain', 'Gain', num2str(sgn));
add_line(m, ['Fcn_' tag '/1'], ['Sgn_' tag '/1'], 'autorouting', 'on');
add(m, ['S2PS_' tag], 'nesl_utility/Simulink-PS Converter', 'Unit', unit);
add_line(m, ['Sgn_' tag '/1'], ['S2PS_' tag '/1'], 'autorouting', 'on');
w(m, ['S2PS_' tag ':R1'], target);
end

% =========================================================================
%  Q16.26  Reverse-battery protection: series diode vs P-MOSFET vs none
% =========================================================================
function q26(cfg)
m = newModel('q16_26_reverse_battery'); T = 60e-3; dt = 1e-5; t = (0:dt:T)'; RL = 2.7; Vb = 13.5;
vb = Vb*(1 - 2*min(max((t - 20e-3)/1e-3, 0), 1) + 2*min(max((t - 40e-3)/1e-3, 0), 1));
add(m, 'Vbat', lib('CV')); w(m, 'Vbat:R2', 'GND:L1'); drive(m, 'b', 'Vbat:R1', [t vb], 'V'); vMeas(m, 'vb', 'Vbat:L1', 'GND:L1');
add(m, 'D1', lib('D'), 'Vf', '0.75', 'Ron', '0.01', 'Goff', '1e-8'); w(m, 'Vbat:L1', 'D1:L1');
add(m, 'Db', lib('D'), 'Vf', '0.7', 'Ron', '0.01', 'Goff', '1e-8'); w(m, 'Vbat:L1', 'Db:L1');
add(m, 'Sq', lib('SW'), 'R_closed', '0.008', 'G_open', '1e-8'); w(m, 'Vbat:L1', 'Sq:L1'); w(m, 'Sq:R2', 'Db:R1');
drive(m, 'g', 'Sq:R1', [t double(vb > 4)], '1');
nm = {'d', 'p', 'n'}; top = {'D1:R1', 'Db:R1', 'Vbat:L1'};
for k = 1:3
    add(m, ['RL' nm{k}], lib('R'), 'R', num2str(RL)); add(m, ['CL' nm{k}], lib('C'), 'c', '100e-6', 'c_unit', 'F');
    w(m, top{k}, ['RL' nm{k} ':L1']); w(m, ['RL' nm{k} ':R1'], 'GND:L1'); w(m, top{k}, ['CL' nm{k} ':L1']); w(m, ['CL' nm{k} ':R1'], 'GND:L1');
    vMeas(m, ['v' nm{k}], top{k}, 'GND:L1');
end
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); b = sig(o, 'vb'); sgb = sign(interp1(b.t, b.y, 5e-3)); b.y = b.y*sgb;
r = struct(); for k = 1:3, s = sig(o, ['v' nm{k}]); s.y = s.y*sgb; r.(nm{k}) = s; end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
at = @(s, tt) interp1(s.t, s.y, tt);
vd = at(r.d, 10e-3); vp = at(r.p, 10e-3); I = vp/RL;
Pd = (Vb - vd)*vd/RL; Pp = (Vb - vp)*vp/RL;
fprintf('forward: diode out %.2f V (loss %.2f W), PFET out %.3f V (loss %.3f W), I %.2f A; reverse: diode %.3f V, PFET %.3f V, none %.2f V (I %.1f A)\n', ...
    vd, Pd, vp, Pp, I, at(r.d, 30e-3), at(r.p, 30e-3), at(r.n, 30e-3), at(r.n, 30e-3)/RL);
[f, ax] = newFig(2, [1 0.7]);
plot(ax(1), b.t*1e3, b.y, '--', 'Color', C('gray'));
plot(ax(1), r.n.t*1e3, r.n.y, 'Color', C('red')); plot(ax(1), r.d.t*1e3, r.d.y, 'Color', C('orange')); plot(ax(1), r.p.t*1e3, r.p.y, 'Color', C('green'));
xlim(ax(1), [0 60]); ylim(ax(1), [-17 19]); ylabel(ax(1), 'ECU supply after protection (V)'); xlabel(ax(1), 'time (ms);  battery connected the wrong way round from 20 to 40 ms');
legend(ax(1), {'battery terminal', 'no protection', 'series diode', 'P-MOSFET (8 mΩ)'}, 'Location', 'southwest', 'Box', 'on', 'Color', 'w', 'NumColumns', 2);
mark(ax(1), 30, at(r.n, 30e-3), sprintf('%.1f V across the ECU, %.0f A backwards', at(r.n, 30e-3), abs(at(r.n, 30e-3))/RL), 0.04, 0.12, C('red'));
mark(ax(1), 30, at(r.p, 30e-3), 'diode and P-FET both block: 0 V', 0.04, 0.2, C('green'));
mark(ax(1), 10, vd, sprintf('diode: %.2f V (−%.2f V)', vd, Vb - vd), 0.04, -0.17, C('orange'));
bar(ax(2), [1 2], [Pd Pp], 0.5, 'FaceColor', C('blue'), 'EdgeColor', 'none');
set(ax(2), 'XTick', [1 2], 'XTickLabel', {'series diode', 'P-MOSFET 8 mΩ'}); xlim(ax(2), [0.4 2.6]); ylim(ax(2), [0 5]);
ylabel(ax(2), sprintf('loss at %.1f A (W)', I));
text(ax(2), 1, Pd + 0.6, sprintf('%.2f W', Pd), 'HorizontalAlignment', 'center', 'FontSize', 8.5, 'Color', C('dark'));
text(ax(2), 2, Pp + 0.6, sprintf('%.2f W', Pp), 'HorizontalAlignment', 'center', 'FontSize', 8.5, 'Color', C('dark'));
ttl(f, 'Q16.26  Reverse battery on a 5 A ECU input: series diode vs P-MOSFET vs no protection');
footer(f, m); exportFig(f, cfg, 'q16_26');
end

% =========================================================================
%  Q16.27  Load dump: unsuppressed 101 V / 1 ohm vs vehicle-suppressed 35 V
% =========================================================================
function q27(cfg)
m = newModel('q16_27_load_dump'); T = 0.5; dt = 1e-4; t = (0:dt:T)'; Ri = 1; Ua = 14; Us = 87; tau = 0.2/log(10); t0 = 0.02; tr = 0.01;
us = Us*min(max((t - t0)/tr, 0), 1).*exp(-max(t - t0 - tr, 0)/tau);
va = Ua + us; vb = min(va, 35);
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 's', 'Vs:R1', [t va], 'V');
add(m, 'Ri', lib('R'), 'R', num2str(Ri)); w(m, 'Vs:L1', 'Ri:L1');
add(m, 'Cin', lib('C'), 'c', '100e-6', 'c_unit', 'F'); add(m, 'RL', lib('R'), 'R', '14');
w(m, 'Ri:R1', 'Cin:L1'); w(m, 'Cin:R1', 'GND:L1'); w(m, 'Ri:R1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
add(m, 'Sc', lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-9'); add(m, 'Dc', lib('D'), 'Vf', '33', 'Ron', '0.03', 'Goff', '1e-9');
w(m, 'Ri:R1', 'Sc:L1'); iMeas(m, 'ic', 'Sc:R2', 'Dc:L1'); w(m, 'Dc:R1', 'GND:L1');
drive(m, 'c', 'Sc:R1', [0 1; 1 1], '1');
vMeas(m, 've', 'Ri:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-4'); hws = get_param(m, 'ModelWorkspace');
cs = {va, 0; va, 1; vb, 1}; res = cell(1, 3);
for k = 1:3
    assignin(hws, 'u_s', [t cs{k, 1}]); assignin(hws, 'u_c', [0 cs{k, 2}; 1 cs{k, 2}]);
    o = sim(m); ve = sig(o, 've'); ic = sig(o, 'ic');
    if mean(ve.y) < 0, ve.y = -ve.y; end
    if mean(ic.y) < 0, ic.y = -ic.y; end
    E = trapz(ic.t, ic.y.*(33 + 0.03*ic.y)); res{k} = struct('ve', ve, 'ic', ic, 'E', E, 'vpk', max(ve.y), 'ipk', max(ic.y));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('peak ECU voltage %s V; clamp peak current %s A; clamp energy %s J\n', num2str(cellfun(@(r) r.vpk, res), '%.1f '), ...
    num2str(cellfun(@(r) r.ipk, res), '%.1f '), num2str(cellfun(@(r) r.E, res), '%.2f '));
cols = {C('red'), C('orange'), C('green')};
[f, ax] = newFig(2, [1 0.7]);
plot(ax(1), t*1e3, va, '--', 'Color', [0.7 0.72 0.75], 'LineWidth', 1);
for k = 1:3, plot(ax(1), res{k}.ve.t*1e3, res{k}.ve.y, 'Color', cols{k}); end
xlim(ax(1), [0 500]); ylim(ax(1), [0 115]); ylabel(ax(1), 'ECU input voltage (V)'); xlabel(ax(1), 'time (ms);  ISO 16750-2 style: U_A 14 V + U_S 87 V, R_i 1 Ω, t_d 200 ms');
legend(ax(1), {'open-circuit dump source', 'Test A, no clamp', 'Test A, local 33 V clamp', 'Test B, vehicle clamp 35 V + local clamp'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
mark(ax(1), (t0 + tr)*1e3, res{1}.vpk, sprintf('%.0f V at the ECU', res{1}.vpk), 0.05, -0.02, C('red'));
mark(ax(1), 120, interp1(res{2}.ve.t, res{2}.ve.y, 0.12), sprintf('clamped at %.0f V', res{2}.vpk), 0.06, 0.2, C('orange'));
for k = 2:3, plot(ax(2), res{k}.ic.t*1e3, res{k}.ic.y, 'Color', cols{k}); end
xlim(ax(2), [0 500]); ylim(ax(2), [0 80]); ylabel(ax(2), 'clamp current (A)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), (t0 + tr)*1e3, res{2}.ipk, sprintf('%.0f A peak, %.0f J into the local clamp', res{2}.ipk, res{2}.E), 0.05, -0.05, C('orange'));
mark(ax(2), 150, interp1(res{3}.ic.t, res{3}.ic.y, 0.15), sprintf('Test B: %.1f V < 33 V, the local clamp stays off (%.1f J)', res{3}.vpk, res{3}.E), 0.05, 0.3, C('green'));
ttl(f, 'Q16.27  Load dump into a 12 V ECU: what a local TVS can and cannot absorb');
footer(f, m); exportFig(f, cfg, 'q16_27');
end

% =========================================================================
%  Q16.28  Cold crank: hold-up capacitor vs buck-boost front end
% =========================================================================
function q28(cfg)
m = newModel('q16_28_cold_crank'); T = 0.3; dt = 1e-5; t = (0:dt:T)'; P = 5;
pw = [0 12.5; 0.02 12.5; 0.025 3; 0.04 3; 0.045 5; 0.2 5; 0.21 12.5; T 12.5];
vb = interp1(pw(:, 1), pw(:, 2), t);
add(m, 'Vbat', lib('CV')); w(m, 'Vbat:R2', 'GND:L1'); drive(m, 'b', 'Vbat:R1', [t vb], 'V');
add(m, 'Ri', lib('R'), 'R', '0.02'); w(m, 'Vbat:L1', 'Ri:L1');
add(m, 'D', lib('D'), 'Vf', '0.4', 'Ron', '0.02', 'Goff', '1e-8'); w(m, 'Ri:R1', 'D:L1');
add(m, 'Cb', lib('C'), 'c', '100e-6', 'c_unit', 'F'); w(m, 'D:R1', 'Cb:L1'); w(m, 'Cb:R1', 'GND:L1');
add(m, 'Rb', lib('R'), 'R', '10e3'); w(m, 'D:R1', 'Rb:L1'); w(m, 'Rb:R1', 'GND:L1');
add(m, 'Icpl', lib('CI')); w(m, 'Icpl:L1', 'D:R1'); w(m, 'Icpl:R2', 'GND:L1');
vMeas(m, 'vin', 'D:R1', 'GND:L1');
fbDrive(m, 'p', 'Icpl:R1', 'P', 'PS2S_vin/1', 'A', -1, 1e-6);
setSim(m, T, 'MaxStep', '2e-5');
cs = {100e-6, 6, 'buck, 100 µF'; 2200e-6, 6, 'buck, 2.2 mF hold-up'; 100e-6, 2.2, 'buck-boost (runs down to 2.2 V), 100 µF'};
res = cell(1, 3); sgn = 1;
for k = 1:3
    set_param([m '/Cb'], 'c', sprintf('%.12g', cs{k, 1}));
    ex = sprintf('(u > %g)*%g/(u + 0.05)', cs{k, 2}, P); set_param([m '/Fcn_p'], 'Expr', ex);
    o = sim(m); v = sig(o, 'vin');
    on = v.y > cs{k, 2}; j = find(v.t > 0.02 & ~on, 1); tdrop = NaN; if ~isempty(j), tdrop = v.t(j) - 0.02; end
    res{k} = struct('v', v, 'on', on, 'tdrop', tdrop, 'vmin', min(v.y(v.t > 0.02 & v.t < 0.04)));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:3, fprintf('%s: min during dip %.2f V, first dropout %.1f ms after the dip starts\n', cs{k, 3}, res{k}.vmin, res{k}.tdrop*1e3); end
cols = {C('red'), C('orange'), C('green')};
[f, ax] = newFig(2, [1 0.75]);
plot(ax(1), t*1e3, vb, '--', 'Color', C('gray'), 'LineWidth', 1);
for k = 1:3, plot(ax(1), res{k}.v.t*1e3, res{k}.v.y, 'Color', cols{k}); end
yline(ax(1), [6 2.2], ':', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(1), 60, 6.6, 'buck UVLO 6 V', 'FontSize', 7.8, 'Color', C('gray')); text(ax(1), 60, 1.6, 'buck-boost min 2.2 V', 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(1), [0 300]); ylim(ax(1), [0 15]); ylabel(ax(1), 'converter input (V)'); xlabel(ax(1), 'time (ms);  crank profile: 3 V for 15 ms, then 5 V (seconds in a real crank; 155 ms here); 5 W load');
text(ax(1), 230, 13.6, 'battery', 'FontSize', 7.8, 'Color', C('gray'));
text(ax(1), 100, 3.6, 'buck-boost input (keeps running)', 'FontSize', 7.8, 'Color', C('green'));
text(ax(1), 100, 7.6, 'buck inputs: 100 µF (red), 2.2 mF (orange)', 'FontSize', 7.8, 'Color', C('dark'));
mark(ax(1), 20 + res{2}.tdrop*1e3, 6, sprintf('2.2 mF: survives the 3 V dip, UVLO at %.0f ms', 20 + res{2}.tdrop*1e3), 0.1, 0.22, C('orange'));
mark(ax(1), 20 + res{1}.tdrop*1e3, 6, sprintf('100 µF: reset after %.1f ms', res{1}.tdrop*1e3), 0.03, 0.4, C('red'));
lab = {'5 V rail: buck, 100 µF', '5 V rail: buck, 2.2 mF', '5 V rail: buck-boost'};
for k = 1:3
    plot(ax(2), res{k}.v.t*1e3, 3.2 - (k - 1)*1.1 + 0.8*res{k}.on, 'Color', cols{k});
    text(ax(2), 215, 3.2 - (k - 1)*1.1 + 1.12, lab{k}, 'FontSize', 7.6, 'Color', cols{k});
end
xlim(ax(2), [0 300]); ylim(ax(2), [0.6 4.8]); set(ax(2), 'YTick', []); ylabel(ax(2), 'rail up / reset');
xlabel(ax(2), 'time (ms);  high = 5 V regulator running, low = reset (MCU restarts, CAN lost)');
ttl(f, 'Q16.28  Cold crank: what keeps the 5 V rail alive through the starting profile?');
footer(f, m); exportFig(f, cfg, 'q16_28');
end

% =========================================================================
%  Q16.29  LDO from the battery vs buck + LDO: junction temperature
% =========================================================================
function q29(cfg)
m = newModel('q16_29_ldo_thermal'); T = 300; I = 0.3; Vo = 3.3; Ta = 105; Rth = 40; Cth = 0.6;
pw = [0 13.5; 60 13.5; 61 16; 150 16; 151 24; 210 24; 211 13.5; T 13.5]; tt = (0:0.1:T)'; vb = interp1(pw(:, 1), pw(:, 2), tt);
add(m, 'Vbat', lib('CV')); w(m, 'Vbat:R2', 'GND:L1'); drive(m, 'b', 'Vbat:R1', [tt vb], 'V'); vMeas(m, 'vin', 'Vbat:L1', 'GND:L1');
add(m, 'Iin', lib('R'), 'R', '1e3'); w(m, 'Vbat:L1', 'Iin:L1'); w(m, 'Iin:R1', 'GND:L1');
add(m, 'SolverT', 'nesl_utility/Solver Configuration'); add(m, 'Tref', lib('TREF'));
add(m, 'Amb', lib('TM'), 'mass', '1e4', 'mass_unit', 'kg', 'sp_heat', '1000', 'sp_heat_unit', 'J/(kg*K)', 'T_specify', 'on', 'T_priority', 'High', 'T', num2str(Ta + 273.15), 'T_unit', 'K');
w(m, 'SolverT:R1', 'Amb:L1');
add(m, 'H', lib('HFS')); w(m, 'H:L1', 'Tref:L1');
add(m, 'J', lib('TM'), 'mass', sprintf('%g', Cth/700), 'mass_unit', 'kg', 'sp_heat', '700', 'sp_heat_unit', 'J/(kg*K)', 'T_specify', 'on', 'T_priority', 'High', 'T', num2str(Ta + 273.15), 'T_unit', 'K');
add(m, 'Rja', lib('CHT'), 'area', '1e-4', 'area_unit', 'm^2', 'thickness', '1e-3', 'thickness_unit', 'm', 'th_cond', num2str(1e-3/(Rth*1e-4)), 'th_cond_unit', 'W/(m*K)');
w(m, 'H:R2', 'J:L1'); w(m, 'J:L1', 'Rja:L1'); w(m, 'Rja:R1', 'Amb:L1');
add(m, 'TS', lib('TS')); w(m, 'TS:L1', 'J:L1'); w(m, 'TS:R1', 'Tref:L1'); ps2sl(m, 'tj', 'TS:R2', 'K');
fbDrive(m, 'p', 'H:R1', sprintf('(u > %g)*(u - %g)*%g', Vo, Vo, I), 'PS2S_vin/1', 'W', -1, 1e-3);
setSim(m, T, 'MaxStep', '0.1');
cs = {vb, 'LDO from the battery (13.5 / 16 / 24 V)'; 5 + 0*vb, 'buck to 5 V, then LDO'}; res = cell(1, 2);
hws = get_param(m, 'ModelWorkspace');
for k = 1:2
    assignin(hws, 'u_b', [tt cs{k, 1}]); o = sim(m); s = sig(o, 'tj'); s.y = s.y - 273.15; res{k} = s;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
at = @(s, x) interp1(s.t, s.y, x);
fprintf('Tj direct: %.0f / %.0f / %.0f C at 13.5/16/24 V; buck+LDO %.0f C; allowed I at 16 V for 150 C: %.0f mA\n', at(res{1}, 59), at(res{1}, 149), at(res{1}, 209), ...
    at(res{2}, 299), (150 - Ta)/Rth/(16 - Vo)*1e3);
[f, ax] = newFig(2, [0.55 1]);
plot(ax(1), tt, vb, 'Color', C('gray')); plot(ax(1), tt, 5 + 0*tt, '--', 'Color', C('green'));
xlim(ax(1), [0 300]); ylim(ax(1), [0 32]); ylabel(ax(1), 'LDO input (V)');
text(ax(1), 155, 28, '24 V jump start', 'FontSize', 7.8, 'Color', C('gray')); text(ax(1), 65, 20.5, '16 V charging', 'FontSize', 7.8, 'Color', C('gray'));
text(ax(1), 225, 9, 'after a buck: 5 V', 'FontSize', 7.8, 'Color', C('green'));
plot(ax(2), res{1}.t, res{1}.y, 'Color', C('red')); plot(ax(2), res{2}.t, res{2}.y, 'Color', C('green'));
yline(ax(2), 150, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(2), 3, 165, 'typical T_j limit / thermal shutdown 150 °C', 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(2), [0 300]); ylim(ax(2), [90 500]); ylabel(ax(2), 'LDO junction temperature (°C)');
xlabel(ax(2), sprintf('time (s);  3.3 V at %.1f A, θ_{JA} = %d K/W, T_A = %d °C (no thermal shutdown modelled)', I, Rth, Ta));
legend(ax(2), cs(:, 2)', 'Location', 'northwest', 'Box', 'on', 'Color', 'w');
mark(ax(2), 59, at(res{1}, 59), sprintf('%.0f °C at 13.5 V', at(res{1}, 59)), 0.04, 0.12, C('red'));
mark(ax(2), 209, at(res{1}, 209), sprintf('%.0f °C at 24 V', at(res{1}, 209)), 0.04, -0.04, C('red'));
mark(ax(2), 280, at(res{2}, 280), sprintf('%.0f °C', at(res{2}, 280)), -0.04, 0.15, C('green'));
ttl(f, 'Q16.29  3.3 V / 300 mA from a 12 V battery: LDO alone vs buck + LDO at 105 °C ambient');
footer(f, m); exportFig(f, cfg, 'q16_29');
end

% =========================================================================
%  Q16.30  Input EMI filter + constant-power buck: negative-resistance oscillation
% =========================================================================
function q30(cfg)
m = newModel('q16_30_input_filter'); T = 6e-3; L = 22e-6; Cc = 22e-6; RLs = 0.03; V = 13.5; P1 = 5; P2 = 20; ts = 1e-3;
add(m, 'Vbat', lib('V'), 'v0', num2str(V)); w(m, 'Vbat:R1', 'GND:L1');
add(m, 'RLs', lib('R'), 'R', num2str(RLs)); add(m, 'Lf', lib('L'), 'l', sprintf('%.12g', L), 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', sprintf('%.6g', P1/V));
w(m, 'Vbat:L1', 'RLs:L1'); w(m, 'RLs:R1', 'Lf:L1');
add(m, 'Cf', lib('C'), 'c', sprintf('%.12g', Cc), 'c_unit', 'F', 'r', '0.003', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', num2str(V - RLs*P1/V)); w(m, 'Lf:R1', 'Cf:L1'); w(m, 'Cf:R1', 'GND:L1');
add(m, 'Sd', lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-9'); add(m, 'Rd', lib('R'), 'R', '1'); add(m, 'Cd', lib('C'), 'c', '100e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', num2str(V));
w(m, 'Lf:R1', 'Sd:L1'); w(m, 'Sd:R2', 'Rd:L1'); w(m, 'Rd:R1', 'Cd:L1'); w(m, 'Cd:R1', 'GND:L1');
drive(m, 'd', 'Sd:R1', [0 0; 1 0], '1');
add(m, 'Icpl', lib('CI')); w(m, 'Icpl:L1', 'Lf:R1'); w(m, 'Icpl:R2', 'GND:L1');
vMeas(m, 'vin', 'Lf:R1', 'GND:L1'); iMeas(m, 'il', 'Vbat:L1', 'RLs:L1');
add(m, 'Pstep', 'simulink/Sources/Step', 'Time', num2str(ts), 'Before', num2str(P1), 'After', num2str(P2));
add(m, 'Fcn_p', 'simulink/User-Defined Functions/Fcn', 'Expr', 'u(2)*u(1)/(u(1)^2 + 4)');
add(m, 'Mux', 'simulink/Signal Routing/Mux', 'Inputs', '2');
add(m, 'Lag_v', 'simulink/Continuous/Transfer Fcn', 'Numerator', '1', 'Denominator', '[1e-6 1]');
add_line(m, 'PS2S_vin/1', 'Lag_v/1', 'autorouting', 'on'); add_line(m, 'Lag_v/1', 'Mux/1', 'autorouting', 'on'); add_line(m, 'Pstep/1', 'Mux/2', 'autorouting', 'on'); add_line(m, 'Mux/1', 'Fcn_p/1', 'autorouting', 'on');
add(m, 'Sg', 'simulink/Math Operations/Gain', 'Gain', 'sg'); add_line(m, 'Fcn_p/1', 'Sg/1', 'autorouting', 'on');
add(m, 'S2PS_p', 'nesl_utility/Simulink-PS Converter', 'Unit', 'A');
add_line(m, 'Sg/1', 'S2PS_p/1', 'autorouting', 'on'); w(m, 'S2PS_p:R1', 'Icpl:R1');
setSim(m, T, 'MaxStep', '1e-6'); hws = get_param(m, 'ModelWorkspace'); assignin(hws, 'sg', -1);
res = cell(1, 2);
for k = 1:2
    assignin(hws, 'u_d', [0 k - 1; 1 k - 1]); o = sim(m); v = sig(o, 'vin'); v.y = abs(v.y); res{k} = v;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
f0 = 1/(2*pi*sqrt(L*Cc)); Z0 = sqrt(L/Cc); Gneg = P2/V^2; Gdamp = RLs*Cc/L;
j = res{1}.t > ts + 0.5e-3; pp1 = max(res{1}.y(j)) - min(res{1}.y(j)); j2 = res{2}.t > 4e-3; pp2 = max(res{2}.y(j2)) - min(res{2}.y(j2));
fprintf('f0 %.1f kHz, Z0 %.2f ohm, |Rneg| %.1f ohm; P/V^2 %.3f S vs R_L C/L %.3f S; undamped pp %.2f V (min %.2f), damped pp after 3 ms %.3f V\n', ...
    f0/1e3, Z0, V^2/P2, Gneg, Gdamp, pp1, min(res{1}.y(j)), pp2);
[f, ax] = newFig(2, [1 0.8]);
plot(ax(1), res{1}.t*1e3, res{1}.y, 'Color', C('red')); xline(ax(1), ts*1e3, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
yline(ax(1), 6, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(1), 0.1, 5.2, 'buck UVLO 6 V', 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(1), [0 6]); ylim(ax(1), [0 36]); ylabel(ax(1), 'buck input (V)'); xlabel(ax(1), 'time (ms);  load steps 5 → 20 W at 1 ms;  22 µH + 22 µF ceramic, R_L 30 mΩ');
text(ax(1), 0.1, 32.5, sprintf('undamped LC filter: f_0 = %.1f kHz, Z_0 = %.1f Ω;  grows to %.0f V pk-pk and keeps resetting the buck', f0/1e3, Z0, pp1), 'FontSize', 8, 'Color', C('red'));
plot(ax(2), res{2}.t*1e3, res{2}.y, 'Color', C('green')); xline(ax(2), ts*1e3, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(2), [0 6]); ylim(ax(2), [11.5 14.5]); ylabel(ax(2), 'buck input (V)'); xlabel(ax(2), 'time (ms);  same filter + damper 1 Ω in series with 100 µF');
[mn, jj] = min(res{2}.y); vf = res{2}.y(end); js = find(abs(res{2}.y - vf) > 0.02, 1, 'last'); tset = res{2}.t(js) - ts;
mark(ax(2), res{2}.t(jj)*1e3, mn, sprintf('damped: %.2f V dip, settled (±20 mV) %.2f ms after the step', V - mn, tset*1e3), 0.05, 0.1, C('green'));
fprintf('damped dip %.3f V, settling %.3f ms\n', V - mn, tset*1e3);
ttl(f, sprintf('Q16.30  Input filter feeding a 20 W buck: −V²/P = −%.1f Ω makes the LC oscillate', V^2/P2));
footer(f, m); exportFig(f, cfg, 'q16_30');
end

% =========================================================================
%  T16.7 helper: 800 V DCM flyback (Lm, leakage, Coss, optional RCD clamp)
% =========================================================================
function m = flybackModel(name, Vin, D, clampOn)
m = newModel(name); Lm = 2e-3; Lk = 60e-6; n = 8; fs = 1e5;
add(m, 'Vin', lib('V'), 'v0', num2str(Vin)); w(m, 'Vin:R1', 'GND:L1');
add(m, 'Lk', lib('L'), 'l', sprintf('%.12g', Lk)); iMeas(m, 'ip', 'Vin:L1', 'Lk:L1');
add(m, 'Rk', lib('R'), 'R', '1500'); w(m, 'Lk:L1', 'Rk:L1'); w(m, 'Rk:R1', 'Lk:R1');   % core/winding loss at the ringing frequency
add(m, 'Lm', lib('L'), 'l', sprintf('%.12g', Lm));
w(m, 'Lk:R1', 'Lm:L1');
add(m, 'T', lib('IT'), 'n', num2str(n)); w(m, 'Lm:L1', 'T:L1'); w(m, 'Lm:R1', 'T:L2');
add(m, 'Sw', lib('SW'), 'R_closed', '0.5', 'G_open', '1e-9'); w(m, 'Lm:R1', 'Sw:L1'); w(m, 'Sw:R2', 'GND:L1');
add(m, 'Coss', lib('C'), 'c', '100e-12', 'c_unit', 'F'); w(m, 'Lm:R1', 'Coss:L1'); w(m, 'Coss:R1', 'GND:L1');
add(m, 'PG', 'simulink/Sources/Pulse Generator', 'PulseType', 'Time based', 'Amplitude', '1', 'Period', num2str(1/fs), ...
    'PulseWidth', sprintf('%.6g', D*100), 'PhaseDelay', '0');
add(m, 'S2PS_g', 'nesl_utility/Simulink-PS Converter', 'Unit', '1'); add_line(m, 'PG/1', 'S2PS_g/1', 'autorouting', 'on'); w(m, 'S2PS_g:R1', 'Sw:R1');
% RCD clamp (enabled by switch Sc)
add(m, 'Sc', lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-12'); add(m, 'Dc', lib('D'), 'Vf', '0.8', 'Ron', '2', 'Goff', '1e-10');
add(m, 'Cc', lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', num2str(300*clampOn));
add(m, 'Rc', lib('R'), 'R', '61e3');
w(m, 'Lm:R1', 'Sc:L1'); w(m, 'Sc:R2', 'Dc:L1'); w(m, 'Dc:R1', 'Cc:L1'); w(m, 'Cc:R1', 'Vin:L1'); w(m, 'Dc:R1', 'Rc:L1'); w(m, 'Rc:R1', 'Vin:L1');
drive(m, 'c', 'Sc:R1', [0 clampOn; 1 clampOn], '1');
% secondary (isolated, its own reference)
add(m, 'GNDs', lib('GND')); w(m, 'T:R1', 'GNDs:L1');
add(m, 'Ds', lib('D'), 'Vf', '0.7', 'Ron', '0.02', 'Goff', '1e-9'); iMeas(m, 'is', 'T:R2', 'Ds:L1');
add(m, 'Co', lib('C'), 'c', '47e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '24');
add(m, 'RL', lib('R'), 'R', '38.4');
w(m, 'Ds:R1', 'Co:L1'); w(m, 'Co:R1', 'GNDs:L1'); w(m, 'Ds:R1', 'RL:L1'); w(m, 'RL:R1', 'GNDs:L1');
vMeas(m, 'vd', 'Lm:R1', 'GND:L1'); vMeas(m, 'vo', 'Ds:R1', 'GNDs:L1');
setSim(m, 2e-3, 'MaxStep', '2e-8'); set_param(m, 'MaxConsecutiveZCs', '1000000', 'ConsecutiveZCsStepRelTol', '1e-9');
end

function r = flybackRun(name, Vin, D, clampOn, calibrate)
% Simulate; optionally correct D once so that Vout ~ 24 V (DCM: Vout ~ D).
for it = 1:(1 + calibrate)
    m = flybackModel(name, Vin, D, clampOn);
    o = sim(m); r = struct('vd', sig(o, 'vd'), 'ip', sig(o, 'ip'), 'is', sig(o, 'is'), 'vo', sig(o, 'vo'), 'D', D, 'm', m);
    r.vd.y = abs(r.vd.y); r.vo.y = abs(r.vo.y);
    r.ip.y = r.ip.y*sign(max(r.ip.y) + min(r.ip.y)); r.is.y = r.is.y*sign(max(r.is.y) + min(r.is.y));
    r.vout = mean(r.vo.y(r.vo.t > 1.5e-3));
    if it == 1 && calibrate, close_system(m, 0); D = D*24/r.vout; end
end
j = r.vd.t > 1.5e-3; r.vpk = max(r.vd.y(j)); r.ipk = max(r.ip.y(r.ip.t > 1.5e-3));
js = r.is.t >= 1.97e-3 & r.is.t <= 1.98e-3; tt = r.is.t(js); on = double(r.is.y(js) > 0.02);
r.tsec = trapz(tt, on)*1e6;
end

function D = flybackDuty(Vin)
% DCM: Vout + Vf = Vin*D*sqrt(R*T/(2*Lm)), with ~6 % allowance for losses
D = 1.06*24.7/(Vin*sqrt(38.4*1e-5/(2*2e-3)));
end

% =========================================================================
%  Q16.31  800 V flyback: drain stress with and without an RCD clamp
% =========================================================================
function q31(cfg)
res = cell(1, 2);
res{2} = flybackRun('q16_31_flyback_clamp', 800, flybackDuty(800), 1, 1); m = res{2}.m; D = res{2}.D;
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
res{1} = flybackRun('q16_31_flyback_clamp', 800, D, 0, 0); close_system(res{1}.m, 0);
Vor = 8*(res{2}.vout + 0.7);
fprintf('D %.3f; no clamp: Vds pk %.0f V, Vout %.2f V; RCD: Vds pk %.0f V, Vout %.2f V; Ip %.3f A; Vor %.0f V\n', D, res{1}.vpk, res{1}.vout, res{2}.vpk, res{2}.vout, res{2}.ipk, Vor);
t0 = 1.98e-3 - 2e-5; win = @(s) s.t >= t0 & s.t <= t0 + 2e-5;
[f, ax] = newFig(2, [1 0.75]);
cols = {C('red'), C('green')};
for k = 1:2, s = res{k}.vd; j = win(s); plot(ax(1), (s.t(j) - t0)*1e6, s.y(j), 'Color', cols{k}); end
yline(ax(1), 1200, '--', 'Color', C('orange'), 'HandleVisibility', 'off'); yline(ax(1), 1700, '--', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(1), 19.8, 1245, '1200 V SiC rating', 'HorizontalAlignment', 'right', 'FontSize', 7.8, 'Color', C('orange'));
text(ax(1), 19.8, 1655, '1700 V SiC rating', 'HorizontalAlignment', 'right', 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(1), [0 20]); ylim(ax(1), [0 1850]); ylabel(ax(1), 'drain voltage (V)'); xlabel(ax(1), 'time (µs);  800 V in, 24 V / 15 W out, 100 kHz, L_m 2 mH, leakage 60 µH, C_oss 100 pF');
legend(ax(1), {'no clamp: leakage rings with C_{oss}', 'RCD clamp (10 nF, 61 kΩ)'}, 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
[~, jj] = max(res{1}.vd.y .* win(res{1}.vd)); mark(ax(1), (res{1}.vd.t(jj) - t0)*1e6, res{1}.vd.y(jj), sprintf('%.0f V peak', res{1}.vpk), 0.05, 0.06, C('red'));
text(ax(1), 4.2, 800 + Vor + 90, sprintf('800 V + V_{OR} %.0f V = %.0f V plateau', Vor, 800 + Vor), 'FontSize', 7.8, 'Color', C('dark'));
s = res{2}.ip; j = win(s); plot(ax(2), (s.t(j) - t0)*1e6, s.y(j), 'Color', C('blue'));
s = res{2}.is; j = win(s); plot(ax(2), (s.t(j) - t0)*1e6, s.y(j)/8, 'Color', C('orange'));
xlim(ax(2), [0 20]); ylabel(ax(2), 'current (A)'); xlabel(ax(2), 'time (µs);  secondary current shown divided by n = 8 (referred to the primary)');
legend(ax(2), {'primary current', 'secondary current / 8'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
mark(ax(2), D*10 + 0.02, res{2}.ipk, sprintf('I_{pk} %.2f A after %.1f µs on', res{2}.ipk, D*10), 0.06, -0.08, C('blue'));
ttl(f, 'Q16.31  800 V auxiliary flyback: where the drain voltage comes from');
footer(f, 'q16_31_flyback_clamp'); exportFig(f, cfg, 'q16_31');
end

% =========================================================================
%  Q16.32  Wide input range: 800 / 400 / 150 V in DCM
% =========================================================================
function q32(cfg)
Vs = [800 400 150]; res = cell(1, 3);
for k = 1:3
    r = flybackRun('q16_32_flyback_range', Vs(k), min(flybackDuty(Vs(k)), 0.6), 1, 1); m = r.m;
    res{k} = r;
    if k == 3, save_system(m, fullfile(cfg.models, [m '.slx'])); end
    close_system(m, 0);
end
for k = 1:3, fprintf('%d V: D %.3f, Ipk %.3f A, Vout %.2f V, ton %.2f us, secondary conducts %.2f us, idle %.2f us\n', Vs(k), res{k}.D, res{k}.ipk, res{k}.vout, res{k}.D*10, res{k}.tsec, 10 - res{k}.D*10 - res{k}.tsec); end
t0 = 1.98e-3 - 2e-5; cols = {C('blue'), C('green'), C('red')};
[f, ax] = newFig(2, [1 1]);
for k = 1:3
    s = res{k}.ip; j = s.t >= t0 & s.t <= t0 + 2e-5; plot(ax(1), (s.t(j) - t0)*1e6, s.y(j), 'Color', cols{k});
    s = res{k}.is; j = s.t >= t0 & s.t <= t0 + 2e-5; plot(ax(2), (s.t(j) - t0)*1e6, s.y(j), 'Color', cols{k});
end
lg = arrayfun(@(k) sprintf('%d V in: D = %.2f, V_{out} = %.1f V', Vs(k), res{k}.D, res{k}.vout), 1:3, 'UniformOutput', false);
xlim(ax(1), [0 20]); ylim(ax(1), [-0.2 0.75]); ylabel(ax(1), 'primary current (A)'); xlabel(ax(1), 'time (µs);  same 15 W load: the peak current stays the same, only the on-time changes');
legend(ax(1), lg, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
xlim(ax(2), [0 20]); ylabel(ax(2), 'secondary current (A)');
xlabel(ax(2), sprintf('time (µs);  idle gap before the next cycle: %.1f / %.1f / %.1f µs  (0 = boundary to CCM)', 10 - res{1}.D*10 - res{1}.tsec, 10 - res{2}.D*10 - res{2}.tsec, 10 - res{3}.D*10 - res{3}.tsec));
ttl(f, 'Q16.32  One aux flyback from 800 V down to 150 V: duty, peak current and the DCM margin');
footer(f, 'q16_32_flyback_range'); exportFig(f, cfg, 'q16_32');
end

% =========================================================================
%  Q16.33  Common-mode current through the isolated supply's barrier capacitance
% =========================================================================
function q33(cfg)
m = newModel('q16_33_barrier_cm'); T = 1.2e-6; dt = 2e-10; t = (0:dt:T)';
vs = 800*(min(max((t - 0.1e-6)/16e-9, 0), 1) - min(max((t - 0.6e-6)/16e-9, 0), 1));
add(m, 'Vph', lib('CV')); w(m, 'Vph:R2', 'GND:L1'); drive(m, 'p', 'Vph:R1', [t vs], 'V');
add(m, 'Rhf', lib('R'), 'R', '10'); add(m, 'Cio', lib('C'), 'c', '15e-12', 'c_unit', 'F'); w(m, 'Vph:L1', 'Rhf:L1'); w(m, 'Rhf:R1', 'Cio:L1');
add(m, 'Rg', lib('R'), 'R', '0.05'); add(m, 'Lg', lib('L'), 'l', '50e-9');
iMeas(m, 'icm', 'Cio:R1', 'Rg:L1'); w(m, 'Rg:R1', 'Lg:L1');
add(m, 'Rb', lib('R'), 'R', '0.01'); add(m, 'Lb', lib('L'), 'l', '100e-9'); w(m, 'Lg:R1', 'Rb:L1'); w(m, 'Rb:R1', 'Lb:L1');
add(m, 'CY', lib('C'), 'c', '4.7e-9', 'c_unit', 'F'); w(m, 'Lb:R1', 'CY:L1'); w(m, 'CY:R1', 'GND:L1');
add(m, 'Sr', lib('SW'), 'R_closed', '0.05', 'G_open', '1e-12'); add(m, 'Cr', lib('C'), 'c', '2.2e-9', 'c_unit', 'F'); add(m, 'Lr', lib('L'), 'l', '5e-9');
w(m, 'Rg:L1', 'Sr:L1'); w(m, 'Sr:R2', 'Lr:L1'); w(m, 'Lr:R1', 'Cr:L1'); w(m, 'Cr:R1', 'GND:L1');
drive(m, 'r', 'Sr:R1', [0 0; 1 0], '1');
vMeas(m, 'vb', 'Rg:L1', 'Lg:R1');
setSim(m, T, 'MaxStep', '1e-10'); hws = get_param(m, 'ModelWorkspace');
cs = {15e-12, 0, '15 pF transformer'; 3e-12, 0, '3 pF low-capacitance transformer'; 15e-12, 1, '15 pF + 2.2 nF local Y-cap to DC−'}; res = cell(1, 3);
for k = 1:3
    set_param([m '/Cio'], 'c', sprintf('%.12g', cs{k, 1})); assignin(hws, 'u_r', [0 cs{k, 2}; 1 cs{k, 2}]);
    o = sim(m); a = sig(o, 'vb'); b = sig(o, 'icm'); res{k} = struct('vb', a, 'icm', b, 'vpk', max(abs(a.y)), 'ipk', max(abs(b.y)));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:3, fprintf('%s: CM current pk %.3f A, ground bounce pk %.2f V\n', cs{k, 3}, res{k}.ipk, res{k}.vpk); end
cols = {C('red'), C('orange'), C('green')};
[f, ax] = newFig(3, [0.5 1 1]);
plot(ax(1), t*1e9, vs, 'Color', C('gray')); xlim(ax(1), [0 1200]); ylim(ax(1), [-80 900]); ylabel(ax(1), 'phase (V)'); set(ax(1), 'YTick', [0 800]);
text(ax(1), 130, 650, '50 V/ns edges', 'FontSize', 7.8, 'Color', C('gray'));
for k = 1:3
    plot(ax(2), res{k}.icm.t*1e9, res{k}.icm.y*1e3, 'Color', cols{k});
    plot(ax(3), res{k}.vb.t*1e9, res{k}.vb.y, 'Color', cols{k});
end
xlim(ax(2), [0 1200]); ylabel(ax(2), 'CM current through C_{io} (mA)');
legend(ax(2), arrayfun(@(k) sprintf('%s: %.0f mA', cs{k, 3}, res{k}.ipk*1e3), 1:3, 'UniformOutput', false), 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
xlim(ax(3), [0 1200]); ylabel(ax(3), 'LV ground bounce (V)'); xlabel(ax(3), 'time (ns);  bounce across 50 nH + 50 mΩ of LV ground (≈ 5 cm wire);  10 Ω HF loss in series with C_{io}');
legend(ax(3), arrayfun(@(k) sprintf('%.2f V peak', res{k}.vpk), 1:3, 'UniformOutput', false), 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
ttl(f, 'Q16.33  i = C_{io}·dv/dt: common-mode current through an isolated gate-driver supply');
footer(f, m); exportFig(f, cfg, 'q16_33');
end

% =========================================================================
%  Q16.34  Working voltage across the barrier: balanced IT system vs insulation fault
% =========================================================================
function q34(cfg)
m = newModel('q16_34_barrier_voltage'); T = 4e-3; fs = 20e3; tf = 2e-3;
add(m, 'V1', lib('V'), 'v0', '400'); add(m, 'V2', lib('V'), 'v0', '400');
add(m, 'Rm', lib('R'), 'R', '1e-3'); w(m, 'V1:R1', 'Rm:L1');   % V1: HV- (R1) to MID (L1)
w(m, 'V1:L1', 'V2:R1');                                        % V2: MID (R1) to HV+ (L1)
add(m, 'RisoP', lib('R'), 'R', '2e6'); add(m, 'RisoN', lib('R'), 'R', '2e6');
add(m, 'CYP', lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '400');
add(m, 'CYN', lib('C'), 'c', '100e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '-400');
w(m, 'V2:L1', 'RisoP:L1'); w(m, 'RisoP:R1', 'GND:L1'); w(m, 'V2:L1', 'CYP:L1'); w(m, 'CYP:R1', 'GND:L1');
w(m, 'Rm:R1', 'RisoN:L1'); w(m, 'RisoN:R1', 'GND:L1'); w(m, 'Rm:R1', 'CYN:L1'); w(m, 'CYN:R1', 'GND:L1');
% phase leg: PWM voltage from HV- to the phase node, motor-cable capacitance to chassis
dt = 1e-7; tt = (0:dt:T)'; ph = 800*(mod(tt*fs, 1) < 0.5);
add(m, 'Vph', lib('CV')); w(m, 'Vph:R2', 'Rm:R1'); drive(m, 'p', 'Vph:R1', [tt ph], 'V');
add(m, 'Rph', lib('R'), 'R', '1'); w(m, 'Vph:L1', 'Rph:L1');
add(m, 'Cm', lib('C'), 'c', '2e-9', 'c_unit', 'F'); w(m, 'Rph:R1', 'Cm:L1'); w(m, 'Cm:R1', 'GND:L1');
% insulation fault HV- to chassis at tf
add(m, 'Sf', lib('SW'), 'R_closed', '1e3', 'G_open', '1e-12'); w(m, 'Rm:R1', 'Sf:L1'); w(m, 'Sf:R2', 'GND:L1');
drive(m, 'f', 'Sf:R1', [0 0; tf 0; tf + 1e-9 1; 1 1], '1');
vMeas(m, 'vph', 'Rph:R1', 'GND:L1'); vMeas(m, 'vn', 'Rm:R1', 'GND:L1'); vMeas(m, 'vp', 'V2:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-7');
o = sim(m); a = sig(o, 'vph'); b = sig(o, 'vn'); c = sig(o, 'vp');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
w1 = a.t > 1e-3 & a.t < 2e-3; w2 = a.t > 3e-3 & a.t < 4e-3;
rmsw = @(s, j) sqrt(trapz(s.t(j), s.y(j).^2)/(s.t(find(j, 1, 'last')) - s.t(find(j, 1))));
r1 = rmsw(a, w1); r2 = rmsw(a, w2); p1 = max(abs(a.y(w1))); p2 = max(abs(a.y(w2)));
fprintf('balanced: phase-chassis rms %.0f V, peak %.0f V; fault: rms %.0f V, peak %.0f V; HV+ %.0f -> %.0f V, HV- %.0f -> %.0f V\n', ...
    r1, p1, r2, p2, mean(c.y(w1)), mean(c.y(c.t > 3e-3)), mean(b.y(w1)), mean(b.y(b.t > 3e-3)));
[f, ax] = newFig(2, [1 0.6]);
plot(ax(1), a.t*1e3, a.y, 'Color', C('blue'));
xline(ax(1), tf*1e3, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(1), [1.6 3.4]); ylim(ax(1), [-550 950]); ylabel(ax(1), 'phase node vs chassis (V)');
xlabel(ax(1), 'time (ms);  20 kHz PWM, 800 V link floating on Y-caps 2 × 100 nF and R_{iso} 2 × 2 MΩ; HV− shorts to chassis (1 kΩ) at 2 ms');
text(ax(1), 1.62, 870, sprintf('balanced IT system: ±400 V, %.0f V rms', r1), 'FontSize', 8, 'Color', C('blue'));
text(ax(1), 2.02, 870, sprintf('after the fault: 0 … 800 V, %.0f V rms', r2), 'FontSize', 8, 'Color', C('red'));
plot(ax(2), c.t*1e3, c.y, 'Color', C('red')); plot(ax(2), b.t*1e3, b.y, 'Color', C('dark'));
xline(ax(2), tf*1e3, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(2), [0 4]); ylim(ax(2), [-550 950]); ylabel(ax(2), 'DC rails vs chassis (V)'); xlabel(ax(2), 'time (ms)');
legend(ax(2), {'HV+', 'HV−'}, 'Location', 'east', 'Box', 'on', 'Color', 'w');
ttl(f, 'Q16.34  The voltage across an isolation barrier depends on how the HV system is grounded');
footer(f, m); exportFig(f, cfg, 'q16_34');
end

% =========================================================================
%  Q16.35  Insulation monitoring: injected square wave, R_iso and Y-capacitance
% =========================================================================
function q35(cfg)
m = newModel('q16_35_imd'); T = 6; U = 50; Rm = 100e3; Tp = 2;
tt = (0:1e-3:T)'; u = U*(2*(mod(tt, Tp) < Tp/2) - 1);
add(m, 'Vimd', lib('CV')); w(m, 'Vimd:R2', 'GND:L1'); drive(m, 'u', 'Vimd:R1', [tt u], 'V');
add(m, 'Rm', lib('R'), 'R', num2str(Rm)); w(m, 'Vimd:L1', 'Rm:L1');
add(m, 'Riso', lib('R'), 'R', '1e6'); add(m, 'CY', lib('C'), 'c', '1e-6', 'c_unit', 'F');
w(m, 'Rm:R1', 'Riso:L1'); w(m, 'Riso:R1', 'GND:L1'); w(m, 'Rm:R1', 'CY:L1'); w(m, 'CY:R1', 'GND:L1');
vMeas(m, 'vm', 'Vimd:L1', 'Rm:R1');
setSim(m, T, 'MaxStep', '1e-3');
cs = {1e6, 1e-6, 'healthy, R_{iso} 1 MΩ, C_Y 1 µF'; 50e3, 1e-6, 'fault, R_{iso} 50 kΩ, C_Y 1 µF'; 1e6, 4e-6, 'healthy, R_{iso} 1 MΩ, C_Y 4 µF'}; res = cell(1, 3);
for k = 1:3
    set_param([m '/Riso'], 'R', num2str(cs{k, 1})); set_param([m '/CY'], 'c', sprintf('%.12g', cs{k, 2}));
    o = sim(m); s = sig(o, 'vm'); if interp1(s.t, s.y, 0.9) < 0, s.y = -s.y; end
    j = s.t > 4.8 & s.t < 4.99; vm = mean(abs(s.y(j))); Rest = Rm*(U/vm - 1);
    tau = (Rm*cs{k, 1}/(Rm + cs{k, 1}))*cs{k, 2};
    res{k} = struct('s', s, 'vm', vm, 'Rest', Rest, 'tau', tau);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:3, fprintf('%s: Vm %.2f V -> Riso est %.0f kOhm, tau %.0f ms\n', cs{k, 3}, res{k}.vm, res{k}.Rest/1e3, res{k}.tau*1e3); end
cols = {C('green'), C('red'), C('orange')};
[f, ax] = newFig(1, 1.3);
for k = 1:3, plot(ax(1), res{k}.s.t, res{k}.s.y, 'Color', cols{k}); end
xlim(ax(1), [0 6]); ylim(ax(1), [-105 105]); ylabel(ax(1), 'V across R_m 100 kΩ (V)');
xlabel(ax(1), 'time (s);  IMD injects ±50 V at 0.5 Hz (1 s per half period) between chassis and the HV system');
legend(ax(1), arrayfun(@(k) sprintf('%s → %.0f kΩ measured, τ = %.0f ms', cs{k, 3}, res{k}.Rest/1e3, res{k}.tau*1e3), 1:3, 'UniformOutput', false), ...
    'Location', 'southoutside', 'Box', 'on', 'Color', 'w');
ttl(f, 'Q16.35  Insulation monitoring: R_{iso} from the settled current, C_Y sets how long it takes');
footer(f, m); exportFig(f, cfg, 'q16_35');
end

% =========================================================================
%  T16.8 helpers: AC source and diode bridge
% =========================================================================
function acSrc(m, tag, Vpk, f, ph)
% Controlled voltage source tag: + at tag:L1, - at tag:R2; v = Vpk*sin(2*pi*f*t + ph)
add(m, tag, lib('CV'));
add(m, ['Sin_' tag], 'simulink/Sources/Sine Wave', 'Amplitude', num2str(Vpk), 'Frequency', num2str(2*pi*f), ...
    'Phase', num2str(ph), 'SampleTime', '0');
add(m, ['S2PS_' tag], 'nesl_utility/Simulink-PS Converter', 'Unit', 'V');
add_line(m, ['Sin_' tag '/1'], ['S2PS_' tag '/1'], 'autorouting', 'on'); w(m, ['S2PS_' tag ':R1'], [tag ':R1']);
end

function dbridge(m, a, b, P, N)
% Full-wave bridge: AC nodes a, b; DC + at P, DC - at N (each a 'Blk:port' string of an existing block)
nm = {'Db1', 'Db2', 'Db3', 'Db4'}; for k = 1:4, add(m, nm{k}, lib('D'), 'Vf', '0.9', 'Ron', '0.01', 'Goff', '1e-8'); end
w(m, a, 'Db1:L1'); w(m, 'Db1:R1', P); w(m, b, 'Db2:L1'); w(m, 'Db2:R1', P);
w(m, N, 'Db3:L1'); w(m, 'Db3:R1', a); w(m, N, 'Db4:L1'); w(m, 'Db4:R1', b);
end

function r = pqMeasure(v, i, f, tEnd)
% PF, THD and odd harmonics (rms) over the last full period ending at tEnd
T = 1/f; tt = linspace(tEnd - T, tEnd, 2001)'; tt(end) = [];
vv = interp1(v.t, v.y, tt); ii = interp1(i.t, i.y, tt);
r.P = mean(vv.*ii); r.Vrms = sqrt(mean(vv.^2)); r.Irms = sqrt(mean(ii.^2)); r.PF = r.P/(r.Vrms*r.Irms);
X = fft(ii)/numel(ii); h = 2*abs(X(2:41))/sqrt(2);   % rms of harmonics 1..40
r.h = h; r.THD = sqrt(sum(h(2:end).^2))/h(1);
end

% =========================================================================
%  Q16.36  Diode bridge + bulk capacitor vs an ideal PFC (emulated resistor)
% =========================================================================
function q36(cfg)
Vpk = 230*sqrt(2); f = 50; P = 1000;
m = newModel('q16_36_rectifier_pf');
acSrc(m, 'Vac', Vpk, f, 0);
add(m, 'Rl', lib('R'), 'R', '0.4'); add(m, 'Ll', lib('L'), 'l', '200e-6');
iMeas(m, 'iin', 'Vac:L1', 'Rl:L1'); w(m, 'Rl:R1', 'Ll:L1');
add(m, 'Cb', lib('C'), 'c', '470e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '300');
add(m, 'RL', lib('R'), 'R', '88');
dbridge(m, 'Ll:R1', 'Vac:R2', 'Cb:L1', 'GND:L1'); w(m, 'Cb:R1', 'GND:L1'); w(m, 'Cb:L1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vMeas(m, 'vin', 'Vac:L1', 'Vac:R2'); vMeas(m, 'vdc', 'Cb:L1', 'GND:L1');
setSim(m, 0.3, 'MaxStep', '2e-5');
o = sim(m); va = sig(o, 'vin'); ia = sig(o, 'iin'); vd = sig(o, 'vdc');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ra = pqMeasure(va, ia, f, 0.3);
% ideal PFC: resistive input, same power
m2 = newModel('q16_36_ideal_pfc'); acSrc(m2, 'Vac', Vpk, f, 0); w(m2, 'Vac:R2', 'GND:L1');
add(m2, 'Re', lib('R'), 'R', num2str(230^2/ra.P)); iMeas(m2, 'iin', 'Vac:L1', 'Re:L1'); w(m2, 'Re:R1', 'GND:L1');
vMeas(m2, 'vin', 'Vac:L1', 'GND:L1'); setSim(m2, 0.06, 'MaxStep', '2e-5');
o = sim(m2); vb = sig(o, 'vin'); ib = sig(o, 'iin'); close_system(m2, 0);
rb = pqMeasure(vb, ib, f, 0.06);
lim = [2.30 1.14 0.77 0.40 0.33 0.21 0.15*15/15 0.15*15/17 0.15*15/19];   % IEC 61000-3-2 class A, h = 3..19
fprintf('rectifier: P %.0f W, Irms %.2f A, Ipk %.1f A, PF %.3f, THD %.0f %%, h3 %.2f h5 %.2f h7 %.2f A, Vdc %.0f-%.0f V\n', ra.P, ra.Irms, max(ia.y(ia.t > 0.28)), ra.PF, 100*ra.THD, ra.h(3), ra.h(5), ra.h(7), min(vd.y(vd.t > 0.28)), max(vd.y(vd.t > 0.28)));
fprintf('ideal PFC: P %.0f W, Irms %.2f A, Ipk %.1f A, PF %.3f\n', rb.P, rb.Irms, max(ib.y(ib.t > 0.04)), rb.PF);
t0 = 0.26; [f1, ax] = newFig(3, [1 1 0.9]);
j = va.t >= t0; yyaxis(ax(1), 'left'); plot(ax(1), (va.t(j) - t0)*1e3, va.y(j), '-', 'Color', C('gray')); ylabel(ax(1), 'line voltage (V)'); ylim(ax(1), [-400 400]);
ax(1).YColor = C('gray');
yyaxis(ax(1), 'right'); j = ia.t >= t0; plot(ax(1), (ia.t(j) - t0)*1e3, ia.y(j), '-', 'Color', C('red')); ylabel(ax(1), 'current (A)'); ylim(ax(1), [-35 35]); ax(1).YColor = C('red');
xlim(ax(1), [0 40]); xlabel(ax(1), sprintf('time (ms);  diode bridge + 470 µF, 1 kW:  I_{pk} %.1f A, I_{rms} %.2f A, PF %.2f, THD %.0f %%', max(ia.y(ia.t > 0.28)), ra.Irms, ra.PF, 100*ra.THD));
tb = 0.02; j = vb.t >= tb & vb.t <= tb + 0.04; yyaxis(ax(2), 'left'); plot(ax(2), (vb.t(j) - tb)*1e3, vb.y(j), '-', 'Color', C('gray')); ylim(ax(2), [-400 400]); ylabel(ax(2), 'line voltage (V)'); ax(2).YColor = C('gray');
yyaxis(ax(2), 'right'); plot(ax(2), (ib.t(j) - tb)*1e3, ib.y(j), '-', 'Color', C('green')); ylim(ax(2), [-35 35]); ylabel(ax(2), 'current (A)'); ax(2).YColor = C('green');
xlim(ax(2), [0 40]); xlabel(ax(2), sprintf('time (ms);  ideal PFC (input looks like a %.0f Ω resistor), 1 kW:  I_{pk} %.1f A, I_{rms} %.2f A, PF %.3f', 230^2/ra.P, max(ib.y(ib.t > 0.04)), rb.Irms, rb.PF));
hn = 3:2:19; b = bar(ax(3), hn, [ra.h(hn) rb.h(hn)], 'grouped'); b(1).FaceColor = C('red'); b(2).FaceColor = C('green');
plot(ax(3), hn, lim, 'k_', 'MarkerSize', 14, 'LineWidth', 2);
xlim(ax(3), [2 20]); set(ax(3), 'XTick', hn); ylabel(ax(3), 'harmonic current (A rms)'); xlabel(ax(3), 'harmonic order;  black bars = IEC 61000-3-2 class A limits');
legend(ax(3), {'bridge + capacitor', 'ideal PFC', 'class A limit'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
ttl(f1, 'Q16.36  Why a charger needs PFC: a capacitor-input rectifier draws current only at the peaks');
footer(f1, m); exportFig(f1, cfg, 'q16_36');
end

% =========================================================================
%  Q16.37  CCM boost PFC with hysteretic current control
% =========================================================================
function q37(cfg)
Vpk = 230*sqrt(2); f = 50; P = 3300; Vo = 400; Lb = 500e-6; band = 1.5;
Ipk = 2*P/Vpk*1.03;
m = newModel('q16_37_boost_pfc');
acSrc(m, 'Vac', Vpk, f, 0);
add(m, 'Cx', lib('C'), 'c', '1e-6', 'c_unit', 'F'); add(m, 'Rd', lib('R'), 'R', '1');
add(m, 'Lb', lib('L'), 'l', sprintf('%g', Lb)); add(m, 'Sw', lib('SW'), 'R_closed', '0.03', 'G_open', '1e-9');
add(m, 'Do', lib('D'), 'Vf', '1.0', 'Ron', '0.02', 'Goff', '1e-9');
add(m, 'Co', lib('C'), 'c', '1e-3', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', num2str(Vo));
add(m, 'RL', lib('R'), 'R', num2str(Vo^2/P));
iMeas(m, 'iin', 'Vac:L1', 'Rd:L1');
dbridge(m, 'Rd:R1', 'Vac:R2', 'Cx:L1', 'GND:L1'); w(m, 'Cx:R1', 'GND:L1');
iMeas(m, 'il', 'Cx:L1', 'Lb:L1');
w(m, 'Lb:R1', 'Sw:L1'); w(m, 'Sw:R2', 'GND:L1'); w(m, 'Lb:R1', 'Do:L1'); w(m, 'Do:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1');
w(m, 'Do:R1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vMeas(m, 'vin', 'Vac:L1', 'Vac:R2'); vMeas(m, 'vo', 'Co:L1', 'GND:L1');
% current reference = |v_in| * Ipk/Vpk (sine template), hysteretic comparator
add(m, 'Abs', 'simulink/Math Operations/Abs'); add_line(m, 'Sin_Vac/1', 'Abs/1', 'autorouting', 'on');
add(m, 'Kref', 'simulink/Math Operations/Gain', 'Gain', num2str(Ipk/Vpk)); add_line(m, 'Abs/1', 'Kref/1', 'autorouting', 'on');
logSig(m, 'iref', 'Kref/1');
add(m, 'Err', 'simulink/Math Operations/Sum', 'Inputs', '+-'); add_line(m, 'Kref/1', 'Err/1', 'autorouting', 'on');
add(m, 'LagI', 'simulink/Continuous/Transfer Fcn', 'Numerator', '1', 'Denominator', '[5e-8 1]'); add_line(m, 'PS2S_il/1', 'LagI/1', 'autorouting', 'on');
add_line(m, 'LagI/1', 'Err/2', 'autorouting', 'on');
add(m, 'Hys', 'simulink/Discontinuities/Relay', 'OnSwitchValue', num2str(band), 'OffSwitchValue', num2str(-band), 'OnOutputValue', '1', 'OffOutputValue', '0');
add_line(m, 'Err/1', 'Hys/1', 'autorouting', 'on');
add(m, 'S2PS_g', 'nesl_utility/Simulink-PS Converter', 'Unit', '1'); add_line(m, 'Hys/1', 'S2PS_g/1', 'autorouting', 'on'); w(m, 'S2PS_g:R1', 'Sw:R1');
logSig(m, 'g', 'Hys/1');
setSim(m, 0.06, 'MaxStep', '1e-7'); set_param(m, 'MaxConsecutiveZCs', '1000000');
o = sim(m); va = sig(o, 'vin'); ii = sig(o, 'iin'); il = sig(o, 'il'); ir = sig(o, 'iref'); vo = sig(o, 'vo'); g = sig(o, 'g');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
r = pqMeasure(va, ii, f, 0.06);
% switching frequency vs phase: count rising gate edges per 0.5 ms window
gt = g.t(g.t > 0.04); gy = g.y(g.t > 0.04) > 0.5; ed = gt([false; diff(gy) > 0]);
tc = 0.04:0.5e-3:0.06; fsw = histcounts(ed, tc)/0.5e-3; tm = tc(1:end-1) + 0.25e-3;
fprintf('boost PFC: P %.0f W, PF %.4f, THD %.1f %%, Vo %.0f-%.0f V, fsw max %.0f kHz, min %.0f kHz\n', r.P, r.PF, 100*r.THD, min(vo.y(vo.t > 0.04)), max(vo.y(vo.t > 0.04)), max(fsw)/1e3, min(fsw(fsw > 0))/1e3);
t0 = 0.04; [f1, ax] = newFig(3, [1 0.9 0.7]);
j = il.t >= t0; plot(ax(1), (il.t(j) - t0)*1e3, il.y(j), 'Color', C('blue'));
j = ir.t >= t0; plot(ax(1), (ir.t(j) - t0)*1e3, ir.y(j), '--', 'Color', C('dark'));
xlim(ax(1), [0 20]); ylim(ax(1), [-2 26]); ylabel(ax(1), 'inductor current (A)');
xlabel(ax(1), sprintf('time (ms);  230 V / 50 Hz → 400 V, 3.3 kW, L = 500 µH, hysteresis band ±%.1f A', band));
legend(ax(1), {'inductor current', 'reference k·|v_{in}|'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
tz = 0.045; jz = il.t >= tz - 0.15e-3 & il.t <= tz + 0.15e-3; jr = ir.t >= tz - 0.15e-3 & ir.t <= tz + 0.15e-3;
plot(ax(2), (il.t(jz) - tz)*1e6, il.y(jz), 'Color', C('blue')); plot(ax(2), (ir.t(jr) - tz)*1e6, ir.y(jr), '--', 'Color', C('dark'));
plot(ax(2), (ir.t(jr) - tz)*1e6, ir.y(jr) + band, ':', 'Color', C('gray')); plot(ax(2), (ir.t(jr) - tz)*1e6, ir.y(jr) - band, ':', 'Color', C('gray'));
xlim(ax(2), [-150 150]); ylabel(ax(2), 'i_L at the crest (A)'); xlabel(ax(2), 'time around the line peak (µs);  dotted: hysteresis band');
plot(ax(3), (tm - t0)*1e3, fsw/1e3, 'o-', 'Color', C('orange'), 'MarkerSize', 3);
xlim(ax(3), [0 20]); ylabel(ax(3), 'f_{sw} (kHz)'); xlabel(ax(3), sprintf('time (ms);  input current PF %.4f, THD %.1f %%;  f_{sw} highest where |v_{in}| = V_o/2', r.PF, 100*r.THD));
ttl(f1, 'Q16.37  CCM boost PFC: the inductor current follows a rectified-sine reference');
footer(f1, m); exportFig(f1, cfg, 'q16_37');
end

% =========================================================================
%  Q16.38  DC-link: 100 Hz power ripple and a one-cycle line dropout
% =========================================================================
function q38(cfg)
P = 3300; Vo = 400; f = 50; T = 0.25; td = 0.1;
tt = (0:2e-5:T)'; s2 = 2*sin(2*pi*f*tt).^2; s2(tt >= td & tt < td + 0.01) = 0; iin = P/Vo*s2;
m = newModel('q16_38_dclink');
add(m, 'Iin', lib('CI')); w(m, 'Iin:L1', 'GND:L1');
add(m, 'Co', lib('C'), 'c', '470e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', num2str(Vo));
w(m, 'Iin:R2', 'Co:L1'); w(m, 'Co:R1', 'GND:L1');
add(m, 'Ipl', lib('CI')); w(m, 'Ipl:L1', 'GND:L1'); w(m, 'Ipl:R2', 'Co:L1');
vMeas(m, 'vo', 'Co:L1', 'GND:L1');
fbDrive(m, 'p', 'Ipl:R1', sprintf('%g*u/(u^2 + 4)', P), 'PS2S_vo/1', 'A', 1, 1e-6);
% PFC as a unity-PF power source: p_in = 2 sin^2(wt) * (P + Kv*(400 - v)), i = p_in / v  (Kv: slow voltage loop)
hws = get_param(m, 'ModelWorkspace'); assignin(hws, 'u_s2', [tt s2]);
add(m, 'FW_s2', 'simulink/Sources/From Workspace', 'VariableName', 'u_s2', 'Interpolate', 'on', 'OutputAfterFinalValue', 'Holding final value');
add(m, 'LagV', 'simulink/Continuous/Transfer Fcn', 'Numerator', '1', 'Denominator', '[1e-6 1]'); add_line(m, 'PS2S_vo/1', 'LagV/1', 'autorouting', 'on');
add(m, 'Mx', 'simulink/Signal Routing/Mux', 'Inputs', '2'); add_line(m, 'LagV/1', 'Mx/1', 'autorouting', 'on'); add_line(m, 'FW_s2/1', 'Mx/2', 'autorouting', 'on');
add(m, 'FcnIn', 'simulink/User-Defined Functions/Fcn', 'Expr', sprintf('-u(2)*(%g + 10*(%g - u(1)))*u(1)/(u(1)^2 + 4)', P, Vo)); add_line(m, 'Mx/1', 'FcnIn/1', 'autorouting', 'on');
add(m, 'S2PS_in', 'nesl_utility/Simulink-PS Converter', 'Unit', 'A'); add_line(m, 'FcnIn/1', 'S2PS_in/1', 'autorouting', 'on'); w(m, 'S2PS_in:R1', 'Iin:R1');
logSig(m, 'iin', 'FcnIn/1');
setSim(m, T, 'MaxStep', '2e-5');
Cs = [470e-6 1.5e-3]; res = cell(1, 2);
for k = 1:2
    set_param([m '/Co'], 'c', sprintf('%g', Cs(k))); o = sim(m); s = sig(o, 'vo'); ii = sig(o, 'iin'); ii.y = -ii.y;
    j = s.t > 0.06 & s.t < 0.1; res{k} = struct('s', s, 'ii', ii, 'pp', max(s.y(j)) - min(s.y(j)), 'vmin', min(s.y(s.t > td)));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2, fprintf('C %.0f uF: ripple %.1f V pp, dropout minimum %.0f V\n', Cs(k)*1e6, res{k}.pp, res{k}.vmin); end
cols = {C('red'), C('green')};
[f1, ax] = newFig(2, [1 1]);
plot(ax(1), res{2}.ii.t*1e3, res{2}.ii.y, 'Color', C('blue')); yline(ax(1), P/Vo, '--', 'Color', C('dark'), 'HandleVisibility', 'off');
text(ax(1), 162, P/Vo - 1.6, sprintf('load current P/V = %.2f A', P/Vo), 'FontSize', 8, 'Color', C('dark'));
xlim(ax(1), [40 200]); ylim(ax(1), [-1 24]); ylabel(ax(1), 'PFC output current (A)');
xlabel(ax(1), 'time (ms);  unity-PF input → PFC output current 2P/V·sin²(ωt) at 100 Hz;  10 ms line dropout at 100 ms (1.5 mF case)');
text(ax(1), 100.5, 3, 'line dropout', 'FontSize', 8, 'Color', C('blue'));
for k = 1:2, plot(ax(2), res{k}.s.t*1e3, res{k}.s.y, 'Color', cols{k}); end
yline(ax(2), 300, '--', 'Color', C('orange'), 'HandleVisibility', 'off'); text(ax(2), 42, 290, 'DC/DC UVLO 300 V', 'FontSize', 8, 'Color', C('orange'));
xlim(ax(2), [40 200]); ylim(ax(2), [0 470]); ylabel(ax(2), 'DC-link voltage (V)'); xlabel(ax(2), 'time (ms);  constant-power 3.3 kW DC/DC load;  slow PFC voltage loop recharges the link after the dropout');
legend(ax(2), arrayfun(@(k) sprintf('%.0f µF: ripple %.0f V pk-pk, minimum %.0f V', Cs(k)*1e6, res{k}.pp, res{k}.vmin), 1:2, 'UniformOutput', false), 'Location', 'southwest', 'Box', 'on', 'Color', 'w');
ttl(f1, 'Q16.38  Single-phase PFC: the DC-link capacitor buffers the 100 Hz power ripple and line dropouts');
footer(f1, m); exportFig(f1, cfg, 'q16_38');
end

% =========================================================================
%  Q16.39  Plug-in inrush into the bulk capacitor: precharge resistor + bypass relay
% =========================================================================
function q39(cfg)
Vpk = 230*sqrt(2); f = 50; T = 0.25;
m = newModel('q16_39_inrush');
acSrc(m, 'Vac', Vpk, f, pi/2);
add(m, 'Rl', lib('R'), 'R', '0.25'); add(m, 'Ll', lib('L'), 'l', '20e-6');
iMeas(m, 'iin', 'Vac:L1', 'Rl:L1'); w(m, 'Rl:R1', 'Ll:L1');
add(m, 'Rp', lib('R'), 'R', '10'); add(m, 'Sr', lib('SW'), 'R_closed', '0.01', 'G_open', '1e-12');
w(m, 'Ll:R1', 'Rp:L1'); w(m, 'Ll:R1', 'Sr:L1'); w(m, 'Sr:R2', 'Rp:R1');
add(m, 'Cb', lib('C'), 'c', '1e-3', 'c_unit', 'F'); add(m, 'Rb', lib('R'), 'R', '100e3');
dbridge(m, 'Rp:R1', 'Vac:R2', 'Cb:L1', 'GND:L1'); w(m, 'Cb:R1', 'GND:L1'); w(m, 'Cb:L1', 'Rb:L1'); w(m, 'Rb:R1', 'GND:L1');
vMeas(m, 'vdc', 'Cb:L1', 'GND:L1');
drive(m, 'r', 'Sr:R1', [0 1; 1 1], '1');
setSim(m, T, 'MaxStep', '1e-5'); hws = get_param(m, 'ModelWorkspace');
sw = @(tr) [0 0; tr 0; tr + 1e-6 1; 1 1];
cs = {[0 1; 1 1], 'no limiting', NaN; sw(0.04), '10 Ω precharge, relay closes too early (40 ms)', 0.04; sw(0.15), '10 Ω precharge, relay closes at 150 ms', 0.15}; res = cell(1, 3);
for k = 1:3
    assignin(hws, 'u_r', cs{k, 1}); o = sim(m); a = sig(o, 'iin'); b = sig(o, 'vdc');
    r = struct('i', a, 'v', b, 'ipk', max(abs(a.y)), 'i2t', trapz(a.t, a.y.^2), 'ipk2', NaN, 'vrel', NaN);
    if ~isnan(cs{k, 3}), tr = cs{k, 3}; r.ipk2 = max(abs(a.y(a.t > tr & a.t < tr + 0.02))); r.ipk1 = max(abs(a.y(a.t < tr))); r.vrel = interp1(b.t, b.y, tr); end
    res{k} = r;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:3, fprintf('%s: Ipk %.1f A, I2t %.2f A2s, at relay: Vdc %.0f V, spike %.1f A\n', cs{k, 2}, res{k}.ipk, res{k}.i2t, res{k}.vrel, res{k}.ipk2); end
t95 = res{3}.v.t(find(res{3}.v.y > 0.95*Vpk, 1)); fprintf('10 ohm: 95 %% of peak at %.0f ms; resistor energy %.0f J\n', t95*1e3, 0.5*1e-3*Vpk^2);
cols = {C('red'), C('orange'), C('green')};
[f1, ax] = newFig(3, [0.9 1 0.8]);
plot(ax(1), res{1}.i.t*1e3, res{1}.i.y, 'Color', cols{1}); xlim(ax(1), [0 5]); ylabel(ax(1), 'line current (A)');
xlabel(ax(1), sprintf('time (ms);  plug-in at the voltage peak into an empty 1 mF, line 0.25 Ω + 20 µH, no limiting:  I_{pk} %.0f A, I²t %.0f A²s', res{1}.ipk, res{1}.i2t));
for k = 2:3, plot(ax(2), res{k}.i.t*1e3, res{k}.i.y, 'Color', cols{k}); end
xlim(ax(2), [0 200]); ylabel(ax(2), 'line current (A)');
xlabel(ax(2), sprintf('time (ms);  10 Ω precharge: %.1f A peak;  relay at 40 ms → %.0f A spike;  relay at 150 ms → %.1f A', res{3}.ipk1, res{2}.ipk2, res{3}.ipk2));
legend(ax(2), cs(2:3, 2), 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
for k = 1:3, plot(ax(3), res{k}.v.t*1e3, res{k}.v.y, 'Color', cols{k}); end
yline(ax(3), 0.95*Vpk, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(3), 162, 0.95*Vpk - 30, '95 % of the line peak', 'FontSize', 8, 'Color', C('gray'));
xlim(ax(3), [0 200]); ylim(ax(3), [0 360]); ylabel(ax(3), 'bulk capacitor (V)'); xlabel(ax(3), 'time (ms)');
ttl(f1, 'Q16.39  Plugging in the charger: inrush into an empty bulk capacitor');
footer(f1, m); exportFig(f1, cfg, 'q16_39');
end

% =========================================================================
%  Q16.40  EMI-filter X-capacitors and light-load power factor
% =========================================================================
function q40(cfg)
Vpk = 230*sqrt(2); f = 50;
m = newModel('q16_40_xcap_pf');
acSrc(m, 'Vac', Vpk, f, 0); w(m, 'Vac:R2', 'GND:L1');
add(m, 'Cx', lib('C'), 'c', '2.2e-6', 'c_unit', 'F'); add(m, 'Re', lib('R'), 'R', '100');
iMeas(m, 'iin', 'Vac:L1', 'Cx:L1'); w(m, 'Cx:R1', 'GND:L1'); w(m, 'Cx:L1', 'Re:L1'); w(m, 'Re:R1', 'GND:L1');
vMeas(m, 'vin', 'Vac:L1', 'GND:L1'); setSim(m, 0.06, 'MaxStep', '2e-5');
Ps = [25 50 100 200 400 800 1600 3300]; PF = zeros(size(Ps)); keep = struct();
for k = 1:numel(Ps)
    set_param([m '/Re'], 'R', num2str(230^2/Ps(k))); o = sim(m); v = sig(o, 'vin'); i = sig(o, 'iin');
    r = pqMeasure(v, i, f, 0.06); PF(k) = r.PF;
    if Ps(k) == 50, keep.v = v; keep.i = i; keep.r = r; end
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('X-cap 2.2 uF: Ic %.3f A; PF: %s\n', 230*2*pi*f*2.2e-6, sprintf('%.0f W %.3f; ', [Ps; PF]));
% phase shift of the current zero crossing at 50 W
t0 = 0.04; j = keep.i.t >= t0;
[f1, ax] = newFig(2, [1 1]);
yyaxis(ax(1), 'left'); jv = keep.v.t >= t0; plot(ax(1), (keep.v.t(jv) - t0)*1e3, keep.v.y(jv), '-', 'Color', C('gray')); ylim(ax(1), [-400 400]); ylabel(ax(1), 'line voltage (V)'); ax(1).YColor = C('gray');
yyaxis(ax(1), 'right'); plot(ax(1), (keep.i.t(j) - t0)*1e3, keep.i.y(j), '-', 'Color', C('red')); ylim(ax(1), [-0.45 0.45]); ylabel(ax(1), 'line current (A)'); ax(1).YColor = C('red');
xlim(ax(1), [0 20]); xlabel(ax(1), sprintf('time (ms);  50 W charger standby/trickle load with 2.2 µF of X-capacitors:  current leads by %.0f°, PF %.2f', acosd(keep.r.PF), keep.r.PF));
set(ax(2), 'XScale', 'log'); plot(ax(2), Ps, PF, 'o-', 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 4);
yline(ax(2), 0.9, '--', 'Color', C('orange'), 'HandleVisibility', 'off'); text(ax(2), 1500, 0.88, 'PF 0.9', 'FontSize', 8, 'Color', C('orange'));
for k = [1 2 3 5 8], text(ax(2), Ps(k)*1.08, PF(k) - 0.025, sprintf('%.2f', PF(k)), 'FontSize', 7.8, 'Color', C('blue')); end
xlim(ax(2), [20 4000]); ylim(ax(2), [0.5 1.03]); ylabel(ax(2), 'power factor'); xlabel(ax(2), 'input power (W);  X-cap current 230 V × ωC = 0.16 A leads by 90° at every load');
ttl(f1, 'Q16.40  Light load: the EMI filter''s X-capacitors pull the power factor down');
footer(f1, m); exportFig(f1, cfg, 'q16_40');
end

% =========================================================================
%  T16.9 helpers: thermal networks in the electrical analogue (1 V = 1 °C, 1 A = 1 W, 1 Ω = 1 K/W, 1 F = 1 J/K)
% =========================================================================
function m = thermNet(name, r, tau, taps, ntc)
% Foster chain junction -> coolant.  Stage k = R(k) || C(k) = tau(k)/r(k).  Node 'RFk:L1' is the input of stage k
% (k = 1: junction).  Coolant temperature = controlled voltage source Tc (drive 'c'); loss = current source Pin (drive 'p').
m = newModel(name); n = numel(r);
add(m, 'Tc', lib('CV')); w(m, 'Tc:R2', 'GND:L1');
for k = 1:n
    add(m, sprintf('RF%d', k), lib('R'), 'R', num2str(r(k)));
    add(m, sprintf('CF%d', k), lib('C'), 'c', num2str(tau(k)/r(k)), 'c_unit', 'F');
    w(m, sprintf('RF%d:L1', k), sprintf('CF%d:L1', k)); w(m, sprintf('RF%d:R1', k), sprintf('CF%d:R1', k));
    if k > 1, w(m, sprintf('RF%d:R1', k - 1), sprintf('RF%d:L1', k)); end
end
w(m, sprintf('RF%d:R1', n), 'Tc:L1');
add(m, 'Pin', lib('CI')); w(m, 'Pin:L1', 'RF1:L1'); w(m, 'Pin:R2', 'GND:L1');
vMeas(m, 'tj', 'RF1:L1', 'GND:L1');
for k = 1:size(taps, 1), vMeas(m, taps{k, 1}, sprintf('RF%d:L1', taps{k, 2}), 'GND:L1'); end
if nargin > 4 && ~isempty(ntc)
    add(m, 'RNa', lib('R'), 'R', num2str(ntc.Ra)); add(m, 'RNb', lib('R'), 'R', num2str(ntc.Rb));
    add(m, 'CN', lib('C'), 'c', num2str(ntc.C), 'c_unit', 'F');
    w(m, sprintf('RF%d:L1', ntc.ka), 'RNa:L1'); w(m, 'RNa:R1', 'RNb:L1'); w(m, 'RNb:R1', sprintf('RF%d:L1', ntc.kb));
    w(m, 'RNa:R1', 'CN:L1'); w(m, 'CN:R1', 'Tc:L1');
    vMeas(m, 'tn', 'RNa:R1', 'GND:L1');
end
drive(m, 'p', 'Pin:R1', [0 0; 1 0], 'A'); drive(m, 'c', 'Tc:R1', [0 25; 1 25], 'V');
end

function o = thermRun(m, tp, tc, tags)
% tp, tc: [t value] tables for loss (W) and coolant (°C).  Returns struct with t and the tagged node temperatures.
persistent sg
if isempty(sg), sg = 1; end
hws = get_param(m, 'ModelWorkspace');
for pass = 1:2
    assignin(hws, 'u_p', [tp(:, 1) sg*tp(:, 2)]); assignin(hws, 'u_c', tc);
    r = sim(m); s = sig(r, 'tj'); o.t = s.t; o.tj = s.y;
    c = interp1(tc(:, 1), tc(:, 2), o.t, 'previous', 'extrap');
    if mean(o.tj - c) >= -1e-9, break; end
    sg = -sg;   % current-source orientation: flip once and rerun
end
for k = 1:numel(tags), s = sig(r, tags{k}); o.(tags{k}) = interp1(s.t, s.y, o.t); end
end

function tu = steps(tv, pv, T)
% piecewise-constant table: value pv(k) from time tv(k); 1 µs edges
tu = [0 pv(1)];
for k = 2:numel(tv), tu = [tu; tv(k) - 1e-6 pv(k - 1); tv(k) pv(k)]; end %#ok<AGROW>
tu = [tu; T pv(end)];
end

% =========================================================================
%  Q16.41  Steady-state R_th chain: junction -> case -> TIM -> cold plate -> coolant
% =========================================================================
function q41(cfg)
rjc = [0.03 0.07 0.05]; tjc = [0.002 0.015 0.08];
r = [rjc 0.10 0.12]; tau = [tjc 0.6 8]; P = 150; Tw = 65; T = 100;
m = thermNet('q16_41_rth_chain', r, tau, {'tcase', 4; 'tplate', 5});
setSim(m, T, 'MaxStep', '0.05');
tp = steps([0 1e-3], [0 P], T); tc = [0 Tw; T Tw];
o1 = thermRun(m, tp, tc, {'tcase', 'tplate'});
set_param([m '/RF4'], 'R', '0.2');   % pumped-out / dried thermal interface: 0.10 -> 0.20 K/W (same heat capacity)
set_param([m '/CF4'], 'c', num2str(0.6/0.10));
o2 = thermRun(m, tp, tc, {'tcase', 'tplate'});
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fin = @(o) [o.tj(end) o.tcase(end) o.tplate(end)];
f1 = fin(o1); f2 = fin(o2);
fprintf('TIM 0.10: Tj %.1f, Tcase %.1f, Tplate %.1f C;  TIM 0.20: Tj %.1f, Tcase %.1f, Tplate %.1f C\n', f1, f2);
k63 = find(o1.tj - Tw >= 0.632*(f1(1) - Tw), 1); fprintf('63 %% of the Tj rise after %.2f s\n', o1.t(k63));
[f, ax] = newFig(2, [1 0.6]);
semilogx(ax(1), o1.t, o1.tj, 'Color', C('red')); semilogx(ax(1), o1.t, o1.tcase, 'Color', C('orange'));
semilogx(ax(1), o1.t, o1.tplate, 'Color', C('blue')); semilogx(ax(1), o2.t, o2.tj, '--', 'Color', C('red'));
set(ax(1), 'XScale', 'log'); xlim(ax(1), [1e-4 T]); ylim(ax(1), [60 145]);
yline(ax(1), Tw, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
ylabel(ax(1), 'temperature (°C)');
xlabel(ax(1), sprintf('time after a %d W loss step (s, log);  coolant %d °C;  the die''s own R_{th,jc} settles in ~0.1 s', P, Tw));
legend(ax(1), {'junction', 'case (module baseplate)', 'cold plate', 'junction, TIM dried out (0.20 K/W)'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w');
mark(ax(1), T*0.6, f1(1), sprintf('T_j %.1f °C', f1(1)), -0.12, -0.10, C('red'));
mark(ax(1), T*0.6, f2(1), sprintf('%.1f °C', f2(1)), -0.12, 0.06, C('red'));
mark(ax(1), 8, interp1(o1.t, o1.tplate, 8), 'cold plate: τ ≈ 8 s', -0.1, 0.12, C('blue'));
d1 = [f1(1) - f1(2), f1(2) - f1(3), f1(3) - Tw]; d2 = [f2(1) - f2(2), f2(2) - f2(3), f2(3) - Tw];
b = barh(ax(2), [1 2], [d1; d2], 'stacked', 'BarWidth', 0.55);
b(1).FaceColor = C('red'); b(2).FaceColor = C('orange'); b(3).FaceColor = C('blue');
set(ax(2), 'YTick', [1 2], 'YTickLabel', {'TIM 0.10 K/W', 'TIM 0.20 K/W'}, 'YDir', 'reverse'); xlim(ax(2), [0 105]);
for j = 1:2
    dd = [d1; d2]; x0 = 0;
    for k = 1:3, text(ax(2), x0 + dd(j, k)/2, j, sprintf('%.1f K', dd(j, k)), 'HorizontalAlignment', 'center', 'Color', 'w', 'FontSize', 7.8, 'FontWeight', 'bold'); x0 = x0 + dd(j, k); end
end
legend(ax(2), {'R_{th,jc} 0.15', 'R_{th,ch} (TIM)', 'R_{th,h-coolant} 0.12'}, 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
xlabel(ax(2), sprintf('steady temperature rise above the coolant (K) at %d W:  ΔT = P·ΣR_{th}', P));
ttl(f, 'Q16.41  Junction temperature from the R_{th} chain: 150 W per switch, 65 °C coolant');
footer(f, m); exportFig(f, cfg, 'q16_41');
end

% =========================================================================
%  Q16.42  Transient thermal impedance Z_th(t) and pulse loading
% =========================================================================
function q42(cfg)
r = [0.012 0.040 0.058 0.040]; tau = [3e-4 3e-3 0.03 0.15]; Tcase = 25;
m = thermNet('q16_42_zth', r, tau, {});
hws = get_param(m, 'ModelWorkspace'); %#ok<NASGU>
setSim(m, 3, 'MaxStep', '2e-3');
tc = [0 Tcase; 3 Tcase];
o1 = thermRun(m, steps([0 1e-6], [0 1], 3), tc, {}); z = o1.tj - Tcase;
Pp = 1500;
set_param(m, 'StopTime', '0.1', 'MaxStep', '1e-4');
o2 = thermRun(m, steps([0 0.01 0.02], [0 Pp 0], 0.1), [0 Tcase; 0.1 Tcase], {});
ton = 1e-3 + (0:0.02:1.48); tv = reshape([ton; ton + 0.01], 1, []); pv = repmat([Pp 0], 1, numel(ton));
set_param(m, 'StopTime', '1.5', 'MaxStep', '2e-4');
o3 = thermRun(m, steps([0 tv], [0 pv], 1.5), [0 Tcase; 1.5 Tcase], {});
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
zt = @(t) sum(r.*(1 - exp(-t./tau)));
dT1 = max(o2.tj) - Tcase; k = o3.t > 1.3;
fprintf('Zth(1ms) %.4f, Zth(10ms) %.4f, Zth(100ms) %.4f, Rth %.3f K/W;  single 10 ms %d W pulse: dTj %.1f K (P*Zth %.1f, P*Rth %.0f);  50%% repetitive: Tj %.1f..%.1f C (mean-power estimate %.1f)\n', ...
    zt(1e-3), zt(1e-2), zt(0.1), sum(r), Pp, dT1, Pp*zt(0.01), Pp*sum(r), min(o3.tj(k)), max(o3.tj(k)), Tcase + Pp/2*sum(r));
[f, ax] = newFig(3, [1 0.7 0.7]);
loglog(ax(1), o1.t(o1.t > 1e-5), z(o1.t > 1e-5), 'Color', C('blue')); set(ax(1), 'XScale', 'log', 'YScale', 'log');
xlim(ax(1), [1e-5 3]); ylim(ax(1), [1e-3 0.3]); set(ax(1), 'YTick', [1e-3 1e-2 0.1]); yline(ax(1), sum(r), '--', 'Color', C('gray'));
text(ax(1), 1.3e-5, sum(r)*1.25, sprintf('R_{th,jc} = %.2f K/W (steady state)', sum(r)), 'FontSize', 7.8, 'Color', C('gray'));
for tt = [1e-3 1e-2 0.1]
    plot(ax(1), tt, zt(tt), 'o', 'MarkerSize', 5, 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
    text(ax(1), tt*1.25, zt(tt)*0.6, sprintf('%.3f K/W at %g ms', zt(tt), tt*1e3), 'FontSize', 7.8, 'Color', C('blue'), 'BackgroundColor', 'w', 'EdgeColor', C('blue'), 'Margin', 1.5);
end
ylabel(ax(1), 'Z_{th,jc} (K/W)'); xlabel(ax(1), 'pulse length (s);  4-term Foster model from the datasheet, simulated with a 1 W step');
plot(ax(2), o2.t*1e3, o2.tj, 'Color', C('red')); xlim(ax(2), [0 100]); ylim(ax(2), [0 290]);
yline(ax(2), Tcase + Pp*sum(r), '--', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(2), 45, Tcase + Pp*sum(r) - 40, sprintf('if it used R_{th}: %d + %d × %.2f = %.0f °C', Tcase, Pp, sum(r), Tcase + Pp*sum(r)), 'FontSize', 7.8, 'Color', C('gray'));
mark(ax(2), 20, max(o2.tj), sprintf('%.0f °C = %d + %d × Z_{th}(10 ms)', max(o2.tj), Tcase, Pp), 0.06, -0.05, C('red'));
ylabel(ax(2), 'T_j (°C)'); xlabel(ax(2), sprintf('time (ms);  single %d W pulse, 10 ms, case held at %d °C', Pp, Tcase));
plot(ax(3), o3.t, o3.tj, 'Color', C('red')); xlim(ax(3), [0 1.5]); ylim(ax(3), [0 250]);
yline(ax(3), Tcase + Pp/2*sum(r), '--', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(3), 0.02, 228, sprintf('mean power × R_{th} = %.0f °C', Tcase + Pp/2*sum(r)), 'FontSize', 7.8, 'Color', C('gray'));
mark(ax(3), o3.t(find(k, 1) + find(o3.tj(k) == max(o3.tj(k)), 1) - 1), max(o3.tj(k)), sprintf('peak %.0f °C', max(o3.tj(k))), -0.05, 0.17, C('red'));
ylabel(ax(3), 'T_j (°C)'); xlabel(ax(3), sprintf('time (s);  %d W, 10 ms on / 10 ms off (D = 0.5)', Pp));
ttl(f, 'Q16.42  Transient thermal impedance: short pulses see Z_{th}(t_p), not R_{th}');
footer(f, m); exportFig(f, cfg, 'q16_42');
end

% =========================================================================
%  Q16.43  Low output frequency / stall: junction-temperature ripple
% =========================================================================
function q43(cfg)
r = [0.012 0.040 0.058 0.040 0.10 0.12]; tau = [3e-4 3e-3 0.03 0.15 0.5 6]; Tw = 65; Ppk = 600; Rt = sum(r);
m = thermNet('q16_43_low_fout', r, tau, {});
fs = [50 20 10 5 2 1 0.5]; Tmx = zeros(size(fs)); Tmn = Tmx; keep = cell(1, numel(fs));
for k = 1:numel(fs)
    fo = fs(k); T = 30 + 3/fo; dt = 1/(fo*400);
    tt = (0:dt:T)'; pw = Ppk*max(sin(2*pi*fo*tt), 0).^2;
    set_param(m, 'StopTime', num2str(T)); setSim(m, T, 'MaxStep', num2str(1/(fo*200)));
    o = thermRun(m, [tt pw], [0 Tw; T Tw], {});
    j = o.t > T - 2/fo; Tmx(k) = max(o.tj(j)); Tmn(k) = min(o.tj(j)); keep{k} = o;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
kd = sqrt((Tmx(1) - Tw)/(Ppk*Rt));
fprintf('mean Tj %.1f C; Tj max / min:', Tw + Ppk/4*Rt); fprintf(' %g Hz %.1f/%.1f;', [fs; Tmx; Tmn]); fprintf('\nstall at full peak current: %.0f C; current for Tjmax(50 Hz) at stall: %.0f %%\n', Tw + Ppk*Rt, kd*100);
[f, ax] = newFig(2, [1 0.8]);
cols = {C('green'), C('red')}; ii = [1 6];
for q = 1:2
    o = keep{ii(q)}; fo = fs(ii(q)); T = o.t(end); j = o.t > T - 2;
    plot(ax(1), o.t(j) - (T - 2), o.tj(j), 'Color', cols{q});
end
yline(ax(1), Tw + Ppk/4*Rt, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(1), 1.58, 147, sprintf('mean %.0f °C (dotted)', Tw + Ppk/4*Rt), 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(1), [0 2]); ylim(ax(1), [80 200]); ylabel(ax(1), 'T_j (°C)');
legend(ax(1), {sprintf('f_{out} = 50 Hz: %.0f–%.0f °C', Tmn(1), Tmx(1)), sprintf('f_{out} = 1 Hz: %.0f–%.0f °C', Tmn(6), Tmx(6))}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
xlabel(ax(1), sprintf('time (s);  one switch, loss %d·sin²(ωt) W in its half cycle (150 W mean), coolant %d °C', Ppk, Tw));
semilogx(ax(2), fs, Tmx, 'o-', 'Color', C('red'), 'MarkerFaceColor', C('red')); semilogx(ax(2), fs, Tmn, 'o-', 'Color', C('blue'), 'MarkerFaceColor', C('blue'));
set(ax(2), 'XScale', 'log'); xlim(ax(2), [0.3 80]); ylim(ax(2), [20 320]);
yline(ax(2), 175, '--', 'Color', C('orange'), 'HandleVisibility', 'off'); text(ax(2), 6, 190, 'T_{j,max} 175 °C', 'FontSize', 7.8, 'Color', C('orange'));
yline(ax(2), Tw + Ppk*Rt, '--', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(2), 0.33, Tw + Ppk*Rt - 10, sprintf('stall (DC) at full peak current: %.0f °C → derate to %.0f %% current', Tw + Ppk*Rt, kd*100), 'FontSize', 7.8, 'Color', C('gray'));
legend(ax(2), {'T_j max', 'T_j min'}, 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
ylabel(ax(2), 'T_j (°C)'); xlabel(ax(2), 'inverter output frequency (Hz)  —  same rms current at every frequency');
ttl(f, 'Q16.43  Low output frequency and stall: the junction follows each half cycle');
footer(f, m); exportFig(f, cfg, 'q16_43');
end

% =========================================================================
%  Q16.44  Power cycling: ΔT_j of a drive cycle and LESIT lifetime
% =========================================================================
function q44(cfg)
r = [0.012 0.040 0.058 0.040 0.10 0.12]; tau = [3e-4 3e-3 0.03 0.15 0.5 6]; Tw = 65; T = 360;
m = thermNet('q16_44_power_cycling', r, tau, {});
setSim(m, T, 'MaxStep', '0.05');
Ph = [250 150]; Pl = 60; res = cell(1, 2); dT = zeros(1, 2); Tm = dT; Tx = dT;
for k = 1:2
    tv = sort([0:60:T-60, 10:60:T]); pv = repmat([Ph(k) Pl], 1, numel(tv)/2);
    o = thermRun(m, steps([0 tv(2:end)], [Pl pv(2:end)], T), [0 Tw; T Tw], {}); res{k} = o;
    j = o.t > T - 60; Tx(k) = max(o.tj(j)); dT(k) = Tx(k) - min(o.tj(j)); Tm(k) = (Tx(k) + min(o.tj(j)))/2;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
lesit = @(d, tm) 640*d.^-5.*exp(7.8e4./(8.314*(tm + 273.15)));
Nf = lesit(dT, Tm);
fprintf('250/150 W boost: dTj %.1f / %.1f K, Tm %.1f / %.1f C, Tjmax %.1f / %.1f C, LESIT Nf %.3g / %.3g cycles (ratio %.1f)\n', dT, Tm, Tx, Nf, Nf(2)/Nf(1));
[f, ax] = newFig(2, [0.9 1]);
cols = {C('red'), C('green')};
for k = 1:2, plot(ax(1), res{k}.t, res{k}.tj, 'Color', cols{k}); end
xlim(ax(1), [240 360]); ylim(ax(1), [80 200]); ylabel(ax(1), 'T_j (°C)');
legend(ax(1), {sprintf('%d W for 10 s: ΔT_j %.0f K', Ph(1), dT(1)), sprintf('%d W for 10 s: ΔT_j %.0f K', Ph(2), dT(2))}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
xlabel(ax(1), sprintf('time (s);  60 s cycle: 10 s acceleration, 50 s at %d W;  coolant %d °C', Pl, Tw));
d = logspace(log10(20), log10(120), 60);
loglog(ax(2), d, lesit(d, 100), 'Color', C('gray')); loglog(ax(2), d, lesit(d, 125), '--', 'Color', C('gray'));
set(ax(2), 'XScale', 'log', 'YScale', 'log'); xlim(ax(2), [20 120]); ylim(ax(2), [1e3 1e8]); set(ax(2), 'YTick', 10.^(3:8));
for k = 1:2, mark(ax(2), dT(k), Nf(k), sprintf('%.2g cycles', Nf(k)), 0.06, 0.1, cols{k}); end
legend(ax(2), {'T_m = 100 °C', 'T_m = 125 °C'}, 'Location', 'southwest', 'Box', 'on', 'Color', 'w');
ylabel(ax(2), 'cycles to failure N_f'); xlabel(ax(2), 'junction temperature swing ΔT_j (K);  LESIT: N_f = 640·ΔT_j^{-5}·exp(E_a/(R·T_m))');
ttl(f, 'Q16.44  Power cycling: half the ΔT_j at a lower T_m gives over 100× more cycles');
footer(f, m); exportFig(f, cfg, 'q16_44');
end

% =========================================================================
%  Q16.45  NTC on the substrate lags the junction: model-based T_j observer
% =========================================================================
function q45(cfg)
r = [0.012 0.040 0.058 0.040 0.10 0.12]; tau = [3e-4 3e-3 0.03 0.15 0.5 6]; T = 70;
ntc.ka = 5; ntc.kb = 6; ntc.Ra = 1.5; ntc.Rb = 1.5; ntc.C = 2;
m = thermNet('q16_45_ntc_observer', r, tau, {'tcase', 5}, ntc);
setSim(m, T, 'MaxStep', '5e-3');
cal = thermRun(m, steps([0 1e-6], [0 1], T), [0 0; T 0], {'tn'}); h = cal.tj - cal.tn;   % Z_th(j -> NTC), 1 W step
tv = [0 40 42]; pv = [100 300 100]; kerr = 0.9;   % observer model 10 % optimistic (ageing TIM, tolerance)
tc = steps([0 20], [65 75], T);
o = thermRun(m, steps(tv, pv, T), tc, {'tcase', 'tn'});
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
hz = @(t) interp1(cal.t, h, max(t, 0), 'linear', 'extrap').*(t > 0);
est = o.tn; dP = diff([0 pv]);
for k = 1:numel(tv), est = est + kerr*dP(k)*hz(o.t - tv(k)); end
naive = o.tn + interp1(tv, pv, o.t, 'previous', 'extrap')*h(end);
[tjx, jx] = max(o.tj .* (o.t > 39 & o.t < 45));
e1 = est - o.tj; e2 = naive - o.tj; w2 = o.t > 15;
fprintf('Zth j-NTC steady %.3f K/W; overload peak Tj %.1f C at %.2f s, NTC %.1f C; observer %.1f C (max err %.1f K); naive %.1f C (max err %.1f K)\n', ...
    h(end), tjx, o.t(jx), o.tn(jx), est(jx), max(abs(e1(w2))), naive(jx), max(abs(e2(w2))));
[f, ax] = newFig(2, [1 0.6]);
plot(ax(1), o.t, o.tj, 'Color', C('red')); plot(ax(1), o.t, o.tn, 'Color', C('blue')); plot(ax(1), o.t, est, '--', 'Color', C('dark'), 'LineWidth', 1.1);
plot(ax(1), o.t, naive, ':', 'Color', C('orange'), 'LineWidth', 1.4);
xlim(ax(1), [10 T]); ylim(ax(1), [60 190]); ylabel(ax(1), 'temperature (°C)');
legend(ax(1), {'junction (true)', 'NTC on the substrate', 'observer: T_{NTC} + P ⊗ Z_{th,j-NTC} (model 10 % low)', 'naive: T_{NTC} + P·R_{th,j-NTC}'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w');
mark(ax(1), o.t(jx), tjx, sprintf('T_j %.0f °C', tjx), 0.08, -0.02, C('red'));
mark(ax(1), o.t(jx), o.tn(jx), sprintf('NTC reads %.0f °C', o.tn(jx)), 0.1, 0.05, C('blue'));
text(ax(1), 20.5, 72, 'coolant 65 → 75 °C', 'FontSize', 7.8, 'Color', C('gray'));
xlabel(ax(1), 'time (s);  100 W per switch, 2 s overload at 300 W from 40 s (motor stall / hill start)');
plot(ax(2), o.t, e1, 'Color', C('dark')); plot(ax(2), o.t, e2, 'Color', C('orange'));
yline(ax(2), 0, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(2), [10 T]); ylim(ax(2), [-60 40]); ylabel(ax(2), 'estimate − true (K)');
legend(ax(2), {sprintf('observer (max |error| %.1f K)', max(abs(e1(w2)))), sprintf('naive (max |error| %.0f K)', max(abs(e2(w2))))}, 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
xlabel(ax(2), 'time (s)');
ttl(f, 'Q16.45  The substrate NTC is slow: estimate T_j with a thermal model, not the NTC alone');
footer(f, m); exportFig(f, cfg, 'q16_45');
end

% =========================================================================
%  T16.10 helpers: Monte Carlo with fast restart (runtime-tunable Simscape parameters)
% =========================================================================
function out = mcSim(m, names, vals)
% Run the model once per row of vals (N x numel(names)); each column sets a model-workspace variable.
hws = get_param(m, 'ModelWorkspace');
for j = 1:numel(names), assignin(hws, names{j}, vals(1, j)); end
N = size(vals, 1); in(1:N) = Simulink.SimulationInput(m);
for k = 1:N
    for j = 1:numel(names), in(k) = in(k).setVariable(names{j}, vals(k, j), 'Workspace', m); end
end
out = sim(in, 'UseFastRestart', 'on', 'ShowProgress', 'off', 'ShowSimulationManager', 'off');
end

function y = mcLast(out, tag)
% final value of a logged signal for every run
y = arrayfun(@(o) o.get(tag).Data(end), out); y = y(:);
end

function m = divModel(name)
% 800 V DC-link divider: four 1 MOhm top resistors (creepage / voltage rating) and a 12 kOhm bottom resistor.
m = newModel(name);
add(m, 'Vdc', lib('V'), 'v0', 'Vin', 'v0_conf', 'runtime'); w(m, 'Vdc:R1', 'GND:L1');
prev = 'Vdc:L1';
for k = 1:4
    add(m, sprintf('RT%d', k), lib('R'), 'R', sprintf('Rt%d', k), 'R_conf', 'runtime');
    w(m, prev, sprintf('RT%d:L1', k)); prev = sprintf('RT%d:R1', k);
end
add(m, 'RB', lib('R'), 'R', 'Rb', 'R_conf', 'runtime'); w(m, prev, 'RB:L1'); w(m, 'RB:R1', 'GND:L1');
vMeas(m, 'vo', 'RB:L1', 'GND:L1');
hws = get_param(m, 'ModelWorkspace'); assignin(hws, 'Vin', 800); assignin(hws, 'Rb', 12e3);
for k = 1:4, assignin(hws, sprintf('Rt%d', k), 1e6); end
setSim(m, 1e-3, 'MaxStep', '1e-4');
end

function c = cpk(x, lsl, usl)
mu = mean(x); s = std(x); c = min([(usl - mu)/(3*s), (mu - lsl)/(3*s)]);
end

% =========================================================================
%  Q16.46  Extreme value vs RSS vs Monte Carlo: DC-link voltage divider
% =========================================================================
function q46(cfg)
m = divModel('q16_46_divider_mc'); N = 1500; tol = 0.01; rng(46);
names = {'Rt1', 'Rt2', 'Rt3', 'Rt4', 'Rb'}; nom = [1e6 1e6 1e6 1e6 12e3];
Gn = 12e3/4.012e6; von = 800*Gn;
dU = (2*rand(N, 5) - 1)*tol; dG = randn(N, 5)*tol/3;
eU = (mcLast(mcSim(m, names, nom.*(1 + dU)), 'vo')/von - 1)*100;
eG = (mcLast(mcSim(m, names, nom.*(1 + dG)), 'vo')/von - 1)*100;
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
gmax = 12e3*1.01/(4e6*0.99 + 12e3*1.01); gmin = 12e3*0.99/(4e6*1.01 + 12e3*0.99);
eva = [gmin gmax]/Gn*100 - 100;
St = 4e6/4.012e6; rss = 100*tol*sqrt(St^2 + 4*(St/4)^2);
qU = prctile(eU, [0.135 99.865]); qG = prctile(eG, [0.135 99.865]); spec = 1.5;
fprintf('EVA %.3f/%.3f %%, RSS %.3f %%; MC uniform sigma %.3f, 99.73%% %.2f/%.2f, yield(+-%.1f%%) %.2f %%; MC gauss sigma %.3f, 99.73%% %.2f/%.2f, yield %.3f %%\n', ...
    eva, rss, std(eU), qU, spec, 100*mean(abs(eU) <= spec), std(eG), qG, 100*mean(abs(eG) <= spec));
[f, ax] = newFig(2, [0.8 0.8]);
ed = -2.2:0.05:2.2;
histogram(ax(1), eU, ed, 'FaceColor', C('orange'), 'EdgeColor', 'w', 'FaceAlpha', 0.85);
histogram(ax(2), eG, ed, 'FaceColor', C('blue'), 'EdgeColor', 'w', 'FaceAlpha', 0.85);
for a = 1:2
    xlim(ax(a), [-2.3 2.3]); yl = ylim(ax(a)); ylim(ax(a), [0 yl(2)*1.35]); yl = ylim(ax(a));
    xline(ax(a), eva, '-', 'Color', C('red'), 'LineWidth', 1.4, 'HandleVisibility', 'off');
    xline(ax(a), [-rss rss], '--', 'Color', C('green'), 'LineWidth', 1.4, 'HandleVisibility', 'off');
    text(ax(a), eva(2) - 0.04, yl(2)*0.92, sprintf('EVA ±%.2f %%', eva(2)), 'HorizontalAlignment', 'right', 'Color', C('red'), 'FontSize', 7.8);
    text(ax(a), rss + 0.04, yl(2)*0.70, sprintf('RSS ±%.2f %%', rss), 'Color', C('green'), 'FontSize', 7.8);
    ylabel(ax(a), 'units');
end
text(ax(1), -2.25, max(ylim(ax(1)))*0.92, sprintf('uniform ±1 %%:  σ = %.2f %%,  99.73 %% of units within %.2f…+%.2f %%', std(eU), qU), 'FontSize', 7.8, 'Color', C('orange'));
text(ax(2), -2.25, max(ylim(ax(2)))*0.92, sprintf('Gaussian, ±1 %% = 3σ:  σ = %.2f %%,  99.73 %% within %.2f…+%.2f %%', std(eG), qG), 'FontSize', 7.8, 'Color', C('blue'));
xlabel(ax(1), sprintf('divider gain error (%%);  %d Simscape runs, every resistor uniform within ±1 %%', N));
xlabel(ax(2), sprintf('divider gain error (%%);  %d runs, every resistor Gaussian with σ = 0.33 %%', N));
ttl(f, 'Q16.46  DC-link divider 4 × 1 MΩ + 12 kΩ, 1 % parts: extreme value vs RSS vs Monte Carlo');
footer(f, m); exportFig(f, cfg, 'q16_46');
end

% =========================================================================
%  Q16.47  Phase-current shunt + amplifier error budget versus current
% =========================================================================
function q47(cfg)
m = newModel('q16_47_shunt_budget'); N = 400; rng(47); T = 1;
add(m, 'Iph', lib('CI')); add(m, 'Rsh', lib('R'), 'R', 'Rs', 'R_conf', 'runtime');
w(m, 'Iph:L1', 'Rsh:L1'); w(m, 'Iph:R2', 'GND:L1'); w(m, 'Rsh:R1', 'GND:L1');
drive(m, 'i', 'Iph:R1', [0 0; T 600], 'A');
vMeas(m, 'vsh', 'Rsh:L1', 'GND:L1');
add(m, 'Abs', 'simulink/Math Operations/Abs'); add(m, 'Vos', 'simulink/Sources/Constant', 'Value', 'Vos');
add(m, 'Sum', 'simulink/Math Operations/Sum', 'Inputs', '++'); add(m, 'Ga', 'simulink/Math Operations/Gain', 'Gain', 'Ga');
add(m, 'S2PS_a', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V'); add(m, 'Amp', lib('CV'));
add_line(m, 'PS2S_vsh/1', 'Abs/1', 'autorouting', 'on'); add_line(m, 'Abs/1', 'Sum/1', 'autorouting', 'on');
add_line(m, 'Vos/1', 'Sum/2', 'autorouting', 'on'); add_line(m, 'Sum/1', 'Ga/1', 'autorouting', 'on'); add_line(m, 'Ga/1', 'S2PS_a/1', 'autorouting', 'on');
w(m, 'S2PS_a:R1', 'Amp:R1'); w(m, 'Amp:R2', 'GND:L1'); vMeas(m, 'vo', 'Amp:L1', 'GND:L1');
hws = get_param(m, 'ModelWorkspace'); assignin(hws, 'Rs', 100e-6); assignin(hws, 'Vos', 0); assignin(hws, 'Ga', 20);
setSim(m, T, 'MaxStep', '0.005');
% tolerances (limits): shunt 0.5 % (3 sigma), TCR 50 ppm/K x 100 K (uniform), gain 0.3 % (3 sigma), offset 150 uV (3 sigma), ADC reference 0.2 % (3 sigma)
lim = [0.005 0.005 0.003 150e-6 0.002];
eS = randn(N, 1)*lim(1)/3; eT = (2*rand(N, 1) - 1)*lim(2); eA = randn(N, 1)*lim(3)/3; vos = randn(N, 1)*lim(4)/3; eR = randn(N, 1)*lim(5)/3;
out = mcSim(m, {'Rs', 'Ga', 'Vos'}, [100e-6*(1 + eS + eT), 20*(1 + eA), vos]);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Iq = [10 20 30 50 75 100 150 200 300 400 500 600]; E = zeros(N, numel(Iq));
for k = 1:N
    s = out(k).get('vo'); i = 600*s.Time/T; v = squeeze(s.Data);
    Imeas = interp1(i, v, Iq)/(20*100e-6).*(1 + eR(k));
    E(k, :) = (Imeas./Iq - 1)*100;
end
offp = lim(4)./(100e-6*Iq)*100; gainE = sum(lim([1 2 3 5]))*100;
eva = gainE + offp; rss = sqrt(sum((lim([1 2 3 5])*100).^2) + offp.^2);
q = prctile(E, [0.135 99.865]);
j50 = Iq == 50; j500 = Iq == 500;
fprintf('EVA at 50/500 A: %.2f / %.2f %%;  RSS %.2f / %.2f %%;  MC 99.73%% band at 50 A %.2f..%.2f, at 500 A %.2f..%.2f %%\n', eva(j50), eva(j500), rss(j50), rss(j500), q(1, j50), q(2, j50), q(1, j500), q(2, j500));
[f, ax] = newFig(2, [1 0.7]);
for k = 1:60, semilogx(ax(1), Iq, E(k, :), '-', 'Color', [C('gray') 0.25], 'LineWidth', 0.6, 'HandleVisibility', 'off'); end
semilogx(ax(1), Iq, eva, '-', 'Color', C('red')); semilogx(ax(1), Iq, -eva, '-', 'Color', C('red'), 'HandleVisibility', 'off');
semilogx(ax(1), Iq, rss, '--', 'Color', C('green')); semilogx(ax(1), Iq, -rss, '--', 'Color', C('green'), 'HandleVisibility', 'off');
semilogx(ax(1), Iq, q(2, :), '-', 'Color', C('blue'), 'LineWidth', 1.2); semilogx(ax(1), Iq, q(1, :), '-', 'Color', C('blue'), 'LineWidth', 1.2, 'HandleVisibility', 'off');
set(ax(1), 'XScale', 'log', 'XTick', [20 50 100 200 500], 'XTickLabel', {'20', '50', '100', '200', '500'}); xlim(ax(1), [20 600]); ylim(ax(1), [-10 10]);
yline(ax(1), [-2 2], ':', 'Color', C('orange'), 'HandleVisibility', 'off'); text(ax(1), 590, 2.8, 'target ±2 %', 'FontSize', 7.8, 'Color', C('orange'), 'HorizontalAlignment', 'right');
legend(ax(1), {'extreme value (all limits add)', 'RSS', sprintf('Monte Carlo 99.73 %% band (%d units)', N)}, 'Location', 'southeast', 'Box', 'on', 'Color', 'w', 'FontSize', 7.5);
mark(ax(1), 50, eva(j50), sprintf('50 A: EVA ±%.1f %%, RSS ±%.1f %%, MC ±%.1f %%', eva(j50), rss(j50), max(abs(q(:, j50)))), 0.05, 0.15, C('red'));
ylabel(ax(1), 'current error (%)'); xlabel(ax(1), 'phase current (A, log);  100 µΩ shunt, gain 20, 150 µV offset;  gray: 60 simulated units');
contrib = [lim(1) lim(2) lim(3) lim(5)]*100; lab = {'shunt tol.', 'shunt TCR', 'amp gain', 'ADC ref', 'amp offset'};
B = [contrib offp(j50); contrib offp(j500)];
b = bar(ax(2), B', 'grouped'); b(1).FaceColor = C('orange'); b(2).FaceColor = C('blue');
set(ax(2), 'XTick', 1:5, 'XTickLabel', lab); ylim(ax(2), [0 3.6]); ylabel(ax(2), 'error limit (%)');
legend(ax(2), {'at 50 A', 'at 500 A'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w');
xlabel(ax(2), 'error budget per contributor: offset dominates at low current, gain terms at high current');
ttl(f, 'Q16.47  Phase-current sensing error budget: offset ∝ 1/I, gain errors constant');
footer(f, m); exportFig(f, cfg, 'q16_47');
end

% =========================================================================
%  Q16.48  Over-current comparator: static trip level and dynamic trip current
% =========================================================================
function q48(cfg)
m = newModel('q16_48_ocp_trip'); N = 1000; rng(48); T = 30e-6; didt = 40e6;
add(m, 'FW_i', 'simulink/Sources/From Workspace', 'VariableName', 'u_i', 'Interpolate', 'on', 'OutputAfterFinalValue', 'Holding final value');
add(m, 'Gk', 'simulink/Math Operations/Gain', 'Gain', 'kg'); add(m, 'S2PS_i', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V');
add_line(m, 'FW_i/1', 'Gk/1', 'autorouting', 'on'); add_line(m, 'Gk/1', 'S2PS_i/1', 'autorouting', 'on');
add(m, 'Sen', lib('CV')); w(m, 'S2PS_i:R1', 'Sen:R1'); w(m, 'Sen:R2', 'GND:L1');
add(m, 'Rf', lib('R'), 'R', 'Rf', 'R_conf', 'runtime'); add(m, 'Cf', lib('C'), 'c', 'Cf', 'c_unit', 'F', 'c_conf', 'runtime');
w(m, 'Sen:L1', 'Rf:L1'); w(m, 'Rf:R1', 'Cf:L1'); w(m, 'Cf:R1', 'GND:L1');
add(m, 'Vr', lib('V'), 'v0', 'Vref', 'v0_conf', 'runtime'); w(m, 'Vr:R1', 'GND:L1');
add(m, 'R1', lib('R'), 'R', 'R1v', 'R_conf', 'runtime'); add(m, 'R2', lib('R'), 'R', 'R2v', 'R_conf', 'runtime');
w(m, 'Vr:L1', 'R1:L1'); w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'GND:L1');
vMeas(m, 'vs', 'Sen:L1', 'GND:L1'); vMeas(m, 'vf', 'Cf:L1', 'GND:L1'); vMeas(m, 'vt', 'R2:L1', 'GND:L1');
hws = get_param(m, 'ModelWorkspace'); assignin(hws, 'u_i', [0 0; T didt*T]);
nm = {'kg', 'Rf', 'Cf', 'Vref', 'R1v', 'R2v'}; nv = [4e-3 1e3 1e-9 3.3 1e3 32e3];
for j = 1:6, assignin(hws, nm{j}, nv(j)); end
setSim(m, T, 'MaxStep', '2e-8');
set_param([m '/S2PS_i'], 'FilteringAndDerivatives', 'filter', 'InputFilterTimeConstant', '1e-9');
sg = [0.015 0.01 0.10 0.01 0.01 0.01]/3;          % 3 sigma = sense gain 1.5 %, R 1 %, C 10 %, Vref 1 %, divider 1 %
X = nv.*(1 + randn(N, 6).*sg); X(1, :) = nv;
vos = randn(N, 1)*5e-3/3; vos(1) = 0; tpd = 100e-9 + 100e-9*rand(N, 1); tpd(1) = 150e-9;
out = mcSim(m, nm, X);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Ist = zeros(N, 1); Idyn = Ist;
for k = 1:N
    vt = out(k).get('vt').Data(end) + vos(k); s = out(k).get('vf'); t = s.Time; v = squeeze(s.Data);
    Ist(k) = vt/X(k, 1);
    j = find(v >= vt, 1); tc = interp1(v(j-1:j), t(j-1:j), vt);
    Idyn(k) = didt*(tc + tpd(k));
end
c1 = cpk(Ist, 700, inf); c2 = cpk(Idyn, -inf, 950);
eva_st = [3.3*0.99*32e3*0.99/(1e3*1.01 + 32e3*0.99) - 5e-3, 3.3*1.01*32e3*1.01/(1e3*0.99 + 32e3*1.01) + 5e-3]./[4e-3*1.015 4e-3*0.985];
tauMax = 1.01e3*1.1e-9; eva_dy = eva_st(2) + didt*(tauMax + 200e-9);
fprintf('static trip nominal %.0f A, MC mean %.0f sigma %.1f min %.0f, EVA %.0f..%.0f A, Cpk(>700) %.2f;  dynamic trip nominal %.0f A, MC mean %.0f sigma %.1f max %.0f, EVA max %.0f A, Cpk(<950) %.2f\n', ...
    Ist(1), mean(Ist), std(Ist), min(Ist), eva_st, c1, Idyn(1), mean(Idyn), std(Idyn), max(Idyn), eva_dy, c2);
[f, ax] = newFig(2, [0.9 0.9]);
s = out(1).get('vs'); plot(ax(1), s.Time*1e6, squeeze(s.Data), 'Color', C('gray'));
s = out(1).get('vf'); plot(ax(1), s.Time*1e6, squeeze(s.Data), 'Color', C('blue'));
yline(ax(1), out(1).get('vt').Data(end), '--', 'Color', C('red'));
xlim(ax(1), [17 23]); ylim(ax(1), [2.6 3.8]);
mark(ax(1), Ist(1)/didt*1e6, out(1).get('vt').Data(end), sprintf('raw signal hits 3.2 V at %.0f A', Ist(1)), 0.03, 0.32, C('gray'));
mark(ax(1), Idyn(1)/didt*1e6 - 0.15, out(1).get('vt').Data(end), sprintf('filtered: trips at %.0f A (incl. 150 ns delay)', Idyn(1)), 0.04, -0.3, C('blue'));
legend(ax(1), {'sense voltage 4 mV/A', 'after 1 kΩ / 1 nF filter', 'threshold 3.2 V'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w');
ylabel(ax(1), 'voltage (V)'); xlabel(ax(1), 'time (µs);  short circuit through the motor cable: 40 A/µs (nominal unit)');
ed = 640:5:1000;
histogram(ax(2), Ist, ed, 'FaceColor', C('green'), 'EdgeColor', 'w'); histogram(ax(2), Idyn, ed, 'FaceColor', C('blue'), 'EdgeColor', 'w');
xline(ax(2), 700, '-', 'Color', C('orange'), 'LineWidth', 1.4, 'HandleVisibility', 'off'); xline(ax(2), 950, '-', 'Color', C('red'), 'LineWidth', 1.4, 'HandleVisibility', 'off');
xline(ax(2), eva_st(1), ':', 'Color', C('green'), 'LineWidth', 1.4, 'HandleVisibility', 'off'); xline(ax(2), eva_dy, ':', 'Color', C('blue'), 'LineWidth', 1.4, 'HandleVisibility', 'off');
xlim(ax(2), [640 1000]); yl = ylim(ax(2)); ylim(ax(2), [0 yl(2)*1.7]); yl = ylim(ax(2));
text(ax(2), 703, yl(2)*0.5, 'must not trip below 700 A', 'FontSize', 7.8, 'Color', C('orange'));
text(ax(2), 947, yl(2)*0.5, 'SC limit 950 A', 'FontSize', 7.8, 'Color', C('red'), 'HorizontalAlignment', 'right');
text(ax(2), eva_st(1) - 3, yl(2)*0.3, sprintf('EVA %.0f A', eva_st(1)), 'FontSize', 7.8, 'Color', C('green'), 'HorizontalAlignment', 'right');
text(ax(2), eva_dy + 3, yl(2)*0.3, sprintf('EVA %.0f A', eva_dy), 'FontSize', 7.8, 'Color', C('blue'));
legend(ax(2), {sprintf('static trip level: σ %.0f A, C_{pk} %.2f', std(Ist), c1), sprintf('trip current at 40 A/µs: σ %.0f A, C_{pk} %.2f', std(Idyn), c2)}, 'Location', 'north', 'Box', 'on', 'Color', 'w');
ylabel(ax(2), 'units'); xlabel(ax(2), sprintf('current (A);  %d Simscape runs: sense gain, divider, reference, filter R/C, comparator offset and delay', N));
ttl(f, 'Q16.48  Over-current trip: static level and dynamic trip current');
footer(f, m); exportFig(f, cfg, 'q16_48');
end

% =========================================================================
%  Q16.49  Drift budget: temperature and ageing after end-of-line calibration
% =========================================================================
function q49(cfg)
m = divModel('q16_49_drift'); U = 30; rng(49);
Tk = [-40 -25 -10 5 25 45 65 85 105 125]; nT = numel(Tk);
r0 = 1 + randn(U, 5)*0.01/3;                         % initial tolerance (3 sigma 1 %)
tc = [randn(U, 4)*100/3, randn(U, 1)*25/3]*1e-6;     % TCR: HV thick film 100 ppm/K, bottom thin film 25 ppm/K (3 sigma)
ag = [0.002 + 0.003*rand(U, 4), 0.0005*randn(U, 1)];  % 15-year ageing: HV top resistors drift up 0.2..0.5 %
ref0 = 1 + randn(U, 1)*0.005/3; reftc = (2*rand(U, 1) - 1)*20e-6; refag = randn(U, 1)*0.001/3;
X = zeros(U*nT, 5); Xa = X;
for u = 1:U
    for k = 1:nT
        dT = Tk(k) - 25; row = (u - 1)*nT + k;
        X(row, :) = [1e6 1e6 1e6 1e6 12e3].*r0(u, :).*(1 + tc(u, :)*dT);
        Xa(row, :) = X(row, :).*(1 + ag(u, :));
    end
end
vo = mcLast(mcSim(m, {'Rt1', 'Rt2', 'Rt3', 'Rt4', 'Rb'}, X), 'vo'); voa = mcLast(mcSim(m, {'Rt1', 'Rt2', 'Rt3', 'Rt4', 'Rb'}, Xa), 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Gn = 12e3/4.012e6; raw = zeros(U, nT); cal = raw; aged = raw; k25 = find(Tk == 25);
for u = 1:U
    ix = (u - 1)*nT + (1:nT);
    vref = 2.5*ref0(u)*(1 + reftc(u)*(Tk - 25)); vrefa = vref*(1 + refag(u));
    rd = vo(ix)'./vref*2.5/Gn; rda = voa(ix)'./vrefa*2.5/Gn;   % reading of the DC-link voltage
    raw(u, :) = (rd/800 - 1)*100; g = 800/rd(k25);
    cal(u, :) = (rd*g/800 - 1)*100; aged(u, :) = (rda*g/800 - 1)*100;
end
fprintf('raw error max %.2f %%; after 25 C calibration max %.3f %%; after 15 y ageing max %.2f %%, min %.2f %%\n', max(abs(raw(:))), max(abs(cal(:))), max(aged(:)), min(aged(:)));
[f, ax] = newFig(2, [0.8 1]);
plot(ax(1), Tk, raw', '-', 'Color', [C('orange') 0.55], 'LineWidth', 0.9);
xlim(ax(1), [-45 130]); ylim(ax(1), [-2 2]); yline(ax(1), [-1 1], ':', 'Color', C('red'));
ylabel(ax(1), 'error (%)'); xlabel(ax(1), sprintf('temperature (°C);  %d simulated units before calibration: initial tolerance of resistors and reference dominates', U));
text(ax(1), -42, 1.7, sprintf('raw: up to ±%.1f %%', max(abs(raw(:)))), 'FontSize', 7.8, 'Color', C('orange'));
plot(ax(2), Tk, cal', '-', 'Color', [C('blue') 0.6], 'LineWidth', 0.9); plot(ax(2), Tk, aged', '-', 'Color', [C('red') 0.5], 'LineWidth', 0.9);
xlim(ax(2), [-45 130]); ylim(ax(2), [-1.2 0.6]); yline(ax(2), -1, ':', 'Color', C('red'));
text(ax(2), -42, 0.45, sprintf('after one-point calibration at 25 °C: within ±%.2f %% (temperature drift only)', max(abs(cal(:)))), 'FontSize', 7.8, 'Color', C('blue'));
text(ax(2), -42, -0.92, sprintf('after 15 years: %.2f…%.2f %% — HV resistors drift up, calibration cannot remove it', min(aged(:)), max(aged(:))), 'FontSize', 7.8, 'Color', C('red'));
ylabel(ax(2), 'error (%)'); xlabel(ax(2), 'temperature (°C);  budget ±1 %: initial tolerance is calibrated out, drift and ageing must fit');
ttl(f, 'Q16.49  DC-link measurement: tolerance budget vs drift budget');
footer(f, m); exportFig(f, cfg, 'q16_49');
end

% =========================================================================
%  Q16.50  Dead time vs gate-drive delay spread: Monte Carlo and Cpk
% =========================================================================
function q50(cfg)
m = newModel('q16_50_deadtime'); N = 1000; rng(50); T = 150e-9; DT = 50e-9;
sides = {'h', [18 -4]; 'l', [-4 18]};
for s = 1:2
    p = sides{s, 1}; v = sides{s, 2};
    add(m, ['D' p], lib('CV')); w(m, ['D' p ':R2'], 'GND:L1');
    drive(m, p, ['D' p ':R1'], [0 v(1); 1e-10 v(2); T v(2)], 'V');
    add(m, ['Rg' p], lib('R'), 'R', ['R' p], 'R_conf', 'runtime');
    add(m, ['Ci' p], lib('C'), 'c', ['C' p], 'c_unit', 'F', 'c_conf', 'runtime', 'vc_specify', 'on', 'vc', num2str(v(1)), 'vc_priority', 'High');
    w(m, ['D' p ':L1'], ['Rg' p ':L1']); w(m, ['Rg' p ':R1'], ['Ci' p ':L1']); w(m, ['Ci' p ':R1'], 'GND:L1');
    vMeas(m, ['v' p], ['Ci' p ':L1'], 'GND:L1');
end
hws = get_param(m, 'ModelWorkspace'); assignin(hws, 'Rh', 4.5); assignin(hws, 'Rl', 4.5); assignin(hws, 'Ch', 4e-9); assignin(hws, 'Cl', 4e-9);
setSim(m, T, 'MaxStep', '2e-10');
for sd = {'h', 'l'}, set_param([m '/S2PS_' sd{1}], 'FilteringAndDerivatives', 'filter', 'InputFilterTimeConstant', '1e-11'); end
% total gate resistance = driver 1 Ohm (+-30 %) + external 2 Ohm (+-1 %) + internal 1.5 Ohm (+-20 %); C_iss 4 nF +-10 %  (limits = 3 sigma)
rg = @(n) 1*(1 + randn(n, 1)*0.1) + 2*(1 + randn(n, 1)*0.01/3) + 1.5*(1 + randn(n, 1)*0.2/3);
X = [rg(N), rg(N), 4e-9*(1 + randn(N, 1)*0.1/3), 4e-9*(1 + randn(N, 1)*0.1/3)];
X(1, :) = [4.5 4.5 4e-9 4e-9];
vthH = 4.5 + randn(N, 1)*0.9/3; vthL = 2.7 + randn(N, 1)*0.9/3;    % HS stops conducting at the Miller plateau; LS starts at V_th
tpH = 60e-9 + randn(N, 1)*20e-9/3; tpL = 60e-9 + randn(N, 1)*20e-9/3;
vthH(1) = 4.5; vthL(1) = 2.7; tpH(1) = 60e-9; tpL(1) = 60e-9;
out = mcSim(m, {'Rh', 'Rl', 'Ch', 'Cl'}, X);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
mg = zeros(N, 1);
for k = 1:N
    a = out(k).get('vh'); b = out(k).get('vl');
    [ta, ia] = unique(a.Time); va = squeeze(a.Data); va = va(ia); [tb, ib] = unique(b.Time); vb = squeeze(b.Data); vb = vb(ib);
    ja = find(va <= vthH(k), 1); jb = find(vb >= vthL(k), 1);
    if isempty(ja) || isempty(jb) || ja < 2 || jb < 2, mg(k) = NaN; continue; end
    toff = interp1(va(ja-1:ja), ta(ja-1:ja), vthH(k)); ton = interp1(vb(jb-1:jb), tb(jb-1:jb), vthL(k));
    mg(k) = (DT + tpL(k) + ton) - (tpH(k) + toff);
end
mg = mg(~isnan(mg))*1e9;
tauX = (1.3 + 2.02 + 1.8)*4.4e-9; tauN = (0.7 + 1.98 + 1.2)*3.6e-9;
evaM = DT*1e9 + 40 + tauN*1e9*log(22/(22 - 4 - 1.8)) - 80 - tauX*1e9*log(22/(4.5 - 0.9 + 4));
c = mean(mg)/(3*std(mg)); pfail = 0.5*erfc(mean(mg)/std(mg)/sqrt(2));
fprintf('margin nominal %.1f ns, MC mean %.1f sigma %.2f min %.1f ns, Cpk %.2f, predicted overlap rate %.2g (%.1f ppm), EVA worst %.1f ns, DT for Cpk 1.67: %.0f ns\n', ...
    mg(1), mean(mg), std(mg), min(mg), c, pfail, pfail*1e6, evaM, DT*1e9 - mean(mg) + 5*std(mg));
[f, ax] = newFig(2, [0.9 0.9]);
a = out(1).get('vh'); b = out(1).get('vl');
plot(ax(1), (a.Time + 60e-9)*1e9, squeeze(a.Data), 'Color', C('red')); plot(ax(1), (b.Time + DT + 60e-9)*1e9, squeeze(b.Data), 'Color', C('blue'));
yline(ax(1), 4.5, ':', 'Color', C('red'), 'HandleVisibility', 'off'); yline(ax(1), 2.7, ':', 'Color', C('blue'), 'HandleVisibility', 'off');
xline(ax(1), 0, '-', 'Color', C('gray'), 'HandleVisibility', 'off'); xline(ax(1), DT*1e9, '-', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(1), 1, -6, 'PWM: HS off', 'FontSize', 7.8, 'Color', C('gray')); text(ax(1), DT*1e9 + 1, -6, sprintf('LS on (+%.0f ns dead time)', DT*1e9), 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(1), [-10 220]); ylim(ax(1), [-8 20]);
legend(ax(1), {'high-side v_{GS} (turn-off)', 'low-side v_{GS} (turn-on)'}, 'Location', 'east', 'Box', 'on', 'Color', 'w');
ylabel(ax(1), 'v_{GS} (V)'); xlabel(ax(1), sprintf('time (ns);  nominal unit: 60 ns driver delay, R_g 4.5 Ω, C_{iss} 4 nF → margin %.0f ns', mg(1)));
histogram(ax(2), mg, 40, 'FaceColor', C('blue'), 'EdgeColor', 'w');
xline(ax(2), 0, '-', 'Color', C('red'), 'LineWidth', 1.4, 'HandleVisibility', 'off'); xline(ax(2), evaM, ':', 'Color', C('red'), 'LineWidth', 1.4, 'HandleVisibility', 'off');
yl = ylim(ax(2)); ylim(ax(2), [0 yl(2)*1.3]); yl = ylim(ax(2)); xlim(ax(2), [min(evaM, -5) - 5, max(mg) + 5]);
text(ax(2), 0.8, yl(2)*0.92, 'shoot-through', 'FontSize', 7.8, 'Color', C('red'));
text(ax(2), evaM + 0.8, yl(2)*0.7, sprintf('EVA %.0f ns', evaM), 'FontSize', 7.8, 'Color', C('red'));
text(ax(2), max(mg), yl(2)*0.92, sprintf('mean %.1f ns, σ %.1f ns, C_{pk} %.2f (≈%.2g ppm overlap)', mean(mg), std(mg), c, pfail*1e6), 'FontSize', 7.8, 'Color', C('blue'), 'HorizontalAlignment', 'right');
ylabel(ax(2), 'units'); xlabel(ax(2), sprintf('dead-time margin (ns);  %d Simscape runs: driver delay, R_g, C_{iss}, thresholds', N));
ttl(f, sprintf('Q16.50  %d ns dead time: Monte Carlo margin and C_{pk} instead of stacking every worst case', DT*1e9));
footer(f, m); exportFig(f, cfg, 'q16_50');
end

% =========================================================================
%  T16.11 helpers: inverter + PMSM back-EMF model for safe-state studies
% =========================================================================
function m = pmsmInv(name, E, fe, T, Lph, Rph, Cdc, V0)
% Three legs on a DC link (Cdc, initial V0, battery disconnected), each phase: L, R, back-EMF E·sin.
% Gates: model-workspace tables u_gh1..3 / u_gl1..3 (default all off = freewheel).
m = newModel(name);
add(m, 'Cdc', lib('C'), 'c', num2str(Cdc), 'c_unit', 'F', 'vc_specify', 'on', 'vc', num2str(V0), 'vc_priority', 'High');
w(m, 'Cdc:R1', 'GND:L1');
t = (0:2e-6:T)';
for k = 1:3
    s = num2str(k);
    leg(m, 'Cdc:L1', 'GND:L1', s);
    drive(m, ['gh' s], ['SH' s ':R1'], [0 0; T 0], '1');
    drive(m, ['gl' s], ['SL' s ':R1'], [0 0; T 0], '1');
    add(m, ['L' s], lib('L'), 'l', num2str(Lph));
    add(m, ['R' s], lib('R'), 'R', num2str(Rph));
    add(m, ['E' s], lib('CV'));
    iMeas(m, ['i' s], ['SH' s ':R2'], ['L' s ':L1']);
    w(m, ['L' s ':R1'], ['R' s ':L1']); w(m, ['R' s ':R1'], ['E' s ':L1']);
    drive(m, ['e' s], ['E' s ':R1'], [t, E*sin(2*pi*fe*t - 2*pi*(k - 1)/3)], 'V');
end
w(m, 'E1:R2', 'E2:R2'); w(m, 'E2:R2', 'E3:R2');
add(m, 'Rn', lib('R'), 'R', '1e6'); w(m, 'E1:R2', 'Rn:L1'); w(m, 'Rn:R1', 'GND:L1');   % defines the floating star point
vMeas(m, 'vdc', 'Cdc:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-6');
end

function r = pmsmRun(m, E, fe, pp, asc_t, T)
% asc_t = time at which all low-side switches close (Inf = stay in freewheel).
hws = get_param(m, 'ModelWorkspace');
for k = 1:3
    if isinf(asc_t), u = [0 0; T 0]; else, u = [0 0; asc_t 0; asc_t + 1e-7 1; T 1]; end
    assignin(hws, sprintf('u_gl%d', k), u);
end
o = [];
for tr = 0:5      % if the solver cannot initialise at the exact switching instant, shift it by a few µs
    try, o = sim(m); break; catch e
        if isinf(asc_t) || tr == 5, rethrow(e); end
        asc_t = asc_t + 3e-6;
        for k = 1:3, assignin(hws, sprintf('u_gl%d', k), [0 0; asc_t 0; asc_t + 1e-7 1; T 1]); end
    end
end
r.asc_t = asc_t; v = sig(o, 'vdc'); r.t = v.t; r.vdc = v.y;
P = 0;
for k = 1:3
    s = sig(o, sprintf('i%d', k)); ik = interp1(s.t, s.y, r.t); r.i(:, k) = ik;
    P = P + E*sin(2*pi*fe*r.t - 2*pi*(k - 1)/3).*ik;
end
r.Tbrake = -P/(2*pi*fe/pp);      % braking torque on the shaft (N·m)
end

% =========================================================================
%  Q16.51  Safe state at high speed: freewheel (all off) vs active short circuit
% =========================================================================
function q51(cfg)
E = 650; fe = 800; pp = 4; L = 300e-6; R = 0.01; T = 8e-3;
m = pmsmInv('q16_51_safe_state', E, fe, T, L, R, 500e-6, 800);
fw = pmsmRun(m, E, fe, pp, Inf, T); asc = pmsmRun(m, E, fe, pp, 0, T);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Isc = E/sqrt(R^2 + (2*pi*fe*L)^2); k2 = asc.t > 6e-3;
fprintf('freewheel: Vdc max %.0f V, braking torque mean %.1f Nm (last 2 ms), peak phase current %.0f A;  ASC: Vdc %.0f V, Isc theory %.0f A, sim steady peak %.0f A, transient peak %.0f A, torque mean %.2f Nm\n', ...
    max(fw.vdc), mean(fw.Tbrake(fw.t > 6e-3)), max(abs(fw.i(:))), asc.vdc(end), Isc, max(abs(asc.i(k2, 1))), max(abs(asc.i(:))), mean(asc.Tbrake(k2)));
[f, ax] = newFig(3, [1 1 0.8]);
plot(ax(1), fw.t*1e3, fw.vdc, 'Color', C('red')); plot(ax(1), asc.t*1e3, asc.vdc, 'Color', C('blue'));
yline(ax(1), 1200, '--', 'Color', C('orange'), 'HandleVisibility', 'off'); text(ax(1), 7.9, 1170, '1200 V device rating', 'FontSize', 7.8, 'Color', C('orange'), 'HorizontalAlignment', 'right');
ylim(ax(1), [700 1300]); xlim(ax(1), [0 8]);
legend(ax(1), {sprintf('freewheel: diodes rectify the back-EMF → %.0f V', max(fw.vdc)), 'active short circuit: link stays at 800 V'}, 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
ylabel(ax(1), 'v_{DC} (V)'); xlabel(ax(1), 'time (ms);  800 Hz electrical, back-EMF 650 V peak per phase (1126 V line-to-line), battery contactor open');
cl = {C('red'), C('blue'), C('green')};
for k = 1:3, plot(ax(2), asc.t*1e3, asc.i(:, k), 'Color', cl{k}); end
yline(ax(2), [-Isc Isc], ':', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(2), 7.9, 900, sprintf('I_{sc} = ψ/L = %.0f A (dotted)', Isc), 'FontSize', 7.8, 'Color', C('gray'), 'HorizontalAlignment', 'right');
xlim(ax(2), [0 8]); ylim(ax(2), [-950 1050]);
legend(ax(2), {'i_a', 'i_b', 'i_c'}, 'Location', 'southwest', 'Orientation', 'horizontal', 'Box', 'on', 'Color', 'w');
ylabel(ax(2), 'ASC phase current (A)'); xlabel(ax(2), sprintf('time (ms);  entry transient up to %.0f A, then ±%.0f A around a DC offset that decays with L/R = 30 ms', max(abs(asc.i(:))), Isc));
plot(ax(3), fw.t*1e3, fw.Tbrake, 'Color', C('red')); plot(ax(3), asc.t*1e3, asc.Tbrake, 'Color', C('blue'));
xlim(ax(3), [0 8]);
legend(ax(3), {'freewheel', 'ASC'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
ylabel(ax(3), 'braking torque (N·m)'); xlabel(ax(3), 'time (ms);  torque = −Σ e·i / ω_m  (4 pole pairs, 12 000 rpm)');
ttl(f, 'Q16.51  Safe state at high speed: freewheeling vs active short circuit (ASC)');
footer(f, m); exportFig(f, cfg, 'q16_51');
end

% =========================================================================
%  Q16.52  FTTI: over-voltage at high speed, hardware vs software reaction
% =========================================================================
function q52(cfg)
E = 750; fe = 800; pp = 4; L = 300e-6; R = 0.01; T = 10e-3; vth = 950; vmax = 1200;
m = pmsmInv('q16_52_ftti', E, fe, T, L, R, 500e-6, 800);
none = pmsmRun(m, E, fe, pp, Inf, T);
j = find(none.vdc >= vth, 1); t1 = none.t(j); j2 = find(none.vdc >= vmax, 1); t2 = none.t(j2);
dHW = 5e-6; dSW = 1.5e-3;
hw = pmsmRun(m, E, fe, pp, t1 + dHW, T); sw = pmsmRun(m, E, fe, pp, t1 + dSW, T);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('no reaction: Vdc max %.0f V, crosses %d V at %.3f ms, reaches %d V at %.3f ms -> FTTI %.3f ms;  HW (%.0f us): max %.0f V;  SW (%.1f ms): max %.0f V\n', ...
    max(none.vdc), vth, t1*1e3, vmax, t2*1e3, (t2 - t1)*1e3, dHW*1e6, max(hw.vdc), dSW*1e3, max(sw.vdc));
[f, ax] = newFig(2, [1 0.75]);
plot(ax(1), none.t*1e3, none.vdc, 'Color', C('gray')); plot(ax(1), sw.t*1e3, sw.vdc, 'Color', C('red')); plot(ax(1), hw.t*1e3, hw.vdc, 'Color', C('blue'));
yline(ax(1), vth, ':', 'Color', C('green'), 'HandleVisibility', 'off'); yline(ax(1), vmax, '--', 'Color', C('orange'), 'HandleVisibility', 'off');
text(ax(1), 2.2, vth - 28, sprintf('detection threshold %d V', vth), 'FontSize', 7.8, 'Color', C('green'));
text(ax(1), 2.2, vmax - 28, sprintf('hazard: %d V device rating', vmax), 'FontSize', 7.8, 'Color', C('orange'));
plot(ax(1), [t1 t2]*1e3, [1330 1330], '-', 'Color', C('purple'), 'LineWidth', 1.4, 'HandleVisibility', 'off');
plot(ax(1), [t1 t1]*1e3, [vth 1350], ':', 'Color', C('purple'), 'HandleVisibility', 'off'); plot(ax(1), [t2 t2]*1e3, [vmax 1350], ':', 'Color', C('purple'), 'HandleVisibility', 'off');
text(ax(1), (t1 + t2)/2*1e3, 1365, sprintf('FTTI = %.2f ms', (t2 - t1)*1e3), 'FontSize', 7.8, 'Color', C('purple'), 'HorizontalAlignment', 'center');
xlim(ax(1), [0 10]); ylim(ax(1), [750 1420]);
legend(ax(1), {sprintf('no reaction: %.0f V', max(none.vdc)), sprintf('software path (%.1f ms): %.0f V', dSW*1e3, max(sw.vdc)), sprintf('hardware comparator → ASC (%.0f µs): %.0f V', dHW*1e6, max(hw.vdc))}, ...
    'Location', 'east', 'Box', 'on', 'Color', 'w');
ylabel(ax(1), 'v_{DC} (V)'); xlabel(ax(1), 'time (ms);  contactor opens at 13 000 rpm (1300 V line-to-line back-EMF); freewheel until the mechanism acts');
plot(ax(2), hw.t*1e3, hw.i(:, 1), 'Color', C('blue')); plot(ax(2), sw.t*1e3, sw.i(:, 1), 'Color', C('red'));
xlim(ax(2), [0 10]);
legend(ax(2), {'phase a, hardware path', 'phase a, software path'}, 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
ylabel(ax(2), 'i_a (A)'); xlabel(ax(2), 'time (ms);  charging pulses into the link stop as soon as the low-side switches short the motor');
ttl(f, 'Q16.52  Fault-tolerant time interval: over-voltage after a contactor opening at high speed');
footer(f, m); exportFig(f, cfg, 'q16_52');
end

% =========================================================================
%  Q16.53  Current-sensor plausibility: Kirchhoff sum residual
% =========================================================================
function q53(cfg)
m = newModel('q16_53_isum'); fe = 50; T = 0.08; t = (0:2e-5:T)'; R = 0.1; L = 1e-3; V = 100;
for k = 1:3
    s = num2str(k);
    add(m, ['V' s], lib('CV')); w(m, ['V' s ':R2'], 'GND:L1');
    drive(m, ['v' s], ['V' s ':R1'], [t, V*sin(2*pi*fe*t - 2*pi*(k - 1)/3)], 'V');
    add(m, ['R' s], lib('R'), 'R', num2str(R)); add(m, ['L' s], lib('L'), 'l', num2str(L));
    iMeas(m, ['i' s], ['V' s ':L1'], ['R' s ':L1']); w(m, ['R' s ':R1'], ['L' s ':L1']);
end
w(m, 'L1:R1', 'L2:R1'); w(m, 'L2:R1', 'L3:R1');
setSim(m, T, 'MaxStep', '2e-5');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tt = (0:2e-5:T)'; I = zeros(numel(tt), 3);
for k = 1:3, s = sig(o, sprintf('i%d', k)); I(:, k) = interp1(s.t, s.y, tt); end
rng(53); g = 1 + [0.008 -0.006 0.009]; off = [1.1 -0.7 0.9]; nz = 0.6*randn(numel(tt), 3);
tf = 0.03; thr = 3*(0.01*300 + 1.5)*sqrt(3);   % 3 sensors, each ±1 % of 300 A and ±1.5 A, RSS
res = struct();
for c = 1:2
    gf = [1 0.85 1; 1 0.97 1]; gb = repmat(g, numel(tt), 1); fault = tt >= tf;
    gb(fault, 2) = g(2)*gf(c, 2);
    Mx = I.*gb + off + nz;
    r = sum(Mx, 2);
    a = exp(-2e-5/1e-3); rf = filter(1 - a, [1 -a], abs(r - mean(r(tt < tf)))); % rectified, 1 ms low-pass
    flag = cumsum(rf > thr*0.6366) > 0;      % latched: once set, stays set until a reset
    k0 = find(flag & tt >= tf, 1); if isempty(k0), td = NaN; else, td = tt(k0) - tf; end
    res(c).M = Mx; res(c).r = r; res(c).rf = rf; res(c).flag = flag; res(c).td = td;
end
fprintf('I peak %.0f A, threshold (rectified-mean) %.1f A; 15%% fault detected after %.2f ms; 3%% fault: max rf %.1f A -> detected %d\n', ...
    max(abs(I(:))), thr*0.6366, res(1).td*1e3, max(res(2).rf(tt > tf + 0.01)), ~isnan(res(2).td));
[f, ax] = newFig(3, [0.9 0.8 0.7]);
cl = {C('red'), C('blue'), C('green')};
for k = 1:3, plot(ax(1), tt*1e3, res(1).M(:, k), 'Color', cl{k}); end
xline(ax(1), tf*1e3, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(1), tf*1e3 + 0.5, 430, 'phase-b sensor gain drops to 0.85', 'FontSize', 7.8, 'Color', C('gray'));
xlim(ax(1), [0 80]); ylim(ax(1), [-480 480]);
legend(ax(1), {'i_a measured', 'i_b measured', 'i_c measured'}, 'Location', 'southwest', 'Orientation', 'horizontal', 'Box', 'on', 'Color', 'w');
ylabel(ax(1), 'current (A)'); xlabel(ax(1), 'time (ms);  50 Hz, 300 A peak; each sensor has ±1 % gain, ±1.5 A offset and noise');
plot(ax(2), tt*1e3, res(1).r, 'Color', [C('blue') 0.35]); plot(ax(2), tt*1e3, res(1).rf, 'Color', C('blue'), 'LineWidth', 1.4);
plot(ax(2), tt*1e3, res(2).rf, 'Color', C('orange'), 'LineWidth', 1.4);
yline(ax(2), thr*0.6366, '--', 'Color', C('red'));
xlim(ax(2), [0 80]); ylim(ax(2), [-55 150]);
legend(ax(2), {'residual i_a+i_b+i_c (15 % fault)', 'rectified, 1 ms filter (15 % fault)', 'rectified, 1 ms filter (3 % fault)', sprintf('threshold %.0f A (from the tolerance budget)', thr*0.6366)}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w');
ylabel(ax(2), 'residual (A)'); xlabel(ax(2), 'time (ms);  healthy: the sum is only offsets and noise; a gain fault leaves a sine of 0.15 × 300 A');
stairs(ax(3), tt*1e3, double(res(1).flag) + 0.04, 'Color', C('blue')); stairs(ax(3), tt*1e3, double(res(2).flag) - 0.04, 'Color', C('orange'));
xlim(ax(3), [0 80]); ylim(ax(3), [-0.3 1.4]); set(ax(3), 'YTick', [0 1], 'YTickLabel', {'OK', 'FAULT'});
text(ax(3), tf*1e3 + res(1).td*1e3 + 1, 1.2, sprintf('15 %% fault flagged after %.1f ms', res(1).td*1e3), 'FontSize', 7.8, 'Color', C('blue'));
text(ax(3), 79, 0.3, '3 % fault never flagged (latent)', 'FontSize', 7.8, 'Color', C('orange'), 'HorizontalAlignment', 'right');
ylabel(ax(3), 'diagnostic'); xlabel(ax(3), 'time (ms)');
ttl(f, 'Q16.53  Phase-current plausibility: the Kirchhoff sum detects a sensor gain fault');
footer(f, m); exportFig(f, cfg, 'q16_53');
end

% =========================================================================
%  Q16.54  DC-link discharge: active discharge and the passive bleeder as backup
% =========================================================================
function q54(cfg)
m = newModel('q16_54_discharge'); T = 300; Cv = 500e-6;
add(m, 'Cdc', lib('C'), 'c', num2str(Cv), 'c_unit', 'F', 'vc_specify', 'on', 'vc', '800', 'vc_priority', 'High'); w(m, 'Cdc:R1', 'GND:L1');
add(m, 'Rb', lib('R'), 'R', 'Rbl', 'R_conf', 'runtime'); w(m, 'Cdc:L1', 'Rb:L1'); w(m, 'Rb:R1', 'GND:L1');
add(m, 'Ra', lib('R'), 'R', '47'); add(m, 'Sa', lib('SW'), 'R_closed', '0.01', 'G_open', '1e-12');
w(m, 'Cdc:L1', 'Ra:L1'); w(m, 'Ra:R1', 'Sa:L1'); w(m, 'Sa:R2', 'GND:L1');
drive(m, 'sa', 'Sa:R1', [0 0; 0.1 0; 0.1 + 1e-6 1; T 1], '1');
vMeas(m, 'vdc', 'Cdc:L1', 'GND:L1');
hws = get_param(m, 'ModelWorkspace'); assignin(hws, 'Rbl', 220e3);
setSim(m, T, 'MaxStep', '0.05', 'RelTol', '1e-7');
cases = {220e3, true; 220e3, false; 82e3, false}; r = cell(3, 1);
for c = 1:3
    assignin(hws, 'Rbl', cases{c, 1});
    if cases{c, 2}, assignin(hws, 'u_sa', [0 0; 0.1 0; 0.1 + 1e-6 1; T 1]); set_param(m, 'MaxStep', '1e-3'); set_param(m, 'StopTime', '5');
    else, assignin(hws, 'u_sa', [0 0; T 0]); set_param(m, 'MaxStep', '0.05'); set_param(m, 'StopTime', num2str(T)); end
    r{c} = sig(sim(m), 'vdc');
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t60 = cellfun(@(s) s.t(find(s.y <= 60, 1)), r);
Ea = 0.5*Cv*800^2; Pa = 800^2/47;
fprintf('time to 60 V: active %.3f s (after 0.1 s start), passive 220k %.1f s, passive 82k %.1f s;  bleeder power at 800 V: 220k %.1f W, 82k %.1f W; active R: peak %.1f kW, energy %.0f J\n', ...
    t60(1) - 0.1, t60(2), t60(3), 800^2/220e3, 800^2/82e3, Pa/1e3, Ea);
[f, ax] = newFig(2, [1 0.75]);
semilogx(ax(1), max(r{1}.t, 1e-3), r{1}.y, 'Color', C('blue')); semilogx(ax(1), max(r{2}.t, 1e-3), r{2}.y, 'Color', C('red')); semilogx(ax(1), max(r{3}.t, 1e-3), r{3}.y, 'Color', C('green'));
set(ax(1), 'XScale', 'log'); xlim(ax(1), [1e-2 300]); ylim(ax(1), [0 850]);
yline(ax(1), 60, '--', 'Color', C('orange'), 'HandleVisibility', 'off'); text(ax(1), 6, 95, '60 V touch-safe limit', 'FontSize', 7.8, 'Color', C('orange'));
xline(ax(1), [5 120], ':', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(1), 5.3, 450, 'active target 5 s', 'FontSize', 7.8, 'Color', C('gray')); text(ax(1), 112, 820, 'passive target 120 s', 'FontSize', 7.8, 'Color', C('gray'), 'HorizontalAlignment', 'right');
legend(ax(1), {sprintf('active discharge 47 Ω: 60 V after %.2f s', t60(1) - 0.1), sprintf('active path failed, bleeder 220 kΩ: %.0f s', t60(2)), sprintf('active path failed, bleeder 82 kΩ: %.0f s', t60(3))}, 'Location', 'southwest', 'Box', 'on', 'Color', 'w');
ylabel(ax(1), 'v_{DC} (V)'); xlabel(ax(1), 'time after HV-off (s, log);  500 µF DC link at 800 V (160 J)');
tp = r{1}.t; pr = r{1}.y.^2/47.*(tp >= 0.1);
plot(ax(2), (tp - 0.1)*1e3, pr/1e3, 'Color', C('blue'));
xlim(ax(2), [-5 150]); ylabel(ax(2), 'P in 47 Ω (kW)');
yyaxis(ax(2), 'right'); plot(ax(2), (tp - 0.1)*1e3, cumtrapz(tp, pr), 'Color', C('purple')); ylabel(ax(2), 'energy (J)'); ax(2).YAxis(2).Color = C('purple');
yyaxis(ax(2), 'left');
xlabel(ax(2), sprintf('time after the discharge switch closes (ms);  peak %.1f kW, %.0f J in %.0f ms: a pulse-rated resistor, not a 2 W part', Pa/1e3, Ea, 5*47*Cv*1e3));
ttl(f, 'Q16.54  DC-link discharge: active path, and the passive bleeder that must cover its failure');
footer(f, m); exportFig(f, cfg, 'q16_54');
end

% =========================================================================
%  Q16.55  Analog window watchdog: lockup and runaway detection
% =========================================================================
function q55(cfg)
m = newModel('q16_55_watchdog'); T = 0.09; Ic = 100e-6; Cw = 1e-6; vhi = 2.0; vlo = 0.5;
add(m, 'Cw', lib('C'), 'c', num2str(Cw), 'c_unit', 'F'); w(m, 'Cw:R1', 'GND:L1');
add(m, 'Ich', lib('CI')); w(m, 'Ich:L1', 'Cw:L1'); w(m, 'Ich:R2', 'GND:L1');
drive(m, 'ich', 'Ich:R1', [0 Ic; T Ic], 'A');
add(m, 'Sk', lib('SW'), 'R_closed', '10', 'G_open', '1e-12'); w(m, 'Sk:L1', 'Cw:L1'); w(m, 'Sk:R2', 'GND:L1');
drive(m, 'k', 'Sk:R1', [0 0; T 0], '1');
vMeas(m, 'vw', 'Cw:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
hws = get_param(m, 'ModelWorkspace');
kick = {[10:10:40, 50:10:90]*1e-3, (10:10:40)*1e-3, [10:10:40, 42:2:90]*1e-3};   % normal, lockup at 45 ms, runaway at 42 ms
lab = {'normal', 'lockup', 'runaway'}; r = cell(3, 1);
for c = 1:3
    kt = kick{c}; u = [0 0];
    for x = kt, u = [u; x 0; x + 1e-7 1; x + 50e-6 1; x + 50e-6 + 1e-7 0]; end %#ok<AGROW>
    u = [u; T + 1 0]; assignin(hws, 'u_k', u);
    s = sig(sim(m), 'vw'); r{c} = s;
    % window logic (comparators on vw): too late = vw > vhi; too early = kick while vw < vlo
    late = find(s.y > vhi, 1); tl = Inf; if ~isempty(late), tl = s.t(late); end
    te = Inf;
    for x = kt(2:end), v = interp1(s.t, s.y, x - 1e-6); if v < vlo, te = x; break; end, end
    r{c}.tfault = min(tl, te); r{c}.kt = kt;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('ramp %.1f V/ms; timeout %.0f ms; early window %.0f ms; lockup fault at %.1f ms (last kick 40 ms), runaway fault at %.1f ms, normal fault %g\n', ...
    Ic/Cw*1e-3, vhi/(Ic/Cw)*1e3, vlo/(Ic/Cw)*1e3, r{2}.tfault*1e3, r{3}.tfault*1e3, r{1}.tfault);
[f, ax] = newFig(3, [0.9 0.9 0.6]);
for a = 1:2
    c = a + 1; s = r{c};
    plot(ax(a), r{1}.t*1e3, r{1}.y, ':', 'Color', C('gray')); plot(ax(a), s.t*1e3, s.y, 'Color', C('blue'));
    yline(ax(a), vhi, '--', 'Color', C('red'), 'HandleVisibility', 'off'); yline(ax(a), vlo, '--', 'Color', C('orange'), 'HandleVisibility', 'off');
    text(ax(a), 1, vhi - 0.25, sprintf('too late: %.1f V = %.0f ms timeout', vhi, vhi/(Ic/Cw)*1e3), 'FontSize', 7.8, 'Color', C('red'));
    text(ax(a), 1, vlo + 0.12, sprintf('too early: kick below %.1f V (< %.0f ms)', vlo, vlo/(Ic/Cw)*1e3), 'FontSize', 7.8, 'Color', C('orange'));
    xline(ax(a), s.tfault*1e3, '-', 'Color', C('red'), 'LineWidth', 1.4, 'HandleVisibility', 'off');
    xlim(ax(a), [0 90]); ylim(ax(a), [0 3.1]); ylabel(ax(a), 'v_{C} (V)');
end
legend(ax(1), {'normal: kick every 10 ms', 'lockup: kicks stop after 40 ms'}, 'Location', 'northwest', 'Orientation', 'horizontal', 'Box', 'on', 'Color', 'w');
xlabel(ax(1), sprintf('time (ms);  100 µA into 1 µF = 0.1 V/ms, each kick discharges C;  timeout fault at %.1f ms', r{2}.tfault*1e3));
legend(ax(2), {'normal: kick every 10 ms', 'runaway loop: kicks every 2 ms from 42 ms'}, 'Location', 'northwest', 'Orientation', 'horizontal', 'Box', 'on', 'Color', 'w');
xlabel(ax(2), sprintf('time (ms);  a kick arrives while v_C < 0.5 V: early-kick fault at %.1f ms', r{3}.tfault*1e3));
tt = linspace(0, T, 2000)';
stairs(ax(3), tt*1e3, double(tt < r{2}.tfault) + 0.04, 'Color', C('blue')); stairs(ax(3), tt*1e3, double(tt < r{3}.tfault) - 0.04, 'Color', C('purple'));
xlim(ax(3), [0 90]); ylim(ax(3), [-0.3 1.4]); set(ax(3), 'YTick', [0 1], 'YTickLabel', {'safe state', 'PWM enabled'});
legend(ax(3), {'lockup case', 'runaway case'}, 'Location', 'southwest', 'Box', 'on', 'Color', 'w');
ylabel(ax(3), 'gate-driver enable'); xlabel(ax(3), 'time (ms);  the watchdog output disables the gate drivers in hardware, independent of the MCU');
ttl(f, 'Q16.55  Window watchdog: catching a stopped MCU and a runaway MCU');
footer(f, m); exportFig(f, cfg, 'q16_55');
end

% =========================================================================
%  T16.12 helpers: conducted-emission bench (CISPR 25 style 5 µH / 50 Ω networks)
% =========================================================================
function m = emcNet(name, o)
% 800 V battery -> two artificial networks (5 µH, 0.1 µF + 50 Ω to chassis) -> [CM choke] -> DC link
% -> [Y caps to the housing] -> switch-node source (trapezoid) -> [commutation loop L, C_oss, snubber]
% -> C_par to the housing [or shielded motor cable].  Housing -> 100 nH strap -> chassis (= GND).
d = struct('tr', 16e-9, 'Cpar', 100e-12, 'Cy', 0, 'Lesl', 5e-9, 'Lcm', 0, 'Cpcm', 0, 'Lloop', 0, ...
    'Coss', 400e-12, 'Rloop', 0.5, 'snubR', 0, 'snubC', 0, 'cable', [], 'T', 50e-6);
fn = fieldnames(d); for k = 1:numel(fn), if ~isfield(o, fn{k}), o.(fn{k}) = d.(fn{k}); end, end
m = newModel(name); g = @(x) sprintf('%.12g', x);
add(m, 'Vb', lib('V'), 'v0', '800');
add(m, 'Rf', lib('R'), 'R', '1e6'); w(m, 'Vb:R1', 'Rf:L1'); w(m, 'Rf:R1', 'GND:L1');
sides = {'p', 'Vb:L1'; 'n', 'Vb:R1'}; v0 = {'800', '0'};   % DC equilibrium: HV+ at 800 V, HV- at 0 V vs chassis
for k = 1:2
    s = sides{k, 1}; b = sides{k, 2};
    icv = {'vc_specify', 'on', 'vc', v0{k}, 'vc_priority', 'High'};
    add(m, ['CB' s], lib('C'), 'c', '1e-6', 'c_unit', 'F', icv{:}); w(m, b, ['CB' s ':L1']); w(m, ['CB' s ':R1'], 'GND:L1');
    add(m, ['LN' s], lib('L'), 'l', '5e-6'); w(m, b, ['LN' s ':L1']);
    add(m, ['CN' s], lib('C'), 'c', '0.1e-6', 'c_unit', 'F', icv{:}); add(m, ['RN' s], lib('R'), 'R', '50');
    w(m, ['LN' s ':R1'], ['CN' s ':L1']); w(m, ['CN' s ':R1'], ['RN' s ':L1']); w(m, ['RN' s ':R1'], 'GND:L1');
    vMeas(m, ['l' s], ['RN' s ':L1'], 'GND:L1');
end
P = 'LNp:R1'; N = 'LNn:R1';
if o.Lcm > 0
    for k = 1:2
        s = sides{k, 1}; a = {P, N}; a = a{k};
        add(m, ['K' s], lib('L'), 'l', g(o.Lcm)); add(m, ['KR' s], lib('R'), 'R', '2000');
        w(m, a, ['K' s ':L1']); w(m, a, ['KR' s ':L1']); w(m, ['K' s ':R1'], ['KR' s ':R1']);
        if o.Cpcm > 0
            add(m, ['KC' s], lib('C'), 'c', g(o.Cpcm), 'c_unit', 'F'); w(m, a, ['KC' s ':L1']); w(m, ['KC' s ':R1'], ['K' s ':R1']);
        end
    end
    P = 'Kp:R1'; N = 'Kn:R1';
end
add(m, 'Cdc', lib('C'), 'c', '500e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc', '800', 'vc_priority', 'High');
w(m, P, 'Cdc:L1'); w(m, 'Cdc:R1', N);
add(m, 'Lhs', lib('L'), 'l', '100e-9'); add(m, 'Rhs', lib('R'), 'R', '0.005');
w(m, 'Lhs:R1', 'Rhs:L1'); w(m, 'Rhs:R1', 'GND:L1'); HS = 'Lhs:L1';
if o.Cy > 0
    for k = 1:2
        s = sides{k, 1}; a = {P, N}; a = a{k}; icv = {'vc_specify', 'on', 'vc', v0{k}, 'vc_priority', 'High'};
        add(m, ['Y' s], lib('C'), 'c', g(o.Cy), 'c_unit', 'F', icv{:}); add(m, ['YL' s], lib('L'), 'l', g(o.Lesl));
        w(m, a, ['YL' s ':L1']); w(m, ['YL' s ':R1'], ['Y' s ':L1']); w(m, ['Y' s ':R1'], HS);
    end
end
add(m, 'Vsw', lib('CV')); w(m, 'Vsw:R2', N);
t1 = 1e-6; T = o.T; u = [0 0];
for k = 0:2
    b = k*T; u = [u; b + t1 0; b + t1 + o.tr 800; b + t1 + T/2 800; b + t1 + T/2 + o.tr 0]; %#ok<AGROW>
end
u = [u; 3*T + 1 0];
drive(m, 'sw', 'Vsw:R1', u, 'V');
set_param([m '/S2PS_sw'], 'FilteringAndDerivatives', 'filter', 'InputFilterTimeConstant', '1e-10');
SW = 'Vsw:L1';
if o.Lloop > 0
    add(m, 'Rlo', lib('R'), 'R', g(o.Rloop)); add(m, 'Llo', lib('L'), 'l', g(o.Lloop));
    add(m, 'Coss', lib('C'), 'c', g(o.Coss), 'c_unit', 'F');
    w(m, SW, 'Rlo:L1'); w(m, 'Rlo:R1', 'Llo:L1'); w(m, 'Llo:R1', 'Coss:L1'); w(m, 'Coss:R1', N);
    SW = 'Llo:R1';
    if o.snubR > 0
        add(m, 'Rsn', lib('R'), 'R', g(o.snubR)); add(m, 'Csn', lib('C'), 'c', g(o.snubC), 'c_unit', 'F');
        w(m, SW, 'Rsn:L1'); w(m, 'Rsn:R1', 'Csn:L1'); w(m, 'Csn:R1', N);
    end
end
vMeas(m, 'vsw', SW, N);
add(m, 'Cpar', lib('C'), 'c', g(o.Cpar), 'c_unit', 'F'); iMeas(m, 'icm', SW, 'Cpar:L1'); w(m, 'Cpar:R1', HS);
if ~isempty(o.cable)
    c = o.cable;    % phase-to-shield capacitance, shield bond at the inverter, motor-frame strap to chassis
    add(m, 'Rcab', lib('R'), 'R', '2'); add(m, 'Ccab', lib('C'), 'c', g(c.Cc), 'c_unit', 'F');   % 2 Ω: HF loss of conductor and shield
    w(m, SW, 'Rcab:L1'); w(m, 'Rcab:R1', 'Ccab:L1');
    add(m, 'Lb', lib('L'), 'l', g(c.Lb)); add(m, 'Rb', lib('R'), 'R', '0.002');
    iMeas(m, 'ib', 'Ccab:R1', 'Lb:L1'); w(m, 'Lb:R1', 'Rb:L1'); w(m, 'Rb:R1', HS);
    vMeas(m, 'vb', 'Ccab:R1', HS);
    add(m, 'Lm', lib('L'), 'l', g(c.Lm)); add(m, 'Rm', lib('R'), 'R', '0.01');
    iMeas(m, 'im', 'Ccab:R1', 'Lm:L1'); w(m, 'Lm:R1', 'Rm:L1'); w(m, 'Rm:R1', 'GND:L1');
end
setSim(m, 3*T, 'MaxStep', '1e-9');
end

function r = emcRun(m, cfg, saveit, tags)
o = sim(m);
if saveit, save_system(m, fullfile(cfg.models, [m '.slx'])); end
close_system(m, 0);
T = 50e-6; dt = 0.25e-9; tt = (2*T:dt:3*T - dt)'; r.T = T;   % third period: steady state
for k = 1:numel(tags)
    s = sig(o, tags{k}); r.(tags{k}) = struct('t', s.t, 'y', s.y, 'g', interp1(s.t, s.y, tt));
end
r.tt = tt - T;   % shifted so that plots use the same edge times as period 2
[r.f, r.dB] = emcSpec(r.lp.g, dt);
[r.fe, r.de] = emcEnv(r.f, r.dB);
end

function [f, dB] = emcSpec(v, dt)
% harmonic amplitudes of one period, as rms in dBµV (peak detector, RBW < harmonic spacing)
N = numel(v); X = fft(v)/N; n = (1:floor(N/2) - 1)';
f = n/(N*dt); dB = 20*log10(2*abs(X(n + 1))/sqrt(2)/1e-6 + 1e-3);
end

function [fe, de] = emcEnv(f, dB)
% receiver-like envelope: highest harmonic in each logarithmic frequency bin, 150 kHz – 108 MHz
ed = logspace(log10(150e3), log10(108e6), 241); fe = sqrt(ed(1:end - 1).*ed(2:end))'; de = nan(size(fe));
for k = 1:numel(fe)
    hw = max(30e3, 0.6*(ed(k + 1) - ed(k))); j = f >= fe(k) - hw & f <= fe(k) + hw; if any(j), de(k) = max(dB(j)); end   % >= 3 harmonics per bin
end
keep = ~isnan(de); fe = fe(keep); de = de(keep);
end

function y = emcAt(r, fq)
y = interp1(log10(r.fe), r.de, log10(fq));
end

function emcAxes(ax)
set(ax, 'XScale', 'log'); xlim(ax, [150e3 108e6]);
set(ax, 'XTick', [0.15 0.3 1 3 10 30 100]*1e6, 'XTickLabel', {'0.15', '0.3', '1', '3', '10', '30', '100'});
ylabel(ax, 'LISN+ voltage (dBµV)');
end

% =========================================================================
%  Q16.56  dv/dt -> common-mode current -> conducted spectrum
% =========================================================================
function q56(cfg)
trs = [160e-9 16e-9]; r = cell(2, 1);
for k = 1:2
    m = emcNet('q16_56_dvdt_cm', struct('tr', trs(k)));
    r{k} = emcRun(m, cfg, k == 2, {'lp', 'icm', 'vsw'});
end
fq = [0.3 1 3 10 30 100]*1e6;
for k = 1:2
    fprintf('tr %.0f ns (%.0f V/ns): icm peak %.2f A; LISN dBuV at 0.3/1/3/10/30/100 MHz: %s\n', trs(k)*1e9, 800/trs(k)*1e-9, ...
        max(abs(r{k}.icm.g)), sprintf('%.1f ', arrayfun(@(x) emcAt(r{k}, x), fq)));
end
[f, ax] = newFig(2, [0.8 1]);
cl = {C('blue'), C('red')}; T = 50e-6; z = r{1}.tt >= T + 0.9e-6 & r{1}.tt <= T + 1.4e-6;
for k = 1:2, plot(ax(1), (r{k}.tt(z) - T - 1e-6)*1e9, r{k}.icm.g(z), 'Color', cl{k}); end
xlim(ax(1), [-100 400]);
legend(ax(1), {sprintf('5 V/ns (160 ns edge): %.2f A', max(abs(r{1}.icm.g))), sprintf('50 V/ns (16 ns edge): %.1f A', max(abs(r{2}.icm.g)))}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
ylabel(ax(1), 'i_{CM} into heatsink (A)'); xlabel(ax(1), 'time from the start of the rising edge (ns);  i = C_{par}·dv/dt with C_{par} = 100 pF');
for k = 1:2, plot(ax(2), r{k}.fe, r{k}.de, 'Color', cl{k}); end
emcAxes(ax(2)); ylim(ax(2), [20 120]);
for k = 1:2
    fc = 1/(pi*trs(k)); xline(ax(2), fc, ':', 'Color', cl{k}, 'HandleVisibility', 'off');
    text(ax(2), fc*1.08, 112, sprintf('1/(π t_r) = %.0f MHz', fc/1e6), 'FontSize', 7.8, 'Color', cl{k});
end
legend(ax(2), {'5 V/ns', '50 V/ns'}, 'Location', 'southwest', 'Box', 'on', 'Color', 'w');
xlabel(ax(2), 'frequency (MHz);  800 V, 20 kHz, 50 % duty; CM current returns through the two 50 Ω networks (no Y-capacitors)');
ttl(f, 'Q16.56  Switching dv/dt drives common-mode current into the heatsink and the CISPR 25 network');
footer(f, m); exportFig(f, cfg, 'q16_56');
end

% =========================================================================
%  Q16.57  Y-capacitors: a local return path for the CM current
% =========================================================================
function q57(cfg)
cy = [0 4.7e-9 47e-9]; r = cell(3, 1);
for k = 1:3
    m = emcNet('q16_57_ycap', struct('Cy', cy(k)));
    r{k} = emcRun(m, cfg, k == 3, {'lp', 'icm'});
end
fq = [0.3 1 3 10 30 100]*1e6;
for k = 1:3
    fprintf('Cy %.1f nF: LISN dBuV at 0.3/1/3/10/30/100 MHz: %s; Y energy at 800 V (both) %.2f mJ\n', cy(k)*1e9, ...
        sprintf('%.1f ', arrayfun(@(x) emcAt(r{k}, x), fq)), 0.5*2*cy(k)*800^2*1e3);
end
[f, ax] = newFig(2, [1 0.75]);
cl = {C('red'), C('orange'), C('blue')};
for k = 1:3, plot(ax(1), r{k}.fe, r{k}.de, 'Color', cl{k}); end
emcAxes(ax(1)); ylim(ax(1), [20 120]);
legend(ax(1), {'no Y-capacitors', '2 × 4.7 nF Y-capacitors', '2 × 47 nF Y-capacitors'}, 'Location', 'southwest', 'Box', 'on', 'Color', 'w');
xlabel(ax(1), 'frequency (MHz);  Y-caps from HV+ and HV− to the inverter housing, 5 nH ESL each; housing strap 100 nH');
d1 = r{1}.de - r{2}.de; d2 = r{1}.de - r{3}.de;
plot(ax(2), r{1}.fe, d1, 'Color', cl{2}); plot(ax(2), r{1}.fe, d2, 'Color', cl{3});
fr = 1/(2*pi*sqrt(5e-9*47e-9)); xline(ax(2), fr, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(2), fr*1.08, 62, sprintf('47 nF + 5 nH ESL\nresonance %.1f MHz', fr/1e6), 'FontSize', 7.8, 'Color', C('gray'));
emcAxes(ax(2)); ylabel(ax(2), 'improvement (dB)'); ylim(ax(2), [-30 80]); yline(ax(2), 0, '-', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(2), 0.2e6, -22, 'below 0 dB: the Y-caps resonate with the 2 × 5 µH of the networks (47 nF → 0.33 MHz, 4.7 nF → 1 MHz)', 'FontSize', 7.8, 'Color', C('gray'));
legend(ax(2), {'4.7 nF', '47 nF'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w');
xlabel(ax(2), 'frequency (MHz);  the Y-cap must have a lower impedance than the housing strap + 25 Ω of the two networks');
ttl(f, 'Q16.57  Y-capacitors keep the common-mode current inside the inverter');
footer(f, m); exportFig(f, cfg, 'q16_57');
end

% =========================================================================
%  Q16.58  Common-mode choke: inductance, core loss and winding capacitance
% =========================================================================
function q58(cfg)
cases = {struct('Cy', 47e-9), struct('Cy', 47e-9, 'Lcm', 100e-6), struct('Cy', 47e-9, 'Lcm', 100e-6, 'Cpcm', 20e-12)};
r = cell(3, 1);
for k = 1:3
    m = emcNet('q16_58_cm_choke', cases{k});
    r{k} = emcRun(m, cfg, k == 3, {'lp'});
end
fq = [0.3 1 3 10 30 100]*1e6;
for k = 1:3, fprintf('case %d: LISN dBuV at 0.3/1/3/10/30/100 MHz: %s\n', k, sprintf('%.1f ', arrayfun(@(x) emcAt(r{k}, x), fq))); end
fsr = 1/(2*pi*sqrt(100e-6*20e-12)); fprintf('choke self-resonance %.2f MHz\n', fsr/1e6);
[f, ax] = newFig(2, [1 0.75]);
cl = {C('red'), C('green'), C('blue')};
for k = 1:3, plot(ax(1), r{k}.fe, r{k}.de, 'Color', cl{k}); end
xline(ax(1), fsr, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(1), fsr*1.08, 112, sprintf('choke self-resonance %.1f MHz', fsr/1e6), 'FontSize', 7.8, 'Color', C('gray'));
emcAxes(ax(1)); ylim(ax(1), [0 120]);
legend(ax(1), {'Y-caps 2 × 47 nF only', '+ 100 µH CM choke (ideal windings)', '+ 100 µH CM choke with 20 pF winding capacitance'}, 'Location', 'southwest', 'Box', 'on', 'Color', 'w');
xlabel(ax(1), 'frequency (MHz);  choke between the networks and the Y-capacitors; core loss modelled as 2 kΩ across each winding');
plot(ax(2), r{1}.fe, r{1}.de - r{2}.de, 'Color', cl{2}); plot(ax(2), r{1}.fe, r{1}.de - r{3}.de, 'Color', cl{3});
emcAxes(ax(2)); ylabel(ax(2), 'choke attenuation (dB)'); ylim(ax(2), [-5 70]);
xline(ax(2), fsr, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
legend(ax(2), {'ideal windings', '20 pF winding capacitance'}, 'Location', 'southwest', 'Box', 'on', 'Color', 'w');
xlabel(ax(2), 'frequency (MHz);  above self-resonance the winding capacitance bypasses the choke: attenuation falls at 20 dB/decade');
ttl(f, 'Q16.58  Common-mode choke: why the datasheet inductance is not the whole story');
footer(f, m); exportFig(f, cfg, 'q16_58');
end

% =========================================================================
%  Q16.59  Commutation-loop ringing appears as a spectral peak
% =========================================================================
function q59(cfg)
cases = {struct('Cy', 47e-9, 'Lloop', 5e-9), struct('Cy', 47e-9, 'Lloop', 20e-9), ...
    struct('Cy', 47e-9, 'Lloop', 20e-9, 'snubR', 7, 'snubC', 1.2e-9)};
r = cell(3, 1);
for k = 1:3
    m = emcNet('q16_59_ringing', cases{k});
    r{k} = emcRun(m, cfg, k == 3, {'lp', 'vsw'});
end
fr = 1./(2*pi*sqrt([5e-9 20e-9]*400e-12));
T = 50e-6; z = r{1}.tt >= T + 0.95e-6 & r{1}.tt <= T + 1.25e-6;
for k = 1:3
    v = r{k}.vsw.g(z); fprintf('case %d: vsw peak %.0f V (overshoot %.0f V); LISN dBuV at 30/56/100 MHz: %.1f %.1f %.1f\n', k, max(v), max(v) - 800, ...
        emcAt(r{k}, 30e6), emcAt(r{k}, 56e6), emcAt(r{k}, 100e6));
end
fprintf('ring f: 5 nH %.0f MHz, 20 nH %.0f MHz\n', fr/1e6);
[f, ax] = newFig(2, [0.85 1]);
cl = {C('blue'), C('red'), C('green')};
for k = 1:3, plot(ax(1), (r{k}.tt(z) - T - 1e-6)*1e9, r{k}.vsw.g(z), 'Color', cl{k}); end
xlim(ax(1), [-50 250]); ylim(ax(1), [-50 1200]);
legend(ax(1), {sprintf('5 nH loop: rings at %.0f MHz', fr(1)/1e6), sprintf('20 nH loop: rings at %.0f MHz', fr(2)/1e6), '20 nH + RC snubber 7 Ω / 1.2 nF'}, 'Location', 'southeast', 'Box', 'on', 'Color', 'w');
ylabel(ax(1), 'v_{SW} (V)'); xlabel(ax(1), 'time from the start of the rising edge (ns);  C_{oss} = 400 pF, loop resistance 0.5 Ω');
for k = 1:3, plot(ax(2), r{k}.fe, r{k}.de, 'Color', cl{k}); end
emcAxes(ax(2)); ylim(ax(2), [20 120]);
for k = 1:2
    xline(ax(2), fr(k), ':', 'Color', cl{k}, 'HandleVisibility', 'off');
end
text(ax(2), fr(2)*0.93, 112, sprintf('%.0f MHz', fr(2)/1e6), 'FontSize', 7.8, 'Color', cl{2}, 'HorizontalAlignment', 'right');
text(ax(2), 105e6, 112, sprintf('%.0f MHz →', fr(1)/1e6), 'FontSize', 7.8, 'Color', cl{1}, 'HorizontalAlignment', 'right');
legend(ax(2), {'5 nH', '20 nH', '20 nH + snubber'}, 'Location', 'southwest', 'Box', 'on', 'Color', 'w');
xlabel(ax(2), 'frequency (MHz);  Y-caps 2 × 47 nF; the ringing adds a resonant bump on top of the 16 ns trapezoid spectrum');
ttl(f, 'Q16.59  Commutation-loop inductance: overshoot in time, a resonance peak in the spectrum');
footer(f, m); exportFig(f, cfg, 'q16_59');
end

% =========================================================================
%  Q16.60  Shielded motor cable: 360° shield bond vs pigtail
% =========================================================================
function q60(cfg)
Lb = [1e-9 60e-9]; r = cell(2, 1);
for k = 1:2
    cab = struct('Cc', 1e-9, 'Lb', Lb(k), 'Lm', 150e-9);
    m = emcNet('q16_60_shield_bond', struct('Cy', 47e-9, 'cable', cab));
    r{k} = emcRun(m, cfg, k == 2, {'lp', 'ib', 'im', 'vb'});
end
T = 50e-6; z = r{1}.tt >= T + 0.9e-6 & r{1}.tt <= T + 1.4e-6;
for k = 1:2
    fprintf('Lb %.0f nH: ib peak %.1f A, im peak %.1f A, share via motor frame %.0f %%, vb peak %.0f V; LISN dBuV at 1/3/10/30/100 MHz: %s\n', Lb(k)*1e9, ...
        max(abs(r{k}.ib.g)), max(abs(r{k}.im.g)), 100*max(abs(r{k}.im.g))/(max(abs(r{k}.im.g)) + max(abs(r{k}.ib.g))), max(abs(r{k}.vb.g)), ...
        sprintf('%.1f ', arrayfun(@(x) emcAt(r{k}, x), [1 3 10 30 100]*1e6)));
end
[f, ax] = newFig(3, [0.8 0.8 1]);
tz = (r{1}.tt(z) - T - 1e-6)*1e9;
plot(ax(1), tz, r{1}.ib.g(z), 'Color', C('blue')); plot(ax(1), tz, r{1}.im.g(z), 'Color', C('red'));
xlim(ax(1), [-100 400]); ylabel(ax(1), 'shield current (A)');
legend(ax(1), {'back to the inverter housing (360° bond, 1 nH)', 'through the motor frame and vehicle chassis'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
xlabel(ax(1), 'time (ns);  5 m shielded phase cable, 1 nF phase-to-shield, 50 V/ns edge');
plot(ax(2), tz, r{2}.ib.g(z), 'Color', C('blue')); plot(ax(2), tz, r{2}.im.g(z), 'Color', C('red'));
xlim(ax(2), [-100 400]); ylabel(ax(2), 'shield current (A)');
legend(ax(2), {'back to the housing through a 6 cm pigtail (60 nH)', 'through the motor frame and vehicle chassis'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
xlabel(ax(2), sprintf('time (ns);  the pigtail drops up to %.0f V and pushes current into the chassis path', max(abs(r{2}.vb.g))));
plot(ax(3), r{1}.fe, r{1}.de, 'Color', C('blue')); plot(ax(3), r{2}.fe, r{2}.de, 'Color', C('red'));
emcAxes(ax(3)); ylim(ax(3), [20 135]);
legend(ax(3), {'360° shield bond', 'pigtail bond'}, 'Location', 'southwest', 'Box', 'on', 'Color', 'w');
xlabel(ax(3), 'frequency (MHz);  Y-caps 2 × 47 nF; motor frame strap 150 nH to chassis');
ttl(f, 'Q16.60  Motor-cable shield: a 360° bond keeps the CM current off the vehicle chassis');
footer(f, m); exportFig(f, cfg, 'q16_60');
end

% =========================================================================
%  T16.13 helpers: double-pulse test bench and probe models
% =========================================================================
function [m, tm] = dptNet(name, o)
% Double-pulse test: pre-charged capacitor bank -> loop R + L -> high-side diode (switch held off,
% C_oss) with the load inductor across it -> low-side switch (variable resistor, log ramp over tf, C_oss).
d = struct('Vdc', 800, 'Cdc', 500e-6, 'Lloop', 20e-9, 'Lload', 50e-6, 'I', 400, 'toff', 5e-6, 't2', 3e-6, 'tf', 300e-9);
fn = fieldnames(d); for k = 1:numel(fn), if ~isfield(o, fn{k}), o.(fn{k}) = d.(fn{k}); end, end
g = @(x) sprintf('%.12g', x);
t1 = o.Lload*o.I/o.Vdc;
tm.on1 = 2e-6; tm.off1 = tm.on1 + t1; tm.on2 = tm.off1 + o.toff; tm.off2 = tm.on2 + o.t2; tm.stop = tm.off2 + 3e-6; tm.t1 = t1; tm.o = o;
m = newModel(name);
add(m, 'Cdc', lib('C'), 'c', g(o.Cdc), 'c_unit', 'F', 'vc_specify', 'on', 'vc', g(o.Vdc), 'vc_priority', 'High');
w(m, 'Cdc:R1', 'GND:L1');
add(m, 'Rlo', lib('R'), 'R', '0.002'); add(m, 'Llo', lib('L'), 'l', g(o.Lloop));
w(m, 'Cdc:L1', 'Rlo:L1'); w(m, 'Rlo:R1', 'Llo:L1');
add(m, 'DH', lib('D'), 'Vf', '3', 'Ron', '0.004', 'Goff', '1e-9');       % body diode of the OFF high-side switch
add(m, 'CH', lib('C'), 'c', '400e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc', '0', 'vc_priority', 'High'); add(m, 'RCH', lib('R'), 'R', '2');
w(m, 'DH:R1', 'Llo:R1'); w(m, 'CH:L1', 'DH:L1'); w(m, 'CH:R1', 'RCH:L1'); w(m, 'RCH:R1', 'DH:R1');
add(m, 'LL', lib('L'), 'l', g(o.Lload));
iMeas(m, 'il', 'Llo:R1', 'LL:L1'); w(m, 'LL:R1', 'DH:L1');
add(m, 'Coss', lib('C'), 'c', '400e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc', g(o.Vdc), 'vc_priority', 'High'); add(m, 'RCo', lib('R'), 'R', '2');
w(m, 'DH:L1', 'Coss:L1'); w(m, 'Coss:R1', 'RCo:L1'); w(m, 'RCo:R1', 'GND:L1');
add(m, 'Q', lib('VR'), 'Rmin', '1e-3');
iMeas(m, 'isw', 'DH:L1', 'Q:L2'); w(m, 'Q:R1', 'GND:L1');
r = logspace(log10(0.005), 5, 60); s = linspace(0, o.tf, 60)';
u = [0 1e5; tm.on1 + s fliplr(r)'; tm.off1 + s r'; tm.on2 + s fliplr(r)'; tm.off2 + s r'; 1 1e5];
drive(m, 'rq', 'Q:L1', u, 'Ohm');
vMeas(m, 'vds', 'DH:L1', 'GND:L1'); vMeas(m, 'vdc', 'Cdc:L1', 'GND:L1');
setSim(m, tm.stop, 'MaxStep', '2e-10');
end

function r = dptRun(m, cfg, saveit)
o = sim(m);
if saveit, save_system(m, fullfile(cfg.models, [m '.slx'])); end
close_system(m, 0);
for t = {'vds', 'isw', 'il', 'vdc'}, r.(t{1}) = sig(o, t{1}); end
end

function y = at(s, t)
y = interp1(s.t, s.y, t);
end

% =========================================================================
%  Q16.61  Double-pulse test: sequence, inductor and first-pulse length
% =========================================================================
function q61(cfg)
[m, tm] = dptNet('q16_61_double_pulse', struct());
r = dptRun(m, cfg, true);
I1 = at(r.il, tm.off1); I2 = at(r.il, tm.on2); Vend = at(r.vdc, tm.off2 + 1e-6);
fprintf('t1 = %.2f us; I at 1st turn-off %.1f A, at 2nd turn-on %.1f A, at 2nd turn-off %.1f A\n', tm.t1*1e6, I1, I2, at(r.il, tm.off2));
fprintf('Vdc before %.1f V, after %.1f V (droop %.1f V); theory pulse 1 only: 0.5 L I^2/(C V) = %.1f V\n', at(r.vdc, 1e-6), Vend, 800 - Vend, ...
    0.5*50e-6*400^2/(500e-6*800));
[f, ax] = newFig(3, [0.45 1 0.9]); us = 1e6;
tg = [0 tm.on1 tm.on1 tm.off1 tm.off1 tm.on2 tm.on2 tm.off2 tm.off2 tm.stop];
vg = [-4 -4 18 18 -4 -4 18 18 -4 -4];
plot(ax(1), tg*us, vg, 'Color', C('dark'));
ylim(ax(1), [-8 24]); ylabel(ax(1), 'v_{GS} (V)'); yticks(ax(1), [-4 0 18]);
text(ax(1), (tm.on1 + tm.off1)/2*us, 10, sprintf('pulse 1: t_1 = L·I/V = %.0f µs', tm.t1*us), 'HorizontalAlignment', 'center', 'FontSize', 8);
text(ax(1), (tm.off1 + tm.on2)/2*us, 10, '5 µs off', 'HorizontalAlignment', 'center', 'FontSize', 8);
text(ax(1), (tm.on2 + tm.off2)/2*us, 10, 'pulse 2', 'HorizontalAlignment', 'center', 'FontSize', 8);
plot(ax(2), r.il.t*us, r.il.y, 'Color', C('blue'));
plot(ax(2), r.isw.t*us, r.isw.y, 'Color', C('red'), 'LineWidth', 1.1);
ylim(ax(2), [-40 520]); ylabel(ax(2), 'current (A)');
legend(ax(2), {'load inductor i_L', 'switch current i_D'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w');
plot(ax(2), tm.off1*us, I1, 'o', 'Color', C('dark'), 'MarkerSize', 5, 'HandleVisibility', 'off');
text(ax(2), tm.off1*us - 0.5, I1 + 35, sprintf('turn-off at %.0f A', I1), 'HorizontalAlignment', 'right', 'FontSize', 8);
plot(ax(2), tm.on2*us, I2, 'o', 'Color', C('dark'), 'MarkerSize', 5, 'HandleVisibility', 'off');
text(ax(2), tm.on2*us - 0.3, 230, sprintf('turn-on at %.0f A\n(was freewheeling\nin the diode)', I2), 'FontSize', 8, 'HorizontalAlignment', 'right');
plot(ax(3), r.vds.t*us, r.vds.y, 'Color', C('orange'));
plot(ax(3), r.vdc.t*us, r.vdc.y, '--', 'Color', C('gray'), 'LineWidth', 1);
ylim(ax(3), [-50 1100]); ylabel(ax(3), 'voltage (V)');
legend(ax(3), {'v_{DS} of the low-side switch (DUT)', 'capacitor-bank voltage'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w');
text(ax(3), 14.5, 300, sprintf('bank %.0f V → %.1f V after both pulses (½·L·I² taken from 500 µF)', at(r.vdc, 1e-6), Vend), 'FontSize', 8, 'Color', C('gray'), 'HorizontalAlignment', 'center');
for a = ax, xlim(a, [0 tm.stop*us]); end
xlabel(ax(3), 'time (µs);  800 V bank 500 µF, load inductor 50 µH, loop 20 nH; the DUT is measured at the 1st turn-off and the 2nd turn-on');
ttl(f, 'Q16.61  Double-pulse test: set the current with pulse 1, measure the edges at that current');
footer(f, m); exportFig(f, cfg, 'q16_61');
end

% =========================================================================
%  Q16.62  Reading loop inductance, overshoot and E_on / E_off from the DPT edges
% =========================================================================
function q62(cfg)
Ls = [10e-9 30e-9]; r = cell(2, 1);
for k = 1:2
    [m, tm] = dptNet('q16_62_dpt_edges', struct('Lloop', Ls(k)));
    r{k} = dptRun(m, cfg, k == 2);
end
for k = 1:2
    a = r{k}; tt = linspace(tm.on2 - 20e-9, tm.on2 + 250e-9, 27001)';
    i = interp1(a.isw.t, a.isw.y, tt); v = interp1(a.vds.t, a.vds.y, tt);
    v0 = interp1(a.vds.t, a.vds.y, tm.on2 - 10e-9);
    di = gradient(i, tt(2) - tt(1)); jj = tt < tm.on2 + 200e-9 & i < 0.95*400; di(~jj) = 0; [didt, jm] = max(di);
    dV = v0 - v(jm); Lest = dV/didt;
    tz = linspace(tm.off1 - 20e-9, tm.off1 + 400e-9, 40001)'; vo = interp1(a.vds.t, a.vds.y, tz);
    io = interp1(a.isw.t, a.isw.y, tz); didt_off = max(-gradient(io, tz(2) - tz(1)));
    Eoff = sw_energy(a.vds, a.isw, tm.off1 - 20e-9, tm.off1 + 400e-9);
    Eon = sw_energy(a.vds, a.isw, tm.on2 - 20e-9, tm.on2 + 400e-9);
    fprintf('L = %.0f nH: turn-on di/dt %.1f A/ns, dip %.0f V -> L_est %.1f nH; turn-off peak %.0f V (over %.0f V), di/dt %.1f A/ns -> L*di/dt %.0f V; Eon %.2f mJ, Eoff %.2f mJ\n', ...
        Ls(k)*1e9, didt*1e-9, dV, Lest*1e9, max(vo), max(vo) - 800, didt_off*1e-9, Ls(k)*didt_off, Eon*1e3, Eoff*1e3);
    r{k}.didt = didt; r{k}.dV = dV; r{k}.Lest = Lest; r{k}.tm = tm; r{k}.vpk = max(vo); r{k}.Eon = Eon; r{k}.Eoff = Eoff;
end
[f, ax] = newFig(3, [1 0.8 0.9]); cl = {C('blue'), C('red')}; ns = 1e9;
for k = 1:2
    a = r{k}; tm = a.tm;
    plot(ax(1), (a.vds.t - tm.off1)*ns, a.vds.y, 'Color', cl{k});
    plot(ax(2), (a.isw.t - tm.on2)*ns, a.isw.y, 'Color', cl{k});
    plot(ax(3), (a.vds.t - tm.on2)*ns, a.vds.y, 'Color', cl{k});
end
xlim(ax(1), [40 260]); ylim(ax(1), [-50 1350]); ylabel(ax(1), 'v_{DS} (V)');
yline(ax(1), 800, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
legend(ax(1), {sprintf('10 nH loop: peak %.0f V,  E_{off} = %.1f mJ', r{1}.vpk, r{1}.Eoff*1e3), sprintf('30 nH loop: peak %.0f V,  E_{off} = %.1f mJ', r{2}.vpk, r{2}.Eoff*1e3)}, ...
    'Location', 'southeast', 'Box', 'on', 'Color', 'w');
xlabel(ax(1), 'time from the 1st turn-off command (ns):  overshoot = L_{loop}·di/dt on top of 800 V');
xlim(ax(2), [100 280]); ylim(ax(2), [-30 560]); ylabel(ax(2), 'i_D (A)');
legend(ax(2), {sprintf('10 nH: di/dt = %.1f A/ns,  E_{on} = %.1f mJ', r{1}.didt*1e-9, r{1}.Eon*1e3), sprintf('30 nH: di/dt = %.1f A/ns,  E_{on} = %.1f mJ', r{2}.didt*1e-9, r{2}.Eon*1e3)}, ...
    'Location', 'northwest', 'Box', 'on', 'Color', 'w');
xlabel(ax(2), 'time from the 2nd turn-on command (ns)');
xlim(ax(3), [100 280]); ylim(ax(3), [-50 1000]); ylabel(ax(3), 'v_{DS} (V)');
for k = 1:2
    text(ax(3), 145, 520 - 140*k, sprintf('%s: dip %.0f V ÷ peak %.1f A/ns → L = %.1f nH', ...
        sprintf('%.0f nH', Ls(k)*1e9), r{k}.dV, r{k}.didt*1e-9, r{k}.Lest*1e9), 'Color', cl{k}, 'FontSize', 8, 'HorizontalAlignment', 'center');
end
xlabel(ax(3), 'time from the 2nd turn-on command (ns):  while the current rises, v_{DS} sags by L_{loop}·di/dt');
ttl(f, 'Q16.62  Reading the commutation-loop inductance and E_{on}/E_{off} from the double-pulse edges');
footer(f, m); exportFig(f, cfg, 'q16_62');
end

% =========================================================================
%  Q16.63  Probing the switch node: ground-lead inductance rings with the probe capacitance
% =========================================================================
function q63(cfg)
Lg = [150e-9 30e-9 3e-9]; tr = 5e-9; r = cell(3, 1);
for k = 1:3
    m = newModel('q16_63_probe_ground'); g = @(x) sprintf('%.12g', x);
    add(m, 'Vt', lib('CV')); w(m, 'Vt:R2', 'GND:L1');
    drive(m, 'vt', 'Vt:R1', [0 0; 20e-9 0; 20e-9 + tr 800; 1 800], 'V');
    set_param([m '/S2PS_vt'], 'FilteringAndDerivatives', 'filter', 'InputFilterTimeConstant', '3e-10');
    add(m, 'Rt', lib('R'), 'R', '15'); add(m, 'Cin', lib('C'), 'c', '8e-12', 'c_unit', 'F'); add(m, 'Rin', lib('R'), 'R', '50e6');
    add(m, 'Lg', lib('L'), 'l', g(Lg(k))); add(m, 'Rg', lib('R'), 'R', '0.3');
    w(m, 'Vt:L1', 'Rt:L1'); w(m, 'Rt:R1', 'Cin:L1'); w(m, 'Cin:L1', 'Rin:L1'); w(m, 'Cin:R1', 'Rin:R1');
    w(m, 'Cin:R1', 'Lg:L1'); w(m, 'Lg:R1', 'Rg:L1'); w(m, 'Rg:R1', 'GND:L1');
    vMeas(m, 'vp', 'Cin:L1', 'Cin:R1'); vMeas(m, 'vt', 'Vt:L1', 'GND:L1');
    setSim(m, 200e-9, 'MaxStep', '2e-11');
    o = sim(m); r{k}.vp = sig(o, 'vp'); r{k}.vt = sig(o, 'vt');
    if k == 1, save_system(m, fullfile(cfg.models, [m '.slx'])); end
    close_system(m, 0);
    fr = 1/(2*pi*sqrt(Lg(k)*8e-12));
    fprintf('Lg %.0f nH: ring %.0f MHz, measured peak %.0f V (+%.0f V), min after %.0f V\n', Lg(k)*1e9, fr/1e6, max(r{k}.vp.y), max(r{k}.vp.y) - 800, ...
        min(r{k}.vp.y(r{k}.vp.t > 30e-9)));
    r{k}.fr = fr;
end
[f, ax] = newFig(2, [1 0.8]); cl = {C('red'), C('orange'), C('blue')}; ns = 1e9;
plot(ax(1), r{1}.vt.t*ns, r{1}.vt.y, 'Color', C('dark'), 'LineWidth', 2.2);
for k = 1:3, plot(ax(1), r{k}.vp.t*ns, r{k}.vp.y, 'Color', cl{k}); end
xlim(ax(1), [0 120]); ylim(ax(1), [-300 1500]); ylabel(ax(1), 'switch-node voltage (V)');
legend(ax(1), {'true v_{DS} (800 V in 5 ns, no ringing)', sprintf('15 cm ground clip (150 nH): rings at %.0f MHz', r{1}.fr/1e6), ...
    sprintf('3 cm ground lead (30 nH): %.0f MHz', r{2}.fr/1e6), sprintf('tip-and-barrel spring (3 nH): %.0f MHz', r{3}.fr/1e6)}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
xlabel(ax(1), 'time (ns);  HV passive probe: 8 pF input capacitance, 50 MΩ, 15 Ω tip + cable loss');
for k = 1:3
    e = interp1(r{k}.vp.t, r{k}.vp.y, r{1}.vt.t) - r{1}.vt.y; plot(ax(2), r{1}.vt.t*ns, e, 'Color', cl{k});
end
xlim(ax(2), [0 120]); ylabel(ax(2), 'probe error (V)');
xlabel(ax(2), 'time (ns);  the "ringing" is the probe''s own L_{ground}·C_{in} resonance, not the circuit');
ttl(f, 'Q16.63  Probing a fast switch node: the ground lead makes its own ringing');
footer(f, m); exportFig(f, cfg, 'q16_63');
end

% =========================================================================
%  Q16.64  High-side v_GS: common-mode rejection of a differential probe vs an isolated probe
% =========================================================================
function q64(cfg)
dl = [0.02 0.005 0]; r = cell(3, 1);
ts = [0 0; 100e-9 0; 116e-9 800; 600e-9 800; 616e-9 0; 1 0];
tg = [0 -4; 50e-9 -4; 80e-9 9; 116e-9 9; 160e-9 18; 560e-9 18; 590e-9 9; 616e-9 9; 650e-9 -4; 1 -4];
for k = 1:3
    m = newModel('q16_64_diff_probe'); g = @(x) sprintf('%.12g', x);
    add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', ts, 'V');
    add(m, 'Vg', lib('CV')); w(m, 'Vg:R2', 'Vs:L1'); drive(m, 'vg', 'Vg:R1', tg, 'V');
    set_param([m '/S2PS_vs'], 'FilteringAndDerivatives', 'filter', 'InputFilterTimeConstant', '1e-9');
    set_param([m '/S2PS_vg'], 'FilteringAndDerivatives', 'filter', 'InputFilterTimeConstant', '1e-9');
    arms = {'p', 'Vg:L1', 1; 'n', 'Vs:L1', 1 + dl(k)};
    for a = 1:2
        s = arms{a, 1};
        add(m, ['Ra' s], lib('R'), 'R', '4.9e6'); add(m, ['Ca' s], lib('C'), 'c', g(1e-12*arms{a, 3}), 'c_unit', 'F');
        add(m, ['Rb' s], lib('R'), 'R', '100e3'); add(m, ['Cb' s], lib('C'), 'c', '49e-12', 'c_unit', 'F');
        w(m, arms{a, 2}, ['Ra' s ':L1']); w(m, arms{a, 2}, ['Ca' s ':L1']); w(m, ['Ra' s ':R1'], ['Ca' s ':R1']);
        w(m, ['Ra' s ':R1'], ['Rb' s ':L1']); w(m, ['Rb' s ':L1'], ['Cb' s ':L1']); w(m, ['Rb' s ':R1'], 'GND:L1'); w(m, ['Cb' s ':R1'], 'GND:L1');
    end
    vMeas(m, 'vd', 'Rbp:L1', 'Rbn:L1'); vMeas(m, 'vgs', 'Vg:L1', 'Vs:L1'); vMeas(m, 'vsn', 'Vs:L1', 'GND:L1');
    setSim(m, 0.8e-6, 'MaxStep', '1e-10');
    o = sim(m); r{k}.vd = sig(o, 'vd'); r{k}.vgs = sig(o, 'vgs'); r{k}.vs = sig(o, 'vsn');
    if k == 1, save_system(m, fullfile(cfg.models, [m '.slx'])); end
    close_system(m, 0);
    e = 50*r{k}.vd.y - interp1(r{k}.vgs.t, r{k}.vgs.y, r{k}.vd.t); e = e(r{k}.vd.t > 20e-9);
    fprintf('mismatch %.1f %%: error peak %.1f / %.1f V\n', dl(k)*100, max(e), min(e));
end
[f, ax] = newFig(2, [1.1 0.6]); cl = {C('red'), C('orange'), C('blue')}; ns = 1e9;
plot(ax(1), r{1}.vgs.t*ns, r{1}.vgs.y, 'Color', C('dark'), 'LineWidth', 2.4);
for k = 1:2, plot(ax(1), r{k}.vd.t*ns, 50*r{k}.vd.y, 'Color', cl{k}); end
plot(ax(1), r{3}.vd.t*ns, 50*r{3}.vd.y, '--', 'Color', cl{3});
yline(ax(1), 9, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(1), [20 800]); ylim(ax(1), [-30 50]); ylabel(ax(1), 'high-side v_{GS} (V)');
legend(ax(1), {'true v_{GS}', 'differential probe, 2 % arm mismatch at HF (CMRR ≈ 34 dB)', ...
    'differential probe, 0.5 % mismatch (CMRR ≈ 46 dB)', 'matched arms / optically isolated probe'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w');
xlabel(ax(1), 'time (ns);  each arm 4.9 MΩ ∥ 1 pF over 100 kΩ ∥ 49 pF (÷50); only the source-side top capacitor is mismatched');
plot(ax(2), r{1}.vs.t*ns, r{1}.vs.y, 'Color', C('purple'));
xlim(ax(2), [20 800]); ylim(ax(2), [-80 950]); ylabel(ax(2), 'v_{S} to ground (V)');
xlabel(ax(2), 'time (ns);  the common-mode voltage both probe tips see: 800 V at 50 V/ns');
ttl(f, 'Q16.64  High-side v_{GS}: the common-mode edge leaks through the probe''s CMRR');
footer(f, m); exportFig(f, cfg, 'q16_64');
end

% =========================================================================
%  Q16.65  Current probes on the double-pulse current: Rogowski droop and bandwidth vs a DC clamp probe
% =========================================================================
function q65(cfg)
[m, tm] = dptNet('q16_65_tmp', struct()); d = dptRun(m, cfg, false);
tt = (0:0.2e-9:tm.stop)'; it = interp1(d.isw.t, d.isw.y, tt);
m = newModel('q16_65_current_probes'); g = @(x) sprintf('%.12g', x);
M = 2e-9; fH = 20e6; fL = 1e3; fC = 50e6; Ri = 10e3; Ci = 1/(2*pi*fL*Ri);
% Rogowski: coil voltage M di/dt -> coil bandwidth fH (RC) -> passive integrator with corner fL
add(m, 'I1', lib('CI')); drive(m, 'i1', 'I1:R1', [tt it], 'A');
add(m, 'Lm', lib('L'), 'l', g(M)); iMeas(m, 'it', 'I1:L1', 'Lm:L1'); w(m, 'Lm:R1', 'GND:L1'); w(m, 'I1:R2', 'GND:L1');
add(m, 'VSc', lib('VS')); w(m, 'VSc:L1', 'Lm:L1'); w(m, 'VSc:R2', 'GND:L1');
add(m, 'E1', lib('CV')); w(m, 'VSc:R1', 'E1:R1'); w(m, 'E1:R2', 'GND:L1');
add(m, 'Rh', lib('R'), 'R', '100'); add(m, 'Chh', lib('C'), 'c', g(1/(2*pi*fH*100)), 'c_unit', 'F');
w(m, 'E1:L1', 'Rh:L1'); w(m, 'Rh:R1', 'Chh:L1'); w(m, 'Chh:R1', 'GND:L1');
add(m, 'VSh', lib('VS')); w(m, 'VSh:L1', 'Chh:L1'); w(m, 'VSh:R2', 'GND:L1');
add(m, 'E2', lib('CV')); w(m, 'VSh:R1', 'E2:R1'); w(m, 'E2:R2', 'GND:L1');
add(m, 'Ri', lib('R'), 'R', g(Ri)); add(m, 'Ci', lib('C'), 'c', g(Ci), 'c_unit', 'F');
w(m, 'E2:L1', 'Ri:L1'); w(m, 'Ri:R1', 'Ci:L1'); w(m, 'Ci:R1', 'GND:L1');
vMeas(m, 'vrog', 'Ci:L1', 'GND:L1');
% DC-coupled clamp-on probe (Hall + transformer), 50 MHz single pole
add(m, 'I2', lib('CI')); drive(m, 'i2', 'I2:R1', [tt it], 'A');
add(m, 'R1o', lib('R'), 'R', '1'); w(m, 'I2:L1', 'R1o:L1'); w(m, 'R1o:R1', 'GND:L1'); w(m, 'I2:R2', 'GND:L1');
add(m, 'VSk', lib('VS')); w(m, 'VSk:L1', 'R1o:L1'); w(m, 'VSk:R2', 'GND:L1');
add(m, 'E3', lib('CV')); w(m, 'VSk:R1', 'E3:R1'); w(m, 'E3:R2', 'GND:L1');
add(m, 'Rk', lib('R'), 'R', '100'); add(m, 'Ck', lib('C'), 'c', g(1/(2*pi*fC*100)), 'c_unit', 'F');
w(m, 'E3:L1', 'Rk:L1'); w(m, 'Rk:R1', 'Ck:L1'); w(m, 'Ck:R1', 'GND:L1');
vMeas(m, 'vclamp', 'Ck:L1', 'GND:L1');
setSim(m, tm.stop, 'MaxStep', '2e-10');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ti = sig(o, 'it'); vr = sig(o, 'vrog'); vc = sig(o, 'vclamp');
sgn = sign(interp1(ti.t, ti.y, tm.off1 - 1e-6));
itr = struct('t', ti.t, 'y', sgn*ti.y);
irog = struct('t', vr.t, 'y', sgn*vr.y*Ri*Ci/M); icl = struct('t', vc.t, 'y', sgn*vc.y);
i1 = at(itr, tm.off1 - 50e-9); r1 = at(irog, tm.off1 - 50e-9);
fprintf('end of pulse 1: true %.1f A, Rogowski %.1f A (droop %.1f %%, theory ramp pi*fL*t1 = %.1f %%), clamp %.1f A\n', i1, r1, (1 - r1/i1)*100, ...
    pi*fL*tm.t1*100, at(icl, tm.off1 - 50e-9));
fprintf('Rogowski after pulse 1 (off): %.1f A; at 2nd turn-on +100 ns: true %.1f, rog %.1f, clamp %.1f\n', at(irog, tm.on2 - 50e-9), ...
    at(itr, tm.on2 + 100e-9), at(irog, tm.on2 + 100e-9), at(icl, tm.on2 + 100e-9));
z = ti.t > tm.on2 - 50e-9 & ti.t < tm.on2 + 400e-9;
fprintf('turn-on peak: true %.0f, rog %.0f, clamp %.0f A\n', max(itr.y(z)), max(irog.y(irog.t > tm.on2 - 50e-9 & irog.t < tm.on2 + 400e-9)), max(icl.y(icl.t > tm.on2 - 50e-9 & icl.t < tm.on2 + 400e-9)));
tz = linspace(tm.on2, tm.on2 + 300e-9, 30001)';
for s = {itr, irog, icl}
    y = interp1(s{1}.t, s{1}.y, tz); j = find(y > 200, 1); fprintf('  crosses 200 A at %.1f ns\n', (tz(j) - tm.on2)*1e9);
end
[f, ax] = newFig(2, [1 1]); us = 1e6; ns = 1e9;
plot(ax(1), itr.t*us, itr.y, 'Color', C('dark'), 'LineWidth', 2.2);
plot(ax(1), irog.t*us, irog.y, 'Color', C('red'));
plot(ax(1), icl.t*us, icl.y, '--', 'Color', C('blue'));
xlim(ax(1), [0 tm.stop*us]); ylim(ax(1), [-120 520]); ylabel(ax(1), 'i_D (A)');
legend(ax(1), {'true switch current', sprintf('Rogowski coil: 20 MHz, integrator corner %.0f kHz', fL/1e3), 'DC clamp-on probe (Hall + CT), 50 MHz'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w');
text(ax(1), tm.off1*us + 0.3, r1 - 30, sprintf('droop %.0f %%', (1 - r1/i1)*100), 'Color', C('red'), 'FontSize', 8);
text(ax(1), (tm.off1 + tm.on2)/2*us, at(irog, tm.on2 - 1e-6) - 45, 'negative offset while off', 'Color', C('red'), 'FontSize', 8, 'HorizontalAlignment', 'center');
xlabel(ax(1), 'time (µs);  the Rogowski coil cannot see DC: its integrator leaks with τ = 1/(2π f_L)');
plot(ax(2), (itr.t - tm.on2)*ns, itr.y, 'Color', C('dark'), 'LineWidth', 2.2);
plot(ax(2), (irog.t - tm.on2)*ns, irog.y, 'Color', C('red'));
plot(ax(2), (icl.t - tm.on2)*ns, icl.y, '--', 'Color', C('blue'));
xlim(ax(2), [100 280]); ylim(ax(2), [-120 560]); ylabel(ax(2), 'i_D (A)');
xlabel(ax(2), 'time from the 2nd turn-on command (ns);  limited bandwidth = slower edge, a lower peak and a delay to deskew');
ttl(f, 'Q16.65  Current probes on a DPT: Rogowski droop and bandwidth vs a DC clamp probe');
footer(f, m); exportFig(f, cfg, 'q16_65');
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
    case 'purple', c = [0.42 0.24 0.60];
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
