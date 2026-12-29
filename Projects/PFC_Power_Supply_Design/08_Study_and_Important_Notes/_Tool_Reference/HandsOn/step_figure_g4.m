function step_figure_g4(n, s, outdir)
%STEP_FIGURE_G4  Waveform pictures wN.png of the tested steps of PFC guide 4 (interleaved boost PFC, droop sharing).
blue = [0.12 0.37 0.68];  red = [0.75 0.22 0.17];  grey = [0.45 0.5 0.55];  green = [0.15 0.5 0.3];
if ~ismember(n, [4 5 6 7 8 9 11]), return, end
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 560], 'DefaultAxesFontSize', 12);
switch n
case {4, 5}
    if n == 4, r = s.step; else, r = s.half; end
    t = (r.zt - 0.055)*1e6;  tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');
    nexttile;  plot(t, r.ziL1, 'Color', blue, 'LineWidth', 1.8);  hold on;  plot(t, r.ziL2, '--', 'Color', red, 'LineWidth', 1.8);
    plot(t, abs(r.zi), 'Color', grey, 'LineWidth', 1.8);  grid on;  ylabel('Current (A)');  ylim([0 6]);
    legend('Choke 1', 'Choke 2', 'Sum = |line current|', 'Location', 'southeast', 'Orientation', 'horizontal');
    nexttile;  plot(t, r.ziC, 'Color', green, 'LineWidth', 1.4);  grid on;  ylabel('Capacitor current (A)');  ylim([-3 5]);
    xlabel(tl, 'Time from the crest of the line voltage (\mus)');
case 6
    r = s.both;  tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');
    nexttile;  plot(r.t, abs(r.i), 'Color', grey, 'LineWidth', 1.6);  hold on;  plot(r.t, r.iL1, 'Color', blue, 'LineWidth', 1.6);
    plot(r.t, r.iL2, '--', 'Color', red, 'LineWidth', 1.6);  grid on;  ylabel('Current (A)');  legend('|Line current|', 'Choke 1', 'Choke 2');
    nexttile;  plot(r.t, r.vo, 'Color', red, 'LineWidth', 1.6);  grid on;  ylabel('V_{bus} (V)');
    xlabel(tl, 'Time in the last line cycle (ms), currents without their 100 kHz part');
case 7
    tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');  vac = [90 230 264];
    nexttile;  D = linspace(0.02, 0.98, 400);  K = (D >= 0.5).*(2*D - 1)./D + (D < 0.5).*(1 - 2*D)./(1 - D);
    plot(D, K, 'Color', blue, 'LineWidth', 1.8);  hold on
    for k = 1:3
        r = s.line{2*k};  d = 1 - sqrt(2)*vac(k)/400;  plot(d, r.pp/r.pp1, 'o', 'MarkerSize', 9, 'MarkerFaceColor', red, 'MarkerEdgeColor', 'w');
        text(d + 0.03, r.pp/r.pp1 + 0.03, sprintf('%d V', vac(k)), 'FontSize', 12);
    end
    grid on;  xlabel('Duty cycle D');  ylabel('Ripple of the sum / ripple of one choke');  legend('Formula K(D)', 'Simulated at the crest', 'Location', 'north');
    nexttile;  y = zeros(3, 2);  for k = 1:3, y(k, :) = [s.line{2*k-1}.IC, s.line{2*k}.IC]; end
    b = bar(y, 1);  b(1).FaceColor = [0.7 0.74 0.78];  b(2).FaceColor = blue;  grid on;  xticklabels(compose('%d V', vac));
    ylabel('RMS current of the bus capacitor (A)');  xlabel('Line voltage');  legend('Carriers in step', 'Half a period apart');
case 8
    tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');  ttl = {'Copied pulse, equal parts', 'Copied pulse, diode of phase 2 drops 0.8 V more', 'Two current loops, diode of phase 2 drops 0.8 V more'};
    for k = 1:3
        nexttile;  r = s.share{k};  plot(r.t, r.iL1, 'Color', blue, 'LineWidth', 1.7);  hold on;  plot(r.t, r.iL2, '--', 'Color', red, 'LineWidth', 1.7);
        grid on;  title(ttl{k}, 'FontWeight', 'normal', 'FontSize', 12);  ylim([0 3.5]);
        if k == 1, legend('Choke 1', 'Choke 2', 'Location', 'northeast', 'Orientation', 'horizontal'); end
    end
    ylabel(tl, 'Choke current without its 100 kHz part (A)');  xlabel(tl, 'Time in the last line cycle (ms)');
case 9
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  ttl = {'120 W with two phases', '120 W with one phase'};
    for k = 1:2
        nexttile;  r = s.shed{2 + k};  plot(r.t, r.i, 'Color', grey, 'LineWidth', 1.6);  hold on;  plot(r.t, r.iL1, 'Color', blue, 'LineWidth', 1.6);  plot(r.t, r.iL2, '--', 'Color', red, 'LineWidth', 1.6);
        grid on;  title(ttl{k}, 'FontWeight', 'normal', 'FontSize', 12);
        if k == 1, legend('Line', 'Choke 1', 'Choke 2', 'Orientation', 'horizontal', 'Location', 'southwest'); end
    end
    ylabel(tl, 'Current without its 100 kHz part (A)');  xlabel(tl, 'Time in the last line cycle (ms)');
case 11
    tl = tiledlayout(f, 2, 2, 'TileSpacing', 'compact');
    for k = 1:4
        nexttile;  r = s.droop{k};  plot(r.t, r.IA, 'Color', blue, 'LineWidth', 1.7);  hold on;  plot(r.t, r.IB, '--', 'Color', red, 'LineWidth', 1.7);
        grid on;  ylim([0 1.6]);  title(sprintf('Droop %d \\Omega', r.Rd), 'FontWeight', 'normal', 'FontSize', 12);
        if k == 1, legend('Converter A (401 V)', 'Converter B (399 V)', 'Location', 'southwest'); end
    end
    ylabel(tl, 'Output current, mean of 10 ms (A)');  xlabel(tl, 'Time (s)');
end
exportgraphics(f, fullfile(outdir, sprintf('w%d.png', n)), 'Resolution', 150);
close(f);
end
