function r = g4_numbers(o, win)
%G4_NUMBERS  Numbers of the last line cycle, calculated from the logged signals (independent of the meter).
%   Currents are averaged over each switching period of 10 us, as an EMI filter would do.
%   win = [t1 t2] also keeps the raw currents in this time window.
Tl = 0.02;  Ts = 1e-5;  N = 2000;
sig = @(n) o.logsout.getElement(n).Values;
te = o.logsout.getElement('v').Values.Time(end);  e = te - Tl + (0:N)*Ts;
av = @(s) means(s, e);
r.t = (0:N-1)*Ts*1e3;
for q = {'v', 'i', 'iL1', 'iL2', 'vo'}, r.(q{1}) = av(sig(q{1})); end
F = abs(fft(r.i))/N*sqrt(2);  r.H = F(2:41);
r.P = mean(r.v.*r.i);  r.I = norm(r.H);  r.PF = r.P/(sqrt(mean(r.v.^2))*r.I);
r.THD = 100*norm(r.H(2:40))/r.H(1);
n = 3:2:39;  r.limA = [2.3 1.14 0.77 0.4 0.33 0.21 2.25./(15:2:39)];
[r.worst, k] = max(100*r.H(n)./r.limA);  r.nworst = n(k);
r.I1 = mean(r.iL1);  r.I2 = mean(r.iL2);
s = sig('i');  r.rip = sqrt(mean(av(square(s)) - r.i.^2));                 % rms of everything above the switching average
s = sig('iC');  r.IC = sqrt(mean(av(square(s))));  a = av(s);  r.IC_hf = sqrt(max(0, r.IC^2 - mean(a.^2)));
for q = {'iL1', 'iL2'}, s = sig(q{1});  k = s.Time > te - Tl;  r.([q{1} 'max']) = max(s.Data(k)); end
s = sig('vo');  k = s.Time > te - Tl;  r.vmin = min(s.Data(k));  r.vmax = max(s.Data(k));
c = te - 0.005 + (-10:10)*Ts;                                                % 20 switching periods around the last crest
r.pp1 = swing(sig('iL1'), c);  r.pp2 = swing(sig('iL2'), c);  r.pp = swing(sig('i'), c);
if any(strcmp(o.logsout.getElementNames, 'vea')), r.vea = av(sig('vea')); end
if nargin > 1
    s = sig('i');  k = s.Time >= win(1) & s.Time <= win(2);  r.zt = s.Time(k);  r.zi = s.Data(k);
    for q = {'iL1', 'iL2', 'iC'}, r.(['z' q{1}]) = pick(sig(q{1}), r.zt); end
end
end

function s = square(s)
s.Data = s.Data.^2;
end

function x = means(s, e)
q = cumtrapz(s.Time, squeeze(s.Data));  [t, k] = unique(s.Time, 'last');
x = reshape(diff(interp1(t, q(k), e, 'linear', 'extrap'))/(e(2) - e(1)), 1, []);
end

function p = swing(s, c)
p = 0;
for j = 1:numel(c) - 1
    k = s.Time >= c(j) & s.Time <= c(j+1);  d = s.Data(k);  p = p + (max([d(:); NaN]) - min([d(:); NaN]))/(numel(c) - 1);
end
end

function y = pick(s, t)
[u, k] = unique(s.Time, 'last');  d = squeeze(s.Data);  y = interp1(u, d(k), t, 'linear', 'extrap');
end
