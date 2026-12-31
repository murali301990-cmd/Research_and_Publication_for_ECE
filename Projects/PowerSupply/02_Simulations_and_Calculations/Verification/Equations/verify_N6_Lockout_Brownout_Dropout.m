function o = verify_N6_Lockout_Brownout_Dropout(in, p)
%VERIFY_N6_LOCKOUT_BROWNOUT_DROPOUT  All equations of the module N6_Lockout_Brownout_Dropout, step by step, without Simulink.
%   in.t  time of every step, s;  signals V_RMS, half_wave, v_ac
%   p     mask values: V_live, t_lost, t_nozc, V_on, V_off, V_hi, V_hi_ok, t_good, t_pfc, Ts_ctrl
%   o     one column for each block output, with the name of the block
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T01. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'one_a', 'one_b', 'one_c', 'one_d', 'v_ac', 'half_wave', 'size', 'above_V_live', 'Dropout_timer', 'Unplug_timer', 'not_lost', 'has_crossings', 'last_half_wave', 'crossing', 'last_K1', 'V_RMS', 'Brownout_82_75', 'Too_high_275_270', 'AC_GOOD', 'not_good', 'Good_timer', 'good_200ms', 'ok', 'at_crossing', 'K1', 'K1_off', 'Relay_timer', 'closed_20ms', 'run', 'num_1', 'num_2', 'num_3'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
hit_2 = is_step(t, 0.00015384615384615382);  % steps of the blocks with sample time 153.846 us
x.Dropout_timer = 0;  r.Dropout_timer = 0;
x.Unplug_timer = 0;  r.Unplug_timer = 0;
x.last_half_wave = 0;
x.last_K1 = 0;
q.Brownout_82_75 = 0;
q.Too_high_275_270 = 0;
x.Good_timer = 0;  r.Good_timer = 0;
x.Relay_timer = 0;  r.Relay_timer = 0;

for n = 1:steps
    o.one_a(n) = double(1);
    o.one_b(n) = double(1);
    o.one_c(n) = double(1);
    o.one_d(n) = double(1);
    if hit_1(n)
        o.v_ac(n) = in.v_ac(n);
        o.half_wave(n) = in.half_wave(n);
        o.size(n) = abs(o.v_ac(n));
        o.above_V_live(n) = double(o.size(n) > p.V_live);
        if o.above_V_live(n) ~= 0 || r.Dropout_timer ~= 0, o.Dropout_timer(n) = 0; else, o.Dropout_timer(n) = x.Dropout_timer; end
        if n > 1 && o.half_wave(n) ~= r.Unplug_timer, o.Unplug_timer(n) = 0; else, o.Unplug_timer(n) = x.Unplug_timer; end
        o.not_lost(n) = double(o.Dropout_timer(n) < p.t_lost);
        o.has_crossings(n) = double(o.Unplug_timer(n) < p.t_nozc);
        o.last_half_wave(n) = x.last_half_wave;
        o.crossing(n) = double(o.half_wave(n) ~= o.last_half_wave(n));
        o.last_K1(n) = x.last_K1;
    else
        o.v_ac(n) = o.v_ac(n-1);
        o.half_wave(n) = o.half_wave(n-1);
        o.size(n) = o.size(n-1);
        o.above_V_live(n) = o.above_V_live(n-1);
        o.Dropout_timer(n) = o.Dropout_timer(n-1);
        o.Unplug_timer(n) = o.Unplug_timer(n-1);
        o.not_lost(n) = o.not_lost(n-1);
        o.has_crossings(n) = o.has_crossings(n-1);
        o.last_half_wave(n) = o.last_half_wave(n-1);
        o.crossing(n) = o.crossing(n-1);
        o.last_K1(n) = o.last_K1(n-1);
    end
    if hit_2(n)
        o.V_RMS(n) = in.V_RMS(n);
        if o.V_RMS(n) >= p.V_on, q.Brownout_82_75 = 1; elseif o.V_RMS(n) <= p.V_off, q.Brownout_82_75 = 0; end,  o.Brownout_82_75(n) = q.Brownout_82_75*(1) + (1 - q.Brownout_82_75)*(0);
        if o.V_RMS(n) >= p.V_hi, q.Too_high_275_270 = 1; elseif o.V_RMS(n) <= p.V_hi_ok, q.Too_high_275_270 = 0; end,  o.Too_high_275_270(n) = q.Too_high_275_270*(0) + (1 - q.Too_high_275_270)*(1);
    else
        o.V_RMS(n) = o.V_RMS(n-1);
        o.Brownout_82_75(n) = o.Brownout_82_75(n-1);
        o.Too_high_275_270(n) = o.Too_high_275_270(n-1);
    end
    if hit_1(n)
        o.AC_GOOD(n) = double(o.not_lost(n) && o.has_crossings(n) && o.Brownout_82_75(n) && o.Too_high_275_270(n));
        o.not_good(n) = double(~o.AC_GOOD(n));
        if o.not_good(n) ~= 0 || r.Good_timer ~= 0, o.Good_timer(n) = 0; else, o.Good_timer(n) = x.Good_timer; end
        o.good_200ms(n) = double(o.Good_timer(n) >= p.t_good);
        o.ok(n) = double(o.good_200ms(n) && o.AC_GOOD(n));
        if o.crossing(n) ~= 0, o.at_crossing(n) = o.ok(n); else, o.at_crossing(n) = o.last_K1(n); end
        o.K1(n) = double(o.ok(n) && o.at_crossing(n));
        o.K1_off(n) = double(~o.K1(n));
        if o.K1_off(n) ~= 0 || r.Relay_timer ~= 0, o.Relay_timer(n) = 0; else, o.Relay_timer(n) = x.Relay_timer; end
        o.closed_20ms(n) = double(o.Relay_timer(n) >= p.t_pfc);
        o.run(n) = double(o.closed_20ms(n) && o.K1(n));
        o.num_1(n) = o.ok(n);
        o.num_2(n) = o.K1(n);
        o.num_3(n) = o.run(n);
    else
        o.AC_GOOD(n) = o.AC_GOOD(n-1);
        o.not_good(n) = o.not_good(n-1);
        o.Good_timer(n) = o.Good_timer(n-1);
        o.good_200ms(n) = o.good_200ms(n-1);
        o.ok(n) = o.ok(n-1);
        o.at_crossing(n) = o.at_crossing(n-1);
        o.K1(n) = o.K1(n-1);
        o.K1_off(n) = o.K1_off(n-1);
        o.Relay_timer(n) = o.Relay_timer(n-1);
        o.closed_20ms(n) = o.closed_20ms(n-1);
        o.run(n) = o.run(n-1);
        o.num_1(n) = o.num_1(n-1);
        o.num_2(n) = o.num_2(n-1);
        o.num_3(n) = o.num_3(n-1);
    end
    % states for the next step
    if hit_1(n)
        x.Dropout_timer = o.Dropout_timer(n) + (p.Ts_ctrl)*o.one_a(n);  r.Dropout_timer = o.above_V_live(n);
        x.Unplug_timer = o.Unplug_timer(n) + (p.Ts_ctrl)*o.one_b(n);  r.Unplug_timer = o.half_wave(n);
        x.last_half_wave = o.half_wave(n);
        x.last_K1 = o.K1(n);
        x.Good_timer = o.Good_timer(n) + (p.Ts_ctrl)*o.one_c(n);  r.Good_timer = o.not_good(n);
        x.Relay_timer = o.Relay_timer(n) + (p.Ts_ctrl)*o.one_d(n);  r.Relay_timer = o.K1_off(n);
    end
end
end
