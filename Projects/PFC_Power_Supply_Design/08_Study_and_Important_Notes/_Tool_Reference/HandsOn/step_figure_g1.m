function step_figure_g1(n, g, outdir)
%STEP_FIGURE_G1  Waveform pictures wN.png of the tested steps of PFC guide 1, power factor and harmonics.
blue = [0.12 0.37 0.68];  red = [0.75 0.22 0.17];  grey = [0.45 0.5 0.55];  orange = [0.80 0.45 0.05];  green = [0.15 0.48 0.24];
if ~ismember(n, 4:10), return, end
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 560], 'DefaultAxesFontSize', 12, 'DefaultLineLineWidth', 1.5);
switch n
case 4
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  o = {g.B0, g.B1};  name = {'Motor alone', 'With 16 \muF in parallel'};
    for k = 1:2
        nexttile;  [t, v] = cyc(o{k}, 'v');  [ti, i] = cyc(o{k}, 'iB');
        yyaxis left;  plot(t, v, 'Color', grey);  ylabel('v (V)');  ylim([-400 400]);  set(gca, 'YColor', grey);
        yyaxis right;  plot(ti, i, 'Color', blue);  ylabel('i (A)');  ylim([-2.4 2.4]);  set(gca, 'YColor', blue);
        grid on;  title(name{k});  xlim([0 20]);
    end
    xlabel(tl, 'Time in the last line cycle (ms)');
case 5
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');
    nexttile;  [t, v] = cyc(g.C, 'v');  [tb, vb] = cyc(g.C, 'VC');  plot(t, abs(v), 'Color', grey);  hold on;  plot(tb, vb, 'Color', red);
    grid on;  ylabel('Voltage (V)');  legend('|v| of the mains', 'Bus', 'Location', 'south');  xlim([0 20]);
    nexttile;  [t, i] = cyc(g.C, 'iC');  plot(t, i, 'Color', blue);  grid on;  ylabel('i (A)');  xlim([0 20]);
    xlabel(tl, 'Time in the last line cycle (ms)');
case 6
    r = g.lim;  k = 3:2:39;
    b = bar(k, [r.H(k).' r.limD(k).' r.limA(k).'], 1);
    b(1).FaceColor = blue;  b(2).FaceColor = [0.95 0.72 0.42];  b(3).FaceColor = [0.85 0.87 0.9];
    set(gca, 'YScale', 'log', 'YLim', [5e-3 4], 'XTick', k);  grid on;
    legend('Plain rectifier, 200 W', 'Class D limit', 'Class A limit', 'Location', 'northeast');
    xlabel('Harmonic number n');  ylabel('RMS current (A)');
    save_(f, outdir, 'w6');
    f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 480], 'DefaultAxesFontSize', 12);
    [t, i] = cyc(g.C, 'iC');  [t, u] = unique(t);  i = i(u);  N = 4000;  tg = (0:N-1)*20/N;  x = interp1(t, i, tg, 'linear', 'extrap');
    F = fft(x)/N;  m = {1, 1:3, 1:7, 1:39};  tl = tiledlayout(f, 2, 2, 'TileSpacing', 'compact');
    for q = 1:4
        nexttile;  y = zeros(1, N);
        for h = m{q}(1):2:m{q}(end), y = y + 2*real(F(h + 1)*exp(1i*2*pi*h*tg/20)); end
        plot(tg, x, 'Color', [0.7 0.74 0.78], 'LineWidth', 3);  hold on;  plot(tg, y, 'Color', blue, 'LineWidth', 1.5);  grid on;  ylim([-7.5 7.5]);
        name = {'Harmonic 1 only', 'Harmonics 1 and 3', 'Harmonics 1, 3, 5, 7', 'Odd harmonics 1 to 39'};  title(name{q});
    end
    xlabel(tl, 'Time (ms)');  ylabel(tl, 'Current (A)');
    save_(f, outdir, 'w6b');  return
case 7
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  col = {orange, green, red, blue};
    nexttile;  hold on;  [t, i] = cyc(g.C, 'iC');  plot(t, i, 'Color', [0.7 0.74 0.78]);
    for k = 1:4, [t, i] = cyc(g.D{k}, 'iD');  plot(t, i, 'Color', col{k}); end
    grid on;  ylabel('i (A)');  legend('no choke', '10 mH', '20 mH', '30 mH', '40 mH', 'Location', 'northeast');  xlim([0 20]);  box on
    nexttile;  hold on;  [t, v] = cyc(g.C, 'VC');  plot(t, v, 'Color', [0.7 0.74 0.78]);
    for k = 1:4, [t, v] = cyc(g.D{k}, 'VD');  plot(t, v, 'Color', col{k}); end
    grid on;  ylabel('Bus (V)');  xlim([0 20]);  box on
    xlabel(tl, 'Time in the last line cycle (ms)');
case 8
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  c = {'C', 'D', 'E'};  col = {[0.6 0.64 0.68], orange, blue};
    nexttile;  hold on;  for k = 1:3, [t, i] = cyc(g.E, ['i' c{k}]);  plot(t, i, 'Color', col{k}); end
    grid on;  ylabel('i (A)');  xlim([0 20]);  box on;  legend('Plain rectifier', 'Choke 40 mH', 'Valley-fill', 'Location', 'northeast');
    nexttile;  hold on;  for k = 1:3, [t, v] = cyc(g.E, ['V' c{k}]);  plot(t, v, 'Color', col{k}); end
    grid on;  ylabel('Bus (V)');  xlim([0 20]);  ylim([0 340]);  box on
    xlabel(tl, 'Time in the last line cycle (ms)');
    save_(f, outdir, 'w8');
    f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 420], 'DefaultAxesFontSize', 12);
    k = 3:2:39;  y = zeros(numel(k), 3);
    for q = 1:3
        r = g1_numbers(val(g.E, 'v').Time, val(g.E, 'v').Data, interp1(val(g.E, ['i' c{q}]).Time, val(g.E, ['i' c{q}]).Data, val(g.E, 'v').Time));
        y(:, q) = 100*r.H(k)./r.limD(k);
    end
    b = bar(k, y, 1);  for q = 1:3, b(q).FaceColor = col{q}; end
    set(gca, 'YScale', 'log', 'YLim', [5 1000], 'XTick', k);  grid on;  yline(100, '-', 'limit', 'LineWidth', 1.8, 'Color', red, 'FontSize', 12);
    xlabel('Harmonic number n');  ylabel('Share of the Class D limit (%)');  legend('Plain rectifier', 'Choke 40 mH', 'Valley-fill', 'Location', 'northeast');
    save_(f, outdir, 'w8b');  return
case 9
    [t, i] = cyc(g.X, 'iD');  plot(t, i, 'Color', blue, 'LineWidth', 3);  hold on;  [t, i] = cyc(g.X, 'iX');  plot(t, i, '--', 'Color', orange, 'LineWidth', 1.8);
    grid on;  legend('Simscape', 'Equations', 'Location', 'northeast');  ylabel('Line current (A)');  xlabel('Time in the last line cycle (ms)');  xlim([0 20]);
case 10
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'loose');
    nexttile;  [t, i] = cyc(g.C, 'iC');  plot(t, i, 'Color', [0.6 0.64 0.68]);  hold on;  [t, i] = cyc(g.open, 'iC');  plot(t, i, 'Color', red);
    grid on;  xlim([0 20]);  ylabel('i (A)');  legend('Healthy', 'Diode D1 open', 'Location', 'northeast');
    nexttile;  hold on;  col = {green, [0.6 0.64 0.68], orange, red};
    for k = 1:4, [t, v] = cyc(g.age{k}, 'VC');  plot(t, v, 'Color', col{k}); end
    grid on;  box on;  xlim([0 20]);  ylim([170 340]);  ylabel('Bus (V)');  legend('470 \muF', '220 \muF', '100 \muF', '47 \muF', 'Location', 'southeast', 'Orientation', 'horizontal');
    xlabel(tl, 'Time in the last line cycle (ms)');
end
save_(f, outdir, sprintf('w%d', n));
end

function s = val(o, n)
s = o.logsout.getElement(n).Values;
end

function [t, x] = cyc(o, n)
s = val(o, n);  k = s.Time >= s.Time(end) - 0.02 - 1e-9;
t = (s.Time(k) - (s.Time(end) - 0.02))*1e3;  x = s.Data(k);
end

function save_(f, outdir, name)
exportgraphics(f, fullfile(outdir, [name '.png']), 'Resolution', 150);
close(f);
end
