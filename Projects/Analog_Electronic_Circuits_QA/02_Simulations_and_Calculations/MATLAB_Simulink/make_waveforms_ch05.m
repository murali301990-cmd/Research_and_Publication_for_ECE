function make_waveforms_ch05(qs)
%MAKE_WAVEFORMS_CH05 Build the Simscape models for Chapter 5 (Precision Circuits),
% simulate them and export annotated waveform plots (part 6 of each question).
%
%   make_waveforms_ch05          % all questions
%   make_waveforms_ch05([2 9])   % only Q5.2 and Q5.9
%
% Models are saved to simulations/models/q5_K_*.slx, plots to diagrams/waveforms/q5_K.png.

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
    fprintf('\n===== Question 5.%d =====\n', q);
    try
        fns{q}(cfg);
    catch e
        fprintf(2, 'Q5.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

% =========================================================================
%  Chapter-5 helpers: op-amp (Band-Limited Op-Amp, L1 = +, L2 = -, R1 = out)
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
%  Q5.1  0-10 mV, 10 MOhm millivoltmeter: zero error from Vos + Ib*R (error budget)
% =========================================================================
function q1(cfg)
m = newModel('q5_1_millivoltmeter_zero'); T = 0.3;
amps = struct('nm', {'a', 'b', 'c', 'd'}, 'vos', {2e-3, 125e-6, 50e-6, 50e-6}, 'ib', {200e-12, 10e-12, 1e-12, 50e-12});
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
drive(m, 'vin', 'Vin:R1', [0 0; 0.2 0; 0.2001 0.01; T 0.01], 'V');
add(m, 'S', lib('SW'), 'R_closed', '1', 'G_open', '1e-14');
w(m, 'Vin:L1', 'S:L1');
drive(m, 'g', 'S:R1', [0 1; 0.1 1; 0.1001 0; 0.2 0; 0.2001 1; T 1], '1');
add(m, 'R1', lib('R'), 'R', '10e6'); add(m, 'R2', lib('R'), 'R', '10e3');
add(m, 'Cin', lib('C'), 'c', '10e-12', 'c_unit', 'F');
w(m, 'S:R2', 'R1:L1'); w(m, 'R1:R1', 'GND:L1'); w(m, 'S:R2', 'Cin:L1'); w(m, 'Cin:R1', 'GND:L1');
w(m, 'S:R2', 'R2:L1');
pin = oa(m, 'U', 'ideal', true, 'vos', 0);
w(m, 'R2:R1', pin); cs(m, 'Ib', 'R2:R1', 0, T);
add(m, 'R3', lib('R'), 'R', '10e3'); add(m, 'Rm', lib('R'), 'R', '1000');
add(m, 'R4', lib('R'), 'R', '100'); add(m, 'R5', lib('R'), 'R', '100e3');
add(m, 'C1', lib('C'), 'c', '1e-9', 'c_unit', 'F');
w(m, 'U:R1', 'R3:L1'); w(m, 'R3:R1', 'Rm:L1');
w(m, 'Rm:R1', 'R4:L1'); w(m, 'R4:R1', 'GND:L1'); vMeas(m, 'im', 'R4:L1', 'GND:L1');
w(m, 'R4:L1', 'R5:L1'); w(m, 'R5:R1', 'U:L2');
w(m, 'U:R1', 'C1:L1'); w(m, 'C1:R1', 'U:L2');
setSim(m, T, 'MaxStep', '5e-5');
hws = get_param(m, 'ModelWorkspace'); res = cell(1, 4);
for k = 1:4
    set_param([m '/Vos_U'], 'v0', num2str(amps(k).vos));
    assignin(hws, 'u_Ib', [0 amps(k).ib; T amps(k).ib]);
    o = sim(m); res{k} = sig(o, 'im');
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
lab = {'LF411-class (V_{OS} 2 mV, I_B 200 pA)', 'OPA336-class (125 µV, 10 pA)', 'AD8603-class (50 µV, 1 pA)', 'AD8603 at 85 °C (50 µV, 50 pA)'};
cols = {C('red'), C('orange'), C('green'), C('blue')};
[f, ax] = newFig(1, 1.9);
ish = zeros(1, 4); iop = ish; ifs = ish;
for k = 1:4
    s = res{k}; s.y = abs(s.y)/100*1e6;
    plot(ax, s.t*1e3, max(s.y, 0.11), 'Color', cols{k});
    ish(k) = interp1(s.t, s.y, 0.099); iop(k) = interp1(s.t, s.y, 0.199); ifs(k) = interp1(s.t, s.y, 0.299);
end
fprintf('shorted (uA): %s\nopen (uA): %s\n10 mV (uA): %s\n', num2str(ish, '%.3f '), num2str(iop, '%.3f '), num2str(ifs, '%.3f '));
set(ax, 'YScale', 'log'); ylim(ax, [0.02 400]); xlim(ax, [0 300]);
ylabel(ax, 'meter current (µA), 100 µA = full scale'); xlabel(ax, 'time (ms)');
xline(ax, 100, ':', 'Color', C('gray')); xline(ax, 200, ':', 'Color', C('gray'));
text(ax, 5, 280, 'input shorted', 'FontSize', 8, 'Color', C('dark')); text(ax, 105, 280, 'input open (10 M\Omega to ground)', 'FontSize', 8, 'Color', C('dark'));
text(ax, 205, 280, '10 mV applied', 'FontSize', 8, 'Color', C('dark'));
yline(ax, 1, '--', 'Color', C('gray')); text(ax, 60, 0.8, '1 % of full scale = 1 µA', 'FontSize', 7.5, 'Color', C('gray'));
ttl(f, 'Q5.1  0-10 mV / 10 M\Omega millivoltmeter: zero error = V_{OS} + I_B \times 10 M\Omega, for four op-amps');
legend(ax, lab, 'Location', 'southeast', 'Box', 'off', 'NumColumns', 1);
for k = 1:4
    text(ax, 150, iop(k)*1.22, sprintf('%.2f %%', iop(k)), 'Color', cols{k}, 'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    text(ax, 50, ish(k)*1.22, sprintf('%.2f %%', ish(k)), 'Color', cols{k}, 'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
end
footer(f, m); exportFig(f, cfg, 'q5_1');
end

% =========================================================================
%  Q5.2  Battery current shunt 1 mOhm x 50: offset limits the dynamic range
% =========================================================================
function q2(cfg)
m = newModel('q5_2_shunt_dynamic_range');
Iv = [0.01 0.02 0.05 0.1 0.2 0.5 1 2 5 10 20 50]; dt = 1e-3; T = numel(Iv)*dt;
tv = reshape([(0:numel(Iv)-1)*dt; (0:numel(Iv)-1)*dt + dt*0.999], 1, []); iv = reshape([Iv; Iv], 1, []);
add(m, 'Rsh', lib('R'), 'R', '1e-3'); w(m, 'Rsh:R1', 'GND:L1');
add(m, 'Ild', lib('CI')); w(m, 'Ild:L1', 'Rsh:L1'); w(m, 'Ild:R2', 'GND:L1');
drive(m, 'ild', 'Ild:R1', [tv' iv'], 'A');
vos = [150e-6 10e-6]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    pin = oa(m, ['U' s], 'A', 1e6, 'f', 2, 'vmin', 0, 'vmax', 5, 'vos', vos(k));
    w(m, 'Rsh:L1', pin);
    add(m, ['Rf' s], lib('R'), 'R', '49e3'); add(m, ['Rg' s], lib('R'), 'R', '1e3');
    w(m, ['U' s ':R1'], ['Rf' s ':L1']); w(m, ['Rf' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], 'GND:L1');
    vMeas(m, ['vo' s], ['U' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
meas = zeros(2, numel(Iv));
for k = 1:2
    s = sig(o, ['vo' nm{k}]);
    for j = 1:numel(Iv), meas(k, j) = interp1(s.t, s.y, (j - 0.1)*dt)/(50*1e-3); end
end
err = 100*(meas - Iv)./Iv;
fprintf('I(A): %s\nerr150: %s\nerr10: %s\n', num2str(Iv, '%g '), num2str(err(1, :), '%.3f '), num2str(err(2, :), '%.3f '));
[f, ax] = newFig(1, 1.8); set(ax, 'XScale', 'log', 'YScale', 'log');
ff = logspace(-2.2, 2, 200);
loglog(ax, ff, 100*150e-6/1e-3./ff, '-', 'Color', [C('red') 0.35], 'LineWidth', 1);
loglog(ax, ff, 100*10e-6/1e-3./ff, '-', 'Color', [C('blue') 0.35], 'LineWidth', 1);
loglog(ax, Iv, err(1, :), 'o', 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w', 'MarkerSize', 7);
loglog(ax, Iv, err(2, :), 's', 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w', 'MarkerSize', 7);
yline(ax, 1, '--', 'Color', C('gray'));
xlim(ax, [0.006 100]); ylim(ax, [0.005 5000]);
xlabel(ax, 'battery current (A)   (full scale 5 V / (50 \times 1 m\Omega) = 100 A)'); ylabel(ax, 'reading error (%)');
ttl(f, 'Q5.2  1 m\Omega shunt, gain 50: the op-amp offset, not the gain, sets the usable dynamic range');
legend(ax, {'V_{OS}/(I R_{sh}), 150 µV', 'V_{OS}/(I R_{sh}), 10 µV', 'Simscape, V_{OS} = 150 µV', 'Simscape, V_{OS} = 10 µV (zero-drift)'}, 'Location', 'northeast', 'Box', 'off');
text(ax, 0.1*1.15, err(1, 4), sprintf('100 mA: %.0f %%', err(1, 4)), 'Color', C('red'), 'FontSize', 8);
text(ax, 0.1*0.87, err(2, 4), sprintf('100 mA: %.0f %%', err(2, 4)), 'Color', C('blue'), 'FontSize', 8, 'HorizontalAlignment', 'right');
text(ax, 13, 2.2, '1 % at 15 A', 'Color', C('red'), 'FontSize', 8);
text(ax, 1*1.15, err(2, 7)*1.4, '1 % at 1 A', 'Color', C('blue'), 'FontSize', 8);
text(ax, 0.008, 1.4, '1 % line', 'Color', C('gray'), 'FontSize', 8);
footer(f, m); exportFig(f, cfg, 'q5_2');
end

% =========================================================================
%  Q5.3  x100 sensor amplifier: gain resistor returned to a ground shared with a 200 mA load
% =========================================================================
function q3(cfg)
m = newModel('q5_3_ground_return_error'); T = 4e-3;
add(m, 'Vsen', lib('V'), 'v0', '0.005'); w(m, 'Vsen:R1', 'GND:L1');
add(m, 'Rtr', lib('R'), 'R', '0.01'); w(m, 'Rtr:R1', 'GND:L1');
add(m, 'Iload', lib('CI')); w(m, 'Iload:L1', 'Rtr:L1'); w(m, 'Iload:R2', 'GND:L1');
tp = [0 0; 1e-3 0; 1e-3 + 1e-6 0.2; 2e-3 0.2; 2e-3 + 1e-6 0; 3e-3 0; 3e-3 + 1e-6 0.2; T 0.2];
drive(m, 'il', 'Iload:R1', tp, 'A');
gref = {'Rtr:L1', 'GND:L1'}; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    pin = oa(m, ['U' s], 'A', 1e6, 'f', 10, 'vmin', 0, 'vmax', 5);
    w(m, 'Vsen:L1', pin);
    add(m, ['Rf' s], lib('R'), 'R', '99e3'); add(m, ['Rg' s], lib('R'), 'R', '1e3');
    w(m, ['U' s ':R1'], ['Rf' s ':L1']); w(m, ['Rf' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], gref{k});
    vMeas(m, ['vo' s], ['U' s ':R1'], 'GND:L1');
end
vMeas(m, 'vg', 'Rtr:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-6');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
va = sig(o, 'voa'); vb = sig(o, 'vob'); vg = sig(o, 'vg');
a0 = interp1(va.t, va.y, 0.9e-3); a1 = interp1(va.t, va.y, 1.9e-3); b1 = interp1(vb.t, vb.y, 1.9e-3); g1 = interp1(vg.t, vg.y, 1.9e-3);
fprintf('shared: %.4f V (load off) %.4f V (load on); kelvin %.4f V; ground shift %.3f mV\n', a0, a1, b1, 1e3*g1);
[f, ax] = newFig(2, [0.6 1.3]);
plot(ax(1), vg.t*1e3, vg.y*1e3, 'Color', C('dark')); ylabel(ax(1), 'V_{GND,A} (mV)'); ylim(ax(1), [-0.5 2.8]); xlim(ax(1), [0 4]);
text(ax(1), 0.05, 1.2, {'200 mA relay current', 'in the 10 m\Omega shared trace'}, 'FontSize', 8, 'Color', C('dark'));
plot(ax(2), va.t*1e3, va.y, 'Color', C('red')); plot(ax(2), vb.t*1e3, vb.y, 'Color', C('blue'));
yline(ax(2), 0.5, ':', 'Color', C('gray'));
xlim(ax(2), [0 4]); ylim(ax(2), [0.2 0.62]); ylabel(ax(2), 'amplifier output (V)'); xlabel(ax(2), 'time (ms)');
ttl(f, 'Q5.3  5 mV sensor, gain 100: R_g returned to the load''s ground vs to the sensor''s reference');
legend(ax(2), {'R_g to shared ground (load return)', 'R_g to sensor reference (Kelvin / star)'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(2), 1.5, a1, sprintf('%.3f V: error %.0f mV = %.0f %% of reading', a1, 1e3*(0.5 - a1), 100*(0.5 - a1)/0.5), 0.05, 0.3, C('red'));
mark(ax(2), 2.5, b1, sprintf('%.4f V with the load on or off', b1), 0.05, 0.13, C('blue'));
footer(f, m); exportFig(f, cfg, 'q5_3');
end

% =========================================================================
%  Q5.4  Input-protection diodes leak: 1 nA into a 10 MOhm meter input
% =========================================================================
function q4(cfg)
m = newModel('q5_4_clamp_leakage'); T = 6e-3;
gd = [1e-15 1e-7 1e-10];
add(m, 'I', lib('CI')); add(m, 'R1', lib('R'), 'R', '10e6'); add(m, 'R2', lib('R'), 'R', '10e3');
add(m, 'Ci', lib('C'), 'c', '20e-12', 'c_unit', 'F');
w(m, 'I:L1', 'R1:L1'); w(m, 'I:R2', 'GND:L1'); w(m, 'R1:R1', 'GND:L1');
w(m, 'R1:L1', 'Ci:L1'); w(m, 'Ci:R1', 'GND:L1'); w(m, 'R1:L1', 'R2:L1');
drive(m, 'i', 'I:R1', [0 0; 0.5e-3 0; 0.5e-3 + 1e-7 1e-9; T 1e-9], 'A');
add(m, 'Da', lib('D'), 'Vf', '0.6', 'Ron', '1', 'Goff', '1e-15');
add(m, 'Db', lib('D'), 'Vf', '0.6', 'Ron', '1', 'Goff', '1e-15');
w(m, 'R2:R1', 'Da:L1'); w(m, 'Da:R1', 'GND:L1'); w(m, 'GND:L1', 'Db:L1'); w(m, 'Db:R1', 'R2:R1');
pin = oa(m, 'U', 'A', 1e6, 'f', 1, 'vmin', 0, 'vmax', 1.8);
w(m, 'R2:R1', pin); w(m, 'U:R1', 'U:L2');
vMeas(m, 'v', 'U:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-6');
v = cell(1, 3);
for k = 1:3
    set_param([m '/Da'], 'Goff', num2str(gd(k))); set_param([m '/Db'], 'Goff', num2str(gd(k)));
    o = sim(m); v{k} = sig(o, 'v');
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
% overvoltage test with the 1N4148-type clamp (separate model)
m2 = newModel('q5_4_clamp_overvoltage');
add(m2, 'Vf', lib('CV')); w(m2, 'Vf:R2', 'GND:L1');
drive(m2, 'vf', 'Vf:R1', [0 0; 1e-3 0; 1.5e-3 50; 3e-3 50; 3.5e-3 -50; 5e-3 -50; 5.5e-3 0; T 0], 'V');
add(m2, 'R2f', lib('R'), 'R', '10e3'); w(m2, 'Vf:L1', 'R2f:L1');
add(m2, 'Daf', lib('D'), 'Vf', '0.6', 'Ron', '1', 'Goff', '1e-7'); add(m2, 'Dbf', lib('D'), 'Vf', '0.6', 'Ron', '1', 'Goff', '1e-7');
iMeas(m2, 'icl', 'R2f:R1', 'Daf:L1'); w(m2, 'Daf:R1', 'GND:L1'); w(m2, 'GND:L1', 'Dbf:L1'); w(m2, 'Dbf:R1', 'Daf:L1');
vMeas(m2, 'vpf', 'Daf:L1', 'GND:L1');
setSim(m2, T, 'MaxStep', '2e-6');
o = sim(m2); save_system(m2, fullfile(cfg.models, [m2 '.slx'])); close_system(m2, 0);
vf = zeros(1, 3);
for k = 1:3, vf(k) = v{k}.y(end); end
icl = sig(o, 'icl'); vp = sig(o, 'vpf');
fprintf('1 nA reading: none %.3f mV, 1N4148 %.3f mV, JFET %.3f mV; clamp %.3f/%.3f V, Ipk %.2f mA\n', 1e3*vf, max(vp.y), min(vp.y), 1e3*max(abs(icl.y)));
[f, ax] = newFig(2, [1.3 0.9]);
cols = {C('dark'), C('red'), C('green')};
for k = 1:3, plot(ax(1), v{k}.t*1e3, v{k}.y*1e3, 'Color', cols{k}); end
xlim(ax(1), [0 6]); ylim(ax(1), [-5 14]); ylabel(ax(1), 'reading (mV)'); xlabel(ax(1), 'time (ms)');
legend(ax(1), {'no clamp: R_{in} = 10 M\Omega', 'two 1N4148-type diodes (\approx10 M\Omega each at 0 V)', 'two diode-connected JFETs (\approx10 G\Omega each)'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(1), 5.5, 1e3*vf(1), sprintf('%.2f mV', 1e3*vf(1)), -0.06, 0.1, cols{1});
mark(ax(1), 5.5, 1e3*vf(2), sprintf('%.2f mV (%.0f %% low)', 1e3*vf(2), 100*(1 - vf(2)/vf(1))), -0.06, 0.12, cols{2});
mark(ax(1), 2.5, 1e3*vf(3), sprintf('JFET clamp: %.2f mV', 1e3*vf(3)), 0.04, -0.25, cols{3});
yyaxis(ax(2), 'left'); plot(ax(2), vp.t*1e3, vp.y, 'Color', C('blue')); ylabel(ax(2), 'op-amp input (V)'); ylim(ax(2), [-1 1]); ax(2).YColor = C('blue');
yyaxis(ax(2), 'right'); plot(ax(2), icl.t*1e3, icl.y*1e3, '-', 'Color', C('orange'), 'LineWidth', 1.2); ylabel(ax(2), 'clamp current (mA)'); ylim(ax(2), [-6 6]); ax(2).YColor = C('orange');
xlim(ax(2), [0 6]); xlabel(ax(2), 'time (ms):  \pm50 V fault applied to the input through R_2 = 10 k\Omega');
yyaxis(ax(2), 'left');
text(ax(2), 0.05, 0.35, sprintf('input held at +%.2f V / %.2f V', max(vp.y), min(vp.y)), 'Color', C('blue'), 'FontSize', 8);
text(ax(2), 0.1, -0.75, sprintf('clamp current %.1f mA peak', 1e3*max(abs(icl.y))), 'Color', C('orange'), 'FontSize', 8);
ttl(f, 'Q5.4  1 nA into a 10 M\Omega meter input: the clamp diodes'' leakage is part of the input resistance');
footer(f, m); exportFig(f, cfg, 'q5_4');
end

% =========================================================================
%  Q5.5  Gain x10 from 1 % resistors vs a 0.05 % matched network: 80 boards each
% =========================================================================
function q5(cfg)
m = newModel('q5_5_worst_case_vs_stat'); N = 80; rng(5);
add(m, 'Vin', lib('V'), 'v0', '0.1'); w(m, 'Vin:R1', 'GND:L1');
tol = [0.01 0.0005]; G = zeros(2, N);
for st = 1:2
    for k = 1:N
        s = sprintf('%d_%d', st, k);
        r2 = 9e3*(1 + tol(st)*(2*rand - 1)); r1 = 1e3*(1 + tol(st)*(2*rand - 1));
        add(m, ['U' s], 'fl_lib/Electrical/Electrical Elements/Op-Amp');
        add(m, ['Rf' s], lib('R'), 'R', sprintf('%.6f', r2)); add(m, ['Rg' s], lib('R'), 'R', sprintf('%.6f', r1));
        w(m, 'Vin:L1', ['U' s ':L1']); w(m, ['U' s ':R1'], ['Rf' s ':L1']); w(m, ['Rf' s ':R1'], ['U' s ':L2']);
        w(m, ['U' s ':L2'], ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], 'GND:L1');
        vMeas(m, ['v' s], ['U' s ':R1'], 'GND:L1');
    end
end
set_param(m, 'StopTime', '1e-3', 'Solver', 'ode23t', 'ReturnWorkspaceOutputs', 'on', 'SimscapeLogType', 'none');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for st = 1:2, for k = 1:N, s = sig(o, sprintf('v%d_%d', st, k)); G(st, k) = s.y(end)/0.1; end, end
e = 100*(G/10 - 1);
wc = 100*((1 + 9*1.01/0.99)/10 - 1); wc2 = 100*((1 + 9*1.0005/0.9995)/10 - 1);
fprintf('1%%: mean %.3f sd %.3f min %.3f max %.3f (worst %.3f); 0.05%%: sd %.4f max|e| %.4f (worst %.4f)\n', mean(e(1, :)), std(e(1, :)), min(e(1, :)), max(e(1, :)), wc, std(e(2, :)), max(abs(e(2, :))), wc2);
[f, ax] = newFig(1, 1.8);
histogram(ax, e(1, :), -2:0.2:2, 'FaceColor', C('orange'), 'EdgeColor', 'w', 'FaceAlpha', 0.85);
histogram(ax, e(2, :), -2:0.05:2, 'FaceColor', C('blue'), 'EdgeColor', 'w', 'FaceAlpha', 0.85);
xline(ax, wc, '--', 'Color', C('red')); xline(ax, -wc, '--', 'Color', C('red'), 'HandleVisibility', 'off');
xlim(ax, [-2.2 2.2]); ylim(ax, [0 60]); xlabel(ax, 'gain error (%)'); ylabel(ax, 'boards (of 80 per set)');
ttl(f, 'Q5.5  Gain of 10 from R_f/R_g: 80 simulated boards with 1 % parts and 80 with a 0.05 % matched pair');
legend(ax, {sprintf('1 %% resistors: \\sigma = %.2f %%, spread %.2f ... %.2f %%', std(e(1, :)), min(e(1, :)), max(e(1, :))), ...
    sprintf('0.05 %% ratio-matched network: \\sigma = %.3f %%', std(e(2, :))), sprintf('worst case for 1 %% parts: \\pm%.2f %%', wc)}, 'Location', 'northwest', 'Box', 'off');
footer(f, m); exportFig(f, cfg, 'q5_5');
end

% =========================================================================
%  Q5.6  Hold capacitor 2.2 uF at 5 V: droop from dielectric leakage + leakage currents
% =========================================================================
function q6(cfg)
m = newModel('q5_6_hold_cap_droop'); T = 60;
add(m, 'C1', lib('C'), 'c', '2.2e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '5');
add(m, 'Rlk', lib('R'), 'R', '4.5e10');
w(m, 'C1:R1', 'GND:L1'); w(m, 'C1:L1', 'Rlk:L1'); w(m, 'Rlk:R1', 'GND:L1');
add(m, 'Ilk', lib('CI')); w(m, 'Ilk:L1', 'GND:L1'); w(m, 'Ilk:R2', 'C1:L1');
drive(m, 'ilk', 'Ilk:R1', [0 15e-12; T 15e-12], 'A');
vMeas(m, 'v', 'C1:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '0.05');
cases = {'polypropylene, 100 000 M\Omega\cdotµF', 1e11/2.2; 'polyester (PET), 25 000 M\Omega\cdotµF', 2.5e10/2.2; 'X7R ceramic, 500 \Omega\cdotF', 500/2.2e-6};
res = cell(1, 3); rate = zeros(1, 3);
for k = 1:3
    set_param([m '/Rlk'], 'R', sprintf('%.6g', cases{k, 2}));
    o = sim(m); res{k} = sig(o, 'v');
    rate(k) = (res{k}.y(1) - interp1(res{k}.t, res{k}.y, 60))/1;   % V per minute
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v0 = res{1}.y(1);
fprintf('droop per minute: PP %.3f mV, PET %.3f mV, X7R %.1f mV (start %.4f V)\n', 1e3*rate, v0);
[f, ax] = newFig(2, [1.2 1.0]);
cols = {C('green'), C('orange'), C('red')};
for k = 1:2, plot(ax(1), res{k}.t, 1e3*(res{k}.y - v0), 'Color', cols{k}); end
xlim(ax(1), [0 60]); ylim(ax(1), [-14 2]); ylabel(ax(1), '\DeltaV_{hold} (mV)');
legend(ax(1), cases(1:2, 1), 'Location', 'southwest', 'Box', 'off');
mark(ax(1), 60, -1e3*rate(1), sprintf('%.1f mV/min (leakage + 15 pA of switch, PCB, I_B)', 1e3*rate(1)), -0.04, 0.25, cols{1});
mark(ax(1), 60, -1e3*rate(2), sprintf('%.1f mV/min', 1e3*rate(2)), -0.04, 0.2, cols{2});
plot(ax(2), res{3}.t, res{3}.y, 'Color', cols{3});
xlim(ax(2), [0 60]); ylim(ax(2), [0 5.5]); ylabel(ax(2), 'V_{hold} (V)'); xlabel(ax(2), 'time after HOLD (s)');
legend(ax(2), cases(3, 1), 'Location', 'southwest', 'Box', 'off');
mark(ax(2), 60, res{3}.y(end), sprintf('%.2f V after 1 min (\\tau = R_{ins}C = 500 s)', res{3}.y(end)), -0.04, 0.25, cols{3});
ttl(f, 'Q5.6  2.2 µF hold capacitor charged to 5 V, then held: droop set by the dielectric and stray currents');
footer(f, m); exportFig(f, cfg, 'q5_6');
end

% =========================================================================
%  Q5.7  Dielectric absorption: 10 V for 60 s, short for 0.1 s, then open
% =========================================================================
function q7(cfg)
m = newModel('q5_7_dielectric_absorption'); T = 140;
add(m, 'V10', lib('V'), 'v0', '10'); w(m, 'V10:R1', 'GND:L1');
add(m, 'S1', lib('SW'), 'R_closed', '10', 'G_open', '1e-14');
add(m, 'S2', lib('SW'), 'R_closed', '1', 'G_open', '1e-14');
add(m, 'C', lib('C'), 'c', '1e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Ra', lib('R'), 'R', '1'); add(m, 'Ca', lib('C'), 'c', '1e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Rb', lib('R'), 'R', '1'); add(m, 'Cb', lib('C'), 'c', '1e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'V10:L1', 'S1:L1'); w(m, 'S1:R2', 'C:L1'); w(m, 'C:R1', 'GND:L1');
w(m, 'C:L1', 'S2:L1'); w(m, 'S2:R2', 'GND:L1');
w(m, 'C:L1', 'Ra:L1'); w(m, 'Ra:R1', 'Ca:L1'); w(m, 'Ca:R1', 'GND:L1');
w(m, 'C:L1', 'Rb:L1'); w(m, 'Rb:R1', 'Cb:L1'); w(m, 'Cb:R1', 'GND:L1');
drive(m, 's1', 'S1:R1', [0 1; 60 1; 60.0001 0; T 0], '1');
drive(m, 's2', 'S2:R1', [0 0; 60.001 0; 60.0011 1; 60.1 1; 60.1001 0; T 0], '1');
vMeas(m, 'v', 'C:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '0.01');
da = [2e-4 3e-3 2.5e-2];
lab = {'polypropylene (DA \approx 0.02 %)', 'polyester / PET (DA \approx 0.3 %)', 'X7R ceramic (DA \approx 2.5 %)'};
res = cell(1, 3); vr = zeros(1, 3);
for k = 1:3
    ca = 0.6*da(k)*1e-6; cb = 0.5*da(k)*1e-6;
    set_param([m '/Ca'], 'c', sprintf('%.6g', ca)); set_param([m '/Ra'], 'R', sprintf('%.6g', 2/ca));
    set_param([m '/Cb'], 'c', sprintf('%.6g', cb)); set_param([m '/Rb'], 'R', sprintf('%.6g', 30/cb));
    o = sim(m); res{k} = sig(o, 'v'); vr(k) = interp1(res{k}.t, res{k}.y, T);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('recovered after 80 s open: PP %.2f mV, PET %.1f mV, X7R %.0f mV\n', 1e3*vr);
[f, ax] = newFig(1, 1.7);
cols = {C('green'), C('orange'), C('red')};
for k = 1:3, plot(ax, res{k}.t - 60.1, 1e3*res{k}.y, 'Color', cols{k}); end
set(ax, 'YScale', 'log'); xlim(ax, [-2 80]); ylim(ax, [0.1 1000]);
ylabel(ax, 'capacitor voltage after the short (mV)'); xlabel(ax, 'time after removing the 0.1 s short (s)   (capacitor held at 10 V for 60 s before)');
legend(ax, lab, 'Location', 'southeast', 'Box', 'off');
xm = [70 55 40]; dym = [0.1 0.1 0.06];
for k = 1:3, mark(ax, xm(k), 1e3*interp1(res{k}.t, res{k}.y, xm(k) + 60.1), sprintf('%.3g mV', 1e3*interp1(res{k}.t, res{k}.y, xm(k) + 60.1)), -0.04, dym(k), cols{k}); end
ttl(f, 'Q5.7  Dielectric absorption: a "discharged" 1 µF capacitor recovers part of its old 10 V');
footer(f, m); exportFig(f, cfg, 'q5_7');
end

% =========================================================================
%  Q5.8  30 A through a 2 mOhm shunt: self-heating x TCR = reading error (electro-thermal)
% =========================================================================
function q8(cfg)
m = newModel('q5_8_shunt_self_heating'); T = 120; R0 = 2e-3;
add(m, 'I', lib('CI')); add(m, 'Rs', lib('VR'));
w(m, 'I:L1', 'Rs:L2'); w(m, 'I:R2', 'GND:L1'); w(m, 'Rs:R1', 'GND:L1');
drive(m, 'i', 'I:R1', [0 0; 5 0; 5.001 30; T 30], 'A');
vMeas(m, 'v', 'Rs:L2', 'GND:L1');
add(m, 'Pmul', 'simulink/Math Operations/Product'); add(m, 'Pg', 'simulink/Math Operations/Gain', 'Gain', sprintf('%g', 1/R0));
add_line(m, 'PS2S_v/1', 'Pmul/1'); add_line(m, 'PS2S_v/1', 'Pmul/2'); add_line(m, 'Pmul/1', 'Pg/1');
add(m, 'S2PS_P', 'nesl_utility/Simulink-PS Converter', 'Unit', 'W'); add_line(m, 'Pg/1', 'S2PS_P/1');
add(m, 'SolverT', 'nesl_utility/Solver Configuration');
add(m, 'Tref', lib('TREF')); add(m, 'Heat', lib('HFS'));
add(m, 'Body', lib('TM'), 'mass', '1e-3', 'mass_unit', 'kg', 'sp_heat', '500', 'sp_heat_unit', 'J/(kg*K)', ...
    'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
add(m, 'Ambient', lib('TM'), 'mass', '1e3', 'mass_unit', 'kg', 'sp_heat', '1000', 'sp_heat_unit', 'J/(kg*K)', ...
    'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
add(m, 'Rth', lib('CHT'), 'area', '1e-4', 'area_unit', 'm^2', 'thickness', '1e-3', 'thickness_unit', 'm', ...
    'th_cond', num2str(1e-3/(20*1e-4)), 'th_cond_unit', 'W/(m*K)');
w(m, 'S2PS_P:R1', 'Heat:R1'); w(m, 'Heat:L1', 'Tref:L1'); w(m, 'Heat:R2', 'Body:L1');
w(m, 'Body:L1', 'Rth:L1'); w(m, 'Rth:R1', 'Ambient:L1'); w(m, 'SolverT:R1', 'Body:L1');
add(m, 'Tsens', lib('TS')); w(m, 'Tsens:L1', 'Body:L1'); w(m, 'Tsens:R1', 'Tref:L1');
ps2sl(m, 'T', 'Tsens:R2', 'K');
add(m, 'Rfcn', 'simulink/User-Defined Functions/Fcn', 'Expr', sprintf('%g*(1+50e-6*(u-298.15))', R0));
add_line(m, 'PS2S_T/1', 'Rfcn/1');
add(m, 'S2PS_R', 'nesl_utility/Simulink-PS Converter', 'Unit', 'Ohm'); add_line(m, 'Rfcn/1', 'S2PS_R/1'); w(m, 'S2PS_R:R1', 'Rs:L1');
setSim(m, T, 'MaxStep', '0.05');
al = [50e-6 400e-6 3900e-6];
lab = {'metal-element shunt, 50 ppm/K', 'thick-film chip shunt, 400 ppm/K', 'copper PCB trace, 3900 ppm/K'};
res = cell(1, 3); tk = res; err = zeros(1, 3); dT = err;
for k = 1:3
    set_param([m '/Rfcn'], 'Expr', sprintf('%g*(1+%g*(u-298.15))', R0, al(k)));
    o = sim(m); s = sig(o, 'v'); tt = sig(o, 'T');
    if tt.y(end) < tt.y(1), set_param([m '/Pg'], 'Gain', sprintf('%g', -1/R0)); o = sim(m); s = sig(o, 'v'); tt = sig(o, 'T'); end
    res{k} = s; tk{k} = tt;
    err(k) = 100*(s.y(end)/R0/30 - 1); dT(k) = tt.y(end) - 298.15;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('dT %.1f K; error: %.3f %% / %.2f %% / %.1f %%\n', dT(1), err);
[f, ax] = newFig(2, [0.8 1.3]);
plot(ax(1), tk{1}.t, tk{1}.y - 273.15, 'Color', C('dark'));
xlim(ax(1), [0 120]); ylim(ax(1), [20 70]); ylabel(ax(1), 'shunt T (°C)');
mark(ax(1), 110, tk{1}.y(end) - 273.15, sprintf('+%.0f K: 1.8 W into R_{th} = 20 K/W', dT(1)), -0.05, -0.3, C('dark'));
cols = {C('green'), C('orange'), C('red')};
for k = 1:3
    z = res{k}.t > 5.01;
    plot(ax(2), res{k}.t(z), 100*(res{k}.y(z)/R0/30 - 1), 'Color', cols{k});
end
set(ax(2), 'YScale', 'log'); xlim(ax(2), [0 120]); ylim(ax(2), [0.001 60]);
ylabel(ax(2), 'reading error (%)'); xlabel(ax(2), 'time (s): 30 A applied at t = 5 s, reading = V_{shunt}/2 m\Omega');
legend(ax(2), lab, 'Location', 'southeast', 'Box', 'off');
xm = [95 75 55];
for k = 1:3, mark(ax(2), xm(k), err(k), sprintf('%.3g %%', err(k)), -0.03, 0.09, cols{k}); end
ttl(f, 'Q5.8  30 A in a 2 m\Omega shunt: 1.8 W self-heating times the TCR becomes a gain error');
footer(f, m); exportFig(f, cfg, 'q5_8');
end

% =========================================================================
%  Q5.9  10 nF hold node next to a +15 V trace: 100 GOhm board leakage, with and without a guard
% =========================================================================
function q9(cfg)
m = newModel('q5_9_guard_ring'); T = 100;
add(m, 'V15', lib('V'), 'v0', '15'); w(m, 'V15:R1', 'GND:L1');
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['C' s], lib('C'), 'c', '10e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '2');
    w(m, ['C' s ':R1'], 'GND:L1');
    pin = oa(m, ['U' s], 'ideal', true, 'vos', 1e-3);
    w(m, ['C' s ':L1'], pin); w(m, ['U' s ':R1'], ['U' s ':L2']);
    add(m, ['Rl' s], lib('R'), 'R', '1e11'); w(m, 'V15:L1', ['Rl' s ':L1']);
    if k == 1
        w(m, ['Rl' s ':R1'], ['C' s ':L1']);
    else
        w(m, ['Rl' s ':R1'], ['U' s ':R1']);
        add(m, ['Rg' s], lib('R'), 'R', '1e11'); w(m, ['U' s ':R1'], ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['C' s ':L1']);
    end
    vMeas(m, ['v' s], ['C' s ':L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '0.1');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
va = sig(o, 'va'); vb = sig(o, 'vb');
ra = (interp1(va.t, va.y, 10) - 2)/10; rb = (vb.y(end) - 2)/T;
fprintf('unguarded %.2f mV/s (I = %.1f pA), guarded %.3f uV/s (I = %.1f fA); end %.3f V / %.6f V\n', 1e3*ra, 1e12*ra*10e-9, 1e6*rb, 1e15*rb*10e-9, va.y(end), vb.y(end));
[f, ax] = newFig(2, [1 1]);
plot(ax(1), va.t, va.y, 'Color', C('red')); xlim(ax(1), [0 100]); ylim(ax(1), [1.8 3.6]); ylabel(ax(1), 'V_{hold} (V)');
legend(ax(1), {'no guard: 100 G\Omega of board leakage to the +15 V trace'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 50, interp1(va.t, va.y, 50), sprintf('+%.1f mV/s  (%.0f pA into 10 nF)', 1e3*ra, 1e12*ra*10e-9), 0.04, -0.25, C('red'));
plot(ax(2), vb.t, 1e6*(vb.y - 2), 'Color', C('blue')); xlim(ax(2), [0 100]); ylim(ax(2), [-20 120]);
ylabel(ax(2), '\DeltaV_{hold} (µV)'); xlabel(ax(2), 'time (s)');
legend(ax(2), {'guard ring driven by a follower: same leakage now lands on the guard'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(2), 50, 1e6*(interp1(vb.t, vb.y, 50) - 2), sprintf('+%.1f µV/s: only V_{OS} = 1 mV across the guard gap (%.0f fA)', 1e6*rb, 1e15*rb*10e-9), 0.03, -0.3, C('blue'));
ttl(f, 'Q5.9  High-impedance node next to a +15 V trace: board leakage with and without a driven guard');
footer(f, m); exportFig(f, cfg, 'q5_9');
end

% =========================================================================
%  Q5.10  Switch charge injection (5 pC) into the hold capacitor: the pedestal
% =========================================================================
function q10(cfg)
m = newModel('q5_10_charge_injection'); T = 30e-6;
add(m, 'Vin', lib('V'), 'v0', '1'); w(m, 'Vin:R1', 'GND:L1');
add(m, 'S', lib('SW'), 'R_closed', '100', 'G_open', '1e-12');
add(m, 'Ch', lib('C'), 'c', '1e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '1');
add(m, 'Cj', lib('C'), 'c', '0.333e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '14');
add(m, 'Vg', lib('CV')); w(m, 'Vg:R2', 'GND:L1');
w(m, 'Vin:L1', 'S:L1'); w(m, 'S:R2', 'Ch:L1'); w(m, 'Ch:R1', 'GND:L1');
w(m, 'Vg:L1', 'Cj:L1'); w(m, 'Cj:R1', 'Ch:L1');
drive(m, 'vg', 'Vg:R1', [0 15; 10e-6 15; 10.02e-6 0; T 0], 'V');
drive(m, 'sw', 'S:R1', [0 1; 10e-6 1; 10e-6 + 1e-10 0; T 0], '1');
vMeas(m, 'v', 'Ch:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-9');
ch = [100e-12 1e-9 10e-9]; res = cell(1, 3); ped = zeros(1, 3);
for k = 1:3
    set_param([m '/Ch'], 'c', sprintf('%.6g', ch(k)));
    o = sim(m); res{k} = sig(o, 'v'); ped(k) = res{k}.y(end) - 1;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('pedestal: 100p %.2f mV, 1n %.3f mV, 10n %.4f mV\n', 1e3*ped);
[f, ax] = newFig(1, 1.6);
cols = {C('red'), C('orange'), C('blue')};
for k = 1:3, plot(ax, res{k}.t*1e6, 1e3*(res{k}.y - 1), 'Color', cols{k}); end
xlim(ax, [5 30]); ylim(ax, [-60 10]); ylabel(ax, 'V_{hold} - 1 V (mV)'); xlabel(ax, 'time (µs): switch opens at 10 µs, gate swings 15 V \rightarrow 0 V');
legend(ax, {'C_H = 100 pF', 'C_H = 1 nF', 'C_H = 10 nF'}, 'Location', 'east', 'Box', 'off');
xm = [14 18 22];
for k = 1:3, mark(ax, xm(k), 1e3*ped(k), sprintf('%.3g mV = -5 pC / C_H', 1e3*ped(k)), 0.02, 0.12, cols{k}); end
ttl(f, 'Q5.10  Hold switch opening: 5 pC of gate charge lands on the hold capacitor as a pedestal');
footer(f, m); exportFig(f, cfg, 'q5_10');
end

% =========================================================================
%  Q5.11  Inverting x(-100), Rf = 1 MOhm: bias-current offset and the compensation resistor
% =========================================================================
function q11(cfg)
m = newModel('q5_11_bias_current_comp'); T = 4e-3;
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
drive(m, 'vin', 'Vin:R1', [0 0; 2e-3 0; 2e-3 + 1e-6 0.01; T 0.01], 'V');
add(m, 'Rin', lib('R'), 'R', '10e3'); add(m, 'Rf', lib('R'), 'R', '1e6'); add(m, 'Rc', lib('R'), 'R', '1e-3');
pin = oa(m, 'U', 'ideal', true);
w(m, 'Vin:L1', 'Rin:L1'); w(m, 'Rin:R1', 'U:L2'); w(m, 'U:L2', 'Rf:L1'); w(m, 'Rf:R1', 'U:R1');
w(m, pin, 'Rc:L1'); w(m, 'Rc:R1', 'GND:L1');
cs(m, 'Ibp', pin, 0, T); cs(m, 'Ibn', 'U:L2', 0, T);
vMeas(m, 'vo', 'U:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
hws = get_param(m, 'ModelWorkspace');
cases = {'bipolar, I_B = 50 nA, + input grounded', 1e-3, 55e-9, 45e-9; ...
         'bipolar, R_c = R_{in} || R_f = 9.9 k\Omega on + input', 9.9e3, 55e-9, 45e-9; ...
         'CMOS input, I_B = 1 pA', 1e-3, 1e-12, 1e-12};
res = cell(1, 3); off = zeros(1, 3); sig1 = off;
for k = 1:3
    set_param([m '/Rc'], 'R', sprintf('%g', cases{k, 2}));
    assignin(hws, 'u_Ibp', [0 -cases{k, 3}; T -cases{k, 3}]); assignin(hws, 'u_Ibn', [0 -cases{k, 4}; T -cases{k, 4}]);
    o = sim(m); res{k} = sig(o, 'vo'); off(k) = interp1(res{k}.t, res{k}.y, 1.9e-3); sig1(k) = res{k}.y(end);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('output offset: %.3f mV, %.3f mV, %.4f mV; with 10 mV in: %.4f %.4f %.4f V\n', 1e3*off, sig1);
[f, ax] = newFig(2, [1 1]);
cols = {C('red'), C('blue'), C('green')};
for k = 1:3, plot(ax(1), res{k}.t*1e3, 1e3*res{k}.y, 'Color', cols{k}); end
xlim(ax(1), [0 1.9]); ylim(ax(1), [-30 110]); ylabel(ax(1), 'V_{out}, input 0 V (mV)');
legend(ax(1), cases(:, 1), 'Location', 'northeast', 'Box', 'off');
mark(ax(1), 1, 1e3*off(1), sprintf('%+.1f mV = I_{B-} \\times R_f', 1e3*off(1)), -0.05, -0.2, cols{1});
mark(ax(1), 0.6, 1e3*off(2), sprintf('%+.1f mV = I_{OS} \\times R_f', 1e3*off(2)), 0.05, -0.18, cols{2});
mark(ax(1), 0.3, 1e3*off(3), sprintf('%.4f mV', 1e3*off(3)), 0.05, 0.2, cols{3});
for k = 1:3, plot(ax(2), res{k}.t*1e3, res{k}.y, 'Color', cols{k}); end
xlim(ax(2), [1.5 4]); ylim(ax(2), [-1.1 0.15]); ylabel(ax(2), 'V_{out} (V)'); xlabel(ax(2), 'time (ms): 10 mV applied at 2 ms (ideal output -1.000 V)');
mark(ax(2), 3.5, sig1(1), sprintf('%.4f V', sig1(1)), -0.04, 0.3, cols{1});
mark(ax(2), 3, sig1(2), sprintf('%.4f V', sig1(2)), -0.04, 0.45, cols{2});
mark(ax(2), 2.5, sig1(3), sprintf('%.4f V', sig1(3)), -0.04, 0.6, cols{3});
ttl(f, 'Q5.11  Inverting amplifier 10 k\Omega / 1 M\Omega: output offset from bias current, with and without R_c');
footer(f, m); exportFig(f, cfg, 'q5_11');
end

% =========================================================================
%  Q5.12  Vos = 1 mV, gain 1000: grounded input reads 1 V; inverting, non-inverting, AC-coupled Rg
% =========================================================================
function q12(cfg)
m = newModel('q5_12_offset_noise_gain'); T = 6e-3;
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
t = linspace(0, T, 6001)'; drive(m, 'vin', 'Vin:R1', [t 1e-3*sin(2*pi*1e3*t)], 'V');
% a: non-inverting 1 + 1M/1k
pa = oa(m, 'Ua', 'ideal', true, 'vos', 1e-3); w(m, 'Vin:L1', pa);
add(m, 'Rfa', lib('R'), 'R', '999e3'); add(m, 'Rga', lib('R'), 'R', '1e3');
w(m, 'Ua:R1', 'Rfa:L1'); w(m, 'Rfa:R1', 'Ua:L2'); w(m, 'Ua:L2', 'Rga:L1'); w(m, 'Rga:R1', 'GND:L1');
% b: inverting -1M/1k (Vos source on the grounded + input)
pb = oa(m, 'Ub', 'ideal', true, 'vos', 1e-3); w(m, pb, 'GND:L1');
add(m, 'Rib', lib('R'), 'R', '1e3'); add(m, 'Rfb', lib('R'), 'R', '1e6');
w(m, 'Vin:L1', 'Rib:L1'); w(m, 'Rib:R1', 'Ub:L2'); w(m, 'Ub:L2', 'Rfb:L1'); w(m, 'Rfb:R1', 'Ub:R1');
% c: non-inverting with 100 uF in series with Rg (DC gain 1)
pc = oa(m, 'Uc', 'ideal', true, 'vos', 1e-3); w(m, 'Vin:L1', pc);
add(m, 'Rfc', lib('R'), 'R', '999e3'); add(m, 'Rgc', lib('R'), 'R', '1e3');
add(m, 'Cgc', lib('C'), 'c', '100e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '1e-3');
w(m, 'Uc:R1', 'Rfc:L1'); w(m, 'Rfc:R1', 'Uc:L2'); w(m, 'Uc:L2', 'Rgc:L1'); w(m, 'Rgc:R1', 'Cgc:L1'); w(m, 'Cgc:R1', 'GND:L1');
vMeas(m, 'va', 'Ua:R1', 'GND:L1'); vMeas(m, 'vb', 'Ub:R1', 'GND:L1'); vMeas(m, 'vc', 'Uc:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-6');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v = {sig(o, 'va'), sig(o, 'vb'), sig(o, 'vc')}; dc = zeros(1, 3); pk = dc;
for k = 1:3, z = v{k}.t > 2e-3; dc(k) = mean(v{k}.y(z)); pk(k) = (max(v{k}.y(z)) - min(v{k}.y(z)))/2; end
fprintf('DC: %.4f %.4f %.5f V; amplitude %.3f %.3f %.3f V\n', dc, pk);
[f, ax] = newFig(1, 1.8);
cols = {C('red'), C('orange'), C('blue')};
for k = 1:3, plot(ax, v{k}.t*1e3, v{k}.y, 'Color', cols{k}); end
yline(ax, 0, ':', 'Color', C('gray'));
xlim(ax, [2 6]); ylim(ax, [-1.3 2.8]); ylabel(ax, 'V_{out} (V)'); xlabel(ax, 'time (ms): 1 mV peak, 1 kHz input; op-amp V_{OS} = 1 mV');
legend(ax, {'non-inverting, 1 + 999k/1k', 'inverting, -1M/1k (same noise gain 1001)', 'non-inverting, 100 µF in series with R_g'}, 'Location', 'northeast', 'Box', 'off');
mark(ax, 2.5, dc(1), sprintf('DC %.3f V (V_{OS} \\times 1001)', dc(1)), 0.02, 0.17, cols{1});
mark(ax, 3.5, dc(2), sprintf('DC %.3f V', dc(2)), 0.02, -0.12, cols{2});
mark(ax, 4.5, dc(3), sprintf('DC %.1f mV: only V_{OS} \\times 1', 1e3*dc(3)), 0.02, -0.25, cols{3});
ttl(f, 'Q5.12  1 mV offset at gain 1000: the noise gain multiplies V_{OS}, whatever the signal gain or sign');
footer(f, m); exportFig(f, cfg, 'q5_12');
end

% =========================================================================
%  Q5.13  Gain-100 amplifier on a rail with 100 mV ripple: PSRR at 100 Hz vs 100 kHz, RC rail filter
% =========================================================================
function q13(cfg)
m = newModel('q5_13_psrr_ripple');
add(m, 'Vr', lib('CV')); w(m, 'Vr:R2', 'GND:L1');
add(m, 'Rflt', lib('R'), 'R', '1e-3'); add(m, 'Cflt', lib('C'), 'c', '10e-6', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '5');
add(m, 'Rq', lib('R'), 'R', '1e3');
w(m, 'Vr:L1', 'Rflt:L1'); w(m, 'Rflt:R1', 'Cflt:L1'); w(m, 'Cflt:R1', 'GND:L1'); w(m, 'Rflt:R1', 'Rq:L1'); w(m, 'Rq:R1', 'GND:L1');
drive(m, 'vr', 'Vr:R1', [0 5; 1 5], 'V');
vMeas(m, 'rail', 'Rflt:R1', 'GND:L1');
add(m, 'Bias', 'simulink/Math Operations/Bias', 'Bias', '-5'); add_line(m, 'PS2S_rail/1', 'Bias/1');
w1 = 2*pi*100; w2 = 2*pi*10e6;
add(m, 'PSRR', 'simulink/Continuous/Transfer Fcn', 'Numerator', sprintf('[%g %g]', 1e-5/w1, 1e-5), 'Denominator', sprintf('[%g 1]', 1/w2));
add_line(m, 'Bias/1', 'PSRR/1');
add(m, 'S2PS_e', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V'); add_line(m, 'PSRR/1', 'S2PS_e/1');
add(m, 'Verr', lib('CV')); w(m, 'S2PS_e:R1', 'Verr:R1');
pin = oa(m, 'U', 'ideal', true);
w(m, 'Verr:R2', 'GND:L1'); w(m, 'Verr:L1', pin);
add(m, 'Rf', lib('R'), 'R', '99e3'); add(m, 'Rg', lib('R'), 'R', '1e3');
w(m, 'U:R1', 'Rf:L1'); w(m, 'Rf:R1', 'U:L2'); w(m, 'U:L2', 'Rg:L1'); w(m, 'Rg:R1', 'GND:L1');
vMeas(m, 'vo', 'U:R1', 'GND:L1');
hws = get_param(m, 'ModelWorkspace');
fr = [100 100e3 100e3]; rf = [1e-3 1e-3 10]; res = cell(1, 3); rr = res; amp = zeros(1, 3); ramp = amp;
for k = 1:3
    T = 30/fr(k) + 2e-3*(k == 3); t = linspace(0, T, 30*200 + 1)';
    assignin(hws, 'u_vr', [t 5 + 0.1*sin(2*pi*fr(k)*t)]);
    set_param([m '/Rflt'], 'R', sprintf('%g', rf(k)));
    setSim(m, T, 'MaxStep', sprintf('%.12g', 1/fr(k)/200));
    o = sim(m); res{k} = sig(o, 'vo'); rr{k} = sig(o, 'rail');
    z = res{k}.t > T - 5/fr(k);
    amp(k) = (max(res{k}.y(z)) - min(res{k}.y(z)))/2; ramp(k) = (max(rr{k}.y(z)) - min(rr{k}.y(z)))/2;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('rail ripple pk: %.4f %.4f %.4f V; output ripple pk: %.4f mV, %.3f mV, %.3f mV\n', ramp, 1e3*amp);
[f, ax] = newFig(2, [1 1]);
z = res{1}.t > res{1}.t(end) - 3/100;
plot(ax(1), (res{1}.t(z) - res{1}.t(end) + 3/100)*1e3, 1e3*res{1}.y(z), 'Color', C('green'));
xlim(ax(1), [0 30]); ylim(ax(1), [-1.5 1.5]); ylabel(ax(1), 'V_{out} (mV)'); xlabel(ax(1), 'time (ms): 100 mV, 100 Hz ripple on the rail (PSRR 97 dB)');
mark(ax(1), 2.5, 1e3*amp(1), sprintf('%.2f mV peak at the output', 1e3*amp(1)), 0.03, 0.12, C('green'));
cq = {[], C('red'), C('blue')};
for k = 2:3
    z = res{k}.t > res{k}.t(end) - 3e-5;
    plot(ax(2), (res{k}.t(z) - res{k}.t(end) + 3e-5)*1e6, 1e3*res{k}.y(z), 'Color', cq{k});
end
xlim(ax(2), [0 30]); ylim(ax(2), [-150 260]); ylabel(ax(2), 'V_{out} (mV)'); xlabel(ax(2), 'time (µs): 100 mV, 100 kHz ripple (PSRR only 40 dB at 100 kHz)');
legend(ax(2), {'op-amp straight on the switching rail', 'rail filtered by 10 \Omega + 10 µF'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(2), 10, 1e3*amp(2), sprintf('%.0f mV peak', 1e3*amp(2)), 0.03, 0.08, C('red'));
mark(ax(2), 21, 1e3*amp(3), sprintf('%.2f mV peak (rail ripple %.1f mV)', 1e3*amp(3), 1e3*ramp(3)), -0.03, -0.22, C('blue'));
ttl(f, 'Q5.13  Gain-100 stage, grounded input, 100 mV ripple on its supply: PSRR falls 20 dB/decade');
footer(f, m); exportFig(f, cfg, 'q5_13');
end

% =========================================================================
%  Q5.14  1 MOhm source into a follower: input + board capacitance sets the bandwidth
% =========================================================================
function q14(cfg)
m = newModel('q5_14_input_capacitance'); T = 200e-6;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 10e-6 0; 10e-6 + 1e-9 1; T 1], 'V');
add(m, 'Rs', lib('R'), 'R', '1e6'); add(m, 'Cin', lib('C'), 'c', '3e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
w(m, 'Vs:L1', 'Rs:L1'); w(m, 'Rs:R1', 'Cin:L1'); w(m, 'Cin:R1', 'GND:L1');
pin = oa(m, 'U', 'A', 1e5, 'f', 100, 'sr', 20e6, 'vmin', -5, 'vmax', 5);
w(m, 'Rs:R1', pin); w(m, 'U:R1', 'U:L2');
vMeas(m, 'vo', 'U:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '5e-8');
cc = [3e-12 13e-12 33e-12]; res = cell(1, 3); tr = zeros(1, 3);
for k = 1:3
    set_param([m '/Cin'], 'c', sprintf('%g', cc(k)));
    o = sim(m); res{k} = sig(o, 'vo');
    tr(k) = res{k}.t(find(res{k}.y > 0.9, 1)) - res{k}.t(find(res{k}.y > 0.1, 1));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('10-90 rise: %.2f us, %.2f us, %.2f us -> f3dB %.1f %.1f %.1f kHz\n', 1e6*tr, 0.35./tr/1e3);
[f, ax] = newFig(1, 1.6);
cols = {C('green'), C('blue'), C('red')};
for k = 1:3, plot(ax, (res{k}.t - 10e-6)*1e6, res{k}.y, 'Color', cols{k}); end
xlim(ax, [-5 150]); ylim(ax, [-0.05 1.15]); ylabel(ax, 'follower output (V)'); xlabel(ax, 'time after a 1 V step from a 1 M\Omega source (µs)');
legend(ax, {'op-amp input only, 3 pF (or a driven guard)', '+ 10 pF of trace, pad and ESD diode', '+ 30 pF: 10 cm of trace next to a plane'}, 'Location', 'southeast', 'Box', 'off');
for k = 1:3
    t50 = res{k}.t(find(res{k}.y > 0.632, 1)) - 10e-6;
    mark(ax, t50*1e6, 0.632, sprintf('t_r = %.1f µs, f_{3dB} = %.0f kHz', 1e6*tr(k), 0.35/tr(k)/1e3), 0.04, -0.12 - 0.12*(k - 1), cols{k});
end
ttl(f, 'Q5.14  1 M\Omega sensor into a follower: a few picofarads of board capacitance set the bandwidth');
footer(f, m); exportFig(f, cfg, 'q5_14');
end

% =========================================================================
%  Q5.15  Follower swept 0 -> 10 V: CMRR turns common-mode voltage into an input offset
% =========================================================================
function q15(cfg)
m = newModel('q5_15_cmrr_follower'); T = 10e-3;
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
t = linspace(0, T, 1001)'; vin = 10*t/T;
drive(m, 'vin', 'Vin:R1', [t vin], 'V');
add(m, 'Ve', lib('CV')); drive(m, 've', 'Ve:R1', [t 25e-6 + vin/10^(80/20)], 'V');
pin = oa(m, 'U', 'ideal', true);
w(m, 'Vin:L1', 'Ve:R2'); w(m, 'Ve:L1', pin); w(m, 'U:R1', 'U:L2');
vMeas(m, 'vo', 'U:R1', 'GND:L1'); vMeas(m, 'vi', 'Vin:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
hws = get_param(m, 'ModelWorkspace'); cm = [80 100 120]; res = cell(1, 3); e10 = zeros(1, 3);
for k = 1:3
    assignin(hws, 'u_ve', [t 25e-6 + vin/10^(cm(k)/20)]);
    o = sim(m); a = sig(o, 'vo'); b = sig(o, 'vi');
    res{k} = struct('x', b.y, 'e', a.y - interp1(b.t, b.y, a.t)); e10(k) = res{k}.e(end);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('error at 10 V: %.1f uV, %.1f uV, %.2f uV\n', 1e6*e10);
[f, ax] = newFig(1, 1.6);
cols = {C('red'), C('orange'), C('green')};
for k = 1:3, plot(ax, res{k}.x, 1e6*res{k}.e, 'Color', cols{k}); end
xlim(ax, [0 10]); ylim(ax, [0 1200]); ylabel(ax, 'V_{out} - V_{in} (µV)'); xlabel(ax, 'input = common-mode voltage (V)');
legend(ax, {'CMRR 80 dB', 'CMRR 100 dB', 'CMRR 120 dB'}, 'Location', 'northwest', 'Box', 'off');
xm = [10 10 7]; dy = [0.08 0.12 0.2];
for k = 1:3, mark(ax, xm(k), 1e6*interp1(res{k}.x, res{k}.e, xm(k)), sprintf('%.0f µV at %g V (%.0f ppm gain error)', 1e6*interp1(res{k}.x, res{k}.e, xm(k)), xm(k), (e10(k) - 25e-6)/10*1e6), -0.04, dy(k), cols{k}); end
mark(ax, 0, 25, 'V_{OS} = 25 µV at 0 V', 0.05, 0.12, C('dark'));
ttl(f, 'Q5.15  Unity-gain follower swept 0-10 V: CMRR adds V_{CM}/CMRR to the offset (a gain error)');
footer(f, m); exportFig(f, cfg, 'q5_15');
end

% =========================================================================
%  Q5.16  Slew rate 0.5 V/us, 10 V peak sine at 5 kHz and 20 kHz: full-power bandwidth
% =========================================================================
function q16(cfg)
m = newModel('q5_16_slew_rate');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 1 0], 'V');
pin = oa(m, 'U', 'A', 1e5, 'f', 10, 'sr', 0.5e6, 'vmin', -14, 'vmax', 14, 'rout', 10);
w(m, 'Vs:L1', pin); w(m, 'U:R1', 'U:L2');
add(m, 'RL', lib('R'), 'R', '10e3'); w(m, 'U:R1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vMeas(m, 'vo', 'U:R1', 'GND:L1'); vMeas(m, 'vi', 'Vs:L1', 'GND:L1');
hws = get_param(m, 'ModelWorkspace'); fr = [5e3 20e3]; res = cell(2, 2); amp = zeros(1, 2); thd = amp;
for k = 1:2
    T = 10/fr(k); t = linspace(0, T, 4001)';
    assignin(hws, 'u_vs', [t 10*sin(2*pi*fr(k)*t)]);
    setSim(m, T, 'MaxStep', sprintf('%.12g', 1/fr(k)/1000));
    o = sim(m); res{k, 1} = sig(o, 'vi'); res{k, 2} = sig(o, 'vo');
    tt = linspace(T - 4/fr(k), T, 4096 + 1)'; tt(end) = []; y = interp1(res{k, 2}.t, res{k, 2}.y, tt);
    Y = abs(fft(y))/numel(y)*2; amp(k) = Y(5); thd(k) = sqrt(sum(Y(9:4:41).^2))/Y(5);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('fundamental: 5k %.3f V (THD %.2f %%), 20k %.3f V (THD %.1f %%); FPBW = %.1f kHz\n', amp(1), 100*thd(1), amp(2), 100*thd(2), 0.5e6/(2*pi*10)/1e3);
[f, ax] = newFig(2, [1 1]);
cq = {C('green'), C('red')};
for k = 1:2
    T = 10/fr(k); z = res{k, 2}.t > T - 2/fr(k); zi = res{k, 1}.t > T - 2/fr(k);
    plot(ax(k), (res{k, 1}.t(zi) - T + 2/fr(k))*1e6, res{k, 1}.y(zi), ':', 'Color', C('gray'), 'LineWidth', 1.2);
    plot(ax(k), (res{k, 2}.t(z) - T + 2/fr(k))*1e6, res{k, 2}.y(z), 'Color', cq{k});
    ylim(ax(k), [-13 16]); ylabel(ax(k), 'V (V)'); xlim(ax(k), [0 2e6/fr(k)]);
end
xlabel(ax(2), 'time (µs)');
legend(ax(1), {'input, 10 V peak', 'follower output'}, 'Location', 'northeast', 'Box', 'off', 'Orientation', 'horizontal');
text(ax(1), 5, 13.5, sprintf('5 kHz: needs 0.31 V/µs < 0.5 V/µs; clean, THD %.2f %%', 100*thd(1)), 'Color', C('green'), 'FontSize', 8.5);
text(ax(2), 2, 13.5, sprintf('20 kHz: needs 1.26 V/µs; output slews at 0.5 V/µs: triangle, %.2f V fundamental, THD %.0f %%', amp(2), 100*thd(2)), 'Color', C('red'), 'FontSize', 8.5);
ttl(f, 'Q5.16  Follower with SR = 0.5 V/µs: full-power bandwidth SR/(2\piV_p) = 8 kHz for 10 V peak');
footer(f, m); exportFig(f, cfg, 'q5_16');
end

% =========================================================================
%  Q5.17  Gain-10 stage, 0 -> 5 V step: settling to 1 %, 0.1 %, 0.01 % for GBW 1 MHz and 10 MHz
% =========================================================================
function q17(cfg)
m = newModel('q5_17_settling_time'); T = 30e-6;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 1e-6 0; 1e-6 + 1e-9 0.5; T 0.5], 'V');
pin = oa(m, 'U', 'A', 1e5, 'f', 10, 'sr', 10e6, 'vmin', -14, 'vmax', 14, 'rout', 10);
w(m, 'Vs:L1', pin);
add(m, 'Rf', lib('R'), 'R', '9e3'); add(m, 'Rg', lib('R'), 'R', '1e3');
w(m, 'U:R1', 'Rf:L1'); w(m, 'Rf:R1', 'U:L2'); w(m, 'U:L2', 'Rg:L1'); w(m, 'Rg:R1', 'GND:L1');
vMeas(m, 'vo', 'U:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-9', 'RelTol', '1e-8');
fp = [10 100]; res = cell(1, 2); ts = zeros(2, 3); fin = zeros(1, 2);
for k = 1:2
    set_param([m '/U'], 'f', num2str(fp(k)));
    o = sim(m); s = sig(o, 'vo'); res{k} = s; fin(k) = s.y(end);
    e = abs(s.y - fin(k))/fin(k); lv = [1e-2 1e-3 1e-4];
    for j = 1:3, ts(k, j) = s.t(find(e > lv(j), 1, 'last')) - 1e-6; end
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('final %.5f / %.5f V; settle 1/0.1/0.01 %%: GBW1M %.2f %.2f %.2f us; GBW10M %.2f %.2f %.2f us\n', fin, 1e6*ts(1, :), 1e6*ts(2, :));
[f, ax] = newFig(2, [0.8 1.3]);
cols = {C('red'), C('blue')};
for k = 1:2, plot(ax(1), (res{k}.t - 1e-6)*1e6, res{k}.y, 'Color', cols{k}); end
xlim(ax(1), [-1 25]); ylim(ax(1), [-0.5 6]); ylabel(ax(1), 'V_{out} (V)');
legend(ax(1), {'GBW 1 MHz (closed-loop f_{3dB} 100 kHz)', 'GBW 10 MHz (1 MHz)'}, 'Location', 'southeast', 'Box', 'off');
for k = 1:2
    e = abs(res{k}.y - fin(k))/fin(k); z = res{k}.t > 1e-6;
    semilogy(ax(2), (res{k}.t(z) - 1e-6)*1e6, 100*max(e(z), 1e-6), 'Color', cols{k});
end
set(ax(2), 'YScale', 'log'); xlim(ax(2), [-1 25]); ylim(ax(2), [1e-3 200]);
ylabel(ax(2), '|error| (% of final)'); xlabel(ax(2), 'time after the input step (µs)');
for yl = [1 0.1 0.01], yline(ax(2), yl, ':', 'Color', C('gray')); end
text(ax(2), 22, 1.5, '1 %', 'Color', C('gray'), 'FontSize', 8); text(ax(2), 22, 0.15, '0.1 %', 'Color', C('gray'), 'FontSize', 8); text(ax(2), 22, 0.015, '0.01 %', 'Color', C('gray'), 'FontSize', 8);
mark(ax(2), 1e6*ts(1, 3), 0.01, sprintf('GBW 1 MHz: %.1f / %.1f / %.1f µs', 1e6*ts(1, :)), 0.03, 0.3, cols{1});
mark(ax(2), 1e6*ts(2, 3), 0.01, sprintf('GBW 10 MHz: %.2f / %.2f / %.2f µs (slew-limited start)', 1e6*ts(2, :)), 0.03, 0.55, cols{2});
ttl(f, 'Q5.17  Gain-10 stage stepping to 5 V: settling time to 1 %, 0.1 % and 0.01 %');
footer(f, m); exportFig(f, cfg, 'q5_17');
end

% =========================================================================
%  Q5.18  Class-B (dead-band) output stage: crossover distortion outside / inside the loop / biased
% =========================================================================
function q18(cfg)
m = newModel('q5_18_crossover_distortion'); T = 3e-3;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
t = linspace(0, T, 6001)'; drive(m, 'vs', 'Vs:R1', [t sin(2*pi*1e3*t)], 'V');
add(m, 'Vm', lib('V'), 'v0', '15'); w(m, 'Vm:L1', 'GND:L1');
nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    pin = oa(m, ['U' s], 'A', 1e5, 'f', 10, 'sr', 0.5e6, 'vmin', -14, 'vmax', 14, 'rout', 10);
    w(m, 'Vs:L1', pin);
    add(m, ['Dp' s], lib('D'), 'Vf', '0.6', 'Ron', '0.5', 'Goff', '1e-9');
    add(m, ['Dn' s], lib('D'), 'Vf', '0.6', 'Ron', '0.5', 'Goff', '1e-9');
    add(m, ['RL' s], lib('R'), 'R', '1e3');
    w(m, ['U' s ':R1'], ['Dp' s ':L1']); w(m, ['Dp' s ':R1'], ['RL' s ':L1']);
    w(m, ['RL' s ':L1'], ['Dn' s ':L1']); w(m, ['Dn' s ':R1'], ['U' s ':R1']); w(m, ['RL' s ':R1'], 'GND:L1');
    if k == 1, w(m, ['U' s ':R1'], ['U' s ':L2']); else, w(m, ['RL' s ':L1'], ['U' s ':L2']); end
    if k == 3
        add(m, ['Rb' s], lib('R'), 'R', '4.7e3'); w(m, ['RL' s ':L1'], ['Rb' s ':L1']); w(m, ['Rb' s ':R1'], 'Vm:R1');
    end
    vMeas(m, ['v' s], ['RL' s ':L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '5e-8');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v = {sig(o, 'va'), sig(o, 'vb'), sig(o, 'vc')}; thd = zeros(1, 3); pk = thd;
for k = 1:3
    tt = linspace(1e-3, 3e-3, 4097)'; tt(end) = []; y = interp1(v{k}.t, v{k}.y, tt);
    Y = abs(fft(y))/numel(y)*2; thd(k) = sqrt(sum(Y(5:2:41).^2))/Y(3); pk(k) = Y(3);
end
fprintf('THD: outside loop %.1f %%, inside loop %.2f %%, biased %.3f %%; fundamentals %.3f %.3f %.3f V\n', 100*thd, pk);
[f, ax] = newFig(2, [1.2 1]);
cols = {C('red'), C('orange'), C('blue')};
for k = 1:3, plot(ax(1), v{k}.t*1e3, v{k}.y, 'Color', cols{k}); end
plot(ax(1), t*1e3, sin(2*pi*1e3*t), ':', 'Color', C('gray'), 'LineWidth', 1);
xlim(ax(1), [1 3]); ylim(ax(1), [-2.4 1.3]); ylabel(ax(1), 'V_{load} (V)');
legend(ax(1), {sprintf('diodes outside the loop: THD %.0f %%', 100*thd(1)), sprintf('inside the loop (SR 0.5 V/µs): THD %.1f %%', 100*thd(2)), ...
    sprintf('inside + 4.7 k\\Omega bias to -15 V: THD %.2f %%', 100*thd(3)), 'input'}, 'Location', 'south', 'Box', 'off', 'NumColumns', 2);
for k = 2:3, plot(ax(2), (v{k}.t - 2e-3)*1e6, v{k}.y, 'Color', cols{k}); end
xlim(ax(2), [-20 30]); ylim(ax(2), [-0.15 0.2]); ylabel(ax(2), 'V_{load} (V)'); xlabel(ax(2), 'time around the zero crossing at 2 ms (µs)');
zz = v{2}.t > 1.99e-3 & v{2}.t < 2.03e-3; ee = abs(v{2}.y(zz) - sin(2*pi*1e3*v{2}.t(zz))); tz = v{2}.t(zz);
tg = tz(find(ee > 2e-3, 1, 'last')) - tz(find(ee > 2e-3, 1));
fprintf('crossover glitch (inside loop) lasts %.1f us\n', 1e6*tg);
text(ax(2), -18, 0.15, sprintf('zoom: inside the loop the load still sticks at 0 V for %.1f µs while the slow op-amp output crosses the 1.2 V dead band', 1e6*tg), 'FontSize', 8, 'Color', C('orange'));
ttl(f, 'Q5.18  1 kHz, 1 V into 1 k\Omega through a class-B (\pm0.6 V dead band) output stage');
footer(f, m); exportFig(f, cfg, 'q5_18');
end

% =========================================================================
%  Q5.19  Follower driving 10 nF of cable: ringing; 47 Ohm isolation resistor
% =========================================================================
function q19(cfg)
m = newModel('q5_19_capacitive_load'); T = 20e-6;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 2e-6 0; 2e-6 + 1e-8 1; T 1], 'V');
nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k};
    pin = oa(m, ['U' s], 'A', 1e5, 'f', 100, 'sr', 20e6, 'vmin', -14, 'vmax', 14, 'rout', 50);
    w(m, 'Vs:L1', pin); w(m, ['U' s ':R1'], ['U' s ':L2']);
    add(m, ['Ri' s], lib('R'), 'R', num2str(47*(k == 2) + 1e-3*(k ~= 2)));
    add(m, ['CL' s], lib('C'), 'c', num2str(10e-9*(k < 3) + 1e-12*(k == 3)), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, ['U' s ':R1'], ['Ri' s ':L1']); w(m, ['Ri' s ':R1'], ['CL' s ':L1']); w(m, ['CL' s ':R1'], 'GND:L1');
    vMeas(m, ['v' s], ['CL' s ':L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '5e-9');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v = {sig(o, 'va'), sig(o, 'vb'), sig(o, 'vc')}; os = zeros(1, 3); ts = os;
for k = 1:3
    os(k) = 100*(max(v{k}.y) - 1); e = abs(v{k}.y - 1); ts(k) = v{k}.t(find(e > 0.01, 1, 'last')) - 2e-6;
end
fprintf('overshoot %.1f / %.1f / %.1f %%; settle 1%% %.2f / %.2f / %.2f us\n', os, 1e6*ts);
[f, ax] = newFig(1, 1.7);
cols = {C('red'), C('blue'), C('green')};
for k = [3 1 2], plot(ax, (v{k}.t - 2e-6)*1e6, v{k}.y, 'Color', cols{k}); end
xlim(ax, [-0.5 14]); ylim(ax, [-0.1 2.0]); ylabel(ax, 'voltage at the load (V)'); xlabel(ax, 'time after a 1 V input step (µs)');
legend(ax, {'no load capacitance', '10 nF directly on the output', '10 nF behind a 47 \Omega isolation resistor'}, 'Location', 'northeast', 'Box', 'off');
mark(ax, 1e6*(v{1}.t(find(v{1}.y == max(v{1}.y), 1)) - 2e-6), max(v{1}.y), sprintf('%.0f %% overshoot, rings for %.1f µs', os(1), 1e6*ts(1)), 0.04, 0.02, cols{1});
mark(ax, 3, interp1(v{2}.t, v{2}.y, 5e-6), sprintf('no overshoot, settles to 1 %% in %.2f µs', 1e6*ts(2)), 0.04, -0.3, cols{2});
ttl(f, 'Q5.19  10 MHz op-amp (R_o = 50 \Omega) driving 10 nF: output pole inside the loop, and the fix');
footer(f, m); exportFig(f, cfg, 'q5_19');
end

% =========================================================================
%  Q5.20  Gain-100 amplifier: gain error vs frequency from finite loop gain (GBW 1 MHz vs 10 MHz)
% =========================================================================
function q20(cfg)
m = newModel('q5_20_gain_error_loop_gain');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 1 0], 'V');
add(m, 'Rd1', lib('R'), 'R', '990'); add(m, 'Rd2', lib('R'), 'R', '10');
w(m, 'Vs:L1', 'Rd1:L1'); w(m, 'Rd1:R1', 'Rd2:L1'); w(m, 'Rd2:R1', 'GND:L1');
vMeas(m, 'vi', 'Rd1:R1', 'GND:L1');
fp = [10 100]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    pin = oa(m, ['U' s], 'A', 1e5, 'f', fp(k), 'sr', 1e8, 'vmin', -14, 'vmax', 14, 'rout', 1);
    w(m, 'Rd1:R1', pin);
    add(m, ['Rf' s], lib('R'), 'R', '99e3'); add(m, ['Rg' s], lib('R'), 'R', '1e3');
    w(m, ['U' s ':R1'], ['Rf' s ':L1']); w(m, ['Rf' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], 'GND:L1');
    vMeas(m, ['vo' s], ['U' s ':R1'], 'GND:L1');
end
setSim(m, 1);
hws = get_param(m, 'ModelWorkspace'); assignin(hws, 'u_vs', [0 0; 1 0]);
fq = [10 100 1e3 3e3 10e3 30e3 100e3];
[G, P] = ac_sweep(m, fq, {'voa', 'vob'}, 30);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
E = 100*(G/100 - 1);
fprintf('f: %s\nGBW1M gain err %%: %s\nphase: %s\nGBW10M: %s\nphase: %s\n', num2str(fq), num2str(E(1, :), '%.3f '), num2str(P(1, :), '%.2f '), num2str(E(2, :), '%.3f '), num2str(P(2, :), '%.2f '));
ff = logspace(0.5, 5.3, 300); H1 = 100./(1 + 100./(1e5./(1 + 1j*ff/10))); H2 = 100./(1 + 100./(1e5./(1 + 1j*ff/100)));
[f, ax] = newFig(2, [1.2 1]); set(ax, 'XScale', 'log');
semilogx(ax(1), ff, 100*(abs(H1)/100 - 1), 'Color', [C('red') 0.4], 'LineWidth', 1); semilogx(ax(1), ff, 100*(abs(H2)/100 - 1), 'Color', [C('blue') 0.4], 'LineWidth', 1);
semilogx(ax(1), fq, E(1, :), 'o', 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w', 'MarkerSize', 6);
semilogx(ax(1), fq, E(2, :), 's', 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w', 'MarkerSize', 6);
xlim(ax(1), [3 2e5]); ylim(ax(1), [-80 5]); ylabel(ax(1), 'gain error (%)');
legend(ax(1), {'GBW 1 MHz (theory)', 'GBW 10 MHz (theory)', 'Simscape, GBW 1 MHz', 'Simscape, GBW 10 MHz'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(1), 1e3, E(1, 3), sprintf('1 kHz: %.2f %% (loop gain 10)', E(1, 3)), 0.03, -0.12, C('red'));
mark(ax(1), 10, E(1, 1), sprintf('10 Hz: %.2f %%', E(1, 1)), 0.03, -0.12, C('red'));
mark(ax(1), 1e3, E(2, 3), sprintf('1 kHz: %.2f %%', E(2, 3)), 0.03, 0.12, C('blue'));
semilogx(ax(2), ff, angle(H1)*180/pi, 'Color', [C('red') 0.4], 'LineWidth', 1); semilogx(ax(2), ff, angle(H2)*180/pi, 'Color', [C('blue') 0.4], 'LineWidth', 1);
semilogx(ax(2), fq, P(1, :), 'o', 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w', 'MarkerSize', 6);
semilogx(ax(2), fq, P(2, :), 's', 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w', 'MarkerSize', 6);
xlim(ax(2), [3 2e5]); ylim(ax(2), [-95 5]); ylabel(ax(2), 'phase (°)'); xlabel(ax(2), 'frequency (Hz)');
mark(ax(2), 1e3, P(1, 3), sprintf('%.1f° at 1 kHz', P(1, 3)), 0.03, -0.2, C('red'));
mark(ax(2), 1e3, P(2, 3), sprintf('%.1f° at 1 kHz', P(2, 3)), -0.03, -0.25, C('blue'));
ttl(f, 'Q5.20  Non-inverting gain 100 (A_{OL} = 100 dB): gain and phase error from the falling loop gain');
footer(f, m); exportFig(f, cfg, 'q5_20');
end

% =========================================================================
%  Q5.21  RRIO input-pair handover: offset step near V+ - 1.2 V (follower, 5 V single supply)
% =========================================================================
function q21(cfg)
m = newModel('q5_21_rrio_offset_crossover'); T = 10e-3;
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
t = linspace(0, T, 4001)'; drive(m, 'vin', 'Vin:R1', [t 5*t/T], 'V');
add(m, 'Ve', lib('CV')); drive(m, 've', 'Ve:R1', [t 0*t], 'V');
pin = oa(m, 'U', 'ideal', true);
w(m, 'Vin:L1', 'Ve:R2'); w(m, 'Ve:L1', pin); w(m, 'U:R1', 'U:L2');
vMeas(m, 'vo', 'U:R1', 'GND:L1'); vMeas(m, 'vi', 'Vin:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
hws = get_param(m, 'ModelWorkspace');
vosf = @(v, k) 50e-6 + (k == 1)*(-300e-6)./(1 + exp(-(v - 3.8)/0.05));
res = cell(2, 2);
for k = 1:2
    vr = 5*t/T; assignin(hws, 'u_vin', [t vr]); assignin(hws, 'u_ve', [t vosf(vr, k)]);
    o = sim(m); a = sig(o, 'vo'); b = sig(o, 'vi'); res{1, k} = struct('x', b.y, 'e', a.y - interp1(b.t, b.y, a.t));
    vs = 2.5 + 2*sin(2*pi*500*t); assignin(hws, 'u_vin', [t vs]); assignin(hws, 'u_ve', [t vosf(vs, k)]);
    o = sim(m); a = sig(o, 'vo'); b = sig(o, 'vi'); res{2, k} = struct('t', a.t, 'e', a.y - interp1(b.t, b.y, a.t), 'v', interp1(b.t, b.y, a.t));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
e1 = res{1, 1}.e; x1 = res{1, 1}.x;
lo = interp1(x1, e1, 3); hi = interp1(x1, e1, 4.5);
z = res{2, 1}.t > 4e-3; pp = max(res{2, 1}.e(z)) - min(res{2, 1}.e(z)); z2 = res{2, 2}.t > 4e-3; pp2 = max(res{2, 2}.e(z2)) - min(res{2, 2}.e(z2));
fprintf('Vos below %.1f uV, above %.1f uV, step %.0f uV; sine error p-p %.0f uV (RRIO) vs %.1f uV (zero-crossover)\n', 1e6*lo, 1e6*hi, 1e6*(hi - lo), 1e6*pp, 1e6*pp2);
[f, ax] = newFig(2, [1.1 1]);
plot(ax(1), x1, 1e6*e1, 'Color', C('red')); plot(ax(1), res{1, 2}.x, 1e6*res{1, 2}.e, 'Color', C('blue'));
xline(ax(1), 3.8, ':', 'Color', C('gray'));
xlim(ax(1), [0 5]); ylim(ax(1), [-350 150]); ylabel(ax(1), 'V_{out} - V_{in} (µV)'); xlabel(ax(1), 'input = common-mode voltage (V), supply 0 / 5 V');
legend(ax(1), {'RRIO with two input pairs (handover at V_+ - 1.2 V)', 'zero-crossover RRIO (single pair + charge pump)'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(1), 2, 1e6*interp1(x1, e1, 2), sprintf('PMOS pair: %+.0f µV', 1e6*lo), 0.0, 0.25, C('red'));
mark(ax(1), 4.5, 1e6*hi, sprintf('NMOS pair: %+.0f µV (step %.0f µV)', 1e6*hi, 1e6*(hi - lo)), -0.04, 0.3, C('red'));
plot(ax(2), (res{2, 1}.t(z) - 4e-3)*1e3, 1e6*res{2, 1}.e(z), 'Color', C('red')); plot(ax(2), (res{2, 2}.t(z2) - 4e-3)*1e3, 1e6*res{2, 2}.e(z2), 'Color', C('blue'));
xlim(ax(2), [0 4]); ylim(ax(2), [-350 150]); ylabel(ax(2), 'error (µV)'); xlabel(ax(2), 'time (ms): 0.5 V ... 4.5 V sine at 500 Hz through the follower');
text(ax(2), 0.05, 110, sprintf('RRIO: error jumps %.0f µV p-p every time the input crosses 3.8 V (distortion); zero-crossover: %.0f µV', 1e6*pp, 1e6*pp2), 'FontSize', 8, 'Color', C('dark'));
ttl(f, 'Q5.21  Rail-to-rail input follower: offset changes where the two input pairs hand over');
footer(f, m); exportFig(f, cfg, 'q5_21');
end

% =========================================================================
%  Q5.22  "Rail-to-rail" output on 5 V: how close to 0 V can it get with a load?
% =========================================================================
function q22(cfg)
m = newModel('q5_22_rro_output_floor'); T = 10e-3;
add(m, 'V5', lib('V'), 'v0', '5'); w(m, 'V5:R1', 'GND:L1');
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
drive(m, 'vin', 'Vin:R1', [0 0; T 0.6], 'V');
pin = oa(m, 'U', 'A', 1e5, 'f', 10, 'sr', 1e6, 'vmin', 0.005, 'vmax', 4.995, 'rout', 50);
w(m, 'Vin:L1', pin); w(m, 'U:R1', 'U:L2');
add(m, 'RL', lib('R'), 'R', '1e9'); w(m, 'U:R1', 'RL:L1'); w(m, 'RL:R1', 'V5:L1');
vMeas(m, 'vo', 'U:R1', 'GND:L1'); vMeas(m, 'vi', 'Vin:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
rl = [1e9 10e3 1e3]; res = cell(1, 3); fl = zeros(1, 3);
for k = 1:3
    set_param([m '/RL'], 'R', sprintf('%g', rl(k)));
    o = sim(m); a = sig(o, 'vo'); b = sig(o, 'vi'); res{k} = struct('x', interp1(b.t, b.y, a.t), 'y', a.y); fl(k) = min(a.y);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('output floor: no load %.1f mV, 10k %.1f mV, 1k %.1f mV\n', 1e3*fl);
[f, ax] = newFig(1, 1.7);
cols = {C('green'), C('orange'), C('red')};
plot(ax, [0 0.6], [0 600], ':', 'Color', C('gray'), 'LineWidth', 1);
for k = 1:3, plot(ax, 1e3*res{k}.x, 1e3*res{k}.y, 'Color', cols{k}); end
xlim(ax, [0 600]); ylim(ax, [0 650]); ylabel(ax, 'V_{out} (mV)'); xlabel(ax, 'V_{in} (mV)   (single 5 V supply, follower)');
legend(ax, {'ideal', 'no load', '10 k\Omega pull-up to 5 V (0.5 mA sink)', '1 k\Omega pull-up to 5 V (5 mA sink)'}, 'Location', 'northwest', 'Box', 'off');
for k = 1:3, mark(ax, 5, fl(k), sprintf('floor %.0f mV', 1e3*fl(k)), 0.08 + 0.12*(k - 1), 0.06 + 0.1*(k - 1), cols{k}); end
ttl(f, 'Q5.22  "Rail-to-rail output" means within V_{sat} = I_{load} \times R_{o,sat} of the rail, not at it');
footer(f, m); exportFig(f, cfg, 'q5_22');
end

% =========================================================================
%  Q5.23  Gain-2 stage on a battery rail: output headroom as the cell drops 3.0 -> 2.2 -> 1.8 V
% =========================================================================
function q23(cfg)
m = newModel('q5_23_battery_headroom'); T = 4e-3;
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
t = linspace(0, T, 4001)'; drive(m, 'vin', 'Vin:R1', [t 0.45 + 0.4*sin(2*pi*1e3*t)], 'V');
pin = oa(m, 'U', 'A', 1e5, 'f', 20, 'sr', 1e6, 'vmin', 0.01, 'vmax', 2.95, 'rout', 100);
w(m, 'Vin:L1', pin);
add(m, 'Rf', lib('R'), 'R', '10e3'); add(m, 'Rg', lib('R'), 'R', '10e3'); add(m, 'RL', lib('R'), 'R', '1e3');
w(m, 'U:R1', 'Rf:L1'); w(m, 'Rf:R1', 'U:L2'); w(m, 'U:L2', 'Rg:L1'); w(m, 'Rg:R1', 'GND:L1');
w(m, 'U:R1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vMeas(m, 'vo', 'U:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-6');
vs = [3.0 2.2 1.8]; res = cell(1, 3); pk = zeros(1, 3);
for k = 1:3
    set_param([m '/U'], 'Vmax', sprintf('%g', vs(k) - 0.05));
    o = sim(m); res{k} = sig(o, 'vo'); pk(k) = max(res{k}.y);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('output peak: 3.0V %.3f, 2.2V %.3f, 1.8V %.3f (wanted 1.700)\n', pk);
[f, ax] = newFig(1, 1.7);
cols = {C('green'), C('blue'), C('red')};
plot(ax, t*1e3, 2*(0.45 + 0.4*sin(2*pi*1e3*t)), ':', 'Color', C('gray'), 'LineWidth', 1);
for k = 1:3, plot(ax, res{k}.t*1e3, res{k}.y, 'Color', cols{k}); end
for k = 1:3, yline(ax, vs(k), '--', 'Color', [cols{k} 0.5], 'LineWidth', 0.8, 'HandleVisibility', 'off'); end
xlim(ax, [1 4]); ylim(ax, [0 4.2]); ylabel(ax, 'V_{out} (V)'); xlabel(ax, 'time (ms): 1 kHz, gain 2, 1 k\Omega load; dashed lines = supply');
legend(ax, {'ideal (0.1 ... 1.7 V)', 'V_{bat} = 3.0 V', 'V_{bat} = 2.2 V', 'V_{bat} = 1.8 V (end of life)'}, 'Location', 'northeast', 'Box', 'off', 'NumColumns', 2);
mark(ax, 1.25, pk(3), sprintf('clips at %.2f V: V_{bat} - 0.05 V - 1.7 mA \\times 100 \\Omega', pk(3)), 0.03, 0.12, cols{3});
ttl(f, 'Q5.23  Battery-powered gain stage: headroom disappears as the cell discharges');
footer(f, m); exportFig(f, cfg, 'q5_23');
end

% =========================================================================
%  Q5.24  RRIO op-amp driving a SAR ADC: 20 pF sampling-cap kickback, with and without an RC flywheel
% =========================================================================
function q24(cfg)
m = newModel('q5_24_adc_kickback'); T = 4e-6;
add(m, 'Vin', lib('V'), 'v0', '2'); w(m, 'Vin:R1', 'GND:L1');
nm = {'a', 'b', 'c'}; fpo = [20 20 200]; srv = [2e6 2e6 20e6];
for k = 1:3
    s = nm{k};
    pin = oa(m, ['U' s], 'A', 1e5, 'f', fpo(k), 'sr', srv(k), 'vmin', 0, 'vmax', 5, 'rout', 100);
    w(m, 'Vin:L1', pin); w(m, ['U' s ':R1'], ['U' s ':L2']);
    add(m, ['Rr' s], lib('R'), 'R', num2str(22*(k > 1) + 1e-3*(k == 1)));
    add(m, ['Cr' s], lib('C'), 'c', num2str(2.2e-9*(k > 1) + 1e-12*(k == 1)), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '2');
    w(m, ['U' s ':R1'], ['Rr' s ':L1']); w(m, ['Rr' s ':R1'], ['Cr' s ':L1']); w(m, ['Cr' s ':R1'], 'GND:L1');
    add(m, ['Sa' s], lib('SW'), 'R_closed', '50', 'G_open', '1e-12'); add(m, ['Sd' s], lib('SW'), 'R_closed', '10', 'G_open', '1e-12');
    add(m, ['Cs' s], lib('C'), 'c', '20e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, ['Rr' s ':R1'], ['Sa' s ':L1']); w(m, ['Sa' s ':R2'], ['Cs' s ':L1']); w(m, ['Cs' s ':R1'], 'GND:L1');
    w(m, ['Cs' s ':L1'], ['Sd' s ':L1']); w(m, ['Sd' s ':R2'], 'GND:L1');
    ta = []; td = [];
    for n = 0:3
        t0 = n*1e-6;
        ta = [ta; t0 0; t0 + 1e-9 1; t0 + 300e-9 1; t0 + 301e-9 0]; %#ok<AGROW>
        td = [td; t0 + 302e-9 0; t0 + 303e-9 1; t0 + 990e-9 1; t0 + 991e-9 0]; %#ok<AGROW>
    end
    drive(m, ['a' s], ['Sa' s ':R1'], ta, '1'); drive(m, ['d' s], ['Sd' s ':R1'], [0 0; td], '1');
    vMeas(m, ['vs' s], ['Cs' s ':L1'], 'GND:L1'); vMeas(m, ['vr' s], ['Rr' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '1e-10');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
cols = {C('red'), C('orange'), C('blue')}; lab = {'2 MHz op-amp straight to the ADC pin', '2 MHz op-amp + 22 \Omega / 2.2 nF flywheel', '20 MHz op-amp + 22 \Omega / 2.2 nF flywheel'};
e = zeros(1, 3); dip = e; vs = cell(1, 3); vr = vs; L = 5/65536;
for k = 1:3
    vs{k} = sig(o, ['vs' nm{k}]); vr{k} = sig(o, ['vr' nm{k}]);
    e(k) = interp1(vs{k}.t, vs{k}.y, 2.2995e-6) - 2; z = vr{k}.t > 2e-6 & vr{k}.t < 2.3e-6; dip(k) = 2 - min(vr{k}.y(z));
end
fprintf('end-of-acquisition error (mV): %.3f %.3f %.3f = %.1f %.1f %.2f LSB16; pin dips %.0f %.0f %.0f mV\n', 1e3*e, e/L, 1e3*dip);
[f, ax] = newFig(2, [1 1]);
for k = 1:3, plot(ax(1), (vr{k}.t - 2e-6)*1e9, vr{k}.y, 'Color', cols{k}); end
xlim(ax(1), [-50 400]); ylim(ax(1), [0.6 2.25]); ylabel(ax(1), 'ADC input pin (V)');
legend(ax(1), lab, 'Location', 'southeast', 'Box', 'off');
text(ax(1), 5, 2.15, 'acquisition starts at 0 ns: the empty 20 pF sampling capacitor is connected', 'FontSize', 8, 'Color', C('dark'));
for k = 1:3, plot(ax(2), (vs{k}.t - 2e-6)*1e9, 1e3*(vs{k}.y - 2), 'Color', cols{k}); end
yline(ax(2), 0, ':', 'Color', C('gray'));
xlim(ax(2), [200 305]); ylim(ax(2), [-6 7]); ylabel(ax(2), 'V_{sample} - 2 V (mV)'); xlabel(ax(2), 'time in the acquisition window (ns): sampling switch opens at 300 ns');
dy = [-0.3 0.12 0.35];
for k = 1:3, mark(ax(2), 299.5, 1e3*e(k), sprintf('%.2f mV = %.1f LSB at 16 bits', 1e3*e(k), e(k)/L), -0.08, dy(k), cols{k}); end
ttl(f, 'Q5.24  SAR ADC with 20 pF sampling capacitor and 300 ns acquisition: who supplies the charge?');
footer(f, m); exportFig(f, cfg, 'q5_24');
end

% =========================================================================
%  Q5.25  RRIO input bias current reverses at the pair handover: 1 MOhm source -> 1 mV step
% =========================================================================
function q25(cfg)
m = newModel('q5_25_rrio_bias_crossover'); T = 10e-3;
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
t = linspace(0, T, 4001)'; vr = 5*t/T; drive(m, 'vin', 'Vin:R1', [t vr], 'V');
add(m, 'Rs', lib('R'), 'R', '1e6');
pin = oa(m, 'U', 'ideal', true);
w(m, 'Vin:L1', 'Rs:L1'); w(m, 'Rs:R1', pin); w(m, 'U:R1', 'U:L2');
ib = 0.5e-9 - 1e-9./(1 + exp(-(vr - 3.8)/0.05));
add(m, 'Ib', lib('CI')); w(m, 'Ib:L1', 'GND:L1'); w(m, 'Ib:R2', 'Rs:R1');
drive(m, 'ib', 'Ib:R1', [t ib], 'A');
vMeas(m, 'vo', 'U:R1', 'GND:L1'); vMeas(m, 'vi', 'Vin:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
rs = [1e6 10e3]; res = cell(1, 2); st = zeros(1, 2); lo = st; hi = st;
for k = 1:2
    set_param([m '/Rs'], 'R', sprintf('%g', rs(k)));
    o = sim(m); a = sig(o, 'vo'); b = sig(o, 'vi');
    res{k} = struct('x', interp1(b.t, b.y, a.t), 'e', a.y - interp1(b.t, b.y, a.t));
    lo(k) = interp1(res{k}.x, res{k}.e, 3); hi(k) = interp1(res{k}.x, res{k}.e, 4.5); st(k) = hi(k) - lo(k);
end
if abs(lo(1)) < 1e-12 || sign(lo(1)) == sign(hi(1)), warning('check current-source polarity'); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('1M: %.3f mV below, %.3f mV above (step %.3f mV); 10k: step %.4f mV\n', 1e3*lo(1), 1e3*hi(1), 1e3*st(1), 1e3*st(2));
[f, ax] = newFig(1, 1.6);
plot(ax, res{1}.x, 1e3*res{1}.e, 'Color', C('red')); plot(ax, res{2}.x, 1e3*res{2}.e, 'Color', C('blue'));
xline(ax, 3.8, ':', 'Color', C('gray'));
xlim(ax, [0 5]); ylim(ax, [-1 1]); ylabel(ax, 'V_{out} - V_{in} (mV)'); xlabel(ax, 'input = common-mode voltage (V), 5 V supply; I_B = +0.5 nA below 3.8 V, -0.5 nA above');
legend(ax, {'1 M\Omega source resistance', '10 k\Omega source resistance'}, 'Location', 'southwest', 'Box', 'off');
mark(ax, 2, 1e3*interp1(res{1}.x, res{1}.e, 2), sprintf('%+.2f mV = -I_B R_s', 1e3*lo(1)), 0, 0.2, C('red'));
mark(ax, 4.5, 1e3*hi(1), sprintf('%+.2f mV: a %.2f mV step at the handover', 1e3*hi(1), 1e3*st(1)), -0.04, -0.2, C('red'));
mark(ax, 1, 1e3*interp1(res{2}.x, res{2}.e, 1), sprintf('10 k\\Omega: step only %.0f µV', 1e6*st(2)), 0.02, -0.2, C('blue'));
ttl(f, 'Q5.25  RRIO follower fed from 1 M\Omega: I_B reverses where the input pairs hand over');
footer(f, m); exportFig(f, cfg, 'q5_25');
end

% =========================================================================
%  Q5.26  Total input noise vs source resistance: bipolar (1 nV, 2 pA) vs JFET (5 nV, 1 fA), 10 kHz BW
% =========================================================================
function q26(cfg)
m = newModel('q5_26_noise_vs_source_r'); B = 10e3; ts = 1/(2*B); T = 0.4;
kT4 = 4*1.380649e-23*300;
add(m, 'Rs', lib('R'), 'R', '1e3');
add(m, 'Vr', lib('CV')); add(m, 'Ve', lib('CV')); add(m, 'In', lib('CI'));
pin = oa(m, 'U', 'ideal', true);
w(m, 'Vr:R2', 'GND:L1'); w(m, 'Vr:L1', 'Rs:L1'); w(m, 'Rs:R1', 'Ve:R2'); w(m, 'Ve:L1', pin);
w(m, 'In:L1', 'Rs:R1'); w(m, 'In:R2', 'GND:L1'); w(m, 'U:R1', 'U:L2');
nm = {'r', 'e', 'i'}; tgt = {'Vr:R1', 'Ve:R1', 'In:R1'}; un = {'V', 'V', 'A'};
for k = 1:3
    add(m, ['N' nm{k}], 'simulink/Sources/Band-Limited White Noise', 'Cov', '1e-20', 'Ts', num2str(ts), 'seed', num2str(1000 + 17*k));
    add(m, ['S2PS_' nm{k}], 'nesl_utility/Simulink-PS Converter', 'Unit', un{k});
    add_line(m, ['N' nm{k} '/1'], ['S2PS_' nm{k} '/1']); w(m, ['S2PS_' nm{k} ':R1'], tgt{k});
end
vMeas(m, 'vo', 'U:R1', 'GND:L1');
setSim(m, T, 'MaxStep', num2str(ts));
amps = {'bipolar: e_n 1 nV/\surdHz, i_n 2 pA/\surdHz', 1e-9, 2e-12; 'JFET: e_n 5 nV/\surdHz, i_n 1 fA/\surdHz', 5e-9, 1e-15};
rv = [100 1e3 1e4 1e5 1e6 1e7]; dens = zeros(2, numel(rv));
for a = 1:2
    for j = 1:numel(rv)
        set_param([m '/Rs'], 'R', num2str(rv(j)));
        set_param([m '/Nr'], 'Cov', sprintf('%g', kT4*rv(j)/2));
        set_param([m '/Ne'], 'Cov', sprintf('%g', amps{a, 2}^2/2)); set_param([m '/Ni'], 'Cov', sprintf('%g', amps{a, 3}^2/2));
        o = sim(m); s = sig(o, 'vo'); z = s.t > 0.01;
        dens(a, j) = std(s.y(z))/sqrt(B);
    end
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('Rs: %s\nbipolar nV/rtHz: %s\nJFET nV/rtHz: %s\nRs noise: %s\n', num2str(rv), num2str(1e9*dens(1, :), '%.2f '), num2str(1e9*dens(2, :), '%.2f '), num2str(1e9*sqrt(kT4*rv), '%.2f '));
rr = logspace(1.7, 7.3, 200);
th = @(en, in) sqrt(en^2 + kT4*rr + (in*rr).^2);
[f, ax] = newFig(1, 1.9); set(ax, 'XScale', 'log', 'YScale', 'log');
loglog(ax, rr, 1e9*sqrt(kT4*rr), ':', 'Color', C('gray'), 'LineWidth', 1.2);
loglog(ax, rr, 1e9*th(1e-9, 2e-12), 'Color', [C('red') 0.45], 'LineWidth', 1.2); loglog(ax, rr, 1e9*th(5e-9, 1e-15), 'Color', [C('blue') 0.45], 'LineWidth', 1.2);
loglog(ax, rv, 1e9*dens(1, :), 'o', 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w', 'MarkerSize', 7);
loglog(ax, rv, 1e9*dens(2, :), 's', 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w', 'MarkerSize', 7);
xlim(ax, [50 2e7]); ylim(ax, [0.5 1e5]); xlabel(ax, 'source resistance R_s (\Omega)'); ylabel(ax, 'input-referred noise (nV/\surdHz)');
legend(ax, {'R_s thermal noise alone (\surd4kTR_s)', amps{1, 1}, amps{2, 1}, 'Simscape, bipolar', 'Simscape, JFET'}, 'Location', 'southeast', 'Box', 'off');
mark(ax, 100, 1e9*dens(1, 1), sprintf('100 \\Omega: bipolar %.1f, JFET %.1f nV/\\surdHz', 1e9*dens(1, 1), 1e9*dens(2, 1)), 0.05, 0.08, C('red'));
mark(ax, 1e7, 1e9*dens(1, end), sprintf('10 M\\Omega: bipolar %.0f nV/\\surdHz (i_n R_s)', 1e9*dens(1, end)), -0.04, 0.02, C('red'));
mark(ax, 1e7, 1e9*dens(2, end), sprintf('JFET %.0f nV/\\surdHz (= R_s alone)', 1e9*dens(2, end)), -0.04, -0.12, C('blue'));
ttl(f, 'Q5.26  Op-amp noise vs source resistance: e_n wins at low R_s, i_n R_s wins at high R_s');
footer(f, m); exportFig(f, cfg, 'q5_26');
end

% =========================================================================
%  Q5.27  Measuring a 10 pA bias current: let it charge 100 pF, or read it across 1 GOhm
% =========================================================================
function q27(cfg)
m = newModel('q5_27_measure_bias_current'); T = 10;
add(m, 'Cin', lib('C'), 'c', '100e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Rin', lib('R'), 'R', '1e15');
pin = oa(m, 'U', 'ideal', true, 'vos', 0.2e-3);
w(m, pin, 'Cin:L1'); w(m, 'Cin:R1', 'GND:L1'); w(m, pin, 'Rin:L1'); w(m, 'Rin:R1', 'GND:L1');
w(m, 'U:R1', 'U:L2');
add(m, 'Ib', lib('CI')); w(m, 'Ib:L1', pin); w(m, 'Ib:R2', 'GND:L1');
drive(m, 'ib', 'Ib:R1', [0 10e-12; T 10e-12], 'A');
vMeas(m, 'vo', 'U:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '0.01');
rin = [1e15 1e9]; res = cell(1, 2);
for k = 1:2, set_param([m '/Rin'], 'R', sprintf('%g', rin(k))); o = sim(m); res{k} = sig(o, 'vo'); end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
sl = (interp1(res{1}.t, res{1}.y, 8) - interp1(res{1}.t, res{1}.y, 2))/6;
vr = res{2}.y(end);
fprintf('slope %.4f V/s -> Ib = %.2f pA; 1G: %.3f mV -> Ib = %.2f pA (after removing 0.2 mV Vos)\n', sl, 1e12*sl*100e-12, 1e3*vr, 1e12*(vr - 0.2e-3)/1e9);
[f, ax] = newFig(2, [1.1 0.9]);
plot(ax(1), res{1}.t, res{1}.y, 'Color', C('blue')); xlim(ax(1), [0 10]); ylim(ax(1), [0 1.1]); ylabel(ax(1), 'V_{out} (V)');
legend(ax(1), {'input open, only 100 pF to ground'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 5, interp1(res{1}.t, res{1}.y, 5), sprintf('slope %.3f V/s \\rightarrow I_B = C dV/dt = %.1f pA', sl, 1e12*sl*100e-12), 0.03, -0.25, C('blue'));
plot(ax(2), res{2}.t, 1e3*res{2}.y, 'Color', C('red')); xlim(ax(2), [0 10]); ylim(ax(2), [0 14]); ylabel(ax(2), 'V_{out} (mV)'); xlabel(ax(2), 'time (s)');
legend(ax(2), {'input returned through 1 G\Omega (with 100 pF)'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(2), 6, 1e3*vr, sprintf('%.2f mV = V_{OS} + I_B \\times 1 G\\Omega \\rightarrow I_B = %.1f pA', 1e3*vr, 1e12*(vr - 0.2e-3)/1e9), -0.03, -0.3, C('red'));
ttl(f, 'Q5.27  Measuring a 10 pA input bias current with a capacitor (ramp) or a gigaohm resistor (step)');
footer(f, m); exportFig(f, cfg, 'q5_27');
end

% =========================================================================
%  Q5.28  Battery sensor front end: micropower vs fast op-amp, settling time and energy per reading
% =========================================================================
function q28(cfg)
m = newModel('q5_28_micropower_energy'); T = 5e-3;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 1e-6 0; 1e-6 + 1e-9 0.1; T 0.1], 'V');
pin = oa(m, 'U', 'A', 1e5, 'f', 1, 'sr', 1e6, 'vmin', 0, 'vmax', 3, 'rout', 10);
w(m, 'Vs:L1', pin);
add(m, 'Rf', lib('R'), 'R', '90e3'); add(m, 'Rg', lib('R'), 'R', '10e3');
w(m, 'U:R1', 'Rf:L1'); w(m, 'Rf:R1', 'U:L2'); w(m, 'U:L2', 'Rg:L1'); w(m, 'Rg:R1', 'GND:L1');
vMeas(m, 'vo', 'U:R1', 'GND:L1');
gbw = [10e3 1e6 10e6]; sr = [0.005e6 0.5e6 10e6]; iq = [1e-6 50e-6 1e-3]; res = cell(1, 3); tsl = zeros(1, 3);
for k = 1:3
    set_param([m '/U'], 'f', sprintf('%g', gbw(k)/1e5), 'Vdotmax', sprintf('%g', sr(k)));
    setSim(m, T, 'MaxStep', sprintf('%g', min(1e-6, 0.5/gbw(k)*10)));
    o = sim(m); s = sig(o, 'vo'); res{k} = s; fin = s.y(end);
    tsl(k) = s.t(find(abs(s.y - fin) > 1e-3*fin, 1, 'last')) - 1e-6;
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
E = iq*3.*tsl;
fprintf('settle 0.1%%: %.1f us, %.2f us, %.3f us; energy %.2f nJ, %.2f nJ, %.2f nJ\n', 1e6*tsl, 1e9*E);
[f, ax] = newFig(1, 1.7); set(ax, 'XScale', 'log');
cols = {C('green'), C('blue'), C('red')};
lab = {sprintf('GBW 10 kHz, I_Q 1 µA: 0.1 %% in %.0f µs, %.1f nJ', 1e6*tsl(1), 1e9*E(1)), sprintf('GBW 1 MHz, I_Q 50 µA: %.1f µs, %.1f nJ', 1e6*tsl(2), 1e9*E(2)), ...
    sprintf('GBW 10 MHz, I_Q 1 mA: %.2f µs, %.1f nJ', 1e6*tsl(3), 1e9*E(3))};
for k = 1:3, z = res{k}.t > 1.01e-6; semilogx(ax, (res{k}.t(z) - 1e-6)*1e6, res{k}.y(z), 'Color', cols{k}); end
xlim(ax, [0.01 5000]); ylim(ax, [-0.05 1.15]); ylabel(ax, 'V_{out} (V), gain 10'); xlabel(ax, 'time after power-on / input step (µs, log scale)');
legend(ax, lab, 'Location', 'northwest', 'Box', 'off');
for k = 1:3, mark(ax, 1e6*tsl(k), 0.999, sprintf('%.4g µs', 1e6*tsl(k)), -0.02, -0.12 - 0.12*(k - 1), cols{k}); end
ttl(f, 'Q5.28  3 V sensor front end: settling time x supply current = energy per reading');
footer(f, m); exportFig(f, cfg, 'q5_28');
end

% =========================================================================
%  Q5.29  Dual op-amp: channel A heating its die shifts channel B's offset (electro-thermal)
% =========================================================================
function q29(cfg)
m = newModel('q5_29_dual_thermal_coupling'); T = 8;
add(m, 'Va', lib('CV')); w(m, 'Va:R2', 'GND:L1');
t = linspace(0, T, 16001)'; drive(m, 'va', 'Va:R1', [t 10*sin(2*pi*5*t)], 'V');
pa = oa(m, 'Ua', 'ideal', true); w(m, 'Va:L1', pa); w(m, 'Ua:R1', 'Ua:L2');
add(m, 'RL', lib('R'), 'R', '1e3'); w(m, 'Ua:R1', 'RL:L1'); w(m, 'RL:R1', 'GND:L1');
vMeas(m, 'voa', 'Ua:R1', 'GND:L1');
add(m, 'Pf', 'simulink/User-Defined Functions/Fcn', 'Expr', '(15-abs(u))*abs(u)/1000');
add_line(m, 'PS2S_voa/1', 'Pf/1');
add(m, 'Pg', 'simulink/Math Operations/Gain', 'Gain', '1'); add_line(m, 'Pf/1', 'Pg/1');
add(m, 'S2PS_P', 'nesl_utility/Simulink-PS Converter', 'Unit', 'W'); add_line(m, 'Pg/1', 'S2PS_P/1');
add(m, 'SolverT', 'nesl_utility/Solver Configuration'); add(m, 'Tref', lib('TREF')); add(m, 'Heat', lib('HFS'));
add(m, 'Die', lib('TM'), 'mass', '1e-5', 'mass_unit', 'kg', 'sp_heat', '700', 'sp_heat_unit', 'J/(kg*K)', 'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
add(m, 'Amb', lib('TM'), 'mass', '1e3', 'mass_unit', 'kg', 'sp_heat', '1000', 'sp_heat_unit', 'J/(kg*K)', 'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
add(m, 'Rth', lib('CHT'), 'area', '1e-4', 'area_unit', 'm^2', 'thickness', '1e-3', 'thickness_unit', 'm', 'th_cond', num2str(1e-3/(150*1e-4)), 'th_cond_unit', 'W/(m*K)');
w(m, 'S2PS_P:R1', 'Heat:R1'); w(m, 'Heat:L1', 'Tref:L1'); w(m, 'Heat:R2', 'Die:L1'); w(m, 'Die:L1', 'Rth:L1'); w(m, 'Rth:R1', 'Amb:L1'); w(m, 'SolverT:R1', 'Die:L1');
add(m, 'Ts', lib('TS')); w(m, 'Ts:L1', 'Die:L1'); w(m, 'Ts:R1', 'Tref:L1'); ps2sl(m, 'T', 'Ts:R2', 'K');
add(m, 'Vf', 'simulink/User-Defined Functions/Fcn', 'Expr', '2e-6*(u-298.15)'); add_line(m, 'PS2S_T/1', 'Vf/1');
add(m, 'S2PS_vos', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V'); add_line(m, 'Vf/1', 'S2PS_vos/1');
add(m, 'Vos', lib('CV')); w(m, 'S2PS_vos:R1', 'Vos:R1'); w(m, 'Vos:R2', 'GND:L1');
pb = oa(m, 'Ub', 'ideal', true); w(m, 'Vos:L1', pb);
add(m, 'Rf', lib('R'), 'R', '99e3'); add(m, 'Rg', lib('R'), 'R', '1e3');
w(m, 'Ub:R1', 'Rf:L1'); w(m, 'Rf:R1', 'Ub:L2'); w(m, 'Ub:L2', 'Rg:L1'); w(m, 'Rg:R1', 'GND:L1');
vMeas(m, 'vob', 'Ub:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-3');
rl = [1e3 10e3]; res = cell(2, 2); dT = zeros(1, 2); ppb = dT;
for k = 1:2
    set_param([m '/RL'], 'R', sprintf('%g', rl(k))); set_param([m '/Pf'], 'Expr', sprintf('(15-abs(u))*abs(u)/%g', rl(k)));
    o = sim(m); tt = sig(o, 'T');
    if tt.y(end) < tt.y(1), set_param([m '/Pg'], 'Gain', '-1'); o = sim(m); tt = sig(o, 'T'); end
    res{k, 1} = tt; res{k, 2} = sig(o, 'vob'); z = tt.t > 6;
    dT(k) = mean(tt.y(z)) - 298.15; zb = res{k, 2}.t > 6; ppb(k) = mean(res{k, 2}.y(zb));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('die rise: 1k %.2f K, 10k %.3f K; channel B output shift %.2f mV / %.3f mV\n', dT, 1e3*ppb);
[f, ax] = newFig(2, [1 1]);
cols = {C('red'), C('blue')};
for k = 1:2, plot(ax(1), res{k, 1}.t, res{k, 1}.y - 298.15, 'Color', cols{k}); end
xlim(ax(1), [0 8]); ylim(ax(1), [0 9]); ylabel(ax(1), 'die \DeltaT (K)');
legend(ax(1), {'channel A: 10 V peak, 5 Hz into 1 k\Omega', 'channel A into 10 k\Omega'}, 'Location', 'northwest', 'Box', 'off');
for k = 1:2, plot(ax(2), res{k, 2}.t, 1e3*res{k, 2}.y, 'Color', cols{k}); end
xlim(ax(2), [0 8]); ylim(ax(2), [0 1.8]); ylabel(ax(2), 'channel B output (mV)'); xlabel(ax(2), 'time (s): channel B is a gain-100 stage with its input grounded');
mark(ax(2), 7, 1e3*interp1(res{1, 2}.t, res{1, 2}.y, 7), sprintf('%.2f mV mean shift + 10 Hz ripple (2 µV/K \\times %.1f K \\times 100)', 1e3*ppb(1), dT(1)), -0.04, -0.3, cols{1});
ttl(f, 'Q5.29  Dual op-amp: channel A''s load heats the shared die and moves channel B''s offset');
footer(f, m); exportFig(f, cfg, 'q5_29');
end

% =========================================================================
%  Q5.30  Composite amplifier: precision op-amp (20 uV, 1 MHz) wrapped around a fast one (2 mV, 50 MHz)
% =========================================================================
function q30(cfg)
m = newModel('q5_30_composite_amp'); T = 26e-6;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 20e-6 0; 20e-6 + 1e-9 0.1; T 0.1], 'V');
% a: precision alone, gain 10
pa = oa(m, 'Ua', 'A', 1e6, 'f', 1, 'sr', 5e6, 'vmin', -14, 'vmax', 14, 'rout', 10, 'vos', 20e-6); w(m, 'Vs:L1', pa);
add(m, 'Rfa', lib('R'), 'R', '9e3'); add(m, 'Rga', lib('R'), 'R', '1e3');
w(m, 'Ua:R1', 'Rfa:L1'); w(m, 'Rfa:R1', 'Ua:L2'); w(m, 'Ua:L2', 'Rga:L1'); w(m, 'Rga:R1', 'GND:L1');
% b: fast alone
pb = oa(m, 'Ub', 'A', 1e5, 'f', 500, 'sr', 200e6, 'vmin', -14, 'vmax', 14, 'rout', 10, 'vos', 2e-3); w(m, 'Vs:L1', pb);
add(m, 'Rfb', lib('R'), 'R', '9e3'); add(m, 'Rgb', lib('R'), 'R', '1e3');
w(m, 'Ub:R1', 'Rfb:L1'); w(m, 'Rfb:R1', 'Ub:L2'); w(m, 'Ub:L2', 'Rgb:L1'); w(m, 'Rgb:R1', 'GND:L1');
% c: composite: U1 (precision) drives U2 (fast, local gain 10); overall feedback 9k/1k to U1
p1 = oa(m, 'U1', 'A', 1e6, 'f', 1, 'sr', 5e6, 'vmin', -14, 'vmax', 14, 'rout', 10, 'vos', 20e-6); w(m, 'Vs:L1', p1);
p2 = oa(m, 'U2', 'A', 1e5, 'f', 500, 'sr', 200e6, 'vmin', -14, 'vmax', 14, 'rout', 10, 'vos', 2e-3); w(m, 'U1:R1', p2);
add(m, 'Rf2', lib('R'), 'R', '9e3'); add(m, 'Rg2', lib('R'), 'R', '1e3');
w(m, 'U2:R1', 'Rf2:L1'); w(m, 'Rf2:R1', 'U2:L2'); w(m, 'U2:L2', 'Rg2:L1'); w(m, 'Rg2:R1', 'GND:L1');
add(m, 'Rf1', lib('R'), 'R', '9e3'); add(m, 'Rg1', lib('R'), 'R', '1e3');
w(m, 'U2:R1', 'Rf1:L1'); w(m, 'Rf1:R1', 'U1:L2'); w(m, 'U1:L2', 'Rg1:L1'); w(m, 'Rg1:R1', 'GND:L1');
vMeas(m, 'va', 'Ua:R1', 'GND:L1'); vMeas(m, 'vb', 'Ub:R1', 'GND:L1'); vMeas(m, 'vc', 'U2:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-9');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v = {sig(o, 'va'), sig(o, 'vb'), sig(o, 'vc')}; off = zeros(1, 3); tr = off;
for k = 1:3
    off(k) = interp1(v{k}.t, v{k}.y, 19.9e-6); y = v{k}.y - off(k); fin = y(end);
    tr(k) = v{k}.t(find(y > 0.9*fin, 1)) - v{k}.t(find(y > 0.1*fin, 1));
end
fprintf('output offset: %.3f mV, %.2f mV, %.3f mV; rise 10-90: %.0f ns, %.1f ns, %.0f ns\n', 1e3*off, 1e9*tr);
[f, ax] = newFig(1, 1.7);
cols = {C('green'), C('orange'), C('blue')};
lab = {sprintf('precision op-amp alone: offset %.2f mV, t_r %.0f ns', 1e3*off(1), 1e9*tr(1)), sprintf('fast op-amp alone: offset %.1f mV, t_r %.0f ns', 1e3*off(2), 1e9*tr(2)), ...
    sprintf('composite: offset %.2f mV, t_r %.0f ns', 1e3*off(3), 1e9*tr(3))};
for k = 1:3, plot(ax, (v{k}.t - 20e-6)*1e6, v{k}.y, 'Color', cols{k}); end
xlim(ax, [-0.3 4]); ylim(ax, [-0.1 1.25]); ylabel(ax, 'V_{out} (V)'); xlabel(ax, 'time after a 100 mV input step (µs), gain 10');
legend(ax, lab, 'Location', 'southeast', 'Box', 'off');
ttl(f, 'Q5.30  Composite amplifier: the precision op-amp''s DC accuracy with 11x more speed');
footer(f, m); exportFig(f, cfg, 'q5_30');
end

% =========================================================================
%  Chopper model shared by Q5.31/Q5.32: input x sq -> gain-100 amp with wandering Vos -> x sq -> RC
% =========================================================================
function [m, hws] = chopper_model(name, rc_c)
m = newModel(name);
add(m, 'FWin', 'simulink/Sources/From Workspace', 'VariableName', 'u_sig', 'Interpolate', 'on', 'OutputAfterFinalValue', 'Holding final value');
add(m, 'FWsq', 'simulink/Sources/From Workspace', 'VariableName', 'u_sq', 'Interpolate', 'off', 'OutputAfterFinalValue', 'Holding final value');
add(m, 'Mod', 'simulink/Math Operations/Product'); add_line(m, 'FWin/1', 'Mod/1'); add_line(m, 'FWsq/1', 'Mod/2');
add(m, 'S2PS_m', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V'); add_line(m, 'Mod/1', 'S2PS_m/1');
add(m, 'Vm', lib('CV')); w(m, 'S2PS_m:R1', 'Vm:R1'); w(m, 'Vm:R2', 'GND:L1');
add(m, 'Vos', lib('CV')); drive(m, 'vos', 'Vos:R1', [0 1e-3; 1 1e-3], 'V');
pin = oa(m, 'U', 'ideal', true);
w(m, 'Vm:L1', 'Vos:R2'); w(m, 'Vos:L1', pin);
add(m, 'Rf', lib('R'), 'R', '99e3'); add(m, 'Rg', lib('R'), 'R', '1e3');
w(m, 'U:R1', 'Rf:L1'); w(m, 'Rf:R1', 'U:L2'); w(m, 'U:L2', 'Rg:L1'); w(m, 'Rg:R1', 'GND:L1');
vMeas(m, 'va', 'U:R1', 'GND:L1');
add(m, 'Dem', 'simulink/Math Operations/Product'); add_line(m, 'PS2S_va/1', 'Dem/1'); add_line(m, 'FWsq/1', 'Dem/2');
add(m, 'S2PS_d', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V'); add_line(m, 'Dem/1', 'S2PS_d/1');
add(m, 'Vd', lib('CV')); w(m, 'S2PS_d:R1', 'Vd:R1'); w(m, 'Vd:R2', 'GND:L1');
add(m, 'Rlp', lib('R'), 'R', '10e3'); add(m, 'Clp', lib('C'), 'c', num2str(rc_c), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0.05');
w(m, 'Vd:L1', 'Rlp:L1'); w(m, 'Rlp:R1', 'Clp:L1'); w(m, 'Clp:R1', 'GND:L1');
vMeas(m, 'vd', 'Vd:L1', 'GND:L1'); vMeas(m, 'vo', 'Clp:L1', 'GND:L1');
hws = get_param(m, 'ModelWorkspace');
end

% =========================================================================
%  Q5.31  Chopper vs plain amplifier: 1 mV offset with slow 1/f-like wander, 0.5 mV signal, gain 100
% =========================================================================
function q31(cfg)
[m, hws] = chopper_model('q5_31_chopper_offset', 1e-6); T = 2;
t = linspace(0, T, 200001)'; fc = 10e3;
sq = sign(sin(2*pi*fc*t + 1e-9)); sq(sq == 0) = 1;
vos = 1e-3 + 0.4e-3*sin(2*pi*0.7*t) + 0.25e-3*sin(2*pi*2.3*t + 1);
sg = 0.5e-3 + 0.2e-3*sin(2*pi*1*t);
assignin(hws, 'u_sig', [t sg]); assignin(hws, 'u_vos', [t vos]);
setSim(m, T, 'MaxStep', '2e-6');
res = cell(1, 2);
for k = 1:2
    if k == 1, assignin(hws, 'u_sq', [t ones(size(t))]); else, assignin(hws, 'u_sq', [t sq]); end
    o = sim(m); res{k} = sig(o, 'vo');
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ideal = 100*sg; e = zeros(1, 2);
for k = 1:2, z = res{k}.t > 0.5; e(k) = max(abs(res{k}.y(z) - interp1(t, ideal, res{k}.t(z)))); end
fprintf('max error after LPF: plain %.1f mV, chopper %.2f mV\n', 1e3*e);
[f, ax] = newFig(1, 1.8);
plot(ax, t, 1e3*ideal, ':', 'Color', C('dark'), 'LineWidth', 1.4);
plot(ax, res{1}.t, 1e3*res{1}.y, 'Color', C('red')); plot(ax, res{2}.t, 1e3*res{2}.y, 'Color', C('blue'));
xlim(ax, [0.2 2]); ylim(ax, [0 300]); ylabel(ax, 'output after 16 Hz RC filter (mV)'); xlabel(ax, 'time (s): signal 0.5 mV + 0.2 mV at 1 Hz, gain 100; op-amp offset 1 mV wandering \pm0.65 mV');
legend(ax, {'ideal (100 \times signal)', 'plain amplifier: offset and its wander amplified', 'chopper at 10 kHz: offset modulated away'}, 'Location', 'northeast', 'Box', 'off');
mark(ax, 1.3, 1e3*interp1(res{1}.t, res{1}.y, 1.3), sprintf('error up to %.0f mV', 1e3*e(1)), 0.03, 0.12, C('red'));
mark(ax, 1.75, 1e3*interp1(res{2}.t, res{2}.y, 1.75), sprintf('error %.2f mV', 1e3*e(2)), -0.03, -0.18, C('blue'));
ttl(f, 'Q5.31  Chopper amplifier: modulate, amplify, demodulate; offset and 1/f wander end up at 10 kHz');
footer(f, m); exportFig(f, cfg, 'q5_31');
end

% =========================================================================
%  Q5.32  Chopper ripple: the demodulated offset is a 10 kHz square wave; how much filtering it needs
% =========================================================================
function q32(cfg)
[m, hws] = chopper_model('q5_32_chopper_ripple', 1e-6); T = 3e-3;
t = linspace(0, T, 30001)'; fc = 10e3;
sq = sign(sin(2*pi*fc*t + 1e-9)); sq(sq == 0) = 1;
assignin(hws, 'u_sig', [t 0.5e-3*ones(size(t))]); assignin(hws, 'u_vos', [t 1e-3*ones(size(t))]); assignin(hws, 'u_sq', [t sq]);
setSim(m, T, 'MaxStep', '5e-7');
cc = [1e-9 10e-9 1e-6]; res = cell(1, 3); rp = zeros(1, 3); vd = [];
for k = 1:3
    set_param([m '/Clp'], 'c', sprintf('%g', cc(k)));
    o = sim(m); res{k} = sig(o, 'vo'); if k == 1, vd = sig(o, 'vd'); end
    z = res{k}.t > 2e-3; rp(k) = max(res{k}.y(z)) - min(res{k}.y(z));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('ripple p-p: RC 10us %.1f mV, 100us %.2f mV, 10ms %.3f mV (demod p-p %.0f mV)\n', 1e3*rp, 1e3*(max(vd.y(vd.t > 2e-3)) - min(vd.y(vd.t > 2e-3))));
[f, ax] = newFig(2, [0.9 1.2]);
z = vd.t > 2e-3; plot(ax(1), (vd.t(z) - 2e-3)*1e6, 1e3*vd.y(z), 'Color', C('gray'));
xlim(ax(1), [0 500]); ylim(ax(1), [-80 200]); ylabel(ax(1), 'demodulator (mV)');
text(ax(1), 5, 170, 'before filtering: signal 50 mV DC plus the offset as a \pm100 mV square wave at 10 kHz', 'FontSize', 8, 'Color', C('dark'));
cols = {C('red'), C('orange'), C('blue')};
for k = 1:3, z = res{k}.t > 2e-3; plot(ax(2), (res{k}.t(z) - 2e-3)*1e6, 1e3*res{k}.y(z), 'Color', cols{k}); end
xlim(ax(2), [0 500]); ylim(ax(2), [-60 260]); ylabel(ax(2), 'after RC (mV)'); xlabel(ax(2), 'time (µs)');
legend(ax(2), {sprintf('RC = 10 µs (16 kHz): %.0f mV p-p ripple', 1e3*rp(1)), sprintf('RC = 100 µs (1.6 kHz): %.1f mV p-p', 1e3*rp(2)), sprintf('RC = 10 ms (16 Hz): %.2f mV p-p', 1e3*rp(3))}, 'Location', 'north', 'Box', 'off');
ttl(f, 'Q5.32  Chopper output before and after the RC filter: offset becomes 10 kHz ripple');
footer(f, m); exportFig(f, cfg, 'q5_32');
end

% =========================================================================
%  Q5.33  Shunt amplifier over -40...+85 C: 5 uV/K drift vs zero-drift 0.02 uV/K
% =========================================================================
function q33(cfg)
m = newModel('q5_33_zero_drift_shunt'); T = 1;
add(m, 'Rsh', lib('R'), 'R', '1e-3'); w(m, 'Rsh:R1', 'GND:L1');
add(m, 'I', lib('CI')); w(m, 'I:L1', 'Rsh:L1'); w(m, 'I:R2', 'GND:L1'); drive(m, 'i', 'I:R1', [0 1; T 1], 'A');
add(m, 'Vos', lib('CV')); drive(m, 'vos', 'Vos:R1', [0 0; T 0], 'V');
pin = oa(m, 'U', 'ideal', true); w(m, 'Rsh:L1', 'Vos:R2'); w(m, 'Vos:L1', pin);
add(m, 'Rf', lib('R'), 'R', '49e3'); add(m, 'Rg', lib('R'), 'R', '1e3');
w(m, 'U:R1', 'Rf:L1'); w(m, 'Rf:R1', 'U:L2'); w(m, 'U:L2', 'Rg:L1'); w(m, 'Rg:R1', 'GND:L1');
vMeas(m, 'vo', 'U:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-3');
hws = get_param(m, 'ModelWorkspace'); t = linspace(0, T, 1001)'; Tc = -40 + 125*t/T;
tc = [5e-6 0.02e-6]; res = cell(1, 2);
for k = 1:2
    assignin(hws, 'u_vos', [t 10e-6 + tc(k)*(Tc - 25)]);
    o = sim(m); s = sig(o, 'vo'); res{k} = struct('T', interp1(t, Tc, s.t), 'e', 1e3*(s.y/(50*1e-3) - 1));
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ex = @(k) [interp1(res{k}.T, res{k}.e, -40) interp1(res{k}.T, res{k}.e, 25) interp1(res{k}.T, res{k}.e, 85)];
fprintf('error mA at -40/25/85 C: standard %s; zero-drift %s\n', num2str(ex(1), '%.2f '), num2str(ex(2), '%.3f '));
[f, ax] = newFig(1, 1.6);
plot(ax, res{1}.T, res{1}.e, 'Color', C('red')); plot(ax, res{2}.T, res{2}.e, 'Color', C('blue'));
xlim(ax, [-40 85]); ylim(ax, [-400 400]); ylabel(ax, 'reading error at 1 A (mA)'); xlabel(ax, 'board temperature (°C)   (1 m\Omega shunt, gain 50, V_{OS} = 10 µV at 25 °C)');
legend(ax, {'precision bipolar, 5 µV/K drift', 'zero-drift (auto-zero), 0.02 µV/K'}, 'Location', 'northwest', 'Box', 'off');
e1 = ex(1); e2 = ex(2);
mark(ax, -40, e1(1), sprintf('%.0f mA at -40 °C', e1(1)), 0.04, -0.08, C('red'));
mark(ax, 85, e1(3), sprintf('%+.0f mA at 85 °C', e1(3)), -0.04, 0.05, C('red'));
mark(ax, 60, interp1(res{2}.T, res{2}.e, 60), sprintf('zero-drift: %.1f ... %.1f mA over the whole range', min(res{2}.e), max(res{2}.e)), -0.04, -0.2, C('blue'));
ttl(f, 'Q5.33  BMS current sense at 1 A: offset drift over temperature, standard vs zero-drift op-amp');
footer(f, m); exportFig(f, cfg, 'q5_33');
end

% =========================================================================
%  Q5.34  Thermocouple EMF at the input pins: heater turns on, asymmetric vs symmetric layout (x1000)
% =========================================================================
function q34(cfg)
m = newModel('q5_34_thermal_emf'); T = 60;
add(m, 'SolverT', 'nesl_utility/Solver Configuration'); add(m, 'Tref', lib('TREF'));
add(m, 'Heat', lib('HFS'));
add(m, 'Brd', lib('TM'), 'mass', '2e-3', 'mass_unit', 'kg', 'sp_heat', '900', 'sp_heat_unit', 'J/(kg*K)', 'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
add(m, 'Amb', lib('TM'), 'mass', '1e3', 'mass_unit', 'kg', 'sp_heat', '1000', 'sp_heat_unit', 'J/(kg*K)', 'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
add(m, 'Rba', lib('CHT'), 'area', '1e-4', 'area_unit', 'm^2', 'thickness', '1e-3', 'thickness_unit', 'm', 'th_cond', num2str(1e-3/(40*1e-4)), 'th_cond_unit', 'W/(m*K)');
w(m, 'Heat:L1', 'Tref:L1'); w(m, 'Heat:R2', 'Brd:L1'); w(m, 'Brd:L1', 'Rba:L1'); w(m, 'Rba:R1', 'Amb:L1'); w(m, 'SolverT:R1', 'Brd:L1');
add(m, 'FWp', 'simulink/Sources/From Workspace', 'VariableName', 'u_p', 'Interpolate', 'on');
assignin(get_param(m, 'ModelWorkspace'), 'u_p', [0 0; 5 0; 5.01 0.5; T 0.5]);
add(m, 'S2PS_p', 'nesl_utility/Simulink-PS Converter', 'Unit', 'W'); add_line(m, 'FWp/1', 'S2PS_p/1'); w(m, 'S2PS_p:R1', 'Heat:R1');
for j = 1:2
    s = num2str(j);
    add(m, ['J' s], lib('TM'), 'mass', '2e-5', 'mass_unit', 'kg', 'sp_heat', '400', 'sp_heat_unit', 'J/(kg*K)', 'T_specify', 'on', 'T_priority', 'High', 'T', '298.15', 'T_unit', 'K');
    add(m, ['Rj' s], lib('CHT'), 'area', '1e-4', 'area_unit', 'm^2', 'thickness', '1e-3', 'thickness_unit', 'm', 'th_cond', num2str(1e-3/(100*1e-4)), 'th_cond_unit', 'W/(m*K)');
    add(m, ['Rl' s], lib('CHT'), 'area', '1e-4', 'area_unit', 'm^2', 'thickness', '1e-3', 'thickness_unit', 'm', 'th_cond', num2str(1e-3/(200*1e-4)), 'th_cond_unit', 'W/(m*K)');
    w(m, 'Brd:L1', ['Rj' s ':L1']); w(m, ['Rj' s ':R1'], ['J' s ':L1']); w(m, ['J' s ':L1'], ['Rl' s ':L1']); w(m, ['Rl' s ':R1'], 'Amb:L1');
    add(m, ['Ts' s], lib('TS')); w(m, ['Ts' s ':L1'], ['J' s ':L1']); w(m, ['Ts' s ':R1'], 'Tref:L1'); ps2sl(m, ['T' s], ['Ts' s ':R2'], 'K');
end
add(m, 'Dif', 'simulink/Math Operations/Subtract'); add_line(m, 'PS2S_T1/1', 'Dif/1'); add_line(m, 'PS2S_T2/1', 'Dif/2');
add(m, 'K', 'simulink/Math Operations/Gain', 'Gain', '35e-6'); add_line(m, 'Dif/1', 'K/1');
add(m, 'S2PS_e', 'nesl_utility/Simulink-PS Converter', 'Unit', 'V'); add_line(m, 'K/1', 'S2PS_e/1');
add(m, 'Ve', lib('CV')); w(m, 'S2PS_e:R1', 'Ve:R1'); w(m, 'Ve:R2', 'GND:L1');
pin = oa(m, 'U', 'ideal', true); w(m, 'Ve:L1', pin);
add(m, 'Rf', lib('R'), 'R', '999e3'); add(m, 'Rg', lib('R'), 'R', '1e3');
w(m, 'U:R1', 'Rf:L1'); w(m, 'Rf:R1', 'U:L2'); w(m, 'U:L2', 'Rg:L1'); w(m, 'Rg:R1', 'GND:L1');
vMeas(m, 'vo', 'U:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '0.05');
r2 = [200 100]; res = cell(1, 2); dT = zeros(1, 2); vo = dT;
for k = 1:2
    set_param([m '/Rj2'], 'th_cond', num2str(1e-3/(r2(k)*1e-4)));
    o = sim(m); a = sig(o, 'T1'); b = sig(o, 'T2'); v = sig(o, 'vo');
    if a.y(end) < 298.15
        hw = get_param(m, 'ModelWorkspace'); up = evalin(hw, 'u_p'); up(:, 2) = -up(:, 2); assignin(hw, 'u_p', up);
        o = sim(m); a = sig(o, 'T1'); b = sig(o, 'T2'); v = sig(o, 'vo');
    end
    res{k} = struct('t', v.t, 'v', v.y, 'd', interp1(a.t, a.y, v.t) - interp1(b.t, b.y, v.t));
    dT(k) = res{k}.d(end); vo(k) = v.y(end);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('junction dT: asym %.3f K, sym %.4f K; output %.1f mV / %.3f mV\n', dT, 1e3*vo);
[f, ax] = newFig(1, 1.6);
plot(ax, res{1}.t, 1e3*res{1}.v, 'Color', C('red')); plot(ax, res{2}.t, 1e3*res{2}.v, 'Color', C('blue'));
xlim(ax, [0 60]); ylim(ax, [-10 90]); ylabel(ax, 'output of the x1000 stage (mV)'); xlabel(ax, 'time (s): 0.5 W regulator next to the input connector switches on at t = 5 s');
legend(ax, {'input pins at different distances from the heater', 'symmetric layout: both junctions at the same temperature'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, 59.5, 1e3*vo(1), sprintf('%.0f mV = 1000 \\times 35 µV/K \\times %.2f K', 1e3*vo(1), dT(1)), -0.04, -0.2, C('red'));
mark(ax, 40, 1e3*interp1(res{2}.t, res{2}.v, 40), sprintf('%.2f mV', 1e3*vo(2)), 0.0, 0.15, C('blue'));
ttl(f, 'Q5.34  Copper-to-Kovar junctions at the input: thermal EMF that no zero-drift op-amp can remove');
footer(f, m); exportFig(f, cfg, 'q5_34');
end

% =========================================================================
%  Q5.35  Auto-zero input current spikes into 1 MOhm vs 1 kOhm sources
% =========================================================================
function q35(cfg)
m = newModel('q5_35_az_input_current'); T = 2e-3;
add(m, 'Rs', lib('R'), 'R', '1e6'); add(m, 'Cs', lib('C'), 'c', '100e-12', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
pin = oa(m, 'U', 'ideal', true);
w(m, 'Rs:L1', 'GND:L1'); w(m, 'Rs:R1', pin); w(m, pin, 'Cs:L1'); w(m, 'Cs:R1', 'GND:L1'); w(m, 'U:R1', 'U:L2');
fc = 25e3; tp = []; per = 1/fc;
for n = 0:round(T*fc) - 1
    t0 = n*per;
    tp = [tp; t0 0; t0 + 1e-9 20e-9; t0 + 0.2e-6 20e-9; t0 + 0.2e-6 + 1e-9 0; ...
          t0 + per/2 0; t0 + per/2 + 1e-9 -17.5e-9; t0 + per/2 + 0.2e-6 -17.5e-9; t0 + per/2 + 0.2e-6 + 1e-9 0]; %#ok<AGROW>
end
add(m, 'Ib', lib('CI')); w(m, 'Ib:L1', pin); w(m, 'Ib:R2', 'GND:L1'); drive(m, 'ib', 'Ib:R1', tp, 'A');
vMeas(m, 'vo', 'U:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-8');
rs = [1e6 1e3]; res = cell(1, 2); dc = zeros(1, 2); pp = dc;
for k = 1:2
    set_param([m '/Rs'], 'R', sprintf('%g', rs(k)));
    o = sim(m); res{k} = sig(o, 'vo'); z = res{k}.t > 1.2e-3;
    tt = linspace(1.2e-3, 2e-3, 20001)'; yy = interp1(res{k}.t, res{k}.y, tt); dc(k) = mean(yy); pp(k) = max(yy) - min(yy);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('avg Ib %.0f pA; 1M: dc %.1f uV, p-p %.0f uV; 1k: dc %.3f uV, p-p %.2f uV\n', 1e12*(20e-9 - 17.5e-9)*0.2e-6*fc, 1e6*dc(1), 1e6*pp(1), 1e6*dc(2), 1e6*pp(2));
[f, ax] = newFig(1, 1.6);
plot(ax, (res{1}.t - 1.8e-3)*1e6, 1e6*res{1}.y, 'Color', C('red')); plot(ax, (res{2}.t - 1.8e-3)*1e6, 1e6*res{2}.y, 'Color', C('blue'), 'LineWidth', 1);
yline(ax, 1e6*dc(1), ':', 'Color', C('red'));
xlim(ax, [0 200]); ylim(ax, [-30 80]); ylabel(ax, 'follower output (µV)'); xlabel(ax, 'time (µs): auto-zero clock 25 kHz, input charge spikes +4 fC / -3.5 fC');
legend(ax, {sprintf('1 M\\Omega || 100 pF source: %.1f µV DC, %.0f µV p-p', 1e6*dc(1), 1e6*pp(1)), sprintf('1 k\\Omega source: %.3f µV DC, %.0f µV p-p spikes', 1e6*dc(2), 1e6*pp(2))}, 'Location', 'northeast', 'Box', 'off');
ttl(f, 'Q5.35  Auto-zero op-amp: switching charge at the inputs acts as a 12.5 pA input current');
footer(f, m); exportFig(f, cfg, 'q5_35');
end

% =========================================================================
%  Chapter-5 helper: 4-resistor difference amplifier around an ideal op-amp
%  R = [R1 R2 R3 R4]: R1 inN->(-), R2 (-)->out, R3 inP->(+), R4 (+)->ref.  Vout = (R2/R1)(VP - VN) + Vref
% =========================================================================
function damp(m, s, R, inP, inN, ref)
oa(m, ['U' s], 'ideal', true);
nm = {'R1', 'R2', 'R3', 'R4'};
for k = 1:4, add(m, [nm{k} s], lib('R'), 'R', sprintf('%.9g', R(k))); end
w(m, inN, ['R1' s ':L1']); w(m, ['R1' s ':R1'], ['U' s ':L2']); w(m, ['U' s ':L2'], ['R2' s ':L1']); w(m, ['R2' s ':R1'], ['U' s ':R1']);
w(m, inP, ['R3' s ':L1']); w(m, ['R3' s ':R1'], ['U' s ':L1']); w(m, ['U' s ':L1'], ['R4' s ':L1']); w(m, ['R4' s ':R1'], ref);
end

% =========================================================================
%  Q5.36  Unity-gain difference amp, common-mode -10...+10 V: CMRR from resistor matching
% =========================================================================
function q36(cfg)
m = newModel('q5_36_diffamp_matching'); T = 10e-3;
add(m, 'Vcm', lib('CV')); w(m, 'Vcm:R2', 'GND:L1'); drive(m, 'vcm', 'Vcm:R1', [0 -10; T 10], 'V');
eps = [0 1e-3 1e-2]; nm = {'a', 'b', 'c'};
for k = 1:3
    e = eps(k); R = 10e3*[1 + e, 1 - e, 1 - e, 1 + e];
    damp(m, nm{k}, R, 'Vcm:L1', 'Vcm:L1', 'GND:L1');
    vMeas(m, ['o_' nm{k}], ['U' nm{k} ':R1'], 'GND:L1');
end
vMeas(m, 'cm', 'Vcm:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
cm = sig(o, 'cm'); out = cell(1, 3); e10 = zeros(1, 3); cmrr = e10;
for k = 1:3
    out{k} = sig(o, ['o_' nm{k}]); x = interp1(cm.t, cm.y, out{k}.t);
    e10(k) = interp1(x, out{k}.y, 10); cmrr(k) = 20*log10(20/abs(interp1(x, out{k}.y, 10) - interp1(x, out{k}.y, -10)));
end
fprintf('output at Vcm = 10 V: %.3f mV, %.2f mV, %.1f mV; CMRR %.0f / %.1f / %.1f dB\n', 1e3*e10, cmrr);
[f, ax] = newFig(1, 1.6);
cols = {C('green'), C('blue'), C('red')};
for k = 1:3, plot(ax, interp1(cm.t, cm.y, out{k}.t), 1e3*out{k}.y, 'Color', cols{k}); end
xlim(ax, [-10 10]); ylim(ax, [-230 230]); ylabel(ax, 'output with V_P = V_N = V_{CM} (mV)'); xlabel(ax, 'common-mode input V_{CM} (V)   (gain 1, four 10 k\Omega resistors)');
legend(ax, {'perfectly matched', 'worst-case 0.1 % resistors', 'worst-case 1 % resistors'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, 10, 1e3*e10(3), sprintf('%.0f mV at 10 V: CMRR %.0f dB', 1e3*e10(3), cmrr(3)), -0.04, -0.12, cols{3});
mark(ax, 10, 1e3*e10(2), sprintf('%.1f mV: CMRR %.0f dB', 1e3*e10(2), cmrr(2)), -0.04, -0.12, cols{2});
ttl(f, 'Q5.36  Difference amplifier: common-mode rejection comes from the resistor ratios');
footer(f, m); exportFig(f, cfg, 'q5_36');
end

% =========================================================================
%  Q5.37  High-side current sense on a 0...48 V bus with a 10:1 attenuating difference amp
% =========================================================================
function q37(cfg)
m = newModel('q5_37_highside_diffamp'); T = 10e-3;
add(m, 'Vb', lib('CV')); w(m, 'Vb:R2', 'GND:L1'); drive(m, 'vb', 'Vb:R1', [0 0; T 48], 'V');
add(m, 'Rsh', lib('R'), 'R', '0.05'); add(m, 'Il', lib('CI'));
w(m, 'Vb:L1', 'Rsh:L1'); w(m, 'Il:L1', 'GND:L1'); w(m, 'Il:R2', 'Rsh:R1');
drive(m, 'il', 'Il:R1', [0 -10; T -10], 'A');
add(m, 'Vref', lib('V'), 'v0', '0.5'); w(m, 'Vref:R1', 'GND:L1');
eps = [1e-3 1e-4]; nm = {'a', 'b'};
for k = 1:2
    e = eps(k); R = [1e6*(1 + e), 100e3*(1 - e), 1e6*(1 - e), 100e3*(1 + e)];
    damp(m, nm{k}, R, 'Rsh:L1', 'Rsh:R1', 'Vref:L1');
    vMeas(m, ['o_' nm{k}], ['U' nm{k} ':R1'], 'GND:L1');
end
vMeas(m, 'bus', 'Vb:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
bus = sig(o, 'bus'); res = cell(1, 2); ei = zeros(2, 2);
for k = 1:2
    s = sig(o, ['o_' nm{k}]); x = interp1(bus.t, bus.y, s.t); Ir = (s.y - 0.5)/(0.1*0.05);
    if mean(Ir) < 0, Ir = -Ir; end
    res{k} = struct('x', x, 'e', 1e3*(Ir - 10)); ei(k, :) = [interp1(x, res{k}.e, 1) interp1(x, res{k}.e, 47.9)];
end
fprintf('current error mA at 1 V / 48 V bus: 0.1%% %.0f / %.0f; 0.01%% %.1f / %.1f\n', ei(1, :), ei(2, :));
[f, ax] = newFig(1, 1.6);
plot(ax, res{1}.x, res{1}.e, 'Color', C('red')); plot(ax, res{2}.x, res{2}.e, 'Color', C('blue'));
xlim(ax, [0 48]); ylim(ax, [-3900 300]); ylabel(ax, 'current reading error (mA), true 10 A'); xlabel(ax, 'bus voltage = common-mode voltage at the shunt (V)');
legend(ax, {'discrete 0.1 % resistors (worst case)', 'integrated network matched to 0.01 %'}, 'Location', 'southwest', 'Box', 'off');
mark(ax, 47.9, ei(1, 2), sprintf('%.0f mA at 48 V', ei(1, 2)), -0.05, 0.15, C('red'));
mark(ax, 40, interp1(res{2}.x, res{2}.e, 40), sprintf('%.0f mA at 40 V', interp1(res{2}.x, res{2}.e, 40)), -0.05, 0.12, C('blue'));
ttl(f, 'Q5.37  10 A through a 50 m\Omega high-side shunt on a 48 V bus: common-mode error vs resistor matching');
footer(f, m); exportFig(f, cfg, 'q5_37');
end

% =========================================================================
%  Q5.38  Signal from another board with 1 V of 50 Hz ground difference: single-ended vs difference amp
% =========================================================================
function q38(cfg)
m = newModel('q5_38_ground_loop'); T = 40e-3;
t = linspace(0, T, 8001)';
add(m, 'Vg', lib('CV')); w(m, 'Vg:R2', 'GND:L1'); drive(m, 'vg', 'Vg:R1', [t 1*sin(2*pi*50*t)], 'V');
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'Vg:L1'); drive(m, 'vs', 'Vs:R1', [t 0.5*sin(2*pi*1e3*t)], 'V');
add(m, 'Rw', lib('R'), 'R', '10'); w(m, 'Vs:L1', 'Rw:L1');
add(m, 'Rin', lib('R'), 'R', '100e3'); w(m, 'Rw:R1', 'Rin:L1'); w(m, 'Rin:R1', 'GND:L1');
e = 1e-3; damp(m, 'a', 10e3*[1 + e, 1 - e, 1 - e, 1 + e], 'Rw:R1', 'Vg:L1', 'GND:L1');
vMeas(m, 'se', 'Rw:R1', 'GND:L1'); vMeas(m, 'df', 'Ua:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
se = sig(o, 'se'); df = sig(o, 'df');
tt = linspace(0.02, 0.04, 20001)'; yd = interp1(df.t, df.y, tt) - 0.5*sin(2*pi*1e3*tt); ys = interp1(se.t, se.y, tt) - 0.5*sin(2*pi*1e3*tt);
fprintf('50 Hz error: single-ended %.3f V peak, difference amp %.2f mV peak\n', max(abs(ys)), 1e3*max(abs(yd)));
[f, ax] = newFig(2, [1 1]);
plot(ax(1), se.t*1e3, se.y, 'Color', C('red')); xlim(ax(1), [0 40]); ylim(ax(1), [-2 2.2]); ylabel(ax(1), 'V (V)');
legend(ax(1), {'single-ended receiver: 0.5 V, 1 kHz signal riding on the 1 V, 50 Hz ground difference'}, 'Location', 'north', 'Box', 'off');
plot(ax(2), df.t*1e3, df.y, 'Color', C('blue')); xlim(ax(2), [0 40]); ylim(ax(2), [-0.7 0.9]); ylabel(ax(2), 'V (V)'); xlabel(ax(2), 'time (ms)');
legend(ax(2), {sprintf('difference amplifier (0.1 %% resistors) referenced to the far ground wire: 50 Hz residue %.1f mV', 1e3*max(abs(yd)))}, 'Location', 'north', 'Box', 'off');
ttl(f, 'Q5.38  Board-to-board analog link with 1 V of 50 Hz between the grounds');
footer(f, m); exportFig(f, cfg, 'q5_38');
end

% =========================================================================
%  Q5.39  Difference amp (10 k inputs) and a sensor with 1 k in one lead: CMRR collapses
% =========================================================================
function q39(cfg)
m = newModel('q5_39_source_imbalance'); T = 60e-3;
t = linspace(0, T, 6001)';
add(m, 'Vcm', lib('CV')); w(m, 'Vcm:R2', 'GND:L1'); drive(m, 'vcm', 'Vcm:R1', [t 1*sin(2*pi*50*t)], 'V');
add(m, 'Vd', lib('V'), 'v0', '0.1'); w(m, 'Vd:R1', 'Vcm:L1');
rp = [1e-3 1e3]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Rp' s], lib('R'), 'R', sprintf('%g', rp(k))); w(m, 'Vd:L1', ['Rp' s ':L1']);
    damp(m, s, 10e3*[1 1 1 1], ['Rp' s ':R1'], 'Vcm:L1', 'GND:L1');
    vMeas(m, ['o_' s], ['U' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '2e-5');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
va = sig(o, 'o_a'); vb = sig(o, 'o_b'); z = va.t > 0.02; zb = vb.t > 0.02;
ra = (max(va.y(z)) - min(va.y(z)))/2; rb = (max(vb.y(zb)) - min(vb.y(zb)))/2; da = mean(va.y(z)); db = mean(vb.y(zb));
fprintf('balanced: %.4f V dc, %.3f mV 50 Hz pk; 1k imbalance: %.4f V dc, %.1f mV pk -> CMRR %.1f dB\n', da, 1e3*ra, db, 1e3*rb, 20*log10(1/rb));
[f, ax] = newFig(1, 1.6);
plot(ax, va.t*1e3, 1e3*va.y, 'Color', C('blue')); plot(ax, vb.t*1e3, 1e3*vb.y, 'Color', C('red'));
xlim(ax, [20 60]); ylim(ax, [40 150]); ylabel(ax, 'output (mV)'); xlabel(ax, 'time (ms): 100 mV differential signal on 1 V, 50 Hz common-mode; gain 1, 10 k\Omega resistors');
legend(ax, {'balanced source', '1 k\Omega in the + lead only'}, 'Location', 'northeast', 'Box', 'off');
[~, im] = max(vb.y(zb)); tz = vb.t(zb); mark(ax, 1e3*tz(im), 1e3*max(vb.y(zb)), sprintf('%.1f mV dc and \\pm%.0f mV of 50 Hz: CMRR %.0f dB', 1e3*db, 1e3*rb, 20*log10(1/rb)), 0.03, 0.05, C('red'));
mark(ax, 45, 1e3*da, sprintf('%.1f mV, no 50 Hz', 1e3*da), 0.03, -0.25, C('blue'));
ttl(f, 'Q5.39  A difference amplifier''s inputs are resistors: source resistance unbalances them');
footer(f, m); exportFig(f, cfg, 'q5_39');
end

% =========================================================================
%  Q5.40  Single-supply difference amp: REF pin from a 10k/10k divider vs from a buffer
% =========================================================================
function q40(cfg)
m = newModel('q5_40_ref_pin_divider'); T = 40e-3;
t = linspace(0, T, 4001)';
add(m, 'Vcm', lib('CV')); w(m, 'Vcm:R2', 'GND:L1'); drive(m, 'vcm', 'Vcm:R1', [t 2 + 0.5*sin(2*pi*50*t)], 'V');
add(m, 'Vd', lib('CV')); w(m, 'Vd:R2', 'Vcm:L1'); drive(m, 'vd', 'Vd:R1', [t 0.5*(t > 0.02)], 'V');
add(m, 'V5', lib('V'), 'v0', '5'); w(m, 'V5:R1', 'GND:L1');
add(m, 'Rt', lib('R'), 'R', '10e3'); add(m, 'Rb', lib('R'), 'R', '10e3');
w(m, 'V5:L1', 'Rt:L1'); w(m, 'Rt:R1', 'Rb:L1'); w(m, 'Rb:R1', 'GND:L1');
add(m, 'Vr', lib('V'), 'v0', '2.5'); w(m, 'Vr:R1', 'GND:L1');
damp(m, 'a', 10e3*[1 1 1 1], 'Vd:L1', 'Vcm:L1', 'Rt:R1');
damp(m, 'b', 10e3*[1 1 1 1], 'Vd:L1', 'Vcm:L1', 'Vr:L1');
vMeas(m, 'o_a', 'Ua:R1', 'GND:L1'); vMeas(m, 'o_b', 'Ub:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
va = sig(o, 'o_a'); vb = sig(o, 'o_b');
za = va.t > 0.005 & va.t < 0.02; zb = va.t > 0.025;
st = @(s, z) [mean(s.y(z)) (max(s.y(z)) - min(s.y(z)))/2];
a1 = st(va, za); a2 = st(va, zb); b1 = st(vb, za); b2 = st(vb, zb);
fprintf('divider ref: %.4f V (50Hz %.1f mV pk) -> %.4f V with 0.5 V in (gain %.4f); buffered: %.4f -> %.4f (50Hz %.3f mV)\n', a1(1), 1e3*a1(2), a2(1), a2(1) - a1(1), b1(1), b2(1), 1e3*max(b1(2), b2(2)));
[f, ax] = newFig(1, 1.6);
plot(ax, va.t*1e3, va.y, 'Color', C('red')); plot(ax, vb.t*1e3, vb.y, 'Color', C('blue'));
xlim(ax, [0 40]); ylim(ax, [1.9 3.4]); ylabel(ax, 'output (V)'); xlabel(ax, 'time (ms): V_{CM} = 2 V \pm 0.5 V at 50 Hz; 0.5 V differential applied at 20 ms (ideal output 2.5 V \rightarrow 3.0 V)');
legend(ax, {'REF from a 10k/10k divider (5 k\Omega Thevenin)', 'REF from a buffered 2.5 V'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, 12, a1(1) + a1(2), sprintf('%.3f V \\pm %.0f mV of 50 Hz (common-mode leaks in)', a1(1), 1e3*a1(2)), 0.03, 0.12, C('red'));
mark(ax, 35, a2(1), sprintf('%.3f V: gain %.3f instead of 1', a2(1), a2(1) - a1(1)), -0.03, 0.15, C('red'));
mark(ax, 30, b2(1), sprintf('%.3f V', b2(1)), 0.03, -0.18, C('blue'));
ttl(f, 'Q5.40  The REF pin is part of the resistor bridge: drive it from a low impedance');
footer(f, m); exportFig(f, cfg, 'q5_40');
end

% =========================================================================
%  Chapter-5 helper: classic 3-op-amp instrumentation amplifier
%  front end U1/U2 with R = 10k feedback each and Rg between the inverting inputs (G1 = 1 + 20k/Rg),
%  then a unity-gain difference stage (U3) with resistor mismatch e.  Op-amps: opts (passed to oa).
% =========================================================================
function inamp(m, s, inP, inN, ref, rg, e, varargin)
p1 = oa(m, ['A' s], varargin{:}); p2 = oa(m, ['B' s], varargin{:});
w(m, inP, p1); w(m, inN, p2);
add(m, ['Rfa' s], lib('R'), 'R', '10e3'); add(m, ['Rfb' s], lib('R'), 'R', '10e3'); add(m, ['Rg' s], lib('R'), 'R', sprintf('%g', rg));
w(m, ['A' s ':R1'], ['Rfa' s ':L1']); w(m, ['Rfa' s ':R1'], ['A' s ':L2']);
w(m, ['B' s ':R1'], ['Rfb' s ':L1']); w(m, ['Rfb' s ':R1'], ['B' s ':L2']);
w(m, ['A' s ':L2'], ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['B' s ':L2']);
damp(m, ['D' s], 10e3*[1 + e, 1 - e, 1 - e, 1 + e], ['A' s ':R1'], ['B' s ':R1'], ref);
end

% =========================================================================
%  Q5.41  In-amp gain 100 vs a gain-1 difference amp, same 0.1 % resistors: CMRR
% =========================================================================
function q41(cfg)
m = newModel('q5_41_inamp_cmrr'); T = 10e-3;
add(m, 'Vcm', lib('CV')); w(m, 'Vcm:R2', 'GND:L1'); drive(m, 'vcm', 'Vcm:R1', [0 -10; T 10], 'V');
add(m, 'Vd', lib('V'), 'v0', '0.01'); w(m, 'Vd:R1', 'Vcm:L1');
inamp(m, 'a', 'Vd:L1', 'Vcm:L1', 'GND:L1', 202.02, 1e-3, 'ideal', true);
damp(m, 'b', 10e3*[1 + 1e-3, 1 - 1e-3, 1 - 1e-3, 1 + 1e-3], 'Vd:L1', 'Vcm:L1', 'GND:L1');
vMeas(m, 'oa', 'UDa:R1', 'GND:L1'); vMeas(m, 'ob', 'Ub:R1', 'GND:L1'); vMeas(m, 'cm', 'Vcm:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
cm = sig(o, 'cm'); a = sig(o, 'oa'); b = sig(o, 'ob');
xa = interp1(cm.t, cm.y, a.t); xb = interp1(cm.t, cm.y, b.t);
Ga = interp1(xa, a.y, 0)/0.01; Gb = interp1(xb, b.y, 0)/0.01;
dA = interp1(xa, a.y, 10) - interp1(xa, a.y, -10); dB = interp1(xb, b.y, 10) - interp1(xb, b.y, -10);
cA = 20*log10(Ga*20/abs(dA)); cB = 20*log10(Gb*20/abs(dB));
fprintf('in-amp gain %.2f, output change %.2f mV over 20 V CM -> CMRR %.1f dB; diff amp gain %.4f, change %.1f mV -> %.1f dB\n', Ga, 1e3*dA, cA, Gb, 1e3*dB, cB);
[f, ax] = newFig(2, [1 1]);
plot(ax(1), xa, 1e3*(a.y - Ga*0.01), 'Color', C('blue')); xlim(ax(1), [-10 10]); ylim(ax(1), [-30 30]);
ylabel(ax(1), 'output error (mV)'); legend(ax(1), {sprintf('3-op-amp in-amp, G = %.0f: CMRR %.0f dB', Ga, cA)}, 'Location', 'northwest', 'Box', 'off');
plot(ax(2), xb, 1e3*(b.y - Gb*0.01), 'Color', C('red')); xlim(ax(2), [-10 10]); ylim(ax(2), [-30 30]);
ylabel(ax(2), 'output error (mV)'); xlabel(ax(2), 'common-mode voltage (V); 10 mV differential signal; same 0.1 % difference-stage resistors');
legend(ax(2), {sprintf('difference amp alone, G = 1: CMRR %.0f dB', cB)}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 10, 1e3*(interp1(xa, a.y, 10) - Ga*0.01), sprintf('%.1f mV error on a %.2f V output', 1e3*(interp1(xa, a.y, 10) - Ga*0.01), Ga*0.01), -0.04, 0.25, C('blue'));
mark(ax(2), 10, 1e3*(interp1(xb, b.y, 10) - Gb*0.01), sprintf('%.1f mV error on a 10 mV output', 1e3*(interp1(xb, b.y, 10) - Gb*0.01)), -0.04, -0.25, C('red'));
ttl(f, 'Q5.41  Instrumentation amp vs difference amp: front-end gain multiplies the CMRR');
footer(f, m); exportFig(f, cfg, 'q5_41');
end

% =========================================================================
%  Q5.42  In-amp G = 100 on +-15 V: internal front-end nodes clip at high common mode
% =========================================================================
function q42(cfg)
m = newModel('q5_42_inamp_overload'); T = 10e-3;
add(m, 'Vcm', lib('CV')); w(m, 'Vcm:R2', 'GND:L1'); drive(m, 'vcm', 'Vcm:R1', [0 0; T 13], 'V');
add(m, 'Vd', lib('V'), 'v0', '0.05'); w(m, 'Vd:R1', 'Vcm:L1');
inamp(m, 'a', 'Vd:L1', 'Vcm:L1', 'GND:L1', 202.02, 0, 'A', 1e6, 'f', 1, 'sr', 10e6, 'vmin', -13.5, 'vmax', 13.5, 'rout', 1);
vMeas(m, 'o', 'UDa:R1', 'GND:L1'); vMeas(m, 'na', 'Aa:R1', 'GND:L1'); vMeas(m, 'nb', 'Ba:R1', 'GND:L1'); vMeas(m, 'cm', 'Vcm:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-5');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
cm = sig(o, 'cm'); v = sig(o, 'o'); na = sig(o, 'na'); nb = sig(o, 'nb');
x = interp1(cm.t, cm.y, v.t); xa = interp1(cm.t, cm.y, na.t);
k = find(abs(v.y - 5) > 0.05 & x > 1, 1); vlim = x(k);
fprintf('output 5 V until Vcm = %.2f V (front-end node = Vcm + 2.5 V reaches 13.5 V); at 13 V output %.2f V\n', vlim, v.y(end));
[f, ax] = newFig(1, 1.7);
plot(ax, xa, na.y, '--', 'Color', C('orange'), 'LineWidth', 1.2); plot(ax, xa, nb.y, '--', 'Color', C('green'), 'LineWidth', 1.2);
plot(ax, x, v.y, 'Color', C('blue'));
yline(ax, 13.5, ':', 'Color', C('gray'));
xlim(ax, [0 13]); ylim(ax, [-1 16]); ylabel(ax, 'voltage (V)'); xlabel(ax, 'common-mode input (V); 50 mV differential, G = 100, \pm15 V supplies (swing \pm13.5 V)');
legend(ax, {'U1 output = V_{CM} + 2.5 V', 'U2 output = V_{CM} - 2.5 V', 'in-amp output (should be 5.0 V)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, vlim, 5, sprintf('output wrong above V_{CM} = %.1f V, although it is only 5 V', vlim), -0.05, -0.2, C('blue'));
ttl(f, 'Q5.42  In-amp front-end overload: an internal node clips while the output still looks legal');
footer(f, m); exportFig(f, cfg, 'q5_42');
end

% =========================================================================
%  Q5.43  Load-cell bridge on a rippling 5 V excitation: ratiometric vs fixed ADC reference
% =========================================================================
function q43(cfg)
m = newModel('q5_43_ratiometric_bridge'); T = 40e-3;
t = linspace(0, T, 8001)';
add(m, 'Vex', lib('CV')); w(m, 'Vex:R2', 'GND:L1'); drive(m, 'vex', 'Vex:R1', [t 5 + 0.05*sin(2*pi*100*t) + 0.2*(t > 0.02)], 'V');
R = 350; d = 0.002;
add(m, 'Ra', lib('R'), 'R', num2str(R*(1 + d))); add(m, 'Rb', lib('R'), 'R', num2str(R*(1 - d)));
add(m, 'Rc', lib('R'), 'R', num2str(R*(1 - d))); add(m, 'Rd', lib('R'), 'R', num2str(R*(1 + d)));
w(m, 'Vex:L1', 'Ra:L1'); w(m, 'Ra:R1', 'Rb:L1'); w(m, 'Rb:R1', 'GND:L1');
w(m, 'Vex:L1', 'Rc:L1'); w(m, 'Rc:R1', 'Rd:L1'); w(m, 'Rd:R1', 'GND:L1');
inamp(m, 'a', 'Rc:R1', 'Ra:R1', 'GND:L1', 100.50, 0, 'ideal', true);
vMeas(m, 'o', 'UDa:R1', 'GND:L1'); vMeas(m, 'ex', 'Vex:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-5');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
v = sig(o, 'o'); ex = sig(o, 'ex'); e = interp1(ex.t, ex.y, v.t);
abs_rd = v.y/2.5*65536 - 2*65536/2.5; rat_rd = v.y./e*65536 - 2*65536/5;
z1 = v.t > 0.005 & v.t < 0.02; z2 = v.t > 0.025;
fprintf('fixed 2.5 V ref: codes %.0f..%.0f then %.0f (mean); ratiometric: %.1f..%.1f then %.1f\n', min(abs_rd(z1)), max(abs_rd(z1)), mean(abs_rd(z2)), min(rat_rd(z1)), max(rat_rd(z1)), mean(rat_rd(z2)));
[f, ax] = newFig(2, [0.7 1.3]);
plot(ax(1), ex.t*1e3, ex.y, 'Color', C('dark')); xlim(ax(1), [0 40]); ylim(ax(1), [4.85 5.35]); ylabel(ax(1), 'excitation (V)');
text(ax(1), 1, 5.3, '5 V with 50 mV of 100 Hz ripple, then a 0.2 V step at 20 ms', 'FontSize', 8, 'Color', C('dark'));
plot(ax(2), v.t*1e3, abs_rd, 'Color', C('red')); plot(ax(2), v.t*1e3, rat_rd, 'Color', C('blue'));
xlim(ax(2), [0 40]); ylim(ax(2), [-900 3200]); ylabel(ax(2), 'ADC code - nominal (16 bit)'); xlabel(ax(2), 'time (ms): 350 \Omega bridge at 0.2 % strain, in-amp G = 200');
legend(ax(2), {'ADC reference = fixed 2.5 V: reading follows the excitation', 'ADC reference = the bridge excitation (ratiometric)'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(2), 10, max(abs_rd(z1)), sprintf('\\pm%.0f codes of ripple', (max(abs_rd(z1)) - min(abs_rd(z1)))/2), 0.03, 0.08, C('red'));
mark(ax(2), 32, mean(rat_rd(z2)), sprintf('%+.1f codes: unaffected by ripple or step', mean(rat_rd(z2))), -0.03, -0.18, C('blue'));
ttl(f, 'Q5.43  Bridge sensor: measure ratiometrically so the excitation''s ripple and drift cancel');
footer(f, m); exportFig(f, cfg, 'q5_43');
end

% =========================================================================
%  Q5.44  In-amp input RFI filter: 10 % mismatch in the common-mode capacitors converts CM noise to DM
% =========================================================================
function q44(cfg)
m = newModel('q5_44_rfi_filter_mismatch'); T = 100e-6;
t = linspace(0, T, 20001)';
add(m, 'Vcm', lib('CV')); w(m, 'Vcm:R2', 'GND:L1'); drive(m, 'vcm', 'Vcm:R1', [t 1*sin(2*pi*200e3*t)], 'V');
nm = {'a', 'b'}; cd = [1e-15 10e-9];
for k = 1:2
    s = nm{k};
    add(m, ['Rp' s], lib('R'), 'R', '10e3'); add(m, ['Rn' s], lib('R'), 'R', '10e3');
    add(m, ['Cp' s], lib('C'), 'c', '1e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['Cn' s], lib('C'), 'c', '1.1e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    add(m, ['Cd' s], lib('C'), 'c', num2str(cd(k)), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
    w(m, 'Vcm:L1', ['Rp' s ':L1']); w(m, 'Vcm:L1', ['Rn' s ':L1']);
    w(m, ['Rp' s ':R1'], ['Cp' s ':L1']); w(m, ['Cp' s ':R1'], 'GND:L1'); w(m, ['Rn' s ':R1'], ['Cn' s ':L1']); w(m, ['Cn' s ':R1'], 'GND:L1');
    w(m, ['Rp' s ':R1'], ['Cd' s ':L1']); w(m, ['Cd' s ':R1'], ['Rn' s ':R1']);
    inamp(m, s, ['Rp' s ':R1'], ['Rn' s ':R1'], 'GND:L1', 202.02, 0, 'ideal', true);
    vMeas(m, ['o' s], ['UD' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '5e-9');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
a = sig(o, 'oa'); b = sig(o, 'ob'); za = a.t > 50e-6;
pa = (max(a.y(za)) - min(a.y(za)))/2; pb = (max(b.y(za)) - min(b.y(za)))/2;
fprintf('200 kHz CM 1 V pk: output %.3f V pk (no Cd), %.1f mV pk (with 10 nF Cd)\n', pa, 1e3*pb);
[f, ax] = newFig(1, 1.6);
plot(ax, a.t*1e6, a.y, 'Color', C('red')); plot(ax, b.t*1e6, b.y, 'Color', C('blue'));
xlim(ax, [50 100]); ylim(ax, [-1.2 1.6]); ylabel(ax, 'in-amp output, G = 100 (V)'); xlabel(ax, 'time (µs): 1 V, 200 kHz common-mode interference; 10 k\Omega + 1 nF / 1.1 nF input filters');
legend(ax, {sprintf('C_{CM} mismatched 10 %%, no C_{DIFF}: %.2f V peak', pa), sprintf('plus C_{DIFF} = 10 nF across the inputs: %.0f mV peak', 1e3*pb)}, 'Location', 'northeast', 'Box', 'off');
ttl(f, 'Q5.44  In-amp RFI filter: mismatched common-mode capacitors turn common-mode into signal');
footer(f, m); exportFig(f, cfg, 'q5_44');
end

% =========================================================================
%  Q5.45  Floating thermocouple into an in-amp: no bias return -> inputs drift to the rail
% =========================================================================
function q45(cfg)
m = newModel('q5_45_bias_return'); T = 2;
add(m, 'Vtc', lib('V'), 'v0', '0.004');
add(m, 'Cs', lib('C'), 'c', '1e-9', 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', '0');
add(m, 'Rret', lib('R'), 'R', '1e12');
w(m, 'Vtc:R1', 'Cs:L1'); w(m, 'Cs:R1', 'GND:L1'); w(m, 'Vtc:R1', 'Rret:L1'); w(m, 'Rret:R1', 'GND:L1');
inamp(m, 'a', 'Vtc:L1', 'Vtc:R1', 'GND:L1', 202.02, 0, 'A', 1e6, 'f', 1, 'sr', 10e6, 'vmin', -13.5, 'vmax', 13.5, 'rout', 1);
add(m, 'Ibp', lib('CI')); w(m, 'Ibp:L1', 'Vtc:L1'); w(m, 'Ibp:R2', 'GND:L1'); drive(m, 'ibp', 'Ibp:R1', [0 10e-9; T 10e-9], 'A');
add(m, 'Ibn', lib('CI')); w(m, 'Ibn:L1', 'Vtc:R1'); w(m, 'Ibn:R2', 'GND:L1'); w(m, 'S2PS_ibp:R1', 'Ibn:R1');
add(m, 'Vrl', lib('V'), 'v0', '15'); w(m, 'Vrl:R1', 'GND:L1');
add(m, 'Dc1', lib('D'), 'Vf', '0.6', 'Ron', '10', 'Goff', '1e-13'); add(m, 'Dc2', lib('D'), 'Vf', '0.6', 'Ron', '10', 'Goff', '1e-13');
w(m, 'Vtc:L1', 'Dc1:L1'); w(m, 'Dc1:R1', 'Vrl:L1'); w(m, 'Vtc:R1', 'Dc2:L1'); w(m, 'Dc2:R1', 'Vrl:L1');
vMeas(m, 'o', 'UDa:R1', 'GND:L1'); vMeas(m, 'cm', 'Vtc:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-3');
rr = [1e12 1e6]; res = cell(2, 2);
for k = 1:2
    set_param([m '/Rret'], 'R', sprintf('%g', rr(k)));
    o = sim(m); res{k, 1} = sig(o, 'o'); res{k, 2} = sig(o, 'cm');
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
k1 = find(abs(res{1, 1}.y - 0.4) > 0.05 & res{1, 1}.t > 0.05, 1); tf = res{1, 1}.t(k1);
fprintf('no return: CM reaches %.1f V, output leaves 0.4 V at %.3f s (ends %.2f V); 1M return: CM %.4f V, output %.4f V\n', max(res{1, 2}.y), tf, res{1, 1}.y(end), res{2, 2}.y(end), res{2, 1}.y(end));
[f, ax] = newFig(2, [1 1]);
plot(ax(1), res{1, 2}.t, res{1, 2}.y, 'Color', C('red')); plot(ax(1), res{2, 2}.t, res{2, 2}.y, 'Color', C('blue'));
xlim(ax(1), [0 2]); ylim(ax(1), [-1 18]); ylabel(ax(1), 'input common-mode (V)');
legend(ax(1), {'floating thermocouple, no return path (stops at the input clamp, 15.6 V)', '1 M\Omega from the - input to ground'}, 'Location', 'northwest', 'Box', 'off');
plot(ax(2), res{1, 1}.t, res{1, 1}.y, 'Color', C('red')); plot(ax(2), res{2, 1}.t, res{2, 1}.y, 'Color', C('blue'));
xlim(ax(2), [0 2]); ylim(ax(2), [-14 14]); ylabel(ax(2), 'in-amp output (V)'); xlabel(ax(2), 'time (s): 4 mV thermocouple, G = 100 (expected 0.40 V); 2 x 10 nA input bias current');
mark(ax(2), tf, 0.4, sprintf('fine until %.2f s, then the front end saturates', tf), 0.03, 0.25, C('red'));
ttl(f, 'Q5.45  In-amp with a floating source: the bias currents need a DC path to ground');
footer(f, m); exportFig(f, cfg, 'q5_45');
end

% =========================================================================
%  Chapter-5 helper: single-ended -> differential driver with a VOCM input (two op-amps)
%  U2 (OUTN) = VOCM - vin  (inverting, + input at VOCM/2);  U1 (OUTP) = 2 VOCM - OUTN = VOCM + vin
%  Differential gain 2, output common mode = VOCM.  Nodes: ['UP' s ':R1'] = OUTP, ['UN' s ':R1'] = OUTN.
% =========================================================================
function fdrv(m, s, vin, vocm, varargin)
pn = oa(m, ['UN' s], varargin{:}); pp = oa(m, ['UP' s], varargin{:});
nm = {'Ri2', 'Rf2', 'Rd1', 'Rd2', 'Ri1', 'Rf1'};
for k = 1:6, add(m, [nm{k} s], lib('R'), 'R', '10e3'); end
w(m, vin, ['Ri2' s ':L1']); w(m, ['Ri2' s ':R1'], ['UN' s ':L2']); w(m, ['UN' s ':L2'], ['Rf2' s ':L1']); w(m, ['Rf2' s ':R1'], ['UN' s ':R1']);
w(m, vocm, ['Rd1' s ':L1']); w(m, ['Rd1' s ':R1'], pn); w(m, pn, ['Rd2' s ':L1']); w(m, ['Rd2' s ':R1'], 'GND:L1');
w(m, ['UN' s ':R1'], ['Ri1' s ':L1']); w(m, ['Ri1' s ':R1'], ['UP' s ':L2']); w(m, ['UP' s ':L2'], ['Rf1' s ':L1']); w(m, ['Rf1' s ':R1'], ['UP' s ':R1']);
w(m, vocm, pp);
end

% =========================================================================
%  Q5.46  Single-ended 1 V peak -> differential for a 5 V ADC with VOCM = 2.5 V
% =========================================================================
function q46(cfg)
m = newModel('q5_46_se_to_diff'); T = 3e-3;
t = linspace(0, T, 3001)';
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1'); drive(m, 'vin', 'Vin:R1', [t 1*sin(2*pi*1e3*t)], 'V');
add(m, 'Vcm', lib('V'), 'v0', '2.5'); w(m, 'Vcm:R1', 'GND:L1');
fdrv(m, 'a', 'Vin:L1', 'Vcm:L1', 'ideal', true);
vMeas(m, 'p', 'UPa:R1', 'GND:L1'); vMeas(m, 'n', 'UNa:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-6');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
p = sig(o, 'p'); n = sig(o, 'n'); nn = interp1(n.t, n.y, p.t); d = p.y - nn; cm = (p.y + nn)/2;
fprintf('OUTP %.3f..%.3f, OUTN %.3f..%.3f, diff %.3f V p-p, CM %.4f..%.4f\n', min(p.y), max(p.y), min(n.y), max(n.y), max(d) - min(d), min(cm), max(cm));
[f, ax] = newFig(2, [1.1 1]);
plot(ax(1), p.t*1e3, p.y, 'Color', C('red')); plot(ax(1), n.t*1e3, n.y, 'Color', C('blue')); plot(ax(1), p.t*1e3, cm, '--', 'Color', C('gray'));
xlim(ax(1), [0 3]); ylim(ax(1), [0 5]); ylabel(ax(1), 'each output (V)');
legend(ax(1), {sprintf('OUT+: %.1f ... %.1f V', min(p.y), max(p.y)), sprintf('OUT-: %.1f ... %.1f V', min(n.y), max(n.y)), sprintf('common mode = V_{OCM} = %.2f V', mean(cm))}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
plot(ax(2), p.t*1e3, d, 'Color', C('dark')); xlim(ax(2), [0 3]); ylim(ax(2), [-2.5 2.5]); ylabel(ax(2), 'OUT+ - OUT- (V)'); xlabel(ax(2), 'time (ms): 1 V peak single-ended input at 1 kHz');
mark(ax(2), 0.25, max(d), sprintf('%.1f V p-p differential from a 2 V p-p input', max(d) - min(d)), 0.03, -0.1, C('dark'));
ttl(f, 'Q5.46  Single-ended to differential driver: two outputs in antiphase around V_{OCM} = 2.5 V');
footer(f, m); exportFig(f, cfg, 'q5_46');
end

% =========================================================================
%  Q5.47  3.3 V supply: 4 V p-p needed at the ADC; single-ended clips, differential fits
% =========================================================================
function q47(cfg)
m = newModel('q5_47_diff_headroom'); T = 3e-3;
t = linspace(0, T, 3001)';
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1'); drive(m, 'vin', 'Vin:R1', [t 1*sin(2*pi*1e3*t)], 'V');
add(m, 'Vcm', lib('V'), 'v0', '1.65'); w(m, 'Vcm:R1', 'GND:L1');
opt = {'A', 1e5, 'f', 100, 'sr', 10e6, 'vmin', 0.05, 'vmax', 3.25, 'rout', 10};
fdrv(m, 'a', 'Vin:L1', 'Vcm:L1', opt{:});
% single-ended: inverting gain -2 around 1.65 V (+ input at 1.65*... -> out = 1.65 - 2 vin)
ps = oa(m, 'Us', opt{:});
add(m, 'Ris', lib('R'), 'R', '5e3'); add(m, 'Rfs', lib('R'), 'R', '10e3'); add(m, 'Rb1', lib('R'), 'R', '20e3'); add(m, 'Rb2', lib('R'), 'R', '10e3');
w(m, 'Vin:L1', 'Ris:L1'); w(m, 'Ris:R1', 'Us:L2'); w(m, 'Us:L2', 'Rfs:L1'); w(m, 'Rfs:R1', 'Us:R1');
w(m, 'Vcm:L1', 'Rb1:L1'); w(m, 'Rb1:R1', ps); w(m, ps, 'Rb2:L1'); w(m, 'Rb2:R1', 'GND:L1');
vMeas(m, 'p', 'UPa:R1', 'GND:L1'); vMeas(m, 'n', 'UNa:R1', 'GND:L1'); vMeas(m, 'se', 'Us:R1', 'GND:L1');
setSim(m, T, 'MaxStep', '2e-6');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
p = sig(o, 'p'); n = sig(o, 'n'); se = sig(o, 'se'); d = p.y - interp1(n.t, n.y, p.t);
thd = @(y, tt) local_thd(y, tt, 1e3, 1e-3, 3e-3);
fprintf('single-ended %.2f..%.2f V (THD %.1f %%); diff %.2f V p-p (THD %.3f %%), legs %.2f..%.2f V\n', min(se.y), max(se.y), 100*thd(se.y, se.t), max(d) - min(d), 100*thd(d, p.t), min(p.y), max(p.y));
[f, ax] = newFig(2, [1 1]);
plot(ax(1), se.t*1e3, se.y, 'Color', C('red')); yline(ax(1), [0 3.3], ':', 'Color', C('gray'));
xlim(ax(1), [0 3]); ylim(ax(1), [-0.4 3.9]); ylabel(ax(1), 'V (V)');
legend(ax(1), {sprintf('single-ended, needs 1.65 \\pm 2 V: clipped at the rails, THD %.0f %%', 100*thd(se.y, se.t))}, 'Location', 'north', 'Box', 'off');
plot(ax(2), p.t*1e3, p.y, 'Color', C('blue')); plot(ax(2), n.t*1e3, n.y, 'Color', C('green')); yline(ax(2), [0 3.3], ':', 'Color', C('gray'));
xlim(ax(2), [0 3]); ylim(ax(2), [-0.4 3.9]); ylabel(ax(2), 'V (V)'); xlabel(ax(2), 'time (ms): 3.3 V single supply, ADC needs 4 V p-p');
legend(ax(2), {sprintf('differential OUT+ and OUT-: each 1.65 \\pm 1 V; 4 V p-p between them, THD %.3f %%', 100*thd(d, p.t))}, 'Location', 'north', 'Box', 'off');
ttl(f, 'Q5.47  Same 3.3 V rail: a differential drive doubles the signal swing before clipping');
footer(f, m); exportFig(f, cfg, 'q5_47');
end

function r = local_thd(y, tt, f0, t0, t1)
ts = linspace(t0, t1, 4097)'; ts(end) = []; ys = interp1(tt, y, ts); n = round((t1 - t0)*f0);
Y = abs(fft(ys - mean(ys)))/numel(ys)*2; r = sqrt(sum(Y(1 + n*(2:10)).^2))/Y(1 + n);
end

% =========================================================================
%  Q5.48  Interference coupled onto the ADC traces: single-ended vs differential pair (10 % coupling mismatch)
% =========================================================================
function q48(cfg)
m = newModel('q5_48_diff_routing_noise'); T = 2e-3;
t = linspace(0, T, 40001)'; nz = 0.1*sign(sin(2*pi*50e3*t));
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1'); drive(m, 'vin', 'Vin:R1', [t 0.5*sin(2*pi*1e3*t)], 'V');
add(m, 'Vcm', lib('V'), 'v0', '2.5'); w(m, 'Vcm:R1', 'GND:L1');
fdrv(m, 'a', 'Vin:L1', 'Vcm:L1', 'ideal', true);
add(m, 'Np', lib('CV')); add(m, 'Nn', lib('CV')); add(m, 'Ns', lib('CV'));
w(m, 'UPa:R1', 'Np:R2'); w(m, 'UNa:R1', 'Nn:R2'); w(m, 'UPa:R1', 'Ns:R2');
drive(m, 'np', 'Np:R1', [t nz], 'V'); drive(m, 'nn', 'Nn:R1', [t 0.9*nz], 'V'); drive(m, 'ns', 'Ns:R1', [t nz], 'V');
add(m, 'Rlp', lib('R'), 'R', '1e6'); add(m, 'Rln', lib('R'), 'R', '1e6'); add(m, 'Rls', lib('R'), 'R', '1e6');
w(m, 'Np:L1', 'Rlp:L1'); w(m, 'Rlp:R1', 'GND:L1'); w(m, 'Nn:L1', 'Rln:L1'); w(m, 'Rln:R1', 'GND:L1'); w(m, 'Ns:L1', 'Rls:L1'); w(m, 'Rls:R1', 'GND:L1');
vMeas(m, 'd', 'Np:L1', 'Nn:L1'); vMeas(m, 'se', 'Ns:L1', 'GND:L1');
setSim(m, T, 'MaxStep', '1e-6');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
d = sig(o, 'd'); se = sig(o, 'se');
ed = d.y - interp1(t, 2*0.5*sin(2*pi*1e3*t), d.t); es = se.y - interp1(t, 2.5 + 0.5*sin(2*pi*1e3*t), se.t);
fprintf('single-ended noise %.0f mV p-p on a 1 V p-p signal; differential %.0f mV p-p on 2 V p-p (SNR gain %.1f dB)\n', 1e3*(max(es) - min(es)), 1e3*(max(ed) - min(ed)), 20*log10((max(es) - min(es))/(max(ed) - min(ed))*2));
[f, ax] = newFig(2, [1 1]);
plot(ax(1), se.t*1e3, se.y, 'Color', C('red')); xlim(ax(1), [0 2]); ylim(ax(1), [1.7 3.6]); ylabel(ax(1), 'single-ended (V)');
legend(ax(1), {sprintf('one trace to a single-ended ADC: %.0f mV p-p of 50 kHz coupled noise', 1e3*(max(es) - min(es)))}, 'Location', 'north', 'Box', 'off');
plot(ax(2), d.t*1e3, d.y, 'Color', C('blue')); xlim(ax(2), [0 2]); ylim(ax(2), [-1.3 1.6]); ylabel(ax(2), 'OUT+ - OUT- (V)'); xlabel(ax(2), 'time (ms): 100 mV, 50 kHz interference coupled onto the traces');
legend(ax(2), {sprintf('differential pair, 10 %% coupling mismatch: %.0f mV p-p left on a signal twice as large', 1e3*(max(ed) - min(ed)))}, 'Location', 'north', 'Box', 'off');
ttl(f, 'Q5.48  Routed as a tight differential pair, coupled noise is common mode and the ADC rejects it');
footer(f, m); exportFig(f, cfg, 'q5_48');
end

% =========================================================================
%  Q5.49  Differential ADC on 1.8 V with input clamps: VOCM left at 2.5 V vs set to 0.9 V
% =========================================================================
function q49(cfg)
m = newModel('q5_49_vocm_adc_range'); T = 3e-3;
t = linspace(0, T, 3001)';
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1'); drive(m, 'vin', 'Vin:R1', [t 0.4*sin(2*pi*1e3*t)], 'V');
add(m, 'Vcm', lib('V'), 'v0', '2.5'); w(m, 'Vcm:R1', 'GND:L1');
add(m, 'V18', lib('V'), 'v0', '1.8'); w(m, 'V18:R1', 'GND:L1');
fdrv(m, 'a', 'Vin:L1', 'Vcm:L1', 'A', 1e5, 'f', 100, 'sr', 10e6, 'vmin', 0.05, 'vmax', 4.95, 'rout', 10);
pin = {'UPa:R1', 'UNa:R1'}; nm = {'p', 'n'};
for k = 1:2
    s = nm{k};
    add(m, ['Rs' s], lib('R'), 'R', '50'); w(m, pin{k}, ['Rs' s ':L1']);
    add(m, ['Dh' s], lib('D'), 'Vf', '0.5', 'Ron', '5', 'Goff', '1e-9'); add(m, ['Dl' s], lib('D'), 'Vf', '0.5', 'Ron', '5', 'Goff', '1e-9');
    w(m, ['Rs' s ':R1'], ['Dh' s ':L1']); w(m, ['Dh' s ':R1'], 'V18:L1'); w(m, 'GND:L1', ['Dl' s ':L1']); w(m, ['Dl' s ':R1'], ['Rs' s ':R1']);
    vMeas(m, ['a' s], ['Rs' s ':R1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '2e-6');
vc = [2.5 0.9]; res = cell(1, 2); th = zeros(1, 2);
for k = 1:2
    set_param([m '/Vcm'], 'v0', num2str(vc(k)));
    o = sim(m); a = sig(o, 'ap'); b = sig(o, 'an'); dd = a.y - interp1(b.t, b.y, a.t);
    res{k} = struct('t', a.t, 'p', a.y, 'n', interp1(b.t, b.y, a.t), 'd', dd); th(k) = local_thd(dd, a.t, 1e3, 1e-3, 3e-3);
end
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('VOCM 2.5: pins %.2f..%.2f V, diff %.3f V p-p, THD %.0f %%; VOCM 0.9: pins %.2f..%.2f, diff %.3f V p-p, THD %.3f %%\n', ...
    min(res{1}.p), max(res{1}.p), max(res{1}.d) - min(res{1}.d), 100*th(1), min(res{2}.p), max(res{2}.p), max(res{2}.d) - min(res{2}.d), 100*th(2));
[f, ax] = newFig(2, [1 1]);
for k = 1:2
    plot(ax(k), res{k}.t*1e3, res{k}.p, 'Color', C('red')); plot(ax(k), res{k}.t*1e3, res{k}.n, 'Color', C('blue')); plot(ax(k), res{k}.t*1e3, res{k}.d, 'Color', C('dark'), 'LineWidth', 1.2);
    yline(ax(k), [0 1.8], ':', 'Color', C('gray')); xlim(ax(k), [1 3]); ylim(ax(k), [-1.2 4.2]); ylabel(ax(k), 'V (V)');
end
legend(ax(1), {'ADC IN+', 'ADC IN-', sprintf('IN+ - IN-: %.2f V p-p, THD %.0f %%', max(res{1}.d) - min(res{1}.d), 100*th(1))}, 'Location', 'south', 'Box', 'off', 'Orientation', 'horizontal');
text(ax(1), 1.02, 3.75, 'V_{OCM} left at 2.5 V: both pins pushed into the 1.8 V input clamps', 'FontSize', 8, 'Color', C('dark'));
legend(ax(2), {'ADC IN+', 'ADC IN-', sprintf('IN+ - IN-: %.2f V p-p, THD %.2f %%', max(res{2}.d) - min(res{2}.d), 100*th(2))}, 'Location', 'south', 'Box', 'off', 'Orientation', 'horizontal');
text(ax(2), 1.02, 3.75, 'V_{OCM} = 0.9 V (the ADC''s V_{CM} output)', 'FontSize', 8, 'Color', C('dark'));
xlabel(ax(2), 'time (ms): 1.6 V p-p differential into a 1.8 V ADC');
ttl(f, 'Q5.49  Differential ADC input: the driver''s V_{OCM} must match the ADC''s common-mode range');
footer(f, m); exportFig(f, cfg, 'q5_49');
end

% =========================================================================
%  Q5.50  Square-law nonlinearity in each leg: 2nd harmonic in a single-ended vs a differential reading
% =========================================================================
function q50(cfg)
m = newModel('q5_50_even_order_cancel'); T = 3e-3;
t = linspace(0, T, 3001)';
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1'); drive(m, 'vin', 'Vin:R1', [t 0.8*sin(2*pi*1e3*t)], 'V');
add(m, 'Vcm', lib('V'), 'v0', '2.5'); w(m, 'Vcm:R1', 'GND:L1');
fdrv(m, 'a', 'Vin:L1', 'Vcm:L1', 'ideal', true);
vMeas(m, 'p', 'UPa:R1', 'GND:L1'); vMeas(m, 'n', 'UNa:R1', 'GND:L1');
nm = {'p', 'n'};
for k = 1:2
    s = nm{k};
    add(m, ['NL' s], 'simulink/User-Defined Functions/Fcn', 'Expr', 'u + 0.02*(u-2.5)^2'); add_line(m, ['PS2S_' s '/1'], ['NL' s '/1']);
    add(m, ['S2PS_nl' s], 'nesl_utility/Simulink-PS Converter', 'Unit', 'V'); add_line(m, ['NL' s '/1'], ['S2PS_nl' s '/1']);
    add(m, ['Va' s], lib('CV')); w(m, ['S2PS_nl' s ':R1'], ['Va' s ':R1']); w(m, ['Va' s ':R2'], 'GND:L1');
    add(m, ['Rl' s], lib('R'), 'R', '1e3'); w(m, ['Va' s ':L1'], ['Rl' s ':L1']); w(m, ['Rl' s ':R1'], 'GND:L1');
    vMeas(m, ['q' s], ['Va' s ':L1'], 'GND:L1');
end
setSim(m, T, 'MaxStep', '2e-6');
o = sim(m); save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
qp = sig(o, 'qp'); qn = sig(o, 'qn'); d = qp.y - interp1(qn.t, qn.y, qp.t);
h2 = @(y) local_h2(y, qp.t);
fprintf('2nd harmonic: single leg %.1f dBc, differential %.1f dBc\n', h2(qp.y), h2(d));
[f, ax] = newFig(2, [1 1.1]);
plot(ax(1), qp.t*1e3, qp.y - 2.5, 'Color', C('red')); plot(ax(1), qp.t*1e3, d/2, 'Color', C('blue'));
xlim(ax(1), [1 3]); ylim(ax(1), [-1 1.3]); ylabel(ax(1), 'V (V)');
legend(ax(1), {'one leg (single-ended), minus 2.5 V', '(IN+ - IN-)/2'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
ff = (0:10); sp = zeros(2, 11);
ts = linspace(1e-3, 3e-3, 4097)'; ts(end) = []; ys = {interp1(qp.t, qp.y, ts), interp1(qp.t, d, ts)};
for k = 1:2, Y = abs(fft(ys{k} - mean(ys{k})))/numel(ts)*2; sp(k, :) = 20*log10(Y(1 + 2*(0:10)) ./ Y(3) + 1e-12); end
sp = max(sp, -159);
stem(ax(2), (1:5) - 0.08, sp(1, 2:6), 'filled', 'BaseValue', -160, 'Color', C('red'), 'LineWidth', 2);
stem(ax(2), (1:5) + 0.08, sp(2, 2:6), 'filled', 'BaseValue', -160, 'Color', C('blue'), 'LineWidth', 2);
set(ax(2), 'XTick', 1:5, 'XTickLabel', {'1 kHz', '2 kHz', '3 kHz', '4 kHz', '5 kHz'}); xlim(ax(2), [0.5 5.5]); ylim(ax(2), [-160 10]); ylabel(ax(2), 'level (dBc, floor -160)');
legend(ax(2), {sprintf('single leg: 2nd harmonic %.0f dBc', h2(qp.y)), 'differential: 2nd harmonic cancelled (numerical floor)'}, 'Location', 'northeast', 'Box', 'off');
xlabel(ax(2), 'harmonic');
ttl(f, 'Q5.50  Same square-law nonlinearity on both legs: the differential reading cancels even harmonics');
footer(f, m); exportFig(f, cfg, 'q5_50');
end

function r = local_h2(y, tt)
ts = linspace(1e-3, 3e-3, 4097)'; ts(end) = []; ys = interp1(tt, y, ts);
Y = abs(fft(ys - mean(ys)))/numel(ys)*2; r = 20*log10(Y(5)/Y(3) + 1e-12);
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
