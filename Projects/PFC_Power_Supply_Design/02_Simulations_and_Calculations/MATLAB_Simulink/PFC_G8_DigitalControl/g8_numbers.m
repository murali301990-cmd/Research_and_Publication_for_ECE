function r = g8_numbers(o, win)
%G8_NUMBERS  Numbers of the last line cycle, calculated from the logged signals (independent of the meter in the model).
%   The currents are averaged over 10 us steps. win = [t1 t2] also gives the average and the ripple in this time window.
Tl = 0.02;  Ts = 1e-5;  N = 2000;
sig = @(n) o.logsout.getElement(n).Values;
s = sig('vac');  te = s.Time(end);
s = sig('iL');  r.iLtop = max(s.Data);  w = sig('vo');  r.vomin = min(w.Data);  r.vomax = max(w.Data);
if nargin > 1
    k = s.Time >= win(1) & s.Time <= win(2);  r.zt = s.Time(k);  r.zi = s.Data(k);  r.ripple = max(r.zi) - min(r.zi);
    m = @(x, k) trapz(x.Time(k), x.Data(k))/(x.Time(find(k, 1, 'last')) - x.Time(find(k, 1)));
    r.iLend = m(s, k);  r.voend = m(w, w.Time >= win(1) & w.Time <= win(2));
end
g = 0:1e-4:te;  r.T = g(1:end-1)*1e3;                      % the whole run in steps of 0.1 ms, for overview pictures
names = o.logsout.getElementNames;
for q = {'vac', 'i', 'iL', 'vo', 'iref', 'vc', 'state', 'vref', 'ie', 've', 'ff'}
    if any(strcmp(names, q{1})), r.(['all_' q{1}]) = means(sig(q{1}), g); end
end
if any(strcmp(names, 'state'))
    s = sig('state');  z = squeeze(s.Data);  r.tstate = nan(1, 3);  r.laststate = z(end);     % first time in the states 1, 2 and 3, in ms
    for q = 1:3, k = find(z == q, 1);  if ~isempty(k), r.tstate(q) = s.Time(k)*1e3; end, end
    s = sig('iL');
end
if te < Tl - 1e-9, return, end
e = te - Tl + (0:N)*Ts;  av = @(s) means(s, e);
r.t = (0:N-1)*Ts*1e3;
r.v = av(sig('vac'));  r.i = av(sig('i'));  r.iL = av(sig('iL'));  r.vo = av(sig('vo'));
F = fft(r.i)/N*sqrt(2);  r.H = abs(F(2:41));  V = fft(r.v)/N*sqrt(2);
r.P = mean(r.v.*r.i);  r.I = sqrt(mean(r.i.^2));  r.PF = r.P/(sqrt(mean(r.v.^2))*r.I);
r.THD = 100*norm(r.H(2:40))/r.H(1);  r.H3 = 100*r.H(3)/r.H(1);
r.PF2 = cos(angle(F(2)) - angle(V(2)))/sqrt(1 + (r.THD/100)^2);         % second formula: displacement times distortion
r.Pout = mean(r.vo.^2);                                                % divide by the load resistance to get the output power
if any(strcmp(names, 've'))                                 % the equation model
    x = av(sig('ie')).*sign(r.v);  E = abs(fft(x))/N*sqrt(2);  r.Pe = mean(r.v.*x);  r.Ie = sqrt(mean(x.^2));  r.THDe = 100*norm(E(3:41))/E(2);
    q = sig('ve');  r.vemin = min(q.Data);  r.vemax = max(q.Data);  r.diff = 100*sqrt(mean((r.all_vo - r.all_ve).^2))/400;
end
lim = [1.08 2.3 0.43 1.14 0.3 0.77 0.23 0.4];  n = 2:40;               % IEC 61000-3-2 class A, A RMS, from public summaries
A = zeros(1, 40);  A(2:9) = lim;  A(11) = 0.33;  A(13) = 0.21;  A(15:2:39) = 0.15*15./(15:2:39);  A(10:2:40) = 0.23*8./(10:2:40);
r.lim = A;  [x, k] = max(100*r.H(n)./A(n));  r.worst = x;  r.nworst = n(k);
k = s.Time > te - Tl;  r.iLmax = max(s.Data(k));  k = w.Time > te - Tl;  r.vmin = min(w.Data(k));  r.vmax = max(w.Data(k));  r.vomean = mean(r.vo);
end

function x = means(s, e)
d = double(squeeze(s.Data));  t = s.Time;
if numel(t) < 2 || max(diff(t)) > 1e-5                     % a sampled signal: take its value, it holds between two samples
    [u, k] = unique(t, 'last');  if numel(u) < 2, x = d(1)*ones(1, numel(e) - 1); return, end
    x = reshape(interp1(u, d(k), e(1:end-1) + 1e-9, 'previous', 'extrap'), 1, []);  return
end
q = cumtrapz(t, d);  [u, k] = unique(t, 'last');
x = reshape(diff(interp1(u, q(k), e, 'linear', 'extrap'))/(e(2) - e(1)), 1, []);
end
