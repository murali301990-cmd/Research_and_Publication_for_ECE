function o = verify_N3_Capacitor_Filter(in, p)
%VERIFY_N3_CAPACITOR_FILTER  All equations of the module N3_Capacitor_Filter, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports PE, PGND, RECT, RECT_A, V;  currents i_I_RECT of the neighbour module, A
%   p     mask values: C_in, ESR_in, use_CF, C_F_, ESR_F, V_F0, R_link, G_link, C_hs, R_hs
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T02. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'use_C_F', 'Link_Driver_10', 'PS2S_i', 'PS2S_v'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 7.692307692307692e-06);  % steps of the blocks with sample time 7.69231 us
parts = {
    'C_F', 'C', 'C_F__J10', 'PGND', {p.C_F_, p.ESR_F, p.V_F0}
    'C_HS', 'C', 'PGND', 'PE', {p.C_hs, p.R_hs, 0}
    'C_IN', 'C', 'RECT', 'PGND', {p.C_in, p.ESR_in, 0}
    'I_RECT', 'I', 'RECT_A', 'RECT', {}
    'J10', 'S', 'RECT', 'C_F__J10', {p.R_link, p.G_link, 0.5}
    'V_RECT', 'U', 'RECT', 'PGND', {}
    };
N = circuit_start(parts, {'PE', 'PGND', 'RECT', 'RECT_A'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.use_C_F(n) = double(p.use_CF);
    o.Link_Driver_10(n) = o.use_C_F(n);
    N = circuit_step(N, [in.PE(n), in.PGND(n), in.RECT(n), in.RECT_A(n)], [0, 0, 0, in.i_I_RECT(n), o.Link_Driver_10(n), 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_RECT__I(n, 1) = N.i(4);
    o.V_RECT__V(n, 1) = N.v(6);
    if hit_1(n)
        o.PS2S_i(n) = o.I_RECT__I(n);
        o.PS2S_v(n) = o.V_RECT__V(n);
    else
        o.PS2S_i(n) = o.PS2S_i(n-1);
        o.PS2S_v(n) = o.PS2S_v(n-1);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
