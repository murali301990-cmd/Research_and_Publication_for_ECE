function R = trace_runs_T04()
%TRACE_RUNS_T04  The runs and the moments for the block-by-block tables of topic 4 (used by trace_model.m).
A = evalin('base', 'AcIn');  D = evalin('base', 'Down');  Ts = evalin('base', 'SimCtrl.Ts_ctrl');  h = Ts/200;  Z = A.R_L + A.R_N;  a = Ts/2;
T0 = [0 .0099 .01 9];  S0 = [0 0 1 1];                                                    % the loads start together with the relay K1, the same as in the tests
at = @(v, Pin, Vb, on) {'AcIn.V_on', 10, 'AcIn.V_off', 5, 'AcIn.t_good', 1e-4, 'AcIn.t_pfc', 1e-4, 'Down.V_bus0', Vb, 'Bus.V_out0', on*Vb, 'Bus.on_0', on, 'Grid.V_vec', (v + Pin/v*Z)*[1 1], 'Pfc.P_0', Pin, 'Pfc.use_ff', 0, 'Pfc.V_fix', v, ...
        'Down.P_t', T0, 'Down.P_w', D.P_w(1)*S0, 'Down.P_tA', T0, 'Down.P_wA', D.P_A*S0, 'Down.P_tB', T0, 'Down.P_wB', D.P_B*S0};
avg = {'Pfc.mode', 5, 'SimCtrl.N_sim', 2};  c = @(n, k) n*Ts + k*h;  d = [0 h -h];         % cycle n, solver step k of this cycle; step 0 = middle of the on-time
% run T: the comparator changes in step 44711 after the start
% moments of A: 1-3 on-time, 4-6 off-time, 7 and 8 one cycle earlier (for the average over one cycle), 9 the sampling itself, 10-12 with a current pulse of the LLC converter
R = struct('name', 'A', 'about', '85 V, full load, crest of the mains', 't', [c(975, 30) + d, c(975, 100) + d, c(974, 30), c(974, 31), c(975, 0), c(975, 60) + d], 'dt', h, 'parts', true, 'set', {[at(85, 1089, 400, 1) {'SimCtrl.T_stop', 977*Ts}]});
R(2) = struct('name', 'S', 'about', 'pre-charge of the second rail, 230 V', 't', [.005 + [0 a -a], .021 + [0 a -a], .035 + [0 a -a]], 'dt', a, 'parts', true, 'set', {[at(230, 1055, 400, 0) avg {'SimCtrl.T_stop', 0.036}]});
R(3) = struct('name', 'P', 'about', 'short circuit on the second rail', 't', [.045 .055], 'dt', a, 'parts', true, 'set', {[at(230, 1055, 400, 0) avg {'Bus.R_short', 0.1, 'SimCtrl.T_stop', 0.056}]});
R(4) = struct('name', 'T', 'about', 'converter B feeds back 500 W, the bus reaches 430 V', 't', (44711 + (-4:9))*h, 'dt', h, 'parts', false, 'set', {[at(230, 10, 428, 1) avg {'Pfc.V_ovp', 1e3, 'Pfc.V_soft', 1e3, 'SimCtrl.N_sim', 200, 'Down.P_w', 0*S0, 'Down.P_wA', 0*S0, 'Down.P_tB', [0 .002 .002001 9], 'Down.P_wB', -500*[0 0 1 1], 'SimCtrl.T_stop', 0.0036}]});
R(5) = struct('name', 'F', 'about', 'plug pulled at full load, active discharge', 't', [.31 + [0 a -a], .36 + [0 a -a]], 'dt', a, 'parts', true, 'set', {[at(230, 1055, 400, 1) avg {'Grid.t_plug', [0 .02 .02001 9], 'Grid.plug', [1 1 0 0], 'SimCtrl.T_stop', 0.361}]});
end
