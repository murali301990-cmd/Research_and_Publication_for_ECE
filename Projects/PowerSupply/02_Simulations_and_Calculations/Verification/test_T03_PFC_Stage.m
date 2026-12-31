function r = test_T03_PFC_Stage(only)
%TEST_T03_PFC_STAGE  Runs the eight tests of topic 3 and compares each one with the hand calculation.
%   test_T03_PFC_Stage          all tests, one after the other (about 25 minutes)
%   test_T03_PFC_Stage('A')     one test; C, D, F, G and H have a second part: 'c', 'd', 'f', 'g', 'h'; its results go to Results_and_Reports/T03_results_A.json
%   test_T03_PFC_Stage('join')  puts the files of the single tests together into T03_results.json
%   The switched stage needs 200 solver steps in every switching cycle: 30 ms take about 90 s. Single tests can run in several MATLAB sessions at the same time.
init_PFC_Stage
if nargin < 1, for c = 'ABCcDdEFfGgHh', test_T03_PFC_Stage(c); end, r = test_T03_PFC_Stage('join');  return, end
if strcmp(only, 'join'), r = join_();  return, end
M = 'T03_PFC_Stage';  load_system(M);
V = struct('AcIn', AcIn, 'Grid', Grid, 'Fe', Fe, 'Pfc', Pfc, 'Down', Down, 'SimCtrl', SimCtrl, 'Specs', Specs, 'Boost', Boost, 'Ctrl', Ctrl);
r = struct();  C = {};  Z = AcIn.R_L + AcIn.R_N;
% The start sequence of topic 1 is shortened (it is the subject of test H): the relay closes at 10 ms. Bus full, power command at its final value, fixed RMS value.
at = @(v, Pin, P) {'AcIn.V_on', 10, 'AcIn.V_off', 5, 'AcIn.t_good', 1e-4, 'AcIn.t_pfc', 1e-4, 'Down.V_bus0', Specs.Vout_bus, 'Grid.V_vec', (v + Pin/v*Z)*[1 1], ...
                   'Pfc.P_0', Pin, 'Pfc.use_ff', 0, 'Pfc.V_fix', v, 'Down.P_t', [0 .0099 .01 9], 'Down.P_w', P*[0 0 1 1], 'Pfc.t_m', 0.01, 'SimCtrl.T_stop', 0.03};
Pf = Specs.P_bus;  P85 = 1089;  P230 = 1055;                           % W, input power of the model: it has no switching loss and no core loss

if any(only == 'A')                                                % boost stage at 85 V, full load, with the sizing meter [N2]
    fprintf('A  Boost stage, 85 V, full load\n');
    o = go(M, V, at(85, P85, Pf));  w = mains(o);  c = cyc(o, 'i_L', 0.025);  e = @(s) o.(s).Data(end);
    C = check(C, 'A', 'duty cycle at the crest', Pfc.D_pk, near(o.d, 0.025), 2, '-');  C = check(C, 'A', 'ripple of the choke current at the crest', Pfc.dI_pk, c.pp, 6, 'A');  C = check(C, 'A', 'highest choke current', Pfc.i_top, max(o.i_L.Data(o.i_L.Time > .01)), 5, 'A');
    C = check(C, 'A', 'RMS current of L1', Pfc.I_L, e('I_L_rms'), 3, 'A');  C = check(C, 'A', 'RMS current of Q1', Pfc.I_Q, e('I_Q_rms'), 3, 'A');  C = check(C, 'A', 'RMS current of D5', Pfc.I_D, e('I_D_rms'), 3, 'A');
    C = check(C, 'A', 'loss of Q1', Pfc.P_Q, e('P_Q1'), 5, 'W');  C = check(C, 'A', 'loss of D5', Pfc.P_D, e('P_D5'), 5, 'W');  C = check(C, 'A', 'copper loss of L1', Pfc.P_Cu, e('copper_L1'), 5, 'W');
    C = check(C, 'A', 'junction temperature of Q1', Pfc.T_Q, e('T_junction'), 2, 'C');  C = check(C, 'A', 'highest flux density', Pfc.B_pk, max(o.B_L1.Data(o.B_L1.Time > .01)), 5, 'T');
    C = rule(C, 'A', 'power factor', Specs.PF_min, w.PF, w.PF > Specs.PF_min, '-');  C = rule(C, 'A', 'THD', Specs.THD_max, w.THD, w.THD < Specs.THD_max, '%');
    [t, v] = win(o.v_in, 0.01);  Pb = mean_(t, v.*near(o.i_in, t) - near(o.v_rect, t).*near(o.i_rect, t));  C = check(C, 'A', 'loss of the bridge of topic 2', Fe.P_br, Pb, 5, 'W');
    r.A = struct('d', near(o.d, 0.025), 'pp', c.pp, 'i_top', max(o.i_L.Data(o.i_L.Time > .01)), 'I_L', e('I_L_rms'), 'I_Q', e('I_Q_rms'), 'I_D', e('I_D_rms'), 'P_Q', e('P_Q1'), 'P_D', e('P_D5'), 'P_Cu', e('copper_L1'), 'T_Q', e('T_junction'), 'T_D', e('T_D5'), ...
                 'B', max(o.B_L1.Data(o.B_L1.Time > .01)), 'PF', w.PF, 'THD', w.THD, 'P_in', w.P, 'P_br', Pb, 'P_cond', Pb + e('P_D5') + Pfc.R_on*e('I_Q_rms')^2, 'v_max', max(o.v_bus.Data(o.v_bus.Time > .01)), 'v_min', min(o.v_bus.Data(o.v_bus.Time > .01)));
    save_(o, 'A', {'v_in', 'i_ac', 'v_rect', 'i_L', 'd', 'v_bus', 'B_L1'}, [0.01 0.03], 4000);  save_(o, 'A_zoom', {'g_Q1', 'i_L', 'v_sw', 'v_bus'}, 0.025 + [-2 2]*SimCtrl.Ts_ctrl, 1200);  save_(o, 'A_zero', {'g_Q1', 'i_L', 'v_sw', 'v_rect'}, 0.0205 + [-2 2]*SimCtrl.Ts_ctrl, 1200);
end
if any(only == 'B')                                                % the same stage at 230 V: small duty cycle, small current
    fprintf('B  Boost stage, 230 V, full load\n');
    o = go(M, V, at(230, P230, Pf));  w = mains(o);  c = cyc(o, 'i_L', 0.025);  D = 1 - 230*sqrt(2)/Specs.Vout_bus;  dI = 230*sqrt(2)*D/(Boost.AL*Boost.N^2*0.01/(0.01 + Boost.mu_b*(Boost.N*6.49/Boost.le/79.577)^Boost.mu_c)*SimCtrl.f_sw);
    C = check(C, 'B', 'duty cycle at the crest of 230 V', D, near(o.d, 0.025), 5, '-');  C = check(C, 'B', 'ripple at the crest of 230 V', dI, c.pp, 8, 'A');
    C = rule(C, 'B', 'power factor at 230 V', Specs.PF_min, w.PF, w.PF > Specs.PF_min, '-');  C = rule(C, 'B', 'THD at 230 V', Specs.THD_max, w.THD, w.THD < Specs.THD_max, '%');  q = max(w.h(2:40)./Fe.IEC);  C = rule(C, 'B', 'largest harmonic, share of its limit', 1, q, q < 1, '-');
    r.B = struct('d', near(o.d, 0.025), 'D', D, 'pp', c.pp, 'dI', dI, 'PF', w.PF, 'THD', w.THD, 'share', q, 'h', w.h, 'P_in', w.P, 'I_L', o.I_L_rms.Data(end), 'I_Q', o.I_Q_rms.Data(end), 'I_D', o.I_D_rms.Data(end), 'P_Q', o.P_Q1.Data(end), 'T_Q', o.T_junction.Data(end));
    save_(o, 'B', {'v_in', 'i_ac', 'v_rect', 'i_L', 'd', 'v_bus'}, [0.01 0.03], 4000);
end
if any(only == 'C')                                                % critical conduction, then the boost stage with pauses in the current
    fprintf('C  Critical conduction, 85 V, %g W\n', Pfc.P_3);
    o = go(M, V, [at(85, Pfc.P_3, 0.955*Pfc.P_3) {'Pfc.mode', 2, 'SimCtrl.Ts_log', 0}]);  w = mains(o);  [f, on, pk] = gate(o.g_Q3, o.i_L, 0.025, 1.5e-4);  f0 = gate(o.g_Q3, o.i_L, 0.0202, 1.5e-4);  P = w.P;  k = P/Pfc.P_3;
    C = check(C, 'C', 'on-time', Pfc.t_on3*1e6, on*1e6, 4, 'us');  C = check(C, 'C', 'peak current at the crest', Pfc.i_pk3, pk, 4, 'A');  C = check(C, 'C', 'frequency at the crest', Pfc.f_3lo/1e3, f/1e3, 5, 'kHz');  C = check(C, 'C', 'frequency near the zero crossing', Pfc.f_3hi/1e3, f0/1e3, 8, 'kHz');
    C = rule(C, 'C', 'power factor in critical conduction', Specs.PF_min, w.PF, w.PF > Specs.PF_min, '-');
    r.C = struct('t_on', on, 'pk', pk, 'f_lo', f, 'f_hi', f0, 'PF', w.PF, 'THD', w.THD, 'P', P, 'k', k);
    save_(o, 'C', {'v_in', 'i_ac', 'i_L', 'v_rect'}, [0.01 0.03], 16000);  save_(o, 'C_zoom', {'g_Q3', 'i_L'}, 0.025 + [-2.5 2.5]*1e-5, 1200);  save_(o, 'C_zero', {'g_Q3', 'i_L'}, 0.0202 + [-2.5 2.5]*1e-5, 1200);
end
if any(only == 'c')                                                % second half of test C
    fprintf('C  Boost stage with %.0f W: the current has pauses\n', Pfc.P_dcm);
    o = go(M, V, [at(85, Pfc.P_dcm, 0.96*Pfc.P_dcm) {'SimCtrl.T_stop', 0.0262}]);  j = o.i_L.Time > 0.025 - 2e-4 & o.i_L.Time < 0.025 + 2e-4;  i = o.i_L.Data(j);  g = o.g_Q1.Data(j) > 1;  I = mean(i);  v = near(o.v_rect, 0.025);
    D = sqrt(2*Pfc.L_0*SimCtrl.f_sw*I*(400 - v)/(v*400));  idle = 1 - D*400/(400 - v);
    C = check(C, 'C', 'duty cycle with pauses in the current', D, mean(g), 5, '-');  C = check(C, 'C', 'share of the cycle without current', idle, mean(i < 0.02), 12, '-');  C = rule(C, 'C', 'duty cycle is below the one of continuous conduction', Pfc.D_pk, mean(g), mean(g) < Pfc.D_pk, '-');
    r.c = struct('I', I, 'D', D, 'd', mean(g), 'idle_hand', idle, 'idle', mean(i < 0.02), 'pk', max(i));  save_(o, 'pause_zoom', {'g_Q1', 'i_L', 'v_sw'}, 0.025 + [-2 2]*SimCtrl.Ts_ctrl, 1200);
end
if any(only == 'D' | only == 'd')                                  % two phases, with balance loop ('D') and without ('d')
    k = double(only == 'D');  fprintf('D  Two phases, 85 V, full load, balance %d\n', k);
    o = go(M, V, [at(85, P85, Pf) {'Pfc.mode', 3, 'Pfc.K_bal', k*Pfc.K_bal, 'SimCtrl.T_stop', 0.0262}]);  a = cyc(o, 'i_A', 0.025);  bb = cyc(o, 'i_B', 0.025);  s = cyc(o, 'i_L', 0.025);
    x = struct('pp_A', a.pp, 'pp_B', bb.pp, 'pp_s', s.pp, 'I_A', a.av, 'I_B', bb.av);
    if k
        C = check(C, 'D', 'ripple of one phase', Pfc.dI_4, a.pp, 6, 'A');  C = check(C, 'D', 'ripple of the sum', Pfc.dI_4s, s.pp, 10, 'A');  C = check(C, 'D', 'both phases carry the same current, balance on', a.av, bb.av, 1.5, 'A');  r.D = x;  z = 'D';
    else, C = rule(C, 'D', 'difference without the balance loop, larger', 0.015*a.av, a.av - bb.av, a.av - bb.av > 0.015*a.av, 'A');  r.d = x;  z = 'd_'; end
    save_(o, [z 'zoom'], {'g_Q4A', 'g_Q4B', 'i_A', 'i_B', 'i_L'}, 0.025 + [-2 2]*SimCtrl.Ts_ctrl, 1200);
end
if any(only == 'E')                                                % totem pole, no bridge
    fprintf('E  Totem pole, 85 V, full load\n');
    o = go(M, V, [at(85, 1068, Pf) {'Pfc.mode', 4, 'Fe.mode', 0, 'SimCtrl.Ts_log', 0}]);  w = mains(o);  [t, i] = win(o.i_L5, 0.01);  I2 = mean_(t, i.^2);
    p = near(o.v_LN, t).*i - near(o.v_bus, t).*near(o.i_bus5, t);  Lh = Pfc.L_5/2*sum(diff(i).^2)/(t(end) - t(1));  L = mean_(t, p) - Pfc.R_L1*I2 - Lh;      % in minus out, minus the choke, minus what the Backward Euler solver takes out of the choke in every step
    C = check(C, 'E', 'conduction loss of the four MOSFETs', Pfc.P_cond5, L, 12, 'W');  C = rule(C, 'E', 'smaller than bridge, Q1 and D5 together', Pfc.P_cond1, L, L < Pfc.P_cond1, 'W');
    C = rule(C, 'E', 'power factor of the totem pole', Specs.PF_min, w.PF, w.PF > Specs.PF_min, '-');  C = rule(C, 'E', 'THD of the totem pole', Specs.THD_max, w.THD, w.THD < Specs.THD_max, '%');
    b1 = max(double(o.g_Q51.Data > 1) + double(o.g_Q52.Data > 1));  b2 = max(double(o.g_Q53.Data > 1) + double(o.g_Q54.Data > 1));  C = rule(C, 'E', 'gates of one leg on at the same time', 1, max(b1, b2), max(b1, b2) <= 1, '-');
    r.E = struct('loss', L, 'loss_solver', Lh, 'PF', w.PF, 'THD', w.THD, 'P_in', w.P, 'I_L', sqrt(I2), 'pk', max(abs(i)));
    save_(o, 'E', {'v_LN', 'i_ac', 'i_L5', 'g_Q53', 'g_Q54'}, [0.01 0.03], 6000);  save_(o, 'E_zoom', {'g_Q51', 'g_Q52', 'i_L5'}, 0.025 + [-2 2]*SimCtrl.Ts_ctrl, 1200);
end
if any(only == 'F' | only == 'f')                                  % loop gain of the current loop: averaged stage ('F') and switched stage ('f')
    fprintf('F  Loop gain, measured with eight small sine waves in the duty cycle\n');
    stiff = {'AcIn.R_L', 1e-4, 'AcIn.R_N', 1e-4, 'AcIn.L_L', 1e-9, 'AcIn.L_N', 1e-9, 'AcIn.L_dm', 1e-8, 'AcIn.R_dm', 1e-4, 'AcIn.R_cm', 1e-4, 'AcIn.k_cm', 1 - 1e-7, 'Grid.V_vec', 86.8*[1 1]};      % mains and filter without impedance
    x = [at(85, P85, Pf) {'SimCtrl.T_stop', 0.0261}];  s = ' (switched)';  if only == 'F', x = [x {'Pfc.mode', 5, 'SimCtrl.N_sim', 20}];  s = ' (averaged)'; end            % 20 steps: with 2 the Backward Euler solver acts half a cycle too early
    A = 0.002 + 0.004*(only == 'f');  q = loop_(M, V, [x stiff], Pfc.f_p, A);      % the duty cycle of the switched stage has steps of 0.5 percent, so it needs the larger test signal
    C = check(C, 'F', ['crossover' s], Pfc.f_ci, q.fc, 8, 'Hz');  C = check(C, 'F', ['phase margin' s], Pfc.PM_i, q.PM, 8, 'deg');  C = check(C, 'F', ['gain margin' s], Pfc.GM_i, q.GM, 10, 'dB');
    C = rule(C, 'F', ['phase margin above the target' s], Specs.PM_min, q.PM, q.PM > Specs.PM_min, 'deg');  C = rule(C, 'F', ['gain margin above the target' s], Specs.GM_min, q.GM, q.GM > Specs.GM_min, 'dB');  r.(only) = q;
    if only == 'F', q = loop_(M, V, x, Pfc.f_p, A);  C = rule(C, 'F', 'real mains: smallest distance to the point -1', 0.5, q.dist, q.dist > 0.5, '-');  r.F_real = q; end
end
if any(only == 'G')                                                % voltage loop, averaged stage
    x = [at(230, 106, Pf) {'Pfc.mode', 5, 'Pfc.use_ff', 1, 'AcIn.V_on', 82, 'AcIn.V_off', 75, 'Pfc.P_0', 106}];
    fprintf('G  Load steps 10 %% to 100 %% to 0\n');
    t1 = 0.06;  t2 = 0.21;  y = {'Down.P_t', [0 .0219 .022 t1 t1+1e-5 t2 t2+1e-5 9], 'Down.P_w', Pf*[0 0 .1 .1 1 1 0 0], 'SimCtrl.T_stop', 0.30};  o = go(M, V, [x y]);  t = (0:1e-4:0.30)';  vb = near(o.v_bus, t);  m = movmean(vb, 101);  dip = mean(m(t > .05 & t < .055)) - min(m(t > t1 & t < t2));
    C = check(C, 'G', 'dip of the bus after the load step', Pfc.dV_step, dip, 12, 'V');  j = t > 0.19 & t < 0.205;  pp = max(vb(j) - m(j)) - min(vb(j) - m(j));      % without the slow recovery from the load step
      C = check(C, 'G', 'ripple of the bus at full load', Pfc.dV_100, pp, 8, 'V');
    C = rule(C, 'G', 'bus stays above the stop level of the LLC converter', Down.V_ld_off, min(vb(t > .03)), min(vb(t > .03)) > Down.V_ld_off, 'V');  C = rule(C, 'G', 'load lost: highest bus voltage, no trip', Pfc.V_ovp, max(vb), max(vb) < Pfc.V_ovp && max(o.TRIP.Data) == 0, 'V');
    r.G = struct('dip', dip, 'pp', pp, 'v_min', min(vb(t > .03)), 'v_max', max(vb), 't1', t1, 't2', t2);  save_(o, 'G', {'P_LLC', 'P_cmd', 'v_bus', 'V_ref', 'i_L', 'GATE_EN'}, [0.04 0.30], 5200);
end
if any(only == 'g')                                                % the 100 Hz ripple in the loop, and the mains feedforward
    x = [at(85, P85, Pf) {'Pfc.mode', 5, 'SimCtrl.T_stop', 0.12}];  fprintf('G  With and without the 100 Hz notch\n');
    o = go(M, V, x);  w = mains(o);  save_(o, 'g_with', {'i_ac', 'P_cmd', 'v_bus', 'v_in'}, [0.08 0.12], 3000);  o2 = go(M, V, [x {'Pfc.nb', [1 0 0], 'Pfc.na', [1 0 0]}]);  w2 = mains(o2);  save_(o2, 'g_without', {'i_ac', 'P_cmd', 'v_bus', 'v_in'}, [0.08 0.12], 3000);
    h3 = 100*abs(w2.c(3)/w2.c(1) - w.c(3)/w.c(1));  C = check(C, 'G', 'third harmonic made by the ripple without the notch', Pfc.THD_100, h3, 15, '%');  C = rule(C, 'G', 'THD with the notch is smaller', w2.THD, w.THD, w.THD < w2.THD, '%');
    r.g = struct('THD', w.THD, 'THD_no', w2.THD, 'h3', h3);
    fprintf('G  Mains step 230 V to 115 V\n');  x = [at(230, P230, Pf) {'Pfc.mode', 5, 'Down.P_t', [0 .0219 .022 9], 'AcIn.V_on', 82, 'AcIn.V_off', 75, 'Grid.t_vec', [0 .06 .06001 9], 'Grid.V_vec', [232 232 118.7 118.7], 'SimCtrl.T_stop', 0.16}];
    o = go(M, V, [x {'Pfc.use_ff', 1}]);  o2 = go(M, V, x);  save_(o, 'g_ff', {'v_in', 'V_RMS', 'i_L', 'v_bus', 'P_LLC'}, [0.04 0.16], 5000);  save_(o2, 'g_noff', {'v_in', 'V_RMS', 'i_L', 'v_bus', 'P_LLC'}, [0.04 0.16], 5000);
    a = min(o.v_bus.Data(o.v_bus.Time > .06));  c = min(o2.v_bus.Data(o2.v_bus.Time > .06));  C = rule(C, 'G', 'mains step with feedforward: lowest bus voltage', Down.V_ld_off, a, a > Down.V_ld_off, 'V');  C = rule(C, 'G', 'without feedforward the bus falls deeper', a, c, c < a, 'V');
    r.g.ff = a;  r.g.no_ff = c;
end
if any(only == 'H')                                                % complete start, averaged stage
    fprintf('H  Complete start at 230 V\n');  T = 0.47;
    o = go(M, V, {'Pfc.mode', 5, 'Grid.V_vec', [230 230], 'SimCtrl.T_stop', T});  t = o.v_bus.Time;  vb = o.v_bus.Data;  te = o.PFC_EN.Time(find(o.PFC_EN.Data > .5, 1));  v0 = near(o.v_bus, te);  ti = te + (Specs.Vout_bus - v0)/Pfc.S_ref;
    n = find(o.V_ref.Time > te & o.V_ref.Data > Specs.Vout_bus - 0.5, 1);  C = check(C, 'H', 'end of the soft-start ramp', 1e3*ti, 1e3*o.V_ref.Time(n), 2, 'ms');  C = rule(C, 'H', 'highest bus voltage during the start', Pfc.V_ovp, max(vb), max(vb) < Pfc.V_ovp, 'V');
    j = t > T - .02;  vm = mean(vb(j));  C = check(C, 'H', 'average bus voltage at the end', Specs.Vout_bus, vm, 1.25, 'V');  im = max(o.i_L.Data(t > te));  C = rule(C, 'H', 'highest choke current after the release', Pfc.I_trip, im, im < Pfc.I_trip, 'A');
    r.H = struct('t_run', te, 'v0', v0, 't_ref', o.V_ref.Time(n), 'v_max', max(vb), 'v_end', vm, 'i_max', im);  save_(o, 'H', {'v_in', 'i_ac', 'v_bus', 'V_ref', 'P_cmd', 'PFC_EN', 'K1_ON', 'i_L'}, [0 T], 9000);
end
if any(only == 'h')                                                % the two trips
    fprintf('H  PWM of Q1 stuck at 1\n');  ts = 0.0148;
    o = go(M, V, [at(230, P230, Pf) {'Pfc.t_stuck', ts, 'SimCtrl.T_stop', 0.0152, 'SimCtrl.Ts_log', 0}]);  t = o.i_L.Time;  i = o.i_L.Data;  a = find(t > ts & i > Pfc.I_trip, 1);  t0 = interp1(i(a-1:a), t(a-1:a), Pfc.I_trip);  k = find(o.g_Q1.Time > t0 & o.g_Q1.Data < 1, 1);  td = o.g_Q1.Time(k) - t0;
    C = rule(C, 'H', 'from 26 A to the gate off', Pfc.t_trip*1e9, td*1e9, td <= Pfc.t_trip + 1e-10, 'ns');  C = rule(C, 'H', 'highest current after the trip', Pfc.I_trip + Pfc.dI_over, max(i), max(i) <= Pfc.I_trip + Pfc.dI_over + 0.1, 'A');  j = t > t0 + 1.5e-4;  C = rule(C, 'H', 'the choke is empty after the trip', 0.1, max(i(j)), max(i(j)) < 0.1, 'A');
    r.h = struct('t_s', ts, 't_26', t0 - ts, 't_d', td, 'i_max', max(i), 'v', near(o.v_rect, t0));  save_(o, 'h_i', {'g_Q1', 'i_L', 'v_bus', 'v_sw'}, ts + [-3e-5 1.6e-4], 2500);
    fprintf('H  Full load lost, with and without the pause at 415 V\n');  y = [at(230, P230, Pf) {'Pfc.mode', 5, 'Down.P_t', [0 .0099 .01 .04 .04001 9], 'Down.P_w', Pf*[0 0 1 1 0 0], 'SimCtrl.T_stop', 0.09}];
    o = go(M, V, [y {'Pfc.V_soft', 1e3}]);  o2 = go(M, V, y);  j = find(o.v_bus.Data > Pfc.V_ovp & o.v_bus.Time > .04, 1);  tt = o.v_bus.Time(j) - 0.04;  a = max(o.v_bus.Data);  c = max(o2.v_bus.Data);
    C = rule(C, 'H', 'without the pause: 430 V not before', Pfc.t_430*1e3, tt*1e3, tt > 0.8*Pfc.t_430, 'ms');  C = rule(C, 'H', 'without the pause: the trip latches', 1, max(o.TRIP.Data), max(o.TRIP.Data) == 1, '-');  C = rule(C, 'H', 'with the pause: no trip', Pfc.V_ovp, c, c < Pfc.V_ovp && max(o2.TRIP.Data) == 0, 'V');
    r.h.t_430 = tt;  r.h.v_no = a;  r.h.v_with = c;  save_(o, 'h_v', {'v_bus', 'TRIP', 'GATE_EN', 'i_L'}, [0.03 0.09], 3000);  save_(o2, 'h_p', {'v_bus', 'TRIP', 'GATE_EN', 'i_L'}, [0.03 0.09], 3000);
end
r.checks = cell2struct(C, {'test', 'what', 'hand', 'model', 'tol', 'unit', 'ok'}, 2);  fprintf('%s: %d of %d checks passed\n', only, sum([r.checks.ok]), numel(r.checks));
if upper(only) ~= only, only = [upper(only) '2']; end                  % Windows does not tell T03_results_a from T03_results_A
f = fopen(fullfile(top_(), ['T03_results_' only '.json']), 'w');  fwrite(f, jsonencode(r, 'PrettyPrint', true));  fclose(f);
end

function q = loop_(M, V, x, fp, A)
% Two runs, without and with the test signal. The difference of both leaves only the test signal: what comes back divided by what was sent = loop gain.
o1 = go(M, V, x);  o = go(M, V, [x {'Pfc.A_p', A}]);  Ts = V.SimCtrl.Ts_ctrl;  k = round(0.024/Ts) + (1:130);                       % 130 samples = 2 ms around the crest of the mains
n = round(o.y_1.Time/Ts);  n1 = round(o1.y_1.Time/Ts);  [~, a] = ismember(k, n);  [~, b] = ismember(k, n1);  y = [o.y_1.Data(a) - o1.y_1.Data(b), o.y_2.Data(a) - o1.y_2.Data(b)];  E = exp(-1j*2*pi*fp'*k*Ts);
G = -(E*y(:,1))./(E*y(:,2));  f = fp(:);  dB = 20*log10(abs(G));  ph = unwrap(angle(G))*180/pi;  ph = ph - 360*round((ph(1) + 100)/360);  l = log10(f);
i = find(dB(1:end-1) > 0 & dB(2:end) <= 0, 1, 'last');  fc = 10^interp1(dB(i:i+1), l(i:i+1), 0);  PM = 180 + interp1(l, ph, log10(fc));  GM = NaN;  f1 = NaN;
i = find(ph(1:end-1) > -180 & ph(2:end) <= -180, 1);  if ~isempty(i), f1 = 10^interp1(ph(i:i+1), l(i:i+1), -180);  GM = -interp1(l, dB, log10(f1)); end
q = struct('f', f, 'dB', dB, 'ph', ph, 'fc', fc, 'PM', PM, 'GM', GM, 'f_180', f1, 'dist', min(abs(1 + G)));
end

function r = join_()
r = struct();  C = {};  F = dir(fullfile(top_(), 'T03_results_*.json'));  [~, i] = sort({F.name});
for f = F(i)', p = fullfile(f.folder, f.name);  x = jsondecode(fileread(p));  c = x.checks;  if isstruct(c), c = num2cell(c); end, C = [C; c(:)];  x = rmfield(x, 'checks');  for n = fieldnames(x)', r.(n{1}) = x.(n{1}); end, end %#ok<AGROW>
r.checks = C;  ok = cellfun(@(c) c.ok, C);  fprintf('%d of %d checks passed\n', sum(ok), numel(ok));
f = fopen(fullfile(top_(), 'T03_results.json'), 'w');  fwrite(f, jsonencode(r, 'PrettyPrint', true));  fclose(f);  for f = F', delete(fullfile(f.folder, f.name)); end
end

function p = top_(),  p = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports');  end
function y = near(s, t),  y = interp1(s.Time + (0:numel(s.Time)-1)'*1e-14, double(s.Data(:)), t, 'linear', 'extrap');  end
function m = mean_(t, y),  m = trapz(t, y)/(t(end) - t(1));  end
function [t, y] = win(s, t1),  k = s.Time >= t1 - 1e-9;  t = s.Time(k);  y = double(s.Data(k));  t = t(:);  y = y(:);  end

function c = cyc(o, name, t0)                                          % ripple and average over ten switching cycles around t0
s = o.(name);  k = s.Time > t0 - 7.7e-5 & s.Time <= t0 + 7.7e-5;  t = s.Time(k);  y = double(s.Data(k));  n = floor((t - t(1))*65e3);  p = arrayfun(@(q) max(y(n == q)) - min(y(n == q)), 0:9);  c = struct('pp', median(p), 'av', mean(y));
end

function [f, on, pk] = gate(g, i, t0, w)                               % frequency, on-time and peak current around t0
k = g.Time > t0 - w & g.Time < t0 + w;  t = g.Time(k);  x = g.Data(k) > 1;  y = interp1(i.Time, double(i.Data), t);  n = find(y(2:end-1) >= y(1:end-2) & y(2:end-1) > y(3:end) & y(2:end-1) > 0.6*max(y)) + 1;  up = t(n);  f = 1/mean(diff(up));      % one peak of the current in every cycle; off-pulses near the zero crossing are shorter than the step of the stored gate signal
  on = mean(x(t >= up(1) & t < up(end)))/f;  j = i.Time > t0 - w & i.Time < t0 + w;  pk = max(i.Data(j));
end

function w = mains(o)                                                  % current of the socket, last mains cycle, harmonics in A RMS
T = o.i_ac.Time(end);  t = linspace(T - 0.02, T, 8001)';  i = near(o.i_ac, t);  v = near(o.v_in, t);  f = @(y, n) sqrt(2)*mean_(t, y.*exp(-1j*2*pi*50*n*t));
c = arrayfun(@(n) f(i, n), 1:40);  I = sqrt(mean_(t, i.^2));  P = mean_(t, v.*i);  w = struct('c', c, 'h', abs(c), 'I', I, 'P', P, 'PF', P/(I*sqrt(mean_(t, v.^2))), 'THD', 100*norm(c(2:40))/abs(c(1)));
end

function o = go(M, V, q)
% One run with changed values: {'Struct.field', value, ...}
for i = 1:2:numel(q), n = strsplit(q{i}, '.');  V.(n{1}).(n{2}) = q{i+1}; end
if V.Pfc.mode == 5 && V.SimCtrl.N_sim == 200, V.SimCtrl.N_sim = 2; end
[V.SimCtrl, V.Pfc] = pfc_steps(V.SimCtrl, V.Pfc);  if any(strcmp(q(1:2:end), 'SimCtrl.Ts_log')), V.SimCtrl.Ts_log = V.SimCtrl.Ts_sim; end    % store every solver step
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
fprintf('  %-52s %-5s %9.4g   model %9.4g %-4s  %s\n', c{2}, w, c{3}, c{4}, c{6}, s);
end

function save_(o, name, sig, span, n)
% Waveforms for the guide: the same even time grid for all signals.
t = linspace(span(1), span(2), n)';  T = table(t);
for k = 1:numel(sig), T.(sig{k}) = round(near(o.(sig{k}), t), 5, 'significant'); end
wav = fullfile(top_(), 'T03_waves');  if ~isfolder(wav), mkdir(wav); end
writetable(T, fullfile(wav, [name '.csv']));
end
