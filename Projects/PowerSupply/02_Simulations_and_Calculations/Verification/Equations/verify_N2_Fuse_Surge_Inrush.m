function o = verify_N2_Fuse_Surge_Inrush(in, p)
%VERIFY_N2_FUSE_SURGE_INRUSH  All equations of the module N2_Fuse_Surge_Inrush, step by step, without Simulink.
%   in.t  time of every step, s;  signals K1_ON;  potentials of the ports L_1, L_2, N_1, V
%   p     mask values: I_fuse, I2t_fuse, R_fuse, V_mov, R_mov, R_off, C_mov, R_inr, R_K1, G_open
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T01. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'K1_ON', 'K1_Driver', 'PS2S_i', 'PS2S_imov'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 3.846153846153846e-06);  % steps of the blocks with sample time 3.84615 us
hit_2 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
parts = {
    'F1', 'F', 'L_1', 'F1__I_AC', {p.R_fuse, 1e-8, p.I2t_fuse, p.I_fuse}
    'I_AC', 'A', 'F1__I_AC', 'I_AC__K1__RV1__R_INR', {}
    'I_RV1', 'A', 'I_RV1__RV1', 'N_1', {}
    'K1', 'S', 'I_AC__K1__RV1__R_INR', 'L_2', {p.R_K1, p.G_open, 0.5}
    'RV1', 'Z', 'I_AC__K1__RV1__R_INR', 'I_RV1__RV1', {p.V_mov, p.R_mov, p.R_off, p.C_mov*1e-9, 100e-6}
    'R_INR', 'R', 'I_AC__K1__RV1__R_INR', 'L_2', {p.R_inr}
    };
N = circuit_start(parts, {'L_1', 'L_2', 'N_1'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    if hit_2(n)
        o.K1_ON(n) = in.K1_ON(n);
        o.K1_Driver(n) = o.K1_ON(n);
    else
        o.K1_ON(n) = o.K1_ON(n-1);
        o.K1_Driver(n) = o.K1_Driver(n-1);
    end
    N = circuit_step(N, [in.L_1(n), in.L_2(n), in.N_1(n)], [0, 0, 0, o.K1_Driver(n), 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_AC__I(n, 1) = N.i(2);
    o.I_RV1__I(n, 1) = N.i(3);
    if hit_1(n)
        o.PS2S_i(n) = o.I_AC__I(n);
        o.PS2S_imov(n) = o.I_RV1__I(n);
    else
        o.PS2S_i(n) = o.PS2S_i(n-1);
        o.PS2S_imov(n) = o.PS2S_imov(n-1);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
