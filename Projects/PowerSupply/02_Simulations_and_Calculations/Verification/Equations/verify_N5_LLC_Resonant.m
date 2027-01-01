function o = verify_N5_LLC_Resonant(in, p)
%VERIFY_N5_LLC_RESONANT  All equations of the module N5_LLC_Resonant, step by step, without Simulink.
%   in.t  time of every step, s;  signals EN, f_sw, theta, v_link;  potentials of the ports LGND, LINK, OUT, P1, P2, SGND, V
%   p     mask values: used, R_link, G_link, R_on, V_gate, V_th, G_off, V_bd, R_bd, L_rx, R_r, C_r_, ESR_r, C_leg, v_cr0, n_dead, Ts, Ts_log, used_6, f_r, R_x, s_hi, lam, n_, L_e_, R_e, V_fav, V_bus_lo, V_bus_hi
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T05. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'one', 'used', 'one_lam', 'Link_Driver_5', 'averaged', 'theta', 'EN', 'f_sw', 'by_f_r', 'first_half', 'inverse', 'run', 'other_half', 'slope', 'inv_sq', 'high', 'low', 'lam_', 'above_f_r', 'dead_1', 'dead_2', 'gain_line', 'on_1', 'on_2', 'Gate_Driver_L1', 'S2PS_gL1', 'Gate_Driver_L2', 'S2PS_gL2', 'last_iav', 'R_x_', 'drop', 'v_link', 'v_low', 'by_2n', 'rest', 'E_0', 'gain_M', 'not_neg', 'E_out', 'power', 'S2PS_E', 'i_bus', 'S2PS_iAV5', 'PS2S_vHB', 'PS2S_vCr', 'PS2S_iav'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 7.692307692307692e-06);  % steps of the blocks with sample time 7.69231 us
o.both = zeros(steps, 2);
o.W5_01 = zeros(steps, 2);
x.dead_1 = zeros(1, p.n_dead) + 0.0;
x.dead_2 = zeros(1, p.n_dead) + 0.0;
x.last_iav = 0;
parts = {
    'C_HB', 'C', 'C_HB__L_R5__Q_L1__Q_L2__V_HB', 'LGND', {p.C_leg, p.R_link, p.v_cr0}
    'C_R', 'C', 'C_R__J_L2__V_CR', 'LGND', {p.C_r_, p.ESR_r, p.v_cr0}
    'D_AV', 'D', 'D_AV__I_AVO', 'OUT', {p.V_fav, p.R_link, p.G_link}
    'E_AV', 'V', 'E_AV__L_E', 'SGND', {}
    'I_AV5', 'I', 'LINK', 'LGND', {}
    'I_AVO', 'A', 'I_AVO__L_E', 'D_AV__I_AVO', {}
    'J_L1', 'S', 'J_L1__L_R5', 'P1', {p.R_link, p.G_link, 0.5}
    'J_L2', 'S', 'C_R__J_L2__V_CR', 'P2', {p.R_link, p.G_link, 0.5}
    'L_E', 'L', 'E_AV__L_E', 'I_AVO__L_E', {p.L_e_, p.R_e, 1e-9, 0}
    'L_R5', 'L', 'C_HB__L_R5__Q_L1__Q_L2__V_HB', 'J_L1__L_R5', {p.L_rx, p.R_r, 1e-9, 0}
    'Q_L1', 'Q', 'LINK', 'C_HB__L_R5__Q_L1__Q_L2__V_HB', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q_L2', 'Q', 'C_HB__L_R5__Q_L1__Q_L2__V_HB', 'LGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'V_CR', 'U', 'C_R__J_L2__V_CR', 'LGND', {}
    'V_HB', 'U', 'C_HB__L_R5__Q_L1__Q_L2__V_HB', 'LGND', {}
    };
N = circuit_start(parts, {'LGND', 'LINK', 'OUT', 'P1', 'P2', 'SGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.one(n) = double(1);
    o.used(n) = double(p.used);
    o.both(n, :) = [o.used(n), o.used(n)];
    o.one_lam(n) = double(1 + p.lam);
    o.W5_01(n, :) = o.both(n, :);
    o.Link_Driver_5(n) = o.used(n);
    o.averaged(n) = double(p.used_6);
    o.theta(n) = in.theta(n);
    o.EN(n) = in.EN(n);
    o.f_sw(n) = in.f_sw(n);
    o.by_f_r(n) = (1/p.f_r)*o.f_sw(n);
    o.first_half(n) = double(o.theta(n) < 0.5);
    o.inverse(n) = o.one(n)/o.by_f_r(n);
    o.run(n) = double(o.EN(n) && o.used(n));
    o.other_half(n) = double(~o.first_half(n));
    o.slope(n) = o.by_f_r(n)-o.inverse(n);
    o.inv_sq(n) = o.inverse(n)*o.inverse(n);
    o.high(n) = double(o.first_half(n) && o.run(n));
    o.low(n) = double(o.other_half(n) && o.run(n));
    o.lam_(n) = (p.lam)*o.inv_sq(n);
    o.above_f_r(n) = min(max(o.slope(n), 0), p.s_hi);
    o.dead_1(n) = x.dead_1(end);
    o.dead_2(n) = x.dead_2(end);
    o.gain_line(n) = -o.lam_(n)+o.one_lam(n);
    o.on_1(n) = double(o.high(n) && o.dead_1(n));
    o.on_2(n) = double(o.low(n) && o.dead_2(n));
    o.Gate_Driver_L1(n) = (p.V_gate)*o.on_1(n);
    o.S2PS_gL1(n) = o.Gate_Driver_L1(n);
    o.Gate_Driver_L2(n) = (p.V_gate)*o.on_2(n);
    o.S2PS_gL2(n) = o.Gate_Driver_L2(n);
    o.last_iav(n) = x.last_iav;
    o.R_x_(n) = (p.R_x)*o.last_iav(n);
    o.drop(n) = o.R_x_(n)*o.above_f_r(n);
    if hit_1(n)
        o.v_link(n) = in.v_link(n);
        o.v_low(n) = min(max(o.v_link(n), p.V_bus_lo), p.V_bus_hi);
        o.by_2n(n) = (1/(2*p.n_))*o.v_low(n);
    else
        o.v_link(n) = o.v_link(n-1);
        o.v_low(n) = o.v_low(n-1);
        o.by_2n(n) = o.by_2n(n-1);
    end
    o.rest(n) = -o.drop(n)+o.by_2n(n);
    o.E_0(n) = o.rest(n)/o.gain_line(n);
    o.gain_M(n) = o.E_0(n)/o.by_2n(n);
    o.not_neg(n) = min(max(o.E_0(n), 0), p.V_bus_hi);
    o.E_out(n) = o.not_neg(n)*o.averaged(n)*o.EN(n);
    o.power(n) = o.E_out(n)*o.last_iav(n);
    o.S2PS_E(n) = o.E_out(n);
    o.i_bus(n) = o.power(n)/o.v_low(n);
    o.S2PS_iAV5(n) = o.i_bus(n);
    N = circuit_step(N, [in.LGND(n), in.LINK(n), in.OUT(n), in.P1(n), in.P2(n), in.SGND(n)], [0, 0, 0, o.S2PS_E(n), o.S2PS_iAV5(n), 0, o.Link_Driver_5(n), o.Link_Driver_5(n), 0, 0, o.S2PS_gL1(n), o.S2PS_gL2(n), 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_AVO__I(n, 1) = N.i(6);
    o.V_CR__V(n, 1) = N.v(13);
    o.V_HB__V(n, 1) = N.v(14);
    o.PS2S_vHB(n) = o.V_HB__V(n);
    o.PS2S_vCr(n) = o.V_CR__V(n);
    o.PS2S_iav(n) = o.I_AVO__I(n);
    % states for the next step
    x.dead_1 = [o.high(n), x.dead_1(1:end-1)];
    x.dead_2 = [o.low(n), x.dead_2(1:end-1)];
    x.last_iav = o.PS2S_iav(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
