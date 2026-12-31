function o = verify_N2_Sizing_Meter(in, p)
%VERIFY_N2_SIZING_METER  All equations of the module N2_Sizing_Meter, step by step, without Simulink.
%   in.t  time of every step, s;  signals i_D, i_L, i_Q
%   p     mask values: t_m, T_min, lim, R_L1, i_tab, B_tab, R_on, k_sw, P_cap, R_thQ, V_f, R_f, R_thD, T_hs, Ts_sim, Ts_log, Ts_ctrl
%   o     one column for each block output, with the name of the block
%   Written by equation_kit.py from the wiring of the model. Equations: Annex A of the study guide T03. Comparison with the model: compare_equations.
t = in.t;  h = t(2) - t(1);  steps = numel(t);
for b = {'charge_Q1', 'T_heatsink', 'i_L', 'i_Q', 'i_D', 'meter_on', 'L_sq', 'L_av', 'Q_sq', 'D_sq', 'D_av', 'flux_L1', 'sum_L_sq', 'sum_L_av', 'sum_Q_sq', 'sum_D_sq', 'sum_D_av', 'time_on', 'T_low', 'mean_L_sq', 'mean_L_av', 'mean_Q_sq', 'mean_D_sq', 'mean_D_av', 'I_L_rms', 'copper_L1', 'switching_Q1', 'I_Q_rms', 'channel_Q1', 'I_D_rms', 'slope_D5', 'threshold_D5', 'P_Q1', 'P_D5', 'rise_Q1', 'rise_D5', 'T_Q1', 'T_D5'}, o.(b{1}) = zeros(steps, 1); end
x.sum_L_sq = 0;
x.sum_L_av = 0;
x.sum_Q_sq = 0;
x.sum_D_sq = 0;
x.sum_D_av = 0;
x.time_on = 0;

for n = 1:steps
    o.charge_Q1(n) = double(p.P_cap);
    o.T_heatsink(n) = double(p.T_hs);
    o.i_L(n) = in.i_L(n);
    o.i_Q(n) = in.i_Q(n);
    o.i_D(n) = in.i_D(n);
    if t(n) >= p.t_m, o.meter_on(n) = 1; else, o.meter_on(n) = 0; end
    o.L_sq(n) = o.i_L(n)*o.i_L(n)*o.meter_on(n);
    o.L_av(n) = o.i_L(n)*o.meter_on(n);
    o.Q_sq(n) = o.i_Q(n)*o.i_Q(n)*o.meter_on(n);
    o.D_sq(n) = o.i_D(n)*o.i_D(n)*o.meter_on(n);
    o.D_av(n) = o.i_D(n)*o.meter_on(n);
    o.flux_L1(n) = interp1(p.i_tab, p.B_tab, min(max(o.i_L(n), p.i_tab(1)), p.i_tab(end)));
    if false, o.sum_L_sq(n) = 0; else, o.sum_L_sq(n) = x.sum_L_sq; end
    if false, o.sum_L_av(n) = 0; else, o.sum_L_av(n) = x.sum_L_av; end
    if false, o.sum_Q_sq(n) = 0; else, o.sum_Q_sq(n) = x.sum_Q_sq; end
    if false, o.sum_D_sq(n) = 0; else, o.sum_D_sq(n) = x.sum_D_sq; end
    if false, o.sum_D_av(n) = 0; else, o.sum_D_av(n) = x.sum_D_av; end
    if false, o.time_on(n) = 0; else, o.time_on(n) = x.time_on; end
    o.T_low(n) = min(max(o.time_on(n), p.T_min), p.lim);
    o.mean_L_sq(n) = o.sum_L_sq(n)/o.T_low(n);
    o.mean_L_av(n) = o.sum_L_av(n)/o.T_low(n);
    o.mean_Q_sq(n) = o.sum_Q_sq(n)/o.T_low(n);
    o.mean_D_sq(n) = o.sum_D_sq(n)/o.T_low(n);
    o.mean_D_av(n) = o.sum_D_av(n)/o.T_low(n);
    o.I_L_rms(n) = sqrt(o.mean_L_sq(n));
    o.copper_L1(n) = (p.R_L1)*o.mean_L_sq(n);
    o.switching_Q1(n) = (p.k_sw)*o.mean_L_av(n);
    o.I_Q_rms(n) = sqrt(o.mean_Q_sq(n));
    o.channel_Q1(n) = (p.R_on)*o.mean_Q_sq(n);
    o.I_D_rms(n) = sqrt(o.mean_D_sq(n));
    o.slope_D5(n) = (p.R_f)*o.mean_D_sq(n);
    o.threshold_D5(n) = (p.V_f)*o.mean_D_av(n);
    o.P_Q1(n) = o.switching_Q1(n)+o.channel_Q1(n)+o.charge_Q1(n);
    o.P_D5(n) = o.slope_D5(n)+o.threshold_D5(n);
    o.rise_Q1(n) = (p.R_thQ)*o.P_Q1(n);
    o.rise_D5(n) = (p.R_thD)*o.P_D5(n);
    o.T_Q1(n) = o.rise_Q1(n)+o.T_heatsink(n);
    o.T_D5(n) = o.rise_D5(n)+o.T_heatsink(n);
    % states for the next step
    x.sum_L_sq = o.sum_L_sq(n) + (p.Ts_sim)*o.L_sq(n);
    x.sum_L_av = o.sum_L_av(n) + (p.Ts_sim)*o.L_av(n);
    x.sum_Q_sq = o.sum_Q_sq(n) + (p.Ts_sim)*o.Q_sq(n);
    x.sum_D_sq = o.sum_D_sq(n) + (p.Ts_sim)*o.D_sq(n);
    x.sum_D_av = o.sum_D_av(n) + (p.Ts_sim)*o.D_av(n);
    x.time_on = o.time_on(n) + (p.Ts_sim)*o.meter_on(n);
end
end
