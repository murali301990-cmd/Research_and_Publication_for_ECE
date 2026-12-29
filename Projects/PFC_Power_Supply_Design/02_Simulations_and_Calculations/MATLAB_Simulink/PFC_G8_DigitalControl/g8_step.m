function r = g8_step(o, t0, a, b)
%G8_STEP  Reaction of the sampled choke current to a step of the command from a to b amperes at t0.
s = o.logsout.getElement('adc').Values;  d = squeeze(s.Data);  if size(d, 2) ~= 3, d = d.'; end
T = 1/65e3;  k0 = ceil(t0/T - 1e-9);  n = -8:60;
[t, u] = unique(s.Time, 'last');  i = interp1(t, d(u, 2), (k0 + n)*T + T/10, 'previous')*25/3.3;
r.n = n;  r.i = i;  x = (i - a)/(b - a);  p = n >= 0;
r.n90 = find(x(p) >= 0.9, 1) - 1;  r.over = 100*(max(x(p)) - 1);  k = find(abs(x(p) - 1) > 0.02, 1, 'last');  r.settle = k*T*1e3;
w = o.logsout.getElement('iL').Values;  q = w.Time > t0 - 1e-4 & w.Time < t0 + 4e-4;  r.zt = (w.Time(q) - t0)*1e6;  r.zi = w.Data(q);
% the same loop by hand: i[n+1] = i[n] + Vo T/L d[n], d one sample late, PI with b0 and b1
bb = [0.18346 -0.17650]*0.132;  y = 0;  e1 = 0;  d1 = 0;  h = zeros(1, 61);  z = 0;
for m = 1:61, h(m) = z;  e = 1 - z;  yn = y + bb(1)*e + bb(2)*e1;  e1 = e;  y = yn;  z = z + 400*T/380e-6*d1;  d1 = yn; end
r.hand = a + (b - a)*h;
end
