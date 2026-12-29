function step_figure(n, s, outdir)
%STEP_FIGURE  Waveform pictures wN.png of the tested 3 kW totem-pole PFC steps.
if isfield(s, 'g1'), step_figure_g1(n, s.g1, outdir); return, end      % guide 1 has its own pictures
if isfield(s, 'g2'), step_figure_g2(n, s.g2, outdir); return, end      % guide 2 too
if isfield(s, 'g3'), step_figure_g3(n, s.g3, outdir); return, end      % guide 3 too
if isfield(s, 'g4'), step_figure_g4(n, s.g4, outdir); return, end      % guide 4 too
if isfield(s, 'g5'), step_figure_g5(n, s.g5, outdir); return, end      % guide 5 too
if isfield(s, 'g6'), step_figure_g6(n, s.g6, outdir); return, end      % guide 6 too
if isfield(s, 'g7'), step_figure_g7(n, s.g7, outdir); return, end      % guide 7 too
if isfield(s, 'g8'), step_figure_g8(n, s.g8, outdir); return, end      % guide 8 too
blue = [0.12 0.37 0.68];  red = [0.75 0.22 0.17];  grey = [0.45 0.5 0.55];
if ~ismember(n, [4 5 6 7 8 9 10 11]), return, end
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1000 560], 'DefaultAxesFontSize', 12);
switch n
case {4, 5, 6}
    te = s.out.log_v.Time(end);  w = [te - 0.04, te];  if n == 5, w = [0 te]; end
    tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');
    row(s.out.log_v, w, 'v_{ac} (V)', grey);  row(s.out.log_i, w, 'i_L (A)', blue);  row(s.out.log_vo, w, 'V_{bus} (V)', red);
    xlabel(tl, 'Time (ms)');
case 7
    k = 2:40;  b = bar(k, [s.H(k).' s.lims(k).'], 1);
    b(1).FaceColor = blue;  b(2).FaceColor = [0.85 0.87 0.9];
    set(gca, 'YScale', 'log', 'YLim', [1e-3 4]);  grid on;
    legend('3 kW PFC, simulated', 'IEC 61000-3-2 Class A limit', 'Location', 'northeast');
    xlabel('Harmonic number n');  ylabel('RMS current (A)');
case 8
    ts = s.out_nervous.log_i;  t = ts.Time;  k = t > t(end) - 0.02;
    [tb, ib] = average(ts, 1e-5);  kb = tb > t(end) - 0.02;
    plot(tb(kb)*1e3, ib(kb), 'Color', blue, 'LineWidth', 1.6);  hold on
    a = 2*mean(ib(kb).*sin(2*pi*50*tb(kb)));
    plot(tb(kb)*1e3, a*sin(2*pi*50*tb(kb)), '--', 'Color', grey, 'LineWidth', 1.3);  grid on;
    legend('Line current, voltage loop samples every 10 \mus', 'Pure sine wave', 'Location', 'northeast');
    xlabel('Time (ms)');  ylabel('Current without the 100 kHz ripple (A)');  xlim([min(t(k)) max(t(k))]*1e3);
case 9
    names = {'3000 to 1500 W', '1500 to 3000 W', '3000 to 300 W'};
    tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact');
    for j = 1:3
        nexttile;  o = s.out_step{j};
        plot(o.log_vo.Time*1e3, o.log_vo.Data, 'Color', blue, 'LineWidth', 1.4);  hold on
        plot(o.log_eq.Time*1e3, o.log_eq.Data, '--', 'Color', red, 'LineWidth', 1.4);  grid on;
        yline(450, ':', '450 V rating', 'LineWidth', 1.2);  ylim([340 500]);  ylabel(names{j});
        if j == 1, legend('Simscape', 'Equations', 'Location', 'southeast', 'Orientation', 'horizontal'); end
    end
    xlabel(tl, 'Time after the load change (ms)');  ylabel(tl, 'V_{bus} (V)');
case 10
    tl = tiledlayout(f, 2, 1, 'TileSpacing', 'loose');
    nexttile;  o = s.out_step{3};
    plot(o.log_vo.Time*1e3, o.log_vo.Data, 'Color', red, 'LineWidth', 1.4);  hold on
    plot(s.out_ovp.log_vo.Time*1e3, s.out_ovp.log_vo.Data, 'Color', blue, 'LineWidth', 1.4);  grid on;
    yline(450, ':', '450 V rating', 'LineWidth', 1.2);  ylabel('V_{bus} (V)');  xlabel('Time after the load fell to 300 W (ms)');  ylim([370 500]);
    legend('No protection', 'With OVP at 430 V', 'Location', 'northeast');
    nexttile;  i = s.out_late.log_i;  k = i.Time > i.Time(end) - 0.02;
    plot(i.Time(k)*1e3, i.Data(k), 'Color', blue);  grid on;  ylabel('i_L (A)');  xlabel('Time (ms), slow leg 20 \mus late and no pause');
    xlim([min(i.Time(k)) max(i.Time(k))]*1e3);
case 11
    return
end
exportgraphics(f, fullfile(outdir, sprintf('w%d.png', n)), 'Resolution', 150);
close(f);
end

function row(ts, w, name, c)
nexttile;  k = ts.Time >= w(1) & ts.Time <= w(2);
plot(ts.Time(k)*1e3, ts.Data(k), 'Color', c, 'LineWidth', 1.1);  grid on;  ylabel(name);  xlim(w*1e3);
end

function [t, x] = average(ts, Ts)
q = cumtrapz(ts.Time, ts.Data);  [u, k] = unique(ts.Time);
e = 0:Ts:ts.Time(end);  x = diff(interp1(u, q(k), e))/Ts;  t = e(1:end-1) + Ts/2;
end
