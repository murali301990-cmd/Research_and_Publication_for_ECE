function o = verify_N3_Four_Switch_Modes(in, p)
%VERIFY_N3_FOUR_SWITCH_MODES  All equations of the module N3_Four_Switch_Modes, step by step, without Simulink.
%   in.t  time of every step, s;  signals i_L1, i_L2, i_cmd, m
%   p     mask values: d_t, h_on, h_off, m_up, m_dn, bb, f_bb, th_0, k_mis, ctrl, S_a, I_lim, D_amx, D_bmx, Ts, Ts_log, Ts_ctrl
%   o     one column for each block output, with the name of the block
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T06. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'one', 'f_times_Ts', 'one_cycle', 'peak_mode', 'classic', 'D_Amax', 'D_Bmax', 'm', 'i_cmd', 'from_one', 'distance', 'near_48V', 'm_low', 'm_high', 'one_m', 'boost_region', 'rest', 'D_both', 'buck_region', 'D_A', 'share_Q4', 'ends_A', 'ends_B', 'D_B', 'use_A', 'use_B', 'D_now', 'window_A', 'window_B', 'i_L1', 'i_L2'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
q.near_48V = 0;
q.boost_region = 0;
o.both_A = zeros(steps, 2);
o.i_L = zeros(steps, 2);
o.last_theta = zeros(steps, 2);
x.last_theta = zeros(1, 2) + p.th_0;
o.add = zeros(steps, 2);
o.theta = zeros(steps, 2);
o.to_end = zeros(steps, 2);
o.new_cycle = zeros(steps, 2);
o.split = zeros(steps, 2);
o.slope = zeros(steps, 2);
o.i_ramp = zeros(steps, 2);
o.reached = zeros(steps, 2);
o.over_limit = zeros(steps, 2);
o.trip_A = zeros(steps, 2);
o.trip_B = zeros(steps, 2);
o.end_A = zeros(steps, 2);
o.end_B = zeros(steps, 2);
o.running_A = zeros(steps, 2);
o.running_B = zeros(steps, 2);
o.in_time_A = zeros(steps, 2);
o.last_A = zeros(steps, 2);
x.last_A = zeros(1, 2) + 0;
o.stays_A = zeros(steps, 2);
o.held_A = zeros(steps, 2);
o.in_time_B = zeros(steps, 2);
o.last_B = zeros(steps, 2);
x.last_B = zeros(1, 2) + 0;
o.stays_B = zeros(steps, 2);
o.held_B = zeros(steps, 2);
o.free_A = zeros(steps, 2);
o.free_B = zeros(steps, 2);
o.pulse_A = zeros(steps, 2);
o.pulse_B = zeros(steps, 2);
o.w_A_01 = zeros(steps, 2);
o.w_B_01 = zeros(steps, 2);

for n = 1:steps
    o.one(n) = double(1);
    o.f_times_Ts(n) = double(p.Ts*p.f_bb);
    o.one_cycle(n) = double(1);
    o.peak_mode(n) = double(double(p.ctrl == 2));
    o.classic(n) = double(double(p.bb == 2));
    o.D_Amax(n) = double(p.D_amx);
    o.D_Bmax(n) = double(p.D_bmx);
    if hit_1(n)
        o.m(n) = in.m(n);
        o.i_cmd(n) = in.i_cmd(n);
        o.from_one(n) = o.m(n)-o.one(n);
        o.distance(n) = abs(o.from_one(n));
        if o.distance(n) >= p.h_off, q.near_48V = 1; elseif o.distance(n) <= p.h_on, q.near_48V = 0; end,  o.near_48V(n) = q.near_48V*(0) + (1 - q.near_48V)*(p.d_t);
        o.m_low(n) = min(o.m(n), o.one(n));
        o.m_high(n) = max(o.m(n), o.one(n));
        o.one_m(n) = o.m(n)+o.one(n);
        if o.m(n) >= p.m_up, q.boost_region = 1; elseif o.m(n) <= p.m_dn, q.boost_region = 0; end,  o.boost_region(n) = q.boost_region*(1) + (1 - q.boost_region)*(0);
        o.rest(n) = -o.near_48V(n)+o.one(n);
        o.D_both(n) = o.m(n)/o.one_m(n);
        o.buck_region(n) = double(~o.boost_region(n));
        o.D_A(n) = o.rest(n)*o.m_low(n);
        o.share_Q4(n) = o.rest(n)/o.m_high(n);
        o.ends_A(n) = double(o.buck_region(n) && o.peak_mode(n));
        o.ends_B(n) = double(o.boost_region(n) && o.peak_mode(n));
        o.D_B(n) = -o.share_Q4(n)+o.one(n);
        if o.classic(n) ~= 0, o.use_A(n) = o.D_both(n); else, o.use_A(n) = o.D_A(n); end
        if o.classic(n) ~= 0, o.use_B(n) = o.D_both(n); else, o.use_B(n) = o.D_B(n); end
        if o.buck_region(n) ~= 0, o.D_now(n) = o.use_A(n); else, o.D_now(n) = o.use_B(n); end
        if o.ends_A(n) ~= 0, o.window_A(n) = o.D_Amax(n); else, o.window_A(n) = o.use_A(n); end
        if o.ends_B(n) ~= 0, o.window_B(n) = o.D_Bmax(n); else, o.window_B(n) = o.use_B(n); end
        o.both_A(n, :) = ([1 p.k_mis])*o.window_A(n);
    else
        o.m(n) = o.m(n-1);
        o.i_cmd(n) = o.i_cmd(n-1);
        o.from_one(n) = o.from_one(n-1);
        o.distance(n) = o.distance(n-1);
        o.near_48V(n) = o.near_48V(n-1);
        o.m_low(n) = o.m_low(n-1);
        o.m_high(n) = o.m_high(n-1);
        o.one_m(n) = o.one_m(n-1);
        o.boost_region(n) = o.boost_region(n-1);
        o.rest(n) = o.rest(n-1);
        o.D_both(n) = o.D_both(n-1);
        o.buck_region(n) = o.buck_region(n-1);
        o.D_A(n) = o.D_A(n-1);
        o.share_Q4(n) = o.share_Q4(n-1);
        o.ends_A(n) = o.ends_A(n-1);
        o.ends_B(n) = o.ends_B(n-1);
        o.D_B(n) = o.D_B(n-1);
        o.use_A(n) = o.use_A(n-1);
        o.use_B(n) = o.use_B(n-1);
        o.D_now(n) = o.D_now(n-1);
        o.window_A(n) = o.window_A(n-1);
        o.window_B(n) = o.window_B(n-1);
        o.both_A(n, :) = o.both_A(n-1, :);
    end
    o.i_L1(n) = in.i_L1(n);
    o.i_L2(n) = in.i_L2(n);
    o.i_L(n, :) = [o.i_L1(n), o.i_L2(n)];
    o.last_theta(n, :) = x.last_theta;
    o.add(n, :) = o.last_theta(n, :)+o.f_times_Ts(n);
    o.theta(n, :) = mod(o.add(n, :), o.one_cycle(n));
    o.to_end(n, :) = o.theta(n, :)-o.D_now(n);
    o.new_cycle(n, :) = double(o.theta(n, :) < o.last_theta(n, :));
    o.split(n, :) = o.theta(n, :);
    o.slope(n, :) = (p.S_a)*o.to_end(n, :);
    o.i_ramp(n, :) = o.slope(n, :)+o.i_L(n, :);
    o.reached(n, :) = double(o.i_ramp(n, :) > o.i_cmd(n));
    o.over_limit(n, :) = double(o.i_L(n, :) > p.I_lim);
    o.trip_A(n, :) = double(o.reached(n, :) & o.ends_A(n));
    o.trip_B(n, :) = double(o.reached(n, :) & o.ends_B(n));
    o.end_A(n, :) = double(o.trip_A(n, :) | o.over_limit(n, :));
    o.end_B(n, :) = double(o.trip_B(n, :) | o.over_limit(n, :));
    o.running_A(n, :) = double(~o.new_cycle(n, :));
    o.running_B(n, :) = double(~o.new_cycle(n, :));
    o.in_time_A(n, :) = double(o.theta(n, :) < o.both_A(n, :));
    o.last_A(n, :) = x.last_A;
    o.stays_A(n, :) = double(o.last_A(n, :) & o.running_A(n, :));
    o.held_A(n, :) = double(o.stays_A(n, :) | o.end_A(n, :));
    o.in_time_B(n, :) = double(o.theta(n, :) < o.window_B(n));
    o.last_B(n, :) = x.last_B;
    o.stays_B(n, :) = double(o.last_B(n, :) & o.running_B(n, :));
    o.held_B(n, :) = double(o.stays_B(n, :) | o.end_B(n, :));
    o.free_A(n, :) = double(~o.held_A(n, :));
    o.free_B(n, :) = double(~o.held_B(n, :));
    o.pulse_A(n, :) = double(o.in_time_A(n, :) & o.free_A(n, :));
    o.pulse_B(n, :) = double(o.in_time_B(n, :) & o.free_B(n, :));
    o.w_A_01(n, :) = o.pulse_A(n, :);
    o.w_B_01(n, :) = o.pulse_B(n, :);
    % states for the next step
    x.last_theta = o.theta(n, :);
    x.last_A = o.held_A(n, :);
    x.last_B = o.held_B(n, :);
end
end
