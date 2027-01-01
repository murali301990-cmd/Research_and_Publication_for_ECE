function o = verify_N1_Buck_Stage(in, p)
%VERIFY_N1_BUCK_STAGE  All equations of the module N1_Buck_Stage, step by step, without Simulink.
%   in.t  time of every step, s;  signals g_1, g_2;  potentials of the ports LX, SGND, VBUS48, VIN, V;  currents i_I_IN of the neighbour module, A
%   p     mask values: C_in_, ESR_in, v_480, L, R_L, i_L0, R_on, V_th, G_off, V_bd, R_bd, t_m, V_big, Ts, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T06. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'meter_on', 'g_1', 'g_2', 'S2PS_g1', 'S2PS_g2', 'heat_sum', 'time_on', 'T_low', 'P_mean', 'last_vin', 'last_iL1', 'PS2S_iin', 'PS2S_vin', 'PS2S_iQ1', 'PS2S_vA', 'PS2S_iL1', 'from_bus', 'to_choke', 'PS2S_iCin', 'heat_now', 'counts'}, o.(b{1}) = zeros(steps, 1); end
x.heat_sum = 0;
x.time_on = 0;
x.last_vin = p.v_480;
x.last_iL1 = p.i_L0;
parts = {
    'C_IN', 'C', 'VIN', 'C_IN__I_CIN', {p.C_in_, p.ESR_in, p.v_480}
    'I_CIN', 'A', 'C_IN__I_CIN', 'SGND', {}
    'I_IN', 'I', 'VBUS48', 'VIN', {}
    'I_L1', 'A', 'I_L1__L1', 'LX', {}
    'I_Q1', 'A', 'VIN', 'I_Q1__Q1', {}
    'L1', 'L', 'L1__Q1__Q2__V_SWA', 'I_L1__L1', {p.L, p.R_L, 1e-9, p.i_L0}
    'Q1', 'Q', 'I_Q1__Q1', 'L1__Q1__Q2__V_SWA', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q2', 'Q', 'L1__Q1__Q2__V_SWA', 'SGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'V_IN', 'U', 'VIN', 'SGND', {}
    'V_SWA', 'U', 'L1__Q1__Q2__V_SWA', 'SGND', {}
    };
N = circuit_start(parts, {'LX', 'SGND', 'VBUS48', 'VIN'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    if t(n) >= p.t_m, o.meter_on(n) = 1; else, o.meter_on(n) = 0; end
    o.g_1(n) = in.g_1(n);
    o.g_2(n) = in.g_2(n);
    o.S2PS_g1(n) = o.g_1(n);
    o.S2PS_g2(n) = o.g_2(n);
    if false, o.heat_sum(n) = 0; else, o.heat_sum(n) = x.heat_sum; end
    if false, o.time_on(n) = 0; else, o.time_on(n) = x.time_on; end
    o.T_low(n) = min(max(o.time_on(n), p.Ts), p.V_big);
    o.P_mean(n) = o.heat_sum(n)/o.T_low(n);
    o.last_vin(n) = x.last_vin;
    o.last_iL1(n) = x.last_iL1;
    N = circuit_step(N, [in.LX(n), in.SGND(n), in.VBUS48(n), in.VIN(n)], [0, 0, in.i_I_IN(n), 0, 0, 0, o.S2PS_g1(n), o.S2PS_g2(n), 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_CIN__I(n, 1) = N.i(2);
    o.I_IN__I(n, 1) = N.i(3);
    o.I_L1__I(n, 1) = N.i(4);
    o.I_Q1__I(n, 1) = N.i(5);
    o.V_IN__V(n, 1) = N.v(9);
    o.V_SWA__V(n, 1) = N.v(10);
    o.PS2S_iin(n) = o.I_IN__I(n);
    o.PS2S_vin(n) = o.V_IN__V(n);
    o.PS2S_iQ1(n) = o.I_Q1__I(n);
    o.PS2S_vA(n) = o.V_SWA__V(n);
    o.PS2S_iL1(n) = o.I_L1__I(n);
    o.from_bus(n) = o.PS2S_vin(n)*o.PS2S_iQ1(n);
    o.to_choke(n) = o.PS2S_vA(n)*o.PS2S_iL1(n);
    o.PS2S_iCin(n) = o.I_CIN__I(n);
    o.heat_now(n) = o.from_bus(n)-o.to_choke(n);
    o.counts(n) = o.heat_now(n)*o.meter_on(n);
    % states for the next step
    x.heat_sum = o.heat_sum(n) + (p.Ts)*o.counts(n);
    x.time_on = o.time_on(n) + (p.Ts)*o.meter_on(n);
    x.last_vin = o.PS2S_vin(n);
    x.last_iL1 = o.PS2S_iL1(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
