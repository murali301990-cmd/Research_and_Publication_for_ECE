function r = g1_numbers(t, v, i)
%G1_NUMBERS  Power, power factor, distortion and harmonics of a line current over its last 20 ms cycle.
%   The same definitions as the meter of the guide, calculated separately, so that one checks the other.
%   r.H(n) is the RMS value of harmonic n, r.D and r.A are the shares of the Class D and Class A limits.
Tl = 0.02;  N = 20000;
[t, k] = unique(t);  v = v(k);  i = i(k);
tg = t(end) - Tl + (0:N-1).'*Tl/N;
v = interp1(t, v, tg);  i = interp1(t, i, tg);
r.P = mean(v.*i);  r.I = sqrt(mean(i.^2));  r.dc = mean(i);  r.pk = max(abs(i));
F = fft(i)/N*sqrt(2);  r.H = abs(F(2:41)).';
V1 = fft(v)/N*sqrt(2);
r.phi = angle(V1(2)) - angle(F(2));                       % positive: the current is late
r.PF = r.P/(sqrt(mean(v.^2))*r.I);  r.DPF = r.P/(sqrt(mean(v.^2))*r.H(1));
r.THD = 100*sqrt(max(r.I^2 - r.dc^2 - r.H(1)^2, 0))/r.H(1);  r.CF = r.pk/r.I;
A = inf(1, 40);  A([3 5 7 9 11 13]) = [2.30 1.14 0.77 0.40 0.33 0.21];  A(15:2:39) = 0.15*15./(15:2:39);
A([2 4 6]) = [1.08 0.43 0.30];  A(8:2:40) = 0.23*8./(8:2:40);
D = inf(1, 40);  D([3 5 7 9 11]) = [3.4 1.9 1.0 0.5 0.35];  D(13:2:39) = 3.85./(13:2:39);
D = min(D*r.P/1000, A);  D(2:2:40) = inf;                 % Class D: mA per watt, never more than Class A
r.limA = A;  r.limD = D;
[r.A, r.nA] = max(100*r.H(2:40)./A(2:40));  r.nA = r.nA + 1;
[r.D, r.nD] = max(100*r.H(2:40)./D(2:40));  r.nD = r.nD + 1;
end
