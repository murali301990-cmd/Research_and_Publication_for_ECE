function o = verify_DOWN_T03_PFC_T04_Bus(in, p)
%VERIFY_DOWN_T03_PFC_T04_BUS  All equations of the module DOWN_T03_PFC_T04_Bus, step by step, without Simulink.
%   in.t  time of every step, s;  signals PFC_EN, V_RMS;  potentials of the ports PGND, RECT, V
%   p     mask values: load_kind, R_test, P_cp, V_cp_lo, V_cp_hi, R_link, G_link, Vf_D6, R_D6, C_bus, ESR, V_bus0, V_bus_ref, K_p, K_i, P_lim, eta_pfc, Ts_ctrl, P_ld, V_ld_on, V_ld_off, V_rms_lo, V_rms_hi, V_bus_lo, V_bus_hi, tau_s
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T02. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'V_ref', 'is_resistor', 'Link_Driver_11', 'is_PFC', 'P_cp', 'PFC_EN', 'off', 'Integral', 'V_RMS', 'V_rms_min', 'filter_vr', 'V_cp_min', 'i_cp', 'filter_vb', 'sample_vb', 'error', 'Kp', 'Ki', 'P_sum', 'P_limit', 'g', 'g_on', 'V_bus_min', 'Load_385_350', 'P_load', 'i_load', 'S2PS_load', 'i_pfc', 'i_sum', 'p_in', 'S2PS_in', 'eta', 'i_out', 'S2PS_out', 'PS2S_vr', 'PS2S_vb'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 7.692307692307692e-06);  % steps of the blocks with sample time 7.69231 us
hit_2 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
hit_3 = is_step(t, 0.00015384615384615382);  % steps of the blocks with sample time 153.846 us
x.Integral = 0;  r.Integral = 0;
f.filter_vr = exact_step([1], [p.tau_s 1], h);  x.filter_vr = zeros(size(f.filter_vr.B));
f.filter_vb = exact_step([1], [p.tau_s 1], h);  x.filter_vb = zeros(size(f.filter_vb.B));
q.Load_385_350 = 0;
parts = {
    'C_BUS', 'C', 'C_BUS__D6__Load__PFC_out__V_BUS', 'PGND', {p.C_bus, p.ESR, p.V_bus0}
    'D6', 'D', 'RECT', 'C_BUS__D6__Load__PFC_out__V_BUS', {p.Vf_D6, p.R_D6, 1e-8}
    'J11', 'S', 'RECT', 'J11__R_TEST', {p.R_link, p.G_link, 0.5}
    'Load', 'I', 'C_BUS__D6__Load__PFC_out__V_BUS', 'PGND', {}
    'PFC_in', 'I', 'RECT', 'PGND', {}
    'PFC_out', 'I', 'PGND', 'C_BUS__D6__Load__PFC_out__V_BUS', {}
    'R_TEST', 'R', 'J11__R_TEST', 'PGND', {p.R_test}
    'V_BUS', 'U', 'C_BUS__D6__Load__PFC_out__V_BUS', 'PGND', {}
    'V_RECT', 'U', 'RECT', 'PGND', {}
    };
N = circuit_start(parts, {'PGND', 'RECT'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.V_ref(n) = double(p.V_bus_ref);
    o.is_resistor(n) = double(double(p.load_kind==2));
    o.Link_Driver_11(n) = o.is_resistor(n);
    o.is_PFC(n) = double(double(p.load_kind==1));
    o.P_cp(n) = double(p.P_cp*(p.load_kind==3));
    if hit_2(n)
        o.PFC_EN(n) = in.PFC_EN(n);
        o.off(n) = double(~o.PFC_EN(n));
        if o.off(n) ~= 0 || r.Integral ~= 0, o.Integral(n) = 0; else, o.Integral(n) = x.Integral; end
    else
        o.PFC_EN(n) = o.PFC_EN(n-1);
        o.off(n) = o.off(n-1);
        o.Integral(n) = o.Integral(n-1);
    end
    if hit_3(n)
        o.V_RMS(n) = in.V_RMS(n);
        o.V_rms_min(n) = min(max(o.V_RMS(n), p.V_rms_lo), p.V_rms_hi);
    else
        o.V_RMS(n) = o.V_RMS(n-1);
        o.V_rms_min(n) = o.V_rms_min(n-1);
    end
    o.filter_vr(n) = f.filter_vr.C*x.filter_vr;
    o.V_cp_min(n) = min(max(o.filter_vr(n), p.V_cp_lo), p.V_cp_hi);
    o.i_cp(n) = o.P_cp(n)/o.V_cp_min(n);
    o.filter_vb(n) = f.filter_vb.C*x.filter_vb;
    if hit_2(n)
        o.sample_vb(n) = o.filter_vb(n);
        o.error(n) = o.V_ref(n)-o.sample_vb(n);
        o.Kp(n) = (p.K_p)*o.error(n);
        o.Ki(n) = (p.K_i)*o.error(n);
        o.P_sum(n) = o.Kp(n)+o.Integral(n);
        o.P_limit(n) = min(max(o.P_sum(n), 0), p.P_lim);
        o.g(n) = o.P_limit(n)/o.V_rms_min(n)/o.V_rms_min(n);
        o.g_on(n) = o.g(n)*o.PFC_EN(n)*o.is_PFC(n);
        o.V_bus_min(n) = min(max(o.sample_vb(n), p.V_bus_lo), p.V_bus_hi);
        if o.sample_vb(n) >= p.V_ld_on, q.Load_385_350 = 1; elseif o.sample_vb(n) <= p.V_ld_off, q.Load_385_350 = 0; end,  o.Load_385_350(n) = q.Load_385_350*(1) + (1 - q.Load_385_350)*(0);
        o.P_load(n) = (p.P_ld)*o.Load_385_350(n);
        o.i_load(n) = o.P_load(n)/o.V_bus_min(n);
        o.S2PS_load(n) = o.i_load(n);
    else
        o.sample_vb(n) = o.sample_vb(n-1);
        o.error(n) = o.error(n-1);
        o.Kp(n) = o.Kp(n-1);
        o.Ki(n) = o.Ki(n-1);
        o.P_sum(n) = o.P_sum(n-1);
        o.P_limit(n) = o.P_limit(n-1);
        o.g(n) = o.g(n-1);
        o.g_on(n) = o.g_on(n-1);
        o.V_bus_min(n) = o.V_bus_min(n-1);
        o.Load_385_350(n) = o.Load_385_350(n-1);
        o.P_load(n) = o.P_load(n-1);
        o.i_load(n) = o.i_load(n-1);
        o.S2PS_load(n) = o.S2PS_load(n-1);
    end
    o.i_pfc(n) = o.filter_vr(n)*o.g_on(n);
    o.i_sum(n) = o.i_cp(n)+o.i_pfc(n);
    o.p_in(n) = o.i_pfc(n)*o.filter_vr(n);
    o.S2PS_in(n) = o.i_sum(n);
    o.eta(n) = (p.eta_pfc)*o.p_in(n);
    o.i_out(n) = o.eta(n)/o.V_bus_min(n);
    o.S2PS_out(n) = o.i_out(n);
    N = circuit_step(N, [in.PGND(n), in.RECT(n)], [0, 0, o.Link_Driver_11(n), o.S2PS_load(n), o.S2PS_in(n), o.S2PS_out(n), 0, 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_BUS__V(n, 1) = N.v(8);
    o.V_RECT__V(n, 1) = N.v(9);
    if hit_1(n)
        o.PS2S_vr(n) = o.V_RECT__V(n);
        o.PS2S_vb(n) = o.V_BUS__V(n);
    else
        o.PS2S_vr(n) = o.PS2S_vr(n-1);
        o.PS2S_vb(n) = o.PS2S_vb(n-1);
    end
    % states for the next step
    if hit_2(n)
        x.Integral = min(max(o.Integral(n) + (p.Ts_ctrl)*o.Ki(n), 0), p.P_lim);  r.Integral = o.off(n);
    end
    x.filter_vr = f.filter_vr.A*x.filter_vr + f.filter_vr.B*o.PS2S_vr(n);
    x.filter_vb = f.filter_vb.A*x.filter_vb + f.filter_vb.B*o.PS2S_vb(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
