function step_figure_g6(n, s, outdir)
%STEP_FIGURE_G6  Waveform pictures wN.png of the tested steps of PFC guide 6 (buck, buck-boost, flyback, LLC).
blue = [0.12 0.37 0.68];  red = [0.75 0.22 0.17];  grey = [0.45 0.5 0.55];  green = [0.15 0.5 0.3];
if ~ismember(n, [4:9 11]), return, end
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 560], 'DefaultAxesFontSize', 12);
switch n
case {4, 5, 6}
    q = {'buck', 'bb', 'fly'};  r = s.(q{n - 3});  tl = tiledlayout(f, 2, 2, 'TileSpacing', 'compact');
    U = [90 230];  lim = [1.3 0.6];
    for k = 1:2
        nexttile;  yyaxis left;  plot(r{k}.t, r{k}.i, 'Color', blue, 'LineWidth', 1.8);  ylim(lim(k)*[-1 1]);  if k == 1, ylabel('Line current (A)'); end
        yyaxis right;  plot(r{k}.t, r{k}.v, '--', 'Color', grey, 'LineWidth', 1.2);  ylim(U(k)*1.7*[-1 1]);  if k == 2, ylabel('Line voltage (V)'); end
        a = gca;  a.YAxis(1).Color = blue;  a.YAxis(2).Color = grey;  grid on;  title(sprintf('%d V AC, PF %.3f', U(k), r{k}.PF), 'FontWeight', 'normal', 'FontSize', 12);  xlabel('Time in the last line cycle (ms)');
    end
    nexttile;  plot(r{2}.tiL, r{2}.ziL, 'Color', blue, 'LineWidth', 1.6);  grid on;  xlim([0 40]);  ylabel('Choke current (A)');  xlabel('230 V AC, at the crest (\mus)');
    nexttile;  plot(r{2}.tvq, r{2}.zvq, 'Color', red, 'LineWidth', 1.6);  grid on;  xlim([0 40]);  ylabel('Transistor voltage (V)');  xlabel('230 V AC, at the crest (\mus)');
case 7
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  a = s.fly{2};  b = s.leak{2};
    nexttile;  plot(a.tvq, a.zvq, 'Color', grey, 'LineWidth', 1.6);  grid on;  xlim([0 40]);  ylim([-20 560]);  title('Without leakage inductance', 'FontWeight', 'normal', 'FontSize', 12);
    nexttile;  plot(b.tvq, b.zvq, 'Color', red, 'LineWidth', 1.6);  grid on;  xlim([0 40]);  ylim([-20 560]);  title('With 1.2 \muH leakage inductance and the clamp', 'FontWeight', 'normal', 'FontSize', 12);
    ylabel(tl, 'Transistor voltage (V)');  xlabel(tl, '230 V AC, at the crest (\mus)');
case 8
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  a = s.loop{1};  b = s.loop{2};
    nexttile;  plot(a.t, a.i, 'Color', green, 'LineWidth', 1.8);  hold on;  plot(b.t, b.i, 'Color', blue, 'LineWidth', 1.8);  grid on;  ylabel('Line current (A)');  ylim([-1.4 1.4]);
    legend('90 V AC', '230 V AC', 'Location', 'northeast');
    nexttile;  plot(a.t, a.vo, 'Color', green, 'LineWidth', 1.8);  hold on;  plot(b.t, b.vo, 'Color', blue, 'LineWidth', 1.8);  grid on;  ylabel('Output voltage (V)');  ylim([45 51]);
    xlabel(tl, 'Time in the last line cycle (ms)');
case 9
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  a = s.loop{2};  b = s.fast;
    nexttile;  plot(a.t, a.i, 'Color', blue, 'LineWidth', 1.8);  hold on;  plot(b.t, b.i, 'Color', red, 'LineWidth', 1.8);  grid on;  ylabel('Line current (A)');  ylim([-0.7 0.7]);
    legend('Slow loop', 'Ten times faster', 'Location', 'northeast');
    nexttile;  plot(a.t, a.vo, 'Color', blue, 'LineWidth', 1.8);  hold on;  plot(b.t, b.vo, 'Color', red, 'LineWidth', 1.8);  grid on;  ylabel('Output voltage (V)');  ylim([45 51]);
    xlabel(tl, 'Time in the last line cycle (ms)');
case 11
    q = s.llc;  tl = tiledlayout(f, 4, 1, 'TileSpacing', 'compact');
    nexttile;  plot(q.v(:,1)*1e3, q.v(:,2), 'Color', grey, 'LineWidth', 1.6);  grid on;  ylabel('|v| (V)');
    nexttile;  plot(q.i(:,1)*1e3, q.i(:,2), 'Color', blue, 'LineWidth', 1.4);  grid on;  ylabel('i (A)');
    nexttile;  plot(q.f(:,1)*1e3, q.f(:,2)/1e3, 'Color', green, 'LineWidth', 1.6);  grid on;  ylabel('f (kHz)');  ylim([40 105]);
    nexttile;  plot(q.ir(:,1)*1e3, q.ir(:,2), 'Color', red, 'LineWidth', 0.5);  grid on;  ylabel('i_r (A)');  xlabel(tl, 'Time in one half wave (ms)');
end
exportgraphics(f, fullfile(outdir, sprintf('w%d.png', n)), 'Resolution', 150);
close(f);
end
