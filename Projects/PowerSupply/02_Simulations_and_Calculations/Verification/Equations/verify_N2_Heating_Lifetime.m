function o = verify_N2_Heating_Lifetime(in, p)
%VERIFY_N2_HEATING_LIFETIME  All equations of the module N2_Heating_Lifetime, step by step, without Simulink.
%   in.t  time of every step, s;  signals i_C
%   p     mask values: t_m, T_min, lim, mean_c, ESR_lf, ESR_hf, R_th, T_air_, L_0, T_0, k_L_, Ts_sim, Ts_ctrl
%   o     one column for each block output, with the name of the block
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T04. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'T_air', 'T_rated', 'i_C', 'meter_on', 'mean_cycle', 'square_all', 'square_lf', 'sum_all', 'sum_lf', 'time_on', 'T_low', 'mean_all', 'mean_lf', 'I_C_rms', 'hf_part', 'I_lf_rms', 'not_negative', 'I_hf_rms', 'heat_hf', 'heat_lf', 'P_C', 'rise_C', 'T_hot', 'cooler_by', 'k_L', 'power_of_2', 'life'}, o.(b{1}) = zeros(steps, 1); end
x.mean_cycle = zeros(1, numel(p.mean_c));
x.sum_all = 0;
x.sum_lf = 0;
x.time_on = 0;

for n = 1:steps
    o.T_air(n) = double(p.T_air_);
    o.T_rated(n) = double(p.T_0);
    o.i_C(n) = in.i_C(n);
    if t(n) >= p.t_m, o.meter_on(n) = 1; else, o.meter_on(n) = 0; end
    x.mean_cycle = [o.i_C(n), x.mean_cycle(1:end-1)];  o.mean_cycle(n) = sum((p.mean_c).*x.mean_cycle);
    o.square_all(n) = o.i_C(n)*o.i_C(n)*o.meter_on(n);
    o.square_lf(n) = o.mean_cycle(n)*o.mean_cycle(n)*o.meter_on(n);
    if false, o.sum_all(n) = 0; else, o.sum_all(n) = x.sum_all; end
    if false, o.sum_lf(n) = 0; else, o.sum_lf(n) = x.sum_lf; end
    if false, o.time_on(n) = 0; else, o.time_on(n) = x.time_on; end
    o.T_low(n) = min(max(o.time_on(n), p.T_min), p.lim);
    o.mean_all(n) = o.sum_all(n)/o.T_low(n);
    o.mean_lf(n) = o.sum_lf(n)/o.T_low(n);
    o.I_C_rms(n) = sqrt(o.mean_all(n));
    o.hf_part(n) = o.mean_all(n)-o.mean_lf(n);
    o.I_lf_rms(n) = sqrt(o.mean_lf(n));
    o.not_negative(n) = min(max(o.hf_part(n), 0), p.lim);
    o.I_hf_rms(n) = sqrt(o.not_negative(n));
    o.heat_hf(n) = (p.ESR_hf)*o.not_negative(n);
    o.heat_lf(n) = (p.ESR_lf)*o.mean_lf(n);
    o.P_C(n) = o.heat_hf(n)+o.heat_lf(n);
    o.rise_C(n) = (p.R_th)*o.P_C(n);
    o.T_hot(n) = o.rise_C(n)+o.T_air(n);
    o.cooler_by(n) = -o.T_hot(n)+o.T_rated(n);
    o.k_L(n) = (p.k_L_)*o.cooler_by(n);
    o.power_of_2(n) = exp(o.k_L(n));
    o.life(n) = (p.L_0)*o.power_of_2(n);
    % states for the next step
    x.sum_all = o.sum_all(n) + (p.Ts_sim)*o.square_all(n);
    x.sum_lf = o.sum_lf(n) + (p.Ts_sim)*o.square_lf(n);
    x.time_on = o.time_on(n) + (p.Ts_sim)*o.meter_on(n);
end
end
