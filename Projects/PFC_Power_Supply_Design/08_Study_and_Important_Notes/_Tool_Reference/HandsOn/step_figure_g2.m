function step_figure_g2(n, g, outdir)
%STEP_FIGURE_G2  Waveform pictures wN.png of the tested steps of PFC guide 2, the boost PFC in continuous conduction.
blue = [0.12 0.37 0.68];  red = [0.75 0.22 0.17];  grey = [0.45 0.5 0.55];  orange = [0.80 0.45 0.05];  green = [0.15 0.48 0.24];  pale = [0.70 0.74 0.78];
if ~ismember(n, 4:10), return, end
new = @(h) figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 h], 'DefaultAxesFontSize', 12, 'DefaultLineLineWidth', 1.5);
f = new(560);  ms = 'Time in the last line cycle (ms)';
switch n
case 4
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  r = g.plain;
    nexttile;  plot(r.t, abs(r.v), 'Color', grey);  hold on;  plot(r.t, r.vo, 'Color', red);  grid on;  ylabel('Voltage (V)');  legend('|v| of the mains', 'Bus', 'Location', 'south');
    nexttile;  plot(r.t, r.i, 'Color', blue);  grid on;  ylabel('i (A)');  xlabel(tl, ms);
case 5
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  r = g.fixed;
    nexttile;  plot(r.t, r.iref, 'Color', orange, 'LineWidth', 3);  hold on;  plot(r.t, r.iL, 'Color', blue);  grid on;  ylabel('Current (A)');
    legend('Command', 'Choke current, average of each 10 \mus', 'Location', 'northoutside', 'Orientation', 'horizontal');  xlabel(ms);
    nexttile;  zoom_(r, blue, orange);
case 6
    tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');  r = g.both;
    nexttile;  plot(r.t, r.v/100, 'Color', grey);  hold on;  plot(r.t, r.i, 'Color', blue);  grid on;  ylabel('v/100 (V), i (A)');  legend('Line voltage / 100', 'Line current', 'Location', 'northeast');
    nexttile;  plot(r.t, r.vo, 'Color', red);  grid on;  ylabel('Bus (V)');
    nexttile;  plot(r.t, r.vea, 'Color', green);  grid on;  ylabel('V_{ea} (V)');  xlabel(tl, ms);
case 7
    tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');  v = [90 230 264];
    for k = 1:3
        nexttile;  r = g.line{k};  plot(r.t, r.iref.*sign(r.v), 'Color', orange, 'LineWidth', 3);  hold on;  plot(r.t, r.i, 'Color', blue);
        grid on;  title(sprintf('%d V', v(k)));  ylabel('i (A)');  if k == 1, legend('Command', 'Line current', 'Location', 'northeast'); end
    end
    xlabel(tl, ms);  save_(f, outdir, 'w7');
    f = new(560);  tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');  o = {g.noduty, g.nervous, g.frozen};
    name = {'a) 230 V, no duty feed-forward', 'b) 230 V, voltage loop three times as fast', 'c) 90 V, line voltage feed-forward frozen at 230 V'};
    for k = 1:3
        nexttile;  if k < 3, plot(g.both.t, g.both.i, 'Color', pale, 'LineWidth', 3); else, plot(g.line{1}.t, g.line{1}.i, 'Color', pale, 'LineWidth', 3); end
        hold on;  plot(o{k}.t, o{k}.i, 'Color', red);  grid on;  title(name{k});  ylabel('i (A)');  if k == 1, legend('Healthy', 'Changed', 'Location', 'northeast'); end
    end
    xlabel(tl, ms);  save_(f, outdir, 'w7b');  return
case 8
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');
    nexttile;  plot(g.core.i, g.core.L*1e6, 'o-', 'Color', blue, 'MarkerFaceColor', blue);  hold on;  yline(600, '--', '600 \muH of the ideal choke', 'Color', orange, 'FontSize', 12, 'LabelHorizontalAlignment', 'right');
    grid on;  xlabel('Choke current (A)');  ylabel('L (\muH)');  ylim([0 1100]);
    nexttile;  a = g.line{1};  b = g.real;  t0 = b.zt(1);  k = a.zt <= t0 + 4e-5;  m = b.zt <= t0 + 4e-5;
    plot((a.zt(k) - t0)*1e6, a.zi(k), 'Color', orange, 'LineWidth', 2.5);  hold on;  plot((b.zt(m) - t0)*1e6, b.zi(m), 'Color', blue);  grid on;
    legend('Ideal 600 \muH', 'Real core, 110 turns', 'Location', 'northoutside', 'Orientation', 'horizontal');  ylabel('i_L at the 90 V peak (A)');  xlabel('Time (\mus)');
    save_(f, outdir, 'w8');
    f = new(420);  plot(g.both.t, g.both.i, 'Color', blue);  hold on;  plot(g.half.t, g.half.i, 'Color', red);  grid on;  xlim([0 10]);
    legend('600 \muH', '300 \muH', 'Location', 'northeast');  ylabel('Line current (A)');  xlabel(ms);
    save_(f, outdir, 'w8b');  return
case 9
    tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');  a = g.drop;  b = g.ovp;
    nexttile;  plot(a.T, a.all_v, 'Color', grey);  grid on;  ylabel('Line (V)');  xlim([0 100]);
    nexttile;  plot(a.T, a.all_vo, 'Color', pale, 'LineWidth', 3);  hold on;  plot(b.T, b.all_vo, 'Color', blue);  plot(b.T, b.all_ve, '--', 'Color', orange);  grid on;  ylabel('Bus (V)');  xlim([0 100]);
    legend('No protection', 'With protection', 'With protection, equations', 'Location', 'northoutside', 'Orientation', 'horizontal');
    nexttile;  plot(b.T, b.all_iL, 'Color', blue);  grid on;  ylabel('i_L (A)');  xlim([0 100]);  xlabel(tl, 'Time (ms)');
case 10
    delete(f);  f = new(680);  tl = tiledlayout(f, 3, 2, 'TileSpacing', 'compact');  name = {'90 V, no ramp', '90 V, ramp 3.33 A', '230 V, no ramp', '230 V, ramp 3.33 A'};
    for k = 1:2, nexttile;  zoom_(g.peak{k}, blue, orange);  title(name{k}); end
    for k = 1:4, nexttile;  r = g.peak{k};  plot(r.t, r.iref.*sign(r.v), 'Color', orange);  hold on;  plot(r.t, r.i, 'Color', blue);  grid on;  title(name{k});  ylabel('i (A)');  xlabel('ms');
        if k == 1, legend('Command (peak)', 'Line current', 'Location', 'northeast'); end, end
end
save_(f, outdir, sprintf('w%d', n));
end

function zoom_(r, c1, c2)
t0 = r.zt(1);  k = r.zt <= t0 + 1e-4;
plot((r.zt(k) - t0)*1e6, r.zr(k), 'Color', c2, 'LineWidth', 2.5);  hold on;  plot((r.zt(k) - t0)*1e6, r.zi(k), 'Color', c1);
grid on;  ylabel('i_L near the peak (A)');  xlabel('Time (\mus)');
end

function save_(f, outdir, name)
exportgraphics(f, fullfile(outdir, [name '.png']), 'Resolution', 150);
close(f);
end
