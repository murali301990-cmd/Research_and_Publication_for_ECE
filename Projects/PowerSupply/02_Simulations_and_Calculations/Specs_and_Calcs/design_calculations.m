%% design_calculations.m
% Boost PFC power stage at the hardest point: 85 V mains, full load. The command /calc-stage adds the other stages and the loops.
startup_init

% 1. Mains current (power factor 1)
Boost.P_in  = 1088.88;                                             % W, with the conduction losses of module 1.1
Boost.I_rms = Boost.P_in/Specs.Vac_min;                            % A
Boost.I_pk  = sqrt(2)*Boost.I_rms;                                 % A

% 2. Duty cycle at the mains peak
Boost.D_85  = 1 - sqrt(2)*Specs.Vac_min/Specs.Vout_bus;
Boost.D_265 = 1 - sqrt(2)*Specs.Vac_max/Specs.Vout_bus;

% 3. Choke: the inductance falls when the current magnetises the core
H_oe     = 0.4*pi*Boost.N*Boost.I_pk/(100*Boost.le);               % oersted
Boost.L0 = Boost.AL*Boost.N^2;                                     % H, without current
Boost.L  = Boost.L0/(100*(0.01 + Boost.mu_b*H_oe^Boost.mu_c));     % H, at the peak current
Boost.dI = sqrt(2)*Specs.Vac_min*Boost.D_85/(Boost.L*SimCtrl.f_sw);  % A peak to peak
Boost.I_max = Boost.I_pk + Boost.dI/2;                             % A

% 4. Bus capacitor: ripple at twice the mains frequency, and time until 350 V without mains
Boost.dV     = Specs.P_bus/(2*pi*Specs.f_line*Boost.C*Specs.Vout_bus);          % V peak to peak
Boost.t_hold = Boost.C*(Specs.Vout_bus^2 - 350^2)/(2*Specs.P_bus);              % s

% 5. Stress against the limits
Boost.Rload = Specs.Vout_bus^2/Specs.P_bus;                        % ohm
fprintf('Boost PFC at %g V, %.1f W on the 400 V bus\n', Specs.Vac_min, Specs.P_bus);
fprintf('  mains current      %6.2f A RMS, %.2f A peak\n', Boost.I_rms, Boost.I_pk);
fprintf('  duty cycle at peak %6.3f at 85 V, %.3f at 265 V\n', Boost.D_85, Boost.D_265);
fprintf('  choke              %6.0f uH without current, %.0f uH at the peak\n', 1e6*Boost.L0, 1e6*Boost.L);
fprintf('  ripple current     %6.2f A, highest current %.2f A, trip %g A\n', Boost.dI, Boost.I_max, Specs.I_trip);
fprintf('  bus ripple         %6.2f V, hold-up %.1f ms\n', Boost.dV, 1e3*Boost.t_hold);
clear H_oe
