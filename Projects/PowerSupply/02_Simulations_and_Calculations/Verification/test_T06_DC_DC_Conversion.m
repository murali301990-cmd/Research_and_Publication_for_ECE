function r = test_T06_DC_DC_Conversion(only)
%TEST_T06_DC_DC_CONVERSION  Runs the tests of topic 6 and compares each one with the hand calculation.
%   test_T06_DC_DC_Conversion          all tests, one after the other
%   test_T06_DC_DC_Conversion('A')     one test; small letters are second parts of the same subject; its results go to Results_and_Reports/T06_results_A.json
%   test_T06_DC_DC_Conversion('join')  puts the files of the single tests together into T06_results.json
%   All tests switch with 130 kHz and use 400 solver steps in a cycle. They start close to the steady state. Single tests can run in several MATLAB sessions at the same time.
init_DC_DC_Conversion
if nargin < 1, for c = 'AaBbCcLDdEeFfGgHhIiJK', test_T06_DC_DC_Conversion(c); end, r = test_T06_DC_DC_Conversion('join');  return, end
if strcmp(only, 'join'), r = join_();  return, end
M = 'T06_DC_DC_Conversion';  load_system(M);
V = struct('Pfc', Pfc, 'Bus', Bus, 'Iso', Iso, 'Dc', Dc, 'Up', Up, 'Down', Down, 'SimCtrl', SimCtrl, 'DCDC', DCDC);
r = struct();  C = {};  at = @(v, i, T) warm_(Dc, v, i, T);  Tc = 1/Dc.f_bb;  vp = Dc.V_pt;  ip = Dc.I_pt;  off_b = {'Dc.en_bat', 0};

if only == 'A'                                                     % buck region, 24 V 20 A
    fprintf('A  Buck region, 24 V, 20 A\n');  T = 1.2e-3;  w = T - 52*Tc;  o = go(M, V, [at(vp(1), ip(1), T) off_b {'Dc.t_m', w}]);  x = base_(o, w, Dc);  k = 1;
    C = check(C, 'A', 'output voltage', vp(k), x.v_out, 0.2, 'V');  C = check(C, 'A', 'current of one choke, average', Dc.I_L(k), x.i_L, 1, 'A');  C = check(C, 'A', 'its ripple, peak to peak', Dc.dI(k), x.dI, 3, 'A');  C = check(C, 'A', 'its peak', Dc.I_pk(k), x.i_pk, 2, 'A');  C = check(C, 'A', 'its RMS value', Dc.I_rms(k), x.i_rms, 1, 'A RMS');
    C = heat_(C, 'A', Dc, x, k);  C = rule(C, 'A', 'output ripple, peak to peak', 1e3*2*Dc.dV_o(1) + 10, 1e3*x.pp_o, x.pp_o < 2*Dc.dV_o(1) + 0.010, 'mV');  C = rule(C, 'A', 'difference between the two chokes', 0.1, abs(x.i_L - x.i_L2), abs(x.i_L - x.i_L2) < 0.1, 'A');  r.A = x;
    save_(o, 'A', {'v_SWA', 'v_SWB', 'i_L1', 'i_L2', 'v_out', 'i_in', 'i_Cin', 'i_ramp:1', 'i_cmd', 'v_gates:1', 'v_gates:3'}, T - [2.5 0.3]*Tc, 1600);
end
if only == 'a'                                                     % two phases against one: ripple at the output at 12 V, pulses at the input at 30 V
    T = 0.9e-3;  w = T - 39*Tc;  r.a = struct();
    for p = [1 0], n = 2 - p;  fprintf('a  12 V, 10 A, phases: %d\n', 1 + p);  o = go(M, V, [at(Dc.V_rc, Dc.I_rc, T) off_b {'Dc.ph2', p}]);  i1 = part_(o.i_L1, w);  i2 = part_(o.i_L2, w);  pp = swing_(i1 + i2, Dc);  y = part_(o.v_out, w);
        if p, C = check(C, 'A', 'ripple of one choke at 12 V', Dc.dI_rc, swing_(i1, Dc), 3, 'A');  C = check(C, 'A', 'ripple of both chokes together at 12 V', Dc.dI_rs, pp, 4, 'A'); else, C = check(C, 'A', 'ripple with one phase only', Dc.dI_rc, pp, 3, 'A'); end
        r.a.(sprintf('pp%d', 1 + p)) = pp;  r.a.(sprintf('ppo%d', 1 + p)) = max(y) - min(y);  save_(o, sprintf('A_rc%d', 1 + p), {'i_L1', 'i_L2', 'v_out'}, T - [2.5 0.3]*Tc, 1200);
    end
    fprintf('a  30 V, 20 A, pulses at the input\n');  o = go(M, V, [at(vp(2), ip(2), T) off_b]);  x = base_(o, w, Dc);  p = part_(o.i_in, w) - part_(o.i_Cin, w);  C = check(C, 'A', 'AC part of the input pulses at 30 V, two phases', Dc.I_cin(2), std(p), 12, 'A RMS');  C = heat_(C, 'A', Dc, x, 2);  r.a.i_pulse = std(p);  r.a.pt2 = x;
    save_(o, 'A_30', {'i_in', 'i_Cin', 'i_L1', 'i_L2', 'v_out'}, T - [2.5 0.3]*Tc, 1200);
end
if only == 'B'                                                     % boost region, 60 V 10 A
    fprintf('B  Boost region, 60 V, 10 A\n');  T = 1.3e-3;  w = T - 52*Tc;  o = go(M, V, [at(vp(4), ip(4), T) off_b {'Dc.t_m', w}]);  x = base_(o, w, Dc);  k = 4;
    C = check(C, 'B', 'output voltage', vp(k), x.v_out, 0.2, 'V');  C = check(C, 'B', 'current of one choke, average', Dc.I_L(k), x.i_L, 2, 'A');  C = check(C, 'B', 'its ripple, peak to peak', Dc.dI(k), x.dI, 4, 'A');  C = check(C, 'B', 'its peak', Dc.I_pk(k), x.i_pk, 3, 'A');
    C = heat_(C, 'B', Dc, x, k);  C = check(C, 'B', 'current in the output capacitor', Dc.I_cout(k), x.i_Co, 12, 'A RMS');  C = check(C, 'B', 'output ripple, peak to peak', 1e3*Dc.dV_o(k), 1e3*x.pp_o, 6, 'mV');  C = rule(C, 'B', 'input current stays in the chokes: largest pulse of leg A', 0.1, x.d_A - 1, abs(x.d_A - 1) < 0.1, '-');  r.B = x;
    save_(o, 'B', {'v_SWA', 'v_SWB', 'i_L1', 'i_L2', 'v_out', 'i_Q4', 'i_Cout', 'i_ramp:1', 'i_cmd', 'v_gates:5', 'v_gates:7'}, T - [2.5 0.3]*Tc, 1600);
end
if only == 'b'                                                     % right-half-plane zero: a larger duty cycle first gives less output current
    fprintf('b  Right-half-plane zero, 60 V, test choke 150 uH\n');  ts = 20*SimCtrl.Ts_ctrl;  tt = ts + SimCtrl.Ts_ctrl;  T = tt + 1.2e-4;
    o = go(M, V, [at(vp(4), ip(4), T) off_b {'Dc.ctrl', 3, 'Dc.m_s', 0.08, 'Dc.t_s', ts, 'Dc.L', Dc.L_x, 'Dc.i_L0', Dc.I_L(4) + Dc.dI(4)*Dc.L/Dc.L_x*[-0.5 0.15]}]);  [t, y] = mean_(o.i_Cout, Tc);  j = t > tt & t < T - Tc;  y0 = mean(y(t > tt - 3*Tc & t < tt - Tc));  d = min(y(j)) - y0;  tj = t(j);  yj = y(j) - y0;  i0 = find(yj < 0.5*d, 1);  i1 = i0 + find(yj(i0:end) > 0, 1) - 1;  tb = tj(i1) - tt;
    C = check(C, 'B', 'test choke 150 uH: the output current is back after', 1e6*Dc.t_x, 1e6*tb, 25, 'us');  h = -2*Dc.I_L(4)*(1/Dc.m_pt(4) - 1/(Dc.m_pt(4) + 0.08));  C = check(C, 'B', 'test choke 150 uH: the output first gets less', h, d, 25, 'A');  r.b = struct('t', tb, 'd', d, 'hand_d', h);
    writetable(table(1e6*(t(1:4:end)' - tt), y(1:4:end)' - y0, 'VariableNames', {'t_us', 'i_avg'}), fullfile(wav_(), 'B_rhp.csv'));  [~, y1] = mean_(o.i_L1, Tc);  writetable(table(1e6*(t(1:4:end)' - tt), y1(1:4:end)', 'VariableNames', {'t_us', 'i_L1'}), fullfile(wav_(), 'B_rhpL.csv'));
end
if only == 'C'                                                     % the set point runs through all three regions
    fprintf('C  Set point from 40 V to 56 V in 4 ms, 10 A\n');  T = 5.2e-3;  o = go(M, V, [at(40, 10, T) off_b {'Dc.t_set', [0 0.6e-3 4.6e-3 1], 'Dc.V_set', [40 40 56 56]}]);
    [t, y] = mean_(o.v_out, Tc);  f = near(o.V_ref, t - SimCtrl.Ts_ctrl/2);  j = t > 0.3e-3 & t < T - Tc;  e = y(:) - f(:);  C = rule(C, 'C', 'largest distance to the set point on the way', 0.5, max(abs(e(j))), max(abs(e(j))) < 0.5, 'V');  j = t > 4.9e-3 & t < T - Tc;  C = check(C, 'C', 'output voltage at the end', 56, mean(y(j)), 0.3, 'V');
    xn = o.x_near.Data;  b_ = o.boost.Data;  tb = o.x_near.Time;  v1 = near(o.V_ref, tb(find(xn > 0, 1)));  v2 = near(o.V_ref, tb(find(xn > 0, 1, 'last')));  v3 = near(o.V_ref, tb(find(b_ > 0, 1)));  C = check(C, 'C', 'both legs switch from', (1 - Dc.h_on)*47.7, v1, 1.5, 'V');  C = check(C, 'C', 'leg B takes over at', 47.7, v3, 1.5, 'V');  C = check(C, 'C', 'only leg B switches from', (1 + Dc.h_off)*47.6, v2, 1.5, 'V');
    r.C = struct('e', max(abs(e(t > 0.3e-3 & t < T - Tc))), 'v1', v1, 'v2', v2, 'v3', v3);  save_(o, 'C', {'v_out', 'V_ref', 'm', 'd_A', 'd_B', 'x_near', 'boost', 'i_L1', 'v_48'}, [0 T], 3000);
    ta = tb(find(b_ > 0, 1));  save_(o, 'C_zoom', {'v_SWA', 'v_SWB', 'i_L1'}, ta + [-3 3]*Tc, 1600);
end
if only == 'c' || only == 'L'                                      % 48 V from 48 V: three regions ('c') against the classical buck-boost ('L')
    k = 1 + (only == 'L');  nm = {'three regions', 'classical buck-boost'};  fprintf('%s  48 V, 12.5 A, %s\n', only, nm{k});  T = [2.2e-3 4e-3];  T = T(k);  w = T - 52*Tc;  q = at(vp(3), ip(3), T);  if k == 2, q = [q {'Dc.i_L0', Dc.I_cl(3) + Dc.dI_cl(3)/2*[-1 1]}]; end
    o = go(M, V, [q off_b {'Dc.ctrl', 1, 'Dc.bb', k, 'Dc.t_m', w}]);  x = base_(o, w, Dc);  x.i_L = (x.i_L + x.i_L2)/2;  if k == 1, h = [Dc.I_L(3) Dc.dI(3)];  p = Dc.P_mod(3); else, h = [Dc.I_cl(3) Dc.dI_cl(3)];  p = Dc.P_cl(3); end
    C = check(C, 'C', [nm{k} ': current of one choke'], h(1), x.i_L, 4, 'A');  C = check(C, 'C', [nm{k} ': its ripple'], h(2), x.dI, 8, 'A');  C = check(C, 'C', [nm{k} ': heat of both phases, without switching loss'], p, x.P_all, 8, 'W');  x.name = nm{k};  r.(sprintf('c%d', k)) = x;  save_(o, sprintf('C_48_%d', k), {'v_SWA', 'v_SWB', 'i_L1', 'i_L2', 'v_out'}, T - [2.5 0.3]*Tc, 1600);
end
if only == 'D'                                                     % phase 2 is on for 0.5 percent less: voltage mode against current mode
    nm = {'voltage mode', 'current mode'};  q = [4.2e-3 1.5e-3];  r.D = [];
    for k = 1:2, fprintf('D  Phase 2 is on for 0.5 percent less, %s\n', nm{k});  T = q(k);  w = T - 26*Tc;  o = go(M, V, [at(vp(1), ip(1), T) off_b {'Dc.ctrl', k, 'Dc.k_mis', Dc.k_mt}]);  a = mean(part_(o.i_L1, w));  c = mean(part_(o.i_L2, w));
        if k == 1, f = 1 - exp(-T*Dc.R_s/Dc.L);  C = check(C, 'D', 'voltage mode: phase 1 gets more', Dc.dI_mis*f, (a - c)/2, 12, 'A'); else, C = rule(C, 'D', 'current mode: difference of the two chokes', 0.1, abs(a - c), abs(a - c) < 0.1, 'A'); end
        r.D = [r.D struct('name', nm{k}, 'i_1', a, 'i_2', c)];  [t, y1] = mean_(o.i_L1, Tc);  [~, y2] = mean_(o.i_L2, Tc);  i = round(linspace(1, numel(t), 1200));  writetable(table(t(i)', y1(i)', y2(i)', 'VariableNames', {'t', 'i_1', 'i_2'}), fullfile(wav_(), sprintf('D_%d.csv', k)));
    end
end
if only == 'd'                                                     % dead time in detail, then the body diodes alone
    fprintf('d  Dead time, then body diodes instead of Q2 and Q4\n');  T = 1.1e-3;  w = T - 39*Tc;  r.d = struct();
    for s = [1 0], o = go(M, V, [at(vp(1), ip(1), T) off_b {'Dc.sync', s, 'Dc.t_m', w}]);  x = base_(o, w, Dc);  r.d.(sprintf('s%d', s)) = x;  save_(o, sprintf('D_sync%d', s), {'v_SWA', 'v_gates:1', 'v_gates:3', 'i_L1'}, T - [2.5 0.3]*Tc, 2400);
        if s, g1 = o.v_gates.Data(:, 1) > 5;  g2 = o.v_gates.Data(:, 3) > 5;  C = rule(C, 'D', 'Q1 and Q2 closed at the same time', 0, sum(g1 & g2), ~any(g1 & g2), 'steps');  j = o.v_gates.Time > w;  n = sum(~g1(j) & ~g2(j))*Dc.Ts/(2*39);  C = check(C, 'D', 'dead time, average of both edges', 1e9*Dc.t_dead, 1e9*n, 10, 'ns');  v = -min(part_(o.v_SWA, w));  C = check(C, 'D', 'switch node below ground during the dead time', Dc.V_bd + Dc.R_bd*Dc.I_pk(1), v, 5, 'V');
        else, h = Dc.P_bd + Dc.R_on*Dc.I_rms(1)^2*Dc.dA(1);  C = check(C, 'D', 'heat of leg A with the body diode instead of Q2', h, x.P_A, 6, 'W');  C = check(C, 'D', 'heat of leg B with the body diode instead of Q4', Dc.I_L(1)*Dc.V_bd + Dc.R_bd*Dc.I_rms(1)^2, x.P_B, 4, 'W'); end
    end
    T = 0.3e-3;  o = go(M, V, [at(vp(1), ip(1), T) off_b {'Dc.Ts_log', Dc.Ts}]);  j = o.v_SWA.Time > T - 2.5*Tc;  writetable(table(o.v_SWA.Time(j), o.v_SWA.Data(j), o.v_gates.Data(j, 1), o.v_gates.Data(j, 3), 'VariableNames', {'t', 'v_SWA', 'v_gates_1', 'v_gates_3'}), fullfile(wav_(), 'D_dead.csv'));      % once more with every solver step stored, for the graph of the dead time
end
if only == 'E'                                                     % the pack is charged with 4 A
    fprintf('E  Charging with 4 A, bench output off\n');  T = 3.0e-3;  w = T - 52*Tc;  o = go(M, V, {'SimCtrl.T_stop', T, 'Dc.en_bb', 0, 'Dc.i_B0', 4.4, 'Down.I_bb', [0 0]});  a = @(s) mean(part_(o.(s), w));  i = part_(o.i_Lb, w);  v = a('v_pk');  m = v/a('v_48');  q = dc_point(Dc, v, 2*Dc.I_bcc);
    C = check(C, 'E', 'current into the pack', Dc.I_bcc, a('i_pk'), 2.5, 'A');  C = check(C, 'E', 'pack voltage: cells + 4 A in 30 mohm', Dc.v_pk0 + Dc.I_bcc*Dc.R_pk, v, 0.2, 'V');  C = check(C, 'E', 'choke current', Dc.I_bcc*m, mean(i), 3, 'A');  d = q.dI;  C = check(C, 'E', 'its ripple, peak to peak', d, swing_(i, Dc), 10, 'A');
    r.E = struct('i_pk', a('i_pk'), 'v_pk', v, 'i_L', mean(i), 'dI', swing_(i, Dc), 'm', m, 'hand_dI', d, 'hand_iL', Dc.I_bcc*m);  save_(o, 'E', {'v_SWC', 'i_Lb', 'i_pk', 'v_pk', 'triangle', 'd_Ab', 'share_Q8'}, T - [2.5 0.3]*Tc, 1600);
end
if only == 'e'                                                     % full bench power, the mains fails and comes back
    fprintf('e  60 V 10 A at the bench, mains fails at 2 ms, back at 4.5 ms\n');  T = 6.5e-3;  o = go(M, V, [at(vp(4), ip(4), T) {'Dc.i_B0', 3.7, 'Up.t_off', 2e-3, 'Up.t_on', 4.5e-3}]);
    x = @(s, a, c) o.(s).Data(o.(s).Time > a & o.(s).Time < c);  m = @(s, a, c) mean(x(s, a, c));  C = check(C, 'E', 'before: charging with the power that is left', (DCDC.Pout - Dc.P_bus - 600/Dc.eta_be)/m('v_pk', 1.6e-3, 2e-3), m('i_pk', 1.6e-3, 2e-3), 4, 'A');
    C = check(C, 'E', 'backup: bus voltage', Dc.V_ups, m('v_48', 4e-3, 4.5e-3), 0.6, 'V');  h = -(600 + Dc.P_mod(4) + Dc.P_bus)/Dc.V_ups;  C = check(C, 'E', 'backup: choke current of the battery converter', h, m('i_Lb', 4e-3, 4.5e-3), 3, 'A');  v = min(x('v_48', 2e-3, 4.5e-3));  C = rule(C, 'E', 'lowest bus voltage, above the limit for power good', Iso.V_pgoff, v, v > Iso.V_pgoff, 'V');
    y = max(abs(x('v_out', 2e-3, 6.5e-3) - 60));  C = rule(C, 'E', 'bench output moves by not more than', 1, y, y < 1, 'V');  tb = o.i_Lb.Time;  i = movmean(o.i_Lb.Data, round(Tc/Dc.Ts_log));  j = tb > 2e-3;  tt = tb(j);  ii = i(j);  t0 = tt(find(ii < 0, 1)) - 2e-3;  t9 = tt(find(ii < 0.9*h, 1)) - 2e-3;  C = check(C, 'E', 'after the mains: charging again', m('i_pk', 1.6e-3, 2e-3), m('i_pk', 6.1e-3, 6.5e-3), 15, 'A');
    r.e = struct('i_before', m('i_pk', 1.6e-3, 2e-3), 'v_bus', m('v_48', 4e-3, 4.5e-3), 'i_back', m('i_Lb', 4e-3, 4.5e-3), 'hand', h, 'v_min', v, 'dv_out', y, 't_turn', t0, 't_full', t9, 'i_after', m('i_pk', 6.1e-3, 6.5e-3));  save_(o, 'E_ups', {'v_48', 'i_Lb', 'i_pk', 'v_pk', 'v_out', 'i_ref', 'u_bus', 'u_cv', 'i_power', 'bus_now', 'i_48'}, [1e-3 T], 3000);
end
if only == 'F' || only == 'f'                                      % load step 10 A to 20 A, current mode ('F') and voltage mode ('f')
    c = 2 - (only == 'f');  nm = {'voltage mode', 'current mode'};  h = [Dc.dvv Dc.dv];  fprintf('%s  Load step 10 A to 20 A at 24 V, %s\n', only, nm{c});  T = 2.5e-3;  t1 = 0.8e-3;  o = go(M, V, [at(vp(1), 10, T) off_b {'Dc.ctrl', c, 'Down.t_bb', [0 t1 t1 + 1e-6 1], 'Down.I_bb', [10 10 20 20]}]);
    [t, y] = mean_(o.v_out, Tc);  j = t > t1;  d = vp(1) - min(y(j));  C = check(C, 'F', [nm{c} ': the output dips by'], h(c), d, 15, 'V');  k = find(abs(y - vp(1)) > 0.02*vp(1) & j, 1, 'last');  if isempty(k), ts = 0; else, ts = t(k) - t1; end, C = rule(C, 'F', [nm{c} ': back within 2 percent after'], 1000, 1e6*ts, ts < 1e-3, 'us');  i = o.i_L1.Data(o.i_L1.Time > t1);  C = rule(C, 'F', [nm{c} ': largest choke current, below the trip'], Dc.I_trip, max(i), max(i) < Dc.I_trip, 'A');
    r.(only) = struct('name', nm{c}, 'dip', d, 't_2pc', ts, 'i_max', max(i), 'hand', h(c));  save_(o, ['F_' nm{c}(1)], {'v_out', 'i_L1', 'i_L2', 'i_cmd', 'i_load', 'm'}, [t1 - 2e-4 T], 3000);
end
if only == 'G'                                                     % slope compensation at 36 V: a disturbance of 1 A at the start
    T = 0.5e-3;  nm = {'with slope compensation', 'without slope compensation'};  r.G = [];  q = dc_point(Dc, Dc.V_sub, 10);
    for k = 1:2, S_ = Dc.S_a*(k == 1);  fprintf('G  36 V, 10 A, %s\n', nm{k});  p = at(Dc.V_sub, 10, T);  p{find(strcmp(p, 'Dc.i_L0')) + 1}(1) = q.I_L - q.dI/2 + 1 - 0.7*(k == 2);  o = go(M, V, [p off_b {'Dc.S_a', S_}]);
        i = o.i_L1;  n = 20;  v = interp1(i.Time + (0:numel(i.Time)-1)'*1e-15, i.Data, (0:n - 1)*Tc + 2*Dc.Ts);  g = o.w_A.Data(:, 1);  tg = o.w_A.Time;  D_ = arrayfun(@(c) mean(g(tg >= c*Tc & tg < (c + 1)*Tc)), 20:59);  a = [Dc.al_1 Dc.al_0];
        e = diff(v(1:3));  f = e(2)/e(1);
        if k == 1, C = check(C, 'G', 'with slope: the disturbance is multiplied by', Dc.al_1, f, 15, '-');  C = rule(C, 'G', 'with slope: on-time changes from cycle to cycle', 0.01, max(abs(diff(D_))), max(abs(diff(D_))) < 0.01, '-');
        else, C = check(C, 'G', 'without slope: the disturbance is multiplied by', Dc.al_0, f, 15, '-');  C = rule(C, 'G', 'without slope: on-time changes from cycle to cycle', 0.1, max(abs(diff(D_))), max(abs(diff(D_))) > 0.1, '-'); end
        r.G = [r.G struct('name', nm{k}, 'dD', max(abs(diff(D_))), 'hand', a(k), 'D_min', min(D_), 'D_max', max(D_))];  save_(o, sprintf('G_%d', k), {'i_L1', 'i_ramp:1', 'i_cmd', 'v_SWA'}, [0 8*Tc], 2000);  save_(o, sprintf('G_late%d', k), {'i_L1', 'i_ramp:1', 'i_cmd', 'v_SWA', 'v_out'}, T - [6.5 0.5]*Tc, 2000);
    end
end
if only == 'g'                                                     % loop gain at three frequencies, 24 V, current mode
    r.g = [];
    for k = 1:3, f = Dc.f_g(k);  t0 = 1.2e-3;  T = t0 + ceil(1.2e-3*f)/f;  fprintf('g  Loop gain at %g Hz\n', f);  o = go(M, V, [at(vp(1), ip(1), T) off_b {'Dc.f_tst', f, 'Dc.a_tst', 0.05}]);  L = gain_(o, f, t0);  p = 180 + angle(L)*180/pi - 360*(angle(L) > 0);
        C = check(C, 'G', sprintf('loop gain at %g Hz', f), Dc.g_i(k), abs(L), 12, '-');  C = rule(C, 'G', sprintf('phase at %g Hz: difference to the hand value of %.0f degrees', f, Dc.p_i(k)), 8, abs(p - Dc.p_i(k)), abs(p - Dc.p_i(k)) < 8, 'degrees');  r.g = [r.g struct('f', f, 'g', abs(L), 'p', p, 'hg', Dc.g_i(k), 'hp', Dc.p_i(k))];
    end
end
if only == 'H'                                                     % end of the charge, 4000 times faster than in reality
    fprintf('H  Constant current, then constant voltage\n');  T = 11.5e-3;  s0 = 0.9820;  v0 = interp1(Down.soc, Down.V_oc, s0);  o = go(M, V, {'SimCtrl.T_stop', T, 'Dc.en_bb', 0, 'Dc.i_B0', 4.4, 'Down.I_bb', [0 0], 'Down.k_fast', 4000, 'Down.soc_0', s0, 'Dc.v_pk0', v0, 'Dc.m_b0', v0/Dc.V_i, 'Dc.x_cv0', 2});
    [t, v] = mean_(o.v_pk, Tc);  [~, i] = mean_(o.i_pk, Tc);  q = struct('v_max', max(v), 'over', max(v) - Dc.V_cv);  C = check(C, 'H', 'current while the voltage is below 55.2 V', Dc.I_bcc, mean(i(t > 1.5e-3 & t < 3e-3)), 3, 'A');  C = rule(C, 'H', 'voltage above 55.2 V', 0.1, q.over, q.over < 0.1, 'V');  f = o.FULL.Time(find(o.FULL.Data > 0.5, 1));  if isempty(f), f = NaN; end
    k = t > f - Dc.t_full - 1e-4 & t < f - Dc.t_full + 1e-4;  C = check(C, 'H', 'average current when the timer for "full" starts', Dc.I_endm, mean(i(k)), 6, 'A');  C = rule(C, 'H', 'current after the end', 0.15, abs(mean(i(t > T - 0.3e-3))), abs(mean(i(t > T - 0.3e-3))) < 0.15, 'A');  q.t_cv = o.cv_now.Time(find(o.cv_now.Time > 1e-3 & o.cv_now.Data > 0.5, 1));  q.t_full = f;  q.i_cc = mean(i(t > 1.5e-3 & t < 3e-3));
    r.H = q;  save_(o, 'H', {'v_pk', 'i_pk', 'u_cv', 'u_bus', 'i_ref', 'cv_now', 'FULL', 'soc', 'v_oc'}, [0 T], 3000);  k = round(linspace(1, numel(t), 1500));  writetable(table(1e3*t(k)', v(k)', i(k)', 'VariableNames', {'t_ms', 'v', 'i'}), fullfile(wav_(), 'H_mean.csv'));
end
if only == 'h'                                                     % the mains fails while the waiting loops are at their limit, because they do not follow
    fprintf('h  Mains fails, the waiting loops do not follow\n');  T = 3e-3;  t1 = 0.6e-3;  o = go(M, V, [at(vp(4), ip(4), T) {'Dc.i_B0', 3.7, 'Up.t_off', t1, 'Dc.aw', 0, 'Dc.x_b0', Dc.u_far, 'Dc.x_cv0', Dc.u_far}]);  v = min(o.v_48.Data(o.v_48.Time > t1));  C = rule(C, 'H', 'loops do not follow: the bus falls below the limit for power good', Iso.V_pgoff, v, v < Iso.V_pgoff, 'V');  g = o.PG.Time(find(o.PG.Time > t1 & o.PG.Data < 0.5, 1));  if isempty(g), g = NaN; end, C = rule(C, 'H', 'loops do not follow: the bench output stops after', 2000, 1e6*(g - t1), g - t1 < 2e-3, 'us');
    r.h = struct('v_min', v, 't_pg', g - t1);  save_(o, 'H_bad', {'v_48', 'i_Lb', 'u_bus', 'i_ref', 'v_out', 'PG'}, [t1 - 2e-4 T], 2500);
end
if only == 'I'                                                     % short circuit at the bench output
    fprintf('I  Short circuit at 24 V\n');  T = 1.6e-3;  t1 = 0.6e-3;  o = go(M, V, [at(vp(1), 10, T) off_b {'Down.t_sb', t1}]);  w = T - 26*Tc;  i = o.i_L1.Data(o.i_L1.Time > t1);  C = rule(C, 'I', 'largest choke current, below the trip', Dc.I_trip, max(i), max(i) < Dc.I_trip, 'A');  C = check(C, 'I', 'limit in every cycle', Dc.I_lim, max(part_(o.i_L1, w)), 3, 'A');  x = mean(part_(o.i_out, w));
    C = rule(C, 'I', 'trip signal', 0, max(o.TRIP_DC.Data), ~any(o.TRIP_DC.Data), '-');  C = rule(C, 'I', 'signal "output good" goes to 0', 0, o.OUT_OK.Data(end), o.OUT_OK.Data(end) < 0.5, '-');  b = min(o.v_48.Data);  C = rule(C, 'I', 'lowest bus voltage', Iso.V_pgoff, b, b > Iso.V_pgoff, 'V');
    r.I = struct('i_max', max(i), 'i_end', max(part_(o.i_L1, w)), 'i_out', x, 'v_out', mean(part_(o.v_out, w)), 'i_first', max(o.i_out.Data), 'v_bus', b);  save_(o, 'I', {'v_out', 'i_L1', 'i_L2', 'i_cmd', 'i_out', 'OUT_OK', 'v_48'}, [t1 - 5e-5, T], 3000);
end
if only == 'i'                                                     % the output divider reports too little: the controller drives the output up
    fprintf('i  Output divider fails at 60 V\n');  T = 2.5e-3;  o = go(M, V, [at(56, 5, T) {'Dc.ctrl', 1, 'Dc.k_ohp', 0.8, 'Dc.i_B0', 4.4}]);  t1 = up_(o.TRIP_DC);  v = near(o.v_out, t1 - Dc.t_tr);  C = check(C, 'I', 'overvoltage trip at', Dc.V_bbov, v, 0.5, 'V');  C = rule(C, 'I', 'largest output voltage', 0.8*100, max(o.v_out.Data), max(o.v_out.Data) < 80, 'V');  g = o.v_gates.Time(find(any(o.v_gates.Data > 5, 2), 1, 'last'));  C = rule(C, 'I', 'all gates off after the limit', 1e6*Dc.t_trip, 1e6*(g - t1 + Dc.t_tr), g - t1 + Dc.t_tr <= Dc.t_trip + 2*Dc.Ts_log, 'us');
    k = o.i_Lb.Time > t1 + 1e-4;  C = rule(C, 'I', 'the battery converter stops too: its current', 0.01, max(abs(o.i_Lb.Data(k))), max(abs(o.i_Lb.Data(k))) < 0.01, 'A');  C = rule(C, 'I', 'signal to all topics', 1, max(o.TRIP_ALL.Data), any(o.TRIP_ALL.Data), '-');  r.i = struct('t', t1, 'v_trip', v, 'v_max', max(o.v_out.Data), 'dt', g - t1 + Dc.t_tr);  save_(o, 'I_ov', {'v_out', 'v_om', 'i_L1', 'i_Lb', 'TRIP_DC', 'TRIP_ALL', 'v_gates:1'}, [0 T], 3000);
end
if only == 'J'                                                     % the pack is cut off while it is charged
    fprintf('J  Pack switch opens while charging\n');  T = 4e-3;  t1 = 1e-3;  o = go(M, V, {'SimCtrl.T_stop', T, 'Dc.en_bb', 0, 'Dc.i_B0', 4.4, 'Down.I_bb', [0 0], 'Down.t_cut', t1});  [t, v] = mean_(o.v_pk, Tc);  C = rule(C, 'J', 'largest voltage at the open terminals, below the trip', Dc.V_pkov, max(v), max(v) < Dc.V_pkov, 'V');  C = check(C, 'J', 'voltage at the end', Dc.V_cv, mean(v(t > T - 3e-4 & t < T - Tc)), 1, 'V');  C = rule(C, 'J', 'trip signal', 0, max(o.TRIP_DC.Data), ~any(o.TRIP_DC.Data), '-');
    r.J = struct('v_max', max(v), 'v_end', mean(v(t > T - 3e-4 & t < T - Tc)));  save_(o, 'J', {'v_pk', 'i_Lb', 'i_pk', 'i_ref', 'u_cv', 'cv_now'}, [t1 - 2e-4 T], 3000);
end
if only == 'K'                                                     % cold start to 24 V with a resistor
    fprintf('K  Cold start to 24 V with 2.4 ohm\n');  T = 6e-3;  o = go(M, V, {'SimCtrl.T_stop', T, 'Dc.V_set', [24 24], 'Down.I_bb', [0 0], 'Down.R_bb', 2.4, 'Dc.en_bat', 0});  [t, v] = mean_(o.v_out, Tc);  C = check(C, 'K', 'time to 90 percent', 1e3*0.9*24/Dc.S_ref, 1e3*t(find(v > 0.9*24, 1)), 12, 'ms');  C = rule(C, 'K', 'overshoot', 0.05*24, max(v) - 24, max(v) - 24 < 0.05*24, 'V');  C = rule(C, 'K', 'largest choke current', Dc.I_lim, max(o.i_L1.Data), max(o.i_L1.Data) < Dc.I_lim, 'A');  C = check(C, 'K', 'output voltage at the end', 24, mean(v(t > T - 3e-4 & t < T - Tc)), 0.3, 'V');
    f = o.OUT_OK.Time(find(o.OUT_OK.Data > 0.5, 1));  r.K = struct('t_90', t(find(v > 0.9*24, 1)), 'over', max(v) - 24, 'i_max', max(o.i_L1.Data), 't_ok', f);  save_(o, 'K', {'v_out', 'V_ref', 'i_L1', 'i_cmd', 'OUT_OK', 'm'}, [0 T], 3000);
end
r.checks = cell2struct(C, {'test', 'what', 'hand', 'model', 'tol', 'unit', 'ok'}, 2);  fprintf('%s: %d of %d checks passed\n', only, sum([r.checks.ok]), numel(r.checks));
if upper(only) ~= only, only = [upper(only) '2']; end                  % Windows does not tell T06_results_a from T06_results_A
f = fopen(fullfile(top_(), ['T06_results_' only '.json']), 'w');  fwrite(f, jsonencode(r, 'PrettyPrint', true));  fclose(f);
end

function q = warm_(D, v, i, T)                                         % start close to the steady state at the output voltage v and the output current i
p = dc_point(D, v, i);  lo = p.I_L - p.dI/2;  if p.up, d = p.dB; else, d = p.dA; end, if d > 0.5, i2 = lo + p.dI*0.5/d; else, i2 = lo + p.dI*(1 - (0.5 - d)/(1 - d)); end      % phase 2 is half a cycle later
q = {'SimCtrl.T_stop', T, 'Dc.v_o0', v, 'Dc.r_0', D.V_omax, 'Dc.V_set', [v v], 'Down.I_bb', [i i], 'Dc.m_0', p.m, 'Dc.i_L0', [lo i2], 'Dc.x_0', p.I_L + p.dI/2, 'Dc.x_0v', p.m*D.V_i - v};
end

function x = base_(o, w, D)                                            % the numbers of the bench stage, measured from the time w on
a = @(s) mean(part_(o.(s), w));  i1 = part_(o.i_L1, w);  i2 = part_(o.i_L2, w);  y = part_(o.v_out, w);  e = @(s) o.(s).Data(end, 1);  c = part_(o.i_Cout, w);  ci = part_(o.i_Cin, w);
x = struct('v_out', mean(y), 'pp_o', max(y) - min(y), 'i_L', mean(i1), 'i_L2', mean(i2), 'dI', swing_(i1, D), 'i_pk', max(i1), 'i_rms', rms(i1), 'i_Co', std(c), 'i_Ci', std(ci), 'P_A', e('P_A'), 'P_B', e('P_B'), 'd_A', a('d_A'), 'd_B', a('d_B'), 'm', a('m'), 'v_48', a('v_48'), 'i_in', a('i_in'), 'pp_sum', swing_(i1 + i2, D));
x.P_L = D.R_L*x.i_rms^2;  x.P_all = 2*(x.P_A + x.P_B + x.P_L);
end

function d = swing_(y, D)                                              % peak to peak in one cycle, average over all whole cycles
n = round(1/(D.f_bb*D.Ts_log));  y = reshape(y(1:n*floor(numel(y)/n)), n, []);  d = mean(max(y) - min(y));
end

function C = heat_(C, t, D, x, k)                                      % heat of one phase against the hand calculation
n = D.R_on*D.I_rms(k)^2;  q = 2*D.del*D.I_L(k)*(D.V_bd + D.R_bd*D.I_L(k));  s = sprintf('%g V: ', D.V_pt(k));
if x.P_A > 0, C = check(C, t, [s 'heat of leg A (Q1 and Q2)'], n + q*(D.dA(k) < 1), x.P_A, 6, 'W');  C = check(C, t, [s 'heat of leg B (Q3 and Q4)'], n + q*(D.dB(k) > 0), x.P_B, 6, 'W'); end
C = check(C, t, [s 'copper loss of one choke'], D.R_L*D.I_rms(k)^2, x.P_L, 4, 'W');
end

function [t, y] = mean_(s, Tc)                                         % average over one whole cycle, at the middle of this cycle
n = round(Tc/(s.Time(2) - s.Time(1)));  c = cumsum([0; double(s.Data(:, 1))]);  y = (c(n + 1:end) - c(1:end - n))'/n;  t = s.Time(1:numel(y))' + Tc/2;
end

function L = gain_(o, f, t0)                                           % loop gain at one frequency from the measured value before and after the test signal
q = zeros(1, 2);  n = {'v_om', 'v_test'};
for k = 1:2, t = o.(n{k}).Time;  y = o.(n{k}).Data;  T = t(end) - floor((t(end) - t0)*f + 1e-9)/f;  j = t > T + 1e-9;  t = t(j);  y = y(j);  A = [cos(2*pi*f*t) sin(2*pi*f*t) ones(size(t)) t - T];  c = A\y;  q(k) = c(1) - 1j*c(2); end
L = -q(1)/q(2);
end

function r = join_()
r = struct();  C = {};  F = dir(fullfile(top_(), 'T06_results_*.json'));  [~, i] = sort({F.name});
for f = F(i)', p = fullfile(f.folder, f.name);  x = jsondecode(fileread(p));  c = x.checks;  if isstruct(c), c = num2cell(c); end, C = [C; c(:)];  x = rmfield(x, 'checks');  for n = fieldnames(x)', r.(n{1}) = x.(n{1}); end, end %#ok<AGROW>
r.checks = C;  ok = cellfun(@(c) c.ok, C);  fprintf('%d of %d checks passed\n', sum(ok), numel(ok));
f = fopen(fullfile(top_(), 'T06_results.json'), 'w');  fwrite(f, jsonencode(r, 'PrettyPrint', true));  fclose(f);  for f = F', delete(fullfile(f.folder, f.name)); end
end

function p = top_(),  p = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports');  end
function p = wav_(),  p = fullfile(top_(), 'T06_waves');  if ~isfolder(p), mkdir(p); end, end
function t = up_(a),  t = a.Time(find(a.Data > .5, 1));  if isempty(t), t = NaN; end, end
function y = near(s, t),  y = interp1(s.Time + (0:numel(s.Time)-1)'*1e-15, double(s.Data(:, 1)), t, 'linear', 'extrap');  end
function y = part_(s, w, c),  if nargin < 3, c = 1; end, y = double(s.Data(s.Time > w, c));  end

function o = go(M, V, q)
% One run with changed values: {'Struct.field', value, ...}; a later pair replaces an earlier one
for i = 1:2:numel(q), n = strsplit(q{i}, '.');  V.(n{1}).(n{2}) = q{i+1}; end
[V.SimCtrl, V.Pfc, V.Bus, V.Iso, V.Dc] = dc_steps(V.SimCtrl, V.Pfc, V.Bus, V.Iso, V.Dc);  k = find(strcmp(q(1:2:end), 'Dc.Ts_log'));  if k, V.Dc.Ts_log = q{2*k}; end
in = Simulink.SimulationInput(M);
for n = {'Iso', 'Dc', 'Up', 'Down', 'SimCtrl', 'DCDC'}, in = in.setVariable(n{1}, V.(n{1})); end
t = tic;  o = sim(in);  assert(isempty(o.ErrorMessage), '%s', o.ErrorMessage);  fprintf('  (%.0f s)\n', toc(t));
end

function C = check(C, test, what, hand, model, tol, unit)              % tol: allowed difference in percent
C(end+1, :) = {test, what, hand, model, tol, unit, abs(model - hand) <= tol/100*abs(hand)};
show(C(end, :), 'hand');
end

function C = rule(C, test, what, limit, model, good, unit)
C(end+1, :) = {test, what, limit, model, [], unit, logical(good)};
show(C(end, :), 'limit');
end

function show(c, w)
s = 'ok';  if ~c{7}, s = 'NOT OK'; end
fprintf('  %-62s %-5s %9.4g   model %9.4g %-7s  %s\n', c{2}, w, c{3}, c{4}, c{6}, s);
end

function save_(o, name, sig, span, n)
% Waveforms for the guide: the same even time grid for all signals. 'v_gates:3' = third column of v_gates.
t = linspace(span(1), span(2), n)';  T = table(t);
for k = 1:numel(sig), q = strsplit(sig{k}, ':');  s = o.(q{1});  c = 1;  h = q{1};  if numel(q) > 1, c = str2double(q{2});  h = sprintf('%s_%d', q{1}, c); end
    d = squeeze(double(s.Data));  if size(d, 1) ~= numel(s.Time), d = d.'; end, y = interp1(s.Time + (0:numel(s.Time)-1)'*1e-15, d(:, c), t, 'linear', 'extrap');  T.(h) = round(y, 6, 'significant'); end
writetable(T, fullfile(wav_(), [name '.csv']));
end
