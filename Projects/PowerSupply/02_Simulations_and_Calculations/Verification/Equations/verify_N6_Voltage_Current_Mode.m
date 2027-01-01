function o = verify_N6_Voltage_Current_Mode(in, p)
%VERIFY_N6_VOLTAGE_CURRENT_MODE  All equations of the module N6_Voltage_Current_Mode, step by step, without Simulink.
%   in.t  time of every step, s;  signals AUX_OK, FAULT_B, PG, TRIP_ALL, i_L1, i_L2, v_in, v_out
%   p     mask values: a_o, k_ohp, LSB, t_set, V_set, V_omax, S_ref, k_pg, ctrl, K_p_, K_i_, I_lim, K_pv_, K_iv_, b_d, a_d, m_max, V_low, V_big, I_trip, V_bbov, n_trip, en_bb, v_o0, v_480, r_0, x_0, x_0v, m_0, a_tst, f_tst, a_m, f_m, m_s, t_s, Ts, Ts_ctrl
%   o     one column for each block output, with the name of the block
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T06. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'AUX_OK', 'slope', 'm_start', 'current_mode', 'switched_on', 'voltage_mode', 'v_out', 't', 'i_L1', 'i_L2', 'FAULT_B', 'v_in', 'PG', 'TRIP_ALL', 'filter_5us', 'filter_in', 'no_trip', 'divider', 'over_63V', 'over_1', 'over_2', 'fault', 'trip_delay', 'keep', 'latch', 'no_latch', 'both_may', 'RUN_01', 'bench_may', 'TRIP_01', 'EN_01', 't_ctl', 'run_ctl', 'stopped', 'ramp', 'set_point', 'sample_in', 'sample', 'V_ref', 'v_low', 'limit_95', 'test_sine', 'adc_16bit', 'near_set', 'with_test', 'm_step', 'm_sine', 'error', 'm_ratio', 'm_fixed', 'K_p', 'K_i', 'K_pv', 'K_iv', 'K_dv', 'PI', 'PID', 'current_or_fixed', 'I_range', 'm_volt', 'next_i', 'which', 'm_range', 'next_m', 'good', 'OK_01'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
x.filter_5us = (p.a_o)*(p.v_o0/p.a_o);
x.filter_in = (p.a_o)*(p.v_480/p.a_o);
x.trip_delay = zeros(1, p.n_trip) + 0.0;
x.keep = 0;
x.ramp = p.r_0;  r.ramp = 0;
x.K_i = p.x_0;  r.K_i = 0;
x.K_iv = p.x_0v;  r.K_iv = 0;
c.K_dv = {p.b_d*[1 -1], [1 -p.a_d]};
x.K_dv = zeros(2, numel(c.K_dv{1}) - 1);
x.next_i = p.x_0;
x.next_m = p.m_0;

for n = 1:steps
    o.AUX_OK(n) = in.AUX_OK(n);
    o.slope(n) = double(p.S_ref);
    o.m_start(n) = double(p.m_0);
    o.current_mode(n) = double(double(p.ctrl == 2));
    o.switched_on(n) = double(p.en_bb);
    o.voltage_mode(n) = double(double(p.ctrl == 1));
    o.v_out(n) = in.v_out(n);
    o.t(n) = t(n);
    o.i_L1(n) = in.i_L1(n);
    o.i_L2(n) = in.i_L2(n);
    o.FAULT_B(n) = in.FAULT_B(n);
    o.v_in(n) = in.v_in(n);
    o.PG(n) = in.PG(n);
    o.TRIP_ALL(n) = in.TRIP_ALL(n);
    o.filter_5us(n) = (p.a_o)*o.v_out(n) + (1 - (p.a_o))*x.filter_5us;
    o.filter_in(n) = (p.a_o)*o.v_in(n) + (1 - (p.a_o))*x.filter_in;
    o.no_trip(n) = double(~o.TRIP_ALL(n));
    o.divider(n) = (p.k_ohp)*o.filter_5us(n);
    o.over_63V(n) = double(o.v_out(n) > p.V_bbov);
    o.over_1(n) = double(o.i_L1(n) > p.I_trip);
    o.over_2(n) = double(o.i_L2(n) > p.I_trip);
    o.fault(n) = double(o.over_63V(n) || o.over_1(n) || o.over_2(n) || o.FAULT_B(n));
    o.trip_delay(n) = x.trip_delay(end);
    o.keep(n) = x.keep;
    o.latch(n) = double(o.trip_delay(n) || o.keep(n));
    o.no_latch(n) = double(~o.latch(n));
    o.both_may(n) = double(o.no_latch(n) && o.AUX_OK(n) && o.no_trip(n));
    o.RUN_01(n) = o.both_may(n);
    o.bench_may(n) = double(o.both_may(n) && o.PG(n) && o.switched_on(n));
    o.TRIP_01(n) = o.latch(n);
    o.EN_01(n) = o.bench_may(n);
    if hit_1(n)
        o.t_ctl(n) = o.t(n);
        o.run_ctl(n) = o.EN_01(n);
        o.stopped(n) = double(~o.run_ctl(n));
        if o.stopped(n) ~= 0 || r.ramp ~= 0, o.ramp(n) = p.r_0; else, o.ramp(n) = x.ramp; end
        o.set_point(n) = interp1(p.t_set, p.V_set, min(max(o.t_ctl(n), p.t_set(1)), p.t_set(end)));
        o.sample_in(n) = o.filter_in(n);
        o.sample(n) = o.divider(n);
        o.V_ref(n) = min(o.ramp(n), o.set_point(n));
        o.v_low(n) = min(max(o.sample_in(n), p.V_low), p.V_big);
        o.limit_95(n) = (p.k_pg)*o.set_point(n);
        o.test_sine(n) = p.a_tst*sin(2*pi*p.f_tst*t(n) + 0);
        o.adc_16bit(n) = p.LSB*round(o.sample(n)/p.LSB);
        o.near_set(n) = double(o.adc_16bit(n) >= o.limit_95(n));
        o.with_test(n) = o.test_sine(n)+o.adc_16bit(n);
        if t(n) >= p.t_s, o.m_step(n) = p.m_s; else, o.m_step(n) = 0; end
        o.m_sine(n) = p.a_m*sin(2*pi*p.f_m*t(n) + 0);
        o.error(n) = -o.with_test(n)+o.V_ref(n);
        o.m_ratio(n) = o.with_test(n)/o.v_low(n);
        o.m_fixed(n) = o.m_start(n)+o.m_step(n)+o.m_sine(n);
        o.K_p(n) = (p.K_p_)*o.error(n);
        if o.stopped(n) ~= 0 || r.K_i ~= 0, o.K_i(n) = p.x_0; else, o.K_i(n) = x.K_i; end
        o.K_pv(n) = (p.K_pv_)*o.error(n);
        if o.stopped(n) ~= 0 || r.K_iv ~= 0, o.K_iv(n) = p.x_0v; else, o.K_iv(n) = x.K_iv; end
        o.K_dv(n) = (c.K_dv{1}(1)*o.error(n) + sum(c.K_dv{1}(2:end).*x.K_dv(1, :)) - sum(c.K_dv{2}(2:end).*x.K_dv(2, :)))/c.K_dv{2}(1);
        o.PI(n) = o.K_p(n)+o.K_i(n);
        o.PID(n) = o.V_ref(n)+o.K_pv(n)+o.K_iv(n)+o.K_dv(n);
        if o.current_mode(n) ~= 0, o.current_or_fixed(n) = o.m_ratio(n); else, o.current_or_fixed(n) = o.m_fixed(n); end
        o.I_range(n) = min(max(o.PI(n), 0), p.I_lim);
        o.m_volt(n) = o.PID(n)/o.v_low(n);
        o.next_i(n) = x.next_i;
        if o.voltage_mode(n) ~= 0, o.which(n) = o.m_volt(n); else, o.which(n) = o.current_or_fixed(n); end
        o.m_range(n) = min(max(o.which(n), 0), p.m_max);
        o.next_m(n) = x.next_m;
    else
        o.t_ctl(n) = o.t_ctl(n-1);
        o.run_ctl(n) = o.run_ctl(n-1);
        o.stopped(n) = o.stopped(n-1);
        o.ramp(n) = o.ramp(n-1);
        o.set_point(n) = o.set_point(n-1);
        o.sample_in(n) = o.sample_in(n-1);
        o.sample(n) = o.sample(n-1);
        o.V_ref(n) = o.V_ref(n-1);
        o.v_low(n) = o.v_low(n-1);
        o.limit_95(n) = o.limit_95(n-1);
        o.test_sine(n) = o.test_sine(n-1);
        o.adc_16bit(n) = o.adc_16bit(n-1);
        o.near_set(n) = o.near_set(n-1);
        o.with_test(n) = o.with_test(n-1);
        o.m_step(n) = o.m_step(n-1);
        o.m_sine(n) = o.m_sine(n-1);
        o.error(n) = o.error(n-1);
        o.m_ratio(n) = o.m_ratio(n-1);
        o.m_fixed(n) = o.m_fixed(n-1);
        o.K_p(n) = o.K_p(n-1);
        o.K_i(n) = o.K_i(n-1);
        o.K_pv(n) = o.K_pv(n-1);
        o.K_iv(n) = o.K_iv(n-1);
        o.K_dv(n) = o.K_dv(n-1);
        o.PI(n) = o.PI(n-1);
        o.PID(n) = o.PID(n-1);
        o.current_or_fixed(n) = o.current_or_fixed(n-1);
        o.I_range(n) = o.I_range(n-1);
        o.m_volt(n) = o.m_volt(n-1);
        o.next_i(n) = o.next_i(n-1);
        o.which(n) = o.which(n-1);
        o.m_range(n) = o.m_range(n-1);
        o.next_m(n) = o.next_m(n-1);
    end
    o.good(n) = double(o.near_set(n) && o.bench_may(n));
    o.OK_01(n) = o.good(n);
    % states for the next step
    x.filter_5us = o.filter_5us(n);
    x.filter_in = o.filter_in(n);
    x.trip_delay = [o.fault(n), x.trip_delay(1:end-1)];
    x.keep = o.latch(n);
    if hit_1(n)
        x.ramp = min(max(o.ramp(n) + (p.Ts_ctrl)*o.slope(n), 0), p.V_omax);  r.ramp = o.stopped(n);
        x.K_i = min(max(o.K_i(n) + (p.Ts_ctrl)*(p.K_i_)*o.error(n), 0), p.I_lim);  r.K_i = o.stopped(n);
        x.K_iv = min(max(o.K_iv(n) + (p.Ts_ctrl)*(p.K_iv_)*o.error(n), -p.V_omax), p.V_omax);  r.K_iv = o.stopped(n);
        x.K_dv = [o.error(n), x.K_dv(1, 1:end-1); o.K_dv(n), x.K_dv(2, 1:end-1)];
        x.next_i = o.I_range(n);
        x.next_m = o.m_range(n);
    end
end
end
