function r = g3_bench(o)
%G3_BENCH  Drain voltage at the moment the transistor starts, and the switching frequency, from the logged signals of the bench.
sig = @(n) o.logsout.getElement(n).Values;
q = sig('q');  k = find(diff(squeeze(q.Data)) > 7);  ton = q.Time(k(k > 1));  ton = ton(ton > 1e-5);
s = sig('vd');  [t, u] = unique(s.Time, 'first');  d = squeeze(s.Data);  d = d(u);
r.vd_on = mean(interp1(t, d, ton - 2e-9));  r.f = 1e-3/mean(diff(ton));
t0 = ton(2);  m = t > t0 - 3e-6 & t < t0 + 2e-6;                     % picture: 3 us before a start to 2 us after it
r.t = (t(m) - t0)*1e6;  r.vd = d(m);  r.t0 = t0;
for n = {'iL', 'aux'}, s = sig(n{1});  [ts, u] = unique(s.Time, 'first');  x = squeeze(s.Data);  r.(n{1}) = interp1(ts, x(u), t(m)); end
end
