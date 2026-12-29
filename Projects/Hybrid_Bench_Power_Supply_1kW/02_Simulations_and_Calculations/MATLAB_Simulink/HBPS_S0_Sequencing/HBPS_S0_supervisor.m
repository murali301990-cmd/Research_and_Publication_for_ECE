function [s, cmd] = HBPS_S0_supervisor(s, in, p)
%HBPS_S0_SUPERVISOR  Tier 2 supervisor. Call it once every millisecond.
%
%   s   = memory of the supervisor. Pass [] the first time.
%   in  = measurements: bias_ok, ac_ok, V400, V_LLC, V48, batt_ok, fault, dis_on, reset
%   p   = numbers from HBPS_Parameter_Register.csv
%   cmd = pfc_en, llc_en, dis_en (battery discharge), arm_ups, chg_en, out_en
%
%   Two things run side by side:
%     s.g     grid chain:  0 IDLE, 1 PFC_START, 2 LLC_START, 3 GRID_READY
%     s.mode  system:      0 BIAS, 1 SELECT, 2 GRID_START, 3 GRID_RUN, 4 UPS_RUN, 5 LOCKOUT
%   s.why (reason of a lockout): 0 none, 1 no source, 2 hardware fault

Ts = 1e-3;
if isempty(s)
    s = struct('mode', 0, 'g', 0, 'why', 0, 't_good', 0, 't_lost', 0, 't_g', 0, 't_mode', 0, 't_ready', 0, 'out', false);
end
mode_old = s.mode;  g_old = s.g;

% How long the mains has been good, or lost
if in.ac_ok,  s.t_good = s.t_good + Ts;  s.t_lost = 0;
else,         s.t_lost = s.t_lost + Ts;  if s.t_lost >= p.t_ac_lost, s.t_good = 0; end
end
good = s.t_good >= p.t_ac_good;
lost = s.t_lost >= p.t_ac_lost;

% Grid chain. It also runs while the battery carries the load
if s.mode == 0 || s.mode == 5
    s.g = 0;
else
    switch s.g
        case 0, if good, s.g = 1; end
        case 1
            if lost, s.g = 0;
            elseif in.V400 > p.V400_on && s.t_g >= p.t_pfc_ramp + 0.02, s.g = 2; end
        case 2
            if in.V400 < p.V400_off, s.g = 0;
            elseif in.V_LLC > p.V48_on && s.t_g >= p.t_llc_ramp + 0.02, s.g = 3; end
        case 3, if in.V400 < p.V400_off || in.V_LLC < p.V48_on, s.g = 0; end
    end
end
if s.g == 3, s.t_ready = s.t_ready + Ts; else, s.t_ready = 0; end

% System
switch s.mode
    case 0
        if in.bias_ok && s.t_mode >= 0.010, s.mode = 1; end
    case 1
        if s.g >= 1, s.mode = 2;
        elseif s.t_mode >= 0.300 && ~in.ac_ok && in.batt_ok && in.V_pack > p.V48_on, s.mode = 4;
        elseif s.t_mode >= 1.000, s.mode = 5; s.why = 1; end
    case 2
        if s.g == 3, s.mode = 3; elseif s.g == 0, s.mode = 1; end
    case 3
        if in.dis_on, s.mode = 4;                       % the hardware comparator has already switched
        elseif in.V48 < p.V48_off, s.mode = 1; end      % no battery: the bus is gone
    case 4
        if s.g == 3 && s.t_ready >= p.t_return, s.mode = 3;
        elseif ~in.batt_ok
            if s.g == 3, s.mode = 3; else, s.mode = 5; s.why = 1; end
        end
    case 5
        if s.why == 2 && in.reset && ~in.fault_now, s.mode = 0; s.why = 0; end
        if s.why == 1 && in.ac_ok, s.mode = 0; s.why = 0; end
end

% A latched hardware fault beats everything
if in.fault && ~(mode_old == 5 && s.mode == 0), s.mode = 5; s.why = 2; s.g = 0; end

if s.mode ~= mode_old, s.t_mode = 0; else, s.t_mode = s.t_mode + Ts; end
if s.g ~= g_old, s.t_g = 0; else, s.t_g = s.t_g + Ts; end

% Commands. The hardware enable chain can still say no
run = s.mode == 3 || s.mode == 4;
if ~run || in.V48 < p.V48_off, s.out = false; elseif in.V48 > p.V48_on, s.out = true; end
cmd.pfc_en  = s.g >= 1;
cmd.llc_en  = s.g >= 2;
cmd.dis_en  = s.mode == 4;
cmd.arm_ups = run && in.batt_ok;
cmd.chg_en  = s.mode == 3 && in.batt_ok;
cmd.out_en  = s.out;
cmd.clear   = mode_old == 5 && s.mode == 0;
end
