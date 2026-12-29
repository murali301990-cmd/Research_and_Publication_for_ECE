function step_figure_g7(n, s, outdir)
%STEP_FIGURE_G7  Waveform pictures wN.png of the tested steps of PFC guide 7 (inrush, EMI filter, discharge, brownout, OVP).
blue = [0.12 0.37 0.68];  red = [0.75 0.22 0.17];  grey = [0.45 0.5 0.55];  green = [0.15 0.5 0.3];
if ~ismember(n, 3:12), return, end
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 560], 'DefaultAxesFontSize', 12);
L = {'LineWidth', 1.7};
switch n
case 3
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  a = s.bare;
    nexttile;  plot(a.i.t*1e3, a.i.y, 'Color', blue, L{:});  grid on;  xlim([0 3]);  ylabel('Line current (A)');
    nexttile;  plot(a.vb.t*1e3, a.vb.y, 'Color', red, L{:});  grid on;  xlim([0 3]);  ylim([0 500]);  yline(450, ':', '450 V rating', L{:}, 'LabelHorizontalAlignment', 'left');  ylabel('Bus voltage (V)');  xlabel(tl, 'Time after switching on at the crest (ms)');
case 4
    q = {s.bare, s.byp, s.ntc};  c = {grey, red, blue};  tl = tiledlayout(f, 2, 1, 'TileSpacing', 'loose');
    nexttile;  hold on;  for k = 1:3, plot(q{k}.i.t*1e3, q{k}.i.y, 'Color', c{k}, L{:}); end,  grid on;  xlim([0 3]);  ylabel('Line current (A)');  xlabel('Time after switching on (ms)');
    legend('Choke only', 'Bypass diode', 'Bypass diode and 10 \Omega', 'Location', 'northeast');
    nexttile;  hold on;  for k = 1:3, plot(q{k}.vb.t*1e3, q{k}.vb.y, 'Color', c{k}, L{:}); end,  grid on;  xlim([0 60]);  ylim([0 500]);  yline(450, ':', '450 V rating', L{:});  ylabel('Bus voltage (V)');  xlabel('Time after switching on (ms)');
case 5
    q = {s.s0, s.s1, s.s2};  c = {grey, red, blue};  tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');
    nexttile;  hold on;  for k = 1:3, plot((q{k}.vr.t - 5e-3)*1e6, q{k}.vr.y, 'Color', c{k}, L{:}); end,  grid on;  xlim([-20 300]);  yline(600, ':', '600 V parts', L{:});  ylabel('Voltage after the bridge (V)');
    legend('Nothing', 'Varistor', 'Varistor and bypass diode', 'Location', 'northeast');
    nexttile;  hold on;  for k = 1:3, plot((q{k}.i.t - 5e-3)*1e6, q{k}.i.y, 'Color', c{k}, L{:}); end,  grid on;  xlim([-20 300]);  ylabel('Current into the bridge (A)');  xlabel(tl, 'Time after the surge began (\mus)');
case {6, 7, 8}
    w = {{s.n0, 'DM', 'No filter', red}};
    if n == 7, w{2} = {s.n1, 'DM', 'With the differential filter', blue}; end
    if n == 8, w = {{s.n2, 'L', 'Drain with 100 pF to earth, no common-mode filter', red}, {s.n3, 'L', 'Common-mode choke, Y capacitors and shield', blue}}; end
    hold on;
    for k = 1:numel(w), r = w{k}{1};  y = r.(w{k}{2});  j = y > 1;  stem(r.f(j)/1e6, y(j), 'filled', 'Color', w{k}{4}, 'MarkerSize', 5, 'LineWidth', 1.4); end
    x = [0.15 0.5 0.5 5];  plot(x, [66 56 56 56], '--', 'Color', grey, L{:});  plot(x, [56 46 46 46], '-', 'Color', green, L{:});
    set(gca, 'XScale', 'log', 'XTick', [0.1 0.2 0.5 1 2 5]);  xlim([0.09 5.5]);  ylim([0 125 + 35*(n == 8)]);  grid on;  xline(0.15, ':');
    legend([cellfun(@(q) q{3}, w, 'UniformOutput', false), {'Limit, quasi-peak', 'Limit, average'}], 'Location', 'northeast');  xlabel('Frequency (MHz)');  ylabel('Noise on the line conductor (dB\muV)');
case 9
    plot(s.b3.t - 0.025, s.b3.y, 'Color', red, L{:});  hold on;  plot(s.b5.t - 0.025, s.b5.y, 'Color', blue, L{:});  grid on;  xlim([-0.025 2]);  ylim([-400 420]);
    yline(60, ':', '60 V', L{:});  legend('1 M\Omega', '510 k\Omega', 'Location', 'southeast');  xlabel('Time after the plug was pulled (s)');  ylabel('Voltage between the pins (V)');
case 10
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');
    nexttile;  plot((s.act.t - 0.025)*1e3, s.act.y, 'Color', blue, L{:});  grid on;  xlim([-25 250]);  yline(60, ':', '60 V', L{:});  ylabel('Voltage between the pins (V)');
    nexttile;  plot((s.tim.t - 0.025)*1e3, s.tim.y*1e3, 'Color', green, L{:});  grid on;  xlim([-25 250]);  ylim([0 100]);  yline(40, ':', 'mains counts as lost', L{:}, 'LabelHorizontalAlignment', 'left');  ylabel('Timer (ms)');  xlabel(tl, 'Time after the plug was pulled (ms)');
case 11
    q = {s.g0, s.g1, s.g2};  h = {'No detector', 'One threshold', 'On above 82 V, off below 72 V'};  c = {red, grey, blue};  tl = tiledlayout(f, 4, 1, 'TileSpacing', 'compact');
    nexttile;  plot([0 1 2 3 4], [90 90 60 90 90], 'Color', green, L{:});  grid on;  ylim([50 100]);  title('Voltage of the grid', 'FontWeight', 'normal', 'FontSize', 12);  ylabel('V rms');
    for k = 1:3, nexttile;  plot(q{k}.I.t, q{k}.I.y, 'Color', c{k}, L{:});  grid on;  ylim([0 7]);  title(h{k}, 'FontWeight', 'normal', 'FontSize', 12);  ylabel('I (A rms)'); end
    xlabel(tl, 'Time (s)');
case 12
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');
    nexttile;  plot((s.o0.t - 0.5)*1e3, s.o0.y, 'Color', red, L{:});  hold on;  plot((s.o1.t - 0.5)*1e3, s.o1.y, 'Color', blue, L{:});  grid on;  xlim([-50 300]);  ylim([385 440]);  yline(420, ':', L{:});  ylabel('Bus voltage (V)');
    legend('No protection', 'OVP at 420 V', 'Location', 'northeast');  title('Load from 300 to 30 W', 'FontWeight', 'normal', 'FontSize', 12);
    nexttile;  plot((s.o2.t - 0.5)*1e3, s.o2.y, 'Color', red, L{:});  hold on;  plot((s.o3.t - 0.5)*1e3, s.o3.y, 'Color', blue, L{:});  grid on;  xlim([-50 300]);  ylim([385 490]);  yline(450, ':', '450 V rating', L{:});  ylabel('Bus voltage (V)');
    legend('OVP on the wrong divider', 'OVP with its own divider', 'Location', 'northeast');  title('The same with a divider that is 12 % wrong', 'FontWeight', 'normal', 'FontSize', 12);  xlabel(tl, 'Time after the load change (ms)');
end
exportgraphics(f, fullfile(outdir, sprintf('w%d.png', n)), 'Resolution', 150);
close(f);
end
