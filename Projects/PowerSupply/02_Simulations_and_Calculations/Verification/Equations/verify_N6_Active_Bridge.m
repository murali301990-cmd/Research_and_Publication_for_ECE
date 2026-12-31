function o = verify_N6_Active_Bridge(in, p)
%VERIFY_N6_ACTIVE_BRIDGE  All equations of the module N6_Active_Bridge, step by step, without Simulink.
%   in.t  time of every step, s;  signals AC_OK, v_ac;  potentials of the ports L_A, N_A, PGND, RECT_A, V
%   p     mask values: mode, R_sr, V_th, G_sr, V_bd, R_bd, V_g_on, V_g_off, V_gate, R_link, G_link
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T02. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'is_mode_5', 'Link_Driver_5', 'on_5', 'v_ac', 'AC_OK', 'minus', 'positive', 'negative', 'gate_Q21_Q24', 'gate_Q22_Q23', 'Gate_Driver_21', 'Gate_Driver_22', 'S2PS_21', 'S2PS_22', 'PS2S_1'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 7.692307692307692e-06);  % steps of the blocks with sample time 7.69231 us
hit_2 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
q.positive = 0;
q.negative = 0;
parts = {
    'J8', 'S', 'L_A', 'J8__Q21__Q23__V_Q21', {p.R_link, p.G_link, 0.5}
    'J9', 'S', 'N_A', 'J9__Q22__Q24', {p.R_link, p.G_link, 0.5}
    'Q21', 'Q', 'RECT_A', 'J8__Q21__Q23__V_Q21', {p.R_sr, p.G_sr, p.V_th, p.V_bd, p.R_bd, p.G_sr}
    'Q22', 'Q', 'RECT_A', 'J9__Q22__Q24', {p.R_sr, p.G_sr, p.V_th, p.V_bd, p.R_bd, p.G_sr}
    'Q23', 'Q', 'J8__Q21__Q23__V_Q21', 'PGND', {p.R_sr, p.G_sr, p.V_th, p.V_bd, p.R_bd, p.G_sr}
    'Q24', 'Q', 'J9__Q22__Q24', 'PGND', {p.R_sr, p.G_sr, p.V_th, p.V_bd, p.R_bd, p.G_sr}
    'V_Q21', 'U', 'J8__Q21__Q23__V_Q21', 'RECT_A', {}
    };
N = circuit_start(parts, {'L_A', 'N_A', 'PGND', 'RECT_A'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.is_mode_5(n) = double(double(p.mode==5));
    o.Link_Driver_5(n) = o.is_mode_5(n);
    o.on_5(n) = double(double(p.mode==5));
    if hit_2(n)
        o.v_ac(n) = in.v_ac(n);
        o.AC_OK(n) = in.AC_OK(n);
        o.minus(n) = (-1)*o.v_ac(n);
        if o.v_ac(n) >= p.V_g_on, q.positive = 1; elseif o.v_ac(n) <= p.V_g_off, q.positive = 0; end,  o.positive(n) = q.positive*(1) + (1 - q.positive)*(0);
        if o.minus(n) >= p.V_g_on, q.negative = 1; elseif o.minus(n) <= p.V_g_off, q.negative = 0; end,  o.negative(n) = q.negative*(1) + (1 - q.negative)*(0);
        o.gate_Q21_Q24(n) = double(o.positive(n) && o.AC_OK(n) && o.on_5(n));
        o.gate_Q22_Q23(n) = double(o.negative(n) && o.AC_OK(n) && o.on_5(n));
        o.Gate_Driver_21(n) = (p.V_gate)*o.gate_Q21_Q24(n);
        o.Gate_Driver_22(n) = (p.V_gate)*o.gate_Q22_Q23(n);
        o.S2PS_21(n) = o.Gate_Driver_21(n);
        o.S2PS_22(n) = o.Gate_Driver_22(n);
    else
        o.v_ac(n) = o.v_ac(n-1);
        o.AC_OK(n) = o.AC_OK(n-1);
        o.minus(n) = o.minus(n-1);
        o.positive(n) = o.positive(n-1);
        o.negative(n) = o.negative(n-1);
        o.gate_Q21_Q24(n) = o.gate_Q21_Q24(n-1);
        o.gate_Q22_Q23(n) = o.gate_Q22_Q23(n-1);
        o.Gate_Driver_21(n) = o.Gate_Driver_21(n-1);
        o.Gate_Driver_22(n) = o.Gate_Driver_22(n-1);
        o.S2PS_21(n) = o.S2PS_21(n-1);
        o.S2PS_22(n) = o.S2PS_22(n-1);
    end
    N = circuit_step(N, [in.L_A(n), in.N_A(n), in.PGND(n), in.RECT_A(n)], [o.Link_Driver_5(n), o.Link_Driver_5(n), o.S2PS_21(n), o.S2PS_22(n), o.S2PS_22(n), o.S2PS_21(n), 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_Q21__V(n, 1) = N.v(7);
    if hit_1(n)
        o.PS2S_1(n) = o.V_Q21__V(n);
    else
        o.PS2S_1(n) = o.PS2S_1(n-1);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
