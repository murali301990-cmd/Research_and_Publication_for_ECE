function r = g7_spectrum(o)
%G7_SPECTRUM  Noise at the LISN between 0.1 and 5 MHz, calculated from the logged voltages (independent of the meter).
%   Last 2 ms, resampled every 10 ns and averaged with a Hann window. r.L, r.DM, r.CM are the RMS values of the harmonics in dBuV.
s = o.logsout.getElement('vL').Values;  te = s.Time(end);  T = min(2e-3, te/2);  t = te - T + (0:round(T/1e-8) - 1)*1e-8;
g = @(n) one(o.logsout.getElement(n).Values, t);
L = g('vL');  N = g('vN');  n = numel(t);  w = 1 - cos(2*pi*(0:n-1)/n);
r.f = 1e5*(1:50);  k = round(r.f*T) + 1;
q = {'L', L; 'DM', (L - N)/2; 'CM', (L + N)/2};
for j = 1:3, F = abs(fft(q{j,2}.*w))/n*sqrt(2);  r.(q{j,1}) = 20*log10(max(F(k), 1e-9)*1e6); end
end

function y = one(s, t)
[u, k] = unique(s.Time, 'last');  d = squeeze(s.Data);  y = interp1(u, d(k), t, 'linear', 'extrap');
end
