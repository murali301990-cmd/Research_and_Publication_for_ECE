function o = verify_N7_Voltage_Loop(in, p)
%VERIFY_N7_VOLTAGE_LOOP  All equations of the module N7_Voltage_Loop, step by step, without Simulink.
%   in.t  time of every step, s;  signals RUN, V_RMS, V_ref, v_bus
%   p     mask values: Ts_v, Ts_ctrl, n_b, n_a, K_p, K_i, P_0, P_lim, use_ff_, V_fix, V_rlo, V_rhi
%   o     one column for each block output, with the name of the block
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T03. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'use_ff', 'V_fixed', 'V_ref', 'v_bus', 'RUN', 'off', 'V_RMS', 'sample_ref', 'sample_vb', 'error_v', 'which_V', 'notch_100', 'V_range', 'Kp_v', 'Ki_v', 'Integral_v', 'P_sum', 'P_limit', 'P_by_V2'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
hit_2 = is_step(t, 0.00015384615384615382);  % steps of the blocks with sample time 153.846 us
x.notch_100 = zeros(2, numel(p.n_b) - 1);
x.Integral_v = p.P_0;  r.Integral_v = 0;

for n = 1:steps
    o.use_ff(n) = double(p.use_ff_);
    o.V_fixed(n) = double(p.V_fix);
    if hit_1(n)
        o.V_ref(n) = in.V_ref(n);
    else
        o.V_ref(n) = o.V_ref(n-1);
    end
    o.v_bus(n) = in.v_bus(n);
    o.RUN(n) = in.RUN(n);
    o.off(n) = double(~o.RUN(n));
    if hit_2(n)
        o.V_RMS(n) = in.V_RMS(n);
        o.sample_ref(n) = o.V_ref(n);
        o.sample_vb(n) = o.v_bus(n);
        o.error_v(n) = o.sample_ref(n)-o.sample_vb(n);
        if o.use_ff(n) ~= 0, o.which_V(n) = o.V_RMS(n); else, o.which_V(n) = o.V_fixed(n); end
        o.notch_100(n) = (p.n_b(1)*o.error_v(n) + sum(p.n_b(2:end).*x.notch_100(1, :)) - sum(p.n_a(2:end).*x.notch_100(2, :)))/p.n_a(1);
        o.V_range(n) = min(max(o.which_V(n), p.V_rlo), p.V_rhi);
        o.Kp_v(n) = (p.K_p)*o.notch_100(n);
        o.Ki_v(n) = (p.K_i)*o.notch_100(n);
        if o.off(n) ~= 0 || r.Integral_v ~= 0, o.Integral_v(n) = p.P_0; else, o.Integral_v(n) = x.Integral_v; end
        o.P_sum(n) = o.Kp_v(n)+o.Integral_v(n);
        o.P_limit(n) = min(max(o.P_sum(n), 0), p.P_lim);
        o.P_by_V2(n) = o.P_limit(n)/o.V_range(n)/o.V_range(n);
    else
        o.V_RMS(n) = o.V_RMS(n-1);
        o.sample_ref(n) = o.sample_ref(n-1);
        o.sample_vb(n) = o.sample_vb(n-1);
        o.error_v(n) = o.error_v(n-1);
        o.which_V(n) = o.which_V(n-1);
        o.notch_100(n) = o.notch_100(n-1);
        o.V_range(n) = o.V_range(n-1);
        o.Kp_v(n) = o.Kp_v(n-1);
        o.Ki_v(n) = o.Ki_v(n-1);
        o.Integral_v(n) = o.Integral_v(n-1);
        o.P_sum(n) = o.P_sum(n-1);
        o.P_limit(n) = o.P_limit(n-1);
        o.P_by_V2(n) = o.P_by_V2(n-1);
    end
    % states for the next step
    if hit_2(n)
        x.notch_100 = [o.error_v(n), x.notch_100(1, 1:end-1); o.notch_100(n), x.notch_100(2, 1:end-1)];
        x.Integral_v = min(max(o.Integral_v(n) + (p.Ts_v)*o.Ki_v(n), 0), p.P_lim);  r.Integral_v = o.off(n);
    end
end
end
