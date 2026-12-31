function o = verify_N4_Bus_Sensing(in, p)
%VERIFY_N4_BUS_SENSING  All equations of the module N4_Bus_Sensing, step by step, without Simulink.
%   in.t  time of every step, s;  potentials of the ports BUS, PGND, V
%   p     mask values: R_H_, R_Lo, C_F_, R_K, k_div, k_err, a_iso, K_a, a_adc, V_ref, LSB, K_back, V_bus0, Ts_sim, Ts_log, Ts_ctrl
%   o     one column for each block output, with the name of the block; v_, i_ voltage and current of every part; e_ potential of every inner node
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T04. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'PS2S_tap', 'last_tap', 'isolated_amp', 'diff_amp', 'filter_33us', 'adc_range', 'sample', 'adc_12bit', 'to_volts'}, o.(b{1}) = zeros(steps, 1); end
hit_1 = is_step(t, 1.5384615384615384e-05);  % steps of the blocks with sample time 15.3846 us
x.last_tap = p.V_bus0*p.k_div;
x.isolated_amp = (p.a_iso)*(p.V_bus0*p.k_div/p.a_iso);
x.filter_33us = (p.a_adc)*(p.V_bus0*p.k_div*p.K_a/p.a_adc);
parts = {
    'C_F', 'C', 'C_F__R_H__R_LO__V_TAP', 'PGND', {p.C_F_, p.R_K, p.V_bus0*p.k_div}
    'R_H', 'R', 'BUS', 'C_F__R_H__R_LO__V_TAP', {p.R_H_}
    'R_LO', 'R', 'C_F__R_H__R_LO__V_TAP', 'PGND', {p.R_Lo*p.k_err}
    'V_TAP', 'U', 'C_F__R_H__R_LO__V_TAP', 'PGND', {}
    };
N = circuit_start(parts, {'BUS', 'PGND'}, h);  V = zeros(steps, size(parts, 1));  I = V;  V2 = V;  I2 = V;  E = zeros(steps, numel(N.node));

for n = 1:steps
    N = circuit_step(N, [in.BUS(n), in.PGND(n)], [0, 0, 0, 0]);  V(n, :) = N.v;  I(n, :) = N.i;  V2(n, :) = N.v2;  I2(n, :) = N.i2;  E(n, :) = N.e;
    o.V_TAP__V(n, 1) = N.v(4);
    o.PS2S_tap(n) = o.V_TAP__V(n);
    o.last_tap(n) = x.last_tap;
    o.isolated_amp(n) = (p.a_iso)*o.last_tap(n) + (1 - (p.a_iso))*x.isolated_amp;
    o.diff_amp(n) = (p.K_a)*o.isolated_amp(n);
    o.filter_33us(n) = (p.a_adc)*o.diff_amp(n) + (1 - (p.a_adc))*x.filter_33us;
    o.adc_range(n) = min(max(o.filter_33us(n), 0), p.V_ref);
    if hit_1(n)
        o.sample(n) = o.adc_range(n);
        o.adc_12bit(n) = p.LSB*round(o.sample(n)/p.LSB);
        o.to_volts(n) = (p.K_back)*o.adc_12bit(n);
    else
        o.sample(n) = o.sample(n-1);
        o.adc_12bit(n) = o.adc_12bit(n-1);
        o.to_volts(n) = o.to_volts(n-1);
    end
    % states for the next step
    x.last_tap = o.PS2S_tap(n);
    x.isolated_amp = o.isolated_amp(n);
    x.filter_33us = o.filter_33us(n);
end
for k = 1:size(parts, 1), o.(['v_' parts{k,1}]) = V(:, k);  o.(['i_' parts{k,1}]) = I(:, k);  if any(parts{k,2} == 'XM'), o.(['v2_' parts{k,1}]) = V2(:, k);  o.(['i2_' parts{k,1}]) = I2(:, k); end, end
for k = N.np + 1:numel(N.node), o.(['e_' N.node{k}]) = E(:, k); end
end
