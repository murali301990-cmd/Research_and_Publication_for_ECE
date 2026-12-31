function o = verify_N5_OVP_Discharge(in, p)
%VERIFY_N5_OVP_DISCHARGE  All equations of the module N5_OVP_Discharge, step by step, without Simulink.
%   in.t  time of every step, s;  signals AC_OK, BUS_OK, PFC_EN, TRIP, v_tap;  potentials of the ports BUS, PGND, V
%   p     mask values: V_cmp, n_trip, R_bl, R_dis_, t_wait, t_dis_, use_dis, V_gate, V_th, R_Q, G_Q, V_bd, R_bd, Ts_sim, Ts_log, Ts_ctrl
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T04. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'one', 'fitted', 'v_tap', 'TRIP', 'BUS_OK', 'over_430V', 'trip_delay', 'keep', 'latch', 'loads_off', 'TRIP_01', 'any_stop', 'STOP_01', 'no_stop', 'PFC_EN', 'AC_OK', 't_off', 'after_300ms', 't_dis', 'below_3s', 'dis_on', 'DIS_01', 'Gate_Driver_D', 'run_ok', 'S2PS_gD', 'RUN_01', 'PS2S_iD'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
x.trip_delay = zeros(1, p.n_trip) + 0.0;
x.keep = 0;
x.t_off = 0;  r.t_off = 0;
x.t_dis = 0;  r.t_dis = 0;
parts = {
    'I_DIS', 'A', 'I_DIS__R_DIS', 'I_DIS__Q_DIS', {}
    'Q_DIS', 'Q', 'I_DIS__Q_DIS', 'PGND', {p.R_Q, p.G_Q, p.V_th, p.V_bd, p.R_bd, p.G_Q}
    'R_BL', 'R', 'BUS', 'PGND', {p.R_bl}
    'R_DIS', 'R', 'BUS', 'I_DIS__R_DIS', {p.R_dis_}
    };
N = circuit_start(parts, {'BUS', 'PGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.one(n) = double(1);
    o.fitted(n) = double(p.use_dis);
    o.v_tap(n) = in.v_tap(n);
    o.TRIP(n) = in.TRIP(n);
    o.BUS_OK(n) = in.BUS_OK(n);
    o.over_430V(n) = double(o.v_tap(n) > p.V_cmp);
    o.trip_delay(n) = x.trip_delay(end);
    o.keep(n) = x.keep;
    o.latch(n) = double(o.trip_delay(n) || o.keep(n));
    o.loads_off(n) = double(~o.BUS_OK(n));
    o.TRIP_01(n) = o.latch(n);
    o.any_stop(n) = double(o.latch(n) || o.TRIP(n));
    o.STOP_01(n) = o.any_stop(n);
    o.no_stop(n) = double(~o.any_stop(n));
    if hit_1(n)
        o.PFC_EN(n) = in.PFC_EN(n);
        o.AC_OK(n) = in.AC_OK(n);
        if o.AC_OK(n) ~= 0 || r.t_off ~= 0, o.t_off(n) = 0; else, o.t_off(n) = x.t_off; end
        o.after_300ms(n) = double(o.t_off(n) > p.t_wait);
        if o.AC_OK(n) ~= 0 || r.t_dis ~= 0, o.t_dis(n) = 0; else, o.t_dis(n) = x.t_dis; end
        o.below_3s(n) = double(o.t_dis(n) < p.t_dis_);
    else
        o.PFC_EN(n) = o.PFC_EN(n-1);
        o.AC_OK(n) = o.AC_OK(n-1);
        o.t_off(n) = o.t_off(n-1);
        o.after_300ms(n) = o.after_300ms(n-1);
        o.t_dis(n) = o.t_dis(n-1);
        o.below_3s(n) = o.below_3s(n-1);
    end
    o.dis_on(n) = double(o.after_300ms(n) && o.fitted(n) && o.loads_off(n) && o.below_3s(n));
    o.DIS_01(n) = o.dis_on(n);
    o.Gate_Driver_D(n) = (p.V_gate)*o.DIS_01(n);
    o.run_ok(n) = double(o.no_stop(n) && o.PFC_EN(n));
    o.S2PS_gD(n) = o.Gate_Driver_D(n);
    o.RUN_01(n) = o.run_ok(n);
    N = circuit_step(N, [in.BUS(n), in.PGND(n)], [0, o.S2PS_gD(n), 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_DIS__I(n, 1) = N.i(1);
    o.PS2S_iD(n) = o.I_DIS__I(n);
    % states for the next step
    x.trip_delay = [o.over_430V(n), x.trip_delay(1:end-1)];
    x.keep = o.latch(n);
    if hit_1(n)
        x.t_off = o.t_off(n) + (p.Ts_ctrl)*o.one(n);  r.t_off = o.AC_OK(n);
        x.t_dis = o.t_dis(n) + (p.Ts_ctrl)*o.DIS_01(n);  r.t_dis = o.AC_OK(n);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
