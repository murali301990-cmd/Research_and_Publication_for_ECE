function o = verify_N3_Critical_Conduction(in, p)
%VERIFY_N3_CRITICAL_CONDUCTION  All equations of the module N3_Critical_Conduction, step by step, without Simulink.
%   in.t  time of every step, s;  signals GATE_EN, g;  potentials of the ports BUS, PGND, RECT, V
%   p     mask values: mode, L_3, R_L3, V_f, R_f, K_3, I_z, Ts_ctrl, R_on, V_gate, V_th, G_off, V_bd, R_bd, R_link, G_link, Ts_sim, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T03. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'is_mode_2', 'Link_Driver_3', 'run', 'g', 'GATE_EN', 'next_step', 'timer', 'last_g', 't_on', 'on_phase', 'off_phase', 'gate_Q3', 'Gate_Driver_3', 'S2PS_g3', 'PS2S_i3', 'zero_current', 'start'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
hit_2 = is_step(t, 0.00015384615384615382);  % steps of the blocks with sample time 153.846 us
x.next_step = 0;
x.timer = 0;  r.timer = 0;
x.last_g = 0;
parts = {
    'D3', 'D', 'D3__I_L3__Q3', 'BUS', {p.V_f, p.R_f, 1e-8}
    'I_L3', 'A', 'I_L3__L3', 'D3__I_L3__Q3', {}
    'J3', 'S', 'RECT', 'J3__L3', {p.R_link, p.G_link, 0.5}
    'L3', 'L', 'J3__L3', 'I_L3__L3', {p.L_3, p.R_L3, 1e-9, 0}
    'Q3', 'Q', 'D3__I_L3__Q3', 'PGND', {p.R_on, p.G_off, p.V_th, p.V_bd, p.R_bd, p.G_off}
    };
N = circuit_start(parts, {'BUS', 'PGND', 'RECT'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.is_mode_2(n) = double(double(p.mode==2));
    o.Link_Driver_3(n) = o.is_mode_2(n);
    o.run(n) = double(1);
    if hit_2(n)
        o.g(n) = in.g(n);
    else
        o.g(n) = o.g(n-1);
    end
    o.GATE_EN(n) = in.GATE_EN(n);
    o.next_step(n) = x.next_step;
    if o.next_step(n) ~= 0 || r.timer ~= 0, o.timer(n) = 0; else, o.timer(n) = x.timer; end
    if hit_1(n)
        o.last_g(n) = x.last_g;
        o.t_on(n) = (p.K_3)*o.last_g(n);
    else
        o.last_g(n) = o.last_g(n-1);
        o.t_on(n) = o.t_on(n-1);
    end
    o.on_phase(n) = double(o.t_on(n) > o.timer(n));
    o.off_phase(n) = double(~o.on_phase(n));
    o.gate_Q3(n) = double(o.on_phase(n) && o.GATE_EN(n));
    o.Gate_Driver_3(n) = (p.V_gate)*o.gate_Q3(n);
    o.S2PS_g3(n) = o.Gate_Driver_3(n);
    N = circuit_step(N, [in.BUS(n), in.PGND(n), in.RECT(n)], [0, 0, o.Link_Driver_3(n), 0, o.S2PS_g3(n)]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_L3__I(n, 1) = N.i(2);
    o.PS2S_i3(n) = o.I_L3__I(n);
    o.zero_current(n) = double(o.PS2S_i3(n) < p.I_z);
    o.start(n) = double(o.off_phase(n) && o.zero_current(n));
    % states for the next step
    x.next_step = o.start(n);
    x.timer = o.timer(n) + (p.Ts_sim)*o.run(n);  r.timer = o.next_step(n);
    if hit_1(n)
        x.last_g = o.g(n);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
