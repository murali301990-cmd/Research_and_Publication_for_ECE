function [S, P, B] = bus_steps(S, P, B)
%BUS_STEPS  Everything in topics 3 and 4 that depends on SimCtrl.N_sim, the number of solver steps in one switching cycle.
[S, P] = pfc_steps(S, P);
B.n_trip = max(1, floor(B.t_trip/S.Ts_sim));                   % trip delay in solver steps
B.a_iso  = 1 - exp(-S.Ts_sim/B.tau_iso);                       % share of the difference that the isolated amplifier takes over in one step
B.a_adc  = 1 - exp(-S.Ts_sim/B.tau_a);                         % the same for the filter before the converter
B.mean_c = ones(1, S.N_sim)/S.N_sim;                           % average over one switching cycle
n = max(1, round(S.N_sim*S.f_sw/B.f_llc));                     % steps in one cycle of the LLC converter
B.pulse  = max(0, sin(2*pi*((1:n) - 0.5)/n));                  % its input current: half sine waves ...
if n < 4, B.pulse = ones(1, n); end                            % ... or no ripple, when the steps are too long for it
B.pulse  = B.pulse/mean(B.pulse);                              % with the average 1
end
