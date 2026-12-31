function plot_T03_waveforms(out, show)
%PLOT_T03_WAVEFORMS  MATLAB graphs of the tests of topic 3, with numbered points.
%   plot_T03_waveforms            opens all graphs, saves them as .svg in Results_and_Reports/T03_figures
%   plot_T03_waveforms(out, 'off')  the same without windows, into the folder out
%   Needs the files of test_T03_PFC_Stage: T03_results.json and T03_waves/*.csv.
%   points.json holds time and value of every numbered point; the study guide prints its tables from it.
top = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Results_and_Reports');
if nargin < 1 || isempty(out), out = fullfile(top, 'T03_figures'); end
if nargin < 2, show = 'on'; end
if ~isfolder(out), mkdir(out); end
Pfc = values();  Vb = 400;
r = jsondecode(fileread(fullfile(top, 'T03_results.json')));  wave = @(n) readtable(fullfile(top, 'T03_waves', [n '.csv']));
c = struct('vx', [.70 .15 .12], 'i', [.69 .46 0], 'bus', [.12 .37 .68], 'meas', [0 .52 .66], 'ok', [.15 .48 .24], 'en', [.42 .25 .63], 'ref', [.45 .50 .56], 'k1', [.80 .33 .10]);
F = [];  ax = [];  name = '';  logx = false;  pts = struct('fig', {}, 'no', {}, 't', {}, 'y', {}, 'unit', {}, 'sig', {});  todo = {};
avg = {'Color', c.ref, 'FontSize', 9, 'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'bottom'};  G = [-2 15];  Gt = [0 12];

%% A: boost stage in continuous conduction, 85 V, full load
d = wave('A');  ms = d.t*1e3 - 10;
sheet('A1', 'One mains cycle at 85 V and full load: the PFC makes the mains current a sine', [5 5 5 5 5]);
tr(1, ms, d.v_in, c.vx, 'v_{in}', 'V', [-150 150], -100:100:100);  tr(2, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-24 24], -15:15:15);  tr(3, ms, d.i_L, c.k1, 'i_L', 'A', [-1 25], 0:10:20);  tr(4, ms, d.d, c.en, 'd', '', [0 1.15], 0:.5:1);  tr(5, ms, d.v_bus, c.bus, 'v_{bus}', 'V', [390 410], 392:4:408);
k = top_of(d.v_in, ms, 13, 17);  pt(1, ms(k), d.v_in(k), 'V', 'v_in', 30, -26);  k = top_of(d.i_ac, ms, 13, 17);  pt(2, ms(k), d.i_ac(k), 'A', 'i_ac', 30, -26);  k = top_of(d.i_L, ms, 3, 7);  pt(3, ms(k), d.i_L(k), 'A', 'i_L', 60, 2);
k = top_of(-d.d, ms, 4, 6);  pt(4, ms(k), d.d(k), '', 'd', 40, -18);  k = top_of(d.d, ms, 9, 11);  pt(4, ms(k), d.d(k), '', 'd', 50, -16);  k = top_of(d.v_bus, ms, 5, 10);  pt(5, ms(k), d.v_bus(k), 'V', 'v_bus', 60, 0);  k = top_of(-d.v_bus, ms, 10, 15);  pt(5, ms(k), d.v_bus(k), 'V', 'v_bus', 60, 0);
done([0 20], 0:2:20, 'Time (ms)', {0 't0'; 10 't1'; 19.98 't2'});

d = wave('A_zoom');  us = (d.t - 0.025)*1e6;
sheet('A2', 'Four switching cycles at the crest of 85 V', [4 7 5 5]);
tr(1, us, d.g_Q1, c.ok, 'g_{Q1}', 'V', G, Gt);  tr(2, us, d.i_L, c.k1, 'i_L', 'A', [15.2 21.2], 16:20);  tr(3, us, d.v_sw, c.vx, 'v_{SW}', 'V', [-60 560], 0:200:400);  tr(4, us, d.v_bus, c.bus, 'v_{bus}', 'V', [398.7 400.1], 399:.5:400);
k = top_of(-d.i_L, us, -16, 0);  pt(2, us(k), d.i_L(k), 'A', 'i_L', 26, -22);  k2 = top_of(d.i_L, us, us(k), us(k) + 15);  pt(2, us(k2), d.i_L(k2), 'A', 'i_L', 30, 14);  k = at(us, us(k2) - 5);  pt(3, us(k), d.v_sw(k), 'V', 'v_SW', 20, 40);  k = at(us, us(k2) + 2.2);  pt(3, us(k), d.v_sw(k), 'V', 'v_SW', 26, 22);  pt(4, us(k), d.v_bus(k), 'V', 'v_bus', 26, 20);
done([-30 30], -30:5:30, 'Time from the crest (µs)', {});

d = wave('A_zero');  us = (d.t - 0.020)*1e6;
sheet('A3', '0.5 ms after the zero crossing: 14 V lift the current, so Q1 is on almost all the time', [5 6 4]);
tr(1, us, d.v_rect, c.bus, 'v_{rect}', 'V', [-3 max(d.v_rect)*1.25], 0:10:60);  tr(2, us, d.i_L, c.k1, 'i_L', 'A', [-.6 max(d.i_L)*1.25], 0:1:8);  tr(3, us, d.g_Q1, c.ok, 'g_{Q1}', 'V', G, Gt);
k = at(us, 480);  pt(1, us(k), d.v_rect(k), 'V', 'v_rect', 30, -24);  k = top_of(d.i_L, us, 495, 508);  pt(2, us(k), d.i_L(k), 'A', 'i_L', -70, 14);  k = top_of(-d.i_L, us, us(k), us(k) + 3);  pt(2, us(k), d.i_L(k), 'A', 'i_L', 30, -14);
done([470 530], 470:10:530, 'Time from the zero crossing (µs)', {});

d = wave('B');  ms = d.t*1e3 - 10;
sheet('B1', 'The same load at 230 V: less current, smaller duty cycle', [5 5 5 5]);
tr(1, ms, d.v_in, c.vx, 'v_{in}', 'V', [-400 400], -300:300:300);  tr(2, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-9.5 9.5], -6:6:6);  tr(3, ms, d.i_L, c.k1, 'i_L', 'A', [-1 11], 0:4:8);  tr(4, ms, d.d, c.en, 'd', '', [0 1.15], 0:.5:1);
k = top_of(d.i_ac, ms, 13, 17);  pt(2, ms(k), d.i_ac(k), 'A', 'i_ac', 30, -26);  k = top_of(d.i_L, ms, 3, 7);  pt(3, ms(k), d.i_L(k), 'A', 'i_L', 60, 2);  k = top_of(-d.d, ms, 4, 6);  pt(4, ms(k), d.d(k), '', 'd', 40, 26);
done([0 20], 0:2:20, 'Time (ms)', {});

%% C: critical conduction, and pauses in the current
d = wave('C');  ms = d.t*1e3 - 10;
sheet('C1', 'Critical conduction, 85 V, 250 W: the current returns to zero in every cycle', [5 5 8]);
tr(1, ms, d.v_in, c.vx, 'v_{in}', 'V', [-150 150], -100:100:100);  tr(2, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-6.4 6.4], -4:4:4);  tr(3, ms, d.i_L, c.k1, 'i_L', 'A', [-.6 11], 0:2:10);
k = top_of(d.i_ac, ms, 13, 17);  pt(2, ms(k), d.i_ac(k), 'A', 'i_ac', 30, -26);  k = top_of(d.i_L, ms, 3, 7);  pt(3, ms(k), d.i_L(k), 'A', 'i_L', 60, 10);
done([0 20], 0:2:20, 'Time (ms)', {});

d = wave('C_zoom');  e = wave('C_zero');  us = (d.t - mean(d.t))*1e6;  u2 = (e.t - mean(e.t))*1e6;
sheet('C2', 'The on-time stays the same; only the off-time changes with the mains voltage', [4 6 4 6]);
tr(1, us, d.g_Q3, c.ok, 'g_{Q3}', 'V', G, Gt, {'at the crest of the mains'});  tr(2, us, d.i_L, c.k1, 'i_L', 'A', [-.6 10.5], 0:4:8);  tr(3, u2, e.g_Q3, c.ok, 'g_{Q3}', 'V', G, Gt, {'near the zero crossing of the mains'});  tr(4, u2, e.i_L, c.k1, 'i_L', 'A', [-.06 max(e.i_L)*1.4], 0:.2:2);
k = top_of(d.i_L, us, -12, 4);  pt(2, us(k), d.i_L(k), 'A', 'i_L', 44, 8);  j = top_of(-d.i_L, us, us(k), us(k) + 6);  pt(2, us(j), d.i_L(j), 'A', 'i_L', 30, 26);  k = top_of(e.i_L, u2, -12, 4);  pt(4, u2(k), e.i_L(k), 'A', 'i_L', 44, 10);
done([-30 30], -30:5:30, 'Time (µs)', {});

d = wave('pause_zoom');  us = (d.t - mean(d.t))*1e6;
sheet('C3', 'Boost stage [N1] with 45 W: pauses in the current', [4 6 6]);
tr(1, us, d.g_Q1, c.ok, 'g_{Q1}', 'V', G, Gt);  tr(2, us, d.i_L, c.k1, 'i_L', 'A', [-.25 2.4], 0:.5:2);  tr(3, us, d.v_sw, c.vx, 'v_{SW}', 'V', [-60 560], 0:100:400);
k = top_of(d.i_L, us, -12, 4);  pt(2, us(k), d.i_L(k), 'A', 'i_L', 40, 8);  j = find(us > us(k) + .5 & d.i_L < .02, 1);  pt(2, us(j), d.i_L(j), 'A', 'i_L', 26, 28);  q = at(us, us(j) + 2.5);  pt(3, us(q), d.v_sw(q), 'V', 'v_SW', 30, 34);
done([-30 30], -30:5:30, 'Time (µs)', {});

%% D: two phases
d = wave('Dzoom');  us = (d.t - 0.025)*1e6;
sheet('D1', 'Two phases, half a cycle apart: the ripples cancel in the sum', [4 4 7 6]);
tr(1, us, d.g_Q4A, c.ok, 'g_{Q4A}', 'V', G, Gt);  tr(2, us, d.g_Q4B, c.ok, 'g_{Q4B}', 'V', G, Gt);  tr(3, us, [d.i_A d.i_B], [c.k1; c.bus], 'i_A, i_B', 'A', [7.2 11.2], 8:11, {'i_A', 'i_B'});  tr(4, us, d.i_L, c.en, 'i_A + i_B', 'A', [16.2 20.2], 17:20);
k = top_of(d.i_A, us, -12, 4);  pt(3, us(k), d.i_A(k), 'A', 'i_A', 30, 16);  k = top_of(d.i_B, us, us(k) + 1, us(k) + 14);  pt(3, us(k), d.i_B(k), 'A', 'i_B', 30, 16);  k = top_of(d.i_L, us, -8, 6);  pt(4, us(k), d.i_L(k), 'A', 'i_L', 30, 22);  k = top_of(-d.i_L, us, us(k), us(k) + 7);  pt(4, us(k), d.i_L(k), 'A', 'i_L', 30, -22);
done([-30 30], -30:5:30, 'Time from the crest (µs)', {});

d = wave('d_zoom');  us = (d.t - 0.025)*1e6;
sheet('D2', 'The same without the balance loop: phase B has 20 % more resistance and carries less', [9]);
tr(1, us, [d.i_A d.i_B], [c.k1; c.bus], 'i_A, i_B', 'A', [6.8 11.8], 7:11, {'i_A', 'i_B'});  yline(ax(1), r.d.I_A, '--', 'Color', c.k1, 'LineWidth', 1.2);  yline(ax(1), r.d.I_B, '--', 'Color', c.bus, 'LineWidth', 1.2);
pt(1, -24, r.d.I_A, 'A', 'average_i_A', 18, 30);  pt(1, -20, r.d.I_B, 'A', 'average_i_B', 18, -30);
done([-30 30], -30:5:30, 'Time from the crest (µs)', {});

%% E: totem pole
d = wave('E');  ms = d.t*1e3 - 10;
sheet('E1', 'Totem pole at 85 V and full load: no bridge, the choke carries alternating current', [5 6 4 4]);
tr(1, ms, d.v_LN, c.vx, 'v_{LN}', 'V', [-150 150], -100:100:100);  tr(2, ms, d.i_L5, c.k1, 'i_{L5}', 'A', [-26 26], -20:10:20);  tr(3, ms, d.g_Q54, c.ok, 'g_{Q54}', 'V', G, Gt);  tr(4, ms, d.g_Q53, c.ok, 'g_{Q53}', 'V', G, Gt);
k = top_of(-d.i_L5, ms, 3, 7);  pt(2, ms(k), d.i_L5(k), 'A', 'i_L5', 30, 34);  k = top_of(d.i_L5, ms, 13, 17);  pt(2, ms(k), d.i_L5(k), 'A', 'i_L5', 30, -34);  k = at(ms, 15);  pt(3, ms(k), d.g_Q54(k), 'V', 'g_Q54', 30, -18);  k = at(ms, 5);  pt(4, ms(k), d.g_Q53(k), 'V', 'g_Q53', 30, -18);
done([0 20], 0:2:20, 'Time (ms)', {});

d = wave('E_zoom');  us = (d.t - 0.025)*1e6;  off = find(d.g_Q52(1:end-1) > 6 & d.g_Q52(2:end) < 6 & us(1:end-1) > -10, 1);  t0 = us(off);
sheet('E2', 'Dead time: both fast MOSFETs are off before the next one turns on', [4 4 6]);
tr(1, us, d.g_Q52, c.ok, 'g_{Q52}', 'V', G, Gt);  tr(2, us, d.g_Q51, c.ok, 'g_{Q51}', 'V', G, Gt);  tr(3, us, d.i_L5, c.k1, 'i_{L5}', 'A', [15.4 21.4], 16:21);
on = find(d.g_Q51(1:end-1) < 6 & d.g_Q51(2:end) > 6 & us(1:end-1) > t0, 1) + 1;  on = on + find(d.g_Q51(on:end) > 11.9, 1) - 1;  pt(1, t0, d.g_Q52(off), 'V', 'g_Q52', 40, -16);  pt(2, us(on), d.g_Q51(on), 'V', 'g_Q51', 40, -16);  k = top_of(d.i_L5, us, t0 - 1, t0 + 1);  pt(3, us(k), d.i_L5(k), 'A', 'i_L5', 40, 8);
done([t0 - 6 t0 + 10], round(t0 - 6):2:round(t0 + 10), 'Time from the crest (µs)', {});

%% F: loop gain of the current loop
f = logspace(log10(300), log10(20000), 200)';  T = Pfc.Kp_i*(1 + 2*pi*Pfc.f_ci/10./(1j*2*pi*f))*Vb./(1j*2*pi*f*Pfc.L_pk).*exp(-1j*2*pi*f*Pfc.T_d);  dB = 20*log10(abs(T));  ph = unwrap(angle(T))*180/pi;
sheet('F1', 'Loop gain of the current loop: line = by hand, circles = measured in the model', [8 8]);  logx = true;
tr(1, f, dB, c.bus, 'Gain', 'dB', [-20 26], -20:10:20);  tr(2, f, ph, c.en, 'Phase', '°', [-230 -80], -210:30:-90);
plot(ax(1), r.F.f, r.F.dB, 'o', 'Color', c.vx, 'MarkerSize', 7, 'LineWidth', 1.6);  plot(ax(2), r.F.f, r.F.ph, 'o', 'Color', c.vx, 'MarkerSize', 7, 'LineWidth', 1.6);  yline(ax(1), 0, '-', 'Color', c.ref);  yline(ax(2), -180, '-', 'Color', c.ref);
pt(1, r.F.fc, 0, 'dB', 'gain', 40, 26);  pt(1, r.F.f_180, -r.F.GM, 'dB', 'gain', 30, 26);  pt(2, r.F.fc, r.F.PM - 180, '°', 'phase', 40, 26);  pt(2, r.F.f_180, -180, '°', 'phase', 20, 28);
done([300 20000], [500 1000 2000 3000 5000 10000 20000], 'Frequency (Hz)', {});

%% G: voltage loop
d = wave('G');  ms = d.t*1e3;
sheet('G1', 'Load steps at 230 V: 10 % to 100 %, then the load is lost', [6 7 5 4]);
tr(1, ms, [d.P_LLC d.P_cmd], [c.ref; c.en], 'Power', 'W', [-60 1450], 0:400:1200, {'P_{LLC}', 'P_{cmd}'});  tr(2, ms, d.v_bus, c.bus, 'v_{bus}', 'V', [355 425], 360:20:420);  tr(3, ms, d.i_L, c.k1, 'i_L', 'A', [-.6 10], 0:4:8);  tr(4, ms, d.GATE_EN, c.ok, 'GATE\_EN', '', [-.2 1.3], [0 1]);
[~, k] = max(d.P_cmd);  pt(1, ms(k), d.P_cmd(k), 'W', 'P_cmd', 40, 10);  [~, k] = min(d.v_bus);  pt(2, ms(k), d.v_bus(k), 'V', 'v_bus', 46, 0);  [~, k] = max(d.v_bus);  pt(2, ms(k), d.v_bus(k), 'V', 'v_bus', -96, 0);  k = find(d.GATE_EN < .5 & ms > 200, 1);  pt(4, ms(k), 0, '', 'GATE_EN', -30, 18);
done([40 round(ms(end))], 40:20:round(ms(end)), 'Time (ms)', {1e3*r.G.t1 't1'; 1e3*r.G.t2 't2'});

d = wave('g_with');  e = wave('g_without');  ms = (d.t - d.t(1))*1e3;  m2 = (e.t - e.t(1))*1e3;  w = ms <= 40;
sheet('G2', 'What the 100 Hz notch does: the ripple of the bus stays out of the power command', [6 6 6]);
tr(1, ms, [d.P_cmd interp1(m2, e.P_cmd, ms)], [c.ok; c.vx], 'P_{cmd}', 'W', [780 1330], 800:200:1200, {'with notch', 'without notch'});  tr(2, ms, d.i_ac, c.ok, 'i_{ac}', 'A', [-24 24], -15:15:15, {'with notch'});  tr(3, m2, e.i_ac, c.vx, 'i_{ac}', 'A', [-24 24], -15:15:15, {'without notch'});
q = interp1(m2, e.P_cmd, ms);  k = top_of(q, ms, 5, 18);  pt(1, ms(k), q(k), 'W', 'P_cmd', 40, 6);  k = top_of(-q, ms, ms(k), ms(k) + 9);  pt(1, ms(k), q(k), 'W', 'P_cmd', 40, -6);  k = top_of(d.i_ac, ms, 0, 20);  pt(2, ms(k), d.i_ac(k), 'A', 'i_ac', 60, 4);  k = top_of(e.i_ac, m2, 0, 20);  pt(3, m2(k), e.i_ac(k), 'A', 'i_ac', 60, 4);
done([0 min(40, ms(end))], 0:5:40, 'Time (ms)', {});

d = wave('g_ff');  e = wave('g_noff');  ms = d.t*1e3;
sheet('G3', 'The mains falls from 230 V to 115 V at full load', [5 7 6]);
tr(1, ms, d.v_in, c.ref, 'v_{in}', 'V', [-400 400], -300:300:300);  tr(2, ms, [d.v_bus e.v_bus], [c.ok; c.vx], 'v_{bus}', 'V', [340 415], 340:20:400, {'with feedforward', 'without feedforward'});  tr(3, ms, [d.i_L e.i_L], [c.ok; c.vx], 'i_L', 'A', [-.6 18], 0:5:15);
[~, k] = min(d.v_bus);  pt(2, ms(k), d.v_bus(k), 'V', 'v_bus', 40, -14);  [~, k] = min(e.v_bus);  pt(2, ms(k), e.v_bus(k), 'V', 'v_bus', 46, 8);
done([40 160], 40:20:160, 'Time (ms)', {60 't1'});

%% H: start, stuck gate, lost load
d = wave('H');  ms = d.t*1e3;
sheet('H1', 'Complete start at 230 V: resistor, relay, soft start, load', [5 8 6 6 4 4]);
tr(1, ms, d.i_ac, c.i, 'i_{ac}', 'A', [-19 19], -10:10:10);  tr(2, ms, [d.v_bus d.V_ref], [c.bus; c.vx], 'Bus', 'V', [-20 460], 0:100:400, {'v_{bus}', 'V_{ref}'});  tr(3, ms, d.i_L, c.k1, 'i_L', 'A', [-.6 11], 0:5:10);  tr(4, ms, d.P_cmd, c.en, 'P_{cmd}', 'W', [-60 1500], 0:400:1200);  tr(5, ms, d.K1_ON, c.ok, 'K1\_ON', '', [-.2 1.3], [0 1]);  tr(6, ms, d.PFC_EN, c.ok, 'PFC\_EN', '', [-.2 1.3], [0 1]);
[~, k] = max(abs(d.i_ac.*(ms < 60)));  pt(1, ms(k), d.i_ac(k), 'A', 'i_ac', 40, 0);  t1 = 1e3*r.H.t_run;  k = at(ms, t1);  pt(2, ms(k), d.v_bus(k), 'V', 'v_bus', -80, -30);  k = at(ms, 1e3*r.H.t_ref);  pt(2, ms(k), d.V_ref(k), 'V', 'V_ref', -80, 6);  k = top_of(d.i_L, ms, t1, ms(end));  pt(3, ms(k), d.i_L(k), 'A', 'i_L', 40, 6);  k = top_of(d.P_cmd, ms, t1, ms(end));  pt(4, ms(k), d.P_cmd(k), 'W', 'P_cmd', 40, 6);  k = find(d.K1_ON > .5, 1);  pt(5, ms(k), 1, '', 'K1_ON', 24, -12);  k = find(d.PFC_EN > .5, 1);  pt(6, ms(k), 1, '', 'PFC_EN', 24, -12);
done([0 round(ms(end))], 0:50:round(ms(end)), 'Time (ms)', {});

d = wave('h_i');  us = (d.t - r.h.t_s)*1e6;
sheet('H2', 'The PWM of Q1 is stuck at 1: the comparator stops at 26 A', [4 7 5]);
tr(1, us, d.g_Q1, c.ok, 'g_{Q1}', 'V', G, Gt);  tr(2, us, d.i_L, c.k1, 'i_L', 'A', [-1 32], 0:10:30);  yline(ax(2), Pfc.I_trip, '--', '26 A', avg{:});  tr(3, us, d.v_sw, c.vx, 'v_{SW}', 'V', [-60 560], 0:200:400);
k = at(us, 0);  pt(2, us(k), d.i_L(k), 'A', 'i_L', 20, 30);  [~, k] = max(d.i_L);  pt(2, us(k), d.i_L(k), 'A', 'i_L', 50, 6);  j = find(us > us(k) & d.i_L < .1, 1);  pt(2, us(j), d.i_L(j), 'A', 'i_L', 20, 28);
done([-20 160], -20:20:160, 'Time from the fault (µs)', {0 't0'});

d = wave('h_v');  e = wave('h_p');  ms = (d.t - .04)*1e3;
sheet('H3', 'The full load is lost: without and with the pause at 415 V', [8 4 4 4]);
tr(1, ms, [d.v_bus e.v_bus], [c.vx; c.ok], 'v_{bus}', 'V', [385 440], 390:10:430, {'without the pause', 'with the pause'});  yline(ax(1), Pfc.V_ovp, '--', '430 V, latched trip', avg{:});  yline(ax(1), Pfc.V_soft, '--', '415 V, pause', avg{:});
tr(2, ms, d.TRIP, c.vx, 'TRIP', '', [-.2 1.3], [0 1], {'without the pause'});  tr(3, ms, e.TRIP, c.ok, 'TRIP', '', [-.2 1.3], [0 1], {'with the pause'});  tr(4, ms, e.GATE_EN, c.ok, 'GATE\_EN', '', [-.2 1.3], [0 1], {'with the pause'});
k = find(d.v_bus > Pfc.V_ovp - .02 & ms > 0, 1);  if isempty(k), [~, k] = max(d.v_bus); end, pt(1, ms(k), d.v_bus(k), 'V', 'v_bus', 40, 14);  [~, k] = max(e.v_bus);  pt(1, ms(k), e.v_bus(k), 'V', 'v_bus', 60, -18);  k = find(d.TRIP > .5, 1);  pt(2, ms(k), 1, '', 'TRIP', 24, -12);  k = find(e.GATE_EN < .5 & ms > 0, 1);  pt(4, ms(k), 0, '', 'GATE_EN', 24, 16);
done([-8 48], -5:5:45, 'Time from the loss of the load (ms)', {0 't0'});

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
        drawnow;  exportgraphics(F, fullfile(out, [name '.svg']), 'ContentType', 'vector');  exportgraphics(F, fullfile(tempdir, ['T03_' name '.png']), 'Resolution', 80);
        if strcmp(show, 'off'), close(F); end
    end
end

function X = right(a, x, part)                                          % x moved to the right by a part of the axis
if strcmp(a.XScale, 'log'), X = x*(a.XLim(2)/a.XLim(1))^part; else, X = x + part*diff(a.XLim); end
end

function A = values(),  init_PFC_Stage;  A = Pfc;  end
