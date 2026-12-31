function R = trace_runs_T03()
%TRACE_RUNS_T03  The runs and the moments for the block-by-block tables of topic 3 (used by trace_model.m).
A = evalin('base', 'AcIn');  Sp = evalin('base', 'Specs');  P = evalin('base', 'Pfc');  Ts = evalin('base', 'SimCtrl.Ts_ctrl');  h = Ts/200;  Z = A.R_L + A.R_N;
at = @(v, Pin, Pl) {'AcIn.V_on', 10, 'AcIn.V_off', 5, 'AcIn.t_good', 1e-4, 'AcIn.t_pfc', 1e-4, 'Down.V_bus0', Sp.Vout_bus, 'Grid.V_vec', (v + Pin/v*Z)*[1 1], ...
                    'Pfc.P_0', Pin, 'Pfc.use_ff', 0, 'Pfc.V_fix', v, 'Down.P_t', [0 .0099 .01 9], 'Down.P_w', Pl*[0 0 1 1], 'Pfc.t_m', 0.01, 'SimCtrl.T_stop', 991*Ts};      % the same start as in the tests
c = @(n, k) n*Ts + k*h;  d = [0 h -h];                                                    % cycle n, solver step k of this cycle; step 0 = middle of the on-time
% moments of A, D: 1-3 on-time, 4-6 off-time, 7 next cycle, 8 cycle before, 9 to 12 steps of the voltage loop, 13 the sampling itself
m = @(n) [c(n, 30) + d, c(n, 100) + d, c(n+1, 30), c(n-1, 30), c(980, 30), c(990, 30), c(970, 30), c(960, 30), c(n, 0)];
R = struct('name', 'A', 'about', 'boost stage, 85 V, full load, crest of the mains', 't', m(975), 'dt', h, 'parts', true, 'set', {at(85, 1089, Sp.P_bus)});
R(2) = struct('name', 'M', 'about', 'averaged boost stage, 85 V, full load, crest of the mains', 't', [975*Ts + [0 1 -1]*Ts/2], 'dt', Ts/2, 'parts', true, 'set', {[at(85, 1089, Sp.P_bus) {'Pfc.mode', 5, 'SimCtrl.N_sim', 2}]});
R(3) = struct('name', 'C', 'about', 'critical conduction, 85 V, 250 W, crest of the mains', 't', [reshape(0.015 + (0:7)*2.5e-6 + d', 1, []), 0.015 + 7.7e-6 + (0:14)*h], 'dt', h, 'parts', true, 'set', {[at(85, P.P_3, 0.955*P.P_3) {'Pfc.mode', 2}]});
R(4) = struct('name', 'D', 'about', 'two phases, 85 V, full load, crest of the mains', 't', m(975), 'dt', h, 'parts', true, 'set', {[at(85, 1089, Sp.P_bus) {'Pfc.mode', 3}]});
R(5) = struct('name', 'E', 'about', 'totem pole, 85 V, full load, crest of the mains, L positive', 't', [c(1625, 30) + d, c(1625, 100) + d, c(1625, 60:85)], 'dt', h, 'parts', true, 'set', {[at(85, 1068, Sp.P_bus) {'Pfc.mode', 4, 'Fe.mode', 0, 'SimCtrl.T_stop', 1627*Ts}]});
R(6) = struct('name', 'T', 'about', 'PWM of Q1 stuck at 1, 230 V, full load', 't', 0.0148 + [-1e-5 2e-5 26.6e-6 + (0:15)*h 1e-4], 'dt', h, 'parts', false, 'set', {[at(230, 1055, Sp.P_bus) {'Pfc.t_stuck', 0.0148, 'SimCtrl.T_stop', 0.0150}]});
R(7) = struct('name', 'S', 'about', 'soft start, load, load lost, averaged stage, 230 V', 't', [.005 .02 .02+Ts .055 .070 .070+Ts], 'dt', Ts/2, 'parts', false, 'set', {[at(230, 0, Sp.P_bus) {'Pfc.mode', 5, 'SimCtrl.N_sim', 2, 'Pfc.use_ff', 1, 'AcIn.V_on', 82, 'AcIn.V_off', 75, 'Down.V_bus0', 325, 'Down.P_t', [0 .04 .04001 .06 .06001 9], 'Down.P_w', Sp.P_bus*[0 0 1 1 0 0], 'SimCtrl.T_stop', 0.075}]});
end
