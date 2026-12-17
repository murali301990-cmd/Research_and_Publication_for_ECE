function make_waveforms_cA2(qs)
%MAKE_WAVEFORMS_CA2 Simscape models and annotated waveform plots for calculation addon chapter A2
% (parallel inductors, fast interview method).
%
%   make_waveforms_cA2          % all questions
%   make_waveforms_cA2([2 4])   % only A2.2 and A2.4
%
% A 12 V step drives a 1 ohm test resistor and two parallel inductors. The total current
% rises as an RL step with tau = L_eq / R, so the measured 63.2 % point gives L_eq.
% Models: calculation_addon/simulations/models/cA2_K_*.slx
% Plots:  calculation_addon/diagrams/waveforms/cA2_K.png

if nargin < 1, qs = 1:5; end
here = fileparts(mfilename('fullpath'));
cfg.models = fullfile(here, 'models');
cfg.plots  = fullfile(here, '..', 'diagrams', 'waveforms');
if ~exist(cfg.models, 'dir'), mkdir(cfg.models); end
if ~exist(cfg.plots, 'dir'), mkdir(cfg.plots); end
load_system('fl_lib'); load_system('nesl_utility');
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 8.5, 'defaultLineLineWidth', 1.6);

R = 1;   % test resistor in ohm
% out name, model name, L_large [H], L_small [H], title
cases = {
    'cA2_1', 'cA2_1_10u_10u',   10e-6,  10e-6,  'A2.1  10 \muH || 10 \muH: an RL rise with a 1 \Omega test resistor'
    'cA2_2', 'cA2_2_4m7_1m',    4.7e-3, 1e-3,   'A2.2  4.7 mH || 1 mH: the smaller inductor sets the answer'
    'cA2_3', 'cA2_3_100u_25u',  100e-6, 25e-6,  'A2.3  100 \muH || 25 \muH: a 4:1 ratio gives 20 \muH'
    'cA2_4', 'cA2_4_1m_100u',   1e-3,   100e-6, 'A2.4  1 mH || 100 \muH: the 100 \muH branch carries ~91 % of the current'
    'cA2_5', 'cA2_5_10m_0m1',   10e-3,  0.1e-3, 'A2.5  10 mH || 0.1 mH: a 100:1 ratio, the small L sets the answer'
    };

for q = qs
    fprintf('\n===== Question A2.%d =====\n', q);
    try
        parallel_q(cfg, cases{q, 1}, cases{q, 2}, cases{q, 3}, cases{q, 4}, R, cases{q, 5});
    catch e
        fprintf(2, 'A2.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

function parallel_q(cfg, outName, name, LL, LS, R, ttlstr)
% Two inductors in parallel behind a 1 ohm test resistor and a 12 V step.
Leq = LS / (1 + LS/LL);          % L_eq = L_small / (1 + 1/k), k = L_large / L_small
tau = Leq / R; tstop = 6*tau;
m = newModel(name);
add(m, 'Vs', lib('CV'));
add(m, 'Rt', lib('R'), 'R', sprintf('%.12g', R));
add(m, 'IStot', lib('IS')); add(m, 'ISL', lib('IS')); add(m, 'ISS', lib('IS'));
add(m, 'LL', lib('L'), 'L', sprintf('%.12g', LL)); add(m, 'LS', lib('L'), 'L', sprintf('%.12g', LS));
w(m, 'Vs:R2', 'GND:L1');
w(m, 'Vs:L1', 'Rt:L1'); w(m, 'Rt:R1', 'IStot:L1');
w(m, 'IStot:R2', 'ISL:L1'); w(m, 'IStot:R2', 'ISS:L1');
w(m, 'ISL:R2', 'LL:L1'); w(m, 'ISS:R2', 'LS:L1');
w(m, 'LL:R1', 'GND:L1'); w(m, 'LS:R1', 'GND:L1');
drive(m, 'v', 'Vs:R1', [0 12; tstop 12], 'V');
vMeas(m, 'src', 'Vs:L1', 'GND:L1');
ps2sl(m, 'tot', 'IStot:R1', 'A');
ps2sl(m, 'big', 'ISL:R1', 'A');
ps2sl(m, 'small', 'ISS:R1', 'A');
setSim(m, tstop);
save_system(m, fullfile(cfg.models, [name '.slx']));
o = sim(m);
close_system(m, 0);

Vs_ = sig(o, 'src'); It = sig(o, 'tot'); Ib = sig(o, 'big'); Is_ = sig(o, 'small');
If = mean(It.y(It.t > 0.95*tstop));              % final current = V / R
target = (1 - exp(-1)) * If;
idx = find(It.y >= target, 1);
t63 = interp1(It.y(idx-1:idx), It.t(idx-1:idx), target);
Lmeas = t63 * R;
fprintf('%s: tau_nom = %.4g us, I_final = %.5f A, t63 = %.4f us, L_meas = %.5g uH, L_formula = %.5g uH\n', ...
    name, tau*1e6, If, t63*1e6, Lmeas*1e6, Leq*1e6);
fprintf('   branch split at end: I_big / I_small = %.4f (L_small / L_large = %.4f)\n', ...
    mean(Ib.y(It.t > 0.95*tstop)) / mean(Is_.y(It.t > 0.95*tstop)), LS/LL);

x = It.t / tau;
[f, ax] = newFig(2, [0.9 1.8]);
plot(ax(1), Vs_.t/tau, Vs_.y, '-', 'Color', C('dark'), 'LineWidth', 1.8);
xlim(ax(1), [0 6]); ylim(ax(1), [0 15]); ylabel(ax(1), 'V_{src} (V)');
set(ax(1), 'XTickLabel', []);
mark(ax(1), 1, 12, 'V_{src} = 12 V from t = 0', 0.04, -0.38, C('dark'));

plot(ax(2), x, It.y, '-', 'Color', C('dark'), 'LineWidth', 1.8);
plot(ax(2), x, Ib.y, '-', 'Color', C('blue'), 'LineWidth', 1.4);
plot(ax(2), x, Is_.y, '-', 'Color', C('orange'), 'LineWidth', 1.4);
plot(ax(2), x, If*(1 - exp(-x)), ':', 'Color', C('gray'), 'LineWidth', 1.2);
xlim(ax(2), [0 6]); ylim(ax(2), [0 1.45*If]);
xlabel(ax(2), 'time / \tau_{formula}   (\tau = L_{eq} / R)'); ylabel(ax(2), 'current (A)');
legend(ax(2), {'total current', ['through L_L = ' linlabel(LL)], ['through L_S = ' linlabel(LS)], ...
    'ideal RL step with L_{eq}'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(2), 1, target, sprintf('63.2%% at x = 1: L_{meas} = R\\tau = %s', linlabel(Lmeas)), 0.04, 0.22, C('dark'));
mark(ax(2), 5.2, If, sprintf('I_{final} = V / R = %.1f A', If), -0.02, -0.14, C('dark'));

ttl(f, ttlstr);
footer(f, name);
exportFig(f, cfg, outName);
end

function s = linlabel(L)
% Inductance as a label: 4.7 mH or 100 \muH
if L >= 1e-3, s = sprintf('%.3g mH', L*1e3); else, s = sprintf('%.3g \\muH', L*1e6); end
end

% =========================================================================
%  Simulation helpers (copied from make_waveforms_ch06.m)
% =========================================================================
function s = rlabel(R)
% Resistance as a legend string: 1 M\Omega or 47 k\Omega
if R >= 1e6, s = sprintf('%g M\\Omega', R/1e6); else, s = sprintf('%g k\\Omega', R/1e3); end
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
set_param(m, 'StopTime', sprintf('%.12g', stop), 'Solver', 'ode23t', 'RelTol', '1e-6', ...
    'AbsTol', 'auto', 'ReturnWorkspaceOutputs', 'on', 'SimscapeLogType', 'none', varargin{:});
try, Simulink.BlockDiagram.arrangeSystem(m); catch, end
end

function s = sig(o, tag)
ts = o.get(tag); s.t = ts.Time; s.y = squeeze(ts.Data);
end

% =========================================================================
%  Plot helpers (copied from make_waveforms_ch06.m)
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
subtitle(f.UserData, ['Simscape model: calculation_addon/simulations/models/' model '.slx'], 'Interpreter', 'none', ...
    'FontSize', 7, 'Color', C('gray'), 'FontName', 'Segoe UI');
end

function exportFig(f, cfg, name)
file = fullfile(cfg.plots, [name '.png']);
exportgraphics(f, file, 'Resolution', 220, 'BackgroundColor', 'white');
close(f); fprintf('wrote %s\n', file);
end
