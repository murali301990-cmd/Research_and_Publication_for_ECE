function make_waveforms_ch10(qs)
%MAKE_WAVEFORMS_CH10 Build the Simscape models for Chapter 10 (Digital Logic),
% simulate them and export annotated waveform plots (part 6 of each question).
%
%   make_waveforms_ch10          % all questions (1..35)
%   make_waveforms_ch10([2 9])   % only Q10.2 and Q10.9
%
% Models are saved to simulations/models/q10_K_*.slx, plots to diagrams/waveforms/q10_K.png.
% Requires Simulink + Simscape + Simscape Electrical.

if nargin < 1, qs = 1:35; end
here = fileparts(mfilename('fullpath'));
cfg.models = fullfile(here, 'models');
cfg.plots  = fullfile(here, '..', 'diagrams', 'waveforms');
if ~exist(cfg.models, 'dir'), mkdir(cfg.models); end
if ~exist(cfg.plots, 'dir'), mkdir(cfg.plots); end
load_system('fl_lib'); load_system('nesl_utility'); load_system('ee_lib');
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 8.5, 'defaultLineLineWidth', 1.6);

fns = arrayfun(@(k) str2func(sprintf('q%d', k)), 1:35, 'UniformOutput', false);
for q = qs
    fprintf('\n===== Question 10.%d =====\n', q);
    try
        fns{q}(cfg);
    catch e
        fprintf(2, 'Q10.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

% =========================================================================
%  Chapter-10 helpers (transistor-level CMOS and ee_lib logic blocks)
% =========================================================================
function p = elib(key)
S = 'ee_lib/Semiconductors & Converters/'; I = 'ee_lib/Integrated Circuits/';
switch key
    case 'NMOS',  p = [S 'N-Channel MOSFET'];
    case 'PMOS',  p = [S 'P-Channel MOSFET'];
    case 'NPN',   p = [S 'NPN Bipolar Transistor'];
    case 'PNP',   p = [S 'PNP Bipolar Transistor'];
    case 'THY',   p = [S 'Thyristor'];
    case 'OPTO',  p = [S 'Optocoupler'];
    case 'NOT',   p = [I 'Logic/CMOS NOT'];
    case 'BUF',   p = [I 'Logic/CMOS Buffer'];
    case 'NAND',  p = [I 'Logic/CMOS NAND'];
    case 'NOR',   p = [I 'Logic/CMOS NOR'];
    case 'AND',   p = [I 'Logic/CMOS AND'];
    case 'OR',    p = [I 'Logic/CMOS OR'];
    case 'XOR',   p = [I 'Logic/CMOS XOR'];
    case 'DFF',   p = [I 'Logic/D Flip-Flop'];
    case 'SCH',   p = [I 'Logic/Schmitt Trigger'];
    case 'CMP',   p = [I 'Comparator'];
end
end

function c = mosN(ron, vdd, cg)
% small logic NMOS: on-resistance ron at Vgs = vdd, Vth 0.8 V, gate capacitance cg (pF)
if nargin < 2, vdd = 3.3; end
if nargin < 3, cg = 2; end
c = {'Rds', num2str(ron), 'Id', num2str(min(0.02, 0.1/ron)), 'Vgs', num2str(vdd), 'Vth', '0.8', ...
     'C_iss', num2str(cg), 'C_rss', num2str(cg/4)};
end

function c = mosP(ron, vdd, cg)
if nargin < 2, vdd = 3.3; end
if nargin < 3, cg = 2; end
c = {'Rds', num2str(ron), 'Id', num2str(-min(0.02, 0.1/ron)), 'Vgs', num2str(-vdd), 'Vth', '-0.8', ...
     'C_iss', num2str(cg), 'C_rss', num2str(cg/4)};
end

function inv(m, nm, in, out, vdd, gnd, ron, vnom, cg)
% Transistor-level CMOS inverter.  MOSFET ports: L1 = gate, R1 = drain, R2 = source.
if nargin < 7, ron = 25; end
if nargin < 8, vnom = 3.3; end
if nargin < 9, cg = 2; end
cp = mosP(ron, vnom, cg); cn = mosN(ron, vnom, cg);
add(m, ['MP' nm], elib('PMOS'), cp{:});
add(m, ['MN' nm], elib('NMOS'), cn{:});
w(m, ['MP' nm ':L1'], in); w(m, ['MN' nm ':L1'], in);
w(m, ['MP' nm ':R2'], vdd); w(m, ['MP' nm ':R1'], out);
w(m, ['MN' nm ':R1'], out); w(m, ['MN' nm ':R2'], gnd);
end

function c = capP(val, v0)
% capacitor parameter list with an initial voltage
c = {'c', num2str(val), 'c_unit', 'F', 'vc_specify', 'on', 'vc_priority', 'High', 'vc', num2str(v0)};
end

function [t, u] = pwl(ev, e)
% piecewise-constant (with edge time e) waveform from [time value] events
if nargin < 2, e = 1e-9; end
t = ev(1, 1); u = ev(1, 2);
for k = 2:size(ev, 1)
    t(end + 1) = ev(k, 1); u(end + 1) = u(end); %#ok<AGROW>
    t(end + 1) = ev(k, 1) + e; u(end + 1) = ev(k, 2); %#ok<AGROW>
end
t = t(:); u = u(:);
end

function tc = xings(s, lev, dirn)
% times where signal s crosses level lev (dirn +1 rising, -1 falling, 0 both), linear interpolation
y = s.y(:) - lev; t = s.t(:);
k = find(y(1:end-1).*y(2:end) < 0 | (y(1:end-1) == 0 & y(2:end) ~= 0));
if dirn > 0, k = k(y(k + 1) > y(k)); elseif dirn < 0, k = k(y(k + 1) < y(k)); end
tc = t(k) - y(k).*(t(k + 1) - t(k))./(y(k + 1) - y(k));
end

function h = addp(m, name, src, c, varargin)
% add a block with a parameter cell list (e.g. capP / mosN / mosP)
h = add(m, name, src, c{:}, varargin{:});
end

function p = gref(m)
% a separate ground with its own Solver Configuration, for an electrically isolated sub-network
persistent k
if isempty(k), k = 0; end
k = k + 1; nm = sprintf('G%d', k); add(m, nm, lib('GND')); p = [nm ':L1'];
add(m, ['Solver' nm], 'nesl_utility/Solver Configuration'); w(m, ['Solver' nm ':R1'], p);
end

function iSensor(m, tag)
% current sensor added and logged but not wired: current flows in at IS_<tag>:L1, out at IS_<tag>:R2
add(m, ['IS_' tag], lib('IS')); ps2sl(m, tag, ['IS_' tag ':R1'], 'A');
end

% =========================================================================
%  Q10.1  CMOS inverter transfer curve at 3.3 V and 5 V: threshold, VIL/VIH, noise margins, crowbar current
% =========================================================================
function q1(cfg)
m = newModel('q10_1_cmos_vtc');
vd = [3.3 5]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['VDD' s], lib('V'), 'v0', num2str(vd(k))); w(m, ['VDD' s ':R1'], 'GND:L1');
    add(m, ['Vin' s], lib('CV')); w(m, ['Vin' s ':R2'], 'GND:L1');
    drive(m, ['vin' s], ['Vin' s ':R1'], [0 0; 1 vd(k)], 'V');
    add(m, ['RL' s], lib('R'), 'R', '1e6');
    iSensor(m, ['i' s]); w(m, ['VDD' s ':L1'], ['IS_i' s ':L1']);
    inv(m, s, ['Vin' s ':L1'], ['RL' s ':L1'], ['IS_i' s ':R2'], 'GND:L1', 25);
    w(m, ['RL' s ':R1'], 'GND:L1');
    vMeas(m, ['vo' s], ['RL' s ':L1'], 'GND:L1'); vMeas(m, ['vi' s], ['Vin' s ':L1'], 'GND:L1');
end
setSimNA(m, 1, 'MaxStep', '1e-3');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.6 0.9]);
cols = {C('blue'), C('red')}; res = zeros(2, 5); yy = cell(1, 2); II = yy; XX = yy;
for k = 1:2
    s = nm{k}; vi = sig(o, ['vi' s]); vo = sig(o, ['vo' s]); ii = sig(o, ['i' s]);
    x = linspace(0.01*vd(k), vd(k), 4001)'; y = interp1(vo.t, vo.y, x/vd(k)); g = gradient(y, x);
    kk = find(g < -1); vil = x(kk(1)); vih = x(kk(end));
    vm = x(find(y < x, 1)); iv = interp1(ii.t, ii.y, x/vd(k)); iv(x < 0.02*vd(k)) = 0; [ipk, kp] = max(iv); yy{k} = y; II{k} = iv; XX{k} = x;
    res(k, :) = [vm vil vih 1e3*ipk x(kp)];
    plot(ax(1), x, y, 'Color', cols{k});
    plot(ax(2), x, 1e3*iv, 'Color', cols{k});
end
fprintf('3.3V: VM %.2f V, VIL %.2f V, VIH %.2f V, peak crowbar %.2f mA at %.2f V\n', res(1, :));
fprintf('5V:   VM %.2f V, VIL %.2f V, VIH %.2f V, peak crowbar %.2f mA at %.2f V\n', res(2, :));
fprintf('NM_L (VOL 0.4) %.2f V, NM_H (VOH 2.4) %.2f V at 3.3 V\n', res(1, 2) - 0.4, 2.4 - res(1, 3));
plot(ax(1), [0 5], [0 5], ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(1), [0 5]); ylim(ax(1), [-0.2 5.4]); ylabel(ax(1), 'V_{out} (V)');
ttl(f, 'Q10.1  CMOS inverter: transfer curve and crowbar current at V_{DD} = 3.3 V and 5 V');
legend(ax(1), {'V_{DD} = 3.3 V', 'V_{DD} = 5 V'}, 'Location', 'east', 'Box', 'off');
for k = 1:2
    yv = interp1(XX{k}, yy{k}, [res(k, 2) res(k, 3)]);
    plot(ax(1), res(k, 2:3), yv, 's', 'MarkerSize', 6, 'MarkerFaceColor', cols{k}, 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
end
mark(ax(1), res(1, 1), res(1, 1), sprintf('3.3 V: switches at %.2f V; V_{IL} %.2f V, V_{IH} %.2f V (slope = -1)', res(1, 1), res(1, 2), res(1, 3)), -0.06, 0.15, C('blue'));
mark(ax(1), res(2, 1), res(2, 1), sprintf('5 V: switches at %.2f V; V_{IL} %.2f V, V_{IH} %.2f V', res(2, 1), res(2, 2), res(2, 3)), 0.06, 0.12, C('red'));
xlim(ax(2), [0 5]); ylabel(ax(2), 'I_{DD} (mA)'); xlabel(ax(2), 'V_{in} (V)');
mark(ax(2), res(1, 5), res(1, 4), sprintf('%.1f mA crowbar at mid-rail', res(1, 4)), -0.05, -0.1, C('blue'));
mark(ax(2), res(2, 5), res(2, 4), sprintf('%.1f mA at 5 V', res(2, 4)), 0.05, -0.15, C('red'));
footer(f, m); exportFig(f, cfg, 'q10_1');
end

% =========================================================================
%  Q10.2  Cascaded diode-resistor AND gates (10 k pull-ups, 5 V): the LOW level climbs one Vf per stage
% =========================================================================
function q2(cfg)
m = newModel('q10_2_diode_logic_cascade');
add(m, 'V5', lib('V'), 'v0', '5'); w(m, 'V5:R1', 'GND:L1');
add(m, 'VA', lib('CV')); w(m, 'VA:R2', 'GND:L1'); add(m, 'RA', lib('R'), 'R', '50');
drive(m, 'a', 'VA:R1', [0 5; 1e-3 5; 1e-3 + 1e-6 0; 3e-3 0; 3e-3 + 1e-6 5; 4e-3 5], 'V');
w(m, 'VA:L1', 'RA:L1');
prev = 'RA:R1';
for k = 1:3
    s = num2str(k);
    add(m, ['Rp' s], lib('R'), 'R', '10e3'); add(m, ['D' s], lib('D'), 'Vf', '0.6', 'Ron', '20', 'Goff', '1e-9');
    add(m, ['Db' s], lib('D'), 'Vf', '0.6', 'Ron', '20', 'Goff', '1e-9');
    addp(m, ['Cn' s], lib('C'), capP(10e-12, 5));
    w(m, 'V5:L1', ['Rp' s ':L1']); w(m, ['Rp' s ':R1'], ['D' s ':L1']); w(m, ['D' s ':R1'], prev);
    w(m, ['Rp' s ':R1'], ['Db' s ':L1']); w(m, ['Db' s ':R1'], 'V5:L1');
    w(m, ['Rp' s ':R1'], ['Cn' s ':L1']); w(m, ['Cn' s ':R1'], 'GND:L1');
    vMeas(m, ['x' s], ['Rp' s ':R1'], 'GND:L1');
    prev = ['Rp' s ':R1'];
end
vMeas(m, 'a', 'RA:R1', 'GND:L1');
setSimNA(m, 4.6e-3, 'MaxStep', '2e-6');
o = sim(m); a = sig(o, 'a'); x = {sig(o, 'x1'), sig(o, 'x2'), sig(o, 'x3')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
lo = cellfun(@(s) interp1(s.t, s.y, 2e-3), x); hi = cellfun(@(s) interp1(s.t, s.y, 0.5e-3), x);
fprintf('LOW levels: stage1 %.2f V, stage2 %.2f V, stage3 %.2f V; HIGH levels %.2f / %.2f / %.2f V; input LOW %.3f V\n', lo, hi, interp1(a.t, a.y, 2e-3));
fprintf('current sunk by the input when LOW: %.2f mA\n', 1e3*(interp1(a.t, a.y, 2e-3) - 0)/50);
[f, ax] = newFig(1, 1.7);
ms = 1e3; cols = {C('blue'), C('orange'), C('red')};
patch(ax, [0 4.6 4.6 0], [1.5 1.5 3.5 3.5], [0.93 0.93 0.93], 'EdgeColor', 'none', 'HandleVisibility', 'off');
text(ax, 1.45, 2.95, {'74HC at 5 V: undefined band', '(V_{IL} 1.5 V ... V_{IH} 3.5 V)'}, 'Color', C('gray'), 'FontSize', 8);
plot(ax, a.t*ms, a.y, ':', 'Color', C('dark'));
for k = 1:3, plot(ax, x{k}.t*ms, x{k}.y, 'Color', cols{k}); end
xlim(ax, [0 4]); ylim(ax, [-0.3 5.8]); ylabel(ax, 'V'); xlabel(ax, 'time (ms)');
ttl(f, 'Q10.2  Three cascaded diode-AND gates (10 k\Omega pull-ups, 5 V): LOW rises one V_f per stage');
legend(ax, {'input A', 'stage 1 output', 'stage 2 output', 'stage 3 output'}, 'Location', 'northeast', 'Box', 'off', 'Orientation', 'horizontal');
xlim(ax, [0 4.6]);
mark(ax, 2.9, lo(1), sprintf('stage 1: %.2f V', lo(1)), 0.07, -0.07, cols{1});
mark(ax, 2.9, lo(2), sprintf('stage 2: %.2f V (still < V_{IL})', lo(2)), 0.07, 0.0, cols{2});
mark(ax, 2.9, lo(3), sprintf('stage 3: %.2f V, undefined', lo(3)), 0.07, 0.07, cols{3});
footer(f, m); exportFig(f, cfg, 'q10_2');
end

% =========================================================================
%  Q10.3  4-bit bus with skewed lines (50 ohm driver, 10/25/45/70 pF): binary 7->8 vs Gray 7->8
% =========================================================================
function q3(cfg)
m = newModel('q10_3_gray_vs_binary_skew');
cl = [10 25 45 70]*1e-12; t0 = 5e-9; T = 30e-9;
b7 = [1 1 1 0]; b8 = [0 0 0 1];            % bit0..bit3 of 0111 and 1000
g7 = [0 0 1 0]; g8 = [0 0 1 1];            % Gray: 7 = 0100, 8 = 1100
sets = {b7, b8; g7, g8}; nm = {'b', 'g'};
for j = 1:2
    for k = 1:4
        s = sprintf('%s%d', nm{j}, k - 1);
        v0 = 3.3*sets{j, 1}(k); v1 = 3.3*sets{j, 2}(k);
        add(m, ['V' s], lib('CV')); add(m, ['R' s], lib('R'), 'R', '50');
        addp(m, ['C' s], lib('C'), capP(cl(k), v0)); g = gref(m);
        w(m, ['V' s ':R2'], g); w(m, ['V' s ':L1'], ['R' s ':L1']); w(m, ['R' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], g);
        drive(m, s, ['V' s ':R1'], [0 v0; t0 v0; t0 + 0.5e-9 v1; T v1], 'V');
        vMeas(m, ['v' s], ['C' s ':L1'], g);
    end
end
setSimNA(m, T, 'MaxStep', '2e-11');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t = linspace(0, T, 30001)'; bits = zeros(numel(t), 4, 2);
for j = 1:2, for k = 1:4
    s = sig(o, sprintf('v%s%d', nm{j}, k - 1)); bits(:, k, j) = interp1(s.t, s.y, t) > 1.65;
end, end
vb = bits(:, :, 1)*[1; 2; 4; 8];
gg = bits(:, :, 2); bb = gg; bb(:, 4) = gg(:, 4);
for k = 3:-1:1, bb(:, k) = xor(bb(:, k + 1), gg(:, k)); end
vg = bb*[1; 2; 4; 8];
ch = find(diff(vb) ~= 0); seq = vb([1; ch + 1])';
tch = t(ch + 1) - t0;
fprintf('binary bus passes through codes: %s at t-t0 = %s ns\n', mat2str(seq), mat2str(round(1e9*tch', 2)));
fprintf('Gray bus codes: %s\n', mat2str(vg([1; find(diff(vg) ~= 0) + 1])'));
[f, ax] = newFig(2, [1.2 1.1]);
ns = 1e9; cols = {C('blue'), C('green'), C('orange'), C('red')};
for k = 1:4
    s = sig(o, sprintf('vb%d', k - 1)); plot(ax(1), (s.t - t0)*ns, s.y, 'Color', cols{k});
end
yline(ax(1), 1.65, '--', 'Color', C('gray'), 'HandleVisibility', 'off');
text(ax(1), 8.3, 1.98, 'receiver threshold 1.65 V', 'Color', C('gray'), 'FontSize', 8);
xlim(ax(1), [-2 12]); ylim(ax(1), [-0.3 4.4]); ylabel(ax(1), 'binary lines (V)');
legend(ax(1), {'bit 0 (10 pF)', 'bit 1 (25 pF)', 'bit 2 (45 pF)', 'bit 3 (70 pF)'}, 'Location', 'northeast', 'Box', 'off', 'Orientation', 'horizontal');
ttl(f, 'Q10.3  Count 7 \rightarrow 8 on a 4-bit bus with skew (50 \Omega driver, 10-70 pF loads): binary vs Gray code');
stairs(ax(2), (t - t0)*ns, vb, 'Color', C('red')); stairs(ax(2), (t - t0)*ns, vg, 'Color', C('green'));
xlim(ax(2), [-2 12]); ylim(ax(2), [-1 14]); ylabel(ax(2), 'value seen by receiver'); xlabel(ax(2), 'time after the counter changes (ns)');
legend(ax(2), {'binary 0111 \rightarrow 1000', 'Gray 0100 \rightarrow 1100 (decoded)'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
kz = find(vb == 0, 1);
mark(ax(2), (t(kz) - t0)*ns, 0, sprintf('binary reads 7, %d, %d, %d, then 8: a false "0" for %.1f ns', seq(2), seq(3), seq(4), 1e9*(tch(4) - tch(3))), 0.03, 0.15, C('red'));
mark(ax(2), 6, 8, 'Gray: one line moves; the value is 7 or 8 only', 0.02, -0.2, C('green'));
footer(f, m); exportFig(f, cfg, 'q10_3');
end

% =========================================================================
%  Q10.4  Resistor pull-up NMOS inverter (1 k, 10 k) vs CMOS inverter, 20 pF load, 1 MHz: power and edges
% =========================================================================
function q4(cfg)
m = newModel('q10_4_nmos_pullup_vs_cmos');
add(m, 'VDD', lib('V'), 'v0', '3.3'); w(m, 'VDD:R1', 'GND:L1');
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1');
T = 3e-6; tt = (0:0.5e-6:T)'; ev = [tt 3.3*mod((0:numel(tt) - 1)', 2)];
[ti, ui] = pwl(ev, 5e-9); drive(m, 'in', 'Vin:R1', [ti ui], 'V');
rp = [1e3 10e3]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    iSensor(m, ['i' s]); w(m, 'VDD:L1', ['IS_i' s ':L1']);
    add(m, ['Rp' s], lib('R'), 'R', num2str(rp(k))); addp(m, ['MN' s], elib('NMOS'), mosN(25));
    addp(m, ['CL' s], lib('C'), capP(20e-12, 3.3));
    w(m, ['IS_i' s ':R2'], ['Rp' s ':L1']); w(m, ['Rp' s ':R1'], ['MN' s ':R1']); w(m, ['MN' s ':R2'], 'GND:L1');
    w(m, ['MN' s ':L1'], 'Vin:L1'); w(m, ['Rp' s ':R1'], ['CL' s ':L1']); w(m, ['CL' s ':R1'], 'GND:L1');
    vMeas(m, ['v' s], ['CL' s ':L1'], 'GND:L1');
end
iSensor(m, 'ic'); w(m, 'VDD:L1', 'IS_ic:L1');
addp(m, 'CLc', lib('C'), capP(20e-12, 3.3));
inv(m, 'c', 'Vin:L1', 'CLc:L1', 'IS_ic:R2', 'GND:L1', 25); w(m, 'CLc:R1', 'GND:L1');
vMeas(m, 'vc', 'CLc:L1', 'GND:L1');
setSimNA(m, T, 'MaxStep', '2e-9');
o = sim(m); v = {sig(o, 'va'), sig(o, 'vb'), sig(o, 'vc')}; ii = {sig(o, 'ia'), sig(o, 'ib'), sig(o, 'ic')};
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
P = zeros(1, 3); tr = P;
for k = 1:3
    tq = linspace(1e-6, 3e-6, 200001)'; P(k) = 3.3*mean(interp1(ii{k}.t, ii{k}.y, tq));
    s = v{k}; z = s.t > 1.0e-6 & s.t < 1.5e-6;
    t10 = s.t(find(z & s.y > 0.33, 1)); t90 = s.t(find(z & s.y > 2.97, 1));
    if isempty(t90), tr(k) = NaN; else, tr(k) = t90 - t10; end
end
fprintf('average supply power: 1k %.2f mW, 10k %.2f mW, CMOS %.3f mW (C V^2 f = %.3f mW)\n', 1e3*P, 1e3*20e-12*3.3^2*1e6);
fprintf('10-90%% rise time: 1k %.0f ns, 10k %.0f ns, CMOS %.1f ns; low level 1k %.3f V\n', 1e9*tr, interp1(v{1}.t, v{1}.y, 1.4e-6));
fprintf('10k output at end of the 0.5 us high half-period: %.2f V\n', interp1(v{2}.t, v{2}.y, 1.499e-6));
[f, ax] = newFig(2, [1.2 1.1]);
us = 1e6; cols = {C('red'), C('orange'), C('blue')};
for k = 1:3, plot(ax(1), v{k}.t*us, v{k}.y, 'Color', cols{k}); end
xlim(ax(1), [0.9 2.6]); ylim(ax(1), [-0.3 4.6]); ylabel(ax(1), 'inverter output (V)');
legend(ax(1), {'NMOS + 1 k\Omega pull-up', 'NMOS + 10 k\Omega pull-up', 'CMOS inverter'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
ttl(f, 'Q10.4  Resistor pull-up (NMOS) inverters vs a CMOS inverter, 3.3 V, 20 pF load, 1 MHz input');
mark(ax(1), 1.0 + tr(2)*us*0.5, interp1(v{2}.t, v{2}.y, 1.0e-6 + tr(2)*0.5), sprintf('10 k\\Omega: t_r = %.0f ns (RC = 200 ns)', 1e9*tr(2)), 0.08, -0.05, cols{2});
for k = 1:3, plot(ax(2), ii{k}.t*us, 1e3*ii{k}.y, 'Color', cols{k}); end
xlim(ax(2), [0.9 2.6]); ylim(ax(2), [-0.5 8]); ylabel(ax(2), 'I_{DD} (mA)'); xlabel(ax(2), 'time (µs)');
legend(ax(2), {sprintf('1 k\\Omega: avg %.2f mW', 1e3*P(1)), sprintf('10 k\\Omega: avg %.2f mW', 1e3*P(2)), sprintf('CMOS: avg %.2f mW', 1e3*P(3))}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(2), 1.6, interp1(ii{1}.t, 1e3*ii{1}.y, 1.6e-6), sprintf('%.1f mA while LOW', 1e3*interp1(ii{1}.t, ii{1}.y, 1.6e-6)), 0.0, 0.12, cols{1});
mark(ax(2), 2.3, 0, 'CMOS: edge spikes only', -0.08, 0.2, cols{3});
footer(f, m); exportFig(f, cfg, 'q10_4');
end

% =========================================================================
%  Q10.5  Bipolar ADC (+/-1.024 V, 12 bit) behind a sample-and-hold: two's complement read as unsigned
% =========================================================================
function q5(cfg)
m = newModel('q10_5_twos_complement_adc');
T = 2e-3; fs = 20e3;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
t = linspace(0, T, 20001)'; drive(m, 'vs', 'Vs:R1', [t 0.9*sin(2*pi*1e3*t)], 'V');
add(m, 'Rs', lib('R'), 'R', '100'); add(m, 'SW', lib('SW'), 'R_closed', '1', 'G_open', '1e-12');
addp(m, 'Ch', lib('C'), capP(1e-9, 0));
w(m, 'Vs:L1', 'Rs:L1'); w(m, 'Rs:R1', 'SW:L1'); w(m, 'SW:R2', 'Ch:L1'); w(m, 'Ch:R1', 'GND:L1');
ts = (0:1/fs:T)'; ev = [];
for k = 1:numel(ts), ev = [ev; ts(k) 1; ts(k) + 2e-6 0]; end %#ok<AGROW>
[tg, ug] = pwl([0 0; ev], 1e-8); drive(m, 'g', 'SW:R1', [tg ug], '1');
vMeas(m, 'vh', 'Ch:L1', 'GND:L1'); vMeas(m, 'vin', 'Vs:L1', 'GND:L1');
setSimNA(m, T, 'MaxStep', '2e-7');
o = sim(m); vh = sig(o, 'vh'); vin = sig(o, 'vin');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tq = ts(1:end - 1) + 40e-6; vq = interp1(vh.t, vh.y, tq);
code = round(vq/0.5e-3); code = max(min(code, 2047), -2048);   % two's complement value
raw = mod(code, 4096);                                         % the 12 bits read as unsigned
ofs = code + 2048;                                             % offset binary
[~, kz] = min(abs(vq)); kz2 = find(code < 0, 1);
fprintf('around the zero crossing: two''s complement %d -> %d, raw unsigned %d -> %d, offset binary %d -> %d\n', ...
    code(kz2 - 1), code(kz2), raw(kz2 - 1), raw(kz2), ofs(kz2 - 1), ofs(kz2));
fprintf('peak codes: +%d / %d ; held voltage at sample %d: %.4f V\n', max(code), min(code), kz2, vq(kz2));
[f, ax] = newFig(2, [1.0 1.4]);
ms = 1e3;
plot(ax(1), vin.t*ms, vin.y, ':', 'Color', C('gray')); plot(ax(1), vh.t*ms, vh.y, 'Color', C('blue'));
xlim(ax(1), [0 2]); ylim(ax(1), [-1.2 1.9]); ylabel(ax(1), 'V');
legend(ax(1), {'input 0.9 V sine, 1 kHz', 'sample-and-hold output (20 kS/s)'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
ttl(f, 'Q10.5  12-bit bipolar ADC (\pm1.024 V): one set of samples read three ways');
stairs(ax(2), tq*ms, raw, 'Color', C('red')); stairs(ax(2), tq*ms, ofs, 'Color', C('green')); stairs(ax(2), tq*ms, code, 'Color', C('blue'));
xlim(ax(2), [0 2]); ylim(ax(2), [-2500 6800]); ylabel(ax(2), 'code'); xlabel(ax(2), 'time (ms)');
legend(ax(2), {'raw 12 bits read as unsigned', 'offset binary (MSB inverted)', 'two''s complement, sign-extended'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(2), tq(kz2)*ms, raw(kz2), sprintf('a tiny negative input reads as %d: the "jump to full scale" bug', raw(kz2)), 0.04, 0.06, C('red'));
mark(ax(2), tq(kz2)*ms, code(kz2), sprintf('correct: %d', code(kz2)), -0.04, -0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q10_5');
end

% =========================================================================
%  Q10.6  Output drive: VOH/VOL vs load current, 74HC-like (5 V, 50 ohm) vs 74LVC-like (3.3 V, 12 ohm)
% =========================================================================
function q6(cfg)
m = newModel('q10_6_output_drive');
fam = {'h', 5, 50; 'l', 3.3, 12};
for k = 1:2
    s = fam{k, 1}; vd = fam{k, 2}; ron = fam{k, 3};
    add(m, ['VDD' s], lib('V'), 'v0', num2str(vd)); w(m, ['VDD' s ':R1'], 'GND:L1');
    % output HIGH copy (input tied low) and output LOW copy (input tied high)
    add(m, ['Ih' s], lib('CI')); add(m, ['Il' s], lib('CI'));
    add(m, ['Rh' s], lib('R'), 'R', '1e6'); add(m, ['Rl' s], lib('R'), 'R', '1e6');
    inv(m, ['H' s], 'GND:L1', ['Rh' s ':L1'], ['VDD' s ':L1'], 'GND:L1', ron, vd);
    inv(m, ['L' s], ['VDD' s ':L1'], ['Rl' s ':L1'], ['VDD' s ':L1'], 'GND:L1', ron, vd);
    w(m, ['Rh' s ':R1'], 'GND:L1'); w(m, ['Rl' s ':R1'], 'GND:L1');
    w(m, ['Ih' s ':L1'], 'GND:L1'); w(m, ['Ih' s ':R2'], ['Rh' s ':L1']);
    w(m, ['Il' s ':L1'], ['Rl' s ':L1']); w(m, ['Il' s ':R2'], 'GND:L1');
    if k == 1
        drive(m, 'i', ['Ih' s ':R1'], [0 0; 1 0.04], 'A');
    else
        w(m, 'S2PS_i:R1', ['Ih' s ':R1']);
    end
    w(m, 'S2PS_i:R1', ['Il' s ':R1']);
    vMeas(m, ['oh' s], ['Rh' s ':L1'], 'GND:L1'); vMeas(m, ['ol' s], ['Rl' s ':L1'], 'GND:L1');
end
setSimNA(m, 1, 'MaxStep', '2e-3');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
I = linspace(0.3, 40, 398)'; at = @(tag, ma) interp1(sig(o, tag).t*40, sig(o, tag).y, ma);
fprintf('HC (5V): VOH at 4/20 mA = %.2f / %.2f V, VOL at 4/20 mA = %.2f / %.2f V\n', at('ohh', 4), at('ohh', 20), at('olh', 4), at('olh', 20));
fprintf('LVC (3.3V): VOH at 4/24 mA = %.2f / %.2f V, VOL at 4/24 mA = %.2f / %.2f V\n', at('ohl', 4), at('ohl', 24), at('oll', 4), at('oll', 24));
[f, ax] = newFig(2, [1.2 1.2]);
plot(ax(1), I, at('ohh', I), 'Color', C('red')); plot(ax(1), I, at('ohl', I), 'Color', C('blue'));
xlim(ax(1), [0 40]); ylim(ax(1), [0 5.6]); ylabel(ax(1), 'V_{OH} (V)');
ttl(f, 'Q10.6  V_{OH} and V_{OL} vs load current: 74HC-like (5 V) vs 74LVC-like (3.3 V) outputs');
legend(ax(1), {'74HC-like, 5 V (R_{on} 50 \Omega)', '74LVC-like, 3.3 V (R_{on} 12 \Omega)'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(1), 20, at('ohh', 20), sprintf('HC sourcing 20 mA: %.2f V (%.2f V lost)', at('ohh', 20), 5 - at('ohh', 20)), 0.04, 0.08, C('red'));
mark(ax(1), 24, at('ohl', 24), sprintf('LVC at 24 mA: %.2f V', at('ohl', 24)), 0.04, -0.12, C('blue'));
plot(ax(2), I, at('olh', I), 'Color', C('red')); plot(ax(2), I, at('oll', I), 'Color', C('blue'));
xlim(ax(2), [0 40]); ylim(ax(2), [0 2.6]); ylabel(ax(2), 'V_{OL} (V)'); xlabel(ax(2), 'load current (mA): sourced for V_{OH}, sunk for V_{OL}');
yline(ax(2), 0.8, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(2), 1, 0.92, 'TTL/LVTTL V_{IL} = 0.8 V', 'Color', C('gray'), 'FontSize', 8);
mark(ax(2), 20, at('olh', 20), sprintf('HC sinking 20 mA: V_{OL} = %.2f V', at('olh', 20)), -0.04, 0.2, C('red'));
mark(ax(2), 24, at('oll', 24), sprintf('LVC at 24 mA: %.2f V', at('oll', 24)), 0.04, 0.1, C('blue'));
footer(f, m); exportFig(f, cfg, 'q10_6');
end

% =========================================================================
%  Q10.7  Pull-down resistor on a bipolar TTL input (4 k input resistor, 5 V): input voltage vs resistor
% =========================================================================
function q7(cfg)
m = newModel('q10_7_ttl_input_pulldown');
add(m, 'V5', lib('V'), 'v0', '5'); w(m, 'V5:R1', 'GND:L1');
add(m, 'R1', lib('R'), 'R', '4e3'); w(m, 'V5:L1', 'R1:L1');
dp = {'Vf', '0.65', 'Ron', '5', 'Goff', '1e-9'};
add(m, 'Din', lib('D'), dp{:}); add(m, 'Dbc', lib('D'), dp{:}); add(m, 'Dbe2', lib('D'), dp{:}); add(m, 'Dbe3', lib('D'), dp{:});
w(m, 'R1:R1', 'Din:L1'); w(m, 'R1:R1', 'Dbc:L1'); w(m, 'Dbc:R1', 'Dbe2:L1'); w(m, 'Dbe2:R1', 'Dbe3:L1'); w(m, 'Dbe3:R1', 'GND:L1');
add(m, 'Rpd', lib('VR')); w(m, 'Din:R1', 'Rpd:L2'); w(m, 'Rpd:R1', 'GND:L1');
t = linspace(0, 1, 401)'; rr = 10.^(1 + 4*t);
drive(m, 'r', 'Rpd:L1', [t rr], 'Ohm');
iMeas(m, 'ich', 'Dbe3:R1', 'GND:L1');
vMeas(m, 'vin', 'Din:R1', 'GND:L1');
setSimNA(m, 1, 'MaxStep', '2e-3');
o = sim(m); vin = sig(o, 'vin');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
R = 10.^linspace(1, 5, 801)'; v = interp1(vin.t, vin.y, log10(R)/4 - 0.25);
iil = (5 - 0.65 - interp1(R, v, 10))/4e3;
k08 = find(v >= 0.8, 1); r08 = R(k08); vflo = v(end);
fprintf('IIL (input shorted) %.2f mA; 0.8 V reached at R = %.0f ohm; Vin with 1k %.2f V, 10k %.2f V, 100k %.2f V\n', 1e3*iil, r08, interp1(R, v, 1e3), interp1(R, v, 1e4), vflo);
[f, ax] = newFig(1, 1.6);
patch(ax, [10 1e5 1e5 10], [0.8 0.8 2.0 2.0], [0.93 0.93 0.93], 'EdgeColor', 'none', 'HandleVisibility', 'off');
plot(ax, R, v, 'Color', C('red')); plot(ax, R, 0*R, '--', 'Color', C('blue'));
set(ax, 'XScale', 'log'); xlim(ax, [10 1e5]); ylim(ax, [-0.2 2.6]);
text(ax, 13, 1.85, 'undefined (0.8 ... 2.0 V)', 'Color', C('gray'), 'FontSize', 8);
ylabel(ax, 'input voltage (V)'); xlabel(ax, 'pull-down resistor to ground (\Omega)');
ttl(f, 'Q10.7  Pull-down resistor on a TTL input (4 k\Omega input resistor, 5 V) vs on a CMOS input');
legend(ax, {'TTL input: the input sources current into the resistor', 'CMOS input: no input current, any resistor works'}, 'Location', 'northwest', 'Box', 'off');
mark(ax, r08, 0.8, sprintf('V_{IL} = 0.8 V reached at only %.0f \\Omega', r08), -0.05, 0.12, C('red'));
mark(ax, 1e4, interp1(R, v, 1e4), sprintf('10 k\\Omega: %.2f V, reads as HIGH', interp1(R, v, 1e4)), -0.02, -0.3, C('red'));
footer(f, m); exportFig(f, cfg, 'q10_7');
end

% =========================================================================
%  Q10.8  Bus contention: two three-state drivers (15 ohm, 3.3 V) overlap for 30 ns at turnaround
% =========================================================================
function q8(cfg)
m = newModel('q10_8_bus_contention');
add(m, 'VDD', lib('V'), 'v0', '3.3'); w(m, 'VDD:R1', 'GND:L1');
addp(m, 'Cb', lib('C'), capP(30e-12, 0)); w(m, 'Cb:R1', 'GND:L1');
iSensor(m, 'ia'); w(m, 'VDD:L1', 'IS_ia:L1');
iSensor(m, 'ib'); w(m, 'IS_ib:R2', 'GND:L1');
tri(m, 'A', 'gA', 'Cb:L1', 'IS_ia:R2', 'GND:L1', 15);
tri(m, 'B', 'gB', 'Cb:L1', 'VDD:L1', 'IS_ib:L1', 15);
T = 300e-9; e = 1e-9;
% A: drives HIGH 20..130 ns (pg = 0, ng = 0), else Hi-Z (pg = 3.3, ng = 0); B: drives LOW from 100 ns (pg = 3.3, ng = 3.3)
w(m, gsrc(m, 'pa', [0 3.3; 20e-9 0; 130e-9 3.3; T 3.3], e), 'MPA:L1'); w(m, 'GND:L1', 'MNA:L1');
w(m, 'VDD:L1', 'MPB:L1'); w(m, gsrc(m, 'nb', [0 0; 100e-9 3.3; 250e-9 3.3], e), 'MNB:L1');
vMeas(m, 'bus', 'Cb:L1', 'GND:L1');
setSimNA(m, T, 'MaxStep', '2e-10');
o = sim(m); bus = sig(o, 'bus'); ia = sig(o, 'ia'); ib = sig(o, 'ib');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = ia.t > 105e-9 & ia.t < 128e-9;
ic = mean(ia.y(z)); vb = mean(interp1(bus.t, bus.y, ia.t(z)));
tq = linspace(95e-9, 140e-9, 20001)'; E = trapz(tq, 3.3*interp1(ia.t, ia.y, tq));
fprintf('contention: current %.1f mA, bus at %.2f V, power %.0f mW, energy wasted in 30 ns %.2f nJ\n', 1e3*ic, vb, 1e3*3.3*ic, 1e9*E);
[f, ax] = newFig(2, [1.1 1.2]);
ns = 1e9;
patch(ax(1), [100 130 130 100], [-0.3 -0.3 4.4 4.4], [1 0.92 0.92], 'EdgeColor', 'none', 'HandleVisibility', 'off');
plot(ax(1), bus.t*ns, bus.y, 'Color', C('dark'));
yline(ax(1), 0.8, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); yline(ax(1), 2.0, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(1), [0 300]); ylim(ax(1), [-0.3 4.4]); ylabel(ax(1), 'bus (V)');
text(ax(1), 30, 3.9, 'A drives HIGH', 'FontSize', 8, 'Color', C('blue')); text(ax(1), 175, 3.9, 'B drives LOW', 'FontSize', 8, 'Color', C('red'));
text(ax(1), 101, 3.9, 'both on', 'FontSize', 8, 'Color', C('red'));
ttl(f, 'Q10.8  Bus turnaround with 30 ns enable overlap: two 15 \Omega three-state drivers fight on a 3.3 V bus');
mark(ax(1), 115, vb, sprintf('bus stuck at %.2f V: neither 0 nor 1', vb), 0.08, 0.05, C('dark'));
plot(ax(2), ia.t*ns, 1e3*ia.y, 'Color', C('blue')); plot(ax(2), ib.t*ns, 1e3*ib.y, '--', 'Color', C('red'));
xlim(ax(2), [0 300]); ylim(ax(2), [-20 180]); ylabel(ax(2), 'current (mA)'); xlabel(ax(2), 'time (ns)');
legend(ax(2), {'A: current from V_{DD}', 'B: current into GND'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(2), 115, 1e3*ic, sprintf('%.0f mA straight from V_{DD} to GND (%.0f mW per driver pair)', 1e3*ic, 1e3*3.3*ic), 0.08, 0.12, C('blue'));
footer(f, m); exportFig(f, cfg, 'q10_8');
end

% =========================================================================
%  Q10.9  Open-drain line released: 4.7 k vs 1 k pull-up, 100 pF bus, 10 pF coupling from a 25 MHz clock trace
% =========================================================================
function q9(cfg)
m = newModel('q10_9_open_drain_noise');
add(m, 'VDD', lib('V'), 'v0', '3.3'); w(m, 'VDD:R1', 'GND:L1');
add(m, 'Vag', lib('CV')); w(m, 'Vag:R2', 'GND:L1'); add(m, 'Rag', lib('R'), 'R', '20'); w(m, 'Vag:L1', 'Rag:L1');
T = 2.5e-6; tt = (0:20e-9:T)'; [ta, ua] = pwl([tt 3.3*mod((0:numel(tt) - 1)', 2)], 1e-9);
drive(m, 'ag', 'Vag:R1', [ta ua], 'V');
rp = [4.7e3 1e3]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Rp' s], lib('R'), 'R', num2str(rp(k))); addp(m, ['MN' s], elib('NMOS'), mosN(10));
    addp(m, ['Cb' s], lib('C'), capP(100e-12, 0)); addp(m, ['Cc' s], lib('C'), capP(10e-12, 0));
    w(m, 'VDD:L1', ['Rp' s ':L1']); w(m, ['Rp' s ':R1'], ['MN' s ':R1']); w(m, ['MN' s ':R2'], 'GND:L1');
    w(m, ['Rp' s ':R1'], ['Cb' s ':L1']); w(m, ['Cb' s ':R1'], 'GND:L1');
    w(m, ['Rp' s ':R1'], ['Cc' s ':L1']); w(m, ['Cc' s ':R1'], 'Rag:R1');
    if k == 1, g = gsrc(m, 'g', [0 3.3; 0.3e-6 0; 1.8e-6 3.3], 2e-9); end
    w(m, g, ['MN' s ':L1']);
    vMeas(m, ['v' s], ['Rp' s ':R1'], 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '1e-9');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
na = numel(xings(struct('t', va.t(va.t > 0.35e-6 & va.t < 1.75e-6), 'y', va.y(va.t > 0.35e-6 & va.t < 1.75e-6)), 1.65, 0));
nb = numel(xings(struct('t', vb.t(vb.t > 0.35e-6 & vb.t < 1.75e-6), 'y', vb.y(vb.t > 0.35e-6 & vb.t < 1.75e-6)), 1.65, 0));
nfa = numel(xings(struct('t', va.t(va.t > 1.75e-6), 'y', va.y(va.t > 1.75e-6)), 1.65, 0));
ra = xings(va, 1.65, 1); ra = ra(ra > 0.3e-6 & ra < 1.8e-6);
fprintf('threshold crossings on release: 4.7k %d, 1k %d; on the falling edge (4.7k): %d; first rise crossing 4.7k at %.0f ns after release\n', na, nb, nfa, 1e9*(ra(1) - 0.3e-6));
[f, ax] = newFig(2, [1.2 1.3]);
us = 1e6;
plot(ax(1), va.t*us, va.y, 'Color', C('red')); yline(ax(1), 1.65, '--', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(1), [0 2.5]); ylim(ax(1), [-0.8 4.4]); ylabel(ax(1), '4.7 k\Omega pull-up (V)');
ttl(f, 'Q10.9  Open-drain line (100 pF), 10 pF coupling from a 25 MHz trace: 4.7 k\Omega vs 1 k\Omega pull-up');
mark(ax(1), ra(1)*us, 1.65, sprintf('released at 0.3 µs: the receiver (1.65 V threshold) sees %d edges', na), 0.05, -0.3, C('red'));
mark(ax(1), 1.82, 1.65, sprintf('active pull-down: %d clean edge', nfa), 0.03, -0.25, C('dark'));
plot(ax(2), vb.t*us, vb.y, 'Color', C('blue')); yline(ax(2), 1.65, '--', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(2), [0 2.5]); ylim(ax(2), [-0.8 4.4]); ylabel(ax(2), '1 k\Omega pull-up (V)'); xlabel(ax(2), 'time (µs)');
rb = xings(vb, 1.65, 1); rb = rb(rb > 0.3e-6 & rb < 1.8e-6);
mark(ax(2), rb(1)*us, 1.65, sprintf('4.7\\times faster edge: only %d edge seen', nb), 0.08, -0.3, C('blue'));
footer(f, m); exportFig(f, cfg, 'q10_9');
end

% =========================================================================
%  Q10.10  Bus-hold: released three-state bus with 10 uA leakage; no keeper / keeper / keeper + 47 k pull-down
% =========================================================================
function q10(cfg)
m = newModel('q10_10_bus_hold');
add(m, 'VDD', lib('V'), 'v0', '3.3'); w(m, 'VDD:R1', 'GND:L1');
T = 25e-6; nm = {'a', 'b', 'c'};
for k = 1:3
    s = nm{k}; bus = ['Cb' s ':L1'];
    addp(m, ['Cb' s], lib('C'), capP(50e-12, 0)); w(m, ['Cb' s ':R1'], 'GND:L1');
    add(m, ['Il' s], lib('CI')); w(m, ['Il' s ':L1'], 'GND:L1'); w(m, ['Il' s ':R2'], bus);
    tri(m, ['D' s], 'g', bus, 'VDD:L1', 'GND:L1', 25);
    if k == 1
        drive(m, 'il', ['Il' s ':R1'], [0 10e-6; T 10e-6], 'A');
        pg = gsrc(m, 'pg', [0 3.3; 0.5e-6 0; 2e-6 3.3], 5e-9);
    else
        w(m, 'S2PS_il:R1', ['Il' s ':R1']);
    end
    w(m, pg, ['MPD' s ':L1']); w(m, 'GND:L1', ['MND' s ':L1']);
    if k >= 2
        addp(m, ['Cx' s], lib('C'), capP(1e-13, 0)); w(m, ['Cx' s ':R1'], 'GND:L1');
        inv(m, ['K1' s], bus, ['Cx' s ':L1'], 'VDD:L1', 'GND:L1', 1e3);
        inv(m, ['K2' s], ['Cx' s ':L1'], bus, 'VDD:L1', 'GND:L1', 10e3);
    end
    if k == 3
        add(m, 'Rpd', lib('R'), 'R', '47e3'); w(m, bus, 'Rpd:L1'); w(m, 'Rpd:R1', 'GND:L1');
    end
    % receiver: CMOS inverter, supply current logged
    iSensor(m, ['ir' s]); w(m, 'VDD:L1', ['IS_ir' s ':L1']);
    addp(m, ['Co' s], lib('C'), capP(1e-12, 0)); w(m, ['Co' s ':R1'], 'GND:L1');
    inv(m, ['R' s], bus, ['Co' s ':L1'], ['IS_ir' s ':R2'], 'GND:L1', 25);
    vMeas(m, ['v' s], bus, 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '2e-8');
o = sim(m); v = {sig(o, 'va'), sig(o, 'vb'), sig(o, 'vc')}; ir = sig(o, 'ira');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fin = cellfun(@(s) s.y(end), v);
tm = xings(v{1}, 1.65, -1); [ipk, kp] = max(ir.y(ir.t > 3e-6)); tk = ir.t(ir.t > 3e-6);
fprintf('bus after 25 us: no keeper %.2f V, keeper %.2f V, keeper+47k pull-down %.2f V\n', fin);
fprintf('no keeper: crosses 1.65 V at %.1f us; receiver crowbar peak %.2f mA at %.1f us; pull-down current with keeper %.0f uA\n', 1e6*tm(1), 1e3*ipk, 1e6*tk(kp), 1e6*fin(3)/47e3);
[f, ax] = newFig(2, [1.4 0.9]);
us = 1e6; cols = {C('red'), C('green'), C('orange')};
for k = 1:3, plot(ax(1), v{k}.t*us, v{k}.y, 'Color', cols{k}); end
yline(ax(1), 1.65, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(1), [0 25]); ylim(ax(1), [-0.3 4.6]); ylabel(ax(1), 'bus (V)');
ttl(f, 'Q10.10  Bus released at 2 µs (10 µA leakage, 50 pF): no keeper, bus-hold, bus-hold + 47 k\Omega');
legend(ax(1), {'no keeper: floats down', 'bus-hold keeper', 'bus-hold + 47 k\Omega pull-down'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 1e6*tm(1), 1.65, sprintf('floating bus crosses mid-rail at %.1f µs', 1e6*tm(1)), -0.04, -0.2, cols{1});
mark(ax(1), 24, interp1(v{3}.t, v{3}.y, 24e-6), sprintf('keeper beats the pull-down: still %.2f V (HIGH)', fin(3)), -0.02, -0.13, cols{3});
plot(ax(2), ir.t*us, 1e3*ir.y, 'Color', cols{1});
xlim(ax(2), [0 25]); ylim(ax(2), [-0.5 8]); ylabel(ax(2), 'receiver I_{DD} (mA)'); xlabel(ax(2), 'time (µs)');
mark(ax(2), 1e6*tk(kp), 1e3*ipk, sprintf('receiver crowbar current %.1f mA while the input sits near mid-rail', 1e3*ipk), 0.04, -0.15, cols{1});
footer(f, m); exportFig(f, cfg, 'q10_10');
end

% =========================================================================
%  Q10.11  Static hazard in F = A·B + A'·C (B = C = 1) built from NAND gates, and the consensus-term fix
% =========================================================================
function q11(cfg)
m = newModel('q10_11_static_hazard');
a = lsrc(m, 'a', [0 3.3; 50e-9 0; 150e-9 3.3; 250e-9 3.3]);
one = lsrc(m, 'one', [0 3.3; 250e-9 3.3]);
lg(m, 'N1', 'NOT', 15); lg(m, 'G1', 'NAND', 6); lg(m, 'G2', 'NAND', 6); lg(m, 'F', 'NAND', 6);
lg(m, 'G3', 'NAND', 6); lg(m, 'H', 'AND', 6); lg(m, 'F2', 'NAND', 6);
w(m, a, 'N1:L1'); w(m, a, 'G1:L1'); w(m, one, 'G1:L2'); w(m, 'N1:R1', 'G2:L1'); w(m, one, 'G2:L2');
w(m, 'G1:R1', 'F:L1'); w(m, 'G2:R1', 'F:L2');
w(m, one, 'G3:L1'); w(m, one, 'G3:L2'); w(m, 'G1:R1', 'H:L1'); w(m, 'G2:R1', 'H:L2');
w(m, 'H:R1', 'F2:L1'); w(m, 'G3:R1', 'F2:L2');
ld(m, 'F:R1', 'f'); ld(m, 'F2:R1', 'f2'); ld(m, 'G1:R1', 'g1'); ld(m, 'G2:R1', 'g2'); vMeas(m, 'a', a, 'GND:L1');
setSimNA(m, 250e-9, 'MaxStep', '1e-10');
o = sim(m); va = sig(o, 'a'); f1 = sig(o, 'f'); f2 = sig(o, 'f2'); g1 = sig(o, 'g1'); g2 = sig(o, 'g2');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
xf = xings(f1, 1.65, 0); xf = xf(xf > 30e-9); gw = xf(2) - xf(1); [vmin, km] = min(f1.y + 10*(f1.t < 30e-9));
fprintf('glitch on F: %.1f ns wide (from %.1f to %.1f ns), dips to %.2f V; fixed output min %.2f V\n', 1e9*gw, 1e9*xf(1), 1e9*xf(2), vmin, min(f2.y(f2.t > 10e-9)));
[f, ax] = newFig(4, [0.6 0.8 0.8 0.8]);
ns = 1e9;
plot(ax(1), va.t*ns, va.y, 'Color', C('dark')); ylabel(ax(1), 'A'); ylim(ax(1), [-0.5 4]); xlim(ax(1), [30 200]);
plot(ax(2), g1.t*ns, g1.y, 'Color', C('blue')); plot(ax(2), g2.t*ns, g2.y, 'Color', C('orange'));
ylabel(ax(2), 'NAND outputs'); ylim(ax(2), [-0.5 4.6]); xlim(ax(2), [30 200]);
text(ax(2), 88, 2.6, '(A·B)''', 'Color', C('blue'), 'FontSize', 8);
text(ax(2), 88, 0.8, '(A''·C)'': late, it waits for the inverter', 'Color', C('orange'), 'FontSize', 8);
plot(ax(3), f1.t*ns, f1.y, 'Color', C('red')); ylabel(ax(3), 'F'); ylim(ax(3), [-0.5 4.6]); xlim(ax(3), [30 200]);
mark(ax(3), f1.t(km)*ns, vmin, sprintf('%.1f ns glitch to %.2f V: F should stay 1', 1e9*gw, vmin), 0.05, 0.05, C('red'));
plot(ax(4), f2.t*ns, f2.y, 'Color', C('green')); ylabel(ax(4), 'F with B·C'); ylim(ax(4), [-0.5 4.6]); xlim(ax(4), [30 200]);
xlabel(ax(4), 'time (ns)');
mark(ax(4), 75, interp1(f2.t, f2.y, 75e-9), 'consensus term B·C holds F = 1: no glitch', 0.05, -0.35, C('green'));
ttl(f, 'Q10.11  F = A·B + A''·C with B = C = 1 (6 ns NANDs, 15 ns inverter): static-1 hazard when A falls');
footer(f, m); exportFig(f, cfg, 'q10_11');
end

% =========================================================================
%  Q10.12  2-to-4 decoder chip-select: address 01 -> 10 with a skewed A0 line; strobed (enable-gated) fix
% =========================================================================
function q12(cfg)
m = newModel('q10_12_decoder_glitch');
T = 120e-9;
T = 140e-9; nm = {'a1', 'a0'}; cl = [10e-12 200e-12]; ev = {[0 0; 40e-9 3.3; T 3.3], [0 3.3; 40e-9 0; T 0]};
for k = 1:2
    s = nm{k};
    add(m, ['V' s], lib('CV')); add(m, ['R' s], lib('R'), 'R', '50'); addp(m, ['C' s], lib('C'), capP(cl(k), ev{k}(1, 2)));
    w(m, ['V' s ':R2'], 'GND:L1'); w(m, ['V' s ':L1'], ['R' s ':L1']); w(m, ['R' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    [tt, uu] = pwl(ev{k}, 1e-9); drive(m, s, ['V' s ':R1'], [tt uu], 'V');
    vMeas(m, s, ['C' s ':L1'], 'GND:L1');
end
en = lsrc(m, 'en', [0 3.3; 70e-9 0; 110e-9 3.3; T 3.3]);
lg(m, 'CS3', 'NAND', 4); lg(m, 'N1', 'NOT', 4); lg(m, 'CS2', 'NAND', 4); lg(m, 'GT', 'OR', 4);
w(m, 'Ra1:R1', 'CS3:L1'); w(m, 'Ra0:R1', 'CS3:L2');
w(m, 'Ra0:R1', 'N1:L1'); w(m, 'Ra1:R1', 'CS2:L1'); w(m, 'N1:R1', 'CS2:L2');
w(m, 'CS3:R1', 'GT:L1'); w(m, en, 'GT:L2');
ld(m, 'CS3:R1', 'cs3'); ld(m, 'CS2:R1', 'cs2'); ld(m, 'GT:R1', 'gt'); vMeas(m, 'en', en, 'GND:L1');
setSimNA(m, T, 'MaxStep', '1e-10');
o = sim(m); a1 = sig(o, 'a1'); a0 = sig(o, 'a0'); cs3 = sig(o, 'cs3'); cs2 = sig(o, 'cs2'); gt = sig(o, 'gt'); en_ = sig(o, 'en');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
xc = xings(cs3, 1.65, 0); xc = xc(xc > 35e-9); [vmin, km] = min(cs3.y + 10*(cs3.t < 35e-9));
fprintf('CS3 crossings after 15 ns: %s, min %.2f V at %.1f ns\n', mat2str(1e9*xc', 3), vmin, 1e9*cs3.t(km));
fprintf('CS3 (address 11) false pulse: %.1f ns wide, min %.2f V; gated CS3 min %.2f V\n', 1e9*(xc(2) - xc(1)), vmin, min(gt.y));
[f, ax] = newFig(3, [0.9 1.0 1.0]);
ns = 1e9;
plot(ax(1), a1.t*ns, a1.y, 'Color', C('blue')); plot(ax(1), a0.t*ns, a0.y, 'Color', C('orange'));
yline(ax(1), 1.65, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(1), [25 140]); ylim(ax(1), [-0.4 4.6]); ylabel(ax(1), 'address (V)');
legend(ax(1), {'A1 (10 pF, fast)', 'A0 (200 pF, slow)'}, 'Location', 'east', 'Box', 'off');
plot(ax(2), cs2.t*ns, cs2.y, 'Color', C('green')); plot(ax(2), cs3.t*ns, cs3.y, 'Color', C('red'));
xlim(ax(2), [25 140]); ylim(ax(2), [-0.4 5.6]); ylabel(ax(2), 'chip selects (V)');
legend(ax(2), {'CS2'' (address 10, wanted)', 'CS3'' (address 11)'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(2), cs3.t(km)*ns, vmin, sprintf('false CS3'' pulse: %.1f ns', 1e9*(xc(2) - xc(1))), -0.06, -0.05, C('red'));
plot(ax(3), en_.t*ns, en_.y, ':', 'Color', C('gray')); plot(ax(3), gt.t*ns, gt.y, 'Color', C('blue'));
xlim(ax(3), [25 140]); ylim(ax(3), [-0.4 4.6]); ylabel(ax(3), 'strobed CS3'' (V)'); xlabel(ax(3), 'time (ns)');
legend(ax(3), {'enable strobe G'' (LOW 70-110 ns)', 'CS3'' gated by the strobe'}, 'Location', 'southwest', 'Box', 'off');
mark(ax(3), 50, interp1(gt.t, gt.y, 50e-9), 'no glitch while the strobe is HIGH', -0.02, -0.3, C('blue'));
ttl(f, 'Q10.12  2-to-4 address decoder, address 01 \rightarrow 10 with a slow A0 line: false chip select and the fix');
footer(f, m); exportFig(f, cfg, 'q10_12');
end

% =========================================================================
%  Q10.13  F(A,B,C) = sum m(0,1,4,5,6): canonical sum of products vs K-map result B' + A·C'
% =========================================================================
function q13(cfg)
m = newModel('q10_13_kmap_minimize');
T = 8*60e-9; ts = (0:7)'*60e-9;
bitsrc = {'A', 4; 'B', 2; 'C', 1}; nd = struct();
for k = 1:3
    v = 3.3*bitand((0:7)', bitsrc{k, 2}) > 0; [tt, uu] = pwl([ts 3.3*v; T 3.3*v(end)], 1e-9);
    nd.(bitsrc{k, 1}) = lsrc(m, bitsrc{k, 1}, [tt uu], 0);
end
for k = 1:3, x = bitsrc{k, 1}; lg(m, ['N' x], 'NOT', 5); w(m, nd.(x), ['N' x ':L1']); end
lit = @(x, b) iif(b, nd.(x), ['N' x ':R1']);
mins = [0 1 4 5 6];
for j = 1:5
    b = bitget(mins(j), [3 2 1]);
    s = sprintf('M%d', j);
    lg(m, [s 'a'], 'AND', 5); lg(m, [s 'b'], 'AND', 5);
    w(m, lit('A', b(1)), [s 'a:L1']); w(m, lit('B', b(2)), [s 'a:L2']);
    w(m, [s 'a:R1'], [s 'b:L1']); w(m, lit('C', b(3)), [s 'b:L2']);
end
lg(m, 'O1', 'OR', 5); lg(m, 'O2', 'OR', 5); lg(m, 'O3', 'OR', 5); lg(m, 'O4', 'OR', 5);
w(m, 'M1b:R1', 'O1:L1'); w(m, 'M2b:R1', 'O1:L2'); w(m, 'M3b:R1', 'O2:L1'); w(m, 'M4b:R1', 'O2:L2');
w(m, 'O1:R1', 'O3:L1'); w(m, 'O2:R1', 'O3:L2'); w(m, 'O3:R1', 'O4:L1'); w(m, 'M5b:R1', 'O4:L2');
lg(m, 'P1', 'AND', 5); lg(m, 'P2', 'OR', 5);
w(m, nd.A, 'P1:L1'); w(m, 'NC:R1', 'P1:L2'); w(m, 'NB:R1', 'P2:L1'); w(m, 'P1:R1', 'P2:L2');
ld(m, 'O4:R1', 'fu'); ld(m, 'P2:R1', 'fm');
for k = 1:3, vMeas(m, lower(bitsrc{k, 1}), nd.(bitsrc{k, 1}), 'GND:L1'); end
setSimNA(m, T, 'MaxStep', '2e-10');
o = sim(m); fu = sig(o, 'fu'); fm = sig(o, 'fm'); va = sig(o, 'a'); vb = sig(o, 'b'); vc = sig(o, 'c');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
lu = interp1(fu.t, fu.y, ts + 55e-9) > 1.65; lm = interp1(fm.t, fm.y, ts + 55e-9) > 1.65;
xu = xings(fu, 1.65, 0); xm = xings(fm, 1.65, 0);
du = xu(xu > 115e-9 & xu < 175e-9); dm = xm(xm > 115e-9 & xm < 175e-9);
fprintf('truth table canonical: %s ; minimized: %s\n', mat2str(double(lu')), mat2str(double(lm')));
fprintf('delay after input change at 120 ns: canonical %.1f ns, minimized %.1f ns\n', 1e9*(du(1) - 120e-9), 1e9*(dm(1) - 120e-9));
[f, ax] = newFig(3, [0.9 0.8 0.8]);
ns = 1e9;
plot(ax(1), va.t*ns, va.y + 8, 'Color', C('dark')); plot(ax(1), vb.t*ns, vb.y + 4, 'Color', C('dark')); plot(ax(1), vc.t*ns, vc.y, 'Color', C('dark'));
text(ax(1), 482, 9.6, 'A', 'FontSize', 8); text(ax(1), 482, 5.6, 'B', 'FontSize', 8); text(ax(1), 482, 1.6, 'C', 'FontSize', 8);
for k = 0:7, text(ax(1), k*60 + 22, 12.4, sprintf('m%d', k), 'FontSize', 7.5, 'Color', C('gray')); end
xlim(ax(1), [0 480]); ylim(ax(1), [-0.5 13.5]); set(ax(1), 'YTick', []); ylabel(ax(1), 'inputs');
plot(ax(2), fu.t*ns, fu.y, 'Color', C('red')); xlim(ax(2), [0 480]); ylim(ax(2), [-0.5 4.6]); ylabel(ax(2), 'canonical SOP');
mark(ax(2), du(1)*ns, 1.65, sprintf('17 gates, 6 levels: %.0f ns', 1e9*(du(1) - 120e-9)), 0.02, 0.25, C('red'));
plot(ax(3), fm.t*ns, fm.y, 'Color', C('green')); xlim(ax(3), [0 480]); ylim(ax(3), [-0.5 4.6]); ylabel(ax(3), 'B'' + A·C''');
mark(ax(3), dm(1)*ns, 1.65, sprintf('4 gates, 3 levels: %.0f ns delay, same truth table', 1e9*(dm(1) - 120e-9)), 0.04, 0.25, C('green'));
xlabel(ax(3), 'time (ns): inputs count 000 ... 111, 60 ns per state');
ttl(f, 'Q10.13  F = \Sigmam(0,1,4,5,6): canonical sum of products vs the K-map result B'' + A·C'' (5 ns gates)');
footer(f, m); exportFig(f, cfg, 'q10_13');
end

% =========================================================================
%  Q10.14  8-bit parity: XOR chain vs balanced tree, inputs arriving with 0-7 ns skew: glitch transitions
% =========================================================================
function q14(cfg)
m = newModel('q10_14_parity_glitch_power');
rng(7); nv = 12; Tv = 60e-9; T = nv*Tv; vec = randi([0 1], nv, 8);
for b = 1:8
    tt = (0:nv - 1)'*Tv + (b - 1)*1e-9; ev = [0 3.3*vec(1, b); tt(2:end) 3.3*vec(2:end, b); T 3.3*vec(end, b)];
    src(b) = string(lsrc(m, sprintf('b%d', b), ev, 0.5e-9)); %#ok<AGROW>
end
% chain: c1 = b1^b2, c2 = c1^b3, ... c7
for k = 1:7
    lg(m, sprintf('C%d', k), 'XOR', 4);
    if k == 1, w(m, char(src(1)), 'C1:L1'); else, w(m, sprintf('C%d:R1', k - 1), sprintf('C%d:L1', k)); end
    w(m, char(src(k + 1)), sprintf('C%d:L2', k));
    ld(m, sprintf('C%d:R1', k), sprintf('c%d', k));
end
% tree: t1..t4 pairs, t5 = t1^t2, t6 = t3^t4, t7 = t5^t6
for k = 1:4
    lg(m, sprintf('T%d', k), 'XOR', 4); w(m, char(src(2*k - 1)), sprintf('T%d:L1', k)); w(m, char(src(2*k)), sprintf('T%d:L2', k));
end
lg(m, 'T5', 'XOR', 4); lg(m, 'T6', 'XOR', 4); lg(m, 'T7', 'XOR', 4);
w(m, 'T1:R1', 'T5:L1'); w(m, 'T2:R1', 'T5:L2'); w(m, 'T3:R1', 'T6:L1'); w(m, 'T4:R1', 'T6:L2'); w(m, 'T5:R1', 'T7:L1'); w(m, 'T6:R1', 'T7:L2');
for k = 1:7, ld(m, sprintf('T%d:R1', k), sprintf('t%d', k)); end
setSimNA(m, T, 'MaxStep', '1e-10');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
nc = 0; nt = 0;
for k = 1:7
    nc = nc + numel(xings(sig(o, sprintf('c%d', k)), 1.65, 0)); nt = nt + numel(xings(sig(o, sprintf('t%d', k)), 1.65, 0));
end
par = mod(sum(vec, 2), 2); nideal = sum(abs(diff(par)));
oc = sig(o, 'c7'); ot = sig(o, 't7');
noc = numel(xings(oc, 1.65, 0)); not_ = numel(xings(ot, 1.65, 0));
E = @(n) n/2*10e-12*3.3^2;
fprintf('node transitions over %d vectors: chain %d, tree %d; output transitions: chain %d, tree %d, needed %d\n', nv - 1, nc, nt, noc, not_, nideal);
fprintf('switching energy (10 pF per node): chain %.2f nJ, tree %.2f nJ\n', 1e9*E(nc), 1e9*E(nt));
[f, ax] = newFig(2, [1.1 1.1]);
ns = 1e9;
plot(ax(1), oc.t*ns, oc.y, 'Color', C('red')); plot(ax(1), ot.t*ns, ot.y + 5, 'Color', C('green'));
xlim(ax(1), [0 T*ns]); ylim(ax(1), [-0.5 12.5]); set(ax(1), 'YTick', [0 3.3 5 8.3], 'YTickLabel', {'0', '3.3', '0', '3.3'}); ylabel(ax(1), 'parity output (V)');
text(ax(1), 5, 11.3, sprintf('balanced tree (3 levels): %d output edges', not_), 'FontSize', 8, 'Color', C('green'));
text(ax(1), 5, 4.4, sprintf('chain (7 levels): %d output edges for %d real parity changes', noc, nideal), 'FontSize', 8, 'Color', C('red'));
ttl(f, 'Q10.14  8-bit XOR parity with 0-7 ns input skew: chain vs balanced tree, 11 random input vectors');
for k = 1:7
    s = sig(o, sprintf('c%d', k)); plot(ax(2), s.t*ns, s.y/3.3*0.8 + k - 1, 'Color', C('red'), 'LineWidth', 1);
end
xlim(ax(2), [0 T*ns]); ylim(ax(2), [-0.3 8.2]); set(ax(2), 'YTick', 0.4 + (0:6), 'YTickLabel', {'c1', 'c2', 'c3', 'c4', 'c5', 'c6', 'c7'});
ylabel(ax(2), 'chain nodes'); xlabel(ax(2), 'time (ns)');

text(ax(2), 8, 7.75, sprintf('all chain nodes: %d transitions (tree: %d) = %.2f vs %.2f nJ at 10 pF/node', nc, nt, 1e9*E(nc), 1e9*E(nt)), ...
    'FontSize', 7.8, 'Color', C('red'), 'BackgroundColor', 'w', 'EdgeColor', C('red'), 'Margin', 1.5);
footer(f, m); exportFig(f, cfg, 'q10_14');
end

% =========================================================================
%  Q10.15  The hazard glitch of Q10.11 (3 ns gates) seen by a 1 GHz scope, a 20 MHz scope, a 100 MS/s analyzer and a flip-flop
% =========================================================================
function q15(cfg)
m = newModel('q10_15_glitch_visibility');
a = lsrc(m, 'a', [0 3.3; 40e-9 0; 100e-9 3.3; 160e-9 0; 220e-9 3.3; 280e-9 0; 340e-9 3.3; 400e-9 3.3]);
one = lsrc(m, 'one', [0 3.3; 400e-9 3.3]);
lg(m, 'N1', 'NOT', 4); lg(m, 'G1', 'NAND', 2); lg(m, 'G2', 'NAND', 2); lg(m, 'F', 'NAND', 2);
w(m, a, 'N1:L1'); w(m, a, 'G1:L1'); w(m, one, 'G1:L2'); w(m, 'N1:R1', 'G2:L1'); w(m, one, 'G2:L2');
w(m, 'G1:R1', 'F:L1'); w(m, 'G2:R1', 'F:L2');
% 20 MHz scope channel: RC low-pass (8 ns)
add(m, 'Rbw', lib('R'), 'R', '800'); addp(m, 'Cbw', lib('C'), capP(10e-12, 3.3));
w(m, 'F:R1', 'Rbw:L1'); w(m, 'Rbw:R1', 'Cbw:L1'); w(m, 'Cbw:R1', 'GND:L1');
% falling-edge-triggered flip-flop wired as a toggle (D = Q'): counts every falling edge of F
addp(m, 'FF', elib('DFF'), [lgp(4) {'edgeTrigger', 'ee.enum.ic.edgeTrigger.falling', 'tSetup', '1', 'tHold', '0.5'}]);
w(m, 'F:R1', 'FF:L2'); w(m, 'FF:R2', 'FF:L1');
ld(m, 'FF:R1', 'q'); ld(m, 'F:R1', 'f'); vMeas(m, 'bw', 'Cbw:L1', 'GND:L1'); vMeas(m, 'a', a, 'GND:L1');
setSimNA(m, 400e-9, 'MaxStep', '5e-11');
o = sim(m); f1 = sig(o, 'f'); bw = sig(o, 'bw'); q = sig(o, 'q'); va = sig(o, 'a');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
xf = xings(f1, 1.65, 0); xf = xf(xf > 30e-9); gw = xf(2) - xf(1);
ts = (3e-9:10e-9:400e-9)'; la = interp1(f1.t, f1.y, ts) > 1.65; nla = sum(~la);
nq = numel(xings(q, 1.65, 0));
fprintf('glitch width %.1f ns, %d glitches; 20 MHz scope min %.2f V; analyzer samples LOW %d times; flip-flop toggles %d times\n', ...
    1e9*gw, numel(xf)/2, min(bw.y(bw.t > 5e-9)), nla, nq);
[f, ax] = newFig(3, [0.9 1.1 0.9]);
ns = 1e9;
plot(ax(1), va.t*ns, va.y, 'Color', C('dark')); xlim(ax(1), [0 400]); ylim(ax(1), [-0.5 4.2]); ylabel(ax(1), 'input A');
plot(ax(2), f1.t*ns, f1.y, 'Color', C('red')); plot(ax(2), bw.t*ns, bw.y, 'Color', C('blue'));
stem(ax(2), ts*ns, 3.3*la, 'Marker', '.', 'MarkerSize', 7, 'LineStyle', 'none', 'Color', C('gray'));
xlim(ax(2), [0 400]); ylim(ax(2), [-0.5 5.6]); ylabel(ax(2), 'F (V)');
legend(ax(2), {'1 GHz scope', '20 MHz bandwidth limit', '100 MS/s logic analyzer samples'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
k1 = find(f1.t > xf(1), 1); [vm, km] = min(f1.y(k1:k1 + 2000));
mark(ax(2), f1.t(k1 + km - 1)*ns, vm, sprintf('%.1f ns glitch', 1e9*gw), -0.03, -0.1, C('red'));
mark(ax(2), xf(1)*ns + 3, interp1(bw.t, bw.y, xf(1) + 3e-9), sprintf('20 MHz: only a %.1f V dip', 3.3 - min(bw.y(bw.t > 5e-9))), 0.06, -0.25, C('blue'));
plot(ax(3), q.t*ns, q.y, 'Color', C('green')); xlim(ax(3), [0 400]); ylim(ax(3), [-0.5 5.6]); ylabel(ax(3), 'toggle FF Q'); xlabel(ax(3), 'time (ns)');
mark(ax(3), 100, interp1(q.t, q.y, 100e-9), sprintf('the flip-flop clocked by F toggles %d times: every glitch counts', nq), 0.03, 0.2, C('green'));
ttl(f, 'Q10.15  A 2.5 ns hazard glitch seen by a fast scope, a 20 MHz limit, an analyzer and a flip-flop');
footer(f, m); exportFig(f, cfg, 'q10_15');
end

function tri(m, nm, ~, out, vdd, gnd, ron)
% three-state CMOS output: gates MP<nm>:L1 and MN<nm>:L1 are left for the caller to drive
cp = mosP(ron); cn = mosN(ron);
add(m, ['MP' nm], elib('PMOS'), cp{:}); add(m, ['MN' nm], elib('NMOS'), cn{:});
w(m, ['MP' nm ':R2'], vdd); w(m, ['MP' nm ':R1'], out);
w(m, ['MN' nm ':R1'], out); w(m, ['MN' nm ':R2'], gnd);
end

function c = lgp(dly)
% ee_lib logic-block parameters for 3.3 V CMOS, propagation delay dly (ns)
c = {'V_IL', '1.0', 'V_IH', '2.3', 'V_OL', '0', 'V_OH', '3.3', 'V_CC', '3.3', 'V_meas', '3.3', ...
     'R_OUT', '25', 'Delay', num2str(dly)};
end

function lg(m, nm, type, dly)
addp(m, nm, elib(type), lgp(dly));
end

function p = gsrc(m, tag, ev, e)
% ideal voltage source following events [t v] with edge time e (e = 0: ev is already a waveform)
if nargin < 4, e = 1e-9; end
if e > 0, [tt, uu] = pwl(ev, e); else, tt = ev(:, 1); uu = ev(:, 2); end
add(m, ['V_' tag], lib('CV')); w(m, ['V_' tag ':R2'], 'GND:L1');
drive(m, tag, ['V_' tag ':R1'], [tt uu], 'V');
set_param([m '/S2PS_' tag], 'FilteringAndDerivatives', 'filter', 'InputFilterTimeConstant', '1e-10');
p = ['V_' tag ':L1'];
end

function p = lsrc(m, tag, ev, e)
% logic source: gsrc plus a 20 ohm driver resistance (needed in front of ee_lib logic inputs)
if nargin < 4, e = 1e-9; end
g = gsrc(m, tag, ev, e);
add(m, ['Rs_' tag], lib('R'), 'R', '20'); w(m, g, ['Rs_' tag ':L1']);
p = ['Rs_' tag ':R1'];
end

function ld(m, node, tag)
vMeas(m, tag, node, 'GND:L1');
end

function setSimNA(m, stop, varargin)
% setSim without the automatic block arrangement (large models: arrangeSystem can drop physical connections)
set_param(m, 'StopTime', num2str(stop), 'Solver', 'ode23t', 'RelTol', '1e-6', ...
    'AbsTol', 'auto', 'ReturnWorkspaceOutputs', 'on', 'SimscapeLogType', 'none', varargin{:});
end

function r = iif(c, a, b)
if c, r = a; else, r = b; end
end

% =========================================================================
%  Q10.16  SPDT switch debounced by a cross-coupled NAND (S'-R') latch
% =========================================================================
function q16(cfg)
m = newModel('q10_16_sr_latch_debounce');
add(m, 'VDD', lib('V'), 'v0', '3.3'); w(m, 'VDD:R1', 'GND:L1');
T = 9e-3; nm = {'s', 'r'};
ev = {[0 0; 2.0 1; 2.05 0; 2.2 1; 2.3 0; 2.5 1; 6.0 0; 6.1 1; 6.2 0; 9 0], ...
      [0 1; 1.0 0; 7.0 1; 7.05 0; 7.2 1; 9 1]};
for k = 1:2
    s = nm{k};
    add(m, ['Rp' s], lib('R'), 'R', '10e3'); addp(m, ['Cn' s], lib('C'), capP(100e-12, 3.3*(k == 1)));
    add(m, ['SW' s], lib('SW'), 'R_closed', '0.05', 'G_open', '1e-10');
    w(m, 'VDD:L1', ['Rp' s ':L1']); w(m, ['Rp' s ':R1'], ['SW' s ':L1']); w(m, ['SW' s ':R2'], 'GND:L1');
    w(m, ['Rp' s ':R1'], ['Cn' s ':L1']); w(m, ['Cn' s ':R1'], 'GND:L1');
    e = ev{k}; e(:, 1) = e(:, 1)*1e-3; [tt, uu] = pwl(e, 1e-7);
    drive(m, ['c' s], ['SW' s ':R1'], [tt uu], '1');
    vMeas(m, ['n' s], ['Rp' s ':R1'], 'GND:L1');
end
lg(m, 'NQ', 'NAND', 10); lg(m, 'NQB', 'NAND', 10);
w(m, 'Rps:R1', 'NQ:L1'); w(m, 'NQB:R1', 'NQ:L2'); w(m, 'Rpr:R1', 'NQB:L1'); w(m, 'NQ:R1', 'NQB:L2');
ld(m, 'NQ:R1', 'q');
setSimNA(m, T, 'MaxStep', '2e-6');
o = sim(m); ns_ = sig(o, 'ns'); nr = sig(o, 'nr'); q = sig(o, 'q');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
cs = xings(ns_, 1.65, 0); cr = xings(nr, 1.65, 0); cq = xings(q, 1.65, 0); cq = cq(cq > 0.5e-3);
fprintf('contact edges: S'' %d, R'' %d; latch Q edges %d at %s ms\n', numel(cs), numel(cr), numel(cq), mat2str(1e3*cq', 4));
[f, ax] = newFig(3, [0.9 0.9 0.9]);
ms = 1e3;
plot(ax(1), ns_.t*ms, ns_.y, 'Color', C('red')); ylim(ax(1), [-0.4 4.4]); xlim(ax(1), [0 9]); ylabel(ax(1), 'S'' (NO contact)');
mark(ax(1), 2.25, 1.65, sprintf('make bounce: %d edges', sum(cs < 4e-3)), 0.04, 0.3, C('red'));
plot(ax(2), nr.t*ms, nr.y, 'Color', C('orange')); ylim(ax(2), [-0.4 4.4]); xlim(ax(2), [0 9]); ylabel(ax(2), 'R'' (NC contact)');
mark(ax(2), 7.1, 1.65, sprintf('%d edges on release', sum(cr > 4e-3)), -0.04, -0.25, C('orange'));
plot(ax(3), q.t*ms, q.y, 'Color', C('green')); ylim(ax(3), [-0.4 4.4]); xlim(ax(3), [0 9]); ylabel(ax(3), 'latch Q'); xlabel(ax(3), 'time (ms)');
mark(ax(3), 1e3*cq(1), 1.65, sprintf('one clean edge at %.2f ms', 1e3*cq(1)), 0.04, 0.0, C('green'));
mark(ax(3), 1e3*cq(end), 1.65, sprintf('one clean edge at %.2f ms', 1e3*cq(end)), 0.04, 0.0, C('green'));
ttl(f, 'Q10.16  Bouncing SPDT switch (10 k\Omega pull-ups) into a cross-coupled NAND latch');
footer(f, m); exportFig(f, cfg, 'q10_16');
end

% =========================================================================
%  Q10.17  Metastability: transistor-level cross-coupled inverters released from imbalances of 100 mV ... 1 uV
% =========================================================================
function q17(cfg)
m = newModel('q10_17_metastability_tau');
add(m, 'VDD', lib('V'), 'v0', '3.3'); w(m, 'VDD:R1', 'GND:L1');
dv = 10.^(-1:-1:-5); T = 25e-9; t0 = 2e-9;
vm = 1.65;
for k = 1:numel(dv)
    s = sprintf('%d', k);
    addp(m, ['Cx' s], lib('C'), capP(100e-15, vm)); addp(m, ['Cy' s], lib('C'), capP(100e-15, vm));
    w(m, ['Cx' s ':R1'], 'GND:L1'); w(m, ['Cy' s ':R1'], 'GND:L1');
    inv(m, ['A' s], ['Cx' s ':L1'], ['Cy' s ':L1'], 'VDD:L1', 'GND:L1', 1e3, 3.3, 0.1);
    inv(m, ['B' s], ['Cy' s ':L1'], ['Cx' s ':L1'], 'VDD:L1', 'GND:L1', 1e3, 3.3, 0.1);
    % pre-charge switches hold X and Y at vm +/- dv/2 until t0, then release the latch
    add(m, ['Ex' s], lib('V'), 'v0', sprintf('%.12g', vm + dv(k)/2)); add(m, ['Ey' s], lib('V'), 'v0', sprintf('%.12g', vm - dv(k)/2));
    w(m, ['Ex' s ':R1'], 'GND:L1'); w(m, ['Ey' s ':R1'], 'GND:L1');
    add(m, ['Sx' s], lib('SW'), 'R_closed', '10', 'G_open', '1e-15'); add(m, ['Sy' s], lib('SW'), 'R_closed', '10', 'G_open', '1e-15');
    w(m, ['Ex' s ':L1'], ['Sx' s ':L1']); w(m, ['Sx' s ':R2'], ['Cx' s ':L1']); w(m, ['Ey' s ':L1'], ['Sy' s ':L1']); w(m, ['Sy' s ':R2'], ['Cy' s ':L1']);
    if k == 1, drive(m, 'pre', ['Sx' s ':R1'], [0 1; t0 1; t0 + 1e-11 0; T 0], '1'); else, w(m, 'S2PS_pre:R1', ['Sx' s ':R1']); end
    w(m, 'S2PS_pre:R1', ['Sy' s ':R1']);
    vMeas(m, ['d' s], ['Cx' s ':L1'], ['Cy' s ':L1']);
end
setSimNA(m, T, 'MaxStep', '5e-11', 'RelTol', '1e-8');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tres = zeros(size(dv)); d = cell(size(dv));
for k = 1:numel(dv)
    d{k} = sig(o, sprintf('d%d', k)); d{k}.t = d{k}.t - t0; j = find(abs(d{k}.y) > 1.65 & d{k}.t > 0, 1); tres(k) = d{k}.t(j);
end
p = polyfit(log(dv), tres, 1); tau = -p(1);
fprintf('resolution times (|dV| > 1.65 V): %s ns; tau = %.3f ns (%.2f ns per decade)\n', mat2str(1e9*tres, 3), 1e9*tau, 1e9*tau*log(10));
[f, ax] = newFig(2, [1.4 1.0]);
ns = 1e9; cols = lines(numel(dv));
for k = 1:numel(dv), semilogy(ax(1), d{k}.t*ns, abs(d{k}.y), 'Color', cols(k, :)); end
set(ax(1), 'YScale', 'log'); xlim(ax(1), [0 (T - t0)*ns]); ylim(ax(1), [1e-7 10]); ylabel(ax(1), '|V_x - V_y| (V)');
legend(ax(1), arrayfun(@(v) sprintf('start %g V', v), dv, 'UniformOutput', false), 'Location', 'southeast', 'Box', 'off', 'NumColumns', 2);
text(ax(1), 12, 2e-3, {'straight lines on a log scale:', 'the imbalance grows as e^{t/\tau}'}, 'FontSize', 8, 'Color', C('dark'));
plot(ax(2), dv, tres*ns, 'o', 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w', 'MarkerSize', 7);
dd = logspace(-7, 0, 50); plot(ax(2), dd, polyval(p, log(dd))*ns, '--', 'Color', C('gray'));
set(ax(2), 'XScale', 'log'); xlim(ax(2), [1e-7 1]); ylabel(ax(2), 'resolution time (ns)'); xlabel(ax(2), 'initial imbalance \DeltaV (V)');
mark(ax(2), dv(end), tres(end)*ns, sprintf('\\tau = %.2f ns: every 10\\times smaller \\DeltaV adds %.2f ns', tau*ns, tau*ns*log(10)), 0.06, 0.0, C('blue'));
ttl(f, 'Q10.17  Cross-coupled CMOS inverters released near balance: resolution time vs \DeltaV');
footer(f, m); exportFig(f, cfg, 'q10_17');
end

% =========================================================================
%  Q10.18  Asynchronous input fanned out to two flip-flops (unequal routing) vs a 2-flop synchronizer
% =========================================================================
function q18(cfg)
m = newModel('q10_18_cdc_fanout');
Tc = 20e-9; T = 10*Tc;
clk = lsrc(m, 'clk', [(0:Tc/2:T)' 3.3*mod((0:numel(0:Tc/2:T) - 1)', 2)], 0.3e-9);
ain = lsrc(m, 'ain', [0 0; 106.5e-9 3.3; T 3.3], 0.5e-9);
% routing to the two flip-flops: 1 ns and 3 ns extra delay (RC)
add(m, 'Rr1', lib('R'), 'R', '100'); addp(m, 'Cr1', lib('C'), capP(10e-12, 0));
add(m, 'Rr2', lib('R'), 'R', '100'); addp(m, 'Cr2', lib('C'), capP(40e-12, 0));
w(m, ain, 'Rr1:L1'); w(m, 'Rr1:R1', 'Cr1:L1'); w(m, 'Cr1:R1', 'GND:L1');
w(m, ain, 'Rr2:L1'); w(m, 'Rr2:R1', 'Cr2:L1'); w(m, 'Cr2:R1', 'GND:L1');
ffp = [lgp(4) {'edgeTrigger', 'ee.enum.ic.edgeTrigger.rising', 'tSetup', '1', 'tHold', '0.5'}];
addp(m, 'FA', elib('DFF'), ffp); addp(m, 'FB', elib('DFF'), ffp);
w(m, 'Rr1:R1', 'FA:L1'); w(m, 'Rr2:R1', 'FB:L1'); w(m, clk, 'FA:L2'); w(m, clk, 'FB:L2');
% synchronizer: S1 -> S2, then fan out
addp(m, 'S1', elib('DFF'), ffp); addp(m, 'S2', elib('DFF'), ffp);
w(m, ain, 'S1:L1'); w(m, clk, 'S1:L2'); w(m, 'S1:R1', 'S2:L1'); w(m, clk, 'S2:L2');
ld(m, 'FA:R1', 'qa'); ld(m, 'FB:R1', 'qb'); ld(m, 'S2:R1', 's2'); ld(m, 'Rr1:R1', 'r1'); ld(m, 'Rr2:R1', 'r2'); ld(m, clk, 'clk');
setSimNA(m, T, 'MaxStep', '5e-11');
o = sim(m); qa = sig(o, 'qa'); qb = sig(o, 'qb'); s2 = sig(o, 's2'); r1 = sig(o, 'r1'); r2 = sig(o, 'r2'); ck = sig(o, 'clk');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ta = xings(qa, 1.65, 1); tb = xings(qb, 1.65, 1); ts2 = xings(s2, 1.65, 1);
t1 = xings(r1, 1.65, 1); t2 = xings(r2, 1.65, 1);
fprintf('input reaches FF A at %.2f ns, FF B at %.2f ns (clock edge at 110 ns); FF A output rises %.1f ns, FF B %.1f ns; disagreement %.1f ns; synchronizer output %.1f ns\n', ...
    1e9*t1(1), 1e9*t2(1), 1e9*ta(1), 1e9*tb(1), 1e9*(tb(1) - ta(1)), 1e9*ts2(1));
[f, ax] = newFig(3, [0.9 1.0 0.9]);
ns = 1e9;
plot(ax(1), ck.t*ns, ck.y, 'Color', C('gray')); plot(ax(1), r1.t*ns, r1.y, 'Color', C('blue')); plot(ax(1), r2.t*ns, r2.y, 'Color', C('orange'));
xlim(ax(1), [80 200]); ylim(ax(1), [-0.4 5]); ylabel(ax(1), 'V');
legend(ax(1), {'clock (50 MHz)', 'async input at FF A (fast route)', 'at FF B (slow route)'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
plot(ax(2), qa.t*ns, qa.y, 'Color', C('blue')); plot(ax(2), qb.t*ns, qb.y, '--', 'Color', C('orange'));
xlim(ax(2), [80 200]); ylim(ax(2), [-0.4 5]); ylabel(ax(2), 'FF A, FF B');
legend(ax(2), {'FF A', 'FF B'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(2), ta(1)*ns, 1.65, sprintf('A and B disagree for one clock (%.0f ns)', 1e9*(tb(1) - ta(1))), 0.06, -0.1, C('red'));
plot(ax(3), s2.t*ns, s2.y, 'Color', C('green')); xlim(ax(3), [80 200]); ylim(ax(3), [-0.4 5]); ylabel(ax(3), 'synchronizer out'); xlabel(ax(3), 'time (ns)');
mark(ax(3), ts2(1)*ns, 1.65, '2-flop synchronizer: one copy, everyone sees the same value', -0.04, 0.3, C('green'));
ttl(f, 'Q10.18  An asynchronous input fanned out to two flip-flops vs a two-flop synchronizer');
footer(f, m); exportFig(f, cfg, 'q10_18');
end

% =========================================================================
%  Q10.19  Two-stage shift register: clock skew 1 ns vs 8 ns at the second flip-flop (hold violation)
% =========================================================================
function q19(cfg)
m = newModel('q10_19_clock_skew_hold');
Tc = 50e-9; T = 8*Tc; bits = [0 1 0 1 1 0 0 1];
dt = (0:7)'*Tc + 2e-9; din = lsrc(m, 'din', [0 0; dt 3.3*bits'; T 0]);
tc = (0:Tc/2:T)'; cv = 3.3*mod((0:numel(tc) - 1)', 2);
ffp = [lgp(5) {'edgeTrigger', 'ee.enum.ic.edgeTrigger.rising', 'tSetup', '3', 'tHold', '2'}];
sk = [-1e-9 8e-9]; nm = {'a', 'b'};
c0 = lsrc(m, 'c0', [tc cv]);
for k = 1:2
    s = nm{k};
    ck = lsrc(m, ['c' s], [tc + sk(k) cv]);
    addp(m, ['F1' s], elib('DFF'), ffp); addp(m, ['F2' s], elib('DFF'), ffp);
    w(m, din, ['F1' s ':L1']); w(m, c0, ['F1' s ':L2']); w(m, ['F1' s ':R1'], ['F2' s ':L1']); w(m, ck, ['F2' s ':L2']);
    ld(m, ['F1' s ':R1'], ['q1' s]); ld(m, ['F2' s ':R1'], ['q2' s]);
end
setSimNA(m, T, 'MaxStep', '1e-10');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
smp = (1:7)'*Tc + 20e-9; rd = @(tag) (interp1(sig(o, tag).t, sig(o, tag).y, smp) > 1.65)';
fprintf('Q1: %s | Q2 (clock 1 ns early): %s | Q2 (8 ns skew): %s\n', mat2str(rd('q1a')), mat2str(rd('q2a')), mat2str(rd('q2b')));
[f, ax] = newFig(3, [0.8 0.9 0.9]);
ns = 1e9; q1 = sig(o, 'q1a');
plot(ax(1), q1.t*ns, q1.y, 'Color', C('dark')); xlim(ax(1), [0 400]); ylim(ax(1), [-0.4 4.4]); ylabel(ax(1), 'Q1');

q2a = sig(o, 'q2a'); q2b = sig(o, 'q2b');
plot(ax(2), q2a.t*ns, q2a.y, 'Color', C('green')); xlim(ax(2), [0 400]); ylim(ax(2), [-0.4 4.4]); ylabel(ax(2), 'Q2, clock 1 ns early');
mark(ax(2), 150, interp1(q2a.t, q2a.y, 150e-9), 'Q2 = Q1 one clock later (correct)', 0.03, -0.3, C('green'));
plot(ax(3), q2b.t*ns, q2b.y, 'Color', C('red')); xlim(ax(3), [0 400]); ylim(ax(3), [-0.4 4.4]); ylabel(ax(3), 'Q2, skew 8 ns'); xlabel(ax(3), 'time (ns)');
mark(ax(3), 150, interp1(q2b.t, q2b.y, 150e-9), 'late clock: Q2 copies Q1 in the same cycle, a bit is lost', 0.03, -0.3, C('red'));
ttl(f, 'Q10.19  Shift register, 20 MHz, t_{CQ} = 5 ns: second flip-flop clocked 1 ns early vs 8 ns late');
footer(f, m); exportFig(f, cfg, 'q10_19');
end

% =========================================================================
%  Q10.20  RC power-on reset (10 k, 1 uF) with a 1 ms vs a 50 ms supply ramp; Schmitt threshold 0.6 VDD
% =========================================================================
function q20(cfg)
m = newModel('q10_20_por_slow_ramp');
tr = [1e-3 50e-3]; nm = {'a', 'b'}; T = 80e-3;
for k = 1:2
    s = nm{k};
    add(m, ['V' s], lib('CV')); w(m, ['V' s ':R2'], 'GND:L1');
    drive(m, ['v' s], ['V' s ':R1'], [0 0; 1e-3 0; 1e-3 + tr(k) 3.3; T 3.3], 'V');
    add(m, ['R' s], lib('R'), 'R', '10e3'); addp(m, ['C' s], lib('C'), capP(1e-6, 0));
    add(m, ['D' s], lib('D'), 'Vf', '0.6', 'Ron', '1', 'Goff', '1e-9');
    w(m, ['V' s ':L1'], ['R' s ':L1']); w(m, ['R' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    w(m, ['R' s ':R1'], ['D' s ':L1']); w(m, ['D' s ':R1'], ['V' s ':L1']);
    vMeas(m, ['vd' s], ['V' s ':L1'], 'GND:L1'); vMeas(m, ['vr' s], ['C' s ':L1'], 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '2e-5');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[f, ax] = newFig(2, [1.1 1.1]);
ms = 1e3; res = zeros(2, 2);
for k = 1:2
    s = nm{k}; vd = sig(o, ['vd' s]); vr = sig(o, ['vr' s]);
    t = linspace(1.05e-3, T, 40000)'; a = interp1(vd.t, vd.y, t); b = interp1(vr.t, vr.y, t);
    j = find(b > 0.6*a & a > 0.3, 1); res(k, :) = [t(j) a(j)];
    plot(ax(k), vd.t*ms, vd.y, 'Color', C('dark')); plot(ax(k), vr.t*ms, vr.y, 'Color', C('blue')); plot(ax(k), t*ms, 0.6*a, ':', 'Color', C('gray'));
    plot(ax(k), [0 T*ms], [3.0 3.0], '--', 'Color', C('red'), 'HandleVisibility', 'off');
    xlim(ax(k), [0 80]); ylim(ax(k), [-0.3 4.4]); ylabel(ax(k), sprintf('%g ms ramp (V)', 1e3*tr(k)));
end
fprintf('reset released: 1 ms ramp at %.2f ms (VDD %.2f V); 50 ms ramp at %.2f ms (VDD %.2f V)\n', 1e3*res(1, 1), res(1, 2), 1e3*res(2, 1), res(2, 2));
legend(ax(1), {'V_{DD}', 'RESET'' (RC node)', 'Schmitt V_{T+} = 0.6 V_{DD}'}, 'Location', 'southeast', 'Box', 'off');
text(ax(1), 60, 3.75, 'MCU needs V_{DD} \geq 3.0 V', 'Color', C('red'), 'FontSize', 8);
mark(ax(1), res(1, 1)*ms, 0.6*res(1, 2), sprintf('released at %.1f ms, V_{DD} = %.2f V (good)', 1e3*res(1, 1), res(1, 2)), 0.04, 0.2, C('green'));
mark(ax(2), res(2, 1)*ms, 0.6*res(2, 2), sprintf('released at %.1f ms with V_{DD} only %.2f V: the MCU starts browned-out', 1e3*res(2, 1), res(2, 2)), 0.04, 0.3, C('red'));
xlabel(ax(2), 'time (ms)');
ttl(f, 'Q10.20  RC power-on reset (10 k\Omega, 1 µF, \tau = 10 ms): fast vs slow supply ramp');
footer(f, m); exportFig(f, cfg, 'q10_20');
end

% =========================================================================
%  Q10.21  4-bit ripple counter (falling-edge toggle flip-flops, 8 ns each): states seen at 7 -> 8
% =========================================================================
function q21(cfg)
m = newModel('q10_21_ripple_counter');
Tc = 100e-9; T = 18*Tc + 50e-9;
tc = (0:Tc/2:T)'; clk = gsrc(m, 'clk', [tc 3.3*mod((1:numel(tc))', 2)], 0.5e-9);
% toggle flip-flops (8 ns clock-to-Q): stage k toggles 8 ns after stage k-1 falls; each output is a
% 25 ohm driver into 10 pF (next clock input + wiring), simulated in Simscape
tf = tc(mod((1:numel(tc))', 2) == 0);   % clock falling edges
for k = 0:2
    tt = tf + 8e-9; q = mod((1:numel(tt))', 2); ev = [0 0; tt 3.3*q];
    s = sprintf('F%d', k); g = gsrc(m, ['d' s], ev, 1.5e-9);
    add(m, ['Ro' s], lib('R'), 'R', '25'); addp(m, ['Cl' s], lib('C'), capP(10e-12, 0));
    w(m, g, ['Ro' s ':L1']); w(m, ['Ro' s ':R1'], ['Cl' s ':L1']); w(m, ['Cl' s ':R1'], 'GND:L1');
    vMeas(m, sprintf('q%d', k), ['Cl' s ':L1'], 'GND:L1');
    tf = tt(q == 0);                    % this stage's falling edges clock the next stage
end
vMeas(m, 'clk', clk, 'GND:L1');
setSimNA(m, T, 'MaxStep', '1e-10');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
t = linspace(0, T, 100001)'; val = zeros(size(t));
for k = 0:2, s = sig(o, sprintf('q%d', k)); val = val + 2^k*(interp1(s.t, s.y, t) > 1.65); end
cv = val([1; find(diff(val) ~= 0) + 1]); fprintf('counter values in order: %s\n', mat2str(cv(1:min(40, end))'));
k7 = find(val == 7, 1); k7 = k7 + find(val(k7:end) ~= 7, 1) - 2; k0 = k7 + find(val(k7:end) == 0, 1) - 1; t8 = t(k0); z = t > t(k7) - 1e-9 & t <= t8;
ch = find(diff(val(z)) ~= 0); vz = val(z); seq = [7; vz(ch + 1)];
fprintf('7->0 sequence: %s, ripple time %.1f ns\n', mat2str(seq'), 1e9*(t8 - t(k7)));
[f, ax] = newFig(2, [1.3 0.9]);
ns = 1e9; ck = sig(o, 'clk');
plot(ax(1), ck.t*ns, ck.y + 15, 'Color', C('gray'));
cols = {C('blue'), C('green'), C('orange'), C('red')};
for k = 0:2, s = sig(o, sprintf('q%d', k)); plot(ax(1), s.t*ns, s.y + 5*k, 'Color', cols{k + 1}); end
set(ax(1), 'YTick', [1.65 6.65 11.65 16.65], 'YTickLabel', {'Q0', 'Q1', 'Q2', 'CLK'}); xlim(ax(1), [0 1200]); ylim(ax(1), [-0.5 20]);
stairs(ax(2), t*ns, val, 'Color', C('dark')); xlim(ax(2), [t8*ns - 60 t8*ns + 30]); ylim(ax(2), [-1 9]); ylabel(ax(2), 'count'); xlabel(ax(2), 'time (ns), zoom on 7 \rightarrow 0');
mark(ax(2), t8*ns, 0, sprintf('7 \\rightarrow %d \\rightarrow %d \\rightarrow 0: %.0f ns of false codes', seq(2), seq(3), 1e9*(t8 - t(k7))), 0.04, 0.3, C('red'));
ttl(f, 'Q10.21  3-bit ripple counter (8 ns per flip-flop): the outputs settle one after another');
footer(f, m); exportFig(f, cfg, 'q10_21');
end

% =========================================================================
%  Q10.22  Shift-register clock over a 20 cm trace (60 ohm, 1.2 ns): 5 ohm driver rings and double-clocks, 55 ohm series fixes it
% =========================================================================
function q22(cfg)
m = newModel('q10_22_clock_ringing');
Tc = 100e-9; T = 300e-9; N = 10; L = 60*1.2e-9/N; Cs = 1.2e-9/60/N;
tc = (0:Tc/2:T)'; rs = [5 55]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    if k == 1, src_ = gsrc(m, 'clk', [tc 3.3*mod((1:numel(tc))', 2)], 0.5e-9); end
    add(m, ['Rs' s], lib('R'), 'R', num2str(rs(k))); w(m, src_, ['Rs' s ':L1']);
    prev = ['Rs' s ':R1'];
    for j = 1:N
        nn = sprintf('%s%d', s, j);
        add(m, ['L' nn], lib('L'), 'l', num2str(L), 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
        addp(m, ['C' nn], lib('C'), capP(Cs, 0));
        w(m, prev, ['L' nn ':L1']); w(m, ['L' nn ':R1'], ['C' nn ':L1']); w(m, ['C' nn ':R1'], 'GND:L1'); prev = ['L' nn ':R1'];
    end
    addp(m, ['Cr' s], lib('C'), capP(3e-12, 0)); w(m, prev, ['Cr' s ':L1']); w(m, ['Cr' s ':R1'], 'GND:L1');
    addp(m, ['FF' s], elib('DFF'), [lgp(3) {'edgeTrigger', 'ee.enum.ic.edgeTrigger.rising', 'tSetup', '0.5', 'tHold', '0.3'}]);
    add(m, ['Rin' s], lib('R'), 'R', '10'); w(m, prev, ['Rin' s ':L1']); w(m, ['Rin' s ':R1'], ['FF' s ':L2']); w(m, ['FF' s ':R2'], ['FF' s ':L1']);
    vMeas(m, ['v' s], prev, 'GND:L1'); ld(m, ['FF' s ':R1'], ['q' s]);
end
setSimNA(m, T, 'MaxStep', '2e-11');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb'); qa = sig(o, 'qa'); qb = sig(o, 'qb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
z = va.t > 99e-9 & va.t < 120e-9; vmax = max(va.y(z)); ka = find(z); tmx = va.t(ka(find(va.y(ka) == vmax, 1))); vmn = min(va.y(va.t > tmx & va.t < tmx + 6e-9));
na = numel(xings(qa, 1.65, 0)); nb = numel(xings(qb, 1.65, 0));
fprintf('5 ohm: overshoot %.2f V, ring-back dip to %.2f V; toggle FF edges: 5 ohm %d, 55 ohm %d (3 clock edges)\n', vmax, vmn, na, nb);
[f, ax] = newFig(2, [1.4 1.0]);
ns = 1e9;
plot(ax(1), va.t*ns, va.y, 'Color', C('red')); plot(ax(1), vb.t*ns, vb.y, 'Color', C('blue'));
yline(ax(1), 2.3, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); yline(ax(1), 1.0, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(1), [95 125]); ylim(ax(1), [-1.5 9.5]); ylabel(ax(1), 'clock at the receiver (V)');
legend(ax(1), {'5 \Omega driver, no termination', '5 + 50 \Omega series termination'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
text(ax(1), 123, 2.55, 'V_{IH}', 'FontSize', 8, 'Color', C('gray')); text(ax(1), 123, 0.75, 'V_{IL}', 'FontSize', 8, 'Color', C('gray'));
mark(ax(1), va.t(ka(find(va.y(ka) == vmax, 1)))*ns, vmax, sprintf('%.1f V overshoot', vmax), 0.04, 0.0, C('red'));
kk = find(va.t > tmx & va.y == vmn, 1); mark(ax(1), va.t(kk)*ns, vmn, sprintf('rings back to %.2f V: below V_{IL}, then up again = 2nd clock edge', vmn), 0.04, -0.06, C('red'));
plot(ax(2), qa.t*ns, qa.y, 'Color', C('red')); plot(ax(2), qb.t*ns, qb.y + 4.5, 'Color', C('blue'));
xlim(ax(2), [0 300]); ylim(ax(2), [-0.5 10.5]); set(ax(2), 'YTick', []); ylabel(ax(2), 'toggle FF'); xlabel(ax(2), 'time (ns)');
text(ax(2), 110, 9.4, sprintf('unterminated (red): %d toggles for 2 clock edges', na), 'FontSize', 8, 'Color', C('red'));
text(ax(2), 5, 9.4, sprintf('terminated (blue): %d toggles', nb), 'FontSize', 8, 'Color', C('blue'));
ttl(f, 'Q10.22  10 MHz clock on a 20 cm, 60 \Omega trace into a flip-flop: ringing makes a double clock');
footer(f, m); exportFig(f, cfg, 'q10_22');
end

% =========================================================================
%  Q10.23  4-digit multiplexed LED display, one segment line (68 ohm, 5 V, red LED): peak vs average current
% =========================================================================
function q23(cfg)
m = newModel('q10_23_led_multiplex');
add(m, 'V5', lib('V'), 'v0', '5'); w(m, 'V5:R1', 'GND:L1');
add(m, 'Rseg', lib('R'), 'R', '68'); add(m, 'Qs', lib('R'), 'R', '1'); w(m, 'Rseg:R1', 'Qs:L1'); w(m, 'Qs:R1', 'GND:L1');
T = 4e-3; td = 250e-6;
for k = 1:4
    s = num2str(k);
    add(m, ['SW' s], lib('SW'), 'R_closed', '2', 'G_open', '1e-9');
    add(m, ['D' s], lib('D'), 'Vf', '1.9', 'Ron', '8', 'Goff', '1e-9');
    w(m, 'V5:L1', ['SW' s ':L1']); iMeas(m, ['i' s], ['SW' s ':R2'], ['D' s ':L1']); w(m, ['D' s ':R1'], 'Rseg:L1');
    ev = [0 0];
    for c = 0:3, t0 = c*1e-3 + (k - 1)*td; ev = [ev; t0 + 5e-6 1; t0 + td - 5e-6 0]; end %#ok<AGROW>
    [tt, uu] = pwl([ev; T 0], 1e-7); drive(m, ['g' s], ['SW' s ':R1'], [tt uu], '1');
end
add(m, 'Rst', lib('R'), 'R', '330'); add(m, 'Dst', lib('D'), 'Vf', '1.9', 'Ron', '8', 'Goff', '1e-9');
iMeas(m, 'ist', 'V5:L1', 'Rst:L1'); w(m, 'Rst:R1', 'Dst:L1'); w(m, 'Dst:R1', 'GND:L1');
setSimNA(m, T, 'MaxStep', '1e-6');
o = sim(m); i1 = sig(o, 'i1'); i2 = sig(o, 'i2'); ist = sig(o, 'ist');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tq = linspace(1e-3, 3e-3, 200001)'; pk = max(i1.y); av = mean(interp1(i1.t, i1.y, tq)); ast = mean(interp1(ist.t, ist.y, tq));
fprintf('multiplexed: peak %.1f mA, average %.2f mA (duty 24%%); static 330 ohm: %.2f mA; 8 segments on one digit driver: %.0f mA\n', 1e3*pk, 1e3*av, 1e3*ast, 8e3*pk);
[f, ax] = newFig(1, 1.6);
ms = 1e3;
plot(ax, i1.t*ms, 1e3*i1.y, 'Color', C('red')); plot(ax, i2.t*ms, 1e3*i2.y, 'Color', C('orange')); plot(ax, ist.t*ms, 1e3*ist.y, 'Color', C('blue'));
yline(ax, 1e3*av, '--', 'Color', C('red'), 'HandleVisibility', 'off');
xlim(ax, [0 3]); ylim(ax, [-2 52]); ylabel(ax, 'segment LED current (mA)'); xlabel(ax, 'time (ms): 1 kHz frame, 250 µs per digit');
legend(ax, {'digit 1, multiplexed (68 \Omega)', 'digit 2, multiplexed', 'static drive (330 \Omega)'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax, 0.12, 1e3*pk, sprintf('%.1f mA peak for 1/4 of the time', 1e3*pk), 0.03, 0.08, C('red'));
mark(ax, 2.6, 1e3*av, sprintf('average %.1f mA (same light as %.1f mA static)', 1e3*av, 1e3*ast), -0.02, 0.15, C('red'));
ttl(f, 'Q10.23  One segment of a 4-digit multiplexed LED display (5 V, red LED) vs static drive');
footer(f, m); exportFig(f, cfg, 'q10_23');
end

% =========================================================================
%  Q10.24  2-bit synchronous counter (t_CQ 10 ns, XOR 15 ns, setup 5 ns): 25 MHz works, 40 MHz fails
% =========================================================================
function q24(cfg)
m = newModel('q10_24_sync_counter_fmax');
fq = [25e6 40e6]; nm = {'a', 'b'}; T = 400e-9;
ffp = [lgp(10) {'edgeTrigger', 'ee.enum.ic.edgeTrigger.rising', 'tSetup', '5', 'tHold', '1'}];
for k = 1:2
    s = nm{k}; Tc = 1/fq(k); tc = (Tc/2:Tc/2:T)';
    ck = lsrc(m, ['k' s], [0 0; tc 3.3*mod((1:numel(tc))', 2)], 0.5e-9);
    addp(m, ['F0' s], elib('DFF'), ffp); addp(m, ['F1' s], elib('DFF'), ffp); lg(m, ['X' s], 'XOR', 15);
    w(m, ck, ['F0' s ':L2']); w(m, ck, ['F1' s ':L2']); w(m, ['F0' s ':R2'], ['F0' s ':L1']);
    w(m, ['F0' s ':R1'], ['X' s ':L1']); w(m, ['F1' s ':R1'], ['X' s ':L2']); w(m, ['X' s ':R1'], ['F1' s ':L1']);
    ld(m, ['F0' s ':R1'], ['q0' s]); ld(m, ['F1' s ':R1'], ['q1' s]);
end
setSimNA(m, T, 'MaxStep', '1e-10');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
seqs = cell(1, 2);
[f, ax] = newFig(2, [1.1 1.1]);
ns = 1e9;
for k = 1:2
    s = nm{k}; Tc = 1/fq(k); te = (Tc:Tc:T - Tc)' + Tc*0.9;
    v = (interp1(sig(o, ['q0' s]).t, sig(o, ['q0' s]).y, te) > 1.65) + 2*(interp1(sig(o, ['q1' s]).t, sig(o, ['q1' s]).y, te) > 1.65);
    seqs{k} = v(1:min(10, end))';
    q0 = sig(o, ['q0' s]); q1 = sig(o, ['q1' s]);
    plot(ax(k), q0.t*ns, q0.y, 'Color', C('blue')); plot(ax(k), q1.t*ns, q1.y + 4.5, 'Color', C('red'));
    xlim(ax(k), [0 400]); ylim(ax(k), [-0.5 11.5]); set(ax(k), 'YTick', [1.65 6.15], 'YTickLabel', {'Q0', 'Q1'});
    for j = 1:min(10, numel(te)), text(ax(k), te(j)*ns - 4, 8.8, sprintf('%d', v(j)), 'FontSize', 8, 'Color', C('dark')); end
    ylabel(ax(k), sprintf('%.0f MHz clock', fq(k)/1e6));
end
fprintf('25 MHz count: %s ; 40 MHz count: %s\n', mat2str(seqs{1}), mat2str(seqs{2}));
xlabel(ax(2), 'time (ns); numbers = count after each clock');
text(ax(1), 5, 10.6, 'period 40 ns \geq 10 + 15 + 5 = 30 ns: counts 0, 1, 2, 3 correctly', 'FontSize', 8, 'Color', C('green'));
text(ax(2), 5, 10.6, 'period 25 ns < 30 ns: Q1''s D input is late, Q1 never toggles, the count is wrong', 'FontSize', 8, 'Color', C('red'));
ttl(f, 'Q10.24  2-bit synchronous counter: t_{CQ} 10 ns + XOR 15 ns + setup 5 ns = 30 ns minimum period');
footer(f, m); exportFig(f, cfg, 'q10_24');
end

% =========================================================================
%  Q10.25  SPI read: slave shifts MISO on SCK falling edges (15 ns + 25 ns isolator + cable RC), master samples on rising edges
% =========================================================================
function q25(cfg)
m = newModel('q10_25_spi_round_trip');
fq = [1e6 20e6]; nm = {'a', 'b'}; byte = [1 0 1 0 0 1 0 1]; tdel = 40e-9;
res = cell(1, 2);
for k = 1:2
    s = nm{k}; Tc = 1/fq(k);
    tf = (1:7)'*Tc;            % SCK falling edges: the slave launches the next bit (bit 7 is set before the first rise)
    ev = [0 3.3*byte(1); tf + tdel 3.3*byte(2:8)'; 8*Tc + Tc 0];
    g = gsrc(m, ['m' s], ev, 2e-9);
    add(m, ['Rc' s], lib('R'), 'R', '100'); addp(m, ['Cc' s], lib('C'), capP(60e-12, 3.3*byte(1)));
    w(m, g, ['Rc' s ':L1']); w(m, ['Rc' s ':R1'], ['Cc' s ':L1']); w(m, ['Cc' s ':R1'], 'GND:L1');
    vMeas(m, ['v' s], ['Cc' s ':L1'], 'GND:L1');
end
setSimNA(m, 9.5e-6, 'MaxStep', '1e-9');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
for k = 1:2
    Tc = 1/fq(k); tr = (0:7)'*Tc + Tc/2; v = sig(o, ['v' nm{k}]);
    res{k} = (interp1(v.t, v.y, tr) > 1.65)';
end
hx = @(b) sprintf('0x%02X', sum(b.*2.^(7:-1:0)));
fprintf('sent %s; read at 1 MHz %s (%s); at 20 MHz %s (%s)\n', hx(byte), mat2str(res{1}), hx(res{1}), mat2str(res{2}), hx(res{2}));
[f, ax] = newFig(1, 1.6);
ns = 1e9; Tc = 50e-9; v = sig(o, 'vb');
tt = linspace(0, 9*Tc, 4000)'; sck = 3.3*(mod(tt, Tc) >= Tc/2 & tt < 8*Tc);
plot(ax, tt*ns, sck + 4.5, 'Color', C('gray')); plot(ax, v.t*ns, v.y, 'Color', C('red'));
tr = (0:7)'*Tc + Tc/2; plot(ax, tr*ns, interp1(v.t, v.y, tr), 'o', 'MarkerFaceColor', C('dark'), 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
for j = 1:8, text(ax, tr(j)*ns - 6, -0.9, sprintf('%d', res{2}(j)), 'FontSize', 8.5, 'Color', C('dark')); text(ax, tr(j)*ns - 30, 3.9, sprintf('b%d=%d', 8 - j, byte(j)), 'FontSize', 7.5, 'Color', C('blue')); end
xlim(ax, [0 450]); ylim(ax, [-1.4 10]); set(ax, 'YTick', [0 3.3 4.5 7.8], 'YTickLabel', {'0', '3.3', '0', '3.3'});
ylabel(ax, 'MISO at master (red), SCK (gray)'); xlabel(ax, 'time (ns); dots = master samples on SCK rising edges');
text(ax, 5, 9.2, sprintf('sent %s, read %s at 20 MHz (%s at 1 MHz)', hx(byte), hx(res{2}), hx(res{1})), 'FontSize', 8.5, 'Color', C('red'));
ttl(f, 'Q10.25  SPI read at 20 MHz with 40 ns slave + isolator delay and a 100 \Omega/60 pF cable');
footer(f, m); exportFig(f, cfg, 'q10_25');
end

% =========================================================================
%  Q10.26  Dynamic power P = C V^2 f: CMOS inverter into 15 pF at 1/10/20 MHz (3.3 V) and 10 MHz (1.8 V)
% =========================================================================
function q26(cfg)
m = newModel('q10_26_dynamic_power');
cs = {'a', 3.3, 1e6; 'b', 3.3, 10e6; 'c', 3.3, 20e6; 'd', 1.8, 10e6}; T = 2e-6; Cl = 15e-12;
for k = 1:4
    s = cs{k, 1}; vd = cs{k, 2}; fq = cs{k, 3};
    add(m, ['VDD' s], lib('V'), 'v0', num2str(vd)); w(m, ['VDD' s ':R1'], 'GND:L1');
    iSensor(m, ['i' s]); w(m, ['VDD' s ':L1'], ['IS_i' s ':L1']);
    tc = (0:1/fq/2:T)'; g = gsrc(m, ['in' s], [tc vd*mod((0:numel(tc) - 1)', 2)], 0.5e-9);
    addp(m, ['CL' s], lib('C'), capP(Cl, vd)); w(m, ['CL' s ':R1'], 'GND:L1');
    inv(m, s, g, ['CL' s ':L1'], ['IS_i' s ':R2'], 'GND:L1', 25, vd);
    vMeas(m, ['v' s], ['CL' s ':L1'], 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '1e-10');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
P = zeros(1, 4); Pth = P;
for k = 1:4
    s = cs{k, 1}; ii = sig(o, ['i' s]); tq = linspace(0.5e-6, 1.5e-6, 400001)';
    P(k) = cs{k, 2}*mean(interp1(ii.t, ii.y, tq)); Pth(k) = Cl*cs{k, 2}^2*cs{k, 3};
end
fprintf('P measured (mW): %s ; C V^2 f (mW): %s\n', mat2str(1e3*P, 3), mat2str(1e3*Pth, 3));
[f, ax] = newFig(2, [1.1 1.1]);
ns = 1e9; ib = sig(o, 'ib'); id = sig(o, 'id');
plot(ax(1), ib.t*ns, 1e3*ib.y, 'Color', C('red')); plot(ax(1), id.t*ns, 1e3*id.y, 'Color', C('blue'));
xlim(ax(1), [500 700]); ylabel(ax(1), 'I_{DD} (mA)'); xlabel(ax(1), 'time (ns), 10 MHz input');
legend(ax(1), {'3.3 V: a charge pulse on every rising output edge', '1.8 V: smaller pulses'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
yl = ylim(ax(1)); ylim(ax(1), [yl(1) yl(2)*1.35]);
lbl = {'3.3 V, 1 MHz', '3.3 V, 10 MHz', '3.3 V, 20 MHz', '1.8 V, 10 MHz'};
b = bar(ax(2), [1e3*P; 1e3*Pth]', 'BarWidth', 0.8); b(1).FaceColor = C('blue'); b(2).FaceColor = [0.75 0.78 0.82];
set(ax(2), 'XTick', 1:4, 'XTickLabel', lbl); ylabel(ax(2), 'average power (mW)'); ylim(ax(2), [0 4.6]);
for k = 1:4, text(ax(2), k - 0.18, 1e3*P(k) + 0.25, sprintf('%.3f', 1e3*P(k)), 'FontSize', 7.8, 'HorizontalAlignment', 'center', 'Color', C('blue')); end
legend(ax(2), {'Simscape (transistor-level)', 'C V^2 f'}, 'Location', 'northwest', 'Box', 'off');
ttl(f, 'Q10.26  Dynamic power of a CMOS output driving 15 pF: P = C V^2 f');
footer(f, m); exportFig(f, cfg, 'q10_26');
end

% =========================================================================
%  Q10.27  Shoot-through vs input rise time (1 ns ... 1 us), CMOS inverter at 3.3 V, 1 pF load
% =========================================================================
function q27(cfg)
m = newModel('q10_27_shoot_through');
add(m, 'VDD', lib('V'), 'v0', '3.3'); w(m, 'VDD:R1', 'GND:L1');
tr = [1e-9 10e-9 100e-9 1e-6]; T = 2.5e-6; t0 = 0.1e-6; t1 = 1.2e-6;
for k = 1:4
    s = sprintf('%d', k);
    iSensor(m, ['i' s]); w(m, 'VDD:L1', ['IS_i' s ':L1']);
    g = gsrc(m, ['in' s], [0 0; t0 0; t0 + tr(k) 3.3; t1 3.3; t1 + tr(k) 0; T 0], 0);
    addp(m, ['CL' s], lib('C'), capP(1e-12, 3.3)); w(m, ['CL' s ':R1'], 'GND:L1');
    inv(m, s, g, ['CL' s ':L1'], ['IS_i' s ':R2'], 'GND:L1', 25);
    vMeas(m, ['vi' s], g, 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '2e-10');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
E = zeros(1, 4); [f, ax] = newFig(2, [1.2 1.0]); cols = {C('green'), C('blue'), C('orange'), C('red')};
for k = 1:4
    ii = sig(o, sprintf('i%d', k)); vi = sig(o, sprintf('vi%d', k));
    z = ii.t > t0 - 5e-9; E(k) = trapz(ii.t(z), 3.3*ii.y(z));
    x = linspace(0.05, 3.25, 400); tx = t0 + x/3.3*tr(k);
    if k > 1, plot(ax(1), x, 1e3*interp1(ii.t, ii.y, tx), 'Color', cols{k}); end
end
fprintf('energy per input cycle (pJ): %s for tr = 1n/10n/100n/1u; C V^2 for 1 pF = %.2f pJ\n', mat2str(1e12*E, 3), 1e12*1e-12*3.3^2);
xlim(ax(1), [0 3.3]); ylabel(ax(1), 'I_{DD} (mA)'); xlabel(ax(1), 'input voltage during the edge (V)');
legend(ax(1), {'t_r = 10 ns', '100 ns', '1 µs'}, 'Location', 'northeast', 'Box', 'off');
loglog(ax(2), tr*1e9, E*1e12, 'o-', 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
set(ax(2), 'XScale', 'log', 'YScale', 'log'); xlim(ax(2), [0.5 2000]); ylim(ax(2), [0.1 1e4]);
ylabel(ax(2), 'energy per cycle (pJ)'); xlabel(ax(2), 'input rise/fall time (ns)');
yline(ax(2), 1e12*1e-12*3.3^2, '--', 'Color', C('gray')); text(ax(2), 300, 6, 'C V^2 = 10.9 pJ', 'FontSize', 8, 'Color', C('gray'));
text(ax(2), 1.3, 2.5e3, sprintf('1 µs edges: %.0f pJ per cycle vs %.1f pJ with 1 ns edges', 1e12*E(4), 1e12*E(1)), 'FontSize', 7.8, 'Color', C('red'));
ttl(f, 'Q10.27  Shoot-through: the same crowbar current curve, but slow inputs sit in it longer');
footer(f, m); exportFig(f, cfg, 'q10_27');
end

% =========================================================================
%  Q10.28  Static supply current of a 5 V CMOS input vs input voltage (log scale): 3.3 V drive, floating mid-rail
% =========================================================================
function q28(cfg)
m = newModel('q10_28_sleep_current');
add(m, 'VDD', lib('V'), 'v0', '5'); w(m, 'VDD:R1', 'GND:L1');
iSensor(m, 'i'); w(m, 'VDD:L1', 'IS_i:L1');
add(m, 'Vin', lib('CV')); w(m, 'Vin:R2', 'GND:L1'); drive(m, 'vin', 'Vin:R1', [0 0; 1 5], 'V');
add(m, 'RL', lib('R'), 'R', '1e6'); w(m, 'RL:R1', 'GND:L1');
inv(m, 'a', 'Vin:L1', 'RL:L1', 'IS_i:R2', 'GND:L1', 50, 5);
setSimNA(m, 1, 'MaxStep', '1e-3');
o = sim(m); ii = sig(o, 'i');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
x = linspace(0.02, 4.98, 2000)'; y = abs(interp1(ii.t*5, ii.y, x)) + 1e-9;
i33 = interp1(x, y, 3.3); i25 = interp1(x, y, 2.5); i45 = interp1(x, y, 4.5);
fprintf('5V CMOS input supply current: at 3.3 V %.3f mA, at 2.5 V %.2f mA, at 4.5 V %.4f mA; coin cell 220 mAh lasts %.0f h at 3.3 V input\n', 1e3*i33, 1e3*i25, 1e3*i45, 0.22/i33);
[f, ax] = newFig(1, 1.6);
semilogy(ax, x, 1e3*y, 'Color', C('red')); set(ax, 'YScale', 'log');
xlim(ax, [0 5]); ylim(ax, [1e-6 30]); ylabel(ax, 'static I_{DD} (mA)'); xlabel(ax, 'input voltage on a 5 V CMOS gate (V)');
plot(ax, [3.3 3.3], [1e-6 1e3*i33], ':', 'Color', C('blue')); plot(ax, 3.3, 1e3*i33, 'o', 'MarkerFaceColor', C('blue'), 'MarkerEdgeColor', 'w');
plot(ax, 2.5, 1e3*i25, 'o', 'MarkerFaceColor', C('red'), 'MarkerEdgeColor', 'w');
text(ax, 2.55, 1e3*i25*1.8, sprintf('floating input near mid-rail: %.1f mA', 1e3*i25), 'FontSize', 8, 'Color', C('red'));
text(ax, 3.4, 3e-3, sprintf('driven by 3.3 V logic: %.2f mA', 1e3*i33), 'FontSize', 8, 'Color', C('blue'));
text(ax, 0.15, 3e-5, 'at 0 V or 5 V: only leakage', 'FontSize', 8, 'Color', C('green'));
ttl(f, 'Q10.28  Static supply current of a 5 V CMOS input vs its input voltage (one gate)');
footer(f, m); exportFig(f, cfg, 'q10_28');
end

% =========================================================================
%  Q10.29  Back-powering: a 3.3 V UART TX (25 ohm) into an unpowered chip through its input clamp diode
% =========================================================================
function q29(cfg)
m = newModel('q10_29_back_powering');
T = 20e-3; rs = [25 1025]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Vt' s], lib('V'), 'v0', '3.3'); w(m, ['Vt' s ':R1'], 'GND:L1');
    add(m, ['Rs' s], lib('R'), 'R', num2str(rs(k))); add(m, ['Dc' s], lib('D'), 'Vf', '0.6', 'Ron', '5', 'Goff', '1e-9');
    addp(m, ['Cb' s], lib('C'), capP(10e-6, 0)); add(m, ['RLd' s], lib('R'), 'R', '3.3e3');
    add(m, ['Sw' s], lib('SW'), 'R_closed', '0.01', 'G_open', '1e-12');
    w(m, ['Vt' s ':L1'], ['Sw' s ':L1']); w(m, ['Sw' s ':R2'], ['Rs' s ':L1']);
    iMeas(m, ['i' s], ['Rs' s ':R1'], ['Dc' s ':L1']); w(m, ['Dc' s ':R1'], ['Cb' s ':L1']); w(m, ['Cb' s ':R1'], 'GND:L1');
    w(m, ['Cb' s ':L1'], ['RLd' s ':L1']); w(m, ['RLd' s ':R1'], 'GND:L1');
    if k == 1, drive(m, 'tx', ['Sw' s ':R1'], [0 0; 1e-3 0; 1.001e-3 1; T 1], '1'); else, w(m, 'S2PS_tx:R1', ['Sw' s ':R1']); end
    vMeas(m, ['v' s], ['Cb' s ':L1'], 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '2e-5');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb'); ia = sig(o, 'ia'); ib = sig(o, 'ib');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('unpowered rail: 25 ohm %.2f V (%.1f mA injected, peak %.0f mA); 1 k series %.2f V (%.2f mA)\n', va.y(end), 1e3*ia.y(end), 1e3*max(ia.y), vb.y(end), 1e3*ib.y(end));
[f, ax] = newFig(2, [1.2 1.0]);
ms = 1e3;
plot(ax(1), va.t*ms, va.y, 'Color', C('red')); plot(ax(1), vb.t*ms, vb.y, 'Color', C('blue'));
xlim(ax(1), [0 20]); ylim(ax(1), [-0.2 4.4]); ylabel(ax(1), 'V_{DD} of the "off" chip (V)');
legend(ax(1), {'TX direct (25 \Omega driver)', 'with 1 k\Omega series resistor'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 15, interp1(va.t, va.y, 15e-3), sprintf('rail back-powered to %.2f V through the clamp diode', va.y(end)), -0.03, 0.12, C('red'));
mark(ax(1), 15, interp1(vb.t, vb.y, 15e-3), sprintf('%.2f V', vb.y(end)), 0.03, -0.25, C('blue'));
plot(ax(2), ia.t*ms, 1e3*ia.y, 'Color', C('red')); plot(ax(2), ib.t*ms, 1e3*ib.y, 'Color', C('blue'));
xlim(ax(2), [0 20]); ylim(ax(2), [-2 30]); ylabel(ax(2), 'clamp current (mA)'); xlabel(ax(2), 'time (ms): TX idles HIGH from 1 ms');
mark(ax(2), 1.2, 1e3*max(ia.y), sprintf('%.0f mA inrush into the 10 µF rail capacitor', 1e3*max(ia.y)), 0.04, -0.12, C('red'));
ttl(f, 'Q10.29  Back-powering: a 3.3 V TX line into an unpowered chip (10 µF + 3.3 k\Omega on its rail)');
footer(f, m); exportFig(f, cfg, 'q10_29');
end

% =========================================================================
%  Q10.30  Slew rate and EMI: 10 MHz GPIO into 20 pF, fast (15 ohm) vs slow (150 ohm) drive: edges and harmonics
% =========================================================================
function q30(cfg)
m = newModel('q10_30_slew_emi');
add(m, 'VDD', lib('V'), 'v0', '3.3'); w(m, 'VDD:R1', 'GND:L1');
T = 2e-6; tc = (0:50e-9:T)'; g = gsrc(m, 'in', [tc 3.3*mod((0:numel(tc) - 1)', 2)], 0.3e-9);
ron = [15 150]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    addp(m, ['CL' s], lib('C'), capP(20e-12, 3.3)); w(m, ['CL' s ':R1'], 'GND:L1');
    inv(m, s, g, ['CL' s ':L1'], 'VDD:L1', 'GND:L1', ron(k));
    vMeas(m, ['v' s], ['CL' s ':L1'], 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '5e-11');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
N = 2^15; tq = linspace(1e-6, 2e-6, N + 1)'; tq(end) = [];
spec = @(s) 20*log10(2*abs(fft(interp1(s.t, s.y, tq)))/N + 1e-12);
Sa = spec(va); Sb = spec(vb); fr = (0:N - 1)'/(1e-6);
h = (1:2:61)'; idx = h*10 + 1;
trr = @(s) diff(xings(struct('t', s.t(s.t > 1e-6), 'y', s.y(s.t > 1e-6)), 0.33, 1));
r10 = xings(va, 0.33, 1); r90 = xings(va, 2.97, 1); r10 = r10(r10 > 1e-6); r90 = r90(r90 > r10(1)); tra = r90(1) - r10(1);
r10 = xings(vb, 0.33, 1); r90 = xings(vb, 2.97, 1); r10 = r10(r10 > 1e-6); r90 = r90(r90 > r10(1)); trb = r90(1) - r10(1);
k31 = find(h == 31); k11 = find(h == 11);
fprintf('rise time fast %.2f ns, slow %.2f ns; 11th harmonic (110 MHz): %.1f / %.1f dBV; 31st (310 MHz): %.1f / %.1f dBV\n', 1e9*tra, 1e9*trb, Sa(idx(k11)), Sb(idx(k11)), Sa(idx(k31)), Sb(idx(k31)));
[f, ax] = newFig(2, [1.0 1.3]);
ns = 1e9;
plot(ax(1), va.t*ns, va.y, 'Color', C('red')); plot(ax(1), vb.t*ns, vb.y, 'Color', C('blue'));
xlim(ax(1), [1040 1110]); ylim(ax(1), [-0.3 4.4]); ylabel(ax(1), 'GPIO pin (V)'); xlabel(ax(1), 'time (ns)');
legend(ax(1), {sprintf('fast drive (15 \\Omega): t_r = %.1f ns', 1e9*tra), sprintf('slow drive (150 \\Omega): t_r = %.1f ns', 1e9*trb)}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
stem(ax(2), fr(idx)/1e6, Sa(idx), 'Color', C('red'), 'MarkerFaceColor', C('red'), 'MarkerSize', 3, 'BaseValue', -100);
stem(ax(2), fr(idx)/1e6 + 3, Sb(idx), 'Color', C('blue'), 'MarkerFaceColor', C('blue'), 'MarkerSize', 3, 'BaseValue', -100);
set(ax(2), 'XScale', 'log'); xlim(ax(2), [8 700]); ylim(ax(2), [-80 10]); ylabel(ax(2), 'odd harmonics (dBV)'); xlabel(ax(2), 'frequency (MHz)');
text(ax(2), 12, -70, sprintf('at 310 MHz the slow edge is %.0f dB lower: less radiated EMI and crosstalk', Sa(idx(k31)) - Sb(idx(k31))), 'FontSize', 8, 'Color', C('blue'), 'BackgroundColor', 'w');
ttl(f, 'Q10.30  10 MHz GPIO into 20 pF: fast vs slow output drive, edges and harmonic spectrum');
footer(f, m); exportFig(f, cfg, 'q10_30');
end

% =========================================================================
%  Q10.31  Package ground bounce: 8 outputs (15 ohm) switch 30 pF loads through a 5 nH ground bond wire; quiet LOW output watched
% =========================================================================
function q31(cfg)
m = newModel('q10_31_package_ground_bounce');
add(m, 'VDD', lib('V'), 'v0', '3.3'); w(m, 'VDD:R1', 'GND:L1');
T = 25e-9; g = gsrc(m, 'in', [0 0; 5e-9 3.3; T 3.3], 0.5e-9);
lg_ = [5e-9 5e-9/3]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Lg' s], lib('L'), 'l', num2str(lg_(k)), 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
    addp(m, ['Cgi' s], lib('C'), capP(20e-12, 0)); w(m, ['Lg' s ':R1'], 'GND:L1'); w(m, ['Lg' s ':L1'], ['Cgi' s ':L1']); w(m, ['Cgi' s ':R1'], 'GND:L1');
    gi = ['Lg' s ':L1'];
    for j = 1:8
        b = sprintf('%s%d', s, j);
        addp(m, ['CL' b], lib('C'), capP(30e-12, 3.3)); w(m, ['CL' b ':R1'], 'GND:L1');
        inv(m, b, g, ['CL' b ':L1'], 'VDD:L1', gi, 15);
    end
    addp(m, ['Cq' s], lib('C'), capP(10e-12, 0)); w(m, ['Cq' s ':R1'], 'GND:L1');
    inv(m, ['q' s], 'VDD:L1', ['Cq' s ':L1'], 'VDD:L1', gi, 15);
    vMeas(m, ['q' s], ['Cq' s ':L1'], 'GND:L1'); vMeas(m, ['gi' s], gi, 'GND:L1'); vMeas(m, ['o' s], ['CL' s '1:L1'], 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '1e-11');
o = sim(m); qa = sig(o, 'qa'); qb = sig(o, 'qb'); oa = sig(o, 'oa');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
[pa, ka] = max(qa.y); [pb, kb] = max(qb.y);
fprintf('quiet LOW output peak: 1 ground pin %.2f V, 3 ground pins %.2f V; switching output 10-90%% done\n', pa, pb);
[f, ax] = newFig(2, [1.0 1.3]);
ns = 1e9;
plot(ax(1), oa.t*ns, oa.y, 'Color', C('dark')); xlim(ax(1), [3 20]); ylim(ax(1), [-1.8 4.3]); ylabel(ax(1), 'one of 8 outputs (V)');
plot(ax(2), qa.t*ns, qa.y, 'Color', C('red')); plot(ax(2), qb.t*ns, qb.y, 'Color', C('blue'));
yline(ax(2), 1.65, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(2), 16, 1.8, 'clock input threshold 1.65 V', 'FontSize', 8, 'Color', C('gray'));
xlim(ax(2), [3 20]); ylim(ax(2), [-1.6 2.6]); ylabel(ax(2), 'quiet LOW output (V)'); xlabel(ax(2), 'time (ns)');
legend(ax(2), {'1 ground bond (5 nH)', '3 ground bonds (1.7 nH)'}, 'Location', 'southeast', 'Box', 'off');
mark(ax(2), qa.t(ka)*ns, pa, sprintf('%.2f V spike on a LOW output: can clock the next chip', pa), 0.05, 0.05, C('red'));
mark(ax(2), qb.t(kb)*ns, pb, sprintf('%.2f V', pb), 0.05, -0.15, C('blue'));
ttl(f, 'Q10.31  Package ground bounce: 8 outputs (15 \Omega) switch 30 pF each, one LOW output watched');
footer(f, m); exportFig(f, cfg, 'q10_31');
end

% =========================================================================
%  Q10.32  Unterminated 15 cm line (50 ohm, 1 ns) from a 10 ohm driver into a CMOS input with clamp diodes; 39 ohm series fix
% =========================================================================
function q32(cfg)
m = newModel('q10_32_overshoot_clamp');
add(m, 'VDD', lib('V'), 'v0', '3.3'); w(m, 'VDD:R1', 'GND:L1');
T = 40e-9; N = 10; L = 50*1e-9/N; Cs = 1e-9/50/N; g = gsrc(m, 'in', [0 0; 5e-9 3.3; 22e-9 0; T 0], 0.5e-9);
rs = [10 49]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['Rs' s], lib('R'), 'R', num2str(rs(k))); w(m, g, ['Rs' s ':L1']); prev = ['Rs' s ':R1'];
    for j = 1:N
        nn = sprintf('%s%d', s, j);
        add(m, ['L' nn], lib('L'), 'l', num2str(L), 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
        addp(m, ['C' nn], lib('C'), capP(Cs, 0));
        w(m, prev, ['L' nn ':L1']); w(m, ['L' nn ':R1'], ['C' nn ':L1']); w(m, ['C' nn ':R1'], 'GND:L1'); prev = ['L' nn ':R1'];
    end
    addp(m, ['Cin' s], lib('C'), capP(3e-12, 0)); w(m, prev, ['Cin' s ':L1']); w(m, ['Cin' s ':R1'], 'GND:L1');
    add(m, ['Dh' s], lib('D'), 'Vf', '0.6', 'Ron', '3', 'Goff', '1e-12'); add(m, ['Dl' s], lib('D'), 'Vf', '0.6', 'Ron', '3', 'Goff', '1e-12');
    iMeas(m, ['ih' s], ['Dh' s ':R1'], 'VDD:L1'); w(m, prev, ['Dh' s ':L1']);
    iMeas(m, ['il' s], 'GND:L1', ['Dl' s ':L1']); w(m, ['Dl' s ':R1'], prev);
    vMeas(m, ['v' s], prev, 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '1e-11');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb'); iha = sig(o, 'iha'); ila = sig(o, 'ila');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('10 ohm: max %.2f V, min %.2f V, clamp currents +%.1f / %.1f mA; terminated: max %.2f V, min %.2f V\n', max(va.y), min(va.y), 1e3*max(iha.y), 1e3*max(ila.y), max(vb.y), min(vb.y));
[f, ax] = newFig(2, [1.3 1.0]);
ns = 1e9;
plot(ax(1), va.t*ns, va.y, 'Color', C('red')); plot(ax(1), vb.t*ns, vb.y, 'Color', C('blue'));
yline(ax(1), 3.3, ':', 'Color', C('gray'), 'HandleVisibility', 'off'); yline(ax(1), 0, ':', 'Color', C('gray'), 'HandleVisibility', 'off');
xlim(ax(1), [0 40]); ylim(ax(1), [-2 6.8]); ylabel(ax(1), 'receiver input (V)');
legend(ax(1), {'10 \Omega driver, unterminated', '10 + 39 \Omega series termination'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
[~, k1] = max(va.y); [~, k2] = min(va.y);
mark(ax(1), va.t(k1)*ns, va.y(k1), sprintf('%.2f V: clamped one diode drop above V_{DD}', va.y(k1)), 0.04, 0.0, C('red'));
mark(ax(1), va.t(k2)*ns, va.y(k2), sprintf('%.2f V undershoot', va.y(k2)), 0.04, 0.05, C('red'));
plot(ax(2), iha.t*ns, 1e3*iha.y, 'Color', C('red')); plot(ax(2), ila.t*ns, -1e3*ila.y, '--', 'Color', C('red'));
xlim(ax(2), [0 40]); ylabel(ax(2), 'clamp current (mA)'); xlabel(ax(2), 'time (ns)');
legend(ax(2), {'into V_{DD} (upper diode)', 'out of GND (lower diode, shown negative)'}, 'Location', 'northeast', 'Box', 'off');
mark(ax(2), iha.t(find(iha.y == max(iha.y), 1))*ns, 1e3*max(iha.y), sprintf('%.0f mA injected', 1e3*max(iha.y)), 0.04, -0.05, C('red'));
ttl(f, 'Q10.32  Unterminated 15 cm, 50 \Omega line into a CMOS input: ringing, clamp current, fix');
footer(f, m); exportFig(f, cfg, 'q10_32');
end

% =========================================================================
%  Q10.33  Floating CMOS input (5 pF, 10 Gohm leakage) near 230 V mains wiring (0.5 pF): 50 Hz toggling and supply spikes
% =========================================================================
function q33(cfg)
m = newModel('q10_33_floating_input_hum');
add(m, 'VDD', lib('V'), 'v0', '3.3'); w(m, 'VDD:R1', 'GND:L1');
T = 40e-3; add(m, 'Vm', lib('CV')); w(m, 'Vm:R2', 'GND:L1');
t = linspace(0, T, 8001)'; drive(m, 'vm', 'Vm:R1', [t 230*sqrt(2)*sin(2*pi*50*t)], 'V');
addp(m, 'Cc', lib('C'), capP(0.06e-12, -1.65)); addp(m, 'Cin', lib('C'), capP(5e-12, 1.65)); add(m, 'Rlk', lib('R'), 'R', '1e10'); add(m, 'Rlk2', lib('R'), 'R', '1e10');
w(m, 'Vm:L1', 'Cc:L1'); w(m, 'Cc:R1', 'Cin:L1'); w(m, 'Cin:R1', 'GND:L1'); w(m, 'Cin:L1', 'Rlk:L1'); w(m, 'Rlk:R1', 'GND:L1');
w(m, 'Cin:L1', 'Rlk2:L1'); w(m, 'Rlk2:R1', 'VDD:L1');
iSensor(m, 'i'); w(m, 'VDD:L1', 'IS_i:L1');
addp(m, 'Co', lib('C'), capP(5e-12, 0)); w(m, 'Co:R1', 'GND:L1');
add(m, 'Rg', lib('R'), 'R', '1e3'); w(m, 'Cin:L1', 'Rg:L1');
inv(m, 'a', 'Rg:R1', 'Co:L1', 'IS_i:R2', 'GND:L1', 25);
vMeas(m, 'vin', 'Cin:L1', 'GND:L1'); vMeas(m, 'vo', 'Co:L1', 'GND:L1');
setSimNA(m, T, 'MaxStep', '5e-6', 'Solver', 'daessc');
o = sim(m); vin = sig(o, 'vin'); vo = sig(o, 'vo'); ii = sig(o, 'i');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ne = numel(xings(struct('t', vo.t(vo.t > 2e-3), 'y', vo.y(vo.t > 2e-3)), 1.65, 0));
tq = linspace(2e-3, T, 400001)'; iav = mean(interp1(ii.t, ii.y, tq)); ii.y(ii.t < 1e-3) = 0;
fprintf('floating input: %d output edges in 38 ms (50 Hz), input swings %.2f..%.2f V, average I_DD %.1f uA, peak %.2f mA\n', ne, min(vin.y(vin.t > 2e-3)), max(vin.y(vin.t > 2e-3)), 1e6*iav, 1e3*max(ii.y));
[f, ax] = newFig(2, [1.3 1.0]);
ms = 1e3;
plot(ax(1), vin.t*ms, vin.y, 'Color', C('red')); plot(ax(1), vo.t*ms, vo.y, 'Color', C('blue'));
xlim(ax(1), [0 40]); ylim(ax(1), [-1.2 5.2]); ylabel(ax(1), 'V');
legend(ax(1), {'floating input (leakage holds it near mid-rail)', 'gate output'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
plot(ax(2), ii.t*ms, 1e3*ii.y, 'Color', C('red'));
xlim(ax(2), [0 40]); ylabel(ax(2), 'I_{DD} (mA)'); xlabel(ax(2), 'time (ms)');
[pk, kp] = max(ii.y); mark(ax(2), ii.t(kp)*ms, 1e3*pk, sprintf('crowbar spikes of %.1f mA at every slow crossing of mid-rail', 1e3*pk), 0.04, -0.1, C('red'));
ttl(f, 'Q10.33  An unconnected CMOS input coupled to mains wiring by 0.06 pF: the gate toggles at 50 Hz');
footer(f, m); exportFig(f, cfg, 'q10_33');
end

% =========================================================================
%  Q10.34  Latch-up: parasitic PNP/NPN thyristor in a CMOS chip triggered by 30 mA injected into the substrate
% =========================================================================
function q34(cfg)
m = newModel('q10_34_latchup');
T = 3e-3;
add(m, 'Vs', lib('CV')); w(m, 'Vs:R2', 'GND:L1');
drive(m, 'vs', 'Vs:R1', [0 0; 0.1e-3 3.3; 2e-3 3.3; 2.0001e-3 0; 2.4e-3 0; 2.5e-3 3.3; T 3.3], 'V');
add(m, 'Rsrc', lib('R'), 'R', '1'); iMeas(m, 'idd', 'Vs:L1', 'Rsrc:L1');
add(m, 'Rnw', lib('R'), 'R', '1e3'); add(m, 'Rps', lib('R'), 'R', '500'); add(m, 'Rcore', lib('R'), 'R', '330');
add(m, 'Qp', elib('PNP')); add(m, 'Qn', elib('NPN'));
% PNP: E = VDD (p+ source), B = n-well, C = p-substrate;  NPN: B = p-substrate, C = n-well, E = GND (n+ source)
w(m, 'Rsrc:R1', 'Qp:R2'); w(m, 'Rsrc:R1', 'Rnw:L1'); w(m, 'Rnw:R1', 'Qp:L1'); w(m, 'Qp:R1', 'Rps:L1'); w(m, 'Rps:R1', 'GND:L1');
w(m, 'Qp:R1', 'Qn:L1'); w(m, 'Qn:R1', 'Rnw:R1'); w(m, 'Qn:R2', 'GND:L1');
w(m, 'Rsrc:R1', 'Rcore:L1'); w(m, 'Rcore:R1', 'GND:L1');
add(m, 'Iinj', lib('CI')); w(m, 'Iinj:L1', 'Qp:R1'); w(m, 'Iinj:R2', 'GND:L1');
drive(m, 'inj', 'Iinj:R1', [0 0; 0.5e-3 0; 0.5001e-3 0.03; 0.51e-3 0.03; 0.5101e-3 0; T 0], 'A');
vMeas(m, 'vdd', 'Rsrc:R1', 'GND:L1');
setSimNA(m, T, 'MaxStep', '1e-6');
o = sim(m); idd = sig(o, 'idd'); vdd = sig(o, 'vdd');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
at = @(s, t) interp1(s.t, s.y, t);
fprintf('I_DD before %.1f mA, after the 10 us pulse %.0f mA (VDD %.2f V), after power cycle %.1f mA\n', 1e3*at(idd, 0.4e-3), 1e3*at(idd, 1.5e-3), at(vdd, 1.5e-3), 1e3*at(idd, 2.8e-3));
[f, ax] = newFig(2, [1.2 1.0]);
ms = 1e3;
plot(ax(1), idd.t*ms, 1e3*idd.y, 'Color', C('red')); xlim(ax(1), [0 3]); ylabel(ax(1), 'supply current (mA)');
yl = ylim(ax(1)); ylim(ax(1), [-0.08*yl(2) 1.3*yl(2)]);
mark(ax(1), 0.25, 1e3*at(idd, 0.25e-3), sprintf('normal: %.0f mA', 1e3*at(idd, 0.25e-3)), 0.03, 0.15, C('green'));
mark(ax(1), 1.2, 1e3*at(idd, 1.2e-3), sprintf('after a 10 µs, 30 mA injection: latched at %.0f mA, stays', 1e3*at(idd, 1.2e-3)), 0.03, 0.12, C('red'));
mark(ax(1), 2.7, 1e3*at(idd, 2.7e-3), 'power cycled: back to normal', -0.03, 0.2, C('green'));
plot(ax(2), vdd.t*ms, vdd.y, 'Color', C('blue')); xlim(ax(2), [0 3]); ylim(ax(2), [-0.3 4]); ylabel(ax(2), 'chip V_{DD} (V)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), 1.2, at(vdd, 1.2e-3), sprintf('V_{DD} collapses to %.2f V', at(vdd, 1.2e-3)), 0.03, -0.2, C('blue'));
ttl(f, 'Q10.34  CMOS latch-up: the parasitic PNP-NPN thyristor fires and holds until power is removed');
footer(f, m); exportFig(f, cfg, 'q10_34');
end

% =========================================================================
%  Q10.35  Slow (2 us) clock edge with 60 mV p-p, 20 MHz noise: plain CMOS input vs Schmitt-trigger input
% =========================================================================
function q35(cfg)
m = newModel('q10_35_slow_edge_noise');
add(m, 'VDD', lib('V'), 'v0', '3.3'); w(m, 'VDD:R1', 'GND:L1');
T = 3e-6; t = linspace(0, T, 30001)'; ramp = 3.3*min(max((t - 0.5e-6)/2e-6, 0), 1);
vin = ramp + 0.1*sin(2*pi*20e6*t);
g = gsrc(m, 'in', [t vin], 0);
addp(m, 'Co', lib('C'), capP(5e-12, 3.3)); w(m, 'Co:R1', 'GND:L1');
inv(m, 'a', g, 'Co:L1', 'VDD:L1', 'GND:L1', 25);
add(m, 'Rsch', lib('R'), 'R', '20'); w(m, g, 'Rsch:L1');
addp(m, 'SCH', elib('SCH'), [lgp(3) {'V_IL', '1.3', 'V_IH', '2.0'}]); w(m, 'Rsch:R1', 'SCH:L1');
vMeas(m, 'vo', 'Co:L1', 'GND:L1'); ld(m, 'SCH:R1', 'vs'); vMeas(m, 'vin', g, 'GND:L1');
setSimNA(m, T, 'MaxStep', '1e-9');
o = sim(m); vo = sig(o, 'vo'); vs = sig(o, 'vs'); vi = sig(o, 'vin');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
na = numel(xings(struct('t', vo.t(vo.t > 0.2e-6), 'y', vo.y(vo.t > 0.2e-6)), 1.65, 0));
ns_ = numel(xings(struct('t', vs.t(vs.t > 0.2e-6), 'y', vs.y(vs.t > 0.2e-6)), 1.65, 0));
xa = xings(struct('t', vo.t(vo.t > 0.2e-6), 'y', vo.y(vo.t > 0.2e-6)), 1.65, 0);
fprintf('output edges for one slow input edge: plain inverter %d (between %.3f and %.3f us), Schmitt %d\n', na, 1e6*xa(1), 1e6*xa(end), ns_);
[f, ax] = newFig(3, [0.9 1.0 0.9]);
us = 1e6;
plot(ax(1), vi.t*us, vi.y, 'Color', C('dark')); yline(ax(1), 1.65, ':', 'Color', C('gray'));
xlim(ax(1), [0.3 3]); ylim(ax(1), [-0.3 4]); ylabel(ax(1), 'input (V)');
text(ax(1), 0.35, 3.4, '2 µs ramp + 200 mV p-p, 20 MHz noise (supply/crosstalk)', 'FontSize', 8, 'Color', C('dark'));
plot(ax(2), vo.t*us, vo.y, 'Color', C('red')); xlim(ax(2), [0.3 3]); ylim(ax(2), [-0.3 4.8]); ylabel(ax(2), 'plain CMOS input');
mark(ax(2), xa(1)*us, 1.65, sprintf('%d output edges while the input crawls through the threshold', na), 0.06, 0.3, C('red'));
plot(ax(3), vs.t*us, vs.y, 'Color', C('green')); xlim(ax(3), [0.3 3]); ylim(ax(3), [-0.3 4.8]); ylabel(ax(3), 'Schmitt input'); xlabel(ax(3), 'time (µs)');
xsc = xings(vs, 1.65, 0); xsc = xsc(xsc > 0.2e-6);
mark(ax(3), xsc(1)*us, 1.65, sprintf('%d clean edge (hysteresis 0.7 V > noise)', ns_), 0.06, 0.3, C('green'));
ttl(f, 'Q10.35  A slow, noisy clock edge: a plain CMOS input chatters, a Schmitt-trigger input does not');
footer(f, m); exportFig(f, cfg, 'q10_35');
end

% =========================================================================
%  Helpers copied verbatim from make_waveforms.m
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
