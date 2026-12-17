function make_waveforms_ch11(qs)
%MAKE_WAVEFORMS_CH10 Build the Simscape models for Chapter 11 (Programmable Logic Devices),
% simulate them and export annotated waveform plots (part 6 of each question).
%
%   make_waveforms_ch11          % all questions (1..10)
%   make_waveforms_ch11([2 9])   % only Q11.2 and Q11.9
%
% Models are saved to simulations/models/q11_K_*.slx, plots to diagrams/waveforms/q11_K.png.
% Requires Simulink + Simscape + Simscape Electrical.

if nargin < 1, qs = 1:10; end
here = fileparts(mfilename('fullpath'));
cfg.models = fullfile(here, 'models');
cfg.plots  = fullfile(here, '..', 'diagrams', 'waveforms');
if ~exist(cfg.models, 'dir'), mkdir(cfg.models); end
if ~exist(cfg.plots, 'dir'), mkdir(cfg.plots); end
load_system('fl_lib'); load_system('nesl_utility'); load_system('ee_lib');
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 8.5, 'defaultLineLineWidth', 1.6);

fns = arrayfun(@(k) str2func(sprintf('q%d', k)), 1:10, 'UniformOutput', false);
for q = qs
    fprintf('\n===== Question 11.%d =====\n', q);
    try
        fns{q}(cfg);
    catch e
        fprintf(2, 'Q11.%d FAILED: %s\n', q, getReport(e, 'basic'));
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
%  Q11.1  PAL macrocell: majority function A·B + B·C + A·C, combinational vs registered output, skewed inputs
% =========================================================================
function q1(cfg)
m = newModel('q11_1_pal_macrocell');
Tc = 50e-9; T = 8*Tc; codes = [0 3 5 6 7 6 5 3];
% bits arrive with skew (A 3 ns late, B 1.5 ns late) as from different input pins and routing
dl = [3 1.5 0]*1e-9; nm = {'A', 'B', 'C'}; nd = struct();
for k = 1:3
    v = 3.3*bitget(codes', 4 - k); tt = (0:7)'*Tc + 5e-9 + dl(k);
    nd.(nm{k}) = lsrc(m, nm{k}, [0 v(1); tt(2:end) v(2:end); T v(end)], 0.5e-9);
end
lg(m, 'P1', 'AND', 3); lg(m, 'P2', 'AND', 3); lg(m, 'P3', 'AND', 3); lg(m, 'O1', 'OR', 3); lg(m, 'O2', 'OR', 3);
w(m, nd.A, 'P1:L1'); w(m, nd.B, 'P1:L2'); w(m, nd.B, 'P2:L1'); w(m, nd.C, 'P2:L2'); w(m, nd.A, 'P3:L1'); w(m, nd.C, 'P3:L2');
w(m, 'P1:R1', 'O1:L1'); w(m, 'P2:R1', 'O1:L2'); w(m, 'O1:R1', 'O2:L1'); w(m, 'P3:R1', 'O2:L2');
tc = (0:Tc/2:T)'; ck = lsrc(m, 'clk', [tc 3.3*mod((0:numel(tc) - 1)', 2)], 0.5e-9);
addp(m, 'FF', elib('DFF'), [lgp(4) {'edgeTrigger', 'ee.enum.ic.edgeTrigger.rising', 'tSetup', '2', 'tHold', '1'}]);
w(m, 'O2:R1', 'FF:L1'); w(m, ck, 'FF:L2');
ld(m, 'O2:R1', 'f'); ld(m, 'FF:R1', 'q'); ld(m, ck, 'clk');
setSimNA(m, T, 'MaxStep', '1e-10');
o = sim(m); f1 = sig(o, 'f'); q = sig(o, 'q'); ck = sig(o, 'clk');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
xf = xings(f1, 1.65, 0); xf = xf(xf > 30e-9); xq = xings(q, 1.65, 0); xq = xq(xq > 30e-9);
maj = sum(bitget(repmat(codes', 1, 3), repmat(1:3, 8, 1)), 2) >= 2;
[vmin, km] = min(f1.y + 10*(f1.t < 140e-9 | f1.t > 260e-9));
fprintf('expected majority %s; combinational output edges %d (needed %d); registered output edges %d; glitch min %.2f V at %.1f ns\n', ...
    mat2str(maj'), numel(xf), sum(abs(diff(maj))), numel(xq), vmin, 1e9*f1.t(km));
[f, ax] = newFig(3, [0.9 0.9 0.9]);
ns = 1e9;
plot(ax(1), ck.t*ns, ck.y, 'Color', C('gray')); xlim(ax(1), [0 400]); ylim(ax(1), [-0.4 4.6]); ylabel(ax(1), 'clock');
for k = 1:8, text(ax(1), (k - 1)*50 + 12, 4.1, sprintf('ABC=%s', dec2bin(codes(k), 3)), 'FontSize', 7.5, 'Color', C('dark')); end
plot(ax(2), f1.t*ns, f1.y, 'Color', C('red')); xlim(ax(2), [0 400]); ylim(ax(2), [-0.4 4.6]); ylabel(ax(2), 'combinational');
mark(ax(2), f1.t(km)*ns, vmin, sprintf('glitch to %.2f V: B·C hands over to A·B with skewed inputs', vmin), 0.04, 0.2, C('red'));
plot(ax(3), q.t*ns, q.y, 'Color', C('green')); xlim(ax(3), [0 400]); ylim(ax(3), [-0.4 4.6]); ylabel(ax(3), 'registered'); xlabel(ax(3), 'time (ns)');
mark(ax(3), 300, interp1(q.t, q.y, 300e-9), 'macrocell flip-flop: samples once per clock, no glitch', -0.03, -0.35, C('green'));
ttl(f, 'Q11.1  PAL-style sum of products (majority of A, B, C): combinational vs registered macrocell');
footer(f, m); exportFig(f, cfg, 'q11_1');
end

% =========================================================================
%  Q11.2  FPGA core rail 1.0 V into 220 uF + 1 A load: regulator soft-start 50 us vs 2 ms, inrush current
% =========================================================================
function q2(cfg)
m = newModel('q11_2_fpga_rail_inrush');
tr = [50e-6 2e-3]; nm = {'a', 'b'}; T = 4e-3;
for k = 1:2
    s = nm{k};
    add(m, ['V' s], lib('CV')); w(m, ['V' s ':R2'], 'GND:L1');
    drive(m, ['v' s], ['V' s ':R1'], [0 0; 0.5e-3 0; 0.5e-3 + tr(k) 1.0; T 1.0], 'V');
    add(m, ['Rs' s], lib('R'), 'R', '0.01'); addp(m, ['C' s], lib('C'), capP(220e-6, 0)); add(m, ['RL' s], lib('R'), 'R', '1');
    iMeas(m, ['i' s], ['V' s ':L1'], ['Rs' s ':L1']); w(m, ['Rs' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    w(m, ['Rs' s ':R1'], ['RL' s ':L1']); w(m, ['RL' s ':R1'], 'GND:L1');
    vMeas(m, ['v' s], ['C' s ':L1'], 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '1e-6');
o = sim(m); ia = sig(o, 'ia'); ib = sig(o, 'ib'); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fprintf('inrush peak: 50 us ramp %.2f A, 2 ms ramp %.2f A (steady 1.0 A)\n', max(ia.y), max(ib.y));
[f, ax] = newFig(2, [1.0 1.3]);
ms = 1e3;
plot(ax(1), va.t*ms, va.y, 'Color', C('red')); plot(ax(1), vb.t*ms, vb.y, 'Color', C('blue'));
xlim(ax(1), [0 4]); ylim(ax(1), [-0.1 1.4]); ylabel(ax(1), 'V_{CCINT} (V)');
legend(ax(1), {'50 µs soft-start', '2 ms soft-start'}, 'Location', 'southeast', 'Box', 'off');
plot(ax(2), ia.t*ms, ia.y, 'Color', C('red')); plot(ax(2), ib.t*ms, ib.y, 'Color', C('blue'));
xlim(ax(2), [0 4]); ylim(ax(2), [-0.3 6]); ylabel(ax(2), 'regulator current (A)'); xlabel(ax(2), 'time (ms)');
mark(ax(2), ia.t(find(ia.y == max(ia.y), 1))*ms, max(ia.y), sprintf('%.1f A inrush = C dV/dt + load', max(ia.y)), 0.04, -0.05, C('red'));
mark(ax(2), 1.5, interp1(ib.t, ib.y, 1.5e-3), sprintf('%.2f A: the regulator never exceeds its rating', max(ib.y)), 0.03, 0.25, C('blue'));
ttl(f, 'Q11.2  FPGA core rail (1.0 V, 220 µF bulk, 1 A load): fast vs slow regulator soft-start');
footer(f, m); exportFig(f, cfg, 'q11_2');
end

% =========================================================================
%  Q11.3  FPGA 1.0 V core PDN: 0 -> 2 A load step in 5 ns; bulk only vs bulk + 10 x 1 uF MLCC
% =========================================================================
function q3(cfg)
m = newModel('q11_3_fpga_pdn_droop');
T = 6e-6; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['V' s], lib('V'), 'v0', '1.0'); w(m, ['V' s ':R1'], 'GND:L1');
    add(m, ['Rv' s], lib('R'), 'R', '0.002');
    add(m, ['Lv' s], lib('L'), 'l', '50e-9', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
    w(m, ['V' s ':L1'], ['Rv' s ':L1']); w(m, ['Rv' s ':R1'], ['Lv' s ':L1']);
    nd = ['Lv' s ':R1'];
    % bulk: 470 uF, 10 mOhm ESR, 3 nH ESL
    add(m, ['Rb' s], lib('R'), 'R', '0.01'); add(m, ['Lb' s], lib('L'), 'l', '3e-9', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
    addp(m, ['Cb' s], lib('C'), capP(470e-6, 1.0));
    w(m, nd, ['Rb' s ':L1']); w(m, ['Rb' s ':R1'], ['Lb' s ':L1']); w(m, ['Lb' s ':R1'], ['Cb' s ':L1']); w(m, ['Cb' s ':R1'], 'GND:L1');
    % plane / via spreading inductance to the die
    add(m, ['Lp' s], lib('L'), 'l', '0.1e-9', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
    add(m, ['Rp' s], lib('R'), 'R', '0.0005'); w(m, nd, ['Rp' s ':L1']); w(m, ['Rp' s ':R1'], ['Lp' s ':L1']);
    die = ['Lp' s ':R1'];
    addp(m, ['Cd' s], lib('C'), capP(200e-9, 1.0)); w(m, die, ['Cd' s ':L1']); w(m, ['Cd' s ':R1'], 'GND:L1');
    if k == 2
        % 10 x 1 uF MLCC near the FPGA: total 10 uF, 0.5 mOhm, 0.05 nH
        add(m, 'Rm', lib('R'), 'R', '0.00017'); add(m, 'Lm', lib('L'), 'l', '0.017e-9', 'l_unit', 'H', 'i_L_specify', 'on', 'i_L_priority', 'High', 'i_L', '0');
        addp(m, 'Cm', lib('C'), capP(30e-6, 1.0));
        w(m, die, 'Rm:L1'); w(m, 'Rm:R1', 'Lm:L1'); w(m, 'Lm:R1', 'Cm:L1'); w(m, 'Cm:R1', 'GND:L1');
    end
    add(m, ['Il' s], lib('CI')); w(m, ['Il' s ':L1'], 'GND:L1'); w(m, ['Il' s ':R2'], die);
    if k == 1, drive(m, 'il', ['Il' s ':R1'], [0 0; 1e-6 0; 1e-6 + 5e-9 2; T 2], 'A'); else, w(m, 'S2PS_il:R1', ['Il' s ':R1']); end
    vMeas(m, ['v' s], die, 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '5e-10');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
da = 1 - min(va.y(va.t > 0.9e-6)); db = 1 - min(vb.y(vb.t > 0.9e-6));
fprintf('droop: bulk only %.1f mV, bulk + MLCC %.1f mV (spec 30 mV = 3 %%)\n', 1e3*da, 1e3*db);
[f, ax] = newFig(1, 1.6);
us = 1e6;
plot(ax, va.t*us, 1e3*(va.y - 1), 'Color', C('red')); plot(ax, vb.t*us, 1e3*(vb.y - 1), 'Color', C('blue'));
yline(ax, -30, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax, 4.6, -26, '-3 % limit (-30 mV)', 'FontSize', 8, 'Color', C('gray'));
xlim(ax, [0.8 6]); ylim(ax, [-160 40]); ylabel(ax, 'V_{CCINT} - 1.0 V (mV)'); xlabel(ax, 'time (µs): 0 \rightarrow 2 A core current step at 1 µs');
legend(ax, {'470 µF bulk only', 'bulk + 30 \times 1 µF MLCC at the FPGA'}, 'Location', 'southeast', 'Box', 'off');
[~, ka] = min(va.y); mark(ax, va.t(ka)*us, 1e3*(va.y(ka) - 1), sprintf('%.0f mV droop: bulk ESL and plane inductance', 1e3*da), 0.05, 0.05, C('red'));
[~, kb] = min(vb.y); mark(ax, vb.t(kb)*us, 1e3*(vb.y(kb) - 1), sprintf('%.0f mV with MLCCs', 1e3*db), 0.08, 0.15, C('blue'));
ttl(f, 'Q11.3  FPGA 1.0 V core power distribution: 2 A load step in 5 ns, with and without local MLCCs');
footer(f, m); exportFig(f, cfg, 'q11_3');
end

% =========================================================================
%  Q11.4  3.3 V board supply drops out for 2 ms (0.5 A load): 100 uF vs 2200 uF bulk; SRAM-FPGA POR at 2.7 V
% =========================================================================
function q4(cfg)
m = newModel('q11_4_brownout_reconfig');
T = 0.4; cb = [100e-6 2200e-6]; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    add(m, ['V' s], lib('V'), 'v0', '3.3'); w(m, ['V' s ':R1'], 'GND:L1');
    add(m, ['S' s], lib('SW'), 'R_closed', '0.02', 'G_open', '1e-9');
    add(m, ['D' s], lib('D'), 'Vf', '0.01', 'Ron', '0.01', 'Goff', '1e-9');
    addp(m, ['C' s], lib('C'), capP(cb(k), 3.3)); add(m, ['RL' s], lib('R'), 'R', '6.6');
    w(m, ['V' s ':L1'], ['S' s ':L1']); w(m, ['S' s ':R2'], ['D' s ':L1']); w(m, ['D' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    w(m, ['C' s ':L1'], ['RL' s ':L1']); w(m, ['RL' s ':R1'], 'GND:L1');
    if k == 1, drive(m, 'sw', ['S' s ':R1'], [0 1; 0.05 1; 0.05 + 1e-6 0; 0.052 0; 0.052 + 1e-6 1; T 1], '1'); else, w(m, 'S2PS_sw:R1', ['S' s ':R1']); end
    vMeas(m, ['v' s], ['C' s ':L1'], 'GND:L1');
end
setSimNA(m, 0.08, 'MaxStep', '2e-6');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
mina = min(va.y); minb = min(vb.y); por = 2.7; tcfg = 0.15;
fprintf('rail minimum during 2 ms dropout: 100 uF %.2f V, 2200 uF %.2f V (POR 2.7 V); reconfig %.0f ms\n', mina, minb, 1e3*tcfg);
% DONE pin: low from the moment the rail falls below POR until the configuration time has elapsed after recovery
t = linspace(0, T, 40001)'; done = {ones(size(t)), ones(size(t))}; vv = {va, vb};
for k = 1:2
    s = vv{k}; y = interp1(s.t, s.y, t, 'linear', s.y(end)); lo = find(y < por);
    if ~isempty(lo), t1 = t(lo(1)); t2 = t(lo(end)); done{k}(t >= t1 & t < t2 + tcfg) = 0; end
end
[f, ax] = newFig(2, [1.3 0.9]);
ms = 1e3;
plot(ax(1), va.t*ms, va.y, 'Color', C('red')); plot(ax(1), vb.t*ms, vb.y, 'Color', C('blue'));
yline(ax(1), por, '--', 'Color', C('gray'), 'HandleVisibility', 'off'); text(ax(1), 63, por - 0.18, 'FPGA POR 2.7 V', 'FontSize', 8, 'Color', C('gray'));
xlim(ax(1), [45 80]); ylim(ax(1), [-0.2 4.2]); ylabel(ax(1), '3.3 V rail (V)');
legend(ax(1), {'100 µF bulk', '2200 µF bulk'}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 52, mina, sprintf('100 µF: falls to %.2f V, the FPGA loses its configuration', mina), 0.04, 0.1, C('red'));
mark(ax(1), 52, minb, sprintf('2200 µF: %.2f V, rides through', minb), 0.05, -0.15, C('blue'));
plot(ax(2), t*ms, 3.3*done{1}, 'Color', C('red')); plot(ax(2), t*ms, 3.3*done{2} + 0.08, '--', 'Color', C('blue'));
xlim(ax(2), [0 400]); ylim(ax(2), [-0.4 4.4]); ylabel(ax(2), 'DONE pin'); xlabel(ax(2), 'time (ms): 2 ms supply dropout at 50 ms');
text(ax(2), 75, 1.6, sprintf('100 µF: DONE low, reconfiguring for %.0f ms', 1e3*tcfg), 'FontSize', 8, 'Color', C('red'));
ttl(f, 'Q11.4  A 2 ms supply dropout on an SRAM-based FPGA board: bulk capacitance vs reconfiguration');
footer(f, m); exportFig(f, cfg, 'q11_4');
end

% =========================================================================
%  Q11.5  FPGA I/O during configuration (weak 30 k pull-up) driving a power MOSFET gate (12 V, 6 ohm heater)
% =========================================================================
function q5(cfg)
m = newModel('q11_5_io_during_config');
T = 0.3; nm = {'a', 'b'};
add(m, 'V12', lib('V'), 'v0', '12'); w(m, 'V12:R1', 'GND:L1');
add(m, 'V33', lib('V'), 'v0', '3.3'); w(m, 'V33:R1', 'GND:L1');
fet = {'Rds', '0.03', 'Id', '5', 'Vgs', '4.5', 'Vth', '1.5', 'C_iss', '2000', 'C_rss', '200'};
for k = 1:2
    s = nm{k};
    add(m, ['Rpu' s], lib('R'), 'R', '30e3'); add(m, ['Spu' s], lib('SW'), 'R_closed', '1', 'G_open', '1e-12');
    add(m, ['Rlo' s], lib('R'), 'R', '25'); add(m, ['Slo' s], lib('SW'), 'R_closed', '1', 'G_open', '1e-12');
    w(m, 'V33:L1', ['Spu' s ':L1']); w(m, ['Spu' s ':R2'], ['Rpu' s ':L1']);
    pin = ['Rpu' s ':R1'];
    w(m, pin, ['Rlo' s ':L1']); w(m, ['Rlo' s ':R1'], ['Slo' s ':L1']); w(m, ['Slo' s ':R2'], 'GND:L1');
    add(m, ['Rg' s], lib('R'), 'R', '100'); add(m, ['Q' s], elib('NMOS'), fet{:});
    w(m, pin, ['Rg' s ':L1']); w(m, ['Rg' s ':R1'], ['Q' s ':L1']); w(m, ['Q' s ':R2'], 'GND:L1');
    add(m, ['RH' s], lib('R'), 'R', '6'); iMeas(m, ['i' s], 'V12:L1', ['RH' s ':L1']); w(m, ['RH' s ':R1'], ['Q' s ':R1']);
    if k == 2, add(m, 'Rpd', lib('R'), 'R', '1e3'); w(m, pin, 'Rpd:L1'); w(m, 'Rpd:R1', 'GND:L1'); end
    if k == 1
        drive(m, 'pu', ['Spu' s ':R1'], [0 0; 0.01 0; 0.01 + 1e-6 1; 0.21 1; 0.21 + 1e-6 0; T 0], '1');
        drive(m, 'lo', ['Slo' s ':R1'], [0 0; 0.21 0; 0.21 + 1e-6 1; T 1], '1');
    else
        w(m, 'S2PS_pu:R1', ['Spu' s ':R1']); w(m, 'S2PS_lo:R1', ['Slo' s ':R1']);
    end
    vMeas(m, ['g' s], pin, 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '1e-4');
o = sim(m); ga = sig(o, 'ga'); gb = sig(o, 'gb'); ia = sig(o, 'ia'); ib = sig(o, 'ib');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
at = @(s, tt) interp1(s.t, s.y, tt);
fprintf('during configuration: pin %.2f V, heater %.2f A (%.1f W); with 1k pull-down: pin %.3f V, heater %.4f A\n', at(ga, 0.1), at(ia, 0.1), 12*at(ia, 0.1), at(gb, 0.1), at(ib, 0.1));
[f, ax] = newFig(2, [1.1 1.1]);
ms = 1e3;
patch(ax(1), [10 210 210 10], [-0.3 -0.3 4.4 4.4], [0.94 0.94 0.94], 'EdgeColor', 'none', 'HandleVisibility', 'off');
plot(ax(1), ga.t*ms, ga.y, 'Color', C('red')); plot(ax(1), gb.t*ms, gb.y, 'Color', C('blue'));
text(ax(1), 60, 4.0, 'FPGA configuring: I/O = weak pull-up', 'FontSize', 8, 'Color', C('gray'));
xlim(ax(1), [0 300]); ylim(ax(1), [-0.3 4.4]); ylabel(ax(1), 'FPGA pin = gate (V)');
legend(ax(1), {'no external pull-down', '1 k\Omega pull-down'}, 'Location', 'east', 'Box', 'off');
plot(ax(2), ia.t*ms, ia.y, 'Color', C('red')); plot(ax(2), ib.t*ms, ib.y, 'Color', C('blue'));
xlim(ax(2), [0 300]); ylim(ax(2), [-0.2 2.6]); ylabel(ax(2), 'heater current (A)'); xlabel(ax(2), 'time (ms): logic drives LOW after configuration at 210 ms');
mark(ax(2), 100, at(ia, 0.1), sprintf('heater ON for 200 ms at power-up: %.2f A', at(ia, 0.1)), 0.04, -0.2, C('red'));
mark(ax(2), 150, at(ib, 0.15), 'with 1 k\Omega pull-down: stays off', 0.04, 0.2, C('blue'));
ttl(f, 'Q11.5  An FPGA pin during configuration (weak pull-up) drives a MOSFET: the load turns on');
footer(f, m); exportFig(f, cfg, 'q11_5');
end

% =========================================================================
%  Q11.6  4-bit LFSR from D flip-flops with XNOR feedback: taps 4,3 (maximal) vs 4,2
% =========================================================================
function q6(cfg)
m = newModel('q11_6_lfsr_period');
Tc = 100e-9; T = 34*Tc; tc = (Tc/2:Tc/2:T)';
ck = lsrc(m, 'clk', [0 0; tc 3.3*mod((1:numel(tc))', 2)], 0.5e-9);
ffp = [lgp(5) {'edgeTrigger', 'ee.enum.ic.edgeTrigger.rising', 'tSetup', '3', 'tHold', '1'}];
taps = {[4 3], [4 2]}; nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    for j = 1:4, addp(m, sprintf('F%d%s', j, s), elib('DFF'), ffp); w(m, ck, sprintf('F%d%s:L2', j, s)); end
    for j = 2:4, lg(m, sprintf('B%d%s', j, s), 'BUF', 2); w(m, sprintf('F%d%s:R1', j - 1, s), sprintf('B%d%s:L1', j, s)); w(m, sprintf('B%d%s:R1', j, s), sprintf('F%d%s:L1', j, s)); end
    lg(m, ['X' s], 'XOR', 4); lg(m, ['N' s], 'NOT', 3);
    w(m, sprintf('F%d%s:R1', taps{k}(1), s), ['X' s ':L1']); w(m, sprintf('F%d%s:R1', taps{k}(2), s), ['X' s ':L2']);
    w(m, ['X' s ':R1'], ['N' s ':L1']); w(m, ['N' s ':R1'], sprintf('F1%s:L1', s));
    for j = 1:4, ld(m, sprintf('F%d%s:R1', j, s), sprintf('q%d%s', j, s)); end
end
setSimNA(m, T, 'MaxStep', '5e-11');
o = sim(m);
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
te = (1:33)'*Tc + 0.8*Tc; st = zeros(numel(te), 2); per = zeros(1, 2);
for k = 1:2
    for j = 1:4, st(:, k) = st(:, k) + 2^(4 - j)*(interp1(sig(o, sprintf('q%d%s', j, nm{k})).t, sig(o, sprintf('q%d%s', j, nm{k})).y, te) > 1.65); end
    p = find(st(2:end, k) == st(1, k), 1); if isempty(p), p = NaN; end; per(k) = p;
end
fprintf('raw states a: %s\n', mat2str(st(:, 1)'));
fprintf('taps 4,3 states: %s (period %d); taps 4,2 states: %s (period %d)\n', mat2str(st(1:17, 1)'), per(1), mat2str(st(1:8, 2)'), per(2));
[f, ax] = newFig(2, [1.2 1.0]);
ns = 1e9;
for j = 1:4, s = sig(o, sprintf('q%da', j)); plot(ax(1), s.t*ns/1e3, s.y + 4.5*(4 - j), 'Color', C('blue'), 'LineWidth', 1.2); end
set(ax(1), 'YTick', 1.65 + 4.5*(0:3), 'YTickLabel', {'Q4', 'Q3', 'Q2', 'Q1'}); xlim(ax(1), [0 T*1e6]); ylim(ax(1), [-0.5 19]);
ylabel(ax(1), 'taps 4,3');
stairs(ax(2), te*1e6, st(:, 1), 'Color', C('blue')); stairs(ax(2), te*1e6, st(:, 2), 'Color', C('red'));
xlim(ax(2), [0 T*1e6]); ylim(ax(2), [-1 19]); ylabel(ax(2), 'register state'); xlabel(ax(2), 'time (µs), 10 MHz clock');
legend(ax(2), {sprintf('taps 4,3: period %d = 2^4 - 1 (maximal)', per(1)), sprintf('taps 4,2: period %d', per(2))}, 'Location', 'north', 'Box', 'off', 'Orientation', 'horizontal');
ttl(f, 'Q11.6  4-bit LFSR from D flip-flops (XNOR feedback, starts from all-zeros): maximal vs bad taps');
footer(f, m); exportFig(f, cfg, 'q11_6');
end

% =========================================================================
%  Q11.7  LFSR lock-up: XOR feedback powers up in the all-zeros state and stays there; XNOR feedback runs
% =========================================================================
function q7(cfg)
m = newModel('q11_7_lfsr_lockup');
Tc = 100e-9; T = 20*Tc; tc = (Tc/2:Tc/2:T)';
ck = lsrc(m, 'clk', [0 0; tc 3.3*mod((1:numel(tc))', 2)], 0.5e-9);
ffp = [lgp(5) {'edgeTrigger', 'ee.enum.ic.edgeTrigger.rising', 'tSetup', '3', 'tHold', '1'}];
nm = {'a', 'b'};
for k = 1:2
    s = nm{k};
    for j = 1:4, addp(m, sprintf('F%d%s', j, s), elib('DFF'), ffp); w(m, ck, sprintf('F%d%s:L2', j, s)); end
    for j = 2:4, lg(m, sprintf('B%d%s', j, s), 'BUF', 2); w(m, sprintf('F%d%s:R1', j - 1, s), sprintf('B%d%s:L1', j, s)); w(m, sprintf('B%d%s:R1', j, s), sprintf('F%d%s:L1', j, s)); end
    lg(m, ['X' s], 'XOR', 4); w(m, sprintf('F4%s:R1', s), ['X' s ':L1']); w(m, sprintf('F3%s:R1', s), ['X' s ':L2']);
    if k == 1
        w(m, ['X' s ':R1'], sprintf('F1%s:L1', s));
    else
        lg(m, ['N' s], 'NOT', 3); w(m, ['X' s ':R1'], ['N' s ':L1']); w(m, ['N' s ':R1'], sprintf('F1%s:L1', s));
    end
    ld(m, sprintf('F4%s:R1', s), ['o' s]);
end
setSimNA(m, T, 'MaxStep', '2e-10');
o = sim(m); oa = sig(o, 'oa'); ob = sig(o, 'ob');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
na = numel(xings(oa, 1.65, 0)); nb = numel(xings(ob, 1.65, 0));
fprintf('serial output edges in 2 us: XOR feedback %d, XNOR feedback %d\n', na, nb);
[f, ax] = newFig(2, [1.0 1.0]);
us = 1e6;
plot(ax(1), oa.t*us, oa.y, 'Color', C('red')); xlim(ax(1), [0 2]); ylim(ax(1), [-0.4 4.4]); ylabel(ax(1), 'XOR feedback');
text(ax(1), 0.6, 2.4, sprintf('powers up 0000: 0 XOR 0 = 0 forever (%d edges)', na), 'FontSize', 8.5, 'Color', C('red'));
plot(ax(2), ob.t*us, ob.y, 'Color', C('green')); xlim(ax(2), [0 2]); ylim(ax(2), [-0.4 5.2]); ylabel(ax(2), 'XNOR feedback'); xlabel(ax(2), 'time (µs)');
text(ax(2), 0.6, 4.7, sprintf('0000 is a legal state with XNOR: the sequence starts (%d edges); 1111 is now the trap', nb), 'FontSize', 8.5, 'Color', C('green'));
ttl(f, 'Q11.7  4-bit LFSR serial output after power-up (flip-flops reset to 0): XOR vs XNOR feedback');
footer(f, m); exportFig(f, cfg, 'q11_7');
end

% =========================================================================
%  Q11.8  31-bit PRBS (taps 31, 28) at 1 MHz into an RC low-pass (10 k, 1 nF): an analog noise source
% =========================================================================
function q8(cfg)
m = newModel('q11_8_prbs_noise');
fc = 1e6; T = 20e-3; N = round(T*fc);
r = uint32(1); b = zeros(N, 1);
for k = 1:N
    nb = bitxor(bitget(r, 31), bitget(r, 28)); r = bitor(bitshift(bitand(r, uint32(2^30 - 1)), 1), uint32(nb)); b(k) = double(bitget(r, 1));
end
tt = (0:N - 1)'/fc; [t1, u1] = pwl([tt 3.3*b], 5e-9);
g = gsrc(m, 'prbs', [t1 u1], 0);
add(m, 'R1', lib('R'), 'R', '10e3'); addp(m, 'C1', lib('C'), capP(1e-9, 1.65));
w(m, g, 'R1:L1'); w(m, 'R1:R1', 'C1:L1'); w(m, 'C1:R1', 'GND:L1');
vMeas(m, 'vn', 'C1:L1', 'GND:L1');
setSimNA(m, T, 'MaxStep', '1e-7');
o = sim(m); vn = sig(o, 'vn');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
ts = (1e-3:0.25e-6:T)'; x = interp1(vn.t, vn.y, ts); x = x - mean(x);
fs = 4e6; L = 4096; nseg = floor(numel(x)/L); win = hannw(L); P = zeros(L/2 + 1, 1);
for k = 1:nseg, X = fft(x((k - 1)*L + (1:L)).*win); P = P + abs(X(1:L/2 + 1)).^2; end
P = P/nseg/(fs*sum(win.^2)); P(2:end - 1) = 2*P(2:end - 1); fr = (0:L/2)'*fs/L;
sd = std(x); k10 = find(fr >= 1e3, 1); k1 = find(fr >= 16e3, 1); k3 = find(fr >= 100e3, 1);
fprintf('noise rms %.1f mV, PSD at 1 kHz %.2f uV/rtHz, at 16 kHz %.2f, at 100 kHz %.3f; skew %.2f\n', 1e3*sd, 1e6*sqrt(P(k10)), 1e6*sqrt(P(k1)), 1e6*sqrt(P(k3)), mean(x.^3)/sd^3);
[f, ax] = newFig(2, [1.0 1.3]);
ms = 1e3;
plot(ax(1), vn.t*ms, vn.y, 'Color', C('blue'), 'LineWidth', 0.8); xlim(ax(1), [5 7]); ylim(ax(1), [0.5 2.8]); ylabel(ax(1), 'V'); xlabel(ax(1), 'time (ms)');
text(ax(1), 5.05, 2.6, sprintf('RC-filtered PRBS: %.0f mV rms around 1.65 V', 1e3*sd), 'FontSize', 8, 'Color', C('blue'));
loglog(ax(2), fr(2:end), 1e6*sqrt(P(2:end)), 'Color', C('blue')); set(ax(2), 'XScale', 'log', 'YScale', 'log');
xlim(ax(2), [200 1.5e6]); ylim(ax(2), [0.05 2e3]); ylabel(ax(2), 'noise density (µV/\surdHz)'); xlabel(ax(2), 'frequency (Hz)');
xline(ax(2), 15.9e3, ':', 'Color', C('gray')); text(ax(2), 17e3, 1e3, 'RC corner 15.9 kHz', 'FontSize', 8, 'Color', C('gray'));
text(ax(2), 300, 0.2, sprintf('flat below the RC corner (%.0f µV/\\surdHz), then -20 dB/decade; spectral null at the 1 MHz clock', 1e6*sqrt(P(k10))), 'FontSize', 8, 'Color', C('dark'));
ttl(f, 'Q11.8  31-bit pseudorandom bit stream (1 MHz) through a 10 k\Omega / 1 nF low-pass: a noise source');
footer(f, m); exportFig(f, cfg, 'q11_8');
end

% =========================================================================
%  Q11.9  10 MHz clock output (33 ohm, 20 pF): fixed frequency vs LFSR-dithered period (+/-1 %): spectrum peak
% =========================================================================
function q9(cfg)
m = newModel('q11_9_lfsr_spread_spectrum');
T = 200e-6; f0 = 10e6; nm = {'a', 'b'};
ev = cell(1, 2);
n = round(T*f0) + 50; per = ones(n, 1)/f0;
r = uint32(1234567); dith = zeros(n, 1);
for k = 1:n
    if mod(k - 1, 100) == 0
        for j = 1:7, nb = bitxor(bitget(r, 31), bitget(r, 28)); r = bitor(bitshift(bitand(r, uint32(2^30 - 1)), 1), uint32(nb)); end
        dv = double(bitand(r, uint32(127)))/127*2 - 1;
    end
    dith(k) = dv;
end
pers = {per, per.*(1 + 0.02*dith)};
for k = 1:2
    te = [0; cumsum(pers{k})]; te = te(te < T); tt = sort([te; te + pers{k}(1:numel(te))/2]); tt = tt(tt < T);
    v = 3.3*mod((0:numel(tt) - 1)', 2); ev{k} = [tt v];
end
for k = 1:2
    s = nm{k}; g = gsrc(m, ['c' s], ev{k}, 1e-9);
    add(m, ['R' s], lib('R'), 'R', '33'); addp(m, ['C' s], lib('C'), capP(20e-12, 0));
    w(m, g, ['R' s ':L1']); w(m, ['R' s ':R1'], ['C' s ':L1']); w(m, ['C' s ':R1'], 'GND:L1');
    vMeas(m, ['v' s], ['C' s ':L1'], 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '2e-10');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
fs = 2e9; tq = (5e-6:1/fs:T - 1e-9)'; Nq = numel(tq); win = hannw(Nq);
spec = @(s) 20*log10(2*abs(fft(interp1(s.t, s.y, tq).*win))/sum(win) + 1e-9);
Sa = spec(va); Sb = spec(vb); fr = (0:Nq - 1)'*fs/Nq;
band = fr > 8e6 & fr < 12e6; pa = max(Sa(band)); pb = max(Sb(band));
b3 = fr > 28e6 & fr < 32e6; p3a = max(Sa(b3)); p3b = max(Sb(b3));
fprintf('fundamental peak: fixed %.1f dBV, dithered %.1f dBV (%.1f dB lower); 3rd harmonic %.1f vs %.1f dBV\n', pa, pb, pa - pb, p3a, p3b);
[f, ax] = newFig(2, [1.1 1.2]);
plot(ax(1), fr/1e6, Sa, 'Color', C('red')); plot(ax(1), fr/1e6, Sb, 'Color', C('blue'));
xlim(ax(1), [9.5 10.5]); ylim(ax(1), [-70 10]); ylabel(ax(1), 'dBV'); xlabel(ax(1), 'frequency (MHz), around the 10 MHz fundamental');
legend(ax(1), {'fixed 10 MHz', 'LFSR-hopped \pm2 %'}, 'Location', 'northwest', 'Box', 'off');
mark(ax(1), 10, pa, sprintf('fixed: %.1f dBV in one line', pa), 0.05, -0.05, C('red'));
[~, kb] = max(Sb.*band - 200*~band); mark(ax(1), fr(kb)/1e6, pb, sprintf('spread: %.1f dBV peak (%.0f dB lower)', pb, pa - pb), 0.06, -0.35, C('blue'));
plot(ax(2), fr/1e6, Sa, 'Color', C('red')); plot(ax(2), fr/1e6, Sb, 'Color', C('blue'));
xlim(ax(2), [28.5 31.5]); ylim(ax(2), [-80 0]); ylabel(ax(2), 'dBV'); xlabel(ax(2), 'frequency (MHz), around the 3rd harmonic');
text(ax(2), 28.6, -8, sprintf('3rd harmonic: %.1f \\rightarrow %.1f dBV (the spread widens with harmonic number)', p3a, p3b), 'FontSize', 8, 'Color', C('dark'));
ttl(f, 'Q11.9  10 MHz clock, frequency hopped \pm2 % by an LFSR every 100 cycles: spread-spectrum clocking');
footer(f, m); exportFig(f, cfg, 'q11_9');
end

% =========================================================================
%  Q11.10  Coin cell (3.0 V, 15 ohm) powering a random-byte source: MCU bursts (8 mA, 50 us every 1 ms) vs CPLD (0.15 mA)
% =========================================================================
function q10(cfg)
m = newModel('q11_10_coin_cell_bursts');
T = 6e-3; nm = {'a', 'b', 'c'}; cdec = [0 100e-6 0];
for k = 1:3
    s = nm{k};
    add(m, ['V' s], lib('V'), 'v0', '3.0'); w(m, ['V' s ':R1'], 'GND:L1'); add(m, ['Ri' s], lib('R'), 'R', '15');
    nd = ['Ri' s ':R1'];
    addp(m, ['Cs' s], lib('C'), capP(max(cdec(k), 1e-9), 3.0 - 15*2e-6)); w(m, nd, ['Cs' s ':L1']); w(m, ['Cs' s ':R1'], 'GND:L1');
    add(m, ['I' s], lib('CI')); w(m, ['I' s ':L1'], 'GND:L1'); w(m, ['I' s ':R2'], nd);
    if k < 3
        ev = [0 2e-6];
        for c = 0:5, t0 = c*1e-3 + 0.2e-3; ev = [ev; t0 8e-3; t0 + 50e-6 2e-6]; end %#ok<AGROW>
        [tt, uu] = pwl([ev; T 2e-6], 1e-6);
        if k == 1, drive(m, 'imcu', ['I' s ':R1'], [tt uu], 'A'); else, w(m, 'S2PS_imcu:R1', ['I' s ':R1']); end
    else
        drive(m, 'icpld', ['I' s ':R1'], [0 0.15e-3; T 0.15e-3], 'A');
    end
    iMeas(m, ['ib' s], ['V' s ':L1'], ['Ri' s ':L1']) ;
    vMeas(m, ['v' s], nd, 'GND:L1');
end
setSimNA(m, T, 'MaxStep', '2e-6');
o = sim(m); va = sig(o, 'va'); vb = sig(o, 'vb'); vc = sig(o, 'vc'); ia = sig(o, 'iba'); ib = sig(o, 'ibb'); ic = sig(o, 'ibc');
save_system(m, fullfile(cfg.models, [m '.slx'])); close_system(m, 0);
tq = linspace(1e-3, 5e-3, 200001)';
avg = @(s) mean(interp1(s.t, s.y, tq));
fprintf('average battery current: MCU %.1f uA, CPLD %.1f uA; MCU droop no cap %.0f mV, with 100 uF %.1f mV; battery peak current with cap %.2f mA\n', ...
    1e6*avg(ia), 1e6*avg(ic), 1e3*(3.0 - min(va.y(va.t > 0.1e-3))), 1e3*(max(vb.y(vb.t > 1e-3)) - min(vb.y(vb.t > 1e-3))), 1e3*max(ib.y(ib.t > 1e-3)));
fprintf('CR2032 220 mAh life: MCU %.0f days, CPLD %.0f days\n', 0.22/avg(ia)/24, 0.22/avg(ic)/24);
[f, ax] = newFig(2, [1.2 1.0]);
ms = 1e3;
plot(ax(1), va.t*ms, va.y, 'Color', C('red')); plot(ax(1), vb.t*ms, vb.y, 'Color', C('blue')); plot(ax(1), vc.t*ms, vc.y, 'Color', C('green'));
xlim(ax(1), [0 6]); ylim(ax(1), [2.80 3.06]); ylabel(ax(1), 'supply at the load (V)');
legend(ax(1), {'MCU bursts, no capacitor', 'MCU bursts + 100 µF', 'CPLD, continuous 0.15 mA'}, 'Location', 'south', 'Box', 'off', 'Orientation', 'horizontal');
mark(ax(1), 0.22, min(va.y(va.t > 0.1e-3)), sprintf('%.0f mV dips: 8 mA \\times 15 \\Omega', 1e3*(3.0 - min(va.y(va.t > 0.1e-3)))), 0.04, 0.1, C('red'));
plot(ax(2), ia.t*ms, 1e3*ia.y, 'Color', C('red')); plot(ax(2), ib.t*ms, 1e3*ib.y, 'Color', C('blue'));
xlim(ax(2), [0 6]); ylim(ax(2), [-0.5 9.5]); ylabel(ax(2), 'battery current (mA)'); xlabel(ax(2), 'time (ms)');
text(ax(2), 1.5, 7.5, sprintf('average: MCU %.0f µA, CPLD %.0f µA; the 100 µF spreads each burst over ~1.5 ms', 1e6*avg(ia), 1e6*avg(ic)), 'FontSize', 8, 'Color', C('dark'));
ttl(f, 'Q11.10  Coin cell (3.0 V, 15 \Omega) feeding an MCU that wakes for 50 µs each ms vs a CPLD running continuously');
footer(f, m); exportFig(f, cfg, 'q11_10');
end

function wv = hannw(n)
wv = 0.5 - 0.5*cos(2*pi*(0:n - 1)'/(n - 1));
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
