function o = verify_UP_Utility_Grid(in, p)
%VERIFY_UP_UTILITY_GRID  All equations of the module UP_Utility_Grid, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports L, N, V
%   p     mask values: t_vec, V_vec, f_grid, phase, t_plug, plug, R_plug, G_open, V_surge, t_surge, tau_1, tau_2, Ts_sim
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T01. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'t', 'Surge', 'V_rms_of_t', 'Sine', 'Shape_1_2_50us', 'v_mains', 'v_total', 'Plug_of_t', 'S2PS_v', 'S2PS_plug'}, o.(b{1}) = zeros(steps, 1); end
f.Shape_1_2_50us = exact_step([p.tau_2 0], [p.tau_1*p.tau_2 p.tau_1+p.tau_2 1], h);  x.Shape_1_2_50us = zeros(size(f.Shape_1_2_50us.B));
parts = {
    'Plug', 'S', 'Plug__V_grid', 'L', {p.R_plug, p.G_open, 0.5}
    'V_grid', 'V', 'Plug__V_grid', 'N', {}
    };
N = circuit_start(parts, {'L', 'N'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.t(n) = t(n);
    if t(n) >= p.t_surge, o.Surge(n) = p.V_surge; else, o.Surge(n) = 0; end
    o.V_rms_of_t(n) = interp1(p.t_vec, p.V_vec, min(max(o.t(n), p.t_vec(1)), p.t_vec(end)));
    o.Sine(n) = sqrt(2)*sin(2*pi*p.f_grid*t(n) + p.phase);
    o.Shape_1_2_50us(n) = f.Shape_1_2_50us.C*x.Shape_1_2_50us;
    o.v_mains(n) = o.V_rms_of_t(n)*o.Sine(n);
    o.v_total(n) = o.v_mains(n)+o.Shape_1_2_50us(n);
    o.Plug_of_t(n) = interp1(p.t_plug, p.plug, min(max(o.t(n), p.t_plug(1)), p.t_plug(end)));
    o.S2PS_v(n) = o.v_total(n);
    o.S2PS_plug(n) = o.Plug_of_t(n);
    N = circuit_step(N, [in.L(n), in.N(n)], [o.S2PS_plug(n), o.S2PS_v(n)]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    % states for the next step
    x.Shape_1_2_50us = f.Shape_1_2_50us.A*x.Shape_1_2_50us + f.Shape_1_2_50us.B*o.Surge(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
