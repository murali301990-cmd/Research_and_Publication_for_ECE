function o = verify_N6_Converter_Filters(in, p)
%VERIFY_N6_CONVERTER_FILTERS  All equations of the module N6_Converter_Filters, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports A, B, BUS2, PGND, V
%   p     mask values: L_f, R_f, C_f, ESR_f, R_d, C_d, use_d, R_no, V_out0, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T04. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'PS2S_iA', 'PS2S_iB', 'PS2S_vA', 'PS2S_vB'}, o.(b{1}) = zeros(steps, 1); end
parts = {
    'C_DA', 'C', 'C_DA__R_DA', 'PGND', {p.C_d, p.ESR_f, p.V_out0}
    'C_DB', 'C', 'C_DB__R_DB', 'PGND', {p.C_d, p.ESR_f, p.V_out0}
    'C_FA', 'C', 'A', 'PGND', {p.C_f, p.ESR_f, p.V_out0}
    'C_FB', 'C', 'B', 'PGND', {p.C_f, p.ESR_f, p.V_out0}
    'I_A', 'A', 'I_A__L_FA', 'A', {}
    'I_B', 'A', 'I_B__L_FB', 'B', {}
    'L_FA', 'L', 'BUS2', 'I_A__L_FA', {p.L_f, p.R_f, 1e-9, 0}
    'L_FB', 'L', 'BUS2', 'I_B__L_FB', {p.L_f, p.R_f, 1e-9, 0}
    'R_DA', 'R', 'A', 'C_DA__R_DA', {p.R_d*p.use_d + p.R_no*(1 - p.use_d)}
    'R_DB', 'R', 'B', 'C_DB__R_DB', {p.R_d*p.use_d + p.R_no*(1 - p.use_d)}
    'V_A', 'U', 'A', 'PGND', {}
    'V_B', 'U', 'B', 'PGND', {}
    };
N = circuit_start(parts, {'A', 'B', 'BUS2', 'PGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    N = circuit_step(N, [in.A(n), in.B(n), in.BUS2(n), in.PGND(n)], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_A__I(n, 1) = N.i(5);
    o.I_B__I(n, 1) = N.i(6);
    o.V_A__V(n, 1) = N.v(11);
    o.V_B__V(n, 1) = N.v(12);
    o.PS2S_iA(n) = o.I_A__I(n);
    o.PS2S_iB(n) = o.I_B__I(n);
    o.PS2S_vA(n) = o.V_A__V(n);
    o.PS2S_vB(n) = o.V_B__V(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
