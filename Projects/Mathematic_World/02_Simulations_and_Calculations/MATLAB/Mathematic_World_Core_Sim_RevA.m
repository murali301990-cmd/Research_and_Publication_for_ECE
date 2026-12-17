% Mathematic_World_Core_Sim_RevA.m
% Companion MATLAB script for Mathematic_World (Modules 01 - 05)
clear; clc; close all;

%% Module 01: Linear Algebra & State-Space
A = [1.4, 0.6; 0.2, 1.1];
[V, D] = eig(A);
[U, S, Vt] = svd(A);
fprintf('Module 01: det(A) = %.3f, cond(A) = %.3f\n', det(A), cond(A));

%% Module 02: Van der Pol Oscillator (ode45)
mu = 1.2;
vdp = @(t, y) [y(2); mu*(1 - y(1)^2)*y(2) - y(1)];
[t_ode, y_ode] = ode45(vdp, [0, 20], [0.5; 0.5]);

%% Module 03: 2nd-Order System Bode & Step Response
wn = 4.0; zeta = 0.30;
s = tf('s');
H = wn^2 / (s^2 + 2*zeta*wn*s + wn^2);

%% Module 04: Central Limit Theorem & Brownian Motion
rng(42);
N_clt = 12; M_trials = 2000;
clt_means = mean(rand(N_clt, M_trials), 1);
fprintf('Module 04: CLT Mean = %.4f (Theory 0.5000)\n', mean(clt_means));

%% Module 05: Rosenbrock Optimization (fminunc / gradient descent)
rosen = @(x) (1 - x(1))^2 + 10*(x(2) - x(1)^2)^2;
x_opt = fminsearch(rosen, [-1.2, 1.0]);
fprintf('Module 05: Rosenbrock optimum = (%.4f, %.4f)\n', x_opt(1), x_opt(2));

%% Summary Plot
figure('Name', 'Mathematic World Core Overview', 'Color', 'w');
subplot(2,2,1); plot(y_ode(:,1), y_ode(:,2), 'LineWidth', 1.5);
xlabel('x_1'); ylabel('x_2'); title('Van der Pol Phase Portrait'); grid on;

subplot(2,2,2); step(H); title('2nd-Order Step Response'); grid on;

subplot(2,2,3); histogram(clt_means, 25, 'Normalization', 'pdf');
xlabel('Sample Mean'); ylabel('Density'); title('CLT (n=12 Uniform)'); grid on;

subplot(2,2,4);
[X, Y] = meshgrid(linspace(-2, 2, 80), linspace(-1, 3, 80));
Z = (1 - X).^2 + 10*(Y - X.^2).^2;
contour(X, Y, log1p(Z), 20); hold on; plot(x_opt(1), x_opt(2), 'r*', 'MarkerSize', 10);
xlabel('x'); ylabel('y'); title('Rosenbrock Contours & Optimum'); grid on;
