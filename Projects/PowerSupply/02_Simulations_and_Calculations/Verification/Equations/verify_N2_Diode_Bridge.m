function o = verify_N2_Diode_Bridge(in, p)
%VERIFY_N2_DIODE_BRIDGE  All equations of the module N2_Diode_Bridge, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports L_A, N_A, PGND, RECT_A, V
%   p     mask values: mode, Vf, Rf, R_link, G_link
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T02. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'is_mode_3', 'Link_Driver_3', 'PS2S_1', 'PS2S_2'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 7.692307692307692e-06);  % steps of the blocks with sample time 7.69231 us
parts = {
    'D1', 'D', 'D1__D3__J4__V_D1', 'D1__I_D1', {p.Vf, p.Rf, 1e-8}
    'D2', 'D', 'D2__D4__J5', 'RECT_A', {p.Vf, p.Rf, 1e-8}
    'D3', 'D', 'PGND', 'D1__D3__J4__V_D1', {p.Vf, p.Rf, 1e-8}
    'D4', 'D', 'PGND', 'D2__D4__J5', {p.Vf, p.Rf, 1e-8}
    'I_D1', 'A', 'D1__I_D1', 'RECT_A', {}
    'J4', 'S', 'L_A', 'D1__D3__J4__V_D1', {p.R_link, p.G_link, 0.5}
    'J5', 'S', 'N_A', 'D2__D4__J5', {p.R_link, p.G_link, 0.5}
    'V_D1', 'U', 'D1__D3__J4__V_D1', 'RECT_A', {}
    };
N = circuit_start(parts, {'L_A', 'N_A', 'PGND', 'RECT_A'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.is_mode_3(n) = double(double(p.mode==3));
    o.Link_Driver_3(n) = o.is_mode_3(n);
    N = circuit_step(N, [in.L_A(n), in.N_A(n), in.PGND(n), in.RECT_A(n)], [0, 0, 0, 0, 0, o.Link_Driver_3(n), o.Link_Driver_3(n), 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_D1__I(n, 1) = N.i(5);
    o.V_D1__V(n, 1) = N.v(8);
    if hit_1(n)
        o.PS2S_1(n) = o.I_D1__I(n);
        o.PS2S_2(n) = o.V_D1__V(n);
    else
        o.PS2S_1(n) = o.PS2S_1(n-1);
        o.PS2S_2(n) = o.PS2S_2(n-1);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
