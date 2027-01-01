function o = verify_N7_CC_CV_Charging(in, p)
%VERIFY_N7_CC_CV_CHARGING  All equations of the module N7_CC_CV_Charging, step by step, without Simulink.
%   in.t  time of every step, s;  signals BAT_OK, P_oth, RUN, i_Lb, i_out, i_pk, q_B, v_in, v_out, v_pk
%   p     mask values: I_bcc, P_chg, P_tot, eta_be, V_cv, K_pu, K_iu, I_end, t_full, V_re, V_ups, K_pb, K_ib, V_pklo, K_t, aw, u_far, x_cv0, x_b0, K_pc_, K_ic_, I_blim, u_Lm, m_max, m_b0, V_low, V_big, I_btr, V_pkov, en_bat, Ts_ctrl
%   o     one column for each block output, with the name of the block
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T06. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'BAT_OK', 'V_full', 'V_hold', 'switched_on', 'P_total', 'I_cc', 'one', 'v_pk', 'v_in', 'P_oth', 'v_out', 'i_out', 'i_pk', 'i_Lb', 'RUN', 'P_bench', 'release', 'EN_01', 'size_i', 'over_24A', 'over_60V', 'fault', 'FAULT_01', 'q_B', 's_v_pk', 's_v_in', 's_i_pk', 's_i_Lb', 'last_q', 's_oth', 's_bench', 'room_cv', 'room_bus', 'with_loss', 'run_ctl', 'P_cv', 'I_cv', 'P_bus', 'I_bus', 'P_free', 'stopped', 'P_allowed', 'v_low', 'x_cv', 'x_bus', 'i_power', 'has_charge', 'u_cv', 'u_bus', 'may_give', 'small_i', 'bus_low', 'K_ic', 'below_re', 'stay', 'was_full', 'charge', 'charge_01', 'i_cc', 'smallest', 'i_ref', 'behind_cv', 'follow_cv', 'push_cv', 'behind_bus', 'follow_bus', 'push_bus', 'bus_now', 'to_choke', 'cv_now', 'i_limit', 'nearly', 'e_i', 'not_yet', 'timer', 'K_pc', 'long_enough', 'v_ahead', 'ratio', 'last_full', 'set_full', 'full', 'm_range', 'next_m', 'FULL_01'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
x.last_q = 1;
x.x_cv = p.x_cv0;  r.x_cv = 0;
x.x_bus = p.x_b0;  r.x_bus = 0;
x.K_ic = 0;  r.K_ic = 0;
x.was_full = 0;
x.timer = 0;  r.timer = 0;
x.last_full = 0;
x.next_m = p.m_b0;

for n = 1:steps
    o.BAT_OK(n) = in.BAT_OK(n);
    o.V_full(n) = double(p.V_cv);
    o.V_hold(n) = double(p.V_ups);
    o.switched_on(n) = double(p.en_bat);
    o.P_total(n) = double(p.P_tot);
    o.I_cc(n) = double(p.I_bcc);
    o.one(n) = double(1);
    o.v_pk(n) = in.v_pk(n);
    o.v_in(n) = in.v_in(n);
    o.P_oth(n) = in.P_oth(n);
    o.v_out(n) = in.v_out(n);
    o.i_out(n) = in.i_out(n);
    o.i_pk(n) = in.i_pk(n);
    o.i_Lb(n) = in.i_Lb(n);
    o.RUN(n) = in.RUN(n);
    o.P_bench(n) = o.v_out(n)*o.i_out(n);
    o.release(n) = double(o.BAT_OK(n) && o.RUN(n) && o.switched_on(n));
    o.EN_01(n) = o.release(n);
    o.size_i(n) = abs(o.i_Lb(n));
    o.over_24A(n) = double(o.size_i(n) > p.I_btr);
    o.over_60V(n) = double(o.v_pk(n) > p.V_pkov);
    o.fault(n) = double(o.over_24A(n) || o.over_60V(n));
    o.FAULT_01(n) = o.fault(n);
    if hit_1(n)
        o.q_B(n) = in.q_B(n);
        o.s_v_pk(n) = o.v_pk(n);
        o.s_v_in(n) = o.v_in(n);
        o.s_i_pk(n) = o.i_pk(n);
        o.s_i_Lb(n) = o.i_Lb(n);
        o.last_q(n) = x.last_q;
        o.s_oth(n) = o.P_oth(n);
        o.s_bench(n) = o.P_bench(n);
        o.room_cv(n) = o.V_full(n)-o.s_v_pk(n);
        o.room_bus(n) = o.s_v_in(n)-o.V_hold(n);
        o.with_loss(n) = (1/p.eta_be)*o.s_bench(n);
        o.run_ctl(n) = o.EN_01(n);
        o.P_cv(n) = (p.K_pu)*o.room_cv(n);
        o.I_cv(n) = (p.K_iu)*o.room_cv(n);
        o.P_bus(n) = (p.K_pb)*o.room_bus(n);
        o.I_bus(n) = (p.K_ib)*o.room_bus(n);
        o.P_free(n) = o.P_total(n)-o.s_oth(n)-o.with_loss(n);
        o.stopped(n) = double(~o.run_ctl(n));
        o.P_allowed(n) = min(max(o.P_free(n), 0), p.P_chg);
        o.v_low(n) = min(max(o.s_v_pk(n), p.V_low), p.V_big);
        if o.stopped(n) ~= 0 || r.x_cv ~= 0, o.x_cv(n) = p.x_cv0; else, o.x_cv(n) = x.x_cv; end
        if o.stopped(n) ~= 0 || r.x_bus ~= 0, o.x_bus(n) = p.x_b0; else, o.x_bus(n) = x.x_bus; end
        o.i_power(n) = o.P_allowed(n)/o.v_low(n);
        o.has_charge(n) = double(o.s_v_pk(n) > p.V_pklo);
        o.u_cv(n) = o.P_cv(n)+o.x_cv(n);
        o.u_bus(n) = o.P_bus(n)+o.x_bus(n);
        o.may_give(n) = (-p.I_blim)*o.has_charge(n);
        o.small_i(n) = double(o.s_i_pk(n) < p.I_end);
        o.bus_low(n) = min(max(o.s_v_in(n), p.V_low), p.V_big);
        if o.stopped(n) ~= 0 || r.K_ic ~= 0, o.K_ic(n) = 0; else, o.K_ic(n) = x.K_ic; end
        o.below_re(n) = double(o.s_v_pk(n) < p.V_re);
        o.stay(n) = double(~o.below_re(n));
        o.was_full(n) = x.was_full;
        o.charge(n) = double(~o.was_full(n));
        o.charge_01(n) = o.charge(n);
        o.i_cc(n) = o.I_cc(n)*o.charge_01(n);
        o.smallest(n) = min([o.u_cv(n), o.u_bus(n), o.i_power(n), o.i_cc(n)]);
        o.i_ref(n) = max(o.smallest(n), o.may_give(n));
        o.behind_cv(n) = o.i_ref(n)-o.u_cv(n);
        o.follow_cv(n) = (p.K_t*p.aw)*o.behind_cv(n);
        o.push_cv(n) = o.I_cv(n)+o.follow_cv(n);
        o.behind_bus(n) = o.i_ref(n)-o.u_bus(n);
        o.follow_bus(n) = (p.K_t*p.aw)*o.behind_bus(n);
        o.push_bus(n) = o.I_bus(n)+o.follow_bus(n);
        o.bus_now(n) = double(o.u_bus(n) <= o.i_ref(n));
        o.to_choke(n) = o.i_ref(n)/o.last_q(n);
        o.cv_now(n) = double(o.u_cv(n) <= o.i_ref(n));
        o.i_limit(n) = min(max(o.to_choke(n), -p.I_blim), p.I_blim);
        o.nearly(n) = double(o.cv_now(n) && o.small_i(n));
        o.e_i(n) = o.i_limit(n)-o.s_i_Lb(n);
        o.not_yet(n) = double(~o.nearly(n));
        if o.not_yet(n) ~= 0 || r.timer ~= 0, o.timer(n) = 0; else, o.timer(n) = x.timer; end
        o.K_pc(n) = (p.K_pc_)*o.e_i(n);
        o.long_enough(n) = double(o.timer(n) >= p.t_full);
        o.v_ahead(n) = o.s_v_pk(n)+o.K_pc(n)+o.K_ic(n);
        o.ratio(n) = o.v_ahead(n)/o.bus_low(n);
        o.last_full(n) = x.last_full;
        o.set_full(n) = double(o.long_enough(n) || o.last_full(n));
        o.full(n) = double(o.set_full(n) && o.stay(n));
        o.m_range(n) = min(max(o.ratio(n), 0), p.m_max);
        o.next_m(n) = x.next_m;
        o.FULL_01(n) = o.full(n);
    else
        o.q_B(n) = o.q_B(n-1);
        o.s_v_pk(n) = o.s_v_pk(n-1);
        o.s_v_in(n) = o.s_v_in(n-1);
        o.s_i_pk(n) = o.s_i_pk(n-1);
        o.s_i_Lb(n) = o.s_i_Lb(n-1);
        o.last_q(n) = o.last_q(n-1);
        o.s_oth(n) = o.s_oth(n-1);
        o.s_bench(n) = o.s_bench(n-1);
        o.room_cv(n) = o.room_cv(n-1);
        o.room_bus(n) = o.room_bus(n-1);
        o.with_loss(n) = o.with_loss(n-1);
        o.run_ctl(n) = o.run_ctl(n-1);
        o.P_cv(n) = o.P_cv(n-1);
        o.I_cv(n) = o.I_cv(n-1);
        o.P_bus(n) = o.P_bus(n-1);
        o.I_bus(n) = o.I_bus(n-1);
        o.P_free(n) = o.P_free(n-1);
        o.stopped(n) = o.stopped(n-1);
        o.P_allowed(n) = o.P_allowed(n-1);
        o.v_low(n) = o.v_low(n-1);
        o.x_cv(n) = o.x_cv(n-1);
        o.x_bus(n) = o.x_bus(n-1);
        o.i_power(n) = o.i_power(n-1);
        o.has_charge(n) = o.has_charge(n-1);
        o.u_cv(n) = o.u_cv(n-1);
        o.u_bus(n) = o.u_bus(n-1);
        o.may_give(n) = o.may_give(n-1);
        o.small_i(n) = o.small_i(n-1);
        o.bus_low(n) = o.bus_low(n-1);
        o.K_ic(n) = o.K_ic(n-1);
        o.below_re(n) = o.below_re(n-1);
        o.stay(n) = o.stay(n-1);
        o.was_full(n) = o.was_full(n-1);
        o.charge(n) = o.charge(n-1);
        o.charge_01(n) = o.charge_01(n-1);
        o.i_cc(n) = o.i_cc(n-1);
        o.smallest(n) = o.smallest(n-1);
        o.i_ref(n) = o.i_ref(n-1);
        o.behind_cv(n) = o.behind_cv(n-1);
        o.follow_cv(n) = o.follow_cv(n-1);
        o.push_cv(n) = o.push_cv(n-1);
        o.behind_bus(n) = o.behind_bus(n-1);
        o.follow_bus(n) = o.follow_bus(n-1);
        o.push_bus(n) = o.push_bus(n-1);
        o.bus_now(n) = o.bus_now(n-1);
        o.to_choke(n) = o.to_choke(n-1);
        o.cv_now(n) = o.cv_now(n-1);
        o.i_limit(n) = o.i_limit(n-1);
        o.nearly(n) = o.nearly(n-1);
        o.e_i(n) = o.e_i(n-1);
        o.not_yet(n) = o.not_yet(n-1);
        o.timer(n) = o.timer(n-1);
        o.K_pc(n) = o.K_pc(n-1);
        o.long_enough(n) = o.long_enough(n-1);
        o.v_ahead(n) = o.v_ahead(n-1);
        o.ratio(n) = o.ratio(n-1);
        o.last_full(n) = o.last_full(n-1);
        o.set_full(n) = o.set_full(n-1);
        o.full(n) = o.full(n-1);
        o.m_range(n) = o.m_range(n-1);
        o.next_m(n) = o.next_m(n-1);
        o.FULL_01(n) = o.FULL_01(n-1);
    end
    % states for the next step
    if hit_1(n)
        x.last_q = o.q_B(n);
        x.x_cv = min(max(o.x_cv(n) + (p.Ts_ctrl)*o.push_cv(n), -p.u_far), p.u_far);  r.x_cv = o.stopped(n);
        x.x_bus = min(max(o.x_bus(n) + (p.Ts_ctrl)*o.push_bus(n), -p.u_far), p.u_far);  r.x_bus = o.stopped(n);
        x.K_ic = min(max(o.K_ic(n) + (p.Ts_ctrl)*(p.K_ic_)*o.e_i(n), -p.u_Lm), p.u_Lm);  r.K_ic = o.stopped(n);
        x.was_full = o.full(n);
        x.timer = o.timer(n) + (p.Ts_ctrl)*o.one(n);  r.timer = o.not_yet(n);
        x.last_full = o.full(n);
        x.next_m = o.m_range(n);
    end
end
end
