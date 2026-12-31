function o = verify_DOWN_T04_Bus_T05_LLC(in, p)
%VERIFY_DOWN_T04_BUS_T05_LLC  All equations of the module DOWN_T04_Bus_T05_LLC, step by step, without Simulink.
%   in.t  time of every step, s;  signals TRIP;  potentials of the ports BUS, PGND, V
%   p     mask values: C_bus_, ESR, V_bus0, P_t, P_w, V_ld_on, V_ld_off, V_bus_lo, V_bus_hi, Ts_sim, Ts_ctrl
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T03. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'TRIP', 'last_vb', 'no_trip', 't', 'LLC_385_350', 'P_of_t', 'vb_low', 'P_LLC', 'i_LLC', 'S2PS_i', 'PS2S_vb'}, o.(b{1}) = zeros(steps, 1); end
x.last_vb = p.V_bus0;
q.LLC_385_350 = 0;
parts = {
    'C_BUS', 'C', 'BUS', 'PGND', {p.C_bus_, p.ESR, p.V_bus0}
    'LLC_input', 'I', 'BUS', 'PGND', {}
    'V_BUS', 'U', 'BUS', 'PGND', {}
    };
N = circuit_start(parts, {'BUS', 'PGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.TRIP(n) = in.TRIP(n);
    o.last_vb(n) = x.last_vb;
    o.no_trip(n) = double(~o.TRIP(n));
    o.t(n) = t(n);
    if o.last_vb(n) >= p.V_ld_on, q.LLC_385_350 = 1; elseif o.last_vb(n) <= p.V_ld_off, q.LLC_385_350 = 0; end,  o.LLC_385_350(n) = q.LLC_385_350*(1) + (1 - q.LLC_385_350)*(0);
    o.P_of_t(n) = interp1(p.P_t, p.P_w, min(max(o.t(n), p.P_t(1)), p.P_t(end)));
    o.vb_low(n) = min(max(o.last_vb(n), p.V_bus_lo), p.V_bus_hi);
    o.P_LLC(n) = o.LLC_385_350(n)*o.no_trip(n)*o.P_of_t(n);
    o.i_LLC(n) = o.P_LLC(n)/o.vb_low(n);
    o.S2PS_i(n) = o.i_LLC(n);
    N = circuit_step(N, [in.BUS(n), in.PGND(n)], [0, o.S2PS_i(n), 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_BUS__V(n, 1) = N.v(3);
    o.PS2S_vb(n) = o.V_BUS__V(n);
    % states for the next step
    x.last_vb = o.PS2S_vb(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
