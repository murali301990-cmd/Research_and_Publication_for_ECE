function o = verify_N3_X_Capacitor_Discharge(in, p)
%VERIFY_N3_X_CAPACITOR_DISCHARGE  All equations of the module N3_X_Capacitor_Discharge, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports L_2, N_2, V
%   p     mask values: C_x2, ESR_x, V_x0, R_dis
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T01. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'PS2S_vx'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 3.846153846153846e-06);  % steps of the blocks with sample time 3.84615 us
parts = {
    'C_X2', 'C', 'L_2', 'N_2', {p.C_x2, p.ESR_x, p.V_x0}
    'R_DIS', 'R', 'L_2', 'N_2', {p.R_dis}
    'V_X', 'U', 'L_2', 'N_2', {}
    };
N = circuit_start(parts, {'L_2', 'N_2'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    N = circuit_step(N, [in.L_2(n), in.N_2(n)], [0, 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_X__V(n, 1) = N.v(3);
    if hit_1(n)
        o.PS2S_vx(n) = o.V_X__V(n);
    else
        o.PS2S_vx(n) = o.PS2S_vx(n-1);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
