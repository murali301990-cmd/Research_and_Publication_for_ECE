function o = verify_DOWN_T05_LLC(in, p)
%VERIFY_DOWN_T05_LLC  All equations of the module DOWN_T05_LLC, step by step, without Simulink.
%   in.t  time of every step, s;  signals BUS_OK;  potentials of the ports BUS, PGND, V
%   p     mask values: P_t, P_w, pulse, I_z, f_z, V_bus0, V_bus_lo, V_bus_hi, Ts_sim, Ts_log, Ts_ctrl
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T04. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'BUS_OK', 'last_vb', 't', 'vb_low', 'P_of_t', 'P_LLC', 'i_average', 'half_waves', 'i_LLC', 'probe', 'probe_sum', 'with_probe', 'S2PS_i', 'PS2S_vb'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
x.last_vb = p.V_bus0;
o.probe = zeros(steps, numel(2*pi*p.f_z));
parts = {
    'LLC_input', 'I', 'BUS', 'PGND', {}
    'V_IN', 'U', 'BUS', 'PGND', {}
    };
N = circuit_start(parts, {'BUS', 'PGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.BUS_OK(n) = in.BUS_OK(n);
    o.last_vb(n) = x.last_vb;
    o.t(n) = t(n);
    o.vb_low(n) = min(max(o.last_vb(n), p.V_bus_lo), p.V_bus_hi);
    o.P_of_t(n) = interp1(p.P_t, p.P_w, min(max(o.t(n), p.P_t(1)), p.P_t(end)));
    o.P_LLC(n) = o.BUS_OK(n)*o.P_of_t(n);
    o.i_average(n) = o.P_LLC(n)/o.vb_low(n);
    o.half_waves(n) = p.pulse(mod(round(t(n)/(p.Ts_sim)), numel(p.pulse)) + 1);
    o.i_LLC(n) = o.i_average(n)*o.half_waves(n);
    if hit_1(n)
        o.probe(n, :) = p.I_z*sin(2*pi*p.f_z*t(n) + 0);
        o.probe_sum(n) = sum(o.probe(n, :));
    else
        o.probe(n, :) = o.probe(n-1, :);
        o.probe_sum(n) = o.probe_sum(n-1);
    end
    o.with_probe(n) = o.i_LLC(n)+o.probe_sum(n);
    o.S2PS_i(n) = o.with_probe(n);
    N = circuit_step(N, [in.BUS(n), in.PGND(n)], [o.S2PS_i(n), 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_IN__V(n, 1) = N.v(2);
    o.PS2S_vb(n) = o.V_IN__V(n);
    % states for the next step
    x.last_vb = o.PS2S_vb(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
