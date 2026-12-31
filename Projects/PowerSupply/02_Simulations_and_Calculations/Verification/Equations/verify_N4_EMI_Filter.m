function o = verify_N4_EMI_Filter(in, p)
%VERIFY_N4_EMI_FILTER  All equations of the module N4_EMI_Filter, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports L_3, L_4, N_3, N_4, PE, V
%   p     mask values: L_cm, k_cm, R_cm, G_cm, L_dm, R_dm, C_y, ESR_y, C_x1, C_xd, R_xd, ESR_x, V_x0
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T01. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
parts = {
    'C_X1', 'C', 'L_4', 'N_4', {p.C_x1, p.ESR_x, p.V_x0}
    'C_XD', 'C', 'C_XD__R_XD', 'N_4', {p.C_xd, p.ESR_x, p.V_x0}
    'C_Y1', 'C', 'C_Y1__L2__L3', 'PE', {p.C_y, p.ESR_y, 0}
    'C_Y2', 'C', 'N_4', 'PE', {p.C_y, p.ESR_y, 0}
    'L2', 'L', 'C_Y1__L2__L3', 'L_4', {p.L_dm, p.R_dm, 1e-9, 0}
    'L3', 'M', 'L_3', 'C_Y1__L2__L3', {p.L_cm, p.L_cm, p.k_cm, [p.R_cm p.R_cm], [p.G_cm p.G_cm], 'N_3', 'N_4'}
    'R_XD', 'R', 'L_4', 'C_XD__R_XD', {p.R_xd}
    };
N = circuit_start(parts, {'L_3', 'L_4', 'N_3', 'N_4', 'PE'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    N = circuit_step(N, [in.L_3(n), in.L_4(n), in.N_3(n), in.N_4(n), in.PE(n)], [0, 0, 0, 0, 0, 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
