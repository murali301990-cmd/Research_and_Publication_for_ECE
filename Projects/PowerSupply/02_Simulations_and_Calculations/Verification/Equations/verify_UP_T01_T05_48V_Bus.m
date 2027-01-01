function o = verify_UP_T01_T05_48V_Bus(in, p)
%VERIFY_UP_T01_T05_48V_BUS  All equations of the module UP_T01_T05_48V_Bus, step by step, without Simulink.
%   in.t  time of every step, s;  signals TRIP_DC;  potentials of the ports SGND, VBUS48, V
%   p     mask values: V_src, L_up_, R_upx_, V_id, R_link, G_link, C_O_, ESR_O, R_path_, C_48_, ESR_48, v_480, t_P, P_tab, V_low, V_big, V_pg, V_pgoff, aux, t_off, t_on, t_ext, Ts, Ts_log
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T06. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'V_48nom', 'S2PS_src', 'supply_12V', 'TRIP_DC', 'mains_there', 'mains_back', 'other_trip', 'mains', 'any_trip', 'no_trip', 'topic_5_runs', 'trip_01', 'on_01', 'S2PS_on', 't', 'last_v48', 'P_of_t', 'above_44V', 'v_low', 'i_other', 'S2PS_i48', 'PS2S_v48'}, o.(b{1}) = zeros(steps, 1); end
x.last_v48 = p.v_480;
q.above_44V = 0;
parts = {
    'C_48', 'C', 'VBUS48', 'SGND', {p.C_48_, p.ESR_48, p.v_480}
    'C_O', 'C', 'C_O__D_UP__R_PATH', 'SGND', {p.C_O_, p.ESR_O, p.v_480}
    'D_UP', 'D', 'D_UP__L_UP__R_UPX', 'C_O__D_UP__R_PATH', {p.V_id, p.R_link, p.G_link}
    'LOAD_48', 'I', 'VBUS48', 'SGND', {}
    'L_UP', 'L', 'L_UP__R_UPX__S_MAINS', 'D_UP__L_UP__R_UPX', {p.L_up_, p.R_link, 1e-9, 0}
    'R_PATH', 'R', 'C_O__D_UP__R_PATH', 'VBUS48', {p.R_path_}
    'R_UPX', 'R', 'L_UP__R_UPX__S_MAINS', 'D_UP__L_UP__R_UPX', {p.R_upx_}
    'S_MAINS', 'S', 'S_MAINS__V_SRC', 'L_UP__R_UPX__S_MAINS', {p.R_link, p.G_link, 0.5}
    'V_48', 'U', 'VBUS48', 'SGND', {}
    'V_SRC', 'V', 'S_MAINS__V_SRC', 'SGND', {}
    };
N = circuit_start(parts, {'SGND', 'VBUS48'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.V_48nom(n) = double(p.V_src);
    o.S2PS_src(n) = o.V_48nom(n);
    o.supply_12V(n) = double(p.aux);
    o.TRIP_DC(n) = in.TRIP_DC(n);
    if t(n) >= p.t_off, o.mains_there(n) = 0; else, o.mains_there(n) = 1; end
    if t(n) >= p.t_on, o.mains_back(n) = 1; else, o.mains_back(n) = 0; end
    if t(n) >= p.t_ext, o.other_trip(n) = 1; else, o.other_trip(n) = 0; end
    o.mains(n) = double(o.mains_there(n) || o.mains_back(n));
    o.any_trip(n) = double(o.TRIP_DC(n) || o.other_trip(n));
    o.no_trip(n) = double(~o.any_trip(n));
    o.topic_5_runs(n) = double(o.mains(n) && o.no_trip(n));
    o.trip_01(n) = o.any_trip(n);
    o.on_01(n) = o.topic_5_runs(n);
    o.S2PS_on(n) = o.on_01(n);
    o.t(n) = t(n);
    o.last_v48(n) = x.last_v48;
    o.P_of_t(n) = interp1(p.t_P, p.P_tab, min(max(o.t(n), p.t_P(1)), p.t_P(end)));
    if o.last_v48(n) >= p.V_pg, q.above_44V = 1; elseif o.last_v48(n) <= p.V_pgoff, q.above_44V = 0; end,  o.above_44V(n) = q.above_44V*(1) + (1 - q.above_44V)*(0);
    o.v_low(n) = min(max(o.last_v48(n), p.V_low), p.V_big);
    o.i_other(n) = o.P_of_t(n)/o.v_low(n);
    o.S2PS_i48(n) = o.i_other(n);
    N = circuit_step(N, [in.SGND(n), in.VBUS48(n)], [0, 0, 0, o.S2PS_i48(n), 0, 0, 0, o.S2PS_on(n), 0, o.S2PS_src(n)]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_48__V(n, 1) = N.v(9);
    o.PS2S_v48(n) = o.V_48__V(n);
    % states for the next step
    x.last_v48 = o.PS2S_v48(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
