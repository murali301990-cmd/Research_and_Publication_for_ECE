function o = verify_N8_Isolated_Feedback(in, p)
%VERIFY_N8_ISOLATED_FEEDBACK  All equations of the module N8_Isolated_Feedback, step by step, without Simulink.
%   in.t  time of every step, s;  signals AUX_OK, BUS_OK, TRIP_ALL, i_p, v_o48
%   p     mask values: k_o, k_div, a_o, LSB, V_o, S_ref, K_p_, K_i_, b_d, a_d, u_max, k_res, V_skip, fb, n_iso, k_ctr, a_opt, f_osc, f_max, f_min, th_0, V_ovp, I_ocp, n_trip, V_pg, V_pgoff, on_0, u_0, v_0, a_tst, f_tst, Ts, Ts_log, Ts_ctrl
%   o     one column for each block output, with the name of the block
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T05. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'slope', 'f_top', 'f_fixed', 'isolator', 'one_cycle', 'v_o48', 'i_p', 'AUX_OK', 'BUS_OK', 'TRIP_ALL', 'size_i', 'no_trip', 'filter_10us', 'over_62V', 'over_current', 'divider', 'fault', 'trip_delay', 'keep', 'latch', 'TRIP_01', 'no_latch', 'run', 'last_run', 'digital_isolator', 'last_phase', 'run_ctl', 'sample', 'adc_12bit', 'stopped', 'test_sine', 'to_volts', 'V_ref48', 'with_test', 'error', 'above_44V', 'K_p', 'K_i', 'K_d', 'pulses_ok', 'PID', 'u_range', 'CTR_', 'good', 'PG_01', 'enable', 'EN_01', 'optocoupler', 'path', 'u_limits', 'f_range', 'f_llc', 'f_used', 'times_Ts', 'add', 'phase'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
x.filter_10us = (p.a_o)*(p.v_0/p.a_o);
x.trip_delay = zeros(1, p.n_trip) + 0.0;
x.keep = 0;
x.last_run = p.on_0;
x.digital_isolator = zeros(1, p.n_iso) + p.u_0;
x.last_phase = p.th_0;
x.V_ref48 = p.on_0*p.V_o;  r.V_ref48 = 0;
q.above_44V = 0;
x.K_i = p.u_0/p.k_ctr;  r.K_i = 0;
c.K_d = {p.b_d*[1 -1], [1 -p.a_d]};
x.K_d = zeros(2, numel(c.K_d{1}) - 1);
q.pulses_ok = 0;
x.optocoupler = (p.a_opt)*(p.u_0/p.a_opt);

for n = 1:steps
    o.slope(n) = double(p.S_ref);
    o.f_top(n) = double(p.f_max);
    o.f_fixed(n) = double(p.f_osc);
    o.isolator(n) = double(double(p.fb == 1));
    o.one_cycle(n) = double(1);
    o.v_o48(n) = in.v_o48(n);
    o.i_p(n) = in.i_p(n);
    o.AUX_OK(n) = in.AUX_OK(n);
    o.BUS_OK(n) = in.BUS_OK(n);
    o.TRIP_ALL(n) = in.TRIP_ALL(n);
    o.size_i(n) = abs(o.i_p(n));
    o.no_trip(n) = double(~o.TRIP_ALL(n));
    o.filter_10us(n) = (p.a_o)*o.v_o48(n) + (1 - (p.a_o))*x.filter_10us;
    o.over_62V(n) = double(o.v_o48(n) > p.V_ovp);
    o.over_current(n) = double(o.size_i(n) > p.I_ocp);
    o.divider(n) = (p.k_o*p.k_div)*o.filter_10us(n);
    o.fault(n) = double(o.over_62V(n) || o.over_current(n));
    o.trip_delay(n) = x.trip_delay(end);
    o.keep(n) = x.keep;
    o.latch(n) = double(o.trip_delay(n) || o.keep(n));
    o.TRIP_01(n) = o.latch(n);
    o.no_latch(n) = double(~o.latch(n));
    o.run(n) = double(o.no_latch(n) && o.AUX_OK(n) && o.BUS_OK(n) && o.no_trip(n));
    o.last_run(n) = x.last_run;
    o.digital_isolator(n) = x.digital_isolator(end);
    o.last_phase(n) = x.last_phase;
    if hit_1(n)
        o.run_ctl(n) = o.last_run(n);
        o.sample(n) = o.divider(n);
        o.adc_12bit(n) = p.LSB*round(o.sample(n)/p.LSB);
        o.stopped(n) = double(~o.run_ctl(n));
        o.test_sine(n) = p.a_tst*sin(2*pi*p.f_tst*t(n) + 0);
        o.to_volts(n) = (1/p.k_o)*o.adc_12bit(n);
        if o.stopped(n) ~= 0 || r.V_ref48 ~= 0, o.V_ref48(n) = p.on_0*p.V_o; else, o.V_ref48(n) = x.V_ref48; end
        o.with_test(n) = o.test_sine(n)+o.to_volts(n);
        o.error(n) = -o.with_test(n)+o.V_ref48(n);
        if o.to_volts(n) >= p.V_pg, q.above_44V = 1; elseif o.to_volts(n) <= p.V_pgoff, q.above_44V = 0; end,  o.above_44V(n) = q.above_44V*(1) + (1 - q.above_44V)*(0);
        o.K_p(n) = (p.K_p_)*o.error(n);
        if o.stopped(n) ~= 0 || r.K_i ~= 0, o.K_i(n) = p.u_0/p.k_ctr; else, o.K_i(n) = x.K_i; end
        o.K_d(n) = (c.K_d{1}(1)*o.error(n) + sum(c.K_d{1}(2:end).*x.K_d(1, :)) - sum(c.K_d{2}(2:end).*x.K_d(2, :)))/c.K_d{2}(1);
        if o.error(n) >= -0.5*p.V_skip, q.pulses_ok = 1; elseif o.error(n) <= -p.V_skip, q.pulses_ok = 0; end,  o.pulses_ok(n) = q.pulses_ok*(1) + (1 - q.pulses_ok)*(0);
        o.PID(n) = o.K_p(n)+o.K_i(n)+o.K_d(n);
        o.u_range(n) = min(max(o.PID(n), 0), p.u_max*p.k_res);
        o.CTR_(n) = (p.k_ctr)*o.u_range(n);
    else
        o.run_ctl(n) = o.run_ctl(n-1);
        o.sample(n) = o.sample(n-1);
        o.adc_12bit(n) = o.adc_12bit(n-1);
        o.stopped(n) = o.stopped(n-1);
        o.test_sine(n) = o.test_sine(n-1);
        o.to_volts(n) = o.to_volts(n-1);
        o.V_ref48(n) = o.V_ref48(n-1);
        o.with_test(n) = o.with_test(n-1);
        o.error(n) = o.error(n-1);
        o.above_44V(n) = o.above_44V(n-1);
        o.K_p(n) = o.K_p(n-1);
        o.K_i(n) = o.K_i(n-1);
        o.K_d(n) = o.K_d(n-1);
        o.pulses_ok(n) = o.pulses_ok(n-1);
        o.PID(n) = o.PID(n-1);
        o.u_range(n) = o.u_range(n-1);
        o.CTR_(n) = o.CTR_(n-1);
    end
    o.good(n) = double(o.above_44V(n) && o.run(n));
    o.PG_01(n) = o.good(n);
    o.enable(n) = double(o.pulses_ok(n) && o.run(n));
    o.EN_01(n) = o.enable(n);
    o.optocoupler(n) = (p.a_opt)*o.CTR_(n) + (1 - (p.a_opt))*x.optocoupler;
    if o.isolator(n) ~= 0, o.path(n) = o.digital_isolator(n); else, o.path(n) = o.optocoupler(n); end
    o.u_limits(n) = min(max(o.path(n), 0), p.u_max);
    o.f_range(n) = (p.f_max - p.f_min)*o.u_limits(n);
    o.f_llc(n) = -o.f_range(n)+o.f_top(n);
    if o.f_fixed(n) ~= 0, o.f_used(n) = o.f_fixed(n); else, o.f_used(n) = o.f_llc(n); end
    o.times_Ts(n) = (p.Ts)*o.f_used(n);
    o.add(n) = o.last_phase(n)+o.times_Ts(n);
    o.phase(n) = mod(o.add(n), o.one_cycle(n));
    % states for the next step
    x.filter_10us = o.filter_10us(n);
    x.trip_delay = [o.fault(n), x.trip_delay(1:end-1)];
    x.keep = o.latch(n);
    x.last_run = o.run(n);
    x.digital_isolator = [o.u_range(n), x.digital_isolator(1:end-1)];
    x.last_phase = o.phase(n);
    if hit_1(n)
        x.V_ref48 = min(max(o.V_ref48(n) + (p.Ts_ctrl)*o.slope(n), 0), p.V_o);  r.V_ref48 = o.stopped(n);
        x.K_i = min(max(o.K_i(n) + (p.Ts_ctrl)*(p.K_i_)*o.error(n), 0), p.u_max*p.k_res);  r.K_i = o.stopped(n);
        x.K_d = [o.error(n), x.K_d(1, 1:end-1); o.K_d(n), x.K_d(2, 1:end-1)];
    end
    x.optocoupler = o.optocoupler(n);
end
end
