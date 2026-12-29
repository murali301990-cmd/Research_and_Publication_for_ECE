function step_figure_g8(n, s, outdir)
%STEP_FIGURE_G8  Waveform pictures wN.png of the tested steps of PFC guide 8 (digital control).
blue = [0.12 0.37 0.68];  red = [0.75 0.22 0.17];  grey = [0.45 0.5 0.55];  green = [0.15 0.5 0.3];
if ~ismember(n, [3 5 6 7 8 10 11 13]), return, end
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 600], 'DefaultAxesFontSize', 12);
L = {'LineWidth', 1.6};  tt = {'FontWeight', 'normal', 'FontSize', 12};  T = 1e3/65;
switch n
case 3
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  q = {s.dc, s.dc6};  h = {'Duty cycle 0.5', 'Duty cycle 0.6'};
    for k = 1:2, nexttile;  plot((q{k}.zt - q{k}.zt(1))*1e6, q{k}.zi, 'Color', blue, L{:});  grid on;  title(h{k}, tt{:});  ylabel('Choke current (A)');  end
    xlabel(tl, 'Time (\mus)');
case 5
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact');  a = s.nofilt;  b = s.step;  c = s.step65;
    nexttile;  stairs(a.n(9:end)*T, a.hand, '--', 'Color', grey, L{:});  hold on;  stairs(a.n*T, a.i, 'Color', green, L{:});  stairs(b.n*T, b.i, 'Color', blue, L{:});  grid on;  xlim([-60 700]);  ylim([4.6 8.2]);
    yline(7, ':');  legend('By hand', 'Circuit without input filter', 'Circuit with input filter', 'Location', 'southeast');  title('Crossover 4 kHz', tt{:});  ylabel('Sampled current (A)');
    nexttile;  stairs(b.n*T, b.i, 'Color', blue, L{:});  hold on;  stairs(c.n*T, c.i, 'Color', red, L{:});  grid on;  xlim([-60 700]);  ylim([4.6 8.2]);
    yline(7, ':');  legend('4 kHz', '6.5 kHz', 'Location', 'southeast');  title('With input filter', tt{:});  ylabel('Sampled current (A)');  xlabel(tl, 'Time after the step (\mus)');
case {6, 7}
    r = s.fixed;  if n == 7, r = s.ac{2}; end,  tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');
    nexttile;  yyaxis left;  plot(r.t, r.v, 'Color', grey, L{:});  ylabel('v_{ac} (V)');  ylim([-400 400]);  yyaxis right;  plot(r.t, r.i, 'Color', blue, L{:});  ylabel('i (A)');  ylim([-8 8]);  grid on;
    set(gca, 'YColor', blue);  yyaxis left;  set(gca, 'YColor', grey);
    nexttile;  plot(r.t, r.iL, 'Color', blue, L{:});  grid on;  ylabel('i_L (A)');
    nexttile;  plot(r.t, r.vo, 'Color', red, L{:});  grid on;  ylabel('V_{bus} (V)');  xlabel(tl, 'Time in the last mains cycle (ms)');
case 8
    q = {s.ac{1}, s.load{2}, s.nonotch, s.noff};  h = {'85 V, 1000 W', '230 V, 500 W', '230 V, 1000 W, no notch filter', '230 V, 1000 W, no duty feed-forward'};  tl = tiledlayout(f, 2, 2, 'TileSpacing', 'compact');
    for k = 1:4
        r = q{k};  nexttile;  plot(r.t, r.i, 'Color', blue, L{:});  hold on;  plot(r.t, r.v*r.P/mean(r.v.^2), '--', 'Color', grey, L{:});  grid on;  title(sprintf('%s: THD %.1f %%', h{k}, r.THD), tt{:});
        if k == 1, legend('Line current', 'Ideal, same power', 'Location', 'northeast'); end
    end
    xlabel(tl, 'Time in the last mains cycle (ms)');  ylabel(tl, 'Current (A)');
case 10
    r = s.start;  tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');
    nexttile;  plot(r.T, r.all_vo, 'Color', red, L{:});  hold on;  plot(r.T, r.all_vref/0.0066, '--', 'Color', grey, L{:});  grid on;  legend('Bus', 'Reference', 'Location', 'southeast');  ylabel('Voltage (V)');
    nexttile;  plot(r.T, r.all_iL, 'Color', blue, L{:});  grid on;  ylabel('i_L (A)');
    nexttile;  plot(r.T, r.all_state, 'Color', green, L{:});  grid on;  ylim([-0.2 3.2]);  yticks(0:3);  yticklabels({'IDLE', 'SOFT START', 'RUN', 'FAULT'});  xlabel(tl, 'Time (ms)');
case 11
    f.Position(4) = 820;  tl = tiledlayout(f, 4, 2, 'TileSpacing', 'compact');  v = @(r, c) plot(r.T - 20, r.(c), 'Color', blue, L{:});
    nexttile;  v(s.down, 'all_vo');  grid on;  title('Load 1000 W to 500 W', tt{:});  ylabel('V_{bus} (V)');   nexttile;  v(s.up, 'all_vo');  grid on;  title('Load 500 W to 1000 W', tt{:});
    nexttile;  v(s.sag, 'all_vo');  grid on;  title('Mains 230 V to 115 V', tt{:});  ylabel('V_{bus} (V)');    nexttile;  v(s.sag, 'all_iL');  grid on;  title('The same: choke current', tt{:});  ylabel('i_L (A)');
    nexttile;  v(s.brown, 'all_vo');  grid on;  title('Mains 230 V to 60 V', tt{:});  ylabel('V_{bus} (V)');   nexttile;  st(s.brown);  title('The same: state', tt{:});
    nexttile;  v(s.ovp, 'all_vo');  grid on;  yline(420, ':', L{:});  title('Load 1000 W to 50 W, limit 420 V', tt{:});  ylabel('V_{bus} (V)');  nexttile;  st(s.ovp);  title('The same: state', tt{:});
    xlabel(tl, 'Time after the event (ms)');
case 13
    q = {s.eqload, s.eqsag};  h = {'Load 1000 W to 500 W', 'Mains 230 V to 115 V'};  tl = tiledlayout(f, 2, 2, 'TileSpacing', 'compact');
    for k = 1:2, nexttile;  plot(q{k}.T - 20, q{k}.all_vo, 'Color', blue, L{:});  hold on;  plot(q{k}.T - 20, q{k}.all_ve, '--', 'Color', red, L{:});  grid on;  title(h{k}, tt{:});  if k == 1, ylabel('Bus voltage (V)');  legend('Simscape', 'Equations', 'Location', 'southeast'); end, end
    for k = 1:2, nexttile;  plot(q{k}.T - 20, q{k}.all_iL, 'Color', blue, L{:});  hold on;  plot(q{k}.T - 20, q{k}.all_ie, '--', 'Color', red, L{:});  grid on;  if k == 1, ylabel('Choke current (A)'); end, end
    xlabel(tl, 'Time after the event (ms)');
end
exportgraphics(f, fullfile(outdir, sprintf('w%d.png', n)), 'Resolution', 150);
close(f);

    function st(r)
        plot(r.T - 20, r.all_state, 'Color', green, L{:});  grid on;  ylim([-0.2 3.2]);  yticks(0:3);  yticklabels({'IDLE', 'SOFT START', 'RUN', 'FAULT'});
    end
end
