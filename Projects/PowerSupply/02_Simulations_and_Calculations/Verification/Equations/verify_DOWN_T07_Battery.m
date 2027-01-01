function o = verify_DOWN_T07_Battery(in, p)
%VERIFY_DOWN_T07_BATTERY  All equations of the module DOWN_T07_Battery, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports PACK, SGND, V
%   p     mask values: soc_tab, V_tab, R_pk_, Q_pk, soc_0, bat, k_fast, t_cut, R_link, G_link, Ts, Ts_ctrl
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T06. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'released', 'pack_switch', 'S2PS_pk', 'charge', 'V_of_charge', 'S2PS_oc', 'PS2S_ib', 'sample', 'per_Ah'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
x.charge = p.soc_0;
parts = {
    'I_BAT', 'A', 'I_BAT__R_PK', 'I_BAT__V_OC', {}
    'R_PK', 'R', 'R_PK__S_PACK', 'I_BAT__R_PK', {p.R_pk_}
    'S_PACK', 'S', 'PACK', 'R_PK__S_PACK', {p.R_link, p.G_link, 0.5}
    'V_OC', 'V', 'I_BAT__V_OC', 'SGND', {}
    };
N = circuit_start(parts, {'PACK', 'SGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.released(n) = double(p.bat);
    if t(n) >= p.t_cut, o.pack_switch(n) = 0; else, o.pack_switch(n) = 1; end
    o.S2PS_pk(n) = o.pack_switch(n);
    if hit_1(n)
        if false, o.charge(n) = p.soc_0; else, o.charge(n) = x.charge; end
        o.V_of_charge(n) = interp1(p.soc_tab, p.V_tab, min(max(o.charge(n), p.soc_tab(1)), p.soc_tab(end)));
        o.S2PS_oc(n) = o.V_of_charge(n);
    else
        o.charge(n) = o.charge(n-1);
        o.V_of_charge(n) = o.V_of_charge(n-1);
        o.S2PS_oc(n) = o.S2PS_oc(n-1);
    end
    N = circuit_step(N, [in.PACK(n), in.SGND(n)], [0, 0, o.S2PS_pk(n), o.S2PS_oc(n)]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_BAT__I(n, 1) = N.i(1);
    o.PS2S_ib(n) = o.I_BAT__I(n);
    if hit_1(n)
        o.sample(n) = o.PS2S_ib(n);
        o.per_Ah(n) = (p.k_fast/(3600*p.Q_pk))*o.sample(n);
    else
        o.sample(n) = o.sample(n-1);
        o.per_Ah(n) = o.per_Ah(n-1);
    end
    % states for the next step
    if hit_1(n)
        x.charge = min(max(o.charge(n) + (p.Ts_ctrl)*o.per_Ah(n), 0), 1);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
