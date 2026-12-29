function r = g5_numbers(o, win)
%G5_NUMBERS  Numbers of the last line cycle, calculated from the logged signals (independent of the meter).
%   Currents and voltages are averaged over each switching period of 10 us, as an EMI filter would do.
%   win = [t1 t2] also keeps the raw line current and the raw voltage of bus minus in this time window.
Tl = 0.02;  Ts = 1e-5;  N = 2000;
sig = @(n) o.logsout.getElement(n).Values;
te = o.logsout.getElement('v').Values.Time(end);  e = te - Tl + (0:N)*Ts;
av = @(s) means(s, e);
r.t = (0:N-1)*Ts*1e3;
for q = {'v', 'i', 'vm', 'vo'}, r.(q{1}) = av(sig(q{1})); end
F = abs(fft(r.i))/N*sqrt(2);  r.H = F(2:41);
r.P = mean(r.v.*r.i);  r.I = norm(r.H);  r.PF = r.P/(sqrt(mean(r.v.^2))*r.I);
r.THD = 100*norm(r.H(2:40))/r.H(1);
s = sig('vo');  b = sig('ib');  s.Data = s.Data.*interp(b, s.Time);  r.loss = r.P - mean(av(s));
r.noise = sqrt(mean(av(square(sig('vm'))) - r.vm.^2));                     % rms of everything above the switching average
s = sig('vm');  k = s.Time > te - Tl;  r.vmmin = min(s.Data(k));  r.vmmax = max(s.Data(k));
s = sig('i');   k = s.Time > te - Tl;  r.imax = max(abs(s.Data(k)));
s = sig('vo');  k = s.Time > te - Tl;  r.vmin = min(s.Data(k));  r.vmax = max(s.Data(k));
if any(strcmp(o.logsout.getElementNames, 'iL2')), r.iL2 = av(sig('iL2')); end
if nargin > 1
    s = sig('i');  k = s.Time >= win(1) & s.Time <= win(2);  r.zt = s.Time(k);  r.zi = s.Data(k);
    s = sig('vm');  r.zvm = s.Data(k);
end
end

function s = square(s)
s.Data = s.Data.^2;
end

function x = means(s, e)
q = cumtrapz(s.Time, squeeze(s.Data));  [t, k] = unique(s.Time, 'last');
x = reshape(diff(interp1(t, q(k), e, 'linear', 'extrap'))/(e(2) - e(1)), 1, []);
end

function y = interp(s, t)
if isequal(s.Time, t), y = s.Data;  return, end
[u, k] = unique(s.Time, 'last');  y = interp1(u, s.Data(k), t, 'previous', 'extrap');
end
