function o = verify_N1_Half_and_Full_Wave(in, p)
%VERIFY_N1_HALF_AND_FULL_WAVE  All equations of the module N1_Half_and_Full_Wave, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports L_A, N_A, PGND, RECT_A, V
%   p     mask values: mode, Vf, Rf, n_T, R_link, G_link
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T02. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'is_mode_1', 'is_mode_2', 'Link_Driver_1', 'Link_Driver_2', 'PS2S_1', 'PS2S_2'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 7.692307692307692e-06);  % steps of the blocks with sample time 7.69231 us
parts = {
    'D11', 'D', 'D11__J1__V_D11', 'RECT_A', {p.Vf, p.Rf, 1e-8}
    'D12', 'D', 'D12__T11a__V_D12', 'RECT_A', {p.Vf, p.Rf, 1e-8}
    'D13', 'D', 'D13__T11b', 'RECT_A', {p.Vf, p.Rf, 1e-8}
    'J1', 'S', 'L_A', 'D11__J1__V_D11', {p.R_link, p.G_link, 0.5}
    'J2', 'S', 'N_A', 'PGND', {p.R_link, p.G_link, 0.5}
    'J3', 'S', 'L_A', 'J3__T11a__T11b', {p.R_link, p.G_link, 0.5}
    'T11a', 'X', 'J3__T11a__T11b', 'N_A', {p.n_T, 'D12__T11a__V_D12', 'PGND'}
    'T11b', 'X', 'J3__T11a__T11b', 'N_A', {p.n_T, 'PGND', 'D13__T11b'}
    'V_D11', 'U', 'D11__J1__V_D11', 'RECT_A', {}
    'V_D12', 'U', 'D12__T11a__V_D12', 'RECT_A', {}
    };
N = circuit_start(parts, {'L_A', 'N_A', 'PGND', 'RECT_A'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.is_mode_1(n) = double(double(p.mode==1));
    o.is_mode_2(n) = double(double(p.mode==2));
    o.Link_Driver_1(n) = o.is_mode_1(n);
    o.Link_Driver_2(n) = o.is_mode_2(n);
    N = circuit_step(N, [in.L_A(n), in.N_A(n), in.PGND(n), in.RECT_A(n)], [0, 0, 0, o.Link_Driver_1(n), o.Link_Driver_1(n), o.Link_Driver_2(n), 0, 0, 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_D11__V(n, 1) = N.v(9);
    o.V_D12__V(n, 1) = N.v(10);
    if hit_1(n)
        o.PS2S_1(n) = o.V_D11__V(n);
        o.PS2S_2(n) = o.V_D12__V(n);
    else
        o.PS2S_1(n) = o.PS2S_1(n-1);
        o.PS2S_2(n) = o.PS2S_2(n-1);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
