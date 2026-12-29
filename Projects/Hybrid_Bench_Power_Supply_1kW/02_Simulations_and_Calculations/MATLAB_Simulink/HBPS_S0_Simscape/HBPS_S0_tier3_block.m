function y = HBPS_S0_tier3_block(u)
%HBPS_S0_TIER3_BLOCK  Tier 3 fast control, one call per 65 kHz cycle, like the interrupt in the MCU.
%   u = [time; V400; V_LLC; PFC on; LLC on; mains ok; 8 settings]
%   y = [PFC power in W; LLC output current in A]
%   The PFC voltage loop runs on every 10th call (6.5 kHz). The LLC loop runs on every call.
persistent n ref4 xi Pin refl xl
Ts = 1/65000;
if u(1) <= 0 || isempty(n), n = 0; ref4 = 0; xi = 0; Pin = 0; refl = 0; xl = 0; end
V400 = u(2);  V_LLC = u(3);  pfc = u(4) > 0.5;  llc = u(5) > 0.5;  ac = u(6) > 0.5;
V400_nom = u(7);  Kp = u(8);  Ki = u(9);  P_max = u(10);  t_pfc = u(11);  V48_nom = u(12);  I_max = u(13);  t_llc = u(14);

n = n + 1;
if ~pfc
    ref4 = 0;  xi = 0;  Pin = 0;
elseif n >= 10
    dt = 10*Ts;
    if ref4 == 0, ref4 = V400; end
    ref4 = min(V400_nom, ref4 + dt*(V400_nom - 325)/t_pfc);          % soft-start ramp
    er = ref4 - V400;  Pin = 0;
    if ac
        w = Kp*er + xi;  Pin = min(max(w, 0), P_max);
        if w == Pin, xi = xi + Ki*er*dt; end                         % frozen at the limit and in a mains gap
    end
end
if n >= 10, n = 0; end

if llc
    refl = min(V48_nom, refl + Ts*V48_nom/t_llc);  er = refl - V_LLC;
    w = 20*er + xl;  il = min(max(w, 0), I_max);
    if w == il, xl = xl + 2.5e4*er*Ts; end
else
    refl = V_LLC;  xl = 0;  il = 0;
end
y = [Pin; il];
end
