function [S, P, B, I] = iso_steps(S, P, B, I)
%ISO_STEPS  Everything in topics 3 to 5 that depends on the solver steps. Topic 5 has its own, shorter step.
S.N_sim  = 2;                                                    % topics 1 to 4 run without switching: two solver steps in a cycle of 65 kHz are enough
[S, P, B] = bus_steps(S, P, B);
I.Ts     = [1 1 1 1 1 0]/(800*S.f_sw) + [0 0 0 0 0 1]*S.Ts_sim;  % s, solver step: 19.23 ns, 520 steps in a cycle of 100 kHz; averaged stage: the step of the other topics
I.Ts_log = [2 2 2 2 2 1].*I.Ts;                                  % s, step of the stored signals
n        = @(t) max(1, round(t./I.Ts));                          % time in solver steps
I.n_dead = n(I.t_dead);   I.n_iso = n(I.t_iso);   I.n_trip = max(1, floor(I.t_trip./I.Ts));
I.n_trip_t = I.n_trip(I.mode)*I.Ts(I.mode);                      % s, the same trip time in seconds
I.n_son  = n(I.t_son);    I.n_smin = n(I.t_smin);                % the rectifier controller; its delay off (16 ns) is the one step of the voltage sensor
I.n_cyc  = round(1./(I.f_a*I.Ts));                               % steps in one cycle of the flyback
I.a_o    = 1 - exp(-I.Ts/I.tau_o);                               % share of the difference that the filter before the converter takes over in one step
I.a_opt  = 1 - exp(-2*pi*I.f_opto*I.Ts);                         % the same for the optocoupler
end
