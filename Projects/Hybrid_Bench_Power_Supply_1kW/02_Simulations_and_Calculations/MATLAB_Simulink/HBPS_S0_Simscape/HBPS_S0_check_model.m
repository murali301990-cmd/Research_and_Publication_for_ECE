%HBPS_S0_CHECK_MODEL  Runs the Simscape model and compares it with the MATLAB script and with hand values.
%   Build the model first with build_HBPS_S0_PowerPath.m. Results: the table, model_results.json and traces/.
here = fileparts(mfilename('fullpath'));  if isempty(here), here = pwd; end
addpath(here, fullfile(here, '..', 'HBPS_S0_Sequencing'));
mdl = 'HBPS_S0_PowerPath';  load_system(fullfile(here, [mdl '.slx']));  b = [mdl '/HBPS_System'];
if ~isfolder(fullfile(here, 'traces')), mkdir(fullfile(here, 'traces')); end
ref = jsondecode(fileread(fullfile(here, '..', 'HBPS_S0_Sequencing', 'results.json')));
names = Simulink.Mask.get(b).getParameter('scenario').TypeOptions;
R = {};  num = struct('n_mask', numel(Simulink.Mask.get(b).Parameters));

%% 1 Mains lost and back at full load
q = go(mdl, b, names{1}, '5.2');  save_csv(q, fullfile(here, 'traces', 'model_mains_loss.csv'), 1.4, 5.0, 2500);
save_csv(q, fullfile(here, 'traces', 'model_switch_over.csv'), 1.5165, 1.5195, 3000);
on = q.t(find(q.out > 0.5, 1));  R = cmp(R, 'Outputs switch on', on, ref.t_start, 's', 0.002);
k = find(q.t > 1.5 & q.dis > 0.5, 1);  tc = q.t(find(q.t > 1.5 & q.V48 < 46, 1));
R = cmp(R, 'Battery takes over after the mains failure', (q.t(k) - 1.5)*1e3, ref.t_loss_to_ups*1e3, 'ms', 0.3);
num.t_switch_us = (q.t(k) - tc)*1e6;
w = q.t > 0.9;  num.v48_min = min(q.V48(w));  R = cmp(R, 'Lowest 48 V bus voltage', min(q.V48(q.t > 1.5 & q.t < 2)), ref.v48_min, 'V', 0.1);
R = cmp(R, 'Highest battery current at take-over', max(q.i_pack), ref.i_pack_peak, 'A', 0.5);
kr = find(q.t > 1.6 & round(q.mode) == 3, 1);  R = cmp(R, 'Back to the grid after the mains returns', q.t(kr) - 2.5, ref.t_return, 's', 0.005);
R = cmp(R, 'Lowest 400 V bus when the load goes back', min(q.V400(q.t > 4)), ref.v400_min_return, 'V', 1.5);
R = cmp(R, 'Lowest 48 V bus when the load goes back', min(q.V48(q.t > 4)), ref.v48_min_return, 'V', 0.3);
num.outputs_never_off = all(q.out(q.t > on + 1e-3) > 0.5);
num.t_loss = q.t(k) - 1.5;  num.t_llc_stop = q.t(find(q.t > 1.5 & q.V400 < 350, 1)) - 1.5;  num.t_46 = tc - 1.5;
ks = q.t > q.t(k) & q.t < q.t(k) + 1e-3;  num.t_limit_us = 1e6*sum(diff(q.t(ks)).*(q.i_pack(find(ks, sum(ks) - 1)) > 59));
num.E_switch_rest = trapz(q.t(ks), q.v_sw(ks).*q.i_pack(ks));

% decay after the limit: straight-line fit of ln(battery current - load current)
kl = find(q.t > q.t(k) & q.i_pack > 59, 1, 'last');  kd = q.t > q.t(kl) + 5e-6 & q.t < q.t(kl) + 5e-5;  P48 = str2double(get_param(b, 'P_load'));
f = polyfit(q.t(kd) - q.t(kl), log(q.i_pack(kd) - P48./q.V48(kd)), 1);  num.tau_us = -1e6/f(1);
R = cmp(R, 'Decay after the current limit, against R x C', num.tau_us, 1e6*(str2double(get_param(b, 'R_pack_path')) + 1e-3)*str2double(get_param(b, 'C48')), 'us', 3);
q1 = q;

%% 2 The same with a full pack: hardest case for the transistor
set_param(b, 'V_pack', '58.4');  q = go(mdl, b, names{1}, '1.6');  set_param(b, 'V_pack', '52.8');
k = find(q.t > 1.5 & q.dis > 0.5, 1);  ks = find(q.t >= q.t(k) & q.t < q.t(k) + 1e-3);
num.E_switch_full = trapz(q.t(ks), q.v_sw(ks).*q.i_pack(ks));  num.P_switch_full = max(q.v_sw(ks).*q.i_pack(ks));
num.t_rise_full_ms = 1e3*(q.t(ks(find(q.i_pack(ks) > 59, 1, 'last'))) - q.t(k));  num.i_full = max(q.i_pack);

%% 3 Hardware fault of 10 us
q = go(mdl, b, names{2}, '3.5');  w = q.t > 1.5003 & q.t < 3;
num.fault_latched = all(q.flt(w) > 0.5) && ~any(q.out(w) > 0.5) && ~any(q.dis(w) > 0.5);
num.fault_restart = round(q.mode(end)) == 3 && q.out(end) > 0.5;

%% 4 No battery
q = go(mdl, b, names{3}, '1.6');  k = find(q.t > 1.5 & q.out < 0.5, 1);
R = cmp(R, 'Outputs switch off without a battery', (q.t(k) - 1.5)*1e3, ref.holdup*1e3, 'ms', 0.3);

T = cell2table(R, 'VariableNames', {'Quantity', 'Simscape', 'Script', 'Unit', 'Allowed', 'Pass'});  disp(T);  disp(num);
num.compare = table2struct(T);
ok = all(T.Pass) && num.outputs_never_off && num.fault_latched && num.fault_restart && num.t_switch_us < 10;
% numbers for the interval-by-interval explanation
q = q1;  at_ = @(x, n) interp1(q.t, q.(n), x);  ks = 1.5 + num.t_llc_stop;  ku = 1.5 + num.t_loss;
num.iv = struct('v48_before', at_(1.499, 'V48'), 'i_diode_before', at_(1.499, 'i_llc'), 'slope400', (at_(1.505, 'V400') - at_(1.51, 'V400'))/5, 'v400_at_505', at_(1.505, 'V400'), ...
    'slope48', (at_(ks + 6e-5, 'V48') - at_(ks + 2.6e-4, 'V48'))/0.2, 'slope_up', (at_(ku + 6e-5, 'V48') - at_(ku + 2e-5, 'V48'))/0.04, ...
    'v48_batt', at_(2.4, 'V48'), 'i_batt', at_(2.4, 'i_pack'), 'tau_us', num.tau_us);
fid = fopen(fullfile(here, 'model_results.json'), 'w');  fwrite(fid, jsonencode(num, 'PrettyPrint', true));  fclose(fid);
fprintf('%d of %d comparisons inside the limit, logic checks %s\n', sum(T.Pass), height(T), string(ok));
num.all_ok = ok;  fid = fopen(fullfile(here, 'model_results.json'), 'w');  fwrite(fid, jsonencode(num, 'PrettyPrint', true));  fclose(fid);
close_system(mdl, 0);

function q = go(mdl, b, name, stop)
set_param(b, 'scenario', name);  tic;  o = sim(mdl, 'StopTime', stop);  fprintf('%-50s %5.1f s\n', name, toc);
t = o.hb.Time;  d = squeeze(o.hb.Data);  if size(d, 1) ~= numel(t), d = d.'; end
[t, i] = unique(t, 'last');  d = d(i, :);
n = {'V400', 'V_LLC', 'V48', 'i_pack', 'i_llc', 'v_sw', 'mode', 'out', 'dis', 'flt', 'ac'};  q.t = t;
for k = 1:numel(n), q.(n{k}) = d(:, k); end
end
function R = cmp(R, name, a, b, u, tol), R(end+1, :) = {string(name), a, b, string(u), tol, abs(a - b) <= tol}; end
function save_csv(q, f, t1, t2, N)
w = find(q.t >= t1 & q.t <= t2);  w = w(unique(round(linspace(1, numel(w), min(N, numel(w))))));  n = fieldnames(q);  d = zeros(numel(w), numel(n));
for k = 1:numel(n), d(:, k) = q.(n{k})(w); end
writetable(array2table(round(d, 7, 'significant'), 'VariableNames', n), f);
end
