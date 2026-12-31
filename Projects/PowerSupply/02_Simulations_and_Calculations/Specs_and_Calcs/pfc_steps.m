function [S, P] = pfc_steps(S, P)
%PFC_STEPS  Everything in topic 3 that depends on SimCtrl.N_sim, the number of solver steps in one switching cycle.
S.Ts_sim = S.Ts_ctrl/S.N_sim;                                  % s, solver step
S.Ts_log = max(1, floor(S.N_sim/40))*S.Ts_sim;                 % s, step of the stored fast signals, 40 points in a cycle
k = 0:S.N_sim-1;                                               % triangle of the PWM: zero in the middle of the on-time; the shift of a quarter step makes every step count
P.tri    = 1 - abs(1 - 2*mod((k + 0.25)/S.N_sim, 1));
P.tri_B  = 1 - abs(1 - 2*mod((k + 0.25)/S.N_sim + 0.5, 1));    % half a cycle later
P.n_dead = max(1, round(P.t_dead/S.Ts_sim));                   % dead time in solver steps
P.n_trip = max(1, floor(P.t_trip/S.Ts_sim) - 1);               % trip delay in solver steps; one more step sits in the gate signal
end
