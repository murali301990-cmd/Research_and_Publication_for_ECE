function o = verify_UP_T01_T03_PFC(in, p)
%VERIFY_UP_T01_T03_PFC  All equations of the module UP_T01_T03_PFC, step by step, without Simulink.
%   in.t  time of every step, s;  signals PFC_RUN;  potentials of the ports BUS, PGND, V
%   p     mask values: V_pk_, R_up, V_f, R_f, t_ac, t_pfc, S_ref, V_out, K_p, K_i, nb, na, P_lim, P_0, eta_, f_line, V_bus0, V_bus_lo, V_bus_hi, Ts_sim, Ts_ctrl, Ts_v
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T05. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'V_pk', 'no_trip', 'S2PS_pk', 'slope', 'PFC_RUN', 'mains_good', 'pfc_on', 'run', 'stopped', 'last_v', 'pulsating', 'v_low', 'soft_start', 'sample_ref', 'sample_vb', 'error_v', 'notch_100', 'Kp_v', 'Ki_v', 'P_sum', 'P_limit', 'eta', 'P_bus', 'i_pfc', 'S2PS_ip', 'PS2S_v'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 7.692307692307692e-06);  % steps of the blocks with sample time 7.69231 us
hit_2 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
hit_3 = is_step(t, 0.00015384615384615382);  % steps of the blocks with sample time 153.846 us
x.last_v = p.V_bus0;
x.soft_start = 0;  r.soft_start = 0;
x.notch_100 = zeros(2, numel(p.nb) - 1);
x.Ki_v = p.P_0;  r.Ki_v = 0;
parts = {
    'D_UP', 'D', 'D_UP__R_UP', 'BUS', {p.V_f, p.R_f, 1e-8}
    'I_PFC', 'I', 'PGND', 'BUS', {}
    'R_UP', 'R', 'R_UP__V_PEAK', 'D_UP__R_UP', {p.R_up}
    'V_PEAK', 'V', 'R_UP__V_PEAK', 'PGND', {}
    'V_UP', 'U', 'BUS', 'PGND', {}
    };
N = circuit_start(parts, {'BUS', 'PGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.V_pk(n) = double(p.V_pk_);
    o.no_trip(n) = double(0);
    o.S2PS_pk(n) = o.V_pk(n);
    o.slope(n) = double(p.S_ref);
    o.PFC_RUN(n) = in.PFC_RUN(n);
    if hit_2(n)
        if t(n) >= p.t_ac, o.mains_good(n) = 1; else, o.mains_good(n) = 0; end
        if t(n) >= p.t_pfc, o.pfc_on(n) = 1; else, o.pfc_on(n) = 0; end
        o.run(n) = o.PFC_RUN(n);
        o.stopped(n) = double(~o.run(n));
    else
        o.mains_good(n) = o.mains_good(n-1);
        o.pfc_on(n) = o.pfc_on(n-1);
        o.run(n) = o.run(n-1);
        o.stopped(n) = o.stopped(n-1);
    end
    if hit_1(n)
        o.last_v(n) = x.last_v;
        o.pulsating(n) = 1*sin(4*pi*p.f_line*t(n) + -pi/2) + 1;
        o.v_low(n) = min(max(o.last_v(n), p.V_bus_lo), p.V_bus_hi);
    else
        o.last_v(n) = o.last_v(n-1);
        o.pulsating(n) = o.pulsating(n-1);
        o.v_low(n) = o.v_low(n-1);
    end
    if hit_2(n)
        if n == 1 || o.stopped(n) ~= 0 || r.soft_start ~= 0, o.soft_start(n) = min(max(o.last_v(n), 0), p.V_out); else, o.soft_start(n) = x.soft_start; end
    else
        o.soft_start(n) = o.soft_start(n-1);
    end
    if hit_3(n)
        o.sample_ref(n) = o.soft_start(n);
        o.sample_vb(n) = o.last_v(n);
        o.error_v(n) = o.sample_ref(n)-o.sample_vb(n);
        o.notch_100(n) = (p.nb(1)*o.error_v(n) + sum(p.nb(2:end).*x.notch_100(1, :)) - sum(p.na(2:end).*x.notch_100(2, :)))/p.na(1);
        o.Kp_v(n) = (p.K_p)*o.notch_100(n);
        if o.stopped(n) ~= 0 || r.Ki_v ~= 0, o.Ki_v(n) = p.P_0; else, o.Ki_v(n) = x.Ki_v; end
        o.P_sum(n) = o.Kp_v(n)+o.Ki_v(n);
        o.P_limit(n) = min(max(o.P_sum(n), 0), p.P_lim);
        o.eta(n) = (p.eta_)*o.P_limit(n);
    else
        o.sample_ref(n) = o.sample_ref(n-1);
        o.sample_vb(n) = o.sample_vb(n-1);
        o.error_v(n) = o.error_v(n-1);
        o.notch_100(n) = o.notch_100(n-1);
        o.Kp_v(n) = o.Kp_v(n-1);
        o.Ki_v(n) = o.Ki_v(n-1);
        o.P_sum(n) = o.P_sum(n-1);
        o.P_limit(n) = o.P_limit(n-1);
        o.eta(n) = o.eta(n-1);
    end
    if hit_1(n)
        o.P_bus(n) = o.eta(n)*o.pulsating(n)*o.run(n);
        o.i_pfc(n) = o.P_bus(n)/o.v_low(n);
        o.S2PS_ip(n) = o.i_pfc(n);
    else
        o.P_bus(n) = o.P_bus(n-1);
        o.i_pfc(n) = o.i_pfc(n-1);
        o.S2PS_ip(n) = o.S2PS_ip(n-1);
    end
    N = circuit_step(N, [in.BUS(n), in.PGND(n)], [0, o.S2PS_ip(n), 0, o.S2PS_pk(n), 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_UP__V(n, 1) = N.v(5);
    if hit_1(n)
        o.PS2S_v(n) = o.V_UP__V(n);
    else
        o.PS2S_v(n) = o.PS2S_v(n-1);
    end
    % states for the next step
    if hit_1(n)
        x.last_v = o.PS2S_v(n);
    end
    if hit_2(n)
        x.soft_start = min(max(o.soft_start(n) + (p.Ts_ctrl)*o.slope(n), 0), p.V_out);  r.soft_start = o.stopped(n);
    end
    if hit_3(n)
        x.notch_100 = [o.error_v(n), x.notch_100(1, 1:end-1); o.notch_100(n), x.notch_100(2, 1:end-1)];
        x.Ki_v = min(max(o.Ki_v(n) + (p.Ts_v)*(p.K_i)*o.notch_100(n), 0), p.P_lim);  r.Ki_v = o.stopped(n);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
