function y = HBPS_S0_tier2_block(u)
%HBPS_S0_TIER2_BLOCK  Connects the tested supervisor (HBPS_S0_supervisor.m) to the Simulink model.
%   Runs every 1 ms. u = [time; 10 measurements; 9 settings], y = [7 commands; mode; grid chain].
persistent s
if u(1) <= 0, s = []; end
in = struct('bias_ok', u(1) >= 0.05, 'ac_ok', u(2) > 0.5, 'V400', u(3), 'V_LLC', u(4), 'V48', u(5), 'V_pack', u(6), 'batt_ok', u(7) > 0.5, ...
    'fault', u(8) > 0.5, 'fault_now', u(9) > 0.5, 'dis_on', u(10) > 0.5, 'reset', u(11) > 0.5);
n = {'V400_on', 'V400_off', 'V48_on', 'V48_off', 't_ac_lost', 't_ac_good', 't_return', 't_pfc_ramp', 't_llc_ramp'};
p = cell2struct(num2cell(u(12:20)), n(:), 1);
[s, c] = HBPS_S0_supervisor(s, in, p);
y = double([c.pfc_en; c.llc_en; c.dis_en; c.arm_ups; c.chg_en; c.out_en; c.clear; s.mode; s.g]);
end
