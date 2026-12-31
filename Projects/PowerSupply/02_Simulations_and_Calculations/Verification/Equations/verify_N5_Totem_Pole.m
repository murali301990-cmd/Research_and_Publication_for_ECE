function o = verify_N5_Totem_Pole(in, p)
%VERIFY_N5_TOTEM_POLE  All equations of the module N5_Totem_Pole, step by step, without Simulink.
%   in.t  time of every step, s;  signals GATE_EN, d;  potentials of the ports BUS, L, N, PGND, V
%   p     mask values: mode, L_5, R_L5, tri, V_z5, n_dead, R_hf, R_lf, V_gate, V_th, G_off, V_bd, R_bd, R_link, G_link, Ts_sim, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T03. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'is_mode_4', 'Link_Driver_5', 'd', 'GATE_EN', 'triangle_5', 'last_v', 'pwm_5', 'minus', 'not_pwm', 'positive', 'negative', 'pos_sync', 'neg_active', 'pos_active', 'neg_sync', 'want_51', 'want_52', 'dead_time_51', 'dead_time_52', 'gate_Q51', 'gate_Q52', 'gate_Q53', 'gate_Q54', 'Gate_Driver_51', 'Gate_Driver_52', 'Gate_Driver_53', 'Gate_Driver_54', 'S2PS_51', 'S2PS_52', 'S2PS_53', 'S2PS_54', 'PS2S_v5', 'PS2S_i5', 'PS2S_iB5', 'size_i', 'size_v'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
x.last_v = 0;
x.dead_time_51 = zeros(1, p.n_dead) + 0.0;
x.dead_time_52 = zeros(1, p.n_dead) + 0.0;
parts = {
    'I_BUS5', 'A', 'I_BUS5__Q51__Q53', 'BUS', {}
    'I_L5', 'A', 'I_L5__L5', 'I_L5__Q51__Q52', {}
    'J51', 'S', 'L', 'J51__L5', {p.R_link, p.G_link, 0.5}
    'J52', 'S', 'N', 'J52__Q53__Q54', {p.R_link, p.G_link, 0.5}
    'L5', 'L', 'J51__L5', 'I_L5__L5', {p.L_5, p.R_L5, 1e-9, 0}
    'Q51', 'Q', 'I_BUS5__Q51__Q53', 'I_L5__Q51__Q52', {p.R_hf, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q52', 'Q', 'I_L5__Q51__Q52', 'PGND', {p.R_hf, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q53', 'Q', 'I_BUS5__Q51__Q53', 'J52__Q53__Q54', {p.R_lf, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q54', 'Q', 'J52__Q53__Q54', 'PGND', {p.R_lf, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'V_LN', 'U', 'L', 'N', {}
    };
N = circuit_start(parts, {'BUS', 'L', 'N', 'PGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.is_mode_4(n) = double(double(p.mode==4));
    o.Link_Driver_5(n) = o.is_mode_4(n);
    if hit_1(n)
        o.d(n) = in.d(n);
    else
        o.d(n) = o.d(n-1);
    end
    o.GATE_EN(n) = in.GATE_EN(n);
    o.triangle_5(n) = p.tri(mod(round(t(n)/(p.Ts_sim)), numel(p.tri)) + 1);
    o.last_v(n) = x.last_v;
    o.pwm_5(n) = double(o.d(n) > o.triangle_5(n));
    o.minus(n) = (-1)*o.last_v(n);
    o.not_pwm(n) = double(~o.pwm_5(n));
    o.positive(n) = double(o.last_v(n) > p.V_z5);
    o.negative(n) = double(o.minus(n) > p.V_z5);
    o.pos_sync(n) = double(o.positive(n) && o.not_pwm(n));
    o.neg_active(n) = double(o.negative(n) && o.pwm_5(n));
    o.pos_active(n) = double(o.positive(n) && o.pwm_5(n));
    o.neg_sync(n) = double(o.negative(n) && o.not_pwm(n));
    o.want_51(n) = double(o.pos_sync(n) || o.neg_active(n));
    o.want_52(n) = double(o.pos_active(n) || o.neg_sync(n));
    o.dead_time_51(n) = x.dead_time_51(end);
    o.dead_time_52(n) = x.dead_time_52(end);
    o.gate_Q51(n) = double(o.want_51(n) && o.dead_time_51(n) && o.GATE_EN(n));
    o.gate_Q52(n) = double(o.want_52(n) && o.dead_time_52(n) && o.GATE_EN(n));
    o.gate_Q53(n) = double(o.negative(n) && o.GATE_EN(n));
    o.gate_Q54(n) = double(o.positive(n) && o.GATE_EN(n));
    o.Gate_Driver_51(n) = (p.V_gate)*o.gate_Q51(n);
    o.Gate_Driver_52(n) = (p.V_gate)*o.gate_Q52(n);
    o.Gate_Driver_53(n) = (p.V_gate)*o.gate_Q53(n);
    o.Gate_Driver_54(n) = (p.V_gate)*o.gate_Q54(n);
    o.S2PS_51(n) = o.Gate_Driver_51(n);
    o.S2PS_52(n) = o.Gate_Driver_52(n);
    o.S2PS_53(n) = o.Gate_Driver_53(n);
    o.S2PS_54(n) = o.Gate_Driver_54(n);
    N = circuit_step(N, [in.BUS(n), in.L(n), in.N(n), in.PGND(n)], [0, 0, o.Link_Driver_5(n), o.Link_Driver_5(n), 0, o.S2PS_51(n), o.S2PS_52(n), o.S2PS_53(n), o.S2PS_54(n), 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_BUS5__I(n, 1) = N.i(1);
    o.I_L5__I(n, 1) = N.i(2);
    o.V_LN__V(n, 1) = N.v(10);
    o.PS2S_v5(n) = o.V_LN__V(n);
    o.PS2S_i5(n) = o.I_L5__I(n);
    o.PS2S_iB5(n) = o.I_BUS5__I(n);
    o.size_i(n) = abs(o.PS2S_i5(n));
    o.size_v(n) = abs(o.PS2S_v5(n));
    % states for the next step
    x.last_v = o.PS2S_v5(n);
    x.dead_time_51 = [o.want_51(n), x.dead_time_51(1:end-1)];
    x.dead_time_52 = [o.want_52(n), x.dead_time_52(1:end-1)];
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
