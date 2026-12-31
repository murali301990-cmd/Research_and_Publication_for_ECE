function o = verify_N1_Bus_Capacitor(in, p)
%VERIFY_N1_BUS_CAPACITOR  All equations of the module N1_Bus_Capacitor, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports BUS, PGND, V
%   p     mask values: C, ESR, V_bus0, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T04. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'PS2S_iC', 'PS2S_v'}, o.(b{1}) = zeros(steps, 1); end
parts = {
    'C_BUS', 'C', 'C_BUS__I_C', 'PGND', {p.C, p.ESR, p.V_bus0}
    'I_C', 'A', 'BUS', 'C_BUS__I_C', {}
    'V_BUS', 'U', 'BUS', 'PGND', {}
    };
N = circuit_start(parts, {'BUS', 'PGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    N = circuit_step(N, [in.BUS(n), in.PGND(n)], [0, 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_C__I(n, 1) = N.i(2);
    o.V_BUS__V(n, 1) = N.v(3);
    o.PS2S_iC(n) = o.I_C__I(n);
    o.PS2S_v(n) = o.V_BUS__V(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
