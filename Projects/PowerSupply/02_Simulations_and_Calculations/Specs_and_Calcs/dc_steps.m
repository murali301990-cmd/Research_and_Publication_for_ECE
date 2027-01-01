function [S, P, B, I, D] = dc_steps(S, P, B, I, D)
%DC_STEPS  Everything in topics 3 to 6 that depends on the solver steps. Topic 6 uses the same short step as the switched stages of topic 5.
[S, P, B, I] = iso_steps(S, P, B, I);
D.Ts     = 1/(800*S.f_sw);                                       % s, solver step: 19.23 ns, 400 steps in a cycle of 130 kHz
D.Ts_log = 2*D.Ts;                                               % s, step of the stored signals
D.n_dead = max(1, round(D.t_dead/D.Ts));                         % dead time in solver steps
D.n_trip = max(1, floor(D.t_trip/D.Ts));                         % trip time in solver steps
D.t_tr   = D.n_trip*D.Ts;                                        % s, the same trip time in seconds
D.a_o    = 1 - exp(-D.Ts/D.tau_o);                               % share of the difference that the filter before the converter takes over in one step
D.th_0   = [0.5 0.5 + 200]*D.Ts*D.f_bb;                          % -, both phases at t = 0: half a step, and half a cycle later
D.S_ref  = D.V_omax/D.t_ss;                                      % V/s, slope of the set point
D.b_d    = D.K_dv*2*pi*D.f_pv/(1 + 2*pi*D.f_pv*S.Ts_ctrl);       % D part of the voltage-mode controller: weight ...
D.a_d    = 1/(1 + 2*pi*D.f_pv*S.Ts_ctrl);                        % ... and memory
end
