function o = verify_N3_Precharge_Release(in, p)
%VERIFY_N3_PRECHARGE_RELEASE  All equations of the module N3_Precharge_Release, step by step, without Simulink.
%   in.t  time of every step, s;  signals TRIP_ALL, V_ref, v_bus_m;  potentials of the ports BUS, BUS2, PGND, V
%   p     mask values: V_on, V_set, V_off, R_pre, dV_pre, t_pre, t_fail, t_run, R_K, G_K, V_f, R_f, on_0, R_short, Ts_sim, Ts_log, Ts_ctrl
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T04. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'one', 'v_bus_m', 'V_ref', 'last_dv', 'above_385V', 'set_point_ok', 'above_350V', 'charged', 'may_start', 'last_on', 'not_on', 'wait_10ms', 'keep_fail', 'no_fail', 'TRIP_ALL', 'no_trip', 'last_good', 'start_or_stay', 'bus_good', 'bus_bad', 'BUS_01', 'KP_on', 'KP_01', 'Relay_Driver_P', 't_on', 'after_20ms', 'ready', 'ready_or_on', 'after_50ms', 'too_late', 'PRE_FAIL', 'FAIL_01', 'on_state', 'K2_on', 'run_ab', 'K2_01', 'Relay_Driver_2', 'RUN_01', 'PS2S_iP', 'PS2S_dv'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
x.last_dv = 0;
x.last_on = p.on_0;
x.wait_10ms = zeros(1, round(p.t_run/p.Ts_ctrl)) + p.on_0;
x.keep_fail = 0;
x.last_good = p.on_0;
x.t_on = 0;  r.t_on = 0;
parts = {
    'D_K', 'D', 'PGND', 'BUS2', {p.V_f, p.R_f, 1e-8}
    'I_PRE', 'A', 'I_PRE__R_PRE', 'BUS2', {}
    'K2', 'S', 'BUS', 'BUS2', {p.R_K, p.G_K, 0.5}
    'K_PRE', 'S', 'BUS', 'K_PRE__R_PRE', {p.R_K, p.G_K, 0.5}
    'R_PRE', 'R', 'K_PRE__R_PRE', 'I_PRE__R_PRE', {p.R_pre}
    'R_TEST', 'R', 'BUS2', 'PGND', {p.R_short}
    'V_K2', 'U', 'BUS', 'BUS2', {}
    };
N = circuit_start(parts, {'BUS', 'BUS2', 'PGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.one(n) = double(1);
    if hit_1(n)
        o.v_bus_m(n) = in.v_bus_m(n);
        o.V_ref(n) = in.V_ref(n);
        o.last_dv(n) = x.last_dv;
        o.above_385V(n) = double(o.v_bus_m(n) > p.V_on);
        o.set_point_ok(n) = double(o.V_ref(n) > p.V_set);
        o.above_350V(n) = double(o.v_bus_m(n) > p.V_off);
        o.charged(n) = double(o.last_dv(n) < p.dV_pre);
        o.may_start(n) = double(o.above_385V(n) && o.set_point_ok(n));
        o.last_on(n) = x.last_on;
        o.not_on(n) = double(~o.last_on(n));
        o.wait_10ms(n) = x.wait_10ms(end);
        o.keep_fail(n) = x.keep_fail;
        o.no_fail(n) = double(~o.keep_fail(n));
    else
        o.v_bus_m(n) = o.v_bus_m(n-1);
        o.V_ref(n) = o.V_ref(n-1);
        o.last_dv(n) = o.last_dv(n-1);
        o.above_385V(n) = o.above_385V(n-1);
        o.set_point_ok(n) = o.set_point_ok(n-1);
        o.above_350V(n) = o.above_350V(n-1);
        o.charged(n) = o.charged(n-1);
        o.may_start(n) = o.may_start(n-1);
        o.last_on(n) = o.last_on(n-1);
        o.not_on(n) = o.not_on(n-1);
        o.wait_10ms(n) = o.wait_10ms(n-1);
        o.keep_fail(n) = o.keep_fail(n-1);
        o.no_fail(n) = o.no_fail(n-1);
    end
    o.TRIP_ALL(n) = in.TRIP_ALL(n);
    o.no_trip(n) = double(~o.TRIP_ALL(n));
    o.last_good(n) = x.last_good;
    o.start_or_stay(n) = double(o.last_good(n) || o.may_start(n));
    o.bus_good(n) = double(o.start_or_stay(n) && o.above_350V(n) && o.no_trip(n));
    o.bus_bad(n) = double(~o.bus_good(n));
    o.BUS_01(n) = o.bus_good(n);
    o.KP_on(n) = double(o.bus_good(n) && o.no_fail(n));
    o.KP_01(n) = o.KP_on(n);
    o.Relay_Driver_P(n) = o.KP_01(n);
    if hit_1(n)
        if o.bus_bad(n) ~= 0 || r.t_on ~= 0, o.t_on(n) = 0; else, o.t_on(n) = x.t_on; end
        o.after_20ms(n) = double(o.t_on(n) > p.t_pre);
        o.ready(n) = double(o.charged(n) && o.after_20ms(n));
        o.ready_or_on(n) = double(o.ready(n) || o.last_on(n));
        o.after_50ms(n) = double(o.t_on(n) > p.t_fail);
        o.too_late(n) = double(o.after_50ms(n) && o.not_on(n));
        o.PRE_FAIL(n) = double(o.too_late(n) || o.keep_fail(n));
        o.FAIL_01(n) = o.PRE_FAIL(n);
    else
        o.t_on(n) = o.t_on(n-1);
        o.after_20ms(n) = o.after_20ms(n-1);
        o.ready(n) = o.ready(n-1);
        o.ready_or_on(n) = o.ready_or_on(n-1);
        o.after_50ms(n) = o.after_50ms(n-1);
        o.too_late(n) = o.too_late(n-1);
        o.PRE_FAIL(n) = o.PRE_FAIL(n-1);
        o.FAIL_01(n) = o.FAIL_01(n-1);
    end
    o.on_state(n) = double(o.no_fail(n) && o.ready_or_on(n) && o.bus_good(n));
    o.K2_on(n) = double(o.on_state(n) || o.wait_10ms(n));
    o.run_ab(n) = double(o.on_state(n) && o.wait_10ms(n));
    o.K2_01(n) = o.K2_on(n);
    o.Relay_Driver_2(n) = o.K2_01(n);
    o.RUN_01(n) = o.run_ab(n);
    N = circuit_step(N, [in.BUS(n), in.BUS2(n), in.PGND(n)], [0, 0, o.Relay_Driver_2(n), o.Relay_Driver_P(n), 0, 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_PRE__I(n, 1) = N.i(2);
    o.V_K2__V(n, 1) = N.v(7);
    o.PS2S_iP(n) = o.I_PRE__I(n);
    o.PS2S_dv(n) = o.V_K2__V(n);
    % states for the next step
    if hit_1(n)
        x.last_dv = o.PS2S_dv(n);
        x.last_on = o.on_state(n);
        x.wait_10ms = [o.on_state(n), x.wait_10ms(1:end-1)];
        x.keep_fail = o.PRE_FAIL(n);
    end
    x.last_good = o.bus_good(n);
    if hit_1(n)
        x.t_on = o.t_on(n) + (p.Ts_ctrl)*o.one(n);  r.t_on = o.bus_bad(n);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
