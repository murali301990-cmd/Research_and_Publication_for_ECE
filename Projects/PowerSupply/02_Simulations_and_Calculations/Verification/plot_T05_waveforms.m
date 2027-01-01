function plot_T05_waveforms(out, show)
%PLOT_T05_WAVEFORMS  MATLAB graphs of the tests of topic 5, with numbered points.
%   plot_T05_waveforms            opens all graphs, saves them as .svg in Results_and_Reports/T05_figures
%   plot_T05_waveforms(out, 'off')  the same without windows, into the folder out
%   Needs the files of test_T05_Isolated_SMPS: T05_results.json and T05_waves/*.csv.
%   points.json holds time and value of every numbered point; the study guide prints its tables from it.
top = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports');
if nargin < 1 || isempty(out), out = fullfile(top, 'T05_figures'); end
if nargin < 2, show = 'on'; end
if ~isfolder(out), mkdir(out); end
[Iso, Tc] = values();
r = jsondecode(fileread(fullfile(top, 'T05_results.json')));  wave = @(n) readtable(fullfile(top, 'T05_waves', [n '.csv']));
c = struct('vx', [.70 .15 .12], 'i', [.69 .46 0], 'bus', [.12 .37 .68], 'meas', [0 .52 .66], 'ok', [.15 .48 .24], 'en', [.42 .25 .63], 'ref', [.45 .50 .56], 'k1', [.80 .33 .10]);
F = [];  ax = [];  name = '';  logx = false;  pts = struct('fig', {}, 'no', {}, 't', {}, 'y', {}, 'unit', {}, 'sig', {});  todo = {};
avg = {'Color', c.ref, 'FontSize', 9, 'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'bottom'};  L = [-.2 1.3];
up = @(y, n) find(y(1:end-1) < max(y)/2 & y(2:end) >= max(y)/2, n) + 1;  first = @(k) k(1);              % rising edges of a gate signal

%% A: LLC converter
d = wave('A');  us = (d.t - d.t(first(up(d.g_L1, 1))))*1e6;  Th = 0.5e6/r.A.f;
sheet('A1', 'LLC converter, 400 V and full load: two cycles', [5 5 7 5 7]);
logic(1, us, {'Q\_L1', 'Q\_L2'}, [d.g_L1 d.g_L2]);  tr(2, us, d.v_HB, c.bus, 'v_{HB}', 'V', [-40 440], 0:200:400);  tr(3, us, [d.i_p d.i_m], [c.i; c.ref], 'Current', 'A', [-12 12], -10:5:10, {'i_p, primary', 'i_m, magnetising'});  tr(4, us, d.v_Cr, c.en, 'v_{CR}', 'V', [70 330], 100:100:300);  tr(5, us, [d.i_sr_A d.i_sr_B], [c.vx; c.ok], 'Current', 'A', [-3 38], 0:10:30, {'i_{SA}', 'i_{SB}'});
k = at(us, 1);  pt(2, us(k), d.v_HB(k), 'V', 'v_HB', 30, -18);  k = top_of(d.i_p, us, 0, Th);  pt(3, us(k), d.i_p(k), 'A', 'i_p', 30, 8);  k = at(us, Th - .25);  pt(3, us(k), d.i_m(k), 'A', 'i_m', 36, 14);  k = top_of(d.v_Cr, us, 0, 2*Th);  pt(4, us(k), d.v_Cr(k), 'V', 'v_CR', 36, 4);  k = top_of(d.i_sr_A, us, 0, Th);  pt(5, us(k), d.i_sr_A(k), 'A', 'i_SA', 30, 4);
done([-.5 12], 0:1:12, 'Time from the moment when Q\_L1 turns on (µs)', {0 't0'});

e = wave('A_350');  g = wave('A_430');  us = (e.t - e.t(1))*1e6;
sheet('A2', 'The same converter at the two ends of its range', [5 7 5 7]);
tr(1, us, e.v_HB, c.bus, 'v_{HB}', 'V', [-40 470], 0:200:400, {'350 V, full load: low frequency'});  tr(2, us, [e.i_p e.i_m], [c.i; c.ref], 'Current', 'A', [-13 13], -10:5:10, {'i_p', 'i_m'});  tr(3, us, g.v_HB, c.bus, 'v_{HB}', 'V', [-40 470], 0:200:400, {'430 V, no load: high frequency'});  tr(4, us, [g.i_p g.i_m], [c.i; c.ref], 'Current', 'A', [-13 13], -10:5:10, {'i_p', 'i_m'});
k = top_of(e.i_p, us, 4, 16);  pt(2, us(k), e.i_p(k), 'A', 'i_p', 30, 4);  k = top_of(g.i_p, us, 4, 16);  pt(4, us(k), g.i_p(k), 'A', 'i_p', 30, 14);
done([0 21], 0:2:20, 'Time (µs)', {});

f = (80:.25:260)'*1e3;  x = f/Iso.f_r;  M = @(Q, kq) 1./(1 + Iso.lam*(1 - 1./x.^2) + kq*Q*max(x - 1./x, 0));  Ms = 1./sqrt((1 + Iso.lam*(1 - 1./x.^2)).^2 + (Iso.Q*(x - 1./x)).^2);
sheet('A3', 'Gain of the LLC converter over the frequency: lines = by hand, circles = model', [12]);
tr(1, f/1e3, [M(Iso.Q, Iso.k_q) M(Iso.Q/2, Iso.k_q) M(0, 0) Ms], [c.vx; c.i; c.ok; c.ref], 'Gain M', '', [.7 1.35], .7:.1:1.3, {'full load', 'half load', 'no load', 'full load, sine waves only'});
fm = [r.A.f r.a.f_350 r.a.f_430]/1e3;  Mm = [Iso.M_nom Iso.M_lo Iso.M_hi];  plot(ax(1), fm, Mm, 'o', 'Color', c.bus, 'MarkerSize', 9, 'LineWidth', 1.8, 'DisplayName', 'model');
pt(1, fm(2), Mm(2), '', 'M', 40, 20);  pt(1, fm(1), Mm(1), '', 'M', 40, 30);  pt(1, fm(3), Mm(3), '', 'M', 30, 30);  pt(1, Iso.f_r/1e3, 1, '', 'M', 50, 60);
done([80 260], 80:20:260, 'Switching frequency (kHz)', {100 'f_{min}'; 250 'f_{max}'});

%% B: flyback
d = wave('B_400');  us = (d.t - d.t(first(up(d.g_QA, 1))))*1e6;
sheet('B1', 'Flyback converter at a bus of 400 V: two cycles', [4 6 6 6 5]);
tr(1, us, d.g_QA, c.ok, 'Q\_A', '', L, [0 1]);  tr(2, us, [d.i_QA d.i_cmd], [c.i; c.ref], 'Current', 'A', [-.15 1.75], 0:.5:1.5, {'i_{QA}', 'i_{cmd}, limit from the control loop'});  tr(3, us, d.v_QA, c.bus, 'v_{QA}', 'V', [-60 660], 0:200:600);  tr(4, us, d.i_DA, c.vx, 'i_{DA}', 'A', [-1 11.5], 0:5:10);  tr(5, us, d.v_12, c.meas, 'v_{12}', 'V', [11.95 12.13], 11.95:.05:12.1);
k = top_of(d.i_QA, us, 0, 5);  pt(2, us(k), d.i_QA(k), 'A', 'i_QA', 40, 4);  k = top_of(d.v_QA, us, 0, 5);  pt(3, us(k), d.v_QA(k), 'V', 'v_QA', 40, 4);  k = at(us, 5);  pt(3, us(k), d.v_QA(k), 'V', 'v_QA', 40, -26);  k = top_of(d.i_DA, us, 0, 5);  pt(4, us(k), d.i_DA(k), 'A', 'i_DA', 40, 4);  k = at(us, 12);  pt(3, us(k), d.v_QA(k), 'V', 'v_QA', -50, -30);
done([-1 20], 0:2:20, 'Time from the clock (µs)', {0 't0'});

e = wave('B_101');  us = (e.t - e.t(first(up(e.g_QA, 1))))*1e6;
sheet('B2', 'The same converter at 101 V: the same current, but four times more on-time', [4 6 6 6]);
tr(1, us, e.g_QA, c.ok, 'Q\_A', '', L, [0 1]);  tr(2, us, e.i_QA, c.i, 'i_{QA}', 'A', [-.15 1.75], 0:.5:1.5);  tr(3, us, e.v_QA, c.bus, 'v_{QA}', 'V', [-30 330], 0:100:300);  tr(4, us, e.i_DA, c.vx, 'i_{DA}', 'A', [-1 11.5], 0:5:10);
k = top_of(e.i_QA, us, 0, 10);  pt(2, us(k), e.i_QA(k), 'A', 'i_QA', 40, 4);  k = top_of(e.v_QA, us, 0, 10);  pt(3, us(k), e.v_QA(k), 'V', 'v_QA', 40, 4);  k = at(us, 13.1);  pt(4, us(k), e.i_DA(k), 'A', 'i_DA', 30, 30);
done([-1 20], 0:2:20, 'Time from the clock (µs)', {0 't0'});

%% C: two-switch forward
d = wave('C');  us = (d.t - d.t(first(up(d.g_F, 1))))*1e6;
sheet('C1', 'Two-switch forward converter, 400 V and full load', [4 5 6 5 5 6]);
tr(1, us, d.g_F, c.ok, 'Q\_F1, Q\_F2', '', L, [0 1]);  tr(2, us, d.v_m, c.bus, 'v_m', 'V', [-500 500], -400:400:400);  tr(3, us, [d.i_p d.i_m], [c.i; c.ref], 'Current', 'A', [-1 11], 0:5:10, {'i_p', 'i_m'});  tr(4, us, 1e3*d.B_tr, c.en, 'B', 'mT', [-40 360], 0:100:300);  tr(5, us, d.i_Lo, c.k1, 'i_{LO}', 'A', [16 26], 18:4:26);  tr(6, us, [d.i_sr_A d.i_sr_B], [c.vx; c.ok], 'Current', 'A', [-3 29], 0:10:20, {'i_{SA}, winding', 'i_{SB}, free-wheeling'});
k = top_of(d.i_p, us, 0, 5);  pt(3, us(k), d.i_p(k), 'A', 'i_p', 30, 2);  k = top_of(d.B_tr, us, 0, 5);  pt(4, us(k), 1e3*d.B_tr(k), 'mT', 'B', 30, 4);  k = at(us, 5);  pt(2, us(k), d.v_m(k), 'V', 'v_m', 30, 16);  k = at(us, 8.9);  pt(2, us(k), d.v_m(k), 'V', 'v_m', 24, 20);  k = top_of(d.i_Lo, us, 0, 5);  pt(5, us(k), d.i_Lo(k), 'A', 'i_LO', 30, 4);
done([-.5 16.5], 0:2:16, 'Time from the moment when both switches turn on (µs)', {0 't0'; 10 't0 + T'});

%% D: full bridge
d = wave('D_full');  us = (d.t - d.t(first(up(d.g_A, 1))))*1e6;
sheet('D1', 'Full bridge, 400 V and full load', [5 5 6 5 5 6]);
logic(1, us, {'Q\_B1, Q\_B4', 'Q\_B2, Q\_B3'}, [d.g_A d.g_B]);  tr(2, us, d.v_m, c.bus, 'v_m', 'V', [-500 500], -400:400:400);  tr(3, us, d.i_p, c.i, 'i_p', 'A', [-5.5 5.5], -4:4:4);  tr(4, us, 1e3*d.B_tr, c.en, 'B', 'mT', [-230 230], -200:100:200);  tr(5, us, d.i_Lo, c.k1, 'i_{LO}', 'A', [17 26], 18:4:26);  tr(6, us, [d.i_sr_A d.i_sr_B], [c.vx; c.ok], 'Current', 'A', [-3 29], 0:10:20, {'i_{SA}', 'i_{SB}'});
k = at(us, 2);  pt(2, us(k), d.v_m(k), 'V', 'v_m', 40, -16);  k = at(us, 4.25);  pt(6, us(k), d.i_sr_A(k), 'A', 'i_SA', 16, 26);  k = top_of(d.B_tr, us, 0, 9);  pt(4, us(k), 1e3*d.B_tr(k), 'mT', 'B', 40, 0);  k = top_of(d.i_Lo, us, 0, 4.5);  pt(5, us(k), d.i_Lo(k), 'A', 'i_LO', 30, 4);
done([-.5 16.5], 0:2:16, 'Time from the moment when Q\_B1 and Q\_B4 turn on (µs)', {0 't0'; 5 't0 + T/2'});

%% E: phase-shifted full bridge
d = wave('E');  us = (d.t - d.t(first(up(d.g_C1, 1))))*1e6;
sheet('E1', 'Phase-shifted full bridge, 400 V and full load', [9 5 6 5 6]);
logic(1, us, {'Q\_C1', 'Q\_C2', 'Q\_D1', 'Q\_D2'}, [d.g_C1 d.g_C2 d.g_D1 d.g_D2]);  tr(2, us, d.v_m, c.bus, 'v_m', 'V', [-480 480], -400:400:400);  tr(3, us, d.i_p, c.i, 'i_p', 'A', [-9 9], -5:5:5);  tr(4, us, d.i_Lo, c.k1, 'i_{LO}', 'A', [17 26], 18:4:26);  tr(5, us, [d.i_sr_A d.i_sr_B], [c.vx; c.ok], 'Current', 'A', [-3 29], 0:10:20, {'i_{SA}', 'i_{SB}'});
k = at(us, .2);  pt(3, us(k), d.i_p(k), 'A', 'i_p', 40, -8);  k = at(us, 1.5);  pt(2, us(k), d.v_m(k), 'V', 'v_m', 20, -18);  k = top_of(d.i_p, us, 2, 5);  pt(3, us(k), d.i_p(k), 'A', 'i_p', 30, 8);  k = at(us, 4.4);  pt(2, us(k), d.v_m(k), 'V', 'v_m', -10, -20);
done([-1.5 16.5], 0:2:16, 'Time from the moment when Q\_C1 turns on (µs)', {0 't0'});

g = wave('E_light');  u2 = (g.t - g.t(first(up(g.g_C1, 1))))*1e6;
sheet('E2', 'Does the first leg reach the bus voltage before Q\_C1 turns on?', [7 7 4]);
tr(1, us, d.v_C, c.bus, 'v_C', 'V', [-40 470], 0:100:400, {'full load, 20.8 A: yes'});  tr(2, u2, g.v_C, c.vx, 'v_C', 'V', [-40 470], 0:100:400, {'light load, 5.2 A: no'});  tr(3, us, d.g_C1, c.ok, 'Q\_C1', '', L, [0 1]);
k = at(us, -.15);  pt(1, us(k), d.v_C(k), 'V', 'v_C', -60, -20);  k = find(g.g_C1 < .01*max(g.g_C1) & u2 < 0, 1, 'last');  pt(2, u2(k), g.v_C(k), 'V', 'v_C', -60, 14);
done([-.6 .4], -.6:.1:.4, 'Time from the moment when Q\_C1 turns on (µs)', {0 't0'; -.288 't1'});

%% F: synchronous rectifier
d = wave('A');  g = wave('F');  k = find(d.i_sr_A(1:end-1) < .05 & d.i_sr_A(2:end) >= .05, 2);  us = (d.t - d.t(k(end)))*1e6;  k = find(g.i_sr_A(1:end-1) < .05 & g.i_sr_A(2:end) >= .05, 2);  u2 = (g.t - g.t(k(end)))*1e6;
sheet('F1', 'One pulse of the rectifier: MOSFET against its body diode', [4 6 8]);
tr(1, us, d.g_SR_A, c.ok, 'Q\_SA', '', L, [0 1]);  tr(2, us, d.i_sr_A, c.i, 'i_{SA}', 'A', [-3 38], 0:10:30);  tr(3, us, 1e3*[d.v_sr_A interp1(u2, g.v_sr_A, us)], [c.ok; c.vx], 'Voltage drop', 'mV', [-120 1000], 0:200:1000, {'MOSFET works', 'only the body diode'});
k = at(us, .035);  pt(3, us(k), 1e3*d.v_sr_A(k), 'mV', 'v_SA', 20, 26);  k = top_of(d.v_sr_A.*(us > .3), us, .3, 3.6);  pt(3, us(k), 1e3*d.v_sr_A(k), 'mV', 'v_SA', 30, 16);  j = at(u2, us(k));  pt(3, u2(j), 1e3*g.v_sr_A(j), 'mV', 'v_SA', 30, -22);  k = find(d.g_SR_A > .5 & us > 0 & us < 1, 1);  pt(1, us(k), 1, '', 'Q_SA', 24, -8);
done([-.3 4.3], 0:.5:4, 'Time from the start of the pulse (µs)', {0 't0'});

%% G: load step, loop gain
d = wave('G_switched');  e = wave('G_averaged');  us = (d.t - r.G.t1)*1e6;  u2 = (e.t - r.g.t1)*1e6;  ye = @(s) interp1(u2, e.(s), us);
sheet('G1', 'Load step from 500 W to 1000 W', [5 9 7]);
tr(1, us, d.i_48, c.i, 'i_{48}', 'A', [8 24], 10:5:20);  tr(2, us, [d.v_48 ye('v_48')], [c.bus; c.vx], 'v_{48}', 'V', [47.3 48.2], 47.4:.2:48.2, {'switched model', 'averaged model'});  tr(3, us, [d.f_sw ye('f_sw')]/1e3, [c.bus; c.vx], 'f_{sw}', 'kHz', [129 139], 130:2:138, {'switched model', 'averaged model'});
[~, k] = min(d.v_48 + (us < 0 | us > 600));  pt(2, us(k), d.v_48(k), 'V', 'v_48', -50, -26);  v = ye('v_48');  [~, k] = min(v + (us < 0 | us > 600));  pt(2, us(k), v(k), 'V', 'v_48', 50, -8);  k = at(us, 1500);  pt(2, us(k), d.v_48(k), 'V', 'v_48', 10, 30);
done([-200 1800], -200:200:1800, 'Time from the load step (µs)', {0 't1'});

f = logspace(2, 4.3, 400)';  q = [1 1 1; 2 1 1; 2 2 1; 2 .5 1];  LL = zeros(numel(f), 4);                 % loop gain by hand: digital isolator; optocoupler with a transfer ratio of 100, 200 and 50 percent
for j = 1:4, LL(:, j) = loop(6, f);  if q(j, 1) == 2, LL(:, j) = LL(:, j)*q(j, 2)./(1 + 1j*f/Iso.f_opto); end, end
col = [c.bus; c.ok; c.vx; c.i];  nm = {'digital isolator', 'optocoupler 100 %', '200 %', '50 %'};
sheet('J1', 'Loop gain of the LLC converter: lines = by hand, circles = model', [9 9]);  logx = true;
tr(1, f, 20*log10(abs(LL)), col, 'Gain', 'dB', [-45 35], -40:20:20, nm);  tr(2, f, unwrap(angle(LL))*180/pi, col, 'Phase', '°', [-270 -60], -270:45:-90);  yline(ax(1), 0, '-', 'Color', c.ref, 'HandleVisibility', 'off');  yline(ax(2), -180, '--', 'no margin left', avg{:});
for j = 1:4, z = r.J(j);  plot(ax(1), [900 1800], 20*log10([z.g900 z.g1800]), 'o', 'Color', col(j, :), 'MarkerSize', 7, 'LineWidth', 1.6, 'HandleVisibility', 'off');  plot(ax(2), [900 1800], [z.p900 z.p1800] - 180, 'o', 'Color', col(j, :), 'MarkerSize', 7, 'LineWidth', 1.6, 'HandleVisibility', 'off'); end
pt(1, 900, 20*log10(r.J(1).g900), 'dB', 'gain', -130, -14);  pt(1, 900, 20*log10(r.J(3).g900), 'dB', 'gain', 30, 24);  pt(1, 900, 20*log10(r.J(4).g900), 'dB', 'gain', -60, -26);  pt(2, 900, r.J(1).p900 - 180, '°', 'phase', 30, 26);
done([100 20000], [100 200 500 1000 2000 5000 10000 20000], 'Frequency (Hz)', {});

%% H: trips
d = wave('H');  us = (d.t - r.H.t_62)*1e6;
sheet('H1', 'Overvoltage: a broken divider makes the controller push too much', [8 4 4 6]);
tr(1, us, d.v_o, c.bus, 'v_o', 'V', [60.8 62.3], 61:.5:62);  yline(ax(1), Iso.V_ovp, '--', '62 V, trip', avg{:}, 'LabelHorizontalAlignment', 'left');  tr(2, us, d.TRIP_ISO, c.vx, 'TRIP\_ISO', '', L, [0 1]);  tr(3, us, d.EN5, c.ok, 'EN', '', L, [0 1]);  tr(4, us, d.i_p, c.i, 'i_p', 'A', [-10 10], -5:5:5);
k = find(d.v_o >= 62, 1);  pt(1, us(k), d.v_o(k), 'V', 'v_o', -60, -24);  k = find(d.TRIP_ISO > .5, 1);  pt(2, us(k), 1, '', 'TRIP_ISO', 24, -10);  k = at(us, 30);  pt(4, us(k), d.i_p(k), 'A', 'i_p', 20, 26);
done([-210 100], -200:50:100, 'Time from 62 V (µs)', {0 't0'});

d = wave('H_short');  us = (d.t - r.h.t1)*1e6;
sheet('H2', 'Short circuit on the 48 V bus at full load', [7 7 4 4]);
tr(1, us, [d.v_48 d.v_o], [c.bus; c.ok], 'Voltage', 'V', [5 56], 10:10:50, {'v_{48}, at the short circuit', 'v_o, at C\_O'});  tr(2, us, d.i_p, c.i, 'i_p', 'A', [-26 26], -20:10:20);  yline(ax(2), Iso.I_ocp(1), '--', '16 A', avg{:});  yline(ax(2), -Iso.I_ocp(1), '--', '', avg{:});  tr(3, us, d.TRIP_ISO, c.vx, 'TRIP\_ISO', '', L, [0 1]);  tr(4, us, d.EN5, c.ok, 'EN', '', L, [0 1]);
k = at(us, 1);  pt(1, us(k), d.v_48(k), 'V', 'v_48', 30, 26);  [~, k] = max(abs(d.i_p));  pt(2, us(k), d.i_p(k), 'A', 'i_p', 30, 2);  k = find(d.TRIP_ISO > .5, 1);  pt(3, us(k), 1, '', 'TRIP_ISO', 24, -10);  k = at(us, 40);  pt(1, us(k), d.v_o(k), 'V', 'v_o', 24, 24);
done([-20 80], -20:10:80, 'Time from the short circuit (µs)', {0 't1'});

%% I: start and hold-up
d = wave('I');  ms = d.t*1e3;
sheet('I1', 'Complete start at 230 V: from the plug to full power', [7 5 6 5 7]);
tr(1, ms, d.v_b, c.bus, 'v_{bus}', 'V', [-30 450], 0:100:400);  tr(2, ms, d.v_12, c.meas, 'v_{12}', 'V', [-1 15], 0:4:12);  tr(3, ms, d.v_48, c.vx, 'v_{48}', 'V', [-4 56], 0:16:48);  tr(4, ms, d.i_48, c.i, 'i_{48}', 'A', [-2 28], 0:10:20);  logic(5, ms, {'AUX\_OK', 'BUS\_OK', 'PG'}, [d.AUX_OK d.BUS_OK d.PG]);
k = at(ms, 1e3*r.I.t_100);  pt(1, ms(k), d.v_b(k), 'V', 'v_bus', 50, -4);  k = at(ms, 1e3*r.I.t_aux);  pt(2, ms(k), d.v_12(k), 'V', 'v_12', 40, -16);  k = at(ms, 1e3*r.I.t_ok);  pt(1, ms(k), d.v_b(k), 'V', 'v_bus', 10, -34);  k = at(ms, 1e3*r.I.t_pg);  pt(3, ms(k), d.v_48(k), 'V', 'v_48', 40, -22);
done([0 420], 0:50:400, 'Time from the plug (ms)', {});

d = wave('I_zoom');  ms = (d.t - r.I.t_ok)*1e3;
sheet('I2', 'Soft start of the LLC converter', [7 7 5 5]);
tr(1, ms, d.v_48, c.vx, 'v_{48}', 'V', [-4 56], 0:16:48);  yline(ax(1), Iso.V_pg, '--', '44 V', avg{:});  tr(2, ms, d.f_sw/1e3, c.en, 'f_{sw}', 'kHz', [100 265], 100:50:250);  tr(3, ms, d.i_48, c.i, 'i_{48}', 'A', [-2 28], 0:10:20);  logic(4, ms, {'BUS\_OK', 'PG'}, [d.BUS_OK d.PG]);
k = at(ms, .05);  pt(2, ms(k), d.f_sw(k)/1e3, 'kHz', 'f_sw', 40, -14);  k = at(ms, 10);  pt(1, ms(k), d.v_48(k), 'V', 'v_48', 30, -20);  k = at(ms, 1e3*(r.I.t_pg - r.I.t_ok) + .05);  pt(1, ms(k), d.v_48(k), 'V', 'v_48', -40, 16);  [~, k] = max(d.i_48);  pt(3, ms(k), d.i_48(k), 'A', 'i_48', 30, 4);
done([-4 40], 0:5:40, 'Time from BUS\_OK (ms)', {0 't0'});

d = wave('I_hold');  ms = d.t*1e3;
sheet('I3', 'The mains is missing: the LLC converter lowers its frequency and holds 48 V', [7 6 7 5]);
tr(1, ms, d.v_b, c.bus, 'v_{bus}', 'V', [340 410], 350:25:400);  tr(2, ms, d.v_48, c.vx, 'v_{48}', 'V', [47.1 48.4], 47.2:.4:48.4);  tr(3, ms, d.f_sw/1e3, c.en, 'f_{sw}', 'kHz', [95 145], 100:10:140);  logic(4, ms, {'BUS\_OK', 'PG'}, [d.BUS_OK d.PG]);
k = at(ms, 1e3*r.i.t_350);  pt(1, ms(k), d.v_b(k), 'V', 'v_bus', 30, 14);  k = at(ms, 1e3*r.i.t_350 - .1);  pt(2, ms(k), d.v_48(k), 'V', 'v_48', -50, 20);  pt(3, ms(k), d.f_sw(k)/1e3, 'kHz', 'f_sw', -60, -6);
done([0 20], 0:2:20, 'Time from the last mains current (ms)', {});

fid = fopen(fullfile(out, 'points.json'), 'w');  fwrite(fid, jsonencode(pts));  fclose(fid);  fprintf('%d points\n', numel(pts));

    function k = top_of(y, t, a, b),  k = find(t >= a & t <= b);  [~, j_] = max(y(k));  k = k(j_);  end

    function k = at(t, x),  [~, k] = min(abs(t - x));  end

    function G = loop(k, f)                                        % loop gain by hand, the same formula as in iso_loop.m
        s = 1j*2*pi*f;  Zb = 1./(s*Iso.C_48) + Iso.ESR_48;  Zo = 1./(1./(1./(s*Iso.C_o) + Iso.ESR_o) + 1./(Iso.R_path + Zb));  G = (Iso.K_p(k) + Iso.K_i(k)./s).*Iso.K_u(k).*Zo./(Zo + s*Iso.L_f(k) + Iso.R_f(k)).*exp(-s*1.5*Tc)./(1 + s*Iso.tau_o);
    end

    function logic(i, t, names, sig)                                % timing diagram: logic signals, one above the other
        n = size(sig, 2);  sig = sig > .5*max(sig, [], 1);
        for j = 1:n, plot(ax(i), t, n - j + .7*sig(:, j), 'Color', c.ok, 'LineWidth', 1.5); end
        ylim(ax(i), [-.25 n]);  set(ax(i), 'YTick', .35:n, 'YTickLabel', fliplr(names), 'FontSize', 10, 'GridAlpha', .18, 'YGrid', 'off', 'UserData', false);
    end

    function sheet(n, ttl, h)                                      % one figure with panels of relative height h
        name = n;  todo = {};  logx = false;  ax = gobjects(1, numel(h));
        F = figure('Name', n, 'Color', 'w', 'Visible', show, 'Units', 'pixels', 'Position', [60 40 860 90 + 26*sum(h) + 10*numel(h) + 70*(sum(h) < 15)]);
        try F.Theme = 'light'; catch, end
        T = tiledlayout(F, sum(h), 1, 'TileSpacing', 'compact', 'Padding', 'compact');  title(T, ttl, 'FontWeight', 'bold', 'FontSize', 13);
        for i = 1:numel(h), ax(i) = nexttile(T, [h(i) 1]);  hold(ax(i), 'on');  grid(ax(i), 'on');  box(ax(i), 'on'); end
    end

    function tr(i, t, y, col, lab, unit, lim, ticks, names)        % one panel
        if isequal(ticks, [0 1]), y = double(y > .5); end             % logic: clean edges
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
            if logx, set(ax(i), 'XScale', 'log'); end
            xlim(ax(i), xl);  xticks(ax(i), xt);  if i < numel(ax), xticklabels(ax(i), {}); end
            for j = 1:size(events, 1)
                h = xline(ax(i), events{j,1}, '--', 'Color', [.25 .32 .40], 'LineWidth', 1);
                if i == 1 && h.Value >= xl(1), text(ax(1), events{j,1}, ax(1).YLim(2), events{j,2}, 'FontWeight', 'bold', 'FontSize', 10.5, 'Color', [.25 .32 .40], 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom'); end
            end
            if ax(i).UserData, h = findobj(ax(i), 'Type', 'line');  h = flipud(h(~cellfun(@isempty, get(h, {'DisplayName'}))));  legend(ax(i), h, 'Location', 'northoutside', 'Orientation', 'horizontal', 'FontSize', 10, 'Box', 'off'); end
        end
        linkaxes(ax, 'x');  xlabel(ax(end), lab, 'FontSize', 11);  drawnow;
        for q = todo'
            [i, t, y, dx, dy, no, unit] = q{:};  a = ax(i);  s = getpixelposition(a);  X = right(a, t, dx/s(3));  Y = y + dy/s(4)*diff(a.YLim);
            plot(a, [t X], [y Y], '-', 'Color', [.25 .32 .40], 'LineWidth', .8, 'HandleVisibility', 'off');  plot(a, t, y, 'o', 'MarkerSize', 5, 'MarkerFaceColor', [.11 .14 .19], 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
            txt = '';  if ~isempty(unit), w = '%.3g';  if abs(y) >= 1000, w = '%.0f'; elseif y > 300, w = '%.1f'; elseif abs(y) >= 30 && abs(y) < 100 && strcmp(unit, 'V'), w = '%.2f'; end, txt = sprintf([w ' %s'], y, unit); end
            plot(a, X, Y, 'o', 'MarkerSize', 14, 'MarkerFaceColor', [.11 .14 .19], 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
            text(a, X, Y, sprintf('%d', no), 'Color', 'w', 'FontWeight', 'bold', 'FontSize', 9, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');
            if ~isempty(txt), text(a, right(a, X, 12/s(3)), Y, txt, 'FontSize', 10, 'FontWeight', 'bold', 'Color', [.11 .14 .19], 'BackgroundColor', 'w', 'Margin', .5, 'VerticalAlignment', 'middle', 'Interpreter', 'none'); end
        end
        drawnow;  exportgraphics(F, fullfile(out, [name '.svg']), 'ContentType', 'vector');  exportgraphics(F, fullfile(tempdir, ['T05_' name '.png']), 'Resolution', 80);
        if strcmp(show, 'off'), close(F); end
    end
end

function X = right(a, x, part)                                          % x moved to the right by a part of the axis
if strcmp(a.XScale, 'log'), X = x*(a.XLim(2)/a.XLim(1))^part; else, X = x + part*diff(a.XLim); end
end

function [I, T] = values(),  init_Isolated_SMPS;  I = Iso;  T = SimCtrl.Ts_ctrl;  end
