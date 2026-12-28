function r = g3_numbers(o, win)
%G3_NUMBERS  Numbers of the last line cycle, calculated from the logged signals (independent of the meter).
%   The line current is averaged over each switching period of 10 us, as an EMI filter would do.
%   win = [t1 t2] also keeps the raw choke current and its command in this time window.
Tl = 0.02;  Ts = 1e-5;  N = 2000;
sig = @(n) o.logsout.getElement(n).Values;
te = o.logsout.getElement('v').Values.Time(end);  e = te - Tl + (0:N)*Ts;
av = @(s) means(s, e);
r.t = (0:N-1)*Ts*1e3;
r.v = av(sig('v'));  r.i = av(sig('i'));  r.iL = av(sig('iL'));  r.vo = av(sig('vo'));
F = abs(fft(r.i))/N*sqrt(2);  r.H = F(2:41);                 % up to the 40th harmonic: the EMI filter removes the rest
r.P = mean(r.v.*r.i);  r.I = norm(r.H);  r.PF = r.P/(sqrt(mean(r.v.^2))*r.I);
r.THD = 100*norm(r.H(2:40))/r.H(1);  r.H3 = 100*r.H(3)/r.H(1);
n = 3:2:39;  r.limD = [3.4 1.9 1 0.5 0.35 3.85./(13:2:39)]*1e-3*r.P;
[r.worst, k] = max(100*r.H(n)./r.limD);  r.nworst = n(k);
s = sig('iL');  k = s.Time > te - Tl;  r.iLmax = max(s.Data(k));
s = sig('vo');  r.vmin = min(s.Data(k));  r.vmax = max(s.Data(k));  r.vomin = min(s.Data);  r.vomax = max(s.Data);
g = 0:2e-5:te;                                       % the whole run, for overview pictures
r.T = g*1e3;  for q = {'v', 'vo'}, r.(['all_' q{1}]) = pick(sig(q{1}), g); end
s = sig('iL');  r.all_iL = means(s, [g, g(end) + 2e-5]);  r.iLtop = max(s.Data);  % choke current without its ripple, and its highest peak
names = o.logsout.getElementNames;
if any(strcmp(names, 'q'))                           % switching frequency from the rising edges of the gate signal
    s = sig('q');  k = find(diff(squeeze(s.Data)) > 7);  k = k(s.Time(k) > te - Tl);  tk = s.Time(k);  dt = diff(tk);  m = tk(1:end-1) - (te - Tl);
    j = abs(pick(sig('v'), tk(1:end-1))) > 20;  dt = dt(j);  m = m(j);   % not below 20 V: there the current is too small to be seen
    r.ft = m.'*1e3;  r.f = 1e-3./dt.';  c = abs(mod(m, Tl/2) - Tl/4) < 2e-4;  r.fcrest = 1e-3/mean(dt(c));  r.fmax = max([movmean(r.f, 5), NaN]);  r.fmean = numel(dt)/sum(dt)/1e3;
end
for q = {'iref', 'vea', 've', 'vff', 'ie', 'ton'}
    if any(strcmp(names, q{1})), r.([q{1}]) = av(sig(q{1}));  r.(['all_' q{1}]) = pick(sig(q{1}), g); end
end
if nargin > 1 && numel(win) > 2                       % the raw choke current of one half cycle, for its envelope
    s = sig('iL');  k = s.Time >= te - Tl & s.Time <= te - Tl/2;  r.et = (s.Time(k) - te + Tl)*1e3;  r.ei = s.Data(k);
end
if nargin > 1
    s = sig('iL');  k = s.Time >= win(1) & s.Time <= win(2);  r.zt = s.Time(k);  r.zi = s.Data(k);  if any(strcmp(names, 'iref')), r.zr = pick(sig('iref'), r.zt); end
end
end

function x = means(s, e)
q = cumtrapz(s.Time, squeeze(s.Data));  [t, k] = unique(s.Time, 'last');
x = reshape(diff(interp1(t, q(k), e, 'linear', 'extrap'))/(e(2) - e(1)), 1, []);
end

function y = pick(s, t)
[u, k] = unique(s.Time, 'last');  d = squeeze(s.Data);  y = interp1(u, d(k), t, 'linear', 'extrap');
end
