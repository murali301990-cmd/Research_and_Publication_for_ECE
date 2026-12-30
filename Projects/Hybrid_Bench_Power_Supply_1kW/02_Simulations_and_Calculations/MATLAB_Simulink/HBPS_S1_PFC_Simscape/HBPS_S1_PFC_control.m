function y = HBPS_S1_PFC_control(u)
%HBPS_S1_PFC_CONTROL  Tier 3 control of the PFC, one call per 65 kHz cycle, like the interrupt in the MCU.
%   u = [time; v_rect; i_L; V400; set-point; Kp; Ki; power limit; mains RMS; choke L; crossover; start power; mains f]
%   y = [duty cycle; power command in W]
%   The voltage loop with its 100 Hz notch runs on every 10th call (6.5 kHz). It only keeps the power stage in its
%   working point here; the loops are designed in the control module.
persistent n xi P e_i xd nv nu buf k
T = 1/65000;  v = max(u(2), 0);  i = u(3);  Vo = max(u(4), 1);
Vref = u(5);  Kp = u(6);  Ki = u(7);  Pmax = u(8);  Vac = u(9);  L = u(10);  wc = 2*pi*u(11);  fl = u(13);
if u(1) <= 0 || isempty(n)
    n = 9;  xi = u(12);  P = xi;  e_i = 0;  xd = 0;  nv = [Vo Vo];  nu = [Vo Vo];  k = 1;  buf = Vac^2*ones(1, round(6500/(2*fl)));
end
n = n + 1;
if n >= 10
    n = 0;  w0 = 2*pi*2*fl*10*T;  al = sin(w0)/2;                             % notch at twice the mains frequency
    z = (Vo - 2*cos(w0)*nu(1) + nu(2) + 2*cos(w0)*nv(1) - (1 - al)*nv(2))/(1 + al);
    nu = [Vo nu(1)];  nv = [z nv(1)];
    e = Vref - z;  w = Kp*e + xi;  P = min(max(w, 0), Pmax);
    if w == P, xi = xi + Ki*e*10*T; end                                       % the integrator stops at the limit
    buf(k) = v^2;  k = mod(k, numel(buf)) + 1;                                % running mean of v^2 over a half cycle
end
e = P*v/mean(buf) - i;                                                        % current set-point minus current
Kpi = wc*L/Vref/sqrt(1.01);  w = Kpi*e + xd;  fb = min(max(w, -0.3), 0.3);
d = min(max(1 - v/Vo + fb, 0), 0.97);
if w == fb && d > 0 && d < 0.97, xd = xd + Kpi*wc/10*T*(e + e_i)/2; end
e_i = e;  y = [d; P];
end
