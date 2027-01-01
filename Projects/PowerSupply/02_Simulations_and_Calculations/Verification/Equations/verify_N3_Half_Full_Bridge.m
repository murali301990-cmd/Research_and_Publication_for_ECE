function o = verify_N3_Half_Full_Bridge(in, p)
%VERIFY_N3_HALF_FULL_BRIDGE  All equations of the module N3_Half_Full_Bridge, step by step, without Simulink.
%   in.t  time of every step, s;  signals EN, theta, u;  potentials of the ports LGND, LINK, P1, P2, V
%   p     mask values: half_, full_, R_link, G_link, C_sp, ESR_f, v_cr0, R_on, V_gate, V_th, G_off, V_bd, R_bd, n_dead, Ts, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T05. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'half_cycle', 'half', 'Link_Driver_33', 'full', 'used_3', 'used_01', 'Link_Driver_31', 'Link_Driver_32', 'theta', 'u', 'EN', 'half_u', 'later', 'second_half', 'time_B', 'time_A', 'pulse_A', 'pulse_B', 'dead_A', 'dead_B', 'gA_01', 'gB_01', 'gate_B4', 'power_A', 'gate_B3', 'power_B', 'Gate_Driver_B1', 'S2PS_gB1', 'Gate_Driver_B4', 'S2PS_gB4', 'free_B', 'Gate_Driver_B2', 'S2PS_gB2', 'Gate_Driver_B3', 'S2PS_gB3', 'free_A', 'SR_B', 'SR_A'}, o.(b{1}) = zeros(steps, 1); end
x.dead_A = zeros(1, p.n_dead) + 0.0;
x.dead_B = zeros(1, p.n_dead) + 0.0;
o.both = zeros(steps, 2);
o.W3_01 = zeros(steps, 2);
parts = {
    'C_S1', 'C', 'LINK', 'C_S1__C_S2__J_B3', {p.C_sp, p.ESR_f, p.v_cr0}
    'C_S2', 'C', 'C_S1__C_S2__J_B3', 'LGND', {p.C_sp, p.ESR_f, p.v_cr0}
    'J_B1', 'S', 'J_B1__Q_B1__Q_B2', 'P1', {p.R_link, p.G_link, 0.5}
    'J_B2', 'S', 'J_B2__Q_B3__Q_B4', 'P2', {p.R_link, p.G_link, 0.5}
    'J_B3', 'S', 'C_S1__C_S2__J_B3', 'P2', {p.R_link, p.G_link, 0.5}
    'Q_B1', 'Q', 'LINK', 'J_B1__Q_B1__Q_B2', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q_B2', 'Q', 'J_B1__Q_B1__Q_B2', 'LGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q_B3', 'Q', 'LINK', 'J_B2__Q_B3__Q_B4', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q_B4', 'Q', 'J_B2__Q_B3__Q_B4', 'LGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    };
N = circuit_start(parts, {'LGND', 'LINK', 'P1', 'P2'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.half_cycle(n) = double(0.5);
    o.half(n) = double(p.half_);
    o.Link_Driver_33(n) = o.half(n);
    o.full(n) = double(p.full_);
    o.used_3(n) = double(o.half(n) || o.full(n));
    o.used_01(n) = o.used_3(n);
    o.Link_Driver_31(n) = o.used_01(n);
    o.Link_Driver_32(n) = o.full(n);
    o.theta(n) = in.theta(n);
    o.u(n) = in.u(n);
    o.EN(n) = in.EN(n);
    o.half_u(n) = (0.5)*o.u(n);
    o.later(n) = o.theta(n)-o.half_cycle(n);
    o.second_half(n) = double(o.later(n) >= 0);
    o.time_B(n) = double(o.later(n) < o.half_u(n));
    o.time_A(n) = double(o.theta(n) < o.half_u(n));
    o.pulse_A(n) = double(o.time_A(n) && o.used_3(n) && o.EN(n));
    o.pulse_B(n) = double(o.used_3(n) && o.second_half(n) && o.time_B(n) && o.EN(n));
    o.dead_A(n) = x.dead_A(end);
    o.dead_B(n) = x.dead_B(end);
    o.gA_01(n) = o.dead_A(n);
    o.gB_01(n) = o.dead_B(n);
    o.gate_B4(n) = o.gA_01(n)*o.full(n);
    o.power_A(n) = double(o.pulse_A(n) || o.dead_A(n));
    o.gate_B3(n) = o.gB_01(n)*o.full(n);
    o.power_B(n) = double(o.pulse_B(n) || o.dead_B(n));
    o.Gate_Driver_B1(n) = (p.V_gate)*o.gA_01(n);
    o.S2PS_gB1(n) = o.Gate_Driver_B1(n);
    o.Gate_Driver_B4(n) = (p.V_gate)*o.gate_B4(n);
    o.S2PS_gB4(n) = o.Gate_Driver_B4(n);
    o.free_B(n) = double(~o.power_A(n));
    o.Gate_Driver_B2(n) = (p.V_gate)*o.gB_01(n);
    o.S2PS_gB2(n) = o.Gate_Driver_B2(n);
    o.Gate_Driver_B3(n) = (p.V_gate)*o.gate_B3(n);
    o.S2PS_gB3(n) = o.Gate_Driver_B3(n);
    o.free_A(n) = double(~o.power_B(n));
    o.SR_B(n) = double(o.free_B(n) && o.used_3(n));
    o.SR_A(n) = double(o.free_A(n) && o.used_3(n));
    o.both(n, :) = [o.SR_A(n), o.SR_B(n)];
    o.W3_01(n, :) = o.both(n, :);
    N = circuit_step(N, [in.LGND(n), in.LINK(n), in.P1(n), in.P2(n)], [0, 0, o.Link_Driver_31(n), o.Link_Driver_32(n), o.Link_Driver_33(n), o.S2PS_gB1(n), o.S2PS_gB2(n), o.S2PS_gB3(n), o.S2PS_gB4(n)]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    % states for the next step
    x.dead_A = [o.pulse_A(n), x.dead_A(1:end-1)];
    x.dead_B = [o.pulse_B(n), x.dead_B(1:end-1)];
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
