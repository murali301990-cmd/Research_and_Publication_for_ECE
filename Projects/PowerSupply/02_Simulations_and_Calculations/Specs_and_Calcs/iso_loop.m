function I = iso_loop(I, S)
%ISO_LOOP  Controller of the main stage of topic 5: gains K_p, K_i, K_d for the wanted crossover, then phase margin and gain margin of every stage, and the dip of the 48 V bus after a load step.
T = S.Ts_ctrl;  f = logspace(1, log10(0.49/T), 6000);  s = 1j*2*pi*f;
for k = 1:6
    if I.f_z1(k) == 0, C = @(s) (1 + s/(2*pi*I.f_z2(k)))./s;                                                              % I part and one zero
    else, C = @(s) (1 + s/(2*pi*I.f_z1(k))).*(1 + s/(2*pi*I.f_z2(k)))./(s.*(1 + s/(2*pi*I.f_p))); end                     % I part, two zeros, one pole
    Lp = @(s) plant(s, I, k, T).*C(s);  K = 1/abs(Lp(1j*2*pi*I.f_c(k)));                                                  % I gain for the wanted crossover
    w1 = 2*pi*I.f_z1(k);  w2 = 2*pi*I.f_z2(k);  wp = 2*pi*I.f_p;  I.K_i(k) = K;
    if w1 == 0, I.K_p(k) = K/w2;  I.K_d(k) = 0; else, I.K_p(k) = K*(1/w1 + 1/w2 - 1/wp);  I.K_d(k) = K*(1/(w1*w2) - (1/w1 + 1/w2 - 1/wp)/wp); end
    L = K*Lp(s);  I.f_x(k) = f(find(abs(L) > 1, 1, 'last'));  I.PM(k) = 180 + min(rem(angle(interp1(f, L, I.f_x(k)))*180/pi, 360), 0);
    p = unwrap(angle(L))*180/pi;  j = find(p(1:end-1) > -180 & p(2:end) <= -180, 1);  if isempty(j), I.GM(k) = Inf; else, I.GM(k) = -20*log10(abs(L(j))); end
    [I.dv(k), I.t_dv(k)] = dip(I, k, T, @(s) K*C(s));
end
end

function G = plant(s, I, k, T)                                                       % control value to measured output voltage, full load, with all delays
Zb = 1./(s*I.C_48) + I.ESR_48;                                                        % 48 V bus; a load of constant power gives no damping, so it is left out
Zo = 1./(1./(1./(s*I.C_o) + I.ESR_o) + 1./(I.R_path + Zb));
G = I.K_u(k)*Zo./(Zo + s*I.L_f(k) + I.R_f(k)).*exp(-s*1.5*T)./(1 + s*I.tau_o);
end

function [d, t] = dip(I, k, T, C)                                                    % lowest point of the 48 V bus after a step of the load by P_step, linear calculation
f = (2.5:5:3e5)';  s = 1j*2*pi*f;  z = I.R_path;  t = (5e-6:5e-6:2e-3);              % the step is put together from 60 000 sine waves
Y1 = 1./(1./(s*I.C_o) + I.ESR_o) + (1 + I.K_u(k)*C(s).*exp(-s*1.5*T)./(1 + s*I.tau_o))./(s*I.L_f(k) + I.R_f(k));      % C_O and the converter with its control
Z  = 1./(1./(1./(s*I.C_48) + I.ESR_48) + 1./(z + 1./Y1) - I.P_o/I.V_o^2);             % what the load sees; a load of constant power counts as a negative resistor
R  = 1/(1/I.ESR_48 + 1/(z + I.ESR_o));                                               % at very high frequency only the series resistances are left
v  = I.P_step/I.V_o*(R + 2/pi*2*pi*5*((real(Z) - R)./(2*pi*f)).'*sin(2*pi*f*t));  [d, j] = max(v);  t = t(j);
end
