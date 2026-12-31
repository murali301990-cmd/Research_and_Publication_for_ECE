function R = compare_equations(tag, runs, out)
%COMPARE_EQUATIONS  Runs a model and compares every wire, part voltage, part current and node of every module with its equations, at every solver step.
%   compare_equations('T01')      all runs of topic 1.   compare_equations('T02', 3)   only run 3
%   The functions Equations/verify_<module>.m get the inputs of their module only (signals at the inports, potentials at the ports) and start at t = 0.
%   Writes Results_and_Reports/<tag>_equations_<run>.json. The model is changed in memory only (signal logging) and is not saved.
here = fileparts(mfilename('fullpath'));  top = fileparts(fileparts(here));  addpath(here, fullfile(here, 'Equations'), fullfile(top, '02_Simulations_and_Calculations', 'Specs_and_Calcs'), fullfile(top, '02_Simulations_and_Calculations', 'Models'));
if nargin < 3, out = fullfile(fileparts(here), 'Results_and_Reports'); end
Q = jsondecode(fileread(fullfile(top, '05_Study_and_Important_Notes', '_Tool_Reference', tag, 'equations_map.json')));  if isstruct(Q), Q = num2cell(Q); end
[M, base, L] = settings(tag);  if nargin < 2 || isempty(runs), runs = 1:numel(L); end
load_system(M);  warning('off', 'all');  close_ = onCleanup(@() close_system(M, 0));
for k = 1:numel(Q)
    for b = unique([Q{k}.inports(:); Q{k}.signals(:)])'
        h = get_param([Q{k}.path '/' b{1}], 'PortHandles');  if isempty(h.Outport), continue, end
        set_param(h.Outport(1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', [Q{k}.module '__' b{1}]);
    end
end
for r = runs
    S = base;  for i = 1:2:numel(L(r).set), n = strsplit(L(r).set{i}, '.');  S.(n{1}).(n{2}) = L(r).set{i+1}; end
    in = Simulink.SimulationInput(M);  for n = fieldnames(S)', in = in.setVariable(n{1}, S.(n{1})); end
    tic;  o = sim(in.setModelParameter('SignalLogging', 'on', 'SignalLoggingName', 'logsout', 'SimscapeLogType', 'all', 'SimscapeLogName', 'parts', 'SimscapeLogLimitData', 'off', 'RelTol', '1e-7'));  assert(isempty(o.ErrorMessage), '%s', o.ErrorMessage);  ts = toc;
    h = S.SimCtrl.Ts_sim;  t = (0:floor(S.SimCtrl.T_stop/h + 1e-6) - 1)'*h;  tic
    R = struct('run', L(r).name, 'about', L(r).about, 'step_us', h*1e6, 'steps', numel(t), 'T_stop', S.SimCtrl.T_stop, 'modules', {{}});
    for k = 1:numel(Q)
        q = Q{k};  u = struct('t', t);  P = o.parts;  for w = strsplit(extractAfter(q.path, [M '/']), '/'), if ~isempty(P) && any(strcmp(fieldnames(P), w{1})), P = P.(w{1}); else, P = []; end, end
        for n = q.inports(:)', u.(n{1}) = wire(o.logsout, [q.module '__' n{1}], t); end
        for n = pairs(q.ports), u.(n{1}{1}) = part(P, n{1}{2}, t); end
        for n = pairs(q.given), u.(n{1}{1}) = part(P, n{1}{2}, t); end
        p = struct();  for n = pairs(q.mask), try p.(n{1}{1}) = value(n{1}{2}, S); catch, end, end
        y = feval(['verify_' q.module], u, p);  T = struct('name', {}, 'kind', {}, 'size', {}, 'changes', {}, 'steps_off', {}, 'diff', {}, 'at_ms', {}, 'rms_off', {});
        for n = q.signals(:)', T(end+1) = judge(n{1}, 'wire', wire(o.logsout, [q.module '__' n{1}], t), y.(n{1}), t); end %#ok<AGROW>
        for n = pairs(q.parts), T(end+1) = judge(n{1}{1}, 'part', part(P, n{1}{2}, t), y.(n{1}{1}), t); end %#ok<AGROW>
        R.modules{end+1} = struct('module', q.module, 'rows', T);
    end
    f = fopen(fullfile(out, sprintf('%s_equations_%s.json', tag, L(r).name)), 'w');  fwrite(f, jsonencode(R, 'PrettyPrint', true));  fclose(f);
    fprintf('RUN %s: %s, %d steps, model %.0f s, equations %.0f s\n', L(r).name, L(r).about, numel(t), ts, toc);
    for m = R.modules, z = m{1}.rows;  e = [z.diff]./max([z.size], 1e-12);  [w, j] = max(e);  fprintf('  %-34s %3d results, largest difference %.2g of the peak value (%s, %.3g at %.4f ms)\n', m{1}.module, numel(z), w, z(j).name, z(j).diff, z(j).at_ms); end
end
end

function T = judge(name, kind, a, b, t)                                 % a = model, b = equations
d = abs(a - b);  d(isnan(d)) = inf;  [w, j] = max(d);  s = max(abs(a));
T = struct('name', name, 'kind', kind, 'size', s, 'changes', sum(diff(a) ~= 0), 'steps_off', sum(d > 1e-6*max(s, 1e-9)), 'diff', w, 'at_ms', t(j)*1e3, 'rms_off', sqrt(mean(d.^2)));
end
function c = pairs(x),  if isempty(x), c = {}; elseif iscell(x) && ~iscell(x{1}) && size(x, 2) == 2, c = arrayfun(@(i) x(i, :), 1:size(x, 1), 'UniformOutput', false); else, c = cellfun(@(z) z(:)', x(:)', 'UniformOutput', false); end, end
function v = value(e, S),  for n = fieldnames(S)', eval([n{1} ' = S.' n{1} ';']); end,  v = eval(e); end %#ok<EVLEQ>
function y = wire(L, name, t)                                           % the last value written at or before each step
s = L.getElement(name).Values;  d = double(squeeze(s.Data));  d = d(:);  k = [diff(s.Time) > 1e-12; true];  q = s.Time(k);  d = d(k);
if isscalar(d), y = repmat(d, numel(t), 1); else, y = interp1(q, d, t + 1e-10, 'previous', 'extrap'); end
end
function y = part(P, name, t)
for w = strsplit(name, '.'), P = P.(w{1}); end,  s = P.series;  v = s.values;  y = interp1(s.time, v(:, 1), t + 1e-10, 'previous', 'extrap');
end

function [M, S, L] = settings(tag)
e = @(n) evalin('base', n);
switch tag
    case 'T01'
        evalin('base', 'init_AC_Mains_Input');  M = 'T01_AC_Mains_Input';  v = {'AcIn', 'Grid', 'Down', 'SimCtrl', 'Specs', 'Boost', 'Ctrl'};
        L = struct('name', 'A', 'about', 'start, relay, PFC on, brownout 70 V, new start, 285 V, surge 2 kV, plug pulled', 'set', {{'AcIn.t_good', 5e-3, 'Down.V_bus0', 300, 'Down.I_dm', 0.05, 'Down.I_cm', 0.01, ...
            'Grid.t_vec', [0 .070 .07001 .090 .09001 .150 .15001 .170 .17001 9], 'Grid.V_vec', [230 230 70 70 230 230 285 285 230 230], 'Grid.V_surge', 2000, 'Grid.t_surge', 0.145, 'Grid.t_plug', [0 .195 .195001 9], 'Grid.plug', [1 1 0 0], 'SimCtrl.T_stop', 0.225}});
        L(2) = struct('name', 'F', 'about', 'the fuse blows: rating and I2t of the fuse made small, empty bus', 'set', {{'AcIn.I2t_fuse', 0.2, 'AcIn.I_fuse', 5, 'Down.V_bus0', 0, 'Grid.V_vec', [265 265], 'SimCtrl.T_stop', 0.02}});
    case 'T02'
        evalin('base', 'init_AC_DC_Front_End');  M = 'T02_AC_DC_Front_End';  v = {'AcIn', 'Grid', 'Fe', 'Down', 'SimCtrl', 'Specs', 'Boost', 'Ctrl'};
        f = {'AcIn.t_good', 5e-3, 'Grid.V_vec', [230 230], 'SimCtrl.T_stop', 0.08};  bench = [f {'AcIn.t_pfc', 9, 'Down.V_bus0', 400, 'Down.load_kind', 2, 'Fe.C_in', 1e-9}];
        L = struct('name', '1', 'about', 'half wave, 100 ohm', 'set', {[bench {'Fe.mode', 1}]});
        L(2) = struct('name', '2', 'about', 'full wave with centre tap, 100 ohm', 'set', {[bench {'Fe.mode', 2}]});
        L(3) = struct('name', '3', 'about', 'diode bridge, averaged PFC and bus', 'set', {[f {'Down.V_bus0', 370}]});
        L(4) = struct('name', '4', 'about', 'thyristor bridge, 90 degrees, 100 ohm', 'set', {[bench {'Fe.mode', 4}]});
        L(5) = struct('name', '5', 'about', 'active bridge, averaged PFC and bus', 'set', {[f {'Down.V_bus0', 370, 'Fe.mode', 5}]});
        L(6) = struct('name', '6', 'about', 'diode bridge, capacitor filter C_F, constant power', 'set', {[f {'Down.load_kind', 3, 'Fe.use_CF', 1, 'Fe.V_F0', 300, 'Down.V_bus0', 400}]});
end
for n = v, S.(n{1}) = e(n{1}); end
end
