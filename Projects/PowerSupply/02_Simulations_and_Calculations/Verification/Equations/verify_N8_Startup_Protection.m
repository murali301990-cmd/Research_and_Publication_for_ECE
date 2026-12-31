function o = verify_N8_Startup_Protection(in, p)
%VERIFY_N8_STARTUP_PROTECTION  All equations of the module N8_Startup_Protection, step by step, without Simulink.
%   in.t  time of every step, s;  signals PFC_EN, i_1, i_3, i_5, i_A, i_B, v_5, v_rect;  potentials of the ports BUS, PGND, V
%   p     mask values: mode, I_trip, V_ovp, n_trip, V_soft, V_soft_ok, S_ref, V_bus_ref, V_bus0, Ts_ctrl, Ts_sim
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T03. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'is_mode_4', 'slope', 'v_rect', 'v_5', 'i_1', 'i_3', 'i_A', 'i_B', 'i_5', 'i_total', 'PS2S_vb', 'which_v', 'over_26A', 'over_430V', 'any_trip', 'trip_delay', 'keep', 'latch', 'no_trip', 'TRIP_01', 'last_step', 'PFC_EN', 'sample_vb', 'over_415V', 'no_pause', 'run_ok', 'stopped', 'gate_ok', 'RUN_01', 'GATE_01', 'soft_start'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
x.trip_delay = zeros(1, p.n_trip) + 0.0;
x.keep = 0;
x.last_step = 0;
x.sample_vb = p.V_bus0;
q.over_415V = 0;
x.soft_start = 0;  r.soft_start = 0;
parts = {
    'V_BUS', 'U', 'BUS', 'PGND', {}
    };
N = circuit_start(parts, {'BUS', 'PGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.is_mode_4(n) = double(double(p.mode==4));
    o.slope(n) = double(p.S_ref);
    N = circuit_step(N, [in.BUS(n), in.PGND(n)], [0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_BUS__V(n, 1) = N.v(1);
    o.v_rect(n) = in.v_rect(n);
    o.v_5(n) = in.v_5(n);
    o.i_1(n) = in.i_1(n);
    o.i_3(n) = in.i_3(n);
    o.i_A(n) = in.i_A(n);
    o.i_B(n) = in.i_B(n);
    o.i_5(n) = in.i_5(n);
    o.i_total(n) = o.i_1(n)+o.i_3(n)+o.i_A(n)+o.i_B(n)+o.i_5(n);
    o.PS2S_vb(n) = o.V_BUS__V(n);
    if o.is_mode_4(n) ~= 0, o.which_v(n) = o.v_5(n); else, o.which_v(n) = o.v_rect(n); end
    o.over_26A(n) = double(o.i_total(n) > p.I_trip);
    o.over_430V(n) = double(o.PS2S_vb(n) > p.V_ovp);
    o.any_trip(n) = double(o.over_26A(n) || o.over_430V(n));
    o.trip_delay(n) = x.trip_delay(end);
    o.keep(n) = x.keep;
    o.latch(n) = double(o.trip_delay(n) || o.keep(n));
    o.no_trip(n) = double(~o.latch(n));
    o.TRIP_01(n) = o.latch(n);
    o.last_step(n) = x.last_step;
    if hit_1(n)
        o.PFC_EN(n) = in.PFC_EN(n);
        o.sample_vb(n) = x.sample_vb;
        if o.sample_vb(n) >= p.V_soft, q.over_415V = 1; elseif o.sample_vb(n) <= p.V_soft_ok, q.over_415V = 0; end,  o.over_415V(n) = q.over_415V*(1) + (1 - q.over_415V)*(0);
        o.no_pause(n) = double(~o.over_415V(n));
    else
        o.PFC_EN(n) = o.PFC_EN(n-1);
        o.sample_vb(n) = o.sample_vb(n-1);
        o.over_415V(n) = o.over_415V(n-1);
        o.no_pause(n) = o.no_pause(n-1);
    end
    o.run_ok(n) = double(o.no_trip(n) && o.PFC_EN(n));
    o.stopped(n) = double(~o.run_ok(n));
    o.gate_ok(n) = double(o.no_pause(n) && o.run_ok(n));
    o.RUN_01(n) = o.run_ok(n);
    o.GATE_01(n) = o.gate_ok(n);
    if hit_1(n)
        if n == 1 || o.stopped(n) ~= 0 || r.soft_start ~= 0, o.soft_start(n) = min(max(o.sample_vb(n), 0), p.V_bus_ref); else, o.soft_start(n) = x.soft_start; end
    else
        o.soft_start(n) = o.soft_start(n-1);
    end
    % states for the next step
    x.trip_delay = [o.any_trip(n), x.trip_delay(1:end-1)];
    x.keep = o.latch(n);
    x.last_step = o.GATE_01(n);
    if hit_1(n)
        x.sample_vb = o.PS2S_vb(n);
        x.soft_start = min(max(o.soft_start(n) + (p.Ts_ctrl)*o.slope(n), 0), p.V_bus_ref);  r.soft_start = o.stopped(n);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
