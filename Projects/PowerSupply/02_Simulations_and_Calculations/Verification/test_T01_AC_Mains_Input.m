function r = test_T01_AC_Mains_Input(only)
%TEST_T01_AC_MAINS_INPUT  Runs the seven tests of topic 1 and compares each one with the hand calculation.
%   test_T01_AC_Mains_Input        all tests, then Results_and_Reports/T01_results.json and the waveforms in Results_and_Reports/T01_waves
%   test_T01_AC_Mains_Input('A')   one test
init_AC_Mains_Input
M = 'T01_AC_Mains_Input';  load_system(M);
if nargin < 1, only = 'ABCDEFG'; end
V = struct('AcIn', AcIn, 'Grid', Grid, 'Down', Down, 'SimCtrl', SimCtrl, 'Specs', Specs, 'Boost', Boost, 'Ctrl', Ctrl);
r = struct();  C = {};
last = @(s, T) s.Data(s.Time >= s.Time(end) - T);
near = @(s, t) interp1(s.Time + (0:numel(s.Time)-1)'*1e-13, double(s.Data(:)), t);

if any(only == 'A')                                                % plugged in at the crest, 265 V: the highest inrush
    fprintf('A  Switch-on at the crest of 265 V\n');
    o = go(M, V, 'Grid.V_vec', [265 265], 'Grid.phase', pi/2, 'SimCtrl.T_stop', 0.45);
    k1 = o.K1_ON.Time(find(o.K1_ON.Data > 0.5, 1));  i1 = max(abs(o.i_ac.Data(o.i_ac.Time > 2e-4 & o.i_ac.Time < 0.05)));
    i2 = max(abs(o.i_ac.Data(o.i_ac.Time > k1 - 1e-3 & o.i_ac.Time < k1 + 19e-3)));
    E = trapz(o.i_ac.Time(o.i_ac.Time < k1), o.i_ac.Data(o.i_ac.Time < k1).^2)*V.AcIn.R_inr;
    C = check(C, 'A', 'inrush current, crest', AcIn.I_inr, i1, 12, 'A');
    C = rule(C, 'A', 'heat in R_INR, at most C V^2 / 2', AcIn.E_inr, E, E < AcIn.E_inr, 'J');
    C = rule(C, 'A', 'current when K1 closes', AcIn.I_inr, i2, i2 < AcIn.I_inr, 'A');
    C = rule(C, 'A', 'K1 closes after', AcIn.t_good, k1, k1 >= AcIn.t_good, 's');
    r.A = struct('i_inr', i1, 'E', E, 't_K1', k1, 'i_K1', i2, 'v_bus_K1', near(o.v_bus, k1), 't_run', o.PFC_EN.Time(find(o.PFC_EN.Data > 0.5, 1)));
    save_(o, 'A', {'v_x', 'i_ac', 'v_bus', 'V_RMS', 'AC_OK', 'K1_ON', 'PFC_EN'}, [0 0.45], 6000);
    o = go(M, V, 'Grid.V_vec', [265 265], 'Grid.phase', pi/2, 'SimCtrl.T_stop', 0.03, 'AcIn.R_inr', 1e-3, 'AcIn.I2t_fuse', 1e9);
    r.A.i_without = max(abs(o.i_ac.Data));  fprintf('  without R_INR: %.0f A\n', r.A.i_without);
end
if any(only == 'B')                                                % full load, steady state, 85 V and 265 V at the device
    for v = [85 265]
        P = AcIn.P_in;  if v == 265, P = 1057.4; end
        fprintf('B  Full load at %d V\n', v);
        o = go(M, V, 'Grid.V_vec', (v + P/v*(AcIn.R_L + AcIn.R_N))*[1 1], 'SimCtrl.T_stop', 1.0, 'Down.eta', Specs.P_bus/(P - (v==85)*27 - (v==265)*5.8));
        i = last(o.i_ac, 0.04);  t = o.i_ac.Time(o.i_ac.Time >= o.i_ac.Time(end) - 0.04);  w = 2*pi*50*t;  T = t(end) - t(1);
        h = arrayfun(@(n) 2/T*abs(trapz(t, i.*exp(-1j*n*w))), 1:40);  Irms = sqrt(trapz(t, i.^2)/T);
        n = sprintf('v%d', v);
        C = check(C, 'B', sprintf('mains current at %d V', v), P/v, Irms, 3, 'A');
        C = check(C, 'B', sprintf('RMS value read by N5 at %d V', v), v, mean(last(o.V_RMS, 0.04)), 1.5, 'V');
        % zero crossing: delay of the detector against the true voltage on the X capacitors
        vx = o.v_x;  hw = o.half_wave;  e = hw.Time(find(diff(hw.Data) > 0.5) + 1);  e = e(e > 0.9 & e < 0.98);  d = zeros(size(e));
        for k = 1:numel(e), j = find(vx.Time < e(k) & vx.Data < 0, 1, 'last');  tz = interp1(vx.Data(j:j+1), vx.Time(j:j+1), 0);  d(k) = e(k) - tz; end
        hand = AcIn.t_zc_85;  if v == 265, hand = AcIn.t_zc_265; end
        C = check(C, 'B', sprintf('delay of the zero crossing at %d V', v), 1e6*(hand + SimCtrl.Ts_ctrl/2), 1e6*mean(d), 15, 'us');
        r.B.(n) = struct('Irms', Irms, 'Ipk', max(abs(i)), 'THD', 100*norm(h(2:end))/h(1), 'V_RMS', mean(last(o.V_RMS, 0.04)), 't_zc_us', 1e6*mean(d), 'v_bus', mean(last(o.v_bus, 0.04)), ...
            'v_open', v + P/v*0.4, 'I2t_half', trapz(t, i.^2));
        save_(o, sprintf('B%d', v), {'v_x', 'v_ac', 'half_wave', 'i_ac', 'v_bus', 'V_RMS'}, [0.94 0.98], 4000);
    end
end
if any(only == 'C')                                                % slow sag 90 -> 70 -> 90 V, then 290 V
    fprintf('C  Brownout and over-voltage\n');
    o = go(M, V, 'Grid.t_vec', [0 0.7 1.1 1.3 1.7 1.9 2.1 2.4 2.7], 'Grid.V_vec', [92 92 70 70 92 92 290 290 230], 'SimCtrl.T_stop', 3.0);
    a = o.AC_OK;  e = find(diff(a.Data) ~= 0) + 1;  te = a.Time(e);  up = a.Data(e) > 0.5;  vr = near(o.V_RMS, te - 1e-3);
    C = check(C, 'C', 'brownout trips at', AcIn.V_off, vr(find(~up, 1)), 3, 'V');
    hi = find(~up, 2);  C = check(C, 'C', 'over-voltage trips at', AcIn.V_hi, near(o.V_RMS, te(hi(2))), 3, 'V');
    C = rule(C, 'C', 'starts in 3 s (never chatters)', 3, sum(up), sum(up) == 3, '-');
    r.C = struct('t', te, 'up', up, 'v', near(o.V_RMS, te), 'V_bus_max', max(o.v_bus.Data));
    save_(o, 'C', {'V_RMS', 'AC_OK', 'K1_ON', 'PFC_EN', 'v_bus', 'i_ac'}, [0 3], 3000);
end
if any(only == 'D')                                                % one mains cycle missing at full load, 230 V
    fprintf('D  Mains missing for 40 ms at 230 V\n');
    o = go(M, V, 'Grid.V_vec', [232 232], 'Grid.t_plug', [0 0.7 0.700001 0.74 0.740001 9], 'Grid.plug', [1 1 0 0 1 1], 'SimCtrl.T_stop', 1.3);
    a = o.AC_OK;  t0 = a.Time(find(a.Data < 0.5 & a.Time > 0.7, 1));  vb = o.v_bus;  t350 = vb.Time(find(vb.Data < 350 & vb.Time > 0.7, 1));
    t7 = fzero(@(T) 1 - (100*T - sin(200*pi*T)/(2*pi)) - (AcIn.V_off/230)^2, [1e-3 9.9e-3]);                                  % the half-cycle RMS value falls below 75 V
    C = check(C, 'D', 'mains loss seen after', 1e3*t7, 1e3*(t0 - 0.7), 5, 'ms');
    C = rule(C, 'D', 'mains loss seen within', 1e3*AcIn.t_lost, 1e3*(t0 - 0.7), t0 - 0.7 <= AcIn.t_lost, 'ms');
    C = check(C, 'D', 'bus holds above 350 V for', 1e3*AcIn.t_hold, 1e3*(t350 - 0.7), 5, 'ms');
    C = rule(C, 'D', 'time left for the battery to take over', 0, 1e3*(t350 - t0), t350 > t0, 'ms');
    k = o.K1_ON;  t1 = k.Time(find(k.Data > 0.5 & k.Time > 0.75, 1));
    r.D = struct('t_seen_ms', 1e3*(t0 - 0.7), 't350_ms', 1e3*(t350 - 0.7), 't_back', t1, 'i_back', max(abs(o.i_ac.Data(o.i_ac.Time > 0.7401 & o.i_ac.Time < t1))));
    C = rule(C, 'D', 'inrush after the mains returns', AcIn.I_inr, r.D.i_back, r.D.i_back < 1.1*AcIn.I_inr, 'A');
    save_(o, 'D', {'v_x', 'i_ac', 'v_bus', 'AC_OK', 'K1_ON', 'PFC_EN'}, [0.68 1.16], 3000);
end
if any(only == 'E')                                                % plug pulled at the crest of 265 V, no load on the capacitors
    fprintf('E  Plug pulled at the crest of 265 V\n');
    o = go(M, V, 'Grid.V_vec', [265 265], 'Grid.phase', pi/2, 'AcIn.V_x0', AcIn.V_pk_max, 'Down.V_bus0', 400, 'Grid.t_plug', [0 0.02 0.020001 9], 'Grid.plug', [1 1 0 0], 'SimCtrl.T_stop', 2.3, 'SimCtrl.Ts_sim', SimCtrl.Ts_ctrl, 'Down.P_load', 0, 'AcIn.V_on', 1e3);
    t60 = o.v_x.Time(find(abs(o.v_x.Data) > 60, 1, 'last')) - 0.02;
    C = check(C, 'E', 'X capacitors below 60 V after', AcIn.t_60V, t60, 3, 's');
    C = check(C, 'E', 'voltage left after 2 s', AcIn.V_2s, abs(near(o.v_x, 2.02)), 8, 'V');
    r.E = struct('t60', t60, 'v2', abs(near(o.v_x, 2.02)), 'dV_1s', abs(near(o.v_x, 1.02)));
    save_(o, 'E', {'v_x', 'V_RMS'}, [0 2.3], 2500);
end
if any(only == 'F')                                                % surge 1 kV, 2 ohm, on the crest of 265 V
    fprintf('F  Surge 1 kV on the crest of 265 V\n');
    q = {'Grid.V_vec', [265 265], 'Grid.phase', pi/2, 'Grid.V_surge', 1000, 'Grid.t_surge', 1e-4, 'SimCtrl.T_stop', 1e-3, 'SimCtrl.Ts_sim', 5e-8, 'AcIn.R_L', 2, 'AcIn.L_L', 1e-7, 'AcIn.R_N', 1e-3, 'AcIn.L_N', 1e-7, 'AcIn.V_x0', AcIn.V_pk_max, 'Down.V_bus0', 400, 'AcIn.R_inr', AcIn.R_K1};
    peak = @(s) max(s.Data(s.Time > 5e-5));                        % without the first microseconds of the run
    o = go(M, V, q{:});
    C = check(C, 'F', 'varistor current', AcIn.I_mov, peak(o.i_mov), 12, 'A');
    C = check(C, 'F', 'voltage let through', AcIn.V_let, max(o.v_x.Data), 5, 'V');
    C = rule(C, 'F', 'voltage behind the bridge', 600, max(o.v_rect.Data), max(o.v_rect.Data) < 600, 'V');
    r.F = struct('i_mov', peak(o.i_mov), 'v_x', max(o.v_x.Data), 'v_rect', max(o.v_rect.Data), 'i_ac', peak(o.i_ac), 'dv_bus', max(o.v_bus.Data) - 400);
    save_(o, 'F', {'v_x', 'v_rect', 'i_mov', 'i_ac', 'v_bus'}, [0 1e-3], 3000);
    o = go(M, V, q{:}, 'AcIn.V_mov', 5000);  r.F.v_x_0 = max(o.v_x.Data);  r.F.v_rect_0 = max(o.v_rect.Data);  r.F.i_ac_0 = peak(o.i_ac);
    save_(o, 'F0', {'v_x', 'v_rect', 'i_ac'}, [0 1e-3], 3000);
    o = go(M, V, q{:}, 'AcIn.V_mov', 5000, 'Down.Vf_D6', 5000);  r.F.v_rect_1 = max(o.v_rect.Data);
    o = go(M, V, q{:}, 'Down.Vf_D6', 5000);  r.F.v_rect_2 = max(o.v_rect.Data);
    fprintf('  behind the bridge: both %.0f V, without RV1 %.0f V, without D6 %.0f V, without both %.0f V\n', r.F.v_rect, r.F.v_rect_0, r.F.v_rect_2, r.F.v_rect_1);
end
if any(only == 'G')                                                % filter at 195 kHz: the grid becomes the 2 x 50 ohm test network
    fprintf('G  EMI filter at 195 kHz\n');
    q = {'Grid.V_vec', [0 0], 'AcIn.R_L', 50, 'AcIn.R_N', 50, 'AcIn.L_L', 1e-10, 'AcIn.L_N', 1e-10, 'SimCtrl.T_stop', 3e-3, 'SimCtrl.Ts_sim', 1/(AcIn.f_n*200), 'AcIn.R_inr', AcIn.R_K1};
    te = 3e-3 - (20000:-1:1)'/(200*AcIn.f_n);  amp = @(s) 2*abs(mean(near(s, te).*exp(-2j*pi*AcIn.f_n*te)));      % 100 periods, even time grid
    o = go(M, V, q{:}, 'Down.I_dm', sqrt(2)*AcIn.I_n);
    dB = 20*log10(amp(o.i_ac)*50/sqrt(2)/1e-6);
    C = check(C, 'G', 'differential noise with filter', AcIn.dBuV, dB, 3, 'dBuV');
    C = rule(C, 'G', 'limit CISPR 32 class B', AcIn.dBuV_lim, dB, dB < AcIn.dBuV_lim - 6, 'dBuV');
    I = 1e-3;  o = go(M, V, q{:}, 'Down.I_cm', sqrt(2)*I);
    A = 20*log10(I/2/(amp(o.i_ac)/sqrt(2)));                       % half of the injected current would flow in each line
    C = check(C, 'G', 'common-mode attenuation', AcIn.A_cm, A, 5, 'dB');
    r.G = struct('dBuV', dB, 'A_cm', A);
end

r.checks = cell2struct(C, {'test', 'what', 'hand', 'model', 'tol', 'unit', 'ok'}, 2);
fprintf('%d of %d checks passed\n', sum([r.checks.ok]), numel(r.checks));
top = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports');
n = 'T01_results';  if numel(only) < 7, n = [n '_' only]; end
f = fopen(fullfile(top, [n '.json']), 'w');  fwrite(f, jsonencode(r, 'PrettyPrint', true));  fclose(f);
end

function o = go(M, V, varargin)
% One run with changed values: 'Struct.field', value, ...  A constant RMS voltage may be given as V_vec with two values.
for i = 1:2:numel(varargin), n = strsplit(varargin{i}, '.');  V.(n{1}).(n{2}) = varargin{i+1}; end
in = Simulink.SimulationInput(M);
for n = fieldnames(V)', in = in.setVariable(n{1}, V.(n{1})); end
o = sim(in.setModelParameter('SimscapeLogType', 'none'));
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
fprintf('  %-42s %-5s %9.4g   model %9.4g %-4s  %s\n', c{2}, w, c{3}, c{4}, c{6}, s);
end

function save_(o, name, sig, span, n)
% Waveforms for the guide: the same even time grid for all signals, stored in Results_and_Reports/T01_waves.
wav = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports', 'T01_waves');  if ~isfolder(wav), mkdir(wav); end
t = linspace(span(1), span(2), n)';  T = table(t);
for k = 1:numel(sig), s = o.(sig{k});  d = double(s.Data(:));  T.(sig{k}) = round(interp1(s.Time + (0:numel(d)-1)'*1e-13, d, t, 'linear', 'extrap'), 5, 'significant'); end
writetable(T, fullfile(wav, [name '.csv']));
end
