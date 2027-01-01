function R = trace_runs_T05()
%TRACE_RUNS_T05  The runs and the moments for the block-by-block tables of topic 5 (used by trace_model.m).
%   Every moment has ten times: the moment itself, and then 1 step, the dead time, 4, 20 and 26 steps, one bus step, one controller step, one and two steps of the voltage loop earlier.
I = evalin('base', 'Iso');  S = evalin('base', 'SimCtrl');  uf = @(f) (I.f_max - f)/(I.f_max - I.f_min);  u = [uf(I.f_nom) I.D_2 I.D_3 I.D_4 I.D_5 uf(I.f_nom)];  Tv = 1.5384615384615384e-4;
f = @(k, T) {'Iso.mode', k, 'Down.V_bus0', 400, 'Bus.V_out0', 400, 'Bus.on_0', 1, 'Bus.V_set', -1, 'Bus.V_off', 290, 'Up.t_ac', 5e-5, 'Up.t_pfc', 7e-5, 'Iso.on_0', 1, 'Iso.v_0', 48, 'Iso.v_a0', I.V_a, 'Iso.v_cl0', I.V_clr, ...
        'Iso.u_a0', I.I_apk/I.K_opt, 'Iso.v_cr0', 200, 'Iso.u_0', u(k), 'Iso.t_m', 1e-4, 'SimCtrl.T_stop', T};
at = @(t, k) reshape([t(:) - [0 1 I.n_dead(k) 4 20 26]*I.Ts(k), t(:) - S.Ts_sim, t(:) - S.Ts_ctrl, t(:) - Tv, t(:) - 2*Tv].', 1, []);
h = I.Ts(1);  t0 = 2*Tv;  cyc = @(c, p) t0 + round((c + p)*520)*h;                                                     % fixed frequency: t0 is 30.77 cycles after the start, so the phase there is 0.769
R = struct('name', 'A', 'about', 'LLC converter, full load', 't', at(t0 + [0 60 150 330 480 49 240 241 242 90]*h, 1), 'dt', h, 'parts', true, 'set', {f(1, 3.25e-4)});
R(2) = struct('name', 'C', 'about', 'two-switch forward converter, full load', 't', at(cyc([.231 .231], [.2 .5]), 2), 'dt', h, 'parts', true, 'set', {f(2, 3.25e-4)});
R(3) = struct('name', 'D', 'about', 'full bridge, full load', 't', at(cyc([.231 .231 .231], [.2 .45 .7]), 4), 'dt', h, 'parts', true, 'set', {f(4, 3.25e-4)});
R(4) = struct('name', 'B', 'about', 'half bridge, full load', 't', at(cyc([.231 .231], [.2 .7]), 3), 'dt', h, 'parts', true, 'set', {f(3, 3.25e-4)});
R(5) = struct('name', 'E', 'about', 'phase-shifted bridge, full load', 't', at(cyc([.231 .231 .231], [.2 .45 .7]), 5), 'dt', h, 'parts', true, 'set', {f(5, 3.25e-4)});
R(6) = struct('name', 'G', 'about', 'averaged stage, full load', 't', at([160 165]*Tv, 6), 'dt', I.Ts(6), 'parts', true, 'set', {[f(6, .026) {'Iso.fb', 2, 'Iso.k_res', 2, 'Pfc.P_0', I.P_o/0.98}]});
R(7) = struct('name', 'H', 'about', 'short circuit on the 48 V bus', 't', at(2.0e-4 + [-10 460 480 900]*h, 1), 'dt', h, 'parts', false, 'set', {[f(1, 2.3e-4) {'Down.t_sc', 2.0e-4}]});
end
