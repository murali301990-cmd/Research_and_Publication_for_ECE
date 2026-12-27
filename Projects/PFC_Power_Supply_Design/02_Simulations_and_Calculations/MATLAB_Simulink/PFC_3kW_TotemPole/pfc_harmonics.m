function H = pfc_harmonics(ts, Tl)
%PFC_HARMONICS  RMS value of harmonics 1 to 40 of a logged current, over its last line cycle.
%   The current is first averaged over each 10 us switching period, as an EMI filter would do.
Ts = 1e-5;  n = round(Tl/Ts);
q = cumtrapz(ts.Time, ts.Data);
[t, k] = unique(ts.Time);
edges = ts.Time(end) - Tl + (0:n)*Ts;
x = diff(interp1(t, q(k), edges, 'linear', 'extrap'))/Ts;
F = abs(fft(x))/n*sqrt(2);
H = F(2:41);
end
