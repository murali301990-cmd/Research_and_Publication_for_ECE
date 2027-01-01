function o = verify_DOWN_Bench_Output(in, p)
%VERIFY_DOWN_BENCH_OUTPUT  All equations of the module DOWN_Bench_Output, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports SGND, VBB, V
%   p     mask values: R_bb_, t_bb, I_tab, v_o0, t_sb, R_sb, G_link, Ts, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T06. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'t', 'last_vbb', 'I_of_t', 'has_voltage', 'i_load', 'S2PS_ibb', 'short_now', 'S2PS_sb', 'PS2S_vbb'}, o.(b{1}) = zeros(steps, 1); end
x.last_vbb = p.v_o0;
parts = {
    'LOAD_BB', 'I', 'VBB', 'SGND', {}
    'R_BB', 'R', 'VBB', 'SGND', {p.R_bb_}
    'S_SB', 'S', 'VBB', 'SGND', {p.R_sb, p.G_link, 0.5}
    'V_BB', 'U', 'VBB', 'SGND', {}
    };
N = circuit_start(parts, {'SGND', 'VBB'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.t(n) = t(n);
    o.last_vbb(n) = x.last_vbb;
    o.I_of_t(n) = interp1(p.t_bb, p.I_tab, min(max(o.t(n), p.t_bb(1)), p.t_bb(end)));
    o.has_voltage(n) = min(max(o.last_vbb(n), 0), 1);
    o.i_load(n) = o.has_voltage(n)*o.I_of_t(n);
    o.S2PS_ibb(n) = o.i_load(n);
    if t(n) >= p.t_sb, o.short_now(n) = 1; else, o.short_now(n) = 0; end
    o.S2PS_sb(n) = o.short_now(n);
    N = circuit_step(N, [in.SGND(n), in.VBB(n)], [o.S2PS_ibb(n), 0, o.S2PS_sb(n), 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_BB__V(n, 1) = N.v(4);
    o.PS2S_vbb(n) = o.V_BB__V(n);
    % states for the next step
    x.last_vbb = o.PS2S_vbb(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
