function R = trace_runs_T06()
%TRACE_RUNS_T06  The runs and the moments for the block-by-block tables of topic 6 (used by trace_model.m).
%   Every moment has ten times: the moment itself, and then 1 step, the dead time, 4, 20 and 26 steps, one bus step, one controller step, two and three controller steps earlier.
D = evalin('base', 'Dc');  S = evalin('base', 'SimCtrl');  W = evalin('base', 'Down');  h = D.Ts;  n = round(1/(D.f_bb*h));       % n: solver steps in one cycle; cycle 30 starts together with a step of the controller
at = @(t) reshape([t(:) - [0 1 D.n_dead 4 20 26]*h, t(:) - S.Ts_sim, t(:) - [1 2 3]*S.Ts_ctrl].', 1, []);  cyc = @(c, p) (c*n + round(p*n))*h;
warm = @(v, i, T) warm_(D, v, i, T);  bat = @(soc, i) {'Down.soc_0', soc, 'Dc.v_pk0', interp1(W.soc, W.V_oc, soc) + D.R_pk*i, 'Dc.m_b0', (interp1(W.soc, W.V_oc, soc) + D.R_pk*i)/D.V_i, 'Dc.i_B0', i};
R = struct('name', 'A', 'about', 'bench 24 V, 20 A in current mode; the pack is charged', 't', at(cyc(30, [.2 .5 .75 0 .52])), 'dt', h, 'parts', true, 'set', {[warm(24, 20, 2.5e-4) bat(0.5, 4) {'Dc.t_m', 1e-4}]});
R(2) = struct('name', 'B', 'about', 'bench 60 V, 10 A in current mode; no mains, the pack holds the bus', 't', at(cyc(30, [.1 .4 .75 0])), 'dt', h, 'parts', true, 'set', {[warm(60, 10, 2.5e-4) bat(0.5, -17) {'Dc.t_m', 1e-4, 'Up.t_off', 0, 'Up.v_48', 45.9, 'Dc.x_b0', -15.6}]});
R(3) = struct('name', 'C', 'about', 'bench 48 V, 12.5 A in voltage mode, both legs switch; the pack is charged at 55.2 V', 't', at(cyc(30, [.05 .5 .96 0])), 'dt', h, 'parts', true, 'set', {[warm(48, 12.5, 2.5e-4) bat(0.983, 2.5) {'Dc.t_m', 1e-4, 'Dc.ctrl', 1, 'Dc.x_cv0', 2.5}]});
R(4) = struct('name', 'F', 'about', 'overvoltage trip: the set point goes to 66 V, above the limit', 't', at((2530 + [-40 -26 -10 0 900])*h), 'dt', h, 'parts', false, 'set', {[warm(62.5, 5, 2e-4) {'Dc.V_set', [66 66], 'Dc.V_omax', 66, 'Dc.r_0', 66, 'Dc.en_bat', 0}]});
R(5) = struct('name', 'H', 'about', 'the pack becomes full, limit 2 A, timer 31 us', 't', at((1:4)*S.Ts_ctrl), 'dt', h, 'parts', false, 'set', {{'SimCtrl.T_stop', 6e-4, 'Dc.en_bb', 0, 'Down.I_bb', [0 0], 'Down.soc_0', 0.985, 'Dc.v_pk0', 55.44, 'Dc.m_b0', 55.44/D.V_i, 'Dc.i_B0', 2, 'Dc.x_cv0', 2, 'Dc.I_end', 2, 'Dc.t_full', 3.1e-5}});
end

function q = warm_(D, v, i, T)                                         % the same start as in test_T06_DC_DC_Conversion.m
p = dc_point(D, v, i);  lo = p.I_L - p.dI/2;  if p.up, d = p.dB; else, d = p.dA; end, if d > 0.5, i2 = lo + p.dI*0.5/d; else, i2 = lo + p.dI*(1 - (0.5 - d)/(1 - d)); end
q = {'SimCtrl.T_stop', T, 'Dc.v_o0', v, 'Dc.r_0', D.V_omax, 'Dc.V_set', [v v], 'Down.I_bb', [i i], 'Dc.m_0', p.m, 'Dc.i_L0', [lo i2], 'Dc.x_0', p.I_L + p.dI/2, 'Dc.x_0v', p.m*D.V_i - v};
end
