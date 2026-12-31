function o = verify_N5_Thyristor_Bridge(in, p)
%VERIFY_N5_THYRISTOR_BRIDGE  All equations of the module N5_Thyristor_Bridge, step by step, without Simulink.
%   in.t  time of every step, s;  signals AC_OK, v_ac;  potentials of the ports L_A, N_A, PGND, RECT_A, V
%   p     mask values: mode, a_t, a_deg, f_line, z_bp, t_lag_s, t_end, Ts_ctrl, V_T, R_T, I_H, V_GT, V_gate, G_T, Vf, Rf, R_link, G_link
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T02. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'is_mode_4', 'Link_Driver_4', 'one', 't_lag', 'on_4', 'v_ac', 'AC_OK', 'ok', 'run', 't', 'band_pass', 'alpha_of_t', 'to_seconds', 't_fire', 'sample', 'positive', 'negative', 'Half_timer', 'pulse_end', 'fire', 'gate_Q11', 'gate_Q12', 'Gate_Driver_11', 'Gate_Driver_12', 'S2PS_11', 'S2PS_12'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
f.band_pass = exact_step([4*pi*p.f_line*p.z_bp 0], [1 4*pi*p.f_line*p.z_bp (2*pi*p.f_line)^2], h);  x.band_pass = zeros(size(f.band_pass.B));
x.Half_timer = 0;  r.Half_timer = 0;
parts = {
    'D14', 'D', 'PGND', 'D14__J6__Q11', {p.Vf, p.Rf, 1e-8}
    'D15', 'D', 'PGND', 'D15__J7__Q12', {p.Vf, p.Rf, 1e-8}
    'J6', 'S', 'L_A', 'D14__J6__Q11', {p.R_link, p.G_link, 0.5}
    'J7', 'S', 'N_A', 'D15__J7__Q12', {p.R_link, p.G_link, 0.5}
    'Q11', 'T', 'D14__J6__Q11', 'RECT_A', {p.V_T, p.R_T, p.G_T, p.V_GT, p.I_H}
    'Q12', 'T', 'D15__J7__Q12', 'RECT_A', {p.V_T, p.R_T, p.G_T, p.V_GT, p.I_H}
    };
N = circuit_start(parts, {'L_A', 'N_A', 'PGND', 'RECT_A'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    o.is_mode_4(n) = double(double(p.mode==4));
    o.Link_Driver_4(n) = o.is_mode_4(n);
    o.one(n) = double(1);
    o.t_lag(n) = double(p.t_lag_s);
    o.on_4(n) = double(p.mode==4);
    if hit_1(n)
        o.v_ac(n) = in.v_ac(n);
        o.AC_OK(n) = in.AC_OK(n);
        o.ok(n) = o.AC_OK(n);
        o.run(n) = double(o.ok(n) && o.on_4(n) && o.on_4(n));
    else
        o.v_ac(n) = o.v_ac(n-1);
        o.AC_OK(n) = o.AC_OK(n-1);
        o.ok(n) = o.ok(n-1);
        o.run(n) = o.run(n-1);
    end
    o.t(n) = t(n);
    o.band_pass(n) = f.band_pass.C*x.band_pass;
    o.alpha_of_t(n) = interp1(p.a_t, p.a_deg, min(max(o.t(n), p.a_t(1)), p.a_t(end)));
    o.to_seconds(n) = (1/(360*p.f_line))*o.alpha_of_t(n);
    o.t_fire(n) = o.to_seconds(n)-o.t_lag(n);
    if hit_1(n)
        o.sample(n) = o.band_pass(n);
        o.positive(n) = double(o.sample(n) > 0);
        o.negative(n) = double(~o.positive(n));
        if n > 1 && o.positive(n) ~= r.Half_timer, o.Half_timer(n) = 0; else, o.Half_timer(n) = x.Half_timer; end
        o.pulse_end(n) = double(o.Half_timer(n) < p.t_end);
    else
        o.sample(n) = o.sample(n-1);
        o.positive(n) = o.positive(n-1);
        o.negative(n) = o.negative(n-1);
        o.Half_timer(n) = o.Half_timer(n-1);
        o.pulse_end(n) = o.pulse_end(n-1);
    end
    o.fire(n) = double(o.Half_timer(n) >= o.t_fire(n));
    o.gate_Q11(n) = double(o.pulse_end(n) && o.fire(n) && o.positive(n) && o.run(n));
    o.gate_Q12(n) = double(o.pulse_end(n) && o.fire(n) && o.negative(n) && o.run(n));
    o.Gate_Driver_11(n) = (p.V_gate)*o.gate_Q11(n);
    o.Gate_Driver_12(n) = (p.V_gate)*o.gate_Q12(n);
    o.S2PS_11(n) = o.Gate_Driver_11(n);
    o.S2PS_12(n) = o.Gate_Driver_12(n);
    N = circuit_step(N, [in.L_A(n), in.N_A(n), in.PGND(n), in.RECT_A(n)], [0, 0, o.Link_Driver_4(n), o.Link_Driver_4(n), o.S2PS_11(n), o.S2PS_12(n)]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    % states for the next step
    x.band_pass = f.band_pass.A*x.band_pass + f.band_pass.B*o.v_ac(n);
    if hit_1(n)
        x.Half_timer = o.Half_timer(n) + (p.Ts_ctrl)*o.one(n);  r.Half_timer = o.positive(n);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
