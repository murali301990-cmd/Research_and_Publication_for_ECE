function r = test_T02_AC_DC_Front_End(only)
%TEST_T02_AC_DC_FRONT_END  Runs the seven tests of topic 2 and compares each one with the hand calculation.
%   test_T02_AC_DC_Front_End        all tests, then Results_and_Reports/T02_results.json and the waveforms in Results_and_Reports/T02_waves
%   test_T02_AC_DC_Front_End('A')   one test
init_AC_DC_Front_End
M = 'T02_AC_DC_Front_End';  load_system(M);
if nargin < 1, only = 'ABCDEFG'; end
V = struct('AcIn', AcIn, 'Grid', Grid, 'Fe', Fe, 'Down', Down, 'SimCtrl', SimCtrl, 'Specs', Specs, 'Boost', Boost, 'Ctrl', Ctrl);
r = struct();  C = {};
quick = {'AcIn.t_good', 5e-3};                                         % K1 closes early, the start sequence is the subject of test G
bench = [quick {'Grid.V_vec', [230 230], 'AcIn.t_pfc', 9, 'Down.V_bus0', 400, 'Down.load_kind', 2, 'Fe.C_in', 1e-9}];       % resistor load, C_IN taken out
drop = @(v, P) (v + P/v*(AcIn.R_L + AcIn.R_N))*[1 1];                  % the voltage at the socket is v at full load

if any(only == 'A')                                                % the three uncontrolled rectifiers with a resistor
    fprintf('A  Half wave, full wave and bridge at 230 V with %g ohm\n', Down.R_test);
    n = {'half wave', 'full wave', 'bridge'};  W = table(linspace(0, .04, 3000)', 'VariableNames', {'t'});
    for m = 1:3
        o = go(M, V, bench{:}, 'Fe.mode', m, 'SimCtrl.T_stop', 0.12);  [t, v] = cyc(o.v_rect, 0.02);  a = mean_(t, v);  e = sqrt(mean_(t, v.^2));
        H = [Fe.V_hw Fe.V_hw_rms Fe.r_hw];  if m > 1, H = [Fe.V_fw Fe.V_fw_rms Fe.r_fw]; end
        C = check(C, 'A', ['average, ' n{m}], H(1), a, 2, 'V');  C = check(C, 'A', ['RMS value, ' n{m}], H(2), e, 2, 'V');  C = check(C, 'A', ['ripple factor, ' n{m}], H(3), sqrt((e/a)^2 - 1), 2, '-');
        if m == 1, vr = -min(o.v_D11.Data);  C = check(C, 'A', 'reverse voltage of D11, half wave', Fe.V_m, vr, 2, 'V');  C = check(C, 'A', 'power factor, half wave', Fe.PF_hw, o.PF.Data(end), 1, '-');  C = check(C, 'A', 'THD, half wave', Fe.THD_hw, o.THD.Data(end), 2, '%'); end
        if m == 2, vr = -min(o.v_D12.Data);  C = check(C, 'A', 'reverse voltage of D12, full wave', Fe.V_R_ct, vr, 2, 'V'); end
        if m == 3, vr = -min(o.v_D1.Data);   C = check(C, 'A', 'reverse voltage of D1, bridge', Fe.V_m, vr, 2, 'V'); end
        r.A(m) = struct('avg', a, 'rms', e, 'ripple', sqrt((e/a)^2 - 1), 'V_R', vr, 'PF', o.PF.Data(end), 'THD', o.THD.Data(end));
        g = @(s) near(s, W.t + .08);  W.v_in = g(o.v_in);  W.(sprintf('v_rect_%d', m)) = g(o.v_rect);  W.(sprintf('i_in_%d', m)) = g(o.i_in);
    end
    put('A', W);
end
if any(only == 'B')                                                % the bridge of the supply at full load
    for v = [85 265]
        P = AcIn.P_in;  if v == 265, P = 1057.4; end
        fprintf('B  Diode bridge, full load at %d V\n', v);
        o = go(M, V, quick{:}, 'Grid.V_vec', drop(v, P), 'Down.V_bus0', 400, 'SimCtrl.T_stop', 0.5);  L = loss(o);  s = sprintf('v%d', v);
        [t, i] = cyc(o.i_D1, 0.04);  Pd = mean_(t, i.*double(near(o.v_D1, t)));
        hand = Fe.P_br;  if v == 265, hand = Fe.P_br265; end
        C = check(C, 'B', sprintf('loss of the bridge at %d V', v), hand, L, 6, 'W');
        r.B.(s) = struct('loss', L, 'I_avg', mean_(t, i), 'I_rms', sqrt(mean_(t, i.^2)), 'I_pk', max(i), 'V_R', -min(o.v_D1.Data(o.v_D1.Time > .3)), 'P_D1', Pd, 'PF', o.PF.Data(end), 'THD', o.THD.Data(end), 'P_in', o.P_in.Data(end), 'v_min', min(cyc2(o.v_rect, .04)));
        if v == 85, C = check(C, 'B', 'average current of D1 at 85 V', Fe.I_D_avg, r.B.v85.I_avg, 5, 'A');  C = check(C, 'B', 'RMS current of D1 at 85 V', Fe.I_D_rms, r.B.v85.I_rms, 5, 'A');
        else, C = check(C, 'B', 'reverse voltage of D1 at 265 V', Fe.V_R, r.B.v265.V_R, 2, 'V'); end
        save_(o, sprintf('B%d', v), {'v_in', 'i_in', 'i_D1', 'v_D1', 'v_rect', 'i_rect'}, [0.46 0.5], 4000);
    end
end
if any(only == 'C')                                                % capacitor filter without PFC, 230 V, constant power
    fprintf('C  Bridge with %g uF, %.0f W, no PFC\n', 1e6*Fe.C_F, Down.P_cp);
    cap = [quick {'Grid.V_vec', [230 230], 'AcIn.t_pfc', 9, 'Down.V_bus0', 400, 'Down.load_kind', 3, 'Fe.use_CF', 1, 'Fe.V_F0', Fe.V_c}];
    stiff = {'AcIn.R_L', 1e-4, 'AcIn.R_N', 1e-4, 'AcIn.L_L', 1e-9, 'AcIn.L_N', 1e-9, 'AcIn.L_dm', 1e-8, 'AcIn.R_dm', 1e-4, 'AcIn.R_cm', 1e-4, 'AcIn.k_cm', 1 - 1e-7, 'AcIn.R_fuse', 1e-4, 'AcIn.R_K1', 1e-4, 'AcIn.C_xd', 1e-9, 'Fe.C_in', 1e-9};
    for q = {'stiff', 'real'}
        x = cap;  T = 0.4;  if strcmp(q{1}, 'stiff'), x = [cap stiff];  T = 0.16; end
        o = go(M, V, x{:}, 'SimCtrl.T_stop', T);  [t, v] = cyc(o.v_rect, 0.04);  i = near(o.i_D1, t);  on = mean_(t, double(i > 0.3))*360;  w = harm(o);
        r.C.(q{1}) = struct('dV', max(v) - min(v), 'V_max', max(v), 'V_min', min(v), 'angle', on, 'I_pk', max(i), 'I_rms', w.Irms, 'PF', w.PF, 'THD', w.THD, 'loss', loss(o));
        save_(o, ['C_' q{1}], {'v_in', 'i_in', 'v_rect', 'i_D1'}, [T-0.04 T], 4000);
        if strcmp(q{1}, 'real'), hc = w.h; end
    end
    C = check(C, 'C', 'ripple, mains without impedance', Fe.dV_F, r.C.stiff.dV, 5, 'V');  C = check(C, 'C', 'conduction angle, mains without impedance', Fe.th_c, r.C.stiff.angle, 6, 'deg');  C = check(C, 'C', 'peak current, mains without impedance', Fe.I_F_pk, r.C.stiff.I_pk, 6, 'A');
    C = rule(C, 'C', 'peak current with the real mains, smaller', r.C.stiff.I_pk, r.C.real.I_pk, r.C.real.I_pk < r.C.stiff.I_pk, 'A');
    k = 2:40;  bad = k(hc(k) > Fe.IEC);  r.C.h = hc;
    C = rule(C, 'C', 'third harmonic without PFC is above the limit', Fe.IEC(2), hc(3), hc(3) > Fe.IEC(2), 'A');  r.C.bad = bad;
end
if any(only == 'D')                                                % the same power with the PFC behind the bridge
    fprintf('D  Power factor and harmonics at 230 V with the PFC\n');
    o = go(M, V, quick{:}, 'Grid.V_vec', drop(230, 1062), 'Down.V_bus0', 400, 'SimCtrl.T_stop', 0.5);  w = harm(o);
    r.D = struct('h_pfc', w.h, 'PF', w.PF, 'THD', w.THD, 'I_rms', w.Irms, 'I_pk', w.Ipk, 'DPF', w.DPF, 'P', w.P);
    C = check(C, 'D', 'power factor read by [N4]', w.PF, o.PF.Data(end), 0.5, '-');  C = check(C, 'D', 'power factor from displacement and THD', w.DPF/sqrt(1 + (w.THD/100)^2), w.PF, 0.5, '-');
    C = rule(C, 'D', 'power factor, target of the supply', Specs.PF_min, w.PF, w.PF > Specs.PF_min, '-');
    k = 2:40;  q = max(w.h(k)./Fe.IEC);  C = rule(C, 'D', 'largest harmonic, share of its limit', 1, q, q < 1, '-');  r.D.share = q;
    save_(o, 'D', {'v_in', 'i_in', 'v_rect'}, [0.46 0.5], 4000);
end
if any(only == 'E' | only == 'R')                                  % thyristor bridge ('R' = only this part)
    fprintf('E  Thyristor bridge: six firing angles with a resistor, then the soft start\n');
    n = numel(Fe.a_set);  T0 = 0.04 + 0.06*(0:n);  at = sort([0 T0(2:end-1) T0(2:end-1)+1e-6 9]);  ad = repelem(Fe.a_set, 2);
    o = go(M, V, bench{:}, 'Fe.mode', 4, 'Fe.a_t', at, 'Fe.a_deg', ad, 'SimCtrl.T_stop', T0(end));  va = zeros(1, n);  ve = va;
    for k = 1:n
        j = o.v_rect.Time > T0(k+1) - 0.02 & o.v_rect.Time <= T0(k+1);  t = o.v_rect.Time(j);  v = o.v_rect.Data(j);  va(k) = mean_(t, v);  ve(k) = sqrt(mean_(t, v.^2));
        C = check(C, 'E', sprintf('average at %d degrees', Fe.a_set(k)), Fe.V_a(k), va(k), 4, 'V');
    end
    k = find(Fe.a_set == 90);  pf = near(o.PF, T0(k+1));  th = near(o.THD, T0(k+1));
    C = check(C, 'E', 'power factor at 90 degrees', Fe.PF_90, pf, 2, '-');  C = check(C, 'E', 'THD at 90 degrees', Fe.THD_90, th, 3, '%');
    r.E = struct('a', Fe.a_set, 'avg', va, 'rms', ve, 'PF_90', pf, 'THD_90', th);
    W = table(linspace(0, .02, 2000)', 'VariableNames', {'t'});
    for k = [3 4 5], W.v_in = near(o.v_in, W.t + T0(k+1) - .02);  W.(sprintf('v_%d', Fe.a_set(k))) = near(o.v_rect, W.t + T0(k+1) - .02);  W.(sprintf('i_%d', Fe.a_set(k))) = near(o.i_in, W.t + T0(k+1) - .02);  W.(sprintf('g_%d', Fe.a_set(k))) = near(o.g_Q11, W.t + T0(k+1) - .02);  W.(sprintf('h_%d', Fe.a_set(k))) = near(o.g_Q12, W.t + T0(k+1) - .02); end
    put('E', W);
    o = go(M, V, bench{:}, 'Fe.mode', 4, 'Fe.C_in', Fe.C_in, 'SimCtrl.T_stop', 0.08, 'SimCtrl.Ts_sim', 5e-7);  r.E.i_spike = max(abs(o.i_in.Data(o.i_in.Time > .05)));  fprintf('  with C_IN in place, 90 degrees: spike of %.0f A\n', r.E.i_spike);
end
if any(only == 'E' | only == 'S')                                  % soft start with the thyristors, part of test E ('S' = only this part)
    fprintf('E  Soft start of the bus with the firing angle, 265 V, no resistor\n');
    o = go(M, V, quick{:}, 'Grid.V_vec', [265 265], 'AcIn.t_pfc', 9, 'Fe.mode', 4, 'Fe.a_t', [0 .06 .06+Fe.t_ramp 9], 'Fe.a_deg', [Fe.a_1 Fe.a_1 Fe.a_2 Fe.a_2], 'SimCtrl.T_stop', 0.95);
    j = o.i_in.Time > .06;  i = max(abs(o.i_ac.Data(o.i_ac.Time > .06)));  i_t2 = max(abs(o.i_in.Data(j)));  C = check(C, 'E', 'soft start, highest current', Fe.I_soft, i, 15, 'A');  C = rule(C, 'E', 'soft start, below the first peak of topic 1', AcIn.I_inr, i, i < AcIn.I_inr, 'A');
    C = check(C, 'E', 'soft start, bus at the end', AcIn.V_pk_max, o.v_bus.Data(end), 3, 'V');  r.S = struct('i_pk', i, 'i_pk_in', i_t2, 'v_bus', o.v_bus.Data(end));
    save_(o, 'S', {'v_in', 'i_ac', 'i_in', 'v_bus', 'alpha'}, [0 0.95], 6000);  save_(o, 'S2', {'v_in', 'i_ac', 'i_in', 'v_bus', 'g_Q11', 'g_Q12', 'v_rect'}, [0.40 0.44], 4000);
end
if any(only == 'F')                                                % active bridge at full load
    for v = [85 265]
        P = AcIn.P_in - (v == 85)*Fe.P_save;  if v == 265, P = 1053; end
        fprintf('F  Active bridge, full load at %d V\n', v);
        o = go(M, V, quick{:}, 'Grid.V_vec', drop(v, P), 'Down.V_bus0', 400, 'Fe.mode', 5, 'SimCtrl.T_stop', 0.5);  L = loss(o);
        hand = Fe.P_ab;  if v == 265, hand = Fe.P_ab265; end
        C = check(C, 'F', sprintf('loss of the active bridge at %d V', v), hand, L, 12, 'W');
        g1 = o.g_Q21;  g2 = o.g_Q22;  both = max(double(g1.Data > 1) + double(near(g2, g1.Time) > 1));
        r.F.(sprintf('v%d', v)) = struct('loss', L, 'P_in', o.P_in.Data(end), 'PF', o.PF.Data(end), 'THD', o.THD.Data(end));
        if v == 85, C = rule(C, 'F', 'gate signals on at the same time', 1, both, both <= 1, '-');  save_(o, 'F', {'v_in', 'i_in', 'v_rect', 'g_Q21', 'g_Q22', 'v_Q21'}, [0.46 0.5], 8000); end
    end
end
if any(only == 'G')                                                % complete supply: switch-on at the crest of 265 V, topic 1 + bridge + PFC
    fprintf('G  Complete start at the crest of 265 V\n');
    o = go(M, V, 'Grid.V_vec', [265 265], 'Grid.phase', pi/2, 'SimCtrl.T_stop', 0.45);  q = jsondecode(fileread(fullfile(top_(), 'T01_results.json')));
    i1 = max(abs(o.i_ac.Data(o.i_ac.Time > 2e-4 & o.i_ac.Time < .05)));  k1 = o.K1_ON.Time(find(o.K1_ON.Data > .5, 1));
    C = check(C, 'G', 'first peak, the same as in topic 1', q.A.i_inr, i1, 3, 'A');  C = check(C, 'G', 'K1 closes, the same as in topic 1', 1e3*q.A.t_K1, 1e3*k1, 1, 'ms');  C = check(C, 'G', 'bus at the end', Specs.Vout_bus, o.v_bus.Data(end), 1.5, 'V');
    r.G = struct('i_1', i1, 't_K1', k1, 'v_bus', o.v_bus.Data(end), 'v_rect_max', max(o.v_rect.Data), 't_run', o.PFC_EN.Time(find(o.PFC_EN.Data > .5, 1)));
    save_(o, 'G', {'v_in', 'i_ac', 'v_rect', 'v_bus', 'AC_OK', 'K1_ON', 'PFC_EN'}, [0 .45], 6000);
end

r.checks = cell2struct(C, {'test', 'what', 'hand', 'model', 'tol', 'unit', 'ok'}, 2);
fprintf('%d of %d checks passed\n', sum([r.checks.ok]), numel(r.checks));
n = 'T02_results';  if numel(only) < 7, n = [n '_' only]; end
f = fopen(fullfile(top_(), [n '.json']), 'w');  fwrite(f, jsonencode(r, 'PrettyPrint', true));  fclose(f);
end

function p = top_(),  p = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports');  end
function y = near(s, t),  y = interp1(s.Time + (0:numel(s.Time)-1)'*1e-13, double(s.Data(:)), t, 'linear', 'extrap');  end
function m = mean_(t, y),  m = trapz(t, y)/(t(end) - t(1));  end
function [t, y] = cyc(s, T),  k = s.Time >= s.Time(end) - T;  t = s.Time(k);  y = double(s.Data(k));  end
function y = cyc2(s, T),  [~, y] = cyc(s, T);  end

function L = loss(o)                                                   % power into topic 2 minus power out, two mains cycles
[t, v] = cyc(o.v_in, 0.04);  L = mean_(t, v.*near(o.i_in, t) - near(o.v_rect, t).*near(o.i_rect, t));
end

function w = harm(o)                                                   % harmonics of the input current, two mains cycles, A RMS
[t, i] = cyc(o.i_in, 0.04);  v = near(o.v_in, t);  f = @(y, n) sqrt(2)*mean_(t, y.*exp(-1j*2*pi*50*n*t));
h = arrayfun(@(n) f(i, n), 1:40);  I = sqrt(mean_(t, i.^2));  P = mean_(t, v.*i);
w = struct('h', abs(h), 'Irms', I, 'Ipk', max(abs(i)), 'P', P, 'PF', P/(I*sqrt(mean_(t, v.^2))), 'THD', 100*sqrt(I^2 - abs(h(1))^2)/abs(h(1)), 'DPF', cos(angle(h(1)) - angle(f(v, 1))));
end

function o = go(M, V, varargin)
% One run with changed values: 'Struct.field', value, ...
for i = 1:2:numel(varargin), n = strsplit(varargin{i}, '.');  V.(n{1}).(n{2}) = varargin{i+1}; end
in = Simulink.SimulationInput(M);
for n = fieldnames(V)', in = in.setVariable(n{1}, V.(n{1})); end
o = sim(in);
end

function C = check(C, test, what, hand, model, tol, unit)           % tol: allowed difference in percent
C(end+1, :) = {test, what, hand, model, tol, unit, abs(model - hand) <= tol/100*abs(hand)};
show(C(end, :), 'hand');
end

function C = rule(C, test, what, limit, model, good, unit)
C(end+1, :) = {test, what, limit, model, [], unit, good};
show(C(end, :), 'limit');
end

function show(c, w)
s = 'ok';  if ~c{7}, s = 'NOT OK'; end
fprintf('  %-46s %-5s %9.4g   model %9.4g %-4s  %s\n', c{2}, w, c{3}, c{4}, c{6}, s);
end

function save_(o, name, sig, span, n)
% Waveforms for the guide: the same even time grid for all signals.
t = linspace(span(1), span(2), n)';  T = table(t);
for k = 1:numel(sig), T.(sig{k}) = near(o.(sig{k}), t); end
put(name, T);
end

function put(name, T)
wav = fullfile(top_(), 'T02_waves');  if ~isfolder(wav), mkdir(wav); end
for n = T.Properties.VariableNames(2:end), T.(n{1}) = round(T.(n{1}), 5, 'significant'); end
writetable(T, fullfile(wav, [name '.csv']));
end
