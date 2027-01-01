function o = verify_N4_Phase_Shift_Bridge(in, p)
%VERIFY_N4_PHASE_SHIFT_BRIDGE  All equations of the module N4_Phase_Shift_Bridge, step by step, without Simulink.
%   in.t  time of every step, s;  signals EN, theta, u;  potentials of the ports LGND, LINK, P1, P2, V
%   p     mask values: used, R_link, G_link, R_on, V_gate, V_th, G_off, V_bd, R_bd, L_r5, R_r, C_leg, v_cr0, n_dead, Ts, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T05. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'used', 'one_cycle', 'Link_Driver_4', 'theta', 'u', 'EN', 'half_u', 'shifted', 'run', 'wrap', 'phase_C', 'phase_D', 'low_C0', 'low_D0', 'high_C', 'low_C', 'high_D', 'low_D', 'dead_C1', 'dead_C2', 'dead_D1', 'dead_D2', 'on_C1', 'on_C2', 'on_D1', 'on_D2', 'Gate_Driver_C1', 'S2PS_gC1', 'Gate_Driver_C2', 'S2PS_gC2', 'Gate_Driver_D1', 'S2PS_gD1', 'Gate_Driver_D2', 'S2PS_gD2', 'plus_now', 'plus_then', 'minus_now', 'minus_then', 'plus', 'minus', 'no_plus', 'no_minus', 'SR_B', 'SR_A', 'PS2S_vC', 'PS2S_vD'}, o.(b{1}) = zeros(steps, 1); end
x.dead_C1 = zeros(1, p.n_dead) + 0.0;
x.dead_C2 = zeros(1, p.n_dead) + 0.0;
x.dead_D1 = zeros(1, p.n_dead) + 0.0;
x.dead_D2 = zeros(1, p.n_dead) + 0.0;
o.both = zeros(steps, 2);
o.W4_01 = zeros(steps, 2);
parts = {
    'C_C', 'C', 'C_C__L_R4__Q_C1__Q_C2__V_C', 'LGND', {p.C_leg, p.R_link, p.v_cr0}
    'C_D', 'C', 'C_D__J_P2__Q_D1__Q_D2__V_D', 'LGND', {p.C_leg, p.R_link, p.v_cr0}
    'J_P1', 'S', 'J_P1__L_R4', 'P1', {p.R_link, p.G_link, 0.5}
    'J_P2', 'S', 'C_D__J_P2__Q_D1__Q_D2__V_D', 'P2', {p.R_link, p.G_link, 0.5}
    'L_R4', 'L', 'C_C__L_R4__Q_C1__Q_C2__V_C', 'J_P1__L_R4', {p.L_r5, p.R_r, 1e-9, 0}
    'Q_C1', 'Q', 'LINK', 'C_C__L_R4__Q_C1__Q_C2__V_C', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q_C2', 'Q', 'C_C__L_R4__Q_C1__Q_C2__V_C', 'LGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q_D1', 'Q', 'LINK', 'C_D__J_P2__Q_D1__Q_D2__V_D', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q_D2', 'Q', 'C_D__J_P2__Q_D1__Q_D2__V_D', 'LGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'V_C', 'U', 'C_C__L_R4__Q_C1__Q_C2__V_C', 'LGND', {}
    'V_D', 'U', 'C_D__J_P2__Q_D1__Q_D2__V_D', 'LGND', {}
    };
N = circuit_start(parts, {'LGND', 'LINK', 'P1', 'P2'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.used(n) = double(p.used);
    o.one_cycle(n) = double(1);
    o.Link_Driver_4(n) = o.used(n);
    o.theta(n) = in.theta(n);
    o.u(n) = in.u(n);
    o.EN(n) = in.EN(n);
    o.half_u(n) = (0.5)*o.u(n);
    o.shifted(n) = o.theta(n)-o.half_u(n);
    o.run(n) = double(o.EN(n) && o.used(n));
    o.wrap(n) = mod(o.shifted(n), o.one_cycle(n));
    o.phase_C(n) = double(o.theta(n) < 0.5);
    o.phase_D(n) = double(o.wrap(n) < 0.5);
    o.low_C0(n) = double(~o.phase_C(n));
    o.low_D0(n) = double(~o.phase_D(n));
    o.high_C(n) = double(o.phase_C(n) && o.run(n));
    o.low_C(n) = double(o.low_C0(n) && o.run(n));
    o.high_D(n) = double(o.phase_D(n) && o.run(n));
    o.low_D(n) = double(o.low_D0(n) && o.run(n));
    o.dead_C1(n) = x.dead_C1(end);
    o.dead_C2(n) = x.dead_C2(end);
    o.dead_D1(n) = x.dead_D1(end);
    o.dead_D2(n) = x.dead_D2(end);
    o.on_C1(n) = double(o.high_C(n) && o.dead_C1(n));
    o.on_C2(n) = double(o.low_C(n) && o.dead_C2(n));
    o.on_D1(n) = double(o.high_D(n) && o.dead_D1(n));
    o.on_D2(n) = double(o.low_D(n) && o.dead_D2(n));
    o.Gate_Driver_C1(n) = (p.V_gate)*o.on_C1(n);
    o.S2PS_gC1(n) = o.Gate_Driver_C1(n);
    o.Gate_Driver_C2(n) = (p.V_gate)*o.on_C2(n);
    o.S2PS_gC2(n) = o.Gate_Driver_C2(n);
    o.Gate_Driver_D1(n) = (p.V_gate)*o.on_D1(n);
    o.S2PS_gD1(n) = o.Gate_Driver_D1(n);
    o.Gate_Driver_D2(n) = (p.V_gate)*o.on_D2(n);
    o.S2PS_gD2(n) = o.Gate_Driver_D2(n);
    o.plus_now(n) = double(o.high_C(n) && o.low_D(n));
    o.plus_then(n) = double(o.dead_C1(n) && o.dead_D2(n));
    o.minus_now(n) = double(o.low_C(n) && o.high_D(n));
    o.minus_then(n) = double(o.dead_C2(n) && o.dead_D1(n));
    o.plus(n) = double(o.plus_now(n) || o.plus_then(n));
    o.minus(n) = double(o.minus_now(n) || o.minus_then(n));
    o.no_plus(n) = double(~o.plus(n));
    o.no_minus(n) = double(~o.minus(n));
    o.SR_B(n) = double(o.no_plus(n) && o.used(n));
    o.SR_A(n) = double(o.no_minus(n) && o.used(n));
    o.both(n, :) = [o.SR_A(n), o.SR_B(n)];
    o.W4_01(n, :) = o.both(n, :);
    N = circuit_step(N, [in.LGND(n), in.LINK(n), in.P1(n), in.P2(n)], [0, 0, o.Link_Driver_4(n), o.Link_Driver_4(n), 0, o.S2PS_gC1(n), o.S2PS_gC2(n), o.S2PS_gD1(n), o.S2PS_gD2(n), 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_C__V(n, 1) = N.v(10);
    o.V_D__V(n, 1) = N.v(11);
    o.PS2S_vC(n) = o.V_C__V(n);
    o.PS2S_vD(n) = o.V_D__V(n);
    % states for the next step
    x.dead_C1 = [o.high_C(n), x.dead_C1(1:end-1)];
    x.dead_C2 = [o.low_C(n), x.dead_C2(1:end-1)];
    x.dead_D1 = [o.high_D(n), x.dead_D1(1:end-1)];
    x.dead_D2 = [o.low_D(n), x.dead_D2(1:end-1)];
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
