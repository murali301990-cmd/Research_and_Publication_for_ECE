function [P, Irms, pf, H] = pfc_power(out, Tl)
%PFC_POWER  Input power, RMS current, power factor and harmonics over the last line cycle.
k = out.log_v.Time >= out.log_v.Time(end) - Tl;
t = out.log_v.Time(k);  v = out.log_v.Data(k);  i = out.log_i.Data(k);
P    = trapz(t, v.*i)/Tl;
Irms = sqrt(trapz(t, i.^2)/Tl);
pf   = P/(sqrt(trapz(t, v.^2)/Tl)*Irms);
H    = pfc_harmonics(out.log_i, Tl);
end
