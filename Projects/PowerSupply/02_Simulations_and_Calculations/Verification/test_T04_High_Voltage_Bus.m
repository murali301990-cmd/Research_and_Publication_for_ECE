function r = test_T04_High_Voltage_Bus(only)
%TEST_T04_HIGH_VOLTAGE_BUS  Runs the tests of topic 4 and compares each one with the hand calculation.
%   test_T04_High_Voltage_Bus          all tests, one after the other
%   test_T04_High_Voltage_Bus('A')     one test; A, B, C, F, G have a second part: 'a', 'b', 'c', 'f', 'g'; its results go to Results_and_Reports/T04_results_A.json
%   test_T04_High_Voltage_Bus('join')  puts the files of the single tests together into T04_results.json
%   A and a use the switched PFC stage with 200 solver steps in every switching cycle. All other tests use the averaged stage. Single tests can run in several MATLAB sessions at the same time.
init_High_Voltage_Bus
if nargin < 1, for c = 'AaBbCcDEFfGgH', test_T04_High_Voltage_Bus(c); end, r = test_T04_High_Voltage_Bus('join');  return, end
if strcmp(only, 'join'), r = join_();  return, end
M = 'T04_High_Voltage_Bus';  load_system(M);
V = struct('AcIn', AcIn, 'Grid', Grid, 'Fe', Fe, 'Pfc', Pfc, 'Bus', Bus, 'Down', Down, 'SimCtrl', SimCtrl, 'Specs', Specs, 'Boost', Boost, 'Ctrl', Ctrl);
r = struct();  C = {};  Z = AcIn.R_L + AcIn.R_N;  Vo = Specs.Vout_bus;  P = Specs.P_bus;
% Steady state from the first moment: bus and second rail full, logic on, power command at its final value. The relay K1 closes at 10 ms, and the loads start with it.
T0 = [0 .0099 .01 9];  S0 = [0 0 1 1];
at = @(v, Pin) {'AcIn.V_on', 10, 'AcIn.V_off', 5, 'AcIn.t_good', 1e-4, 'AcIn.t_pfc', 1e-4, 'Down.V_bus0', Vo, 'Bus.V_out0', Vo, 'Bus.on_0', 1, 'Grid.V_vec', (v + Pin/v*Z)*[1 1], 'Pfc.P_0', Pin, 'Pfc.use_ff', 0, 'Pfc.V_fix', v, ...
              'Down.P_t', T0, 'Down.P_w', Down.P_w(1)*S0, 'Down.P_tA', T0, 'Down.P_wA', Down.P_A*S0, 'Down.P_tB', T0, 'Down.P_wB', Down.P_B*S0};
off = {'Down.P_wA', 0*S0, 'Down.P_wB', 0*S0};  avg = {'Pfc.mode', 5};      % converters A and B without load; averaged PFC stage

if any(only == 'A' | only == 'a')                                  % current, heat and life of the bus capacitor, 85 V ('A') and 230 V ('a')
    if only == 'A', v = 85;  Pin = 1089; else, v = 230;  Pin = 1055; end
    fprintf('A  Bus capacitor at %g V, full load on the LLC converter\n', v);
    o = go(M, V, [at(v, Pin) off {'Down.P_w', P*S0, 'SimCtrl.T_stop', 0.03}]);  e = @(s) o.(s).Data(end);
    [t, y] = win(o.v_b, 0.02);  m = movmean(y, round(SimCtrl.Ts_ctrl/(t(2) - t(1))));  j = t > 0.0201 & t < 0.0299;  pp = max(m(j)) - min(m(j));
    x = struct('pp', pp, 'I_C', e('I_C_rms'), 'I_lf', e('I_lf_rms'), 'I_hf', e('I_hf_rms'), 'P_C', e('P_C'), 'T', e('T_cap'), 'life', e('life'), 'v_mean', mean(y), 'i_max', max(o.i_C.Data(o.i_C.Time > .01)), 'i_min', min(o.i_C.Data(o.i_C.Time > .01)));
    if only == 'A'
        C = check(C, 'A', 'ripple of the bus at 100 Hz, peak to peak', Bus.dV_100, pp, 6, 'V');  C = check(C, 'A', '100 Hz current of C_BUS', Bus.I_lf, x.I_lf, 4, 'A');  C = check(C, 'A', 'switching current of C_BUS', Bus.I_hf, x.I_hf, 5, 'A');  C = check(C, 'A', 'total current of C_BUS', Bus.I_C, x.I_C, 5, 'A');
        C = check(C, 'A', 'heat in C_BUS', Bus.P_C, x.P_C, 8, 'W');  C = check(C, 'A', 'hot spot of C_BUS', Bus.T_C, x.T, 2, 'C');  C = check(C, 'A', 'life of C_BUS', Bus.L_C/1e3, x.life/1e3, 6, '1000 h');  C = rule(C, 'A', 'current below the rating at 105 C, as 100 Hz current', Bus.I_R, sqrt(x.P_C/Bus.ESR_lf), sqrt(x.P_C/Bus.ESR_lf) < Bus.I_R, 'A');
        save_(o, 'A', {'v_ac', 'i_L', 'i_C', 'v_b', 'i_LLC'}, [0.01 0.03], 8000);  save_(o, 'A_zoom', {'i_L', 'i_C', 'i_LLC', 'v_b'}, 0.025 + [-2 2]*SimCtrl.Ts_ctrl, 1200);
    else, C = rule(C, 'A', 'at 230 V the capacitor is cooler than at 85 V', Bus.T_C, x.T, x.T < Bus.T_C, 'C'); end
    r.(only) = x;
end
if any(only == 'B' | only == 'b')                                  % hold-up time, capacitor with its nominal value ('B') and at the end of its life ('b')
    k = 1;  if only == 'b', k = Bus.C_end/Bus.C; end,  t1 = 0.06;   fprintf('B  Mains missing at full load, C = %.0f uF\n', 1e6*k*Bus.C);
    o = go(M, V, [at(230, 1055) avg {'Bus.C', k*Bus.C, 'Grid.t_plug', [0 t1 t1+1e-5 9], 'Grid.plug', [1 1 0 0], 'SimCtrl.T_stop', 0.09}]);  t = o.v_b.Time;  y = o.v_b.Data;  v1 = near(o.v_b, t1);
    a = find(t > t1 & y < Bus.V_off, 1);  th = t(a) - t1;  n = o.BUS_OK.Time(find(o.BUS_OK.Time > t1 & o.BUS_OK.Data < .5, 1)) - t1;  h_ = k*Bus.C*(v1^2 - Bus.V_off^2)/(2*P);
    if only == 'B', C = check(C, 'B', 'time from the last mains current to 350 V', 1e3*h_, 1e3*th, 5, 'ms');  C = check(C, 'B', 'BUS_OK goes to 0 at the same moment', 1e3*th, 1e3*n, 2, 'ms');  C = rule(C, 'B', 'longer than 10 ms', 1e3*AcIn.t_lost, 1e3*th, th > AcIn.t_lost, 'ms');
    else, C = check(C, 'B', 'the same with the smallest capacitor, end of life', 1e3*h_, 1e3*th, 5, 'ms'); end
    r.(only) = struct('v1', v1, 't_hold', th, 't_ok', n, 'hand', h_, 't1', t1);  n = 'B_';  if only == 'b', n = 'B_old'; end,  save_(o, n, {'v_ac', 'i_ac', 'v_b', 'P_LLC', 'P_A', 'P_B', 'BUS_OK', 'PFC_EN'}, [0.04 0.09], 5000);
end
if any(only == 'C')                                                % complete start from 0 V
    fprintf('C  Complete start at 230 V\n');  T = 0.42;
    o = go(M, V, [avg {'Grid.V_vec', [230 230], 'SimCtrl.T_stop', T}]);  up = @(s) o.(s).Time(find(o.(s).Data > .5, 1));  t = o.v_b.Time;  vb = o.v_b.Data;  tk = up('K1_ON');  tp = up('PFC_EN');  tb = up('BUS_OK');  t2 = up('K2');  tr = up('RUN_AB');
    v0 = near(o.v_b, tp);  ta = tp + (Bus.V_set - v0)/Pfc.S_ref;  C = check(C, 'C', 'BUS_OK comes after the ramp of the set point', 1e3*ta, 1e3*tb, 3, 'ms');  C = check(C, 'C', 'K2 closes after BUS_OK', 1e3*Bus.t_pre, 1e3*(t2 - tb), 1, 'ms');  C = check(C, 'C', 'RUN_AB comes after K2', 1e3*Bus.t_run, 1e3*(tr - t2), 1, 'ms');
    [tt, i] = win(o.i_pre, tb - 1e-3);  j = tt < t2;  vs = near(o.v_b, tb);  C = check(C, 'C', 'first current in R_PRE', vs/Bus.R_pre, max(i), 5, 'A');  E = trapz(tt(j), i(j).^2)*Bus.R_pre;  C = check(C, 'C', 'heat in R_PRE for one start', 0.5*Bus.C_out*vs^2, E, 4, 'J');
    ti = o.i_ac.Time;  j = ti < tk;  Ei = trapz(ti(j), o.i_ac.Data(j).^2)*AcIn.R_inr;  Eh = 0.5*Bus.C*(sqrt(2)*230)^2;  C = rule(C, 'C', 'heat in R_INR of topic 1, not more than', Eh, Ei, Ei <= Eh, 'J');
    C = rule(C, 'C', 'highest bus voltage', Specs.V_ovp, max(vb), max(vb) < Specs.V_ovp, 'V');  C = rule(C, 'C', 'highest voltage at the converters', Bus.V_R, max(o.v_A.Data), max(o.v_A.Data) < Bus.V_R, 'V');  ie = max(abs(o.i_ac.Data(o.i_ac.Time > tk & o.i_ac.Time < tp)));
    r.C = struct('t_K1', tk, 't_PFC', tp, 'v0', v0, 't_ok', tb, 't_K2', t2, 't_run', tr, 'I_pre', max(i), 'E_pre', E, 'E_inr', Ei, 'E_inr_hand', Eh, 'I_inr', max(abs(o.i_ac.Data(j))), 'I_K1', ie, 'v_max', max(vb), 'v_A_max', max(o.v_A.Data), 'v_end', mean(vb(t > T - .02)));
    save_(o, 'C', {'v_ac', 'i_ac', 'v_b', 'V_ref', 'v_A', 'K1_ON', 'PFC_EN', 'BUS_OK', 'K2', 'RUN_AB', 'P_LLC', 'P_A', 'P_B'}, [0 T], 9000);  save_(o, 'C_zoom', {'v_b', 'v_A', 'i_pre', 'i_FA', 'K_PRE', 'K2', 'RUN_AB'}, [tb - 2e-3, tr + 6e-3], 4000);
end
if any(only == 'c')                                                % second rail with a short circuit, and closed without pre-charge
    fprintf('C  Short circuit on the second rail\n');  x = [at(230, 1055) avg {'Bus.on_0', 0, 'Bus.V_out0', 0, 'SimCtrl.T_stop', 0.06}];
    o = go(M, V, [x {'Bus.R_short', 0.1}]);  tb = o.K_PRE.Time(find(o.K_PRE.Data > .5, 1));  tf = o.PRE_FAIL.Time(find(o.PRE_FAIL.Data > .5, 1));  [tt, i] = win(o.i_pre, 0);  E = trapz(tt, i.^2)*Bus.R_pre;  vs = sqrt(mean(o.v_b.Data(o.v_b.Time > tb & o.v_b.Time < tf).^2));
    C = check(C, 'C', 'short circuit: PRE_FAIL comes after', 1e3*Bus.t_fail, 1e3*(tf - tb), 1, 'ms');  C = check(C, 'C', 'short circuit: heat in R_PRE', vs^2/(Bus.R_pre + .1)*Bus.t_fail, E, 4, 'J');  C = rule(C, 'C', 'short circuit: K2 stays open', 0.5, max(o.K2.Data), max(o.K2.Data) < .5, '-');  C = rule(C, 'C', 'short circuit: the bus stays ready', 0.5, o.BUS_OK.Data(end), o.BUS_OK.Data(end) > .5, '-');
    r.c = struct('t_fail', tf - tb, 'E', E, 'v_min', min(o.v_b.Data));  save_(o, 'c_short', {'v_b', 'i_pre', 'K_PRE', 'K2', 'PRE_FAIL', 'BUS_OK'}, [0 0.06], 4000);
    fprintf('C  Second rail closed without R_PRE\n');  o = go(M, V, [x {'Bus.R_pre', 1e-3, 'SimCtrl.N_sim', 100, 'SimCtrl.T_stop', 0.004}]);  C = check(C, 'C', 'without R_PRE: highest voltage at the converters', Bus.V_hard, max(o.v_A.Data), 3, 'V');  r.c.v_hard = max(o.v_A.Data);  r.c.i_hard = max(o.i_FA.Data);  save_(o, 'c_hard', {'v_b', 'v_A', 'i_FA'}, [0 0.004], 4000);
end
if any(only == 'D')                                                % measuring: steady state, lag, tolerance
    fprintf('D  Measuring the bus voltage\n');  o = go(M, V, [at(230, 1055) avg {'SimCtrl.T_stop', 0.06}]);  [t, vm] = win(o.v_bus_m, 0.04);  vb = near(o.v_b, t);  d = mean(vm) - mean(vb);
    C = rule(C, 'D', 'average error without tolerances', Bus.LSB_V, abs(d), abs(d) < Bus.LSB_V, 'V');  save_(o, 'D', {'v_b', 'v_bus_m', 'v_tap'}, [0.02 0.06], 4000);  r.D = struct('err', d);
    x = [at(230, 1055) avg {'Bus.k_err', 1 + Bus.e_max/Vo, 'SimCtrl.T_stop', 0.06}];  o = go(M, V, x);  [t, vm] = win(o.v_bus_m, 0.04);  d = mean(vm) - mean(near(o.v_b, t));  C = check(C, 'D', 'error with all tolerances in one direction', Bus.e_max, d, 4, 'V');  C = rule(C, 'D', 'below the tolerance of the bus', Specs.Vout_tol, d, d < Specs.Vout_tol, 'V');  r.D.err_max = d;
    c = 10e-6;  o = go(M, V, [at(230, 1055) avg off {'Bus.C', c, 'Bus.f_llc', 1e9, 'Bus.on_0', 0, 'Bus.V_out0', 0, 'Bus.R_pre', 1e9, 'Grid.V_vec', [1 1], 'Down.P_w', 1000*[1 1 1 1], 'SimCtrl.N_sim', 200, 'SimCtrl.T_stop', 4e-4, 'Bus.V_set', 0}]);         % small capacitor: the bus falls 0.25 V in a microsecond, and the lag becomes visible
    [t, vm] = win(o.v_bus_m, 1.5e-4);  j = t < 1.75e-4;  tq = t(j);  lag = arrayfun(@(k) interp1(o.v_b.Data(2:end), o.v_b.Time(2:end), vm(k)), find(j));  L = mean(tq + SimCtrl.Ts_ctrl/2 - lag(:));  hand = Bus.t_sum + SimCtrl.Ts_ctrl/2;
    C = check(C, 'D', 'lag of the measured value on a slope', 1e6*hand, 1e6*L, 8, 'us');  r.D.lag = L;  r.D.lag_hand = hand;  save_(o, 'D_lag', {'v_b', 'v_bus_m', 'BUS_OK'}, [0 4e-4], 3000);
end
if any(only == 'E')                                                % overvoltage: converter B feeds energy back
    fprintf('E  Converter B feeds back %g W\n', Bus.P_reg);  t1 = 0.002;
    o = go(M, V, [at(230, 10) avg {'Pfc.V_ovp', 1e3, 'Down.P_w', 0*S0, 'Down.P_wA', 0*S0, 'Down.P_tB', [0 t1 t1+1e-6 9], 'Down.P_wB', -Bus.P_reg*[0 0 1 1], 'SimCtrl.N_sim', 100, 'SimCtrl.T_stop', 0.028}]);  t = o.v_b.Time;  vb = o.v_b.Data;      % the trip of topic 3 is switched off for this test
    v1 = near(o.v_b, t1);  a = find(vb > Bus.V_ovp, 1);  t0 = interp1(vb(a-1:a), t(a-1:a), Bus.V_ovp);  tt = o.TRIP_BUS.Time(find(o.TRIP_BUS.Data > .5, 1));  th = (Bus.C + Bus.C_out)*(Bus.V_ovp^2 - v1^2)/(2*Bus.P_reg);
    C = check(C, 'E', 'time until 430 V', 1e3*th, 1e3*(t0 - t1), 4, 'ms');  C = check(C, 'E', 'from 430 V to the trip signal', 1e6*Bus.t_ovp, 1e6*(tt - t0), 10, 'us');  C = rule(C, 'E', 'highest bus voltage', Bus.V_R, max(vb), max(vb) < Bus.V_R, 'V');
    C = rule(C, 'E', 'the PFC stage is stopped after the trip', 0.5, o.PFC_RUN.Data(end), o.PFC_RUN.Data(end) < .5, '-');  C = rule(C, 'E', 'the converters are stopped after the trip', 0.5, o.RUN_AB.Data(end), o.RUN_AB.Data(end) < .5, '-');
    r.E = struct('v1', v1, 't_430', t0 - t1, 'hand', th, 't_trip', tt - t0, 'v_max', max(vb), 't1', t1);  save_(o, 'E', {'v_b', 'v_bus_m', 'P_B', 'TRIP_BUS', 'PFC_RUN', 'RUN_AB'}, [0 0.028], 5000);  save_(o, 'E_zoom', {'v_b', 'v_tap', 'TRIP_BUS'}, t0 + [-2e-5 4e-5], 1200);
end
if any(only == 'F')                                                % plug pulled: hold-up, then the active discharge
    fprintf('F  Plug pulled at full load, active discharge\n');  t1 = 0.05;
    o = go(M, V, [at(230, 1055) avg {'Grid.t_plug', [0 t1 t1+1e-5 9], 'Grid.plug', [1 1 0 0], 'SimCtrl.T_stop', 2.0}]);  t = o.v_b.Time;  vb = o.v_b.Data;  td = o.DIS_ON.Time(find(o.DIS_ON.Data > .5, 1));  vs = near(o.v_b, td);  a = t(find(vb < 60, 1));
    R = 1/(1/(Bus.R_dis + Bus.R_Q) + 1/Bus.R_all);  h_ = R*Bus.C*log(vs/60);  C = check(C, 'F', 'time from the start of the discharge to 60 V', h_, a - td, 4, 's');  C = rule(C, 'F', 'plug pulled to 60 V, all together', 2, a - t1, a - t1 < 2, 's');
    [tt, i] = win(o.i_dis, td);  C = check(C, 'F', 'first current in R_DIS', vs/(Bus.R_dis + Bus.R_Q), max(i), 3, 'A');  E = trapz(tt, i.^2)*Bus.R_dis;  Eh = 0.5*Bus.C*(vs^2 - vb(end)^2)*R/Bus.R_dis;  C = check(C, 'F', 'heat in R_DIS', Eh, E, 5, 'J');
    r.F = struct('t1', t1, 't_dis', td - t1, 'v_s', vs, 't_60', a - td, 'hand', h_, 'total', a - t1, 'E', E, 'E_hand', Eh, 'P', max(i)^2*Bus.R_dis);  save_(o, 'F', {'v_b', 'i_dis', 'DIS_ON', 'BUS_OK', 'AC_OK', 'P_LLC'}, [0 2], 8000);
end
if any(only == 'f')                                                % bleeder only
    fprintf('F  Plug pulled, bleeder only\n');  t1 = 0.03;  o = go(M, V, [at(230, 20) avg off {'Bus.use_dis', 0, 'Down.P_w', 0*S0, 'Grid.t_plug', [0 t1 t1+1e-5 9], 'Grid.plug', [1 1 0 0], 'SimCtrl.T_stop', 1.5}]);
    [t, y] = win(o.v_b, 0.3);  p = polyfit(t, log(y), 1);  tau = -1/p(1);  h_ = Bus.R_all*Bus.C;  C = check(C, 'F', 'time constant with the bleeder only', h_, tau, 4, 's');  C = rule(C, 'F', 'time from 400 V to 60 V, bleeder only', 120, tau*log(Vo/60), tau*log(Vo/60) < 120, 's');
    r.f = struct('tau', tau, 't_60', tau*log(Vo/60), 'tau_hand', h_);  save_(o, 'f_', {'v_b', 'i_dis', 'DIS_ON'}, [0 1.5], 3000);
end
if any(only == 'G' | only == 'g')                                  % filter with a constant-power load: with ('G') and without ('g') damping
    k = double(only == 'G');  fprintf('G  Converter A starts, damping %d\n', k);  x = [at(230, 10) avg {'Down.P_w', 0*S0, 'Down.P_wB', 0*S0, 'Bus.use_d', k, 'SimCtrl.N_sim', 200}];
    if k
        o = go(M, V, [x {'Down.P_tA', [0 .001 .001001 9], 'Down.P_wA', Down.P_A*[0 0 1 1], 'SimCtrl.T_stop', 0.006}]);  [t, y] = win(o.v_A, 0.003);  vb = near(o.v_b, t);  y = y - vb;  q = max(y) - min(y);  C = rule(C, 'G', 'with damping: ripple 2 ms after the load step', 1, q, q < 1, 'V');
        [t, y] = win(o.v_A, 0.001);  dip = near(o.v_b, 0.001) - min(y);  [hh, tn] = dip_(Bus, Down);  C = check(C, 'G', 'with damping: dip after the load step', hh, dip, 6, 'V');  r.G = struct('dip', dip, 'hand', hh, 'rest', q, 't_dip', t(y == min(y)) - 0.001, 't_hand', tn);  save_(o, 'G', {'v_b', 'v_A', 'i_FA', 'P_A'}, [0 0.006], 4000);
    else
        o = go(M, V, [x {'Down.P_tA', [0 .001 .003 9], 'Down.P_wA', Down.P_A*[0 0 1 1], 'SimCtrl.T_stop', 0.013}]);  [t, y] = win(o.v_A, 0.003);  y = y - near(o.v_b, t);  n = find(y(2:end-1) > y(1:end-2) & y(2:end-1) >= y(3:end) & y(2:end-1) > 0) + 1;  n = n(y(n) > 2 & y(n) < 40);  p = polyfit(t(n), log(y(n)), 1);  fo = 1/mean(diff(t(n)));
        C = check(C, 'G', 'without damping: growth of the oscillation', Bus.s_un - (2*pi*Bus.f_f)^2*V.SimCtrl.Ts_ctrl/200/2, p(1), 10, '1/s');  C = check(C, 'G', 'without damping: frequency of the oscillation', Bus.f_f/1e3, fo/1e3, 3, 'kHz');  C = rule(C, 'G', 'without damping: highest voltage at the converter, more than', Bus.V_R, max(o.v_A.Data), max(o.v_A.Data) > Bus.V_R, 'V');
        r.g = struct('growth', p(1), 'solver', (2*pi*Bus.f_f)^2*V.SimCtrl.Ts_ctrl/200/2, 'f', fo, 'v_max', max(o.v_A.Data), 'v_min', min(o.v_A.Data(o.v_A.Time > .003)));  save_(o, 'g_', {'v_b', 'v_A', 'i_FA', 'P_A'}, [0 0.013], 8000);
    end
end
if any(only == 'H')                                                % impedance of the bus, measured with seven small sine waves in the load current
    fprintf('H  Impedance of the bus\n');  x = [at(230, 1055) avg {'SimCtrl.T_stop', 0.45}];  o1 = go(M, V, x);  o = go(M, V, [x {'Down.I_z', 0.05}]);  Ts = SimCtrl.Ts_ctrl;  t = (0.25:Ts:0.45 - 1e-9)';  t = t(1:13000);
    y = near(o.v_b, t) - near(o1.v_b, t);  u = near(o.i_probe, t);  E = exp(-1j*2*pi*Bus.f_z'*t');  Zm = abs((E*y)./(E*u));
    for k = 1:numel(Bus.f_z), C = check(C, 'H', sprintf('impedance of the bus at %g Hz', Bus.f_z(k)), Bus.Z_b(k), Zm(k), 12, 'ohm'); end
    C = rule(C, 'H', 'highest value, less than half of the converters', Bus.R_n/2, max(Zm), max(Zm) < Bus.R_n/2, 'ohm');  r.H = struct('f', Bus.f_z, 'Z', Zm, 'hand', Bus.Z_b);
end
r.checks = cell2struct(C, {'test', 'what', 'hand', 'model', 'tol', 'unit', 'ok'}, 2);  fprintf('%s: %d of %d checks passed\n', only, sum([r.checks.ok]), numel(r.checks));
if upper(only) ~= only, only = [upper(only) '2']; end                  % Windows does not tell T04_results_a from T04_results_A
f = fopen(fullfile(top_(), ['T04_results_' only '.json']), 'w');  fwrite(f, jsonencode(r, 'PrettyPrint', true));  fclose(f);
end

function [d, t] = dip_(B, D)                                           % lowest point after a load step, linear calculation with the damped filter
R = B.R_nA;  I = D.P_A/400;  L = B.L_f;  C = B.C_f;  Cd = B.C_d;  Rd = B.R_d + B.ESR_f;       % states: choke current, C_F, C_D
A = [-B.R_f/L, -1/L, 0; 1/C, 1/(R*C) - 1/(Rd*C), 1/(Rd*C); 0, 1/(Rd*Cd), -1/(Rd*Cd)];  h = 1e-7;  F = expm(A*h);  x = zeros(3, 1);  d = 0;  t = 0;  xs = -A\[0; -I/C; 0];
for k = 1:15000, x = xs + F*(x - xs);  if -x(2) > d, d = -x(2);  t = k*h; end, end
end

function r = join_()
r = struct();  C = {};  F = dir(fullfile(top_(), 'T04_results_*.json'));  [~, i] = sort({F.name});
for f = F(i)', p = fullfile(f.folder, f.name);  x = jsondecode(fileread(p));  c = x.checks;  if isstruct(c), c = num2cell(c); end, C = [C; c(:)];  x = rmfield(x, 'checks');  for n = fieldnames(x)', r.(n{1}) = x.(n{1}); end, end %#ok<AGROW>
r.checks = C;  ok = cellfun(@(c) c.ok, C);  fprintf('%d of %d checks passed\n', sum(ok), numel(ok));
f = fopen(fullfile(top_(), 'T04_results.json'), 'w');  fwrite(f, jsonencode(r, 'PrettyPrint', true));  fclose(f);  for f = F', delete(fullfile(f.folder, f.name)); end
end

function p = top_(),  p = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports');  end
function y = near(s, t),  y = interp1(s.Time + (0:numel(s.Time)-1)'*1e-14, double(s.Data(:)), t, 'linear', 'extrap');  end
function [t, y] = win(s, t1),  k = s.Time >= t1 - 1e-9;  t = s.Time(k);  y = double(s.Data(k));  t = t(:);  y = y(:);  end

function o = go(M, V, q)
% One run with changed values: {'Struct.field', value, ...}
for i = 1:2:numel(q), n = strsplit(q{i}, '.');  V.(n{1}).(n{2}) = q{i+1}; end
if V.Pfc.mode == 5 && ~any(strcmp(q(1:2:end), 'SimCtrl.N_sim')), V.SimCtrl.N_sim = 2; end
[V.SimCtrl, V.Pfc, V.Bus] = bus_steps(V.SimCtrl, V.Pfc, V.Bus);
in = Simulink.SimulationInput(M);
for n = fieldnames(V)', in = in.setVariable(n{1}, V.(n{1})); end
t = tic;  o = sim(in);  assert(isempty(o.ErrorMessage), '%s', o.ErrorMessage);  fprintf('  (%.0f s)\n', toc(t));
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
fprintf('  %-52s %-5s %9.4g   model %9.4g %-7s  %s\n', c{2}, w, c{3}, c{4}, c{6}, s);
end

function save_(o, name, sig, span, n)
% Waveforms for the guide: the same even time grid for all signals.
t = linspace(span(1), span(2), n)';  T = table(t);
for k = 1:numel(sig), T.(sig{k}) = round(near(o.(sig{k}), t), 6, 'significant'); end
wav = fullfile(top_(), 'T04_waves');  if ~isfolder(wav), mkdir(wav); end
writetable(T, fullfile(wav, [name '.csv']));
end
