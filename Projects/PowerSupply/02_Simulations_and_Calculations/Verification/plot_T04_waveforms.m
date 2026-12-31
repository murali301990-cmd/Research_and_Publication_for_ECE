function plot_T04_waveforms(out, show)
%PLOT_T04_WAVEFORMS  MATLAB graphs of the tests of topic 4, with numbered points.
%   plot_T04_waveforms            opens all graphs, saves them as .svg in Results_and_Reports/T04_figures
%   plot_T04_waveforms(out, 'off')  the same without windows, into the folder out
%   Needs the files of test_T04_High_Voltage_Bus: T04_results.json and T04_waves/*.csv.
%   points.json holds time and value of every numbered point; the study guide prints its tables from it.
top = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports');
if nargin < 1 || isempty(out), out = fullfile(top, 'T04_figures'); end
if nargin < 2, show = 'on'; end
if ~isfolder(out), mkdir(out); end
[Bus, Down, Pfc, Ts] = values();
r = jsondecode(fileread(fullfile(top, 'T04_results.json')));  wave = @(n) readtable(fullfile(top, 'T04_waves', [n '.csv']));
c = struct('vx', [.70 .15 .12], 'i', [.69 .46 0], 'bus', [.12 .37 .68], 'meas', [0 .52 .66], 'ok', [.15 .48 .24], 'en', [.42 .25 .63], 'ref', [.45 .50 .56], 'k1', [.80 .33 .10]);
F = [];  ax = [];  name = '';  logx = false;  pts = struct('fig', {}, 'no', {}, 't', {}, 'y', {}, 'unit', {}, 'sig', {});  todo = {};
avg = {'Color', c.ref, 'FontSize', 9, 'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'bottom'};  L = [-.2 1.3];

%% A: current and ripple of the bus capacitor, 85 V, full load
d = wave('A');  ms = d.t*1e3 - 10;  n = max(1, round(Ts/(d.t(2) - d.t(1))));  m = movmean(d.v_b, n);
sheet('A1', 'One mains cycle at 85 V and full load: C_{BUS} smooths two current humps', [4 6 7 6]);
tr(1, ms, d.v_ac, c.vx, 'v_{ac}', 'V', [-150 150], -100:100:100);  tr(2, ms, d.i_L, c.k1, 'i_L', 'A', [-1 27], 0:10:20);  tr(3, ms, d.i_C, c.i, 'i_C', 'A', [-12 27], -10:10:20);  tr(4, ms, m, c.bus, 'v_{bus}', 'V', [391 409], 392:4:408);
k = top_of(d.i_L, ms, 3, 7);  pt(2, ms(k), d.i_L(k), 'A', 'i_L', 60, 2);  k = top_of(d.i_C, ms, 3, 7);  pt(3, ms(k), d.i_C(k), 'A', 'i_C', 60, 2);  k = top_of(-d.i_C, ms, 8, 12);  pt(3, ms(k), d.i_C(k), 'A', 'i_C', 50, -8);
k = top_of(-m, ms, 10, 15);  pt(4, ms(k), m(k), 'V', 'v_bus', 60, 0);  k = top_of(m, ms, 15, 20);  pt(4, ms(k), m(k), 'V', 'v_bus', -100, 0);
done([0 20], 0:2:20, 'Time (ms)', {});

d = wave('A_zoom');  us = (d.t - 0.025)*1e6;
sheet('A2', 'Four switching cycles at the crest: what C_{BUS} gets and what it gives', [5 5 7 5]);
tr(1, us, d.i_L, c.k1, 'i_L', 'A', [15.2 21.2], 16:20);  tr(2, us, d.i_LLC, c.en, 'i_{LLC}', 'A', [-1 11], 0:4:8);  tr(3, us, d.i_C, c.i, 'i_C', 'A', [-12 26], -10:10:20);  tr(4, us, d.v_b, c.bus, 'v_{bus}', 'V', [398.4 400.2], 399:.5:400);
k = top_of(d.i_LLC, us, -8, 4);  pt(2, us(k), d.i_LLC(k), 'A', 'i_LLC', 44, 4);  k = top_of(d.i_C, us, -10, 10);  pt(3, us(k), d.i_C(k), 'A', 'i_C', 50, 6);  k = top_of(-d.i_C, us, us(k), us(k) + 14);  pt(3, us(k), d.i_C(k), 'A', 'i_C', 50, 0);  k = top_of(d.v_b, us, -10, 10);  pt(4, us(k), d.v_b(k), 'V', 'v_bus', 44, 8);
done([-30 30], -30:5:30, 'Time from the crest (µs)', {});

%% B: hold-up
d = wave('B_');  ms = d.t*1e3 - 60;
sheet('B1', 'The mains fails at full load: C_{BUS} feeds the converters', [4 5 8 5 4]);
tr(1, ms, d.v_ac, c.vx, 'v_{ac}', 'V', [-420 420], -300:300:300);  tr(2, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-9 9], -6:6:6);  tr(3, ms, d.v_b, c.bus, 'v_{bus}', 'V', [342 410], 350:10:400);  yline(ax(3), Bus.V_off, '--', '350 V, stop', avg{:});  tr(4, ms, d.P_LLC + d.P_A + d.P_B, c.en, 'Power', 'W', [-100 1300], 0:400:1200);  tr(5, ms, d.BUS_OK, c.ok, 'BUS\_OK', '', L, [0 1]);
k = at(ms, 0);  pt(3, ms(k), d.v_b(k), 'V', 'v_bus', 40, 12);  k = at(ms, 10);  pt(3, ms(k), d.v_b(k), 'V', 'v_bus', 40, 12);  k = at(ms, 1e3*r.B.t_hold);  pt(3, ms(k), d.v_b(k), 'V', 'v_bus', 40, 26);  k = at(ms, 1e3*r.B.t_ok + .1);  pt(5, ms(k), d.BUS_OK(k), '', 'BUS_OK', 30, 14);
done([-20 25], -20:5:25, 'Time from the mains failure (ms)', {0 't1'});

e = wave('B_old');
sheet('B2', 'Hold-up time: new capacitor with 820 µF, and the worst one at the end of its life', [9]);
tr(1, ms, [d.v_b interp1(e.t*1e3 - 60, e.v_b, ms)], [c.bus; c.vx], 'v_{bus}', 'V', [342 412], 350:10:410, {'820 µF', '525 µF, end of life'});  yline(ax(1), Bus.V_off, '--', '350 V, stop', avg{:}, 'HandleVisibility', 'off');
k = at(ms, 1e3*r.b.t_hold);  pt(1, ms(k), interp1(e.t*1e3 - 60, e.v_b, ms(k)), 'V', 'v_bus', -100, 10);  k = at(ms, 1e3*r.B.t_hold);  pt(1, ms(k), d.v_b(k), 'V', 'v_bus', 30, -26);
done([-10 20], -10:5:20, 'Time from the mains failure (ms)', {0 't1'});

%% C: complete start, pre-charge, short circuit, no resistor
d = wave('C');  ms = d.t*1e3;  R = r.C;
sheet('C1', 'Complete start at 230 V: every stage waits for the one before', [4 9 5 9]);
tr(1, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-19 19], -10:10:10);  tr(2, ms, [d.v_b d.V_ref d.v_A], [c.bus; c.vx; c.ok], 'Bus', 'V', [-20 460], 0:100:400, {'v_{bus}', 'V_{ref}', 'v_A, second rail'});  tr(3, ms, d.P_LLC + d.P_A + d.P_B, c.en, 'Power', 'W', [-100 1300], 0:400:1200);
names = {'K1\_ON', 'PFC\_EN', 'BUS\_OK', 'K2', 'RUN\_AB'};  sig = [d.K1_ON d.PFC_EN d.BUS_OK d.K2 d.RUN_AB] > .5;                   % timing diagram: five logic signals, one above the other
for j = 1:5, plot(ax(4), ms, 5 - j + .7*sig(:, j), 'Color', c.ok, 'LineWidth', 1.5); end,  ylim(ax(4), [-.25 5]);  set(ax(4), 'YTick', .35:4.35, 'YTickLabel', fliplr(names), 'FontSize', 10, 'GridAlpha', .18, 'YGrid', 'off', 'UserData', false);
[~, k] = max(abs(d.i_ac.*(ms < 100)));  pt(1, ms(k), d.i_ac(k), 'A', 'i_ac', 40, 0);  k = at(ms, 1e3*R.t_PFC);  pt(2, ms(k), d.v_b(k), 'V', 'v_bus', -80, -26);  k = at(ms, 1e3*R.t_ok);  pt(2, ms(k), d.v_b(k), 'V', 'v_bus', -80, 10);
k = at(ms, 1e3*R.t_ok + 2);  pt(3, ms(k), d.P_LLC(k) + d.P_A(k) + d.P_B(k), 'W', 'Power', -70, 6);  k = at(ms, 1e3*R.t_run + 2);  pt(3, ms(k), d.P_LLC(k) + d.P_A(k) + d.P_B(k), 'W', 'Power', 40, 6);
done([0 420], 0:50:400, 'Time (ms)', {});

d = wave('C_zoom');  ms = (d.t - R.t_ok)*1e3;
sheet('C2', 'Pre-charge of the second rail through R_{PRE}', [8 6 5 4 4 4]);
tr(1, ms, [d.v_b d.v_A], [c.bus; c.ok], 'Voltage', 'V', [-20 440], 0:100:400, {'v_{bus}', 'v_A, second rail'});  tr(2, ms, d.i_pre, c.k1, 'i_{pre}', 'A', [-.1 2.1], 0:.5:2);  tr(3, ms, d.i_FA, c.i, 'i_{FA}', 'A', [-.3 1.9], 0:.5:1.5);  tr(4, ms, d.K_PRE, c.ok, 'K\_PRE', '', L, [0 1]);  tr(5, ms, d.K2, c.ok, 'K2', '', L, [0 1]);  tr(6, ms, d.RUN_AB, c.ok, 'RUN\_AB', '', L, [0 1]);
k = at(ms, 1e3*Bus.tau_pre);  pt(1, ms(k), d.v_A(k), 'V', 'v_A', 40, -6);  k = at(ms, 1e3*Bus.t_10);  pt(1, ms(k), d.v_A(k), 'V', 'v_A', 30, -30);  [~, k] = max(d.i_pre);  pt(2, ms(k), d.i_pre(k), 'A', 'i_pre', 40, 0);  k = at(ms, 1e3*(R.t_K2 - R.t_ok) + .02);  pt(5, ms(k), d.K2(k), '', 'K2', -30, -10);  k = at(ms, 1e3*(R.t_run - R.t_ok) + .02);  pt(6, ms(k), d.RUN_AB(k), '', 'RUN_AB', -30, -10);
done([-2 36], 0:5:35, 'Time from BUS\_OK (ms)', {0 't0'});

d = wave('c_short');  ms = d.t*1e3;
sheet('C3', 'Short circuit on the second rail: K2 never closes', [6 6 4 4 4 4]);
tr(1, ms, d.v_b, c.bus, 'v_{bus}', 'V', [360 412], 370:10:400);  tr(2, ms, d.i_pre, c.k1, 'i_{pre}', 'A', [-.1 2.1], 0:.5:2);  tr(3, ms, d.K_PRE, c.ok, 'K\_PRE', '', L, [0 1]);  tr(4, ms, d.K2, c.ok, 'K2', '', L, [0 1]);  tr(5, ms, d.PRE_FAIL, c.vx, 'PRE\_FAIL', '', L, [0 1]);  tr(6, ms, d.BUS_OK, c.ok, 'BUS\_OK', '', L, [0 1]);
k = at(ms, 40);  pt(2, ms(k), d.i_pre(k), 'A', 'i_pre', 30, -26);  k = at(ms, 1e3*r.c.t_fail + .1);  pt(5, ms(k), d.PRE_FAIL(k), '', 'PRE_FAIL', 30, -8);  k = at(ms, 58);  pt(6, ms(k), d.BUS_OK(k), '', 'BUS_OK', -30, -10);
done([0 60], 0:10:60, 'Time from BUS\_OK (ms)', {});

d = wave('c_hard');  ms = d.t*1e3;
sheet('C4', 'What happens without R_{PRE}: choke and capacitor swing above the bus voltage', [8 6]);
tr(1, ms, [d.v_b d.v_A], [c.bus; c.vx], 'Voltage', 'V', [-20 620], 0:100:600, {'v_{bus}', 'v_A, second rail'});  yline(ax(1), Bus.V_R, '--', '450 V', avg{:});  tr(2, ms, d.i_FA, c.i, 'i_{FA}', 'A', [-10 22], -10:5:20);
[~, k] = max(d.v_A);  pt(1, ms(k), d.v_A(k), 'V', 'v_A', 40, 6);  [~, k] = max(d.i_FA);  pt(2, ms(k), d.i_FA(k), 'A', 'i_FA', 40, 4);
done([0 2], 0:.2:2, 'Time (ms)', {});

%% D: measuring
d = wave('D');  ms = d.t*1e3 - 20;
sheet('D1', 'The measured value against the real bus voltage at full load', [8 5]);
tr(1, ms, [d.v_b d.v_bus_m], [c.bus; c.k1], 'Voltage', 'V', [392 408], 392:4:408, {'v_{bus}', 'v_{bus,m}, in the program'});  tr(2, ms, 1e3*d.v_tap, c.meas, 'v_{tap}', 'mV', [1578 1642], 1580:20:1640);
k = top_of(d.v_b, ms, 2, 12);  pt(1, ms(k), d.v_b(k), 'V', 'v_bus', 60, 4);  k = at(ms, ms(k));  pt(2, ms(k), 1e3*d.v_tap(k), 'mV', 'v_tap', 50, 6);
done([0 40], 0:5:40, 'Time (ms)', {});

d = wave('D_lag');  us = d.t*1e6;  lag = 1e6*r.D.lag;
sheet('D2', 'Lag of the measured value on a fast slope (10 µF instead of 820 µF, only for this test)', [8]);
tr(1, us, [d.v_b d.v_bus_m], [c.bus; c.k1], 'Voltage', 'V', [365 403], 370:5:400, {'v_{bus}', 'v_{bus,m}, in the program'});
k = find(diff(d.v_bus_m) < 0 & us(1:end-1) > 150, 1) + 1;  j = find(d.v_b < d.v_bus_m(k), 1);  pt(1, us(j), d.v_b(j), 'V', 'v_bus', -80, -20);  pt(1, us(k), d.v_bus_m(k), 'V', 'v_bus_m', 50, 14);
done([80 180], 80:20:180, 'Time (µs)', {});

%% E: overvoltage
d = wave('E');  ms = (d.t - r.E.t1)*1e3;
sheet('E1', 'Converter B feeds 500 W back: the bus rises until the trip', [8 5 4 4 4]);
tr(1, ms, [d.v_b d.v_bus_m], [c.bus; c.k1], 'Voltage', 'V', [395 437], 400:10:430, {'v_{bus}', 'v_{bus,m}'});  yline(ax(1), Bus.V_ovp, '--', '430 V, trip', avg{:}, 'LabelHorizontalAlignment', 'center');  tr(2, ms, d.P_B, c.en, 'P_B', 'W', [-650 150], [-500 -250 0]);  tr(3, ms, d.TRIP_BUS, c.vx, 'TRIP\_BUS', '', L, [0 1]);  tr(4, ms, d.PFC_RUN, c.ok, 'PFC\_RUN', '', L, [0 1]);  tr(5, ms, d.RUN_AB, c.ok, 'RUN\_AB', '', L, [0 1]);
k = at(ms, 10);  pt(1, ms(k), d.v_b(k), 'V', 'v_bus', 30, -26);  [~, k] = max(d.v_b);  pt(1, ms(k), d.v_b(k), 'V', 'v_bus', 24, -26);  k = at(ms, 1e3*(r.E.t_430 + r.E.t_trip) + .02);  pt(3, ms(k), d.TRIP_BUS(k), '', 'TRIP_BUS', 30, -8);  k = at(ms, 1e3*r.E.t_430 + .1);  pt(5, ms(k), d.RUN_AB(k), '', 'RUN_AB', 30, 12);
done([-2 26], 0:5:25, 'Time from the start of the feedback (ms)', {0 't1'});

d = wave('E_zoom');  t0 = r.E.t1 + r.E.t_430;  us = (d.t - t0)*1e6;
sheet('E2', 'The last microseconds: from 430 V to the trip signal', [6 6 4]);
tr(1, us, d.v_b, c.bus, 'v_{bus}', 'V', [429.96 430.08], 429.96:.04:430.08);  yline(ax(1), Bus.V_ovp, '--', '430 V', avg{:});  tr(2, us, 1e3*d.v_tap, c.meas, 'v_{tap}', 'mV', [1730 1730.6], 1730:.1:1730.6);  yline(ax(2), 1e3*Bus.V_cmp, '--', 'level of the comparator', avg{:});  tr(3, us, d.TRIP_BUS, c.vx, 'TRIP\_BUS', '', L, [0 1]);
k = at(us, 0);  pt(1, us(k), d.v_b(k), 'V', 'v_bus', 30, -24);  k = find(d.v_tap > Bus.V_cmp, 1);  pt(2, us(k), 1e3*d.v_tap(k), 'mV', 'v_tap', 30, -24);  k = find(d.TRIP_BUS > .5, 1);  pt(3, us(k), 1, '', 'TRIP_BUS', 24, -12);
done([-20 40], -20:5:40, 'Time from 430 V (µs)', {0 't0'});

%% F: discharge
d = wave('F');  s = d.t - r.F.t1;
sheet('F1', 'The plug is pulled at full load: hold-up, a pause of 0.3 s, active discharge', [8 5 4 4 4]);
tr(1, s, d.v_b, c.bus, 'v_{bus}', 'V', [-20 440], 0:100:400);  yline(ax(1), 60, '--', '60 V', avg{:}, 'LabelHorizontalAlignment', 'center');  tr(2, s, d.i_dis, c.k1, 'i_{dis}', 'A', [-.03 .42], 0:.1:.4);  tr(3, s, d.AC_OK, c.ok, 'AC\_OK', '', L, [0 1]);  tr(4, s, d.BUS_OK, c.ok, 'BUS\_OK', '', L, [0 1]);  tr(5, s, d.DIS_ON, c.vx, 'DIS\_ON', '', L, [0 1]);
k = at(s, r.F.t_dis - .1);  pt(1, s(k), d.v_b(k), 'V', 'v_bus', 30, 14);  k = find(d.v_b < 60, 1);  pt(1, s(k), d.v_b(k), 'V', 'v_bus', 20, 34);  [~, k] = max(d.i_dis);  pt(2, s(k), d.i_dis(k), 'A', 'i_dis', 40, 6);  k = at(s, r.F.t_dis + .002);  pt(5, s(k), d.DIS_ON(k), '', 'DIS_ON', 24, -8);
done([-.05 1.95], 0:.2:1.8, 'Time from the plug (s)', {0 't1'});

d = wave('f_');  s = d.t - .03;  k = s >= .2;  t = (0:.5:140)';
sheet('F2', 'Without the active discharge: only the bleeder R_{BL} empties the bus', [8]);
tr(1, t, 400*exp(-t/Bus.t_all), c.ref, 'v_{bus}', 'V', [0 440], 0:100:400, {'by hand'});  plot(ax(1), s(k), d.v_b(k), 'Color', c.vx, 'LineWidth', 5, 'DisplayName', 'model, first 1.5 s');  ax(1).UserData = true;  title(ax(1), '');  yline(ax(1), 60, '--', '60 V', avg{:}, 'HandleVisibility', 'off');
pt(1, s(end), d.v_b(end), 'V', 'v_bus', 40, 6);  pt(1, Bus.t_all, 400*exp(-1), 'V', 'v_bus', 40, 14);  pt(1, Bus.t_bl, 60, 'V', 'v_bus', 20, 26);
done([0 140], 0:20:140, 'Time from the plug (s)', {});

%% G: constant-power load behind a filter
d = wave('G');  ms = (d.t - .001)*1e3;
sheet('G1', 'With damping: converter A starts with 300 W', [5 9 6]);
tr(1, ms, d.P_A, c.en, 'P_A', 'W', [-50 380], 0:100:300);  tr(2, ms, [d.v_b d.v_A], [c.bus; c.ok], 'Voltage', 'V', [386 404], 388:4:404, {'v_{bus}', 'v_A'});  tr(3, ms, d.i_FA, c.i, 'i_{FA}', 'A', [-.1 1.35], 0:.25:1.25);
[~, k] = min(d.v_A.*(ms < 1) + 1e3*(ms >= 1));  pt(2, ms(k), d.v_A(k), 'V', 'v_A', 40, -4);  [~, k] = max(d.i_FA);  pt(3, ms(k), d.i_FA(k), 'A', 'i_FA', 40, 6);  k = at(ms, 1.5);  pt(3, ms(k), d.i_FA(k), 'A', 'i_FA', 30, -26);
done([-.2 2], 0:.2:2, 'Time from the start of converter A (ms)', {});

d = wave('g_');  ms = d.t*1e3;
sheet('G2', 'Without damping: the constant-power load makes the filter oscillate', [5 10 6]);
tr(1, ms, d.P_A, c.en, 'P_A', 'W', [-50 380], 0:100:300);  early = ms <= 11.6;  tr(2, ms(early), d.v_A(early), c.vx, 'v_A', 'V', [min(d.v_A(early)) - 60, max(d.v_A(early)) + 60], 0:100:1200);  yline(ax(2), Bus.V_R, '--', '450 V', avg{:}, 'LabelHorizontalAlignment', 'left');  tr(3, ms(early), d.i_FA(early), c.i, 'i_{FA}', 'A', [-10 12], -10:5:10);
k = find(d.v_A > Bus.V_R, 1);  pt(2, ms(k), d.v_A(k), 'V', 'v_A', -80, 20);  [~, k] = max(d.v_A.*early);  pt(2, ms(k), d.v_A(k), 'V', 'v_A', -90, 0);
done([0 11.6], 0:1:11, 'Time (ms)', {1 't1'; 3 't2'});

%% H: impedance of the bus
f = logspace(0, 3, 400)';  w = 2j*pi*f;  z = exp(-w*Pfc.Ts_v);  N = (Pfc.nb(1) + Pfc.nb(2)*z + Pfc.nb(3)*z.^2)./(Pfc.na(1) + Pfc.na(2)*z + Pfc.na(3)*z.^2);  K = (Pfc.Kp_v + Pfc.Ki_v./w).*exp(-w*1.5*Pfc.Ts_v);
sheet('H1', 'Impedance of the bus: line = by hand, circles = measured in the model', [11]);  logx = true;
tr(1, f, 20*log10(abs([1./(w*Bus.C + Bus.eta*K.*N/400), 1./(w*Bus.C)])), [c.bus; c.ref], 'Impedance', 'dB\Omega', [-15 55], -10:10:50, {'bus with the voltage loop', 'C_{BUS} alone'});
yline(ax(1), 20*log10(Bus.R_n), '--', 'all converters together, 154 Ω', avg{:}, 'HandleVisibility', 'off');  plot(ax(1), r.H.f, 20*log10(r.H.Z), 'o', 'Color', c.vx, 'MarkerSize', 8, 'LineWidth', 1.8, 'DisplayName', 'measured');
pt(1, Bus.f_max, 20*log10(Bus.Z_max), 'dBΩ', 'Z_bus', 30, 24);  pt(1, r.H.f(6), 20*log10(r.H.Z(6)), 'dBΩ', 'Z_bus', 30, 24);
done([1 1000], [1 2 5 10 20 50 100 200 500 1000], 'Frequency (Hz)', {});

fid = fopen(fullfile(out, 'points.json'), 'w');  fwrite(fid, jsonencode(pts));  fclose(fid);  fprintf('%d points\n', numel(pts));

    function k = top_of(y, t, a, b),  k = find(t >= a & t <= b);  [~, j_] = max(y(k));  k = k(j_);  end

    function k = at(t, x),  [~, k] = min(abs(t - x));  end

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
            txt = '';  if ~isempty(unit), w = '%.3g';  if abs(y) >= 1000, w = '%.0f'; elseif y > 300, w = '%.1f'; end, txt = sprintf([w ' %s'], y, unit); end
            plot(a, X, Y, 'o', 'MarkerSize', 14, 'MarkerFaceColor', [.11 .14 .19], 'MarkerEdgeColor', 'w', 'HandleVisibility', 'off');
            text(a, X, Y, sprintf('%d', no), 'Color', 'w', 'FontWeight', 'bold', 'FontSize', 9, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');
            if ~isempty(txt), text(a, right(a, X, 12/s(3)), Y, txt, 'FontSize', 10, 'FontWeight', 'bold', 'Color', [.11 .14 .19], 'BackgroundColor', 'w', 'Margin', .5, 'VerticalAlignment', 'middle', 'Interpreter', 'none'); end
        end
        drawnow;  exportgraphics(F, fullfile(out, [name '.svg']), 'ContentType', 'vector');  exportgraphics(F, fullfile(tempdir, ['T04_' name '.png']), 'Resolution', 80);
        if strcmp(show, 'off'), close(F); end
    end
end

function X = right(a, x, part)                                          % x moved to the right by a part of the axis
if strcmp(a.XScale, 'log'), X = x*(a.XLim(2)/a.XLim(1))^part; else, X = x + part*diff(a.XLim); end
end

function [B, D, P, Ts] = values(),  init_High_Voltage_Bus;  B = Bus;  D = Down;  P = Pfc;  Ts = SimCtrl.Ts_ctrl;  B.t_all = Bus.R_all*Bus.C;  end
