function o = verify_N2_Two_Switch_Forward(in, p)
%VERIFY_N2_TWO_SWITCH_FORWARD  All equations of the module N2_Two_Switch_Forward, step by step, without Simulink.
%   in.t  time of every step, s;  signals EN, theta, u;  potentials of the ports LGND, LINK, P1, P2, V
%   p     mask values: used, R_link, G_link, R_on, V_gate, V_th, G_off, V_bd, R_bd, n_dead, Ts, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T05. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'used', 'used_2', 'Link_Driver_2', 'theta', 'u', 'EN', 'on_time', 'pulse_F', 'dead_time', 'Gate_Driver_F', 'SR_on', 'power_time', 'free_time', 'S2PS_gF', 'FW_on'}, o.(b{1}) = zeros(steps, 1); end
x.dead_time = zeros(1, p.n_dead) + 0.0;
o.both = zeros(steps, 2);
o.W2_01 = zeros(steps, 2);
parts = {
    'D_F1', 'D', 'LGND', 'D_F1__J_F1__Q_F1', {p.V_bd, p.R_bd, p.G_off}
    'D_F2', 'D', 'D_F2__J_F2__Q_F2', 'LINK', {p.V_bd, p.R_bd, p.G_off}
    'J_F1', 'S', 'D_F1__J_F1__Q_F1', 'P1', {p.R_link, p.G_link, 0.5}
    'J_F2', 'S', 'D_F2__J_F2__Q_F2', 'P2', {p.R_link, p.G_link, 0.5}
    'Q_F1', 'Q', 'LINK', 'D_F1__J_F1__Q_F1', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q_F2', 'Q', 'D_F2__J_F2__Q_F2', 'LGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    };
N = circuit_start(parts, {'LGND', 'LINK', 'P1', 'P2'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.used(n) = double(p.used);
    o.used_2(n) = double(p.used);
    o.Link_Driver_2(n) = o.used_2(n);
    o.theta(n) = in.theta(n);
    o.u(n) = in.u(n);
    o.EN(n) = in.EN(n);
    o.on_time(n) = double(o.theta(n) < o.u(n));
    o.pulse_F(n) = double(o.on_time(n) && o.EN(n) && o.used(n));
    o.dead_time(n) = x.dead_time(end);
    o.Gate_Driver_F(n) = (p.V_gate)*o.dead_time(n);
    o.SR_on(n) = double(o.pulse_F(n) && o.dead_time(n));
    o.power_time(n) = double(o.pulse_F(n) || o.dead_time(n));
    o.free_time(n) = double(~o.power_time(n));
    o.S2PS_gF(n) = o.Gate_Driver_F(n);
    o.FW_on(n) = double(o.free_time(n) && o.used(n));
    o.both(n, :) = [o.SR_on(n), o.FW_on(n)];
    o.W2_01(n, :) = o.both(n, :);
    N = circuit_step(N, [in.LGND(n), in.LINK(n), in.P1(n), in.P2(n)], [0, 0, o.Link_Driver_2(n), o.Link_Driver_2(n), o.S2PS_gF(n), o.S2PS_gF(n)]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    % states for the next step
    x.dead_time = [o.pulse_F(n), x.dead_time(1:end-1)];
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
