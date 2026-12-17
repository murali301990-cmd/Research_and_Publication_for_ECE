function make_waveforms_cards(cards)
%MAKE_WAVEFORMS_CARDS Waveforms for the 200-question power-supply flash cards that have no
% matching handbook figure (see book/power_figures.py).  Card N writes diagrams/waveforms/pc_N.png.
% Circuit cards build a Simscape model (simulations/models/pc_N_*.slx); "chart" cards plot the
% device equations quoted on the card in MATLAB (footer says so).
%
%   make_waveforms_cards              % every card implemented so far
%   make_waveforms_cards([5 8 10])

here = fileparts(mfilename('fullpath'));
cfg.models = fullfile(here, 'models');
cfg.plots  = fullfile(here, '..', 'diagrams', 'waveforms');
if ~exist(cfg.models, 'dir'), mkdir(cfg.models); end
load_system('fl_lib'); load_system('nesl_utility'); load_system('ee_lib');
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 8.5, 'defaultLineLineWidth', 1.6);
all = [5 8 10 11 12 14 17 20 21 23 24 25 29 30 31 32 33 34 35 36 38, ...
       42 52 57 66 76 81 82 84 86 87 89 90 91 92 93 95 96 97 98 99, ...
       100 101 104 105 106 107 108 109 110 111 112 114 115 116 117 119 120 121 122 123];
if nargin < 1, cards = all; end
for n = cards
    fprintf('\n===== card %d =====\n', n);
    try
        feval(sprintf('c%d', n), cfg);
    catch e
        fprintf(2, 'card %d FAILED: %s\n', n, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

function chartFooter(f)
subtitle(f.UserData, 'MATLAB plot of the device equations on the card (typical datasheet values)', ...
    'FontSize', 7, 'Color', C('gray'), 'FontName', 'Segoe UI');
end

function capIC(m, name, c, v0)
add(m, name, lib('C'), 'c', num2str(c), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', num2str(v0));
end

% =========================================================================
%  Card 5  Charge sharing: half the energy is lost whatever R is
% =========================================================================
function c5(cfg)
Rv = [1 10]; res = cell(1, 2);
for k = 1:2
    m = newModel(sprintf('pc_5_charge_sharing_R%d', Rv(k)));
    capIC(m, 'C1', 10e-6, 10); capIC(m, 'C2', 10e-6, 0);
    add(m, 'R', lib('R'), 'R', num2str(Rv(k)));
    iMeas(m, 'i', 'C1:L1', 'R:L1'); w(m, 'R:R1', 'C2:L1');
    w(m, 'C1:R1', 'GND:L1'); w(m, 'C2:R1', 'GND:L1');
    vMeas(m, 'v1', 'C1:L1', 'GND:L1'); vMeas(m, 'v2', 'C2:L1', 'GND:L1');
    setSim(m, 400e-6, 'MaxStep', '1e-7');
    o = sim(m); res{k} = struct('v1', sig(o, 'v1'), 'v2', sig(o, 'v2'), 'i', sig(o, 'i'));
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
[f, ax] = newFig(2, [1.2 1.0]); us = 1e6; col = {C('blue'), C('orange')};
for k = 1:2
    r = res{k};
    plot(ax(1), r.v1.t*us, r.v1.y, 'Color', col{k}); plot(ax(1), r.v2.t*us, r.v2.y, '--', 'Color', col{k});
    E = cumtrapz(r.i.t, r.i.y.^2*Rv(k))*1e6;
    plot(ax(2), r.i.t*us, E, 'Color', col{k});
    fprintf('R=%g: final v %.3f / %.3f V, E_R %.1f uJ\n', Rv(k), r.v1.y(end), r.v2.y(end), E(end));
end
ylabel(ax(1), 'V (V)'); ylim(ax(1), [-0.5 10.5]);
legend(ax(1), {'C1, R = 1 Ω', 'C2, R = 1 Ω', 'C1, R = 10 Ω', 'C2, R = 10 Ω'}, 'Location', 'east', 'Box', 'off');
mark(ax(1), 300, 5, 'both settle at 5 V (charge conserved)', -0.05, 0.25, C('dark'));
ylabel(ax(2), 'energy lost in R (µJ)'); xlabel(ax(2), 'time (µs)'); ylim(ax(2), [0 300]);
mark(ax(2), 300, 250, '250 µJ = half of the initial 500 µJ, for both R', -0.05, -0.3, C('red'));
mark(ax(2), 10, interp1(res{1}.i.t*us, cumtrapz(res{1}.i.t, res{1}.i.y.^2)*1e6, 10), 'small R: fast, big current', 0.05, -0.25, C('blue'));
ttl(f, 'Card 5  10 µF at 10 V shares charge with 10 µF at 0 V: R only sets the speed, not the loss');
footer(f, 'pc_5_charge_sharing_R1'); exportFig(f, cfg, 'pc_5');
end

% =========================================================================
%  Card 8  RC timing with C0G / X7R / Y5V at 5 V bias, 85 C
% =========================================================================
function c8(cfg)
Cv = [10e-9 6e-9 1.5e-9]; nm = {'C0G 10 nF', 'X7R (≈6 nF)', 'Y5V (≈1.5 nF)'}; res = cell(1, 3);
for k = 1:3
    m = newModel(sprintf('pc_8_rc_timing_%d', k));
    add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
    drive(m, 'vs', 'Vs:R1', [0 0; 10e-6 0; 10.01e-6 5; 1e-3 5], 'V');
    add(m, 'R', lib('R'), 'R', '10e3'); capIC(m, 'C', Cv(k), 0);
    w(m, 'Vs:L1', 'R:L1'); w(m, 'R:R1', 'C:L1'); w(m, 'C:R1', 'GND:L1');
    vMeas(m, 'vc', 'C:L1', 'GND:L1'); setSim(m, 400e-6, 'MaxStep', '2e-7');
    o = sim(m); res{k} = sig(o, 'vc');
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
[f, ax] = newFig(2, [1.2 1.0]); us = 1e6; col = {C('blue'), C('orange'), C('red')};
for k = 1:3
    plot(ax(1), (res{k}.t - 10e-6)*us, res{k}.y, 'Color', col{k});
    t63 = interp1(res{k}.y(res{k}.t > 11e-6), res{k}.t(res{k}.t > 11e-6), 0.632*5) - 10e-6;
    mark(ax(1), t63*us, 0.632*5, sprintf('τ = %.0f µs', t63*us), 0.04, -0.12 - 0.12*k, col{k});
end
xlim(ax(1), [0 300]); ylabel(ax(1), 'V_C (V)'); legend(ax(1), nm, 'Location', 'southeast', 'Box', 'off');
vb = linspace(0, 6.3, 100);
plot(ax(2), vb, 0*vb, 'Color', C('blue')); plot(ax(2), vb, -45*(vb/6.3).^1.5, 'Color', C('orange'));
plot(ax(2), vb, -82*(1 - exp(-vb/1.6)), 'Color', C('red'));
ylabel(ax(2), 'ΔC (%)'); xlabel(ax(2), 'DC bias (V), 6.3 V-rated 0603 (typical curves)'); ylim(ax(2), [-90 10]);
xlim(ax(1), [0 300]);
ttl(f, 'Card 8  10 k + "10 nF": the time constant follows the dielectric, not the label');
footer(f, 'pc_8_rc_timing_1'); exportFig(f, cfg, 'pc_8');
end

% =========================================================================
%  Card 10  Piezo (microphonic) voltage of an X7R cap on a high-Z node
% =========================================================================
function c10(cfg)
res = cell(1, 2); amp = [2e-3 0];
for k = 1:2
    m = newModel(sprintf('pc_10_microphonics_%d', k));
    add(m, 'Vb', lib('V'), 'v0', '5'); w(m, 'Vb:R1', 'GND:L1');
    add(m, 'R1', lib('R'), 'R', '100e3'); add(m, 'R2', lib('R'), 'R', '1e6');
    add(m, 'Vpz', lib('CV')); capIC(m, 'C1', 1e-6, 4.545);
    w(m, 'Vb:L1', 'R1:L1'); w(m, 'R1:R1', 'Vpz:L1'); w(m, 'Vpz:R2', 'C1:L1'); w(m, 'C1:R1', 'GND:L1');
    w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'GND:L1');
    t = linspace(0, 0.04, 40001)'; u = amp(k)*exp(-(t - 0.01)/0.006).*sin(2*pi*1000*(t - 0.01)).*(t > 0.01);
    drive(m, 'pz', 'Vpz:R1', [t u], 'V');
    vMeas(m, 'v', 'R1:R1', 'GND:L1'); setSim(m, 0.04, 'MaxStep', '2e-5');
    o = sim(m); res{k} = sig(o, 'v');
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
[f, ax] = newFig(1, 1.4); ms = 1e3;
v0 = res{1}.y(find(res{1}.t > 0.009, 1));
plot(ax(1), res{2}.t*ms, (res{2}.y - v0)*1e3, 'Color', C('green'));
plot(ax(1), res{1}.t*ms, (res{1}.y - v0)*1e3, 'Color', C('red'));
xlim(ax(1), [5 35]); ylabel(ax(1), 'V_{OUT} − DC (mV)'); xlabel(ax(1), 'time (ms)');
legend(ax(1), {'C0G / film (no piezo effect)', 'X7R hit by a 1 kHz knock'}, 'Location', 'northeast', 'Box', 'off');
[pk, i] = max(res{1}.y - v0);
mark(ax(1), res{1}.t(i)*ms, pk*1e3, sprintf('%.1f mV of "signal" from vibration', pk*1e3), 0.08, 0.05, C('red'));
ttl(f, 'Card 10  X7R decoupling a 100 kΩ bias node: a mechanical knock becomes millivolts');
footer(f, 'pc_10_microphonics_1'); exportFig(f, cfg, 'pc_10');
end

% =========================================================================
%  Card 11  Electrolytic: new vs aged (ripple), and Arrhenius life
% =========================================================================
function c11(cfg)
P = [1000e-6 0.05; 800e-6 0.3]; res = cell(1, 2);
for k = 1:2
    m = newModel(sprintf('pc_11_bulk_cap_%d', k));
    add(m, 'Vs', lib('CV'));
    t = linspace(0, 0.12, 120001)'; drive(m, 'vs', 'Vs:R1', [t 12*sqrt(2)*sin(2*pi*50*t)], 'V');
    add(m, 'Rs', lib('R'), 'R', '0.3'); w(m, 'Vs:L1', 'Rs:L1');
    capIC(m, 'Cb', P(k, 1), 14);
    bridge(m, 'Rs:R1', 'Vs:R2', 'Cb:L1'); add(m, 'Resr', lib('R'), 'R', num2str(P(k, 2)));
    w(m, 'Cb:R1', 'Resr:L1');
    add(m, 'RL', lib('R'), 'R', '15'); w(m, 'Cb:L1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
    vMeas(m, 'v', 'Cb:L1', 'GND:L1'); iMeas(m, 'ic', 'Resr:R1', 'GND:L1');
    setSim(m, 0.12, 'MaxStep', '2e-5');
    o = sim(m); res{k} = struct('v', sig(o, 'v'), 'i', sig(o, 'ic'));
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
[f, ax] = newFig(2, [1.2 1.0]); ms = 1e3; col = {C('blue'), C('red')};
for k = 1:2
    z = res{k}.v.t > 0.08;
    plot(ax(1), (res{k}.v.t(z) - 0.08)*ms, res{k}.v.y(z), 'Color', col{k});
    rp = max(res{k}.v.y(z)) - min(res{k}.v.y(z)); irms = sqrt(mean(res{k}.i.y(res{k}.i.t > 0.08).^2));
    fprintf('case %d ripple %.2f V p-p, I_rms %.2f A, P_esr %.2f W\n', k, rp, irms, irms^2*P(k, 2));
    [~, j] = min(res{k}.v.y(z)); tz = res{k}.v.t(z);
    mark(ax(1), (tz(j) - 0.08)*ms, min(res{k}.v.y(z)), sprintf('%.2f V p-p, ESR heat %.2f W', rp, irms^2*P(k, 2)), 0.06, -0.15 - 0.1*k, col{k});
end
ylabel(ax(1), 'V_{BULK} (V)'); xlabel(ax(1), 'time (ms)'); xlim(ax(1), [0 40]); ylim(ax(1), [7 16.5]);
legend(ax(1), {'new: 1000 µF, ESR 50 mΩ', 'aged: 800 µF, ESR 0.3 Ω'}, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');
T = 40:1:105; L = 2000*2.^((105 - T)/10);
semilogy(ax(2), T, L, 'Color', C('dark')); set(ax(2), 'YScale', 'log');
ylabel(ax(2), 'life (h)'); xlabel(ax(2), 'capacitor core temperature (°C), 2000 h @ 105 °C part');
set(ax(2), 'YTick', [2e3 5e3 1e4 2e4 5e4 1e5], 'YTickLabel', {'2k', '5k', '10k', '20k', '50k', '100k'});
mark(ax(2), 65, 2000*2^4, '65 °C → 32 000 h', 0.05, -0.1, C('blue'));
mark(ax(2), 95, 4000, '+10 °C halves the life', -0.05, 0.2, C('red'));
ttl(f, 'Card 11  Bulk electrolytic after a 50 Hz bridge: ageing raises ripple and heat; heat shortens life');
footer(f, 'pc_11_bulk_cap_1'); exportFig(f, cfg, 'pc_11');
end

% =========================================================================
%  Card 12  RC differentiator vs integrator on a 1 kHz square wave
% =========================================================================
function c12(cfg)
m = newModel('pc_12_rc_diff_int');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
t = (0:0.5e-6:0.12)'; drive(m, 'vs', 'Vs:R1', [t 5*(mod(t, 1e-3) < 0.5e-3)], 'V');
capIC(m, 'C1', 1e-9, 0); add(m, 'R1', lib('R'), 'R', '10e3');
w(m, 'Vs:L1', 'C1:L1'); w(m, 'C1:R1', 'R1:L1'); w(m, 'R1:R1', 'GND:L1');
add(m, 'R2', lib('R'), 'R', '100e3'); capIC(m, 'C2', 100e-9, 0);
w(m, 'Vs:L1', 'R2:L1'); w(m, 'R2:R1', 'C2:L1'); w(m, 'C2:R1', 'GND:L1');
vMeas(m, 'vin', 'Vs:L1', 'GND:L1'); vMeas(m, 'vd', 'R1:L1', 'GND:L1'); vMeas(m, 'vi', 'C2:L1', 'GND:L1');
setSim(m, 0.12, 'MaxStep', '1e-6');
set_param(m, 'StopTime', '0.12'); o = sim(m); vin = sig(o, 'vin'); vd = sig(o, 'vd'); vi = sig(o, 'vi');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t0 = 0.1; ms = 1e3;
[f, ax] = newFig(2, [1 1]);
plot(ax(1), (vin.t - t0)*ms, vin.y, ':', 'Color', C('gray')); plot(ax(1), (vd.t - t0)*ms, vd.y, 'Color', C('blue'));
xlim(ax(1), [0 3]); ylim(ax(1), [-6 6]); ylabel(ax(1), 'V (V)');
legend(ax(1), {'input 0/5 V', 'across R (τ = 10 µs)'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 0.02, 4.5, 'differentiator: spikes of ±5 V, gone in ~5τ = 50 µs', 0.04, -0.1, C('blue'));
plot(ax(2), (vin.t - t0)*ms, vin.y, ':', 'Color', C('gray')); plot(ax(2), (vi.t - t0)*ms, vi.y, 'Color', C('orange'));
xlim(ax(2), [0 3]); ylim(ax(2), [-0.5 5.5]); ylabel(ax(2), 'V (V)'); xlabel(ax(2), 'time (ms)');
zz = vi.t > t0; fprintf('integrator: %.2f..%.2f V\n', min(vi.y(zz)), max(vi.y(zz)));
mark(ax(2), 0.5, max(vi.y(zz)), sprintf('integrator (τ = 10 ms): %.2f V p-p triangle around 2.5 V', max(vi.y(zz)) - min(vi.y(zz))), 0.05, 0.25, C('orange'));
ttl(f, 'Card 12  Same square wave, two RC networks: output across R (τ ≪ T) vs across C (τ ≫ T)');
footer(f, m); exportFig(f, cfg, 'pc_12');
end

% =========================================================================
%  Card 14  Continuity at t = 0+: V_C and i_L cannot jump
% =========================================================================
function c14(cfg)
m = newModel('pc_14_continuity');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 0.5e-3 0; 0.5e-3+1e-9 10; 10e-3 10], 'V');
add(m, 'R1', lib('R'), 'R', '1e3'); capIC(m, 'C1', 1e-6, 0);
add(m, 'R2', lib('R'), 'R', '1e3'); add(m, 'L1', lib('L'), 'l', '1', 'l_unit', 'H');
iMeas(m, 'ic', 'Vs:L1', 'R1:L1'); w(m, 'R1:R1', 'C1:L1'); w(m, 'C1:R1', 'GND:L1');
iMeas(m, 'il', 'Vs:L1', 'R2:L1'); w(m, 'R2:R1', 'L1:L1'); w(m, 'L1:R1', 'GND:L1');
vMeas(m, 'vc', 'C1:L1', 'GND:L1'); vMeas(m, 'vl', 'L1:L1', 'GND:L1');
setSim(m, 6e-3, 'MaxStep', '5e-6');
o = sim(m); vc = sig(o, 'vc'); vl = sig(o, 'vl'); ic = sig(o, 'ic'); il = sig(o, 'il');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ms = 1e3; t0 = 0.5e-3;
[f, ax] = newFig(2, [1 1]);
plot(ax(1), (vc.t - t0)*ms, vc.y, 'Color', C('blue')); plot(ax(1), (vl.t - t0)*ms, vl.y, 'Color', C('orange'));
ylabel(ax(1), 'voltage (V)'); xlim(ax(1), [-0.5 5]); ylim(ax(1), [-0.5 11]);
legend(ax(1), {'V_C (capacitor)', 'V_L (inductor)'}, 'Location', 'east', 'Box', 'off');
mark(ax(1), 0, 10, 'V_L jumps to 10 V at once', 0.06, -0.08, C('orange'));
mark(ax(1), 0, 0, 'V_C starts from 0: continuous', 0.06, 0.15, C('blue'));
plot(ax(2), (ic.t - t0)*ms, ic.y*1e3, 'Color', C('blue')); plot(ax(2), (il.t - t0)*ms, il.y*1e3, 'Color', C('orange'));
ylabel(ax(2), 'current (mA)'); xlabel(ax(2), 'time after the step (ms)'); xlim(ax(2), [-0.5 5]); ylim(ax(2), [-0.5 11]);
legend(ax(2), {'i_C', 'i_L'}, 'Location', 'east', 'Box', 'off');
mark(ax(2), 0, 10, 'i_C jumps to V/R = 10 mA', 0.06, -0.08, C('blue'));
mark(ax(2), 0, 0, 'i_L starts from 0: continuous', 0.06, 0.15, C('orange'));
ttl(f, 'Card 14  10 V step into 1 k + 1 µF and 1 k + 1 H (both τ = 1 ms)');
footer(f, m); exportFig(f, cfg, 'pc_14');
end

% =========================================================================
%  Card 17  12 V DC on a transformer primary
% =========================================================================
function c17(cfg)
m = newModel('pc_17_dc_on_transformer');
add(m, 'V12', lib('V'), 'v0', '12'); w(m, 'V12:R1', 'GND:L1');
add(m, 'SW', lib('SW'), 'R_closed', '1e-3', 'G_open', '1e-12');
add(m, 'Rw', lib('R'), 'R', '2'); add(m, 'Lm', lib('L'), 'l', '0.1', 'l_unit', 'H');
add(m, 'T', lib('IT'), 'n', '1'); add(m, 'G2', lib('GND')); add(m, 'RL', lib('R'), 'R', '1e3');
w(m, 'V12:L1', 'SW:L1'); drive(m, 'sw', 'SW:R1', [0 0; 1e-3 0; 1.001e-3 1; 1 1], '1');
iMeas(m, 'ip', 'SW:R2', 'Rw:L1'); w(m, 'Rw:R1', 'T:L1'); w(m, 'T:L2', 'GND:L1');
w(m, 'T:L1', 'Lm:L1'); w(m, 'Lm:R1', 'GND:L1');
w(m, 'T:R1', 'RL:L1'); w(m, 'RL:R1', 'T:R2'); w(m, 'T:R2', 'G2:L1');
vMeas(m, 'vs', 'T:R1', 'T:R2');
setSim(m, 0.3, 'MaxStep', '1e-4');
o = sim(m); ip = sig(o, 'ip'); vs = sig(o, 'vs');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ms = 1e3; [f, ax] = newFig(2, [1 1]);
plot(ax(1), ip.t*ms, ip.y, 'Color', C('red')); ylabel(ax(1), 'primary current (A)'); ylim(ax(1), [0 7]);
yline(ax(1), 1.0, '--', 'typical core saturation', 'Color', C('gray'), 'LabelHorizontalAlignment', 'left');
mark(ax(1), 290, ip.y(end), sprintf('%.1f A = 12 V / 2 Ω: only the winding resistance limits it', ip.y(end)), -0.05, -0.25, C('red'));
plot(ax(2), vs.t*ms, vs.y, 'Color', C('blue')); ylabel(ax(2), 'secondary (V)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 1.5, max(vs.y), 'secondary sees the change only, then decays to 0 (τ = L_m/R_w = 50 ms)', 0.05, -0.1, C('blue'));
ttl(f, 'Card 17  12 V DC switched onto a 100 mH, 2 Ω primary: current ramps up, output dies away');
footer(f, m); exportFig(f, cfg, 'pc_17');
end

% =========================================================================
%  Card 20  Anti-resonance of 100 nF || 1 nF (chart)
% =========================================================================
function c20(cfg)
fq = logspace(6, 9.3, 800); s = 1j*2*pi*fq;
z1 = 1./(s*100e-9) + s*1e-9 + 0.01; z2 = 1./(s*1e-9) + s*1e-9 + 0.05; zp = z1.*z2./(z1 + z2);
[f, ax] = newFig(1, 1.5);
loglog(ax(1), fq/1e6, abs(z1), '--', 'Color', C('blue')); hold(ax(1), 'on');
loglog(ax(1), fq/1e6, abs(z2), '--', 'Color', C('orange')); loglog(ax(1), fq/1e6, abs(zp), 'Color', C('red'));
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlabel(ax(1), 'frequency (MHz)'); ylabel(ax(1), '|Z| (Ω)');
legend(ax(1), {'100 nF alone', '1 nF alone', 'both in parallel'}, 'Location', 'southwest', 'Box', 'off');
[pk, i] = max(abs(zp)); mark(ax(1), fq(i)/1e6, pk, sprintf('anti-resonance %.0f MHz: %.1f Ω', fq(i)/1e6, pk), -0.05, -0.05, C('red'));
[~, i1] = min(abs(z1)); mark(ax(1), fq(i1)/1e6, abs(z1(i1)), 'SRF 16 MHz', -0.05, 0.1, C('blue'));
[~, i2] = min(abs(z2)); mark(ax(1), fq(i2)/1e6, abs(z2(i2)), 'SRF 160 MHz', 0.03, 0.12, C('orange'));
ttl(f, 'Card 20  100 nF ∥ 1 nF (1 nH ESL each): a sharp impedance peak between the two SRFs');
chartFooter(f); exportFig(f, cfg, 'pc_20');
end

% =========================================================================
%  Card 21  Diode V_F vs temperature (chart, Shockley + Is(T))
% =========================================================================
function c21(cfg)
k = 1.380649e-23; q = 1.602e-19; n = 1.9; Eg = 1.12; T0 = 298.15;
Is0 = 1e-3/exp(0.62/(n*k*T0/q));
Is = @(T) Is0*(T/T0).^3.*exp(q*Eg/(n*k)*(1/T0 - 1./T));
Vf = @(I, T) n*k*T/q.*log(I./Is(T) + 1);
Tc = -40:1:150; T = Tc + 273.15;
[f, ax] = newFig(2, [1 1]);
plot(ax(1), Tc, Vf(1e-3, T), 'Color', C('blue')); plot(ax(1), Tc, Vf(10e-3, T), 'Color', C('orange'));
ylabel(ax(1), 'V_F (V)'); xlabel(ax(1), 'junction temperature (°C)');
legend(ax(1), {'1 mA', '10 mA'}, 'Location', 'northeast', 'Box', 'off');
d = (Vf(1e-3, 398.15) - Vf(1e-3, 298.15))/100;
mark(ax(1), 25, Vf(1e-3, T0), sprintf('0.62 V at 25 °C, %.1f mV/°C', d*1e3), 0.05, -0.2, C('blue'));
I = logspace(-6, -1, 200); Tl = [-40 25 125]; col = {C('blue'), C('green'), C('red')};
for j = 1:3, semilogy(ax(2), Vf(I, Tl(j) + 273.15), I*1e3, 'Color', col{j}); end
set(ax(2), 'YScale', 'log', 'YTick', [1e-3 1e-2 1e-1 1 10 100]); ylim(ax(2), [1e-3 100]); xlim(ax(2), [0.1 1]);
xlabel(ax(2), 'V_F (V)'); ylabel(ax(2), 'I_F (mA)');
legend(ax(2), {'−40 °C', '25 °C', '125 °C'}, 'Location', 'southeast', 'Box', 'off');
ttl(f, 'Card 21  Silicon diode: V_F falls about 2 mV per °C (at fixed current)');
chartFooter(f); exportFig(f, cfg, 'pc_21');
end

% =========================================================================
%  Card 23  PN vs Schottky vs ultrafast (chart)
% =========================================================================
function c23(cfg)
I = linspace(0.01, 5, 300);
Vpn = 0.62 + 0.045*log(I/0.01)/log(10)*2 + 0.04*I;
Vsb = 0.18 + 0.03*log(I/0.01)/log(10)*2 + 0.025*I;
Vuf = 0.70 + 0.05*log(I/0.01)/log(10)*2 + 0.05*I;
[f, ax] = newFig(2, [1 1]);
plot(ax(1), Vpn, I, 'Color', C('blue')); plot(ax(1), Vsb, I, 'Color', C('green')); plot(ax(1), Vuf, I, 'Color', C('orange'));
xlabel(ax(1), 'V_F (V)'); ylabel(ax(1), 'I_F (A)');
legend(ax(1), {'standard PN (1N540x)', 'Schottky (SS54)', 'ultrafast (UF540x)'}, 'Location', 'southeast', 'Box', 'off');
t = linspace(-0.2, 3, 2000)*1e-6;
rr = @(Irr, ta, tb) (t < 0).*3 + (t >= 0 & t < ta).*(3 - (3 + Irr)*t/ta) + (t >= ta).*(-Irr*exp(-(t - ta)/tb));
plot(ax(2), t*1e6, rr(6, 1.2e-6, 0.6e-6), 'Color', C('blue')); plot(ax(2), t*1e6, rr(0.3, 0.02e-6, 0.01e-6), 'Color', C('green'));
plot(ax(2), t*1e6, rr(2, 0.06e-6, 0.03e-6), 'Color', C('orange'));
xlabel(ax(2), 'time (µs), diode forced off from 3 A'); ylabel(ax(2), 'I_D (A)'); ylim(ax(2), [-7 4]);
mark(ax(2), 1.2, -6, 'PN: t_{rr} ≈ 2 µs, big reverse current', 0.05, 0.1, C('blue'));
mark(ax(2), 0.06, -2, 'ultrafast: 50 ns', 0.08, -0.05, C('orange'));
ttl(f, 'Card 23  Forward drop and turn-off behaviour of the three diode families (typical)');
chartFooter(f); exportFig(f, cfg, 'pc_23');
end

% =========================================================================
%  Card 24  Reverse recovery at switch turn-on (charge-control model)
% =========================================================================
function c24(cfg)
% charge-control model: dq/dt = i_D - q/tau, i_D forced down at -di/dt by the switch;
% when q is used up the junction recovers and the reverse current snaps back to zero.
dt = 0.05e-9; t = (0:dt:250e-9)'; IL = 10; tau = 25e-9; didt = 200e6; trr_b = 10e-9;
q = IL*tau; iD = zeros(size(t)); rec = false; trec = NaN; Irr = 0;
for k = 1:numel(t)
    if ~rec
        iD(k) = IL - didt*t(k);
        q = q + (iD(k) - q/tau)*dt;
        if q <= 0, rec = true; trec = t(k); Irr = -iD(k); end
    else
        iD(k) = -Irr*exp(-(t(k) - trec)/trr_b);
    end
end
iQ = IL - iD; vsw = 48*ones(size(t)); vsw(t >= trec) = 48*exp(-(t(t >= trec) - trec)/5e-9);
Qrr = -trapz(t, min(iD, 0)); E = trapz(t, iQ.*vsw);
fprintf('t_rec %.1f ns, I_rr %.1f A, Q_rr %.0f nC, E %.1f uJ\n', trec*1e9, Irr, Qrr*1e9, E*1e6);
ns = 1e9; [f, ax] = newFig(2, [1 1]);
plot(ax(1), t*ns, iD, 'Color', C('orange')); plot(ax(1), t*ns, iQ, 'Color', C('red'));
ylabel(ax(1), 'current (A)'); legend(ax(1), {'diode current', 'switch current'}, 'Location', 'east', 'Box', 'off');
[pk, i] = max(iQ); mark(ax(1), t(i)*ns, pk, sprintf('switch peak %.0f A = I_L + I_{rr}', pk), 0.05, -0.02, C('red'));
mark(ax(1), t(i)*ns, -Irr, sprintf('−%.0f A reverse recovery (Q_{rr} %.0f nC)', Irr, Qrr*1e9), 0.06, 0.12, C('orange'));
plot(ax(2), t*ns, vsw, 'Color', C('blue')); ylabel(ax(2), 'switch V_{DS} (V)'); xlabel(ax(2), 'time from turn-on (ns)');
mark(ax(2), trec*ns*0.5, 48, sprintf('V_{DS} held at 48 V until the diode recovers: %.1f µJ lost per turn-on', E*1e6), 0.03, -0.25, C('blue'));
ylim(ax(2), [-2 55]);
ttl(f, 'Card 24  10 A freewheel PN diode, 200 A/µs turn-on: its stored charge flows through the switch');
subtitle(f.UserData, 'charge-control diode model (τ = 25 ns), computed in MATLAB', 'FontSize', 7, 'Color', C('gray'));
exportFig(f, cfg, 'pc_24');
end

% =========================================================================
%  Card 25  Schottky leakage thermal runaway (electro-thermal ODE)
% =========================================================================
function c25(cfg)
Ta = 85; Vr = 40; Ir25 = 50e-6; Cth = 0.5; th = [25 60];
[f, ax] = newFig(2, [1.2 1]); col = {C('green'), C('red')};
for k = 1:2
    rhs = @(t, T) (Vr*Ir25*2.^((T - 25)/10) - (T - Ta)/th(k))/Cth;
    opts = odeset('Events', @hot200, 'MaxStep', 0.5);
    [t, T] = ode15s(rhs, [0 300], Ta, opts);
    plot(ax(1), t, T, 'Color', col{k});
    plot(ax(2), t, Vr*Ir25*2.^((T - 25)/10), 'Color', col{k});
    fprintf('theta %g: end T %.1f at t %.1f s\n', th(k), T(end), t(end));
end
ylabel(ax(1), 'T_J (°C)'); ylim(ax(1), [80 205]); xlim(ax(1), [0 300]);
legend(ax(1), {'θ_{JA} = 25 K/W (big copper): settles at 89 °C', 'θ_{JA} = 60 K/W (small pad): runaway in 2 min'}, 'Location', 'northeast', 'Box', 'off');
yline(ax(1), 150, '--', 'T_{J,max} 150 °C', 'Color', C('gray'), 'HandleVisibility', 'off', 'LabelHorizontalAlignment', 'left');
ylabel(ax(2), 'leakage power (W)'); xlabel(ax(2), 'time (s)'); xlim(ax(2), [0 300]); ylim(ax(2), [0 3]);
ttl(f, 'Card 25  40 V reverse on a Schottky at 85 °C ambient: leakage heat vs copper area');
subtitle(f.UserData, 'P = V_R·I_R(T), I_R doubles per 10 °C, C_{th}·dT/dt = P − (T − T_A)/θ (MATLAB)', 'FontSize', 7, 'Color', C('gray'));
exportFig(f, cfg, 'pc_25');
end

function [v, term, dir] = hot200(~, T)
v = T - 200; term = 1; dir = 0;
end

% =========================================================================
%  Card 29  Zener tempco vs voltage (chart)
% =========================================================================
function c29(cfg)
Vz = [3.3 4.7 5.6 6.8 12]; tc = [-2.0 -0.6 0.4 3.4 8.0]*1e-3;
T = -40:125; [f, ax] = newFig(2, [1.2 1]);
col = {C('blue'), C('purple'), C('green'), C('orange'), C('red')};
for k = 1:5, plot(ax(1), T, (T - 25)*tc(k)*1e3, 'Color', col{k}); end
legend(ax(1), arrayfun(@(v) sprintf('%.1f V', v), Vz, 'UniformOutput', false), 'Location', 'northwest', 'Box', 'off');
ylabel(ax(1), 'ΔV_Z (mV)'); xlabel(ax(1), 'temperature (°C)');
vv = linspace(2.4, 15, 200); tcv = interp1([2.4 3.3 4.7 5.6 6.8 8.2 12 15], [-2.4 -2.0 -0.6 0.4 3.4 5 8 11], vv, 'pchip');
plot(ax(2), vv, tcv, 'Color', C('dark')); yline(ax(2), 0, ':', 'Color', C('gray'));
ylabel(ax(2), 'tempco (mV/°C)'); xlabel(ax(2), 'zener voltage V_Z (V)');
mark(ax(2), 5.4, 0, 'near zero ≈ 5-6 V: tunnelling and avalanche cancel', 0.05, 0.3, C('green'));
mark(ax(2), 3.3, -2, 'Zener effect: negative', 0.05, -0.15, C('blue'));
mark(ax(2), 12, 8, 'avalanche: positive', -0.05, 0.05, C('red'));
ttl(f, 'Card 29  Zener drift over temperature depends on the voltage (typical small-signal zeners)');
chartFooter(f); exportFig(f, cfg, 'pc_29');
end

% =========================================================================
%  Card 30  Zener vs TVS under an 8/20-like surge
% =========================================================================
function c30(cfg)
P = [5.6 7; 6.4 0.15]; res = cell(1, 2);
t = linspace(0, 80e-6, 8001)'; u = 100*(t/8e-6).^1.2.*exp(1.2*(1 - t/8e-6));
for k = 1:2
    m = newModel(sprintf('pc_30_surge_clamp_%d', k));
    add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [t u], 'V');
    add(m, 'Rs', lib('R'), 'R', '2');
    add(m, 'D', lib('D'), 'Vf', num2str(P(k, 1)), 'Ron', num2str(P(k, 2)), 'Goff', '1e-9');
    iMeas(m, 'i', 'Vs:L1', 'Rs:L1'); w(m, 'Rs:R1', 'D:L1'); w(m, 'D:R1', 'GND:L1');
    vMeas(m, 'v', 'D:L1', 'GND:L1'); setSim(m, 80e-6, 'MaxStep', '5e-8');
    o = sim(m); res{k} = struct('v', sig(o, 'v'), 'i', sig(o, 'i'));
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
us = 1e6; [f, ax] = newFig(2, [1.1 1]); col = {C('red'), C('green')};
plot(ax(1), t*us, u, ':', 'Color', C('gray'));
for k = 1:2
    plot(ax(1), res{k}.v.t*us, res{k}.v.y, 'Color', col{k}); plot(ax(2), res{k}.i.t*us, res{k}.i.y, 'Color', col{k});
    [pk, i] = max(res{k}.v.y);
    mark(ax(1), res{k}.v.t(i)*us, pk, sprintf('%.0f V', pk), 0.05, 0.05, col{k});
end
ylabel(ax(1), 'clamp voltage (V)'); legend(ax(1), {'open-circuit surge (100 V, 2 Ω)', '5.6 V zener (R_{dyn} 7 Ω)', 'SMBJ5.0A TVS'}, 'Location', 'northeast', 'Box', 'off');
ylabel(ax(2), 'clamp current (A)'); xlabel(ax(2), 'time (µs)');
ttl(f, 'Card 30  Same surge, two clamps: the TVS holds ~9-14 V, the small zener lets ~80 V through');
footer(f, 'pc_30_surge_clamp_1'); exportFig(f, cfg, 'pc_30');
end

% =========================================================================
%  Card 31  Unidirectional vs bidirectional TVS on a ±12 V line
% =========================================================================
function c31(cfg)
res = cell(1, 2);
for k = 1:2
    m = newModel(sprintf('pc_31_tvs_polarity_%d', k));
    add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
    t = linspace(0, 3e-3, 30001)'; drive(m, 'vs', 'Vs:R1', [t 12*sin(2*pi*1000*t)], 'V');
    add(m, 'R', lib('R'), 'R', '100'); w(m, 'Vs:L1', 'R:L1');
    add(m, 'Dp', lib('D'), 'Vf', '15', 'Ron', '0.2', 'Goff', '1e-9'); w(m, 'R:R1', 'Dp:L1'); w(m, 'Dp:R1', 'GND:L1');
    if k == 1, vfn = '0.7'; else, vfn = '15'; end
    add(m, 'Dn', lib('D'), 'Vf', vfn, 'Ron', '0.2', 'Goff', '1e-9'); w(m, 'GND:L1', 'Dn:L1'); w(m, 'Dn:R1', 'R:R1');
    vMeas(m, 'v', 'R:R1', 'GND:L1'); setSim(m, 3e-3, 'MaxStep', '2e-6');
    o = sim(m); res{k} = sig(o, 'v');
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
ms = 1e3; [f, ax] = newFig(1, 1.4);
plot(ax(1), res{2}.t*ms, res{2}.y, 'Color', C('green')); plot(ax(1), res{1}.t*ms, res{1}.y, 'Color', C('red'));
ylabel(ax(1), 'line voltage (V)'); xlabel(ax(1), 'time (ms)'); ylim(ax(1), [-14 14]);
legend(ax(1), {'bidirectional 15 V: signal untouched', 'unidirectional 15 V: negative half clipped'}, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');
mark(ax(1), 0.75, min(res{1}.y), sprintf('%.1f V: the uni TVS is a forward diode here', min(res{1}.y)), 0.05, -0.1, C('red'));
ttl(f, 'Card 31  ±12 V line through 100 Ω: pick a bidirectional TVS for any line that swings negative');
footer(f, 'pc_31_tvs_polarity_1'); exportFig(f, cfg, 'pc_31');
end

% =========================================================================
%  Card 32  TVS I-V: V_RWM, V_BR, V_C (chart)
% =========================================================================
function c32(cfg)
Vbr = 30.4; Vc = 42.1; Ipp = 14.3; Rd = (Vc - Vbr)/Ipp;
I = logspace(-8, log10(20), 400); V = zeros(size(I));
for k = 1:numel(I)
    if I(k) < 1e-3, V(k) = Vbr + 0.6*log10(I(k)/1e-3)*1.2; else, V(k) = Vbr + Rd*(I(k) - 1e-3); end
end
[f, ax] = newFig(1, 1.5);
semilogy(ax(1), V, I, 'Color', C('dark')); set(ax(1), 'YScale', 'log'); hold(ax(1), 'on');
xlabel(ax(1), 'voltage across the TVS (V)'); ylabel(ax(1), 'current (A)'); xlim(ax(1), [20 46]); ylim(ax(1), [1e-8 50]);
xline(ax(1), 26, '--', 'Color', C('green')); xline(ax(1), Vbr, '--', 'Color', C('orange')); xline(ax(1), Vc, '--', 'Color', C('red'));
text(ax(1), 26.2, 1e-2, 'V_{RWM} 26 V', 'Color', C('green'), 'FontSize', 8);
text(ax(1), Vbr + 0.2, 1e-6, 'V_{BR} ≈ 30 V @ 1 mA', 'Color', C('orange'), 'FontSize', 8);
text(ax(1), Vc - 0.2, 1e-3, 'V_C 42.1 V @ 14.3 A', 'Color', C('red'), 'FontSize', 8, 'HorizontalAlignment', 'right');
mark(ax(1), 26, 1e-6, 'leakage < 1 µA at V_{RWM}', 0.05, -0.05, C('green'));
mark(ax(1), Vc, Ipp, 'peak pulse current I_{PP}', -0.1, 0.02, C('red'));
ttl(f, 'Card 32  SMBJ26A: the protected circuit must survive V_C, not V_{BR}');
chartFooter(f); exportFig(f, cfg, 'pc_32');
end

% =========================================================================
%  Card 33  ESD diode at the connector vs next to the IC
% =========================================================================
function c33(cfg)
res = cell(1, 2);
for k = 1:2
    m = newModel(sprintf('pc_33_esd_placement_%d', k));
    add(m, 'Vg', lib('CV')); tg = linspace(0, 200e-9, 4001)';
    drive(m, 'gun', 'Vg:R1', [tg 8000*exp(-tg/(330*150e-12)).*min(tg/0.8e-9, 1)], 'V');
    add(m, 'Resd', lib('R'), 'R', '330');
    add(m, 'Lesd', lib('L'), 'l', '50e-9', 'l_unit', 'H');
    w(m, 'Vg:L1', 'Resd:L1'); w(m, 'Resd:R1', 'Lesd:L1'); w(m, 'Vg:R2', 'GND:L1');
    add(m, 'Ltr', lib('L'), 'l', '10e-9', 'l_unit', 'H');
    add(m, 'Dic1', lib('D'), 'Vf', '5', 'Ron', '3', 'Goff', '1e-9'); add(m, 'Dic2', lib('D'), 'Vf', '0.7', 'Ron', '3', 'Goff', '1e-9');
    add(m, 'Dt1', lib('D'), 'Vf', '7', 'Ron', '0.4', 'Goff', '1e-9'); add(m, 'Dt2', lib('D'), 'Vf', '7', 'Ron', '0.4', 'Goff', '1e-9');
    add(m, 'Lvia', lib('L'), 'l', '0.5e-9', 'l_unit', 'H');
    w(m, 'Lesd:R1', 'Ltr:L1'); w(m, 'Dic1:L1', 'Ltr:R1'); w(m, 'GND:L1', 'Dic2:L1'); w(m, 'Dic2:R1', 'Ltr:R1');
    if k == 1, nd = 'Ltr:L1'; else, nd = 'Ltr:R1'; end
    w(m, nd, 'Dt1:L1'); w(m, 'Dt1:R1', 'Lvia:L1'); w(m, 'Lvia:L1', 'Dt2:L1'); w(m, 'Dt2:R1', nd); w(m, 'Lvia:R1', 'GND:L1');
    vMeas(m, 'vic', 'Ltr:R1', 'GND:L1'); iMeas(m, 'iic', 'Dic1:R1', 'GND:L1');
    setSim(m, 200e-9, 'MaxStep', '5e-11');
    o = sim(m); res{k} = struct('v', sig(o, 'vic'), 'i', sig(o, 'iic'));
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
ns = 1e9; [f, ax] = newFig(2, [1 1]); col = {C('green'), C('red')};
for k = 1:2
    plot(ax(1), res{k}.v.t*ns, res{k}.v.y, 'Color', col{k}); plot(ax(2), res{k}.i.t*ns, res{k}.i.y, 'Color', col{k});
    [pk, i] = max(res{k}.v.y); mark(ax(1), res{k}.v.t(i)*ns, pk, sprintf('%.1f V peak at the IC pin', pk), 0.05, 0.02 - 0.15*(k-1), col{k});
    fprintf('case %d: V_ic %.1f V, I_ic %.2f A\n', k, pk, max(res{k}.i.y));
end
ylim(ax(1), [0 30]); ylabel(ax(1), 'IC pin voltage (V)'); legend(ax(1), {'TVS at the connector (10 nH trace now protects the IC)', 'TVS next to the IC'}, 'Location', 'northeast', 'Box', 'off');
ylabel(ax(2), 'current into IC clamp (A)'); xlabel(ax(2), 'time (ns)');
ttl(f, 'Card 33  8 kV contact discharge (150 pF / 330 Ω): where the ESD diode sits matters');
footer(f, 'pc_33_esd_placement_1'); exportFig(f, cfg, 'pc_33');
end

% =========================================================================
%  Card 34  Schottky vs ideal-diode controller vs a plain always-on FET
% =========================================================================
function c34(cfg)
P = [0.3 0.03; 0.001 0.005]; res = cell(1, 3);
t = [0 5e-3 5.05e-3 7e-3 7.05e-3 0.02]'; u = [12 12 0 0 12 12]';
for k = 1:3
    m = newModel(sprintf('pc_34_ideal_diode_%d', k));
    add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1'); drive(m, 'vs', 'Vs:R1', [t u], 'V');
    add(m, 'Rsrc', lib('R'), 'R', '0.02'); w(m, 'Vs:L1', 'Rsrc:L1');
    if k < 3
        add(m, 'D', lib('D'), 'Vf', num2str(P(k, 1)), 'Ron', num2str(P(k, 2)), 'Goff', '1e-9');
    else
        add(m, 'D', lib('R'), 'R', '0.005');
    end
    iMeas(m, 'i', 'Rsrc:R1', 'D:L1');
    capIC(m, 'Co', 470e-6, 11.7); add(m, 'RL', lib('R'), 'R', '2.4');
    w(m, 'D:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1'); w(m, 'D:R1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
    vMeas(m, 'v', 'Co:L1', 'GND:L1'); setSim(m, 0.012, 'MaxStep', '5e-6');
    o = sim(m); res{k} = struct('v', sig(o, 'v'), 'i', sig(o, 'i'));
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
ms = 1e3; [f, ax] = newFig(2, [1 1]); col = {C('orange'), C('green'), C('red')};
for k = 1:3
    plot(ax(1), res{k}.v.t*ms, res{k}.v.y, 'Color', col{k}); plot(ax(2), res{k}.i.t*ms, res{k}.i.y, 'Color', col{k});
end
ylabel(ax(1), 'V_{OUT} (V)'); xlim(ax(1), [3 10]); ylim(ax(1), [0 13]);
legend(ax(1), {'Schottky (0.45 V at 5 A: 2.3 W)', 'ideal-diode controller (25 mV: 0.13 W)', 'plain FET, always on'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(1), 6.5, interp1(res{3}.v.t, res{3}.v.y, 6.5e-3), 'no blocking: the 470 µF is dumped back into the dip', 0.05, 0.25, C('red'));
ylabel(ax(2), 'input current (A)'); xlabel(ax(2), 'time (ms)'); xlim(ax(2), [3 10]);
mn = min(res{3}.i.y); mark(ax(2), res{3}.i.t(find(res{3}.i.y == mn, 1))*ms, mn, sprintf('%.0f A reverse', mn), 0.05, 0.1, C('red'));
ttl(f, 'Card 34  12 V input dips to 0 for 2 ms with 5 A load: an ideal diode = low loss AND blocking');
footer(f, 'pc_34_ideal_diode_2'); exportFig(f, cfg, 'pc_34');
end

% =========================================================================
%  Card 35  Zener + SCR crowbar blowing the fuse
% =========================================================================
function c35(cfg)
m = newModel('pc_35_crowbar');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 5; 2e-3 5; 2.5e-3 9; 0.02 9], 'V');
add(m, 'Rsrc', lib('R'), 'R', '0.1'); w(m, 'Vs:L1', 'Rsrc:L1');
add(m, 'Fuse', lib('SW'), 'R_closed', '0.05', 'G_open', '1e-9');
iMeas(m, 'i', 'Rsrc:R1', 'Fuse:L1');
add(m, 'SCR', lib('SW'), 'R_closed', '0.02', 'G_open', '1e-9');
w(m, 'Fuse:R2', 'SCR:L1'); w(m, 'SCR:R2', 'GND:L1');
add(m, 'RL', lib('R'), 'R', '5'); w(m, 'Fuse:R2', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vMeas(m, 'v', 'Fuse:R2', 'GND:L1');
% SCR fires when rail > 6.2 V + 0.7 V and latches (relay never releases); small lag breaks the loop
add(m, 'Fire', 'simulink/Discontinuities/Relay', 'OnSwitchValue', '6.9', 'OffSwitchValue', '-100', 'OnOutputValue', '1', 'OffOutputValue', '0');
add(m, 'Lag', 'simulink/Continuous/Transfer Fcn', 'Numerator', '1', 'Denominator', '[2e-6 1]');
add_line(m, 'PS2S_v/1', 'Fire/1'); add_line(m, 'Fire/1', 'Lag/1');
add(m, 'S2PS_scr', 'nesl_utility/Simulink-PS Converter', 'Unit', '1'); add_line(m, 'Lag/1', 'S2PS_scr/1'); w(m, 'S2PS_scr:R1', 'SCR:R1');
% fuse: opens when its i²t reaches 5 A²s
add(m, 'Sq', 'simulink/Math Operations/Product'); add_line(m, 'PS2S_i/1', 'Sq/1'); add_line(m, 'PS2S_i/1', 'Sq/2');
add(m, 'I2t', 'simulink/Continuous/Integrator', 'InitialCondition', '0'); add_line(m, 'Sq/1', 'I2t/1');
add(m, 'Blow', 'simulink/Discontinuities/Relay', 'OnSwitchValue', '5', 'OffSwitchValue', '-1', 'OnOutputValue', '0', 'OffOutputValue', '1');
add_line(m, 'I2t/1', 'Blow/1'); logSig(m, 'i2t', 'I2t/1');
add(m, 'S2PS_f', 'nesl_utility/Simulink-PS Converter', 'Unit', '1'); add_line(m, 'Blow/1', 'S2PS_f/1'); w(m, 'S2PS_f:R1', 'Fuse:R1');
setSim(m, 0.02, 'MaxStep', '2e-6');
o = sim(m); v = sig(o, 'v'); i = sig(o, 'i');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ms = 1e3; [f, ax] = newFig(2, [1 1]);
plot(ax(1), v.t*ms, v.y, 'Color', C('blue')); ylabel(ax(1), 'rail (V)'); ylim(ax(1), [-0.5 9.5]);
yline(ax(1), 6.9, '--', 'fire point 6.2 V + 0.7 V', 'Color', C('gray'));
[vm, j] = max(v.y); mark(ax(1), v.t(j)*ms, vm, sprintf('rail stops at %.1f V, then is shorted', vm), 0.05, 0.05, C('blue'));
plot(ax(2), i.t*ms, i.y, 'Color', C('red')); ylabel(ax(2), 'supply current (A)'); xlabel(ax(2), 'time (ms)');
[im, j] = max(i.y); mark(ax(2), i.t(j)*ms, im, sprintf('%.0f A through the SCR until the fuse opens', im), 0.05, -0.1, C('red'));
fprintf('peak %.1f A, fuse opened at %.2f ms\n', im, i.t(find(i.t > i.t(j) & abs(i.y) < 0.5, 1))*ms);
ttl(f, 'Card 35  5 V rail fails to 9 V: crowbar fires at 6.9 V and the fuse clears the fault');
footer(f, m); exportFig(f, cfg, 'pc_35');
end

% =========================================================================
%  Card 36  PTC resettable fuse trip vs eFuse (electro-thermal ODE)
% =========================================================================
function c36(cfg)
Ta = 25; Cth = 0.04; th = 120; R0 = 0.15; Rx = 1.0; V = 12;
Rp = @(T) R0*(1 + 1e4./(1 + exp(-(T - 125)/3)));
rhs = @(t, T) ((V/(Rx + Rp(T)))^2*Rp(T) - (T - Ta)/th)/Cth;
[t, T] = ode15s(rhs, [0 3], Ta, odeset('MaxStep', 1e-3)); I = V./(Rx + Rp(T));
[f, ax] = newFig(2, [1.2 1]);
semilogy(ax(1), t*1e3, I, 'Color', C('orange')); hold(ax(1), 'on'); set(ax(1), 'YScale', 'log');
te = linspace(0, 3, 3000); Ie = 10.4*(te < 2e-6) + 1e-4*(te >= 2e-6);
semilogy(ax(1), [0 0.002 0.002 3000], [10.4 10.4 1e-4 1e-4], 'Color', C('blue'));
ylabel(ax(1), 'current (A)'); ylim(ax(1), [2e-5 30]); xlim(ax(1), [-60 3000]);
legend(ax(1), {'PTC 1.1 A hold', 'eFuse (2 A limit, trips in µs, then off)'}, 'Location', 'north', 'Box', 'off');
k = find(I < 1, 1); mark(ax(1), t(k)*1e3, I(k), sprintf('PTC trips after %.0f ms', t(k)*1e3), 0.05, 0.1, C('orange'));
mark(ax(1), 2500, I(end), sprintf('then leaks %.0f mA to stay hot', I(end)*1e3), -0.05, 0.12, C('orange'));
plot(ax(2), t*1e3, T, 'Color', C('red')); ylabel(ax(2), 'PTC temperature (°C)'); xlabel(ax(2), 'time after the short (ms)'); xlim(ax(2), [0 3000]);
ttl(f, 'Card 36  12 V short through 1 Ω wiring: polymer PTC self-heats and trips slowly');
subtitle(f.UserData, 'C_{th}·dT/dt = I²R(T) − (T − T_A)/θ, PTC switching near 125 °C (MATLAB)', 'FontSize', 7, 'Color', C('gray'));
exportFig(f, cfg, 'pc_36');
end

% =========================================================================
%  Card 38  MOV ageing (chart)
% =========================================================================
function c38(cfg)
a = 30; V1 = [430 400 360]; nm = {'new (V_{1mA} 430 V)', 'after many surges (400 V)', 'worn out (360 V)'};
V = linspace(250, 800, 400); [f, ax] = newFig(2, [1.2 1]); col = {C('green'), C('orange'), C('red')};
for k = 1:3, semilogy(ax(1), V, 1e-3*(V/V1(k)).^a, 'Color', col{k}); hold(ax(1), 'on'); end
set(ax(1), 'YScale', 'log'); ylim(ax(1), [1e-7 1e3]); xline(ax(1), 325, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(1), 328, 1e2, 'mains peak 325 V', 'Color', C('gray'), 'FontSize', 8);
ylabel(ax(1), 'current (A)'); xlabel(ax(1), 'voltage (V)'); legend(ax(1), nm, 'Location', 'southeast', 'Box', 'off');
for k = 1:3, I = 1e-3*(325/V1(k))^a; fprintf('%s: leakage at 325 V %.2g A, P %.2g W\n', nm{k}, I, I*325*0.6); end
n = 0:200; Vn = 430 - 70*(1 - exp(-n/80)); Il = 1e-3*(325./Vn).^a; Pl = Il*325*0.64;
semilogy(ax(2), n, Pl, 'Color', C('red')); set(ax(2), 'YScale', 'log');
ylabel(ax(2), 'standby heat (W)'); xlabel(ax(2), 'number of large surges absorbed');
mark(ax(2), 180, Pl(end), 'leakage heat grows → thermal runaway', -0.05, -0.15, C('red'));
ttl(f, 'Card 38  S14K275 varistor: every big surge lowers V_{1mA} and raises the leakage at mains peak');
chartFooter(f); exportFig(f, cfg, 'pc_38');
end

% =========================================================================
%  Batch 2 helpers: LDO loop models
% =========================================================================
function m = ldoCI(name, Cout, esr, tL, iL, Tstop)
% PMOS-LDO small/large-signal model: pass device = controlled current source driven by a two-pole
% error amp (100 A/V, poles 20 kHz and 300 kHz, limited 0..2 A); 10 uF-class output cap with ESR;
% load = controlled current sink; V_OUT = 1.25 V * (1 + R1/R2) = 3.3 V.
m = newModel(name);
add(m, 'VIN', lib('V'), 'v0', '5'); w(m, 'VIN:R1', 'GND:L1');
add(m, 'Pass', lib('CI')); w(m, 'VIN:L1', 'Pass:R2');
add(m, 'Co', lib('C'), 'c', num2str(Cout), 'c_unit', 'F', 'r', num2str(esr), 'r_unit', 'Ohm', ...
    'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3');
w(m, 'Pass:L1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1');
add(m, 'Load', lib('CI')); w(m, 'Pass:L1', 'Load:R2'); w(m, 'Load:L1', 'GND:L1');
drive(m, 'iload', 'Load:R1', [tL(:) iL(:)], 'A');
vMeas(m, 'vo', 'Co:L1', 'GND:L1');
add(m, 'Beta', 'simulink/Math Operations/Gain', 'Gain', num2str(1.25/3.3));
add(m, 'Vref', 'simulink/Sources/Constant', 'Value', '1.25');
add(m, 'Err', 'simulink/Math Operations/Sum', 'Inputs', '+-');
add(m, 'EA', 'simulink/Continuous/Transfer Fcn', 'Numerator', '100', ...
    'Denominator', sprintf('conv([%g 1],[%g 1])', 1/(2*pi*20e3), 1/(2*pi*300e3)));
add(m, 'Lim', 'simulink/Discontinuities/Saturation', 'UpperLimit', '2', 'LowerLimit', '0');
add(m, 'S2PS_pass', 'nesl_utility/Simulink-PS Converter', 'Unit', 'A');
add_line(m, 'PS2S_vo/1', 'Beta/1'); add_line(m, 'Vref/1', 'Err/1'); add_line(m, 'Beta/1', 'Err/2');
add_line(m, 'Err/1', 'EA/1'); add_line(m, 'EA/1', 'Lim/1'); add_line(m, 'Lim/1', 'S2PS_pass/1');
w(m, 'S2PS_pass:R1', 'Pass:R1');
logSig(m, 'ipass', 'Lim/1');
setSim(m, Tstop, 'MaxStep', '2e-8');
end

function vrLoop(m, passName, outNode, vset, Rmin, Ki)
% Pass element = variable resistor whose conductance is an integrator of the error
% (ideal high-gain error amp); conductance clamped to 1/Rmin (=> dropout I*Rmin).
vMeas(m, 'vo', outNode, 'GND:L1');
add(m, 'Ref', 'simulink/Sources/Constant', 'Value', num2str(vset));
add(m, 'Err', 'simulink/Math Operations/Sum', 'Inputs', '+-');
add(m, 'Int', 'simulink/Continuous/Integrator', 'InitialCondition', '1e-6', 'LimitOutput', 'on', ...
    'UpperSaturationLimit', num2str(1/Rmin), 'LowerSaturationLimit', '1e-6');
add(m, 'Ki', 'simulink/Math Operations/Gain', 'Gain', num2str(Ki));
add(m, 'Inv', 'simulink/Math Operations/Math Function', 'Operator', 'reciprocal');
add(m, 'S2PS_R', 'nesl_utility/Simulink-PS Converter', 'Unit', 'Ohm');
add_line(m, 'Ref/1', 'Err/1'); add_line(m, 'PS2S_vo/1', 'Err/2'); add_line(m, 'Err/1', 'Ki/1');
add_line(m, 'Ki/1', 'Int/1'); add_line(m, 'Int/1', 'Inv/1'); add_line(m, 'Inv/1', 'S2PS_R/1');
w(m, 'S2PS_R:R1', [passName ':L1']);
end

% =========================================================================
%  Card 42  Why V_CE(sat) < V_BE (Ebers-Moll, chart)
% =========================================================================
function c42(cfg)
VT = 0.02585; Is = 1e-14; bF = 100; bR = 0.3; aR = bR/(1 + bR);
IB = logspace(-5.3, -2.3, 400); Imax = (12 - 0.1)/1e3;
IC = min(bF*IB, Imax); sat = bF*IB > Imax;
VCE = 12 - IC*1e3; VBE = VT*log((IC + IB)/Is);
x = IC./(IB*bF); xs = x(sat);
VCE(sat) = VT*log((1/aR + IC(sat)./(IB(sat)*bR))./(1 - xs));
VBC = VBE - VCE;
[f, ax] = newFig(2, [1 1]);
semilogx(ax(1), IB*1e3, VBE, 'Color', C('blue')); hold(ax(1), 'on');
semilogx(ax(1), IB*1e3, VBC, 'Color', C('orange')); set(ax(1), 'XScale', 'log');
semilogx(ax(1), IB*1e3, min(VCE, 1), 'Color', C('red'));
ylim(ax(1), [-1 1]); ylabel(ax(1), 'V'); legend(ax(1), {'V_{BE}', 'V_{BC}', 'V_{CE} (clipped at 1 V)'}, 'Location', 'southeast', 'Box', 'off');
k = find(IB > 0.9e-3, 1);
mark(ax(1), IB(k)*1e3, VCE(k), sprintf('I_B = 0.9 mA: V_{CE} = %.2f − %.2f = %.2f V', VBE(k), VBC(k), VCE(k)), -0.05, -0.3, C('red'));
semilogx(ax(2), IB*1e3, VCE, 'Color', C('red')); set(ax(2), 'XScale', 'log');
ylabel(ax(2), 'V_{CE} (V)'); xlabel(ax(2), 'base current I_B (mA), R_C = 1 kΩ from 12 V');
i0 = find(sat, 1); xline(ax(2), IB(i0)*1e3, '--', 'Color', C('gray'));
text(ax(2), IB(i0)*1e3*1.15, 8, 'saturation starts (β·I_B = 11.9 mA)', 'Color', C('gray'), 'FontSize', 8);
ttl(f, 'Card 42  Saturated NPN: both junctions forward biased, so V_{CE} is their small difference');
chartFooter(f); exportFig(f, cfg, 'pc_42');
end

% =========================================================================
%  Card 52  N vs P channel R_DS(on) (chart)
% =========================================================================
function c52(cfg)
A = logspace(-0.5, 1.5, 100); kn = 10; kp = 2.5*kn;
[f, ax] = newFig(2, [1 1]);
loglog(ax(1), A, kn./A, 'Color', C('blue')); hold(ax(1), 'on'); loglog(ax(1), A, kp./A, 'Color', C('red'));
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlabel(ax(1), 'die area (mm²)'); ylabel(ax(1), 'R_{DS(on)} (mΩ)');
legend(ax(1), {'N-channel (electrons, µ_n)', 'P-channel (holes, µ_p ≈ µ_n/2.5)'}, 'Location', 'southwest', 'Box', 'off');
yline(ax(1), 10, '--', '10 mΩ target', 'Color', C('gray'), 'HandleVisibility', 'off');
mark(ax(1), 1, 10, 'N: 1 mm²', 0.05, -0.2, C('blue')); mark(ax(1), 2.5, 10, 'P: 2.5 mm²', 0.05, 0.2, C('red'));
R = linspace(3, 30, 100); qn = 12*10./R; qp = 2.5*qn;
plot(ax(2), R, qn, 'Color', C('blue')); plot(ax(2), R, qp, 'Color', C('red'));
xlabel(ax(2), 'R_{DS(on)} (mΩ), same voltage class'); ylabel(ax(2), 'gate charge Q_g (nC)');
mark(ax(2), 10, 30, 'same R_{DS(on)}: P-ch ≈ 2.5× Q_g → slower, more driver loss', 0.05, 0.1, C('red'));
ttl(f, 'Card 52  Electron mobility ≈ 2.5× hole mobility: a P-channel needs ~2.5× the silicon');
chartFooter(f); exportFig(f, cfg, 'pc_52');
end

% =========================================================================
%  Card 57  Darlington: saturation voltage and turn-off (chart)
% =========================================================================
function c57(cfg)
I = linspace(0.01, 3, 200);
v1 = 0.05 + 0.12*I; vd = 0.7 + 0.03*log(I/0.01) + 0.08*I + 0.1;
[f, ax] = newFig(2, [1 1]);
plot(ax(1), I, v1, 'Color', C('blue')); plot(ax(1), I, vd, 'Color', C('red'));
ylabel(ax(1), 'V_{CE(on)} (V)'); xlabel(ax(1), 'collector current (A)');
legend(ax(1), {'single BJT, forced β = 10', 'Darlington (V_{CE(sat)1} + V_{BE2})'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 1, interp1(I, vd, 1), sprintf('1 A: %.2f V → %.2f W', interp1(I, vd, 1), interp1(I, vd, 1)), 0.05, 0.1, C('red'));
mark(ax(1), 1, interp1(I, v1, 1), sprintf('1 A: %.2f W', interp1(I, v1, 1)), 0.05, -0.15, C('blue'));
t = linspace(-0.5, 6, 1000);
tail = @(ts, tf) (t < ts) + (t >= ts).*exp(-(t - ts)/tf);
plot(ax(2), t, tail(0.3, 0.1).*(t >= 0) + (t < 0), 'Color', C('blue'));
plot(ax(2), t, tail(2.0, 0.8).*(t >= 0) + (t < 0), 'Color', C('red'));
plot(ax(2), t, tail(0.8, 0.3).*(t >= 0) + (t < 0), '--', 'Color', C('orange'));
ylabel(ax(2), 'I_C / I_C(on)'); xlabel(ax(2), 'time after base drive removed (µs)'); ylim(ax(2), [-0.05 1.1]);
legend(ax(2), {'single BJT', 'Darlington: Q2 base charge has no exit', 'Darlington + B-E resistor on Q2'}, 'Location', 'northeast', 'Box', 'off');
ttl(f, 'Card 57  Darlington: huge β, but ~0.9 V on-voltage and slow turn-off (typical)');
chartFooter(f); exportFig(f, cfg, 'pc_57');
end

% =========================================================================
%  Card 66  Phase reversal (behavioural chart)
% =========================================================================
function c66(cfg)
t = linspace(0, 3e-3, 3000); vin = 3 + 3*sin(2*pi*1000*t - pi/2);
cm = 3.5; vold = min(vin, 4.9); vold(vin > cm) = 0.05;
vrr = min(max(vin, 0.02), 4.98);
[f, ax] = newFig(1, 1.5); ms = 1e3;
plot(ax(1), t*ms, vin, ':', 'Color', C('gray')); plot(ax(1), t*ms, vrr, 'Color', C('green')); plot(ax(1), t*ms, vold, 'Color', C('red'));
yline(ax(1), cm, '--', 'top of input CM range (V_{CC} − 1.5 V)', 'Color', C('orange'), 'HandleVisibility', 'off');
ylabel(ax(1), 'V'); xlabel(ax(1), 'time (ms)'); ylim(ax(1), [-0.3 6.5]);
legend(ax(1), {'input 0→6 V', 'rail-to-rail op-amp: clips at 5 V', 'old op-amp: output flips to 0 V'}, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');
k = find(vin > cm, 1); mark(ax(1), t(k + 30)*ms, 0.05, 'phase reversal: output jumps to the opposite rail', 0.05, 0.2, C('red'));
ttl(f, 'Card 66  5 V follower driven above its common-mode range');
subtitle(f.UserData, 'behavioural MATLAB plot of the effect described on the card', 'FontSize', 7, 'Color', C('gray'));
exportFig(f, cfg, 'pc_66');
end

% =========================================================================
%  Card 76  Op-amp vs comparator response (behavioural chart)
% =========================================================================
function c76(cfg)
t = linspace(0, 20e-6, 20001); vin = 2.5 + 0.01*(2*(mod(t, 10e-6) < 5e-6) - 1);
cmpo = zeros(size(t)); opo = zeros(size(t)); 
for k = 2:numel(t)
    tgt = 5*(vin(k - 50*(k > 50)) > 2.5);
    cmpo(k) = cmpo(k-1) + sign(tgt - cmpo(k-1))*min(abs(tgt - cmpo(k-1)), 5/10e-9*(t(2) - t(1)));
end
% op-amp: after each input edge it needs trec to leave saturation, then slews at sr
sr = 2e6; trec = 1.5e-6; dt = t(2) - t(1); tedge = -1; tgt0 = 0; opo(1) = 0;
for k = 2:numel(t)
    tgt = 5*(vin(k) > 2.5);
    if tgt ~= tgt0, tedge = t(k); tgt0 = tgt; end
    if t(k) - tedge >= trec || tedge < 0
        opo(k) = opo(k-1) + sign(tgt - opo(k-1))*min(abs(tgt - opo(k-1)), sr*dt);
    else
        opo(k) = opo(k-1);
    end
end
[f, ax] = newFig(2, [0.6 1]); us = 1e6;
plot(ax(1), t*us, (vin - 2.5)*1e3, 'Color', C('gray')); ylabel(ax(1), 'V_{IN} − V_{REF} (mV)'); ylim(ax(1), [-15 15]);
plot(ax(2), t*us, cmpo, 'Color', C('green')); plot(ax(2), t*us, opo, 'Color', C('red'));
ylabel(ax(2), 'output (V)'); xlabel(ax(2), 'time (µs)'); ylim(ax(2), [-0.3 5.5]);
legend(ax(2), {'comparator (50 ns delay)', 'GP op-amp open loop'}, 'Location', 'east', 'Box', 'off');
mark(ax(2), 6.5, 5, '1.5 µs stuck in saturation', 0.05, -0.25, C('red'));
mark(ax(2), 18, interp1(t*1e6, opo, 18), 'then slews at 2 V/µs', -0.4, -0.1, C('red'));
ttl(f, 'Card 76  ±10 mV overdrive around 2.5 V: comparator vs op-amp used as a comparator');
subtitle(f.UserData, 'behavioural MATLAB plot (typical 1 MHz op-amp: 1.5 µs overload recovery, 2 V/µs; comparator 50 ns)', 'FontSize', 7, 'Color', C('gray'));
exportFig(f, cfg, 'pc_76');
end

% =========================================================================
%  Card 81  LDO regulation and dropout (Simscape)
% =========================================================================
function c81(cfg)
m = newModel('pc_81_ldo_internal');
add(m, 'VIN', lib('CV')); w(m, 'VIN:R2', 'GND:L1');
drive(m, 'vin', 'VIN:R1', [0 0; 6e-3 6; 8e-3 6; 9e-3 4.5; 12e-3 4.5], 'V');
add(m, 'Pass', lib('VR')); w(m, 'VIN:L1', 'Pass:L2');
capIC(m, 'Co', 10e-6, 0); add(m, 'RL', lib('R'), 'R', '33');
w(m, 'Pass:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1'); w(m, 'Pass:R1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vrLoop(m, 'Pass', 'Co:L1', 3.3, 2, 2e3);
vMeas(m, 'vi', 'VIN:L1', 'GND:L1');
setSim(m, 12e-3, 'MaxStep', '2e-6');
o = sim(m); vi = sig(o, 'vi'); vo = sig(o, 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ms = 1e3; P = (vi.y - interp1(vo.t, vo.y, vi.t)).*interp1(vo.t, vo.y, vi.t)/33;
[f, ax] = newFig(2, [1.2 0.8]);
plot(ax(1), vi.t*ms, vi.y, 'Color', C('gray')); plot(ax(1), vo.t*ms, vo.y, 'Color', C('blue'));
ylabel(ax(1), 'V'); legend(ax(1), {'V_{IN}', 'V_{OUT}'}, 'Location', 'southeast', 'Box', 'off'); ylim(ax(1), [0 6.5]);
k = find(vo.y > 3.25, 1);
mark(ax(1), vo.t(k)*ms, vo.y(k), sprintf('regulation starts at V_{IN} ≈ %.2f V (dropout %.0f mV at 100 mA)', ...
    interp1(vi.t, vi.y, vo.t(k)), 1e3*(interp1(vi.t, vi.y, vo.t(k)) - 3.3)), -0.3, 0.2, C('blue'));
mark(ax(1), 2.5, interp1(vo.t, vo.y, 2.5e-3), 'dropout: V_{OUT} follows V_{IN} − I·R_{DS(on)}', 0.03, 0.2, C('dark'));
plot(ax(2), vi.t*ms, P*1e3, 'Color', C('red')); ylabel(ax(2), 'pass-element heat (mW)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 7, interp1(vi.t, P, 7e-3)*1e3, 'P = (V_{IN} − V_{OUT})·I_{OUT}', -0.2, -0.15, C('red'));
ttl(f, 'Card 81  LDO (V_{REF} 1.2 V, divider ×2.75 → 3.3 V, 100 mA): V_{IN} ramps 0 → 6 V, then steps to 4.5 V');
footer(f, m); exportFig(f, cfg, 'pc_81');
end

% =========================================================================
%  Card 82  Dropout of the four pass-element types (chart)
% =========================================================================
function c82(cfg)
Vin = linspace(2.5, 6, 500); Io = 0.5;
Vdo = [2.0 0.4 0.5*0.5 0.08]; nm = {'NPN Darlington (78xx)', 'PNP', 'PMOS (0.5 Ω)', 'NMOS + bias rail'};
col = {C('gray'), C('orange'), C('blue'), C('green')};
[f, ax] = newFig(2, [1.1 0.9]);
for k = 1:4
    vo = 3.3 - 0.03*log(1 + exp((3.3 - (Vin - Vdo(k)))/0.03));
    plot(ax(1), Vin, vo, 'Color', col{k});
end
ylabel(ax(1), 'V_{OUT} (V)'); xlabel(ax(1), 'V_{IN} (V), 3.3 V output at 0.5 A'); ylim(ax(1), [1 3.5]);
legend(ax(1), nm, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 5.3, 3.3, 'NPN Darlington needs V_{IN} > 5.3 V', -0.3, -0.25, C('gray'));
I = linspace(0, 1, 100);
plot(ax(2), I, 2.0 + 0*I, 'Color', col{1}); plot(ax(2), I, 0.15 + 0.3*I, 'Color', col{2});
plot(ax(2), I, 0.5*I, 'Color', col{3}); plot(ax(2), I, 0.16*I, 'Color', col{4});
ylabel(ax(2), 'dropout (V)'); xlabel(ax(2), 'output current (A)'); ylim(ax(2), [0 2.2]);
mark(ax(2), 0.8, 0.4, 'MOS: V_{DO} = I·R_{DS(on)}, scales with current', 0.05, 0.15, C('blue'));
ttl(f, 'Card 82  Dropout voltage by pass element (typical values)');
chartFooter(f); exportFig(f, cfg, 'pc_82');
end

% =========================================================================
%  Card 84  PNP LDO ground current near dropout (chart)
% =========================================================================
function c84(cfg)
Vin = linspace(3.32, 6, 500); Vce = max(Vin - 3.3, 1e-3);
beta = 10 + 90*(1 - exp(-Vce/0.08)); IQ = 0.5e-3;
[f, ax] = newFig(2, [1 1]); col = {C('blue'), C('orange'), C('red')}; Il = [0.1 0.3 0.5];
for k = 1:3, plot(ax(1), Vin, (IQ + Il(k)./beta)*1e3, 'Color', col{k}); end
plot(ax(1), Vin, 0.05 + 0*Vin, '--', 'Color', C('green'));
ylabel(ax(1), 'I_{GND} (mA)'); xlabel(ax(1), 'V_{IN} (V), 3.3 V output');
legend(ax(1), {'PNP, 100 mA', 'PNP, 300 mA', 'PNP, 500 mA', 'PMOS LDO (any load)'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 3.34, (IQ + 0.5/interp1(Vin, beta, 3.34))*1e3, 'near dropout β collapses → I_{GND} spikes', 0.08, -0.05, C('red'));
plot(ax(2), Vce, beta, 'Color', C('dark')); xlabel(ax(2), 'V_{CE} of the PNP = V_{IN} − V_{OUT} (V)'); ylabel(ax(2), 'β');
mark(ax(2), 0.03, interp1(Vce, beta, 0.03), 'saturating: β ≈ 10-30', 0.08, -0.1, C('red')); xlim(ax(2), [0 1]);
ttl(f, 'Card 84  I_{GND} = I_Q + I_{OUT}/β: a PNP LDO wastes most current just before it drops out');
chartFooter(f); exportFig(f, cfg, 'pc_84');
end

% =========================================================================
%  Card 86  Phase margin vs ESR (chart from the LDO loop of cards 87/91)
% =========================================================================
function c86(cfg)
fq = logspace(2, 7.3, 2000); s = 1j*2*pi*fq; C0 = 10e-6;
G = 100./((s/(2*pi*20e3) + 1).*(s/(2*pi*300e3) + 1).*(s/(2*pi*2e6) + 1));
L = @(esr) (1.25/3.3)*G.*(esr + 1./(s*C0));
E = [0.002 0.5 5]; col = {C('red'), C('green'), C('orange')};
[f, ax] = newFig(2, [1 1]);
for k = 1:3
    loglog(ax(1), fq, abs(L(E(k))), 'Color', col{k}); hold(ax(1), 'on');
end
set(ax(1), 'XScale', 'log', 'YScale', 'log'); yline(ax(1), 1, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
ylabel(ax(1), '|loop gain|'); xlabel(ax(1), 'frequency (Hz)'); ylim(ax(1), [1e-2 1e5]);
legend(ax(1), {'ESR 2 mΩ (ceramic)', 'ESR 0.5 Ω', 'ESR 5 Ω'}, 'Location', 'southwest', 'Box', 'off');
Es = logspace(-3, 1.3, 200); pm = zeros(size(Es));
for k = 1:numel(Es)
    l = L(Es(k)); i = find(abs(l) < 1, 1); pm(k) = 180 + rad2deg(angle(l(i)));
    if pm(k) > 180, pm(k) = pm(k) - 360; end
end
semilogx(ax(2), Es, pm, 'Color', C('dark')); set(ax(2), 'XScale', 'log'); hold(ax(2), 'on');
yline(ax(2), 45, '--', '45° target', 'Color', C('green')); yline(ax(2), 0, '-', 'unstable below 0°', 'Color', C('red'));
ok = Es(pm > 30); patch(ax(2), [ok(1) ok(end) ok(end) ok(1)], [-60 -60 90 90], C('green'), 'FaceAlpha', 0.08, 'EdgeColor', 'none');
text(ax(2), sqrt(ok(1)*ok(end)), 75, sprintf('stable window %.2g-%.2g Ω', ok(1), ok(end)), 'HorizontalAlignment', 'center', 'Color', C('green'), 'FontSize', 8);
ylabel(ax(2), 'phase margin (°)'); xlabel(ax(2), 'output-capacitor ESR (Ω), C_{OUT} = 10 µF'); ylim(ax(2), [-60 90]);
ttl(f, 'Card 86  Old-style LDO loop: the ESR zero is part of the compensation');
subtitle(f.UserData, 'loop gain β·G_{EA}(s)·(ESR + 1/sC) of the LDO model used in cards 87 and 91 (MATLAB)', 'FontSize', 7, 'Color', C('gray'));
exportFig(f, cfg, 'pc_86');
end

% =========================================================================
%  Card 87  Ceramic cap on an ESR-dependent LDO (Simscape)
% =========================================================================
function c87(cfg)
E = [0.002 0.5]; res = cell(1, 2); tL = [0 0.2e-3 0.201e-3 0.6e-3]; iL = [0.01 0.01 0.1 0.1];
for k = 1:2
    m = ldoCI(sprintf('pc_87_ceramic_esr_%d', k), 10e-6, E(k), tL, iL, 0.6e-3);
    o = sim(m); res{k} = sig(o, 'vo');
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
us = 1e6; [f, ax] = newFig(2, [1 1]);
plot(ax(1), res{1}.t*us, res{1}.y, 'Color', C('red')); ylabel(ax(1), 'V_{OUT} (V)');
legend(ax(1), {'10 µF ceramic alone (ESR 2 mΩ)'}, 'Location', 'northwest', 'Box', 'off'); ylim(ax(1), [3.2 3.42]);
mark(ax(1), 420, max(res{1}.y(res{1}.t > 300e-6)), 'oscillates and grows after the load step (limit cycle)', -0.4, 0.03, C('red'));
plot(ax(2), res{2}.t*us, res{2}.y, 'Color', C('green')); ylabel(ax(2), 'V_{OUT} (V)'); xlabel(ax(2), 'time (µs)');
legend(ax(2), {'same ceramic + 0.5 Ω series resistor'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(2), 202, min(res{2}.y), 'stable: settles after the 10 → 100 mA step', 0.05, 0.1, C('green'));
ylim(ax(2), [min(res{2}.y) - 0.05 max(res{2}.y) + 0.05]);
ttl(f, 'Card 87  LDO that needs ESR, with a ceramic output capacitor');
footer(f, 'pc_87_ceramic_esr_1'); exportFig(f, cfg, 'pc_87');
end

% =========================================================================
%  Card 89  Series resistor sharing LDO heat (Simscape)
% =========================================================================
function c89(cfg)
m = newModel('pc_89_ldo_heat_share');
add(m, 'VIN', lib('V'), 'v0', '12'); w(m, 'VIN:R1', 'GND:L1');
add(m, 'RS', lib('R'), 'R', '15'); add(m, 'Pass', lib('VR'));
iMeas(m, 'i', 'VIN:L1', 'RS:L1'); w(m, 'RS:R1', 'Pass:L2');
capIC(m, 'Co', 10e-6, 3.3); add(m, 'Load', lib('CI'));
w(m, 'Pass:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1'); w(m, 'Pass:R1', 'Load:R2'); w(m, 'Load:L1', 'GND:L1');
drive(m, 'il', 'Load:R1', [0 0; 0.04 0.4; 0.05 0.4; 0.06 0.6; 0.07 0.6], 'A');
vrLoop(m, 'Pass', 'Co:L1', 3.3, 1, 2e3);
vMeas(m, 'vldo', 'RS:R1', 'GND:L1');
setSim(m, 0.07, 'MaxStep', '1e-5');
o = sim(m); vo = sig(o, 'vo'); vl = sig(o, 'vldo'); i = sig(o, 'i');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ms = 1e3; [f, ax] = newFig(2, [1 1]);
plot(ax(1), vl.t*ms, vl.y, 'Color', C('orange')); plot(ax(1), vo.t*ms, vo.y, 'Color', C('blue'));
ylabel(ax(1), 'V'); legend(ax(1), {'LDO input (after 15 Ω)', 'V_{OUT}'}, 'Location', 'northeast', 'Box', 'off'); ylim(ax(1), [0 13]);
mark(ax(1), 62, interp1(vo.t, vo.y, 62e-3), '600 mA: too much — LDO input falls below 3.3 V + V_{DO}, output drops', -0.6, -0.15, C('red'));
iv = interp1(i.t, i.y, vl.t);
plot(ax(2), vl.t*ms, iv.^2*15, 'Color', C('orange')); plot(ax(2), vl.t*ms, (vl.y - interp1(vo.t, vo.y, vl.t)).*iv, 'Color', C('blue'));
ylabel(ax(2), 'heat (W)'); xlabel(ax(2), 'time (ms), load ramps 0 → 0.4 A, then 0.6 A');
legend(ax(2), {'series resistor I²R', 'LDO (V_{IN,LDO} − V_{OUT})·I'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(2), 45, 0.4^2*15, '2.4 W in the resistor', -0.1, 0.12, C('orange'));
ttl(f, 'Card 89  12 V → 15 Ω → 3.3 V LDO: the resistor takes most of the heat (up to the design current)');
footer(f, m); exportFig(f, cfg, 'pc_89');
end

% =========================================================================
%  Card 90  Line and load regulation (chart)
% =========================================================================
function c90(cfg)
Vin = linspace(3.6, 6, 100); I = linspace(0, 0.5, 100);
[f, ax] = newFig(2, [1 1]);
plot(ax(1), Vin, (Vin - 5)*1e-3*1e3 * 1, 'Color', C('blue')); ylabel(ax(1), 'ΔV_{OUT} (mV)'); xlabel(ax(1), 'V_{IN} (V), fixed 100 mA load');
mark(ax(1), 5.5, 0.5, 'line regulation 1 mV/V (60 dB loop gain at DC)', -0.5, 0.1, C('blue'));
plot(ax(2), I*1e3, -I*20, 'Color', C('blue')); plot(ax(2), I*1e3, -I*(20 + 30), 'Color', C('red'));
ylabel(ax(2), 'ΔV_{OUT} (mV)'); xlabel(ax(2), 'I_{OUT} (mA), fixed V_{IN} = 5 V');
legend(ax(2), {'at the regulator pin (20 mV/A)', 'at the load after 30 mΩ of copper'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(2), 400, -400*50e-3, 'the PCB trace adds more than the regulator', -0.3, -0.1, C('red'));
ttl(f, 'Card 90  Line regulation (ΔV_{OUT}/ΔV_{IN}) and load regulation (ΔV_{OUT}/ΔI_{OUT}) of a 3.3 V LDO');
chartFooter(f); exportFig(f, cfg, 'pc_90');
end

% =========================================================================
%  Card 91  LDO load transient (Simscape)
% =========================================================================
function c91(cfg)
P = [10e-6 0.25; 2.2e-6 0.25]; res = cell(1, 2);
tL = [0 50e-6 51e-6 250e-6 251e-6 400e-6]; iL = [0.01 0.01 0.3 0.3 0.01 0.01];
for k = 1:2
    m = ldoCI(sprintf('pc_91_load_step_%d', k), P(k, 1), P(k, 2), tL, iL, 400e-6);
    o = sim(m); res{k} = sig(o, 'vo');
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
us = 1e6; [f, ax] = newFig(2, [0.6 1.2]); cc = {C('blue'), C('red')};
plot(ax(1), tL*us, iL*1e3, 'Color', C('dark')); ylabel(ax(1), 'I_{LOAD} (mA)'); ylim(ax(1), [0 350]);
plot(ax(2), res{1}.t*us, res{1}.y, 'Color', C('blue')); plot(ax(2), res{2}.t*us, res{2}.y, 'Color', C('red'));
ylabel(ax(2), 'V_{OUT} (V)'); xlabel(ax(2), 'time (µs)');
legend(ax(2), {'C_{OUT} 10 µF, ESR 0.25 Ω', 'C_{OUT} 2.2 µF, ESR 0.25 Ω'}, 'Location', 'northeast', 'Box', 'off');
for k = 1:2
    z = res{k}.t > 50e-6 & res{k}.t < 150e-6; [mn, j] = min(res{k}.y(z)); tz = res{k}.t(z);
    mark(ax(2), tz(j)*us, mn, sprintf('−%.0f mV', (3.3 - mn)*1e3), 0.04, -0.05 - 0.1*k, cc{k});
end
mark(ax(2), 51, 3.3 - 0.29*0.25, 'first step = ESR·ΔI = 73 mV', 0.08, 0.2, C('dark'));
ttl(f, 'Card 91  10 → 300 mA load step on the LDO model: ESR jump, then dip until the loop catches up');
footer(f, 'pc_91_load_step_1'); exportFig(f, cfg, 'pc_91');
end

% =========================================================================
%  Card 92  Feed-forward capacitor: output noise (chart)
% =========================================================================
function c92(cfg)
fq = logspace(1, 6, 600); R1 = 165e3; R2 = 100e3; Cff = 10e-9; s = 1j*2*pi*fq;
en = 60e-9*sqrt(1 + 200./fq);            % reference + EA noise, 1/f corner 200 Hz
g0 = 1 + R1/R2 + 0*fq; Z1 = R1./(1 + s*R1*Cff); g1 = abs(1 + Z1/R2);
bw = 1./sqrt(1 + (fq/200e3).^2);         % loop bandwidth roll-off
n0 = en.*g0.*bw; n1 = en.*g1.*bw;
[f, ax] = newFig(2, [1.1 0.9]);
loglog(ax(1), fq, n0*1e9, 'Color', C('red')); hold(ax(1), 'on'); loglog(ax(1), fq, n1*1e9, 'Color', C('green'));
set(ax(1), 'XScale', 'log', 'YScale', 'log'); ylabel(ax(1), 'output noise (nV/√Hz)'); xlabel(ax(1), 'frequency (Hz)');
legend(ax(1), {'no C_{FF}: noise × (1 + R1/R2) = 2.65', 'C_{FF} = 10 nF: noise × 1 above f_z'}, 'Location', 'southwest', 'Box', 'off');
fz = 1/(2*pi*R1*Cff); xline(ax(1), fz, '--', sprintf('f_z = 1/(2πR1C_{FF}) = %.0f Hz', fz), 'Color', C('gray'), 'HandleVisibility', 'off');
c0 = sqrt(cumtrapz(fq, n0.^2))*1e6; c1 = sqrt(cumtrapz(fq, n1.^2))*1e6;
semilogx(ax(2), fq, c0, 'Color', C('red')); hold(ax(2), 'on'); semilogx(ax(2), fq, c1, 'Color', C('green')); set(ax(2), 'XScale', 'log');
ylabel(ax(2), 'integrated noise (µV_{rms})'); xlabel(ax(2), 'upper frequency (Hz), from 10 Hz');
i = find(fq >= 1e5, 1);
mark(ax(2), 1e5, c0(i), sprintf('%.0f µV_{rms}', c0(i)), -0.1, 0.05, C('red')); mark(ax(2), 1e5, c1(i), sprintf('%.0f µV_{rms}', c1(i)), -0.1, -0.15, C('green'));
ttl(f, 'Card 92  3.3 V LDO (V_{REF} 1.25 V, R1 165 k, R2 100 k): C_{FF} bypasses the divider gain for noise');
chartFooter(f); exportFig(f, cfg, 'pc_92');
end

% =========================================================================
%  Card 93  Reverse current when the LDO input is shorted (Simscape)
% =========================================================================
function c93(cfg)
res = cell(1, 2);
for k = 1:2
    m = newModel(sprintf('pc_93_reverse_current_%d', k));
    add(m, 'VIN', lib('V'), 'v0', '5'); w(m, 'VIN:R1', 'GND:L1');
    add(m, 'Rsrc', lib('R'), 'R', '0.1'); w(m, 'VIN:L1', 'Rsrc:L1');
    add(m, 'SW', lib('SW'), 'R_closed', '0.01', 'G_open', '1e-9');
    w(m, 'Rsrc:R1', 'SW:L1'); w(m, 'SW:R2', 'GND:L1');
    drive(m, 'sw', 'SW:R1', [0 0; 50e-6 0; 50.1e-6 1; 3e-3 1], '1');
    add(m, 'Dbody', lib('D'), 'Vf', '0.7', 'Ron', '0.05', 'Goff', '1e-9');
    add(m, 'Co', lib('C'), 'c', '100e-6', 'c_unit', 'F', 'r', '0.02', 'r_unit', 'Ohm', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '3.3');
    add(m, 'RL', lib('R'), 'R', '33');
    iMeas(m, 'ib', 'Co:L1', 'Dbody:L1'); w(m, 'Dbody:R1', 'Rsrc:R1');
    w(m, 'Co:R1', 'GND:L1'); w(m, 'Co:L1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
    if k == 2
        add(m, 'Dsch', lib('D'), 'Vf', '0.3', 'Ron', '0.03', 'Goff', '1e-9');
        iMeas(m, 'is', 'Co:L1', 'Dsch:L1'); w(m, 'Dsch:R1', 'Rsrc:R1');
    end
    vMeas(m, 'vo', 'Co:L1', 'GND:L1');
    setSim(m, 0.4e-3, 'MaxStep', '1e-7');
    o = sim(m); r.ib = sig(o, 'ib'); r.vo = sig(o, 'vo');
    if k == 2, r.is = sig(o, 'is'); end
    res{k} = r;
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
us = 1e6; t0 = 50e-6; [f, ax] = newFig(2, [1 1]);
plot(ax(1), (res{1}.ib.t - t0)*us, res{1}.ib.y, 'Color', C('red'));
plot(ax(1), (res{2}.ib.t - t0)*us, res{2}.ib.y, 'Color', C('orange')); plot(ax(1), (res{2}.is.t - t0)*us, res{2}.is.y, 'Color', C('green'));
xlim(ax(1), [-20 150]); ylabel(ax(1), 'reverse current (A)');
legend(ax(1), {'body diode, no protection', 'body diode, with Schottky', 'external Schottky'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 0, max(res{1}.ib.y), sprintf('%.0f A peak through the pass FET', max(res{1}.ib.y)), 0.05, -0.05, C('red'));
mark(ax(1), 0, max(res{2}.ib.y), sprintf('%.1f A: Schottky takes the surge', max(res{2}.ib.y)), 0.1, 0.05, C('orange'));
plot(ax(2), (res{1}.vo.t - t0)*us, res{1}.vo.y, 'Color', C('red')); plot(ax(2), (res{2}.vo.t - t0)*us, res{2}.vo.y, 'Color', C('green'));
xlim(ax(2), [-20 150]); ylabel(ax(2), 'V_{OUT} (V)'); xlabel(ax(2), 'time after V_{IN} is shorted (µs)');
ttl(f, 'Card 93  5 V input shorted with 100 µF charged to 3.3 V on the output');
footer(f, 'pc_93_reverse_current_1'); exportFig(f, cfg, 'pc_93');
end

% =========================================================================
%  Card 95  Foldback vs constant current limit (chart)
% =========================================================================
function c95(cfg)
Vin = 12; Vo0 = 5; Ilim = 1; Isc = 0.3; RL = logspace(log10(0.01), log10(50), 400);
Vc = min(Vo0, Ilim*RL); Ic = Vc./RL;
Vf = zeros(size(RL)); for k = 1:numel(RL)
    lim = @(v) Isc + (Ilim - Isc)*v/Vo0; v = fzero(@(v) v - min(Vo0, lim(v)*RL(k)), [0 Vo0]); Vf(k) = v; end
If = Vf./RL;
[f, ax] = newFig(2, [1 1]);
plot(ax(1), Ic, Vc, 'Color', C('red')); plot(ax(1), If, Vf, 'Color', C('green'));
xlabel(ax(1), 'output current (A)'); ylabel(ax(1), 'V_{OUT} (V)'); xlim(ax(1), [0 1.2]); ylim(ax(1), [0 5.5]);
legend(ax(1), {'constant current limit 1 A', 'foldback: 1 A at 5 V → 0.3 A at short'}, 'Location', 'southwest', 'Box', 'off');
plot(ax(2), Vc, (Vin - Vc).*Ic, 'Color', C('red')); plot(ax(2), Vf, (Vin - Vf).*If, 'Color', C('green'));
xlabel(ax(2), 'V_{OUT} as the load heads to a short (V)'); ylabel(ax(2), 'pass-element heat (W)'); set(ax(2), 'XDir', 'reverse');
mark(ax(2), 0, Vin*Ilim, '12 W at a short', 0.2, -0.15, C('red')); mark(ax(2), 0, Vin*Isc, '3.6 W at a short', 0.2, -0.15, C('green'));
ttl(f, 'Card 95  12 V → 5 V linear regulator into an overload: foldback keeps the pass device alive');
chartFooter(f); exportFig(f, cfg, 'pc_95');
end

% =========================================================================
%  Card 96  Bandgap: V_BE + PTAT (chart)
% =========================================================================
function c96(cfg)
T = (-40:1:125) + 273.15; k = 1.380649e-23; q = 1.602e-19; VT = k*T/q;
Vbe = 1.2 - (1.2 - 0.65)*T/298.15 - 0.6*VT.*log(T/298.15);    % includes curvature
K = (1.23 - interp1(T, Vbe, 298.15))/(k*298.15/q*log(8));
Vptat = K*VT*log(8); Vref = Vbe + Vptat; Tc = T - 273.15;
[f, ax] = newFig(2, [1.2 0.8]);
plot(ax(1), Tc, Vbe, 'Color', C('blue')); plot(ax(1), Tc, Vptat, 'Color', C('orange')); plot(ax(1), Tc, Vref, 'Color', C('red'));
ylabel(ax(1), 'V'); xlabel(ax(1), 'temperature (°C)'); ylim(ax(1), [0 1.4]);
legend(ax(1), {'V_{BE} (≈ −2 mV/°C)', 'K·(kT/q)·ln 8 (PTAT, +2 mV/°C)', 'sum = V_{REF}'}, 'Location', 'east', 'Box', 'off');
mark(ax(1), 25, interp1(Tc, Vref, 25), sprintf('%.3f V ≈ silicon bandgap', interp1(Tc, Vref, 25)), 0.05, -0.12, C('red'));
plot(ax(2), Tc, (Vref - interp1(Tc, Vref, 25))*1e3, 'Color', C('red'));
ylabel(ax(2), 'ΔV_{REF} (mV)'); xlabel(ax(2), 'temperature (°C)');
mark(ax(2), 25, 0, sprintf('residual drift: %.1f mV over −40…125 °C', 1e3*(max(Vref) - min(Vref))), 0.05, -0.3, C('red'));
ttl(f, 'Card 96  Bandgap: a falling V_{BE} plus a rising PTAT term gives a flat ≈ 1.23 V');
chartFooter(f); exportFig(f, cfg, 'pc_96');
end

% =========================================================================
%  Card 97  Shunt vs series reference under load (Simscape)
% =========================================================================
function c97(cfg)
m = newModel('pc_97_shunt_vs_series');
tL = [0 0 ; 0.03 0.03];
add(m, 'V1', lib('V'), 'v0', '12'); w(m, 'V1:R1', 'GND:L1');
add(m, 'RS', lib('R'), 'R', '390'); iMeas(m, 'i1', 'V1:L1', 'RS:L1');
add(m, 'TL431', lib('D'), 'Vf', '2.5', 'Ron', '0.3', 'Goff', '1e-8');
w(m, 'RS:R1', 'TL431:L1'); w(m, 'TL431:R1', 'GND:L1');
add(m, 'L1', lib('CI')); w(m, 'RS:R1', 'L1:R2'); w(m, 'L1:L1', 'GND:L1'); drive(m, 'il1', 'L1:R1', tL, 'A');
vMeas(m, 'vsh', 'RS:R1', 'GND:L1');
add(m, 'V2', lib('V'), 'v0', '12'); w(m, 'V2:R1', 'GND:L1');
add(m, 'Ref', lib('V'), 'v0', '2.5'); add(m, 'Ro', lib('R'), 'R', '0.1'); add(m, 'RQ', lib('R'), 'R', '240e3');
iMeas(m, 'i2', 'V2:L1', 'RQ:L1'); w(m, 'RQ:R1', 'GND:L1');
add(m, 'L2', lib('CI')); w(m, 'Ref:L1', 'Ro:L1'); w(m, 'Ro:R1', 'L2:R2'); w(m, 'L2:L1', 'GND:L1'); w(m, 'Ref:R1', 'GND:L1');
drive(m, 'il2', 'L2:R1', tL, 'A');
vMeas(m, 'vse', 'Ro:R1', 'GND:L1');
setSim(m, 0.03, 'MaxStep', '1e-5');
o = sim(m); vsh = sig(o, 'vsh'); vse = sig(o, 'vse'); i1 = sig(o, 'i1');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
IL = @(t) t*1e3;   % load current in mA (ramp 1 mA/ms)
[f, ax] = newFig(2, [1 1]);
plot(ax(1), IL(vsh.t), vsh.y, 'Color', C('orange')); plot(ax(1), IL(vse.t), vse.y, 'Color', C('blue'));
ylabel(ax(1), 'V_{REF} (V)'); xlabel(ax(1), 'load current (mA)'); ylim(ax(1), [0 3]);
legend(ax(1), {'shunt TL431 + 390 Ω', 'series reference'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(1), 24.4, 2.5, 'shunt runs out: I_{load} > (12 − 2.5)/390 = 24 mA', -0.55, -0.35, C('orange'));
plot(ax(2), IL(i1.t), i1.y*1e3, 'Color', C('orange')); plot(ax(2), IL(vse.t), IL(vse.t) + 0.05, 'Color', C('blue'));
ylabel(ax(2), 'supply current (mA)'); xlabel(ax(2), 'load current (mA)');
mark(ax(2), 0, i1.y(1)*1e3, sprintf('%.0f mA drawn even at no load', i1.y(1)*1e3), 0.05, -0.1, C('orange'));
mark(ax(2), 10, 10.05, 'series: I_{load} + 50 µA', 0.05, -0.2, C('blue'));
ttl(f, 'Card 97  2.5 V from 12 V: shunt reference vs series reference as the load rises 0 → 30 mA');
footer(f, m); exportFig(f, cfg, 'pc_97');
end

% =========================================================================
%  Card 98  TL431 programmable clamp (Simscape)
% =========================================================================
function c98(cfg)
m = newModel('pc_98_tl431_clamp');
add(m, 'VIN', lib('CV')); w(m, 'VIN:R2', 'GND:L1'); drive(m, 'vin', 'VIN:R1', [0 0; 0.02 15], 'V');
add(m, 'Rs', lib('R'), 'R', '470'); w(m, 'VIN:L1', 'Rs:L1');
add(m, 'R1', lib('R'), 'R', '10e3'); add(m, 'R2', lib('R'), 'R', '10e3');
w(m, 'Rs:R1', 'R1:L1'); w(m, 'R1:R1', 'R2:L1'); w(m, 'R2:R1', 'GND:L1');
capIC(m, 'Cn', 10e-9, 0); w(m, 'Rs:R1', 'Cn:L1'); w(m, 'Cn:R1', 'GND:L1');
add(m, 'K', lib('CI')); w(m, 'Rs:R1', 'K:R2'); w(m, 'K:L1', 'GND:L1');
vMeas(m, 'vref', 'R1:R1', 'GND:L1'); vMeas(m, 'vo', 'Rs:R1', 'GND:L1'); vMeas(m, 'vi', 'VIN:L1', 'GND:L1');
add(m, 'Vth', 'simulink/Sources/Constant', 'Value', '2.495');
add(m, 'Err', 'simulink/Math Operations/Sum', 'Inputs', '+-');
add(m, 'Gm', 'simulink/Continuous/Transfer Fcn', 'Numerator', '5', 'Denominator', '[2e-6 1]');
add(m, 'Lim', 'simulink/Discontinuities/Saturation', 'UpperLimit', '0.1', 'LowerLimit', '0');
add(m, 'S2PS_k', 'nesl_utility/Simulink-PS Converter', 'Unit', 'A');
add_line(m, 'PS2S_vref/1', 'Err/1'); add_line(m, 'Vth/1', 'Err/2'); add_line(m, 'Err/1', 'Gm/1');
add_line(m, 'Gm/1', 'Lim/1'); add_line(m, 'Lim/1', 'S2PS_k/1'); w(m, 'S2PS_k:R1', 'K:R1'); logSig(m, 'ik', 'Lim/1');
setSim(m, 0.02, 'MaxStep', '1e-5');
o = sim(m); vi = sig(o, 'vi'); vo = sig(o, 'vo'); ik = sig(o, 'ik');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.1 0.9]);
plot(ax(1), vi.y, vi.y, ':', 'Color', C('gray')); plot(ax(1), interp1(vi.t, vi.y, vo.t), vo.y, 'Color', C('blue'));
ylabel(ax(1), 'clamped node (V)'); xlabel(ax(1), 'V_{IN} (V)'); ylim(ax(1), [0 8]);
legend(ax(1), {'no clamp', 'with TL431 (R1 = R2 = 10 k)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 12, vo.y(end), sprintf('clamps at 2.495·(1 + R1/R2) = %.2f V', vo.y(end)), -0.4, -0.25, C('blue'));
plot(ax(2), interp1(vi.t, vi.y, ik.t), ik.y*1e3, 'Color', C('red'));
ylabel(ax(2), 'TL431 cathode current (mA)'); xlabel(ax(2), 'V_{IN} (V), through 470 Ω');
mark(ax(2), 13, interp1(ik.t, ik.y, 13/15*0.02)*1e3, 'sinks (V_{IN} − 5 V)/470 Ω − divider current', -0.55, -0.1, C('red'));
ttl(f, 'Card 98  TL431 as an adjustable zener: 470 Ω feed, input ramped 0 → 15 V');
footer(f, m); exportFig(f, cfg, 'pc_98');
end

% =========================================================================
%  Card 99  Long-term drift and thermal hysteresis (chart)
% =========================================================================
function c99(cfg)
t = linspace(0, 2000, 400); [f, ax] = newFig(2, [1 1]);
plot(ax(1), t, 50*sqrt(t/1000), 'Color', C('red')); plot(ax(1), t, 15*sqrt(t/1000), 'Color', C('blue'));
plot(ax(1), t, 15*sqrt(max(t - 168, 0)/1000)*0.5, '--', 'Color', C('green'));
ylabel(ax(1), 'output change (ppm)'); xlabel(ax(1), 'hours at 35 °C');
legend(ax(1), {'plastic SOIC (50 ppm/√kHr)', 'ceramic / LCC (15 ppm/√kHr)', 'after 168 h burn-in'}, 'Location', 'northwest', 'Box', 'off');
T = [linspace(25, 125, 100) linspace(125, -40, 165) linspace(-40, 25, 65)];
d = zeros(size(T)); h = 0; H = 30;
for k = 2:numel(T)
    dT = T(k) - T(k-1); h = h + (H*sign(dT) - h)*abs(dT)/40;
    d(k) = 0.3*(T(k) - 25) - 0.004*(T(k) - 25).^2 + h;
end
d = d - d(1); plot(ax(2), T, d, 'Color', C('dark'));
mark(ax(2), 25, d(end), sprintf('back at 25 °C but off by %.0f ppm: thermal hysteresis', d(end)), 0.05, 0.2, C('red'));
xlabel(ax(2), 'temperature (°C), cycled 25 → 125 → −40 → 25'); ylabel(ax(2), 'ΔV_{REF} (ppm)');
ttl(f, 'Card 99  Precision reference: drift with time and memory of the last temperature excursion (typical)');
chartFooter(f); exportFig(f, cfg, 'pc_99');
end

% =========================================================================
%  Batch 3 helpers: PWM drive and converter models
% =========================================================================
function pwm(m, tag, sw, T, dutyPct, delay)
add(m, ['P_' tag], 'simulink/Sources/Pulse Generator', 'PulseType', 'Time based', 'Period', num2str(T), ...
    'PulseWidth', num2str(dutyPct), 'Amplitude', '1', 'PhaseDelay', num2str(delay));
add(m, ['S_' tag], 'nesl_utility/Simulink-PS Converter');
add_line(m, ['P_' tag '/1'], ['S_' tag '/1']); w(m, ['S_' tag ':R1'], [sw ':R1']);
end

function addSW(m, name)
add(m, name, lib('SW'), 'R_closed', '0.01', 'G_open', '1e-9');
end

function addL(m, name, L, r, i0)
if nargin < 5
    add(m, name, lib('L'), 'l', num2str(L), 'l_unit', 'H', 'r', num2str(r), 'r_unit', 'Ohm');
else
    add(m, name, lib('L'), 'l', num2str(L), 'l_unit', 'H', 'r', num2str(r), 'r_unit', 'Ohm', ...
        'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', num2str(i0));
end
end

function addC(m, name, Cv, r, v0)
add(m, name, lib('C'), 'c', num2str(Cv), 'c_unit', 'F', 'r', num2str(r), 'r_unit', 'Ohm', ...
    'vc_specify', 'on', 'vc_priority', 'High', 'vc', num2str(v0));
end

function addD(m, name, vf, ron)
add(m, name, lib('D'), 'Vf', num2str(vf), 'Ron', num2str(ron), 'Goff', '1e-8');
end

function r = finish(m, cfg, tags)
o = sim(m);
for k = 1:numel(tags), r.(tags{k}) = sig(o, tags{k}); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end

function z = win(s, t0, t1)
z = s.t >= t0 & s.t <= t1;
end

% =========================================================================
%  Card 100  Two LDOs in parallel (chart)
% =========================================================================
function c100(cfg)
Il = linspace(0, 2.4, 300); V1 = 3.300; V2 = 3.305; Ro = 2e-3; Ilim = 1.5;
[f, ax] = newFig(2, [1.2 0.8]);
RB = [0 0.05]; ls = {'-', '--'}; vo = zeros(2, numel(Il));
for k = 1:2
    I1 = zeros(size(Il)); I2 = I1;
    for j = 1:numel(Il)
        fsum = @(v) min(max((V1 - v)/(Ro + RB(k)), 0), Ilim) + min(max((V2 - v)/(Ro + RB(k)), 0), Ilim) - Il(j);
        v = fzero(fsum, [2 3.31]); vo(k, j) = v;
        I1(j) = min(max((V1 - v)/(Ro + RB(k)), 0), Ilim); I2(j) = min(max((V2 - v)/(Ro + RB(k)), 0), Ilim);
    end
    plot(ax(1), Il, I1, ls{k}, 'Color', C('blue')); plot(ax(1), Il, I2, ls{k}, 'Color', C('red'));
end
ylabel(ax(1), 'current per LDO (A)'); xlabel(ax(1), 'total load current (A)'); ylim(ax(1), [-0.05 1.7]);
legend(ax(1), {'U1 3.300 V, no ballast', 'U2 3.305 V, no ballast', 'U1 with 50 mΩ', 'U2 with 50 mΩ'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 1.2, 1.2, 'no ballast: U2 takes it all until its 1.5 A limit', 0.05, 0.1, C('red'));
mark(ax(1), 2, 1.05, '50 mΩ: they share within 0.1 A', 0.03, -0.25, C('blue'));
plot(ax(2), Il, vo(1, :), '-', 'Color', C('dark')); plot(ax(2), Il, vo(2, :), '--', 'Color', C('dark'));
ylabel(ax(2), 'V_{OUT} (V)'); xlabel(ax(2), 'total load current (A)');
legend(ax(2), {'no ballast', '50 mΩ ballast (−25 mV/A load regulation)'}, 'Location', 'southwest', 'Box', 'off');
ttl(f, 'Card 100  Two "identical" LDOs, 5 mV apart, driving one load');
chartFooter(f); exportFig(f, cfg, 'pc_100');
end

% =========================================================================
%  Card 101  Conversion ratio vs duty (chart)
% =========================================================================
function c101(cfg)
D = linspace(0, 0.95, 400);
[f, ax] = newFig(1, 1.6);
plot(ax(1), D, D, 'Color', C('blue')); plot(ax(1), D, 1./(1 - D), 'Color', C('red')); plot(ax(1), D, D./(1 - D), 'Color', C('green'));
rr = 0.05; Mb = (1./(1 - D)).*(1./(1 + rr./(1 - D).^2));
plot(ax(1), D, Mb, '--', 'Color', C('red'));
ylim(ax(1), [0 6]); ylabel(ax(1), '|V_{OUT}| / V_{IN}'); xlabel(ax(1), 'duty cycle D');
legend(ax(1), {'buck  D', 'boost  1/(1 − D)', 'inverting buck-boost  D/(1 − D)', 'boost with R_L/R_{load} = 5 % (real)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 0.5, 1, 'D = 0.5: buck-boost gives |V_{OUT}| = V_{IN}', 0.03, -0.2, C('green'));
mark(ax(1), 0.85, interp1(D, Mb, 0.85), 'real boost peaks, then falls: losses dominate', -0.45, 0.1, C('red'));
ttl(f, 'Card 101  Ideal CCM conversion ratios from volt-second balance');
chartFooter(f); exportFig(f, cfg, 'pc_101');
end

% =========================================================================
%  Card 104  CCM / boundary / DCM in an asynchronous buck (Simscape)
% =========================================================================
function c104(cfg)
Rs = [5 14 60]; T = 5e-6; D = 0.42; L = 22e-6; res = cell(1, 3); vavg = zeros(1, 3);
for k = 1:3
    K = 2*L/(Rs(k)*T); if K < 1 - D, M = 2/(1 + sqrt(1 + 4*K/D^2)); else, M = D; end
    m = newModel(sprintf('pc_104_buck_ccm_dcm_%d', k));
    add(m, 'VIN', lib('V'), 'v0', '12'); w(m, 'VIN:R1', 'GND:L1');
    addSW(m, 'HS'); w(m, 'VIN:L1', 'HS:L1');
    addD(m, 'D1', 0.4, 0.02); w(m, 'D1:L1', 'GND:L1'); w(m, 'D1:R1', 'HS:R2');
    addL(m, 'L1', L, 0.02, 12*M/Rs(k)); iMeas(m, 'il', 'HS:R2', 'L1:L1');
    addC(m, 'Co', 47e-6, 0.01, 12*M - 0.2); add(m, 'Rl', lib('R'), 'R', num2str(Rs(k)));
    w(m, 'L1:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1'); w(m, 'L1:R1', 'Rl:L1'); w(m, 'Rl:R1', 'GND:L1');
    vMeas(m, 'vsw', 'HS:R2', 'GND:L1'); vMeas(m, 'vo', 'L1:R1', 'GND:L1');
    pwm(m, 'g', 'HS', T, 100*D, 0); setSim(m, 2e-3, 'MaxStep', '2e-8');
    res{k} = finish(m, cfg, {'il', 'vsw', 'vo'});
end
t0 = 2e-3 - 15e-6; us = @(t) (t - t0)*1e6; col = {C('blue'), C('orange'), C('red')};
[f, ax] = newFig(2, [1.2 0.8]);
for k = 1:3
    z = win(res{k}.il, t0, 2e-3); plot(ax(1), us(res{k}.il.t(z)), res{k}.il.y(z), 'Color', col{k});
    zv = win(res{k}.vo, t0, 2e-3); vavg(k) = mean(res{k}.vo.y(zv));
end
ylabel(ax(1), 'I_L (A)'); xlim(ax(1), [0 15]); ylim(ax(1), [-0.05 2]);
legend(ax(1), arrayfun(@(k) sprintf('%g Ω: V_{OUT} = %.2f V', Rs(k), vavg(k)), 1:3, 'UniformOutput', false), 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 4.5, 0.02, 'DCM: I_L sits at zero, diode off', 0.03, 0.25, C('red'));
mark(ax(1), 3, max(res{1}.il.y(win(res{1}.il, t0, 2e-3))), 'CCM: never reaches zero', 0.03, -0.05, C('blue'));
z = win(res{3}.vsw, t0, 2e-3); plot(ax(2), us(res{3}.vsw.t(z)), res{3}.vsw.y(z), 'Color', C('red'));
ylabel(ax(2), 'V_{SW} (V), 60 Ω'); xlabel(ax(2), 'time (µs), steady state'); xlim(ax(2), [0 15]); ylim(ax(2), [-1.5 13]);
mark(ax(2), 4.2, vavg(3), 'idle step at V_{OUT} while I_L = 0', 0.03, 0.25, C('red'));
ttl(f, 'Card 104  12 V buck, 42 % at 200 kHz, 22 µH: only the load changes');
footer(f, 'pc_104_buck_ccm_dcm_1'); exportFig(f, cfg, 'pc_104');
end

% =========================================================================
%  Card 105  Boost in DCM with no load (Simscape)
% =========================================================================
function c105(cfg)
Rs = [50 1e6]; res = cell(1, 2);
for k = 1:2
    m = newModel(sprintf('pc_105_boost_no_load_%d', k));
    add(m, 'VIN', lib('V'), 'v0', '5'); w(m, 'VIN:R1', 'GND:L1');
    addL(m, 'L1', 4.7e-6, 0.02); iMeas(m, 'il', 'VIN:L1', 'L1:L1');
    addSW(m, 'LS'); w(m, 'L1:R1', 'LS:L1'); w(m, 'LS:R2', 'GND:L1');
    addD(m, 'D1', 0.4, 0.02); w(m, 'L1:R1', 'D1:L1');
    addC(m, 'Co', 22e-6, 0.01, 5); add(m, 'Rl', lib('R'), 'R', num2str(Rs(k)));
    w(m, 'D1:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1'); w(m, 'D1:R1', 'Rl:L1'); w(m, 'Rl:R1', 'GND:L1');
    vMeas(m, 'vo', 'D1:R1', 'GND:L1');
    pwm(m, 'g', 'LS', 5e-6, 30, 0); setSim(m, 3e-3, 'MaxStep', '5e-8');
    res{k} = finish(m, cfg, {'il', 'vo'});
end
ms = 1e3; [f, ax] = newFig(2, [1.3 0.7]);
plot(ax(1), res{1}.vo.t*ms, res{1}.vo.y, 'Color', C('green')); plot(ax(1), res{2}.vo.t*ms, res{2}.vo.y, 'Color', C('red'));
ylabel(ax(1), 'V_{OUT} (V)'); xlabel(ax(1), 'time (ms), fixed 30 % duty, no feedback');
legend(ax(1), {'50 Ω load: settles', 'no load: keeps climbing'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 3, res{2}.vo.y(end), sprintf('%.0f V after 3 ms and still rising', res{2}.vo.y(end)), -0.45, -0.05, C('red'));
mark(ax(1), 2.5, interp1(res{1}.vo.t, res{1}.vo.y, 2.5e-3), sprintf('%.1f V', interp1(res{1}.vo.t, res{1}.vo.y, 2.5e-3)), 0.02, -0.12, C('green'));
t0 = 3e-3 - 15e-6; z = win(res{2}.il, t0, 3e-3);
plot(ax(2), (res{2}.il.t(z) - t0)*1e6, res{2}.il.y(z), 'Color', C('red'));
ylabel(ax(2), 'I_L (A)'); xlabel(ax(2), 'time (µs), last 15 µs, no load');
mark(ax(2), 1.5, max(res{2}.il.y(z)), 'same ½·L·I_{pk}^2 = 6 µJ every cycle', 0.03, -0.05, C('red'));
ttl(f, 'Card 105  5 V boost, 4.7 µH, 200 kHz in DCM: the energy per pulse has to go somewhere');
footer(f, 'pc_105_boost_no_load_2'); exportFig(f, cfg, 'pc_105');
end

% =========================================================================
%  Card 106  Synchronous buck at light load: forced CCM vs diode emulation (Simscape)
% =========================================================================
function c106(cfg)
T = 2e-6; Dv = [27.5 17.8]; res = cell(1, 2); rms_il = zeros(1, 2); vav = zeros(1, 2);
for k = 1:2
    m = newModel(sprintf('pc_106_sync_buck_light_%d', k));
    add(m, 'VIN', lib('V'), 'v0', '12'); w(m, 'VIN:R1', 'GND:L1');
    addSW(m, 'HS'); iMeas(m, 'iin', 'VIN:L1', 'HS:L1');
    if k == 1
        addSW(m, 'LS'); w(m, 'HS:R2', 'LS:L1'); w(m, 'LS:R2', 'GND:L1');
        pwm(m, 'l', 'LS', T, 100 - Dv(k), Dv(k)/100*T);
    else
        addD(m, 'LS', 0.02, 0.01); w(m, 'LS:L1', 'GND:L1'); w(m, 'LS:R1', 'HS:R2');
    end
    addL(m, 'L1', 10e-6, 0.02, 0.1); iMeas(m, 'il', 'HS:R2', 'L1:L1');
    addC(m, 'Co', 47e-6, 0.005, 3.3); add(m, 'Rl', lib('R'), 'R', '33');
    w(m, 'L1:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1'); w(m, 'L1:R1', 'Rl:L1'); w(m, 'Rl:R1', 'GND:L1');
    vMeas(m, 'vo', 'L1:R1', 'GND:L1');
    pwm(m, 'h', 'HS', T, Dv(k), 0); setSim(m, 1.5e-3, 'MaxStep', '1e-8');
    res{k} = finish(m, cfg, {'il', 'vo', 'iin'});
end
t0 = 1.5e-3 - 6e-6; us = @(t) (t - t0)*1e6;
[f, ax] = newFig(2, [1.2 0.8]); col = {C('red'), C('green')};
for k = 1:2
    z = win(res{k}.il, t0, 1.5e-3); plot(ax(1), us(res{k}.il.t(z)), res{k}.il.y(z), 'Color', col{k});
    rms_il(k) = sqrt(mean(res{k}.il.y(win(res{k}.il, 1.4e-3, 1.5e-3)).^2));
    vav(k) = mean(res{k}.vo.y(win(res{k}.vo, t0, 1.5e-3)));
end
yline(ax(1), 0, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
ylabel(ax(1), 'I_L (A)'); xlim(ax(1), [0 6]); ylim(ax(1), [-0.2 0.65]);
legend(ax(1), {sprintf('forced CCM (D 27.5 %%): I_{L,rms} %.0f mA', 1e3*rms_il(1)), sprintf('diode emulation (D 17.8 %%): I_{L,rms} %.0f mA', 1e3*rms_il(2))}, 'Location', 'northeast', 'Box', 'off');
z = win(res{1}.il, t0, 1.5e-3); ti = res{1}.il.t(z); [mn, j] = min(res{1}.il.y(z));
mark(ax(1), us(ti(j)), mn, 'negative: energy flows back to V_{IN}', 0.03, -0.05, C('red'));
for k = 1:2
    z = win(res{k}.iin, t0, 1.5e-3); plot(ax(2), us(res{k}.iin.t(z)), res{k}.iin.y(z), 'Color', col{k});
end
ylabel(ax(2), 'I_{IN} (A)'); xlabel(ax(2), sprintf('time (µs); V_{OUT} = %.2f / %.2f V into 33 Ω', vav(1), vav(2))); xlim(ax(2), [0 6]);
ttl(f, 'Card 106  12 V → 3.3 V sync buck, 10 µH, 500 kHz at 100 mA');
footer(f, 'pc_106_sync_buck_light_1'); exportFig(f, cfg, 'pc_106');
end

% =========================================================================
%  Card 107  PWM vs PFM at light load (chart)
% =========================================================================
function c107(cfg)
I = logspace(-3, log10(3), 300); Vo = 3.3; Po = Vo*I;
Pfix = 0.03; Rc = 0.05; Iq_pwm = 2e-3*12; Iq_pfm = 20e-6*12;
eta_pwm = Po./(Po + Pfix + I.^2*Rc + Iq_pwm);
Pfm_sw = Pfix*min(1, I/0.3); eta_pfm = Po./(Po + Pfm_sw + I.^2*Rc + Iq_pfm + 0.02*Po);
eta_auto = max(eta_pwm, eta_pfm);
[f, ax] = newFig(2, [1.2 0.8]);
semilogx(ax(1), I, 100*eta_pwm, 'Color', C('blue')); hold(ax(1), 'on'); semilogx(ax(1), I, 100*eta_pfm, 'Color', C('green'));
semilogx(ax(1), I, 100*eta_auto, ':', 'Color', C('dark')); set(ax(1), 'XScale', 'log');
ylabel(ax(1), 'efficiency (%)'); xlabel(ax(1), 'load current (A)'); ylim(ax(1), [0 100]);
legend(ax(1), {'forced PWM', 'PFM / burst', 'auto mode (switches over)'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 0.005, 100*interp1(I, eta_pwm, 0.005), sprintf('5 mA: PWM %.0f %%', 100*interp1(I, eta_pwm, 0.005)), 0.03, 0.08, C('blue'));
mark(ax(1), 0.005, 100*interp1(I, eta_pfm, 0.005), sprintf('PFM %.0f %%', 100*interp1(I, eta_pfm, 0.005)), 0.03, -0.08, C('green'));
fb = min(5e5, I/0.3*5e5);
loglog(ax(2), I, fb/1e3, 'Color', C('green')); hold(ax(2), 'on'); set(ax(2), 'XScale', 'log', 'YScale', 'log');
yline(ax(2), 500, '-', 'PWM 500 kHz', 'Color', C('blue'), 'FontSize', 8, 'LabelVerticalAlignment', 'bottom', 'LabelHorizontalAlignment', 'left'); patch(ax(2), [1e-3 3 3 1e-3], [0.5 0.5 20 20], C('red'), 'FaceAlpha', 0.08, 'EdgeColor', 'none');
text(ax(2), 1.5e-3, 3, 'audio band (< 20 kHz): MLCC / inductor whine', 'Color', C('red'), 'FontSize', 8);
ylabel(ax(2), 'PFM burst rate (kHz)'); xlabel(ax(2), 'load current (A)'); ylim(ax(2), [0.5 2000]); set(ax(2), 'YTick', [1 10 100 1000]);
ttl(f, 'Card 107  3.3 V buck from 12 V: PWM keeps its fixed losses; PFM scales them with load (typical)');
chartFooter(f); exportFig(f, cfg, 'pc_107');
end

% =========================================================================
%  Card 108  4-switch buck-boost mode map (chart)
% =========================================================================
function c108(cfg)
Vin = linspace(3, 16, 500); Vo = 12; lo = 0.9*Vo; hi = 1.1*Vo;
DA = min(1, Vo./Vin); DB = max(0, 1 - Vin/Vo);
inB = Vin > lo & Vin < hi;
DA(inB) = 0.85; DB(inB) = max(0, 1 - Vin(inB)*0.85/Vo);
[f, ax] = newFig(2, [1.1 0.9]);
patch(ax(1), [lo hi hi lo], [0 0 1.05 1.05], C('orange'), 'FaceAlpha', 0.12, 'EdgeColor', 'none');
plot(ax(1), Vin, DA, 'Color', C('blue')); plot(ax(1), Vin, DB, 'Color', C('red'));
ylabel(ax(1), 'duty'); xlabel(ax(1), 'V_{IN} (V), V_{OUT} = 12 V');
ylim(ax(1), [0 1.4]); legend(ax(1), {'buck-boost zone: both legs switch', 'leg A duty (Q1)', 'leg B duty (Q3)'}, 'Location', 'north', 'NumColumns', 3, 'Box', 'off');
text(ax(1), 4, 0.5, 'BOOST: Q1 on, leg B switches', 'FontSize', 8, 'Color', C('red'));
text(ax(1), 13.5, 0.6, 'BUCK: Q4 on,', 'FontSize', 8, 'Color', C('blue'));
text(ax(1), 13.5, 0.52, 'leg A switches', 'FontSize', 8, 'Color', C('blue'));
plot(ax(2), Vin, Vin.*DA./(1 - DB), 'Color', C('green')); ylabel(ax(2), 'V_{OUT} (V)'); xlabel(ax(2), 'V_{IN} (V)');
ylim(ax(2), [11 13]); mark(ax(2), 12, 12, 'V_{OUT} = V_{IN}·D_A/(1 − D_B): no step at the mode change', 0.03, 0.25, C('green'));
ttl(f, 'Card 108  Non-inverting 4-switch buck-boost: how the duties hand over around V_{IN} ≈ V_{OUT}');
chartFooter(f); exportFig(f, cfg, 'pc_108');
end

% =========================================================================
%  Card 109  SEPIC coupling-capacitor current (Simscape)
% =========================================================================
function c109(cfg)
m = newModel('pc_109_sepic');
add(m, 'VIN', lib('V'), 'v0', '12'); w(m, 'VIN:R1', 'GND:L1');
addL(m, 'L1', 22e-6, 0.02, 1.05); iMeas(m, 'il1', 'VIN:L1', 'L1:L1');
addSW(m, 'Q1'); w(m, 'L1:R1', 'Q1:L1'); w(m, 'Q1:R2', 'GND:L1');
addC(m, 'Cs', 10e-6, 0.005, 12); iMeas(m, 'ics', 'L1:R1', 'Cs:L1');
addL(m, 'L2', 22e-6, 0.02, -1.0); w(m, 'Cs:R1', 'L2:L1'); iMeas(m, 'il2', 'L2:R1', 'GND:L1');
addD(m, 'D1', 0.4, 0.02); w(m, 'Cs:R1', 'D1:L1');
addC(m, 'Co', 47e-6, 0.01, 11.5); add(m, 'Rl', lib('R'), 'R', '12');
w(m, 'D1:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1'); w(m, 'D1:R1', 'Rl:L1'); w(m, 'Rl:R1', 'GND:L1');
vMeas(m, 'vo', 'D1:R1', 'GND:L1');
pwm(m, 'g', 'Q1', 5e-6, 50, 0); setSim(m, 3e-3, 'MaxStep', '2e-8');
r = finish(m, cfg, {'il1', 'il2', 'ics', 'vo'});
t0 = 3e-3 - 15e-6; us = @(t) (t - t0)*1e6; zz = @(s) win(s, t0, 3e-3);
z = win(r.ics, 2.9e-3, 3e-3); irms = sqrt(mean(r.ics.y(z).^2)); vav = mean(r.vo.y(win(r.vo, 2.9e-3, 3e-3)));
[f, ax] = newFig(3, [1 1 0.8]);
plot(ax(1), us(r.ics.t(zz(r.ics))), r.ics.y(zz(r.ics)), 'Color', C('red')); ylabel(ax(1), 'I_{CS} (A)'); xlim(ax(1), [0 15]);
mark(ax(1), 1, max(r.ics.y(zz(r.ics))), sprintf('coupling cap swings ±1.6 A every cycle: %.2f A_{rms}', irms), 0.03, -0.05, C('red'));
plot(ax(2), us(r.il1.t(zz(r.il1))), r.il1.y(zz(r.il1)), 'Color', C('blue')); plot(ax(2), us(r.il2.t(zz(r.il2))), -r.il2.y(zz(r.il2)), 'Color', C('green'));
ylabel(ax(2), 'A'); xlim(ax(2), [0 15]); ylim(ax(2), [0 2.6]); legend(ax(2), {'I_{L1} (input, smooth)', 'I_{L2} (up through L2)'}, 'Location', 'north', 'NumColumns', 2, 'Box', 'off');
plot(ax(3), us(r.vo.t(zz(r.vo))), r.vo.y(zz(r.vo)), 'Color', C('dark')); ylabel(ax(3), 'V_{OUT} (V)'); xlim(ax(3), [0 15]);
xlabel(ax(3), 'time (µs), steady state');
mark(ax(3), 7, vav, sprintf('%.2f V from 12 V at D = 50 %% (D/(1 − D) = 1, minus diode drop)', vav), 0.03, -0.3, C('dark'));
ttl(f, 'Card 109  SEPIC 12 V → 12 V 1 A, 200 kHz, 2 × 22 µH, C_S 10 µF');
footer(f, 'pc_109_sepic'); exportFig(f, cfg, 'pc_109');
end

% =========================================================================
%  Card 110  Cuk vs inverting buck-boost currents (Simscape)
% =========================================================================
function c110(cfg)
T = 5e-6;
m = newModel('pc_110_cuk');
add(m, 'VIN', lib('V'), 'v0', '12'); w(m, 'VIN:R1', 'GND:L1');
addL(m, 'L1', 47e-6, 0.02, 1.05); iMeas(m, 'iin', 'VIN:L1', 'L1:L1');
addSW(m, 'Q1'); w(m, 'L1:R1', 'Q1:L1'); w(m, 'Q1:R2', 'GND:L1');
addC(m, 'C1', 4.7e-6, 0.005, 23.6); w(m, 'L1:R1', 'C1:L1');
addD(m, 'D1', 0.4, 0.02); w(m, 'C1:R1', 'D1:L1'); w(m, 'D1:R1', 'GND:L1');
addC(m, 'Co', 47e-6, 0.01, -11.6); add(m, 'Rl', lib('R'), 'R', '12');
addL(m, 'L2', 47e-6, 0.02, -0.97); w(m, 'C1:R1', 'L2:L1'); iMeas(m, 'iout', 'L2:R1', 'Co:L1');
w(m, 'Co:R1', 'GND:L1'); w(m, 'Co:L1', 'Rl:L1'); w(m, 'Rl:R1', 'GND:L1');
vMeas(m, 'vo', 'Co:L1', 'GND:L1');
pwm(m, 'g', 'Q1', T, 50, 0); setSim(m, 3e-3, 'MaxStep', '2e-8');
a = finish(m, cfg, {'iin', 'iout', 'vo'});
m = newModel('pc_110_buck_boost');
add(m, 'VIN', lib('V'), 'v0', '12'); w(m, 'VIN:R1', 'GND:L1');
addSW(m, 'Q1'); iMeas(m, 'iin', 'VIN:L1', 'Q1:L1');
addL(m, 'L1', 47e-6, 0.02, 2.0); w(m, 'Q1:R2', 'L1:L1'); w(m, 'L1:R1', 'GND:L1');
addD(m, 'D1', 0.4, 0.02); iMeas(m, 'iout', 'D1:R1', 'Q1:R2');
addC(m, 'Co', 47e-6, 0.01, -11.6); add(m, 'Rl', lib('R'), 'R', '12');
w(m, 'Co:L1', 'D1:L1'); w(m, 'Co:R1', 'GND:L1'); w(m, 'Co:L1', 'Rl:L1'); w(m, 'Rl:R1', 'GND:L1');
vMeas(m, 'vo', 'Co:L1', 'GND:L1');
pwm(m, 'g', 'Q1', T, 50, 0); setSim(m, 3e-3, 'MaxStep', '2e-8');
b = finish(m, cfg, {'iin', 'iout', 'vo'});
t0 = 3e-3 - 15e-6; us = @(t) (t - t0)*1e6; zz = @(s) win(s, t0, 3e-3);
[f, ax] = newFig(3, [1 1 0.8]);
plot(ax(1), us(b.iin.t(zz(b.iin))), b.iin.y(zz(b.iin)), 'Color', C('gray')); plot(ax(1), us(a.iin.t(zz(a.iin))), a.iin.y(zz(a.iin)), 'Color', C('blue'));
ylabel(ax(1), 'I_{IN} (A)'); xlim(ax(1), [0 15]); legend(ax(1), {'inverting buck-boost: pulses', 'Ćuk: smooth (through L1)'}, 'Location', 'eastoutside', 'Box', 'off');
plot(ax(2), us(b.iout.t(zz(b.iout))), -b.iout.y(zz(b.iout)), 'Color', C('gray')); plot(ax(2), us(a.iout.t(zz(a.iout))), -a.iout.y(zz(a.iout)), 'Color', C('green'));
ylabel(ax(2), 'output-side current (A)'); xlim(ax(2), [0 15]); legend(ax(2), {'buck-boost: diode pulses', 'Ćuk: smooth (through L2)'}, 'Location', 'eastoutside', 'Box', 'off');
plot(ax(3), us(a.vo.t(zz(a.vo))), a.vo.y(zz(a.vo)), 'Color', C('green')); plot(ax(3), us(b.vo.t(zz(b.vo))), b.vo.y(zz(b.vo)), 'Color', C('gray'));
ylabel(ax(3), 'V_{OUT} (V)'); xlim(ax(3), [0 15]); xlabel(ax(3), 'time (µs), steady state');
legend(ax(3), {sprintf('Ćuk %.2f V', mean(a.vo.y(zz(a.vo)))), sprintf('buck-boost %.2f V', mean(b.vo.y(zz(b.vo))))}, 'Location', 'eastoutside', 'Box', 'off');
ttl(f, 'Card 110  12 V → −12 V 1 A at D = 50 %, 200 kHz: Ćuk vs inverting buck-boost');
footer(f, 'pc_110_cuk'); exportFig(f, cfg, 'pc_110');
end

% =========================================================================
%  Cards 111/112  Boost with PWM off: output short with / without disconnect
% =========================================================================
function r = boostOff(cfg, name, mode)
m = newModel(name);
add(m, 'VIN', lib('V'), 'v0', '5'); w(m, 'VIN:R1', 'GND:L1');
add(m, 'Rs', lib('R'), 'R', '0.05'); w(m, 'VIN:L1', 'Rs:L1');
addL(m, 'L1', 10e-6, 0.05, 0.18); iMeas(m, 'il', 'Rs:R1', 'L1:L1');
addD(m, 'D1', 0.4, 0.05); w(m, 'L1:R1', 'D1:L1');
addC(m, 'Co', 22e-6, 0.01, 4.55 - 0.65*(mode == 1)); w(m, 'D1:R1', 'Co:L1'); w(m, 'Co:R1', 'GND:L1');
add(m, 'Rl', lib('R'), 'R', '25'); w(m, 'Rl:R1', 'GND:L1');
switch mode
    case 0, iMeas(m, 'io', 'D1:R1', 'Rl:L1');
    case 1, addD(m, 'Db', 0.7, 0.05); iMeas(m, 'io', 'D1:R1', 'Db:L1'); w(m, 'Db:R1', 'Rl:L1');
    case 2, add(m, 'Ro', lib('R'), 'R', '1e8'); iMeas(m, 'io', 'D1:R1', 'Ro:L1'); w(m, 'Ro:R1', 'Rl:L1');
end
add(m, 'Ssc', lib('SW'), 'R_closed', '0.01', 'G_open', '1e-9'); w(m, 'Rl:L1', 'Ssc:L1'); w(m, 'Ssc:R2', 'GND:L1');
drive(m, 'sc', 'Ssc:R1', [0 0; 1e-3 0; 1.0001e-3 1; 2e-3 1], '1');
vMeas(m, 'vo', 'Rl:L1', 'GND:L1');
setSim(m, 2e-3, 'MaxStep', '1e-6');
r = finish(m, cfg, {'il', 'io', 'vo'});
end

function c111(cfg)
r = boostOff(cfg, 'pc_111_boost_disabled', 0); ms = 1e3;
[f, ax] = newFig(2, [1 1]);
plot(ax(1), r.vo.t*ms, r.vo.y, 'Color', C('blue')); ylabel(ax(1), 'V_{OUT} (V)'); ylim(ax(1), [-0.3 6]);
mark(ax(1), 0.6, interp1(r.vo.t, r.vo.y, 0.6e-3), sprintf('PWM off, yet V_{OUT} = %.2f V (V_{IN} − V_F)', interp1(r.vo.t, r.vo.y, 0.6e-3)), 0.03, -0.25, C('blue'));
mark(ax(1), 1.05, 0, 'output shorted at 1 ms', 0.03, 0.25, C('red'));
plot(ax(2), r.il.t*ms, r.il.y, 'Color', C('red')); ylabel(ax(2), 'I_L = input current (A)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 1.8, r.il.y(end), sprintf('%.0f A into the short, limited only by source R, DCR and diode', r.il.y(end)), -0.75, -0.1, C('red'));
ttl(f, 'Card 111  5 V boost with the controller disabled: the inductor and diode still conduct');
footer(f, 'pc_111_boost_disabled'); exportFig(f, cfg, 'pc_111');
end

function c112(cfg)
r0 = boostOff(cfg, 'pc_112_disconnect_0', 0); r1 = boostOff(cfg, 'pc_112_disconnect_1', 1); r2 = boostOff(cfg, 'pc_112_disconnect_2', 2);
ms = 1e3; [f, ax] = newFig(2, [1 1]);
plot(ax(1), r0.io.t*ms, r0.io.y, 'Color', C('gray')); plot(ax(1), r1.io.t*ms, r1.io.y, 'Color', C('orange')); plot(ax(1), r2.io.t*ms, r2.io.y, 'Color', C('green'));
ylabel(ax(1), 'current into the output (A)'); ylim(ax(1), [-2 40]); legend(ax(1), {'no switch', 'single PMOS (body diode conducts)', 'back-to-back PMOS, off'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 1.8, r1.io.y(end), sprintf('%.0f A', r1.io.y(end)), 0.03, -0.12, C('orange'));
mark(ax(1), 1.8, r2.io.y(end), 'about 0 A: truly disconnected', -0.35, 0.15, C('green'));
plot(ax(2), r0.vo.t*ms, r0.vo.y, 'Color', C('gray')); plot(ax(2), r1.vo.t*ms, r1.vo.y, 'Color', C('orange')); plot(ax(2), r2.vo.t*ms, r2.vo.y, 'Color', C('green'));
ylabel(ax(2), 'V at the load (V)'); xlabel(ax(2), 'time (ms), PWM off; load shorted at 1 ms'); ylim(ax(2), [-0.3 6]);
ttl(f, 'Card 112  Disabled 5 V boost: only back-to-back switches stop the V_{IN} → V_{OUT} path');
footer(f, 'pc_112_disconnect_2'); exportFig(f, cfg, 'pc_112');
end

% =========================================================================
%  Card 114  Flyback drain spike with and without the RCD clamp (Simscape)
% =========================================================================
function c114(cfg)
T = 10e-6; res = cell(1, 2); pk = zeros(1, 2);
for k = 1:2
    m = newModel(sprintf('pc_114_flyback_clamp_%d', k));
    add(m, 'VIN', lib('V'), 'v0', '48'); w(m, 'VIN:R1', 'GND:L1');
    addL(m, 'Llk', 2e-6, 0.5, 1.2); w(m, 'VIN:L1', 'Llk:L1');
    add(m, 'T', lib('IT'), 'n', '2'); add(m, 'G2', lib('GND'));
    addL(m, 'Lm', 200e-6, 0, 1.2); w(m, 'Llk:R1', 'T:L1'); w(m, 'T:L1', 'Lm:L1'); w(m, 'Lm:R1', 'T:L2');
    addSW(m, 'Q1'); w(m, 'T:L2', 'Q1:L1'); w(m, 'Q1:R2', 'GND:L1');
    add(m, 'Coss', lib('C'), 'c', '200e-12', 'c_unit', 'F', 'r', '8', 'r_unit', 'Ohm'); w(m, 'T:L2', 'Coss:L1'); w(m, 'Coss:R1', 'GND:L1');
    if k == 2
        addD(m, 'Dc', 0.7, 0.05); w(m, 'T:L2', 'Dc:L1');
        addC(m, 'Cc', 10e-9, 0.05, 60); w(m, 'Dc:R1', 'Cc:L1'); w(m, 'Cc:R1', 'VIN:L1');
        add(m, 'Rc', lib('R'), 'R', '6800'); w(m, 'Dc:R1', 'Rc:L1'); w(m, 'Rc:R1', 'VIN:L1');
    end
    addD(m, 'D2', 0.5, 0.02); w(m, 'T:R2', 'D2:L1'); w(m, 'T:R1', 'G2:L1');
    addC(m, 'Co', 100e-6, 0.01, 12); add(m, 'Rl', lib('R'), 'R', '6');
    w(m, 'D2:R1', 'Co:L1'); w(m, 'Co:R1', 'T:R1'); w(m, 'D2:R1', 'Rl:L1'); w(m, 'Rl:R1', 'T:R1');
    vMeas(m, 'vd', 'T:L2', 'GND:L1'); vMeas(m, 'vo', 'D2:R1', 'T:R1');
    pwm(m, 'g', 'Q1', T, 100/3, 0); setSim(m, 0.5e-3, 'MaxStep', '4e-9');
    res{k} = finish(m, cfg, {'vd', 'vo'});
end
t0 = 0.5e-3 - 2*T; us = @(t) (t - t0)*1e6;
[f, ax] = newFig(1, 1.6);
for k = 1:2
    z = win(res{k}.vd, t0, 0.5e-3); pk(k) = max(res{k}.vd.y(z));
end
z = win(res{1}.vd, t0, 0.5e-3); plot(ax(1), us(res{1}.vd.t(z)), res{1}.vd.y(z), 'Color', C('red'));
z = win(res{2}.vd, t0, 0.5e-3); plot(ax(1), us(res{2}.vd.t(z)), res{2}.vd.y(z), 'Color', C('green'));
vo = mean(res{2}.vo.y(win(res{2}.vo, t0, 0.5e-3)));
yline(ax(1), 48 + 2*vo, ':', sprintf('V_{IN} + n·V_{OUT} = %.0f V', 48 + 2*vo), 'Color', C('gray'), 'HandleVisibility', 'off');
ylabel(ax(1), 'V_{DRAIN} (V)'); xlabel(ax(1), 'time (µs), two switching periods'); xlim(ax(1), [0 20]);
legend(ax(1), {sprintf('no clamp: %.0f V peak, rings at L_{lk}·C_{oss}', pk(1)), sprintf('RCD clamp: %.0f V peak', pk(2))}, 'Location', 'northeast', 'Box', 'off');
ttl(f, 'Card 114  48 V → 12 V flyback, n = 2, L_m 200 µH, L_{lk} 2 µH, C_{oss} 200 pF, 100 kHz');
footer(f, 'pc_114_flyback_clamp_2'); exportFig(f, cfg, 'pc_114');
end

% =========================================================================
%  Card 115  Flyback vs forward (chart)
% =========================================================================
function c115(cfg)
t = linspace(0, 30e-6, 3000); T = 10e-6; ph = mod(t, T)/T; D = 0.4;
Bfly = 0.15 + 0.1*(ph < D).*(ph/D) + 0.1*(ph >= D).*(1 - (ph - D)/(1 - D));
Bfwd = 0.25*(ph < D).*(ph/D) + 0.25*(ph >= D & ph < 2*D).*(1 - (ph - D)/D);
[f, ax] = newFig(2, [1 1]); us = 1e6;
plot(ax(1), t*us, Bfly, 'Color', C('blue')); plot(ax(1), t*us, Bfwd, 'Color', C('red'));
ylabel(ax(1), 'core flux B (T)'); xlabel(ax(1), 'time (µs)'); ylim(ax(1), [0 0.38]);
legend(ax(1), {'flyback (CCM): flux never returns to 0; the gap stores the energy', 'forward: must reset to 0 every cycle → D ≤ 50 %'}, 'Location', 'north', 'Box', 'off');
cats = {'flyback', 'forward', 'half / full bridge'}; lo = [1 50 300]; hi = [150 500 5000]; cc = {C('blue'), C('red'), C('green')};
for k = 1:3
    patch(ax(2), [lo(k) hi(k) hi(k) lo(k)], [k-0.3 k-0.3 k+0.3 k+0.3], cc{k}, 'FaceAlpha', 0.35, 'EdgeColor', 'none');
end
set(ax(2), 'XScale', 'log', 'YTick', 1:3, 'YTickLabel', cats); xlim(ax(2), [1 6000]); ylim(ax(2), [0.4 3.6]);
xlabel(ax(2), 'typical output power (W)');
text(ax(2), 1.3, 1, 'no output inductor, multiple outputs easy', 'FontSize', 8);
text(ax(2), 55, 2, 'output inductor, lower ripple, needs core reset', 'FontSize', 8);
ttl(f, 'Card 115  Flyback vs forward: where the energy lives and how far each scales (typical)');
chartFooter(f); exportFig(f, cfg, 'pc_115');
end

% =========================================================================
%  Card 116  Bridge converters: core use and switch stress (chart)
% =========================================================================
function c116(cfg)
H = linspace(-1, 1, 400); Bs = 0.35;
[f, ax] = newFig(2, [1.1 0.9]);
plot(ax(1), H, Bs*tanh(3*H), ':', 'Color', C('gray'));
plot(ax(1), [0 0.3], Bs*tanh(3*[0 0.3]), 'Color', C('red'), 'LineWidth', 3);
plot(ax(1), [-0.3 0.3], Bs*tanh(3*[-0.3 0.3]), 'Color', C('green'), 'LineWidth', 1.5);
ylabel(ax(1), 'B (T)'); xlabel(ax(1), 'H (normalised)');
legend(ax(1), {'core B-H curve', 'single-ended (forward / flyback): one quadrant', 'push-pull / half / full bridge: ±B, ΔB doubled'}, 'Location', 'southeast', 'Box', 'off');
names = categorical({'push-pull', 'half-bridge', 'full-bridge'}); names = reordercats(names, {'push-pull', 'half-bridge', 'full-bridge'});
b = bar(ax(2), names, [2 1 2; 1 0.5 2; 1 1 4]);
b(1).FaceColor = C('red'); b(2).FaceColor = C('blue'); b(3).FaceColor = C('green');
ylabel(ax(2), '× V_{IN}  /  count'); ylim(ax(2), [0 5.8]); legend(ax(2), {'switch voltage stress (× V_{IN})', 'voltage across the primary (× V_{IN})', 'number of switches'}, 'Location', 'northwest', 'Box', 'off');
ttl(f, 'Card 116  Double-ended isolated converters: better core use; pick by switch stress and power');
chartFooter(f); exportFig(f, cfg, 'pc_116');
end

% =========================================================================
%  Card 117  LLC gain and ZVS region (FHA chart)
% =========================================================================
function c117(cfg)
fn = logspace(log10(0.3), log10(3), 800); Ln = 5; Qs = [0.2 0.5 1]; col = {C('blue'), C('green'), C('red')};
[f, ax] = newFig(2, [1.2 0.8]);
for k = 1:3
    Q = Qs(k);
    M = abs(Ln*fn.^2 ./ ((Ln + 1)*fn.^2 - 1 + 1j*(fn.^2 - 1).*fn*Q*Ln));
    semilogx(ax(1), fn, M, 'Color', col{k}); hold(ax(1), 'on');
    x = 1j*fn; zr = Q*(x + 1./x) + (Ln*x)./(Ln*x*Q + 1)*Q;
    semilogx(ax(2), fn, rad2deg(angle(zr)), 'Color', col{k}); hold(ax(2), 'on');
end
set(ax(1), 'XScale', 'log'); set(ax(2), 'XScale', 'log');
xline(ax(1), 1, '--', 'f_r', 'Color', C('gray'), 'HandleVisibility', 'off');
ylabel(ax(1), 'gain M'); ylim(ax(1), [0 3]);
legend(ax(1), {'Q = 0.2 (light load)', 'Q = 0.5', 'Q = 1 (heavy load)'}, 'Location', 'northeast', 'Box', 'off');
yline(ax(2), 0, '-', 'Color', C('dark'), 'HandleVisibility', 'off');
patch(ax(2), [0.3 3 3 0.3], [0 0 90 90], C('green'), 'FaceAlpha', 0.07, 'EdgeColor', 'none', 'HandleVisibility', 'off');
patch(ax(2), [0.3 3 3 0.3], [-90 -90 0 0], C('red'), 'FaceAlpha', 0.07, 'EdgeColor', 'none', 'HandleVisibility', 'off');
text(ax(2), 0.32, 78, 'inductive: current lags → ZVS', 'Color', C('green'), 'FontSize', 8);
text(ax(2), 1.2, -75, 'capacitive: hard switching, avoid', 'Color', C('red'), 'FontSize', 8);
ylabel(ax(2), 'tank input phase (°)'); xlabel(ax(2), 'f_{sw} / f_r'); ylim(ax(2), [-90 90]);
ttl(f, 'Card 117  LLC (L_m/L_r = 5): gain vs frequency, and where ZVS holds');
subtitle(f.UserData, 'first-harmonic approximation of the half-bridge LLC tank (MATLAB)', 'FontSize', 7, 'Color', C('gray'));
exportFig(f, cfg, 'pc_117');
end

% =========================================================================
%  Card 119  2-phase interleaved vs single-phase buck (Simscape)
% =========================================================================
function r = multiBuck(cfg, name, N)
T = 2e-6; D = 40; m = newModel(name);
add(m, 'VIN', lib('V'), 'v0', '12'); w(m, 'VIN:R1', 'GND:L1');
addC(m, 'Co', 100e-6, 0.001, 4.8); add(m, 'Rl', lib('R'), 'R', '0.24');
w(m, 'Co:R1', 'GND:L1'); w(m, 'Co:L1', 'Rl:L1'); w(m, 'Rl:R1', 'GND:L1');
tags = {'vo'};
for k = 1:N
    hs = sprintf('HS%d', k); ls = sprintf('LS%d', k); ln = sprintf('L%d', k);
    addSW(m, hs); addSW(m, ls); w(m, 'VIN:L1', [hs ':L1']); w(m, [hs ':R2'], [ls ':L1']); w(m, [ls ':R2'], 'GND:L1');
    addL(m, ln, 2.2e-6, 0.002, 20/N); iMeas(m, sprintf('il%d', k), [hs ':R2'], [ln ':L1']); w(m, [ln ':R1'], 'Co:L1');
    dly = (k - 1)*T/N;
    pwm(m, sprintf('h%d', k), hs, T, D, dly); pwm(m, sprintf('l%d', k), ls, T, 100 - D, dly + D/100*T);
    tags{end+1} = sprintf('il%d', k); %#ok<AGROW>
end
vMeas(m, 'vo', 'Co:L1', 'GND:L1');
setSim(m, 150e-6, 'MaxStep', '2e-9');
r = finish(m, cfg, tags);
end

function c119(cfg)
a = multiBuck(cfg, 'pc_119_two_phase', 2); b = multiBuck(cfg, 'pc_119_single_phase', 1);
t0 = 150e-6 - 6e-6; us = @(t) (t - t0)*1e6;
tt = linspace(t0, 150e-6, 3000); i1 = interp1(a.il1.t, a.il1.y, tt); i2 = interp1(a.il2.t, a.il2.y, tt);
ib = interp1(b.il1.t, b.il1.y, tt);
[f, ax] = newFig(2, [1.2 0.8]);
plot(ax(1), us(tt), i1, 'Color', C('blue')); plot(ax(1), us(tt), i2, 'Color', C('orange'));
plot(ax(1), us(tt), i1 + i2 - 10, 'Color', C('green')); plot(ax(1), us(tt), ib - 10, ':', 'Color', C('gray'));
ylabel(ax(1), 'A'); xlim(ax(1), [0 6]);
legend(ax(1), {'I_{L1}', 'I_{L2} (180° later)', sprintf('I_{L1} + I_{L2} − 10 A: %.2f A p-p at 1 MHz', max(i1 + i2) - min(i1 + i2)), ...
    sprintf('single phase − 10 A: %.2f A p-p', max(ib) - min(ib))}, 'Location', 'north', 'NumColumns', 2, 'Box', 'off'); ylim(ax(1), [5 18]);
va = interp1(a.vo.t, a.vo.y, tt); vb = interp1(b.vo.t, b.vo.y, tt);
plot(ax(2), us(tt), 1e3*(va - mean(va)), 'Color', C('green')); plot(ax(2), us(tt), 1e3*(vb - mean(vb)), ':', 'Color', C('gray'));
ylabel(ax(2), 'V_{OUT} ripple (mV)'); xlabel(ax(2), 'time (µs), steady state'); xlim(ax(2), [0 6]);
legend(ax(2), {sprintf('2-phase %.1f mV p-p', 1e3*(max(va) - min(va))), sprintf('1-phase %.1f mV p-p', 1e3*(max(vb) - min(vb)))}, 'Location', 'north', 'NumColumns', 2, 'Box', 'off'); ylim(ax(2), [-6 9]);
ttl(f, 'Card 119  12 V → 4.8 V 20 A at 500 kHz, 2.2 µH per phase, 100 µF: two phases vs one');
footer(f, 'pc_119_two_phase'); exportFig(f, cfg, 'pc_119');
end

% =========================================================================
%  Card 120  Input-capacitor RMS current vs duty and phase count (chart)
% =========================================================================
function c120(cfg)
D = linspace(0.001, 0.999, 1000); col = {C('dark'), C('blue'), C('green'), C('red')};
[f, ax] = newFig(1, 1.6);
for N = 1:4
    mm = floor(N*D); y = sqrt(max((D - mm/N).*((mm + 1)/N - D), 0));
    plot(ax(1), D, y, 'Color', col{N});
end
ylabel(ax(1), 'I_{CIN,rms} / I_{OUT}'); xlabel(ax(1), 'duty cycle D = V_{OUT}/V_{IN}'); ylim(ax(1), [0 0.75]);
legend(ax(1), {'1 phase: √(D(1 − D))', '2 phases', '3 phases', '4 phases'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 0.5, 0.5, '1 phase at D = 0.5: half the load current, all in C_{IN}', -0.45, 0.07, C('dark'));
mark(ax(1), 0.5, 0, '2 phases at D = 0.5: pulses tile perfectly → zero', 0.03, 0.12, C('blue'));
ttl(f, 'Card 120  Input ripple current the input capacitors must carry, per amp of output');
chartFooter(f); exportFig(f, cfg, 'pc_120');
end

% =========================================================================
%  Card 121  Switching-frequency trade-off (chart)
% =========================================================================
function c121(cfg)
fs = logspace(log10(100e3), log10(5e6), 400); Vin = 12; Vo = 3.3; Io = 3; D = Vo/Vin;
Psw = 0.5*Vin*Io*(8e-9)*fs + 0.5*200e-12*Vin^2*fs + 12*10e-9*fs;
Pcond = Io^2*(0.02 + 0.015) + 0*fs; L = (Vin - Vo)*D./(0.3*Io*fs); Pcore = 0.05*(fs/500e3).^0.6;
Ptot = Psw + Pcond + Pcore;
[f, ax] = newFig(2, [1.2 0.8]);
semilogx(ax(1), fs/1e3, Psw, 'Color', C('red')); hold(ax(1), 'on'); semilogx(ax(1), fs/1e3, Pcond, 'Color', C('blue'));
semilogx(ax(1), fs/1e3, Pcore, 'Color', C('orange')); semilogx(ax(1), fs/1e3, Ptot, 'Color', C('dark'), 'LineWidth', 1.5); set(ax(1), 'XScale', 'log');
ylabel(ax(1), 'loss (W)'); legend(ax(1), {'switching + gate + C_{oss} (∝ f_{sw})', 'conduction (I²R)', 'core', 'total'}, 'Location', 'northwest', 'Box', 'off');
patch(ax(1), [530 1800 1800 530], [0 0 3 3], C('red'), 'FaceAlpha', 0.07, 'EdgeColor', 'none', 'HandleVisibility', 'off');
text(ax(1), 560, 2.7, 'AM band: keep f_{sw} out (automotive)', 'FontSize', 8, 'Color', C('red')); ylim(ax(1), [0 3]);
loglog(ax(2), fs/1e3, L*1e6, 'Color', C('green')); set(ax(2), 'XScale', 'log', 'YScale', 'log');
ylabel(ax(2), 'L for 30 % ripple (µH)'); ylim(ax(2), [0.3 50]); set(ax(2), 'YTick', [1 10]); xlabel(ax(2), 'switching frequency (kHz)');
mark(ax(2), 2000, interp1(fs, L, 2e6)*1e6, sprintf('2 MHz: %.1f µH', interp1(fs, L, 2e6)*1e6), 0.03, 0.15, C('green'));
mark(ax(2), 200, interp1(fs, L, 200e3)*1e6, sprintf('200 kHz: %.0f µH', interp1(fs, L, 200e3)*1e6), 0.03, -0.1, C('green'));
ttl(f, 'Card 121  12 V → 3.3 V 3 A buck: smaller magnetics vs rising switching loss (typical values)');
chartFooter(f); exportFig(f, cfg, 'pc_121');
end

% =========================================================================
%  Card 122  Minimum on-time (chart)
% =========================================================================
function c122(cfg)
Vin = linspace(5, 60, 400); Vo = 1; fsw = [0.3e6 1e6 2e6]; col = {C('green'), C('orange'), C('red')};
[f, ax] = newFig(1, 1.6);
for k = 1:3
    semilogy(ax(1), Vin, 1e9*Vo./(Vin*fsw(k)), 'Color', col{k}); hold(ax(1), 'on');
end
set(ax(1), 'YScale', 'log'); yline(ax(1), 80, '--', 't_{on,min} = 80 ns (typical)', 'Color', C('dark'), 'HandleVisibility', 'off');
patch(ax(1), [5 60 60 5], [1 1 80 80], C('red'), 'FaceAlpha', 0.07, 'EdgeColor', 'none', 'HandleVisibility', 'off');
ylabel(ax(1), 'required on-time (ns)'); xlabel(ax(1), 'V_{IN} (V), V_{OUT} = 1 V'); ylim(ax(1), [3 1000]);
legend(ax(1), {'300 kHz', '1 MHz', '2 MHz'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 48, 1e9/(48*2e6), '48 V at 2 MHz: 10 ns, impossible', 0.03, 0.1, C('red'));
mark(ax(1), 48, 1e9/(48*0.3e6), '48 V at 300 kHz: 69 ns, still marginal', -0.5, 0.1, C('green'));
text(ax(1), 7, 20, 'pulse skipping / loss of regulation', 'Color', C('red'), 'FontSize', 8);
ttl(f, 'Card 122  t_{on} = V_{OUT}/(V_{IN}·f_{sw}) has to stay above the controller''s minimum on-time');
chartFooter(f); exportFig(f, cfg, 'pc_122');
end

% =========================================================================
%  Card 123  Buck dropout (chart)
% =========================================================================
function c123(cfg)
Vin = linspace(4, 6, 400); Vset = 5; I = 2; R = 0.06;
v95 = min(Vset, 0.95*Vin - I*R); v100 = min(Vset, Vin - I*R);
[f, ax] = newFig(2, [1.2 0.8]);
plot(ax(1), Vin, Vin, ':', 'Color', C('gray')); plot(ax(1), Vin, v95, 'Color', C('red')); plot(ax(1), Vin, v100, 'Color', C('green'));
ylabel(ax(1), 'V_{OUT} (V)'); xlabel(ax(1), 'V_{IN} (V), 5 V setpoint, 2 A'); ylim(ax(1), [3.6 5.3]);
legend(ax(1), {'V_{IN}', 'D_{max} = 95 % (bootstrap refresh)', '100 % duty (charge-pump drive)'}, 'Location', 'southeast', 'Box', 'off');
k = find(v95 >= Vset - 1e-3, 1); mark(ax(1), Vin(k), Vset, sprintf('drops out below %.2f V', Vin(k)), 0.03, -0.25, C('red'));
k = find(v100 >= Vset - 1e-3, 1); mark(ax(1), Vin(k), Vset, sprintf('below %.2f V', Vin(k)), -0.2, 0.08, C('green'));
plot(ax(2), Vin, min(0.95, (Vset + I*R)./Vin)*100, 'Color', C('red')); plot(ax(2), Vin, min(1, (Vset + I*R)./Vin)*100, 'Color', C('green'));
ylabel(ax(2), 'duty (%)'); xlabel(ax(2), 'V_{IN} (V)');
ttl(f, 'Card 123  Buck near V_{IN} ≈ V_{OUT}: V_{OUT} ≈ D_{max}·V_{IN} − I·(R_{DS(on)} + DCR)');
chartFooter(f); exportFig(f, cfg, 'pc_123');
end

% ===== helpers copied verbatim from make_waveforms.m =====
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
    case 'purple', c = [0.494 0.184 0.557];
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

% ===== bridge copied verbatim from make_waveforms_ch16.m =====
function bridge(m, a, b, pos)
% Diodes: anode = L1, cathode = R1.  Output + at pos, output - at GND.
for k = 1:4, add(m, sprintf('D%d', k), lib('D'), 'Vf', '0.7', 'Ron', '0.05', 'Goff', '1e-9'); end
w(m, a, 'D1:L1'); w(m, 'D1:R1', pos); w(m, b, 'D2:L1'); w(m, 'D2:R1', pos);
w(m, 'GND:L1', 'D3:L1'); w(m, 'D3:R1', a); w(m, 'GND:L1', 'D4:L1'); w(m, 'D4:R1', b);
end
