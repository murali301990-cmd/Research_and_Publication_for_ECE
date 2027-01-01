function o = verify_N6_HF_Transformer(in, p)
%VERIFY_N6_HF_TRANSFORMER  All equations of the module N6_HF_Transformer, step by step, without Simulink.
%   in.t  time of every step, s;  signals f_sw, i_A, i_B;  potentials of the ports A, B, CT, P1, P2, V
%   p     mask values: N_p, n, R_p, R_s, L_lk_, L_m_, R_c, A_e, V_e, k_c, al, be, R_th, T_air_, t_m, R_link, V_bus_hi, Ts, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T05. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'alpha', 'beta', 'T_air', 'i_A', 'i_B', 'f_sw', 'meter_on', 'PS2S_ip', 'last_ip', 'square_p', 'square_A', 'square_B', 'time_on', 'R_p_', 'both_s', 'R_s_', 'T_low', 'sum_v', 'PS2S_im', 'p_cu', 'to_flux', 'mean_v', 'sum_cu', 'volt_sec', 'PS2S_vm', 'f_alpha', 'P_cu', 'B_peak', 'last_vm', 'size_v', 'metered_v', 'B_beta', 'both_', 'P_core', 'P_tr', 'rise_tr', 'T_hot5'}, o.(b{1}) = zeros(steps, 1); end
x.last_ip = 0;
x.time_on = 0;
x.sum_v = 0;
x.sum_cu = 0;
x.last_vm = 0;
parts = {
    'I_M', 'A', 'I_M__L_M', 'P2', {}
    'I_P', 'A', 'P1', 'I_P__L_LK', {}
    'L_LK', 'L', 'I_P__L_LK', 'L_LK__L_M__R_C__T_A__T_B__V_M', {p.L_lk_, p.R_p, 1e-9, 0}
    'L_M', 'L', 'L_LK__L_M__R_C__T_A__T_B__V_M', 'I_M__L_M', {p.L_m_, p.R_link, 1e-9, 0}
    'R_C', 'R', 'L_LK__L_M__R_C__T_A__T_B__V_M', 'P2', {p.R_c}
    'R_SA', 'R', 'R_SA__T_A', 'A', {p.R_s}
    'R_SB', 'R', 'R_SB__T_B', 'B', {p.R_s}
    'T_A', 'X', 'L_LK__L_M__R_C__T_A__T_B__V_M', 'P2', {p.n, 'CT', 'R_SA__T_A'}
    'T_B', 'X', 'L_LK__L_M__R_C__T_A__T_B__V_M', 'P2', {p.n, 'R_SB__T_B', 'CT'}
    'V_M', 'U', 'L_LK__L_M__R_C__T_A__T_B__V_M', 'P2', {}
    };
N = circuit_start(parts, {'A', 'B', 'CT', 'P1', 'P2'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.alpha(n) = double(p.al);
    o.beta(n) = double(p.be);
    o.T_air(n) = double(p.T_air_);
    N = circuit_step(N, [in.A(n), in.B(n), in.CT(n), in.P1(n), in.P2(n)], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_M__I(n, 1) = N.i(1);
    o.I_P__I(n, 1) = N.i(2);
    o.V_M__V(n, 1) = N.v(10);
    o.i_A(n) = in.i_A(n);
    o.i_B(n) = in.i_B(n);
    o.f_sw(n) = in.f_sw(n);
    if t(n) >= p.t_m, o.meter_on(n) = 1; else, o.meter_on(n) = 0; end
    o.PS2S_ip(n) = o.I_P__I(n);
    o.last_ip(n) = x.last_ip;
    o.square_p(n) = o.last_ip(n)*o.last_ip(n)*o.meter_on(n);
    o.square_A(n) = o.i_A(n)*o.i_A(n)*o.meter_on(n);
    o.square_B(n) = o.i_B(n)*o.i_B(n)*o.meter_on(n);
    if false, o.time_on(n) = 0; else, o.time_on(n) = x.time_on; end
    o.R_p_(n) = (p.R_p)*o.square_p(n);
    o.both_s(n) = o.square_A(n)+o.square_B(n);
    o.R_s_(n) = (p.R_s)*o.both_s(n);
    o.T_low(n) = min(max(o.time_on(n), p.Ts), p.V_bus_hi);
    if false, o.sum_v(n) = 0; else, o.sum_v(n) = x.sum_v; end
    o.PS2S_im(n) = o.I_M__I(n);
    o.p_cu(n) = o.R_p_(n)+o.R_s_(n);
    o.to_flux(n) = (p.L_m_/(p.N_p*p.A_e))*o.PS2S_im(n);
    o.mean_v(n) = o.sum_v(n)/o.T_low(n);
    if false, o.sum_cu(n) = 0; else, o.sum_cu(n) = x.sum_cu; end
    o.volt_sec(n) = o.mean_v(n)/o.f_sw(n);
    o.PS2S_vm(n) = o.V_M__V(n);
    o.f_alpha(n) = o.f_sw(n)^o.alpha(n);
    o.P_cu(n) = o.sum_cu(n)/o.T_low(n);
    o.B_peak(n) = (1/(4*p.N_p*p.A_e))*o.volt_sec(n);
    o.last_vm(n) = x.last_vm;
    o.size_v(n) = abs(o.last_vm(n));
    o.metered_v(n) = o.meter_on(n)*o.size_v(n);
    o.B_beta(n) = o.B_peak(n)^o.beta(n);
    o.both_(n) = o.B_beta(n)*o.f_alpha(n);
    o.P_core(n) = (p.k_c*p.V_e)*o.both_(n);
    o.P_tr(n) = o.P_cu(n)+o.P_core(n);
    o.rise_tr(n) = (p.R_th)*o.P_tr(n);
    o.T_hot5(n) = o.rise_tr(n)+o.T_air(n);
    % states for the next step
    x.last_ip = o.PS2S_ip(n);
    x.time_on = o.time_on(n) + (p.Ts)*o.meter_on(n);
    x.sum_v = o.sum_v(n) + (p.Ts)*o.metered_v(n);
    x.sum_cu = o.sum_cu(n) + (p.Ts)*o.p_cu(n);
    x.last_vm = o.PS2S_vm(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
