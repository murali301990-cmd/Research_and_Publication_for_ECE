function o = verify_N1_Boost_CCM(in, p)
%VERIFY_N1_BOOST_CCM  All equations of the module N1_Boost_CCM, step by step, without Simulink.
%   in.t  time of every step, s;  signals GATE_EN, d, pwm;  potentials of the ports BUS, PGND, RECT, V
%   p     mask values: mode, N_1, i_tab, phi_tab, R_L1_, V_f, R_f, Vf_D6, R_D6, R_on, V_gate, V_th, G_off, V_bd, R_bd, t_stuck, V_avg, R_avg, V_bus0, R_link, G_link, Ts_sim, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T03. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'one', 'is_mode_1', 'is_mode_5', 'Link_Driver_11', 'Link_Driver_12', 'pwm', 'GATE_EN', 'stuck', 'pwm_or_stuck', 'gate_Q1', 'Gate_Driver_1', 'hold_v', 'hold_i', 'S2PS_g1', 'd', 'd_on', 'off_share', 'v_sw', 'i_out', 'S2PS_v', 'S2PS_i', 'PS2S_iL', 'PS2S_iQ', 'PS2S_iD', 'PS2S_vSW', 'PS2S_vB', 'PS2S_iX'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
x.hold_v = p.V_bus0;
x.hold_i = 0;
parts = {
    'D5', 'D', 'D5__I_Q1__J11__V_SW', 'D5__I_D5', {p.V_f, p.R_f, 1e-8}
    'D6', 'D', 'RECT', 'BUS', {p.Vf_D6, p.R_D6, 1e-8}
    'D_AVG', 'D', 'D_AVG__I_X', 'D_AVG__V_AVG', {p.V_avg, p.R_avg, 1e-8}
    'I_AVG', 'I', 'PGND', 'BUS', {}
    'I_D5', 'A', 'D5__I_D5', 'BUS', {}
    'I_L1', 'A', 'I_L1__R_L1', 'I_L1__J11__J12', {}
    'I_Q1', 'A', 'D5__I_Q1__J11__V_SW', 'I_Q1__Q1', {}
    'I_X', 'A', 'I_X__J12', 'D_AVG__I_X', {}
    'J11', 'S', 'I_L1__J11__J12', 'D5__I_Q1__J11__V_SW', {p.R_link, p.G_link, 0.5}
    'J12', 'S', 'I_L1__J11__J12', 'I_X__J12', {p.R_link, p.G_link, 0.5}
    'L1', 'K', 'RECT', 'L1__R_L1', {p.N_1, 1e-9, 0, p.i_tab, p.phi_tab}
    'Q1', 'Q', 'I_Q1__Q1', 'PGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    'R_L1', 'R', 'L1__R_L1', 'I_L1__R_L1', {p.R_L1_}
    'V_AVG', 'V', 'D_AVG__V_AVG', 'PGND', {}
    'V_BUS1', 'U', 'BUS', 'PGND', {}
    'V_SW', 'U', 'D5__I_Q1__J11__V_SW', 'PGND', {}
    };
N = circuit_start(parts, {'BUS', 'PGND', 'RECT'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.one(n) = double(1);
    o.is_mode_1(n) = double(double(p.mode==1));
    o.is_mode_5(n) = double(double(p.mode==5));
    o.Link_Driver_11(n) = o.is_mode_1(n);
    o.Link_Driver_12(n) = o.is_mode_5(n);
    o.pwm(n) = in.pwm(n);
    o.GATE_EN(n) = in.GATE_EN(n);
    if t(n) >= p.t_stuck, o.stuck(n) = 1; else, o.stuck(n) = 0; end
    o.pwm_or_stuck(n) = double(o.stuck(n) || o.pwm(n));
    o.gate_Q1(n) = double(o.pwm_or_stuck(n) && o.GATE_EN(n));
    o.Gate_Driver_1(n) = (p.V_gate)*o.gate_Q1(n);
    o.hold_v(n) = x.hold_v;
    o.hold_i(n) = x.hold_i;
    o.S2PS_g1(n) = o.Gate_Driver_1(n);
    if hit_1(n)
        o.d(n) = in.d(n);
    else
        o.d(n) = o.d(n-1);
    end
    o.d_on(n) = o.GATE_EN(n)*o.d(n);
    o.off_share(n) = o.one(n)-o.d_on(n);
    o.v_sw(n) = o.off_share(n)*o.hold_v(n);
    o.i_out(n) = o.off_share(n)*o.hold_i(n);
    o.S2PS_v(n) = o.v_sw(n);
    o.S2PS_i(n) = o.i_out(n);
    N = circuit_step(N, [in.BUS(n), in.PGND(n), in.RECT(n)], [0, 0, 0, o.S2PS_i(n), 0, 0, 0, 0, o.Link_Driver_11(n), o.Link_Driver_12(n), 0, o.S2PS_g1(n), 0, o.S2PS_v(n), 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_D5__I(n, 1) = N.i(5);
    o.I_L1__I(n, 1) = N.i(6);
    o.I_Q1__I(n, 1) = N.i(7);
    o.I_X__I(n, 1) = N.i(8);
    o.V_BUS1__V(n, 1) = N.v(15);
    o.V_SW__V(n, 1) = N.v(16);
    o.PS2S_iL(n) = o.I_L1__I(n);
    o.PS2S_iQ(n) = o.I_Q1__I(n);
    o.PS2S_iD(n) = o.I_D5__I(n);
    o.PS2S_vSW(n) = o.V_SW__V(n);
    o.PS2S_vB(n) = o.V_BUS1__V(n);
    o.PS2S_iX(n) = o.I_X__I(n);
    % states for the next step
    x.hold_v = o.PS2S_vB(n);
    x.hold_i = o.PS2S_iX(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
