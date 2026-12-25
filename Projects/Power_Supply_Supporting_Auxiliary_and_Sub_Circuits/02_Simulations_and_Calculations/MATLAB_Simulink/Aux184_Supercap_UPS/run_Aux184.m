%RUN_AUX184 Build both models, simulate, check against hand calculations, plot.
here = fileparts(mfilename('fullpath'));  addpath(here);
P = aux184_params();
build_Aux_Circuit_184_Supercap_UPS();
build_Aux_Circuit_184_Simulink();
names = {'Aux184_Supercap_Backup_System', 'Aux184_Supercap_Backup_Simulink'};
label = {'Simscape', 'Simulink'};

% Hand calculation
Cs    = 1/sum(1./P.C_vec);
t_chg = Cs*(P.V_sc_max - 4*P.V_init_cell)/P.I_chg;
R = 4*P.ESR_cell;  Pin = P.P_load_W/P.eta;  v = P.V_sc_max;  t_hold = 0;   % v = capacitor voltage
while true
    i = (v - sqrt(v^2 - 4*R*Pin))/(2*R);
    if v - i*R <= P.V_uv, break, end
    t_hold = t_hold + Cs*0.005/i;  v = v - 0.005;
end

res = struct();
for m = 1:2
    out = sim(names{m});
    vs = out.v_stack;  vc = out.v_cells;
    d  = squeeze(vc.Data);  if size(d,1) == 4, d = d.'; end
    t  = vs.Time;  V = squeeze(vs.Data);
    k_full = find(V >= P.V_sc_max - 0.05, 1);
    k_dead = find(t > P.t_fail & V < P.V_uv, 1);
    pre    = find(vc.Time < P.t_fail - 0.05, 1, 'last');
    res(m).t = t;  res(m).V = V;  res(m).tc = vc.Time;  res(m).Vc = d;
    res(m).t_chg  = t(k_full);
    res(m).t_hold = t(k_dead) - P.t_fail;
    res(m).vmax   = max(d(:));
    res(m).spread = max(d(pre,:)) - min(d(pre,:));
end

fprintf('\n%-22s %10s %10s %10s\n', 'Quantity', 'Hand', label{:});
fprintf('%-22s %10.2f %10.2f %10.2f\n', 'Charge time [s]',  t_chg,  res.t_chg);
fprintf('%-22s %10.2f %10.2f %10.2f\n', 'Ride-through [s]', t_hold, res.t_hold);
fprintf('%-22s %10s %10.3f %10.3f\n', 'Highest cell [V]', '<= 2.70', res.vmax);
fprintf('%-22s %10s %10.4f %10.4f\n', 'Cell spread [V]',  '-',       res.spread);

assert(all(abs([res.t_chg]  - t_chg)  < 0.08*t_chg),  'Charge time differs from hand value by more than 8%');
assert(all(abs([res.t_hold] - t_hold) < 0.08*t_hold), 'Ride-through differs from hand value by more than 8%');
assert(abs(diff([res.t_hold])) < 0.02*t_hold,         'The two models disagree');
assert(all([res.vmax] <= P.V_cell_max + 0.05),        'A cell exceeds its rating');
disp('All checks passed.');

f = figure('Visible','off', 'Position',[0 0 1000 700]);
subplot(2,1,1); plot(res(1).t, res(1).V, res(2).t, res(2).V, '--'); grid on
ylabel('Stack voltage [V]'); legend(label, 'Location','northwest'); title('Circuit 184: supercapacitor backup')
subplot(2,1,2); plot(res(1).tc, res(1).Vc); grid on
ylabel('Cell voltage [V]'); xlabel('Time [s]'); legend('C1','C2','C3','C4', 'Location','northwest')
exportgraphics(f, fullfile(here, 'Aux184_waveforms.png'), 'Resolution', 130);
close(f)
for m = 1:2, save_system(names{m}); close_system(names{m}, 0); end
