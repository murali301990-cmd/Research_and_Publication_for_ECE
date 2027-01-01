function o = verify_N0_Bus_Link(in, p)
%VERIFY_N0_BUS_LINK  All equations of the module N0_Bus_Link, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports BUS, LGND, LINK, PGND, V;  currents i_I_LINK5 of the neighbour module, A
%   p     mask values: Ts_sim, Ts, Ts_log, V_bus0
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T05. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'last_vb', 'charge_before', 'S2PS_vb', 'charge', 'last_iL', 'sample', 'new_charge', 'by_step', 'S2PS_iB', 'PS2S_vb', 'PS2S_iL'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 7.692307692307692e-06);  % steps of the blocks with sample time 7.69231 us
x.last_vb = p.V_bus0;
x.charge_before = 0;
x.charge = 0;
x.last_iL = 0;
parts = {
    'I_BUS5', 'I', 'BUS', 'PGND', {}
    'I_LINK5', 'I', 'I_LINK5__V_LINK5', 'LINK', {}
    'V_BUS5', 'U', 'BUS', 'PGND', {}
    'V_LINK5', 'V', 'I_LINK5__V_LINK5', 'LGND', {}
    };
N = circuit_start(parts, {'BUS', 'LGND', 'LINK', 'PGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    if hit_1(n)
        o.last_vb(n) = x.last_vb;
        o.charge_before(n) = x.charge_before;
        o.S2PS_vb(n) = o.last_vb(n);
    else
        o.last_vb(n) = o.last_vb(n-1);
        o.charge_before(n) = o.charge_before(n-1);
        o.S2PS_vb(n) = o.S2PS_vb(n-1);
    end
    if false, o.charge(n) = 0; else, o.charge(n) = x.charge; end
    o.last_iL(n) = x.last_iL;
    if hit_1(n)
        o.sample(n) = o.charge(n);
        o.new_charge(n) = o.sample(n)-o.charge_before(n);
        o.by_step(n) = (1/p.Ts_sim)*o.new_charge(n);
        o.S2PS_iB(n) = o.by_step(n);
    else
        o.sample(n) = o.sample(n-1);
        o.new_charge(n) = o.new_charge(n-1);
        o.by_step(n) = o.by_step(n-1);
        o.S2PS_iB(n) = o.S2PS_iB(n-1);
    end
    N = circuit_step(N, [in.BUS(n), in.LGND(n), in.LINK(n), in.PGND(n)], [o.S2PS_iB(n), in.i_I_LINK5(n), 0, o.S2PS_vb(n)]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_LINK5__I(n, 1) = N.i(2);
    o.V_BUS5__V(n, 1) = N.v(3);
    if hit_1(n)
        o.PS2S_vb(n) = o.V_BUS5__V(n);
    else
        o.PS2S_vb(n) = o.PS2S_vb(n-1);
    end
    o.PS2S_iL(n) = o.I_LINK5__I(n);
    % states for the next step
    if hit_1(n)
        x.last_vb = o.PS2S_vb(n);
        x.charge_before = o.sample(n);
    end
    x.charge = o.charge(n) + (p.Ts)*o.last_iL(n);
    x.last_iL = o.PS2S_iL(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
