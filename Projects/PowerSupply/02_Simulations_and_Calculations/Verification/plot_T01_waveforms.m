function plot_T01_waveforms(out, show)
%PLOT_T01_WAVEFORMS  MATLAB graphs of the seven tests of topic 1, with numbered points.
%   plot_T01_waveforms            opens all graphs, saves them as .svg in Results_and_Reports/T01_figures
%   plot_T01_waveforms(out, 'off')  the same without windows, into the folder out
%   Needs the files of test_T01_AC_Mains_Input: T01_results.json and T01_waves/*.csv.
%   points.json holds time and value of every numbered point; the study guide prints its tables from it.
top = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports');
if nargin < 1 || isempty(out), out = fullfile(top, 'T01_figures'); end
if nargin < 2, show = 'on'; end
if ~isfolder(out), mkdir(out); end
AcIn = values();
r = jsondecode(fileread(fullfile(top, 'T01_results.json')));  wave = @(n) readtable(fullfile(top, 'T01_waves', [n '.csv']));
c = struct('vx', [.70 .15 .12], 'i', [.69 .46 0], 'bus', [.12 .37 .68], 'meas', [0 .52 .66], 'ok', [.15 .48 .24], 'en', [.42 .25 .63], 'ref', [.45 .50 .56], 'k1', [.80 .33 .10]);
F = [];  ax = [];  name = '';  pts = struct('fig', {}, 'no', {}, 't', {}, 'y', {}, 'unit', {}, 'sig', {});  todo = {};

%% A: switch-on at the crest of 265 V
d = wave('A');  ms = d.t*1e3;  tK = r.A.t_K1*1e3;  tP = r.A.t_run*1e3;  k3 = find(d.v_bus > 399 & ms > tP, 1);  t3 = ms(k3);  ev = {0 't0'; tK 't1'; tP 't2'; t3 't3'};
vK = d.i_ac.*(AcIn.R_inr*(d.K1_ON < .5) + AcIn.R_K1*(d.K1_ON > .5));
sheet('A1', 'Start at the crest of 265 V: the complete sequence', [2 4 4 4 4 2]);
tr(1, ms, d.K1_ON, c.k1, 'K1\_ON', '', [-.15 1.25], [0 1]);
tr(2, ms, d.v_bus, c.bus, 'v_{bus}', 'V', [0 450], 0:100:400);
tr(3, ms, vK, c.ref, 'v_{K1}', 'V', [-420 420], [-375 0 375]);
tr(4, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-20 20], -20:10:20);
tr(5, ms, d.v_x, c.vx, 'v_x', 'V', [-440 440], [-375 0 375]);
tr(6, ms, d.PFC_EN, c.en, 'PFC\_EN', '', [-.15 1.25], [0 1]);
[~, k] = max(abs(d.i_ac).*(ms > .2 & ms < 50));  pt(4, ms(k), d.i_ac(k), 'A', 'i_ac', 34, -4);
k = at(ms, tK);  pt(2, ms(k), d.v_bus(k), 'V', 'v_bus', -44, -24);
[~, k] = max(abs(d.i_ac).*(ms > tK - 1 & ms < tP - 1));  pt(4, ms(k), d.i_ac(k), 'A', 'i_ac', 46, 6*sign(d.i_ac(k)));
pt(2, t3, d.v_bus(k3), 'V', 'v_bus', 30, -26);
done([0 450], 0:50:450, 'Time (ms)', ev);

sheet('A2', 'Zoom on the first 60 ms: how the bus capacitor is charged', [6 5]);
tr(1, ms, [abs(AcIn.V_pk_max*cos(2*pi*50*d.t)) d.v_bus], [c.vx; c.bus], 'Voltage', 'V', [0 430], 0:100:400, {'mains voltage without its sign (source, 375 V crest)', 'v_{bus}'});
tr(2, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-20 20], -20:10:20);
[~, k] = max(abs(d.i_ac).*(ms > .2 & ms < 5));  pt(2, ms(k), d.i_ac(k), 'A', 'i_ac', 40, 4);
k1 = k + find(abs(d.i_ac(k+1:end)) < .15, 1);  pt(1, ms(k1), d.v_bus(k1), 'V', 'v_bus', 14, 40);
[~, k] = max(abs(d.i_ac).*(ms > 6 & ms < 15));  pt(2, ms(k), d.i_ac(k), 'A', 'i_ac', 40, -4);
[~, k] = max(abs(d.i_ac).*(ms > 45 & ms < 55));  pt(2, ms(k), d.i_ac(k), 'A', 'i_ac', 34, 16*sign(d.i_ac(k)));
k = at(ms, 60);  k = k - 5;  pt(1, ms(k), d.v_bus(k), 'V', 'v_bus', -70, 26);
done([0 60], 0:5:60, 'Time (ms)', {});

sheet('A3', 'Zoom on t1 to t2: the relay closes, then the PFC starts', [2 2 2 5 5]);
tr(1, ms, d.AC_OK, c.ok, 'AC\_OK', '', [-.2 1.3], [0 1]);  tr(2, ms, d.K1_ON, c.k1, 'K1\_ON', '', [-.2 1.3], [0 1]);  tr(3, ms, d.PFC_EN, c.en, 'PFC\_EN', '', [-.2 1.3], [0 1]);
tr(4, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-20 20], -20:10:20);  tr(5, ms, d.v_bus, c.bus, 'v_{bus}', 'V', [345 385], 350:10:380);
k = find(d.AC_OK > .5, 1);  pt(1, ms(k), 1, '', 'AC_OK', -36, -10);  k = find(d.K1_ON > .5, 1);  pt(2, ms(k), 1, '', 'K1_ON', -36, -10);
[~, k] = max(abs(d.i_ac).*(ms > tK - 1 & ms < tP - 1));  pt(4, ms(k), d.i_ac(k), 'A', 'i_ac', 40, 4);
k = at(ms, tP - .3);  pt(5, ms(k), d.v_bus(k), 'V', 'v_bus', -6, 26);  k = find(d.PFC_EN > .5, 1);  pt(3, ms(k), 1, '', 'PFC_EN', -36, -10);
done([200 260], 200:5:260, 'Time (ms)', {tK 't1'; tP 't2'});

%% B: full load
d = wave('B85');  e = wave('B265');  up = find(d.v_x(1:end-1) < 0 & d.v_x(2:end) >= 0, 1);  if d.t(up) > .961, up = 1; end
z = d.t(up) - d.v_x(up)*(d.t(up+1) - d.t(up))/(d.v_x(up+1) - d.v_x(up));  ms = (d.t - z)*1e3;  in = ms >= 0 & ms <= 20;
sheet('B1', 'One mains cycle at 85 V and full load', [5 2 5 5 5]);
tr(1, ms, d.v_x, c.vx, 'v_x', 'V', [-140 140], [-120 -60 0 60 120]);  tr(2, ms, d.half_wave, c.ok, 'half\_wave', '', [-.2 1.3], [0 1]);
tr(3, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-24 24], -20:10:20);  p = d.v_x.*d.i_ac/1e3;  tr(4, ms, p, c.k1, 'p_{in} = v_x i_{ac}', 'kW', [-.3 2.8], 0:1:2);  yline(ax(4), mean(p(in)), '--', 'average', 'Color', c.ref, 'FontSize', 9, 'LabelHorizontalAlignment', 'left', 'LabelVerticalAlignment', 'bottom');
tr(5, ms, d.v_bus, c.bus, 'v_{bus}', 'V', [394 406], 395:5:405);
q = @(y, a, b) find(y == max(y(ms >= a & ms <= b)) & ms >= a & ms <= b, 1);
k = q(d.v_x, 2, 8);  pt(1, ms(k), d.v_x(k), 'V', 'v_x', -10, -34);  k = q(d.i_ac, 1, 9);  pt(3, ms(k), d.i_ac(k), 'A', 'i_ac', -10, -34);  k = q(p, 1, 9);  pt(4, ms(k), p(k), 'kW', 'p_in', -18, -34);
k = q(d.v_bus, 4, 11);  pt(5, ms(k), d.v_bus(k), 'V', 'v_bus', -18, -34);  k = q(-d.v_bus, 9, 16);  pt(5, ms(k), d.v_bus(k), 'V', 'v_bus', -18, 34);
done([0 20], 0:2:20, 'Time (ms)', {0 't0'; 10 't1'; 19.98 't2'});

us = ms*1e3;  if us(1) > -300, up = find(d.v_x(1:end-1) < 0 & d.v_x(2:end) >= 0 & d.t(1:end-1) > z + .01, 1);  z = d.t(up) - d.v_x(up)*(d.t(up+1) - d.t(up))/(d.v_x(up+1) - d.v_x(up));  us = (d.t - z)*1e6; end
sheet('B2', 'Zoom on the zero crossing at 85 V: why half\_wave comes a little late', [6 2]);
tr(1, us, [d.v_x d.v_ac], [c.vx; c.meas], 'Voltage', 'V', [-15 17], -15:5:15, {'v_x, real voltage', 'v_{ac}, measured by [N5]'});  yline(ax(1), [-5 5], '--', {'-V_{zc}', '+V_{zc}'}, 'Color', c.ref, 'FontSize', 9, 'LabelHorizontalAlignment', 'left');
tr(2, us, d.half_wave, c.ok, 'half\_wave', '', [-.2 1.3], [0 1]);
pt(1, 0, 0, 'V', 'v_x', -60, 34);  k = find(d.v_ac >= AcIn.V_zc & us > -100, 1);  pt(1, us(k), d.v_ac(k), 'V', 'v_ac', 34, -14);  k = find(d.half_wave > .5 & us > -100, 1);  pt(2, us(k), 1, '', 'half_wave', 34, -12);
done([-300 500], -300:100:500, 'Time after the real zero crossing (µs)', {});

up = find(e.v_x(1:end-1) < 0 & e.v_x(2:end) >= 0, 1);  if e.t(up) > .961, up = 1; end
m2 = (e.t - e.t(up))*1e3;  up = find(d.v_x(1:end-1) < 0 & d.v_x(2:end) >= 0, 1);  if d.t(up) > .961, up = 1; end
m1 = (d.t - d.t(up))*1e3;
sheet('B3', 'The same power at 85 V and at 265 V', [8 8]);
tr(1, m1, interp1(m1, d.v_x, m1), c.i, 'v_x', 'V', [-440 440], [-375 -120 0 120 375], {'85 V'});  plot(ax(1), m2, e.v_x, 'Color', c.bus, 'LineWidth', 1.5, 'DisplayName', '265 V');
tr(2, m1, d.i_ac, c.i, 'i_{ac}', 'A', [-24 24], -20:10:20, {'85 V'});  plot(ax(2), m2, e.i_ac, 'Color', c.bus, 'LineWidth', 1.5, 'DisplayName', '265 V');
k = find(e.v_x == max(e.v_x(m2 > 2 & m2 < 8)), 1);  pt(1, m2(k), e.v_x(k), 'V', 'v_x', 80, 8);  k = find(d.v_x == max(d.v_x(m1 > 2 & m1 < 8)), 1);  pt(1, m1(k), d.v_x(k), 'V', 'v_x', -14, -44);
k = find(d.i_ac == max(d.i_ac(m1 > 1 & m1 < 9)), 1);  pt(2, m1(k), d.i_ac(k), 'A', 'i_ac', 80, 8);  k = find(e.i_ac == max(e.i_ac(m2 > 1 & m2 < 9)), 1);  pt(2, m2(k), e.i_ac(k), 'A', 'i_ac', -4, -44);
done([0 20], 0:2:20, 'Time (ms)', {});

%% C: brownout and too high voltage
d = wave('C');  sheet('C1', 'Brownout and too high voltage', [7 2 2 2 5]);
tr(1, d.t, d.V_RMS, c.meas, 'V_{RMS}', 'V', [0 330], [0 75 150 225 275]);  yline(ax(1), [75 82 270 275], '--', 'Color', c.ref);
tr(2, d.t, d.AC_OK, c.ok, 'AC\_OK', '', [-.2 1.3], [0 1]);  tr(3, d.t, d.K1_ON, c.k1, 'K1\_ON', '', [-.2 1.3], [0 1]);  tr(4, d.t, d.PFC_EN, c.en, 'PFC\_EN', '', [-.2 1.3], [0 1]);  tr(5, d.t, d.v_bus, c.bus, 'v_{bus}', 'V', [0 460], [0 100 200 300 400]);
o = {16 26; 36 22; -8 28; 40 -40; 34 14};  for k = 1:5, pt(1, r.C.t(k), r.C.v(k), 'V', 'V_RMS', o{k,:}); end
done([0 3], 0:.25:3, 'Time (s)', {});

%% D: mains missing for 40 ms
d = wave('D');  ms = (d.t - .7)*1e3;  sheet('D1', 'Mains missing for 40 ms at 230 V and full load', [5 4 5 2 2 2]);
tr(1, ms, d.v_x, c.vx, 'v_x', 'V', [-380 380], [-325 0 325]);  tr(2, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-11 11], [-8 0 8]);  tr(3, ms, d.v_bus, c.bus, 'v_{bus}', 'V', [330 425], [350 375 400]);  yline(ax(3), 350, '--', 'the load stops at 350 V', 'Color', c.ref, 'FontSize', 9, 'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'bottom');
tr(4, ms, d.AC_OK, c.ok, 'AC\_OK', '', [-.2 1.3], [0 1]);  tr(5, ms, d.K1_ON, c.k1, 'K1\_ON', '', [-.2 1.3], [0 1]);  tr(6, ms, d.PFC_EN, c.en, 'PFC\_EN', '', [-.2 1.3], [0 1]);
k = find(d.AC_OK > .5 & ms > 60, 1);  pt(4, ms(k), 1, '', 'AC_OK', -36, -10);  k = find(d.K1_ON > .5 & ms > 60, 1);  pt(5, ms(k), 1, '', 'K1_ON', -36, -10);  k = find(d.PFC_EN > .5 & ms > 60, 1);  pt(6, ms(k), 1, '', 'PFC_EN', -36, -10);
k = find(d.v_bus > 400 & ms > 100, 1);  pt(3, ms(k), d.v_bus(k), 'V', 'v_bus', -8, -48);
done([-20 440], 0:50:400, 'Time after the loss of the mains (ms)', {0 'lost'; 40 'back'});
sheet('D2', 'Zoom: who is faster, the alarm or the bus capacitor?', [5 5 2]);
tr(1, ms, d.v_x, c.vx, 'v_x', 'V', [-380 380], [-325 0 325]);  tr(2, ms, d.v_bus, c.bus, 'v_{bus}', 'V', [340 415], [350 375 400]);  yline(ax(2), 350, '--', 'Color', c.ref);  tr(3, ms, d.AC_OK, c.ok, 'AC\_OK', '', [-.2 1.3], [0 1]);
pt(3, r.D.t_seen_ms, 0, '', 'AC_OK', 34, 16);  pt(2, r.D.t_seen_ms, interp1(ms, d.v_bus, r.D.t_seen_ms), 'V', 'v_bus', 44, 10);  pt(2, r.D.t350_ms, 350, 'V', 'v_bus', 44, 12);
done([-10 30], -10:5:30, 'Time after the loss of the mains (ms)', {0 'mains lost'});

%% E: plug pulled
d = wave('E');  t = d.t - .02;  s0 = sign(interp1(t, d.v_x, .2));  v0 = abs(interp1(t, d.v_x, .001));  hand = v0*exp(-t/AcIn.tau_x);  hand(t < 0) = NaN;
sheet('E1', 'Plug pulled at the crest of 265 V: R\_DIS empties the X capacitors', 8);
tr(1, t, [s0*d.v_x hand], [c.vx; c.ref], 'v_x', 'V', [-400 420], [-375 -200 0 60 200 375], {'v_x from the model', 'hand calculation'});  set(findobj(ax(1), 'DisplayName', 'hand calculation'), 'LineStyle', '--');  plot(ax(1), [-1 3], [60 60], ':', 'Color', c.ok, 'LineWidth', 1.6, 'DisplayName', '60 V, safe to touch');
pt(1, .001, v0, 'V', 'v_x', 44, 4);  k = at(t, AcIn.tau_x);  pt(1, t(k), abs(d.v_x(k)), 'V', 'v_x', 44, 14);  pt(1, r.E.t60, 60, 'V', 'v_x', 34, 26);  pt(1, 2, r.E.v2, 'V', 'v_x', 0, 30);
done([-.02 2.2], 0:.2:2.2, 'Time after the plug is pulled (s)', {});

%% F: surge
d = wave('F');  e = wave('F0');  us = d.t*1e6 - 100;  sheet('F1', 'Surge of 1 kV on the crest of 265 V', [6 5 5]);
tr(1, us, [e.v_x d.v_x], [c.ref; c.vx], 'v_x', 'V', [250 1380], [400 700 1000 1300], {'without RV1', 'with RV1'});  plot(ax(1), [-20 300], AcIn.V_mov*[1 1], ':', 'Color', c.ok, 'LineWidth', 1.6, 'DisplayName', 'clamping voltage 700 V');
tr(2, us, d.i_mov, c.i, 'i_{RV1}', 'A', [-20 340], 0:100:300);  tr(3, us, d.v_rect, c.bus, 'v_{rect}', 'V', [340 450], [350 375 400 425]);
[a, k] = max(e.v_x);  pt(1, us(k), a, 'V', 'v_x', 44, 4);  [a, k] = max(d.v_x);  pt(1, us(k), a, 'V', 'v_x', 60, 22);  [a, k] = max(d.i_mov.*(us > 0));  pt(2, us(k), a, 'A', 'i_mov', 44, 4);  [a, k] = max(d.v_rect);  pt(3, us(k), a, 'V', 'v_rect', 30, 18);
done([-10 240], 0:20:240, 'Time after the start of the surge (µs)', {});

f = fopen(fullfile(out, 'points.json'), 'w');  fwrite(f, unicode2native(jsonencode(pts), 'UTF-8'));  fclose(f);  fprintf('%d points on the graphs, saved in %s\n', numel(pts), out);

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
        ylabel(ax(i), lab, 'FontSize', 11, 'Rotation', 90);  ylim(ax(i), lim);  yticks(ax(i), ticks);  set(ax(i), 'FontSize', 10, 'GridAlpha', .18, 'UserData', nargin > 8);
        if numel(ticks) == 2, ylabel(ax(i), lab, 'Rotation', 0, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle'); end
    end

    function pt(i, t, y, unit, sig, dx, dy)                 % numbered point; dx, dy: place of the number in pixels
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
        drawnow;  exportgraphics(F, fullfile(out, [name '.svg']), 'ContentType', 'vector');  exportgraphics(F, fullfile(tempdir, ['T01_' name '.png']), 'Resolution', 80);
        if strcmp(show, 'off'), close(F); end
    end
end

function A = values(),  init_AC_Mains_Input;  A = AcIn;  end
