function o = verify_N1_Mains_Impedance(in, p)
%VERIFY_N1_MAINS_IMPEDANCE  All equations of the module N1_Mains_Impedance, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports L_1, L_IN, N_1, N_IN, V
%   p     mask values: R_L, L_L, R_N, L_N
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T01. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
parts = {
    'L_L', 'L', 'L_L__R_L', 'L_1', {p.L_L, 0, 1e-9, 0}
    'L_N', 'L', 'L_N__R_N', 'N_1', {p.L_N, 0, 1e-9, 0}
    'R_L', 'R', 'L_IN', 'L_L__R_L', {p.R_L}
    'R_N', 'R', 'N_IN', 'L_N__R_N', {p.R_N}
    };
N = circuit_start(parts, {'L_1', 'L_IN', 'N_1', 'N_IN'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    N = circuit_step(N, [in.L_1(n), in.L_IN(n), in.N_1(n), in.N_IN(n)], [0, 0, 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
