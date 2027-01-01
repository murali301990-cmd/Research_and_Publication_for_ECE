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
if any(strcmp(tag, {'T05', 'T06'})), for w = find_system(M, 'LookUnderMasks', 'all', 'BlockType', 'ToWorkspace')', set_param(w{1}, 'Commented', 'on'); end, end      % the recorders are not needed here
H = [];                                                                  % the ports of all signals
for k = 1:numel(Q)
    for b = unique([Q{k}.inports(:); Q{k}.signals(:)])'
        h = get_param([Q{k}.path '/' b{1}], 'PortHandles');  if isempty(h.Outport), continue, end
        set_param(h.Outport(1), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', [Q{k}.module '__' b{1}]);  H(end+1) = h.Outport(1); %#ok<AGROW>
    end
end
parts = 1 + (numel(H) > 260);                                            % a logged signal counts as a block, and the Home licence allows 1000 of them: many signals are logged in two equal runs
for r = runs
    S = base;  for i = 1:2:numel(L(r).set), n = strsplit(L(r).set{i}, '.');  S.(n{1}).(n{2}) = L(r).set{i+1}; end
    if isfield(S, 'Dc'), [S.SimCtrl, S.Pfc, S.Bus, S.Iso, S.Dc] = dc_steps(S.SimCtrl, S.Pfc, S.Bus, S.Iso, S.Dc); elseif isfield(S, 'Iso'), [S.SimCtrl, S.Pfc, S.Bus, S.Iso] = iso_steps(S.SimCtrl, S.Pfc, S.Bus, S.Iso); elseif isfield(S, 'Bus'), [S.SimCtrl, S.Pfc, S.Bus] = bus_steps(S.SimCtrl, S.Pfc, S.Bus); elseif isfield(S, 'Pfc'), [S.SimCtrl, S.Pfc] = pfc_steps(S.SimCtrl, S.Pfc); end      % solver step and triangles for this run
    in = Simulink.SimulationInput(M);  for n = fieldnames(S)', in = in.setVariable(n{1}, S.(n{1})); end
    if ~strcmp(get_param(M, 'SolverType'), 'Fixed-step'), in = in.setModelParameter('RelTol', '1e-7'); end
    in = in.setModelParameter('SignalLogging', 'on', 'SignalLoggingName', 'logsout', 'SimscapeLogType', 'all', 'SimscapeLogName', 'parts', 'SimscapeLogLimitData', 'off');  tic;  Z = Simulink.SimulationData.Dataset;
    for g = 1:parts
        if parts > 1, for i = 1:numel(H), if mod(i, parts) == g - 1, z = 'on'; else, z = 'off'; end, set_param(H(i), 'DataLogging', z); end, end
        o = sim(in);  assert(isempty(o.ErrorMessage), '%s', o.ErrorMessage);  for i = 1:o.logsout.numElements, Z = Z.addElement(o.logsout.getElement(i)); end
        if g < parts, in = in.setModelParameter('SimscapeLogType', 'all'); end
    end
     ts = toc;
    h = S.SimCtrl.Ts_sim;  if isfield(S, 'Dc'), h = S.Dc.Ts; elseif isfield(S, 'Iso'), h = S.Iso.Ts(S.Iso.mode); end,  t = (0:floor(S.SimCtrl.T_stop/h + 1e-6) - 1)'*h;  tic
    R = struct('run', L(r).name, 'about', L(r).about, 'step_us', h*1e6, 'steps', numel(t), 'T_stop', S.SimCtrl.T_stop, 'modules', {{}});
    for k = 1:numel(Q)
        q = Q{k};  u = struct('t', t);  P = o.parts;  for w = strsplit(extractAfter(q.path, [M '/']), '/'), if ~isempty(P) && any(strcmp(fieldnames(P), w{1})), P = P.(w{1}); else, P = []; end, end
        for n = q.inports(:)', u.(n{1}) = wire(Z, [q.module '__' n{1}], t); end
        for n = pairs(q.ports), u.(n{1}{1}) = part(P, n{1}{2}, t); end
        for n = pairs(q.given), u.(n{1}{1}) = part(P, n{1}{2}, t); end
        p = struct();  for n = pairs(q.mask), try p.(n{1}{1}) = value(n{1}{2}, S); catch, end, end
        y = feval(['verify_' q.module], u, p);  T = struct('name', {}, 'kind', {}, 'size', {}, 'changes', {}, 'steps_off', {}, 'diff', {}, 'at_ms', {}, 'rms_off', {});
        for n = q.signals(:)', T(end+1) = judge(n{1}, 'wire', wire(Z, [q.module '__' n{1}], t), y.(n{1}), t); end %#ok<AGROW>
        for n = pairs(q.parts), T(end+1) = judge(n{1}{1}, 'part', part(P, n{1}{2}, t), y.(n{1}{1}), t); end %#ok<AGROW>
        R.modules{end+1} = struct('module', q.module, 'rows', T);
    end
    f = fopen(fullfile(out, sprintf('%s_equations_%s.json', tag, L(r).name)), 'w');  fwrite(f, jsonencode(R, 'PrettyPrint', true));  fclose(f);
    fprintf('RUN %s: %s, %d steps, model %.0f s, equations %.0f s\n', L(r).name, L(r).about, numel(t), ts, toc);
    for m = R.modules, z = m{1}.rows;  e = [z.diff]./max([z.size], 1e-12 + 1e-6*any(strcmp(tag, {'T05', 'T06'})));  [w, j] = max(e);  fprintf('  %-34s %3d results, %3d of them never change in this run, largest difference %.2g of the peak value (%s, %.3g at %.4f ms)\n', m{1}.module, numel(z), sum([z.changes] == 0), w, z(j).name, z(j).diff, z(j).at_ms); end
end
end

function T = judge(name, kind, a, b, t)                                 % a = model, b = equations; a signal with several columns counts as one
d = max(abs(a - b), [], 2);  a = max(abs(a), [], 2).*sign(a(:, 1));  d(isnan(d)) = inf;  [w, j] = max(d);  s = max(abs(a));
T = struct('name', name, 'kind', kind, 'size', s, 'changes', sum(diff(a) ~= 0), 'steps_off', sum(d > 1e-6*max(s, 1e-9)), 'diff', w, 'at_ms', t(j)*1e3, 'rms_off', sqrt(mean(d.^2)));
end
function c = pairs(x),  if isempty(x), c = {}; elseif iscell(x) && ~iscell(x{1}) && size(x, 2) == 2, c = arrayfun(@(i) x(i, :), 1:size(x, 1), 'UniformOutput', false); else, c = cellfun(@(z) z(:)', x(:)', 'UniformOutput', false); end, end
function v = value(e, S),  for n = fieldnames(S)', eval([n{1} ' = S.' n{1} ';']); end,  v = eval(e); end %#ok<EVLEQ>
function y = wire(L, name, t)                                           % the last value written at or before each step
s = L.getElement(name).Values;  d = double(squeeze(s.Data));  c = numel(d)/numel(s.Time);  if c == 1, d = d(:); elseif size(d, 1) ~= numel(s.Time), d = d'; end
k = [diff(s.Time) > 1e-12; true];  q = s.Time(k);  d = d(k, :);
if isscalar(q), y = repmat(d, numel(t), 1); else, y = interp1(q, d, t + 1e-10, 'previous', 'extrap'); end
end
function y = part(P, name, t)
for w = strsplit(name, '.'), P = P.(w{1}); end,  s = P.series;  v = s.values;  y = interp1(s.time, v(:, 1), t + 1e-10, 'previous', 'extrap');
end

function [M, S, L] = settings(tag)
e = @(n) evalin('base', n);  S0 = 1000/0.96;                       % W, full load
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
    case 'T03'
        evalin('base', 'init_PFC_Stage');  M = 'T03_PFC_Stage';  v = {'AcIn', 'Grid', 'Fe', 'Pfc', 'Down', 'SimCtrl', 'Specs', 'Boost', 'Ctrl'};
        f = {'AcIn.V_on', 1, 'AcIn.V_off', 0.5, 'AcIn.t_good', 1e-4, 'AcIn.t_pfc', 1e-4, 'Down.V_bus0', 400, 'Grid.phase', pi - 2*pi*50*4e-4, 'Grid.V_vec', [91 91], 'Pfc.P_0', 1089, 'Pfc.use_ff', 0, 'Pfc.V_fix', 85, 'Pfc.t_m', 1e-3, 'SimCtrl.T_stop', 1.6e-3};      % zero crossing after 0.4 ms, then the relay closes and the PFC starts at once
        L = struct('name', '1', 'about', 'boost stage switched, started at the zero crossing; then the PWM is stuck at 1 and the current trip works', 'set', {[f {'Pfc.t_stuck', 1.4e-3, 'SimCtrl.T_stop', 2.2e-3}]});
        L(2) = struct('name', '2', 'about', 'critical conduction, 250 W; the limit of the voltage trip is lowered to 400.05 V, so it trips', 'set', {[f {'Pfc.mode', 2, 'Pfc.P_0', 250, 'Down.P_w', [0 0], 'Pfc.V_ovp', 400.05}]});
        L(3) = struct('name', '3', 'about', 'two phases with balance loop', 'set', {[f {'Pfc.mode', 3}]});
        L(4) = struct('name', '4', 'about', 'totem pole without bridge, N positive', 'set', {[f {'Pfc.mode', 4, 'Fe.mode', 0}]});
        L(6) = struct('name', '6', 'about', 'totem pole without bridge, L positive', 'set', {[f {'Pfc.mode', 4, 'Fe.mode', 0, 'Grid.phase', -2*pi*50*4e-4}]});
        L(5) = struct('name', '5', 'about', 'averaged stage: soft start at 230 V, full load, load lost, pause at 415 V, test signal on', 'set', {{'AcIn.t_good', 1e-4, 'AcIn.t_pfc', 1e-4, 'Down.V_bus0', 325, 'Grid.V_vec', [232 232], 'Pfc.mode', 5, 'SimCtrl.N_sim', 2, 'Pfc.A_p', 0.002, 'Down.P_t', [0 .04 .04001 .06 .06001 9], 'Down.P_w', S0*[0 0 1 1 0 0], 'SimCtrl.T_stop', 0.09}});
    case 'T04'
        evalin('base', 'init_High_Voltage_Bus');  M = 'T04_High_Voltage_Bus';  v = {'AcIn', 'Grid', 'Fe', 'Pfc', 'Bus', 'Down', 'SimCtrl', 'Specs', 'Boost', 'Ctrl'};
        f = {'AcIn.V_on', 1, 'AcIn.V_off', 0.5, 'AcIn.t_good', 1e-4, 'AcIn.t_pfc', 1e-4, 'Down.V_bus0', 400, 'Bus.on_0', 1, 'Bus.V_out0', 400, 'Grid.phase', pi - 2*pi*50*4e-4, 'Pfc.use_ff', 0};      % zero crossing after 0.4 ms, then the relay closes and the PFC starts
        g = {'AcIn.V_on', 10, 'AcIn.V_off', 5, 'AcIn.t_good', 1e-4, 'AcIn.t_pfc', 1e-4, 'Down.V_bus0', 400, 'Grid.V_vec', [232 232], 'Pfc.P_0', 1055, 'Pfc.use_ff', 0, 'Pfc.V_fix', 230, 'Pfc.mode', 5, 'SimCtrl.N_sim', 2};
        L = struct('name', '1', 'about', 'full load at 85 V, switched PFC stage, started at the zero crossing; converter A starts after 1 ms', 'set', {[f {'Grid.V_vec', [91 91], 'Pfc.P_0', 1089, 'Pfc.V_fix', 85, 'Bus.t_m', 1e-3, 'Down.P_tA', [0 1e-3 1.001e-3 9], 'Down.P_wA', 300*[0 0 1 1], 'SimCtrl.T_stop', 2e-3}]});
        L(2) = struct('name', '2', 'about', 'pre-charge with 0 V at the start, K2, converters on, test signal on, plug pulled after 45 ms, hold-up, active discharge; its two times are shortened to 5 ms and 10 ms', 'set', {[g {'Down.I_z', 0.05, 'Grid.t_plug', [0 .045 .04501 9], 'Grid.plug', [1 1 0 0], 'Bus.t_wait', 5e-3, 'Bus.t_dis', 1e-2, 'SimCtrl.T_stop', 0.085}]});
        L(3) = struct('name', '3', 'about', 'short circuit on the second rail: PRE_FAIL after 50 ms', 'set', {[g {'Bus.R_short', 0.1, 'SimCtrl.T_stop', 0.06}]});
        L(4) = struct('name', '4', 'about', 'converter B feeds back 500 W, trip at 430 V', 'set', {[g {'Down.V_bus0', 429.5, 'Bus.on_0', 1, 'Bus.V_out0', 429.5, 'Pfc.V_ovp', 1e3, 'Pfc.V_soft', 1e3, 'Pfc.P_0', 10, 'SimCtrl.N_sim', 200, 'Down.P_w', [0 0], 'Down.P_wA', [0 0], 'Down.P_wB', [-500 -500], 'SimCtrl.T_stop', 1e-3}]});
    case 'T05'
        evalin('base', 'init_Isolated_SMPS');  M = 'T05_Isolated_SMPS';  v = {'AcIn', 'Pfc', 'Bus', 'Iso', 'Up', 'Down', 'SimCtrl', 'Specs', 'Boost'};  I = e('Iso');  uf = @(f) (I.f_max - f)/(I.f_max - I.f_min);  u = [uf(I.f_nom) I.D_2 I.D_3 I.D_4 I.D_5];
        f = @(k, T) {'Iso.mode', k, 'Down.V_bus0', 400, 'Bus.V_out0', 400, 'Bus.on_0', 1, 'Bus.V_set', -1, 'Bus.V_off', 290, 'Up.t_ac', 5e-5, 'Up.t_pfc', 7e-5, 'Up.V_pk', 399, 'Iso.on_0', 1, 'Iso.v_0', 48.1, 'Iso.v_a0', I.V_a, 'Iso.v_cl0', I.V_clr, ...
            'Iso.u_a0', I.I_apk/I.K_opt, 'Iso.v_cr0', 200, 'Iso.u_0', u(k), 'Iso.t_m', 4e-5, 'Iso.f_tst', 2e4, 'Iso.a_tst', 0.1, 'SimCtrl.T_stop', T};                    % steady state from the first moment
        L = struct('name', '1', 'about', 'LLC converter switched: load step after 80 us, short circuit after 160 us, trip', 'set', {[f(1, 2e-4) {'Down.t_48', [0 8e-5 8.02e-5 9], 'Down.P_48', [500 500 1000 1000], 'Down.t_sc', 1.6e-4}]});
        L(2) = struct('name', '2', 'about', 'two-switch forward, full load', 'set', {f(2, 1.5e-4)});
        L(3) = struct('name', '3', 'about', 'half bridge, full load', 'set', {f(3, 1.5e-4)});
        L(4) = struct('name', '4', 'about', 'full bridge, load lost after 60 us; the limit of the overvoltage trip is lowered to 48.1 V, so it trips', 'set', {[f(4, 1.5e-4) {'Iso.v_0', 48, 'Down.t_48', [0 6e-5 6.02e-5 9], 'Down.P_48', [1000 1000 0 0], 'Iso.V_ovp', 48.1, 'Iso.a_tst', 0}]});
        L(5) = struct('name', '5', 'about', 'phase-shifted bridge, full load, short circuit after 120 us, trip', 'set', {[f(5, 1.5e-4) {'Down.t_sc', 1.2e-4}]});
        L(6) = struct('name', '6', 'about', 'averaged stage: complete start from the mains, optocoupler with half of its transfer ratio', 'set', {{'Iso.mode', 6, 'Iso.fb', 2, 'Iso.k_ctr', 0.5, 'Iso.k_res', 2, 'Iso.t_m', 0.25, 'SimCtrl.T_stop', 0.34}});
    case 'T06'
        evalin('base', 'init_DC_DC_Conversion');  M = 'T06_DC_DC_Conversion';  v = {'Pfc', 'Bus', 'Iso', 'Dc', 'Up', 'Down', 'SimCtrl', 'DCDC'};  D = e('Dc');
        f = @(V, I, T) warm(D, V, I, T);                                   % steady state of the bench stage from the first moment
        L = struct('name', '1', 'about', 'buck region in current mode, 24 V: load step after 60 us, test signal on, pack charged', 'set', {[f(24, 10, 3e-4) {'Down.t_bb', [0 6e-5 6.1e-5 9], 'Down.I_bb', [10 10 20 20], 'Dc.a_tst', 0.05, 'Dc.f_tst', 1e4, 'Dc.i_B0', 3, 'Dc.t_m', 1e-4}]});
        L(2) = struct('name', '2', 'about', 'boost region in current mode, 60 V: the mains fails after 40 us, the pack takes the bus, the mains comes back after 320 us; other loads rise', 'set', {[f(60, 10, 4e-4) {'Dc.i_B0', 3.5, 'Up.t_off', 4e-5, 'Up.t_on', 3.2e-4, 'Dc.t_m', 1e-4, 'Dc.V_ups', 47.4, 'Up.t_P', [0 1e-4 1.01e-4 9], 'Up.P_oth', [150 150 250 250]}]});
        L(3) = struct('name', '3', 'about', 'voltage mode, set point from 44 V upwards, from the buck region into the region where both legs switch; the limit of the voltage trip is lowered to 48.5 V, so it trips; then another topic trips too', 'set', {[f(44, 2, 6e-4) {'Dc.ctrl', 1, 'Dc.t_set', [0 3e-5 3.3e-4 9], 'Dc.V_set', [44 44 54 54], 'Dc.V_bbov', 48.5, 'Dc.t_m', 1e-4, 'Up.t_ext', 5.8e-4, 'Down.soc_0', 0.03, 'Dc.v_pk0', 44.8, 'Dc.m_b0', 44.8/D.V_i}]});
        L(4) = struct('name', '4', 'about', 'fixed ratio with a sine and a step, unequal phases, body diodes only; short circuit after 160 us; the limit of the current trip is lowered to 15 A, so it trips through phase 2', 'set', {[f(30, 10, 2.6e-4) {'Dc.ctrl', 3, 'Dc.a_m', 0.05, 'Dc.f_m', 1e4, 'Dc.m_s', 0.5, 'Dc.t_s', 1e-4, 'Dc.k_mis', 0.97, 'Dc.sync', 0, 'Dc.I_trip', 15, 'Down.t_sb', 1.6e-4, 'Dc.en_bat', 0}]});
        L(5) = struct('name', '5', 'about', 'cold start with a fast ramp, classical buck-boost; the pack is charged until it is full, with a limit of 2 A and a timer of 31 us, then charging starts again', 'set', {{'Dc.bb', 2, 'Dc.ctrl', 1, 'Dc.S_ref', 5e4, 'Down.I_bb', [2 2], 'Down.t_bb', [0 9], 'Down.soc_0', 0.985, 'Dc.v_pk0', 55.44, 'Dc.m_b0', 55.44/D.V_i, 'Dc.i_B0', 4, 'Dc.x_cv0', 3, 'Dc.V_cv', 55.6, 'Dc.V_re', 55.63, 'Dc.I_end', 2, 'Dc.t_full', 3.1e-5, 'Dc.V_pklo', 55.6, 'Down.k_fast', 2e5, 'SimCtrl.T_stop', 6e-4}});
        L(6) = struct('name', '6', 'about', 'current mode, set point from 47 V to 53 V, the slope compensation changes from leg A to leg B; the pack switch opens while charging, the pack side climbs to its limit, here 53.6 V, the fault stops both converters; the mains fails, PG ends', 'set', {[f(47, 6, 6e-4) {'Dc.t_set', [0 2e-5 2.2e-4 9], 'Dc.V_set', [47 47 53 53], 'Dc.i_B0', 4.4, 'Down.t_cut', 3.4e-4, 'Dc.V_pkov', 53.6, 'Dc.V_cv', 58, 'Up.t_off', 2e-4, 'Dc.V_ups', 40, 'Iso.V_pg', 47.5, 'Iso.V_pgoff', 46.8}]});
        L(7) = struct('name', '7', 'about', 'the mains fails at 600 W, the pack must deliver more than its limit, here 6 A, trip', 'set', {[f(60, 10, 3e-4) {'Dc.i_B0', 2, 'Up.t_off', 1e-5, 'Dc.I_btr', 6, 'Dc.V_ups', 47.6}]});
        L(8) = struct('name', '8', 'about', 'like run 4, but phase 1 carries more; short circuit after 60 us, trip through phase 1', 'set', {[f(30, 10, 1.3e-4) {'Dc.ctrl', 3, 'Dc.k_mis', 1.03, 'Dc.sync', 0, 'Dc.I_trip', 15, 'Down.t_sb', 6e-5, 'Dc.en_bat', 0}]});
end
for n = v, S.(n{1}) = e(n{1}); end
end

function q = warm(D, V, I, T)                                           % topic 6: start values close to the steady state
p = dc_point(D, V, I);  d = p.dA;
q = {'SimCtrl.T_stop', T, 'Dc.v_o0', V, 'Dc.r_0', D.V_omax, 'Dc.t_set', [0 9], 'Dc.V_set', [V V], 'Down.t_bb', [0 9], 'Down.I_bb', [I I], 'Dc.i_L0', p.I_L*[1 1], 'Dc.x_0', p.I_L + p.dI/2, 'Dc.x_0v', 0, 'Dc.m_0', p.m};
end
