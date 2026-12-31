function o = verify_N6_Current_Loop(in, p)
%VERIFY_N6_CURRENT_LOOP  All equations of the module N6_Current_Loop, step by step, without Simulink.
%   in.t  time of every step, s;  signals GATE_EN, g, i_L, v_bus, v_in
%   p     mask values: Ts_ctrl, Ts_sim, K_p, K_i, d_int, d_max, V_lo, V_hi, tri, A_p, f_p
%   o     one column for each block output, with the name of the block
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T03. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'one', 'v_in', 'i_L', 'v_bus', 'GATE_EN', 'off', 'triangle', 'g', 'sample_v', 'sample_i', 'sample_vb', 'vb_low', 'i_ref', 'error_i', 'ratio', 'Kp_i', 'Ki_i', 'Integral_i', 'feedforward', 'd_sum', 'probe', 'probe_sum', 'with_probe', 'd_limit', 'one_cycle', 'pwm_1'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
hit_2 = is_step(t, 0.00015384615384615382);  % steps of the blocks with sample time 153.846 us
x.Integral_i = 0;  r.Integral_i = 0;
o.probe = zeros(steps, numel(2*pi*p.f_p));
x.one_cycle = 0;

for n = 1:steps
    o.one(n) = double(1);
    o.v_in(n) = in.v_in(n);
    o.i_L(n) = in.i_L(n);
    o.v_bus(n) = in.v_bus(n);
    o.GATE_EN(n) = in.GATE_EN(n);
    o.off(n) = double(~o.GATE_EN(n));
    o.triangle(n) = p.tri(mod(round(t(n)/(p.Ts_sim)), numel(p.tri)) + 1);
    if hit_2(n)
        o.g(n) = in.g(n);
    else
        o.g(n) = o.g(n-1);
    end
    if hit_1(n)
        o.sample_v(n) = o.v_in(n);
        o.sample_i(n) = o.i_L(n);
        o.sample_vb(n) = o.v_bus(n);
        o.vb_low(n) = min(max(o.sample_vb(n), p.V_lo), p.V_hi);
        o.i_ref(n) = o.sample_v(n)*o.g(n);
        o.error_i(n) = o.i_ref(n)-o.sample_i(n);
        o.ratio(n) = o.sample_v(n)/o.vb_low(n);
        o.Kp_i(n) = (p.K_p)*o.error_i(n);
        o.Ki_i(n) = (p.K_i)*o.error_i(n);
        if o.off(n) ~= 0 || r.Integral_i ~= 0, o.Integral_i(n) = 0; else, o.Integral_i(n) = x.Integral_i; end
        o.feedforward(n) = o.one(n)-o.ratio(n);
        o.d_sum(n) = o.Kp_i(n)+o.Integral_i(n)+o.feedforward(n);
        o.probe(n, :) = p.A_p*sin(2*pi*p.f_p*t(n) + 0);
        o.probe_sum(n) = sum(o.probe(n, :));
        o.with_probe(n) = o.d_sum(n)+o.probe_sum(n);
        o.d_limit(n) = min(max(o.with_probe(n), 0), p.d_max);
        o.one_cycle(n) = x.one_cycle;
    else
        o.sample_v(n) = o.sample_v(n-1);
        o.sample_i(n) = o.sample_i(n-1);
        o.sample_vb(n) = o.sample_vb(n-1);
        o.vb_low(n) = o.vb_low(n-1);
        o.i_ref(n) = o.i_ref(n-1);
        o.error_i(n) = o.error_i(n-1);
        o.ratio(n) = o.ratio(n-1);
        o.Kp_i(n) = o.Kp_i(n-1);
        o.Ki_i(n) = o.Ki_i(n-1);
        o.Integral_i(n) = o.Integral_i(n-1);
        o.feedforward(n) = o.feedforward(n-1);
        o.d_sum(n) = o.d_sum(n-1);
        o.probe(n, :) = o.probe(n-1, :);
        o.probe_sum(n) = o.probe_sum(n-1);
        o.with_probe(n) = o.with_probe(n-1);
        o.d_limit(n) = o.d_limit(n-1);
        o.one_cycle(n) = o.one_cycle(n-1);
    end
    o.pwm_1(n) = double(o.one_cycle(n) > o.triangle(n));
    % states for the next step
    if hit_1(n)
        x.Integral_i = min(max(o.Integral_i(n) + (p.Ts_ctrl)*o.Ki_i(n), -p.d_int), p.d_int);  r.Integral_i = o.off(n);
        x.one_cycle = o.d_limit(n);
    end
end
end
