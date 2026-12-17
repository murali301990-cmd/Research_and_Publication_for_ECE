function make_waveforms_cA1(qs)
%MAKE_WAVEFORMS_CA1 Simscape models and annotated waveform plots for calculation addon chapter A1
% (parallel resistors, fast interview method).
%
%   make_waveforms_cA1          % all questions
%   make_waveforms_cA1([2 4])   % only Q_A1.2 and Q_A1.4
%
% Models: calculation_addon/simulations/models/cA1_K_*.slx
% Plots:  calculation_addon/diagrams/waveforms/cA1_K.png

if nargin < 1, qs = 1:5; end
here = fileparts(mfilename('fullpath'));
cfg.models = fullfile(here, 'models');
cfg.plots  = fullfile(here, '..', 'diagrams', 'waveforms');
if ~exist(cfg.models, 'dir'), mkdir(cfg.models); end
if ~exist(cfg.plots, 'dir'), mkdir(cfg.plots); end
load_system('fl_lib'); load_system('nesl_utility');
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 8.5, 'defaultLineLineWidth', 1.6);

% out name, model name, R_large, R_small, title
cases = {
    'cA1_1', 'cA1_1_47k_10k',  47e3,  10e3, 'A1.1  47 k\Omega || 10 k\Omega: parallel pair under a 12 V step'
    'cA1_2', 'cA1_2_1M_47k',   1e6,   47e3, 'A1.2  1 M\Omega || 47 k\Omega: the large resistor steals little current'
    'cA1_3', 'cA1_3_100k_1k',  100e3, 1e3,  'A1.3  100 k\Omega || 1 k\Omega: the smaller resistor sets the answer'
    'cA1_4', 'cA1_4_10k_2k2',  10e3,  2.2e3, 'A1.4  10 k\Omega || 2.2 k\Omega: why "half the smaller one" is wrong'
    'cA1_5', 'cA1_5_1M_10k',   1e6,   10e3, 'A1.5  1 M\Omega in parallel with 10 k\Omega: only a 1 % change'
    };

for q = qs
    fprintf('\n===== Question A1.%d =====\n', q);
    try
        parallel_q(cfg, cases{q, 1}, cases{q, 2}, cases{q, 3}, cases{q, 4}, cases{q, 5});
    catch e
        fprintf(2, 'A1.%d FAILED: %s\n', q, getReport(e, 'basic'));
        bdclose('all'); close all
    end
end
end

function parallel_q(cfg, outName, name, RL, RS, ttlstr)
% Two resistors across a 12 V step. Current sensors measure the total and each branch.
m = newModel(name);
add(m, 'Vs', lib('CV'));
add(m, 'IStot', lib('IS')); add(m, 'ISL', lib('IS')); add(m, 'ISS', lib('IS'));
add(m, 'RL', lib('R'), 'R', num2str(RL)); add(m, 'RS', lib('R'), 'R', num2str(RS));
w(m, 'Vs:R2', 'GND:L1');
w(m, 'Vs:L1', 'IStot:L1'); w(m, 'IStot:R2', 'ISL:L1'); w(m, 'IStot:R2', 'ISS:L1');
w(m, 'ISL:R2', 'RL:L1'); w(m, 'ISS:R2', 'RS:L1');
w(m, 'RL:R1', 'GND:L1'); w(m, 'RS:R1', 'GND:L1');
drive(m, 'v', 'Vs:R1', [0 0; 0.5e-3 0; 0.5001e-3 12; 3e-3 12], 'V');
vMeas(m, 'src', 'Vs:L1', 'GND:L1');
ps2sl(m, 'tot', 'IStot:R1', 'A');
ps2sl(m, 'big', 'ISL:R1', 'A');
ps2sl(m, 'small', 'ISS:R1', 'A');
setSim(m, 3e-3);
save_system(m, fullfile(cfg.models, [name '.slx']));
o = sim(m);
close_system(m, 0);

Vs_ = sig(o, 'src'); It = sig(o, 'tot'); Ib = sig(o, 'big'); Is_ = sig(o, 'small');
sel = It.t >= 2.2e-3;
Vv = mean(Vs_.y(sel)); Itot = mean(It.y(sel)); Ibig = mean(Ib.y(sel)); Ism = mean(Is_.y(sel));
Req = Vv / Itot;
fprintf('%s: V = %.4f V, Itot = %.6f mA, I_big = %.6f mA, I_small = %.6f mA, Req = %.5f kOhm\n', ...
    name, Vv, Itot*1e3, Ibig*1e3, Ism*1e3, Req/1e3);

[f, ax] = newFig(2, [0.9 1.8]);
plot(ax(1), Vs_.t*1e3, Vs_.y, '-', 'Color', C('dark'), 'LineWidth', 1.8);
xlim(ax(1), [0 3]); ylim(ax(1), [0 15]); ylabel(ax(1), 'V_{src} (V)');
set(ax(1), 'XTickLabel', []);
mark(ax(1), 1.2, Vv, sprintf('%.1f V applied at 0.5 ms', Vv), 0.04, -0.38, C('dark'));

plot(ax(2), It.t*1e3, It.y*1e3, '-', 'Color', C('dark'), 'LineWidth', 1.8);
plot(ax(2), Ib.t*1e3, Ib.y*1e3, '-', 'Color', C('blue'), 'LineWidth', 1.4);
plot(ax(2), Is_.t*1e3, Is_.y*1e3, '-', 'Color', C('orange'), 'LineWidth', 1.4);
xlim(ax(2), [0 3]); ylim(ax(2), [0 max(It.y)*1e3*1.45]);
xlabel(ax(2), 'time (ms)'); ylabel(ax(2), 'current (mA)');
legend(ax(2), {'total current', ['through R_L = ' rlabel(RL)], ...
    ['through R_S = ' rlabel(RS)]}, 'Location', 'northwest', 'Box', 'off');
mark(ax(2), 2.6, Itot*1e3, sprintf('I_{tot} = %.3f mA  \\rightarrow  R_{eq} = V / I = %.3f k\\Omega', ...
    Itot*1e3, Req/1e3), -0.02, 0.22, C('dark'));
mark(ax(2), 2.6, Ibig*1e3, sprintf('R_L branch: %.3f mA', Ibig*1e3), -0.02, 0.12, C('blue'));
mark(ax(2), 2.6, Ism*1e3, sprintf('R_S branch: %.3f mA', Ism*1e3), -0.02, -0.12, C('orange'));

ttl(f, ttlstr);
footer(f, name);
exportFig(f, cfg, outName);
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
