function o = verify_N2_Boost_Stage(in, p)
%VERIFY_N2_BOOST_STAGE  All equations of the module N2_Boost_Stage, step by step, without Simulink.
%   in.t  time of every step, s;  signals g_3, g_4;  potentials of the ports LX, OUT2, SGND, VBB, V;  currents i_I_OUT of the neighbour module, A
%   p     mask values: C_out_, ESR_o, v_o0, R_on, V_th, G_off, V_bd, R_bd, t_m, V_big, Ts, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T06. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'g_4', 'g_3', 'S2PS_g4', 'S2PS_g3', 'meter_on', 'heat_sum', 'time_on', 'T_low', 'P_mean', 'last_io', 'last_vo', 'PS2S_vB', 'PS2S_iLX', 'PS2S_vo', 'PS2S_iQ4', 'from_choke', 'to_output', 'heat_now', 'counts', 'PS2S_iCo', 'PS2S_io'}, o.(b{1}) = zeros(steps, 1); end
x.heat_sum = 0;
x.time_on = 0;
x.last_io = 0;
x.last_vo = p.v_o0;
parts = {
    'C_OUT', 'C', 'OUT2', 'C_OUT__I_COUT', {p.C_out_, p.ESR_o, p.v_o0}
    'I_COUT', 'A', 'C_OUT__I_COUT', 'SGND', {}
    'I_LX', 'A', 'LX', 'I_LX__Q3__Q4__V_SWB', {}
    'I_OUT', 'I', 'OUT2', 'VBB', {}
    'I_Q4', 'A', 'I_Q4__Q4', 'OUT2', {}
    'Q3', 'Q', 'I_LX__Q3__Q4__V_SWB', 'SGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'Q4', 'Q', 'I_Q4__Q4', 'I_LX__Q3__Q4__V_SWB', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'V_OUT', 'U', 'OUT2', 'SGND', {}
    'V_SWB', 'U', 'I_LX__Q3__Q4__V_SWB', 'SGND', {}
    };
N = circuit_start(parts, {'LX', 'OUT2', 'SGND', 'VBB'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.g_4(n) = in.g_4(n);
    o.g_3(n) = in.g_3(n);
    o.S2PS_g4(n) = o.g_4(n);
    o.S2PS_g3(n) = o.g_3(n);
    if t(n) >= p.t_m, o.meter_on(n) = 1; else, o.meter_on(n) = 0; end
    if false, o.heat_sum(n) = 0; else, o.heat_sum(n) = x.heat_sum; end
    if false, o.time_on(n) = 0; else, o.time_on(n) = x.time_on; end
    o.T_low(n) = min(max(o.time_on(n), p.Ts), p.V_big);
    o.P_mean(n) = o.heat_sum(n)/o.T_low(n);
    o.last_io(n) = x.last_io;
    o.last_vo(n) = x.last_vo;
    N = circuit_step(N, [in.LX(n), in.OUT2(n), in.SGND(n), in.VBB(n)], [0, 0, 0, in.i_I_OUT(n), 0, o.S2PS_g3(n), o.S2PS_g4(n), 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_COUT__I(n, 1) = N.i(2);
    o.I_LX__I(n, 1) = N.i(3);
    o.I_OUT__I(n, 1) = N.i(4);
    o.I_Q4__I(n, 1) = N.i(5);
    o.V_OUT__V(n, 1) = N.v(8);
    o.V_SWB__V(n, 1) = N.v(9);
    o.PS2S_vB(n) = o.V_SWB__V(n);
    o.PS2S_iLX(n) = o.I_LX__I(n);
    o.PS2S_vo(n) = o.V_OUT__V(n);
    o.PS2S_iQ4(n) = o.I_Q4__I(n);
    o.from_choke(n) = o.PS2S_vB(n)*o.PS2S_iLX(n);
    o.to_output(n) = o.PS2S_vo(n)*o.PS2S_iQ4(n);
    o.heat_now(n) = o.from_choke(n)-o.to_output(n);
    o.counts(n) = o.heat_now(n)*o.meter_on(n);
    o.PS2S_iCo(n) = o.I_COUT__I(n);
    o.PS2S_io(n) = o.I_OUT__I(n);
    % states for the next step
    x.heat_sum = o.heat_sum(n) + (p.Ts)*o.counts(n);
    x.time_on = o.time_on(n) + (p.Ts)*o.meter_on(n);
    x.last_io = o.PS2S_io(n);
    x.last_vo = o.PS2S_vo(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
