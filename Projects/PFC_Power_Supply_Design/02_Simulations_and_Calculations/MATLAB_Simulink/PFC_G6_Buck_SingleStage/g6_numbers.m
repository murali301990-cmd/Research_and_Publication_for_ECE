function r = g6_numbers(o, win)
%G6_NUMBERS  Numbers of the last line cycle, calculated from the logged signals (independent of the meter).
%   Currents and voltages are averaged over each switching period of 10 us, as an EMI filter would do.
%   win = [t1 t2] also keeps the raw choke current and transistor voltage in this time window.
Tl = 0.02;  Ts = 1e-5;  N = 2000;
sig = @(n) o.logsout.getElement(n).Values;
te = o.logsout.getElement('v').Values.Time(end);  e = te - Tl + (0:N)*Ts;
av = @(s) means(s, e);
r.t = (0:N-1)*Ts*1e3;
for q = {'v', 'i', 'vo'}, r.(q{1}) = av(sig(q{1})); end
F = abs(fft(r.i))/N*sqrt(2);  r.H = F(2:41);
r.P = mean(r.v.*r.i);  r.I = norm(r.H);  r.PF = r.P/(sqrt(mean(r.v.^2))*r.I);
r.THD = 100*norm(r.H(2:40))/r.H(1);  r.pct = 100*r.H/r.H(1);
s = sig('vo');  b = sig('ib');  s.Data = s.Data.*interp(b, s.Time);  r.loss = r.P - mean(av(s));
r.vmin = min(r.vo);  r.vmax = max(r.vo);
s = sig('iL');  k = s.Time > te - Tl;  r.iLmax = max(s.Data(k));
s = sig('vq');  k = s.Time > te - Tl;  r.vqmax = max(s.Data(k));
if nargin > 1
    for q = {'iL', 'vq'}
        s = sig(q{1});  k = s.Time >= win(1) & s.Time <= win(2);  r.(['t' q{1}]) = (s.Time(k) - win(1))*1e6;  r.(['z' q{1}]) = s.Data(k);
    end
end
end

function x = means(s, e)
q = cumtrapz(s.Time, squeeze(s.Data));  [t, k] = unique(s.Time, 'last');
x = reshape(diff(interp1(t, q(k), e, 'linear', 'extrap'))/(e(2) - e(1)), 1, []);
end

function y = interp(s, t)
if isequal(s.Time, t), y = s.Data;  return, end
[u, k] = unique(s.Time, 'last');  y = interp1(u, s.Data(k), t, 'previous', 'extrap');
end
