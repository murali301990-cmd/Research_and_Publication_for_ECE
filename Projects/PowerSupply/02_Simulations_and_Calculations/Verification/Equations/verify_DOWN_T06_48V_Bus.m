function o = verify_DOWN_T06_48V_Bus(in, p)
%VERIFY_DOWN_T06_48V_BUS  All equations of the module DOWN_T06_48V_Bus, step by step, without Simulink.
%   in.t  time of every step, s;  signals PG;  potentials of the ports SGND, VBUS48, V
%   p     mask values: C_48_, ESR_48, v_0, t_48, P_48, R_48_, V_48lo, V_bus_hi, t_sc, R_sc, G_link, Ts, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T05. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'PG', 't', 'last_v48', 'P_of_t', 'v_low', 'P_load', 'i_load', 'S2PS_i48', 'short_now', 'S2PS_sc', 'PS2S_v48'}, o.(b{1}) = zeros(steps, 1); end
x.last_v48 = p.v_0;
parts = {
    'C_48', 'C', 'VBUS48', 'SGND', {p.C_48_, p.ESR_48, p.v_0}
    'Load_48', 'I', 'VBUS48', 'SGND', {}
    'R_48', 'R', 'VBUS48', 'SGND', {p.R_48_}
    'S_SC', 'S', 'VBUS48', 'SGND', {p.R_sc, p.G_link, 0.5}
    'V_48', 'U', 'VBUS48', 'SGND', {}
    };
N = circuit_start(parts, {'SGND', 'VBUS48'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.PG(n) = in.PG(n);
    o.t(n) = t(n);
    o.last_v48(n) = x.last_v48;
    o.P_of_t(n) = interp1(p.t_48, p.P_48, min(max(o.t(n), p.t_48(1)), p.t_48(end)));
    o.v_low(n) = min(max(o.last_v48(n), p.V_48lo), p.V_bus_hi);
    o.P_load(n) = o.PG(n)*o.P_of_t(n);
    o.i_load(n) = o.P_load(n)/o.v_low(n);
    o.S2PS_i48(n) = o.i_load(n);
    if t(n) >= p.t_sc, o.short_now(n) = 1; else, o.short_now(n) = 0; end
    o.S2PS_sc(n) = o.short_now(n);
    N = circuit_step(N, [in.SGND(n), in.VBUS48(n)], [0, o.S2PS_i48(n), 0, o.S2PS_sc(n), 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_48__V(n, 1) = N.v(5);
    o.PS2S_v48(n) = o.V_48__V(n);
    % states for the next step
    x.last_v48 = o.PS2S_v48(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
