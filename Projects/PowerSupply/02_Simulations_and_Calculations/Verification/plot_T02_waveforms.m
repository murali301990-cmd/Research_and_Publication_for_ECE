function plot_T02_waveforms(out, show)
%PLOT_T02_WAVEFORMS  MATLAB graphs of the tests of topic 2, with numbered points.
%   plot_T02_waveforms            opens all graphs, saves them as .svg in Results_and_Reports/T02_figures
%   plot_T02_waveforms(out, 'off')  the same without windows, into the folder out
%   Needs the files of test_T02_AC_DC_Front_End: T02_results.json and T02_waves/*.csv.
%   points.json holds time and value of every numbered point; the study guide prints its tables from it.
top = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports');
if nargin < 1 || isempty(out), out = fullfile(top, 'T02_figures'); end
if nargin < 2, show = 'on'; end
if ~isfolder(out), mkdir(out); end
Fe = values();
r = jsondecode(fileread(fullfile(top, 'T02_results.json')));  wave = @(n) readtable(fullfile(top, 'T02_waves', [n '.csv']));
c = struct('vx', [.70 .15 .12], 'i', [.69 .46 0], 'bus', [.12 .37 .68], 'meas', [0 .52 .66], 'ok', [.15 .48 .24], 'en', [.42 .25 .63], 'ref', [.45 .50 .56], 'k1', [.80 .33 .10]);
F = [];  ax = [];  name = '';  pts = struct('fig', {}, 'no', {}, 't', {}, 'y', {}, 'unit', {}, 'sig', {});  todo = {};
avg = {'Color', c.ref, 'FontSize', 9, 'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'bottom'};

%% A: three rectifiers with the same resistor
d = wave('A');  ms = d.t*1e3;  n = {'mode 1, half wave', 'mode 2, centre tap', 'mode 3, bridge'};
sheet('A1', 'The same mains, the same 100 ohm, three rectifiers', [5 5 5 5]);
tr(1, ms, d.v_in, c.vx, 'v_{in}', 'V', [-400 400], [-325 0 325]);
for m = 1:3, tr(m + 1, ms, d.(sprintf('v_rect_%d', m)), c.bus, 'v_{rect}', 'V', [-40 420], 0:100:300, n(m));  yline(ax(m + 1), r.A(m).avg, '--', 'average', avg{:}); end
k = top_of(d.v_in, ms, 2, 8);  pt(1, ms(k), d.v_in(k), 'V', 'v_in', 60, 4);
for m = 1:3, y = d.(sprintf('v_rect_%d', m));  k = top_of(y, ms, 2, 8);  pt(m + 1, ms(k), y(k), 'V', 'v_rect', 60, 4); end
k = at(ms, 15);  pt(2, 15, d.v_rect_1(k), 'V', 'v_rect', 26, 26);
done([0 40], 0:5:40, 'Time (ms)', {0 't0'; 10 't1'; 20 't2'});

sheet('A2', 'What the mains must deliver: the input current of each rectifier', [5 5 5]);
for m = 1:3, tr(m, ms, d.(sprintf('i_in_%d', m)), c.i, 'i_{in}', 'A', [-4.6 4.6], [-3 0 3], n(m)); end
y = d.i_in_1;  k = top_of(y, ms, 2, 8);  pt(1, ms(k), y(k), 'A', 'i_in', 60, 4);  k = at(ms, 15);  pt(1, 15, y(k), 'A', 'i_in', 26, -26);  y = d.i_in_2;  k = top_of(-y, ms, 12, 18);  pt(2, ms(k), y(k), 'A', 'i_in', 60, -4);  y = d.i_in_3;  k = top_of(y, ms, 2, 8);  pt(3, ms(k), y(k), 'A', 'i_in', 60, 4);
done([0 40], 0:5:40, 'Time (ms)', {});

%% B: the bridge at full load
d = wave('B85');  ms = rise(d);
sheet('B1', 'One mains cycle of the diode bridge at 85 V and full load', [5 5 4 5 5]);
tr(1, ms, d.v_in, c.vx, 'v_{in}', 'V', [-145 145], [-120 0 120]);  tr(2, ms, d.i_in, c.i, 'i_{in}', 'A', [-26 26], -20:10:20);  tr(3, ms, d.i_D1, c.k1, 'i_{D1}', 'A', [-3 25], 0:10:20);
tr(4, ms, d.v_D1, c.en, 'v_{D1}', 'V', [-145 40], [-120 -60 0]);  tr(5, ms, d.v_rect, c.bus, 'v_{rect}', 'V', [-10 150], 0:40:120);
k = top_of(d.i_in, ms, 1, 9);  pt(2, ms(k), d.i_in(k), 'A', 'i_in', 60, 4);  k = top_of(d.i_D1, ms, 1, 9);  pt(3, ms(k), d.i_D1(k), 'A', 'i_D1', 60, 4);  k = at(ms, 5);  pt(4, 5, d.v_D1(k), 'V', 'v_D1', 40, -26);
k = top_of(-d.v_D1, ms, 11, 19);  pt(4, ms(k), d.v_D1(k), 'V', 'v_D1', 60, -2);  k = top_of(d.v_rect, ms, 11, 19);  pt(5, ms(k), d.v_rect(k), 'V', 'v_rect', 60, 0);  k = top_of(-d.v_rect, ms, 8, 12);  pt(5, ms(k), d.v_rect(k), 'V', 'v_rect', 34, 34);
done([0 20], 0:2:20, 'Time (ms)', {0 't0'; 10 't1'; 19.98 't2'});

p = d.v_in.*d.i_in - d.v_rect.*d.i_rect;  one = (ms >= 0 & ms <= 20);  v2 = abs(d.v_in) - d.v_rect;  v2(abs(d.i_in) < .3) = NaN;
sheet('B2', 'The price of the bridge: two diode drops and their heat', [5 6]);
tr(1, ms, v2, c.en, '|v_{in}| - v_{rect}', 'V', [0 2.6], 0:.5:2.5);  tr(2, ms, p, c.vx, 'p_{bridge}', 'W', [0 46], 0:10:40);  yline(ax(2), mean(p(one)), '--', 'average', avg{:});
k = at(ms, 5);  pt(1, 5, v2(k), 'V', 'v_in_minus_v_rect', 60, 14);  k = top_of(p, ms, 1, 9);  pt(2, ms(k), p(k), 'W', 'p_bridge', 60, 0);  pt(2, 9.4, mean(p(one)), 'W', 'p_average', 24, -26);
done([0 20], 0:2:20, 'Time (ms)', {});

%% C: capacitor instead of a PFC
d = wave('C_stiff');  ms = rise(d);  iD = d.i_D1;
sheet('C1', '820 µF behind the bridge, 1042 W, 230 V, mains without impedance', [7 6]);
tr(1, ms, [abs(d.v_in) d.v_rect], [c.vx; c.bus], 'Voltage', 'V', [0 380], 0:100:300, {'|v_{in}|', 'v_{rect}'});  tr(2, ms, iD, c.k1, 'i_{D1}', 'A', [-3 48], 0:10:40);
a = find(iD > .5 & ms > 1 & ms < 8, 1);  b = find(iD < .5 & ms > ms(a) + .5, 1);  pt(1, ms(a), d.v_rect(a), 'V', 'v_rect', 60, -70);  k = top_of(iD, ms, 1, 9);  pt(2, ms(k), iD(k), 'A', 'i_D1', 60, 0);  pt(2, ms(b), iD(b), 'A', 'i_D1', 40, 28);  k = top_of(d.v_rect, ms, 3, 8);  pt(1, ms(k), d.v_rect(k), 'V', 'v_rect', 70, -20);
done([0 20], 0:2:20, 'Time (ms)', {});

d = wave('C_real');  ms = rise(d);  e = wave('D');  m2 = rise(e);
sheet('C2', 'The same 1042 W from a real mains of 230 V: capacitor or PFC', [6 6 6]);
tr(1, ms, d.v_in, c.vx, 'v_{in}', 'V', [-400 400], [-325 0 325]);  tr(2, ms, d.i_in, c.k1, 'i_{in}', 'A', [-28 28], -20:10:20, {'bridge with 820 µF'});  tr(3, m2, e.i_in, c.bus, 'i_{in}', 'A', [-28 28], -20:10:20, {'bridge with PFC'});
k = top_of(d.v_in, ms, 1, 9);  pt(1, ms(k), d.v_in(k), 'V', 'v_in', 70, 8);  k = top_of(d.i_in, ms, 1, 9);  pt(2, ms(k), d.i_in(k), 'A', 'i_in', 60, 0);  k = top_of(e.i_in, m2, 1, 9);  pt(3, m2(k), e.i_in(k), 'A', 'i_in', 60, -20);
done([0 20], 0:2:20, 'Time (ms)', {});

%% D: harmonics against the limits
n = 1:19;  sheet('D1', 'Harmonics of the input current against the limits of IEC 61000-3-2, class A', 14);  a = ax(1);  lg = @(x) log10(max(x, 1.01e-3));
bar(a, n - .19, lg(r.C.h(n)), .36, 'FaceColor', c.k1, 'EdgeColor', 'none', 'BaseValue', -3, 'DisplayName', 'bridge with 820 µF');  hold(a, 'on');  bar(a, n + .19, lg(r.D.h_pfc(n)), .36, 'FaceColor', c.bus, 'EdgeColor', 'none', 'BaseValue', -3, 'DisplayName', 'bridge with PFC');
for k = 2:19, h = plot(a, k + [-.45 .45], lg(Fe.IEC(k - 1))*[1 1], 'Color', [.11 .14 .19], 'LineWidth', 2.4, 'DisplayName', 'limit');  if k > 2, h.HandleVisibility = 'off'; h.DisplayName = ''; end, end
ylim(a, [-3 1.3]);  yticks(a, -3:1);  yticklabels(a, {'0.001', '0.01', '0.1', '1', '10'});  ylabel(a, 'Current (A RMS), logarithmic', 'FontSize', 11);  a.UserData = false;  h = [findobj(a, 'Type', 'bar'); findobj(a, 'DisplayName', 'limit')];  legend(a, h([2 1 3]), 'Location', 'northoutside', 'Orientation', 'horizontal', 'FontSize', 10, 'Box', 'off');
for q = {3, r.C.h(3), -.19, 20, -34, 'I3'; 5, r.C.h(5), -.19, 24, -40, 'I5'; 3, r.D.h_pfc(3), .19, 22, -52, 'I3'}', pt(1, q{1} + q{3}, lg(q{2}), '', q{6}, q{4}, -q{5});  pts(end).t = q{1};  pts(end).y = q{2};  pts(end).unit = 'A'; end
done([.4 19.6], n, 'Number of the harmonic (1 = 50 Hz)', {});

%% E: thyristor bridge
d = wave('E');  ms = d.t*1e3;
sheet('E1', 'Thyristor bridge at 230 V with 100 ohm: three firing angles', [4 4 4 4 2 2]);
tr(1, ms, d.v_in, c.vx, 'v_{in}', 'V', [-400 400], [-325 0 325]);  ang = {'60' 'α = 60°'; '90' 'α = 90°'; '120' 'α = 120°'};
for m = 1:3, tr(m + 1, ms, d.(['v_' ang{m,1}]), c.bus, 'v_{rect}', 'V', [-40 420], 0:100:300, ang(m,2)); end
tr(5, ms, d.g_90 > 1, c.ok, 'gate Q11', '', [-.2 1.3], [0 1]);  tr(6, ms, d.h_90 > 1, c.k1, 'gate Q12', '', [-.2 1.3], [0 1]);
for m = 1:3, y = d.(['v_' ang{m,1}]);  k = find(y > 40, 1);  [~, j] = max(y(k:min(k + 12, end)));  k = k + j - 1;  pt(m + 1, ms(k), y(k), 'V', 'v_rect', 50 + 60*(m == 1), -2); end
k = find(d.g_90 > 5, 1);  pt(5, ms(k), 1, '', 'g_Q11', -30, -8);  k = find(d.h_90 > 5 & ms > 11, 1);  pt(6, ms(k), 1, '', 'g_Q12', -30, -8);
done([0 20], 0:2:20, 'Time (ms)', {});

x = (0:180)';  sheet('E2', 'Average output voltage against the firing angle, 230 V, resistor load', 13);
tr(1, x, Fe.V_m/pi*(1 + cosd(x)), c.ref, 'Average of v_{rect}', 'V', [0 230], 0:50:200, {'by hand: V_m / π · (1 + cos α)'});  plot(ax(1), r.E.a, r.E.avg, 's', 'MarkerSize', 8, 'MarkerFaceColor', c.vx, 'MarkerEdgeColor', 'w', 'DisplayName', 'model');  title(ax(1), '');  ax(1).UserData = false;  h = [findobj(ax(1), 'LineStyle', '-', 'Type', 'line'); findobj(ax(1), 'DisplayName', 'model')];  legend(ax(1), h([1 end]), {'by hand: V_m / π · (1 + cos α)', 'model'}, 'Location', 'northoutside', 'Orientation', 'horizontal', 'FontSize', 10, 'Box', 'off');
for k = [1 4 6], pt(1, r.E.a(k), r.E.avg(k), 'V', 'average', 40, 10); end
done([-4 184], 0:30:180, 'Firing angle α (degrees)', {});

d = wave('S');  ms = d.t*1e3;  sheet('E3', 'Soft start of the 400 V bus with the thyristors, 265 V, no load', [4 6 6]);
tr(1, ms, d.alpha, c.en, 'α', 'deg', [60 200], [80 130 180]);  tr(2, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-20 20], -20:10:20);  tr(3, ms, d.v_bus, c.bus, 'v_{bus}', 'V', [-20 430], 0:100:400);
k = at(ms, 60);  pt(1, 60, d.alpha(k), 'deg', 'alpha', 40, -18);  [~, k] = max(abs(d.i_ac).*(ms > 60));  pt(2, ms(k), d.i_ac(k), 'A', 'i_ac', 56, -10*sign(d.i_ac(k)));  k = at(ms, 460);  pt(3, 460, d.v_bus(k), 'V', 'v_bus', 34, 28);  k = at(ms, 940);  pt(3, 940, d.v_bus(k), 'V', 'v_bus', -70, -30);
done([0 950], 0:100:900, 'Time (ms)', {60 'ramp starts'; 860 'ramp ends'});

d = wave('S2');  ms = d.t*1e3;  sheet('E4', 'Zoom on two half cycles of the soft start', [7 6 2 2]);
tr(1, ms, [abs(d.v_in) d.v_bus], [c.vx; c.bus], 'Voltage', 'V', [0 420], 0:100:400, {'|v_{in}|', 'v_{bus}'});  tr(2, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-16 16], -10:10:10);  tr(3, ms, d.g_Q11 > 1, c.ok, 'gate Q11', '', [-.2 1.3], [0 1]);  tr(4, ms, d.g_Q12 > 1, c.k1, 'gate Q12', '', [-.2 1.3], [0 1]);
k = find((d.g_Q11 > 5 | d.g_Q12 > 5) & ms > 402, 1);  pt(1, ms(k), d.v_bus(k), 'V', 'v_bus', -80, 22);  [~, j] = max(abs(d.i_ac).*(ms > 402 & ms < 410));  pt(2, ms(j), d.i_ac(j), 'A', 'i_ac', 50, -4*sign(d.i_ac(j)));  k = at(ms, 414);  pt(1, 414, d.v_bus(k), 'V', 'v_bus', 20, 34);
done([400 420], 400:2:420, 'Time (ms)', {});

%% F: active bridge
d = wave('F');  ms = rise(d);
sheet('F1', 'One mains cycle of the active bridge at 85 V and full load', [5 2 2 5 5]);
tr(1, ms, d.v_in, c.vx, 'v_{in}', 'V', [-145 145], [-120 0 120]);  tr(2, ms, d.g_Q21 > 1, c.ok, 'gates Q21, Q24', '', [-.2 1.3], [0 1]);  tr(3, ms, d.g_Q22 > 1, c.k1, 'gates Q22, Q23', '', [-.2 1.3], [0 1]);
tr(4, ms, d.i_in, c.i, 'i_{in}', 'A', [-26 26], -20:10:20);  tr(5, ms, d.v_Q21, c.en, 'v_{SD}, Q21', 'V', [-145 40], [-120 -60 0]);
k = find(d.g_Q21 > 5 & ms > 0, 1);  pt(2, ms(k), 1, '', 'g_Q21', 30, -6);  k = find(d.g_Q21 < 5 & ms > 5, 1);  pt(2, ms(k), 0, '', 'g_Q21', 26, 0);  k = top_of(d.i_in, ms, 1, 9);  pt(4, ms(k), d.i_in(k), 'A', 'i_in', 60, 4);  k = at(ms, 5);  pt(5, 5, d.v_Q21(k), 'V', 'v_SD', 40, -26);  k = top_of(-d.v_Q21, ms, 11, 19);  pt(5, ms(k), d.v_Q21(k), 'V', 'v_SD', 60, -2);
done([0 20], 0:2:20, 'Time (ms)', {});

vq = d.v_Q21;  vq(vq < -.4) = NaN;  sheet('F2', 'Zoom: Q21 when the mains crosses zero, body diode and channel', [5 2 6]);
tr(1, ms, d.v_in, c.vx, 'v_{in}', 'V', [-10 90], [0 20 40 60 80]);  yline(ax(1), [15 20], '--', 'Color', c.ref);  tr(2, ms, d.g_Q21 > 1, c.ok, 'gate Q21', '', [-.2 1.3], [0 1]);  tr(3, ms, vq, c.en, 'v_{SD}, Q21', 'V', [-.1 1.15], 0:.2:1);
g = find(d.g_Q21 > 5 & ms > 0, 1);  pt(1, ms(g), d.v_in(g), 'V', 'v_in', 60, 0);  k = g - 3;  pt(3, ms(k), vq(k), 'V', 'v_SD', -70, -8);  k = g + 6;  pt(3, ms(k), vq(k), 'V', 'v_SD', 50, 24);
done([0 2.4], 0:.2:2.4, 'Time after the zero crossing (ms)', {});

%% G: complete start
d = wave('G');  ms = d.t*1e3;  sheet('G1', 'Complete start at the crest of 265 V: topic 1, bridge and PFC together', [5 5 5 2 2]);
tr(1, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-22 22], -20:10:20);  tr(2, ms, d.v_rect, c.vx, 'v_{rect}', 'V', [-20 440], 0:100:400);  tr(3, ms, d.v_bus, c.bus, 'v_{bus}', 'V', [-20 440], 0:100:400);  tr(4, ms, d.K1_ON, c.k1, 'K1\_ON', '', [-.2 1.3], [0 1]);  tr(5, ms, d.PFC_EN, c.en, 'PFC\_EN', '', [-.2 1.3], [0 1]);
[~, k] = max(abs(d.i_ac).*(ms > .2 & ms < 50));  pt(1, ms(k), d.i_ac(k), 'A', 'i_ac', 50, -2);  k = at(ms, 100);  j = top_of(-d.v_rect, ms, 95, 115);  pt(2, ms(j), d.v_rect(j), 'V', 'v_rect', 30, 24);  k = find(d.K1_ON > .5, 1);  pt(4, ms(k), 1, '', 'K1_ON', -30, -6);  k = find(d.PFC_EN > .5, 1);  pt(5, ms(k), 1, '', 'PFC_EN', -30, -6);  k = at(ms, 440);  pt(3, 440, d.v_bus(k), 'V', 'v_bus', -80, -36);
done([0 450], 0:50:450, 'Time (ms)', {});

f = fopen(fullfile(out, 'points.json'), 'w');  fwrite(f, unicode2native(jsonencode(pts), 'UTF-8'));  fclose(f);  fprintf('%d points on the graphs, saved in %s\n', numel(pts), out);

    function k = top_of(y, t, a, b),  k = find(t >= a & t <= b);  [~, j_] = max(y(k));  k = k(j_);  end

    function ms_ = rise(w)                                          % time in ms, 0 = first rising zero crossing of the mains voltage
        u = find(w.v_in(1:end-1) < 0 & w.v_in(2:end) >= 0, 1);  if w.t(u) > w.t(1) + .0201, u = 1; end
        ms_ = (w.t - w.t(u) + w.v_in(u)*(w.t(u+1) - w.t(u))/(w.v_in(u+1) - w.v_in(u)))*1e3;
    end

    function k = at(t, x),  [~, k] = min(abs(t - x));  end

    function sheet(n, ttl, h)                                      % one figure with panels of relative height h
        name = n;  todo = {};  ax = gobjects(1, numel(h));
        F = figure('Name', n, 'Color', 'w', 'Visible', show, 'Units', 'pixels', 'Position', [60 40 860 90 + 26*sum(h) + 10*numel(h) + 70*(sum(h) < 15)]);
        try F.Theme = 'light'; catch, end
        T = tiledlayout(F, sum(h), 1, 'TileSpacing', 'compact', 'Padding', 'compact');  title(T, ttl, 'FontWeight', 'bold', 'FontSize', 13);
        for i = 1:numel(h), ax(i) = nexttile(T, [h(i) 1]);  hold(ax(i), 'on');  grid(ax(i), 'on');  box(ax(i), 'on'); end
    end

    function tr(i, t, y, col, lab, unit, lim, ticks, names)        % one panel
        if numel(ticks) == 2, y = double(y > .5); end                % logic: clean edges
        for j = 1:size(y, 2)
            q = {};  if nargin > 8, q = {'DisplayName', names{j}}; end
            plot(ax(i), t, y(:, j), 'Color', col(j, :), 'LineWidth', 1.5, q{:});
        end
        if ~isempty(unit), lab = [lab ' (' unit ')']; end
        ylabel(ax(i), lab, 'FontSize', 11, 'Rotation', 90);  ylim(ax(i), lim);  yticks(ax(i), ticks);  set(ax(i), 'FontSize', 10, 'GridAlpha', .18, 'UserData', nargin > 8 && numel(names) > 1);
        if nargin > 8 && isscalar(names), title(ax(i), names{1}, 'FontSize', 10, 'FontWeight', 'normal');  ax(i).TitleHorizontalAlignment = 'left'; end
        if numel(ticks) == 2, ylabel(ax(i), lab, 'Rotation', 0, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle'); end
    end

    function pt(i, t, y, unit, sig, dx, dy)                 % numbered point; dx, dy: place of the number in pixels
        if abs(y) < 2e-3, y = 0; end
        no = sum(strcmp({pts.fig}, name)) + 1;  pts(end+1) = struct('fig', name, 'no', no, 't', t, 'y', y, 'unit', unit, 'sig', sig);
        todo(end+1, :) = {i, t, y, dx, dy, no, unit};
    end

    function done(xl, xt, lab, events)
        for i = 1:numel(ax)
            xlim(ax(i), xl);  xticks(ax(i), xt);  if i < numel(ax), xticklabels(ax(i), {}); end
            for j = 1:size(events, 1)
                h = xline(ax(i), events{j,1}, '--', 'Color', [.25 .32 .40], 'LineWidth', 1);
                if i == 1 && h.Value >= xl(1), text(ax(1), events{j,1}, ax(1).YLim(2), events{j,2}, 'FontWeight', 'bold', 'FontSize', 10.5, 'Color', [.25 .32 .40], 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom'); end
            end
            if ax(i).UserData, h = findobj(ax(i), 'Type', 'line');  h = flipud(h(~cellfun(@isempty, get(h, {'DisplayName'}))));  legend(ax(i), h, 'Location', 'northoutside', 'Orientation', 'horizontal', 'FontSize', 10, 'Box', 'off'); end
        end
        linkaxes(ax, 'x');  xlabel(ax(end), lab, 'FontSize', 11);  drawnow;
        for q = todo'
            [i, t, y, dx, dy, no, unit] = q{:};  a = ax(i);  s = getpixelposition(a);  X = t + dx/s(3)*diff(a.XLim);  Y = y + dy/s(4)*diff(a.YLim);
            plot(a, [t X], [y Y], '-', 'Color', [.25 .32 .40], 'LineWidth', .8, 'HandleVisibility', 'off');  plot(a, t, y, 'o', 'MarkerSize', 5, 'MarkerFaceColor', [.11 .14 .19], 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
            txt = '';  if ~isempty(unit), w = '%.3g';  if abs(y) >= 1000, w = '%.0f'; elseif strcmp(name(1), 'B') && y > 300, w = '%.1f'; end, txt = sprintf([w ' %s'], y, unit); end
            plot(a, X, Y, 'o', 'MarkerSize', 14, 'MarkerFaceColor', [.11 .14 .19], 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
            text(a, X, Y, sprintf('%d', no), 'Color', 'w', 'FontWeight', 'bold', 'FontSize', 9, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');
            if ~isempty(txt), text(a, X + 12/s(3)*diff(a.XLim), Y, txt, 'FontSize', 10, 'FontWeight', 'bold', 'Color', [.11 .14 .19], 'BackgroundColor', 'w', 'Margin', .5, 'VerticalAlignment', 'middle', 'Interpreter', 'none'); end
        end
        drawnow;  exportgraphics(F, fullfile(out, [name '.svg']), 'ContentType', 'vector');  exportgraphics(F, fullfile(tempdir, ['T02_' name '.png']), 'Resolution', 80);
        if strcmp(show, 'off'), close(F); end
    end
end

function A = values(),  init_AC_DC_Front_End;  A = Fe;  end
