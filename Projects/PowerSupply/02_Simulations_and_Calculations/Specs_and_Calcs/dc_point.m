function q = dc_point(D, V, I)
%DC_POINT  Steady state of the bench stage of topic 6 at the output voltage V and the output current I: ratio m, both duty cycles, choke current and its ripple.
%   D is the struct Dc of init_DC_DC_Conversion.m. Every leg that switches loses the dead time, and the current drops some voltage in two MOSFETs and the choke, so m is a little larger than V/V_i.
io = I/D.N_ph;  m = V/D.V_i;
for j = 1:12                                                                         % m depends on the losses, and the losses depend on m: a few rounds are enough
    x  = D.d_t*(abs(m - 1) < D.h_on);  a = (1 - x)*min(m, 1);  b = 1 - (1 - x)/max(m, 1);      % the rule of [N3]
    sa = a < 1;  sb = b > 0;  iL = io/(1 - b + sb*D.del);                            % A, choke current of one phase
    v  = iL*D.R_s + sa*D.del*(D.V_i + 2*D.V_bd) + sb*D.del*(V + 2*D.V_bd);           % V, everything that is lost in the loop
    m  = m + ((1 - b)*V + v - a*D.V_i)/D.V_i*max(m, 1);
end
up = V > D.V_i*(1 - 1e-9);                                                           % 1 = the choke current rises only while the leg B is closed
if up, dI = D.V_i*(b - D.del)/(D.L*D.f_bb); else, dI = V*(1 - a + D.del)/(D.L*D.f_bb); end      % A, peak to peak
q = struct('m', m, 'dA', a, 'dB', b, 'I_L', iL, 'dI', dI, 'up', up);
end
