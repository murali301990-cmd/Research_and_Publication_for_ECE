function o = verify_N4_Sync_Multiphase(in, p)
%VERIFY_N4_SYNC_MULTIPHASE  All equations of the module N4_Sync_Multiphase, step by step, without Simulink.
%   in.t  time of every step, s;  signals EN, w_A, w_B;  potentials of the ports OUT2, SGND, VIN, V
%   p     mask values: ph2, L, R_L, i_L0, R_on, V_th, G_off, V_bd, R_bd, V_gate, n_dead, sync, Ts, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T06. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'use_sync', 'EN', 'S2PS_g1b', 'S2PS_g2b', 'S2PS_g4b', 'S2PS_g3b', 'last_iL2', 'PS2S_iL2'}, o.(b{1}) = zeros(steps, 1); end
o.phases = zeros(steps, 2);
o.w_A = zeros(steps, 2);
o.w_B = zeros(steps, 2);
o.not_A = zeros(steps, 2);
o.not_B = zeros(steps, 2);
o.w_A_01 = zeros(steps, 2);
o.low_A = zeros(steps, 2);
o.w_B_01 = zeros(steps, 2);
o.high_B = zeros(steps, 2);
o.on_12 = zeros(steps, 2);
o.low_A_01 = zeros(steps, 2);
o.high_B_01 = zeros(steps, 2);
o.on_12_01 = zeros(steps, 2);
o.wanted = zeros(steps, 8);
o.allowed = zeros(steps, 8);
o.run = zeros(steps, 8);
o.dead_time = zeros(steps, 8);
x.dead_time = zeros(p.n_dead, 8) + 0.0;
o.gates = zeros(steps, 8);
o.Gate_Driver = zeros(steps, 8);
o.split_g = zeros(steps, 8);
x.last_iL2 = p.i_L0;
parts = {
    'I_L2', 'A', 'I_L2__L2', 'I_L2__Q3b__Q4b', {}
    'L2', 'L', 'L2__Q1b__Q2b', 'I_L2__L2', {p.L, p.R_L, 1e-9, p.i_L0}
    'Q1b', 'Q', 'VIN', 'L2__Q1b__Q2b', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q2b', 'Q', 'L2__Q1b__Q2b', 'SGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q3b', 'Q', 'I_L2__Q3b__Q4b', 'SGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q4b', 'Q', 'OUT2', 'I_L2__Q3b__Q4b', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    };
N = circuit_start(parts, {'OUT2', 'SGND', 'VIN'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.use_sync(n) = double(p.sync);
    o.phases(n, :) = double([1 p.ph2]);
    o.w_A(n, :) = in.w_A(n, :);
    o.w_B(n, :) = in.w_B(n, :);
    o.EN(n) = in.EN(n);
    o.not_A(n, :) = double(~o.w_A(n, :));
    o.not_B(n, :) = double(~o.w_B(n, :));
    o.w_A_01(n, :) = o.w_A(n, :);
    o.low_A(n, :) = double(o.not_A(n, :) & o.use_sync(n));
    o.w_B_01(n, :) = o.w_B(n, :);
    o.high_B(n, :) = double(o.use_sync(n) & o.not_B(n, :));
    o.on_12(n, :) = double(o.EN(n) & o.phases(n, :));
    o.low_A_01(n, :) = o.low_A(n, :);
    o.high_B_01(n, :) = o.high_B(n, :);
    o.on_12_01(n, :) = o.on_12(n, :);
    o.wanted(n, :) = [o.w_A_01(n, :), o.low_A_01(n, :), o.w_B_01(n, :), o.high_B_01(n, :)];
    o.allowed(n, :) = [o.on_12_01(n, :), o.on_12_01(n, :), o.on_12_01(n, :), o.on_12_01(n, :)];
    o.run(n, :) = double(o.wanted(n, :) & o.allowed(n, :));
    o.dead_time(n, :) = x.dead_time(end, :);
    o.gates(n, :) = double(o.run(n, :) & o.dead_time(n, :));
    o.Gate_Driver(n, :) = (p.V_gate)*o.gates(n, :);
    o.split_g(n, :) = o.Gate_Driver(n, :);
    o.S2PS_g1b(n) = o.split_g(n, 2);
    o.S2PS_g2b(n) = o.split_g(n, 4);
    o.S2PS_g4b(n) = o.split_g(n, 8);
    o.S2PS_g3b(n) = o.split_g(n, 6);
    o.last_iL2(n) = x.last_iL2;
    N = circuit_step(N, [in.OUT2(n), in.SGND(n), in.VIN(n)], [0, 0, o.S2PS_g1b(n), o.S2PS_g2b(n), o.S2PS_g3b(n), o.S2PS_g4b(n)]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_L2__I(n, 1) = N.i(1);
    o.PS2S_iL2(n) = o.I_L2__I(n);
    % states for the next step
    x.dead_time = [o.run(n, :); x.dead_time(1:end-1, :)];
    x.last_iL2 = o.PS2S_iL2(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
