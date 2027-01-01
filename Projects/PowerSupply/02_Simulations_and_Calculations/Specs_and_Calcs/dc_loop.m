function D = dc_loop(D, I, S)
%DC_LOOP  Controllers of topic 6: gains for the wanted crossover, then phase margin and gain margin, and the dip of the bench output after a load step.
%   Bench stage: peak current mode and voltage mode at the four working points. Battery converter: current loop, constant voltage with and without the pack, loop that holds the 48 V bus.
T = S.Ts_ctrl;  f = logspace(1, log10(0.49/T), 6000);  s = 1j*2*pi*f;

% ---- bench stage, peak current mode: PI controller, output = peak current of one phase
w = 2*pi*D.f_c;  D.K_p = w*D.C_out/D.N_ph;  D.K_i = D.K_p*2*pi*D.f_z;                                    % A/V, A/(V s)
% ---- bench stage, voltage mode: I part, two zeros, one pole; output = average voltage in front of the choke
w1 = 2*pi*D.f_zv(1);  w2 = 2*pi*D.f_zv(2);  wp = 2*pi*D.f_pv;  Cv = @(s) (1 + s/w1).*(1 + s/w2)./(s.*(1 + s/wp));
K = 1/abs(plant_v(1j*2*pi*D.f_cv, D, 1, T)*Cv(1j*2*pi*D.f_cv));                                          % gain for the wanted crossover at 24 V
D.K_iv = K;  D.K_pv = K*(1/w1 + 1/w2 - 1/wp);  D.K_dv = K*(1/(w1*w2) - (1/w1 + 1/w2 - 1/wp)/wp);         % V/(V s), V/V, V s/V
for k = 1:4
    [D.PM(k), D.GM(k), D.f_x(k)] = margins(f, (D.K_p + D.K_i./s).*plant_i(s, D, k, T));
    [D.PMv(k), D.GMv(k), D.f_xv(k)] = margins(f, K*Cv(s).*plant_v(s, D, k, T));
end
sg = 1j*2*pi*D.f_g;  Lg = (D.K_p + D.K_i./sg).*plant_i(sg, D, 1, T);  D.g_i = abs(Lg);  D.p_i = 180 + angle(Lg)*180/pi;      % -, degrees, loop gain at 24 V at three frequencies, distance of its phase to -180
Lg = K*Cv(sg).*plant_v(sg, D, 1, T);  D.g_v = abs(Lg);  D.p_v = 180 + angle(Lg)*180/pi;                 % the same in voltage mode
[D.dv, D.t_dv]   = dip(D, 1, T, @(s) D.K_p + D.K_i./s, 2);                                               % V, s, dip at 24 V, 10 A to 20 A, current mode
[D.dvv, D.t_dvv] = dip(D, 1, T, @(s) K*Cv(s), 1);                                                        % the same in voltage mode

% ---- battery converter
d = exp(-s*1.5*T);  Gi = @(s) 1./(s*D.L_b + 2*D.R_on + D.R_Lb);                                          % voltage at the choke to its current
D.K_pc = 2*pi*D.f_ci*D.L_b;  D.K_ic = D.K_pc*2*pi*D.f_zi;                                                % V/A, V/(A s), current loop
Ti = (D.K_pc + D.K_ic./s).*Gi(s).*d;  [D.PMi, D.GMi, D.f_xi] = margins(f, Ti);  H = Ti./(1 + Ti);        % H = closed current loop
Zc = 1./(s*D.C_pk) + D.ESR_pk;  Zp = 1./(1./Zc + 1/D.R_pk);                                              % pack side: without and with the pack
K_ = 2*pi*D.f_ccv/D.R_pk;  D.K_pu = D.k_u*sqrt(K_*D.C_pk);  D.K_iu = K_*(1 + D.K_pu*D.R_pk);               % A/V, A/(V s): without the pack the loop must also be damped
Tu = (D.K_pu + D.K_iu./s).*H;  [D.PMu, D.GMu, D.f_xu] = margins(f, Tu.*Zp);  [D.PMu0, D.GMu0, D.f_xu0] = margins(f, Tu.*Zc);
Cb = I.C_o + I.C_48 + 2*D.C_in;  G = D.P_back/D.V_ups^2;                                                 % F, S, bus: all capacitors; loads of constant power count as a negative resistor
D.K_pb = 2*pi*D.f_cb*Cb;  D.K_ib = D.K_pb*2*pi*D.f_zb;                                                   % A/V, A/(V s)
Tb = (D.K_pb + D.K_ib./s).*H;  [D.PMb, D.GMb, D.f_xb] = margins(f, Tb./(s*Cb - G));           % the capacitor of topic 5 helps ...
Cb = I.C_48 + 2*D.C_in;  [D.PMb0, D.GMb0, D.f_xb0] = margins(f, Tb./(s*Cb - G));                         % ... and without it
end

function G = plant_i(s, D, k, T)                                                     % peak current of one phase to measured output voltage
Vo = D.V_pt(k);  m = D.m_pt(k);  q = 1 - D.dB(k);  f = D.f_bb;
if D.u_pt(k), m1 = D.V_i/D.L;  Dd = D.dB(k);  g = 0; else, m1 = (D.V_i - Vo)/D.L;  Dd = D.dA(k);  g = D.S_a/D.V_i*(1 - exp(-s*1.5*T)./(1 + s*D.tau_o)) + (1 - 2*Dd)/(2*D.L*f); end      % g: a higher output voltage takes current away; the feed-forward of the slope gives most of it back
mc = 1 + D.m_a/m1;  Q = 1/(pi*max(mc*(1 - Dd) - 0.5, 0.05));  wn = pi*f;  He = 1./(1 + s/(wn*Q) + (s/wn).^2);                                     % the comparator acts once in a cycle
Zo = 1./(1/D.R_pt(k) + 1./(1./(s*D.C_out) + D.ESR_o) + D.N_ph*q*g);
G = D.N_ph*q*(1 - s*D.L_e(k)/D.R_pt(k)*(m >= 1)).*Zo.*He.*exp(-s*1.5*T)./(1 + s*D.tau_o);
end

function G = plant_v(s, D, k, T)                                                     % voltage in front of the choke to measured output voltage
Zo = 1./(1/D.R_pt(k) + 1./(1./(s*D.C_out) + D.ESR_o));  mm = max(D.m_pt(k), 1);
G = (1 - s*D.L_e(k)/D.R_pt(k)*(D.m_pt(k) >= 1)).*Zo./(Zo + s*D.L_e(k) + D.R_s/D.N_ph*mm^2).*exp(-s*1.5*T)./(1 + s*D.tau_o);
end

function [PM, GM, fx] = margins(f, L)
i = find(abs(L) > 1, 1, 'last');  fx = f(i);  p = unwrap(angle(L))*180/pi;  p = p - 360*round((p(1) + 90)/360);  PM = 180 + p(i);      % the phase starts at -90 or -180 degrees
j = find(p(1:end-1) > -180 & p(2:end) <= -180 & f(2:end) > fx, 1);  if isempty(j), GM = Inf; else, GM = -20*log10(abs(L(j))); end
end

function [d, t] = dip(D, k, T, C, mode)                                              % lowest point after a load step, linear calculation: the step is put together from 60 000 sine waves
f = (2.5:5:3e5)';  s = 1j*2*pi*f;  t = (5e-6:5e-6:2e-3);  Zc = 1./(s*D.C_out) + D.ESR_o;  R = 2*D.R_pt(k);   % before the step: half of the load
if mode == 2, g = D.S_a/D.V_i*(1 - exp(-s*1.5*T)./(1 + s*D.tau_o)) + (1 - 2*D.dA(k))/(2*D.L*D.f_bb);  Y = D.N_ph*g + D.N_ph*C(s).*exp(-s*1.5*T)./(1 + s*D.tau_o);
else, Y = (1 + C(s).*exp(-s*1.5*T)./(1 + s*D.tau_o))./(s*D.L_e(k) + D.R_s/D.N_ph); end
Z = 1./(1/R + 1./Zc + Y);  R0 = 1/(1/R + 1/D.ESR_o);  v = D.I_step*(R0 + 2/pi*2*pi*5*((real(Z) - R0)./(2*pi*f)).'*sin(2*pi*f*t));  [d, j] = max(v);  t = t(j);
end
