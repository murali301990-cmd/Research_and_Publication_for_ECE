%% RC Snubber Analytical Design & Verification Script
% Reference Topology: 48 V Synchronous Buck Switching Node
% Project: Power_Supply_Supporting_Auxiliary_and_Sub_Circuits
% Saved in: 02_Simulations_and_Calculations/rc_snubber_design.m

clear; clc; close all;

%% 1. Baseline Operating & Parasitic Parameters
V_bus = 48.0;          % DC bus voltage [V]
f_sw  = 250e3;         % Switching frequency [Hz]
L_p   = 18e-9;         % Parasitic loop inductance [H]
C_oss = 220e-12;       % Switch output capacitance [F]
t_r   = 8e-9;          % Switching voltage rise time [s]
R_par = 0.45;          % Parasitic loop resistance [Ohm]

%% 2. Natural Frequency & Characteristic Impedance
f_0 = 1 / (2 * pi * sqrt(L_p * C_oss));   % Natural ringing frequency [Hz]
Z_0 = sqrt(L_p / C_oss);                  % Characteristic impedance [Ohm]
fprintf('f_0 = %.2f MHz, Z_0 = %.2f Ohm\n', f_0/1e6, Z_0);

%% 3. Selected RC Snubber (E24 / E12)
R_s = 9.1;             % Snubber resistor [Ohm] (nearest E24 to Z_0)
C_s = 680e-12;         % Snubber capacitor [F] (nearest E12 >= 3*C_oss)

P_R     = C_s * V_bus^2 * f_sw;           % Average resistor power loss [W]
P_rated = 2.0 * P_R;                      % Minimum 2x derated rating [W]
E_p     = 0.5 * C_s * V_bus^2;            % Energy per transition [J]
fprintf('Selected: R_s = %.1f Ohm, C_s = %.0f pF (%.2fx C_oss)\n', R_s, C_s*1e12, C_s/C_oss);
fprintf('P_R = %.3f W, Derated (2x) = %.3f W, E_p = %.3f uJ\n', P_R, P_rated, E_p*1e6);

%% 4. Transient ODE Simulation (Unsnubbed vs Snubbed)
dt    = 0.05e-9;       % 50 ps time step
t_end = 150e-9;
t     = 0:dt:t_end;
N     = length(t);

V_in = V_bus * min(t / t_r, 1.0);

% Unsnubbed states: [i_L; v_ds]
x_u = zeros(2, N);
for k = 1:N-1
    vin_k = V_in(k);
    f_u = @(x) [ (vin_k - R_par*x(1) - x(2)) / L_p; ...
                  x(1) / C_oss ];
    k1 = f_u(x_u(:,k));
    k2 = f_u(x_u(:,k) + 0.5*dt*k1);
    k3 = f_u(x_u(:,k) + 0.5*dt*k2);
    k4 = f_u(x_u(:,k) + dt*k3);
    x_u(:,k+1) = x_u(:,k) + (dt/6)*(k1 + 2*k2 + 2*k3 + k4);
end

% Snubbed states: [i_L; v_ds; v_cs]
x_s = zeros(3, N);
for k = 1:N-1
    vin_k = V_in(k);
    f_s = @(x) [ (vin_k - R_par*x(1) - x(2)) / L_p; ...
                 (x(1) - (x(2) - x(3))/R_s) / C_oss; ...
                 ((x(2) - x(3))/R_s) / C_s ];
    k1 = f_s(x_s(:,k));
    k2 = f_s(x_s(:,k) + 0.5*dt*k1);
    k3 = f_s(x_s(:,k) + 0.5*dt*k2);
    k4 = f_s(x_s(:,k) + dt*k3);
    x_s(:,k+1) = x_s(:,k) + (dt/6)*(k1 + 2*k2 + 2*k3 + k4);
end

I_snub = (x_s(2,:) - x_s(3,:)) / R_s;
Vpk_u  = max(x_u(2,:));
Vpk_s  = max(x_s(2,:));
Ipk_s  = max(abs(I_snub));

fprintf('Unsnubbed V_pk = %.2f V (%.1f%% overshoot)\n', Vpk_u, (Vpk_u/V_bus - 1)*100);
fprintf('Snubbed   V_pk = %.2f V (%.1f%% overshoot), I_pk = %.2f A\n', Vpk_s, (Vpk_s/V_bus - 1)*100, Ipk_s);

%% 5. Frequency-Domain Bode Magnitude
f_vec = logspace(6, 8.7, 500);
s = 1j * 2 * pi * f_vec;
H_u = 1 ./ (1 + (R_par + s*L_p) .* (s*C_oss));
H_s = 1 ./ (1 + (R_par + s*L_p) .* (s*C_oss + (s*C_s)./(1 + s*R_s*C_s)));
peak_red_dB = 20*log10(max(abs(H_u))) - 20*log10(max(abs(H_s)));
fprintf('Bode Peak Reduction = %.2f dB\n', peak_red_dB);
