function o = verify_N4_Power_Factor_Harmonics(in, p)
%VERIFY_N4_POWER_FACTOR_HARMONICS  All equations of the module N4_Power_Factor_Harmonics, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports L, L_A, N, V;  currents i_I_IN of the neighbour module, A
%   p     mask values: Ts_m, N_m, f_line, S_min, I1_sq_min, lim
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T02. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'PS2S_i', 'PS2S_v', 'i_sample', 'v_sample', 'sin_1', 'cos_1', 'i_i', 'i_v', 'v_v', 'i_sin', 'i_cos', 'mean_i_i', 'mean_i_v', 'mean_v_v', 'mean_i_sin', 'mean_i_cos', 'I_rms', 'V_rms', 'sin_sq', 'cos_sq', 'sum_sq', 'S', 'S_min', 'I1_sq', 'P_by_S', 'rest_sq', 'I1_min', 'no_neg', 'ratio', 'root', 'percent'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 7.692307692307692e-06);  % steps of the blocks with sample time 7.69231 us
hit_2 = is_step(t, 0.0001);  % steps of the blocks with sample time 100 us
x.mean_i_i = zeros(1, numel(ones(1,p.N_m)/p.N_m));
x.mean_i_v = zeros(1, numel(ones(1,p.N_m)/p.N_m));
x.mean_v_v = zeros(1, numel(ones(1,p.N_m)/p.N_m));
x.mean_i_sin = zeros(1, numel(ones(1,p.N_m)/p.N_m));
x.mean_i_cos = zeros(1, numel(ones(1,p.N_m)/p.N_m));
parts = {
    'I_IN', 'I', 'L', 'L_A', {}
    'V_IN', 'U', 'L_A', 'N', {}
    };
N = circuit_start(parts, {'L', 'L_A', 'N'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    N = circuit_step(N, [in.L(n), in.L_A(n), in.N(n)], [in.i_I_IN(n), 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.I_IN__I(n, 1) = N.i(1);
    o.V_IN__V(n, 1) = N.v(2);
    if hit_1(n)
        o.PS2S_i(n) = o.I_IN__I(n);
        o.PS2S_v(n) = o.V_IN__V(n);
    else
        o.PS2S_i(n) = o.PS2S_i(n-1);
        o.PS2S_v(n) = o.PS2S_v(n-1);
    end
    if hit_2(n)
        o.i_sample(n) = o.PS2S_i(n);
        o.v_sample(n) = o.PS2S_v(n);
        o.sin_1(n) = 1*sin(2*pi*p.f_line*t(n) + 0);
        o.cos_1(n) = 1*sin(2*pi*p.f_line*t(n) + pi/2);
        o.i_i(n) = o.i_sample(n)*o.i_sample(n);
        o.i_v(n) = o.i_sample(n)*o.v_sample(n);
        o.v_v(n) = o.v_sample(n)*o.v_sample(n);
        o.i_sin(n) = o.i_sample(n)*o.sin_1(n);
        o.i_cos(n) = o.i_sample(n)*o.cos_1(n);
        x.mean_i_i = [o.i_i(n), x.mean_i_i(1:end-1)];  o.mean_i_i(n) = sum((ones(1,p.N_m)/p.N_m).*x.mean_i_i);
        x.mean_i_v = [o.i_v(n), x.mean_i_v(1:end-1)];  o.mean_i_v(n) = sum((ones(1,p.N_m)/p.N_m).*x.mean_i_v);
        x.mean_v_v = [o.v_v(n), x.mean_v_v(1:end-1)];  o.mean_v_v(n) = sum((ones(1,p.N_m)/p.N_m).*x.mean_v_v);
        x.mean_i_sin = [o.i_sin(n), x.mean_i_sin(1:end-1)];  o.mean_i_sin(n) = sum((ones(1,p.N_m)/p.N_m).*x.mean_i_sin);
        x.mean_i_cos = [o.i_cos(n), x.mean_i_cos(1:end-1)];  o.mean_i_cos(n) = sum((ones(1,p.N_m)/p.N_m).*x.mean_i_cos);
        o.I_rms(n) = sqrt(o.mean_i_i(n));
        o.V_rms(n) = sqrt(o.mean_v_v(n));
        o.sin_sq(n) = o.mean_i_sin(n)*o.mean_i_sin(n);
        o.cos_sq(n) = o.mean_i_cos(n)*o.mean_i_cos(n);
        o.sum_sq(n) = o.sin_sq(n)+o.cos_sq(n);
        o.S(n) = o.I_rms(n)*o.V_rms(n);
        o.S_min(n) = min(max(o.S(n), p.S_min), p.lim);
        o.I1_sq(n) = (2)*o.sum_sq(n);
        o.P_by_S(n) = o.mean_i_v(n)/o.S_min(n);
        o.rest_sq(n) = o.mean_i_i(n)-o.I1_sq(n);
        o.I1_min(n) = min(max(o.I1_sq(n), p.I1_sq_min), p.lim);
        o.no_neg(n) = min(max(o.rest_sq(n), 0), p.lim);
        o.ratio(n) = o.no_neg(n)/o.I1_min(n);
        o.root(n) = sqrt(o.ratio(n));
        o.percent(n) = (100)*o.root(n);
    else
        o.i_sample(n) = o.i_sample(n-1);
        o.v_sample(n) = o.v_sample(n-1);
        o.sin_1(n) = o.sin_1(n-1);
        o.cos_1(n) = o.cos_1(n-1);
        o.i_i(n) = o.i_i(n-1);
        o.i_v(n) = o.i_v(n-1);
        o.v_v(n) = o.v_v(n-1);
        o.i_sin(n) = o.i_sin(n-1);
        o.i_cos(n) = o.i_cos(n-1);
        o.mean_i_i(n) = o.mean_i_i(n-1);
        o.mean_i_v(n) = o.mean_i_v(n-1);
        o.mean_v_v(n) = o.mean_v_v(n-1);
        o.mean_i_sin(n) = o.mean_i_sin(n-1);
        o.mean_i_cos(n) = o.mean_i_cos(n-1);
        o.I_rms(n) = o.I_rms(n-1);
        o.V_rms(n) = o.V_rms(n-1);
        o.sin_sq(n) = o.sin_sq(n-1);
        o.cos_sq(n) = o.cos_sq(n-1);
        o.sum_sq(n) = o.sum_sq(n-1);
        o.S(n) = o.S(n-1);
        o.S_min(n) = o.S_min(n-1);
        o.I1_sq(n) = o.I1_sq(n-1);
        o.P_by_S(n) = o.P_by_S(n-1);
        o.rest_sq(n) = o.rest_sq(n-1);
        o.I1_min(n) = o.I1_min(n-1);
        o.no_neg(n) = o.no_neg(n-1);
        o.ratio(n) = o.ratio(n-1);
        o.root(n) = o.root(n-1);
        o.percent(n) = o.percent(n-1);
    end
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
