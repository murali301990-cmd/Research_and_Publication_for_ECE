function fails = HBPS_S1_check_model(cases, change)
%HBPS_S1_CHECK_MODEL  Runs the four cases of the PFC power stage and compares them with the hand calculation.
%   HBPS_S1_check_model                    all cases, writes model_results.json and traces/
%   HBPS_S1_check_model(1, {'N_pfc','40'}) one case with a planted mistake in the mask; writes nothing, returns the failed checks
%   Hand values: ../../Python/S1_1_hand.json (section1_power_stage.py), without switching and core loss, as in the model.
here = fileparts(mfilename('fullpath'));  addpath(here);  if nargin < 1, cases = 1:4; end;  if nargin < 2, change = {}; end
H = jsondecode(fileread(fullfile(here, '..', '..', 'Python', 'S1_1_hand.json')));
mdl = 'HBPS_S1_PFC';  load_system(fullfile(here, [mdl '.slx']));  b = [mdl '/PFC_Power_Stage'];
for k = 1:2:numel(change), set_param(b, change{k}, change{k+1}); end
keep = isempty(change) && numel(cases) == 4;  if keep && ~isfolder(fullfile(here, 'traces')), mkdir(fullfile(here, 'traces')); end
R = {};  num = struct;  tr = fullfile(here, 'traces');  Ts = 1/65000;

%% 1 and 2: steady state at 85 V and 230 V, full load, second mains cycle
for c = intersect(cases, 1:2)
    V = [85 230];  V = V(c);  h = H.cond.(sprintf('x%d', V));  tag = sprintf('%d V: ', V);
    q = go(mdl, b, 1, V, 1, 0.04);  w = q.t >= 0.02;  n = steady(q, w);
    R = cmp(R, [tag 'mains current'], n.Irms, h.Irms, 'A RMS', 0.02*h.Irms);
    R = cmp(R, [tag 'input power'], n.Pin, h.Pin, 'W', 0.01*h.Pin);
    R = cmp(R, [tag 'conduction losses'], n.loss, h.loss, 'W', 2.5);
    R = cmp(R, [tag 'choke ripple at the mains peak'], n.dI, h.dIpk, 'A', 0.05*h.dIpk);
    R = cmp(R, [tag 'highest choke current'], n.iLmax, h.iLmax, 'A', 0.05*h.iLmax);
    R = cmp(R, [tag 'MOSFET current'], n.IQ, h.IQ, 'A RMS', 0.03*h.IQ);
    R = cmp(R, [tag 'boost diode current'], n.ID, h.ID, 'A RMS', 0.03*h.ID);
    R = cmp(R, [tag 'bus capacitor current'], n.IC, hypot(h.Icap_lf, h.Icap_hf), 'A RMS', 0.04*hypot(h.Icap_lf, h.Icap_hf));
    R = cmp(R, [tag 'bus ripple, 100 Hz'], n.ripple, H.ripple100, 'V p-p', 0.5);
    R(end+1, :) = {string([tag 'power factor (above 0.99)']), n.PF, 0.99, "-", NaN, n.PF > 0.99}; %#ok<AGROW>
    R(end+1, :) = {string([tag 'THD of the mains current (below 5 %)']), n.THD, 5, "%", NaN, n.THD < 5}; %#ok<AGROW>
    if c == 1, R = cmp(R, '85 V: 65 kHz ripple reduced by the filter', n.att65, H.att65, 'times', 0.1*H.att65); end
    num.(sprintf('v%d', V)) = n;
    if keep
        save_cycles(q, w, Ts, fullfile(tr, sprintf('line_%dV.csv', V)));
        k0 = round(0.025/Ts);  save_raw(q, (k0 - 1.5)*Ts, (k0 + 1.5)*Ts, fullfile(tr, sprintf('switching_%dV.csv', V)));
    end
end
%% 3 The load drops to zero at 230 V
if any(cases == 3)
    te = 0.022;  q = go(mdl, b, 2, 230, te, 0.042);  kt = find(q.trip > 0.5, 1);  n = struct('tripped', ~isempty(kt));
    R(end+1, :) = {"Load drop: the 430 V trip acts", double(n.tripped), 1, "-", NaN, n.tripped};
    if n.tripped
        kx = find(q.t > te & q.V400 >= 430, 1);  n.t_430 = 1e3*(q.t(kx) - te);  n.delay = 1e6*(q.t(kt) - q.t(kx));  n.Vmax = max(q.V400);  n.iL_trip = q.i_L(kt);
        R = cmp(R, 'Load drop: trip delay after 430 V', n.delay, 0.5, 'us', 0.05);
        dV = 0.5*interp1(H.curve.i, H.curve.L, n.iL_trip)*1e-6*n.iL_trip^2/(820e-6*430);  n.dV_hand = dV;  n.i_end = max(q.i_L(q.t > q.t(kt) + 1e-3));
        R(end+1, :) = {"Load drop: highest bus voltage (below 450 V)", n.Vmax, 450, "V", NaN, n.Vmax < 450};
    end
    num.drop = n;  if keep, save_cycles(q, q.t > 0.015, Ts, fullfile(tr, 'load_drop.csv')); end
end
%% 4 The gate stays on from the mains peak at 230 V
if any(cases == 4)
    te = 0.025;  q = go(mdl, b, 3, 230, te, 0.027);  kx = find(q.t > te & q.i_L >= 26, 1);  kt = find(q.trip > 0.5, 1);
    n = struct('tripped', ~isempty(kt) && ~isempty(kx));
    if n.tripped
        n.delay = 1e6*(q.t(kt) - q.t(kx));  n.t_26 = 1e6*(q.t(kx) - te);  n.imax = max(q.i_L);  n.v_at = interp1(q.t, q.v_rect, q.t(kx));
        v = @(i) q.t(find(q.t > te & q.i_L >= i, 1));  k = q.t >= v(24.5) & q.t <= v(25.5);  f = polyfit(q.t(k), q.i_L(k), 1);
        n.L25 = 1e6*(mean(q.v_rect(k)) - 25*(H.R1 + 0.0702))/f(1);  n.vrect_max = max(q.v_rect(q.t > te));  n.vrect_min = min(q.v_rect(q.t > te & q.t < q.t(kt)));  n.Vmax = max(q.V400);  n.vds_max = max(q.v_DS);
        R = cmp(R, 'Gate stuck on: trip delay after 26 A', n.delay, 0.5, 'us', 0.05);
        R = cmp(R, 'Gate stuck on: current above 26 A at the trip', n.imax - 26, 0.5e-6*n.v_at/(H.L_trip), 'A', 0.05);
        R = cmp(R, 'Gate stuck on: choke inductance at 25 A', n.L25, interp1(H.curve.i, H.curve.L, 25), 'uH', 7);
        R(end+1, :) = {"Gate stuck on: voltage behind the bridge (below 600 V)", n.vrect_max, 600, "V", NaN, n.vrect_max < 600};
        if keep, save_raw(q, te - 3e-5, te + 3.5e-4, fullfile(tr, 'gate_stuck.csv')); end
    else, R(end+1, :) = {"Gate stuck on: the 26 A trip acts", 0, 1, "-", NaN, false}; end
    num.stuck = n;
end
close_system(mdl, 0);
T = cell2table(R, 'VariableNames', {'Quantity', 'Simscape', 'Hand', 'Unit', 'Allowed', 'Pass'});  disp(T);
fprintf('%d of %d checks passed\n', sum(T.Pass), height(T));  fails = T.Quantity(~T.Pass);
if keep
    num.compare = table2struct(T);  num.all_ok = all(T.Pass);
    fid = fopen(fullfile(here, 'model_results.json'), 'w');  fwrite(fid, jsonencode(num, 'PrettyPrint', true));  fclose(fid);
end
end

function q = go(mdl, b, scenario, Vac, te, stop)
o = Simulink.Mask.get(b).getParameter('scenario').TypeOptions;
set_param(b, 'scenario', o{scenario}, 'Vac', num2str(Vac), 't_event', num2str(te, 9));  tic;  s = sim(mdl, 'StopTime', num2str(stop));
fprintf('%-20s %3d V %6.1f s\n', o{scenario}, Vac, toc);
if ~isa(s.hb, 'timeseries'), e = s.SimulationMetadata.ExecutionInfo;  error('HBPS:noResult', 'No result from the model (%s). %s', e.StopEvent, s.ErrorMessage); end
t = s.hb.Time;  d = squeeze(s.hb.Data);  if size(d, 1) ~= numel(t), d = d.'; end
[t, i] = unique(t, 'last');  d = d(i, :);  q.t = t;
n = {'v_ac', 'i_ac', 'v_rect', 'i_L', 'V400', 'i_D', 'v_DS', 'i_C', 'trip', 'd', 'P_cmd', 'gate'};
for k = 1:numel(n), q.(n{k}) = d(:, k); end
end
function n = steady(q, w)
% One mains cycle, trapezoidal integration over the solver steps
t = q.t(w);  T = t(end) - t(1);  av = @(x) trapz(t, x)/T;  g = @(f) q.(f)(w);  iq = g('i_L') - g('i_D');
n.Irms = sqrt(av(g('i_ac').^2));  n.Pin = av(g('v_ac').*g('i_ac'));  n.Pout = av(g('V400').*(g('i_D') - g('i_C')));
vC = g('V400') - 0.026*g('i_C');  n.drift = vC(end) - vC(1);  n.P_store = 0.5*820e-6*(vC(end)^2 - vC(1)^2)/T;   % the bus is not perfectly settled
n.loss = n.Pin - n.Pout - n.P_store;
n.IQ = sqrt(av(iq.^2));  n.ID = sqrt(av(g('i_D').^2));  n.IC = sqrt(av(g('i_C').^2) - av(g('i_C'))^2);  n.iLmax = max(g('i_L'));
n.PF = n.Pin/n.Irms/sqrt(av(g('v_ac').^2));  n.Vmean = av(g('V400'));  n.vds_max = max(g('v_DS'));
f = @(x, h) 2/T*abs(trapz(t, x.*exp(-2i*pi*50*h*t)));  I = arrayfun(@(h) f(g('i_ac'), h), 1:40);  n.THD = 100*norm(I(2:end))/I(1);  n.H3 = 100*I(3)/I(1);  n.H5 = 100*I(5)/I(1);
[~, m] = cycles(q, w, 1/65000);  n.ripple = max(m.V400) - min(m.V400);  n.V_hi = max(g('V400'));
Ts = 1/65000;  c = round(0.025/Ts);  dI = zeros(1, 20);                      % ripple: mean of 20 PWM periods around the mains peak
for k = 1:20, z = q.t >= (c + k - 10.5)*Ts & q.t < (c + k - 9.5)*Ts;  dI(k) = max(q.i_L(z)) - min(q.i_L(z)); end
n.dI = mean(dI);
z = q.t >= (c - 65)*Ts & q.t <= (c + 65)*Ts;  tz = q.t(z);  a = @(x) abs(trapz(tz, detrend_(tz, x).*exp(-2i*pi*65e3*tz)));  n.att65 = a(q.i_L(z))/a(q.i_ac(z));
end
function y = detrend_(t, x), s = (t - mean(t))/(t(end) - t(1));  y = x - polyval(polyfit(s, x, 4), s); end
function [t0, m, lo, hi] = cycles(q, w, Ts)
% Mean, lowest and highest value in every PWM period
t = q.t;  a = ceil(min(t(w))/Ts);  z = floor(max(t(w))/Ts);  e = (a:z).'*Ts;  t0 = e(1:end-1) + Ts/2;  id = floor(t/Ts) - a + 1;  ok = id >= 1 & id <= numel(t0);
for n = {'v_ac', 'i_ac', 'v_rect', 'i_L', 'V400', 'i_D', 'd', 'P_cmd', 'trip'}
    x = q.(n{1});  c = cumtrapz(t, x);  m.(n{1}) = diff(interp1(t, c, e))/Ts;
    lo.(n{1}) = accumarray(id(ok), x(ok), [numel(t0) 1], @min);  hi.(n{1}) = accumarray(id(ok), x(ok), [numel(t0) 1], @max);
end
end
function save_cycles(q, w, Ts, f)
[t, m, lo, hi] = cycles(q, w, Ts);  T = struct2table(m);  T.i_L_lo = lo.i_L;  T.i_L_hi = hi.i_L;  T.V400_hi = hi.V400;  T.t = t;
writetable(varfun(@(x) round(x, 6, 'significant'), T(1:2:end, :)), f);  s = fileread(f);  s = strrep(s, 'Fun_', '');  h = fopen(f, 'w');  fwrite(h, s);  fclose(h);
end
function save_raw(q, t1, t2, f)
w = find(q.t >= t1 & q.t <= t2);  n = fieldnames(q);  T = table;  for k = 1:numel(n), T.(n{k}) = round(q.(n{k})(w), 8, 'significant'); end
writetable(T, f);
end
function R = cmp(R, name, a, b, u, tol), R(end+1, :) = {string(name), a, b, string(u), tol, abs(a - b) <= tol}; end
