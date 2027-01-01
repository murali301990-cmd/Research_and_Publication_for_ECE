function o = verify_N1_Flyback(in, p)
%VERIFY_N1_FLYBACK  All equations of the module N1_Flyback, step by step, without Simulink.
%   in.t  time of every step, s;  signals v_link;  potentials of the ports LGND, LINK, V
%   p     mask values: L_a, L_la_, n_a, R_qa, R_cl_, C_cl_, V_gate, V_th, G_off, V_bd, R_bd, R_link, V_fa, R_fa, C_a_, ESR_a, R_a_, V_aon, V_aoff, V_a_lo, V_a_off, D_a, I_alim, S_a, n_cyc, k_a, V_tl, K_pa_, K_ia_, a_opt, K_opt, sw, f_a, eta_a, V_bus_lo, V_bus_hi, v_cl0, v_a0, u_a0, on_0, Ts, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T05. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'switched', 'slope', 'V_TL431', 'v_link', 'above_100V', 'v_link_low', 'off', 'clock_65k', 'last_iQ', 'window', 'last_trip', 'soft_start', 'K_ia', 'last_v12', 'v12_low', 'divider', 'error', 'K_pa', 'TL431', 'opto', 'to_current', 'smaller', 'i_cmd', 'square', 'peak', 'half_L_f', 'trip_or_stay', 'i_in', 'tripped', 'S2PS_iAL', 'not_yet', 'gate_QA', 'Gate_Driver_A', 'S2PS_gA', 'eta', 'i_out', 'S2PS_iAA', 'aux_good', 'PS2S_iQ', 'PS2S_vQ', 'PS2S_iD', 'PS2S_v12'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 7.692307692307692e-06);  % steps of the blocks with sample time 7.69231 us
q.above_100V = 0;
x.last_iQ = 0;
x.last_trip = 0;
x.soft_start = p.on_0*p.I_alim;  r.soft_start = 0;
x.K_ia = p.u_a0;
x.last_v12 = p.v_a0;
x.opto = (p.a_opt)*(p.u_a0/p.a_opt);
q.aux_good = 0;
parts = {
    'C_A', 'C', 'C_A__I_AVA__I_DA__R_A__V_12', 'AGND', {p.C_a_, p.ESR_a, p.v_a0}
    'C_CL', 'C', 'C_CL__D_CL__R_CL', 'LINK', {p.C_cl_, p.R_link, p.v_cl0}
    'D_A', 'D', 'D_A__T_A', 'D_A__I_DA', {p.V_fa, p.R_fa, p.G_off}
    'D_CL', 'D', 'D_CL__L_A__Q_A__T_A__V_QA', 'C_CL__D_CL__R_CL', {p.V_bd, p.R_bd, p.G_off}
    'I_AVA', 'I', 'AGND', 'C_A__I_AVA__I_DA__R_A__V_12', {}
    'I_AVL', 'I', 'LINK', 'LGND', {}
    'I_DA', 'A', 'D_A__I_DA', 'C_A__I_AVA__I_DA__R_A__V_12', {}
    'I_QA', 'A', 'I_QA__Q_A', 'LGND', {}
    'L_A', 'L', 'L_A__L_LA__T_A', 'D_CL__L_A__Q_A__T_A__V_QA', {p.L_a, p.R_link, 1e-9, 0}
    'L_LA', 'L', 'LINK', 'L_A__L_LA__T_A', {p.L_la_, p.R_link, 1e-9, 0}
    'Q_A', 'Q', 'D_CL__L_A__Q_A__T_A__V_QA', 'I_QA__Q_A', {p.R_qa, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'R_A', 'R', 'C_A__I_AVA__I_DA__R_A__V_12', 'AGND', {p.R_a_}
    'R_CL', 'R', 'LINK', 'C_CL__D_CL__R_CL', {p.R_cl_}
    'T_A', 'X', 'L_A__L_LA__T_A', 'D_CL__L_A__Q_A__T_A__V_QA', {p.n_a, 'AGND', 'D_A__T_A'}
    'V_12', 'U', 'C_A__I_AVA__I_DA__R_A__V_12', 'AGND', {}
    'V_QA', 'U', 'D_CL__L_A__Q_A__T_A__V_QA', 'LGND', {}
    };
N = circuit_start(parts, {'LGND', 'LINK', 'AGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.switched(n) = double(p.sw);
    o.slope(n) = double(p.S_a);
    o.V_TL431(n) = double(p.V_tl);
    if hit_1(n)
        o.v_link(n) = in.v_link(n);
        if o.v_link(n) >= p.V_a_lo, q.above_100V = 1; elseif o.v_link(n) <= p.V_a_off, q.above_100V = 0; end,  o.above_100V(n) = q.above_100V*(1) + (1 - q.above_100V)*(0);
        o.v_link_low(n) = min(max(o.v_link(n), p.V_bus_lo), p.V_bus_hi);
        o.off(n) = double(~o.above_100V(n));
    else
        o.v_link(n) = o.v_link(n-1);
        o.above_100V(n) = o.above_100V(n-1);
        o.v_link_low(n) = o.v_link_low(n-1);
        o.off(n) = o.off(n-1);
    end
    o.clock_65k(n) = 1*(mod(round(t(n)/(p.Ts)), p.n_cyc) < round(p.D_a*p.n_cyc));
    o.last_iQ(n) = x.last_iQ;
    o.window(n) = double(o.above_100V(n) && o.clock_65k(n) && o.switched(n));
    o.last_trip(n) = x.last_trip;
    if o.off(n) ~= 0 || r.soft_start ~= 0, o.soft_start(n) = p.on_0*p.I_alim; else, o.soft_start(n) = x.soft_start; end
    if false, o.K_ia(n) = p.u_a0; else, o.K_ia(n) = x.K_ia; end
    o.last_v12(n) = x.last_v12;
    o.v12_low(n) = min(max(o.last_v12(n), 1), p.V_bus_hi);
    o.divider(n) = (p.k_a)*o.last_v12(n);
    o.error(n) = -o.divider(n)+o.V_TL431(n);
    o.K_pa(n) = (p.K_pa_)*o.error(n);
    o.TL431(n) = o.K_pa(n)+o.K_ia(n);
    o.opto(n) = (p.a_opt)*o.TL431(n) + (1 - (p.a_opt))*x.opto;
    o.to_current(n) = (p.K_opt)*o.opto(n);
    o.smaller(n) = min(o.to_current(n), o.soft_start(n));
    o.i_cmd(n) = min(max(o.smaller(n), 0), p.I_alim);
    o.square(n) = o.i_cmd(n)*o.i_cmd(n);
    o.peak(n) = double(o.last_iQ(n) > o.i_cmd(n));
    o.half_L_f(n) = (0.5*p.L_a*p.f_a*(1 - p.sw))*o.square(n);
    o.trip_or_stay(n) = double(o.peak(n) || o.last_trip(n));
    o.i_in(n) = o.half_L_f(n)/o.v_link_low(n);
    o.tripped(n) = double(o.window(n) && o.trip_or_stay(n));
    o.S2PS_iAL(n) = o.i_in(n);
    o.not_yet(n) = double(~o.tripped(n));
    o.gate_QA(n) = double(o.window(n) && o.not_yet(n));
    o.Gate_Driver_A(n) = (p.V_gate)*o.gate_QA(n);
    o.S2PS_gA(n) = o.Gate_Driver_A(n);
    o.eta(n) = (p.eta_a)*o.half_L_f(n);
    o.i_out(n) = o.eta(n)/o.v12_low(n);
    o.S2PS_iAA(n) = o.i_out(n);
    if o.last_v12(n) >= p.V_aon, q.aux_good = 1; elseif o.last_v12(n) <= p.V_aoff, q.aux_good = 0; end,  o.aux_good(n) = q.aux_good*(1) + (1 - q.aux_good)*(0);
    N = circuit_step(N, [in.LGND(n), in.LINK(n), 0], [0, 0, 0, 0, o.S2PS_iAA(n), o.S2PS_iAL(n), 0, 0, 0, 0, o.S2PS_gA(n), 0, 0, 0, 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_DA__I(n, 1) = N.i(7);
    o.I_QA__I(n, 1) = N.i(8);
    o.V_12__V(n, 1) = N.v(15);
    o.V_QA__V(n, 1) = N.v(16);
    o.PS2S_iQ(n) = o.I_QA__I(n);
    o.PS2S_vQ(n) = o.V_QA__V(n);
    o.PS2S_iD(n) = o.I_DA__I(n);
    o.PS2S_v12(n) = o.V_12__V(n);
    % states for the next step
    x.last_iQ = o.PS2S_iQ(n);
    x.last_trip = o.tripped(n);
    x.soft_start = min(max(o.soft_start(n) + (p.Ts)*o.slope(n), 0), p.I_alim);  r.soft_start = o.off(n);
    x.K_ia = min(max(o.K_ia(n) + (p.Ts)*(p.K_ia_)*o.error(n), 0), p.I_alim/p.K_opt);
    x.last_v12 = o.PS2S_v12(n);
    x.opto = o.opto(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
