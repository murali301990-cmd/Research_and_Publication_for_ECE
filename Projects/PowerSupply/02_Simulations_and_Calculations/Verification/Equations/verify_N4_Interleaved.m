function o = verify_N4_Interleaved(in, p)
%VERIFY_N4_INTERLEAVED  All equations of the module N4_Interleaved, step by step, without Simulink.
%   in.t  time of every step, s;  signals GATE_EN, d;  potentials of the ports BUS, PGND, RECT, V
%   p     mask values: mode, L_4, R_4A, R_4B, V_f, R_f, K_bal, Ts_ctrl, tri, tri_B, R_on, V_gate, V_th, G_off, V_bd, R_bd, R_link, G_link, Ts_sim, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T03. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'is_mode_3', 'Link_Driver_4', 'd', 'sample_AB', 'balance', 'd_A', 'd_B', 'GATE_EN', 'triangle_A', 'triangle_B', 'pwm_A', 'pwm_B', 'gate_Q4A', 'gate_Q4B', 'Gate_Driver_4A', 'Gate_Driver_4B', 'S2PS_g4A', 'S2PS_g4B', 'PS2S_iA', 'PS2S_iB', 'difference'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
x.sample_AB = 0;
parts = {
    'D4A', 'D', 'D4A__I_4A__Q4A', 'BUS', {p.V_f, p.R_f, 1e-8}
    'D4B', 'D', 'D4B__I_4B__Q4B', 'BUS', {p.V_f, p.R_f, 1e-8}
    'I_4A', 'A', 'I_4A__L4A', 'D4A__I_4A__Q4A', {}
    'I_4B', 'A', 'I_4B__L4B', 'D4B__I_4B__Q4B', {}
    'J4', 'S', 'RECT', 'J4__L4A__L4B', {p.R_link, p.G_link, 0.5}
    'L4A', 'L', 'J4__L4A__L4B', 'I_4A__L4A', {p.L_4, p.R_4A, 1e-9, 0}
    'L4B', 'L', 'J4__L4A__L4B', 'I_4B__L4B', {p.L_4, p.R_4B, 1e-9, 0}
    'Q4A', 'Q', 'D4A__I_4A__Q4A', 'PGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q4B', 'Q', 'D4B__I_4B__Q4B', 'PGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    };
N = circuit_start(parts, {'BUS', 'PGND', 'RECT'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.is_mode_3(n) = double(double(p.mode==3));
    o.Link_Driver_4(n) = o.is_mode_3(n);
    if hit_1(n)
        o.d(n) = in.d(n);
        o.sample_AB(n) = x.sample_AB;
        o.balance(n) = (p.K_bal)*o.sample_AB(n);
        o.d_A(n) = -o.balance(n)+o.d(n);
        o.d_B(n) = o.balance(n)+o.d(n);
    else
        o.d(n) = o.d(n-1);
        o.sample_AB(n) = o.sample_AB(n-1);
        o.balance(n) = o.balance(n-1);
        o.d_A(n) = o.d_A(n-1);
        o.d_B(n) = o.d_B(n-1);
    end
    o.GATE_EN(n) = in.GATE_EN(n);
    o.triangle_A(n) = p.tri(mod(round(t(n)/(p.Ts_sim)), numel(p.tri)) + 1);
    o.triangle_B(n) = p.tri_B(mod(round(t(n)/(p.Ts_sim)), numel(p.tri_B)) + 1);
    o.pwm_A(n) = double(o.d_A(n) > o.triangle_A(n));
    o.pwm_B(n) = double(o.d_B(n) > o.triangle_B(n));
    o.gate_Q4A(n) = double(o.pwm_A(n) && o.GATE_EN(n));
    o.gate_Q4B(n) = double(o.pwm_B(n) && o.GATE_EN(n));
    o.Gate_Driver_4A(n) = (p.V_gate)*o.gate_Q4A(n);
    o.Gate_Driver_4B(n) = (p.V_gate)*o.gate_Q4B(n);
    o.S2PS_g4A(n) = o.Gate_Driver_4A(n);
    o.S2PS_g4B(n) = o.Gate_Driver_4B(n);
    N = circuit_step(N, [in.BUS(n), in.PGND(n), in.RECT(n)], [0, 0, 0, 0, o.Link_Driver_4(n), 0, 0, o.S2PS_g4A(n), o.S2PS_g4B(n)]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_4A__I(n, 1) = N.i(3);
    o.I_4B__I(n, 1) = N.i(4);
    o.PS2S_iA(n) = o.I_4A__I(n);
    o.PS2S_iB(n) = o.I_4B__I(n);
    o.difference(n) = o.PS2S_iA(n)-o.PS2S_iB(n);
    % states for the next step
    if hit_1(n)
        x.sample_AB = o.difference(n);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
