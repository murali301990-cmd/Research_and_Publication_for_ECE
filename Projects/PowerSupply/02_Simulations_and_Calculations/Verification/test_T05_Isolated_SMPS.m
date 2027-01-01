function r = test_T05_Isolated_SMPS(only)
%TEST_T05_ISOLATED_SMPS  Runs the tests of topic 5 and compares each one with the hand calculation.
%   test_T05_Isolated_SMPS          all tests, one after the other
%   test_T05_Isolated_SMPS('A')     one test; small letters are second parts of the same subject; its results go to Results_and_Reports/T05_results_A.json
%   test_T05_Isolated_SMPS('join')  puts the files of the single tests together into T05_results.json
%   Tests of a switched stage use 520 solver steps in a cycle of 100 kHz and start close to the steady state. Single tests can run in several MATLAB sessions at the same time.
init_Isolated_SMPS
if nargin < 1, for c = 'AaBbCcDdEeFGgHhIiJKk', test_T05_Isolated_SMPS(c); end, r = test_T05_Isolated_SMPS('join');  return, end
if strcmp(only, 'join'), r = join_();  return, end
M = 'T05_Isolated_SMPS';  load_system(M);
V = struct('AcIn', AcIn, 'Pfc', Pfc, 'Bus', Bus, 'Iso', Iso, 'Up', Up, 'Down', Down, 'SimCtrl', SimCtrl, 'Specs', Specs, 'Boost', Boost);
r = struct();  C = {};  Vb = Specs.Vout_bus;  uf = @(f) (Iso.f_max - f)/(Iso.f_max - Iso.f_min);
u400 = [uf(Iso.f_nom) Iso.D_2 Iso.D_3 Iso.D_4 Iso.D_5 uf(Iso.f_nom)];
% Steady state from the first moment: a very large bus capacitor holds the bus voltage v; output, 12 V, clamp and controller have their final values.
at = @(k, v, T) {'Iso.mode', k, 'Bus.C', 1e3*Bus.C, 'Down.V_bus0', v, 'Bus.V_out0', v, 'Bus.on_0', 1, 'Bus.V_set', -1, 'Bus.V_off', min(v, 350) - 60, 'Up.t_ac', 0, 'Up.t_pfc', 1e3, 'Up.V_pk', 1, ...
      'Iso.on_0', 1, 'Iso.v_0', 48.1, 'Iso.v_a0', Iso.V_a, 'Iso.v_cl0', Iso.V_clr, 'Iso.u_a0', Iso.I_apk/Iso.K_opt, 'Iso.v_cr0', v/2, 'Iso.u_0', u400(k), 'Iso.t_m', T - 0.4e-3, 'SimCtrl.T_stop', T};
n3 = {'LLC converter', 'two-switch forward', 'half bridge', 'full bridge', 'phase-shifted bridge'};

if only == 'A'                                                     % LLC, 400 V, full load
    fprintf('A  LLC converter, 400 V, full load\n');  T = 1.6e-3;  o = go(M, V, at(1, Vb, T));  w = T - 0.4e-3;  a = @(s) mean(part_(o.(s), w));  f = a('f_sw');  x = base_(o, w);  k = 1;
    C = check(C, 'A', 'switching frequency', Iso.f_nom/1e3, f/1e3, 1.5, 'kHz');  C = check(C, 'A', 'switching frequency, simple formula with sine waves', Iso.f_fha/1e3, f/1e3, 3, 'kHz');  C = check(C, 'A', 'output voltage', Iso.V_o, x.v_o, 0.5, 'V');  C = check(C, 'A', 'primary current', Iso.I_p, x.i_p, 6, 'A RMS');
    C = check(C, 'A', 'magnetising current, peak', Iso.n(1)*Iso.V_x(1)/(4*Iso.L_m(1)*f), x.i_mpk, 4, 'A');  C = check(C, 'A', 'current of one rectifier', Iso.I_srr, x.i_sr, 4, 'A RMS');  vc = part_(o.v_Cr, w);  C = check(C, 'A', 'AC voltage of C_R, peak', Iso.I_ppk/(2*pi*Iso.f_nom*Iso.C_r), (max(vc) - min(vc))/2, 5, 'V');
    C = heat_(C, 'A', Iso, x, k);  z = zvs_(o.v_HB, o.g_L1, w, 1, Vb);  C = rule(C, 'A', 'voltage left across Q_L1 when it closes', 0.1*Vb, z, z < 0.1*Vb, 'V');  C = rule(C, 'A', 'dead time longer than the change-over', 1e9*Iso.t_dead(1), 1e9*Iso.t_zvs, Iso.t_zvs < Iso.t_dead(1), 'ns');
    vs = max(-part_(o.v_sr, w, 1));  C = check(C, 'A', 'blocking voltage of a rectifier', 2*Iso.V_x(1), vs, 6, 'V');  x.f = f;  x.v_Cr = (max(vc) - min(vc))/2;  x.zvs = z;  x.v_srmax = vs;  r.A = x;
    save_(o, 'A', {'v_HB', 'i_p', 'i_m', 'v_Cr', 'v_m', 'i_sr:1', 'i_sr:2', 'g_SR:1', 'g_SR:2', 'v_sr:1', 'g_L1', 'g_L2', 'i_o48', 'v_o'}, T - 2.5/f + [0 2.2]/f, 1600);
end
if only == 'a'                                                     % LLC at the ends of the bus range
    fprintf('a  LLC converter, 350 V full load and 430 V without load\n');  T = 2e-3;  w = T - 0.4e-3;
    o = go(M, V, [at(1, 350, T) {'Iso.u_0', uf(104e3)}]);  f1 = mean(part_(o.f_sw, w));  x = base_(o, w);  C = check(C, 'A', 'frequency at 350 V, full load', Iso.f_lo/1e3, f1/1e3, 4, 'kHz');  C = rule(C, 'A', 'output voltage at 350 V', 0.99*Iso.V_o, x.v_o, x.v_o > 0.99*Iso.V_o, 'V');  C = rule(C, 'A', 'largest primary current at 350 V, below the trip', Iso.I_ocp(1), x.i_ppk, x.i_ppk < Iso.I_ocp(1), 'A');  z = zvs_(o.v_HB, o.g_L1, w, 1, 350);  C = rule(C, 'A', 'voltage left across Q_L1 when it closes, 350 V', 35, z, z < 35, 'V');
    r.a = struct('f_350', f1, 'v_350', x.v_o, 'i_p350', x.i_p, 'i_ppk350', x.i_ppk);  save_(o, 'A_350', {'v_HB', 'i_p', 'i_m', 'v_Cr', 'i_sr:1', 'i_sr:2'}, T - 2.5/f1 + [0 2.2]/f1, 1200);
    o = go(M, V, [at(1, 430, T) {'Iso.u_0', uf(Iso.f_hi), 'Down.P_48', [0 0], 'Iso.v_0', 48.05}]);  f2 = mean(part_(o.f_sw, w));  x = base_(o, w);  C = check(C, 'A', 'frequency at 430 V without load', Iso.f_hi/1e3, f2/1e3, 5, 'kHz');  C = rule(C, 'A', 'output voltage without load', Iso.V_o + Iso.V_skip, x.v_omax, x.v_omax < Iso.V_o + Iso.V_skip, 'V');  z = zvs_(o.v_HB, o.g_L1, w, 1, 430);
    C = rule(C, 'A', 'voltage left across Q_L1 when it closes, 430 V', 43, z, z < 43, 'V');  r.a.f_430 = f2;  r.a.v_430 = x.v_o;  r.a.i_p430 = x.i_p;  save_(o, 'A_430', {'v_HB', 'i_p', 'i_m', 'v_Cr', 'i_sr:1', 'i_sr:2'}, T - 2.5/f1 + [0 2.2]/f1, 1200);
end
if only == 'B' || only == 'b'                                      % flyback: bus 400 V ('B'), 101 V and 430 V ('b'); the main stage is off
    if only == 'B', q = 400; else, q = [101 430]; end
    for v = q
        fprintf('%s  Flyback converter, bus %g V\n', only, v);  T = 1.5e-3;  w = T - 0.46e-3;  tag = sprintf('B_%d', v);  o = go(M, V, [at(1, v, T) {'Bus.on_0', 0, 'Bus.V_set', 1e3, 'Down.P_48', [0 0]}]);
        i = part_(o.i_QA, w);  D = mean(part_(o.g_QA, w));  v12 = mean(part_(o.v_12, w));  vq = max(part_(o.v_QA, w));  x = struct('i_pk', max(i), 'D', D, 'v_12', v12, 'v_max', vq, 'pp', max(part_(o.v_12, w)) - min(part_(o.v_12, w)));  Dh = Iso.D_a400*Vb/v;
        C = check(C, 'B', sprintf('12 V output, bus %g V', v), Iso.V_a, v12, 1, 'V');  C = check(C, 'B', sprintf('peak current of Q_A, bus %g V', v), Iso.I_apk, max(i), 6, 'A');  C = check(C, 'B', sprintf('duty cycle, bus %g V', v), Dh, D, 6, '-');
        if v > 200, C = check(C, 'B', sprintf('highest voltage across Q_A, bus %g V', v), v + Iso.V_clr, vq, 4, 'V'); end,  if v == 430, C = rule(C, 'B', 'below 80 % of the 800 V rating', 640, vq, vq < 640, 'V'); end,  if v == 400, C = check(C, 'B', 'ripple of the 12 V output', 1e3*Iso.dV_a, 1e3*x.pp, 25, 'mV'); end
        if v == 101, C = rule(C, 'B', 'duty cycle at 101 V below its limit', Iso.D_a, D, D < Iso.D_a, '-'); end,  r.(tag) = x;  save_(o, tag, {'g_QA', 'i_QA', 'v_QA', 'i_DA', 'v_12', 'i_cmd'}, T - 2.3/Iso.f_a + [0 2.1]/Iso.f_a, 1400);
    end
end
if any(only == 'CcDdE')                                            % the stages with a fixed frequency, full load
    k = 2*any(only == 'Cc') + 3*(only == 'D') + 4*(only == 'd') + 5*(only == 'E');  v = 400 - 50*(only == 'c');  T = 1.6e-3;  w = T - 0.4e-3;  t0 = upper(only);  fprintf('%s  %s, %g V, full load\n', only, n3{k}, v);
    Dh = [0 Iso.D_2 Iso.D_3 Iso.D_4 Iso.D_5];  Dl = [0 Iso.D_2lo Iso.D_3lo Iso.D_4lo Iso.D_5lo];  if v == 350, Dh = Dl; end,  o = go(M, V, [at(k, v, T) {'Iso.u_0', Dh(k)}]);  u = mean(part_(o.u, w));  x = base_(o, w);  x.u = u;
    C = check(C, t0, sprintf('%s: control value at %g V', n3{k}, v), Dh(k), u, 3, '-');  C = check(C, t0, sprintf('%s: output voltage at %g V', n3{k}, v), Iso.V_o, x.v_o, 0.5, 'V');
    if v == 400
        dI = [0 Iso.dI_2 Iso.dI_3 Iso.dI_3 Iso.dI_5];  dm = swing_(o.i_Lo, w, Iso.f_s);  x.dI = dm;  C = check(C, t0, sprintf('%s: ripple of the choke current', n3{k}), dI(k), dm, 6 + 4*(k == 5), 'A');  Ip = Iso.I_pr;  C = check(C, t0, sprintf('%s: primary current', n3{k}), Ip(k), x.i_p, 6, 'A RMS');
        C = heat_(C, t0, Iso, x, k);  Bh = swing_(o.B_tr, w, Iso.f_s)/2;  x.B_half = Bh;  C = check(C, t0, sprintf('%s: half of the flux swing', n3{k}), Iso.B_pk(k), Bh, 6, 'T');  C = rule(C, t0, sprintf('%s: highest flux density below the limit of the core', n3{k}), Iso.B_sat, x.B_max, x.B_max < Iso.B_sat, 'T');  vs = max(max(-part_(o.v_sr, w, 1)), max(-part_(o.v_sr, w, 2)));  x.v_srmax = vs;
        if k == 2, C = check(C, 'C', 'two-switch forward: highest switch current', Iso.I_pk2, x.i_ppk, 9, 'A');  q = o.v_m;  j = q.Time > w;  tr = mean(q.Data(j) < -200)/Iso.f_s;  x.t_reset = tr;  C = check(C, 'C', 'two-switch forward: reset time of the core', 1e6*Iso.t_r2, 1e6*tr, 6, 'us'); end
        if k == 5
            De = mean(abs(part_(o.v_m, w)) > 200);  C = check(C, 'E', 'phase-shifted bridge: lost duty', Iso.D_lost, u - De, 12, '-');  x.D_lost = u - De;
            z = [zvs_(o.v_C, o.g_C1, w, 1, 400), zvs_(o.v_D, o.g_D1, w, 1, 400)];  x.zvs = z;  C = rule(C, 'E', 'full load: voltage left when Q_C1 closes', 40, z(1), z(1) < 40, 'V');  C = rule(C, 'E', 'full load: voltage left when Q_D1 closes', 40, z(2), z(2) < 40, 'V');
        end
        s = {'v_m', 'i_p', 'i_m', 'B_tr', 'i_Lo', 'i_sr:1', 'i_sr:2', 'g_SR:1', 'g_SR:2', 'v_sr:1', 'v_sr:2'};  g = {{}, {'g_F'}, {'g_A', 'g_B'}, {'g_A', 'g_B'}, {'g_C1', 'g_C2', 'g_D1', 'g_D2', 'v_C', 'v_D'}};  wn = {'', 'C', 'D_half', 'D_full', 'E'};  save_(o, wn{k}, [s g{k}], T - 2.5/Iso.f_s + [0 2.2]/Iso.f_s, 1600);
    end
    r.(only) = x;
end
if only == 'e'                                                     % phase shift at light load: the first leg (Q_C1, Q_C2) no longer gets to 0 V
    fprintf('e  Phase-shifted bridge at light load\n');  T = 2e-3;  w = T - 0.4e-3;  r.e = struct('P', [], 'zD', [], 'zC', [], 'hand', []);
    for p = [800 250], o = go(M, V, [at(5, Vb, T) {'Down.P_48', [p p], 'Iso.u_0', Iso.D_e5 + Iso.D_lost*p/1000 - 0.01}]);  z = [zvs_(o.v_C, o.g_C1, w, 1, 400), zvs_(o.v_D, o.g_D1, w, 1, 400)];  I = p/48;
        Ie = (I - Iso.dI_5/2)/Iso.n(5) + Iso.I_m5;  hv = min(Vb, Ie*Iso.Z_z*sin(min(pi/2, Iso.w_z*Iso.t_dead(5))));                                       % current at the end of the free-wheeling time, voltage that the leg reaches
        if p == 800, C = rule(C, 'E', sprintf('%.1f A, above the limit of %.1f A: voltage left when Q_C1 closes', I, Iso.I_ozvs), 40, z(1), z(1) < 40, 'V'); else, C = check(C, 'E', sprintf('%.1f A, below the limit: the first leg only reaches', I), hv, Vb - z(1), 12, 'V');  C = rule(C, 'E', sprintf('%.1f A: the second leg still closes at', I), 40, z(2), z(2) < 40, 'V');  save_(o, 'E_light', {'v_C', 'v_D', 'i_p', 'v_m', 'g_C1', 'g_C2', 'g_D1', 'g_D2', 'i_Lo'}, T - 2.5/Iso.f_s + [0 2.2]/Iso.f_s, 1600); end
        r.e.P(end+1) = p;  r.e.zD(end+1) = z(2);  r.e.zC(end+1) = z(1);  r.e.hand(end+1) = hv; end
end
if only == 'F'                                                     % LLC with body diodes only
    fprintf('F  LLC converter without synchronous rectifier\n');  T = 1.6e-3;  w = T - 0.4e-3;  o = go(M, V, [at(1, Vb, T) {'Iso.use_sr', 0}]);  x = base_(o, w);  h = Iso.V_bs*Iso.I_o + Iso.R_bs*2*Iso.I_srr^2;
    C = check(C, 'F', 'heat with body diodes only', h, sum(x.P_sr), 5, 'W');  C = rule(C, 'F', 'synchronous rectifier: less heat by the factor', 3, sum(x.P_sr)/Iso.P_sr(1), sum(x.P_sr)/Iso.P_sr(1) > 3, '-');  r.F = x;  save_(o, 'F', {'i_sr:1', 'i_sr:2', 'v_sr:1', 'v_sr:2'}, T - 2.5/x.f + [0 2.2]/x.f, 1600);
end
if only == 'G' || only == 'g'                                      % load step 500 W to 1000 W: switched ('G') and averaged ('g')
    k = 1 + 5*(only == 'g');  q = {'switched', 'averaged'};  t1 = 2.2e-3;  T = 4.2e-3;  if k == 6, t1 = 0.01;  T = 0.02; end,  fprintf('%s  Load step 500 W to 1000 W, mode %d\n', only, k);
    o = go(M, V, [at(k, Vb, T) {'Down.t_48', [0 t1 t1+2e-7 9], 'Down.P_48', [500 500 1000 1000], 'Iso.u_0', u400(1) + 0.02}]);  y = o.v_48;  j = y.Time > t1 - 2e-4 & y.Time < t1;  v0 = mean(y.Data(j));  j = y.Time > t1 & y.Time < t1 + 2e-3;  [vm, i] = min(movmean(y.Data(j), max(1, round(8e-6/(y.Time(9) - y.Time(8))))));  tt = y.Time(j);  d = v0 - vm;
    if k == 6, C = check(C, 'G', 'dip after the load step, averaged stage', Iso.dv(1), d, 12, 'V'); else, C = rule(C, 'G', 'dip after the load step, not deeper than calculated', Iso.dv(1), d, d < Iso.dv(1), 'V'); end,  C = rule(C, 'G', 'lowest voltage, above the stop level of the outputs', Iso.V_pgoff, min(y.Data(j)), min(y.Data(j)) > Iso.V_pgoff, 'V');
    r.(only) = struct('v0', v0, 'dip', d, 't_dip', tt(i) - t1, 'v_end', mean(y.Data(end-20:end)), 't1', t1);  save_(o, ['G_' q{1 + (k == 6)}], {'v_48', 'i_48', 'v_o', 'f_sw', 'u'}, t1 + [-0.2e-3 2e-3], 3000);
end
if only == 'H'                                                     % overvoltage: the divider reports only 76 percent of the voltage
    fprintf('H  Overvoltage, phase-shifted bridge, divider defect\n');  T = 2.2e-3;  o = go(M, V, [at(5, Vb, T) {'Iso.k_div', 0.76, 'Iso.v_0', 61, 'Iso.u_0', 0.85, 'Down.P_48', [100 100]}]);  y = o.v_o;  a = find(y.Data > Iso.V_ovp, 1);  tt = up_(o.TRIP_ISO);
    C = check(C, 'H', 'from 62 V to the trip', 1e6*Iso.n_trip_t, 1e6*(tt - y.Time(a)), 12, 'us');  C = rule(C, 'H', 'highest output voltage', 63, max(y.Data), max(y.Data) < 63, 'V');  C = rule(C, 'H', 'no pulses after the trip', 0.5, o.EN5.Data(end), o.EN5.Data(end) < .5, '-');  C = rule(C, 'H', 'everything is stopped: TRIP_ALL', 0.5, o.TRIP_ALL.Data(end), o.TRIP_ALL.Data(end) > .5, '-');
    r.H = struct('t_62', y.Time(a), 't_trip', tt, 'v_max', max(y.Data));  save_(o, 'H', {'v_o', 'TRIP_ISO', 'EN5', 'i_p', 'TRIP_ALL', 'PG'}, [0 T], 4000);
end
if only == 'h'                                                     % short circuit on the 48 V bus
    fprintf('h  Short circuit on the 48 V bus, LLC converter\n');  T = 1.2e-3;  t1 = 0.8e-3;  o = go(M, V, [at(1, Vb, T) {'Down.t_sc', t1}]);  y = o.i_p;  a = find(y.Time > t1 & abs(y.Data) > Iso.I_ocp(1), 1);  tt = up_(o.TRIP_ISO);  j = y.Time > t1;
    C = check(C, 'H', 'from 16 A to the trip', 1e6*Iso.n_trip_t, 1e6*(tt - y.Time(a)), 12, 'us');  C = rule(C, 'H', 'short circuit: highest primary current', Iso.I_smax, max(abs(y.Data(j))), max(abs(y.Data(j))) < Iso.I_smax, 'A');  C = rule(C, 'H', 'short circuit: no pulses after the trip', 0.5, o.EN5.Data(end), o.EN5.Data(end) < .5, '-');  C = rule(C, 'H', 'short circuit: time until the trip', 20, 1e6*(tt - t1), tt - t1 < 20e-6, 'us');
    r.h = struct('t_16', y.Time(a) - t1, 't_trip', tt - t1, 'i_max', max(abs(y.Data(j))), 't1', t1);  save_(o, 'H_short', {'i_p', 'v_48', 'v_o', 'TRIP_ISO', 'EN5', 'v_Cr'}, t1 + [-2e-5 8e-5], 2500);
end
if only == 'I'                                                     % complete start from the mains, averaged stage
    fprintf('I  Complete start\n');  T = 0.42;  o = go(M, V, {'Iso.mode', 6, 'SimCtrl.T_stop', T});  ta = up_(o.AUX_OK);  tb = up_(o.BUS_OK);  tg = up_(o.PG);  y = o.v_48;  z = o.v_b;  ti = z.Time(find(z.Data > Iso.V_a_lo, 1));
    C = rule(C, 'I', 'AUX_OK comes before BUS_OK', 1e3*tb, 1e3*ta, ta < tb, 'ms');  C = check(C, 'I', 'soft start: from BUS_OK to 44 V', 1e3*Iso.t_ss*Iso.V_pg/Iso.V_o, 1e3*(tg - tb), 5, 'ms');  C = rule(C, 'I', 'highest output voltage in the start', Iso.V_o + Iso.V_skip + 1, max(y.Data), max(y.Data) < Iso.V_o + Iso.V_skip + 1, 'V');
    C = check(C, 'I', 'output voltage at the end', Iso.V_o, mean(y.Data(y.Time > T - .02)), 1, 'V');  C = rule(C, 'I', 'the auxiliary supply starts at', Iso.V_a_lo, near(z, ti), abs(near(z, ti) - Iso.V_a_lo) < 5, 'V');  j = y.Time > T - .02;  r.I = struct('t_100', ti, 't_aux', ta, 't_ok', tb, 't_pg', tg, 'v_max', max(y.Data), 'v_end', mean(y.Data(j)), 'pp', max(y.Data(j)) - min(y.Data(j)));
    save_(o, 'I', {'v_b', 'v_12', 'v_48', 'f_sw', 'i_48', 'AUX_OK', 'BUS_OK', 'PG', 'i_from_bus'}, [0 T], 8000);  save_(o, 'I_zoom', {'v_b', 'v_48', 'f_sw', 'i_48', 'BUS_OK', 'PG'}, [tb - 5e-3 tb + 45e-3], 5000);
end
if only == 'i'                                                     % mains missing: the LLC converter holds 48 V until the bus is down to 350 V
    fprintf('i  Mains missing at full load\n');  T = 0.025;  o = go(M, V, [at(6, Vb, T) {'Bus.C', Bus.C, 'Bus.V_off', Bus.V_off}]);  z = o.v_b;  a = up_(z.Time, z.Data < Bus.V_off);  y = o.v_48;  P = Iso.P_o*(1 + Iso.P_ch(1)/1000 + sum(Iso.P_q(1) + Iso.P_sr(1) + Iso.P_cu(1))/1000) + Iso.P_a/Iso.eta_a;  h = (Bus.C + Bus.C_out)*(Vb^2 - Bus.V_off^2)/(2*P);
    C = check(C, 'I', 'mains missing: time until 350 V', 1e3*h, 1e3*a, 6, 'ms');  v = mean(y.Data(y.Time > a - 1e-3 & y.Time < a));  C = rule(C, 'I', 'mains missing: 48 V bus at this moment', Iso.V_pg, v, v > Iso.V_pg, 'V');  f = near(o.f_sw, a - 1e-4);  C = check(C, 'I', 'mains missing: frequency at 350 V', Iso.f_lo/1e3, f/1e3, 3, 'kHz');
    r.i = struct('t_350', a, 'hand', h, 'v_48', v, 'f', f);  save_(o, 'I_hold', {'v_b', 'v_48', 'f_sw', 'BUS_OK', 'PG', 'i_48'}, [0 T], 4000);
end
if only == 'J'                                                     % digital isolator against optocoupler, averaged stage: loop gain at two frequencies
    fprintf('J  Loop gain: digital isolator, optocoupler new and old\n');  T = 0.05;  q = {1, 1; 2, 1; 2, 2; 2, 0.5};  nm = {'digital isolator', 'optocoupler, transfer ratio 100 %', 'optocoupler, transfer ratio 200 %', 'optocoupler, transfer ratio 50 %'};  r.J = [];
    s = @(f) 1j*2*pi*f;  lp = @(f, k) k/(1 + s(f)/(2*pi*Iso.f_opto));  Lh = @(f) loop_(Iso, SimCtrl, 6, f);
    for k = 1:4, L = [];  for f = [900 1800], o = go(M, V, [at(6, Vb, T) {'Iso.fb', q{k,1}, 'Iso.k_ctr', q{k,2}, 'Iso.k_res', q{k,1}, 'Iso.f_tst', f, 'Iso.a_tst', 0.3}]);  L(end+1) = gain_(o, f, 0.02); end %#ok<AGROW>
        h = arrayfun(@(f) Lh(f), [900 1800]);  if q{k,1} == 2, h = h.*[lp(900, q{k,2}) lp(1800, q{k,2})]; end,  C = check(C, 'J', sprintf('%s: gain at 900 Hz', nm{k}), abs(h(1)), abs(L(1)), 12, '-');  a = @(z) 180 + angle(z)*180/pi - 360*(angle(z) > 0);  C = rule(C, 'J', sprintf('%s: difference of the phase at 900 Hz', nm{k}), 6, abs(a(L(1)) - a(h(1))), abs(a(L(1)) - a(h(1))) < 6, 'degrees');
        r.J = [r.J struct('name', nm{k}, 'g900', abs(L(1)), 'p900', a(L(1)), 'g1800', abs(L(2)), 'p1800', a(L(2)), 'h900', abs(h(1)), 'hp900', a(h(1)))]; end
end
if only == 'K' || only == 'k'                                      % loop gain of the switched stages at the crossover frequency
    for k = [3 5]*(only == 'K') + [2 1]*(only == 'k')
        f = Iso.f_c(k);  m = ceil(2.6e-3*f);  T = 2.4e-3 + m/f;  fprintf('%s  Loop gain, %s, %g Hz\n', only, n3{k}, f);  o = go(M, V, [at(k, Vb, T) {'Iso.f_tst', f, 'Iso.a_tst', 0.1}]);  L = gain_(o, f, 2.4e-3);  p = 180 + angle(L)*180/pi - 360*(angle(L) > 0);
        C = check(C, 'K', sprintf('%s: loop gain at %g Hz', n3{k}, f), 1, abs(L), 15, '-');  C = rule(C, 'K', sprintf('%s: phase margin (hand %.0f)', n3{k}, Iso.PM(k)), 45, p, p > 45, 'degrees');  r.(sprintf('K%d', k)) = struct('g', abs(L), 'pm', p, 'hand', Iso.PM(k));
    end
end
r.checks = cell2struct(C, {'test', 'what', 'hand', 'model', 'tol', 'unit', 'ok'}, 2);  fprintf('%s: %d of %d checks passed\n', only, sum([r.checks.ok]), numel(r.checks));
if upper(only) ~= only, only = [upper(only) '2']; end                  % Windows does not tell T05_results_a from T05_results_A
f = fopen(fullfile(top_(), ['T05_results_' only '.json']), 'w');  fwrite(f, jsonencode(r, 'PrettyPrint', true));  fclose(f);
end

function x = base_(o, w)                                               % the numbers that every stage has, measured from the time w on
a = @(s) mean(part_(o.(s), w));  e = @(s) o.(s).Data(end, :);  p = part_(o.i_p, w);  m = part_(o.i_m, w);  s = [part_(o.i_sr, w, 1) part_(o.i_sr, w, 2)];  y = part_(o.v_o, w);
x = struct('v_o', a('v_o'), 'v_48', a('v_48'), 'i_o', a('i_48'), 'f', a('f_sw'), 'i_p', rms(p), 'i_ppk', max(abs(p)), 'i_mpk', max(abs(m)), 'i_sr', mean(rms(s)), 'P_sr', e('P_SR'), 'P_cu', e('P_cu'), 'P_core', e('P_core'), 'B_peak', e('B_peak'), 'B_max', max(abs(part_(o.B_tr, w))), 'v_omax', max(y), 'pp_o', max(y) - min(y), 'T', o.T_transf.Data(end));
end

function C = heat_(C, t, I, x, k)                                      % heat of transformer and rectifiers against the hand calculation
n = {'LLC', 'two-switch forward', 'half bridge', 'full bridge', 'phase-shifted bridge'};
C = check(C, t, [n{k} ': core loss'], I.P_core(k), x.P_core, 8, 'W');  C = check(C, t, [n{k} ': copper loss'], I.P_cu(k), x.P_cu, 15, 'W');  C = check(C, t, [n{k} ': transformer after hours'], I.T_tr(k), x.T, 3, 'C');  C = check(C, t, [n{k} ': heat of both rectifiers'], I.P_sr(k), sum(x.P_sr), 10, 'W');
end

function d = swing_(s, w, f)                                             % peak to peak in one cycle, average over all cycles
j = s.Time > w;  t = s.Time(j);  y = s.Data(j, 1);  k = floor((t - t(1))*f + 1e-6) + 1;  d = mean(accumarray(k(k < max(k)), y(k < max(k)), [], @(v) max(v) - min(v)));
end

function z = zvs_(v, g, w, hi, Vb)                                     % voltage left across the upper MOSFET of a leg in the last sample before its gate goes high, average over all cycles
j = find(g.Time(1:end-1) > w & g.Data(2:end) > 1 & g.Data(1:end-1) < 1);  y = v.Data(j);  if hi, z = mean(Vb - y); else, z = mean(y); end
end

function L = gain_(o, f, t0)                                           % loop gain at one frequency from the measured value before and after the test signal
q = zeros(1, 2);  n = {'v_o_m', 'v_o_t'};
for k = 1:2, t = o.(n{k}).Time;  y = o.(n{k}).Data;  T = t(end) - floor((t(end) - t0)*f)/f;  j = t > T + 1e-9;  t = t(j);  y = y(j);  A = [cos(2*pi*f*t) sin(2*pi*f*t) ones(size(t)) t - T];  c = A\y;  q(k) = c(1) - 1j*c(2); end
L = -q(1)/q(2);
end

function L = loop_(I, S, k, f)                                         % the same loop gain by hand, as in iso_loop
s = 1j*2*pi*f;  Zb = 1/(s*I.C_48) + I.ESR_48;  Zo = 1/(1/(1/(s*I.C_o) + I.ESR_o) + 1/(I.R_path + Zb));  L = (I.K_p(k) + I.K_i(k)/s)*I.K_u(k)*Zo/(Zo + s*I.L_f(k) + I.R_f(k))*exp(-s*1.5*S.Ts_ctrl)/(1 + s*I.tau_o);
end

function r = join_()
r = struct();  C = {};  F = dir(fullfile(top_(), 'T05_results_*.json'));  [~, i] = sort({F.name});
for f = F(i)', p = fullfile(f.folder, f.name);  x = jsondecode(fileread(p));  c = x.checks;  if isstruct(c), c = num2cell(c); end, C = [C; c(:)];  x = rmfield(x, 'checks');  for n = fieldnames(x)', r.(n{1}) = x.(n{1}); end, end %#ok<AGROW>
r.checks = C;  ok = cellfun(@(c) c.ok, C);  fprintf('%d of %d checks passed\n', sum(ok), numel(ok));
f = fopen(fullfile(top_(), 'T05_results.json'), 'w');  fwrite(f, jsonencode(r, 'PrettyPrint', true));  fclose(f);  for f = F', delete(fullfile(f.folder, f.name)); end
end

function p = top_(),  p = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports');  end
function t = up_(a, b),  if nargin == 1, t = a.Time(find(a.Data > .5, 1)); else, t = a(find(b, 1)); end, if isempty(t), t = NaN; end, end
function y = near(s, t),  y = interp1(s.Time + (0:numel(s.Time)-1)'*1e-15, double(s.Data(:, 1)), t, 'linear', 'extrap');  end
function y = part_(s, w, c),  if nargin < 3, c = 1; end, y = double(s.Data(s.Time > w, c));  end

function o = go(M, V, q)
% One run with changed values: {'Struct.field', value, ...}
for i = 1:2:numel(q), n = strsplit(q{i}, '.');  V.(n{1}).(n{2}) = q{i+1}; end
[V.SimCtrl, V.Pfc, V.Bus, V.Iso] = iso_steps(V.SimCtrl, V.Pfc, V.Bus, V.Iso);
in = Simulink.SimulationInput(M);
for n = fieldnames(V)', in = in.setVariable(n{1}, V.(n{1})); end
t = tic;  o = sim(in);  assert(isempty(o.ErrorMessage), '%s', o.ErrorMessage);  fprintf('  (%.0f s)\n', toc(t));
end

function C = check(C, test, what, hand, model, tol, unit)              % tol: allowed difference in percent
C(end+1, :) = {test, what, hand, model, tol, unit, abs(model - hand) <= tol/100*abs(hand)};
show(C(end, :), 'hand');
end

function C = rule(C, test, what, limit, model, good, unit)
C(end+1, :) = {test, what, limit, model, [], unit, good};
show(C(end, :), 'limit');
end

function show(c, w)
s = 'ok';  if ~c{7}, s = 'NOT OK'; end
fprintf('  %-62s %-5s %9.4g   model %9.4g %-7s  %s\n', c{2}, w, c{3}, c{4}, c{6}, s);
end

function save_(o, name, sig, span, n)
% Waveforms for the guide: the same even time grid for all signals. 'i_sr:2' = second column of i_sr.
t = linspace(span(1), span(2), n)';  T = table(t);
for k = 1:numel(sig), q = strsplit(sig{k}, ':');  s = o.(q{1});  c = 1;  h = q{1};  if numel(q) > 1, c = str2double(q{2});  h = sprintf('%s_%s', q{1}, char('A' + c - 1)); end
    y = interp1(s.Time + (0:numel(s.Time)-1)'*1e-15, double(s.Data(:, c)), t, 'linear', 'extrap');  T.(h) = round(y, 6, 'significant'); end
wav = fullfile(top_(), 'T05_waves');  if ~isfolder(wav), mkdir(wav); end
writetable(T, fullfile(wav, [name '.csv']));
end
