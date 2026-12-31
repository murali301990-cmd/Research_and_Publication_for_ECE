function o = verify_DOWN_T06_T09_Converters(in, p)
%VERIFY_DOWN_T06_T09_CONVERTERS  All equations of the module DOWN_T06_T09_Converters, step by step, without Simulink.
%   in.t  time of every step, s;  signals RUN_AB;  potentials of the ports A, B, PGND, V
%   p     mask values: P_tA, P_wA, P_tB, P_wB, V_out0, V_bus_lo, V_bus_hi, Ts_sim, Ts_ctrl
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T04. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'RUN_AB', 't', 'last_vA', 'P_of_t_A', 'last_vB', 'P_of_t_B', 'v_low_A', 'v_low_B', 'P_A', 'P_B', 'i_in_A', 'i_in_B', 'S2PS_iA', 'S2PS_iB', 'PS2S_vA', 'PS2S_vB'}, o.(b{1}) = zeros(steps, 1); end
x.last_vA = p.V_out0;
x.last_vB = p.V_out0;
parts = {
    'Load_A', 'I', 'A', 'PGND', {}
    'Load_B', 'I', 'B', 'PGND', {}
    'V_IN_A', 'U', 'A', 'PGND', {}
    'V_IN_B', 'U', 'B', 'PGND', {}
    };
N = circuit_start(parts, {'A', 'B', 'PGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.RUN_AB(n) = in.RUN_AB(n);
    o.t(n) = t(n);
    o.last_vA(n) = x.last_vA;
    o.P_of_t_A(n) = interp1(p.P_tA, p.P_wA, min(max(o.t(n), p.P_tA(1)), p.P_tA(end)));
    o.last_vB(n) = x.last_vB;
    o.P_of_t_B(n) = interp1(p.P_tB, p.P_wB, min(max(o.t(n), p.P_tB(1)), p.P_tB(end)));
    o.v_low_A(n) = min(max(o.last_vA(n), p.V_bus_lo), p.V_bus_hi);
    o.v_low_B(n) = min(max(o.last_vB(n), p.V_bus_lo), p.V_bus_hi);
    o.P_A(n) = o.RUN_AB(n)*o.P_of_t_A(n);
    o.P_B(n) = o.RUN_AB(n)*o.P_of_t_B(n);
    o.i_in_A(n) = o.P_A(n)/o.v_low_A(n);
    o.i_in_B(n) = o.P_B(n)/o.v_low_B(n);
    o.S2PS_iA(n) = o.i_in_A(n);
    o.S2PS_iB(n) = o.i_in_B(n);
    N = circuit_step(N, [in.A(n), in.B(n), in.PGND(n)], [o.S2PS_iA(n), o.S2PS_iB(n), 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_IN_A__V(n, 1) = N.v(3);
    o.V_IN_B__V(n, 1) = N.v(4);
    o.PS2S_vA(n) = o.V_IN_A__V(n);
    o.PS2S_vB(n) = o.V_IN_B__V(n);
    % states for the next step
    x.last_vA = o.PS2S_vA(n);
    x.last_vB = o.PS2S_vB(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
