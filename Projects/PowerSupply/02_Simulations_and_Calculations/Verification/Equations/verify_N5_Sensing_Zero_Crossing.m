function o = verify_N5_Sensing_Zero_Crossing(in, p)
%VERIFY_N5_SENSING_ZERO_CROSSING  All equations of the module N5_Sensing_Zero_Crossing, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports L_4, N_4, V
%   p     mask values: K_div, tau_f, V_adc, LSB, Ts_ctrl, V_zc, Ts_rms, N_rms
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T01. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'PS2S_vac', 'K_div', 'RC_filter', 'ADC_range', 'ADC_sample', 'ADC_12bit', 'to_volts', 'ZC_detector', 'RMS_sample', 'square', 'half_cycle_mean', 'root'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 3.846153846153846e-06);  % steps of the blocks with sample time 3.84615 us
hit_2 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
hit_3 = is_step(t, 0.00015384615384615382);  % steps of the blocks with sample time 153.846 us
f.RC_filter = exact_step([1], [p.tau_f 1], h);  x.RC_filter = zeros(size(f.RC_filter.B));
q.ZC_detector = 0;
x.half_cycle_mean = zeros(1, numel(ones(1,p.N_rms)/p.N_rms));
parts = {
    'V_AC', 'U', 'L_4', 'N_4', {}
    };
N = circuit_start(parts, {'L_4', 'N_4'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    N = circuit_step(N, [in.L_4(n), in.N_4(n)], [0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_AC__V(n, 1) = N.v(1);
    if hit_1(n)
        o.PS2S_vac(n) = o.V_AC__V(n);
        o.K_div(n) = (p.K_div)*o.PS2S_vac(n);
    else
        o.PS2S_vac(n) = o.PS2S_vac(n-1);
        o.K_div(n) = o.K_div(n-1);
    end
    o.RC_filter(n) = f.RC_filter.C*x.RC_filter;
    o.ADC_range(n) = min(max(o.RC_filter(n), -p.V_adc), p.V_adc);
    if hit_2(n)
        o.ADC_sample(n) = o.ADC_range(n);
        o.ADC_12bit(n) = p.LSB*round(o.ADC_sample(n)/p.LSB);
        o.to_volts(n) = (1/p.K_div)*o.ADC_12bit(n);
        if o.to_volts(n) >= p.V_zc, q.ZC_detector = 1; elseif o.to_volts(n) <= -p.V_zc, q.ZC_detector = 0; end,  o.ZC_detector(n) = q.ZC_detector*(1) + (1 - q.ZC_detector)*(0);
    else
        o.ADC_sample(n) = o.ADC_sample(n-1);
        o.ADC_12bit(n) = o.ADC_12bit(n-1);
        o.to_volts(n) = o.to_volts(n-1);
        o.ZC_detector(n) = o.ZC_detector(n-1);
    end
    if hit_3(n)
        o.RMS_sample(n) = o.to_volts(n);
        o.square(n) = o.RMS_sample(n)*o.RMS_sample(n);
        x.half_cycle_mean = [o.square(n), x.half_cycle_mean(1:end-1)];  o.half_cycle_mean(n) = sum((ones(1,p.N_rms)/p.N_rms).*x.half_cycle_mean);
        o.root(n) = sqrt(o.half_cycle_mean(n));
    else
        o.RMS_sample(n) = o.RMS_sample(n-1);
        o.square(n) = o.square(n-1);
        o.half_cycle_mean(n) = o.half_cycle_mean(n-1);
        o.root(n) = o.root(n-1);
    end
    % states for the next step
    x.RC_filter = f.RC_filter.A*x.RC_filter + f.RC_filter.B*o.K_div(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
