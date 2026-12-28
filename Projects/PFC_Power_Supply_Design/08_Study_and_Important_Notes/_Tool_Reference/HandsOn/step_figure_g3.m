function step_figure_g3(n, g, outdir)
%STEP_FIGURE_G3  Waveform pictures wN.png of the tested steps of PFC guide 3, critical and discontinuous conduction.
blue = [0.12 0.37 0.68];  red = [0.75 0.22 0.17];  grey = [0.45 0.5 0.55];  orange = [0.80 0.45 0.05];  green = [0.15 0.48 0.24];  pale = [0.70 0.74 0.78];
if ~ismember(n, [4:9 11]), return, end
new = @(h) figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 h], 'DefaultAxesFontSize', 12, 'DefaultLineLineWidth', 1.5);
f = new(560);  ms = 'Time in the last line cycle (ms)';  col = {red, blue, green};
switch n
case 4
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  r = g.fixed;
    nexttile;  plot(r.t, r.v/325, 'Color', pale, 'LineWidth', 3);  hold on;  plot(r.t, avg(r.i), 'Color', blue);  grid on;  ylabel('i (A)');  xlabel(ms);
    legend('Shape of the line voltage', 'Line current behind an EMI filter', 'Location', 'northeast');
    nexttile;  zoom_(r, 40, blue);  xlabel('Time at the crest (\mus)');
case 5
    tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');  r = g.crm;
    nexttile;  plot(r.t, r.v/100, 'Color', grey);  hold on;  plot(r.t, avg(r.i), 'Color', blue);  grid on;  ylabel('v/100 (V), i (A)');  legend('Line voltage / 100', 'Line current', 'Location', 'northeast');
    nexttile;  plot(r.t, r.vo, 'Color', red);  grid on;  ylabel('Bus (V)');
    nexttile;  plot(r.t, r.ton, 'Color', green);  grid on;  ylabel('On-time (\mus)');  ylim([1.5 2.3]);  xlabel(tl, ms);
case 6
    v = [90 230 264];
    for k = 1:3, r = g.line{k};  semilogy(r.ft, movmean(r.f, 7), 'Color', col{k});  hold on; end
    grid on;  xlim([0 10]);  ylim([30 1000]);  yline(150, ':', '150 kHz', 'FontSize', 12);  ylabel('Switching frequency (kHz)');  xlabel(ms);
    legend('90 V', '230 V', '264 V', 'Location', 'north', 'Orientation', 'horizontal');  yticks([30 50 100 200 500 1000]);
    save_(f, outdir, 'w6');
    f = new(420);  plot(g.crm.t, avg(g.crm.i), 'Color', pale, 'LineWidth', 3);  hold on;  plot(g.late.t, avg(g.late.i), 'Color', red);  grid on;
    legend('Start at once', 'Start 0.7 \mus late', 'Location', 'northeast');  ylabel('Line current (A)');  xlabel(ms);
    save_(f, outdir, 'w6b');  return
case 7
    delete(f);  f = new(680);  tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');  a = g.dcm1;  b = g.dcm{2};
    nexttile;  plot(a.t, avg(a.i), 'Color', red);  hold on;  plot(b.t, avg(b.i), 'Color', blue);  grid on;  ylabel('Line current (A)');  legend('Constant on-time', 'Corrected on-time', 'Location', 'northeast');
    nexttile;  plot(a.t, a.ton, 'Color', red);  hold on;  plot(b.t, b.ton, 'Color', blue);  grid on;  ylabel('On-time (\mus)');  xlabel(ms);
    nexttile;  zoom_(b, 100, blue);  xlabel('Time at the crest, corrected on-time (\mus)');
case 8
    delete(f);  f = new(680);  tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');  name = {'Critical conduction, Band = 9 A', 'Mixed mode, Band = 1 A', 'Mixed mode, Band = 0.5 A'};
    for k = 1:3
        nexttile;  r = g.mix{k};  plot(r.et, r.ei, 'Color', pale, 'LineWidth', 0.5);  hold on;  j = r.t < 10;  plot(r.t(j), r.iref(j), 'Color', orange, 'LineWidth', 2);
        grid on;  title(name{k});  ylabel('i_L (A)');  ylim([0 5.5]);  if k == 1, legend('Choke current', 'Command', 'Location', 'northeast'); end
    end
    xlabel(tl, 'Time in one half cycle of 90 V (ms)');  save_(f, outdir, 'w8');
    f = new(420);  c = {pale, blue, orange};
    for k = 1:3, r = g.mix{k};  m = r.zt >= 0.045 & r.zt <= 0.045 + 4e-5;  plot((r.zt(m) - 0.045)*1e6, r.zi(m), 'Color', c{k}, 'LineWidth', 2);  hold on; end
    grid on;  ylabel('i_L at the 90 V crest (A)');  xlabel('Time (\mus)');  legend('Band 9 A: CrM', 'Band 1 A', 'Band 0.5 A', 'Location', 'northoutside', 'Orientation', 'horizontal');
    save_(f, outdir, 'w8b');  return
case 9
    r = g.eq;  m = @(x) movmean(x, 25);
    plot(r.t, m(r.iL), 'Color', pale, 'LineWidth', 4);  hold on;  plot(r.t, m(r.ie), '--', 'Color', orange, 'LineWidth', 1.8);  grid on;
    ylabel('Choke current, average (A)');  xlabel(ms);  legend('Simscape circuit', 'Equation', 'Location', 'northoutside', 'Orientation', 'horizontal');
case 11
    delete(f);  f = new(640);  tl = tiledlayout(f, 2, 2, 'TileSpacing', 'compact');  k = [1 2 8 9];
    name = {'127 V: start at once', '127 V: start in the valley', '325 V: start in the valley', '325 V: start too late'};
    for j = 1:4
        nexttile;  r = g.bench{k(j)};  plot(r.t, r.vd, 'Color', blue);  hold on;  plot(r.t, r.aux*10, 'Color', orange);  xline(0, ':');  grid on;  title(name{j});  ylim([-350 450]);  xlim([-2 1]);
        if j == 1, legend('Drain voltage', '10 x winding voltage', 'Location', 'southwest'); end
    end
    ylabel(tl, 'V');  xlabel(tl, 'Time from the start of the next pulse (\mus)');
end
save_(f, outdir, sprintf('w%d', n));
end

function y = avg(x)
y = movmean(x, 25);                                   % 0.25 ms, only for the picture: it removes what is left of the ripple
end

function zoom_(r, us, c)
m = r.zt >= 0.045 & r.zt <= 0.045 + us*1e-6;
plot((r.zt(m) - 0.045)*1e6, r.zi(m), 'Color', c);  grid on;  ylabel('i_L (A)');  xlim([0 us]);
end

function save_(f, outdir, name)
exportgraphics(f, fullfile(outdir, [name '.png']), 'Resolution', 150);
close(f);
end
