function make_waveforms_ch03(qs)
%MAKE_WAVEFORMS_CH03 Build the Simscape models for the Chapter 3 (Field-Effect
% Transistors) questions, simulate them and export annotated waveform plots
% for the book (part 6 of each question).
%
%   make_waveforms_ch03          % all questions
%   make_waveforms_ch03([2 9])   % only Q3.2 and Q3.9
%
% Models are saved to simulations/models/q3_K_*.slx (open them in Simulink),
% plots to diagrams/waveforms/q3_K.png.  Requires Simulink + Simscape + Simscape Electrical.

if nargin < 1, qs = 1:55; end
here = fileparts(mfilename('fullpath'));
cfg.models = fullfile(here, 'models');
cfg.plots  = fullfile(here, '..', 'diagrams', 'waveforms');
if ~exist(cfg.models, 'dir'), mkdir(cfg.models); end
if ~exist(cfg.plots, 'dir'), mkdir(cfg.plots); end
load_system('fl_lib'); load_system('nesl_utility'); load_system('ee_lib');
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 8.5, 'defaultLineLineWidth', 1.6);

fns = arrayfun(@(k) str2func(sprintf('q%d', k)), 1:55, 'UniformOutput', false);
for q = qs
    fprintf('\n===== Question 3.%d =====\n', q);
    try
        fns{q}(cfg);
    catch e
        fprintf(2, 'Q3.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

% =========================================================================
%  Q3.1  n-channel enhancement MOSFET: ID vs VDS (linear and saturation regions)
% =========================================================================
function q1(cfg)
m = newModel('q3_1_mosfet_output_curves'); dcInit(m);
vg = [2.0 2.25 2.5]; nm = {'a', 'b', 'c'};
add(m, 'VDS', lib('CV')); gw(m, 'VDS:R2');
drive(m, 'vds', 'VDS:R1', [0 -0.5; 1 10], 'V');
vG(m, 'vd', 'VDS:L1');
for k = 1:3
    s = nm{k};
    fet(m, ['Q' s], 'NMOS', 0.052, 1.6, 'lam', '0.01', 'C_iss', '50', 'C_rss', '5');
    add(m, ['VG' s], lib('V'), 'v0', num2str(vg(k))); gw(m, ['VG' s ':R1']);
    w(m, ['VG' s ':L1'], ['Q' s ':L1']); gw(m, ['Q' s ':R2']);
    iMeas(m, ['i' s], 'VDS:L1', ['Q' s ':R1']);
end
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); vd = sig(o, 'vd'); I = cell(1, 3);
for k = 1:3, I{k} = sig(o, ['i' nm{k}]); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
k_ = 0.026; vth = 1.6; cols = {C('blue'), C('green'), C('red')};
for k = 1:3
    id10(k) = yat(vd.y, I{k}.y, 10); id5(k) = yat(vd.y, I{k}.y, 5);
    r0(k) = 0.1/(yat(vd.y, I{k}.y, 0.05) - yat(vd.y, I{k}.y, -0.05));
    fprintf('VGS %.2f: ID(5V) %.2f mA, ID(10V) %.2f mA, rDS(0) %.1f ohm, k(VGS-Vth)^2 = %.2f mA, 1/(2k(VGS-Vth)) = %.1f\n', ...
        vg(k), 1e3*id5(k), 1e3*id10(k), r0(k), 1e3*k_*(vg(k)-vth)^2, 1/(2*k_*(vg(k)-vth)));
end
[f, ax] = newFig(2, [1.5 1.1]);
for k = 1:3, plot(ax(1), vd.y, 1e3*I{k}.y, 'Color', cols{k}); end
vb = linspace(0, 1.25, 50); plot(ax(1), vb, 1e3*k_*vb.^2, '--', 'Color', C('gray'), 'LineWidth', 1);
xlim(ax(1), [0 10]); ylim(ax(1), [0 42]); ylabel(ax(1), 'I_D (mA)'); xlabel(ax(1), 'V_{DS} (V)');
ttl(f, 'Q3.1  n-channel enhancement MOSFET (V_{th} = 1.6 V, k = 26 mA/V^2): drain curves');
legend(ax(1), {'V_{GS} = 2.00 V', 'V_{GS} = 2.25 V', 'V_{GS} = 2.50 V', 'edge: V_{DS} = V_{GS} - V_{th}'}, 'Location', 'northeast', 'Box', 'off');
for k = 1:3
    mark(ax(1), 5, 1e3*id5(k), sprintf('%.1f mA (k(V_{GS}-V_{th})^2 = %.1f)', 1e3*id5(k), 1e3*k_*(vg(k)-vth)^2), 0.03, 0.09, cols{k});
end
text(ax(1), 0.12, 36, {'linear', '(resistor)'}, 'FontSize', 8, 'Color', C('dark'));
text(ax(1), 1.6, 38, 'saturation (current source)', 'FontSize', 8, 'Color', C('dark'));
z = vd.y > -0.5 & vd.y < 0.5;
for k = 1:3, plot(ax(2), vd.y(z), 1e3*I{k}.y(z), 'Color', cols{k}); end
xline(ax(2), 0, ':', 'Color', C('gray')); yline(ax(2), 0, ':', 'Color', C('gray'));
xlim(ax(2), [-0.5 0.5]); ylim(ax(2), [-16 16]); ylabel(ax(2), 'I_D (mA)'); xlabel(ax(2), 'V_{DS} (V), zoom around zero');
for k = 1:3
    mark(ax(2), 0.05, 1e3*yat(vd.y, I{k}.y, 0.05), sprintf('V_{GS} = %.2f V: r_{DS} = %.0f \\Omega near 0 V', vg(k), r0(k)), 0.12, -0.15*k, cols{k});
end
text(ax(2), -0.47, 12, 'works for negative V_{DS} too', 'FontSize', 8, 'Color', C('dark'));
footer(f, m); exportFig(f, cfg, 'q3_1');
end

% =========================================================================
%  Q3.2  MOSFET lamp switch: 10 MOhm gate resistor, floating gate, partial drive
% =========================================================================
function q2(cfg)
m = newModel('q3_2_lamp_switch'); dcInit(m);
add(m, 'V10', lib('V'), 'v0', '10'); gw(m, 'V10:R1');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Lamp' s], lib('R'), 'R', '100');
    fet(m, ['Q' s], 'NMOS', 0.052, 1.6, 'C_iss', '50', 'C_rss', '5', 'v_Cgs_specify', 'on', 'v_Cgs_priority', 'High', 'v_Cgs', '0');
    iMeas(m, ['i' s], 'V10:L1', ['Lamp' s ':L1']); w(m, ['Lamp' s ':R1'], ['Q' s ':R1']); gw(m, ['Q' s ':R2']);
    add(m, ['Rlk' s], lib('R'), 'R', '1e12'); w(m, ['Q' s ':L1'], ['Rlk' s ':L1']); gw(m, ['Rlk' s ':R1']);
    vG(m, ['vg' s], ['Q' s ':L1']); vG(m, ['vd' s], ['Q' s ':R1']);
end
% case a: 10 V through 10 MOhm, then the gate wire is cut (switch opens) at 6 ms
add(m, 'Vga', lib('CV')); gw(m, 'Vga:R2');
drive(m, 'vga', 'Vga:R1', [0 0; 0.5e-3 0; 0.5e-3 + 1e-7 10; 12e-3 10], 'V');
add(m, 'Rga', lib('R'), 'R', '10e6'); add(m, 'SWa', lib('SW'), 'R_closed', '1', 'G_open', '1e-15');
w(m, 'Vga:L1', 'Rga:L1'); w(m, 'Rga:R1', 'SWa:L1'); w(m, 'SWa:R2', 'Qa:L1');
drive(m, 'swa', 'SWa:R1', [0 1; 6e-3 1; 6e-3 + 1e-7 0; 12e-3 0], '1');
% case b: gate driven to only 2.5 V (through 1 kOhm)
add(m, 'Vgb', lib('CV')); gw(m, 'Vgb:R2');
drive(m, 'vgb', 'Vgb:R1', [0 0; 0.5e-3 0; 0.5e-3 + 1e-7 2.5; 12e-3 2.5], 'V');
add(m, 'Rgb', lib('R'), 'R', '1000'); w(m, 'Vgb:L1', 'Rgb:L1'); w(m, 'Rgb:R1', 'Qb:L1');
simCfg(m, 12e-3, 'MaxStep', '5e-6');
o = sim(m); vga = sig(o, 'vga'); vgb = sig(o, 'vgb'); vda = sig(o, 'vda'); vdb = sig(o, 'vdb'); ia = sig(o, 'ia'); ib = sig(o, 'ib');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t90 = ia.t(find(ia.y > 0.09 & ia.t > 0.5e-3, 1)) - 0.5e-3; vth_t = vga.t(find(vga.y > 1.6, 1)) - 0.5e-3;
vdon = interp1(vda.t, vda.y, 5.9e-3); vdfl = vda.y(end); vgfl = vga.y(end); Pa = vdon*interp1(ia.t, ia.y, 5.9e-3);
vdbf = vdb.y(end); ibf = ib.y(end); Pb = vdbf*ibf;
fprintf('a: gate reaches Vth after %.3f ms, lamp >90 mA after %.3f ms; on: Vds %.3f V, P %.1f mW; floating at 12 ms: Vg %.3f V, Vds %.3f V\n', ...
    1e3*vth_t, 1e3*t90, vdon, 1e3*Pa, vgfl, vdfl);
fprintf('b: Vgs 2.5 V: ID %.1f mA, Vds %.2f V, P %.0f mW\n', 1e3*ibf, vdbf, 1e3*Pb);
[f, ax] = newFig(2, [1.2 1.4]);
ms = 1e3;
plot(ax(1), vga.t*ms, vga.y, 'Color', C('blue')); plot(ax(1), vgb.t*ms, vgb.y, 'Color', C('red'));
xline(ax(1), 6, '--', 'Color', C('gray'));
text(ax(1), 6.15, 6.5, {'gate wire cut:', 'C_{iss} holds the charge'}, 'FontSize', 8, 'Color', C('gray'));
xlim(ax(1), [0 12]); ylim(ax(1), [-1.8 11.5]); ylabel(ax(1), 'V_{GS} (V)');
ttl(f, 'Q3.2  2N7000-class MOSFET switching a 10 V, 100 \Omega (0.1 A) lamp');
legend(ax(1), {'10 V through 10 M\Omega', 'gate driven to only 2.5 V'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 1e3*vth_t + 0.5, 1.6, sprintf('V_{th} reached after %.2f ms (\\tau = 10 M\\Omega \\times C_{iss} \\approx 0.5 ms)', 1e3*vth_t), 0.05, 0.25, C('blue'));
plot(ax(2), vda.t*ms, vda.y, 'Color', C('blue')); plot(ax(2), vdb.t*ms, vdb.y, 'Color', C('red'));
xline(ax(2), 6, '--', 'Color', C('gray'));
xlim(ax(2), [0 12]); ylim(ax(2), [-0.5 11.5]); ylabel(ax(2), 'V_{DS} (V)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 4, vdon, sprintf('full drive: V_{DS} = %.2f V, P = %.0f mW', vdon, 1e3*Pa), 0.02, 0.2, C('blue'));
mark(ax(2), 9.5, vdfl, sprintf('floating gate: still on, V_{DS} = %.2f V', vdfl), -0.03, 0.35, C('blue'));
mark(ax(2), 3, vdbf, sprintf('V_{GS} = 2.5 V: I_D = %.0f mA, V_{DS} = %.1f V, P = %.0f mW', 1e3*ibf, vdbf, 1e3*Pb), 0.02, -0.2, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_2');
end

% =========================================================================
%  Q3.3  Transfer curves: enhancement MOSFET, depletion MOSFET, n-JFET
% =========================================================================
function q3(cfg)
m = newModel('q3_3_transfer_curves'); dcInit(m);
add(m, 'VD', lib('V'), 'v0', '10'); gw(m, 'VD:R1');
add(m, 'VG', lib('CV')); gw(m, 'VG:R2');
drive(m, 'vg', 'VG:R1', [0 -4; 1 4], 'V');
vG(m, 'vgs', 'VG:L1');
fet(m, 'Qe', 'NMOS', 0.0025, 1.6, 'C_iss', '50', 'C_rss', '5');
fet(m, 'Qd', 'NMOS', 0.0025, -2.5, 'C_iss', '50', 'C_rss', '5');
add(m, 'J', ee('NJFET'), 'parameterization', 'ee.enum.semiconductors.paramJFET.equationParameters', ...
    'Beta', '1.25e-3', 'Vt0', '-2', 'Lchannel', '0', 'IS', '1e-14');
for s = {'e', 'd'}
    w(m, 'VG:L1', ['Q' s{1} ':L1']); gw(m, ['Q' s{1} ':R2']); iMeas(m, ['i' s{1}], 'VD:L1', ['Q' s{1} ':R1']);
end
add(m, 'RgJ', lib('R'), 'R', '1000'); iMeas(m, 'ig', 'VG:L1', 'RgJ:L1'); w(m, 'RgJ:R1', 'J:L1'); gw(m, 'J:R2');
iMeas(m, 'ij', 'VD:L1', 'J:R1'); vG(m, 'vgj', 'J:L1');
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); vgs = sig(o, 'vgs'); ie = sig(o, 'ie'); id = sig(o, 'id'); ij = sig(o, 'ij'); ig = sig(o, 'ig'); vgj = sig(o, 'vgj');
z = vgs.t > 0.005; vgs = cut(vgs, z); ie = cut(ie, z); id = cut(id, z); ij = cut(ij, z); ig = cut(ig, z); vgj = cut(vgj, z);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
x = vgs.y; ie0 = yat(x, ie.y, 0); id0 = yat(x, id.y, 0); ij0 = yat(x, ij.y, 0);
ie4 = yat(x, ie.y, 4); igmax = max(ig.y); vgjmax = max(vgj.y);
fprintf('ID at VGS=0: enh %.3f mA, depl %.3f mA, JFET %.3f mA; enh at 4 V %.2f mA; JFET gate: max Vgs %.3f V, Ig %.2f mA\n', ...
    1e3*ie0, 1e3*id0, 1e3*ij0, 1e3*ie4, vgjmax, 1e3*igmax);
[f, ax] = newFig(2, [1.6 0.9]);
plot(ax(1), x, 1e3*ie.y, 'Color', C('blue')); plot(ax(1), x, 1e3*id.y, 'Color', C('green')); plot(ax(1), vgj.y, 1e3*ij.y, 'Color', C('red'));
xline(ax(1), 0, ':', 'Color', C('gray'));
xlim(ax(1), [-4 4]); ylim(ax(1), [-0.5 16]); ylabel(ax(1), 'I_D (mA) at V_{DS} = 10 V');
ttl(f, 'Q3.3  Same square law, shifted along V_{GS}: enhancement, depletion and JFET transfer curves');
legend(ax(1), {'enhancement n-MOSFET (V_{th} = +1.6 V)', 'depletion n-MOSFET (V_{th} = -2.5 V)', 'n-JFET (V_P = -2 V, I_{DSS} = 5 mA)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 0, 1e3*ie0, sprintf('enhancement: off at 0 V (%.0f mA)', 1e3*ie0), 0.04, 0.12, C('blue'));
mark(ax(1), 0, 1e3*id0, sprintf('depletion: %.1f mA at V_{GS} = 0', 1e3*id0), 0.04, 0.2, C('green'));
mark(ax(1), 0, 1e3*ij0, sprintf('JFET: I_{DSS} = %.1f mA at V_{GS} = 0', 1e3*ij0), -0.04, 0.12, C('red'));
mark(ax(1), vgjmax, 1e3*max(ij.y), sprintf('JFET stops at V_{GS} = %.2f V: gate diode conducts', vgjmax), 0.03, -0.2, C('red'));
plot(ax(2), vgj.y, 1e3*ig.y, 'Color', C('red'));
xlim(ax(2), [-4 4]); ylim(ax(2), [-0.2 max(1e3*igmax*1.3, 1)]); ylabel(ax(2), 'I_G JFET (mA)'); xlabel(ax(2), 'V_{GS} (V)');
mark(ax(2), vgjmax, 1e3*igmax, sprintf('JFET gate conducts: %.1f mA at V_{GS} = %.2f V (1 k\\Omega gate resistor)', 1e3*igmax, vgjmax), -0.04, -0.1, C('red'));
text(ax(2), -3.8, 1.8, 'MOSFET gates: zero current at any V_{GS} (insulated)', 'FontSize', 8, 'Color', C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_3');
end

% =========================================================================
%  Q3.4  Floating gate at power-up: Cgd pulls the gate above Vth
% =========================================================================
function q4(cfg)
m = newModel('q3_4_floating_gate');
add(m, 'Vr', lib('CV')); gw(m, 'Vr:R2');
drive(m, 'vr', 'Vr:R1', [0 0; 0.1e-3 0; 0.2e-3 12; 3e-3 12], 'V');
vG(m, 'vrail', 'Vr:L1');
nm = {'a', 'b', 'c'}; rpd = {'1e12', '1e5', '1e4'};
for k = 1:3
    s = nm{k};
    add(m, ['RL' s], lib('R'), 'R', '12');
    fet(m, ['Q' s], 'NMOS', 0, 0, 'parameterization', 'ee.enum.mosfet.parameterization.datasheet', 'Rds', '0.025', 'Id', '6', 'Vgs', '10', 'Vth', '1.7', 'C_iss', '350', 'C_rss', '80');
    iMeas(m, ['i' s], 'Vr:L1', ['RL' s ':L1']); w(m, ['RL' s ':R1'], ['Q' s ':R1']); gw(m, ['Q' s ':R2']);
    add(m, ['Rpd' s], lib('R'), 'R', rpd{k}); w(m, ['Q' s ':L1'], ['Rpd' s ':L1']); gw(m, ['Rpd' s ':R1']);
    vG(m, ['vg' s], ['Q' s ':L1']); vG(m, ['vd' s], ['Q' s ':R1']);
end
simCfg(m, 3e-3, 'MaxStep', '2e-7');
o = sim(m); r = struct();
for k = 1:3, r(k).vg = sig(o, ['vg' nm{k}]); r(k).vd = sig(o, ['vd' nm{k}]); r(k).i = sig(o, ['i' nm{k}]); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:3
    r(k).vgpk = max(r(k).vg.y); r(k).ifin = r(k).i.y(end); r(k).vdfin = r(k).vd.y(end); r(k).P = r(k).ifin*r(k).vdfin; r(k).ipk = max(r(k).i.y);
    fprintf('pulldown %s: Vg peak %.2f V, I peak %.3f A, final I %.3f A, Vds %.2f V, P %.2f W\n', rpd{k}, r(k).vgpk, r(k).ipk, r(k).ifin, r(k).vdfin, r(k).P);
end
[f, ax] = newFig(2, [1.2 1.4]);
ms = 1e3; cols = {C('red'), C('orange'), C('blue')};
for k = 1:3, plot(ax(1), r(k).vg.t*ms, r(k).vg.y, 'Color', cols{k}); end
yline(ax(1), 1.7, '--', 'Color', C('gray')); text(ax(1), 2.4, 1.45, 'V_{th} = 1.7 V', 'FontSize', 8, 'Color', C('gray'));
xlim(ax(1), [0 3]); ylim(ax(1), [-0.2 3.6]); ylabel(ax(1), 'V_{GS} (V)');
ttl(f, 'Q3.4  12 V rail switched on (100 µs ramp) onto a low-side MOSFET whose gate is not driven yet');
legend(ax(1), {'gate floating', '100 k\Omega pull-down', '10 k\Omega pull-down'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 1.5, interp1(r(1).vg.t, r(1).vg.y, 1.5e-3), sprintf('floating: parked at %.2f V, stays there', r(1).vg.y(end)), 0.03, -0.3, cols{1});
[~, j] = max(r(2).vg.y); mark(ax(1), r(2).vg.t(j)*ms, r(2).vgpk, sprintf('100 k: %.2f V peak', r(2).vgpk), 0.04, 0.15, cols{2});
[~, j] = max(r(3).vg.y); mark(ax(1), r(3).vg.t(j)*ms, r(3).vgpk, sprintf('10 k: %.2f V peak', r(3).vgpk), 0.08, 0.05, cols{3});
for k = 1:3, plot(ax(2), r(k).i.t*ms, r(k).i.y, 'Color', cols{k}); end
xlim(ax(2), [0 3]); ylim(ax(2), [-0.05 1.1]); ylabel(ax(2), 'load current (A)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 2.2, r(1).ifin, sprintf('floating gate: load half on, %.2f A, MOSFET burns %.1f W', r(1).ifin, r(1).P), -0.03, 0.2, cols{1});
mark(ax(2), 2.2, r(3).ifin, sprintf('with pull-down: %.0f mA, load stays off', 1e3*max(r(2).ifin, r(3).ifin)), -0.03, 0.12, cols{3});
footer(f, m); exportFig(f, cfg, 'q3_4');
end

% =========================================================================
%  Q3.5  Common-source inductance: 5 nH shared by the gate loop slows switching
% =========================================================================
function q5(cfg)
m = newModel('q3_5_common_source_inductance'); dcInit(m);
nm = {'a', 'b'}; ls = {'5e-9', '5e-9'};
for k = 1:2
    s = nm{k};
    add(m, ['V' s], lib('V'), 'v0', '24'); gw(m, ['V' s ':R1']);
    add(m, ['RL' s], lib('R'), 'R', '2.4');
    fet(m, ['Q' s], 'NMOS', 0, 0, 'parameterization', 'ee.enum.mosfet.parameterization.datasheet', 'Rds', '0.01', 'Id', '20', 'Vgs', '10', 'Vth', '3', 'RD', '0.001', 'C_iss', '2000', 'C_rss', '150');
    add(m, ['Ls' s], lib('L'), 'l', ls{k}, 'l_unit', 'H', 'r', '0', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
    iMeas(m, ['i' s], ['V' s ':L1'], ['RL' s ':L1']); w(m, ['RL' s ':R1'], ['Q' s ':R1']);
    w(m, ['Q' s ':R2'], ['Ls' s ':L1']); gw(m, ['Ls' s ':R1']);
    add(m, ['Dr' s], lib('CV')); add(m, ['Rg' s], lib('R'), 'R', '4.7');
    w(m, ['Dr' s ':L1'], ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['Q' s ':L1']);
    drive(m, ['g' s], ['Dr' s ':R1'], [0 0; 100e-9 0; 101e-9 12; 600e-9 12; 601e-9 0; 1.2e-6 0], 'V');
    vMeas(m, ['vgs' s], ['Q' s ':L1'], ['Q' s ':R2']); vMeas(m, ['vds' s], ['Q' s ':R1'], ['Q' s ':R2']);
end
gw(m, 'Dra:R2');          % a: driver returns to power ground (after Ls)
w(m, 'Drb:R2', 'Qb:R2');           % b: Kelvin source, driver returns to the die source
simCfg(m, 1.2e-6, 'MaxStep', '2e-10');
o = sim(m); r = struct();
for k = 1:2, r(k).vgs = sig(o, ['vgs' nm{k}]); r(k).vds = sig(o, ['vds' nm{k}]); r(k).i = sig(o, ['i' nm{k}]); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2
    t = r(k).i.t; ii = r(k).i.y; imax = mean(ii(t > 400e-9 & t < 550e-9));
    t10 = t(find(ii > 0.1*imax & t > 100e-9, 1)); t90 = t(find(ii > 0.9*imax & t > 100e-9, 1));
    j = t > 600e-9; tf90 = t(find(j & ii < 0.9*imax, 1)); tf10 = t(find(j & ii < 0.1*imax, 1));
    tt = linspace(0, 1.2e-6, 120001)'; p = interp1(r(k).vds.t, r(k).vds.y, tt).*interp1(t, ii, tt);
    Eon = trapz(tt(tt < 600e-9), p(tt < 600e-9)); Eoff = trapz(tt(tt >= 600e-9), p(tt >= 600e-9));
    r(k).tr = (t90 - t10)*1e9; r(k).tf = (tf10 - tf90)*1e9; r(k).Eon = Eon*1e6; r(k).Eoff = Eoff*1e6; r(k).imax = imax;
    fprintf('case %d: I %.2f A, current rise %.1f ns, fall %.1f ns, Eon %.2f uJ, Eoff %.2f uJ\n', k, imax, r(k).tr, r(k).tf, r(k).Eon, r(k).Eoff);
end
[f, ax] = newFig(2, [1.3 1.3]);
ns = 1e9; cols = {C('red'), C('blue')};
for k = 1:2
    plot(ax(1), r(k).i.t*ns, r(k).i.y, 'Color', cols{k}); plot(ax(1), r(k).vgs.t*ns, r(k).vgs.y, ':', 'Color', cols{k}, 'LineWidth', 1.3);
end
xlim(ax(1), [95 150]); ylim(ax(1), [-0.5 14.5]); ylabel(ax(1), 'I_D (A), V_{GS} (V, dotted)'); xlabel(ax(1), 'turn-on (ns)');
ttl(f, 'Q3.5  24 V, 10 A low-side switch, 4.7 \Omega gate drive: 5 nH of source inductance in the gate loop');
legend(ax(1), {'I_D, driver returns to power GND (5 nH shared)', 'V_{GS}', 'I_D, Kelvin source pin', 'V_{GS}'}, 'Location', 'southeast', 'Box', 'off', 'NumColumns', 2);
tm = r(1).i.t(find(r(1).i.y > 5, 1))*ns; mark(ax(1), tm, 5, sprintf('shared: 10-90 %% in %.1f ns, E_{on} = %.2f µJ', r(1).tr, r(1).Eon), 0.06, 0.32, cols{1});
tm = r(2).i.t(find(r(2).i.y > 5, 1))*ns; mark(ax(1), tm, 5, sprintf('Kelvin: 10-90 %% in %.1f ns, E_{on} = %.2f µJ', r(2).tr, r(2).Eon), -0.03, 0.42, cols{2});
for k = 1:2
    plot(ax(2), r(k).i.t*ns, r(k).i.y, 'Color', cols{k}); plot(ax(2), r(k).vgs.t*ns, r(k).vgs.y, ':', 'Color', cols{k}, 'LineWidth', 1.3);
end
xlim(ax(2), [595 650]); ylim(ax(2), [-0.5 14.5]); ylabel(ax(2), 'I_D (A), V_{GS} (V, dotted)'); xlabel(ax(2), 'turn-off (ns)');
j = r(1).i.t > 600e-9; tm = r(1).i.t(find(j & r(1).i.y < 5, 1))*ns;
mark(ax(2), tm, 5, sprintf('shared: fall %.1f ns, E_{off} = %.2f µJ', r(1).tf, r(1).Eoff), 0.06, 0.3, cols{1});
j = r(2).i.t > 600e-9; tm = r(2).i.t(find(j & r(2).i.y < 5, 1))*ns;
mark(ax(2), tm, 5, sprintf('Kelvin: fall %.1f ns, E_{off} = %.2f µJ', r(2).tf, r(2).Eoff), 0.06, -0.3, cols{2});
footer(f, m); exportFig(f, cfg, 'q3_5');
end

% =========================================================================
%  Q3.6  JFET spread: fixed gate bias versus source-resistor self-bias
% =========================================================================
function q6(cfg)
m = newModel('q3_6_jfet_bias_spread'); dcInit(m);
idss = [2 5 10]*1e-3; vp = [-0.8 -2 -4]; nm = {'a', 'b', 'c'};
add(m, 'VD', lib('V'), 'v0', '10'); gw(m, 'VD:R1');
add(m, 'VG', lib('CV')); gw(m, 'VG:R2'); drive(m, 'vg', 'VG:R1', [0 -4.5; 1 0], 'V'); vG(m, 'vgs', 'VG:L1');
for k = 1:3
    s = nm{k};
    jfet(m, ['J' s], idss(k), vp(k));
    w(m, 'VG:L1', ['J' s ':L1']); gw(m, ['J' s ':R2']); iMeas(m, ['i' s], 'VD:L1', ['J' s ':R1']);
end
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); vg = sig(o, 'vgs'); I = cell(1, 3); for k = 1:3, I{k} = sig(o, ['i' nm{k}]); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = vg.t > 0.005; x = vg.y(z); rs = 470; cols = {C('blue'), C('green'), C('red')};
for k = 1:3
    y = I{k}.y(z); fix(k) = yat(x, y, -0.6);
    d = y - (-x/rs); j = find(d(1:end-1) .* d(2:end) <= 0, 1); sb(k) = y(j); vsb(k) = x(j);
    fprintf('part %d (IDSS %.0f mA, Vp %.1f): fixed VGS=-0.6 V -> %.3f mA; self-bias 470 ohm -> %.3f mA at VGS %.3f V\n', k, 1e3*idss(k), vp(k), 1e3*fix(k), 1e3*sb(k), vsb(k));
end
[f, ax] = newFig(1, 2.4);
for k = 1:3, plot(ax(1), x, 1e3*I{k}.y(z), 'Color', cols{k}); end
xv = linspace(-4.5, 0, 50); plot(ax(1), xv, -1e3*xv/rs, '--', 'Color', C('dark'), 'LineWidth', 1.1);
xline(ax(1), -0.6, ':', 'Color', C('gray'), 'LineWidth', 1.2);
xlim(ax(1), [-4.5 0.05]); ylim(ax(1), [0 11]); xlabel(ax(1), 'V_{GS} (V)'); ylabel(ax(1), 'I_D (mA)');
ttl(f, 'Q3.6  Three JFETs from the same family (I_{DSS} 2-10 mA, V_P -0.8 to -4 V): two ways to bias them');
legend(ax(1), {'I_{DSS} = 2 mA, V_P = -0.8 V', 'I_{DSS} = 5 mA, V_P = -2 V', 'I_{DSS} = 10 mA, V_P = -4 V', 'self-bias line I_D = -V_{GS}/470 \Omega'}, 'Location', 'northwest', 'Box', 'off');
fdx = [-0.3 0.04 0.04]; fdy = [0.06 0.2 0.08]; sdx = [-0.08 -0.25 -0.15]; sdy = [0.55 0.33 0.25];
for k = 1:3
    mark(ax(1), -0.6, 1e3*fix(k), sprintf('fixed -0.6 V: %.2f mA', 1e3*fix(k)), fdx(k), fdy(k), cols{k});
    mark(ax(1), vsb(k), 1e3*sb(k), sprintf('470 \\Omega: %.2f mA', 1e3*sb(k)), sdx(k), sdy(k), cols{k});
end
text(ax(1), -1.75, 10.5, 'dotted: fixed bias V_{GS} = -0.6 V', 'FontSize', 8, 'Color', C('gray'));
footer(f, m); exportFig(f, cfg, 'q3_6');
end

% =========================================================================
%  Q3.7  Vth spread: driving a 1 A load from a 3.3 V GPIO
% =========================================================================
function q7(cfg)
m = newModel('q3_7_vth_spread_gpio'); dcInit(m);
vth = [1.0 1.8 2.5]; nm = {'a', 'b', 'c'};
add(m, 'V12', lib('V'), 'v0', '12'); gw(m, 'V12:R1');
add(m, 'VG', lib('CV')); gw(m, 'VG:R2'); drive(m, 'vg', 'VG:R1', [0 0; 1 5], 'V'); vG(m, 'vgs', 'VG:L1');
for k = 1:3
    s = nm{k};
    add(m, ['RL' s], lib('R'), 'R', '12');
    fet(m, ['Q' s], 'NMOS', 2, vth(k), 'C_iss', '400', 'C_rss', '50');
    iMeas(m, ['i' s], 'V12:L1', ['RL' s ':L1']); w(m, ['RL' s ':R1'], ['Q' s ':R1']); gw(m, ['Q' s ':R2']);
    w(m, 'VG:L1', ['Q' s ':L1']); vG(m, ['vd' s], ['Q' s ':R1']);
end
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); vg = sig(o, 'vgs'); z = vg.t > 0.005; x = vg.y(z);
cols = {C('blue'), C('green'), C('red')};
for k = 1:3
    i = sig(o, ['i' nm{k}]); v = sig(o, ['vd' nm{k}]); r(k).i = i.y(z); r(k).p = i.y(z).*v.y(z);
    r(k).i33 = yat(x, r(k).i, 3.3); r(k).p33 = yat(x, r(k).p, 3.3); r(k).v33 = yat(x, v.y(z), 3.3);
    fprintf('Vth %.1f: at 3.3 V gate: I %.3f A, Vds %.3f V, P %.3f W; peak P %.2f W\n', vth(k), r(k).i33, r(k).v33, r(k).p33, max(r(k).p));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.2 1.3]);
for k = 1:3, plot(ax(1), x, r(k).i, 'Color', cols{k}); end
xline(ax(1), 3.3, '--', 'Color', C('gray'));
xlim(ax(1), [0 5]); ylim(ax(1), [-0.05 1.25]); ylabel(ax(1), 'load current (A)');
ttl(f, 'Q3.7  12 V, 12 \Omega load switched by a MOSFET from a 3.3 V GPIO: datasheet V_{th} = 1.0-2.5 V');
legend(ax(1), {'V_{th} = 1.0 V (min)', 'V_{th} = 1.8 V (typ)', 'V_{th} = 2.5 V (max)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 3.3, r(3).i33, sprintf('max-V_{th} part: only %.2f A', r(3).i33), 0.04, -0.15, cols{3});
mark(ax(1), 3.3, r(2).i33, sprintf('typ: %.3f A', r(2).i33), 0.06, 0.08, cols{2});
for k = 1:3, plot(ax(2), x, r(k).p, 'Color', cols{k}); end
xline(ax(2), 3.3, '--', 'Color', C('gray')); text(ax(2), 3.55, 1.9, '\leftarrow 3.3 V GPIO high', 'FontSize', 8, 'Color', C('gray'));
xlim(ax(2), [0 5]); ylim(ax(2), [0 3.3]); ylabel(ax(2), 'MOSFET dissipation (W)'); xlabel(ax(2), 'V_{GS} (V)');
mark(ax(2), 3.3, r(3).p33, sprintf('%.2f W: stuck in the current-source region', r(3).p33), 0.07, -0.05, cols{3});
mark(ax(2), 3.3, r(2).p33, sprintf('typ %.2f W, min-V_{th} %.2f W', r(2).p33, r(1).p33), 0.06, 0.12, cols{2});
footer(f, m); exportFig(f, cfg, 'q3_7');
end

% =========================================================================
%  Q3.8  Bench measurement of Vth: diode-connected MOSFET, sqrt(ID) extrapolation
% =========================================================================
function q8(cfg)
m = newModel('q3_8_vth_measurement'); dcInit(m);
fet(m, 'Q', 'NMOS', 0.1, 2.1, 'C_iss', '400', 'C_rss', '50');
add(m, 'Is', lib('CI')); w(m, 'Is:L1', 'Q:R1'); gw(m, 'Is:R2');
drive(m, 'is', 'Is:R1', [0 0; 1 10e-3], 'A');
w(m, 'Q:R1', 'Q:L1'); gw(m, 'Q:R2'); vG(m, 'vgs', 'Q:L1');
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vgs');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
id = interp1([0 1], [0 10e-3], v.t); z = v.t > 0.01;
v250 = yat(id(z), v.y(z), 250e-6); v1m = yat(id(z), v.y(z), 1e-3);
j = id > 2e-3 & id < 8e-3; pp = polyfit(v.y(j), sqrt(id(j)), 1); vext = -pp(2)/pp(1); kfit = pp(1)^2;
fprintf('VGS at 250 uA %.3f V, at 1 mA %.3f V, at 10 mA %.3f V; sqrt-extrapolated Vth %.3f V, k %.1f mA/V^2\n', v250, v1m, v.y(end), vext, 1e3*kfit);
[f, ax] = newFig(2, [1.2 1.3]);
plot(ax(1), 1e3*id(z), v.y(z), 'Color', C('blue'));
xlim(ax(1), [0 10]); ylim(ax(1), [1.9 2.7]); xlabel(ax(1), 'forced drain = gate current I_D (mA)'); ylabel(ax(1), 'V_{GS} = V_{DS} (V)');
ttl(f, 'Q3.8  Measuring V_{th}: diode-connected MOSFET fed from a swept current source');
mark(ax(1), 0.25, v250, sprintf('datasheet-style V_{th} at 250 µA: %.3f V', v250), 0.15, -0.18, C('red'));
mark(ax(1), 1, v1m, sprintf('at 1 mA: %.3f V', v1m), 0.1, 0.4, C('blue'));
plot(ax(2), v.y(z), sqrt(1e3*id(z)), 'Color', C('blue'));
vv = linspace(vext, 2.7, 20); plot(ax(2), vv, polyval(pp, vv)*sqrt(1e3), '--', 'Color', C('red'), 'LineWidth', 1.1);
xlim(ax(2), [1.9 2.7]); ylim(ax(2), [0 3.4]); xlabel(ax(2), 'V_{GS} (V)'); ylabel(ax(2), '\surd(I_D / mA)');
mark(ax(2), vext, 0, sprintf('straight-line intercept: V_{th} = %.3f V', vext), 0.05, 0.25, C('red'));
text(ax(2), 2.45, 0.6, sprintf('slope^2 = k = %.0f mA/V^2', 1e3*kfit), 'FontSize', 8, 'Color', C('red'));
footer(f, m); exportFig(f, cfg, 'q3_8');
end

% =========================================================================
%  Q3.9  MOSFET differential pair: 8 mV Vth mismatch from a 2 K thermal gradient
% =========================================================================
function q9(cfg)
m = newModel('q3_9_pair_gradient'); dcInit(m);
dv = [0 0.008 0.0005]; nm = {'a', 'b', 'c'};
add(m, 'VP', lib('V'), 'v0', '10'); gw(m, 'VP:R1');
add(m, 'VN', lib('V'), 'v0', '5'); gw(m, 'VN:L1');
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [0 -0.05; 1 0.05], 'V'); vG(m, 'vin', 'Vi:L1');
for k = 1:3
    s = nm{k};
    fet(m, ['QA' s], 'NMOS', 0.02, 1.5, 'C_iss', '20', 'C_rss', '2');
    fet(m, ['QB' s], 'NMOS', 0.02, 1.5 + dv(k), 'C_iss', '20', 'C_rss', '2');
    add(m, ['RA' s], lib('R'), 'R', '5000'); add(m, ['RB' s], lib('R'), 'R', '5000');
    add(m, ['It' s], lib('CI')); w(m, ['It' s ':L1'], 'VN:R1'); w(m, ['It' s ':R2'], ['QA' s ':R2']);
    drive(m, ['it' s], ['It' s ':R1'], [0 2e-3; 1 2e-3], 'A');
    w(m, ['QA' s ':R2'], ['QB' s ':R2']);
    w(m, 'VP:L1', ['RA' s ':L1']); w(m, ['RA' s ':R1'], ['QA' s ':R1']);
    w(m, 'VP:L1', ['RB' s ':L1']); w(m, ['RB' s ':R1'], ['QB' s ':R1']);
    w(m, 'Vi:L1', ['QA' s ':L1']); gw(m, ['QB' s ':L1']);
    vMeas(m, ['vo' s], ['QB' s ':R1'], ['QA' s ':R1']);
end
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); vi = sig(o, 'vin'); z = vi.t > 0.005; x = vi.y(z);
cols = {C('blue'), C('red'), C('green')};
for k = 1:3
    v = sig(o, ['vo' nm{k}]); r(k).v = v.y(z); r(k).vos = yat(r(k).v, x, 0); r(k).v0 = yat(x, r(k).v, 0);
    fprintf('dVth %.1f mV: input offset %.2f mV, output at Vin=0: %.3f V\n', 1e3*dv(k), 1e3*r(k).vos, r(k).v0);
end
g = (yat(x, r(1).v, 0.005) - yat(x, r(1).v, -0.005))/0.01; fprintf('diff gain %.2f\n', g);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(1, 2.3);
for k = 1:3, plot(ax(1), 1e3*x, r(k).v, 'Color', cols{k}); end
xline(ax(1), 0, ':', 'Color', C('gray')); yline(ax(1), 0, ':', 'Color', C('gray'));
xlim(ax(1), [-50 50]); ylim(ax(1), [-6 6]); xlabel(ax(1), 'differential input V_{in} (mV)'); ylabel(ax(1), 'V_{out} = V_{D,B} - V_{D,A} (V)');
ttl(f, 'Q3.9  MOSFET differential pair (2 mA tail, 5 k\Omega loads): mismatch from a 2 K gradient across the pair');
legend(ax(1), {'perfect match', '\DeltaV_{th} = 8 mV (side by side, 2 K gradient)', '\DeltaV_{th} = 0.5 mV (common-centroid layout)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 1e3*r(2).vos, 0, sprintf('offset %.1f mV', 1e3*r(2).vos), 0.06, -0.2, cols{2});
mark(ax(1), 0, r(2).v0, sprintf('at V_{in} = 0 the output is already %.2f V', r(2).v0), -0.05, 0.25, cols{2});
mark(ax(1), 1e3*r(3).vos, 0, sprintf('offset %.2f mV', 1e3*r(3).vos), 0.08, -0.38, cols{3});
footer(f, m); exportFig(f, cfg, 'q3_9');
end

% =========================================================================
%  Q3.10  Common-source gain: JFET vs MOSFET at the same 1 mA, 10 k drain resistor
% =========================================================================
function q10(cfg)
m = newModel('q3_10_cs_gain'); dcInit(m);
add(m, 'V20', lib('V'), 'v0', '20'); gw(m, 'V20:R1');
amp = [0.01 0.05]; vb = [-1.1056 1.7961]; nm = {'ja', 'ma', 'jb', 'mb'};
for k = 1:4
    s = nm{k}; isj = s(1) == 'j'; a = amp(1 + (k > 2));
    if isj, jfet(m, ['Q' s], 5e-3, -2); else, fet(m, ['Q' s], 'NMOS', 0.052, 1.6, 'C_iss', '50', 'C_rss', '5'); end
    add(m, ['RD' s], lib('R'), 'R', '10000');
    w(m, 'V20:L1', ['RD' s ':L1']); w(m, ['RD' s ':R1'], ['Q' s ':R1']); gw(m, ['Q' s ':R2']);
    add(m, ['Vg' s], lib('CV')); gw(m, ['Vg' s ':R2']); w(m, ['Vg' s ':L1'], ['Q' s ':L1']);
    t = linspace(0, 5e-3, 5001)'; drive(m, ['g' s], ['Vg' s ':R1'], [t vb(2 - isj) + a*sin(2*pi*1000*t)], 'V');
    vG(m, ['vo' s], ['Q' s ':R1']);
end
simCfg(m, 5e-3, 'MaxStep', '1e-6');
o = sim(m); r = struct();
for k = 1:4
    v = sig(o, ['vo' nm{k}]); z = v.t > 2e-3; r(k).v = v; r(k).vq = mean(v.y(z)); r(k).g = (max(v.y(z)) - min(v.y(z)))/2/amp(1 + (k > 2));
    r(k).up = max(v.y(z)) - r(k).vq; r(k).dn = r(k).vq - min(v.y(z));
    fprintf('%s: Vq %.2f V, gain %.1f, swing +%.2f / -%.2f V\n', nm{k}, r(k).vq, r(k).g, r(k).up, r(k).dn);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.2 1.3]); ms = 1e3;
plot(ax(1), (r(1).v.t - 2e-3)*ms, r(1).v.y - r(1).vq, 'Color', C('red')); plot(ax(1), (r(2).v.t - 2e-3)*ms, r(2).v.y - r(2).vq, 'Color', C('blue'));
xlim(ax(1), [0 3]); ylim(ax(1), [-2.2 1.8]); ylabel(ax(1), 'v_{out} (V, ac)');
ttl(f, 'Q3.10  Common-source stage, I_D = 1 mA, R_D = 10 k\Omega, 10 mV pk input: JFET vs MOSFET gain');
legend(ax(1), {'JFET (I_{DSS} 5 mA, V_P -2 V)', 'MOSFET (k 26 mA/V^2)'}, 'Location', 'southwest', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 0.25, r(2).g*0.01, sprintf('MOSFET: gain %.0f (g_m = %.1f mS)', r(2).g, 0.1*r(2).g), 0.05, 0.05, C('blue'));
mark(ax(1), 1.25, r(1).g*0.01, sprintf('JFET: gain %.1f (g_m = %.2f mS)', r(1).g, 0.1*r(1).g), 0.05, 0.3, C('red'));
text(ax(1), 2.0, -1.75, 'npn BJT at 1 mA: g_m = 40 mS, gain 400', 'FontSize', 8, 'Color', C('gray'));
plot(ax(2), (r(4).v.t - 2e-3)*ms, r(4).v.y, 'Color', C('blue')); yline(ax(2), r(4).vq, ':', 'Color', C('gray'));
xlim(ax(2), [0 3]); ylim(ax(2), [-1 21]); ylabel(ax(2), 'v_{D} MOSFET (V)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 0.25, r(4).vq - r(4).dn, sprintf('50 mV pk in: -%.1f V down ...', r(4).dn), 0.05, 0.12, C('blue'));
mark(ax(2), 0.75, r(4).vq + r(4).up, sprintf('... but only +%.1f V up: square-law distortion', r(4).up), 0.05, -0.08, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_10');
end

% =========================================================================
%  Q3.11  JFET current sink: V_GS = 0 (I_DSS) versus source resistor
% =========================================================================
function q11(cfg)
m = newModel('q3_11_jfet_current_sink'); dcInit(m);
add(m, 'VL', lib('CV')); gw(m, 'VL:R2'); drive(m, 'vl', 'VL:R1', [0 0; 1 20], 'V'); vG(m, 'vl', 'VL:L1');
jfet(m, 'Ja', 5e-3, -2, 0.005); jfet(m, 'Jb', 5e-3, -2, 0.005);
iMeas(m, 'ia', 'VL:L1', 'Ja:R1'); w(m, 'Ja:L1', 'Ja:R2'); gw(m, 'Ja:R2');
iMeas(m, 'ib', 'VL:L1', 'Jb:R1'); add(m, 'Rs', lib('R'), 'R', '1000'); w(m, 'Jb:R2', 'Rs:L1'); gw(m, 'Rs:R1'); gw(m, 'Jb:L1');
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vl'); z = v.t > 0.005; x = v.y(z); ia = sig(o, 'ia'); ib = sig(o, 'ib'); ia = ia.y(z); ib = ib.y(z);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2
    if k == 1, y = ia; else, y = ib; end
    r(k).i10 = yat(x, y, 10); r(k).ro = 10/(yat(x, y, 15) - yat(x, y, 5)); r(k).i1 = yat(x, y, 1);
    fprintf('case %d: I(10V) %.3f mA, r_out %.0f kohm, I(1V) %.3f, I(2V) %.3f, I(20V) %.3f mA\n', k, 1e3*r(k).i10, r(k).ro/1e3, 1e3*r(k).i1, 1e3*yat(x, y, 2), 1e3*yat(x, y, 20));
end
[f, ax] = newFig(1, 2.3);
plot(ax(1), x, 1e3*ia, 'Color', C('blue')); plot(ax(1), x, 1e3*ib, 'Color', C('red'));
xlim(ax(1), [0 20]); ylim(ax(1), [0 7.5]); xlabel(ax(1), 'voltage across the current sink V_{DS} (V)'); ylabel(ax(1), 'I (mA)');
ttl(f, 'Q3.11  JFET current sink (I_{DSS} 5 mA, V_P -2 V, \lambda = 0.005/V): gate to source vs 1 k\Omega source resistor');
legend(ax(1), {'V_{GS} = 0 (two-terminal, I = I_{DSS})', 'R_S = 1 k\Omega (I = -V_{GS}/R_S)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 10, 1e3*r(1).i10, sprintf('%.2f mA, r_{out} = %.0f k\\Omega (= 1/\\lambdaI)', 1e3*r(1).i10, r(1).ro/1e3), 0.03, 0.12, C('blue'));
mark(ax(1), 10, 1e3*r(2).i10, sprintf('%.2f mA, r_{out} = %.0f k\\Omega (\\times(1 + g_mR_S))', 1e3*r(2).i10, r(2).ro/1e3), 0.03, 0.12, C('red'));
mark(ax(1), 2, 1e3*yat(x, ia, 2), 'regulates above V_{DS} = V_{GS} - V_P = 2 V', 0.06, -0.3, C('blue'));
mark(ax(1), 0.87, 1e3*yat(x, ib, 0.87), 'from 0.87 V (V_{GS} = -1.13 V)', 0.06, -0.12, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_11');
end

% =========================================================================
%  Q3.12  JFET current regulator driving an LED from a 0-24 V supply
% =========================================================================
function q12(cfg)
m = newModel('q3_12_crd_led'); dcInit(m);
add(m, 'VS', lib('CV')); gw(m, 'VS:R2'); drive(m, 'vs', 'VS:R1', [0 0; 1 24], 'V'); vG(m, 'vs', 'VS:L1');
jfet(m, 'J', 5e-3, -2, 0.01); add(m, 'Rs', lib('R'), 'R', '560');
add(m, 'LED', lib('D'), 'Vf', '1.9', 'Ron', '20', 'Goff', '1e-9');
add(m, 'R', lib('R'), 'R', '4700');
iMeas(m, 'i', 'VS:L1', 'J:R1'); w(m, 'J:R2', 'Rs:L1'); w(m, 'Rs:R1', 'J:L1'); w(m, 'Rs:R1', 'LED:L1'); gw(m, 'LED:R1');
iMeas(m, 'ir', 'VS:L1', 'R:L1'); add(m, 'LED2', lib('D'), 'Vf', '1.9', 'Ron', '20', 'Goff', '1e-9'); w(m, 'R:R1', 'LED2:L1'); gw(m, 'LED2:R1');
vMeas(m, 'vj', 'J:R1', 'Rs:R1');
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vs'); z = v.t > 0.005; x = v.y(z); i = sig(o, 'i'); ir = sig(o, 'ir'); vj = sig(o, 'vj');
i = i.y(z); ir = ir.y(z); p = i.*vj.y(z);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
i9 = yat(x, i, 9); i24 = yat(x, i, 24); r9 = yat(x, ir, 9); r24 = yat(x, ir, 24); p24 = yat(x, p, 24);
fprintf('JFET: I(9V) %.3f mA, I(24V) %.3f mA (change %.1f %%), P(24V) %.1f mW; resistor: I(9V) %.3f, I(24V) %.3f mA (x%.2f)\n', ...
    1e3*i9, 1e3*i24, 100*(i24/i9 - 1), 1e3*p24, 1e3*r9, 1e3*r24, r24/r9);
[f, ax] = newFig(2, [1.4 1.0]);
plot(ax(1), x, 1e3*i, 'Color', C('blue')); plot(ax(1), x, 1e3*ir, 'Color', C('red'));
xline(ax(1), 9, ':', 'Color', C('gray')); xline(ax(1), 24, ':', 'Color', C('gray'));
xlim(ax(1), [0 25]); ylim(ax(1), [0 5.5]); ylabel(ax(1), 'LED current (mA)');
ttl(f, 'Q3.12  Indicator LED on a 9-24 V supply: JFET + 560 \Omega current regulator vs a 4.7 k\Omega resistor');
legend(ax(1), {'JFET current regulator', '4.7 k\Omega resistor'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 9, 1e3*i9, sprintf('%.2f mA at 9 V', 1e3*i9), -0.03, 0.18, C('blue'));
mark(ax(1), 24, 1e3*i24, sprintf('%.2f mA at 24 V (+%.0f %%)', 1e3*i24, 100*(i24/i9 - 1)), -0.03, 0.18, C('blue'));
mark(ax(1), 9, 1e3*r9, sprintf('%.2f mA', 1e3*r9), 0.03, -0.12, C('red'));
mark(ax(1), 24, 1e3*r24, sprintf('%.2f mA (\\times%.1f)', 1e3*r24, r24/r9), -0.03, -0.2, C('red'));
plot(ax(2), x, 1e3*p, 'Color', C('blue'));
xlim(ax(2), [0 25]); ylim(ax(2), [0 45]); ylabel(ax(2), 'JFET dissipation (mW)'); xlabel(ax(2), 'supply voltage (V)');
mark(ax(2), 24, 1e3*p24, sprintf('%.0f mW at 24 V: the regulator drops the excess', 1e3*p24), -0.03, 0.1, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_12');
end

% =========================================================================
%  Q3.13  JFET current source drift: zero-temperature-coefficient bias point
% =========================================================================
function q13(cfg)
T = [25 75]; nm = {'a', 'b'}; cols = {C('blue'), C('red')};
for k = 1:2
    m = newModel(sprintf('q3_13_jfet_tempco_%dC', T(k))); dcInit(m);
    dT = T(k) - 25; vp = -2 - 0.0022*dT; idss = 5e-3*((T(k) + 273.15)/298.15)^-1.5*(vp/-2)^2;
    add(m, 'VD', lib('V'), 'v0', '10'); gw(m, 'VD:R1');
    add(m, 'VG', lib('CV')); gw(m, 'VG:R2'); drive(m, 'vg', 'VG:R1', [0 -2.4; 1 0], 'V'); vG(m, 'vgs', 'VG:L1');
    jfet(m, 'J', idss, vp); w(m, 'VG:L1', 'J:L1'); gw(m, 'J:R2'); iMeas(m, 'i', 'VD:L1', 'J:R1');
    simCfg(m, 1, 'MaxStep', '1e-3');
    o = sim(m); v = sig(o, 'vgs'); i = sig(o, 'i'); z = v.t > 0.005; r(k).x = v.y(z); r(k).i = i.y(z);
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
end
xg = linspace(-2.0, 0, 2001); i1 = yat(r(1).x, r(1).i, xg); i2 = yat(r(2).x, r(2).i, xg);
d = i2 - i1; j = find(d(1:end-1).*d(2:end) <= 0 & xg(1:end-1) > -1.9, 1); vz = xg(j); iz = i1(j);
tc0 = (yat(r(2).x, r(2).i, -0.01)/yat(r(1).x, r(1).i, -0.01) - 1)/50*100; tcl = (yat(r(2).x, r(2).i, -1.8)/yat(r(1).x, r(1).i, -1.8) - 1)/50*100;
fprintf('ZTC at VGS %.3f V (VGS-Vp = %.2f V), ID %.3f mA; tempco at VGS=0: %.3f %%/K, at VGS=-1.8: %.3f %%/K; I(0) %.3f -> %.3f mA\n', ...
    vz, vz + 2, 1e3*iz, tc0, tcl, 1e3*yat(r(1).x, r(1).i, -0.01), 1e3*yat(r(2).x, r(2).i, -0.01));
[f, ax] = newFig(2, [1.4 1.0]);
for k = 1:2, plot(ax(1), r(k).x, 1e3*r(k).i, 'Color', cols{k}); end
xlim(ax(1), [-2.4 0]); ylim(ax(1), [0 5.5]); ylabel(ax(1), 'I_D (mA)');
ttl(f, 'Q3.13  JFET (I_{DSS} 5 mA, V_P -2 V) at 25 °C and 75 °C: the curves cross at the zero-tempco point');
legend(ax(1), {'25 °C', '75 °C'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), vz, 1e3*iz, sprintf('zero-TC point: V_{GS} = %.2f V, I_D = %.2f mA', vz, 1e3*iz), -0.05, 0.3, C('dark'));
mark(ax(1), -0.01, 1e3*yat(r(2).x, r(2).i, -0.01), sprintf('at I_{DSS}: %.2f %%/K', tc0), -0.03, -0.12, cols{2});
tcv = (i2./i1 - 1)/50*100; jj = i1 > 0.05e-3;
plot(ax(2), xg(jj), tcv(jj), 'Color', C('green')); yline(ax(2), 0, ':', 'Color', C('gray'));
xlim(ax(2), [-2.4 0]); ylim(ax(2), [-0.6 1.5]); ylabel(ax(2), 'I_D tempco (%/K)'); xlabel(ax(2), 'V_{GS} (V)');
mark(ax(2), -1.8, tcl, sprintf('near pinch-off: +%.2f %%/K', tcl), 0.05, 0.05, C('green'));
footer(f, sprintf('q3_13_jfet_tempco_%dC', T(2))); exportFig(f, cfg, 'q3_13');
end

% =========================================================================
%  Q3.14  Emitter follower pull-down: resistor vs JFET current sink, 100 pF trace load
% =========================================================================
function q14(cfg)
m = newModel('q3_14_follower_pulldown'); dcInit(m);
add(m, 'VP', lib('V'), 'v0', '10'); gw(m, 'VP:R1');
add(m, 'VN', lib('V'), 'v0', '10'); gw(m, 'VN:L1');
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); vG(m, 'vin', 'Vi:L1');
drive(m, 'vi', 'Vi:R1', [0 0; 0.2e-6 0; 0.21e-6 5; 1.2e-6 5; 1.21e-6 0; 3e-6 0], 'V');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Q' s], ee('NPN')); add(m, ['CL' s], lib('C'), 'c', '100e-12', 'c_unit', 'F');
    w(m, 'Vi:L1', ['Q' s ':L1']); w(m, 'VP:L1', ['Q' s ':R1']); w(m, ['Q' s ':R2'], ['CL' s ':L1']); gw(m, ['CL' s ':R1']);
    vG(m, ['vo' s], ['Q' s ':R2']);
end
add(m, 'RE', lib('R'), 'R', '7500'); w(m, 'Qa:R2', 'RE:L1'); w(m, 'RE:R1', 'VN:R1');
jfet(m, 'J', 5e-3, -2, 0.01); add(m, 'Rs', lib('R'), 'R', '330');
w(m, 'Qb:R2', 'J:R1'); w(m, 'J:R2', 'Rs:L1'); w(m, 'Rs:R1', 'J:L1'); w(m, 'Rs:R1', 'VN:R1');
iMeas(m, 'ij', 'Rs:R1', 'VN:R1');
simCfg(m, 3e-6, 'MaxStep', '1e-9');
o = sim(m); vi = sig(o, 'vin'); va = sig(o, 'voa'); vb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2
    if k == 1, v = va; else, v = vb; end
    hi = mean(v.y(v.t > 1.0e-6 & v.t < 1.2e-6)); lo = mean(v.y(v.t > 0.1e-6 & v.t < 0.2e-6)); j = v.t > 1.2e-6;
    t90 = v.t(find(j & v.y < lo + 0.9*(hi - lo), 1)); t10 = v.t(find(j & v.y < lo + 0.1*(hi - lo), 1));
    r(k).tf = (t10 - t90)*1e9; r(k).hi = hi; r(k).lo = lo; r(k).sr = 0.8*(hi - lo)/(t10 - t90)/1e6;
    jr = v.t > 0.2e-6; r(k).tr = (v.t(find(jr & v.y > lo + 0.9*(hi - lo), 1)) - v.t(find(jr & v.y > lo + 0.1*(hi - lo), 1)))*1e9;
    fprintf('case %d: low %.2f V high %.2f V, rise %.1f ns, fall %.1f ns (avg slew %.1f V/us)\n', k, lo, hi, r(k).tr, r(k).tf, r(k).sr);
end
[f, ax] = newFig(1, 2.3); us = 1e6;
plot(ax(1), vi.t*us, vi.y, ':', 'Color', C('gray'), 'LineWidth', 1.1);
plot(ax(1), va.t*us, va.y, 'Color', C('red')); plot(ax(1), vb.t*us, vb.y, 'Color', C('blue'));
xlim(ax(1), [0 2.6]); ylim(ax(1), [-1 6.5]); xlabel(ax(1), 'time (µs)'); ylabel(ax(1), 'V (V)');
ttl(f, 'Q3.14  npn emitter follower driving 100 pF of trace and input capacitance, pull-down to -10 V');
legend(ax(1), {'input', 'R_E = 7.5 k\Omega pull-down (2 mA at rest)', 'JFET 2 mA current sink'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 1.2 + r(1).tf*1e-3/2, (r(1).hi + r(1).lo)/2, sprintf('resistor: fall %.0f ns', r(1).tf), 0.12, 0.1, C('red'));
mark(ax(1), 1.2 + r(2).tf*1e-3/2, (r(2).hi + r(2).lo)/2, sprintf('JFET sink: fall %.0f ns (I/C = 20 V/µs)', r(2).tf), 0.12, -0.2, C('blue'));
mark(ax(1), 0.25, r(2).hi, sprintf('rising edge: %.0f ns (the npn sources current)', r(2).tr), 0.06, 0.08, C('dark'));
footer(f, m); exportFig(f, cfg, 'q3_14');
end

% =========================================================================
%  Q3.15  Cascode JFET current sink: output resistance
% =========================================================================
function q15(cfg)
m = newModel('q3_15_cascode_sink'); dcInit(m);
add(m, 'VL', lib('CV')); gw(m, 'VL:R2'); drive(m, 'vl', 'VL:R1', [0 0; 1 30], 'V'); vG(m, 'vl', 'VL:L1');
jfet(m, 'Ja', 5e-3, -2, 0.005); add(m, 'Ra', lib('R'), 'R', '1000');
iMeas(m, 'ia', 'VL:L1', 'Ja:R1'); w(m, 'Ja:R2', 'Ra:L1'); gw(m, 'Ra:R1'); gw(m, 'Ja:L1');
jfet(m, 'J1', 5e-3, -2, 0.005); add(m, 'Rb', lib('R'), 'R', '1000'); jfet(m, 'J2', 10e-3, -4, 0.005);
iMeas(m, 'ib', 'VL:L1', 'J2:R1'); w(m, 'J2:R2', 'J1:R1'); w(m, 'J1:R2', 'Rb:L1'); gw(m, 'Rb:R1'); gw(m, 'J1:L1'); gw(m, 'J2:L1');
vG(m, 'vd1', 'J1:R1');
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vl'); z = v.t > 0.005; x = v.y(z); ia = sig(o, 'ia'); ib = sig(o, 'ib'); vd1 = sig(o, 'vd1');
ia = ia.y(z); ib = ib.y(z); vd1 = vd1.y(z);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
roa = 20/(yat(x, ia, 25) - yat(x, ia, 5)); rob = 20/(yat(x, ib, 25) - yat(x, ib, 5));
fprintf('single: I(15) %.4f mA, r_out %.2f Mohm; cascode: I(15) %.4f mA, r_out %.1f Mohm; J1 drain held at %.2f..%.2f V\n', ...
    1e3*yat(x, ia, 15), roa/1e6, 1e3*yat(x, ib, 15), rob/1e6, yat(x, vd1, 5), yat(x, vd1, 25));
fprintf('current change 5->25 V: single %.2f %%, cascode %.3f %%\n', 100*(yat(x, ia, 25)/yat(x, ia, 5) - 1), 100*(yat(x, ib, 25)/yat(x, ib, 5) - 1));
[f, ax] = newFig(1, 2.3);
plot(ax(1), x, 1e3*ia, 'Color', C('red')); plot(ax(1), x, 1e3*ib, 'Color', C('blue'));
xlim(ax(1), [0 30]); ylim(ax(1), [1.0 1.2]); xlabel(ax(1), 'voltage across the sink (V)'); ylabel(ax(1), 'I (mA)');
ttl(f, 'Q3.15  1.1 mA JFET current sink: single device vs cascode (current axis zoomed)');
legend(ax(1), {'single JFET + R_S', 'cascode: second JFET (V_P -4 V) on top'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 20, 1e3*yat(x, ia, 20), sprintf('single: r_{out} = %.2f M\\Omega (+%.1f %% from 5 to 25 V)', roa/1e6, 100*(yat(x, ia, 25)/yat(x, ia, 5) - 1)), -0.05, 0.12, C('red'));
mark(ax(1), 20, 1e3*yat(x, ib, 20), sprintf('cascode: r_{out} = %.0f M\\Omega (+%.2f %%)', rob/1e6, 100*(yat(x, ib, 25)/yat(x, ib, 5) - 1)), -0.05, -0.2, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_15');
end

% =========================================================================
%  Q3.16  JFET common-source amplifier: bypassed vs unbypassed source resistor
% =========================================================================
function q16(cfg)
m = newModel('q3_16_jfet_cs_amp'); dcInit(m);
add(m, 'V20', lib('V'), 'v0', '20'); gw(m, 'V20:R1');
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); vG(m, 'vin', 'Vi:L1');
t = linspace(0, 6e-3, 6001)'; drive(m, 'vi', 'Vi:R1', [t 0.02*sin(2*pi*1000*t)], 'V');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    jfet(m, ['J' s], 5e-3, -2, 0.005); add(m, ['RD' s], lib('R'), 'R', '8200'); add(m, ['RS' s], lib('R'), 'R', '1000');
    w(m, 'V20:L1', ['RD' s ':L1']); w(m, ['RD' s ':R1'], ['J' s ':R1']); w(m, ['J' s ':R2'], ['RS' s ':L1']); gw(m, ['RS' s ':R1']);
    w(m, 'Vi:L1', ['J' s ':L1']); vG(m, ['vo' s], ['J' s ':R1']);
end
add(m, 'CS', lib('C'), 'c', '100e-6', 'c_unit', 'F'); w(m, 'Ja:R2', 'CS:L1'); gw(m, 'CS:R1');
simCfg(m, 6e-3, 'MaxStep', '2e-6');
o = sim(m); va = sig(o, 'voa'); vb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = va.t > 3e-3; ga = (max(va.y(z)) - min(va.y(z)))/0.04; qa = mean(va.y(z)); z = vb.t > 3e-3; gb = (max(vb.y(z)) - min(vb.y(z)))/0.04; qb = mean(vb.y(z));
fprintf('bypassed: VD %.2f V, gain %.2f; unbypassed: VD %.2f V, gain %.2f\n', qa, ga, qb, gb);
[f, ax] = newFig(1, 2.2); ms = 1e3;
plot(ax(1), (va.t - 3e-3)*ms, va.y - qa, 'Color', C('blue')); plot(ax(1), (vb.t - 3e-3)*ms, vb.y - qb, 'Color', C('red'));
plot(ax(1), (va.t - 3e-3)*ms, 10*0.02*sin(2*pi*1000*va.t), ':', 'Color', C('gray'), 'LineWidth', 1.1);
xlim(ax(1), [0 3]); ylim(ax(1), [-0.6 0.75]); xlabel(ax(1), 'time (ms)'); ylabel(ax(1), 'v_{out} (V, ac)');
ttl(f, 'Q3.16  JFET common-source stage (I_D 1.1 mA, R_D 8.2 k\Omega, R_S 1 k\Omega), 20 mV pk at 1 kHz');
legend(ax(1), {'R_S bypassed by 100 µF', 'R_S unbypassed', 'input \times 10'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 0.75, -0.02*ga, sprintf('bypassed: gain %.1f = g_m R_D', ga), 0.04, -0.06, C('blue'));
mark(ax(1), 1.75, -0.02*gb, sprintf('unbypassed: gain %.1f = R_D/(R_S + 1/g_m)', gb), 0.04, -0.12, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_16');
end

% =========================================================================
%  Q3.17  Miller effect: JFET amplifier bandwidth with a 1 kOhm vs 1 MOhm source
% =========================================================================
function q17(cfg)
m = newModel('q3_17_miller_bandwidth');
add(m, 'V20', lib('V'), 'v0', '20'); gw(m, 'V20:R1');
add(m, 'VS', lib('CV')); gw(m, 'VS:R2'); drive(m, 'vs', 'VS:R1', [0 0; 1 0], 'V'); vG(m, 'vi', 'VS:L1');
nm = {'a', 'b'}; rsig = {'1000', '1e6'};
for k = 1:2
    s = nm{k};
    jfet(m, ['J' s], 5e-3, -2, 0.005);
    set_param([m '/J' s], 'C_iss', '4.5', 'C_rss', '1.5');
    add(m, ['RD' s], lib('R'), 'R', '8200'); add(m, ['RS' s], lib('R'), 'R', '1000'); add(m, ['CS' s], lib('C'), 'c', '100e-6', 'c_unit', 'F');
    add(m, ['Rg' s], lib('R'), 'R', rsig{k}); add(m, ['CL' s], lib('C'), 'c', '2e-12', 'c_unit', 'F');
    w(m, 'V20:L1', ['RD' s ':L1']); w(m, ['RD' s ':R1'], ['J' s ':R1']); w(m, ['J' s ':R2'], ['RS' s ':L1']); gw(m, ['RS' s ':R1']);
    w(m, ['J' s ':R2'], ['CS' s ':L1']); gw(m, ['CS' s ':R1']); w(m, ['J' s ':R1'], ['CL' s ':L1']); gw(m, ['CL' s ':R1']);
    w(m, 'VS:L1', ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['J' s ':L1']);
    vG(m, ['vo' s], ['J' s ':R1']);
end
dcInit(m); simCfg(m, 1e-3, 'MaxStep', '1e-6');
fq = logspace(2, 7, 13);
[G, P] = acsw(m, fq, {'voa', 'vob'}, 16, 0.01);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2
    g0(k) = G(k, 1); f3(k) = 10^interp1(20*log10(G(k, :)/g0(k)), log10(fq), -3);
    fprintf('Rsig %s: midband gain %.2f, f3dB %.3g Hz\n', rsig{k}, g0(k), f3(k));
end
cin = 1/(2*pi*1e6*f3(2)); fprintf('implied Cin = %.1f pF\n', 1e12*cin);
[f, ax] = newFig(1, 2.3);
semilogx(ax(1), fq, 20*log10(G(1, :)), 'o-', 'Color', C('blue'), 'MarkerSize', 4); semilogx(ax(1), fq, 20*log10(G(2, :)), 'o-', 'Color', C('red'), 'MarkerSize', 4);
bode_axes(ax(1)); xlim(ax(1), [1e2 1e7]); ylim(ax(1), [-15 32]); xlabel(ax(1), 'frequency (Hz)'); ylabel(ax(1), 'gain (dB)');
ttl(f, 'Q3.17  JFET common-source stage, gain 19: bandwidth with a 1 k\Omega vs 1 M\Omega source (Miller)');
legend(ax(1), {'R_{sig} = 1 k\Omega', 'R_{sig} = 1 M\Omega'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(1), f3(1), 20*log10(g0(1)) - 3, sprintf('f_{3dB} = %.2f MHz (R_D and drain C)', f3(1)/1e6), -0.04, -0.2, C('blue'));
mark(ax(1), f3(2), 20*log10(g0(2)) - 3, sprintf('f_{3dB} = %.1f kHz: C_{in} = C_{gs} + (1 + A)C_{gd} = %.0f pF', f3(2)/1e3, 1e12*cin), 0.04, 0.15, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_17');
end

% =========================================================================
%  Q3.18  JFET source follower: resistor load vs matched current-source load
% =========================================================================
function q18(cfg)
m = newModel('q3_18_source_follower'); dcInit(m);
add(m, 'VP', lib('V'), 'v0', '12'); gw(m, 'VP:R1'); add(m, 'VN', lib('V'), 'v0', '12'); gw(m, 'VN:L1');
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); vG(m, 'vin', 'Vi:L1');
t = linspace(0, 4e-3, 4001)'; drive(m, 'vi', 'Vi:R1', [t sin(2*pi*1000*t)], 'V');
jfet(m, 'Ja', 5e-3, -2, 0.005); add(m, 'RL', lib('R'), 'R', '10000');
w(m, 'VP:L1', 'Ja:R1'); w(m, 'Vi:L1', 'Ja:L1'); w(m, 'Ja:R2', 'RL:L1'); w(m, 'RL:R1', 'VN:R1'); vG(m, 'voa', 'Ja:R2');
jfet(m, 'J1', 5e-3, -2, 0.005); jfet(m, 'J2', 5e-3, -2, 0.005); add(m, 'R1', lib('R'), 'R', '1000'); add(m, 'R2', lib('R'), 'R', '1000');
w(m, 'VP:L1', 'J1:R1'); w(m, 'Vi:L1', 'J1:L1'); w(m, 'J1:R2', 'R1:L1'); w(m, 'R1:R1', 'J2:R1'); w(m, 'J2:R2', 'R2:L1'); w(m, 'R2:R1', 'VN:R1'); w(m, 'J2:L1', 'VN:R1');
vG(m, 'vob', 'R1:R1');
simCfg(m, 4e-3, 'MaxStep', '2e-6');
o = sim(m); vi = sig(o, 'vin'); va = sig(o, 'voa'); vb = sig(o, 'vob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = va.t > 1e-3; tt = va.t(z);
for k = 1:2
    if k == 1, v = va; else, v = vb; end
    y = interp1(v.t, v.y, tt); x = interp1(vi.t, vi.y, tt); p = polyfit(x, y, 1); r(k).g = p(1); r(k).off = p(2);
    r(k).dist = max(abs(y - polyval(p, x)));
    fprintf('case %d: gain %.4f, offset %.4f V, max deviation from straight line %.2f mV\n', k, r(k).g, r(k).off, 1e3*r(k).dist);
end
[f, ax] = newFig(1, 2.3); ms = 1e3;
plot(ax(1), (vi.t - 1e-3)*ms, vi.y, ':', 'Color', C('gray'), 'LineWidth', 1.2);
plot(ax(1), (va.t - 1e-3)*ms, va.y, 'Color', C('red')); plot(ax(1), (vb.t - 1e-3)*ms, vb.y, 'Color', C('blue'));
xlim(ax(1), [0 3]); ylim(ax(1), [-1.9 2.6]); xlabel(ax(1), 'time (ms)'); ylabel(ax(1), 'V (V)');
ttl(f, 'Q3.18  JFET source follower, 1 V pk input: resistor load vs matched current-source load');
legend(ax(1), {'input', '10 k\Omega to -12 V', 'matched JFET current source (equal R_S)'}, 'Location', 'south', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 1.25, max(va.y(z)), sprintf('resistor load: offset +%.2f V, gain %.3f', r(1).off, r(1).g), 0.03, 0.08, C('red'));
mark(ax(1), 2.75, min(vb.y(z)), sprintf('current source: offset %.1f mV, gain %.4f', abs(1e3*r(2).off), r(2).g), 0.03, 0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_18');
end

% =========================================================================
%  Q3.19  MOSFET source follower as a linear pass element: load regulation
% =========================================================================
function q19(cfg)
m = newModel('q3_19_follower_regulator'); dcInit(m);
add(m, 'V12', lib('V'), 'v0', '12'); gw(m, 'V12:R1');
add(m, 'VG', lib('V'), 'v0', '7.5'); gw(m, 'VG:R1');
fet(m, 'Q', 'NMOS', 4, 2.0, 'C_iss', '1000', 'C_rss', '100');
w(m, 'V12:L1', 'Q:R1'); w(m, 'VG:L1', 'Q:L1');
add(m, 'Rmin', lib('R'), 'R', '1000'); w(m, 'Q:R2', 'Rmin:L1'); gw(m, 'Rmin:R1');
add(m, 'IL', lib('CI')); gw(m, 'IL:L1'); w(m, 'IL:R2', 'Q:R2'); drive(m, 'il', 'IL:R1', [0 0; 1 2], 'A');
vG(m, 'vo', 'Q:R2');
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vo'); z = v.t > 0.005; il = interp1([0 1], [0 2], v.t(z)); vo = v.y(z); p = (12 - vo).*(il + vo/1000);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v01 = yat(il, vo, 0.1); v1 = yat(il, vo, 1); v2 = yat(il, vo, 2); p1 = yat(il, p, 1); p2 = yat(il, p, 2);
zo = (yat(il, vo, 1.05) - yat(il, vo, 0.95))/0.1;
fprintf('Vout: 0 A %.3f, 0.1 A %.3f, 1 A %.3f, 2 A %.3f V; Zout at 1 A %.3f ohm; P at 1 A %.2f W, 2 A %.2f W\n', vo(1), v01, v1, v2, -zo, p1, p2);
[f, ax] = newFig(2, [1.3 1.0]);
plot(ax(1), il, vo, 'Color', C('blue'));
xlim(ax(1), [0 2]); ylim(ax(1), [4 6]); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q3.19  n-MOSFET source follower as a pass element: 12 V in, gate held at 7.5 V, load 0-2 A');
mark(ax(1), 0.1, v01, sprintf('%.2f V at 0.1 A', v01), 0.05, 0.15, C('blue'));
mark(ax(1), 1, v1, sprintf('%.2f V at 1 A (Z_{out} = 1/g_m = %.2f \\Omega here)', v1, -zo), 0.04, 0.2, C('blue'));
mark(ax(1), 2, v2, sprintf('%.2f V at 2 A: V_{GS} = V_{th} + \\surd(I/k)', v2), -0.04, -0.3, C('blue'));
plot(ax(2), il, p, 'Color', C('red'));
xlim(ax(2), [0 2]); ylim(ax(2), [0 17]); ylabel(ax(2), 'MOSFET dissipation (W)'); xlabel(ax(2), 'load current (A)');
mark(ax(2), 2, p2, sprintf('%.1f W at 2 A: (V_{in} - V_{out}) \\times I', p2), -0.04, -0.12, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_19');
end

% =========================================================================
%  Q3.20  JFET differential pair: resistor tail vs JFET current-source tail
% =========================================================================
function q20(cfg)
m = newModel('q3_20_diffpair_tail'); dcInit(m);
add(m, 'VP', lib('V'), 'v0', '12'); gw(m, 'VP:R1'); add(m, 'VN', lib('V'), 'v0', '12'); gw(m, 'VN:L1');
add(m, 'Vc', lib('CV')); gw(m, 'Vc:R2'); drive(m, 'vc', 'Vc:R1', [0 -4; 1 4], 'V'); vG(m, 'vcm', 'Vc:L1');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    jfet(m, ['JA' s], 5e-3, -2, 0.005); jfet(m, ['JB' s], 5e-3, -2, 0.005);
    add(m, ['RA' s], lib('R'), 'R', '5000'); add(m, ['RB' s], lib('R'), 'R', '5050');
    w(m, 'VP:L1', ['RA' s ':L1']); w(m, ['RA' s ':R1'], ['JA' s ':R1']); w(m, 'VP:L1', ['RB' s ':L1']); w(m, ['RB' s ':R1'], ['JB' s ':R1']);
    w(m, 'Vc:L1', ['JA' s ':L1']); w(m, 'Vc:L1', ['JB' s ':L1']); w(m, ['JA' s ':R2'], ['JB' s ':R2']);
    vMeas(m, ['vd' s], ['JB' s ':R1'], ['JA' s ':R1']);
end
add(m, 'Rt', lib('R'), 'R', '6550'); iMeas(m, 'ita', 'JAa:R2', 'Rt:L1'); w(m, 'Rt:R1', 'VN:R1');
jfet(m, 'Jt', 10e-3, -4, 0.005); add(m, 'Rts', lib('R'), 'R', '1170');
iMeas(m, 'itb', 'JAb:R2', 'Jt:R1'); w(m, 'Jt:R2', 'Rts:L1'); w(m, 'Rts:R1', 'VN:R1'); w(m, 'Jt:L1', 'VN:R1');
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vcm'); z = v.t > 0.005; x = v.y(z);
for k = 1:2
    d = sig(o, ['vd' nm{k}]); it = sig(o, ['it' nm{k}]); r(k).d = d.y(z); r(k).it = it.y(z);
    r(k).acm = (yat(x, r(k).d, 3) - yat(x, r(k).d, -3))/6; r(k).i0 = yat(x, r(k).it, 0); r(k).di = yat(x, r(k).it, 3) - yat(x, r(k).it, -3);
end
gm = 2*sqrt(5e-3*1e-3)/2; ad = gm*5025;
for k = 1:2
    r(k).cmrr = 20*log10(ad/abs(r(k).acm));
    fprintf('tail %d: I %.3f mA, tail change over +-3 V %.3f mA, A_cm %.2e, A_d %.2f, CMRR %.1f dB, Vd at 0 %.3f V\n', k, 1e3*r(k).i0, 1e3*r(k).di, r(k).acm, ad, r(k).cmrr, yat(x, r(k).d, 0));
end
[f, ax] = newFig(2, [1.0 1.3]);
plot(ax(1), x, 1e3*r(1).it, 'Color', C('red')); plot(ax(1), x, 1e3*r(2).it, 'Color', C('blue'));
xlim(ax(1), [-4 3.4]); ylim(ax(1), [1 3]); ylabel(ax(1), 'tail current (mA)');
ttl(f, 'Q3.20  JFET differential pair (1 % drain-resistor mismatch): common-mode input swept -4 to +3.4 V');
legend(ax(1), {'6.55 k\Omega tail resistor to -12 V', 'JFET current-source tail'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 3, 1e3*yat(x, r(1).it, 3), sprintf('tail current moves %.2f mA over \\pm3 V', 1e3*r(1).di), -0.05, 0.25, C('red'));
mark(ax(1), 3, 1e3*yat(x, r(2).it, 3), sprintf('%.3f mA', 1e3*r(2).di), -0.03, -0.25, C('blue'));
plot(ax(2), x, 1e3*r(1).d, 'Color', C('red')); plot(ax(2), x, 1e3*r(2).d, 'Color', C('blue'));
xlim(ax(2), [-4 3.4]); ylim(ax(2), [-75 -25]); ylabel(ax(2), 'differential output (mV)'); xlabel(ax(2), 'common-mode input V_{CM} (V)');
mark(ax(2), 2, 1e3*yat(x, r(1).d, 2), sprintf('resistor tail: A_{cm} = %.1e, CMRR %.0f dB', r(1).acm, r(1).cmrr), -0.04, -0.25, C('red'));
mark(ax(2), 2, 1e3*yat(x, r(2).d, 2), sprintf('JFET tail: A_{cm} = %.1e, CMRR %.0f dB', r(2).acm, r(2).cmrr), -0.04, 0.3, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_20');
end

% =========================================================================
%  Q3.21  JFET as a voltage-controlled resistor: plain vs linearized gate drive
% =========================================================================
function q21(cfg)
m = newModel('q3_21_jfet_vcr'); dcInit(m);
add(m, 'VD', lib('CV')); gw(m, 'VD:R2'); drive(m, 'vd', 'VD:R1', [0 -0.55; 1 0.55], 'V'); vG(m, 'vds', 'VD:L1');
vgs = [0 -0.5 -1.0]; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    jfet(m, ['P' s], 5e-3, -2); add(m, ['VGp' s], lib('V'), 'v0', num2str(vgs(k))); gw(m, ['VGp' s ':R1']);
    w(m, ['VGp' s ':L1'], ['P' s ':L1']); gw(m, ['P' s ':R2']); iMeas(m, ['ip' s], 'VD:L1', ['P' s ':R1']);
    jfet(m, ['L' s], 5e-3, -2); add(m, ['VGl' s], lib('V'), 'v0', num2str(2*vgs(k))); gw(m, ['VGl' s ':R1']);
    add(m, ['R1' s], lib('R'), 'R', '100e3'); add(m, ['R2' s], lib('R'), 'R', '100e3');
    w(m, ['VGl' s ':L1'], ['R2' s ':L1']); w(m, ['R2' s ':R1'], ['L' s ':L1']); w(m, ['L' s ':R1'], ['R1' s ':L1']); w(m, ['R1' s ':R1'], ['L' s ':L1']);
    gw(m, ['L' s ':R2']); iMeas(m, ['il' s], 'VD:L1', ['L' s ':R1']);
end
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vds'); z = v.t > 0.005; x = v.y(z); cols = {C('blue'), C('green'), C('red')};
for k = 1:3
    ip = sig(o, ['ip' nm{k}]); il = sig(o, ['il' nm{k}]); r(k).ip = ip.y(z); r(k).il = il.y(z);
    r(k).r0 = 0.02/(yat(x, r(k).ip, 0.01) - yat(x, r(k).ip, -0.01)); r(k).rl = 0.02/(yat(x, r(k).il, 0.01) - yat(x, r(k).il, -0.01));
    r(k).ep = 100*(yat(x, r(k).ip, 0.5)*r(k).r0/0.5 - 1); r(k).el = 100*(yat(x, r(k).il, 0.5)*r(k).rl/0.5 - 1);
    r(k).epn = 100*(-yat(x, r(k).ip, -0.5)*r(k).r0/0.5 - 1); r(k).eln = 100*(-yat(x, r(k).il, -0.5)*r(k).rl/0.5 - 1);
    fprintf('VGS %.1f: plain r0 %.0f ohm, err at +0.5 V %.1f %%, -0.5 V %.1f %%; linearized r0 %.0f ohm, err %.2f %% / %.2f %%\n', vgs(k), r(k).r0, r(k).ep, r(k).epn, r(k).rl, r(k).el, r(k).eln);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.2 1.2]);
for k = 1:3, plot(ax(1), x, 1e3*r(k).ip, 'Color', cols{k}); plot(ax(1), x, 1e3*x/r(k).r0, ':', 'Color', cols{k}, 'LineWidth', 1); end
xlim(ax(1), [-0.5 0.5]); ylim(ax(1), [-2.6 2.6]); ylabel(ax(1), 'I_D (mA)');
ttl(f, 'Q3.21  JFET (I_{DSS} 5 mA, V_P -2 V) as a voltage-controlled resistor: plain vs linearized gate drive');
text(ax(1), -0.48, 2.2, 'plain: gate at fixed V_{GS} (dotted = ideal resistor)', 'FontSize', 8, 'Color', C('dark'));
for k = 1:3, mark(ax(1), 0.45, 1e3*yat(x, r(k).ip, 0.45), sprintf('V_{GS} = %.1f V: %.0f \\Omega, %+.0f %% at +0.5 V', vgs(k), r(k).r0, r(k).ep), -0.04, -0.12 - 0.05*(k-1), cols{k}); end
for k = 1:3, plot(ax(2), x, 1e3*r(k).il, 'Color', cols{k}); plot(ax(2), x, 1e3*x/r(k).rl, ':', 'Color', cols{k}, 'LineWidth', 1); end
xlim(ax(2), [-0.5 0.5]); ylim(ax(2), [-2.6 2.6]); ylabel(ax(2), 'I_D (mA)'); xlabel(ax(2), 'V_{DS} (V)');
text(ax(2), -0.48, 2.2, 'linearized: gate = (V_{ctrl} + V_{DS})/2 through 2 \times 100 k\Omega', 'FontSize', 8, 'Color', C('dark'));
for k = 1:3, mark(ax(2), 0.45, 1e3*yat(x, r(k).il, 0.45), sprintf('%.0f \\Omega, %+.2f %%', r(k).rl, r(k).el), -0.04, -0.12 - 0.05*(k-1), cols{k}); end
footer(f, m); exportFig(f, cfg, 'q3_21');
end

% =========================================================================
%  Q3.22  JFET attenuator (electronic gain control): distortion vs signal level
% =========================================================================
function q22(cfg)
m = newModel('q3_22_jfet_attenuator'); dcInit(m);
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); vG(m, 'vin', 'Vi:L1');
t = linspace(0, 5e-3, 10001)'; hws = get_param(m, 'ModelWorkspace');
drive(m, 'vi', 'Vi:R1', [t sin(2*pi*1000*t)], 'V');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Rs' s], lib('R'), 'R', '1000'); jfet(m, ['J' s], 5e-3, -2);
    w(m, 'Vi:L1', ['Rs' s ':L1']); w(m, ['Rs' s ':R1'], ['J' s ':R1']); gw(m, ['J' s ':R2']); vG(m, ['vo' s], ['J' s ':R1']);
end
add(m, 'VGa', lib('V'), 'v0', '-1'); gw(m, 'VGa:R1'); w(m, 'VGa:L1', 'Ja:L1');
add(m, 'VGb', lib('V'), 'v0', '-2'); gw(m, 'VGb:R1');
add(m, 'R1', lib('R'), 'R', '100e3'); add(m, 'R2', lib('R'), 'R', '100e3');
w(m, 'VGb:L1', 'R2:L1'); w(m, 'R2:R1', 'Jb:L1'); w(m, 'Jb:R1', 'R1:L1'); w(m, 'R1:R1', 'Jb:L1');
simCfg(m, 5e-3, 'MaxStep', '2e-6');
amp = [0.1 1]; res = struct();
for a = 1:2
    assignin(hws, 'u_vi', [t amp(a)*sin(2*pi*1000*t)]);
    o = sim(m);
    for k = 1:2
        v = sig(o, ['vo' nm{k}]); tt = 1e-3 + (0:7999)'*4e-3/8000; y = interp1(v.t, v.y, tt);
        Y = abs(fft(y))/numel(y)*2; h1 = Y(5); h2 = Y(9); h3 = Y(13);
        res(a, k).v = v; res(a, k).g = h1/amp(a); res(a, k).h2 = 100*h2/h1; res(a, k).h3 = 100*h3/h1; res(a, k).dc = mean(y);
        fprintf('amp %.1f V, case %d: attenuation %.3f, H2 %.2f %%, H3 %.3f %%, dc %.1f mV\n', amp(a), k, res(a, k).g, res(a, k).h2, res(a, k).h3, 1e3*res(a, k).dc);
    end
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(1, 2.3); ms = 1e3;
plot(ax(1), (res(2, 1).v.t - 1e-3)*ms, res(2, 1).v.y, 'Color', C('red')); plot(ax(1), (res(2, 2).v.t - 1e-3)*ms, res(2, 2).v.y, 'Color', C('blue'));
xlim(ax(1), [0 3]); ylim(ax(1), [-0.35 0.45]); xlabel(ax(1), 'time (ms)'); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q3.22  1 k\Omega + JFET attenuator (r_{DS} \approx 400 \Omega), 1 V pk at 1 kHz in: plain vs linearized gate');
legend(ax(1), {'plain gate, V_{GS} = -1 V', 'linearized gate (V_{ctrl} = -2 V)'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
[~, j] = max(res(2, 1).v.y); mark(ax(1), (res(2, 1).v.t(j) - 1e-3)*ms, max(res(2, 1).v.y(res(2, 1).v.t > 1e-3)), sprintf('plain: H2 = %.1f %% at 1 V (%.1f %% at 0.1 V)', res(2, 1).h2, res(1, 1).h2), 0.04, 0.05, C('red'));
mark(ax(1), 1.75, min(res(2, 2).v.y(res(2, 2).v.t > 1e-3)), sprintf('linearized: H2 = %.2f %%, H3 = %.2f %%', res(2, 2).h2, res(2, 2).h3), 0.04, -0.06, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_22');
end

% =========================================================================
%  Q3.23  1 GOhm input node: JFET gate leakage vs temperature and PCB leakage, guard ring
% =========================================================================
function q23(cfg)
m = newModel('q3_23_leakage_guard'); dcInit(m);
add(m, 'V15', lib('V'), 'v0', '15'); gw(m, 'V15:R1');
T = linspace(0, 60, 601)'; ig = 10e-12*2.^((T + 25 - 25)/10);
nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    add(m, ['Rb' s], lib('R'), 'R', '1e9'); add(m, ['Cn' s], lib('C'), 'c', '10e-12', 'c_unit', 'F');
    add(m, ['Ig' s], lib('CI')); w(m, ['Ig' s ':L1'], ['Rb' s ':L1']); gw(m, ['Ig' s ':R2']);
    drive(m, ['ig' s], ['Ig' s ':R1'], [T ig], 'A');
    w(m, ['Rb' s ':L1'], ['Cn' s ':L1']); gw(m, ['Rb' s ':R1']); gw(m, ['Cn' s ':R1']);
    vG(m, ['v' s], ['Rb' s ':L1']);
end
add(m, 'Rpb', lib('R'), 'R', '1e11'); w(m, 'V15:L1', 'Rpb:L1'); w(m, 'Rpb:R1', 'Rbb:L1');
add(m, 'Rpc', lib('R'), 'R', '1e11'); add(m, 'Gd', lib('CV')); gw(m, 'Gd:R2');
add(m, 'Rgd', lib('R'), 'R', '1e9'); w(m, 'V15:L1', 'Rgd:L1'); w(m, 'Rgd:R1', 'Gd:L1');
add(m, 'Gain', 'simulink/Continuous/Transfer Fcn', 'Numerator', '1', 'Denominator', '[1e-3 1]'); add(m, 'S2PSg', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V');
add_line(m, 'PS2S_vc/1', 'Gain/1'); add_line(m, 'Gain/1', 'S2PSg/1'); w(m, 'S2PSg:R1', 'Gd:R1');
w(m, 'Gd:L1', 'Rpc:L1'); w(m, 'Rpc:R1', 'Rbc:L1');
simCfg(m, 60, 'MaxStep', '0.05');
o = sim(m); r = struct(); for k = 1:3, r(k).v = sig(o, ['v' nm{k}]); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:3, r(k).v25 = yat(r(k).v.t, r(k).v.y, 0.5); r(k).v85 = r(k).v.y(end); fprintf('case %d: offset at 25 C %.2f mV, at 85 C %.1f mV\n', k, 1e3*r(k).v25, 1e3*r(k).v85); end
[f, ax] = newFig(1, 2.3); cols = {C('green'), C('red'), C('blue')};
for k = 1:2, plot(ax(1), r(k).v.t + 25, 1e3*r(k).v.y, 'Color', cols{k}); end
plot(ax(1), r(3).v.t + 25, 1e3*r(3).v.y, '--', 'Color', cols{3}, 'LineWidth', 1.4);
xlim(ax(1), [25 85]); ylim(ax(1), [-20 900]); xlabel(ax(1), 'board temperature (°C)'); ylabel(ax(1), 'offset at the 1 G\Omega input node (mV)');
ttl(f, 'Q3.23  JFET input with a 1 G\Omega bias resistor: gate leakage (doubles every 10 °C) and PCB leakage');
legend(ax(1), {'gate leakage only (10 pA at 25 °C)', '+ 100 G\Omega leakage path to a +15 V trace', '+ same leakage onto a guard ring at the node voltage (= green)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 85, 1e3*r(1).v85, sprintf('%.0f mV at 85 °C (640 pA \\times 1 G\\Omega), guarded or gate-only', 1e3*r(1).v85), -0.04, -0.15, cols{1});
mark(ax(1), 85, 1e3*r(2).v85, sprintf('%.0f mV with the unguarded leakage path', 1e3*r(2).v85), -0.04, 0.05, cols{2});
mark(ax(1), 40, 1e3*yat(r(2).v.t, r(2).v.y, 15), sprintf('%.0f mV already at 25 °C', 1e3*r(2).v25), 0.03, 0.1, cols{2});
footer(f, m); exportFig(f, cfg, 'q3_23');
end

% =========================================================================
%  Q3.24  Dynamic gate current: 10 V into a 2 nF power MOSFET gate via 10 Ohm vs 1 kOhm
% =========================================================================
function q24(cfg)
m = newModel('q3_24_gate_current'); dcInit(m);
add(m, 'V24', lib('V'), 'v0', '24'); gw(m, 'V24:R1');
add(m, 'Vg', lib('CV')); gw(m, 'Vg:R2'); drive(m, 'vg', 'Vg:R1', [0 0; 0.2e-6 0; 0.201e-6 10; 6e-6 10], 'V');
nm = {'a', 'b'}; rg = {'10', '1000'};
for k = 1:2
    s = nm{k};
    add(m, ['RL' s], lib('R'), 'R', '4.8');
    fet(m, ['Q' s], 'NMOS', 0, 0, 'parameterization', 'ee.enum.mosfet.parameterization.datasheet', 'Rds', '0.02', 'Id', '10', 'Vgs', '10', 'Vth', '3', 'RD', '0.001', 'C_iss', '2000', 'C_rss', '200');
    w(m, 'V24:L1', ['RL' s ':L1']); w(m, ['RL' s ':R1'], ['Q' s ':R1']); gw(m, ['Q' s ':R2']);
    add(m, ['Rg' s], lib('R'), 'R', rg{k}); iMeas(m, ['ig' s], 'Vg:L1', ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['Q' s ':L1']);
    vG(m, ['vd' s], ['Q' s ':R1']); vG(m, ['vgs' s], ['Q' s ':L1']);
end
simCfg(m, 6e-6, 'MaxStep', '1e-9');
o = sim(m); r = struct(); for k = 1:2, r(k).i = sig(o, ['ig' nm{k}]); r(k).vd = sig(o, ['vd' nm{k}]); r(k).vg = sig(o, ['vgs' nm{k}]); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2
    r(k).ipk = max(r(k).i.y); t = r(k).vd.t; y = r(k).vd.y; r(k).tf = (t(find(y < 2.4 & t > 0.2e-6, 1)) - t(find(y < 21.6 & t > 0.2e-6, 1)))*1e9;
    r(k).ton = (t(find(y < 2.4 & t > 0.2e-6, 1)) - 0.2e-6)*1e9; r(k).qg = trapz(r(k).i.t, r(k).i.y)*1e9;
    r(k).plat = median(r(k).vg.y(r(k).vg.t > 0.2e-6 & y > 3 & y < 21));
    fprintf('Rg %s: Ig peak %.3f A, drain fall %.1f ns, on after %.1f ns, plateau %.2f V, Qg %.1f nC\n', rg{k}, r(k).ipk, r(k).tf, r(k).ton, r(k).plat, r(k).qg);
end
[f, ax] = newFig(2, [1.2 1.2]); us = 1e6;
plot(ax(1), (r(1).i.t - 0.2e-6)*us, 1e3*r(1).i.y, 'Color', C('blue')); plot(ax(1), (r(2).i.t - 0.2e-6)*us, 1e3*r(2).i.y*50, 'Color', C('red'));
set(ax(1), 'XScale', 'log'); xlim(ax(1), [1e-3 5]); ylim(ax(1), [-30 1100]); ylabel(ax(1), 'gate current (mA)');
ttl(f, 'Q3.24  10 V gate step into a power MOSFET (C_{iss} 2 nF, C_{rss} 200 pF) switching 5 A at 24 V');
legend(ax(1), {'R_G = 10 \Omega', 'R_G = 1 k\Omega (\times 50)'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 0.002, 1e3*r(1).ipk, sprintf('%.2f A peak: a "voltage-driven" gate needs amps', r(1).ipk), 0.05, -0.05, C('blue'));
plot(ax(2), (r(1).vd.t - 0.2e-6)*us, r(1).vd.y, 'Color', C('blue')); plot(ax(2), (r(2).vd.t - 0.2e-6)*us, r(2).vd.y, 'Color', C('red'));
set(ax(2), 'XScale', 'log'); xlim(ax(2), [1e-3 5]); ylim(ax(2), [-1 27]); ylabel(ax(2), 'V_{DS} (V)'); xlabel(ax(2), 'time after the gate step (µs, log)');
mark(ax(2), r(1).ton*1e-3, 2.4, sprintf('10 \\Omega: on in %.0f ns', r(1).ton), 0.05, 0.3, C('blue'));
mark(ax(2), r(2).ton*1e-3, 2.4, sprintf('1 k\\Omega: %.2f µs (drain fall %.0f ns)', r(2).ton*1e-3, r(2).tf), -0.05, 0.5, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_24');
end

% =========================================================================
%  Q3.25  Using RDS(on) as a current-sense resistor: temperature error
% =========================================================================
function q25(cfg)
m = newModel('q3_25_rdson_sense'); dcInit(m);
add(m, 'VG', lib('V'), 'v0', '10'); gw(m, 'VG:R1');
nm = {'a', 'b'}; rds = {'0.010', '0.0145'};
for k = 1:2
    s = nm{k};
    fet(m, ['Q' s], 'NMOS', 0, 0, 'parameterization', 'ee.enum.mosfet.parameterization.datasheet', 'Rds', rds{k}, 'Id', '20', 'Vgs', '10', 'Vth', '3', 'RD', '0.0005', 'RS', '0.0001', 'C_iss', '2000', 'C_rss', '200');
    w(m, 'VG:L1', ['Q' s ':L1']); gw(m, ['Q' s ':R2']);
    add(m, ['I' s], lib('CI')); w(m, ['I' s ':L1'], ['Q' s ':R1']); gw(m, ['I' s ':R2']);
    drive(m, ['i' s], ['I' s ':R1'], [0 0; 1 10], 'A'); vG(m, ['v' s], ['Q' s ':R1']);
end
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb'); z = va.t > 0.005; i = interp1([0 1], [0 10], va.t(z));
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v5a = yat(i, va.y(z), 5); v5b = yat(i, vb.y(z), 5); ie = v5b/v5a*5;
fprintf('at 5 A: 25 C %.1f mV, 125 C %.1f mV -> reads %.2f A (error %.0f %%); shunt 50 ppm/K: %.2f %%\n', 1e3*v5a, 1e3*v5b, ie, 100*(ie/5 - 1), 100*50e-6*100);
[f, ax] = newFig(1, 2.2);
plot(ax(1), i, 1e3*va.y(z), 'Color', C('blue')); plot(ax(1), i, 1e3*vb.y(z), 'Color', C('red'));
xline(ax(1), 5, ':', 'Color', C('gray'));
xlim(ax(1), [0 10]); ylim(ax(1), [0 160]); xlabel(ax(1), 'load current (A)'); ylabel(ax(1), 'V_{DS} (mV)');
ttl(f, 'Q3.25  Lossless current sensing across a MOSFET (R_{DS(on)} 10 m\Omega at 25 °C, +0.45 %/K)');
legend(ax(1), {'T_j = 25 °C', 'T_j = 125 °C (R_{DS(on)} \times 1.45)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 5, 1e3*v5a, sprintf('%.1f mV at 5 A, 25 °C', 1e3*v5a), 0.04, -0.12, C('blue'));
mark(ax(1), 5, 1e3*v5b, sprintf('%.1f mV at 125 °C: reads as %.1f A (+%.0f %%)', 1e3*v5b, ie, 100*(ie/5 - 1)), 0.04, 0.12, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_25');
end

% =========================================================================
%  Q3.26  Transconductance versus drain current: JFET vs BJT
% =========================================================================
function q26(cfg)
m = newModel('q3_26_gm_vs_id'); dcInit(m);
add(m, 'VD', lib('V'), 'v0', '10'); gw(m, 'VD:R1');
add(m, 'VG', lib('CV')); gw(m, 'VG:R2'); drive(m, 'vg', 'VG:R1', [0 -1.995; 1 0], 'V'); vG(m, 'vgs', 'VG:L1');
jfet(m, 'J', 5e-3, -2); w(m, 'VG:L1', 'J:L1'); gw(m, 'J:R2'); iMeas(m, 'i', 'VD:L1', 'J:R1');
simCfg(m, 1, 'MaxStep', '5e-4');
o = sim(m); v = sig(o, 'vgs'); i = sig(o, 'i'); z = v.t > 0.005;
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
x = linspace(-1.99, 0, 2000)'; id = yat(v.y(z), i.y(z), x); gm = gradient(id, x); j = id > 1e-6;
for I0 = [0.1e-3 1e-3 5e-3]
    g = interp1(id(j), gm(j), min(I0, 0.999*max(id)));
    fprintf('ID %.2f mA: JFET gm %.3f mS (2*sqrt(Idss*I)/|Vp| = %.3f), BJT gm %.1f mS, ratio %.1f\n', 1e3*I0, 1e3*g, 1e3*2*sqrt(5e-3*I0)/2, 1e3*I0/0.025, (I0/0.025)/g);
end
[f, ax] = newFig(1, 2.3);
loglog(ax(1), 1e3*id(j), 1e3*gm(j), 'Color', C('blue')); ii = logspace(-3, log10(5), 50);
loglog(ax(1), ii, 40*ii, '--', 'Color', C('red'));
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [1e-2 5]); ylim(ax(1), [0.05 300]);
xlabel(ax(1), 'drain / collector current (mA)'); ylabel(ax(1), 'g_m (mS)');
ttl(f, 'Q3.26  Transconductance vs current: JFET (I_{DSS} 5 mA, V_P -2 V) and an ideal BJT (g_m = I_C/25 mV)');
legend(ax(1), {'JFET: g_m = 2\surd(I_{DSS} I_D)/|V_P|  (\propto \surd I)', 'BJT: g_m = I_C / 25 mV  (\propto I)'}, 'Location', 'northwest', 'Box', 'off', 'AutoUpdate', 'off');
for I0 = [0.1 1]
    g = interp1(1e3*id(j), 1e3*gm(j), I0);
    text(ax(1), I0*1.15, g/1.6, sprintf('%.2f mS at %.1f mA', g, I0), 'FontSize', 8, 'Color', C('blue'));
    plot(ax(1), I0, g, 'o', 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w');
    text(ax(1), I0/1.15, 40*I0*1.7, sprintf('%.0f mS', 40*I0), 'FontSize', 8, 'Color', C('red'), 'HorizontalAlignment', 'right');
    plot(ax(1), I0, 40*I0, 'o', 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
end
footer(f, m); exportFig(f, cfg, 'q3_26');
end

% =========================================================================
%  Q3.27  JFET output conductance and the intrinsic gain limit g_m/g_os
% =========================================================================
function q27(cfg)
m = newModel('q3_27_output_conductance'); dcInit(m);
add(m, 'VD', lib('CV')); gw(m, 'VD:R2'); drive(m, 'vd', 'VD:R1', [0 0; 1 20], 'V'); vG(m, 'vds', 'VD:L1');
vg = [0 -0.5 -1.0]; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    jfet(m, ['J' s], 5e-3, -2, 0.02); add(m, ['VG' s], lib('V'), 'v0', num2str(vg(k))); gw(m, ['VG' s ':R1']);
    w(m, ['VG' s ':L1'], ['J' s ':L1']); gw(m, ['J' s ':R2']); iMeas(m, ['i' s], 'VD:L1', ['J' s ':R1']);
end
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vds'); z = v.t > 0.005; x = v.y(z); cols = {C('blue'), C('green'), C('red')};
for k = 1:3
    i = sig(o, ['i' nm{k}]); r(k).i = i.y(z); r(k).i10 = yat(x, r(k).i, 10);
    r(k).gos = (yat(x, r(k).i, 15) - yat(x, r(k).i, 5))/10; r(k).gm = 2*sqrt(5e-3*r(k).i10/(1 + 0.02*10))/2*(1 + 0.02*10);
    r(k).mu = r(k).gm/r(k).gos;
    fprintf('VGS %.1f: ID(10V) %.3f mA, gos %.2f uS (ro %.0f k), gm %.2f mS, mu = gm/gos = %.0f\n', vg(k), 1e3*r(k).i10, 1e6*r(k).gos, 1e-3/r(k).gos, 1e3*r(k).gm, r(k).mu);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(1, 2.3);
for k = 1:3, plot(ax(1), x, 1e3*r(k).i, 'Color', cols{k}); end
xlim(ax(1), [0 20]); ylim(ax(1), [0 7.5]); xlabel(ax(1), 'V_{DS} (V)'); ylabel(ax(1), 'I_D (mA)');
ttl(f, 'Q3.27  JFET drain curves with finite output conductance (\lambda = 0.02/V): the intrinsic gain limit');
legend(ax(1), {'V_{GS} = 0', 'V_{GS} = -0.5 V', 'V_{GS} = -1.0 V'}, 'Location', 'northwest', 'Box', 'off');
for k = 1:3
    mark(ax(1), 10, 1e3*r(k).i10, sprintf('r_o = %.0f k\\Omega, g_m = %.2f mS: g_m r_o = %.0f', 1e-3/r(k).gos, 1e3*r(k).gm, r(k).mu), 0.03, 0.09, cols{k});
end
footer(f, m); exportFig(f, cfg, 'q3_27');
end

% =========================================================================
%  Q3.28  Cascode JFET amplifier removes the Miller effect (100 kOhm source)
% =========================================================================
function q28(cfg)
m = newModel('q3_28_cascode_amp');
add(m, 'V20', lib('V'), 'v0', '20'); gw(m, 'V20:R1'); add(m, 'VB', lib('V'), 'v0', '4'); gw(m, 'VB:R1');
add(m, 'VS', lib('CV')); gw(m, 'VS:R2'); drive(m, 'vs', 'VS:R1', [0 0; 1 0], 'V'); vG(m, 'vi', 'VS:L1');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    jfet(m, ['J' s], 5e-3, -2, 0.005); set_param([m '/J' s], 'C_iss', '4.5', 'C_rss', '1.5');
    add(m, ['RD' s], lib('R'), 'R', '8200'); add(m, ['RS' s], lib('R'), 'R', '1000'); add(m, ['CS' s], lib('C'), 'c', '100e-6', 'c_unit', 'F');
    add(m, ['Rg' s], lib('R'), 'R', '100e3'); add(m, ['CL' s], lib('C'), 'c', '2e-12', 'c_unit', 'F');
    w(m, ['J' s ':R2'], ['RS' s ':L1']); gw(m, ['RS' s ':R1']); w(m, ['J' s ':R2'], ['CS' s ':L1']); gw(m, ['CS' s ':R1']);
    w(m, 'VS:L1', ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['J' s ':L1']); w(m, 'V20:L1', ['RD' s ':L1']);
end
w(m, 'RDa:R1', 'Ja:R1'); w(m, 'Ja:R1', 'CLa:L1'); gw(m, 'CLa:R1'); vG(m, 'voa', 'Ja:R1');
jfet(m, 'Jc', 10e-3, -4, 0.005); set_param([m '/Jc'], 'C_iss', '4.5', 'C_rss', '1.5');
w(m, 'RDb:R1', 'Jc:R1'); w(m, 'Jc:R2', 'Jb:R1'); w(m, 'VB:L1', 'Jc:L1'); w(m, 'Jc:R1', 'CLb:L1'); gw(m, 'CLb:R1'); vG(m, 'vob', 'Jc:R1');
dcInit(m); simCfg(m, 1e-3, 'MaxStep', '1e-6');
fq = logspace(2, 7, 11);
[G, ~] = acsw(m, fq, {'voa', 'vob'}, 16, 0.01);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
lb = {'plain common-source', 'cascode'};
for k = 1:2
    g0(k) = G(k, 1); f3(k) = 10^interp1(20*log10(G(k, :)/g0(k)), log10(fq), -3);
    fprintf('%s: gain %.2f, f3dB %.3g Hz, implied Cin %.1f pF\n', lb{k}, g0(k), f3(k), 1e12/(2*pi*1e5*f3(k)));
end
[f, ax] = newFig(1, 2.3);
semilogx(ax(1), fq, 20*log10(G(1, :)), 'o-', 'Color', C('red'), 'MarkerSize', 4); semilogx(ax(1), fq, 20*log10(G(2, :)), 'o-', 'Color', C('blue'), 'MarkerSize', 4);
bode_axes(ax(1)); xlim(ax(1), [1e2 1e7]); ylim(ax(1), [-10 32]); xlabel(ax(1), 'frequency (Hz)'); ylabel(ax(1), 'gain (dB)');
ttl(f, 'Q3.28  JFET amplifier (gain 19) driven from 100 k\Omega: plain common-source vs cascode');
legend(ax(1), lb, 'Location', 'southwest', 'Box', 'off');
mark(ax(1), f3(1), 20*log10(g0(1)) - 3, sprintf('plain: f_{3dB} = %.0f kHz (C_{in} \\approx %.0f pF)', f3(1)/1e3, 1e12/(2*pi*1e5*f3(1))), -0.04, -0.25, C('red'));
mark(ax(1), f3(2), 20*log10(g0(2)) - 3, sprintf('cascode: f_{3dB} = %.0f kHz (C_{in} \\approx %.0f pF)', f3(2)/1e3, 1e12/(2*pi*1e5*f3(2))), 0.02, 0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_28');
end

% =========================================================================
%  Q3.29  Battery-powered JFET preamp: gain and bandwidth vs bias current (fixed 5 V across R_D)
% =========================================================================
function q29(cfg)
m = newModel('q3_29_bias_vs_battery'); dcInit(m);
add(m, 'V9', lib('V'), 'v0', '9'); gw(m, 'V9:R1');
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); t = linspace(0, 5e-3, 5001)'; drive(m, 'vi', 'Vi:R1', [t 0.01*sin(2*pi*1000*t)], 'V');
I = [0.25 0.5 1 2]*1e-3; nm = {'a', 'b', 'c', 'd'};
for k = 1:4
    s = nm{k}; vgs = -2*(1 - sqrt(I(k)/5e-3)); rs = -vgs/I(k); rd = 5/I(k);
    jfet(m, ['J' s], 5e-3, -2); add(m, ['RD' s], lib('R'), 'R', sprintf('%.6g', rd)); add(m, ['RS' s], lib('R'), 'R', sprintf('%.6g', rs));
    add(m, ['CS' s], lib('C'), 'c', '1e-3', 'c_unit', 'F'); add(m, ['CL' s], lib('C'), 'c', '10e-12', 'c_unit', 'F');
    iMeas(m, ['i' s], 'V9:L1', ['RD' s ':L1']); w(m, ['RD' s ':R1'], ['J' s ':R1']); w(m, ['J' s ':R2'], ['RS' s ':L1']); gw(m, ['RS' s ':R1']);
    w(m, ['J' s ':R2'], ['CS' s ':L1']); gw(m, ['CS' s ':R1']); w(m, ['J' s ':R1'], ['CL' s ':L1']); gw(m, ['CL' s ':R1']);
    w(m, 'Vi:L1', ['J' s ':L1']); vG(m, ['vo' s], ['J' s ':R1']);
end
simCfg(m, 5e-3, 'MaxStep', '2e-6');
o = sim(m);
for k = 1:4
    v = sig(o, ['vo' nm{k}]); i = sig(o, ['i' nm{k}]); z = v.t > 3e-3;
    r(k).g = (max(v.y(z)) - min(v.y(z)))/0.02; r(k).i = mean(i.y(z)); r(k).bw = 1/(2*pi*5/I(k)*10e-12);
    r(k).gth = 2*sqrt(5e-3*I(k))/2*5/I(k); r(k).life = 0.5/r(k).i;
    fprintf('I %.2f mA: measured %.3f mA, gain %.2f (theory %.2f), output pole %.2f MHz, 500 mAh 9 V battery: %.0f h\n', 1e3*I(k), 1e3*r(k).i, r(k).g, r(k).gth, r(k).bw/1e6, r(k).life);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.2 1.1]);
ii = 1e3*[r.i];
plot(ax(1), ii, [r.g], 'o-', 'Color', C('blue'), 'MarkerFaceColor', C('blue'));
set(ax(1), 'XScale', 'log'); xlim(ax(1), [0.2 2.5]); ylim(ax(1), [0 27]); ylabel(ax(1), 'voltage gain'); ax(1).XTick = [0.25 0.5 1 2];
ttl(f, 'Q3.29  JFET preamp on a 9 V battery, 5 V across R_D: what the bias current buys');
for k = [1 4], mark(ax(1), ii(k), r(k).g, sprintf('%.2f mA: gain %.1f', ii(k), r(k).g), 0.06*(k == 1) - 0.06*(k == 4), 0.15, C('blue')); end
text(ax(1), 0.6, 4, 'gain = g_m R_D = 2\surd(I_{DSS} I) / |V_P| \times 5 V / I  \propto 1/\surd I', 'FontSize', 8, 'Color', C('dark'));
plot(ax(2), ii, [r.bw]/1e6, 's-', 'Color', C('red'), 'MarkerFaceColor', C('red'));
set(ax(2), 'XScale', 'log'); xlim(ax(2), [0.2 2.5]); ylim(ax(2), [0 7.5]); ylabel(ax(2), 'output pole (MHz), 10 pF load'); xlabel(ax(2), 'bias current = battery current (mA)'); ax(2).XTick = [0.25 0.5 1 2];
for k = [1 4], mark(ax(2), ii(k), r(k).bw/1e6, sprintf('%.1f MHz, %.0f h battery life', r(k).bw/1e6, r(k).life), 0.06*(k == 1) - 0.06*(k == 4), 0.2, C('red')); end
footer(f, m); exportFig(f, cfg, 'q3_29');
end

% =========================================================================
%  Q3.30  Bench measurement of I_DSS and V_P with a decade box in the source
% =========================================================================
function q30(cfg)
rs = [0 10 100 1e3 1e4 1e5 1e6 1e7]; res = zeros(numel(rs), 2);
m = newModel('q3_30_idss_vp_test'); dcInit(m);
add(m, 'VD', lib('V'), 'v0', '15'); gw(m, 'VD:R1');
jfet(m, 'J', 5e-3, -2, 0.005); add(m, 'RS', lib('R'), 'R', '1');
iMeas(m, 'i', 'VD:L1', 'J:R1'); w(m, 'J:R2', 'RS:L1'); gw(m, 'RS:R1'); gw(m, 'J:L1'); vG(m, 'vs', 'J:R2');
simCfg(m, 1e-3, 'MaxStep', '1e-4');
for k = 1:numel(rs)
    set_param([m '/RS'], 'R', sprintf('%.6g', max(rs(k), 1e-3)));
    o = sim(m); i = sig(o, 'i'); v = sig(o, 'vs'); res(k, :) = [i.y(end) v.y(end)];
    fprintf('Rs %.0e: ID %.4g mA, VGS = %.4f V\n', rs(k), 1e3*res(k, 1), -res(k, 2));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.1 1.1]); x = max(rs, 1);
loglog(ax(1), x, 1e3*res(:, 1), 'o-', 'Color', C('blue'), 'MarkerFaceColor', C('blue'));
set(ax(1), 'XScale', 'log', 'YScale', 'log'); xlim(ax(1), [0.5 2e7]); ylim(ax(1), [1e-4 300]); ylabel(ax(1), 'I_D (mA)');
ttl(f, 'Q3.30  Finding I_{DSS} and V_P: decade box in the source, gate grounded, 15 V supply');
text(ax(1), 0.7, 1e3*res(1, 1)*8, sprintf('R_S = 0: I_{DSS} = %.2f mA', 1e3*res(1, 1)), 'FontSize', 8, 'Color', C('blue'));
semilogx(ax(2), x, -res(:, 2), 'o-', 'Color', C('red'), 'MarkerFaceColor', C('red'));
set(ax(2), 'XScale', 'log'); xlim(ax(2), [0.5 2e7]); ylim(ax(2), [-2.3 0.2]); ylabel(ax(2), 'V_{GS} = -V_S (V)'); xlabel(ax(2), 'source resistance R_S (\Omega; 0 \Omega plotted at 1)');
yline(ax(2), -2, '--', 'Color', C('gray'));
text(ax(2), 3e4, -1.6, sprintf('R_S = 10 M\\Omega: V_{GS} = %.3f V \\approx V_P', -res(end, 2)), 'FontSize', 8, 'Color', C('red'));
text(ax(2), 3e2, -0.5, sprintf('R_S = 1 k\\Omega: %.3f V, %.3f mA', -res(4, 2), 1e3*res(4, 1)), 'FontSize', 8, 'Color', C('red'));
footer(f, m); exportFig(f, cfg, 'q3_30');
end

% =========================================================================
%  Q3.31  CMOS analog switch: R_ON versus signal voltage at 5 V and 2.5 V supply
% =========================================================================
function q31(cfg)
m = newModel('q3_31_cmos_switch_ron'); dcInit(m);
vdd = [5 2.5]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['VA' s], lib('CV')); gw(m, ['VA' s ':R2']); drive(m, ['va' s], ['VA' s ':R1'], [0 0; 1 vdd(k)], 'V');
    add(m, ['VB' s], lib('CV')); gw(m, ['VB' s ':R2']); drive(m, ['vb' s], ['VB' s ':R1'], [0 -0.01; 1 vdd(k) - 0.01], 'V');
    fet(m, ['N' s], 'NMOS', 0.004, 0.8, 'C_iss', '5', 'C_rss', '1'); fet(m, ['P' s], 'PMOS', 0.004, -0.8, 'C_iss', '5', 'C_rss', '1');
    add(m, ['GN' s], lib('V'), 'v0', num2str(vdd(k))); gw(m, ['GN' s ':R1']); w(m, ['GN' s ':L1'], ['N' s ':L1']); gw(m, ['P' s ':L1']);
    iMeas(m, ['in' s], ['VA' s ':L1'], ['N' s ':R1']); w(m, ['N' s ':R2'], ['VB' s ':L1']);
    iMeas(m, ['ip' s], ['VA' s ':L1'], ['P' s ':R2']); w(m, ['P' s ':R1'], ['VB' s ':L1']);
    vG(m, ['v' s], ['VA' s ':L1']);
end
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); cols = {C('blue'), C('red')};
for k = 1:2
    v = sig(o, ['v' nm{k}]); a = sig(o, ['in' nm{k}]); b = sig(o, ['ip' nm{k}]); z = v.t > 0.005;
    r(k).x = v.y(z); r(k).rn = 0.01./max(a.y(z), 1e-9); r(k).rp = 0.01./max(b.y(z), 1e-9); r(k).r = 0.01./(a.y(z) + b.y(z));
    r(k).rmid = yat(r(k).x, r(k).r, vdd(k)/2); r(k).r0 = yat(r(k).x, r(k).r, 0.05); r(k).rmax = max(r(k).r);
    fprintf('VDD %.1f: Ron at 0 V %.0f, at mid %.0f, max %.0f ohm (flatness %.0f ohm)\n', vdd(k), r(k).r0, r(k).rmid, r(k).rmax, r(k).rmax - min(r(k).r));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.2 1.2]);
for k = 1:2
    plot(ax(k), r(k).x, r(k).rn, ':', 'Color', C('blue'), 'LineWidth', 1.2); plot(ax(k), r(k).x, r(k).rp, ':', 'Color', C('red'), 'LineWidth', 1.2);
    plot(ax(k), r(k).x, r(k).r, 'Color', C('dark'), 'LineWidth', 2);
    xlim(ax(k), [0 vdd(k)]); ylabel(ax(k), 'R_{ON} (\Omega)');
end
ylim(ax(1), [0 400]); ylim(ax(2), [0 1200]);
ttl(f, 'Q3.31  CMOS analog switch (n- and p-MOSFET in parallel, V_{th} \pm0.8 V, k = 2 mA/V^2): R_{ON} vs signal');
legend(ax(1), {'n-MOSFET alone', 'p-MOSFET alone', 'parallel (CMOS switch)'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 2.5, r(1).rmid, sprintf('V_{DD} = 5 V: %.0f \\Omega mid-supply, %.0f \\Omega at the rails', r(1).rmid, r(1).r0), 0.04, 0.3, C('dark'));
xlabel(ax(1), 'signal voltage (V), V_{DD} = 5 V');
mark(ax(2), 1.25, r(2).rmid, sprintf('V_{DD} = 2.5 V: R_{ON} peaks at %.0f \\Omega in the middle', r(2).rmax), 0.04, 0.15, C('dark'));
xlabel(ax(2), 'signal voltage (V), V_{DD} = 2.5 V');
footer(f, m); exportFig(f, cfg, 'q3_31');
end

% =========================================================================
%  Q3.32  OFF isolation: feedthrough of an open switch (1 pF) and the T-switch
% =========================================================================
function q32(cfg)
m = newModel('q3_32_off_isolation');
add(m, 'VS', lib('CV')); gw(m, 'VS:R2'); drive(m, 'vs', 'VS:R1', [0 0; 1 0], 'V'); vG(m, 'vi', 'VS:L1');
add(m, 'Rs', lib('R'), 'R', '50'); w(m, 'VS:L1', 'Rs:L1');
add(m, 'Ca', lib('C'), 'c', '1e-12', 'c_unit', 'F'); add(m, 'RLa', lib('R'), 'R', '1000');
w(m, 'Rs:R1', 'Ca:L1'); w(m, 'Ca:R1', 'RLa:L1'); gw(m, 'RLa:R1'); vG(m, 'voa', 'RLa:L1');
add(m, 'Cb', lib('C'), 'c', '1e-12', 'c_unit', 'F'); add(m, 'RLb', lib('R'), 'R', '50');
w(m, 'Rs:R1', 'Cb:L1'); w(m, 'Cb:R1', 'RLb:L1'); gw(m, 'RLb:R1'); vG(m, 'vob', 'RLb:L1');
add(m, 'Cc1', lib('C'), 'c', '1e-12', 'c_unit', 'F'); add(m, 'Cc2', lib('C'), 'c', '1e-12', 'c_unit', 'F');
add(m, 'Ron', lib('R'), 'R', '100'); add(m, 'RLc', lib('R'), 'R', '1000');
w(m, 'Rs:R1', 'Cc1:L1'); w(m, 'Cc1:R1', 'Ron:L1'); gw(m, 'Ron:R1'); w(m, 'Cc1:R1', 'Cc2:L1'); w(m, 'Cc2:R1', 'RLc:L1'); gw(m, 'RLc:R1'); vG(m, 'voc', 'RLc:L1');
dcInit(m); simCfg(m, 1e-3, 'MaxStep', '1e-6');
fq = logspace(4, 8.5, 10);
[G, ~] = acsw(m, fq, {'voa', 'vob', 'voc'}, 12, 1);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
GdB = 20*log10(G); g10 = interp1(log10(fq), GdB', 7)';
fprintf('isolation at 10 MHz: single into 1k %.1f dB, into 50 ohm %.1f dB, T-switch into 1k %.1f dB\n', g10);
[f, ax] = newFig(1, 2.3); cols = {C('red'), C('green'), C('blue')};
for k = 1:3, semilogx(ax(1), fq, GdB(k, :), 'o-', 'Color', cols{k}, 'MarkerSize', 4); end
bode_axes(ax(1)); xlim(ax(1), [1e4 3e8]); ylim(ax(1), [-160 5]); xlabel(ax(1), 'frequency (Hz)'); ylabel(ax(1), 'feedthrough of the OFF switch (dB)');
ttl(f, 'Q3.32  OFF isolation of an analog switch (C_{DS(off)} = 1 pF, 50 \Omega source): load and T-switch');
legend(ax(1), {'single switch, 1 k\Omega load', 'single switch, 50 \Omega load', 'T-switch (two OFF, middle shunted by 100 \Omega ON), 1 k\Omega'}, 'Location', 'northwest', 'Box', 'off');
for k = 1:3, mark(ax(1), 1e7, g10(k), sprintf('%.0f dB at 10 MHz', g10(k)), -0.06, 0.06 + 0.04*(k == 2), cols{k}); end
text(ax(1), 1.2e6, -140, '+20 dB/decade: the open switch is a 1 pF capacitor', 'FontSize', 8, 'Color', C('dark'));
footer(f, m); exportFig(f, cfg, 'q3_32');
end

% =========================================================================
%  Q3.33  Charge injection: hold step on 100 pF vs 1 nF, n-MOS vs CMOS switch
% =========================================================================
function q33(cfg)
m = newModel('q3_33_charge_injection'); dcInit(m);
add(m, 'V1', lib('V'), 'v0', '1'); gw(m, 'V1:R1');
add(m, 'G', lib('CV')); gw(m, 'G:R2'); add(m, 'Gb', lib('CV')); gw(m, 'Gb:R2');
tp = [0 5; 2e-6 5; 2.02e-6 0; 6e-6 0]; drive(m, 'g', 'G:R1', tp, 'V'); drive(m, 'gb', 'Gb:R1', [tp(:, 1) 5 - tp(:, 2)], 'V');
ch = {'100e-12', '1e-9', '100e-12'}; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    fet(m, ['N' s], 'NMOS', 0.004, 0.8, 'C_iss', '4', 'C_rss', '2');
    add(m, ['Ch' s], lib('C'), 'c', ch{k}, 'c_unit', 'F');
    w(m, 'V1:L1', ['N' s ':R1']); w(m, ['N' s ':R2'], ['Ch' s ':L1']); gw(m, ['Ch' s ':R1']); w(m, 'G:L1', ['N' s ':L1']);
    vG(m, ['v' s], ['Ch' s ':L1']);
end
fet(m, 'Pc', 'PMOS', 0.004, -0.8, 'C_iss', '4', 'C_rss', '2'); w(m, 'V1:L1', 'Pc:R2'); w(m, 'Pc:R1', 'Chc:L1'); w(m, 'Gb:L1', 'Pc:L1');
simCfg(m, 6e-6, 'MaxStep', '2e-9');
o = sim(m); r = struct();
for k = 1:3, v = sig(o, ['v' nm{k}]); r(k).v = v; r(k).step = 1e3*(mean(v.y(v.t > 4e-6)) - mean(v.y(v.t > 1.5e-6 & v.t < 1.95e-6))); fprintf('case %d: hold step %.1f mV\n', k, r(k).step); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(1, 2.3); us = 1e6; cols = {C('red'), C('green'), C('blue')};
for k = 1:3, plot(ax(1), r(k).v.t*us, 1e3*(r(k).v.y - 1), 'Color', cols{k}); end
xline(ax(1), 2, ':', 'Color', C('gray')); text(ax(1), 2.05, 10, 'switch opens', 'FontSize', 8, 'Color', C('gray'));
xlim(ax(1), [1 5]); ylim(ax(1), [-100 15]); xlabel(ax(1), 'time (µs)'); ylabel(ax(1), 'V_{hold} - 1 V (mV)');
ttl(f, 'Q3.33  Sampling 1 V onto a hold capacitor: charge injection when the switch opens (C_{gd} 2 pF)');
legend(ax(1), {'n-MOS switch, C_H = 100 pF', 'n-MOS switch, C_H = 1 nF', 'CMOS (n + p, opposite gate edges), 100 pF'}, 'Location', 'southwest', 'Box', 'off');
for k = 1:3, mark(ax(1), 4, r(k).step, sprintf('%.1f mV', abs(r(k).step)*sign(r(k).step + 1e-9)), 0.04, 0.08, cols{k}); end
footer(f, m); exportFig(f, cfg, 'q3_33');
end

% =========================================================================
%  Q3.34  Gain switching: switch R_ON in series with 1 kOhm vs 100 kOhm gain resistors
% =========================================================================
function q34(cfg)
m = newModel('q3_34_switch_in_gain_path'); dcInit(m);
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); vG(m, 'vin', 'Vi:L1');
t = linspace(0, 5e-3, 10001)'; drive(m, 'vi', 'Vi:R1', [t 4*sin(2*pi*1000*t)], 'V');
add(m, 'GN', lib('V'), 'v0', '5'); gw(m, 'GN:R1'); add(m, 'GP', lib('V'), 'v0', '5'); gw(m, 'GP:L1');
rin = [1e3 100e3]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    fet(m, ['N' s], 'NMOS', 0.004, 0.8, 'C_iss', '5', 'C_rss', '1'); fet(m, ['P' s], 'PMOS', 0.004, -0.8, 'C_iss', '5', 'C_rss', '1');
    w(m, 'GN:L1', ['N' s ':L1']); w(m, 'GP:R1', ['P' s ':L1']);
    w(m, 'Vi:L1', ['N' s ':R1']); w(m, 'Vi:L1', ['P' s ':R2']); w(m, ['N' s ':R2'], ['P' s ':R1']);
    add(m, ['Ri' s], lib('R'), 'R', sprintf('%g', rin(k))); add(m, ['Rf' s], lib('R'), 'R', sprintf('%g', rin(k)));
    add(m, ['A' s], ee('OA'), 'A', '1e5', 'f', '10', 'Vdotmax', '1e7', 'Vmax', '10', 'Vmin', '-10', 'Rout', '10');
    w(m, ['N' s ':R2'], ['Ri' s ':L1']); w(m, ['Ri' s ':R1'], ['A' s ':L2']); w(m, ['A' s ':L2'], ['Rf' s ':L1']); w(m, ['Rf' s ':R1'], ['A' s ':R1']);
    gw(m, ['A' s ':L1']); vG(m, ['vo' s], ['A' s ':R1']);
end
simCfg(m, 5e-3, 'MaxStep', '2e-6');
o = sim(m); r = struct(); tt = 1e-3 + (0:7999)'*4e-3/8000;
for k = 1:2
    v = sig(o, ['vo' nm{k}]); y = interp1(v.t, v.y, tt); Y = abs(fft(y))/numel(y)*2;
    r(k).v = v; r(k).g = Y(5)/4; r(k).h2 = 100*Y(9)/Y(5); r(k).h3 = 100*Y(13)/Y(5); r(k).err = 100*(r(k).g - 1);
    fprintf('Rin %g: gain %.4f (error %.2f %%), H2 %.3f %%, H3 %.3f %%\n', rin(k), r(k).g, r(k).err, r(k).h2, r(k).h3);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(1, 2.3); ms = 1e3;
plot(ax(1), (r(1).v.t - 1e-3)*ms, 1e3*(-r(1).v.y - 4*sin(2*pi*1000*r(1).v.t)), 'Color', C('red'));
plot(ax(1), (r(2).v.t - 1e-3)*ms, 1e3*(-r(2).v.y - 4*sin(2*pi*1000*r(2).v.t)), 'Color', C('blue'));
xlim(ax(1), [0 3]); ylim(ax(1), [-170 170]); xlabel(ax(1), 'time (ms)'); ylabel(ax(1), 'error: -V_{out} - V_{in} (mV)');
ttl(f, 'Q3.34  Unity-gain inverter, CMOS switch (\pm5 V gates) in series with R_{in}, 4 V pk signal');
legend(ax(1), {'R_{in} = R_f = 1 k\Omega', 'R_{in} = R_f = 100 k\Omega'}, 'Location', 'south', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 1.0, 1e3*yat(r(1).v.t, -r(1).v.y - 4*sin(2*pi*1000*r(1).v.t), 2e-3), sprintf('1 k\\Omega: gain error %.2f %%, H2 %.3f %%, H3 %.3f %%', r(1).err, r(1).h2, r(1).h3), 0.04, -0.25, C('red'));
mark(ax(1), 2.0, 1e3*yat(r(2).v.t, -r(2).v.y - 4*sin(2*pi*1000*r(2).v.t), 3e-3), sprintf('100 k\\Omega: gain error %.3f %%, H3 %.4f %%', r(2).err, r(2).h3), -0.04, 0.25, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_34');
end

% =========================================================================
%  Q3.35  Flying-capacitor voltage inverter built from four switches
% =========================================================================
function q35(cfg)
m = newModel('q3_35_flying_cap_inverter'); dcInit(m);
add(m, 'V5', lib('V'), 'v0', '5'); gw(m, 'V5:R1');
add(m, 'Cf', lib('C'), 'c', '10e-6', 'c_unit', 'F'); add(m, 'Co', lib('C'), 'c', '10e-6', 'c_unit', 'F');
for k = 1:4, add(m, sprintf('S%d', k), lib('SW'), 'R_closed', '5', 'G_open', '1e-9'); end
w(m, 'V5:L1', 'S1:L1'); w(m, 'S1:R2', 'Cf:L1'); w(m, 'Cf:R1', 'S2:L1'); gw(m, 'S2:R2');
w(m, 'Cf:L1', 'S3:L1'); gw(m, 'S3:R2'); w(m, 'Cf:R1', 'S4:L1'); w(m, 'S4:R2', 'Co:L1'); gw(m, 'Co:R1');
T = 1e-4; n = 60; tq = []; ph = [];
for c = 0:n-1, tq = [tq; c*T; c*T + 0.48*T; c*T + 0.5*T; c*T + 0.98*T]; ph = [ph; 1; 1; 0; 0]; end %#ok<AGROW>
tq = [tq; n*T]; ph = [ph; 1];
drive(m, 'p1', 'S1:R1', [tq ph], '1'); drive(m, 'p2', 'S2:R1', [tq ph], '1');
drive(m, 'p3', 'S3:R1', [tq 1 - ph], '1'); drive(m, 'p4', 'S4:R1', [tq 1 - ph], '1');
add(m, 'RL', lib('R'), 'R', '1000'); w(m, 'Co:L1', 'RL:L1'); gw(m, 'RL:R1');
add(m, 'RL2', lib('R'), 'R', '100'); add(m, 'SL', lib('SW'), 'R_closed', '0.01', 'G_open', '1e-9');
w(m, 'Co:L1', 'SL:L1'); w(m, 'SL:R2', 'RL2:L1'); gw(m, 'RL2:R1'); drive(m, 'sl', 'SL:R1', [0 0; 3e-3 0; 3.001e-3 1; 6e-3 1], '1');
vG(m, 'vo', 'Co:L1');
simCfg(m, 6e-3, 'MaxStep', '5e-7');
o = sim(m); v = sig(o, 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z1 = v.t > 2.5e-3 & v.t < 3e-3; z2 = v.t > 5.5e-3; v1 = mean(v.y(z1)); v2 = mean(v.y(z2)); il1 = -v1/1000; il2 = -v2/1000 - v2/100;
rout = abs((v2 - v1)/(il1 - il2)); rp1 = max(v.y(z1)) - min(v.y(z1)); rp2 = max(v.y(z2)) - min(v.y(z2));
fprintf('Vout %.3f V at %.1f mA, %.3f V at %.1f mA; Rout %.1f ohm (theory 4*5 + 1/(fC) = %.1f); ripple %.1f / %.1f mV\n', v1, 1e3*il1, v2, 1e3*il2, rout, 20 + 1/(1e4*10e-6), 1e3*rp1, 1e3*rp2);
[f, ax] = newFig(2, [1.3 1.0]); ms = 1e3;
plot(ax(1), v.t*ms, v.y, 'Color', C('blue'));
xlim(ax(1), [0 6]); ylim(ax(1), [-5.5 0.5]); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q3.35  Flying-capacitor inverter: +5 V in, four 5 \Omega switches at 10 kHz, 10 µF flying and output caps');
mark(ax(1), 2.7, v1, sprintf('%.2f V with 1 k\\Omega (%.1f mA)', v1, 1e3*il1), -0.05, 0.15, C('blue'));
mark(ax(1), 5.7, v2, sprintf('%.2f V with 91 \\Omega (%.0f mA): R_{out} = %.0f \\Omega', v2, 1e3*il2, rout), -0.05, 0.2, C('blue'));
text(ax(1), 3.05, -1.2, '100 \Omega load added at 3 ms', 'FontSize', 8, 'Color', C('gray'));
zz = v.t > 5.6e-3 & v.t < 5.9e-3;
plot(ax(2), (v.t(zz) - 5.6e-3)*ms, 1e3*(v.y(zz) - v2), 'Color', C('blue'));
xlim(ax(2), [0 0.3]); ylabel(ax(2), 'ripple (mV)'); xlabel(ax(2), 'time (ms), heavy load, steady state');
mark(ax(2), 0.15, 0, sprintf('%.0f mV p-p: output cap alone carries the load for half of each cycle', 1e3*rp2), 0.03, 0.3, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_35');
end

% =========================================================================
%  Q3.36  CMOS inverter: transfer curve and shoot-through supply current
% =========================================================================
function q36(cfg)
m = newModel('q3_36_cmos_inverter_dc'); dcInit(m);
add(m, 'VDD', lib('V'), 'v0', '5'); gw(m, 'VDD:R1');
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [0 0; 1 5], 'V'); vG(m, 'vin', 'Vi:L1');
cmosInv(m, 'I1', 0.002, 'Vi:L1', 'VDD:L1'); vG(m, 'vo', 'I1N:R1');
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); vi = sig(o, 'vin'); vo = sig(o, 'vo'); idd = sig(o, 'iddI1'); z = vi.t > 0.005; x = vi.y(z);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
y = vo.y(z); i = idd.y(z); [ipk, j] = max(i); vm = yat(y, x, 2.5);
g = gradient(y, x); vil = x(find(g < -1, 1)); vih = x(find(g < -1, 1, 'last'));
fprintf('switching point %.3f V, peak IDD %.3f mA at Vin %.2f V, VIL %.2f, VIH %.2f, IDD at 0.5 V %.3g A\n', vm, 1e3*ipk, x(j), vil, vih, yat(x, i, 0.5));
[f, ax] = newFig(2, [1.3 1.1]);
plot(ax(1), x, y, 'Color', C('blue')); plot(ax(1), x, x, ':', 'Color', C('gray'), 'LineWidth', 1);
xline(ax(1), vil, '--', 'Color', C('gray')); xline(ax(1), vih, '--', 'Color', C('gray'));
xlim(ax(1), [0 5]); ylim(ax(1), [-0.2 5.4]); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q3.36  CMOS inverter on 5 V (matched n/p, V_{th} \pm1 V, k 1 mA/V^2): transfer curve and supply current');
mark(ax(1), vm, 2.5, sprintf('switches at %.2f V = V_{DD}/2 (matched FETs)', vm), 0.05, 0.25, C('blue'));
text(ax(1), vil - 0.05, 0.6, sprintf('V_{IL} = %.2f V', vil), 'FontSize', 8, 'Color', C('gray'), 'HorizontalAlignment', 'right');
text(ax(1), vih + 0.05, 4.6, sprintf('V_{IH} = %.2f V', vih), 'FontSize', 8, 'Color', C('gray'));
plot(ax(2), x, 1e3*i, 'Color', C('red'));
xlim(ax(2), [0 5]); ylim(ax(2), [-0.1 2.8]); ylabel(ax(2), 'I_{DD} (mA)'); xlabel(ax(2), 'V_{in} (V)');
mark(ax(2), x(j), 1e3*ipk, sprintf('%.2f mA shoot-through: both FETs on', 1e3*ipk), 0.06, -0.1, C('red'));
text(ax(2), 0.1, 0.4, 'zero static current at either logic level', 'FontSize', 8, 'Color', C('dark'));
footer(f, m); exportFig(f, cfg, 'q3_36');
end

% =========================================================================
%  Q3.37  Dynamic power: C*V^2*f for an inverter driving 15 pF at 1 and 10 MHz
% =========================================================================
function q37(cfg)
fr = [1e6 10e6]; res = zeros(2, 3);
for k = 1:2
    m = newModel(sprintf('q3_37_cv2f_%dMHz', fr(k)/1e6)); dcInit(m);
    add(m, 'VDD', lib('V'), 'v0', '5'); gw(m, 'VDD:R1');
    add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2');
    T = 1/fr(k); n = 12; tq = []; vq = [];
    for c = 0:n-1, tq = [tq; c*T; c*T + 1e-9; c*T + T/2; c*T + T/2 + 1e-9]; vq = [vq; 0; 5; 5; 0]; end %#ok<AGROW>
    drive(m, 'vi', 'Vi:R1', [tq vq], 'V');
    cmosInv(m, 'I1', 0.02, 'Vi:L1', 'VDD:L1');
    add(m, 'CL', lib('C'), 'c', '15e-12', 'c_unit', 'F'); w(m, 'I1N:R1', 'CL:L1'); gw(m, 'CL:R1'); vG(m, 'vo', 'I1N:R1');
    simCfg(m, n*T, 'MaxStep', sprintf('%.12g', T/2000));
    o = sim(m); i = sig(o, 'iddI1'); vo = sig(o, 'vo');
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
    z = i.t > 4*T; tt = linspace(4*T, n*T, 200001)'; ii = interp1(i.t, i.y, tt);
    res(k, :) = [mean(ii) 15e-12*25*fr(k) max(ii)];
    if k == 2, r10 = struct('i', i, 'vo', vo, 'T', T); end
    fprintf('%g MHz: Iavg %.1f uA (CVf %.1f uA), P %.2f mW, peak %.1f mA\n', fr(k)/1e6, 1e6*res(k, 1), 1e6*15e-12*5*fr(k), 1e3*5*res(k, 1), 1e3*res(k, 3));
end
[f, ax] = newFig(2, [1.1 1.3]); ns = 1e9; T = r10.T;
plot(ax(1), (r10.vo.t - 6*T)*ns, r10.vo.y, 'Color', C('blue'));
xlim(ax(1), [0 200]); ylim(ax(1), [-0.4 5.6]); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q3.37  CMOS inverter driving 15 pF from 5 V: supply current pulses and P = C V^2 f');
plot(ax(2), (r10.i.t - 6*T)*ns, 1e3*r10.i.y, 'Color', C('red'));
xlim(ax(2), [0 200]); ylim(ax(2), [-2 1.25*1e3*res(2, 3)]); ylabel(ax(2), 'I_{DD} (mA)'); xlabel(ax(2), 'time (ns), 10 MHz');
mark(ax(2), 2, 1e3*res(2, 3)*0.98, sprintf('%.0f mA pulse charges C_L on each rising output edge', 1e3*res(2, 3)), 0.06, -0.15, C('red'));
text(ax(1), 56, 3.0, {sprintf('average I_{DD}: %.0f µA at 1 MHz, %.0f µA at 10 MHz', 1e6*res(1, 1), 1e6*res(2, 1)), ...
    sprintf('load alone C V f = %.0f / %.0f µA', 1e6*15e-12*5e6, 1e6*15e-12*5e7), sprintf('P = %.2f / %.2f mW', 5e3*res(1, 1), 5e3*res(2, 1))}, 'FontSize', 8, 'Color', C('dark'));
footer(f, 'q3_37_cv2f_10MHz'); exportFig(f, cfg, 'q3_37');
end

% =========================================================================
%  Q3.38  Floating CMOS input drifts to mid-supply: supply current and undefined output
% =========================================================================
function q38(cfg)
m = newModel('q3_38_floating_input'); dcInit(m);
add(m, 'VDD', lib('V'), 'v0', '5'); gw(m, 'VDD:R1');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Cin' s], lib('C'), 'c', '100e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['Ru' s], lib('R'), 'R', '1e9'); add(m, ['Rd' s], lib('R'), 'R', '1e9');
    w(m, 'VDD:L1', ['Ru' s ':L1']); w(m, ['Ru' s ':R1'], ['Cin' s ':L1']); w(m, ['Cin' s ':L1'], ['Rd' s ':L1']); gw(m, ['Rd' s ':R1']); gw(m, ['Cin' s ':R1']);
    cmosInv(m, ['I' s], 0.002, ['Cin' s ':L1'], 'VDD:L1'); vG(m, ['vi' s], ['Cin' s ':L1']); vG(m, ['vo' s], ['I' s 'N:R1']);
end
add(m, 'Rpd', lib('R'), 'R', '1e5'); w(m, 'Cinb:L1', 'Rpd:L1'); gw(m, 'Rpd:R1');
set_param([m '/Solver'], 'DoDC', 'off');
simCfg(m, 0.4, 'MaxStep', '1e-3');
o = sim(m); r = struct();
for k = 1:2, r(k).vi = sig(o, ['vi' nm{k}]); r(k).vo = sig(o, ['vo' nm{k}]); r(k).i = sig(o, ['iddI' nm{k}]); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ti = r(1).vi.t(find(r(1).vi.y > 1, 1)); to = r(1).vo.t(find(r(1).vo.y < 4.5 & r(1).vo.t > 1e-3, 1));
fprintf('floating: input reaches 1 V at %.0f ms, output leaves 4.5 V at %.0f ms, final Vin %.2f V, Vout %.2f V, IDD %.2f mA; pulled down: IDD %.3g A\n', ...
    1e3*ti, 1e3*to, r(1).vi.y(end), r(1).vo.y(end), 1e3*r(1).i.y(end), r(2).i.y(end));
[f, ax] = newFig(2, [1.3 1.1]); ms = 1e3;
plot(ax(1), r(1).vi.t*ms, r(1).vi.y, 'Color', C('orange')); plot(ax(1), r(1).vo.t*ms, r(1).vo.y, 'Color', C('red'));
plot(ax(1), r(2).vo.t*ms, r(2).vo.y, '--', 'Color', C('blue'));
xlim(ax(1), [0 400]); ylim(ax(1), [-0.3 5.6]); ylabel(ax(1), 'V (V)');
ttl(f, 'Q3.38  Open CMOS input: leakage charges 100 pF of stray capacitance to mid-supply');
legend(ax(1), {'floating input', 'output (floating input)', 'output with 100 k\Omega pull-down'}, 'Location', 'east', 'Box', 'off');
mark(ax(1), 1e3*to, 4.5, sprintf('output below 4.5 V after %.0f ms', 1e3*to), 0.05, -0.15, C('red'));
plot(ax(2), r(1).i.t*ms, 1e3*r(1).i.y, 'Color', C('red')); plot(ax(2), r(2).i.t*ms, 1e3*r(2).i.y, '--', 'Color', C('blue'));
xlim(ax(2), [0 400]); ylim(ax(2), [-0.1 2.8]); ylabel(ax(2), 'I_{DD} (mA)'); xlabel(ax(2), 'time after power-up (ms)');
mark(ax(2), 380, 1e3*r(1).i.y(end), sprintf('%.2f mA, forever (×100 inputs = a dead battery)', 1e3*r(1).i.y(end)), -0.04, -0.2, C('red'));
mark(ax(2), 380, 1e3*r(2).i.y(end), 'tied input: 0 mA', -0.04, 0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_38');
end

% =========================================================================
%  Q3.39  Ground bounce: 8 outputs switching through 5 nH of shared ground lead
% =========================================================================
function q39(cfg)
m = newModel('q3_39_ground_bounce'); dcInit(m);
add(m, 'VDD', lib('V'), 'v0', '3.3'); gw(m, 'VDD:R1');
add(m, 'Lg', lib('L'), 'l', '5e-9', 'l_unit', 'H', 'r', '0.01', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [0 3.3; 10e-9 3.3; 10.5e-9 0; 30e-9 0; 30.5e-9 3.3; 60e-9 3.3], 'V');
% 8 switching outputs lumped as one inverter of 8x size driving 8 x 30 pF; its source returns through Lg
fet(m, 'BN', 'NMOS', 0.4, 0.7, 'C_iss', '20', 'C_rss', '4'); fet(m, 'BP', 'PMOS', 0.4, -0.7, 'C_iss', '20', 'C_rss', '4');
w(m, 'Vi:L1', 'BN:L1'); w(m, 'Vi:L1', 'BP:L1'); w(m, 'VDD:L1', 'BP:R2'); w(m, 'BP:R1', 'BN:R1'); w(m, 'BN:R2', 'Lg:L1'); gw(m, 'Lg:R1');
add(m, 'CL', lib('C'), 'c', '240e-12', 'c_unit', 'F'); w(m, 'BN:R1', 'CL:L1'); gw(m, 'CL:R1');
% quiet output: n-FET on (gate high relative to chip ground), drives 30 pF + 50 ohm trace to a board-ground receiver
fet(m, 'QN', 'NMOS', 0.05, 0.7, 'C_iss', '5', 'C_rss', '1'); add(m, 'Vq', lib('V'), 'v0', '3.3'); w(m, 'Vq:R1', 'BN:R2'); w(m, 'Vq:L1', 'QN:L1');
w(m, 'QN:R2', 'BN:R2'); add(m, 'Cq', lib('C'), 'c', '30e-12', 'c_unit', 'F'); w(m, 'QN:R1', 'Cq:L1'); gw(m, 'Cq:R1');
add(m, 'Rq', lib('R'), 'R', '10e3'); w(m, 'VDD:L1', 'Rq:L1'); w(m, 'Rq:R1', 'QN:R1');
vG(m, 'vgnd', 'BN:R2'); vG(m, 'vq', 'QN:R1'); vG(m, 'vo', 'BN:R1');
simCfg(m, 60e-9, 'MaxStep', '2e-11');
o = sim(m); vg = sig(o, 'vgnd'); vq = sig(o, 'vq'); vo = sig(o, 'vo');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = vg.t > 30e-9; tz = vg.t(z); [gp, j] = max(vg.y(z)); [gn, jn] = min(vg.y(z)); qp = max(vq.y(vq.t > 30e-9)); [r0, j0] = max(vg.y(vg.t < 30e-9));
fprintf('outputs falling: ground bounce +%.2f V at %.1f ns, %.2f V at %.1f ns; quiet output peak %.2f V; outputs rising: %.2f V\n', gp, 1e9*tz(j), gn, 1e9*tz(jn), qp, r0);
[f, ax] = newFig(2, [1.0 1.4]); ns = 1e9;
plot(ax(1), vo.t*ns, vo.y, 'Color', C('blue'));
xlim(ax(1), [5 55]); ylim(ax(1), [-2.2 4]); ylabel(ax(1), 'switching outputs (V)');
ttl(f, 'Q3.39  8 outputs (8 \times 30 pF) switch through one 5 nH ground pin: a quiet low output bounces');
plot(ax(2), vg.t*ns, vg.y, 'Color', C('red')); plot(ax(2), vq.t*ns, vq.y, 'Color', C('green'));
yline(ax(2), 0.8, '--', 'Color', C('gray')); text(ax(2), 45, 0.9, 'V_{IL(max)} = 0.8 V', 'FontSize', 8, 'Color', C('gray'));
xlim(ax(2), [5 55]); ylim(ax(2), [-2.4 2.4]); ylabel(ax(2), 'V (V)'); xlabel(ax(2), 'time (ns)');
legend(ax(2), {'chip ground (L di/dt across 5 nH)', 'quiet output that should stay at 0 V'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(2), ns*tz(j), gp, sprintf('outputs fall: +%.2f V, quiet output reads %.2f V (> V_{IL})', gp, qp), 0.04, 0.06, C('red'));
mark(ax(2), ns*tz(jn), gn, sprintf('%.2f V ring-back (5 nH with 240 pF)', gn), 0.05, 0.1, C('red'));
mark(ax(2), ns*vg.t(j0), r0, sprintf('outputs rise: %.2f V', r0), 0.03, 0.25, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_39');
end

% =========================================================================
%  Q3.40  Resistive (open-drain) pull-up vs CMOS push-pull output: edges and static current
% =========================================================================
function q40(cfg)
m = newModel('q3_40_pullup_vs_cmos'); dcInit(m);
add(m, 'VDD', lib('V'), 'v0', '3.3'); gw(m, 'VDD:R1');
add(m, 'Vi', lib('CV')); gw(m, 'Vi:R2'); drive(m, 'vi', 'Vi:R1', [0 0; 0.5e-6 0; 0.505e-6 3.3; 2.5e-6 3.3; 2.505e-6 0; 5e-6 0], 'V');
fet(m, 'NA', 'NMOS', 0.02, 0.7, 'C_iss', '10', 'C_rss', '2'); add(m, 'Rp', lib('R'), 'R', '10e3');
iMeas(m, 'ia', 'VDD:L1', 'Rp:L1'); w(m, 'Rp:R1', 'NA:R1'); gw(m, 'NA:R2'); w(m, 'Vi:L1', 'NA:L1');
add(m, 'Ca', lib('C'), 'c', '20e-12', 'c_unit', 'F'); w(m, 'NA:R1', 'Ca:L1'); gw(m, 'Ca:R1'); vG(m, 'va', 'NA:R1');
cmosInv(m, 'IB', 0.02, 'Vi:L1', 'VDD:L1');
add(m, 'Cb', lib('C'), 'c', '20e-12', 'c_unit', 'F'); w(m, 'IBN:R1', 'Cb:L1'); gw(m, 'Cb:R1'); vG(m, 'vb', 'IBN:R1');
simCfg(m, 5e-6, 'MaxStep', '1e-9');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb'); ia = sig(o, 'ia'); ib = sig(o, 'iddIB');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2
    if k == 1, v = va; else, v = vb; end
    j = v.t > 2.5e-6; r(k).tr = 1e9*(v.t(find(j & v.y > 0.9*3.3, 1)) - v.t(find(j & v.y > 0.1*3.3, 1)));
    j = v.t > 0.5e-6 & v.t < 2.5e-6; r(k).tf = 1e9*(v.t(find(j & v.y < 0.1*3.3, 1)) - v.t(find(j & v.y < 0.9*3.3, 1)));
    r(k).vol = mean(v.y(v.t > 2e-6 & v.t < 2.4e-6));
end
ilow = mean(ia.y(ia.t > 2e-6 & ia.t < 2.4e-6)); iblow = mean(ib.y(ib.t > 2e-6 & ib.t < 2.4e-6));
fprintf('pull-up: rise %.0f ns, fall %.1f ns, VOL %.3f V, static %.0f uA; CMOS: rise %.1f ns, fall %.1f ns, static %.3g uA\n', r(1).tr, r(1).tf, r(1).vol, 1e6*ilow, r(2).tr, r(2).tf, 1e6*iblow);
[f, ax] = newFig(1, 2.3); us = 1e6;
plot(ax(1), va.t*us, va.y, 'Color', C('red')); plot(ax(1), vb.t*us, vb.y, 'Color', C('blue'));
xlim(ax(1), [0.3 4.8]); ylim(ax(1), [-0.3 4.2]); xlabel(ax(1), 'time (µs)'); ylabel(ax(1), 'output (V)');
ttl(f, 'Q3.40  n-MOSFET with 10 k\Omega pull-up vs CMOS push-pull output, both driving 20 pF on 3.3 V');
legend(ax(1), {'n-MOS + 10 k\Omega pull-up (open-drain style)', 'CMOS inverter'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 2.5 + 0.5*r(1).tr*1e-3, 0.5*3.3, sprintf('pull-up: rise %.0f ns (2.2 RC = 440 ns)', r(1).tr), 0.08, -0.05, C('red'));
mark(ax(1), 2.51, 3.3, sprintf('CMOS: rise %.1f ns', r(2).tr), -0.03, -0.2, C('blue'));
mark(ax(1), 1.5, r(1).vol, sprintf('low: %.0f mV, %.0f µA flows through the pull-up', 1e3*r(1).vol, 1e6*ilow), -0.1, 0.35, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_40');
end

% =========================================================================
%  Q3.41  Gate charge curve: constant 1 mA into the gate, Miller plateau
% =========================================================================
function q41(cfg)
m = newModel('q3_41_gate_charge'); dcInit(m);
add(m, 'V24', lib('V'), 'v0', '24'); gw(m, 'V24:R1');
add(m, 'RL', lib('R'), 'R', '4.8'); w(m, 'V24:L1', 'RL:L1');
pwrFet(m, 'Q', 'NMOS', '0.02', '3'); w(m, 'RL:R1', 'Q:R1'); gw(m, 'Q:R2');
add(m, 'Ig', lib('CI')); w(m, 'Ig:L1', 'Q:L1'); gw(m, 'Ig:R2'); drive(m, 'ig', 'Ig:R1', [0 0; 1e-6 0; 1.001e-6 1e-3; 40e-6 1e-3], 'A');
add(m, 'Rgl', lib('R'), 'R', '1e9'); w(m, 'Q:L1', 'Rgl:L1'); gw(m, 'Rgl:R1');
vG(m, 'vgs', 'Q:L1'); vG(m, 'vds', 'Q:R1');
simCfg(m, 40e-6, 'MaxStep', '2e-8');
o = sim(m); vg = sig(o, 'vgs'); vd = sig(o, 'vds');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
q = max(vg.t - 1e-6, 0)*1e-3*1e9; qd = interp1(vg.t, q, vd.t);
j1 = find(vd.y < 23.5 & vd.t > 1e-6, 1); j2 = find(vd.y < 0.5 & vd.t > 1e-6, 1);
qgs = interp1(vd.t, qd, vd.t(j1)); qgd = interp1(vd.t, qd, vd.t(j2)) - qgs; vpl = interp1(vg.t, vg.y, vd.t(j1));
q10 = interp1(vg.y(vg.t > vd.t(j2)), q(vg.t > vd.t(j2)), 10);
fprintf('plateau %.2f V, Qgs %.1f nC, Qgd %.1f nC, Qg(10 V) %.1f nC\n', vpl, qgs, qgd, q10);
[f, ax] = newFig(2, [1.3 1.0]);
plot(ax(1), q, vg.y, 'Color', C('blue')); xlim(ax(1), [0 32]); ylim(ax(1), [0 12]); ylabel(ax(1), 'V_{GS} (V)');
ttl(f, 'Q3.41  Gate charge of a power MOSFET switching 5 A at 24 V, gate driven with 1 mA');
mark(ax(1), qgs, vpl, sprintf('Q_{GS} = %.1f nC: plateau at %.2f V', qgs, vpl), 0.03, 0.3, C('blue'));
mark(ax(1), qgs + qgd, yat(q, vg.y, qgs + qgd), sprintf('end of plateau: Q_{GD} = %.1f nC', qgd), 0.05, -0.25, C('blue'));
mark(ax(1), q10, 10, sprintf('Q_G(10 V) = %.1f nC', q10), -0.05, -0.12, C('blue'));
plot(ax(2), qd, vd.y, 'Color', C('red')); xlim(ax(2), [0 32]); ylim(ax(2), [-1 27]); ylabel(ax(2), 'V_{DS} (V)'); xlabel(ax(2), 'gate charge Q_G (nC) = 1 mA \times t');
mark(ax(2), qgs + qgd/2, 12, 'drain falls 24 V \rightarrow 0 while V_{GS} is stuck on the plateau', 0.06, 0.2, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_41');
end

% =========================================================================
%  Q3.42  Switching loss: weak (150 Ohm) vs strong (2.2 Ohm) gate drive, 5 A clamped inductive load
% =========================================================================
function q42(cfg)
m = newModel('q3_42_switching_loss'); dcInit(m);
add(m, 'V24', lib('V'), 'v0', '24'); gw(m, 'V24:R1');
nm = {'a', 'b'}; rg = {'150', '2.2'};
add(m, 'Dr', lib('CV')); gw(m, 'Dr:R2'); drive(m, 'dr', 'Dr:R1', [0 0; 0.2e-6 0; 0.201e-6 10; 2.2e-6 10; 2.201e-6 0; 5e-6 0], 'V');
for k = 1:2
    s = nm{k};
    pwrFet(m, ['Q' s], 'NMOS', '0.02', '3');
    add(m, ['IL' s], lib('CI')); w(m, ['IL' s ':L1'], ['Q' s ':R1']); w(m, ['IL' s ':R2'], 'V24:L1'); drive(m, ['il' s], ['IL' s ':R1'], [0 5; 5e-6 5], 'A');
    add(m, ['D' s], lib('D'), 'Vf', '0.7', 'Ron', '0.01', 'Goff', '1e-9'); w(m, ['Q' s ':R1'], ['D' s ':L1']); w(m, ['D' s ':R1'], 'V24:L1');
    add(m, ['Rg' s], lib('R'), 'R', rg{k}); w(m, 'Dr:L1', ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['Q' s ':L1']);
    add(m, ['Gs' s], lib('GND')); iMeas(m, ['id' s], ['Q' s ':R2'], ['Gs' s ':L1']);
    vG(m, ['vd' s], ['Q' s ':R1']);
end
simCfg(m, 5e-6, 'MaxStep', '2e-10');
o = sim(m); r = struct();
for k = 1:2
    vd = sig(o, ['vd' nm{k}]); id = sig(o, ['id' nm{k}]); tt = linspace(0, 5e-6, 500001)';
    p = interp1(vd.t, vd.y, tt).*interp1(id.t, id.y, tt);
    r(k).eon = 1e6*trapz(tt(tt < 2.2e-6), p(tt < 2.2e-6)); r(k).eoff = 1e6*trapz(tt(tt >= 2.2e-6), p(tt >= 2.2e-6));
    r(k).pon = 1e6*mean(p(tt > 1.5e-6 & tt < 2.1e-6))*0 + 1e3*mean(p(tt > 1.5e-6 & tt < 2.1e-6));
    r(k).vd = vd; r(k).p = p; r(k).tt = tt;
    r(k).psw = (r(k).eon + r(k).eoff)*1e-6*100e3;
    fprintf('Rg %s: Eon %.2f uJ, Eoff %.2f uJ, switching loss at 100 kHz %.2f W, conduction %.0f mW\n', rg{k}, r(k).eon, r(k).eoff, r(k).psw, r(k).pon);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.2 1.2]); us = 1e6; cols = {C('red'), C('blue')};
for k = 1:2, plot(ax(1), r(k).vd.t*us, r(k).vd.y, 'Color', cols{k}); end
xlim(ax(1), [0 4]); ylim(ax(1), [-2 30]); ylabel(ax(1), 'V_{DS} (V)');
ttl(f, 'Q3.42  Hard switching 5 A (clamped inductive load) at 24 V: weak vs strong gate drive');
legend(ax(1), {'R_G = 150 \Omega (GPIO-class drive, ~60 mA)', 'R_G = 2.2 \Omega (gate driver IC, ~4 A)'}, 'Location', 'east', 'Box', 'off');
for k = 1:2, plot(ax(2), r(k).tt*us, r(k).p, 'Color', cols{k}); end
xlim(ax(2), [0 4]); ylim(ax(2), [-5 140]); ylabel(ax(2), 'MOSFET power (W)'); xlabel(ax(2), 'time (µs)');
[~, j] = max(r(1).p(r(1).tt < 2.2e-6)); mark(ax(2), r(1).tt(j)*us, r(1).p(j), sprintf('150 \\Omega: E_{on} %.1f µJ, E_{off} %.1f µJ \\rightarrow %.1f W at 100 kHz', r(1).eon, r(1).eoff, r(1).psw), 0.05, -0.05, cols{1});
mark(ax(2), 2.25, 60, sprintf('2.2 \\Omega: E_{on} %.2f µJ, E_{off} \\approx 0 \\rightarrow %.2f W', r(2).eon, r(2).psw), 0.08, 0.15, cols{2});
footer(f, m); exportFig(f, cfg, 'q3_42');
end

% =========================================================================
%  Q3.43  Gate ringing: 20 nH gate-loop inductance with 0.5 Ohm vs 10 Ohm gate resistor
% =========================================================================
function q43(cfg)
m = newModel('q3_43_gate_ringing'); dcInit(m);
add(m, 'V24', lib('V'), 'v0', '24'); gw(m, 'V24:R1');
add(m, 'Dr', lib('CV')); gw(m, 'Dr:R2'); drive(m, 'dr', 'Dr:R1', [0 0; 50e-9 0; 52e-9 12; 400e-9 12; 402e-9 0; 800e-9 0], 'V');
nm = {'a', 'b'}; rg = {'0.5', '10'};
for k = 1:2
    s = nm{k};
    pwrFet(m, ['Q' s], 'NMOS', '0.02', '3'); gw(m, ['Q' s ':R2']);
    add(m, ['RL' s], lib('R'), 'R', '4.8'); w(m, 'V24:L1', ['RL' s ':L1']); w(m, ['RL' s ':R1'], ['Q' s ':R1']);
    add(m, ['Rg' s], lib('R'), 'R', rg{k}); add(m, ['Lg' s], lib('L'), 'l', '20e-9', 'l_unit', 'H', 'r', '0', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
    w(m, 'Dr:L1', ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['Lg' s ':L1']); w(m, ['Lg' s ':R1'], ['Q' s ':L1']);
    vG(m, ['vg' s], ['Q' s ':L1']); vG(m, ['vd' s], ['Q' s ':R1']);
end
simCfg(m, 800e-9, 'MaxStep', '1e-10');
o = sim(m); r = struct();
for k = 1:2
    r(k).vg = sig(o, ['vg' nm{k}]); r(k).vd = sig(o, ['vd' nm{k}]); r(k).pk = max(r(k).vg.y); r(k).mn = min(r(k).vg.y);
    fprintf('Rg %s: VGS peak %.2f V, min %.2f V\n', rg{k}, r(k).pk, r(k).mn);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(1, 2.3); ns = 1e9; cols = {C('red'), C('blue')};
for k = 1:2, plot(ax(1), r(k).vg.t*ns, r(k).vg.y, 'Color', cols{k}); end
yline(ax(1), 20, '--', 'Color', C('gray')); text(ax(1), 240, 21.2, 'V_{GS(max)} = \pm20 V', 'FontSize', 8, 'Color', C('gray'));
xlim(ax(1), [0 750]); ylim(ax(1), [-10 25]); xlabel(ax(1), 'time (ns)'); ylabel(ax(1), 'V_{GS} at the die (V)');
ttl(f, 'Q3.43  12 V gate drive through 20 nH of gate-loop inductance into C_{iss} 2 nF: 0.5 \Omega vs 10 \Omega');
legend(ax(1), {'R_G = 0.5 \Omega (\zeta = 0.08)', 'R_G = 10 \Omega (\zeta = 1.6)'}, 'Location', 'northeast', 'Box', 'off');
[~, j] = max(r(1).vg.y); mark(ax(1), r(1).vg.t(j)*ns, r(1).pk, sprintf('%.1f V overshoot (rings at 25 MHz)', r(1).pk), 0.04, 0.02, cols{1});
[~, j] = min(r(1).vg.y); mark(ax(1), r(1).vg.t(j)*ns, r(1).mn, sprintf('%.1f V at turn-off', r(1).mn), 0.04, 0.05, cols{1});
mark(ax(1), 300, 12, sprintf('10 \\Omega: clean, peak %.1f V', r(2).pk), 0.02, -0.2, cols{2});
footer(f, m); exportFig(f, cfg, 'q3_43');
end

% =========================================================================
%  Q3.44  dV/dt-induced turn-on of an OFF low-side MOSFET in a half-bridge
% =========================================================================
function q44(cfg)
m = newModel('q3_44_dvdt_turn_on'); dcInit(m);
add(m, 'Vsw', lib('CV')); gw(m, 'Vsw:R2'); drive(m, 'vsw', 'Vsw:R1', [0 0; 100e-9 0; 150e-9 48; 600e-9 48], 'V');
nm = {'a', 'b', 'c'}; rg = {'2', '1000', '2'};
for k = 1:3
    s = nm{k};
    pwrFet(m, ['Q' s], 'NMOS', '0.02', '3'); gw(m, ['Q' s ':R2']);
    add(m, ['Rs' s], lib('R'), 'R', '0.2'); iMeas(m, ['i' s], 'Vsw:L1', ['Rs' s ':L1']); w(m, ['Rs' s ':R1'], ['Q' s ':R1']);
    add(m, ['Rg' s], lib('R'), 'R', rg{k}); w(m, ['Rg' s ':R1'], ['Q' s ':L1']);
    vG(m, ['vg' s], ['Q' s ':L1']);
end
gw(m, 'Rga:L1'); gw(m, 'Rgb:L1');
add(m, 'Vn', lib('V'), 'v0', '5'); gw(m, 'Vn:L1'); w(m, 'Rgc:L1', 'Vn:R1');
simCfg(m, 600e-9, 'MaxStep', '2e-10');
o = sim(m); r = struct();
for k = 1:3
    r(k).vg = sig(o, ['vg' nm{k}]); r(k).i = sig(o, ['i' nm{k}]); r(k).pk = max(r(k).vg.y);
    z = r(k).i.t > 100e-9; tt = r(k).i.t(z); r(k).q = trapz(tt, r(k).i.y(z)); r(k).ipk = max(r(k).i.y);
    fprintf('case %d: VGS peak %.2f V, peak current %.2f A, charge %.1f nC\n', k, r(k).pk, r(k).ipk, 1e9*r(k).q);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.2 1.2]); ns = 1e9; cols = {C('blue'), C('red'), C('green')};
for k = 1:3, plot(ax(1), r(k).vg.t*ns, r(k).vg.y, 'Color', cols{k}); end
yline(ax(1), 3, '--', 'Color', C('gray')); text(ax(1), 250, 2.3, 'V_{th} = 3 V', 'FontSize', 8, 'Color', C('gray'));
xlim(ax(1), [50 450]); ylim(ax(1), [-6.5 12]); ylabel(ax(1), 'V_{GS} of the OFF FET (V)');
ttl(f, 'Q3.44  Half-bridge: the switch node jumps 0 \rightarrow 48 V in 50 ns across the OFF low-side MOSFET');
legend(ax(1), {'held off by the driver, 2 \Omega', 'driver unpowered, only a 1 k\Omega pull-down', 'held at -5 V, 2 \Omega'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), ns*r(2).vg.t(find(r(2).vg.y == r(2).pk, 1)), r(2).pk, sprintf('%.1f V: Miller current through 1 k\\Omega turns it on', r(2).pk), 0.04, 0.0, cols{2});
mark(ax(1), ns*r(1).vg.t(find(r(1).vg.y == r(1).pk, 1)), r(1).pk, sprintf('%.2f V', r(1).pk), -0.06, 0.12, cols{1});
for k = 1:3, plot(ax(2), r(k).i.t*ns, r(k).i.y, 'Color', cols{k}); end
xlim(ax(2), [50 450]); ylim(ax(2), [-1 max(r(2).ipk*1.2, 3)]); ylabel(ax(2), 'current from the switch node (A)'); xlabel(ax(2), 'time (ns)');
mark(ax(2), ns*r(2).i.t(find(r(2).i.y == r(2).ipk, 1)), r(2).ipk, sprintf('shoot-through %.1f A peak (%.0f nC)', r(2).ipk, 1e9*r(2).q), 0.05, -0.1, cols{2});
mark(ax(2), 125, r(1).ipk, sprintf('C_{oss} charging only: %.1f A', r(1).ipk), -0.04, 0.25, cols{1});
footer(f, m); exportFig(f, cfg, 'q3_44');
end

% =========================================================================
%  Q3.45  Reverse-battery protection: series Schottky vs p-MOSFET (body diode + channel)
% =========================================================================
function q45(cfg)
m = newModel('q3_45_reverse_battery'); dcInit(m);
add(m, 'Vb', lib('CV')); gw(m, 'Vb:R2'); drive(m, 'vb', 'Vb:R1', [0 -12; 1 12], 'V'); vG(m, 'vb', 'Vb:L1');
add(m, 'D', lib('D'), 'Vf', '0.4', 'Ron', '0.012', 'Goff', '1e-6'); add(m, 'RLa', lib('R'), 'R', '2.4');
iMeas(m, 'ia', 'Vb:L1', 'D:L1'); w(m, 'D:R1', 'RLa:L1'); gw(m, 'RLa:R1'); vMeas(m, 'vda', 'D:L1', 'D:R1');
add(m, 'P', ee('PMOS'), 'parameterization', 'ee.enum.mosfet.parameterization.datasheet', 'Rds', '0.01', 'Id', '-10', 'Vgs', '-10', 'Vth', '-2', ...
    'RD', '0.001', 'C_iss', '2000', 'C_rss', '200', 'Di_param', 'ee.enum.mosfet.diodeParam.exponential');
add(m, 'RLb', lib('R'), 'R', '2.4'); add(m, 'Rg', lib('R'), 'R', '10e3');
iMeas(m, 'ib', 'Vb:L1', 'P:R2'); w(m, 'P:R1', 'RLb:L1'); gw(m, 'RLb:R1'); w(m, 'P:L1', 'Rg:L1'); gw(m, 'Rg:R1');
vMeas(m, 'vdb', 'P:R2', 'P:R1');
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vb'); z = v.t > 0.005; x = v.y(z);
ia = sig(o, 'ia'); ib = sig(o, 'ib'); da = sig(o, 'vda'); db = sig(o, 'vdb');
ia = ia.y(z); ib = ib.y(z); pa = ia.*da.y(z); pb = ib.*db.y(z);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('+12 V: Schottky I %.2f A, drop %.3f V, P %.2f W; PMOS I %.2f A, drop %.3f V, P %.3f W; -12 V: Schottky I %.2g A, PMOS I %.2g A\n', ...
    yat(x, ia, 11.99), yat(x, da.y(z), 11.99), yat(x, pa, 11.99), yat(x, ib, 11.99), yat(x, db.y(z), 11.99), yat(x, pb, 11.99), yat(x, ia, -11.5), yat(x, ib, -11.5));
[f, ax] = newFig(2, [1.2 1.2]);
plot(ax(1), x, ia, 'Color', C('red')); plot(ax(1), x, ib, 'Color', C('blue'));
xlim(ax(1), [-12 12]); ylim(ax(1), [-0.5 6]); ylabel(ax(1), 'load current (A)');
ttl(f, 'Q3.45  Reverse-battery protection for a 5 A, 2.4 \Omega load: Schottky diode vs p-MOSFET in the supply line');
legend(ax(1), {'series Schottky (0.4 V)', 'p-MOSFET, gate to GND (10 m\Omega)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), -8, 0, 'battery reversed: both block, 0 A', 0.02, 0.3, C('dark'));
mark(ax(1), 12, yat(x, ib, 11.99), sprintf('%.2f A', yat(x, ib, 11.99)), -0.04, -0.12, C('blue'));
mark(ax(1), 12, yat(x, ia, 11.99), sprintf('%.2f A', yat(x, ia, 11.99)), -0.04, -0.28, C('red'));
plot(ax(2), x, pa, 'Color', C('red')); plot(ax(2), x, pb, 'Color', C('blue'));
xlim(ax(2), [-12 12]); ylim(ax(2), [-0.1 2.8]); ylabel(ax(2), 'loss in the protection (W)'); xlabel(ax(2), 'battery voltage (V)');
mark(ax(2), 12, yat(x, pa, 11.99), sprintf('Schottky: %.2f W (%.2f V drop)', yat(x, pa, 11.99), yat(x, da.y(z), 11.99)), -0.04, -0.15, C('red'));
mark(ax(2), 12, yat(x, pb, 11.99), sprintf('p-MOSFET: %.2f W (%.0f mV)', yat(x, pb, 11.99), 1e3*yat(x, db.y(z), 11.99)), -0.04, 0.25, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_45');
end

% =========================================================================
%  Q3.46  Half-bridge dead time: body-diode conduction vs shoot-through
% =========================================================================
function q46(cfg)
T = 2e-6; cases = [100e-9 -20e-9]; nm = {'dead', 'overlap'}; r = struct();
for k = 1:2
    m = newModel(sprintf('q3_46_halfbridge_%s', nm{k})); dcInit(m);
    add(m, 'V24', lib('V'), 'v0', '24'); gw(m, 'V24:R1');
    for s = {'H', 'L'}
        add(m, ['Q' s{1}], ee('NMOS'), 'parameterization', 'ee.enum.mosfet.parameterization.datasheet', 'Rds', '0.02', 'Id', '20', ...
            'Vgs', '10', 'Vth', '3', 'RD', '0.001', 'C_iss', '2000', 'C_rss', '200', 'Di_param', 'ee.enum.mosfet.diodeParam.exponential');
    end
    iMeas(m, 'ibus', 'V24:L1', 'QH:R1'); w(m, 'QH:R2', 'QL:R1'); gw(m, 'QL:R2');
    add(m, 'IL', lib('CI')); gw(m, 'IL:L1'); w(m, 'IL:R2', 'QL:R1'); drive(m, 'il', 'IL:R1', [0 5; 10e-6 5], 'A');
    dt = cases(k); tq = []; gh = []; gl = [];
    for c = 0:2
        t0 = c*T;
        tq = [tq; t0; t0 + 0.5*T - dt/2; t0 + T - dt/2]; %#ok<AGROW>
    end
    tt = (0:1e-9:3*T)'; ph = mod(tt, T);
    gh = 12*(ph >= dt/2 & ph < 0.5*T - dt/2); gl = 12*(ph >= 0.5*T + dt/2 & ph < T - dt/2);
    if dt < 0, gh = 12*(ph < 0.5*T - dt/2 | ph >= T + dt/2); gl = 12*(ph >= 0.5*T + dt/2 & ph < T - dt/2); end
    add(m, 'GH', lib('CV')); w(m, 'GH:L1', 'QH:L1'); w(m, 'GH:R2', 'QH:R2'); drive(m, 'gh', 'GH:R1', [tt gh], 'V');
    add(m, 'GL', lib('CV')); w(m, 'GL:L1', 'QL:L1'); gw(m, 'GL:R2'); drive(m, 'gl', 'GL:R1', [tt gl], 'V');
    vG(m, 'vsw', 'QL:R1');
    simCfg(m, 3*T, 'MaxStep', '1e-9');
    o = sim(m); r(k).v = sig(o, 'vsw'); r(k).i = sig(o, 'ibus');
    save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
    z = r(k).v.t > T; r(k).vmin = min(r(k).v.y(z)); r(k).ipk = max(r(k).i.y(z));
    tq2 = linspace(T, 3*T, 400001)'; r(k).pin = mean(24*interp1(r(k).i.t, r(k).i.y, tq2));
    fprintf('%s: Vsw min %.2f V, bus current peak %.1f A, average input power %.2f W\n', nm{k}, r(k).vmin, r(k).ipk, r(k).pin);
end
pd = 0.9*5*2*100e-9/T; fprintf('dead-time diode loss estimate %.2f W\n', pd);
[f, ax] = newFig(2, [1.2 1.2]); ns = 1e9;
plot(ax(1), (r(1).v.t - T)*ns, r(1).v.y, 'Color', C('blue')); plot(ax(1), (r(2).v.t - T)*ns, r(2).v.y, 'Color', C('red'));
xlim(ax(1), [850 1250]); ylim(ax(1), [-3 28]); ylabel(ax(1), 'switch node (V)');
ttl(f, 'Q3.46  24 V half-bridge, 5 A load out of the switch node: 100 ns dead time vs 20 ns overlap');
legend(ax(1), {'100 ns dead time', '20 ns overlap (both on)'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 1000, yat(r(1).v.t, r(1).v.y, T + 1000e-9), sprintf('dead time: low-side body diode carries 5 A, V_{SW} = %.2f V', r(1).vmin), 0.03, 0.35, C('blue'));
plot(ax(2), (r(1).i.t - T)*ns, r(1).i.y, 'Color', C('blue')); plot(ax(2), (r(2).i.t - T)*ns, r(2).i.y, 'Color', C('red'));
xlim(ax(2), [850 1250]); ylabel(ax(2), 'current from the 24 V bus (A)'); xlabel(ax(2), 'time (ns)');
[~, j] = max(r(2).i.y.*(r(2).i.t > T)); mark(ax(2), (r(2).i.t(j) - T)*ns, r(2).ipk, sprintf('overlap: %.0f A shoot-through spike', r(2).ipk), 0.05, -0.12, C('red'));
footer(f, 'q3_46_halfbridge_dead'); exportFig(f, cfg, 'q3_46');
end

% =========================================================================
%  Q3.47  High-side p-MOSFET load switch into 470 uF: inrush and rail droop
% =========================================================================
function q47(cfg)
m = newModel('q3_47_load_switch_inrush'); dcInit(m);
add(m, 'V12', lib('V'), 'v0', '12'); gw(m, 'V12:R1');
add(m, 'Rsrc', lib('R'), 'R', '0.2'); w(m, 'V12:L1', 'Rsrc:L1'); vG(m, 'vrail', 'Rsrc:R1');
add(m, 'G', lib('CV')); gw(m, 'G:R2'); drive(m, 'g', 'G:R1', [0 12; 1e-3 12; 1.001e-3 0; 30e-3 0], 'V');
nm = {'a', 'b'}; rg = {'100', '100e3'};
for k = 1:2
    s = nm{k};
    add(m, ['P' s], ee('PMOS'), 'parameterization', 'ee.enum.mosfet.parameterization.datasheet', 'Rds', '0.02', 'Id', '-10', 'Vgs', '-10', 'Vth', '-2', ...
        'RD', '0.001', 'C_iss', '2000', 'C_rss', '200');
    iMeas(m, ['i' s], 'Rsrc:R1', ['P' s ':R1']);
    add(m, ['Co' s], lib('C'), 'c', '470e-6', 'c_unit', 'F', 'r', '0.02', 'r_unit', 'Ohm'); add(m, ['RL' s], lib('R'), 'R', '24');
    w(m, ['P' s ':R2'], ['Co' s ':L1']); gw(m, ['Co' s ':R1']); w(m, ['P' s ':R2'], ['RL' s ':L1']); gw(m, ['RL' s ':R1']);
    add(m, ['Rg' s], lib('R'), 'R', rg{k}); w(m, 'G:L1', ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['P' s ':L1']);
    vG(m, ['vo' s], ['P' s ':R2']);
end
add(m, 'Cgd', lib('C'), 'c', '47e-9', 'c_unit', 'F'); w(m, 'Pb:L1', 'Cgd:L1'); w(m, 'Cgd:R1', 'Pb:R2');
simCfg(m, 30e-3, 'MaxStep', '2e-7');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
vr = sig(o, 'vrail'); r = struct();
for k = 1:2
    r(k).i = sig(o, ['i' nm{k}]); r(k).vo = sig(o, ['vo' nm{k}]); r(k).ipk = max(r(k).i.y);
    j = r(k).vo.t > 1e-3; r(k).t90 = r(k).vo.t(find(j & r(k).vo.y > 0.9*11.9, 1)) - 1e-3;
end
fprintf('fast: inrush peak %.1f A, output at 90%% after %.3f ms; slew-controlled: %.2f A, %.2f ms\n', r(1).ipk, 1e3*r(1).t90, r(2).ipk, 1e3*r(2).t90);
% the rail droop applies to the switch that is operated alone: rerun quickly with only one switch connected is not needed:
% both see the same 0.2 ohm source, so report the droop expected for each from the inrush peak
fprintf('rail droop (0.2 ohm source): fast %.1f V, slow %.2f V; measured rail min %.2f V\n', 0.2*r(1).ipk, 0.2*r(2).ipk, min(vr.y));
[f, ax] = newFig(2, [1.2 1.2]); ms = 1e3;
plot(ax(1), (r(1).i.t - 1e-3)*ms, r(1).i.y, 'Color', C('red')); plot(ax(1), (r(2).i.t - 1e-3)*ms, r(2).i.y, 'Color', C('blue'));
set(ax(1), 'YScale', 'log'); xlim(ax(1), [-0.5 15]); ylim(ax(1), [0.05 100]); ylabel(ax(1), 'switch current (A)');
ttl(f, 'Q3.47  p-MOSFET switching 12 V onto 470 µF + 24 \Omega: fast vs slew-controlled gate');
legend(ax(1), {'gate pulled down through 100 \Omega', '100 k\Omega + 47 nF gate-drain capacitor (slew control)'}, 'Location', 'northeast', 'Box', 'off');
text(ax(1), 0.3, r(1).ipk*0.7, sprintf('%.0f A inrush spike', r(1).ipk), 'FontSize', 8, 'Color', C('red'));
text(ax(1), 4, r(2).ipk*1.6, sprintf('%.2f A: C·dV/dt with a controlled ramp', r(2).ipk), 'FontSize', 8, 'Color', C('blue'));
plot(ax(2), (r(1).vo.t - 1e-3)*ms, r(1).vo.y, 'Color', C('red')); plot(ax(2), (r(2).vo.t - 1e-3)*ms, r(2).vo.y, 'Color', C('blue'));
xlim(ax(2), [-0.5 15]); ylim(ax(2), [-0.5 13]); ylabel(ax(2), 'switched rail (V)'); xlabel(ax(2), 'time after the enable (ms)');
mark(ax(2), 1e3*r(2).t90, 0.9*11.9, sprintf('ramp: 90 %% after %.1f ms', 1e3*r(2).t90), 0.04, -0.3, C('blue'));
mark(ax(2), 1e3*r(1).t90, 0.9*11.9, sprintf('fast: %.2f ms', 1e3*r(1).t90), 0.04, -0.12, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_47');
end

% =========================================================================
%  Q3.48  Saturated npn BJT vs MOSFET as a 2 A switch from 5 V logic
% =========================================================================
function q48(cfg)
m = newModel('q3_48_bjt_vs_mosfet'); dcInit(m);
add(m, 'V12', lib('V'), 'v0', '12'); gw(m, 'V12:R1'); add(m, 'V5', lib('V'), 'v0', '5'); gw(m, 'V5:R1');
add(m, 'RLa', lib('R'), 'R', '6'); add(m, 'RLb', lib('R'), 'R', '6');
add(m, 'B', ee('NPN')); add(m, 'Rb', lib('R'), 'R', '43');
iMeas(m, 'ib', 'V5:L1', 'Rb:L1'); w(m, 'Rb:R1', 'B:L1'); w(m, 'V12:L1', 'RLa:L1'); gw(m, 'B:R2');
fet(m, 'M', 'NMOS', 0, 0, 'parameterization', 'ee.enum.mosfet.parameterization.datasheet', 'Rds', '0.05', 'Id', '5', 'Vgs', '4.5', 'Vth', '1.5', 'RD', '0.001', 'C_iss', '1000', 'C_rss', '100');
w(m, 'V5:L1', 'M:L1'); w(m, 'V12:L1', 'RLb:L1'); gw(m, 'M:R2');
iMeas(m, 'ica', 'RLa:R1', 'B:R1'); iMeas(m, 'icb', 'RLb:R1', 'M:R1');
vG(m, 'vce', 'B:R1'); vG(m, 'vds', 'M:R1'); vG(m, 'vbe', 'B:L1');
simCfg(m, 1e-3, 'MaxStep', '1e-5');
o = sim(m); ib = sig(o, 'ib'); ic = sig(o, 'ica'); id = sig(o, 'icb'); vce = sig(o, 'vce'); vds = sig(o, 'vds'); vbe = sig(o, 'vbe');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
IB = ib.y(end); IC = ic.y(end); ID = id.y(end); VCE = vce.y(end); VDS = vds.y(end); VBE = vbe.y(end);
pb = IC*VCE + IB*VBE; pbd = IB*5; pm = ID*VDS;
fprintf('BJT: Ic %.3f A, Ib %.1f mA (forced beta %.0f), Vce(sat) %.3f V, Vbe %.2f V, P_device %.2f W, base-drive power from 5 V %.2f W; MOSFET: Id %.3f A, Vds %.3f V, P %.3f W, gate power 0\n', ...
    IC, 1e3*IB, IC/IB, VCE, VBE, pb, pbd, ID, VDS, pm);
[f, ax] = newFig(1, 2.2);
b = bar(ax(1), [1 2], [IC*VCE IB*VBE pbd - IB*VBE; pm 0 0], 0.5, 'stacked', 'EdgeColor', 'none');
b(1).FaceColor = C('red'); b(2).FaceColor = C('orange'); b(3).FaceColor = C('gray');
ax(1).XTick = [1 2]; ax(1).XTickLabel = {'npn BJT, I_B = 100 mA', 'logic-level MOSFET, 50 m\Omega'}; ylabel(ax(1), 'power (W)'); ylim(ax(1), [0 1.3]); xlim(ax(1), [0.4 2.6]);
ttl(f, 'Q3.48  Switching 2 A (12 V, 6 \Omega) from 5 V logic: saturated npn BJT vs MOSFET');
legend(ax(1), {'switch I \times V drop', 'base-emitter I_B V_{BE}', 'lost in the base resistor'}, 'Location', 'northeast', 'Box', 'off');
text(ax(1), 1, IC*VCE + IB*5 + 0.06, sprintf('V_{CE(sat)} = %.2f V, I_B = %.0f mA: %.2f W total', VCE, 1e3*IB, IC*VCE + pbd), 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('dark'));
text(ax(1), 2, pm + 0.06, sprintf('V_{DS} = %.0f mV, no gate current: %.2f W', 1e3*VDS, pm), 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', C('dark'));
footer(f, m); exportFig(f, cfg, 'q3_48');
end

% =========================================================================
%  Q3.49  Drain ringing at turn-off (20 nH loop + 500 pF Coss) and an RC snubber
% =========================================================================
function q49(cfg)
m = newModel('q3_49_snubber'); dcInit(m);
add(m, 'V24', lib('V'), 'v0', '24'); gw(m, 'V24:R1');
add(m, 'G', lib('CV')); gw(m, 'G:R2'); drive(m, 'g', 'G:R1', [0 12; 100e-9 12; 102e-9 0; 600e-9 0], 'V');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    fet(m, ['Q' s], 'NMOS', 20, 3, 'C_iss', '2000', 'C_rss', '50'); gw(m, ['Q' s ':R2']);
    add(m, ['Rg' s], lib('R'), 'R', '1'); w(m, 'G:L1', ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['Q' s ':L1']);
    add(m, ['RL' s], lib('R'), 'R', '4.8'); add(m, ['L' s], lib('L'), 'l', '20e-9', 'l_unit', 'H', 'r', '0.01');
    add(m, ['Co' s], lib('C'), 'c', '500e-12', 'c_unit', 'F');
    w(m, 'V24:L1', ['RL' s ':L1']); w(m, ['RL' s ':R1'], ['L' s ':L1']); w(m, ['L' s ':R1'], ['Q' s ':R1']);
    w(m, ['Q' s ':R1'], ['Co' s ':L1']); gw(m, ['Co' s ':R1']); vG(m, ['vd' s], ['Q' s ':R1']);
end
add(m, 'Rsn', lib('R'), 'R', '6.8'); add(m, 'Csn', lib('C'), 'c', '2.2e-9', 'c_unit', 'F');
w(m, 'Qb:R1', 'Rsn:L1'); w(m, 'Rsn:R1', 'Csn:L1'); gw(m, 'Csn:R1');
simCfg(m, 600e-9, 'MaxStep', '1e-10');
o = sim(m); va = sig(o, 'vda'); vb = sig(o, 'vdb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
pa = max(va.y); pb = max(vb.y(vb.t < 150e-9)); fr = 1/(2*pi*sqrt(20e-9*500e-12));
tt = linspace(100e-9, 600e-9, 50001)'; esn = 0.5*2.2e-9*24^2;
fprintf('no snubber: peak %.1f V (ring %.0f MHz); snubber: peak %.1f V; snubber loss per cycle ~%.2f uJ (CV^2 = %.2f uJ)\n', pa, fr/1e6, pb, 1e6*esn, 1e6*2.2e-9*24^2);
[f, ax] = newFig(1, 2.3); ns = 1e9;
plot(ax(1), va.t*ns, va.y, 'Color', C('red')); plot(ax(1), vb.t*ns, vb.y, 'Color', C('blue'));
xlim(ax(1), [80 400]); ylim(ax(1), [-5 max(pa*1.15, 40)]); xlabel(ax(1), 'time (ns)'); ylabel(ax(1), 'V_{DS} (V)');
ttl(f, 'Q3.49  Turning off 5 A at 24 V: 20 nH of loop inductance rings with 500 pF of C_{oss}; RC snubber');
legend(ax(1), {'no snubber', 'RC snubber 6.8 \Omega + 2.2 nF'}, 'Location', 'northeast', 'Box', 'off');
[~, j] = max(va.y); mark(ax(1), va.t(j)*ns, pa, sprintf('%.0f V peak, rings at %.0f MHz', pa, fr/1e6), 0.05, -0.05, C('red'));
j = find(vb.y == pb, 1); mark(ax(1), vb.t(j)*ns, pb, sprintf('snubbed: first peak %.1f V, then settles at 24 V', pb), 0.08, -0.25, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_49');
end

% =========================================================================
%  Q3.50  Conduction drop: 600 V IGBT vs 600 V MOSFET from 0 to 50 A
% =========================================================================
function q50(cfg)
m = newModel('q3_50_igbt_vs_mosfet'); dcInit(m);
add(m, 'VG', lib('V'), 'v0', '15'); gw(m, 'VG:R1');
add(m, 'T', ee('IGBT'), 'Vce_sat', '1.8', 'Ice_sat', '50', 'Vge_sat', '15', 'Vth', '6', 'Ices', '1e-3', 'Vces', '600');
fet(m, 'M', 'NMOS', 0, 0, 'parameterization', 'ee.enum.mosfet.parameterization.datasheet', 'Rds', '0.1', 'Id', '20', 'Vgs', '10', 'Vth', '4', 'RD', '0.001', 'C_iss', '3000', 'C_rss', '100');
w(m, 'VG:L1', 'T:L1'); w(m, 'VG:L1', 'M:L1'); gw(m, 'T:R2'); gw(m, 'M:R2');
add(m, 'Ia', lib('CI')); w(m, 'Ia:L1', 'T:R1'); gw(m, 'Ia:R2'); drive(m, 'ia', 'Ia:R1', [0 0; 1 50], 'A');
add(m, 'Ib', lib('CI')); w(m, 'Ib:L1', 'M:R1'); gw(m, 'Ib:R2'); drive(m, 'ib', 'Ib:R1', [0 0; 1 50], 'A');
vG(m, 'vt', 'T:R1'); vG(m, 'vm', 'M:R1');
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); vt = sig(o, 'vt'); vm = sig(o, 'vm'); z = vt.t > 0.005; i = 50*vt.t(z);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
yt = vt.y(z); ym = yat(vm.t, vm.y, vt.t(z)); d = yt - ym; j = find(d(1:end-1).*d(2:end) <= 0 & i(1:end-1) > 2, 1);
fprintf('IGBT Vce at 5/20/50 A: %.2f/%.2f/%.2f V; MOSFET: %.2f/%.2f/%.2f V; crossover %.1f A\n', yat(i, yt, 5), yat(i, yt, 20), yat(i, yt, 49.5), yat(i, ym, 5), yat(i, ym, 20), yat(i, ym, 49.5), i(j));
[f, ax] = newFig(1, 2.3);
plot(ax(1), i, yt, 'Color', C('red')); plot(ax(1), i, ym, 'Color', C('blue'));
xlim(ax(1), [0 50]); ylim(ax(1), [0 6]); xlabel(ax(1), 'current (A)'); ylabel(ax(1), 'on-state voltage drop (V)');
ttl(f, 'Q3.50  600 V switches at V_{GE} = V_{GS} = 15 V: IGBT (V_{CE(sat)} 1.8 V at 50 A) vs MOSFET (0.1 \Omega)');
legend(ax(1), {'IGBT: diode-like knee, then shallow slope', 'MOSFET: pure resistor, I \times R_{DS(on)}'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), i(j), yt(j), sprintf('crossover at %.0f A', i(j)), 0.04, 0.25, C('dark'));
mark(ax(1), 49.5, yat(i, yt, 49.5), sprintf('%.1f V \\times 50 A = %.0f W', yat(i, yt, 49.5), 50*yat(i, yt, 49.5)), -0.04, 0.12, C('red'));
mark(ax(1), 49.5, yat(i, ym, 49.5), sprintf('%.1f V \\times 50 A = %.0f W', yat(i, ym, 49.5), 50*yat(i, ym, 49.5)), -0.04, -0.12, C('blue'));
mark(ax(1), 5, yat(i, yt, 5), sprintf('at 5 A: IGBT %.2f V vs MOSFET %.2f V', yat(i, yt, 5), yat(i, ym, 5)), 0.04, 0.2, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_50');
end

% =========================================================================
%  Q3.51  Paralleled MOSFETs in linear service: V_th mismatch and source ballast
% =========================================================================
function q51(cfg)
m = newModel('q3_51_parallel_linear'); dcInit(m);
add(m, 'VD', lib('V'), 'v0', '10'); gw(m, 'VD:R1');
add(m, 'VG', lib('CV')); gw(m, 'VG:R2'); drive(m, 'vg', 'VG:R1', [0 3; 1 8], 'V'); vG(m, 'vgs', 'VG:L1');
vth = [3.0 3.3]; nm = {'a1', 'a2', 'b1', 'b2'};
for k = 1:4
    s = nm{k}; fet(m, ['Q' s], 'NMOS', 2, vth(2 - mod(k, 2)), 'C_iss', '2000', 'C_rss', '200');
    w(m, 'VG:L1', ['Q' s ':L1']); iMeas(m, ['i' s], 'VD:L1', ['Q' s ':R1']);
    if k <= 2, gw(m, ['Q' s ':R2']); else, add(m, ['Rs' s], lib('R'), 'R', '0.5'); w(m, ['Q' s ':R2'], ['Rs' s ':L1']); gw(m, ['Rs' s ':R1']); end
end
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vgs'); z = v.t > 0.005;
for k = 1:4, ii = sig(o, ['i' nm{k}]); I(:, k) = ii.y(z); end %#ok<AGROW>
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ta = I(:, 1) + I(:, 2); tb = I(:, 3) + I(:, 4);
a1 = yat(ta, I(:, 1), 2); a2 = yat(ta, I(:, 2), 2); b1 = yat(tb, I(:, 3), 2); b2 = yat(tb, I(:, 4), 2);
a1h = yat(ta, I(:, 1), 8); a2h = yat(ta, I(:, 2), 8);
fprintf('2 A total, no ballast: %.2f / %.2f A (%.0f %% / %.0f %%); 0.5 ohm ballast: %.2f / %.2f A; 8 A total no ballast: %.2f / %.2f\n', a1, a2, 50*a1, 50*a2, b1, b2, a1h, a2h);
[f, ax] = newFig(1, 2.3);
plot(ax(1), ta, I(:, 1), 'Color', C('red')); plot(ax(1), ta, I(:, 2), '--', 'Color', C('red'));
plot(ax(1), tb, I(:, 3), 'Color', C('blue')); plot(ax(1), tb, I(:, 4), '--', 'Color', C('blue'));
plot(ax(1), [0 10], [0 5], ':', 'Color', C('gray'), 'LineWidth', 1);
xlim(ax(1), [0 10]); ylim(ax(1), [0 7.5]); xlabel(ax(1), 'total current of the pair (A)'); ylabel(ax(1), 'current in each MOSFET (A)');
ttl(f, 'Q3.51  Two MOSFETs in parallel in linear mode, V_{th} = 3.0 V and 3.3 V, common gate');
legend(ax(1), {'V_{th} 3.0 V, no ballast', 'V_{th} 3.3 V, no ballast', 'V_{th} 3.0 V, 0.5 \Omega source resistor', 'V_{th} 3.3 V, 0.5 \Omega', 'perfect sharing'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 2, a1, sprintf('2 A total: %.2f A / %.2f A', a1, a2), 0.04, 0.12, C('red'));
mark(ax(1), 2, b1, sprintf('ballasted: %.2f / %.2f A', b1, b2), 0.06, -0.06, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_51');
end

% =========================================================================
%  Q3.52  Zero-temperature-coefficient point of a power MOSFET (25 vs 125 C)
% =========================================================================
function q52(cfg)
m = newModel('q3_52_mosfet_ztc'); dcInit(m);
add(m, 'VD', lib('V'), 'v0', '10'); gw(m, 'VD:R1');
add(m, 'VG', lib('CV')); gw(m, 'VG:R2'); drive(m, 'vg', 'VG:R1', [0 2; 1 7], 'V'); vG(m, 'vgs', 'VG:L1');
fet(m, 'Qc', 'NMOS', 2, 3.0, 'C_iss', '2000', 'C_rss', '200'); fet(m, 'Qh', 'NMOS', 2*((398.15/298.15)^-1.5), 2.5, 'C_iss', '2000', 'C_rss', '200');
for s = {'c', 'h'}, w(m, 'VG:L1', ['Q' s{1} ':L1']); gw(m, ['Q' s{1} ':R2']); iMeas(m, ['i' s{1}], 'VD:L1', ['Q' s{1} ':R1']); end
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vgs'); z = v.t > 0.005; x = v.y(z); ic = sig(o, 'ic'); ih = sig(o, 'ih'); ic = ic.y(z); ih = ih.y(z);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
d = ih - ic; j = find(d(1:end-1).*d(2:end) <= 0 & x(1:end-1) > 3.2, 1); vz = x(j); iz = ic(j);
r4 = yat(x, ih, 4)/yat(x, ic, 4); r65 = yat(x, ih, 6.5)/yat(x, ic, 6.5);
fprintf('ZTC at VGS %.2f V, ID %.2f A; at VGS 4 V hot/cold %.2f (%.1f vs %.1f A); at 6.5 V %.2f\n', vz, iz, r4, yat(x, ih, 4), yat(x, ic, 4), r65);
[f, ax] = newFig(1, 2.3);
plot(ax(1), x, ic, 'Color', C('blue')); plot(ax(1), x, ih, 'Color', C('red'));
xlim(ax(1), [2 7]); ylim(ax(1), [0 16]); xlabel(ax(1), 'V_{GS} (V)'); ylabel(ax(1), 'I_D (A) at V_{DS} = 10 V');
ttl(f, 'Q3.52  Power MOSFET transfer curves at T_j = 25 °C and 125 °C: the zero-tempco crossing');
legend(ax(1), {'25 °C (V_{th} 3.0 V)', '125 °C (V_{th} 2.5 V, mobility -35 %)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), vz, iz, sprintf('ZTC: V_{GS} = %.2f V, I_D = %.1f A', vz, iz), -0.05, 0.6, C('dark'));
mark(ax(1), 4, yat(x, ih, 4), sprintf('below ZTC: hot FET carries %.1f\\times more', r4), -0.02, 0.35, C('red'));
mark(ax(1), 6.5, yat(x, ih, 6.5), sprintf('above: hot carries %.0f %% less (self-limiting)', 100*(1 - r65)), -0.04, -0.35, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_52');
end

% =========================================================================
%  Q3.53  Electronic load: 2 A at 30 V in a MOSFET, junction temperature vs heat sink
% =========================================================================
function q53(cfg)
m = newModel('q3_53_electronic_load'); dcInit(m);
add(m, 'V30', lib('V'), 'v0', '30'); gw(m, 'V30:R1');
add(m, 'Vset', lib('V'), 'v0', '0.2'); gw(m, 'Vset:R1');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    fet(m, ['Q' s], 'NMOS', 4, 3, 'C_iss', '2000', 'C_rss', '200'); add(m, ['Rs' s], lib('R'), 'R', '0.1');
    add(m, ['A' s], ee('OA'), 'A', '1e5', 'f', '10', 'Vdotmax', '1e6', 'Vmax', '12', 'Vmin', '-12', 'Rout', '50');
    iMeas(m, ['i' s], 'V30:L1', ['Q' s ':R1']); w(m, ['Q' s ':R2'], ['Rs' s ':L1']); gw(m, ['Rs' s ':R1']);
    w(m, 'Vset:L1', ['A' s ':L1']); w(m, ['Q' s ':R2'], ['A' s ':L2']); w(m, ['A' s ':R1'], ['Q' s ':L1']);
    vMeas(m, ['vds' s], ['Q' s ':R1'], ['Q' s ':R2']);
    add(m, ['P' s], 'simulink/Math Operations/Product'); add_line(m, ['PS2S_vds' s '/1'], ['P' s '/1']); add_line(m, ['PS2S_i' s '/1'], ['P' s '/2']);
    logSig(m, ['p' s], ['P' s '/1']);
end
add(m, 'THa', 'simulink/Continuous/Transfer Fcn', 'Numerator', '[2.0]', 'Denominator', '[60 1]'); add_line(m, 'Pa/1', 'THa/1'); logSig(m, 'dta', 'THa/1');
add(m, 'THb', 'simulink/Continuous/Transfer Fcn', 'Numerator', '[3.5]', 'Denominator', '[40 1]'); add_line(m, 'Pb/1', 'THb/1'); logSig(m, 'dtb', 'THb/1');
simCfg(m, 400, 'MaxStep', '0.5');
o = sim(m); pa = sig(o, 'pa'); ta = sig(o, 'dta'); tb = sig(o, 'dtb'); ia = sig(o, 'ia');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
P = pa.y(end); Ta = 25 + ta.y(end); Tb = 25 + tb.y(end); t150 = tb.t(find(25 + tb.y > 150, 1));
fprintf('I %.3f A, P %.1f W; Tj big heatsink %.0f C, small heatsink %.0f C (150 C after %.0f s)\n', ia.y(end), P, Ta, Tb, t150);
[f, ax] = newFig(1, 2.3);
plot(ax(1), ta.t, 25 + ta.y, 'Color', C('blue')); plot(ax(1), tb.t, 25 + tb.y, 'Color', C('red'));
yline(ax(1), 150, '--', 'Color', C('gray')); text(ax(1), 5, 158, 'T_{j(max)} = 150 °C', 'FontSize', 8, 'Color', C('gray'));
xlim(ax(1), [0 400]); ylim(ax(1), [0 260]); xlabel(ax(1), 'time (s)'); ylabel(ax(1), 'junction temperature (°C)');
ttl(f, sprintf('Q3.53  Electronic load: op-amp + MOSFET sinking 2 A at 30 V (%.0f W in the MOSFET)', P));
legend(ax(1), {'R_{th(j-a)} = 2.0 K/W (big heat sink, fan)', 'R_{th(j-a)} = 3.5 K/W (small heat sink)'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 380, Ta, sprintf('%.0f °C', Ta), -0.04, -0.12, C('blue'));
mark(ax(1), t150, 150, sprintf('passes 150 °C after %.0f s, heading for %.0f °C', t150, Tb), 0.05, 0.12, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_53');
end

% =========================================================================
%  Q3.54  Depletion-mode MOSFET current source from a 0-400 V bus (start-up supply)
% =========================================================================
function q54(cfg)
m = newModel('q3_54_depletion_startup'); dcInit(m);
add(m, 'VB', lib('CV')); gw(m, 'VB:R2'); drive(m, 'vb', 'VB:R1', [0 0; 1 400], 'V'); vG(m, 'vbus', 'VB:L1');
fet(m, 'Q', 'NMOS', 0.002, -2.0, 'lam', '0.0005', 'C_iss', '200', 'C_rss', '5');
add(m, 'Rs', lib('R'), 'R', '1000'); add(m, 'Dz', lib('D'), 'Vf', '12', 'Ron', '10', 'Goff', '1e-9');
add(m, 'Cl', lib('C'), 'c', '10e-6', 'c_unit', 'F');
iMeas(m, 'i', 'VB:L1', 'Q:R1'); w(m, 'Q:R2', 'Rs:L1'); w(m, 'Rs:R1', 'Q:L1'); w(m, 'Rs:R1', 'Dz:L1'); gw(m, 'Dz:R1');
w(m, 'Rs:R1', 'Cl:L1'); gw(m, 'Cl:R1');
vMeas(m, 'vq', 'Q:R1', 'Rs:R1');
simCfg(m, 1, 'MaxStep', '1e-3');
o = sim(m); v = sig(o, 'vbus'); z = v.t > 0.02; x = v.y(z); i = sig(o, 'i'); vq = sig(o, 'vq'); i = i.y(z); p = i.*vq.y(z);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('I at 50 V %.3f mA, 200 V %.3f mA, 400 V %.3f mA; P at 400 V %.0f mW\n', 1e3*yat(x, i, 50), 1e3*yat(x, i, 200), 1e3*yat(x, i, 399), 1e3*yat(x, p, 399));
[f, ax] = newFig(2, [1.2 1.0]);
plot(ax(1), x, 1e3*i, 'Color', C('blue'));
xlim(ax(1), [0 400]); ylim(ax(1), [0 1.4]); ylabel(ax(1), 'current into the 12 V rail (mA)');
ttl(f, 'Q3.54  Depletion-mode MOSFET (V_{th} -2 V) + 1 k\Omega as a start-up current source from a 0-400 V bus');
mark(ax(1), 50, 1e3*yat(x, i, 50), sprintf('%.2f mA at 50 V', 1e3*yat(x, i, 50)), 0.04, -0.2, C('blue'));
mark(ax(1), 399, 1e3*yat(x, i, 399), sprintf('%.2f mA at 400 V', 1e3*yat(x, i, 399)), -0.04, -0.2, C('blue'));
plot(ax(2), x, 1e3*p, 'Color', C('red'));
xlim(ax(2), [0 400]); ylim(ax(2), [0 480]); ylabel(ax(2), 'MOSFET dissipation (mW)'); xlabel(ax(2), 'bus voltage (V)');
mark(ax(2), 399, 1e3*yat(x, p, 399), sprintf('%.0f mW at 400 V: keep it short, or turn it off after start-up', 1e3*yat(x, p, 399)), -0.04, -0.1, C('red'));
footer(f, m); exportFig(f, cfg, 'q3_54');
end

% =========================================================================
%  Q3.55  PCB copper as a heat sink: 2 W in a D-PAK, small pad vs large copper area
% =========================================================================
function q55(cfg)
m = newModel('q3_55_pcb_thermal');
add(m, 'SolverT', 'nesl_utility/Solver Configuration'); add(m, 'Tref', lib('TREF'));
add(m, 'Pw', lib('V'), 'v0', '1'); gw(m, 'Pw:R1');
add(m, 'Rp', lib('R'), 'R', '1'); w(m, 'Pw:L1', 'Rp:L1'); gw(m, 'Rp:R1');
add(m, 'S2P', 'nesl_utility/Simulink-PS Converter', 'Unit', 'W'); add(m, 'Pin', 'simulink/Sources/Step', 'Time', '10', 'After', '2', 'Before', '0');
add(m, 'Psign', 'simulink/Math Operations/Gain', 'Gain', '1'); add_line(m, 'Pin/1', 'Psign/1'); add_line(m, 'Psign/1', 'S2P/1');
nm = {'a', 'b'}; rba = [58 23]; cb = [3 12];
add(m, 'Amb', lib('TM'), 'mass', '1e4', 'mass_unit', 'kg', 'sp_heat', '1000', 'sp_heat_unit', 'J/(kg*K)', 'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
w(m, 'SolverT:R1', 'Amb:L1');
for k = 1:2
    s = nm{k};
    add(m, ['H' s], lib('HFS')); w(m, ['H' s ':L1'], 'Tref:L1'); w(m, 'S2P:R1', ['H' s ':R1']);
    add(m, ['J' s], lib('TM'), 'mass', '1e-3', 'mass_unit', 'kg', 'sp_heat', '700', 'sp_heat_unit', 'J/(kg*K)', 'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
    add(m, ['B' s], lib('TM'), 'mass', sprintf('%g', cb(k)/900), 'mass_unit', 'kg', 'sp_heat', '900', 'sp_heat_unit', 'J/(kg*K)', 'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
    add(m, ['Rjc' s], lib('CHT'), 'area', '1e-4', 'area_unit', 'm^2', 'thickness', '1e-3', 'thickness_unit', 'm', 'th_cond', num2str(1e-3/(3*1e-4)), 'th_cond_unit', 'W/(m*K)');
    add(m, ['Rba' s], lib('CHT'), 'area', '1e-4', 'area_unit', 'm^2', 'thickness', '1e-3', 'thickness_unit', 'm', 'th_cond', num2str(1e-3/(rba(k)*1e-4)), 'th_cond_unit', 'W/(m*K)');
    w(m, ['H' s ':R2'], ['J' s ':L1']); w(m, ['J' s ':L1'], ['Rjc' s ':L1']); w(m, ['Rjc' s ':R1'], ['B' s ':L1']);
    w(m, ['B' s ':L1'], ['Rba' s ':L1']); w(m, ['Rba' s ':R1'], 'Amb:L1');
    add(m, ['TS' s], lib('TS')); w(m, ['TS' s ':L1'], ['J' s ':L1']); w(m, ['TS' s ':R1'], 'Tref:L1'); ps2sl(m, ['T' s], ['TS' s ':R2'], 'K');
end
simCfg(m, 2500, 'MaxStep', '2');
o = sim(m); ta = sig(o, 'Ta'); tb = sig(o, 'Tb');
if ta.y(end) < ta.y(1), set_param([m '/Psign'], 'Gain', '-1'); o = sim(m); ta = sig(o, 'Ta'); tb = sig(o, 'Tb'); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
Ta = ta.y - 273.15; Tb = tb.y - 273.15; fa = Ta(end); fb = Tb(end);
t63a = ta.t(find(Ta > 25 + 0.63*(fa - 25), 1)) - 10; t63b = tb.t(find(Tb > 25 + 0.63*(fb - 25), 1)) - 10;
fprintf('2 W: small pad Tj %.1f C (tau %.0f s), large copper %.1f C (tau %.0f s)\n', fa, t63a, fb, t63b);
[f, ax] = newFig(1, 2.3);
plot(ax(1), ta.t/60, Ta, 'Color', C('red')); plot(ax(1), tb.t/60, Tb, 'Color', C('blue'));
yline(ax(1), 125, '--', 'Color', C('gray')); text(ax(1), 1, 129, 'design limit T_j = 125 °C', 'FontSize', 8, 'Color', C('gray'));
xlim(ax(1), [0 2500/60]); ylim(ax(1), [20 150]); xlabel(ax(1), 'time (min)'); ylabel(ax(1), 'junction temperature (°C)');
ttl(f, 'Q3.55  2 W in a D-PAK on FR-4: minimum pad (61 K/W) vs large copper with vias (26 K/W)');
legend(ax(1), {'minimum pad', 'large copper area + thermal vias'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 2400/60, fa, sprintf('%.0f °C (\\tau \\approx %.0f s)', fa, t63a), -0.04, -0.1, C('red'));
mark(ax(1), 2400/60, fb, sprintf('%.0f °C (\\tau \\approx %.0f s)', fb, t63b), -0.04, -0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q3_55');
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
