function step_figure_g5(n, s, outdir)
%STEP_FIGURE_G5  Waveform pictures wN.png of the tested steps of PFC guide 5 (bridgeless PFC).
blue = [0.12 0.37 0.68];  red = [0.75 0.22 0.17];  grey = [0.45 0.5 0.55];  green = [0.15 0.5 0.3];
if ~ismember(n, [5:8 10 11]), return, end
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 560], 'DefaultAxesFontSize', 12);
switch n
case {5, 6, 7, 8}
    q = {s.bridge, [], [], []};  if n > 5, q{2} = s.basic; end, if n > 6, q{3} = s.semi; end, if n > 7, q{4} = s.totem; end
    r = q{n - 4}{2};  tl = tiledlayout(f, 2, 3, 'TileSpacing', 'compact');
    nexttile([1 3]);  yyaxis left;  plot(r.t, r.i, 'Color', blue, 'LineWidth', 1.8);  ylabel('Line current (A)');  ylim([-2.5 2.5]);
    yyaxis right;  plot(r.t, r.v, '--', 'Color', grey, 'LineWidth', 1.2);  ylabel('Line voltage (V)');  ylim([-450 450]);  grid on
    a = gca;  a.YAxis(1).Color = blue;  a.YAxis(2).Color = grey;
    nexttile([1 2]);  plot(r.t, r.vm, 'Color', red, 'LineWidth', 1.8);  grid on;  ylim([-450 60]);  ylabel('Bus minus to earth (V)');  xlabel('Time in the last line cycle (ms), means of 10 \mus');
    nexttile;  plot((r.zt - r.zt(1))*1e6, r.zvm, 'Color', red, 'LineWidth', 1.6);  grid on;  ylim([-450 60]);  xlabel('Zoom at 15 ms (\mus)');
case 10
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  a = s.four{2};  b = s.late;
    nexttile;  plot((a.zt - 0.05)*1e6, a.zi, 'Color', blue, 'LineWidth', 1.6);  grid on;  xlim([-100 200]);  ylim([-6 2]);  title('Slow leg changes over in time: 10 V before zero off, 10 V after zero on', 'FontWeight', 'normal', 'FontSize', 12);
    nexttile;  plot((b.zt - 0.05)*1e6, b.zi, 'Color', red, 'LineWidth', 1.6);  grid on;  xlim([-100 200]);  ylim([-6 2]);  title('Lower transistor of the slow leg off 10 \mus too late', 'FontWeight', 'normal', 'FontSize', 12);
    ylabel(tl, 'Line current (A)');  xlabel(tl, 'Time from the zero crossing (\mus)');
case 11
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  col = {grey, green, red};
    nexttile;  hold on;  for k = 1:3, r = s.rec{k};  plot(r.t, r.i, 'Color', col{k}, 'LineWidth', 1.9); end
    grid on;  xlim([0 350]);  ylabel('Transistor current (A)');  legend('No recovery', 'SiC body diode', 'Silicon body diode', 'Location', 'northeast');
    nexttile;  hold on;  for k = 1:3, r = s.rec{k};  plot(r.t, r.v, 'Color', col{k}, 'LineWidth', 1.9); end
    grid on;  xlim([0 350]);  ylabel('Transistor voltage (V)');  xlabel(tl, 'Time from the gate step (ns)');
end
exportgraphics(f, fullfile(outdir, sprintf('w%d.png', n)), 'Resolution', 150);
close(f);
end
