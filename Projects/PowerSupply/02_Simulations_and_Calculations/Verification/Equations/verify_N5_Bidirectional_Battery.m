function o = verify_N5_Bidirectional_Battery(in, p)
%VERIFY_N5_BIDIRECTIONAL_BATTERY  All equations of the module N5_Bidirectional_Battery, step by step, without Simulink.
%   in.t  time of every step, s;  signals EN_B, m_b, theta_1;  potentials of the ports PACK, SGND, VBUS48, V
%   p     mask values: C_in_, ESR_in, v_480, C_pk_, ESR_pk, v_pk0, L_b_, R_Lb, i_B0, R_on, V_th, G_off, V_bd, R_bd, d_t, h_on, h_off, V_gate, n_dead, Ts, Ts_log, Ts_ctrl
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T06. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'one', 'one_half', 'm_b', 'from_one', 'distance', 'near_48V', 'm_low', 'm_high', 'rest', 'D_A', 'share_Q8', 'theta_1', 'EN_B', 'twice', 'minus_one', 'triangle', 'Q5_on', 'Q8_on', 'Q6_on', 'Q7_on', 'last_iLb', 'S2PS_g5', 'S2PS_g6', 'S2PS_g8', 'S2PS_g7', 'last_vpk', 'last_ipk', 'PS2S_vC', 'PS2S_iLb', 'PS2S_vpk', 'PS2S_ipk'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
q.near_48V = 0;
o.wanted = zeros(steps, 4);
x.last_iLb = p.i_B0;
o.run = zeros(steps, 4);
o.dead_time = zeros(steps, 4);
x.dead_time = zeros(p.n_dead, 4) + 0.0;
o.gates = zeros(steps, 4);
o.Gate_Driver = zeros(steps, 4);
o.split_g = zeros(steps, 4);
x.last_vpk = p.v_pk0;
x.last_ipk = 0;
parts = {
    'C_BB', 'C', 'VBUS48', 'SGND', {p.C_in_, p.ESR_in, p.v_480}
    'C_PK', 'C', 'C_PK__I_PK__Q8__V_PK', 'SGND', {p.C_pk_, p.ESR_pk, p.v_pk0}
    'I_LB', 'A', 'I_LB__L_B', 'I_LB__Q7__Q8', {}
    'I_PK', 'A', 'C_PK__I_PK__Q8__V_PK', 'PACK', {}
    'L_B', 'L', 'L_B__Q5__Q6__V_SWC', 'I_LB__L_B', {p.L_b_, p.R_Lb, 1e-9, p.i_B0}
    'Q5', 'Q', 'VBUS48', 'L_B__Q5__Q6__V_SWC', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q6', 'Q', 'L_B__Q5__Q6__V_SWC', 'SGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q7', 'Q', 'I_LB__Q7__Q8', 'SGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q8', 'Q', 'C_PK__I_PK__Q8__V_PK', 'I_LB__Q7__Q8', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'V_PK', 'U', 'C_PK__I_PK__Q8__V_PK', 'SGND', {}
    'V_SWC', 'U', 'L_B__Q5__Q6__V_SWC', 'SGND', {}
    };
N = circuit_start(parts, {'PACK', 'SGND', 'VBUS48'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.one(n) = double(1);
    o.one_half(n) = double(1);
    if hit_1(n)
        o.m_b(n) = in.m_b(n);
        o.from_one(n) = o.m_b(n)-o.one(n);
        o.distance(n) = abs(o.from_one(n));
        if o.distance(n) >= p.h_off, q.near_48V = 1; elseif o.distance(n) <= p.h_on, q.near_48V = 0; end,  o.near_48V(n) = q.near_48V*(0) + (1 - q.near_48V)*(p.d_t);
        o.m_low(n) = min(o.m_b(n), o.one(n));
        o.m_high(n) = max(o.m_b(n), o.one(n));
        o.rest(n) = -o.near_48V(n)+o.one(n);
        o.D_A(n) = o.rest(n)*o.m_low(n);
        o.share_Q8(n) = o.rest(n)/o.m_high(n);
    else
        o.m_b(n) = o.m_b(n-1);
        o.from_one(n) = o.from_one(n-1);
        o.distance(n) = o.distance(n-1);
        o.near_48V(n) = o.near_48V(n-1);
        o.m_low(n) = o.m_low(n-1);
        o.m_high(n) = o.m_high(n-1);
        o.rest(n) = o.rest(n-1);
        o.D_A(n) = o.D_A(n-1);
        o.share_Q8(n) = o.share_Q8(n-1);
    end
    o.theta_1(n) = in.theta_1(n);
    o.EN_B(n) = in.EN_B(n);
    o.twice(n) = (2)*o.theta_1(n);
    o.minus_one(n) = o.twice(n)-o.one_half(n);
    o.triangle(n) = abs(o.minus_one(n));
    o.Q5_on(n) = double(o.triangle(n) < o.D_A(n));
    o.Q8_on(n) = double(o.triangle(n) < o.share_Q8(n));
    o.Q6_on(n) = double(~o.Q5_on(n));
    o.Q7_on(n) = double(~o.Q8_on(n));
    o.wanted(n, :) = [o.Q5_on(n), o.Q6_on(n), o.Q7_on(n), o.Q8_on(n)];
    o.last_iLb(n) = x.last_iLb;
    o.run(n, :) = double(o.wanted(n, :) & o.EN_B(n));
    o.dead_time(n, :) = x.dead_time(end, :);
    o.gates(n, :) = double(o.run(n, :) & o.dead_time(n, :));
    o.Gate_Driver(n, :) = (p.V_gate)*o.gates(n, :);
    o.split_g(n, :) = o.Gate_Driver(n, :);
    o.S2PS_g5(n) = o.split_g(n, 1);
    o.S2PS_g6(n) = o.split_g(n, 2);
    o.S2PS_g8(n) = o.split_g(n, 4);
    o.S2PS_g7(n) = o.split_g(n, 3);
    o.last_vpk(n) = x.last_vpk;
    o.last_ipk(n) = x.last_ipk;
    N = circuit_step(N, [in.PACK(n), in.SGND(n), in.VBUS48(n)], [0, 0, 0, 0, 0, o.S2PS_g5(n), o.S2PS_g6(n), o.S2PS_g7(n), o.S2PS_g8(n), 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_LB__I(n, 1) = N.i(3);
    o.I_PK__I(n, 1) = N.i(4);
    o.V_PK__V(n, 1) = N.v(10);
    o.V_SWC__V(n, 1) = N.v(11);
    o.PS2S_vC(n) = o.V_SWC__V(n);
    o.PS2S_iLb(n) = o.I_LB__I(n);
    o.PS2S_vpk(n) = o.V_PK__V(n);
    o.PS2S_ipk(n) = o.I_PK__I(n);
    % states for the next step
    x.last_iLb = o.PS2S_iLb(n);
    x.dead_time = [o.run(n, :); x.dead_time(1:end-1, :)];
    x.last_vpk = o.PS2S_vpk(n);
    x.last_ipk = o.PS2S_ipk(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
