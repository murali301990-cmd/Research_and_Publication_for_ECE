function o = verify_N7_Synchronous_Rectifier(in, p)
%VERIFY_N7_SYNCHRONOUS_RECTIFIER  All equations of the module N7_Synchronous_Rectifier, step by step, without Simulink.
%   in.t  time of every step, s;  signals W2, W3, W4, W5;  potentials of the ports A, AV, B, CT, SGND, VBUS48, V
%   p     mask values: R_sr, V_bs, R_bs, V_gate, V_th, G_off, use_sr_, V_son, V_soff, V_arm, n_son, n_smin, none, one_w, no_L, R_link, G_link, L_o, R_Lo, C_o_, ESR_o, R_path_, v_0, t_m, V_bus_hi, Ts, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T05. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'use_sr', 'link_1', 'Link_Driver_S1', 'link_2', 'Link_Driver_S2', 'link_3', 'Link_Driver_S3', 'last_iA', 'last_iB', 'meter_on', 'in_winding', 'time_on', 'T_low', 'S2PS_gA', 'S2PS_gB', 'last_vo', 'PS2S_vA', 'PS2S_vB', 'PS2S_iA', 'PS2S_iB', 'PS2S_iLo', 'PS2S_vo', 'PS2S_io'}, o.(b{1}) = zeros(steps, 1); end
o.W5 = zeros(steps, 2);
o.W2 = zeros(steps, 2);
o.W3 = zeros(steps, 2);
o.W4 = zeros(steps, 2);
o.may_conduct = zeros(steps, 2);
o.last_v = zeros(steps, 2);
x.last_v = zeros(1, 2) + 0;
o.allowed = zeros(steps, 2);
o.conducts = zeros(steps, 2);
q.conducts = zeros(1, 2);
o.blocks = zeros(steps, 2);
o.delay_80ns = zeros(steps, 2);
x.delay_80ns = zeros(p.n_son, 2) + 0.0;
o.wants_on = zeros(steps, 2);
x.last_iA = 0;
x.last_iB = 0;
o.i_sd = zeros(steps, 2);
o.g_375ns = zeros(steps, 2);
x.g_375ns = zeros(p.n_smin, 2) + 0.0;
o.was_off = zeros(steps, 2);
o.heat_now = zeros(steps, 2);
o.last_g = zeros(steps, 2);
x.last_g = zeros(1, 2) + 0;
o.hold = zeros(steps, 2);
o.on_or_held = zeros(steps, 2);
o.heat_sum = zeros(steps, 2);
x.heat_sum = zeros(1, 2) + 0;
x.time_on = 0;
o.P_each = zeros(steps, 2);
o.last_arm = zeros(steps, 2);
x.last_arm = zeros(1, 2) + 1;
o.gate_SR = zeros(steps, 2);
o.gate_01 = zeros(steps, 2);
o.is_off = zeros(steps, 2);
o.Gate_Driver_S = zeros(steps, 2);
o.just_off = zeros(steps, 2);
o.split_g = zeros(steps, 2);
o.stays = zeros(steps, 2);
o.keeps = zeros(steps, 2);
o.armed = zeros(steps, 2);
x.last_vo = p.v_0;
o.v_sd = zeros(steps, 2);
parts = {
    'C_O', 'C', 'AV', 'SGND', {p.C_o_, p.ESR_o, p.v_0}
    'I_LO', 'A', 'I_LO__J_LO__L_O', 'AV', {}
    'I_O5', 'A', 'I_O5__R_PATH', 'VBUS48', {}
    'I_SA', 'A', 'SGND', 'I_SA__Q_SA', {}
    'I_SB', 'A', 'SGND', 'I_SB__Q_SB', {}
    'J_LO', 'S', 'CT', 'I_LO__J_LO__L_O', {p.R_link, p.G_link, 0.5}
    'J_S1', 'S', 'B', 'J_S1__J_S2__Q_SB__V_SB', {p.R_link, p.G_link, 0.5}
    'J_S2', 'S', 'CT', 'J_S1__J_S2__Q_SB__V_SB', {p.R_link, p.G_link, 0.5}
    'L_O', 'L', 'CT', 'I_LO__J_LO__L_O', {p.L_o, p.R_Lo, 1e-9, 0}
    'Q_SA', 'Q', 'A', 'I_SA__Q_SA', {p.R_sr, p.G_off, p.V_th, p.V_bs, p.R_bs, p.G_off}
    'Q_SB', 'Q', 'J_S1__J_S2__Q_SB__V_SB', 'I_SB__Q_SB', {p.R_sr, p.G_off, p.V_th, p.V_bs, p.R_bs, p.G_off}
    'R_PATH', 'R', 'AV', 'I_O5__R_PATH', {p.R_path_}
    'V_O5', 'U', 'AV', 'SGND', {}
    'V_SA', 'U', 'SGND', 'A', {}
    'V_SB', 'U', 'SGND', 'J_S1__J_S2__Q_SB__V_SB', {}
    };
N = circuit_start(parts, {'A', 'AV', 'B', 'CT', 'SGND', 'VBUS48'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.W5(n, :) = in.W5(n, :);
    o.use_sr(n) = double(p.use_sr_);
    o.link_1(n) = double(p.none);
    o.Link_Driver_S1(n) = o.link_1(n);
    o.link_2(n) = double(p.one_w);
    o.Link_Driver_S2(n) = o.link_2(n);
    o.link_3(n) = double(p.no_L);
    o.Link_Driver_S3(n) = o.link_3(n);
    o.W2(n, :) = in.W2(n, :);
    o.W3(n, :) = in.W3(n, :);
    o.W4(n, :) = in.W4(n, :);
    o.may_conduct(n, :) = double(o.W2(n, :) | o.W3(n, :) | o.W4(n, :) | o.W5(n, :));
    o.last_v(n, :) = x.last_v;
    o.allowed(n, :) = double(o.may_conduct(n, :) & o.use_sr(n));
    q.conducts(o.last_v(n, :) >= p.V_son) = 1;  q.conducts(o.last_v(n, :) <= p.V_soff) = 0;  o.conducts(n, :) = q.conducts;
    o.blocks(n, :) = double(o.last_v(n, :) < -p.V_arm);
    o.delay_80ns(n, :) = x.delay_80ns(end, :);
    o.wants_on(n, :) = double(o.conducts(n, :) & o.delay_80ns(n, :));
    o.last_iA(n) = x.last_iA;
    o.last_iB(n) = x.last_iB;
    o.i_sd(n, :) = [o.last_iA(n), o.last_iB(n)];
    if t(n) >= p.t_m, o.meter_on(n) = 1; else, o.meter_on(n) = 0; end
    o.g_375ns(n, :) = x.g_375ns(end, :);
    o.was_off(n, :) = double(~o.g_375ns(n, :));
    o.in_winding(n) = (p.none)*o.last_iB(n);
    o.heat_now(n, :) = o.last_v(n, :).*o.i_sd(n, :).*o.meter_on(n);
    o.last_g(n, :) = x.last_g;
    o.hold(n, :) = double(o.last_g(n, :) & o.was_off(n, :));
    o.on_or_held(n, :) = double(o.wants_on(n, :) | o.hold(n, :));
    o.heat_sum(n, :) = x.heat_sum;
    if false, o.time_on(n) = 0; else, o.time_on(n) = x.time_on; end
    o.T_low(n) = min(max(o.time_on(n), p.Ts), p.V_bus_hi);
    o.P_each(n, :) = o.heat_sum(n, :)./o.T_low(n);
    o.last_arm(n, :) = x.last_arm;
    o.gate_SR(n, :) = double(o.on_or_held(n, :) & o.last_arm(n, :) & o.allowed(n, :));
    o.gate_01(n, :) = o.gate_SR(n, :);
    o.is_off(n, :) = double(~o.gate_SR(n, :));
    o.Gate_Driver_S(n, :) = (p.V_gate)*o.gate_01(n, :);
    o.just_off(n, :) = double(o.last_g(n, :) & o.is_off(n, :));
    o.split_g(n, :) = o.Gate_Driver_S(n, :);
    o.stays(n, :) = double(~o.just_off(n, :));
    o.S2PS_gA(n) = o.split_g(n, 1);
    o.S2PS_gB(n) = o.split_g(n, 2);
    o.keeps(n, :) = double(o.stays(n, :) & o.last_arm(n, :));
    o.armed(n, :) = double(o.keeps(n, :) | o.blocks(n, :));
    o.last_vo(n) = x.last_vo;
    N = circuit_step(N, [in.A(n), in.AV(n), in.B(n), in.CT(n), in.SGND(n), in.VBUS48(n)], [0, 0, 0, 0, 0, o.Link_Driver_S3(n), o.Link_Driver_S1(n), o.Link_Driver_S2(n), 0, o.S2PS_gA(n), o.S2PS_gB(n), 0, 0, 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_LO__I(n, 1) = N.i(2);
    o.I_O5__I(n, 1) = N.i(3);
    o.I_SA__I(n, 1) = N.i(4);
    o.I_SB__I(n, 1) = N.i(5);
    o.V_O5__V(n, 1) = N.v(13);
    o.V_SA__V(n, 1) = N.v(14);
    o.V_SB__V(n, 1) = N.v(15);
    o.PS2S_vA(n) = o.V_SA__V(n);
    o.PS2S_vB(n) = o.V_SB__V(n);
    o.v_sd(n, :) = [o.PS2S_vA(n), o.PS2S_vB(n)];
    o.PS2S_iA(n) = o.I_SA__I(n);
    o.PS2S_iB(n) = o.I_SB__I(n);
    o.PS2S_iLo(n) = o.I_LO__I(n);
    o.PS2S_vo(n) = o.V_O5__V(n);
    o.PS2S_io(n) = o.I_O5__I(n);
    % states for the next step
    x.last_v = o.v_sd(n, :);
    x.delay_80ns = [o.conducts(n, :); x.delay_80ns(1:end-1, :)];
    x.last_iA = o.PS2S_iA(n);
    x.last_iB = o.PS2S_iB(n);
    x.g_375ns = [o.last_g(n, :); x.g_375ns(1:end-1, :)];
    x.last_g = o.gate_SR(n, :);
    x.heat_sum = o.heat_sum(n, :) + (p.Ts)*o.heat_now(n, :);
    x.time_on = o.time_on(n) + (p.Ts)*o.meter_on(n);
    x.last_arm = o.armed(n, :);
    x.last_vo = o.PS2S_vo(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
